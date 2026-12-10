param([string]$BaseUrl = 'https://localhost:7197')
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$data = Join-Path $root 'Biblioteca/RagData'
$eval = Get-Content (Join-Path $data 'eval_regulament.json') -Raw -Encoding UTF8 | ConvertFrom-Json
# Fixed before testing: 8 answerable, 2 unanswerable; same ten in every configuration.
$ids = @(1,4,7,10,13,16,19,24,31,33)
$configs = @('C1','C2','C3')
$outDir = Join-Path $root 'RagEvaluation'
New-Item -ItemType Directory -Force $outDir | Out-Null
$resultsPath = Join-Path $outDir 'results.json'
$results = @()
if (Test-Path $resultsPath) { $results = @(Get-Content $resultsPath -Raw -Encoding UTF8 | ConvertFrom-Json) }
Write-Host 'Evaluare manuala: 1 = raspuns relevant, complet si sustinut de fragmente; 0 = altfel.'
Write-Host 'La intrebarile fara raspuns: 1 doar pentru refuz corect, fara inventii.'
Write-Host 'Pentru o intrebare cu raspuns, un refuz primeste 0. Citari gresite primesc 0.'
Write-Host 'Verifica si regulament.md. Nu modifica raspunsul. Rezultatele se salveaza dupa fiecare notare.'
foreach ($config in $configs) {
    foreach ($id in $ids) {
        if (@($results | Where-Object { $_.configuration -eq $config -and $_.id -eq $id }).Count -gt 0) { continue }
        $item = $eval[$id - 1]
        Write-Host "`n===== $config / intrebarea $id =====" -ForegroundColor Cyan
        Write-Host $item.question
        $payload = @{ question = $item.question; configuration = $config } | ConvertTo-Json -Compress
        $answer = Invoke-RestMethod -Uri "$BaseUrl/Ask/Evaluate" -Method Post -ContentType 'application/json; charset=utf-8' -Body ([System.Text.Encoding]::UTF8.GetBytes($payload)) -TimeoutSec 900
        Write-Host "`nRASPUNS: $($answer.answer)" -ForegroundColor Yellow
        Write-Host "`nURMA AGENTULUI:"
        $answer.trace | ForEach-Object { Write-Host $_ }
        Write-Host "`nFRAGMENTE CONSULTATE:"
        foreach ($source in $answer.sources) { Write-Host "`n$($source.heading) [scor $($source.score)]"; Write-Host $source.text }
        Write-Host "`nEticheta de referinta (doar pentru evaluator): $($item.expected)" -ForegroundColor Green
        do { $grade = Read-Host 'Groundedness (1 sau 0)' } until ($grade -eq '1' -or $grade -eq '0')
        $note = Read-Host 'Motiv scurt al notei (obligatoriu)'
        while ([string]::IsNullOrWhiteSpace($note)) { $note = Read-Host 'Motiv scurt al notei (obligatoriu)' }
        $results += [pscustomobject]@{ configuration=$config; id=$id; question=$item.question; expected=$item.expected; answer=$answer.answer; sources=$answer.sources; trace=$answer.trace; grade=[int]$grade; note=$note }
        ConvertTo-Json -InputObject @($results) -Depth 15 | Set-Content $resultsPath -Encoding UTF8
    }
}
$summary = @()
$winner = ''
$best = -1
foreach ($config in $configs) {
    $rows = @($results | Where-Object { $_.configuration -eq $config })
    if ($rows.Count -ne 10) { throw "Configuratia $config nu are exact 10 rezultate." }
    $sum = [int](($rows | Measure-Object -Property grade -Sum).Sum)
    $pct = 10 * $sum
    $summary += [pscustomobject]@{ Configuratie=$config; Ancorate=$sum; Total=10; Procent=$pct }
    if ($sum -gt $best) { $best = $sum; $winner = $config }
}
Write-Host "`nREZULTATE FINALE" -ForegroundColor Green
$summary | Format-Table -AutoSize
Write-Host "Castigator: $winner ($($best * 10)%)"
Write-Host 'La egalitate, se alege in ordinea C1, C2, C3 (configuratia mai simpla).'
$results | Select-Object configuration,id,question,expected,answer,grade,note,@{Name='sections';Expression={($_.sources.heading -join '; ')}} | Export-Csv (Join-Path $outDir 'results.csv') -NoTypeInformation -Encoding UTF8
$summary | Export-Csv (Join-Path $outDir 'summary.csv') -NoTypeInformation -Encoding UTF8
$labels = @{ C1='RAG clasic top-3'; C2='RAG clasic top-5'; C3='RAG agentic (top-3 + cautare optionala, max. 5 fragmente)' }
$report = @(
    '## 1. Întrebarea', '',
    '11. RAG clasic vs. RAG agentic: cât de ancorate sunt răspunsurile?', '',
    'Configurații: C1 = clasic top-3; C2 = clasic top-5; C3 = agentic (top-3, o căutare suplimentară opțională decisă de model, maximum 5 fragmente finale).', '',
    '## 2. Rezultatele', '',
    'Date: regulament.md și întrebările 1, 4, 7, 10, 13, 16, 19, 24, 31, 33 din eval_regulament.json (numerotate de la 1). Opt au răspuns, două nu au răspuns. Aceleași întrebări, model llama3.2, embeddinggemma, fragmente pe secțiuni, similaritate cosinus și prompt final în toate configurațiile.', '',
    'Groundedness operațional: 1 = răspuns relevant, complet și susținut integral de fragmente (sau refuz corect pentru o întrebare fără răspuns); 0 = altfel. Judecată manuală, procent calculat automat: suma notelor / 10 × 100. Urmele și notele sunt în RagEvaluation/results.json și results.csv.', '',
    '| Configurația | Rezultate |', '|---|---|'
)
foreach ($s in $summary) { $report += "| $($s.Configuratie) | $($s.Ancorate)/10 ($($s.Procent)%) |" }
$report += @('', '## 3. Concluzia și implementarea', '',
    "* Configurația aleasă: $winner — $($labels[$winner]). Scor: $best/10. Alegere după procentul maxim; la egalitate se preferă C1, apoi C2, apoi C3 (complexitate mai mică).",
    '* Observație personală: [Completați cu un exemplu din results.json și explicați de ce configurația aleasă este potrivită; menționați eventualele egalități și erori.]',
    '* Implementare: pagina /Ask, Biblioteca/Controllers/AskController.cs, Biblioteca/Services/RagService.cs, Biblioteca/Views/Ask/Index.cshtml și Biblioteca/RagData/rag-settings.json. Comutatorul clasic/agentic folosește implicit configurația câștigătoare.',
    '', '## 4. Folosirea AI', '',
    '* Instrumente folosite: Ollama (llama3.2, embeddinggemma).',
    '* La ce pași: Ollama pentru vectorizarea fragmentelor, căutarea agentică și generarea răspunsurilor.',
    '')
$report | Set-Content (Join-Path $root 'RAPORT.md') -Encoding UTF8
@{winner=$winner} | ConvertTo-Json | Set-Content (Join-Path $data 'rag-settings.json') -Encoding UTF8
Write-Host 'Raportul RAPORT.md si configuratia implicita au fost actualizate. Completeaza observatia personala din raport.' -ForegroundColor Green

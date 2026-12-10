# Proiect Î10 – întrebarea 11

## Instalare

1. Copiază conținutul arhivei în rădăcina soluției Biblioteca.sln (nu în subfolderul Biblioteca). Fișierele noi intră în subfolderele existente; nu înlocui Program.cs.
2. În `Biblioteca/Program.cs`, înainte de `var app = builder.Build();`, adaugă:
   ```csharp
   builder.Services.AddSingleton<Biblioteca.Services.RagService>();
   ```
3. Opțional, în `Biblioteca/Views/Shared/_Layout.cshtml`, lângă celelalte elemente `<li>` ale meniului, adaugă:
   ```html
   <li class="nav-item">
       <a class="nav-link text-dark" asp-controller="Ask" asp-action="Index">Întreabă</a>
   </li>
   ```
4. În PowerShell rulează `ollama list` și `ollama pull embeddinggemma`. Modelul de răspuns este llama3.2.
5. Din rădăcina soluției: `dotnet build Biblioteca.sln`, apoi `dotnet run --project Biblioteca --launch-profile https`.
6. Deschide `https://localhost:7197/Ask` și verifică ambele moduri.
7. În alt terminal, din rădăcina soluției, rulează `powershell -NoProfile -ExecutionPolicy Bypass -File .\Eval-Rag.ps1`. Dacă portul diferă, adaugă `-BaseUrl https://localhost:PORT`.

## Evaluare

Aceleași 10 întrebări, alese înaintea testului: 1, 4, 7, 10, 13, 16, 19, 24, 31, 33 (indexare de la 1). 8 cu răspuns, 2 fără răspuns. Etichetele nu sunt trimise modelului. Verifică fiecare răspuns în raport cu fragmentele și regulamentul, acordă 1 sau 0 și scrie motivul. Dacă scriptul se întrerupe, relansează-l: reia de la prima notare lipsă. Pentru o repetare integrală (de exemplu după schimbarea algoritmului), redenumește folderul RagEvaluation ca să păstrezi rularea anterioară și rulează din nou. Nu combina rezultate din versiuni diferite ale codului.

- 1: absolvenții pot obține permis anual cu 50 lei (secțiunea 1).
- 4: permisul este personal, nu se împrumută (secțiunea 2).
- 7: nu, studentul la licență poate avea maximum 3 cărți (secțiunea 3).
- 10: nu, o singură prelungire de 14 zile, dacă nu există rezervare (secțiunea 4).
- 13: 3 zile lucrătoare (secțiunea 5).
- 16: peste 30 zile se suspendă dreptul de împrumut până la returnare și plata penalității; 1 leu/zi/carte, plafon preț catalog (secțiunea 6).
- 19: da, sublinierile sunt deteriorări (secțiunea 7).
- 24: în sesiune, luni-vineri până la 22:00 (secțiunea 9).
- 31 și 33: informația nu există în regulament; refuzul este răspunsul corect.

Rezultatele sunt salvate în `RagEvaluation/results.json`, `results.csv`, `summary.csv`. Scriptul actualizează `RAPORT.md` cu cifrele obținute și `rag-settings.json` cu câștigătorul (la egalitate: C1, apoi C2, apoi C3). Completează observația personală în raport, verifică pagina /Ask după o reîncărcare și verifică datele înainte de commit.

## Arhitectură

- C1: o căutare semantică, top-3; C2: o căutare semantică, top-5.
- C3: căutare inițială top-3; modelul decide dacă e necesară reformularea; dacă da, o nouă căutare top-3, se adaugă maximum două secțiuni distincte. Apoi același prompt final ca la C1/C2. Nu este un agent MCP; este un agent cu acțiune de căutare controlată prin JSON și buget fix. Dacă modelul nu poate decide, se păstrează fragmentele inițiale.
- Toate utilizează secțiuni Markdown, embeddinggemma și cosinus, llama3.2, temperatură 0, seed 42. Valorile cosinus pentru căutări diferite nu se compară direct.
- API Ollama: https://docs.ollama.com/api/embed și https://docs.ollama.com/api/chat .

Nu există măsurători precompletate. Implementarea este pregătită pentru .NET 10, dar trebuie compilată și rulată local; mediul de generare nu are SDK .NET sau serviciul Ollama de pe calculatorul studentului.

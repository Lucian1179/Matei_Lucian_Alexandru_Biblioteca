## 1. Întrebarea

11. RAG clasic vs. RAG agentic: cât de ancorate sunt răspunsurile?

Configurații: C1 = clasic top-3; C2 = clasic top-5; C3 = agentic (top-3, o căutare suplimentară opțională decisă de model, maximum 5 fragmente finale).

## 2. Rezultatele

Date: regulament.md și întrebările 1, 4, 7, 10, 13, 16, 19, 24, 31, 33 din eval_regulament.json (numerotate de la 1). Opt au răspuns, două nu au răspuns. Aceleași întrebări, model llama3.2, embeddinggemma, fragmente pe secțiuni, similaritate cosinus și prompt final în toate configurațiile.

Groundedness operațional: 1 = răspuns relevant, complet și susținut integral de fragmente (sau refuz corect pentru o întrebare fără răspuns); 0 = altfel. Judecată manuală, procent calculat automat: suma notelor / 10 × 100. Urmele și notele sunt în RagEvaluation/results.json și results.csv.

| Configurația | Rezultate |
|---|---|
| C1 | 3/10 (30%) |
| C2 | 4/10 (40%) |
| C3 | 4/10 (40%) |

## 3. Concluzia și implementarea

* Configurația aleasă: C2 — RAG clasic top-5. Scor: 4/10. Alegere după procentul maxim; la egalitate se preferă C1, apoi C2, apoi C3 (complexitate mai mică).
* Observație personală: Configuratiile C2 si C3 au obtinut acelasi scor de 40% iar C1 a obtinut 30%. In acest sens, am ales C2 deoarece ofera o simplitate si nu necesita intrebari aditionale. De exemplu, la intrebarea despre rezervarea unei carti, C2 a raspuns corect cu 3 zile lucratoare, cat timp C1 si C3 au oferit informatii despre penalitati. Am observat ca recupararea fragmentelor relevante nu garanteaza intotdeauna un raspuns corect.
* Implementare: pagina /Ask, Biblioteca/Controllers/AskController.cs, Biblioteca/Services/RagService.cs, Biblioteca/Views/Ask/Index.cshtml și Biblioteca/RagData/rag-settings.json. Comutatorul clasic/agentic folosește implicit configurația câștigătoare.

## 4. Folosirea AI

* Instrumente folosite: Ollama (llama3.2, embeddinggemma),
* La ce pași: Ollama pentru vectorizarea fragmentelor, căutarea agentică și generarea răspunsurilor.


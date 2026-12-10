using Biblioteca.Services;
using Microsoft.AspNetCore.Mvc;

namespace Biblioteca.Controllers;

public sealed class AskPageModel
{
    public string Question { get; set; } = "";
    public string Mode { get; set; } = "classic";
    public string Winner { get; set; } = "C1";
    public RagResult? Result { get; set; }
    public string? Error { get; set; }
}

public sealed record RagEvaluationRequest(string Question, string Configuration);

public sealed class AskController(RagService rag) : Controller
{
    [HttpGet]
    public IActionResult Index() => View(new AskPageModel { Winner = rag.Winner, Mode = rag.Winner == "C3" ? "agentic" : "classic" });

    [HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> Index(string question, string mode, CancellationToken ct)
    {
        var winner = rag.Winner;
        var page = new AskPageModel { Question = question ?? "", Mode = mode == "agentic" ? "agentic" : "classic", Winner = winner };
        if (string.IsNullOrWhiteSpace(question) || question.Length > 1000)
        {
            page.Error = "Introduceți o întrebare de maximum 1000 de caractere.";
            return View(page);
        }
        try
        {
            page.Result = await rag.AskAsync(question, page.Mode == "agentic" ? "C3" : winner == "C2" ? "C2" : "C1", ct);
        }
        catch (Exception ex) when (ex is not OperationCanceledException) { page.Error = ex.Message; }
        return View(page);
    }

    // Endpoint folosit de experimentul din consolă, nu primește etichetele de evaluare.
    [HttpPost("Ask/Evaluate")]
    public async Task<IActionResult> Evaluate([FromBody] RagEvaluationRequest request, CancellationToken ct)
    {
        if (request == null || string.IsNullOrWhiteSpace(request.Question) || request.Question.Length > 1000 || request.Configuration is not ("C1" or "C2" or "C3"))
            return BadRequest("Întrebare sau configurație invalidă.");
        try { return Ok(await rag.AskAsync(request.Question, request.Configuration, ct)); }
        catch (Exception ex) when (ex is not OperationCanceledException) { return Problem(ex.Message); }
    }
}

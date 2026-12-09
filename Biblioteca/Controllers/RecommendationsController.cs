
using Biblioteca.Data;
using Biblioteca.Models;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.ML;

namespace Biblioteca.Controllers;

public record BookScore(int ID, string Title, float Score);

public class RecommendationsController(
    LibraryContext context,
    PredictionEnginePool<BookRating, BookRatingPrediction> pool)
    : Controller
{
    public async Task<IActionResult> Index(int userId = 5)
    {
        ViewBag.UserId = userId;

        var books = await context.Book
            .AsNoTracking()
            .Select(b => new { b.ID, b.Title })
            .ToListAsync();

        var top5 = books
            .Select(b => new BookScore(
                b.ID,
                b.Title,
                pool.Predict(
                    "BookRecommender",
                    new BookRating
                    {
                        UserId = userId,
                        BookId = b.ID
                    }).Score))
            .Where(x => !float.IsNaN(x.Score))
            .OrderByDescending(x => x.Score)
            .Take(5)
            .ToList();

        return View(top5);
    }
}

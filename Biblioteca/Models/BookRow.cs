namespace Biblioteca.Models
{
    public record BookRow(
        int ID,
        string Title,
        string AuthorName,
        string GenreName,
        int Year,
        decimal Price,
        int OrderCount,
        bool IsFeatured);
}
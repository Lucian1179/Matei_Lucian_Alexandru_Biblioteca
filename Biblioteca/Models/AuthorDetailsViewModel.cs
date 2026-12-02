namespace Biblioteca.Models
{
    public record AuthorBookItem(
        int ID,
        string Title,
        string GenreName,
        decimal Price,
        int OrderCount);

    public class AuthorDetailsViewModel
    {
        public int ID { get; set; }
        public string FirstName { get; set; } = "";
        public string LastName { get; set; } = "";
        public string FullName => $"{FirstName} {LastName}";
        public int? FirstBookYear { get; set; }
        public int? LastBookYear { get; set; }
        public int TotalOrders { get; set; }
        public List<AuthorBookItem> Books { get; set; } = [];
    }
}
namespace Biblioteca.Models;

public class Book
{
    public int ID { get; set; }
    public string Title { get; set; } = "";
    public string Author { get; set; } = "";
    public decimal Price { get; set; }

    public int? GenreID { get; set; }
    public Genre? Genre { get; set; }
}

public class Genre
{
    public int ID { get; set; }
    public string Name { get; set; } = "";
    public ICollection<Book> Books { get; set; } = [];
}
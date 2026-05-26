using System.Text.Json.Serialization;

namespace FruitShop.Api.Models
{
    public class ProductImage
    {
        public int Id { get; set; }
        public int ProductId { get; set; }
        public string ImageUrl { get; set; } = null!;
        public bool IsDefault { get; set; } = false;

        [JsonIgnore]
        public Product? Product { get; set; }
    }
}

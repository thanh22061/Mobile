using System.Text.Json.Serialization;

namespace FruitShop.Api.Models
{
    public class OrderDetail
    {
        public int Id { get; set; }
        public int OrderId { get; set; }
        public int ProductId { get; set; }
        public decimal Price { get; set; }
        public decimal Quantity { get; set; }
        public string? Unit { get; set; }

        [JsonIgnore]
        public Order? Order { get; set; }
        public Product? Product { get; set; }
    }
}

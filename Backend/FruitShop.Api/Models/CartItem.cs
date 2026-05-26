using System;
using System.Text.Json.Serialization;

namespace FruitShop.Api.Models
{
    public class CartItem
    {
        public int Id { get; set; }
        public int CartId { get; set; }
        public int ProductId { get; set; }
        public decimal Quantity { get; set; }
        public DateTime AddedDate { get; set; } = DateTime.Now;

        [JsonIgnore]
        public Cart? Cart { get; set; }
        public Product? Product { get; set; }
    }
}

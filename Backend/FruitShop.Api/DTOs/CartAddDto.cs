namespace FruitShop.Api.DTOs
{
    public class CartAddDto
    {
        public int ProductId { get; set; }
        public decimal Quantity { get; set; } = 1;
    }
}

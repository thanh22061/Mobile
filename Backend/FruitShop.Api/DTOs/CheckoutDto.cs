namespace FruitShop.Api.DTOs
{
    public class CheckoutDto
    {
        public string FullName { get; set; } = null!;
        public string PhoneNumber { get; set; } = null!;
        public string Address { get; set; } = null!;
        public string? Note { get; set; }
    }
}

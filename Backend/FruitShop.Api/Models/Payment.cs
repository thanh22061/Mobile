using System;
using System.Text.Json.Serialization;

namespace FruitShop.Api.Models
{
    public class Payment
    {
        public int Id { get; set; }
        public int OrderId { get; set; }
        public string? PaymentMethod { get; set; }
        public decimal Amount { get; set; }
        public string? Status { get; set; }
        public string? TransactionId { get; set; }
        public DateTime CreatedAt { get; set; } = DateTime.Now;
        public DateTime? PaidAt { get; set; }
        public string? Method { get; set; }
        public string? TxnRef { get; set; }
        public DateTime? UpdatedAt { get; set; }
        public string? VnpTransactionNo { get; set; }

        [JsonIgnore]
        public Order? Order { get; set; }
    }
}

using System;
using System.Collections.Generic;
using System.Text.Json.Serialization;

namespace FruitShop.Api.Models
{
    public class Product
    {
        public int Id { get; set; }
        public int? CategoryId { get; set; }
        public string ProductName { get; set; } = null!;
        public decimal Price { get; set; }
        public int StockQuantity { get; set; } = 0;
        public string? MainImage { get; set; }
        public string Unit { get; set; } = "kg";
        public string? Origin { get; set; }
        public DateTime? HarvestDate { get; set; }
        public DateTime? ExpiryDate { get; set; }
        public decimal? WeightPerUnit { get; set; }
        public string? QualityGrade { get; set; }
        public string? StorageCondition { get; set; }
        public string? Sweetness { get; set; }
        public bool IsOrganic { get; set; } = false;
        public bool IsImported { get; set; } = false;
        public string? FullDescription { get; set; }
        public DateTime CreatedAt { get; set; } = DateTime.Now;
        public decimal? DiscountPrice { get; set; }
        public int? DiscountPercent { get; set; }
        public bool IsDiscount { get; set; } = false;

        public Category? Category { get; set; }
        public ICollection<ProductImage> ProductImages { get; set; } = new List<ProductImage>();
    }
}

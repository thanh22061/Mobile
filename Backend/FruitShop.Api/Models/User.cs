using System;
using System.Collections.Generic;

namespace FruitShop.Api.Models
{
    public class User
    {
        public int Id { get; set; }
        public string? Username { get; set; }
        public string? PasswordHash { get; set; }
        public string Role { get; set; } = "Customer";
        public string Provider { get; set; } = "Local";
        public string? ExternalId { get; set; }
        public bool Status { get; set; } = true;
        public DateTime CreatedAt { get; set; } = DateTime.Now;
        public string? GoogleId { get; set; }
        public string? FacebookId { get; set; }

        public UserProfile? UserProfile { get; set; }
        public Cart? Cart { get; set; }
        public ICollection<Order> Orders { get; set; } = new List<Order>();
    }
}

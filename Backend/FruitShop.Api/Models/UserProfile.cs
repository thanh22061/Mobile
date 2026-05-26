using System;
using System.Text.Json.Serialization;

namespace FruitShop.Api.Models
{
    public class UserProfile
    {
        public int Id { get; set; }
        public int UserId { get; set; }
        public string? FullName { get; set; }
        public string? Email { get; set; }
        public string? Phone { get; set; }
        public string? Address { get; set; }
        public string? Avatar { get; set; }
        public DateTime? BirthDate { get; set; }

        [JsonIgnore]
        public User User { get; set; } = null!;
    }
}

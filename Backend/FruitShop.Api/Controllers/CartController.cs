using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using FruitShop.Api.Data;
using FruitShop.Api.DTOs;
using FruitShop.Api.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Security.Claims;
using System.Threading.Tasks;

namespace FruitShop.Api.Controllers
{
    [Authorize]
    [ApiController]
    [Route("api/[controller]")]
    public class CartController : ControllerBase
    {
        private readonly ApplicationDbContext _context;

        public CartController(ApplicationDbContext context)
        {
            _context = context;
        }

        private async Task<Cart> GetOrCreateUserCart(int userId)
        {
            var cart = await _context.Carts
                .Include(c => c.CartItems)
                .ThenInclude(ci => ci.Product)
                .ThenInclude(p => p.ProductImages)
                .FirstOrDefaultAsync(c => c.UserId == userId);

            if (cart == null)
            {
                cart = new Cart
                {
                    UserId = userId,
                    UpdatedAt = DateTime.Now
                };
                _context.Carts.Add(cart);
                await _context.SaveChangesAsync();
            }

            return cart;
        }

        private int GetUserId()
        {
            var userIdClaim = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
            if (string.IsNullOrEmpty(userIdClaim) || !int.TryParse(userIdClaim, out int userId))
            {
                throw new UnauthorizedAccessException("Không tìm thấy UserId.");
            }
            return userId;
        }

        [HttpGet("MyCart")]
        public async Task<IActionResult> GetMyCart()
        {
            try
            {
                var userId = GetUserId();
                var cart = await GetOrCreateUserCart(userId);
                return Ok(cart);
            }
            catch (UnauthorizedAccessException ex)
            {
                return Unauthorized(new { message = ex.Message });
            }
        }

        [HttpPost("Add")]
        public async Task<IActionResult> AddToCart([FromBody] CartAddDto dto)
        {
            try
            {
                var userId = GetUserId();
                var cart = await GetOrCreateUserCart(userId);

                var product = await _context.Products.FindAsync(dto.ProductId);
                if (product == null)
                {
                    return NotFound(new { message = "Không tìm thấy sản phẩm." });
                }

                var cartItem = cart.CartItems.FirstOrDefault(ci => ci.ProductId == dto.ProductId);
                if (cartItem != null)
                {
                    cartItem.Quantity += dto.Quantity;
                }
                else
                {
                    cartItem = new CartItem
                    {
                        CartId = cart.Id,
                        ProductId = dto.ProductId,
                        Quantity = dto.Quantity,
                        AddedDate = DateTime.Now
                    };
                    _context.CartItems.Add(cartItem);
                }

                cart.UpdatedAt = DateTime.Now;
                await _context.SaveChangesAsync();

                // Load lại giỏ hàng đầy đủ để trả về
                var updatedCart = await GetOrCreateUserCart(userId);
                return Ok(updatedCart);
            }
            catch (UnauthorizedAccessException ex)
            {
                return Unauthorized(new { message = ex.Message });
            }
        }

        [HttpPut("UpdateQuantity")]
        public async Task<IActionResult> UpdateQuantity([FromBody] CartUpdateDto dto)
        {
            try
            {
                var userId = GetUserId();
                var cart = await GetOrCreateUserCart(userId);

                var cartItem = cart.CartItems.FirstOrDefault(ci => ci.ProductId == dto.ProductId);
                if (cartItem == null)
                {
                    return NotFound(new { message = "Sản phẩm không có trong giỏ hàng." });
                }

                if (dto.Quantity <= 0)
                {
                    _context.CartItems.Remove(cartItem);
                }
                else
                {
                    cartItem.Quantity = dto.Quantity;
                }

                cart.UpdatedAt = DateTime.Now;
                await _context.SaveChangesAsync();

                var updatedCart = await GetOrCreateUserCart(userId);
                return Ok(updatedCart);
            }
            catch (UnauthorizedAccessException ex)
            {
                return Unauthorized(new { message = ex.Message });
            }
        }

        [HttpDelete("RemoveItem/{productId}")]
        public async Task<IActionResult> RemoveItem(int productId)
        {
            try
            {
                var userId = GetUserId();
                var cart = await GetOrCreateUserCart(userId);

                var cartItem = cart.CartItems.FirstOrDefault(ci => ci.ProductId == productId);
                if (cartItem == null)
                {
                    return NotFound(new { message = "Sản phẩm không có trong giỏ hàng." });
                }

                _context.CartItems.Remove(cartItem);
                cart.UpdatedAt = DateTime.Now;
                await _context.SaveChangesAsync();

                var updatedCart = await GetOrCreateUserCart(userId);
                return Ok(updatedCart);
            }
            catch (UnauthorizedAccessException ex)
            {
                return Unauthorized(new { message = ex.Message });
            }
        }

        [HttpGet("GetSelected")]
        public async Task<IActionResult> GetSelected([FromQuery] string ids)
        {
            try
            {
                var userId = GetUserId();
                var cart = await GetOrCreateUserCart(userId);

                if (string.IsNullOrEmpty(ids))
                {
                    return Ok(new List<CartItem>());
                }

                var idList = ids.Split(',')
                    .Select(idStr => int.TryParse(idStr, out int id) ? id : (int?)null)
                    .Where(id => id.HasValue)
                    .Select(id => id!.Value)
                    .ToList();

                var selectedItems = cart.CartItems
                    .Where(ci => idList.Contains(ci.ProductId) || idList.Contains(ci.Id))
                    .ToList();

                return Ok(selectedItems);
            }
            catch (UnauthorizedAccessException ex)
            {
                return Unauthorized(new { message = ex.Message });
            }
        }
    }
}

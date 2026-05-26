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
    public class OrderController : ControllerBase
    {
        private readonly ApplicationDbContext _context;

        public OrderController(ApplicationDbContext context)
        {
            _context = context;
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

        [HttpPost("Checkout")]
        public async Task<IActionResult> Checkout([FromBody] CheckoutDto dto)
        {
            try
            {
                var userId = GetUserId();

                // Lấy giỏ hàng của người dùng
                var cart = await _context.Carts
                    .Include(c => c.CartItems)
                    .ThenInclude(ci => ci.Product)
                    .FirstOrDefaultAsync(c => c.UserId == userId);

                if (cart == null || !cart.CartItems.Any())
                {
                    return BadRequest(new { message = "Giỏ hàng trống, không thể thanh toán." });
                }

                // Tính tổng tiền đơn hàng
                decimal totalAmount = 0;
                var orderDetailsList = new List<OrderDetail>();

                foreach (var item in cart.CartItems)
                {
                    if (item.Product == null) continue;
                    
                    var price = item.Product.DiscountPrice ?? item.Product.Price;
                    var itemTotal = price * item.Quantity;
                    totalAmount += itemTotal;

                    orderDetailsList.Add(new OrderDetail
                    {
                        ProductId = item.ProductId,
                        Price = price,
                        Quantity = item.Quantity,
                        Unit = item.Product.Unit
                    });
                }

                // Tạo đơn hàng mới
                var order = new Order
                {
                    UserId = userId,
                    OrderDate = DateTime.Now,
                    FullName = dto.FullName,
                    PhoneNumber = dto.PhoneNumber,
                    Address = dto.Address,
                    Note = dto.Note,
                    TotalAmount = totalAmount,
                    Status = "Chờ xác nhận",
                    OrderDetails = orderDetailsList
                };

                _context.Orders.Add(order);
                await _context.SaveChangesAsync(); // Lưu để sinh Order.Id

                // Tạo thông tin thanh toán mặc định (COD)
                var payment = new Payment
                {
                    OrderId = order.Id,
                    PaymentMethod = "COD",
                    Amount = totalAmount,
                    Status = "Chưa thanh toán",
                    TransactionId = $"COD-{userId}-{order.Id}-{DateTime.Now.Ticks % 100000}",
                    CreatedAt = DateTime.Now,
                    Method = "COD",
                    TxnRef = $"REF-{order.Id}"
                };

                _context.Payments.Add(payment);

                // Xóa giỏ hàng sau khi đặt hàng thành công
                _context.CartItems.RemoveRange(cart.CartItems);
                cart.UpdatedAt = DateTime.Now;

                await _context.SaveChangesAsync();

                return Ok(new
                {
                    message = "Đặt hàng thành công.",
                    orderId = order.Id,
                    totalAmount = order.TotalAmount
                });
            }
            catch (UnauthorizedAccessException ex)
            {
                return Unauthorized(new { message = ex.Message });
            }
        }

        [HttpGet("MyOrders")]
        public async Task<IActionResult> GetMyOrders()
        {
            try
            {
                var userId = GetUserId();

                var orders = await _context.Orders
                    .Include(o => o.OrderDetails)
                        .ThenInclude(od => od.Product)
                            .ThenInclude(p => p.ProductImages)
                    .Where(o => o.UserId == userId)
                    .OrderByDescending(o => o.OrderDate)
                    .ToListAsync();

                var result = orders.Select(o => new
                {
                    id = o.Id,
                    status = o.Status,
                    orderDate = o.OrderDate,
                    totalAmount = o.TotalAmount,
                    fullName = o.FullName,
                    phoneNumber = o.PhoneNumber,
                    address = o.Address,
                    note = o.Note,
                    orderDetails = o.OrderDetails.Select(od => new
                    {
                        id = od.Id,
                        productId = od.ProductId,
                        quantity = od.Quantity,
                        price = od.Price,
                        productName = od.Product?.ProductName,
                        mainImage = od.Product?.MainImage ?? (od.Product?.ProductImages?.FirstOrDefault()?.ImageUrl)
                    }).ToList()
                }).ToList();

                return Ok(result);
            }
            catch (UnauthorizedAccessException ex)
            {
                return Unauthorized(new { message = ex.Message });
            }
        }

        [HttpGet("Detail/{id}")]
        [HttpGet("GetById/{id}")]
        public async Task<IActionResult> GetOrderDetail(int id)
        {
            try
            {
                var userId = GetUserId();

                var order = await _context.Orders
                    .Include(o => o.OrderDetails)
                        .ThenInclude(od => od.Product)
                            .ThenInclude(p => p.ProductImages)
                    .FirstOrDefaultAsync(o => o.Id == id && o.UserId == userId);

                if (order == null)
                {
                    return NotFound(new { message = "Không tìm thấy đơn hàng." });
                }

                var result = new
                {
                    id = order.Id,
                    status = order.Status,
                    orderDate = order.OrderDate,
                    totalAmount = order.TotalAmount,
                    fullName = order.FullName,
                    phoneNumber = order.PhoneNumber,
                    address = order.Address,
                    note = order.Note,
                    orderItems = order.OrderDetails.Select(od => new
                    {
                        id = od.Id,
                        productId = od.ProductId,
                        price = od.Price,
                        quantity = od.Quantity,
                        unit = od.Unit,
                        product = od.Product
                    }).ToList()
                };

                return Ok(result);
            }
            catch (UnauthorizedAccessException ex)
            {
                return Unauthorized(new { message = ex.Message });
            }
        }
    }
}

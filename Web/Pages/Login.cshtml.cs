using System.ComponentModel.DataAnnotations;
using System.Security.Claims;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using QuanLyBanDienThoai.BUS;
using QuanLyBanDienThoai.DTO;
namespace QuanLyBanDienThoai.Web.Pages;
[AllowAnonymous]
public class LoginModel : PageModel
{
    [BindProperty, Required] public string TenDangNhap { get; set; } = "";
    [BindProperty, Required] public string MatKhau { get; set; } = "";
    public string? Loi { get; private set; }
    public IActionResult OnGet() => User.Identity?.IsAuthenticated == true ? RedirectToPage("/HangDT") : Page();
    public async Task<IActionResult> OnPostAsync()
    {
        if (!ModelState.IsValid) return Page();
        var loi = new TaiKhoanBUS().DangNhapAdmin(TenDangNhap, MatKhau, out var tk);
        if (loi != "") { Loi = loi; return Page(); }
        var claims = new[] { new Claim(ClaimTypes.Name, tk.TenDangNhap), new Claim(ClaimTypes.Role, VaiTroTK.Admin) };
        await HttpContext.SignInAsync(CookieAuthenticationDefaults.AuthenticationScheme,
            new ClaimsPrincipal(new ClaimsIdentity(claims, CookieAuthenticationDefaults.AuthenticationScheme)));
        return RedirectToPage("/HangDT");
    }
}

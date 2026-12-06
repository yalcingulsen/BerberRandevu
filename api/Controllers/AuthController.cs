using System.Security.Claims;
using BerberRandevu.Api.Data;
using BerberRandevu.Api.Dtos;
using BerberRandevu.Api.Models;
using BerberRandevu.Api.Servisler;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace BerberRandevu.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
public class AuthController : ControllerBase
{
    private readonly BerberDbContext _db;
    private readonly TokenServisi _tokenServisi;

    // Şifreler düz yazı olarak saklanmaz, tek yönlü hash'e çevrilir
    private readonly PasswordHasher<Kullanici> _sifreleyici = new();

    public AuthController(BerberDbContext db, TokenServisi tokenServisi)
    {
        _db = db;
        _tokenServisi = tokenServisi;
    }

    public static KullaniciDto DtoyaCevir(Kullanici k) => new()
    {
        Id = k.Id,
        AdSoyad = k.AdSoyad,
        Email = k.Email,
        Telefon = k.Telefon,
        Rol = k.Rol.ToString(),
        KayitTarihi = k.KayitTarihi
    };

    private TokenCevabiDto CevapHazirla(Kullanici k)
    {
        var (token, bitis) = _tokenServisi.Uret(k);
        return new TokenCevabiDto { Token = token, GecerlilikSonu = bitis, Kullanici = DtoyaCevir(k) };
    }

    // KAYIT: yeni kullanıcı her zaman Müşteri rolüyle açılır
    [HttpPost("kayit")]
    public async Task<ActionResult<TokenCevabiDto>> Kayit(KayitDto dto)
    {
        var email = dto.Email.Trim().ToLowerInvariant();

        if (await _db.Kullanicilar.AnyAsync(k => k.Email == email))
        {
            return Conflict(new { mesaj = "Bu e-posta ile daha önce kayıt olunmuş." });
        }

        var kullanici = new Kullanici
        {
            AdSoyad = dto.AdSoyad.Trim(),
            Email = email,
            Telefon = string.IsNullOrWhiteSpace(dto.Telefon) ? null : dto.Telefon.Trim(),
            Rol = Rol.Musteri
        };
        kullanici.SifreHash = _sifreleyici.HashPassword(kullanici, dto.Sifre);

        _db.Kullanicilar.Add(kullanici);
        await _db.SaveChangesAsync();

        return Ok(CevapHazirla(kullanici));
    }

    // GİRİŞ: e-posta ve şifre doğruysa token döner
    [HttpPost("giris")]
    public async Task<ActionResult<TokenCevabiDto>> Giris(GirisDto dto)
    {
        var email = dto.Email.Trim().ToLowerInvariant();
        var kullanici = await _db.Kullanicilar.FirstOrDefaultAsync(k => k.Email == email);

        // Hangisinin yanlış olduğunu söylemiyoruz, tahmin etmeyi zorlaştırır
        if (kullanici == null ||
            _sifreleyici.VerifyHashedPassword(kullanici, kullanici.SifreHash, dto.Sifre) == PasswordVerificationResult.Failed)
        {
            return Unauthorized(new { mesaj = "E-posta veya şifre hatalı." });
        }

        return Ok(CevapHazirla(kullanici));
    }

    // BEN: token ile gelen kullanıcının bilgileri (token yoksa 401)
    [Authorize]
    [HttpGet("ben")]
    public async Task<ActionResult<KullaniciDto>> Ben()
    {
        var id = int.Parse(User.FindFirstValue("sub")!);
        var kullanici = await _db.Kullanicilar.FindAsync(id);
        if (kullanici == null)
        {
            return Unauthorized(new { mesaj = "Kullanıcı bulunamadı, tekrar giriş yapın." });
        }
        return Ok(DtoyaCevir(kullanici));
    }
}

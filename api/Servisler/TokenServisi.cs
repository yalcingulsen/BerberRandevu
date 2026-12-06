using System.Security.Claims;
using System.Text;
using BerberRandevu.Api.Models;
using Microsoft.IdentityModel.JsonWebTokens;
using Microsoft.IdentityModel.Tokens;

namespace BerberRandevu.Api.Servisler;

// Giriş yapan kullanıcıya JWT (token) üretir.
// Token'ın içinde kullanıcının id'si, adı, e-postası ve rolü yazar.
public class TokenServisi
{
    public const string Yayinci = "BerberRandevu.Api";
    public const string Hedef = "BerberRandevu.Mobil";
    public static readonly TimeSpan GecerlilikSuresi = TimeSpan.FromDays(7);

    private readonly SymmetricSecurityKey _anahtar;

    public TokenServisi(IConfiguration ayarlar)
    {
        _anahtar = AnahtariOku(ayarlar);
    }

    // Anahtar depoda değil, user-secrets içinde duruyor
    public static SymmetricSecurityKey AnahtariOku(IConfiguration ayarlar)
    {
        var anahtar = ayarlar["Jwt:Anahtar"];
        if (string.IsNullOrWhiteSpace(anahtar) || anahtar.Length < 32)
        {
            throw new InvalidOperationException(
                "Jwt:Anahtar bulunamadı ya da 32 karakterden kısa. README'deki user-secrets adımına bakın.");
        }
        return new SymmetricSecurityKey(Encoding.UTF8.GetBytes(anahtar));
    }

    public (string Token, DateTime GecerlilikSonu) Uret(Kullanici kullanici)
    {
        var bitis = DateTime.UtcNow.Add(GecerlilikSuresi);

        var bilgiler = new ClaimsIdentity(new[]
        {
            new Claim("sub", kullanici.Id.ToString()),
            new Claim("email", kullanici.Email),
            new Claim("name", kullanici.AdSoyad),
            new Claim("role", kullanici.Rol.ToString())
        });

        var tarif = new SecurityTokenDescriptor
        {
            Subject = bilgiler,
            Issuer = Yayinci,
            Audience = Hedef,
            Expires = bitis,
            SigningCredentials = new SigningCredentials(_anahtar, SecurityAlgorithms.HmacSha256)
        };

        var token = new JsonWebTokenHandler().CreateToken(tarif);
        return (token, bitis);
    }
}

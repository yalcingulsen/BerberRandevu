using BerberRandevu.Api.Data;
using BerberRandevu.Api.Models;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;

namespace BerberRandevu.Api.Servisler;

// API açılırken veritabanında hiç Admin yoksa bir tane oluşturur.
// Admin şifresi depoda değil, user-secrets içinde (Admin:Sifre).
public static class AdminOlusturucu
{
    public const string AdminEmail = "admin@berberrandevu.com";

    public static async Task CalistirAsync(IServiceProvider servisler)
    {
        using var kapsam = servisler.CreateScope();
        var db = kapsam.ServiceProvider.GetRequiredService<BerberDbContext>();
        var ayarlar = kapsam.ServiceProvider.GetRequiredService<IConfiguration>();
        var log = kapsam.ServiceProvider.GetRequiredService<ILogger<Program>>();

        if (await db.Kullanicilar.AnyAsync(k => k.Rol == Rol.Admin))
        {
            return;
        }

        var sifre = ayarlar["Admin:Sifre"];
        if (string.IsNullOrWhiteSpace(sifre))
        {
            log.LogWarning("Admin:Sifre ayarlanmamış, Admin kullanıcısı oluşturulmadı.");
            return;
        }

        var admin = new Kullanici
        {
            AdSoyad = "Yönetici",
            Email = AdminEmail,
            Rol = Rol.Admin
        };
        admin.SifreHash = new PasswordHasher<Kullanici>().HashPassword(admin, sifre);

        db.Kullanicilar.Add(admin);
        await db.SaveChangesAsync();
        log.LogInformation("Admin kullanıcısı oluşturuldu: {Email}", AdminEmail);
    }
}

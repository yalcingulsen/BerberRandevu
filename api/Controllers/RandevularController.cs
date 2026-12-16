using System.Security.Claims;
using BerberRandevu.Api.Data;
using BerberRandevu.Api.Dtos;
using BerberRandevu.Api.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace BerberRandevu.Api.Controllers;

// Randevu işlemleri. Boş saatlere herkes bakabilir,
// randevu almak, listelemek ve iptal etmek için giriş gerekir.
// Tüm randevuları görmek ve durum değiştirmek sadece Admin'e açık.
[ApiController]
[Route("api/[controller]")]
[Authorize]
public class RandevularController : ControllerBase
{
    // Boş saatler bu aralıkla gösterilir: 09:00, 09:30, 10:00 ...
    private const int AralikDakika = 30;

    private readonly BerberDbContext _db;

    public RandevularController(BerberDbContext db)
    {
        _db = db;
    }

    private int KullaniciId => int.Parse(User.FindFirstValue("sub")!);

    private static DateTime Simdi => DateTime.Now;

    // BOŞ SAATLER: berberin o günkü çalışma saatleri içinden,
    // dolu randevularla çakışmayan ve geçmemiş saatler
    [AllowAnonymous]
    [HttpGet("bos-saatler")]
    public async Task<ActionResult<List<string>>> BosSaatler(
        [FromQuery] int berberId, [FromQuery] int hizmetId, [FromQuery] DateOnly tarih)
    {
        var berber = await _db.Berberler
            .Include(b => b.CalismaSaatleri)
            .FirstOrDefaultAsync(b => b.Id == berberId && b.AktifMi);
        if (berber == null)
        {
            return NotFound(new { mesaj = "Berber bulunamadı." });
        }

        var hizmet = await _db.Hizmetler.FindAsync(hizmetId);
        if (hizmet == null)
        {
            return NotFound(new { mesaj = "Hizmet bulunamadı." });
        }

        var calisma = berber.CalismaSaatleri.FirstOrDefault(c => c.Gun == tarih.DayOfWeek);
        if (calisma == null)
        {
            // Berber o gün çalışmıyor (ör. Pazar)
            return Ok(new List<string>());
        }

        var doluAraliklar = await DoluAraliklariGetir(berberId, tarih);
        var bugun = DateOnly.FromDateTime(Simdi);
        var suAnkiSaat = TimeOnly.FromDateTime(Simdi);

        var bosSaatler = new List<string>();
        var saat = calisma.BaslangicSaati;
        while (saat.AddMinutes(hizmet.SureDakika) <= calisma.BitisSaati && saat >= calisma.BaslangicSaati)
        {
            var bitis = saat.AddMinutes(hizmet.SureDakika);
            var gecmisMi = tarih < bugun || (tarih == bugun && saat <= suAnkiSaat);

            if (!gecmisMi && !Cakisiyor(saat, bitis, doluAraliklar))
            {
                bosSaatler.Add(saat.ToString("HH:mm"));
            }

            var sonraki = saat.AddMinutes(AralikDakika);
            if (sonraki < saat) break; // gece yarısını geçtiyse dur
            saat = sonraki;
        }

        return Ok(bosSaatler);
    }

    // RANDEVU AL: tüm kontroller tekrar yapılır, çünkü ekranda gösterilen
    // saat bu arada başka biri tarafından alınmış olabilir
    [HttpPost]
    public async Task<ActionResult<RandevuDto>> Olustur(RandevuOlusturDto dto)
    {
        var tarih = dto.Tarih!.Value;
        var saat = TimeOnly.Parse(dto.Saat);

        var berber = await _db.Berberler
            .Include(b => b.CalismaSaatleri)
            .FirstOrDefaultAsync(b => b.Id == dto.BerberId && b.AktifMi);
        if (berber == null)
        {
            return NotFound(new { mesaj = "Berber bulunamadı." });
        }

        var hizmet = await _db.Hizmetler.FindAsync(dto.HizmetId);
        if (hizmet == null)
        {
            return NotFound(new { mesaj = "Hizmet bulunamadı." });
        }

        if (tarih.ToDateTime(saat) <= Simdi)
        {
            return BadRequest(new { mesaj = "Geçmiş bir saate randevu alınamaz." });
        }

        var bitis = saat.AddMinutes(hizmet.SureDakika);
        var calisma = berber.CalismaSaatleri.FirstOrDefault(c => c.Gun == tarih.DayOfWeek);
        if (calisma == null || saat < calisma.BaslangicSaati || bitis > calisma.BitisSaati || bitis < saat)
        {
            return BadRequest(new { mesaj = "Seçilen saat berberin çalışma saatleri dışında." });
        }

        // ÇAKIŞMA KONTROLÜ: yeni randevu, o günkü dolu randevulardan biriyle üst üste biniyor mu?
        var doluAraliklar = await DoluAraliklariGetir(berber.Id, tarih);
        if (Cakisiyor(saat, bitis, doluAraliklar))
        {
            return Conflict(new { mesaj = "Bu saat dolu, lütfen başka bir saat seçin." });
        }

        var randevu = new Randevu
        {
            KullaniciId = KullaniciId,
            BerberId = berber.Id,
            HizmetId = hizmet.Id,
            Tarih = tarih,
            BaslangicSaati = saat,
            Durum = RandevuDurumu.Bekliyor,
            Not = string.IsNullOrWhiteSpace(dto.Not) ? null : dto.Not.Trim()
        };

        _db.Randevular.Add(randevu);
        try
        {
            await _db.SaveChangesAsync();
        }
        catch (DbUpdateException)
        {
            // Aynı anda iki kişi aynı saate bastıysa veritabanındaki tekil indeks engeller
            return Conflict(new { mesaj = "Bu saat az önce doldu, lütfen başka bir saat seçin." });
        }

        randevu.Berber = berber;
        randevu.Hizmet = hizmet;
        return Ok(DtoyaCevir(randevu));
    }

    // RANDEVULARIM: giriş yapan kullanıcının randevuları, en yenisi üstte
    [HttpGet("benim")]
    public async Task<ActionResult<List<RandevuDto>>> Benim()
    {
        var randevular = await _db.Randevular
            .Include(r => r.Berber)
            .Include(r => r.Hizmet)
            .Where(r => r.KullaniciId == KullaniciId)
            .OrderByDescending(r => r.Tarih)
            .ThenByDescending(r => r.BaslangicSaati)
            .ToListAsync();

        return Ok(randevular.Select(DtoyaCevir));
    }

    // İPTAL: randevu silinmez, durumu "Iptal" olur. Böylece geçmişte kalır
    // ve o saat başkası için tekrar boşa çıkar.
    [HttpPut("{id}/iptal")]
    public async Task<ActionResult<RandevuDto>> IptalEt(int id)
    {
        var randevu = await _db.Randevular
            .Include(r => r.Berber)
            .Include(r => r.Hizmet)
            .FirstOrDefaultAsync(r => r.Id == id);
        if (randevu == null)
        {
            return NotFound(new { mesaj = "Randevu bulunamadı." });
        }

        // Müşteri sadece kendi randevusunu iptal edebilir, Admin hepsini
        if (randevu.KullaniciId != KullaniciId && !User.IsInRole("Admin"))
        {
            return Forbid();
        }

        if (!IptalEdilebilirMi(randevu))
        {
            return BadRequest(new { mesaj = "Bu randevu iptal edilemez (geçmiş ya da zaten iptal edilmiş)." });
        }

        randevu.Durum = RandevuDurumu.Iptal;
        await _db.SaveChangesAsync();
        return Ok(DtoyaCevir(randevu));
    }

    // ---- 7. hafta: Admin işlemleri ----

    // TÜM RANDEVULAR (sadece Admin): istenirse duruma göre süzülür, ör. ?durum=Bekliyor
    [Authorize(Roles = "Admin")]
    [HttpGet]
    public async Task<ActionResult<List<RandevuDto>>> Tumu([FromQuery] RandevuDurumu? durum)
    {
        var sorgu = _db.Randevular
            .Include(r => r.Berber)
            .Include(r => r.Hizmet)
            .Include(r => r.Kullanici)
            .AsQueryable();

        if (durum != null)
        {
            sorgu = sorgu.Where(r => r.Durum == durum);
        }

        var randevular = await sorgu
            .OrderByDescending(r => r.Tarih)
            .ThenByDescending(r => r.BaslangicSaati)
            .ToListAsync();

        return Ok(randevular.Select(DtoyaCevir));
    }

    // DURUM DEĞİŞTİR (sadece Admin): Bekliyor -> Onaylandi -> Tamamlandi, ya da Iptal
    [Authorize(Roles = "Admin")]
    [HttpPut("{id}/durum")]
    public async Task<ActionResult<RandevuDto>> DurumDegistir(int id, DurumDegistirDto dto)
    {
        var randevu = await _db.Randevular
            .Include(r => r.Berber)
            .Include(r => r.Hizmet)
            .Include(r => r.Kullanici)
            .FirstOrDefaultAsync(r => r.Id == id);
        if (randevu == null)
        {
            return NotFound(new { mesaj = "Randevu bulunamadı." });
        }

        var yeniDurum = dto.Durum!.Value;
        if (!GecisUygunMu(randevu.Durum, yeniDurum))
        {
            return BadRequest(new
            {
                mesaj = $"Randevu \"{DurumAdi(randevu.Durum)}\" durumundayken \"{DurumAdi(yeniDurum)}\" yapılamaz."
            });
        }

        randevu.Durum = yeniDurum;
        await _db.SaveChangesAsync();
        return Ok(DtoyaCevir(randevu));
    }

    // Hangi durumdan hangisine geçilebilir?
    // İptal edilen ve tamamlanan randevu bir daha değişmez.
    private static bool GecisUygunMu(RandevuDurumu eski, RandevuDurumu yeni) => (eski, yeni) switch
    {
        (RandevuDurumu.Bekliyor, RandevuDurumu.Onaylandi) => true,
        (RandevuDurumu.Bekliyor, RandevuDurumu.Iptal) => true,
        (RandevuDurumu.Onaylandi, RandevuDurumu.Tamamlandi) => true,
        (RandevuDurumu.Onaylandi, RandevuDurumu.Iptal) => true,
        _ => false
    };

    private static string DurumAdi(RandevuDurumu d) => d switch
    {
        RandevuDurumu.Bekliyor => "Bekliyor",
        RandevuDurumu.Onaylandi => "Onaylandı",
        RandevuDurumu.Iptal => "İptal",
        RandevuDurumu.Tamamlandi => "Tamamlandı",
        _ => d.ToString()
    };

    // O gün o berberin iptal edilmemiş randevularının başlangıç-bitiş saatleri
    private async Task<List<(TimeOnly Baslangic, TimeOnly Bitis)>> DoluAraliklariGetir(int berberId, DateOnly tarih)
    {
        var randevular = await _db.Randevular
            .Include(r => r.Hizmet)
            .Where(r => r.BerberId == berberId && r.Tarih == tarih && r.Durum != RandevuDurumu.Iptal)
            .ToListAsync();

        return randevular
            .Select(r => (r.BaslangicSaati, r.BaslangicSaati.AddMinutes(r.Hizmet!.SureDakika)))
            .ToList();
    }

    // İki zaman aralığı üst üste biniyor mu?
    // Örnek: 10:00-10:45 ile 10:30-11:00 çakışır, 10:00-10:30 ile 10:30-11:00 çakışmaz.
    private static bool Cakisiyor(TimeOnly baslangic, TimeOnly bitis, List<(TimeOnly Baslangic, TimeOnly Bitis)> dolular)
        => dolular.Any(d => baslangic < d.Bitis && d.Baslangic < bitis);

    private static bool IptalEdilebilirMi(Randevu r)
        => (r.Durum == RandevuDurumu.Bekliyor || r.Durum == RandevuDurumu.Onaylandi)
           && r.Tarih.ToDateTime(r.BaslangicSaati) > Simdi;

    private static RandevuDto DtoyaCevir(Randevu r) => new()
    {
        Id = r.Id,
        BerberId = r.BerberId,
        BerberAdi = r.Berber?.AdSoyad ?? string.Empty,
        MusteriAdi = r.Kullanici?.AdSoyad,
        HizmetId = r.HizmetId,
        HizmetAdi = r.Hizmet?.Ad ?? string.Empty,
        SureDakika = r.Hizmet?.SureDakika ?? 0,
        Fiyat = r.Hizmet?.Fiyat ?? 0,
        Tarih = r.Tarih.ToString("yyyy-MM-dd"),
        BaslangicSaati = r.BaslangicSaati.ToString("HH:mm"),
        BitisSaati = r.BaslangicSaati.AddMinutes(r.Hizmet?.SureDakika ?? 0).ToString("HH:mm"),
        Durum = r.Durum.ToString(),
        Not = r.Not,
        IptalEdilebilir = IptalEdilebilirMi(r)
    };
}

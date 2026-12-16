using System.ComponentModel.DataAnnotations;
using BerberRandevu.Api.Models;

namespace BerberRandevu.Api.Dtos;

// Müşterinin randevu alırken API'ye gönderdiği bilgi
public class RandevuOlusturDto
{
    [Range(1, int.MaxValue, ErrorMessage = "Berber seçilmedi.")]
    public int BerberId { get; set; }

    [Range(1, int.MaxValue, ErrorMessage = "Hizmet seçilmedi.")]
    public int HizmetId { get; set; }

    [Required(ErrorMessage = "Tarih seçilmedi.")]
    public DateOnly? Tarih { get; set; }

    // "14:30" biçiminde
    [Required(ErrorMessage = "Saat seçilmedi.")]
    [RegularExpression(@"^([01]\d|2[0-3]):[0-5]\d$", ErrorMessage = "Saat 14:30 biçiminde olmalı.")]
    public string Saat { get; set; } = string.Empty;

    [StringLength(300, ErrorMessage = "Not en fazla 300 karakter olabilir.")]
    public string? Not { get; set; }
}

// API'nin dışarıya gönderdiği randevu bilgisi
public class RandevuDto
{
    public int Id { get; set; }
    public int BerberId { get; set; }
    public string BerberAdi { get; set; } = string.Empty;
    // Sadece Admin listesinde dolu gelir
    public string? MusteriAdi { get; set; }
    public int HizmetId { get; set; }
    public string HizmetAdi { get; set; } = string.Empty;
    public int SureDakika { get; set; }
    public decimal Fiyat { get; set; }
    public string Tarih { get; set; } = string.Empty;
    public string BaslangicSaati { get; set; } = string.Empty;
    public string BitisSaati { get; set; } = string.Empty;
    public string Durum { get; set; } = string.Empty;
    public string? Not { get; set; }
    public bool IptalEdilebilir { get; set; }
}

// Admin'in randevu durumunu değiştirirken gönderdiği bilgi: { "durum": "Onaylandi" }
public class DurumDegistirDto
{
    [Required(ErrorMessage = "Durum seçilmedi.")]
    public RandevuDurumu? Durum { get; set; }
}

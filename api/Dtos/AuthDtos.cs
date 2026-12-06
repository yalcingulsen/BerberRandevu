using System.ComponentModel.DataAnnotations;

namespace BerberRandevu.Api.Dtos;

// Kayıt olurken uygulamadan gelen bilgi
public class KayitDto
{
    [Required(ErrorMessage = "Ad soyad boş olamaz.")]
    [StringLength(100, MinimumLength = 3, ErrorMessage = "Ad soyad 3 ile 100 karakter arasında olmalı.")]
    public string AdSoyad { get; set; } = string.Empty;

    [Required(ErrorMessage = "E-posta boş olamaz.")]
    [EmailAddress(ErrorMessage = "Geçerli bir e-posta adresi girin.")]
    [StringLength(150, ErrorMessage = "E-posta en fazla 150 karakter olabilir.")]
    public string Email { get; set; } = string.Empty;

    [Required(ErrorMessage = "Şifre boş olamaz.")]
    [StringLength(50, MinimumLength = 6, ErrorMessage = "Şifre en az 6 karakter olmalı.")]
    [RegularExpression(@"^(?=.*[A-Za-zÇĞİÖŞÜçğıöşü])(?=.*\d).+$", ErrorMessage = "Şifrede en az bir harf ve bir rakam olmalı.")]
    public string Sifre { get; set; } = string.Empty;

    [RegularExpression(@"^0\d{3} ?\d{3} ?\d{2} ?\d{2}$", ErrorMessage = "Telefon 0555 111 22 33 biçiminde olmalı.")]
    public string? Telefon { get; set; }
}

// Giriş yaparken gelen bilgi
public class GirisDto
{
    [Required(ErrorMessage = "E-posta boş olamaz.")]
    [EmailAddress(ErrorMessage = "Geçerli bir e-posta adresi girin.")]
    public string Email { get; set; } = string.Empty;

    [Required(ErrorMessage = "Şifre boş olamaz.")]
    public string Sifre { get; set; } = string.Empty;
}

// Kullanıcı bilgisi (şifre asla dışarı gönderilmez)
public class KullaniciDto
{
    public int Id { get; set; }
    public string AdSoyad { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public string? Telefon { get; set; }
    public string Rol { get; set; } = string.Empty;
    public DateTime KayitTarihi { get; set; }
}

// Giriş ve kayıttan sonra dönen cevap: token + kullanıcı
public class TokenCevabiDto
{
    public string Token { get; set; } = string.Empty;
    public DateTime GecerlilikSonu { get; set; }
    public KullaniciDto Kullanici { get; set; } = new();
}

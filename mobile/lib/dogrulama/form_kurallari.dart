// Formlardaki kurallar. API'deki kurallarla aynı (KayitDto, GirisDto).
// Hata yoksa null döner, varsa ekranda kutunun altında yazacak mesajı.
class FormKurallari {
  static final _emailDeseni = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _telefonDeseni = RegExp(r'^0\d{3} ?\d{3} ?\d{2} ?\d{2}$');
  static final _harfDeseni = RegExp(r'[A-Za-zÇĞİÖŞÜçğıöşü]');
  static final _rakamDeseni = RegExp(r'\d');

  static String? adSoyad(String? deger) {
    final d = deger?.trim() ?? '';
    if (d.isEmpty) return 'Ad soyad boş olamaz.';
    if (d.length < 3) return 'Ad soyad en az 3 karakter olmalı.';
    return null;
  }

  static String? email(String? deger) {
    final d = deger?.trim() ?? '';
    if (d.isEmpty) return 'E-posta boş olamaz.';
    if (!_emailDeseni.hasMatch(d)) return 'Geçerli bir e-posta adresi girin.';
    return null;
  }

  static String? telefon(String? deger) {
    final d = deger?.trim() ?? '';
    if (d.isEmpty) return null; // telefon zorunlu değil
    if (!_telefonDeseni.hasMatch(d)) {
      return 'Telefon 0555 111 22 33 biçiminde olmalı.';
    }
    return null;
  }

  // Girişte sadece boş mu diye bakılır
  static String? sifreBosMu(String? deger) {
    if ((deger ?? '').isEmpty) return 'Şifre boş olamaz.';
    return null;
  }

  // Kayıtta şifre kuralları
  static String? yeniSifre(String? deger) {
    final d = deger ?? '';
    if (d.isEmpty) return 'Şifre boş olamaz.';
    if (d.length < 6) return 'Şifre en az 6 karakter olmalı.';
    if (!_harfDeseni.hasMatch(d) || !_rakamDeseni.hasMatch(d)) {
      return 'Şifrede en az bir harf ve bir rakam olmalı.';
    }
    return null;
  }
}

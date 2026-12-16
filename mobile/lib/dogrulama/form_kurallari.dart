// Formlardaki kurallar. API'deki kurallarla aynı
// (KayitDto, GirisDto, BerberKaydetDto, HizmetKaydetDto).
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

  // ---- Yönetim formları (7. hafta) ----

  static String? uzmanlik(String? deger) {
    if ((deger?.trim() ?? '').length > 100) {
      return 'Uzmanlık en fazla 100 karakter olabilir.';
    }
    return null;
  }

  static String? fotoUrl(String? deger) {
    final d = deger?.trim() ?? '';
    if (d.isEmpty) return null; // zorunlu değil
    final adres = Uri.tryParse(d);
    if (adres == null ||
        !(adres.scheme == 'http' || adres.scheme == 'https') ||
        adres.host.isEmpty) {
      return 'Fotoğraf adresi http:// ya da https:// ile başlamalı.';
    }
    if (d.length > 300) {
      return 'Fotoğraf adresi en fazla 300 karakter olabilir.';
    }
    return null;
  }

  static String? hizmetAdi(String? deger) {
    final d = deger?.trim() ?? '';
    if (d.isEmpty) return 'Hizmet adı boş olamaz.';
    if (d.length < 2) return 'Hizmet adı en az 2 karakter olmalı.';
    if (d.length > 100) return 'Hizmet adı en fazla 100 karakter olabilir.';
    return null;
  }

  static String? aciklama(String? deger) {
    if ((deger?.trim() ?? '').length > 300) {
      return 'Açıklama en fazla 300 karakter olabilir.';
    }
    return null;
  }

  static String? sure(String? deger) {
    final d = deger?.trim() ?? '';
    if (d.isEmpty) return 'Süre boş olamaz.';
    final sayi = int.tryParse(d);
    if (sayi == null) return 'Süre tam sayı olmalı (dakika).';
    if (sayi < 5 || sayi > 240) return 'Süre 5 ile 240 dakika arasında olmalı.';
    return null;
  }

  static String? fiyat(String? deger) {
    final d = deger?.trim() ?? '';
    if (d.isEmpty) return 'Fiyat boş olamaz.';
    final sayi = sayiyaCevir(d);
    if (sayi == null) return 'Fiyat sayı olmalı.';
    if (sayi < 1 || sayi > 10000) {
      return 'Fiyat 1 ile 10000 TL arasında olmalı.';
    }
    return null;
  }

  // "250,50" de yazılsa "250.50" de yazılsa sayıya çevirir
  static double? sayiyaCevir(String d) =>
      double.tryParse(d.trim().replaceAll(',', '.'));
}

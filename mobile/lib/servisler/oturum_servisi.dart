import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../modeller/kullanici.dart';
import 'api_servisi.dart';

// Kim giriş yaptı, token ne, bunları tutan sınıf.
// Token telefonda güvenli depoda (flutter_secure_storage) saklanır,
// uygulama kapanıp açılınca tekrar giriş yapmak gerekmez.
class OturumServisi extends ChangeNotifier {
  OturumServisi._();
  static final OturumServisi instance = OturumServisi._();

  static const _tokenAnahtari = 'token';
  static const _kullaniciAnahtari = 'kullanici';
  final _depo = const FlutterSecureStorage();

  Kullanici? _kullanici;
  Kullanici? get kullanici => _kullanici;
  bool get girisYapildi => _kullanici != null;

  // Uygulama açılırken bir kez çağrılır
  Future<void> baslat() async {
    try {
      final token = await _depo.read(key: _tokenAnahtari);
      final kullaniciJson = await _depo.read(key: _kullaniciAnahtari);
      if (token == null || kullaniciJson == null) return;

      ApiServisi.instance.token = token;
      _kullanici = Kullanici.fromJson(
        jsonDecode(kullaniciJson) as Map<String, dynamic>,
      );
      notifyListeners();
    } catch (_) {
      // Depo okunamadıysa giriş yapılmamış say
      await cikisYap();
      return;
    }

    // Token hâlâ geçerli mi? Süresi dolduysa API 401 der, çıkış yapılır.
    try {
      _kullanici = await ApiServisi.instance.ben();
      notifyListeners();
    } on YetkisizHatasi {
      await cikisYap();
    } catch (_) {
      // API kapalıysa kayıtlı bilgilerle devam et
    }
  }

  Future<void> girisYap(String email, String sifre) async {
    final cevap = await ApiServisi.instance.girisYap(email, sifre);
    await _kaydet(cevap);
  }

  Future<void> kayitOl({
    required String adSoyad,
    required String email,
    required String sifre,
    String? telefon,
  }) async {
    final cevap = await ApiServisi.instance.kayitOl(
      adSoyad: adSoyad,
      email: email,
      sifre: sifre,
      telefon: telefon,
    );
    await _kaydet(cevap);
  }

  Future<void> cikisYap() async {
    ApiServisi.instance.token = null;
    _kullanici = null;
    await _depo.delete(key: _tokenAnahtari);
    await _depo.delete(key: _kullaniciAnahtari);
    notifyListeners();
  }

  Future<void> _kaydet(TokenCevabi cevap) async {
    ApiServisi.instance.token = cevap.token;
    _kullanici = cevap.kullanici;
    await _depo.write(key: _tokenAnahtari, value: cevap.token);
    await _depo.write(
      key: _kullaniciAnahtari,
      value: jsonEncode(cevap.kullanici.toJson()),
    );
    notifyListeners();
  }
}

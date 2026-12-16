import 'package:dio/dio.dart';

import '../ayarlar/api_ayarlari.dart';
import '../modeller/berber.dart';
import '../modeller/hizmet.dart';
import '../modeller/kullanici.dart';
import '../modeller/randevu.dart';

// Giriş ve kayıttan dönen cevap: token + kullanıcı
class TokenCevabi {
  final String token;
  final Kullanici kullanici;
  const TokenCevabi(this.token, this.kullanici);

  factory TokenCevabi.fromJson(Map<String, dynamic> json) => TokenCevabi(
    json['token'] as String,
    Kullanici.fromJson(json['kullanici'] as Map<String, dynamic>),
  );
}

// API "401: giriş gerekli" dediğinde fırlatılır
class YetkisizHatasi implements Exception {
  final String mesaj;
  YetkisizHatasi(this.mesaj);
  @override
  String toString() => mesaj;
}

// Uygulamanın API ile konuştuğu tek yer.
// Ekranlar doğrudan dio kullanmaz, bu sınıfı kullanır.
class ApiServisi {
  ApiServisi._() {
    // Her isteğe, giriş yapılmışsa token eklenir:
    // Authorization: Bearer <token>
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (istek, devam) {
          if (token != null) {
            istek.headers['Authorization'] = 'Bearer $token';
          }
          devam.next(istek);
        },
      ),
    );
  }
  static final ApiServisi instance = ApiServisi._();

  // Giriş yapınca OturumServisi burayı doldurur, çıkışta boşaltır
  String? token;

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiAyarlari.adres,
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  Future<T> _istek<T>(Future<T> Function() islem) async {
    try {
      return await islem();
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw YetkisizHatasi(_hataMesaji(e));
      }
      throw Exception(_hataMesaji(e));
    }
  }

  // ---- Berberler ve hizmetler ----

  // tumu: true olunca pasif berberler de gelir (yönetim ekranı için)
  Future<List<Berber>> berberleriGetir({bool tumu = false}) => _istek(() async {
    final cevap = await _dio.get(
      '/api/Berberler',
      queryParameters: tumu ? {'tumu': true} : null,
    );
    return (cevap.data as List<dynamic>)
        .map((j) => Berber.fromJson(j as Map<String, dynamic>))
        .toList();
  });

  Future<Berber> berberGetir(int id) => _istek(() async {
    final cevap = await _dio.get('/api/Berberler/$id');
    return Berber.fromJson(cevap.data as Map<String, dynamic>);
  });

  Future<List<Hizmet>> hizmetleriGetir() => _istek(() async {
    final cevap = await _dio.get('/api/Hizmetler');
    return (cevap.data as List<dynamic>)
        .map((j) => Hizmet.fromJson(j as Map<String, dynamic>))
        .toList();
  });

  Future<Hizmet> hizmetGetir(int id) => _istek(() async {
    final cevap = await _dio.get('/api/Hizmetler/$id');
    return Hizmet.fromJson(cevap.data as Map<String, dynamic>);
  });

  // ---- Yönetim (sadece Admin) ----
  // Berber ve hizmet için: id yoksa ekle (POST), varsa güncelle (PUT)

  Future<void> berberKaydet(int? id, Map<String, dynamic> bilgi) =>
      _istek(() async {
        if (id == null) {
          await _dio.post('/api/Berberler', data: bilgi);
        } else {
          await _dio.put('/api/Berberler/$id', data: bilgi);
        }
      });

  Future<void> berberSil(int id) =>
      _istek(() => _dio.delete('/api/Berberler/$id'));

  Future<void> hizmetKaydet(int? id, Map<String, dynamic> bilgi) =>
      _istek(() async {
        if (id == null) {
          await _dio.post('/api/Hizmetler', data: bilgi);
        } else {
          await _dio.put('/api/Hizmetler/$id', data: bilgi);
        }
      });

  Future<void> hizmetSil(int id) =>
      _istek(() => _dio.delete('/api/Hizmetler/$id'));

  // Bütün müşterilerin randevuları. durum verilirse sadece o durumdakiler.
  Future<List<Randevu>> tumRandevulariGetir({String? durum}) =>
      _istek(() async {
        final cevap = await _dio.get(
          '/api/Randevular',
          queryParameters: durum == null ? null : {'durum': durum},
        );
        return (cevap.data as List<dynamic>)
            .map((j) => Randevu.fromJson(j as Map<String, dynamic>))
            .toList();
      });

  // durum: "Onaylandi", "Tamamlandi" ya da "Iptal"
  Future<Randevu> randevuDurumDegistir(int id, String durum) =>
      _istek(() async {
        final cevap = await _dio.put(
          '/api/Randevular/$id/durum',
          data: {'durum': durum},
        );
        return Randevu.fromJson(cevap.data as Map<String, dynamic>);
      });

  // ---- Giriş, kayıt, kullanıcı ----

  Future<TokenCevabi> girisYap(String email, String sifre) => _istek(() async {
    final cevap = await _dio.post(
      '/api/Auth/giris',
      data: {'email': email, 'sifre': sifre},
    );
    return TokenCevabi.fromJson(cevap.data as Map<String, dynamic>);
  });

  Future<TokenCevabi> kayitOl({
    required String adSoyad,
    required String email,
    required String sifre,
    String? telefon,
  }) => _istek(() async {
    final cevap = await _dio.post(
      '/api/Auth/kayit',
      data: {
        'adSoyad': adSoyad,
        'email': email,
        'sifre': sifre,
        'telefon': telefon,
      },
    );
    return TokenCevabi.fromJson(cevap.data as Map<String, dynamic>);
  });

  Future<Kullanici> ben() => _istek(() async {
    final cevap = await _dio.get('/api/Auth/ben');
    return Kullanici.fromJson(cevap.data as Map<String, dynamic>);
  });

  // Sadece Admin girebilir (müşteri gelirse API 403 döner)
  Future<List<Kullanici>> kullanicilariGetir() => _istek(() async {
    final cevap = await _dio.get('/api/Kullanicilar');
    return (cevap.data as List<dynamic>)
        .map((j) => Kullanici.fromJson(j as Map<String, dynamic>))
        .toList();
  });

  // ---- Randevular ----

  // Seçilen berber, hizmet ve gün için boş saatler: ["09:00", "09:30", ...]
  Future<List<String>> bosSaatleriGetir({
    required int berberId,
    required int hizmetId,
    required String tarih,
  }) => _istek(() async {
    final cevap = await _dio.get(
      '/api/Randevular/bos-saatler',
      queryParameters: {
        'berberId': berberId,
        'hizmetId': hizmetId,
        'tarih': tarih,
      },
    );
    return (cevap.data as List<dynamic>).map((s) => s as String).toList();
  });

  Future<Randevu> randevuAl({
    required int berberId,
    required int hizmetId,
    required String tarih,
    required String saat,
    String? not,
  }) => _istek(() async {
    final cevap = await _dio.post(
      '/api/Randevular',
      data: {
        'berberId': berberId,
        'hizmetId': hizmetId,
        'tarih': tarih,
        'saat': saat,
        'not': not,
      },
    );
    return Randevu.fromJson(cevap.data as Map<String, dynamic>);
  });

  Future<List<Randevu>> randevularimiGetir() => _istek(() async {
    final cevap = await _dio.get('/api/Randevular/benim');
    return (cevap.data as List<dynamic>)
        .map((j) => Randevu.fromJson(j as Map<String, dynamic>))
        .toList();
  });

  Future<Randevu> randevuIptalEt(int id) => _istek(() async {
    final cevap = await _dio.put('/api/Randevular/$id/iptal');
    return Randevu.fromJson(cevap.data as Map<String, dynamic>);
  });

  // Teknik hatayı kullanıcının anlayacağı Türkçe cümleye çevirir
  String _hataMesaji(DioException e) {
    final cevap = e.response;
    if (cevap == null) {
      return 'Sunucuya ulaşılamadı. API çalışıyor mu?';
    }
    final veri = cevap.data;
    if (veri is Map && veri['mesaj'] != null) {
      return veri['mesaj'].toString();
    }
    // Doğrulama hatası (400): API hangi alanın neden hatalı olduğunu yollar
    if (veri is Map && veri['errors'] is Map) {
      final mesajlar = (veri['errors'] as Map).values
          .expand((m) => m is List ? m : [m])
          .map((m) => m.toString());
      return mesajlar.join('\n');
    }
    if (cevap.statusCode == 401) return 'Lütfen tekrar giriş yapın.';
    if (cevap.statusCode == 403) return 'Bu işlemi sadece yönetici yapabilir.';
    return 'Bir hata oluştu (kod ${cevap.statusCode}).';
  }
}

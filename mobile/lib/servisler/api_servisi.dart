import 'package:dio/dio.dart';

import '../ayarlar/api_ayarlari.dart';
import '../modeller/berber.dart';
import '../modeller/hizmet.dart';

// Uygulamanın API ile konuştuğu tek yer.
// Ekranlar doğrudan dio kullanmaz, bu sınıfı kullanır.
class ApiServisi {
  ApiServisi._();
  static final ApiServisi instance = ApiServisi._();

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiAyarlari.adres,
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  Future<List<Berber>> berberleriGetir() async {
    try {
      final cevap = await _dio.get('/api/Berberler');
      final liste = cevap.data as List<dynamic>;
      return liste
          .map((j) => Berber.fromJson(j as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception(_hataMesaji(e));
    }
  }

  Future<Berber> berberGetir(int id) async {
    try {
      final cevap = await _dio.get('/api/Berberler/$id');
      return Berber.fromJson(cevap.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw Exception(_hataMesaji(e));
    }
  }

  Future<List<Hizmet>> hizmetleriGetir() async {
    try {
      final cevap = await _dio.get('/api/Hizmetler');
      final liste = cevap.data as List<dynamic>;
      return liste
          .map((j) => Hizmet.fromJson(j as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception(_hataMesaji(e));
    }
  }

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
    return 'Bir hata oluştu (kod ${cevap.statusCode}).';
  }
}

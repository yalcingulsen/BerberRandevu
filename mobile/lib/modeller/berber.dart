import 'calisma_saati.dart';

class Berber {
  final int id;
  final String adSoyad;
  final String? uzmanlik;
  final String? telefon;
  final String? fotoUrl;
  final bool aktifMi;

  // Listede gelmez, sadece detayda dolu gelir
  final List<CalismaSaati> calismaSaatleri;

  const Berber({
    required this.id,
    required this.adSoyad,
    this.uzmanlik,
    this.telefon,
    this.fotoUrl,
    this.aktifMi = true,
    this.calismaSaatleri = const [],
  });

  // API'den gelen JSON'u Dart nesnesine çevirir
  factory Berber.fromJson(Map<String, dynamic> json) {
    final saatler = (json['calismaSaatleri'] as List<dynamic>?) ?? [];

    return Berber(
      id: json['id'] as int,
      adSoyad: json['adSoyad'] as String,
      uzmanlik: json['uzmanlik'] as String?,
      telefon: json['telefon'] as String?,
      fotoUrl: json['fotoUrl'] as String?,
      aktifMi: json['aktifMi'] as bool? ?? true,
      calismaSaatleri: saatler
          .map((s) => CalismaSaati.fromJson(s as Map<String, dynamic>))
          .toList(),
    );
  }

  // Avatarda görünen baş harfler: "Ahmet Usta" -> "AU"
  String get basHarfler {
    final parcalar = adSoyad.trim().split(RegExp(r'\s+'));
    return parcalar
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();
  }
}

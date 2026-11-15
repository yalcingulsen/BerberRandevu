class Hizmet {
  final int id;
  final String ad;
  final String? aciklama;
  final int sureDakika;
  final double fiyat;

  const Hizmet({
    required this.id,
    required this.ad,
    this.aciklama,
    required this.sureDakika,
    required this.fiyat,
  });

  factory Hizmet.fromJson(Map<String, dynamic> json) {
    return Hizmet(
      id: json['id'] as int,
      ad: json['ad'] as String,
      aciklama: json['aciklama'] as String?,
      sureDakika: json['sureDakika'] as int,
      // Fiyat 250 de gelebilir 250.5 de, ikisini de double yapıyoruz
      fiyat: (json['fiyat'] as num).toDouble(),
    );
  }

  // 250.0 -> "250 TL", 250.5 -> "250.50 TL"
  String get fiyatYazisi {
    final yazi = fiyat == fiyat.roundToDouble()
        ? fiyat.toStringAsFixed(0)
        : fiyat.toStringAsFixed(2);
    return '$yazi TL';
  }
}

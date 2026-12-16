class Randevu {
  final int id;
  final int berberId;
  final String berberAdi;
  // Sadece yönetim ekranında dolu gelir
  final String? musteriAdi;
  final int hizmetId;
  final String hizmetAdi;
  final int sureDakika;
  final double fiyat;
  final DateTime tarih;
  final String baslangicSaati;
  final String bitisSaati;
  final String durum;
  final String? not;
  final bool iptalEdilebilir;

  const Randevu({
    required this.id,
    required this.berberId,
    required this.berberAdi,
    this.musteriAdi,
    required this.hizmetId,
    required this.hizmetAdi,
    required this.sureDakika,
    required this.fiyat,
    required this.tarih,
    required this.baslangicSaati,
    required this.bitisSaati,
    required this.durum,
    this.not,
    required this.iptalEdilebilir,
  });

  factory Randevu.fromJson(Map<String, dynamic> json) {
    return Randevu(
      id: json['id'] as int,
      berberId: json['berberId'] as int,
      berberAdi: json['berberAdi'] as String,
      musteriAdi: json['musteriAdi'] as String?,
      hizmetId: json['hizmetId'] as int,
      hizmetAdi: json['hizmetAdi'] as String,
      sureDakika: json['sureDakika'] as int,
      fiyat: (json['fiyat'] as num).toDouble(),
      // "2026-12-15" -> DateTime
      tarih: DateTime.parse(json['tarih'] as String),
      baslangicSaati: json['baslangicSaati'] as String,
      bitisSaati: json['bitisSaati'] as String,
      durum: json['durum'] as String,
      not: json['not'] as String?,
      iptalEdilebilir: json['iptalEdilebilir'] as bool,
    );
  }

  // API'deki durum adını ekranda gösterilecek Türkçe yazıya çevirir
  String get durumYazisi => switch (durum) {
    'Bekliyor' => 'Bekliyor',
    'Onaylandi' => 'Onaylandı',
    'Iptal' => 'İptal edildi',
    'Tamamlandi' => 'Tamamlandı',
    _ => durum,
  };

  bool get iptalMi => durum == 'Iptal';
}

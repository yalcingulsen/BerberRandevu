// Tarihleri Türkçe yazmak için küçük yardımcılar (ör. "15 Aralık Pazartesi")
class TarihYazisi {
  static const aylar = [
    'Ocak',
    'Şubat',
    'Mart',
    'Nisan',
    'Mayıs',
    'Haziran',
    'Temmuz',
    'Ağustos',
    'Eylül',
    'Ekim',
    'Kasım',
    'Aralık',
  ];
  static const gunler = [
    'Pazartesi',
    'Salı',
    'Çarşamba',
    'Perşembe',
    'Cuma',
    'Cumartesi',
    'Pazar',
  ];
  static const kisaGunler = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];

  // 15 Aralık Pazartesi
  static String uzun(DateTime t) =>
      '${t.day} ${aylar[t.month - 1]} ${gunler[t.weekday - 1]}';

  // API'nin beklediği biçim: 2026-12-15
  static String api(DateTime t) =>
      '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';
}

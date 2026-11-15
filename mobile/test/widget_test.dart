import 'package:flutter_test/flutter_test.dart';

import 'package:berber_randevu/main.dart';
import 'package:berber_randevu/modeller/berber.dart';
import 'package:berber_randevu/modeller/hizmet.dart';

void main() {
  testWidgets('Karşılama ekranı açılıyor', (tester) async {
    await tester.pumpWidget(const BerberRandevuApp());
    expect(find.text('Berber Randevu'), findsOneWidget);
    expect(find.text('Berberleri Gör'), findsOneWidget);
  });

  test('Berber JSON\'dan okunuyor', () {
    final berber = Berber.fromJson({
      'id': 1,
      'adSoyad': 'Ahmet Usta',
      'uzmanlik': 'Klasik kesim',
      'telefon': '0555 111 22 33',
      'fotoUrl': null,
      'aktifMi': true,
      'calismaSaatleri': [
        {'gun': 'Pazartesi', 'baslangic': '09:00', 'bitis': '19:00'},
      ],
    });
    expect(berber.adSoyad, 'Ahmet Usta');
    expect(berber.basHarfler, 'AU');
    expect(berber.calismaSaatleri.first.gun, 'Pazartesi');
  });

  test('Hizmet fiyatı yazıya çevriliyor', () {
    final hizmet = Hizmet.fromJson({
      'id': 1,
      'ad': 'Saç Kesimi',
      'aciklama': null,
      'sureDakika': 30,
      'fiyat': 250,
    });
    expect(hizmet.fiyatYazisi, '250 TL');
  });
}

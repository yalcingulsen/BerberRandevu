import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:berber_randevu/dogrulama/form_kurallari.dart';
import 'package:berber_randevu/main.dart';
import 'package:berber_randevu/modeller/berber.dart';
import 'package:berber_randevu/modeller/hizmet.dart';
import 'package:berber_randevu/modeller/kullanici.dart';

void main() {
  testWidgets('Karşılama ekranı açılıyor', (tester) async {
    await tester.pumpWidget(const BerberRandevuApp());
    expect(find.text('Berber Randevu'), findsOneWidget);
    expect(find.text('Berberleri Gör'), findsOneWidget);
    expect(find.text('Giriş Yap'), findsOneWidget);
    expect(find.text('Kayıt Ol'), findsOneWidget);
  });

  testWidgets('Boş giriş formu gönderilemiyor', (tester) async {
    await tester.pumpWidget(const BerberRandevuApp());
    await tester.tap(find.text('Giriş Yap'));
    await tester.pumpAndSettle();
    expect(find.text('Hesabın yok mu? Kayıt ol'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Giriş Yap'));
    await tester.pump();
    expect(find.text('E-posta boş olamaz.'), findsOneWidget);
    expect(find.text('Şifre boş olamaz.'), findsOneWidget);
  });

  test('Form kuralları', () {
    expect(FormKurallari.email('ali@test.com'), isNull);
    expect(FormKurallari.email('ali'), isNotNull);
    expect(FormKurallari.yeniSifre('abc123'), isNull);
    expect(FormKurallari.yeniSifre('abcdef'), isNotNull);
    expect(FormKurallari.yeniSifre('12'), isNotNull);
    expect(FormKurallari.telefon(''), isNull);
    expect(FormKurallari.telefon('0555 111 22 33'), isNull);
    expect(FormKurallari.telefon('555'), isNotNull);
  });

  test('Kullanıcı JSON\'dan okunuyor', () {
    final k = Kullanici.fromJson({
      'id': 1,
      'adSoyad': 'Yönetici',
      'email': 'admin@berberrandevu.com',
      'telefon': null,
      'rol': 'Admin',
    });
    expect(k.adminMi, isTrue);
    expect(k.rolYazisi, 'Yönetici (Admin)');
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

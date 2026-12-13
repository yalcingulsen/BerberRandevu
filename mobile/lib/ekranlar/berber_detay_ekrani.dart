import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../bilesenler/hata_gorunumu.dart';
import '../modeller/berber.dart';
import '../modeller/hizmet.dart';
import '../servisler/api_servisi.dart';

class BerberDetayEkrani extends StatefulWidget {
  final int berberId;

  const BerberDetayEkrani({super.key, required this.berberId});

  @override
  State<BerberDetayEkrani> createState() => _BerberDetayEkraniState();
}

class _BerberDetayEkraniState extends State<BerberDetayEkrani> {
  late Future<(Berber, List<Hizmet>)> _veri;

  @override
  void initState() {
    super.initState();
    _veri = _yukle();
  }

  // Berberi ve hizmetleri aynı anda ister, ikisi de gelince ekranı çizer
  Future<(Berber, List<Hizmet>)> _yukle() async {
    final berber = ApiServisi.instance.berberGetir(widget.berberId);
    final hizmetler = ApiServisi.instance.hizmetleriGetir();
    return (await berber, await hizmetler);
  }

  // Giriş yapılmadıysa yönlendirici önce giriş ekranına götürür
  void _randevuAlTiklandi() {
    context.go('/berberler/${widget.berberId}/randevu');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Berber Detayı')),
      body: FutureBuilder<(Berber, List<Hizmet>)>(
        future: _veri,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return HataGorunumu(
              mesaj: snapshot.error.toString().replaceFirst('Exception: ', ''),
              tekrarDene: () => setState(() => _veri = _yukle()),
            );
          }

          final (berber, hizmetler) = snapshot.data!;
          return _icerik(berber, hizmetler);
        },
      ),
    );
  }

  Widget _icerik(Berber berber, List<Hizmet> hizmetler) {
    final yazilar = Theme.of(context).textTheme;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Üst kısım: avatar, ad, uzmanlık, telefon
            Center(
              child: CircleAvatar(
                radius: 40,
                child: Text(berber.basHarfler, style: yazilar.headlineSmall),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              berber.adSoyad,
              textAlign: TextAlign.center,
              style: yazilar.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            if (berber.uzmanlik != null)
              Text(berber.uzmanlik!, textAlign: TextAlign.center),
            if (berber.telefon != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.phone, size: 16),
                    const SizedBox(width: 4),
                    Text(berber.telefon!),
                  ],
                ),
              ),
            const SizedBox(height: 24),

            // Çalışma saatleri
            Text('Çalışma saatleri', style: yazilar.titleMedium),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  for (final saat in berber.calismaSaatleri)
                    ListTile(
                      dense: true,
                      title: Text(saat.gun),
                      trailing: Text('${saat.baslangic} - ${saat.bitis}'),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Hizmetler
            Text('Hizmetler', style: yazilar.titleMedium),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  for (final hizmet in hizmetler)
                    ListTile(
                      title: Text(hizmet.ad),
                      subtitle: Text('${hizmet.sureDakika} dakika'),
                      trailing: Text(
                        hizmet.fiyatYazisi,
                        style: yazilar.titleSmall,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            FilledButton.icon(
              onPressed: _randevuAlTiklandi,
              icon: const Icon(Icons.calendar_month),
              label: const Text('Randevu Al'),
            ),
          ],
        ),
      ),
    );
  }
}

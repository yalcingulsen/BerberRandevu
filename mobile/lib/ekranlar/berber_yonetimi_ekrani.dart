import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../bilesenler/hata_gorunumu.dart';
import '../bilesenler/mesaj.dart';
import '../modeller/berber.dart';
import '../servisler/api_servisi.dart';

// Admin: berber listesi (pasifler dahil), ekle, düzenle, sil
class BerberYonetimiEkrani extends StatefulWidget {
  const BerberYonetimiEkrani({super.key});

  @override
  State<BerberYonetimiEkrani> createState() => _BerberYonetimiEkraniState();
}

class _BerberYonetimiEkraniState extends State<BerberYonetimiEkrani> {
  late Future<List<Berber>> _berberler;

  @override
  void initState() {
    super.initState();
    _berberler = ApiServisi.instance.berberleriGetir(tumu: true);
  }

  void _yenile() {
    setState(() {
      _berberler = ApiServisi.instance.berberleriGetir(tumu: true);
    });
  }

  // Form ekranını aç, kaydedip dönülürse listeyi yenile
  Future<void> _formuAc(String adres) async {
    final kaydedildi = await context.push<bool>(adres);
    if (kaydedildi == true) _yenile();
  }

  Future<void> _sil(Berber b) async {
    final eminMi = await onayIste(
      context,
      baslik: 'Berber silinsin mi?',
      icerik: b.adSoyad,
      evet: 'Sil',
    );
    if (!eminMi || !mounted) return;

    try {
      await ApiServisi.instance.berberSil(b.id);
      if (!mounted) return;
      mesajGoster(context, '${b.adSoyad} silindi.');
      _yenile();
    } catch (e) {
      // Ör. "Bu berberin randevuları var, silinemez..."
      if (mounted) mesajGoster(context, hataYazisi(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Berber Yönetimi')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _formuAc('/yonetim/berberler/yeni'),
        icon: const Icon(Icons.add),
        label: const Text('Berber Ekle'),
      ),
      body: FutureBuilder<List<Berber>>(
        future: _berberler,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return HataGorunumu(
              mesaj: hataYazisi(snapshot.error!),
              tekrarDene: _yenile,
            );
          }
          final berberler = snapshot.data ?? [];
          if (berberler.isEmpty) {
            return const Center(child: Text('Henüz berber yok.'));
          }
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                itemCount: berberler.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final b = berberler[i];
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(child: Text(b.basHarfler)),
                      title: Text(b.adSoyad),
                      subtitle: Text(
                        b.aktifMi
                            ? (b.uzmanlik ?? '')
                            : 'Pasif · müşteriler görmüyor',
                      ),
                      onTap: () => _formuAc('/yonetim/berberler/${b.id}'),
                      trailing: IconButton(
                        tooltip: 'Sil',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _sil(b),
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

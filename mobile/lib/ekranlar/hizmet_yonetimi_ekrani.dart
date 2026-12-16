import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../bilesenler/hata_gorunumu.dart';
import '../bilesenler/mesaj.dart';
import '../modeller/hizmet.dart';
import '../servisler/api_servisi.dart';

// Admin: hizmet listesi, ekle, düzenle, sil
class HizmetYonetimiEkrani extends StatefulWidget {
  const HizmetYonetimiEkrani({super.key});

  @override
  State<HizmetYonetimiEkrani> createState() => _HizmetYonetimiEkraniState();
}

class _HizmetYonetimiEkraniState extends State<HizmetYonetimiEkrani> {
  late Future<List<Hizmet>> _hizmetler;

  @override
  void initState() {
    super.initState();
    _hizmetler = ApiServisi.instance.hizmetleriGetir();
  }

  void _yenile() {
    setState(() => _hizmetler = ApiServisi.instance.hizmetleriGetir());
  }

  Future<void> _formuAc(String adres) async {
    final kaydedildi = await context.push<bool>(adres);
    if (kaydedildi == true) _yenile();
  }

  Future<void> _sil(Hizmet h) async {
    final eminMi = await onayIste(
      context,
      baslik: 'Hizmet silinsin mi?',
      icerik: h.ad,
      evet: 'Sil',
    );
    if (!eminMi || !mounted) return;

    try {
      await ApiServisi.instance.hizmetSil(h.id);
      if (!mounted) return;
      mesajGoster(context, '${h.ad} silindi.');
      _yenile();
    } catch (e) {
      // Ör. "Bu hizmet randevularda kullanılmış, silinemez."
      if (mounted) mesajGoster(context, hataYazisi(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hizmet Yönetimi')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _formuAc('/yonetim/hizmetler/yeni'),
        icon: const Icon(Icons.add),
        label: const Text('Hizmet Ekle'),
      ),
      body: FutureBuilder<List<Hizmet>>(
        future: _hizmetler,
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
          final hizmetler = snapshot.data ?? [];
          if (hizmetler.isEmpty) {
            return const Center(child: Text('Henüz hizmet yok.'));
          }
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                itemCount: hizmetler.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final h = hizmetler[i];
                  return Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.design_services),
                      ),
                      title: Text(h.ad),
                      subtitle: Text('${h.sureDakika} dk · ${h.fiyatYazisi}'),
                      onTap: () => _formuAc('/yonetim/hizmetler/${h.id}'),
                      trailing: IconButton(
                        tooltip: 'Sil',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _sil(h),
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

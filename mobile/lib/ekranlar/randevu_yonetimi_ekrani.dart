import 'package:flutter/material.dart';

import '../ayarlar/tarih_yazisi.dart';
import '../bilesenler/hata_gorunumu.dart';
import '../bilesenler/mesaj.dart';
import '../modeller/randevu.dart';
import '../servisler/api_servisi.dart';

// Admin: bütün müşterilerin randevuları. Duruma göre süzülür,
// randevu onaylanır, tamamlanır ya da iptal edilir.
class RandevuYonetimiEkrani extends StatefulWidget {
  const RandevuYonetimiEkrani({super.key});

  @override
  State<RandevuYonetimiEkrani> createState() => _RandevuYonetimiEkraniState();
}

class _RandevuYonetimiEkraniState extends State<RandevuYonetimiEkrani> {
  // Üstteki süzgeç düğmeleri: API'deki adı -> ekranda görünen adı
  static const _suzgecler = {
    null: 'Tümü',
    'Bekliyor': 'Bekliyor',
    'Onaylandi': 'Onaylandı',
    'Tamamlandi': 'Tamamlandı',
    'Iptal': 'İptal',
  };

  String? _secilenDurum;
  late Future<List<Randevu>> _randevular;

  @override
  void initState() {
    super.initState();
    _randevular = _getir();
  }

  Future<List<Randevu>> _getir() =>
      ApiServisi.instance.tumRandevulariGetir(durum: _secilenDurum);

  void _yenile() => setState(() => _randevular = _getir());

  Future<void> _durumDegistir(Randevu r, String yeniDurum, String islem) async {
    // İptal geri alınamaz, önce sor
    if (yeniDurum == 'Iptal') {
      final eminMi = await onayIste(
        context,
        baslik: 'Randevu iptal edilsin mi?',
        icerik:
            '${r.musteriAdi ?? ''} · ${TarihYazisi.uzun(r.tarih)} ${r.baslangicSaati}',
        evet: 'İptal Et',
      );
      if (!eminMi || !mounted) return;
    }

    try {
      await ApiServisi.instance.randevuDurumDegistir(r.id, yeniDurum);
      if (!mounted) return;
      mesajGoster(context, 'Randevu $islem.');
      _yenile();
    } catch (e) {
      if (mounted) mesajGoster(context, hataYazisi(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Randevu Yönetimi')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            children: [
              // Süzgeç düğmeleri, dar ekranda yana kayar
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Row(
                  children: [
                    for (final s in _suzgecler.entries)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(s.value),
                          selected: _secilenDurum == s.key,
                          onSelected: (_) {
                            _secilenDurum = s.key;
                            _yenile();
                          },
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(child: _liste()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _liste() {
    return FutureBuilder<List<Randevu>>(
      future: _randevular,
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
        final randevular = snapshot.data ?? [];
        if (randevular.isEmpty) {
          return const Center(child: Text('Bu durumda randevu yok.'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: randevular.length,
          itemBuilder: (context, i) => _kart(randevular[i]),
        );
      },
    );
  }

  Widget _kart(Randevu r) {
    final renkler = Theme.of(context).colorScheme;
    final rozetRengi = switch (r.durum) {
      'Bekliyor' => renkler.tertiaryContainer,
      'Onaylandi' => renkler.primaryContainer,
      'Iptal' => renkler.errorContainer,
      _ => renkler.surfaceContainerHighest,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${TarihYazisi.uzun(r.tarih)} · ${r.baslangicSaati}-${r.bitisSaati}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Chip(label: Text(r.durumYazisi), backgroundColor: rozetRengi),
              ],
            ),
            Text('Müşteri: ${r.musteriAdi ?? '-'}'),
            Text('${r.berberAdi} · ${r.hizmetAdi}'),
            if (r.not != null) Text('Not: ${r.not}'),
            // Duruma göre yapılabilecek işlemler
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              children: [
                if (r.durum == 'Bekliyor')
                  FilledButton.tonalIcon(
                    onPressed: () =>
                        _durumDegistir(r, 'Onaylandi', 'onaylandı'),
                    icon: const Icon(Icons.check),
                    label: const Text('Onayla'),
                  ),
                if (r.durum == 'Onaylandi')
                  FilledButton.tonalIcon(
                    onPressed: () =>
                        _durumDegistir(r, 'Tamamlandi', 'tamamlandı'),
                    icon: const Icon(Icons.done_all),
                    label: const Text('Tamamlandı'),
                  ),
                if (r.durum == 'Bekliyor' || r.durum == 'Onaylandi')
                  TextButton.icon(
                    onPressed: () => _durumDegistir(r, 'Iptal', 'iptal edildi'),
                    icon: const Icon(Icons.cancel_outlined),
                    label: const Text('İptal Et'),
                    style: TextButton.styleFrom(foregroundColor: renkler.error),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

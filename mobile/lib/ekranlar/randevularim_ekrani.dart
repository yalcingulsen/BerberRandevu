import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../ayarlar/tarih_yazisi.dart';
import '../bilesenler/hata_gorunumu.dart';
import '../modeller/hizmet.dart';
import '../modeller/randevu.dart';
import '../servisler/api_servisi.dart';

// Giriş yapan kullanıcının randevuları. Gelecekteki randevu iptal edilebilir.
class RandevularimEkrani extends StatefulWidget {
  const RandevularimEkrani({super.key});

  @override
  State<RandevularimEkrani> createState() => _RandevularimEkraniState();
}

class _RandevularimEkraniState extends State<RandevularimEkrani> {
  late Future<List<Randevu>> _randevular;

  @override
  void initState() {
    super.initState();
    _randevular = ApiServisi.instance.randevularimiGetir();
  }

  void _yenile() {
    setState(() => _randevular = ApiServisi.instance.randevularimiGetir());
  }

  Future<void> _iptalEt(Randevu r) async {
    // Yanlışlıkla basılmasın diye önce sor
    final eminMi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Randevu iptal edilsin mi?'),
        content: Text(
          '${r.berberAdi}, ${TarihYazisi.uzun(r.tarih)} saat ${r.baslangicSaati}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('İptal Et'),
          ),
        ],
      ),
    );
    if (eminMi != true) return;

    try {
      await ApiServisi.instance.randevuIptalEt(r.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Randevu iptal edildi.')));
      _yenile();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Randevularım')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/berberler'),
        icon: const Icon(Icons.add),
        label: const Text('Yeni Randevu'),
      ),
      body: FutureBuilder<List<Randevu>>(
        future: _randevular,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return HataGorunumu(
              mesaj: snapshot.error.toString().replaceFirst('Exception: ', ''),
              tekrarDene: _yenile,
            );
          }
          final randevular = snapshot.data!;
          if (randevular.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Henüz randevun yok.\nAşağıdaki düğmeyle yeni randevu alabilirsin.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                itemCount: randevular.length,
                itemBuilder: (context, i) => _kart(randevular[i]),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _kart(Randevu r) {
    final renkler = Theme.of(context).colorScheme;
    final fiyat = Hizmet(
      id: r.hizmetId,
      ad: r.hizmetAdi,
      sureDakika: r.sureDakika,
      fiyat: r.fiyat,
    ).fiyatYazisi;

    return Opacity(
      // İptal edilen randevular soluk görünür
      opacity: r.iptalMi ? 0.5 : 1,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      TarihYazisi.uzun(r.tarih),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  Chip(
                    label: Text(r.durumYazisi),
                    backgroundColor: r.iptalMi
                        ? renkler.errorContainer
                        : renkler.primaryContainer,
                  ),
                ],
              ),
              Text('${r.baslangicSaati} - ${r.bitisSaati}'),
              const SizedBox(height: 4),
              Text('${r.berberAdi} · ${r.hizmetAdi} · $fiyat'),
              if (r.not != null) Text('Not: ${r.not}'),
              if (r.iptalEdilebilir)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => _iptalEt(r),
                    icon: const Icon(Icons.cancel_outlined),
                    label: const Text('İptal Et'),
                    style: TextButton.styleFrom(foregroundColor: renkler.error),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

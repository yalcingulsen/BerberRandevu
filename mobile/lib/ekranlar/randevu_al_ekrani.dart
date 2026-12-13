import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../ayarlar/tarih_yazisi.dart';
import '../bilesenler/hata_gorunumu.dart';
import '../modeller/berber.dart';
import '../modeller/hizmet.dart';
import '../servisler/api_servisi.dart';

// Randevu alma: berber, hizmet, gün ve boş saat seçilir.
class RandevuAlEkrani extends StatefulWidget {
  final int berberId;

  const RandevuAlEkrani({super.key, required this.berberId});

  @override
  State<RandevuAlEkrani> createState() => _RandevuAlEkraniState();
}

class _RandevuAlEkraniState extends State<RandevuAlEkrani> {
  final _form = GlobalKey<FormState>();
  final _notKutusu = TextEditingController();

  late Future<(List<Berber>, List<Hizmet>)> _veri;

  // Önümüzdeki 14 gün seçilebilir
  final List<DateTime> _gunler = List.generate(14, (i) {
    final bugun = DateTime.now();
    return DateTime(bugun.year, bugun.month, bugun.day + i);
  });

  int? _berberId;
  Hizmet? _hizmet;
  late DateTime _tarih = _gunler.first;
  String? _saat;
  bool _saatHatasi = false;
  bool _gonderiliyor = false;

  Future<List<String>>? _bosSaatler;

  @override
  void initState() {
    super.initState();
    _berberId = widget.berberId;
    _veri = _yukle();
  }

  @override
  void dispose() {
    _notKutusu.dispose();
    super.dispose();
  }

  Future<(List<Berber>, List<Hizmet>)> _yukle() async {
    final berberler = ApiServisi.instance.berberleriGetir();
    final hizmetler = ApiServisi.instance.hizmetleriGetir();
    return (await berberler, await hizmetler);
  }

  // Berber, hizmet veya gün değişince boş saatler API'den yeniden istenir
  void _saatleriYenile() {
    _saat = null;
    if (_berberId == null || _hizmet == null) {
      _bosSaatler = null;
      return;
    }
    _bosSaatler = ApiServisi.instance.bosSaatleriGetir(
      berberId: _berberId!,
      hizmetId: _hizmet!.id,
      tarih: TarihYazisi.api(_tarih),
    );
  }

  Future<void> _randevuAl() async {
    final formTamam = _form.currentState!.validate();
    setState(() => _saatHatasi = _saat == null);
    if (!formTamam || _saat == null) return;

    setState(() => _gonderiliyor = true);
    try {
      await ApiServisi.instance.randevuAl(
        berberId: _berberId!,
        hizmetId: _hizmet!.id,
        tarih: TarihYazisi.api(_tarih),
        saat: _saat!,
        not: _notKutusu.text.trim().isEmpty ? null : _notKutusu.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Randevun alındı.')));
      context.go('/randevularim');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
      // Saat dolmuş olabilir, listeyi tazele
      setState(_saatleriYenile);
    } finally {
      if (mounted) setState(() => _gonderiliyor = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Randevu Al')),
      body: FutureBuilder<(List<Berber>, List<Hizmet>)>(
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
          final (berberler, hizmetler) = snapshot.data!;
          // Adresteki berber listede yoksa (ör. pasif) seçimi boşalt
          if (!berberler.any((b) => b.id == _berberId)) _berberId = null;
          return _formuCiz(berberler, hizmetler);
        },
      ),
    );
  }

  Widget _formuCiz(List<Berber> berberler, List<Hizmet> hizmetler) {
    final yazilar = Theme.of(context).textTheme;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Form(
          key: _form,
          // Hata yazısı, kutu düzeltilince hemen kaybolsun
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // 1) Berber
              DropdownButtonFormField<int>(
                initialValue: _berberId,
                decoration: const InputDecoration(
                  labelText: 'Berber',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final b in berberler)
                    DropdownMenuItem(value: b.id, child: Text(b.adSoyad)),
                ],
                validator: (v) => v == null ? 'Berber seçin.' : null,
                onChanged: (v) => setState(() {
                  _berberId = v;
                  _saatleriYenile();
                }),
              ),
              const SizedBox(height: 16),

              // 2) Hizmet
              DropdownButtonFormField<Hizmet>(
                initialValue: _hizmet,
                decoration: const InputDecoration(
                  labelText: 'Hizmet',
                  prefixIcon: Icon(Icons.content_cut),
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final h in hizmetler)
                    DropdownMenuItem(
                      value: h,
                      child: Text(
                        '${h.ad} (${h.sureDakika} dk, ${h.fiyatYazisi})',
                      ),
                    ),
                ],
                validator: (v) => v == null ? 'Hizmet seçin.' : null,
                onChanged: (v) => setState(() {
                  _hizmet = v;
                  _saatleriYenile();
                }),
              ),
              const SizedBox(height: 24),

              // 3) Gün
              Text('Gün', style: yazilar.titleMedium),
              const SizedBox(height: 8),
              SizedBox(
                height: 72,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _gunler.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final gun = _gunler[i];
                    return ChoiceChip(
                      showCheckmark: false,
                      label: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(TarihYazisi.kisaGunler[gun.weekday - 1]),
                          Text(
                            '${gun.day}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      selected: gun == _tarih,
                      onSelected: (_) => setState(() {
                        _tarih = gun;
                        _saatleriYenile();
                      }),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Text(TarihYazisi.uzun(_tarih)),
              const SizedBox(height: 24),

              // 4) Saat
              Text('Boş saatler', style: yazilar.titleMedium),
              const SizedBox(height: 8),
              _saatler(),
              if (_saatHatasi && _saat == null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Saat seçin.',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              const SizedBox(height: 24),

              // 5) Not (isteğe bağlı)
              TextFormField(
                controller: _notKutusu,
                maxLength: 300,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Not (isteğe bağlı)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              FilledButton.icon(
                onPressed: _gonderiliyor ? null : _randevuAl,
                icon: _gonderiliyor
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check),
                label: const Text('Randevuyu Onayla'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _saatler() {
    if (_bosSaatler == null) {
      return const Text('Saatleri görmek için önce berber ve hizmet seçin.');
    }
    return FutureBuilder<List<String>>(
      future: _bosSaatler,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.all(8),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Text(
            snapshot.error.toString().replaceFirst('Exception: ', ''),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          );
        }
        final saatler = snapshot.data!;
        if (saatler.isEmpty) {
          return const Text(
            'Bu gün boş saat yok. Berber çalışmıyor olabilir, başka bir gün seçin.',
          );
        }
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in saatler)
              ChoiceChip(
                label: Text(s),
                selected: s == _saat,
                onSelected: (_) => setState(() => _saat = s),
              ),
          ],
        );
      },
    );
  }
}

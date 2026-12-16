import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../bilesenler/hata_gorunumu.dart';
import '../bilesenler/mesaj.dart';
import '../dogrulama/form_kurallari.dart';
import '../servisler/api_servisi.dart';

// Admin: berber ekleme ve düzenleme formu.
// berberId boşsa yeni berber, doluysa o berber düzenlenir.
class BerberFormuEkrani extends StatefulWidget {
  final int? berberId;
  const BerberFormuEkrani({super.key, this.berberId});

  @override
  State<BerberFormuEkrani> createState() => _BerberFormuEkraniState();
}

class _BerberFormuEkraniState extends State<BerberFormuEkrani> {
  final _form = GlobalKey<FormState>();
  final _adSoyad = TextEditingController();
  final _uzmanlik = TextEditingController();
  final _telefon = TextEditingController();
  final _fotoUrl = TextEditingController();
  bool _aktifMi = true;

  bool _yukleniyor = false;
  bool _kaydediliyor = false;
  String? _hata;

  bool get _duzenlemeMi => widget.berberId != null;

  @override
  void initState() {
    super.initState();
    if (_duzenlemeMi) _bilgileriGetir();
  }

  // Düzenlemede kutuları berberin mevcut bilgileriyle doldur
  Future<void> _bilgileriGetir() async {
    setState(() {
      _yukleniyor = true;
      _hata = null;
    });
    try {
      final b = await ApiServisi.instance.berberGetir(widget.berberId!);
      _adSoyad.text = b.adSoyad;
      _uzmanlik.text = b.uzmanlik ?? '';
      _telefon.text = b.telefon ?? '';
      _fotoUrl.text = b.fotoUrl ?? '';
      _aktifMi = b.aktifMi;
    } catch (e) {
      _hata = hataYazisi(e);
    }
    if (mounted) setState(() => _yukleniyor = false);
  }

  String? _bosIseNull(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _kaydet() async {
    // Önce telefonda kontrol, hata varsa API'ye hiç gitmez
    if (!_form.currentState!.validate()) return;

    setState(() => _kaydediliyor = true);
    try {
      await ApiServisi.instance.berberKaydet(widget.berberId, {
        'adSoyad': _adSoyad.text.trim(),
        'uzmanlik': _bosIseNull(_uzmanlik),
        'telefon': _bosIseNull(_telefon),
        'fotoUrl': _bosIseNull(_fotoUrl),
        'aktifMi': _aktifMi,
      });
      if (!mounted) return;
      mesajGoster(
        context,
        _duzenlemeMi ? 'Berber güncellendi.' : 'Berber eklendi.',
      );
      if (context.canPop()) {
        context.pop(true);
      } else {
        context.go('/yonetim/berberler');
      }
    } catch (e) {
      // API'nin doğrulama mesajı da buraya gelir
      if (mounted) mesajGoster(context, hataYazisi(e));
    }
    if (mounted) setState(() => _kaydediliyor = false);
  }

  @override
  void dispose() {
    _adSoyad.dispose();
    _uzmanlik.dispose();
    _telefon.dispose();
    _fotoUrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_duzenlemeMi ? 'Berberi Düzenle' : 'Yeni Berber'),
      ),
      body: _icerik(),
    );
  }

  Widget _icerik() {
    if (_yukleniyor) return const Center(child: CircularProgressIndicator());
    if (_hata != null) {
      return HataGorunumu(mesaj: _hata!, tekrarDene: _bilgileriGetir);
    }
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _adSoyad,
                  decoration: const InputDecoration(
                    labelText: 'Ad soyad *',
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: FormKurallari.adSoyad,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _uzmanlik,
                  decoration: const InputDecoration(
                    labelText: 'Uzmanlık',
                    hintText: 'Ör. Klasik kesim',
                    prefixIcon: Icon(Icons.star_outline),
                  ),
                  validator: FormKurallari.uzmanlik,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _telefon,
                  decoration: const InputDecoration(
                    labelText: 'Telefon',
                    hintText: '0555 111 22 33',
                    prefixIcon: Icon(Icons.phone),
                  ),
                  keyboardType: TextInputType.phone,
                  validator: FormKurallari.telefon,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _fotoUrl,
                  decoration: const InputDecoration(
                    labelText: 'Fotoğraf adresi',
                    hintText: 'https://...',
                    prefixIcon: Icon(Icons.image_outlined),
                  ),
                  keyboardType: TextInputType.url,
                  validator: FormKurallari.fotoUrl,
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  title: const Text('Aktif'),
                  subtitle: const Text(
                    'Kapalıysa müşteriler bu berberi görmez',
                  ),
                  value: _aktifMi,
                  onChanged: (d) => setState(() => _aktifMi = d),
                ),
                if (!_duzenlemeMi)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'Yeni berbere Pazartesi-Cumartesi 09:00-19:00 çalışma saatleri otomatik eklenir.',
                    ),
                  ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _kaydediliyor ? null : _kaydet,
                  icon: _kaydediliyor
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save),
                  label: const Text('Kaydet'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../bilesenler/hata_gorunumu.dart';
import '../bilesenler/mesaj.dart';
import '../dogrulama/form_kurallari.dart';
import '../servisler/api_servisi.dart';

// Admin: hizmet ekleme ve düzenleme formu.
// hizmetId boşsa yeni hizmet, doluysa o hizmet düzenlenir.
class HizmetFormuEkrani extends StatefulWidget {
  final int? hizmetId;
  const HizmetFormuEkrani({super.key, this.hizmetId});

  @override
  State<HizmetFormuEkrani> createState() => _HizmetFormuEkraniState();
}

class _HizmetFormuEkraniState extends State<HizmetFormuEkrani> {
  final _form = GlobalKey<FormState>();
  final _ad = TextEditingController();
  final _aciklama = TextEditingController();
  final _sure = TextEditingController();
  final _fiyat = TextEditingController();

  bool _yukleniyor = false;
  bool _kaydediliyor = false;
  String? _hata;

  bool get _duzenlemeMi => widget.hizmetId != null;

  @override
  void initState() {
    super.initState();
    if (_duzenlemeMi) _bilgileriGetir();
  }

  Future<void> _bilgileriGetir() async {
    setState(() {
      _yukleniyor = true;
      _hata = null;
    });
    try {
      final h = await ApiServisi.instance.hizmetGetir(widget.hizmetId!);
      _ad.text = h.ad;
      _aciklama.text = h.aciklama ?? '';
      _sure.text = h.sureDakika.toString();
      // 250.0 -> "250", 250.5 -> "250.50"
      _fiyat.text = h.fiyatYazisi.replaceFirst(' TL', '');
    } catch (e) {
      _hata = hataYazisi(e);
    }
    if (mounted) setState(() => _yukleniyor = false);
  }

  Future<void> _kaydet() async {
    if (!_form.currentState!.validate()) return;

    setState(() => _kaydediliyor = true);
    try {
      await ApiServisi.instance.hizmetKaydet(widget.hizmetId, {
        'ad': _ad.text.trim(),
        'aciklama': _aciklama.text.trim().isEmpty
            ? null
            : _aciklama.text.trim(),
        'sureDakika': int.parse(_sure.text.trim()),
        'fiyat': FormKurallari.sayiyaCevir(_fiyat.text),
      });
      if (!mounted) return;
      mesajGoster(
        context,
        _duzenlemeMi ? 'Hizmet güncellendi.' : 'Hizmet eklendi.',
      );
      if (context.canPop()) {
        context.pop(true);
      } else {
        context.go('/yonetim/hizmetler');
      }
    } catch (e) {
      // Ör. "Saç Kesimi adında bir hizmet zaten var."
      if (mounted) mesajGoster(context, hataYazisi(e));
    }
    if (mounted) setState(() => _kaydediliyor = false);
  }

  @override
  void dispose() {
    _ad.dispose();
    _aciklama.dispose();
    _sure.dispose();
    _fiyat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_duzenlemeMi ? 'Hizmeti Düzenle' : 'Yeni Hizmet'),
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
                  controller: _ad,
                  decoration: const InputDecoration(
                    labelText: 'Hizmet adı *',
                    prefixIcon: Icon(Icons.design_services),
                  ),
                  validator: FormKurallari.hizmetAdi,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _aciklama,
                  decoration: const InputDecoration(
                    labelText: 'Açıklama',
                    prefixIcon: Icon(Icons.notes),
                  ),
                  maxLines: 2,
                  validator: FormKurallari.aciklama,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _sure,
                  decoration: const InputDecoration(
                    labelText: 'Süre (dakika) *',
                    hintText: '5 - 240',
                    prefixIcon: Icon(Icons.timer_outlined),
                  ),
                  keyboardType: TextInputType.number,
                  validator: FormKurallari.sure,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _fiyat,
                  decoration: const InputDecoration(
                    labelText: 'Fiyat (TL) *',
                    hintText: '1 - 10000',
                    prefixIcon: Icon(Icons.payments_outlined),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: FormKurallari.fiyat,
                ),
                const SizedBox(height: 24),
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

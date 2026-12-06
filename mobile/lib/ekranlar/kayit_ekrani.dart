import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../dogrulama/form_kurallari.dart';
import '../servisler/oturum_servisi.dart';

class KayitEkrani extends StatefulWidget {
  const KayitEkrani({super.key});

  @override
  State<KayitEkrani> createState() => _KayitEkraniState();
}

class _KayitEkraniState extends State<KayitEkrani> {
  final _form = GlobalKey<FormState>();
  final _adSoyad = TextEditingController();
  final _email = TextEditingController();
  final _telefon = TextEditingController();
  final _sifre = TextEditingController();
  final _sifreTekrar = TextEditingController();

  bool _sifreGizli = true;
  bool _bekleniyor = false;
  String? _hata;

  @override
  void dispose() {
    _adSoyad.dispose();
    _email.dispose();
    _telefon.dispose();
    _sifre.dispose();
    _sifreTekrar.dispose();
    super.dispose();
  }

  Future<void> _kayitOl() async {
    if (!_form.currentState!.validate()) return;

    setState(() {
      _bekleniyor = true;
      _hata = null;
    });

    try {
      final telefon = _telefon.text.trim();
      await OturumServisi.instance.kayitOl(
        adSoyad: _adSoyad.text.trim(),
        email: _email.text.trim(),
        sifre: _sifre.text,
        telefon: telefon.isEmpty ? null : telefon,
      );
      if (mounted) context.go('/');
    } catch (e) {
      setState(() => _hata = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _bekleniyor = false);
    }
  }

  InputDecoration _kutu(String etiket, IconData ikon, {String? ipucu}) =>
      InputDecoration(
        labelText: etiket,
        hintText: ipucu,
        prefixIcon: Icon(ikon),
        border: const OutlineInputBorder(),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kayıt Ol')),
      body: Center(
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
                    decoration: _kutu('Ad Soyad', Icons.person_outline),
                    validator: FormKurallari.adSoyad,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: _kutu('E-posta', Icons.email_outlined),
                    validator: FormKurallari.email,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _telefon,
                    keyboardType: TextInputType.phone,
                    decoration: _kutu(
                      'Telefon (isteğe bağlı)',
                      Icons.phone,
                      ipucu: '0555 111 22 33',
                    ),
                    validator: FormKurallari.telefon,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _sifre,
                    obscureText: _sifreGizli,
                    decoration: _kutu('Şifre', Icons.lock_outline).copyWith(
                      helperText: 'En az 6 karakter, harf ve rakam',
                      suffixIcon: IconButton(
                        icon: Icon(
                          _sifreGizli ? Icons.visibility : Icons.visibility_off,
                        ),
                        onPressed: () =>
                            setState(() => _sifreGizli = !_sifreGizli),
                      ),
                    ),
                    validator: FormKurallari.yeniSifre,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _sifreTekrar,
                    obscureText: _sifreGizli,
                    decoration: _kutu('Şifre (tekrar)', Icons.lock_outline),
                    validator: (deger) =>
                        deger != _sifre.text ? 'Şifreler aynı değil.' : null,
                  ),
                  if (_hata != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      _hata!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _bekleniyor ? null : _kayitOl,
                    child: _bekleniyor
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Kayıt Ol'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => context.go('/giris'),
                    child: const Text('Zaten hesabın var mı? Giriş yap'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

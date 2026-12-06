import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../dogrulama/form_kurallari.dart';
import '../servisler/oturum_servisi.dart';

class GirisEkrani extends StatefulWidget {
  const GirisEkrani({super.key});

  @override
  State<GirisEkrani> createState() => _GirisEkraniState();
}

class _GirisEkraniState extends State<GirisEkrani> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _sifre = TextEditingController();

  bool _sifreGizli = true;
  bool _bekleniyor = false;
  String? _hata;

  @override
  void dispose() {
    _email.dispose();
    _sifre.dispose();
    super.dispose();
  }

  Future<void> _girisYap() async {
    // Önce telefonda kontrol: kurala uymayan kutu kırmızı olur, API'ye gidilmez
    if (!_form.currentState!.validate()) return;

    setState(() {
      _bekleniyor = true;
      _hata = null;
    });

    try {
      await OturumServisi.instance.girisYap(_email.text.trim(), _sifre.text);
      if (mounted) context.go('/');
    } catch (e) {
      setState(() => _hata = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _bekleniyor = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Giriş Yap')),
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
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'E-posta',
                      prefixIcon: Icon(Icons.email_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: FormKurallari.email,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _sifre,
                    obscureText: _sifreGizli,
                    decoration: InputDecoration(
                      labelText: 'Şifre',
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _sifreGizli ? Icons.visibility : Icons.visibility_off,
                        ),
                        onPressed: () =>
                            setState(() => _sifreGizli = !_sifreGizli),
                      ),
                    ),
                    validator: FormKurallari.sifreBosMu,
                    onFieldSubmitted: (_) => _girisYap(),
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
                    onPressed: _bekleniyor ? null : _girisYap,
                    child: _bekleniyor
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Giriş Yap'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => context.go('/kayit'),
                    child: const Text('Hesabın yok mu? Kayıt ol'),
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

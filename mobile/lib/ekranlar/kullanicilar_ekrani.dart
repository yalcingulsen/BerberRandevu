import 'package:flutter/material.dart';

import '../bilesenler/hata_gorunumu.dart';
import '../modeller/kullanici.dart';
import '../servisler/api_servisi.dart';

// Sadece Admin'in açabildiği ekran: kayıtlı kullanıcıların listesi
class KullanicilarEkrani extends StatefulWidget {
  const KullanicilarEkrani({super.key});

  @override
  State<KullanicilarEkrani> createState() => _KullanicilarEkraniState();
}

class _KullanicilarEkraniState extends State<KullanicilarEkrani> {
  late Future<List<Kullanici>> _kullanicilar;

  @override
  void initState() {
    super.initState();
    _kullanicilar = ApiServisi.instance.kullanicilariGetir();
  }

  void _yenile() {
    setState(() {
      _kullanicilar = ApiServisi.instance.kullanicilariGetir();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kayıtlı Kullanıcılar')),
      body: FutureBuilder<List<Kullanici>>(
        future: _kullanicilar,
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

          final liste = snapshot.data ?? [];
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: liste.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final k = liste[i];
                  return Card(
                    child: ListTile(
                      leading: Icon(
                        k.adminMi ? Icons.admin_panel_settings : Icons.person,
                      ),
                      title: Text(k.adSoyad),
                      subtitle: Text(k.email),
                      trailing: Text(k.adminMi ? 'Admin' : 'Müşteri'),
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

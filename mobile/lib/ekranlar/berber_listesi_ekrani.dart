import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../bilesenler/hata_gorunumu.dart';
import '../modeller/berber.dart';
import '../servisler/api_servisi.dart';

class BerberListesiEkrani extends StatefulWidget {
  const BerberListesiEkrani({super.key});

  @override
  State<BerberListesiEkrani> createState() => _BerberListesiEkraniState();
}

class _BerberListesiEkraniState extends State<BerberListesiEkrani> {
  late Future<List<Berber>> _berberler;

  @override
  void initState() {
    super.initState();
    _berberler = ApiServisi.instance.berberleriGetir();
  }

  void _yenile() {
    setState(() {
      _berberler = ApiServisi.instance.berberleriGetir();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Berberler')),
      body: FutureBuilder<List<Berber>>(
        future: _berberler,
        builder: (context, snapshot) {
          // 1) Cevap bekleniyor
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2) Hata geldi
          if (snapshot.hasError) {
            return HataGorunumu(
              mesaj: snapshot.error.toString().replaceFirst('Exception: ', ''),
              tekrarDene: _yenile,
            );
          }

          // 3) Liste geldi
          final berberler = snapshot.data ?? [];
          if (berberler.isEmpty) {
            return const Center(child: Text('Henüz berber yok.'));
          }

          return RefreshIndicator(
            onRefresh: () async => _yenile(),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: berberler.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final berber = berberler[i];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(child: Text(berber.basHarfler)),
                        title: Text(berber.adSoyad),
                        subtitle: Text(berber.uzmanlik ?? ''),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.go('/berberler/${berber.id}'),
                      ),
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

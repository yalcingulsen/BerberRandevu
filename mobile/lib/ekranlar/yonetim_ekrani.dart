import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// Sadece Admin'in girebildiği yönetim paneli: 4 büyük düğme
class YonetimEkrani extends StatelessWidget {
  const YonetimEkrani({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Yönetim Paneli')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: GridView.count(
            padding: const EdgeInsets.all(16),
            // Geniş ekranda yan yana 2, telefonda da 2 kutu
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            shrinkWrap: true,
            children: const [
              _PanelKutusu(
                simge: Icons.content_cut,
                yazi: 'Berberler',
                adres: '/yonetim/berberler',
              ),
              _PanelKutusu(
                simge: Icons.design_services,
                yazi: 'Hizmetler',
                adres: '/yonetim/hizmetler',
              ),
              _PanelKutusu(
                simge: Icons.event_available,
                yazi: 'Randevular',
                adres: '/yonetim/randevular',
              ),
              _PanelKutusu(
                simge: Icons.group,
                yazi: 'Kullanıcılar',
                adres: '/profil/kullanicilar',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PanelKutusu extends StatelessWidget {
  final IconData simge;
  final String yazi;
  final String adres;

  const _PanelKutusu({
    required this.simge,
    required this.yazi,
    required this.adres,
  });

  @override
  Widget build(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;
    return Card(
      color: renkler.primaryContainer,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push(adres),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(simge, size: 48, color: renkler.onPrimaryContainer),
            const SizedBox(height: 12),
            Text(yazi, style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
      ),
    );
  }
}

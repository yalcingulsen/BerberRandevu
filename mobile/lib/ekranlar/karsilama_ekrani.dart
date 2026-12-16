import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../servisler/oturum_servisi.dart';

class KarsilamaEkrani extends StatelessWidget {
  const KarsilamaEkrani({super.key});

  @override
  Widget build(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 56,
                    backgroundColor: renkler.primaryContainer,
                    child: Icon(
                      Icons.content_cut,
                      size: 56,
                      color: renkler.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Berber Randevu',
                    style: Theme.of(context).textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Sıra beklemeden, telefonundan berber randevusu al.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => context.go('/berberler'),
                      icon: const Icon(Icons.people),
                      label: const Text('Berberleri Gör'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Giriş yapılınca bu kısım kendiliğinden değişir
                  ListenableBuilder(
                    listenable: OturumServisi.instance,
                    builder: (context, _) {
                      final k = OturumServisi.instance.kullanici;
                      if (k == null) {
                        return Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => context.go('/giris'),
                                child: const Text('Giriş Yap'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => context.go('/kayit'),
                                child: const Text('Kayıt Ol'),
                              ),
                            ),
                          ],
                        );
                      }
                      return Column(
                        children: [
                          Text('Hoş geldin, ${k.adSoyad}'),
                          const SizedBox(height: 8),
                          // Sadece Admin görür
                          if (k.adminMi) ...[
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.tonalIcon(
                                onPressed: () => context.go('/yonetim'),
                                icon: const Icon(Icons.admin_panel_settings),
                                label: const Text('Yönetim Paneli'),
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () => context.go('/randevularim'),
                              icon: const Icon(Icons.event_note),
                              label: const Text('Randevularım'),
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () => context.go('/profil'),
                              icon: const Icon(Icons.person),
                              label: const Text('Profilim'),
                            ),
                          ),
                        ],
                      );
                    },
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

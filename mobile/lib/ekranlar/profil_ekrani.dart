import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../servisler/oturum_servisi.dart';

class ProfilEkrani extends StatelessWidget {
  const ProfilEkrani({super.key});

  @override
  Widget build(BuildContext context) {
    final oturum = OturumServisi.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Profilim')),
      body: ListenableBuilder(
        listenable: oturum,
        builder: (context, _) {
          final k = oturum.kullanici;
          if (k == null) return const SizedBox.shrink();

          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CircleAvatar(
                      radius: 40,
                      child: Icon(
                        k.adminMi ? Icons.admin_panel_settings : Icons.person,
                        size: 40,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      k.adSoyad,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Center(child: Chip(label: Text(k.rolYazisi))),
                    const SizedBox(height: 16),
                    Card(
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.email_outlined),
                            title: Text(k.email),
                          ),
                          if (k.telefon != null)
                            ListTile(
                              leading: const Icon(Icons.phone),
                              title: Text(k.telefon!),
                            ),
                        ],
                      ),
                    ),
                    // Bu düğmeyi sadece Admin görür
                    if (k.adminMi) ...[
                      const SizedBox(height: 16),
                      FilledButton.tonalIcon(
                        onPressed: () => context.go('/profil/kullanicilar'),
                        icon: const Icon(Icons.group),
                        label: const Text('Kayıtlı Kullanıcılar'),
                      ),
                    ],
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () async {
                        await oturum.cikisYap();
                        if (context.mounted) context.go('/');
                      },
                      icon: const Icon(Icons.logout),
                      label: const Text('Çıkış Yap'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

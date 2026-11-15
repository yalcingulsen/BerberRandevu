import 'package:flutter/material.dart';

// Bir şey ters gidince gösterilen kutu: mesaj + "Tekrar dene" düğmesi
class HataGorunumu extends StatelessWidget {
  final String mesaj;
  final VoidCallback tekrarDene;

  const HataGorunumu({
    super.key,
    required this.mesaj,
    required this.tekrarDene,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.wifi_off,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(mesaj, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: tekrarDene,
              icon: const Icon(Icons.refresh),
              label: const Text('Tekrar dene'),
            ),
          ],
        ),
      ),
    );
  }
}

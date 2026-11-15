import 'package:flutter/material.dart';

import 'yonlendirme/yonlendirici.dart';

void main() {
  runApp(const BerberRandevuApp());
}

class BerberRandevuApp extends StatelessWidget {
  const BerberRandevuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Berber Randevu',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.brown,
        useMaterial3: true,
      ),
      routerConfig: yonlendirici,
    );
  }
}

import 'package:flutter/material.dart';

import 'servisler/oturum_servisi.dart';
import 'yonlendirme/yonlendirici.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Daha önce giriş yapıldıysa token'ı güvenli depodan oku
  await OturumServisi.instance.baslat();
  runApp(const BerberRandevuApp());
}

class BerberRandevuApp extends StatelessWidget {
  const BerberRandevuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Berber Randevu',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.brown, useMaterial3: true),
      routerConfig: yonlendirici,
    );
  }
}

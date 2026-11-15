import 'package:go_router/go_router.dart';

import '../ekranlar/berber_detay_ekrani.dart';
import '../ekranlar/berber_listesi_ekrani.dart';
import '../ekranlar/karsilama_ekrani.dart';

// Uygulamadaki tüm ekranların adresleri burada.
// İç içe yazınca geri tuşu da kendiliğinden çalışıyor:
//   /               karşılama
//   /berberler      berber listesi
//   /berberler/3    3 numaralı berberin detayı
final yonlendirici = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const KarsilamaEkrani(),
      routes: [
        GoRoute(
          path: 'berberler',
          builder: (context, state) => const BerberListesiEkrani(),
          routes: [
            GoRoute(
              path: ':id',
              builder: (context, state) {
                final id =
                    int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
                return BerberDetayEkrani(berberId: id);
              },
            ),
          ],
        ),
      ],
    ),
  ],
);

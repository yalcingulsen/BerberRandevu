import 'package:go_router/go_router.dart';

import '../ekranlar/berber_detay_ekrani.dart';
import '../ekranlar/berber_listesi_ekrani.dart';
import '../ekranlar/giris_ekrani.dart';
import '../ekranlar/karsilama_ekrani.dart';
import '../ekranlar/kayit_ekrani.dart';
import '../ekranlar/kullanicilar_ekrani.dart';
import '../ekranlar/profil_ekrani.dart';
import '../ekranlar/randevu_al_ekrani.dart';
import '../ekranlar/randevularim_ekrani.dart';
import '../servisler/oturum_servisi.dart';

// Uygulamadaki tüm ekranların adresleri burada.
//   /                       karşılama
//   /giris, /kayit          giriş ve kayıt
//   /profil                 profil (giriş gerekli)
//   /profil/kullanicilar    kullanıcı listesi (sadece Admin)
//   /berberler              berber listesi
//   /berberler/3            3 numaralı berberin detayı
//   /berberler/3/randevu    3 numaralı berberden randevu alma (giriş gerekli)
//   /randevularim           kullanıcının randevuları (giriş gerekli)
final yonlendirici = GoRouter(
  initialLocation: '/',
  // Giriş/çıkış olunca yönlendirme kuralları tekrar çalışır
  refreshListenable: OturumServisi.instance,
  redirect: (context, state) {
    final oturum = OturumServisi.instance;
    final adres = state.matchedLocation;

    // Giriş yapmadan profile, randevu almaya ve randevulara girilmez
    final girisGerekli =
        adres.startsWith('/profil') ||
        adres.startsWith('/randevularim') ||
        adres.endsWith('/randevu');
    if (girisGerekli && !oturum.girisYapildi) {
      return '/giris';
    }
    // Admin olmayan kullanıcı listesine girmez
    if (adres == '/profil/kullanicilar' &&
        !(oturum.kullanici?.adminMi ?? false)) {
      return '/profil';
    }
    // Giriş yapmış biri giriş/kayıt ekranına gelirse profile gider
    if ((adres == '/giris' || adres == '/kayit') && oturum.girisYapildi) {
      return '/profil';
    }
    return null;
  },
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const KarsilamaEkrani(),
      routes: [
        GoRoute(
          path: 'giris',
          builder: (context, state) => const GirisEkrani(),
        ),
        GoRoute(
          path: 'kayit',
          builder: (context, state) => const KayitEkrani(),
        ),
        GoRoute(
          path: 'profil',
          builder: (context, state) => const ProfilEkrani(),
          routes: [
            GoRoute(
              path: 'kullanicilar',
              builder: (context, state) => const KullanicilarEkrani(),
            ),
          ],
        ),
        GoRoute(
          path: 'berberler',
          builder: (context, state) => const BerberListesiEkrani(),
          routes: [
            GoRoute(
              path: ':id',
              builder: (context, state) {
                final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
                return BerberDetayEkrani(berberId: id);
              },
              routes: [
                GoRoute(
                  path: 'randevu',
                  builder: (context, state) {
                    final id =
                        int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
                    return RandevuAlEkrani(berberId: id);
                  },
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: 'randevularim',
          builder: (context, state) => const RandevularimEkrani(),
        ),
      ],
    ),
  ],
);

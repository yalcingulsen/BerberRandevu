import 'package:flutter/foundation.dart';

// API adresi tek yerden değişir.
// Chrome'da çalışırken bilgisayarın kendisi: localhost
// Android emülatöründe bilgisayara 10.0.2.2 ile ulaşılır
class ApiAyarlari {
  static String get adres =>
      kIsWeb ? 'http://localhost:5000' : 'http://10.0.2.2:5000';
}

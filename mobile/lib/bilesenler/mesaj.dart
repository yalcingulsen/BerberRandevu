import 'package:flutter/material.dart';

// Hata nesnesinden ekranda gösterilecek yazıyı çıkarır ("Exception: " kısmını atar)
String hataYazisi(Object hata) =>
    hata.toString().replaceFirst('Exception: ', '');

// Ekranın altında kısa bir mesaj gösterir
void mesajGoster(BuildContext context, String mesaj) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(mesaj)));
}

// "Emin misin?" sorusu. Evet'e basılırsa true döner.
Future<bool> onayIste(
  BuildContext context, {
  required String baslik,
  required String icerik,
  required String evet,
}) async {
  final sonuc = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(baslik),
      content: Text(icerik),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(evet),
        ),
      ],
    ),
  );
  return sonuc == true;
}

class CalismaSaati {
  final String gun;
  final String baslangic;
  final String bitis;

  const CalismaSaati({
    required this.gun,
    required this.baslangic,
    required this.bitis,
  });

  factory CalismaSaati.fromJson(Map<String, dynamic> json) {
    return CalismaSaati(
      gun: json['gun'] as String,
      baslangic: json['baslangic'] as String,
      bitis: json['bitis'] as String,
    );
  }
}

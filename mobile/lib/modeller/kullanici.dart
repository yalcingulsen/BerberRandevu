class Kullanici {
  final int id;
  final String adSoyad;
  final String email;
  final String? telefon;
  final String rol;

  const Kullanici({
    required this.id,
    required this.adSoyad,
    required this.email,
    this.telefon,
    required this.rol,
  });

  bool get adminMi => rol == 'Admin';

  String get rolYazisi => adminMi ? 'Yönetici (Admin)' : 'Müşteri';

  factory Kullanici.fromJson(Map<String, dynamic> json) {
    return Kullanici(
      id: json['id'] as int,
      adSoyad: json['adSoyad'] as String,
      email: json['email'] as String,
      telefon: json['telefon'] as String?,
      rol: json['rol'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'adSoyad': adSoyad,
    'email': email,
    'telefon': telefon,
    'rol': rol,
  };
}

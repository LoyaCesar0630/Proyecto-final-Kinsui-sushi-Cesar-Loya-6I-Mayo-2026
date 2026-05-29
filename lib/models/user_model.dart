class UserModel {
  final String uid;
  final String name;
  final String email;
  final String phone; // Nueva propiedad
  final String favoriteRoll; // Nueva propiedad
  final bool isAdmin;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.favoriteRoll,
    required this.isAdmin,
  });

  factory UserModel.fromFirestore(Map<String, dynamic> data, String uid) {
    return UserModel(
      uid: uid,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      favoriteRoll: data['favoriteRoll'] ?? 'Ninguno',
      isAdmin: data['isAdmin'] ?? false,
    );
  }
}
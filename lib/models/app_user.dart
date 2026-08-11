class AppUser {
  final String id;
  final String name;
  final String email;
  final String? photo;
  final DateTime? createdAt;
  final DateTime updatedAt;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.photo,
    this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'photo': photo,
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> data, {String? documentId}) {
    return AppUser(
      id: documentId ?? data['\$id'] ?? data['id'] ?? '',
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      photo: data['photo'] as String?,
      createdAt: data['\$createdAt'] != null
          ? DateTime.tryParse(data['\$createdAt'].toString())
          : null,
      updatedAt: data['\$updatedAt'] != null
          ? (DateTime.tryParse(data['\$updatedAt'].toString()) ?? DateTime.now())
          : DateTime.now(),
    );
  }

  // Alias for backward compatibility
  Map<String, dynamic> toJson() => toMap();
}

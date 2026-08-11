class AccountModel {
  final String id;
  final String name;
  final String userId;

  AccountModel({required this.id, required this.name, required this.userId});

  factory AccountModel.fromMap(Map<String, dynamic> data, {String? documentId}) {
    return AccountModel(
      id: documentId ?? data['\$id'] ?? data['id'] ?? '',
      name: data['name'] as String? ?? '',
      userId: data['userId'] is Map ? data['userId']['\$id'] : (data['userId'] as String? ?? ''),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'userId': userId,
    };
  }
}

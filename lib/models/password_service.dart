class PasswordService {
  final String id;
  final String categoryId;

  final String serviceName; // ex: Facebook
  final String identifier;  // email / username
  final String password;
  final String? note;

  PasswordService({
    required this.id,
    required this.categoryId,
    required this.serviceName,
    required this.identifier,
    required this.password,
    this.note,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'categoryId': categoryId,
      'serviceName': serviceName,
      'identifier': identifier,
      'password': password,
      'note': note,
    };
  }

  factory PasswordService.fromMap(Map<String, dynamic> map) {
    return PasswordService(
      id: map['id'],
      categoryId: map['categoryId'],
      serviceName: map['serviceName'],
      identifier: map['identifier'],
      password: map['password'],
      note: map['note'],
    );
  }

  /// 👇 pour modifier un compte (IMMUTABLE)
  PasswordService copyWith({
    String? serviceName,
    String? identifier,
    String? password,
    String? note,
  }) {
    return PasswordService(
      id: id,
      categoryId: categoryId,
      serviceName: serviceName ?? this.serviceName,
      identifier: identifier ?? this.identifier,
      password: password ?? this.password,
      note: note ?? this.note,
    );
  }
}

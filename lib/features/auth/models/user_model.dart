class UserModel {
  const UserModel({required this.id, required this.name, required this.phone});

  final int id;
  final String name;
  final String phone;

  /// Accepts the backend shape (firstname + lastname) and our own saved
  /// shape (name), so the stored session keeps working.
  factory UserModel.fromJson(Map<String, dynamic> json) {
    final first = json['firstname']?.toString() ?? '';
    final last = json['lastname']?.toString() ?? '';
    final full = '$first $last'.trim();
    return UserModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: full.isNotEmpty ? full : (json['name']?.toString() ?? ''),
      phone: json['phone']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'phone': phone};
}
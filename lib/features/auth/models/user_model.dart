class UserModel {
  const UserModel({required this.id, required this.name, required this.phone});

  final int id;
  final String name;
  final String phone;

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: (json['id'] as num?)?.toInt() ?? 0,
        name: json['name']?.toString() ?? '',
        phone: json['phone']?.toString() ?? '',
      );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'phone': phone};
}
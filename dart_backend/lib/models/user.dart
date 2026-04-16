class User {
  final int? id;
  final String fullname;
  final String email;
  final String phone;
  final String password;
  final String? gender;
  final int? age;
  final String? address;
  final DateTime? createdAt;

  User({
    this.id,
    required this.fullname,
    required this.email,
    required this.phone,
    required this.password,
    this.gender,
    this.age,
    this.address,
    this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      fullname: json['fullname'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      password: json['password'] ?? '',
      gender: json['gender'],
      age: json['age'],
      address: json['address'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullname': fullname,
      'email': email,
      'phone': phone,
      'password': password,
      'gender': gender,
      'age': age,
      'address': address,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
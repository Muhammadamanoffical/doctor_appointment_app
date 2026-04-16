class User {
  final int? id;
  final String fullname;
  final String email;
  final String phone;
  final String password;
  final String? gender;
  final int? age;
  final String? address;

  User({
    this.id,
    required this.fullname,
    required this.email,
    required this.phone,
    required this.password,
    this.gender,
    this.age,
    this.address,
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
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fullname': fullname,
      'email': email,
      'phone': phone,
      'password': password,
      'gender': gender,
      'age': age,
      'address': address,
    };
  }
}
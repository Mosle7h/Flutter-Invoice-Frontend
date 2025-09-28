class Client {
  final int? id;
  final String name;
  final String email;
  final String phone;
  final String address;

  Client({this.id, required this.name, required this.email, this.phone = '', this.address = ''});

  factory Client.fromMap(Map<String, dynamic> map) {
    return Client(
      id: map['id'],
      name: map['name'],
      email: map['email'],
      phone: map['phone'] ?? '',
      address: map['address'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
    };
  }
}

class UserModel {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String role; // 'penjual' atau 'pembeli'
  final String? avatarUrl;
  final StoreModel? store;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.role,
    this.avatarUrl,
    this.store,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      role: json['role'] ?? 'pembeli',
      avatarUrl: json['avatar_url'],
      store: json['store'] != null ? StoreModel.fromJson(json['store']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'avatar_url': avatarUrl,
      'store': store?.toJson(),
    };
  }
}

class StoreModel {
  final int id;
  final String name;
  final String? slogan;
  final String? description;
  final String? address;
  final String? phone;
  final String? logoUrl;

  StoreModel({
    required this.id,
    required this.name,
    this.slogan,
    this.description,
    this.address,
    this.phone,
    this.logoUrl,
  });

  factory StoreModel.fromJson(Map<String, dynamic> json) {
    return StoreModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      name: json['name'] ?? '',
      slogan: json['slogan'],
      description: json['description'],
      address: json['address'],
      phone: json['phone'],
      logoUrl: json['logo_url'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slogan': slogan,
      'description': description,
      'address': address,
      'phone': phone,
      'logo_url': logoUrl,
    };
  }
}


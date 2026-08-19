class User {
  final String id;
  final String name;
  final String email;
  final String? phoneNumber;
  final String? profileImage;
  final String? address;
  final String? city;
  final String? state;
  final String? zipCode;
  final String? country;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool isEmailVerified;
  final Map<String, dynamic>? preferences;
  final bool isGuest;
  final String role; // 'buyer' or 'seller'
  final String? shopName; // For sellers
  final String? shopDescription; // For sellers
  final String? shopLogo; // For sellers

  User({
    required this.id,
    required this.name,
    required this.email,
    this.phoneNumber,
    this.profileImage,
    this.address,
    this.city,
    this.state,
    this.zipCode,
    this.country,
    this.createdAt,
    this.updatedAt,
    this.isEmailVerified = false,
    this.preferences,
    this.isGuest = false,
    this.role = 'buyer', // Default to buyer
    this.shopName,
    this.shopDescription,
    this.shopLogo,
  });

  // Helper getters for role checking
  bool get isSeller => role == 'seller';
  bool get isBuyer => role == 'buyer';

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phoneNumber: json['phoneNumber'],
      profileImage: json['profileImage'],
      address: json['address'],
      city: json['city'],
      state: json['state'],
      zipCode: json['zipCode'],
      country: json['country'],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'].toString())
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'].toString())
          : null,
      isEmailVerified: json['isEmailVerified'] ?? false,
      preferences: json['preferences'] != null
          ? Map<String, dynamic>.from(json['preferences'])
          : null,
      isGuest: json['isGuest'] ?? false,
      role: json['role'] ?? 'buyer',
      shopName: json['shopName'],
      shopDescription: json['shopDescription'],
      shopLogo: json['shopLogo'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phoneNumber': phoneNumber,
      'profileImage': profileImage,
      'address': address,
      'city': city,
      'state': state,
      'zipCode': zipCode,
      'country': country,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'isEmailVerified': isEmailVerified,
      'preferences': preferences,
      'isGuest': isGuest,
      'role': role,
      'shopName': shopName,
      'shopDescription': shopDescription,
      'shopLogo': shopLogo,
    };
  }

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? phoneNumber,
    String? profileImage,
    String? address,
    String? city,
    String? state,
    String? zipCode,
    String? country,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isEmailVerified,
    Map<String, dynamic>? preferences,
    bool? isGuest,
    String? role,
    String? shopName,
    String? shopDescription,
    String? shopLogo,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profileImage: profileImage ?? this.profileImage,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      zipCode: zipCode ?? this.zipCode,
      country: country ?? this.country,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      preferences: preferences ?? this.preferences,
      isGuest: isGuest ?? this.isGuest,
      role: role ?? this.role,
      shopName: shopName ?? this.shopName,
      shopDescription: shopDescription ?? this.shopDescription,
      shopLogo: shopLogo ?? this.shopLogo,
    );
  }
}
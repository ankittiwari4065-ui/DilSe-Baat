enum UserRole { user, host, admin }

class DemoUser {
  final String id;
  final String name;
  final String phone;
  final String city;
  final String bio;
  final String preferredLanguage;
  final UserRole role;
  final bool isVerified;
  final DateTime joinedAt;

  const DemoUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.city,
    required this.bio,
    required this.preferredLanguage,
    required this.role,
    required this.isVerified,
    required this.joinedAt,
  });

  DemoUser copyWith({
    String? name,
    String? phone,
    String? city,
    String? bio,
    String? preferredLanguage,
    UserRole? role,
    bool? isVerified,
  }) {
    return DemoUser(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      city: city ?? this.city,
      bio: bio ?? this.bio,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      role: role ?? this.role,
      isVerified: isVerified ?? this.isVerified,
      joinedAt: joinedAt,
    );
  }
}

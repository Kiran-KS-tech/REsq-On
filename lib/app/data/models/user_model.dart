enum UserRole {
  user,
  ambulance,
  police;

  String get displayName {
    switch (this) {
      case UserRole.user:
        return 'Regular User';
      case UserRole.ambulance:
        return 'Ambulance Driver';
      case UserRole.police:
        return 'Police Officer';
    }
  }
}

class UserModel {
  final String uid;
  final String email;
  final String name;
  final UserRole role;
  final String? phoneNumber;
  final String? licenseNumber; // For drivers/police
  final String? emergencyContact;

  UserModel({
    required this.uid,
    required this.email,
    required this.name,
    required this.role,
    this.phoneNumber,
    this.licenseNumber,
    this.emergencyContact,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'role': role.name,
      'phoneNumber': phoneNumber,
      'licenseNumber': licenseNumber,
      'emergencyContact': emergencyContact,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      role: UserRole.values.firstWhere(
        (e) => e.name == map['role'],
        orElse: () => UserRole.user,
      ),
      phoneNumber: map['phoneNumber'],
      licenseNumber: map['licenseNumber'],
      emergencyContact: map['emergencyContact'],
    );
  }
}

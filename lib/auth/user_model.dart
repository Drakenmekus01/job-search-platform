// File: auth/user_model.dart

class UserModel {
  final String uid;
  final String firstName;
  final String middleName;
  final String lastName;
  final String email;
  final String role; // 'client' or 'worker'

  UserModel({
    required this.uid,
    required this.firstName,
    required this.middleName,
    required this.lastName,
    required this.email,
    required this.role,
  });

  // 🔹 Combine full name dynamically when needed
  String get fullName {
    return "$firstName ${middleName.isNotEmpty ? '$middleName ' : ''}$lastName"
        .trim();
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'firstName': firstName,
      'middleName': middleName,
      'lastName': lastName,
      'email': email,
      'role': role,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      firstName: map['firstName'] ?? '',
      middleName: map['middleName'] ?? '',
      lastName: map['lastName'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? '',
    );
  }
}

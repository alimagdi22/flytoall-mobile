class UserEntity {
  final String? id;
  final String firstName;
  final String lastName;
  final String email;
  final String userName;
  final String? phoneNumber;

  const UserEntity({
    this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.userName,
    this.phoneNumber,
  });

  String get fullName => '$firstName $lastName'.trim();
}

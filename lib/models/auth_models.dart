class LoginRequest {
  final String email;
  final String password;

  LoginRequest({required this.email, required this.password});

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
    };
  }
}

class LoginResponse {
  final int status;
  final String? message;
  final String? token;
  // Other fields based on actual response

  LoginResponse({required this.status, this.message, this.token});

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      status: json['status'] ?? 0,
      message: json['message'],
      token: json['returnObject'] != null ? json['returnObject']['token'] : null,
    );
  }
}

class RegisterRequest {
  final String firstName;
  final String lastName;
  final String username;
  final String email;
  final String password;
  final String confirmPassword;
  final String phoneNumber;
  final bool isTemporary;
  final bool isOAuthEnabled;

  RegisterRequest({
    required this.firstName,
    required this.lastName,
    required this.username,
    required this.email,
    required this.password,
    required this.confirmPassword,
    required this.phoneNumber,
    this.isTemporary = false,
    this.isOAuthEnabled = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'username': username,
      'email': email,
      'password': password,
      'confirmPassword': confirmPassword,
      'userPhoneNumber': phoneNumber,
      'isTemporary': isTemporary,
      'isOAuthEnabled': isOAuthEnabled,
    };
  }
}

class User {
  final String? id;
  final String firstName;
  final String lastName;
  final String email;
  final String userName;
  final String? phoneNumber;

  User({
    this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.userName,
    this.phoneNumber,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['email'] ?? '',
      userName: json['userName'] ?? '',
      phoneNumber: json['phoneNumber'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': id,
      'firstName': firstName,
      'lastName': lastName,
      'roleId': null,
      'operatorId': '00000000-0000-0000-0000-000000000000',
      'phoneNumber': phoneNumber,
    };
  }
}

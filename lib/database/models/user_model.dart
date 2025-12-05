/// User model representing a user in the database
class User {
  final int? userId;
  final String userName;
  final String userEmail;
  final String? userPhone;
  final String userPassword;
  final String? registrationDate;

  User({
    this.userId,
    required this.userName,
    required this.userEmail,
    this.userPhone,
    required this.userPassword,
    this.registrationDate,
  });

  /// Convert User to Map for database operations
  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'user_name': userName,
      'user_email': userEmail,
      'user_phone': userPhone,
      'user_password': userPassword,
      'registration_date': registrationDate,
    };
  }

  /// Create User from Map (database result)
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      userId: map['user_id'] as int?,
      userName: map['user_name'] as String,
      userEmail: map['user_email'] as String,
      userPhone: map['user_phone'] as String?,
      userPassword: map['user_password'] as String,
      registrationDate: map['registration_date'] as String?,
    );
  }

  /// Create a copy of User with updated fields
  User copyWith({
    int? userId,
    String? userName,
    String? userEmail,
    String? userPhone,
    String? userPassword,
    String? registrationDate,
  }) {
    return User(
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      userPhone: userPhone ?? this.userPhone,
      userPassword: userPassword ?? this.userPassword,
      registrationDate: registrationDate ?? this.registrationDate,
    );
  }

  @override
  String toString() {
    return 'User(userId: $userId, userName: $userName, userEmail: $userEmail)';
  }
}


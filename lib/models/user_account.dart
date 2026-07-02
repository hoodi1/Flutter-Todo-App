class UserAccount {
  final String email;
  final String passwordHash;
  final String passwordSalt;
  final String securityQuestion;
  final String securityAnswerHash;
  final String securityAnswerSalt;

  UserAccount({
    required this.email,
    required this.passwordHash,
    required this.passwordSalt,
    required this.securityQuestion,
    required this.securityAnswerHash,
    required this.securityAnswerSalt,
  });

  factory UserAccount.fromJson(Map<String, dynamic> json) => UserAccount(
        email: json['email'] as String,
        passwordHash: json['passwordHash'] as String,
        passwordSalt: json['passwordSalt'] as String,
        securityQuestion: json['securityQuestion'] as String,
        securityAnswerHash: json['securityAnswerHash'] as String,
        securityAnswerSalt: json['securityAnswerSalt'] as String,
      );

  Map<String, dynamic> toJson() => {
        'email': email,
        'passwordHash': passwordHash,
        'passwordSalt': passwordSalt,
        'securityQuestion': securityQuestion,
        'securityAnswerHash': securityAnswerHash,
        'securityAnswerSalt': securityAnswerSalt,
      };
}

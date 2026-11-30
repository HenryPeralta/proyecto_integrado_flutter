class UserEntity {
  final String uid;
  final String email;
  final String username;
  final String mobile;

  const UserEntity({
    required this.uid,
    required this.email,
    this.username = '',
    this.mobile = '',
  });
}

/// Editable customer identity shown in the account designs.
///
/// The profile is local until Firebase Authentication and Firestore are
/// connected. Keeping it as a domain model prevents the UI from depending on a
/// particular backend implementation.
class CustomerProfile {
  const CustomerProfile({
    required this.displayName,
    required this.username,
    required this.email,
    required this.phone,
  });

  const CustomerProfile.demo()
    : displayName = 'DP',
      username = 'DP',
      email = 'tahir@example.com',
      phone = '+92 300 0000000';

  final String displayName;
  final String username;
  final String email;
  final String phone;

  CustomerProfile copyWith({
    String? displayName,
    String? username,
    String? email,
    String? phone,
  }) {
    return CustomerProfile(
      displayName: displayName ?? this.displayName,
      username: username ?? this.username,
      email: email ?? this.email,
      phone: phone ?? this.phone,
    );
  }
}

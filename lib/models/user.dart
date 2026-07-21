class UserModel {
  final String fullName;
  final String email;
  final String cellNo;
  final String address;
  final String uid;
  final String displayPreference; // 'name' | 'email' | 'anonymous'
  final String avatarUrl;

  UserModel({
    required this.fullName,
    required this.email,
    required this.cellNo,
    required this.address,
    required this.uid,
    this.displayPreference = 'name',
    this.avatarUrl = '',
  });

  /// Resolves what name to show publicly based on the user's preference.
  String get displayName {
    switch (displayPreference) {
      case 'email':
        return email;
      case 'anonymous':
        return 'Anonymous';
      default:
        return fullName.isNotEmpty ? fullName : email;
    }
  }

  UserModel copyWith({
    String? fullName,
    String? email,
    String? cellNo,
    String? address,
    String? uid,
    String? displayPreference,
    String? avatarUrl,
  }) {
    return UserModel(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      cellNo: cellNo ?? this.cellNo,
      address: address ?? this.address,
      uid: uid ?? this.uid,
      displayPreference: displayPreference ?? this.displayPreference,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'email': email,
      'cellNo': cellNo,
      'address': address,
      'uid': uid,
      'display_preference': displayPreference,
      'avatar_url': avatarUrl,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      cellNo: map['cellNo'] ?? '',
      address: map['address'] ?? '',
      uid: map['uid'] ?? '',
      displayPreference: map['display_preference'] ?? 'name',
      avatarUrl: map['avatar_url'] ?? '',
    );
  }

  @override
  String toString() {
    return 'UserModel(fullName: $fullName, email: $email, cellNo: $cellNo, address: $address, uid: $uid, displayPreference: $displayPreference, avatarUrl: $avatarUrl)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserModel &&
        other.fullName == fullName &&
        other.email == email &&
        other.cellNo == cellNo &&
        other.address == address &&
        other.uid == uid &&
        other.displayPreference == displayPreference &&
        other.avatarUrl == avatarUrl;
  }

  @override
  int get hashCode {
    return fullName.hashCode ^
        email.hashCode ^
        cellNo.hashCode ^
        address.hashCode ^
        uid.hashCode ^
        displayPreference.hashCode ^
        avatarUrl.hashCode;
  }
}

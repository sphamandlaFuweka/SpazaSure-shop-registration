class Store {
  final String uid;
  final DateTime created_at;
  final String business_name;
  final String business_address;
  final String business_reg_no;
  final String password;
  final String business_email;
  final String business_phone_no;
  final String owner_name;
  final String coordinates;
  final String? annotation_id;
  final String bannerUrl;

  Store({
    required this.uid,
    required this.created_at,
    required this.business_name,
    required this.business_address,
    required this.business_reg_no,
    required this.password,
    required this.business_email,
    required this.business_phone_no,
    required this.owner_name,
    required this.coordinates,
    this.annotation_id,
    this.bannerUrl = '',
  });

  factory Store.fromJson(Map<String, dynamic> json) {
    return Store(
      uid: json['uid'] ?? '',
      created_at: DateTime.parse(json['created_at']),
      business_name: json['business_name'] ?? '',
      business_address: json['business_address'] ?? '',
      business_reg_no: json['business_reg_no'] ?? '',
      password: json['password'] ?? '',
      business_email: json['business_email'] ?? '',
      business_phone_no: json['business_phone_no'] ?? '',
      owner_name: json['owner_name'] ?? '',
      coordinates: (json['coordinates'] ?? '').trim(),
      annotation_id: json['annotation_id'],
      bannerUrl: json['banner_url'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'created_at': created_at.toIso8601String(),
      'business_name': business_name,
      'business_address': business_address,
      'business_reg_no': business_reg_no,
      'password': password,
      'business_email': business_email,
      'business_phone_no': business_phone_no,
      'owner_name': owner_name,
      'coordinates': coordinates,
      'annotation_id': annotation_id,
      'banner_url': bannerUrl,
    };
  }

  Store copyWith({
    String? annotation_id,
    String? bannerUrl,
    String? business_name,
    String? owner_name,
    String? business_address,
    String? business_email,
    String? business_phone_no,
    String? business_reg_no,
  }) {
    return Store(
      uid: uid,
      created_at: created_at,
      business_name: business_name ?? this.business_name,
      business_address: business_address ?? this.business_address,
      business_reg_no: business_reg_no ?? this.business_reg_no,
      password: password,
      business_email: business_email ?? this.business_email,
      business_phone_no: business_phone_no ?? this.business_phone_no,
      owner_name: owner_name ?? this.owner_name,
      coordinates: coordinates,
      annotation_id: annotation_id ?? this.annotation_id,
      bannerUrl: bannerUrl ?? this.bannerUrl,
    );
  }

  @override
  String toString() {
    return 'Store(uid: $uid, business_name: $business_name, coordinates: $coordinates)';
  }
}

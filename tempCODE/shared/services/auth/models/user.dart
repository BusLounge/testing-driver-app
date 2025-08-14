class User {
  final String id;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final bool isDriver;
  final bool isVerified;
  final DateTime createdAt;
  final Map<String, dynamic>? additionalData;

  User({
    required this.id,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.isDriver = false,
    this.isVerified = false,
    DateTime? createdAt,
    this.additionalData,
  }) : createdAt = createdAt ?? DateTime.now();

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      email: map['email'],
      displayName: map['displayName'],
      photoUrl: map['photoUrl'],
      isDriver: map['isDriver'] ?? false,
      isVerified: map['isVerified'] ?? false,
      createdAt: map['createdAt'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt']) 
          : null,
      additionalData: map['additionalData'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'isDriver': isDriver,
      'isVerified': isVerified,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'additionalData': additionalData,
    };
  }

  User copyWith({
    String? id,
    String? email,
    String? displayName,
    String? photoUrl,
    bool? isDriver,
    bool? isVerified,
    DateTime? createdAt,
    Map<String, dynamic>? additionalData,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      isDriver: isDriver ?? this.isDriver,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt ?? this.createdAt,
      additionalData: additionalData ?? this.additionalData,
    );
  }
}
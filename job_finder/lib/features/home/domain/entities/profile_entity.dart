class ProfileEntity {
  final int? id;
  final String fullName;
  final String email;
  final String aboutMe;
  final String workExperience;
  final String education;
  final String language;
  final String appreciation;
  final List<String> skills;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ProfileEntity({
    this.id,
    required this.fullName,
    required this.email,
    required this.aboutMe,
    required this.workExperience,
    required this.education,
    required this.language,
    required this.appreciation,
    required this.skills,
    required this.createdAt,
    required this.updatedAt,
  });

  ProfileEntity copyWith({
    int? id,
    String? fullName,
    String? email,
    String? aboutMe,
    String? workExperience,
    String? education,
    String? language,
    String? appreciation,
    List<String>? skills,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProfileEntity(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      aboutMe: aboutMe ?? this.aboutMe,
      workExperience: workExperience ?? this.workExperience,
      education: education ?? this.education,
      language: language ?? this.language,
      appreciation: appreciation ?? this.appreciation,
      skills: skills ?? this.skills,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

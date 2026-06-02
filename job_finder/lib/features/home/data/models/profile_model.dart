import 'dart:convert';

import '../../domain/entities/profile_entity.dart';

class ProfileModel extends ProfileEntity {
  const ProfileModel({
    super.id,
    required super.fullName,
    required super.email,
    required super.aboutMe,
    required super.workExperience,
    required super.education,
    required super.language,
    required super.appreciation,
    required super.skills,
    required super.createdAt,
    required super.updatedAt,
  });

  factory ProfileModel.fromMap(Map<String, Object?> map) {
    return ProfileModel(
      id: map['id'] as int?,
      fullName: map['full_name'] as String,
      email: map['email'] as String,
      aboutMe: map['about_me'] as String,
      workExperience: map['work_experience'] as String,
      education: map['education'] as String,
      language: map['language'] as String,
      appreciation: map['appreciation'] as String,
      skills: List<String>.from(jsonDecode(map['skills_json'] as String) as List<dynamic>),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'about_me': aboutMe,
      'work_experience': workExperience,
      'education': education,
      'language': language,
      'appreciation': appreciation,
      'skills_json': jsonEncode(skills),
      'created_at': createdAt.millisecondsSinceEpoch,
      'updated_at': updatedAt.millisecondsSinceEpoch,
    };
  }

  factory ProfileModel.fromEntity(ProfileEntity entity) {
    return ProfileModel(
      id: entity.id,
      fullName: entity.fullName,
      email: entity.email,
      aboutMe: entity.aboutMe,
      workExperience: entity.workExperience,
      education: entity.education,
      language: entity.language,
      appreciation: entity.appreciation,
      skills: entity.skills,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }
}

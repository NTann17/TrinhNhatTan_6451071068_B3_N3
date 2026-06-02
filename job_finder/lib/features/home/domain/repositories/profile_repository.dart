import '../entities/profile_entity.dart';

abstract class ProfileRepository {
  Future<ProfileEntity?> getProfile();

  Future<ProfileEntity> upsertProfile(ProfileEntity profile);

  Future<void> deleteProfile(int id);
}

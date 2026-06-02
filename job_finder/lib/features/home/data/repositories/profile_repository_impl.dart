import '../../domain/entities/profile_entity.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_local_datasource.dart';
import '../models/profile_model.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileLocalDataSource _localDataSource;

  ProfileRepositoryImpl(this._localDataSource);

  @override
  Future<ProfileEntity?> getProfile() {
    return _localDataSource.getFirstProfile();
  }

  @override
  Future<ProfileEntity> upsertProfile(ProfileEntity profile) async {
    final model = ProfileModel.fromEntity(profile);

    if (model.id == null) {
      return _localDataSource.insertProfile(model);
    }

    return _localDataSource.updateProfile(model);
  }

  @override
  Future<void> deleteProfile(int id) {
    return _localDataSource.deleteProfile(id);
  }
}

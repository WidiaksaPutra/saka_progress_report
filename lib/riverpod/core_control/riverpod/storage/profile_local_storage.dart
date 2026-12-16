// ignore_for_file: no_leading_underscores_for_local_identifiers

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sales_progress_report/model/hive/profile/profile_hive.dart';
import 'package:sales_progress_report/model/service/profile/profile.dart'
    as profile_model;
import 'package:sales_progress_report/shared/theme_hive.dart';

final profileLocalStorage = Provider<ProfileLocalStorage>((ref) {
  return ProfileLocalStorage();
});

class ProfileLocalStorage {
  ProfileLocalStorage();

  Future<bool> isEmpty() async {
    final _box = await profileStorageBox;
    return _box.isEmpty;
  }

  bool _isSame(ProfileHive localProfile, profile_model.Data apiProfile) {
    return localProfile.idUser == apiProfile.idUser &&
        localProfile.username == apiProfile.username &&
        localProfile.pin2 == apiProfile.pin2 &&
        localProfile.empName == apiProfile.empName &&
        localProfile.email == apiProfile.email &&
        localProfile.resignDate == apiProfile.resignDate &&
        localProfile.position == apiProfile.position &&
        localProfile.office == apiProfile.office &&
        localProfile.telegramId == apiProfile.telegramId &&
        localProfile.company == apiProfile.company &&
        localProfile.pathPhoto == apiProfile.pathPhoto &&
        localProfile.officeDesc == apiProfile.officeDesc &&
        localProfile.regional == apiProfile.regional &&
        localProfile.idEmployee == apiProfile.idEmployee &&
        localProfile.locationPermissionRequired ==
            apiProfile.locationPermissionRequired;
  }

  Future<void> save(profile_model.Data profile) async {
    final _box = await profileStorageBox;
    await _box.add(
      ProfileHive(
        idUser: profile.idUser,
        username: profile.username,
        pin2: profile.pin2,
        empName: profile.empName,
        email: profile.email,
        resignDate: profile.resignDate,
        position: profile.position,
        office: profile.office,
        telegramId: profile.telegramId,
        company: profile.company,
        pathPhoto: profile.pathPhoto,
        officeDesc: profile.officeDesc,
        regional: profile.regional,
        idEmployee: profile.idEmployee,
        locationPermissionRequired: profile.locationPermissionRequired,
      ),
    );
  }

  Future<ProfileHive?> get() async {
    final _box = await profileStorageBox;
    if (_box.isEmpty) return null;
    return _box.values.first;
  }

  Future<bool> replaceIfDifferent(profile_model.Data profile) async {
    final _localProfile = await get();
    if (_localProfile != null && _isSame(_localProfile, profile)) {
      return false;
    }

    await clear();
    await save(profile);
    return true;
  }

  Future<void> clear() async {
    final _box = await profileStorageBox;
    await _box.clear();
  }
}

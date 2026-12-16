// ignore_for_file: unused_field, no_leading_underscores_for_local_identifiers

import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sales_progress_report/model/hive/profile/profile_hive.dart';
import 'package:sales_progress_report/model/service/profile/profile.dart'
    as profile_model;
import 'package:sales_progress_report/riverpod/core_control/riverpod/log_riverpod/log_riverpod.dart';
import 'package:sales_progress_report/riverpod/core_control/riverpod/storage/profile_local_storage.dart';
import 'package:sales_progress_report/riverpod/core_control/riverpod/storage/token_local_storage.dart';
import 'package:sales_progress_report/riverpod/core_control/util/current_report_location.dart';
import 'package:sales_progress_report/riverpod/form_laporan/form_laporan_state.dart';
import 'package:sales_progress_report/riverpod/form_laporan/interface_form_laporan.dart';
import 'package:sales_progress_report/service/form_laporan/injection_post_form_visit_sna.dart';
import 'package:sales_progress_report/service/form_laporan/interface_post_form_laporan.dart';
import 'package:sales_progress_report/service/profile/get_profile/injection_get_profile.dart';
import 'package:sales_progress_report/service/profile/get_profile/interface_get_profile.dart';
import 'package:sales_progress_report/shared/theme_hive.dart';

final formLaporan = StateNotifierProvider<FormLaporan, FormLaporanState>((ref) {
  final serviceFormLaporan = ref.read(injectionPostFormLaporanApi);
  final tokenLocalStorage = ref.read(globalLocalStorage);
  final profileStorage = ref.read(profileLocalStorage);
  final serviceGetProfile = ref.read(injectionGetProfile);
  return FormLaporan(
    ref,
    serviceFormLaporan,
    tokenLocalStorage,
    profileStorage,
    serviceGetProfile,
    CurrentReportLocation(),
  );
});

class FormLaporan extends StateNotifier<FormLaporanState>
    implements InterfaceFormLaporan {
  final Ref ref;
  final InterfacePostFormLaporan _serviceFormLaporan;
  final TokenLocalStorage _tokenLocalStorage;
  final ProfileLocalStorage _profileLocalStorage;
  final InterfaceGetProfile _serviceGetProfile;
  final CurrentReportLocation _currentReportLocation;
  FormLaporan(
    this.ref,
    this._serviceFormLaporan,
    this._tokenLocalStorage,
    this._profileLocalStorage,
    this._serviceGetProfile,
    this._currentReportLocation,
  ) : super(FormLaporanState(code: '0', status: '', message: ''));

  void _writeLog({
    required String transactionType,
    required String actionDetails,
    required String status,
    required String tableName,
  }) {
    unawaited(() async {
      try {
        final username =
            (await usernameBox).get('username', defaultValue: '').toString();
        await ref.read(logRiverpod.notifier).logData(
              username: username,
              module: "sales",
              transactionType: transactionType,
              actionDetails: actionDetails,
              status: status,
              tableName: tableName,
            );
      } catch (e) {
        print("testing form laporan log failed $e");
      }
    }());
  }

  Future<bool> _locationRequired({required String token}) async {
    ProfileHive? _profile = await _profileLocalStorage.get();
    if (_profile != null) {
      _writeLog(
        transactionType: "GET",
        actionDetails:
            "profile local tersedia location_required=${_profile.locationPermissionRequired}",
        status: "1",
        tableName: "profile_storage",
      );
      return _profile.locationPermissionRequired == true;
    }

    _writeLog(
      transactionType: "GET",
      actionDetails: "profile local kosong, mengambil profile dari api",
      status: "1",
      tableName: "profile",
    );
    final _profileResponse = await _serviceGetProfile.getProfile(token: token);
    if (_profileResponse['code'] == 200 && _profileResponse['data'] != null) {
      final profile_model.Data _profileData = _profileResponse['data'];
      await _profileLocalStorage.save(_profileData);
      _writeLog(
        transactionType: "GET",
        actionDetails:
            "profile api tersimpan location_required=${_profileData.locationPermissionRequired}",
        status: "1",
        tableName: "profile_storage",
      );
      return _profileData.locationPermissionRequired == true;
    }

    _writeLog(
      transactionType: "GET",
      actionDetails:
          "profile api gagal code=${_profileResponse['code']} message=${_profileResponse['message']}",
      status: "0",
      tableName: "profile",
    );
    return false;
  }

  Future<bool> locationRequired() async {
    final global = await _tokenLocalStorage.get();
    return _locationRequired(token: global['token'] ?? '');
  }

  @override
  Future<void> formLaporan({
    required String id,
    required String projectInputType,
    required String reportDescription,
    required String type,
    required String title,
    required List<String> reportImages,
  }) async {
    try {
      final Map<String, String?> _global = await _tokenLocalStorage.get();
      _writeLog(
        transactionType: "INSERT",
        actionDetails:
            "mulai submit form laporan type=$type project_input_type=$projectInputType images=${reportImages.length}",
        status: "1",
        tableName: "progress-reports",
      );
      String _latitude = "0";
      String _longitude = "0";
      final bool _isLocationRequired =
          await _locationRequired(token: _global['token']!);
      if (_isLocationRequired) {
        _writeLog(
          transactionType: "GET",
          actionDetails: "pengecekan lokasi laporan dimulai",
          status: "1",
          tableName: "location",
        );
        final _position = await _currentReportLocation.getBestPosition();
        _latitude = _position.latitude.toString();
        _longitude = _position.longitude.toString();
        _writeLog(
          transactionType: "GET",
          actionDetails: "pengecekan lokasi laporan berhasil",
          status: "1",
          tableName: "location",
        );
      } else {
        _writeLog(
          transactionType: "GET",
          actionDetails:
              "pengecekan lokasi laporan dilewati location_required=false",
          status: "1",
          tableName: "location",
        );
      }

      final _responsLaporan = await _serviceFormLaporan.postFormLaporan(
        id: id,
        projectInputType: projectInputType,
        reportDescription: reportDescription,
        reportImages: reportImages,
        type: type,
        title: title,
        token: _global['token']!,
        latitude: _latitude,
        longitude: _longitude,
      );
      state = state.copyWith(
        code: _responsLaporan['code'].toString(),
        status: _responsLaporan['status'].toString(),
        message: _responsLaporan['message'].toString(),
      );
      _writeLog(
        transactionType: "INSERT",
        actionDetails:
            "submit form laporan selesai code=${_responsLaporan['code']} message=${_responsLaporan['message']}",
        status: _responsLaporan['code'].toString() == "200" ? "1" : "0",
        tableName: "progress-reports",
      );
    } catch (e) {
      state = state.copyWith(code: '999', message: '$e', status: "");
      _writeLog(
        transactionType: "INSERT",
        actionDetails: "submit form laporan exception $e",
        status: "0",
        tableName: "progress-reports",
      );
    }
  }
}

// ignore_for_file: no_leading_underscores_for_local_identifiers, await_only_futures

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sales_progress_report/riverpod/authentication_riverpod/login_riverpod/form_login_riverpod_state.dart';
import 'package:sales_progress_report/riverpod/core_control/riverpod/log_riverpod/log_riverpod.dart';
import 'package:sales_progress_report/riverpod/core_control/riverpod/storage/profile_local_storage.dart';
import 'package:sales_progress_report/service/authentication/login/excaption_login.dart';
import 'package:sales_progress_report/service/authentication/login/injection_login.dart';
import 'package:sales_progress_report/service/authentication/login/interface_login.dart';
import 'package:sales_progress_report/service/profile/get_profile/injection_get_profile.dart';
import 'package:sales_progress_report/service/profile/get_profile/interface_get_profile.dart';
import 'package:sales_progress_report/session/session_notifier.dart';
import 'package:sales_progress_report/riverpod/authentication_riverpod/login_riverpod/helper_initial.dart';
import 'package:sales_progress_report/shared/theme_hive.dart';
import 'interface_form_login_riverpod.dart';

final formLoginRiverpod =
    StateNotifierProvider<FormLoginRiverpod, FormLoginRiverpodState>((ref) {
  final serviceLogin = ref.read(injectionLogin);
  final serviceGetProfile = ref.read(injectionGetProfile);
  return FormLoginRiverpod(ref, serviceLogin, serviceGetProfile);
});

class FormLoginRiverpod extends StateNotifier<FormLoginRiverpodState>
    implements InterfaceFormLoginRiverpod {
  final Ref ref;
  final InterfaceLogin serviceLogin;
  final InterfaceGetProfile serviceGetProfile;
  FormLoginRiverpod(this.ref, this.serviceLogin, this.serviceGetProfile)
      : super(FormLoginRiverpodState(
            statusDialog: 0, message: '', statusCode: ''));

  @override
  Future<FormLoginRiverpodState> loginData({
    required String username,
    required String password,
    required bool connection,
  }) async {
    print("LOGIN_FLOW start username=$username connection=$connection");
    if (username != "" && password != "" && connection == true) {
      try {
        print("testing login riverpod 1 request api start");
        final _loginProses = await serviceLogin.loginUser(
          username: username,
          password: password,
        );
        print(
            "testing login riverpod 2 request api success token=${_loginProses.token}");

        state = state.copyWith(
            statusDialog: 1, message: 'success', statusCode: '200');
        print("testing login riverpod 3 state success set");

        ref.read(logRiverpod.notifier).logData(
              username: username,
              module: "authentication",
              transactionType: "LOGIN",
              actionDetails: "login berhasil",
              status: "1",
              tableName: "login",
            );
        print("testing login riverpod 4 logData success requested");

        final typeBox = await dropdownListTypeProgressReportBox;
        final projectBox = await dropdownListProjectProgressReportBox;
        final bool shouldBlockForDropdownInit =
            typeBox.values.isEmpty || projectBox.values.isEmpty;
        print(
            "testing login riverpod 4a dropdown_init_required=$shouldBlockForDropdownInit type_count=${typeBox.values.length} project_count=${projectBox.values.length}");

        try {
          if (shouldBlockForDropdownInit) {
            print("testing login riverpod 5 clear dropdown start");
            await typeBox.clear();
            await projectBox.clear();
            print("testing login riverpod 6 clear dropdown done");
          }
        } catch (e) {
          print("testing login riverpod 7 clear dropdown failed $e");
        }

        try {
          print("testing login riverpod 8 save token start");
          await ref.read(sessionNotifierProvider.notifier).dataToken(
                _loginProses.token,
                _loginProses.endPoin1,
                _loginProses.endPoin2,
              );
          print("testing login riverpod 9 save token done");
        } catch (e) {
          print("testing login riverpod 10 save token failed $e");
        }

        try {
          final _profileLocalStorage = ref.read(profileLocalStorage);
          print("testing login riverpod 10a get profile start");
          final _profileResponse =
              await serviceGetProfile.getProfile(token: _loginProses.token);
          print(
              "testing login riverpod 10b get profile response code=${_profileResponse['code']}");
          if (_profileResponse['code'] == 200 &&
              _profileResponse['data'] != null) {
            final bool _profileUpdated = await _profileLocalStorage
                .replaceIfDifferent(_profileResponse['data']);
            print(
                "testing login riverpod 10c profile_updated=$_profileUpdated");
          }
        } catch (e) {
          print("testing login riverpod 10e get/save profile failed $e");
        }

        try {
          print("testing login riverpod 11 save username password start");
          await (await usernameBox).put('username', username);
          await (await passwordBox).put('password', password);
          print("testing login riverpod 12 save username password done");
        } catch (e) {
          print("testing login riverpod 13 save username password failed $e");
        }

        try {
          print("testing login riverpod 14 save mode_online start");
          await (await modeOnlineBox).put('mode_online', true);
          print("testing login riverpod 15 save mode_online done");
        } catch (e) {
          print("testing login riverpod 16 save mode_online failed $e");
        }

        try {
          print("testing login riverpod 17 preload start");
          if (shouldBlockForDropdownInit) {
            await ref.read(loginInitProvider.future);
            print("testing login riverpod 18 preload awaited done");
          } else {
            unawaited(ref.read(loginInitProvider.future).catchError((e) {
              print("testing login riverpod 18 preload failed $e");
            }));
          }
        } catch (e) {
          print("testing login riverpod 19 preload dispatch failed $e");
        }

        print("testing login riverpod 20 end success");
        return state;
      } on ExcaptionLogin catch (e) {
        print(
            "testing login riverpod 21 api failed code=${e.statusCode} message=${e.statusMessage}");
        print(
            "testing login reason=api login gagal code=${e.statusCode} message=${e.statusMessage}");
        ref.read(logRiverpod.notifier).logData(
              username: username,
              module: "authentication",
              transactionType: "LOGIN",
              actionDetails: "login gagal ${e.statusCode} ${e.statusMessage}",
              status: "0",
              tableName: "login",
            );

        state = state.copyWith(
          statusDialog: 2,
          message: e.statusMessage,
          statusCode: e.statusCode,
        );
        return state;
      } catch (e) {
        print("testing login riverpod 22 unexpected failed $e");
        print("testing login reason=login riverpod unexpected error $e");
        ref.read(logRiverpod.notifier).logData(
              username: username,
              module: "authentication",
              transactionType: "LOGIN",
              actionDetails: "login gagal unknown $e",
              status: "0",
              tableName: "login",
            );

        state = state.copyWith(
          statusDialog: 2,
          message: e.toString(),
          statusCode: '1000',
        );
        return state;
      }
    } else {
      print("testing login riverpod 23 invalid input or connection");
      print(
          "testing login reason=username/password kosong atau koneksi offline");
      state = state.copyWith(
          statusDialog: 2,
          message: 'isi username dan password dengan benar...',
          statusCode: '403');
      return state;
    }
  }
}

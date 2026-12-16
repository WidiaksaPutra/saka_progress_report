// ignore_for_file: unused_local_variable, no_leading_underscores_for_local_identifiers

import 'dart:convert';

import 'package:sales_progress_report/model/service/profile/profile.dart';
import 'package:sales_progress_report/service/konstanta.dart';
import 'package:sales_progress_report/service/profile/get_profile/interface_get_profile.dart';

class GetProfile implements InterfaceGetProfile {
  @override
  late Map<String, dynamic> dataProfile = {};

  @override
  String urlGetProfile = "/me";

  @override
  Future getProfile({required String token}) async {
    try {
      final responsBody = await BASICAPI.client.get(
        Uri.parse("${BASICAPI.baseURL}$urlGetProfile"),
        headers: <String, String>{
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json; charset=UTF-8',
          "Accept": "application/json",
          "Connection": "keep-alive",
        },
      ).timeout(const Duration(minutes: 3));
      final _jsonData = responsBody.body;
      final _profile = Profile.fromJson(_jsonData);

      final _meta = _profile.meta;
      final _data = _profile.data;

      print("testing data get profile ${_meta!.code}");
      if (_meta.code == 200) {
        final parse = await json.decode(_jsonData);
        Profile _profileData = Profile.fromMap(parse);
        return dataProfile = {
          'code': _meta.code,
          'message': _meta.message,
          'data': _data
        };
      } else {
        return dataProfile = {
          'code': _meta.code,
          'message': _meta.message,
          'data': null
        };
      }
    } catch (e) {
      return dataProfile = {'code': '999', 'message': '$e', 'data': null};
    }
  }
}

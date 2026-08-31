// ignore_for_file: no_leading_underscores_for_local_identifiers, avoid_init_to_null, unnecessary_null_comparison

import 'dart:async';
import 'dart:convert';

import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:sales_progress_report/model/service/authentication/login.dart';
import 'package:sales_progress_report/service/authentication/login/excaption_login.dart';
import 'package:sales_progress_report/service/authentication/login/interface_login.dart';
import 'package:sales_progress_report/service/authentication/login/result_login.dart';
import 'package:sales_progress_report/service/konstanta.dart';
import 'package:sales_progress_report/shared/theme_hive.dart';
import 'package:sales_progress_report/shared/theme_konstanta.dart';

class LoginApi implements InterfaceLogin{
  
  @override
  Future<ResultLogin> loginUser({
    required String username,
    required String password,
  }) async {
    try {
      print("testing login api 1 request start username=$username");
      final responsBody = await BASICAPI.client.post(Uri.parse(BASICAPI.urlLogin),
        headers: <String, String> {
          'Content-Type': 'application/json; charset=UTF-8',
          "Accept": "application/json",
          "Connection": "keep-alive",
        },
        body: jsonEncode(<String, String>{
          "username": username,
          "password": password,
        }),
      ).timeout(const Duration(seconds: 30));
      print("testing login api 2 response received status=${responsBody.statusCode}");
      final _jsonData = responsBody.body;
      print("testing login api 3 response body received");
      
      final _loginRespons = loginModelFromJson(_jsonData);
      print("testing login api 4 json parsed");
      
      final _meta = _loginRespons.meta;
      final _data = _loginRespons.data;
      // print("testing login 3 ${_meta?.code} ${_meta?.message} $username $password");
      print("testing login api 5 data=$_data metaCode=${_meta?.code}");
      if(_meta == null || _data == null || _meta.code != 200){
        print("testing login api 6 meta/data invalid");
        print("testing login reason=meta/data login tidak valid code=${_meta?.code} message=${_meta?.message}");
        throw ExcaptionLogin(
          statusCode: _meta?.code.toString() ?? '1000',
          statusMessage: _meta?.message.toString() ?? 'data null, tolong login ulang',
        );
      }

      print("testing login api 7 clear token box start");
      await (await accessTokenBox).clear();
      print("testing login api 8 put access token start");
      await (await accessTokenBox).put("access_token", _loginRespons.data!.token.toString());
      print("testing data token ${_loginRespons.data!.token}");
      final decodedJwt = JWT.verify((await accessTokenBox).get('access_token')!, SecretKey(screatKey));
      print("testing login api 10 jwt verified exp=${decodedJwt.payload['exp']}");
      await (await accessTokenBox).put("exp_token", decodedJwt.payload['exp'].toString());
      print("testing login api 11 exp token stored");
      
      print("testing login api 12 return result login success");
      return ResultLogin(
        token: _data.token.toString(),
        endPoin1: _data.endpointPermissions![0],
        endPoin2: _data.endpointPermissions![1],
      );
    } on TimeoutException {
      print("testing login api 13 timeout exception");
      print("testing login reason=request login timeout");
      throw ExcaptionLogin(
        statusCode: '408',
        statusMessage: 'Koneksi timeout...',
      );
    } on ExcaptionLogin {
      print("testing login api 14 rethrow excaptionlogin");
      rethrow;
    } catch (e) {
      print("testing login api 15 unexpected error $e");
      print("testing login reason=api login unexpected error $e");
      throw ExcaptionLogin(
        statusCode: '1000',
        statusMessage: e.toString(),
      );
    }
  }
}

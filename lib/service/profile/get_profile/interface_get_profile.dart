// ignore_for_file: non_constant_identifier_names

abstract class InterfaceGetProfile {
  late String urlGetProfile = "";
  late Map<String, dynamic> dataProfile = {};
  Future getProfile({required String token});
}

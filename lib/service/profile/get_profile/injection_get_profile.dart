import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sales_progress_report/service/profile/get_profile/get_profile.dart';
import 'package:sales_progress_report/service/profile/get_profile/interface_get_profile.dart';

final injectionGetProfile = Provider<InterfaceGetProfile>(
  (ref) {
    return GetProfile();
  },
);

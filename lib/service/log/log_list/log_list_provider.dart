import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sales_progress_report/service/log/log_list/interface_log_list_saka_mobile_api.dart';
import 'package:sales_progress_report/service/log/log_list/log_list_saka_mobile.dart';

final logListSakaMobileApiProvider = Provider<InterfaceLogListSakaMobileApi>(
  (ref) => LogListSakaMobileApi(),
);

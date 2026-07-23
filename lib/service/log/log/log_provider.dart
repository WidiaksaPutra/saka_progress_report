import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sales_progress_report/service/log/log/interface_log_saka_mobile_api.dart';
import 'package:sales_progress_report/service/log/log/log_saka_mobile.dart';

final logSakaMobileApiProvider = Provider<InterfaceLogSakaMobileApi>(
  (ref) => LogSakaMobileApi(),
);

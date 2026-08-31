// ignore_for_file: non_constant_identifier_names, no_leading_underscores_for_local_identifiers, use_build_context_synchronously, await_only_futures
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sales_progress_report/riverpod/authentication_riverpod/login_riverpod/helper_initial.dart';
import 'package:sales_progress_report/shared/theme_hive.dart';
import 'package:sales_progress_report/ui/modul/menu/helper/bottom_menu_navigation_helper.dart';
import 'package:sales_progress_report/ui/modul/menu/menu_page_connect.dart';

final onTapReportProvider = Provider<OnTapReportProvider>((ref) {
  return OnTapReportProvider(ref);
});

class OnTapReportProvider {
  final Ref ref;
  OnTapReportProvider(this.ref);
  Future<void> onTapReport() async {
    ref.read(selectedIndex.notifier).state =
        BottomMenuNavigationHelper.formReportIndex;

    unawaited(Future(() async {
      final typeBox = await dropdownListTypeProgressReportBox;
      final projectBox = await dropdownListProjectProgressReportBox;
      if (typeBox.values.isEmpty || projectBox.values.isEmpty) {
        print(
          "testing data dropdrown project onTapReport preload_again type_count=${typeBox.values.length} project_count=${projectBox.values.length}",
        );
        await ref.read(reportDropdownInitProvider).load(forceReload: false);
      }
    }));
  }
}

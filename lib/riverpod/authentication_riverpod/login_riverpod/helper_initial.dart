// ignore_for_file: await_only_futures, no_leading_underscores_for_local_identifiers
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sales_progress_report/riverpod/core_control/util/get_retry.dart';
import 'package:sales_progress_report/riverpod/dropdown_riverpod/dropdown_riverpod_list_project/dropdown_riverpod_list_project.dart';
import 'package:sales_progress_report/riverpod/dropdown_riverpod/dropdown_riverpod_list_type/dropdown_riverpod_list_type.dart';
import 'package:sales_progress_report/shared/theme_hive.dart';

final reportDropdownInitProvider = Provider<ReportDropdownInitProvider>((ref) {
  return ReportDropdownInitProvider(ref);
});

final loginInitProvider = FutureProvider.autoDispose<void>((ref) async {
  await ref.read(reportDropdownInitProvider).load(forceReload: false);
});

class ReportDropdownInitProvider {
  final Ref ref;

  ReportDropdownInitProvider(this.ref);

  Future<void> load({required bool forceReload}) async {
    final typeBox = await dropdownListTypeProgressReportBox;
    final projectBox = await dropdownListProjectProgressReportBox;

    final bool shouldLoadTypes = forceReload || typeBox.values.isEmpty;
    final bool shouldLoadProjects = forceReload || projectBox.values.isEmpty;

    print(
      "testing data dropdrown project init forceReload=$forceReload type_count=${typeBox.values.length} project_count=${projectBox.values.length}",
    );

    if (forceReload) {
      await typeBox.clear();
      await projectBox.clear();
      print("testing data dropdrown project init cleared_all");
    }

    if (shouldLoadTypes) {
      await runWithRetry(() async {
        await ref
            .read(dropdownRiverpodListTypeProgressReport.notifier)
            .dropdownListTypeProgressReport();
      });
    }

    final List dropdownTypeList = typeBox.values.toList();
    final tasks = <Future<void> Function()>[];

    if (shouldLoadProjects && dropdownTypeList.isNotEmpty) {
      for (final data in dropdownTypeList) {
        if (data.projectInputType.toString() == "select") {
          tasks.add(() async {
            await ref
                .read(dropdownRiverpodListProjectProgressReport.notifier)
                .dropdownListProjectProgressReport(type: data.type.toString());
          });
        }
      }
    }

    for (var i = 0; i < tasks.length; i += 3) {
      final batch = tasks.skip(i).take(3).map((t) => runWithRetry(t));
      await Future.wait(batch);
    }

    print(
      "testing data dropdrown project init done type_count=${typeBox.values.length} project_count=${projectBox.values.length}",
    );
  }
}

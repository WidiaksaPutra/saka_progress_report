// ignore_for_file: no_leading_underscores_for_local_identifiers, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sales_progress_report/riverpod/authentication_riverpod/login_riverpod/helper_initial.dart';
import 'package:sales_progress_report/riverpod/core_control/riverpod/connection_basic/connection_basic.dart';
import 'package:sales_progress_report/riverpod/dropdown_riverpod/dropdown_riverpod_list_project/dropdown_riverpod_list_project.dart';
import 'package:sales_progress_report/riverpod/dropdown_riverpod/dropdown_riverpod_list_type/dropdown_riverpod_list_type.dart';
import 'package:sales_progress_report/ui/modul/form_visit/body_form_visit.dart';
import 'package:sales_progress_report/routes/route_name.dart';
import 'package:sales_progress_report/shared/theme_color.dart';
import 'package:sales_progress_report/shared/theme_hive.dart';
import 'package:sales_progress_report/ui/core_ui/componen/customize/dialog/componen_dialog_form.dart';

class FormRefreshDialog extends HookConsumerWidget {
  const FormRefreshDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final _statusBack = useState<int>(0);
    final _reportText = useState<String>(
      "halaman akan di refresh dan data didalam form akan dihapus, apakah anda yakin melakukan refresh halaman ini...?",
    );
    final _connectionState =
        ref.watch(connectionBasicRiverpod.select((state) => state));
    final bool isConnectionUnavailable = _connectionState.loading == false &&
        _connectionState.connection == false;
    final String reportText = isConnectionUnavailable
        ? "Koneksi internet tidak stabil. Refresh tidak dapat dilanjutkan agar data lokal tetap aman. Silakan periksa jaringan lalu coba lagi."
        : _reportText.value;
    return ComponenDialogForm(
      showYesButton: !isConnectionUnavailable,
      onTapConfirm: () async {
        if (isConnectionUnavailable) {
          _reportText.value = reportText;
          _statusBack.value = 0;
          return;
        }

        if (_statusBack.value == 2) {
          final router = GoRouter.of(context);
          Navigator.of(context).pop();
          router.go(
            RouteName.menuPageConnect,
            extra: {
              'select': 1,
              'refresh': DateTime.now().millisecondsSinceEpoch,
            },
          );
          return;
        }

        if (_statusBack.value == 3) {
          return;
        }

        _statusBack.value = 3;

        Future.microtask(() async {
          try {
            print("refresh_form_laporan start");

            final _gambarBox = await listGambarFormLaporanBox;
            final _textBox = await textFormLaporanBox;
            final _typeBox = await dropdownListTypeProgressReportBox;
            final _projectBox = await dropdownListProjectProgressReportBox;
            print(
              "refresh_form_laporan before_clear gambar=${_gambarBox.values.length} text=${_textBox.values.length} type=${_typeBox.values.length} project=${_projectBox.values.length}",
            );

            // Refresh hanya menyentuh storage laporan, lalu memuat ulang semuanya dari database.
            await _gambarBox.clear();
            await _textBox.clear();
            await _typeBox.clear();
            await _projectBox.clear();
            print("refresh_form_laporan cleared_all");

            ref.invalidate(dropdownRiverpodListTypeProgressReport);
            ref.invalidate(dropdownRiverpodListProjectProgressReport);
            ref.read(typePelaporan.notifier).state = null;
            ref.read(projectInputTypePelaporan.notifier).state = null;
            ref.read(projectPelaporan.notifier).state = null;
            ref.read(idProjectPelaporan.notifier).state = null;
            ref.read(typePelaporanError.notifier).state = false;
            ref.read(gambarLaporanError.notifier).state = false;
            ref.read(laporanProgressError.notifier).state = false;
            ref.read(enableSearchTypePelaporan.notifier).state = true;
            ref.read(textFormLaporan.notifier).state = _textBox;

            await ref.read(reportDropdownInitProvider).load(forceReload: true);
            print(
              "refresh_form_laporan reload_done type=${_typeBox.values.length} project=${_projectBox.values.length}",
            );

            print(
              "refresh_form_laporan done type_count=${_typeBox.values.length} project_count=${_projectBox.values.length}",
            );

            if (context.mounted) {
              _statusBack.value = 2;
            }
          } catch (e) {
            print("refresh_form_laporan error=$e");
            if (context.mounted) {
              _statusBack.value = 0;
            }
          }
        });
      },
      onTapCancel: () {
        if (_statusBack.value == 3) {
          return;
        }
        Navigator.of(context).pop();
      },
      statusBack: _statusBack.value,
      reportText: reportText,
      checkText: 'berhasil melakukan refresh, kembali ke menu report...',
      textYes: 'Ya',
      textNo: 'Tidak',
      successButtonText: 'Ok',
      primaryColorYes: kOrangeColor,
      primaryColorNo: kGreenColor,
    );
  }
}

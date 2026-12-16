// ignore_for_file: invalid_use_of_protected_member, prefer_const_constructors, no_leading_underscores_for_local_identifiers, unrelated_project_equality_checks, use_build_context_synchronously, await_only_futures, unused_element, must_be_immutable

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sales_progress_report/riverpod/dropdown_riverpod/dropdown_riverpod_list_type/dropdown_riverpod_list_type.dart';
import 'package:sales_progress_report/shared/theme_color.dart';
import 'package:sales_progress_report/shared/theme_hive.dart';
import 'package:sales_progress_report/ui/core_ui/componen/basic/componen_dropdown_form_2_1.dart';
import 'package:sales_progress_report/ui/modul/form_visit/body_form_visit.dart';

class DropdownTypeProgress extends HookConsumerWidget {
  late bool enableSearch;
  DropdownTypeProgress({super.key, required this.enableSearch});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final _jenisType = useState<List<String>>([]);
    final _textFormLaporan = useState<Box<dynamic>?>(null);
    final _statusController = useState<bool>(false);

    final _typePelaporan = ref.watch(typePelaporan.select((state) => state));
    final _projectInputTypePelaporan =
        ref.watch(projectInputTypePelaporan.select((state) => state));

    _textFormLaporan.value =
        ref.watch(textFormLaporan.select((state) => state));

    Future<void> _loadJenisTypeFromLocalStorage() async {
      final List _dropdownProgressReport =
          (await dropdownListTypeProgressReportBox).values.toList();
      if (_dropdownProgressReport.isNotEmpty) {
        final List<String> _latestList = [];
        for (var data in _dropdownProgressReport) {
          _latestList.add("0_ ${data.type}_${data.projectInputType}");
        }
        _jenisType.value = _latestList;
      } else {
        _jenisType.value = [];
      }
    }

    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await _loadJenisTypeFromLocalStorage();
      });
      return null;
    }, [_typePelaporan, _projectInputTypePelaporan]);

    final searchOnTap = useCallback(({
      required String value,
    }) async {
      List _data = value.split("_");
      final String _selectedType = _data[1].toString().trim();
      final String _selectedProjectInputType = _data[2].toString().trim();
      print(
        "testing data dropdrown project type_select raw=$value parsed_type=$_selectedType parsed_project_input=$_selectedProjectInputType",
      );
      ref.read(typePelaporan.notifier).state = null;
      ref.read(projectInputTypePelaporan.notifier).state = null;

      ref.read(idProjectPelaporan.notifier).state = null;

      ref.read(typePelaporan.notifier).state = _selectedType;
      ref.read(projectInputTypePelaporan.notifier).state =
          _selectedProjectInputType;
    }, []);

    return ComponenDropdownForm2_1(
      onSelected: (String value) async {
        FocusManager.instance.primaryFocus?.unfocus();
        ref.read(typePelaporanError.notifier).state = false;
        _textFormLaporan.value?.put('dropdownTypeProgress', value);
        await searchOnTap(value: value);
      },
      listStore: _jenisType.value,
      fieldViewBuilder: (context, controller, focusNode, onEditingComplete) {
        String? _savedValue =
            _textFormLaporan.value?.get('dropdownTypeProgress');
        if (_savedValue != null && controller.text.isEmpty) {
          List<String> _data =
              _savedValue.split('_').where((e) => e.isNotEmpty).toList();
          controller.text = _data[1];
        }
        if (enableSearch == true) {
          if (_statusController.value == true) {
            _statusController.value = false;
            _textFormLaporan.value?.clear();
            controller.clear();
          }
        } else {
          if (_statusController.value == false) {
            _statusController.value = true;
          }
        }

        return TextFormField(
          onTap: () async {
            ref.read(typePelaporanError.notifier).state = false;
            ref.read(typePelaporan.notifier).state = null;
            ref.read(projectInputTypePelaporan.notifier).state = null;
            ref.read(idProjectPelaporan.notifier).state = null;
            await _textFormLaporan.value?.delete('dropdownTypeProgress');
            controller.clear();

            final bool _modeOnline =
                (await modeOnlineBox).get('mode_online') == true;
            try {
              if (_modeOnline == true) {
                await ref
                    .read(dropdownRiverpodListTypeProgressReport.notifier)
                    .dropdownListTypeProgressReport();
              }
              await _loadJenisTypeFromLocalStorage();
              focusNode.unfocus();
              await Future<void>.delayed(const Duration(milliseconds: 1));
              focusNode.requestFocus();
            } catch (_) {
              await _loadJenisTypeFromLocalStorage();
              focusNode.unfocus();
              await Future<void>.delayed(const Duration(milliseconds: 1));
              focusNode.requestFocus();
            }
          },
          keyboardType: TextInputType.multiline,
          maxLines: null,
          enabled: enableSearch,
          controller: controller,
          focusNode: focusNode,
          onEditingComplete: onEditingComplete,
          decoration: InputDecoration(
            hintText: 'Pilih Type Pelaporan',
            labelText: 'Pilih Type Pelaporan',
            labelStyle: const TextStyle(color: kPrimaryColor),
            contentPadding:
                EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            enabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(
                  color: Colors.grey), // Ubah warna border ketika tidak fokus
              borderRadius: BorderRadius.circular(5.0.r),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(
                  color: kPrimaryColor), // Ubah warna border saat fokus
              borderRadius: BorderRadius.circular(5.0.r),
            ),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return "Harap pilih type pelaporan";
            }
            return null;
          },
        );
      },
    );
  }
}

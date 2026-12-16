// ignore_for_file: invalid_use_of_protected_member, prefer_const_constructors, no_leading_underscores_for_local_identifiers, unrelated_project_equality_checks, use_build_context_synchronously, await_only_futures, unused_element, must_be_immutable

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sales_progress_report/riverpod/dropdown_riverpod/dropdown_riverpod_list_project/dropdown_riverpod_list_project.dart';
import 'package:sales_progress_report/shared/theme_color.dart';
import 'package:sales_progress_report/shared/theme_hive.dart';
import 'package:sales_progress_report/ui/core_ui/componen/basic/componen_dropdown_form_2_1.dart';
import 'package:sales_progress_report/ui/modul/form_visit/body_form_visit.dart';

class DropdownProjectProgress extends HookConsumerWidget {
  late bool enableSearch;
  final String type;
  DropdownProjectProgress(
      {super.key, required this.enableSearch, required this.type});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final _jenisProject = useState<List<String>>([]);
    final _textFormLaporan = useState<Box<dynamic>?>(null);
    final _statusController = useState<bool>(false);

    _textFormLaporan.value =
        ref.watch(textFormLaporan.select((state) => state));
    final _projectPelaporan =
        ref.watch(projectPelaporan.select((state) => state));
    final _idProjectPelaporan =
        ref.watch(idProjectPelaporan.select((state) => state));

    String _type = type.trim();

    Future<void> _loadJenisProjectFromLocalStorage() async {
      final List _dropdownProgressReport =
          (await dropdownListProjectProgressReportBox).values.toList();
      if (_dropdownProgressReport.isNotEmpty) {
        final List<String> _latestList = [];
        for (var data in _dropdownProgressReport) {
          if (data.type.toString().trim() == _type) {
            _latestList.add("0_ ${data.label}_${data.id}");
          }
        }
        _jenisProject.value = _latestList;
      } else {
        _jenisProject.value = [];
      }
    }

    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await _loadJenisProjectFromLocalStorage();
      });
      return null;
    }, [_projectPelaporan, _idProjectPelaporan, _type]);

    final searchOnTap = useCallback(({
      required String value,
    }) async {
      List _data = value.split("_");
      final String _selectedProject = _data[1].toString().trim();
      final String _selectedId = _data[2].toString().trim();
      print(
        "testing data dropdrown project project_select raw=$value parsed_project=$_selectedProject parsed_id=$_selectedId type=$_type",
      );
      ref.read(projectPelaporan.notifier).state = null;
      ref.read(idProjectPelaporan.notifier).state = null;

      ref.read(projectPelaporan.notifier).state = _selectedProject;
      ref.read(idProjectPelaporan.notifier).state = _selectedId;
    }, []);

    return ComponenDropdownForm2_1(
      onSelected: (String value) async {
        FocusManager.instance.primaryFocus?.unfocus();
        _textFormLaporan.value?.put('dropdownProjectProgress', value);
        await searchOnTap(value: value);
      },
      listStore: _jenisProject.value,
      fieldViewBuilder: (context, controller, focusNode, onEditingComplete) {
        String? _savedValue =
            _textFormLaporan.value?.get('dropdownProjectProgress');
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
            ref.read(projectPelaporan.notifier).state = null;
            ref.read(idProjectPelaporan.notifier).state = null;
            await _textFormLaporan.value?.delete('dropdownProjectProgress');
            controller.clear();

            final bool _modeOnline =
                (await modeOnlineBox).get('mode_online') == true;
            try {
              if (_modeOnline == true) {
                await ref
                    .read(dropdownRiverpodListProjectProgressReport.notifier)
                    .dropdownListProjectProgressReport(type: _type);
              }
              await _loadJenisProjectFromLocalStorage();
              focusNode.unfocus();
              await Future<void>.delayed(const Duration(milliseconds: 1));
              focusNode.requestFocus();
            } catch (_) {
              await _loadJenisProjectFromLocalStorage();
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
            hintText: 'Pilih Project Pelaporan',
            labelText: 'Pilih Project Pelaporan',
            labelStyle: const TextStyle(color: kPrimaryColor),
            contentPadding:
                EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            enabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.grey),
              borderRadius: BorderRadius.circular(5.0.r),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: kPrimaryColor),
              borderRadius: BorderRadius.circular(5.0.r),
            ),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return "Harap pilih project pelaporan";
            }
            return null;
          },
        );
      },
    );
  }
}

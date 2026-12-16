// ignore_for_file: unrelated_project_equality_checks, use_build_context_synchronously, prefer_final_fields, no_leading_underscores_for_local_identifiers, unused_field, avoid_init_to_null, unnecessary_null_comparison, await_only_futures, override_on_non_overriding_member
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sales_progress_report/model/hive/dropdown/dropdown_list_project_progress_report/dropdown_list_project_progress_report.dart';
import 'package:sales_progress_report/riverpod/core_control/riverpod/storage/token_local_storage.dart';
import 'package:sales_progress_report/riverpod/dropdown_riverpod/dropdown_riverpod_list_project/dropdown_riverpod_list_project_state.dart';
import 'package:sales_progress_report/riverpod/dropdown_riverpod/dropdown_riverpod_list_project/interface_dropdown_riverpod_list_project.dart';
import 'package:sales_progress_report/service/dropdown/dropdown_list_project_progress_report/injection_dropdown_progress_report.dart';
import 'package:sales_progress_report/service/dropdown/dropdown_list_project_progress_report/interface_dropdown_list_project_progress_report.dart';
import 'package:sales_progress_report/shared/theme_hive.dart';

final dropdownRiverpodListProjectProgressReport = StateNotifierProvider<
    DropdownRiverpodListProject, DropdownRiverpodListProjectState>((ref) {
  final serviceDropdownProgressReport =
      ref.read(injectionDropdownProjectProjectProgressReport);
  final _tokenLocalStorage = ref.read(globalLocalStorage);
  return DropdownRiverpodListProject(
      serviceDropdownProgressReport, _tokenLocalStorage);
});

class DropdownRiverpodListProject
    extends StateNotifier<DropdownRiverpodListProjectState>
    implements InterfaceDropdownRiverpodListProject {
  final InterfaceDropdownListProjectProgressReport
      _serviceDropdownListProjectProgressReport;
  final TokenLocalStorage _tokenLocalStorage;
  late dynamic _dataDropdown = null;

  DropdownRiverpodListProject(
      this._serviceDropdownListProjectProgressReport, this._tokenLocalStorage)
      : super(DropdownRiverpodListProjectState(
            message: '', statusCode: '0', data: []));

  @override
  Future<void> dropdownListProjectProgressReport({required String type}) async {
    try {
      final String _selectedType = type.trim();
      print(
          "testing data dropdrown project riverpod start type=$_selectedType");
      final Map<String, String?> _global = await _tokenLocalStorage.get();
      _dataDropdown = await _serviceDropdownListProjectProgressReport
          .dropdownListProjectProgressReport(
              token: _global['token']!, type: _selectedType);
      final box = await dropdownListProjectProgressReportBox;
      final List _databaseList = (_dataDropdown['data'] as List?) ?? [];
      print(
          "testing data dropdrown project riverpod response code=${_dataDropdown['code']} type=$_selectedType count=${_databaseList.length}");

      if (_dataDropdown['code'] == 200) {
        final Map<String, dynamic> _databaseById = {};
        for (final _progressReport in _databaseList) {
          _databaseById[_progressReport.id.toString()] = _progressReport;
        }

        final Map<String, dynamic> _localKeyById = {};
        final List _localKeysToDelete = [];
        bool _hasDuplicateLocal = false;
        final List _localListByType = box.values
            .where((data) => data.type.toString().trim() == _selectedType)
            .toList();
        bool _sameWithDatabase =
            _localListByType.length == _databaseList.length;

        for (final _entry in box.toMap().entries) {
          final _localData = _entry.value;
          if (_localData.type.toString().trim() != _selectedType) {
            continue;
          }

          final String _localId = _localData.id.toString();
          final _databaseData = _databaseById[_localId];

          if (_localKeyById.containsKey(_localId)) {
            _hasDuplicateLocal = true;
            _localKeysToDelete.add(_entry.key);
          } else {
            _localKeyById[_localId] = _entry.key;
          }

          if (_databaseData == null ||
              _databaseData.label.toString() != _localData.label) {
            _sameWithDatabase = false;
          }
        }

        if (_sameWithDatabase == true && _hasDuplicateLocal == false) {
          state = state.copyWith(
            statusCode: _dataDropdown['code'].toString(),
            message: _dataDropdown['message'].toString(),
            data: box.values.toList(),
          );
          return;
        }

        for (final _entry in box.toMap().entries) {
          final _localData = _entry.value;
          final String _localId = _localData.id.toString();
          if (_localData.type.toString().trim() != _selectedType) {
            continue;
          }

          if (!_databaseById.containsKey(_localId)) {
            await box.delete(_entry.key);
          } else if (_localKeysToDelete.contains(_entry.key)) {
            await box.delete(_entry.key);
          }
        }

        for (final _progressReport in _databaseList) {
          final String _id = _progressReport.id.toString();
          final _hiveData = DropdownListProjectProgressReportHive(
            id: _id,
            type: _selectedType,
            label: _progressReport.label.toString(),
          );
          final _localKey = _localKeyById[_id];

          if (_localKey == null) {
            await box.add(_hiveData);
          } else {
            final _localData = box.get(_localKey);
            if (_localData == null || _localData.label != _hiveData.label) {
              await box.put(_localKey, _hiveData);
            }
          }
        }

        print(
            "testing data dropdrown project riverpod hive_count=${box.values.length} type=$_selectedType");
        state = state.copyWith(
          statusCode: _dataDropdown['code'].toString(),
          message: _dataDropdown['message'].toString(),
          data: box.values.toList(),
        );
        print(
            "testing data dropdrown project riverpod state_count=${state.data.length}");
      } else {
        state = state.copyWith(
          statusCode: _dataDropdown['code'].toString(),
          message: _dataDropdown['message'].toString(),
          data: [],
        );
      }
    } catch (e) {
      print("testing data dropdrown project riverpod catch=$e");
      state = state.copyWith(statusCode: '999', message: '$e', data: []);
    }
  }
}

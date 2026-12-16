// ignore_for_file: unrelated_type_equality_checks, use_build_context_synchronously, prefer_final_fields, no_leading_underscores_for_local_identifiers, unused_field, avoid_init_to_null, unnecessary_null_comparison, await_only_futures, override_on_non_overriding_member
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sales_progress_report/model/hive/dropdown/dropdown_list_type_progress_report/dropdown_list_type_progress_report.dart';
import 'package:sales_progress_report/riverpod/core_control/riverpod/storage/token_local_storage.dart';
import 'package:sales_progress_report/riverpod/dropdown_riverpod/dropdown_riverpod_list_type/dropdown_riverpod_list_type_state.dart';
import 'package:sales_progress_report/riverpod/dropdown_riverpod/dropdown_riverpod_list_type/interface_dropdown_riverpod_list_type.dart';
import 'package:sales_progress_report/service/dropdown/dropdown_list_type_progress_report/injection_dropdown_progress_report.dart';
import 'package:sales_progress_report/service/dropdown/dropdown_list_type_progress_report/interface_dropdown_list_type_progress_report.dart';
import 'package:sales_progress_report/shared/theme_hive.dart';

final dropdownRiverpodListTypeProgressReport = StateNotifierProvider<
    DropdownRiverpodListType, DropdownRiverpodListTypeState>((ref) {
  final serviceDropdownProgressReport =
      ref.read(injectionDropdownListTypeProgressReport);
  final _tokenLocalStorage = ref.read(globalLocalStorage);
  return DropdownRiverpodListType(
      serviceDropdownProgressReport, _tokenLocalStorage);
});

class DropdownRiverpodListType
    extends StateNotifier<DropdownRiverpodListTypeState>
    implements InterfaceDropdownRiverpodListType {
  final InterfaceDropdownListTypeProgressReport
      _serviceDropdownListTypeProgressReport;
  final TokenLocalStorage _tokenLocalStorage;
  late dynamic _dataDropdown = null;

  DropdownRiverpodListType(
      this._serviceDropdownListTypeProgressReport, this._tokenLocalStorage)
      : super(DropdownRiverpodListTypeState(
            message: '', statusCode: '0', data: []));

  @override
  Future<void> dropdownListTypeProgressReport() async {
    try {
      final Map<String, String?> _global = await _tokenLocalStorage.get();
      _dataDropdown = await _serviceDropdownListTypeProgressReport
          .dropdownListTypeProgressReport(token: _global['token']!);
      final box = await dropdownListTypeProgressReportBox;
      final List _databaseList = (_dataDropdown['data'] as List?) ?? [];
      if (_dataDropdown['code'] == 200) {
        final Map<String, dynamic> _databaseById = {};
        for (final _progressReport in _databaseList) {
          _databaseById[_progressReport.id.toString()] = _progressReport;
        }

        final Map<String, dynamic> _localKeyById = {};
        final List _localKeysToDelete = [];
        bool _hasDuplicateLocal = false;
        bool _sameWithDatabase = box.values.length == _databaseList.length;
        for (final _entry in box.toMap().entries) {
          final _localData = _entry.value;
          final String _localId = _localData.id.toString();
          final _databaseData = _databaseById[_localId];

          if (_localKeyById.containsKey(_localId)) {
            _hasDuplicateLocal = true;
            _localKeysToDelete.add(_entry.key);
          } else {
            _localKeyById[_localId] = _entry.key;
          }

          if (_databaseData == null ||
              _databaseData.type.toString() != _localData.type ||
              _databaseData.projectInputType.toString() !=
                  _localData.projectInputType) {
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
          if (!_databaseById.containsKey(_localId)) {
            await box.delete(_entry.key);
          } else if (_localKeysToDelete.contains(_entry.key)) {
            await box.delete(_entry.key);
          }
        }

        for (final _progressReport in _databaseList) {
          final String _id = _progressReport.id.toString();
          final _hiveData = DropdownListTypeProgressReportHive(
            id: _id,
            type: _progressReport.type.toString(),
            projectInputType: _progressReport.projectInputType.toString(),
          );
          final _localKey = _localKeyById[_id];

          if (_localKey == null) {
            await box.add(_hiveData);
          } else {
            final _localData = box.get(_localKey);
            if (_localData == null ||
                _localData.type != _hiveData.type ||
                _localData.projectInputType != _hiveData.projectInputType) {
              await box.put(_localKey, _hiveData);
            }
          }
        }

        state = state.copyWith(
          statusCode: _dataDropdown['code'].toString(),
          message: _dataDropdown['message'].toString(),
          data: box.values.toList(),
        );
      } else {
        state = state.copyWith(
          statusCode: _dataDropdown['code'].toString(),
          message: _dataDropdown['message'].toString(),
          data: [],
        );
      }
    } catch (e) {
      state = state.copyWith(statusCode: '999', message: '$e', data: []);
    }
  }
}

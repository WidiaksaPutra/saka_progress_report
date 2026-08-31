// ignore_for_file: unused_local_variable, no_leading_underscores_for_local_identifiers, prefer_interpolation_to_compose_strings

import 'dart:convert';

import 'package:sales_progress_report/model/service/dropdown/model_list_project_dropdown_progress_report.dart';
import 'package:sales_progress_report/service/dropdown/dropdown_list_project_progress_report/interface_dropdown_list_project_progress_report.dart';
import 'package:sales_progress_report/service/konstanta.dart';

class DropdownListProjectProgressReport implements InterfaceDropdownListProjectProgressReport{
  
  @override
  late Map<String, dynamic> dataDropdown = {};
  
  @override
  String urlDropdownListProjectProgressReport = "/progress-reports/projects?";
  
  @override
  Future dropdownListProjectProgressReport({required String token, required String type}) async{
    try {
      print("testing data dropdrown project progress report");
      print("testing data dropdrown project progress report 1 token=$token type=$type");
      Map<String, String> parameterApi = {
        'type' : type,
      };
      String? parameterString = Uri(queryParameters: parameterApi).query;
      final requestUrl = "${BASICAPI.baseURL}$urlDropdownListProjectProgressReport" + parameterString;
      print("testing data dropdrown project progress report request_url=$requestUrl");
      final responsBody = await BASICAPI.client.get(Uri.parse("${BASICAPI.baseURL}$urlDropdownListProjectProgressReport" + parameterString),
        headers: <String, String> {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json; charset=UTF-8',
          "Accept": "application/json",
          "Connection": "keep-alive",
        },
      ).timeout(const Duration(minutes: 3));
      print("testing data dropdrown project progress report response_status=${responsBody.statusCode}");
      print("testing data dropdrown project progress report response_length=${responsBody.body.length}");
      print("testing data dropdrown project progress report 2");
      final _jsonData = responsBody.body;
      print("testing data dropdrown project progress report json_preview=${_jsonData.length > 180 ? _jsonData.substring(0, 180) : _jsonData}");
      final _listProjectProgressReport = modelListProjectDropdownProgressReportFromJson(_jsonData);

      print("testing data dropdrown project progress report parse_done");
      print("testing data dropdrown project progress report 3");
      final _meta = _listProjectProgressReport.meta;
      final _data = _listProjectProgressReport.data;
      print("testing data dropdrown project progress report meta_code=${_meta?.code} meta_message=${_meta?.message}");
      print("testing data dropdrown project progress report data_count=${_data?.length ?? 0}");
      if (_data != null && _data.isNotEmpty) {
        print("testing data dropdrown project progress report first_item_id=${_data.first.id} first_item_label=${_data.first.label}");
      } else {
        print("testing data dropdrown project progress report data_empty_for_type=$type");
      }

      final metaCode = _meta?.code;
      final metaMessage = _meta?.message;
      print("testing data dropdrown project progress report : $metaCode $_data");
      if(metaCode == 200){
        final parse = await json.decode(_jsonData);
        ModelListProjectDropdownProgressReport _progressReport = ModelListProjectDropdownProgressReport.fromJson(parse);
        return dataDropdown = {
          'code': metaCode,
          'message': metaMessage,
          'data': _data
        };
      }else{
        return dataDropdown = {
          'code': metaCode,
          'message': metaMessage,
          'data': []
        };
      }
    } catch (e) {
      print("testing data dropdrown project progress report catch=$e");
      return dataDropdown = {
        'code': '999',
        'message': '$e',
        'data': []
      };
    }
  }
}

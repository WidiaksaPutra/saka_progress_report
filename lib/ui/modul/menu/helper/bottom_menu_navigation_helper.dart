import 'package:flutter/material.dart';
import 'package:sales_progress_report/ui/core_ui/componen/basic/bottom_navigation_item.dart';

class BottomMenuNavigationHelper {
  static const int homeIndex = 0;
  static const int formReportIndex = 1;
  static const int orderIndex = 2;
  static const int moreIndex = 3;
  static const int stockIndex = 4;
  static const int settingIndex = 5;
  static const int locationIndex = 6;
  static const int localDataIndex = 7;
  static const int connectionParameterIndex = 8;

  static List<BottomNavigationItem> get items => [
        BottomNavigationItem("Home", Icons.dashboard),
        BottomNavigationItem("Form Laporan", Icons.work_rounded),
        BottomNavigationItem("Order", Icons.shopping_bag),
        BottomNavigationItem("More", Icons.more_horiz),
        BottomNavigationItem("Stok", Icons.warehouse_rounded),
        BottomNavigationItem("Setting", Icons.more_vert),
        BottomNavigationItem("Location", Icons.location_on_sharp),
        BottomNavigationItem("Data Local", Icons.offline_share_rounded),
        BottomNavigationItem(
          "Connection Parameter",
          Icons.signal_cellular_alt_rounded,
        ),
      ];

  static bool isWebViewTab(int selectedIndex) {
    return selectedIndex == homeIndex || selectedIndex == moreIndex;
  }

  static String endpointFor(Map<String, String?> data, int selectedIndex) {
    if (selectedIndex == moreIndex) {
      return data['end_point2'].toString();
    }
    return data['end_point1'].toString();
  }

  static String titleFor(List<dynamic> items, int selectedIndex) {
    if (selectedIndex < 0 || selectedIndex >= items.length) {
      return "";
    }
    return items[selectedIndex].label;
  }

  static String webViewKey(int selectedIndex, String url) {
    return "$selectedIndex-$url";
  }
}

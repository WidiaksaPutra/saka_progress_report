// ignore_for_file: use_super_parameters, library_private_projects_in_public_api, deprecated_member_use, no_leading_underscores_for_local_identifiers, use_build_context_synchronously, must_be_immutable, unnecessary_null_comparison, prefer_const_constructors, prefer_const_literals_to_create_immutables, non_constant_identifier_names, await_only_futures, unused_element, unrelated_project_equality_checks, unnecessary_string_interpolations, avoid_print, unused_label, dead_code, sized_box_for_whitespace
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_exit_app/flutter_exit_app.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lottie/lottie.dart';
import 'package:sales_progress_report/riverpod/authentication_riverpod/logout_riverpod/form_logout_riverpod.dart';
import 'package:sales_progress_report/riverpod/core_control/riverpod/storage/token_local_storage.dart';
import 'package:sales_progress_report/riverpod/core_control/util/dialog_basic.dart';
import 'package:sales_progress_report/riverpod/form_laporan/util/on_tap_report_provider.dart';
import 'package:sales_progress_report/service/webview/informasi_aplikasi/injection_informasi_aplikasi.dart';
import 'package:sales_progress_report/service/webview/informasi_aplikasi/interface_gambar_user.dart';
import 'package:sales_progress_report/shared/theme_font.dart';
import 'package:sales_progress_report/shared/theme_hive.dart';
import 'package:sales_progress_report/shared/theme_konstanta.dart';
import 'package:sales_progress_report/ui/core_ui/componen/basic/componen_container_card_basic_white.dart';
import 'package:sales_progress_report/ui/core_ui/componen/basic/componen_content_dialog.dart';
import 'package:sales_progress_report/ui/core_ui/componen/customize/dialog/componen_content_dialog_image_&_title_text_&_2_button_text.dart';
import 'package:sales_progress_report/ui/core_ui/componen/customize/dialog/componen_content_dialog_image_&_title_text_&_button_text.dart';
import 'package:sales_progress_report/ui/core_ui/utils/web_page/web_page_link.dart';
import 'package:sales_progress_report/ui/modul/form_visit/body_form_visit.dart';
import 'package:sales_progress_report/ui/modul/form_visit/form_refresh_dialog.dart';
import 'package:sales_progress_report/ui/modul/menu/helper/bottom_menu_navigation_helper.dart';
import 'package:workmanager/workmanager.dart';
import '../../../../shared/theme_color.dart';

final _timeProvider = StreamProvider<DateTime>((ref) {
  return Stream.periodic(const Duration(seconds: 1), (_) => DateTime.now());
});

final listDataStokSna = StateProvider.autoDispose<List>((ref) => []);
final selectedIndex = StateProvider.autoDispose<int>((ref) => 0);
final _navigationSetting = StateProvider.autoDispose<bool>((ref) => false);
final hightFinalCard = StateProvider.autoDispose<double>((ref) => 0.0);
final listTargetKunjunganMenu = StateProvider.autoDispose<List>((ref) => []);
final statusRefreshHome = StateProvider.autoDispose<bool>((ref) => false);

final _screens = StateProvider.autoDispose<List<Widget>>((ref) => [
      SizedBox(),
      BodyFormReport(),
      SizedBox(),
      SizedBox(),
      SizedBox(),
      SizedBox(),
      SizedBox(),
      SizedBox(),
      SizedBox(),
    ]);

final bottomItems = StateProvider.autoDispose<List<dynamic>>(
  (ref) => BottomMenuNavigationHelper.items,
);

class MenuPageConnect extends HookConsumerWidget {
  late int select;
  late dynamic refreshKey;
  MenuPageConnect({
    super.key,
    required this.select,
    required this.refreshKey,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    InterfaceInformasiAplikasi _dataInterfaceInformasiAplikasi =
        ref.read(injectionInformasiAplikasi);

    final _isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;
    final double _hightPage = MediaQuery.of(context).size.height;

    final _globalLocalStorage = ref.read(globalLocalStorage);

    useEffect(() {
      Future.microtask(() {
        if (ref.read(selectedIndex) != select) {
          ref.read(selectedIndex.notifier).state = select;
        }
      });
      return null;
    }, [select]);

    final _urlInformasiAplikasi = useState<String>("");
    final _htmlInformasiAplikasi = useState<bool>(false);
    final _errorInformasiAplikasi = useState<String>("-");

    final _localGlobal = useState<Map<String, String?>?>(null);
    final _requestIndex = useRef<int>(0);
    final _selectedIndex = ref.watch(selectedIndex.select((state) => state));
    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        _localGlobal.value = await _globalLocalStorage.get();
      });
      return () {};
    }, []);

    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final _activeRequest = ++_requestIndex.value;
        final _global = _localGlobal.value;

        if (!BottomMenuNavigationHelper.isWebViewTab(_selectedIndex)) {
          _urlInformasiAplikasi.value = "";
          _htmlInformasiAplikasi.value = false;
          _errorInformasiAplikasi.value = "-";
          return;
        }

        if (_global == null) {
          return;
        }

        final _linkWebView =
            BottomMenuNavigationHelper.endpointFor(_global, _selectedIndex);
        _urlInformasiAplikasi.value = "";
        _htmlInformasiAplikasi.value = false;
        _errorInformasiAplikasi.value = "-";

        print("testing link web $_linkWebView ${_global['token'].toString()}");
        final _dataInformasiAplikasi =
            await _dataInterfaceInformasiAplikasi.informasiAplikasi(
          token: _global['token'].toString(),
          webView: _linkWebView,
        );

        if (_requestIndex.value != _activeRequest) {
          return;
        }

        _urlInformasiAplikasi.value = _dataInformasiAplikasi['url'].toString();
        _htmlInformasiAplikasi.value = _dataInformasiAplikasi['html'];
        _errorInformasiAplikasi.value =
            _dataInformasiAplikasi['error'].toString();
        print(
            "testing link web 3 ${_urlInformasiAplikasi.value} ${_htmlInformasiAplikasi.value}");
      });
      return () {};
    }, [_selectedIndex, _localGlobal.value]);

    Widget _body1Dashboard() {
      return Container(
        height: _hightPage - 200.h,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) {
            final _offsetAnimation = Tween<Offset>(
              begin: const Offset(0, 0.025),
              end: Offset.zero,
            ).animate(animation);

            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: _offsetAnimation,
                child: child,
              ),
            );
          },
          child: (_urlInformasiAplikasi.value == "")
              ? _WebViewMenuLoading(
                  key: ValueKey("loading-${ref.watch(selectedIndex)}"),
                )
              : WebPageLink(
                  key: ValueKey(
                    BottomMenuNavigationHelper.webViewKey(
                      ref.watch(selectedIndex),
                      _urlInformasiAplikasi.value,
                    ),
                  ),
                  url: _urlInformasiAplikasi.value,
                  html: _htmlInformasiAplikasi.value,
                  error: _errorInformasiAplikasi.value,
                ),
        ),
      );
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: kWhiteColor,
      resizeToAvoidBottomInset: true,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: _isKeyboardOpen
          ? const SizedBox.shrink()
          : Padding(
              padding: EdgeInsets.only(left: 10.w, right: 10.w, bottom: 10.h),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: IntrinsicHeight(
                  child: ComponenContainerCardBasicWhite(
                    padding:
                        EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
                    borderRadius: BorderRadius.circular(10.r),
                    content: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: () => ref.read(selectedIndex.notifier).state =
                              BottomMenuNavigationHelper.homeIndex,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            padding: EdgeInsets.symmetric(
                                horizontal: 5.w, vertical: 5.h),
                            curve: Curves.easeIn,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10.r),
                              color: (ref.watch(selectedIndex) ==
                                      BottomMenuNavigationHelper.homeIndex)
                                  ? kRedColor2
                                  : kWhiteColor,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  ref
                                      .watch(bottomItems)[
                                          BottomMenuNavigationHelper.homeIndex]
                                      .icon,
                                  color: (ref.watch(selectedIndex) ==
                                          BottomMenuNavigationHelper.homeIndex)
                                      ? kPrimaryColor
                                      : kGreyColor,
                                  size: (ref.watch(selectedIndex) ==
                                          BottomMenuNavigationHelper.homeIndex)
                                      ? 26.w
                                      : 23.h,
                                ),
                                Text(
                                  ref
                                      .watch(bottomItems)[
                                          BottomMenuNavigationHelper.homeIndex]
                                      .label,
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w400,
                                    color: (ref.watch(selectedIndex) ==
                                            BottomMenuNavigationHelper
                                                .homeIndex)
                                        ? kPrimaryColor
                                        : kGreyColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () async {
                            final _box = await accessTokenBox;
                            String _expToken =
                                await _box.get("exp_token").toString();
                            int _unixTime = int.parse(_expToken);
                            DateTime _utcTime =
                                DateTime.fromMillisecondsSinceEpoch(
                                    _unixTime * 1000,
                                    isUtc: true);
                            DateTime _localTime = _utcTime.toLocal();
                            DateTime _timeNow = DateTime.now();

                            if (_timeNow.isBefore(_localTime)) {
                              ref.read(onTapReportProvider).onTapReport();
                            } else {
                              DialogBasic().voidDialogBasic(
                                padding: EdgeInsets.only(
                                    left: 30.w, right: 30.w, bottom: 30.h),
                                borderRadius: BorderRadius.circular(10.r),
                                color: kWhiteColor,
                                context: context,
                                CloseIconStatus: false,
                                barrierDismissible: false,
                                autoClose: false,
                                contentDialog:
                                    ComponenContentDialog_ImageAndTitleTextAndButtonText(
                                  image:
                                      'assets/animations/peringatan_lottie.json',
                                  text: Text(
                                      "Untuk menjaga keamanan akun Anda, sesi telah berakhir. Silakan login kembali untuk mendapatkan akses baru...",
                                      style: TextStyle(
                                          fontWeight: regular,
                                          fontSize: defaultFont14,
                                          color: kGreyColor)),
                                  textButton: 'Ok',
                                  onTap: () async {
                                    await Workmanager().cancelAll();
                                    Navigator.of(context)
                                        .popUntil((route) => route.isFirst);
                                    FlutterExitApp.exitApp();
                                  },
                                ),
                              );
                            }
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            padding: EdgeInsets.symmetric(
                                horizontal: 5.w, vertical: 5.h),
                            curve: Curves.easeIn,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10.r),
                              color: (ref.watch(selectedIndex) ==
                                      BottomMenuNavigationHelper
                                          .formReportIndex)
                                  ? kRedColor2
                                  : kWhiteColor,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  ref
                                      .watch(bottomItems)[
                                          BottomMenuNavigationHelper
                                              .formReportIndex]
                                      .icon,
                                  color: (ref.watch(selectedIndex) ==
                                          BottomMenuNavigationHelper
                                              .formReportIndex)
                                      ? kPrimaryColor
                                      : kGreyColor,
                                  size: (ref.watch(selectedIndex) ==
                                          BottomMenuNavigationHelper
                                              .formReportIndex)
                                      ? 26.w
                                      : 23.h,
                                ),
                                Text(
                                  ref
                                      .watch(bottomItems)[
                                          BottomMenuNavigationHelper
                                              .formReportIndex]
                                      .label,
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w400,
                                    color: (ref.watch(selectedIndex) ==
                                            BottomMenuNavigationHelper
                                                .formReportIndex)
                                        ? kPrimaryColor
                                        : kGreyColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            // Future.microtask(() async{
                            //   await ref.watch(listStokSnaRiverpod.notifier).listStokSna(
                            //     start: "0",
                            //     limit: "10",
                            //     scrollLoading: false,
                            //   );
                            // });
                            ref.read(selectedIndex.notifier).state =
                                BottomMenuNavigationHelper.moreIndex;
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            padding: EdgeInsets.symmetric(
                                horizontal: 5.w, vertical: 5.h),
                            curve: Curves.easeIn,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10.r),
                              color: (ref.watch(selectedIndex) ==
                                      BottomMenuNavigationHelper.moreIndex)
                                  ? kRedColor2
                                  : kWhiteColor,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  ref
                                      .watch(bottomItems)[
                                          BottomMenuNavigationHelper.moreIndex]
                                      .icon,
                                  color: (ref.watch(selectedIndex) ==
                                          BottomMenuNavigationHelper.moreIndex)
                                      ? kPrimaryColor
                                      : kGreyColor,
                                  size: (ref.watch(selectedIndex) ==
                                          BottomMenuNavigationHelper.moreIndex)
                                      ? 26.w
                                      : 23.h,
                                ),
                                Text(
                                  ref
                                      .watch(bottomItems)[
                                          BottomMenuNavigationHelper.moreIndex]
                                      .label,
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w400,
                                    color: (ref.watch(selectedIndex) ==
                                            BottomMenuNavigationHelper
                                                .moreIndex)
                                        ? kPrimaryColor
                                        : kGreyColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
      body: SafeArea(
        maintainBottomViewPadding: true,
        child: Stack(
          children: [
            Column(
              children: [
                Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
                  child: Row(children: [
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Image.asset(
                            "assets/images/$base_logo.png",
                            height: 30.h,
                            width: 30.w,
                          ),
                          SizedBox(width: 5.w),
                          Expanded(
                            child: Text(
                              BottomMenuNavigationHelper.titleFor(
                                ref.watch(bottomItems),
                                ref.watch(selectedIndex),
                              ),
                              style: TextStyle(
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.w900,
                                  color: kGreyColor),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (ref.watch(selectedIndex) ==
                            BottomMenuNavigationHelper.formReportIndex) ...[
                          GestureDetector(
                            onTap: () {
                              DialogBasic().voidDialogBasic(
                                padding: EdgeInsets.only(
                                    left: 10.w, right: 10.w, bottom: 20.h),
                                borderRadius: BorderRadius.circular(10.r),
                                color: kWhiteColor,
                                context: context,
                                CloseIconStatus: false,
                                barrierDismissible: false,
                                autoClose: false,
                                contentDialog: ComponenContentDialog(
                                  widget: FormRefreshDialog(),
                                ),
                              );
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              padding: EdgeInsets.symmetric(
                                  horizontal: 8.w, vertical: 8.h),
                              curve: Curves.easeIn,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10.r),
                                color: kGreyColor3,
                              ),
                              child: Icon(
                                Icons.restart_alt,
                                color: kGreyColor,
                                size: 25.h,
                              ),
                            ),
                          ),
                          SizedBox(width: 10.w),
                        ],
                        GestureDetector(
                          onTap: () async {
                            DialogBasic().voidDialogBasic(
                              padding: EdgeInsets.only(
                                  left: 30.w, right: 30.w, bottom: 30.h),
                              borderRadius: BorderRadius.circular(10.r),
                              color: kWhiteColor,
                              context: context,
                              CloseIconStatus: false,
                              barrierDismissible: false,
                              autoClose: false,
                              contentDialog:
                                  ComponenContentDialog_ImageAndTitleTextAnd2ButtonText(
                                image:
                                    'assets/animations/peringatan_lottie.json',
                                text: Text("apakah anda yakin ingin logout..?",
                                    style: TextStyle(
                                        fontWeight: regular,
                                        fontSize: defaultFont14,
                                        color: kGreyColor)),
                                textButton1: 'Ya',
                                textButton2: 'Tidak',
                                buttonColor1: kGreenColor,
                                buttonColor2: kPrimaryColor,
                                onTap1: () async {
                                  await ref
                                      .watch(formLogoutRiverpod.notifier)
                                      .logoutData(
                                          context: context, logoutStatus: true);
                                },
                                onTap2: () async {
                                  Navigator.of(context).pop();
                                },
                              ),
                            );
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize
                                .min, // Agar Row hanya sebesar kebutuhan
                            children: [
                              Icon(
                                Icons.logout,
                                color: kPrimaryColor,
                                size: 25.h,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ]),
                ),
                Container(
                  color: kPrimaryColor,
                  margin: EdgeInsets.symmetric(horizontal: 10.w),
                  height: 1.h,
                ),
                Expanded(
                  child: WillPopScope(
                    onWillPop: () async {
                      return false;
                    },
                    child: SingleChildScrollView(
                        child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (BottomMenuNavigationHelper.isWebViewTab(
                            ref.watch(selectedIndex))) ...[_body1Dashboard()],
                        ref.watch(_screens)[ref.watch(selectedIndex)],
                      ],
                    )),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WebViewMenuLoading extends StatelessWidget {
  const _WebViewMenuLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      color: kWhiteColor,
      child: Card(
        elevation: 0,
        color: kWhiteColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.r),
          side: BorderSide(color: kGreyColor3),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 18.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Lottie.asset(
                "assets/animations/loading_big.json",
                height: 84.h,
                width: 160.w,
                fit: BoxFit.contain,
              ),
              SizedBox(height: 6.h),
              Text(
                "Menyiapkan halaman...",
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  color: kGreyColor,
                ),
              ),
              SizedBox(height: 14.h),
              ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: LinearProgressIndicator(
                  minHeight: 4.h,
                  color: kPrimaryColor,
                  backgroundColor: kRedColor2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

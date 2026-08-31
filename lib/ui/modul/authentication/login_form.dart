// ignore_for_file: no_leading_underscores_for_local_identifiers, prefer_is_empty, use_build_context_synchronously, unnecessary_string_interpolations, use_super_parameters, unnecessary_null_comparison

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:lottie/lottie.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sales_progress_report/riverpod/core_control/riverpod/connection_basic/connection_basic.dart';
import 'package:sales_progress_report/riverpod/core_control/riverpod/connection_basic/connection_basic_state.dart';
import 'package:sales_progress_report/routes/route_name.dart';
import 'package:sales_progress_report/shared/theme_font.dart';
import 'package:sales_progress_report/shared/theme_hive.dart';
import 'package:sales_progress_report/ui/core_ui/componen/basic/error_form.dart';
import 'package:sales_progress_report/ui/core_ui/componen/customize/card_button.dart';
import 'package:sales_progress_report/ui/core_ui/componen/customize/componen_form_suffix_prefix_icon.dart';
import '../../../riverpod/authentication_riverpod/login_riverpod/form_login_riverpod.dart';
import '../../../shared/theme_color.dart';
import '../../../shared/theme_konstanta.dart';

final isFilterStatusConnection = StateProvider.autoDispose<bool>((ref) => true);

final _usernameErrorRiverpod = StateProvider.autoDispose<bool>((ref) => false);
final _passwordErrorRiverpod = StateProvider.autoDispose<bool>((ref) => false);
final _passwordVisibleRiverpod = StateProvider.autoDispose<bool>((ref) => true);

final usernameProvider = StateProvider<String>((ref) => '');
final passwordProvider = StateProvider<String>((ref) => '');

final usernameControllerProvider = Provider.autoDispose<TextEditingController>((ref) {
  final controller = TextEditingController(text: ref.read(usernameProvider));
  controller.addListener(() {
    ref.read(usernameProvider.notifier).state = controller.text;
  });

  return controller;
});

final passwordControllerProvider = Provider.autoDispose<TextEditingController>((ref) {
  final controller = TextEditingController(text: ref.read(passwordProvider));
  controller.addListener(() {
    ref.read(passwordProvider.notifier).state = controller.text;
  });

  return controller;
});

final _formKey = GlobalKey<FormState>();

String _buildFriendlyLoginErrorMessage(String rawMessage) {
  final message = rawMessage.toLowerCase();

  if (message.contains('failed host lookup') ||
      message.contains('no address associated with hostname') ||
      message.contains('socketexception') ||
      message.contains('clientexception') ||
      message.contains('name or service not known') ||
      message.contains('temporary failure in name resolution')) {
    return 'Tidak dapat terhubung ke server. Periksa koneksi internet atau alamat server.';
  }

  if (message.contains('timed out') || message.contains('timeout')) {
    return 'Koneksi server lambat atau timeout. Coba lagi beberapa saat.';
  }

  if (message.contains('handshakeexception') || message.contains('certificate')) {
    return 'Koneksi aman ke server bermasalah. Silakan coba lagi nanti.';
  }

  if (message.contains('formatexception') || message.contains('invalid response')) {
    return 'Respon server tidak valid. Silakan coba lagi.';
  }

  return 'Terjadi kendala saat login. Silakan coba lagi.';
}

Future<void> _clearLoginLocalStorage() async {
  try {
    await (await accessTokenBox).clear();
  } catch (e) {
    print("testing login ui clear accessTokenBox failed $e");
  }

  try {
    await (await modeOnlineBox).delete('mode_online');
  } catch (e) {
    print("testing login ui clear modeOnlineBox failed $e");
  }

  try {
    await (await usernameBox).clear();
  } catch (e) {
    print("testing login ui clear usernameBox failed $e");
  }

  try {
    await (await passwordBox).clear();
  } catch (e) {
    print("testing login ui clear passwordBox failed $e");
  }
}

String _buildInternetLoadingFailureMessage() {
  return 'Koneksi internet terputus atau tidak stabil selama proses login. '
      'Data login lokal telah dibersihkan untuk menjaga konsistensi sesi. '
      'Silakan periksa koneksi lalu coba lagi.';
}

String _buildInternetFinalFailureMessage() {
  return 'Login berhasil diproses, tetapi koneksi internet tidak stabil sehingga sesi tidak dapat dilanjutkan. '
      'Data login lokal telah dibersihkan. Silakan periksa jaringan lalu coba kembali.';
}

class LoginForm extends HookWidget {
  final WidgetRef ref;
  const LoginForm({Key? key, required this.ref}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final usernameController = ref.watch(usernameControllerProvider);
    final passwordController = ref.watch(passwordControllerProvider);
    final _loadingLogin = useState<bool>(false);
    
    final _connectionDevice = useState<bool>(false);
    final _latencyDevice = useState<int>(1000);
    final _loadingDevice = useState<bool>(true);
    final _username = useState<Box<String>?>(null);
    final _password = useState<Box<String>?>(null);
    final _internetAvailable = useState<bool>(false);
    
    useEffect((){
      () async{
        _username.value = (await usernameBox);
        _password.value = (await passwordBox);
      }();
      return null;
    },[]);
    
    useEffect(() {
      final _sub = ref.listenManual<ConnectionBasicState>(
        connectionBasicRiverpod,
        (prev, next) {
          _loadingDevice.value = next.loading;
          if(_loadingDevice.value == false){
            _connectionDevice.value = next.connection;
            _latencyDevice.value = next.latency;
            _internetAvailable.value = next.connection;
          }
        },
      );
      return () => _sub.close();
    }, []);

    Future(() async{
      if(usernameController.text == "" && _username.value?.get('username') != null){
        usernameController.text = _username.value!.get('username')!;
      }
      if(passwordController.text == "" && (await passwordBox).get('password') != null){
        passwordController.text = (await passwordBox).get('password')!;
      }
    });

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget> [
          Text("Username"),           
          SizedBox(height: 10.h),
          Consumer(builder: (context, ref, child) {
            return ComponenFormSuffixPrefixIcon(
              controller: usernameController,
              keyboardType: TextInputType.text,
              hintText: "Username", 
              icon: Icons.person,
              onChanged: (value) {
                if (value.isEmpty) {
                  ref.read(_usernameErrorRiverpod.notifier).state = true;
                }else{
                  ref.read(_usernameErrorRiverpod.notifier).state = false;
                }
                return null;
              }, 
              validator: (value) {
                if (value!.isEmpty) {
                  ref.read(_usernameErrorRiverpod.notifier).state = true;
                }
                return null;
              },
              maxLines: 1,
              colorIcon: kPrimaryColor,
            );
          },),
          Consumer(
            builder: (BuildContext context, WidgetRef ref,_) {
              final _usernameError = ref.watch(_usernameErrorRiverpod);
              return Visibility(
                visible: _usernameError,
                child: Column(
                  children: <Widget>[
                    SizedBox(height: 5.h),
                    FormErrors(errors: kUsernameNullError, fontSize: 12.sp, color: kRedColor),
                  ],
                )
              );
            },
          ),
          SizedBox(height: 20.h),
          Text("Password"),           
          SizedBox(height: 10.h),
          Consumer(
            builder: (BuildContext context, WidgetRef ref, _) {
              final _passwordVisible = ref.watch(_passwordVisibleRiverpod);
              return ComponenFormSuffixPrefixIcon(
                controller: passwordController, 
                keyboardType: TextInputType.text,
                hintText: "Password", 
                icon: Icons.lock,
                obscureText: _passwordVisible,
                onChanged: (value) {
                  if (value.isEmpty) {
                    ref.read(_passwordErrorRiverpod.notifier).state = true;
                  }else{
                    ref.read(_passwordErrorRiverpod.notifier).state = false;
                  }
                  return null; 
                },
                validator: (value) {
                  if (value!.isEmpty) {
                    ref.read(_passwordErrorRiverpod.notifier).state = true;
                  }
                  return null;
                },
                suffixIcon: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10.0.w),
                  child: IconButton(
                    onPressed: (){
                      ref.read(_passwordVisibleRiverpod.notifier).state =! _passwordVisible;
                    },
                    icon: Icon(
                      (_passwordVisible) ? Icons.visibility_off : Icons.visibility,
                      size: 20.w,
                      color: (_passwordVisible) ? kGreyBaseColor : kPrimaryColor,
                    ),
                  ),
                ),
                maxLines: 1,
                colorIcon: kPrimaryColor,
              );
            },
          ),
          Consumer(
            builder: (BuildContext context, WidgetRef ref,_) {
              final _passwordError = ref.watch(_passwordErrorRiverpod);
              return Visibility(
                visible: _passwordError,
                child: Column(
                  children: <Widget>[
                    SizedBox(height: 5.h),
                    FormErrors(errors: kPassNullError, fontSize: 12.sp, color: kRedColor),
                    SizedBox(height: 8.h),
                  ],
                )
              );
            }, 
          ),
          SizedBox(height: 20.h),
          Consumer(
            builder: (BuildContext context, WidgetRef ref,_){
              final _formLogin = ref.watch(formLoginRiverpod.notifier);
              return CardButton(
                sizeFont: 20,
                isLoading: false,
                onClicked: () async{
                  print("testing login ui 1 clicked");
                  if (_loadingLogin.value == true) {
                    print("testing login ui 2 blocked because already loading");
                    print("testing login reason=proses login sedang berjalan");
                    return;
                  }

                  if (_formKey.currentState!.validate()) {
                    print("testing login ui 3 form validated");
                    _loadingLogin.value = true;
                    FocusScope.of(context).unfocus();

                    final loadingNotifier = ValueNotifier<bool>(true);
                    final successNotifier = ValueNotifier<bool>(false);
                    final messageNotifier =
                        ValueNotifier<String>('Sedang memproses login...');
                    final timeoutSecondsNotifier = ValueNotifier<int>(60);
                    Timer? loadingTimeoutTimer;
                    bool loginFlowAbortedByInternet = false;
                    int _statusDialog = 2;
                    String _messageDialog = 'login gagal';

                    Future<void> abortLoginDueToInternet() async {
                      if (loginFlowAbortedByInternet) {
                        return;
                      }
                      loginFlowAbortedByInternet = true;
                      print("testing login ui internet lost during loading");
                      await _clearLoginLocalStorage();
                      loadingTimeoutTimer?.cancel();
                      loadingNotifier.value = false;
                      successNotifier.value = false;
                      messageNotifier.value = _buildInternetLoadingFailureMessage();
                      _loadingLogin.value = false;
                    }

                    loadingTimeoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
                      if (timeoutSecondsNotifier.value <= 0) {
                        timer.cancel();
                        return;
                      }

                      if (_internetAvailable.value == false) {
                        timer.cancel();
                        unawaited(abortLoginDueToInternet());
                        return;
                      }

                      if (loadingNotifier.value == false) {
                        timer.cancel();
                        return;
                      }

                      timeoutSecondsNotifier.value = timeoutSecondsNotifier.value - 1;
                    });

                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (dialogContext) {
                        return PopScope(
                          canPop: false,
                          child: AlertDialog(
                            backgroundColor: kWhiteColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            content: ValueListenableBuilder<bool>(
                              valueListenable: loadingNotifier,
                              builder: (_, isLoading, __) {
                                return ValueListenableBuilder<bool>(
                                  valueListenable: successNotifier,
                                  builder: (_, isSuccess, __) {
                                    return ValueListenableBuilder<String>(
                                      valueListenable: messageNotifier,
                                      builder: (_, dialogMessage, __) {
                                        return Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            if (isLoading) ...[
                                              SizedBox(
                                                height: 120.h,
                                                width: 152.w,
                                                child: Lottie.asset(
                                                  'assets/animations/loading_horizontal.json',
                                                  fit: BoxFit.contain,
                                                ),
                                              ),
                                            ] else ...[
                                              Icon(
                                                isSuccess
                                                    ? Icons.check_circle_rounded
                                                    : Icons.error_rounded,
                                                color: isSuccess
                                                    ? kGreenColor
                                                    : kRedColor,
                                                size: 52.w,
                                              ),
                                            ],
                                            SizedBox(height: 16.h),
                                            Text(
                                              isLoading
                                                  ? 'Login'
                                                  : (isSuccess ? 'Berhasil' : 'Gagal'),
                                              style: TextStyle(
                                                fontWeight: FontWeight.w700,
                                                fontSize: 18.sp,
                                                color: kGreyColor,
                                              ),
                                            ),
                                            SizedBox(height: 10.h),
                                            Text(
                                              dialogMessage,
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontWeight: regular,
                                                fontSize: defaultFont14,
                                                color: kGreyColor,
                                              ),
                                            ),
                                            if (isLoading) ...[
                                              SizedBox(height: 10.h),
                                              ValueListenableBuilder<int>(
                                                valueListenable: timeoutSecondsNotifier,
                                                builder: (_, elapsedSeconds, __) {
                                                  final hasTimedOut = elapsedSeconds <= 0;
                                                  return Column(
                                                    children: [
                                                      Text(
                                                        hasTimedOut
                                                            ? 'Waktu tunggu 60 detik sudah habis.'
                                                            : 'Mohon tunggu... $elapsedSeconds detik',
                                                        textAlign: TextAlign.center,
                                                        style: TextStyle(
                                                          fontWeight: regular,
                                                          fontSize: defaultFont14,
                                                          color: kGreyColor,
                                                        ),
                                                      ),
                                                      if (hasTimedOut) ...[
                                                        SizedBox(height: 18.h),
                                                        SizedBox(
                                                          width: double.infinity,
                                                          child: TextButton(
                                                            style: TextButton.styleFrom(
                                                              backgroundColor: kPrimaryColor,
                                                              padding: EdgeInsets.symmetric(
                                                                vertical: 12.h,
                                                              ),
                                                              shape: RoundedRectangleBorder(
                                                                borderRadius:
                                                                    BorderRadius.circular(8.r),
                                                              ),
                                                            ),
                                                            onPressed: () {
                                                              loadingTimeoutTimer?.cancel();
                                                              loadingNotifier.value = false;
                                                              successNotifier.value = false;
                                                              messageNotifier.value =
                                                                  'Dialog loading ditutup.';
                                                              _loadingLogin.value = false;
                                                              Navigator.of(dialogContext).pop();
                                                            },
                                                            child: Text(
                                                              'Close',
                                                              style: TextStyle(
                                                                color: kWhiteColor,
                                                                fontWeight: FontWeight.w700,
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ],
                                                  );
                                                },
                                              ),
                                            ] else ...[
                                              SizedBox(height: 18.h),
                                              SizedBox(
                                                width: double.infinity,
                                                child: TextButton(
                                                  style: TextButton.styleFrom(
                                                    backgroundColor: isSuccess
                                                        ? kGreenColor
                                                        : kPrimaryColor,
                                                    padding: EdgeInsets.symmetric(
                                                      vertical: 12.h,
                                                    ),
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(8.r),
                                                    ),
                                                  ),
                                                  onPressed: () {
                                                    Navigator.of(dialogContext).pop();
                                                    if (isSuccess) {
                                                      context.go(
                                                        RouteName.menuPageConnect,
                                                        extra: {
                                                          'select': 0,
                                                          'refresh': DateTime.now()
                                                              .millisecondsSinceEpoch,
                                                        },
                                                      );
                                                    }
                                                  },
                                                  child: Text(
                                                    'Ok',
                                                    style: TextStyle(
                                                      color: kWhiteColor,
                                                      fontWeight: FontWeight.w700,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        );
                                      },
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        );
                      },
                    );

                    if (_connectionDevice.value == false) {
                      print("testing login ui 4 connection device false");
                      print("testing login reason=koneksi device tidak tersedia atau tidak stabil");
                      _loadingLogin.value = false;
                      loadingTimeoutTimer.cancel();
                      loadingNotifier.value = false;
                      successNotifier.value = false;
                      messageNotifier.value = "Koneksi anda tidak stabil...";
                      return;
                    }

                    try {
                      print("testing login ui 5 call loginData");
                      if (_internetAvailable.value == false) {
                        await abortLoginDueToInternet();
                        _statusDialog = 2;
                        _messageDialog = _buildInternetLoadingFailureMessage();
                        return;
                      }
                      final loginResult = await _formLogin.loginData(
                        username: usernameController.text,
                        password: passwordController.text,
                        connection: _connectionDevice.value,
                      );
                      if (_internetAvailable.value == false) {
                        await _clearLoginLocalStorage();
                        loadingTimeoutTimer.cancel();
                        loadingNotifier.value = false;
                        successNotifier.value = false;
                        messageNotifier.value = _buildInternetFinalFailureMessage();
                        _loadingLogin.value = false;
                        _statusDialog = 2;
                        _messageDialog = _buildInternetFinalFailureMessage();
                        return;
                      }
                      print("testing login ui 6 loginData returned statusDialog=${loginResult.statusDialog} message=${loginResult.message} statusCode=${loginResult.statusCode}");
                      _statusDialog = loginResult.statusDialog;
                      _messageDialog = loginResult.message;
                    } catch (e) {
                      print("testing login ui 7 catch error $e");
                      print("testing login reason=terjadi exception di login_form $e");
                      if (_internetAvailable.value == false) {
                        await abortLoginDueToInternet();
                        _statusDialog = 2;
                        _messageDialog = _buildInternetLoadingFailureMessage();
                      } else {
                        _statusDialog = 2;
                        _messageDialog = _buildFriendlyLoginErrorMessage(e.toString());
                      }
                    } finally {
                      print("testing login ui 8 loading false");
                      _loadingLogin.value = false;
                      loadingTimeoutTimer.cancel();
                    }

                    if(_statusDialog == 1){
                      print("testing login ui 9 success dialog");
                      loadingNotifier.value = false;
                      successNotifier.value = true;
                      messageNotifier.value = snackBarLoginBerhasil;
                    }else{
                      print("testing login ui 10 failed dialog message=$_messageDialog");
                      print("testing login reason=$_messageDialog");
                      loadingNotifier.value = false;
                      successNotifier.value = false;
                      messageNotifier.value = _messageDialog;
                    }
                  }else{
                    print("testing login ui 11 form invalid");
                    print("testing login reason=form login tidak valid atau field kosong");
                    await showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (dialogContext) {
                        return PopScope(
                          canPop: false,
                          child: AlertDialog(
                            backgroundColor: kWhiteColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.error_rounded,
                                  color: kRedColor,
                                  size: 52.w,
                                ),
                                SizedBox(height: 16.h),
                                Text(
                                  'Gagal',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 18.sp,
                                    color: kGreyColor,
                                  ),
                                ),
                                SizedBox(height: 10.h),
                                Text(
                                  "Isi username dan password dengan benar.",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontWeight: regular,
                                    fontSize: defaultFont14,
                                    color: kGreyColor,
                                  ),
                                ),
                                SizedBox(height: 18.h),
                                SizedBox(
                                  width: double.infinity,
                                  child: TextButton(
                                    style: TextButton.styleFrom(
                                      backgroundColor: kPrimaryColor,
                                      padding: EdgeInsets.symmetric(
                                        vertical: 12.h,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(8.r),
                                      ),
                                    ),
                                    onPressed: () {
                                      Navigator.of(dialogContext).pop();
                                    },
                                    child: Text(
                                      'Ok',
                                      style: TextStyle(
                                        color: kWhiteColor,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                    _loadingLogin.value = false;
                  }
                }, 
                textButton: 'Login',
              );
            }
          ),
          SizedBox(height:10.h),
          Center(child: Text("$versiAplikasi", textAlign: TextAlign.center, style: TextStyle(color: kGreyBaseColor, fontWeight: FontWeight.w600, fontSize: 10.sp))),
        ],
      ),
    );
  }
}

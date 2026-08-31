// ignore_for_file: must_be_immutable, use_super_parameters, unnecessary_string_interpolations

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';
import 'package:sales_progress_report/shared/theme_color.dart';
import 'package:sales_progress_report/shared/theme_font.dart';
import 'package:sales_progress_report/shared/theme_type_def.dart';
import 'package:sales_progress_report/ui/core_ui/componen/basic/componen_basic_button.dart';

class ComponenDialogForm extends StatefulWidget {
  final int statusBack;
  final String checkText, reportText, textYes, textNo;
  final String? successButtonText;
  final bool showYesButton;
  final Color primaryColorYes, primaryColorNo;
  final voidFunctionNotNull onTapConfirm, onTapCancel;
  
  const ComponenDialogForm({Key? key,
    required this.statusBack,
    required this.checkText,
    required this.onTapConfirm,
    required this.onTapCancel,
    required this.reportText,
    required this.textYes,
    required this.textNo,
    required this.primaryColorYes,
    required this.primaryColorNo,
    this.showYesButton = true,
    this.successButtonText,
  }) : super(key: key);

  @override
  State<ComponenDialogForm> createState() => _ComponenDialogFormState();
}

class _ComponenDialogFormState extends State<ComponenDialogForm> {
  static const Duration _timeoutDuration = Duration(seconds: 60);
  Timer? _timeoutTimer;
  int _remainingSeconds = _timeoutDuration.inSeconds;

  bool get _isLoadingState => widget.statusBack == 3;
  bool get _isTimeoutReached => _remainingSeconds <= 0;

  @override
  void initState() {
    super.initState();
    if (_isLoadingState) {
      _startTimeoutTimer();
    }
  }

  @override
  void didUpdateWidget(covariant ComponenDialogForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.statusBack != widget.statusBack) {
      _timeoutTimer?.cancel();
      _remainingSeconds = _timeoutDuration.inSeconds;
      if (_isLoadingState) {
        _startTimeoutTimer();
      }
    }
  }

  @override
  void dispose() {
    _timeoutTimer?.cancel();
    super.dispose();
  }

  void _startTimeoutTimer() {
    _timeoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (! _isLoadingState) {
        timer.cancel();
        return;
      }

      if (_remainingSeconds <= 0) {
        timer.cancel();
        return;
      }

      setState(() {
        _remainingSeconds -= 1;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final showCloseButton = _isLoadingState && _isTimeoutReached;

    return Column(
      children: [
        Lottie.asset(
          (widget.statusBack == 2)
              ? 'assets/animations/check_lottie.json'
              : (widget.statusBack == 3)
                  ? 'assets/animations/loading_horizontal.json'
                  : 'assets/animations/loading_horizontal.json',
          height: 150.h,
          width: 152.w,
          alignment: Alignment.center,
        ),
        if (widget.statusBack == 2) ...[
          Text(
            widget.checkText,
            style: TextStyle(
              fontWeight: regular,
              fontSize: defaultFont14,
              color: kGreyColor,
            ),
            textAlign: TextAlign.center,
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 10.h),
            child: ComponenBasicButton(
              paddingVertical: 0,
              borderRadius: 5.r,
              content: Text(
                widget.successButtonText ?? widget.textYes,
                style: TextStyle(
                  color: kWhiteColor,
                  fontWeight: FontWeight.w400,
                  fontSize: defaultFont16.sp,
                ),
              ),
              onPressed: widget.onTapConfirm,
              primaryColor: kPrimaryColor,
              secondaryColor: kGreyColor,
            ),
          ),
        ] else if (widget.statusBack == 3) ...[
          Text(
            _isTimeoutReached
                ? "Waktu tunggu 60 detik sudah habis."
                : "Mohon tunggu... $_remainingSeconds detik",
            style: TextStyle(
              fontWeight: regular,
              fontSize: defaultFont14,
              color: kGreyColor,
            ),
            textAlign: TextAlign.center,
          ),
          if (showCloseButton) ...[
            Padding(
              padding: EdgeInsets.only(top: 10.h),
              child: ComponenBasicButton(
                paddingVertical: 0,
                borderRadius: 5.r,
                content: Text(
                  'Close',
                  style: TextStyle(
                    color: kWhiteColor,
                    fontWeight: FontWeight.w400,
                    fontSize: defaultFont16.sp,
                  ),
                ),
                onPressed: widget.onTapCancel,
                primaryColor: kPrimaryColor,
                secondaryColor: kGreyColor,
              ),
            ),
          ],
        ] else ...[
          Text(
            widget.reportText,
            style: TextStyle(
              fontWeight: regular,
              fontSize: defaultFont14,
              color: kGreyColor,
            ),
            textAlign: TextAlign.center,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              if (widget.showYesButton) ...[
                Flexible(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 10.h),
                    child: ComponenBasicButton(
                      paddingVertical: 0,
                      borderRadius: 5.r,
                      content: Text(
                        widget.textYes,
                        style: TextStyle(
                          color: kWhiteColor,
                          fontWeight: FontWeight.w400,
                          fontSize: defaultFont16.sp,
                        ),
                      ),
                      onPressed: widget.onTapConfirm,
                      primaryColor: widget.primaryColorYes,
                      secondaryColor: kGreyColor,
                    ),
                  ),
                ),
              ],
              Flexible(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 10.h),
                  child: ComponenBasicButton(
                    paddingVertical: 0,
                    borderRadius: 5.r,
                    content: Text(
                      widget.textNo,
                      style: TextStyle(
                        color: kWhiteColor,
                        fontWeight: FontWeight.w400,
                        fontSize: defaultFont16.sp,
                      ),
                    ),
                    onPressed: widget.onTapCancel,
                    primaryColor: widget.primaryColorNo,
                    secondaryColor: kGreyColor,
                  ),
                ),
              ),
            ],
          )
        ],
      ],
    );
  }
}

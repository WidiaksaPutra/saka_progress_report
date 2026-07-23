// ignore_for_file: must_be_immutable, use_super_parameters, no_leading_underscores_for_local_identifiers, unused_element

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sales_progress_report/shared/theme_color.dart';
import 'package:sales_progress_report/shared/theme_font.dart';
import 'package:sales_progress_report/shared/theme_type_def.dart';

final fileImage = StateProvider.autoDispose<File?>((ref) => null);
final filesImage = StateProvider.autoDispose<List<File>?>((ref) => null);

class ComponenDialogGambarOption extends HookConsumerWidget {
  final voidFunctionNotNull onTapCamera, onTapGalery;
  final int statusImage, jumlahGambar;
  final List listGambar;
  const ComponenDialogGambarOption({
    Key? key,
    required this.onTapCamera,
    required this.onTapGalery,
    required this.statusImage,
    required this.listGambar,
    required this.jumlahGambar,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final _isPicking = useState<bool>(false);

    void _handlePick(voidFunctionNotNull action) {
      if (_isPicking.value) return;
      _isPicking.value = true;
      action();
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: Column(
        key: const ValueKey("image-source-option"),
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 56.w,
            width: 56.w,
            decoration: BoxDecoration(
              color: kRedColor2,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.add_photo_alternate_rounded,
              color: kPrimaryColor,
              size: 30.w,
            ),
          ),
          SizedBox(height: 14.h),
          Text(
            "Pilih sumber gambar",
            style: TextStyle(
              fontWeight: bold,
              fontSize: defaultFont16.sp,
              color: kBlackColor,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 6.h),
          Text(
            "Silakan tentukan sumber gambar yang akan digunakan.",
            style: TextStyle(
              fontWeight: regular,
              fontSize: defaultFont14,
              color: kGreyColor,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 18.h),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed:
                      _isPicking.value ? null : () => _handlePick(onTapCamera),
                  icon: const Icon(Icons.camera_enhance_rounded),
                  label: const Text("Kamera"),
                  style: FilledButton.styleFrom(
                    backgroundColor: kGreenColor2,
                    foregroundColor: kWhiteColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    padding: EdgeInsets.symmetric(vertical: 11.h),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: FilledButton.icon(
                  onPressed:
                      _isPicking.value ? null : () => _handlePick(onTapGalery),
                  icon: const Icon(Icons.image_rounded),
                  label: const Text("Galeri"),
                  style: FilledButton.styleFrom(
                    backgroundColor: kBlueColor,
                    foregroundColor: kWhiteColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    padding: EdgeInsets.symmetric(vertical: 11.h),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed:
                  _isPicking.value ? null : () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close_rounded),
              label: const Text("Batal"),
              style: OutlinedButton.styleFrom(
                foregroundColor: kGreyColor,
                side: BorderSide(color: kGreyColor3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
                padding: EdgeInsets.symmetric(vertical: 11.h),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

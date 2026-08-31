// ignore_for_file: prefer_const_constructors, no_leading_underscores_for_local_identifiers, unused_local_variable

import 'dart:ui' as ui;
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sales_progress_report/riverpod/core_control/util/hashing.dart';
import 'package:sales_progress_report/shared/theme_date.dart';

Future<File?> addDateToImage({required ui.Image image, required DateTime? date, required String asalFoto}) async {
  final recorder = ui.PictureRecorder();
  final paintCanvas = Canvas(recorder);
  String formatWatermarkDate(DateTime value) =>
      formatDateAll.format(value).replaceAll(RegExp(r'\s*\([^)]*\)'), '');
  
  String _hashDateTime = Hashing().shortHashing(
    data: formatDateAll.format(DateTime.now()),
  );

  paintCanvas.drawImage(image, Offset.zero, Paint());
  late String _tKode; 
  if(asalFoto == "Camera"){
    _tKode = "C";
  }else if(asalFoto == "Gallery"){
    _tKode = "G";
  }

  final panelRect = RRect.fromRectAndRadius(
    Rect.fromLTWH(16.w, 16.h, 320.w, 88.h),
    Radius.circular(12.r),
  );
  final stripeRect = RRect.fromRectAndRadius(
    Rect.fromLTWH(16.w, 16.h, 8.w, 88.h),
    Radius.circular(12.r),
  );

  paintCanvas.drawRRect(
    panelRect,
    Paint()..color = Colors.black.withOpacity(0.68),
  );
  paintCanvas.drawRRect(
    stripeRect,
    Paint()..color = const Color(0xFFDC2626),
  );

  TextPainter buildPainter(String text, TextStyle style) {
    return TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: ui.TextDirection.ltr,
    )..layout(maxWidth: 280.w);
  }

  final labelStyle = TextStyle(
    color: const Color(0xFFFFD6D6),
    fontSize: 12.sp,
    fontWeight: FontWeight.w700,
  );
  final valueStyle = TextStyle(
    color: Colors.white,
    fontSize: 12.sp,
    fontWeight: FontWeight.w500,
  );
  final codeStyle = TextStyle(
    color: Colors.white.withOpacity(0.9),
    fontSize: 11.sp,
    fontWeight: FontWeight.w600,
  );

  final tanggalGambarLabel = buildPainter('Tanggal Gambar', labelStyle);
  final tanggalGambarValue = buildPainter(
    (date != null)
        ? formatWatermarkDate(date)
        : 'Tanggal Gambar Tidak Tersedia',
    valueStyle,
  );
  final tanggalSaatIniLabel = buildPainter('Tanggal Saat Ini', labelStyle);
  final tanggalSaatIniValue = buildPainter(
    formatWatermarkDate(DateTime.now()),
    valueStyle,
  );
  final kodeFotoPainter = buildPainter('$_tKode-$_hashDateTime', codeStyle);

  tanggalGambarLabel.paint(paintCanvas, Offset(36.w, 22.h));
  tanggalGambarValue.paint(paintCanvas, Offset(36.w, 38.h));
  tanggalSaatIniLabel.paint(paintCanvas, Offset(36.w, 58.h));
  tanggalSaatIniValue.paint(paintCanvas, Offset(36.w, 74.h));
  kodeFotoPainter.paint(paintCanvas, Offset(230.w, 96.h));

  final picture = recorder.endRecording();
  final newImage = await picture.toImage(image.width, image.height);
  final byteData = await newImage.toByteData(format: ui.ImageByteFormat.png);
  final pngBytes = byteData!.buffer.asUint8List();

  final tempDir = await getTemporaryDirectory();
  final output = File('${tempDir.path}/$_hashDateTime.png');
  await output.writeAsBytes(pngBytes);

  return output;
}

import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:sales_progress_report/riverpod/core_control/util/hashing.dart';
import 'package:sales_progress_report/shared/theme_date.dart';

class AddDateParam {
  final Uint8List bytes;
  final String tanggalGambarText;
  final String tanggalSekarangText;
  final String kodeFoto;
  final String hashDateTime;

  AddDateParam({
    required this.bytes,
    required this.tanggalGambarText,
    required this.tanggalSekarangText,
    required this.kodeFoto,
    required this.hashDateTime,
  });
}

Future<File?> addDateToImageIsolate({
  required Uint8List bytes,
  required DateTime? date,
  required String asalFoto,
  required String index,
}) async {
  final now = DateTime.now();
  String formatWatermarkDate(DateTime value) =>
      formatDateAll.format(value).replaceAll(RegExp(r'\s*\([^)]*\)'), '');

  final hashDateTime = "${Hashing().shortHashing(
    data: formatDateAll.format(now),
  )}_$index";

  final kodeFoto = asalFoto == 'Camera' ? 'C' : 'G';

  final tanggalGambarText = date != null
      ? formatWatermarkDate(date)
      : 'Tanggal Gambar Tidak Tersedia';

  final param = AddDateParam(
    bytes: bytes,
    tanggalGambarText: tanggalGambarText,
    tanggalSekarangText: formatWatermarkDate(now),
    kodeFoto: kodeFoto,
    hashDateTime: hashDateTime,
  );

  final Uint8List? resultBytes = await Isolate.run(() {
    final image = img.decodeImage(param.bytes);
    if (image == null) return null;

    img.fillRect(
      image,
      x1: 16,
      y1: 16,
      x2: 500,
      y2: 138,
      color: img.ColorRgba8(12, 16, 24, 175),
    );

    img.fillRect(
      image,
      x1: 16,
      y1: 16,
      x2: 28,
      y2: 138,
      color: img.ColorRgba8(220, 38, 38, 235),
    );

    img.drawString(
      image,
      'Tanggal Gambar',
      font: img.arial14,
      x: 42,
      y: 24,
      color: img.ColorRgb8(255, 214, 214),
    );

    img.drawString(
      image,
      param.tanggalGambarText,
      font: img.arial14,
      x: 42,
      y: 42,
      color: img.ColorRgb8(255, 255, 255),
    );

    img.drawString(
      image,
      'Tanggal Saat Ini',
      font: img.arial14,
      x: 42,
      y: 72,
      color: img.ColorRgb8(255, 214, 214),
    );

    img.drawString(
      image,
      param.tanggalSekarangText,
      font: img.arial14,
      x: 42,
      y: 90,
      color: img.ColorRgb8(255, 255, 255),
    );

    img.drawString(
      image,
      '${param.kodeFoto}-${param.hashDateTime}',
      font: img.arial14,
      x: 42,
      y: 116,
      color: img.ColorRgb8(255, 255, 255),
    );

    return Uint8List.fromList(
      img.encodePng(image),
    );
  });

  if (resultBytes == null) return null;

  final tempDir = await getTemporaryDirectory();

  final output = File(
    '${tempDir.path}/$hashDateTime.png',
  );

  await output.writeAsBytes(resultBytes);

  return output;
}

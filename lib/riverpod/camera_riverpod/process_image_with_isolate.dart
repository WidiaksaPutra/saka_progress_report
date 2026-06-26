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

  final hashDateTime = "${Hashing().shortHashing(
    data: formatDateAll.format(now),
  )}_$index";

  final kodeFoto = asalFoto == 'Camera' ? 'C' : 'G';

  final tanggalGambarText = date != null && formatDateAll.format(date) != formatDateAll.format(now)
  ? formatDateAll.format(date)
  : 'Tanggal Gambar Tidak Tersedia';

  final param = AddDateParam(
    bytes: bytes,
    tanggalGambarText: tanggalGambarText,
    tanggalSekarangText: formatDateAll.format(now),
    kodeFoto: kodeFoto,
    hashDateTime: hashDateTime,
  );

  final Uint8List? resultBytes = await Isolate.run(() {
    final image = img.decodeImage(param.bytes);
    if (image == null) return null;

    final text = 'Tgl Gambar: ${param.tanggalGambarText}\n'
    'Tgl Saat Ini: ${param.tanggalSekarangText}\n'
    '${param.kodeFoto}-${param.hashDateTime}';

    img.fillRect(
      image,
      x1: 15,
      y1: 15,
      x2: 420,
      y2: 95,
      color: img.ColorRgba8(0, 0, 0, 130),
    );

    img.drawString(
      image,
      text,
      font: img.arial14,
      x: 20,
      y: 20,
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
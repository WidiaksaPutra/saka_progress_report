// ignore_for_file: unrelated_type_equality_checks, avoid_init_to_null, unused_field, prefer_final_fields, no_leading_underscores_for_local_identifiers, await_only_futures, unused_local_variable, avoid_print, strict_top_level_inference

import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sales_progress_report/riverpod/camera_riverpod/compress.dart';
import 'package:sales_progress_report/riverpod/camera_riverpod/process_image_with_isolate.dart';
import 'package:sales_progress_report/riverpod/core_control/util/image/get_image_date_from_file.dart';
import 'interface_single_camera_riverpod.dart';

final singleCameraRiverpod =
    StateNotifierProvider.autoDispose<SingleCameraRiverpod, bool>(
        (ref) => SingleCameraRiverpod(ref));

class SingleCameraRiverpod extends StateNotifier<bool>
    implements InterfaceSingleCameraRiverpod {
  final ImagePicker _imagePicker = ImagePicker();
  File? _imageFile;
  bool _isPickingCamera = false;
  bool _isPickingGallery = false;

  SingleCameraRiverpod(ref) : super(false);

  @override
  Future<File?> pickImageCamera() async {
    if (_isPickingCamera) return null;
    _isPickingCamera = true;

    try {
      final _deviceInfo = DeviceInfoPlugin();
      final _versionAndroid = (await _deviceInfo.androidInfo).version.sdkInt;

      final cam = await Permission.camera.request();
      if (!cam.isGranted) return null;

      if (Platform.isAndroid && _versionAndroid <= 32) {
        final st = await Permission.storage.request();
        if (!st.isGranted) return null;
      } else if (Platform.isAndroid && _versionAndroid >= 33) {
        final st = await Permission.photos.request();
        if (!st.isGranted) return null;
      }

      final image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1280,
        imageQuality: 60,
      );

      if (image == null) return null;

      final exifDate = await getImageDateFromFile(image.path);
      final finalDate = exifDate;
      final bytes = await image.readAsBytes();

      File? file = await addDateToImageIsolate(
        bytes: bytes,
        date: finalDate,
        asalFoto: 'Camera',
        index: '-',
      );

      if (file == null) return null;
      file = await compressToTarget(file);

      return file;
    } catch (e) {
      debugPrint("Image pick error: $e");
      return null;
    } finally {
      _isPickingCamera = false;
    }
  }

  Future<List<File>> processImagesInChunks(List<XFile> images) async {
    List<File> processedFiles = [];

    // Batasi pemrosesan maksimal 2 gambar sekaligus (sesuaikan dengan kemampuan HP)
    int chunkSize = 2;

    for (int i = 0; i < images.length; i += chunkSize) {
      int end = (i + chunkSize < images.length) ? i + chunkSize : images.length;
      var chunk = images.sublist(i, end);

      var results = await Future.wait(chunk.map((image) async {
        final bytes = await image.readAsBytes();
        final exifDate = await getImageDateFromFile(image.path);
        final finalDate = exifDate ?? DateTime.now();

        File? file = await addDateToImageIsolate(
          bytes: bytes,
          date: finalDate,
          asalFoto: 'Gallery',
          index: i.toString(),
        );

        return file != null ? await compressToTarget(file) : null;
      }));

      processedFiles.addAll(results.whereType<File>());
    }

    return processedFiles;
  }

  Future<List<XFile>?> pickGalleryImages() async {
    if (_isPickingGallery) return null;
    _isPickingGallery = true;

    try {
      final _deviceInfo = DeviceInfoPlugin();
      final _versionAndroid = (await _deviceInfo.androidInfo).version.sdkInt;

      if (Platform.isAndroid && _versionAndroid <= 32) {
        final st = await Permission.storage.request();
        if (!st.isGranted) return null;
      } else if (Platform.isAndroid && _versionAndroid >= 33) {
        final st = await Permission.photos.request();
        if (!st.isGranted) return null;
      }

      final images = await _imagePicker.pickMultiImage(
        maxWidth: 1024,
        maxHeight: 1280,
        imageQuality: 60,
      );

      if (images.isEmpty) return null;

      return images;
    } catch (e) {
      debugPrint("Image pick error: $e");
      return null;
    } finally {
      _isPickingGallery = false;
    }
  }

  Future<List<File>?> pickImageGallery() async {
    final images = await pickGalleryImages();
    if (images == null || images.isEmpty) return null;

    return await processImagesInChunks(images);
  }
}

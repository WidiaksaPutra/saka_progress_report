import 'package:geolocator/geolocator.dart';

class CurrentReportLocation {
  Future<Position> getBestPosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception("GPS tidak aktif, silahkan aktifkan lokasi perangkat...");
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.unableToDetermine) {
      permission = await Geolocator.requestPermission();
    }

    if (permission != LocationPermission.whileInUse &&
        permission != LocationPermission.always &&
        permission != LocationPermission.deniedForever) {
      throw Exception("izin lokasi ditolak, silahkan izinkan akses lokasi...");
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        "izin lokasi ditolak permanen, silahkan aktifkan dari pengaturan aplikasi...",
      );
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        timeLimit: Duration(seconds: 30),
      ),
    );
  }
}

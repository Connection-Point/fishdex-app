import 'package:geolocator/geolocator.dart';

import 'journal_models.dart';

/// Why the phone's location couldn't be read.
enum LocationProblem { denied, off, failed }

class LocationException implements Exception {
  const LocationException(this.problem);
  final LocationProblem problem;
}

abstract class LocationSource {
  /// One fresh fix. Throws [LocationException].
  Future<GeoPin> current();
}

class DeviceLocationSource implements LocationSource {
  @override
  Future<GeoPin> current() async {
    if (!await Geolocator.isLocationServiceEnabled()) throw const LocationException(LocationProblem.off);

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      throw const LocationException(LocationProblem.denied);
    }

    try {
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 20)),
      );
      return GeoPin(p.latitude, p.longitude, p.accuracy);
    } catch (_) {
      throw const LocationException(LocationProblem.failed);
    }
  }
}

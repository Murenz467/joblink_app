import 'package:geolocator/geolocator.dart';
import '../core/config/app_config.dart';
import '../models/user.dart';

class LocationService {
  Future<Position?> getCurrentPosition() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) return null;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
      ),
    );
  }

  /// Prefer saved profile coordinates, then GPS, then Kigali default.
  Future<({double lat, double lon, String district})> resolveLocation({
    UserModel? user,
  }) async {
    if (user?.latitude != null && user?.longitude != null) {
      return (
        lat: user!.latitude!,
        lon: user.longitude!,
        district: user.district?.trim().isNotEmpty == true
            ? user.district!
            : AppConfig.defaultDistrict,
      );
    }
    return getLocationOrDefault();
  }

  Future<({double lat, double lon, String district})> getLocationOrDefault() async {
    try {
      final pos = await getCurrentPosition().timeout(
        const Duration(seconds: 4),
        onTimeout: () => null,
      );
      if (pos != null) {
        return (
          lat: pos.latitude,
          lon: pos.longitude,
          district: AppConfig.defaultDistrict,
        );
      }
    } catch (_) {}
    return (
      lat: AppConfig.defaultLat,
      lon: AppConfig.defaultLon,
      district: AppConfig.defaultDistrict,
    );
  }
}

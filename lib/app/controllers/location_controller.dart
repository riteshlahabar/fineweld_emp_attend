
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../models/location_model.dart';

class LocationController {
  /// Start: Code from LocationRepository
  Future<Position?> getCurrentPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return null;
    }
    if (permission == LocationPermission.deniedForever) return null;

    return await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
  }

  Future<String> getAddressFromCoordinates(double latitude, double longitude) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isEmpty) return 'Address not found';

      final p = placemarks[0];
      final parts = [
        if (p.subThoroughfare?.isNotEmpty ?? false) p.subThoroughfare!,
        if (p.thoroughfare?.isNotEmpty ?? false) p.thoroughfare!,
        if (p.subLocality?.isNotEmpty ?? false) p.subLocality!,
        if (p.locality?.isNotEmpty ?? false) p.locality!,
        if (p.subAdministrativeArea?.isNotEmpty ?? false) p.subAdministrativeArea!,
        if (p.administrativeArea?.isNotEmpty ?? false) p.administrativeArea!,
        if (p.postalCode?.isNotEmpty ?? false) p.postalCode!,
        if (p.country?.isNotEmpty ?? false) p.country!,
      ];

      if (parts.isEmpty) {
        // In case all parts are empty, fallback to showing coordinates
        return '$latitude, $longitude';
      }

      return parts.join(', ');
    } catch (_) {
      // On error return coordinates as fallback
      return '$latitude, $longitude';
    }
  }
  /// End: Code from LocationRepository

  Future<LocationData?> fetchCurrentLocation() async {
    final position = await getCurrentPosition();
    if (position == null) return null;

    final address = await getAddressFromCoordinates(position.latitude, position.longitude);

    return LocationData(
      latitude: position.latitude,
      longitude: position.longitude,
      address: address,
    );
  }
}

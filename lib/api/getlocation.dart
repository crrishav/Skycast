import 'package:geolocator/geolocator.dart';

Future<Position> getlocation() async {
  bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

  if (!serviceEnabled) {
    throw Exception("Location permission not enabled");
  }

  LocationPermission permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      throw Exception("LOCATION PERMISSIONS ARE DENIED");
    }
  }

  if (permission == LocationPermission.deniedForever) {
    throw Exception("LOCATION PERMISSION DENIED FOREVER");
  }

  return await Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 0,
    ),
  );
}

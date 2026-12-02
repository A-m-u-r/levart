import 'package:geolocator/geolocator.dart';

class GeoController {
  bool isAccessPermission(LocationPermission permission) =>
      permission == LocationPermission.always ||
      permission == LocationPermission.whileInUse;

  Future<bool> getPermission() async {
    final checkPermission = await Geolocator.checkPermission();
    if (isAccessPermission(checkPermission)) {
      return true;
    }

    final requestPermission = await Geolocator.requestPermission();

    if (isAccessPermission(requestPermission)) {
      return true;
    }

    return false;
  }

  Future<Position> getPositionUser() async {
    final pos = await Geolocator.getCurrentPosition();
    return pos;
  }
}

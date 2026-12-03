import 'package:geolocator/geolocator.dart';

import '../../comun/error_api.dart';

/// Pide permiso y obtiene la ubicación actual (el "plus" del reto).
Future<Position> obtenerUbicacion() async {
  if (!await Geolocator.isLocationServiceEnabled()) {
    throw const ErrorApi('La ubicación está apagada. Actívala e intenta de nuevo.');
  }
  var permiso = await Geolocator.checkPermission();
  if (permiso == LocationPermission.denied) {
    permiso = await Geolocator.requestPermission();
  }
  if (permiso == LocationPermission.denied) {
    throw const ErrorApi('Sin permiso de ubicación. Busca tu ciudad por nombre.');
  }
  if (permiso == LocationPermission.deniedForever) {
    throw const ErrorApi(
        'El permiso de ubicación está bloqueado. Actívalo en la configuración del sistema.');
  }
  return Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.low,
      timeLimit: Duration(seconds: 15),
    ),
  );
}

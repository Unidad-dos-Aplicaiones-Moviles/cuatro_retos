import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../comun/error_api.dart';
import '../../config/claves.dart';
import 'clima.dart';

/// Habla con la API de OpenWeatherMap (clima actual).
class ServicioClima {
  ServicioClima({http.Client? cliente, String? clave})
      : _cliente = cliente ?? http.Client(),
        _clave = clave ?? Claves.openWeather;

  final http.Client _cliente;
  final String _clave;

  static const ciudadInicial = 'Dolores Hidalgo,MX';

  bool get tieneClave => _clave.isNotEmpty;

  Uri uriCiudad(String ciudad) => _uri({'q': ciudad.trim()});

  Uri uriCoordenadas(double lat, double lon) =>
      _uri({'lat': lat.toStringAsFixed(4), 'lon': lon.toStringAsFixed(4)});

  Future<Clima> porCiudad(String ciudad) {
    if (ciudad.trim().isEmpty) {
      return Future.error(const ErrorApi('Escribe el nombre de una ciudad.'));
    }
    return _pedir(uriCiudad(ciudad));
  }

  Future<Clima> porCoordenadas(double lat, double lon) =>
      _pedir(uriCoordenadas(lat, lon));

  Uri _uri(Map<String, String> parametros) =>
      Uri.https('api.openweathermap.org', '/data/2.5/weather', {
        ...parametros,
        'units': 'metric',
        'lang': 'es',
        'appid': _clave,
      });

  Future<Clima> _pedir(Uri uri) async {
    if (!tieneClave) {
      throw const ErrorApi(
          'Falta la clave de OpenWeatherMap. Ponla en claves.json y corre la app '
          'con --dart-define-from-file=claves.json');
    }
    final respuesta = await _cliente.get(uri).timeout(const Duration(seconds: 10));
    switch (respuesta.statusCode) {
      case 200:
        final datos = jsonDecode(utf8.decode(respuesta.bodyBytes)) as Map<String, dynamic>;
        return Clima.fromJson(datos);
      case 401:
        throw const ErrorApi('La clave de OpenWeatherMap no es válida. '
            'Si la acabas de crear, puede tardar hasta 2 horas en activarse.');
      case 404:
        throw const ErrorApi('No encontré esa ciudad. Prueba con "Ciudad,MX".');
      case 429:
        throw const ErrorApi('Demasiadas consultas. Espera un minuto.');
      default:
        throw ErrorApi('OpenWeatherMap respondió con error ${respuesta.statusCode}.');
    }
  }
}

import 'dart:convert';

import 'package:cuatro_retos/comun/error_api.dart';
import 'package:cuatro_retos/retos/clima/clima.dart';
import 'package:cuatro_retos/retos/clima/servicio_clima.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const ejemploOpenWeather = {
  'name': 'Dolores Hidalgo',
  'sys': {'country': 'MX'},
  'main': {
    'temp': 22.6,
    'feels_like': 21.9,
    'temp_min': 18.2,
    'temp_max': 25.4,
    'humidity': 40,
  },
  'wind': {'speed': 5.0},
  'weather': [
    {'description': 'cielo claro', 'icon': '01d'},
  ],
};

http.Response respuestaJson(Object cuerpo, [int codigo = 200]) => http.Response.bytes(
      utf8.encode(jsonEncode(cuerpo)),
      codigo,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

void main() {
  group('Clima.fromJson', () {
    final c = Clima.fromJson(ejemploOpenWeather);

    test('lee la ciudad y la temperatura redondeada', () {
      expect(c.lugar, 'Dolores Hidalgo, MX');
      expect(c.temperaturaTexto, '23°');
      expect(c.minMaxTexto, '↓ 18°  ↑ 25°');
    });

    test('pone mayúscula a la descripción y pasa el viento a km/h', () {
      expect(c.descripcion, 'Cielo claro');
      expect(c.vientoTexto, '18 km/h');
      expect(c.humedadTexto, '40%');
    });

    test('arma la URL del ícono', () {
      expect(c.urlIcono, 'https://openweathermap.org/img/wn/01d@4x.png');
    });
  });

  group('ServicioClima', () {
    test('pide por ciudad en grados Celsius y en español', () {
      final s = ServicioClima(clave: 'k', cliente: MockClient((_) async => respuestaJson({})));
      final uri = s.uriCiudad(' Guanajuato,MX ');
      expect(uri.host, 'api.openweathermap.org');
      expect(uri.queryParameters, containsPair('q', 'Guanajuato,MX'));
      expect(uri.queryParameters, containsPair('units', 'metric'));
      expect(uri.queryParameters, containsPair('lang', 'es'));
      expect(uri.queryParameters, containsPair('appid', 'k'));
    });

    test('pide por coordenadas (plus de geolocalización)', () {
      final s = ServicioClima(clave: 'k', cliente: MockClient((_) async => respuestaJson({})));
      final uri = s.uriCoordenadas(21.15612, -100.93457);
      expect(uri.queryParameters['lat'], '21.1561');
      expect(uri.queryParameters['lon'], '-100.9346');
    });

    test('convierte la respuesta en un Clima', () async {
      final s = ServicioClima(
        clave: 'k',
        cliente: MockClient((_) async => respuestaJson(ejemploOpenWeather)),
      );
      final c = await s.porCiudad('Dolores Hidalgo,MX');
      expect(c.ciudad, 'Dolores Hidalgo');
    });

    test('ciudad inexistente (404) da un mensaje claro', () {
      final s = ServicioClima(
        clave: 'k',
        cliente: MockClient((_) async => respuestaJson({'message': 'city not found'}, 404)),
      );
      expect(
        s.porCiudad('Narnia'),
        throwsA(isA<ErrorApi>().having((e) => e.mensaje, 'mensaje', contains('No encontré'))),
      );
    });

    test('ciudad vacía no llama a la API', () {
      var llamadas = 0;
      final s = ServicioClima(
        clave: 'k',
        cliente: MockClient((_) async {
          llamadas++;
          return respuestaJson({});
        }),
      );
      expect(s.porCiudad('  '), throwsA(isA<ErrorApi>()));
      expect(llamadas, 0);
    });

    test('sin clave avisa qué hacer', () {
      final s = ServicioClima(clave: '', cliente: MockClient((_) async => respuestaJson({})));
      expect(
        s.porCiudad('León'),
        throwsA(isA<ErrorApi>().having((e) => e.mensaje, 'mensaje', contains('claves.json'))),
      );
    });
  });
}

import 'dart:convert';

import 'package:cuatro_retos/comun/error_api.dart';
import 'package:cuatro_retos/retos/cripto/cripto.dart';
import 'package:cuatro_retos/retos/cripto/servicio_coingecko.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('leerMonto', () {
    test('acepta enteros y decimales con punto o coma', () {
      expect(leerMonto('100'), 100);
      expect(leerMonto('100.5'), 100.5);
      expect(leerMonto('100,5'), 100.5);
      expect(leerMonto(' \$1,250.75 '), 1250.75);
    });

    test('rechaza texto vacío, letras y negativos', () {
      expect(leerMonto(''), isNull);
      expect(leerMonto('abc'), isNull);
      expect(leerMonto('-5'), isNull);
    });
  });

  group('formatos', () {
    test('formatoUsd separa miles y deja 2 decimales', () {
      expect(formatoUsd(97123.4), '\$97,123.40');
      expect(formatoUsd(150), '\$150.00');
      expect(formatoUsd(1234567.891), '\$1,234,567.89');
    });

    test('formatoCripto quita los ceros de más', () {
      expect(formatoCripto(0.00103), '0.00103');
      expect(formatoCripto(2), '2');
      expect(formatoCripto(0), '0');
    });
  });

  group('Cripto', () {
    test('cuantoCompro divide los dólares entre el precio', () {
      const btc = Cripto(id: 'bitcoin', nombre: 'Bitcoin', simbolo: 'BTC', precioUsd: 100000);
      expect(btc.cuantoCompro(100), closeTo(0.001, 1e-12));
    });

    test('con precio 0 no truena', () {
      const x = Cripto(id: 'x', nombre: 'X', simbolo: 'X', precioUsd: 0);
      expect(x.cuantoCompro(100), 0);
    });
  });

  group('ServicioCoinGecko', () {
    test('pide BTC, ETH y SOL en dólares', () {
      final s = ServicioCoinGecko(cliente: MockClient((_) async => http.Response('{}', 200)));
      final uri = s.uriPrecios();
      expect(uri.toString(),
          'https://api.coingecko.com/api/v3/simple/price?ids=bitcoin%2Cethereum%2Csolana&vs_currencies=usd');
    });

    test('convierte la respuesta en la lista de monedas en orden', () async {
      final s = ServicioCoinGecko(
        cliente: MockClient((_) async => http.Response(
              jsonEncode({
                'solana': {'usd': 150.5},
                'bitcoin': {'usd': 97000},
                'ethereum': {'usd': 3500.25},
              }),
              200,
            )),
      );
      final lista = await s.precios();
      expect(lista.map((c) => c.simbolo), ['BTC', 'ETH', 'SOL']);
      expect(lista.first.precioUsd, 97000.0);
    });

    test('demasiadas consultas (429) da un mensaje claro', () {
      final s = ServicioCoinGecko(cliente: MockClient((_) async => http.Response('', 429)));
      expect(
        s.precios(),
        throwsA(isA<ErrorApi>().having((e) => e.mensaje, 'mensaje', contains('Espera un minuto'))),
      );
    });
  });
}

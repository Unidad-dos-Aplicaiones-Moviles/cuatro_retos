import 'package:cuatro_retos/retos/gatos/url_gato.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('construirUrlGato', () {
    test('sin texto ni filtro pide un gato al azar', () {
      expect(construirUrlGato().toString(), 'https://cataas.com/cat');
    });

    test('con texto usa /says/ y codifica los espacios', () {
      final url = construirUrlGato(texto: 'Hola mundo');
      expect(url.path, '/cat/says/Hola%20mundo');
      expect(url.queryParameters['fontSize'], '40');
      expect(url.queryParameters['fontColor'], 'white');
    });

    test('codifica signos que romperían la URL', () {
      final url = construirUrlGato(texto: '¿Ya es viernes?');
      expect(url.toString(), isNot(contains('?Ya')));
      expect(url.pathSegments.last, '¿Ya es viernes?');
    });

    test('ignora espacios al inicio y al final', () {
      expect(construirUrlGato(texto: '   ').toString(), 'https://cataas.com/cat');
    });

    test('agrega el filtro elegido', () {
      final url = construirUrlGato(filtro: FiltroGato.blancoNegro);
      expect(url.queryParameters['filter'], 'mono');
      expect(url.queryParameters.containsKey('fontSize'), isFalse);
    });

    test('combina texto, color, tamaño y filtro', () {
      final url = construirUrlGato(
        texto: 'Miau',
        filtro: FiltroGato.negativo,
        colorTexto: 'orange',
        tamanoTexto: 60,
      );
      expect(url.queryParameters, {
        'fontSize': '60',
        'fontColor': 'orange',
        'filter': 'negate',
      });
    });

    test('la semilla cambia la URL para obtener otro gato', () {
      final a = construirUrlGato(semilla: 1);
      final b = construirUrlGato(semilla: 2);
      expect(a, isNot(b));
      expect(a.queryParameters['v'], '1');
    });
  });
}

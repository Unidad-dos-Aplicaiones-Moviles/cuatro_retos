import 'dart:convert';
import 'dart:math';

import 'package:cuatro_retos/comun/error_api.dart';
import 'package:cuatro_retos/retos/peliculas/pelicula.dart';
import 'package:cuatro_retos/retos/peliculas/servicio_tmdb.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, dynamic> peliculaJson({int id = 1, String titulo = 'Coco'}) => {
      'id': id,
      'title': titulo,
      'overview': 'Un niño viaja a la Tierra de los Muertos.',
      'poster_path': '/coco.jpg',
      'vote_average': 8.21,
      'release_date': '2017-10-27',
    };

http.Response respuestaJson(Object cuerpo, [int codigo = 200]) => http.Response.bytes(
      utf8.encode(jsonEncode(cuerpo)),
      codigo,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

void main() {
  group('Pelicula.fromJson', () {
    test('lee los campos y arma la URL del póster', () {
      final p = Pelicula.fromJson(peliculaJson());
      expect(p.titulo, 'Coco');
      expect(p.anio, '2017');
      expect(p.calificacionTexto, '8.2');
      expect(p.urlPoster, 'https://image.tmdb.org/t/p/w500/coco.jpg');
    });

    test('usa valores por defecto cuando faltan datos', () {
      final p = Pelicula.fromJson({'id': 2, 'title': 'X', 'overview': ''});
      expect(p.urlPoster, isNull);
      expect(p.anio, '—');
      expect(p.resumen, 'Sin descripción disponible.');
      expect(p.calificacion, 0);
    });
  });

  group('EstadoAnimo', () {
    test('une varios géneros con "|" (cualquiera de ellos)', () {
      expect(EstadoAnimo.aventurero.generosParam, '12|28');
      expect(EstadoAnimo.feliz.generosParam, '35');
    });
  });

  group('ServicioTmdb', () {
    test('con API key la manda como parámetro y pide en español', () {
      final s = ServicioTmdb(clave: 'abc123', cliente: MockClient((_) async => respuestaJson({})));
      final uri = s.uriTendencias();
      expect(uri.host, 'api.themoviedb.org');
      expect(uri.path, '/3/trending/movie/week');
      expect(uri.queryParameters['api_key'], 'abc123');
      expect(uri.queryParameters['language'], 'es-MX');
    });

    test('con token (eyJ...) lo manda como Bearer y no en la URL', () async {
      late http.Request pedida;
      final s = ServicioTmdb(
        clave: 'eyJtoken',
        cliente: MockClient((req) async {
          pedida = req;
          return respuestaJson({'results': [peliculaJson()]});
        }),
      );
      final lista = await s.tendencias();
      expect(lista, hasLength(1));
      expect(pedida.headers['Authorization'], 'Bearer eyJtoken');
      expect(pedida.url.queryParameters.containsKey('api_key'), isFalse);
    });

    test('por ánimo filtra por sus géneros', () {
      final s = ServicioTmdb(clave: 'k', cliente: MockClient((_) async => respuestaJson({})));
      final uri = s.uriPorAnimo(EstadoAnimo.miedo, pagina: 3);
      expect(uri.path, '/3/discover/movie');
      expect(uri.queryParameters['with_genres'], '27');
      expect(uri.queryParameters['page'], '3');
    });

    test('alAzar devuelve una de las películas recibidas', () async {
      final s = ServicioTmdb(
        clave: 'k',
        cliente: MockClient((_) async => respuestaJson({
              'results': [peliculaJson(id: 1, titulo: 'A'), peliculaJson(id: 2, titulo: 'B')],
            })),
      );
      final p = await s.alAzar(EstadoAnimo.feliz, random: Random(7));
      expect(['A', 'B'], contains(p.titulo));
    });

    test('alAzar sin resultados lanza un error entendible', () {
      final s = ServicioTmdb(
        clave: 'k',
        cliente: MockClient((_) async => respuestaJson({'results': []})),
      );
      expect(s.alAzar(EstadoAnimo.feliz), throwsA(isA<ErrorApi>()));
    });

    test('clave inválida (401) da un mensaje claro', () {
      final s = ServicioTmdb(
        clave: 'mala',
        cliente: MockClient((_) async => respuestaJson({'status_message': 'Invalid'}, 401)),
      );
      expect(
        s.tendencias(),
        throwsA(isA<ErrorApi>().having((e) => e.mensaje, 'mensaje', contains('no es válida'))),
      );
    });

    test('sin clave avisa antes de llamar a la API', () {
      var llamadas = 0;
      final s = ServicioTmdb(
        clave: '',
        cliente: MockClient((_) async {
          llamadas++;
          return respuestaJson({});
        }),
      );
      expect(s.tendencias(), throwsA(isA<ErrorApi>()));
      expect(llamadas, 0);
    });
  });
}

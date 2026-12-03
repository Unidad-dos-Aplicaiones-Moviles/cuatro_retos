import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

import '../../comun/error_api.dart';
import '../../config/claves.dart';
import 'pelicula.dart';

/// Habla con la API de The Movie Database (TMDB).
///
/// Acepta la "API Key" (v3) o el "API Read Access Token" (empieza con eyJ).
class ServicioTmdb {
  ServicioTmdb({http.Client? cliente, String? clave})
      : _cliente = cliente ?? http.Client(),
        _clave = clave ?? Claves.tmdb;

  final http.Client _cliente;
  final String _clave;

  static const _host = 'api.themoviedb.org';

  bool get tieneClave => _clave.isNotEmpty;
  bool get _esToken => _clave.startsWith('eyJ');

  Uri uriTendencias() => _uri('/3/trending/movie/week', const {});

  Uri uriPorAnimo(EstadoAnimo animo, {int pagina = 1}) =>
      _uri('/3/discover/movie', {
        'with_genres': animo.generosParam,
        'sort_by': 'popularity.desc',
        'vote_count.gte': '100',
        'page': '$pagina',
      });

  Future<List<Pelicula>> tendencias() => _lista(uriTendencias());

  Future<List<Pelicula>> porAnimo(EstadoAnimo animo, {int pagina = 1}) =>
      _lista(uriPorAnimo(animo, pagina: pagina));

  /// Una película al azar entre las populares del género del ánimo.
  Future<Pelicula> alAzar(EstadoAnimo animo, {Random? random}) async {
    final r = random ?? Random();
    final lista = await porAnimo(animo, pagina: r.nextInt(5) + 1);
    if (lista.isEmpty) {
      throw const ErrorApi('No encontré películas para ese estado de ánimo.');
    }
    return lista[r.nextInt(lista.length)];
  }

  Uri _uri(String ruta, Map<String, String> parametros) => Uri.https(_host, ruta, {
        'language': 'es-MX',
        if (!_esToken) 'api_key': _clave,
        ...parametros,
      });

  Future<List<Pelicula>> _lista(Uri uri) async {
    if (!tieneClave) {
      throw const ErrorApi(
          'Falta la clave de TMDB. Ponla en claves.json y corre la app con '
          '--dart-define-from-file=claves.json');
    }
    final respuesta = await _cliente.get(uri, headers: {
      'accept': 'application/json',
      if (_esToken) 'Authorization': 'Bearer $_clave',
    }).timeout(const Duration(seconds: 10));

    if (respuesta.statusCode == 401) {
      throw const ErrorApi('La clave de TMDB no es válida.');
    }
    if (respuesta.statusCode != 200) {
      throw ErrorApi('TMDB respondió con error ${respuesta.statusCode}.');
    }
    final datos = jsonDecode(utf8.decode(respuesta.bodyBytes)) as Map<String, dynamic>;
    final resultados = (datos['results'] as List?) ?? const [];
    return resultados
        .map((e) => Pelicula.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

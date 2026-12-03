import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../comun/error_api.dart';
import 'cripto.dart';

/// API pública de CoinGecko: no necesita clave (límite de ~5 consultas por minuto).
class ServicioCoinGecko {
  ServicioCoinGecko({http.Client? cliente}) : _cliente = cliente ?? http.Client();

  final http.Client _cliente;

  Uri uriPrecios() => Uri.https('api.coingecko.com', '/api/v3/simple/price', {
        'ids': monedasDelReto.keys.join(','),
        'vs_currencies': 'usd',
      });

  Future<List<Cripto>> precios() async {
    final respuesta = await _cliente.get(uriPrecios()).timeout(const Duration(seconds: 10));
    if (respuesta.statusCode == 429) {
      throw const ErrorApi('CoinGecko dice que son demasiadas consultas. Espera un minuto.');
    }
    if (respuesta.statusCode != 200) {
      throw ErrorApi('CoinGecko respondió con error ${respuesta.statusCode}.');
    }
    final datos = jsonDecode(respuesta.body) as Map<String, dynamic>;
    return [
      for (final moneda in monedasDelReto.entries)
        if (datos[moneda.key] is Map)
          Cripto(
            id: moneda.key,
            nombre: moneda.value.$1,
            simbolo: moneda.value.$2,
            precioUsd: ((datos[moneda.key] as Map)['usd'] as num).toDouble(),
          ),
    ];
  }
}

/// Una criptomoneda con su precio actual en dólares.
class Cripto {
  final String id;
  final String nombre;
  final String simbolo;
  final double precioUsd;

  const Cripto({
    required this.id,
    required this.nombre,
    required this.simbolo,
    required this.precioUsd,
  });

  /// Cuánta cripto se compra con [usd] dólares.
  double cuantoCompro(double usd) => precioUsd <= 0 ? 0 : usd / precioUsd;
}

/// Las monedas del reto: id de CoinGecko → (nombre, símbolo).
const monedasDelReto = <String, (String, String)>{
  'bitcoin': ('Bitcoin', 'BTC'),
  'ethereum': ('Ethereum', 'ETH'),
  'solana': ('Solana', 'SOL'),
};

/// Convierte lo que escribe el usuario en un número.
/// Acepta "100", "100.5", "100,5" y "1,250.75". Devuelve null si no es válido.
double? leerMonto(String texto) {
  var t = texto.trim().replaceAll(' ', '').replaceAll(r'$', '');
  if (t.isEmpty) return null;
  if (t.contains(',') && t.contains('.')) {
    t = t.replaceAll(',', ''); // 1,250.75 → 1250.75
  } else {
    t = t.replaceAll(',', '.'); // 100,5 → 100.5
  }
  final valor = double.tryParse(t);
  if (valor == null || valor < 0) return null;
  return valor;
}

/// 97123.4 → "$97,123.40"
String formatoUsd(double valor) {
  final partes = valor.toStringAsFixed(2).split('.');
  final entero = partes[0];
  final buffer = StringBuffer();
  for (var i = 0; i < entero.length; i++) {
    if (i > 0 && (entero.length - i) % 3 == 0) buffer.write(',');
    buffer.write(entero[i]);
  }
  return '\$$buffer.${partes[1]}';
}

/// 0.00103000 → "0.00103" (hasta 8 decimales, sin ceros de más).
String formatoCripto(double valor) {
  if (valor == 0) return '0';
  var t = valor.toStringAsFixed(8);
  t = t.replaceFirst(RegExp(r'0+$'), '');
  return t.endsWith('.') ? t.substring(0, t.length - 1) : t;
}

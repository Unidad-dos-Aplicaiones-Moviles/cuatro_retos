/// Clima actual tal como lo devuelve OpenWeatherMap (/data/2.5/weather).
class Clima {
  final String ciudad;
  final String pais;
  final double temperatura;
  final double sensacion;
  final double minima;
  final double maxima;
  final int humedad;
  final double vientoMs;
  final String descripcion;
  final String icono;

  const Clima({
    required this.ciudad,
    required this.pais,
    required this.temperatura,
    required this.sensacion,
    required this.minima,
    required this.maxima,
    required this.humedad,
    required this.vientoMs,
    required this.descripcion,
    required this.icono,
  });

  factory Clima.fromJson(Map<String, dynamic> json) {
    final main = json['main'] as Map<String, dynamic>;
    final clima = (json['weather'] as List).first as Map<String, dynamic>;
    double aDouble(Object? v) => (v as num?)?.toDouble() ?? 0;
    return Clima(
      ciudad: (json['name'] as String?) ?? 'Tu ubicación',
      pais: ((json['sys'] as Map?)?['country'] as String?) ?? '',
      temperatura: aDouble(main['temp']),
      sensacion: aDouble(main['feels_like']),
      minima: aDouble(main['temp_min']),
      maxima: aDouble(main['temp_max']),
      humedad: (main['humidity'] as num?)?.toInt() ?? 0,
      vientoMs: aDouble((json['wind'] as Map?)?['speed']),
      descripcion: _primeraMayuscula((clima['description'] as String?) ?? ''),
      icono: (clima['icon'] as String?) ?? '01d',
    );
  }

  static String _primeraMayuscula(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  String get temperaturaTexto => '${temperatura.round()}°';
  String get sensacionTexto => '${sensacion.round()}°C';
  String get minMaxTexto => '↓ ${minima.round()}°  ↑ ${maxima.round()}°';
  String get humedadTexto => '$humedad%';

  /// OpenWeatherMap da el viento en m/s; lo pasamos a km/h.
  String get vientoTexto => '${(vientoMs * 3.6).round()} km/h';

  String get lugar => pais.isEmpty ? ciudad : '$ciudad, $pais';

  String get urlIcono => 'https://openweathermap.org/img/wn/$icono@4x.png';
}

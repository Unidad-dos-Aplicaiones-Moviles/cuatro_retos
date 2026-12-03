/// Una película tal como la devuelve TMDB.
class Pelicula {
  final int id;
  final String titulo;
  final String resumen;
  final String? poster;
  final double calificacion;
  final String fecha;

  const Pelicula({
    required this.id,
    required this.titulo,
    required this.resumen,
    required this.poster,
    required this.calificacion,
    required this.fecha,
  });

  factory Pelicula.fromJson(Map<String, dynamic> json) {
    final resumen = (json['overview'] as String?)?.trim() ?? '';
    return Pelicula(
      id: json['id'] as int,
      titulo: (json['title'] ?? json['name'] ?? 'Sin título') as String,
      resumen: resumen.isEmpty ? 'Sin descripción disponible.' : resumen,
      poster: json['poster_path'] as String?,
      calificacion: (json['vote_average'] as num?)?.toDouble() ?? 0,
      fecha: (json['release_date'] as String?) ?? '',
    );
  }

  /// URL completa del póster (TMDB solo manda la ruta final).
  String? get urlPoster =>
      poster == null ? null : 'https://image.tmdb.org/t/p/w500$poster';

  String get anio => fecha.length >= 4 ? fecha.substring(0, 4) : '—';

  String get calificacionTexto => calificacion.toStringAsFixed(1);
}

/// Estados de ánimo y los géneros de TMDB que les corresponden.
enum EstadoAnimo {
  feliz('Feliz', '😄', [35]),
  aventurero('Aventurero', '🤠', [12, 28]),
  romantico('Romántico', '😍', [10749]),
  miedo('Con ganas de miedo', '👻', [27]),
  pensativo('Pensativo', '🤔', [18, 878]),
  nostalgico('Nostálgico', '🥹', [16, 10751]);

  final String nombre;
  final String emoji;
  final List<int> generos;

  const EstadoAnimo(this.nombre, this.emoji, this.generos);

  /// En TMDB, "|" significa "cualquiera de estos géneros".
  String get generosParam => generos.join('|');
}

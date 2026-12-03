/// Claves de las APIs.
///
/// No se escriben aquí: se leen de `claves.json` al compilar con
///   flutter run --dart-define-from-file=claves.json
/// Así nunca se suben a GitHub (claves.json está en .gitignore).
class Claves {
  static const tmdb = String.fromEnvironment('TMDB_KEY');
  static const openWeather = String.fromEnvironment('OPENWEATHER_KEY');
}

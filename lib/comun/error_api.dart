/// Error con un mensaje en español listo para mostrarse en pantalla.
class ErrorApi implements Exception {
  final String mensaje;

  const ErrorApi(this.mensaje);

  @override
  String toString() => mensaje;
}

/// Convierte cualquier error en un texto entendible para el usuario.
String mensajeDeError(Object error) {
  if (error is ErrorApi) return error.mensaje;
  final texto = error.toString();
  if (texto.contains('TimeoutException')) {
    return 'La API tardó demasiado en responder. Intenta de nuevo.';
  }
  return 'No se pudo conectar. Revisa tu conexión a internet.';
}

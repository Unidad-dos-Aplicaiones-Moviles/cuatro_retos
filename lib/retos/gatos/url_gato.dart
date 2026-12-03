/// Construye las URLs de Cataas (Cats as a Service).
///
/// Ejemplos:
///   https://cataas.com/cat                          → gato al azar
///   https://cataas.com/cat/says/Hola%20mundo        → gato con texto
///   https://cataas.com/cat?filter=mono              → gato en blanco y negro
library;

enum FiltroGato {
  ninguno('Sin filtro', null),
  desenfoque('Desenfoque', 'blur'),
  blancoNegro('Blanco y negro', 'mono'),
  negativo('Negativo', 'negate');

  final String nombre;
  final String? valor;

  const FiltroGato(this.nombre, this.valor);
}

/// Colores de letra que acepta Cataas (nombres CSS).
const coloresTexto = <String>['white', 'yellow', 'orange', 'red', 'black'];

Uri construirUrlGato({
  String texto = '',
  FiltroGato filtro = FiltroGato.ninguno,
  String colorTexto = 'white',
  int tamanoTexto = 40,
  int? semilla,
}) {
  final frase = texto.trim();
  final parametros = <String, String>{
    if (frase.isNotEmpty) 'fontSize': '$tamanoTexto',
    if (frase.isNotEmpty) 'fontColor': colorTexto,
    if (filtro.valor != null) 'filter': filtro.valor!,
    // Cambia la URL para que Flutter no muestre el gato guardado en caché.
    if (semilla != null) 'v': '$semilla',
  };
  return Uri(
    scheme: 'https',
    host: 'cataas.com',
    // pathSegments codifica el texto solo: espacios → %20, "?" → %3F, etc.
    pathSegments: ['cat', if (frase.isNotEmpty) ...['says', frase]],
    queryParameters: parametros.isEmpty ? null : parametros,
  );
}

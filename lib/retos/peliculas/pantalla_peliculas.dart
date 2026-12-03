import 'package:flutter/material.dart';

import '../../comun/error_api.dart';
import '../../comun/widgets.dart';
import 'pelicula.dart';
import 'servicio_tmdb.dart';

enum ModoRecomendacion { alAzar, tendencias }

class PantallaPeliculas extends StatefulWidget {
  const PantallaPeliculas({super.key, this.servicio});

  final ServicioTmdb? servicio;

  @override
  State<PantallaPeliculas> createState() => _PantallaPeliculasState();
}

class _PantallaPeliculasState extends State<PantallaPeliculas> {
  late final ServicioTmdb _servicio = widget.servicio ?? ServicioTmdb();
  EstadoAnimo _animo = EstadoAnimo.feliz;
  ModoRecomendacion _modo = ModoRecomendacion.alAzar;
  Future<List<Pelicula>>? _futuro;

  void _recomendar() {
    setState(() {
      _futuro = _modo == ModoRecomendacion.alAzar
          ? _servicio.alAzar(_animo).then((p) => [p])
          : _servicio.tendencias();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🎬 Película del fin de semana')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<ModoRecomendacion>(
            segments: const [
              ButtonSegment(
                value: ModoRecomendacion.alAzar,
                icon: Icon(Icons.casino_outlined),
                label: Text('Al azar'),
              ),
              ButtonSegment(
                value: ModoRecomendacion.tendencias,
                icon: Icon(Icons.trending_up),
                label: Text('Tendencias'),
              ),
            ],
            selected: {_modo},
            onSelectionChanged: (s) => setState(() => _modo = s.first),
          ),
          const SizedBox(height: 16),
          if (_modo == ModoRecomendacion.alAzar) ...[
            Text('¿Cómo te sientes hoy?', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final animo in EstadoAnimo.values)
                  ChoiceChip(
                    label: Text('${animo.emoji} ${animo.nombre}'),
                    selected: _animo == animo,
                    onSelected: (_) => setState(() => _animo = animo),
                  ),
              ],
            ),
            const SizedBox(height: 16),
          ],
          FilledButton.icon(
            onPressed: _recomendar,
            icon: const Icon(Icons.movie_filter_outlined),
            label: Text(_modo == ModoRecomendacion.alAzar
                ? 'Recomiéndame una película'
                : 'Ver tendencias de la semana'),
          ),
          const SizedBox(height: 16),
          if (_futuro != null)
            FutureBuilder<List<Pelicula>>(
              future: _futuro,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Cargando(texto: 'Buscando películas...');
                }
                if (snap.hasError) {
                  return MensajeError(
                    mensaje: mensajeDeError(snap.error!),
                    alReintentar: _recomendar,
                  );
                }
                final peliculas = snap.data!;
                return Column(
                  children: [for (final p in peliculas) TarjetaPelicula(pelicula: p)],
                );
              },
            ),
        ],
      ),
    );
  }
}

class TarjetaPelicula extends StatelessWidget {
  const TarjetaPelicula({super.key, required this.pelicula});

  final Pelicula pelicula;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            height: 165,
            child: pelicula.urlPoster == null
                ? const ColoredBox(
                    color: Colors.black12,
                    child: Center(child: Icon(Icons.movie_outlined, size: 40)),
                  )
                : Image.network(
                    pelicula.urlPoster!,
                    fit: BoxFit.cover,
                    webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                    errorBuilder: (context, error, stack) => const ColoredBox(
                      color: Colors.black12,
                      child: Center(child: Icon(Icons.broken_image_outlined)),
                    ),
                  ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(pelicula.titulo,
                      style: tema.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('${pelicula.anio} · ⭐ ${pelicula.calificacionTexto}',
                      style: tema.textTheme.bodySmall),
                  const SizedBox(height: 8),
                  Text(pelicula.resumen,
                      maxLines: 6, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

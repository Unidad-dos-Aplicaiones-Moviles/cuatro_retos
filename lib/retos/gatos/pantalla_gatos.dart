import 'dart:async';

import 'package:flutter/material.dart';

import 'url_gato.dart';

class PantallaGatos extends StatefulWidget {
  const PantallaGatos({super.key});

  @override
  State<PantallaGatos> createState() => _PantallaGatosState();
}

class _PantallaGatosState extends State<PantallaGatos> {
  final _controlador = TextEditingController();
  Timer? _espera;

  String _texto = '';
  FiltroGato _filtro = FiltroGato.ninguno;
  String _color = 'white';
  double _tamano = 40;
  int _semilla = DateTime.now().millisecondsSinceEpoch;

  Uri get _url => construirUrlGato(
        texto: _texto,
        filtro: _filtro,
        colorTexto: _color,
        tamanoTexto: _tamano.round(),
        semilla: _semilla,
      );

  /// Espera a que el usuario deje de escribir para no pedir un gato por letra.
  void _alEscribir(String valor) {
    _espera?.cancel();
    _espera = Timer(const Duration(milliseconds: 700), () {
      setState(() => _texto = valor);
    });
  }

  void _otroGato() => setState(() => _semilla++);

  @override
  void dispose() {
    _espera?.cancel();
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('🐱 Memes de gatos'),
        actions: [
          IconButton(
            tooltip: 'Otro gato',
            onPressed: _otroGato,
            icon: const Icon(Icons.shuffle),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: ColoredBox(
                color: tema.colorScheme.surfaceContainerHighest,
                child: Image.network(
                  _url.toString(),
                  key: ValueKey(_url.toString()),
                  fit: BoxFit.contain,
                  webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                  loadingBuilder: (context, child, progreso) =>
                      progreso == null ? child : const Center(child: CircularProgressIndicator()),
                  errorBuilder: (context, error, stack) => const Center(
                    child: Text('😿 No llegó el gato. Toca 🔀 para intentar otro.'),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controlador,
            onChanged: _alEscribir,
            onSubmitted: (v) {
              _espera?.cancel();
              setState(() => _texto = v);
            },
            maxLength: 40,
            decoration: InputDecoration(
              labelText: 'Frase del meme',
              hintText: 'Cuando es viernes y no hay tarea',
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                tooltip: 'Borrar',
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _controlador.clear();
                  setState(() => _texto = '');
                },
              ),
            ),
          ),
          Text('Filtro', style: tema.textTheme.titleSmall),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              for (final f in FiltroGato.values)
                ChoiceChip(
                  label: Text(f.nombre),
                  selected: _filtro == f,
                  onSelected: (_) => setState(() => _filtro = f),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text('Color de la letra', style: tema.textTheme.titleSmall),
          const SizedBox(height: 6),
          Wrap(
            spacing: 10,
            children: [
              for (final c in coloresTexto)
                GestureDetector(
                  onTap: () => setState(() => _color = c),
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: _color == c ? tema.colorScheme.primary : Colors.grey,
                    child: CircleAvatar(radius: 14, backgroundColor: _colorFlutter(c)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text('Tamaño de la letra: ${_tamano.round()}', style: tema.textTheme.titleSmall),
          Slider(
            value: _tamano,
            min: 20,
            max: 80,
            divisions: 12,
            label: '${_tamano.round()}',
            onChanged: (v) => setState(() => _tamano = v),
          ),
          const SizedBox(height: 8),
          Text('URL que se está pidiendo:', style: tema.textTheme.labelMedium),
          SelectableText(
            _url.toString(),
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
          ),
        ],
      ),
    );
  }

  Color _colorFlutter(String nombre) => switch (nombre) {
        'yellow' => Colors.yellow,
        'orange' => Colors.orange,
        'red' => Colors.red,
        'black' => Colors.black,
        _ => Colors.white,
      };
}

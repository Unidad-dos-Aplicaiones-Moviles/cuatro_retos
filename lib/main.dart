import 'package:flutter/material.dart';

import 'config/claves.dart';
import 'retos/clima/pantalla_clima.dart';
import 'retos/cripto/pantalla_cripto.dart';
import 'retos/gatos/pantalla_gatos.dart';
import 'retos/peliculas/pantalla_peliculas.dart';

void main() {
  runApp(const CuatroRetosApp());
}

class CuatroRetosApp extends StatelessWidget {
  const CuatroRetosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cuatro Retos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.deepPurple,
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.deepPurple,
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      home: const PantallaInicio(),
    );
  }
}

class Reto {
  final String emoji;
  final String titulo;
  final String descripcion;
  final String api;
  final bool necesitaClave;
  final bool claveLista;
  final WidgetBuilder pantalla;

  const Reto({
    required this.emoji,
    required this.titulo,
    required this.descripcion,
    required this.api,
    required this.necesitaClave,
    required this.claveLista,
    required this.pantalla,
  });
}

final retos = <Reto>[
  Reto(
    emoji: '🚀',
    titulo: 'Recomendador de películas',
    descripcion: 'Una película al azar según tu ánimo o las tendencias de la semana.',
    api: 'TMDB',
    necesitaClave: true,
    claveLista: Claves.tmdb.isNotEmpty,
    pantalla: (_) => const PantallaPeliculas(),
  ),
  Reto(
    emoji: '🐱',
    titulo: 'Memes de gatos con filtros',
    descripcion: 'Escribe una frase y aparece encima de un gato al azar.',
    api: 'Cataas',
    necesitaClave: false,
    claveLista: true,
    pantalla: (_) => const PantallaGatos(),
  ),
  Reto(
    emoji: '🌦️',
    titulo: 'Clima minimalista',
    descripcion: 'El clima actual de tu ciudad o de tu ubicación.',
    api: 'OpenWeatherMap',
    necesitaClave: true,
    claveLista: Claves.openWeather.isNotEmpty,
    pantalla: (_) => const PantallaClima(),
  ),
  Reto(
    emoji: '🪙',
    titulo: 'Convertidor de criptomonedas',
    descripcion: 'Cuánto Bitcoin, Ethereum o Solana compras con tus dólares.',
    api: 'CoinGecko',
    necesitaClave: false,
    claveLista: true,
    pantalla: (_) => const PantallaCripto(),
  ),
];

class PantallaInicio extends StatelessWidget {
  const PantallaInicio({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Cuatro Retos de APIs')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: retos.length,
        separatorBuilder: (context, i) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final reto = retos[i];
          return Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: reto.pantalla)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Text(reto.emoji, style: const TextStyle(fontSize: 40)),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Reto ${i + 1}: ${reto.titulo}',
                              style: tema.textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(reto.descripcion),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            children: [
                              Chip(
                                label: Text(reto.api),
                                visualDensity: VisualDensity.compact,
                              ),
                              Chip(
                                avatar: Icon(
                                  reto.claveLista ? Icons.check_circle : Icons.key_off,
                                  size: 18,
                                ),
                                label: Text(!reto.necesitaClave
                                    ? 'Sin clave'
                                    : reto.claveLista
                                        ? 'Clave lista'
                                        : 'Falta clave'),
                                visualDensity: VisualDensity.compact,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

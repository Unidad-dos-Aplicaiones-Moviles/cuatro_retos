import 'package:flutter/material.dart';

import '../../comun/error_api.dart';
import '../../comun/widgets.dart';
import 'clima.dart';
import 'servicio_clima.dart';
import 'ubicacion.dart';

class PantallaClima extends StatefulWidget {
  const PantallaClima({super.key, this.servicio});

  final ServicioClima? servicio;

  @override
  State<PantallaClima> createState() => _PantallaClimaState();
}

class _PantallaClimaState extends State<PantallaClima> {
  late final ServicioClima _servicio = widget.servicio ?? ServicioClima();
  final _ciudad = TextEditingController();
  late Future<Clima> _futuro;

  @override
  void initState() {
    super.initState();
    _futuro = _servicio.porCiudad(ServicioClima.ciudadInicial);
  }

  @override
  void dispose() {
    _ciudad.dispose();
    super.dispose();
  }

  void _buscar() {
    FocusScope.of(context).unfocus();
    setState(() => _futuro = _servicio.porCiudad(_ciudad.text));
  }

  void _usarUbicacion() {
    setState(() {
      _futuro = obtenerUbicacion()
          .then((pos) => _servicio.porCoordenadas(pos.latitude, pos.longitude));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🌦️ Clima')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _ciudad,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _buscar(),
                  decoration: InputDecoration(
                    hintText: 'Buscar ciudad (ej. Guanajuato,MX)',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      tooltip: 'Buscar',
                      icon: const Icon(Icons.search),
                      onPressed: _buscar,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: 'Usar mi ubicación',
                onPressed: _usarUbicacion,
                icon: const Icon(Icons.my_location),
              ),
            ],
          ),
          const SizedBox(height: 24),
          FutureBuilder<Clima>(
            future: _futuro,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Cargando(texto: 'Consultando el clima...');
              }
              if (snap.hasError) {
                return MensajeError(
                  mensaje: mensajeDeError(snap.error!),
                  alReintentar: () => setState(() =>
                      _futuro = _servicio.porCiudad(ServicioClima.ciudadInicial)),
                );
              }
              return VistaClima(clima: snap.data!);
            },
          ),
        ],
      ),
    );
  }
}

/// Vista minimalista: temperatura grande, ícono y tres datos.
class VistaClima extends StatelessWidget {
  const VistaClima({super.key, required this.clima});

  final Clima clima;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Column(
      children: [
        Text(clima.lugar, style: tema.textTheme.headlineSmall),
        Image.network(
          clima.urlIcono,
          width: 140,
          height: 140,
          webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
          errorBuilder: (context, error, stack) =>
              const SizedBox(height: 140, child: Icon(Icons.cloud_outlined, size: 80)),
        ),
        Text(
          clima.temperaturaTexto,
          style: tema.textTheme.displayLarge?.copyWith(fontWeight: FontWeight.w200, fontSize: 96),
        ),
        Text(clima.descripcion, style: tema.textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(clima.minMaxTexto, style: tema.textTheme.bodyLarge),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _Dato(icono: Icons.thermostat, titulo: 'Sensación', valor: clima.sensacionTexto),
            _Dato(icono: Icons.water_drop_outlined, titulo: 'Humedad', valor: clima.humedadTexto),
            _Dato(icono: Icons.air, titulo: 'Viento', valor: clima.vientoTexto),
          ],
        ),
      ],
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato({required this.icono, required this.titulo, required this.valor});

  final IconData icono;
  final String titulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Column(
      children: [
        Icon(icono, color: tema.colorScheme.primary),
        const SizedBox(height: 4),
        Text(valor, style: tema.textTheme.titleMedium),
        Text(titulo, style: tema.textTheme.bodySmall),
      ],
    );
  }
}

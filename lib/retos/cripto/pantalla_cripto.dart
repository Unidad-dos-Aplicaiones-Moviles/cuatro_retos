import 'package:flutter/material.dart';

import '../../comun/error_api.dart';
import '../../comun/widgets.dart';
import 'cripto.dart';
import 'servicio_coingecko.dart';

class PantallaCripto extends StatefulWidget {
  const PantallaCripto({super.key, this.servicio});

  final ServicioCoinGecko? servicio;

  @override
  State<PantallaCripto> createState() => _PantallaCriptoState();
}

class _PantallaCriptoState extends State<PantallaCripto> {
  late final ServicioCoinGecko _servicio = widget.servicio ?? ServicioCoinGecko();
  final _monto = TextEditingController(text: '100');
  late Future<List<Cripto>> _futuro;
  DateTime? _actualizado;

  static const _colores = {
    'bitcoin': Color(0xFFF7931A),
    'ethereum': Color(0xFF627EEA),
    'solana': Color(0xFF14F195),
  };

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  @override
  void dispose() {
    _monto.dispose();
    super.dispose();
  }

  void _cargar() {
    _futuro = _servicio.precios().then((lista) {
      if (mounted) setState(() => _actualizado = DateTime.now());
      return lista;
    });
  }

  Future<void> _refrescar() async {
    setState(_cargar);
    await _futuro.catchError((_) => <Cripto>[]);
  }

  String _hora(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:${t.second.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final monto = leerMonto(_monto.text);
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('🪙 Convertidor cripto'),
        actions: [
          IconButton(
            tooltip: 'Actualizar precios',
            onPressed: _refrescar,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refrescar,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _monto,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: '¿Cuántos dólares quieres invertir?',
                prefixText: '\$ ',
                suffixText: 'USD',
                border: const OutlineInputBorder(),
                errorText: monto == null ? 'Escribe una cantidad válida' : null,
              ),
            ),
            const SizedBox(height: 16),
            FutureBuilder<List<Cripto>>(
              future: _futuro,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Cargando(texto: 'Consultando precios...');
                }
                if (snap.hasError) {
                  return MensajeError(
                    mensaje: mensajeDeError(snap.error!),
                    alReintentar: _refrescar,
                  );
                }
                return Column(
                  children: [
                    for (final c in snap.data!)
                      Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: _colores[c.id],
                            foregroundColor: Colors.black,
                            child: Text(c.simbolo.substring(0, 1)),
                          ),
                          title: Text(c.nombre),
                          subtitle: Text('1 ${c.simbolo} = ${formatoUsd(c.precioUsd)}'),
                          trailing: Text(
                            monto == null
                                ? '—'
                                : '${formatoCripto(c.cuantoCompro(monto))} ${c.simbolo}',
                            style: tema.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            if (_actualizado != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Precios de CoinGecko · actualizado a las ${_hora(_actualizado!)}',
                  textAlign: TextAlign.center,
                  style: tema.textTheme.bodySmall,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

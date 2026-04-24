import 'package:flutter/material.dart';

import '../models/gastos_model.dart';
import '../services/task_repository.dart';
import '../widgets/task_form_dialog.dart';
import '../widgets/task_tile.dart';

class GastosPage extends StatefulWidget {
  final GastosRepository repository;

  const GastosPage({super.key, required this.repository});

  @override
  State<GastosPage> createState() => _GastosPageState();
}

class _GastosPageState extends State<GastosPage> {
  late final Stream<List<GastosModel>> _movimientosStream;

  @override
  void initState() {
    super.initState();
    _movimientosStream = widget.repository.watchMovimientos();
    widget.repository.loadInitialData();
  }

  Future<void> _addMovimiento() async {
    final result = await showDialog<MovimientoFormResult>(
      context: context,
      builder: (_) => const MovimientoFormDialog(),
    );

    if (result == null) return;

    await widget.repository.addMovimiento(
      title: result.title,
      type: result.type,
      monto: result.monto,
      description: result.description,
    );
  }

  Future<void> _refresh() async {
    await widget.repository.refreshFromRemote();
    await widget.repository.syncPendingMovimientos();
  }

  bool _isIngreso(GastosModel movimiento) {
    return movimiento.type.toLowerCase() == 'ingreso';
  }

  double _sumByRange(
    List<GastosModel> movimientos,
    DateTime from,
    DateTime to,
    bool isIngreso,
  ) {
    return movimientos
        .where((m) => !m.updatedAt.isBefore(from) && m.updatedAt.isBefore(to))
        .where((m) => _isIngreso(m) == isIngreso)
        .fold(0.0, (sum, m) => sum + m.monto);
  }

  Widget _summaryCard(
    BuildContext context, {
    required String title,
    required double ingresos,
    required double gastos,
  }) {
    final neto = ingresos - gastos;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              'Ingresos: \$${ingresos.toStringAsFixed(2)}',
              style: const TextStyle(color: Colors.green),
            ),
            Text(
              'Gastos: \$${gastos.toStringAsFixed(2)}',
              style: const TextStyle(color: Colors.red),
            ),
            const Divider(),
            Text(
              'Neto: \$${neto.toStringAsFixed(2)}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: neto >= 0 ? Colors.green : Colors.red,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final startDay = DateTime(now.year, now.month, now.day);
    final startWeek = startDay.subtract(Duration(days: now.weekday - 1));
    final endDay = startDay.add(const Duration(days: 1));
    final endWeek = startWeek.add(const Duration(days: 7));

    return Scaffold(
      appBar: AppBar(title: const Text('Control de Ingresos y Gastos')),
      body: StreamBuilder<List<GastosModel>>(
        stream: _movimientosStream,
        builder: (context, snapshot) {
          final movimientos = snapshot.data ?? const [];

          if (snapshot.connectionState == ConnectionState.waiting &&
              movimientos.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (movimientos.isEmpty) {
            return const Center(
              child: Text('Aun no hay movimientos registrados'),
            );
          }

          final ingresosDia = _sumByRange(movimientos, startDay, endDay, true);
          final gastosDia = _sumByRange(movimientos, startDay, endDay, false);
          final ingresosSemana = _sumByRange(
            movimientos,
            startWeek,
            endWeek,
            true,
          );
          final gastosSemana = _sumByRange(
            movimientos,
            startWeek,
            endWeek,
            false,
          );

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(8),
              children: [
                _summaryCard(
                  context,
                  title: 'Resumen del dia',
                  ingresos: ingresosDia,
                  gastos: gastosDia,
                ),
                _summaryCard(
                  context,
                  title: 'Resumen de la semana',
                  ingresos: ingresosSemana,
                  gastos: gastosSemana,
                ),
                const SizedBox(height: 8),
                Text(
                  'Movimientos recientes',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                ...movimientos.map(
                  (movimiento) => MovimientoTile(movimiento: movimiento),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addMovimiento,
        child: const Icon(Icons.add),
      ),
    );
  }
}

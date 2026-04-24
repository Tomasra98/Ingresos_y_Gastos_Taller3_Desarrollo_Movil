import 'package:flutter/material.dart';

import '../models/gastos_model.dart';

class MovimientoTile extends StatelessWidget {
  final GastosModel movimiento;

  const MovimientoTile({super.key, required this.movimiento});

  bool get _isIngreso => movimiento.type.toLowerCase() == 'ingreso';

  @override
  Widget build(BuildContext context) {
    final amountColor = _isIngreso ? Colors.green : Colors.red;
    final amountPrefix = _isIngreso ? '+' : '-';

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: amountColor.withValues(alpha: 0.15),
          child: Icon(
            _isIngreso ? Icons.arrow_downward : Icons.arrow_upward,
            color: amountColor,
          ),
        ),
        title: Text(movimiento.title.toUpperCase()),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tipo: ${movimiento.type}'),
            if (movimiento.description.isNotEmpty) Text(movimiento.description),
            const SizedBox(height: 6),
            Row(
              children: [
                Text(
                  'Actualizada: ${movimiento.updatedAt.toLocal()}',
                  style: const TextStyle(fontSize: 12),
                ),
                const SizedBox(width: 8),
                if (movimiento.pendingSync)
                  const Chip(label: Text('Sync pendiente')),
              ],
            ),
          ],
        ),
        trailing: Text(
          '$amountPrefix\$${movimiento.monto.toStringAsFixed(2)}',
          style: TextStyle(fontWeight: FontWeight.bold, color: amountColor),
        ),
      ),
    );
  }
}

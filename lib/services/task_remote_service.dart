import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/gastos_model.dart';

class GastosRemoteService {
  final CollectionReference<Map<String, dynamic>> _movimientosRef =
      FirebaseFirestore.instance.collection('movimientos');

  Future<void> upsertMovimiento(GastosModel movimiento) async {
    if (movimiento.id == null) return;

    await _movimientosRef
        .doc(movimiento.id.toString())
        .set(movimiento.toFirestore());
  }

  Future<List<GastosModel>> fetchMovimientos() async {
    final snapshot = await _movimientosRef.get();
    final movimientos = <GastosModel>[];

    for (final doc in snapshot.docs) {
      final parsedId = int.tryParse(doc.id);
      if (parsedId == null) {
        // Skip manually-created Firestore docs that don't follow numeric local IDs.
        continue;
      }

      movimientos.add(GastosModel.fromFirestore(doc.data(), id: parsedId));
    }

    return movimientos;
  }
}

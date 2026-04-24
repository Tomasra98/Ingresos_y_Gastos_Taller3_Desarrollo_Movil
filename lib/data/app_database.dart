import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import '../models/gastos_model.dart';

part 'app_database.g.dart';

class Movimientos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get type => text()();
  RealColumn get monto => real()();
  TextColumn get description => text()();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get pendingSync => boolean().withDefault(const Constant(true))();
}

@DriftDatabase(tables: [Movimientos])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'finance_app_db',
      native: const DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
      ),
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.dart.js'),
      ),
    );
  }

  GastosModel _mapMovimientoToModel(Movimiento row) {
    return GastosModel(
      id: row.id,
      title: row.title,
      type: row.type,
      monto: row.monto,
      description: row.description,
      updatedAt: row.updatedAt,
      pendingSync: row.pendingSync,
    );
  }

  Stream<List<GastosModel>> watchMovimientos() {
    final query = select(movimientos)
      ..orderBy([(m) => OrderingTerm.desc(m.updatedAt)]);

    return query.watch().map(
      (rows) => rows.map(_mapMovimientoToModel).toList(),
    );
  }

  Future<GastosModel> insertMovimiento(GastosModel movimiento) async {
    final insertedId = await into(movimientos).insert(
      MovimientosCompanion.insert(
        title: movimiento.title,
        type: movimiento.type,
        monto: movimiento.monto,
        description: movimiento.description,
        updatedAt: movimiento.updatedAt,
        pendingSync: Value(movimiento.pendingSync),
      ),
    );

    return movimiento.copyWith(id: insertedId);
  }

  Future<List<GastosModel>> getPendingMovimientos() async {
    final rows = await (select(
      movimientos,
    )..where((m) => m.pendingSync.equals(true))).get();
    return rows.map(_mapMovimientoToModel).toList();
  }

  Future<void> markAsSynced(int id) async {
    await (update(movimientos)..where((m) => m.id.equals(id))).write(
      const MovimientosCompanion(pendingSync: Value(false)),
    );
  }

  Future<void> upsertFromRemote(GastosModel movimiento) async {
    if (movimiento.id == null) return;
    await into(movimientos).insertOnConflictUpdate(
      MovimientosCompanion(
        id: Value(movimiento.id!),
        title: Value(movimiento.title),
        type: Value(movimiento.type),
        monto: Value(movimiento.monto),
        description: Value(movimiento.description),
        updatedAt: Value(movimiento.updatedAt),
        pendingSync: const Value(false),
      ),
    );
  }
}

import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../data/app_database.dart';
import '../models/gastos_model.dart';
import 'task_remote_service.dart';

class GastosRepository {
  final AppDatabase localDb;
  final GastosRemoteService remoteService;

  GastosRepository({required this.localDb, required this.remoteService});

  void _logSyncError(String operation, Object error) {
    final projectId = Firebase.app().options.projectId;

    if (error is FirebaseException) {
      if (error.code == 'not-found') {
        debugPrint(
          'Firestore no esta inicializado en el proyecto "$projectId". '
          'Crea Firestore Database (modo Native) en Firebase Console. '
          'Operacion: $operation. Error: ${error.message}',
        );
        return;
      }

      if (error.code == 'permission-denied') {
        debugPrint(
          'Firestore rechazo permisos en "$projectId". '
          'Revisa reglas de seguridad. Operacion: $operation. '
          'Error: ${error.message}',
        );
        return;
      }

      debugPrint(
        'FirebaseException en "$projectId" durante $operation. '
        'Code: ${error.code}. Message: ${error.message}',
      );
      return;
    }

    debugPrint(
      'Error sincronizando en "$projectId" durante $operation: $error',
    );
  }

  Stream<List<GastosModel>> watchMovimientos() {
    return localDb.watchMovimientos();
  }

  Future<void> loadInitialData() async {
    await refreshFromRemote();
    await syncPendingMovimientos();
  }

  Future<void> addMovimiento({
    required String title,
    required String type,
    required double monto,
    required String description,
  }) async {
    final localMovimiento = GastosModel(
      title: title,
      type: type,
      monto: monto,
      description: description,
      updatedAt: DateTime.now(),
      pendingSync: true,
    );

    final insertedMovimiento = await localDb.insertMovimiento(localMovimiento);

    try {
      await remoteService.upsertMovimiento(insertedMovimiento);
      if (insertedMovimiento.id != null) {
        await localDb.markAsSynced(insertedMovimiento.id!);
      }
    } catch (e) {
      _logSyncError('addMovimiento', e);
    }
  }

  Future<void> refreshFromRemote() async {
    try {
      final remoteMovimientos = await remoteService.fetchMovimientos();

      for (final movimiento in remoteMovimientos) {
        await localDb.upsertFromRemote(movimiento);
      }
    } catch (e) {
      _logSyncError('refreshFromRemote', e);
    }
  }

  Future<void> syncPendingMovimientos() async {
    final pendingMovimientos = await localDb.getPendingMovimientos();

    for (final movimiento in pendingMovimientos) {
      try {
        await remoteService.upsertMovimiento(movimiento);
        if (movimiento.id != null) {
          await localDb.markAsSynced(movimiento.id!);
        }
      } catch (e) {
        _logSyncError('syncPendingMovimientos', e);
      }
    }
  }
}

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'data/app_database.dart';
import 'firebase_options.dart';
import 'pages/tasks_page.dart';
import 'services/task_remote_service.dart';
import 'services/task_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final database = AppDatabase();
  final remoteService = GastosRemoteService();
  final repository = GastosRepository(
    localDb: database,
    remoteService: remoteService,
  );

  runApp(MyApp(repository: repository));
}

class MyApp extends StatelessWidget {
  final GastosRepository repository;

  const MyApp({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ingresos y Gastos',
      home: GastosPage(repository: repository),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'services/hive_service.dart';
import 'services/sound_service.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Ambos locales son necesarios: IndexedStack renderiza todas las pestañas
  // al inicio; DateFormat('...', 'es') lanza si no se inicializó 'es'.
  await initializeDateFormatting('es_MX', null);
  await initializeDateFormatting('es', null);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Color(0xFFf0ebe0),
    systemNavigationBarIconBrightness: Brightness.dark,
  ));

  // Hive init: si falla (disco lleno, corrupción), mostramos pantalla de error
  // en lugar de crash invisible.
  try {
    await HiveService.init();
  } catch (e) {
    runApp(const _InitErrorApp());
    return;
  }

  final hive = HiveService();
  SoundService(); // initialize singleton

  // Migración no es crítica: si falla, los datos viejos quedan en el box 'expenses'
  // pero la app sigue funcionando con datos nuevos.
  try {
    await hive.migrateFromExpenses();
  } catch (_) {}

  runApp(GroveApp(hive: hive));
}

/// Pantalla mínima de error si Hive no puede iniciarse.
class _InitErrorApp extends StatelessWidget {
  const _InitErrorApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFFf0ebe0),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.eco_rounded, color: Color(0xFF3da666), size: 48),
                SizedBox(height: 16),
                Text(
                  'No se pudo iniciar Grove',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1a5c3a),
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Reinicia la app. Si el error persiste,\nlibera espacio en el dispositivo.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Color(0xFF4a7c59)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

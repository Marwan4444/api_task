import 'package:flutter/material.dart';
import 'core/di/main_di.dart';
import 'core/services/background_sync_service.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  initDI();
  await BackgroundSyncService.init();
  await BackgroundSyncService.registerPeriodicSync();
  runApp(const MyApp());
}

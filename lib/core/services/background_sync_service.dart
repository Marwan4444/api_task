import 'package:workmanager/workmanager.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../di/main_di.dart';
import 'database_helper.dart';
import '../../features/repos/data/sources/remote/repo_remote_data_source.dart';
import '../../features/repos/data/models/repo_model.dart';
import 'logs/log.dart';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    Log.info('Background Sync Task started: $taskName');
    try {
      // 1. Initialize DI inside the background isolate (runs in separate memory isolate)
      initDI();

      final remoteSource = getIt<RepoRemoteDataSource>();
      final dbHelper = getIt<DatabaseHelper>();

      // 2. Fetch page 1 (latest 10 repos) from network
      final remoteRepos = await remoteSource.getRepos(page: 1, limit: 10);

      // 3. Fetch all locally cached repos
      final localRepos = await dbHelper.getAllRepos();
      final localNames = localRepos.map((r) => r.name).toSet();

      // 4. Compare and identify new repositories not yet cached
      final List<RepoModel> newRepos = [];
      for (final repo in remoteRepos) {
        if (!localNames.contains(repo.name)) {
          newRepos.add(repo);
        }
      }

      if (newRepos.isNotEmpty) {
        Log.info('Found ${newRepos.length} new repositories in background sync');

        // Add them to the cache
        await dbHelper.insertRepos(newRepos);

        // Trigger local notification
        await BackgroundSyncService.showNotification(
          title: 'New Repositories Found!',
          body: 'Found ${newRepos.length} new repositories from Square: '
              '${newRepos.map((r) => r.name).join(", ")}',
        );
      } else {
        Log.info('No new repositories found in background sync');
      }

      return true;
    } catch (e) {
      Log.error('Background Sync failed: $e');
      return false;
    }
  });
}

class BackgroundSyncService {
  static const String _syncTaskName = 'com.api_task.repos_sync_task';
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  /// Initializes Workmanager and Flutter Local Notifications
  static Future<void> init() async {
    // 1. Setup Local Notifications
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initSettings =
        InitializationSettings(android: androidSettings);

    await _notificationsPlugin.initialize(settings: initSettings);

    // Request runtime permission for notifications on Android 13+
    final androidImplementation =
        _notificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (androidImplementation != null) {
      await androidImplementation.requestNotificationsPermission();
    }

    // 2. Initialize Workmanager with callback dispatcher
    await Workmanager().initialize(
      callbackDispatcher,
    );
  }

  /// Registers a periodic sync task running every 1 hour
  static Future<void> registerPeriodicSync() async {
    await Workmanager().registerPeriodicTask(
      'periodic-sync-task-id',
      _syncTaskName,
      frequency: const Duration(hours: 1),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      constraints: Constraints(
        networkType: NetworkType.connected, // only run when connected
      ),
    );
    Log.info('Periodic background sync registered (1 hour interval)');
  }

  /// Helper to trigger the local notification
  static Future<void> showNotification({
    required String title,
    required String body,
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'repos_sync_channel',
      'Repository Sync Notifications',
      channelDescription: 'Notifications shown when new repositories are found',
      importance: Importance.max,
      priority: Priority.high,
    );

    const NotificationDetails notificationDetails =
        NotificationDetails(android: androidDetails);

    await _notificationsPlugin.show(
      id: 0,
      title: title,
      body: body,
      notificationDetails: notificationDetails,
    );
  }
}

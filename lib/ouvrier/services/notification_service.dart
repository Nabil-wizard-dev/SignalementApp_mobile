import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    // TODO: Initialiser les notifications locales
  }

  Future<void> showNotification(String title, String body) async {
    // TODO: Afficher une notification locale
  }
}

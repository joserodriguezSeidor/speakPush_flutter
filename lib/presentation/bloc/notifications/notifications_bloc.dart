import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:speakpush_flutter/firebase_options.dart';
import 'dart:io' show Platform;

part 'notifications_event.dart';
part 'notifications_state.dart';




Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();

  print('Handling a background message ${message.messageId}');
}

class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  NotificationsBloc() : super(NotificationsState()) {
    on<NotificationsStatusChanged>(_notificationsStatusChanged);

    // Verificar estado de las notificaciones
    _initialStatusCheck();

    // Listener para notificaciones en Foreground
    _onForegroundMessage();

    _listenTokenRefresh();
  }

  static Future<void> initializeFCM() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  void _notificationsStatusChanged(
    NotificationsStatusChanged event,
    Emitter<NotificationsState> emit,
  ) {
    emit(state.copyWith(status: event.status));
    _getFCMToken();
  }

  void _initialStatusCheck() async {
    final settings = await messaging.getNotificationSettings();
    add(NotificationsStatusChanged(settings.authorizationStatus));
  }

  // void _getFCMToken() async {
  //   // final settings = await messaging.getNotificationSettings();
  //   if (state.status != AuthorizationStatus.authorized) return;

  //   final token = await messaging.getToken();
  //   print(token);
  // }

  void _getFCMToken() async {
  if (state.status != AuthorizationStatus.authorized &&
      state.status != AuthorizationStatus.provisional) {
    return;
  }

  // iOS: espera a que haya APNs token antes de pedir FCM token (evita apns-token-not-set)
  if (Platform.isIOS) {
    String? apnsToken;
    for (var i = 0; i < 10; i++) {
      apnsToken = await messaging.getAPNSToken();
      if (apnsToken != null) break;
      await Future.delayed(const Duration(milliseconds: 300));
    }
    // Si sigue siendo null, no petamos: simplemente lo reintentaremos más tarde
    if (apnsToken == null) {
      print('APNs token aún no disponible. Reintentaremos luego.');
      return;
    }
  }

  final token = await messaging.getToken();
  print('FCM token: $token');
}


  void _handleRemoteMessage(RemoteMessage message) {
    print('Got a message');
    print('Message data: ${message.data}');

    if (message.notification == null) return;

    print('Message also contained a notification: ${message.notification}');
  }

  void _onForegroundMessage() {
    FirebaseMessaging.onMessage.listen(_handleRemoteMessage);
  }

  void _listenTokenRefresh() {
  messaging.onTokenRefresh.listen((token) {
    print('FCM token refreshed: $token');
  });
}


  void requestPermissions() async {
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false, // En iOS, criticalAlert requiere entitlement especial (Apple lo concede por solicitud).
      provisional: false,
      sound: true,
    );

    add(NotificationsStatusChanged(settings.authorizationStatus));
  }
}

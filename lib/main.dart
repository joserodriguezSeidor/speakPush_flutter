import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:speakpush_flutter/config/router/app_router.dart';
import 'package:speakpush_flutter/config/theme/app_theme.dart';
import 'package:speakpush_flutter/presentation/bloc/notifications/notifications_bloc.dart';
import 'package:speakpush_flutter/tts/tts_service.dart';

final _tts = TtsService();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // Foreground messages -> leer en voz alta
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    final text = message.notification?.body;
    if (text == null || text.trim().isEmpty) return;

    _tts.speak(text);
  });

  await NotificationsBloc.initializeFCM();
  runApp(
    MultiBlocProvider(
      providers: [BlocProvider(create: (_) => NotificationsBloc())],
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
      theme: AppTheme().getTheme(),
    );
  }
}

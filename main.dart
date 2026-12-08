import 'package:letsplay/firebase_options.dart';
import 'package:letsplay/services/navigator_key.dart';
import 'package:letsplay/services/notification_service.dart';
import 'package:letsplay/theme/dark_maode.dart';
import 'package:letsplay/theme/light_mode.dart';
import 'package:letsplay/theme/theme_mode.dart';
import 'package:letsplay/widgets/connection.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();


  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );


  await GoogleSignIn.instance.initialize(
    serverClientId:
        '33224496038-sgs78vbfngjerj04vla1i9bhrppae59d.apps.googleusercontent.com',
  );

  await NotificationService().initialize();

  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {

     final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'LetsPlay',
      builder: BotToastInit(),
      navigatorObservers: [BotToastNavigatorObserver()],
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      darkTheme: darkMode,
      theme: lightMode,
      themeMode: themeProvider.themeMode,
      home: ConnectionCheckScreen(),
    );
  }
}


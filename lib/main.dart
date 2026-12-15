import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'l10n/app_localizations.dart';
import 'providers/bluetooth_provider.dart';
import 'providers/locale_provider.dart';
import 'screens/home_screen.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.init();
  runApp(const RealMeshApp());
}

class RealMeshApp extends StatelessWidget {
  const RealMeshApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) {
          final locale = LocaleProvider();
          NotificationService.instance.locale = () => locale.locale;
          return locale;
        }),
        ChangeNotifierProvider(create: (_) {
          final provider = BluetoothProvider();
          provider.onNewMessage = NotificationService.instance.onMessage;
          provider.onKeyEvent = NotificationService.instance.onKeyEvent;
          provider.onNameTaken = NotificationService.instance.onNameTaken;
          provider.onRouteBack = NotificationService.instance.onRouteBack;
          provider.onNewWaypoint = NotificationService.instance.onWaypoint;
          return provider;
        }),
      ],
      child: Consumer<LocaleProvider>(
        builder: (context, localeProvider, child) {
          return MaterialApp(
            title: 'RealMesh',
            debugShowCheckedModeBanner: false,
            locale: localeProvider.locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('en', ''), // English
              Locale('sr', ''), // Serbian
            ],
            theme: ThemeData(
              primarySwatch: Colors.blue,
              useMaterial3: true,
              appBarTheme: const AppBarTheme(
                centerTitle: true,
                elevation: 0,
              ),
            ),
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}

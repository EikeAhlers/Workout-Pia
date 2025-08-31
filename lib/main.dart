import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/theme/app_colors.dart';
import 'core/theme/app_text_styles.dart';
import 'core/di/injection_container.dart' as di;
import 'core/services/settings_service.dart';
import 'presentation/pages/main/main_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize dependencies
  await di.init();

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late SettingsService _settingsService;
  bool _darkModeEnabled = false;

  @override
  void initState() {
    super.initState();
    _initSettings();
  }

  void _initSettings() async {
    _settingsService = SettingsService();
    await _settingsService.initialize();
    setState(() {
      _darkModeEnabled = _settingsService.darkModeEnabled;
    });

    // Add listener for settings changes
    _settingsService.addSettingsListener(() {
      setState(() {
        _darkModeEnabled = _settingsService.darkModeEnabled;
        print('Dark mode enabled: $_darkModeEnabled'); // Added print statement
      });
    });
  }

    @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FreeFitness - 7 Minuten Training',
      themeMode: _darkModeEnabled ? ThemeMode.dark : ThemeMode.light, // Use ThemeMode
      theme: ThemeData(
        primarySwatch: Colors.blue,
        primaryColor: AppColors.primary,
        scaffoldBackgroundColor: AppColors.background,
        fontFamily: 'NotoSansKR',
        textTheme: TextTheme(
          displayLarge: AppTextStyles.headline1,
          displayMedium: AppTextStyles.headline2,
          displaySmall: AppTextStyles.headline3,
          bodyLarge: AppTextStyles.body1,
          bodyMedium: AppTextStyles.body2,
          bodySmall: AppTextStyles.caption,
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        primarySwatch: Colors.blue,
        primaryColor: AppColors.primary,
        scaffoldBackgroundColor: AppColors.darkBackground,
        fontFamily: 'NotoSansKR',
        textTheme: TextTheme(
          displayLarge:
              AppTextStyles.headline1.copyWith(color: AppColors.darkTextPrimary),
          displayMedium:
              AppTextStyles.headline2.copyWith(color: AppColors.darkTextPrimary),
          displaySmall:
              AppTextStyles.headline3.copyWith(color: AppColors.darkTextPrimary),
          bodyLarge:
              AppTextStyles.body1.copyWith(color: AppColors.darkTextPrimary),
          bodyMedium:
              AppTextStyles.body2.copyWith(color: AppColors.darkTextSecondary),
          bodySmall:
              AppTextStyles.caption.copyWith(color: AppColors.darkTextTertiary),
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.dark,
          surface: AppColors.darkSurface,
          surfaceContainerHighest: AppColors.darkSurfaceVariant,
        ),
        useMaterial3: true,
      ),
      home: const MainPage(),
    );
  }
}


import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'config/theme.dart';
import 'providers/locale_provider.dart';
import 'services/api_service.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final localeProvider = await LocaleProvider.create();
  runApp(TaiwanBuoysApp(localeProvider: localeProvider));
}

class TaiwanBuoysApp extends StatelessWidget {
  final LocaleProvider localeProvider;

  const TaiwanBuoysApp({super.key, required this.localeProvider});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: localeProvider),
        Provider(create: (_) => ApiService()),
      ],
      child: Consumer<LocaleProvider>(
        builder: (context, locale, _) {
          return MaterialApp(
            title: 'Taiwan Buoys',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
              textTheme: GoogleFonts.cairoTextTheme(),
              scaffoldBackgroundColor: AppColors.background,
            ),
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}

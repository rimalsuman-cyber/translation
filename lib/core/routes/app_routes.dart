import 'package:flutter/material.dart';

import '../../screens/about/about_screen.dart';
import '../../screens/conversation/conversation_screen.dart';
import '../../screens/favorites/favorites_screen.dart';
import '../../screens/history/history_screen.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/ocr/ocr_screen.dart';
import '../../screens/settings/settings_screen.dart';
import '../../screens/splash/splash_screen.dart';
import '../../screens/translate/translate_screen.dart';
import '../../widgets/premium_page_route.dart';

class AppRoutes {
  const AppRoutes._();

  static const splash = '/';
  static const home = '/home';
  static const translate = '/translate';
  static const conversation = '/conversation';
  static const history = '/history';
  static const favorites = '/favorites';
  static const ocr = '/ocr';
  static const settings = '/settings';
  static const about = '/about';

  static Map<String, WidgetBuilder> get routes {
    return {
      splash: (_) => const SplashScreen(),
      home: (_) => const HomeScreen(),
      translate: (_) => const TranslateScreen(),
      conversation: (_) => const ConversationScreen(),
      history: (_) => const HistoryScreen(),
      favorites: (_) => const FavoritesScreen(),
      ocr: (_) => const OcrScreen(),
      settings: (_) => const SettingsScreen(),
      about: (_) => const AboutScreen(),
    };
  }

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final builder = routes[settings.name];
    if (builder == null) {
      return null;
    }
    return PremiumPageRoute(
      settings: settings,
      child: Builder(builder: builder),
    );
  }
}

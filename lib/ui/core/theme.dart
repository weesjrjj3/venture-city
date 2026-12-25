import 'package:material_ui/material_ui.dart';

class CityPalette {
  const CityPalette({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.primary,
    required this.secondary,
    required this.bgTop,
    required this.bgBottom,
    required this.cost,
  });

  final String id;
  final String nameEn;
  final String nameAr;
  final Color primary;
  final Color secondary;
  final Color bgTop;
  final Color bgBottom;
  final int cost;
}

class VentureTheme {
  static const Color bgTop = Color(0xFFE6F4F7);
  static const Color bgBottom = Color(0xFFFBF8F1);
  static const Color primary = Color(0xFF0F766E);
  static const Color primaryBright = Color(0xFF14B8A6);
  static const Color amber = Color(0xFFF59E0B);
  static const Color amberSoft = Color(0xFFFEF3C7);
  static const Color coral = Color(0xFFEF4444);
  static const Color coralSoft = Color(0xFFFEE2E2);
  static const Color success = Color(0xFF16A34A);
  static const Color successSoft = Color(0xFFDCFCE7);
  static const Color ink = Color(0xFF0F172A);
  static const Color inkMuted = Color(0xFF475569);
  static const Color card = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE2E8F0);

  static const List<CityPalette> palettes = [
    CityPalette(
      id: 'ocean',
      nameEn: 'Ocean Daylight',
      nameAr: 'نسيم البحر',
      primary: Color(0xFF0F766E),
      secondary: Color(0xFF0E7490),
      bgTop: Color(0xFFE6F4F7),
      bgBottom: Color(0xFFFBF8F1),
      cost: 0,
    ),
    CityPalette(
      id: 'sunset',
      nameEn: 'Sunset Harbor',
      nameAr: 'ميناء الغروب',
      primary: Color(0xFFEA580C),
      secondary: Color(0xFFBE185D),
      bgTop: Color(0xFFFFEDD5),
      bgBottom: Color(0xFFFFFBF5),
      cost: 120,
    ),
    CityPalette(
      id: 'royal',
      nameEn: 'Royal Oasis',
      nameAr: 'الواحة الملكية',
      primary: Color(0xFF4338CA),
      secondary: Color(0xFF7C3AED),
      bgTop: Color(0xFFE0E7FF),
      bgBottom: Color(0xFFF8FAFC),
      cost: 180,
    ),
  ];

  static CityPalette paletteById(String id) {
    return palettes.firstWhere(
      (p) => p.id == id,
      orElse: () => palettes.first,
    );
  }

  static ThemeData light({String themeId = 'ocean'}) {
    final p = paletteById(themeId);
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: p.bgBottom,
      colorScheme: ColorScheme.fromSeed(
        seedColor: p.primary,
        primary: p.primary,
        secondary: amber,
        surface: card,
      ),
      fontFamily: 'Segoe UI',
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: ink,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: border),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: p.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: p.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}

IconData resolveCityIcon(String key) {
  switch (key) {
    case 'badge':
      return Icons.badge_rounded;
    case 'school':
      return Icons.school_rounded;
    case 'groups':
      return Icons.groups_rounded;
    case 'local_hospital':
      return Icons.local_hospital_rounded;
    case 'map':
      return Icons.map_rounded;
    case 'schedule':
      return Icons.schedule_rounded;
    case 'shopping_cart':
      return Icons.shopping_cart_rounded;
    case 'work':
      return Icons.work_rounded;
    case 'home':
      return Icons.home_rounded;
    case 'sports_esports':
      return Icons.sports_esports_rounded;
    case 'support_agent':
      return Icons.support_agent_rounded;
    case 'point_of_sale':
      return Icons.point_of_sale_rounded;
    case 'build':
      return Icons.build_rounded;
    case 'checkroom':
      return Icons.checkroom_rounded;
    case 'restaurant':
      return Icons.restaurant_rounded;
    case 'cleaning_services':
      return Icons.cleaning_services_rounded;
    case 'menu_book':
      return Icons.menu_book_rounded;
    case 'book':
      return Icons.book_rounded;
    case 'edit':
      return Icons.edit_rounded;
    case 'translate':
      return Icons.translate_rounded;
    case 'local_pizza':
      return Icons.local_pizza_rounded;
    case 'umbrella':
      return Icons.umbrella_rounded;
    case 'thermostat':
      return Icons.thermostat_rounded;
    case 'psychology_alt':
      return Icons.psychology_alt_rounded;
    case 'sick':
      return Icons.sick_rounded;
    case 'account_balance':
      return Icons.account_balance_rounded;
    case 'local_pharmacy':
      return Icons.local_pharmacy_rounded;
    case 'local_cafe':
      return Icons.local_cafe_rounded;
    case 'park':
      return Icons.park_rounded;
    case 'my_location':
      return Icons.my_location_rounded;
    case 'local_library':
      return Icons.local_library_rounded;
    case 'local_post_office':
      return Icons.local_post_office_rounded;
    case 'bakery_dining':
      return Icons.bakery_dining_rounded;
    case 'eco':
      return Icons.eco_rounded;
    case 'local_drink':
      return Icons.local_drink_rounded;
    case 'egg':
      return Icons.egg_rounded;
    case 'headphones':
      return Icons.headphones_rounded;
    case 'cake':
      return Icons.cake_rounded;
    case 'alarm':
      return Icons.alarm_rounded;
    case 'clean_hands':
      return Icons.clean_hands_rounded;
    case 'free_breakfast':
      return Icons.free_breakfast_rounded;
    case 'directions_walk':
      return Icons.directions_walk_rounded;
    case 'music_note':
      return Icons.music_note_rounded;
    case 'forum':
      return Icons.forum_rounded;
    case 'sports_soccer':
      return Icons.sports_soccer_rounded;
    default:
      return Icons.location_city_rounded;
  }
}

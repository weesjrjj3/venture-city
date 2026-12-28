import 'package:material_ui/material_ui.dart';
import 'data/repositories/curriculum_repository.dart';
import 'data/repositories/player_repository.dart';
import 'data/services/notification_service.dart';
import 'data/services/speech_recognition_service.dart';
import 'data/services/speech_service.dart';
import 'domain/models/city_unit.dart';
import 'ui/core/theme.dart';
import 'ui/core/widgets/character_avatar.dart';
import 'ui/features/arena/views/boss_arena_view.dart';
import 'ui/features/city_map/view_models/city_map_view_model.dart';
import 'ui/features/city_map/views/city_map_view.dart';
import 'ui/features/grammar_lab/views/grammar_lab_view.dart';
import 'ui/features/id_office/views/id_office_view.dart';
import 'ui/features/missions/views/clinic_and_town_views.dart';
import 'ui/features/missions/views/quick_mix_view.dart';
import 'ui/features/missions/views/routine_and_club_views.dart';
import 'ui/features/missions/views/school_and_family_views.dart';
import 'ui/features/missions/views/station_and_market_views.dart';
import 'ui/features/profile/views/profile_view.dart';
import 'ui/features/story_roleplay/views/story_roleplay_view.dart';
import 'ui/features/vocab_deck/views/vocab_deck_view.dart';
import 'ui/features/work_mall/views/work_mall_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(VentureCityApp(
    curriculumRepository: CurriculumRepository(),
    playerRepository: PlayerRepository(),
    speechService: SpeechService(),
    notificationService: NotificationService(),
    speechRecService: SpeechRecognitionService(),
  ));
}

class VentureCityApp extends StatelessWidget {
  const VentureCityApp({
    super.key,
    required this.curriculumRepository,
    required this.playerRepository,
    required this.speechService,
    this.notificationService,
    this.speechRecService,
  });

  final CurriculumRepository curriculumRepository;
  final PlayerRepository playerRepository;
  final SpeechService speechService;
  final NotificationService? notificationService;
  final SpeechRecognitionService? speechRecService;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: playerRepository,
      builder: (context, _) {
        return MaterialApp(
          title: 'Venture City',
          debugShowCheckedModeBanner: false,
          theme: VentureTheme.light(themeId: playerRepository.profile.selectedTheme),
          home: VentureHomeShell(
            curriculumRepository: curriculumRepository,
            playerRepository: playerRepository,
            speechService: speechService,
            notificationService: notificationService ?? NotificationService(),
            speechRecService: speechRecService ?? SpeechRecognitionService(),
          ),
        );
      },
    );
  }
}

class VentureHomeShell extends StatefulWidget {
  const VentureHomeShell({
    super.key,
    required this.curriculumRepository,
    required this.playerRepository,
    required this.speechService,
    required this.notificationService,
    required this.speechRecService,
  });

  final CurriculumRepository curriculumRepository;
  final PlayerRepository playerRepository;
  final SpeechService speechService;
  final NotificationService notificationService;
  final SpeechRecognitionService speechRecService;

  @override
  State<VentureHomeShell> createState() => _VentureHomeShellState();
}

class _VentureHomeShellState extends State<VentureHomeShell> {
  late final CityMapViewModel _cityVm;
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _cityVm = CityMapViewModel(curriculumRepository: widget.curriculumRepository);
    _cityVm.load();
    widget.playerRepository.load();
  }

  @override
  void dispose() {
    _cityVm.dispose();
    super.dispose();
  }

  void _openUnit(CityUnit unit) {
    final destination = switch (unit.id) {
      1 => IdOfficeView(
          curriculumRepository: widget.curriculumRepository,
          playerRepository: widget.playerRepository,
          speechService: widget.speechService,
        ),
      2 => Unit2SchoolView(
          curriculumRepository: widget.curriculumRepository,
          playerRepository: widget.playerRepository,
          speechService: widget.speechService,
        ),
      3 => Unit3FamilyView(
          curriculumRepository: widget.curriculumRepository,
          playerRepository: widget.playerRepository,
          speechService: widget.speechService,
        ),
      4 => Unit4ClinicView(
          curriculumRepository: widget.curriculumRepository,
          playerRepository: widget.playerRepository,
          speechService: widget.speechService,
        ),
      5 => Unit5TownView(
          curriculumRepository: widget.curriculumRepository,
          playerRepository: widget.playerRepository,
          speechService: widget.speechService,
        ),
      6 => Unit6TimeView(
          curriculumRepository: widget.curriculumRepository,
          playerRepository: widget.playerRepository,
          speechService: widget.speechService,
        ),
      7 => Unit7ShoppingView(
          curriculumRepository: widget.curriculumRepository,
          playerRepository: widget.playerRepository,
          speechService: widget.speechService,
        ),
      8 => WorkMallView(
          curriculumRepository: widget.curriculumRepository,
          playerRepository: widget.playerRepository,
          speechService: widget.speechService,
        ),
      9 => Unit9DailyLivingView(
          curriculumRepository: widget.curriculumRepository,
          playerRepository: widget.playerRepository,
          speechService: widget.speechService,
        ),
      _ => Unit10ClubView(
          curriculumRepository: widget.curriculumRepository,
          playerRepository: widget.playerRepository,
          speechService: widget.speechService,
        ),
    };
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => destination),
    );
  }

  Future<void> _openGrammarLabForUnitId(int unitId) async {
    final unit = _cityVm.units.where((u) => u.id == unitId).firstOrNull;
    final lesson = await widget.curriculumRepository.loadGrammarLessonForUnit(unitId);
    if (!mounted || lesson == null) return;
    final accent = unit != null ? Color(unit.colorValue) : VentureTheme.primary;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GrammarLabView(
          lesson: lesson,
          accentColor: accent,
          playerRepository: widget.playerRepository,
          speechService: widget.speechService,
          onStartSimulation: unit != null ? () => _openUnit(unit) : null,
        ),
      ),
    );
  }

  void _openQuickMix() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QuickMixView(
          curriculumRepository: widget.curriculumRepository,
          playerRepository: widget.playerRepository,
          speechService: widget.speechService,
        ),
      ),
    );
  }

  Future<void> _openStoryForUnitId(int unitId) async {
    final unit = _cityVm.units.where((u) => u.id == unitId).firstOrNull;
    final story = await widget.curriculumRepository.loadStoryForUnit(unitId);
    if (!mounted || story == null) return;
    final accent = unit != null ? Color(unit.colorValue) : VentureTheme.primary;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StoryRoleplayView(
          story: story,
          accentColor: accent,
          playerRepository: widget.playerRepository,
          speechService: widget.speechService,
          speechRecService: widget.speechRecService,
        ),
      ),
    );
  }

  void _openBossArena() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BossArenaView(
          curriculumRepository: widget.curriculumRepository,
          playerRepository: widget.playerRepository,
          speechService: widget.speechService,
        ),
      ),
    );
  }

  void _openUnit1ById() {
    final u1 = _cityVm.units.where((u) => u.id == 1).firstOrNull;
    if (u1 != null) _openUnit(u1);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_cityVm, widget.playerRepository]),
      builder: (context, _) {
        final profile = widget.playerRepository.profile;
        final showAr = profile.showArabicHelp;
        final palette = VentureTheme.paletteById(profile.selectedTheme);

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 16,
            title: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: palette.primary,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(Icons.location_city_rounded, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 8),
                const Flexible(
                  child: Text(
                    'Venture City',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: VentureTheme.ink),
                  ),
                ),
              ],
            ),
            actions: [
              StatPill(
                icon: Icons.bolt_rounded,
                value: '${profile.xp}',
                color: const Color(0xFFB45309),
                background: VentureTheme.amberSoft,
              ),
              const SizedBox(width: 6),
              StatPill(
                icon: Icons.monetization_on_rounded,
                value: '${profile.coins}',
                color: palette.primary,
              ),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: ActionChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    showAr ? 'ع ✓' : 'EN',
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                  ),
                  onPressed: widget.playerRepository.toggleArabicHelp,
                ),
              ),
            ],
          ),
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [palette.bgTop, palette.bgBottom],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: _cityVm.isLoading
                ? const Center(child: CircularProgressIndicator())
                : _cityVm.error != null
                    ? Center(child: Text('Failed to load city: ${_cityVm.error}'))
                    : Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 640),
                          child: IndexedStack(
                            index: _tabIndex,
                            children: [
                              CityMapView(
                                units: _cityVm.units,
                                playerRepo: widget.playerRepository,
                                speechService: widget.speechService,
                                onOpenUnit: _openUnit,
                                onOpenGrammarLab: (u) => _openGrammarLabForUnitId(u.id),
                                onOpenStoryRoleplay: (u) => _openStoryForUnitId(u.id),
                                onOpenBossArena: _openBossArena,
                                onOpenQuickMix: _openQuickMix,
                              ),
                              VocabDeckView(
                                vocab: _cityVm.vocab,
                                grammarRules: _cityVm.grammarRules,
                                playerRepo: widget.playerRepository,
                                speechService: widget.speechService,
                                onOpenGrammarUnit: _openGrammarLabForUnitId,
                              ),
                              ProfileView(
                                playerRepo: widget.playerRepository,
                                speechService: widget.speechService,
                                notificationService: widget.notificationService,
                                onStartUnit1: _openUnit1ById,
                              ),
                            ],
                          ),
                        ),
                      ),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tabIndex,
            onDestinationSelected: (i) => setState(() => _tabIndex = i),
            backgroundColor: Colors.white,
            indicatorColor: palette.primary.withValues(alpha: 0.14),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.map_outlined),
                selectedIcon: Icon(Icons.map_rounded, color: palette.primary),
                label: showAr ? 'المدينة' : 'City',
              ),
              NavigationDestination(
                icon: const Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book_rounded, color: palette.primary),
                label: showAr ? 'الدراسة' : 'Study',
              ),
              NavigationDestination(
                icon: const Icon(Icons.badge_outlined),
                selectedIcon: Icon(Icons.badge_rounded, color: palette.primary),
                label: showAr ? 'الهوية' : 'ID Wallet',
              ),
            ],
          ),
        );
      },
    );
  }
}

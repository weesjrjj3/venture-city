import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../data/repositories/curriculum_repository.dart';
import '../../../../data/repositories/player_repository.dart';
import '../../../../data/services/speech_service.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/analog_clock.dart';
import '../../../core/widgets/mission_complete_card.dart';
import '../../../core/widgets/speak_button.dart';

class Unit6TimeView extends StatefulWidget {
  const Unit6TimeView({
    super.key,
    required this.curriculumRepository,
    required this.playerRepository,
    required this.speechService,
  });

  final CurriculumRepository curriculumRepository;
  final PlayerRepository playerRepository;
  final SpeechService speechService;

  @override
  State<Unit6TimeView> createState() => _Unit6TimeViewState();
}

class _Unit6TimeViewState extends State<Unit6TimeView> {
  Map<String, dynamic>? _data;
  int _index = 0;
  int? _picked;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    widget.curriculumRepository.loadAllUnitsMissions().then((all) {
      if (!mounted) return;
      setState(() => _data = all['unit6'] as Map<String, dynamic>);
    });
  }

  Future<void> _next() async {
    final list = _data!['challenges'] as List<dynamic>;
    if (_index + 1 < list.length) {
      setState(() {
        _index++;
        _picked = null;
      });
    } else {
      await widget.playerRepository.completeUnitGeneric(
        unitId: 6,
        xpReward: 160,
        coinReward: 65,
        badgeName: 'Time Keeper',
      );
      if (!mounted) return;
      setState(() => _done = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFFD97706);
    return ListenableBuilder(
      listenable: widget.playerRepository,
      builder: (context, _) {
        final showAr = widget.playerRepository.profile.showArabicHelp;
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Central Station', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                Text(
                  showAr ? 'الوحدة 6 • الوقت والمواعيد' : 'Unit 6 • Time',
                  style: const TextStyle(fontSize: 12, color: VentureTheme.inkMuted),
                ),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: ActionChip(
                  label: Text(showAr ? 'ع ✓' : 'EN', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                  onPressed: widget.playerRepository.toggleArabicHelp,
                ),
              ),
            ],
          ),
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFFFFBEB), VentureTheme.bgBottom],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: _data == null
                ? const Center(child: CircularProgressIndicator())
                : Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 620),
                      child: _done
                          ? MissionCompleteView(
                              emoji: '⏰',
                              titleEn: 'Right on Time!',
                              subtitleEn: 'You caught the bus and mastered at / on!',
                              subtitleAr: 'لحقت بالحافلة وأتقنت قراءة الوقت وحروف الجر!',
                              xpReward: 160,
                              coinReward: 65,
                              badgeName: 'Time Keeper',
                              accentColor: accent,
                              showArabic: showAr,
                              onDone: () => Navigator.of(context).pop(),
                            )
                          : _buildClockChallenge(showAr, accent),
                    ),
                  ),
          ),
        );
      },
    );
  }

  Widget _buildClockChallenge(bool showAr, Color accent) {
    final list = (_data!['challenges'] as List<dynamic>).cast<Map<String, dynamic>>();
    final c = list[_index];
    final opts = (c['options'] as List<dynamic>).cast<String>();
    final correct = c['correctIndex'] as int;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Center(
          child: AnalogClockWidget(
            hour: c['hour'] as int,
            minute: c['minute'] as int,
            accent: accent,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: VentureTheme.border),
          ),
          child: Column(
            children: [
              Text(c['promptEn'] as String, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              if (showAr) Text(c['promptAr'] as String, style: const TextStyle(fontSize: 13, color: VentureTheme.inkMuted)),
              const SizedBox(height: 10),
              SpeakButton(text: c['promptEn'] as String, speechService: widget.speechService, label: 'Listen', color: accent),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ...List.generate(opts.length, (i) {
          final isPicked = _picked == i;
          final isRight = i == correct;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: !isPicked ? Colors.white : (isRight ? VentureTheme.successSoft : VentureTheme.coralSoft),
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  HapticFeedback.lightImpact();
                  setState(() => _picked = i);
                },
                child: Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: !isPicked ? VentureTheme.border : (isRight ? VentureTheme.success : VentureTheme.coral),
                      width: isPicked ? 2 : 1,
                    ),
                  ),
                  child: Text(opts[i], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                ),
              ),
            ),
          );
        }),
        if (_picked == correct) ...[
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: _next,
            style: ElevatedButton.styleFrom(backgroundColor: accent),
            icon: const Icon(Icons.arrow_forward_rounded),
            label: Text(_index + 1 < list.length ? 'Next Clock' : 'Catch the Bus!'),
          ),
        ],
      ],
    );
  }
}

class Unit7ShoppingView extends StatefulWidget {
  const Unit7ShoppingView({
    super.key,
    required this.curriculumRepository,
    required this.playerRepository,
    required this.speechService,
  });

  final CurriculumRepository curriculumRepository;
  final PlayerRepository playerRepository;
  final SpeechService speechService;

  @override
  State<Unit7ShoppingView> createState() => _Unit7ShoppingViewState();
}

class _Unit7ShoppingViewState extends State<Unit7ShoppingView> {
  Map<String, dynamic>? _data;
  final Set<String> _cart = {};
  String? _statusMsg;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    widget.curriculumRepository.loadAllUnitsMissions().then((all) {
      if (!mounted) return;
      setState(() => _data = all['unit7'] as Map<String, dynamic>);
    });
  }

  int _totalPrice() {
    final items = (_data!['items'] as List<dynamic>).cast<Map<String, dynamic>>();
    var total = 0;
    for (final it in items) {
      if (_cart.contains(it['id'])) {
        total += it['price'] as int;
      }
    }
    return total;
  }

  Future<void> _checkout() async {
    final goal = (_data!['goalItems'] as List<dynamic>).cast<String>();
    final budget = _data!['budget'] as int;
    final total = _totalPrice();
    HapticFeedback.mediumImpact();

    if (!goal.every(_cart.contains)) {
      setState(() => _statusMsg = 'You are still missing items from your shopping list!');
      return;
    }
    if (total > budget) {
      setState(() => _statusMsg = 'Oops! \$$total is over your \$$budget budget. Remove an extra item!');
      return;
    }
    await widget.playerRepository.completeUnitGeneric(
      unitId: 7,
      xpReward: 180,
      coinReward: 75,
      badgeName: 'Smart Shopper',
      bonusCoins: budget - total,
    );
    if (!mounted) return;
    setState(() => _done = true);
  }

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFF16A34A);
    return ListenableBuilder(
      listenable: widget.playerRepository,
      builder: (context, _) {
        final showAr = widget.playerRepository.profile.showArabicHelp;
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Fresh Market', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                Text(
                  showAr ? 'الوحدة 7 • التسوق والميزانية' : 'Unit 7 • Shopping',
                  style: const TextStyle(fontSize: 12, color: VentureTheme.inkMuted),
                ),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: ActionChip(
                  label: Text(showAr ? 'ع ✓' : 'EN', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                  onPressed: widget.playerRepository.toggleArabicHelp,
                ),
              ),
            ],
          ),
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFF0FDF4), VentureTheme.bgBottom],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: _data == null
                ? const Center(child: CircularProgressIndicator())
                : Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 620),
                      child: _done
                          ? MissionCompleteView(
                              emoji: '🛒',
                              titleEn: 'Checkout Complete!',
                              subtitleEn: 'Smart shopping! You stayed under \$25 and earned your change as bonus coins!',
                              subtitleAr: 'تسوق ذكي! بقيت ضمن الميزانية وأخذت الباقي كعملات إضافية!',
                              xpReward: 180,
                              coinReward: 75 + ((_data!['budget'] as int) - _totalPrice()),
                              badgeName: 'Smart Shopper',
                              accentColor: accent,
                              showArabic: showAr,
                              onDone: () => Navigator.of(context).pop(),
                            )
                          : _buildMarket(showAr, accent),
                    ),
                  ),
          ),
        );
      },
    );
  }

  Widget _buildMarket(bool showAr, Color accent) {
    final items = (_data!['items'] as List<dynamic>).cast<Map<String, dynamic>>();
    final budget = _data!['budget'] as int;
    final total = _totalPrice();
    final over = total > budget;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: over ? VentureTheme.coral : accent.withValues(alpha: 0.4), width: 2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      showAr ? 'القائمة: تفاح، حليب، خبز، بيض' : 'List: Apples, Milk, Bread, Eggs',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                  ),
                  Text(
                    '\$$total / \$$budget',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: over ? VentureTheme.coral : accent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: (total / budget).clamp(0.0, 1.0),
                minHeight: 8,
                borderRadius: BorderRadius.circular(10),
                backgroundColor: const Color(0xFFDCFCE7),
                valueColor: AlwaysStoppedAnimation(over ? VentureTheme.coral : accent),
              ),
            ],
          ),
        ),
        if (_statusMsg != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: VentureTheme.amberSoft, borderRadius: BorderRadius.circular(14)),
            child: Text(_statusMsg!, style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.38,
          children: items.map((it) {
            final id = it['id'] as String;
            final inCart = _cart.contains(id);
            return Material(
              color: inCart ? VentureTheme.successSoft : Colors.white,
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  HapticFeedback.lightImpact();
                  widget.speechService.speak('How much is the ${it['en']}? It is ${it['price']} dollars.');
                  setState(() {
                    _statusMsg = null;
                    if (inCart) {
                      _cart.remove(id);
                    } else {
                      _cart.add(id);
                    }
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: inCart ? accent : VentureTheme.border,
                      width: inCart ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Icon(resolveCityIcon(it['icon'] as String), color: accent, size: 24),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: VentureTheme.amberSoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text('\$${it['price']}', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF92400E), fontSize: 12)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(it['en'] as String, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                      if (showAr) Text(it['ar'] as String, style: const TextStyle(fontSize: 11, color: VentureTheme.inkMuted)),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _checkout,
            style: ElevatedButton.styleFrom(backgroundColor: accent),
            icon: const Icon(Icons.point_of_sale_rounded),
            label: Text(showAr ? 'الدفع عند الكاشير (\$$total)' : 'Pay at Checkout (\$$total)'),
          ),
        ),
      ],
    );
  }
}

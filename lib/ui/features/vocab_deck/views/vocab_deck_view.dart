import 'package:material_ui/material_ui.dart';
import '../../../../data/repositories/player_repository.dart';
import '../../../../data/services/speech_service.dart';
import '../../../../domain/models/dialogue_mission.dart';
import '../../../../domain/models/grammar_rule.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/speak_button.dart';

class VocabDeckView extends StatefulWidget {
  const VocabDeckView({
    super.key,
    required this.vocab,
    required this.grammarRules,
    required this.playerRepo,
    required this.speechService,
    this.onOpenGrammarUnit,
  });

  final List<VocabCard> vocab;
  final List<GrammarRule> grammarRules;
  final PlayerRepository playerRepo;
  final SpeechService speechService;
  final void Function(int unitId)? onOpenGrammarUnit;

  @override
  State<VocabDeckView> createState() => _VocabDeckViewState();
}

class _VocabDeckViewState extends State<VocabDeckView> {
  final Set<String> _flipped = {};
  int _section = 0; // 0=Vocab, 1=Grammar
  String _unitFilter = 'All';

  static const _filters = [
    'All',
    'Unit 1',
    'Unit 2',
    'Unit 3',
    'Unit 4',
    'Unit 5',
    'Unit 6',
    'Unit 7',
    'Unit 8',
    'Unit 9',
    'Unit 10',
  ];

  @override
  Widget build(BuildContext context) {
    final p = widget.playerRepo.profile;
    final showAr = p.showArabicHelp;
    final palette = VentureTheme.paletteById(p.selectedTheme);
    final filtered = _unitFilter == 'All'
        ? widget.vocab
        : widget.vocab.where((v) => v.unitTag == _unitFilter).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        const Text(
          'Study Hub',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: VentureTheme.ink),
        ),
        const SizedBox(height: 4),
        Text(
          showAr
              ? '${p.masteredWords.length}/${widget.vocab.length} كلمة مُتقَنة • دليل القواعد لجميع الوحدات'
              : '${p.masteredWords.length}/${widget.vocab.length} words mastered • 10-unit grammar guide',
          style: const TextStyle(fontSize: 13, color: VentureTheme.inkMuted),
        ),
        const SizedBox(height: 12),
        SegmentedButton<int>(
          segments: [
            ButtonSegment(
              value: 0,
              icon: const Icon(Icons.style_rounded),
              label: Text(showAr ? 'المفردات (${widget.vocab.length})' : 'Flashcards'),
            ),
            ButtonSegment(
              value: 1,
              icon: const Icon(Icons.menu_book_rounded),
              label: Text(showAr ? 'القواعد (10)' : 'Grammar'),
            ),
          ],
          selected: {_section},
          onSelectionChanged: (s) => setState(() => _section = s.first),
        ),
        const SizedBox(height: 14),
        if (_section == 0) ...[
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (context, idx) {
                final f = _filters[idx];
                return ChoiceChip(
                  label: Text(f, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  selected: _unitFilter == f,
                  onSelected: (_) => setState(() => _unitFilter = f),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.88,
            ),
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              final card = filtered[index];
              final cardKey = '${card.unitTag}:${card.en}';
              final flipped = _flipped.contains(cardKey);
              final mastered = p.masteredWords.contains(card.en);

              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (flipped) {
                      _flipped.remove(cardKey);
                    } else {
                      _flipped.add(cardKey);
                    }
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: flipped ? palette.primary : Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: mastered
                          ? VentureTheme.amber
                          : (flipped ? palette.primary : VentureTheme.border),
                      width: mastered || flipped ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: flipped
                                  ? Colors.white.withValues(alpha: 0.22)
                                  : palette.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              card.unitTag,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: flipped ? Colors.white : palette.primary,
                              ),
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () => widget.playerRepo.toggleMasteredWord(card.en),
                            icon: Icon(
                              mastered ? Icons.star_rounded : Icons.star_outline_rounded,
                              color: mastered
                                  ? VentureTheme.amber
                                  : (flipped ? Colors.white70 : const Color(0xFF94A3B8)),
                              size: 21,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      if (!flipped) ...[
                        Text(
                          card.en,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: VentureTheme.ink),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          showAr ? 'اضغط للقلب' : 'Tap to flip',
                          style: const TextStyle(fontSize: 11, color: VentureTheme.inkMuted),
                        ),
                      ] else ...[
                        Text(
                          card.ar,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          card.example,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.94), fontWeight: FontWeight.w600),
                        ),
                        if (showAr)
                          Text(
                            card.exampleAr,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 10, color: Colors.white.withValues(alpha: 0.82)),
                          ),
                      ],
                      const Spacer(),
                      Align(
                        alignment: Alignment.centerRight,
                        child: SpeakButton(
                          text: flipped ? card.example : card.en,
                          speechService: widget.speechService,
                          compact: true,
                          color: flipped ? Colors.white : palette.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ] else ...[
          ...widget.grammarRules.map(
            (r) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: VentureTheme.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: palette.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'UNIT ${r.unitId}',
                            style: TextStyle(color: palette.primary, fontSize: 11, fontWeight: FontWeight.w900),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            r.titleEn,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                          ),
                        ),
                        SpeakButton(
                          text: r.exampleEn,
                          speechService: widget.speechService,
                          compact: true,
                          color: palette.primary,
                        ),
                      ],
                    ),
                    if (showAr)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(r.titleAr, style: const TextStyle(fontSize: 12, color: VentureTheme.inkMuted)),
                      ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        r.formula,
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: palette.primary),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(r.exampleEn, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                    if (showAr)
                      Text(r.exampleAr, style: const TextStyle(fontSize: 12, color: VentureTheme.inkMuted)),
                    if (widget.onOpenGrammarUnit != null) ...[
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => widget.onOpenGrammarUnit!(r.unitId),
                          icon: const Icon(Icons.extension_rounded, size: 18),
                          label: Text(
                            showAr
                                ? 'افتح الشرح التفاعلي + تركيب الجمل'
                                : 'Open Interactive Grammar Lab',
                          ),
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

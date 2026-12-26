import 'dart:math';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../data/services/speech_service.dart';
import '../theme.dart';
import 'speak_button.dart';

class WordTileBuilderWidget extends StatefulWidget {
  const WordTileBuilderWidget({
    super.key,
    required this.promptAr,
    required this.targetWords,
    required this.distractors,
    required this.accentColor,
    required this.speechService,
    required this.soundEnabled,
    required this.onSolved,
  });

  final String promptAr;
  final List<String> targetWords;
  final List<String> distractors;
  final Color accentColor;
  final SpeechService speechService;
  final bool soundEnabled;
  final VoidCallback onSolved;

  @override
  State<WordTileBuilderWidget> createState() => _WordTileBuilderWidgetState();
}

class _WordTileBuilderWidgetState extends State<WordTileBuilderWidget> {
  late List<String> _bank;
  final List<int> _selectedIndices = [];
  bool _checked = false;
  bool _correct = false;

  @override
  void initState() {
    super.initState();
    _initBank();
  }

  @override
  void didUpdateWidget(covariant WordTileBuilderWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.promptAr != widget.promptAr) {
      _initBank();
    }
  }

  void _initBank() {
    final all = [...widget.targetWords, ...widget.distractors];
    all.shuffle(Random(widget.promptAr.hashCode));
    _bank = all;
    _selectedIndices.clear();
    _checked = false;
    _correct = false;
  }

  void _tapBank(int idx) {
    if (_correct || _selectedIndices.contains(idx)) return;
    HapticFeedback.selectionClick();
    if (widget.soundEnabled) {
      widget.speechService.playSfx('tap');
    }
    setState(() {
      _selectedIndices.add(idx);
      _checked = false;
    });
  }

  void _tapPlaced(int pos) {
    if (_correct) return;
    HapticFeedback.selectionClick();
    setState(() {
      _selectedIndices.removeAt(pos);
      _checked = false;
    });
  }

  Future<void> _check() async {
    final built = _selectedIndices.map((i) => _bank[i]).toList();
    final isMatch = built.length == widget.targetWords.length &&
        List.generate(built.length, (i) => built[i] == widget.targetWords[i]).every((e) => e);

    setState(() {
      _checked = true;
      _correct = isMatch;
    });

    if (isMatch) {
      HapticFeedback.mediumImpact();
      if (widget.soundEnabled) {
        await widget.speechService.playSfx('success');
      }
      await widget.speechService.speak(widget.targetWords.join(' '));
      widget.onSolved();
    } else {
      HapticFeedback.heavyImpact();
      if (widget.soundEnabled) {
        await widget.speechService.playSfx('wrong');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final full = widget.targetWords.join(' ');
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: _checked
              ? (_correct ? VentureTheme.success : VentureTheme.coral)
              : widget.accentColor.withValues(alpha: 0.3),
          width: _checked ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.promptAr,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
              ),
              SpeakButton(
                text: full,
                speechService: widget.speechService,
                compact: true,
                color: widget.accentColor,
                showSlowOption: false,
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Built sentence slot
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: VentureTheme.border),
            ),
            child: _selectedIndices.isEmpty
                ? const Center(
                    child: Text(
                      'اضغط على الكلمات بالأسفل لترتيب الجملة هنا',
                      style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                    ),
                  )
                : Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(_selectedIndices.length, (pos) {
                      final word = _bank[_selectedIndices[pos]];
                      return ActionChip(
                        backgroundColor: widget.accentColor.withValues(alpha: 0.14),
                        side: BorderSide(color: widget.accentColor.withValues(alpha: 0.45)),
                        label: Text(
                          word,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: widget.accentColor,
                          ),
                        ),
                        onPressed: () => _tapPlaced(pos),
                      );
                    }),
                  ),
          ),
          const SizedBox(height: 12),
          // Word bank
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(_bank.length, (idx) {
              final used = _selectedIndices.contains(idx);
              return ActionChip(
                backgroundColor: used ? const Color(0xFFE2E8F0) : Colors.white,
                side: BorderSide(color: used ? Colors.transparent : VentureTheme.border),
                label: Text(
                  _bank[idx],
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: used ? const Color(0xFF94A3B8) : VentureTheme.ink,
                  ),
                ),
                onPressed: used ? null : () => _tapBank(idx),
              );
            }),
          ),
          const SizedBox(height: 12),
          if (_checked && !_correct)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                'ترتيب غير دقيق — تلميح: تبدأ الجملة بكلمة «${widget.targetWords.first}»',
                style: const TextStyle(color: Color(0xFFB45309), fontWeight: FontWeight.w700, fontSize: 12),
              ),
            ),
          if (_correct)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: VentureTheme.successSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '✅ رائع! "$full."',
                style: const TextStyle(color: Color(0xFF166534), fontWeight: FontWeight.w800),
              ),
            )
          else
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _selectedIndices.isEmpty ? null : _check,
                style: ElevatedButton.styleFrom(backgroundColor: widget.accentColor),
                icon: const Icon(Icons.check_rounded),
                label: const Text('تحقق من الجملة'),
              ),
            ),
        ],
      ),
    );
  }
}

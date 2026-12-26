import 'package:material_ui/material_ui.dart';
import '../../../data/services/speech_service.dart';
import '../theme.dart';

class SpeakButton extends StatefulWidget {
  const SpeakButton({
    super.key,
    required this.text,
    required this.speechService,
    this.label,
    this.compact = false,
    this.color,
    this.showSlowOption = true,
    this.defaultSlow = false,
  });

  final String text;
  final SpeechService speechService;
  final String? label;
  final bool compact;
  final Color? color;
  final bool showSlowOption;
  final bool defaultSlow;

  @override
  State<SpeakButton> createState() => _SpeakButtonState();
}

class _SpeakButtonState extends State<SpeakButton>
    with SingleTickerProviderStateMixin {
  bool _speaking = false;
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
      lowerBound: 0.93,
      upperBound: 1.07,
    );
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _speak({required bool slow}) async {
    setState(() => _speaking = true);
    _pulse.repeat(reverse: true);
    await widget.speechService.speak(widget.text, rate: slow ? 0.68 : 0.92);
    await Future<void>.delayed(Duration(milliseconds: slow ? 850 : 600));
    if (!mounted) return;
    _pulse.stop();
    _pulse.reset();
    setState(() => _speaking = false);
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.color ?? VentureTheme.primary;
    final mainBtn = ScaleTransition(
      scale: _speaking ? _pulse : const AlwaysStoppedAnimation(1.0),
      child: Material(
        color: accent.withValues(alpha: _speaking ? 0.19 : 0.11),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _speak(slow: widget.defaultSlow),
          child: Padding(
            padding: widget.compact
                ? const EdgeInsets.all(8)
                : const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _speaking ? Icons.graphic_eq_rounded : Icons.volume_up_rounded,
                  size: widget.compact ? 20 : 21,
                  color: accent,
                ),
                if (widget.label != null) ...[
                  const SizedBox(width: 6),
                  Text(
                    widget.label!,
                    style: TextStyle(
                      color: accent,
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    if (widget.compact || !widget.showSlowOption) {
      return mainBtn;
    }

    return Wrap(
      spacing: 8,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        mainBtn,
        Material(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => _speak(slow: true),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Text(
                '🐢 Slow',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: VentureTheme.inkMuted,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

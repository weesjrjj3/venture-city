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
  });

  final String text;
  final SpeechService speechService;
  final String? label;
  final bool compact;
  final Color? color;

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
      duration: const Duration(milliseconds: 550),
      lowerBound: 0.92,
      upperBound: 1.08,
    );
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    setState(() => _speaking = true);
    _pulse.repeat(reverse: true);
    await widget.speechService.speak(widget.text);
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    _pulse.stop();
    _pulse.reset();
    setState(() => _speaking = false);
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.color ?? VentureTheme.primary;
    return ScaleTransition(
      scale: _speaking ? _pulse : const AlwaysStoppedAnimation(1.0),
      child: Material(
        color: accent.withValues(alpha: _speaking ? 0.18 : 0.1),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: _handleTap,
          child: Padding(
            padding: widget.compact
                ? const EdgeInsets.all(8)
                : const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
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
                      fontSize: 14,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

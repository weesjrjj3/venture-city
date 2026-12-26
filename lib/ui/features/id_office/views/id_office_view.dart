import 'package:material_ui/material_ui.dart';
import '../../../../data/repositories/curriculum_repository.dart';
import '../../../../data/repositories/player_repository.dart';
import '../../../../data/services/speech_service.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/character_avatar.dart';
import '../../../core/widgets/id_card_widget.dart';
import '../../../core/widgets/speak_button.dart';
import '../view_models/id_office_view_model.dart';

class IdOfficeView extends StatefulWidget {
  const IdOfficeView({
    super.key,
    required this.curriculumRepository,
    required this.playerRepository,
    required this.speechService,
  });

  final CurriculumRepository curriculumRepository;
  final PlayerRepository playerRepository;
  final SpeechService speechService;

  @override
  State<IdOfficeView> createState() => _IdOfficeViewState();
}

class _IdOfficeViewState extends State<IdOfficeView> {
  late final IdOfficeViewModel _vm;
  final _firstCtrl = TextEditingController();
  final _lastCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  static const _cardColors = [
    0xFF0F766E,
    0xFF1D4ED8,
    0xFF7C3AED,
    0xFFEA580C,
    0xFFBE185D,
  ];

  @override
  void initState() {
    super.initState();
    _vm = IdOfficeViewModel(
      curriculumRepository: widget.curriculumRepository,
      playerRepository: widget.playerRepository,
    );
    _vm.load().then((_) {
      _firstCtrl.text = _vm.firstName;
      _lastCtrl.text = _vm.lastName;
      _phoneCtrl.text = _vm.phone;
    });
  }

  @override
  void dispose() {
    _firstCtrl.dispose();
    _lastCtrl.dispose();
    _phoneCtrl.dispose();
    _vm.dispose();
    widget.speechService.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_vm, widget.playerRepository]),
      builder: (context, _) {
        final showAr = widget.playerRepository.profile.showArabicHelp;
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Citizen ID Office',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                Text(
                  showAr ? 'الوحدة 1 • المعلومات الشخصية' : 'Unit 1 • Personal Information',
                  style: const TextStyle(fontSize: 12, color: VentureTheme.inkMuted),
                ),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: ActionChip(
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
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [VentureTheme.bgTop, VentureTheme.bgBottom],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: _vm.isLoading
                ? const Center(child: CircularProgressIndicator())
                : Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: _vm.progress,
                            minHeight: 8,
                            backgroundColor: const Color(0xFFCBD5E1),
                            valueColor: const AlwaysStoppedAnimation(VentureTheme.primary),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 620),
                            child: switch (_vm.phase) {
                              IdOfficePhase.dialogue => _buildDialogueStage(showAr),
                              IdOfficePhase.idBuilder => _buildIdBuilderStage(showAr),
                              IdOfficePhase.approved => _buildApprovedStage(showAr),
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }

  Widget _buildDialogueStage(bool showAr) {
    final step = _vm.currentStep!;
    final picked = _vm.selectedOption;
    final mood = picked == null
        ? AvatarMood.happy
        : picked.isCorrect
            ? AvatarMood.excited
            : AvatarMood.playful;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        // NPC speech bubble
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: VentureTheme.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CharacterAvatar(
                name: 'Maya',
                icon: Icons.support_agent_rounded,
                color: VentureTheme.primary,
                mood: mood,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          _vm.mission!.npcName,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: VentureTheme.primary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        if (step.isListening)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: VentureTheme.amberSoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'LISTENING',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFFB45309),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      step.promptEn,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: VentureTheme.ink,
                        height: 1.3,
                      ),
                    ),
                    if (showAr) ...[
                      const SizedBox(height: 5),
                      Text(
                        step.promptAr,
                        style: const TextStyle(
                          fontSize: 13,
                          color: VentureTheme.inkMuted,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    SpeakButton(
                      text: step.audioText ?? step.promptEn,
                      speechService: widget.speechService,
                      label: step.isListening ? 'Play Audio Clue' : 'Listen',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          showAr ? 'اختر ردّك:' : 'Choose your reply:',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: VentureTheme.inkMuted,
          ),
        ),
        const SizedBox(height: 10),
        ...step.options.map((opt) {
          final isPicked = picked == opt;
          final isRight = opt.isCorrect;
          final borderColor = !isPicked
              ? VentureTheme.border
              : isRight
                  ? VentureTheme.success
                  : VentureTheme.coral;
          final bgColor = !isPicked
              ? Colors.white
              : isRight
                  ? VentureTheme.successSoft
                  : VentureTheme.coralSoft;

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: bgColor,
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  _vm.pickOption(opt);
                  if (widget.playerRepository.profile.soundEffectsEnabled) {
                    widget.speechService.playSfx(opt.isCorrect ? 'success' : 'wrong');
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: borderColor, width: isPicked ? 2 : 1),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              opt.textEn,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: VentureTheme.ink,
                              ),
                            ),
                            if (showAr)
                              Text(
                                opt.textAr,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: VentureTheme.inkMuted,
                                ),
                              ),
                          ],
                        ),
                      ),
                      SpeakButton(
                        text: opt.textEn,
                        speechService: widget.speechService,
                        compact: true,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
        if (picked != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: picked.isCorrect ? VentureTheme.successSoft : VentureTheme.amberSoft,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: picked.isCorrect ? VentureTheme.success : VentureTheme.amber,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  picked.reactionEn,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: picked.isCorrect
                        ? const Color(0xFF166534)
                        : const Color(0xFF92400E),
                  ),
                ),
                if (showAr)
                  Text(
                    picked.reactionAr,
                    style: const TextStyle(fontSize: 12, color: VentureTheme.inkMuted),
                  ),
              ],
            ),
          ),
          if (picked.isCorrect) ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _vm.nextDialogueStep,
                icon: const Icon(Icons.arrow_forward_rounded),
                label: Text(
                  _vm.stepIndex + 1 < _vm.mission!.steps.length
                      ? 'Continue'
                      : 'Go to ID Desk',
                ),
              ),
            ),
          ],
        ],
      ],
    );
  }

  Widget _buildIdBuilderStage(bool showAr) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      children: [
        Text(
          showAr ? 'صمّم بطاقة هويتك الحقيقية' : 'Create Your Official ID Card',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: VentureTheme.ink,
          ),
        ),
        const SizedBox(height: 12),
        VentureIdCard(
          firstName: _vm.firstName,
          lastName: _vm.lastName,
          countryEn: _vm.countryEn,
          countryFlag: _vm.countryFlag,
          phone: _vm.phone,
          idNumber: 'VC-PREVIEW',
          avatarColor: Color(_vm.avatarColorValue),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _firstCtrl,
                onChanged: _vm.updateFirstName,
                decoration: InputDecoration(
                  labelText: showAr ? 'First Name (الاسم الأول)' : 'First Name',
                  hintText: 'e.g. Tariq',
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _lastCtrl,
                onChanged: _vm.updateLastName,
                decoration: InputDecoration(
                  labelText: showAr ? 'Last Name (العائلة)' : 'Last Name',
                  hintText: 'e.g. Ali',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _phoneCtrl,
          onChanged: _vm.updatePhone,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            labelText: showAr ? 'Phone Number (رقم الهاتف)' : 'Phone Number',
            prefixIcon: const Icon(Icons.phone_rounded),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          showAr ? 'Where are you from? (اختر بلدك)' : 'Where are you from?',
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _vm.mission!.countries.map((c) {
            final selected = _vm.countryEn == c.nameEn;
            return ChoiceChip(
              label: Text('${c.flag} ${c.nameEn}'),
              selected: selected,
              onSelected: (_) => _vm.selectCountry(c),
              selectedColor: VentureTheme.primary.withValues(alpha: 0.16),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        Text(
          showAr ? 'لون البطاقة:' : 'Card Color:',
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
        ),
        const SizedBox(height: 8),
        Row(
          children: _cardColors.map((cv) {
            final selected = _vm.avatarColorValue == cv;
            return Padding(
              padding: const EdgeInsets.only(right: 10),
              child: GestureDetector(
                onTap: () => _vm.selectAvatarColor(cv),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Color(cv),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? VentureTheme.ink : Colors.white,
                      width: selected ? 3 : 2,
                    ),
                  ),
                  child: selected
                      ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
                      : null,
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _vm.canSubmitCard
                ? () async {
                    await _vm.issueIdCard();
                    if (widget.playerRepository.profile.soundEffectsEnabled) {
                      await widget.speechService.playSfx('stamp');
                    }
                  }
                : null,
            icon: const Icon(Icons.verified_rounded),
            label: Text(
              showAr ? 'اعتماد وإصدار البطاقة!' : 'Stamp & Issue My ID Card!',
            ),
          ),
        ),
        if (!_vm.canSubmitCard)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              showAr
                  ? 'أدخل الاسم الأول واسم العائلة لإصدار البطاقة.'
                  : 'Enter your first and last name to continue.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: VentureTheme.inkMuted),
            ),
          ),
      ],
    );
  }

  Widget _buildApprovedStage(bool showAr) {
    final p = widget.playerRepository.profile;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
      children: [
        const Center(
          child: Text('🎉', style: TextStyle(fontSize: 48)),
        ),
        const SizedBox(height: 6),
        Text(
          'Welcome Citizen, ${p.displayName}!',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: VentureTheme.ink,
          ),
        ),
        if (showAr)
          const Text(
            'مبروك! أصبحت مواطناً رسمياً في مدينة فينتشر',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: VentureTheme.inkMuted),
          ),
        const SizedBox(height: 18),
        VentureIdCard(
          firstName: p.firstName,
          lastName: p.lastName,
          countryEn: p.countryEn,
          countryFlag: p.countryFlag,
          phone: p.phone,
          idNumber: p.idNumber,
          avatarColor: Color(p.avatarColorValue),
          stamped: true,
        ),
        const SizedBox(height: 16),
        Center(
          child: SpeakButton(
            text:
                'Hello! My name is ${p.fullName}. I am from ${p.countryEn}. Nice to meet you!',
            speechService: widget.speechService,
            label: 'Hear My Introduction',
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            _RewardBox(label: '+150 XP', color: VentureTheme.amber, icon: Icons.bolt_rounded),
            const SizedBox(width: 10),
            _RewardBox(label: '+60 Coins', color: VentureTheme.primary, icon: Icons.monetization_on_rounded),
            const SizedBox(width: 10),
            _RewardBox(label: 'Badge!', color: VentureTheme.success, icon: Icons.badge_rounded),
          ],
        ),
        const SizedBox(height: 22),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.map_rounded),
            label: Text(showAr ? 'العودة إلى خريطة المدينة' : 'Back to Venture City'),
          ),
        ),
      ],
    );
  }
}

class _RewardBox extends StatelessWidget {
  const _RewardBox({required this.label, required this.color, required this.icon});
  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

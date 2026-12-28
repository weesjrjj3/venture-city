import 'package:material_ui/material_ui.dart';
import '../../../../data/repositories/player_repository.dart';
import '../../../../data/services/notification_service.dart';
import '../../../../data/services/speech_service.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/id_card_widget.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({
    super.key,
    required this.playerRepo,
    required this.speechService,
    required this.notificationService,
    required this.onStartUnit1,
  });

  final PlayerRepository playerRepo;
  final SpeechService speechService;
  final NotificationService notificationService;
  final VoidCallback onStartUnit1;

  static const _badgeMeta = [
    ('City Citizen', 'Unit 1', Icons.badge_rounded, Color(0xFF0F766E)),
    ('Honor Student', 'Unit 2', Icons.school_rounded, Color(0xFF2563EB)),
    ('Family Host', 'Unit 3', Icons.groups_rounded, Color(0xFF9333EA)),
    ('Clinic Helper', 'Unit 4', Icons.local_hospital_rounded, Color(0xFFDC2626)),
    ('City Courier', 'Unit 5', Icons.map_rounded, Color(0xFF0284C7)),
    ('Time Keeper', 'Unit 6', Icons.schedule_rounded, Color(0xFFD97706)),
    ('Smart Shopper', 'Unit 7', Icons.shopping_cart_rounded, Color(0xFF16A34A)),
    ('Pro Worker', 'Unit 8', Icons.work_rounded, Color(0xFFEA580C)),
    ('Morning Star', 'Unit 9', Icons.home_rounded, Color(0xFF4F46E5)),
    ('Club Member', 'Unit 10', Icons.music_note_rounded, Color(0xFFDB2777)),
    ('Daily Learner', 'Quick Mix', Icons.flash_on_rounded, Color(0xFFF59E0B)),
    ('Grammar Explorer', '1st Lab', Icons.lightbulb_rounded, Color(0xFF0284C7)),
    ('Grammar Master', 'All 10 Labs', Icons.auto_awesome_rounded, Color(0xFF7C3AED)),
    ('Streak Hero', 'Daily Chest', Icons.local_fire_department_rounded, Color(0xFFEF4444)),
    ('Storyteller', '1st Story', Icons.menu_book_rounded, Color(0xFF6366F1)),
    ('Voice Star', 'Mic Coach', Icons.mic_rounded, Color(0xFFEC4899)),
    ('Arena Champion', '40+ Arena Pts', Icons.shield_rounded, Color(0xFFE11D48)),
    ('City Champion', 'All 10 Units', Icons.emoji_events_rounded, Color(0xFFB45309)),
  ];

  Future<void> _toggleReminder(BuildContext context, bool enable) async {
    final p = playerRepo.profile;
    if (enable) {
      final ok = await notificationService.scheduleDaily(
        hour: p.reminderHour,
        minute: p.reminderMinute,
        title: 'Venture City — حان وقت الإنجليزية! 🔥',
        body: '3 دقائق الآن تحافظ على سلسلتك (${p.streakDays} يوم) وتفتح صندوق الكنز!',
      );
      await playerRepo.updateReminderSettings(
        enabled: ok,
        hour: p.reminderHour,
        minute: p.reminderMinute,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ok
                  ? 'تم تفعيل التذكير اليومي الساعة ${p.formattedReminderTime}!'
                  : 'اسمح بالإشعارات من إعدادات الآيفون لتفعيل التذكير.',
            ),
          ),
        );
      }
    } else {
      await notificationService.cancelDaily();
      await playerRepo.updateReminderSettings(
        enabled: false,
        hour: p.reminderHour,
        minute: p.reminderMinute,
      );
    }
  }

  Future<void> _pickReminderTime(BuildContext context) async {
    final p = playerRepo.profile;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: p.reminderHour, minute: p.reminderMinute),
    );
    if (picked == null) return;
    await playerRepo.updateReminderSettings(
      enabled: true,
      hour: picked.hour,
      minute: picked.minute,
    );
    await notificationService.scheduleDaily(
      hour: picked.hour,
      minute: picked.minute,
      title: 'Venture City — حان وقت الإنجليزية! 🔥',
      body: 'دقيقتان لمراجعة القواعد تحافظ على سلسلتك اليومية!',
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = playerRepo.profile;
    final showAr = p.showArabicHelp;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        const Text('Citizen Wallet', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(
          showAr
              ? 'هويتك، نظام التذكير اليومي، إعدادات الصوت، و18 شارة إنجاز.'
              : 'Your digital ID, daily reminders, audio settings, and 18 badges.',
          style: const TextStyle(fontSize: 13, color: VentureTheme.inkMuted),
        ),
        const SizedBox(height: 16),
        VentureIdCard(
          firstName: p.firstName,
          lastName: p.lastName,
          countryEn: p.countryEn,
          countryFlag: p.countryFlag,
          phone: p.phone,
          idNumber: p.idNumber,
          avatarColor: Color(p.avatarColorValue),
          stamped: p.hasIdCard,
        ),
        if (!p.hasIdCard) ...[
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: onStartUnit1,
            icon: const Icon(Icons.badge_rounded),
            label: Text(showAr ? 'احصل على هويتك من الوحدة 1' : 'Get Your ID in Unit 1'),
          ),
        ],
        const SizedBox(height: 18),
        Row(
          children: [
            _MetricCard(label: 'Stars', value: '${p.totalStars}/30', icon: Icons.star_rounded, color: VentureTheme.amber),
            const SizedBox(width: 8),
            _MetricCard(label: 'Streak', value: '${p.streakDays}d', icon: Icons.local_fire_department_rounded, color: VentureTheme.coral),
            const SizedBox(width: 8),
            _MetricCard(label: 'Coins', value: '${p.coins}', icon: Icons.monetization_on_rounded, color: VentureTheme.primary),
            const SizedBox(width: 8),
            _MetricCard(label: 'Level', value: '${p.level}', icon: Icons.military_tech_rounded, color: const Color(0xFF7C3AED)),
          ],
        ),
        const SizedBox(height: 18),
        // Daily Reminder Card (Real iOS UNUserNotificationCenter)
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: VentureTheme.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.notifications_active_rounded, color: VentureTheme.amber, size: 22),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        showAr ? 'نظام التذكير اليومي (iOS Reminders)' : 'Daily Study Reminders',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    showAr ? 'تذكيري يومياً بالممارسة' : 'Remind me every day',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  subtitle: Text(
                    p.reminderEnabled
                        ? (showAr ? 'مفعّل يومياً الساعة ${p.formattedReminderTime}' : 'Scheduled daily at ${p.formattedReminderTime}')
                        : (showAr ? 'اشعل إشعاراً يومياً للحفاظ على السلسلة' : 'Get a daily push nudge to protect your streak'),
                    style: const TextStyle(fontSize: 12, color: VentureTheme.inkMuted),
                  ),
                  value: p.reminderEnabled,
                  onChanged: (v) => _toggleReminder(context, v),
                ),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickReminderTime(context),
                        icon: const Icon(Icons.access_time_rounded, size: 18),
                        label: Text(p.formattedReminderTime),
                        style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final ok = await notificationService.sendTest(
                            title: 'Venture City — تذكير تجريبي 🔔',
                            body: 'الإشعارات شغالة ممتاز! لا تنسَ 3 دقائق اليوم.',
                          );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  ok
                                      ? 'سيصل إشعار تجريبي خلال 3 ثوانٍ!'
                                      : 'يرجى السماح بالإشعارات من إعدادات الجهاز.',
                                ),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.send_rounded, size: 18),
                        label: Text(showAr ? 'تجربة (3ث)' : 'Test (3s)'),
                        style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Audio & Voice Settings Card
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: VentureTheme.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.volume_up_rounded, color: VentureTheme.primary, size: 22),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        showAr ? 'الصوت والنطق (Audio)' : 'Audio & Voice',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(showAr ? 'المؤثرات الصوتية' : 'Sound Effects', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  value: p.soundEffectsEnabled,
                  onChanged: (_) => playerRepo.toggleSoundEffects(),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(showAr ? 'النطق البطيء افتراضياً 🐢' : 'Slow English Voice 🐢', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  value: p.slowSpeech,
                  onChanged: (_) => playerRepo.toggleSlowSpeech(),
                ),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      if (p.soundEffectsEnabled) {
                        await speechService.playSfx('success');
                      }
                      await speechService.speak(
                        'Welcome to Venture City, ${p.displayName}! Voice audio is working great.',
                        rate: p.slowSpeech ? 0.68 : 0.92,
                      );
                    },
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(showAr ? 'جرّب الصوت والنطق الآن' : 'Test Voice & Chime'),
                    style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          showAr ? 'متجر ألوان المدينة (City Themes)' : 'City Theme Shop',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        Row(
          children: VentureTheme.palettes.map((pal) {
            final unlocked = p.unlockedThemes.contains(pal.id);
            final active = p.selectedTheme == pal.id;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () async {
                      final ok = await playerRepo.buyOrSelectTheme(pal.id, pal.cost);
                      if (ok && p.soundEffectsEnabled) await speechService.playSfx('coin');
                      if (!ok && context.mounted) {
                        if (p.soundEffectsEnabled) await speechService.playSfx('wrong');
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(showAr ? 'تحتاج ${pal.cost} عملة لفتح هذا المظهر!' : 'Earn ${pal.cost} coins!')),
                        );
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: active ? pal.primary : VentureTheme.border, width: active ? 2.5 : 1),
                      ),
                      child: Column(
                        children: [
                          Container(
                            height: 26,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              gradient: LinearGradient(colors: [pal.primary, pal.secondary]),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(showAr ? pal.nameAr : pal.nameEn, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                          Text(active ? 'ACTIVE' : unlocked ? 'USE' : '${pal.cost}c', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: active ? pal.primary : VentureTheme.inkMuted)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 18),
        Text(
          showAr ? 'الشارات (${p.badges.length}/${_badgeMeta.length})' : 'Badges (${p.badges.length}/${_badgeMeta.length})',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 2.55,
          children: _badgeMeta.map((b) {
            final unlocked = p.badges.contains(b.$1);
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: unlocked ? b.$4.withValues(alpha: 0.1) : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: unlocked ? b.$4.withValues(alpha: 0.45) : VentureTheme.border),
              ),
              child: Row(
                children: [
                  Icon(unlocked ? b.$3 : Icons.lock_outline_rounded, color: unlocked ? b.$4 : const Color(0xFF94A3B8), size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(b.$1, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: unlocked ? VentureTheme.ink : const Color(0xFF64748B))),
                        Text(b.$2, style: const TextStyle(fontSize: 10, color: VentureTheme.inkMuted)),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () async => playerRepo.resetAll(),
          icon: const Icon(Icons.restart_alt_rounded),
          label: Text(showAr ? 'إعادة ضبط التقدم' : 'Reset Demo Progress'),
          style: OutlinedButton.styleFrom(
            foregroundColor: VentureTheme.inkMuted,
            side: const BorderSide(color: VentureTheme.border),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.value, required this.icon, required this.color});
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: VentureTheme.border),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 2),
            Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
            Text(label, style: const TextStyle(fontSize: 10, color: VentureTheme.inkMuted, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

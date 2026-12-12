import 'package:material_ui/material_ui.dart';

import '../widgets/language_picker_sheet.dart';
import 'cases.dart';

typedef _Entry = ({
  IconData icon,
  String en,
  String ar,
  String sendsEn,
  String sendsAr,
  Widget Function() page,
});

typedef _Group = ({String en, String ar, List<_Entry> entries});

final List<_Group> _groups = [
  (
    en: 'Video',
    ar: 'الفيديو',
    entries: [
      (
        icon: Icons.play_arrow_rounded,
        en: 'Plain video',
        ar: 'فيديو عادي',
        sendsEn: 'A link only',
        sendsAr: 'الرابط بس',
        page: () => const PlainVideoCase(),
      ),
      (
        icon: Icons.subtitles_rounded,
        en: 'Quality and subtitles',
        ar: 'الجودة والترجمة',
        sendsEn: 'Qualities, subtitle files, speed',
        sendsAr: 'الجودات وملفات الترجمة والسرعة',
        page: () => const OptionsCase(),
      ),
      (
        icon: Icons.school_rounded,
        en: 'Course',
        ar: 'كورس',
        sendsEn: 'Chapters and lessons',
        sendsAr: 'الفصول والدروس',
        page: () => const CourseCase(),
      ),
      (
        icon: Icons.video_library_rounded,
        en: 'Series',
        ar: 'مسلسل',
        sendsEn: 'Seasons, episodes, audio, subtitles',
        sendsAr: 'المواسم والحلقات والصوت والترجمة',
        page: () => const SeriesCase(),
      ),
      (
        icon: Icons.auto_awesome_rounded,
        en: 'Watching features',
        ar: 'مميزات المشاهدة',
        sendsEn: 'Resume, skip intro, question, lock, watermark',
        sendsAr: 'استكمال وتخطي وسؤال وقفل وعلامة مائية',
        page: () => const WatchFeaturesCase(),
      ),
      (
        icon: Icons.settings_remote_rounded,
        en: 'Control from outside',
        ar: 'تحكم من برة',
        sendsEn: 'AdaptivePlayerController',
        sendsAr: 'AdaptivePlayerController',
        page: () => const ControllerCase(),
      ),
      (
        icon: Icons.cast_rounded,
        en: 'Ads, TV and offline',
        ar: 'إعلانات وتلفزيون وتنزيل',
        sendsEn: 'ads, cast, download, drm',
        sendsAr: 'إعلانات وبانر وكاست وتنزيل وDRM',
        page: () => const ExtrasCase(),
      ),
      (
        icon: Icons.sensors_rounded,
        en: 'Live stream',
        ar: 'بث مباشر',
        sendsEn: 'isLive and viewer count',
        sendsAr: 'isLive وعدد المشاهدين',
        page: () => const LiveCase(),
      ),
      (
        icon: Icons.menu_book_rounded,
        en: 'Quran channel',
        ar: 'قناة القرآن الكريم',
        sendsEn: 'Live, address asked for each time',
        sendsAr: 'مباشر، الرابط بيتطلب كل مرة',
        page: () => const QuranChannelCase(),
      ),
    ],
  ),
  (
    en: 'Other shapes',
    ar: 'أشكال تانية',
    entries: [
      (
        icon: Icons.slow_motion_video_rounded,
        en: 'Reels',
        ar: 'ريلز',
        sendsEn: 'Buttons, channel, comments',
        sendsAr: 'أزرار وقناة وتعليقات',
        page: () => const ReelsCase(),
      ),
      (
        icon: Icons.amp_stories_rounded,
        en: 'Stories',
        ar: 'ستوريز',
        sendsEn: 'Bars, tap to move, reply',
        sendsAr: 'شرايط وتنقل ورد',
        page: () => const StoriesCase(),
      ),
      (
        icon: Icons.podcasts_rounded,
        en: 'Sound only',
        ar: 'صوت بس',
        sendsEn: 'A podcast episode',
        sendsAr: 'حلقة بودكاست',
        page: () => const AudioCase(),
      ),
      (
        icon: Icons.view_agenda_rounded,
        en: 'In a list and a slider',
        ar: 'جوه قايمة وسلايدر',
        sendsEn: 'Silent or poster, and a slider',
        sendsAr: 'صامت أو غلاف، وسلايدر',
        page: () => const ListCase(),
      ),
    ],
  ),
  (
    en: 'Behaviour',
    ar: 'التصرفات',
    entries: [
      (
        icon: Icons.error_outline_rounded,
        en: 'Loading, error, gestures',
        ar: 'التحميل والخطأ واللمس',
        sendsEn: 'A broken link and a working one',
        sendsAr: 'رابط بايظ ورابط شغال',
        page: () => const StatesCase(),
      ),
      (
        icon: Icons.picture_in_picture_alt_rounded,
        en: 'Mini player and PiP',
        ar: 'المشغل المصغّر و PiP',
        sendsEn: 'The floating player',
        sendsAr: 'المشغل العايم',
        page: () => const MiniPlayerCase(),
      ),
      (
        icon: Icons.shield_rounded,
        en: 'Protection and cache',
        ar: 'الحماية والتخزين',
        sendsEn: 'Screen capture block and caching',
        sendsAr: 'منع التصوير وتخزين الفيديو',
        page: () => const ProtectionCase(),
      ),
    ],
  ),
  (
    en: 'Look',
    ar: 'الشكل',
    entries: [
      (
        icon: Icons.translate_rounded,
        en: 'Arabic and English',
        ar: 'العربي والإنجليزي',
        sendsEn: 'Texts, direction, timeline mirroring',
        sendsAr: 'الكلام والاتجاه وعكس الشريط',
        page: () => const LanguageCase(),
      ),
      (
        icon: Icons.palette_rounded,
        en: 'Your own look',
        ar: 'شكلك إنت',
        sendsEn: 'Colors, icons, layout, own controls',
        sendsAr: 'الألوان والأيقونات والشكل وأزرارك',
        page: () => const CustomizeCase(),
      ),
    ],
  ),
  (
    en: 'Sources',
    ar: 'المصادر',
    entries: [
      (
        icon: Icons.smart_display_rounded,
        en: 'YouTube video',
        ar: 'فيديو يوتيوب',
        sendsEn: 'A YouTube link',
        sendsAr: 'رابط يوتيوب',
        page: () => const YouTubeCase(),
      ),
      (
        icon: Icons.live_tv_rounded,
        en: 'YouTube live',
        ar: 'بث يوتيوب',
        sendsEn: 'A YouTube broadcast',
        sendsAr: 'بث من يوتيوب',
        page: () => const YouTubeCase(live: true),
      ),
      (
        icon: Icons.link_rounded,
        en: 'Your own link',
        ar: 'رابط من عندك',
        sendsEn: 'MP4, HLS or YouTube',
        sendsAr: 'MP4 أو HLS أو يوتيوب',
        page: () => const OwnLinkCase(),
      ),
    ],
  ),
];

/// The list of cases. Each one opens on its own page.
class HomeScreen extends StatelessWidget {
  final bool isDark;
  final VoidCallback onToggleTheme;
  final String currentLanguageCode;
  final ValueChanged<String> onSelectLanguage;

  const HomeScreen({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
    required this.currentLanguageCode,
    required this.onSelectLanguage,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final arabic = currentLanguageCode == 'ar';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Adaptive Video Player Studio'),
        actions: [
          IconButton(
            tooltip: arabic ? 'اللغة' : 'Language',
            icon: const Icon(Icons.translate_rounded),
            onPressed: () => LanguagePickerSheet.show(
              context,
              currentLanguageCode: currentLanguageCode,
              onLanguageSelected: (lang) => onSelectLanguage(lang.code),
            ),
          ),
          IconButton(
            tooltip: isDark ? 'Light theme' : 'Dark theme',
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
            onPressed: onToggleTheme,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 640 ? 2 : 1;
              final width =
                  (constraints.maxWidth - 32 - (columns - 1) * 10) / columns;
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: [
                  for (final group in _groups) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 18, bottom: 10),
                      child: Text(
                        arabic ? group.ar : group.en,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final entry in group.entries)
                          SizedBox(
                            width: width,
                            child: Card(
                              margin: EdgeInsets.zero,
                              elevation: 0,
                              color: theme.colorScheme.surfaceContainerHigh,
                              clipBehavior: Clip.antiAlias,
                              child: ListTile(
                                leading: Icon(
                                  entry.icon,
                                  color: theme.colorScheme.primary,
                                ),
                                title: Text(arabic ? entry.ar : entry.en),
                                subtitle: Text(
                                  arabic ? entry.sendsAr : entry.sendsEn,
                                ),
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => entry.page(),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

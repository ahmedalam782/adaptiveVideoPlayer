import 'package:adaptive_video_player/adaptive_video_player.dart';
import 'package:adaptive_video_player_cast/adaptive_video_player_cast.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../data/quran_channel.dart';
import '../data/samples.dart';
import '../data/save_path.dart';
import '../widgets/language_picker_sheet.dart';
import 'case_page.dart';

part 'extras_cases.dart';
part 'feed_cases.dart';

/// The player's texts and direction for the current app language.
PlayerTextConfig _playerText(BuildContext context) {
  final code = context.locale.languageCode;
  return PlayerTextConfig.tr(
    (key) => key.tr(),
    languageCode: code,
    textDirection: LanguagePickerSheet.getLanguage(code).isRtl
        ? TextDirection.rtl
        : TextDirection.ltr,
  );
}

/// The example's own labels, in Arabic or English.
String _say(BuildContext context, String en, String ar) =>
    context.locale.languageCode == 'ar' ? ar : en;

class _Choice extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Choice(this.label, this.selected, this.onTap);

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      // "2. First project" would read as "First project .2" in Arabic.
      label: Text(
        label,
        textDirection: label.startsWith(RegExp(r'\d[^\u0600-\u06FF]*$'))
            ? TextDirection.ltr
            : null,
      ),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}

class _Toggle extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _Toggle(this.label, this.value, this.onChanged);

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: value,
      onSelected: onChanged,
    );
  }
}

/// Nothing but a link.
class PlainVideoCase extends StatelessWidget {
  const PlainVideoCase({super.key});

  @override
  Widget build(BuildContext context) {
    return CasePage(
      title: _say(context, 'Plain video', 'فيديو عادي'),
      note: _say(
        context,
        'Only a link is sent. No quality, subtitle, chapter or episode buttons.',
        'مبعوت الرابط بس. مفيش أزرار جودة أو ترجمة أو فصول أو حلقات.',
      ),
      text: _playerText(context),
      config: (kit) => VideoConfig(
        videoUrl: Samples.bunny720,
        onAnalyticsEvent: kit.log,
        playerConfig: YouTubePlayerConfig(text: kit.text),
      ),
    );
  }
}

/// Quality, subtitles and speed.
class OptionsCase extends StatelessWidget {
  const OptionsCase({super.key});

  @override
  Widget build(BuildContext context) {
    return CasePage(
      title: _say(context, 'Quality and subtitles', 'الجودة والترجمة'),
      note: _say(
        context,
        'A title, three qualities and two subtitle files are sent.',
        'مبعوت عنوان وتلات جودات وملفين ترجمة.',
      ),
      text: _playerText(context),
      config: (kit) => VideoConfig(
        videoUrl: Samples.bunny720,
        title: _say(context, 'Big Buck Bunny', 'الأرنب الكبير'),
        qualities: Samples.qualities,
        initialQuality: Samples.qualities[1],
        subtitles: Samples.subtitles,
        initialSubtitle: Samples.subtitles.last,
        onAnalyticsEvent: kit.log,
        playerConfig: YouTubePlayerConfig(text: kit.text),
      ),
    );
  }
}

/// Lessons with chapters.
class CourseCase extends StatefulWidget {
  const CourseCase({super.key});

  @override
  State<CourseCase> createState() => _CourseCaseState();
}

class _CourseCaseState extends State<CourseCase> {
  int _lesson = 0;

  @override
  Widget build(BuildContext context) {
    final arabic = context.locale.languageCode == 'ar';
    final lessons = arabic ? Samples.lessonsAr : Samples.lessons;
    final chapters = arabic ? Samples.chaptersAr : Samples.chapters;
    final lesson = lessons[_lesson];
    return CasePage(
      title: _say(context, 'Course', 'كورس'),
      note: _say(
        context,
        'Lessons and chapters are sent. The app changes the lesson when the player asks.',
        'مبعوت الدروس والفصول. التطبيق هو اللي بيغيّر الدرس لما المشغل يطلب.',
      ),
      text: _playerText(context),
      controls: [
        for (var i = 0; i < lessons.length; i++)
          _Choice(
            '${i + 1}. ${lessons[i].title}',
            i == _lesson,
            () => setState(() => _lesson = i),
          ),
      ],
      config: (kit) => VideoConfig(
        videoUrl: lesson.videoUrl!,
        title: lesson.title,
        // The chapter times only fit the long lessons.
        chapters: lesson.duration! > const Duration(minutes: 8)
            ? chapters
            : null,
        episodes: lessons,
        currentEpisode: lesson,
        onEpisodeSelected: (picked) {
          kit.log('onEpisodeSelected', {'id': picked.id});
          setState(() => _lesson = lessons.indexOf(picked));
        },
        // onEpisodeSelected follows this call and changes the lesson.
        onNextEpisode: _lesson < lessons.length - 1
            ? () => kit.log('onNextEpisode')
            : null,
        onAnalyticsEvent: kit.log,
        playerConfig: YouTubePlayerConfig(
          text: kit.text,
          playback: const PlayerPlaybackConfig(
            nextEpisodeCountdown: Duration(seconds: 10),
          ),
        ),
      ),
    );
  }
}

/// Seasons, episodes and audio languages.
class SeriesCase extends StatefulWidget {
  const SeriesCase({super.key});

  @override
  State<SeriesCase> createState() => _SeriesCaseState();
}

class _SeriesCaseState extends State<SeriesCase> {
  int _episode = 0;
  AudioTrack _audio = Samples.audioTracks.first;

  @override
  Widget build(BuildContext context) {
    final episodes = context.locale.languageCode == 'ar'
        ? Samples.episodesAr
        : Samples.episodes;
    final episode = episodes[_episode];
    return CasePage(
      title: _say(context, 'Series', 'مسلسل'),
      note: _say(
        context,
        'Two seasons, three audio tracks and two subtitle files are sent. Picking a track only tells the app; switching the sound is the app\'s job.',
        'مبعوت موسمين وتلات لغات صوت وملفين ترجمة. اختيار اللغة بيبلّغ التطبيق بس، وتغيير الصوت نفسه شغل التطبيق.',
      ),
      text: _playerText(context),
      config: (kit) => VideoConfig(
        videoUrl: episode.videoUrl!,
        title: episode.title,
        episodes: episodes,
        currentEpisode: episode,
        onEpisodeSelected: (picked) {
          kit.log('onEpisodeSelected', {'id': picked.id});
          setState(() => _episode = episodes.indexOf(picked));
        },
        // onEpisodeSelected follows this call and changes the episode.
        onNextEpisode: _episode < episodes.length - 1
            ? () => kit.log('onNextEpisode')
            : null,
        audioTracks: Samples.audioTracks,
        currentAudioTrack: _audio,
        onAudioTrackSelected: (track) {
          kit.log('onAudioTrackSelected', {'id': track.id});
          setState(() => _audio = track);
        },
        subtitles: Samples.subtitles,
        onAnalyticsEvent: kit.log,
        playerConfig: YouTubePlayerConfig(
          text: kit.text,
          playback: const PlayerPlaybackConfig(
            nextEpisodeCountdown: Duration(seconds: 10),
          ),
        ),
      ),
    );
  }
}

/// A live HLS stream.
class LiveCase extends StatelessWidget {
  const LiveCase({super.key});

  @override
  Widget build(BuildContext context) {
    return CasePage(
      title: _say(context, 'Live stream', 'بث مباشر'),
      note: _say(
        context,
        'A public test broadcast with isLive and a viewer count. It keeps its past, so you can rewind and come back with LIVE.',
        'بث تجريبي عام، ومعاه isLive وعدد المشاهدين. بيحتفظ باللي فات، فتقدر ترجّع وتعود بزرار مباشر.',
      ),
      text: _playerText(context),
      config: (kit) => VideoConfig(
        videoUrl: Samples.liveHls,
        extension: VideoFileExtension.hls,
        isLive: true,
        viewerCount: '1.2K',
        title: _say(context, 'Test broadcast', 'بث تجريبي'),
        onAnalyticsEvent: kit.log,
        playerConfig: YouTubePlayerConfig(
          text: kit.text,
          playback: const PlayerPlaybackConfig(autoPlay: true, mute: true),
        ),
      ),
    );
  }
}

/// The Quran channel, live.
class QuranChannelCase extends StatefulWidget {
  const QuranChannelCase({super.key});

  @override
  State<QuranChannelCase> createState() => _QuranChannelCaseState();
}

class _QuranChannelCaseState extends State<QuranChannelCase> {
  late Future<String> _url = fetchQuranChannelUrl();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _url,
      builder: (context, snapshot) {
        final url = snapshot.data;
        if (url == null) {
          return Scaffold(
            appBar: AppBar(
              title: Text(_say(context, 'Quran channel', 'قناة القرآن الكريم')),
            ),
            body: Center(
              child: snapshot.hasError
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _say(
                              context,
                              'Could not get the channel address.',
                              'مقدرتش أجيب رابط القناة.',
                            ),
                          ),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: () =>
                                setState(() => _url = fetchQuranChannelUrl()),
                            child: Text(
                              _say(context, 'Try again', 'جرّب تاني'),
                            ),
                          ),
                        ],
                      ),
                    )
                  : const CircularProgressIndicator(),
            ),
          );
        }
        return CasePage(
          title: _say(context, 'Quran channel', 'قناة القرآن الكريم'),
          note: _say(
            context,
            'The Quran channel, live. The address is asked for each time the page opens.',
            'قناة القرآن الكريم، مباشر. الرابط بيتطلب كل مرة الصفحة بتفتح.',
          ),
          text: _playerText(context),
          config: (kit) => VideoConfig(
            videoUrl: url,
            extension: VideoFileExtension.hls,
            isLive: true,
            // The channel's links only work for the app that was given them,
            // so the quality list read by this app cannot be opened by the
            // phone's player, and the master address lasts a few seconds.
            autoHlsQualities: false,
            freshUrl: fetchQuranChannelUrl,
            title: _say(context, 'Quran channel', 'قناة القرآن الكريم'),
            onAnalyticsEvent: kit.log,
            playerConfig: YouTubePlayerConfig(
              text: kit.text,
              playback: const PlayerPlaybackConfig(autoPlay: true),
            ),
          ),
        );
      },
    );
  }
}

/// Loading, error and the phone gestures.
class StatesCase extends StatefulWidget {
  const StatesCase({super.key});

  @override
  State<StatesCase> createState() => _StatesCaseState();
}

class _StatesCaseState extends State<StatesCase> {
  bool _broken = true;
  int _attempt = 0;

  @override
  Widget build(BuildContext context) {
    return CasePage(
      title: _say(context, 'Loading, error, gestures', 'التحميل والخطأ واللمس'),
      note: _say(
        context,
        'Start with a broken link to see the error and retry. On a phone: double-tap a side to skip, hold for 2x, and use the lock button in fullscreen.',
        'ابدأ برابط بايظ عشان تشوف الخطأ وإعادة المحاولة. على الموبايل: دوس مرتين على الجنب للتقديم، واضغط مطوّل لسرعة 2x، وزرار القفل في ملء الشاشة.',
      ),
      text: _playerText(context),
      playerKey: (_broken, _attempt),
      controls: [
        _Choice(
          _say(context, 'Broken link', 'رابط بايظ'),
          _broken,
          () => setState(() => _broken = true),
        ),
        _Choice(
          _say(context, 'Working link', 'رابط شغال'),
          !_broken,
          () => setState(() => _broken = false),
        ),
        ActionChip(
          label: Text(_say(context, 'Load again', 'حمّل من الأول')),
          onPressed: () => setState(() => _attempt++),
        ),
      ],
      config: (kit) => VideoConfig(
        videoUrl: _broken ? Samples.broken : Samples.bunny1080,
        onAnalyticsEvent: kit.log,
        playerConfig: YouTubePlayerConfig(text: kit.text),
      ),
    );
  }
}

/// The small floating player.
class MiniPlayerCase extends StatelessWidget {
  const MiniPlayerCase({super.key});

  @override
  Widget build(BuildContext context) {
    return CasePage(
      title: _say(context, 'Mini player and PiP', 'المشغل المصغّر و PiP'),
      note: _say(
        context,
        'Play, then press the mini player button. On Android and iOS, leaving the app while playing also opens PiP.',
        'شغّل الفيديو ودوس على زرار المشغل المصغّر. على أندرويد و iOS الخروج من التطبيق وهو شغال بيفتح PiP لوحده.',
      ),
      text: _playerText(context),
      config: (kit) => VideoConfig(
        videoUrl: Samples.bunny720,
        title: _say(context, 'Big Buck Bunny', 'الأرنب الكبير'),
        autoPipOnBackground: true,
        onAnalyticsEvent: kit.log,
        playerConfig: YouTubePlayerConfig(text: kit.text),
      ),
    );
  }
}

/// Arabic and English, and the direction of the timeline.
class LanguageCase extends StatefulWidget {
  const LanguageCase({super.key});

  @override
  State<LanguageCase> createState() => _LanguageCaseState();
}

class _LanguageCaseState extends State<LanguageCase> {
  bool _mirror = false;

  @override
  Widget build(BuildContext context) {
    final code = context.locale.languageCode;
    return CasePage(
      title: _say(context, 'Arabic and English', 'العربي والإنجليزي'),
      note: _say(
        context,
        'The texts and menus follow the language. The timeline stays left to right unless you mirror it.',
        'الكلام والقوايم بتمشي مع اللغة. شريط التقدم من الشمال لليمين إلا لو عكسته.',
      ),
      text: _playerText(context),
      controls: [
        _Choice('العربية', code == 'ar', () {
          context.setLocale(const Locale('ar'));
        }),
        _Choice('English', code == 'en', () {
          context.setLocale(const Locale('en'));
        }),
        _Toggle(
          _say(context, 'Mirror the timeline', 'اعكس شريط التقدم'),
          _mirror,
          (value) => setState(() => _mirror = value),
        ),
      ],
      config: (kit) => VideoConfig(
        videoUrl: Samples.bunny720,
        title: _say(context, 'Big Buck Bunny', 'الأرنب الكبير'),
        subtitles: Samples.subtitles,
        initialSubtitle: Samples.subtitles.first,
        onAnalyticsEvent: kit.log,
        playerConfig: YouTubePlayerConfig(
          text: kit.text,
          playback: PlayerPlaybackConfig(mirrorProgressBarInRtl: _mirror),
        ),
      ),
    );
  }
}

/// Your colors, icons, layout and widgets.
class CustomizeCase extends StatefulWidget {
  const CustomizeCase({super.key});

  @override
  State<CustomizeCase> createState() => _CustomizeCaseState();
}

class _CustomizeCaseState extends State<CustomizeCase> {
  BottomBarLayout _layout = BottomBarLayout.inline;
  bool _ownColor = false;
  bool _ownIcons = false;
  bool _topActions = false;
  bool _fill = false;
  bool _ownControls = false;

  static const _icons = PlayerIconConfig(
    playIcon: PlayerIcon.icon(Icons.play_circle_fill_rounded),
    pauseIcon: PlayerIcon.icon(Icons.pause_circle_filled_rounded),
    settingsIcon: PlayerIcon.icon(Icons.tune_rounded),
    fullscreenIcon: PlayerIcon.icon(Icons.open_in_full_rounded),
  );

  @override
  Widget build(BuildContext context) {
    return CasePage(
      title: _say(context, 'Your own look', 'شكلك إنت'),
      note: _say(
        context,
        'Change the layout, color and icons, or replace all the controls with your own widget.',
        'غيّر الشكل واللون والأيقونات، أو بدّل كل الأزرار بويدجت من عندك.',
      ),
      text: _playerText(context),
      playerKey: (
        _layout,
        _ownColor,
        _ownIcons,
        _topActions,
        _fill,
        _ownControls,
      ),
      controls: [
        _Choice(
          _say(context, 'One bar', 'شريط واحد'),
          _layout == BottomBarLayout.inline,
          () => setState(() => _layout = BottomBarLayout.inline),
        ),
        _Choice(
          _say(context, 'Separate pills', 'أزرار منفصلة'),
          _layout == BottomBarLayout.youtubePills,
          () => setState(() => _layout = BottomBarLayout.youtubePills),
        ),
        _Toggle(
          _say(context, 'My color', 'لوني'),
          _ownColor,
          (v) => setState(() => _ownColor = v),
        ),
        _Toggle(
          _say(context, 'My icons', 'أيقوناتي'),
          _ownIcons,
          (v) => setState(() => _ownIcons = v),
        ),
        _Toggle(
          _say(context, 'Actions on top', 'الأزرار فوق'),
          _topActions,
          (v) => setState(() => _topActions = v),
        ),
        _Toggle(
          _say(context, 'Fill the frame', 'املا الإطار'),
          _fill,
          (v) => setState(() => _fill = v),
        ),
        _Toggle(
          _say(context, 'My controls', 'أزراري أنا'),
          _ownControls,
          (v) => setState(() => _ownControls = v),
        ),
      ],
      config: (kit) => VideoConfig(
        videoUrl: Samples.bunny720,
        title: _say(context, 'Big Buck Bunny', 'الأرنب الكبير'),
        qualities: Samples.qualities,
        initialQuality: Samples.qualities[1],
        onAnalyticsEvent: kit.log,
        controlsBuilder: _ownControls
            ? (context, controller, isFullScreen) => Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: AnimatedBuilder(
                    animation: controller,
                    builder: (context, _) => FilledButton.icon(
                      icon: Icon(
                        controller.value.isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                      ),
                      label: Text(_say(context, 'My button', 'الزرار بتاعي')),
                      onPressed: () => controller.value.isPlaying
                          ? controller.pause()
                          : controller.play(),
                    ),
                  ),
                ),
              )
            : null,
        playerConfig: YouTubePlayerConfig(
          text: kit.text,
          style: PlayerStyleConfig(
            bottomBarLayout: _layout,
            videoFit: _fill ? BoxFit.cover : BoxFit.contain,
            progressBarPlayedColor: _ownColor
                ? const Color(0xFFF59E0B)
                : const PlayerStyleConfig().progressBarPlayedColor,
            icons: _ownIcons ? _icons : const PlayerIconConfig(),
          ),
          visibility: PlayerVisibilityConfig(showActionsInTopBar: _topActions),
        ),
      ),
    );
  }
}

/// Screen capture protection and caching.
class ProtectionCase extends StatefulWidget {
  const ProtectionCase({super.key});

  @override
  State<ProtectionCase> createState() => _ProtectionCaseState();
}

class _ProtectionCaseState extends State<ProtectionCase> {
  bool _protect = true;
  bool _cache = true;

  @override
  Widget build(BuildContext context) {
    return CasePage(
      title: _say(context, 'Protection and cache', 'الحماية والتخزين'),
      note: _say(
        context,
        'Try a screenshot on a real device. The cache keeps the file for the next play. Neither can be checked fully in a browser.',
        'جرّب تاخد سكرين شوت على جهاز حقيقي. التخزين بيحتفظ بالملف للمرة الجاية. الاتنين ما بيتجرّبوش بالكامل في المتصفح.',
      ),
      text: _playerText(context),
      playerKey: (_protect, _cache),
      controls: [
        _Toggle(
          _say(context, 'Block screen capture', 'امنع تصوير الشاشة'),
          _protect,
          (v) => setState(() => _protect = v),
        ),
        _Toggle(
          _say(context, 'Cache the video', 'خزّن الفيديو'),
          _cache,
          (v) => setState(() => _cache = v),
        ),
      ],
      config: (kit) => VideoConfig(
        videoUrl: Samples.recitation,
        preventScreenCapture: _protect,
        onScreenshot: () => kit.log('onScreenshot'),
        enableCache: _cache,
        onAnalyticsEvent: kit.log,
        playerConfig: YouTubePlayerConfig(text: kit.text),
      ),
    );
  }
}

/// Any link the developer types.
class OwnLinkCase extends StatefulWidget {
  const OwnLinkCase({super.key});

  @override
  State<OwnLinkCase> createState() => _OwnLinkCaseState();
}

class _OwnLinkCaseState extends State<OwnLinkCase> {
  final _field = TextEditingController();
  String _url = Samples.oceans;

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  void _play(String value) {
    final url = value.trim();
    if (url.isNotEmpty) setState(() => _url = url);
  }

  @override
  Widget build(BuildContext context) {
    return CasePage(
      title: _say(context, 'Your own link', 'رابط من عندك'),
      note: _say(
        context,
        'Paste an MP4, HLS or YouTube link and press enter.',
        'حط رابط MP4 أو HLS أو يوتيوب ودوس Enter.',
      ),
      text: _playerText(context),
      controls: [
        OutlinedButton(
          onPressed: () => _play(Samples.hlsMultiQuality),
          child: Text(
            _say(context, 'HLS with several qualities', 'HLS بجودات كتير'),
          ),
        ),
        SizedBox(
          width: 520,
          child: TextField(
            controller: _field,
            textDirection: TextDirection.ltr,
            keyboardType: TextInputType.url,
            onSubmitted: _play,
            decoration: InputDecoration(
              hintText: 'https://',
              hintTextDirection: TextDirection.ltr,
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                icon: const Icon(Icons.play_arrow_rounded),
                onPressed: () => _play(_field.text),
              ),
            ),
          ),
        ),
      ],
      config: (kit) => VideoConfig(
        videoUrl: _url,
        onAnalyticsEvent: kit.log,
        playerConfig: YouTubePlayerConfig(text: kit.text),
      ),
    );
  }
}

/// A YouTube video or broadcast, with YouTube's own controls.
class YouTubeCase extends StatelessWidget {
  final bool live;

  const YouTubeCase({super.key, this.live = false});

  @override
  Widget build(BuildContext context) {
    return CasePage(
      title: live
          ? _say(context, 'YouTube live', 'بث يوتيوب')
          : _say(context, 'YouTube video', 'فيديو يوتيوب'),
      note: _say(
        context,
        'A YouTube link is enough. The controls inside the video are YouTube\'s own.',
        'رابط يوتيوب كفاية. الأزرار جوه الفيديو بتاعة يوتيوب نفسه.',
      ),
      text: _playerText(context),
      config: (kit) => VideoConfig(
        videoUrl: live ? Samples.youtubeLive : Samples.youtube,
        isLive: live,
        viewerCount: live ? '48.2K' : null,
        aspectRatio: 16 / 9,
        onAnalyticsEvent: kit.log,
        playerConfig: YouTubePlayerConfig(text: kit.text),
      ),
    );
  }
}

/// Everything around watching: resume, skip intro, a question, a free preview,
/// a watermark and your own buttons.
class WatchFeaturesCase extends StatefulWidget {
  const WatchFeaturesCase({super.key});

  @override
  State<WatchFeaturesCase> createState() => _WatchFeaturesCaseState();
}

class _WatchFeaturesCaseState extends State<WatchFeaturesCase> {
  static const _poster = NetworkImage('https://vjs.zencdn.net/v/oceans.png');

  bool _resume = false;
  bool _intro = true;
  bool _question = false;
  bool _preview = false;
  bool _watermark = true;
  bool _buttons = true;

  @override
  Widget build(BuildContext context) {
    return CasePage(
      title: _say(context, 'Watching features', 'مميزات المشاهدة'),
      note: _say(
        context,
        'Turn each value on or off. "Resume" starts the player again, as when a viewer comes back.',
        'شغّل واقفل كل قيمة. "استكمال" بيبدأ المشغل من جديد، كإن المشاهد رجع تاني.',
      ),
      text: _playerText(context),
      playerKey: _resume,
      controls: [
        _Toggle(
          _say(context, 'Resume', 'استكمال'),
          _resume,
          (on) => setState(() => _resume = on),
        ),
        _Toggle(
          _say(context, 'Skip intro', 'تخطي المقدمة'),
          _intro,
          (on) => setState(() => _intro = on),
        ),
        _Toggle(
          _say(context, 'Question at 0:15', 'سؤال عند 0:15'),
          _question,
          (on) => setState(() => _question = on),
        ),
        _Toggle(
          _say(context, 'Free preview 0:20', 'معاينة مجانية 0:20'),
          _preview,
          (on) => setState(() => _preview = on),
        ),
        _Toggle(
          _say(context, 'Watermark', 'علامة مائية'),
          _watermark,
          (on) => setState(() => _watermark = on),
        ),
        _Toggle(
          _say(context, 'My buttons', 'أزراري'),
          _buttons,
          (on) => setState(() => _buttons = on),
        ),
      ],
      config: (kit) => VideoConfig(
        videoUrl: Samples.oceans,
        title: _say(context, 'The ocean', 'المحيط'),
        poster: _poster,
        startAt: _resume ? const Duration(seconds: 24) : null,
        onProgress: (position, total) {
          if (position.inSeconds % 5 == 0) {
            kit.log('onProgress', {
              'at': position.inSeconds,
              'of': total.inSeconds,
            });
          }
        },
        onCompleted: () => kit.log('onCompleted'),
        skipIntro: _intro
            ? const SkipRange(Duration(seconds: 2), Duration(seconds: 12))
            : null,
        cues: _question
            ? [
                VideoCue(
                  at: const Duration(seconds: 15),
                  builder: (context, resume) => _Question(
                    onAnswer: (answer) {
                      kit.log('answer', {'picked': answer});
                      resume();
                    },
                  ),
                ),
              ]
            : null,
        preview: _preview
            ? FreePreview(
                until: const Duration(seconds: 20),
                // Stands for your payment screen: here it just unlocks.
                onLocked: () {
                  kit.log('onLocked');
                  setState(() => _preview = false);
                },
              )
            : null,
        watermark: _watermark
            ? const VideoWatermark('user@example.com · ID 4821')
            : null,
        seekThumbnail: (position) => _poster,
        buttons: _buttons
            ? [
                PlayerButton(
                  icon: Icons.download_rounded,
                  label: _say(context, 'Download', 'تحميل'),
                  onTap: () => kit.log('download'),
                ),
                PlayerButton(
                  icon: Icons.share_rounded,
                  label: _say(context, 'Share', 'مشاركة'),
                  onTap: () => kit.log('share'),
                ),
              ]
            : null,
        onAnalyticsEvent: kit.log,
        // preview: null and the like must really clear, so the case builds a
        // whole config each time instead of copying one.
        playerConfig: YouTubePlayerConfig(text: kit.text),
      ),
    );
  }
}

/// A sample question. The content of a cue is entirely yours.
class _Question extends StatelessWidget {
  final ValueChanged<String> onAnswer;

  const _Question({required this.onAnswer});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: SizedBox(
          width: 240,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              Text(
                _say(
                  context,
                  'Which widget stacks children vertically?',
                  'أنهي Widget بيرتب تحت بعض؟',
                ),
                textAlign: TextAlign.center,
              ),
              for (final answer in const ['Row', 'Column', 'Stack'])
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.tonal(
                    onPressed: () => onAnswer(answer),
                    child: Text(answer),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Buttons of the app that drive the player.
class ControllerCase extends StatefulWidget {
  const ControllerCase({super.key});

  @override
  State<ControllerCase> createState() => _ControllerCaseState();
}

class _ControllerCaseState extends State<ControllerCase> {
  final _player = AdaptivePlayerController();

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CasePage(
      title: _say(context, 'Control from outside', 'تحكم من برة'),
      note: _say(
        context,
        'These buttons belong to the app, not to the player.',
        'الأزرار دي بتاعة التطبيق مش بتاعة المشغل.',
      ),
      text: _playerText(context),
      controls: [
        ListenableBuilder(
          listenable: _player,
          builder: (context, _) => Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton(
                onPressed: _player.isPlaying ? _player.pause : _player.play,
                child: Text(
                  _player.isPlaying
                      ? _say(context, 'Pause', 'إيقاف')
                      : _say(context, 'Play', 'تشغيل'),
                ),
              ),
              OutlinedButton(
                onPressed: _player.toggleMute,
                child: Text(
                  _player.isMuted
                      ? _say(context, 'Unmute', 'تشغيل الصوت')
                      : _say(context, 'Mute', 'كتم'),
                ),
              ),
              OutlinedButton(
                onPressed: () => _player.seekTo(
                  _player.position + const Duration(seconds: 10),
                ),
                child: Text(_say(context, '+10 seconds', '+10 ثواني')),
              ),
              OutlinedButton(
                onPressed: () => _player.setSpeed(_player.speed == 1 ? 1.5 : 1),
                child: Text('${_player.speed}x'),
              ),
              Text(
                '${_player.position.inSeconds} / ${_player.duration.inSeconds}',
                textDirection: TextDirection.ltr,
              ),
            ],
          ),
        ),
      ],
      config: (kit) => VideoConfig(
        videoUrl: Samples.bunny720,
        controller: _player,
        onAnalyticsEvent: kit.log,
        playerConfig: YouTubePlayerConfig(text: kit.text),
      ),
    );
  }
}

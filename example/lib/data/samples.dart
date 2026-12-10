import 'package:adaptive_video_player/adaptive_video_player.dart';

/// Public sample media used by the example pages.
///
/// In a real app every value here comes from your own server.
abstract final class Samples {
  static const bunny360 =
      'https://dash.akamaized.net/akamai/bbb_30fps/bbb_30fps_640x360_1000k.mp4';
  static const bunny720 =
      'https://dash.akamaized.net/akamai/bbb_30fps/bbb_30fps_1280x720_4000k.mp4';
  static const bunny1080 =
      'https://dash.akamaized.net/akamai/bbb_30fps/bbb_30fps_1920x1080_8000k.mp4';
  static const oceans = 'https://vjs.zencdn.net/v/oceans.mp4';
  static const recitation = 'https://upload.mp3quran.net/group1_pbuh/maher.mp4';
  static const liveHls =
      'https://demo.unified-streaming.com/k8s/live/stable/live.isml/.m3u8';
  // A master playlist with several qualities: the player lists them by itself.
  static const hlsMultiQuality =
      'https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8';
  static const bunnyPicture =
      'https://upload.wikimedia.org/wikipedia/commons/c/c5/Big_buck_bunny_poster_big.jpg';
  static const oceansPicture = 'https://vjs.zencdn.net/v/oceans.png';
  static const broken = 'https://example.com/missing-video.mp4';
  static const youtube = 'https://www.youtube.com/watch?v=aqz-KE-bpKQ';
  // A broadcaster gets a new link when it restarts its stream, so replace this
  // one if YouTube says the video is unavailable.
  static const youtubeLive = 'https://www.youtube.com/watch?v=4t4AQ15yj1M';

  static const qualities = [
    VideoQuality(title: '1080p', url: bunny1080, note: 'HD'),
    VideoQuality(title: '720p', url: bunny720, note: 'HD'),
    VideoQuality(title: '360p', url: bunny360),
  ];

  static final subtitles = [
    SubtitleTrack.fromAsset(
      id: 'ar',
      title: 'العربية',
      assetPath: 'assets/subtitles/avengers_endgame_ar.srt',
    ),
    const SubtitleTrack(
      id: 'en',
      title: 'English',
      content: '''
1
00:00:00,500 --> 00:00:05,000
This line comes from your subtitle file.

2
00:00:05,500 --> 00:00:12,000
Change the language from the CC button.

3
00:00:12,500 --> 00:00:30,000
The text moves up while the controls are showing.
''',
    ),
  ];

  static const chapters = [
    VideoChapter(title: 'Introduction', startTime: Duration.zero),
    VideoChapter(title: 'Setup', startTime: Duration(minutes: 1, seconds: 30)),
    VideoChapter(title: 'Practice', startTime: Duration(minutes: 4)),
    VideoChapter(title: 'Summary', startTime: Duration(minutes: 8)),
  ];

  static const chaptersAr = [
    VideoChapter(title: 'المقدمة', startTime: Duration.zero),
    VideoChapter(
      title: 'التجهيز',
      startTime: Duration(minutes: 1, seconds: 30),
    ),
    VideoChapter(title: 'التطبيق', startTime: Duration(minutes: 4)),
    VideoChapter(title: 'الملخص', startTime: Duration(minutes: 8)),
  ];

  static const lessons = [
    VideoEpisode(
      id: 'lesson-1',
      number: 1,
      title: 'Getting started',
      duration: Duration(minutes: 9, seconds: 56),
      watchedProgress: 1,
      thumbnailUrl: bunnyPicture,
      videoUrl: bunny720,
    ),
    VideoEpisode(
      id: 'lesson-2',
      number: 2,
      title: 'First project',
      duration: Duration(seconds: 46),
      thumbnailUrl: oceansPicture,
      videoUrl: oceans,
    ),
    VideoEpisode(
      id: 'lesson-3',
      number: 3,
      title: 'Going further',
      duration: Duration(minutes: 9, seconds: 56),
      thumbnailUrl: bunnyPicture,
      videoUrl: bunny360,
    ),
  ];

  static const lessonsAr = [
    VideoEpisode(
      id: 'lesson-1',
      number: 1,
      title: 'البداية',
      duration: Duration(minutes: 9, seconds: 56),
      watchedProgress: 1,
      thumbnailUrl: bunnyPicture,
      videoUrl: bunny720,
    ),
    VideoEpisode(
      id: 'lesson-2',
      number: 2,
      title: 'أول مشروع',
      duration: Duration(seconds: 46),
      thumbnailUrl: oceansPicture,
      videoUrl: oceans,
    ),
    VideoEpisode(
      id: 'lesson-3',
      number: 3,
      title: 'خطوة أبعد',
      duration: Duration(minutes: 9, seconds: 56),
      thumbnailUrl: bunnyPicture,
      videoUrl: bunny360,
    ),
  ];

  static const episodes = [
    VideoEpisode(
      id: 's1e1',
      number: 1,
      title: 'The meadow',
      description: 'A quiet morning that does not stay quiet.',
      duration: Duration(minutes: 9, seconds: 56),
      watchedProgress: 0.4,
      thumbnailUrl: bunnyPicture,
      videoUrl: bunny720,
      extra: {'season': '1'},
    ),
    VideoEpisode(
      id: 's1e2',
      number: 2,
      title: 'The ocean',
      description: 'Life along the coast.',
      duration: Duration(seconds: 46),
      thumbnailUrl: oceansPicture,
      videoUrl: oceans,
      extra: {'season': '1'},
    ),
    VideoEpisode(
      id: 's2e1',
      number: 3,
      title: 'The return',
      description: 'The second season opens back in the meadow.',
      duration: Duration(minutes: 9, seconds: 56),
      videoUrl: bunny1080,
      extra: {'season': '2'},
    ),
  ];

  static const episodesAr = [
    VideoEpisode(
      id: 's1e1',
      number: 1,
      title: 'المرعى',
      description: 'صباح هادي مش هيفضل هادي.',
      duration: Duration(minutes: 9, seconds: 56),
      watchedProgress: 0.4,
      thumbnailUrl: bunnyPicture,
      videoUrl: bunny720,
      extra: {'season': '1'},
    ),
    VideoEpisode(
      id: 's1e2',
      number: 2,
      title: 'المحيط',
      description: 'الحياة على الساحل.',
      duration: Duration(seconds: 46),
      thumbnailUrl: oceansPicture,
      videoUrl: oceans,
      extra: {'season': '1'},
    ),
    VideoEpisode(
      id: 's2e1',
      number: 3,
      title: 'الرجوع',
      description: 'الموسم التاني بيبدأ في المرعى من تاني.',
      duration: Duration(minutes: 9, seconds: 56),
      videoUrl: bunny1080,
      extra: {'season': '2'},
    ),
  ];

  static const audioTracks = [
    AudioTrack(
      id: 'en',
      label: 'English',
      language: 'en',
      isOriginal: true,
      isDefault: true,
    ),
    AudioTrack(id: 'ar', label: 'العربية', language: 'ar'),
    AudioTrack(
      id: 'en-ad',
      label: 'English (audio description)',
      language: 'en',
      isAudioDescription: true,
    ),
  ];
}

import 'package:flutter/widgets.dart';

import '../../core/constants/player_strings.dart';

/// Configuration model for player localization, text labels, and error messages (SRP).
///
/// Labels default to English. In an Arabic app the player shows its built-in
/// Arabic wording for every label you did not set. Host applications can supply any language, text direction, or wording they need
/// via [PlayerTextConfig], [PlayerTextConfig.fromMap], or [PlayerTextConfig.dynamic].
class PlayerTextConfig {
  /// Optional ISO language code (e.g. 'en', 'ar', 'fr', 'es', 'tr', 'de', 'ur')
  final String? languageCode;

  /// Optional explicit text direction for menus, controls, and overlays
  final TextDirection? textDirection;

  /// Text for invalid YouTube URL error
  final String invalidYoutubeUrlText;

  /// Label of the button on the error screen
  final String retryText;

  /// Text for video load failed error
  final String videoLoadFailedText;

  /// Text for video unavailable error
  final String videoUnavailableText;

  /// Text for video not compatible error
  final String videoNotCompatibleText;

  /// Text for video cannot be loaded due to security policy
  final String videoCannotBeLoadedSecurityPolicyText;

  /// Text for player settings title
  final String playerSettingsText;

  /// Text for auto play setting
  final String autoPlayText;

  /// Text for loop video setting
  final String loopVideoText;

  /// Text for force HD quality setting
  final String forceHdQualityText;

  /// Text for enable captions setting
  final String enableCaptionsText;

  /// Text for mute audio setting / tooltip
  final String muteAudioText;

  /// Text for unmute audio setting / tooltip
  final String unmuteAudioText;

  /// Text when no video qualities are available
  final String noQualitiesAvailableText;

  /// Text when no subtitles are available
  final String noSubtitlesAvailableText;

  /// Text for quality setting title
  final String qualityText;

  /// Text for subtitles setting title
  final String subtitlesText;

  /// Text for playback speed setting title
  final String playbackSpeedText;

  /// Text for normal 1.0x playback speed
  final String normalSpeedText;

  /// Text for auto quality
  final String autoText;

  /// Text for off subtitle
  final String offText;

  /// Value of the loop row when it is on.
  final String loopOnText;

  /// Value of the loop row when it is off.
  final String loopOffText;

  /// Tooltip / label for skip backward button
  final String skipBackwardText;

  /// Tooltip / label for skip forward button
  final String skipForwardText;

  /// Tooltip / label for miniplayer (PiP) button
  final String miniPlayerText;

  /// Button label to restore player from miniplayer
  final String restorePlayerText;

  /// Tooltip for expanding miniplayer
  final String expandPlayerText;

  /// Tooltip for closing miniplayer
  final String closeMiniPlayerText;

  /// Tooltip / label for play button
  final String playText;

  /// Tooltip / label for pause button
  final String pauseText;

  /// Tooltip / label for stop button
  final String stopVideoText;

  /// Tooltip / label for fullscreen button
  final String fullscreenText;

  /// Tooltip / label for exit fullscreen button
  final String exitFullscreenText;

  /// Badge text for live stream indicator
  final String liveText;

  /// Button text to switch to live stream
  final String goLiveText;

  /// Badge text for hold-to-2x speed indicator
  final String speed2xText;

  /// Tooltip / label for back button
  final String backText;

  /// Tooltip / label for volume slider / button
  final String volumeText;

  /// Tooltip / label for episodes button & menu
  final String episodesText;

  /// Tooltip / label for next episode button
  final String nextEpisodeText;

  /// Label for audio track menu
  final String audioText;

  /// Badge text for currently active / playing episode
  final String nowPlayingText;

  /// Label for audio description
  final String audioDescriptionText;

  /// Label for audio & subtitles button
  final String audioAndSubtitlesText;

  /// Button that keeps the credits playing
  final String watchCreditsText;

  /// Asks to resume; the saved time follows it
  final String stoppedAtText;

  /// Button that continues from the saved time
  final String resumeText;

  /// Button that plays from the beginning
  final String startOverText;

  /// Button that jumps over the intro
  final String skipIntroText;

  /// Lock screen after the free preview
  final String previewEndedText;

  /// Button on the lock screen
  final String subscribeText;

  /// Button on the end screen
  final String replayText;

  /// Button that closes a sheet or screen
  final String closeText;

  /// Search button of a feed
  final String searchText;

  /// Like button of a feed
  final String likeText;

  /// Save button of a feed
  final String saveText;

  /// Save button once saved
  final String savedText;

  /// Share button of a feed
  final String shareText;

  /// Message button of a feed
  final String messageText;

  /// Follow button of a channel
  final String followText;

  /// Follow button once following
  final String followingText;

  /// Title and button of the comments
  final String commentsText;

  /// Shown for a video with no comments
  final String noCommentsText;

  /// Hint of the comment field
  final String writeCommentText;

  /// Send button
  final String sendText;

  /// Over a comment on its way
  final String sendingText;

  /// Hint of the story reply field
  final String replyStoryText;

  /// "{done} of {total} done".
  final String completedCountText;

  /// "Ad".
  final String adText;

  /// "Skip ad".
  final String skipAdText;

  /// "Skip in {seconds}".
  final String skipAdInText;

  /// "Download".
  final String downloadText;

  /// "Downloading {percent}%".
  final String downloadingText;

  /// "Downloaded".
  final String downloadedText;

  /// "Download failed".
  final String downloadFailedText;

  /// "Delete download".
  final String removeDownloadText;

  /// "Play on TV".
  final String castText;

  /// "Playing on {device}".
  final String castingToText;

  /// "Stop casting".
  final String stopCastingText;

  /// "No devices found".
  final String noDevicesText;

  /// "This device is not allowed to play this video".
  final String deviceNotAllowedText;

  /// "Lock screen".
  final String lockScreenText;

  /// "Screen locked".
  final String screenLockedText;

  /// "Tap to unlock".
  final String tapToUnlockText;

  /// "Default".
  final String defaultTrackText;

  /// Word shown before a season number
  final String seasonText;

  /// Previous button of the web picture-in-picture window
  final String previousText;

  /// Next button of the web picture-in-picture window
  final String nextText;

  /// Button that folds the web picture-in-picture window
  final String minimizeText;

  /// Message when WebView2 is missing on Windows
  final String webViewRequiredText;

  /// Button that opens the WebView2 download page
  final String downloadWebViewText;

  /// Creates a player text configuration with default English labels.
  const PlayerTextConfig({
    this.languageCode,
    this.textDirection,
    this.invalidYoutubeUrlText = PlayerStrings.invalidYoutubeUrl,
    this.retryText = PlayerStrings.retry,
    this.videoLoadFailedText = PlayerStrings.loadFailed,
    this.videoUnavailableText = PlayerStrings.videoUnavailable,
    this.videoNotCompatibleText = PlayerStrings.videoNotCompatible,
    this.videoCannotBeLoadedSecurityPolicyText =
        PlayerStrings.securityPolicyBlocked,
    this.playerSettingsText = PlayerStrings.playerSettings,
    this.autoPlayText = PlayerStrings.autoPlay,
    this.loopVideoText = PlayerStrings.loopVideo,
    this.forceHdQualityText = PlayerStrings.forceHdQuality,
    this.enableCaptionsText = PlayerStrings.enableCaptions,
    this.muteAudioText = PlayerStrings.muteAudio,
    this.unmuteAudioText = PlayerStrings.unmuteAudio,
    this.noQualitiesAvailableText = PlayerStrings.noQualitiesAvailable,
    this.noSubtitlesAvailableText = PlayerStrings.noSubtitlesAvailable,
    this.qualityText = 'Quality',
    this.subtitlesText = PlayerStrings.subtitles,
    this.playbackSpeedText = PlayerStrings.playbackSpeed,
    this.normalSpeedText = PlayerStrings.normal,
    this.autoText = PlayerStrings.auto,
    this.offText = PlayerStrings.off,
    this.loopOnText = 'On',
    this.loopOffText = 'Off',
    this.skipBackwardText = 'Rewind 10s',
    this.skipForwardText = 'Forward 10s',
    this.miniPlayerText = PlayerStrings.miniPlayer,
    this.restorePlayerText = 'Restore Player',
    this.expandPlayerText = PlayerStrings.expand,
    this.closeMiniPlayerText = PlayerStrings.closeMiniPlayer,
    this.playText = PlayerStrings.play,
    this.pauseText = PlayerStrings.pause,
    this.stopVideoText = PlayerStrings.stop,
    this.fullscreenText = PlayerStrings.fullscreen,
    this.exitFullscreenText = PlayerStrings.exitFullscreen,
    this.liveText = PlayerStrings.live,
    this.goLiveText = 'GO LIVE',
    this.speed2xText = '2x',
    this.backText = 'Back',
    this.volumeText = PlayerStrings.volume,
    this.episodesText = 'Episodes',
    this.nextEpisodeText = 'Next Episode',
    this.audioText = 'Audio',
    this.nowPlayingText = 'Now Playing',
    this.audioDescriptionText = 'Audio Description',
    this.audioAndSubtitlesText = 'Audio & Subtitles',
    this.watchCreditsText = 'Watch credits',
    this.stoppedAtText = 'Stopped at',
    this.resumeText = 'Resume',
    this.startOverText = 'Start over',
    this.skipIntroText = 'Skip intro',
    this.previewEndedText = 'The free preview has ended',
    this.subscribeText = 'Subscribe to continue',
    this.replayText = 'Replay',
    this.closeText = 'Close',
    this.searchText = 'Search',
    this.likeText = 'Like',
    this.saveText = 'Save',
    this.savedText = 'Saved',
    this.shareText = 'Share',
    this.messageText = 'Message',
    this.followText = 'Follow',
    this.followingText = 'Following',
    this.commentsText = 'Comments',
    this.noCommentsText = 'No comments yet',
    this.writeCommentText = 'Write a comment',
    this.sendText = 'Send',
    this.sendingText = 'Sending…',
    this.replyStoryText = 'Reply to the story',
    this.completedCountText = '{done} of {total} done',
    this.adText = 'Ad',
    this.skipAdText = 'Skip ad',
    this.skipAdInText = 'Skip in {seconds}',
    this.downloadText = 'Download',
    this.downloadingText = 'Downloading {percent}%',
    this.downloadedText = 'Downloaded',
    this.downloadFailedText = 'Download failed',
    this.removeDownloadText = 'Delete download',
    this.castText = 'Play on TV',
    this.castingToText = 'Playing on {device}',
    this.stopCastingText = 'Stop casting',
    this.noDevicesText = 'No devices found',
    this.deviceNotAllowedText = 'This device is not allowed to play this video',
    this.lockScreenText = 'Lock screen',
    this.screenLockedText = 'Screen locked',
    this.tapToUnlockText = 'Tap to unlock',
    this.defaultTrackText = 'Default',
    this.seasonText = 'Season',
    this.previousText = 'Previous',
    this.nextText = 'Next',
    this.minimizeText = 'Minimize',
    this.webViewRequiredText =
        'Microsoft Edge WebView2 Runtime is required for YouTube playback on Windows.',
    this.downloadWebViewText = 'Download WebView2 Runtime',
  });

  /// Explicit English (LTR) localization constructor.
  const PlayerTextConfig.english({
    String? languageCode = 'en',
    TextDirection? textDirection = TextDirection.ltr,
    String invalidYoutubeUrlText = 'Invalid YouTube URL',
    String retryText = 'Retry',
    String videoLoadFailedText = 'Failed to load video',
    String videoUnavailableText = 'Video unavailable',
    String videoNotCompatibleText = 'Video format not compatible',
    String videoCannotBeLoadedSecurityPolicyText =
        'Video cannot be loaded due to security policy',
    String playerSettingsText = 'Settings',
    String autoPlayText = 'Auto Play',
    String loopVideoText = 'Loop',
    String forceHdQualityText = 'Force HD Quality',
    String enableCaptionsText = 'Enable Captions',
    String muteAudioText = 'Mute Audio',
    String unmuteAudioText = 'Unmute Audio',
    String noQualitiesAvailableText = 'No qualities available',
    String noSubtitlesAvailableText = 'No subtitles available',
    String qualityText = 'Quality',
    String subtitlesText = 'Subtitles',
    String playbackSpeedText = 'Speed',
    String normalSpeedText = 'Normal',
    String autoText = 'Auto',
    String offText = 'Off',
    String loopOnText = 'On',
    String loopOffText = 'Off',
    String skipBackwardText = 'Rewind 10s',
    String skipForwardText = 'Forward 10s',
    String miniPlayerText = 'Miniplayer',
    String restorePlayerText = 'Restore Player',
    String expandPlayerText = 'Expand player',
    String closeMiniPlayerText = 'Close miniplayer',
    String playText = 'Play',
    String pauseText = 'Pause',
    String stopVideoText = 'Stop',
    String fullscreenText = 'Fullscreen',
    String exitFullscreenText = 'Exit Fullscreen',
    String liveText = 'LIVE',
    String goLiveText = 'GO LIVE',
    String speed2xText = '2x',
    String backText = 'Back',
    String volumeText = 'Volume',
  }) : this(
         languageCode: languageCode,
         textDirection: textDirection,
         invalidYoutubeUrlText: invalidYoutubeUrlText,
         retryText: retryText,
         videoLoadFailedText: videoLoadFailedText,
         videoUnavailableText: videoUnavailableText,
         videoNotCompatibleText: videoNotCompatibleText,
         videoCannotBeLoadedSecurityPolicyText:
             videoCannotBeLoadedSecurityPolicyText,
         playerSettingsText: playerSettingsText,
         autoPlayText: autoPlayText,
         loopVideoText: loopVideoText,
         forceHdQualityText: forceHdQualityText,
         enableCaptionsText: enableCaptionsText,
         muteAudioText: muteAudioText,
         unmuteAudioText: unmuteAudioText,
         noQualitiesAvailableText: noQualitiesAvailableText,
         noSubtitlesAvailableText: noSubtitlesAvailableText,
         qualityText: qualityText,
         subtitlesText: subtitlesText,
         playbackSpeedText: playbackSpeedText,
         normalSpeedText: normalSpeedText,
         autoText: autoText,
         offText: offText,
         loopOnText: loopOnText,
         loopOffText: loopOffText,
         skipBackwardText: skipBackwardText,
         skipForwardText: skipForwardText,
         miniPlayerText: miniPlayerText,
         restorePlayerText: restorePlayerText,
         expandPlayerText: expandPlayerText,
         closeMiniPlayerText: closeMiniPlayerText,
         playText: playText,
         pauseText: pauseText,
         stopVideoText: stopVideoText,
         fullscreenText: fullscreenText,
         exitFullscreenText: exitFullscreenText,
         liveText: liveText,
         goLiveText: goLiveText,
         speed2xText: speed2xText,
         backText: backText,
         volumeText: volumeText,
       );

  /// The built-in Arabic wording (RTL). The player uses it on its own for any
  /// text left at its English default when the language is Arabic.
  const PlayerTextConfig.arabic({
    String? languageCode = 'ar',
    TextDirection? textDirection = TextDirection.rtl,
    String invalidYoutubeUrlText = 'رابط يوتيوب غير صالح',
    String retryText = 'إعادة المحاولة',
    String videoLoadFailedText = 'فشل تحميل الفيديو',
    String videoUnavailableText = 'الفيديو غير متاح',
    String videoNotCompatibleText = 'صيغة الفيديو غير مدعومة',
    String videoCannotBeLoadedSecurityPolicyText =
        'تعذر تحميل الفيديو بسبب سياسة الأمان',
    String playerSettingsText = 'الإعدادات',
    String autoPlayText = 'التشغيل التلقائي',
    String loopVideoText = 'التكرار',
    String forceHdQualityText = 'فرض جودة عالية HD',
    String enableCaptionsText = 'تفعيل الترجمة',
    String muteAudioText = 'كتم الصوت',
    String unmuteAudioText = 'إلغاء كتم الصوت',
    String noQualitiesAvailableText = 'لا توجد جودات متاحة',
    String noSubtitlesAvailableText = 'لا توجد ترجمات متاحة',
    String qualityText = 'الجودة',
    String subtitlesText = 'الترجمة',
    String playbackSpeedText = 'السرعة',
    String normalSpeedText = 'عادي',
    String autoText = 'تلقائي',
    String offText = 'بدون',
    String loopOnText = 'نعم',
    String loopOffText = 'لا',
    String skipBackwardText = 'تأخير 10 ثواني',
    String skipForwardText = 'تقديم 10 ثواني',
    String miniPlayerText = 'المشغل المصغر',
    String restorePlayerText = 'استعادة المشغل',
    String expandPlayerText = 'تكبير المشغل',
    String closeMiniPlayerText = 'إغلاق المشغل المصغر',
    String playText = 'تشغيل',
    String pauseText = 'إيقاف مؤقت',
    String stopVideoText = 'إيقاف',
    String fullscreenText = 'ملء الشاشة',
    String exitFullscreenText = 'إنهاء ملء الشاشة',
    String liveText = 'مباشر',
    String goLiveText = 'البث المباشر',
    String speed2xText = '2x',
    String backText = 'رجوع',
    String volumeText = 'مستوى الصوت',
    String episodesText = 'الحلقات',
    String nextEpisodeText = 'الحلقة التالية',
    String audioText = 'الصوت',
    String nowPlayingText = 'يعرض الآن',
    String audioDescriptionText = 'الوصف الصوتي',
    String audioAndSubtitlesText = 'الصوت والترجمة',
    String watchCreditsText = 'مشاهدة الشارة',
    String stoppedAtText = 'توقفت عند',
    String resumeText = 'متابعة',
    String startOverText = 'من البداية',
    String skipIntroText = 'تخطي المقدمة',
    String previewEndedText = 'انتهى المقطع المجاني',
    String subscribeText = 'اشترك للمتابعة',
    String replayText = 'إعادة',
    String closeText = 'إغلاق',
    String searchText = 'بحث',
    String likeText = 'إعجاب',
    String saveText = 'حفظ',
    String savedText = 'محفوظ',
    String shareText = 'مشاركة',
    String messageText = 'رسالة',
    String followText = 'متابعة',
    String followingText = 'تتابعه',
    String commentsText = 'التعليقات',
    String noCommentsText = 'لا توجد تعليقات بعد',
    String writeCommentText = 'اكتب تعليقاً',
    String sendText = 'إرسال',
    String sendingText = 'جارٍ الإرسال…',
    String replyStoryText = 'رد على القصة',
    String completedCountText = '{done} من {total} مكتملة',
    String adText = 'إعلان',
    String skipAdText = 'تخطي الإعلان',
    String skipAdInText = 'تخطي بعد {seconds}',
    String downloadText = 'تنزيل',
    String downloadingText = 'جارٍ التنزيل {percent}%',
    String downloadedText = 'تم التنزيل',
    String downloadFailedText = 'فشل التنزيل',
    String removeDownloadText = 'حذف التنزيل',
    String castText = 'العرض على التلفزيون',
    String castingToText = 'يُعرض على {device}',
    String stopCastingText = 'إيقاف العرض',
    String noDevicesText = 'لا توجد أجهزة',
    String deviceNotAllowedText = 'هذا الجهاز غير مسموح له بتشغيل الفيديو',
    String lockScreenText = 'قفل الشاشة',
    String screenLockedText = 'الشاشة مقفلة',
    String tapToUnlockText = 'اضغط لفك القفل',
    String defaultTrackText = 'افتراضي',
    String seasonText = 'موسم',
    String previousText = 'السابق',
    String nextText = 'التالي',
    String minimizeText = 'تصغير',
    String webViewRequiredText =
        'تشغيل يوتيوب على ويندوز يحتاج إلى Microsoft Edge WebView2 Runtime.',
    String downloadWebViewText = 'تنزيل WebView2 Runtime',
  }) : this(
         languageCode: languageCode,
         textDirection: textDirection,
         invalidYoutubeUrlText: invalidYoutubeUrlText,
         retryText: retryText,
         videoLoadFailedText: videoLoadFailedText,
         videoUnavailableText: videoUnavailableText,
         videoNotCompatibleText: videoNotCompatibleText,
         videoCannotBeLoadedSecurityPolicyText:
             videoCannotBeLoadedSecurityPolicyText,
         playerSettingsText: playerSettingsText,
         autoPlayText: autoPlayText,
         loopVideoText: loopVideoText,
         forceHdQualityText: forceHdQualityText,
         enableCaptionsText: enableCaptionsText,
         muteAudioText: muteAudioText,
         unmuteAudioText: unmuteAudioText,
         noQualitiesAvailableText: noQualitiesAvailableText,
         noSubtitlesAvailableText: noSubtitlesAvailableText,
         qualityText: qualityText,
         subtitlesText: subtitlesText,
         playbackSpeedText: playbackSpeedText,
         normalSpeedText: normalSpeedText,
         autoText: autoText,
         offText: offText,
         loopOnText: loopOnText,
         loopOffText: loopOffText,
         skipBackwardText: skipBackwardText,
         skipForwardText: skipForwardText,
         miniPlayerText: miniPlayerText,
         restorePlayerText: restorePlayerText,
         expandPlayerText: expandPlayerText,
         closeMiniPlayerText: closeMiniPlayerText,
         playText: playText,
         pauseText: pauseText,
         stopVideoText: stopVideoText,
         fullscreenText: fullscreenText,
         exitFullscreenText: exitFullscreenText,
         liveText: liveText,
         goLiveText: goLiveText,
         speed2xText: speed2xText,
         backText: backText,
         volumeText: volumeText,
         episodesText: episodesText,
         nextEpisodeText: nextEpisodeText,
         audioText: audioText,
         nowPlayingText: nowPlayingText,
         audioDescriptionText: audioDescriptionText,
         audioAndSubtitlesText: audioAndSubtitlesText,
         watchCreditsText: watchCreditsText,
         stoppedAtText: stoppedAtText,
         resumeText: resumeText,
         startOverText: startOverText,
         skipIntroText: skipIntroText,
         previewEndedText: previewEndedText,
         subscribeText: subscribeText,
         replayText: replayText,
         closeText: closeText,
         searchText: searchText,
         likeText: likeText,
         saveText: saveText,
         savedText: savedText,
         shareText: shareText,
         messageText: messageText,
         followText: followText,
         followingText: followingText,
         commentsText: commentsText,
         noCommentsText: noCommentsText,
         writeCommentText: writeCommentText,
         sendText: sendText,
         sendingText: sendingText,
         replyStoryText: replyStoryText,
         completedCountText: completedCountText,
         adText: adText,
         skipAdText: skipAdText,
         skipAdInText: skipAdInText,
         downloadText: downloadText,
         downloadingText: downloadingText,
         downloadedText: downloadedText,
         downloadFailedText: downloadFailedText,
         removeDownloadText: removeDownloadText,
         castText: castText,
         castingToText: castingToText,
         stopCastingText: stopCastingText,
         noDevicesText: noDevicesText,
         deviceNotAllowedText: deviceNotAllowedText,
         lockScreenText: lockScreenText,
         screenLockedText: screenLockedText,
         tapToUnlockText: tapToUnlockText,
         defaultTrackText: defaultTrackText,
         seasonText: seasonText,
         previousText: previousText,
         nextText: nextText,
         minimizeText: minimizeText,
         webViewRequiredText: webViewRequiredText,
         downloadWebViewText: downloadWebViewText,
       );

  /// Deprecated convenience constructor.
  /// To localize into Spanish, provide Spanish translations in your app via [PlayerTextConfig.fromMap].
  @Deprecated(
    'Use app-level language files (see example). Package defaults strictly to English.',
  )
  const PlayerTextConfig.spanish({
    String? languageCode = 'es',
    TextDirection? textDirection = TextDirection.ltr,
    String invalidYoutubeUrlText = 'URL de YouTube no válida',
    String retryText = 'Reintentar',
    String videoLoadFailedText = 'Error al cargar el vídeo',
    String videoUnavailableText = 'Vídeo no disponible',
    String videoNotCompatibleText = 'Formato de vídeo no compatible',
    String videoCannotBeLoadedSecurityPolicyText =
        'No se puede cargar el vídeo debido a la política de seguridad',
    String playerSettingsText = 'Ajustes',
    String autoPlayText = 'Reproducción automática',
    String loopVideoText = 'Repetir',
    String forceHdQualityText = 'Forzar calidad HD',
    String enableCaptionsText = 'Activar subtítulos',
    String muteAudioText = 'Silenciar audio',
    String unmuteAudioText = 'Activar audio',
    String noQualitiesAvailableText = 'No hay calidades disponibles',
    String noSubtitlesAvailableText = 'No hay subtítulos disponibles',
    String qualityText = 'Calidad',
    String subtitlesText = 'Subtítulos',
    String playbackSpeedText = 'Velocidad',
    String normalSpeedText = 'Normal',
    String autoText = 'Automático',
    String offText = 'Desactivado',
    String loopOnText = 'Activado',
    String loopOffText = 'Desactivado',
    String skipBackwardText = 'Retroceder 10s',
    String skipForwardText = 'Avanzar 10s',
    String miniPlayerText = 'Minirreproductor',
    String restorePlayerText = 'Restaurar reproductor',
    String expandPlayerText = 'Expandir reproductor',
    String closeMiniPlayerText = 'Cerrar minirreproductor',
    String playText = 'Reproducir',
    String pauseText = 'Pausar',
    String fullscreenText = 'Pantalla completa',
    String exitFullscreenText = 'Salir de pantalla completa',
    String liveText = 'EN DIRECTO',
    String goLiveText = 'IR AL DIRECTO',
    String speed2xText = '2x',
    String backText = 'Atrás',
    String volumeText = 'Volumen',
    String episodesText = 'Episodios',
    String nextEpisodeText = 'Siguiente episodio',
    String audioText = 'Audio',
    String nowPlayingText = 'En reproducción',
    String audioDescriptionText = 'Audiodescripción',
    String audioAndSubtitlesText = 'Audio y subtítulos',
  }) : this(
         languageCode: languageCode,
         textDirection: textDirection,
         invalidYoutubeUrlText: invalidYoutubeUrlText,
         retryText: retryText,
         videoLoadFailedText: videoLoadFailedText,
         videoUnavailableText: videoUnavailableText,
         videoNotCompatibleText: videoNotCompatibleText,
         videoCannotBeLoadedSecurityPolicyText:
             videoCannotBeLoadedSecurityPolicyText,
         playerSettingsText: playerSettingsText,
         autoPlayText: autoPlayText,
         loopVideoText: loopVideoText,
         forceHdQualityText: forceHdQualityText,
         enableCaptionsText: enableCaptionsText,
         muteAudioText: muteAudioText,
         unmuteAudioText: unmuteAudioText,
         noQualitiesAvailableText: noQualitiesAvailableText,
         noSubtitlesAvailableText: noSubtitlesAvailableText,
         qualityText: qualityText,
         subtitlesText: subtitlesText,
         playbackSpeedText: playbackSpeedText,
         normalSpeedText: normalSpeedText,
         autoText: autoText,
         offText: offText,
         loopOnText: loopOnText,
         loopOffText: loopOffText,
         skipBackwardText: skipBackwardText,
         skipForwardText: skipForwardText,
         miniPlayerText: miniPlayerText,
         restorePlayerText: restorePlayerText,
         expandPlayerText: expandPlayerText,
         closeMiniPlayerText: closeMiniPlayerText,
         playText: playText,
         pauseText: pauseText,
         fullscreenText: fullscreenText,
         exitFullscreenText: exitFullscreenText,
         liveText: liveText,
         goLiveText: goLiveText,
         speed2xText: speed2xText,
         backText: backText,
         volumeText: volumeText,
         episodesText: episodesText,
         nextEpisodeText: nextEpisodeText,
         audioText: audioText,
         nowPlayingText: nowPlayingText,
         audioDescriptionText: audioDescriptionText,
         audioAndSubtitlesText: audioAndSubtitlesText,
       );

  /// Deprecated convenience constructor.
  /// To localize into French, provide French translations in your app via [PlayerTextConfig.fromMap].
  @Deprecated(
    'Use app-level language files (see example). Package defaults strictly to English.',
  )
  const PlayerTextConfig.french({
    String? languageCode = 'fr',
    TextDirection? textDirection = TextDirection.ltr,
    String invalidYoutubeUrlText = 'URL YouTube non valide',
    String retryText = 'Réessayer',
    String videoLoadFailedText = 'Échec du chargement de la vidéo',
    String videoUnavailableText = 'Vidéo non disponible',
    String videoNotCompatibleText = 'Format vidéo non compatible',
    String videoCannotBeLoadedSecurityPolicyText =
        'La vidéo ne peut pas être chargée en raison de la politique de sécurité',
    String playerSettingsText = 'Paramètres',
    String autoPlayText = 'Lecture automatique',
    String loopVideoText = 'Boucle',
    String forceHdQualityText = 'Forcer la qualité HD',
    String enableCaptionsText = 'Activer les sous-titres',
    String muteAudioText = 'Couper le son',
    String unmuteAudioText = 'Rétablir le son',
    String noQualitiesAvailableText = 'Aucune qualité disponible',
    String noSubtitlesAvailableText = 'Aucun sous-titre disponible',
    String qualityText = 'Qualité',
    String subtitlesText = 'Sous-titres',
    String playbackSpeedText = 'Vitesse',
    String normalSpeedText = 'Normal',
    String autoText = 'Automatique',
    String offText = 'Désactivé',
    String loopOnText = 'Activé',
    String loopOffText = 'Désactivé',
    String skipBackwardText = 'Reculer de 10s',
    String skipForwardText = 'Avancer de 10s',
    String miniPlayerText = 'Mini-lecteur',
    String restorePlayerText = 'Restaurer le lecteur',
    String expandPlayerText = 'Agrandir le lecteur',
    String closeMiniPlayerText = 'Fermer le mini-lecteur',
    String playText = 'Lire',
    String pauseText = 'Pause',
    String fullscreenText = 'Plein écran',
    String exitFullscreenText = 'Quitter le plein écran',
    String liveText = 'EN DIRECT',
    String goLiveText = 'PASSER AU DIRECT',
    String speed2xText = '2x',
    String backText = 'Retour',
    String volumeText = 'Volume',
    String episodesText = 'Épisodes',
    String nextEpisodeText = 'Épisode suivant',
    String audioText = 'Audio',
    String nowPlayingText = 'En cours de lecture',
    String audioDescriptionText = 'Audiodescription',
    String audioAndSubtitlesText = 'Audio et sous-titres',
  }) : this(
         languageCode: languageCode,
         textDirection: textDirection,
         invalidYoutubeUrlText: invalidYoutubeUrlText,
         retryText: retryText,
         videoLoadFailedText: videoLoadFailedText,
         videoUnavailableText: videoUnavailableText,
         videoNotCompatibleText: videoNotCompatibleText,
         videoCannotBeLoadedSecurityPolicyText:
             videoCannotBeLoadedSecurityPolicyText,
         playerSettingsText: playerSettingsText,
         autoPlayText: autoPlayText,
         loopVideoText: loopVideoText,
         forceHdQualityText: forceHdQualityText,
         enableCaptionsText: enableCaptionsText,
         muteAudioText: muteAudioText,
         unmuteAudioText: unmuteAudioText,
         noQualitiesAvailableText: noQualitiesAvailableText,
         noSubtitlesAvailableText: noSubtitlesAvailableText,
         qualityText: qualityText,
         subtitlesText: subtitlesText,
         playbackSpeedText: playbackSpeedText,
         normalSpeedText: normalSpeedText,
         autoText: autoText,
         offText: offText,
         loopOnText: loopOnText,
         loopOffText: loopOffText,
         skipBackwardText: skipBackwardText,
         skipForwardText: skipForwardText,
         miniPlayerText: miniPlayerText,
         restorePlayerText: restorePlayerText,
         expandPlayerText: expandPlayerText,
         closeMiniPlayerText: closeMiniPlayerText,
         playText: playText,
         pauseText: pauseText,
         fullscreenText: fullscreenText,
         exitFullscreenText: exitFullscreenText,
         liveText: liveText,
         goLiveText: goLiveText,
         speed2xText: speed2xText,
         backText: backText,
         volumeText: volumeText,
         episodesText: episodesText,
         nextEpisodeText: nextEpisodeText,
         audioText: audioText,
         nowPlayingText: nowPlayingText,
         audioDescriptionText: audioDescriptionText,
         audioAndSubtitlesText: audioAndSubtitlesText,
       );

  /// Deprecated convenience constructor.
  /// To localize into German, provide German translations in your app via [PlayerTextConfig.fromMap].
  @Deprecated(
    'Use app-level language files (see example). Package defaults strictly to English.',
  )
  const PlayerTextConfig.german({
    String? languageCode = 'de',
    TextDirection? textDirection = TextDirection.ltr,
    String invalidYoutubeUrlText = 'Ungültige YouTube-URL',
    String retryText = 'Erneut versuchen',
    String videoLoadFailedText = 'Fehler beim Laden des Videos',
    String videoUnavailableText = 'Video nicht verfügbar',
    String videoNotCompatibleText = 'Videoformat nicht kompatibel',
    String videoCannotBeLoadedSecurityPolicyText =
        'Video kann aufgrund von Sicherheitsrichtlinien nicht geladen werden',
    String playerSettingsText = 'Einstellungen',
    String autoPlayText = 'Automatische Wiedergabe',
    String loopVideoText = 'Wiederholen',
    String forceHdQualityText = 'HD-Qualität erzwingen',
    String enableCaptionsText = 'Untertitel aktivieren',
    String muteAudioText = 'Stummschalten',
    String unmuteAudioText = 'Stummschaltung aufheben',
    String noQualitiesAvailableText = 'Keine Qualitäten verfügbar',
    String noSubtitlesAvailableText = 'Keine Untertitel verfügbar',
    String qualityText = 'Qualität',
    String subtitlesText = 'Untertitel',
    String playbackSpeedText = 'Tempo',
    String normalSpeedText = 'Normal',
    String autoText = 'Automatisch',
    String offText = 'Aus',
    String loopOnText = 'An',
    String loopOffText = 'Aus',
    String skipBackwardText = '10s zurück',
    String skipForwardText = '10s vor',
    String miniPlayerText = 'Miniplayer',
    String restorePlayerText = 'Player wiederherstellen',
    String expandPlayerText = 'Player vergrößern',
    String closeMiniPlayerText = 'Miniplayer schließen',
    String playText = 'Wiedergabe',
    String pauseText = 'Pause',
    String fullscreenText = 'Vollbild',
    String exitFullscreenText = 'Vollbild beenden',
    String liveText = 'LIVE',
    String goLiveText = 'ZUM LIVE-STREAM',
    String speed2xText = '2x',
    String backText = 'Zurück',
    String volumeText = 'Lautstärke',
    String episodesText = 'Folgen',
    String nextEpisodeText = 'Nächste Folge',
    String audioText = 'Audio',
    String nowPlayingText = 'Wird jetzt abgespielt',
    String audioDescriptionText = 'Audiobeschreibung',
    String audioAndSubtitlesText = 'Audio und Untertitel',
  }) : this(
         languageCode: languageCode,
         textDirection: textDirection,
         invalidYoutubeUrlText: invalidYoutubeUrlText,
         retryText: retryText,
         videoLoadFailedText: videoLoadFailedText,
         videoUnavailableText: videoUnavailableText,
         videoNotCompatibleText: videoNotCompatibleText,
         videoCannotBeLoadedSecurityPolicyText:
             videoCannotBeLoadedSecurityPolicyText,
         playerSettingsText: playerSettingsText,
         autoPlayText: autoPlayText,
         loopVideoText: loopVideoText,
         forceHdQualityText: forceHdQualityText,
         enableCaptionsText: enableCaptionsText,
         muteAudioText: muteAudioText,
         unmuteAudioText: unmuteAudioText,
         noQualitiesAvailableText: noQualitiesAvailableText,
         noSubtitlesAvailableText: noSubtitlesAvailableText,
         qualityText: qualityText,
         subtitlesText: subtitlesText,
         playbackSpeedText: playbackSpeedText,
         normalSpeedText: normalSpeedText,
         autoText: autoText,
         offText: offText,
         loopOnText: loopOnText,
         loopOffText: loopOffText,
         skipBackwardText: skipBackwardText,
         skipForwardText: skipForwardText,
         miniPlayerText: miniPlayerText,
         restorePlayerText: restorePlayerText,
         expandPlayerText: expandPlayerText,
         closeMiniPlayerText: closeMiniPlayerText,
         playText: playText,
         pauseText: pauseText,
         fullscreenText: fullscreenText,
         exitFullscreenText: exitFullscreenText,
         liveText: liveText,
         goLiveText: goLiveText,
         speed2xText: speed2xText,
         backText: backText,
         volumeText: volumeText,
         episodesText: episodesText,
         nextEpisodeText: nextEpisodeText,
         audioText: audioText,
         nowPlayingText: nowPlayingText,
         audioDescriptionText: audioDescriptionText,
         audioAndSubtitlesText: audioAndSubtitlesText,
       );

  /// Deprecated convenience constructor.
  /// To localize into Turkish, provide Turkish translations in your app via [PlayerTextConfig.fromMap].
  @Deprecated(
    'Use app-level language files (see example). Package defaults strictly to English.',
  )
  const PlayerTextConfig.turkish({
    String? languageCode = 'tr',
    TextDirection? textDirection = TextDirection.ltr,
    String invalidYoutubeUrlText = 'Geçersiz YouTube URL\'si',
    String retryText = 'Tekrar dene',
    String videoLoadFailedText = 'Video yüklenemedi',
    String videoUnavailableText = 'Video kullanılamıyor',
    String videoNotCompatibleText = 'Video formatı uyumlu değil',
    String videoCannotBeLoadedSecurityPolicyText =
        'Güvenlik politikası nedeniyle video yüklenemiyor',
    String playerSettingsText = 'Ayarlar',
    String autoPlayText = 'Otomatik Oynat',
    String loopVideoText = 'Döngü',
    String forceHdQualityText = 'HD Kaliteye Zorla',
    String enableCaptionsText = 'Altyazıları Aç',
    String muteAudioText = 'Sesi Kapat',
    String unmuteAudioText = 'Sesi Aç',
    String noQualitiesAvailableText = 'Kullanılabilir kalite yok',
    String noSubtitlesAvailableText = 'Kullanılabilir altyazı yok',
    String qualityText = 'Kalite',
    String subtitlesText = 'Altyazılar',
    String playbackSpeedText = 'Hız',
    String normalSpeedText = 'Normal',
    String autoText = 'Otomatik',
    String offText = 'Kapalı',
    String loopOnText = 'Açık',
    String loopOffText = 'Kapalı',
    String skipBackwardText = '10 sn geri sar',
    String skipForwardText = '10 sn ileri sar',
    String miniPlayerText = 'Mini Oynatıcı',
    String restorePlayerText = 'Oynatıcıyı Geri Yükle',
    String expandPlayerText = 'Oynatıcıyı Genişlet',
    String closeMiniPlayerText = 'Mini Oynatıcıyı Kapat',
    String playText = 'Oynat',
    String pauseText = 'Duraklat',
    String fullscreenText = 'Tam Ekran',
    String exitFullscreenText = 'Tam Ekrandan Çık',
    String liveText = 'CANLI',
    String goLiveText = 'CANLI YAYINA GEÇ',
    String speed2xText = '2x',
    String backText = 'Geri',
    String volumeText = 'Ses Seviyesi',
    String episodesText = 'Bölümler',
    String nextEpisodeText = 'Sonraki Bölüm',
    String audioText = 'Ses',
    String nowPlayingText = 'Şimdi Oynatılıyor',
    String audioDescriptionText = 'Sesli Betimleme',
    String audioAndSubtitlesText = 'Ses ve Altyazılar',
  }) : this(
         languageCode: languageCode,
         textDirection: textDirection,
         invalidYoutubeUrlText: invalidYoutubeUrlText,
         retryText: retryText,
         videoLoadFailedText: videoLoadFailedText,
         videoUnavailableText: videoUnavailableText,
         videoNotCompatibleText: videoNotCompatibleText,
         videoCannotBeLoadedSecurityPolicyText:
             videoCannotBeLoadedSecurityPolicyText,
         playerSettingsText: playerSettingsText,
         autoPlayText: autoPlayText,
         loopVideoText: loopVideoText,
         forceHdQualityText: forceHdQualityText,
         enableCaptionsText: enableCaptionsText,
         muteAudioText: muteAudioText,
         unmuteAudioText: unmuteAudioText,
         noQualitiesAvailableText: noQualitiesAvailableText,
         noSubtitlesAvailableText: noSubtitlesAvailableText,
         qualityText: qualityText,
         subtitlesText: subtitlesText,
         playbackSpeedText: playbackSpeedText,
         normalSpeedText: normalSpeedText,
         autoText: autoText,
         offText: offText,
         loopOnText: loopOnText,
         loopOffText: loopOffText,
         skipBackwardText: skipBackwardText,
         skipForwardText: skipForwardText,
         miniPlayerText: miniPlayerText,
         restorePlayerText: restorePlayerText,
         expandPlayerText: expandPlayerText,
         closeMiniPlayerText: closeMiniPlayerText,
         playText: playText,
         pauseText: pauseText,
         fullscreenText: fullscreenText,
         exitFullscreenText: exitFullscreenText,
         liveText: liveText,
         goLiveText: goLiveText,
         speed2xText: speed2xText,
         backText: backText,
         volumeText: volumeText,
         episodesText: episodesText,
         nextEpisodeText: nextEpisodeText,
         audioText: audioText,
         nowPlayingText: nowPlayingText,
         audioDescriptionText: audioDescriptionText,
         audioAndSubtitlesText: audioAndSubtitlesText,
       );

  /// Factory setting language code and resolving default text direction.
  /// Texts remain English by default unless customized.
  factory PlayerTextConfig.fromLanguageCode(String? code) {
    if (code == null) return const PlayerTextConfig.english();
    final clean = code.trim().toLowerCase();
    final isRtl = _rtlLanguageCodes.contains(clean);
    return PlayerTextConfig.english(
      languageCode: clean,
      textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
    );
  }

  /// Factory creating configuration dynamically matching a Flutter [Locale].
  factory PlayerTextConfig.forLocale(Locale locale) {
    return PlayerTextConfig.fromLanguageCode(locale.languageCode);
  }

  /// Factory creating configuration from a key-value Map (e.g. from JSON or localization files).
  ///
  /// Any keys not provided in [map] will automatically fallback to default English texts.
  factory PlayerTextConfig.fromMap(
    Map<String, String> map, {
    String? languageCode,
    TextDirection? textDirection,
  }) {
    const def = PlayerTextConfig();
    final cleanLang = languageCode?.trim().toLowerCase();
    final resolvedDirection =
        textDirection ??
        (cleanLang != null
            ? (_rtlLanguageCodes.contains(cleanLang)
                  ? TextDirection.rtl
                  : TextDirection.ltr)
            : null);

    return PlayerTextConfig(
      languageCode: cleanLang,
      textDirection: resolvedDirection,
      invalidYoutubeUrlText:
          map['invalid_youtube_url'] ?? def.invalidYoutubeUrlText,
      retryText: map['retry'] ?? def.retryText,
      videoLoadFailedText: map['video_load_failed'] ?? def.videoLoadFailedText,
      videoUnavailableText:
          map['video_unavailable'] ?? def.videoUnavailableText,
      videoNotCompatibleText:
          map['video_not_compatible'] ?? def.videoNotCompatibleText,
      videoCannotBeLoadedSecurityPolicyText:
          map['video_security_policy_error'] ??
          def.videoCannotBeLoadedSecurityPolicyText,
      playerSettingsText: map['player_settings'] ?? def.playerSettingsText,
      autoPlayText: map['auto_play'] ?? def.autoPlayText,
      loopVideoText: map['loop_video'] ?? def.loopVideoText,
      forceHdQualityText: map['force_hd_quality'] ?? def.forceHdQualityText,
      enableCaptionsText: map['enable_captions'] ?? def.enableCaptionsText,
      muteAudioText: map['mute_audio'] ?? def.muteAudioText,
      unmuteAudioText: map['unmute_audio'] ?? def.unmuteAudioText,
      noQualitiesAvailableText:
          map['no_qualities_available'] ?? def.noQualitiesAvailableText,
      noSubtitlesAvailableText:
          map['no_subtitles_available'] ?? def.noSubtitlesAvailableText,
      qualityText: map['quality'] ?? def.qualityText,
      subtitlesText: map['subtitles'] ?? def.subtitlesText,
      playbackSpeedText: map['playback_speed'] ?? def.playbackSpeedText,
      normalSpeedText: map['normal_speed'] ?? def.normalSpeedText,
      autoText: map['auto'] ?? def.autoText,
      offText: map['off'] ?? def.offText,
      loopOnText: map['loop_on'] ?? def.loopOnText,
      loopOffText: map['loop_off'] ?? def.loopOffText,
      skipBackwardText: map['skip_backward'] ?? def.skipBackwardText,
      skipForwardText: map['skip_forward'] ?? def.skipForwardText,
      miniPlayerText: map['mini_player'] ?? def.miniPlayerText,
      restorePlayerText: map['restore_player'] ?? def.restorePlayerText,
      expandPlayerText: map['expand_player'] ?? def.expandPlayerText,
      closeMiniPlayerText: map['close_mini_player'] ?? def.closeMiniPlayerText,
      playText: map['play'] ?? def.playText,
      pauseText: map['pause'] ?? def.pauseText,
      fullscreenText: map['fullscreen'] ?? def.fullscreenText,
      exitFullscreenText: map['exit_fullscreen'] ?? def.exitFullscreenText,
      liveText: map['live'] ?? def.liveText,
      goLiveText: map['go_live'] ?? def.goLiveText,
      speed2xText: map['speed_2x'] ?? def.speed2xText,
      backText: map['back'] ?? def.backText,
      volumeText: map['volume'] ?? def.volumeText,
      episodesText: map['episodes'] ?? def.episodesText,
      nextEpisodeText: map['next_episode'] ?? def.nextEpisodeText,
      audioText: map['audio'] ?? def.audioText,
      nowPlayingText: map['now_playing'] ?? def.nowPlayingText,
      audioDescriptionText:
          map['audio_description'] ?? def.audioDescriptionText,
      audioAndSubtitlesText:
          map['audio_and_subtitles'] ?? def.audioAndSubtitlesText,
      stopVideoText: map['stop_video'] ?? def.stopVideoText,
      watchCreditsText: map['watch_credits'] ?? def.watchCreditsText,
      stoppedAtText: map['stopped_at'] ?? def.stoppedAtText,
      resumeText: map['resume'] ?? def.resumeText,
      startOverText: map['start_over'] ?? def.startOverText,
      skipIntroText: map['skip_intro'] ?? def.skipIntroText,
      previewEndedText: map['preview_ended'] ?? def.previewEndedText,
      subscribeText: map['subscribe'] ?? def.subscribeText,
      replayText: map['replay'] ?? def.replayText,
      closeText: map['close'] ?? def.closeText,
      searchText: map['search'] ?? def.searchText,
      likeText: map['like'] ?? def.likeText,
      saveText: map['save'] ?? def.saveText,
      savedText: map['saved'] ?? def.savedText,
      shareText: map['share'] ?? def.shareText,
      messageText: map['message'] ?? def.messageText,
      followText: map['follow'] ?? def.followText,
      followingText: map['following'] ?? def.followingText,
      commentsText: map['comments'] ?? def.commentsText,
      noCommentsText: map['no_comments'] ?? def.noCommentsText,
      writeCommentText: map['write_comment'] ?? def.writeCommentText,
      sendText: map['send'] ?? def.sendText,
      sendingText: map['sending'] ?? def.sendingText,
      replyStoryText: map['reply_story'] ?? def.replyStoryText,
      completedCountText: map['completed_count'] ?? def.completedCountText,
      adText: map['ad'] ?? def.adText,
      skipAdText: map['skip_ad'] ?? def.skipAdText,
      skipAdInText: map['skip_ad_in'] ?? def.skipAdInText,
      downloadText: map['download'] ?? def.downloadText,
      downloadingText: map['downloading'] ?? def.downloadingText,
      downloadedText: map['downloaded'] ?? def.downloadedText,
      downloadFailedText: map['download_failed'] ?? def.downloadFailedText,
      removeDownloadText: map['remove_download'] ?? def.removeDownloadText,
      castText: map['cast'] ?? def.castText,
      castingToText: map['casting_to'] ?? def.castingToText,
      stopCastingText: map['stop_casting'] ?? def.stopCastingText,
      noDevicesText: map['no_devices'] ?? def.noDevicesText,
      deviceNotAllowedText:
          map['device_not_allowed'] ?? def.deviceNotAllowedText,
      lockScreenText: map['lock_screen'] ?? def.lockScreenText,
      screenLockedText: map['screen_locked'] ?? def.screenLockedText,
      tapToUnlockText: map['tap_to_unlock'] ?? def.tapToUnlockText,
      defaultTrackText: map['default_track'] ?? def.defaultTrackText,
      seasonText: map['season'] ?? def.seasonText,
      previousText: map['previous'] ?? def.previousText,
      nextText: map['next'] ?? def.nextText,
      minimizeText: map['minimize'] ?? def.minimizeText,
      webViewRequiredText: map['webview_required'] ?? def.webViewRequiredText,
      downloadWebViewText: map['download_webview'] ?? def.downloadWebViewText,
    );
  }

  /// Converts this configuration to a standard key-value map.
  Map<String, String> toMap() {
    return {
      'invalid_youtube_url': invalidYoutubeUrlText,
      'retry': retryText,
      'video_load_failed': videoLoadFailedText,
      'video_unavailable': videoUnavailableText,
      'video_not_compatible': videoNotCompatibleText,
      'video_security_policy_error': videoCannotBeLoadedSecurityPolicyText,
      'player_settings': playerSettingsText,
      'auto_play': autoPlayText,
      'loop_video': loopVideoText,
      'force_hd_quality': forceHdQualityText,
      'enable_captions': enableCaptionsText,
      'mute_audio': muteAudioText,
      'unmute_audio': unmuteAudioText,
      'no_qualities_available': noQualitiesAvailableText,
      'no_subtitles_available': noSubtitlesAvailableText,
      'quality': qualityText,
      'subtitles': subtitlesText,
      'playback_speed': playbackSpeedText,
      'normal_speed': normalSpeedText,
      'auto': autoText,
      'off': offText,
      'loop_on': loopOnText,
      'loop_off': loopOffText,
      'skip_backward': skipBackwardText,
      'skip_forward': skipForwardText,
      'mini_player': miniPlayerText,
      'restore_player': restorePlayerText,
      'expand_player': expandPlayerText,
      'close_mini_player': closeMiniPlayerText,
      'play': playText,
      'pause': pauseText,
      'fullscreen': fullscreenText,
      'exit_fullscreen': exitFullscreenText,
      'live': liveText,
      'go_live': goLiveText,
      'speed_2x': speed2xText,
      'back': backText,
      'volume': volumeText,
      'episodes': episodesText,
      'next_episode': nextEpisodeText,
      'audio': audioText,
      'now_playing': nowPlayingText,
      'audio_description': audioDescriptionText,
      'audio_and_subtitles': audioAndSubtitlesText,
      'stop_video': stopVideoText,
      'watch_credits': watchCreditsText,
      'stopped_at': stoppedAtText,
      'resume': resumeText,
      'start_over': startOverText,
      'skip_intro': skipIntroText,
      'preview_ended': previewEndedText,
      'subscribe': subscribeText,
      'replay': replayText,
      'close': closeText,
      'search': searchText,
      'like': likeText,
      'save': saveText,
      'saved': savedText,
      'share': shareText,
      'message': messageText,
      'follow': followText,
      'following': followingText,
      'comments': commentsText,
      'no_comments': noCommentsText,
      'write_comment': writeCommentText,
      'send': sendText,
      'sending': sendingText,
      'reply_story': replyStoryText,
      'completed_count': completedCountText,
      'ad': adText,
      'skip_ad': skipAdText,
      'skip_ad_in': skipAdInText,
      'download': downloadText,
      'downloading': downloadingText,
      'downloaded': downloadedText,
      'download_failed': downloadFailedText,
      'remove_download': removeDownloadText,
      'cast': castText,
      'casting_to': castingToText,
      'stop_casting': stopCastingText,
      'no_devices': noDevicesText,
      'device_not_allowed': deviceNotAllowedText,
      'lock_screen': lockScreenText,
      'screen_locked': screenLockedText,
      'tap_to_unlock': tapToUnlockText,
      'default_track': defaultTrackText,
      'season': seasonText,
      'previous': previousText,
      'next': nextText,
      'minimize': minimizeText,
      'webview_required': webViewRequiredText,
      'download_webview': downloadWebViewText,
    };
  }

  /// Map of standard translation keys to default English texts.
  /// Useful for exporting to JSON/ARB for localization packages (easy_localization, intl, etc.).
  static const Map<String, String> defaultTranslationKeys = {
    'invalid_youtube_url': 'Invalid YouTube URL',
    'video_load_failed': 'Failed to load video',
    'video_unavailable': 'Video unavailable',
    'video_not_compatible': 'Video format not compatible',
    'video_security_policy_error':
        'Video cannot be loaded due to security policy',
    'player_settings': 'Settings',
    'auto_play': 'Auto Play',
    'loop_video': 'Loop',
    'force_hd_quality': 'Force HD Quality',
    'enable_captions': 'Enable Captions',
    'mute_audio': 'Mute Audio',
    'unmute_audio': 'Unmute Audio',
    'no_qualities_available': 'No qualities available',
    'no_subtitles_available': 'No subtitles available',
    'quality': 'Quality',
    'subtitles': 'Subtitles',
    'playback_speed': 'Speed',
    'normal_speed': 'Normal',
    'auto': 'Auto',
    'off': 'Off',
    'loop_on': 'On',
    'loop_off': 'Off',
    'skip_backward': 'Rewind 10s',
    'skip_forward': 'Forward 10s',
    'mini_player': 'Miniplayer',
    'restore_player': 'Restore Player',
    'expand_player': 'Expand player',
    'close_mini_player': 'Close miniplayer',
    'play': 'Play',
    'pause': 'Pause',
    'fullscreen': 'Fullscreen',
    'exit_fullscreen': 'Exit Fullscreen',
    'live': 'LIVE',
    'go_live': 'GO LIVE',
    'speed_2x': '2x',
    'back': 'Back',
    'volume': 'Volume',
    'episodes': 'Episodes',
    'next_episode': 'Next Episode',
    'audio': 'Audio',
    'now_playing': 'Now Playing',
    'audio_description': 'Audio Description',
    'audio_and_subtitles': 'Audio & Subtitles',
    'stop_video': 'Stop',
    'retry': 'Retry',
    'watch_credits': 'Watch credits',
    'stopped_at': 'Stopped at',
    'resume': 'Resume',
    'start_over': 'Start over',
    'skip_intro': 'Skip intro',
    'preview_ended': 'The free preview has ended',
    'subscribe': 'Subscribe to continue',
    'replay': 'Replay',
    'close': 'Close',
    'search': 'Search',
    'like': 'Like',
    'save': 'Save',
    'saved': 'Saved',
    'share': 'Share',
    'message': 'Message',
    'follow': 'Follow',
    'following': 'Following',
    'comments': 'Comments',
    'no_comments': 'No comments yet',
    'write_comment': 'Write a comment',
    'send': 'Send',
    'sending': 'Sending…',
    'reply_story': 'Reply to the story',
    'completed_count': '{done} of {total} done',
    'ad': 'Ad',
    'skip_ad': 'Skip ad',
    'skip_ad_in': 'Skip in {seconds}',
    'download': 'Download',
    'downloading': 'Downloading {percent}%',
    'downloaded': 'Downloaded',
    'download_failed': 'Download failed',
    'remove_download': 'Delete download',
    'cast': 'Play on TV',
    'casting_to': 'Playing on {device}',
    'stop_casting': 'Stop casting',
    'no_devices': 'No devices found',
    'device_not_allowed': 'This device is not allowed to play this video',
    'lock_screen': 'Lock screen',
    'screen_locked': 'Screen locked',
    'tap_to_unlock': 'Tap to unlock',
    'default_track': 'Default',
    'season': 'Season',
    'previous': 'Previous',
    'next': 'Next',
    'minimize': 'Minimize',
    'webview_required':
        'Microsoft Edge WebView2 Runtime is required for YouTube playback on Windows.',
    'download_webview': 'Download WebView2 Runtime',
  };

  /// Factory creating dynamic localization configuration using a custom translator callback
  /// (e.g. `tr(key)` from `easy_localization`, `slang`, `intl`, etc.).
  factory PlayerTextConfig.tr(
    String Function(String key) tr, {
    String? languageCode,
    TextDirection? textDirection,
  }) {
    final cleanLang = languageCode?.trim().toLowerCase();
    final resolvedDirection =
        textDirection ??
        (cleanLang != null
            ? (_rtlLanguageCodes.contains(cleanLang)
                  ? TextDirection.rtl
                  : TextDirection.ltr)
            : null);

    String resolveKey(String key, String fallback) {
      try {
        final val = tr(key);
        return (val.isNotEmpty && val != key) ? val : fallback;
      } catch (_) {
        return fallback;
      }
    }

    const def = PlayerTextConfig();
    return PlayerTextConfig(
      languageCode: cleanLang,
      textDirection: resolvedDirection,
      invalidYoutubeUrlText: resolveKey(
        'invalid_youtube_url',
        def.invalidYoutubeUrlText,
      ),
      retryText: resolveKey('retry', def.retryText),
      videoLoadFailedText: resolveKey(
        'video_load_failed',
        def.videoLoadFailedText,
      ),
      videoUnavailableText: resolveKey(
        'video_unavailable',
        def.videoUnavailableText,
      ),
      videoNotCompatibleText: resolveKey(
        'video_not_compatible',
        def.videoNotCompatibleText,
      ),
      videoCannotBeLoadedSecurityPolicyText: resolveKey(
        'video_security_policy_error',
        def.videoCannotBeLoadedSecurityPolicyText,
      ),
      playerSettingsText: resolveKey('player_settings', def.playerSettingsText),
      autoPlayText: resolveKey('auto_play', def.autoPlayText),
      loopVideoText: resolveKey('loop_video', def.loopVideoText),
      forceHdQualityText: resolveKey(
        'force_hd_quality',
        def.forceHdQualityText,
      ),
      enableCaptionsText: resolveKey('enable_captions', def.enableCaptionsText),
      muteAudioText: resolveKey('mute_audio', def.muteAudioText),
      unmuteAudioText: resolveKey('unmute_audio', def.unmuteAudioText),
      noQualitiesAvailableText: resolveKey(
        'no_qualities_available',
        def.noQualitiesAvailableText,
      ),
      noSubtitlesAvailableText: resolveKey(
        'no_subtitles_available',
        def.noSubtitlesAvailableText,
      ),
      qualityText: resolveKey('quality', def.qualityText),
      subtitlesText: resolveKey('subtitles', def.subtitlesText),
      playbackSpeedText: resolveKey('playback_speed', def.playbackSpeedText),
      normalSpeedText: resolveKey('normal_speed', def.normalSpeedText),
      autoText: resolveKey('auto', def.autoText),
      offText: resolveKey('off', def.offText),
      loopOnText: resolveKey('loop_on', def.loopOnText),
      loopOffText: resolveKey('loop_off', def.loopOffText),
      skipBackwardText: resolveKey('skip_backward', def.skipBackwardText),
      skipForwardText: resolveKey('skip_forward', def.skipForwardText),
      miniPlayerText: resolveKey('mini_player', def.miniPlayerText),
      restorePlayerText: resolveKey('restore_player', def.restorePlayerText),
      expandPlayerText: resolveKey('expand_player', def.expandPlayerText),
      closeMiniPlayerText: resolveKey(
        'close_mini_player',
        def.closeMiniPlayerText,
      ),
      playText: resolveKey('play', def.playText),
      pauseText: resolveKey('pause', def.pauseText),
      stopVideoText: resolveKey('stop_video', def.stopVideoText),
      fullscreenText: resolveKey('fullscreen', def.fullscreenText),
      exitFullscreenText: resolveKey('exit_fullscreen', def.exitFullscreenText),
      liveText: resolveKey('live', def.liveText),
      goLiveText: resolveKey('go_live', def.goLiveText),
      speed2xText: resolveKey('speed_2x', def.speed2xText),
      backText: resolveKey('back', def.backText),
      volumeText: resolveKey('volume', def.volumeText),
      episodesText: resolveKey('episodes', def.episodesText),
      nextEpisodeText: resolveKey('next_episode', def.nextEpisodeText),
      audioText: resolveKey('audio', def.audioText),
      nowPlayingText: resolveKey('now_playing', def.nowPlayingText),
      audioDescriptionText: resolveKey(
        'audio_description',
        def.audioDescriptionText,
      ),
      audioAndSubtitlesText: resolveKey(
        'audio_and_subtitles',
        def.audioAndSubtitlesText,
      ),
      watchCreditsText: resolveKey('watch_credits', def.watchCreditsText),
      stoppedAtText: resolveKey('stopped_at', def.stoppedAtText),
      resumeText: resolveKey('resume', def.resumeText),
      startOverText: resolveKey('start_over', def.startOverText),
      skipIntroText: resolveKey('skip_intro', def.skipIntroText),
      previewEndedText: resolveKey('preview_ended', def.previewEndedText),
      subscribeText: resolveKey('subscribe', def.subscribeText),
      replayText: resolveKey('replay', def.replayText),
      closeText: resolveKey('close', def.closeText),
      searchText: resolveKey('search', def.searchText),
      likeText: resolveKey('like', def.likeText),
      saveText: resolveKey('save', def.saveText),
      savedText: resolveKey('saved', def.savedText),
      shareText: resolveKey('share', def.shareText),
      messageText: resolveKey('message', def.messageText),
      followText: resolveKey('follow', def.followText),
      followingText: resolveKey('following', def.followingText),
      commentsText: resolveKey('comments', def.commentsText),
      noCommentsText: resolveKey('no_comments', def.noCommentsText),
      writeCommentText: resolveKey('write_comment', def.writeCommentText),
      sendText: resolveKey('send', def.sendText),
      sendingText: resolveKey('sending', def.sendingText),
      replyStoryText: resolveKey('reply_story', def.replyStoryText),
      completedCountText: resolveKey('completed_count', def.completedCountText),
      adText: resolveKey('ad', def.adText),
      skipAdText: resolveKey('skip_ad', def.skipAdText),
      skipAdInText: resolveKey('skip_ad_in', def.skipAdInText),
      downloadText: resolveKey('download', def.downloadText),
      downloadingText: resolveKey('downloading', def.downloadingText),
      downloadedText: resolveKey('downloaded', def.downloadedText),
      downloadFailedText: resolveKey('download_failed', def.downloadFailedText),
      removeDownloadText: resolveKey('remove_download', def.removeDownloadText),
      castText: resolveKey('cast', def.castText),
      castingToText: resolveKey('casting_to', def.castingToText),
      stopCastingText: resolveKey('stop_casting', def.stopCastingText),
      noDevicesText: resolveKey('no_devices', def.noDevicesText),
      deviceNotAllowedText: resolveKey(
        'device_not_allowed',
        def.deviceNotAllowedText,
      ),
      lockScreenText: resolveKey('lock_screen', def.lockScreenText),
      screenLockedText: resolveKey('screen_locked', def.screenLockedText),
      tapToUnlockText: resolveKey('tap_to_unlock', def.tapToUnlockText),
      defaultTrackText: resolveKey('default_track', def.defaultTrackText),
      seasonText: resolveKey('season', def.seasonText),
      previousText: resolveKey('previous', def.previousText),
      nextText: resolveKey('next', def.nextText),
      minimizeText: resolveKey('minimize', def.minimizeText),
      webViewRequiredText: resolveKey(
        'webview_required',
        def.webViewRequiredText,
      ),
      downloadWebViewText: resolveKey(
        'download_webview',
        def.downloadWebViewText,
      ),
    );
  }

  /// Factory creating configuration using a custom translator callback that accepts key and fallback.
  factory PlayerTextConfig.dynamic({
    required String Function(String key, String fallback) translate,
    String? languageCode,
    TextDirection? textDirection,
  }) {
    final cleanLang = languageCode?.trim().toLowerCase();
    final resolvedDirection =
        textDirection ??
        (cleanLang != null
            ? (_rtlLanguageCodes.contains(cleanLang)
                  ? TextDirection.rtl
                  : TextDirection.ltr)
            : null);

    const def = PlayerTextConfig();
    return PlayerTextConfig(
      languageCode: cleanLang,
      textDirection: resolvedDirection,
      invalidYoutubeUrlText: translate(
        'invalid_youtube_url',
        def.invalidYoutubeUrlText,
      ),
      retryText: translate('retry', def.retryText),
      videoLoadFailedText: translate(
        'video_load_failed',
        def.videoLoadFailedText,
      ),
      videoUnavailableText: translate(
        'video_unavailable',
        def.videoUnavailableText,
      ),
      videoNotCompatibleText: translate(
        'video_not_compatible',
        def.videoNotCompatibleText,
      ),
      videoCannotBeLoadedSecurityPolicyText: translate(
        'video_security_policy_error',
        def.videoCannotBeLoadedSecurityPolicyText,
      ),
      playerSettingsText: translate('player_settings', def.playerSettingsText),
      autoPlayText: translate('auto_play', def.autoPlayText),
      loopVideoText: translate('loop_video', def.loopVideoText),
      forceHdQualityText: translate('force_hd_quality', def.forceHdQualityText),
      enableCaptionsText: translate('enable_captions', def.enableCaptionsText),
      muteAudioText: translate('mute_audio', def.muteAudioText),
      unmuteAudioText: translate('unmute_audio', def.unmuteAudioText),
      noQualitiesAvailableText: translate(
        'no_qualities_available',
        def.noQualitiesAvailableText,
      ),
      noSubtitlesAvailableText: translate(
        'no_subtitles_available',
        def.noSubtitlesAvailableText,
      ),
      qualityText: translate('quality', def.qualityText),
      subtitlesText: translate('subtitles', def.subtitlesText),
      playbackSpeedText: translate('playback_speed', def.playbackSpeedText),
      normalSpeedText: translate('normal_speed', def.normalSpeedText),
      autoText: translate('auto', def.autoText),
      offText: translate('off', def.offText),
      loopOnText: translate('loop_on', def.loopOnText),
      loopOffText: translate('loop_off', def.loopOffText),
      skipBackwardText: translate('skip_backward', def.skipBackwardText),
      skipForwardText: translate('skip_forward', def.skipForwardText),
      miniPlayerText: translate('mini_player', def.miniPlayerText),
      restorePlayerText: translate('restore_player', def.restorePlayerText),
      expandPlayerText: translate('expand_player', def.expandPlayerText),
      closeMiniPlayerText: translate(
        'close_mini_player',
        def.closeMiniPlayerText,
      ),
      playText: translate('play', def.playText),
      pauseText: translate('pause', def.pauseText),
      stopVideoText: translate('stop_video', def.stopVideoText),
      fullscreenText: translate('fullscreen', def.fullscreenText),
      exitFullscreenText: translate('exit_fullscreen', def.exitFullscreenText),
      liveText: translate('live', def.liveText),
      goLiveText: translate('go_live', def.goLiveText),
      speed2xText: translate('speed_2x', def.speed2xText),
      backText: translate('back', def.backText),
      volumeText: translate('volume', def.volumeText),
      episodesText: translate('episodes', def.episodesText),
      nextEpisodeText: translate('next_episode', def.nextEpisodeText),
      audioText: translate('audio', def.audioText),
      nowPlayingText: translate('now_playing', def.nowPlayingText),
      audioDescriptionText: translate(
        'audio_description',
        def.audioDescriptionText,
      ),
      audioAndSubtitlesText: translate(
        'audio_and_subtitles',
        def.audioAndSubtitlesText,
      ),
      watchCreditsText: translate('watch_credits', def.watchCreditsText),
      stoppedAtText: translate('stopped_at', def.stoppedAtText),
      resumeText: translate('resume', def.resumeText),
      startOverText: translate('start_over', def.startOverText),
      skipIntroText: translate('skip_intro', def.skipIntroText),
      previewEndedText: translate('preview_ended', def.previewEndedText),
      subscribeText: translate('subscribe', def.subscribeText),
      replayText: translate('replay', def.replayText),
      closeText: translate('close', def.closeText),
      searchText: translate('search', def.searchText),
      likeText: translate('like', def.likeText),
      saveText: translate('save', def.saveText),
      savedText: translate('saved', def.savedText),
      shareText: translate('share', def.shareText),
      messageText: translate('message', def.messageText),
      followText: translate('follow', def.followText),
      followingText: translate('following', def.followingText),
      commentsText: translate('comments', def.commentsText),
      noCommentsText: translate('no_comments', def.noCommentsText),
      writeCommentText: translate('write_comment', def.writeCommentText),
      sendText: translate('send', def.sendText),
      sendingText: translate('sending', def.sendingText),
      replyStoryText: translate('reply_story', def.replyStoryText),
      completedCountText: translate('completed_count', def.completedCountText),
      adText: translate('ad', def.adText),
      skipAdText: translate('skip_ad', def.skipAdText),
      skipAdInText: translate('skip_ad_in', def.skipAdInText),
      downloadText: translate('download', def.downloadText),
      downloadingText: translate('downloading', def.downloadingText),
      downloadedText: translate('downloaded', def.downloadedText),
      downloadFailedText: translate('download_failed', def.downloadFailedText),
      removeDownloadText: translate('remove_download', def.removeDownloadText),
      castText: translate('cast', def.castText),
      castingToText: translate('casting_to', def.castingToText),
      stopCastingText: translate('stop_casting', def.stopCastingText),
      noDevicesText: translate('no_devices', def.noDevicesText),
      deviceNotAllowedText: translate(
        'device_not_allowed',
        def.deviceNotAllowedText,
      ),
      lockScreenText: translate('lock_screen', def.lockScreenText),
      screenLockedText: translate('screen_locked', def.screenLockedText),
      tapToUnlockText: translate('tap_to_unlock', def.tapToUnlockText),
      defaultTrackText: translate('default_track', def.defaultTrackText),
      seasonText: translate('season', def.seasonText),
      previousText: translate('previous', def.previousText),
      nextText: translate('next', def.nextText),
      minimizeText: translate('minimize', def.minimizeText),
      webViewRequiredText: translate(
        'webview_required',
        def.webViewRequiredText,
      ),
      downloadWebViewText: translate(
        'download_webview',
        def.downloadWebViewText,
      ),
    );
  }

  static const Set<String> _rtlLanguageCodes = {
    'ar',
    'fa',
    'ur',
    'he',
    'ps',
    'sd',
    'ug',
    'yi',
    'ku',
  };

  /// Whether the configuration specifies or resolves to an RTL language/direction without BuildContext.
  bool get isRtl {
    if (textDirection == TextDirection.rtl) return true;
    if (textDirection == TextDirection.ltr) return false;
    if (RegExp(r'[\u0590-\u08FF]').hasMatch(
      '$playerSettingsText$qualityText$subtitlesText$playText$miniPlayerText',
    )) {
      return true;
    }
    if (languageCode != null && languageCode!.trim().isNotEmpty) {
      final clean = languageCode!.trim().toLowerCase();
      return _rtlLanguageCodes.contains(clean);
    }
    return false;
  }

  /// Resolves the effective text direction from explicit config, language code, ambient context, or text content.
  TextDirection resolveTextDirection(
    BuildContext context, {
    TextDirection? ambientDirection,
  }) {
    if (textDirection != null) return textDirection!;

    final ambient = ambientDirection ?? Directionality.maybeOf(context);
    if (ambient == TextDirection.rtl) return TextDirection.rtl;

    if (languageCode != null && languageCode!.trim().isNotEmpty) {
      final clean = languageCode!.trim().toLowerCase();
      return _rtlLanguageCodes.contains(clean)
          ? TextDirection.rtl
          : TextDirection.ltr;
    }
    // Check if any configured text contains Arabic/Hebrew RTL characters
    if (RegExp(r'[\u0590-\u08FF]').hasMatch(
      '$playerSettingsText$qualityText$subtitlesText$playText$miniPlayerText',
    )) {
      return TextDirection.rtl;
    }
    final localeCode = Localizations.maybeLocaleOf(context)?.languageCode;
    if (localeCode != null && localeCode.trim().isNotEmpty) {
      final clean = localeCode.trim().toLowerCase();
      if (_rtlLanguageCodes.contains(clean)) {
        return TextDirection.rtl;
      }
    }
    if (ambient != null) return ambient;
    return TextDirection.ltr;
  }

  /// Resolves the effective ISO language code for any language configured by the user.
  String resolveLanguageCode(
    BuildContext context, {
    TextDirection? ambientDirection,
  }) {
    if (languageCode != null && languageCode!.trim().isNotEmpty) {
      return languageCode!.trim().toLowerCase();
    }
    final ambient = ambientDirection ?? Directionality.maybeOf(context);
    if (ambient == TextDirection.rtl) {
      return 'ar';
    }
    final localeCode = Localizations.maybeLocaleOf(context)?.languageCode;
    if (localeCode != null && localeCode.trim().isNotEmpty) {
      return localeCode.trim().toLowerCase();
    }
    return resolveTextDirection(context, ambientDirection: ambientDirection) ==
            TextDirection.rtl
        ? 'ar'
        : 'en';
  }

  /// [texts], or the built-in wording for a widget used without any.
  static PlayerTextConfig orBuiltIn(
    PlayerTextConfig? texts, {
    required bool rtl,
  }) =>
      texts ??
      (rtl ? const PlayerTextConfig.arabic() : const PlayerTextConfig());

  /// This configuration with the built-in Arabic wording for every text still at
  /// its English default, when [code] is Arabic. Texts you set are kept.
  PlayerTextConfig withBuiltInLanguage(String? code) {
    if (code?.trim().toLowerCase() != 'ar') return this;
    final english = const PlayerTextConfig().toMap();
    final arabic = const PlayerTextConfig.arabic().toMap();
    final mine = toMap();
    return PlayerTextConfig.fromMap(
      {
        for (final key in mine.keys)
          key: mine[key] == english[key] ? arabic[key]! : mine[key]!,
      },
      languageCode: languageCode,
      textDirection: textDirection,
    );
  }

  /// The texts, language and direction the player shows in [context].
  PlayerTextConfig resolveFor(BuildContext context) {
    final ambient = Directionality.maybeOf(context);
    final direction = resolveTextDirection(context, ambientDirection: ambient);
    // The app's locale decides the wording: a right-to-left layout alone could
    // be Hebrew or Persian.
    final wording =
        languageCode ??
        Localizations.maybeLocaleOf(context)?.languageCode ??
        (direction == TextDirection.rtl ? 'ar' : null);
    return withBuiltInLanguage(wording).copyWith(
      languageCode: resolveLanguageCode(context, ambientDirection: ambient),
      textDirection: direction,
    );
  }

  /// Whether this configuration uses the default untouched constructor values.
  bool get isDefaultUnmodified {
    const def = PlayerTextConfig();
    return (languageCode == null || languageCode == 'en') &&
        textDirection == null &&
        invalidYoutubeUrlText == def.invalidYoutubeUrlText &&
        retryText == def.retryText &&
        videoLoadFailedText == def.videoLoadFailedText &&
        playerSettingsText == def.playerSettingsText &&
        qualityText == def.qualityText &&
        subtitlesText == def.subtitlesText &&
        autoText == def.autoText &&
        offText == def.offText &&
        loopOnText == def.loopOnText &&
        loopOffText == def.loopOffText &&
        skipBackwardText == def.skipBackwardText &&
        skipForwardText == def.skipForwardText &&
        miniPlayerText == def.miniPlayerText &&
        restorePlayerText == def.restorePlayerText &&
        liveText == def.liveText;
  }

  /// Creates a copy with updated values
  PlayerTextConfig copyWith({
    String? languageCode,
    TextDirection? textDirection,
    String? invalidYoutubeUrlText,
    String? retryText,
    String? videoLoadFailedText,
    String? videoUnavailableText,
    String? videoNotCompatibleText,
    String? videoCannotBeLoadedSecurityPolicyText,
    String? playerSettingsText,
    String? autoPlayText,
    String? loopVideoText,
    String? forceHdQualityText,
    String? enableCaptionsText,
    String? muteAudioText,
    String? unmuteAudioText,
    String? noQualitiesAvailableText,
    String? noSubtitlesAvailableText,
    String? qualityText,
    String? subtitlesText,
    String? playbackSpeedText,
    String? normalSpeedText,
    String? autoText,
    String? offText,
    String? loopOnText,
    String? loopOffText,
    String? skipBackwardText,
    String? skipForwardText,
    String? miniPlayerText,
    String? restorePlayerText,
    String? expandPlayerText,
    String? closeMiniPlayerText,
    String? playText,
    String? pauseText,
    String? stopVideoText,
    String? fullscreenText,
    String? exitFullscreenText,
    String? liveText,
    String? goLiveText,
    String? speed2xText,
    String? backText,
    String? volumeText,
    String? episodesText,
    String? nextEpisodeText,
    String? audioText,
    String? nowPlayingText,
    String? audioDescriptionText,
    String? audioAndSubtitlesText,
    String? watchCreditsText,
    String? stoppedAtText,
    String? resumeText,
    String? startOverText,
    String? skipIntroText,
    String? previewEndedText,
    String? subscribeText,
    String? replayText,
    String? closeText,
    String? searchText,
    String? likeText,
    String? saveText,
    String? savedText,
    String? shareText,
    String? messageText,
    String? followText,
    String? followingText,
    String? commentsText,
    String? noCommentsText,
    String? writeCommentText,
    String? sendText,
    String? sendingText,
    String? replyStoryText,
    String? completedCountText,
    String? adText,
    String? skipAdText,
    String? skipAdInText,
    String? downloadText,
    String? downloadingText,
    String? downloadedText,
    String? downloadFailedText,
    String? removeDownloadText,
    String? castText,
    String? castingToText,
    String? stopCastingText,
    String? noDevicesText,
    String? deviceNotAllowedText,
    String? lockScreenText,
    String? screenLockedText,
    String? tapToUnlockText,
    String? defaultTrackText,
    String? seasonText,
    String? previousText,
    String? nextText,
    String? minimizeText,
    String? webViewRequiredText,
    String? downloadWebViewText,
  }) {
    return PlayerTextConfig(
      languageCode: languageCode ?? this.languageCode,
      textDirection: textDirection ?? this.textDirection,
      invalidYoutubeUrlText:
          invalidYoutubeUrlText ?? this.invalidYoutubeUrlText,
      retryText: retryText ?? this.retryText,
      videoLoadFailedText: videoLoadFailedText ?? this.videoLoadFailedText,
      videoUnavailableText: videoUnavailableText ?? this.videoUnavailableText,
      videoNotCompatibleText:
          videoNotCompatibleText ?? this.videoNotCompatibleText,
      videoCannotBeLoadedSecurityPolicyText:
          videoCannotBeLoadedSecurityPolicyText ??
          this.videoCannotBeLoadedSecurityPolicyText,
      playerSettingsText: playerSettingsText ?? this.playerSettingsText,
      autoPlayText: autoPlayText ?? this.autoPlayText,
      loopVideoText: loopVideoText ?? this.loopVideoText,
      forceHdQualityText: forceHdQualityText ?? this.forceHdQualityText,
      enableCaptionsText: enableCaptionsText ?? this.enableCaptionsText,
      muteAudioText: muteAudioText ?? this.muteAudioText,
      unmuteAudioText: unmuteAudioText ?? this.unmuteAudioText,
      noQualitiesAvailableText:
          noQualitiesAvailableText ?? this.noQualitiesAvailableText,
      noSubtitlesAvailableText:
          noSubtitlesAvailableText ?? this.noSubtitlesAvailableText,
      qualityText: qualityText ?? this.qualityText,
      subtitlesText: subtitlesText ?? this.subtitlesText,
      playbackSpeedText: playbackSpeedText ?? this.playbackSpeedText,
      normalSpeedText: normalSpeedText ?? this.normalSpeedText,
      autoText: autoText ?? this.autoText,
      offText: offText ?? this.offText,
      loopOnText: loopOnText ?? this.loopOnText,
      loopOffText: loopOffText ?? this.loopOffText,
      skipBackwardText: skipBackwardText ?? this.skipBackwardText,
      skipForwardText: skipForwardText ?? this.skipForwardText,
      miniPlayerText: miniPlayerText ?? this.miniPlayerText,
      restorePlayerText: restorePlayerText ?? this.restorePlayerText,
      expandPlayerText: expandPlayerText ?? this.expandPlayerText,
      closeMiniPlayerText: closeMiniPlayerText ?? this.closeMiniPlayerText,
      playText: playText ?? this.playText,
      pauseText: pauseText ?? this.pauseText,
      stopVideoText: stopVideoText ?? this.stopVideoText,
      fullscreenText: fullscreenText ?? this.fullscreenText,
      exitFullscreenText: exitFullscreenText ?? this.exitFullscreenText,
      liveText: liveText ?? this.liveText,
      goLiveText: goLiveText ?? this.goLiveText,
      speed2xText: speed2xText ?? this.speed2xText,
      backText: backText ?? this.backText,
      volumeText: volumeText ?? this.volumeText,
      episodesText: episodesText ?? this.episodesText,
      nextEpisodeText: nextEpisodeText ?? this.nextEpisodeText,
      audioText: audioText ?? this.audioText,
      nowPlayingText: nowPlayingText ?? this.nowPlayingText,
      audioDescriptionText: audioDescriptionText ?? this.audioDescriptionText,
      audioAndSubtitlesText:
          audioAndSubtitlesText ?? this.audioAndSubtitlesText,
      watchCreditsText: watchCreditsText ?? this.watchCreditsText,
      stoppedAtText: stoppedAtText ?? this.stoppedAtText,
      resumeText: resumeText ?? this.resumeText,
      startOverText: startOverText ?? this.startOverText,
      skipIntroText: skipIntroText ?? this.skipIntroText,
      previewEndedText: previewEndedText ?? this.previewEndedText,
      subscribeText: subscribeText ?? this.subscribeText,
      replayText: replayText ?? this.replayText,
      closeText: closeText ?? this.closeText,
      searchText: searchText ?? this.searchText,
      likeText: likeText ?? this.likeText,
      saveText: saveText ?? this.saveText,
      savedText: savedText ?? this.savedText,
      shareText: shareText ?? this.shareText,
      messageText: messageText ?? this.messageText,
      followText: followText ?? this.followText,
      followingText: followingText ?? this.followingText,
      commentsText: commentsText ?? this.commentsText,
      noCommentsText: noCommentsText ?? this.noCommentsText,
      writeCommentText: writeCommentText ?? this.writeCommentText,
      sendText: sendText ?? this.sendText,
      sendingText: sendingText ?? this.sendingText,
      replyStoryText: replyStoryText ?? this.replyStoryText,
      completedCountText: completedCountText ?? this.completedCountText,
      adText: adText ?? this.adText,
      skipAdText: skipAdText ?? this.skipAdText,
      skipAdInText: skipAdInText ?? this.skipAdInText,
      downloadText: downloadText ?? this.downloadText,
      downloadingText: downloadingText ?? this.downloadingText,
      downloadedText: downloadedText ?? this.downloadedText,
      downloadFailedText: downloadFailedText ?? this.downloadFailedText,
      removeDownloadText: removeDownloadText ?? this.removeDownloadText,
      castText: castText ?? this.castText,
      castingToText: castingToText ?? this.castingToText,
      stopCastingText: stopCastingText ?? this.stopCastingText,
      noDevicesText: noDevicesText ?? this.noDevicesText,
      deviceNotAllowedText: deviceNotAllowedText ?? this.deviceNotAllowedText,
      lockScreenText: lockScreenText ?? this.lockScreenText,
      screenLockedText: screenLockedText ?? this.screenLockedText,
      tapToUnlockText: tapToUnlockText ?? this.tapToUnlockText,
      defaultTrackText: defaultTrackText ?? this.defaultTrackText,
      seasonText: seasonText ?? this.seasonText,
      previousText: previousText ?? this.previousText,
      nextText: nextText ?? this.nextText,
      minimizeText: minimizeText ?? this.minimizeText,
      webViewRequiredText: webViewRequiredText ?? this.webViewRequiredText,
      downloadWebViewText: downloadWebViewText ?? this.downloadWebViewText,
    );
  }
}

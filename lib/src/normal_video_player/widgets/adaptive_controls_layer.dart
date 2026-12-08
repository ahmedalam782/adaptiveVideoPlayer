import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../core/widgets/player_tokens.dart';
import 'package:flutter/services.dart';
import '../../youtube_player/models/youtube_player_config.dart';
import '../models/video_config.dart';
import '../utils/subtitle_parser.dart';
import '../utils/video_player_web_safe.dart';
import '../utils/player_chrome_utils.dart';
import '../utils/player_surface_tier.dart';
import 'adaptive_audio_subtitles_popup.dart';
import 'adaptive_bottom_bar.dart';
import 'adaptive_center_play_pause.dart';
import 'adaptive_episodes_drawer.dart';
import 'adaptive_inline_bottom_bar.dart';
import 'adaptive_player_settings_sheet.dart';
import 'player_menu.dart';
import 'adaptive_circle_pill_button.dart';
import 'mobile/mobile_controls_surface.dart';
import 'mobile/mobile_screen_lock_badge.dart';
import 'adaptive_progress_bar.dart';
import 'adaptive_speed_stepper_popup.dart';
import 'adaptive_top_bar.dart';

typedef AdaptiveControlsBuilder =
    Widget Function(
      BuildContext context,
      VideoPlayerController controller,
      bool isFullScreen,
    );

typedef SubtitleBuilder =
    Widget Function(BuildContext context, String subtitleText);

/// A modern, feature-rich controls overlay layer for NormalVideoPlayer.
/// Composed of dedicated widget components (Composite Pattern, OOP, SRP).
class AdaptiveControlsLayer extends StatefulWidget {
  final VideoPlayerController controller;
  final bool isFullScreen;
  final PlayerStyleConfig? styling;
  final PlayerTextConfig? messages;
  final PlayerVisibilityConfig? visibility;
  final void Function(String event, Map<String, dynamic> data)?
  onAnalyticsEvent;
  final List<VideoQuality>? qualities;
  final VideoQuality? currentQuality;
  final void Function(VideoQuality)? onQualitySelected;
  final List<SubtitleTrack>? subtitles;
  final SubtitleTrack? currentSubtitleTrack;
  final void Function(SubtitleTrack?)? onSubtitleSelected;
  final List<SubtitleItem>? parsedSubtitles;
  final List<VideoChapter>? chapters;
  final AdaptiveControlsBuilder? controlsBuilder;
  final SubtitleBuilder? subtitleBuilder;
  final bool isLive;
  final String? viewerCount;
  final VoidCallback? onEnterFullscreen;
  final VoidCallback? onExitFullscreen;
  final PlayerPlaybackConfig? playback;
  final VoidCallback? onMiniPlayerPressed;
  final String? title;
  final List<VideoEpisode>? episodes;
  final VideoEpisode? currentEpisode;
  final void Function(VideoEpisode)? onEpisodeSelected;
  final VoidCallback? onNextEpisode;
  final List<AudioTrack>? audioTracks;
  final AudioTrack? currentAudioTrack;
  final void Function(AudioTrack)? onAudioTrackSelected;
  final ValueNotifier<double>? brightnessListenable;
  final bool screenLocked;
  final VoidCallback? onToggleScreenLock;
  final VoidCallback? onHideControls;
  final ValueChanged<bool>? onControlsPinnedChanged;

  /// Every change closes the open menus.
  final Listenable? closeMenus;

  const AdaptiveControlsLayer({
    super.key,
    required this.controller,
    this.isFullScreen = false,
    this.styling,
    this.messages,
    this.visibility,
    this.playback,
    this.onAnalyticsEvent,
    this.qualities,
    this.currentQuality,
    this.onQualitySelected,
    this.subtitles,
    this.currentSubtitleTrack,
    this.onSubtitleSelected,
    this.parsedSubtitles,
    this.chapters,
    this.controlsBuilder,
    this.subtitleBuilder,
    this.isLive = false,
    this.viewerCount,
    this.onEnterFullscreen,
    this.onExitFullscreen,
    this.onMiniPlayerPressed,
    this.title,
    this.episodes,
    this.currentEpisode,
    this.onEpisodeSelected,
    this.onNextEpisode,
    this.audioTracks,
    this.currentAudioTrack,
    this.onAudioTrackSelected,
    this.brightnessListenable,
    this.screenLocked = false,
    this.onToggleScreenLock,
    this.onHideControls,
    this.onControlsPinnedChanged,
    this.closeMenus,
  });

  @override
  State<AdaptiveControlsLayer> createState() => _AdaptiveControlsLayerState();
}

class _AdaptiveControlsLayerState extends State<AdaptiveControlsLayer> {
  double? _dragPosition;
  bool _showSettingsMenu = false;
  bool _showEpisodesDrawer = false;
  bool _showAudioSubtitlesPopup = false;
  bool _showSpeedStepperPopup = false;
  SettingsPage _settingsPage = SettingsPage.main;

  /// Where the last press landed, so a menu opens above its button.
  Offset? _pressedAt;
  bool _lastPinned = false;

  bool get _panelsOpen =>
      _showSettingsMenu ||
      _showEpisodesDrawer ||
      _showAudioSubtitlesPopup ||
      _showSpeedStepperPopup;

  @override
  void initState() {
    super.initState();
    widget.closeMenus?.addListener(_closePanels);
  }

  @override
  void didUpdateWidget(AdaptiveControlsLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.closeMenus != widget.closeMenus) {
      oldWidget.closeMenus?.removeListener(_closePanels);
      widget.closeMenus?.addListener(_closePanels);
    }
  }

  void _closePanels() {
    setState(() {
      _showSettingsMenu = false;
      _showEpisodesDrawer = false;
      _showAudioSubtitlesPopup = false;
      _showSpeedStepperPopup = false;
    });
  }

  /// Every change is published, so an open menu keeps the controls on screen
  /// and Escape knows there is something to close, whichever layout opened it.
  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    _publishPinned();
  }

  @override
  void dispose() {
    widget.closeMenus?.removeListener(_closePanels);
    super.dispose();
  }

  void _publishPinned() {
    final pinned = _panelsOpen;
    if (pinned == _lastPinned) return;
    _lastPinned = pinned;
    widget.onControlsPinnedChanged?.call(pinned);
  }

  bool get _hasTopBarContent {
    if (widget.isFullScreen) return false;
    final showTitle =
        (widget.visibility?.showTitle ?? true) &&
        (widget.title?.isNotEmpty ?? false);
    return showTitle ||
        widget.isLive ||
        (widget.viewerCount?.isNotEmpty ?? false) ||
        ((widget.visibility?.showScreenLockButton ?? true) &&
            widget.onToggleScreenLock != null) ||
        (widget.visibility?.showActionsInTopBar ?? false) ||
        (widget.visibility?.showBackButton ?? false);
  }

  /// The title for the bottom bar: nothing while the top bar already shows it.
  String? get _barTitle {
    final onTop =
        !widget.isFullScreen && (widget.visibility?.showTitle ?? true);
    return onTop ? null : widget.title;
  }

  bool get _showCenterPlayPause =>
      (widget.visibility?.showCenterPlayPause ?? true) &&
      widget.styling?.bottomBarLayout != BottomBarLayout.inline;

  void _toggle(VoidCallback change) => setState(change);

  /// Opens one menu and closes the others.
  void _only({
    bool episodes = false,
    bool audioSubtitles = false,
    bool speed = false,
    bool settings = false,
  }) {
    _showEpisodesDrawer = episodes;
    _showAudioSubtitlesPopup = audioSubtitles;
    _showSpeedStepperPopup = speed;
    _showSettingsMenu = settings;
  }

  void _toggleEpisodes() =>
      setState(() => _only(episodes: !_showEpisodesDrawer));

  void _toggleAudioSubtitles() =>
      setState(() => _only(audioSubtitles: !_showAudioSubtitlesPopup));

  void _toggleSpeed() => setState(() => _only(speed: !_showSpeedStepperPopup));

  /// Opens the settings on [page], or closes them when already there.
  void _toggleSettings(SettingsPage page) => setState(() {
    final open = !_showSettingsMenu || _settingsPage != page;
    _settingsPage = page;
    _only(settings: open);
  });

  void _openSettings() => _toggleSettings(SettingsPage.main);

  void _openQualities() => _toggleSettings(SettingsPage.qualities);

  /// The audio tracks are listed in the settings, when those can be opened.
  List<AudioTrack>? get _menuAudioTracks =>
      (widget.visibility?.showSettingsButton ?? true) &&
          (widget.subtitles?.isNotEmpty ?? false)
      ? null
      : widget.audioTracks;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tier = playerSurfaceTierOf(
          context,
          Size(constraints.maxWidth, constraints.maxHeight),
        );
        if (tier == PlayerSurfaceTier.phone) {
          final isRtl =
              (widget.messages ?? const PlayerTextConfig())
                  .resolveTextDirection(context) ==
              TextDirection.rtl;
          return MobileControlsSurface(
            controller: widget.controller,
            isFullScreen: widget.isFullScreen,
            isLive: widget.isLive,
            viewerCount: widget.viewerCount,
            screenLocked: widget.screenLocked,
            isRtl: isRtl,
            showAudioSubtitles: _showAudioSubtitlesPopup,
            showEpisodes: _showEpisodesDrawer,
            showSpeed: _showSpeedStepperPopup,
            showSettings: _showSettingsMenu,
            styling: widget.styling,
            messages: widget.messages,
            visibility: widget.visibility,
            playback: widget.playback,
            chapters: widget.chapters,
            onAnalyticsEvent: widget.onAnalyticsEvent,
            title: widget.title,
            currentEpisode: widget.currentEpisode,
            episodes: widget.episodes,
            audioTracks: widget.audioTracks,
            currentAudioTrack: widget.currentAudioTrack,
            subtitles: widget.subtitles,
            currentSubtitleTrack: widget.currentSubtitleTrack,
            qualities: widget.qualities,
            currentQuality: widget.currentQuality,
            dragPosition: _dragPosition,
            brightnessListenable: widget.brightnessListenable,
            onDragChanged: (val) => setState(() => _dragPosition = val),
            onDragEnd: (val) {
              widget.controller.seekTo(Duration(milliseconds: val.toInt()));
              setState(() => _dragPosition = null);
            },
            onEnterFullscreen: widget.onEnterFullscreen,
            onExitFullscreen: widget.onExitFullscreen,
            onMiniPlayerPressed: widget.onMiniPlayerPressed,
            onNextEpisode: widget.onNextEpisode,
            onEpisodesPressed: () =>
                _toggle(() => _only(episodes: !_showEpisodesDrawer)),
            onAudioSubtitlesPressed: () =>
                _toggle(() => _only(audioSubtitles: !_showAudioSubtitlesPopup)),
            onSpeedPressed: () =>
                _toggle(() => _only(speed: !_showSpeedStepperPopup)),
            onSettingsPressed: _openSettings,
            onQualityPressed: _openQualities,
            settingsPage: _settingsPage,
            onLockPressed: widget.onToggleScreenLock,
            onUnlock: widget.onToggleScreenLock,
            onHideControls: widget.onHideControls,
            onAudioTrackSelected: widget.onAudioTrackSelected,
            onSubtitleSelected: widget.onSubtitleSelected,
            onEpisodeSelected: (episode) {
              widget.onEpisodeSelected?.call(episode);
              _toggle(() => _showEpisodesDrawer = false);
            },
            onQualitySelected: widget.onQualitySelected,
            onCloseAudioSubtitles: () =>
                _toggle(() => _showAudioSubtitlesPopup = false),
            onCloseEpisodes: () => _toggle(() => _showEpisodesDrawer = false),
            onCloseSpeed: () => _toggle(() => _showSpeedStepperPopup = false),
            onCloseSettings: () => _toggle(() => _showSettingsMenu = false),
          );
        }
        if (widget.screenLocked) {
          final isRtl =
              (widget.messages ?? const PlayerTextConfig())
                  .resolveTextDirection(context) ==
              TextDirection.rtl;
          return MobileScreenLockBadge(
            isRtl: isRtl,
            messages: widget.messages,
            onUnlock: widget.onToggleScreenLock ?? () {},
            onDismiss: widget.onHideControls,
          );
        }
        final tabletFit = tier == PlayerSurfaceTier.tablet;
        final onMiniPlayer = widget.onMiniPlayerPressed;

        final bottomControls = Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                PlayerTokens.scrimBottom,
                Color(0x3805080E),
                Colors.transparent,
              ],
            ),
          ),
          child: SafeArea(
            top: false,
            bottom: widget.isFullScreen,
            left: widget.isFullScreen,
            right: widget.isFullScreen,
            child: widget.styling?.bottomBarLayout == BottomBarLayout.inline
                ? AdaptiveInlineBottomBar(
                    controller: widget.controller,
                    isFullScreen: widget.isFullScreen,
                    isLive: widget.isLive,
                    styling: widget.styling,
                    messages: widget.messages,
                    visibility: widget.visibility,
                    qualities: widget.qualities,
                    currentQuality: widget.currentQuality,
                    onQualitySelected: widget.onQualitySelected,
                    subtitles: widget.subtitles,
                    currentSubtitleTrack: widget.currentSubtitleTrack,
                    onSubtitleSelected: widget.onSubtitleSelected,
                    chapters: widget.chapters,
                    onAnalyticsEvent: widget.onAnalyticsEvent,
                    onEnterFullscreen: widget.onEnterFullscreen,
                    onExitFullscreen: widget.onExitFullscreen,
                    onMiniPlayerPressed: onMiniPlayer,
                    showSkipButtons: widget.visibility?.showSkipButtons ?? true,
                    skipDuration:
                        widget.visibility?.skipDuration ??
                        const Duration(seconds: 10),
                    playback: widget.playback,
                    onSettingsPressed: _openSettings,
                    onQualityPressed: _openQualities,
                    dragPosition: _dragPosition,
                    onDragChanged: (val) => setState(() => _dragPosition = val),
                    onDragEnd: (val) {
                      widget.controller.seekTo(
                        Duration(milliseconds: val.toInt()),
                      );
                      setState(() => _dragPosition = null);
                    },
                    title: _barTitle,
                    episodes: widget.episodes,
                    onNextEpisode: widget.onNextEpisode,
                    onEpisodesPressed: _toggleEpisodes,
                    audioTracks: widget.audioTracks,
                    onAudioSubtitlesPressed: _toggleAudioSubtitles,
                    onSpeedPressed: _toggleSpeed,
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (!widget.isLive &&
                          (widget.visibility?.showProgressBar ?? true))
                        AdaptiveProgressBar(
                          controller: widget.controller,
                          dragPosition: _dragPosition,
                          onDragChanged: (val) =>
                              setState(() => _dragPosition = val),
                          onDragEnd: (val) {
                            widget.controller.seekTo(
                              Duration(milliseconds: val.toInt()),
                            );
                            setState(() => _dragPosition = null);
                          },
                          styling: widget.styling,
                          chapters: widget.chapters,
                          playback: widget.playback,
                          messages: widget.messages,
                          visibility: widget.visibility,
                          onAnalyticsEvent: widget.onAnalyticsEvent,
                        ),
                      AdaptiveBottomBar(
                        controller: widget.controller,
                        isFullScreen: widget.isFullScreen,
                        isLive: widget.isLive,
                        styling: widget.styling,
                        messages: widget.messages,
                        visibility: widget.visibility,
                        qualities: widget.qualities,
                        currentQuality: widget.currentQuality,
                        onQualitySelected: widget.onQualitySelected,
                        subtitles: widget.subtitles,
                        currentSubtitleTrack: widget.currentSubtitleTrack,
                        onSubtitleSelected: widget.onSubtitleSelected,
                        chapters: widget.chapters,
                        onAnalyticsEvent: widget.onAnalyticsEvent,
                        onEnterFullscreen: widget.onEnterFullscreen,
                        onExitFullscreen: widget.onExitFullscreen,
                        onMiniPlayerPressed: onMiniPlayer,
                        showSkipButtons:
                            widget.visibility?.showSkipButtons ?? true,
                        skipDuration:
                            widget.visibility?.skipDuration ??
                            const Duration(seconds: 10),
                        title: _barTitle,
                        episodes: widget.episodes,
                        onNextEpisode: widget.onNextEpisode,
                        onEpisodesPressed: _toggleEpisodes,
                        audioTracks: widget.audioTracks,
                        onAudioSubtitlesPressed: _toggleAudioSubtitles,
                        onSpeedPressed: _toggleSpeed,
                        onSettingsPressed: _openSettings,
                        onQualityPressed: _openQualities,
                      ),
                    ],
                  ),
          ),
        );

        return Listener(
          onPointerDown: (event) => _pressedAt = event.localPosition,
          child: Stack(
            children: [
              if (!widget.isFullScreen)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: IgnorePointer(
                    ignoring: !_hasTopBarContent,
                    child: Container(
                      padding: const EdgeInsets.only(
                        top: 16,
                        left: 20,
                        right: 20,
                        bottom: 24,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            widget.styling?.topBarColor ??
                                const Color(0xCC000000),
                            (widget.styling?.topBarColor ??
                                    const Color(0xCC000000))
                                .withValues(alpha: 0.4),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      child: _hasTopBarContent
                          ? SafeArea(
                              bottom: false,
                              top: widget.isFullScreen,
                              left: widget.isFullScreen,
                              right: widget.isFullScreen,
                              child: AdaptiveTopBar(
                                isFullScreen: widget.isFullScreen,
                                onExitFullscreen: widget.onExitFullscreen,
                                isLive: widget.isLive,
                                viewerCount: widget.viewerCount,
                                qualities: widget.qualities,
                                onQualitySelected: widget.onQualitySelected,
                                onAnalyticsEvent: widget.onAnalyticsEvent,
                                messages: widget.messages,
                                styling: widget.styling,
                                visibility: widget.visibility,
                                title: widget.title,
                                subtitle: PlayerChromeUtils.episodeSubtitle(
                                  title: widget.title,
                                  episodeTitle: widget.currentEpisode?.title,
                                ),
                                episodes: widget.episodes,
                                onEpisodesPressed: _toggleEpisodes,
                                audioTracks: widget.audioTracks,
                                subtitles: widget.subtitles,
                                currentSubtitleTrack:
                                    widget.currentSubtitleTrack,
                                onSubtitleSelected: widget.onSubtitleSelected,
                                onAudioSubtitlesPressed: () => setState(() {
                                  _showAudioSubtitlesPopup =
                                      !_showAudioSubtitlesPopup;
                                  _showEpisodesDrawer = false;
                                  _showSpeedStepperPopup = false;
                                  _showSettingsMenu = false;
                                }),
                                onSpeedPressed: () => setState(() {
                                  _showSpeedStepperPopup =
                                      !_showSpeedStepperPopup;
                                  _showEpisodesDrawer = false;
                                  _showAudioSubtitlesPopup = false;
                                  _showSettingsMenu = false;
                                }),
                                onSettingsPressed: _openSettings,
                                onMiniPlayerPressed: onMiniPlayer,
                                onLockPressed: widget.onToggleScreenLock,
                              ),
                            )
                          : const SizedBox(height: 28),
                    ),
                  ),
                ),

              Positioned.fill(
                child: Column(
                  children: [
                    if (_showCenterPlayPause)
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: AdaptiveCenterPlayPause(
                            controller: widget.controller,
                            styling: widget.styling,
                            onAnalyticsEvent: widget.onAnalyticsEvent,
                            isFullScreen: widget.isFullScreen,
                          ),
                        ),
                      )
                    else
                      const Spacer(),
                    bottomControls,
                  ],
                ),
              ),

              if (widget.isFullScreen &&
                  (widget.visibility?.showScreenLockButton ?? true) &&
                  widget.onToggleScreenLock != null)
                PositionedDirectional(
                  top: 20,
                  end: 20,
                  child: SafeArea(
                    child: AdaptiveCirclePillButton(
                      icon: Icons.lock_outline_rounded,
                      tooltip: PlayerTextConfig.orBuiltIn(
                        widget.messages,
                        rtl:
                            Directionality.maybeOf(context) ==
                            TextDirection.rtl,
                      ).lockScreenText,
                      onTap: widget.onToggleScreenLock!,
                      color: widget.styling?.iconColor ?? Colors.white,
                    ),
                  ),
                ),

              // A tablet-sized window shows the episodes edge to edge.
              if (tabletFit && _showEpisodesDrawer && widget.episodes != null)
                Positioned.fill(
                  child: ResponsiveEpisodesPanel(
                    horizontal: true,
                    episodes: widget.episodes!,
                    currentEpisode: widget.currentEpisode,
                    onEpisodeSelected: (episode) {
                      widget.onEpisodeSelected?.call(episode);
                      _toggle(() => _showEpisodesDrawer = false);
                    },
                    styling: widget.styling,
                    messages: widget.messages,
                    onClose: () => _toggle(() => _showEpisodesDrawer = false),
                  ),
                ),

              if (_showSettingsMenu)
                _FloatingMenu(
                  anchor: _pressedAt,
                  bounds: constraints.biggest,
                  onClose: () => setState(() => _showSettingsMenu = false),
                  child: PlayerMenuCard(
                    styling: widget.styling,
                    child: AdaptivePlayerSettingsSheet(
                      key: ValueKey(_settingsPage),
                      initialPage: _settingsPage,
                      controller: widget.controller,
                      isLive: widget.isLive,
                      styling: widget.styling,
                      messages: widget.messages,
                      visibility: widget.visibility,
                      qualities: widget.qualities,
                      currentQuality: widget.currentQuality,
                      onQualitySelected: widget.onQualitySelected,
                      subtitles: widget.subtitles,
                      currentSubtitleTrack: widget.currentSubtitleTrack,
                      onSubtitleSelected: widget.onSubtitleSelected,
                      audioTracks: widget.audioTracks,
                      currentAudioTrack: widget.currentAudioTrack,
                      onAudioTrackSelected: widget.onAudioTrackSelected,
                      onDismiss: () =>
                          setState(() => _showSettingsMenu = false),
                      onAnalyticsEvent: widget.onAnalyticsEvent,
                    ),
                  ),
                ),

              if (_showSpeedStepperPopup)
                _FloatingMenu(
                  anchor: _pressedAt,
                  bounds: constraints.biggest,
                  onClose: () => setState(() => _showSpeedStepperPopup = false),
                  child: AdaptiveSpeedStepperPopup(
                    controller: widget.controller,
                    styling: widget.styling,
                    messages: widget.messages,
                    onClose: () =>
                        setState(() => _showSpeedStepperPopup = false),
                  ),
                ),

              if (_showAudioSubtitlesPopup)
                _FloatingMenu(
                  anchor: _pressedAt,
                  bounds: constraints.biggest,
                  onClose: () =>
                      setState(() => _showAudioSubtitlesPopup = false),
                  child: AdaptiveAudioSubtitlesPopup(
                    maxHeight: constraints.maxHeight,
                    audioTracks: _menuAudioTracks,
                    currentAudioTrack: widget.currentAudioTrack,
                    onAudioTrackSelected: (track) {
                      widget.onAudioTrackSelected?.call(track);
                      setState(() => _showAudioSubtitlesPopup = false);
                    },
                    subtitles: widget.subtitles,
                    currentSubtitleTrack: widget.currentSubtitleTrack,
                    onSubtitleSelected: (track) {
                      widget.onSubtitleSelected?.call(track);
                      setState(() => _showAudioSubtitlesPopup = false);
                    },
                    styling: widget.styling,
                    messages: widget.messages,
                  ),
                ),

              // Netflix-style Episodes Drawer (Image 5)
              if (!tabletFit &&
                  _showEpisodesDrawer &&
                  widget.episodes != null) ...[
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _showEpisodesDrawer = false),
                    child: const SizedBox.expand(),
                  ),
                ),
                PositionedDirectional(
                  bottom: widget.isFullScreen ? 60 : 52,
                  end: 20,
                  child: CallbackShortcuts(
                    bindings: {
                      const SingleActivator(LogicalKeyboardKey.escape): () {
                        setState(() => _showEpisodesDrawer = false);
                      },
                    },
                    child: Focus(
                      autofocus: true,
                      child: AdaptiveEpisodesDrawer(
                        maxWidth: math.min(440, constraints.maxWidth - 32),
                        maxHeight: math.min(
                          520,
                          math.max(180, constraints.maxHeight - 80),
                        ),
                        episodes: widget.episodes!,
                        currentEpisode: widget.currentEpisode,
                        onEpisodeSelected: (ep) {
                          widget.onEpisodeSelected?.call(ep);
                          setState(() => _showEpisodesDrawer = false);
                        },
                        styling: widget.styling,
                        messages: widget.messages,
                        onClose: () =>
                            setState(() => _showEpisodesDrawer = false),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// Holds a menu above the button that opened it, or below one in the top bar.
/// Tapping elsewhere or pressing Escape closes it.
class _FloatingMenu extends StatelessWidget {
  final Offset? anchor;
  final Size bounds;
  final VoidCallback onClose;
  final Widget child;

  const _FloatingMenu({
    required this.anchor,
    required this.bounds,
    required this.onClose,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final at = anchor ?? Offset(bounds.width, bounds.height - 40);
    final below = at.dy < bounds.height / 2;
    final left = (at.dx - playerMenuWidth / 2).clamp(
      12.0,
      math.max(12.0, bounds.width - playerMenuWidth - 12),
    );
    // Clear of the bar the button sits on.
    final gap = math.max(0.0, below ? at.dy + 28 : bounds.height - at.dy + 34);
    return Positioned.fill(
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onClose,
              child: const SizedBox.expand(),
            ),
          ),
          Positioned(
            left: left.toDouble(),
            top: below ? gap : null,
            bottom: below ? null : gap,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: math.max(96.0, bounds.height - gap - 8),
              ),
              child: CallbackShortcuts(
                bindings: {
                  const SingleActivator(LogicalKeyboardKey.escape): onClose,
                },
                child: Focus(autofocus: true, child: child),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

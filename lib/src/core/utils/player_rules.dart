/// Small rules the players share, kept apart from widgets so they can be tested.
library;

import 'dart:ui' show AppLifecycleState;

import 'package:flutter/foundation.dart' show TargetPlatform;

import '../../normal_video_player/models/video_episode.dart';
import '../../normal_video_player/models/video_quality.dart';

/// The episode "next" moves to, or `null` when there is none.
///
/// With no current episode, "next" starts the list.
VideoEpisode? nextEpisodeAfter(
  List<VideoEpisode>? episodes,
  VideoEpisode? current,
) {
  if (episodes == null || episodes.isEmpty) return null;
  final index = current == null ? -1 : episodes.indexOf(current);
  if (index == -1) return episodes.first;
  return index + 1 < episodes.length ? episodes[index + 1] : null;
}

/// A source is live when the video or the selected quality says so.
bool isLiveSource(bool videoIsLive, VideoQuality? quality) =>
    videoIsLive || (quality?.isLive ?? false);

/// The duration reported in events, or `null` when the source has no length.
int? eventDurationSeconds(Duration duration, {required bool isLive}) =>
    isLive || duration <= Duration.zero ? null : duration.inSeconds;

/// Whether the YouTube player asks for Picture-in-Picture itself when the app
/// lifecycle changes.
///
/// Only iOS needs it. Android enters PiP natively when the viewer leaves the
/// app, and reports `inactive` for things that are not leaving it, such as the
/// rotation into fullscreen.
bool youTubeStartsPipOnLifecycle(
  AppLifecycleState state,
  TargetPlatform platform,
) =>
    platform == TargetPlatform.iOS &&
    (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused);

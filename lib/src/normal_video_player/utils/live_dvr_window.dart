import 'dart:async';

import 'package:flutter/foundation.dart';

import 'hls_master_fetch.dart';

/// A length no stream reaches, given to a live controller whose platform has
/// none to report. Apple reports about a millisecond there, and video_player
/// holds every position and seek inside the reported length, so the position
/// would stand still and every seek would land on the start.
const openLiveDuration = Duration(days: 365);

/// The stretch of a live HLS stream that can still be played back, in the
/// player's own clock (the same clock `controller.value.position` reports).
@immutable
class LiveWindow {
  const LiveWindow({required this.start, required this.end});

  final Duration start;

  /// The live edge.
  final Duration end;

  Duration get length => end - start;

  /// True when [position] is at the live edge, give or take a few segments.
  bool isAtEdge(Duration position) =>
      end - position <= const Duration(seconds: 45);

  @override
  bool operator ==(Object other) =>
      other is LiveWindow && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);
}

/// Where the player's controls find the window of a controller.
final Expando<ValueNotifier<LiveWindow?>> liveWindows =
    Expando<ValueNotifier<LiveWindow?>>('liveWindow');

/// What one media playlist says about its window.
class MediaPlaylistWindow {
  MediaPlaylistWindow(this.firstSequence, this.durations, this.ended);

  final int firstSequence;
  final List<double> durations;
  final bool ended;

  double get total => durations.fold(0.0, (a, b) => a + b);
}

/// Reads `#EXT-X-MEDIA-SEQUENCE` and the `#EXTINF` lengths. Null for a master
/// playlist or for text that is not a playlist.
MediaPlaylistWindow? parseMediaPlaylistWindow(String body) {
  if (!body.trimLeft().startsWith('#EXTM3U')) return null;
  if (body.contains('#EXT-X-STREAM-INF')) return null;
  var sequence = 0;
  var ended = false;
  final durations = <double>[];
  for (final raw in body.split(RegExp(r'\r?\n'))) {
    final line = raw.trim();
    if (line.startsWith('#EXT-X-MEDIA-SEQUENCE:')) {
      sequence = int.tryParse(line.substring(22)) ?? 0;
    } else if (line.startsWith('#EXTINF:')) {
      final text = line.substring(8).split(',').first;
      final value = double.tryParse(text);
      if (value != null) durations.add(value);
    } else if (line.startsWith('#EXT-X-ENDLIST')) {
      ended = true;
    }
  }
  return MediaPlaylistWindow(sequence, durations, ended);
}

/// The first rendition of a master playlist, resolved against [master].
Uri? firstVariantOf(String body, Uri master) {
  final lines = body.split(RegExp(r'\r?\n'));
  for (var i = 0; i < lines.length; i++) {
    if (!lines[i].trim().startsWith('#EXT-X-STREAM-INF')) continue;
    for (var j = i + 1; j < lines.length; j++) {
      final next = lines[j].trim();
      if (next.isEmpty || next.startsWith('#')) continue;
      return master.resolve(next);
    }
  }
  return null;
}

/// Follows the playlist of a live stream and keeps [liveWindows] up to date
/// for the controller that plays it, so the controls can draw a seek bar and a
/// "live" button the way a sports broadcast does.
///
/// Nothing is published for a stream that keeps no past (a window shorter than
/// [minimumWindow]) or that is not HLS.
class LiveDvrTracker {
  static const minimumWindow = Duration(seconds: 60);
  static const _pollEvery = Duration(seconds: 10);

  Timer? _timer;
  Object? _controller;
  String? _source;
  Uri? _mediaUrl;
  Map<String, String>? _headers;
  ValueNotifier<LiveWindow?>? _notifier;
  int? _baseSequence;
  Duration Function()? _position;
  Future<String> Function()? _freshUrl;
  double? _shift;
  int _polls = 0;
  final Map<int, double> _lengths = {};
  bool _busy = false;

  /// Starts (or keeps) following [source] for [controller]. [enabled] false
  /// stops it.
  void follow(
    Object controller, {
    required String source,
    Map<String, String>? headers,
    required bool enabled,
    Duration Function()? position,
    Future<String> Function()? freshUrl,
  }) {
    final isHls =
        source.toLowerCase().contains('.m3u8') &&
        (source.startsWith('http://') || source.startsWith('https://'));
    if (!enabled || !isHls) {
      stop();
      return;
    }
    if (identical(_controller, controller) && _source == source) return;
    stop();
    _controller = controller;
    _source = source;
    _headers = headers;
    _position = position;
    _freshUrl = freshUrl;
    _notifier = ValueNotifier<LiveWindow?>(null);
    liveWindows[controller] = _notifier;
    _poll();
    _timer = Timer.periodic(_pollEvery, (_) => _poll());
  }

  Future<void> _poll() async {
    if (_busy || _source == null) return;
    _busy = true;
    final notifier = _notifier;
    final source = _source;
    try {
      var url = _mediaUrl ?? Uri.parse(source!);
      var text = await fetchPlaylistText(url.toString(), _headers);
      // A signed address may have run out by now: ask for another.
      if (text == null && _freshUrl != null) {
        _mediaUrl = null;
        url = Uri.parse(await _freshUrl!());
        text = await fetchPlaylistText(url.toString(), _headers);
      }
      if (text == null) return;
      if (text.contains('#EXT-X-STREAM-INF')) {
        // The first rendition has the same window as the others.
        final variant = firstVariantOf(text, url);
        if (variant == null) return;
        _mediaUrl = variant;
        text = await fetchPlaylistText(variant.toString(), _headers);
        if (text == null) return;
      }
      if (notifier != _notifier || source != _source) return;
      final media = parseMediaPlaylistWindow(text);
      if (media == null ||
          media.ended ||
          media.durations.isEmpty ||
          Duration(milliseconds: (media.total * 1000).round()) <
              minimumWindow) {
        notifier?.value = null;
        return;
      }
      _baseSequence ??= media.firstSequence;
      for (var i = 0; i < media.durations.length; i++) {
        _lengths[media.firstSequence + i] = media.durations[i];
      }
      // What slid out of the playlist since this player started is the part of
      // the player's clock that can no longer be played back.
      var dropped = 0.0;
      for (var seq = _baseSequence!; seq < media.firstSequence; seq++) {
        dropped += _lengths[seq] ?? 0;
      }
      // Players differ on where their clock starts (the playlist's first
      // segment, or the moment the viewer joined). The viewer joins at the live
      // edge, so the first reading of the clock says where the edge is.
      _polls++;
      final playlistEnd = dropped + media.total;
      final now = _position?.call().inMilliseconds ?? 0;
      if (_shift == null && (now > 0 || _polls >= 2)) {
        _shift = now / 1000 - playlistEnd;
      }
      final shift = _shift;
      if (shift == null) return;
      final start = Duration(milliseconds: ((dropped + shift) * 1000).round());
      final end = Duration(
        milliseconds: ((playlistEnd + shift) * 1000).round(),
      );
      notifier?.value = LiveWindow(start: start, end: end);
    } finally {
      _busy = false;
    }
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _notifier?.value = null;
    _notifier = null;
    _controller = null;
    _source = null;
    _mediaUrl = null;
    _baseSequence = null;
    _position = null;
    _freshUrl = null;
    _shift = null;
    _polls = 0;
    _lengths.clear();
  }
}

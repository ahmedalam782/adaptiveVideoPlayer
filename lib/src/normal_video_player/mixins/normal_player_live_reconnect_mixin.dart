import 'dart:async';
import 'dart:developer';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../normal_video_player.dart';

/// Keeps opening a live stream that dropped until it comes back. A new
/// connection starts at the newest moment of the broadcast.
mixin NormalPlayerLiveReconnectMixin on State<NormalVideoPlayer> {
  /// The stream dropped and is being opened again.
  bool reconnecting = false;

  /// Whether to play once it is back. Pausing meanwhile clears it.
  bool playAfterReconnect = false;

  /// After this long without a lasting connection the error screen shows.
  static const Duration _giveUpAfter = Duration(minutes: 10);
  static const Duration _stallLimit = Duration(seconds: 20);
  static const Duration _settledAfter = Duration(seconds: 15);

  Timer? _retry;
  Timer? _stall;
  Timer? _settled;
  Duration _waited = Duration.zero;
  int _tries = 0;

  /// Opens the video once more.
  Future<void> reopenLive();

  /// Shows the error screen.
  void giveUpLive();

  void reconnectLive({required bool play}) {
    if (reconnecting || !mounted) return;
    log('The live stream dropped, reconnecting...');
    _stall?.cancel();
    _settled?.cancel();
    playAfterReconnect = play;
    setState(() => reconnecting = true);
    retryLive();
  }

  /// The next attempt, a little later each time.
  void retryLive() {
    _retry?.cancel();
    if (_waited > _giveUpAfter) {
      cancelReconnect();
      giveUpLive();
      return;
    }
    final wait = Duration(seconds: math.min(_tries * 2, 10));
    _tries++;
    // The loading time of a failed attempt counts too.
    _waited += wait + const Duration(seconds: 2);
    _retry = Timer(wait, () {
      if (mounted) reopenLive();
    });
  }

  /// A new connection is up. It counts once it has lasted a while.
  void liveReconnected() {
    reconnecting = false;
    _settled?.cancel();
    _settled = Timer(_settledAfter, () {
      _tries = 0;
      _waited = Duration.zero;
    });
  }

  /// Reconnects a stream that has been loading for too long.
  void watchForStall({required bool buffering}) {
    if (!buffering) {
      _stall?.cancel();
      _stall = null;
    } else {
      _stall ??= Timer(_stallLimit, () {
        _stall = null;
        reconnectLive(play: true);
      });
    }
  }

  /// Another video was chosen, or the player is closing.
  void cancelReconnect() {
    _retry?.cancel();
    _stall?.cancel();
    _settled?.cancel();
    _stall = null;
    _tries = 0;
    _waited = Duration.zero;
    reconnecting = false;
  }

  @override
  void dispose() {
    cancelReconnect();
    super.dispose();
  }
}

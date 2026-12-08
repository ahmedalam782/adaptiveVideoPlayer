/// Helper utility to detect non-fatal, transient playback interruptions.
library;

/// Returns `true` if [message] describes a benign browser/platform interruption
/// (such as Chrome AbortError when play is followed by pause, or autoplay policies)
/// that should not fail the player or display an error screen to the user.
bool isBenignPlaybackError(String? message) {
  if (message == null || message.isEmpty) return false;
  final lower = message.toLowerCase();
  return lower.contains('interrupted by a call to pause') ||
      lower.contains('play() request was interrupted') ||
      lower.contains('aborterror') ||
      lower.contains('ldlk22') ||
      lower.contains('interrupted by a new load request') ||
      lower.contains('notallowederror') ||
      lower.contains("didn't interact with the document first");
}

/// Returns `true` if [message] describes a connection that dropped, which a
/// reload usually fixes. On Windows this happens after a long pause, because the
/// server closes the idle connection.
bool isNetworkPlaybackError(String? message) {
  if (message == null || message.isEmpty) return false;
  final lower = message.toLowerCase();
  return lower.startsWith('tcp:') ||
      lower.startsWith('tls:') ||
      lower.contains('ffurl_read') ||
      lower.contains('connection reset') ||
      lower.contains('connection timed out') ||
      lower.contains('media_err_network') ||
      lower.contains('err_network') ||
      lower.contains('source error');
}

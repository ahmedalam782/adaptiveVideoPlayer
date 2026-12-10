import '../models/video_file_extension.dart';
import 'video_player_web_safe.dart';

/// Tells the engine about a stream, from the link or the stated [extension].
VideoFormat? videoFormatHint(String url, [VideoFileExtension? extension]) {
  if (extension == VideoFileExtension.hls || url.contains('.m3u8')) {
    return VideoFormat.hls;
  }
  if (extension == VideoFileExtension.dash || url.contains('.mpd')) {
    return VideoFormat.dash;
  }
  return null;
}

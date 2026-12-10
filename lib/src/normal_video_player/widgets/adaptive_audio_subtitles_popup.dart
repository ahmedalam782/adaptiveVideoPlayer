import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../youtube_player/models/player_style_config.dart';
import '../../youtube_player/models/player_text_config.dart';
import '../models/audio_track.dart';
import '../models/subtitle_track.dart';
import '../../core/widgets/player_tokens.dart';
import 'player_menu.dart';

/// Audio and subtitle picker, drawn like the other player menus.
///
/// [immersive] sits at the bottom of a phone or tablet. Otherwise it is a card.
class ResponsiveAudioSubtitlesPanel extends StatelessWidget {
  final List<AudioTrack>? audioTracks;
  final AudioTrack? currentAudioTrack;
  final ValueChanged<AudioTrack>? onAudioTrackSelected;
  final List<SubtitleTrack>? subtitles;
  final SubtitleTrack? currentSubtitleTrack;
  final ValueChanged<SubtitleTrack?>? onSubtitleSelected;
  final PlayerStyleConfig? styling;
  final PlayerTextConfig? messages;
  final VoidCallback? onClose;

  /// Bottom sheet used on phone and tablet.
  final bool immersive;

  /// Caps the card so it stays inside smaller windows.
  final double? maxWidth;
  final double? maxHeight;

  const ResponsiveAudioSubtitlesPanel({
    super.key,
    this.audioTracks,
    this.currentAudioTrack,
    this.onAudioTrackSelected,
    this.subtitles,
    this.currentSubtitleTrack,
    this.onSubtitleSelected,
    this.styling,
    this.messages,
    this.onClose,
    this.immersive = false,
    this.maxWidth,
    this.maxHeight,
  });

  @override
  Widget build(BuildContext context) {
    final direction =
        messages?.resolveTextDirection(context) ??
        Directionality.maybeOf(context) ??
        TextDirection.ltr;
    final text = PlayerTextConfig.orBuiltIn(
      messages,
      rtl: direction == TextDirection.rtl,
    );
    final color = styling?.iconColor ?? Colors.white;
    final accent = styling?.progressBarPlayedColor ?? PlayerTokens.accent;
    final audio = audioTracks ?? const <AudioTrack>[];
    final subs = subtitles ?? const <SubtitleTrack>[];
    final currentAudio = currentAudioTrack ?? audio.firstOrNull;

    PlayerMenuChoice choice(String label, bool selected, VoidCallback onTap) =>
        PlayerMenuChoice(
          label: label,
          selected: selected,
          color: color,
          accent: accent,
          onTap: onTap,
        );

    final list = Directionality(
      textDirection: direction,
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(6),
        children: [
          if (subs.isNotEmpty || audio.isEmpty) ...[
            PlayerMenuHeader(title: text.subtitlesText),
            choice(
              text.offText,
              currentSubtitleTrack == null,
              () => onSubtitleSelected?.call(null),
            ),
            for (final track in subs)
              choice(
                track.title,
                currentSubtitleTrack?.id == track.id,
                () => onSubtitleSelected?.call(track),
              ),
          ],
          if (audio.isNotEmpty) ...[
            PlayerMenuHeader(title: text.audioText),
            for (final track in audio)
              choice(
                track.label,
                currentAudio?.id == track.id,
                () => onAudioTrackSelected?.call(track),
              ),
          ],
        ],
      ),
    );

    return immersive
        ? PlayerMenuSheet(styling: styling, child: list)
        : ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight ?? 380),
            child: PlayerMenuCard(
              styling: styling,
              width: math.min(playerMenuWidth, maxWidth ?? playerMenuWidth),
              child: list,
            ),
          );
  }
}

/// Previous name. Prefer [ResponsiveAudioSubtitlesPanel].
typedef AdaptiveAudioSubtitlesPopup = ResponsiveAudioSubtitlesPanel;

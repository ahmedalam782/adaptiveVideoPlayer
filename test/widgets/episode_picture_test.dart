import 'package:adaptive_video_player/src/normal_video_player/models/video_episode.dart';
import 'package:adaptive_video_player/src/normal_video_player/widgets/responsive/episode_picture.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pump(WidgetTester tester, VideoEpisode episode) =>
      tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            width: 100,
            height: 58,
            child: EpisodePicture(episode: episode),
          ),
        ),
      );

  testWidgets('no picture shows the episode number', (tester) async {
    await pump(
      tester,
      const VideoEpisode(id: 'a', number: 2, title: 'Two', videoUrl: 'x'),
    );
    expect(find.text('2'), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('a picture link shows an image', (tester) async {
    await pump(
      tester,
      const VideoEpisode(
        id: 'a',
        number: 2,
        title: 'Two',
        videoUrl: 'x',
        thumbnailUrl: 'https://example.com/a.jpg',
      ),
    );
    expect(find.byType(Image), findsOneWidget);
  });
}

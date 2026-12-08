part of 'cases.dart';

/// Runs without sound, for automated runs.
const bool _silent = bool.fromEnvironment('EXAMPLE_MUTED');

const _oceanPoster = NetworkImage('https://vjs.zencdn.net/v/oceans.png');

/// Stands for an item from your API.
class _Post {
  _Post(this.url, this.owner, this.caption, this.likes, {this.poster});

  final String url;
  final String owner;
  final String caption;
  final ImageProvider? poster;
  int likes;
  bool liked = false;
  bool saved = false;
  bool followed = false;
  final List<ReelComment> comments = [];
}

List<_Post> _posts(BuildContext context) => [
  _Post(
    Samples.oceans,
    _say(context, 'Ocean channel', 'قناة المحيط'),
    _say(context, 'Life along the coast.', 'الحياة على الساحل.'),
    12500,
    poster: _oceanPoster,
  ),
  _Post(
    Samples.bunny360,
    _say(context, 'Meadow', 'المرعى'),
    _say(context, 'A quiet morning.', 'صباح هادي.'),
    340,
  ),
  _Post(
    Samples.bunny720,
    _say(context, 'Meadow HD', 'المرعى بجودة أعلى'),
    _say(context, 'The same story, sharper.', 'نفس القصة بجودة أعلى.'),
    87,
  ),
];

void _toast(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(content: Text(text), duration: const Duration(seconds: 2)),
    );
}

ReelVideo _reelVideo(_Post post) =>
    ReelVideo(url: post.url, thumbnail: post.poster);

class ReelsCase extends StatefulWidget {
  const ReelsCase({super.key});

  @override
  State<ReelsCase> createState() => _ReelsCaseState();
}

class _ReelsCaseState extends State<ReelsCase> {
  final _reels = ReelsController(muted: _silent);
  List<_Post>? _items;

  @override
  void dispose() {
    _reels.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final posts = _items ??= _posts(context);
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: AdaptiveReelsPlayer<_Post>(
            controller: _reels,
            text: _playerText(context),
            videos: posts,
            // Your API in a real app: pages until it answers with nothing.
            loadMore: (page) async {
              final next = page < 8 ? _posts(context) : <_Post>[];
              await Future<void>.delayed(const Duration(seconds: 1));
              return next;
            },
            video: _reelVideo,
            channel: (post) => ReelChannel(
              name: post.owner,
              followed: post.followed,
              onFollow: () => setState(() => post.followed = !post.followed),
            ),
            description: (post) => post.caption,
            actions: (post) => [
              ReelAction.like(
                active: post.liked,
                count: post.likes,
                onTap: () => setState(() {
                  post.liked = !post.liked;
                  post.likes += post.liked ? 1 : -1;
                }),
              ),
              ReelAction.comment(count: post.comments.length),
              ReelAction.save(
                active: post.saved,
                onTap: () => setState(() => post.saved = !post.saved),
              ),
              ReelAction.share(onTap: () => _toast(context, 'share')),
              // A button of your own.
              ReelAction(
                icon: const Icon(Icons.flag_outlined),
                label: _say(context, 'Report', 'إبلاغ'),
                onTap: () => _toast(context, 'report'),
              ),
            ],
            // Your server in a real app; a list in memory here.
            comments: ReelComments<_Post>(
              load: (post, page) async =>
                  page == 0 ? List.of(post.comments) : const [],
              send: (post, text) async {
                final you = _say(context, 'You', 'إنت');
                await Future<void>.delayed(const Duration(seconds: 1));
                final comment = ReelComment(
                  id: '${post.comments.length}',
                  author: you,
                  text: text,
                );
                setState(() => post.comments.insert(0, comment));
                return comment;
              },
              like: (comment) async {},
            ),
            onSearch: () => _toast(context, 'onSearch'),
            onBack: () => Navigator.of(context).pop(),
            onView: (post, watched) =>
                debugPrint('onView ${post.owner} ${watched.inSeconds}s'),
          ),
        ),
      ),
    );
  }
}

class StoriesCase extends StatelessWidget {
  const StoriesCase({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: AdaptiveStoriesPlayer<_Post>(
            startMuted: _silent,
            text: _playerText(context),
            stories: _posts(context),
            video: _reelVideo,
            channel: (post) => ReelChannel(name: post.owner),
            actions: (post) => [
              ReelAction(
                icon: const Icon(Icons.favorite_border_rounded),
                onTap: () => _toast(context, 'like'),
              ),
              ReelAction(
                icon: const Icon(Icons.share_rounded),
                onTap: () => _toast(context, 'share'),
              ),
            ],
            onReply: (post, reply) => _toast(context, 'onReply: $reply'),
            onClose: () => Navigator.of(context).pop(),
            onFinished: () => Navigator.of(context).pop(),
          ),
        ),
      ),
    );
  }
}

class AudioCase extends StatelessWidget {
  const AudioCase({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_say(context, 'Sound only', 'صوت بس'))),
      body: AdaptiveAudioPlayer(
        subtitle: _say(context, 'A short episode', 'حلقة قصيرة'),
        config: VideoConfig(
          videoUrl: Samples.recitation,
          title: _say(context, 'Recitation', 'تلاوة'),
          buttons: [
            PlayerButton(
              icon: Icons.share_rounded,
              label: _say(context, 'Share', 'مشاركة'),
              onTap: () => _toast(context, 'share'),
            ),
          ],
          playerConfig: YouTubePlayerConfig(
            text: _playerText(context),
            playback: const PlayerPlaybackConfig(mute: _silent),
          ),
        ),
      ),
    );
  }
}

class ListCase extends StatelessWidget {
  const ListCase({super.key});

  @override
  Widget build(BuildContext context) {
    final text = _playerText(context);
    final posts = _posts(context);
    Widget card(_Post post, {required bool silent}) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: AdaptiveVideoPreview(
        video: _reelVideo(post),
        autoPlayMuted: silent,
        duration: const Duration(seconds: 46),
        text: text,
        onTap: () => _toast(context, 'onTap: ${post.owner}'),
      ),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(_say(context, 'List and slider', 'قايمة وسلايدر')),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            children: [
              card(posts[0], silent: true),
              card(posts[0], silent: false),
              AdaptiveVideoSlider<_Post>(
                title: _say(context, 'New', 'جديدنا'),
                videos: posts,
                video: _reelVideo,
                text: text,
                onTap: (post) => _toast(context, 'onTap: ${post.owner}'),
              ),
              const SizedBox(height: 16),
              card(posts[1], silent: true),
              card(posts[2], silent: true),
            ],
          ),
        ),
      ),
    );
  }
}

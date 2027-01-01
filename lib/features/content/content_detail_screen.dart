import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart' hide PlayerState;

import '../../core/api_client.dart' show apiUrl;
import '../../core/theme.dart';
import '../home/home_provider.dart';
import 'content_detail_provider.dart';

/// Reached by tapping a content card on Accueil — adapts its body to the
/// item's format (Article / Audio / Programme), since all three share the
/// same `GET /content/:id` shape but render completely differently.
class ContentDetailScreen extends ConsumerWidget {
  const ContentDetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = ref.watch(contentDetailProvider(id));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: item.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Contenu indisponible : $e')),
          data: (content) => _ContentBody(content: content),
        ),
      ),
    );
  }
}

class _ContentBody extends StatelessWidget {
  const _ContentBody({required this.content});
  final ContentItem content;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => context.pop(),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            children: [
              for (final tag in content.tags)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.tagBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(tag,
                      style: const TextStyle(
                          fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primary)),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(content.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text('${content.format} · ${content.length}',
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 24),
          switch (content.format) {
            'Article' => _ArticleBody(text: content.body),
            'Audio' => _AudioBody(
                url: content.audioUrl,
                videoUrl: content.videoUrl,
                title: content.title,
              ),
            'Programme' => _ProgrammeBody(steps: content.steps ?? const []),
            _ => const SizedBox.shrink(),
          },
        ],
      ),
    );
  }
}

class _ArticleBody extends StatelessWidget {
  const _ArticleBody({required this.text});
  final String? text;

  @override
  Widget build(BuildContext context) {
    if (text == null || text!.isEmpty) {
      return Text('Cet article n\'a pas encore de texte.',
          style: Theme.of(context).textTheme.bodySmall);
    }
    return Text(
      text!,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.6),
    );
  }
}

class _ProgrammeBody extends StatelessWidget {
  const _ProgrammeBody({required this.steps});
  final List<ContentStep> steps;

  @override
  Widget build(BuildContext context) {
    if (steps.isEmpty) {
      return Text('Ce programme n\'a pas encore d\'étapes.',
          style: Theme.of(context).textTheme.bodySmall);
    }
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(steps[i].title,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
                if (steps[i].author != null) ...[
                  const SizedBox(height: 2),
                  Text(steps[i].author!, style: Theme.of(context).textTheme.bodySmall),
                ],
                const SizedBox(height: 6),
                Text(steps[i].description, style: Theme.of(context).textTheme.bodySmall),
                if (steps[i].freeAvailable && steps[i].freeUrl != null) ...[
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () => context.push('/pdf', extra: {
                      'url': apiUrl(steps[i].freeUrl!),
                      'title': steps[i].title,
                    }),
                    icon: const Icon(Icons.menu_book, size: 18),
                    label: const Text('Lire le livre'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _AudioBody extends StatefulWidget {
  const _AudioBody({required this.url, this.videoUrl, required this.title});
  final String? url;
  final String? videoUrl;
  final String title;

  @override
  State<_AudioBody> createState() => _AudioBodyState();
}

class _AudioBodyState extends State<_AudioBody> {
  final _player = AudioPlayer();
  bool _playing = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  YoutubePlayerController? _videoController;

  @override
  void initState() {
    super.initState();
    _player.onPlayerStateChanged.listen((state) {
      if (mounted) setState(() => _playing = state == PlayerState.playing);
    });
    _player.onPositionChanged.listen((p) {
      if (mounted) setState(() => _position = p);
    });
    _player.onDurationChanged.listen((d) {
      if (mounted) setState(() => _duration = d);
    });
    final videoId =
        widget.videoUrl == null ? null : YoutubePlayerController.convertUrlToId(widget.videoUrl!);
    if (videoId != null) {
      _videoController = YoutubePlayerController.fromVideoId(
        videoId: videoId,
        autoPlay: false,
        params: const YoutubePlayerParams(showFullscreenButton: true),
      );
    }
  }

  @override
  void dispose() {
    _player.dispose();
    _videoController?.close();
    super.dispose();
  }

  Future<void> _toggle() async {
    final url = widget.url;
    if (url == null || url.isEmpty) return;
    if (_playing) {
      await _player.pause();
    } else if (_position == Duration.zero) {
      await _player.play(UrlSource(url));
    } else {
      await _player.resume();
    }
  }

  String _fmt(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final hasAudio = widget.url != null && widget.url!.isNotEmpty;
    final hasVideo = _videoController != null;
    if (!hasAudio && !hasVideo) {
      return Text('Ce contenu n\'est pas encore disponible.',
          style: Theme.of(context).textTheme.bodySmall);
    }
    final total = _duration.inMilliseconds == 0 ? 1 : _duration.inMilliseconds;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          if (hasAudio)
            Row(
              children: [
                IconButton.filled(
                  onPressed: _toggle,
                  icon: Icon(_playing ? Icons.pause : Icons.play_arrow),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(52, 52),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Slider(
                        value: _position.inMilliseconds.clamp(0, total).toDouble(),
                        max: total.toDouble(),
                        activeColor: AppColors.primary,
                        onChanged: (v) => _player.seek(Duration(milliseconds: v.toInt())),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(_fmt(_position), style: Theme.of(context).textTheme.bodySmall),
                            Text(_fmt(_duration), style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          if (hasVideo) ...[
            if (hasAudio) const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: YoutubePlayer(controller: _videoController!, aspectRatio: 16 / 9),
            ),
          ],
        ],
      ),
    );
  }
}

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app/core/parser/chordpro_parser.dart';
import 'package:app/core/state/settings_provider.dart';
import 'package:app/features/live_mode/widgets/chord_line_widget.dart';
import 'package:app/core/parser/transposer.dart';
import 'package:just_audio/just_audio.dart';

class LiveView extends ConsumerStatefulWidget {
  final ParsedSong song;
  final VoidCallback onEdit;
  final bool isPreview;

  const LiveView({
    super.key,
    required this.song,
    required this.onEdit,
    this.isPreview = false,
  });

  @override
  ConsumerState<LiveView> createState() => _LiveViewState();
}

class _LiveViewState extends ConsumerState<LiveView> {
  int _transposeAmount = 0;
  bool _isFullscreen = false;
  final ScrollController _scrollController = ScrollController();

  // Auto-scroll state
  bool _isAutoScrolling = false;
  final double _scrollSpeed = 50.0; // pixels per second
  Timer? _scrollTimer;

  // Audio player
  late AudioPlayer _player;
  bool _isPlayingAudio = false;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _initAudio();
  }

  Future<void> _initAudio() async {
    if (widget.song.audio != null) {
      try {
        // Assume audio file is in the same directory, or bundle
        // For now, if it's an asset or URL:
        // await _player.setAudioSource(AudioSource.uri(Uri.parse(widget.song.audio!)));
      } catch (e) {
        debugPrint("Error loading audio: $e");
      }
    }
  }

  @override
  void dispose() {
    _scrollTimer?.cancel();
    _scrollController.dispose();
    _player.dispose();
    super.dispose();
  }

  void _toggleAutoScroll() {
    setState(() {
      _isAutoScrolling = !_isAutoScrolling;
    });

    if (_isAutoScrolling) {
      _startAutoScroll();
    } else {
      _scrollTimer?.cancel();
    }
  }

  void _startAutoScroll() {
    const fps = 60;
    const duration = Duration(milliseconds: 1000 ~/ fps);
    _scrollTimer = Timer.periodic(duration, (timer) {
      if (!_scrollController.hasClients) return;

      final maxScroll = _scrollController.position.maxScrollExtent;
      final currentScroll = _scrollController.offset;

      if (currentScroll >= maxScroll) {
        _toggleAutoScroll();
        return;
      }

      // Calculate scroll increment per frame based on speed (pixels/sec)
      final increment = _scrollSpeed / fps;

      _scrollController.jumpTo(currentScroll + increment);
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final isHungarian = settings.notationSystem == NotationSystem.hungarian;

    // Optional: Hide status bar for immersive view if requested
    // SystemChrome.setEnabledSystemUIMode(_isFullscreen ? SystemUiMode.immersive : SystemUiMode.edgeToEdge);

    if (widget.isPreview) {
      return Scaffold(
        body: _buildSongContent(isHungarian),
      );
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: _isFullscreen
          ? null
          : AppBar(
              backgroundColor: Theme.of(context).colorScheme.surface.withAlpha(200),
              elevation: 0,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.song.title, style: const TextStyle(fontSize: 16)),
                  Text(widget.song.artist, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal)),
                ],
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: widget.onEdit,
                ),
                IconButton(
                  icon: const Icon(Icons.fullscreen),
                  onPressed: () {
                    setState(() {
                      _isFullscreen = true;
                    });
                  },
                ),
              ],
            ),
      body: GestureDetector(
        onTap: () {
          if (_isFullscreen) {
            setState(() {
              _isFullscreen = false;
            });
          }
        },
        child: SafeArea(
          top: !_isFullscreen,
          child: Column(
            children: [
              if (!_isFullscreen) _buildTranspositionBar(),
              Expanded(
                child: _buildSongContent(isHungarian),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _toggleAutoScroll,
        child: Icon(_isAutoScrolling ? Icons.pause : Icons.play_arrow),
      ),
    );
  }

  Widget _buildTranspositionBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Theme.of(context).colorScheme.surface.withAlpha(200),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.remove),
                onPressed: () {
                  setState(() {
                    _transposeAmount--;
                  });
                },
              ),
              Text(
                _transposeAmount == 0
                    ? 'Key: ${widget.song.key.isNotEmpty ? widget.song.key : "Original"}'
                    : '${_transposeAmount > 0 ? "+" : ""}$_transposeAmount',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () {
                  setState(() {
                    _transposeAmount++;
                  });
                },
              ),
            ],
          ),
          if (widget.song.audio != null)
            IconButton(
              icon: Icon(_isPlayingAudio ? Icons.pause_circle_filled : Icons.play_circle_filled),
              iconSize: 36,
              color: Theme.of(context).colorScheme.primary,
              onPressed: () async {
                if (_isPlayingAudio) {
                  await _player.pause();
                } else {
                  await _player.play();
                }
                setState(() {
                  _isPlayingAudio = !_isPlayingAudio;
                });
              },
            ),
        ],
      ),
    );
  }

  Widget _buildSongContent(bool isHungarian) {
    // Calculate new key for transposer
    String? newKey;
    if (widget.song.key.isNotEmpty) {
      newKey = Transposer.transposeChord(widget.song.key, _transposeAmount, isHungarian: isHungarian);
    }

    return SingleChildScrollView(
      controller: _scrollController,
      padding: const EdgeInsets.all(16.0).copyWith(bottom: 100), // padding for FAB
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: widget.song.lines.map((line) {

          Widget lineWidget = Padding(
            padding: const EdgeInsets.only(bottom: 4.0),
            child: ChordLineWidget(
              line: line,
              transposeAmount: _transposeAmount,
              isHungarian: isHungarian,
              targetKey: newKey,
            ),
          );

          if (line.isChorus) {
            return Container(
              margin: const EdgeInsets.only(bottom: 4.0),
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: Theme.of(context).colorScheme.primary,
                    width: 4.0,
                  ),
                ),
              ),
              padding: const EdgeInsets.only(left: 12.0),
              child: lineWidget,
            );
          }

          return lineWidget;
        }).toList(),
      ),
    );
  }
}

import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../../../core/formatters.dart';

/// Play/pause button with a progress bar for a recorded voice note.
class VoicePlayer extends StatefulWidget {
  final String path;
  final int durationMs;
  final Color color;

  const VoicePlayer({super.key, required this.path, required this.durationMs, required this.color});

  @override
  State<VoicePlayer> createState() => _VoicePlayerState();
}

class _VoicePlayerState extends State<VoicePlayer> {
  final _player = AudioPlayer();
  final _subscriptions = <StreamSubscription>[];
  bool _isPlaying = false;
  Duration _position = Duration.zero;

  Duration get _duration => Duration(milliseconds: widget.durationMs);

  double get _progress => widget.durationMs > 0
      ? (_position.inMilliseconds / widget.durationMs).clamp(0.0, 1.0)
      : 0.0;

  @override
  void initState() {
    super.initState();
    _subscriptions
      ..add(_player.onPositionChanged.listen((p) {
        if (mounted) setState(() => _position = p);
      }))
      ..add(_player.onPlayerComplete.listen((_) {
        if (mounted) {
          setState(() {
            _isPlaying = false;
            _position = Duration.zero;
          });
        }
      }));
  }

  @override
  void dispose() {
    for (final s in _subscriptions) {
      s.cancel();
    }
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_isPlaying) {
      await _player.pause();
    } else {
      await _player.play(DeviceFileSource(widget.path));
    }
    if (mounted) setState(() => _isPlaying = !_isPlaying);
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color;
    return SizedBox(
      width: 180,
      child: Row(children: [
        GestureDetector(
          onTap: _toggle,
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Icon(_isPlaying ? Icons.pause : Icons.play_arrow, color: Colors.white, size: 20),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              LinearProgressIndicator(
                value: _progress,
                backgroundColor: color.withValues(alpha: 0.2),
                valueColor: AlwaysStoppedAnimation(color),
                minHeight: 3,
              ),
              const SizedBox(height: 4),
              Text(
                formatDuration(_isPlaying ? _position : _duration),
                style: TextStyle(fontSize: 10, color: color.withValues(alpha: 0.7)),
              ),
            ],
          ),
        ),
      ]),
    );
  }
}

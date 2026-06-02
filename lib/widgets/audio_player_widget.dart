// lib/widgets/audio_player_widget.dart
// Audio Player Widget — Simple play icon + progress indicator
// No waveforms. Minimal, accessible.
// Agent: ok-computer (Agent C)

import 'package:flutter/material.dart';

class AudioPlayerWidget extends StatefulWidget {
  final String? audioPath;
  final VoidCallback? onPlay;
  final VoidCallback? onStop;
  final bool isPlaying;
  final double? progress; // 0.0 to 1.0

  const AudioPlayerWidget({
    super.key,
    this.audioPath,
    this.onPlay,
    this.onStop,
    this.isPlaying = false,
    this.progress,
  });

  @override
  State<AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<AudioPlayerWidget> {
  @override
  Widget build(BuildContext context) {
    final bool hasAudio = widget.audioPath != null && widget.audioPath!.isNotEmpty;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.black12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Play/Stop button
          Material(
            color: hasAudio ? const Color(0xFF00695C) : Colors.grey,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              onTap: hasAudio
                  ? (widget.isPlaying ? widget.onStop : widget.onPlay)
                  : null,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  widget.isPlaying ? Icons.stop : Icons.play_arrow,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Progress bar or status text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.isPlaying && widget.progress != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: widget.progress,
                      backgroundColor: Colors.grey.shade300,
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF00695C)),
                      minHeight: 4,
                    ),
                  )
                else
                  Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  hasAudio
                      ? (widget.isPlaying ? 'Playing...' : 'Tap to play')
                      : 'No audio recorded',
                  style: TextStyle(
                    fontFamily: 'NotoSans',
                    fontSize: 12,
                    color: hasAudio ? Colors.black54 : Colors.black38,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

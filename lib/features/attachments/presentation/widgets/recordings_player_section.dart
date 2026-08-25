import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../../data/models/attachment.dart';

/// Embedded playback (play/pause/seek) for one or more RECORDING
/// attachments, using the backend-provided `fileUrl` exactly as returned
/// — never a constructed R2 URL or `r2ObjectKey` (CLAUDE.md Phase 14B
/// Part 2). Built for `EditInquiryScreen`, where the employee needs to
/// listen while filling the rest of the form — `InquiryDetailScreen`
/// keeps its existing "open externally" behavior unchanged (Part 8).
///
/// One shared [AudioPlayer] backs the whole list — starting playback on
/// a different recording stops whichever one was playing, so at most one
/// plays at a time (Part 5). The player is disposed with this widget.
class RecordingsPlayerSection extends StatefulWidget {
  const RecordingsPlayerSection({super.key, required this.recordings});

  final List<Attachment> recordings;

  @override
  State<RecordingsPlayerSection> createState() => _RecordingsPlayerSectionState();
}

class _RecordingsPlayerSectionState extends State<RecordingsPlayerSection> {
  final _player = AudioPlayer();
  String? _activeAttachmentId;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  bool _isPlaying = false;
  bool _isSeeking = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _player.onPositionChanged.listen((position) {
      if (mounted && !_isSeeking) setState(() => _position = position);
    });
    _player.onDurationChanged.listen((duration) {
      if (mounted) setState(() => _duration = duration);
    });
    _player.onPlayerStateChanged.listen((state) {
      if (mounted) setState(() => _isPlaying = state == PlayerState.playing);
    });
    _player.onPlayerComplete.listen((_) {
      if (!mounted) return;
      setState(() {
        _isPlaying = false;
        _position = Duration.zero;
      });
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _playPause(Attachment attachment) async {
    final fileUrl = attachment.fileUrl;
    if (fileUrl == null || fileUrl.isEmpty) return;

    setState(() => _error = null);
    try {
      if (_activeAttachmentId == attachment.id) {
        if (_isPlaying) {
          await _player.pause();
        } else {
          await _player.resume();
        }
        return;
      }

      // Switching to a different recording — stop whatever was playing
      // first so only one plays at a time.
      await _player.stop();
      setState(() {
        _activeAttachmentId = attachment.id;
        _position = Duration.zero;
        _duration = Duration.zero;
      });
      await _player.play(UrlSource(fileUrl));
    } catch (_) {
      if (mounted) setState(() => _error = 'Unable to play this recording. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.recordings.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final isMultiple = widget.recordings.length > 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(isMultiple ? 'Call Recordings' : 'Call Recording', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        for (final recording in widget.recordings) _buildRow(context, recording),
        if (_error != null) ...[
          const SizedBox(height: 4),
          Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
        ],
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildRow(BuildContext context, Attachment recording) {
    final theme = Theme.of(context);
    final isActive = _activeAttachmentId == recording.id;
    final isAvailable = recording.fileUrl != null && recording.fileUrl!.isNotEmpty;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  icon: Icon(isActive && _isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill),
                  iconSize: 32,
                  color: isAvailable ? theme.colorScheme.primary : theme.colorScheme.outline,
                  onPressed: isAvailable ? () => _playPause(recording) : null,
                ),
                Expanded(
                  child: Text(
                    isAvailable ? recording.fileName : '${recording.fileName} (not yet available)',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            if (isActive) ...[
              Slider(
                value: _position.inMilliseconds.clamp(0, _duration.inMilliseconds > 0 ? _duration.inMilliseconds : 1).toDouble(),
                max: _duration.inMilliseconds > 0 ? _duration.inMilliseconds.toDouble() : 1,
                onChangeStart: (_) => _isSeeking = true,
                onChanged: (value) => setState(() => _position = Duration(milliseconds: value.round())),
                onChangeEnd: (value) async {
                  await _player.seek(Duration(milliseconds: value.round()));
                  _isSeeking = false;
                },
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_formatDuration(_position), style: theme.textTheme.bodySmall),
                    Text(_formatDuration(_duration), style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

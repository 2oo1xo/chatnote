import 'dart:async';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

import '../../../core/formatters.dart';
import '../../../data/services/attachment_service.dart';
import '../../../shared/dialogs.dart';
import '../../../shared/widgets/round_icon_button.dart';

/// Bottom bar: attach button, text field, and send / record button.
class InputBar extends StatefulWidget {
  final TextEditingController controller;
  final VoidCallback onSendText;
  final VoidCallback onAttach;
  final Future<void> Function(String path, int durationMs) onVoiceRecorded;

  const InputBar({
    super.key,
    required this.controller,
    required this.onSendText,
    required this.onAttach,
    required this.onVoiceRecorded,
  });

  @override
  State<InputBar> createState() => _InputBarState();
}

class _InputBarState extends State<InputBar> {
  /// Recordings shorter than this are discarded.
  static const _minRecording = Duration(milliseconds: 500);

  final _recorder = AudioRecorder();
  Timer? _ticker;
  DateTime? _recordStart;
  Duration _recordDuration = Duration.zero;
  bool _hasText = false;

  bool get _isRecording => _recordStart != null;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    _ticker?.cancel();
    _recorder.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final hasText = widget.controller.text.trim().isNotEmpty;
    if (hasText != _hasText) setState(() => _hasText = hasText);
  }

  Future<void> _startRecording() async {
    final permission = await Permission.microphone.request();
    if (!permission.isGranted) {
      if (mounted) showSnack(context, 'Mic permission denied');
      return;
    }
    if (!await _recorder.hasPermission()) return;

    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.aacLc),
      path: AttachmentService.newVoiceRecordingPath(),
    );
    final start = DateTime.now();
    setState(() {
      _recordStart = start;
      _recordDuration = Duration.zero;
    });
    _ticker = Timer.periodic(const Duration(milliseconds: 200), (_) {
      setState(() => _recordDuration = DateTime.now().difference(start));
    });
  }

  Future<void> _stopRecording({bool cancel = false}) async {
    _ticker?.cancel();
    final path = await _recorder.stop();
    final duration = _recordDuration;
    setState(() => _recordStart = null);

    if (path == null) return;
    if (cancel || duration < _minRecording) {
      AttachmentService.deleteFile(path);
      return;
    }
    await widget.onVoiceRecorded(path, duration.inMilliseconds);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: SafeArea(
        top: false,
        child: _isRecording ? _buildRecordingRow() : _buildComposeRow(),
      ),
    );
  }

  Widget _buildComposeRow() {
    final primary = Theme.of(context).colorScheme.primary;
    return Row(children: [
      IconButton(icon: Icon(Icons.attach_file, color: Colors.grey.shade600), onPressed: widget.onAttach),
      Expanded(
        child: TextField(
          controller: widget.controller,
          minLines: 1,
          maxLines: 5,
          textInputAction: TextInputAction.newline,
          decoration: InputDecoration(
            hintText: 'Type a note…',
            filled: true,
            fillColor: Colors.grey.shade100,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: BorderSide.none),
          ),
        ),
      ),
      const SizedBox(width: 8),
      _hasText
          ? RoundIconButton(icon: Icons.arrow_upward, background: primary, onTap: widget.onSendText)
          : RoundIconButton(icon: Icons.mic, background: primary, onTap: _startRecording),
    ]);
  }

  Widget _buildRecordingRow() {
    return Row(children: [
      RoundIconButton(
        icon: Icons.delete_outline,
        background: Colors.red.shade50,
        iconColor: Colors.red,
        onTap: () => _stopRecording(cancel: true),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Row(children: [
          const _PulsingDot(),
          const SizedBox(width: 8),
          Text(
            formatDuration(_recordDuration),
            style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w600, fontSize: 15),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              'Recording…',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
          ),
        ]),
      ),
      RoundIconButton(icon: Icons.send, background: Colors.green, onTap: _stopRecording),
    ]);
  }
}

/// Blinking red dot shown while recording.
class _PulsingDot extends StatefulWidget {
  const _PulsingDot();

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.3, end: 1).animate(_controller),
      child: Container(
        width: 10,
        height: 10,
        decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
      ),
    );
  }
}

import 'dart:async';
import 'package:flutter/material.dart';
import '../services/speech_service.dart';

class AudioButton extends StatelessWidget {
  final String text;
  final String language;
  final double size;
  final Color? color;

  const AudioButton({
    super.key,
    required this.text,
    this.language = 'en-US',
    this.size = 40,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return IconButton(
      iconSize: size,
      icon: Icon(Icons.volume_up_rounded, color: color ?? theme.colorScheme.primary),
      onPressed: () async {
        if (text.isNotEmpty) {
          await SpeechService().speak(text, language: language);
        }
      },
    );
  }
}

class MicButton extends StatefulWidget {
  final Function(String) onResult;
  final VoidCallback? onReleased;
  final String localeId;
  final double size;

  const MicButton({
    super.key,
    required this.onResult,
    this.onReleased,
    this.localeId = 'ur_PK',
    this.size = 72,
  });

  @override
  State<MicButton> createState() => _MicButtonState();
}

class _MicButtonState extends State<MicButton> {
  final SpeechService _speech = SpeechService();
  bool _listening = false;
  StreamSubscription<String>? _subscription;

  @override
  void initState() {
    super.initState();
    _speech.initialize();
    _subscription = _speech.transcriptStream.listen((text) {
      if (mounted) {
        widget.onResult(text);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTapDown: (_) => _startListening(),
      onTapUp: (_) => _stopListening(),
      onTapCancel: () => _stopListening(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _listening ? theme.colorScheme.error : theme.colorScheme.primary,
          boxShadow: [
            BoxShadow(
              color: (_listening ? theme.colorScheme.error : theme.colorScheme.primary)
                  .withValues(alpha: 0.4),
              blurRadius: _listening ? 24 : 12,
              spreadRadius: _listening ? 8 : 2,
            ),
          ],
        ),
        child: Icon(
          _listening ? Icons.mic : Icons.mic_none,
          color: Colors.white,
          size: widget.size * 0.45,
        ),
      ),
    );
  }

  Future<void> _startListening() async {
    setState(() => _listening = true);
    await _speech.startListening(localeId: widget.localeId);
  }

  Future<void> _stopListening() async {
    await _speech.stopListening();
    if (mounted) {
      setState(() => _listening = false);
    }
    widget.onReleased?.call();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}


import 'package:flutter/material.dart';
import 'package:medlink/Core/Style/colors_manager.dart';
import 'package:speech_to_text/speech_to_text.dart';

class SpeechRecognition extends StatefulWidget {
  final TextEditingController controller;
  final ValueChanged<bool>? onListeningChanged;

  const SpeechRecognition({
    super.key,
    required this.controller,
    this.onListeningChanged,
  });

  @override
  State<SpeechRecognition> createState() => _SpeechRecognitionState();
}

class _SpeechRecognitionState extends State<SpeechRecognition> {
  final SpeechToText _speech = SpeechToText();

  bool _isAvailable = false;
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _initializeSpeech();
  }

  Future<void> _initializeSpeech() async {
    _isAvailable = await _speech.initialize(
      onStatus: (status) {
        if (!mounted) return;

        setState(() {
          _isListening = _speech.isListening;
        });

        widget.onListeningChanged?.call(_isListening);
      },
      onError: (error) {
        debugPrint('Speech error: ${error.errorMsg}');
      },
    );

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _startListening() async {
    if (!_isAvailable) return;

    await _speech.listen(
      onResult: (result) {
        widget.controller.value = TextEditingValue(
          text: result.recognizedWords,
          selection: TextSelection.collapsed(
            offset: result.recognizedWords.length,
          ),
        );
      },
      localeId: 'en-US',
    );

    if (!mounted) return;

    setState(() {
      _isListening = true;
    });

    widget.onListeningChanged?.call(true);
  }

  Future<void> _stopListening() async {
    await _speech.stop();

    if (!mounted) return;

    setState(() {
      _isListening = false;
    });

    widget.onListeningChanged?.call(false);
  }

  @override
  void dispose() {
    _speech.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: !_isAvailable
          ? null
          : _isListening
          ? _stopListening
          : _startListening,
      icon: Icon(_isListening ? Icons.stop : Icons.mic, color: Colors.white),
    );
  }
}

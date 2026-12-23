import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../core/theme.dart';
import '../providers/calculator_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/display_section.dart';
import '../widgets/keypad_section.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

class CalculatorHome extends StatefulWidget {
  const CalculatorHome({super.key});

  @override
  State<CalculatorHome> createState() => _CalculatorHomeState();
}

class _CalculatorHomeState extends State<CalculatorHome> {
  bool _isScientific = false;
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  bool _speechAvailable = false;

  @override
  void initState() {
    super.initState();
    unawaited(_initSpeech());
  }

  @override
  void dispose() {
    unawaited(_speech.stop());
    super.dispose();
  }

  Future<void> _initSpeech() async {
    try {
      _speechAvailable = await _speech.initialize(
        onError: (val) {
          debugPrint('Speech error: ${val.errorMsg}');
          if (!mounted) return;
          setState(() => _isListening = false);
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          _showSnackBar('Voice error: ${val.errorMsg}');
        },
        onStatus: (status) {
          debugPrint('Speech status: $status');
          // When the speech recognizer stops (e.g. timeout), update state
          if (status == 'notListening' || status == 'done') {
            if (mounted && _isListening) {
              setState(() => _isListening = false);
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
            }
          }
        },
      );
    } catch (error) {
      debugPrint('Speech initialization failed: $error');
      _speechAvailable = false;
    }
  }

  Future<void> _listen() async {
    if (_isListening) {
      // Stop listening
      setState(() => _isListening = false);
      unawaited(_speech.stop());
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      return;
    }

    // Request permission
    final status = await Permission.microphone.request();
    if (!mounted) return;
    if (status != PermissionStatus.granted) {
      _showSnackBar('Microphone permission denied.');
      return;
    }

    // Re-initialize if needed
    if (!_speechAvailable) {
      _speechAvailable = await _speech.initialize();
      if (!mounted) return;
    }

    if (_speechAvailable) {
      setState(() => _isListening = true);
      final theme = context.read<ThemeProvider>();
      if (theme.hapticFeedback) unawaited(HapticFeedback.heavyImpact());
      _showSnackBar('LISTENING...', isPersistent: true);

      unawaited(
        _speech.listen(
          onResult: (val) {
            // Only process the final result to avoid partial triggers
            if (val.finalResult && val.recognizedWords.isNotEmpty) {
              _processSpeechInput(val.recognizedWords);
            }
          },
          listenOptions: stt.SpeechListenOptions(
            listenMode: stt.ListenMode.confirmation,
            cancelOnError: true,
            partialResults: true,
          ),
        ),
      );
    } else {
      _showSnackBar('Speech recognition not available.');
    }
  }

  void _processSpeechInput(String input) {
    if (input.isEmpty) return;

    final calc = context.read<CalculatorProvider>();
    final theme = context.read<ThemeProvider>();

    // Advanced parsing: convert spoken words to math operators
    final expression = input
        .toLowerCase()
        .replaceAll('plus', '+')
        .replaceAll('add', '+')
        .replaceAll('minus', '-')
        .replaceAll('subtract', '-')
        .replaceAll('times', '*')
        .replaceAll('multiplied by', '*')
        .replaceAll('into', '*')
        .replaceAll('x', '*')
        .replaceAll('divided by', '/')
        .replaceAll('over', '/')
        .replaceAll('by', '/')
        .replaceAll('point', '.')
        .replaceAll('dot', '.')
        .replaceAll('open bracket', '(')
        .replaceAll('close bracket', ')')
        .replaceAll('open parenthesis', '(')
        .replaceAll('close parenthesis', ')')
        .replaceAll('percent', '%')
        .replaceAll(RegExp(r'[^0-9+\-*/(). %]'), '') // Only keep valid chars
        .replaceAll(' ', '');

    if (expression.isNotEmpty) {
      calc.setExpression(expression);
      calc.calculate(theme.decimalPrecision);
      if (theme.hapticFeedback) unawaited(HapticFeedback.lightImpact());
      _showSnackBar('HEARD: $expression');
    } else {
      _showSnackBar('Couldn\'t parse: "$input"');
    }

    // Stop listening after processing
    setState(() => _isListening = false);
    unawaited(_speech.stop());
  }

  void _showSnackBar(String text, {bool isPersistent = false}) {
    if (!mounted) return;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final primary = colorScheme.primary;

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            if (isPersistent) ...[
              Icon(Icons.graphic_eq, color: primary, size: 18),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Text(
                text,
                style: CosmicTypography.inter.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        duration: isPersistent
            ? const Duration(seconds: 15)
            : const Duration(seconds: 2),
        backgroundColor: isDark
            ? colorScheme.surfaceContainerHigh
            : Colors.white,
        elevation: 8,
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        action: isPersistent
            ? SnackBarAction(
                label: 'STOP',
                textColor: Colors.redAccent,
                onPressed: () {
                  if (mounted) {
                    setState(() => _isListening = false);
                  }
                  unawaited(_speech.stop());
                },
              )
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 20,
        title: Text(_isScientific ? 'Scientific' : 'InfiCalc'),
        actions: [
          IconButton(
            icon: Icon(_isScientific ? Icons.calculate : Icons.science),
            onPressed: () {
              context.read<CalculatorProvider>().clear();
              setState(() => _isScientific = !_isScientific);
            },
            tooltip: 'Toggle Scientific Mode',
          ),
          IconButton(
            icon: Icon(
              _isListening ? Icons.mic : Icons.mic_none,
              color: _isListening ? Colors.redAccent : null,
            ),
            onPressed: _listen,
            tooltip: 'Voice Command',
          ),
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const HistoryScreen()),
            ),
            tooltip: 'History',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SettingsScreen()),
            ),
            tooltip: 'Settings',
          ),
        ],
      ),
      body: Column(
        children: [
          const DisplaySection(),
          KeypadSection(isScientific: _isScientific),
        ],
      ),
    );
  }
}

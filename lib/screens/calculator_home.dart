import 'dart:async';

import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../core/glass/glass_runtime.dart';
import '../providers/calculator_provider.dart';
import '../providers/theme_provider.dart';
import '../services/app_haptics.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_scaffold.dart';
import '../widgets/common/app_snack_bar.dart';
import '../widgets/display_section.dart';
import '../widgets/keypad_section.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

class CalculatorHome extends StatefulWidget {
  const CalculatorHome({super.key, this.scientific = false});

  /// Starts directly in scientific keypad mode when opened from the Science
  /// popover destination. The regular Calc tab keeps the standard keypad.
  final bool scientific;

  @override
  State<CalculatorHome> createState() => _CalculatorHomeState();
}

class _CalculatorHomeState extends State<CalculatorHome> {
  late bool _isScientific;
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  bool _speechAvailable = false;

  @override
  void initState() {
    super.initState();
    _isScientific = widget.scientific;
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
      AppHaptics.tap(context, strength: AppHapticStrength.heavy);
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
      AppHaptics.tap(context, strength: AppHapticStrength.light);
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
    AppSnackBar.show(
      context,
      text,
      leadingIcon: isPersistent ? Icons.graphic_eq : null,
      duration: isPersistent
          ? const Duration(seconds: 15)
          : const Duration(seconds: 2),
      actionLabel: isPersistent ? 'STOP' : null,
      onAction: isPersistent
          ? () {
              if (mounted) {
                setState(() => _isListening = false);
              }
              unawaited(_speech.stop());
            }
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: _isScientific ? 'Scientific' : 'InfiCalc',
      actions: [
        AppIconButton(
          icon: _isListening ? Icons.mic : Icons.mic_none,
          color: _isListening ? Colors.redAccent : null,
          onPressed: _listen,
          tooltip: 'Voice Command',
        ),
        GlassMorphTrigger(
          builder: (context, anchor) => AppIconButton(
            icon: Icons.history,
            onPressed: () => GlassModalSheet.show<void>(
              context: context,
              morphFrom: anchor,
              detents: const {GlassSheetDetent.medium, GlassSheetDetent.large},
              quality: context.glassRuntime.controlQuality,
              surfaceStyle: context.glassRuntime.solidFallback
                  ? GlassSurfaceStyle.solid
                  : GlassSurfaceStyle.glass,
              builder: (_) => const Material(
                type: MaterialType.transparency,
                child: HistorySheet(),
              ),
            ),
            tooltip: 'History',
          ),
        ),
        GlassMorphTrigger(
          builder: (context, anchor) => AppIconButton(
            icon: Icons.settings,
            onPressed: () => GlassModalSheet.show<void>(
              context: context,
              morphFrom: anchor,
              detents: const {GlassSheetDetent.medium, GlassSheetDetent.large},
              quality: context.glassRuntime.controlQuality,
              surfaceStyle: context.glassRuntime.solidFallback
                  ? GlassSurfaceStyle.solid
                  : GlassSurfaceStyle.glass,
              builder: (_) => const Material(
                type: MaterialType.transparency,
                child: InheritedGlassSurfaceStyle(
                  surfaceStyle: GlassSurfaceStyle.solid,
                  child: SettingsPanel(inSheet: true),
                ),
              ),
            ),
            tooltip: 'Settings',
          ),
        ),
      ],
      body: Column(
        children: [
          const DisplaySection(),
          KeypadSection(isScientific: _isScientific),
        ],
      ),
    );
  }
}

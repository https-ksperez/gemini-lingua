import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../domain/models/learning_tip.dart';
import '../widgets/gdg_quito_logo.dart';

class LearningLoadingScreen extends StatefulWidget {
  final String? nativeLanguage;
  final String title;
  final VoidCallback? onCancel;
  const LearningLoadingScreen(
      {super.key, this.nativeLanguage, required this.title, this.onCancel});
  @override
  State<LearningLoadingScreen> createState() => _LearningLoadingScreenState();
}

class _LearningLoadingScreenState extends State<LearningLoadingScreen> {
  late final Timer _timer;
  static int _nextTip = Random().nextInt(LearningTip.all.length);
  int _tip = 0;
  @override
  void initState() {
    super.initState();
    _tip = _nextTip++ % LearningTip.all.length;
    _timer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (mounted) setState(() => _tip = (_tip + 1) % LearningTip.all.length);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tip = LearningTip.all[_tip];
    return Scaffold(
        body: SafeArea(
            child: Center(
                child: SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const GdgQuitoLogo(compact: true),
          const SizedBox(height: 40),
          Text(widget.title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 32),
          const SizedBox(
              width: 120, child: LinearProgressIndicator(minHeight: 4)),
          const SizedBox(height: 40),
          AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: Column(
                key: ValueKey((_tip, widget.nativeLanguage)),
                children: [
                  Text(tip.english,
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(
                              height: 1.45, fontWeight: FontWeight.w700)),
                  if (widget.nativeLanguage != null) ...[
                    const SizedBox(height: 16),
                    Text(tip.translation(widget.nativeLanguage!),
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(height: 1.6)),
                  ],
                ],
              )),
          if (widget.onCancel != null) ...[
            const SizedBox(height: 32),
            TextButton(
                onPressed: widget.onCancel, child: const Text('Cancelar')),
          ],
        ]),
      ),
    ))));
  }
}

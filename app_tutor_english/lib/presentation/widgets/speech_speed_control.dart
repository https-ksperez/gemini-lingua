import 'package:flutter/material.dart';

class SpeechSpeedControl extends StatelessWidget {
  final double value;
  final ValueChanged<double> onChanged;
  const SpeechSpeedControl(
      {super.key, required this.value, required this.onChanged});
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Velocidad del tutor',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final option in {
              0.75: 'Muy pausada',
              0.85: 'Pausada',
              1.0: 'Normal',
              1.15: 'Ágil'
            }.entries)
              ChoiceChip(
                label: Text(option.value),
                selected: (value - option.key).abs() < 0.01,
                onSelected: (_) => onChanged(option.key),
              ),
          ]),
        ],
      );
}

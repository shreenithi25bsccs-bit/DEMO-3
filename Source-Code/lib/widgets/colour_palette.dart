import 'package:flutter/material.dart';

import '../theme/draw_colors.dart';

/// A horizontal row of preset colour swatches plus a custom colour button.
class ColourPalette extends StatelessWidget {
  /// The currently selected colour, or null when nothing is selected yet.
  final Color? selected;
  final ValueChanged<Color> onSelected;
  final VoidCallback onCustom;

  const ColourPalette({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.onCustom,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isPreset = selected != null && kPalette.contains(selected);
    final isCustom = selected != null && !isPreset;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          for (var i = 0; i < kPalette.length; i++)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Tooltip(
                message: 'Colour ${i + 1}',
                child: InkResponse(
                  key: Key('swatch-$i'),
                  onTap: () => onSelected(kPalette[i]),
                  radius: 24,
                  child: Container(
                    width: 36,
                    height: 36,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isPreset && selected == kPalette[i]
                            ? scheme.primary
                            : Colors.transparent,
                        width: 2.5,
                      ),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: kPalette[i],
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.black.withValues(alpha: 0.08),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(left: 2),
            child: Tooltip(
              message: 'Pick any colour',
              child: InkResponse(
                key: const Key('custom-colour-button'),
                onTap: onCustom,
                radius: 24,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const SweepGradient(
                      colors: [
                        Colors.red,
                        Colors.yellow,
                        Colors.green,
                        Colors.cyan,
                        Colors.blue,
                        Colors.purple,
                        Colors.red,
                      ],
                    ),
                    border: Border.all(
                      color: isCustom ? scheme.primary : Colors.white,
                      width: isCustom ? 3 : 2,
                    ),
                  ),
                  child: Center(
                    child: Container(
                      width: isCustom ? 14 : 16,
                      height: isCustom ? 14 : 16,
                      decoration: BoxDecoration(
                        color: isCustom ? selected : scheme.surface,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.black.withValues(alpha: 0.10),
                        ),
                      ),
                      child: !isCustom
                          ? Icon(
                              Icons.add_rounded,
                              size: 12,
                              color: scheme.onSurfaceVariant,
                            )
                          : null,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

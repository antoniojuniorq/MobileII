import 'package:flutter/material.dart';

import '../theme/ace_theme.dart';
import '../tokens/ace_spacing.dart';

/// Uma opção do [AceOptionChips].
@immutable
class AceChipOption<T> {
  const AceChipOption({required this.value, required this.label, required this.icon});

  final T value;
  final String label;
  final IconData icon;
}

/// Escolha única entre poucas opções curtas, em fichas com ícone que quebram
/// linha. Alvo de toque de 48 dp, seleção com cor + borda + ícone de marcado.
class AceOptionChips<T> extends StatelessWidget {
  const AceOptionChips({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final List<AceChipOption<T>> options;
  final T? value;
  final ValueChanged<T> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Wrap(
      spacing: AceSpacing.x2,
      runSpacing: AceSpacing.x2,
      children: [
        for (final o in options)
          Semantics(
            inMutuallyExclusiveGroup: true,
            checked: o.value == value,
            button: true,
            label: o.label,
            excludeSemantics: true,
            child: _Chip(
              option: o,
              selected: o.value == value,
              onTap: enabled ? () => onChanged(o.value) : null,
              colors: c,
            ),
          ),
      ],
    );
  }
}

class _Chip<T> extends StatelessWidget {
  const _Chip({required this.option, required this.selected, required this.onTap, required this.colors});
  final AceChipOption<T> option;
  final bool selected;
  final VoidCallback? onTap;
  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? colors.onPrimaryContainer : colors.onSurface;
    return AnimatedContainer(
      duration: AceMotion.fast,
      curve: AceMotion.curve,
      constraints: const BoxConstraints(minHeight: 48),
      decoration: BoxDecoration(
        color: selected ? colors.primaryContainer : colors.surface,
        borderRadius: BorderRadius.circular(AceRadius.md),
        border: Border.all(color: selected ? colors.primary : context.ace.line, width: selected ? 2 : 1),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(AceRadius.md),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AceSpacing.x3, vertical: AceSpacing.x2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(selected ? Icons.check : option.icon, size: 18, color: selected ? colors.primary : fg),
                const SizedBox(width: AceSpacing.x2),
                Text(option.label, style: context.text.labelLarge?.copyWith(color: fg)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

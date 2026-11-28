import 'package:flutter/material.dart';

import '../theme/ace_theme.dart';
import '../tokens/ace_spacing.dart';

/// Uma opção do [AceSelectField].
@immutable
class AceSelectOption<T> {
  const AceSelectOption({required this.value, required this.label, this.detail, this.icon});

  final T value;
  final String label;

  /// Linha menor ao lado do rótulo na lista (ex.: "12 visitas").
  final String? detail;
  final IconData? icon;
}

/// Campo de escolha com rótulo sempre visível acima, no mesmo desenho do
/// [AceTextField]. Abre uma lista com todas as opções.
class AceSelectField<T> extends StatelessWidget {
  const AceSelectField({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.icon,
  });

  final String label;
  final List<AceSelectOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final muted = context.text.bodySmall?.copyWith(color: context.ace.textMuted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.text.titleSmall),
        const SizedBox(height: AceSpacing.x2),
        DropdownButtonFormField<T>(
          // a chave refaz o campo quando o valor muda por fora (ex.: toque na lista)
          key: ValueKey<T>(value),
          initialValue: value,
          isExpanded: true,
          icon: const Icon(Icons.expand_more),
          borderRadius: BorderRadius.circular(AceRadius.md),
          dropdownColor: context.colors.surface,
          decoration: InputDecoration(prefixIcon: icon == null ? null : Icon(icon)),
          style: context.text.bodyLarge,
          selectedItemBuilder: (context) => [
            for (final o in options) Align(alignment: Alignment.centerLeft, child: Text(o.label)),
          ],
          items: [
            for (final o in options)
              DropdownMenuItem<T>(
                value: o.value,
                child: Row(
                  children: [
                    if (o.icon != null) ...[
                      Icon(o.icon, size: 20, color: context.colors.primary),
                      const SizedBox(width: AceSpacing.x3),
                    ],
                    Expanded(child: Text(o.label, overflow: TextOverflow.ellipsis)),
                    if (o.detail != null) Text(o.detail!, style: muted),
                  ],
                ),
              ),
          ],
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ],
    );
  }
}

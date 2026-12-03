import 'package:flutter/material.dart';

import '../theme/ace_theme.dart';
import '../tokens/ace_spacing.dart';

/// Uma opção do [AceSegmented].
@immutable
class AceSegment<T> {
  const AceSegment({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// Alternância entre 2 ou 3 opções num trilho só (ex.: Agente / Supervisor).
/// Mesma altura e borda dos campos de texto; a opção escolhida vira um
/// "botão" cheio na cor da marca.
class AceSegmented<T> extends StatelessWidget {
  const AceSegmented({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final List<AceSegment<T>> segments;
  final T value;
  final ValueChanged<T> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      height: AceSpacing.touch,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.ace.surfaceMuted,
        borderRadius: BorderRadius.circular(AceRadius.md),
        border: Border.all(color: context.ace.line),
      ),
      child: Row(
        children: [
          for (final s in segments)
            Expanded(
              child: Semantics(
                inMutuallyExclusiveGroup: true,
                checked: s.value == value,
                button: true,
                label: s.label,
                excludeSemantics: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: enabled ? () => onChanged(s.value) : null,
                  child: AnimatedContainer(
                    duration: AceMotion.normal,
                    curve: AceMotion.curve,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: s.value == value ? c.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(AceRadius.md - 3),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (s.icon != null) ...[
                          Icon(s.icon, size: 18, color: s.value == value ? c.onPrimary : context.ace.textMuted),
                          const SizedBox(width: AceSpacing.x2),
                        ],
                        Flexible(
                          child: Text(
                            s.label,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.labelLarge?.copyWith(
                              color: s.value == value ? c.onPrimary : context.ace.textMuted,
                            ),
                          ),
                        ),
                      ],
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

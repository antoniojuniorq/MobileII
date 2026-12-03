import 'package:flutter/material.dart';

import '../theme/ace_theme.dart';
import '../tokens/ace_spacing.dart';

/// Cabeçalho das telas principais: bloco azul-indigo de ponta a ponta, com os
/// cantos de baixo arredondados, título grande à esquerda e espaço para um
/// conteúdo (números do dia, filtro). É onde o indigo ocupa os 60% da tela.
class AcePageHeader extends StatelessWidget {
  const AcePageHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.subtitle,
    this.trailing,
    this.child,
  });

  /// Linha pequena acima do título (ex.: "Quadra 1106 Sul").
  final String? eyebrow;
  final String title;
  final String? subtitle;

  /// À direita do título (ex.: um botão de ícone).
  final Widget? trailing;

  /// Conteúdo dentro do bloco, abaixo do título.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final top = MediaQuery.paddingOf(context).top;
    final onBrand = c.onPrimary;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bg = dark ? c.primaryContainer : c.primary;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(AceSpacing.page + 4, top + AceSpacing.x5, AceSpacing.page + 4, AceSpacing.x5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (eyebrow != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AceSpacing.x1),
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(color: c.secondary, shape: BoxShape.circle),
                            ),
                            const SizedBox(width: AceSpacing.x2),
                            Flexible(
                              child: Text(
                                eyebrow!,
                                overflow: TextOverflow.ellipsis,
                                style: context.text.labelMedium?.copyWith(
                                  color: onBrand.withValues(alpha: 0.85),
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    Text(title, style: context.text.headlineMedium?.copyWith(color: onBrand)),
                    if (subtitle != null) ...[
                      const SizedBox(height: AceSpacing.x1),
                      Text(
                        subtitle!,
                        style: context.text.bodyMedium?.copyWith(color: onBrand.withValues(alpha: 0.82)),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null)
                IconTheme(data: IconThemeData(color: onBrand), child: trailing!),
            ],
          ),
          if (child != null) ...[
            const SizedBox(height: AceSpacing.x4),
            child!,
          ],
        ],
      ),
    );
  }
}

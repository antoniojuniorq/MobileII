import 'package:flutter/material.dart';

import '../theme/ace_theme.dart';
import '../tokens/ace_spacing.dart';

/// Um item da [AceBottomNav].
@immutable
class AceNavItem {
  const AceNavItem({required this.icon, required this.label, this.activeIcon});

  final IconData icon;
  final IconData? activeIcon;
  final String label;
}

/// Barra de navegação inferior (modelo "Bottom Navbar" do Figma, nó 1-129):
/// barra clara com cantos de cima arredondados, itens com ícone e rótulo,
/// item ativo na cor da marca com um ponto âmbar, e um botão central redondo
/// e elevado para a ação principal.
///
/// Os índices seguem a ordem visual: os itens de [left], o botão central e os
/// itens de [right]. Ex.: 2 + centro + 2 → 0, 1, (2 = centro), 3, 4.
class AceBottomNav extends StatelessWidget {
  const AceBottomNav({
    super.key,
    required this.left,
    required this.center,
    required this.right,
    required this.currentIndex,
    required this.onTap,
  });

  final List<AceNavItem> left;
  final AceNavItem center;
  final List<AceNavItem> right;
  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _barHeight = 68.0;
  static const _fab = 58.0;
  static const _lift = 22.0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final centerIndex = left.length;
    Widget slot(AceNavItem item, int index) => Expanded(
          child: _NavButton(item: item, selected: currentIndex == index, onTap: () => onTap(index)),
        );

    return SizedBox(
      height: _barHeight + bottom + _lift,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: _barHeight + bottom,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
                boxShadow: [
                  BoxShadow(
                    color: c.shadow.withValues(alpha: 0.08),
                    blurRadius: 18,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.only(bottom: bottom),
                child: Row(
                  children: [
                    for (var i = 0; i < left.length; i++) slot(left[i], i),
                    const SizedBox(width: _fab + AceSpacing.x4),
                    for (var i = 0; i < right.length; i++) slot(right[i], centerIndex + 1 + i),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: bottom + _barHeight - _fab / 2 - 4,
            child: _CenterButton(
              item: center,
              selected: currentIndex == centerIndex,
              onTap: () => onTap(centerIndex),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.item, required this.selected, required this.onTap});
  final AceNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = selected ? c.primary : context.ace.textMuted;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 36,
        child: SizedBox(
          height: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedSwitcher(
                duration: AceMotion.fast,
                child: Icon(
                  selected ? (item.activeIcon ?? item.icon) : item.icon,
                  key: ValueKey(selected),
                  color: fg,
                  size: 24,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.labelSmall?.copyWith(color: fg),
              ),
              const SizedBox(height: 3),
              // ponto âmbar sob o item ativo (o destaque de 10%)
              AnimatedContainer(
                duration: AceMotion.normal,
                curve: AceMotion.curve,
                width: selected ? 5 : 0,
                height: 5,
                decoration: BoxDecoration(color: c.secondary, shape: BoxShape.circle),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CenterButton extends StatelessWidget {
  const _CenterButton({required this.item, required this.selected, required this.onTap});
  final AceNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      child: Tooltip(
        message: item.label,
        child: Material(
          color: c.primary,
          shape: CircleBorder(
            side: BorderSide(color: selected ? c.secondary : c.surface, width: 4),
          ),
          elevation: 6,
          shadowColor: c.primary.withValues(alpha: 0.5),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: AceBottomNav._fab,
              height: AceBottomNav._fab,
              child: Icon(selected ? (item.activeIcon ?? item.icon) : item.icon, color: c.onPrimary, size: 26),
            ),
          ),
        ),
      ),
    );
  }
}

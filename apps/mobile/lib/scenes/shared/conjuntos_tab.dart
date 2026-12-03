import 'package:ace_core/ace_core.dart';
import 'package:ace_design_system/ace_design_system.dart';
import 'package:flutter/material.dart';

import 'lot_presenters.dart';

/// Aba "Quadra": os conjuntos (QI, QC, faixa comercial) com o andamento de
/// cada um. Tocar num conjunto abre o mapa 3D já nele.
class ConjuntosTab extends StatefulWidget {
  const ConjuntosTab(
      {super.key, required this.quadra, required this.onOpenConjunto});

  final Quadra quadra;
  final ValueChanged<Conjunto> onOpenConjunto;

  @override
  State<ConjuntosTab> createState() => _ConjuntosTabState();
}

class _ConjuntosTabState extends State<ConjuntosTab> {
  bool _soPendentes = false;

  @override
  Widget build(BuildContext context) {
    final q = widget.quadra;
    final todos = conjuntosOrdenados(q);
    final lista = _soPendentes
        ? todos.where((c) => c.count(LoteStatus.pendente) > 0).toList()
        : todos;
    final concluidos =
        todos.where((c) => c.count(LoteStatus.pendente) == 0).length;
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: AcePageHeader(
            eyebrow: q.nome,
            title: 'Conjuntos',
            subtitle: '${todos.length} conjuntos · $concluidos concluídos',
            child: AceSegmented<bool>(
              value: _soPendentes,
              onChanged: (v) => setState(() => _soPendentes = v),
              segments: const [
                AceSegment(value: false, label: 'Todos'),
                AceSegment(value: true, label: 'Com lotes a visitar'),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
              AceSpacing.page, AceSpacing.x4, AceSpacing.page, AceSpacing.x6),
          sliver: SliverList.separated(
            itemCount: lista.length,
            separatorBuilder: (_, __) => const SizedBox(height: AceSpacing.x2),
            itemBuilder: (context, i) => _ConjuntoTile(
              conjunto: lista[i],
              onTap: () => widget.onOpenConjunto(lista[i]),
            ),
          ),
        ),
      ],
    );
  }
}

class _ConjuntoTile extends StatelessWidget {
  const _ConjuntoTile({required this.conjunto, required this.onTap});
  final Conjunto conjunto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = conjunto;
    final total = c.lotes.length;
    final pend = c.count(LoteStatus.pendente);
    final feitos = total - pend;
    final done = pend == 0;
    return AceCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AceSpacing.x3),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: done
                  ? AceLotStatus.visitado.color
                  : context.colors.primaryContainer,
              borderRadius: BorderRadius.circular(AceRadius.md),
            ),
            child: done
                ? const Icon(Icons.check, color: Colors.white)
                : Text(
                    c.nome.split(' ').last,
                    style: context.text.titleMedium
                        ?.copyWith(color: context.colors.onPrimaryContainer),
                  ),
          ),
          const SizedBox(width: AceSpacing.x3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(c.titulo, style: context.text.titleSmall),
                const SizedBox(height: 2),
                Text(
                  done
                      ? 'Todos os $total lotes trabalhados'
                      : '$pend a visitar · $feitos de $total feitos',
                  style: context.text.bodySmall
                      ?.copyWith(color: context.ace.textMuted),
                ),
                const SizedBox(height: AceSpacing.x2),
                AceProgressBar(
                    value: total == 0 ? 0 : feitos / total,
                    semanticLabel: 'Andamento de ${c.nome}'),
              ],
            ),
          ),
          const SizedBox(width: AceSpacing.x2),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}

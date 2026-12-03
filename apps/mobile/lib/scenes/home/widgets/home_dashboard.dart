import 'package:ace_core/ace_core.dart';
import 'package:ace_design_system/ace_design_system.dart';
import 'package:flutter/material.dart';

import '../../shared/lot_presenters.dart';
import '../../shared/quadra_widgets.dart';
import '../home_view_model.dart';

/// Aba "Início": saudação, progresso da quadra, achados e últimas visitas.
class HomeDashboard extends StatelessWidget {
  const HomeDashboard({
    super.key,
    required this.vm,
    required this.onOpenLote,
    required this.onOpenMap,
    required this.onSeeAll,
    required this.onChangeQuadra,
  });

  final HomeViewModel vm;
  final ValueChanged<Lote> onOpenLote;
  final VoidCallback onOpenMap;
  final VoidCallback onSeeAll;
  final VoidCallback onChangeQuadra;

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Bom dia';
    if (hour < 18) return 'Boa tarde';
    return 'Boa noite';
  }

  @override
  Widget build(BuildContext context) {
    final agent = vm.agent!;
    final q = vm.quadra!;
    // progresso é da quadra (equipe); achados e últimas visitas são do agente
    final meus = lotesDoAgente(q, agent.id);
    final recentes = meus.take(4).toList();

    final r = q.resumo;
    final feitos = r.visitados + r.semAcesso;
    final onBrand = context.colors.onPrimary;

    return RefreshIndicator(
      onRefresh: () => vm.load(silent: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [
          AcePageHeader(
            eyebrow: q.nome,
            title: '${_greeting()}, ${agent.primeiroNome}',
            subtitle: '${r.pendentes} lotes esperam visita hoje.',
            trailing: IconButton(
              tooltip: 'Trocar quadra',
              onPressed: onChangeQuadra,
              icon: const Icon(Icons.swap_horiz),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('$feitos',
                        style: context.text.displaySmall
                            ?.copyWith(color: onBrand)),
                    const SizedBox(width: AceSpacing.x2),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(
                          'de ${r.totalLotes} lotes trabalhados pela equipe',
                          style: context.text.bodyMedium?.copyWith(
                              color: onBrand.withValues(alpha: 0.85)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AceSpacing.x3),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AceRadius.pill),
                  child: LinearProgressIndicator(
                    value: r.progresso,
                    minHeight: 8,
                    backgroundColor: onBrand.withValues(alpha: 0.18),
                    valueColor:
                        AlwaysStoppedAnimation(context.colors.secondary),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AceSpacing.page, AceSpacing.x5, AceSpacing.page, AceSpacing.x6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (vm.refreshError != null) ...[
                  AceInlineMessage(message: vm.refreshError!),
                  const SizedBox(height: AceSpacing.x4),
                ],
                AceLotLegend(counts: lotCountsOf(q.lotes)),
                const SizedBox(height: AceSpacing.x4),
                AceButton(
                    label: 'Abrir mapa 3D da quadra',
                    icon: Icons.view_in_ar_outlined,
                    onPressed: onOpenMap),
                const SizedBox(height: AceSpacing.x5),
                Text('Você encontrou hoje', style: context.text.titleMedium),
                const SizedBox(height: AceSpacing.x3),
                AchadosRow(achados: achadosDe(meus)),
                AceSectionHeader(
                    title: 'Suas últimas visitas',
                    actionLabel: 'Ver todas',
                    onAction: onSeeAll),
                if (recentes.isEmpty)
                  const AceCard(
                    child: AceEmptyState(
                      icon: Icons.map_outlined,
                      title: 'Nenhuma visita ainda',
                      message:
                          'Toque num lote do mapa para registrar a primeira.',
                    ),
                  )
                else
                  for (final l in recentes)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AceSpacing.x2),
                      child: LoteTile(
                          quadra: q, lote: l, onTap: () => onOpenLote(l)),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

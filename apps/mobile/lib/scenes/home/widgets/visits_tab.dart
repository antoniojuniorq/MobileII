import 'package:ace_core/ace_core.dart';
import 'package:ace_design_system/ace_design_system.dart';
import 'package:flutter/material.dart';

import '../../shared/lot_presenters.dart';
import '../../shared/quadra_widgets.dart';

/// Lista dos lotes trabalhados, com filtro por situação.
class VisitsTab extends StatefulWidget {
  const VisitsTab({
    super.key,
    required this.quadra,
    required this.agenteId,
    required this.onOpenLote,
  });

  final Quadra quadra;

  /// Só as visitas deste agente.
  final int agenteId;
  final ValueChanged<Lote> onOpenLote;

  @override
  State<VisitsTab> createState() => _VisitsTabState();
}

class _VisitsTabState extends State<VisitsTab> {
  LoteStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final q = widget.quadra;
    final all = lotesDoAgente(q, widget.agenteId);
    final shown =
        _filter == null ? all : all.where((l) => l.status == _filter).toList();
    int n(LoteStatus st) => all.where((l) => l.status == st).length;
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        AcePageHeader(
          eyebrow: q.nome,
          title: 'Suas visitas',
          subtitle: all.isEmpty
              ? 'Nenhuma visita registrada hoje.'
              : '${all.length} lotes trabalhados hoje',
          child: AceSegmented<LoteStatus?>(
            value: _filter,
            onChanged: (v) => setState(() => _filter = v),
            segments: [
              AceSegment(value: null, label: 'Todas (${all.length})'),
              AceSegment(
                  value: LoteStatus.visitado,
                  label: 'Visitados (${n(LoteStatus.visitado)})'),
              AceSegment(
                  value: LoteStatus.semAcesso,
                  label: 'Recusa (${n(LoteStatus.semAcesso)})'),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
              AceSpacing.page, AceSpacing.x4, AceSpacing.page, AceSpacing.x6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (shown.isEmpty)
                const AceEmptyState(
                  icon: Icons.fact_check_outlined,
                  title: 'Nada por aqui',
                  message:
                      'As visitas registradas no mapa aparecem nesta lista.',
                )
              else
                for (final l in shown)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AceSpacing.x2),
                    child: LoteTile(
                        quadra: q, lote: l, onTap: () => widget.onOpenLote(l)),
                  ),
            ],
          ),
        ),
      ],
    );
  }
}

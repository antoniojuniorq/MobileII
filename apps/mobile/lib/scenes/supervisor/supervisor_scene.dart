import 'package:ace_core/ace_core.dart';
import 'package:ace_design_system/ace_design_system.dart';
import 'package:flutter/material.dart';

import '../../navigation.dart';
import '../home/widgets/profile_tab.dart';
import '../shared/lot_presenters.dart';
import '../shared/lot_visit_sheet.dart';
import '../shared/quadra_map_view.dart';
import '../shared/quadra_widgets.dart';
import 'supervisor_view_model.dart';

/// Painel do supervisor: panorama da equipe em campo e o dia de cada agente
/// (só leitura), mais o mapa 3D da quadra.
class SupervisorScene extends StatefulWidget {
  const SupervisorScene({super.key, required this.core});

  final AceCore core;

  @override
  State<SupervisorScene> createState() => _SupervisorSceneState();
}

class _SupervisorSceneState extends State<SupervisorScene> {
  late final _vm = SupervisorViewModel(
      widget.core.agent, widget.core.quadras, widget.core.auth);
  int _tab = 0;
  bool _leaving = false;
  String? _selectedLote;

  @override
  void initState() {
    super.initState();
    _vm.addListener(_onChanged);
    _vm.load();
  }

  void _onChanged() {
    if (_vm.status == SupervisorStatus.unauthorized) _leave();
  }

  Future<void> _leave() async {
    if (_leaving) return;
    _leaving = true;
    await _vm.logout();
    if (mounted) goToLogin(context, widget.core);
  }

  @override
  void dispose() {
    _vm.removeListener(_onChanged);
    _vm.dispose();
    super.dispose();
  }

  Future<void> _openLote(Lote lote) async {
    setState(() => _selectedLote = lote.id);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: context.colors.surface,
      builder: (_) => LotVisitSheet(quadra: _vm.quadra!, lote: lote),
    );
    if (mounted) setState(() => _selectedLote = null);
  }

  Widget _body() {
    switch (_vm.status) {
      case SupervisorStatus.loading:
      case SupervisorStatus.unauthorized:
        return const Center(child: CircularProgressIndicator());
      case SupervisorStatus.failure:
        return Center(
          child: AceEmptyState(
            icon: Icons.cloud_off_outlined,
            title: 'Não foi possível carregar',
            message: _vm.errorMessage ?? 'Tente novamente.',
            actionLabel: 'Tentar de novo',
            onAction: _vm.load,
          ),
        );
      case SupervisorStatus.ready:
        break;
    }
    final q = _vm.quadra;
    if (_tab == 2) return ProfileTab(agent: _vm.me!, onLogout: _leave);
    if (q == null) {
      return const Center(
        child: AceEmptyState(
          icon: Icons.grid_view_rounded,
          title: 'Nenhuma quadra',
          message: 'As quadras da sua região aparecem aqui.',
        ),
      );
    }
    if (_tab == 1) {
      return QuadraMapView(
        quadra: q,
        selectedLoteId: _selectedLote,
        onLoteTap: _openLote,
        hint: 'Toque num conjunto para aproximar e num lote para ver a visita.',
      );
    }
    return _overview(q);
  }

  Widget _overview(Quadra q) {
    final sel = _vm.selecionado;
    return RefreshIndicator(
      onRefresh: () => _vm.load(silent: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
            AceSpacing.page, AceSpacing.x5, AceSpacing.page, AceSpacing.x6),
        children: [
          Text(
              sel == null
                  ? 'Panorama de hoje'
                  : 'Dia de ${sel.agente.primeiroNome}',
              style: context.text.headlineSmall),
          const SizedBox(height: AceSpacing.x1),
          Text(
            sel == null
                ? '${_vm.emCampo} de ${_vm.equipe.length} agentes em campo · ${q.nome}'
                : 'Matrícula ${sel.agente.matricula} · ${q.nome}',
            style:
                context.text.bodyMedium?.copyWith(color: context.ace.textMuted),
          ),
          const SizedBox(height: AceSpacing.x4),
          AceSelectField<int>(
            label: 'Agente de campo',
            icon: Icons.badge_outlined,
            value: _vm.agenteId ?? 0,
            onChanged: (id) => _vm.escolherAgente(id == 0 ? null : id),
            options: [
              const AceSelectOption(
                  value: 0,
                  label: 'Todos os agentes',
                  icon: Icons.groups_outlined),
              for (final r in _vm.resumoEquipe)
                AceSelectOption(
                  value: r.agente.id,
                  label: r.agente.nome,
                  detail: r.total == 1 ? '1 visita' : '${r.total} visitas',
                  icon: Icons.person_outline,
                ),
            ],
          ),
          const SizedBox(height: AceSpacing.x5),
          if (sel == null) ..._panorama(q) else ..._agente(q, sel),
        ],
      ),
    );
  }

  /// Visão da equipe inteira.
  List<Widget> _panorama(Quadra q) {
    final equipe = _vm.resumoEquipe;
    final recentes = lotesTrabalhados(q).take(8).toList();
    final visitas = equipe.fold(0, (s, r) => s + r.total);
    final recusas = equipe.fold(0, (s, r) => s + r.semAcesso);
    return [
      IntrinsicHeight(
          child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: AceStatCard(
                value: '${_vm.emCampo}',
                label: 'Em campo',
                icon: Icons.directions_walk),
          ),
          const SizedBox(width: AceSpacing.x2),
          Expanded(
            child: AceStatCard(
                value: '$visitas',
                label: 'Visitas hoje',
                icon: Icons.fact_check_outlined),
          ),
          const SizedBox(width: AceSpacing.x2),
          Expanded(
            child: AceStatCard(
                value: '$recusas',
                label: 'Recusa / ausente',
                icon: Icons.do_not_disturb_on_outlined),
          ),
        ],
      )),
      const SizedBox(height: AceSpacing.x3),
      QuadraProgressCard(quadra: q),
      AceSectionHeader(title: 'Equipe em campo'),
      for (final r in equipe)
        Padding(
          padding: const EdgeInsets.only(bottom: AceSpacing.x2),
          child: _AgenteTile(
              resumo: r, onTap: () => _vm.escolherAgente(r.agente.id)),
        ),
      const SizedBox(height: AceSpacing.x3),
      Text('Encontrado na quadra', style: context.text.titleMedium),
      const SizedBox(height: AceSpacing.x3),
      AchadosRow(achados: q.achados),
      AceSectionHeader(
        title: 'Últimas visitas',
        actionLabel: 'Ver no mapa',
        onAction: () => setState(() => _tab = 1),
      ),
      if (recentes.isEmpty)
        const AceCard(
          child: AceEmptyState(
            icon: Icons.fact_check_outlined,
            title: 'Nenhuma visita ainda',
            message:
                'As visitas dos agentes aparecem aqui assim que forem salvas.',
          ),
        )
      else
        for (final l in recentes)
          Padding(
            padding: const EdgeInsets.only(bottom: AceSpacing.x2),
            child: LoteTile(
                quadra: q,
                lote: l,
                mostrarAgente: true,
                onTap: () => _openLote(l)),
          ),
    ];
  }

  /// Visão de um agente escolhido.
  List<Widget> _agente(Quadra q, ResumoAgente r) {
    return [
      AceCard(
        child: Row(
          children: [
            _Iniciais(nome: r.agente.nome, ativo: r.emCampo),
            const SizedBox(width: AceSpacing.x3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.agente.nome, style: context.text.titleMedium),
                  Text(
                    r.emCampo
                        ? 'Em campo desde ${r.primeira} · última visita ${r.ultima}'
                        : 'Nenhuma visita registrada hoje',
                    style: context.text.bodySmall
                        ?.copyWith(color: context.ace.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: AceSpacing.x3),
      IntrinsicHeight(
          child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: AceStatCard(
                value: '${r.total}',
                label: 'Visitas',
                icon: Icons.fact_check_outlined),
          ),
          const SizedBox(width: AceSpacing.x2),
          Expanded(
            child: AceStatCard(
                value: '${r.visitados}',
                label: 'Visitados',
                icon: Icons.check_circle_outline),
          ),
          const SizedBox(width: AceSpacing.x2),
          Expanded(
            child: AceStatCard(
                value: '${r.semAcesso}',
                label: 'Recusa / ausente',
                icon: Icons.do_not_disturb_on_outlined),
          ),
        ],
      )),
      const SizedBox(height: AceSpacing.x5),
      Text('Encontrado por ${r.agente.primeiroNome}',
          style: context.text.titleMedium),
      const SizedBox(height: AceSpacing.x3),
      AchadosRow(achados: r.achados),
      AceSectionHeader(
          title: 'Visitas de ${r.agente.primeiroNome} (${r.total})'),
      if (r.visitas.isEmpty)
        const AceCard(
          child: AceEmptyState(
            icon: Icons.fact_check_outlined,
            title: 'Nenhuma visita ainda',
            message: 'Quando este agente salvar uma visita, ela aparece aqui.',
          ),
        )
      else
        for (final l in r.visitas)
          Padding(
            padding: const EdgeInsets.only(bottom: AceSpacing.x2),
            child: LoteTile(quadra: q, lote: l, onTap: () => _openLote(l)),
          ),
      const SizedBox(height: AceSpacing.x3),
      AceButton(
        label: 'Voltar ao panorama da equipe',
        icon: Icons.groups_outlined,
        variant: AceButtonVariant.secondary,
        onPressed: () => _vm.escolherAgente(null),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: ListenableBuilder(
          listenable: _vm,
          builder: (context, _) => Text(
            _vm.quadra == null
                ? 'Supervisão'
                : 'Supervisão · ${_vm.quadra!.nome}',
          ),
        ),
      ),
      body:
          ListenableBuilder(listenable: _vm, builder: (context, _) => _body()),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) {
          setState(() => _tab = i);
          if (i != 2) _vm.load(silent: true);
        },
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.insights_outlined),
              selectedIcon: Icon(Icons.insights),
              label: 'Painel'),
          NavigationDestination(
            icon: Icon(Icons.view_in_ar_outlined),
            selectedIcon: Icon(Icons.view_in_ar),
            label: 'Mapa',
          ),
          NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Perfil'),
        ],
      ),
    );
  }
}

/// Linha de um agente no panorama: iniciais, nome, contagem e última visita.
class _AgenteTile extends StatelessWidget {
  const _AgenteTile({required this.resumo, required this.onTap});
  final ResumoAgente resumo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = resumo;
    final muted =
        context.text.bodySmall?.copyWith(color: context.ace.textMuted);
    return AceCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AceSpacing.x3),
      child: Row(
        children: [
          _Iniciais(nome: r.agente.nome, ativo: r.emCampo),
          const SizedBox(width: AceSpacing.x3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r.agente.nome, style: context.text.titleSmall),
                const SizedBox(height: 2),
                Text(
                  r.emCampo
                      ? '${r.visitados} visitados · ${r.semAcesso} recusa/ausente · última ${r.ultima}'
                      : 'Sem visitas hoje',
                  style: muted,
                ),
              ],
            ),
          ),
          Text('${r.total}', style: context.text.titleLarge),
          const SizedBox(width: AceSpacing.x1),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}

/// Círculo com as iniciais; ponto verde quando o agente está em campo.
class _Iniciais extends StatelessWidget {
  const _Iniciais({required this.nome, required this.ativo});
  final String nome;
  final bool ativo;

  @override
  Widget build(BuildContext context) {
    final partes = nome.split(' ').where((p) => p.isNotEmpty).toList();
    final ini = (partes.first[0] + (partes.length > 1 ? partes.last[0] : ''))
        .toUpperCase();
    return Stack(
      clipBehavior: Clip.none,
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: context.colors.primaryContainer,
          child: Text(ini,
              style: context.text.titleSmall
                  ?.copyWith(color: context.colors.onPrimaryContainer)),
        ),
        if (ativo)
          Positioned(
            right: -1,
            bottom: -1,
            child: Container(
              width: 13,
              height: 13,
              decoration: BoxDecoration(
                color: AceLotStatus.visitado.color,
                shape: BoxShape.circle,
                border: Border.all(color: context.colors.surface, width: 2),
              ),
            ),
          ),
      ],
    );
  }
}

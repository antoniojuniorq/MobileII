import 'package:ace_core/ace_core.dart';
import 'package:ace_design_system/ace_design_system.dart';
import 'package:flutter/material.dart';

import '../../navigation.dart';
import '../shared/conjuntos_tab.dart';
import '../shared/lot_visit_sheet.dart';
import '../shared/quadra_map_view.dart';
import 'home_view_model.dart';
import 'widgets/home_dashboard.dart';
import 'widgets/profile_tab.dart';
import 'widgets/visits_tab.dart';

/// Home do agente de campo, sempre numa quadra escolhida.
class HomeScene extends StatefulWidget {
  const HomeScene({super.key, required this.core, required this.quadraId});

  final AceCore core;
  final String quadraId;

  @override
  State<HomeScene> createState() => _HomeSceneState();
}

class _HomeSceneState extends State<HomeScene> {
  late final HomeViewModel _vm = HomeViewModel(
    quadraId: widget.quadraId,
    agentRepository: widget.core.agent,
    quadrasRepository: widget.core.quadras,
    authRepository: widget.core.auth,
  );
  int _tab = 0;
  String? _mapFocus;
  bool _leaving = false;
  String? _selectedLote;

  @override
  void initState() {
    super.initState();
    _vm.addListener(_onChanged);
    _vm.load();
  }

  /// Sessão expirada: limpa o storage e volta para o Login.
  void _onChanged() {
    if (_vm.status == HomeStatus.unauthorized) _leave();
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
    final q = _vm.quadra;
    if (q == null) return;
    setState(() => _selectedLote = lote.id);
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: context.colors.surface,
      builder: (_) => LotVisitSheet(
        quadra: q,
        lote: lote,
        onSave: (tipo, resultado, achados) =>
            _vm.registrar(lote, tipo, resultado, achados),
      ),
    );
    if (!mounted) return;
    setState(() => _selectedLote = null);
    if (saved == true) {
      AceSnackbar.show(context, 'Visita do lote ${lote.numero} registrada',
          type: AceFeedback.success);
    }
  }

  Widget _body() {
    switch (_vm.status) {
      case HomeStatus.loading:
      case HomeStatus.unauthorized:
        return const Center(child: CircularProgressIndicator());
      case HomeStatus.failure:
        return Center(
          child: SingleChildScrollView(
            child: AceEmptyState(
              icon: Icons.cloud_off_outlined,
              title: 'Não foi possível carregar',
              message: _vm.errorMessage ?? 'Tente novamente em instantes.',
              actionLabel: 'Tentar de novo',
              onAction: () => _vm.load(),
            ),
          ),
        );
      case HomeStatus.ready:
        break;
    }
    final q = _vm.quadra!;
    return switch (_tab) {
      0 => HomeDashboard(
          vm: _vm,
          onOpenLote: _openLote,
          onOpenMap: () => _go(2),
          onSeeAll: () => _go(1),
          onChangeQuadra: () => goToQuadraPicker(context, widget.core),
        ),
      1 => VisitsTab(quadra: q, agenteId: _vm.agent!.id, onOpenLote: _openLote),
      2 => QuadraMapView(
          key: ValueKey(_mapFocus),
          quadra: q,
          selectedLoteId: _selectedLote,
          initialGroupId: _mapFocus,
          onLoteTap: _openLote,
        ),
      3 => ConjuntosTab(
          quadra: q,
          onOpenConjunto: (c) => _go(2, focus: c.id),
        ),
      _ => ProfileTab(
          agent: _vm.agent!,
          onLogout: _leave,
          quadraNome: q.nome,
          onChangeQuadra: () => goToQuadraPicker(context, widget.core),
        ),
    };
  }

  /// Troca de aba; [focus] abre o mapa já aproximado num conjunto.
  void _go(int tab, {String? focus}) => setState(() {
        _tab = tab;
        _mapFocus = focus;
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body:
          ListenableBuilder(listenable: _vm, builder: (context, _) => _body()),
      bottomNavigationBar: AceBottomNav(
        currentIndex: _tab,
        onTap: (i) => _go(i),
        left: const [
          AceNavItem(
              icon: Icons.home_outlined,
              activeIcon: Icons.home,
              label: 'Início'),
          AceNavItem(
              icon: Icons.fact_check_outlined,
              activeIcon: Icons.fact_check,
              label: 'Visitas'),
        ],
        center: const AceNavItem(
            icon: Icons.view_in_ar_outlined,
            activeIcon: Icons.view_in_ar,
            label: 'Mapa'),
        right: const [
          AceNavItem(
              icon: Icons.grid_view_outlined,
              activeIcon: Icons.grid_view_rounded,
              label: 'Quadra'),
          AceNavItem(
              icon: Icons.person_outline,
              activeIcon: Icons.person,
              label: 'Perfil'),
        ],
      ),
    );
  }
}

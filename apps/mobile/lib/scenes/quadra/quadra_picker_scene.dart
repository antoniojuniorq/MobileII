import 'package:ace_core/ace_core.dart';
import 'package:ace_design_system/ace_design_system.dart';
import 'package:flutter/material.dart';

import '../../navigation.dart';
import 'quadra_picker_view_model.dart';

/// O agente escolhe a quadra de atuação antes de ir a campo.
class QuadraPickerScene extends StatefulWidget {
  const QuadraPickerScene({super.key, required this.core});

  final AceCore core;

  @override
  State<QuadraPickerScene> createState() => _QuadraPickerSceneState();
}

class _QuadraPickerSceneState extends State<QuadraPickerScene> {
  late final _vm = QuadraPickerViewModel(widget.core.quadras, widget.core.auth);

  @override
  void initState() {
    super.initState();
    _vm.addListener(_onChanged);
    _vm.load();
  }

  void _onChanged() {
    if (_vm.status == QuadraPickerStatus.unauthorized) _logout();
  }

  Future<void> _logout() async {
    await _vm.logout();
    if (mounted) goToLogin(context, widget.core);
  }

  Future<void> _confirm() async {
    await _vm.confirm();
    if (mounted) goToHome(context, widget.core, _vm.selected!);
  }

  @override
  void dispose() {
    _vm.removeListener(_onChanged);
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) => switch (_vm.status) {
          QuadraPickerStatus.loading ||
          QuadraPickerStatus.unauthorized =>
            const Center(child: CircularProgressIndicator()),
          QuadraPickerStatus.failure => Center(
              child: AceEmptyState(
                icon: Icons.cloud_off_outlined,
                title: 'Não foi possível carregar',
                message: _vm.errorMessage ?? 'Tente novamente.',
                actionLabel: 'Tentar de novo',
                onAction: _vm.load,
              ),
            ),
          QuadraPickerStatus.ready => _list(context),
        },
      ),
    );
  }

  Widget _list(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                  AceSpacing.x5, AceSpacing.x5, AceSpacing.x5, AceSpacing.x5),
              children: [
                // mesma abertura do login (Figma, versão 1): marca pequena
                Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: context.colors.primary,
                        borderRadius: BorderRadius.circular(AceRadius.sm),
                      ),
                      child: Icon(Icons.health_and_safety,
                          size: 18, color: context.colors.onPrimary),
                    ),
                    const SizedBox(width: AceSpacing.x2),
                    Expanded(
                      child: Text('ACE CONTROL',
                          style: context.text.titleMedium?.copyWith(
                              color: context.colors.primary,
                              letterSpacing: 0.6)),
                    ),
                    IconButton(
                        tooltip: 'Sair da conta',
                        onPressed: _logout,
                        icon: const Icon(Icons.logout)),
                  ],
                ),
                const SizedBox(height: AceSpacing.x6),
                Text('Escolha sua quadra', style: context.text.displaySmall),
                const SizedBox(height: AceSpacing.x2),
                Text(
                  'O mapa e as visitas do dia ficam nesta quadra. Dá para trocar depois no Perfil.',
                  style: context.text.bodyMedium
                      ?.copyWith(color: context.ace.textMuted),
                ),
                const SizedBox(height: AceSpacing.x5),
                for (final q in _vm.quadras) ...[
                  AceChoiceCard(
                    icon: Icons.grid_view_rounded,
                    title: q.nome,
                    subtitle:
                        '${q.bairro} · ${q.totalLotes} lotes · ${q.pendentes} a visitar',
                    selected: _vm.selected == q.id,
                    onTap: () => _vm.choose(q.id),
                  ),
                  const SizedBox(height: AceSpacing.x3),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AceSpacing.page),
            child: AceButton(
              label: 'Abrir mapa da quadra',
              icon: Icons.arrow_forward,
              onPressed: _vm.selected == null ? null : _confirm,
            ),
          ),
        ],
      ),
    );
  }
}

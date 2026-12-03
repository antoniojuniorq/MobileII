import 'package:ace_core/ace_core.dart';
import 'package:ace_design_system/ace_design_system.dart';
import 'package:flutter/material.dart';

/// Aba "Perfil": dados da pessoa, quadra de atuação e saída da conta.
class ProfileTab extends StatelessWidget {
  const ProfileTab({
    super.key,
    required this.agent,
    required this.onLogout,
    this.quadraNome,
    this.onChangeQuadra,
  });

  final Agent agent;
  final VoidCallback onLogout;
  final String? quadraNome;
  final VoidCallback? onChangeQuadra;

  @override
  Widget build(BuildContext context) {
    final muted =
        context.text.bodyMedium?.copyWith(color: context.ace.textMuted);
    final supervisor = agent.perfil == Perfil.supervisor;
    final iniciais = agent.nome
        .split(' ')
        .where((p) => p.isNotEmpty)
        .map((p) => p[0])
        .take(2)
        .join()
        .toUpperCase();
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        AcePageHeader(
          eyebrow: supervisor ? 'Supervisor' : 'Agente de campo',
          title: agent.nome,
          subtitle: 'Matrícula ${agent.matricula} · ${agent.municipio}',
          trailing: CircleAvatar(
            radius: 26,
            backgroundColor: context.colors.secondary,
            child: Text(iniciais,
                style: context.text.titleMedium
                    ?.copyWith(color: context.colors.onSecondary)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
              AceSpacing.page, AceSpacing.x5, AceSpacing.page, AceSpacing.x6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AceCard(
                child: Row(
                  children: [
                    Icon(Icons.map_outlined, color: context.colors.primary),
                    const SizedBox(width: AceSpacing.x3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Área', style: muted),
                          Text(agent.area, style: context.text.titleMedium),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (quadraNome != null) ...[
                const SizedBox(height: AceSpacing.x3),
                AceCard(
                  onTap: onChangeQuadra,
                  child: Row(
                    children: [
                      Icon(Icons.grid_view_rounded,
                          color: context.colors.primary),
                      const SizedBox(width: AceSpacing.x3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Quadra de atuação', style: muted),
                            Text(quadraNome!, style: context.text.titleMedium),
                          ],
                        ),
                      ),
                      if (onChangeQuadra != null)
                        const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AceSpacing.x5),
              AceButton(
                label: 'Sair da conta',
                icon: Icons.logout,
                variant: AceButtonVariant.secondary,
                onPressed: onLogout,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

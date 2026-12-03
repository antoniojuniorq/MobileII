import 'package:ace_core/ace_core.dart';
import 'package:ace_design_system/ace_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../navigation.dart';
import 'login_view_model.dart';

class LoginScene extends StatefulWidget {
  const LoginScene({super.key, required this.core});

  final AceCore core;

  @override
  State<LoginScene> createState() => _LoginSceneState();
}

class _LoginSceneState extends State<LoginScene> {
  late final LoginViewModel _vm = LoginViewModel(widget.core.auth);
  final _matricula = TextEditingController();
  final _senha = TextEditingController();
  final _matriculaFocus = FocusNode();
  final _senhaFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _vm.addListener(_onChanged);
  }

  void _onChanged() {
    if (_vm.status == LoginStatus.success && mounted) {
      TextInput.finishAutofillContext();
      goToStart(context, widget.core);
    }
  }

  @override
  void dispose() {
    _vm.removeListener(_onChanged);
    _vm.dispose();
    _matricula.dispose();
    _senha.dispose();
    _matriculaFocus.dispose();
    _senhaFocus.dispose();
    super.dispose();
  }

  /// "Próximo" no teclado numérico da matrícula.
  ///
  /// Correção do teclado da senha: em vários Android o teclado numérico da
  /// matrícula continuava aberto ao passar para a senha (só números, a senha
  /// não podia ser digitada). Fechar a conexão com o teclado e focar a senha
  /// no quadro seguinte obriga o sistema a abrir o teclado de texto.
  void _toSenha() {
    _matriculaFocus.unfocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _senhaFocus.requestFocus();
    });
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    _vm.submit(_matricula.text, _senha.text);
  }

  void _esqueciSenha() => AceSnackbar.show(
        context,
        'Peça à supervisão para redefinir sua senha.',
      );

  /// Login no estilo da "Login Version 1" do Figma: tela clara, marca pequena
  /// no topo, título grande à esquerda, campos com rótulo em cima, link de
  /// senha à direita e um botão cheio de ponta a ponta.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _vm,
          builder: (context, _) => Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                  AceSpacing.x5, AceSpacing.x5, AceSpacing.x5, AceSpacing.x6),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: AutofillGroup(child: _form(context)),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _form(BuildContext context) {
    final muted =
        context.text.bodyMedium?.copyWith(color: context.ace.textMuted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // marca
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
            Text('ACE CONTROL',
                style: context.text.titleMedium?.copyWith(
                    color: context.colors.primary, letterSpacing: 0.6)),
          ],
        ),
        const SizedBox(height: AceSpacing.x6),
        Text('Entre na sua conta', style: context.text.displaySmall),
        const SizedBox(height: AceSpacing.x2),
        Text('Use sua matrícula e senha para entrar.', style: muted),
        const SizedBox(height: AceSpacing.x6),
        Text('Entrar como', style: context.text.titleSmall),
        const SizedBox(height: AceSpacing.x2),
        AceSegmented<Perfil>(
          enabled: !_vm.isLoading,
          value: _vm.perfil,
          onChanged: _vm.choosePerfil,
          segments: const [
            AceSegment(
                value: Perfil.agente,
                label: 'Agente de campo',
                icon: Icons.directions_walk),
            AceSegment(
                value: Perfil.supervisor,
                label: 'Supervisor',
                icon: Icons.insights_outlined),
          ],
        ),
        const SizedBox(height: AceSpacing.x5),
        AceTextField(
          label: 'Matrícula',
          hint: 'Ex.: 123456',
          controller: _matricula,
          focusNode: _matriculaFocus,
          keyboardType: TextInputType.number,
          autofillHints: const [AutofillHints.username],
          error: _vm.matriculaError,
          enabled: !_vm.isLoading,
          textInputAction: TextInputAction.next,
          onSubmitted: (_) => _toSenha(),
        ),
        const SizedBox(height: AceSpacing.x4),
        AceTextField(
          label: 'Senha',
          controller: _senha,
          focusNode: _senhaFocus,
          obscure: true,
          autofillHints: const [AutofillHints.password],
          error: _vm.senhaError,
          enabled: !_vm.isLoading,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: _esqueciSenha,
            child: const Text('Esqueceu a senha?'),
          ),
        ),
        if (_vm.errorMessage != null) ...[
          AceInlineMessage(message: _vm.errorMessage!),
          const SizedBox(height: AceSpacing.x4),
        ],
        AceButton(
          label: _vm.submitLabel,
          loading: _vm.isLoading,
          onPressed: _submit,
        ),
        const SizedBox(height: AceSpacing.x6),
        Text(
          'Ainda não tem acesso? Fale com a supervisão da sua região.',
          textAlign: TextAlign.center,
          style: muted,
        ),
      ],
    );
  }
}

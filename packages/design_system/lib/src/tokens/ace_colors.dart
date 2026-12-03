import 'package:flutter/material.dart';

/// Cores primitivas do ACE CONTROL (v4).
///
/// Regra 60/30/10:
/// - **Azul-indigo clínico (60%)**: a marca. Cabeçalhos das telas, botões,
///   botão central da barra, seleção e foco.
/// - **Off-white quente (30%)**: fundo das telas e superfícies.
/// - **Âmbar de vigilância (10%)**: destaque pontual. Indicador do item ativo,
///   avisos e o número de focos; nunca texto corrido.
///
/// Vermelho, verde e cinza ficam reservados para a situação dos lotes.
/// Telas e componentes NÃO devem usar estas constantes diretamente;
/// usem o tema (`Theme.of(context)`) e `context.ace`.
abstract final class AceColors {
  // Azul-indigo clínico (marca, 60%)
  static const indigo50 = Color(0xFFEEF0FA);
  static const indigo100 = Color(0xFFD3D8F2);
  static const indigo300 = Color(0xFF8E9AE0);
  static const indigo600 = Color(0xFF3446B0);
  static const indigo700 = Color(0xFF283893);
  static const indigo800 = Color(0xFF1F2C78);
  static const indigo900 = Color(0xFF141C52);

  // Âmbar de vigilância (destaque, 10%)
  static const amber100 = Color(0xFFFDEFD3);
  static const amber500 = Color(0xFFF2A516);
  static const amber700 = Color(0xFFB87400);
  static const amber900 = Color(0xFF3A2600);

  // Off-white quente (fundo, 30%) e tinta
  static const warm50 = Color(0xFFFAF7F2);
  static const warm100 = Color(0xFFF2EDE4);
  static const line = Color(0xFFE6DFD3);
  static const ink900 = Color(0xFF1B2040);
  static const ink600 = Color(0xFF545A72);
  static const white = Color(0xFFFFFFFF);

  // Tema escuro
  static const night950 = Color(0xFF0D1024);
  static const night900 = Color(0xFF151A35);
  static const night800 = Color(0xFF1D2342);
  static const night600 = Color(0xFF2E355C);
  static const night300 = Color(0xFFA6ACC8);
  static const night50 = Color(0xFFECEEF7);

  // Erro
  static const red600 = Color(0xFFB3261E);
  static const red300 = Color(0xFFF5A5A2);
}

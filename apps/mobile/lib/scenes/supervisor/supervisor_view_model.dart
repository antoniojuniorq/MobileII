import 'package:ace_core/ace_core.dart';

import '../scene_view_model.dart';

enum SupervisorStatus { loading, ready, failure, unauthorized }

/// O dia de um agente na quadra, calculado a partir das visitas registradas.
class ResumoAgente {
  ResumoAgente(this.agente, Iterable<Lote> lotes)
      : visitas = lotes.toList()
          ..sort((a, b) => b.visita!.horario.compareTo(a.visita!.horario));

  final Agent agente;

  /// Lotes trabalhados pelo agente, o mais recente primeiro.
  final List<Lote> visitas;

  int get total => visitas.length;
  int get visitados =>
      visitas.where((l) => l.status == LoteStatus.visitado).length;
  int get semAcesso =>
      visitas.where((l) => l.status == LoteStatus.semAcesso).length;
  bool get emCampo => visitas.isNotEmpty;
  String? get primeira => visitas.isEmpty ? null : visitas.last.visita!.horario;
  String? get ultima => visitas.isEmpty ? null : visitas.first.visita!.horario;

  Achados get achados => visitas
      .map((l) => l.visita!.achados)
      .fold(const Achados(), (a, b) => a + b);
}

/// Painel do supervisor: panorama da equipe e, ao escolher um agente, o dia dele.
class SupervisorViewModel extends SceneViewModel {
  SupervisorViewModel(this._agentRepo, this._quadras, this._auth);

  final AgentRepository _agentRepo;
  final QuadrasRepository _quadras;
  final AuthRepository _auth;

  SupervisorStatus status = SupervisorStatus.loading;
  Agent? me;
  List<QuadraResumo> quadras = const [];
  Quadra? quadra;
  List<Agent> equipe = const [];
  String? errorMessage;

  /// Agente escolhido no campo "Agente de campo"; `null` = panorama da equipe.
  int? agenteId;

  Future<void> load({String? quadraId, bool silent = false}) async {
    if (!silent) {
      status = SupervisorStatus.loading;
      notifyListeners();
    }
    try {
      me = await _agentRepo.me();
      equipe = await _agentRepo.equipe();
      quadras = await _quadras.list();
      final id = quadraId ?? quadra?.id ?? quadras.firstOrNull?.id;
      quadra = id == null ? null : await _quadras.get(id);
      status = SupervisorStatus.ready;
    } on ApiException catch (e) {
      status = e.isUnauthorized
          ? SupervisorStatus.unauthorized
          : SupervisorStatus.failure;
      errorMessage = e.message;
    } catch (_) {
      status = SupervisorStatus.failure;
      errorMessage = 'Não foi possível carregar. Tente novamente.';
    }
    notifyListeners();
  }

  void escolherAgente(int? id) {
    agenteId = id;
    notifyListeners();
  }

  /// Um resumo por agente da equipe, na ordem da equipe (Antonio primeiro).
  List<ResumoAgente> get resumoEquipe {
    final q = quadra;
    final lotes = q == null
        ? const <Lote>[]
        : q.lotes.where((l) => l.visita != null).toList();
    return [
      for (final a in equipe)
        ResumoAgente(a, lotes.where((l) => l.visita!.agenteId == a.id)),
    ];
  }

  ResumoAgente? get selecionado => agenteId == null
      ? null
      : resumoEquipe.where((r) => r.agente.id == agenteId).firstOrNull;

  int get emCampo => resumoEquipe.where((r) => r.emCampo).length;

  Future<void> logout() => _auth.logout();
}

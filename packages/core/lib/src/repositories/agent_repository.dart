import '../models/agent.dart';
import '../network/api_client.dart';

class AgentRepository {
  AgentRepository(this._api);
  final ApiClient _api;

  Future<Agent> me() async =>
      Agent.fromJson(await _api.get('/me') as Map<String, dynamic>);

  /// Agentes de campo da equipe (o primeiro é o agente de referência).
  Future<List<Agent>> equipe() async => [
        for (final a in await _api.get('/equipe') as List)
          Agent.fromJson(a as Map<String, dynamic>),
      ];
}

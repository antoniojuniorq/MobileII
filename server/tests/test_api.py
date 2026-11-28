import pytest
from fastapi.testclient import TestClient

from main import app

client = TestClient(app)
CREDS = {"matricula": "123456", "senha": "ace123"}


@pytest.fixture(autouse=True)
def _reset():
    client.post("/dev/reset")


def _auth() -> dict:
    code = client.post("/auth/login", json=CREDS).json()["auth_code"]
    return {"Authorization": f"Bearer {code}"}


def test_login_ok():
    r = client.post("/auth/login", json=CREDS)
    assert r.status_code == 200
    body = r.json()
    assert body["auth_code"] and body["agent"]["nome"] == "Antonio Junior"


def test_login_credenciais_erradas():
    r = client.post("/auth/login", json={"matricula": "123456", "senha": "x"})
    assert r.status_code == 401
    assert r.json()["error"]["code"] == "invalid_credentials"


def test_login_campos_ausentes():
    r = client.post("/auth/login", json={"matricula": "123456"})
    assert r.status_code == 422
    err = r.json()["error"]
    assert err["code"] == "validation_error"
    assert err["fields"][0]["field"] == "senha"


def test_rotas_exigem_auth():
    for path in ["/me", "/summary/today", "/visits"]:
        r = client.get(path)
        assert r.status_code == 401
        assert r.json()["error"]["code"] == "unauthorized"


def test_me():
    assert client.get("/me", headers=_auth()).json()["matricula"] == "123456"


def test_resumo_e_lista():
    h = _auth()
    s = client.get("/summary/today", headers=h).json()
    assert (s["visits_total"], s["visits_done"], s["visits_pending"]) == (10, 6, 4)
    assert s["focos_found"] == 1
    assert len(client.get("/visits", headers=h).json()) == 10
    pend = client.get("/visits?status=pendente", headers=h).json()
    assert len(pend) == 4


def test_atualizar_visita_muda_resumo():
    h = _auth()
    r = client.patch("/visits/6", json={"status": "visitado"}, headers=h)
    assert r.status_code == 200
    assert r.json()["status"] == "visitado" and r.json()["horario"]
    assert client.get("/summary/today", headers=h).json()["visits_pending"] == 3


def test_status_invalido():
    r = client.patch("/visits/6", json={"status": "xyz"}, headers=_auth())
    assert r.status_code == 422


def test_visita_inexistente():
    r = client.get("/visits/999", headers=_auth())
    assert r.status_code == 404
    assert r.json()["error"]["code"] == "visit_not_found"


def test_logout_invalida_token():
    h = _auth()
    assert client.post("/auth/logout", headers=h).status_code == 204
    assert client.get("/me", headers=h).status_code == 401


# ---------------------------------------------------------------- perfis

SUP = {"matricula": "654321", "senha": "sup123", "perfil": "supervisor"}


def test_login_supervisor():
    r = client.post("/auth/login", json=SUP)
    assert r.status_code == 200
    assert r.json()["agent"]["perfil"] == "supervisor"


def test_login_perfil_errado():
    r = client.post("/auth/login", json={**CREDS, "perfil": "supervisor"})
    assert r.status_code == 403
    assert r.json()["error"]["code"] == "wrong_profile"


# --------------------------------------------------------------- quadras


def test_quadra_1106():
    h = _auth()
    resumo = client.get("/quadras", headers=h).json()
    assert [q["id"] for q in resumo] == ["1106"]
    q = client.get("/quadras/1106", headers=h).json()
    lotes = [lote for c in q["conjuntos"] for lote in c["lotes"]]
    assert q["total_lotes"] == len(lotes) > 800
    assert len({lote["id"] for lote in lotes}) == len(lotes)
    assert (q["visitados"], q["sem_acesso"]) == (21, 6)
    nomes = {c["nome"] for c in q["conjuntos"]}
    assert {f"QI {n:02d}" for n in range(1, 48)} <= nomes
    assert {"QC 01", "QC 02", "ACSV-SE 112"} <= nomes


def test_planta_fiel_ao_pdf():
    """Conjuntos conferidos à mão no PDF da Prefeitura."""
    q = client.get("/quadras/1106", headers=_auth()).json()
    por_nome = {c["nome"]: c for c in q["conjuntos"]}

    def nums(nome):
        return sorted(int(lt["numero"].split("-")[0]) for lt in por_nome[nome]["lotes"])

    assert nums("QI 14") == list(range(1, 34))   # bloco longo: lotes 1 a 33
    assert nums("QI 02") == list(range(1, 11))   # entre as Alamedas 1 e 3: 1 a 10
    acsv = [lt["numero"] for lt in por_nome["ACSV-SE 112"]["lotes"]]
    assert "15-A" in acsv
    for c in q["conjuntos"]:
        numeros = [lt["numero"] for lt in c["lotes"]]
        assert len(numeros) == len(set(numeros)), c["nome"]
        for lt in c["lotes"]:
            assert len(lt["poly"]) >= 3
            assert all(0 <= x <= q["largura"] and 0 <= y <= q["altura"] for x, y in lt["poly"])


def test_registrar_visita_no_lote():
    h = _auth()
    body = {"resultado": "visitado", "tipo_imovel": "casa",
            "criadouros": 2, "larvas": 15, "animais": 1, "focos": 1}
    r = client.post("/quadras/1106/lotes/QI03-L05/visita", json=body, headers=h)
    assert r.status_code == 200
    lote = r.json()
    assert lote["status"] == "visitado" and lote["visita"]["larvas"] == 15
    assert lote["visita"]["tipo_imovel"] == "casa"
    assert lote["visita"]["agente_id"] == 1
    assert client.get("/quadras/1106", headers=h).json()["visitados"] == 22


def test_recusa_zera_numeros():
    body = {"resultado": "recusado", "tipo_imovel": "comercial", "criadouros": 9}
    r = client.post("/quadras/1106/lotes/QI03-L06/visita", json=body, headers=_auth())
    assert r.json()["status"] == "sem_acesso"
    assert r.json()["visita"]["criadouros"] == 0


def test_visita_valida_numeros_e_lote():
    h = _auth()
    bad = client.post("/quadras/1106/lotes/QI03-L05/visita",
                      json={"resultado": "visitado", "tipo_imovel": "casa", "larvas": -1}, headers=h)
    assert bad.status_code == 422
    sem_tipo = client.post("/quadras/1106/lotes/QI03-L05/visita",
                           json={"resultado": "visitado"}, headers=h)
    assert sem_tipo.status_code == 422
    errado = client.post("/quadras/1106/lotes/QI03-L05/visita",
                         json={"resultado": "visitado", "tipo_imovel": "castelo"}, headers=h)
    assert errado.status_code == 422
    none = client.post("/quadras/1106/lotes/XX/visita",
                       json={"resultado": "visitado", "tipo_imovel": "casa"}, headers=h)
    assert none.json()["error"]["code"] == "lote_not_found"


def test_supervisor_nao_registra_visita():
    code = client.post("/auth/login", json=SUP).json()["auth_code"]
    r = client.post("/quadras/1106/lotes/QI03-L05/visita",
                    json={"resultado": "visitado", "tipo_imovel": "casa"},
                    headers={"Authorization": f"Bearer {code}"})
    assert r.status_code == 403


# ------------------------------------------------------------------ equipe


def test_equipe_com_antonio_primeiro():
    code = client.post("/auth/login", json=SUP).json()["auth_code"]
    eq = client.get("/equipe", headers={"Authorization": f"Bearer {code}"}).json()
    assert eq[0]["nome"] == "Antonio Junior"
    assert len(eq) == 4 and all(a["perfil"] == "agente" for a in eq)


def test_visitas_de_cada_agente():
    q = client.get("/quadras/1106", headers=_auth()).json()
    por_agente = {}
    for c in q["conjuntos"]:
        for lt in c["lotes"]:
            if lt["visita"]:
                por_agente[lt["visita"]["agente"]] = por_agente.get(lt["visita"]["agente"], 0) + 1
    assert por_agente == {"Antonio Junior": 8, "Carla Souza": 9, "Rafael Lima": 4, "Juliana Ramos": 6}


def test_agente_de_exemplo_entra():
    r = client.post("/auth/login", json={"matricula": "234567", "senha": "ace123"})
    assert r.json()["agent"]["nome"] == "Carla Souza"

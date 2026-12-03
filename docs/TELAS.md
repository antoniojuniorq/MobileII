# Tema e protótipo de telas — ACE CONTROL

## Tema do app

**v4, regra 60/30/10:** **azul-indigo clínico (60%)** nos cabeçalhos das telas, botões, botão
central da barra e seleção; **off-white quente (30%)** no fundo e nas superfícies; **âmbar de
vigilância (10%)** só em destaques (ponto do item ativo, barra de progresso do dia, avisos).
Schibsted Grotesk em todo o texto. Vermelho, verde e cinza ficam só para a situação dos lotes.

| Token | Valor | Uso |
|---|---|---|
| Indigo 600 | `#3446B0` | Cor de ação, cabeçalhos, botões, foco |
| Indigo 700 / 50 | `#283893` / `#EEF0FA` | Texto sobre contêiner / contêineres |
| Âmbar vigilância | `#F2A516` | Destaque pontual (10%) |
| Off-white quente | `#FAF7F2` | Fundo das telas (30%) |
| Tinta | `#1B2040` | Texto |
| Lote | `#D5432F` / `#239A5E` / `#8E989E` | A visitar / visitado / recusa ou ausente |
| Tipografia | Schibsted Grotesk | 12 estilos; títulos em negrito; mínimo 12 sp |

**Login** no modelo "Login Version 1" (Figma): tela clara, marca pequena no topo, título grande
à esquerda, trilho Agente/Supervisor, campos com rótulo em cima, "Esqueceu a senha?" à direita
e botão cheio. **Barra inferior** no modelo "Bottom Navbar" (Figma, nó 1-129): barra clara com
cantos arredondados, item ativo em indigo com ponto âmbar e botão central elevado (Mapa 3D).
Agente: Início · Visitas · (Mapa) · Quadra · Perfil. Supervisor: Painel · Quadra · (Mapa) ·
Equipe · Perfil.

Regras: alvos de toque ≥ 52 dp · bordas em vez de sombras · status sempre com cor + ícone + texto ·
contraste AA (4.5:1) testado nos temas claro e escuro.

Status de visita: **Pendente · Visitado · Fechado · Recusado · Recuperado · Com foco**.

## Mapa de telas

```
Splash/Gate ──(sem sessão)──▶ Login ─┬─(agente)──────▶ Escolha da quadra ──▶ Home do agente
     │                               └─(supervisor)──▶ Painel do supervisor
     └──(com sessão)──▶ agente com quadra salva → Home · sem quadra → Escolha · supervisor → Painel
Home do agente (abas):  Início · Mapa 3D · Visitas · Perfil (trocar quadra, sair)
Mapa 3D ──toque no conjunto──▶ aproxima ──toque na casa──▶ Folha "Lote N"
Folha "Lote N": Tipo de imóvel (Casa, Condomínio, Comercial, Terreno baldio, Outro) →
  Visitado (criadouros, larvas, animais, locais com focos) | Recusado / não atendido
Painel do supervisor (abas): Painel · Mapa 3D (só leitura) · Perfil
  Painel: panorama da equipe em campo; campo "Agente de campo" (Antonio primeiro) abre o dia
  de um agente: visitas, recusas, achados e lista de lotes
```

### Mapa 3D da quadra (`AceIsoMap`)

Cada lote é o contorno real da planta da Prefeitura, levantado como um bloco liso, numa vista
inclinada com o norte para cima. **Vermelho** = a visitar, **verde** = visitado, **cinza** = recusa
ou ninguém em casa; a legenda repete cor + ícone + quantidade. Pinça e arrasto aproximam; os
atalhos "QI 01, QI 02…" levam direto ao conjunto. Com o mapa afastado o toque aproxima o
conjunto; aproximado, o toque abre o lote (alvo grande o bastante para o dedo).

### Login

Duas entradas lado a lado (`AceChoiceCard`): **Agente de campo** (registrar visitas) e
**Supervisor** (acompanhar a quadra). O botão diz para onde vai: "Entrar como agente".
Correção do teclado: o campo de senha usa teclado de texto para senha, sem sugestões nem
correção, com botão de mostrar a senha; o "próximo" da matrícula reabre o teclado já no modo
texto (antes, em vários Android, o teclado numérico da matrícula continuava na senha).

## Wireframes

### Login

```
┌──────────────────────────┐
│ (ícone)                  │
│ ACE CONTROL              │
│ Entre com sua matrícula  │
│ para ver o roteiro do dia│
│                          │
│ Matrícula                │
│ [ 🪪  123456           ] │
│ Senha                    │
│ [ 🔒  ••••••           ] │
│ ┌──────────────────────┐ │
│ │ ⚠ Matrícula ou senha │ │   ← AceInlineMessage (só no erro)
│ │   incorreta.         │ │
│ └──────────────────────┘ │
│ [        Entrar        ] │
└──────────────────────────┘
```

### Home — Início

```
┌──────────────────────────┐
│ ACE CONTROL              │
├──────────────────────────┤
│ Bom dia, Antonio         │   GET /me
│ Área 07 · Palmas - TO    │
│ ┌──────────────────────┐ │
│ │ Meta do dia  6 de 10 │ │   GET /summary/today
│ │ ██████░░░░           │ │   AceProgressBar
│ └──────────────────────┘ │
│ [✓ 6 ][⏱ 4 ][🐛 1 ]      │   AceStatCard x3
│ Roteiro de hoje  Ver tudo│   AceSectionHeader
│ [12] Rua dos Buritis,61  │   AceVisitTile + AceStatusBadge
│      Quadra 14   Pendente│   GET /visits
│ [13] ...                 │
├──────────────────────────┤
│ Início  Mapa  Visitas  Perfil │  NavigationBar
└──────────────────────────┘
```

### Folha "Registrar visita"

```
┌──────────────────────────┐
│ Lote 12                  │
│ Rua dos Buritis, 61 · Qd 14│
│ Resultado da visita      │
│ (Pendente)(Visitado)     │   AceStatusSelector
│ (Fechado)(Recusado)      │
│ (Recuperado)(Com foco)   │
│ Observação [___________] │   AceTextField
│ [     Salvar visita    ] │   PATCH /visits/{id}
└──────────────────────────┘
```

### Estados da Home

- **Carregando:** indicador de progresso centralizado.
- **Erro:** `AceEmptyState` "Não foi possível carregar" + botão "Tentar de novo".
- **Sem visitas:** `AceEmptyState` "Nenhuma visita hoje".
- **Falha ao atualizar com dados na tela:** `AceInlineMessage` no topo, conteúdo mantido.
- **Sessão expirada (401 `unauthorized`):** limpa o auth code e volta ao Login.

## Próximas telas (a prototipar)

Mapa de lotes · detalhe da visita · histórico · visão do supervisor.

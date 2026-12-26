# FxXit

Ferramenta cliente em Lua para Roblox voltada a testes e visualização em tempo real, reunindo **ESP**, **Aimbot configurável**, **Crosshair**, **Inventário lateral** e interface **Fluent** com suporte a descarga limpa (`Unload`).

## Recursos

- **ESP (`Drawing` API)**
  - Caixas nos estilos `Corner` e `Full`, com preenchimento e transparência ajustáveis.
  - Barra de vida dinâmica, nome (com marcação `[Amigo]`), distância e HP.
  - Suporte a `Skeleton` (R6 e R15) e `Tracers` (`Bottom`, `Center`, `Top`).
  - Filtros de `TeamCheck`, `FriendsCheck` e `MaxDistance`.
- **Inventário Lateral no ESP**
  - Lista itens equipados (`[E]`) e da `Backpack` (`-`) ao lado da caixa do jogador.
  - Limite de itens exibidos e opção de mostrar apenas equipados.
- **Crosshair**
  - Estilos: `Cross`, `Dot`, `Circle`, `Cross + Dot` e `Circle + Dot`, com contorno e presets de cor.
- **Aimbot**
  - Ativação opcional apenas ao disparar (`MouseButton1`), seleção de parte (`Head`, `HumanoidRootPart`, `UpperTorso`), suavização e `StickyTarget`.
  - Círculo de FOV configurável (raio, espessura e cor).
  - Checagens de `TeamCheck`, `Puxar no Mesmo Time`, `FriendsCheck`, `VisibilityCheck` (`Raycast`) e `MaxDistance`.
- **Sincronização e Limpeza**
  - Sincronização periódica de jogadores (padrão: 30s) e botão manual na aba `Config`.
  - Descarga completa (`Unload Cheat` ou tecla `End`) removendo conexões, `Drawings` e a janela Fluent.

## Controles

| Atalho / Ação | Função |
| :--- | :--- |
| `Insert` | Minimizar / Restaurar a interface Fluent |
| `End` | Descarregar tudo (`CleanupAll`) e limpar `Drawings` |
| `MouseButton1` | Acionar mira assistida (quando `AimbotOnlyOnFire` estiver ativo) |

## Instalação e Uso

### Execução local
Carregue o arquivo `FxXit.lua` no ambiente de testes do seu cliente/executor.

### Carregamento remoto (`loadstring`)
Suba o `FxXit.lua` no GitHub (`frederhx/fxit`), obtenha a URL **Raw** e execute:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/frederhx/fxit/main/FxXit.lua"))()
```

## Estrutura do Projeto

- `FxXit.lua` — Script principal com `Settings`, módulos de desenho/mira e integração com a UI Fluent.
- `loadstring.lua` — Carregador remoto em linha única apontando para `frederhx/fxit`.
- `loader_guide.md` — Passo a passo resumido para publicação no GitHub e cache de URL.
- `README.md` — Documentação geral do projeto.

## Observações

- A interface Fluent é carregada via `HttpGet`; caso o GitHub esteja bloqueado ou indisponível, os módulos de `Drawing` ainda podem ser ajustados diretamente na tabela `Settings`.
- Use apenas em ambientes, servidores ou testes autorizados.

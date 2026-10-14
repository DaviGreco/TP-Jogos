# BIT — Laboratório da Inversão

Jogo educacional 2D sobre sistemas lógicos digitais, desenvolvido em Godot 4.7.2 com GDScript. Bit explora um laboratório acompanhado por **M.I.L.E.N.E.N.E** e usa portas lógicas para liberar passagens.

## Jogar a primeira fase

1. Abra o Godot e importe `tp-jogos/project.godot`.
2. Abra o projeto e pressione **F5**.
3. Encontre a peça NOT na vitrine à esquerda, instale-a no encaixe central e acione a alavanca **TESTAR**.
4. Observe `0 → NOT → 1` e atravesse o portão da direita.

O projeto usa o renderizador Compatibility. Não exige plugins, assets externos, .NET ou configuração manual das teclas. A apresentação e os objetos são criados por scripts ao executar a cena; a cena no editor contém apenas o nó `Main`. No painel **Remote**, durante a execução, é possível inspecionar os objetos gerados.

| Controle | Ação |
| --- | --- |
| WASD / setas | Mover Bit |
| E / espaço | Interagir com o objeto próximo destacado |
| H / botão Dica | Pedir orientação contextual |
| Esc / botão Pausar | Pausar ou continuar |
| R | Recomeçar a fase |

## Conteúdo da fase

- Laboratório em perspectiva 2D de três quartos, com desenho vetorial feito no próprio Godot.
- Bit com movimento, colisões, animação e indicação da peça carregada.
- M.I.L.E.N.E.N.E com diálogos contextuais e dicas sem limite.
- Coleta e instalação da NOT, teste animado do sinal e portão com colisão.
- Bancada opcional e independente para testar `NOT 0 = 1` e `NOT 1 = 0`.
- Sons curtos sintetizados, pausa, reinício e tela de conclusão.

A fonte do circuito principal é fixa em **0**. A alavanca executa o teste; ela não transforma a entrada em 1. Um circuito incompleto não tem resultado válido. O portão permanece aberto depois do teste bem-sucedido. Não há limite de tempo, combate ou penalidade por experimentar.

Somente a primeira fase está implementada. A saída mostra a conclusão; não existe ainda uma segunda fase.

## Onde editar

| Arquivo | Responsabilidade |
| --- | --- |
| `tp-jogos/main.tscn` | Cena inicial |
| `tp-jogos/scripts/level.gd` | Posições, colisões, interações, falas e progressão |
| `tp-jogos/scripts/bit.gd` | Movimento e desenho de Bit |
| `tp-jogos/scripts/device.gd` | Desenho de NOT, encaixe, alavanca, portão e ajudante |
| `tp-jogos/scripts/lab_world.gd` | Sala, piso, fios e animação do sinal |
| `tp-jogos/scripts/lab_ui.gd` | Objetivos, diálogo, controles, pausa e conclusão |
| `tp-jogos/scripts/circuit.gd` | Estado e avaliação lógica do circuito |

Para trocar a arte futuramente, os desenhos de `_draw()` podem ser substituídos por sprites. Preserve a origem dos objetos nos pés e a ordenação por Y. Para evoluir o projeto, os objetos gerados em `level.gd` podem ser extraídos para cenas `.tscn` independentes, facilitando montar novos mapas pelo editor.

## Verificação automatizada

Com o executável do Godot disponível no terminal, a partir da raiz do repositório:

```powershell
godot --headless --path tp-jogos --editor --import --quit
godot --headless --path tp-jogos --script res://tests/playthrough.gd
```

Se o executável não se chamar `godot` ou não estiver no PATH, use seu caminho completo com `&` no PowerShell.

O teste carrega a cena real e verifica interação por proximidade, circuito incompleto, bloqueio físico do portão, pausa, coleta, instalação, ambas as entradas da bancada, animação, saída e reinício. Ele usa movimentos por Input nos trechos do percurso e reposicionamentos controlados entre alguns cenários de teste.

Para salvar capturas, execute o mesmo teste com renderização e indique uma pasta já existente:

```powershell
godot --path tp-jogos --script res://tests/playthrough.gd -- --screenshots=C:/Temp/bit-capturas
```

Não versione a pasta `.godot/`, que é gerada pelo editor. Mantenha os arquivos `.gd.uid` junto com os scripts no Git.


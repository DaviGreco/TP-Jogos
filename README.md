<p align="center">
  <img src="docs/capa.png" alt="Capa do jogo O Último Bit" width="420">
</p>

<h1 align="center">O Último Bit</h1>

<p align="center">
  <b>"O mundo virou zero. Você é o último 1."</b><br>
  Puzzle-aventura isométrico em pixel art sobre portas lógicas, feito em Godot 4.7.
</p>

---

## Sobre o jogo

**Silício** é uma cidade-circuito escondida dentro de um velho computador, movida pelas
9 Portas Lógicas do Núcleo. O vírus **NULO** arrancou as Portas e as trancou em 9 salas.
Sem lógica, cada sinal virou 0.

Você é o **BIT**, uma pequena faísca de energia que continua valendo 1. Guiado pela
**M.I.L.E.N.E** (Módulo de Inteligência Lógica para Emergências do Núcleo Eletrônico), a
antiga voz do sistema, você atravessa as salas, liberta as Portas e enfrenta o NULO no
Núcleo antes que a última luz se apague.

Trabalho prático da disciplina de Jogos da **Universidade Federal de São João del-Rei (UFSJ)**, 2026.

<p align="center">
  <img src="docs/sala01.png" alt="Sala 01, O Apagão: o BIT na sala escura e a M.I.L.E.N.E falando" width="720">
</p>

## Como se joga

Cada sala segue o mesmo ciclo:

1. **Explorar** a sala, que tem buracos, caixas, placas, alavancas e grades.
2. **Libertar** a porta lógica perdida ali.
3. **Resolver** o puzzle usando todas as portas aprendidas até então.
4. **Entregar 1** no painel da porta de saída para abri-la.

Da Sala 05 em diante, o painel testa a tabela-verdade inteira do circuito, e não só uma
linha, então a porta nova da sala é sempre necessária.

### As 9 salas

| Sala | Nome | Porta | O desafio |
|:---:|---|---|---|
| 01 | O Apagão | NOT (NÃO) | A sala está escura e só o BIT ilumina. Ache a NOT e transforme o 0 em 1. |
| 02 | A Ponte Dupla | AND (E) | A ponte só desce com as placas A e B apertadas juntas. Use as caixas. |
| 03 | As Rotas | OR (OU) | Três grades com circuitos de alavancas. É preciso voltar atrás e passar "pela outra rota". |
| 04 | A Trava | NIMPLY (INIBIÇÃO) | Grades que abrem com uma placa e fecham com outra, as travas que ficam no caminho. |
| 05 | Os Alarmes | NOR (NÃO-OU) | Holofotes giram pela sala. A grade só abre com tudo desligado. |
| 06 | Os Opostos | XOR (OU EXCLUSIVO) | Ladrilhos de luz laranja (1) e azuis (0) sobre um fosso. Nunca os dois ao mesmo tempo. |
| 07 | Os Espelhos | XNOR (COINCIDÊNCIA) | Um reflexo repete seus passos do outro lado do vidro. Os dois lados precisam ser iguais. |
| 08 | A Encruzilhada | IMPLY (SE-ENTÃO) | Três pontes, cada uma com uma regra "se A, então B". |
| 09 | A Forja | NAND (NÃO-E) | O confronto final no Núcleo. |

O menu mostra cada sala como **Disponível**, **Concluída** ou **Bloqueada**. Uma sala só abre
depois que a anterior foi concluída, e o progresso fica salvo entre as partidas.

A **Vitrine das portas**, no menu, é um salão com as 9 portas lado a lado: dá para mexer
nas alavancas e ver a tabela-verdade de cada uma.

<details>
<summary><b>Spoiler: o que acontece na Sala 09</b></summary>

<br>

O NULO nunca foi um vírus: era a própria M.I.L.E.N.E. Ela apagou Silício e precisava do
último 1 para buscar as Portas, que o administrador trancou em salas que só abrem com 1.
Os registros do administrador espalhados pelas salas 05 a 08 vão dando as pistas.

Na luta final, ela troca os nomes das portas no painel do BIT (os símbolos continuam
certos) e o golpe final é uma NAND entre o sinal dela, que pisca entre 0 e 1, e a
alavanca X do BIT. Com X em 0, a NAND manda 1 sem parar e derruba o NULO.

</details>

## Controles

| Ação | Teclado | Controle |
|---|---|---|
| Mover | `W` `A` `S` `D` ou setas | Direcional |
| Interagir, pegar e soltar caixas, passar falas | `E` | `X` (Xbox) / `□` (PlayStation) |
| Pular | `Espaço` | `A` (Xbox) / `✕` (PlayStation) |
| Recomeçar a sala | `R` | – |
| Voltar ao menu | `Esc` | `B` (Xbox) / `○` (PlayStation) |

## Como rodar

1. Instale o [Godot Engine 4.7](https://godotengine.org/download) (versão padrão, sem .NET).
2. Clone o repositório:
   ```bash
   git clone https://github.com/DaviGreco/TP-Jogos.git
   ```
3. Abra o Godot, clique em **Importar** e escolha o arquivo `project.godot` desta pasta.
4. Aperte **F5** (ou o botão ▶) para jogar. O jogo começa pelo menu.

O projeto usa o renderizador **Compatibilidade** (OpenGL 3.3), então roda em PCs mais simples.
A resolução interna é 480×270, ampliada para a tela.

O progresso fica salvo em `user://progresso.cfg` (no Windows,
`%APPDATA%\Godot\app_userdata\O Último Bit\`). O botão **Reiniciar** do menu joga de novo a
partir da Sala 01; para apagar o progresso de vez, apague esse arquivo.

## Estrutura do projeto

```
TP-Jogos/
├── project.godot          Configuração do projeto e mapa de controles
├── One-sheet Jogo.pdf     Apresentação inicial (one-sheet)
├── assets/
│   ├── fontes/            Silkscreen (licença SIL OFL)
│   ├── sprites/           BIT e M.I.L.E.N.E
│   └── ui/                Logo
├── cenas/                 menu, vitrine, bit e fase_01 a fase_09
├── docs/                  Imagens deste README
└── scripts/
    ├── bit.gd             O personagem
    ├── progresso_portas.gd  Portas aprendidas e salas concluídas (autoload)
    ├── cenario/           Sala isométrica, caixas, terminais, registros, Núcleo
    ├── fases/             fase.gd (base das salas 05 a 09) e um script por sala
    ├── logica/            Portas lógicas, fios, alavancas, placas, grades, pontes, holofotes
    ├── ui/                Menu, diálogos, HUD e painel do circuito
    ├── visual/            Paleta, contas isométricas e símbolos das portas
    └── vitrine/           Vitrine das portas
```

Todo o código é em **GDScript**, com nomes e comentários em português.

## Ficha técnica

| | |
|---|---|
| **Gênero** | Puzzle-aventura |
| **Plataforma** | PC |
| **Jogadores** | 1 |
| **Classificação** | Livre |
| **Público** | 12 a 99 anos, estudantes e fãs de puzzle |
| **Visual** | Pixel art isométrico |
| **Motor** | Godot 4.7 (GDScript) |
| **Idioma** | Português (BR) |

**Inspirações:** Portal 2 (salas de teste em sequência), Turing Complete (foco em circuitos),
Zelda (uma recompensa nova por sala) e os circuitos de redstone do Minecraft.

## Equipe

- André Chagas Lima
- Davi Greco Resende Freitas
- Lucas Eduardo Bernardes de Paula
- Messias Feres Curi Melo

## Créditos

- Fonte [Silkscreen](https://github.com/googlefonts/silkscreen), de The Silkscreen Project
  Authors, sob a SIL Open Font License 1.1 (`assets/fontes/OFL.txt`).
- Feito com o [Godot Engine](https://godotengine.org).

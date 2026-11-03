class_name Paleta
extends RefCounted
## Cores e fontes do jogo.

const FUNDO := Color("1b1e27")
const SUBSOLO := Color("111219")

const DESLIGADO := Color("3d4250")
const DESLIGADO_ESCURO := Color("2a2e39")
const LIGADO := Color("f47b20")
const LIGADO_ESCURO := Color("9c4a17")
const LUZ := Color("f6b26b")
const AMARELO := Color("f9cf3e")

const CORPO_PORTA := Color("1d2030")
const CORPO_PORTA_ACESA := Color("3a2418")
const DESTAQUE := Color("33261d")

# Chão, paredes e blocos.
const LADRILHO_A := Color("1f2330")
const LADRILHO_B := Color("232836")
const LINHA_CHAO := Color("2a2f3e")
const TAPETE := Color("171a24")
const BORDA_TAPETE := Color("3a3043")
const PAREDE_ESQUERDA := Color("262b39")
const PAREDE_DIREITA := Color("2e3445")
const TOPO_PAREDE := Color("454c60")
const BORDA_CHAO := Color("12141c")
const BLOCO_ESQUERDA := Color("2b3040")
const BLOCO_DIREITA := Color("1f2331")
# Buracos no chão.
const BURACO := Color("050609")
const BURACO_ESQUERDA := Color("12151d")
const BURACO_DIREITA := Color("181b26")
const SOMBRA := Color(0, 0, 0, 0.35)
const PAINEL := Color(0.07, 0.08, 0.11, 0.88)

const METAL := Color("5a6070")
const METAL_ESCURO := Color("3a3f4c")
const TEXTO := Color("8a90a0")
const TEXTO_FORTE := Color("e3e5ec")

## A fonte fica nítida em tamanhos múltiplos de 8.
const FONTE := preload("res://assets/fontes/Silkscreen-Regular.ttf")
const FONTE_NEGRITO := preload("res://assets/fontes/Silkscreen-Bold.ttf")
const TAMANHO_FONTE := 8

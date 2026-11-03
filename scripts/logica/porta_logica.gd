class_name PortaLogica
extends RefCounted
## As 9 portas lógicas do jogo e a regra de cada uma.

## Na mesma ordem das salas.
enum Tipo { NOT, AND, OR, NIMPLY, NOR, XOR, XNOR, IMPLY, NAND }

## O cartão de cada porta, como no one-sheet.
const FICHAS := {
	Tipo.NOT: {
		"sala": 1, "nome_sala": "O Apagão",
		"nome": "NOT", "nome_pt": "NÃO",
		"dica": "Inverta o escuro: 0 vira 1.",
	},
	Tipo.AND: {
		"sala": 2, "nome_sala": "A Ponte Dupla",
		"nome": "AND", "nome_pt": "E",
		"dica": "Ative as duas placas juntas.",
	},
	Tipo.OR: {
		"sala": 3, "nome_sala": "As Rotas",
		"nome": "OR", "nome_pt": "OU",
		"dica": "Qualquer caminho aceso serve.",
	},
	Tipo.NIMPLY: {
		"sala": 4, "nome_sala": "A Trava",
		"nome": "NIMPLY", "nome_pt": "INIBIÇÃO",
		"dica": "A liga, mas B trava.",
	},
	Tipo.NOR: {
		"sala": 5, "nome_sala": "Os Alarmes",
		"nome": "NOR", "nome_pt": "NÃO-OU",
		"dica": "Desligue tudo para passar.",
	},
	Tipo.XOR: {
		"sala": 6, "nome_sala": "Os Opostos",
		"nome": "XOR", "nome_pt": "OU EXCLUSIVO",
		"dica": "Um ou outro, nunca os dois.",
	},
	Tipo.XNOR: {
		"sala": 7, "nome_sala": "Os Espelhos",
		"nome": "XNOR", "nome_pt": "COINCIDÊNCIA",
		"dica": "Iguale os dois lados.",
	},
	Tipo.IMPLY: {
		"sala": 8, "nome_sala": "A Encruzilhada",
		"nome": "IMPLY", "nome_pt": "SE-ENTÃO",
		"dica": "Se isto, então aquilo.",
	},
	Tipo.NAND: {
		"sala": 9, "nome_sala": "A Forja",
		"nome": "NAND", "nome_pt": "NÃO-E",
		"dica": "Porta universal: cria as outras.",
	},
}


## Calcula a saída da porta. A é a primeira entrada e B, a segunda.
static func avaliar(tipo: Tipo, entradas: Array[bool]) -> bool:
	var a := entradas[0]
	var b := entradas[1] if entradas.size() > 1 else false
	match tipo:
		Tipo.NOT:
			return not a
		Tipo.AND:
			return a and b
		Tipo.OR:
			return a or b
		Tipo.NAND:
			return not (a and b)
		Tipo.NOR:
			return not (a or b)
		Tipo.XOR:
			return a != b
		Tipo.XNOR:
			return a == b
		Tipo.IMPLY:
			return not a or b
		Tipo.NIMPLY:
			return a and not b
	return false


## A NOT tem 1 entrada; as outras portas têm 2.
static func quantas_entradas(tipo: Tipo) -> int:
	return 1 if tipo == Tipo.NOT else 2


## As saídas da tabela-verdade, de cima para baixo: entradas 0 e 1 na NOT;
## 00, 01, 10 e 11 nas outras.
static func tabela_verdade(tipo: Tipo) -> Array[bool]:
	var n := quantas_entradas(tipo)
	var tabela: Array[bool] = []
	for linha in range(1 << n):
		var entradas: Array[bool] = []
		for bit in range(n - 1, -1, -1):
			entradas.append(((linha >> bit) & 1) == 1)
		tabela.append(avaliar(tipo, entradas))
	return tabela


static func ficha(tipo: Tipo) -> Dictionary:
	return FICHAS[tipo]


static func nome(tipo: Tipo) -> String:
	return FICHAS[tipo]["nome"]

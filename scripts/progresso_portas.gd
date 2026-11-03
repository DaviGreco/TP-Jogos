extends Node
## Guarda as portas lógicas que o BIT já aprendeu. Elas ficam salvas no
## computador e voltam quando o jogo abre de novo.

const ARQUIVO := "user://progresso.cfg"

var _liberadas: Array[PortaLogica.Tipo] = []


func _ready() -> void:
	_carregar()


func liberar(tipo: PortaLogica.Tipo) -> void:
	if tipo in _liberadas:
		return
	_liberadas.append(tipo)
	_liberadas.sort()
	_salvar()


func esta_liberada(tipo: PortaLogica.Tipo) -> bool:
	return tipo in _liberadas


func liberadas() -> Array[PortaLogica.Tipo]:
	return _liberadas.duplicate()


func _salvar() -> void:
	var config := ConfigFile.new()
	# Salva o nome de cada porta ("NOT", "AND"...).
	config.set_value("portas", "aprendidas", _liberadas.map(func(tipo: PortaLogica.Tipo) -> String: return PortaLogica.Tipo.keys()[tipo]))
	config.save(ARQUIVO)


func _carregar() -> void:
	var config := ConfigFile.new()
	if config.load(ARQUIVO) != OK:
		return
	for nome: String in config.get_value("portas", "aprendidas", []):
		var tipo: int = PortaLogica.Tipo.keys().find(nome)
		if tipo >= 0 and tipo not in _liberadas:
			_liberadas.append(tipo)
	_liberadas.sort()

extends Node
## Guarda as portas lógicas que o BIT já aprendeu nesta partida. Nada fica
## salvo no computador: voltar ao menu começa uma partida nova, sem portas.

var _liberadas: Array[PortaLogica.Tipo] = []


func liberar(tipo: PortaLogica.Tipo) -> void:
	if tipo in _liberadas:
		return
	_liberadas.append(tipo)
	_liberadas.sort()


func esta_liberada(tipo: PortaLogica.Tipo) -> bool:
	return tipo in _liberadas


func liberadas() -> Array[PortaLogica.Tipo]:
	return _liberadas.duplicate()


## Esquece todas as portas aprendidas.
func reiniciar() -> void:
	_liberadas.clear()

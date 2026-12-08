extends Node
## As portas são da partida em curso. As salas concluídas ficam no disco.

const ARQUIVO := "user://progresso.cfg"
var ultima_concluida := 0
var _proxima := 1

var _liberadas: Array[PortaLogica.Tipo] = []


func _ready() -> void:
	var config := ConfigFile.new()
	var erro := config.load(ARQUIVO)
	if erro == ERR_FILE_NOT_FOUND:
		return
	if erro != OK:
		push_warning("Falha ao ler progresso: " + error_string(erro))
		return
	var ultima = config.get_value("fases", "ultima_concluida", 0)
	var proxima = config.get_value("fases", "proxima", 1)
	if ultima is int and proxima is int:
		ultima_concluida = clampi(ultima, 0, PortaLogica.FICHAS.size())
		_proxima = clampi(proxima, 1, ultima_concluida + 1)


func caminho_fase(numero: int) -> String:
	return "res://cenas/fase_%02d.tscn" % numero


func fase_para_jogar() -> int:
	return _proxima if ResourceLoader.exists(caminho_fase(_proxima)) else 1


func concluir_fase(numero: int) -> void:
	if numero != fase_para_jogar() and numero <= ultima_concluida:
		return
	_proxima = numero + 1
	ultima_concluida = maxi(ultima_concluida, numero)
	var config := ConfigFile.new()
	config.set_value("fases", "ultima_concluida", ultima_concluida)
	config.set_value("fases", "proxima", _proxima)
	var erro := config.save(ARQUIVO)
	if erro != OK:
		push_warning("Falha ao salvar progresso: " + error_string(erro))


func liberar(tipo: PortaLogica.Tipo) -> void:
	if tipo in _liberadas:
		return
	_liberadas.append(tipo)
	_liberadas.sort()


func esta_liberada(tipo: PortaLogica.Tipo) -> bool:
	return tipo in _liberadas


## Esquece uma porta. A Sala 09 usa isto para a NAND sempre reaparecer.
func esquecer(tipo: PortaLogica.Tipo) -> void:
	_liberadas.erase(tipo)


func liberadas() -> Array[PortaLogica.Tipo]:
	return _liberadas.duplicate()


## Esquece todas as portas aprendidas.
func reiniciar() -> void:
	_liberadas.clear()

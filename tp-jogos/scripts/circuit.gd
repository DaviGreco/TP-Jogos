class_name NotCircuit
extends Node
## Estado lógico separado da apresentação, reutilizável por outras fases.

signal gate_installed
signal test_rejected
signal test_started
signal test_finished(output: int)

var installed := false
var running := false
var solved := false
var output_bit := -1 # -1 representa ausência de resultado, e não bit 0.


static func invert(input_bit: int) -> int:
	assert(input_bit == 0 or input_bit == 1, "Uma entrada digital deve ser 0 ou 1.")
	return 1 - input_bit


func install() -> void:
	if installed:
		return
	installed = true
	gate_installed.emit()


func test_circuit() -> bool:
	if not installed:
		test_rejected.emit()
		return false
	if running or solved:
		return false
	running = true
	test_started.emit()
	return true


func finish_test() -> void:
	if not running:
		return
	output_bit = invert(0)
	running = false
	solved = output_bit == 1
	test_finished.emit(output_bit)

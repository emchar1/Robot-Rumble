extends Resource
class_name Stat

# PROPERTIES

var pwr: int
var def: int
var spd: int


# FUNCTIONS

func _init(_pwr: int = 1, _def: int = 1, _spd: int = 1) -> void:
	pwr = _pwr
	def = _def
	spd = _spd

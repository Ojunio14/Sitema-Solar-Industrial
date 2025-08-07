
extends Resource

class_name PlanetNoise

# --- CAMADA DE CONTINENTES ---
var _continent_noise : FastNoiseLite
@export var continent_noise : FastNoiseLite :
	set(value):
		set_noise_map(value)
	get:
		return _continent_noise

func set_noise_map(value):
	_continent_noise = value
	emit_signal("changed")
	if _continent_noise != null and not _continent_noise.is_connected("changed", Callable(self,"on_data_changed")):
			_continent_noise.connect("changed", Callable(self,"on_data_changed"))



var _noise_frequency: float
@export var noise_frequency: float = 100.0 :

	set(value):
		set_noise_frequency(value)
	get:
		return _noise_frequency

func set_noise_frequency(value):
	_noise_frequency = value
	emit_signal("changed")

#quanto mas baixo for mas terra aparece, quanto mas auto for mas os oceanos irao subir
var _water_level: float
@export_range(-1.0,1.0) var water_level: float = -0.2:
	set(value):
		set_water_level(value)
	get:
		return _water_level

func set_water_level(value):
	_water_level = water_level
	emit_signal("changed")


# Altura base dos continentes
var _continent_height: float
@export_range(0.0, 25.0) var continent_height: float = 5.0 :

	set(value):
		set_continent_height(value)
	get:
		return _continent_height

func set_continent_height(value):
	_continent_height = value
	emit_signal("changed")

var _coast_width: float
@export_range(0.0, 0.5) var coast_width: float = 0.15:
	set(value):
		set_coast_width(value)
	get:
		return _coast_width

func set_coast_width(value):
	_coast_width = value
	emit_signal("changed")

var _amplitude : float
@export var amplitude : float = 1 :
	set(value):
		set_amplitude(value)
	get:
		return _amplitude

func set_amplitude(value):
	_amplitude = value
	emit_signal("changed")


var _min_height : float
@export var min_height : float = 0 :
	set(value):
		set_min_height(value)
	get:
		return _min_height
		
func set_min_height(value):
	_min_height = value
	emit_signal("changed")


var _use_first_layer_as_mask : bool
@export var use_first_layer_as_mask : bool = false :
	set(value):
		set_first_layer_as_mask(value)
	get:
		return _use_first_layer_as_mask

func set_first_layer_as_mask(value):
	_use_first_layer_as_mask = value
	emit_signal("changed")

func on_data_changed():
	emit_signal("changed")
#var _noise_map : FastNoiseLite
#
#@export var noise_map : FastNoiseLite : 
	#set(value):
		#_noise_map = value
#
		##noise_map = val
		#emit_signal("changed")
		##if _noise_map != null and not _noise_map.is_connected("changed", self, "on_data_changed"):
			##_noise_map.connect("changed", self, "on_data_changed")
		#
	#get:
		#return _noise_map


#@export var amplitude : float = 1.0 #setget set_amplitude
#@export var min_height : float = 0.0 setget set_min_height
#@export var use_first_layer_as_mask : bool = false setget set_first_layer_as_mask

#func set_first_layer_as_mask(val):
	#use_first_layer_as_mask = val
	#emit_signal("changed")
	
#func set_min_height(val):
	#min_height = val
	#emit_signal("changed")
	
#func set_amplitude(val):
	#amplitude = val
	#emit_signal("changed")

#func set_noise_map(val):
	#noise_map = val
	#emit_signal("changed")
	#if noise_map != null and not noise_map.is_connected("changed", self, "on_data_changed"):
		#noise_map.connect("changed", self, "on_data_changed")
		
#func on_data_changed():
	#emit_signal("changed")

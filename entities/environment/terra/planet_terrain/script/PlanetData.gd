#@tool
extends Resource
class_name  PlanetData
#signal changed
@export_group("Configuração")
#=======================================
# --- CONFIGURAÇÃO BÁSICA ---
var _radius : float
@export var radius : float = 1.0 :
	set(value):
		set_radius(value)
	get:
		return _radius 

var _rosolution : int
@export var resolution : int = 1 : 
	set(value):
		set_resolution(value)
	get:
		return _rosolution

@export_group("Noise")
@export var continent_noise : FastNoiseLite


@export var continent_threshold : float
# Enum simplificado apenas para o nosso objetivo atual
enum Biome {
	OCEANO,
	CONTINENTE,
	CONTINENTE_Pra
}

func set_radius(value):
	_radius = value
	emit_signal("changed")

func set_resolution(value):
	_rosolution = value
	emit_signal("changed")


func on_data_changed():
	emit_signal("changed")


func get_biome_at_point(point_on_sphere: Vector3) -> Biome:
	# --- CAMADA 1: TERRA OU OCEANO? (BASEADO NA IMAGEM) ---

	#var noise_value = (continent_noise.get_noise_3dv(point_on_sphere) + 1) / 2
	var noise_value = continent_noise.get_noise_3dv(point_on_sphere) * 100.0

	# 5. A decisão final e única:
	if noise_value < continent_threshold:
		# Se o pixel for mais escuro que o nosso limiar, é oceano.
		return Biome.OCEANO
	else:
		
		return Biome.CONTINENTE



# Dicionário de cores para nossa visualização simples
var biome_colors = {
	Biome.OCEANO: Color.DARK_BLUE,
	Biome.CONTINENTE: Color.DARK_OLIVE_GREEN,
	Biome.CONTINENTE_Pra : Color.YELLOW
}

func calculate_point_data(point_on_sphere: Vector3) -> Dictionary:
	# 1. Descobrir qual é o bioma para este ponto.
	var biome_id: Biome = get_biome_at_point(point_on_sphere)
	
	# 2. Pegar a cor correspondente para esse bioma.
	var final_color = biome_colors.get(biome_id, Color.MAGENTA) # Usamos Magenta para erros.
	
	# 3. Manter a esfera perfeita, sem deformação de relevo por enquanto.
	var final_position = point_on_sphere * radius
	
	return {
		"position": final_position,
		"color": final_color
	}

# OceanSphereFace.gd (Versão Corrigida e Completa)
extends MeshInstance3D
class_name OceanSphereFace

# --- Variáveis de Configuração ---
@export var normal : Vector3
# NOVO: Precisamos da referência aos dados do planeta
@export var planet_data: PlanetData


# NOVO: A função _ready() é chamada automaticamente quando o nó entra na cena
func _ready():
	# Verificamos se o planet_data foi atribuído no inspetor
	if planet_data:
		# Chamamos a função para gerar a malha
		regenerate_mesh()
	else:
		print("ERRO na face do oceano ", normal, ": PlanetData não foi definido!")


func regenerate_mesh():
	# O nível do mar será o raio base do planeta.
	# Adicionamos um valor minúsculo (0.1) para evitar que a malha do oceano
	# fique exatamente no mesmo lugar que a do terreno, o que causa problemas visuais (Z-fighting).
	var sea_level_radius = 410 + 1.0

	var resolution: int = planet_data.resolution
	
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var axisA := Vector3(normal.y, normal.z, normal.x)
	var axisB : Vector3 = normal.cross(axisA)

	for y in range(resolution):
		for x in range(resolution):
			var percent := Vector2(x,y) / (resolution-1.0)
			var point_on_unit_cube := normal + (percent.x - 0.5) * 2.0 * axisA + (percent.y - 0.5) * 2.0 * axisB
			var point_on_sphere := point_on_unit_cube.normalized()
			
			var final_position = point_on_sphere * sea_level_radius

			st.set_uv(percent)
			st.add_vertex(final_position)
	
	
	for y_idx in range(resolution - 1):
		for x_idx in range(resolution - 1):
			var i = y_idx * resolution + x_idx
			st.add_index(i); st.add_index(i + 1); st.add_index(i + resolution)
			st.add_index(i + 1); st.add_index(i + resolution + 1); st.add_index(i + resolution)
	
	st.generate_normals()
	self.mesh = st.commit()

#@tool
extends MeshInstance3D
class_name PlanetMeshFace


##vai mostra qual face que queremos renderizar e espicificar qual direçao que ela estar apontando
@export var normal : Vector3 


##Esta é a função principal que constrói a malha.
##Ela recebe um objeto planet_data, que provavelmente contém informações como a resolução da malha,
## o raio do planeta e talvez dados sobre ruído para gerar montanhas e vales.
func regenerate_mesh(planet_data : PlanetData):
	#----------Etapa A----------
	#Essa etapa vai ser a inicializaçao dos Arrays.
	#---------------------------
	#O código primeiro inicializa esses arrays e depois os redimensiona com base na resolution (resolução),
	#para pré-alocar a memória necessária.

	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	##vai receber a resoluçao da malha
	var resolution  : int = planet_data.resolution
	
	##As posiçoes 3d de cada vertice
	var vertex_array := PackedVector3Array()
	
	##Define como os vértices se conectam para formar triângulos.
	var index_array := PackedInt32Array()
	
	## Coordenadas 2D para mapeamento de texturas.
	var uv_array := PackedVector2Array()
	
	## A direção para a qual cada vértice aponta, usado para o cálculo de 
	var normal_array := PackedVector3Array()
	
	var color_array := PackedColorArray()
	
	
	
	#vai limpa todos os dados dos arrays
	#arrays.clear()
	vertex_array.clear()
	uv_array.clear()
	normal_array.clear()
	index_array.clear()
	color_array.clear()
	
	var num_vertices : int = resolution * resolution
	var num_indices : int = (resolution-1) * (resolution-1) * 6
	
	normal_array.resize(num_vertices)
	uv_array.resize(num_vertices)
	vertex_array.resize(num_vertices)
	index_array.resize(num_indices)
	color_array.resize(num_vertices)

	
	#=============================================
	#----------Etapa B----------
	#geração dos vértices
	#---------------------------

	var tri_index : int = 0
	
	#axisA e axisB: Esses dois vetores criam um "plano" 2D no espaço 3D que é perpendicular à normal da face,
	#Juntos, axisA e axisB formam a base para desenhar a grade da nossa face.
	
	##axisA é uma permutação simples dos componentes da normal.
	var axisA := Vector3(normal.y, normal.z, normal.x)
	##axisB é o produto vetorial (cross product) entre a normal e axisA, garantindo que os três vetores sejam perpendiculares entre si.
	var axisB : Vector3 = normal.cross(axisA)
	
	#Loops for y e for x: Iteram sobre uma grade 2D com a resolution definida.
	for y in range(resolution):
		for x in range(resolution):
			var i : int = x + y * resolution
			var percent := Vector2(x,y) / (resolution-1)
			#pointOnUnitCube: Esta linha calcula a posição de um ponto na superfície de um cubo de tamanho 2x2x2.
			#Ele começa no vetor normal (que aponta para o centro da face do cubo) 
			#e se move ao longo dos eixos axisA e axisB com base no percent.
			var pointOnUnitCube : Vector3 = normal + (percent.x-0.5) * 2.0 * axisA + (percent.y-0.5) * 2.0 * axisB
			
			#pointOnUnitSphere: Ao chamar .normalized() em um vetor, você mantém sua direção, mas ajusta seu comprimento para 1.
			#Isso efetivamente projeta o ponto da superfície do cubo para a superfície de uma esfera de raio 1.
			#É assim que a face plana se torna curva.
			var pointOnUnitSphere := pointOnUnitCube.normalized() 
			
			#pointOnPlanet: Este ponto na esfera unitária é então passado para uma função (provavelmente no script PlanetData)
			#que aplica o raio final do planeta e qualquer deformação (como montanhas e oceanos gerados por ruído).
			#O resultado é a posição final do vértice, que é armazenada em vertex_array.
			#var pointOnPlanet := planet_data.point_on_planet(pointOnUnitSphere)
			
			var poit_data : Dictionary = planet_data.calculate_point_data(pointOnUnitSphere)
			#var pointOnPlanet := planet_data.point_on_planet_1(pointOnUnitSphere)
			#var biome_data := planet_data.get_biome_data(pointOnUnitSphere)
			# O resultado é a posição final do vértice, que é armazenada em vertex_array.
			vertex_array[i] = poit_data.position#pointOnPlanet
			#var plate_color  = planet_data.get_continent_color(pointOnUnitSphere)
			color_array[i] = poit_data.color
	#----------Etapa C----------
	#Conexão dos Vértices
	#---------------------------
	#Depois de criar os vértices, precisamos dizer ao Godot como conectá-los para formar triângulos.
	#Este código pega cada "quadrado" da grade (formado por 4 vértices) e o divide em dois triângulos.
	#O index_array armazena os índices dos vértices que formam cada triângulo.

			if x != resolution-1 and y != resolution-1:
				index_array[tri_index+2] = i
				index_array[tri_index+1] = i+resolution+1
				index_array[tri_index] = i+resolution
				
				index_array[tri_index+5] = i
				index_array[tri_index+4] = i+1
				index_array[tri_index+3] = i+resolution+1
				tri_index += 6

	
	
	#----------Etapa D----------
	#Cálculo das Normais para Iluminação
	#---------------------------
	#Embora já tenhamos a normal da face, para uma iluminação suave e correta (especialmente após deformar a esfera com ruído),
	#precisamos calcular a normal de cada vértice individualmente.
	

	#esse primeiro loop faz o seguinte:
	#Itera por cada triângulo da malha.
	#Calcula a normal do triângulo usando o produto vetorial (cross) de duas de suas arestas.
	#Adiciona essa normal do triângulo às normais de cada um dos três vértices que o compõem.
	#Após o primeiro loop, cada vértice terá a soma das normais de todas as faces ao seu redor.
	for a in range(0, index_array.size(), 3):
		var b : int = a + 1
		var c : int = a + 2
		var ab : Vector3 = vertex_array[index_array[b]] - vertex_array[index_array[a]]
		var bc : Vector3 = vertex_array[index_array[c]] - vertex_array[index_array[b]]
		var ca : Vector3 = vertex_array[index_array[a]] - vertex_array[index_array[c]]
		var cross_ab_bc : Vector3 = ab.cross(bc) * -1.0
		var cross_bc_ca : Vector3 = bc.cross(ca) * -1.0
		var cross_ca_ab : Vector3 = ca.cross(ab) * -1.0
		normal_array[index_array[a]] += cross_ab_bc + cross_bc_ca + cross_ca_ab
		normal_array[index_array[b]] += cross_ab_bc + cross_bc_ca + cross_ca_ab
		normal_array[index_array[c]] += cross_ab_bc + cross_bc_ca + cross_ca_ab
	
	#O segundo loop simplesmente normaliza (normalized()) cada um desses vetores para garantir que tenham comprimento 1,
	#finalizando o cálculo das normais suavizadas.
	for i in range(normal_array.size()):
		normal_array[i] = normal_array[i].normalized()

	
	
	#----------Etapa E----------
	#Atualização da Malha
	#---------------------------
	

	#Aqui, os arrays preenchidos (vertex_array, normal_array, etc.) são atribuídos às suas posições
	#correspondentes no array principal arrays.
	arrays[Mesh.ARRAY_VERTEX] = vertex_array
	arrays[Mesh.ARRAY_NORMAL] = normal_array
	arrays[Mesh.ARRAY_COLOR] = color_array
	arrays[Mesh.ARRAY_TEX_UV] = uv_array
	arrays[Mesh.ARRAY_INDEX] = index_array
	
	
	
	#Em vez de atualizar a malha diretamente, o script usa call_deferred("_update_mesh", arrays).
	#Isso agenda a função _update_mesh para ser executada no próximo quadro ocioso
	call_deferred("_update_mesh", arrays)





func _update_mesh(arrays : Array):
	var _mesh := ArrayMesh.new()
	_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	#var trimesh_collisions = _mesh.create_trimesh_shape()
	#var collisionshape3d : CollisionShape3D = find_child("StaticBody3D").find_child("CollisionShape3D")
	#collisionshape3d.set_shape(trimesh_collisions)
	
	
	self.mesh = _mesh

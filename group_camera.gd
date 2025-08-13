extends Node3D





#Cameras
@onready var camera_orbital: Node3D = $CameraOrbital
@onready var camera_rts: Node3D = $CameraRts


#Planeta
@onready var planet_terrain: Node3D = $"../PlanetTerrain"


#Terrenos Planos
@onready var floor_teste: StaticBody3D = $"../Terrain_Plano_Group/Floor_TesteMesh/Floor_Teste"
@onready var terrain_plano_group: Node3D = $"../Terrain_Plano_Group"


enum CamaraState {Nada,Orbital,Rts}

var CameraStateCurrent : int 

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("OrbitalOut"):
		CameraStateCurrent = CamaraState.Orbital
		pass

func _ready() -> void:
	$CameraOrbital.connect("ChangedCamera",Callable(self,"on_changed_camera"))
	CameraStateCurrent = CamaraState.Orbital




func _process(delta: float) -> void:
	
	match CameraStateCurrent:
		CamaraState.Orbital:
			trasincao_Camera("On_Orbital")
			
		CamaraState.Rts:
			trasincao_Camera("On_Rts")
			
	
	
	
	





func trasincao_Camera(value):
	match value:
		"On_Orbital":
			
			#deligar camera rts
			camera_rts.get_node("InnerGimbal/Camera").current = false
			camera_rts.process_mode = Node.PROCESS_MODE_DISABLED
			
			#desligar Plano Terreno
			terrain_plano_group.visible = false
			
			
			#ligar camera orbital
			camera_orbital.get_node("Camera").current = true
			camera_orbital.process_mode = Node.PROCESS_MODE_INHERIT
			
			#liga visible planeta
			planet_terrain.visible = true
			
		"On_Rts":
			#desligar camera orbital
			camera_orbital.get_node("Camera").current = false
			camera_orbital.process_mode = Node.PROCESS_MODE_DISABLED
			
			#desligar Planeta
			planet_terrain.visible = false
			
			
			
			#ligar camera rts
			camera_rts.get_node("InnerGimbal/Camera").current = true
			camera_rts.process_mode = Node.PROCESS_MODE_INHERIT
			
			
			#liga visible Plano Terreno
			terrain_plano_group.visible = true
			

	
	pass










func on_changed_camera ():
	
	CameraStateCurrent = CamaraState.Rts
	
	
	pass

# Script para ser colocado em qualquer Node3D - Versão Corrigida
extends Node3D

@export var velocidade_rotacao: float = 2.0

# Limites para a inclinação vertical para não virar de cabeça para baixo
# PI/2 (ou 1.57) é 90 graus. Usamos um valor um pouco menor.
@export var inclinacao_maxima: float = 1.5
@export var inclinacao_minima: float = -1.5

# --- NOSSAS VARIÁVEIS DE ÂNGULO TOTAL ---
# Guardam a orientação desejada, sem acumular erros.
var angulo_yaw: float = 0.0   # Rotação total Esquerda/Direita
var angulo_pitch: float = 0.0 # Rotação total Cima/Baixo

func _process(delta: float):
	# 1. Pega os inputs de teclado
	var input_horizontal = Input.get_axis("ui_left", "ui_right") # A/D
	var input_vertical = Input.get_axis("ui_up", "ui_down")     # W/S
	
	# 2. Atualiza os nossos ângulos totais
	# Note que estamos usando += para acumular o ângulo nessas variáveis
	angulo_yaw += -input_horizontal * velocidade_rotacao * delta
	angulo_pitch += input_vertical * velocidade_rotacao * delta
	
	# 3. LIMITA o ângulo vertical (pitch)
	# Esta é a parte crucial para não deixar a câmera virar
	angulo_pitch = clamp(angulo_pitch, inclinacao_minima, inclinacao_maxima)
	
	# 4. CONSTRÓI O QUATERNIÃO DO ZERO
	# Primeiro, criamos um quaternião para a rotação horizontal (em torno do eixo Y)
	var q_yaw = Quaternion(Vector3.UP, angulo_yaw)
	
	# Segundo, criamos um quaternião para a rotação vertical (em torno do eixo X)
	var q_pitch = Quaternion(Vector3.RIGHT, angulo_pitch)
	
	# 5. COMBINA E APLICA
	# A ordem aqui é a mágica! Yaw * Pitch.
	# Isso significa: "Gire para os lados primeiro, e depois incline para cima/baixo".
	self.quaternion = q_yaw * q_pitch

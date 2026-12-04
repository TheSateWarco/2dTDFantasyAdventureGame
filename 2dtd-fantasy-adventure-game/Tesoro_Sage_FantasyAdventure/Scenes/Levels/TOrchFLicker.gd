extends Node2D
## Makes a torch flicker. Drives the PointLight2D's brightness and size
## and the flame shader's glow from one noise value, so they stay in sync.

## Average brightness of the torch light.
@export var base_energy: float = 1.2
## How far the brightness rises and falls around base_energy.
@export var flicker_strength: float = 0.35
## How quickly the flicker changes. Higher values = more nervous flame.
@export var flicker_speed: float = 8.0
## How much the light's size breathes in and out (0.05 = 5 percent).
@export var size_wobble: float = 0.05

@onready var torch_light: PointLight2D = $TorchLight
@onready var flame: Sprite2D = $Flame

var _noise := FastNoiseLite.new()
var _noise_position: float = 0.0
var _base_scale: float = 1.0


func _ready() -> void:
	# A different seed for each torch, so torches don't flicker in unison.
	_noise.seed = randi()
	_noise.frequency = 1.0
	_base_scale = torch_light.texture_scale


func _process(delta: float) -> void:
	# Move along the noise "line" a little more each frame.
	_noise_position += delta * flicker_speed
	var n: float = _noise.get_noise_1d(_noise_position)  # roughly -1.0 to 1.0
	torch_light.energy = base_energy + n * flicker_strength
	torch_light.texture_scale = _base_scale * (1.0 + n * size_wobble)
	# Send the same value, remapped to 0.0 to 1.0, to the flame shader.
	var glow: float = clampf((n + 1.0) * 0.5, 0.0, 1.0)
	var flame_material := flame.material as ShaderMaterial
	if flame_material:
		flame_material.set_shader_parameter("flicker", glow)

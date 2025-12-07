extends Node2D ##Sprite2D

var neighbors : Array

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	queue_redraw()

var pressure = 0.0

func _draw() -> void:
	var screen_position = (500.0 / 0.05) * position
	var screen_radius = (500.0 / 0.05) * radius
	
	draw_circle(screen_position, screen_radius, Color.RED)
	draw_circle(screen_position, screen_radius + 1, Color.BLUE, false, 3.0)
	
	#draw_rect(Rect2(screen_position, Vector2(2 * screen_radius, 2 * screen_radius)), Color.BLUE)
	#draw_rect(Rect2(position, position + radius), Color.BLUE, false, 3.0)
	
func mass() -> float:
	# we have quadrat particle with side, which is equal to radius
	return 0.00625 #pow(radius, 3) * 1000
	
var radius = 0.001
var density = 1000# / (PI * pow(0.01 * radius, 2))
	
func distance_to(particle) -> float:
	return sqrt(distance_squared_to(particle))
	
func distance_squared_to(particle) -> float:
	#return distance_to(particle) * distance_to(particle)
	return pow(position.x - particle.position.x, 2) + pow(position.y - particle.position.y, 2) 
			# consideration of particles radiuses, they are also in quadrat
			#- pow(particle.radius, 2) - pow(radius, 2)
			#)

var velocity = Vector2(0.0, 0.0)
var forces = Vector2(0.0, 0.0)

var start_position_debug = Vector2(0, 0)

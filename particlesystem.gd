extends Node

@export var particle_scene: PackedScene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var position  = Vector2(0.005, 0.005)
	
	for i in 210:
		var particle = particle_scene.instantiate()
		particle.set_position(position)
		particle.start_position_debug = position
		position.x += 0.0025
		if (i + 1) % 15 == 0:
			position = position * Vector2(0, 1) + Vector2(0.005, 0.0025) 
		add_child(particle)

var count_sec = 0

# Called every frame. 'delta' is the elapsed time since the previous frame.


func _process(delta: float) -> void:
	#return
	# Search neighbors is implemented as separate procedure
	for particle in get_children():
		particle.neighbors = neighbors(particle)
		
	# Calculating density and pressure
	for particle in get_children():
		particle.density = particle.mass() * kernel(0.0)
		for i in particle.neighbors:
			particle.density +=  i.mass() * kernel(particle.distance_squared_to(i))
	
		particle.pressure = 2000.0 * (pow(particle.density / 1000.0, 7.0) - 1.0)
		
		#print(count_sec, " : ", particle.density, " ", particle.pressure, " ")
		
	var maximal_velocity = 0.0
	var maximal_acceleration = 0.0
	for particle in get_children():
		if particle.velocity.length() > maximal_velocity: maximal_velocity = particle.velocity.length()
		if particle.forces.length() / particle.mass() > maximal_acceleration: maximal_acceleration = particle.forces.length() / particle.mass()
	
	var time1 = 0.0
		
	## Calculating pressure, viscosity  forces
	for particle in get_children():
		
		var pressure_force = Vector2(0.0, 0.0)
		
		for i in particle.neighbors:
			pressure_force -=  (i.mass() * (particle.pressure / 
					pow(particle.density, 2) + i.pressure / pow(i.density, 2)
					) * gradient(particle, i))
			
		particle.forces =  pressure_force + Vector2(0.0, 9000.81) * particle.mass()
		
	#  - visc_force
		
	#print(count_sec, " : ", particle.density, " ", pressure_force, " ", viscosity_force,
	#		" ", Vector2(0, 9.81) * particle.mass(),
	#		" actual_position: ", particle.position,
	#		" start_position: ", particle.start_position_debug)
	
		if maximal_velocity == 0 or maximal_acceleration == 0:
			time1 = 0.00001
		else:
			time1 = 0.1 * min(smoothed_radius / maximal_velocity, sqrt(smoothed_radius / maximal_acceleration))
		
		particle.velocity += time1 * particle.forces / particle.mass()
		particle.velocity *= 0.985
		
	# Calculating new position	
	for particle in get_children():	
		particle.position += time1 * particle.velocity
		#print(count_sec, " ", particle.position, " ", particle.start_position_debug)
		#particle = boundary(particle)	
		
	count_sec += time1
	print(count_sec, " ", time1, " ", pow(0.1, time1 / 0.001), " ", time1 / 0.001 )
		
var smoothed_radius = 0.0025 * 2.5
	
func gradient(particle, i):
	var value = (-30.0 / (PI * pow(smoothed_radius, 5)) * 
			 pow(smoothed_radius - particle.distance_to(i), 2)) 
	return value * (particle.position - i.position) / particle.distance_to(i)
		
func neighbors(particle) -> Array:
	var neighbors = []
	for i in get_children():
		if i.name == particle.name:
			continue
		if  particle.position.distance_to(i.position) < smoothed_radius:
			neighbors.append(i)
	return neighbors

func kernel(squared_distance) -> float:
	return 4 / (PI * pow(smoothed_radius, 8.0)) * pow(
			(pow(smoothed_radius, 2.0) - squared_distance),
			3)
			
func debrun(distance) -> float:
	return 15 / (PI * pow(smoothed_radius, 6.0)) * pow(smoothed_radius - distance, 3)
	#return -24.0 / (PI * pow(smoothed_radius, 8)) * distance * pow(
	#		(pow(smoothed_radius, 2.0) - pow(distance, 2)), 2)
func second_laplasian(distance) -> float:
	return 45 / (PI * pow(smoothed_radius, 6.0)) * (smoothed_radius - distance)

func boundary(particle):
	# Enforce boundary conditions
	if particle.position.y > 0.0375:
		particle.velocity.y = 0.0
	#if particle.position.y < 0.0 or particle.position.y > 0.045:
	#	particle.velocity.y *= -0.5
			
	#particle.position.x = max(0.0, min(particle.position.x, 0.045))
	#particle.position.y = max(0.0, min(particle.position.y, 0.045))

			
	return particle
	
func collision(particle):
	for i in particle.neighbors:
		var dx = abs(particle.position.x - i.position.x) - (particle.radius + i.radius)
		if dx < 0:
			if particle.velocity.x < 0:
				particle.position.x -= dx
			if particle.velocity.x > 0:
				particle.position.x += dx
				
		var dy = abs(particle.position.y - i.position.y) - (particle.radius + i.radius)
		if dy < 0:
			if particle.velocity.y < 0:
				particle.position.y += dy
			if particle.velocity.y > 0:
				particle.position.y -= dy
			
	return particle

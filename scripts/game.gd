extends Node3D

const LANE_X := [-2.2, 0.0, 2.2]
const TILE_LENGTH := 18.0
const START_Z := -9.0
const MAX_TILES := 9

var player: Node3D
var camera: Camera3D
var hud: Label
var message: Label
var restart_button: Button
var world_root: Node3D
var player_z := 0.0
var player_y := 0.0
var vertical_velocity := 0.0
var lane := 1
var target_lane := 1
var speed := 10.0
var distance := 0.0
var coins := 0
var score := 0
var jumping := false
var sliding_time := 0.0
var alive := true
var started := false
var spawn_index := 0
var tiles: Array[Node3D] = []
var hazards: Array[Dictionary] = []
var pickups: Array[Dictionary] = []
var swipe_start := Vector2.ZERO
var touch_active := false

var mat_path: StandardMaterial3D
var mat_edge: StandardMaterial3D
var mat_player: StandardMaterial3D
var mat_obstacle: StandardMaterial3D
var mat_coin: StandardMaterial3D
var mat_leaf: StandardMaterial3D
var mat_gold: StandardMaterial3D

func _ready() -> void:
	_create_materials()
	_create_world()
	_create_player()
	_create_camera()
	_create_hud()
	_reset_run()
	set_process(true)

func _create_materials() -> void:
	mat_path = _material(Color(0.25, 0.20, 0.13), 0.9)
	mat_edge = _material(Color(0.12, 0.28, 0.16), 0.9)
	mat_player = _material(Color(0.95, 0.47, 0.16), 0.45)
	mat_obstacle = _material(Color(0.42, 0.22, 0.12), 0.9)
	mat_coin = _material(Color(1.0, 0.76, 0.12), 0.25, 0.7)
	mat_leaf = _material(Color(0.08, 0.24, 0.12), 0.95)
	mat_gold = _material(Color(0.95, 0.62, 0.08), 0.35, 0.4)

func _material(color: Color, roughness: float, emission: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	if emission > 0.0:
		m.emission_enabled = true
		m.emission = color * emission
	return m

func _create_world() -> void:
	world_root = Node3D.new()
	world_root.name = "GeneratedWorld"
	add_child(world_root)

	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.58, 0.68, 0.52)
	environment.ambient_light_energy = 0.8
	env.environment = environment
	add_child(env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.15
	add_child(sun)

	# Decorative jungle silhouettes keep the MVP asset-free.
	for side in [-1.0, 1.0]:
		for i in range(14):
			var trunk := MeshInstance3D.new()
			var cylinder := CylinderMesh.new()
			cylinder.top_radius = 0.22
			cylinder.bottom_radius = 0.34
			cylinder.height = 3.8
			trunk.mesh = cylinder
			trunk.material_override = _material(Color(0.24, 0.15, 0.09), 1.0)
			trunk.position = Vector3(side * (5.5 + randf() * 2.0), 1.9, -float(i) * 8.0 - 5.0)
			world_root.add_child(trunk)
			var crown := MeshInstance3D.new()
			var sphere := SphereMesh.new()
			sphere.radius = 1.5
			sphere.height = 2.3
			crown.mesh = sphere
			crown.material_override = mat_leaf
			crown.position = trunk.position + Vector3(0, 2.4, 0)
			world_root.add_child(crown)

func _create_player() -> void:
	player = Node3D.new()
	player.name = "Runner"
	add_child(player)
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.48
	capsule.height = 1.8
	body.mesh = capsule
	body.material_override = mat_player
	body.position.y = 0.95
	player.add_child(body)

	var head := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.34
	sphere.height = 0.68
	head.mesh = sphere
	head.material_override = _material(Color(0.72, 0.43, 0.25), 0.6)
	head.position = Vector3(0, 1.95, 0)
	player.add_child(head)

func _create_camera() -> void:
	camera = Camera3D.new()
	camera.current = true
	camera.fov = 70.0
	add_child(camera)

func _create_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := ColorRect.new()
	panel.color = Color(0.02, 0.06, 0.04, 0.48)
	panel.position = Vector2(18, 18)
	panel.size = Vector2(340, 94)
	layer.add_child(panel)

	hud = Label.new()
	hud.position = Vector2(32, 25)
	hud.add_theme_font_size_override("font_size", 24)
	hud.add_theme_color_override("font_color", Color(1.0, 0.95, 0.78))
	layer.add_child(hud)

	message = Label.new()
	message.anchor_left = 0.15
	message.anchor_top = 0.36
	message.anchor_right = 0.85
	message.anchor_bottom = 0.62
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message.add_theme_font_size_override("font_size", 30)
	message.add_theme_color_override("font_color", Color(1.0, 0.94, 0.72))
	layer.add_child(message)

	restart_button = Button.new()
	restart_button.text = "PLAY AGAIN"
	restart_button.position = Vector2(0, 0)
	restart_button.anchor_left = 0.5
	restart_button.anchor_top = 0.68
	restart_button.anchor_right = 0.5
	restart_button.anchor_bottom = 0.68
	restart_button.offset_left = -100
	restart_button.offset_right = 100
	restart_button.offset_top = 0
	restart_button.offset_bottom = 54
	restart_button.add_theme_font_size_override("font_size", 22)
	restart_button.pressed.connect(_reset_run)
	layer.add_child(restart_button)

func _reset_run() -> void:
	for node in tiles:
		if is_instance_valid(node):
			node.queue_free()
	for item in hazards:
		if is_instance_valid(item["node"]):
			item["node"].queue_free()
	for item in pickups:
		if is_instance_valid(item["node"]):
			item["node"].queue_free()
	tiles.clear()
	hazards.clear()
	pickups.clear()
	player_z = 0.0
	player_y = 0.0
	vertical_velocity = 0.0
	lane = 1
	target_lane = 1
	speed = 10.0
	distance = 0.0
	coins = 0
	score = 0
	jumping = false
	sliding_time = 0.0
	alive = true
	started = true
	spawn_index = 0
	player.position = Vector3(0, 0, 0)
	message.text = ""
	restart_button.visible = false
	for i in range(MAX_TILES):
		_spawn_tile()
	_update_hud()

func _process(delta: float) -> void:
	if not alive:
		_update_camera(delta)
		return

	if started:
		speed = min(18.0, 10.0 + distance * 0.012)
		player_z -= speed * delta
		distance += speed * delta
		score = int(distance * 2.0) + coins * 10
		player.position.x = lerp(player.position.x, LANE_X[target_lane], min(1.0, delta * 12.0))
		player.position.y = player_y
		player.position.z = player_z

		if jumping:
			player_y += vertical_velocity * delta
			vertical_velocity -= 22.0 * delta
			if player_y <= 0.0:
				player_y = 0.0
				vertical_velocity = 0.0
				jumping = false

		if sliding_time > 0.0:
			sliding_time -= delta
			player.scale.y = 0.48
		else:
			player.scale.y = lerp(player.scale.y, 1.0, delta * 12.0)

		_check_collisions()
		_update_world()
		_update_hud()

	_update_camera(delta)

func _update_camera(delta: float) -> void:
	var desired := Vector3(player.position.x * 0.22, 5.0 + player_y * 0.2, player_z + 8.5)
	camera.position = camera.position.lerp(desired, min(1.0, delta * 5.0))
	camera.look_at(Vector3(player.position.x * 0.35, 1.0 + player_y * 0.35, player_z - 5.0), Vector3.UP)

func _spawn_tile() -> void:
	var center_z := START_Z - float(spawn_index) * TILE_LENGTH
	var tile := Node3D.new()
	tile.position.z = center_z
	world_root.add_child(tile)
	tiles.append(tile)

	var floor_mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(7.4, 0.35, TILE_LENGTH + 0.2)
	floor_mesh.mesh = box
	floor_mesh.material_override = mat_path
	floor_mesh.position.y = -0.22
	tile.add_child(floor_mesh)

	for side in [-1.0, 1.0]:
		var border := MeshInstance3D.new()
		var border_mesh := BoxMesh.new()
		border_mesh.size = Vector3(0.22, 0.45, TILE_LENGTH)
		border.mesh = border_mesh
		border.material_override = mat_gold
		border.position = Vector3(side * 3.72, 0.0, 0.0)
		tile.add_child(border)

	# A simple original obstacle pattern: some segments are open, others contain a hazard.
	if spawn_index > 1 and spawn_index % 2 == 0:
		var hazard_lane := randi_range(0, 2)
		var hazard_z := center_z - randf_range(2.0, TILE_LENGTH - 3.0)
		var kind := ["jump", "slide", "block"][randi_range(0, 2)]
		_add_hazard(hazard_lane, hazard_z, kind)

	if spawn_index > 0:
		var coin_lane := randi_range(0, 2)
		var coin_start := center_z - randf_range(3.0, 8.0)
		for j in range(4):
			_add_coin(coin_lane, coin_start - float(j) * 1.5)

	spawn_index += 1

func _add_hazard(which_lane: int, z: float, kind: String) -> void:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	var material := mat_obstacle
	match kind:
		"jump":
			mesh.size = Vector3(1.55, 0.85, 0.8)
			node.position.y = 0.42
		"slide":
			mesh.size = Vector3(1.7, 0.55, 0.8)
			node.position.y = 2.0
		_:
			mesh.size = Vector3(1.65, 2.3, 0.9)
			node.position.y = 1.15
	node.mesh = mesh
	node.material_override = material
	node.position.x = LANE_X[which_lane]
	node.position.z = z
	world_root.add_child(node)
	hazards.append({"node": node, "lane": which_lane, "z": z, "kind": kind})

func _add_coin(which_lane: int, z: float) -> void:
	var node := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.42
	mesh.bottom_radius = 0.42
	mesh.height = 0.12
	node.mesh = mesh
	node.material_override = mat_coin
	node.rotation_degrees.x = 90.0
	node.position = Vector3(LANE_X[which_lane], 1.15, z)
	world_root.add_child(node)
	pickups.append({"node": node, "lane": which_lane, "z": z})

func _update_world() -> void:
	if tiles.size() > 0:
		var last_tile: Node3D = tiles[tiles.size() - 1]
		if last_tile.position.z > player_z - 100.0:
			_spawn_tile()

	for i in range(tiles.size() - 1, -1, -1):
		var tile := tiles[i]
		if tile.position.z > player_z + 35.0:
			tile.queue_free()
			tiles.remove_at(i)

	for i in range(hazards.size() - 1, -1, -1):
		var item: Dictionary = hazards[i]
		if item["z"] > player_z + 12.0:
			item["node"].queue_free()
			hazards.remove_at(i)

	for i in range(pickups.size() - 1, -1, -1):
		var item: Dictionary = pickups[i]
		if item["z"] > player_z + 12.0:
			item["node"].queue_free()
			pickups.remove_at(i)

func _check_collisions() -> void:
	for i in range(hazards.size() - 1, -1, -1):
		var item: Dictionary = hazards[i]
		if abs(player_z - float(item["z"])) < 0.75 and target_lane == int(item["lane"]):
			var kind: String = item["kind"]
			var avoided := false
			if kind == "jump" and player_y > 0.85:
				avoided = true
			elif kind == "slide" and sliding_time > 0.0:
				avoided = true
			if not avoided:
				_end_run()
				return

	for i in range(pickups.size() - 1, -1, -1):
		var item: Dictionary = pickups[i]
		if abs(player_z - float(item["z"])) < 0.9 and target_lane == int(item["lane"]):
			coins += 1
			item["node"].queue_free()
			pickups.remove_at(i)

func _end_run() -> void:
	alive = false
	message.text = "RUN ENDED\nDistance: %dm   Coins: %d\nScore: %d" % [int(distance), coins, score]
	restart_button.visible = true
	_update_hud()

func _update_hud() -> void:
	hud.text = "DISTANCE  %dm\nCOINS       %d     SCORE  %d" % [int(distance), coins, score]

func _move_lane(direction: int) -> void:
	if not alive:
		return
	target_lane = clampi(target_lane + direction, 0, 2)

func _jump() -> void:
	if alive and not jumping and player_y <= 0.01:
		jumping = true
		vertical_velocity = 9.0

func _slide() -> void:
	if alive and player_y <= 0.05:
		sliding_time = 0.72

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_LEFT, KEY_A:
				_move_lane(-1)
			KEY_RIGHT, KEY_D:
				_move_lane(1)
			KEY_UP, KEY_W, KEY_SPACE:
				_jump()
			KEY_DOWN, KEY_S:
				_slide()
	if event is InputEventScreenTouch:
		if event.pressed:
			swipe_start = event.position
			touch_active = true
		elif touch_active:
			var delta := event.position - swipe_start
			touch_active = false
			if delta.length() < 35.0:
				return
			if abs(delta.x) > abs(delta.y):
				_move_lane(1 if delta.x > 0 else -1)
			elif delta.y < 0:
				_jump()
			else:
				_slide()
	if event is InputEventMouseButton and event.pressed:
		# Mouse gestures make the desktop build easy to test without a touchscreen.
		swipe_start = event.position
		touch_active = true
	if event is InputEventMouseButton and not event.pressed and touch_active:
		var delta := event.position - swipe_start
		touch_active = false
		if delta.length() > 25.0:
			if abs(delta.x) > abs(delta.y):
				_move_lane(1 if delta.x > 0 else -1)
			elif delta.y < 0:
				_jump()
			else:
				_slide()

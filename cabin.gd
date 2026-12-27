extends RefCounted
# كوخ خشبي أرضي على مقاس الشخصية: كل جزء فيه يمكن دخوله

const W := 11.0
const D := 10.0
const FLOOR := 7.0
const H := 3.5

var m: Node3D
var root: Node3D
var wood: StandardMaterial3D
var dark: StandardMaterial3D
var tone: StandardMaterial3D


var wood_alt: StandardMaterial3D


func build(main: Node3D, parent: Node3D) -> void:
	m = main
	root = parent
	wood = _grain(Color(0.45, 0.27, 0.13), 7)
	dark = _grain(Color(0.24, 0.14, 0.07), 19)
	tone = _grain(Color(0.38, 0.23, 0.12), 31)
	wood_alt = _grain(Color(0.51, 0.32, 0.16), 47)
	# أرضية معلقة مع شرفة أمامية
	_box(Vector3(W, 0.3, D + 3.0), Vector3(0, FLOOR - 0.15, -1.5), dark, true)
	var z := -4.6
	var plank_idx := 0
	while z < D * 0.5:
		var pmat: StandardMaterial3D = wood if plank_idx % 3 == 0 else (tone if plank_idx % 3 == 1 else wood_alt)
		_box(Vector3(W - 0.1, 0.025, 0.275), Vector3(0, FLOOR + 0.008, z), pmat, false)
		z += 0.3
		plank_idx += 1
	# نعلات سفلية خشبية داخلية تزيد واقعية التقاء الجدران بالأرضية
	_box(Vector3(W - 0.25, 0.18, 0.14), Vector3(0, FLOOR + 0.09, D * 0.5 - 0.14), dark, false)
	_box(Vector3(0.14, 0.18, D - 0.25), Vector3(-W * 0.5 + 0.14, FLOOR + 0.09, 0.0), dark, false)
	_box(Vector3(0.14, 0.18, D - 0.25), Vector3(W * 0.5 - 0.14, FLOOR + 0.09, 0.0), dark, false)
	# الجدران: [موضع الفتحة، العرض، الأسفل، الأعلى]
	var window_a := [-3.2, 1.6, 1.0, 2.3]
	var window_b := [3.2, 1.6, 1.0, 2.3]
	_wall(Vector3(0, 0, -D * 0.5), W, false, [window_a, [0.0, 2.2, 0.0, 2.8], window_b])
	_wall(Vector3(0, 0, D * 0.5), W, false, [window_a, window_b])
	_wall(Vector3(-W * 0.5, 0, 0), D, true, [[-2.6, 1.6, 1.0, 2.3], [2.2, 2.0, 0.0, 2.8]])
	_wall(Vector3(W * 0.5, 0, 0), D, true, [[-2.6, 1.6, 1.0, 2.3], [2.2, 2.0, 0.0, 2.8]])
	for sx: float in [-W * 0.5, W * 0.5]:
		for sz: float in [-D * 0.5, D * 0.5, -D * 0.5 - 2.85]:
			_box(Vector3(0.36, H + 0.12, 0.36), Vector3(sx, FLOOR + H * 0.5, sz), dark, true)
	# عوارض السقف
	for i in 5:
		_box(Vector3(W, 0.22, 0.22), Vector3(0, FLOOR + H, -D * 0.5 + i * D / 4.0), dark, false)
	# السقف المائل والواجهتان المثلثتان
	var rise := 2.3
	var half := D * 0.5 + 0.6
	var slope := atan2(rise, half)
	for side: float in [-1.0, 1.0]:
		var panel := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(W + 1.0, 0.16, Vector2(half, rise).length())
		panel.mesh = mesh
		panel.material_override = dark
		panel.position = Vector3(0, FLOOR + H + rise * 0.5, side * half * 0.5)
		panel.rotation.x = side * slope
		root.add_child(panel)
		_shingles(panel, W + 1.05, mesh.size.z, side)
	for sx: float in [-W * 0.5, W * 0.5]:
		var y := 0.0
		while y < rise - 0.2:
			_box(Vector3(0.2, 0.26, (D + 1.0) * (1.0 - y / rise)), Vector3(sx, FLOOR + H + y + 0.13, 0), wood, false)
			y += 0.26
	# سقف الشرفة
	_box(Vector3(W + 1.0, 0.14, 3.4), Vector3(0, FLOOR + H - 0.15, -D * 0.5 - 1.7), dark, false)
	# دعامات خشبية مائلة وأطراف عوارض السقف لإعطاء البيت شكلاً معمارياً واقعياً
	_box(Vector3(W + 1.1, 0.14, 0.28), Vector3(0, FLOOR + H + rise + 0.08, 0), dark, false)
	for rx in 9:
		var rpx := -W * 0.5 + rx * (W / 8.0)
		_box(Vector3(0.12, 0.16, 0.45), Vector3(rpx, FLOOR + H - 0.28, -D * 0.5 - 3.32), dark, false)
		_box(Vector3(0.12, 0.16, 0.45), Vector3(rpx, FLOOR + H - 0.28, D * 0.5 + 0.52), dark, false)
	# درابزين الشرفة مع فتحة للدرج
	var front := -D * 0.5 - 3.0
	for side: float in [-1.0, 1.0]:
		_rail(Vector3(side * 1.1, FLOOR, front), Vector3(side * W * 0.5, FLOOR, front))
		_rail(Vector3(side * W * 0.5, FLOOR, front), Vector3(side * W * 0.5, FLOOR, -D * 0.5))
		# دعامات مائلة لأعمدة الشرفة
		m._add_beam(root, Vector3(side * W * 0.5, FLOOR + H - 0.75, front + 0.15), Vector3(side * (W * 0.5 - 0.7), FLOOR + H - 0.18, front + 0.15), Vector2(0.10, 0.10), dark)
	for side: float in [-1.0, 1.0]:
		_bridge(side)
		_room_at(side)
	_tree()
	m._build_treehouse_stairs(Vector3(0.0, FLOOR + 0.07, -5.0))
	for light_pos: Vector3 in [Vector3(0, FLOOR + 3.0, 0), Vector3(-3.0, FLOOR + 2.4, -D * 0.5 - 1.6), Vector3(3.0, FLOOR + 2.4, -D * 0.5 - 1.6)]:
		_lantern_fixture(light_pos)
	# مدخنة حجرية، تفاصيل الشرفة، وأثاث وديكورات داخلية تملأ البيت حياة
	_chimney()
	_porch_props()
	_main_interior_props()


func _lantern_fixture(pos: Vector3) -> void:
	# فانوس معدني حقيقي متدلي من السقف مصدر الضوء الدافئ
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color(0.11, 0.10, 0.09)
	iron.metallic = 0.8
	iron.roughness = 0.45
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(1.0, 0.84, 0.52)
	glass.emission_enabled = true
	glass.emission = Color(1.0, 0.72, 0.34)
	glass.emission_energy_multiplier = 2.8
	_box(Vector3(0.04, 0.42, 0.04), pos + Vector3(0, 0.25, 0), iron, false)
	_box(Vector3(0.24, 0.06, 0.24), pos + Vector3(0, 0.08, 0), iron, false)
	_box(Vector3(0.16, 0.22, 0.16), pos + Vector3(0, -0.05, 0), glass, false)
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.74, 0.42)
	light.light_energy = 2.4
	light.omni_range = 10.5
	light.position = pos + Vector3(0, -0.1, 0)
	root.add_child(light)


func _rail(a: Vector3, b: Vector3) -> void:
	var up := Vector3(0, 1.05, 0)
	m._add_beam(root, a + up, b + up, Vector2(0.14, 0.12), dark)
	m._add_beam(root, a + up * 0.55, b + up * 0.55, Vector2(0.07, 0.07), wood)
	var count := int(ceil(a.distance_to(b) / 1.2))
	for i in count + 1:
		var p := a.lerp(b, i / float(count))
		m._add_beam(root, p, p + up + Vector3(0, 0, 0.001), Vector2(0.11, 0.11), dark)
	m._add_solid(root, Vector3(0.1, 1.2, a.distance_to(b)), Transform3D(Basis.looking_at(b - a, Vector3.UP), (a + b) * 0.5 + Vector3(0, 0.6, 0)))


func _bridge(side: float) -> void:
	# جسر خشبي بحبال بين البيت والغرفة الجانبية
	var from := side * W * 0.5
	var to := side * 12.0
	m._add_solid(root, Vector3(absf(to - from), 0.2, 2.2), Transform3D(Basis.IDENTITY, Vector3((from + to) * 0.5, FLOOR - 0.1, 2.2)))
	var x := 0.15
	while x < absf(to - from):
		_box(Vector3(0.27, 0.1, 2.2), Vector3(from + side * x, FLOOR - 0.05, 2.2), wood if int(x * 10) % 2 == 0 else tone, false)
		x += 0.31
	for edge: float in [1.1, 3.3]:
		_rail(Vector3(from, FLOOR, edge), Vector3(to, FLOOR, edge))


func _room_at(side: float) -> void:
	var cx := side * 15.0
	_box(Vector3(6.0, 0.3, 6.0), Vector3(cx, FLOOR - 0.15, 2.2), dark, true)
	var door := [0.0, 2.0, 0.0, 2.8]
	var window := [0.0, 1.8, 1.0, 2.3]
	_wall(Vector3(cx - side * 3.0, 0, 2.2), 6.0, true, [door])
	_wall(Vector3(cx + side * 3.0, 0, 2.2), 6.0, true, [window])
	_wall(Vector3(cx, 0, -0.8), 6.0, false, [window])
	_wall(Vector3(cx, 0, 5.2), 6.0, false, [window])
	for k: float in [-1.0, 1.0]:
		var panel := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(6.8, 0.14, 3.8)
		panel.mesh = mesh
		panel.material_override = dark
		panel.position = Vector3(cx, FLOOR + H + 0.7, 2.2 + k * 1.65)
		panel.rotation.x = k * 0.45
		root.add_child(panel)
		_shingles(panel, 6.85, 3.8, k)
	if side > 0.0:
		# غرفة المخزن: رفوف مؤن وبراميل وصناديق وحطب
		_storage_props(cx)
	else:
		# غرفة النوم والجلوس: سجادة ومقعد وخزانة وكومودينو بمصباح ولوحة جدارية
		var rug := StandardMaterial3D.new()
		rug.albedo_color = Color(0.28, 0.06, 0.05)
		rug.roughness = 0.96
		var rug_border := StandardMaterial3D.new()
		rug_border.albedo_color = Color(0.62, 0.50, 0.34)
		rug_border.roughness = 0.96
		_box(Vector3(2.8, 0.025, 2.2), Vector3(cx, FLOOR + 0.015, 2.2), rug_border, false)
		_box(Vector3(2.45, 0.032, 1.85), Vector3(cx, FLOOR + 0.02, 2.2), rug, false)
		_box(Vector3(2.4, 0.45, 0.7), Vector3(cx, FLOOR + 0.23, 4.6), dark, true)
		_box(Vector3(2.4, 0.7, 0.12), Vector3(cx, FLOOR + 0.8, 4.98), wood, false)
		_bedroom_props(cx)
	_lantern_fixture(Vector3(cx, FLOOR + 2.8, 2.2))
	# أعمدة وشدادات تحمل الغرفة
	for sx: float in [-2.5, 2.5]:
		for sz: float in [-0.3, 4.7]:
			_box(Vector3(0.35, FLOOR, 0.35), Vector3(cx + sx, FLOOR * 0.5, sz), dark, true)


func _tree() -> void:
	# الشجرة العملاقة التي يتعلق عليها البيت
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var base := Vector3(0, 0, D * 0.5 + 2.2)
	m._add_limb(st, base, base + Vector3(0, 10, 0), 2.1, 1.6)
	m._add_limb(st, base + Vector3(0, 10, 0), base + Vector3(0, 26, 0), 1.6, 0.5)
	for i in 8:
		var a := TAU * i / 8.0
		m._add_limb(st, base + Vector3(0, 1.6, 0), base + Vector3(cos(a) * 4.2, -0.2, sin(a) * 4.2), 0.8, 0.1)
	# أذرع تحمل الأرضية
	for target: Vector3 in [Vector3(-5, FLOOR - 0.35, -3), Vector3(5, FLOOR - 0.35, -3), Vector3(-5, FLOOR - 0.35, 4.5), Vector3(5, FLOOR - 0.35, 4.5)]:
		m._add_limb(st, base + Vector3(0, 3.2, 0), target, 0.55, 0.2)
	var crown := SurfaceTool.new()
	crown.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 14:
		var a := i * 2.4
		var y := 13.0 + i * 0.85
		var start := base + Vector3(0, y, 0)
		var tip := start + Vector3(cos(a) * (10.0 - i * 0.4), 2.0, sin(a) * (10.0 - i * 0.4))
		m._add_limb(st, start, tip, 0.45, 0.06)
		for k in 16:
			var off := Vector3(randf_range(-2.5, 2.5), randf_range(-0.6, 1.6), randf_range(-2.5, 2.5))
			m._add_card(crown, start.lerp(tip, randf_range(0.5, 1.05)) + off, randf_range(2.2, 3.6), Basis.from_euler(Vector3(randf_range(-1.2, 1.2), randf() * TAU, 0.0)))
	st.generate_tangents()
	st.set_material(m._make_bark_material())
	var mesh := st.commit()
	crown.set_material(m._make_foliage_material(m._make_leaf_texture(), Color(0.55, 0.7, 0.45)))
	crown.commit(mesh)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	root.add_child(mi)
	m._add_solid(root, Vector3(2.8, 12.0, 2.8), Transform3D(Basis.IDENTITY, base + Vector3(0, 6, 0)))


func _load_pine_tex(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		var res := load(path)
		if res is Texture2D:
			return res
	var abs_path := ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(abs_path):
		var img := Image.load_from_file(abs_path)
		if img != null and not img.is_empty():
			img.generate_mipmaps()
			return ImageTexture.create_from_image(img)
	return null


func _grain(tint: Color, seed_value: int) -> StandardMaterial3D:
	# خامة WoodSiding013_2K-PNG (إن وُجدت) وإلا خامة coated_pine_1k الاحتياطية
	var siding_diff := _load_pine_tex("res://assets/WoodSiding013/WoodSiding013_2K-PNG_Color.png")
	var siding_nor := _load_pine_tex("res://assets/WoodSiding013/WoodSiding013_2K-PNG_NormalGL.png")
	var siding_ao := _load_pine_tex("res://assets/WoodSiding013/WoodSiding013_2K-PNG_AmbientOcclusion.png")
	if siding_diff != null:
		var mat := StandardMaterial3D.new()
		mat.albedo_texture = siding_diff
		mat.albedo_color = tint.lightened(0.18)
		if siding_nor != null:
			mat.normal_enabled = true
			mat.normal_scale = 1.85
			mat.normal_texture = siding_nor
		if siding_ao != null:
			mat.ao_enabled = true
			mat.ao_light_affect = 0.78
			mat.ao_texture = siding_ao
		mat.roughness = 0.94
		mat.metallic = 0.0
		mat.metallic_specular = 0.06
		mat.uv1_triplanar = true
		mat.uv1_scale = Vector3.ONE * 0.42
		return mat
	var diff_tex := _load_pine_tex("res://assets/coated_pine/textures/coated_pine_diff_1k.jpg")
	var nor_tex := _load_pine_tex("res://assets/coated_pine/textures/coated_pine_nor_gl_1k.jpg")
	var arm_tex := _load_pine_tex("res://assets/coated_pine/textures/coated_pine_arm_1k.jpg")
	if diff_tex != null:
		var mat := StandardMaterial3D.new()
		mat.albedo_texture = diff_tex
		mat.albedo_color = tint.lightened(0.12)
		if nor_tex != null:
			mat.normal_enabled = true
			mat.normal_scale = 1.65
			mat.normal_texture = nor_tex
		if arm_tex != null:
			mat.ao_enabled = true
			mat.ao_light_affect = 0.72
			mat.ao_texture = arm_tex
			mat.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		mat.roughness = 0.96
		mat.metallic = 0.0
		mat.metallic_specular = 0.06
		mat.uv1_triplanar = true
		mat.uv1_scale = Vector3.ONE * 0.45
		return mat
	# احتياطي في حال لم تتوفر ملفات الخامة
	var src: Image = m._noise_image(0.055, seed_value)
	src.resize(28, 512, Image.INTERPOLATE_CUBIC)
	src.resize(512, 512, Image.INTERPOLATE_CUBIC)
	var fine: Image = m._noise_image(0.24, seed_value + 13)
	fine.resize(512, 512, Image.INTERPOLATE_CUBIC)
	var pores: Image = m._noise_image(0.55, seed_value + 29)
	pores.resize(512, 512, Image.INTERPOLATE_CUBIC)
	var img := Image.create(512, 512, false, Image.FORMAT_RGB8)
	var rough := Image.create(512, 512, false, Image.FORMAT_RGB8)
	var ao := Image.create(512, 512, false, Image.FORMAT_RGB8)
	var bump := Image.create(512, 512, false, Image.FORMAT_RGBA8)
	var knots: Array[Vector3] = [
		Vector3(fposmod(float(seed_value * 97 + 110), 460.0) + 26.0, 64.0, 18.0),
		Vector3(fposmod(float(seed_value * 53 + 290), 460.0) + 26.0, 192.0, 15.0),
		Vector3(fposmod(float(seed_value * 71 + 410), 460.0) + 26.0, 320.0, 20.0),
		Vector3(fposmod(float(seed_value * 37 + 180), 460.0) + 26.0, 448.0, 16.0),
	]
	for py in 512:
		var board_idx := py / 128
		var board_shade := 0.84 + 0.24 * sin(float(board_idx * 17 + seed_value) * 2.1)
		var local_y := py % 128
		var seam := 0.22 if local_y < 4 else (0.62 if local_y < 8 else 1.0)
		var seam_h := 0.04 if local_y < 4 else (0.40 if local_y < 8 else 1.0)
		var bevel := 1.10 if local_y >= 8 and local_y < 14 else 1.0
		var joint_x := int(fposmod(float((board_idx + 1) * 193 + seed_value * 41), 440.0)) + 36
		var knot: Vector3 = knots[board_idx]
		for px in 512:
			var v := src.get_pixel(px, py).r
			var f := fine.get_pixel(px, py).r
			var pr := pores.get_pixel(px, py).r
			var end_dist := absi(px - joint_x)
			var end_seam := 0.26 if end_dist < 2 else (0.72 if end_dist < 4 else 1.0)
			# مسامير صغيرة داكنة قرب فواصل نهاية الألواح
			var nail := 1.0
			if (end_dist >= 8 and end_dist <= 13) and (absi(local_y - 26) < 4 or absi(local_y - 102) < 4):
				nail = 0.20
			var dx := (float(px) - knot.x) / (knot.z * 2.4)
			var dy := (float(py) - knot.y) / knot.z
			var kd := sqrt(dx * dx + dy * dy)
			var knot_warp := exp(-kd * 1.4) * 1.8
			var knot_dark := 1.0 - exp(-kd * kd * 3.6) * 0.48
			var ring := 0.5 + 0.5 * sin(float(py) * 0.46 + v * 20.0 + f * 3.8 + knot_warp * 8.5)
			var pore_mask := smoothstep(0.66, 0.90, pr) * 0.16
			var scratch := 0.91 + 0.18 * f
			var grain := clampf(((0.54 + ring * 0.34 + (v - 0.5) * 0.48) * scratch * knot_dark) - pore_mask, 0.20, 1.32)
			var ao_val := clampf(seam * end_seam * (0.65 + 0.35 * knot_dark), 0.18, 1.0)
			var c := tint * grain * board_shade * seam * end_seam * bevel * nail
			img.set_pixel(px, py, c)
			var hval := clampf(grain * 0.80 * seam_h * end_seam * knot_dark - pore_mask * 0.7, 0.0, 1.0)
			bump.set_pixel(px, py, Color(hval, hval, hval, 1.0))
			var rval := clampf(0.94 - ring * 0.38 + (1.0 - ao_val) * 0.26 + pore_mask * 0.4, 0.38, 0.97)
			rough.set_pixel(px, py, Color(rval, rval, rval))
			ao.set_pixel(px, py, Color(ao_val, ao_val, ao_val))
	bump.bump_map_to_normal_map(12.0)
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = m._noise_texture(img)
	mat.normal_enabled = true
	mat.normal_scale = 2.35
	mat.normal_texture = m._noise_texture(bump)
	mat.roughness = 1.0
	mat.roughness_texture = m._noise_texture(rough)
	mat.ao_enabled = true
	mat.ao_light_affect = 0.65
	mat.ao_texture = m._noise_texture(ao)
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3.ONE * 0.42
	return mat


func _shingles(panel: Node3D, width: float, length: float, side: float) -> void:
	# صفوف قرميد خشبي متراكبة
	var rows := int(length / 0.42)
	var step := length / rows
	for r in rows:
		var z := -length * 0.5 + step * (r + 0.5)
		m._add_house_box(panel, Vector3(width, 0.05, step * 1.04), Vector3(0, 0.1 + (0.012 if r % 2 == 0 else 0.0), z), dark if r % 2 == 0 else wood)


func _realistic_door(center: Vector3, side: bool, o: Array) -> void:
	var door_w: float = o[1]
	var door_h: float = o[3]
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color(0.10, 0.09, 0.09)
	iron.metallic = 0.85
	iron.roughness = 0.42
	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color(0.76, 0.58, 0.28)
	brass.metallic = 0.90
	brass.roughness = 0.30

	var is_double := door_w >= 2.15
	var leaves := 2 if is_double else 1
	var leaf_w := (door_w - 0.08) / float(leaves)
	var door_base := center + (Vector3(0, 0, o[0]) if side else Vector3(o[0], 0, 0))
	door_base.y = FLOOR
	var door_leaves: Array[Dictionary] = []

	for li in leaves:
		var pivot := Node3D.new()
		root.add_child(pivot)
		var sign_dir := -1.0 if li == 0 else 1.0
		if leaves == 1:
			sign_dir = -1.0
		var hinge_offset := sign_dir * (door_w * 0.5 - 0.04)
		pivot.position = door_base + (Vector3(0, 0, hinge_offset) if side else Vector3(hinge_offset, 0, 0))
		# تبدأ جميع الأبواب مغلقة وتُفتح/تُقفل بتفاعل اللاعب
		var open_deg := 82.0 if leaves == 2 else 85.0
		var target_open := 0.0
		if side:
			target_open = -open_deg * sign_dir if center.x > 0 else open_deg * sign_dir
		else:
			target_open = open_deg * sign_dir
		pivot.rotation_degrees.y = 0.0

		var local_dir := -sign_dir
		var cx := local_dir * (leaf_w * 0.5)
		var plank_n := maxi(3, int(round(leaf_w / 0.22)))
		var pw := leaf_w / float(plank_n)
		for p in plank_n:
			var px := local_dir * ((p + 0.5) * pw)
			var pmat: StandardMaterial3D = wood if p % 3 == 0 else (tone if p % 3 == 1 else wood_alt)
			var p_size := Vector3(0.08, door_h - 0.08, pw - 0.015) if side else Vector3(pw - 0.015, door_h - 0.08, 0.08)
			var p_pos := Vector3(0, door_h * 0.5, px) if side else Vector3(px, door_h * 0.5, 0)
			m._add_house_box(pivot, p_size, p_pos, pmat)

		# تصادم فيزيائي مرتبط بضلفة الباب (طبقة 4 مثل الجدران)
		var sb := StaticBody3D.new()
		sb.collision_layer = 4
		sb.collision_mask = 0
		var col := CollisionShape3D.new()
		var bshape := BoxShape3D.new()
		bshape.size = Vector3(0.14, door_h - 0.06, leaf_w) if side else Vector3(leaf_w, door_h - 0.06, 0.14)
		col.shape = bshape
		col.position = Vector3(0, door_h * 0.5, cx) if side else Vector3(cx, door_h * 0.5, 0)
		sb.add_child(col)
		pivot.add_child(sb)

		# عوارض أفقية للتقوية (أعلى، وسط، أسفل)
		for ry: float in [0.28, door_h * 0.5, door_h - 0.26]:
			var r_size := Vector3(0.12, 0.14, leaf_w - 0.04) if side else Vector3(leaf_w - 0.04, 0.14, 0.12)
			var r_pos := Vector3(0, ry, cx) if side else Vector3(cx, ry, 0)
			m._add_house_box(pivot, r_size, r_pos, dark)

		# مفصلات حديدية سوداء عند حافة الباب
		for hy: float in [0.46, door_h - 0.46]:
			var h_size := Vector3(0.14, 0.07, leaf_w * 0.42) if side else Vector3(leaf_w * 0.42, 0.07, 0.14)
			var h_pos := Vector3(0, hy, local_dir * leaf_w * 0.22) if side else Vector3(local_dir * leaf_w * 0.22, hy, 0)
			m._add_house_box(pivot, h_size, h_pos, iron)

		# مقبض نحاسي واقعي من الجهتين
		var handle_off := local_dir * (leaf_w - 0.14)
		for face: float in [-0.08, 0.08]:
			var h_pos := Vector3(face, 1.12, handle_off) if side else Vector3(handle_off, 1.12, face)
			var k_size := Vector3(0.08, 0.06, 0.06) if side else Vector3(0.06, 0.06, 0.08)
			m._add_house_box(pivot, k_size, h_pos, brass)
			var plate_pos := Vector3(face * 0.65, 1.12, handle_off) if side else Vector3(handle_off, 1.12, face * 0.65)
			var plate_size := Vector3(0.02, 0.20, 0.06) if side else Vector3(0.06, 0.20, 0.02)
			m._add_house_box(pivot, plate_size, plate_pos, iron)

		door_leaves.append({"pivot": pivot, "open_deg": target_open})

	m.cabin_doors.append({
		"pos": door_base + Vector3(0, 1.2, 0),
		"open": false,
		"leaves": door_leaves,
	})


func _frame(center: Vector3, side: bool, o: Array) -> void:
	var bottom: float = o[2]
	var top: float = o[3]
	var bars: Array = [[o[0] - o[1] * 0.5, (bottom + top) * 0.5, 0.13, top - bottom], [o[0] + o[1] * 0.5, (bottom + top) * 0.5, 0.13, top - bottom], [o[0], top, o[1] + 0.28, 0.15]]
	if bottom > 0.1:
		bars.append([o[0], bottom, o[1] + 0.36, 0.12])
		bars.append([o[0], (bottom + top) * 0.5, o[1], 0.05])
		bars.append([o[0], (bottom + top) * 0.5, 0.05, top - bottom])
		# مصاريع خشبية جانبية واقعية لكل نافذة
		for sh_side: float in [-1.0, 1.0]:
			var sh_off: float = o[0] + sh_side * (o[1] * 0.5 + 0.25)
			bars.append([sh_off, (bottom + top) * 0.5, 0.34, top - bottom - 0.04])
	else:
		_realistic_door(center, side, o)
	for b: Array in bars:
		var pos := center + (Vector3(0, 0, b[0]) if side else Vector3(b[0], 0, 0))
		pos.y = FLOOR + b[1]
		var size := Vector3(0.32, b[3], b[2]) if side else Vector3(b[2], b[3], 0.32)
		m._add_house_box(root, size, pos, dark)


func _box(size: Vector3, pos: Vector3, mat: Material, solid: bool) -> void:
	m._add_house_box(root, size, pos, mat)
	if solid:
		m._add_solid(root, size, Transform3D(Basis.IDENTITY, pos))


func _piece(center: Vector3, side: bool, from: float, to: float, bottom: float, top: float, solid_only: bool) -> void:
	if to - from < 0.02 or top - bottom < 0.02:
		return
	var mid := (from + to) * 0.5
	var pos := center + (Vector3(0, 0, mid) if side else Vector3(mid, 0, 0))
	var size := Vector3(0.22, top - bottom, to - from) if side else Vector3(to - from, top - bottom, 0.22)
	pos.y = FLOOR + (bottom + top) * 0.5
	if solid_only:
		m._add_solid(root, size, Transform3D(Basis.IDENTITY, pos))
		return
	# ألواح أفقية بثلاث درجات خشب طبيعية متناسقة
	var y := bottom
	var i := int(bottom / 0.25)
	while y < top - 0.01:
		var h := minf(0.25, top - y)
		var board := size
		board.y = h - 0.016
		pos.y = FLOOR + y + h * 0.5
		var bmat: StandardMaterial3D = wood if i % 3 == 0 else (tone if i % 3 == 1 else wood_alt)
		m._add_house_box(root, board, pos, bmat)
		y += h
		i += 1


func _wall(center: Vector3, length: float, side: bool, openings: Array) -> void:
	var cursor := -length * 0.5
	for o: Array in openings:
		var left: float = o[0] - o[1] * 0.5
		var right: float = o[0] + o[1] * 0.5
		for solid: bool in [false, true]:
			_piece(center, side, cursor, left, 0.0, H, solid)
			_piece(center, side, left, right, 0.0, o[2], solid)
			_piece(center, side, left, right, o[3], H, solid)
		cursor = right
		_frame(center, side, o)
	for solid: bool in [false, true]:
		_piece(center, side, cursor, length * 0.5, 0.0, H, solid)


func _simple_mat(col: Color, rough: float = 0.85, metal: float = 0.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.roughness = rough
	mat.metallic = metal
	return mat


func _cyl_mesh(top_r: float, bot_r: float, h: float, pos: Vector3, mat: Material, rot := Vector3.ZERO) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_r
	mesh.bottom_radius = bot_r
	mesh.height = h
	mesh.radial_segments = 14
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	root.add_child(mi)


func _barrel(pos: Vector3, solid: bool = true) -> void:
	var iron := _simple_mat(Color(0.11, 0.10, 0.10), 0.45, 0.82)
	_cyl_mesh(0.32, 0.34, 0.88, pos + Vector3(0, 0.44, 0), wood)
	_cyl_mesh(0.30, 0.30, 0.04, pos + Vector3(0, 0.86, 0), dark)
	for hy: float in [0.16, 0.44, 0.72]:
		_cyl_mesh(0.345, 0.345, 0.045, pos + Vector3(0, hy, 0), iron)
	if solid:
		m._add_solid(root, Vector3(0.68, 0.88, 0.68), Transform3D(Basis.IDENTITY, pos + Vector3(0, 0.44, 0)))


func _crate(pos: Vector3, s: float = 0.72, solid: bool = true) -> void:
	# صندوق خشبي واقعي بإطارات سميكة وزوايا حديدية وعارضة قطرية
	var iron := _simple_mat(Color(0.11, 0.10, 0.10), 0.45, 0.85)
	_box(Vector3(s, s, s), pos + Vector3(0, s * 0.5, 0), tone, solid)
	for dy: float in [-s * 0.43, s * 0.43]:
		_box(Vector3(s + 0.045, 0.075, s + 0.045), pos + Vector3(0, s * 0.5 + dy, 0), dark, false)
	for sx: float in [-s * 0.46, s * 0.46]:
		for sz: float in [-s * 0.46, s * 0.46]:
			_box(Vector3(0.065, s + 0.02, 0.065), pos + Vector3(sx, s * 0.5, sz), dark, false)
			for hy: float in [0.14, s - 0.14]:
				_box(Vector3(0.082, 0.04, 0.082), pos + Vector3(sx, hy, sz), iron, false)
	# عارضة تقوية قطرية على الجهتين الأمامية والخلفية
	for fz: float in [-s * 0.51, s * 0.51]:
		var brace := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(s * 1.15, 0.065, 0.03)
		brace.mesh = bm
		brace.material_override = wood
		brace.position = pos + Vector3(0, s * 0.5, fz)
		brace.rotation.z = 0.78
		root.add_child(brace)


func _firewood_stack(pos: Vector3, across_x: bool = true) -> void:
	var bark := _simple_mat(Color(0.22, 0.13, 0.07), 0.92)
	var end_wood := _simple_mat(Color(0.58, 0.42, 0.24), 0.88)
	var rot := Vector3(PI * 0.5, 0, 0) if across_x else Vector3(0, 0, PI * 0.5)
	for row in 3:
		var count := 4 - row
		for i in count:
			var offset := (float(i) - (count - 1) * 0.5) * 0.19
			var p := pos + (Vector3(offset, 0.10 + row * 0.16, 0) if across_x else Vector3(0, 0.10 + row * 0.16, offset))
			_cyl_mesh(0.085, 0.09, 0.56, p, bark, rot)
			_cyl_mesh(0.072, 0.072, 0.565, p, end_wood, rot)


func _glow_lamp(pos: Vector3, energy: float = 1.6) -> void:
	# مصباح زيت واقعي بقاعدة حديد مطاوع وطوق نحاسي وزجاجة مضيئة مدخنة
	var iron := _simple_mat(Color(0.11, 0.10, 0.09), 0.44, 0.85)
	var brass := _simple_mat(Color(0.76, 0.56, 0.24), 0.28, 0.92)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(1.0, 0.82, 0.48)
	glass.emission_enabled = true
	glass.emission = Color(1.0, 0.70, 0.30)
	glass.emission_energy_multiplier = 2.8
	_cyl_mesh(0.10, 0.125, 0.035, pos + Vector3(0, 0.018, 0), iron)
	_cyl_mesh(0.085, 0.095, 0.055, pos + Vector3(0, 0.062, 0), brass)
	_cyl_mesh(0.058, 0.072, 0.16, pos + Vector3(0, 0.17, 0), glass)
	_cyl_mesh(0.078, 0.062, 0.025, pos + Vector3(0, 0.26, 0), brass)
	_cyl_mesh(0.095, 0.045, 0.045, pos + Vector3(0, 0.295, 0), iron)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.72, 0.38)
	l.light_energy = energy
	l.omni_range = 6.0
	l.position = pos + Vector3(0, 0.20, 0)
	root.add_child(l)


func _wall_frame(pos: Vector3, side: bool, w: float, h: float, art_col: Color) -> void:
	# لوحة جدارية مؤطرة بإطار مزدوج وطبقات منظر طبيعي ليلي (سماء، جبال، قمر وأشجار)
	var brass := _simple_mat(Color(0.64, 0.49, 0.26), 0.38, 0.82)
	var f_size := Vector3(0.06, h + 0.14, w + 0.14) if side else Vector3(w + 0.14, h + 0.14, 0.06)
	var m_size := Vector3(0.07, h + 0.04, w + 0.04) if side else Vector3(w + 0.04, h + 0.04, 0.07)
	var a_size := Vector3(0.08, h - 0.04, w - 0.04) if side else Vector3(w - 0.04, h - 0.04, 0.08)
	_box(f_size, pos, dark, false)
	_box(m_size, pos, brass, false)
	_box(a_size, pos, _simple_mat(art_col, 0.88), false)
	# طبقة الجبل/الأرض الداكنة في الثلث السفلي
	var hill_sz := Vector3(0.088, (h - 0.04) * 0.36, w - 0.06) if side else Vector3(w - 0.06, (h - 0.04) * 0.36, 0.088)
	_box(hill_sz, pos + Vector3(0, -h * 0.29, 0), _simple_mat(art_col.darkened(0.55), 0.92), false)
	# قمر دافئ صغير في الزاوية العلوية للوحة
	var moon := _simple_mat(Color(0.88, 0.82, 0.64), 0.6)
	var moon_sz := Vector3(0.092, 0.09, 0.09) if side else Vector3(0.09, 0.09, 0.092)
	var moon_off := Vector3(0, h * 0.22, w * 0.22) if side else Vector3(w * 0.22, h * 0.22, 0)
	_box(moon_sz, pos + moon_off, moon, false)


func _bookshelf(pos: Vector3, face_x: bool = false) -> void:
	# مكتبة خشبية واقعية بكتب ذات أشرطة ذهبية ومزهرية زجاجية
	var w := 1.45
	var h := 2.05
	var d := 0.38
	var s_body := Vector3(d, h, w) if face_x else Vector3(w, h, d)
	_box(s_body, pos + Vector3(0, h * 0.5, 0), dark, true)
	var crown_sz := Vector3(d + 0.08, 0.08, w + 0.08) if face_x else Vector3(w + 0.08, 0.08, d + 0.08)
	_box(crown_sz, pos + Vector3(0, h + 0.04, 0), wood, false)
	var gold := _simple_mat(Color(0.80, 0.62, 0.26), 0.30, 0.90)
	var book_colors: Array[Color] = [
		Color(0.42, 0.12, 0.10), Color(0.14, 0.24, 0.16),
		Color(0.16, 0.20, 0.34), Color(0.46, 0.34, 0.14),
		Color(0.32, 0.16, 0.26), Color(0.56, 0.46, 0.32),
	]
	for sh in 4:
		var sy := 0.36 + sh * 0.44
		var shelf_sz := Vector3(d + 0.05, 0.045, w - 0.04) if face_x else Vector3(w - 0.04, 0.045, d + 0.05)
		_box(shelf_sz, pos + Vector3(0, sy, 0), wood, false)
		for bi in 6:
			var boff := -0.52 + bi * 0.20
			var bh := 0.22 + float((sh * 7 + bi * 3) % 4) * 0.03
			var bsz := Vector3(0.24, bh, 0.09) if face_x else Vector3(0.09, bh, 0.24)
			var bpos := pos + (Vector3(0.08, sy + bh * 0.5 + 0.022, boff) if face_x else Vector3(boff, sy + bh * 0.5 + 0.022, 0.08))
			_box(bsz, bpos, _simple_mat(book_colors[(sh * 3 + bi) % book_colors.size()], 0.80), false)
			var spine_sz := Vector3(0.02, 0.022, 0.092) if face_x else Vector3(0.092, 0.022, 0.02)
			var spine_off := Vector3(-0.12, bh * 0.22, 0.0) if face_x else Vector3(0.0, bh * 0.22, -0.12)
			_box(spine_sz, bpos + spine_off, gold, false)


func _chimney() -> void:
	# مدخنة حجرية بارزة فوق السقف المائل من الجهة اليسرى
	var stone := _simple_mat(Color(0.27, 0.25, 0.23), 0.94)
	var stone_dark := _simple_mat(Color(0.18, 0.16, 0.15), 0.96)
	_box(Vector3(1.15, 7.2, 1.15), Vector3(-4.8, FLOOR + 3.4, 0.0), stone, false)
	_box(Vector3(1.42, 0.26, 1.42), Vector3(-4.8, FLOOR + 7.05, 0.0), stone_dark, false)
	_box(Vector3(0.86, 0.22, 0.86), Vector3(-4.8, FLOOR + 7.26, 0.0), stone, false)
	_box(Vector3(0.56, 0.12, 0.56), Vector3(-4.8, FLOOR + 7.38, 0.0), _simple_mat(Color(0.05, 0.04, 0.04), 1.0), false)


func _porch_props() -> void:
	# حصيرة ترحيب عند الباب المزدوج، حطب مصفوف، برميل، مقعد خشبي ودلو معدني
	var mat_col := _simple_mat(Color(0.36, 0.26, 0.16), 0.98)
	_box(Vector3(1.65, 0.03, 0.85), Vector3(0.0, FLOOR + 0.025, -5.55), mat_col, false)
	# كومة حطب على يمين الشرفة
	_firewood_stack(Vector3(3.8, FLOOR, -6.0), true)
	_barrel(Vector3(4.6, FLOOR, -7.1), true)
	# مقعد خشبي ودلو على يسار الشرفة
	_box(Vector3(1.5, 0.07, 0.45), Vector3(-3.4, FLOOR + 0.44, -5.65), wood_alt, true)
	for lx: float in [-4.05, -2.75]:
		_box(Vector3(0.10, 0.44, 0.40), Vector3(lx, FLOOR + 0.22, -5.65), dark, false)
	_cyl_mesh(0.18, 0.14, 0.30, Vector3(-4.5, FLOOR + 0.15, -6.2), _simple_mat(Color(0.36, 0.38, 0.40), 0.42, 0.82))


func _main_interior_props() -> void:
	# سجادة رئيسية فاخرة في منتصف الكوخ
	var rug_border := _simple_mat(Color(0.64, 0.52, 0.36), 0.96)
	var rug_body := _simple_mat(Color(0.30, 0.07, 0.06), 0.96)
	_box(Vector3(3.9, 0.022, 2.8), Vector3(0.0, FLOOR + 0.018, 0.1), rug_border, false)
	_box(Vector3(3.45, 0.028, 2.35), Vector3(0.0, FLOOR + 0.022, 0.1), rug_body, false)
	# مكتبة كتب خشبية بجانب الجدار الأيمن الأمامي
	_bookshelf(Vector3(5.05, FLOOR, -2.2), true)
	# صناديق وبرميل إضافي في الزاوية الأمامية اليمنى
	_crate(Vector3(4.4, FLOOR, -4.1), 0.72, true)
	_crate(Vector3(4.4, FLOOR + 0.72, -4.1), 0.54, false)
	_barrel(Vector3(3.55, FLOOR, -4.1), true)
	# مزهرية فخارية منحنية وزجاجة دائرية وكرسي خشبي مستدير لتقليل الأشكال المكعبة
	var clay := _simple_mat(Color(0.56, 0.30, 0.18), 0.55)
	var glass_b := _simple_mat(Color(0.22, 0.44, 0.32), 0.14, 0.1)
	var vase := MeshInstance3D.new()
	var vs := SphereMesh.new()
	vs.radius = 0.14
	vs.height = 0.34
	vase.mesh = vs
	vase.material_override = clay
	vase.position = Vector3(4.4, FLOOR + 1.44, -4.1)
	root.add_child(vase)
	_cyl_mesh(0.055, 0.08, 0.12, Vector3(4.4, FLOOR + 1.62, -4.1), clay)
	_cyl_mesh(0.045, 0.045, 0.22, Vector3(4.22, FLOOR + 1.37, -3.96), glass_b)
	_cyl_mesh(0.02, 0.03, 0.08, Vector3(4.22, FLOOR + 1.51, -3.96), glass_b)
	_cyl_mesh(0.22, 0.22, 0.05, Vector3(-3.6, FLOOR + 0.46, -3.4), wood_alt)
	for si in 3:
		var sa := TAU * float(si) / 3.0
		_cyl_mesh(0.03, 0.026, 0.46, Vector3(-3.6 + cos(sa) * 0.14, FLOOR + 0.23, -3.4 + sin(sa) * 0.14), dark)
	# لوحات جدارية وعلاقة معاطف خشبية قرب المدخل
	_wall_frame(Vector3(-1.9, FLOOR + 1.85, -4.82), false, 0.85, 0.65, Color(0.16, 0.22, 0.18))
	_wall_frame(Vector3(1.9, FLOOR + 1.85, -4.82), false, 0.85, 0.65, Color(0.28, 0.20, 0.14))
	_wall_frame(Vector3(0.0, FLOOR + 1.95, 4.82), false, 1.35, 0.82, Color(0.20, 0.24, 0.28))
	# علاقة معاطف خشبية بمسامير نحاسية يسار الباب
	_box(Vector3(1.1, 0.14, 0.06), Vector3(-2.0, FLOOR + 1.32, -4.84), dark, false)
	var brass := _simple_mat(Color(0.76, 0.58, 0.28), 0.30, 0.90)
	for hx: float in [-2.38, -2.0, -1.62]:
		_cyl_mesh(0.022, 0.022, 0.08, Vector3(hx, FLOOR + 1.32, -4.77), brass, Vector3(PI * 0.5, 0, 0))
	# طاولة جانبية صغيرة مع مصباح وكوب عند الزاوية الخلفية اليسرى
	_cyl_mesh(0.38, 0.38, 0.06, Vector3(-4.4, FLOOR + 0.68, -4.0), wood)
	_cyl_mesh(0.08, 0.12, 0.66, Vector3(-4.4, FLOOR + 0.33, -4.0), dark)
	_glow_lamp(Vector3(-4.4, FLOOR + 0.71, -4.0), 1.4)
	_cyl_mesh(0.045, 0.04, 0.09, Vector3(-4.22, FLOOR + 0.755, -3.85), _simple_mat(Color(0.76, 0.74, 0.68), 0.35))


func _bedroom_props(cx: float) -> void:
	# كومودينو بجانب السرير بمصباح دافئ وكتاب
	var ns_pos := Vector3(cx + 0.35, FLOOR, 0.05)
	_box(Vector3(0.55, 0.56, 0.48), ns_pos + Vector3(0, 0.28, 0), dark, true)
	_box(Vector3(0.60, 0.05, 0.52), ns_pos + Vector3(0, 0.58, 0), wood, false)
	_glow_lamp(ns_pos + Vector3(-0.08, 0.605, -0.02), 1.3)
	_box(Vector3(0.22, 0.05, 0.28), ns_pos + Vector3(0.14, 0.63, 0.08), _simple_mat(Color(0.42, 0.12, 0.10), 0.85), false)
	# خزانة ملابس خشبية طويلة في الزاوية الخلفية اليمنى للغرفة
	var wd_pos := Vector3(cx + 1.9, FLOOR, -0.25)
	_box(Vector3(1.35, 2.08, 0.62), wd_pos + Vector3(0, 1.04, 0), dark, true)
	for dx: float in [-0.32, 0.32]:
		_box(Vector3(0.58, 1.84, 0.05), wd_pos + Vector3(dx, 1.04, 0.32), wood, false)
		_cyl_mesh(0.03, 0.03, 0.06, wd_pos + Vector3(dx * 0.25, 1.06, 0.36), _simple_mat(Color(0.76, 0.58, 0.28), 0.3, 0.9), Vector3(PI * 0.5, 0, 0))
	# لوحة جدارية فوق رأس السرير
	_wall_frame(Vector3(cx - 1.0, FLOOR + 1.92, -0.62), false, 1.15, 0.72, Color(0.22, 0.18, 0.24))
	# صندوق خشبي صغير عند طرف المقعد
	_crate(Vector3(cx - 2.1, FLOOR, 3.8), 0.62, true)


func _storage_props(cx: float) -> void:
	# رفوف تخزين خشبية متعددة الطوابق مملوءة بالصناديق والجرار والأكياس
	var sh_pos := Vector3(cx, FLOOR, -0.28)
	_box(Vector3(4.2, 2.15, 0.52), sh_pos + Vector3(0, 1.075, 0), dark, true)
	for sy: float in [0.45, 1.05, 1.65]:
		_box(Vector3(4.25, 0.05, 0.56), sh_pos + Vector3(0, sy, 0.04), wood, false)
	for i in 5:
		var ox := -1.55 + i * 0.76
		_crate(sh_pos + Vector3(ox, 0.48, 0.05), 0.42, false)
		_cyl_mesh(0.11, 0.11, 0.24, sh_pos + Vector3(ox + 0.06, 1.19, 0.08), _simple_mat(Color(0.55, 0.42, 0.24) if i % 2 == 0 else Color(0.28, 0.38, 0.26), 0.55))
		_box(Vector3(0.46, 0.24, 0.34), sh_pos + Vector3(ox - 0.04, 1.80, 0.06), _simple_mat(Color(0.56, 0.48, 0.36), 0.94), false)
	# مجموعة براميل وصناديق وكومة حطب
	_barrel(Vector3(cx + 2.0, FLOOR, 4.2), true)
	_barrel(Vector3(cx + 1.15, FLOOR, 4.35), true)
	_crate(Vector3(cx + 2.05, FLOOR, 3.25), 0.76, true)
	_crate(Vector3(cx + 2.05, FLOOR + 0.76, 3.25), 0.58, false)
	_firewood_stack(Vector3(cx + 2.25, FLOOR, 1.25), false)
	_crate(Vector3(cx - 1.9, FLOOR, 4.3), 0.72, true)

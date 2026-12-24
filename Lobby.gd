extends Control

var _status_label: Label
var _mode_button: OptionButton
var _play_button: Button

func _ready() -> void:
	_build_ui()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.06, 0.05, 0.10, 1.0)
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	add_child(margin)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_child(root_vbox)

	var top_bar := HBoxContainer.new()
	root_vbox.add_child(top_bar)

	var title := Label.new()
	title.text = "LOBBY ROYALE"
	title.add_theme_font_size_override("font_size", 30)
	title.modulate = Color(0.95, 0.92, 1.0)
	top_bar.add_child(title)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(spacer)

	_status_label = Label.new()
	_status_label.text = "LOBBY LISTO"
	_status_label.add_theme_font_size_override("font_size", 16)
	_status_label.modulate = Color(0.75, 0.45, 1.0)
	top_bar.add_child(_status_label)

	var mid_spacer := Control.new()
	mid_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(mid_spacer)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(0, 190)
	card.add_theme_stylebox_override("panel", _make_style(Color(0.11, 0.09, 0.18, 0.95), Color(0.65, 0.25, 1.0, 0.95)))
	root_vbox.add_child(card)

	var card_box := VBoxContainer.new()
	card_box.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(card_box)

	var hero_title := Label.new()
	hero_title.text = "ESCUADRÓN / PERSONAJE"
	hero_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hero_title.add_theme_font_size_override("font_size", 22)
	card_box.add_child(hero_title)

	var sub := Label.new()
	sub.text = "Base limpia lista para conectar el mapa 3D"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.modulate = Color(0.75, 0.72, 0.85)
	card_box.add_child(sub)

	var bot_spacer := Control.new()
	bot_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(bot_spacer)

	var bottom_bar := HBoxContainer.new()
	bottom_bar.add_theme_constant_override("separation", 14)
	root_vbox.add_child(bottom_bar)

	_mode_button = OptionButton.new()
	_mode_button.custom_minimum_size = Vector2(210, 64)
	_mode_button.add_item("Battle Royale")
	_mode_button.add_item("Entrenamiento")
	_mode_button.add_theme_stylebox_override("normal", _make_style(Color(0.14, 0.12, 0.22, 1.0), Color(0.45, 0.25, 0.75, 0.85)))
	bottom_bar.add_child(_mode_button)

	_play_button = Button.new()
	_play_button.text = "JUGAR"
	_play_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_play_button.custom_minimum_size = Vector2(0, 68)
	_play_button.add_theme_font_size_override("font_size", 24)
	_play_button.add_theme_stylebox_override("normal", _make_style(Color(0.48, 0.14, 0.92, 1.0), Color(0.88, 0.60, 1.0, 1.0)))
	_play_button.pressed.connect(_on_play_pressed)
	bottom_bar.add_child(_play_button)

func _make_style(bg: Color, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(14)
	return sb

func _on_play_pressed() -> void:
	if ResourceLoader.exists("res://Main.tscn"):
		get_tree().change_scene_to_file("res://Main.tscn")
	else:
		_status_label.text = "SOLO LOBBY (SIN MAPA AÚN)"

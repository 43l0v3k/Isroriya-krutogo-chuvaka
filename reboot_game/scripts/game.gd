extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")

var world_root: Node3D
var player
var ui_layer: CanvasLayer
var status_label: Label
var hint_label: Label
var story_label: Label
var overlay: PanelContainer
var overlay_title: Label
var overlay_text: Label
var overlay_button: Button
var day_button: Button
var phone_button: Button
var bike_button: Button
var interact_button: Button
var nearest_npc: Node3D
var game_mode: String = "intro"
var camp_day: int = 1
var camp_task_done: bool = false
var camp_task_id: String = "sports"
var cutscene_index: int = 0
var relationship_choice: String = ""
var speaker_quest_stage: int = 0
var cucumber_quest_stage: int = 0
var lollipop_quest_stage: int = 0
var bike_mode: bool = false
var bike_visual: Node3D
var current_overlay_action: String = "cutscene"

var intro_cards: Array[Dictionary] = [
	{"title":"Переезд на юг","text":"Демьян вместе с папой едет в Краснодар перевезти вещи. За окном постепенно меняются пейзажи. Это пока только поездка — новая жизнь начнётся позже."},
	{"title":"Снова дома","text":"После поездки Демьян возвращается домой. Впереди — сборы и отъезд в детский лагерь вместе с друзьями-боксёрами."},
	{"title":"Дорога в лагерь","text":"Демьян приезжает в лагерь «Эллада» в селе Пляхо. Начинаются четырнадцать игровых дней. Телефон пока недоступен."}
]

var camp_task_names: Dictionary = {
	"sports": "Принеси мячи на спортивную площадку",
	"stage": "Помоги подготовить сцену",
	"garden": "Помоги привести в порядок территорию"
}

var camp_day_events: Array[String] = [
	"Знакомство с лагерем и распределение по комнатам.",
	"Первое общее мероприятие и знакомство с отрядом.",
	"Командное задание на территории лагеря.",
	"Спортивный день и общение с друзьями-боксёрами.",
	"Подготовка небольшого выступления отряда.",
	"Выходной вечер. Можно позвонить маме.",
	"Выходной день и спокойный отдых. Вечером доступен звонок маме.",
	"Новая неделя: командная игра и задание от вожатого.",
	"Поиск подсказок для лагерного конкурса.",
	"День отрядных соревнований.",
	"Общее мероприятие и разговор с друзьями.",
	"Подготовка к завершению смены.",
	"Выходной вечер. Можно позвонить маме.",
	"Последний день лагеря, итоговое мероприятие и грамота."
]

var after_camp_cards: Array[Dictionary] = [
	{"title":"Грамота","text":"Четырнадцатый день заканчивается. Демьян получает грамоту за лагерную смену."},
	{"title":"У дяди и тёти","text":"После лагеря Демьян уезжает с дядей и тётей к ним домой."},
	{"title":"Новый знакомый","text":"В гостях Демьян знакомится с другом и проводит время с двоюродной сестрой Викой."},
	{"title":"Родители приехали","text":"Позже приезжают мама и папа. Семья готовится к переезду в ЖК «История»."},
	{"title":"Новый дом","text":"Машина приезжает в ЖК «История». Впереди — новый двор, новая школа и новые знакомства."},
	{"title":"Одноклассники","text":"Демьян знакомится с ребятами из класса и Ариной. После этой сцены начинается свободное исследование Южного."}
]

func _ready() -> void:
	_setup_input()
	_build_ui()
	_build_player()
	_build_world("camp")
	_show_card(intro_cards[0], "intro")

func _setup_input() -> void:
	_add_key_action("move_forward", KEY_W)
	_add_key_action("move_back", KEY_S)
	_add_key_action("move_left", KEY_A)
	_add_key_action("move_right", KEY_D)
	_add_key_action("jump", KEY_SPACE)
	_add_key_action("sprint", KEY_SHIFT)
	_add_key_action("interact", KEY_E)
	_add_key_action("move_forward", KEY_UP)
	_add_key_action("move_back", KEY_DOWN)
	_add_key_action("move_left", KEY_LEFT)
	_add_key_action("move_right", KEY_RIGHT)

func _add_key_action(action_name: String, key: int) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	var event := InputEventKey.new()
	event.physical_keycode = key
	InputMap.action_add_event(action_name, event)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Demyan"
	player.set_script(PLAYER_SCRIPT)
	var collider := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.75
	collider.shape = capsule
	collider.position.y = 0.9
	player.add_child(collider)

	_build_humanoid_visual(player, Color(0.12, 0.28, 0.62), true)
	bike_visual = _build_bicycle_visual(player)

	var pivot := Node3D.new()
	pivot.name = "CameraPivot"
	pivot.position.y = 1.45
	pivot.rotation.x = deg_to_rad(-8.0)
	player.add_child(pivot)
	var camera := Camera3D.new()
	camera.name = "Camera3D"
	camera.position = Vector3(0.0, 1.15, 5.8)
	camera.rotation.x = deg_to_rad(-10.0)
	camera.fov = 72.0
	camera.current = true
	pivot.add_child(camera)
	add_child(player)
	# Назначаем активную камеру уже после входа узла в дерево сцены.
	camera.current = true
	camera.make_current()
	camera.global_position = player.global_position + Vector3(0.0, 2.45, 5.8)
	camera.look_at(player.global_position + Vector3(0.0, 1.0, 0.0), Vector3.UP)
	player.can_move = false

func _build_ui() -> void:
	ui_layer = CanvasLayer.new()
	add_child(ui_layer)

	var hud := VBoxContainer.new()
	hud.position = Vector2(18, 16)
	hud.custom_minimum_size = Vector2(390, 120)
	ui_layer.add_child(hud)

	status_label = Label.new()
	status_label.add_theme_font_size_override("font_size", 22)
	hud.add_child(status_label)
	story_label = Label.new()
	story_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story_label.custom_minimum_size = Vector2(370, 48)
	story_label.add_theme_font_size_override("font_size", 16)
	hud.add_child(story_label)
	hint_label = Label.new()
	hint_label.add_theme_font_size_override("font_size", 17)
	hud.add_child(hint_label)

	var right_panel := VBoxContainer.new()
	right_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	right_panel.position = Vector2(-210, 18)
	right_panel.custom_minimum_size = Vector2(190, 0)
	ui_layer.add_child(right_panel)

	var camera_less := Button.new()
	camera_less.text = "Камера −"
	camera_less.pressed.connect(func(): player.adjust_camera_sensitivity(-0.0005))
	right_panel.add_child(camera_less)
	var camera_more := Button.new()
	camera_more.text = "Камера +"
	camera_more.pressed.connect(func(): player.adjust_camera_sensitivity(0.0005))
	right_panel.add_child(camera_more)

	day_button = Button.new()
	day_button.text = "Завершить день"
	day_button.pressed.connect(_on_advance_day)
	right_panel.add_child(day_button)
	phone_button = Button.new()
	phone_button.text = "YPhone"
	phone_button.pressed.connect(_on_phone_call)
	right_panel.add_child(phone_button)
	phone_button.visible = false
	bike_button = Button.new()
	bike_button.text = "Велосипед: сесть"
	bike_button.pressed.connect(_toggle_bike)
	right_panel.add_child(bike_button)
	bike_button.visible = false

	interact_button = Button.new()
	interact_button.text = "E — взаимодействовать"
	interact_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	interact_button.position = Vector2(-250, -76)
	interact_button.custom_minimum_size = Vector2(230, 52)
	interact_button.pressed.connect(_on_interact_button)
	ui_layer.add_child(interact_button)
	interact_button.visible = false

	overlay = PanelContainer.new()
	overlay.set_anchors_preset(Control.PRESET_CENTER)
	overlay.position = Vector2(-300, -170)
	overlay.custom_minimum_size = Vector2(600, 340)
	ui_layer.add_child(overlay)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 14)
	overlay.add_child(content)
	overlay_title = Label.new()
	overlay_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	overlay_title.add_theme_font_size_override("font_size", 28)
	content.add_child(overlay_title)
	overlay_text = Label.new()
	overlay_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	overlay_text.custom_minimum_size = Vector2(550, 190)
	overlay_text.add_theme_font_size_override("font_size", 19)
	content.add_child(overlay_text)
	overlay_button = Button.new()
	overlay_button.text = "Продолжить"
	overlay_button.pressed.connect(_on_overlay_button)
	content.add_child(overlay_button)

	var joystick := Control.new()
	joystick.set_script(load("res://scripts/mobile_joystick.gd"))
	joystick.name = "MobileJoystick"
	joystick.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	joystick.position = Vector2(24, -194)
	joystick.moved.connect(func(direction: Vector2): player.set_mobile_move_vector(direction))
	ui_layer.add_child(joystick)
	_add_touch_button("БЕГ", Vector2(-158, -88), "sprint", true)
	_add_touch_button("ПРЫЖОК", Vector2(-158, -178), "jump", true)

func _add_touch_button(caption: String, offset: Vector2, action_name: String, right_side: bool = false) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(86, 70)
	button.add_theme_font_size_override("font_size", 17)
	if right_side:
		button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	else:
		button.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	button.position = offset
	button.button_down.connect(func(): Input.action_press(action_name))
	button.button_up.connect(func(): Input.action_release(action_name))
	ui_layer.add_child(button)

func _process(_delta: float) -> void:
	if game_mode == "free_roam" or game_mode == "camp":
		_update_nearest_npc()
		if Input.is_action_just_pressed("interact"):
			_on_interact_button()
		if game_mode == "camp":
			_update_camp_hud()
		else:
			phone_button.visible = true
			phone_button.text = "YPhone"
			bike_button.visible = true
	else:
		interact_button.visible = false

func _update_nearest_npc() -> void:
	nearest_npc = null
	var best_distance := 3.2
	for npc in get_tree().get_nodes_in_group("interactables"):
		if not is_instance_valid(npc):
			continue
		var distance: float = player.global_position.distance_to(npc.global_position)
		if distance < best_distance:
			best_distance = distance
			nearest_npc = npc
	interact_button.visible = nearest_npc != null and game_mode in ["free_roam", "camp"]
	if nearest_npc:
		hint_label.text = "Рядом: " + str(nearest_npc.get_meta("display_name", "Персонаж")) + " — нажми E"
	else:
		hint_label.text = "WASD — движение · мышь — камера · E — разговор"

func _show_card(card: Dictionary, mode: String) -> void:
	if mode in ["intro", "after_camp", "camp_finish"]:
		game_mode = mode
	current_overlay_action = mode
	player.can_move = false
	overlay.visible = true
	overlay_title.text = str(card.get("title", ""))
	overlay_text.text = str(card.get("text", ""))
	overlay_button.text = "Продолжить"
	day_button.visible = false
	phone_button.visible = false
	bike_button.visible = false
	interact_button.visible = false
	status_label.text = "ИСТОРИЯ КРУТОГО ЧУВАКА"
	story_label.text = "Сюжетная сцена"
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _on_overlay_button() -> void:
	if current_overlay_action == "intro":
		cutscene_index += 1
		if cutscene_index < intro_cards.size():
			_show_card(intro_cards[cutscene_index], "intro")
		else:
			_start_camp()
	elif current_overlay_action == "after_camp":
		cutscene_index += 1
		if cutscene_index < after_camp_cards.size():
			_show_card(after_camp_cards[cutscene_index], "after_camp")
		else:
			_start_free_roam()
	elif current_overlay_action == "dialogue":
		overlay.visible = false
		player.can_move = true
	elif current_overlay_action == "phone":
		overlay.visible = false
		player.can_move = true
	elif current_overlay_action == "choice":
		_show_choice_buttons()
	elif current_overlay_action == "choice_result":
		overlay.visible = false
		player.can_move = true
	elif current_overlay_action == "camp_finish":
		cutscene_index = 0
		_show_card(after_camp_cards[0], "after_camp")

func _start_camp() -> void:
	game_mode = "camp"
	camp_day = 1
	camp_task_done = false
	camp_task_id = _camp_task_for_day()
	_build_world("camp")
	player.global_position = Vector3(0, 0.2, 5)
	player.can_move = true
	overlay.visible = false
	day_button.visible = true
	phone_button.visible = false
	status_label.text = "ЭЛЛАДА · ДЕНЬ 1 ИЗ 14"
	story_label.text = "Познакомься с лагерем и выполни небольшие задания. Телефон пока недоступен."
	_update_camp_hud()

func _update_camp_hud() -> void:
	day_button.visible = true
	day_button.disabled = not camp_task_done
	day_button.text = "День завершён" if camp_task_done else "Сначала выполни задание"
	status_label.text = "ЭЛЛАДА · ДЕНЬ %d ИЗ 14" % camp_day
	var weekend := camp_day in [6, 7, 13, 14]
	phone_button.visible = weekend
	if weekend:
		phone_button.text = "Позвонить маме"
		story_label.text = "ЗАДАНИЕ: %s. %s Вечером можно позвонить маме." % [str(camp_task_names[camp_task_id]), camp_day_events[camp_day - 1]]
	else:
		phone_button.text = "Телефон недоступен"
		story_label.text = "ЗАДАНИЕ: %s. %s Телефона пока нет." % [str(camp_task_names[camp_task_id]), camp_day_events[camp_day - 1]]

func _on_advance_day() -> void:
	if game_mode != "camp" or not camp_task_done:
		return
	camp_day += 1
	camp_task_done = false
	camp_task_id = _camp_task_for_day()
	if camp_day > 14:
		_finish_camp()
	else:
		_build_world("camp")
		player.global_position = Vector3(0, 0.2, 5)
		_update_camp_hud()

func _camp_task_for_day() -> String:
	match (camp_day - 1) % 3:
		0: return "sports"
		1: return "stage"
		_: return "garden"

func _on_phone_call() -> void:
	if game_mode == "camp" and camp_day in [6, 7, 13, 14]:
		_show_card({"title":"Звонок маме","text":"Демьян звонит маме и рассказывает, как проходит лагерная смена. После разговора можно продолжить вечер."}, "phone")
	elif game_mode == "free_roam":
		_show_card({"title":"YPhone","text":"Главный экран телефона (пока интерфейс-заглушка):\n\n• Карта района\n• Сообщения и контакты\n• Камера\n• Объявления\n• Настройки\n\nВ следующих версиях приложения получат работающие экраны."}, "phone")

func _finish_camp() -> void:
	game_mode = "camp_finish"
	player.can_move = false
	day_button.visible = false
	phone_button.visible = false
	_show_card({"title":"Лагерная смена завершена","text":"Демьян получает грамоту. Впереди поездка к дяде и тёте, знакомство с другом и встреча с Викой."}, "camp_finish")

func _start_free_roam() -> void:
	game_mode = "free_roam"
	_build_world("south")
	player.global_position = Vector3(0, 0.2, 7)
	player.can_move = true
	bike_mode = false
	player.riding_bike = false
	overlay.visible = false
	day_button.visible = false
	phone_button.visible = true
	phone_button.text = "YPhone"
	bike_button.visible = true
	bike_button.text = "Велосипед: сесть"
	status_label.text = "ЮЖНЫЙ · СВОБОДНОЕ ИССЛЕДОВАНИЕ"
	story_label.text = "Главная история начинается."
	_refresh_story_objective()
	hint_label.text = "WASD — движение · мышь — камера · E — взаимодействие"

func _toggle_bike() -> void:
	if game_mode != "free_roam":
		return
	bike_mode = not bike_mode
	player.riding_bike = bike_mode
	if bike_visual:
		bike_visual.visible = bike_mode
	bike_button.text = "Слезть с велосипеда" if bike_mode else "Велосипед: сесть"
	story_label.text = "Ты едешь на велосипеде. Камера и скорость переключены." if bike_mode else "Ты идёшь пешком."

func _on_interact_button() -> void:
	if game_mode == "camp":
		if nearest_npc == null:
			return
		var camp_id := str(nearest_npc.get_meta("npc_id", ""))
		if camp_id == "camp_" + camp_task_id:
			if not camp_task_done:
				camp_task_done = true
				_show_dialogue("Задание выполнено", "Готово! Ты помог лагерю. Теперь можно завершить день.")
				_update_camp_hud()
			else:
				_show_dialogue("Вожатый", "На сегодня задание уже выполнено. Можешь отдохнуть.")
		elif camp_id.begins_with("camp_"):
			_show_dialogue(str(nearest_npc.get_meta("display_name", "Лагерь")), "Это понадобится в другой день. Сейчас задание: " + str(camp_task_names[camp_task_id]) + ".")
		else:
			_show_dialogue(str(nearest_npc.get_meta("display_name", "Вожатый")), "Не забудь выполнить задание дня, прежде чем идти спать.")
		return
	if game_mode != "free_roam" or nearest_npc == null:
		return
	var npc_id := str(nearest_npc.get_meta("npc_id", ""))
	_interact_npc(npc_id)

func _interact_npc(npc_id: String) -> void:
	match npc_id:
		"arina":
			_show_dialogue("Арина", "Привет! Пойдём, покажу тебе двор. Тут много мест, которые стоит изучить.")
		"sofa":
			if relationship_choice == "":
				_show_choice()
			elif relationship_choice == "sofa":
				_show_dialogue("Софа", "Спасибо, что поговорил со мной честно. Надеюсь, мы сможем нормально общаться.")
			else:
				_show_dialogue("Софа", "Мне нужно немного времени. Давай пока просто не будем ссориться.")
		"arseniy":
			if speaker_quest_stage == 0:
				speaker_quest_stage = 1
				_show_dialogue("Арсений", "Ты про колонку? Я кое-что знаю. Лучше спроси ещё Игоря.")
			elif speaker_quest_stage == 1:
				_show_dialogue("Арсений", "Я тогда был рядом, но сначала поговори с Игорем.")
			else:
				_show_dialogue("Арсений", "Мы уже разобрались с колонкой. Надо было сразу поговорить.")
		"igor":
			if speaker_quest_stage < 2:
				speaker_quest_stage = 2
				_show_dialogue("Игорь", "Ладно, признаюсь: мы с Арсением забрали колонку. Надо было спросить разрешения. Давай вернём её.")
			else:
				_show_dialogue("Игорь", "Колонку можно забрать. Мы поняли, что поступили неправильно.")
		"classmate":
			_show_dialogue("Одноклассник", "Слышал, ты недавно переехал. Осваивайся! Тут ещё много интересного.")
		"cucumber":
			if cucumber_quest_stage == 0:
				cucumber_quest_stage = 1
				_show_dialogue("Клан огурцов", "Так это ты взял нашу вещь? Давай спокойно разберёмся и верни то, что не твоё.")
			elif cucumber_quest_stage == 1:
				cucumber_quest_stage = 2
				_show_dialogue("Клан огурцов", "Ладно, ты признал ошибку и вернул вещь. Попробуем закончить спор мирно.")
			else:
				_show_dialogue("Клан огурцов", "Похоже, теперь можно жить без ссор. Перемирие!")
		"eggplant":
			_show_dialogue("Клан баклажанов", "Своих не бросаем, но чужие вещи брать нельзя. Разберись с кланом огурцов по-честному.")
		"shop":
			if lollipop_quest_stage == 0:
				lollipop_quest_stage = 1
				_show_dialogue("Магазин", "Кажется, ты забыл оплатить чупа-чупс. Лучше исправить эту историю.")
			elif lollipop_quest_stage == 1:
				lollipop_quest_stage = 2
				_show_dialogue("Магазин", "Спасибо, что признал ошибку и решил оплатить покупку. Вопрос закрыт.")
			else:
				_show_dialogue("Магазин", "Покупки оплачены. Добро пожаловать!")
		"speaker":
			if speaker_quest_stage < 2:
				_show_dialogue("Колонка", "Это та самая колонка. Сначала выясни, что знают Арсений и Игорь.")
			elif speaker_quest_stage == 2:
				speaker_quest_stage = 3
				_show_dialogue("Колонка", "Колонка возвращена. История с пропажей наконец-то закончилась.")
			else:
				_show_dialogue("Колонка", "Колонка снова у тебя. Береги свои вещи.")
		"sviti_fox":
			_show_dialogue("Свити Фокс", "Привет! Я заглянула в Южный. Покажешь, что здесь интересного?")
		"diana_rider":
			_show_dialogue("Диана Райдер", "Привет! Двор уютный. Здесь явно найдётся место для новых историй.")
		"mellstroy":
			_show_dialogue("Меллстрой", "Ну что, как район? Надеюсь, сегодня без скандалов — просто гуляем и общаемся.")
		"syenduk":
			_show_dialogue("Сыендук — мини-концерт", "Эй, народ, GTA шесть уже на горизонте!\nНовый город, новый сюжет,\nмы ждём, когда дороги позовут!\n\n*Сыендук заканчивает шуточный куплет и кланяется.*")
		_:
			_show_dialogue("Сосед", "Привет! Рад знакомству.")
	_refresh_story_objective()

func _refresh_story_objective() -> void:
	if game_mode != "free_roam":
		return
	if speaker_quest_stage == 0:
		story_label.text = "ЗАДАНИЕ: поговори с Арсением о пропавшей колонке."
	elif speaker_quest_stage == 1:
		story_label.text = "ЗАДАНИЕ: найди Игоря и выясни, что случилось с колонкой."
	elif speaker_quest_stage == 2:
		story_label.text = "ЗАДАНИЕ: подойди к колонке во дворе и забери её."
	elif cucumber_quest_stage < 2:
		story_label.text = "ЗАДАНИЕ: уладь спор с кланом огурцов и верни чужую вещь."
	elif lollipop_quest_stage < 2:
		story_label.text = "ЗАДАНИЕ: зайди в магазин и исправь историю с чупа-чупсом."
	else:
		story_label.text = "ЗАДАНИЕ: исследуй Южный, общайся с друзьями и открывай новые истории."

func _show_dialogue(character: String, line: String) -> void:
	_show_card({"title":character, "text":line}, "dialogue")

func _show_choice() -> void:
	game_mode = "free_roam"
	current_overlay_action = "choice"
	player.can_move = false
	overlay.visible = true
	overlay_title.text = "Софа хочет тебе кое-что сказать"
	overlay_text.text = "Софа признаётся, что ты ей нравишься. Как ответит Демьян?"
	overlay_button.text = "Выбрать Арину"
	overlay_button.pressed.disconnect(_on_overlay_button)
	overlay_button.pressed.connect(_choose_arina)
	_add_second_choice_button()

func _add_second_choice_button() -> void:
	var content := overlay.get_child(0) as VBoxContainer
	var old := content.get_node_or_null("ChooseSofa")
	if old:
		old.queue_free()
	var button := Button.new()
	button.name = "ChooseSofa"
	button.text = "Выбрать Софу"
	button.pressed.connect(_choose_sofa)
	content.add_child(button)

func _show_choice_buttons() -> void:
	pass

func _choose_arina() -> void:
	relationship_choice = "arina"
	_finish_choice("Демьян выбирает Арину. Софа расстроена, и некоторые одноклассники сначала поддерживают её. Теперь важно не отвечать грубостью и постараться сохранить нормальные отношения.")

func _choose_sofa() -> void:
	relationship_choice = "sofa"
	_finish_choice("Демьян выбирает Софу. Арина расстроена и немного отдаляется. Теперь важно честно поговорить с ней и не превращать ситуацию в ссору.")

func _finish_choice(result_text: String) -> void:
	var content := overlay.get_child(0) as VBoxContainer
	var second := content.get_node_or_null("ChooseSofa")
	if second:
		second.queue_free()
	overlay_button.pressed.disconnect(_choose_arina)
	overlay_button.pressed.connect(_on_overlay_button)
	current_overlay_action = "choice_result"
	overlay_title.text = "Решение принято"
	overlay_text.text = result_text
	overlay_button.text = "Продолжить"

func _build_world(kind: String) -> void:
	if world_root and is_instance_valid(world_root):
		world_root.queue_free()
	world_root = Node3D.new()
	world_root.name = "World_" + kind
	add_child(world_root)
	_create_environment()
	_add_box(world_root, "Ground", Vector3(0, -0.2, 0), Vector3(100, 0.4, 100), Color(0.30, 0.48, 0.27))
	_add_box(world_root, "Path", Vector3(0, 0.02, 0), Vector3(5, 0.08, 65), Color(0.55, 0.55, 0.52), false)
	if kind == "camp":
		_build_camp()
	else:
		_build_south()
	nearest_npc = null

func _create_environment() -> void:
	var world_env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.72, 0.78, 0.86)
	environment.ambient_light_energy = 0.95
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_exposure = 1.08
	environment.tonemap_white = 5.0
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.68, 0.75, 0.82)
	environment.fog_density = 0.0018
	world_env.environment = environment
	world_root.add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -30, 0)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 90.0
	world_root.add_child(sun)

func _build_camp() -> void:
	# Художественная реконструкция «Эллады» по открытым описаниям:
	# расположение корпусов условное, не является точной схемой территории.
	_add_box(world_root, "ElladaDormA", Vector3(-15, 3.5, -13), Vector3(13, 7, 9), Color(0.82, 0.76, 0.65))
	_add_box(world_root, "ElladaDormB", Vector3(15, 3.5, -13), Vector3(13, 7, 9), Color(0.76, 0.82, 0.78))
	_add_box(world_root, "ElladaAdmin", Vector3(-20, 2.2, 5), Vector3(9, 4.4, 7), Color(0.82, 0.72, 0.58))
	_add_box(world_root, "ElladaMedical", Vector3(20, 2.2, 5), Vector3(9, 4.4, 7), Color(0.83, 0.84, 0.79))
	_add_box(world_root, "ElladaDining", Vector3(0, 2.5, -27), Vector3(17, 5, 10), Color(0.85, 0.81, 0.69))
	_add_box(world_root, "SummerHouseA", Vector3(-22, 1.5, -27), Vector3(6, 3, 5), Color(0.73, 0.62, 0.47))
	_add_box(world_root, "SummerHouseB", Vector3(22, 1.5, -27), Vector3(6, 3, 5), Color(0.73, 0.62, 0.47))
	_add_box(world_root, "SummerHouseC", Vector3(-23, 1.5, -17), Vector3(6, 3, 5), Color(0.73, 0.62, 0.47))
	# Открытый бассейн и площадка для командных игр.
	_add_box(world_root, "PoolRim", Vector3(0, 0.18, 15), Vector3(24, 0.36, 13), Color(0.82, 0.84, 0.80), false)
	_add_box(world_root, "PoolWater", Vector3(0, 0.20, 15), Vector3(21, 0.12, 10), Color(0.12, 0.55, 0.72), false)
	_add_box(world_root, "SportsCourt", Vector3(-22, 0.04, 19), Vector3(18, 0.1, 13), Color(0.65, 0.39, 0.31), false)
	_add_box(world_root, "MultiSportField", Vector3(20, 0.04, -1), Vector3(23, 0.1, 15), Color(0.25, 0.48, 0.31), false)
	_add_box(world_root, "AmphitheatreStage", Vector3(0, 0.35, -2), Vector3(12, 0.7, 5), Color(0.55, 0.48, 0.40), false)
	for row in range(4):
		_add_box(world_root, "AmphiBench%d" % row, Vector3(0, 0.45 + row * 0.28, 2 + row * 1.7), Vector3(16, 0.35, 0.65), Color(0.66, 0.61, 0.53), false)
	_add_npc("Counselor", "Вожатый", Vector3(0, 0, 8), Color(0.9, 0.65, 0.2))
	_add_npc("CampFriend", "Друг из лагеря", Vector3(-4, 0, -2), Color(0.2, 0.6, 0.8))
	_add_npc("CampFriend2", "Друг-боксёр", Vector3(4, 0, -3), Color(0.75, 0.3, 0.3))
	_add_interactable_prop("camp_sports", "Спортивная площадка", Vector3(-8, 0, 10), Color(0.95, 0.55, 0.12))
	_add_interactable_prop("camp_stage", "Сцена", Vector3(8, 0, -2), Color(0.25, 0.55, 0.9))
	_add_interactable_prop("camp_garden", "Сад", Vector3(0, 0, 22), Color(0.25, 0.75, 0.35))
	_add_trees()
	for i in range(6):
		var x := -27.0 + float(i) * 10.8
		_add_tree_at(Vector3(x, 0, -36))
		_add_tree_at(Vector3(x, 0, 34))

func _build_south() -> void:
	# Одна из многоэтажек — обобщённый образ дома героя, без точного адреса.
	_build_apartment_tower(Vector3(-19, 0, -15), 6, Color(0.82, 0.72, 0.58))
	_add_box(world_root, "ApartmentBlockB", Vector3(19, 8, -18), Vector3(14, 16, 12), Color(0.75, 0.79, 0.82))
	_add_box(world_root, "ApartmentBlockC", Vector3(-21, 6, 20), Vector3(12, 12, 12), Color(0.83, 0.73, 0.67))
	_add_box(world_root, "Shop", Vector3(15, 1.8, 15), Vector3(8, 3.6, 7), Color(0.76, 0.68, 0.42))
	_add_box(world_root, "Playground", Vector3(0, 0.05, -5), Vector3(12, 0.1, 9), Color(0.55, 0.49, 0.37), false)
	_add_box(world_root, "BikeArea", Vector3(-10, 0.05, 10), Vector3(9, 0.1, 6), Color(0.4, 0.43, 0.42), false)
	_add_npc("arina", "Арина", Vector3(-4, 0, 4), Color(0.85, 0.35, 0.58))
	_add_npc("sofa", "Софа", Vector3(4, 0, 5), Color(0.75, 0.45, 0.72))
	_add_npc("arseniy", "Арсений", Vector3(-7, 0, -2), Color(0.25, 0.55, 0.82))
	_add_npc("igor", "Игорь", Vector3(7, 0, -3), Color(0.85, 0.48, 0.25))
	_add_npc("classmate", "Одноклассник", Vector3(0, 0, 11), Color(0.35, 0.68, 0.45))
	_add_npc("cucumber", "Клан огурцов", Vector3(13, 0, -2), Color(0.3, 0.7, 0.3))
	_add_npc("eggplant", "Клан баклажанов", Vector3(-14, 0, -1), Color(0.48, 0.25, 0.62))
	_add_npc("shop", "Магазин", Vector3(15, 0, 10), Color(0.9, 0.8, 0.35))
	_add_npc("speaker", "Колонка", Vector3(9, 0, 8), Color(0.15, 0.15, 0.18))
	# Гостевые персонажи — дружеские камео в свободном исследовании.
	_add_npc("sviti_fox", "Свити Фокс", Vector3(-12, 0, 9), Color(0.42, 0.24, 0.68))
	_add_npc("diana_rider", "Диана Райдер", Vector3(12, 0, -11), Color(0.20, 0.58, 0.72))
	_add_npc("mellstroy", "Меллстрой", Vector3(-2, 0, -13), Color(0.68, 0.68, 0.72))
	_add_npc("syenduk", "Сыендук", Vector3(3, 0, 15), Color(0.82, 0.48, 0.20))
	_add_trees()

func _build_apartment_tower(origin: Vector3, floors: int, wall_color: Color) -> void:
	var height := float(floors) * 3.0
	_add_box(world_root, "HeroApartmentBuilding", origin + Vector3(0, height * 0.5, 0), Vector3(14, height, 12), wall_color)
	# Окна на переднем и заднем фасадах, балконы и межэтажные пояса.
	for floor_index in range(floors):
		var y := 1.9 + float(floor_index) * 3.0
		for column in range(4):
			var x := origin.x - 5.0 + float(column) * 3.3
			_add_box(world_root, "TowerFrontWindow_%d_%d" % [floor_index, column], Vector3(x, y, origin.z - 6.08), Vector3(1.35, 1.25, 0.12), Color(0.20, 0.38, 0.49), false)
			_add_box(world_root, "TowerBackWindow_%d_%d" % [floor_index, column], Vector3(x, y, origin.z + 6.08), Vector3(1.35, 1.25, 0.12), Color(0.20, 0.38, 0.49), false)
			if column in [1, 3] and floor_index > 0:
				_add_box(world_root, "BalconyFloor_%d_%d" % [floor_index, column], Vector3(x, y - 0.85, origin.z - 6.8), Vector3(2.4, 0.16, 1.5), Color(0.67, 0.66, 0.62), false)
				_add_box(world_root, "BalconyRail_%d_%d" % [floor_index, column], Vector3(x, y - 0.25, origin.z - 7.48), Vector3(2.3, 0.9, 0.12), Color(0.72, 0.74, 0.72), false)
		_add_box(world_root, "FloorBand_%d" % floor_index, Vector3(origin.x, 0.35 + float(floor_index) * 3.0, origin.z - 6.11), Vector3(14.1, 0.10, 0.12), Color(0.70, 0.66, 0.59), false)
	# Кровля, парапет, входная группа и ступени.
	_add_box(world_root, "TowerRoof", origin + Vector3(0, height + 0.18, 0), Vector3(14.5, 0.36, 12.5), Color(0.38, 0.39, 0.39), false)
	_add_box(world_root, "TowerRoofParapetFront", origin + Vector3(0, height + 0.75, -5.95), Vector3(14.4, 0.8, 0.22), Color(0.69, 0.66, 0.61), false)
	_add_box(world_root, "TowerEntranceDoor", Vector3(origin.x, 1.1, origin.z - 6.12), Vector3(1.4, 2.2, 0.14), Color(0.25, 0.20, 0.16), false)
	_add_box(world_root, "TowerEntranceCanopy", origin + Vector3(0, 2.7, -6.9), Vector3(4.5, 0.25, 1.8), Color(0.45, 0.45, 0.43), false)
	_add_box(world_root, "TowerEntranceStep1", origin + Vector3(0, 0.12, -7.0), Vector3(4.2, 0.24, 1.4), Color(0.58, 0.57, 0.54), false)
	_add_box(world_root, "TowerEntranceStep2", origin + Vector3(0, 0.24, -7.55), Vector3(3.6, 0.24, 0.8), Color(0.62, 0.61, 0.58), false)
	_add_box(world_root, "TowerFrontPath", origin + Vector3(0, 0.03, -12.0), Vector3(5.5, 0.08, 9.0), Color(0.55, 0.54, 0.51), false)
	# Дворовые детали: лавочка, урна и кусты у фасада.
	_add_box(world_root, "TowerBenchSeat", origin + Vector3(-5.0, 0.55, -10.0), Vector3(2.2, 0.16, 0.55), Color(0.42, 0.25, 0.13), false)
	_add_box(world_root, "TowerBenchBack", origin + Vector3(-5.0, 1.0, -10.25), Vector3(2.2, 0.75, 0.14), Color(0.42, 0.25, 0.13), false)
	_add_box(world_root, "TowerBin", origin + Vector3(5.0, 0.55, -9.5), Vector3(0.75, 1.1, 0.75), Color(0.28, 0.34, 0.31), false)
	for bush_index in range(5):
		var bush_x := origin.x - 5.5 + float(bush_index) * 2.7
		var bush := MeshInstance3D.new()
		var bush_mesh := SphereMesh.new()
		bush_mesh.radius = 0.65
		bush_mesh.height = 1.0
		bush.mesh = bush_mesh
		bush.position = Vector3(bush_x, 0.45, origin.z - 8.4)
		var bush_material := StandardMaterial3D.new()
		bush_material.albedo_color = Color(0.16, 0.38, 0.18)
		bush.material_override = bush_material
		world_root.add_child(bush)

func _add_tree_at(pos: Vector3) -> void:
	_add_box(world_root, "PineTrunk", pos + Vector3(0, 1.5, 0), Vector3(0.55, 3.0, 0.55), Color(0.32, 0.2, 0.12), false)
	var crown := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = 2.0
	cone.height = 5.5
	crown.mesh = cone
	crown.position = pos + Vector3(0, 4.1, 0)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.13, 0.34, 0.20)
	crown.material_override = material
	world_root.add_child(crown)

func _add_interactable_prop(npc_id: String, display_name: String, pos: Vector3, tint: Color) -> void:
	var prop := Node3D.new()
	prop.name = npc_id
	prop.position = pos
	prop.add_to_group("interactables")
	prop.set_meta("npc_id", npc_id)
	prop.set_meta("display_name", display_name)
	var mesh := MeshInstance3D.new()
	var crate := BoxMesh.new()
	crate.size = Vector3(1.0, 0.8, 1.0)
	mesh.mesh = crate
	mesh.position.y = 0.45
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.emission_enabled = true
	material.emission = tint * 0.22
	mesh.material_override = material
	prop.add_child(mesh)
	var marker := MeshInstance3D.new()
	var marker_mesh := SphereMesh.new()
	marker_mesh.radius = 0.22
	marker_mesh.height = 0.44
	marker.mesh = marker_mesh
	marker.position.y = 1.25
	var marker_material := StandardMaterial3D.new()
	marker_material.albedo_color = Color(1.0, 0.9, 0.25)
	marker_material.emission_enabled = true
	marker_material.emission = Color(0.8, 0.55, 0.08)
	marker.material_override = marker_material
	prop.add_child(marker)
	world_root.add_child(prop)

func _add_npc(npc_id: String, display_name: String, pos: Vector3, tint: Color) -> void:
	var npc := Node3D.new()
	npc.name = "NPC_" + npc_id
	npc.position = pos
	npc.add_to_group("interactables")
	npc.set_meta("npc_id", npc_id)
	npc.set_meta("display_name", display_name)
	_build_humanoid_visual(npc, tint, false)
	world_root.add_child(npc)



func _build_bicycle_visual(parent: Node3D) -> Node3D:
	var bike := Node3D.new()
	bike.name = "BicycleVisual"
	bike.position = Vector3(0, -0.12, 0)
	parent.add_child(bike)
	bike.visible = false
	var wheel_material := StandardMaterial3D.new()
	wheel_material.albedo_color = Color(0.035, 0.04, 0.045)
	wheel_material.roughness = 0.95
	for z in [-0.82, 0.82]:
		var wheel := MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = 0.045
		torus.outer_radius = 0.48
		wheel.mesh = torus
		wheel.position = Vector3(0, 0.58, z)
		wheel.material_override = wheel_material
		bike.add_child(wheel)
		_add_rod_between(bike, Vector3(-0.02, 0.58, z), Vector3(0.02, 0.58, z), 0.045, Color(0.45, 0.46, 0.48))
	var frame := Color(0.78, 0.18, 0.12)
	var rear := Vector3(0, 0.58, 0.82)
	var front := Vector3(0, 0.58, -0.82)
	var crank := Vector3(0, 0.58, 0.08)
	var seat := Vector3(0, 1.05, 0.36)
	var handle := Vector3(0, 1.04, -0.57)
	_add_rod_between(bike, rear, crank, 0.055, frame)
	_add_rod_between(bike, crank, front, 0.055, frame)
	_add_rod_between(bike, rear, seat, 0.055, frame)
	_add_rod_between(bike, seat, crank, 0.055, frame)
	_add_rod_between(bike, seat, handle, 0.05, frame)
	_add_rod_between(bike, handle, front, 0.05, frame)
	_add_rod_between(bike, Vector3(0, 1.08, 0.34), Vector3(0, 1.13, 0.52), 0.07, Color(0.12, 0.12, 0.13))
	_add_rod_between(bike, handle + Vector3(-0.22, 0.02, 0), handle + Vector3(0.22, 0.02, 0), 0.035, Color(0.12, 0.12, 0.13))
	_add_rod_between(bike, crank + Vector3(0, 0, -0.16), crank + Vector3(0, 0, 0.16), 0.04, Color(0.12, 0.12, 0.13))
	return bike

func _add_rod_between(parent: Node3D, a: Vector3, b: Vector3, radius: float, tint: Color) -> void:
	var rod := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = a.distance_to(b)
	rod.mesh = mesh
	rod.position = (a + b) * 0.5
	rod.quaternion = Quaternion(Vector3.UP, (b - a).normalized())
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.72
	rod.material_override = material
	parent.add_child(rod)

func _build_humanoid_visual(parent: Node3D, shirt_color: Color, is_player: bool) -> void:
	var visual := Node3D.new()
	visual.name = "HumanoidVisual"
	parent.add_child(visual)
	var skin := Color(0.78, 0.59, 0.45)
	var pants := Color(0.12, 0.14, 0.19) if is_player else shirt_color.darkened(0.48)
	var hair := Color(0.10, 0.075, 0.055) if is_player else Color(0.16, 0.12, 0.09)
	_add_capsule_part(visual, "Torso", 0.52, 0.78, Vector3(0, 1.05, 0), shirt_color)
	_add_box_part(visual, "JacketFront", Vector3(0, 1.12, -0.19), Vector3(0.48, 0.52, 0.08), shirt_color.lightened(0.12))
	_add_capsule_part(visual, "Neck", 0.12, 0.22, Vector3(0, 1.58, 0), skin)
	_add_sphere_part(visual, "Head", 0.25, Vector3(0, 1.83, 0), skin)
	_add_sphere_part(visual, "Hair", 0.255, Vector3(0, 1.98, 0.015), hair)
	_add_box_part(visual, "HairFringe", Vector3(0, 1.88, -0.205), Vector3(0.34, 0.13, 0.12), hair)
	for side in [-1.0, 1.0]:
		var leg_x := side * 0.14
		var leg := _add_capsule_part(visual, "Leg", 0.105, 0.62, Vector3(leg_x, 0.43, 0), pants)
		leg.name = "LeftLeg" if side < 0.0 else "RightLeg"
		_add_box_part(visual, "Shoe", Vector3(leg_x, 0.12, -0.07), Vector3(0.22, 0.16, 0.38), Color(0.88, 0.87, 0.82) if is_player else Color(0.18, 0.17, 0.16))
		var arm := _add_capsule_part(visual, "Arm", 0.095, 0.58, Vector3(side * 0.34, 1.10, 0), shirt_color.darkened(0.08))
		arm.name = "LeftArm" if side < 0.0 else "RightArm"
		arm.rotation.z = side * deg_to_rad(-9.0)
		_add_sphere_part(visual, "Hand", 0.105, Vector3(side * 0.37, 0.78, 0), skin)
		_add_sphere_part(visual, "Ear", 0.055, Vector3(side * 0.245, 1.82, 0), skin)
	# Небольшие черты лица, чтобы персонажи не выглядели пустыми манекенами.
	_add_sphere_part(visual, "Eye", 0.035, Vector3(-0.09, 1.85, -0.224), Color(0.055, 0.045, 0.04))
	_add_sphere_part(visual, "Eye", 0.035, Vector3(0.09, 1.85, -0.224), Color(0.055, 0.045, 0.04))
	_add_box_part(visual, "Eyebrow", Vector3(-0.09, 1.925, -0.225), Vector3(0.085, 0.022, 0.025), hair)
	_add_box_part(visual, "Eyebrow", Vector3(0.09, 1.925, -0.225), Vector3(0.085, 0.022, 0.025), hair)
	_add_sphere_part(visual, "Nose", 0.035, Vector3(0, 1.79, -0.255), skin.darkened(0.04))
	if is_player:
		_add_box_part(visual, "Hood", Vector3(0, 1.52, 0.13), Vector3(0.36, 0.30, 0.18), shirt_color.darkened(0.22))

func _add_capsule_part(parent: Node3D, part_name: String, radius: float, height: float, pos: Vector3, tint: Color) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = part_name
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	part.mesh = mesh
	part.position = pos
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.82
	part.material_override = material
	parent.add_child(part)
	return part

func _add_sphere_part(parent: Node3D, part_name: String, radius: float, pos: Vector3, tint: Color) -> void:
	var part := MeshInstance3D.new()
	part.name = part_name
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	part.mesh = mesh
	part.position = pos
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.9
	part.material_override = material
	parent.add_child(part)

func _add_box_part(parent: Node3D, part_name: String, pos: Vector3, box_size: Vector3, tint: Color) -> void:
	var part := MeshInstance3D.new()
	part.name = part_name
	var mesh := BoxMesh.new()
	mesh.size = box_size
	part.mesh = mesh
	part.position = pos
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.82
	part.material_override = material
	parent.add_child(part)

func _add_trees() -> void:
	for i in range(8):
		var x := float((i % 4) * 13 - 20)
		var z := float(int(i / 4) * 28 - 12)
		_add_box(world_root, "TreeTrunk%d" % i, Vector3(x, 1.0, z), Vector3(0.55, 2.0, 0.55), Color(0.32, 0.2, 0.12), false)
		var crown := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 1.7
		sphere.height = 3.0
		crown.mesh = sphere
		crown.position = Vector3(x, 3.0, z)
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.18, 0.42, 0.2)
		crown.material_override = material
		world_root.add_child(crown)

func _add_box(parent: Node3D, node_name: String, pos: Vector3, box_size: Vector3, tint: Color, with_collision: bool = true) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name + "_Visual"
	var box_mesh := BoxMesh.new()
	box_mesh.size = box_size
	mesh_instance.mesh = box_mesh
	mesh_instance.position = pos
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	mesh_instance.material_override = material
	parent.add_child(mesh_instance)
	if with_collision:
		var body := StaticBody3D.new()
		body.name = node_name + "_Collision"
		body.position = pos
		var shape_node := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = box_size
		shape_node.shape = shape
		body.add_child(shape_node)
		parent.add_child(body)

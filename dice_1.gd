extends Sprite2D

@export var dice_textures: Array[Texture2D] = []
@export var index = 1
@export var selected = false
@export var id = 0

var is_dragging = false
var drag_offset = 0
var select_rect = Rect2(Vector2(0,0), Vector2(1150,300))

signal select_dice
signal roll_dice

func _ready():
	#roll()
	add_to_group("dices")
	visible = true

func _input(event):
	if not visible:
		return
	#if event is InputEventKey and event.is_pressed():
		#if event.keycode == KEY_SPACE:
			#if not selected:
				#roll()
				#pass
			#else:
				#visible = false
				#selected = false
			
	if event is InputEventMouseButton:
		if event.is_pressed():#鼠标选中
			var dice_rect = get_global_rect()
			if dice_rect.has_point(event.position):
				is_dragging = true
				drag_offset = global_position - event.position
		elif not event.is_pressed() and is_dragging:#鼠标拖动
			is_dragging = false
			var dice_rect = get_global_rect()
			if select_rect.encloses(dice_rect):#在选中区内
				selected = true
				select_dice.emit()
			else:
				selected = false
				select_dice.emit()
		
	if event is InputEventMouseMotion and is_dragging:
		global_position = get_global_mouse_position() + drag_offset
			
func get_global_rect() -> Rect2:#返回骰子的区域
	var texture_size = texture.get_size() if texture else Vector2(32, 32)
	var scaled_size = texture_size * scale
	return Rect2(global_position - scaled_size / 2, scaled_size)		
			
			
func roll():
	var random_index = randi() % 6
	texture = dice_textures[random_index]
	index = random_index + 1
	roll_dice.emit()
	return index

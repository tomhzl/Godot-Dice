extends Node2D

var selected:Array[int] = []
var score = 0
var rolled:Array[int] = []

func _ready():
	var dices = get_tree().get_nodes_in_group("dices")
	var id = 0
	for dice in dices:
		dice.id = id
		id += 1
		var select = dice.get("selected")
		if not select:
			rolled.append(dice.roll())
			dice.position = Vector2(dice.id * 180 + 75 , 450)
			pass
		else:
			dice.set("visible", false)
		if dice.has_signal("select_dice"):
			dice.select_dice.connect(_on_select)
		#if dice.has_signal("roll_dice"):
			#dice.roll_dice.connect(_on_refresh)
			
func _input(event):
	if event is InputEventKey and event.is_pressed():
		if event.keycode == KEY_SPACE:
			if len(selected) == 0:
				return
			if score == -1:
				return
			var total_label = get_node("total")
			var score_label = get_node("score")
			total_label.set("text", int(total_label.get("text")) + score)
			score_label.set("text", 0)
			score = 0
			selected = []
			rolled = []
			var dices = get_tree().get_nodes_in_group("dices")
			for dice in dices:
				var select = dice.get("selected")
				var dice_visible = dice.get("visible")
				if not select and dice_visible:
					rolled.append(dice.roll())
					dice.position = Vector2(dice.id * 180 + 75 , 450)
				else:
					dice.set("visible", false)
					dice.set("selected", false)
			if rolled == []:
				for dice in dices:
					dice.set("visible", true)
					dice.set("select", false)
					rolled.append(dice.roll())
					dice.position = Vector2(dice.id * 180 + 75 , 450)
			if not check_live():
				total_label.set("text", 0)
			
func _on_select():
	var dices = get_tree().get_nodes_in_group("dices")
	selected = []
	for dice in dices:
		var index = dice.get("index")
		var select = dice.get("selected")
		if select:
			selected.append(index)
	var score_label = get_node("score")
	if selected == []:
		score_label.set("text", 0)
		return
	score = calc_score()
	if score != -1:
		score_label.set("text", score)
	else:
		score_label.set("text", "Invalid")


func calc_score():
	# 计算选中骰子的分数
	selected.sort()
	if selected == []:
		return -1
	score = 0
	# 判断各种顺子
	if selected == [1,2,3,4,5,6]:
		return 1500
	elif selected ==[1,1,2,3,4,5]:
		return 600
	elif selected == [1,2,3,4,5,5]:
		return 550
	elif selected == [1,2,3,4,5]:
		return 500
	elif selected == [2,3,4,5,5,6]:
		return 800
	elif selected == [2,3,4,5,6]:
		return 750
	var single_point = [0, 100, 20, 30, 40, 50, 60]
	for i in range(1,7):
	# 计算每个数字出现的次数
		if selected.count(i) == 6:
	# 如果某个数字出现6次，则分数为该数字的单点数乘以80
			score += 80 * single_point[i]
		elif selected.count(i) == 5:
	# 如果某个数字出现5次，则分数为该数字的单点数乘以40
			score += 40 * single_point[i]
		elif selected.count(i) == 4:
	# 如果某个数字出现4次，则分数为该数字的单点数乘以20
			score += 20 * single_point[i]
		elif selected.count(i) == 3:
	# 如果某个数字出现3次，则分数为该数字的单点数乘以10
			score += 10 * single_point[i]
		elif selected.count(i) == 2:
	# 如果某个数字出现2次，则分数为该数字的单点数乘以2，但只有1和5可以出现2次
			if i == 1 or i==5:
				score += 2 * single_point[i]
			else:
				return -1
		elif selected.count(i) == 1:
	# 如果某个数字出现1次，则分数为该数字的单点数，但只有1和5可以出现1次
			if i == 1 or i==5:
				score += single_point[i]
			else:
				return -1
	return score

func is_subset(subset, superset):
	# 遍历子集中的每个元素
	for item in subset:
		if item not in superset:
			return false
	return true
	
func check_live():
# 检查被掷出的骰子是否满足条件
	if is_subset([1,2,3,4,5,6], rolled):
		return true
	elif is_subset([1,2,3,4,5], rolled):
# 如果被掷出的骰子中有两个1或者两个5，则满足条件
		if rolled.count(1) == 2:
			return true
		elif rolled.count(5) == 2:
			return true
	elif is_subset([2,3,4,5,6], rolled):
# 如果被掷出的骰子中有两个5，则满足条件
		if rolled.count(5) == 2:
			return true
# 遍历1到6的数字，检查被掷出的骰子中是否有6个、5个、4个、3个、2个或者1个相同的数字
	for i in range(1,7):
		if rolled.count(i) == 6:
			return true
		elif rolled.count(i) == 5:
			return true
		elif rolled.count(i) == 4:
			return true
		elif rolled.count(i) == 3:
			return true
		elif rolled.count(i) == 2:
		# 如果有2个1或者2个5，则满足条件
			if i == 1 or i==5:
				return true
		elif rolled.count(i) == 1:
		# 如果有1个1或者1个5，则满足条件
			if i == 1 or i==5:
				return true
# 如果以上条件都不满足，则返回False
	return false

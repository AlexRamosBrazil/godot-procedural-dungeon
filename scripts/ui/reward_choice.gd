extends Control
class_name RewardChoiceUI

signal reward_picked(modifier: RunModifierData)

@onready var title_label: Label = %TitleLabel
@onready var option_a: Button = %OptionA
@onready var option_b: Button = %OptionB
@onready var option_c: Button = %OptionC

var current_choices: Array[RunModifierData] = []

func _ready() -> void:
	hide()
	option_a.pressed.connect(_pick_reward.bind(0))
	option_b.pressed.connect(_pick_reward.bind(1))
	option_c.pressed.connect(_pick_reward.bind(2))

func present(choices: Array[RunModifierData]) -> void:
	current_choices = choices
	title_label.text = "Choose a blessing"
	visible = true
	_update_buttons()

func hide_panel() -> void:
	visible = false

func _update_buttons() -> void:
	var buttons: Array[Button] = [option_a, option_b, option_c]
	for index in range(buttons.size()):
		var button: Button = buttons[index]
		if index < current_choices.size():
			var modifier: RunModifierData = current_choices[index]
			button.visible = true
			button.disabled = false
			button.text = "%s\n%s" % [modifier.display_name, modifier.description]
		else:
			button.visible = false
			button.disabled = true

func _pick_reward(index: int) -> void:
	if index < 0 or index >= current_choices.size():
		return
	reward_picked.emit(current_choices[index])

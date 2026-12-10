extends Button
class_name DecisionButton
signal decision_made(option_picked : DecisionOption)

@export var my_option : DecisionOption
@onready var button_label = %ButtonLabel # Used in player_ui

var hovered : bool = false

func new_decision(decision_option : DecisionOption):
	button_label.text = decision_option.decision_description
	my_option = decision_option
	
	
	%ReasoningText.text = decision_option.decision_reasoning
	for reqirement in decision_option.requirements:
		if not reqirement.check_value():
			if my_option.requirements_hide:
				hide()
				return false
			if reqirement.description:
				button_label.text = reqirement.description
				disabled = true
			else:
				visible = false
				return false
	#for cost in decision_option.costs:
	#	%CostText.text += cost.description + "\n"
	
	visible = true

func _on_pressed():
	$ReasoningPanel.hide()
	Juicee.button_punch(self, 1.1)
	emit_signal("decision_made", my_option)
	for cost in my_option.costs:
		cost.apply()
	
	# Note - this needs to happen last to prevent errors
	if my_option.deeper_option:
		print("Applied new option")
		my_option = my_option.deeper_option

# These functions aren't working yet...
func _on_mouse_entered():
	if len(%ReasoningText.text) > 0:
		if not $ReasoningPanel.visible:
			$AnimationPlayer.play("reasoning_fade_in")
		$GraceTimer.stop()

func _on_mouse_exited():
	$GraceTimer.start()

func _on_grace_timer_timeout():
	$AnimationPlayer.play("reasoning_fade_out")

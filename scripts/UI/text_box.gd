extends Control

signal dialouge_finished(waits_afterwards : bool)
signal dialogue_started()

@onready var left_portrait = $HBoxContainer/LeftPortrait
@onready var right_portrait = $HBoxContainer/RightPortrait
@onready var dialogue_text = %DialogueText
@onready var dialogue_alignment = %DialogueAlignment
@onready var screen_notice_label = %ScreenNoticeLabel

var waits = false

const DAMPENED_COLOR = Color(0.75,0.75,0.75)
const NORMAL_FONT = "normal_font"

func new_dialogue(dialogue : Dialogue):
	emit_signal("dialogue_started")
	
	var persona = dialogue.persona
	var horizontal_alignment : int = 0
	
	if not visible:
		visible = true
	if persona:
		if persona.text_sound:
			dialogue_text.stream = persona.text_sound
		if persona.horizontal_alignment != -1:
			horizontal_alignment = persona.horizontal_alignment
			dialogue_alignment.alignment = horizontal_alignment
		if persona.font:
			dialogue_text.add_theme_font_override(NORMAL_FONT, persona.font)
		else:
			dialogue_text.remove_theme_font_override(NORMAL_FONT)
	else:
		print("No persona passed in! The dialogue was: \"" + dialogue.text + "\"")
	
	# NOTE - This needs to go after anything setting the horizontal_alignment.
	if dialogue.alignment_override != -1:
		horizontal_alignment = dialogue.alignment_override
	
	match horizontal_alignment:
		HORIZONTAL_ALIGNMENT_LEFT:
			left_portrait.modulate = Color.WHITE
			right_portrait.modulate = DAMPENED_COLOR
			
		HORIZONTAL_ALIGNMENT_RIGHT:
			right_portrait.modulate = Color.WHITE
			left_portrait.modulate = DAMPENED_COLOR
		HORIZONTAL_ALIGNMENT_CENTER:
			left_portrait.modulate = DAMPENED_COLOR
			right_portrait.modulate = DAMPENED_COLOR
	
	if dialogue.left_portrait:
		left_portrait.texture = dialogue.left_portrait.default_image
	if dialogue.right_portrait:
		right_portrait.texture = dialogue.right_portrait.default_image
	if dialogue.reset_text:
		dialogue_text.text = dialogue.text
	else:
		dialogue_text.text += dialogue.text
	
	dialogue_text.reveal_speed = dialogue.reveal_speed_modifier
	dialogue_text.pitch_scale = dialogue.pitch_scale
	dialogue_text.start_reveal(dialogue.reset_text)
	Juicee.fade(screen_notice_label, 0, 0.25)
	waits = dialogue.waits

func _on_finished_revealing():
	emit_signal("dialouge_finished", waits)
	if waits:
		screen_notice_label.fade_in()

func fade_out():
	$"../UI Animations".play("RESET")

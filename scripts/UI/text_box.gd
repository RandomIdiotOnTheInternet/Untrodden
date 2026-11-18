extends Control

signal dialouge_finished(waits_afterwards : bool)
signal dialogue_started()

@onready var left_portrait = $HBoxContainer/LeftPortrait
@onready var right_portrait = $HBoxContainer/RightPortrait
@onready var dialogue_text = %DialogueText
@onready var dialogue_alignment = %DialogueAlignment
@onready var screen_notice_label = %ScreenNoticeLabel

# These are for sotring and playing the text sounds for the respective characters
# in a dialogue.
var horizontal_alignment : int = 0
var text_sound_left : AudioStream
var text_sound_right : AudioStream
var text_sound_center : AudioStream
var left_portrait_file : Portrait
var right_portrait_file : Portrait

var waits = false

const DAMPENED_COLOR = Color(0.75,0.75,0.75)

func new_dialogue(dialogue : Dialogue):
	emit_signal("dialogue_started")
	if not visible:
		visible = true
	
	if dialogue.horizontal_alignment != -1:
		horizontal_alignment = dialogue.horizontal_alignment
		dialogue_alignment.alignment = horizontal_alignment
	
	match dialogue.horizontal_alignment:
		HORIZONTAL_ALIGNMENT_LEFT:
			if dialogue.text_sound:
				text_sound_left = dialogue.text_sound
			dialogue_text.stream = text_sound_left
			left_portrait.modulate = Color.WHITE
			right_portrait.modulate = DAMPENED_COLOR
		HORIZONTAL_ALIGNMENT_RIGHT:
			if dialogue.text_sound:
				text_sound_right = dialogue.text_sound
			dialogue_text.stream = text_sound_right
			right_portrait.modulate = Color.WHITE
			left_portrait.modulate = DAMPENED_COLOR
		HORIZONTAL_ALIGNMENT_CENTER:
			if dialogue.text_sound:
				text_sound_center = dialogue.text_sound
			dialogue_text.stream = text_sound_center
			left_portrait.modulate = DAMPENED_COLOR
			right_portrait.modulate = DAMPENED_COLOR
	
	if dialogue.left_portrait:
		change_portrait(dialogue.left_portrait, HORIZONTAL_ALIGNMENT_LEFT)
	if dialogue.right_portrait:
		change_portrait(dialogue.right_portrait, HORIZONTAL_ALIGNMENT_RIGHT)
	if dialogue.reset_text:
		dialogue_text.text = dialogue.text
	else:
		dialogue_text.text += dialogue.text
	dialogue_text.reveal_speed = dialogue.reveal_speed_modifier
	dialogue_text.pitch_scale = dialogue.pitch_scale
	dialogue_text.start_reveal(dialogue.reset_text)
	Juicee.fade(screen_notice_label, 0, 0.25)
	waits = dialogue.waits

func change_portrait(portrait : Portrait, alignment : int):
	if portrait: # The portrait is only changed if the portrait is set.
		if alignment == HORIZONTAL_ALIGNMENT_LEFT: # The left boi
			left_portrait_file = portrait
			left_portrait.texture = left_portrait_file.default_image
		elif alignment == HORIZONTAL_ALIGNMENT_RIGHT: # Everyone else
			right_portrait_file = portrait
			right_portrait.texture = right_portrait_file.default_image
		else:
			print("Something went wrong! text_box got " + str(alignment) + " as the allignment :(")


func _on_finished_revealing():
	emit_signal("dialouge_finished", waits)
	if waits:
		screen_notice_label.fade_in()

func fade_out():
	$"../UI Animations".play("RESET")

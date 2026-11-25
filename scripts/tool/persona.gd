extends Resource
class_name Persona

@export var name : String
@export var font : Font
@export_range(-10.0, 10.0, 0.5) var relationship_level : float
@export var text_sound : AudioStream
@export var portrait : Portrait
@export_enum("No Change:-1", "Left:0", "Center:1", "Right:2") var horizontal_alignment: int = 2

extends "res://scripts/stages/Stage01_DesaGirah.gd"


func _enter_tree() -> void:
	# DirectionalCharacterSprite builds its atlas in the child's _ready().
	$Entities/PlayerTabib/CharacterSprite.sprite_dir = "res://assets/stage01/girah/wira"
	$Entities/PlayerBahula/CharacterSprite.sprite_dir = "res://assets/stage01/girah/bahula"
	$Entities/PlayerTabib/Shadow.position.y = 0
	$Entities/PlayerBahula/Shadow.position.y = 0

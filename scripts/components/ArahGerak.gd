extends RefCounted

static func baca(actor: Node2D) -> Vector2:
	var raw := Input.get_vector("move_left","move_right","move_up","move_down")
	if not actor.has_meta(&"input_to_world"):
		return raw
	var inverse: Transform2D = actor.get_meta(&"input_to_world")
	return inverse.basis_xform(raw).normalized() * raw.length()

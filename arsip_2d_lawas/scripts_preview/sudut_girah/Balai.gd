extends MeshInstance2D
## Lift each sample of the existing painted hall vertically above its ground point.
## The eaves, ridge and platform have different depths in the source illustration.

func rebuild(source: Sprite2D, view: Transform2D) -> void:
	texture = source.texture
	var builder := SurfaceTool.new()
	builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	var size_px := Vector2i(texture.get_size())
	var step := 5
	var inverse := view.affine_inverse()
	for y in range(0,size_px.y,step):
		for x in range(0,size_px.x,step):
			for corner: Vector2i in [Vector2i.ZERO,Vector2i.RIGHT,Vector2i.ONE,Vector2i.ZERO,Vector2i.ONE,Vector2i.DOWN]:
				var pixel := Vector2(Vector2i(x,y) + corner * step).min(Vector2(size_px))
				var base_y := 178.0 + (pixel.x-30.0)*0.065 - maxf(pixel.x-182.0,0.0)*0.76
				# The roof ridge sits behind its front eave.
				base_y -= 33.0 * clampf((112.0-pixel.y)/83.0,0,1)
				var height := maxf(base_y-pixel.y,0.0)
				var ground := (pixel + Vector2.DOWN*height + source.offset) * source.scale
				var point := ground + inverse.basis_xform(Vector2.UP * height * source.scale.y)
				builder.set_uv(pixel/Vector2(size_px))
				builder.add_vertex(Vector3(point.x,point.y,0))
	mesh = builder.commit()

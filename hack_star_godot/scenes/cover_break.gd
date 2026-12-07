class_name CoverBreak
extends RefCounted
## Helpers that take the cover out of a built world when it breaks apart in overtime (spec 11,
## D11): the solid blocks (colliders and meshes together), the ground patches and the MultiMesh
## instances (boulders, cacti, baked crystals) that stand on a removed rect. Used by `Canyon`
## and `GlimmerIsles`.

## The name the border blocks of `Walls` start with; they never break.
const BORDER_PREFIX: String = "Border"


## Frees every block of `walls` that is not a border and returns their ground centres. The body
## leaves the tree at once, so its collision is gone in the same frame.
static func free_bodies(walls: Node3D) -> Array[Vector2]:
	var centres: Array[Vector2] = []
	for child: Node in walls.get_children():
		if not child is StaticBody3D or child.name.begins_with(BORDER_PREFIX):
			continue
		var body: StaticBody3D = child
		centres.append(Vector2(body.position.x, body.position.z))
		walls.remove_child(body)
		body.queue_free()
	return centres


## Sets every instance of `instances` whose ground position lies in one of `rects` (each grown by
## `margin`) to zero scale, so it is gone. The positions are read from the node's `transforms`
## metadata (the MultiMesh cannot be read back on a headless run) and the hidden ones are written
## back to it. Returns how many it hid now.
static func hide_inside(instances: MultiMeshInstance3D, rects: Array[Rect2], margin: float) -> int:
	var transforms: Array = instances.get_meta("transforms", [])
	var gone: Basis = Basis.from_scale(Vector3.ZERO)
	var hidden: int = 0
	for index: int in transforms.size():
		var at: Transform3D = transforms[index]
		if at.basis == gone:
			continue
		if ArenaLayout.inside_any(Vector2(at.origin.x, at.origin.z), rects, margin):
			transforms[index] = Transform3D(gone, at.origin)
			instances.multimesh.set_instance_transform(index, transforms[index])
			hidden += 1
	instances.set_meta("transforms", transforms)
	return hidden


## Frees every mesh of `painted` whose `role` metadata is `role` and returns the meshes that are
## still alive and in the tree (those of freed bodies are dropped as well).
static func free_role(painted: Array[MeshInstance3D], role: String) -> Array[MeshInstance3D]:
	var alive: Array[MeshInstance3D] = []
	for mesh: MeshInstance3D in painted:
		if not mesh.is_inside_tree():
			continue
		if mesh.get_meta("role", "") == role:
			mesh.get_parent().remove_child(mesh)
			mesh.queue_free()
			continue
		alive.append(mesh)
	return alive

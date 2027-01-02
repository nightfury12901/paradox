class_name Bolt
extends RefCounted
## A crooked line of light between two points, redrawn twice and gone.


static func between(parent: Node, a: Vector3, b: Vector3, colour: Color, width := 0.11) -> void:
	for turn in 2:
		var r := Ribbon.new()
		r.width = width * (1.0 - turn * 0.4)
		r.life = 0.20 + turn * 0.08
		r.colour = colour
		parent.add_child(r)
		var along := (b - a).normalized()
		var side := along.cross(Vector3.UP if absf(along.y) < 0.9 else Vector3.RIGHT).normalized()
		for i in 9:
			var k := i / 8.0
			var off := (side * randf_range(-1, 1) + side.cross(along) * randf_range(-1, 1)) * 0.28 * sin(k * PI)
			r.add(a.lerp(b, k) + off)
		r.finish()

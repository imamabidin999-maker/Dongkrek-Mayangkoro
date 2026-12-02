extends Node2D
## Tampilan sementara Perot: bentuk sederhana berwarna sampai logika gerak lolos tes.
## Titik asal node berada di kaki Perot.

const WARNA_BADAN: Color = Color("eef0f4")
const WARNA_RAMBUT: Color = Color("1e1a2c")
const WARNA_SAMPUR: Color = Color("c8323b")
const WARNA_BAYANG: Color = Color(0.04, 0.03, 0.08, 0.45)

@onready var perot: Perot = get_parent() as Perot


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var tembus: float = 0.55 if perot.kebal() else 1.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.35))
	draw_circle(Vector2.ZERO, 7.0, WARNA_BAYANG)
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(-5, -18, 10, 16), Color(WARNA_BADAN, tembus))
	draw_circle(Vector2(0, -22), 6.0, Color(WARNA_RAMBUT, tembus))
	draw_rect(Rect2(-5, -9, 10, 2), Color(WARNA_SAMPUR, tembus))
	draw_circle(perot.arah_hadap * 9.0 + Vector2(0, -10), 2.0, Color(WARNA_SAMPUR, tembus))

extends Camera2D
## Kamera yang mengikuti Perot dengan lembut dan melihat ke arah ia bergerak.
##
## Kamera adalah anak Perot. Titik bidiknya digeser ke arah Perot berjalan,
## sejauh kamera_lead piksel pada kecepatan penuh, lalu smoothing bawaan Godot
## membuat geseran itu mengalir pelan. Saat Perot diam, kamera kembali ke tengah.
## Angkanya ada di data/tuning/gerak_perot.tres.

@onready var perot: Perot = get_parent() as Perot


func _ready() -> void:
	position_smoothing_speed = perot.tuning.kamera_kehalusan


func _physics_process(_delta: float) -> void:
	var laju: Vector2 = (perot.velocity / perot.tuning.kecepatan).limit_length(1.0)
	position = laju * perot.tuning.kamera_lead

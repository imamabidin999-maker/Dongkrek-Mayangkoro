// Siluet satu warna yang tetap mengikuti bentuk sprite. Dipakai untuk bayangan
// pucat Perot saat dash. Alpha diambil dari tekstur dikali modulate, jadi bisa
// dipudarkan lewat modulate:a.
shader_type canvas_item;

uniform vec4 warna : source_color = vec4(0.86, 0.9, 1.0, 1.0);

void fragment() {
	COLOR = vec4(warna.rgb, COLOR.a * warna.a);
}

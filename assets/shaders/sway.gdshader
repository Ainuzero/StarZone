shader_type canvas_item;
// Goyangan angin: bagian atas bergeser, kaki tetap.
uniform float strength = 1.6;

void vertex() {
	float phase = MODEL_MATRIX[3].x * 0.031 + MODEL_MATRIX[3].y * 0.017;
	VERTEX.x += sin(TIME * 1.4 + phase) * strength * (1.0 - UV.y);
}

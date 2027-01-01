extends RefCounted
## Gaya UI "kabin hangat": krem, cokelat, ungu malam. Tombol gemuk tanpa kaca/glow.
const INK := Color("#4a3040")
const CREAM := Color("#fff4dc")
const NIGHT := Color("#3b2f4ae6")

static func box(bg: Color, radius := 14, lip := 6, edge := INK) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = edge
	s.set_border_width_all(2)
	s.border_width_bottom = lip
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(5)
	s.content_margin_bottom = lip + 1
	return s

static func skin(b: Button, bg: Color, radius := 14) -> void:
	b.add_theme_stylebox_override("normal", box(bg, radius))
	b.add_theme_stylebox_override("hover", box(bg, radius))
	b.add_theme_stylebox_override("pressed", box(bg.darkened(0.12), radius, 2))
	b.add_theme_stylebox_override("disabled", box(bg.darkened(0.45), radius))

static func icon(b: Button, name: String, width := 20) -> void:
	b.icon = load("res://assets/ui/cozy/%s.png" % name)
	b.add_theme_constant_override("icon_max_width", width)

static func apply() -> void:
	var t := Theme.new()
	for pair in [["normal", box(CREAM)], ["hover", box(CREAM)], ["pressed", box(Color("#ffd166"), 14, 2)],
			["disabled", box(Color("#a8998f"))], ["focus", StyleBoxEmpty.new()]]:
		t.set_stylebox(pair[0], "Button", pair[1])
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		t.set_color(c, "Button", INK)
	t.set_color("font_disabled_color", "Button", INK)
	for type in ["Panel", "PanelContainer"]:
		t.set_stylebox("panel", type, box(NIGHT, 16, 4, Color("#f2d9b1")))
	ThemeDB.get_default_theme().merge_with(t)

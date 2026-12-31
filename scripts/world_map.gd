extends Control

signal country_clicked(country_name: String)

const MAP_FILE := "res://data/countries-110m.geojson"
var features: Array = []

func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_STOP
    custom_minimum_size = Vector2(500, 300)
    var file := FileAccess.open(MAP_FILE, FileAccess.READ)
    if file:
        var parsed = JSON.parse_string(file.get_as_text())
        if parsed is Dictionary:
            features = parsed.get("features", [])
    queue_redraw()

func _draw() -> void:
    var rect := Rect2(Vector2.ZERO, size)
    draw_rect(rect, Color("#102b3a"), true)
    for i in range(1, 6):
        var x := size.x * float(i) / 6.0
        draw_line(Vector2(x, 0), Vector2(x, size.y), Color("#315060"), 1.0)
    for i in range(1, 4):
        var y := size.y * float(i) / 4.0
        draw_line(Vector2(0, y), Vector2(size.x, y), Color("#315060"), 1.0)
    for feature in features:
        var geometry: Dictionary = feature.get("geometry", {})
        var kind: String = geometry.get("type", "")
        var coords = geometry.get("coordinates", [])
        var polygons: Array = []
        if kind == "Polygon":
            polygons = [coords]
        elif kind == "MultiPolygon":
            polygons = coords
        for polygon in polygons:
            if polygon.is_empty():
                continue
            var points := _project_ring(polygon[0])
            if points.size() >= 3:
                var country_name: String = str(feature.get("properties", {}).get("name", ""))
                var tint := float(abs(country_name.hash()) % 12) / 100.0
                var fill := Color(0.30 + tint, 0.48 + tint, 0.48 + tint, 1.0)
                draw_colored_polygon(points, fill)
                var outline := points.duplicate()
                outline.append(points[0])
                draw_polyline(outline, Color("#172b35"), 1.0, true)

func _project_ring(ring: Array) -> PackedVector2Array:
    var points := PackedVector2Array()
    for coordinate in ring:
        var lon: float = float(coordinate[0])
        var lat: float = float(coordinate[1])
        var px := (lon + 180.0) / 360.0 * size.x
        var py := (90.0 - lat) / 180.0 * size.y
        points.append(Vector2(px, py))
    return points

func _gui_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        var lon: float = event.position.x / maxf(size.x, 1.0) * 360.0 - 180.0
        var lat: float = 90.0 - event.position.y / maxf(size.y, 1.0) * 180.0
        var found := _find_country(lon, lat)
        if not found.is_empty():
            country_clicked.emit(found)

func _find_country(lon: float, lat: float) -> String:
    for feature in features:
        var geometry: Dictionary = feature.get("geometry", {})
        var kind: String = geometry.get("type", "")
        var coords = geometry.get("coordinates", [])
        var polygons: Array = []
        if kind == "Polygon":
            polygons = [coords]
        elif kind == "MultiPolygon":
            polygons = coords
        for polygon in polygons:
            if polygon.is_empty():
                continue
            if _inside_ring(lon, lat, polygon[0]):
                return str(feature.get("properties", {}).get("name", ""))
    return ""

func _inside_ring(x: float, y: float, ring: Array) -> bool:
    var inside := false
    var j := ring.size() - 1
    for i in range(ring.size()):
        var xi := float(ring[i][0])
        var yi := float(ring[i][1])
        var xj := float(ring[j][0])
        var yj := float(ring[j][1])
        var crosses := ((yi > y) != (yj > y)) and (x < (xj - xi) * (y - yi) / (yj - yi + 0.000001) + xi)
        if crosses:
            inside = not inside
        j = i
    return inside

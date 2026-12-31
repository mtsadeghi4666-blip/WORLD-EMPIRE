extends Control

signal country_clicked(country_name: String)

const MAP_FILE := "res://data/countries-110m.geojson"
var features: Array = []
var selected_country := ""

func set_selected_country(country_name: String) -> void:
    selected_country = country_name
    queue_redraw()

func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_STOP
    custom_minimum_size = Vector2(600, 420)
    resized.connect(queue_redraw)
    _load_map_data()
    queue_redraw()

func _load_map_data() -> void:
    features.clear()
    if not FileAccess.file_exists(MAP_FILE):
        push_error("World map data file missing: " + MAP_FILE)
        return
    var file := FileAccess.open(MAP_FILE, FileAccess.READ)
    if file == null:
        push_error("Could not open world map data")
        return
    var parsed: Variant = JSON.parse_string(file.get_as_text())
    if parsed is Dictionary:
        var raw_features: Variant = parsed.get("features", [])
        if raw_features is Array:
            for feature in raw_features:
                if feature is Dictionary and feature.has("geometry"):
                    features.append(feature)
    if features.is_empty():
        push_error("World map data loaded but contains no country features")
    else:
        print("WORLD EMPIRE map features loaded: ", features.size())

func _draw() -> void:
    draw_rect(Rect2(Vector2.ZERO, size), Color("#091522"), true)
    if size.x < 2.0 or size.y < 2.0:
        return
    _draw_graticule()
    for feature in features:
        var geometry: Dictionary = feature.get("geometry", {})
        var kind := str(geometry.get("type", ""))
        var coords: Variant = geometry.get("coordinates", [])
        var polygons: Array = []
        if kind == "Polygon" and coords is Array:
            polygons.append(coords)
        elif kind == "MultiPolygon" and coords is Array:
            polygons = coords
        for polygon in polygons:
            if not (polygon is Array) or polygon.is_empty():
                continue
            var outer_ring: Variant = polygon[0]
            if not (outer_ring is Array):
                continue
            var points := _project_ring(outer_ring)
            if points.size() < 3:
                continue
            var country_name := str(feature.get("properties", {}).get("name", ""))
            var is_selected := country_name == selected_country
            var fill := Color("#e2b75d") if is_selected else Color("#42677d")
            draw_colored_polygon(points, fill)
            var outline := points.duplicate()
            outline.append(points[0])
            var edge := Color("#ffe0a0") if is_selected else Color("#142b3a")
            draw_polyline(outline, edge, 1.25 if is_selected else 0.85, true)
    if features.is_empty():
        draw_string(ThemeDB.fallback_font, Vector2(18, size.y * 0.5), "داده نقشه بارگذاری نشد", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#f3d17b"))

func _draw_graticule() -> void:
    for i in range(1, 6):
        var x := size.x * float(i) / 6.0
        draw_line(Vector2(x, 0), Vector2(x, size.y), Color("#1b3040"), 1.0)
    for i in range(1, 4):
        var y := size.y * float(i) / 4.0
        draw_line(Vector2(0, y), Vector2(size.x, y), Color("#1b3040"), 1.0)

func _project_ring(ring: Array) -> PackedVector2Array:
    var points := PackedVector2Array()
    var width := maxf(size.x, 1.0)
    var height := maxf(size.y, 1.0)
    for coordinate in ring:
        if not (coordinate is Array) or coordinate.size() < 2:
            continue
        var lon: float = float(coordinate[0])
        var lat: float = clampf(float(coordinate[1]), -85.0, 85.0)
        var px := (lon + 180.0) / 360.0 * width
        var py := (85.0 - lat) / 170.0 * height
        points.append(Vector2(px, py))
    return points

func _gui_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        _handle_map_tap(event.position)
    elif event is InputEventScreenTouch and event.pressed:
        _handle_map_tap(event.position)

func _handle_map_tap(position: Vector2) -> void:
    var lon: float = position.x / maxf(size.x, 1.0) * 360.0 - 180.0
    var lat: float = 85.0 - position.y / maxf(size.y, 1.0) * 170.0
    var found := _find_country(lon, lat)
    if not found.is_empty():
        country_clicked.emit(found)

func _find_country(lon: float, lat: float) -> String:
    for feature in features:
        var geometry: Dictionary = feature.get("geometry", {})
        var kind := str(geometry.get("type", ""))
        var coords: Variant = geometry.get("coordinates", [])
        var polygons: Array = []
        if kind == "Polygon" and coords is Array:
            polygons.append(coords)
        elif kind == "MultiPolygon" and coords is Array:
            polygons = coords
        for polygon in polygons:
            if not (polygon is Array) or polygon.is_empty():
                continue
            var ring: Variant = polygon[0]
            if ring is Array and _inside_ring(lon, lat, ring):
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

extends Control

const BG := Color("#101923")
const PANEL := Color("#1b2a38")
const ACCENT := Color("#d6ad55")
const TEXT := Color("#f3f0e8")

var treasury := 125000
var day := 1
var selected_country := "ایران"
var countries := [
    {"name":"ایران", "capital":"تهران", "area":"۱٬۶۴۸٬۱۹۵ کیلومتر مربع", "leader":"نیازمند تعیین تاریخ شروع"},
    {"name":"عراق", "capital":"بغداد", "area":"۴۳۸٬۳۱۷ کیلومتر مربع", "leader":"نیازمند تعیین تاریخ شروع"},
    {"name":"ترکیه", "capital":"آنکارا", "area":"۷۸۳٬۵۶۲ کیلومتر مربع", "leader":"نیازمند تعیین تاریخ شروع"},
    {"name":"فرانسه", "capital":"پاریس", "area":"۵۵۱٬۶۹۵ کیلومتر مربع", "leader":"نیازمند تعیین تاریخ شروع"},
    {"name":"آلمان", "capital":"برلین", "area":"۳۵۷٬۵۸۸ کیلومتر مربع", "leader":"نیازمند تعیین تاریخ شروع"},
    {"name":"چین", "capital":"پکن", "area":"۹٬۵۹۶٬۹۶۱ کیلومتر مربع", "leader":"نیازمند تعیین تاریخ شروع"},
    {"name":"روسیه", "capital":"مسکو", "area":"۱۷٬۰۹۸٬۲۴۶ کیلومتر مربع", "leader":"نیازمند تعیین تاریخ شروع"},
    {"name":"ایالات متحده", "capital":"واشینگتن", "area":"۹٬۸۳۳٬۵۲۰ کیلومتر مربع", "leader":"نیازمند تعیین تاریخ شروع"}
]

var info_label: Label
var treasury_label: Label
var day_label: Label
var country_select: OptionButton

func _ready() -> void:
    get_tree().root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
    _build_ui()
    _show_country()

func _build_ui() -> void:
    var root := VBoxContainer.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.add_theme_constant_override("separation", 12)
    root.add_theme_color_override("font_color", TEXT)
    add_child(root)

    var header := PanelContainer.new()
    header.add_theme_stylebox_override("panel", _style(PANEL, 14))
    root.add_child(header)
    var header_row := HBoxContainer.new()
    header_row.add_theme_constant_override("separation", 18)
    header.add_child(header_row)

    var title := Label.new()
    title.text = "WORLD EMPIRE  |  امپراتوری جهان"
    title.add_theme_font_size_override("font_size", 25)
    title.add_theme_color_override("font_color", ACCENT)
    header_row.add_child(title)
    header_row.add_spacer(false)

    day_label = Label.new()
    day_label.text = "روز ۱"
    header_row.add_child(day_label)
    treasury_label = Label.new()
    treasury_label.text = "خزانه: ۱۲۵٬۰۰۰"
    header_row.add_child(treasury_label)

    var body := HBoxContainer.new()
    body.size_flags_vertical = Control.SIZE_EXPAND_FILL
    body.add_theme_constant_override("separation", 12)
    root.add_child(body)

    var side := PanelContainer.new()
    side.custom_minimum_size.x = 265
    side.add_theme_stylebox_override("panel", _style(PANEL, 14))
    body.add_child(side)
    var side_col := VBoxContainer.new()
    side_col.add_theme_constant_override("separation", 10)
    side.add_child(side_col)

    var choose := Label.new()
    choose.text = "انتخاب کشور"
    choose.add_theme_font_size_override("font_size", 20)
    side_col.add_child(choose)
    country_select = OptionButton.new()
    for c in countries:
        country_select.add_item(c.name)
    country_select.item_selected.connect(_on_country_selected)
    side_col.add_child(country_select)

    var profile_title := Label.new()
    profile_title.text = "پروفایل کشور"
    profile_title.add_theme_color_override("font_color", ACCENT)
    profile_title.add_theme_font_size_override("font_size", 19)
    side_col.add_child(profile_title)
    info_label = Label.new()
    info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    info_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
    side_col.add_child(info_label)

    var next_btn := Button.new()
    next_btn.text = "پایان روز و ادامه"
    next_btn.custom_minimum_size.y = 48
    next_btn.pressed.connect(_next_day)
    side_col.add_child(next_btn)

    var center := VBoxContainer.new()
    center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    center.add_theme_constant_override("separation", 10)
    body.add_child(center)

    var map_panel := PanelContainer.new()
    map_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
    map_panel.add_theme_stylebox_override("panel", _style(Color("#243b46"), 14))
    center.add_child(map_panel)
    var map_col := VBoxContainer.new()
    map_col.add_theme_constant_override("separation", 8)
    map_panel.add_child(map_col)
    var map_title := Label.new()
    map_title.text = "نقشه راهبردی جهان — نمای آزمایشی"
    map_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    map_title.add_theme_font_size_override("font_size", 20)
    map_title.add_theme_color_override("font_color", ACCENT)
    map_col.add_child(map_title)
    var map_note := Label.new()
    map_note.text = "این نقشه در این نسخه فقط یک صفحه نمایشی است؛ مرزهای جغرافیایی دقیق هنوز اضافه نشده‌اند."
    map_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    map_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    map_col.add_child(map_note)
    var map_art := Label.new()
    map_art.text = "\n\n       اروپا             آسیا\n\n  آفریقا                         اقیانوسیه\n\n                 آمریکای جنوبی\n\n"
    map_art.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    map_art.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    map_art.size_flags_vertical = Control.SIZE_EXPAND_FILL
    map_art.add_theme_font_size_override("font_size", 25)
    map_col.add_child(map_art)

    var actions := GridContainer.new()
    actions.columns = 4
    actions.add_theme_constant_override("h_separation", 8)
    actions.add_theme_constant_override("v_separation", 8)
    center.add_child(actions)
    for name in ["دیپلماسی", "ساختمان‌ها", "رسانه جهان", "نیروها"]:
        var b := Button.new()
        b.text = name
        b.custom_minimum_size = Vector2(130, 44)
        b.pressed.connect(_show_notice.bind(name))
        actions.add_child(b)

func _style(color: Color, radius: int) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = color
    s.corner_radius_top_left = radius
    s.corner_radius_top_right = radius
    s.corner_radius_bottom_left = radius
    s.corner_radius_bottom_right = radius
    s.content_margin_left = 12
    s.content_margin_right = 12
    s.content_margin_top = 10
    s.content_margin_bottom = 10
    return s

func _on_country_selected(index: int) -> void:
    selected_country = countries[index].name
    _show_country()

func _show_country() -> void:
    for c in countries:
        if c.name == selected_country:
            info_label.text = "کشور: %s\nپایتخت: %s\nمساحت: %s\nرهبر: %s\n\nاطلاعات اقتصادی و نظامی کامل در نسخه‌های بعدی افزوده می‌شود." % [c.name, c.capital, c.area, c.leader]
            return

func _next_day() -> void:
    day += 1
    treasury += 2500
    day_label.text = "روز %s" % _persian_number(day)
    treasury_label.text = "خزانه: %s" % _persian_number(treasury)

func _persian_number(value: int) -> String:
    var s := str(value)
    var out := ""
    for ch in s:
        if ch >= "0" and ch <= "9":
            out += String.chr(ch.unicode_at(0) + 1728)
        else:
            out += ch
    return out

func _show_notice(section: String) -> void:
    var dialog := AcceptDialog.new()
    dialog.title = section
    dialog.dialog_text = "بخش «%s» در نمونه اولیه قرار دارد و هنوز کامل پیاده‌سازی نشده است." % section
    add_child(dialog)
    dialog.popup_centered()

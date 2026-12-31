extends Control

const PANEL := Color("#1b2a38")
const ACCENT := Color("#d6ad55")
const TEXT := Color("#f3f0e8")
const MAP_SCRIPT = preload("res://scripts/world_map.gd")

var treasury := 125000
var day := 1
var selected_country := "Iran"
var selected_country_fa := "ایران"
var relations := 35
var buildings: Array[String] = []
var news_items: Array[String] = [
    "بازارهای جهانی در انتظار تصمیم‌های اقتصادی تازه هستند.",
    "چند کشور برای گسترش همکاری‌های تجاری گفت‌وگو می‌کنند.",
    "گزارش تازه‌ای از وضعیت انرژی و زیرساخت جهان منتشر شد."
]
var language := "fa"
var all_country_names: Array[String] = []
var country_select: OptionButton
var info_label: Label
var treasury_label: Label
var day_label: Label
var screen_root: Control

var country_data := {
    "Iran":{"fa":"ایران","capital":"تهران","area":"۱٬۶۴۸٬۱۹۵ کیلومتر مربع","leader":"نیازمند تعیین تاریخ شروع"},
    "Iraq":{"fa":"عراق","capital":"بغداد","area":"۴۳۸٬۳۱۷ کیلومتر مربع","leader":"نیازمند تعیین تاریخ شروع"},
    "Turkey":{"fa":"ترکیه","capital":"آنکارا","area":"۷۸۳٬۵۶۲ کیلومتر مربع","leader":"نیازمند تعیین تاریخ شروع"},
    "France":{"fa":"فرانسه","capital":"پاریس","area":"۵۵۱٬۶۹۵ کیلومتر مربع","leader":"نیازمند تعیین تاریخ شروع"},
    "Germany":{"fa":"آلمان","capital":"برلین","area":"۳۵۷٬۵۸۸ کیلومتر مربع","leader":"نیازمند تعیین تاریخ شروع"},
    "China":{"fa":"چین","capital":"پکن","area":"۹٬۵۹۶٬۹۶۱ کیلومتر مربع","leader":"نیازمند تعیین تاریخ شروع"},
    "Russia":{"fa":"روسیه","capital":"مسکو","area":"۱۷٬۰۹۸٬۲۴۶ کیلومتر مربع","leader":"نیازمند تعیین تاریخ شروع"},
    "United States of America":{"fa":"ایالات متحده","capital":"واشینگتن","area":"۹٬۸۳۳٬۵۲۰ کیلومتر مربع","leader":"نیازمند تعیین تاریخ شروع"}
}

func _ready() -> void:
    get_tree().root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
    _load_country_names()
    _build_menu()

func _load_country_names() -> void:
    var file := FileAccess.open("res://data/countries-110m.geojson", FileAccess.READ)
    if file:
        var parsed = JSON.parse_string(file.get_as_text())
        if parsed is Dictionary:
            for feature in parsed.get("features", []):
                var country_name := str(feature.get("properties", {}).get("name", ""))
                if not country_name.is_empty() and not all_country_names.has(country_name):
                    all_country_names.append(country_name)
    all_country_names.sort()
    if not all_country_names.has("Iran"):
        all_country_names.append("Iran")

func _clear_screen() -> void:
    if is_instance_valid(screen_root):
        screen_root.queue_free()
    screen_root = Control.new()
    screen_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(screen_root)

func _style(color: Color, radius: int = 14) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = color
    s.corner_radius_top_left = radius
    s.corner_radius_top_right = radius
    s.corner_radius_bottom_left = radius
    s.corner_radius_bottom_right = radius
    s.content_margin_left = 14
    s.content_margin_right = 14
    s.content_margin_top = 12
    s.content_margin_bottom = 12
    return s

func _make_button(caption: String, callback: Callable, min_height: int = 48) -> Button:
    var b := Button.new()
    b.text = caption
    b.custom_minimum_size = Vector2(220, min_height)
    b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    b.pressed.connect(callback)
    return b

func _build_menu() -> void:
    _clear_screen()
    var bg := ColorRect.new()
    bg.color = Color("#101923")
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    screen_root.add_child(bg)
    var center := CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    screen_root.add_child(center)
    var panel := PanelContainer.new()
    panel.custom_minimum_size = Vector2(330, 0)
    panel.add_theme_stylebox_override("panel", _style(PANEL, 20))
    center.add_child(panel)
    var col := VBoxContainer.new()
    col.add_theme_constant_override("separation", 14)
    panel.add_child(col)

    var title := Label.new()
    title.text = "WORLD EMPIRE"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 30)
    title.add_theme_color_override("font_color", ACCENT)
    col.add_child(title)
    var subtitle := Label.new()
    subtitle.text = "امپراتوری جهان"
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.add_theme_font_size_override("font_size", 21)
    col.add_child(subtitle)
    col.add_child(_make_button("شروع بازی", _show_country_selection, 56))
    col.add_child(_make_button("تنظیمات", _show_settings))
    col.add_child(_make_button("زبان: فارسی", _show_language))
    col.add_child(_make_button("درباره ما", _show_about))
    var version := Label.new()
    version.text = "نسخهٔ آزمایشی ۰.۲"
    version.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    version.add_theme_color_override("font_color", Color("#aab7c4"))
    col.add_child(version)

func _show_settings() -> void:
    var dialog := AcceptDialog.new()
    dialog.title = "تنظیمات"
    dialog.dialog_text = "تنظیمات نسخهٔ آزمایشی\n\nنمایش: سازگار با صفحهٔ موبایل\nذخیرهٔ بازی: در نسخهٔ بعدی اضافه می‌شود."
    add_child(dialog)
    dialog.popup_centered()

func _show_language() -> void:
    var dialog := ConfirmationDialog.new()
    dialog.title = "انتخاب زبان"
    dialog.dialog_text = "زبان فعلی: فارسی\nزبان انگلیسی در به‌روزرسانی بعدی کامل می‌شود."
    add_child(dialog)
    dialog.get_ok_button().text = "فارسی"
    dialog.get_cancel_button().text = "بستن"
    dialog.popup_centered()

func _show_about() -> void:
    var dialog := AcceptDialog.new()
    dialog.title = "دربارهٔ ما"
    dialog.dialog_text = "WORLD EMPIRE — امپراتوری جهان\nیک بازی راهبردی تک‌نفره با تمرکز بر مدیریت کشور، اقتصاد و دیپلماسی.\nنسخهٔ فعلی یک نمونهٔ اولیه در حال توسعه است."
    add_child(dialog)
    dialog.popup_centered()

func _show_country_selection() -> void:
    _clear_screen()
    var outer := VBoxContainer.new()
    outer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    outer.add_theme_constant_override("separation", 14)
    outer.add_theme_constant_override("margin_left", 22)
    outer.add_theme_constant_override("margin_right", 22)
    outer.add_theme_constant_override("margin_top", 22)
    outer.add_theme_constant_override("margin_bottom", 22)
    screen_root.add_child(outer)

    var title := Label.new()
    title.text = "انتخاب کشور برای شروع"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 26)
    title.add_theme_color_override("font_color", ACCENT)
    outer.add_child(title)
    var hint := Label.new()
    hint.text = "کشور موردنظرت را انتخاب کن؛ مشخصات آن را ببین و سپس وارد نقشهٔ جهان شو."
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    outer.add_child(hint)

    var card := PanelContainer.new()
    card.size_flags_vertical = Control.SIZE_EXPAND_FILL
    card.add_theme_stylebox_override("panel", _style(PANEL))
    outer.add_child(card)
    var col := VBoxContainer.new()
    col.add_theme_constant_override("separation", 12)
    card.add_child(col)
    var choose_label := Label.new()
    choose_label.text = "کشور"
    col.add_child(choose_label)
    country_select = OptionButton.new()
    country_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    for country_name in all_country_names:
        country_select.add_item(_country_display(country_name))
    var iran_index := all_country_names.find("Iran")
    if iran_index >= 0:
        country_select.select(iran_index)
    country_select.item_selected.connect(_on_country_selected)
    col.add_child(country_select)

    info_label = Label.new()
    info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    info_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
    col.add_child(info_label)
    _show_country_profile()
    var enter := _make_button("تأیید کشور و ورود به بازی", _enter_world, 54)
    enter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    col.add_child(enter)
    var back := _make_button("بازگشت به منوی اصلی", _build_menu)
    back.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    col.add_child(back)

func _country_display(country_name: String) -> String:
    if country_data.has(country_name):
        return str(country_data[country_name].get("fa", country_name))
    return country_name

func _on_country_selected(index: int) -> void:
    if index >= 0 and index < all_country_names.size():
        selected_country = all_country_names[index]
        selected_country_fa = _country_display(selected_country)
        _show_country_profile()

func _show_country_profile() -> void:
    if not is_instance_valid(info_label):
        return
    var data: Dictionary = country_data.get(selected_country, {})
    if data.is_empty():
        info_label.text = "کشور: %s\n\nمرز جغرافیایی این کشور روی نقشه موجود است. اطلاعات پایتخت، مساحت و رهبر در پایگاه اطلاعاتی نسخهٔ بعدی تکمیل می‌شود." % _country_display(selected_country)
    else:
        info_label.text = "کشور: %s\nپایتخت: %s\nمساحت: %s\nرهبر: %s\n\nپس از تأیید، وارد نقشهٔ جهان می‌شوی." % [data.fa, data.capital, data.area, data.leader]

func _enter_world() -> void:
    selected_country_fa = _country_display(selected_country)
    _build_game_screen()

func _build_game_screen() -> void:
    _clear_screen()
    var root := VBoxContainer.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.add_theme_constant_override("separation", 8)
    screen_root.add_child(root)

    var header := PanelContainer.new()
    header.add_theme_stylebox_override("panel", _style(PANEL, 10))
    root.add_child(header)
    var header_row := HBoxContainer.new()
    header.add_child(header_row)
    var title := Label.new()
    title.text = "WORLD EMPIRE"
    title.add_theme_color_override("font_color", ACCENT)
    title.add_theme_font_size_override("font_size", 20)
    header_row.add_child(title)
    header_row.add_spacer(false)
    day_label = Label.new()
    header_row.add_child(day_label)
    treasury_label = Label.new()
    header_row.add_child(treasury_label)
    _refresh_header()

    var body := HBoxContainer.new()
    body.size_flags_vertical = Control.SIZE_EXPAND_FILL
    body.add_theme_constant_override("separation", 8)
    root.add_child(body)

    var side := PanelContainer.new()
    side.custom_minimum_size.x = 205
    side.add_theme_stylebox_override("panel", _style(PANEL, 10))
    body.add_child(side)
    var side_col := VBoxContainer.new()
    side_col.add_theme_constant_override("separation", 8)
    side.add_child(side_col)
    var profile_title := Label.new()
    profile_title.text = "کشور شما: " + selected_country_fa
    profile_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    profile_title.add_theme_color_override("font_color", ACCENT)
    side_col.add_child(profile_title)
    info_label = Label.new()
    info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    info_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
    side_col.add_child(info_label)
    _show_country_profile()
    var next_btn := _make_button("پایان روز", _next_day, 42)
    next_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    side_col.add_child(next_btn)
    var menu_btn := _make_button("منوی اصلی", _build_menu, 42)
    menu_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    side_col.add_child(menu_btn)

    var center := VBoxContainer.new()
    center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    center.size_flags_vertical = Control.SIZE_EXPAND_FILL
    center.add_theme_constant_override("separation", 6)
    body.add_child(center)
    var map_title := Label.new()
    map_title.text = "نقشهٔ جهان — برای انتخاب کشور روی آن بزن"
    map_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    map_title.add_theme_color_override("font_color", ACCENT)
    center.add_child(map_title)
    var map = MAP_SCRIPT.new()
    map.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    map.size_flags_vertical = Control.SIZE_EXPAND_FILL
    map.country_clicked.connect(_on_map_country_clicked)
    center.add_child(map)

    var actions := GridContainer.new()
    actions.columns = 2
    actions.add_theme_constant_override("h_separation", 6)
    actions.add_theme_constant_override("v_separation", 6)
    root.add_child(actions)
    for section in ["دیپلماسی", "ساختمان‌ها", "رسانه جهان", "وضعیت کشور"]:
        var b := Button.new()
        b.text = section
        b.custom_minimum_size = Vector2(100, 42)
        b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        b.pressed.connect(_show_section.bind(section))
        actions.add_child(b)

func _on_map_country_clicked(country_name: String) -> void:
    selected_country = country_name
    selected_country_fa = _country_display(country_name)
    _show_country_profile()
    _show_message("کشور انتخاب‌شده روی نقشه: " + selected_country_fa)

func _refresh_header() -> void:
    if is_instance_valid(day_label):
        day_label.text = "روز %s" % _persian_number(day)
    if is_instance_valid(treasury_label):
        treasury_label.text = "خزانه: %s" % _persian_number(treasury)

func _next_day() -> void:
    day += 1
    treasury += 2500
    if day % 3 == 0:
        news_items.push_front("روز %s: خزانه کشور درآمد روزانه دریافت کرد." % _persian_number(day))
        if news_items.size() > 8:
            news_items.pop_back()
    _refresh_header()
    _show_country_profile()

func _persian_number(value: int) -> String:
    var out := ""
    for ch in str(value):
        if ch >= "0" and ch <= "9":
            out += String.chr(ch.unicode_at(0) + 1728)
        else:
            out += ch
    return out

func _open_window(section: String) -> VBoxContainer:
    var window := Window.new()
    window.title = section
    window.size = Vector2i(440, 460)
    window.transient = true
    window.exclusive = true
    add_child(window)
    var panel := VBoxContainer.new()
    panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    panel.add_theme_constant_override("separation", 12)
    window.add_child(panel)
    window.popup_centered()
    return panel

func _show_section(section: String) -> void:
    var panel := _open_window(section)
    if section == "دیپلماسی":
        var summary := Label.new()
        summary.text = "روابط دیپلماتیک: %s از ۱۰۰\nکشور هدف: %s" % [_persian_number(relations), selected_country_fa]
        panel.add_child(summary)
        var improve := Button.new()
        improve.text = "گفت‌وگوی دیپلماتیک (+۱۰)"
        improve.pressed.connect(_change_relations.bind(10))
        panel.add_child(improve)
        var trade := Button.new()
        trade.text = "پیشنهاد توافق تجاری (هزینه ۵۰۰۰)"
        trade.pressed.connect(_trade_agreement)
        panel.add_child(trade)
        var lower := Button.new()
        lower.text = "کاهش روابط دیپلماتیک (-۱۰)"
        lower.pressed.connect(_change_relations.bind(-10))
        panel.add_child(lower)
    elif section == "ساختمان‌ها":
        var intro := Label.new()
        intro.text = "زیرساخت‌های کشور را بساز."
        panel.add_child(intro)
        for item in [{"name":"نیروگاه", "cost":18000},{"name":"پالایشگاه نفت", "cost":25000},{"name":"کارخانه", "cost":22000},{"name":"فرودگاه", "cost":30000},{"name":"پادگان", "cost":20000}]:
            var b := Button.new()
            b.text = "%s — هزینه: %s" % [item.name, _persian_number(item.cost)]
            b.pressed.connect(_buy_building.bind(item.name, item.cost))
            panel.add_child(b)
        var list := Label.new()
        list.text = "ساختمان‌های فعلی: " + (", ".join(buildings) if not buildings.is_empty() else "هیچ")
        list.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        panel.add_child(list)
    elif section == "رسانه جهان":
        for item in news_items:
            var article := Label.new()
            article.text = "• " + item
            article.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
            panel.add_child(article)
    else:
        var status := Label.new()
        status.text = "ثبات داخلی: ۷۲ از ۱۰۰\nآمادگی ملی: ۶۰ از ۱۰۰\nاین بخش شاخص‌های کلی کشور را نمایش می‌دهد."
        status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        panel.add_child(status)

func _change_relations(amount: int) -> void:
    relations = clampi(relations + amount, 0, 100)
    _show_country_profile()

func _trade_agreement() -> void:
    if treasury < 5000:
        _show_message("خزانه برای این توافق کافی نیست.")
        return
    treasury -= 5000
    relations = clampi(relations + 15, 0, 100)
    _refresh_header()
    _show_country_profile()
    news_items.push_front("توافق تجاری با %s پیشنهاد شد." % selected_country_fa)

func _buy_building(building_name: String, cost: int) -> void:
    if treasury < cost:
        _show_message("موجودی خزانه کافی نیست.")
        return
    treasury -= cost
    buildings.append(building_name)
    _refresh_header()
    _show_country_profile()
    news_items.push_front("ساخت «%s» در %s آغاز شد." % [building_name, selected_country_fa])

func _show_message(message: String) -> void:
    var dialog := AcceptDialog.new()
    dialog.dialog_text = message
    add_child(dialog)
    dialog.popup_centered()

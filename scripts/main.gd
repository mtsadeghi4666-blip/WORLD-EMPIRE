extends Control

const PANEL := Color("#172536")
const ACCENT := Color("#d9ad52")
const TEXT := Color("#f3f0e8")
const BACKGROUND := Color("#0b1420")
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
var world_map_control: Control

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
    _load_game_state()
    _build_menu()

func _load_game_state() -> void:
    var config := ConfigFile.new()
    if config.load("user://world_empire_save.cfg") != OK:
        return
    treasury = int(config.get_value("game", "treasury", treasury))
    day = int(config.get_value("game", "day", day))
    relations = int(config.get_value("game", "relations", relations))
    selected_country = str(config.get_value("game", "selected_country", selected_country))
    selected_country_fa = _country_display(selected_country)
    var saved_buildings = config.get_value("game", "buildings", [])
    buildings.clear()
    if saved_buildings is Array:
        for building in saved_buildings:
            buildings.append(str(building))

func _save_game_state() -> void:
    var config := ConfigFile.new()
    config.set_value("game", "treasury", treasury)
    config.set_value("game", "day", day)
    config.set_value("game", "relations", relations)
    config.set_value("game", "selected_country", selected_country)
    config.set_value("game", "buildings", buildings)
    config.save("user://world_empire_save.cfg")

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
    screen_root.theme = _make_theme()
    screen_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(screen_root)

func _make_theme() -> Theme:
    var theme := Theme.new()
    theme.set_color("font_color", "Label", TEXT)
    theme.set_color("font_color", "Button", ACCENT)
    theme.set_color("font_hover_color", "Button", BACKGROUND)
    theme.set_color("font_pressed_color", "Button", BACKGROUND)
    theme.set_font_size("font_size", "Button", 15)
    theme.set_font_size("font_size", "Label", 15)
    var normal := _style(PANEL, 10)
    var hover := _style(ACCENT, 10)
    var pressed := _style(ACCENT.darkened(0.12), 10)
    theme.set_stylebox("normal", "Button", normal)
    theme.set_stylebox("hover", "Button", hover)
    theme.set_stylebox("pressed", "Button", pressed)
    theme.set_stylebox("focus", "Button", normal)
    theme.set_stylebox("disabled", "Button", normal)
    return theme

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
    bg.color = BACKGROUND
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    screen_root.add_child(bg)

    var artwork := TextureRect.new()
    artwork.texture = load("res://assets/menu_background.svg")
    artwork.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    artwork.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    artwork.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
    artwork.modulate = Color(0.82, 0.84, 0.88, 0.82)
    artwork.mouse_filter = Control.MOUSE_FILTER_IGNORE
    screen_root.add_child(artwork)

    var layout := VBoxContainer.new()
    layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    layout.add_theme_constant_override("separation", 10)
    layout.add_theme_constant_override("margin_left", 22)
    layout.add_theme_constant_override("margin_right", 22)
    layout.add_theme_constant_override("margin_top", 22)
    layout.add_theme_constant_override("margin_bottom", 18)
    screen_root.add_child(layout)

    var title := Label.new()
    title.text = "WORLD EMPIRE"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 42)
    title.add_theme_color_override("font_color", Color("#f3d17b"))
    title.add_theme_color_override("font_shadow_color", Color("#02060b"))
    title.add_theme_constant_override("shadow_offset_x", 3)
    title.add_theme_constant_override("shadow_offset_y", 4)
    layout.add_child(title)
    var subtitle := Label.new()
    subtitle.text = "امپراتوری جهان  •  مدیریت کشورها و سرنوشت جهان"
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.add_theme_color_override("font_color", TEXT)
    layout.add_child(subtitle)

    var gallery := GridContainer.new()
    gallery.columns = 2
    gallery.size_flags_vertical = Control.SIZE_EXPAND_FILL
    gallery.add_theme_constant_override("h_separation", 9)
    gallery.add_theme_constant_override("v_separation", 9)
    layout.add_child(gallery)
    var scenes := [
        ["نقشه جهان", "مرزها و کشورها", "◉"],
        ["شهرهای بزرگ", "توسعه و مدیریت", "▦"],
        ["اقتصاد جهانی", "انرژی و تجارت", "◆"],
        ["دیپلماسی", "روابط میان کشورها", "◎"]
    ]
    for item in scenes:
        var tile := PanelContainer.new()
        tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        tile.size_flags_vertical = Control.SIZE_EXPAND_FILL
        tile.add_theme_stylebox_override("panel", _style(PANEL, 18))
        gallery.add_child(tile)
        var tile_col := VBoxContainer.new()
        tile_col.alignment = BoxContainer.ALIGNMENT_CENTER
        tile_col.add_theme_constant_override("separation", 5)
        tile.add_child(tile_col)
        var art := Label.new()
        art.text = item[2]
        art.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        art.add_theme_font_size_override("font_size", 34)
        art.add_theme_color_override("font_color", ACCENT)
        tile_col.add_child(art)
        var name := Label.new()
        name.text = item[0]
        name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        name.add_theme_color_override("font_color", ACCENT)
        name.add_theme_font_size_override("font_size", 17)
        tile_col.add_child(name)
        var desc := Label.new()
        desc.text = item[1]
        desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        desc.add_theme_color_override("font_color", TEXT)
        tile_col.add_child(desc)

    var start := _make_button("شروع بازی", _show_country_selection, 56)
    start.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    layout.add_child(start)
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 8)
    layout.add_child(row)
    for caption in ["تنظیمات", "زبان: فارسی", "درباره ما"]:
        var b := Button.new()
        b.text = caption
        b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        b.custom_minimum_size.y = 44
        if caption == "تنظیمات":
            b.pressed.connect(_show_settings)
        elif caption == "زبان: فارسی":
            b.pressed.connect(_show_language)
        else:
            b.pressed.connect(_show_about)
        row.add_child(b)
    var version := Label.new()
    version.text = "نسخه آزمایشی ۰.۳"
    version.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    version.add_theme_color_override("font_color", ACCENT)
    layout.add_child(version)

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
    var translated := {
        "Afghanistan":"افغانستان", "Albania":"آلبانی", "Algeria":"الجزایر",
        "Angola":"آنگولا", "Argentina":"آرژانتین", "Armenia":"ارمنستان",
        "Australia":"استرالیا", "Austria":"اتریش", "Azerbaijan":"جمهوری آذربایجان",
        "Bahrain":"بحرین", "Bangladesh":"بنگلادش", "Belarus":"بلاروس",
        "Belgium":"بلژیک", "Bolivia":"بولیوی", "Brazil":"برزیل",
        "Bulgaria":"بلغارستان", "Cambodia":"کامبوج", "Cameroon":"کامرون",
        "Canada":"کانادا", "Chile":"شیلی", "Colombia":"کلمبیا",
        "Croatia":"کرواسی", "Cuba":"کوبا", "Cyprus":"قبرس",
        "Czechia":"جمهوری چک", "Denmark":"دانمارک", "Ecuador":"اکوادور",
        "Egypt":"مصر", "Ethiopia":"اتیوپی", "Finland":"فنلاند",
        "Greece":"یونان", "Hungary":"مجارستان", "Iceland":"ایسلند",
        "India":"هند", "Indonesia":"اندونزی", "Ireland":"ایرلند",
        "Israel":"اسرائیل", "Italy":"ایتالیا", "Japan":"ژاپن",
        "Jordan":"اردن", "Kazakhstan":"قزاقستان", "Kenya":"کنیا",
        "Kuwait":"کویت", "Lebanon":"لبنان", "Libya":"لیبی",
        "Malaysia":"مالزی", "Mexico":"مکزیک", "Morocco":"مراکش",
        "Nepal":"نپال", "Netherlands":"هلند", "New Zealand":"نیوزیلند",
        "Nigeria":"نیجریه", "North Korea":"کره شمالی", "Norway":"نروژ",
        "Oman":"عمان", "Pakistan":"پاکستان", "Peru":"پرو",
        "Philippines":"فیلیپین", "Poland":"لهستان", "Portugal":"پرتغال",
        "Qatar":"قطر", "Romania":"رومانی", "Saudi Arabia":"عربستان سعودی",
        "Serbia":"صربستان", "Singapore":"سنگاپور", "Somalia":"سومالی",
        "South Africa":"آفریقای جنوبی", "South Korea":"کره جنوبی",
        "Spain":"اسپانیا", "Sri Lanka":"سری‌لانکا", "Sudan":"سودان",
        "Sweden":"سوئد", "Switzerland":"سوئیس", "Syria":"سوریه",
        "Thailand":"تایلند", "Tunisia":"تونس", "Turkmenistan":"ترکمنستان",
        "Ukraine":"اوکراین", "United Arab Emirates":"امارات متحده عربی",
        "United Kingdom":"بریتانیا", "Uzbekistan":"ازبکستان",
        "Venezuela":"ونزوئلا", "Vietnam":"ویتنام", "Yemen":"یمن",
        "Zimbabwe":"زیمبابوه", "United Republic of Tanzania":"تانزانیا",
        "Democratic Republic of the Congo":"جمهوری دموکراتیک کنگو",
        "Côte d'Ivoire":"ساحل عاج", "Bosnia and Herzegovina":"بوسنی و هرزگوین",
        "North Macedonia":"مقدونیه شمالی", "Myanmar":"میانمار",
        "Laos":"لائوس", "Mongolia":"مغولستان", "Uruguay":"اروگوئه",
        "Paraguay":"پاراگوئه", "Panama":"پاناما", "Costa Rica":"کاستاریکا",
        "Dominican Republic":"جمهوری دومینیکن", "Honduras":"هندوراس",
        "Guatemala":"گواتمالا", "El Salvador":"السالوادور", "Nicaragua":"نیکاراگوئه",
        "Ghana":"غنا", "Senegal":"سنگال", "Mali":"مالی", "Niger":"نیجر",
        "Chad":"چاد", "Uganda":"اوگاندا", "Rwanda":"رواندا",
        "Madagascar":"ماداگاسکار", "Mozambique":"موزامبیک", "Namibia":"نامیبیا",
        "Botswana":"بوتسوانا", "Zambia":"زامبیا", "Malawi":"مالاوی",
        "Georgia":"گرجستان", "Kyrgyzstan":"قرقیزستان", "Tajikistan":"تاجیکستان",
        "Brunei":"برونئی", "Timor-Leste":"تیمور شرقی", "Papua New Guinea":"پاپوآ گینه نو",
        "Antarctica":"جنوبگان", "Belize":"بلیز", "Benin":"بنین", "Bhutan":"بوتان",
        "Burkina Faso":"بورکینافاسو", "Burundi":"بوروندی", "Central African Republic":"جمهوری آفریقای مرکزی",
        "Djibouti":"جیبوتی", "East Timor":"تیمور شرقی", "Equatorial Guinea":"گینه استوایی",
        "Eritrea":"اریتره", "Estonia":"استونی", "Falkland Islands":"جزایر فالکلند",
        "French Southern and Antarctic Lands":"سرزمین‌های جنوبی و جنوبگانی فرانسه",
        "Gabon":"گابن", "Gambia":"گامبیا", "Greenland":"گرینلند", "Guinea":"گینه",
        "Guinea-Bissau":"گینه بیسائو", "Guyana":"گویان", "Haiti":"هائیتی",
        "Ivory Coast":"ساحل عاج", "Jamaica":"جامائیکا", "Kosovo":"کوزوو",
        "Latvia":"لتونی", "Lesotho":"لسوتو", "Liberia":"لیبریا", "Lithuania":"لیتوانی",
        "Luxembourg":"لوکزامبورگ", "Mauritania":"موریتانی", "Moldova":"مولداوی",
        "Montenegro":"مونته‌نگرو", "New Caledonia":"کالدونیای جدید",
        "Palestine":"فلسطین", "Puerto Rico":"پورتوریکو", "Republic of Serbia":"صربستان",
        "Republic of the Congo":"جمهوری کنگو", "Sierra Leone":"سیرالئون",
        "Slovakia":"اسلواکی", "Slovenia":"اسلوونی", "Solomon Islands":"جزایر سلیمان",
        "Somaliland":"سومالی‌لند", "South Sudan":"سودان جنوبی", "Suriname":"سورینام",
        "Taiwan":"تایوان", "The Bahamas":"باهاما", "Togo":"توگو",
        "Trinidad and Tobago":"ترینیداد و توباگو", "Vanuatu":"وانواتو",
        "Western Sahara":"صحرای غربی", "eSwatini":"اسواتینی",
        "Northern Cyprus":"قبرس شمالی"
    }
    return str(translated.get(country_name, country_name))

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
    root.add_theme_constant_override("separation", 5)
    root.add_theme_constant_override("margin_left", 6)
    root.add_theme_constant_override("margin_right", 6)
    root.add_theme_constant_override("margin_top", 5)
    root.add_theme_constant_override("margin_bottom", 5)
    screen_root.add_child(root)

    var header := PanelContainer.new()
    header.add_theme_stylebox_override("panel", _style(PANEL, 10))
    root.add_child(header)
    var header_row := HBoxContainer.new()
    header_row.add_theme_constant_override("separation", 12)
    header.add_child(header_row)
    var title := Label.new()
    title.text = "WORLD EMPIRE"
    title.add_theme_color_override("font_color", ACCENT)
    title.add_theme_font_size_override("font_size", 18)
    header_row.add_child(title)
    header_row.add_spacer(false)
    day_label = Label.new()
    header_row.add_child(day_label)
    treasury_label = Label.new()
    header_row.add_child(treasury_label)
    var media_toggle := Button.new()
    media_toggle.text = "رسانه ▾"
    media_toggle.pressed.connect(_toggle_media_drawer)
    header_row.add_child(media_toggle)
    var next_btn := Button.new()
    next_btn.text = "پایان روز"
    next_btn.pressed.connect(_next_day)
    header_row.add_child(next_btn)
    _refresh_header()

    var map_title := Label.new()
    map_title.text = "نقشه جهان  •  برای دیدن کشورها روی نقشه بزن"
    map_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    map_title.add_theme_color_override("font_color", ACCENT)
    root.add_child(map_title)

    var map_frame := PanelContainer.new()
    map_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    map_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
    map_frame.add_theme_stylebox_override("panel", _style(PANEL, 14))
    root.add_child(map_frame)
    var map_margin := MarginContainer.new()
    map_margin.add_theme_constant_override("margin_left", 7)
    map_margin.add_theme_constant_override("margin_right", 7)
    map_margin.add_theme_constant_override("margin_top", 7)
    map_margin.add_theme_constant_override("margin_bottom", 7)
    map_frame.add_child(map_margin)
    var map = MAP_SCRIPT.new()
    world_map_control = map
    map.set_selected_country(selected_country)
    map.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    map.size_flags_vertical = Control.SIZE_EXPAND_FILL
    map.custom_minimum_size = Vector2(300, 260)
    map.country_clicked.connect(_on_map_country_clicked)
    map_margin.add_child(map)

    var selected_hint := Label.new()
    selected_hint.name = "SelectedCountryHint"
    selected_hint.text = "کشور انتخاب‌شده: " + selected_country_fa
    selected_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    selected_hint.add_theme_color_override("font_color", ACCENT)
    root.add_child(selected_hint)

    var dock_panel := PanelContainer.new()
    dock_panel.add_theme_stylebox_override("panel", _style(PANEL, 12))
    root.add_child(dock_panel)
    var dock_scroll := ScrollContainer.new()
    dock_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
    dock_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    dock_scroll.custom_minimum_size.y = 68
    dock_panel.add_child(dock_scroll)
    var dock := HBoxContainer.new()
    dock.add_theme_constant_override("separation", 8)
    dock.alignment = BoxContainer.ALIGNMENT_CENTER
    dock_scroll.add_child(dock)
    var sections := [
        ["شهر", "⌂"],
        ["ارتش", "⬡"],
        ["اقتصاد", "◈"],
        ["دیپلماسی", "◇"],
        ["وضعیت کشور", "▤"]
    ]
    for item in sections:
        var tile := Button.new()
        tile.text = item[1] + "\n" + item[0]
        tile.custom_minimum_size = Vector2(104, 60)
        tile.add_theme_font_size_override("font_size", 13)
        tile.pressed.connect(_show_section.bind(item[0]))
        dock.add_child(tile)

    var drawer := PanelContainer.new()
    drawer.name = "MediaDrawer"
    drawer.visible = false
    drawer.anchor_left = 0.53
    drawer.anchor_right = 1.0
    drawer.anchor_top = 0.12
    drawer.anchor_bottom = 0.72
    drawer.offset_left = 0
    drawer.offset_right = -8
    drawer.offset_top = 0
    drawer.offset_bottom = 0
    drawer.add_theme_stylebox_override("panel", _style(PANEL, 16))
    screen_root.add_child(drawer)
    var drawer_col := VBoxContainer.new()
    drawer_col.add_theme_constant_override("separation", 10)
    drawer.add_child(drawer_col)
    var drawer_title := Label.new()
    drawer_title.text = "رسانه جهان"
    drawer_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    drawer_title.add_theme_color_override("font_color", ACCENT)
    drawer_col.add_child(drawer_title)
    var news_button := Button.new()
    news_button.text = "اخبار"
    news_button.custom_minimum_size.y = 48
    news_button.pressed.connect(_show_news)
    drawer_col.add_child(news_button)

func _toggle_media_drawer() -> void:
    var drawer := screen_root.find_child("MediaDrawer", true, false)
    if drawer is Control:
        drawer.visible = not drawer.visible

func _show_news() -> void:
    var panel := _open_window("اخبار جهان")
    var scroll := ScrollContainer.new()
    scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    panel.add_child(scroll)
    var list := VBoxContainer.new()
    list.add_theme_constant_override("separation", 10)
    scroll.add_child(list)
    for item in news_items:
        var article := Label.new()
        article.text = "• " + item
        article.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        article.custom_minimum_size.x = 340
        list.add_child(article)

func _update_selected_country_hint() -> void:
    var hint := screen_root.find_child("SelectedCountryHint", true, false)
    if hint is Label:
        hint.text = "کشور انتخاب‌شده: " + selected_country_fa

func _on_map_country_clicked(country_name: String) -> void:
    selected_country = country_name
    selected_country_fa = _country_display(country_name)
    if is_instance_valid(world_map_control):
        world_map_control.set_selected_country(country_name)
    _update_selected_country_hint()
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
    _save_game_state()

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
    elif section == "شهر":
        _add_building_group(panel, "ساخت و توسعه شهر", [
            {"name":"پناهگاه", "cost":9000},
            {"name":"استخراج‌گر نفت", "cost":18000},
            {"name":"نیروگاه", "cost":18000},
            {"name":"نیروگاه خورشیدی", "cost":16000},
            {"name":"کارخانه", "cost":22000}
        ])
    elif section == "ارتش":
        _add_building_group(panel, "تأسیسات و مراکز پشتیبانی (مدل‌سازی نمادین بازی)", [
            {"name":"فرودگاه نظامی", "cost":30000},
            {"name":"پادگان", "cost":20000},
            {"name":"کارخانه تجهیزات زمینی", "cost":28000},
            {"name":"مرکز پژوهش و فناوری", "cost":35000},
            {"name":"مرکز پشتیبانی و نگهداری", "cost":24000},
            {"name":"مرکز امداد و درمان", "cost":18000},
            {"name":"مرکز انرژی هسته‌ای و پژوهش", "cost":45000}
        ])
    elif section == "اقتصاد":
        _add_building_group(panel, "توسعه اقتصادی", [
            {"name":"بازار تجاری", "cost":12000},
            {"name":"بندر بازرگانی", "cost":24000},
            {"name":"مرکز مالی", "cost":26000}
        ])
    else:
        var status := Label.new()
        status.text = "ثبات داخلی: ۷۲ از ۱۰۰\nآمادگی ملی: ۶۰ از ۱۰۰\nساختمان‌های ثبت‌شده: %s" % _persian_number(buildings.size())
        status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        panel.add_child(status)

func _add_building_group(panel: VBoxContainer, heading: String, items: Array) -> void:
    var intro := Label.new()
    intro.text = heading
    intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    intro.add_theme_color_override("font_color", ACCENT)
    panel.add_child(intro)
    for item in items:
        var b := Button.new()
        b.text = "%s  •  هزینه: %s" % [item.name, _persian_number(item.cost)]
        b.custom_minimum_size.y = 44
        b.pressed.connect(_buy_building.bind(item.name, item.cost))
        panel.add_child(b)
    var list := Label.new()
    list.text = "ساختمان‌های ساخته‌شده: " + (", ".join(buildings) if not buildings.is_empty() else "هنوز موردی ساخته نشده")
    list.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    panel.add_child(list)

func _change_relations(amount: int) -> void:
    relations = clampi(relations + amount, 0, 100)
    _save_game_state()

func _trade_agreement() -> void:
    if treasury < 5000:
        _show_message("خزانه برای این توافق کافی نیست.")
        return
    treasury -= 5000
    relations = clampi(relations + 15, 0, 100)
    _refresh_header()
    _show_country_profile()
    news_items.push_front("توافق تجاری با %s پیشنهاد شد." % selected_country_fa)
    _save_game_state()

func _buy_building(building_name: String, cost: int) -> void:
    if treasury < cost:
        _show_message("موجودی خزانه کافی نیست.")
        return
    treasury -= cost
    buildings.append(building_name)
    _refresh_header()
    _show_country_profile()
    news_items.push_front("ساخت «%s» در %s آغاز شد." % [building_name, selected_country_fa])
    _save_game_state()

func _show_message(message: String) -> void:
    var dialog := AcceptDialog.new()
    dialog.dialog_text = message
    add_child(dialog)
    dialog.popup_centered()

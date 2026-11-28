-- BMZ declarative detail menu. Coordinates below use a top-left origin.
local function load()
	if not bmz or bmz.get_option("bmz_detail_menu", "0") ~= "1"
			or bmz.get_option("bmz_detail_options", "0") ~= "1" then return nil end
	local prefix = "luxe_detail_"
	local function id(name) return prefix .. name end
	local menu = {id = id("menu"), slots = 7, center = 3, step = {274, 0}, raise = 24,
		overscanStart = 300, choicePositions = {}, rows = {}, footer = {}}
	for choice = 0, 7 do menu.choicePositions[choice + 1] = {0, -choice * 41} end
	local parts = {
		bmzDetailMenu = menu,
		source = {
			{id = id("art"), path = "select_skinparts/default_detailoptions/detail-options.png"},
		},
		font = {
			{id = id("font"), path = "select_skinparts/default_commonparts/font_ver1.2.0/font_sub/sub.fnt"},
			{id = id("choices"), path = "select_skinparts/default_detailoptions/font/NotoSansCJKjp-Medium.otf"},
			{id = id("small"), path = "select_skinparts/default_commonparts/font_ver1.2.0/font_sub_small/sub_small.fnt"},
		},
		panel = {
			{id = id("shade"), color = "000000B4"},
			{id = id("footer"), color = "10091B90"},
			{id = id("black"), color = "000000FF"},
		},
		image = {{id = id("hit"), src = -1, w = 1, h = 1}},
		imageset = {}, text = {}, destination = {},
	}
	local function sprite(name, x, y, w, h, source)
		table.insert(parts.image, {id = id(name), src = id(source or "art"), x = x, y = y, w = w, h = h})
	end
	local categories = {0, 0, 1, 0, 2, 4, 3, 0}
	local function cards(name, y, w, h)
		local images = {}
		for index = 0, 4 do sprite(name .. index, index * 260, y, w, h) end
		for _, index in ipairs(categories) do table.insert(images, id(name .. index)) end
		table.insert(parts.imageset, {id = id(name), images = images})
	end
	cards("fill", 0, 258, 550)
	cards("rim", 552, 258, 550)
	cards("button", 1104, 226, 38)
	sprite("cursor", 0, 1156, 264, 76)

	local function text(name, size, align, font, outline)
		table.insert(parts.text, {id = id(name), font = id(font or "font"), size = size,
			align = align or 0, overflow = 1,
			outlineColor = outline and "000000FF" or nil, outlineWidth = outline})
	end
	text("label", 24, 1, "choices", 2)
	text("caption", 14, 1, "choices")
	text("status", 18, 1, "small")
	text("external", 26, 1, "choices")
	text("choice", 20, 1, "choices")
	text("category", 26)
	text("value", 26, 2, "choices")
	text("description", 26)
	text("auxiliary", 26)
	text("reason", 18, 0, "small")

	local function layer(name, x, y, w, h, options)
		local entry = options or {}
		local function frame(px)
			local f = {time = 0, x = px, y = 1080 - y - h, w = w, h = h, acc = 2, a = entry.alpha or 255}
			if entry.color then f.r, f.g, f.b = table.unpack(entry.color) end
			return f
		end
		entry.open = {id = id(name), loop = 300, dst = {frame(x - 1920), {time = 300, x = x}}, blend = entry.blend}
		if not entry.action then
			entry.close = {id = id(name), loop = -1, dst = {frame(x), {time = 300, x = x - 1920}}, blend = entry.blend}
		end
		entry.color, entry.alpha, entry.blend = nil, nil, nil
		return entry
	end
	menu.rows = {
		layer("hit", 9, 180, 258, 550, {action = "select"}),
		layer("fill", 9, 180, 258, 550, {bind = "category"}),
		layer("rim", 9, 180, 258, 550, {bind = "category", unless = {"selected"}, alpha = 100}),
		layer("rim", 9, 180, 258, 550, {bind = "category", when = {"selected"}}),
		layer("label", 138, 198, 234, 32, {bind = "label"}),
		layer("caption", 138, 702, 234, 18, {bind = "caption", categories = {1, 3, 7}, color = {76, 242, 254}}),
		layer("caption", 138, 702, 234, 18, {bind = "caption", categories = {2}, color = {76, 254, 97}}),
		layer("caption", 138, 702, 234, 18, {bind = "caption", categories = {4}, color = {254, 177, 76}}),
		layer("caption", 138, 702, 234, 18, {bind = "caption", categories = {6}, color = {254, 75, 75}}),
		layer("caption", 138, 702, 234, 18, {bind = "caption", categories = {5}, color = {176, 75, 254}}),
		layer("status", 138, 662, 234, 22, {bind = "status", color = {255, 214, 158}}),
		layer("external", 138, 616, 234, 34, {bind = "valueLabel", when = {"outsideChoices"}, color = {255, 214, 158}}),
		-- Draw every background before the cursor glow and its neighbouring labels.
		layer("button", 25, 244, 226, 38, {choices = true, bind = "category"}),
		layer("button", 25, 244, 226, 38, {bind = "category", when = {"numeric"}}),
		layer("cursor", 6, 225, 264, 76, {choices = true, when = {"choiceSelected"}}),
		layer("choice", 138, 245, 210, 32, {choices = true, bind = "choiceLabel", when = {"effective"}}),
		layer("choice", 138, 245, 210, 32, {choices = true, bind = "choiceLabel", unless = {"effective"}, color = {172, 172, 172}}),
		layer("hit", 25, 244, 226, 38, {choices = true, action = "choose", when = {"choiceEditable"}}),
		layer("choice", 138, 245, 210, 32, {bind = "valueLabel", when = {"numeric"}}),
	}
	menu.footer = {
		layer("footer", 9, 746, 1902, 178),
		layer("category", 28, 756, 1260, 36, {bind = "categoryLabel", color = {218, 177, 255}}),
		layer("value", 1892, 756, 520, 36, {bind = "valueLabel"}),
		layer("description", 28, 796, 1864, 36, {bind = "description"}),
		layer("auxiliary", 28, 836, 1864, 36, {bind = "auxiliary", color = {204, 193, 220}}),
		layer("reason", 28, 884, 1864, 24, {bind = "reason", color = {255, 214, 158}}),
	}
	parts.destination = {
		{id = id("shade"), bmzDetailMenuOnly = true, op = {19300, 22}, timer = 22, loop = 300,
			dst = {{time = 0, x = 0, y = 0, w = 1920, h = 1080, a = 0}, {time = 300, a = 255}}},
		{id = id("shade"), bmzDetailMenuOnly = true, op = {19300, -22}, timer = 32, loop = -1,
			dst = {{time = 0, x = 0, y = 0, w = 1920, h = 1080, a = 255}, {time = 300, a = 0}}},
		{id = menu.id, bmzDetailMenuOnly = true},
	}
	-- Keep auxiliary rows out of the pillarbox, preserving transparency inside the canvas.
	for _, x in ipairs({-1920, 1920}) do
		table.insert(parts.destination, {id = id("black"), bmzDetailMenuOnly = true, op = {19300},
			dst = {{x = x, y = 0, w = 1920, h = 1080}}})
	end
	return parts
end

return {parts = {}, load = load}

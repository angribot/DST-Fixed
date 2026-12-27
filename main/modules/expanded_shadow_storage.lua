table.insert(Assets, Asset("ANIM", "anim/ui_portal_shadow_5x4.zip"))

local widget = {
	slotpos = {},
	animbank = "ui_portal_shadow_5x4",
	animbuild = "ui_portal_shadow_5x4",
	animloop = true,
	pos = GLOBAL.Vector3(0, 220, 0),
	side_align_tip = 160,
}

for y = 1.5, -1.5, -1 do
	for x = -2, 2 do
		table.insert(widget.slotpos, GLOBAL.Vector3(75 * x, 75 * y, 0))
	end
end

require("containers").params.shadow_container.widget = widget

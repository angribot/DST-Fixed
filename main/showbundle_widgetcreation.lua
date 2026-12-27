local Vector3 = GLOBAL.Vector3

local containers = require("containers")
local params = containers.params

local function make_2xn_widget(rows)
	local slotpos = {}
	for y = rows - 1, 1 - rows, -2 do
		table.insert(slotpos, Vector3(-37.5, 36 * y))
		table.insert(slotpos, Vector3(37.5, 36 * y))
	end
	local scale, slot_scale = 0.95, 0.55
	local pos_2x2, extra_row_height = 92, 72 * slot_scale * scale
	return {
		widget = {
			slotpos = slotpos,
			animbank = "ui_showbundle_2x" .. rows,
			animbuild = "ui_showbundle_2x" .. rows,
			scale = scale,
			slot_scale = slot_scale,
			bg_scale = 0.46,
			pos = Vector3(0, pos_2x2 + extra_row_height * (rows - 2) / 2),
		},
	}
end

params.showbundle_2x3 = make_2xn_widget(3)
params.showbundle_2x4 = make_2xn_widget(4)

params.showbundle_alterguardianhat = {
	widget = {
		slotpos = {
			Vector3(-75, 38),
			Vector3(0, 38),
			Vector3(75, 38),
			Vector3(-75, -34),
			Vector3(0, -34),
			Vector3(75, -36),
		},
		slotbg = {
			[6] = { image = "alterguardianhat.tex", atlas = GLOBAL.GetInventoryItemAtlas("alterguardianhat.tex") },
		},
		animbank = "ui_showbundle_3x2",
		animbuild = "ui_showbundle_3x2",
		bg_scale = Vector3(0.85, 0.9),
		pos = Vector3(0, 85, 0),
	},
}

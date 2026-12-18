local AddBrainPostInit = AddBrainPostInit
GLOBAL.setfenv(1, GLOBAL)

-- Vanilla brains/bat_bossbrain.lua:BatBossBrain:OnStart (768513): wanders around its home with no max distance, which Wander:GetMaxDistSq squares
-- Vanilla brains/batbrain.lua:BatBrain:OnStart (768513): leashes the same wander to its home within 40
local MAX_WANDER_DIST = 40

local function LeashWander(node)
	if node.name == "Wander" and node.homepos ~= nil and node.maxdist == nil then
		node.maxdist = MAX_WANDER_DIST
	end
	for _, child in ipairs(node.children or {}) do
		LeashWander(child)
	end
end

AddBrainPostInit("bat_bossbrain", function(brain)
	LeashWander(brain.bt.root)
end)

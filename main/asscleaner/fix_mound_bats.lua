-- Vanilla prefabs/mound.lua:onfinishcallback (763928): the Halloween bat task calls pos:Get() on FindNearbyLand's result, which is nil offshore
local function FindLandOrStayOverWater(position, range)
	return GLOBAL.FindNearbyLand(position, range) or position
end

AddPrefabPostInit("mound", function(inst)
	if not GLOBAL.TheWorld.ismastersim then
		return
	end

	local onfinish = inst.components.workable.onfinish
	local env = GLOBAL.getfenv(onfinish)
	if GLOBAL.rawget(env, "FindNearbyLand") == FindLandOrStayOverWater then
		return
	end

	-- Vanilla prefabs/mound.lua:onfinishcallback (763928): reads FindNearbyLand in a DoTaskInTime closure, which takes this function's environment
	GLOBAL.setfenv(onfinish, GLOBAL.setmetatable({ FindNearbyLand = FindLandOrStayOverWater }, { __index = env }))
end)

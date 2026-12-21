local AddPrefabPostInit = AddPrefabPostInit
GLOBAL.setfenv(1, GLOBAL)

-- Vanilla prefabs/hats.lua:fns.iceskater_setowner (768736): records non-player owners without creating the callbacks it later removes from them
local function fix(inst)
	if not TheWorld.ismastersim then
		return
	end
	local equippable = inst.components.equippable
	local onunequipfn = equippable.onunequipfn
	equippable.onunequipfn = function(inst, ...)
		if inst._onstarticeskating == nil then
			inst._owner = nil
		end
		return onunequipfn(inst, ...)
	end
end

AddPrefabPostInit("iceskaterhat", fix)
AddPrefabPostInit("iceskater_wfhat", fix)

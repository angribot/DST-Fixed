modimport("main/actions/repairable_equipment.lua")

local function MakeRepairable(inst)
	if not GLOBAL.TheWorld.ismastersim then
		return
	end
	if not inst.components.inventoryitem then
		return
	end

	if inst.components.finiteuses or inst.components.fueled or inst.components.armor or (inst.components.perishable and inst.components.equippable) then
		inst:AddComponent("sewingnew")
	end
end

AddPrefabPostInitAny(MakeRepairable)
AddComponentPostInit("playercontroller", function(self)
	local do_action_auto_equip = self.DoActionAutoEquip
	self.DoActionAutoEquip = function(self, buffaction, ...)
		if buffaction.action == GLOBAL.ACTIONS.SEWINGNEW then
			return
		end
		return do_action_auto_equip(self, buffaction, ...)
	end
end)

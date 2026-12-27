table.insert(PrefabFiles, "townportal_invisible")

local ENHANCEDSANDSTONE = GLOBAL.Action()

ENHANCEDSANDSTONE.id = "ENHANCEDSANDSTONE"
ENHANCEDSANDSTONE.str = GLOBAL.STRINGS.ACTIONS.USEITEM
ENHANCEDSANDSTONE.fn = function(act)
	if not act.invobject.AnimState:IsCurrentAnimation("inactive") then
		return false
	end
	local doer = act.doer
	if doer.components.inventory then
		local portal = GLOBAL.SpawnPrefab("townportal_invisible")
		portal.entity:SetParent(doer.entity)
		if doer.sg then
			doer.sg:AddStateTag("prechanneling")
			if portal.components.channelable then
				portal.components.channelable:StartChanneling(doer)
			end
		end
		local item = doer.components.inventory:RemoveItem(act.invobject)
		item:Remove()
		return true
	end
end

AddAction(ENHANCEDSANDSTONE)

AddComponentAction("INVENTORY", "enhancedsandstone", function(inst, doer, actions, right)
	if inst.AnimState:IsCurrentAnimation("inactive") then
		table.insert(actions, 1, GLOBAL.ACTIONS.ENHANCEDSANDSTONE)
	end
end)

local handler = GLOBAL.ActionHandler(ENHANCEDSANDSTONE, "dolongaction")
AddStategraphActionHandler("wilson", handler)
AddStategraphActionHandler("wilson_client", handler)

AddPrefabPostInit("townportaltalisman", function(inst)
	if not GLOBAL.TheWorld.ismastersim then
		return
	end

	inst:AddComponent("enhancedsandstone")
end)

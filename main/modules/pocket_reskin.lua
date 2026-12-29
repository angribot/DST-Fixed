local HANDRESKIN = GLOBAL.Action({ mount_valid = true, priority = 5 })

HANDRESKIN.id = "HANDRESKIN"
HANDRESKIN.str = GLOBAL.STRINGS.ACTIONS.CASTSPELL.RESKIN
HANDRESKIN.fn = function(act)
	if not act.invobject then
		return false
	end
	local staff = act.doer.components.inventory:GetEquippedItem(GLOBAL.EQUIPSLOTS.HANDS)
	if not staff or staff.prefab ~= "reskin_tool" then
		return false
	end
	local caster = staff.components.spellcaster
	local act_pos = act:GetActionPoint()
	-- Vanilla components/spellcaster.lua:SpellCaster:CanCast (768999): rejects inventory items in limbo before checking the tool's own rules
	if not caster.can_cast_fn(act.doer, act.invobject, act_pos, staff) then
		return false
	end
	caster:CastSpell(act.invobject, act_pos, act.doer)
	return true
end

AddAction(HANDRESKIN)
local CANT_PREFABS = {
	["cane"] = true,
	["king_cane"] = true,
	["orangestaff"] = true,
	["reskin_tool"] = true,
}

AddComponentAction("INVENTORY", "inventoryitem", function(inst, doer, actions)
	if CANT_PREFABS[inst.prefab] or (inst.replica.equippable and inst.replica.equippable:IsEquipped()) or not GLOBAL.PREFAB_SKINS[inst.prefab] then
		return
	end
	local tool = doer.replica.inventory:GetEquippedItem(GLOBAL.EQUIPSLOTS.HANDS)
	if tool and tool ~= inst and tool.prefab == "reskin_tool" then
		table.insert(actions, GLOBAL.ACTIONS.HANDRESKIN)
	end
end)

local handler = GLOBAL.ActionHandler(HANDRESKIN, "veryquickcastspell")
AddStategraphActionHandler("wilson", handler)
AddStategraphActionHandler("wilson_client", handler)

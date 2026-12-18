local AddAction = AddAction
local AddComponentAction = AddComponentAction
local AddStategraphActionHandler = AddStategraphActionHandler
GLOBAL.setfenv(1, GLOBAL)

local SEWINGNEW = Action({ mount_valid = true })
SEWINGNEW.id = "SEWINGNEW"
SEWINGNEW.str = ACTIONS.REPAIR.str

local function IsDepleted(item)
	local c = item.components
	if c.perishable then
		return c.perishable:GetPercent() <= 0
	elseif c.finiteuses then
		return c.finiteuses:GetUses() <= 0
	elseif c.fueled then
		return c.fueled:IsEmpty()
	elseif c.armor then
		return c.armor:GetPercent() <= 0
	end
	return false
end

-- Vanilla prefabs/inventoryitem_classified.lua:SerializePerish (768513): 63 marks an item without perishable
local function IsDepletedReplica(item)
	local classified = item.replica.inventoryitem.classified
	if classified == nil then
		return false
	end
	local perish = classified.perish:value()
	if perish ~= 63 then
		return perish == 0
	end
	return classified.percentused:value() == 0
end

SEWINGNEW.fn = function(act)
	local sewtool = act.invobject
	local item = act.target
	if sewtool and IsDepleted(sewtool) then
		return false
	end
	if sewtool and sewtool.components.sewingnew and item and (item.components.perishable or item.components.finiteuses or item.components.fueled or item.components.armor) then
		sewtool.components.sewingnew:DoSewing(item, act.doer)
	end
	return true
end

AddAction(SEWINGNEW)
AddComponentAction("USEITEM", "sewingnew", function(inst, doer, target, actions, right)
	if not inst:HasTag("sewingnew") then
		return
	end
	if right then
		if inst.prefab == target.prefab and not IsDepletedReplica(inst) then
			table.insert(actions, 1, ACTIONS.SEWINGNEW)
		end
	end
end)
for _, stage in ipairs({ "wilson", "wilson_client" }) do
	AddStategraphActionHandler(stage, ActionHandler(SEWINGNEW, "dolongaction"))
end

local AddPrefabPostInit = AddPrefabPostInit
GLOBAL.setfenv(1, GLOBAL)
local UpvalueUtil = require("upvalueutil")

-- Vanilla components/weapon.lua:Weapon:OnAttack (765779): spends durability on the first hit, before the projectile bounces
-- Vanilla prefabs/staff_lunarplant.lua:DisableComponents (765779): removes the weapon needed for subsequent bounces
local function disable_components(inst)
	inst:RemoveComponent("equippable")
end

local function break_if_depleted(inst, onfinished)
	if inst.components.finiteuses:GetUses() == 0 then
		onfinished(inst)
	end
end

AddPrefabPostInit("staff_lunarplant", function(inst)
	if not TheWorld.ismastersim then
		return
	end
	local uses = inst.components.finiteuses
	local onfinished = uses.onfinished
	UpvalueUtil.SetUpvalue(onfinished, "onbroken.DisableComponents", disable_components)
	uses:SetIgnoreCombatDurabilityLoss(true)

	local firing = false
	inst:ListenForEvent("weapononprojectilelaunched", function(_, data)
		if data.projectile then
			firing = true
			uses:Use(1)
			firing = false
		end
	end)

	-- Vanilla components/projectile.lua:Projectile:DelayVisibility (765779): a state change from unequipping the staff can cancel a hidden projectile
	uses:SetOnFinished(function(inst)
		if firing then
			inst:DoTaskInTime(inst.projectiledelay + FRAMES, break_if_depleted, onfinished)
		else
			onfinished(inst)
		end
	end)

	-- Vanilla prefabs/staff_lunarplant.lua:OnRepaired (765779): SetupComponents adds weapon again
	local repairable = inst.components.forgerepairable
	local onrepaired = repairable.onrepaired
	repairable:SetOnRepaired(function(inst, ...)
		if not inst.components.equippable then
			inst:RemoveComponent("weapon")
		end
		onrepaired(inst, ...)
	end)
end)

-- Vanilla components/finiteuses.lua:FiniteUses:SetUses (765779): pushes percentusedchange with a negative value before clamping it to 0
local FiniteUses = require("components/finiteuses")
local set_uses = FiniteUses.SetUses
function FiniteUses:SetUses(val)
	val = type(val) == "number" and math.max(val, 0) or val
	set_uses(self, val)
end

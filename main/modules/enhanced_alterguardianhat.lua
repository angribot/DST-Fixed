local AddPrefabPostInit = AddPrefabPostInit
GLOBAL.setfenv(1, GLOBAL)

local GLASH_DAMAGE = 34
local GLASH_PLANAR_DAMAGE = 10
local GLASH_VS_SHADOW_BONUS = 1.1
local MOONGLASS_CONSUME_CHANCE = 0.25
local MOONGLASS_FLASH = { 0.12, 0.33, 0.18 }
local FLASH_STEPS = { 0.5, 1, 0.5 }

local function get_damagemultiplier(attacker)
	local combat = attacker.components.combat
	local mult = math.max(1, combat.damagemultiplier or 1)
	local mightiness = attacker.components.mightiness
	if mightiness ~= nil and mightiness:IsWimpy() then
		-- Vanilla components/mightiness.lua:Mightiness:BecomeState (768999): stores the wimpy multiplier under its owner with the default key
		mult = mult / combat.externaldamagemultipliers:CalculateModifierFromSource(attacker, "key")
	end
	return mult
end

local function do_glash_attack(inst, attacker, target)
	local combat = attacker.components.combat
	local targetcombat = target.components.combat
	local prev_damagemultiplier = combat.damagemultiplier
	local lastattacktype, laststimuli = targetcombat.lastattacktype, targetcombat.laststimuli
	-- Vanilla prefabs/hats.lua:alterguardianhat_updatelight (768999): sets the Gestalts' bonus damage from the slots holding Celestial Jewels
	inst.components.planardamage:SetBaseDamage(GLASH_PLANAR_DAMAGE + inst.lunarseedbonusbasephysicaldamage)
	combat.damagemultiplier = get_damagemultiplier(attacker)
	combat:DoAttack(target, inst, inst)
	combat.damagemultiplier = prev_damagemultiplier
	-- Vanilla stategraphs/commonstates.lua:hit_recovery_delay (768999): picks the delay between hit reactions from the last hit
	targetcombat.lastattacktype, targetcombat.laststimuli = lastattacktype, laststimuli
end

local PUNCHINGBAGS = {
	punchingbag = true,
	punchingbag_lunar = true,
	punchingbag_shadow = true,
}

local function target_testfn(target, owner)
	return target
		and target ~= owner
		and target:IsValid()
		and (PUNCHINGBAGS[target.prefab] or not target:HasTag("structure"))
		and not target:HasAnyTag("wall", "balloon", "smashable", "deck_of_cards")
		and (target.components.health == nil or not target.components.health:IsDead())
end

local function owner_testfn(owner)
	return owner and (owner.components.health == nil or not owner.components.health:IsDead())
end

local function glash_fn(inst, owner, data)
	if not (data and data.from_doattack) or data.weapon == inst or (data.weapon and data.weapon:HasTag("glash")) then
		return
	end

	if owner.components.debuffable:HasDebuff("buff_glash") then
		return
	elseif not inst.components.container:Has("moonglass", 1) then
		return inst.alterguardian_spawngestalt_fn(owner, data)
	elseif not inst._is_active then
		return
	end

	if owner_testfn(owner) then
		local target = data.target
		-- Vanilla prefabs/archive_centipede.lua:OnHealthDelta (768999): removes the combat component when a hit leaves only a husk
		if target_testfn(target, owner) and target.components.combat ~= nil then
			do_glash_attack(inst, owner, target)

			if owner.components.sanity and math.random() < MOONGLASS_CONSUME_CHANCE then
				inst.components.container:ConsumeByName("moonglass", 1)
			end
		end
	end
end

local ALTERGUARDIANHAT_ITEMS = { "alterguardianhatbattery", "spore", "lunarseed" }
local function alterguardianhat_test_fn(container, item, slot)
	return item:HasAnyTag(ALTERGUARDIANHAT_ITEMS)
end

local function OnEntityReplicated(inst)
	if inst.replica.container then
		inst.replica.container.acceptsstacks = true
		inst.replica.container.itemtestfn = alterguardianhat_test_fn
	end
end

local function stop_flash(target)
	target._crown_flash_task:Cancel()
	target._crown_flash_task = nil
end

local function start_flash(target)
	if target._crown_flash_task ~= nil then
		stop_flash(target)
	end
	local colouradder = target.components.colouradder or target:AddComponent("colouradder")
	local r, g, b = unpack(MOONGLASS_FLASH)
	local step = 0
	local function update()
		step = step + 1
		local value = FLASH_STEPS[step]
		if value ~= nil then
			colouradder:PushColour("alterguardianhat", r * value, g * value, b * value, 0)
		else
			colouradder:PopColour("alterguardianhat")
			stop_flash(target)
		end
	end
	target._crown_flash_task = target:DoPeriodicTask(FRAMES, update)
	update()
end

local function on_attack(inst, attacker, target)
	if target and target:IsValid() then
		start_flash(target)
	end
end

AddPrefabPostInit("alterguardianhat", function(inst)
	inst:AddTag("glash")
	inst:AddTag("pseudorangedweapon")
	if not TheWorld.ismastersim then
		inst.OnEntityReplicated = OnEntityReplicated
		return
	end

	local container = inst.components.container
	removesetter(container, "acceptsstacks")
	removesetter(container, "itemtestfn")
	removesetter(container, "type")
	container.type = "head_inv"
	inst.components.container.acceptsstacks = true
	container.itemtestfn = alterguardianhat_test_fn
	if inst.replica.container then
		inst.replica.container.acceptsstacks = true
		inst.replica.container.itemtestfn = alterguardianhat_test_fn
	end
	makereadonly(container, "acceptsstacks")
	makereadonly(container, "itemtestfn")
	makereadonly(container, "type")

	local equippable = inst.components.equippable
	local onequip, onunequip = equippable.onequipfn, equippable.onunequipfn
	local function on_hit_other(owner, data)
		glash_fn(inst, owner, data)
	end
	equippable:SetOnEquip(function(inst, owner, ...)
		onequip(inst, owner, ...)
		inst:RemoveEventCallback("onhitother", inst.alterguardian_spawngestalt_fn, owner)
		inst:ListenForEvent("onhitother", on_hit_other, owner)
	end)
	equippable:SetOnUnequip(function(inst, owner, ...)
		onunequip(inst, owner, ...)
		inst:RemoveEventCallback("onhitother", on_hit_other, owner)
	end)

	inst:AddComponent("weapon")
	inst.components.weapon:SetDamage(GLASH_DAMAGE)
	inst.components.weapon:SetRange(40)
	inst.components.weapon:SetOnAttack(on_attack)

	inst:AddComponent("planardamage")

	inst:AddComponent("damagetypebonus")
	inst.components.damagetypebonus:AddBonus("shadow_aligned", inst, GLASH_VS_SHADOW_BONUS)
end)

AddPrefabPostInit("moonglass", function(inst)
	inst:AddTag("alterguardianhatbattery")
end)

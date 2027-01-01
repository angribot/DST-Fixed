TUNING.WILSON_ATTACK_PERIOD = 0.1

local slots = GLOBAL.EQUIPSLOTS

local function IsBoneArmor(item)
	return item ~= nil and item.prefab == "armorskeleton"
end

-- Vanilla entityscript.lua:EntityScript:PushBufferedAction (770015): even instant EQUIP fails the previous buffered action first
local function HandleArmorSwap(inst, act, run)
	local sg = inst.sg
	if not (sg and sg.currentstate and sg.currentstate.name == "blowdart") then
		return false
	end
	local inv = inst.components.inventory
	local worn = inv:GetEquippedItem(slots.BODY)
	local shot = inst:GetBufferedAction()
	if not IsBoneArmor(worn) or not shot or shot.action ~= GLOBAL.ACTIONS.ATTACK then
		return false
	end

	-- Vanilla components/locomotor.lua:LocoMotor:PushAction (770015): clears a queued chase before sending even an instant action to the entity
	if inst.bufferedaction == nil then
		inst:PushBufferedAction(act)
		return true
	end
	if not sg:HasStateTag("abouttoattack") then
		return false
	end

	local mem = sg.statemem
	local pending = mem.fixed_armor
	if not pending then
		pending = {}
		mem.fixed_armor = pending
		-- Vanilla entityscript.lua:EntityScript:PushEvent_Internal (770015): listeners run before the stategraph queues the unequip event
		pending.onunequip = function(_, data)
			if data.item == pending.worn then
				pending.worn = nil
			end
		end
		inst:ListenForEvent("unequip", pending.onunequip)
		shot:AddSuccessAction(function()
			pending.ready = true
		end)
	end
	local previous = pending.action
	pending.worn, pending.weapon = worn, inv:GetEquippedItem(slots.HANDS)
	pending.action, pending.run = act, run
	if previous then
		previous:Fail()
	end
	return true
end

-- Vanilla components/inventory.lua:Inventory:ControllerUseItemOnSelfFromInvTile (770015): sends the selected action to the player's locomotor
AddPlayerPostInit(function(inst)
	if not GLOBAL.TheWorld.ismastersim then
		return
	end
	local locomotor = inst.components.locomotor
	local PushAction = locomotor.PushAction
	function locomotor:PushAction(act, run, ...)
		if act and act.action == GLOBAL.ACTIONS.EQUIP and IsBoneArmor(act.invobject) and HandleArmorSwap(inst, act, run) then
			return
		end
		return PushAction(self, act, run, ...)
	end
end)

-- Vanilla components/combat.lua:Combat:DoAttack (770015): throws the equipped projectile itself when the last dart leaves the hands
local function MatchesShotWeapon(inst, weapon)
	local hands = inst.components.inventory:GetEquippedItem(slots.HANDS)
	if hands ~= nil or weapon == nil then
		return hands == weapon
	end
	local projectile = weapon:IsValid() and weapon.components.projectile
	return projectile and projectile.owner == inst and projectile:IsThrown()
end

-- Vanilla entityscript.lua:EntityScript:PerformBufferedAction (770015): clears the buffered attack after its success callbacks return
local function FinishArmorSwap(inst, interrupted)
	local mem = inst.sg.statemem
	local pending = mem.fixed_armor
	if pending == nil then
		return
	end
	mem.fixed_armor = nil
	inst:RemoveEventCallback("unequip", pending.onunequip)
	local inv = inst.components.inventory
	local item = pending.action.invobject
	if
		not interrupted
		and pending.ready
		and inst.bufferedaction == nil
		and (inst.components.locomotor.bufferedaction == nil or inst.components.locomotor.bufferedaction.action == GLOBAL.ACTIONS.ATTACK)
		and MatchesShotWeapon(inst, pending.weapon)
		and pending.worn ~= nil
		and inv:GetEquippedItem(slots.BODY) == pending.worn
		and item:IsValid()
		and inv:CanAccessItem(item)
	then
		inst.components.locomotor:PushAction(pending.action, pending.run)
	else
		pending.action:Fail()
	end
end

-- Vanilla components/inventory.lua:Inventory:Equip (770015): a swap emits unequip, then equip, before the stategraph processes either
-- Vanilla stategraph.lua:StateGraphInstance:HandleEvents (770015): the ordered queue can hold multiple swaps before the next update
local function FindReplacement(sg, removed)
	local found = false
	for _, event in ipairs(sg.bufferedevents) do
		if event.data == removed then
			found = true
		elseif found and (event.name == "equip" or event.name == "unequip") then
			local data = event.data
			if event.name == "equip" and data.eslot == slots.BODY and data.item ~= removed.item and IsBoneArmor(data.item) then
				return data
			end
			break
		end
	end
end

-- Vanilla stategraph.lua:StateGraphInstance:HandleEvent (770015): only a truthy state handler suppresses the global equipment animation
local function PatchArmorSwapHandlers(state)
	local onexit = state.onexit
	state.onexit = function(inst, ...)
		FinishArmorSwap(inst, true)
		return onexit(inst, ...)
	end

	local unequip = state.events.unequip.fn
	state.events.unequip.fn = function(inst, data)
		if data.eslot == slots.BODY and IsBoneArmor(data.item) then
			local replacement = FindReplacement(inst.sg, data)
			if replacement then
				inst.sg.statemem.fixed_replacement = replacement
				return true
			end
		end
		return unequip(inst, data)
	end
	local equip = state.events.equip.fn
	state.events.equip.fn = function(inst, data)
		if data == inst.sg.statemem.fixed_replacement then
			inst.sg.statemem.fixed_replacement = nil
			return true
		end
		return equip(inst, data)
	end
end

-- Vanilla stategraphs/SGwilson.lua:blowdart (763928): keeps the "attack" tag until a 14-frame (chained) or 18-frame timeout; the dart leaves at frame 9 or 14
-- Vanilla components/playercontroller.lua:PlayerController:OnRemoteAttackButton (763928): checks "abouttoattack" instead only for remote predicting authorities
local function PatchBlowdartState(sg, server)
	local state = sg.states.blowdart
	if state == nil then
		return
	end

	if server then
		PatchArmorSwapHandlers(state)
	end

	local function EndAttackAfterShot(inst)
		local inst_sg = inst.sg
		if inst_sg.currentstate == state and inst_sg:HasStateTag("attack") and not inst_sg:HasStateTag("abouttoattack") then
			-- Vanilla stategraphs/SGwilson.lua:blowdart (763928): ontimeout makes the same change later
			inst_sg:RemoveStateTag("attack")
			inst_sg:AddStateTag("idle")
			if server then
				FinishArmorSwap(inst, false)
			end
		end
	end

	-- Vanilla stategraphs/SGwilson.lua:blowdart (763928): runs the timeout apart from the timeline, so one on the firing frame can expire a frame before the shot
	for _, event in ipairs(state.timeline or {}) do
		local fn = event.fn
		event.fn = function(inst, ...)
			fn(inst, ...)
			EndAttackAfterShot(inst)
		end
	end

	-- Vanilla stategraphs/SGwilson.lua:blowdart (763928): fires from onupdate instead of the timeline for weapons with a projectiledelay
	local onupdate = state.onupdate
	state.onupdate = function(inst, ...)
		if onupdate ~= nil then
			onupdate(inst, ...)
		end
		EndAttackAfterShot(inst)
	end
end

AddStategraphPostInit("wilson", function(sg)
	PatchBlowdartState(sg, true)
end)
-- Vanilla stategraphs/SGwilson_client.lua:blowdart (763928): the state lag-compensated clients predict with
AddStategraphPostInit("wilson_client", function(sg)
	PatchBlowdartState(sg, false)
end)

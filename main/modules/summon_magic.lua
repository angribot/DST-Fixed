local RPC_NAMESPACE = "summon_magic"
local CAN_SUMMON_HAND_ITEMS = {
	["cane"] = true,
	["orangestaff"] = true,
	["king_cane"] = true,
}

AddShardModRPCHandler(RPC_NAMESPACE, "Summon", function(shardid, summoner_id, x, z)
	for _, player in ipairs(GLOBAL.AllPlayers) do
		if player:IsValid() then
			local hand_item = player.components.inventory:GetEquippedItem(GLOBAL.EQUIPSLOTS.HANDS)
			if hand_item and CAN_SUMMON_HAND_ITEMS[hand_item.prefab] then
				GLOBAL.TheWorld:PushEvent("ms_playerdespawnandmigrate", {
					player = player,
					worldid = shardid,
					x = x,
					y = 0,
					z = z,
				})
				GLOBAL.SendModRPCToShard(SHARD_MOD_RPC[RPC_NAMESPACE]["Feedback"], shardid, summoner_id, "Hahahaha")
				return
			end
		end
	end
	GLOBAL.SendModRPCToShard(SHARD_MOD_RPC[RPC_NAMESPACE]["Feedback"], shardid, summoner_id, "nope")
end)

AddShardModRPCHandler(RPC_NAMESPACE, "Feedback", function(shardid, summoner_id, str)
	for _, player in ipairs(GLOBAL.AllPlayers) do
		if player.userid == summoner_id then
			player.components.talker:Say(str)
			return
		end
	end
end)

local function IsSummonStaff(inst)
	return inst.prefab == "telestaff" or inst.prefab == "king_cane" and inst._gem:value() == "purplegem"
end

AddComponentAction("EQUIPPED", "spellcaster", function(inst, doer, target, actions, right)
	if right and IsSummonStaff(inst) and not inst:HasTag("nomagiccast") and not GLOBAL.TheWorld:HasTag("cave") and target:HasTag("telebase") then
		table.insert(actions, GLOBAL.ACTIONS.CASTSPELL)
	end
end)

local function can_summon_to(caster, target)
	return table.contains(GLOBAL.AllPlayers, caster)
		and not GLOBAL.TheWorld:HasTag("cave")
		and GLOBAL.TheShard:GetSecondaryShardPlayerCounts(GLOBAL.USERFLAGS.IS_GHOST) > 0
		and target
		and target:HasTag("telebase")
		and target.canteleto
		and target:canteleto()
end

local function GetFirstShardID()
	for id in pairs(GLOBAL.Shard_GetConnectedShards()) do
		return id
	end
end

-- Vanilla prefabs/king_cane.lua:SetGem (768736): calls fns.purple again on every gem change
local stafffns = require("prefabs/staff_common").fns
local purple = stafffns.purple
stafffns.purple = function(inst, ...)
	purple(inst, ...)

	local spellcaster = inst.components.spellcaster
	local can_cast_fn = spellcaster.can_cast_fn
	spellcaster:SetCanCastFn(function(doer, target, ...)
		if can_summon_to(doer, target) and GetFirstShardID() then
			return true
		elseif can_cast_fn then
			return can_cast_fn(doer, target, ...)
		end
	end)

	local spell = spellcaster.spell
	spellcaster:SetSpellFn(function(staff, target, pos, caster, ...)
		local worldid = GetFirstShardID()
		if worldid and can_summon_to(caster, target) then
			local x, _, z = target.Transform:GetWorldPosition()
			GLOBAL.SendModRPCToShard(SHARD_MOD_RPC[RPC_NAMESPACE]["Summon"], worldid, caster.userid, x, z)

			-- Vanilla prefabs/staff_common.lua:teleport_start (768736): discharges a corrupted King's Staff, else spends a use
			if staff.components.rechargeable and staff.dodischarge then
				staff.components.rechargeable:Discharge(TUNING.KING_CANE_PURPLE_COOLDOWN)
			elseif staff.components.finiteuses then
				staff.components.finiteuses:Use(1)
			end
			-- Vanilla prefabs/staff_common.lua:teleport_start (768736): notlightningteleport swaps lightning and rain for a portal fx
			if staff.notlightningteleport then
				GLOBAL.SpawnPrefab("atrium_portal_fx").Transform:SetPosition(x, 0, z)
			else
				GLOBAL.TheWorld:PushEvent("ms_sendlightningstrike", GLOBAL.Vector3(x, 0, z))
				GLOBAL.TheWorld:PushEvent("ms_deltamoisture", TUNING.TELESTAFF_MOISTURE)
			end

			if caster.components.sanity then
				caster.components.sanity:SetPercent(0)
			end

			if target.onteleto then
				target:onteleto()
			end
			return
		end
		return spell(staff, target, pos, caster, ...)
	end)
end

local AddAction = AddAction
local AddComponentAction = AddComponentAction
local AddStategraphActionHandler = AddStategraphActionHandler
GLOBAL.setfenv(1, GLOBAL)

local vaultroom_defs = require("prefabs/vaultroom_defs")

local KEY_ROOM = "key1"
local VAULT_HASH = VIRTUALROOMSETNAMETOHASH[VIRTUALROOMSETS.VAULT]

-- Vanilla componentutil.lua:CanVRSTeleportToVRS (765779): local; its from_canleave check is copied with the Sanctum rooms added as refused
local function CanTeleportFrom(x, y, z)
	local map = TheWorld.Map
	local roomsethash = map:GetVirtualRoomSetHashAtPoint(x, y, z)
	if roomsethash == nil then
		return true
	elseif roomsethash == VAULT_HASH then
		return false
	elseif map:IsVirtualRoomSetInLobby(roomsethash) then
		return not map:IsVirtualRoomSetTeleportingInLobbyProhibited(roomsethash)
	end
	return not map:IsVirtualRoomSetTeleportingOutProhibited(roomsethash)
end

-- Vanilla prefabs/vault_teleporter.lua:ShouldTeleportFollower (765779): local, copied unchanged
local function ShouldTeleportFollower(follower)
	if follower.components.follower and follower.components.follower.noleashing then
		return false
	end

	if follower.components.inventoryitem and follower.components.inventoryitem:IsHeld() then
		return false
	end

	return true
end

-- Vanilla prefabs/vault_teleporter.lua:GetToOrFromVaultTeleportTargetsFor (765779): local, copied unchanged
local function GetToOrFromVaultTeleportTargetsFor(doer)
	local onecopycache = { [doer] = true }
	if doer.components.leader then
		for follower, _ in pairs(doer.components.leader.followers) do
			if ShouldTeleportFollower(follower) then
				onecopycache[follower] = true
			end
		end
	end

	if doer.components.inventory then
		doer.components.inventory:ForEachItem(function(item)
			if item.components.leader then
				for follower, _ in pairs(item.components.leader.followers) do
					if ShouldTeleportFollower(follower) then
						onecopycache[follower] = true
					end
				end
			end
		end)
	end

	local entities = {}
	for entity, _ in pairs(onecopycache) do
		table.insert(entities, entity)
	end
	return entities
end

local function IsKeyRoomOpen(virtualroomset)
	if virtualroomset.teleportingentsdata or not TheWorld.components.archivemanager:GetPowerSetting() then
		return false
	end
	local _, numberplayers = virtualroomset:GetPlayersInfo()
	return numberplayers == 0 or virtualroomset:GetCurrentRoomName() == KEY_ROOM
end

local function GetKeyRoomArrival()
	local virtualroomset = TheWorld.components.virtualroommanager:GetVirtualRoomSet(VIRTUALROOMSETS.VAULT)
	if virtualroomset and IsKeyRoomOpen(virtualroomset) then
		local markers = virtualroomset:GetVirtualRoomEntities(VIRTUALROOMCONTEXT.MARKER)
		local marker = FindFirstPrefabInArray(markers, "vaultmarker_vault_south")
		if marker then
			local x, _, z = marker.Transform:GetWorldPosition()
			return virtualroomset, x, z
		end
	end
end

local function TeleportToKeyRoom(doer, orb)
	local virtualroomset, x, z = GetKeyRoomArrival()
	if not virtualroomset then
		doer:PushEvent("vault_teleporter_does_nothing")
		return
	end

	virtualroomset:TryTeleportSequenceImmediatelyWithNoPlayers({ targetroomname = KEY_ROOM, x = x, z = z })
	orb:Remove()

	local entities = GetToOrFromVaultTeleportTargetsFor(doer)
	for _, v in ipairs(entities) do
		if not v.isplayer then
			SpawnPrefab("vault_portal_fx").Transform:SetPosition(v.Transform:GetWorldPosition())
		end
	end
	virtualroomset:TeleportEntities(entities, x, 0, z)
	-- Vanilla prefabs/vault_teleporter.lua:OnStartChanneling (768736): teleports the entities before DoOnArriveTeleporters_HACK plays the arrival sound
	vaultroom_defs.internal.DoOnArriveTeleporters_HACK(virtualroomset, x, z)
end

local VAULT_EXPRESS = Action({ rmb = true })
VAULT_EXPRESS.id = "VAULT_EXPRESS"
VAULT_EXPRESS.str = STRINGS.ACTIONS.VAULTORBTELEPORT_MAP
VAULT_EXPRESS.fn = function(act)
	local orb = act.invobject
	if GetKeyRoomArrival() then
		act.doer.SoundEmitter:PlaySound("rifts6/vault_portal/teleport_fx")
		act.doer:PushEventImmediate("vault_teleport", {
			state = "vault_teleport",
			onplayerready = function(doer)
				TeleportToKeyRoom(doer, orb)
			end,
		})
	else
		act.doer:PushEvent("vault_teleporter_does_nothing")
	end
	return true
end

AddAction(VAULT_EXPRESS)

-- Vanilla componentactions.lua:AddComponentAction (765779): keeps one function per mod, action type and component; Reskin From Inventory holds inventoryitem
AddComponentAction("INVENTORY", "tradable", function(inst, doer, actions)
	if inst.prefab ~= "vault_orb" then
		return
	end
	local hands = doer.replica.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
	if hands and hands.prefab == "vault_compass" and CanTeleportFrom(doer.Transform:GetWorldPosition()) then
		table.insert(actions, ACTIONS.VAULT_EXPRESS)
	end
end)

local handler = ActionHandler(VAULT_EXPRESS, "doshortaction")
AddStategraphActionHandler("wilson", handler)
AddStategraphActionHandler("wilson_client", handler)

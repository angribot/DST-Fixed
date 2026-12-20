local AddPrefabPostInit = AddPrefabPostInit
GLOBAL.setfenv(1, GLOBAL)

local Unwrappable = require("components/unwrappable")

local function NoHoles(pt)
	return not TheWorld.Map:IsPointNearHole(pt)
end

local function DoUnwrap(inst, self, doer)
	self:Unwrap(doer and doer:IsValid() and doer or nil, true)
end

local Unwrap = Unwrappable.Unwrap
-- Vanilla components/unwrappable.lua:Unwrappable:Unwrap (763928): copy for held bundles that gives the items to the holder's container or the doer
function Unwrappable:Unwrap(doer, nodelay, ...)
	local doer_container = doer and (doer.components.container or doer.components.inventory)
	local owner = self.inst.components.inventoryitem and self.inst.components.inventoryitem:GetGrandOwner()
	if not (doer_container and owner) then
		return Unwrap(self, doer, nodelay, ...)
	end

	local delay = not nodelay and self.unwrapdelayfn and self.unwrapdelayfn(self.inst, doer) or nil
	local owner_container = self.inst.components.inventoryitem:GetContainer()
	local grandowner_container = owner.components.container or owner.components.inventory
	local removed_from_inv = false

	local pos = self.inst:GetPosition()
	pos.y = 0
	if self.itemdata then
		local position_owner = owner
		if owner ~= doer and owner:HasTag("pocketdimension_container") then
			position_owner = doer.components.inventory and doer.components.inventory:GetOpenContainerProxyFor(owner) or nil
			if position_owner then
				pos.x, pos.y, pos.z = position_owner.Transform:GetWorldPosition()
				pos.y = 0
			else
				position_owner = doer
			end
		end
		if position_owner == doer or delay then
			local doerpos = doer:GetPosition()
			local offset = FindWalkableOffset(doerpos, doer.Transform:GetRotation() * DEGREES, 1, 8, false, true, NoHoles)
			if offset then
				pos.x = doerpos.x + offset.x
				pos.z = doerpos.z + offset.z
			else
				pos.x, pos.z = doerpos.x, doerpos.z
			end
			if delay then
				doer.components.inventory:DropItem(self.inst, true, false, pos)
			end
		end
		if delay then
			self.inst:DoTaskInTime(delay, DoUnwrap, self, doer)
			return
		end

		local owner_pos = position_owner ~= owner and pos or owner:GetPosition()
		-- Vanilla prefabs/wintersfeaststocking.lua:OnUnwrapped (768736): empties the Stocking without removing it, so it can stay in its slot
		if not self.inst:HasTag("winter_stocking") then
			removed_from_inv = self.inst.components.inventoryitem:RemoveFromOwner(true) ~= nil
		end

		local creator = self.origin and TheWorld.meta.session_identifier ~= self.origin and { sessionid = self.origin } or nil
		for i, v in ipairs(self.itemdata) do
			local item = SpawnPrefab(v.prefab, v.skinname, v.skin_id, creator)
			if item and item:IsValid() then
				if item.Physics then
					item.Physics:Teleport(pos:Get())
				else
					item.Transform:SetPosition(pos:Get())
				end
				item:SetPersistData(v.data)
				if item.components.inventoryitem then
					if item.prefab == "giftsurprise" or item.prefab == "giftsurprisenojiggle" then
						item.components.inventoryitem:OnDropped(true, 0.5)
					elseif not (grandowner_container and grandowner_container:GiveItem(item, nil, owner_pos, false)) then
						doer_container:GiveItem(item, nil, owner_pos)
					end
				end
				item:PushEvent("unwrappeditem", { bundle = self.inst, doer = doer })
			end
		end
		self.itemdata = nil
	end
	self.inst:PushEvent("unwrapped", { doer = doer })
	if self.onunwrappedfn then
		self.onunwrappedfn(self.inst, pos, doer, true, grandowner_container)
	end

	if removed_from_inv and self.inst:IsValid() and owner:IsValid() then
		owner_container:GiveItem(self.inst)
	end
end

AddPrefabPostInit("bundle", function(inst)
	if not TheWorld.ismastersim then
		return
	end

	local onunwrappedfn = inst.components.unwrappable.onunwrappedfn
	-- Vanilla prefabs/bundle.lua:OnUnwrapped (763928): copy that gives the Wax Paper to the holder's container or the doer when should_give is set
	inst.components.unwrappable:SetOnUnwrappedFn(function(inst, pos, doer, should_give, grandowner_container)
		if not should_give then
			return onunwrappedfn(inst, pos, doer)
		end

		if inst.burnt then
			SpawnPrefab("ash").Transform:SetPosition(pos:Get())
		else
			local moisture = inst.components.inventoryitem:GetMoisture()
			local iswet = inst.components.inventoryitem:IsWet()
			local item = SpawnPrefab("waxpaper")
			if item then
				if item.components.inventoryitem then
					item.components.inventoryitem:InheritMoisture(moisture, iswet)
				end
				if not (grandowner_container and grandowner_container:GiveItem(item, nil, pos, false)) then
					local doer_container = doer and (doer.components.container or doer.components.inventory)
					if doer_container then
						doer_container:GiveItem(item, nil, pos)
					elseif item.Physics then
						item.Physics:Teleport(pos:Get())
					else
						item.Transform:SetPosition(pos:Get())
					end
				end
			end
			SpawnPrefab("bundle_unwrap").Transform:SetPosition(pos:Get())
		end
		if doer and doer.SoundEmitter then
			doer.SoundEmitter:PlaySound(inst.skin_wrap_sound or "dontstarve/common/together/packaged")
		end
		inst:Remove()
	end)
end)

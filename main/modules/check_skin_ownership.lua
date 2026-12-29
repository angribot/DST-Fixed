GLOBAL.TUNING.ALLOW_CROSS_CHARACTER_BASE_SKINS = true

local InventoryProxy = GLOBAL.InventoryProxy

local FREE_SKINS = {
	wilson_none = true,
	willow_none = true,
	wolfgang_none = true,
	wendy_none = true,
	wx78_none = true,
	wickerbottom_none = true,
	woodie_none = true,
	wes_none = true,
	waxwell_none = true,
	wathgrithr_none = true,
	webber_none = true,
	winona_none = true,
	warly_none = true,
	walter_none = true,
	wonkey_none = true,
}

local function Restore(t, key, previous, ok, ...)
	t[key] = previous
	if not ok then
		GLOBAL.error((...), 0)
	end
	return ...
end

local function WithValue(t, key, value, fn, ...)
	local previous = t[key]
	t[key] = value
	return Restore(t, key, previous, GLOBAL.pcall(fn, ...))
end

if GLOBAL.TheNet:GetIsServer() then
	local check_client_ownership = InventoryProxy.CheckClientOwnership
	function InventoryProxy:CheckClientOwnership(userid, skin_name, ...)
		if FREE_SKINS[skin_name] then
			return true
		end
		return check_client_ownership(self, userid, skin_name, ...)
	end

	local function CrossBase(character, name)
		local skin = GLOBAL.Prefabs[name]
		if skin and skin.type == "base" and skin.base_prefab ~= character then
			local characters = GLOBAL.GetActiveCharacterList()
			return table.contains(characters, character) and table.contains(characters, skin.base_prefab) and table.contains(GLOBAL.PREFAB_SKINS[skin.base_prefab], name)
		end
	end

	-- Vanilla networking.lua:ValidateSpawnPrefabRequest (768999): validates mod characters and clothing but ignores the requested base
	local function ModCharacterBase(userid, character, name, validated, base, ...)
		if validated == character and base == nil and GLOBAL.TheInventory:CheckClientOwnership(userid, name) then
			base = name
		end
		return validated, base, ...
	end

	local validate_spawn_prefab_request = GLOBAL.ValidateSpawnPrefabRequest
	function GLOBAL.ValidateSpawnPrefabRequest(...)
		local userid, character, name = ...
		if not CrossBase(character, name) then
			return validate_spawn_prefab_request(...)
		end
		if table.contains(GLOBAL.MODCHARACTERLIST, character) then
			return ModCharacterBase(userid, character, name, validate_spawn_prefab_request(...))
		end
		local bases = GLOBAL.shallowcopy(GLOBAL.PREFAB_SKINS[character] or {})
		table.insert(bases, name)
		return WithValue(GLOBAL.PREFAB_SKINS, character, bases, validate_spawn_prefab_request, ...)
	end

	local Wardrobe = require("components/wardrobe")
	local activate = Wardrobe.ActivateChanging
	function Wardrobe:ActivateChanging(doer, slots, ...)
		if self.canbedressed or not slots or not CrossBase(doer.prefab, slots.base) then
			return activate(self, doer, slots, ...)
		end
		local name = slots.base
		if not GLOBAL.TheInventory:CheckClientOwnership(doer.userid, name) then
			slots = GLOBAL.shallowcopy(slots)
			slots.base = nil
			return activate(self, doer, slots, ...)
		end
		local bases = GLOBAL.GetCharacterSkinBases
		local function Expanded(character)
			local skins = bases(character)
			if character == doer.prefab then
				skins[name] = GLOBAL.Prefabs[name]
			end
			return skins
		end
		return WithValue(GLOBAL, "GetCharacterSkinBases", Expanded, activate, self, doer, slots, ...)
	end

	local Skinner = require("components/skinner")

	-- Vanilla components/skinner.lua:Skinner:SetSkinMode (763928): copy that falls back to the normal skin for every skin type
	function Skinner:SetSkinMode(skintype, default_build)
		skintype = skintype or self.skintype
		local base_skin = ""

		self.skintype = skintype

		if self.skin_data == nil then
			self:SetSkinName(self.inst.prefab .. "_none", nil, true)
		end

		if skintype == "ghost_skin" then
			base_skin = self.skin_data[skintype] or self.skin_data["normal_skin"] or self.inst.ghostbuild or default_build or "ghost_" .. self.inst.prefab .. "_build"
		else
			base_skin = self.skin_data[skintype] or self.skin_data["normal_skin"] or default_build or self.inst.prefab
		end

		GLOBAL.SetSkinsOnAnim(self.inst.AnimState, self.inst.prefab, base_skin, self.clothing, self.monkey_curse, skintype, default_build)

		if self.base_change_cb ~= nil then
			self.base_change_cb()
		end

		self.inst.Network:SetPlayerSkin(self.skin_name or "", self.clothing["body"] or "", self.clothing["hand"] or "", self.clothing["legs"] or "", self.clothing["feet"] or "")
	end
end

if not GLOBAL.TheNet:IsDedicated() then
	local check_ownership = InventoryProxy.CheckOwnership
	function InventoryProxy:CheckOwnership(skin_name, ...)
		if FREE_SKINS[skin_name] then
			return true
		end
		return check_ownership(self, skin_name, ...)
	end

	local Loadout = require("widgets/redux/loadoutselect")
	local load = Loadout._LoadSavedSkins
	-- Vanilla widgets/redux/loadoutselect.lua:LoadoutSelect (768999): checks have_base_option after loading skins to decide whether to build the base panel
	function Loadout:_LoadSavedSkins(...)
		if table.contains(GLOBAL.MODCHARACTERLIST, self.currentcharacter) then
			self.have_base_option = true
		end
		return load(self, ...)
	end

	local ClothingExplorerPanel = require("widgets/redux/clothingexplorerpanel")

	local constructor = ClothingExplorerPanel._ctor
	function ClothingExplorerPanel:_ctor(...)
		constructor(self, ...)
		self.filter_bar:ShowFilter("heroFilter")
	end

	local build = ClothingExplorerPanel._BuildItemExplorer
	function ClothingExplorerPanel:_BuildItemExplorer(...)
		if self.item_type ~= "base" or self.npccharacter then
			return build(self, ...)
		end
		local bases = GLOBAL.GetCharacterSkinBases
		local function AllBases()
			local skins = {}
			for _, character in ipairs(GLOBAL.GetActiveCharacterList()) do
				GLOBAL.shallowcopy(bases(character), skins)
			end
			return skins
		end
		return WithValue(GLOBAL, "GetCharacterSkinBases", AllBases, build, self, ...)
	end

	local get_affinity_filter_for_hero = GLOBAL.GetAffinityFilterForHero
	function GLOBAL.GetAffinityFilterForHero(herocharacter, ...)
		local AffinityFilter = get_affinity_filter_for_hero(herocharacter, ...)
		return function(item_key, ...)
			if string.sub(item_key, -5) == "_none" and string.sub(item_key, 1, -6) ~= herocharacter then
				return false
			end
			return AffinityFilter(item_key, ...)
		end
	end
end

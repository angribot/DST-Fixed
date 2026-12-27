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

local function RestoreCharacterSkinBases(get_character_skin_bases, ...)
	GLOBAL.GetCharacterSkinBases = get_character_skin_bases
	return ...
end

local function WithAllCharacterSkinBases(fn)
	return function(...)
		local get_character_skin_bases = GLOBAL.GetCharacterSkinBases
		GLOBAL.GetCharacterSkinBases = function()
			local skins = {}
			for _, character in ipairs(GLOBAL.GetActiveCharacterList()) do
				GLOBAL.shallowcopy(get_character_skin_bases(character), skins)
			end
			return skins
		end
		return RestoreCharacterSkinBases(get_character_skin_bases, fn(...))
	end
end

if GLOBAL.TheNet:GetIsServer() then
	local check_client_ownership = InventoryProxy.CheckClientOwnership
	function InventoryProxy:CheckClientOwnership(userid, skin_name, ...)
		if FREE_SKINS[skin_name] then
			return true
		end
		return check_client_ownership(self, userid, skin_name, ...)
	end

	local validate_spawn_prefab_request = GLOBAL.ValidateSpawnPrefabRequest
	function GLOBAL.ValidateSpawnPrefabRequest(...)
		local REAL_PREFAB_SKINS = GLOBAL.deepcopy(GLOBAL.PREFAB_SKINS)
		local characterlist = GLOBAL.GetActiveCharacterList()
		for _, character in ipairs(characterlist) do
			if GLOBAL.PREFAB_SKINS[character] then
				for _, _character in ipairs(characterlist) do
					if REAL_PREFAB_SKINS[_character] then
						for _, skin in ipairs(REAL_PREFAB_SKINS[_character]) do
							table.insert(GLOBAL.PREFAB_SKINS[character], skin)
						end
					end
				end
			end
		end
		local prefab, skin, body, hand, legs, feet = validate_spawn_prefab_request(...)
		GLOBAL.PREFAB_SKINS = REAL_PREFAB_SKINS
		return prefab, skin, body, hand, legs, feet
	end

	local Wardrobe = require("components/wardrobe")
	Wardrobe.ActivateChanging = WithAllCharacterSkinBases(Wardrobe.ActivateChanging)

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

	local ClothingExplorerPanel = require("widgets/redux/clothingexplorerpanel")

	local constructor = ClothingExplorerPanel._ctor
	function ClothingExplorerPanel:_ctor(...)
		constructor(self, ...)
		self.filter_bar:ShowFilter("heroFilter")
	end

	ClothingExplorerPanel._BuildItemExplorer = WithAllCharacterSkinBases(ClothingExplorerPanel._BuildItemExplorer)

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

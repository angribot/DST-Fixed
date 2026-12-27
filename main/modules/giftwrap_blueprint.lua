AddSimPostInit(function(self)
	local loots = GLOBAL.LootTables["beequeen"]
	if loots and not GLOBAL.IsSpecialEventActive(GLOBAL.SPECIAL_EVENTS.WINTERS_FEAST) then
		table.insert(loots, { "giftwrap_blueprint", 1.00 })
	end
end)

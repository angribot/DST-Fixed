local function get_index(t, v)
	for index, value in pairs(t) do
		if value == v then
			return index
		end
	end
end

local function do_sorting(a, b, filter_name, offset, force_sort)
	local filter = CRAFTING_FILTERS[filter_name]
	if filter and filter.recipes and type(filter.recipes) == "table" then
		local target_position
		local recipes = filter.recipes
		if get_index(recipes, a) then
			if force_sort or table.contains(recipes, b) then
				table.remove(recipes, get_index(recipes, a))
				target_position = #recipes + 1
			end
		end

		if get_index(recipes, b) then
			target_position = get_index(recipes, b) + offset
		end

		if type(target_position) == "number" then
			table.insert(recipes, target_position, a)
			filter.default_sort_values[a] = filter.default_sort_values[a] or #recipes
		end
	end
end

local function try_sorting(a, b, filter_type, offset)
	if filter_type then
		do_sorting(a, b, filter_type, offset, true)
	elseif b then
		for filter, data in pairs(CRAFTING_FILTERS) do
			do_sorting(a, b, filter, offset)
		end
	end
end

---@param a string recipe to move
---@param b string? recipe to place a next to; without filter_type, in every filter holding b
---@param filter_type string? the only filter to sort; a already in it goes last when b is not, and b may then be nil
local function SortBefore(a, b, filter_type)
	try_sorting(a, b, filter_type, 0)
end

---@param a string recipe to move
---@param b string? recipe to place a next to; without filter_type, in every filter holding b
---@param filter_type string? the only filter to sort; a already in it goes last when b is not, and b may then be nil
local function SortAfter(a, b, filter_type)
	try_sorting(a, b, filter_type, 1)
end

return {
	SortBefore = SortBefore,
	SortAfter = SortAfter,
}

AddPrefabPostInit("horseshoe", function(inst)
	if not GLOBAL.TheWorld.ismastersim then
		return
	end

	inst.components.stackable.maxsize = TUNING.STACK_SIZE_SMALLITEM
end)

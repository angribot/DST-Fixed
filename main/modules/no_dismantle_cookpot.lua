AddPrefabPostInit("portablecookpot", function(inst)
	if not GLOBAL.TheWorld.ismastersim then
		return
	end
	if inst.components.portablestructure then
		inst:RemoveComponent("portablestructure")
	end
end)

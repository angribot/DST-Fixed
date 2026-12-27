table.insert(Assets, Asset("ANIM", "anim/stagehand_fix.zip"))

AddPrefabPostInit("endtable", function(inst)
	inst.AnimState:SetBank("stagehand_fix")
end)

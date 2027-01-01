local bombs = {
	bomb_lunarplant = true,
	pumpkin_bomb = true,
	mosquitobomb = true,
}

local function post_init(inst)
	if not GLOBAL.TheWorld.ismastersim then
		return
	end

	local combat = inst.components.combat
	local get_attacked = combat.GetAttacked
	function combat:GetAttacked(attacker, ...)
		if attacker and bombs[attacker.prefab] and attacker.components.complexprojectile.attacker == self.inst then
			return
		end
		return get_attacked(self, attacker, ...)
	end
end

AddPlayerPostInit(post_init)
AddPrefabPostInit("wx78_possessedbody", post_init)

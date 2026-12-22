local Sewingnew = Class(function(self, inst)
	self.inst = inst
	inst:AddTag("sewingnew")
end)

function Sewingnew:DoSewing(target, doer)
	local source = self.inst.components
	local perishable = target.components.perishable
	local finiteuses = target.components.finiteuses
	local fueled = target.components.fueled
	local armor = target.components.armor

	if perishable then
		local wasempty = perishable:GetPercent() <= 0
		perishable:ReducePercent(-source.perishable:GetPercent())
		-- Vanilla prefabs/hats.lua:fns.iceskater_onperish (768513): keeps a Frosted Fin Cap at 0% broken until repairable.onrepaired runs
		local repairable = target.components.repairable
		if wasempty and repairable and repairable.onrepaired and perishable:GetPercent() > 0 then
			repairable.onrepaired(target, doer, self.inst)
		end
	elseif finiteuses then
		finiteuses:Use(-source.finiteuses:GetUses())
		if source.container then
			source.container:DropEverything()
		end
	elseif fueled then
		fueled:DoDelta(source.fueled.currentfuel)
	elseif armor then
		armor:SetPercent(math.min(1, armor:GetPercent() + source.armor:GetPercent()))
	end

	self.inst:Remove()
	if not perishable and finiteuses and finiteuses:GetPercent() > 1 then
		finiteuses:SetPercent(1)
	end
	doer:PushEvent("repair")
	return true
end

return Sewingnew

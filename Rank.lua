game.Players.PlayerAdded:Connect(function(player)
	
local leaderstats = Instance.new("Folder")
leaderstats.Name = "leaderstats"
leaderstats.Parent = player

local utr = Instance.new("IntValue")
utr.Name = "UTR"
utr.Value = 1
utr.Parent = leaderstats

local skill = Instance.new("StringValue")
skill.Name = "Level"
skill.Value = "Beginner"
skill.Parent = leaderstats
	


local function incrementValue()
	if utr.Value < 16 then
		utr.Value += 1
		if utr.Value <= 2 then
			skill.Value = "Beginner"	
		elseif utr.Value > 2 and utr.Value < 5 then
			skill.Value = "Amateur"
		elseif utr.Value < 7 then
			skill.Value = "Medium"
		elseif utr.Value < 10 then
			skill.Value = "Advanced"
		elseif utr.Value <= 12 then
			skill.Value = "Expert"
		elseif utr.Value <= 14 then
			skill.Value = "Pro"
		elseif utr.Value <= 16 then
			skill.Value = "Champion"
		end	
	end
end

--if ... then 
	
	--incrementValue()

	--end
	
	
end)

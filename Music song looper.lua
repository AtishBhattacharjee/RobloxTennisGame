local Music1 = game.SoundService["Come Back"]
local Music2 = game.SoundService["My Heart"]

local ServerHasPlayers = false

game.Players.PlayerAdded:Connect(function()
	if ServerHasPlayers == false then
		ServerHasPlayers = true
		Music1:Play()
		
		Music1.Ended:Connect(function()
		Music2:Play()		
		end)
		
		Music2.Ended:Connect(function()
			Music1:Play()	
		end)
		end	
end)
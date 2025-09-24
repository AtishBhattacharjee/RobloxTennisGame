local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = game.Players.LocalPlayer
local gui = player:WaitForChild("PlayerGui"):WaitForChild("ScoreGui")
local player1Label = gui:WaitForChild("Player1")
local player2Label = gui:WaitForChild("Player2")

local updateGui = ReplicatedStorage:WaitForChild("UpdateScoreboard")

updateGui.OnClientEvent:Connect(function(p1Name, p2Name)
	player1Label.Text = p1Name
	player2Label.Text = p2Name
end)


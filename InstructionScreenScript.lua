local instructionGui = script.Parent  -- InstructionGui
local instructionFrame = instructionGui:WaitForChild("InstructionFrame")
local startButton = instructionFrame:WaitForChild("StartButton")

instructionFrame.Visible = false

-- wait a little before showing instructions
task.wait(2) -- 2 second delay (you can change this)
instructionFrame.Visible = true


startButton.MouseButton1Click:Connect(function()
	instructionFrame.Visible = false
	game.ReplicatedStorage:WaitForChild("StartMatch"):FireServer()
end)


local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")

UIS.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.L then
		local remote = ReplicatedStorage:FindFirstChild("TossBall")
		if remote then
			remote:FireServer()
		end
	end
end)


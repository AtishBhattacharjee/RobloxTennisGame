local UserInputService = game:GetService("UserInputService")
local Debris = game:GetService("Debris")

local ball = workspace:WaitForChild("Ball")
ball.Anchored = false

-- Create or update BodyVelocity to add upward force
local function ballToss()
	local bodyVelocity = ball:FindFirstChildWhichIsA("BodyVelocity")

	if bodyVelocity then
		-- Add velocity to existing BodyVelocity
		bodyVelocity.Velocity = bodyVelocity.Velocity + Vector3.new(0, 50, 0)
		-- Refresh the lifetime timer by removing and re-adding to Debris
		Debris:AddItem(bodyVelocity, 0.2)
	else
		-- Create new BodyVelocity
		bodyVelocity = Instance.new("BodyVelocity")
		bodyVelocity.Velocity = Vector3.new(0, 50, 0)
		bodyVelocity.MaxForce = Vector3.new(0, math.huge, 0)
		bodyVelocity.P = 1000
		bodyVelocity.Parent = ball
		Debris:AddItem(bodyVelocity, 0.2)
	end
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end

	if input.KeyCode == Enum.KeyCode.L then
		ballToss()
	end
end)

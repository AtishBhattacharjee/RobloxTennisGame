local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()

local racket = workspace:WaitForChild("Tennis Racket"):WaitForChild("Tennis Racket"):WaitForChild("Handle")
local racket2 = workspace:WaitForChild("Tennis Racket 2"):WaitForChild("Tennis Racket"):WaitForChild("Handle")

local ball = workspace:WaitForChild("Ball")
ball.Anchored = false
local Debris = game:GetService("Debris")
local UserInputService = game:GetService("UserInputService")

local x = 5
local direction 

local scored = false

local player1Point = 0
local player2Point = 0

local games = 0


local contact = 0


local point = 0

local lastHitter

local terrain = workspace:WaitForChild("Terrain")


local racketDebounce = {Player1 = false, Player2 = false}
local bounceDebounce = false

local firstBounceIn = false

task.spawn(function()
	while true do
		wait(1)
		
	end
end)

--fix 
local function racketContact(playerTag)
racket.Touched:Connect(function(hit)
	--fix this part put in math.random(-10,10 as well)
		if hit ~= ball then return end
		if racketDebounce[playerTag] then return end -- ignore repeated touches
		racketDebounce[playerTag] = true
		lastHitter = playerTag
		-- small cooldown to avoid double-trigger
		task.delay(1, function()
			racketDebounce[playerTag] = false
		end)
	
	
	if hit.Name == "Ball" and hit:IsA("BasePart") then
			
			--incorporate the games variable so that it works better 
		lastHitter = playerTag
		
		if point % 2 == 0 then 
		if contact == 0 then
		 direction = -20
	
		
		elseif contact > 0 then
			direction = math.random(-10,10)
		
		end
		
		elseif point % 2 == 1 then
		 if contact == 0 then	
		 direction = 20
		
	
		 elseif contact > 0 then  
			direction = math.random(-10,10)
		
		 end
		 
		end

		x = 0
		
	
	
		local height = math.random(25,35)
		
		

		-- Fully unanchor and set network ownership to the player
		ball.Anchored = false
		
		-- Nudge to wake physics (forces Roblox to recompute collisions)
		ball.Position += Vector3.new(0.01, 0.01, 0.01)

		-- Remove any previous velocity objects
		local oldBV = ball:FindFirstChildWhichIsA("BodyVelocity")
		if oldBV then oldBV:Destroy() end

		-- Add a new BodyVelocity to move the ball
		local bodyVelocity = Instance.new("BodyVelocity")
		bodyVelocity.Velocity = Vector3.new(direction, height, -70) -- Up and forward 	--maybe change the z coordinate as well to random
	
		bodyVelocity.MaxForce = Vector3.new(1e4, 1e4, 1e4) -- Allow full force in all directions
		bodyVelocity.P = 150
		bodyVelocity.Parent = ball
----
		-- Remove after short duration
		Debris:AddItem(bodyVelocity, 0.3)
		
		
		---fix this part 
		contact = contact + 1
		point = point + 1
		
		contact = 0
	
	end
end)
end

racketContact("Player1")

--fix
local function racket2Contact(playerTag)
racket2.Touched:Connect(function(hit)
	if hit.Name == "Ball" and hit:IsA("BasePart") then 
		lastHitter = playerTag
		--tweak this part out to experiment
		
		if point % 2 == 0 then 
			if contact == 0 then
				direction = -20
				

			elseif contact > 0 then
				direction = math.random(-10,10)

			end

		elseif point % 2 == 1 then
			if contact == 0 then	
				direction = 20
				

			elseif contact > 0 then  
				direction = math.random(-10,10)

			end

		end
			
		local height = math.random(25,35)
		
		x = 0
		
		-- Fully unanchor and set network ownership to the player
		ball.Anchored = false

		-- Nudge to wake physics (forces Roblox to recompute collisions)
		ball.Position = ball.Position + Vector3.new(0.01, 0.01, 0.01)

		-- Remove any previous velocity objects
		local oldBV = ball:FindFirstChildWhichIsA("BodyVelocity")
		if oldBV then oldBV:Destroy() end

		-- Add a new BodyVelocity to move the ball
		local bodyVelocity = Instance.new("BodyVelocity")
		bodyVelocity.Velocity = Vector3.new(direction, height, 70) -- Up and forward-- maybe change the z coordinate to random as well 
		bodyVelocity.MaxForce = Vector3.new(1e4, 1e4, 1e4) -- Allow full force in all directions
		bodyVelocity.P = 150
		bodyVelocity.Parent = ball

		-- Remove after short duration
		Debris:AddItem(bodyVelocity, 0.3)
		
		
		--fix this part as well
		contact = contact + 1
		point = point + 1
		contact = 0
	end
end)
end

racket2Contact("Player2")

-- fix this part there are some duplicates might cause some conflict
local function updateScore()
	if scored then return end
	scored = true

	contact = 0


	if player1Point < 4 then 
		point = point + 1
		player1Point = player1Point + 1

	else

		games = games + 1
		player1Point = 0
		player2Point = 0
		point = 0
	

	end
	


end

--fix this part there are some duplicates might cause conflict
local function updateOpponentScore()
	if scored then return end
	scored = true
	
	contact = 0
	
	if player2Point < 4 then 
		point = point + 1
		player2Point = player2Point + 1

	else

		games = games + 1
		player1Point = 0
		player2Point = 0
		point = 0
	

	end
	
end






-- Find the RightShoulder Motor6D joint that controls the right arm
local rightShoulder = nil
local originalC0 = nil

for _, joint in pairs(character:GetDescendants()) do
	if joint:IsA("Motor6D") and joint.Name == "RightShoulder" then
		rightShoulder = joint
		originalC0 = joint.C0
		break
	end
end

if not rightShoulder then
	warn("RightShoulder Motor6D not found!")
end







-- Function to swing the right arm forward and reset
local function forehand()
	if rightShoulder then
		
		--to adjust height
		rightShoulder.C0 = originalC0  * CFrame.new(0, 1, 0) * CFrame.Angles(0, math.rad(-90),0)
		
		--in case i wanna change it back
		--rightShoulder.C0 = originalC0  * CFrame.Angles(0, math.rad(-90),0)
		
		
		
		-- Wait briefly for the swing effect
		wait(0.01)
		rightShoulder.C0 = rightShoulder.C0 * CFrame.Angles(0,0,math.rad(-90))
		
		wait(0.01)
		rightShoulder.C0 = rightShoulder.C0 * CFrame.Angles(math.rad(-45),0,0)
		wait(0.01)
		rightShoulder.C0 = rightShoulder.C0 * CFrame.Angles(math.rad(-45),0,0)
		wait(0.01)
		rightShoulder.C0 = rightShoulder.C0 * CFrame.Angles(math.rad(-45),0,0)
		wait(0.01)
		rightShoulder.C0 = rightShoulder.C0 * CFrame.Angles(math.rad(-45),0,0)
	
		
		
		
		wait(0.5)
		-- Reset arm to original position
		rightShoulder.C0 = originalC0
	end
end

local function backhand()
	if rightShoulder then
		
		--to adjust height
		--rightShoulder.C0 = originalC0  * CFrame.new(0, -0.5, 0) * CFrame.Angles(0, math.rad(90),0)
		rightShoulder.C0 = originalC0 * CFrame.Angles(0, math.rad(90),0)
		
		wait(0.01)
		
		rightShoulder.C0 = rightShoulder.C0 * CFrame.Angles(0,0,math.rad(90))
		
		wait(0.01)
		rightShoulder.C0 = rightShoulder.C0 * CFrame.Angles(math.rad(-45),0,0)
		wait(0.01)
		rightShoulder.C0 = rightShoulder.C0 * CFrame.Angles(math.rad(-45),0,0)
		wait(0.01)
		rightShoulder.C0 = rightShoulder.C0 * CFrame.Angles(math.rad(-45),0,0)
		wait(0.01)
		rightShoulder.C0 = rightShoulder.C0 * CFrame.Angles(math.rad(-45),0,0)
		
		
		
		wait(0.5)
		
		
		
		rightShoulder.C0 = originalC0
	end
	
end



local function serve()

if rightShoulder then
	

		
	rightShoulder.C0 = originalC0 * CFrame.Angles(math.rad(45),0,0)
	wait(0.05)
	rightShoulder.C0 = rightShoulder.C0 * CFrame.Angles(math.rad(45),0,0)
	wait(0.75)
	rightShoulder.C0 = rightShoulder.C0 * CFrame.Angles(math.rad(-45),0,0)
	wait(0.05)
	rightShoulder.C0 = rightShoulder.C0 * CFrame.Angles(math.rad(-45),0,0)
	wait(0.05)
	rightShoulder.C0 = rightShoulder.C0 * CFrame.Angles(math.rad(-45),0,0)
	wait(0.05)
	rightShoulder.C0 = rightShoulder.C0 * CFrame.Angles(math.rad(-45),0,0)
	wait(1)

	rightShoulder.C0 = originalC0
	
	
	
end	



	
	
end


UserInputService.InputBegan:Connect(function(input, gameProcessedEvent)
	if gameProcessedEvent then return end
	
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		backhand()
	end
	
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		forehand()
	end
	
	if input.KeyCode == Enum.KeyCode.L then
		wait(1)
		serve()
	
	end
	
end)












ball.Touched:Connect(function(hit)
	local parentModel = hit:FindFirstAncestor("Court")
	if parentModel then
		x = x + 1

		local bounce = Instance.new("BodyVelocity")
		bounce.Velocity = Vector3.new(0, 40, 0)
		bounce.MaxForce = Vector3.new(0, 1e5, 0)
		bounce.P = 500
		bounce.Parent = ball
		Debris:AddItem(bounce, 0.2)

		
		
			local pos = ball.Position
			
		if lastHitter == "Player1" then
			if x == 1 then
				if point%2 == 0 then
					if pos.Z<= -67.5 and pos.Z >= -98.5 and pos.X >= -28.5 and pos.X <= 0  then
						firstBounceIn = true
						
					
					else 
						firstBounceIn = false
						--updateOpponentScore()
						-- Freeze ball briefly then reset for next point
						task.wait(1)
						x = 0
						scored = false
						contact = 0
					end
				elseif point%2 == 1 then
					if pos.Z<= -67.5 and pos.Z >= -98.5 and pos.X >= 0 and pos.X <= 28.5  then
						firstBounceIn = true
				
					else
						firstBounceIn = false
						--updateOpponentScore()
						-- Freeze ball briefly then reset for next point
						task.wait(1)
						x = 0
						scored = false
						contact = 0
					end
				end

				if x >= 2 and not scored and firstBounceIn then
					updateScore()
				--
					task.wait(1)
						x = 0
					scored = false
					contact = 0
				elseif x >= 2 and not scored and not firstBounceIn then
						updateOpponentScore()
						--
						task.wait(1)
						x = 0
						scored = false
						contact = 0
				
			end



		elseif lastHitter == "Player2" then
			if x == 1 then
				if point%2 == 0 then
					if pos.Z <= -36.5 and pos.Z >= -67.5 and pos.X >= 0 and pos.X <= 28.5 then
						firstBounceIn = true
						else 
							firstBounceIn = false
							--updateOpponentScore()
							-- Freeze ball briefly then reset for next point
							task.wait(1)
							x = 0
							scored = false
							contact = 0
					end
				elseif point%2 == 1 then
					if pos.Z <= -36.5 and pos.Z >= -67.5 and pos.X >= -28.5 and pos.X <= 0 then
						firstBounceIn = true
						else 
							firstBounceIn = false
							--updateOpponentScore()
							-- Freeze ball briefly then reset for next point
							task.wait(1)
							x = 0
							scored = false
							contact = 0
					
					end
				end	
				if x >= 2 and not scored and firstBounceIn then
						updateOpponentScore()
						--
						task.wait(1)
						x = 0
						scored = false
						contact = 0
				elseif x >= 2 and not scored and not firstBounceIn then
						updateScore()
						--
						task.wait(1)
						x = 0
						scored = false
						contact = 0

				end



		end

			
	
		end
		end
	

	
	end
	end)



ball.Touched:Connect(function(hit)
	
	local fence = hit:FindFirstAncestor("Fence")
	
	if fence then 
		
		
		task.wait(1)
		
		
	end
	
	
end)

ball.Touched:Connect(function(hit)
	local terrain = workspace:WaitForChild("Terrain")

	if terrain and (ball.Position.X<-52 or ball.Position.X>52 or ball.Position.Z<-145 or ball.Position.Z>10) then
	
		
		task.wait(1)
		

	end



end)


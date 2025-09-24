--// Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")

--// Objects
local ball = workspace:WaitForChild("Ball")
ball.CustomPhysicalProperties = PhysicalProperties.new(1, 0.4, 0.3, 1, 1)
local racketDebounce = {Player1 = false, Player2 = false}
local bounceDebounce = false
-- Rackets
local racket = workspace:WaitForChild("Tennis Racket")
	:WaitForChild("Tennis Racket"):WaitForChild("Handle")
local racket2 = workspace:WaitForChild("Tennis Racket 2")
	:WaitForChild("Tennis Racket"):WaitForChild("Handle")
local tolerance = 1

local hitSoundEffect = game.SoundService["Tennis Ball"]
local bounceSoundEffect = game.SoundService["Tennis Ball Bounces Int. Apartment 7 (SFX)"]
-- Remote
local remote = ReplicatedStorage:FindFirstChild("TossBall") 
if not remote then
	remote = Instance.new("RemoteEvent")
	remote.Name = "TossBall"
	remote.Parent = ReplicatedStorage
end

local updateGui = Instance.new("RemoteEvent")
updateGui.Name = "UpdateScoreboard"
updateGui.Parent = ReplicatedStorage

local function sendPlayerNames()
	local allPlayers = Players:GetPlayers()
	local p1Name = allPlayers[1] and allPlayers[1].Name or "Waiting..."
	local p2Name = allPlayers[2] and allPlayers[2].Name or "Waiting..."

	-- send to all clients
	updateGui:FireAllClients(p1Name, p2Name)
end

Players.PlayerAdded:Connect(sendPlayerNames)
Players.PlayerRemoving:Connect(sendPlayerNames)

-- run once in case players are already in
sendPlayerNames()

--// Game State
local state = {
	x = 0, -- bounce count
	point = 0,
	player1Point = 0,
	player2Point = 0,
	games = 0,
	a = 10, -- x starting position
	z = -5, -- z starting position
	direction = 0,
	contact = 0,
	scored = false,
	firstBounceIn = false,
	lastHitter = nil,
	hasHit = false,
	serveAttempts = 1,
	
}


--add logic inside this function
--might need to check if i need to call it thru an if statement 
local function contactReset()
	
	state.hasHit = false
	
end

--// Helpers
local function resetBall()
	
	state.x = 0
	state.scored = false
	state.firstBounceIn = false
	state.contact = 0
	state.hasHit = false
	-- Serve side logic
	if state.games % 2 == 0 then 
	state.z = -5
	if state.point % 2 == 0 then
		state.a,state.direction = 10, -20
	else
		state.a, state.direction = -10, 20
	end
	end

	-- Check games
	if state.player1Point >= 4 or state.player2Point >= 4 then
		state.games += 1
		state.player1Point, state.player2Point, state.point = 0, 0, 0
	end

	-- Adjust z / direction for serve
	if state.games % 2 == 1 then
		state.z = -130
		if state.point % 2 == 0 then
			state.a, state.direction = -10, -20
		else
			state.a, state.direction = 10, 20
		end
	end

	-- Stop ball
	local oldBV = ball:FindFirstChildOfClass("BodyVelocity")
	if oldBV then oldBV:Destroy() end

	ball.Position = Vector3.new(state.a, 10, state.z)
	local stopBall = Instance.new("BodyVelocity")
	stopBall.Velocity = Vector3.new(0, 0, 0)
	stopBall.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
	stopBall.P = 125
	stopBall.Parent = ball
	

	
end

local function applyVelocity()
	local oldBV = ball:FindFirstChildOfClass("BodyVelocity")
	if oldBV then oldBV:Destroy() end

	local bv = Instance.new("BodyVelocity")
	bv.MaxForce = Vector3.new(0, math.huge, 0)
	bv.Velocity = Vector3.new(0, 50, 0)
	bv.P = 5000
	bv.Parent = ball
	Debris:AddItem(bv, 0.3)
end

local function updateScore(player)
	if state.scored then return end
	state.scored = true
	state.contact = 0

	if player == 1 then
		state.point += 1
		state.player1Point += 1
	elseif player == 2 then
		state.point += 1
		state.player2Point += 1
	end
end

local function onRacketHit(racketHandle, directionZ, playerTag)
	racketHandle.Touched:Connect(function(hit)
		if hit ~= ball then return end
		if racketDebounce[playerTag] then return end -- ignore repeated touches
		racketDebounce[playerTag] = true
		state.lastHitter = playerTag
		
		hitSoundEffect:Play()
	
		-- small cooldown to avoid double-trigger
		task.delay(1, function()
			racketDebounce[playerTag] = false
		end)
		
		state.lastHitter = playerTag
		
		if state.contact > 1 then
		contactReset()
		end
		--try using a boolean value maybe
		--so the thing doesnt run multiple times maybe 
		
		-- Direction logic
		if state.games % 2 == 0 then
			if state.hasHit == false then
			if state.point % 2 == 0 and state.contact == 0 then
				state.direction = -20
			elseif state.point % 2 == 1 and state.contact == 0 then
				state.direction = 20
			else
				state.direction = math.random(-10, 10)
			end
			state.hasHit = true
			end
			
			--tweak the below part for games% 2 == 1
		elseif state.games % 2 == 1 then
			if state.hasHit == false then
			if state.point % 2 == 0 and state.contact == 0 then
				state.direction = -20
			elseif state.point % 2 == 1 and state.contact == 0 then
				state.direction = 20
			else
				state.direction = math.random(-10, 10)
			end
			state.hasHit = true
			end
			
		end
		
		
	
		state.x = 0
		local height = math.random(25, 35)
		ball.Anchored = false

		ball:SetNetworkOwnershipAuto(false)
		ball:SetNetworkOwner(nil)
		
		local toucherPlayer = Players:GetPlayerFromCharacter(racketHandle.Parent.Parent)
		ball:SetNetworkOwner(toucherPlayer)

		local oldBV = ball:FindFirstChildOfClass("BodyVelocity")
		if oldBV then oldBV:Destroy() end

		local bv = Instance.new("BodyVelocity")
		bv.Velocity = Vector3.new(state.direction, height, directionZ)
	
		
		bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
		bv.P = 125
		bv.Parent = ball
		Debris:AddItem(bv, 1)
		state.contact += 1
		
		
	end)
end

--// Bounce handling
local function handleBounceCourt(pos)
	state.x += 1
	
	bounceSoundEffect:Play()
	local color 
	local pos = ball.Position
	if not state.lastHitter then return end
if state.lastHitter == "Player1" then
	if state.contact == 1 then	
		if state.x == 1 then
		if state.point%2 == 0 then
			if pos.Z <= -67.5 + tolerance and pos.Z >= -98.5 - tolerance and pos.X >= -28.5 - tolerance and pos.X <= 0 + tolerance then
				state.firstBounceIn = true
				color = Color3.fromRGB(0, 255, 0)
				
			else
				color = Color3.fromRGB(255, 0, 0)
				
				
			end
		elseif state.point%2 == 1 then
			if pos.Z <= -67.5 + tolerance and pos.Z >= -98.5 - tolerance and pos.X >= 0 - tolerance and pos.X <= 28.5 + tolerance then
				state.firstBounceIn = true
				color = Color3.fromRGB(0, 255, 0)
				
				
			else
				color = Color3.fromRGB(255, 0, 0)
			
			end
		end
		
		elseif state.x >= 2 then
			if state.firstBounceIn then
				
				task.wait(3)
					updateScore(1)
				color = Color3.fromRGB(255,255,0)
		
				resetBall()
			
			else 
			
				task.wait(3)
				state.direction = - state.direction	
				
				color = Color3.fromRGB(255,255,0)
		
				resetBall()
			
			end
			
		end
		
	elseif state.contact >= 2 then 
		if state.x == 1 then
			if pos.Z <= -67.5 + tolerance and pos.Z >= -130 - tolerance and pos.X >= -28.5 - tolerance and pos.X <= 28.5 + tolerance then
					state.firstBounceIn = true
					color = Color3.fromRGB(0, 255, 0)
					
					
			else
					state.firstBounceIn = false
					color = Color3.fromRGB(255, 0, 0)
				
					
				end
		elseif state.x >= 2 then
				if state.firstBounceIn then
				
					task.wait(3)
					updateScore(1)
					color = Color3.fromRGB(255,255,0)
			
					resetBall()
					
				else
				
					task.wait(3)
					updateScore(2)
					color = Color3.fromRGB(255,255,0)
			
					resetBall()
				end
			
		end
	end	
		

	elseif state.lastHitter == "Player2" then
		if state.contact == 1 then	
		if state.x == 1 then
			if state.point%2 == 0 then
				if pos.Z <= -36.5 + tolerance and pos.Z >= -67.5 - tolerance and pos.X >= 0 - tolerance and pos.X <= 28.5 + tolerance then
					state.firstBounceIn = true	
						color = Color3.fromRGB(0, 255, 0)
						
					else
						color = Color3.fromRGB(255, 0, 0)
						
				end
			elseif state.point%2 == 1 then
				if pos.Z <= -36.5 + tolerance and pos.Z >= -67.5 - tolerance and pos.X >= -28.5 - tolerance and pos.X <= 0 + tolerance then
					state.firstBounceIn = true
						color = Color3.fromRGB(0, 255, 0)
					
						
					else
						color = Color3.fromRGB(255, 0, 0)
						
						
				end
			end	
		elseif state.x >= 2 then
			if state.firstBounceIn then
			
				task.wait(3)
				updateScore(2)
				resetBall()
					color = Color3.fromRGB(255,255,0)
		
					
				
			else 
				task.wait(3)
				state.direction = -state.direction
				resetBall()
					color = Color3.fromRGB(255,255,0)
				
				
			end
			
		end
	
	elseif state.contact >= 2 then
		if state.x == 1 then	
			if pos.Z >= -67.5 - tolerance and pos.Z <= -5 + tolerance and pos.X >= -28.5 - tolerance and pos.X <= 28.5 + tolerance then
				state.firstBounceIn = true
					color = Color3.fromRGB(0, 255, 0)
				
			else
				state.firstBounceIn = false
					color = Color3.fromRGB(255, 0, 0)
					
					
				end
		elseif state.x >= 2 then
			if state.firstBounceIn then
				
				task.wait(3)
				updateScore(2)
				resetBall()
					color = Color3.fromRGB(255,255,0)
			
					
			else
				
				task.wait(3)
				updateScore(1)
				resetBall()
					color = Color3.fromRGB(255,255,0)
				
				
				
			end

	
		end	
		
	end
end
	
	
	
end

remote.OnServerEvent:Connect(function(player)
	local character = player.Character
	if character and character:FindFirstChild("HumanoidRootPart") then
		local root = character.HumanoidRootPart

		-- Determine which side the ball is on
		local isBallOnLeftSide = state.z > -67.5

		-- Move player slightly to the correct side of the ball
		local offsetX = isBallOnLeftSide and -2 or 2  -- always opposite side of ball
		local servePos = Vector3.new(
			state.a + offsetX,
			root.Position.Y,
			state.z
		)

		-- Face towards opponent's court
		local targetZ = isBallOnLeftSide and 200 or -200
		root.CFrame = CFrame.new(servePos, Vector3.new(0, root.Position.Y, targetZ))
	end

	-- Put ball in front at serve height
	local serveHeight = 9
	ball.Velocity = Vector3.new(0, 0, 0)
	ball.Position = Vector3.new(state.a, serveHeight, state.z)
	ball.Position += Vector3.new(0, 0.001, 0)

	-- Toss ball
	applyVelocity()
end)




onRacketHit(racket, -70, "Player1")
onRacketHit(racket2, 70, "Player2")

ball.Touched:Connect(function(hit)
	if hit:FindFirstAncestor("Court") then
		handleBounceCourt(ball.Position)


	elseif hit:FindFirstAncestor("Fence") then
		task.wait(1)
		
			resetBall()
	
	elseif (ball.Position.X < -52 or ball.Position.X > 52 or ball.Position.Z < -145 or ball.Position.Z > 10) then
		task.wait(1)
		
			resetBall()
		
	end
end)




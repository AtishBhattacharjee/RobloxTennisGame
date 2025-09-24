local player = game.Players.LocalPlayer
local player1 = game.Players:FindFirstChild("Player1")
local player2 = game.Players:FindFirstChild("Player2")
local testPlayer = game.Players:FindFirstChild("piano50400")

local Players = game:GetService("Players")

-- get all players in the game
local allPlayers = Players:GetPlayers()

-- assign the first player as Player1, the second as Player2
local Players1 = allPlayers[1]
local Players2 = allPlayers[2]

-- if you need to test with a single player, just fall back to LocalPlayer
if not player2 then
	player2 = player
end  

local gui = player:WaitForChild("PlayerGui"):WaitForChild("ScoreGui")
local ball = workspace:WaitForChild("Ball")
local Debris = game:GetService("Debris")
local player1Points = gui:WaitForChild("Player 1 Points")
local player1Games = gui:WaitForChild("Player 1 Games")
local player2Points = gui:WaitForChild("Player 2 Points")
local player2Games = gui:WaitForChild("Player 2 Games")
local result = gui:WaitForChild("Result")

local x = 0 -- bounce counter
local i = 0
local j = 0
local scored = false
local points = {"0", "15", "30", "40"}
local tiebreakPoints = {"0","1","2","3","4","5","6","7"}
local firstBounceIn = false
local lastHitter = nil
local bounceDebounce = false
local tolerance = 1
local contact = 0
-- racket handles
local racket = workspace:WaitForChild("Tennis Racket"):WaitForChild("Tennis Racket"):WaitForChild("Handle")
local racket2 = workspace:WaitForChild("Tennis Racket 2"):WaitForChild("Tennis Racket"):WaitForChild("Handle")
local racketDebounce = {Player1 = false, Player2 = false}
local point = 0

local attempts = 1 
local points1 = tonumber(player1Points.Text)
local points2 = tonumber(player2Points.Text)
local winner = nil





local function nextPointReset()
	x = 0
	firstBounceIn = false
	scored = false
	lastHitter = nil
	bounceDebounce = false
	attempts = 1
	contact = 0
end







local function gameOver()
	if tonumber(player1Games.Text) >= 6 and (tonumber(player1Games.Text)>= (tonumber(player2Games.Text) + 2)) then 
		result.Text = Players1.Name .. "wins!"
		winner = Players1.Name
	elseif tonumber(player2Games.Text) >= 6 and (tonumber(player2Games.Text)>= (tonumber(player1Games.Text) + 2)) then
		result.Text = Players2.Name .. "wins!"
		winner = Players2.Name
	elseif tonumber(player1Games.Text) == 7 then
		result.Text = Players1.Name .. "wins!"
		winner = Players1.Name
	elseif tonumber(player2Games.Text) == 7 then
		result.Text = Players2.Name .. "wins!"
		winner = Players2.Name	
	end


end

local function tieBreak()

	if tonumber(player1Games.Text) == 6 and tonumber(player2Games.Text) == 6 then
		result.Text = "Tie break! First to 7 points wins and win by 2!"
		Debris:AddItem(result, 2)
	end

end

local function updateTiebreakScore()
	if scored then return end
	scored = true

	points1+=1
	player1Points.Text = tostring(points1)

	task.delay(1, nextPointReset)

	if points1 >= 7 and points1 >= points2 + 2 then
		result.Text = Players1.Name .. "wins!"
		--winner = Players1.Name
		player1Points.Text = 0
		player2Points.Text = 0
		player1Games.Text = tostring(tonumber(player1Games.Text) + 1)
	
	end
end

local function updateOpponentTiebreakScore()
	if scored then return end
	scored = true

	points2 += 1 
	player2Points.Text = tostring(points2)


	task.delay(1, nextPointReset)

	if points2 >= 7 and points2 >= points1 + 2 then
	
		result.Text = Players2.Name .. "wins!"
		--winner = Players2.Name	
		player1Points.Text = 0
		player2Points.Text = 0
		player2Games.Text = tostring(tonumber(player2Games.Text) + 1)

	end
end



local function getServerSide(servingPlayer)
	if servingPlayer and servingPlayer.Character and servingPlayer.Character:FindFirstChild("HumanoidRootPart") then
		local xPos = servingPlayer.Character.HumanoidRootPart.Position.X
		local zPos = servingPlayer.Character.HumanoidRootPart.Position.Z
		if xPos >= 0 and zPos > -67.5 then
			return "1"
		elseif xPos <= 0 and zPos > -67.5 then
			return "2"
		elseif xPos <= 0 and zPos < -67.5 then
			return "3"
		elseif xPos >= 0 and zPos < -67.5 then
			return "4"
		end
	end
	return nil
end




-- Player 1 wins rally
local function updateScore()
	if tonumber(player1Games.Text) < 6 then
		if scored then return end
		scored = true
		i = i + 1

		if i < 4 then
			player1Points.Text = points[i + 1]
		else
			i, j = 0, 0
			player1Points.Text = "0"
			player2Points.Text = "0"
			player1Games.Text = tostring(tonumber(player1Games.Text) + 1)
			gameOver()
			tieBreak()
		end
		task.delay(1, nextPointReset)
	elseif tonumber(player1Games.Text) == tonumber(player2Games.Text) then
		updateTiebreakScore()
	else
		if scored then return end
		scored = true
		i = i + 1
		if i < 4 then
			player1Points.Text = points[i + 1]
		else
			i, j = 0, 0
			player1Points.Text = "0"
			player2Points.Text = "0"
			player1Games.Text = tostring(tonumber(player1Games.Text) + 1)
			gameOver()
			tieBreak()
		end
	end

end

-- Player 2 wins rally
local function updateOpponentScore()
	if tonumber(player2Games.Text) < 6 then
		if scored then return end
		scored = true
		j = j + 1

		if j < 4 then
			player2Points.Text = points[j + 1]
		else
			i, j = 0, 0
			player1Points.Text = "0"
			player2Points.Text = "0"
			player2Games.Text = tostring(tonumber(player2Games.Text) + 1)
			gameOver()
			tieBreak()
		end
		task.delay(1, nextPointReset)
	elseif tonumber(player2Games.Text) == tonumber(player1Games.Text) then
		updateOpponentTiebreakScore()
	else
		if scored then return end
		scored = true
		j = j + 1
		if j < 4 then
			player2Points.Text = points[j + 1]
		else
			i, j = 0, 0
			player1Points.Text = "0"
			player2Points.Text = "0"
			player2Games.Text = tostring(tonumber(player2Games.Text) + 1)
			gameOver()
			tieBreak()
		end
	end
end

local function noUpdateScore()
	if scored then return end
	task.delay(1,nextPointReset)
end



-- racket contact
local function racketContact(tag, handle)
	handle.Touched:Connect(function(hit)
		if hit ~= ball then return end
		if racketDebounce[tag] then return end
		x = 0
		racketDebounce[tag] = true
		lastHitter = tag
		contact += 1
		task.delay(0.5, function()
			racketDebounce[tag] = false
		end)

	end)
end

racketContact("Player1", racket)
racketContact("Player2", racket2)

-- debug bounce marker
local function showBounceDebug(position, color)
	local debugPart = Instance.new("Part")
	debugPart.Size = Vector3.new(2, 0.5, 2)
	debugPart.Anchored = true
	debugPart.CanCollide = false
	debugPart.Material = Enum.Material.Neon
	debugPart.Color = color
	debugPart.Position = position + Vector3.new(0, 0.25, 0)
	debugPart.Parent = workspace
	Debris:AddItem(debugPart, 3)
end

-- ball touched ground/court
ball.Touched:Connect(function(hit)
	local parentModel = hit:FindFirstAncestor("Court")
	if not parentModel then return end
	local bounce = Instance.new("BodyVelocity") 
	bounce.Velocity = Vector3.new(0, 15, 0) 
	bounce.MaxForce = Vector3.new(0, 1e5, 0) 
	bounce.P = 500 
	bounce.Parent = ball 
	Debris:AddItem(bounce, 0.2)
	if bounceDebounce then return end
	bounceDebounce = true
	task.delay(0.1, function() bounceDebounce = false end)

	x += 1
	local pos = ball.Position  -- use ball’s position, not hit

	if not lastHitter then return end
	local color 

	if lastHitter == "Player1" then
		local side = getServerSide(player1 or player2 or testPlayer)
		if contact == 1 then
			if x == 1 then 
				if side == "1" then
					if pos.Z <= -67.5 + tolerance and pos.Z >= -98.5 - tolerance and pos.X >= -28.5 - tolerance and pos.X <= 0 + tolerance then
						firstBounceIn = true
						color = Color3.fromRGB(0, 255, 0)
						showBounceDebug(pos,color)

					else
						color = Color3.fromRGB(255, 0, 0)
						showBounceDebug(pos,color)

					end
				elseif side == "2" then
					if pos.Z <= -67.5 + tolerance and pos.Z >= -98.5 - tolerance and pos.X >= 0 - tolerance and pos.X <= 28.5 + tolerance then
						firstBounceIn = true
						color = Color3.fromRGB(0, 255, 0)
						showBounceDebug(pos,color)

					else
						color = Color3.fromRGB(255, 0, 0)
						showBounceDebug(pos,color)

					end
				end
			elseif x >= 2 then
				if firstBounceIn then
					task.delay(3,nextPointReset)
					updateScore()

					color = Color3.fromRGB(255,255,0)
					showBounceDebug(pos,color)


				else


					task.delay(1,nextPointReset)
					noUpdateScore()




					color = Color3.fromRGB(255,255,0)
					showBounceDebug(pos,color)

				end
			end
		elseif contact >= 2 then
			if x == 1 then
				if pos.Z <= -67.5 + tolerance and pos.Z >= -130 - tolerance and pos.X >= -28.5 - tolerance and pos.X <= 28.5 + tolerance then
					firstBounceIn = true
					color = Color3.fromRGB(0, 255, 0)
					showBounceDebug(pos,color)

				else
					firstBounceIn = false
					color = Color3.fromRGB(255, 0, 0)
					showBounceDebug(pos,color)

				end 
			elseif x >= 2 then
				if firstBounceIn then
					task.delay(3,nextPointReset)
					updateScore()

					color = Color3.fromRGB(255,255,0)
					showBounceDebug(pos,color)

				else
					task.delay(3,nextPointReset)
					updateOpponentScore()

					color = Color3.fromRGB(255,255,0)
					showBounceDebug(pos,color)


				end
			end
		end	
	elseif lastHitter == "Player2" then
		local side = getServerSide(player2 or player1 or testPlayer)
		if contact == 1 then
			if x == 1 then 
				if side == "3" then
					if pos.Z <= -36.5 + tolerance and pos.Z >= -67.5 - tolerance and pos.X >= 0 - tolerance and pos.X <= 28.5 + tolerance then
						firstBounceIn = true
						color = Color3.fromRGB(0, 255, 0)
						showBounceDebug(pos,color)

					else
						color = Color3.fromRGB(255, 0, 0)
						showBounceDebug(pos,color)



					end
				elseif side == "4" then
					if pos.Z <= -36.5 + tolerance and pos.Z >= -67.5 - tolerance and pos.X >= -28.5 - tolerance and pos.X <= 0 + tolerance then
						firstBounceIn = true
						color = Color3.fromRGB(0,255,0)
						showBounceDebug(pos,color)

					else
						color = Color3.fromRGB(255,0,0)
						showBounceDebug(pos,color)

					end
				end
			elseif x >= 2 then
				if firstBounceIn then

					task.delay(3,nextPointReset)
					updateOpponentScore()

					color = Color3.fromRGB(255,255,0)
					showBounceDebug(pos,color)

				else
					task.delay(3,nextPointReset)
					noUpdateScore()


					color = Color3.fromRGB(255,255,0)
					showBounceDebug(pos,color)

				end

			end
		elseif contact >= 2 then
			if x == 1 then
				if pos.Z >= -67.5 - tolerance and pos.Z <= -5 + tolerance and pos.X >= -28.5 - tolerance and pos.X <= 28.5 + tolerance then
					firstBounceIn = true
					color = Color3.fromRGB(0,255,0)
					showBounceDebug(pos,color)

				else
					firstBounceIn = false
					color = Color3.fromRGB(255,0,0)
					showBounceDebug(pos,color)

				end
			elseif x >= 2 then
				if firstBounceIn then
					task.delay(3,nextPointReset)

					updateOpponentScore()

					color = Color3.fromRGB(255,255,0)
					showBounceDebug(pos,color)

				else
					task.delay(3,nextPointReset)

					updateScore()


					color = Color3.fromRGB(255,255,0)
					showBounceDebug(pos,color)

				end

			end
		end	

	end


end)




















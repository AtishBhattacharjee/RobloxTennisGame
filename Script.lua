
local sphere = script.Parent  
sphere.Anchored = false

--sidelines range from -29 to 29
-- baseline ranges from -5 to -130



sphere.Position = Vector3.new(10,10,-5)

local bodyVelocity = Instance.new("BodyVelocity")
bodyVelocity.Velocity = Vector3.new(0, 0, 0) 
bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)  
bodyVelocity.Parent = sphere


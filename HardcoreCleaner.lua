-- Lag Cleaner
local G = getgenv()
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")

if G.HardcoreCleanupStop then
	pcall(G.HardcoreCleanupStop)
end

local alive = true
G.HardcoreCleanupStop = function()
	alive = false
end

local gameData = ReplicatedStorage:WaitForChild("GameData")
local latestRoom = gameData:WaitForChild("LatestRoom")
local currentRooms = Workspace:WaitForChild("CurrentRooms")

local lastRoomChange = tick()
local roomConn = latestRoom.Changed:Connect(function()
	lastRoomChange = tick()
end)

local function isSafeToClean()
	local r = latestRoom.Value
	if r == 0 or r == 50 or r == 100 then
		return false
	end
	if 2.5 > (tick() - lastRoomChange) then
		return false
	end
	if Workspace:FindFirstChild("SeekMovingNewClone") or Workspace:FindFirstChild("SeekMoving") then
		return false
	end
	return true
end

local function performSafeCleanup()
	if not alive or not isSafeToClean() then return end

	local cur = latestRoom.Value
	for _, room in ipairs(currentRooms:GetChildren()) do
		if not alive then break end
		local num = tonumber(room.Name)
		if num and (cur - num) >= 3 then
			local garlands = room:FindFirstChild("CustomChristmasGarlands")
			if garlands then
				garlands:Destroy()
			end
			local tree = room:FindFirstChild("CustomChristmasTree")
			if tree then
				tree:Destroy()
			end
			task.wait()
		end
	end

	for _, obj in ipairs(Workspace:GetChildren()) do
		if not alive then break end
		if obj:IsA("Sound") and not obj.IsPlaying and obj.TimeLength > 0 then
			obj:Destroy()
		elseif obj:IsA("BasePart") and obj.Name == "ripperAnchor" then
			obj:Destroy()
		end
	end

	for _, fx in ipairs(Lighting:GetChildren()) do
		if fx:IsA("ColorCorrectionEffect") and fx.Name == "FrostbiteColorCorrection" then
			if fx.TintColor == Color3.fromRGB(255, 255, 255) then
				fx:Destroy()
			end
		end
	end
end

task.spawn(function()
	while alive do
		task.wait(25)
		if not alive then break end
		pcall(performSafeCleanup)
	end
	if roomConn then
		roomConn:Disconnect()
	end
end)

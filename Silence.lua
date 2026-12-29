-- Silence Fixed (V5)
local G = getgenv()
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")

local ghHost = table.concat({"raw", "github" .. "usercontent", "com"}, ".")
local MODEL_URL = "https://" .. ghHost .. "/Francisco1692qzd/RevivedOldHardcore/main/oldSilence.rbxm"

local function loadSilenceModel(url)
	if not (writefile and getcustomasset and request) then return nil end

	local function generateFileName(u)
		local hash = 0
		for i = 1, #u do
			hash = (hash * 31 + string.byte(u, i)) % 2^32
		end
		return "oldsilence_" .. tostring(hash) .. ".rbxm"
	end

	local fileName = generateFileName(url)
	local success, exists = pcall(function() return isfile and isfile(fileName) end)

	if success and exists then
		local assetId = getcustomasset(fileName)
		local loadSuccess, result = pcall(function() return game:GetObjects(assetId)[1] end)
		if loadSuccess and result then return result end
	end

	local okReq, response = pcall(request, {Url = url, Method = "GET"})
	if not okReq or not response or response.StatusCode ~= 200 or not response.Body or 100 > #response.Body then
		return nil
	end

	pcall(writefile, fileName, response.Body)
	local assetId = getcustomasset(fileName)
	local loadSuccess, result = pcall(function() return game:GetObjects(assetId)[1] end)
	if loadSuccess and result then return result end
	return nil
end

local function Silence()
	local ambruhspeed = 15
	local ambruhheight = Vector3.new(0, 1, 0)
	local currentRooms = workspace:WaitForChild("CurrentRooms")
	local gameData = ReplicatedStorage:WaitForChild("GameData")
	local latestRoom = gameData:WaitForChild("LatestRoom")
	local player = Players.LocalPlayer

	if latestRoom.Value == 0 or latestRoom.Value == 50 or latestRoom.Value == 100 then return end
	if workspace:FindFirstChild("SeekMovingNewClone") or workspace:FindFirstChild("SeekMoving") then return end

	local moduleEvents = nil
	pcall(function()
		local cm = ReplicatedStorage:FindFirstChild("ClientModules") or ReplicatedStorage:FindFirstChild("ModuleClients") or ReplicatedStorage:FindFirstChild("ModulesClient")
		local mod = cm and cm:FindFirstChild("Module_Events")
		if mod then moduleEvents = require(mod) end
	end)

	local entity = loadSilenceModel(MODEL_URL)
	if not entity then return end

	for _, obj in ipairs(entity:GetDescendants()) do
		if obj:IsA("BasePart") then
			obj.Anchored = true
			obj.CanCollide = false
			obj.CanTouch = false
			obj.CanQuery = false
		elseif obj:IsA("BodyMover") then
			obj:Destroy()
		elseif obj:IsA("ParticleEmitter") or obj:IsA("PointLight") then
			obj.Enabled = true
		elseif obj:IsA("Sound") then
			obj.Looped = true
			if not obj.IsPlaying then
				obj:Play()
			end
		end
	end

	entity.Parent = workspace
	local entityPart = entity:FindFirstChild("RushNew") or entity:FindFirstChildWhichIsA("BasePart")
	if not entityPart then
		entity:Destroy()
		return
	end

	local minRoom = math.max(1, latestRoom.Value - 8)
	local roomNumbers = {}
	for _, r in ipairs(currentRooms:GetChildren()) do
		local num = tonumber(r.Name)
		if num and num >= minRoom and latestRoom.Value >= num then
			table.insert(roomNumbers, num)
		end
	end
	table.sort(roomNumbers)

	local waypoints = {}
	for _, num in ipairs(roomNumbers) do
		local room = currentRooms:FindFirstChild(tostring(num))
		if room then
			local nodes = room:FindFirstChild("Nodes")
			local nodeChildren = nodes and nodes:GetChildren() or {}
			if #nodeChildren > 0 then
				for v = 1, #nodeChildren do
					local node = nodes:FindFirstChild(tostring(v))
					if node then
						table.insert(waypoints, {cf = node.CFrame + ambruhheight, room = room})
					end
				end
			else
				local entrance = room:FindFirstChild("RoomEntrance")
				local exit = room:FindFirstChild("RoomExit")
				if entrance then table.insert(waypoints, {cf = entrance.CFrame + ambruhheight, room = room}) end
				if exit then table.insert(waypoints, {cf = exit.CFrame + ambruhheight, room = room}) end
			end
		end
	end

	if 2 > #waypoints then
		entity:Destroy()
		return
	end

	if entity:IsA("Model") then
		entity:PivotTo(waypoints[1].cf)
	else
		entityPart.CFrame = waypoints[1].cf
	end

		local killed = false
	local rayParams = RaycastParams.new()
	rayParams.FilterDescendantsInstances = {entity}
	rayParams.FilterType = Enum.RaycastFilterType.Exclude

	local function canSeeTarget(target, size)
		if killed then return false end
		local hrp = target:FindFirstChild("HumanoidRootPart")
		if not hrp then return false end
		local origin = entityPart.Position
		local diff = hrp.Position - origin
		if diff.Magnitude > size then return false end

		local result = workspace:Raycast(origin, diff.Unit * size, rayParams)
		if result and result.Instance and result.Instance:IsDescendantOf(target) then
			killed = true
			return true
		end
		return false
	end

	task.wait(1)
	local active = true

	task.spawn(function()
		while active and entity and entity.Parent and entityPart and entityPart.Parent do
			task.wait(0.25)
			local char = player.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if char and hum and hum.Health > 0 then
				if canSeeTarget(char, 50) and not char:GetAttribute("Hiding") then
					hum:TakeDamage(100)
					pcall(function()
						ReplicatedStorage.GameStats["Player_" .. char.Name].Total.DeathCause.Value = "Silence"
						local hints = {
							"You died to who you call Silence...",
							"Its heard when you're quiet!",
							"It's definitely not recommended to run... but run if you can!",
							"Hiding in a far away spot should be safer."
						}
						local rem = ReplicatedStorage:FindFirstChild("RemotesFolder") or ReplicatedStorage:FindFirstChild("Bricks")
						if rem then firesignal(rem.DeathHint.OnClientEvent, hints, "Blue") end
					end)
				end
			end
		end
	end)

	local shatteredRooms = {}
	for idx = 2, #waypoints do
		if not entity or not entity.Parent then break end
		local wp = waypoints[idx]
		if wp.room and not shatteredRooms[wp.room] then
			shatteredRooms[wp.room] = true
			if moduleEvents and moduleEvents.shatter then
				pcall(function() moduleEvents.shatter(wp.room) end)
			end
		end

		local targetCF = wp.cf
		local dist = (entityPart.Position - targetCF.Position).Magnitude
		local duration = math.max(dist / ambruhspeed, 0.05)

		if entity:IsA("Model") then
			local startPos = entity:GetPivot().Position
			local targetPos = targetCF.Position
			local elapsed = 0
			while duration > elapsed and entity and entity.Parent do
				elapsed += RunService.Heartbeat:Wait()
				local alpha = math.clamp(elapsed / duration, 0, 1)
				local curPos = startPos:Lerp(targetPos, alpha)
				local lookCF = CFrame.lookAt(curPos, targetPos + Vector3.new(0, 0.001, 0))
				entity:PivotTo(CFrame.new(curPos) * lookCF.Rotation)
			end
		else
			local tw = TweenService:Create(entityPart, TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {CFrame = targetCF})
			tw:Play()
			tw.Completed:Wait()
		end
	end

	active = false

	local sinkStart = entity and entity.Parent and entity:GetPivot()
	local sinkTime = 0
	while sinkStart and 1.5 > sinkTime and entity and entity.Parent do
		sinkTime += RunService.Heartbeat:Wait()
		local sinkCF = sinkStart * CFrame.new(0, -80 * math.clamp(sinkTime / 1.5, 0, 1), 0)
		if entity:IsA("Model") then entity:PivotTo(sinkCF) else entityPart.CFrame = sinkCF end
	end

	if entity then entity:Destroy() end

	local plrChar = player.Character
	local plrHum = plrChar and plrChar:FindFirstChildOfClass("Humanoid")
	if not killed and plrHum and plrHum.Health > 0 and getgenv().GrantHardcoreAchievement then
		getgenv().GrantHardcoreAchievement("Silence")
	end
end

task.spawn(function() pcall(Silence) end)

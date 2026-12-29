-- Deergod Fixed (V5)
local G = getgenv()
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")

local ghHost = table.concat({"raw", "github" .. "usercontent", "com"}, ".")
local MODEL_URL = "https://" .. ghHost .. "/Francisco1692qzd/Doors-Hotel-Hardcore/main/DeerGod.rbxm"
local CHASE_SND_URL = "https://" .. ghHost .. "/Francisco1692qzd/Doors-Hotel-Hardcore/refs/heads/main/DeerGodChaseTheme.mp3"

local function getGameCamShake()
	local ok, mg = pcall(function()
		return require(Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("MainUI"):WaitForChild("Initiator"):WaitForChild("Main_Game"))
	end)
	if ok and mg and mg.camShaker then
		return mg.camShaker, mg.camShaker.Presets
	end
	if G.HardcoreFallbackShake then
		return G.HardcoreFallbackShake, G.HardcoreFallbackPresets
	end
	local okMod, CameraShaker = pcall(function()
		return require(ReplicatedStorage:WaitForChild("CameraShaker"))
	end)
	if okMod and CameraShaker then
		local sh = CameraShaker.new(Enum.RenderPriority.Camera.Value + 1, function(cf)
			local cam = workspace.CurrentCamera
			if cam then cam.CFrame = cam.CFrame * cf end
		end)
		sh:Start()
		G.HardcoreFallbackShake = sh
		G.HardcoreFallbackPresets = CameraShaker.Presets
		return sh, CameraShaker.Presets
	end
	return nil, nil
end

local function loadDeerModel(url)
	if writefile and getcustomasset and request then
		local hash = 0
		for i = 1, #url do
			hash = (hash * 31 + string.byte(url, i)) % 2^32
		end
		local fileName = "deergod_v5_" .. tostring(hash) .. ".rbxm"
		local okEx, exists = pcall(function() return isfile and isfile(fileName) end)
		if okEx and exists then
			local assetId = getcustomasset(fileName)
			local okLoad, res = pcall(function() return game:GetObjects(assetId)[1] end)
			if okLoad and res then return res end
		end
		local okReq, response = pcall(request, {Url = url, Method = "GET"})
		if okReq and response and response.StatusCode == 200 and response.Body and #response.Body > 100 then
			pcall(writefile, fileName, response.Body)
			local assetId = getcustomasset(fileName)
			local okLoad, res = pcall(function() return game:GetObjects(assetId)[1] end)
			if okLoad and res then return res end
		end
	end

	local okObj, objects = pcall(function() return game:GetObjects("rbxassetid://12262883448") end)
	if okObj and objects and objects[1] then
		return objects[1]
	end

	local model = Instance.new("Model")
	model.Name = "DeerGod"
	local part = Instance.new("Part")
	part.Name = "RushNew"
	part.Size = Vector3.new(6, 8, 6)
	part.Transparency = 1
	part.Anchored = true
	part.CanCollide = false
	part.Parent = model

	local att = Instance.new("Attachment", part)
	local pe = Instance.new("ParticleEmitter", att)
	pe.Texture = "rbxassetid://11394027261"
	pe.Rate = 25
	pe.Lifetime = NumberRange.new(0.25, 0.45)
	pe.Speed = NumberRange.new(0, 1.5)
	pe.Size = NumberSequence.new(5.5)
	pe.LightEmission = 0.8
	pe.LockedToPart = true

	local light = Instance.new("PointLight", part)
	light.Color = Color3.fromRGB(255, 210, 120)
	light.Range = 28
	light.Brightness = 3

	return model
end

local function loadDeerAudio(url)
	if not (writefile and getcustomasset and request) then return nil end

	local hash = 0
	for i = 1, #url do
		hash = (hash * 31 + string.byte(url, i)) % 2^32
	end
	local fileName = "deergodchase_" .. tostring(hash) .. ".mp3"
	local success, exists = pcall(function() return isfile and isfile(fileName) end)

	if success and exists then
		local ok, assetId = pcall(getcustomasset, fileName)
		if ok and assetId then return assetId end
	end

	local okReq, response = pcall(request, {
		Url = url,
		Method = "GET"
	})
	if not okReq or not response or response.StatusCode ~= 200 or not response.Body or 500 > #response.Body then
		return nil
	end

	pcall(writefile, fileName, response.Body)
	local ok, assetId = pcall(getcustomasset, fileName)
	return ok and assetId or nil
end

local function DeerGod()
	local flySpeed = 15
	local heightOffset = Vector3.new(0, 2, 0)
	local gameData = ReplicatedStorage:WaitForChild("GameData")
	local latestRoom = gameData:WaitForChild("LatestRoom")
	local currentRooms = workspace:WaitForChild("CurrentRooms")
	local player = Players.LocalPlayer

	local startRoomNumber = latestRoom.Value
	if startRoomNumber == 0 or startRoomNumber == 50 or startRoomNumber == 100 then return end

	local entity = loadDeerModel(MODEL_URL)
	if not entity then return end

	for _, obj in ipairs(entity:GetDescendants()) do
		if obj:IsA("BasePart") then
			obj.Anchored = true
			obj.CanCollide = false
		end
	end
	entity.Parent = workspace

	local entityPart = entity:FindFirstChildWhichIsA("BasePart")
	if not entityPart then entity:Destroy() return end

	local chaseTheme = loadDeerAudio(CHASE_SND_URL)
	local chaseMusic = Instance.new("Sound", workspace)
	chaseMusic.SoundId = chaseTheme or "rbxassetid://1843404009"
	chaseMusic.Volume = 2.2
	chaseMusic.Looped = true
	chaseMusic:Play()

	local camShake, presets = getGameCamShake()

	local minRoom = math.max(1, latestRoom.Value - 7)
	local waypoints, roomNumbers = {}, {}
	local targetRooms = {}

	for _, r in ipairs(currentRooms:GetChildren()) do
		local num = tonumber(r.Name)
		if num and num >= minRoom and (latestRoom.Value + 1) >= num then
			table.insert(roomNumbers, num)
		end
	end
	table.sort(roomNumbers)

	for _, num in ipairs(roomNumbers) do
		local room = currentRooms:FindFirstChild(tostring(num))
		if room then
			table.insert(targetRooms, room)
			local nodes = room:FindFirstChild("Nodes")
			local nodeChildren = nodes and nodes:GetChildren() or {}
			if #nodeChildren > 0 then
				for v = 1, #nodeChildren do
					local n = nodes:FindFirstChild(tostring(v))
					if n then table.insert(waypoints, n.CFrame + heightOffset) end
				end
			else
				local entrance = room:FindFirstChild("RoomEntrance")
				local exit = room:FindFirstChild("RoomExit")
				if entrance then table.insert(waypoints, entrance.CFrame + heightOffset) end
				if exit then table.insert(waypoints, exit.CFrame + heightOffset) end
				if not entrance and not exit then
					table.insert(waypoints, room:GetBoundingBox() + heightOffset)
				end
			end
		end
	end

	if #waypoints > 0 then
		if entity:IsA("Model") then entity:PivotTo(waypoints[1]) else entityPart.CFrame = waypoints[1] end
	end

	local fixturesMap = {}
	local fixtureList = {}

	local function registerLightTarget(part, room)
		if not part or not part:IsA("BasePart") then return end
		local container = part
		local parentModel = part:FindFirstAncestorOfClass("Model")
		if parentModel and parentModel ~= room and parentModel.Parent ~= currentRooms then
			local mName = parentModel.Name:lower()
			if mName:find("light") or mName:find("lamp") or mName:find("sconce") or mName:find("chandelier") or mName:find("fixture") then
				container = parentModel
			end
		end

		if not fixturesMap[container] then
			local entry = {
				anchorPart = part,
				container = container,
				room = room,
				lights = {},
				neons = {},
				broken = false
			}
			fixturesMap[container] = entry
			table.insert(fixtureList, entry)

			local scanTargets = (container == part) and {part} or container:GetDescendants()
			if container ~= part then
				table.insert(scanTargets, container)
			end
			for _, d in ipairs(scanTargets) do
				if d:IsA("Light") or d:IsA("Beam") or d:IsA("ParticleEmitter") then
					table.insert(entry.lights, d)
				elseif d:IsA("BasePart") and (d.Material == Enum.Material.Neon or d.Name:lower():find("neon") or d.Name:lower():find("bulb")) then
					table.insert(entry.neons, d)
				end
			end
		end
	end

	for _, room in ipairs(targetRooms) do
		for _, obj in ipairs(room:GetDescendants()) do
			if obj:IsA("Light") or obj:IsA("Beam") then
				local p = obj:FindFirstAncestorWhichIsA("BasePart")
				if p then registerLightTarget(p, room) end
			elseif obj:IsA("BasePart") and (obj.Material == Enum.Material.Neon or obj.Name:lower():find("neon") or obj.Name:lower():find("bulb")) then
				registerLightTarget(obj, room)
			end
		end
	end

	task.spawn(function()
		local curRoom = currentRooms:FindFirstChild(tostring(startRoomNumber))
		while curRoom and curRoom.Parent do
			local anyIntact = false
			for _, f in ipairs(fixtureList) do
				if not f.broken and f.room == curRoom then
					anyIntact = true
					local state = math.random(1, 2) == 1
					for _, l in ipairs(f.lights) do
						if l and l.Parent then l.Enabled = state end
					end
					for _, n in ipairs(f.neons) do
						if n and n.Parent then
							n.Material = state and Enum.Material.Neon or Enum.Material.SmoothPlastic
						end
					end
				end
			end
			if not anyIntact then break end
			task.wait(0.08)
		end
	end)

	local killed, active = false, true

	local function shatterFixture(f)
		if f.broken then return end
		f.broken = true

		for _, l in ipairs(f.lights) do
			if l and l.Parent then
				l.Enabled = false
			end
		end
		for _, n in ipairs(f.neons) do
			if n and n.Parent then
				n.Transparency = 1
				n.Material = Enum.Material.SmoothPlastic
				n.Color = Color3.fromRGB(30, 30, 35)
			end
		end

		if f.anchorPart and f.anchorPart.Parent then
			local sparkAtt = Instance.new("Attachment")
			sparkAtt.Parent = f.anchorPart
			Debris:AddItem(sparkAtt, 1.5)

			local sparks = Instance.new("ParticleEmitter")
			sparks.Texture = "rbxassetid://1084962479"
			sparks.Color = ColorSequence.new(Color3.fromRGB(255, 220, 110))
			sparks.LightEmission = 1
			sparks.Size = NumberSequence.new(0.25, 0)
			sparks.Lifetime = NumberRange.new(0.3, 0.65)
			sparks.Speed = NumberRange.new(6, 14)
			sparks.SpreadAngle = Vector2.new(180, 180)
			sparks.Acceleration = Vector3.new(0, -28, 0)
			sparks.Rate = 0
			sparks.Parent = sparkAtt
			sparks:Emit(18)

			local shatter = Instance.new("Sound")
			shatter.SoundId = "rbxassetid://9114221580"
			shatter.Volume = 6
			shatter.RollOffMaxDistance = 120
			shatter.RollOffMinDistance = 25
			shatter.PlaybackSpeed = math.random(92, 112) / 100
			shatter.Parent = f.anchorPart
			shatter:Play()
			Debris:AddItem(shatter, 2.5)
		end
	end

	local function smashNearbyLights()
		local pos = entityPart.Position
		for _, f in ipairs(fixtureList) do
			if not f.broken and f.anchorPart and f.anchorPart.Parent then
				local fPos = f.anchorPart.Position
				local dx = fPos.X - pos.X
				local dz = fPos.Z - pos.Z
				if 900 >= (dx * dx + dz * dz) then
					shatterFixture(f)
				end
			end
		end
	end

	local rayParams = RaycastParams.new()
	rayParams.FilterDescendantsInstances = {entity}
	rayParams.FilterType = Enum.RaycastFilterType.Exclude

	local function canSeeTarget(target, range)
		if killed then return false end
		local hrp = target:FindFirstChild("HumanoidRootPart")
		if not hrp then return false end
		local origin = entityPart.Position
		local diff = hrp.Position - origin
		if diff.Magnitude > range then return false end
		local result = workspace:Raycast(origin, diff.Unit * range, rayParams)
		if result and result.Instance and result.Instance:IsDescendantOf(target) then
			killed = true
			return true
		end
		return false
	end

	task.wait(2.2)

	task.spawn(function()
		while active and entity and entity.Parent do
			task.wait(0.06)
			smashNearbyLights()
			local char = player.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if char and hum and hum.Health > 0 and canSeeTarget(char, 50) and not char:GetAttribute("Hiding") then
				hum:TakeDamage(100)
				pcall(function()
					ReplicatedStorage.GameStats["Player_" .. char.Name].Total.DeathCause.Value = "Deer God"
					local hints = {"You died to Dear god...", "Hide wont work, so try running", "Avoid eye contact!"}
					local rem = ReplicatedStorage:FindFirstChild("RemotesFolder") or ReplicatedStorage:FindFirstChild("Bricks")
					if rem then firesignal(rem.DeathHint.OnClientEvent, hints, "Blue") end
				end)
			end
		end
	end)

	task.spawn(function()
		while active and entity and entity.Parent do
			task.wait(1.6)
			if active and camShake and presets then camShake:Shake(presets.Earthquake) end
		end
	end)

	local startTime = tick()
	for idx = 2, #waypoints do
		if not entity or not entity.Parent then break end
		local targetPos = waypoints[idx].Position
		local startPos = entity:GetPivot().Position
		local duration = math.max((targetPos - startPos).Magnitude / flySpeed, 0.05)
		local elapsed = 0
		while duration > elapsed and entity and entity.Parent do
			elapsed += RunService.Heartbeat:Wait()
			local alpha = math.clamp(elapsed / duration, 0, 1)
			local currentPos = startPos:Lerp(targetPos, alpha)
			local hoverY = math.sin((tick() - startTime) * 3.5) * 0.65
			local lookCF = CFrame.lookAt(currentPos, targetPos + Vector3.new(0, 0.001, 0))
			local finalCF = CFrame.new(currentPos + Vector3.new(0, hoverY, 0)) * lookCF.Rotation
			if entity:IsA("Model") then entity:PivotTo(finalCF) else entityPart.CFrame = finalCF end
		end
	end

	active = false
	if getgenv().GrantHardcoreAchievement then
		getgenv().GrantHardcoreAchievement("DeerGod")
	end

	local sinkStart = entity and entity.Parent and entity:GetPivot()
	local sinkTime = 0
	while sinkStart and 1.5 > sinkTime and entity and entity.Parent do
		sinkTime += RunService.Heartbeat:Wait()
		local sinkCF = sinkStart * CFrame.new(0, -80 * math.clamp(sinkTime / 1.5, 0, 1), 0)
		if entity:IsA("Model") then entity:PivotTo(sinkCF) else entityPart.CFrame = sinkCF end
	end

	if entity then entity:Destroy() end
	if chaseMusic then chaseMusic:Destroy() end
end

task.spawn(function() pcall(DeerGod) end)

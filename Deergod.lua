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
	if not okReq or not response or response.StatusCode ~= 200 or not response.Body or #response.Body  latestRoom.Value + 1) then
			table.insert(roomNumbers, num)
		end
	end
	table.sort(roomNumbers)

	for _, num in ipairs(roomNumbers) do
		local room = currentRooms:FindFirstChild(tostring(num))
		if room then
			local nodes = room:FindFirstChild("Nodes")
			local nodeChildren = nodes and nodes:GetChildren() or {}
			if #nodeChildren > 0 then
				for v = 1, #nodeChildren do
					local n = nodes:FindFirstChild(tostring(v))
					if n then table.insert(waypoints, {cf = n.CFrame + heightOffset, room = room}) end
				end
			else
				local entrance = room:FindFirstChild("RoomEntrance")
				local exit = room:FindFirstChild("RoomExit")
				if entrance then table.insert(waypoints, {cf = entrance.CFrame + heightOffset, room = room}) end
				if exit then table.insert(waypoints, {cf = exit.CFrame + heightOffset, room = room}) end
				if not entrance and not exit then
					table.insert(waypoints, {cf = room:GetBoundingBox() + heightOffset, room = room})
				end
			end
		end
	end

	if #waypoints > 0 then
		if entity:IsA("Model") then entity:PivotTo(waypoints[1].cf) else entityPart.CFrame = waypoints[1].cf end
	end

	local killed, active = false, true
	local shatteredRooms = {}

	local function shatterEntireRoom(room)
		if not room or not room.Parent or shatteredRooms[room] then return end
		shatteredRooms[room] = true

		if moduleEvents and moduleEvents.shatter then
			pcall(function() moduleEvents.shatter(room) end)
		else
			for _, obj in ipairs(room:GetDescendants()) do
				if obj:IsA("Light") then
					obj.Enabled = false
				elseif obj:IsA("BasePart") and (obj.Material == Enum.Material.Neon or obj.Name:lower():find("bulb") or obj.Name:lower():find("neon")) then
					obj.Material = Enum.Material.SmoothPlastic
					obj.Color = Color3.fromRGB(35, 35, 40)
				end
			end
			local shatter = Instance.new("Sound")
			shatter.SoundId = "rbxassetid://9114221580"
			shatter.Volume = 2
			shatter.Parent = entityPart
			shatter:Play()
			Debris:AddItem(shatter, 2.5)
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

	task.wait(1)
	if #waypoints > 0 and waypoints[1].room then
		shatterEntireRoom(waypoints[1].room)
	end

	task.spawn(function()
		while active and entity and entity.Parent do
			task.wait(0.08)
			local char = player.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if char and hum and hum.Health > 0 and canSeeTarget(char, 50) and not char:GetAttribute("Hiding") then
				hum:TakeDamage(100)
				pcall(function()
					ReplicatedStorage.GameStats["Player_" .. char.Name].Total.DeathCause.Value = "Deer God"
					local hints = {"You died to Deergod...", "Hide wont work, so, try running", "Avoid eye contact!"}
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
		local wp = waypoints[idx]
		if wp.room then
			shatterEntireRoom(wp.room)
		end

		local targetPos = wp.cf.Position
		local startPos = entity:GetPivot().Position
		local duration = math.max((targetPos - startPos).Magnitude / flySpeed, 0.05)
		local elapsed = 0
		while elapsed < duration and entity and entity.Parent do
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
	while sinkStart and sinkTime < 1.5 and entity and entity.Parent do
		sinkTime += RunService.Heartbeat:Wait()
		local sinkCF = sinkStart * CFrame.new(0, -80 * math.clamp(sinkTime / 1.5, 0, 1), 0)
		if entity:IsA("Model") then entity:PivotTo(sinkCF) else entityPart.CFrame = sinkCF end
	end

	if entity then entity:Destroy() end
	if chaseMusic then chaseMusic:Destroy() end
end

task.spawn(function() pcall(DeerGod) end)

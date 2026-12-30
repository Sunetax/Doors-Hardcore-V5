local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")

local ghHost = table.concat({"raw", "github" .. "usercontent", "com"}, ".")
local BASE_URL = "https://" .. ghHost .. "/Sunetax/Doors-Hardcore-V5/refs/heads/main/"

local latestRoom = ReplicatedStorage:WaitForChild("GameData"):WaitForChild("LatestRoom")
local currentRooms = Workspace:WaitForChild("CurrentRooms")
local cache = {}

local function getScript(fileName)
	local url = BASE_URL .. fileName
	if not cache[url] then
		local ok, res = pcall(function()
			return game:HttpGet(url)
		end)
		if ok and res then
			cache[url] = loadstring(res)
		end
	end
	return cache[url]
end

local function runSafe(fileName)
	local fn = getScript(fileName)
	if fn then
		task.spawn(function()
			pcall(fn)
		end)
	end
end

local function isBossRoom()
	local r = latestRoom.Value
	if r == 0 or r == 50 or r == 100 then return true end
	if Workspace:FindFirstChild("SeekMovingNewClone") or Workspace:FindFirstChild("SeekMoving") then
		return true
	end
	return false
end

local function runMemoryCleanup()
	if isBossRoom() then return end

	pcall(function()
		local cur = latestRoom.Value
		for _, room in ipairs(currentRooms:GetChildren()) do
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
			end
		end

		for _, obj in ipairs(Workspace:GetChildren()) do
			if obj:IsA("Sound") and not obj.IsPlaying then
				obj:Destroy()
			elseif obj:IsA("BasePart") and obj.Name == "ripperAnchor" then
				obj:Destroy()
			end
		end

		for _, fx in ipairs(Lighting:GetChildren()) do
			if fx:IsA("ColorCorrectionEffect") and fx.Name == "FrostbiteColorCorrection" and fx.TintColor == Color3.fromRGB(255, 255, 255) then
				fx:Destroy()
			end
		end

		if collectgarbage then
			collectgarbage("collect")
		end
	end)
end

task.spawn(function()
	while true do
		task.wait(180)
		runMemoryCleanup()
	end
end)

latestRoom.Changed:Connect(function(r)
	if r == 51 or r == 70 or r == 85 or (r >= 60 and r % 10 == 0) then
		task.delay(2, runMemoryCleanup)
	end
end)

task.spawn(function()
	local caption = Players.LocalPlayer:WaitForChild("PlayerGui").MainUI.MainFrame.Caption
	caption.TextColor3 = Color3.fromRGB(176, 156, 2)

	task.wait(1)
	require(Players.LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game).caption("Loaded", true)

	latestRoom.Changed:Wait()

	caption.TextColor3 = Color3.fromRGB(255, 0, 0)
	require(Players.LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game).caption("Hardcore Initiated.", true)
	task.wait(5)

	caption.TextColor3 = Color3.fromRGB(255, 115, 115)
	require(Players.LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game).caption("Made by Noonie (Scripter & Modeler) and Ping (Scripter)", true)
	task.wait(5)

	caption.TextColor3 = Color3.fromRGB(164, 255, 156)
	require(Players.LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game).caption("Fix version made by Sunetax (Fix old scripts) and Francisco1692 (got old scripts)", true)
	task.wait(5)

	caption.TextColor3 = Color3.fromRGB(164, 255, 156)
	require(Players.LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game).caption("Merry Christmas!", true)
end)

task.wait(0.1)
runSafe("Sprint.lua")

task.wait(0.1)
runSafe("LightsFromDoorsHardcore.lua")

task.wait(0.1)
runSafe("HardcoreAchievements.lua")

task.wait(0.1)
runSafe("HardcoreChristmasTheme.lua")

task.wait(0.1)
runSafe("HardcoreCleaner.lua")


local function startEntityTimer(fileName, delaySec, waitDoor)
	coroutine.wrap(function()
		getScript(fileName)
		while latestRoom.Value == 0 do
			task.wait(1)
		end
		while true do
			task.wait(delaySec)
			if waitDoor then
				latestRoom.Changed:Wait()
			end
			runSafe(fileName)
		end
	end)()
end

startEntityTimer("Shocker.lua", 53, false)
startEntityTimer("Ripper.lua", 211, true)
startEntityTimer("Cease.lua", 277, false)
startEntityTimer("Frostbite.lua", 337, true)
startEntityTimer("Rebound.lua", 353, true)
startEntityTimer("Deergod.lua", 419, false)
startEntityTimer("Silence.lua", 487, false)
startEntityTimer("A60.lua", 635, false)

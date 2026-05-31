--[[
============================================================
  FABRIK TYCOON - GENERATOR
  Diesen kompletten Code in die COMMAND BAR von Roblox Studio
  einfuegen und ENTER druecken. Danach auf PLAY druecken.

  Erstellt:
   - Riesige Grasflaeche (keine Baseplate)
   - 6 Plots fuer 6 Spieler (automatische Zuweisung)
   - Start mit 100 Geld
   - Laufband kaufen (100 Geld)
   - Kruemel-Haufen: E gedrueckt halten (5s) -> Teile schweben
     & bauen sich (Lego-Stil) -> Reifen faehrt aufs Laufband
   - Inventar-UI mit Verkaufen + coole Animationen
============================================================
]]

local Workspace          = game:GetService("Workspace")
local ReplicatedStorage  = game:GetService("ReplicatedStorage")
local ServerScriptService= game:GetService("ServerScriptService")
local StarterPlayer      = game:GetService("StarterPlayer")
local Lighting           = game:GetService("Lighting")

-- ============ CLEANUP (altes Spiel entfernen) ============
local function purge(parent, name)
	if not parent then return end
	local o = parent:FindFirstChild(name)
	while o do o:Destroy() o = parent:FindFirstChild(name) end
end

purge(Workspace, "FactoryGame")
purge(Workspace, "Baseplate")
purge(Workspace, "SpawnLocation")
purge(ReplicatedStorage, "FactoryRemotes")
purge(ServerScriptService, "FactoryServer")
local sps = StarterPlayer:FindFirstChild("StarterPlayerScripts")
if sps then purge(sps, "FactoryClient") end

-- ============ REMOTES ============
local remotes = Instance.new("Folder")
remotes.Name = "FactoryRemotes"
remotes.Parent = ReplicatedStorage
for _, n in ipairs({"SyncData", "Notify", "SellAll", "SellItem"}) do
	local r = Instance.new("RemoteEvent")
	r.Name = n
	r.Parent = remotes
end

-- ============ LICHT / ATMOSPHAERE (cinematischer Look, kein Neon) ============
pcall(function() Lighting.Technology = Enum.Technology.Future end)
Lighting.Brightness = 2
Lighting.OutdoorAmbient = Color3.fromRGB(108, 118, 132)
Lighting.Ambient = Color3.fromRGB(70, 74, 84)
Lighting.ClockTime = 14.4
Lighting.GeographicLatitude = 18
Lighting.ExposureCompensation = 0.15
Lighting.EnvironmentDiffuseScale = 0.55
Lighting.EnvironmentSpecularScale = 0.85
for _, n in ipairs({"FT_Atmosphere", "FT_Bloom", "FT_Sun", "FT_CC"}) do
	local ex = Lighting:FindFirstChild(n) ; if ex then ex:Destroy() end
end
local atm = Instance.new("Atmosphere")
atm.Name = "FT_Atmosphere" ; atm.Density = 0.3 ; atm.Haze = 1.4 ; atm.Glare = 0.2
atm.Color = Color3.fromRGB(199, 209, 224) ; atm.Decay = Color3.fromRGB(106, 112, 125) ; atm.Parent = Lighting
local bloom = Instance.new("BloomEffect")
bloom.Name = "FT_Bloom" ; bloom.Intensity = 0.35 ; bloom.Size = 24 ; bloom.Threshold = 1.5 ; bloom.Parent = Lighting
local sun = Instance.new("SunRaysEffect")
sun.Name = "FT_Sun" ; sun.Intensity = 0.1 ; sun.Spread = 0.6 ; sun.Parent = Lighting
local cc = Instance.new("ColorCorrectionEffect")
cc.Name = "FT_CC" ; cc.Brightness = 0.02 ; cc.Contrast = 0.08 ; cc.Saturation = 0.12
cc.TintColor = Color3.fromRGB(255, 252, 246) ; cc.Parent = Lighting
local clouds = Workspace.Terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds")
clouds.Cover = 0.55 ; clouds.Density = 0.5 ; clouds.Color = Color3.fromRGB(245, 248, 255) ; clouds.Parent = Workspace.Terrain

-- ============ MAP ============
local gameFolder = Instance.new("Folder")
gameFolder.Name = "FactoryGame"
gameFolder.Parent = Workspace

local grass = Instance.new("Part")
grass.Name = "Grass"
grass.Size = Vector3.new(1200, 8, 800)
grass.Position = Vector3.new(0, -4, 0)
grass.Anchored = true
grass.Material = Enum.Material.Grass
grass.Color = Color3.fromRGB(86, 140, 64)
grass.TopSurface = Enum.SurfaceType.Smooth
grass.Parent = gameFolder

local spawnLoc = Instance.new("SpawnLocation")
spawnLoc.Name = "CenterSpawn"
spawnLoc.Size = Vector3.new(12, 1, 12)
spawnLoc.Position = Vector3.new(0, 1, 0)
spawnLoc.Anchored = true
spawnLoc.Neutral = true
spawnLoc.Duration = 0
spawnLoc.Transparency = 1
spawnLoc.CanCollide = false
spawnLoc.Parent = gameFolder

local plotsFolder = Instance.new("Folder")
plotsFolder.Name = "Plots"
plotsFolder.Parent = gameFolder

local centers = {
	Vector3.new(-120, 0, -60), Vector3.new(0, 0, -60), Vector3.new(120, 0, -60),
	Vector3.new(-120, 0,  60), Vector3.new(0, 0,  60), Vector3.new(120, 0,  60),
}
local accents = {
	Color3.fromRGB(255, 120, 120), Color3.fromRGB(120, 200, 255), Color3.fromRGB(130, 240, 150),
	Color3.fromRGB(255, 210, 110), Color3.fromRGB(200, 140, 255), Color3.fromRGB(120, 255, 230),
}

local function makePlot(i, c, accent)
	local plot = Instance.new("Model")
	plot.Name = "Plot" .. i
	plot.Parent = plotsFolder
	plot:SetAttribute("OwnerUserId", 0)
	plot:SetAttribute("HasConveyor", false)

	local border = Instance.new("Part")
	border.Name = "Border"
	border.Anchored = true
	border.Size = Vector3.new(104, 2, 104)
	border.Position = c + Vector3.new(0, 0.4, 0)
	border.Material = Enum.Material.Neon
	border.Color = accent
	border.TopSurface = Enum.SurfaceType.Smooth
	border.Parent = plot

	local floor = Instance.new("Part")
	floor.Name = "Floor"
	floor.Anchored = true
	floor.Size = Vector3.new(100, 1, 100)
	floor.Position = c + Vector3.new(0, 0.5, 0)
	floor.Material = Enum.Material.WoodPlanks
	floor.Color = Color3.fromRGB(64, 54, 44)
	floor.TopSurface = Enum.SurfaceType.Smooth
	floor.Parent = plot
	plot.PrimaryPart = floor

	local sp = Instance.new("Part")
	sp.Name = "Spawn"
	sp.Anchored = true
	sp.CanCollide = false
	sp.Transparency = 1
	sp.Size = Vector3.new(4, 1, 4)
	sp.Position = c + Vector3.new(-32, 1.5, -32)
	sp.Parent = plot

	-- Schild
	local pole = Instance.new("Part")
	pole.Name = "Sign"
	pole.Anchored = true
	pole.Size = Vector3.new(2, 16, 2)
	pole.Position = c + Vector3.new(0, 8.5, -46)
	pole.Material = Enum.Material.Metal
	pole.Color = Color3.fromRGB(50, 50, 60)
	pole.Parent = plot
	local bb = Instance.new("BillboardGui")
	bb.Name = "Info"
	bb.Adornee = pole
	bb.Size = UDim2.new(0, 230, 0, 80)
	bb.StudsOffset = Vector3.new(0, 10, 0)
	bb.AlwaysOnTop = true
	bb.Parent = pole
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, 0, 1, 0)
	frame.BackgroundColor3 = Color3.fromRGB(24, 26, 36)
	frame.BackgroundTransparency = 0.1
	frame.Parent = bb
	local uic = Instance.new("UICorner") uic.CornerRadius = UDim.new(0, 12) uic.Parent = frame
	local us = Instance.new("UIStroke") us.Color = accent us.Thickness = 2 us.Parent = frame
	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Size = UDim2.new(1, 0, 0.5, 0)
	title.Text = "PLOT " .. i
	title.Font = Enum.Font.GothamBlack
	title.TextColor3 = accent
	title.TextScaled = true
	title.Parent = frame
	local owner = Instance.new("TextLabel")
	owner.Name = "Owner"
	owner.BackgroundTransparency = 1
	owner.Position = UDim2.new(0, 0, 0.5, 0)
	owner.Size = UDim2.new(1, 0, 0.5, 0)
	owner.Text = "Frei"
	owner.Font = Enum.Font.Gotham
	owner.TextColor3 = Color3.fromRGB(220, 220, 230)
	owner.TextScaled = true
	owner.Parent = frame

	-- Shop
	local shop = Instance.new("Part")
	shop.Name = "ShopPart"
	shop.Anchored = true
	shop.Size = Vector3.new(8, 6, 8)
	shop.Position = c + Vector3.new(-30, 3, 30)
	shop.Material = Enum.Material.Neon
	shop.Color = Color3.fromRGB(120, 170, 255)
	shop.Parent = plot
	local shopBB = Instance.new("BillboardGui")
	shopBB.Adornee = shop ; shopBB.Size = UDim2.new(0, 120, 0, 40)
	shopBB.StudsOffset = Vector3.new(0, 5, 0) ; shopBB.AlwaysOnTop = true ; shopBB.Parent = shop
	local shopLbl = Instance.new("TextLabel")
	shopLbl.BackgroundTransparency = 1 ; shopLbl.Size = UDim2.new(1, 0, 1, 0)
	shopLbl.Text = "SHOP" ; shopLbl.Font = Enum.Font.GothamBlack
	shopLbl.TextColor3 = Color3.fromRGB(255, 255, 255) ; shopLbl.TextScaled = true ; shopLbl.Parent = shopBB
	local buyPrompt = Instance.new("ProximityPrompt")
	buyPrompt.Name = "BuyConveyor"
	buyPrompt.ActionText = "Laufband kaufen"
	buyPrompt.ObjectText = "Shop - 100 Geld"
	buyPrompt.KeyboardKeyCode = Enum.KeyCode.E
	buyPrompt.HoldDuration = 0
	buyPrompt.MaxActivationDistance = 14
	buyPrompt.RequiresLineOfSight = false
	buyPrompt.Parent = shop

	-- Kruemel-Haufen
	local pile = Instance.new("Part")
	pile.Name = "KruemelPile"
	pile.Anchored = true
	pile.Size = Vector3.new(8, 3, 8)
	pile.Position = c + Vector3.new(20, 2, 34)
	pile.Material = Enum.Material.Slate
	pile.Color = Color3.fromRGB(74, 66, 58)
	pile.Parent = plot
	for _ = 1, 12 do
		local cr = Instance.new("Part")
		cr.Anchored = true ; cr.CanCollide = false
		local s = math.random(8, 18) / 10
		cr.Size = Vector3.new(s, s, s)
		cr.Position = pile.Position + Vector3.new(math.random(-32, 32) / 10, 1.8 + math.random(0, 14) / 10, math.random(-32, 32) / 10)
		cr.Color = Color3.fromRGB(58, 52, 46)
		cr.Material = Enum.Material.Slate
		cr.Parent = pile
	end
	local buildPrompt = Instance.new("ProximityPrompt")
	buildPrompt.Name = "Build"
	buildPrompt.ActionText = "Reifen bauen"
	buildPrompt.ObjectText = "Kruemel (E halten)"
	buildPrompt.KeyboardKeyCode = Enum.KeyCode.E
	buildPrompt.HoldDuration = 5
	buildPrompt.MaxActivationDistance = 14
	buildPrompt.RequiresLineOfSight = false
	buildPrompt.Enabled = false
	buildPrompt.Parent = pile

	-- Laufband (versteckt bis gekauft)
	local conv = Instance.new("Model")
	conv.Name = "Conveyor"
	conv.Parent = plot

	local belt = Instance.new("Part")
	belt.Name = "Belt" ; belt.Anchored = true
	belt.Size = Vector3.new(10, 1, 54)
	belt.Position = c + Vector3.new(20, 4, 5)
	belt.Material = Enum.Material.DiamondPlate
	belt.Color = Color3.fromRGB(45, 48, 60)
	belt.Transparency = 1
	belt:SetAttribute("VisTransparency", 0)
	belt.Parent = conv

	local strip = Instance.new("Part")
	strip.Name = "Strip" ; strip.Anchored = true ; strip.CanCollide = false
	strip.Size = Vector3.new(6, 1.1, 54)
	strip.Position = belt.Position + Vector3.new(0, 0.1, 0)
	strip.Material = Enum.Material.Neon
	strip.Color = accent
	strip.Transparency = 1
	strip:SetAttribute("VisTransparency", 0.25)
	strip.Parent = conv

	for _, off in ipairs({-22, 22}) do
		local leg = Instance.new("Part")
		leg.Name = "Leg" ; leg.Anchored = true
		leg.Size = Vector3.new(3, 7, 3)
		leg.Position = c + Vector3.new(20, 1.5, 5 + off)
		leg.Material = Enum.Material.Metal
		leg.Color = Color3.fromRGB(35, 38, 48)
		leg.Transparency = 1
		leg:SetAttribute("VisTransparency", 0)
		leg.Parent = conv
	end

	local bin = Instance.new("Part")
	bin.Name = "Collector" ; bin.Anchored = true
	bin.Size = Vector3.new(12, 8, 12)
	bin.Position = c + Vector3.new(20, 4, -32)
	bin.Material = Enum.Material.Metal
	bin.Color = Color3.fromRGB(60, 64, 80)
	bin.Transparency = 1
	bin:SetAttribute("VisTransparency", 0.05)
	bin.Parent = conv

	local sMark = Instance.new("Part")
	sMark.Name = "BeltStart" ; sMark.Anchored = true ; sMark.CanCollide = false
	sMark.Transparency = 1 ; sMark.Size = Vector3.new(1, 1, 1)
	sMark.Position = belt.Position + Vector3.new(0, 2.5, 24)
	sMark.Parent = conv

	local eMark = Instance.new("Part")
	eMark.Name = "BeltEnd" ; eMark.Anchored = true ; eMark.CanCollide = false
	eMark.Transparency = 1 ; eMark.Size = Vector3.new(1, 1, 1)
	eMark.Position = belt.Position + Vector3.new(0, 2.5, -22)
	eMark.Parent = conv
end

for i = 1, 6 do
	makePlot(i, centers[i], accents[i])
end

-- ============ SERVER SCRIPT ============
local serverScript = Instance.new("Script")
serverScript.Name = "FactoryServer"
serverScript.Parent = ServerScriptService
serverScript.Source = [==[
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local Workspace = game:GetService("Workspace")

local remotes  = ReplicatedStorage:WaitForChild("FactoryRemotes")
local SyncData = remotes:WaitForChild("SyncData")
local Notify   = remotes:WaitForChild("Notify")
local SellAll  = remotes:WaitForChild("SellAll")
local SellItem = remotes:WaitForChild("SellItem")

local CONVEYOR_COST = 100
local START_MONEY   = 100
local ITEM_NAME     = "Dreckiger Reifen"
local ITEM_VALUES   = { ["Dreckiger Reifen"] = 25 }

local plotsFolder = Workspace:WaitForChild("FactoryGame"):WaitForChild("Plots")
local inventories = {}

local function getPlotByOwner(userId)
	for _, plot in ipairs(plotsFolder:GetChildren()) do
		if plot:GetAttribute("OwnerUserId") == userId then return plot end
	end
end

local function getFreePlot()
	for _, plot in ipairs(plotsFolder:GetChildren()) do
		if plot:GetAttribute("OwnerUserId") == 0 then return plot end
	end
end

local function setSign(plot, text)
	local sign = plot:FindFirstChild("Sign")
	if sign then
		local owner = sign:FindFirstChild("Owner", true)
		if owner then owner.Text = text end
	end
end

local function getMoney(player)
	local ls = player:FindFirstChild("leaderstats")
	if ls and ls:FindFirstChild("Geld") then return ls.Geld.Value end
	return 0
end

local function addMoney(player, amount)
	local ls = player:FindFirstChild("leaderstats")
	if ls and ls:FindFirstChild("Geld") then ls.Geld.Value = ls.Geld.Value + amount end
end

local function syncPlayer(player)
	SyncData:FireClient(player, getMoney(player), inventories[player.UserId] or {})
end

local function addItem(player, itemName, amount)
	local inv = inventories[player.UserId]
	if not inv then inv = {} ; inventories[player.UserId] = inv end
	inv[itemName] = (inv[itemName] or 0) + amount
	syncPlayer(player)
end

local function sellInventory(player, onlyName)
	local inv = inventories[player.UserId]
	if not inv then return end
	local total = 0
	for name, count in pairs(inv) do
		if (not onlyName) or name == onlyName then
			local v = ITEM_VALUES[name] or 0
			total = total + count * v
			inv[name] = 0
		end
	end
	if total > 0 then
		addMoney(player, total)
		Notify:FireClient(player, "+" .. total .. " Geld", "good")
	end
	syncPlayer(player)
end

local function makeTire()
	local p = Instance.new("Part")
	p.Name = "Reifen"
	p.Shape = Enum.PartType.Cylinder
	p.Size = Vector3.new(2, 6, 6)
	p.Color = Color3.fromRGB(38, 34, 30)
	p.Material = Enum.Material.Pebble
	p.Anchored = true
	p.CanCollide = false
	local rim = Instance.new("Part")
	rim.Name = "Rim" ; rim.Shape = Enum.PartType.Cylinder
	rim.Size = Vector3.new(2.2, 2.6, 2.6)
	rim.Color = Color3.fromRGB(90, 88, 84)
	rim.Material = Enum.Material.Metal
	rim.Anchored = true ; rim.CanCollide = false
	rim.Parent = p
	local weld = Instance.new("Weld")
	weld.Part0 = p ; weld.Part1 = rim
	weld.C0 = CFrame.new(0, 0, 0)
	weld.Parent = p
	return p
end

local function produce(plot, player)
	if not plot:GetAttribute("HasConveyor") then
		Notify:FireClient(player, "Du brauchst zuerst ein Laufband!", "bad")
		return
	end
	local conv = plot:FindFirstChild("Conveyor")
	if not conv then return end
	local startP = conv:FindFirstChild("BeltStart")
	local endP = conv:FindFirstChild("BeltEnd")
	if not (startP and endP) then return end

	local tire = makeTire()
	tire.CFrame = startP.CFrame
	tire.Parent = conv
	local rim = tire:FindFirstChild("Rim")
	if rim then rim.CFrame = tire.CFrame end

	local info = TweenInfo.new(2.2, Enum.EasingStyle.Linear)
	local goal = { CFrame = CFrame.new(endP.Position) }
	local tw = TweenService:Create(tire, info, goal)
	if rim then TweenService:Create(rim, info, { CFrame = CFrame.new(endP.Position) }):Play() end
	tw.Completed:Connect(function()
		addItem(player, ITEM_NAME, 1)
		Notify:FireClient(player, "+1 " .. ITEM_NAME, "good")
		local drop = TweenService:Create(tire, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { CFrame = tire.CFrame * CFrame.new(0, -8, 0), Transparency = 1 })
		drop.Completed:Connect(function() tire:Destroy() end)
		drop:Play()
	end)
	tw:Play()
end

local function setConveyorVisible(plot, visible, animate)
	local conv = plot:FindFirstChild("Conveyor")
	if not conv then return end
	for _, part in ipairs(conv:GetChildren()) do
		if part:IsA("BasePart") and part.Name ~= "BeltStart" and part.Name ~= "BeltEnd" then
			local target = visible and (part:GetAttribute("VisTransparency") or 0) or 1
			if animate then
				TweenService:Create(part, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Transparency = target }):Play()
			else
				part.Transparency = target
			end
		end
	end
end

local function setPrompts(plot, hasConveyor)
	local shop = plot:FindFirstChild("ShopPart")
	if shop then local pr = shop:FindFirstChildWhichIsA("ProximityPrompt") if pr then pr.Enabled = not hasConveyor end end
	local pile = plot:FindFirstChild("KruemelPile")
	if pile then local pr = pile:FindFirstChildWhichIsA("ProximityPrompt") if pr then pr.Enabled = hasConveyor end end
end

local function buyConveyor(plot, player)
	if plot:GetAttribute("HasConveyor") then return end
	if getMoney(player) < CONVEYOR_COST then
		Notify:FireClient(player, "Nicht genug Geld! (100 noetig)", "bad")
		return
	end
	addMoney(player, -CONVEYOR_COST)
	plot:SetAttribute("HasConveyor", true)
	setConveyorVisible(plot, true, true)
	setPrompts(plot, true)
	Notify:FireClient(player, "Laufband gekauft! Halte E am Kruemel-Haufen.", "good")
	syncPlayer(player)
end

ProximityPromptService.PromptTriggered:Connect(function(prompt, player)
	local plot = prompt:FindFirstAncestorWhichIsA("Model")
	if not plot or plot.Parent ~= plotsFolder then return end
	if plot:GetAttribute("OwnerUserId") ~= player.UserId then
		Notify:FireClient(player, "Das ist nicht dein Plot!", "bad")
		return
	end
	if prompt.Name == "BuyConveyor" then
		buyConveyor(plot, player)
	elseif prompt.Name == "Build" then
		produce(plot, player)
	end
end)

local function onCharacter(player, char)
	local hrp = char:WaitForChild("HumanoidRootPart")
	local plot = getPlotByOwner(player.UserId)
	if plot then
		local sp = plot:FindFirstChild("Spawn")
		if sp then
			task.wait(0.15)
			hrp.CFrame = sp.CFrame + Vector3.new(0, 4, 0)
		end
	end
end

local function onPlayerAdded(player)
	local ls = Instance.new("Folder") ls.Name = "leaderstats" ls.Parent = player
	local money = Instance.new("IntValue") money.Name = "Geld" money.Value = START_MONEY money.Parent = ls
	inventories[player.UserId] = {}
	money.Changed:Connect(function() syncPlayer(player) end)

	local plot = getFreePlot()
	if plot then
		plot:SetAttribute("OwnerUserId", player.UserId)
		plot:SetAttribute("HasConveyor", false)
		setConveyorVisible(plot, false, false)
		setPrompts(plot, false)
		setSign(plot, player.Name)
	else
		Notify:FireClient(player, "Alle 6 Plots sind belegt!", "bad")
	end

	player.CharacterAdded:Connect(function(char) onCharacter(player, char) end)
	if player.Character then task.spawn(onCharacter, player, player.Character) end

	task.wait(1)
	syncPlayer(player)
	if plot then
		Notify:FireClient(player, "Willkommen! Kaufe ein Laufband (100 Geld).", "info")
	end
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, pl in ipairs(Players:GetPlayers()) do task.spawn(onPlayerAdded, pl) end

Players.PlayerRemoving:Connect(function(player)
	local plot = getPlotByOwner(player.UserId)
	if plot then
		plot:SetAttribute("OwnerUserId", 0)
		plot:SetAttribute("HasConveyor", false)
		setSign(plot, "Frei")
		setConveyorVisible(plot, false, false)
		setPrompts(plot, false)
	end
	inventories[player.UserId] = nil
end)

SellAll.OnServerEvent:Connect(function(player) sellInventory(player, nil) end)
SellItem.OnServerEvent:Connect(function(player, name)
	if type(name) == "string" then sellInventory(player, name) end
end)
]==]

-- ============ CLIENT (LocalScript) ============
local clientScript = Instance.new("LocalScript")
clientScript.Name = "FactoryClient"
clientScript.Parent = sps or StarterPlayer:WaitForChild("StarterPlayerScripts")
clientScript.Source = [==[
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local ProximityPromptService = game:GetService("ProximityPromptService")

local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")

local remotes  = ReplicatedStorage:WaitForChild("FactoryRemotes")
local SyncData = remotes:WaitForChild("SyncData")
local Notify   = remotes:WaitForChild("Notify")
local SellAll  = remotes:WaitForChild("SellAll")
local SellItem = remotes:WaitForChild("SellItem")

local ITEM_VALUE = 25
local currentInv = {}

local function create(class, props)
	local inst = Instance.new(class)
	for k, v in pairs(props) do
		if k ~= "Parent" then inst[k] = v end
	end
	if props.Parent then inst.Parent = props.Parent end
	return inst
end

local screen = create("ScreenGui", {
	Name = "FactoryGui", ResetOnSpawn = false, IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = pg,
})

-- ===== Geld-Anzeige =====
local moneyFrame = create("Frame", {
	Name = "MoneyFrame", Parent = screen,
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 14),
	Size = UDim2.new(0, 230, 0, 58), BackgroundColor3 = Color3.fromRGB(28, 30, 42), BorderSizePixel = 0,
})
create("UICorner", { CornerRadius = UDim.new(0, 16), Parent = moneyFrame })
create("UIGradient", { Parent = moneyFrame, Rotation = 90,
	Color = ColorSequence.new(Color3.fromRGB(40, 44, 60), Color3.fromRGB(22, 24, 34)) })
create("UIStroke", { Parent = moneyFrame, Color = Color3.fromRGB(255, 205, 80), Thickness = 2, Transparency = 0.15 })
local coin = create("Frame", { Parent = moneyFrame, Size = UDim2.new(0, 36, 0, 36),
	Position = UDim2.new(0, 12, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = Color3.fromRGB(255, 205, 80) })
create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = coin })
create("UIStroke", { Parent = coin, Color = Color3.fromRGB(210, 150, 30), Thickness = 2 })
create("TextLabel", { Parent = coin, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0),
	Text = "$", Font = Enum.Font.GothamBlack, TextColor3 = Color3.fromRGB(120, 80, 20), TextScaled = true })
local moneyLabel = create("TextLabel", {
	Name = "Amount", Parent = moneyFrame, BackgroundTransparency = 1,
	Position = UDim2.new(0, 58, 0, 0), Size = UDim2.new(1, -68, 1, 0),
	Text = "100", Font = Enum.Font.GothamBlack, TextColor3 = Color3.fromRGB(255, 255, 255),
	TextXAlignment = Enum.TextXAlignment.Left, TextScaled = true,
})
create("UITextSizeConstraint", { Parent = moneyLabel, MaxTextSize = 30 })

local displayedMoney = 0
local moneyToken = 0
local function setMoney(value)
	if value == displayedMoney then return end
	moneyToken = moneyToken + 1
	local myToken = moneyToken
	local startV = displayedMoney
	local diff = value - startV
	local t0 = tick()
	local dur = 0.45
	TweenService:Create(moneyFrame, TweenInfo.new(0.1), { Size = UDim2.new(0, 244, 0, 62) }):Play()
	task.delay(0.1, function()
		TweenService:Create(moneyFrame, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.new(0, 230, 0, 58) }):Play()
	end)
	task.spawn(function()
		while myToken == moneyToken do
			local a = math.min((tick() - t0) / dur, 1)
			moneyLabel.Text = tostring(math.floor(startV + diff * a + 0.5))
			if a >= 1 then break end
			RunService.RenderStepped:Wait()
		end
		if myToken == moneyToken then displayedMoney = value end
	end)
end

-- ===== Inventar Button =====
local invBtn = create("TextButton", {
	Name = "InvButton", Parent = screen, Text = "Inventar", AutoButtonColor = false,
	AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -18, 1, -18),
	Size = UDim2.new(0, 152, 0, 52), BackgroundColor3 = Color3.fromRGB(80, 200, 120),
	Font = Enum.Font.GothamBold, TextColor3 = Color3.fromRGB(12, 28, 16), TextSize = 20,
})
create("UICorner", { CornerRadius = UDim.new(0, 14), Parent = invBtn })
create("UIStroke", { Parent = invBtn, Color = Color3.fromRGB(40, 120, 70), Thickness = 2 })
invBtn.MouseEnter:Connect(function() TweenService:Create(invBtn, TweenInfo.new(0.15), { Size = UDim2.new(0, 162, 0, 56) }):Play() end)
invBtn.MouseLeave:Connect(function() TweenService:Create(invBtn, TweenInfo.new(0.15), { Size = UDim2.new(0, 152, 0, 52) }):Play() end)

-- ===== Inventar Panel =====
local panel = create("Frame", {
	Name = "InvPanel", Parent = screen, Visible = false,
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
	Size = UDim2.new(0, 470, 0, 430), BackgroundColor3 = Color3.fromRGB(24, 26, 36), BorderSizePixel = 0,
})
create("UICorner", { CornerRadius = UDim.new(0, 18), Parent = panel })
create("UIStroke", { Parent = panel, Color = Color3.fromRGB(80, 200, 120), Thickness = 2, Transparency = 0.3 })

local header = create("Frame", { Parent = panel, Size = UDim2.new(1, 0, 0, 56),
	BackgroundColor3 = Color3.fromRGB(30, 33, 46), BorderSizePixel = 0 })
create("UICorner", { CornerRadius = UDim.new(0, 18), Parent = header })
create("TextLabel", { Parent = header, BackgroundTransparency = 1, Position = UDim2.new(0, 20, 0, 0),
	Size = UDim2.new(1, -80, 1, 0), Text = "INVENTAR", Font = Enum.Font.GothamBlack,
	TextColor3 = Color3.fromRGB(255, 255, 255), TextXAlignment = Enum.TextXAlignment.Left, TextSize = 24 })
local closeBtn = create("TextButton", { Parent = header, Text = "X", AutoButtonColor = false,
	AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.new(0, 38, 0, 38),
	BackgroundColor3 = Color3.fromRGB(220, 80, 80), Font = Enum.Font.GothamBold,
	TextColor3 = Color3.fromRGB(255, 255, 255), TextSize = 20 })
create("UICorner", { CornerRadius = UDim.new(0, 10), Parent = closeBtn })

local list = create("ScrollingFrame", { Parent = panel, Position = UDim2.new(0, 12, 0, 68),
	Size = UDim2.new(1, -24, 1, -142), BackgroundTransparency = 1, BorderSizePixel = 0,
	ScrollBarThickness = 6, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y })
create("UIListLayout", { Parent = list, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder })

local footer = create("Frame", { Parent = panel, AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -12), Size = UDim2.new(1, -24, 0, 56), BackgroundTransparency = 1 })
local totalLabel = create("TextLabel", { Parent = footer, BackgroundTransparency = 1,
	Size = UDim2.new(0.5, 0, 1, 0), Text = "Gesamtwert: 0", Font = Enum.Font.GothamBold,
	TextColor3 = Color3.fromRGB(255, 205, 80), TextXAlignment = Enum.TextXAlignment.Left, TextSize = 18 })
local sellAllBtn = create("TextButton", { Parent = footer, AutoButtonColor = false,
	AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.new(0, 180, 0, 46),
	Text = "Alles verkaufen", BackgroundColor3 = Color3.fromRGB(255, 180, 60), Font = Enum.Font.GothamBold,
	TextColor3 = Color3.fromRGB(40, 25, 0), TextSize = 18 })
create("UICorner", { CornerRadius = UDim.new(0, 12), Parent = sellAllBtn })
sellAllBtn.MouseEnter:Connect(function() TweenService:Create(sellAllBtn, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(255, 200, 90) }):Play() end)
sellAllBtn.MouseLeave:Connect(function() TweenService:Create(sellAllBtn, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(255, 180, 60) }):Play() end)

local function clearList()
	for _, c in ipairs(list:GetChildren()) do
		if c:IsA("GuiObject") then c:Destroy() end
	end
end

local function makeRow(name, count, order)
	local row = create("Frame", { Parent = list, Size = UDim2.new(1, 0, 0, 66),
		BackgroundColor3 = Color3.fromRGB(32, 35, 48), BorderSizePixel = 0, LayoutOrder = order })
	create("UICorner", { CornerRadius = UDim.new(0, 12), Parent = row })
	local icon = create("Frame", { Parent = row, Size = UDim2.new(0, 50, 0, 50),
		Position = UDim2.new(0, 8, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = Color3.fromRGB(42, 38, 33) })
	create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = icon })
	create("UIStroke", { Parent = icon, Color = Color3.fromRGB(18, 16, 14), Thickness = 4 })
	local hole = create("Frame", { Parent = icon, Size = UDim2.new(0, 18, 0, 18),
		Position = UDim2.new(0.5, 0, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(24, 26, 36) })
	create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = hole })
	create("TextLabel", { Parent = row, BackgroundTransparency = 1, Position = UDim2.new(0, 68, 0, 9),
		Size = UDim2.new(0.55, 0, 0, 24), Text = name, Font = Enum.Font.GothamBold,
		TextColor3 = Color3.fromRGB(255, 255, 255), TextXAlignment = Enum.TextXAlignment.Left, TextSize = 16 })
	create("TextLabel", { Parent = row, BackgroundTransparency = 1, Position = UDim2.new(0, 68, 0, 34),
		Size = UDim2.new(0.55, 0, 0, 20), Text = "Anzahl: " .. count .. "   Wert: " .. (count * ITEM_VALUE),
		Font = Enum.Font.Gotham, TextColor3 = Color3.fromRGB(160, 165, 180), TextXAlignment = Enum.TextXAlignment.Left, TextSize = 13 })
	local sb = create("TextButton", { Parent = row, AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.new(0, 92, 0, 42), Text = "Verkaufen",
		BackgroundColor3 = Color3.fromRGB(80, 200, 120), Font = Enum.Font.GothamBold,
		TextColor3 = Color3.fromRGB(12, 28, 16), TextSize = 14 })
	create("UICorner", { CornerRadius = UDim.new(0, 10), Parent = sb })
	sb.MouseEnter:Connect(function() TweenService:Create(sb, TweenInfo.new(0.12), { Size = UDim2.new(0, 98, 0, 44) }):Play() end)
	sb.MouseLeave:Connect(function() TweenService:Create(sb, TweenInfo.new(0.12), { Size = UDim2.new(0, 92, 0, 42) }):Play() end)
	sb.Activated:Connect(function() SellItem:FireServer(name) end)
end

local function renderInventory()
	clearList()
	local any, total, order = false, 0, 0
	for name, count in pairs(currentInv) do
		if count and count > 0 then
			any = true ; order = order + 1
			total = total + count * ITEM_VALUE
			makeRow(name, count, order)
		end
	end
	if not any then
		create("TextLabel", { Parent = list, Size = UDim2.new(1, 0, 0, 90), BackgroundTransparency = 1,
			Text = "Noch keine Items.\nBaue Reifen am Kruemel-Haufen\n(E gedrueckt halten)!",
			Font = Enum.Font.Gotham, TextColor3 = Color3.fromRGB(150, 150, 160), TextSize = 15 })
	end
	totalLabel.Text = "Gesamtwert: " .. total
end

local panelOpen = false
local function openPanel()
	panelOpen = true
	panel.Visible = true
	panel.Size = UDim2.new(0, 0, 0, 0)
	renderInventory()
	TweenService:Create(panel, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.new(0, 470, 0, 430) }):Play()
end
local function closePanel()
	panelOpen = false
	local t = TweenService:Create(panel, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Size = UDim2.new(0, 0, 0, 0) })
	t.Completed:Connect(function() if not panelOpen then panel.Visible = false end end)
	t:Play()
end
invBtn.Activated:Connect(function() if panelOpen then closePanel() else openPanel() end end)
closeBtn.Activated:Connect(closePanel)
sellAllBtn.Activated:Connect(function() SellAll:FireServer() end)

-- ===== Toasts =====
local toastHolder = create("Frame", { Parent = screen, AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 84), Size = UDim2.new(0, 400, 0, 300), BackgroundTransparency = 1 })
create("UIListLayout", { Parent = toastHolder, Padding = UDim.new(0, 8),
	HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Top,
	SortOrder = Enum.SortOrder.LayoutOrder })
local toastOrder = 0
local function toast(msg, kind)
	toastOrder = toastOrder + 1
	local color = Color3.fromRGB(80, 200, 120)
	if kind == "bad" then color = Color3.fromRGB(220, 90, 90)
	elseif kind == "info" then color = Color3.fromRGB(120, 170, 255) end
	local t = create("Frame", { Parent = toastHolder, Size = UDim2.new(0, 60, 0, 42),
		AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Color3.fromRGB(28, 30, 42),
		BorderSizePixel = 0, LayoutOrder = toastOrder })
	create("UICorner", { CornerRadius = UDim.new(0, 10), Parent = t })
	create("UIStroke", { Parent = t, Color = color, Thickness = 2 })
	create("UIPadding", { Parent = t, PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16) })
	local lbl = create("TextLabel", { Parent = t, BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 1, 0), Text = msg, Font = Enum.Font.GothamBold,
		TextColor3 = Color3.fromRGB(255, 255, 255), TextSize = 15 })
	t.BackgroundTransparency = 1 ; lbl.TextTransparency = 1
	TweenService:Create(t, TweenInfo.new(0.2), { BackgroundTransparency = 0 }):Play()
	TweenService:Create(lbl, TweenInfo.new(0.2), { TextTransparency = 0 }):Play()
	task.delay(2.6, function()
		TweenService:Create(lbl, TweenInfo.new(0.4), { TextTransparency = 1 }):Play()
		local ft = TweenService:Create(t, TweenInfo.new(0.4), { BackgroundTransparency = 1 })
		ft.Completed:Connect(function() t:Destroy() end)
		ft:Play()
	end)
end

-- ===== Lego-Bau-Animation (kosmetisch beim E-Halten) =====
local activeBuild = nil
local function startAssembly(prompt)
	local pile = prompt.Parent
	if not pile or not pile:IsA("BasePart") then return end
	if activeBuild then return end
	local base = pile.Position + Vector3.new(0, 7, 0)
	local pieces = {}
	local n = 9
	for i = 1, n do
		local pc = Instance.new("Part")
		pc.Size = Vector3.new(1.2, 1.2, 1.2)
		pc.Material = Enum.Material.SmoothPlastic
		pc.Color = Color3.fromRGB(70, 64, 58)
		pc.Anchored = true ; pc.CanCollide = false ; pc.CanQuery = false
		pc.Transparency = 0.1
		local ang = (i / n) * math.pi * 2
		pc.CFrame = CFrame.new(base + Vector3.new(math.cos(ang) * 11, math.random(-30, 70) / 10, math.sin(ang) * 11))
		pc.Parent = workspace
		pieces[i] = pc
		local tAng = (i / n) * math.pi * 2
		local target = base + Vector3.new(math.cos(tAng) * 2.6, 0, math.sin(tAng) * 2.6)
		TweenService:Create(pc, TweenInfo.new(4.6, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
			CFrame = CFrame.new(target) * CFrame.Angles(0, tAng, math.rad(90)),
			Color = Color3.fromRGB(36, 32, 28),
		}):Play()
	end
	activeBuild = pieces
end
local function stopAssembly()
	local pieces = activeBuild
	if not pieces then return end
	activeBuild = nil
	for _, pc in ipairs(pieces) do
		if pc and pc.Parent then
			local tw = TweenService:Create(pc, TweenInfo.new(0.25), { Transparency = 1, Size = Vector3.new(0.1, 0.1, 0.1) })
			tw.Completed:Connect(function() pc:Destroy() end)
			tw:Play()
		end
	end
end

ProximityPromptService.PromptButtonHoldBegan:Connect(function(prompt)
	if prompt.Name == "Build" then startAssembly(prompt) end
end)
ProximityPromptService.PromptButtonHoldEnded:Connect(function(prompt)
	if prompt.Name == "Build" then stopAssembly() end
end)
ProximityPromptService.PromptTriggered:Connect(function(prompt)
	if prompt.Name == "Build" then stopAssembly() end
end)

-- ===== Remote Empfang =====
SyncData.OnClientEvent:Connect(function(money, inv)
	currentInv = inv or {}
	setMoney(money)
	if panelOpen then renderInventory() end
end)
Notify.OnClientEvent:Connect(function(msg, kind) toast(msg, kind) end)
]==]

print("[Fabrik Tycoon] Spiel erstellt! Druecke jetzt auf PLAY.")

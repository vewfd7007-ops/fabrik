--[[
============================================================
  FABRIK TYCOON - GENERATOR
  Diesen kompletten Code in die COMMAND BAR von Roblox Studio
  einfuegen und ENTER druecken. Danach auf PLAY druecken.

  Erstellt:
   - Riesige Grasflaeche (keine Baseplate), cinematischer Look
   - 6 Plots fuer 6 Spieler (automatische Zuweisung) - OHNE Neon
   - Start mit 100 Geld
   - Laufband kaufen (100 Geld) - Reifen liegt korrekt OBEN auf
     dem Band und rollt physikalisch richtig
   - Kruemel-Haufen: E gedrueckt halten -> Reifen wird gebaut
   - AUTO-MASCHINE kaufen (200 Geld): steht am Anfang vom Laufband
     und baut Reifen automatisch (mit Dampf/Funken-Animation)
   - WASCHANLAGE kaufen (500 Geld): in der Mitte vom Laufband.
     Der Reifen faehrt hindurch, wird mit Wasser & Buersten
     gewaschen -> sauberer Reifen, mehr Geld!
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
Lighting.Brightness = 2.2
Lighting.OutdoorAmbient = Color3.fromRGB(112, 122, 138)
Lighting.Ambient = Color3.fromRGB(74, 78, 90)
Lighting.ClockTime = 15.1
Lighting.GeographicLatitude = 20
Lighting.ExposureCompensation = 0.18
Lighting.EnvironmentDiffuseScale = 0.6
Lighting.EnvironmentSpecularScale = 0.9
for _, n in ipairs({"FT_Atmosphere", "FT_Bloom", "FT_Sun", "FT_CC"}) do
	local ex = Lighting:FindFirstChild(n) ; if ex then ex:Destroy() end
end
local atm = Instance.new("Atmosphere")
atm.Name = "FT_Atmosphere" ; atm.Density = 0.32 ; atm.Haze = 1.6 ; atm.Glare = 0.25
atm.Color = Color3.fromRGB(201, 211, 226) ; atm.Decay = Color3.fromRGB(108, 114, 128) ; atm.Parent = Lighting
local bloom = Instance.new("BloomEffect")
bloom.Name = "FT_Bloom" ; bloom.Intensity = 0.4 ; bloom.Size = 26 ; bloom.Threshold = 1.6 ; bloom.Parent = Lighting
local sun = Instance.new("SunRaysEffect")
sun.Name = "FT_Sun" ; sun.Intensity = 0.12 ; sun.Spread = 0.6 ; sun.Parent = Lighting
local cc = Instance.new("ColorCorrectionEffect")
cc.Name = "FT_CC" ; cc.Brightness = 0.02 ; cc.Contrast = 0.1 ; cc.Saturation = 0.14
cc.TintColor = Color3.fromRGB(255, 252, 246) ; cc.Parent = Lighting
local clouds = Workspace.Terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds")
clouds.Cover = 0.58 ; clouds.Density = 0.5 ; clouds.Color = Color3.fromRGB(245, 248, 255) ; clouds.Parent = Workspace.Terrain

-- ============ KLEINE BAU-HELFER ============
local function newPart(props, parent)
	local part = Instance.new("Part")
	part.Anchored = true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in pairs(props) do part[k] = v end
	part.Parent = parent
	return part
end

local function emitter(parent, props)
	local pe = Instance.new("ParticleEmitter")
	for k, v in pairs(props) do pe[k] = v end
	pe.Enabled = false
	pe.Parent = parent
	return pe
end

local function billboard(adornee, text, accent, sx, sy, offY)
	local bb = Instance.new("BillboardGui")
	bb.Adornee = adornee ; bb.Size = UDim2.new(0, sx, 0, sy)
	bb.StudsOffset = Vector3.new(0, offY, 0) ; bb.AlwaysOnTop = true ; bb.MaxDistance = 220 ; bb.Parent = adornee
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, 0, 1, 0) ; frame.BackgroundColor3 = Color3.fromRGB(22, 24, 32)
	frame.BackgroundTransparency = 0.1 ; frame.Parent = bb
	local uic = Instance.new("UICorner") ; uic.CornerRadius = UDim.new(0, 10) ; uic.Parent = frame
	local us = Instance.new("UIStroke") ; us.Color = accent ; us.Thickness = 2 ; us.Parent = frame
	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1 ; lbl.Position = UDim2.new(0, 6, 0, 4) ; lbl.Size = UDim2.new(1, -12, 1, -8)
	lbl.Text = text ; lbl.Font = Enum.Font.GothamBold ; lbl.TextColor3 = Color3.fromRGB(240, 244, 255)
	lbl.TextScaled = true ; lbl.Parent = frame
	return bb, lbl
end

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
grass.Color = Color3.fromRGB(83, 138, 70)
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
	plot:SetAttribute("HasMachine", false)
	plot:SetAttribute("HasCleaner", false)

	-- ----- Boden + Rahmen (Metall/Beton statt Neon) -----
	newPart({ Name = "Border", Size = Vector3.new(106, 2, 106), Position = c + Vector3.new(0, 0.6, 0),
		Material = Enum.Material.Metal, Color = Color3.fromRGB(46, 49, 58) }, plot)
	local floor = newPart({ Name = "Floor", Size = Vector3.new(100, 1.2, 100), Position = c + Vector3.new(0, 1.0, 0),
		Material = Enum.Material.Concrete, Color = Color3.fromRGB(74, 78, 88) }, plot)
	plot.PrimaryPart = floor
	for _, d in ipairs({
		{ Vector3.new(106, 0.5, 3), c + Vector3.new(0, 1.7, 51.5) },
		{ Vector3.new(106, 0.5, 3), c + Vector3.new(0, 1.7, -51.5) },
		{ Vector3.new(3, 0.5, 106), c + Vector3.new(51.5, 1.7, 0) },
		{ Vector3.new(3, 0.5, 106), c + Vector3.new(-51.5, 1.7, 0) },
	}) do
		newPart({ Name = "Trim", Size = d[1], Position = d[2], Material = Enum.Material.SmoothPlastic, Color = accent }, plot)
	end

	local sp = newPart({ Name = "Spawn", Size = Vector3.new(4, 1, 4), Position = c + Vector3.new(-32, 2, -32),
		CanCollide = false, Transparency = 1 }, plot)

	-- ----- Eckige Laternen (echte Lichter, kein Neon) -----
	for _, corner in ipairs({ Vector3.new(42, 0, 42), Vector3.new(-42, 0, 42), Vector3.new(42, 0, -42), Vector3.new(-42, 0, -42) }) do
		newPart({ Name = "LampPole", Size = Vector3.new(1.4, 15, 1.4), Position = c + corner + Vector3.new(0, 9, 0),
			Material = Enum.Material.Metal, Color = Color3.fromRGB(38, 40, 48) }, plot)
		local head = newPart({ Name = "LampHead", Size = Vector3.new(3.4, 1.6, 3.4), Position = c + corner + Vector3.new(0, 16.4, 0),
			Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(255, 246, 220) }, plot)
		local pl = Instance.new("PointLight")
		pl.Color = Color3.fromRGB(255, 236, 200) ; pl.Brightness = 1.6 ; pl.Range = 30 ; pl.Parent = head
	end

	-- ----- Schild -----
	local pole = newPart({ Name = "Sign", Size = Vector3.new(2, 16, 2), Position = c + Vector3.new(0, 9, -48),
		Material = Enum.Material.Metal, Color = Color3.fromRGB(50, 52, 62) }, plot)
	local bb = Instance.new("BillboardGui")
	bb.Name = "Info" ; bb.Adornee = pole ; bb.Size = UDim2.new(0, 230, 0, 80)
	bb.StudsOffset = Vector3.new(0, 10, 0) ; bb.AlwaysOnTop = true ; bb.Parent = pole
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, 0, 1, 0) ; frame.BackgroundColor3 = Color3.fromRGB(24, 26, 36)
	frame.BackgroundTransparency = 0.1 ; frame.Parent = bb
	local uic = Instance.new("UICorner") uic.CornerRadius = UDim.new(0, 12) uic.Parent = frame
	local us = Instance.new("UIStroke") us.Color = accent us.Thickness = 2 us.Parent = frame
	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1 ; title.Size = UDim2.new(1, 0, 0.5, 0)
	title.Text = "PLOT " .. i ; title.Font = Enum.Font.GothamBlack
	title.TextColor3 = accent ; title.TextScaled = true ; title.Parent = frame
	local owner = Instance.new("TextLabel")
	owner.Name = "Owner" ; owner.BackgroundTransparency = 1 ; owner.Position = UDim2.new(0, 0, 0.5, 0)
	owner.Size = UDim2.new(1, 0, 0.5, 0) ; owner.Text = "Frei" ; owner.Font = Enum.Font.Gotham
	owner.TextColor3 = Color3.fromRGB(220, 220, 230) ; owner.TextScaled = true ; owner.Parent = frame

	-- ----- Shop (Laufband kaufen) -----
	local shop = newPart({ Name = "ShopPart", Size = Vector3.new(8, 7, 8), Position = c + Vector3.new(-30, 4.1, 28),
		Material = Enum.Material.Metal, Color = Color3.fromRGB(50, 54, 66) }, plot)
	newPart({ Name = "ShopAccent", Size = Vector3.new(8.4, 1.2, 8.4), Position = c + Vector3.new(-30, 6.6, 28),
		Material = Enum.Material.SmoothPlastic, Color = accent }, plot)
	billboard(shop, "LAUFBAND\n100 Geld", accent, 150, 54, 5.5)
	local buyPrompt = Instance.new("ProximityPrompt")
	buyPrompt.Name = "BuyConveyor" ; buyPrompt.ActionText = "Laufband kaufen" ; buyPrompt.ObjectText = "Shop - 100 Geld"
	buyPrompt.KeyboardKeyCode = Enum.KeyCode.E ; buyPrompt.HoldDuration = 0 ; buyPrompt.MaxActivationDistance = 14
	buyPrompt.RequiresLineOfSight = false ; buyPrompt.Enabled = false ; buyPrompt.Parent = shop

	-- ----- Kruemel-Haufen (manuell bauen) -----
	local pile = newPart({ Name = "KruemelPile", Size = Vector3.new(8, 3, 8), Position = c + Vector3.new(2, 2.6, 30),
		Material = Enum.Material.Slate, Color = Color3.fromRGB(74, 66, 58) }, plot)
	for _ = 1, 12 do
		local s = math.random(8, 18) / 10
		newPart({ Name = "Crumb", CanCollide = false, Size = Vector3.new(s, s, s),
			Position = pile.Position + Vector3.new(math.random(-32, 32) / 10, 1.8 + math.random(0, 14) / 10, math.random(-32, 32) / 10),
			Color = Color3.fromRGB(58, 52, 46), Material = Enum.Material.Slate }, pile)
	end
	local buildPrompt = Instance.new("ProximityPrompt")
	buildPrompt.Name = "Build" ; buildPrompt.ActionText = "Reifen bauen" ; buildPrompt.ObjectText = "Kruemel (E halten)"
	buildPrompt.KeyboardKeyCode = Enum.KeyCode.E ; buildPrompt.HoldDuration = 4 ; buildPrompt.MaxActivationDistance = 14
	buildPrompt.RequiresLineOfSight = false ; buildPrompt.Enabled = false ; buildPrompt.Parent = pile

	-- ----- Deko-Kisten -----
	for _, cr in ipairs({ Vector3.new(-12, 0, 30), Vector3.new(-14, 0, 33), Vector3.new(-11, 0, 33.5) }) do
		newPart({ Name = "Crate", Size = Vector3.new(3.5, 3.5, 3.5), Position = c + cr + Vector3.new(0, 3.4, 0),
			Material = Enum.Material.WoodPlanks, Color = Color3.fromRGB(120, 86, 52) }, plot)
	end

	-- ============ LAUFBAND (versteckt bis gekauft) ============
	local conv = Instance.new("Model")
	conv.Name = "Conveyor"
	conv.Parent = plot
	local beltPos = c + Vector3.new(18, 4, 3)

	newPart({ Name = "Belt", Size = Vector3.new(10, 1, 54), Position = beltPos,
		Material = Enum.Material.DiamondPlate, Color = Color3.fromRGB(48, 52, 64), Transparency = 1 }, conv)
	newPart({ Name = "Tread", Size = Vector3.new(8, 0.4, 54), Position = beltPos + Vector3.new(0, 0.7, 0),
		Material = Enum.Material.DiamondPlate, Color = Color3.fromRGB(30, 32, 40), Transparency = 1 }, conv)
	for _, rx in ipairs({ 5.3, -5.3 }) do
		newPart({ Name = "Rail", Size = Vector3.new(0.7, 1.6, 54), Position = beltPos + Vector3.new(rx, 0.8, 0),
			Material = Enum.Material.Metal, Color = Color3.fromRGB(70, 74, 86), Transparency = 1 }, conv)
	end
	for _, lx in ipairs({ -6, 6 }) do
		for _, lz in ipairs({ -22, 24 }) do
			newPart({ Name = "Leg", Size = Vector3.new(2.4, 3, 2.4), Position = c + Vector3.new(18 + lx, 2, 3 + lz),
				Material = Enum.Material.Metal, Color = Color3.fromRGB(40, 42, 52), Transparency = 1 }, conv)
		end
	end
	for _, rz in ipairs({ 24, -24 }) do
		newPart({ Name = "Roller", Shape = Enum.PartType.Cylinder, Size = Vector3.new(10.6, 2, 2),
			Position = beltPos + Vector3.new(0, -0.1, rz), Material = Enum.Material.Metal,
			Color = Color3.fromRGB(88, 92, 104), Transparency = 1 }, conv)
	end
	newPart({ Name = "Collector", Size = Vector3.new(12, 9, 12), Position = c + Vector3.new(18, 5, -31),
		Material = Enum.Material.Metal, Color = Color3.fromRGB(60, 64, 80), Transparency = 1 }, conv)

	local function marker(name, pos)
		local m = newPart({ Name = name, Size = Vector3.new(1, 1, 1), Position = pos, Transparency = 1, CanCollide = false }, conv)
		m:SetAttribute("NoFade", true)
		return m
	end
	marker("BeltStart", beltPos + Vector3.new(0, 3.9, 24))
	marker("BeltMid",   beltPos + Vector3.new(0, 3.9, 0))
	marker("BeltEnd",   beltPos + Vector3.new(0, 3.9, -24))

	-- ============ AUTO-MASCHINE (versteckt bis gekauft) ============
	local machine = Instance.new("Model")
	machine.Name = "Machine"
	machine.Parent = plot
	local housing = newPart({ Name = "Housing", Size = Vector3.new(11, 9, 11), Position = c + Vector3.new(18, 8.5, 35),
		Material = Enum.Material.Metal, Color = Color3.fromRGB(54, 58, 70), Transparency = 1 }, machine)
	newPart({ Name = "Mouth", Size = Vector3.new(7, 5, 0.8), Position = c + Vector3.new(18, 7, 29.6),
		Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(18, 20, 26), Transparency = 1 }, machine)
	newPart({ Name = "Hopper", Size = Vector3.new(7, 3, 7), Position = c + Vector3.new(18, 13.6, 35),
		Material = Enum.Material.Metal, Color = Color3.fromRGB(72, 78, 92), Transparency = 1 }, machine)
	local mlight = newPart({ Name = "MLight", Size = Vector3.new(1.8, 1.8, 1.8), Position = c + Vector3.new(18, 12.4, 30.4),
		Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(255, 170, 80), Transparency = 1 }, machine)
	local mpl = Instance.new("PointLight")
	mpl.Color = Color3.fromRGB(255, 150, 60) ; mpl.Brightness = 2 ; mpl.Range = 14 ; mpl.Enabled = false ; mpl.Parent = mlight
	local steam = newPart({ Name = "Steam", Size = Vector3.new(2, 1, 2), Position = c + Vector3.new(18, 8.5, 29.4),
		Transparency = 1, CanCollide = false }, machine)
	steam:SetAttribute("NoFade", true)
	emitter(steam, { Name = "Steam", Texture = "rbxasset://textures/particles/smoke_main.dds",
		Color = ColorSequence.new(Color3.fromRGB(230, 235, 245)), Lifetime = NumberRange.new(0.5, 1.1),
		Rate = 26, Speed = NumberRange.new(3, 6), SpreadAngle = Vector2.new(20, 20),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 3.2) }),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 1) }),
		Acceleration = Vector3.new(0, 7, 0), EmissionDirection = Enum.NormalId.Top, LightEmission = 0.2 })
	emitter(steam, { Name = "Sparks", Texture = "rbxasset://textures/particles/sparkles_main.dds",
		Color = ColorSequence.new(Color3.fromRGB(255, 180, 70)), Lifetime = NumberRange.new(0.2, 0.45),
		Rate = 50, Speed = NumberRange.new(8, 16), SpreadAngle = Vector2.new(50, 50),
		Size = NumberSequence.new(0.35), Transparency = NumberSequence.new(0.1),
		EmissionDirection = Enum.NormalId.Top, LightEmission = 0.8 })
	local mbb = billboard(housing, "AUTO-MASCHINE", accent, 180, 40, 6)
	mbb.Enabled = false

	-- Maschinen-Kaufpad (immer sichtbar)
	local mpad = newPart({ Name = "MachinePad", Size = Vector3.new(5, 4, 5), Position = c + Vector3.new(9, 3.6, 35),
		Material = Enum.Material.Metal, Color = Color3.fromRGB(50, 54, 66) }, plot)
	newPart({ Name = "PadAccent", Size = Vector3.new(5.4, 0.8, 5.4), Position = c + Vector3.new(9, 5.6, 35),
		Material = Enum.Material.SmoothPlastic, Color = accent }, plot)
	billboard(mpad, "AUTO-MASCHINE\n200 Geld", accent, 160, 54, 4.5)
	local mPrompt = Instance.new("ProximityPrompt")
	mPrompt.Name = "BuyMachine" ; mPrompt.ActionText = "Maschine kaufen" ; mPrompt.ObjectText = "200 Geld"
	mPrompt.KeyboardKeyCode = Enum.KeyCode.E ; mPrompt.HoldDuration = 0 ; mPrompt.MaxActivationDistance = 12
	mPrompt.RequiresLineOfSight = false ; mPrompt.Enabled = false ; mPrompt.Parent = mpad

	-- ============ WASCHANLAGE (versteckt bis gekauft) ============
	local cleaner = Instance.new("Model")
	cleaner.Name = "Cleaner"
	cleaner.Parent = plot
	for _, px in ipairs({ -6.5, 6.5 }) do
		newPart({ Name = "Pillar", Size = Vector3.new(2.5, 12, 4), Position = c + Vector3.new(18 + px, 6, 3),
			Material = Enum.Material.Metal, Color = Color3.fromRGB(58, 70, 94), Transparency = 1 }, cleaner)
	end
	local arch = newPart({ Name = "Arch", Size = Vector3.new(18, 2.6, 4.4), Position = c + Vector3.new(18, 12.6, 3),
		Material = Enum.Material.Metal, Color = Color3.fromRGB(70, 84, 112), Transparency = 1 }, cleaner)
	for _, bx in ipairs({ -4.1, 4.1 }) do
		local brush = newPart({ Name = "Brush", Shape = Enum.PartType.Cylinder, Size = Vector3.new(8, 2.6, 2.6),
			Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(50, 120, 150), Transparency = 1 }, cleaner)
		brush.CFrame = CFrame.new(c + Vector3.new(18 + bx, 7.9, 3)) * CFrame.Angles(0, 0, math.rad(90))
	end
	for _, nx in ipairs({ -3, 0, 3 }) do
		local nz = newPart({ Name = "Nozzle", Size = Vector3.new(0.8, 0.8, 0.8), Position = c + Vector3.new(18 + nx, 11.2, 3),
			Material = Enum.Material.Metal, Color = Color3.fromRGB(150, 170, 190), Transparency = 1 }, cleaner)
		emitter(nz, { Name = "Spray", Texture = "rbxasset://textures/particles/sparkles_main.dds",
			Color = ColorSequence.new(Color3.fromRGB(150, 205, 255)), Lifetime = NumberRange.new(0.3, 0.6),
			Rate = 130, Speed = NumberRange.new(16, 24), SpreadAngle = Vector2.new(16, 16),
			Size = NumberSequence.new(0.45), Transparency = NumberSequence.new(0.2),
			Acceleration = Vector3.new(0, -50, 0), EmissionDirection = Enum.NormalId.Bottom, LightEmission = 0.4 })
	end
	local clight = newPart({ Name = "CLight", Size = Vector3.new(16, 0.6, 1), Position = c + Vector3.new(18, 14, 3),
		Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(120, 200, 255), Transparency = 1 }, cleaner)
	local cpl = Instance.new("PointLight")
	cpl.Color = Color3.fromRGB(120, 200, 255) ; cpl.Brightness = 1.6 ; cpl.Range = 20 ; cpl.Enabled = false ; cpl.Parent = clight
	local cbb = billboard(arch, "WASCHANLAGE", accent, 170, 40, 4)
	cbb.Enabled = false

	-- Waschanlagen-Kaufpad (immer sichtbar)
	local clpad = newPart({ Name = "CleanerPad", Size = Vector3.new(5, 4, 5), Position = c + Vector3.new(30, 3.6, 3),
		Material = Enum.Material.Metal, Color = Color3.fromRGB(50, 54, 66) }, plot)
	newPart({ Name = "PadAccent", Size = Vector3.new(5.4, 0.8, 5.4), Position = c + Vector3.new(30, 5.6, 3),
		Material = Enum.Material.SmoothPlastic, Color = accent }, plot)
	billboard(clpad, "WASCHANLAGE\n500 Geld", accent, 160, 54, 4.5)
	local clPrompt = Instance.new("ProximityPrompt")
	clPrompt.Name = "BuyCleaner" ; clPrompt.ActionText = "Waschanlage kaufen" ; clPrompt.ObjectText = "500 Geld"
	clPrompt.KeyboardKeyCode = Enum.KeyCode.E ; clPrompt.HoldDuration = 0 ; clPrompt.MaxActivationDistance = 12
	clPrompt.RequiresLineOfSight = false ; clPrompt.Enabled = false ; clPrompt.Parent = clpad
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
local RunService = game:GetService("RunService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local Workspace = game:GetService("Workspace")

local remotes  = ReplicatedStorage:WaitForChild("FactoryRemotes")
local SyncData = remotes:WaitForChild("SyncData")
local Notify   = remotes:WaitForChild("Notify")
local SellAll  = remotes:WaitForChild("SellAll")
local SellItem = remotes:WaitForChild("SellItem")

local CONVEYOR_COST    = 100
local MACHINE_COST     = 200
local CLEANER_COST     = 500
local START_MONEY      = 100
local MACHINE_INTERVAL = 2.6
local TIRE_RADIUS      = 3
local BELT_SPEED       = 10

local DIRTY_NAME = "Dreckiger Reifen"
local CLEAN_NAME = "Sauberer Reifen"
local ITEM_VALUES = { [DIRTY_NAME] = 25, [CLEAN_NAME] = 60 }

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

local function getOwningPlot(inst)
	local p = inst
	while p and p.Parent ~= plotsFolder do p = p.Parent end
	return p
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

-- ===== Reifen erstellen (Zylinder = Rad, Achse entlang X -> rollt in Z) =====
local function makeTire()
	local p = Instance.new("Part")
	p.Name = "Reifen"
	p.Shape = Enum.PartType.Cylinder
	p.Size = Vector3.new(2, 6, 6)
	p.Color = Color3.fromRGB(40, 36, 32)
	p.Material = Enum.Material.Pebble
	p.Anchored = true
	p.CanCollide = false
	p:SetAttribute("NoFade", true)

	local rim = Instance.new("Part")
	rim.Name = "Rim" ; rim.Shape = Enum.PartType.Cylinder
	rim.Size = Vector3.new(2.2, 2.8, 2.8)
	rim.Color = Color3.fromRGB(150, 154, 160)
	rim.Material = Enum.Material.Metal
	rim.Anchored = false ; rim.CanCollide = false
	rim:SetAttribute("NoFade", true)
	rim.Parent = p
	local weld = Instance.new("Weld")
	weld.Part0 = p ; weld.Part1 = rim ; weld.C0 = CFrame.new(0, 0, 0) ; weld.Parent = p

	for k = 0, 1 do
		local spoke = Instance.new("Part")
		spoke.Name = "Spoke"
		spoke.Size = Vector3.new(2.3, 0.5, 5.2)
		spoke.Color = Color3.fromRGB(120, 124, 130)
		spoke.Material = Enum.Material.Metal
		spoke.Anchored = false ; spoke.CanCollide = false
		spoke:SetAttribute("NoFade", true)
		spoke.Parent = p
		local sw = Instance.new("Weld")
		sw.Part0 = p ; sw.Part1 = spoke ; sw.C0 = CFrame.Angles(math.rad(90 * k), 0, 0) ; sw.Parent = p
	end
	return p, rim
end

-- ===== Sichtbarkeit einer Gruppe (Laufband / Maschine / Waschanlage) =====
local function setGroupVisible(container, visible, animate)
	if not container then return end
	for _, d in ipairs(container:GetDescendants()) do
		if d:IsA("BasePart") then
			if not d:GetAttribute("NoFade") then
				local target = visible and (d:GetAttribute("VisTransparency") or 0) or 1
				if animate then
					TweenService:Create(d, TweenInfo.new(0.5, Enum.EasingStyle.Quad), { Transparency = target }):Play()
				else
					d.Transparency = target
				end
			end
		elseif d:IsA("Light") then
			d.Enabled = visible
		elseif d:IsA("ParticleEmitter") then
			d.Enabled = false
		elseif d:IsA("BillboardGui") then
			d.Enabled = visible
		end
	end
end

local function setPromptEnabled(plot, promptName, enabled)
	for _, d in ipairs(plot:GetDescendants()) do
		if d:IsA("ProximityPrompt") and d.Name == promptName then d.Enabled = enabled end
	end
end

local function refreshPrompts(plot)
	local owned = plot:GetAttribute("OwnerUserId") ~= 0
	local hasC = plot:GetAttribute("HasConveyor")
	local hasM = plot:GetAttribute("HasMachine")
	local hasCl = plot:GetAttribute("HasCleaner")
	setPromptEnabled(plot, "BuyConveyor", owned and not hasC)
	setPromptEnabled(plot, "BuyMachine", owned and hasC and not hasM)
	setPromptEnabled(plot, "BuyCleaner", owned and hasC and not hasCl)
	setPromptEnabled(plot, "Build", owned and hasC)
end

-- ===== Maschinen-Bau-Effekt (Dampf, Funken, Licht-Puls) =====
local function machineBuildEffect(machine)
	if not machine then return end
	local light = machine:FindFirstChild("MLight")
	local steam = machine:FindFirstChild("Steam")
	if steam then
		for _, e in ipairs(steam:GetChildren()) do
			if e:IsA("ParticleEmitter") then e.Enabled = true end
		end
	end
	local pl = light and light:FindFirstChildWhichIsA("PointLight")
	if pl then
		TweenService:Create(pl, TweenInfo.new(0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 1, true), { Brightness = 6 }):Play()
	end
	task.wait(0.9)
	if steam then
		for _, e in ipairs(steam:GetChildren()) do
			if e:IsA("ParticleEmitter") then e.Enabled = false end
		end
	end
end

-- ===== Wasch-Effekt (Wasser, Buersten drehen, Reifen wird sauber) =====
local function doWash(tire, cleaner)
	if not cleaner or not tire or not tire.Parent then return end
	local emitters = {}
	for _, d in ipairs(cleaner:GetDescendants()) do
		if d:IsA("ParticleEmitter") and d.Name == "Spray" then
			d.Enabled = true ; table.insert(emitters, d)
		end
	end
	local brushes = {}
	for _, d in ipairs(cleaner:GetChildren()) do
		if d:IsA("BasePart") and d.Name == "Brush" then
			table.insert(brushes, { part = d, base = d.CFrame })
		end
	end
	local spinning = true
	task.spawn(function()
		local t0 = os.clock()
		while spinning do
			local ang = (os.clock() - t0) * 12
			for _, b in ipairs(brushes) do
				if b.part.Parent then b.part.CFrame = b.base * CFrame.Angles(ang, 0, 0) end
			end
			RunService.Heartbeat:Wait()
		end
		for _, b in ipairs(brushes) do
			if b.part.Parent then b.part.CFrame = b.base end
		end
	end)
	TweenService:Create(tire, TweenInfo.new(1.0), { Color = Color3.fromRGB(24, 24, 28), Reflectance = 0.18 }):Play()
	task.wait(1.2)
	spinning = false
	for _, e in ipairs(emitters) do e.Enabled = false end
	if tire.Parent then tire.Material = Enum.Material.SmoothPlastic end
end

-- ===== Reifen ueber das Laufband bewegen (echtes Rollen + Waschstation) =====
local function travel(plot, player, conv)
	local startP = conv:FindFirstChild("BeltStart")
	local midP   = conv:FindFirstChild("BeltMid")
	local endP   = conv:FindFirstChild("BeltEnd")
	local collector = conv:FindFirstChild("Collector")
	if not (startP and endP) then return end

	local tire, rim = makeTire()
	tire.CFrame = startP.CFrame
	tire.Parent = conv

	local startPos = startP.Position
	local endPos = endP.Position
	local dir = endPos - startPos
	local total = dir.Magnitude
	local unit = dir.Unit
	local traveled = 0
	local washed = false
	local hasCleaner = plot:GetAttribute("HasCleaner")
	local cleaner = plot:FindFirstChild("Cleaner")
	local midDist = midP and (midP.Position - startPos).Magnitude or math.huge

	while traveled < total do
		local dt = RunService.Heartbeat:Wait()
		traveled = math.min(traveled + BELT_SPEED * dt, total)
		local pos = startPos + unit * traveled
		tire.CFrame = CFrame.new(pos) * CFrame.Angles(-traveled / TIRE_RADIUS, 0, 0)
		if (not washed) and hasCleaner and traveled >= midDist then
			washed = true
			doWash(tire, cleaner)
		end
		if not tire.Parent then return end
	end

	local clean = washed and hasCleaner
	local itemName = clean and CLEAN_NAME or DIRTY_NAME
	addItem(player, itemName, 1)
	Notify:FireClient(player, "+1 " .. itemName, "good")

	local dropPos = (collector and collector.Position or endPos) + Vector3.new(0, -1.5, 0)
	local info = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	local drop = TweenService:Create(tire, info, { CFrame = CFrame.new(dropPos) * CFrame.Angles(-total / TIRE_RADIUS, 0, 0), Transparency = 1 })
	if rim then TweenService:Create(rim, info, { Transparency = 1 }):Play() end
	drop.Completed:Connect(function() tire:Destroy() end)
	drop:Play()
end

local function produce(plot, player, fromMachine)
	if not plot:GetAttribute("HasConveyor") then
		Notify:FireClient(player, "Du brauchst zuerst ein Laufband!", "bad")
		return
	end
	local conv = plot:FindFirstChild("Conveyor")
	if not conv then return end
	if fromMachine then
		machineBuildEffect(plot:FindFirstChild("Machine"))
	end
	task.spawn(travel, plot, player, conv)
end

local function startMachineLoop(plot, player)
	task.spawn(function()
		while plot.Parent and plot:GetAttribute("HasMachine") and plot:GetAttribute("OwnerUserId") == player.UserId do
			produce(plot, player, true)
			task.wait(MACHINE_INTERVAL)
		end
	end)
end

local function buyConveyor(plot, player)
	if plot:GetAttribute("HasConveyor") then return end
	if getMoney(player) < CONVEYOR_COST then
		Notify:FireClient(player, "Nicht genug Geld! (100 noetig)", "bad")
		return
	end
	addMoney(player, -CONVEYOR_COST)
	plot:SetAttribute("HasConveyor", true)
	setGroupVisible(plot:FindFirstChild("Conveyor"), true, true)
	refreshPrompts(plot)
	Notify:FireClient(player, "Laufband gekauft! Halte E am Kruemel-Haufen.", "good")
	syncPlayer(player)
end

local function buyMachine(plot, player)
	if not plot:GetAttribute("HasConveyor") then
		Notify:FireClient(player, "Kaufe zuerst ein Laufband!", "bad")
		return
	end
	if plot:GetAttribute("HasMachine") then return end
	if getMoney(player) < MACHINE_COST then
		Notify:FireClient(player, "Nicht genug Geld! (200 noetig)", "bad")
		return
	end
	addMoney(player, -MACHINE_COST)
	plot:SetAttribute("HasMachine", true)
	setGroupVisible(plot:FindFirstChild("Machine"), true, true)
	refreshPrompts(plot)
	startMachineLoop(plot, player)
	Notify:FireClient(player, "Auto-Maschine gekauft! Baut jetzt automatisch.", "good")
	syncPlayer(player)
end

local function buyCleaner(plot, player)
	if not plot:GetAttribute("HasConveyor") then
		Notify:FireClient(player, "Kaufe zuerst ein Laufband!", "bad")
		return
	end
	if plot:GetAttribute("HasCleaner") then return end
	if getMoney(player) < CLEANER_COST then
		Notify:FireClient(player, "Nicht genug Geld! (500 noetig)", "bad")
		return
	end
	addMoney(player, -CLEANER_COST)
	plot:SetAttribute("HasCleaner", true)
	setGroupVisible(plot:FindFirstChild("Cleaner"), true, true)
	refreshPrompts(plot)
	Notify:FireClient(player, "Waschanlage gekauft! Reifen werden jetzt sauber (mehr Geld).", "good")
	syncPlayer(player)
end

ProximityPromptService.PromptTriggered:Connect(function(prompt, player)
	local plot = getOwningPlot(prompt)
	if not plot or plot.Parent ~= plotsFolder then return end
	if plot:GetAttribute("OwnerUserId") ~= player.UserId then
		Notify:FireClient(player, "Das ist nicht dein Plot!", "bad")
		return
	end
	if prompt.Name == "BuyConveyor" then
		buyConveyor(plot, player)
	elseif prompt.Name == "BuyMachine" then
		buyMachine(plot, player)
	elseif prompt.Name == "BuyCleaner" then
		buyCleaner(plot, player)
	elseif prompt.Name == "Build" then
		produce(plot, player, false)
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
		plot:SetAttribute("HasMachine", false)
		plot:SetAttribute("HasCleaner", false)
		setGroupVisible(plot:FindFirstChild("Conveyor"), false, false)
		setGroupVisible(plot:FindFirstChild("Machine"), false, false)
		setGroupVisible(plot:FindFirstChild("Cleaner"), false, false)
		refreshPrompts(plot)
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
		plot:SetAttribute("HasMachine", false)
		plot:SetAttribute("HasCleaner", false)
		setSign(plot, "Frei")
		setGroupVisible(plot:FindFirstChild("Conveyor"), false, false)
		setGroupVisible(plot:FindFirstChild("Machine"), false, false)
		setGroupVisible(plot:FindFirstChild("Cleaner"), false, false)
		refreshPrompts(plot)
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

local ITEM_VALUES = { ["Dreckiger Reifen"] = 25, ["Sauberer Reifen"] = 60 }
local function valueOf(name) return ITEM_VALUES[name] or 0 end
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
	local value = valueOf(name)
	local clean = string.find(name, "Sauber") ~= nil
	local iconColor = clean and Color3.fromRGB(36, 38, 46) or Color3.fromRGB(44, 38, 33)
	local row = create("Frame", { Parent = list, Size = UDim2.new(1, 0, 0, 66),
		BackgroundColor3 = Color3.fromRGB(32, 35, 48), BorderSizePixel = 0, LayoutOrder = order })
	create("UICorner", { CornerRadius = UDim.new(0, 12), Parent = row })
	local icon = create("Frame", { Parent = row, Size = UDim2.new(0, 50, 0, 50),
		Position = UDim2.new(0, 8, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = iconColor })
	create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = icon })
	create("UIStroke", { Parent = icon, Color = clean and Color3.fromRGB(120, 200, 255) or Color3.fromRGB(18, 16, 14), Thickness = 4 })
	local hole = create("Frame", { Parent = icon, Size = UDim2.new(0, 18, 0, 18),
		Position = UDim2.new(0.5, 0, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(24, 26, 36) })
	create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = hole })
	create("TextLabel", { Parent = row, BackgroundTransparency = 1, Position = UDim2.new(0, 68, 0, 9),
		Size = UDim2.new(0.55, 0, 0, 24), Text = name, Font = Enum.Font.GothamBold,
		TextColor3 = Color3.fromRGB(255, 255, 255), TextXAlignment = Enum.TextXAlignment.Left, TextSize = 16 })
	create("TextLabel", { Parent = row, BackgroundTransparency = 1, Position = UDim2.new(0, 68, 0, 34),
		Size = UDim2.new(0.55, 0, 0, 20), Text = "Anzahl: " .. count .. "   Wert: " .. (count * value),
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
			total = total + count * valueOf(name)
			makeRow(name, count, order)
		end
	end
	if not any then
		create("TextLabel", { Parent = list, Size = UDim2.new(1, 0, 0, 100), BackgroundTransparency = 1,
			Text = "Noch keine Items.\nBaue Reifen am Kruemel-Haufen (E halten)\noder kaufe eine Auto-Maschine!",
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

-- ===== Lego-Bau-Animation (kosmetisch beim E-Halten am Kruemel-Haufen) =====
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
		TweenService:Create(pc, TweenInfo.new(3.6, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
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

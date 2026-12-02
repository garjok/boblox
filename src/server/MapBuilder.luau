local MapBuilder = {}
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local Cosmetics = require(ReplicatedStorage:WaitForChild("ReadyChessGo"):WaitForChild("Cosmetics"))

local FLOOR_COLOR = Color3.fromRGB(94, 134, 78)
local PATH_COLOR = Color3.fromRGB(186, 183, 170)
local CURB_COLOR = Color3.fromRGB(145, 143, 134)
local ACCENT_COLOR = Color3.fromRGB(54, 64, 57)
local WOOD_COLOR = Color3.fromRGB(135, 96, 63)
local DARK_WOOD_COLOR = Color3.fromRGB(92, 63, 41)
local BRASS_COLOR = Color3.fromRGB(189, 154, 88)
local STONE_COLOR = Color3.fromRGB(162, 164, 155)
local PLANT_COLOR = Color3.fromRGB(72, 114, 65)

local function makePart(parent, name, size, cframe, color, material)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cframe
	part.Color = color
	part.Material = material or Enum.Material.SmoothPlastic
	part.Anchored = true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local function addSign(parent, name, text, position, size, textSize)
	local anchor = makePart(parent, name .. "Anchor", Vector3.new(0.2, 0.2, 0.2), CFrame.new(position), ACCENT_COLOR)
	anchor.Transparency = 1
	anchor.CanCollide = false

	local billboard = Instance.new("BillboardGui")
	billboard.Name = name
	billboard.Size = UDim2.fromOffset(size.X, size.Y)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 90
	billboard.Parent = anchor

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = Color3.fromRGB(250, 249, 244)
	label.BackgroundTransparency = 0.06
	label.BorderSizePixel = 0
	label.Font = Enum.Font.GothamMedium
	label.Text = text
	label.TextColor3 = Color3.fromRGB(38, 44, 40)
	label.TextSize = textSize
	label.Parent = billboard

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = label

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(185, 178, 158)
	stroke.Thickness = 1.5
	stroke.Parent = label
	return label
end

local function addFixedSign(parent, name, text, cframe, size, textSize, bgColor, textColor)
	local panel = makePart(parent, name, size, cframe, bgColor or ACCENT_COLOR, Enum.Material.SmoothPlastic)
	local surface = Instance.new("SurfaceGui")
	surface.Name = name .. "Surface"
	surface.Face = Enum.NormalId.Front
	surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surface.PixelsPerStud = 28
	surface.AlwaysOnTop = false
	surface.Parent = panel

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = bgColor or Color3.fromRGB(43, 52, 46)
	label.BackgroundTransparency = 0
	label.BorderSizePixel = 0
	label.Font = Enum.Font.GothamBold
	label.Text = text
	label.TextColor3 = textColor or Color3.fromRGB(248, 245, 232)
	label.TextScaled = true
	label.TextSize = textSize
	label.Parent = surface

	local stroke = Instance.new("UIStroke")
	stroke.Color = BRASS_COLOR
	stroke.Thickness = 2
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = label
	return panel, label
end

local function addVerticalCylinder(parent, name, position, height, diameter, color, material)
	local part = makePart(
		parent,
		name,
		Vector3.new(height, diameter, diameter),
		CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90)),
		color,
		material
	)
	part.Shape = Enum.PartType.Cylinder
	return part
end

local function addSittableSeat(parent, name, cframe, size, objectText)
	local seat = Instance.new("Seat")
	seat.Name = name
	seat.Size = size
	seat.CFrame = cframe
	seat.Transparency = 1
	seat.CanCollide = false
	seat.Anchored = true
	seat.Parent = parent

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "SitPrompt"
	prompt.ActionText = "Sit"
	prompt.ObjectText = objectText or "Park Bench"
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 8
	prompt.RequiresLineOfSight = false
	prompt.Parent = seat

	prompt.Triggered:Connect(function(player)
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health > 0 then
			seat:Sit(humanoid)
		end
	end)

	return seat
end

local function addLight(parent, position)
	addVerticalCylinder(parent, "ParkLampPlinth", position + Vector3.new(0, 0.2, 0), 0.4, 1.35, STONE_COLOR, Enum.Material.Concrete)
	addVerticalCylinder(parent, "ParkLampBase", position + Vector3.new(0, 0.65, 0), 0.5, 0.9, ACCENT_COLOR, Enum.Material.Metal)
	addVerticalCylinder(parent, "ParkLampPost", position + Vector3.new(0, 4.1, 0), 6.5, 0.3, ACCENT_COLOR, Enum.Material.Metal)
	addVerticalCylinder(parent, "ParkLampCollar", position + Vector3.new(0, 7.2, 0), 0.25, 0.75, BRASS_COLOR, Enum.Material.Metal)

	local lamp = makePart(
		parent,
		"ParkLantern",
		Vector3.new(1.2, 1.4, 1.2),
		CFrame.new(position + Vector3.new(0, 7.95, 0)),
		Color3.fromRGB(255, 235, 185),
		Enum.Material.Glass
	)
	lamp.Transparency = 0.25
	lamp.CanCollide = false

	local core = makePart(
		parent,
		"ParkLanternCore",
		Vector3.new(0.45, 0.7, 0.45),
		CFrame.new(position + Vector3.new(0, 7.95, 0)),
		Color3.fromRGB(255, 224, 148),
		Enum.Material.Neon
	)
	core.CanCollide = false

	makePart(
		parent,
		"ParkLanternCap",
		Vector3.new(1.65, 0.22, 1.65),
		CFrame.new(position + Vector3.new(0, 8.75, 0)),
		ACCENT_COLOR,
		Enum.Material.Metal
	)
	addVerticalCylinder(parent, "ParkLanternFinial", position + Vector3.new(0, 9.05, 0), 0.4, 0.28, BRASS_COLOR, Enum.Material.Metal)

	local pointLight = Instance.new("PointLight")
	pointLight.Color = Color3.fromRGB(255, 224, 158)
	pointLight.Brightness = 1.9
	pointLight.Range = 28
	pointLight.Shadows = true
	pointLight.Parent = lamp
end

local function addTree(parent, position, scale, isBlossom)
	addVerticalCylinder(
		parent,
		"ParkTreeRoot",
		position + Vector3.new(0, 0.35 * scale, 0),
		0.7 * scale,
		1.45 * scale,
		DARK_WOOD_COLOR,
		Enum.Material.Wood
	)
	addVerticalCylinder(
		parent,
		"ParkTreeTrunk",
		position + Vector3.new(0, 3.2 * scale, 0),
		6.2 * scale,
		0.95 * scale,
		WOOD_COLOR,
		Enum.Material.Wood
	)

	local leafPalette = isBlossom
		and {
			Color3.fromRGB(242, 188, 198),
			Color3.fromRGB(232, 166, 182),
			Color3.fromRGB(248, 210, 218),
			Color3.fromRGB(224, 154, 172),
		}
		or {
			Color3.fromRGB(84, 128, 70),
			PLANT_COLOR,
			Color3.fromRGB(98, 140, 79),
			Color3.fromRGB(64, 102, 58),
		}

	for index, canopy in ipairs({
		{ offset = Vector3.new(0, 8.8, 0), diameter = 7.4 },
		{ offset = Vector3.new(-2.3, 7.6, 0.9), diameter = 5.6 },
		{ offset = Vector3.new(2.3, 7.8, -0.9), diameter = 5.6 },
		{ offset = Vector3.new(0.4, 7.4, 2.2), diameter = 5.0 },
		{ offset = Vector3.new(-0.6, 10.6, -0.4), diameter = 4.6 },
	}) do
		local leaves = makePart(
			parent,
			"ParkTreeCanopy" .. index,
			Vector3.new(canopy.diameter, canopy.diameter * 0.9, canopy.diameter) * scale,
			CFrame.new(position + canopy.offset * scale),
			leafPalette[((index - 1) % #leafPalette) + 1],
			isBlossom and Enum.Material.SmoothPlastic or Enum.Material.Grass
		)
		leaves.Shape = Enum.PartType.Ball
		leaves.CanCollide = false
	end
end

local function addBackdropHill(parent, name, position, size, color)
	local hill = makePart(parent, name, size, CFrame.new(position), color, Enum.Material.Grass)
	hill.Shape = Enum.PartType.Ball
	hill.CanCollide = false
	return hill
end

local function addFountain(parent, position)
	addVerticalCylinder(
		parent,
		"FountainPlazaPad",
		position + Vector3.new(0, 0.56, 0),
		0.22,
		20,
		PATH_COLOR,
		Enum.Material.Cobblestone
	)
	addVerticalCylinder(
		parent,
		"FountainPlazaRim",
		position + Vector3.new(0, 0.58, 0),
		0.26,
		21,
		CURB_COLOR,
		Enum.Material.Concrete
	)
	addVerticalCylinder(
		parent,
		"FountainBasin",
		position + Vector3.new(0, 1.0, 0),
		0.9,
		14.4,
		STONE_COLOR,
		Enum.Material.Concrete
	)
	addVerticalCylinder(
		parent,
		"FountainRimLip",
		position + Vector3.new(0, 1.5, 0),
		0.22,
		15.0,
		Color3.fromRGB(182, 184, 174),
		Enum.Material.Concrete
	)
	local water = addVerticalCylinder(
		parent,
		"FountainWater",
		position + Vector3.new(0, 1.44, 0),
		0.14,
		11.4,
		Color3.fromRGB(96, 174, 194),
		Enum.Material.Glass
	)
	water.Transparency = 0.22
	water.CanCollide = false

	addVerticalCylinder(
		parent,
		"FountainPedestal",
		position + Vector3.new(0, 2.2, 0),
		1.6,
		2.4,
		STONE_COLOR,
		Enum.Material.Concrete
	)
	addVerticalCylinder(
		parent,
		"FountainUpperBowl",
		position + Vector3.new(0, 3.1, 0),
		0.36,
		6.0,
		Color3.fromRGB(178, 181, 172),
		Enum.Material.Concrete
	)
	local upperWater = addVerticalCylinder(
		parent,
		"FountainUpperWater",
		position + Vector3.new(0, 3.28, 0),
		0.12,
		4.6,
		Color3.fromRGB(104, 182, 202),
		Enum.Material.Glass
	)
	upperWater.Transparency = 0.2
	upperWater.CanCollide = false

	addVerticalCylinder(
		parent,
		"FountainSpire",
		position + Vector3.new(0, 3.7, 0),
		0.9,
		0.95,
		STONE_COLOR,
		Enum.Material.Concrete
	)
	local jet = addVerticalCylinder(
		parent,
		"FountainJet",
		position + Vector3.new(0, 4.7, 0),
		1.5,
		0.22,
		Color3.fromRGB(175, 228, 240),
		Enum.Material.Neon
	)
	jet.Transparency = 0.45
	jet.CanCollide = false

	local splashAttach = Instance.new("Attachment")
	splashAttach.Position = Vector3.new(0, 0.75, 0)
	splashAttach.Parent = jet

	local spray = Instance.new("ParticleEmitter")
	spray.Name = "FountainSpray"
	spray.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	spray.Rate = 24
	spray.Lifetime = NumberRange.new(0.9, 1.4)
	spray.Speed = NumberRange.new(4, 6.5)
	spray.Acceleration = Vector3.new(0, -14, 0)
	spray.SpreadAngle = Vector2.new(32, 32)
	spray.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.16),
		NumberSequenceKeypoint.new(0.6, 0.22),
		NumberSequenceKeypoint.new(1, 0.05),
	})
	spray.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.25),
		NumberSequenceKeypoint.new(1, 1),
	})
	spray.Color = ColorSequence.new(Color3.fromRGB(220, 246, 255), Color3.fromRGB(165, 220, 238))
	spray.Parent = splashAttach
end

local function addParkBin(parent, position)
	local body = addVerticalCylinder(
		parent,
		"ParkTrashBin",
		position + Vector3.new(0, 0.9, 0),
		1.4,
		0.9,
		ACCENT_COLOR,
		Enum.Material.Metal
	)
	body.CanCollide = true
	addVerticalCylinder(
		parent,
		"ParkTrashBinBand",
		position + Vector3.new(0, 1.3, 0),
		0.14,
		0.94,
		BRASS_COLOR,
		Enum.Material.Metal
	)
	addVerticalCylinder(
		parent,
		"ParkTrashBinLid",
		position + Vector3.new(0, 1.65, 0),
		0.12,
		1.05,
		Color3.fromRGB(45, 52, 47),
		Enum.Material.Metal
	)
end

local function addPergola(parent, position)
	makePart(
		parent,
		"PergolaPatio",
		Vector3.new(15, 0.24, 11),
		CFrame.new(position + Vector3.new(0, 0.62, 0)),
		PATH_COLOR,
		Enum.Material.Cobblestone
	)
	makePart(
		parent,
		"PergolaPatioBorder",
		Vector3.new(15.8, 0.2, 11.8),
		CFrame.new(position + Vector3.new(0, 0.58, 0)),
		CURB_COLOR,
		Enum.Material.Concrete
	)

	for _, offset in ipairs({
		Vector3.new(-6, 3.0, -4),
		Vector3.new(6, 3.0, -4),
		Vector3.new(-6, 3.0, 4),
		Vector3.new(6, 3.0, 4),
	}) do
		makePart(
			parent,
			"PergolaPostBase",
			Vector3.new(1.05, 0.9, 1.05),
			CFrame.new(position + Vector3.new(offset.X, 1.05, offset.Z)),
			STONE_COLOR,
			Enum.Material.Concrete
		)
		makePart(
			parent,
			"GardenPergolaPost",
			Vector3.new(0.58, 5.4, 0.58),
			CFrame.new(position + offset),
			WOOD_COLOR,
			Enum.Material.Wood
		)
	end

	for _, offset in ipairs({
		{ position = Vector3.new(0, 5.85, -4), size = Vector3.new(13.6, 0.55, 0.55) },
		{ position = Vector3.new(0, 5.85, 4), size = Vector3.new(13.6, 0.55, 0.55) },
		{ position = Vector3.new(-6, 5.85, 0), size = Vector3.new(0.55, 0.55, 9.2) },
		{ position = Vector3.new(6, 5.85, 0), size = Vector3.new(0.55, 0.55, 9.2) },
	}) do
		makePart(
			parent,
			"GardenPergolaBeam",
			offset.size,
			CFrame.new(position + offset.position),
			DARK_WOOD_COLOR,
			Enum.Material.WoodPlanks
		)
	end

	for index = -5, 5, 1.65 do
		makePart(
			parent,
			"GardenPergolaSlat",
			Vector3.new(0.36, 0.28, 9.4),
			CFrame.new(position + Vector3.new(index, 6.22, 0)),
			WOOD_COLOR,
			Enum.Material.WoodPlanks
		)
	end

	for index, vineOffset in ipairs({
		Vector3.new(-4.5, 6.3, -3.5),
		Vector3.new(-1.5, 6.35, 2.8),
		Vector3.new(2.2, 6.3, -2.5),
		Vector3.new(4.8, 6.35, 3.2),
	}) do
		local vine = makePart(
			parent,
			"PergolaVine" .. index,
			Vector3.new(3.2, 0.75, 2.6),
			CFrame.new(position + vineOffset),
			index % 2 == 0 and PLANT_COLOR or Color3.fromRGB(90, 134, 72),
			Enum.Material.Grass
		)
		vine.Shape = Enum.PartType.Ball
		vine.CanCollide = false

		local blossom = makePart(
			parent,
			"PergolaBlossom" .. index,
			Vector3.new(0.65, 0.55, 0.65),
			CFrame.new(position + vineOffset + Vector3.new(0.4, 0.25, -0.3)),
			index % 2 == 0 and Color3.fromRGB(240, 182, 198) or Color3.fromRGB(246, 224, 158),
			Enum.Material.SmoothPlastic
		)
		blossom.Shape = Enum.PartType.Ball
		blossom.CanCollide = false
	end

	local lantern = makePart(
		parent,
		"PergolaLantern",
		Vector3.new(0.85, 0.95, 0.85),
		CFrame.new(position + Vector3.new(0, 5.1, 0)),
		Color3.fromRGB(255, 228, 165),
		Enum.Material.Neon
	)
	lantern.CanCollide = false
	local pergolaLight = Instance.new("PointLight")
	pergolaLight.Color = Color3.fromRGB(255, 218, 145)
	pergolaLight.Brightness = 1.6
	pergolaLight.Range = 22
	pergolaLight.Parent = lantern

	makePart(
		parent,
		"PergolaBenchSeat",
		Vector3.new(8.4, 0.45, 2.0),
		CFrame.new(position + Vector3.new(0, 1.8, 2.3)),
		WOOD_COLOR,
		Enum.Material.Wood
	)
	makePart(
		parent,
		"PergolaBenchBack",
		Vector3.new(8.4, 1.9, 0.4),
		CFrame.new(position + Vector3.new(0, 2.95, 3.1)),
		ACCENT_COLOR,
		Enum.Material.Metal
	)
	for _, xOffset in ipairs({ -3.6, 3.6 }) do
		makePart(
			parent,
			"PergolaBenchLeg",
			Vector3.new(0.4, 1.7, 1.7),
			CFrame.new(position + Vector3.new(xOffset, 0.95, 2.3)),
			ACCENT_COLOR,
			Enum.Material.Metal
		)
	end
	for index, xOffset in ipairs({ -2.0, 2.0 }) do
		addSittableSeat(
			parent,
			"PergolaBenchSeat" .. index,
			CFrame.new(position + Vector3.new(xOffset, 2.05, 2.3)),
			Vector3.new(3.6, 0.3, 1.8),
			"Pergola Bench"
		)
	end
end

local function addParkPond(parent, position)
	makePart(
		parent,
		"PondShore",
		Vector3.new(23, 0.35, 27),
		CFrame.new(position + Vector3.new(0, 0.25, 0)),
		Color3.fromRGB(115, 111, 91),
		Enum.Material.Ground
	).CanCollide = false

	local water = makePart(
		parent,
		"PondWater",
		Vector3.new(18.5, 0.18, 22.5),
		CFrame.new(position + Vector3.new(0, 0.52, 0)),
		Color3.fromRGB(92, 162, 176),
		Enum.Material.Water
	)
	water.Transparency = 0.2
	water.CanCollide = false
	water.CastShadow = false

	-- Natural rock clusters around the pond edge
	for index, rock in ipairs({
		{ offset = Vector3.new(-10.2, 0.75, -11), size = Vector3.new(3.2, 1.4, 2.6), rot = 18 },
		{ offset = Vector3.new(-5.5, 0.7, -12.4), size = Vector3.new(2.8, 1.1, 2.2), rot = -12 },
		{ offset = Vector3.new(1.5, 0.75, -12.5), size = Vector3.new(3.8, 1.5, 2.4), rot = 8 },
		{ offset = Vector3.new(8.5, 0.8, -11.4), size = Vector3.new(3.5, 1.6, 2.8), rot = 35 },
		{ offset = Vector3.new(10.6, 0.75, -4), size = Vector3.new(2.6, 1.3, 4.0), rot = -14 },
		{ offset = Vector3.new(10.5, 0.72, 4.5), size = Vector3.new(2.8, 1.2, 3.4), rot = 22 },
		{ offset = Vector3.new(8.2, 0.8, 11.6), size = Vector3.new(3.6, 1.5, 2.6), rot = -28 },
		{ offset = Vector3.new(-1.5, 0.7, 12.4), size = Vector3.new(4.0, 1.2, 2.2), rot = 10 },
		{ offset = Vector3.new(-9.8, 0.78, 11.2), size = Vector3.new(3.4, 1.4, 2.8), rot = 42 },
		{ offset = Vector3.new(-10.5, 0.7, -5.5), size = Vector3.new(2.4, 1.1, 3.6), rot = -15 },
	}) do
		local boulder = makePart(
			parent,
			"PondBoulder" .. index,
			rock.size,
			CFrame.new(position + rock.offset) * CFrame.Angles(0, math.rad(rock.rot), 0),
			index % 2 == 0 and Color3.fromRGB(134, 136, 126) or Color3.fromRGB(152, 150, 138),
			Enum.Material.Slate
		)
		boulder.Shape = Enum.PartType.Ball
		boulder.CanCollide = false
	end

	-- Small wooden viewing pier on the west side
	for zOffset = -2.2, 2.2, 1.1 do
		makePart(
			parent,
			"PondPierPlank",
			Vector3.new(5.5, 0.22, 0.9),
			CFrame.new(position + Vector3.new(-9.5, 0.92, zOffset)),
			WOOD_COLOR,
			Enum.Material.WoodPlanks
		)
	end
	for _, postOffset in ipairs({
		Vector3.new(-7.1, 0.75, -2.3),
		Vector3.new(-7.1, 0.75, 2.3),
		Vector3.new(-11.8, 0.75, -2.3),
		Vector3.new(-11.8, 0.75, 2.3),
	}) do
		addVerticalCylinder(parent, "PondPierPost", position + postOffset, 1.4, 0.36, DARK_WOOD_COLOR, Enum.Material.Wood)
	end

	for index, offset in ipairs({
		Vector3.new(-4.5, 0.65, -4),
		Vector3.new(2.8, 0.65, 2.5),
		Vector3.new(-1.5, 0.65, 7.2),
		Vector3.new(4.5, 0.65, -6.5),
	}) do
		local pad = makePart(
			parent,
			"PondLilyPad" .. index,
			Vector3.new(2.1, 0.12, 1.7),
			CFrame.new(position + offset) * CFrame.Angles(0, math.rad(index * 38), 0),
			Color3.fromRGB(82, 136, 80),
			Enum.Material.SmoothPlastic
		)
		pad.Shape = Enum.PartType.Ball
		pad.CanCollide = false

		if index == 1 or index == 3 then
			local blossom = makePart(
				parent,
				"PondBlossom" .. index,
				Vector3.new(0.55, 0.35, 0.55),
				CFrame.new(position + offset + Vector3.new(0, 0.16, 0)),
				index == 1 and Color3.fromRGB(246, 224, 175) or Color3.fromRGB(236, 168, 178),
				Enum.Material.SmoothPlastic
			)
			blossom.Shape = Enum.PartType.Ball
			blossom.CanCollide = false
		end
	end

	for _, offset in ipairs({
		Vector3.new(-8.5, 1.2, -8.5),
		Vector3.new(8.5, 1.2, -6.5),
		Vector3.new(-8.5, 1.2, 8.2),
		Vector3.new(8.5, 1.2, 8.8),
	}) do
		addVerticalCylinder(
			parent,
			"PondReed",
			position + offset,
			1.5,
			0.1,
			Color3.fromRGB(104, 132, 82),
			Enum.Material.Grass
		).CanCollide = false
		addVerticalCylinder(
			parent,
			"PondCattail",
			position + offset + Vector3.new(0, 0.65, 0),
			0.45,
			0.2,
			DARK_WOOD_COLOR,
			Enum.Material.SmoothPlastic
		).CanCollide = false
	end
end

local function addBush(parent, position, scale)
	for index, cluster in ipairs({
		{ offset = Vector3.new(-1.1, 1.5, 0.25), size = Vector3.new(2.8, 2.0, 2.4) },
		{ offset = Vector3.new(0, 1.85, -0.15), size = Vector3.new(3.3, 2.4, 2.8) },
		{ offset = Vector3.new(1.15, 1.45, 0.2), size = Vector3.new(2.7, 1.9, 2.3) },
	}) do
		local bush = makePart(
			parent,
			"ParkBush",
			cluster.size * scale,
			CFrame.new(position + cluster.offset * scale),
			index == 2 and PLANT_COLOR or Color3.fromRGB(88, 130, 73),
			Enum.Material.Grass
		)
		bush.Shape = Enum.PartType.Ball
		bush.CanCollide = false
	end
end

local function addFlowerBed(parent, position)
	makePart(
		parent,
		"FlowerBedFrame",
		Vector3.new(10.8, 0.65, 5.8),
		CFrame.new(position + Vector3.new(0, 0.32, 0)),
		STONE_COLOR,
		Enum.Material.Concrete
	)
	makePart(
		parent,
		"FlowerBedSoil",
		Vector3.new(10, 0.68, 5),
		CFrame.new(position + Vector3.new(0, 0.36, 0)),
		Color3.fromRGB(98, 72, 52),
		Enum.Material.Ground
	)
	local palette = {
		Color3.fromRGB(238, 198, 108),
		Color3.fromRGB(224, 128, 134),
		Color3.fromRGB(246, 240, 218),
		Color3.fromRGB(186, 152, 214),
	}
	for row = -1, 1, 2 do
		for col = -3, 3 do
			local stemPos = position + Vector3.new(col * 1.35, 0.82, row * 1.15)
			local foliage = makePart(
				parent,
				"FlowerFoliage",
				Vector3.new(0.95, 0.45, 0.95),
				CFrame.new(stemPos),
				PLANT_COLOR,
				Enum.Material.Grass
			)
			foliage.Shape = Enum.PartType.Ball
			foliage.CanCollide = false

			local colorIndex = ((col + 4 + (row == 1 and 2 or 0)) % #palette) + 1
			local blossom = makePart(
				parent,
				"ParkFlower",
				Vector3.new(0.55, 0.45, 0.55),
				CFrame.new(stemPos + Vector3.new(0, 0.3, 0)),
				palette[colorIndex],
				Enum.Material.SmoothPlastic
			)
			blossom.Shape = Enum.PartType.Ball
			blossom.CanCollide = false
		end
	end
end

local function addBench(parent, position, rotationY)
	local baseCFrame = CFrame.new(position) * CFrame.Angles(0, math.rad(rotationY or 0), 0)
	for _, zOffset in ipairs({ -0.65, 0.1, 0.85 }) do
		makePart(
			parent,
			"LobbyBenchSeatSlat",
			Vector3.new(14.6, 0.25, 0.62),
			baseCFrame * CFrame.new(0, 1.82, zOffset),
			WOOD_COLOR,
			Enum.Material.WoodPlanks
		)
	end
	for _, yOffset in ipairs({ 2.45, 3.25 }) do
		makePart(
			parent,
			"LobbyBenchBackSlat",
			Vector3.new(14.6, 0.55, 0.28),
			baseCFrame * CFrame.new(0, yOffset, -1.2),
			WOOD_COLOR,
			Enum.Material.WoodPlanks
		)
	end
	for _, xOffset in ipairs({ -6.8, 0, 6.8 }) do
		makePart(
			parent,
			"LobbyBenchLeg",
			Vector3.new(0.45, 1.75, 2.3),
			baseCFrame * CFrame.new(xOffset, 0.9, 0),
			ACCENT_COLOR,
			Enum.Material.Metal
		)
		makePart(
			parent,
			"LobbyBenchBackPost",
			Vector3.new(0.42, 1.9, 0.35),
			baseCFrame * CFrame.new(xOffset, 2.7, -1.22),
			ACCENT_COLOR,
			Enum.Material.Metal
		)
	end
	for _, xOffset in ipairs({ -6.8, 6.8 }) do
		makePart(
			parent,
			"LobbyBenchArmrest",
			Vector3.new(0.5, 0.22, 2.2),
			baseCFrame * CFrame.new(xOffset, 2.45, -0.1),
			ACCENT_COLOR,
			Enum.Material.Metal
		)
	end
	for index, xOffset in ipairs({ -3.4, 3.4 }) do
		addSittableSeat(
			parent,
			"ParkBenchSeat" .. index,
			baseCFrame * CFrame.new(xOffset, 1.96, 0.1) * CFrame.Angles(0, math.pi, 0),
			Vector3.new(4.2, 0.3, 2.0),
			"Park Bench"
		)
	end
end

local function addHedgeRun(parent, axis, fixed, startPoint, endPoint)
	local middle = (startPoint + endPoint) / 2
	local length = endPoint - startPoint
	local curbSize = axis == "x" and Vector3.new(length + 0.6, 0.36, 2.2) or Vector3.new(2.2, 0.36, length + 0.6)
	local hedgeSize = axis == "x" and Vector3.new(length, 1.7, 1.6) or Vector3.new(1.6, 1.7, length)
	local pos = axis == "x" and Vector3.new(middle, 0.68, fixed) or Vector3.new(fixed, 0.68, middle)

	makePart(parent, "ParkHedgeCurb", curbSize, CFrame.new(pos), CURB_COLOR, Enum.Material.Concrete)
	makePart(parent, "ParkHedge", hedgeSize, CFrame.new(pos + Vector3.new(0, 0.85, 0)), PLANT_COLOR, Enum.Material.Grass)
end

local function addPlanterPot(parent, position)
	addVerticalCylinder(parent, "PlanterBase", position + Vector3.new(0, 0.72, 0), 0.35, 2.2, CURB_COLOR, Enum.Material.Concrete)
	addVerticalCylinder(parent, "PlanterPot", position + Vector3.new(0, 1.45, 0), 1.25, 2.0, Color3.fromRGB(168, 108, 78), Enum.Material.Brick)
	addVerticalCylinder(parent, "PlanterRim", position + Vector3.new(0, 2.15, 0), 0.24, 2.35, Color3.fromRGB(182, 120, 88), Enum.Material.Concrete)
	addVerticalCylinder(parent, "PlanterTrunk", position + Vector3.new(0, 2.7, 0), 1.0, 0.28, DARK_WOOD_COLOR, Enum.Material.Wood)

	local topiary = makePart(
		parent,
		"PlanterTopiary",
		Vector3.new(2.1, 2.1, 2.1),
		CFrame.new(position + Vector3.new(0, 3.6, 0)),
		Color3.fromRGB(78, 124, 68),
		Enum.Material.Grass
	)
	topiary.Shape = Enum.PartType.Ball
	topiary.CanCollide = false
end

local function addNoticeKiosk(parent, position, rotationY)
	local base = CFrame.new(position) * CFrame.Angles(0, math.rad(rotationY or 0), 0)
	for _, xOffset in ipairs({ -2.4, 2.4 }) do
		makePart(parent, "KioskPostBase", Vector3.new(0.75, 0.5, 0.75), base * CFrame.new(xOffset, 0.75, 0), STONE_COLOR, Enum.Material.Concrete)
		makePart(parent, "KioskPost", Vector3.new(0.42, 6.2, 0.42), base * CFrame.new(xOffset, 3.85, 0), DARK_WOOD_COLOR, Enum.Material.Wood)
	end
	makePart(parent, "KioskRoof", Vector3.new(6.4, 0.4, 2.2), base * CFrame.new(0, 7.1, 0), DARK_WOOD_COLOR, Enum.Material.WoodPlanks)
	makePart(parent, "KioskRoofTrim", Vector3.new(6.6, 0.22, 0.4), base * CFrame.new(0, 7.35, 0), BRASS_COLOR, Enum.Material.Metal)

	local board, _ = addFixedSign(
		parent,
		"ParkNoticeBoard",
		"PARK CHESS CLUB  ·  OPEN DAILY\nSit at any table & press E to play or watch",
		base * CFrame.new(0, 4.7, 0) * CFrame.Angles(0, math.rad(180), 0),
		Vector3.new(4.6, 2.7, 0.3),
		16,
		Color3.fromRGB(38, 49, 41),
		Color3.fromRGB(246, 240, 222)
	)
	board.Material = Enum.Material.Wood
end

local function addFestoonRun(parent, startPos, endPos, bulbCount)
	local span = endPos - startPos
	local length = span.Magnitude
	local mid = (startPos + endPos) / 2
	local wire = makePart(
		parent,
		"FestoonWire",
		Vector3.new(0.08, 0.08, length),
		CFrame.lookAt(mid, endPos),
		ACCENT_COLOR,
		Enum.Material.Metal
	)
	wire.CanCollide = false

	for i = 1, bulbCount do
		local alpha = i / (bulbCount + 1)
		local sag = math.sin(alpha * math.pi) * 0.65
		local pos = startPos:Lerp(endPos, alpha) - Vector3.new(0, sag + 0.22, 0)
		local bulb = makePart(
			parent,
			"FestoonBulb",
			Vector3.new(0.38, 0.42, 0.38),
			CFrame.new(pos),
			Color3.fromRGB(255, 228, 158),
			Enum.Material.Neon
		)
		bulb.Shape = Enum.PartType.Ball
		bulb.CanCollide = false
		if i % 2 == 1 then
			local light = Instance.new("PointLight")
			light.Color = Color3.fromRGB(255, 220, 145)
			light.Brightness = 0.75
			light.Range = 16
			light.Parent = bulb
		end
	end
end

local function addFenceRun(parent, axis, fixed, startPoint, endPoint)
	local middle = (startPoint + endPoint) / 2
	local length = endPoint - startPoint
	for _, railHeight in ipairs({ 0.9, 1.65 }) do
		local railSize
		local railPosition
		if axis == "x" then
			railSize = Vector3.new(length, 0.22, 0.24)
			railPosition = Vector3.new(middle, railHeight, fixed)
		else
			railSize = Vector3.new(0.24, 0.22, length)
			railPosition = Vector3.new(fixed, railHeight, middle)
		end
		makePart(
			parent,
			"ParkPerimeterRail",
			railSize,
			CFrame.new(railPosition),
			WOOD_COLOR,
			Enum.Material.WoodPlanks
		)
	end

	local function addPost(point)
		local postPosition = axis == "x"
			and Vector3.new(point, 1.27, fixed)
			or Vector3.new(fixed, 1.27, point)
		makePart(
			parent,
			"ParkPerimeterPost",
			Vector3.new(0.38, 1.54, 0.38),
			CFrame.new(postPosition),
			ACCENT_COLOR,
			Enum.Material.Wood
		)
	end

	local point = startPoint
	while point < endPoint do
		addPost(point)
		point += 10
	end
	addPost(endPoint)
end

local function addWindMotes(parent, position, index)
	local anchor = makePart(
		parent,
		"WindMoteAnchor" .. index,
		Vector3.new(0.1, 0.1, 0.1),
		CFrame.new(position),
		Color3.new(1, 1, 1)
	)
	anchor.Transparency = 1
	anchor.CanCollide = false
	anchor.CastShadow = false

	local attachment = Instance.new("Attachment")
	attachment.Name = "WindMoteAttachment"
	attachment.Parent = anchor

	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = "SunlitWindMotes"
	emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	emitter.Rate = 1.2
	emitter.Lifetime = NumberRange.new(4, 7)
	emitter.Speed = NumberRange.new(0.35, 1.1)
	emitter.Acceleration = Vector3.new(0.6, 0.15, 0)
	emitter.Drag = 0.6
	emitter.WindAffectsDrag = true
	emitter.SpreadAngle = Vector2.new(180, 90)
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.08),
		NumberSequenceKeypoint.new(0.5, 0.13),
		NumberSequenceKeypoint.new(1, 0.04),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.55),
		NumberSequenceKeypoint.new(0.5, 0.28),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Color = ColorSequence.new(
		Color3.fromRGB(211, 229, 174),
		Color3.fromRGB(255, 231, 173)
	)
	emitter.LightEmission = 0.35
	emitter.Rotation = NumberRange.new(0, 360)
	emitter.RotSpeed = NumberRange.new(-18, 18)
	emitter.Parent = attachment
end

local function buildTable(parent, tableId, position)
	local model = Instance.new("Model")
	model.Name = "ChessTable_" .. tableId
	model.Parent = parent

	local center = Vector3.new(position.X, 0, position.Z)
	makePart(model, "Tabletop", Vector3.new(14, 0.72, 11), CFrame.new(center + Vector3.new(0, 3.34, 0)), WOOD_COLOR, Enum.Material.WoodPlanks)
	makePart(model, "TableApron", Vector3.new(12.6, 0.36, 9.6), CFrame.new(center + Vector3.new(0, 2.82, 0)), DARK_WOOD_COLOR, Enum.Material.Wood)

	-- Chessboard outer frame (sits outside the 6.56 x 6.56 tile area)
	for _, border in ipairs({
		{ offset = Vector3.new(0, 3.76, -3.48), size = Vector3.new(7.36, 0.16, 0.36) },
		{ offset = Vector3.new(0, 3.76, 3.48), size = Vector3.new(7.36, 0.16, 0.36) },
		{ offset = Vector3.new(-3.48, 3.76, 0), size = Vector3.new(0.36, 0.16, 6.6) },
		{ offset = Vector3.new(3.48, 3.76, 0), size = Vector3.new(0.36, 0.16, 6.6) },
	}) do
		local framePart = makePart(model, "BoardFrame", border.size, CFrame.new(center + border.offset), DARK_WOOD_COLOR, Enum.Material.Wood)
		framePart.CanCollide = false
	end

	-- Decorative chess clock prop on the side of the table + captured-piece side trays
	for _, xSide in ipairs({ -5.1, 5.1 }) do
		local tray = makePart(model, "CapturedPieceTray", Vector3.new(1.5, 0.08, 6.2), CFrame.new(center + Vector3.new(xSide, 3.74, 0)), DARK_WOOD_COLOR, Enum.Material.Wood)
		tray.CanCollide = false
	end
	makePart(model, "ChessClockBody", Vector3.new(0.75, 0.55, 1.35), CFrame.new(center + Vector3.new(5.1, 4.02, 0)), DARK_WOOD_COLOR, Enum.Material.Wood)
	for _, zSide in ipairs({ -0.34, 0.34 }) do
		local dial = addVerticalCylinder(
			model,
			"ChessClockDial",
			center + Vector3.new(4.72, 3.98, zSide),
			0.05,
			0.36,
			Color3.fromRGB(244, 240, 224),
			Enum.Material.SmoothPlastic
		)
		dial.CFrame = CFrame.new(center + Vector3.new(4.72, 3.98, zSide)) * CFrame.Angles(0, math.rad(90), 0)
		dial.CanCollide = false
	end

	local boardSkin = Cosmetics.BoardSkins.classic
	local boardTiles = {}
	for _, dx in ipairs({ -5.8, 5.8 }) do
		for _, dz in ipairs({ -4.3, 4.3 }) do
			makePart(model, "TableLeg", Vector3.new(0.68, 2.95, 0.68), CFrame.new(center + Vector3.new(dx, 1.48, dz)), DARK_WOOD_COLOR, Enum.Material.Wood)
			makePart(model, "TableLegFoot", Vector3.new(0.82, 0.2, 0.82), CFrame.new(center + Vector3.new(dx, 0.1, dz)), BRASS_COLOR, Enum.Material.Metal)
		end
	end

	local tileSize = 0.82
	for row = 1, 8 do
		for column = 1, 8 do
			local lightSquare = (row + column) % 2 == 0
			local tile = makePart(
				model,
				"BoardSquare",
				Vector3.new(tileSize, 0.12, tileSize),
				CFrame.new(center + Vector3.new((column - 4.5) * tileSize, 3.78, (row - 4.5) * tileSize)),
				lightSquare and boardSkin.light or boardSkin.dark
			)
			tile.CanCollide = false
			table.insert(boardTiles, { part = tile, light = lightSquare })
		end
	end

	local seats = {}
	for _, side in ipairs({ -1, 1 }) do
		local chairPosition = center + Vector3.new(0, 0, side * 8)
		local seat = Instance.new("Seat")
		seat.Name = side == 1 and "WhiteSeat" or "BlackSeat"
		seat.Size = Vector3.new(4, 0.5, 3.4)
		seat.CFrame = CFrame.new(chairPosition + Vector3.new(0, 1.4, 0))
			* CFrame.Angles(0, side == -1 and math.pi or 0, 0)
		seat.Color = WOOD_COLOR
		seat.Material = Enum.Material.WoodPlanks
		seat.Anchored = true
		seat.Parent = model
		seats[side == 1 and "white" or "black"] = seat

		makePart(model, "ChairBackTop", Vector3.new(4.1, 0.7, 0.42), CFrame.new(chairPosition + Vector3.new(0, 3.9, side * 1.5)), WOOD_COLOR, Enum.Material.WoodPlanks)
		makePart(model, "ChairBackMid", Vector3.new(3.7, 0.5, 0.32), CFrame.new(chairPosition + Vector3.new(0, 2.85, side * 1.5)), WOOD_COLOR, Enum.Material.WoodPlanks)
		for _, dx in ipairs({ -1.8, 1.8 }) do
			makePart(model, "ChairBackPost", Vector3.new(0.36, 2.9, 0.42), CFrame.new(chairPosition + Vector3.new(dx, 2.8, side * 1.5)), ACCENT_COLOR, Enum.Material.Metal)
			makePart(model, "ChairArmrest", Vector3.new(0.38, 0.24, 2.8), CFrame.new(chairPosition + Vector3.new(dx, 2.3, side * 0.2)), WOOD_COLOR, Enum.Material.Wood)
			makePart(model, "ChairArmSupport", Vector3.new(0.28, 0.85, 0.28), CFrame.new(chairPosition + Vector3.new(dx, 1.85, -side * 1.0)), ACCENT_COLOR, Enum.Material.Metal)
			for _, dz in ipairs({ -1.2, 1.2 }) do
				makePart(model, "ChairLeg", Vector3.new(0.32, 1.35, 0.32), CFrame.new(chairPosition + Vector3.new(dx, 0.68, dz)), ACCENT_COLOR, Enum.Material.Metal)
			end
		end
	end

	local promptAnchor = makePart(
		model,
		"TablePromptAnchor",
		Vector3.new(1, 0.3, 1),
		CFrame.new(center + Vector3.new(0, 4.5, 0)),
		ACCENT_COLOR
	)
	promptAnchor.Transparency = 1
	promptAnchor.CanCollide = false

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "TableAction"
	prompt.ActionText = "Join 1v1"
	prompt.ObjectText = "Table " .. tableId
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = promptAnchor

	for _, xOffset in ipairs({ -1.8, 1.8 }) do
		addVerticalCylinder(model, "TableSignPost", center + Vector3.new(xOffset, 4.25, -5.4), 1.15, 0.16, ACCENT_COLOR, Enum.Material.Metal)
	end
	local _, statusLabel = addFixedSign(
		model,
		"TableStatus",
		"OPEN  ·  1v1",
		CFrame.new(center + Vector3.new(0, 5.1, -5.4)) * CFrame.Angles(0, math.rad(180), 0),
		Vector3.new(5, 1.1, 0.2),
		18
	)

	return {
		id = tableId,
		model = model,
		prompt = prompt,
		statusLabel = statusLabel,
		center = center,
		boardTiles = boardTiles,
		seats = seats,
		appearance = {
			boardSkin = "classic",
			pieceSkin = "classic",
			pieceEffect = "none",
			moveEffect = "none",
		},
		waitingPlayer = nil,
		matchId = nil,
	}
end

-- A tall landmark gives new players one clear visual target from the gate.
local function addKingMonument(parent, position)
	local monument = Instance.new("Model")
	monument.Name = "GrandKingMonument"
	monument.Parent = parent

	addVerticalCylinder(monument, "MonumentPlaza", position + Vector3.new(0, 0.64, 0), 0.28, 18, PATH_COLOR, Enum.Material.Cobblestone)
	addVerticalCylinder(monument, "MonumentBase", position + Vector3.new(0, 1.05, 0), 0.58, 8.8, CURB_COLOR, Enum.Material.Concrete)
	addVerticalCylinder(monument, "MonumentPedestal", position + Vector3.new(0, 1.85, 0), 1.1, 5.2, STONE_COLOR, Enum.Material.Marble)
	addVerticalCylinder(monument, "KingBody", position + Vector3.new(0, 4.0, 0), 3.4, 2.6, DARK_WOOD_COLOR, Enum.Material.Wood)
	addVerticalCylinder(monument, "KingCollar", position + Vector3.new(0, 5.85, 0), 0.28, 3.5, BRASS_COLOR, Enum.Material.Metal)
	addVerticalCylinder(monument, "KingCrown", position + Vector3.new(0, 6.75, 0), 1.55, 2.2, ACCENT_COLOR, Enum.Material.Metal)
	makePart(monument, "KingCrossStem", Vector3.new(0.34, 1.75, 0.34), CFrame.new(position + Vector3.new(0, 8.15, 0)), BRASS_COLOR, Enum.Material.Metal)
	makePart(monument, "KingCrossBar", Vector3.new(1.25, 0.34, 0.34), CFrame.new(position + Vector3.new(0, 8.48, 0)), BRASS_COLOR, Enum.Material.Metal)

	for index, offset in ipairs({
		Vector3.new(-5.9, 0, -5.9), Vector3.new(5.9, 0, -5.9),
		Vector3.new(-5.9, 0, 5.9), Vector3.new(5.9, 0, 5.9),
	}) do
		addLight(monument, position + offset)
		addPlanterPot(monument, position + offset * 0.72 + Vector3.new(0, 0, index % 2 == 0 and 1.5 or -1.5))
	end

	addFixedSign(
		monument,
		"MonumentSign",
		"THE GRANDMASTER'S GARDEN",
		CFrame.new(position + Vector3.new(0, 3.15, 4.48)) * CFrame.Angles(0, math.rad(180), 0),
		Vector3.new(7.3, 1.1, 0.18),
		14,
		ACCENT_COLOR,
		Color3.fromRGB(248, 245, 232)
	)
end

local function addSteppingStonePath(parent, name, fromPosition, toPosition, count)
	for index = 1, count do
		local alpha = index / (count + 1)
		local position = fromPosition:Lerp(toPosition, alpha)
		local stone = makePart(
			parent,
			name,
			Vector3.new(2.1, 0.16, 1.5),
			CFrame.new(position + Vector3.new(0, 0.72, 0)) * CFrame.Angles(0, math.rad((index % 2 == 0) and 12 or -12), 0),
			Color3.fromRGB(205, 202, 187),
			Enum.Material.Cobblestone
		)
		stone.CanCollide = false
	end
end

function MapBuilder.build()
	local existing = workspace:FindFirstChild("ReadyChessGoMap")
	if existing then
		existing:Destroy()
	end
	for _, descendant in ipairs(workspace:GetDescendants()) do
		if descendant:IsA("SpawnLocation") then
			descendant:Destroy()
		end
	end

	local map = Instance.new("Folder")
	map.Name = "ReadyChessGoMap"
	map.Parent = workspace

	local baseplate = workspace:FindFirstChild("Baseplate")
	if baseplate and baseplate:IsA("BasePart") then
		baseplate:Destroy()
	end

	Lighting.ClockTime = 16.0
	Lighting.Brightness = 2.2
	Lighting.Ambient = Color3.fromRGB(116, 121, 112)
	Lighting.OutdoorAmbient = Color3.fromRGB(157, 167, 151)
	Lighting.EnvironmentDiffuseScale = 0.65
	Lighting.EnvironmentSpecularScale = 0.85
	Lighting.ShadowSoftness = 0.35
	Lighting.FogColor = Color3.fromRGB(202, 219, 196)
	Lighting.FogEnd = 700
	workspace.GlobalWind = Vector3.new(8, 0, 2)

	local atmosphere = Lighting:FindFirstChild("ReadyChessGoAtmosphere")
	if not atmosphere then
		atmosphere = Instance.new("Atmosphere")
		atmosphere.Name = "ReadyChessGoAtmosphere"
		atmosphere.Parent = Lighting
	end
	atmosphere.Density = 0.22
	atmosphere.Offset = 0.12
	atmosphere.Color = Color3.fromRGB(205, 222, 200)
	atmosphere.Decay = Color3.fromRGB(125, 146, 117)
	atmosphere.Glare = 0.12
	atmosphere.Haze = 0.8

	local bloom = Lighting:FindFirstChild("ReadyChessGoBloom")
	if not bloom then
		bloom = Instance.new("BloomEffect")
		bloom.Name = "ReadyChessGoBloom"
		bloom.Parent = Lighting
	end
	bloom.Intensity = 0.16
	bloom.Size = 22
	bloom.Threshold = 1.25

	local colorCorrection = Lighting:FindFirstChild("ReadyChessGoColor")
	if not colorCorrection then
		colorCorrection = Instance.new("ColorCorrectionEffect")
		colorCorrection.Name = "ReadyChessGoColor"
		colorCorrection.Parent = Lighting
	end
	colorCorrection.Brightness = 0.02
	colorCorrection.Contrast = 0.06
	colorCorrection.Saturation = 0.08
	colorCorrection.TintColor = Color3.fromRGB(255, 246, 230)

	local sunRays = Lighting:FindFirstChild("ReadyChessGoSunRays")
	if not sunRays then
		sunRays = Instance.new("SunRaysEffect")
		sunRays.Name = "ReadyChessGoSunRays"
		sunRays.Parent = Lighting
	end
	sunRays.Intensity = 0.06
	sunRays.Spread = 0.78

	local clouds = workspace.Terrain:FindFirstChild("ReadyChessGoClouds")
	if not clouds then
		clouds = Instance.new("Clouds")
		clouds.Name = "ReadyChessGoClouds"
		clouds.Parent = workspace.Terrain
	end
	clouds.Cover = 0.28
	clouds.Density = 0.34
	clouds.Color = Color3.fromRGB(245, 246, 239)

	makePart(map, "ParkLawn", Vector3.new(340, 1, 300), CFrame.new(0, 0, 0), FLOOR_COLOR, Enum.Material.Grass)
	for _, hill in ipairs({
		{ name = "NorthwestGreen", position = Vector3.new(-115, -4, -133), size = Vector3.new(70, 22, 32), color = Color3.fromRGB(92, 123, 75) },
		{ name = "NorthGreen", position = Vector3.new(0, -5, -136), size = Vector3.new(80, 24, 28), color = Color3.fromRGB(101, 132, 81) },
		{ name = "NortheastGreen", position = Vector3.new(115, -4, -133), size = Vector3.new(70, 22, 32), color = Color3.fromRGB(91, 123, 76) },
		{ name = "SouthwestGreen", position = Vector3.new(-115, -4, 133), size = Vector3.new(70, 22, 32), color = Color3.fromRGB(100, 130, 79) },
		{ name = "SouthGreen", position = Vector3.new(0, -5, 136), size = Vector3.new(80, 24, 28), color = Color3.fromRGB(89, 120, 74) },
		{ name = "SoutheastGreen", position = Vector3.new(115, -4, 133), size = Vector3.new(70, 22, 32), color = Color3.fromRGB(99, 130, 80) },
		{ name = "WestGreen", position = Vector3.new(-148, -5, 0), size = Vector3.new(40, 20, 90), color = Color3.fromRGB(94, 125, 77) },
		{ name = "EastGreen", position = Vector3.new(148, -5, 0), size = Vector3.new(40, 20, 90), color = Color3.fromRGB(99, 130, 80) },
	}) do
		addBackdropHill(map, hill.name, hill.position, hill.size, hill.color)
	end
	for _, x in ipairs({ -140, -105, -70, -35, 35, 70, 105, 140 }) do
		addTree(map, Vector3.new(x, 0, -108), 1.25)
		addTree(map, Vector3.new(x, 0, 108), 1.25)
	end
	for _, z in ipairs({ -60, -30, 30, 60 }) do
		addTree(map, Vector3.new(-110, 0, z), 1.25)
		addTree(map, Vector3.new(110, 0, z), 1.25)
	end
	makePart(
		map,
		"ChessPlaza",
		Vector3.new(148, 0.16, 104),
		CFrame.new(0, 0.58, -7),
		Color3.fromRGB(196, 194, 182),
		Enum.Material.Concrete
	)
	-- Plaza stone border curbs
	for _, curb in ipairs({
		{ pos = Vector3.new(0, 0.62, -59.4), size = Vector3.new(149.6, 0.24, 0.8) },
		{ pos = Vector3.new(0, 0.62, 45.4), size = Vector3.new(149.6, 0.24, 0.8) },
		{ pos = Vector3.new(-74.4, 0.62, -7), size = Vector3.new(0.8, 0.24, 104) },
		{ pos = Vector3.new(74.4, 0.62, -7), size = Vector3.new(0.8, 0.24, 104) },
	}) do
		makePart(map, "PlazaCurb", curb.size, CFrame.new(curb.pos), CURB_COLOR, Enum.Material.Concrete)
	end

	makePart(
		map,
		"MainParkPath",
		Vector3.new(13, 0.14, 148),
		CFrame.new(0, 0.72, 0),
		PATH_COLOR,
		Enum.Material.Cobblestone
	)
	for _, xOffset in ipairs({ -6.8, 6.8 }) do
		makePart(map, "MainPathCurb", Vector3.new(0.6, 0.18, 148), CFrame.new(xOffset, 0.74, 0), CURB_COLOR, Enum.Material.Concrete)
	end

	makePart(
		map,
		"CrossParkPath",
		Vector3.new(176, 0.14, 12),
		CFrame.new(0, 0.72, -7),
		PATH_COLOR,
		Enum.Material.Cobblestone
	)
	for _, zOffset in ipairs({ -13.3, -0.7 }) do
		makePart(map, "CrossPathCurb", Vector3.new(176, 0.18, 0.6), CFrame.new(0, 0.74, zOffset), CURB_COLOR, Enum.Material.Concrete)
	end

	-- Connecting paths to Fountain and Pond
	makePart(map, "FountainPath", Vector3.new(5.5, 0.14, 34), CFrame.new(-32, 0.72, -30), PATH_COLOR, Enum.Material.Cobblestone)
	makePart(map, "PondPath", Vector3.new(5.5, 0.14, 34), CFrame.new(69, 0.72, -30), PATH_COLOR, Enum.Material.Cobblestone)

	-- Central plaza chess medallion at the path intersection (0, 0.74, -7)
	addVerticalCylinder(map, "PlazaMedallionOuter", Vector3.new(0, 0.73, -7), 0.16, 17.5, CURB_COLOR, Enum.Material.Concrete)
	addVerticalCylinder(map, "PlazaMedallionInner", Vector3.new(0, 0.75, -7), 0.16, 15.5, Color3.fromRGB(214, 211, 198), Enum.Material.Marble)
	for row = 1, 4 do
		for col = 1, 4 do
			local isLight = (row + col) % 2 == 0
			local tile = makePart(
				map,
				"PlazaMedallionTile",
				Vector3.new(2.1, 0.04, 2.1),
				CFrame.new((col - 2.5) * 2.1, 0.84, -7 + (row - 2.5) * 2.1),
				isLight and Color3.fromRGB(238, 236, 226) or Color3.fromRGB(72, 76, 73),
				Enum.Material.Marble
			)
			tile.CanCollide = false
		end
	end

	-- Ornate Park Entrance Gate
	for _, x in ipairs({ -24, 24 }) do
		makePart(map, "ParkGatePillarBase", Vector3.new(3.2, 2.2, 3.2), CFrame.new(x, 1.1, 49), STONE_COLOR, Enum.Material.Concrete)
		makePart(map, "ParkGatePillarCap", Vector3.new(3.6, 0.45, 3.6), CFrame.new(x, 2.35, 49), CURB_COLOR, Enum.Material.Concrete)
		makePart(
			map,
			"ParkSignPost",
			Vector3.new(1.5, 16, 1.5),
			CFrame.new(x, 10.2, 49),
			DARK_WOOD_COLOR,
			Enum.Material.Wood
		)
		-- Hanging lantern on inner side of each gatepost
		local lanternX = x < 0 and x + 1.8 or x - 1.8
		makePart(map, "GateLanternArm", Vector3.new(2.2, 0.22, 0.22), CFrame.new((x + lanternX) / 2, 11.2, 49), ACCENT_COLOR, Enum.Material.Metal)
		local gateLantern = makePart(map, "GateLantern", Vector3.new(0.85, 1.05, 0.85), CFrame.new(lanternX, 10.4, 49), Color3.fromRGB(255, 228, 165), Enum.Material.Neon)
		gateLantern.CanCollide = false
		local gateLight = Instance.new("PointLight")
		gateLight.Color = Color3.fromRGB(255, 220, 150)
		gateLight.Brightness = 1.6
		gateLight.Range = 22
		gateLight.Parent = gateLantern
	end
	makePart(
		map,
		"ParkGateBeam",
		Vector3.new(52, 1.4, 2.0),
		CFrame.new(0, 17.5, 49),
		WOOD_COLOR,
		Enum.Material.WoodPlanks
	)
	makePart(
		map,
		"ParkGateCanopy",
		Vector3.new(56, 0.6, 4.4),
		CFrame.new(0, 18.5, 49),
		DARK_WOOD_COLOR,
		Enum.Material.WoodPlanks
	)
	makePart(
		map,
		"ParkGateRidge",
		Vector3.new(57, 0.35, 1.4),
		CFrame.new(0, 18.95, 49),
		BRASS_COLOR,
		Enum.Material.Metal
	)
	addFixedSign(
		map,
		"LobbyTitle",
		"READY CHESS GO",
		CFrame.new(0, 13.4, 49) * CFrame.Angles(0, math.rad(180), 0),
		Vector3.new(44, 5.2, 0.6),
		38
	)
	addFixedSign(
		map,
		"ParkSubtitle",
		"PUBLIC CHESS GARDEN",
		CFrame.new(0, 9.6, 49) * CFrame.Angles(0, math.rad(180), 0),
		Vector3.new(30, 1.7, 0.6),
		18
	)
	-- Physical park signposts instead of floating BillboardGui
	addNoticeKiosk(map, Vector3.new(-13, 0, 34), 22)
	do
		local signPos = Vector3.new(11.5, 0, 36)
		local signBase = CFrame.new(signPos) * CFrame.Angles(0, math.rad(-22), 0)
		makePart(map, "GuideSignBase", Vector3.new(1.0, 0.5, 1.0), signBase * CFrame.new(0, 0.75, 0), STONE_COLOR, Enum.Material.Concrete)
		makePart(map, "GuideSignPost", Vector3.new(0.42, 4.4, 0.42), signBase * CFrame.new(0, 2.9, 0), DARK_WOOD_COLOR, Enum.Material.Wood)
		local board, _ = addFixedSign(
			map,
			"PlayInstructionsSign",
			"WALK TO A TABLE\nTO PLAY OR WATCH",
			signBase * CFrame.new(0, 4.6, 0) * CFrame.Angles(0, math.rad(180), 0),
			Vector3.new(4.8, 1.9, 0.32),
			16,
			Color3.fromRGB(43, 52, 46),
			Color3.fromRGB(248, 245, 232)
		)
		board.Material = Enum.Material.Wood
	end

	for _, pos in ipairs({
		Vector3.new(-20, 0, 49),
		Vector3.new(20, 0, 49),
		Vector3.new(-9.5, 0, 58),
		Vector3.new(9.5, 0, 58),
		Vector3.new(-11, 0, -16),
		Vector3.new(11, 0, -16),
		Vector3.new(-11, 0, 2),
		Vector3.new(11, 0, 2),
	}) do
		addPlanterPot(map, pos)
	end

	addHedgeRun(map, "x", 45.6, -74, -27)
	addHedgeRun(map, "x", 45.6, 27, 74)
	addHedgeRun(map, "x", -59.6, -74, -44)
	addHedgeRun(map, "x", -59.6, 52, 74)

	-- Warm overhead festoon string lights across the central chess court
	local festoonPosts = {
		Vector3.new(-14, 0, 6),
		Vector3.new(14, 0, 6),
		Vector3.new(-14, 0, -20),
		Vector3.new(14, 0, -20),
	}
	for _, postPos in ipairs(festoonPosts) do
		addVerticalCylinder(map, "FestoonPostBase", postPos + Vector3.new(0, 0.7, 0), 0.5, 1.1, STONE_COLOR, Enum.Material.Concrete)
		addVerticalCylinder(map, "FestoonPost", postPos + Vector3.new(0, 6.2, 0), 11.2, 0.28, ACCENT_COLOR, Enum.Material.Metal)
	end
	addFestoonRun(map, Vector3.new(-14, 11.4, 6), Vector3.new(14, 11.4, 6), 7)
	addFestoonRun(map, Vector3.new(-14, 11.4, -20), Vector3.new(14, 11.4, -20), 7)
	addFestoonRun(map, Vector3.new(-14, 11.4, 6), Vector3.new(-14, 11.4, -20), 6)
	addFestoonRun(map, Vector3.new(14, 11.4, 6), Vector3.new(14, 11.4, -20), 6)

	for _, position in ipairs({
		Vector3.new(-70, 0.6, -48),
		Vector3.new(70, 0.6, -48),
		Vector3.new(-70, 0.6, 8),
		Vector3.new(70, 0.6, 8),
		Vector3.new(-70, 0.6, 54),
		Vector3.new(70, 0.6, 54),
	}) do
		addLight(map, position)
	end

	for _, position in ipairs({
		Vector3.new(-72, 0, -55),
		Vector3.new(-72, 0, -20),
		Vector3.new(-72, 0, 45),
		Vector3.new(72, 0, -55),
		Vector3.new(72, 0, -20),
		Vector3.new(72, 0, 45),
	}) do
		addTree(map, position, 1)
	end
	for _, position in ipairs({
		Vector3.new(-42, 0, 48),
		Vector3.new(42, 0, 48),
		Vector3.new(-58, 0, 12),
		Vector3.new(58, 0, 12),
	}) do
		addTree(map, position, 1.15)
	end
	-- Blossom accent trees near the fountain, pergola, and entrance
	for _, position in ipairs({
		Vector3.new(-48, 0, -58),
		Vector3.new(56, 0, -64),
		Vector3.new(-16, 0, 56),
		Vector3.new(16, 0, 56),
	}) do
		addTree(map, position, 0.95, true)
	end
	for index, position in ipairs({
		Vector3.new(-34, 5, 6),
		Vector3.new(34, 5, 6),
		Vector3.new(0, 5, 37),
		Vector3.new(0, 5, -45),
	}) do
		addWindMotes(map, position, index)
	end
	addFountain(map, Vector3.new(-32, 0, -55))
	addKingMonument(map, Vector3.new(0, 0, -66))
	addSteppingStonePath(map, "FountainSteppingStone", Vector3.new(-20, 0, -54), Vector3.new(-8, 0, -62), 5)
	addSteppingStonePath(map, "GardenSteppingStone", Vector3.new(8, 0, -66), Vector3.new(22, 0, -66), 5)
	makePart(
		map,
		"GardenPergolaPath",
		Vector3.new(44, 0.14, 4),
		CFrame.new(18, 0.72, -66),
		PATH_COLOR,
		Enum.Material.Cobblestone
	)
	addPergola(map, Vector3.new(36, 0, -66))
	addParkPond(map, Vector3.new(83, 0, -47))
	addBush(map, Vector3.new(23, 0, -69), 0.7)
	addBush(map, Vector3.new(50, 0, -69), 0.7)

	for _, position in ipairs({
		Vector3.new(-76, 0, -32),
		Vector3.new(76, 0, -32),
		Vector3.new(-76, 0, 31),
		Vector3.new(76, 0, 31),
		Vector3.new(-14, 0, 49),
		Vector3.new(14, 0, 49),
	}) do
		addFlowerBed(map, position)
	end
	for _, position in ipairs({
		Vector3.new(-58, 0, -48),
		Vector3.new(58, 0, -48),
		Vector3.new(-58, 0, 42),
		Vector3.new(58, 0, 42),
	}) do
		addBush(map, position, 1)
	end
	for _, x in ipairs({ -75, 75 }) do
		addBush(map, Vector3.new(x, 0, -67), 0.65)
		addBush(map, Vector3.new(x, 0, 67), 0.65)
	end
	for _, z in ipairs({ -53, -30, 18, 44 }) do
		addBush(map, Vector3.new(-87, 0, z), 0.65)
		addBush(map, Vector3.new(87, 0, z), 0.65)
	end

	for _, position in ipairs({
		Vector3.new(-66, 0, -25),
		Vector3.new(66, 0, -25),
		Vector3.new(-66, 0, 15),
		Vector3.new(66, 0, 15),
	}) do
		addBench(map, position, 0)
	end
	for _, position in ipairs({
		Vector3.new(-56, 0, -25),
		Vector3.new(56, 0, -25),
		Vector3.new(-56, 0, 15),
		Vector3.new(56, 0, 15),
	}) do
		addParkBin(map, position)
	end

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "LobbySpawn"
	spawn.Size = Vector3.new(5, 1, 5)
	spawn.CFrame = CFrame.lookAt(Vector3.new(0, 1, 66), Vector3.new(0, 1, 49))
	spawn.Color = ACCENT_COLOR
	spawn.Material = Enum.Material.SmoothPlastic
	spawn.Transparency = 1
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Parent = map

	addFenceRun(map, "x", -71, -91, -9)
	addFenceRun(map, "x", -71, 9, 91)
	addFenceRun(map, "x", 71, -91, -9)
	addFenceRun(map, "x", 71, 9, 91)
	for _, x in ipairs({ -91, 91 }) do
		addFenceRun(map, "z", x, -71, -13)
		addFenceRun(map, "z", x, -1, 71)
	end

	for _, x in ipairs({ -96, 96 }) do
		local boundary = makePart(map, "ParkBoundary", Vector3.new(2, 24, 154), CFrame.new(x, 12, 0), FLOOR_COLOR)
		boundary.Transparency = 1
		boundary.CastShadow = false
	end
	for _, z in ipairs({ -76, 76 }) do
		local boundary = makePart(map, "ParkBoundary", Vector3.new(194, 24, 2), CFrame.new(0, 12, z), FLOOR_COLOR)
		boundary.Transparency = 1
		boundary.CastShadow = false
	end

	local tablesFolder = Instance.new("Folder")
	tablesFolder.Name = "ChessTables"
	tablesFolder.Parent = map

	local tables = {}
	local positions = {
		Vector3.new(-48, 0, -32),
		Vector3.new(48, 0, -32),
		Vector3.new(-24, 0, 20),
		Vector3.new(24, 0, 20),
		Vector3.new(20, 0, -45),
	}

	for index, position in ipairs(positions) do
		tables[index] = buildTable(tablesFolder, index, position)
	end

	return tables
end

function MapBuilder.setTableStatus(tableInfo, state, detail)
	if state == "waiting" then
		tableInfo.prompt.ActionText = "Join or Cancel"
		tableInfo.statusLabel.Text = "WAITING FOR PLAYER"
	elseif state == "playing" then
		tableInfo.prompt.ActionText = "Watch Match"
		tableInfo.statusLabel.Text = detail or "MATCH IN PROGRESS"
	else
		tableInfo.prompt.ActionText = "Join 1v1"
		tableInfo.statusLabel.Text = "OPEN  ·  1v1"
	end
end

function MapBuilder.setAppearance(tableInfo, appearance)
	local boardSkinName = appearance.boardSkin
	local pieceSkinName = appearance.pieceSkin
	local pieceEffectName = appearance.pieceEffect
	local moveEffectName = appearance.moveEffect

	if Cosmetics.BoardSkins[boardSkinName] then
		tableInfo.appearance.boardSkin = boardSkinName
		local colors = Cosmetics.BoardSkins[boardSkinName]
		for _, tile in ipairs(tableInfo.boardTiles) do
			tile.part.Color = tile.light and colors.light or colors.dark
			tile.part.Material = colors.material or Enum.Material.SmoothPlastic
		end
	end
	if Cosmetics.PieceSkins[pieceSkinName] then
		tableInfo.appearance.pieceSkin = pieceSkinName
	end
	if pieceEffectName and Cosmetics.PieceEffects[pieceEffectName] then
		tableInfo.appearance.pieceEffect = pieceEffectName
	end
	if Cosmetics.MoveEffects[moveEffectName] then
		tableInfo.appearance.moveEffect = moveEffectName
	end
end

function MapBuilder.seatPlayer(tableInfo, player, color)
	local seat = tableInfo.seats[color]
	if not seat or not player.Character then
		return false
	end
	local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return false
	end
	seat:Sit(humanoid)
	return true
end

function MapBuilder.standPlayer(player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.Sit = false
	end
end

function MapBuilder.setBoard(tableInfo, board)
	local oldPieces = tableInfo.model:FindFirstChild("ActivePieces")
	if oldPieces then
		oldPieces:Destroy()
	end

	local piecesFolder = Instance.new("Folder")
	piecesFolder.Name = "ActivePieces"
	piecesFolder.Parent = tableInfo.model

	local tileSize = 0.82
	local pieceColors = Cosmetics.PieceSkins[tableInfo.appearance.pieceSkin] or Cosmetics.PieceSkins.classic
	local pieceMat = pieceColors.material or Enum.Material.SmoothPlastic
	local pieceEffect = Cosmetics.PieceEffects[tableInfo.appearance.pieceEffect]

	for row = 1, 8 do
		for column = 1, 8 do
			local piece = board[row][column]
			if piece then
				local kind = piece:sub(2, 2)
				local isWhite = piece:sub(1, 1) == "w"
				local color = isWhite and pieceColors.white or pieceColors.black
				local accentColor = isWhite and pieceColors.black or pieceColors.white
				local squareCenter = tableInfo.center + Vector3.new(
					(column - 4.5) * tileSize,
					3.84,
					(row - 4.5) * tileSize
				)
				local facingCFrame = CFrame.new(squareCenter) * CFrame.Angles(0, isWhite and 0 or math.pi, 0)

				local function addPart(name, size, localCFrame, partColor, shape)
					local part = Instance.new("Part")
					part.Name = name
					if shape then
						part.Shape = shape
					end
					part.Size = size
					part.CFrame = facingCFrame * localCFrame
					part.Color = partColor or color
					part.Material = pieceMat
					part.Anchored = true
					part.CanCollide = false
					part.TopSurface = Enum.SurfaceType.Smooth
					part.BottomSurface = Enum.SurfaceType.Smooth
					part.Parent = piecesFolder
					return part
				end

				local function addCylinder(name, y, partHeight, diameter, partColor)
					return addPart(
						name,
						Vector3.new(partHeight, diameter, diameter),
						CFrame.new(0, y + partHeight / 2, 0) * CFrame.Angles(0, 0, math.rad(90)),
						partColor,
						Enum.PartType.Cylinder
					)
				end

				local function addBall(name, localPos, sizeVec, partColor)
					return addPart(
						name,
						sizeVec,
						CFrame.new(localPos),
						partColor,
						Enum.PartType.Ball
					)
				end

				-- Stepped pedestal base
				local basePart = addCylinder(piece .. "_Base", 0, 0.08, 0.56)
				addCylinder(piece .. "_BaseStep", 0.08, 0.06, 0.46)
				addCylinder(piece .. "_BaseRing", 0.14, 0.03, 0.50, accentColor)

				if kind == "p" then
					addCylinder(piece .. "_LowerBody", 0.17, 0.14, 0.34)
					addCylinder(piece .. "_UpperStem", 0.31, 0.16, 0.22)
					addCylinder(piece .. "_Collar", 0.45, 0.04, 0.30)
					addBall(piece .. "_Head", Vector3.new(0, 0.60, 0), Vector3.new(0.26, 0.26, 0.26))
				elseif kind == "r" then
					addCylinder(piece .. "_Tower", 0.17, 0.44, 0.36)
					addCylinder(piece .. "_CrownRim", 0.61, 0.08, 0.44)
					addCylinder(piece .. "_CrownCap", 0.69, 0.04, 0.32, accentColor)
					for _, offset in ipairs({
						Vector3.new(-0.14, 0.76, -0.14),
						Vector3.new(0.14, 0.76, -0.14),
						Vector3.new(-0.14, 0.76, 0.14),
						Vector3.new(0.14, 0.76, 0.14),
					}) do
						addPart(piece .. "_Battlement", Vector3.new(0.12, 0.14, 0.12), CFrame.new(offset))
					end
				elseif kind == "n" then
					-- Sculpted horse facing -Z in local space (White faces -Z, Black faces +Z)
					addBall(piece .. "_HorseChest", Vector3.new(0, 0.32, 0.04), Vector3.new(0.38, 0.34, 0.40))

					local neck = Instance.new("WedgePart")
					neck.Name = piece .. "_HorseNeck"
					neck.Size = Vector3.new(0.28, 0.48, 0.36)
					neck.CFrame = facingCFrame * CFrame.new(0, 0.58, 0.02) * CFrame.Angles(math.rad(-14), 0, 0)
					neck.Color = color
					neck.Material = pieceMat
					neck.Anchored = true
					neck.CanCollide = false
					neck.Parent = piecesFolder

					-- Mane ridge along back of neck
					addPart(
						piece .. "_HorseMane",
						Vector3.new(0.08, 0.42, 0.12),
						CFrame.new(0, 0.60, 0.17) * CFrame.Angles(math.rad(-14), 0, 0),
						accentColor
					)

					-- Head and tapered muzzle
					addBall(piece .. "_HorseHead", Vector3.new(0, 0.84, -0.05), Vector3.new(0.24, 0.25, 0.28))
					addBall(piece .. "_HorseMuzzle", Vector3.new(0, 0.77, -0.22), Vector3.new(0.16, 0.15, 0.22))

					-- Two ears
					for _, side in ipairs({ -1, 1 }) do
						local ear = Instance.new("WedgePart")
						ear.Name = piece .. "_HorseEar"
						ear.Size = Vector3.new(0.07, 0.16, 0.09)
						ear.CFrame = facingCFrame * CFrame.new(side * 0.07, 0.99, 0.02) * CFrame.Angles(math.rad(-10), 0, 0)
						ear.Color = color
						ear.Material = pieceMat
						ear.Anchored = true
						ear.CanCollide = false
						ear.Parent = piecesFolder

						addBall(
							piece .. "_HorseEye",
							Vector3.new(side * 0.105, 0.86, -0.10),
							Vector3.new(0.045, 0.045, 0.045),
							accentColor
						)
					end
				elseif kind == "b" then
					addCylinder(piece .. "_LowerBody", 0.17, 0.28, 0.34)
					addCylinder(piece .. "_WaistCollar", 0.45, 0.05, 0.38)
					addCylinder(piece .. "_UpperBody", 0.50, 0.18, 0.26)
					addBall(piece .. "_Mitre", Vector3.new(0, 0.78, 0), Vector3.new(0.26, 0.34, 0.26))
					addPart(
						piece .. "_MitreBand",
						Vector3.new(0.28, 0.04, 0.10),
						CFrame.new(0, 0.79, -0.06) * CFrame.Angles(math.rad(35), 0, 0),
						accentColor
					)
					addBall(piece .. "_Finial", Vector3.new(0, 0.98, 0), Vector3.new(0.10, 0.10, 0.10))
				elseif kind == "q" then
					addCylinder(piece .. "_Gown", 0.17, 0.36, 0.38)
					addCylinder(piece .. "_WaistCollar", 0.53, 0.05, 0.42)
					addCylinder(piece .. "_UpperTorso", 0.58, 0.22, 0.30)
					addCylinder(piece .. "_CrownRim", 0.80, 0.06, 0.38)
					for _, angleDeg in ipairs({ 0, 90, 180, 270 }) do
						local rad = math.rad(angleDeg)
						addBall(
							piece .. "_CrownJewel",
							Vector3.new(math.cos(rad) * 0.14, 0.90, math.sin(rad) * 0.14),
							Vector3.new(0.09, 0.12, 0.09),
							accentColor
						)
					end
					addBall(piece .. "_QueenOrb", Vector3.new(0, 0.95, 0), Vector3.new(0.20, 0.20, 0.20))
				else
					addCylinder(piece .. "_LowerBody", 0.17, 0.40, 0.40)
					addCylinder(piece .. "_WaistCollar", 0.57, 0.05, 0.44)
					addCylinder(piece .. "_UpperBody", 0.62, 0.24, 0.32)
					addCylinder(piece .. "_CrownRim", 0.86, 0.07, 0.40)
					addPart(piece .. "_CrossStem", Vector3.new(0.09, 0.28, 0.09), CFrame.new(0, 1.04, 0))
					addPart(piece .. "_CrossBar", Vector3.new(0.26, 0.09, 0.09), CFrame.new(0, 1.08, 0))
				end

				-- Attach subtle 3D piece effect if equipped (on Kings & Queens to keep performance crisp)
				if pieceEffect and pieceEffect.color and (kind == "k" or kind == "q") then
					local attachment = Instance.new("Attachment")
					attachment.Position = Vector3.new(0, 0.4, 0)
					attachment.Parent = basePart

					local emitter = Instance.new("ParticleEmitter")
					emitter.Name = "PieceCosmeticEffect"
					emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
					emitter.Rate = pieceEffect.rate or 3
					emitter.Lifetime = NumberRange.new(0.8, 1.4)
					emitter.Speed = NumberRange.new(0.3, 0.8)
					emitter.Acceleration = Vector3.new(0, 0.8, 0)
					emitter.Size = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0.06),
						NumberSequenceKeypoint.new(0.5, 0.12),
						NumberSequenceKeypoint.new(1, 0.02),
					})
					emitter.Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0.3),
						NumberSequenceKeypoint.new(1, 1),
					})
					emitter.Color = ColorSequence.new(
						pieceEffect.color,
						pieceEffect.secondaryColor or pieceEffect.color
					)
					emitter.LightEmission = 0.6
					emitter.Parent = attachment
				end
			end
		end
	end
end

function MapBuilder.playMoveEffect(tableInfo, move)
	if not tableInfo or not move or not move.toRow or not move.toColumn then
		return
	end
	local effect = Cosmetics.MoveEffects[tableInfo.appearance.moveEffect]
	if not effect or not effect.burstCount or effect.burstCount <= 0 then
		return
	end

	local tileSize = 0.82
	local targetPos = tableInfo.center + Vector3.new(
		(move.toColumn - 4.5) * tileSize,
		3.92,
		(move.toRow - 4.5) * tileSize
	)

	local anchor = Instance.new("Part")
	anchor.Name = "MoveEffectAnchor"
	anchor.Size = Vector3.new(0.2, 0.2, 0.2)
	anchor.Position = targetPos
	anchor.Transparency = 1
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CastShadow = false
	anchor.Parent = tableInfo.model

	local attachment = Instance.new("Attachment")
	attachment.Parent = anchor

	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	emitter.Lifetime = NumberRange.new(0.35, 0.65)
	emitter.Speed = NumberRange.new(1.5, 3.2)
	emitter.SpreadAngle = Vector2.new(60, 60)
	emitter.Acceleration = Vector3.new(0, 2, 0)
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.14),
		NumberSequenceKeypoint.new(1, 0.02),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.1),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Color = ColorSequence.new(effect.particleColor or effect.color)
	emitter.LightEmission = 0.8
	emitter.Rate = 0
	emitter.Parent = attachment
	emitter:Emit(effect.burstCount)

	task.delay(0.9, function()
		if anchor.Parent then
			anchor:Destroy()
		end
	end)
end

function MapBuilder.clearBoard(tableInfo)
	local pieces = tableInfo.model:FindFirstChild("ActivePieces")
	if pieces then
		pieces:Destroy()
	end
end

return MapBuilder

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local shared = ReplicatedStorage:WaitForChild("ReadyChessGo")
local ChessRules = require(shared:WaitForChild("ChessRules"))
local Cosmetics = require(shared:WaitForChild("Cosmetics"))
local Remotes = require(shared:WaitForChild("Remotes"))

local currentMatch = nil
local finishedMatchId = nil
local selected = nil
local legalDestinations = {}
local pendingMove = nil
local moveRequestId = 0
local queued = false
local botDifficulty = "Easy"
local language = "en"
local graphicsQuality = "high"
local soundPackName = "park"
local lastPlayedMoveKey = nil
local lobbyMinimized = false
local promotionPending = nil
local renderBoard
local showToast
local clearMoveHints
local addMoveHint
local showLegalMoves
local submitMove

local gui = Instance.new("ScreenGui")
gui.Name = "ReadyChessGo"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local audioFolder = Instance.new("Folder")
audioFolder.Name = "ReadyChessGoAudio"
audioFolder.Parent = SoundService

local function createSound(name, looped, volume)
	local sound = Instance.new("Sound")
	sound.Name = name
	sound.Looped = looped
	sound.Volume = volume
	sound.Parent = audioFolder
	return sound
end

local lobbyMusic = createSound("LobbyMusic", true, 0.16)
local moveSound = createSound("MoveSound", false, 0.45)
local captureSound = createSound("CaptureSound", false, 0.58)
local checkSound = createSound("CheckSound", false, 0.62)

local function applySoundPack()
	local pack = Cosmetics.SoundPacks[soundPackName] or Cosmetics.SoundPacks.park
	lobbyMusic.SoundId = pack.music
	moveSound.SoundId = pack.move
	captureSound.SoundId = pack.capture
	checkSound.SoundId = pack.check
	if lobbyMusic.SoundId ~= "" and not lobbyMusic.IsPlaying then
		lobbyMusic:Play()
	end
end

local function playUiSound(sound, speed)
	if sound.SoundId == "" then
		return
	end
	sound.PlaybackSpeed = speed or 1
	sound.TimePosition = 0
	sound:Play()
end

local lobby = Instance.new("Frame")
lobby.Name = "Lobby"
lobby.AnchorPoint = Vector2.new(0, 1)
lobby.Position = UDim2.new(0, 20, 1, -20)
lobby.Size = UDim2.fromOffset(430, 444)
lobby.BackgroundColor3 = Color3.fromRGB(249, 248, 243)
lobby.BorderSizePixel = 0
lobby.Parent = gui
local lobbyScale = Instance.new("UIScale")
lobbyScale.Parent = lobby

local lobbyCorner = Instance.new("UICorner")
lobbyCorner.CornerRadius = UDim.new(0, 16)
lobbyCorner.Parent = lobby

local lobbyStroke = Instance.new("UIStroke")
lobbyStroke.Color = Color3.fromRGB(214, 211, 198)
lobbyStroke.Thickness = 1.5
lobbyStroke.Parent = lobby

local showLobbyButton = Instance.new("TextButton")
showLobbyButton.Name = "ShowLobbyButton"
showLobbyButton.AnchorPoint = Vector2.new(0, 1)
showLobbyButton.Position = UDim2.new(0, 20, 1, -20)
showLobbyButton.Size = UDim2.fromOffset(146, 44)
showLobbyButton.BackgroundColor3 = Color3.fromRGB(43, 52, 46)
showLobbyButton.BorderSizePixel = 0
showLobbyButton.Font = Enum.Font.GothamBold
showLobbyButton.TextSize = 14
showLobbyButton.Text = "♟  Chess Menu"
showLobbyButton.TextColor3 = Color3.fromRGB(248, 245, 232)
showLobbyButton.Visible = false
showLobbyButton.ZIndex = 10
showLobbyButton.Parent = gui

local showLobbyCorner = Instance.new("UICorner")
showLobbyCorner.CornerRadius = UDim.new(1, 0)
showLobbyCorner.Parent = showLobbyButton

local showLobbyStroke = Instance.new("UIStroke")
showLobbyStroke.Color = Color3.fromRGB(189, 154, 88)
showLobbyStroke.Thickness = 1.5
showLobbyStroke.Parent = showLobbyButton

local function setLobbyAreaVisible(visible)
	if not visible then
		lobby.Visible = false
		showLobbyButton.Visible = false
		return
	end
	if lobbyMinimized then
		lobby.Visible = false
		showLobbyButton.Visible = true
	else
		lobby.Visible = true
		showLobbyButton.Visible = false
	end
end

local title = Instance.new("TextLabel")
title.Position = UDim2.fromOffset(20, 16)
title.Size = UDim2.new(1, -86, 0, 28)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 22
title.Text = "READY CHESS GO"
title.TextColor3 = Color3.fromRGB(36, 42, 38)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = lobby

local subtitle = Instance.new("TextLabel")
subtitle.Position = UDim2.fromOffset(20, 44)
subtitle.Size = UDim2.new(1, -86, 0, 16)
subtitle.BackgroundTransparency = 1
subtitle.Font = Enum.Font.GothamMedium
subtitle.TextSize = 11
subtitle.Text = "PUBLIC CHESS GARDEN"
subtitle.TextColor3 = Color3.fromRGB(115, 122, 114)
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = lobby

local hideLobbyButton = Instance.new("TextButton")
hideLobbyButton.Name = "HideLobbyButton"
hideLobbyButton.AnchorPoint = Vector2.new(1, 0)
hideLobbyButton.Position = UDim2.new(1, -18, 0, 16)
hideLobbyButton.Size = UDim2.fromOffset(44, 34)
hideLobbyButton.BackgroundColor3 = Color3.fromRGB(232, 230, 221)
hideLobbyButton.BorderSizePixel = 0
hideLobbyButton.Font = Enum.Font.GothamBold
hideLobbyButton.TextSize = 15
hideLobbyButton.Text = "—"
hideLobbyButton.TextColor3 = Color3.fromRGB(64, 72, 66)
hideLobbyButton.Parent = lobby

local hideLobbyCorner = Instance.new("UICorner")
hideLobbyCorner.CornerRadius = UDim.new(0, 9)
hideLobbyCorner.Parent = hideLobbyButton

local settingsButton = Instance.new("TextButton")
settingsButton.Name = "SettingsButton"
settingsButton.AnchorPoint = Vector2.new(1, 0)
settingsButton.Position = UDim2.new(1, -68, 0, 16)
settingsButton.Size = UDim2.fromOffset(40, 34)
settingsButton.BackgroundColor3 = Color3.fromRGB(232, 230, 221)
settingsButton.BorderSizePixel = 0
settingsButton.Font = Enum.Font.GothamBold
settingsButton.TextSize = 18
settingsButton.Text = "⚙"
settingsButton.TextColor3 = Color3.fromRGB(64, 72, 66)
settingsButton.Parent = lobby
local settingsButtonCorner = Instance.new("UICorner")
settingsButtonCorner.CornerRadius = UDim.new(0, 9)
settingsButtonCorner.Parent = settingsButton

local statsCard = Instance.new("Frame")
statsCard.Position = UDim2.fromOffset(20, 68)
statsCard.Size = UDim2.new(1, -40, 0, 58)
statsCard.BackgroundColor3 = Color3.fromRGB(238, 236, 228)
statsCard.BorderSizePixel = 0
statsCard.Parent = lobby

local statsCardCorner = Instance.new("UICorner")
statsCardCorner.CornerRadius = UDim.new(0, 10)
statsCardCorner.Parent = statsCard

local stats = Instance.new("TextLabel")
stats.Position = UDim2.fromOffset(12, 6)
stats.Size = UDim2.new(1, -24, 1, -12)
stats.BackgroundTransparency = 1
stats.Font = Enum.Font.GothamMedium
stats.TextSize = 13
stats.TextColor3 = Color3.fromRGB(64, 70, 65)
stats.TextXAlignment = Enum.TextXAlignment.Left
stats.TextYAlignment = Enum.TextYAlignment.Center
stats.Text = "Rating --  |  Coins --\nW 0  L 0  D 0  ·  Streak 0"
stats.Parent = statsCard

local play = Instance.new("TextButton")
play.Position = UDim2.fromOffset(20, 136)
play.Size = UDim2.new(1, -40, 0, 48)
play.BackgroundColor3 = Color3.fromRGB(43, 52, 46)
play.BorderSizePixel = 0
play.Font = Enum.Font.GothamBold
play.TextSize = 16
play.Text = "PLAY 10+0  ·  RANKED"
play.TextColor3 = Color3.new(1, 1, 1)
play.Parent = lobby

local playCorner = Instance.new("UICorner")
playCorner.CornerRadius = UDim.new(0, 10)
playCorner.Parent = play

local resign = Instance.new("TextButton")
resign.Position = UDim2.fromOffset(20, 188)
resign.Size = UDim2.new(1, -40, 0, 28)
resign.BackgroundTransparency = 1
resign.Font = Enum.Font.GothamMedium
resign.TextSize = 13
resign.Text = "Cancel Queue"
resign.TextColor3 = Color3.fromRGB(145, 78, 64)
resign.Visible = false
resign.Parent = lobby

local botCard = Instance.new("Frame")
botCard.Position = UDim2.fromOffset(20, 220)
botCard.Size = UDim2.new(1, -40, 0, 148)
botCard.BackgroundColor3 = Color3.fromRGB(240, 239, 232)
botCard.BorderSizePixel = 0
botCard.Parent = lobby

local botCardCorner = Instance.new("UICorner")
botCardCorner.CornerRadius = UDim.new(0, 12)
botCardCorner.Parent = botCard

local botCardStroke = Instance.new("UIStroke")
botCardStroke.Color = Color3.fromRGB(218, 215, 204)
botCardStroke.Thickness = 1
botCardStroke.Parent = botCard

local difficultyLabel = Instance.new("TextLabel")
difficultyLabel.Position = UDim2.fromOffset(12, 10)
difficultyLabel.Size = UDim2.new(1, -24, 0, 16)
difficultyLabel.BackgroundTransparency = 1
difficultyLabel.Font = Enum.Font.GothamBold
difficultyLabel.TextSize = 11
difficultyLabel.Text = "PRACTICE VS BOT  ·  DIFFICULTY"
difficultyLabel.TextColor3 = Color3.fromRGB(102, 108, 102)
difficultyLabel.TextXAlignment = Enum.TextXAlignment.Left
difficultyLabel.Parent = botCard

local difficultyButtons = {}
local difficultyOptions = { "Easy", "Medium", "Hard" }
for idx, diff in ipairs(difficultyOptions) do
	local btn = Instance.new("TextButton")
	btn.Position = UDim2.new((idx - 1) / 3, idx == 1 and 12 or 4, 0, 30)
	btn.Size = UDim2.new(1 / 3, idx == 2 and -8 or -16, 0, 36)
	btn.BackgroundColor3 = diff == botDifficulty and Color3.fromRGB(75, 106, 82) or Color3.fromRGB(228, 226, 218)
	btn.BorderSizePixel = 0
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 13
	btn.Text = diff
	btn.TextColor3 = diff == botDifficulty and Color3.new(1, 1, 1) or Color3.fromRGB(55, 60, 56)
	btn.Parent = botCard

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 8)
	c.Parent = btn
	difficultyButtons[diff] = btn
end

local sideHint = Instance.new("TextLabel")
sideHint.Position = UDim2.fromOffset(12, 74)
sideHint.Size = UDim2.new(1, -24, 0, 16)
sideHint.BackgroundTransparency = 1
sideHint.Font = Enum.Font.GothamMedium
sideHint.TextSize = 12
sideHint.Text = "Your color is randomly assigned each game."
sideHint.TextColor3 = Color3.fromRGB(102, 108, 102)
sideHint.TextXAlignment = Enum.TextXAlignment.Center
sideHint.Parent = botCard

local botPlay = Instance.new("TextButton")
botPlay.Position = UDim2.fromOffset(12, 96)
botPlay.Size = UDim2.new(1, -24, 0, 40)
botPlay.BackgroundColor3 = Color3.fromRGB(75, 106, 82)
botPlay.BorderSizePixel = 0
botPlay.Font = Enum.Font.GothamBold
botPlay.TextSize = 15
botPlay.Text = "PLAY VS BOT"
botPlay.TextColor3 = Color3.new(1, 1, 1)
botPlay.Parent = botCard

local botPlayCorner = Instance.new("UICorner")
botPlayCorner.CornerRadius = UDim.new(0, 9)
botPlayCorner.Parent = botPlay

local lobbyHint = Instance.new("TextLabel")
lobbyHint.Position = UDim2.fromOffset(20, 414)
lobbyHint.Size = UDim2.new(1, -40, 0, 20)
lobbyHint.BackgroundTransparency = 1
lobbyHint.Font = Enum.Font.Gotham
lobbyHint.TextSize = 12
lobbyHint.Text = "Walk to a park table & press E to play 1v1 or watch."
lobbyHint.TextColor3 = Color3.fromRGB(115, 118, 112)
lobbyHint.Parent = lobby

local settingsPanel = Instance.new("Frame")
settingsPanel.Name = "SettingsPanel"
settingsPanel.AnchorPoint = Vector2.new(0.5, 0.5)
settingsPanel.Position = UDim2.fromScale(0.5, 0.5)
settingsPanel.Size = UDim2.fromOffset(350, 250)
settingsPanel.BackgroundColor3 = Color3.fromRGB(249, 248, 243)
settingsPanel.BorderSizePixel = 0
settingsPanel.Visible = false
settingsPanel.ZIndex = 40
settingsPanel.Parent = gui
local settingsPanelCorner = Instance.new("UICorner")
settingsPanelCorner.CornerRadius = UDim.new(0, 16)
settingsPanelCorner.Parent = settingsPanel
local settingsPanelStroke = Instance.new("UIStroke")
settingsPanelStroke.Color = Color3.fromRGB(189, 154, 88)
settingsPanelStroke.Thickness = 2
settingsPanelStroke.Parent = settingsPanel

local settingsTitle = Instance.new("TextLabel")
settingsTitle.Position = UDim2.fromOffset(20, 18)
settingsTitle.Size = UDim2.new(1, -80, 0, 28)
settingsTitle.BackgroundTransparency = 1
settingsTitle.Font = Enum.Font.GothamBold
settingsTitle.TextSize = 20
settingsTitle.Text = "SETTINGS"
settingsTitle.TextColor3 = Color3.fromRGB(43, 52, 46)
settingsTitle.TextXAlignment = Enum.TextXAlignment.Left
settingsTitle.ZIndex = 41
settingsTitle.Parent = settingsPanel

local settingsClose = Instance.new("TextButton")
settingsClose.Position = UDim2.new(1, -54, 0, 14)
settingsClose.Size = UDim2.fromOffset(38, 32)
settingsClose.BackgroundColor3 = Color3.fromRGB(232, 230, 221)
settingsClose.BorderSizePixel = 0
settingsClose.Font = Enum.Font.GothamBold
settingsClose.Text = "×"
settingsClose.TextSize = 22
settingsClose.ZIndex = 41
settingsClose.Parent = settingsPanel

local function settingsOption(name, text, x, y)
	local button = Instance.new("TextButton")
	button.Name = name
	button.Position = UDim2.fromOffset(x, y)
	button.Size = UDim2.fromOffset(145, 40)
	button.BackgroundColor3 = Color3.fromRGB(228, 226, 218)
	button.BorderSizePixel = 0
	button.Font = Enum.Font.GothamBold
	button.Text = text
	button.TextSize = 14
	button.TextColor3 = Color3.fromRGB(55, 60, 56)
	button.ZIndex = 41
	button.Parent = settingsPanel
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = button
	return button
end

local languageLabel = Instance.new("TextLabel")
languageLabel.Position = UDim2.fromOffset(20, 64)
languageLabel.Size = UDim2.new(1, -40, 0, 20)
languageLabel.BackgroundTransparency = 1
languageLabel.Font = Enum.Font.GothamBold
languageLabel.TextSize = 13
languageLabel.Text = "LANGUAGE"
languageLabel.TextColor3 = Color3.fromRGB(92, 98, 91)
languageLabel.TextXAlignment = Enum.TextXAlignment.Left
languageLabel.ZIndex = 41
languageLabel.Parent = settingsPanel
local englishButton = settingsOption("English", "English", 20, 88)
local thaiButton = settingsOption("Thai", "ไทย", 185, 88)
local graphicsLabel = Instance.new("TextLabel")
graphicsLabel.Position = UDim2.fromOffset(20, 145)
graphicsLabel.Size = UDim2.new(1, -40, 0, 20)
graphicsLabel.BackgroundTransparency = 1
graphicsLabel.Font = Enum.Font.GothamBold
graphicsLabel.TextSize = 13
graphicsLabel.Text = "GRAPHICS"
graphicsLabel.TextColor3 = Color3.fromRGB(92, 98, 91)
graphicsLabel.TextXAlignment = Enum.TextXAlignment.Left
graphicsLabel.ZIndex = 41
graphicsLabel.Parent = settingsPanel
local lowGraphicsButton = settingsOption("LowGraphics", "LOW", 20, 169)
local highGraphicsButton = settingsOption("HighGraphics", "HIGH", 185, 169)

local boardFrame = Instance.new("Frame")
boardFrame.Name = "Board"
boardFrame.AnchorPoint = Vector2.new(0.5, 0.5)
boardFrame.Position = UDim2.fromScale(0.5, 0.5)
boardFrame.Size = UDim2.fromOffset(680, 680)
boardFrame.BackgroundColor3 = Color3.fromRGB(27, 29, 31)
boardFrame.BorderSizePixel = 0
boardFrame.Visible = false
boardFrame.Parent = gui
local boardFrameCorner = Instance.new("UICorner")
boardFrameCorner.CornerRadius = UDim.new(0, 14)
boardFrameCorner.Parent = boardFrame
local boardFrameStroke = Instance.new("UIStroke")
boardFrameStroke.Color = Color3.fromRGB(214, 214, 208)
boardFrameStroke.Thickness = 2
boardFrameStroke.Parent = boardFrame

local promotionPicker = Instance.new("Frame")
promotionPicker.Name = "PromotionPicker"
promotionPicker.AnchorPoint = Vector2.new(0.5, 0.5)
promotionPicker.Position = UDim2.fromScale(0.5, 0.5)
promotionPicker.Size = UDim2.fromOffset(360, 202)
promotionPicker.BackgroundColor3 = Color3.fromRGB(248, 248, 245)
promotionPicker.BorderSizePixel = 0
promotionPicker.Visible = false
promotionPicker.ZIndex = 20
promotionPicker.Parent = boardFrame
local promotionScale = Instance.new("UIScale")
promotionScale.Parent = promotionPicker
local promotionCorner = Instance.new("UICorner")
promotionCorner.CornerRadius = UDim.new(0, 12)
promotionCorner.Parent = promotionPicker
local promotionStroke = Instance.new("UIStroke")
promotionStroke.Color = Color3.fromRGB(103, 68, 46)
promotionStroke.Thickness = 2
promotionStroke.Parent = promotionPicker

local promotionTitle = Instance.new("TextLabel")
promotionTitle.Position = UDim2.fromOffset(16, 8)
promotionTitle.Size = UDim2.new(1, -32, 0, 32)
promotionTitle.BackgroundTransparency = 1
promotionTitle.Font = Enum.Font.GothamBold
promotionTitle.Text = "PROMOTE PAWN"
promotionTitle.TextColor3 = Color3.fromRGB(55, 60, 56)
promotionTitle.TextSize = 17
promotionTitle.ZIndex = 21
promotionTitle.Parent = promotionPicker

local promotionButtons = {}
for index, option in ipairs({
	{ kind = "q", name = "QUEEN" },
	{ kind = "r", name = "ROOK" },
	{ kind = "b", name = "BISHOP" },
	{ kind = "n", name = "HORSE" },
}) do
	local choiceKind = option.kind
	local button = Instance.new("TextButton")
	button.Name = "Promote" .. option.name
	button.Position = UDim2.fromOffset(index % 2 == 1 and 16 or 186, index <= 2 and 46 or 100)
	button.Size = UDim2.fromOffset(158, 46)
	button.BackgroundColor3 = Color3.fromRGB(234, 234, 228)
	button.BorderSizePixel = 0
	button.Font = Enum.Font.GothamBold
	button.Text = option.name .. "  ·  " .. string.upper(choiceKind)
	button.TextColor3 = Color3.fromRGB(55, 60, 56)
	button.TextSize = 14
	button.ZIndex = 21
	button.Parent = promotionPicker
	promotionButtons[choiceKind] = button
	local buttonCorner = Instance.new("UICorner")
	buttonCorner.CornerRadius = UDim.new(0, 8)
	buttonCorner.Parent = button
	button.Activated:Connect(function()
		if not promotionPending or not submitMove then
			return
		end
		local move = promotionPending
		promotionPending = nil
		promotionPicker.Visible = false
		submitMove(move, choiceKind)
	end)
end

local cancelPromotion = Instance.new("TextButton")
cancelPromotion.Position = UDim2.fromOffset(16, 154)
cancelPromotion.Size = UDim2.new(1, -32, 0, 34)
cancelPromotion.BackgroundTransparency = 1
cancelPromotion.Font = Enum.Font.Gotham
cancelPromotion.Text = "Cancel"
cancelPromotion.TextColor3 = Color3.fromRGB(115, 115, 115)
cancelPromotion.TextSize = 14
cancelPromotion.ZIndex = 21
cancelPromotion.Parent = promotionPicker
cancelPromotion.Activated:Connect(function()
	promotionPending = nil
	promotionPicker.Visible = false
	showToast("Choose a destination again.")
end)

local function isViewingBlack()
	return currentMatch and not currentMatch.spectating
		and currentMatch.black and currentMatch.black.id == player.UserId
end

local function toBoardCoordinates(screenRow, screenColumn)
	if isViewingBlack() then
		return 9 - screenRow, 9 - screenColumn
	end
	return screenRow, screenColumn
end

local function toScreenCoordinates(boardRow, boardColumn)
	if isViewingBlack() then
		return 9 - boardRow, 9 - boardColumn
	end
	return boardRow, boardColumn
end

local boardSquares = {}
local renderedPieces = {}
for row = 1, 8 do
	boardSquares[row] = {}
	renderedPieces[row] = {}
	for column = 1, 8 do
		local square = Instance.new("TextButton")
		square.Name = tostring(row) .. "_" .. tostring(column)
		square.Size = UDim2.fromOffset(80, 80)
		square.Position = UDim2.fromOffset(20 + (column - 1) * 80, 20 + (row - 1) * 80)
		square.BorderSizePixel = 0
		square.Font = Enum.Font.GothamBold
		square.TextSize = 42
		local light = (row + column) % 2 == 0
		square.BackgroundColor3 = light and Color3.fromRGB(248, 248, 245) or Color3.fromRGB(52, 54, 57)
		square.TextColor3 = Color3.fromRGB(30, 30, 30)
		square.Parent = boardFrame
		boardSquares[row][column] = square
		renderedPieces[row][column] = { code = nil, skin = nil }

		square.Activated:Connect(function()
			if not currentMatch or currentMatch.status ~= "playing" or currentMatch.spectating
				or pendingMove or promotionPicker.Visible then
				return
			end

			local playerColor = currentMatch.white.id == player.UserId and "w" or "b"
			if currentMatch.turn ~= playerColor then
				showToast("Wait for your turn.")
				return
			end

			local boardRow, boardColumn = toBoardCoordinates(row, column)
			local piece = currentMatch.board[boardRow][boardColumn]
			if selected then
				if selected.row == boardRow and selected.column == boardColumn then
					selected = nil
					clearMoveHints()
					renderBoard()
					return
				end

				if piece and piece:sub(1, 1) == playerColor then
					selected = { row = boardRow, column = boardColumn }
					showLegalMoves(boardRow, boardColumn, playerColor)
					renderBoard()
					return
				end

				local destination = legalDestinations[boardRow .. "_" .. boardColumn]
				if not destination then
					showToast("That move is not legal.")
					return
				end

				if destination.promotion then
					promotionPending = destination
					promotionPicker.Visible = true
					return
				end
				submitMove(destination, nil)
			elseif piece and piece:sub(1, 1) == playerColor then
				selected = { row = boardRow, column = boardColumn }
				showLegalMoves(boardRow, boardColumn, playerColor)
				if next(legalDestinations) == nil then
					showToast("This piece has no legal moves.")
				end
				renderBoard()
			end
		end)
	end
end

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 52)
topBar.Position = UDim2.new(0, 0, 0, -62)
topBar.BackgroundColor3 = Color3.fromRGB(248, 248, 245)
topBar.Visible = false
topBar.Parent = boardFrame

local topCorner = Instance.new("UICorner")
topCorner.CornerRadius = UDim.new(0, 10)
topCorner.Parent = topBar

local matchInfo = Instance.new("TextLabel")
matchInfo.Size = UDim2.fromScale(1, 1)
matchInfo.BackgroundTransparency = 1
matchInfo.Font = Enum.Font.GothamMedium
matchInfo.TextSize = 18
matchInfo.TextColor3 = Color3.fromRGB(50, 50, 50)
matchInfo.Parent = topBar

local resignMatch = Instance.new("TextButton")
resignMatch.AnchorPoint = Vector2.new(1, 0)
resignMatch.Position = UDim2.new(1, 58, 0, 650)
resignMatch.Size = UDim2.fromOffset(120, 44)
resignMatch.BackgroundColor3 = Color3.fromRGB(248, 248, 245)
resignMatch.BorderSizePixel = 0
resignMatch.Font = Enum.Font.Gotham
resignMatch.TextSize = 15
resignMatch.Text = "Resign"
resignMatch.TextColor3 = Color3.fromRGB(95, 95, 95)
resignMatch.Visible = false
resignMatch.Parent = boardFrame

local resignCorner = Instance.new("UICorner")
resignCorner.CornerRadius = UDim.new(0, 8)
resignCorner.Parent = resignMatch

local drawActionButton = Instance.new("TextButton")
drawActionButton.Size = UDim2.fromOffset(120, 36)
drawActionButton.BackgroundColor3 = Color3.fromRGB(248, 248, 245)
drawActionButton.BorderSizePixel = 0
drawActionButton.Font = Enum.Font.Gotham
drawActionButton.TextSize = 14
drawActionButton.Text = "Offer Draw"
drawActionButton.TextColor3 = Color3.fromRGB(95, 95, 95)
drawActionButton.Visible = false
drawActionButton.Parent = boardFrame
local drawActionCorner = Instance.new("UICorner")
drawActionCorner.CornerRadius = UDim.new(0, 8)
drawActionCorner.Parent = drawActionButton

local claimDrawButton = Instance.new("TextButton")
claimDrawButton.Size = UDim2.fromOffset(120, 36)
claimDrawButton.BackgroundColor3 = Color3.fromRGB(234, 234, 228)
claimDrawButton.BorderSizePixel = 0
claimDrawButton.Font = Enum.Font.Gotham
claimDrawButton.TextSize = 14
claimDrawButton.Text = "Claim Draw"
claimDrawButton.TextColor3 = Color3.fromRGB(95, 95, 95)
claimDrawButton.Visible = false
claimDrawButton.Parent = boardFrame
local claimDrawCorner = Instance.new("UICorner")
claimDrawCorner.CornerRadius = UDim.new(0, 8)
claimDrawCorner.Parent = claimDrawButton

local declineDrawButton = Instance.new("TextButton")
declineDrawButton.Size = UDim2.fromOffset(120, 36)
declineDrawButton.BackgroundColor3 = Color3.fromRGB(234, 234, 228)
declineDrawButton.BorderSizePixel = 0
declineDrawButton.Font = Enum.Font.Gotham
declineDrawButton.TextSize = 14
declineDrawButton.Text = "Decline"
declineDrawButton.TextColor3 = Color3.fromRGB(95, 95, 95)
declineDrawButton.Visible = false
declineDrawButton.Parent = boardFrame
local declineDrawCorner = Instance.new("UICorner")
declineDrawCorner.CornerRadius = UDim.new(0, 8)
declineDrawCorner.Parent = declineDrawButton

local leaveView = Instance.new("TextButton")
leaveView.AnchorPoint = Vector2.new(1, 0)
leaveView.Position = UDim2.new(1, 58, 0, 650)
leaveView.Size = UDim2.fromOffset(150, 44)
leaveView.BackgroundColor3 = Color3.fromRGB(248, 248, 245)
leaveView.BorderSizePixel = 0
leaveView.Font = Enum.Font.Gotham
leaveView.TextSize = 15
leaveView.Text = "Back to Lobby"
leaveView.TextColor3 = Color3.fromRGB(95, 95, 95)
leaveView.Visible = false
leaveView.Parent = boardFrame

local leaveViewCorner = Instance.new("UICorner")
leaveViewCorner.CornerRadius = UDim.new(0, 8)
leaveViewCorner.Parent = leaveView

local toast = Instance.new("TextLabel")
toast.AnchorPoint = Vector2.new(0.5, 0)
toast.Position = UDim2.fromScale(0.5, 0.06)
toast.Size = UDim2.fromOffset(520, 48)
toast.BackgroundColor3 = Color3.fromRGB(43, 48, 44)
toast.BackgroundTransparency = 0.05
toast.BorderSizePixel = 0
toast.Font = Enum.Font.GothamMedium
toast.TextSize = 15
toast.TextColor3 = Color3.new(1, 1, 1)
toast.Visible = false
toast.Parent = gui

local toastCorner = Instance.new("UICorner")
toastCorner.CornerRadius = UDim.new(0, 9)
toastCorner.Parent = toast

local resultBackdrop = Instance.new("Frame")
resultBackdrop.Name = "MatchResultBackdrop"
resultBackdrop.Size = UDim2.fromScale(1, 1)
resultBackdrop.BackgroundColor3 = Color3.fromRGB(20, 22, 20)
resultBackdrop.BackgroundTransparency = 0.35
resultBackdrop.BorderSizePixel = 0
resultBackdrop.Active = true
resultBackdrop.Visible = false
resultBackdrop.ZIndex = 30
resultBackdrop.Parent = gui

local resultCard = Instance.new("Frame")
resultCard.Name = "MatchResultCard"
resultCard.AnchorPoint = Vector2.new(0.5, 0.5)
resultCard.Position = UDim2.fromScale(0.5, 0.5)
resultCard.Size = UDim2.fromOffset(430, 320)
resultCard.BackgroundColor3 = Color3.fromRGB(248, 248, 245)
resultCard.BorderSizePixel = 0
resultCard.ZIndex = 31
resultCard.Parent = resultBackdrop
local resultScale = Instance.new("UIScale")
resultScale.Parent = resultCard
local resultCardCorner = Instance.new("UICorner")
resultCardCorner.CornerRadius = UDim.new(0, 18)
resultCardCorner.Parent = resultCard
local resultCardStroke = Instance.new("UIStroke")
resultCardStroke.Color = Color3.fromRGB(196, 158, 111)
resultCardStroke.Thickness = 2
resultCardStroke.Parent = resultCard

local resultEyebrow = Instance.new("TextLabel")
resultEyebrow.Position = UDim2.fromOffset(24, 22)
resultEyebrow.Size = UDim2.new(1, -48, 0, 24)
resultEyebrow.BackgroundTransparency = 1
resultEyebrow.Font = Enum.Font.GothamMedium
resultEyebrow.Text = "READY CHESS GO"
resultEyebrow.TextColor3 = Color3.fromRGB(115, 115, 115)
resultEyebrow.TextSize = 13
resultEyebrow.ZIndex = 32
resultEyebrow.Parent = resultCard

local resultTitle = Instance.new("TextLabel")
resultTitle.Position = UDim2.fromOffset(24, 52)
resultTitle.Size = UDim2.new(1, -48, 0, 54)
resultTitle.BackgroundTransparency = 1
resultTitle.Font = Enum.Font.GothamBlack
resultTitle.Text = "VICTORY!"
resultTitle.TextColor3 = Color3.fromRGB(91, 112, 96)
resultTitle.TextSize = 34
resultTitle.ZIndex = 32
resultTitle.Parent = resultCard

local resultReason = Instance.new("TextLabel")
resultReason.Position = UDim2.fromOffset(24, 112)
resultReason.Size = UDim2.new(1, -48, 0, 30)
resultReason.BackgroundTransparency = 1
resultReason.Font = Enum.Font.GothamBold
resultReason.Text = "CHECKMATE"
resultReason.TextColor3 = Color3.fromRGB(103, 68, 46)
resultReason.TextSize = 17
resultReason.ZIndex = 32
resultReason.Parent = resultCard

local resultStats = Instance.new("TextLabel")
resultStats.Position = UDim2.fromOffset(24, 154)
resultStats.Size = UDim2.new(1, -48, 0, 70)
resultStats.BackgroundTransparency = 1
resultStats.Font = Enum.Font.GothamMedium
resultStats.Text = "Rating +16\nWin streak 3  ·  Best 5"
resultStats.TextColor3 = Color3.fromRGB(65, 68, 63)
resultStats.TextSize = 17
resultStats.ZIndex = 32
resultStats.Parent = resultCard

local resultContinue = Instance.new("TextButton")
resultContinue.Position = UDim2.fromOffset(24, 250)
resultContinue.Size = UDim2.new(1, -48, 0, 46)
resultContinue.BackgroundColor3 = Color3.fromRGB(91, 112, 96)
resultContinue.BorderSizePixel = 0
resultContinue.Font = Enum.Font.GothamBold
resultContinue.Text = "CONTINUE"
resultContinue.TextColor3 = Color3.new(1, 1, 1)
resultContinue.TextSize = 16
resultContinue.ZIndex = 32
resultContinue.Parent = resultCard
local resultContinueCorner = Instance.new("UICorner")
resultContinueCorner.CornerRadius = UDim.new(0, 9)
resultContinueCorner.Parent = resultContinue
resultContinue.Activated:Connect(function()
	resultBackdrop.Visible = false
	setLobbyAreaVisible(true)
end)

showToast = function(message)
	toast.Text = message
	toast.Visible = true
	task.delay(3, function()
		if toast.Text == message then
			toast.Visible = false
		end
	end)
end

local function updateResponsiveLayout()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end

	local viewport = camera.ViewportSize
	local compact = viewport.X < 700
	local padding = compact and 6 or 20
	local footerHeight = 100
	local availableGrid = math.min(
		640,
		viewport.X - 24 - padding * 2,
		viewport.Y - 130 - footerHeight - padding * 2
	)
	local cellSize = math.clamp(math.floor(availableGrid / 8), 28, 80)
	local gridSize = cellSize * 8
	local frameWidth = gridSize + padding * 2
	local frameHeight = gridSize + padding * 2 + footerHeight
	local topBarHeight = compact and 44 or 52
	local controlY = padding + gridSize + 4
	local controlWidth = math.floor((frameWidth - padding * 2 - 8) / 2)

	boardFrame.Size = UDim2.fromOffset(frameWidth, frameHeight)
	boardFrame.Position = UDim2.new(0.5, 0, 0.5, math.floor(topBarHeight / 2))
	for row = 1, 8 do
		for column = 1, 8 do
			local square = boardSquares[row][column]
			square.Size = UDim2.fromOffset(cellSize, cellSize)
			square.Position = UDim2.fromOffset(
				padding + (column - 1) * cellSize,
				padding + (row - 1) * cellSize
			)
			square.TextSize = math.max(20, math.floor(cellSize * 0.52))
		end
	end

	topBar.Size = UDim2.new(1, 0, 0, topBarHeight)
	topBar.Position = UDim2.new(0, 0, 0, -topBarHeight - 8)
	matchInfo.TextSize = compact and 12 or 18
	resignMatch.AnchorPoint = Vector2.new(0, 0)
	resignMatch.Position = UDim2.fromOffset(padding, controlY)
	resignMatch.Size = UDim2.fromOffset(controlWidth, 44)
	resignMatch.TextSize = compact and 12 or 15
	drawActionButton.Position = UDim2.fromOffset(padding + controlWidth + 8, controlY)
	drawActionButton.Size = UDim2.fromOffset(controlWidth, 44)
	drawActionButton.TextSize = compact and 12 or 14
	claimDrawButton.Position = UDim2.fromOffset(padding, controlY + 48)
	claimDrawButton.Size = UDim2.fromOffset(controlWidth, 44)
	claimDrawButton.TextSize = compact and 12 or 14
	declineDrawButton.Position = UDim2.fromOffset(padding + controlWidth + 8, controlY + 48)
	declineDrawButton.Size = UDim2.fromOffset(controlWidth, 44)
	declineDrawButton.TextSize = compact and 12 or 14
	leaveView.AnchorPoint = Vector2.new(0, 0)
	leaveView.Position = resignMatch.Position
	leaveView.Size = resignMatch.Size
	leaveView.TextSize = compact and 12 or 15
	matchInfo.TextScaled = compact

	toast.Size = UDim2.new(0.9, 0, 0, compact and 42 or 48)
	toast.TextSize = compact and 13 or 15
	lobbyScale.Scale = math.min(1, (viewport.X - 24) / 430, (viewport.Y - (compact and 72 or 36)) / 444)
	if compact then
		lobby.AnchorPoint = Vector2.new(0.5, 1)
		lobby.Position = UDim2.new(0.5, 0, 1, -14)
		showLobbyButton.AnchorPoint = Vector2.new(0.5, 0)
		showLobbyButton.Position = UDim2.new(0.5, 0, 0, 12)
	else
		lobby.AnchorPoint = Vector2.new(0, 1)
		lobby.Position = UDim2.new(0, 20, 1, -20)
		showLobbyButton.AnchorPoint = Vector2.new(0, 1)
		showLobbyButton.Position = UDim2.new(0, 20, 1, -20)
	end

	promotionScale.Scale = math.min(1, (frameWidth - 16) / 360)
	resultScale.Scale = math.min(1, (viewport.X - 24) / 430, (viewport.Y - 24) / 320)
end

local viewportConnection = nil
local function bindCameraViewport()
	if viewportConnection then
		viewportConnection:Disconnect()
		viewportConnection = nil
	end
	local camera = workspace.CurrentCamera
	if camera then
		viewportConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveLayout)
	end
	updateResponsiveLayout()
end
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCameraViewport)
bindCameraViewport()

local function updateDrawControls(data)
	if not data then
		resignMatch.Visible = false
		leaveView.Visible = false
		drawActionButton.Visible = false
		claimDrawButton.Visible = false
		declineDrawButton.Visible = false
		return
	end

	local isPlaying = data.status == "playing"
	local spectating = data.spectating == true
	local playerColor = data.white.id == player.UserId and "w" or "b"
	local ownOffer = data.drawOfferer == player.UserId
	local incomingOffer = data.drawOfferer ~= nil and not ownOffer

	resignMatch.Visible = isPlaying and not spectating
	leaveView.Visible = spectating
	drawActionButton.Visible = isPlaying and not spectating and not data.isBot
	drawActionButton.Text = incomingOffer and "Accept Draw"
		or ownOffer and "Offer Sent"
		or "Offer Draw"
	drawActionButton.Active = not ownOffer and (incomingOffer or data.turn == playerColor)
	drawActionButton.AutoButtonColor = drawActionButton.Active
	claimDrawButton.Visible = isPlaying and not spectating
		and (data.canClaimFiftyMove or data.canClaimThreefold)
	declineDrawButton.Visible = isPlaying and incomingOffer
end

clearMoveHints = function()
	legalDestinations = {}
	for row = 1, 8 do
		for column = 1, 8 do
			local hint = boardSquares[row][column]:FindFirstChild("MoveHint")
			if hint then
				hint:Destroy()
			end
		end
	end
end

addMoveHint = function(row, column, isCapture)
	local screenRow, screenColumn = toScreenCoordinates(row, column)
	local hint = Instance.new("Frame")
	hint.Name = "MoveHint"
	hint.AnchorPoint = Vector2.new(0.5, 0.5)
	hint.Position = UDim2.fromScale(0.5, 0.5)
	hint.Size = UDim2.fromScale(isCapture and 0.84 or 0.19, isCapture and 0.84 or 0.19)
	hint.BackgroundColor3 = Color3.fromRGB(102, 79, 58)
	hint.BackgroundTransparency = isCapture and 1 or 0.28
	hint.BorderSizePixel = 0
	hint.ZIndex = 3
	hint.Parent = boardSquares[screenRow][screenColumn]

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = hint

	if isCapture then
		local outline = Instance.new("UIStroke")
		outline.Color = Color3.fromRGB(157, 88, 63)
		outline.Thickness = 4
		outline.Parent = hint
	end
end

showLegalMoves = function(row, column, color)
	clearMoveHints()
	local piece = currentMatch.board[row][column]
	local positionOptions = {
		castlingRights = currentMatch.castlingRights,
		enPassant = currentMatch.enPassant,
		halfmoveClock = currentMatch.halfmoveClock,
	}
	for _, target in ipairs(ChessRules.getPseudoMoves(currentMatch.board, row, column, positionOptions)) do
		local move = {
			fromRow = row,
			fromColumn = column,
			toRow = target[1],
			toColumn = target[2],
		}
		local nextBoard = ChessRules.tryMove(currentMatch.board, move, {
			turn = color,
			castlingRights = positionOptions.castlingRights,
			enPassant = positionOptions.enPassant,
			halfmoveClock = positionOptions.halfmoveClock,
		})
		if nextBoard then
			local key = target[1] .. "_" .. target[2]
			local targetPiece = currentMatch.board[target[1]][target[2]]
			local isCapture = targetPiece ~= nil and targetPiece ~= false
			legalDestinations[key] = {
				fromRow = row,
				fromColumn = column,
				toRow = target[1],
				toColumn = target[2],
				board = nextBoard,
				capture = isCapture,
				promotion = piece:sub(2, 2) == "p" and (target[1] == 1 or target[1] == 8),
			}
			addMoveHint(target[1], target[2], isCapture)
		end
	end
end

submitMove = function(destination, promotion)
	if not currentMatch or pendingMove then
		return
	end

	local playerColor = currentMatch.white.id == player.UserId and "w" or "b"
	local move = {
		fromRow = destination.fromRow,
		fromColumn = destination.fromColumn,
		toRow = destination.toRow,
		toColumn = destination.toColumn,
		promotion = promotion,
	}
	local nextBoard, _, nextPosition = ChessRules.tryMove(currentMatch.board, move, {
		turn = playerColor,
		castlingRights = currentMatch.castlingRights,
		enPassant = currentMatch.enPassant,
		halfmoveClock = currentMatch.halfmoveClock,
	})
	if not nextBoard then
		selected = nil
		clearMoveHints()
		showToast("That move is no longer legal.")
		return
	end

	moveRequestId += 1
	local requestId = moveRequestId
	pendingMove = { id = requestId, capture = destination.capture }
	currentMatch.board = nextBoard
	currentMatch.castlingRights = nextPosition.castlingRights
	currentMatch.enPassant = nextPosition.enPassant
	currentMatch.halfmoveClock = nextPosition.halfmoveClock
	currentMatch.turn = playerColor == "w" and "b" or "w"
	currentMatch.lastMove = {
		fromRow = destination.fromRow,
		fromColumn = destination.fromColumn,
		toRow = destination.toRow,
		toColumn = destination.toColumn,
	}
	selected = nil
	clearMoveHints()
	renderBoard()
	showToast(destination.capture and "Capture! Confirming move..." or "Move sent. Confirming...")
	Remotes.Move:FireServer(
		destination.fromRow,
		destination.fromColumn,
		destination.toRow,
		destination.toColumn,
		promotion,
		requestId
	)
	task.delay(5, function()
		if pendingMove and pendingMove.id == requestId then
			pendingMove = nil
			Remotes.RequestState:FireServer()
			showToast("No response from server. Reloading the board.")
		end
	end)
end

local function addPieceShape(parent, name, x, y, width, height, color, roundness, rotation)
	local shape = Instance.new("Frame")
	shape.Name = name
	shape.AnchorPoint = Vector2.new(0.5, 0.5)
	shape.Position = UDim2.fromScale(x, y)
	shape.Size = UDim2.fromScale(width, height)
	shape.BackgroundColor3 = color
	shape.BorderSizePixel = 0
	shape.Rotation = rotation or 0
	shape.ZIndex = 5
	shape.Parent = parent

	if roundness then
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(roundness, 0)
		corner.Parent = shape
	end

	local outline = Instance.new("UIStroke")
	outline.Color = parent:GetAttribute("OutlineColor") or Color3.fromRGB(56, 61, 55)
	outline.Thickness = 1.25
	outline.Parent = shape
	return shape
end

local function createPieceIcon(square, piece, pieceSkin)
	local style = Cosmetics.PieceSkins[pieceSkin] or Cosmetics.PieceSkins.classic
	local isWhite = piece:sub(1, 1) == "w"
	local color = isWhite and style.white or style.black
	local icon = Instance.new("Frame")
	icon.Name = "PieceIcon"
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = UDim2.fromScale(0.5, 0.5)
	icon.Size = UDim2.fromScale(0.78, 0.82)
	icon.BackgroundTransparency = 1
	icon.ZIndex = 4
	icon:SetAttribute("OutlineColor", isWhite and style.black or style.white)
	icon.Parent = square

	local kind = piece:sub(2, 2)
	addPieceShape(icon, "Base", 0.5, 0.87, 0.86, 0.14, color, 0.45)

	if kind == "p" then
		addPieceShape(icon, "Stem", 0.5, 0.63, 0.34, 0.34, color, 0.35)
		addPieceShape(icon, "Head", 0.5, 0.3, 0.3, 0.3, color, 1)
	elseif kind == "r" then
		addPieceShape(icon, "Tower", 0.5, 0.59, 0.58, 0.42, color, 0.15)
		addPieceShape(icon, "CrownBar", 0.5, 0.3, 0.78, 0.14, color, 0.1)
		for index = 1, 3 do
			addPieceShape(icon, "Battlement" .. index, 0.22 + (index - 1) * 0.28, 0.18, 0.17, 0.18, color, 0.08)
		end
	elseif kind == "n" then
		addPieceShape(icon, "Chest", 0.5, 0.76, 0.62, 0.25, color, 0.3)
		addPieceShape(icon, "Neck", 0.55, 0.57, 0.32, 0.5, color, 0.16, 22)
		addPieceShape(icon, "Mane", 0.68, 0.5, 0.12, 0.43, color, 0.08, 20)
		addPieceShape(icon, "ManeTip", 0.61, 0.3, 0.14, 0.18, color, 0.08, -24)
		addPieceShape(icon, "Head", 0.39, 0.31, 0.42, 0.25, color, 0.18, -4)
		addPieceShape(icon, "Forehead", 0.3, 0.36, 0.19, 0.22, color, 0.12, -12)
		addPieceShape(icon, "Muzzle", 0.2, 0.4, 0.23, 0.14, color, 0.32, -4)
		addPieceShape(icon, "Ear", 0.48, 0.14, 0.08, 0.22, color, 0.08, 8)
		addPieceShape(icon, "Eye", 0.32, 0.28, 0.05, 0.05, isWhite and style.black or style.white, 1)
		addPieceShape(icon, "Nostril", 0.15, 0.39, 0.035, 0.035, isWhite and style.black or style.white, 1)
	elseif kind == "b" then
		addPieceShape(icon, "Body", 0.5, 0.62, 0.44, 0.42, color, 0.3)
		addPieceShape(icon, "Head", 0.5, 0.31, 0.28, 0.28, color, 1)
		addPieceShape(icon, "BishopCut", 0.5, 0.61, 0.07, 0.3, isWhite and style.black or style.white, 0.5, 35)
	elseif kind == "q" then
		addPieceShape(icon, "Body", 0.5, 0.63, 0.48, 0.4, color, 0.3)
		addPieceShape(icon, "CrownBar", 0.5, 0.35, 0.72, 0.12, color, 0.2)
		for index = 1, 5 do
			addPieceShape(icon, "Crown" .. index, 0.16 + (index - 1) * 0.17, 0.22, 0.13, 0.13, color, 1)
		end
	else
		addPieceShape(icon, "Body", 0.5, 0.64, 0.48, 0.39, color, 0.3)
		addPieceShape(icon, "CrownBar", 0.5, 0.34, 0.72, 0.12, color, 0.2)
		addPieceShape(icon, "CrossStem", 0.5, 0.19, 0.11, 0.33, color, 0.2)
		addPieceShape(icon, "CrossBar", 0.5, 0.17, 0.31, 0.1, color, 0.2)
	end

	local badge = Instance.new("TextLabel")
	badge.Name = "PieceName"
	badge.AnchorPoint = Vector2.new(0.5, 0.5)
	badge.Position = UDim2.fromScale(0.84, 0.78)
	badge.Size = UDim2.fromScale(0.28, 0.28)
	badge.BackgroundColor3 = isWhite and style.black or style.white
	badge.TextColor3 = color
	badge.BorderSizePixel = 0
	badge.Font = Enum.Font.GothamBlack
	badge.TextSize = 12
	badge.Text = kind == "n" and "H" or string.upper(kind)
	badge.ZIndex = 6
	badge.Parent = icon
	local badgeCorner = Instance.new("UICorner")
	badgeCorner.CornerRadius = UDim.new(1, 0)
	badgeCorner.Parent = badge

	return icon
end

renderBoard = function()
	if not currentMatch then
		return
	end

	for row = 1, 8 do
		for column = 1, 8 do
			local square = boardSquares[row][column]
			local boardRow, boardColumn = toBoardCoordinates(row, column)
			local piece = currentMatch.board[boardRow][boardColumn]
			square.Text = ""

			local light = (row + column) % 2 == 0
			local boardStyle = Cosmetics.BoardSkins[currentMatch.boardSkin] or Cosmetics.BoardSkins.classic
			local baseColor = light and boardStyle.light or boardStyle.dark
			square.BackgroundColor3 = baseColor

			local lastMove = currentMatch.lastMove
			if lastMove and (
				(lastMove.fromRow == boardRow and lastMove.fromColumn == boardColumn)
				or (lastMove.toRow == boardRow and lastMove.toColumn == boardColumn)
			) then
				local effect = Cosmetics.MoveEffects[currentMatch.moveEffect] or Cosmetics.MoveEffects.none
				square.BackgroundColor3 = baseColor:Lerp(effect.color, 0.35)
			end

			if selected and selected.row == boardRow and selected.column == boardColumn then
				local effect = Cosmetics.MoveEffects[currentMatch.moveEffect] or Cosmetics.MoveEffects.none
				square.BackgroundColor3 = effect.color
			end

			local rendered = renderedPieces[row][column]
			if rendered.code ~= piece or rendered.skin ~= currentMatch.pieceSkin then
				local oldIcon = square:FindFirstChild("PieceIcon")
				if oldIcon then
					oldIcon:Destroy()
				end
				if piece then
					createPieceIcon(square, piece, currentMatch.pieceSkin)
				end
				rendered.code = piece
				rendered.skin = currentMatch.pieceSkin
			end
		end
	end

	local playerColor = currentMatch.white.id == player.UserId and "w" or "b"
	local opponent = playerColor == "w" and currentMatch.black or currentMatch.white
	local own = playerColor == "w" and currentMatch.white or currentMatch.black
	local playerSeconds = playerColor == "w" and currentMatch.white.seconds or currentMatch.black.seconds
	local opponentSeconds = playerColor == "w" and currentMatch.black.seconds or currentMatch.white.seconds
	local matchLabels = (currentMatch.spectating and "  ·  SPECTATING" or "")
		.. (currentMatch.inCheck and "  ·  CHECK" or "")
	matchInfo.Text = string.format(
		"%s  %02d:%02d  |  %s  %02d:%02d%s",
		own.name,
		math.floor(playerSeconds / 60),
		math.floor(playerSeconds % 60),
		opponent.name,
		math.floor(opponentSeconds / 60),
		math.floor(opponentSeconds % 60),
		matchLabels
	)
end

local function setSelectionStyle(buttons, selected)
	for key, button in pairs(buttons) do
		local active = key == selected
		button.BackgroundColor3 = active and Color3.fromRGB(75, 106, 82) or Color3.fromRGB(228, 226, 218)
		button.TextColor3 = active and Color3.new(1, 1, 1) or Color3.fromRGB(55, 60, 56)
	end
end

local function applyLanguage()
	local thai = language == "th"
	title.Text = "READY CHESS GO"
	subtitle.Text = thai and "สวนหมากรุกสาธารณะ" or "PUBLIC CHESS GARDEN"
	play.Text = queued and (thai and "กำลังค้นหา..." or "Searching...") or (thai and "เล่นจัดอันดับ 10+0" or "PLAY 10+0  ·  RANKED")
	resign.Text = thai and "ยกเลิกคิว" or "Cancel Queue"
	difficultyLabel.Text = thai and "ฝึกกับบอต  ·  ระดับ" or "PRACTICE VS BOT  ·  DIFFICULTY"
	difficultyButtons.Easy.Text = thai and "ง่าย" or "Easy"
	difficultyButtons.Medium.Text = thai and "กลาง" or "Medium"
	difficultyButtons.Hard.Text = thai and "ยาก" or "Hard"
	sideHint.Text = thai and "ระบบสุ่มให้คุณเป็นขาวหรือดำทุกเกม" or "Your color is randomly assigned each game."
	botPlay.Text = thai and "เล่นกับบอต" or "PLAY VS BOT"
	lobbyHint.Text = thai and "เดินไปที่โต๊ะ แล้วกด E เพื่อเล่นหรือดูเกม" or "Walk to a park table & press E to play 1v1 or watch."
	settingsTitle.Text = thai and "ตั้งค่า" or "SETTINGS"
	languageLabel.Text = thai and "ภาษา" or "LANGUAGE"
	graphicsLabel.Text = thai and "กราฟฟิก" or "GRAPHICS"
	lowGraphicsButton.Text = thai and "ต่ำ" or "LOW"
	highGraphicsButton.Text = thai and "สูง" or "HIGH"
	promotionTitle.Text = thai and "เลือกตัวหมากที่เลื่อนขั้น" or "PROMOTE PAWN"
	promotionButtons.q.Text = thai and "ควีน  ·  Q" or "QUEEN  ·  Q"
	promotionButtons.r.Text = thai and "เรือ  ·  R" or "ROOK  ·  R"
	promotionButtons.b.Text = thai and "บิชอป  ·  B" or "BISHOP  ·  B"
	promotionButtons.n.Text = thai and "ม้า  ·  N" or "HORSE  ·  N"
	cancelPromotion.Text = thai and "ยกเลิก" or "Cancel"
	setSelectionStyle({ en = englishButton, th = thaiButton }, language)
end

local function applyGraphics()
	local high = graphicsQuality == "high"
	for _, effectName in ipairs({ "ReadyChessGoBloom", "ReadyChessGoSunRays" }) do
		local effect = Lighting:FindFirstChild(effectName)
		if effect then
			effect.Enabled = high
		end
	end
	local map = workspace:FindFirstChild("ReadyChessGoMap")
	if map then
		for _, object in ipairs(map:GetDescendants()) do
			if object:IsA("ParticleEmitter") or object:IsA("PointLight") then
				object.Enabled = high
			end
		end
	end
	setSelectionStyle({ low = lowGraphicsButton, high = highGraphicsButton }, graphicsQuality)
end

settingsButton.Activated:Connect(function()
	settingsPanel.Visible = true
end)
settingsClose.Activated:Connect(function()
	settingsPanel.Visible = false
end)
englishButton.Activated:Connect(function()
	language = "en"
	applyLanguage()
end)
thaiButton.Activated:Connect(function()
	language = "th"
	applyLanguage()
end)
lowGraphicsButton.Activated:Connect(function()
	graphicsQuality = "low"
	applyGraphics()
end)
highGraphicsButton.Activated:Connect(function()
	graphicsQuality = "high"
	applyGraphics()
end)
applyLanguage()
applyGraphics()
applySoundPack()

play.Activated:Connect(function()
	if queued then
		Remotes.LeaveQueue:FireServer()
	else
		Remotes.JoinQueue:FireServer()
	end
end)

hideLobbyButton.Activated:Connect(function()
	lobbyMinimized = true
	setLobbyAreaVisible(true)
end)

showLobbyButton.Activated:Connect(function()
	lobbyMinimized = false
	setLobbyAreaVisible(true)
end)

for diff, btn in pairs(difficultyButtons) do
	btn.Activated:Connect(function()
		botDifficulty = diff
		for key, otherBtn in pairs(difficultyButtons) do
			local active = key == botDifficulty
			otherBtn.BackgroundColor3 = active and Color3.fromRGB(75, 106, 82) or Color3.fromRGB(228, 226, 218)
			otherBtn.TextColor3 = active and Color3.new(1, 1, 1) or Color3.fromRGB(55, 60, 56)
		end
	end)
end

botPlay.Activated:Connect(function()
	Remotes.StartBot:FireServer(botDifficulty)
end)

resign.Activated:Connect(function()
	Remotes.LeaveQueue:FireServer()
end)

resignMatch.Activated:Connect(function()
	Remotes.Resign:FireServer()
end)

drawActionButton.Activated:Connect(function()
	if not currentMatch then
		return
	end
	if currentMatch.drawOfferer and currentMatch.drawOfferer ~= player.UserId then
		Remotes.RespondDraw:FireServer(true)
	else
		Remotes.OfferDraw:FireServer()
	end
end)

claimDrawButton.Activated:Connect(function()
	Remotes.ClaimDraw:FireServer()
end)

declineDrawButton.Activated:Connect(function()
	Remotes.RespondDraw:FireServer(false)
end)

leaveView.Activated:Connect(function()
	Remotes.LeaveView:FireServer()
	currentMatch = nil
	selected = nil
	promotionPending = nil
	promotionPicker.Visible = false
	boardFrame.Visible = false
	updateDrawControls(nil)
	setLobbyAreaVisible(true)
end)

Remotes.LobbyUpdate.OnClientEvent:Connect(function(data)
	stats.Text = string.format(
		"Rating %d  |  Coins %d\nW %d  L %d  D %d  ·  Streak %d (Best %d)",
		data.rating,
		data.coins,
		data.wins,
		data.losses,
		data.draws,
		data.winStreak or 0,
		data.bestWinStreak or 0
	)
end)

Remotes.QueueUpdate.OnClientEvent:Connect(function(isQueued)
	queued = isQueued
	if isQueued then
		play.Text = language == "th" and "กำลังค้นหา..." or "Searching..."
		resign.Visible = true
		resign.Text = language == "th" and "ยกเลิกคิว" or "Cancel Queue"
	else
		play.Text = language == "th" and "เล่นจัดอันดับ 10+0" or "PLAY 10+0  ·  RANKED"
		resign.Visible = false
	end
end)

Remotes.StateUpdate.OnClientEvent:Connect(function(data)
	if pendingMove then
		return
	end
	if finishedMatchId == data.id then
		return
	end
	finishedMatchId = nil
	resultBackdrop.Visible = false
	local newMove = currentMatch and currentMatch.id == data.id
		and currentMatch.moveCount ~= data.moveCount
	local positionChanged = not currentMatch
		or currentMatch.id ~= data.id
		or currentMatch.moveCount ~= data.moveCount
	currentMatch = data
	if positionChanged then
		selected = nil
		clearMoveHints()
	end
	if newMove and data.inCheck then
		playUiSound(checkSound, 1.08)
		showToast("Check!")
	elseif newMove then
		local move = data.lastMove
		local moveKey = move and string.format("%s:%d:%d:%d:%d", data.id, move.fromRow, move.fromColumn, move.toRow, move.toColumn)
		if moveKey and moveKey ~= lastPlayedMoveKey then
			lastPlayedMoveKey = moveKey
			playUiSound(move.capture and captureSound or moveSound, move.capture and 0.86 or 1)
		end
	end
	setLobbyAreaVisible(false)
	boardFrame.Visible = true
	topBar.Visible = true
	updateDrawControls(data)
	renderBoard()
end)

Remotes.MoveResponse.OnClientEvent:Connect(function(requestId, accepted, data, message)
	if not pendingMove or pendingMove.id ~= requestId then
		return
	end

	local wasCapture = pendingMove.capture
	pendingMove = nil
	selected = nil
	clearMoveHints()
	if data then
		currentMatch = data
		updateDrawControls(data)
		renderBoard()
	else
		Remotes.RequestState:FireServer()
	end

	if accepted then
		if data and data.inCheck then
			showToast("Move confirmed — check!")
		else
			showToast(wasCapture and "Capture confirmed." or "Move confirmed.")
		end
	else
		showToast(message or "Move rejected. The board has been restored.")
	end
end)

Remotes.MatchResult.OnClientEvent:Connect(function(result, reason, ratingChange, winStreak, bestWinStreak)
	finishedMatchId = currentMatch and currentMatch.id or finishedMatchId
	pendingMove = nil
	promotionPending = nil
	promotionPicker.Visible = false
	selected = nil
	clearMoveHints()
	resignMatch.Visible = false
	leaveView.Visible = false
	drawActionButton.Visible = false
	claimDrawButton.Visible = false
	declineDrawButton.Visible = false
	topBar.Visible = false
	boardFrame.Visible = false
	setLobbyAreaVisible(true)
	selected = nil
	currentMatch = nil

	local message = result == "win" and "Victory"
		or result == "loss" and "Defeat"
		or "Draw"
	local reasonLabels = {
		checkmate = "CHECKMATE",
		stalemate = "STALEMATE",
		resign = "RESIGNATION",
		timeout = "TIME OUT",
		disconnect = "DISCONNECT",
		agreement = "DRAW AGREED",
		insufficientMaterial = "INSUFFICIENT MATERIAL",
		fiftyMove = "50-MOVE RULE",
		threefoldRepetition = "THREEFOLD REPETITION",
	}
	local reasonLabel = reasonLabels[reason] or string.upper(string.gsub(reason or "finished", "_", " "))
	local change = ratingChange or 0
	local sign = change > 0 and "+" or ""
	resultTitle.Text = string.upper(message) .. (result == "win" and "!" or "")
	resultTitle.TextColor3 = result == "win" and Color3.fromRGB(91, 112, 96)
		or result == "loss" and Color3.fromRGB(157, 88, 63)
		or Color3.fromRGB(103, 68, 46)
	resultReason.Text = reasonLabel
	resultStats.Text = string.format(
		"Rating %s%d\nWin streak %d  ·  Best %d",
		sign,
		change,
		winStreak or 0,
		bestWinStreak or 0
	)
	stats.Text = string.format(
		"%s  |  %s  |  Win streak %d",
		message,
		reasonLabel,
		winStreak or 0
	)
	play.Text = "PLAY AGAIN"
	resultBackdrop.Visible = true
end)

Remotes.LoginReward.OnClientEvent:Connect(function(streak, reward)
	task.delay(0.2, function()
		print(("Daily Login: day %d, +%d coins"):format(streak, reward))
	end)
end)

Remotes.GameNotice.OnClientEvent:Connect(function(message)
	if message == "The match has ended." and currentMatch and currentMatch.spectating then
		currentMatch = nil
		boardFrame.Visible = false
		topBar.Visible = false
		leaveView.Visible = false
		setLobbyAreaVisible(true)
	end
	toast.Text = message
	toast.Visible = true
	task.delay(4, function()
		if toast.Text == message then
			toast.Visible = false
		end
	end)
end)

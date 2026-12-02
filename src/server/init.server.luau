local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

local shared = ReplicatedStorage:WaitForChild("ReadyChessGo")
local ChessRules = require(shared:WaitForChild("ChessRules"))
local Remotes = require(shared:WaitForChild("Remotes"))
local MapBuilder = require(script:WaitForChild("MapBuilder"))

local profileStore = DataStoreService:GetDataStore("ReadyChessGoProfilesV1")
local leaderboardStore = DataStoreService:GetOrderedDataStore("ReadyChessGoRatingV1")

local profiles = {}
local queues = {}
local matches = {}
local playerMatch = {}
local playerWatching = {}
local playerWaitingTable = {}
local tables = MapBuilder.build()
print("[ReadyChessGo] Lobby map and chess tables are ready.")

local function sendNotice(player, message)
	Remotes.GameNotice:FireClient(player, message)
end

local function findFreeTable()
	for tableId, tableInfo in ipairs(tables) do
		if not tableInfo.matchId and not tableInfo.waitingPlayer then
			return tableId
		end
	end
	return nil
end

local function setTableOpen(tableId)
	local tableInfo = tableId and tables[tableId]
	if not tableInfo then
		return
	end
	tableInfo.matchId = nil
	tableInfo.waitingPlayer = nil
	MapBuilder.setTableStatus(tableInfo, "open")
	MapBuilder.clearBoard(tableInfo)
end

local START_RATING = 1200
local START_SECONDS = 10 * 60

local function defaultProfile()
	return {
		rating = START_RATING,
		coins = 500,
		wins = 0,
		losses = 0,
		draws = 0,
		winStreak = 0,
		bestWinStreak = 0,
		lastLogin = "",
		loginStreak = 0,
		inventory = {},
		equippedBoard = "classic",
		equippedPieces = "classic",
	}
end

local function loadProfile(player)
	local data
	local ok = pcall(function()
		data = profileStore:GetAsync("u_" .. player.UserId)
	end)

	local profile = defaultProfile()
	if ok and type(data) == "table" then
		for key, value in pairs(data) do
			profile[key] = value
		end
	end
	profiles[player] = profile

	pcall(function()
		leaderboardStore:SetAsync(tostring(player.UserId), profile.rating)
	end)

	return profile
end

local function saveProfile(player)
	local profile = profiles[player]
	if not profile then
		return
	end

	pcall(function()
		profileStore:SetAsync("u_" .. player.UserId, profile)
		leaderboardStore:SetAsync(tostring(player.UserId), profile.rating)
	end)
end

local function applyDailyLogin(player)
	local profile = profiles[player]
	if not profile then
		return
	end

	local today = os.date("!%Y-%m-%d")
	if profile.lastLogin == today then
		return
	end

	if profile.lastLogin ~= "" then
		local yesterday = os.date("!%Y-%m-%d", os.time() - 86400)
		if profile.lastLogin == yesterday then
			profile.loginStreak += 1
		else
			profile.loginStreak = 1
		end
	else
		profile.loginStreak = 1
	end

	profile.lastLogin = today
	local reward = 100 + math.min(profile.loginStreak, 7) * 50
	profile.coins += reward
	Remotes.LoginReward:FireClient(player, profile.loginStreak, reward)
	saveProfile(player)
end

local function lobbyData(player)
	local profile = profiles[player]
	if not profile then
		return nil
	end

	return {
		rating = profile.rating,
		coins = profile.coins,
		wins = profile.wins,
		losses = profile.losses,
		draws = profile.draws,
		winStreak = profile.winStreak,
		bestWinStreak = profile.bestWinStreak,
		loginStreak = profile.loginStreak,
		equippedBoard = profile.equippedBoard,
		equippedPieces = profile.equippedPieces,
	}
end

local function sendLobby(player)
	Remotes.LobbyUpdate:FireClient(player, lobbyData(player))
end

local function playerName(player)
	return player.DisplayName
end

local function calculateDelta(winnerRating, loserRating)
	local expected = 1 / (1 + 10 ^ ((loserRating - winnerRating) / 400))
	local change = math.floor(32 * (1 - expected) + 0.5)
	return math.max(12, math.min(32, change))
end

local function serializeBoard(board)
	local result = {}
	for row = 1, 8 do
		result[row] = {}
		for column = 1, 8 do
			result[row][column] = board[row][column] or false
		end
	end
	return result
end

local function positionKey(board, turn, castlingRights, enPassant)
	local squares = {}
	for row = 1, 8 do
		for column = 1, 8 do
			squares[#squares + 1] = board[row][column] or "-"
		end
	end

	local rights = castlingRights or {}
	local castling = table.concat({
		rights.wk and "K" or "-",
		rights.wq and "Q" or "-",
		rights.bk and "k" or "-",
		rights.bq and "q" or "-",
	})
	local ep = "-"
	if enPassant then
		local options = {
			castlingRights = castlingRights,
			enPassant = enPassant,
		}
		for row = 1, 8 do
			for column = 1, 8 do
				if board[row][column] == turn .. "p" then
					for _, target in ipairs(ChessRules.getPseudoMoves(board, row, column, options)) do
						if target[1] == enPassant.row and target[2] == enPassant.column
							and target[3] == true then
							local move = {
								fromRow = row,
								fromColumn = column,
								toRow = target[1],
								toColumn = target[2],
								enPassant = true,
							}
							if ChessRules.tryMove(board, move, {
								turn = turn,
								castlingRights = castlingRights,
								enPassant = enPassant,
							}) then
								ep = enPassant.row .. ":" .. enPassant.column
								break
							end
						end
					end
				end
				if ep ~= "-" then
					break
				end
			end
			if ep ~= "-" then
				break
			end
		end
	end
	return table.concat(squares, ",") .. "|" .. turn .. "|" .. castling .. "|" .. ep
end

local function recordPosition(match)
	local key = positionKey(match.board, match.turn, match.castlingRights, match.enPassant)
	match.positionCounts[key] = (match.positionCounts[key] or 0) + 1
end

local function getMatchUpdate(match)
	local key = positionKey(match.board, match.turn, match.castlingRights, match.enPassant)
	return {
		id = match.id,
		turn = match.turn,
		status = match.status,
		board = serializeBoard(match.board),
		white = {
			id = match.white.UserId,
			name = playerName(match.white),
			seconds = match.whiteSeconds,
		},
		black = {
			id = match.black.UserId,
			name = playerName(match.black),
			seconds = match.blackSeconds,
		},
		isBot = match.isBot,
		difficulty = match.difficulty,
		tableId = match.tableId,
		boardSkin = match.boardSkin,
		pieceSkin = match.pieceSkin,
		pieceEffect = match.pieceEffect,
		moveEffect = match.moveEffect,
		lastMove = match.lastMove,
		moveCount = match.moveCount,
		halfmoveClock = match.halfmoveClock,
		drawOfferer = match.drawOfferer and match.drawOfferer.UserId or nil,
		canClaimFiftyMove = match.halfmoveClock >= 100,
		canClaimThreefold = (match.positionCounts[key] or 0) >= 3,
		castlingRights = match.castlingRights,
		enPassant = match.enPassant,
		inCheck = ChessRules.isInCheck(match.board, match.turn),
	}
end

local function sendMatchState(match)
	for _, player in ipairs({ match.white, match.black }) do
		if typeof(player) == "Instance" and player:IsA("Player") and player.Parent == Players then
			Remotes.StateUpdate:FireClient(player, getMatchUpdate(match))
		end
	end
	for spectator in pairs(match.spectators) do
		if spectator.Parent == Players then
			local state = getMatchUpdate(match)
			state.spectating = true
			Remotes.StateUpdate:FireClient(spectator, state)
		else
			match.spectators[spectator] = nil
		end
	end
end

local function finishMatch(match, winnerColor, reason)
	if match.status ~= "playing" then
		return
	end
	match.status = "finished"
	match.reason = reason

	local winner, loser
	if winnerColor == "w" then
		winner = match.white
		loser = match.black
	elseif winnerColor == "b" then
		winner = match.black
		loser = match.white
	end

	if winnerColor == "draw" then
		for _, player in ipairs({ match.white, match.black }) do
			local profile = profiles[player]
			if profile then
				profile.draws += 1
				profile.coins += 50
				profile.winStreak = 0
				saveProfile(player)
				sendLobby(player)
				Remotes.MatchResult:FireClient(
					player,
					"draw",
					reason,
					0,
					profile.winStreak,
					profile.bestWinStreak
				)
			end
		end
	else
		local winnerProfile = profiles[winner]
		local loserProfile = profiles[loser]
		local winnerDelta = 0
		local loserDelta = 0

		if winnerProfile then
			winnerProfile.wins += 1
			winnerProfile.coins += match.isBot and 50 or 100
			winnerProfile.winStreak += 1
			winnerProfile.bestWinStreak = math.max(
				winnerProfile.bestWinStreak,
				winnerProfile.winStreak
			)
		end
		if loserProfile then
			loserProfile.losses += 1
			loserProfile.coins += 25
			loserProfile.winStreak = 0
		end

		if match.rated and winnerProfile and loserProfile then
			winnerDelta = calculateDelta(winnerProfile.rating, loserProfile.rating)
			loserDelta = -math.max(8, math.floor(winnerDelta * 0.75))
			winnerProfile.rating = math.max(100, winnerProfile.rating + winnerDelta)
			loserProfile.rating = math.max(100, loserProfile.rating + loserDelta)
		end

		for _, player in ipairs({ match.white, match.black }) do
			local profile = profiles[player]
			if profile then
				saveProfile(player)
				sendLobby(player)
				if player == winner then
					Remotes.MatchResult:FireClient(
						player,
						"win",
						reason,
						winnerDelta,
						profile.winStreak,
						profile.bestWinStreak
					)
				else
					Remotes.MatchResult:FireClient(
						player,
						"loss",
						reason,
						loserDelta,
						profile.winStreak,
						profile.bestWinStreak
					)
				end
			end
		end
	end

	for _, player in ipairs({ match.white, match.black }) do
		if typeof(player) == "Instance" and player:IsA("Player") then
			playerMatch[player] = nil
		end
	end
	for spectator in pairs(match.spectators) do
		playerWatching[spectator] = nil
		if spectator.Parent == Players then
			Remotes.GameNotice:FireClient(spectator, "The match has ended.")
		end
	end

	matches[match.id] = nil
	setTableOpen(match.tableId)
	task.delay(2, function()
		if typeof(match.white) == "Instance" and match.white.Parent == Players then
			sendLobby(match.white)
		end
		if typeof(match.black) == "Instance" and match.black.Parent == Players then
			sendLobby(match.black)
		end
	end)
end

local matchCounter = 0
local function seatPlayerAtTable(tableInfo, player, color)
	task.spawn(function()
		for _ = 1, 20 do
			if player.Parent ~= Players then
				return
			end
			if MapBuilder.seatPlayer(tableInfo, player, color) then
				return
			end
			task.wait(0.25)
		end
		sendNotice(player, "Could not sit at the table. You can still play from here.")
	end)
end

local function createMatch(white, black, tableId, matchOptions)
	matchOptions = matchOptions or {}
	for queuePlayer, _ in pairs(queues) do
		if queuePlayer == white or queuePlayer == black then
			queues[queuePlayer] = nil
			Remotes.QueueUpdate:FireClient(queuePlayer, false)
		end
	end
	if typeof(white) == "Instance" then
		playerWaitingTable[white] = nil
	end
	if typeof(black) == "Instance" then
		playerWaitingTable[black] = nil
	end

	local botColor = nil
	if matchOptions.isBot == true then
		botColor = (typeof(white) ~= "Instance") and "w" or "b"
	end

	matchCounter += 1
	local match = {
		id = matchCounter,
		white = white,
		black = black,
		board = ChessRules.createInitialBoard(),
		turn = "w",
		status = "playing",
		castlingRights = { wk = true, wq = true, bk = true, bq = true },
		enPassant = nil,
		rated = matchOptions.rated == true,
		isBot = matchOptions.isBot == true,
		botColor = botColor,
		difficulty = matchOptions.difficulty,
		tableId = tableId,
		boardSkin = tableId and tables[tableId].appearance.boardSkin or "classic",
		pieceSkin = tableId and tables[tableId].appearance.pieceSkin or "classic",
		pieceEffect = tableId and tables[tableId].appearance.pieceEffect or "none",
		moveEffect = tableId and tables[tableId].appearance.moveEffect or "none",
		spectators = {},
		whiteSeconds = START_SECONDS,
		blackSeconds = START_SECONDS,
		lastTick = os.clock(),
		moveCount = 0,
		halfmoveClock = 0,
		positionCounts = {},
	}
	match.positionCounts[positionKey(match.board, match.turn, match.castlingRights, match.enPassant)] = 1
	matches[match.id] = match
	if typeof(white) == "Instance" then
		playerMatch[white] = match
	end
	if typeof(black) == "Instance" then
		playerMatch[black] = match
	end
	if tableId then
		local tableInfo = tables[tableId]
		tableInfo.waitingPlayer = nil
		tableInfo.matchId = match.id
		MapBuilder.setTableStatus(tableInfo, "playing", "MATCH IN PROGRESS")
		MapBuilder.setBoard(tableInfo, match.board)
		if typeof(white) == "Instance" and white:IsA("Player") then
			seatPlayerAtTable(tableInfo, white, "white")
		end
		if typeof(black) == "Instance" and black:IsA("Player") then
			seatPlayerAtTable(tableInfo, black, "black")
		end
	end
	sendMatchState(match)
	return match
end

local function tryMatchPlayers()
	local waiting = {}
	for player, queuedAt in pairs(queues) do
		if player.Parent == Players then
			table.insert(waiting, { player = player, queuedAt = queuedAt })
		else
			queues[player] = nil
		end
	end

	table.sort(waiting, function(a, b)
		return a.queuedAt < b.queuedAt
	end)

	for index = 1, #waiting - 1, 2 do
		local tableId = findFreeTable()
		if not tableId then
			return
		end
		local p1 = waiting[index].player
		local p2 = waiting[index + 1].player
		if math.random(1, 2) == 1 then
			createMatch(p1, p2, tableId, { rated = true })
		else
			createMatch(p2, p1, tableId, { rated = true })
		end
	end
end

local function getLegalMoves(board, color, positionOptions)
	local legalMoves = {}
	positionOptions = positionOptions or {}
	for row = 1, 8 do
		for column = 1, 8 do
			local piece = board[row][column]
			if piece and piece:sub(1, 1) == color then
				for _, target in ipairs(ChessRules.getPseudoMoves(board, row, column, positionOptions)) do
					local move = {
						fromRow = row,
						fromColumn = column,
						toRow = target[1],
						toColumn = target[2],
					capture = board[target[1]][target[2]] ~= nil or target[3] == true,
					}
					if piece:sub(2, 2) == "p" and (target[1] == 1 or target[1] == 8) then
						move.promotion = "q"
					end
					local nextBoard, _, nextPosition = ChessRules.tryMove(board, move, {
						turn = color,
						castlingRights = positionOptions.castlingRights,
						enPassant = positionOptions.enPassant,
						halfmoveClock = positionOptions.halfmoveClock,
					})
					if nextBoard then
						table.insert(legalMoves, {
							move = move,
							board = nextBoard,
							castlingRights = nextPosition.castlingRights,
							enPassant = nextPosition.enPassant,
							halfmoveClock = nextPosition.halfmoveClock,
						})
					end
				end
			end
		end
	end
	return legalMoves
end

local pieceValues = {
	p = 1,
	n = 3,
	b = 3,
	r = 5,
	q = 9,
	k = 0,
}

local function evaluateForColor(board, color)
	local score = 0
	for row = 1, 8 do
		for column = 1, 8 do
			local piece = board[row][column]
			if piece then
				local value = pieceValues[piece:sub(2, 2)] or 0
				score += piece:sub(1, 1) == color and value or -value
			end
		end
	end
	return score
end

local function chooseBotMove(match, legalMoves)
	if match.difficulty == "Easy" then
		return legalMoves[math.random(1, #legalMoves)]
	end

	local botColor = match.botColor or "b"
	local opponentColor = botColor == "w" and "b" or "w"
	local bestMove = nil
	local bestScore = -math.huge
	for _, candidate in ipairs(legalMoves) do
		local score = evaluateForColor(candidate.board, botColor)
		if match.difficulty == "Hard" then
			local replies = getLegalMoves(candidate.board, opponentColor, candidate)
			if #replies == 0 then
				score = ChessRules.isInCheck(candidate.board, opponentColor) and 1000 or score
			else
				local opponentBest = math.huge
				for _, reply in ipairs(replies) do
					opponentBest = math.min(opponentBest, evaluateForColor(reply.board, botColor))
				end
				score = opponentBest
			end
		end

		if score > bestScore or (score == bestScore and math.random() < 0.35) then
			bestScore = score
			bestMove = candidate
		end
	end
	return bestMove
end

local function makeBotMove(match)
	local botColor = match.botColor or "b"
	local opponentColor = botColor == "w" and "b" or "w"
	if match.status ~= "playing" or match.turn ~= botColor or not match.isBot then
		return
	end

	local legalMoves = getLegalMoves(match.board, botColor, match)
	if #legalMoves == 0 then
		if ChessRules.isInCheck(match.board, botColor) then
			finishMatch(match, opponentColor, "checkmate")
		else
			finishMatch(match, "draw", "stalemate")
		end
		return
	end

	local choice = chooseBotMove(match, legalMoves)
	match.board = choice.board
	match.castlingRights = choice.castlingRights
	match.enPassant = choice.enPassant
	match.halfmoveClock = choice.halfmoveClock
	match.turn = opponentColor
	match.moveCount += 1
	recordPosition(match)
	match.lastMove = choice.move
	MapBuilder.setBoard(tables[match.tableId], match.board)
	MapBuilder.playMoveEffect(tables[match.tableId], choice.move)
	sendMatchState(match)

	if not ChessRules.hasAnyLegalMove(match.board, opponentColor, {
		castlingRights = match.castlingRights,
		enPassant = match.enPassant,
	}) then
		if ChessRules.isInCheck(match.board, opponentColor) then
			finishMatch(match, botColor, "checkmate")
		else
			finishMatch(match, "draw", "stalemate")
		end
	elseif ChessRules.isInsufficientMaterial(match.board) then
		finishMatch(match, "draw", "insufficientMaterial")
	end
end

local function handleTablePrompt(tableInfo, player)
	if not profiles[player] then
		sendNotice(player, "Your player data is still loading. Try again.")
		return
	end
	if playerMatch[player] or playerWatching[player] or queues[player] then
		sendNotice(player, "Leave your current game or queue before using a table.")
		return
	end

	if tableInfo.matchId then
		local match = matches[tableInfo.matchId]
		if not match or match.status ~= "playing" then
			setTableOpen(tableInfo.id)
			return
		end
		match.spectators[player] = true
		playerWatching[player] = match
		local state = getMatchUpdate(match)
		state.spectating = true
		Remotes.StateUpdate:FireClient(player, state)
		return
	end

	if tableInfo.waitingPlayer then
		if tableInfo.waitingPlayer == player then
			tableInfo.waitingPlayer = nil
			playerWaitingTable[player] = nil
			MapBuilder.standPlayer(player)
			MapBuilder.setTableStatus(tableInfo, "open")
			sendNotice(player, "You left the table.")
			return
		end

		local opponent = tableInfo.waitingPlayer
		if opponent.Parent ~= Players then
			tableInfo.waitingPlayer = nil
			playerWaitingTable[opponent] = nil
			MapBuilder.setTableStatus(tableInfo, "open")
		else
			if math.random(1, 2) == 1 then
				createMatch(opponent, player, tableInfo.id, { rated = false })
			else
				createMatch(player, opponent, tableInfo.id, { rated = false })
			end
			sendNotice(opponent, "Your 1v1 match is starting.")
			return
		end
	end

	tableInfo.waitingPlayer = player
	playerWaitingTable[player] = tableInfo.id
	seatPlayerAtTable(tableInfo, player, "white")
	MapBuilder.setTableStatus(tableInfo, "waiting")
	sendNotice(player, "Waiting at table " .. tableInfo.id .. ". Another player can join this table.")
end

for _, tableInfo in ipairs(tables) do
	local currentTable = tableInfo
	currentTable.prompt.Triggered:Connect(function(player)
		handleTablePrompt(currentTable, player)
	end)
end

task.spawn(function()
	while true do
		task.wait(1)
		tryMatchPlayers()
		for _, match in pairs(matches) do
			if match.status == "playing" then
				local elapsed = os.clock() - match.lastTick
				match.lastTick = os.clock()
				if match.turn == "w" then
					match.whiteSeconds -= elapsed
				else
					match.blackSeconds -= elapsed
				end

				if match.whiteSeconds <= 0 then
					finishMatch(match, "b", "timeout")
				elseif match.blackSeconds <= 0 then
					finishMatch(match, "w", "timeout")
				else
					sendMatchState(match)
				end
			end
		end
	end
end)

Players.PlayerAdded:Connect(function(player)
	loadProfile(player)
	applyDailyLogin(player)
	sendLobby(player)
end)

for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(function()
		loadProfile(player)
		applyDailyLogin(player)
		sendLobby(player)
	end)
end

Players.PlayerRemoving:Connect(function(player)
	queues[player] = nil
	local waitingTableId = playerWaitingTable[player]
	if waitingTableId and tables[waitingTableId] then
		setTableOpen(waitingTableId)
	end
	playerWaitingTable[player] = nil

	local watchedMatch = playerWatching[player]
	if watchedMatch then
		watchedMatch.spectators[player] = nil
		playerWatching[player] = nil
	end

	local match = playerMatch[player]
	if match and match.status == "playing" then
		local winnerColor = match.white == player and "b" or "w"
		finishMatch(match, winnerColor, "disconnect")
	end
	saveProfile(player)
	profiles[player] = nil
end)

Remotes.JoinQueue.OnServerEvent:Connect(function(player)
	if playerMatch[player] or playerWatching[player] or playerWaitingTable[player] or queues[player] then
		return
	end
	queues[player] = os.clock()
	Remotes.QueueUpdate:FireClient(player, true)
	tryMatchPlayers()
end)

Remotes.LeaveQueue.OnServerEvent:Connect(function(player)
	queues[player] = nil
	Remotes.QueueUpdate:FireClient(player, false)
end)

Remotes.StartBot.OnServerEvent:Connect(function(player, difficulty)
	if difficulty ~= "Easy" and difficulty ~= "Medium" and difficulty ~= "Hard" then
		sendNotice(player, "Choose Easy, Medium, or Hard.")
		return
	end
	if playerMatch[player] or playerWatching[player] or playerWaitingTable[player] or queues[player] then
		sendNotice(player, "Leave your current game or queue before starting a bot game.")
		return
	end

	local tableId = findFreeTable()
	if not tableId then
		sendNotice(player, "All chess tables are in use. Try again in a moment.")
		return
	end

	local bot = {
		UserId = 0,
		DisplayName = "Chess Bot (" .. difficulty .. ")",
	}
	-- Server decides the color; clients cannot force white or black.
	local playerIsWhite = math.random(1, 2) == 1
	local match
	if playerIsWhite then
		match = createMatch(player, bot, tableId, {
			isBot = true,
			difficulty = difficulty,
		})
	else
		match = createMatch(bot, player, tableId, {
			isBot = true,
			difficulty = difficulty,
		})
		task.delay(difficulty == "Easy" and 0.5 or 0.85, function()
			makeBotMove(match)
		end)
	end
end)

Remotes.WatchTable.OnServerEvent:Connect(function(player, tableId)
	if type(tableId) ~= "number" or tableId % 1 ~= 0 or not tables[tableId] then
		return
	end
	handleTablePrompt(tables[tableId], player)
end)

Remotes.LeaveView.OnServerEvent:Connect(function(player)
	local match = playerWatching[player]
	if not match then
		return
	end
	match.spectators[player] = nil
	playerWatching[player] = nil
	Remotes.GameNotice:FireClient(player, "You left spectator view.")
	sendLobby(player)
end)

Remotes.RequestState.OnServerEvent:Connect(function(player)
	local match = playerMatch[player] or playerWatching[player]
	if match and match.status == "playing" then
		local state = getMatchUpdate(match)
		state.spectating = playerWatching[player] ~= nil
		Remotes.StateUpdate:FireClient(player, state)
	else
		sendLobby(player)
	end
end)

local function sendMoveResponse(player, requestId, accepted, state, message)
	if type(requestId) == "number" then
		Remotes.MoveResponse:FireClient(player, requestId, accepted, state, message)
	end
end

Remotes.Move.OnServerEvent:Connect(function(player, fromRow, fromColumn, toRow, toColumn, promotion, requestId)
	local match = playerMatch[player]
	if not match or match.status ~= "playing" then
		sendMoveResponse(player, requestId, false, nil, "No active match.")
		return
	end

	local playerColor = match.white == player and "w" or "b"
	if playerColor ~= match.turn then
		sendMoveResponse(player, requestId, false, getMatchUpdate(match), "Wait for your turn.")
		return
	end

	if type(fromRow) ~= "number" or type(fromColumn) ~= "number"
		or type(toRow) ~= "number" or type(toColumn) ~= "number"
		or fromRow % 1 ~= 0 or fromColumn % 1 ~= 0
		or toRow % 1 ~= 0 or toColumn % 1 ~= 0
		or fromRow < 1 or fromRow > 8 or fromColumn < 1 or fromColumn > 8
		or toRow < 1 or toRow > 8 or toColumn < 1 or toColumn > 8
		or (promotion ~= nil and promotion ~= "q" and promotion ~= "r" and promotion ~= "b" and promotion ~= "n") then
		sendMoveResponse(player, requestId, false, getMatchUpdate(match), "Invalid move.")
		return
	end

	local isCapture = match.board[toRow][toColumn] ~= nil
		or (match.board[fromRow][fromColumn] and match.board[fromRow][fromColumn]:sub(2, 2) == "p" and fromColumn ~= toColumn)
	local nextBoard, _, nextPosition = ChessRules.tryMove(match.board, {
		fromRow = fromRow,
		fromColumn = fromColumn,
		toRow = toRow,
		toColumn = toColumn,
		promotion = promotion,
	}, {
		turn = match.turn,
		castlingRights = match.castlingRights,
		enPassant = match.enPassant,
		halfmoveClock = match.halfmoveClock,
	})

	if not nextBoard then
		sendMoveResponse(player, requestId, false, getMatchUpdate(match), "That move is not legal.")
		return
	end

	local previousDrawOfferer = match.drawOfferer
	match.drawOfferer = nil
	match.board = nextBoard
	match.castlingRights = nextPosition.castlingRights
	match.enPassant = nextPosition.enPassant
	match.halfmoveClock = nextPosition.halfmoveClock
	match.turn = match.turn == "w" and "b" or "w"
	match.moveCount += 1
	recordPosition(match)
	match.lastMove = {
		fromRow = fromRow,
		fromColumn = fromColumn,
		toRow = toRow,
		toColumn = toColumn,
		capture = isCapture,
	}
	if match.tableId then
		MapBuilder.setBoard(tables[match.tableId], match.board)
		MapBuilder.playMoveEffect(tables[match.tableId], match.lastMove)
	end
	if previousDrawOfferer and previousDrawOfferer ~= player then
		sendNotice(previousDrawOfferer, "Your draw offer was declined by a move.")
	end
	sendMatchState(match)
	sendMoveResponse(player, requestId, true, getMatchUpdate(match), nil)

	if not ChessRules.hasAnyLegalMove(match.board, match.turn, {
		castlingRights = match.castlingRights,
		enPassant = match.enPassant,
	}) then
		if ChessRules.isInCheck(match.board, match.turn) then
			finishMatch(match, match.turn == "w" and "b" or "w", "checkmate")
		else
			finishMatch(match, "draw", "stalemate")
		end
	elseif ChessRules.isInsufficientMaterial(match.board) then
		finishMatch(match, "draw", "insufficientMaterial")
	elseif match.isBot and match.turn == (match.botColor or "b") then
		task.delay(match.difficulty == "Easy" and 0.4 or 0.8, function()
			makeBotMove(match)
		end)
	end
end)

Remotes.OfferDraw.OnServerEvent:Connect(function(player)
	local match = playerMatch[player]
	if not match or match.status ~= "playing" then
		return
	end
	if match.isBot then
		sendNotice(player, "Draw offers are available in player matches.")
		return
	end

	if match.drawOfferer then
		if match.drawOfferer ~= player then
			finishMatch(match, "draw", "agreement")
		end
		return
	end

	local playerColor = match.white == player and "w" or "b"
	if playerColor ~= match.turn then
		sendNotice(player, "Offer a draw on your turn.")
		return
	end

	match.drawOfferer = player
	sendMatchState(match)
	local opponent = match.white == player and match.black or match.white
	sendNotice(opponent, "Your opponent offered a draw.")
end)

Remotes.RespondDraw.OnServerEvent:Connect(function(player, accepted)
	local match = playerMatch[player]
	if not match or match.status ~= "playing" or not match.drawOfferer
		or match.drawOfferer == player then
		return
	end

	local offerer = match.drawOfferer
	if accepted == true then
		finishMatch(match, "draw", "agreement")
	else
		match.drawOfferer = nil
		sendMatchState(match)
		sendNotice(offerer, "Your draw offer was declined.")
	end
end)

Remotes.ClaimDraw.OnServerEvent:Connect(function(player)
	local match = playerMatch[player]
	if not match or match.status ~= "playing" then
		return
	end

	local key = positionKey(match.board, match.turn, match.castlingRights, match.enPassant)
	if match.halfmoveClock >= 100 then
		finishMatch(match, "draw", "fiftyMove")
	elseif (match.positionCounts[key] or 0) >= 3 then
		finishMatch(match, "draw", "threefoldRepetition")
	else
		sendNotice(player, "A draw cannot be claimed yet.")
	end
end)

Remotes.Resign.OnServerEvent:Connect(function(player)
	local match = playerMatch[player]
	if not match or match.status ~= "playing" then
		return
	end
	local winnerColor = match.white == player and "b" or "w"
	finishMatch(match, winnerColor, "resign")
end)

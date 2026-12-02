local ChessRules = {}

local function copyBoard(board)
	local result = {}
	for r = 1, 8 do
		result[r] = {}
		for c = 1, 8 do
			result[r][c] = board[r][c]
		end
	end
	return result
end

local function colorOf(piece)
	if not piece then
		return nil
	end
	return piece:sub(1, 1)
end

local function inside(row, column)
	return row >= 1 and row <= 8 and column >= 1 and column <= 8
end

local function attacked(board, row, column, byColor)
	for r = 1, 8 do
		for c = 1, 8 do
			local piece = board[r][c]
			if piece and colorOf(piece) == byColor then
				local kind = piece:sub(2, 2)
				if kind == "p" then
					local direction = byColor == "w" and -1 or 1
					if r + direction == row and (c - 1 == column or c + 1 == column) then
						return true
					end
				elseif kind == "n" then
					local dr = math.abs(r - row)
					local dc = math.abs(c - column)
					if dr * dc == 2 then
						return true
					end
				elseif kind == "b" or kind == "r" or kind == "q" then
					local dr = row - r
					local dc = column - c
					local diagonal = math.abs(dr) == math.abs(dc)
					local straight = dr == 0 or dc == 0
					local valid = (kind == "b" and diagonal)
						or (kind == "r" and straight)
						or (kind == "q" and (diagonal or straight))
					if valid then
						local stepR = dr == 0 and 0 or dr / math.abs(dr)
						local stepC = dc == 0 and 0 or dc / math.abs(dc)
						local cr = r + stepR
						local cc = c + stepC
						local clear = true
						while cr ~= row or cc ~= column do
							if board[cr][cc] then
								clear = false
								break
							end
							cr += stepR
							cc += stepC
						end
						if clear then
							return true
						end
					end
				elseif kind == "k" then
					if math.abs(r - row) <= 1 and math.abs(c - column) <= 1 then
						return true
					end
				end
			end
		end
	end
	return false
end

local function findKing(board, color)
	for r = 1, 8 do
		for c = 1, 8 do
			local piece = board[r][c]
			if piece == color .. "k" then
				return r, c
			end
	end
	end
end

local function isInCheck(board, color)
	local row, column = findKing(board, color)
	if not row then
		return true
	end
	return attacked(board, row, column, color == "w" and "b" or "w")
end

local function pseudoMoves(board, row, column, options)
	local piece = board[row][column]
	if not piece then
		return {}
	end

	local color = colorOf(piece)
	local kind = piece:sub(2, 2)
	local moves = {}

	local function addMove(targetRow, targetColumn)
		if inside(targetRow, targetColumn) then
			local target = board[targetRow][targetColumn]
			if not target or (colorOf(target) ~= color and target:sub(2, 2) ~= "k") then
				table.insert(moves, { targetRow, targetColumn })
			end
		end
	end

	if kind == "p" then
		local direction = color == "w" and -1 or 1
		local one = row + direction
		if inside(one, column) and not board[one][column] then
			table.insert(moves, { one, column })
			local two = row + direction * 2
			if row == (color == "w" and 7 or 2) and not board[two][column] then
				table.insert(moves, { two, column })
			end
		end
		for _, dc in ipairs({ -1, 1 }) do
			local targetRow = row + direction
			local targetColumn = column + dc
			if inside(targetRow, targetColumn) then
				local target = board[targetRow][targetColumn]
				if target and colorOf(target) ~= color and target:sub(2, 2) ~= "k" then
					table.insert(moves, { targetRow, targetColumn })
				elseif options and options.enPassant
					and options.enPassant.row == targetRow
					and options.enPassant.column == targetColumn
					and board[row][targetColumn] == (color == "w" and "bp" or "wp") then
					table.insert(moves, { targetRow, targetColumn, true })
				end
			end
		end
	elseif kind == "n" then
		for _, delta in ipairs({
			{ -2, -1 }, { -2, 1 }, { -1, -2 }, { -1, 2 },
			{ 1, -2 }, { 1, 2 }, { 2, -1 }, { 2, 1 },
		}) do
			addMove(row + delta[1], column + delta[2])
		end
	elseif kind == "b" or kind == "r" or kind == "q" then
		local directions = kind == "b" and {
			{ -1, -1 }, { -1, 1 }, { 1, -1 }, { 1, 1 },
		} or kind == "r" and {
			{ -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 },
		} or {
			{ -1, -1 }, { -1, 1 }, { 1, -1 }, { 1, 1 },
			{ -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 },
		}
		for _, direction in ipairs(directions) do
			local targetRow = row + direction[1]
			local targetColumn = column + direction[2]
			while inside(targetRow, targetColumn) do
				local target = board[targetRow][targetColumn]
				if not target then
					table.insert(moves, { targetRow, targetColumn })
				else
					if colorOf(target) ~= color and target:sub(2, 2) ~= "k" then
						table.insert(moves, { targetRow, targetColumn })
					end
					break
				end
				targetRow += direction[1]
				targetColumn += direction[2]
			end
		end
	elseif kind == "k" then
		for dr = -1, 1 do
			for dc = -1, 1 do
				if dr ~= 0 or dc ~= 0 then
					addMove(row + dr, column + dc)
				end
			end
		end
		local rights = options and options.castlingRights
		local homeRow = color == "w" and 8 or 1
		if rights and row == homeRow and column == 5 and not isInCheck(board, color) then
			local opponent = color == "w" and "b" or "w"
			local sides = {
				{
					right = color .. "k",
					rookColumn = 8,
					targetColumn = 7,
					emptyColumns = { 6, 7 },
					safeColumns = { 6, 7 },
				},
				{
					right = color .. "q",
					rookColumn = 1,
					targetColumn = 3,
					emptyColumns = { 2, 3, 4 },
					safeColumns = { 4, 3 },
				},
			}
			for _, side in ipairs(sides) do
				if rights[side.right] and board[homeRow][side.rookColumn] == color .. "r" then
					local clear = true
					for _, emptyColumn in ipairs(side.emptyColumns) do
						if board[homeRow][emptyColumn] then
							clear = false
							break
						end
					end
					if clear then
						for _, safeColumn in ipairs(side.safeColumns) do
							if attacked(board, homeRow, safeColumn, opponent) then
								clear = false
								break
							end
						end
					end
					if clear then
						table.insert(moves, { homeRow, side.targetColumn, "castle" })
					end
				end
			end
		end
	end

	return moves
end

local function applyMove(board, move)
	local result = copyBoard(board)
	local fromRow, fromColumn = move.fromRow, move.fromColumn
	local toRow, toColumn = move.toRow, move.toColumn
	local piece = result[fromRow][fromColumn]
	local captured = result[toRow][toColumn]

	result[fromRow][fromColumn] = nil
	result[toRow][toColumn] = move.promotion or piece

	if piece:sub(2, 2) == "p" and move.enPassant then
		result[fromRow][toColumn] = nil
	end

	if piece:sub(2, 2) == "k" and math.abs(toColumn - fromColumn) == 2 then
		if toColumn == 7 then
			result[fromRow][6] = result[fromRow][8]
			result[fromRow][8] = nil
		else
			result[fromRow][4] = result[fromRow][1]
			result[fromRow][1] = nil
		end
	end

	return result, captured
end

function ChessRules.createInitialBoard()
	local board = {}
	for r = 1, 8 do
		board[r] = {}
		for c = 1, 8 do
			board[r][c] = nil
		end
	end

	local back = { "r", "n", "b", "q", "k", "b", "n", "r" }
	for c = 1, 8 do
		board[1][c] = "b" .. back[c]
		board[2][c] = "bp"
		board[7][c] = "wp"
		board[8][c] = "w" .. back[c]
	end

	return board
end

function ChessRules.getPseudoMoves(board, row, column, options)
	return pseudoMoves(board, row, column, options)
end

function ChessRules.isInCheck(board, color)
	return isInCheck(board, color)
end

function ChessRules.tryMove(board, move, options)
	options = options or {}
	local piece = board[move.fromRow] and board[move.fromRow][move.fromColumn]
	if not piece then
		return nil, "empty"
	end

	local color = piece:sub(1, 1)
	if options.turn ~= color then
		return nil, "wrong turn"
	end

	local promotionRow = color == "w" and 1 or 8
	local promotion = nil
	if piece:sub(2, 2) == "p" and move.toRow == promotionRow then
		local promotionKind = move.promotion or "q"
		if promotionKind ~= "q" and promotionKind ~= "r"
			and promotionKind ~= "b" and promotionKind ~= "n" then
			return nil, "promotion"
		end
		promotion = color .. promotionKind
	elseif move.promotion ~= nil then
		return nil, "promotion"
	end

	local moves = pseudoMoves(board, move.fromRow, move.fromColumn, options)
	local matched = nil
	for _, candidate in ipairs(moves) do
		if candidate[1] == move.toRow and candidate[2] == move.toColumn then
			matched = candidate
			break
		end
	end

	if not matched then
		return nil, "illegal"
	end

	move.enPassant = matched[3] == true
	move.castle = matched[3] == "castle"
	move.promotion = promotion
	local nextBoard = applyMove(board, move)
	if isInCheck(nextBoard, color) then
		return nil, "check"
	end

	local rights = table.clone(options.castlingRights or {})
	local homeRow = color == "w" and 8 or 1
	if piece:sub(2, 2) == "k" then
		rights[color .. "k"] = false
		rights[color .. "q"] = false
	end
	if piece:sub(2, 2) == "r" and move.fromRow == homeRow then
		if move.fromColumn == 1 then
			rights[color .. "q"] = false
		elseif move.fromColumn == 8 then
			rights[color .. "k"] = false
		end
	end
	local captured = board[move.toRow][move.toColumn]
	if captured and captured:sub(2, 2) == "r" then
		local capturedColor = captured:sub(1, 1)
		local capturedHomeRow = capturedColor == "w" and 8 or 1
		if move.toRow == capturedHomeRow then
			if move.toColumn == 1 then
				rights[capturedColor .. "q"] = false
			elseif move.toColumn == 8 then
				rights[capturedColor .. "k"] = false
			end
		end
	end

	local enPassant = nil
	if piece:sub(2, 2) == "p" and math.abs(move.toRow - move.fromRow) == 2 then
		enPassant = {
			row = (move.fromRow + move.toRow) / 2,
			column = move.fromColumn,
		}
	end

	return nextBoard, nil, {
		castlingRights = rights,
		enPassant = enPassant,
		halfmoveClock = (piece:sub(2, 2) == "p" or captured or move.enPassant)
			and 0 or (options.halfmoveClock or 0) + 1,
	}
end

function ChessRules.hasAnyLegalMove(board, color, options)
	options = options or {}
	for r = 1, 8 do
		for c = 1, 8 do
			local piece = board[r][c]
			if piece and piece:sub(1, 1) == color then
				for _, target in ipairs(pseudoMoves(board, r, c, options)) do
					local candidate = {
						fromRow = r,
						fromColumn = c,
						toRow = target[1],
						toColumn = target[2],
						enPassant = target[3] == true,
						castle = target[3] == "castle",
					}
					local kind = piece:sub(2, 2)
					if kind == "p" and (target[1] == 1 or target[1] == 8) then
						candidate.promotion = color .. "q"
					end
					local nextBoard = applyMove(board, candidate)
					if not isInCheck(nextBoard, color) then
						return true
					end
				end
			end
		end
	end
	return false
end

function ChessRules.isInsufficientMaterial(board)
	local minorPieces = 0
	local bishopsOnly = true
	local bishopSquareColor = nil

	for row = 1, 8 do
		for column = 1, 8 do
			local piece = board[row][column]
			if piece and piece:sub(2, 2) ~= "k" then
				local kind = piece:sub(2, 2)
				if kind == "b" then
					minorPieces += 1
					local squareColor = (row + column) % 2
					if bishopSquareColor == nil then
						bishopSquareColor = squareColor
					elseif bishopSquareColor ~= squareColor then
						bishopsOnly = false
					end
				elseif kind == "n" then
					minorPieces += 1
					bishopsOnly = false
				else
					return false
				end
			end
		end
	end

	return minorPieces <= 1 or (bishopsOnly and bishopSquareColor ~= nil)
end

return ChessRules

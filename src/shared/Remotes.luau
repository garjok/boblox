local ReplicatedStorage = game:GetService("ReplicatedStorage")

local folder = ReplicatedStorage:FindFirstChild("ReadyChessGoRemotes")
if not folder then
	folder = Instance.new("Folder")
	folder.Name = "ReadyChessGoRemotes"
	folder.Parent = ReplicatedStorage
end

local names = {
	"JoinQueue",
	"LeaveQueue",
	"Move",
	"MoveResponse",
	"Resign",
	"OfferDraw",
	"RespondDraw",
	"ClaimDraw",
	"RequestState",
	"StateUpdate",
	"LobbyUpdate",
	"QueueUpdate",
	"MatchResult",
	"LoginReward",
	"StartBot",
	"WatchTable",
	"LeaveView",
	"GameNotice",
}

local remotes = {}
for _, name in ipairs(names) do
	local remote = folder:FindFirstChild(name)
	if not remote then
		remote = Instance.new("RemoteEvent")
		remote.Name = name
		remote.Parent = folder
	end
	remotes[name] = remote
end

return remotes

if not game:IsLoaded() then
	game.Loaded:Wait()
end

if getgenv().ROTECTOR then
	return
end

getgenv().ROTECTOR = true

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local Malicious = 0
local Scanned = {}
local ScanData = {}

local Notification = require("@Notification")
local HttpClient = require("@HttpClient")
local Utils = require("@Utils")

local Parent = (gethui and gethui()) or game:GetService("CoreGui")
local Highlights = {}
local HighlightFolder = Utils:New("Folder", {
	Name = Utils:Generate(32),
	Parent = Parent
})

Notification.UI.Parent = Parent
Notification:Create({
	Title = "RoTector",
	Description = string.format("Running on version %s", Version),
	Duration = 10
})

local function CheckUser(Data: number | {number}) 
	local Response = HttpClient:Request(
		typeof(Data) == "number" and "/v1/lookup/roblox/user/" .. tostring(Data) or "/v1/lookup/roblox/user",
		typeof(Data) == "table" and { ids = Data } or nil
	)

	return Response and Response.data or nil
end

local function GetReasons(Data: {[string]: string}, ShowMessage: boolean?)
	local Concat = {}

	for Reason, Info in pairs(Data.reasons) do
		for a,b in pairs(Info or {}) do
			print(a,b)
		end
		table.insert(Concat, string.format("%s%s", Reason, ShowMessage and ": " .. tostring(Info.message) or ""))
	end

	return table.concat(Concat, ShowMessage and "\n" or ", ")
end

local function UpdateCharacter(Player: Player, Character, Data)
	local Highlight = Highlights[Player] or Utils:New("Highlight", {
		OutlineColor = Color3.new(255, 255, 255),
		OutlineTransparency = 0,
		FillTransparency = 0.95,
		FillColor = Color3.new(255, 0, 0),
		Parent = HighlightFolder,
		DepthMode = Enum.HighlightDepthMode.Occluded
	})

	if not Highlights[Player] then
		Highlights[Player] = Highlight
	end

	Highlight.Adornee = Character

	local Humanoid = Character:WaitForChild("Humanoid", 95)
	if Humanoid then
		Humanoid.DisplayName = string.format("%s\n(Flagged for %s)", Player.DisplayName, GetReasons(Data))
		Humanoid.NameDisplayDistance = 100
		Humanoid.HealthDisplayDistance = 100
		Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Subject
	end
end

local function Update(UserId: number, Data)
	local Player = Players:GetPlayerByUserId(UserId)
	local Thumbnail = Players:GetUserThumbnailAsync(UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100) -- Mugshot
	local Name = string.format("%s (@%s)", Player.DisplayName, Player.Name)

	if Data.flagType ~= 0 and Data.reasons then
		Notification:Create({
			Title = Name,
			Description = GetReasons(Data),

			Image = Thumbnail,
			Duration = 20
		})

		ScanData[Player] = Data
		Malicious += 1

		if Player.Character then
			UpdateCharacter(Player, Player.Character, Data)
		end

		Player.CharacterAdded:Connect(function(Character)
			UpdateCharacter(Player, Character, Data)
		end)
	end

	table.insert(Scanned, UserId)
end

local function GetIDs()
	local IDs = {}

	for _, Player in pairs(Players:GetPlayers()) do
		if table.find(Scanned, Player.UserId) then
			continue
		end

		if Player ~= LocalPlayer then
			table.insert(IDs, Player.UserId)
		end
	end

	return IDs
end

for UserId, Data in pairs(CheckUser(GetIDs())) do
	pcall(Update, UserId, Data)
end

Notification:Create({
	Title = "Scanned",
	Description = string.format("Scan completed, click on any flagged player to review their activity history. (%s/%d flagged)", Malicious, #Scanned),
	Duration = 10
})

Mouse.Button1Down:Connect(function()
	local Target = Mouse.Target

	if not Target then
		return
	end

	local Player = Players:GetPlayerFromCharacter(Target:FindFirstAncestorOfClass("Model"))
	local Data = Player and ScanData[Player]

	if Data then
		Notification:Create({
			Title = string.format("%s (@%s)", Player.DisplayName, Player.Name),
			Description = GetReasons(Data, true),

			Image = Players:GetUserThumbnailAsync(Player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100),
			Duration = 20
		})
	end
end)

Players.PlayerAdded:Connect(function(Player: Player)
	local Result = CheckUser(Player.UserId)

	if Result then
		Update(Player.UserId, Result)
	end
end)

Players.PlayerRemoving:Connect(function(Player: Player)
	if ScanData[Player.UserId] then
		ScanData[Player.UserId] = nil
	end

	if Highlights[Player] then
		Highlights[Player]:Destroy()
	end
end)
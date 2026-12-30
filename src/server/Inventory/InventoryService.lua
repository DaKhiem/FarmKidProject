--!strict
-- ServerScriptService/Inventory/InventoryService (ModuleScript)
-- Authoritative inventory & equipment state. Only the server mutates slots/equipment.
-- Client sends requests via RemoteEvents; every request is validated here.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharacterConfig = require(ReplicatedStorage.GameConfig.CharacterConfig)
local InventoryConfig = require(ReplicatedStorage.GameConfig.InventoryConfig)
local ItemConfig = require(ReplicatedStorage.GameConfig.ItemConfig)
local Remotes = require(ReplicatedStorage:WaitForChild("InventoryRemotesConfig"):WaitForChild("InventoryRemotes"))
local PlayerDataStore = require(game:GetService("ServerScriptService").Server.PlayerData.PlayerDataStore)
local CharacterState = require(ReplicatedStorage.Simulation.CharacterState)

local A = CharacterConfig.Attributes
local SLOT_COUNT = InventoryConfig.SlotCount

local InventoryService = {}
local profiles: { [number]: PlayerProfileLike } = {}

type PlayerProfileLike = {
	Version: number,
	Slots: { [number]: string? },
	EquippedSlot: number?,
	EquippedItemId: string?,
	Level: number,
}

local function getOrCreateRemotes(): Folder
	local folder = ReplicatedStorage:FindFirstChild("InventoryRemotes")
	if folder == nil then
		folder = Instance.new("Folder")
		folder.Name = "InventoryRemotes"
		folder.Parent = ReplicatedStorage
	end
	for _, name in pairs(Remotes) do
		if folder:FindFirstChild(name) == nil then
			local event = Instance.new("RemoteEvent")
			event.Name = name
			event.Parent = folder
		end
	end
	return folder
end

local function newProfile(): PlayerProfileLike
	local profile: PlayerProfileLike = {
		Version = 1,
		Slots = {},
		EquippedSlot = nil,
		EquippedItemId = nil,
		Level = CharacterConfig.BaseLevel,
	}
	for _, starter in InventoryConfig.StarterItems do
		if starter.Slot >= 1 and starter.Slot <= SLOT_COUNT and ItemConfig.Get(starter.ItemId) ~= nil then
			profile.Slots[starter.Slot] = starter.ItemId
		end
	end
	return profile
end

local function validateProfile(raw: any): PlayerProfileLike?
	if typeof(raw) ~= "table" then return nil end
	if typeof(raw.Slots) ~= "table" then return nil end
	local profile = newProfile()
	-- Reset to starter defaults first so invalid/legacy data cannot leave items missing.
	profile.Version = 1
	profile.Level = CharacterConfig.BaseLevel
	local seen: { [string]: boolean } = {}
	for slot = 1, SLOT_COUNT do
		local itemId = raw.Slots[slot]
		if typeof(itemId) == "string" and ItemConfig.Get(itemId) ~= nil and not seen[itemId] then
			profile.Slots[slot] = nil
			profile.Slots[slot] = itemId
			seen[itemId] = true
		else
			profile.Slots[slot] = nil
		end
	end
	-- Ensure starter grant (first-time or corrupted profile)
	for _, starter in InventoryConfig.StarterItems do
		if not seen[starter.ItemId] then
			profile.Slots[starter.Slot] = starter.ItemId
			seen[starter.ItemId] = true
		end
	end
	-- Validate equipped slot against slots
	if typeof(raw.EquippedSlot) == "number" then
		local slot = math.floor(raw.EquippedSlot)
		local itemId = profile.Slots[slot]
		if itemId ~= nil then
			profile.EquippedSlot = slot
			profile.EquippedItemId = itemId
		end
	end
	return profile
end

local function snapshot(profile: PlayerProfileLike): { [string]: any }
	local slots = {}
	for i = 1, SLOT_COUNT do
		slots[i] = profile.Slots[i]
	end
	return {
		SlotCount = SLOT_COUNT,
		Slots = slots,
		EquippedSlot = profile.EquippedSlot,
		EquippedItemId = profile.EquippedItemId,
		Level = profile.Level,
	}
end

local function syncCharacterAttributes(player: Player, profile: PlayerProfileLike)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root == nil then return end
	local item = profile.EquippedItemId and ItemConfig.Get(profile.EquippedItemId)
	root:SetAttribute(A.WeaponType, item ~= nil and item.WeaponKind or "None")
end

local function broadcast(player: Player, profile: PlayerProfileLike)
	local folder = getOrCreateRemotes()
	folder[Remotes.State]:FireClient(player, snapshot(profile))
	syncCharacterAttributes(player, profile)
end

local function notify(player: Player, ok: boolean, reason: string)
	getOrCreateRemotes()[Remotes.Result]:FireClient(player, ok, reason)
end

local function save(player: Player)
	local profile = profiles[player.UserId]
	if profile ~= nil then
		PlayerDataStore.Save(player.UserId, profile)
	end
end

local function loadPlayer(player: Player)
	local raw = PlayerDataStore.Load(player.UserId)
	local profile = validateProfile(raw) or newProfile()
	profiles[player.UserId] = profile
	broadcast(player, profile)
end

local function equip(player: Player, slot: number)
	local profile = profiles[player.UserId]
	if profile == nil then
		notify(player, false, "Inventory not ready")
		return
	end
	if typeof(slot) ~= "number" or slot ~= math.floor(slot) or slot < 1 or slot > SLOT_COUNT then
		notify(player, false, "Invalid slot")
		return
	end
	local itemId = profile.Slots[slot]
	local item = itemId and ItemConfig.Get(itemId)
	if item == nil then
		notify(player, false, "Slot is empty")
		return
	end
	-- Single equipped weapon: replace previous slot in one atomic assignment.
	profile.EquippedSlot = slot
	profile.EquippedItemId = itemId
	broadcast(player, profile)
	save(player)
	notify(player, true, "Equipped " .. item.DisplayName)
end

local function unequip(player: Player)
	local profile = profiles[player.UserId]
	if profile == nil then
		notify(player, false, "Inventory not ready")
		return
	end
	if profile.EquippedSlot == nil then
		notify(player, false, "Nothing equipped")
		return
	end
	profile.EquippedSlot = nil
	profile.EquippedItemId = nil
	broadcast(player, profile)
	save(player)
	notify(player, true, "Unequipped")
end

function InventoryService.Start()
	local folder = getOrCreateRemotes()

	Players.PlayerRemoving:Connect(function(player)
		save(player)
		profiles[player.UserId] = nil
	end)

	game:BindToClose(function()
		for _, player in Players:GetPlayers() do
			save(player)
		end
	end)

	-- Player.Presence: start gameplay once the client has loaded.
	local function onPresence(player: Player)
		if player.Presence == Enum.PlayerPresence.Connected then
			loadPlayer(player)
		end
	end

	Players.PlayerAdded:Connect(function(player)
		onPresence(player)
		player:GetPropertyChangedSignal("Presence"):Connect(function()
			onPresence(player)
		end)
		player.CharacterAdded:Connect(function()
			local profile = profiles[player.UserId]
			if profile ~= nil then
				broadcast(player, profile)
			end
		end)
	end)

	for _, player in Players:GetPlayers() do
		onPresence(player)
	end

	folder[Remotes.GetState].OnServerEvent:Connect(function(player)
		local profile = profiles[player.UserId]
		if profile ~= nil then
			broadcast(player, profile)
		end
	end)
	folder[Remotes.Equip].OnServerEvent:Connect(equip)
	folder[Remotes.Unequip].OnServerEvent:Connect(unequip)
end

return InventoryService

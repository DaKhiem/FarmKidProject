--!strict
-- ServerScriptService/PlayerData/PlayerDataStore (ModuleScript)
-- DataStoreService persistence layer. Key = "player_" .. UserId (RTBF-safe).
-- Uses UpdateAsync and pcall. Studio playtests without API services fall back
-- to an in-memory cache so gameplay can still be tested.

local DataStoreService = game:GetService("DataStoreService")
local InventoryConfig = require(game:GetService("ReplicatedStorage").GameConfig.InventoryConfig)

local okStore, storeOrErr = pcall(function()
	return DataStoreService:GetDataStore(InventoryConfig.DataStoreName)
end)
local store = if okStore then storeOrErr else nil
if not okStore then
	warn("[PlayerDataStore] DataStore unavailable (unpublished place):", tostring(storeOrErr))
end

local PlayerDataStore = {}
local memoryCache: { [number]: any } = {}
local disabled = store == nil

export type PlayerProfile = {
	Version: number,
	Slots: { [number]: string? }, -- slot index -> ItemId
	EquippedSlot: number?,
	EquippedItemId: string?,
	Level: number,
}

local function keyFor(userId: number): string
	return InventoryConfig.DataStoreKeyPrefix .. tostring(userId)
end

function PlayerDataStore.Load(userId: number): PlayerProfile?
	if disabled then
		return memoryCache[userId]
	end
	local ok, result = pcall(function()
		return store:GetAsync(keyFor(userId))
	end)
	if not ok then
		warn("[PlayerDataStore] GetAsync failed for", userId, tostring(result))
		disabled = true
		return memoryCache[userId]
	end
	if typeof(result) == "table" then
		memoryCache[userId] = result
		return result :: PlayerProfile
	end
	return nil
end

function PlayerDataStore.Save(userId: number, profile: PlayerProfile): boolean
	memoryCache[userId] = profile
	if disabled then
		return false
	end
	local ok, err = pcall(function()
		store:UpdateAsync(keyFor(userId), function(_old)
			return profile
		end)
	end)
	if not ok then
		warn("[PlayerDataStore] UpdateAsync failed for", userId, tostring(err))
		disabled = true
		return false
	end
	return true
end

return PlayerDataStore

--!strict
-- ReplicatedStorage/GameConfig/InventoryConfig (ModuleScript)
-- Shared inventory rules and starter grant definition.

local InventoryConfig = {
	SlotCount = 25,
	DataStoreName = "FarmKid_PlayerData_v1",
	DataStoreKeyPrefix = "player_", -- full key = prefix .. tostring(userId) (RTBF-safe)
	AutoSaveInterval = 60,
	StarterItems = {
		{ ItemId = "StarterSword", Slot = 1 },
		{ ItemId = "StarterBow", Slot = 2 },
		{ ItemId = "StarterStaff", Slot = 3 },
	},
	-- UI-only skill slot preview; Phase 9 will bind SkillConfig here.
	SkillSlots = {
		{ Name = "Basic Attack", Unlocked = false },
		{ Name = "Locked", Unlocked = false },
		{ Name = "Locked", Unlocked = false },
		{ Name = "Locked", Unlocked = false },
		{ Name = "Locked", Unlocked = false },
		{ Name = "Locked", Unlocked = false },
		{ Name = "Locked", Unlocked = false },
		{ Name = "Locked", Unlocked = false },
		{ Name = "Locked", Unlocked = false },
		{ Name = "Locked", Unlocked = false },
	},
}

return InventoryConfig

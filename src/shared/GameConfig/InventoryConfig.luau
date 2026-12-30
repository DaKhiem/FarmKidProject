--!strict
-- ReplicatedStorage/GameConfig/InventoryConfig (ModuleScript)
-- UI-only placeholder definitions for Phase 2.
-- Phase 3 will replace these with the authoritative server ItemConfig / Inventory state.

local InventoryConfig = {
	Slots = 25,
	-- Slot -> item id (nil = empty). Visual placeholder only.
	PreviewItems = {
		[1] = "Starter Sword",
		[2] = "Starter Bow",
		[3] = "Starter Staff",
	},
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

--!strict
-- ReplicatedStorage/GameConfig/CharacterConfig (ModuleScript)
-- Phase 1: Character tuning constants. No gameplay state lives here.

local CharacterConfig = {
	-- R15 default avatar stats (Phase 2+ will override from persisted profile)
	BaseWalkSpeed = 16,
	BaseJumpPower = 50,
	BaseMaxHealth = 100,
	BaseMaxMana = 50,
	BaseLevel = 1,

	-- Simulation frequency for BindToSimulation (30 or 60 Hz)
	SimulationHz = 60,

	-- Attribute names (kept <= 50 chars, created once on the root in a fixed type)
	Attributes = {
		MoveState = "CharMoveState", -- "Idle" | "Walk" | "Run" | "Jump"
		WeaponType = "EquippedWeaponType", -- "None" | "Sword" | "Bow" | "Staff"
		Health = "Health",
		MaxHealth = "MaxHealth",
		Mana = "Mana",
		MaxMana = "MaxMana",
		Level = "Level",
		RunWasHeld = "RunWasHeld",
		GroundedWas = "GroundedWas",
	},
}

return CharacterConfig

--!strict
-- ReplicatedStorage/GameConfig/SkillConfig (ModuleScript)
-- Extensible skill registry. Phase 1: no skills active; Basic Attack unlocked in Phase 5-9.

export type SkillDefinition = {
	Id: string,
	DisplayName: string,
	Description: string,
	UnlockedByDefault: boolean,
	WeaponKinds: { string },
	Cooldown: number,
	Slot: number, -- 1-based index in the Skills tab
}

local SkillConfig: { [string]: SkillDefinition } = {
	BasicAttack = {
		Id = "BasicAttack",
		DisplayName = "Basic Attack",
		Description = "Left click to attack with the equipped weapon.",
		UnlockedByDefault = false, -- enabled when Combat/Skills phases land
		WeaponKinds = { "Sword", "Bow", "Staff" },
		Cooldown = 0.5,
		Slot = 1,
	},
}

return SkillConfig

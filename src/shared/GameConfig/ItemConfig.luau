--!strict
-- ReplicatedStorage/GameConfig/ItemConfig (ModuleScript)
-- Authoritative item definitions. Separated from inventory/combat logic.
-- ModelPlaceholder / IconPlaceholder are explicit placeholders (empty = not yet authored).

export type WeaponKind = "None" | "Sword" | "Bow" | "Staff"

export type ItemDefinition = {
	Id: string,
	DisplayName: string,
	Description: string,
	Category: "Weapon",
	WeaponKind: WeaponKind,
	IconPlaceholder: string, -- replace with real rbxassetid:// icon
	ModelPlaceholder: string, -- replace with real model asset / path
	Damage: number,
	Range: number,
	AttackCooldown: number,
}

local ItemConfig: { [string]: ItemDefinition } = {
	StarterSword = {
		Id = "StarterSword",
		DisplayName = "Starter Sword",
		Description = "A balanced low-poly iron sword for close combat.",
		Category = "Weapon",
		WeaponKind = "Sword",
		IconPlaceholder = "", -- PLACEHOLDER: replace with sword icon asset id
		ModelPlaceholder = "", -- PLACEHOLDER: replace with sword model (Phase 5)
		Damage = 12,
		Range = 6,
		AttackCooldown = 0.55,
	},
	StarterBow = {
		Id = "StarterBow",
		DisplayName = "Starter Bow",
		Description = "A light wooden bow that fires arrow projectiles.",
		Category = "Weapon",
		WeaponKind = "Bow",
		IconPlaceholder = "", -- PLACEHOLDER: replace with bow icon asset id
		ModelPlaceholder = "", -- PLACEHOLDER: replace with bow model (Phase 6)
		Damage = 10,
		Range = 60,
		AttackCooldown = 0.75,
	},
	StarterStaff = {
		Id = "StarterStaff",
		DisplayName = "Starter Staff",
		Description = "An apprentice staff channelling arcane magic bolts.",
		Category = "Weapon",
		WeaponKind = "Staff",
		IconPlaceholder = "", -- PLACEHOLDER: replace with staff icon asset id
		ModelPlaceholder = "", -- PLACEHOLDER: replace with staff model (Phase 7)
		Damage = 14,
		Range = 50,
		AttackCooldown = 0.9,
	},
}

function ItemConfig.Get(itemId: string): ItemDefinition?
	return ItemConfig[itemId]
end

return ItemConfig

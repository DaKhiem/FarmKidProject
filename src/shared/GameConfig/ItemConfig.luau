--!strict
-- ReplicatedStorage/GameConfig/ItemConfig (ModuleScript)
-- Item/Weapon data definitions separated from business logic.
-- Phase 1 creates no weapons yet; Phase 4/5 will populate starter items.

export type WeaponKind = "None" | "Sword" | "Bow" | "Staff"

export type ItemDefinition = {
	Id: string,
	DisplayName: string,
	Description: string,
	Category: "Weapon" | "Consumable" | "Material",
	WeaponKind: WeaponKind?,
	IconPlaceholder: string, -- replace with real icon rbxassetid:// or Image asset
	ModelPlaceholder: string, -- replace with real model asset or model path
	Stats: { [string]: number },
}

local ItemConfig: { [string]: ItemDefinition } = {}

-- Starter items will be registered here in Phase 4 (Inventory Logic / Equipment System):
--   StarterSword, StarterBow, StarterStaff
-- Each entry will point to its own model/icon placeholder and animation set in AnimationConfig.

return ItemConfig

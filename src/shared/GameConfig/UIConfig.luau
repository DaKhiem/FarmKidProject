--!strict
-- ReplicatedStorage/GameConfig/UIConfig (ModuleScript)
-- Layout and visual constants for the left-side Inventory UI.
-- Inspired by the provided 2D RPG inventory reference, using original styling.

local UIConfig = {
	Panel = {
		Width = 320,
		HeightOffset = 24, -- UDim2 offset from full screen height
		LeftOffset = 12,
		BackgroundColor = Color3.fromRGB(28, 26, 36),
		BorderColor = Color3.fromRGB(92, 74, 48),
		HeaderColor = Color3.fromRGB(46, 38, 52),
		AccentColor = Color3.fromRGB(225, 178, 92),
		TextColor = Color3.fromRGB(244, 236, 218),
		MutedTextColor = Color3.fromRGB(155, 145, 132),
		SlotBackgroundColor = Color3.fromRGB(48, 44, 56),
		SlotBorderColor = Color3.fromRGB(104, 90, 74),
		SlotSelectedColor = Color3.fromRGB(225, 178, 92),
		LockedColor = Color3.fromRGB(70, 66, 74),
	},
	Inventory = {
		SlotCount = 25,
		Columns = 5,
		SlotSize = 52,
		SlotSpacing = 6,
	},
	Skills = {
		SlotCount = 10,
		Columns = 5,
		SlotSize = 52,
		SlotSpacing = 6,
	},
	Stats = {
		RowHeight = 30,
	},
}

return UIConfig

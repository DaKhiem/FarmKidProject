--!strict
-- StarterPlayerScripts/Client/InventoryUI/init.lua (ModuleScript)
-- Left-side RPG Inventory UI (Phase 2: layout + tab switching + details panel only).
-- Not yet connected to real server inventory / equip logic (Phase 3 & 4).

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UIConfig = require(ReplicatedStorage.GameConfig.UIConfig)
local InventoryConfig = require(ReplicatedStorage.GameConfig.InventoryConfig)
local CharacterConfig = require(ReplicatedStorage.GameConfig.CharacterConfig)
local Builders = require(script.Parent:FindFirstChild("Builders") or script.Parent.Parent:FindFirstChild("Builders") or script.Parent.Parent.Client.InventoryUI.Builders)

local P = UIConfig.Panel
local A = CharacterConfig.Attributes

local InventoryUI = {}
InventoryUI.__index = InventoryUI

export type TabName = "Inventory" | "Skills" | "Stats"

local function makeCorner(parent: GuiObject, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end

function InventoryUI.new(playerGui: PlayerGui): typeof(setmetatable({} :: {
	root: ScreenGui,
	panel: Frame,
	tabs: { [string]: Frame },
	activeTab: TabName,
	visible: boolean,
	selectedSlot: number?,
	connections: { RBXScriptConnection },
}, InventoryUI))
	local self = setmetatable({
		root = nil :: any,
		panel = nil :: any,
		tabs = {},
		activeTab = "Inventory",
		visible = false,
		selectedSlot = nil,
		connections = {},
	}, InventoryUI)

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "InventoryUI"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.Parent = playerGui
	self.root = screenGui

	local panel = Builders.frame("Panel", screenGui)
	panel.Size = UDim2.new(0, P.Width, 1, -P.HeightOffset)
	panel.Position = UDim2.new(0, P.LeftOffset, 0, P.HeightOffset / 2)
	panel.Visible = false
	makeCorner(panel, 6)
	self.panel = panel

	self:BuildHeader()
	self:BuildCharacterInfo()
	self:BuildTabBar()
	self:BuildInventoryTab()
	self:BuildSkillsTab()
	self:BuildStatsTab()
	self:BuildDetailsPanel()

	self:SelectTab("Inventory")
	self:BindInput()

	return self
end

function InventoryUI:BuildHeader()
	local header = Builders.frame("Header", self.panel)
	header.Size = UDim2.new(1, -8, 0, 34)
	header.Position = UDim2.fromOffset(4, 4)
	header.BackgroundColor3 = P.HeaderColor
	makeCorner(header, 4)

	local title = Builders.textLabel("Title", "INVENTORY", header)
	title.Size = UDim2.new(1, -36, 1, 0)
	title.Position = UDim2.fromOffset(8, 0)
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextColor3 = P.AccentColor

	local close = Builders.textButton("CloseButton", "X", header)
	close.Size = UDim2.fromOffset(26, 26)
	close.Position = UDim2.new(1, -30, 0.5, -13)
	close.TextColor3 = P.MutedTextColor
	close.MouseButton1Click:Connect(function()
		self:SetVisible(false)
	end)
end

function InventoryUI:BuildCharacterInfo()
	local info = Builders.frame("CharacterInfo", self.panel)
	info.Name = "CharacterInfo"
	info.Size = UDim2.new(1, -8, 0, 116)
	info.Position = UDim2.fromOffset(4, 44)
	info.BackgroundTransparency = 1
	info.BorderSizePixel = 0

	local name = Builders.textLabel("PlayerName", "Adventurer", info)
	name.Size = UDim2.new(1, -12, 0, 22)
	name.Position = UDim2.fromOffset(6, 2)
	name.TextXAlignment = Enum.TextXAlignment.Left
	name.TextColor3 = P.AccentColor

	local level = Builders.textLabel("Level", "Level 1", info)
	level.Size = UDim2.new(0, 90, 0, 20)
	level.Position = UDim2.fromOffset(6, 24)
	level.TextXAlignment = Enum.TextXAlignment.Left
	level.TextSize = 12

	local hpLabel = Builders.textLabel("HPLabel", "HP", info)
	hpLabel.Size = UDim2.new(0, 36, 0, 18)
	hpLabel.Position = UDim2.fromOffset(6, 48)
	hpLabel.TextXAlignment = Enum.TextXAlignment.Left
	hpLabel.TextSize = 12
	hpLabel.TextColor3 = Color3.fromRGB(235, 110, 110)

	local hpBarHolder = Builders.bar("HPBar", Color3.fromRGB(210, 66, 66), info)
	hpBarHolder.Size = UDim2.new(1, -96, 0, 14)
	hpBarHolder.Position = UDim2.fromOffset(48, 50)

	local hpText = Builders.textLabel("HPText", "100 / 100", hpBarHolder)
	hpText.Size = UDim2.fromScale(1, 1)
	hpText.TextSize = 10

	local manaLabel = Builders.textLabel("ManaLabel", "MP", info)
	manaLabel.Size = UDim2.new(0, 36, 0, 18)
	manaLabel.Position = UDim2.fromOffset(6, 68)
	manaLabel.TextXAlignment = Enum.TextXAlignment.Left
	manaLabel.TextSize = 12
	manaLabel.TextColor3 = Color3.fromRGB(110, 170, 240)

	local manaBarHolder = Builders.bar("ManaBar", Color3.fromRGB(62, 120, 210), info)
	manaBarHolder.Size = UDim2.new(1, -96, 0, 14)
	manaBarHolder.Position = UDim2.fromOffset(48, 70)

	local manaText = Builders.textLabel("ManaText", "50 / 50", manaBarHolder)
	manaText.Size = UDim2.fromScale(1, 1)
	manaText.TextSize = 10

	local statsSummary = Builders.textLabel("StatsSummary", "ATK 10   DEF 5   SPD 16", info)
	statsSummary.Size = UDim2.new(1, -12, 0, 18)
	statsSummary.Position = UDim2.fromOffset(6, 92)
	statsSummary.TextXAlignment = Enum.TextXAlignment.Left
	statsSummary.TextSize = 11
	statsSummary.TextColor3 = P.MutedTextColor
end

function InventoryUI:BuildTabBar()
	local bar = Builders.frame("TabBar", self.panel)
	bar.Size = UDim2.new(1, -8, 0, 32)
	bar.Position = UDim2.fromOffset(4, 166)
	bar.BackgroundTransparency = 1
	bar.BorderSizePixel = 0

	local names: { TabName } = { "Inventory", "Skills", "Stats" }
	for i, name in names do
		local btn = Builders.textButton("Tab_" .. name, name, bar)
		btn.Size = UDim2.new(1 / 3, -4, 1, 0)
		btn.Position = UDim2.new((i - 1) / 3, 2, 0, 0)
		btn.MouseButton1Click:Connect(function()
			self:SelectTab(name)
		end)
		self.tabs[name] = Builders.frame("Content_" .. name, self.panel)
		self.tabs[name].Size = UDim2.new(1, -8, 1, -276)
		self.tabs[name].Position = UDim2.fromOffset(4, 204)
		self.tabs[name].BackgroundTransparency = 1
		self.tabs[name].BorderSizePixel = 0
		self.tabs[name].Visible = false
	end
end

function InventoryUI:BuildInventoryTab()
	local content = self.tabs.Inventory
	local cfg = UIConfig.Inventory
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.fromOffset(cfg.SlotSize, cfg.SlotSize)
	grid.CellPadding = UDim2.fromOffset(cfg.SlotSpacing, cfg.SlotSpacing)
	grid.FillDirection = Enum.FillDirection.Horizontal
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.HorizontalAlignment = Enum.HorizontalAlignment.Center
	grid.VerticalAlignment = Enum.VerticalAlignment.Top
	grid.Parent = content

	for i = 1, cfg.SlotCount do
		local slot = Instance.new("TextButton")
		slot.Name = "Slot_" .. i
		slot.LayoutOrder = i
		slot.BackgroundColor3 = P.SlotBackgroundColor
		slot.BorderColor3 = P.SlotBorderColor
		slot.BorderSizePixel = 2
		slot.TextColor3 = P.TextColor
		slot.TextSize = 11
		slot.Font = Enum.Font.GothamSemibold
		slot.TextWrapped = true
		slot.AutoButtonColor = true
		local itemName = InventoryConfig.PreviewItems[i]
		slot.Text = itemName or ""
		makeCorner(slot, 4)
		slot.Parent = content

		slot.MouseButton1Click:Connect(function()
			self:SelectSlot(i, itemName)
		end)
	end
end

function InventoryUI:BuildSkillsTab()
	local content = self.tabs.Skills
	local cfg = UIConfig.Skills
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.fromOffset(cfg.SlotSize, cfg.SlotSize)
	grid.CellPadding = UDim2.fromOffset(cfg.SlotSpacing, cfg.SlotSpacing)
	grid.FillDirection = Enum.FillDirection.Horizontal
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.HorizontalAlignment = Enum.HorizontalAlignment.Center
	grid.VerticalAlignment = Enum.VerticalAlignment.Top
	grid.Parent = content

	for i, skill in InventoryConfig.SkillSlots do
		local slot = Instance.new("TextButton")
		slot.Name = "Skill_" .. i
		slot.LayoutOrder = i
		slot.BackgroundColor3 = if skill.Unlocked then P.SlotBackgroundColor else P.LockedColor
		slot.BorderColor3 = P.SlotBorderColor
		slot.BorderSizePixel = 2
		slot.TextColor3 = if skill.Unlocked then P.TextColor else P.MutedTextColor
		slot.TextSize = 11
		slot.Font = Enum.Font.GothamSemibold
		slot.TextWrapped = true
		slot.Text = if skill.Unlocked then skill.Name else "LOCKED"
		makeCorner(slot, 4)
		slot.Parent = content
	end
end

function InventoryUI:BuildStatsTab()
	local content = self.tabs.Stats
	local rows = {
		{ Label = "Level", Value = tostring(CharacterConfig.BaseLevel) },
		{ Label = "HP", Value = "100 / 100" },
		{ Label = "Mana", Value = "50 / 50" },
		{ Label = "ATK", Value = "10" },
		{ Label = "DEF", Value = "5" },
		{ Label = "SPD", Value = tostring(CharacterConfig.BaseWalkSpeed) },
		{ Label = "Equipped", Value = "None" },
	}
	for i, row in rows do
		local y = (i - 1) * UIConfig.Stats.RowHeight
		local label = Builders.textLabel("Label_" .. row.Label, row.Label, content)
		label.Size = UDim2.new(0.45, -8, 0, 24)
		label.Position = UDim2.fromOffset(8, y)
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextColor3 = P.MutedTextColor

		local value = Builders.textLabel("Value_" .. row.Label, row.Value, content)
		value.Size = UDim2.new(0.55, -8, 0, 24)
		value.Position = UDim2.new(0.45, 0, 0, y)
		value.TextXAlignment = Enum.TextXAlignment.Right
	end
end

function InventoryUI:BuildDetailsPanel()
	local details = Builders.frame("Details", self.panel)
	details.Size = UDim2.new(1, -8, 0, 66)
	details.Position = UDim2.new(0, 4, 1, -70)
	details.BackgroundColor3 = P.HeaderColor
	makeCorner(details, 4)

	local title = Builders.textLabel("DetailTitle", "Select an item", details)
	title.Name = "DetailTitle"
	title.Size = UDim2.new(1, -12, 0, 20)
	title.Position = UDim2.fromOffset(6, 4)
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextColor3 = P.AccentColor

	local desc = Builders.textLabel("DetailDesc", "Click a slot to view details.", details)
	desc.Size = UDim2.new(1, -12, 0, 18)
	desc.Position = UDim2.fromOffset(6, 24)
	desc.TextXAlignment = Enum.TextXAlignment.Left
	desc.TextSize = 11
	desc.TextColor3 = P.MutedTextColor

	local equipBtn = Builders.textButton("EquipButton", "Equip", details)
	equipBtn.Size = UDim2.fromOffset(76, 22)
	equipBtn.Position = UDim2.new(1, -82, 0, 40)
	equipBtn.Visible = false
	local unequipBtn = Builders.textButton("UnequipButton", "Unequip", details)
	unequipBtn.Size = UDim2.fromOffset(76, 22)
	unequipBtn.Position = UDim2.new(1, -164, 0, 40)
	unequipBtn.Visible = false
end

function InventoryUI:SelectSlot(slotIndex: number, itemName: string?)
	if self.selectedSlot ~= nil then
		local prev = self.tabs.Inventory:FindFirstChild("Slot_" .. self.selectedSlot)
		if prev then prev.BorderColor3 = P.SlotBorderColor end
	end
	self.selectedSlot = slotIndex
	local current = self.tabs.Inventory:FindFirstChild("Slot_" .. slotIndex)
	if current then current.BorderColor3 = P.SlotSelectedColor end

	local details = self.panel.Details
	if itemName == nil then
		details.DetailTitle.Text = "Empty Slot"
		details.DetailDesc.Text = "This slot contains no item."
		details.EquipButton.Visible = false
		details.UnequipButton.Visible = false
		return
	end
	details.DetailTitle.Text = itemName
	details.DetailDesc.Text = "Preview item (Phase 3 connects real data)."
	details.EquipButton.Visible = true
	details.UnequipButton.Visible = true
end

function InventoryUI:SelectTab(tab: TabName)
	self.activeTab = tab
	for name, content in self.tabs do
		content.Visible = name == tab
		local button = self.panel.TabBar:FindFirstChild("Tab_" .. name)
		if button then
			button.BackgroundColor3 = if name == tab then P.AccentColor else P.HeaderColor
			button.TextColor3 = if name == tab then Color3.fromRGB(28, 26, 36) else P.TextColor
		end
	end
end

function InventoryUI:SetVisible(visible: boolean)
	self.visible = visible
	self.panel.Visible = visible
end

function InventoryUI:Toggle()
	self:SetVisible(not self.visible)
end

function InventoryUI:BindInput()
	table.insert(self.connections, UserInputService.InputBegan:Connect(function(input, processed)
		if processed then return end
		if input.KeyCode == Enum.KeyCode.B then
			self:Toggle()
		end
	end))
end

function InventoryUI:Destroy()
	for _, connection in self.connections do
		connection:Disconnect()
	end
	table.clear(self.connections)
	self.root:Destroy()
end

return InventoryUI

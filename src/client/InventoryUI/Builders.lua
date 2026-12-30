--!strict
-- StarterPlayerScripts/Client/InventoryUI/Builders.lua (ModuleScript)
-- Small pure helpers for creating UI instances with a consistent fantasy look.

local UIConfig = require(game:GetService("ReplicatedStorage").GameConfig.UIConfig)
local P = UIConfig.Panel

local Builders = {}

function Builders.frame(name: string, parent: Instance): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundColor3 = P.BackgroundColor
	frame.BorderColor3 = P.BorderColor
	frame.BorderSizePixel = 2
	frame.Parent = parent
	return frame
end

function Builders.textLabel(name: string, text: string, parent: Instance): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.Text = text
	label.Font = Enum.Font.GothamSemibold
	label.TextSize = 14
	label.TextColor3 = P.TextColor
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.Parent = parent
	return label
end

function Builders.textButton(name: string, text: string, parent: Instance): TextButton
	local button = Instance.new("TextButton")
	button.Name = name
	button.Text = text
	button.Font = Enum.Font.GothamBold
	button.TextSize = 14
	button.TextColor3 = P.TextColor
	button.BackgroundColor3 = P.HeaderColor
	button.BorderColor3 = P.BorderColor
	button.BorderSizePixel = 1
	button.AutoButtonColor = true
	button.Parent = parent
	return button
end

function Builders.bar(name: string, color: Color3, parent: Instance): Frame
	local holder = Instance.new("Frame")
	holder.Name = name .. "Holder"
	holder.BackgroundColor3 = Color3.fromRGB(20, 18, 24)
	holder.BorderColor3 = P.BorderColor
	holder.BorderSizePixel = 1
	holder.Parent = parent

	local fill = Instance.new("Frame")
	fill.Name = name .. "Fill"
	fill.BackgroundColor3 = color
	fill.BorderSizePixel = 0
	fill.Size = UDim2.fromScale(1, 1)
	fill.Parent = holder

	return holder
end

function Builders.corner(radius: number, parent: Instance): UICorner
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
	return corner
end

return Builders

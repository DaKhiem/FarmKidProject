--!strict
-- StarterPlayerScripts/Client/InventoryUI/InventoryController.lua (ModuleScript)
-- Client-side mirror of the authoritative server inventory snapshot.
-- Sends equip/unequip requests; never mutates the real inventory locally.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ItemConfig = require(ReplicatedStorage.GameConfig.ItemConfig)
local Remotes = require(ReplicatedStorage:WaitForChild("InventoryRemotesConfig"):WaitForChild("InventoryRemotes"))

local InventoryController = {}
InventoryController.__index = InventoryController

export type Snapshot = {
	SlotCount: number,
	Slots: { [number]: string? },
	EquippedSlot: number?,
	EquippedItemId: string?,
	Level: number,
}

local function getFolder(): Folder?
	return ReplicatedStorage:FindFirstChild("InventoryRemotes")
end

function InventoryController.new(onUpdate: (Snapshot) -> (), onResult: (boolean, string) -> ())
	local self = setmetatable({
		snapshot = nil :: Snapshot?,
		onUpdate = onUpdate,
		onResult = onResult,
		connections = {} :: { RBXScriptConnection },
	}, InventoryController)

	local function bind()
		local folder = getFolder()
		if folder == nil then return false end
		table.insert(self.connections, folder[Remotes.State].OnClientEvent:Connect(function(state)
			self.snapshot = state
			self.onUpdate(state)
		end))
		table.insert(self.connections, folder[Remotes.Result].OnClientEvent:Connect(function(ok, reason)
			self.onResult(ok, reason)
		end))
		folder[Remotes.GetState]:FireServer()
		return true
	end

	if not bind() then
		-- Server creates remotes on startup; listen briefly for them.
		table.insert(self.connections, ReplicatedStorage.ChildAdded:Connect(function(child)
			if child.Name == "InventoryRemotes" and child:IsA("Folder") then
				bind()
			end
		end))
	end

	return self
end

function InventoryController:Get(): Snapshot?
	return self.snapshot
end

function InventoryController:GetItem(slot: number): any
	local snapshot = self.snapshot
	if snapshot == nil then return nil end
	local itemId = snapshot.Slots[slot]
	if itemId == nil then return nil end
	return ItemConfig.Get(itemId)
end

function InventoryController:Equip(slot: number)
	local folder = getFolder()
	if folder ~= nil then
		folder[Remotes.Equip]:FireServer(slot)
	end
end

function InventoryController:Unequip()
	local folder = getFolder()
	if folder ~= nil then
		folder[Remotes.Unequip]:FireServer()
	end
end

function InventoryController:Destroy()
	for _, connection in self.connections do
		connection:Disconnect()
	end
	table.clear(self.connections)
end

return InventoryController

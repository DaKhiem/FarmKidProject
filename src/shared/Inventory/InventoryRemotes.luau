--!strict
-- ReplicatedStorage/Inventory/InventoryRemotes (ModuleScript)
-- RemoteEvent name registry shared by client and server.
-- It is parented under ReplicatedStorage.InventoryRemotesConfig by Rojo;
-- actual RemoteEvent instances are created by InventoryService at startup
-- under ReplicatedStorage.InventoryRemotes.

local InventoryRemotes = {
	GetState = "GetInventoryState", -- Client -> Server (requests current snapshot)
	State = "InventoryState", -- Server -> Client (full state snapshot)
	Equip = "EquipItem", -- Client -> Server (slot index)
	Unequip = "UnequipWeapon", -- Client -> Server (no args)
	Result = "InventoryResult", -- Server -> Client (ok / reason feedback)
}

return InventoryRemotes

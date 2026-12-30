--!strict
-- ServerScriptService/Server/init.server.luau (Script)
-- Server bootstrap: starts the shared Server Authority simulation and services.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Simulation = require(ReplicatedStorage.Simulation)
local InventoryService = require(game:GetService("ServerScriptService").Server.Inventory.InventoryService)

Simulation.Start()
InventoryService.Start()

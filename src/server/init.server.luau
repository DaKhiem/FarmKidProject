--!strict
-- ServerScriptService/Server/init.server.luau (Script)
-- Server bootstrap: starts the shared Server Authority simulation.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Simulation = require(ReplicatedStorage.Simulation)

Simulation.Start()

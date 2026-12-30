--!strict
-- StarterPlayerScripts/Client/init.client.luau (LocalScript)
-- Client bootstrap: simulation, character animation manager and Inventory UI.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Simulation = require(ReplicatedStorage.Simulation)
local CharacterAnimator = require(script.Parent.Client.CharacterAnimator)
local InventoryUI = require(script.Parent.Client.InventoryUI)

local localPlayer = Players.LocalPlayer
local activeManager = nil
local inventoryUI = InventoryUI.new(localPlayer:WaitForChild("PlayerGui"))

local function attachCharacter(character: Model?)
	if character == nil then return end
	if activeManager ~= nil then
		activeManager:Destroy()
		activeManager = nil
	end
	local manager = CharacterAnimator.new(character)
	if manager ~= nil then
		manager:Start()
		activeManager = manager
	end
end

attachCharacter(localPlayer.Character)
localPlayer.CharacterAdded:Connect(attachCharacter)
localPlayer.CharacterRemoving:Connect(function()
	if activeManager ~= nil then
		activeManager:Destroy()
		activeManager = nil
	end
end)

Simulation.Start()

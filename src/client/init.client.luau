--!strict
-- StarterPlayerScripts/Client/init.client.luau (LocalScript)
-- Client bootstrap for Phase 1: starts the shared Server Authority simulation
-- and creates the per-character animation manager.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Simulation = require(ReplicatedStorage.Simulation)
local CharacterAnimator = require(script.Parent.Client.CharacterAnimator)

local localPlayer = Players.LocalPlayer
local activeManager = nil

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

--!strict
-- ReplicatedStorage/Simulation/CharacterState (ModuleScript)
-- Shared helper for reading/writing the predicted character state stored in attributes
-- on the HumanoidRootPart. Used by both client prediction and server authority.

local CharacterConfig = require(script.Parent.Parent.GameConfig.CharacterConfig)
local A = CharacterConfig.Attributes

local CharacterState = {}

export type MoveState = "Idle" | "Walk" | "Run" | "Jump"

local VALID_STATES: { [string]: boolean } = {
	Idle = true,
	Walk = true,
	Run = true,
	Jump = true,
}

-- Must be called from inside the simulation (attributes on a predicted instance).
function CharacterState.Initialize(root: BasePart, humanoid: Humanoid)
	if root:GetAttribute(A.Health) == nil then
		root:SetAttribute(A.Health, humanoid.Health)
	end
	if root:GetAttribute(A.MaxHealth) == nil then
		root:SetAttribute(A.MaxHealth, humanoid.MaxHealth)
	end
	if root:GetAttribute(A.Mana) == nil then
		root:SetAttribute(A.Mana, CharacterConfig.BaseMaxMana)
	end
	if root:GetAttribute(A.MaxMana) == nil then
		root:SetAttribute(A.MaxMana, CharacterConfig.BaseMaxMana)
	end
	if root:GetAttribute(A.Level) == nil then
		root:SetAttribute(A.Level, CharacterConfig.BaseLevel)
	end
	if root:GetAttribute(A.WeaponType) == nil then
		root:SetAttribute(A.WeaponType, "None")
	end
	if root:GetAttribute(A.MoveState) == nil then
		root:SetAttribute(A.MoveState, "Idle")
	end
	if root:GetAttribute(A.RunWasHeld) == nil then
		root:SetAttribute(A.RunWasHeld, false)
	end
	if root:GetAttribute(A.GroundedWas) == nil then
		root:SetAttribute(A.GroundedWas, true)
	end
end

function CharacterState.GetMoveState(root: BasePart): MoveState
	local value = root:GetAttribute(A.MoveState)
	if typeof(value) == "string" and VALID_STATES[value] then
		return value :: MoveState
	end
	return "Idle"
end

function CharacterState.SetMoveState(root: BasePart, state: MoveState)
	if root:GetAttribute(A.MoveState) ~= state then
		root:SetAttribute(A.MoveState, state)
	end
end

function CharacterState.GetWeaponType(root: BasePart): string
	local value = root:GetAttribute(A.WeaponType)
	if typeof(value) == "string" then
		return value
	end
	return "None"
end

return CharacterState

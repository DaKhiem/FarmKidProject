--!strict
-- ReplicatedStorage/Simulation/CharacterMovement (ModuleScript)
-- Phase 1 group: R15 Idle/Walk/Run/Jump state machine + server-side authoritative stats.
-- All changing gameplay state is stored in attributes on the predicted HumanoidRootPart.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local CharacterConfig = require(script.Parent.Parent.GameConfig.CharacterConfig)
local CharacterState = require(script.Parent.CharacterState)
local A = CharacterConfig.Attributes

local group = {}

local WALK_SPEED = CharacterConfig.BaseWalkSpeed
local RUN_SPEED = WALK_SPEED * 1.6

group.Actions = {
	{ Name = "RunAction", Type = Enum.InputActionType.Bool, Keys = { Enum.KeyCode.LeftShift, Enum.KeyCode.ButtonL3 } },
}

local function getAction(context: Instance, name: string): InputAction?
	return context:FindFirstChild(name) :: InputAction?
end

local function simulateMovement(humanoid: Humanoid, root: BasePart, context: Instance)
	CharacterState.Initialize(root, humanoid)

	local runAction = getAction(context, "RunAction")
	local runHeld = runAction ~= nil and runAction:GetState() == true
	local wasHeld = root:GetAttribute(A.RunWasHeld) == true
	-- Just-pressed detection reserved for future dash/stamina mechanics (Phase 8+)
	local _runJustPressed = runHeld and not wasHeld

	local humanoidState = humanoid:GetState()
	local isJumping = humanoidState == Enum.HumanoidStateType.Jumping
		or humanoidState == Enum.HumanoidStateType.Freefall
	local speed = humanoid.MoveDirection.Magnitude
	local wasGrounded = root:GetAttribute(A.GroundedWas) == true
	local isGrounded = humanoidState ~= Enum.HumanoidStateType.Jumping
		and humanoidState ~= Enum.HumanoidStateType.Freefall

	local state: CharacterState.MoveState
	if isJumping or (wasGrounded and not isGrounded) then
		state = "Jump"
	elseif speed > 0.01 then
		state = runHeld and "Run" or "Walk"
	else
		state = "Idle"
	end

	-- WalkSpeed is allowed to write inside the simulation (Simulation Access).
	humanoid.WalkSpeed = if state == "Run" then RUN_SPEED else WALK_SPEED
	CharacterState.SetMoveState(root, state)

	root:SetAttribute(A.RunWasHeld, runHeld)
	root:SetAttribute(A.GroundedWas, isGrounded)
end

function group.SimulatePlayer(_player: Player, humanoid: Humanoid, root: BasePart, context: Instance, _deltaTime: number)
	simulateMovement(humanoid, root, context)
end

-- Server-only authoritative setup, OUTSIDE the simulation.
function group.Start()
	if not RunService:IsServer() then return end

	Players.PlayerAdded:Connect(function(player)
		-- Player.Presence: wait until the device has loaded (and any pre-roll ad ended)
		-- before starting character gameplay.
		local function setupCharacter(character: Model?)
			if character == nil then return end
			local humanoid = character:WaitForChild("Humanoid", 10) :: Humanoid?
			local root = character:WaitForChild("HumanoidRootPart", 10) :: BasePart?
			if humanoid == nil or root == nil then return end

			humanoid.MaxHealth = CharacterConfig.BaseMaxHealth
			humanoid.Health = CharacterConfig.BaseMaxHealth
			humanoid.UseJumpPower = true
			humanoid.JumpPower = CharacterConfig.BaseJumpPower
			humanoid.WalkSpeed = WALK_SPEED

			-- Ensure Animator exists on the server for animation replication.
			if humanoid:FindFirstChildOfClass("Animator") == nil then
				local animator = Instance.new("Animator")
				animator.Parent = humanoid
			end

			CharacterState.Initialize(root, humanoid)
		end

		setupCharacter(player.Character)
		player.CharacterAdded:Connect(setupCharacter)

		if player.Presence ~= Enum.PlayerPresence.Connected then
			player:GetPropertyChangedSignal("Presence"):Connect(function()
				if player.Presence == Enum.PlayerPresence.Connected then
					setupCharacter(player.Character)
				end
			end)
		end
	end)

	for _, player in Players:GetPlayers() do
		local character = player.Character
		if character ~= nil then
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
			if humanoid ~= nil and root ~= nil then
				humanoid.MaxHealth = CharacterConfig.BaseMaxHealth
				humanoid.Health = CharacterConfig.BaseMaxHealth
				humanoid.UseJumpPower = true
				humanoid.JumpPower = CharacterConfig.BaseJumpPower
				humanoid.WalkSpeed = WALK_SPEED
				if humanoid:FindFirstChildOfClass("Animator") == nil then
					local animator = Instance.new("Animator")
					animator.Parent = humanoid
				end
				CharacterState.Initialize(root, humanoid)
			end
		end
	end
end

return group

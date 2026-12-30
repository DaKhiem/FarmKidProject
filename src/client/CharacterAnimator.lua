--!strict
-- StarterPlayerScripts/Client/CharacterAnimator (ModuleScript)
-- Client-side animation manager. Reads predicted attributes from the local
-- HumanoidRootPart and drives the Animator owned by the local character.
-- Animation IDs come from ReplicatedStorage/GameConfig/AnimationConfig;
-- empty IDs are placeholders and simply keep Roblox's default R15 animations.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AnimationConfig = require(ReplicatedStorage.GameConfig.AnimationConfig)
local CharacterConfig = require(ReplicatedStorage.GameConfig.CharacterConfig)
local A = CharacterConfig.Attributes

local CharacterAnimator = {}
CharacterAnimator.__index = CharacterAnimator

export type AnimationManager = typeof(setmetatable({} :: {
	humanoid: Humanoid,
	root: BasePart,
	animator: Animator,
	tracks: { [string]: AnimationTrack },
	currentState: string,
	currentWeapon: string,
	connections: { RBXScriptConnection },
}, CharacterAnimator))

local function getClipKey(state: string): string
	if state == "Jump" then
		return "Jump"
	end
	return state
end

function CharacterAnimator.new(character: Model): AnimationManager?
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if humanoid == nil or root == nil then return nil end

	-- The Animator must be server-created for track replication (Animation docs).
	local animator = humanoid:WaitForChild("Animator", 5) :: Animator?
	if animator == nil then return nil end

	local self = setmetatable({
		humanoid = humanoid,
		root = root,
		animator = animator,
		tracks = {},
		currentState = "",
		currentWeapon = "",
		connections = {},
	}, CharacterAnimator)

	return self
end

local function clearTracks(self: AnimationManager)
	for _, track in pairs(self.tracks) do
		track:Stop(AnimationConfig.FadeTime)
	end
	table.clear(self.tracks)
end

local function ensureTrack(self: AnimationManager, assetId: string, key: string): AnimationTrack?
	local existing = self.tracks[key]
	if existing ~= nil then return existing end

	local animation = Instance.new("Animation")
	animation.Name = "Anim_" .. key
	animation.AnimationId = assetId
	local ok, track = pcall(function()
		return self.animator:LoadAnimation(animation)
	end)
	animation:Destroy()
	if not ok or track == nil then
		warn("[CharacterAnimator] Failed to load animation " .. key .. ": " .. tostring(track))
		return nil
	end
	track.Priority = Enum.AnimationPriority.Movement
	track.Looped = true
	self.tracks[key] = track
	return track
end

function CharacterAnimator.Update(self: AnimationManager)
	local state = typeof(self.root:GetAttribute(A.MoveState)) == "string"
		and (self.root:GetAttribute(A.MoveState) :: string) or "Idle"
	local weapon = typeof(self.root:GetAttribute(A.WeaponType)) == "string"
		and (self.root:GetAttribute(A.WeaponType) :: string) or "None"

	if state == self.currentState and weapon == self.currentWeapon then return end
	self.currentState = state
	self.currentWeapon = weapon

	local clipKey = getClipKey(state)
	local assetId = AnimationConfig.GetClipId(weapon, clipKey)

	-- Placeholder: no real animation ID configured yet -> stop custom tracks
	-- and let Roblox's default R15 Animate script handle locomotion.
	if assetId == nil then
		clearTracks(self)
		return
	end

	for key, track in pairs(self.tracks) do
		if key ~= clipKey then
			track:Stop(AnimationConfig.FadeTime)
			self.tracks[key] = nil
		end
	end

	local track = ensureTrack(self, assetId, clipKey)
	if track == nil then return end
	if not track.IsPlaying then
		local fade = if state == "Run" then AnimationConfig.RunFadeTime else AnimationConfig.FadeTime
		track:Play(fade)
	end
end

function CharacterAnimator.Start(self: AnimationManager)
	table.insert(self.connections, RunService.RenderStepped:Connect(function()
		self:Update()
	end))
end

function CharacterAnimator.Destroy(self: AnimationManager)
	clearTracks(self)
	for _, connection in self.connections do
		connection:Disconnect()
	end
	table.clear(self.connections)
end

return CharacterAnimator

--!strict
-- ReplicatedStorage/GameConfig/AnimationConfig (ModuleScript)
-- Animation asset references and weapon -> animation-set mapping.
-- PLACEHOLDER: AnimationId is "" (empty) until real R15 animations are uploaded.
-- Replace each "" with "rbxassetid://<your uploaded animation id>" in the format
-- specified by the user (one set per weapon type). Do NOT use fake asset IDs.

local AnimationConfig = {}

-- Fade times in seconds
AnimationConfig.FadeTime = 0.15
AnimationConfig.RunFadeTime = 0.1

-- Shared locomotion clips (used by every weapon set unless overridden).
-- Order of priority: weapon set -> Shared -> default (no animation played).
AnimationConfig.ClipIds = {
	Shared = {
		Idle = "",
		Walk = "",
		Run = "",
		Jump = "",
		Fall = "",
	},
	None = {
		-- Unarmed placeholders: leave empty to use Shared.
	},
	Sword = {
		Idle = "",
		Walk = "",
		Run = "",
		Jump = "",
		Fall = "",
	},
	Bow = {
		Idle = "",
		Walk = "",
		Run = "",
		Jump = "",
		Fall = "",
	},
	Staff = {
		Idle = "",
		Walk = "",
		Run = "",
		Jump = "",
		Fall = "",
	},
}

-- Future combat clip slots (Phase 5-7). Placeholder IDs only.
AnimationConfig.CombatClipIds = {
	Sword = { BasicAttack = "", HeavyAttack = "" },
	Bow = { BasicAttack = "", Charge = "" },
	Staff = { BasicAttack = "", Cast = "" },
}

-- The client animation state machine reads this to know which set to play.
function AnimationConfig.GetClipId(weaponType: string, state: string): string?
	local set = AnimationConfig.ClipIds[weaponType]
	if set and set[state] ~= nil and set[state] ~= "" then
		return set[state] :: string?
	end
	local shared = AnimationConfig.ClipIds.Shared
	if shared[state] ~= nil and shared[state] ~= "" then
		return shared[state] :: string?
	end
	return nil
end

return AnimationConfig

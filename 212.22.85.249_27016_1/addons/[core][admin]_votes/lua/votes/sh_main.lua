-- oink.industries
-- lua source: addons/[core][admin]_votes/lua/votes/sh_main.lua
Votes = Votes or {}

Votes.PREPARE_DURATION = 5
Votes.DURATION = 10

Votes.COOLDOWN = 180

Votes.REASON_MIN_LENGTH = 4
Votes.REASON_MAX_LENGTH = 120

Votes.TRIGGER_SOUND = {
	"rus/gimn_rf_beginning.wav",
	--"npc/attack_helicopter/aheli_damaged_alarm1.wav",
	--"ambient/energy/zap1.wav",
	--"ambient/energy/zap2.wav",
	--"ambient/energy/zap3.wav",
	--"ambient/energy/zap9.wav",
	--"ambient/alarms/klaxon1.wav",
	--"ambient/alarms/razortrain_horn1.wav",
}
Votes.SUCCESS_SOUND = {
	"buttons/weapon_confirm.wav",
	"ambient/energy/whiteflash.wav",
	"vo/citadel/al_success_yes_nr.wav",
	"vo/citadel/al_success_yes02_nr.wav",
}
Votes.FAILURE_SOUND = {
	"ambient/voices/cough1.wav",
	"ambient/voices/cough2.wav",
	"ambient/voices/cough3.wav",
	"ambient/voices/cough4.wav",
	"ambient/voices/f_scream1.wav",
	"ambient/voices/m_scream1.wav",
	"npc/turret_floor/active.wav",
}
Votes.YES_SOUND = {
	"vo/citadel/al_yes_nr.wav",
	"vo/npc/vortigaunt/yes.wav",
	"vo/npc/female01/ok01.wav",
	"vo/npc/female01/ok02.wav",
	"vo/npc/female01/yeah02.wav",
	"vo/npc/male01/yeah02.wav",
	"buttons/button14.wav",
	"buttons/combine_button1.wav",
	"buttons/blip1.wav",
	"buttons/bell.wav",
}
Votes.NO_SOUND = {
	"vo/npc/female01/sorry01.wav",
	"vo/npc/female01/sorry02.wav",
	"vo/npc/female01/sorry03.wav",
	"vo/npc/male01/whoops01.wav",
	"buttons/button11.wav",
	"buttons/button10.wav",
	"buttons/button2.wav",
	"buttons/button8.wav",
	"buttons/combine_button_locked.wav",
	"buttons/weapon_cant_buy.wav",
}

Votes.VOTE_GODMODE = 0
Votes.VOTE_CLEANUP = 1
Votes.VOTE_CLEANUP_DISCONNECT = 2
Votes.VOTE_DAMAGE = 3
Votes.VOTE_BUILD = 4
Votes.VOTE_TOOL = 5
Votes.VOTE_TOUCH = 6
Votes.VOTE_NPC = 7
Votes.VOTE_CHAT = 8
Votes.VOTE_VOICE_CHAT = 9
Votes.VOTE_WEAPONS = 10
Votes.VOTE_CUSTOM = 11

Votes.VOTE__BITS = 4

---@class Votes.For
---@field name string
---@field icon string
---@field minPlayers integer
---@field successPercentage number
---@field targetPlayer? boolean
---@field overrideCooldown? number
---@field dontIncludeNonVoters? boolean

---@type { [integer]: Votes.For }
Votes.for_ = {
	[Votes.VOTE_CLEANUP] = {
		name = "Очистка карты от ВСЕХ энтити",
		icon = "icon16/bin.png",
		minPlayers = 4,
		successPercentage = 0.7,
		dontIncludeNonVoters = true,
	},
	[Votes.VOTE_CLEANUP_DISCONNECT] = {
		name = "Очистка карты от вышедших игроков",
		icon = "icon16/bin.png",
		minPlayers = 2,
		successPercentage = 0.6,
		dontIncludeNonVoters = true,
	},
	[Votes.VOTE_DAMAGE] = {
		name = "Запретить наносить урон | Хорошо работает против читеров",
		icon = "icon16/gun.png",
		minPlayers = 2,
		successPercentage = 0.7,
		targetPlayer = true,
	},
	[Votes.VOTE_BUILD] = {
		name = "Запретить возможность строить и удалить ПРОПЫ | Если крашат/спамят/проп пушат - лучший вариант",
		icon = "icon16/brick_delete.png",
		minPlayers = 4,
		successPercentage = 0.7,
		targetPlayer = true,
	},
	[Votes.VOTE_TOOL] = {
		name = "Запретить использовать инструменты и удалить ВСЁ КРОМЕ ПРОПОВ | Против абуза E2/StarfallEx лучший выбор!",
		icon = "icon16/wrench_orange.png",
		minPlayers = 4,
		successPercentage = 0.7,
		targetPlayer = true,
	},
	[Votes.VOTE_TOUCH] = {
		name = "Запретить возможность трогать чужое | Против гриферства",
		icon = "icon16/mouse_delete.png",
		minPlayers = 2,
		successPercentage = 0.6,
		targetPlayer = true,
	},
	[Votes.VOTE_NPC] = {
		name = "Запретить ставить NPC и удалить NPC",
		icon = "icon16/monkey.png",
		minPlayers = 2,
		successPercentage = 0.7,
		targetPlayer = true,
	},
	[Votes.VOTE_CHAT] = {
		name = "Запретить писать в чат",
		icon = "icon16/comment_delete.png",
		minPlayers = 4,
		successPercentage = 0.7,
		targetPlayer = true,
	},
	[Votes.VOTE_VOICE_CHAT] = {
		name = "Запретить голосовой чат",
		icon = "icon16/sound_mute.png",
		minPlayers = 4,
		successPercentage = 0.7,
		targetPlayer = true,
	},
	[Votes.VOTE_WEAPONS] = {
		name = "Запретить оружия (кроме физгана и тулгана) | Против читеров, AR2 спама, флешек",
		icon = "icon16/gun.png",
		minPlayers = 2,
		successPercentage = 0.7,
		targetPlayer = true,
	},
	[Votes.VOTE_CUSTOM] = {
		name = "Провести опрос",
		icon = "icon16/help.png",
		minPlayers = 0,
		successPercentage = 0.5001,
		targetPlayer = false,
		overrideCooldown = 600,
		dontIncludeNonVoters = true,
	},
}

-- HACK: love race conditions
timer.Simple(0, function()
	if not BuildMode then
		Votes.for_[Votes.VOTE_GODMODE] = {
			name = "Бессмертие всем игрокам (можно отказаться)",
			icon = "icon16/heart.png",
			minPlayers = 1,
			successPercentage = 0.7,
			dontIncludeNonVoters = true,
		}
	end
end)


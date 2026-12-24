-- oink.industries
-- lua source: addons/ld_afk/lua/ld_afk/shared/sh_config.lua
-- LD AFK · config
LD_AFK = LD_AFK or {}

LD_AFK.NW = "LD.AFK"
LD_AFK.Timeout = 600 -- seconds; AFK if move OR look goes stale this long (10 min)
LD_AFK.CheckInterval = 15 -- re-eval + sample move/look
LD_AFK.MoveDistSqr = 64 -- min DistToSqr (~8u) to count as movement
LD_AFK.LookEpsilon = 1 -- min degree delta (pitch/yaw) to count as look

-- SAM rights that skip auto-AFK (assign in SAM rank permissions).
-- /afk voluntary force still works for exempt players.
LD_AFK.ExemptPermissions = {
	"ld_afk_immune",
}

-- Local danger HUD (bottom-right), unscaled @1080 via LDUI.S
LD_AFK.HudOverline = "ALERTE // AFK"
LD_AFK.HudLabel = "STATUT DANGEREUX"
LD_AFK.HudHint = "Pénalité XP active — bougez pour annuler"
LD_AFK.HudExitOverline = "FIN // AFK"
LD_AFK.HudExitLabel = "STATUT RÉTABLI"
LD_AFK.HudExitHint = "Pénalité XP levée"
LD_AFK.HudW = 280
LD_AFK.HudH = 78
LD_AFK.VignetteW = 220
LD_AFK.ExitDuration = 1.15

-- Progressive dread (abstract overlay + audio layers)
LD_AFK.HorrorRamp = 120 -- seconds after AFK to reach full intensity
LD_AFK.SoundBackground = "ld_afk/horror_whisper_background.mp3"
LD_AFK.SoundWhisper = "ld_afk/horror_strange_whisper.mp3"
LD_AFK.SoundBackgroundVol = 0.55
LD_AFK.SoundBackgroundFloor = 0.55 -- fraction of bg vol from AFK start (before dread ramp)
LD_AFK.SoundWhisperVolMax = 0.7


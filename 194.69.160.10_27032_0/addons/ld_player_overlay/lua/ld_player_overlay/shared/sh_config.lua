-- oink.industries
-- lua source: addons/ld_player_overlay/lua/ld_player_overlay/shared/sh_config.lua
-- LD Player Overlay · config
LD_PlayerOverlay = LD_PlayerOverlay or {}

-- Max look distance (Source units)
LD_PlayerOverlay.MaxDist = 200

-- Aim cone (1 = must look dead-on; 0.92 = slight slack)
LD_PlayerOverlay.AimDot = 0.92
-- Looser cone while Esc 3rd-person camera faces the player
LD_PlayerOverlay.EscAimDot = 0.55

-- Prefer eye-trace hit; fall back to aim-cone if clear LOS
LD_PlayerOverlay.UseAimFallback = true

LD_PlayerOverlay.FadeSpeed = 12

-- 3D2D world chip at head height, beside the player
LD_PlayerOverlay.OverlayScale = 0.055
LD_PlayerOverlay.OverlayZ = 0 -- head height (not above)
LD_PlayerOverlay.OverlaySide = 11 -- units to the side of the head
LD_PlayerOverlay.OverlayBevel = 6

-- Discreet talk / typing sprite (materials/ld_player_overlay/*.png)
LD_PlayerOverlay.TalkSize = 7 -- sprite size (talk_icon default was 12)
LD_PlayerOverlay.TalkZ = 8 -- units above eyes
LD_PlayerOverlay.TalkAlpha = 190 -- peak opacity 0-255
LD_PlayerOverlay.TalkMaxDist = 600 -- hide beyond this range
LD_PlayerOverlay.TalkFadeSpeed = 10
LD_PlayerOverlay.TalkShowTyping = true -- also show when typing in chat
LD_PlayerOverlay.TalkIgnoreTeamChat = true


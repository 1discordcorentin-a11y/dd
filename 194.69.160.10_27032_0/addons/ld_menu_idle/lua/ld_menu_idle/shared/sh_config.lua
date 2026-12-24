-- oink.industries
-- lua source: addons/ld_menu_idle/lua/ld_menu_idle/shared/sh_config.lua
-- LD Menu Idle · config (overlays only — no player animation)
LD_MenuIdle = LD_MenuIdle or {}

LD_MenuIdle.NW = "LD.MenuIdle"
LD_MenuIdle.OverlayLabel = "AFK"

-- World marker above head: rect + biseaux + dots
LD_MenuIdle.OverlayDist = 600
LD_MenuIdle.OverlayScale = 0.07
LD_MenuIdle.OverlayW = 96
LD_MenuIdle.OverlayH = 36
LD_MenuIdle.OverlayBevel = 6
LD_MenuIdle.OverlayZ = 14
LD_MenuIdle.WorldDotSize = 9
LD_MenuIdle.WorldDotGap = 10

-- Local HUD badge (bottom-right), unscaled @1080 via LDUI.S
LD_MenuIdle.HudW = 128
LD_MenuIdle.HudH = 38
LD_MenuIdle.HudDotsX = 56

LD_MenuIdle.PollInterval = 0.08

-- Network heartbeat and fallback expiry for menus left open.
LD_MenuIdle.RefreshInterval = 30
LD_MenuIdle.ExpireInterval = 75


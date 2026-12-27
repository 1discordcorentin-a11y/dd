-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/hitfx/sh_hitfx.lua
-- Damage numbers and hit / kill sounds (Fortnite-like convention: white = health, blue = Kevlar, yellow = headshot).
-- Placeholder GMod sounds for now: custom sounds will replace them (just change the paths here).
JailBreak.HitConfig = {
    life = 0.9,          -- seconds a number stays on screen
    mergeWindow = 0.08,  -- hits on the same player within this time add up (shotgun pellets)
    sounds = {
        hit = "buttons/lightswitch2.wav",
        headshot = "buttons/button16.wav",
        kevlar = "physics/metal/metal_solid_impact_bullet2.wav",
        kill = "garrysmod/content_downloaded.wav",
    },
}


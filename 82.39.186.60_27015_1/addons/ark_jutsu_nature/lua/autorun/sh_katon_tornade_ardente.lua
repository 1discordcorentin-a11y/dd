-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/autorun/sh_katon_tornade_ardente.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

ARK_EA_PFX_WORMHOLE = ARK_EA_PFX_WORMHOLE or "arkaia_wormhole_large_ring_2"
ARK_EA_PFX_EXPLOSION = ARK_EA_PFX_EXPLOSION or "arkaia_explosion_3_2"

ARK_EA_PFX_EXPLOSION_CASTER_GROUND = ARK_EA_PFX_EXPLOSION_CASTER_GROUND or "arkaia_9_snowarea_ground_copy"

ARK_EA_PFX_SPELL_GROUND = ARK_EA_PFX_SPELL_GROUND or "arkaia_futon_a_absorbe_bis_b"

ARK_EA_PFX_TIMECODE_CASTER = ARK_EA_PFX_TIMECODE_CASTER or "arkaia_explosion_glow_2_2"
ARK_EA_PFX_TIMECODE_ZONE = ARK_EA_PFX_TIMECODE_ZONE or "arkaia_battery_01_explosion_01_circular_packet_glow"
ARK_EA_PFX_TIMECODE_FLASH = ARK_EA_PFX_TIMECODE_FLASH or "arkaia_explosion_2_flash"

ARK_EA_PFX_TIMECODE_FLARE = ARK_EA_PFX_TIMECODE_FLARE or "arkaia_striderbuster_explode_flash"
ARK_EA_PFX_TIMECODE_FLASHBANG_ADD = ARK_EA_PFX_TIMECODE_FLASHBANG_ADD or "arkaia_1_komyoton_flashbang_add"

ARK_EA_PFX_TIMECODE_WAVE_MOKUTON = ARK_EA_PFX_TIMECODE_WAVE_MOKUTON or "arkaia_explosion_wave_little_mokuton_2"
ARK_EA_TIMECODE_SEC = ARK_EA_TIMECODE_SEC or { 2.90, 4.60, 5.75, 6.55 }

ARK_EA_TIMECODE_BW_DARK_SEC = ARK_EA_TIMECODE_BW_DARK_SEC or 0.08
ARK_EA_TIMECODE_BW_LIGHT_SEC = ARK_EA_TIMECODE_BW_LIGHT_SEC or 0.04

ARK_EA_TIMECODE_BW_FRAMES = ARK_EA_TIMECODE_BW_FRAMES or 12
ARK_EA_TIMECODE_BW_REF_FPS = ARK_EA_TIMECODE_BW_REF_FPS or 60
ARK_EA_TIMECODE_BW_LIGHT_FRAMES = ARK_EA_TIMECODE_BW_LIGHT_FRAMES

ARK_EA_TIMECODE_BW_LIGHT_BRIGHTNESS = ARK_EA_TIMECODE_BW_LIGHT_BRIGHTNESS or 0.38
ARK_EA_TIMECODE_BW_LIGHT_CONTRAST = ARK_EA_TIMECODE_BW_LIGHT_CONTRAST or 1.12

ARK_EA_TIMECODE_BW_RADIUS_MUL = ARK_EA_TIMECODE_BW_RADIUS_MUL or 2
ARK_EA_RING_MODEL = ARK_EA_RING_MODEL or "models/hunter/misc/sphere025x025.mdl"

ARK_EA_RING_Z_OFFSET = ARK_EA_RING_Z_OFFSET or 56

ARK_EA_AMBIENT_SOUND = ARK_EA_AMBIENT_SOUND or "ark_sound/katon/katon_explosion_ardente_ambient.wav"
ARK_EA_AMBIENT_OUTER_MUL = ARK_EA_AMBIENT_OUTER_MUL or 4

ARK_EA_SHAKE_AMPLITUDE = ARK_EA_SHAKE_AMPLITUDE or 18
ARK_EA_SHAKE_FREQUENCY = ARK_EA_SHAKE_FREQUENCY or 38
ARK_EA_SHAKE_AIR = ARK_EA_SHAKE_AIR ~= false
ARK_EA_SHAKE_PULSE_INTERVAL = ARK_EA_SHAKE_PULSE_INTERVAL or 0.075
ARK_EA_SHAKE_PULSE_DURATION = ARK_EA_SHAKE_PULSE_DURATION or 0.14
ARK_EA_SHAKE_FALLOFF_POW = ARK_EA_SHAKE_FALLOFF_POW or 2.35
ARK_EA_SHAKE_AMP_FLOOR = ARK_EA_SHAKE_AMP_FLOOR or 0.35

ARK_EA_EXPLOSION_SHAKE_AMPLITUDE = ARK_EA_EXPLOSION_SHAKE_AMPLITUDE or 52
ARK_EA_EXPLOSION_SHAKE_FREQUENCY = ARK_EA_EXPLOSION_SHAKE_FREQUENCY or 44
ARK_EA_EXPLOSION_SHAKE_DURATION = ARK_EA_EXPLOSION_SHAKE_DURATION or 0.95

ARK_EA_EXPLOSION_SHAKE_RADIUS_MUL = ARK_EA_EXPLOSION_SHAKE_RADIUS_MUL or 2.6

ARK_EA_TIMECODE_SHAKE_AMPLITUDE = ARK_EA_TIMECODE_SHAKE_AMPLITUDE or 40
ARK_EA_TIMECODE_SHAKE_FREQUENCY = ARK_EA_TIMECODE_SHAKE_FREQUENCY or 46
ARK_EA_TIMECODE_SHAKE_DURATION = ARK_EA_TIMECODE_SHAKE_DURATION or 0.62
ARK_EA_TIMECODE_SHAKE_RADIUS_MUL = ARK_EA_TIMECODE_SHAKE_RADIUS_MUL or 2.35

ARK_EA_SPELL_TOTAL_SEC = ARK_EA_SPELL_TOTAL_SEC or 14

ARK_EA_EXPLOSION_DELAY_SEC = ARK_EA_EXPLOSION_DELAY_SEC or 2

ARK_EA_CINE_RETURN_LAST_SEC = ARK_EA_CINE_RETURN_LAST_SEC or 1

ARK_EA_CINE_ORBIT_TO_BEHIND_SEC = ARK_EA_CINE_ORBIT_TO_BEHIND_SEC or 0.22

ARK_EA_CINE_RETURN_BEHIND_DIST = ARK_EA_CINE_RETURN_BEHIND_DIST or 118

local _ea_shape_sum = 0.92 + 0.14 + 0.55
local _ea_d = ARK_EA_EXPLOSION_DELAY_SEC or 2
ARK_EA_CINE = ARK_EA_CINE or {}
ARK_EA_CINE.BUILD = _ea_d * (0.92 / _ea_shape_sum)
ARK_EA_CINE.HOLD = _ea_d * (0.14 / _ea_shape_sum)
ARK_EA_CINE.DEZOOM = _ea_d * (0.55 / _ea_shape_sum)

local function eaCineNum(c, key, fallback)
    c = c or ARK_EA_CINE
    local v = c and c[key]
    if v == nil and key == "DEZOOM" and c then
        v = c.CLIMAX
    end
    v = tonumber(v)
    if v == nil or v < 0 then return fallback end
    return v
end

function ARK_EA_CineCoreTotal()
    local c = ARK_EA_CINE
    if not c then return 1.61 end
    return eaCineNum(c, "BUILD", 0.92) + eaCineNum(c, "HOLD", 0.14) + eaCineNum(c, "DEZOOM", 0.55)
end

function ARK_EA_CineTotal()
    return ARK_EA_CineCoreTotal()
end

function ARK_EA_ExplosionTime()
    return tonumber(ARK_EA_EXPLOSION_DELAY_SEC) or 2
end

ARK_EA_EXPLOSION_MAX_VISIBLE = ARK_EA_EXPLOSION_MAX_VISIBLE
    or math.max(4, (ARK_EA_SPELL_TOTAL_SEC or 14) - (ARK_EA_EXPLOSION_DELAY_SEC or 2))

local function arkEARegisterAnim()
    if ARK_ANIM and ARK_ANIM.Sequences then
        ARK_ANIM.Sequences["ark_ea_explosion_ardente"] = "arkaia_customman_shadowclone_ninjutsu_c4karura_end_retarget"
    end
end

arkEARegisterAnim()

hook.Add("InitPostEntity", "ArkEA_Precache", function()
    arkEARegisterAnim()
    if game.PrecacheParticleSystem then
        game.PrecacheParticleSystem(ARK_EA_PFX_WORMHOLE)
        game.PrecacheParticleSystem(ARK_EA_PFX_EXPLOSION)
        game.PrecacheParticleSystem(ARK_EA_PFX_EXPLOSION_CASTER_GROUND or "arkaia_9_snowarea_ground_copy")
        game.PrecacheParticleSystem(ARK_EA_PFX_SPELL_GROUND or "arkaia_futon_a_absorbe_bis_b")
        game.PrecacheParticleSystem(ARK_EA_PFX_TIMECODE_CASTER or "arkaia_explosion_glow_2_2")
        game.PrecacheParticleSystem(ARK_EA_PFX_TIMECODE_ZONE or "arkaia_battery_01_explosion_01_circular_packet_glow")
        game.PrecacheParticleSystem(ARK_EA_PFX_TIMECODE_FLASH or "arkaia_explosion_2_flash")
        game.PrecacheParticleSystem(ARK_EA_PFX_TIMECODE_FLARE or "arkaia_striderbuster_explode_flash")
        game.PrecacheParticleSystem(ARK_EA_PFX_TIMECODE_FLASHBANG_ADD or "arkaia_1_komyoton_flashbang_add")
        game.PrecacheParticleSystem(ARK_EA_PFX_TIMECODE_WAVE_MOKUTON or "arkaia_explosion_wave_little_mokuton_2")
    end
    if util and util.PrecacheModel then
        util.PrecacheModel(ARK_EA_RING_MODEL)
    end
    local amb = ARK_EA_AMBIENT_SOUND or "ark_sound/katon/katon_explosion_ardente_ambient.wav"
    if util and util.PrecacheSound then
        util.PrecacheSound(amb)
    end
end)


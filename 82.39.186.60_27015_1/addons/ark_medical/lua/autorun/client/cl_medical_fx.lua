-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/client/cl_medical_fx.lua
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

-- ============================================================================
--  ARK_MEDICAL — effets écran côté patient (client)
--  Vision troublée (commotion / trauma) : flou de mouvement léger, piloté par
--  le serveur avec TTL (jamais d'état collant : expiration locale garantie).
--  La cécité passe par ARK_BlackScreen (ark_core), rien à faire ici.
-- ============================================================================

if SERVER then return end

local blurUntil = 0

net.Receive("ARK_MED_Fx", function()
    local blur = net.ReadBool()
    local ttl = net.ReadFloat()
    blurUntil = blur and (RealTime() + math.Clamp(ttl, 1, 600)) or 0
end)

hook.Add("RenderScreenspaceEffects", "ARK_Medical_Blur", function()
    if RealTime() > blurUntil then return end -- coût ~0 quand inactif
    DrawMotionBlur(0.12, 0.72, 0.01)
end)

-- ----------------------------------------------------------------------------
-- Œil crevé : voile borgne sur la moitié gauche de l'écran (dégradé + veines
-- de cicatrice), NWBool posé par le serveur. Early-out total quand inactif.
-- ----------------------------------------------------------------------------

local MAT_GRAD_L = Material("gui/gradient")   -- opaque à gauche -> transparent
local COL_BLACK = Color(0, 0, 0, 255)
local COL_SCAR = Color(90, 20, 20, 0)
local sc_scar = Color(0, 0, 0, 0)

-- rayures de cicatrice (positions fixes, calculées une fois)
local SCARS = {}
for i = 1, 9 do
    SCARS[i] = { y = (i / 10), len = 0.10 + (i % 4) * 0.045, th = 1 + (i % 3) }
end

hook.Add("HUDPaint", "ARK_Medical_BlindEye", function()
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:GetNWBool("ArkMed_BlindEye", false) then return end

    local w, h = ScrW(), ScrH()
    local half = w * 0.46
    local pulse = 0.94 + 0.06 * math.sin(RealTime() * 1.6)

    -- noir plein sur le bord, fondu vers le centre
    surface.SetDrawColor(COL_BLACK)
    surface.DrawRect(0, 0, half * 0.55 * pulse, h)
    surface.SetMaterial(MAT_GRAD_L)
    surface.SetDrawColor(0, 0, 0, 255)
    surface.DrawTexturedRectRotated(half * 0.55 * pulse + half * 0.30, h * 0.5,
        half * 0.62, h, 180)

    -- veines / stries de cicatrice sur le voile
    for i = 1, #SCARS do
        local s = SCARS[i]
        sc_scar.r, sc_scar.g, sc_scar.b = COL_SCAR.r, COL_SCAR.g, COL_SCAR.b
        sc_scar.a = 40 + 30 * math.sin(RealTime() * 1.2 + i)
        surface.SetDrawColor(sc_scar)
        local y = h * s.y
        surface.DrawRect(half * 0.30, y, half * s.len, s.th)
    end
end)


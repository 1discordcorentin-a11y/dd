-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/client/cl_ranton_noir_total.lua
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

if not CLIENT then return end

-- Noir Total (ranton_5) : la fumee de la zone etait emise par le serveur, donc
-- identique pour tous, et une camera plongee dedans ne voyait plus rien. Elle
-- est maintenant posee ici, une par zone active, et masquee pour ce client des
-- que SA camera est dans le cylindre. De l'exterieur, le dome noir est le meme ;
-- de l'interieur, une legere teinte sombre garde l'ambiance sans aveugler.

local NW_ACTIF  = "Ark_RantonNoir_Active"
local FUMEE_DEF = "arkaia_nnk_smoke_ranton"
local CULL_MARGE = 3000   -- au-dela du bord de zone + cette marge, rien n'est dessine

local cvVue = GetConVar("ark_ranton_noir_vue_interieure")
    or CreateConVar("ark_ranton_noir_vue_interieure", "1", FCVAR_REPLICATED)

local actifs = {}   -- [lanceur] = true (rempli par ARK_FxScan, 5 Hz)
local zones  = {}   -- [lanceur] = { fx, c, r, zh, visible }
local dedans = false

local TEINTE = {
    ["$pp_colour_addr"]       = 0,
    ["$pp_colour_addg"]       = 0,
    ["$pp_colour_addb"]       = 0,
    ["$pp_colour_brightness"] = -0.06,
    ["$pp_colour_contrast"]   = 0.95,
    ["$pp_colour_colour"]     = 0.75,
    ["$pp_colour_mulr"]       = 0,
    ["$pp_colour_mulg"]       = 0,
    ["$pp_colour_mulb"]       = 0,
}

local function Eteindre(z)
    if z.fx and z.fx:IsValid() then z.fx:StopEmission(false, true) end
    z.fx = nil
end

local function Retirer(lanceur)
    local z = zones[lanceur]
    if not z then return end
    Eteindre(z)
    zones[lanceur] = nil
end

-- Lit la zone sur le lanceur et pose la fumee, une seule fois par zone : une
-- nouvelle zone repasse forcement par Retirer (le drapeau retombe pendant tout
-- le cooldown). La position peut arriver un instant apres le drapeau : on
-- retente alors au passage suivant.
local function Preparer(lanceur, z)
    if z.fx and z.fx:IsValid() then return true end
    if not CreateParticleSystemNoEntity then return false end
    local now = CurTime()
    if (z.essai or 0) > now then return false end
    z.essai = now + 0.25

    local c  = lanceur:GetNWVector("Ark_RantonNoir_DbgO", vector_origin)
    local r  = lanceur:GetNWFloat("Ark_RantonNoir_DbgR", 0)
    local zh = lanceur:GetNWFloat("Ark_RantonNoir_DbgZH", 0)
    -- Rayon et hauteur valent 0 tant que la zone n'est pas publiee ; le centre,
    -- lui, peut legitimement tomber pres de l'origine de la carte.
    if r <= 1 or zh <= 1 then return false end

    local nom = lanceur:GetNWString("Ark_RantonNoir_Fumee", FUMEE_DEF)
    if nom == "" then nom = FUMEE_DEF end
    local ok, fx = pcall(CreateParticleSystemNoEntity, nom, c, angle_zero)
    if not (ok and fx and fx:IsValid()) then return false end

    z.fx, z.c, z.r, z.zh, z.visible = fx, c, r, zh, true
    return true
end

local function Ajouter(lanceur)
    zones[lanceur] = zones[lanceur] or {}
end

if ARK_FxScan and ARK_FxScan.RegisterBool then
    ARK_FxScan.RegisterBool(NW_ACTIF, actifs, Ajouter, Retirer)
end

hook.Add("Think", "ARK_RantonNoir_Vue", function()
    if not next(zones) then
        dedans = false
        return
    end

    local eye = EyePos()
    local ex, ey, ez = eye.x, eye.y, eye.z
    local voirDedans = cvVue == nil or cvVue:GetBool()
    local dansUne = false

    for lanceur, z in pairs(zones) do
        if not IsValid(lanceur) then
            Retirer(lanceur)
        elseif Preparer(lanceur, z) then
            local c = z.c
            local dx, dy = ex - c.x, ey - c.y
            local d2 = dx * dx + dy * dy
            local inside = d2 <= z.r * z.r and math.abs(ez - c.z) <= z.zh
            local loin = d2 > (z.r + CULL_MARGE) * (z.r + CULL_MARGE)
            if inside then dansUne = true end

            local montrer = not loin and not (inside and voirDedans)
            if montrer ~= z.visible then
                z.fx:SetShouldDraw(montrer)
                z.visible = montrer
            end
        end
    end

    dedans = dansUne and voirDedans
end)

hook.Add("RenderScreenspaceEffects", "ARK_RantonNoir_Vue", function()
    if not dedans then return end
    DrawColorModify(TEINTE)
end)

hook.Add("PostCleanupMap", "ARK_RantonNoir_Vue", function()
    for lanceur in pairs(zones) do Retirer(lanceur) end
end)


-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_sharingan_aura.lua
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

local AURA_RED  = Color(255, 50, 50)
local AURA_BLUE = Color(80, 140, 255)
-- Cible verrouillee a la pupille : une couleur a elle, sinon le verrou ne se
-- voit pas et la technique semble ne rien faire.
local AURA_LOCK = Color(120, 240, 255)

-- Distingue allie/ennemi par faction (meme source autoritaire que le Byakugan :
-- NWString CharacterFaction). Sans ca tout le monde etait affiche en rouge.
local function IsSameFaction(localPly, target)
    if not IsValid(localPly) or not IsValid(target) or localPly == target then return false end
    local myF = tostring(localPly:GetNWString("CharacterFaction", ""))
    local tgF = tostring(target:GetNWString("CharacterFaction", ""))
    if myF == "" or tgF == "" then return false end
    return myF == tgF
end

local function IsAnySharinganModeActive(ply)
    if not IsValid(ply) then return false end
    return ply:GetNWBool("SharinganActive", false)
        or ply:GetNWBool("Ark_SasukeMSJ_Active", false)
        or ply:GetNWBool("Ark_ItachiMSJ_Active", false)
        or ply:GetNWBool("Ark_IndraMSJ_Active", false)
        or ply:GetNWBool("Ark_ShisuiMSJ_Active", false)
        or ply:GetNWBool("Ark_ObitoMSJ_Active", false)
        or ply:GetNWBool("Ark_SaradaMSJ_Active", false)
        -- Kirisogan (Karatachi) : c'est ce halo qui EST la vision a travers les
        -- murs. Sans cette ligne la pupille s'allumait, drainait du chakra et
        -- n'affichait strictement rien.
        or ply:GetNWBool("KirisoganActive", false)
end

-- Portee du halo = portee de vision du dojutsu actif. Ces NWFloat sont
-- alimentes par ARK_GetDojutsuVisionRange -> editables au menu equilibrage
-- (cle <jutsu>_vision_range_lv<n>, cf sh_equilibrage). On prend la plus grande
-- disponible pour couvrir Sharingan de base ET les modes Mangekyo/Kibutsuji.
local VISION_NWFLOATS = {
    "Sharingan_VisionRange",
    "Kibutsuji_VisionRange",
    "Ark_SasukeMSJ_VisionRange",
    "Ark_ItachiMSJ_VisionRange",
    "Ark_IndraMSJ_VisionRange",
    "Ark_ShisuiMSJ_VisionRange",
    "Ark_ObitoMSJ_VisionRange",
    "Ark_SaradaMSJ_VisionRange",
    "Kirisogan_VisionRange",
}

local function GetSharinganAuraRange(localPly)
    local best = 0
    for _, key in ipairs(VISION_NWFLOATS) do
        local v = tonumber(localPly:GetNWFloat(key, 0)) or 0
        if v > best then best = v end
    end
    if best <= 0 then best = 2000 end
    return best
end

-- Etat "un mode sharingan actif ?" + portee, caches a 5Hz : plus de cascade
-- de 7 GetNWBool + 8 GetNWFloat par frame quand la pupille est inactive
-- (le cas de ~100% des joueurs, ~100% du temps).
local _modeActive, _range = false, 2000
timer.Create("Ark_SharinganAura_ModeScan", 0.2, 0, function()
    local lp = LocalPlayer()
    if not IsValid(lp) then _modeActive = false return end
    _modeActive = IsAnySharinganModeActive(lp)
    if _modeActive then _range = GetSharinganAuraRange(lp) end
end)

local allies, enemies, locked = {}, {}, {}

hook.Add("PreDrawTranslucentRenderables", "Ark_SharinganEnemyAura", function(bDepth, bSky)
    -- Les passes profondeur/skybox ne demandent pas de contours.
    if bDepth or bSky then return end
    if not _modeActive then return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local maxDistSqr = _range * _range
    local myPos = lp:GetPos()
    local nA, nE, nL = 0, 0, 0

    for _, target in ipairs(player.GetAll()) do
        if not IsValid(target) or not target:Alive() then continue end
        if target == lp then continue end
        if ARK_StaffCache(target) then continue end
        if target:GetNWBool("Ark_KamuiActive", false) then continue end
        if target:GetNWBool("Ark_PalourdeInvisible", false) then continue end
        -- enferme dans un autre monde (Reclusion du Vide), verrou compris
        if ARK_MondeCache and ARK_MondeCache(target, lp) then continue end

        -- Cible verrouillee par MA pupille : elle reste visible sans limite de
        -- portee, c'est tout l'interet du verrou.
        if target:GetNWEntity("Ark_KirisoganLockedBy") == lp then
            nL = nL + 1
            locked[nL] = target
            continue
        end

        if myPos:DistToSqr(target:GetPos()) > maxDistSqr then continue end
        if IsSameFaction(lp, target) then
            nA = nA + 1
            allies[nA] = target
        else
            nE = nE + 1
            enemies[nE] = target
        end
    end
    for i = nA + 1, #allies  do allies[i]  = nil end
    for i = nE + 1, #enemies do enemies[i] = nil end
    for i = nL + 1, #locked  do locked[i]  = nil end

    if CustomOutline then
        CustomOutline.AddOutline(allies, AURA_BLUE, "Sharingan.Allies")
        CustomOutline.AddOutline(enemies, AURA_RED, "Sharingan.Enemies")
        CustomOutline.AddOutline(locked, AURA_LOCK, "Sharingan.Locked")
    end
end)


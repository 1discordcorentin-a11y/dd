-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_taiyogan.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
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
--  TAIYŌGAN (client) — la lumière des yeux de chaque porteur, et la touche [E]
--
--  La liste des porteurs visibles est refaite 4 fois par seconde (drapeau
--  Ark_TaiyoganActive), jamais tous les joueurs à chaque image. L'instant de
--  l'ouverture est noté au passage du drapeau, pour le flash.
--  [E] (action de pupille, menu des touches) : à l'étape 4, fait naître puis lance
--  les soleils ; ignorée pendant qu'on tape.
-- ============================================================================

if SERVER then return end

local F = ARK_TAIYOGAN_FX
local PORTEE = 2500

local porteurs = {}        -- liste des joueurs a dessiner
local ouvertures = setmetatable({}, { __mode = "k" })   -- [ply] = instant de l'ouverture
local etat = { niveau = 1, actif = 1, t = 99 }

timer.Create("ArkTaiyogan_Porteurs", 0.25, 0, function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local eye = lp:EyePos()
    for i = #porteurs, 1, -1 do porteurs[i] = nil end
    for _, p in ipairs(player.GetAll()) do
        local actif = p:GetNWBool("Ark_TaiyoganActive", false)
        if actif then
            if not ouvertures[p] then ouvertures[p] = CurTime() end
            if not p:IsDormant() and p:Alive() and p:GetPos():DistToSqr(eye) < PORTEE * PORTEE then porteurs[#porteurs + 1] = p end
        else
            ouvertures[p] = nil
        end
    end
end)

hook.Add("PostDrawTranslucentRenderables", "ArkTaiyogan_Yeux", function(dd, sky)
    if dd or sky or #porteurs == 0 then return end
    local lp = LocalPlayer()
    local now = CurTime()
    for _, p in ipairs(porteurs) do
        -- a la premiere personne (corps dessine ou non), les yeux seraient au ras de l'objectif
        if IsValid(p) and not p:GetNoDraw() and not (p == lp and (not p:ShouldDrawLocalPlayer()
            or (ARK_CORPS_PP and ARK_CORPS_PP.Actif()))) then
            local tete = p.ARKHead
            if IsValid(tete) and not tete:GetNoDraw() then
                etat.niveau = math.Clamp(p:GetNWInt("Ark_TaiyoganNiveau", 1), 1, 4)
                etat.t = now - (ouvertures[p] or now)
                F.Dessiner(tete, etat)
                F.Lumiere(tete, etat, 6400 + p:EntIndex())
            end
        end
    end
end)

-- ── [E] : les soleils (etape 4) ─────────────────────────────────────────────
local enfonce = false
hook.Add("Think", "ArkTaiyogan_Touche", function()
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:GetNWBool("Ark_TaiyoganActive", false) or lp:GetNWInt("Ark_TaiyoganNiveau", 1) < 4 then
        enfonce = false
        return
    end
    local code = Ark_GetKeyCodeForAction and Ark_GetKeyCodeForAction("pupille_special") or KEY_E
    if not code or code <= 0 then return end
    local bas = input.IsButtonDown(code)
    if bas and not enfonce then
        local focus = vgui.GetKeyboardFocus()
        -- appui pris par une technique en cours (sh_ark_touche_e.lua) : pas de soleil
        local prise = ARK_ToucheEPrise and ARK_ToucheEPrise(lp)
        if not (lp:IsTyping() or gui.IsConsoleVisible() or IsValid(focus) or prise) then
            net.Start("ArkTaiyogan_Soleil")
            net.SendToServer()
        end
    end
    enfonce = bas
end)


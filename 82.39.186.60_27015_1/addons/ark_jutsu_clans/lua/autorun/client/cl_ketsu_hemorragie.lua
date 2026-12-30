-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/client/cl_ketsu_hemorragie.lua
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

local EFFECT = {}
EFFECT.active = false
EFFECT.endTime = 0
EFFECT.mat = Material("slayn/arkaia/arkaia_chinoike/effect_3.png")

net.Receive("KETSU_HEMO_FX", function()
    local time = net.ReadFloat()
    EFFECT.endTime = CurTime() + time
    EFFECT.active = true
end)

-- Couleur du contour hoistee : un Color() par frame = bruit GC pour une
-- constante (OPTIMISATION.md §2).
-- 12/12/2026 (Toshi : « on voit tout le monde en rouge alors que les autres pupilles voient ennemi et allie ») : meme
-- regle que le Sharingan et le Byakugan, allie = meme faction (CharacterFaction), en bleu ; le reste en rouge.
local OUTLINE_COLOR = Color(180, 0, 0)
local OUTLINE_ALLIE = Color(80, 140, 255)
local allies, ennemis = {}, {}
local function MemeFaction(a, b)
    local fa = a:GetNWString("CharacterFaction", "")
    return fa ~= "" and fa == b:GetNWString("CharacterFaction", "")
end

-- Plafond de joueurs contoures par frame. Chaque entree = un DrawModel dans
-- le RT de CustomOutline, sans frustum cull ni test de profondeur (XRay) :
-- en guerre a 60 joueurs en portee, c'est 60 corps redessines par frame, hors
-- ecran et derriere les murs compris, chacun rejouant les hooks
-- Pre/PostPlayerDraw. Meme regle que le plafond des halos (§4 bis) : on garde
-- les N plus proches, de pres rien ne change, seuls les contours au-dela du
-- Ne joueur le plus proche disparaissent. Le contour est une information de
-- perception (a travers les murs), pas un cosmetique : le N reste tunable
-- cote client, 0 = illimite.
local maxCountCvar = CreateClientConVar("ark_ketsu_outline_max", "16", true, false,
    "Nombre max de joueurs contoures par le Ketsuryugan (N plus proches). 0 = illimite.", 0, 64)

-- Table reutilisee d'une frame a l'autre (tronquee en place) : RenderOutline
-- la consomme dans PostDrawTranslucentRenderables du MEME FrameNumber, on ne
-- la partage donc jamais avec le rendu de la frame precedente. Meme pattern
-- que cl_sharingan_aura.lua. `dists` tient le carre des distances en
-- parallele pour l'insertion bornee.
local targets = {}
local dists   = {}

hook.Add("PreDrawTranslucentRenderables", "Ketsu_BloodVision", function(bDepth, bSky)
    -- Les passes profondeur/skybox ne demandent pas de contours.
    if bDepth or bSky then return end
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:GetNWBool("KetsuryuganActive", false) then return end

    -- Portee lue depuis le NWFloat (tunable au panel), plus figee a 1500.
    local range = tonumber(ply:GetNWFloat("Ketsu_VisionRange", 0)) or 0
    if range <= 0 then range = 3000 end

    local myPos    = ply:GetPos()
    local maxSqr   = range * range
    local maxCount = maxCountCvar:GetInt()
    if maxCount <= 0 then maxCount = math.huge end
    local n = 0

    -- Insertion bornee : la liste reste triee par distance croissante et ne
    -- depasse jamais maxCount. Pas de table candidate ni de table.sort par
    -- frame : au plus 60 candidats pour 16 places, le decalage en place coute
    -- moins qu'une allocation.
    for _, v in player.Iterator() do
        if v ~= ply and IsValid(v) and v:Alive() and not (ARK_MondeCache and ARK_MondeCache(v, ply)) then
            local dsq = v:GetPos():DistToSqr(myPos)
            if dsq <= maxSqr and (n < maxCount or dsq < dists[n]) then
                -- Position d'insertion : on remonte depuis la fin en decalant
                -- les plus lointains d'un cran.
                local i = (n < maxCount) and (n + 1) or n
                while i > 1 and dists[i - 1] > dsq do
                    targets[i] = targets[i - 1]
                    dists[i]   = dists[i - 1]
                    i = i - 1
                end
                targets[i] = v
                dists[i]   = dsq
                if n < maxCount then n = n + 1 end
            end
        end
    end
    for i = n + 1, #targets do targets[i] = nil end

    -- La cle de groupe evite les contours dupliques entre les vues ; la liste
    -- (eventuellement vide) est passee telle quelle pour que le groupe suive.
    local nA, nE = 0, 0
    for i = 1, n do
        local v = targets[i]
        if MemeFaction(ply, v) then nA = nA + 1 allies[nA] = v else nE = nE + 1 ennemis[nE] = v end
    end
    for i = nA + 1, #allies do allies[i] = nil end
    for i = nE + 1, #ennemis do ennemis[i] = nil end
    if CustomOutline then
        CustomOutline.AddOutline(ennemis, OUTLINE_COLOR, "Ketsu.Targets")
        CustomOutline.AddOutline(allies, OUTLINE_ALLIE, "Ketsu.Allies")
    end
end)

hook.Add("HUDPaint", "Ketsu_HemoFX", function()
    -- Un QTE ouvert doit se lire : cet effet attend sa fermeture (voir ARK_FX).
    if ARK_QTE and ARK_QTE.IsActive and ARK_QTE.IsActive() then return end
    if not EFFECT.active then return end
    if CurTime() > EFFECT.endTime then
        EFFECT.active = false
        return
    end

    surface.SetDrawColor(255, 255, 255, 180)
    surface.SetMaterial(EFFECT.mat)
    surface.DrawTexturedRect(0, 0, ScrW(), ScrH())
end)

-- 25/12/2026 (Toshi : « fais que le E des pupilles Chinoike fonctionne comme celui des Mugen, je suis obligee d'avoir
-- la pupille en main ») : l'appui passait par PlayerBindPress sur "+use", et seulement en mode jutsu (ARK_COMBAT.JutsuMode,
-- la pupille en main). Il suit maintenant le saut Mugen (sub_soryugan.lua) : la touche "Action de pupille" des reglages
-- (pupille_special, E par defaut), lue a chaque image, des que la pupille est ouverte, quoi qu'on ait en main. Pas pendant
-- qu'on tape ; une technique en cours qui tient E passe avant (sh_ark_touche_e.lua).
local hemoAppui, hemoEnvoi = false, 0
hook.Add("Think", "Ketsu_Hemo_E", function()
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:GetNWBool("KetsuryuganActive", false) then
        hemoAppui = false
        return
    end
    local touche = Ark_GetKeyCodeForAction and Ark_GetKeyCodeForAction("pupille_special")
    if not touche or lp:IsTyping() or gui.IsConsoleVisible() or IsValid(vgui.GetKeyboardFocus()) then
        hemoAppui = false
        return
    end
    if not input.IsButtonDown(touche) then
        hemoAppui = false
        return
    end
    if hemoAppui then return end
    hemoAppui = true
    if ARK_ToucheEPrise and ARK_ToucheEPrise(lp) then return end
    if CurTime() - hemoEnvoi < 0.2 then return end
    hemoEnvoi = CurTime()
    net.Start("KETSU_HEMO_USE")
    net.SendToServer()
end)


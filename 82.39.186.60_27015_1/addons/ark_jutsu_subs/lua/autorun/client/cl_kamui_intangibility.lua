-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_kamui_intangibility.lua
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

local NW_KEY = "Ark_KamuiIntangActive"

-- table reutilisee (zero alloc par frame)
local kamuiIntangColorTab = {
    ["$pp_colour_addr"]       = 0,
    ["$pp_colour_addg"]       = 0,
    ["$pp_colour_addb"]       = 0,
    ["$pp_colour_brightness"] = 0,
    ["$pp_colour_contrast"]   = 1,
    ["$pp_colour_colour"]     = -1,
    ["$pp_colour_mulr"]       = 0,
    ["$pp_colour_mulg"]       = 0,
    ["$pp_colour_mulb"]       = 0,
}

hook.Add("RenderScreenspaceEffects", "Ark_KamuiIntang_ColorInvert", function()
    if not LocalPlayer():GetNWBool(NW_KEY, false) then return end
    DrawColorModify(kamuiIntangColorTab)
end)

hook.Remove("PreDrawHalos", "ARK_HaloPlayerDamage")

hook.Add("PrePlayerDraw", "Ark_KamuiIntang_BodyHide", function(ply)
    if ply:GetNWBool(NW_KEY, false) then
        return true
    end
end)

-- (Un PostPlayerDraw « masqueur de tete » vivait ici. Il ne tournait JAMAIS
-- dans son cas : le PrePlayerDraw ci-dessus renvoie true, le moteur ne dessine
-- pas le joueur et n'appelle pas PostPlayerDraw. Il ne coutait que pour tous
-- les autres joueurs, a chaque passage de dessin. Retire le 27/09/2026 ; le
-- hook.Remove nettoie aussi un rechargement a chaud.)
hook.Remove("PostPlayerDraw", "Ark_KamuiIntang_HeadHide")

ARK_FxScan = ARK_FxScan or {}
ARK_FxScan._pending = ARK_FxScan._pending or {}
local function _fxstub(k) return function(...) table.insert(ARK_FxScan._pending, {kind=k, args={...}}) end end
ARK_FxScan.RegisterBool = ARK_FxScan.RegisterBool or _fxstub("bool")

local kamuiIntangActive = {}
-- LE RETOUR EST IMMEDIAT, PAS AU PROCHAIN TIC DE DEUX SECONDES.
--
-- Pendant l'invisibilite, le joueur n'est pas dessine : le hook par image qui
-- fait autorite sur la visibilite de la tete ne tourne donc PAS, et en sortant
-- il ne reprend la main qu'une fois le joueur redessine. Le seul filet restant
-- etait le timer de deux secondes — d'ou la tete qui tarde a revenir.
--
-- Le scan appelle ceci au tic ou le drapeau retombe, apres avoir vide son
-- ensemble : la boucle de masquage est deja arretee, les deux ne se battent pas.
local function KamuiIntangRendreLaTete(ply)
    if not IsValid(ply) then return end
    -- On ne rallume que si rien d'autre ne demande le noir. Les etats qui ne
    -- laissent pas de trace lisible ici (mode staff, forme dragon, capture,
    -- palourde) sont recaches par le timer de deux secondes, comme aujourd'hui.
    if ply:GetNoDraw() or not ply:Alive() or ply:GetNWBool("Ark_HideHead", false) then return end
    local h = ply.ARKHead
    if not IsValid(h) then return end
    h:SetNoDraw(false)
    local poil = h.ArkCheveux
    if IsValid(poil) then poil:SetNoDraw(false) end
end

ARK_FxScan.RegisterBool(NW_KEY, kamuiIntangActive, function() end, KamuiIntangRendreLaTete)

hook.Add("Think", "Ark_KamuiIntang_ForcedNoDraw", function()
    if not next(kamuiIntangActive) then return end
    for ply in pairs(kamuiIntangActive) do
        if not IsValid(ply) then continue end
        if IsValid(ply.ARKHead) then ply.ARKHead:SetNoDraw(true) end
        for _, child in ipairs(ply:GetChildren()) do
            if IsValid(child) then child:SetNoDraw(true) end
        end
    end
end)


-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_ntc/sh_ark_ntc_veille.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- NATURES V2 : VEILLE DU MOTEUR DE LA CAGE DE FOUDRE (12/12/2026).
--
-- Le moteur de la cage (ark_ntc/) pose une vingtaine de crochets qui tournaient a chaque image ou a chaque tick, chez tous
-- les joueurs et sur le serveur, meme sans cage : Think (tick du moteur, particules, sons, acteurs, hitbox, persos : ce
-- dernier parcourt tous les joueurs a chaque tick serveur), Move et PrePlayerDraw (lectures NW2 par joueur), RenderScene,
-- ciel, HUDPaint, CalcView, EntityEmitSound (chaque son du jeu), OnEntityCreated (chaque entite creee).
-- Ils sont retires apres le chargement et ne sont poses que pendant une activite du moteur :
--   · serveur : un lancer (ARK_NTC.Lancer) ou un message du moteur vers les clients (R.Envoyer) ;
--   · client  : un message du moteur recu du serveur ;
-- puis retires DELAI s apres la derniere activite (l'instance d'une cage est detruite 30 s apres sa fin, message compris).
-- Pendant l'activite, rien ne change : memes crochets, meme ordre, meme image que le kit.
-- Restent permanents : evenements rares et sans boucle (deconnexion, arrivee, apparition, entite retiree, collision des murs).

local V = ARK_NTC.Veille or {}
ARK_NTC.Veille = V

V.DELAI = 45
V.ETAT = V.ETAT or { eveille = false, fin = 0, crochets = {} }
local E = V.ETAT

local COMMUNS = {
    { "Move", "ArkNT_Mouvement" },
    { "OnEntityCreated", "ArkNT_PNJ" },
    { "EntityEmitSound", "ArkNT_ChuteMuette" },
}
local SERVEUR = {
    { "Think", "ArkNT_TickServeur" },
    { "Think", "ArkNT_Acteurs" },
    { "Think", "ArkNT_Persos" },
    { "Think", "ArkNT_Hitbox" },
}
local CLIENT_ = {
    { "Think", "ArkNT_Tick" },
    { "Think", "ArkNT_Blueprints" },
    { "Think", "ArkNT_DestructionsReportees" },
    { "Think", "ArkNT_Particules" },
    { "Think", "ArkNT_Sons" },
    { "Think", "ArkNT_AOI" },
    { "Think", "ArkNT_Ecran" },
    { "RenderScene", "ArkNT_Vue" },
    { "RenderScene", "ArkNT_Ecran" },
    { "PreDrawSkyBox", "ArkNT_PasDansLeCiel" },
    { "PostDrawSkyBox", "ArkNT_PasDansLeCiel" },
    { "HUDPaint", "ArkNT_HUD" },
    { "CalcView", "ArkNT_Cinematique" },
    { "PlayerBindPress", "ArkNT_Molette" },
    { "InputMouseApply", "ArkNT_GelRotation" },
    { "PrePlayerDraw", "ArkNT_Lacet" },
}
V.LISTE = {}
for _, c in ipairs(COMMUNS) do V.LISTE[#V.LISTE + 1] = c end
for _, c in ipairs(SERVER and SERVEUR or CLIENT_) do V.LISTE[#V.LISTE + 1] = c end

-- apres le chargement du moteur : chaque crochet de la liste est garde puis retire (un crochet absent est ignore)
function V.Capturer()
    local t = hook.GetTable()
    for _, c in ipairs(V.LISTE) do
        local fn = t[c[1]] and t[c[1]][c[2]]
        if isfunction(fn) then
            E.crochets[#E.crochets + 1] = { c[1], c[2], fn }
            hook.Remove(c[1], c[2])
        end
    end
end

local function Verifier()
    if E.eveille and CurTime() >= E.fin then V.Endormir() end
end

function V.Eveiller()
    E.fin = CurTime() + V.DELAI
    if E.eveille then return end
    E.eveille = true
    -- PNJ crees pendant le sommeil (OnEntityCreated etait retire) : releves une fois
    local pnjs, EstPerso = ARK_NTC.PNJ, ARK_NTC.EstPerso
    if pnjs and EstPerso then
        for _, e in ents.Iterator() do
            if not e:IsPlayer() and EstPerso(e) then pnjs[e] = true end
        end
    end
    for _, c in ipairs(E.crochets) do hook.Add(c[1], c[2], c[3]) end
    timer.Create("ArkNTC_Veille", 5, 0, Verifier)
end

function V.Endormir()
    E.eveille = false
    timer.Remove("ArkNTC_Veille")
    for _, c in ipairs(E.crochets) do hook.Remove(c[1], c[2]) end
end

function V.Eveille() return E.eveille end

-- declencheurs : messages du moteur (serveur -> clients au serveur ; recus du serveur au client)
local R = ARK_NTC.Reseau
if SERVER then
    if R and R.Envoyer and not R.EnvoyerVeille then
        local Envoyer = R.Envoyer
        R.EnvoyerVeille = Envoyer
        R.Envoyer = function(...)
            V.Eveiller()
            return Envoyer(...)
        end
    end
else
    local recevoir = net.Receivers and net.Receivers["ark_nt"]
    if isfunction(recevoir) and not E.recepteur then
        E.recepteur = true
        net.Receive("ark_nt", function(len, ply)
            V.Eveiller()
            return recevoir(len, ply)
        end)
    end
end


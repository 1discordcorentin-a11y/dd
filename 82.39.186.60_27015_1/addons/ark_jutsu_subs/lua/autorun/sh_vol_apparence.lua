-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sh_vol_apparence.lua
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

-- VOL D'APPARENCE : ce que le serveur et le client partagent (refonte du 10/12/2026).
--   serveur : autorun/server/sub_vol_apparence.lua (prise, stock, transformation) ;
--   client  : autorun/client/cl_vol_apparence.lua (sortie, visage volé, fumée, caméra),
--             autorun/client/cl_vol_apparence_ecran.lua (choix du visage).
if SERVER then AddCSLuaFile() end

ARK_VOLAPP = ARK_VOLAPP or {}
local V = ARK_VOLAPP

V.JID = "sub_metamorphose_vol_apparence"
V.CLE_PRISE = V.JID .. "_prise"     -- recharge de la prise, à part de celle de la transformation

-- Temps des deux gestes (s). Ce sont ceux des animations : changer l'un oblige à changer l'autre.
-- Prise : la paume touche, le visage se décolle, le poing se ferme dessus.
V.PRISE = { contact = 0.30, arrache = 0.60, stocke = 0.80, fin = 1.10 }
-- Transformation : le visage apparaît dans la main, il est posé, le corps change sous la fumée, les mains s'ouvrent.
-- `libre` : le lanceur retrouve ses mouvements (la fin du geste se fond dans la marche).
V.TRANSFO = { visage = 0.40, couvert = 1.45, change = 1.65, decouvre = 1.80, revele = 1.95, libre = 2.70, fin = 3.00 }
-- Retour à son visage : la fumée d'abord, le corps change dessous.
V.RETOUR_DELAI = 0.28

V.FX_PRISE, V.FX_TRANSFO, V.FX_COUPE, V.FX_RETOUR = 1, 2, 3, 4
V.ECRAN_CHOISIR, V.ECRAN_REMPLACER = 1, 2
V.STOCK_BORNE = 5                   -- jamais plus, quel que soit le réglage : l'écran et le message sont faits pour ça

-- ── Corps figé le temps du geste ────────────────────────────────────────────
-- Les signes ordinaires laissent marcher. Ici le corps entier joue : il glisserait. Posé des deux côtés (la
-- prédiction du client fait le même calcul) ; le crochet n'existe que tant que quelqu'un est figé.
local FIGES = {}
local INTERDITS = bit.bnot(bit.bor(IN_JUMP, IN_DUCK, IN_SPEED))

local function Fige(ply, mv)
    local fin = FIGES[ply]
    if not fin then return end
    if CurTime() >= fin then V.Liberer(ply) return end
    mv:SetForwardSpeed(0)
    mv:SetSideSpeed(0)
    mv:SetUpSpeed(0)
    mv:SetButtons(bit.band(mv:GetButtons(), INTERDITS))
end

function V.Figer(ply, fin)
    if not IsValid(ply) then return end
    FIGES[ply] = fin
    hook.Add("SetupMove", "ArkVolApparence_Fige", Fige)
end

function V.Liberer(ply)
    FIGES[ply] = nil
    -- un joueur parti en plein geste ne garde pas le crochet en vie
    for p in pairs(FIGES) do if not IsValid(p) then FIGES[p] = nil end end
    if next(FIGES) == nil then hook.Remove("SetupMove", "ArkVolApparence_Fige") end
end

function V.EstFige(ply)
    local fin = FIGES[ply]
    return fin ~= nil and CurTime() < fin
end


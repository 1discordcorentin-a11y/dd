-- oink.industries
-- lua source: addons/ark_battle/lua/ark_battle/cl_tab.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- LE TAB PENDANT LA PARTIE. 18/12/2026 19:44, Slayn : « Je voulais garder le menu qu'il y avait de base, sauf que tu
-- le retravailles pour qu'on puisse voir qui a quelle carte à côté ». Le TAB du serveur (ark_tab/cl_ark_tab.lua) se
-- dessine lui-même, avec son cadre et ses lignes ; ce fichier ne lui donne que les chiffres de la partie, par
-- ARK_TAB_JEU. Les données viennent du tableau de la page (cl_pages.lua), demandé au plus toutes les 1,6 s.

if not CLIENT then return end

local BN = ARK_BATTLE
local C, PH = BN.C, BN.PHASE

local prochaine, version = 0, 0
local VIDE = {}

ARK_TAB_JEU = ARK_TAB_JEU or {}
local T = ARK_TAB_JEU
T.Montrer, T.Cacher = nil, nil          -- l'ancien panneau à part est retiré : le TAB du serveur s'ouvre toujours

--- Vrai pendant le combat, pour un participant : le TAB montre alors la partie au lieu des villages.
function T.Actif() return BN.JeJoue() and C.phase == PH.COMBAT end

--- À appeler quand le TAB se rafraîchit : demande le tableau au serveur au plus toutes les 1,6 s.
function T.Demander()
    local rt = RealTime()
    if rt > prochaine then prochaine = rt + 1.6 BN.DemanderTableau() end
end

--- Change à chaque tableau reçu : le TAB refait ses lignes quand elle bouge.
function T.Version() return version end

--- Les deux camps, Konoha puis Kiri. Chaque camp : { nom = "KONOHA", score, mien, joueurs = { … } } ; chaque joueur :
--- { ent, nom, niv, elims, aides, morts, la, moi, cartes = { numéros, les plus rares d'abord } }. Tables neuves :
--- à appeler au rafraîchissement du TAB, jamais à chaque image.
function T.Camps()
    local J = BN.TabJoueurs and BN.TabJoueurs() or VIDE
    local camps = {}
    for v = 1, 2 do
        local l = {}
        for i, j in ipairs(J[v] or VIDE) do
            l[i] = { ent = j.ent, nom = BN.NomDe(j.ent), niv = j.niv, elims = j.elims, aides = j.aides, morts = j.morts,
                la = j.la, moi = j.moi, cartes = j.cartes or VIDE }
        end
        camps[v] = { nom = BN.Majuscules(BN.VILLAGES[v]), score = C.score[v] or 0, mien = C.camp == v, joueurs = l }
    end
    return camps
end

--- L'objectif de la partie, et les secondes qui restent.
function T.Objectif() return C.objectif or 0 end
function T.Reste() return math.max(0, math.ceil((C.fin or 0) - CurTime())) end

--- Le nom d'une carte et la couleur de sa rareté (pour la bulle au survol).
function T.Carte(num)
    local c = BN.Cartes[num]
    if not c then return nil end
    return c.nom, BN.RARE[c.r] or BN.RARE[1]
end

--- Une carte en icône carrée `t` x `t` : un liseré de la couleur de sa rareté, puis le haut de son image.
function T.DessinerCarte(num, x, y, t)
    local c = BN.Cartes[num]
    if not c then return end
    local rar = BN.RARE[c.r] or BN.RARE[1]
    local b = math.max(1, math.floor(t / 14))
    surface.SetDrawColor(rar.r, rar.g, rar.b, 255)
    surface.DrawRect(x, y, t, t)
    local img = BN.Image("c/" .. c.id)
    if img then
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(img)
        -- la texture (256 x 512) vient d'une image 2 x 3 étirée : ce cadre-ci est un carré de l'image, dans son haut
        surface.DrawTexturedRectUV(x + b, y + b, t - b * 2, t - b * 2, 0.1, 0.03, 0.9, 0.563)
    end
end

--- La fiche d'une carte, pour le survol : { num, nom, col (rareté), rarete (mot), phrase (vraies valeurs du panel) }.
--- Table neuve : à appeler au rafraîchissement du TAB, jamais à chaque image.
--- Une carte à touche (t = true) dit aussi sa touche et sa recharge (valeur b) : `active`, `recharge`.
function T.Fiche(num)
    local c = BN.Cartes[num]
    if not c then return nil end
    local f = { num = num, nom = c.nom, col = BN.RARE[c.r] or BN.RARE[1], rarete = BN.Majuscules(BN.RARETES[c.r] or ""), phrase = BN.Phrase(c.id) }
    if c.t then
        -- la touche réglée par le joueur, clic molette par défaut (Slayn, 18/12)
        f.active = "ACTIVE · " .. (BN.ToucheAction and BN.ToucheAction() or "CLIC MOLETTE")
        f.recharge = "Recharge : " .. string.gsub(tostring(BN.V(c.id, "b")), "%.", ",") .. " s"
    end
    return f
end

--- Le pied du panneau « MES CARTES » : les deux commandes de la partie (elles étaient sur la page F4).
function T.Pied()
    return "Sortir de la partie : " .. BN.COMMANDE .. " quitter", "Volume : " .. BN.COMMANDE .. " son 50"
end

--- Mes cartes, déjà reçues (NET.CARTES) : { { num, fois }, … }, les plus rares d'abord. Rien ne part sur le réseau.
function T.MesCartes()
    local l = {}
    for _, e in ipairs(C.cartes or VIDE) do
        local c = e[1]
        if c then l[#l + 1] = { num = c.num, fois = e[3] or 1, r = c.r, nom = c.nom } end
    end
    table.sort(l, function(a, b) if a.r ~= b.r then return a.r > b.r end return a.nom < b.nom end)
    return l
end

-- Ce que mes cartes posent en permanence, comme le serveur (cartes/sv_force.lua, sv_pacte.lua, sv_evolution.lua) :
-- { champ, clé de valeur, signe }. Les cartes à condition (sous X % de vie, immobile, seul…) n'y sont pas.
local PERMANENTES = {
    pas_leger = { { "vit", "a" } }, peau_tannee = { { "resist", "a" } }, poing_lourd = { { "phys", "a" } },
    sceau_affute = { { "jutsu", "a" } }, mains_rapides = { { "cdr", "a" } }, souffle_profond = { { "regenCk", "a" } },
    sang_vif = { { "regen", "a" } }, econome = { { "cout", "a" } }, soif_combat = { { "vol", "a" } },
    corps_elite = { { "vit", "a" }, { "tous", "a" }, { "resist", "a" }, { "cdr", "a" } },
    montagne = { { "resist", "a" }, { "vit", "b", -1 } }, voie_poing = { { "phys", "a" }, { "jutsu", "b", -1 } },
    voie_sceau = { { "jutsu", "a" }, { "phys", "b", -1 } }, fievre = { { "cdr", "a" }, { "regen", "b", -1 } },
    verre = { { "tous", "a" }, { "vuln", "b" } }, grand_feu = { { "tous", "a" } }, nuit_de_sang = { { "vol", "a" } },
}
local CUMUL = { pas_leger = true, peau_tannee = true, poing_lourd = true, sceau_affute = true, mains_rapides = true,
    souffle_profond = true, sang_vif = true, econome = true, soif_combat = true, corps_elite = true }

-- un pourcentage lisible : « +12 % », « -4,5 % », virgule française
local function Pc(v, suffixe)
    v = math.floor(v * 10 + (v >= 0 and 0.5 or -0.5)) / 10
    local s = (string.gsub(tostring(v), "%.", ","))
    return (v > 0 and "+" or "") .. s .. (suffixe or " %")
end

--- Mon relevé : le total de mes cartes et du sous-nombre, sous les plafonds du panel (comme sv_plafonds.lua), puis
--- mon niveau et mon XP. { stats = { { mot, valeur }, … }, niv, xp, cout }. Tout est déjà connu du client : NET.CARTES,
--- NET.MOI et les valeurs du panel. Table neuve : au rafraîchissement du TAB seulement.
function T.MesStats()
    local s = { tous = 0, phys = 0, jutsu = 0, resist = 0, vuln = 0, vit = 0, cdr = 0, cout = 0, vol = 0, regen = 0, regenCk = 0 }
    local pacte = false
    for _, e in ipairs(C.cartes or VIDE) do
        local c = e[1]
        local p = c and PERMANENTES[c.id]
        if p then
            local n = CUMUL[c.id] and (e[3] or 1) or 1
            for _, q in ipairs(p) do s[q[1]] = s[q[1]] + n * (q[3] or 1) * BN.V(c.id, q[2]) end
            if c.id == "verre" then pacte = true end
        end
    end
    local sursaut = C.moi and C.moi.sursaut or 0
    s.tous, s.resist = s.tous + sursaut, s.resist + sursaut
    local R = BN.R
    local plafond = R("battle_plafond_degats")
    if pacte then plafond = math.max(plafond, R("battle_plafond_pacte")) end
    local function Deg(g) return math.max(-80, math.min(plafond, s.tous + s[g])) end
    local subis = (1 - math.min(R("battle_plafond_resist"), math.max(0, s.resist)) / 100) * (1 + math.max(0, s.vuln) / 100)
    local l = {}
    local dj, dp = Deg("jutsu"), Deg("phys")
    if math.abs(dj - dp) < 0.05 then l[#l + 1] = { "Dégâts", Pc(dj) }
    else l[#l + 1] = { "Techniques", Pc(dj) } l[#l + 1] = { "Corps à corps", Pc(dp) } end
    l[#l + 1] = { "Résistance", Pc((1 - subis) * 100) }
    l[#l + 1] = { "Vitesse", Pc(math.max(-50, math.min(R("battle_plafond_vitesse"), s.vit))) }
    l[#l + 1] = { "Recharge", Pc(math.min(R("battle_plafond_recharge"), math.max(0, s.cdr))) }
    l[#l + 1] = { "Vie rendue", Pc(math.max(-5, math.min(R("battle_plafond_regen"), s.regen)), " %/s") }
    l[#l + 1] = { "Chakra rendu", Pc(math.max(0, math.min(10, s.regenCk)), " %/s") }
    if s.vol > 0 then l[#l + 1] = { "Vol de vie", Pc(math.min(R("battle_plafond_vol"), s.vol)) } end
    if s.cout > 0 then l[#l + 1] = { "Chakra en moins", Pc(math.min(R("battle_plafond_cout"), s.cout)) } end
    local m = C.moi or VIDE
    return { stats = l, niv = m.niv or 1, xp = m.xp or 0, cout = math.max(1, m.cout or 1), sursaut = sursaut }
end

function BN.TabChange() version = version + 1 end


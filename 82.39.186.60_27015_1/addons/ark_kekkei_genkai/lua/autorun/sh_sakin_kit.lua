-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/sh_sakin_kit.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn
-- ───────────────────────────────────────────────────────────────
--
-- SAKIN : ce que les techniques du kit partagent (cadre : Refonte Sakin/CADRE_KIT_SAKIN.md).
-- Lu avant tout autorun/server et autorun/client.

SAKIN = SAKIN or {}
SAKIN.KG = "Sakin"

-- Chronologie du Cercueil d'Or, en secondes. La main d'or court d'abord (sa duree, sa vitesse et sa prise sont au
-- panel) ; `prise` est l'instant du contact, et tout ce qui suit se compte comme s'il etait tombe a cette heure-la.
-- Le serveur tient la victime, le client dessine : les deux lisent CES valeurs.
SAKIN.CERCUEIL = {
    rampe0 = 0.25,      -- la main quitte le lanceur
    geste = 0.7,        -- le lanceur retrouve ses mouvements
    prise = 1.2,        -- l'or saisit
    spirale = 2.15,     -- les filets ont gagne la tete
    leve0 = 2.0, leve1 = 2.95,
    gonfle0 = 2.3,
    sphere0 = 2.62, sphere1 = 3.0,   -- la sphere se ferme : l'ecrasement est permis
    serre = 0.6,        -- compression avant l'eclatement
    hauteur = 105,      -- montee de la victime (u)
}

-- Le Sablier d'Or : 10 m de haut, dresse devant le lanceur. Temps en secondes.
SAKIN.SABLIER = { haut = 400, rayon = 132, monte = 1.2, chute = 1.4 }

-- La Pyramide du Roi : formes en unites (40 u = 1 m), temps en secondes depuis le lancer.
-- 10 gradins de 60 u, retrait de 64 u : la rampe d'escalier fait 43 degres, praticable a pied.
SAKIN.PYRAMIDE = { n = 10, h = 60, retrait = 64, base = 770, esc = 78,
    prof = 6,               -- gradins caches sous le pied : ils rattrapent le terrain qui descend
    mur = 480,              -- sous le dernier gradin cache, un mur droit descend encore d'autant
    annonce = 0.8, monte = 2.4, chute = 1.6,
    onde = 1.5,             -- l'avalanche va du pied a sa portee en ce temps
    vague = 260,            -- hauteur de l'avalanche (u) : un saut ne suffit pas, un saut de chakra passe
    tombeau = 2,            -- Tombeau du Roi (combo avec le Cercueil) : elle monte tant de fois plus vite
    -- Le bras de sable : il se gonfle, vise, se verrouille `verrou` s avant de frapper, puis ramene au sol.
    BRAS = { annonce = 0.7, verrou = 0.35, vol = 0.55, avance = 420, air = 90, tire = 1100, tireMax = 2.2 },
    -- Le Roi au sommet (sakin_roi.lua) : ses quatre touches, ses obelisques, son soleil.
    -- Portees, rayons, delais et degats sont dans la config (panel) ; ici, les formes et l'image.
    ROI = { sort = 1.15,                                -- un sceau se perd a portee x sort
        fige = 0.35, haut = 220,                        -- bras du Roi : ombre figee avant l'impact, hauteur prise
        balaye = 0.5,                                   -- revers : temps du passage
        chute = 1.6, soleilFige = 0.45, soleilZ = 700,
        obelisque = 900, leve = 1.2,
        oeil = 230, recul = 1150 },                     -- la vue du Roi : au-dessus du sommet, puis en arriere (u)
}
do
    local PY = SAKIN.PYRAMIDE
    PY.haut = PY.n * PY.h
    PY.pied = PY.base + PY.retrait           -- demi-largeur au pied des escaliers
    local floor, max, min, abs = math.floor, math.max, math.min, math.abs

    PY.rayon = PY.pied + PY.prof * PY.retrait        -- demi-largeur, gradins caches compris

    --- Hauteur de la pierre au point (x, y) du repere de la pyramide, comptee depuis le pied (negative
    --- sur les gradins caches). nil hors de l'emprise.
    function PY.Surface(x, y)
        local ax, ay = abs(x), abs(y)
        local r, t = max(ax, ay), min(ax, ay)
        if r > PY.rayon then return nil end
        local z
        if r <= PY.base + PY.prof * PY.retrait then z = min(PY.n, floor((PY.base - r) / PY.retrait) + 1) * PY.h end
        if t <= PY.esc + 28 then
            local e = min(PY.haut, (PY.pied - r) / PY.retrait * PY.h)
            z = z and max(z, e) or e
        end
        return z
    end

    --- D'ou le Roi voit et vise : au-dessus du sommet `x, y, z`, sous un plafond s'il y en a un. Meme point pour sa camera
    --- (cl_sakin_9_roi.lua) et pour ses ordres (sakin_roi.lua) : ce qui est au centre de l'ecran est ce qui est frappe.
    local trOeil = { mask = MASK_SOLID_BRUSHONLY }
    function PY.Oeil(x, y, z)
        trOeil.start, trOeil.endpos = Vector(x, y, z + 40), Vector(x, y, z + PY.ROI.oeil)
        local tr = util.TraceLine(trOeil)
        return tr.Hit and Vector(x, y, max(z + 40, tr.HitPos.z - 20)) or tr.HitPos
    end

    --- Lances du desert, quand le panel en demande plusieurs : la n-ieme (1..nb-1) autour de la premiere, assez loin pour se
    --- lire a part. Meme calcul au serveur (degats) et chez les joueurs (dessin) ; seules les hauteurs passent par le reseau.
    PY.LANCES_MAX = 8
    function PY.LanceAutour(n, nb, tour, r)
        local a, d = tour + n / (nb - 1) * math.pi * 2, max(90, r * 1.7)
        return math.cos(a) * d, math.sin(a) * d
    end

    --- Temps du lancer ecoule, vu par ses formes : `vite` fois plus vite jusqu'a ce qu'elle soit debout (Tombeau du Roi).
    function PY.Temps(t, vite)
        if vite == 1 then return t end
        local monte = PY.annonce + PY.monte
        return t * vite < monte and t * vite or t + monte - monte / vite
    end

    --- Part sortie du sol (0..1), t secondes apres le lancer.
    function PY.Montee(t)
        local k = max(0, min(1, (t - PY.annonce) / PY.monte))
        return k * k * (3 - 2 * k)
    end
end

-- La Phalange d'Or : des soldats de 4 m, places selon le terrain et la menace (sakin_phalange.lua). Unites et secondes.
-- ATTAQUE et DEFENSE : l'angle ou chacun aimerait se tenir, en degres depuis la menace (positif a gauche).
SAKIN.PHALANGE = { leve = 1.0, chute = 1.3, sort = 0.5, plonge = 0.35, arme = 0.35, nappe = 560,
    ATTAQUE = { 26, -34, 98, -112 }, DEFENSE = { 58, -72, 176, -8 } }
do
    local PH = SAKIN.PHALANGE
    local trSol = { mask = MASK_SOLID_BRUSHONLY }
    --- Hauteur du sol sous un point, ou nil.
    function PH.Sol(x, y, z, monte, descend)
        trSol.start, trSol.endpos = Vector(x, y, z + monte), Vector(x, y, z - descend)
        local tr = util.TraceLine(trSol)
        if tr.Hit and not tr.StartSolid and tr.HitNormal.z > 0.6 then return tr.HitPos.z end
    end

    -- Garde royale : cercle autour de la Pyramide (u), points du releve, vitesse de la ronde (u/s).
    PH.RONDE = { rayon = 1160, points = 72, vitesse = 250 }
    local TAU = math.pi * 2

    --- Releve du cercle de la garde. `pres` vaut 0 la ou il n'y a pas de sol sur : le soldat y passe sous le sable.
    function PH.Anneau(cx, cy, sol)
        local R, z, sur, pres, n = PH.RONDE, {}, {}, {}, 0
        local h = sol
        for j = 0, R.points - 1 do
            local a = j / R.points * TAU
            local q = PH.Sol(cx + math.cos(a) * R.rayon, cy + math.sin(a) * R.rayon, h, 140, 260)
            h, sur[j] = q or h, q ~= nil
            z[j] = h
            if q then n = n + 1 end
        end
        for j = 0, R.points - 1 do
            pres[j] = sur[j] and sur[(j + 1) % R.points] and sur[(j - 1) % R.points] and 1 or 0
        end
        return { z = z, pres = pres, part = n / R.points }
    end

    --- Place d'un soldat en ronde : x, y, z, sa direction, et s'il y a un sol sur.
    function PH.Ronde(h, now)
        local R = PH.RONDE
        local a = (h.phi + R.vitesse / R.rayon * (now - h.t0)) % TAU
        local f = a / TAU * R.points
        local j = math.floor(f) % R.points
        local u, j2 = f - math.floor(f), (j + 1) % R.points
        local c, s, an = math.cos(a), math.sin(a), h.anneau
        return h.cx + c * R.rayon, h.cy + s * R.rayon, an.z[j] + (an.z[j2] - an.z[j]) * u, c, s, an.pres[j] + (an.pres[j2] - an.pres[j]) * u > 0.5
    end
end

-- Le passif, Memoire du Sable : rayon (u), traces gardees (s), age minimal (s), silhouettes au plus,
-- appui sur E (s), attente entre deux lectures (s), ecart de hauteur (u).
SAKIN.MEMOIRE = { rayon = 700, duree = 60, age = 10, max = 8, appui = 1, recharge = 45, hauteur = 220 }

-- La Main du Desert. Unites et secondes. `delai` : temps laisse a l'allie pour descendre avant tout lancer.
SAKIN.MAIN = { leve = 0.8, delai = 1, haut = 130, rayon = 78, chute = 1.1, prise = 105, lutte = 0.6, apex = 230, mini = 200 }
do
    local MA = SAKIN.MAIN
    local tr = { mins = Vector(-17, -17, 0), maxs = Vector(17, 17, 72), mask = MASK_PLAYERSOLID,
        filter = function(e) return not (e:IsPlayer() or e:GetClass() == "ent_sakin_gradin" or e:GetClass() == "ent_sakin_soldat") end }

    --- Vitesse de depart pour aller de `a` a `b` en cloche, et le temps de vol.
    function MA.Arc(a, b, g)
        local haut = math.max(a.z, b.z) + MA.apex
        local vz = math.sqrt(2 * g * (haut - a.z))
        local t = vz / g + math.sqrt(2 * (haut - b.z) / g)
        return Vector((b.x - a.x) / t, (b.y - a.y) / t, vz), t
    end

    --- Suit le vol avec la taille d'un joueur. Rend le point d'arrivee, ou nil si l'arrivee n'est pas
    --- sure ; `pts`, si donnee, recoit le chemin. Un mur arrete le vol : on tombe a son pied.
    function MA.Vol(a, v, g, pts)
        local x, y, z, vx, vy, vz, dt = a.x, a.y, a.z, v.x, v.y, v.z, 0.05
        for i = 1, 140 do
            local nx, ny, nz = x + vx * dt, y + vy * dt, z + vz * dt - 0.5 * g * dt * dt
            tr.start, tr.endpos = Vector(x, y, z), Vector(nx, ny, nz)
            local r = util.TraceHull(tr)
            if r.StartSolid then return nil end
            if r.Hit then
                local n = r.HitNormal
                if n.z > 0.7 then
                    if bit.band(util.PointContents(r.HitPos + Vector(0, 0, 40)), CONTENTS_WATER) ~= 0 then return nil end
                    return r.HitPos
                end
                if n.z < -0.3 then return nil end                  -- un plafond : le vol serait casse
                nx, ny, nz = r.HitPos.x + n.x, r.HitPos.y + n.y, r.HitPos.z
                vx, vy = 0, 0
            end
            x, y, z, vz = nx, ny, nz, vz - g * dt
            if pts then pts[#pts + 1] = Vector(x, y, z) end
        end
    end

    --- Le point vise par le lanceur, ramene a la portee, pose sur le sol. nil : rien dessous.
    function MA.But(oeil, dir, centre, portee)
        local t = util.TraceLine({ start = oeil, endpos = oeil + dir * 6000, mask = MASK_SOLID_BRUSHONLY })
        local d = t.HitPos - centre
        local h = math.sqrt(d.x * d.x + d.y * d.y)
        if h < MA.mini then return nil end
        local k = math.min(1, portee / h)
        local p = Vector(centre.x + d.x * k, centre.y + d.y * k, (k < 1 and math.min(t.HitPos.z, centre.z + 500) or t.HitPos.z) + 60)
        local s = util.TraceLine({ start = p, endpos = p - Vector(0, 0, 1500), mask = MASK_SOLID_BRUSHONLY })
        if s.StartSolid or not s.Hit then return nil end
        return s.HitPos + Vector(0, 0, 4)
    end
end

-- Techniques du kit dont les mudras eveillent l'or (sakin_eveil.lua, cl_sakin_4_eveil.lua).
SAKIN.EVEIL = { sakin_vague = true, sakin_nuage = true, sakin_armure = true, sakin_trap = true, sakin_golem = true }

-- E est partagee avec le coup special du sabre et les pupilles (sh_ark_touche_e.lua). Sur le trone, rien d'autre que
-- la pyramide ne part, quelle que soit la touche. Le nuage et les ordres aux gardes ne reservent que l'appui sur E :
-- cote joueur seulement, la touche enfoncee ; un coup special ou une pupille mis ailleurs partent normalement.
ARK_TOUCHE_E = ARK_TOUCHE_E or {}
ARK_TOUCHE_E.sakin_trone = function(ply) return ply:GetNWBool("Ark_SakinTrone", false) end
if CLIENT then
    local function Appui()
        local code = input.GetKeyCode(input.LookupBinding("+use") or "e")
        return code ~= nil and code > 0 and input.IsButtonDown(code)
    end
    ARK_TOUCHE_E.sakin_nuage = function(ply) return ply:GetNWBool("Ark_IsFlyingSakin", false) and Appui() end
    ARK_TOUCHE_E.sakin_phalange = function() return SAKIN_PHALANGE ~= nil and SAKIN_PHALANGE.Commande ~= nil and SAKIN_PHALANGE.Commande() and Appui() end
end

if CLIENT then return end

--- Le joueur est-il un porteur du Sakin ?
function SAKIN.EstSakin(ply)
    return IsValid(ply) and ply:IsPlayer() and ply.Ark_Kekkeigenkai == SAKIN.KG
end

--- Un vrai allie. ARK_AlliesProteges veut dire « ne pas toucher » : il est vrai aussi entre deux joueurs qu'une regle separe.
function SAKIN.Ami(a, b)
    return a == b or (ARK_AlliesProteges ~= nil and ARK_AlliesProteges(a, b) == true
        and not (ARK_InteractionInterdite and ARK_InteractionInterdite(a, b)))
end

--- En combat : un coup donne ou recu il y a peu (la posture ne compte pas : tout lancer la demande).
function SAKIN.SeBat(e)
    return e:GetNWBool("Ark_InCombat", false) or (ARK_AFrappeRecemment ~= nil and ARK_AFrappeRecemment(e))
end

--- Aucun mur de la map entre ce point et ce joueur.
local trVue = { mask = MASK_SOLID_BRUSHONLY }
function SAKIN.Vue(depuis, e)
    trVue.start, trVue.endpos = depuis, e:WorldSpaceCenter()
    return not util.TraceLine(trVue).Hit
end

--- Minuterie d'une technique : `suivre(objet)` a chaque pas. Une erreur, d'ici ou d'un autre systeme appele en route, ferme
--- la technique par `finir(objet)` au lieu de la laisser en place pour toujours.
function SAKIN.Minuter(nom, pas, suivre, objet, finir)
    timer.Create(nom, pas, 0, function()
        local ok, err = pcall(suivre, objet)
        if ok then return end
        timer.Remove(nom)
        ErrorNoHalt("[SAKIN] " .. nom .. " fermee : " .. tostring(err) .. "\n")
        ok, err = pcall(finir, objet)
        if not ok then ErrorNoHalt("[SAKIN] " .. nom .. ", fin : " .. tostring(err) .. "\n") end
    end)
end

-- Chaque technique range ici sa fonction de fin : fn(ply, quitte), `quitte` vrai a la deconnexion. Elle est idempotente et accepte
-- un joueur deja invalide (deconnexion).
SAKIN.Nettoyeurs = SAKIN.Nettoyeurs or {}

function SAKIN.Nettoyer(ply, quitte)
    if ply == nil then return end
    for nom, fn in pairs(SAKIN.Nettoyeurs) do
        local ok, err = pcall(fn, ply, quitte)
        if not ok then ErrorNoHalt("[Sakin] nettoyage " .. tostring(nom) .. " : " .. tostring(err) .. "\n") end
    end
end

hook.Add("PlayerDeath", "Sakin_Kit_Mort", function(ply) SAKIN.Nettoyer(ply) end)
hook.Add("PlayerSilentDeath", "Sakin_Kit_Mort", function(ply) SAKIN.Nettoyer(ply) end)
hook.Add("ARK_OnCharacterSelected", "Sakin_Kit_Perso", function(ply) SAKIN.Nettoyer(ply) end)
-- Nom sans prefixe ARK_ : le planificateur de deconnexion differe ces crochets-la et leur
-- passe un joueur deja invalide.
hook.Add("PlayerDisconnected", "SakinKit_Quitte", function(ply) SAKIN.Nettoyer(ply, true) end)
hook.Add("ARK_OnKekkeiGenkaiSet", "Sakin_Kit_KG", function(ply, nouveau, ancien)
    -- un porteur est la : les clients preparent les grandes formes a l'avance (cl_sakin_0_or.lua)
    if SERVER and nouveau == SAKIN.KG then SetGlobalBool("ArkSakinFormes", true) end
    if ancien == SAKIN.KG and nouveau ~= SAKIN.KG then SAKIN.Nettoyer(ply) end
end)


-- oink.industries
-- lua source: addons/lp_glide/lua/lp_glide/echelle/sh_echelle.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : échelle pivotante + nacelle (EPAN pompiers) — partagé
    Véhicules concernés : ENT.LPEchelle = true (réglage « echelle » du générateur).

    Principe :
      - le SERVEUR est seul à décider : il lit les touches du joueur assis au
        poste de commande (aucun message réseau personnalisé) et calcule l'état ;
      - l'état (5 valeurs) est partagé par variables réseau NW2, envoyées
        seulement quand elles changent ;
      - le CLIENT anime les os du modèle (interpolation) et affiche l'aide.

    État : rotation (degrés, + = tête de l'échelle vers la droite du camion),
           élévation (degrés), déploiement (unités, total de la partie haute), pieds (0 à 1),
           repli d'urgence en cours (booléen).
---------------------------------------------------------------------------]]
LPEchelle = LPEchelle or {}
local E = LPEchelle

-- Réglages généraux (vitesses par seconde)
E.ROT_MAX      = 175   -- rotation de la tourelle, de -175° à +175°
E.ELEV_MAX     = 75    -- élévation max
E.VIT_ROT      = 14    -- degrés / s
E.VIT_ELEV     = 7     -- degrés / s
E.VIT_EXT      = 60    -- unités / s
E.VIT_PIEDS    = 0.6   -- fraction / s (≈ 1,7 s pour sortir les pieds)
E.URGENCE_MULT = 2     -- le repli d'urgence va 2 fois plus vite
E.FREQ         = 0.05  -- calcul serveur à 20 Hz, seulement pour les échelles actives
E.DIST_NACELLE = 220   -- distance max pour monter dans la nacelle déployée depuis l'extérieur
E.SEUIL_PLI    = 5     -- la nacelle se déplie au-dessus de cette élévation et se replie en dessous
E.VIT_PLI      = 0.7   -- fraction / s (≈ 1,4 s pour déplier la nacelle)
E.VIT_GRIMPE   = 90    -- unités / s le long de l'échelle
E.DIST_PRISE   = 45    -- distance max pour attraper l'échelle le long de sa ligne (touche Utiliser)
E.DIST_SOL     = 130   -- depuis le sol : distance horizontale max au pied de l'échelle
-- 21/11 : redescendre depuis la nacelle / le haut de l'échelle
E.DIST_HAUT    = 120   -- distance max au sommet de l'échelle pour la reprendre (debout dans la nacelle)
E.PORTEE_CAMION = 2600 -- distance max camion ↔ joueur pour chercher une échelle (échelle déployée : le haut est loin du camion)

-- Géométrie par modèle (repère du MODÈLE, relevée dans le .mdl) et os à animer.
-- Animation : les os ne sont PAS tournés dans leur propre repère (leurs axes locaux
-- faisaient « tomber » l'échelle sur le côté une fois tournée) : le client applique
-- directement, dans le repère du modèle, la même transformation rigide que le calcul
-- serveur, à chaque groupe d'os : tourelle (rotation), bras (+ élévation), partie
-- haute (+ déploiement), nacelle (gardée horizontale), pieds (translation).
E.MODELES = {
    ["models/rytrak/pariscity_epsa.mdl"] = {
        base    = Vector(0.13, -83.06, 52.12),    -- pivot de la tourelle (os Ladder_base)
        pivot   = Vector(-0.37, -139.81, 92.4),   -- pivot d'élévation (os Ladder_1)
        nacelle = Vector(-1.36, 187.97, 102.41),  -- nacelle repliée (os Nacelle)
        poste   = Vector(-32.98, -137.89, 82.32), -- poste de commande (attache « pod », tourne avec la tourelle)
        -- places dans la nacelle : décalage (x latéral, y avant, z haut) depuis l'os Nacelle
        -- (aucune place assise depuis le 15/10 : on se tient debout sur la plateforme de la nacelle ;
        --  ex-valeurs : repliée (-11, -6, -2) / (11, -6, -2), dépliée (-11, 30, -12) / (11, 30, -12))
        places  = {},
        places_depliee = {},
        sortie  = Vector(0, 80, -10),             -- sortie de la nacelle dépliée : devant la plateforme
        pli_angle = 90,                           -- dépliage : os Nacelle, 1er angle +90 (mesuré en jeu le 13/10)
        plateforme = Vector(0, 30, -30),          -- centre du plancher de la nacelle dépliée (depuis l'os Nacelle, à régler)
        -- recalage de la nacelle dépliée contre le bout de l'échelle (latéral, avant, haut) ;
        -- s'applique à l'affichage, au plancher et aux places. Réglable en jeu : lp_echelle_nacelle
        nacelle_decalage = Vector(0, -15, -20),
        -- montée à pied : du bas de l'échelle (attache « enterladder », sur le bras) au haut
        -- (attache « exitladder », sur la partie haute) ; le joueur glisse le long de cette ligne
        grimpe_bas  = Vector(-0.73, -156.88, 105.79),
        grimpe_haut = Vector(-2.39, 161.67, 105.53),
        ext_max = 270,                            -- déploiement max de la partie haute (recouvrement gardé)
        os = {
            base = "Ladder_base", bras = "Ladder_1",
            haut = "Ladder_2",                    -- partie haute : Ladder_2 et ses enfants (3, 4…)
            nacelle = "Nacelle",
            pieds = { "Pied_Gauche", "Pied_Droit" },
        },
        pieds_pos = Vector(0, 0, -20),            -- déplacement des pieds sortis, repère du modèle (-Z = vers le bas)
    },
}

function E.Geo(ent)
    return E.MODELES[ent:GetModel()]
end

-- Lecture de l'état (serveur et client)
function E.Etat(ent)
    return ent:GetNW2Float("lpe_rot", 0), ent:GetNW2Float("lpe_elev", 0),
           ent:GetNW2Float("lpe_ext", 0), ent:GetNW2Float("lpe_pieds", 0)
end

-- Recalage de la nacelle dépliée (valeur du camion si réglée en jeu, sinon celle du modèle)
function E.DecalageNacelle(ent, geo)
    return ent:GetNW2Vector("lpe_nacdec", geo.nacelle_decalage)
end

-- Décalage d'une place de la nacelle selon le dépliage (0 = repliée, 1 = dépliée)
function E.Place(geo, i, pli)
    return LerpVector(pli, geo.places[i], geo.places_depliee[i])
end

function E.EstRangee(rot, elev, ext)
    return math.abs(rot) < 0.5 and elev < 0.5 and ext < 0.5
end

local cos, sin, rad = math.cos, math.sin, math.rad

-- Position (repère du modèle) d'un point solidaire de la tête d'échelle, pour un état donné.
-- p : point au repos ; ext : déploiement (la partie haute avance de ext le long de l'échelle).
function E.PointTete(geo, p, rot, elev, ext)
    local dir = (geo.nacelle - geo.pivot):GetNormalized()
    p = p + dir * ext
    -- élévation autour de l'axe X du modèle, au pivot du bras (lever = l'avant monte)
    local v = p - geo.pivot
    local c, s = cos(rad(elev)), sin(rad(elev))
    v = Vector(v.x, v.y * c - v.z * s, v.y * s + v.z * c)
    p = geo.pivot + v
    return E.PointTourelle(geo, p, rot)
end

-- Rotation de la tourelle autour de la verticale (+ = l'avant part vers +X du modèle = droite)
function E.PointTourelle(geo, p, rot)
    local w = p - geo.base
    local c, s = cos(rad(rot)), sin(rad(rot))
    w = Vector(w.x * c + w.y * s, -w.x * s + w.y * c, w.z)
    return geo.base + w
end

-- Repère du modèle -> repère Glide de l'entité (X avant, Y gauche)
function E.VersGlide(p)
    return Vector(p.y, -p.x, p.z)
end

-- Décalage dans la nacelle, tourné avec la tourelle (la nacelle reste horizontale)
function E.PointNacelle(geo, decalage, rot, elev, ext)
    local tete = E.PointTete(geo, geo.nacelle, rot, elev, ext)
    local d = E.PointTourelle(geo, geo.base + Vector(decalage.x, decalage.y, 0), rot) - geo.base
    return tete + Vector(d.x, d.y, decalage.z)
end

-- Point solidaire du bras (rotation + élévation, sans déploiement)
function E.PointBras(geo, p, rot, elev)
    local v = p - geo.pivot
    local c, s = cos(rad(elev)), sin(rad(elev))
    v = Vector(v.x, v.y * c - v.z * s, v.y * s + v.z * c)
    return E.PointTourelle(geo, geo.pivot + v, rot)
end

-- Ligne de montée à pied (positions MONDE), d'après l'état réseau (identique client / serveur)
function E.LigneGrimpe(ent)
    local geo = E.Geo(ent)
    if not geo then return end
    local r, e, x = E.Etat(ent)
    local a = ent:LocalToWorld(E.VersGlide(E.PointBras(geo, geo.grimpe_bas, r, e)))
    local b = ent:LocalToWorld(E.VersGlide(E.PointTete(geo, geo.grimpe_haut, r, e, x)))
    return a, b
end

-- Montée à pied : tant que le joueur tient l'échelle (variable réseau « lpe_grimpe »),
-- son déplacement est remplacé par un glissement le long de la ligne de montée
-- (avant / arrière). Calculé des deux côtés pour que la prédiction du client suive.
hook.Add("Move", "LP_Echelle_Grimpe", function(ply, mv)
    local ent = ply:GetNW2Entity("lpe_grimpe")
    if not IsValid(ent) then return end
    local a, b = E.LigneGrimpe(ent)
    if not a then return end
    local ab = b - a
    local L = ab:Length()
    if L < 1 then return end
    local dir = ab / L
    local pos = mv:GetOrigin()
    local s = math.Clamp((pos - a):Dot(dir), 0, L)
    local av = mv:GetForwardSpeed()
    local sens = av > 0 and 1 or (av < 0 and -1 or 0)
    s = math.Clamp(s + sens * E.VIT_GRIMPE * FrameTime(), 0, L)
    if SERVER then
        -- en haut : on passe sur le plancher de la nacelle dépliée
        if sens > 0 and s >= L - 1 and IsValid(ent.lpePlateforme) and (ent.lpeN or 0) >= 0.99 then
            mv:SetVelocity(Vector(0, 0, 0))
            mv:SetOrigin(ent.lpePlateforme:LocalToWorld(Vector(-14, 0, 4)))
            ply:SetNW2Entity("lpe_grimpe", NULL)
            return true
        end
        -- en bas : on redescend au sol, derrière le camion
        if sens < 0 and s <= 0 and E.SortieSol then
            mv:SetVelocity(Vector(0, 0, 0))
            mv:SetOrigin(E.SortieSol(ent))
            ply:SetNW2Entity("lpe_grimpe", NULL)
            return true
        end
    end
    mv:SetVelocity(Vector(0, 0, 0))
    mv:SetOrigin(a + dir * s + Vector(0, 0, 2))
    return true
end)

-- Le joueur peut-il attraper l'échelle ? (même test côté serveur et pour l'aide à l'écran)
-- Renvoie "ligne" (contre l'échelle), "sol" (au pied, depuis le sol), "haut" (au sommet, pour redescendre) ou nil.
function E.PeutAttraper(ent, pos)
    if ent:GetNW2Float("lpe_pieds", 0) < 1 then return nil end
    local a, b = E.LigneGrimpe(ent)
    if not a then return nil end
    local centre = pos + Vector(0, 0, 36)
    local ab = b - a
    local t = math.Clamp((centre - a):Dot(ab) / math.max(ab:LengthSqr(), 1), 0, 1)
    if centre:Distance(a + ab * t) <= E.DIST_PRISE then return "ligne" end
    -- en haut (debout dans la nacelle ou sur un toit à côté) : on reprend l'échelle par son sommet pour redescendre
    if centre:Distance(b) <= E.DIST_HAUT or pos:Distance(b) <= E.DIST_HAUT then return "haut" end
    local dh = Vector(pos.x - a.x, pos.y - a.y, 0):Length()
    if dh <= E.DIST_SOL and pos.z < a.z + 40 and pos.z > a.z - 260 then return "sol" end
    return nil
end


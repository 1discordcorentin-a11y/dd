-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_doton/sh_hiden_dome.lua
-- ark_doton/sh_hiden_dome.lua (29/11/2026) : HIDEN DOTON V2 « Prison de terre » (DOME en 2 moities = ARENE), mathematique (Lua pur) et
-- interrupteur de duree partages. Prototype local, rien n'est pousse ni publie.
-- Toshi (29/11) : « fait un dome ... et a la fin du dome une grosse explosion de doton », « les pic de terre qui sorte de partout »,
-- « juste 2 demi cercle qui ce referme avec rien a l interieur », « faut que le dome soie grand c une Hiden », « faut que les joueur
-- puissent se battre dans le dome et apres ils explosent tous ».
-- Deux demi-domes de roche, lisses et massifs, sortent du sol de chaque cote (gauche / droite vu du lanceur), basculent l'un vers l'autre
-- et se referment au milieu (joint visible, choc, poussiere). Interieur VIDE : les joueurs pris dedans bougent et se battent librement,
-- les parois sont SOLIDES (entite ark_doton_dome, maillage de collision ci-dessous). Le dome gronde de plus en plus pendant
-- ark_doton_hiden_duree s (8, PROVISOIRE), puis EXPLOSE : pics de terre de partout ; tous les joueurs dedans sont touches.
-- Ancienne forme a 14 cotes : _travail_v\hiden_dome_cotes_20261129 (jamais montree).
-- Repere : origine = centre du dome au sol ; x = avant du lanceur ; y = sa gauche ; z = haut. Unites Source (u).

ARK_DOTON = ARK_DOTON or {}
local H = ARK_DOTON.HIDEN or {}
ARK_DOTON.HIDEN = H
local D = {}
H.DOME = D

local sin, cos, rad, sqrt, max, min, pi, exp = math.sin, math.cos, math.rad, math.sqrt, math.max, math.min, math.pi, math.exp

-- TAILLE (29/11, Toshi sur la V7 : « super mais le dome doit etre grand ») : rayon reglable, 1 500 u par defaut (~20 persos de haut ;
-- V3 a V7 : 700). PROVISOIRE, repliquee (le client construit la coque et cale les effets dessus). Tout suit l'echelle K = R / 700 :
-- epaisseur, paroi de collision, effets du pied, explosion (voir D.Appliquer, appelee a chaque lancement, des 2 cotes).
D.CV_RAYON = CreateConVar("ark_doton_hiden_rayon", "1500", { FCVAR_REPLICATED }, "Doton HIDEN : rayon du dome (u, PROVISOIRE ; 700 = ancienne taille)", 400, 3000)
D.JUPE = 90              -- la paroi de collision descend sous le sol (terrain inegal : pas de passage sous le bord)
function D.Appliquer()
    local R = math.Clamp(D.CV_RAYON:GetFloat(), 400, 3000)
    D.R = R                              -- rayon exterieur de la coque
    D.K = R / 700                        -- echelle par rapport a la V3-V7 (700)
    D.EP = math.floor(50 * D.K ^ 0.7)    -- epaisseur de la coque lisse (50 a 700 ; 85 a 1 500)
    D.R_COL = R - D.EP - 10              -- paroi de collision, juste dans la face interieure (640 a 700 ; 1 405 a 1 500)
    D.ENTERRE = -0.5 * R
    return R
end
D.Appliquer()
D.ALPHA0 = 38            -- ouverture des moities (degres, basculees vers l'exterieur autour de leur bord bas exterieur)
D.T = {
    monte = 0.6,         -- le sol tremble jusqu'ici, puis les 2 moities sortent du sol (ouvertes) : 0,6 -> 1,35
    ouvert = 1.35,
    ferme0 = 1.6,        -- elles basculent l'une vers l'autre (de plus en plus vite)
    ferme = 2.1,         -- CHOC : dome ferme, parois solides ; il gronde jusqu'a l'explosion (ferme + duree)
}
-- duree du dome ferme (combat), PROVISOIRE ; repliquee : le client cale le grondement et l'explosion dessus
-- 29/11 (Toshi sur le film V7 : « laisse genre 15sec de prison apres sa explose ») : 15 s par defaut (8 avant)
D.CV_DUREE = CreateConVar("ark_doton_hiden_duree", "15", { FCVAR_REPLICATED }, "Doton HIDEN : duree du dome ferme avant l'explosion (s, PROVISOIRE)", 2, 30)
function D.Duree() return D.CV_DUREE:GetFloat() end

local function sm(a, b, x)
    local u = (x - a) / (b - a)
    if u < 0 then u = 0 elseif u > 1 then u = 1 end
    return u * u * (3 - 2 * u)
end
D.Lisse = sm

-- grondement (0..1) : de la fermeture a l'explosion (te)
function D.Gronde(t, te)
    if t < D.T.ferme or t > te then return 0 end
    return 0.15 + 0.85 * ((t - D.T.ferme) / max(te - D.T.ferme, 0.1)) ^ 1.6
end

-- etat d'une moitie (s = +1 gauche, -1 droite) au temps t avant l'explosion (te) : soulevement z (u), ouverture (degres)
function D.Moitie(t, s, te)
    local T = D.T
    local lift
    if t < T.monte then lift = -1.7 * D.R
    else lift = -1.7 * D.R * (1 - min((t - T.monte) / (T.ouvert - T.monte), 1)) ^ 3 end
    local alpha
    if t < T.ferme0 then alpha = D.ALPHA0
    elseif t < T.ferme then
        local u = (t - T.ferme0) / (T.ferme - T.ferme0)
        alpha = D.ALPHA0 * (1 - u * u * u)
    else
        local a = t - T.ferme
        alpha = 1.4 * exp(-a * 8) * math.abs(sin(a * 26))          -- petit rebond au choc
        -- grondement : le joint s'entrouvre par saccades, de plus en plus
        alpha = alpha + D.Gronde(t, te) * 0.7 * math.abs(sin(t * (29 + s * 3)) * sin(t * 7.3))
    end
    return lift, alpha
end

-- V4 (29/11, Toshi : « les dome sorte pas du sol fait pareille » + reference Sando no Jutsu de Yamato) : chaque moitie SORT DU SOL en mur
-- courbe droit (demi-cylindre de rayon R, haut de pi R / 2, ecarte de DECAL vers l'exterieur), puis se recourbe vers l'autre en glissant
-- vers le centre et claque au choc (ferme) ; fermee, c'est le quart de sphere lisse de la V3.
-- Forme(t) : soulevement (z, u), courbure (0 = mur droit, 1 = quart de sphere), ecart (u vers l'exterieur)
D.DECAL = 260
D.T.sort1 = 1.55          -- fin de la sortie du sol (murs droits entiers)
function D.Forme(t)
    local T = D.T
    local H = D.R * pi / 2
    local lift
    if t < T.monte then lift = -H - 40
    else
        local u = min((t - T.monte) / (T.sort1 - T.monte), 1)
        lift = (-H - 40) * (1 - u) ^ 2.2
    end
    local c = 0
    if t >= T.sort1 then
        local u = min((t - T.sort1) / (T.ferme - T.sort1), 1)
        c = u * u * (3 - 2 * u) * 0.35 + 0.65 * u * u * u        -- de plus en plus vite jusqu'au claquement
    end
    return lift, c, D.DECAL * (1 - c)
end

-- V5 (29/11, Toshi sur les murs de la V4 : « nan mais fait direct le dome qui sort pas des mur chelou ») : les 2 DEMI-DOMES LISSES de la V3
-- (deja en forme de dome) sont enterres, MONTENT a travers la terre (translation vers le haut) avec un leger ecart entre eux, puis se
-- rapprochent et se referment (joint net) : dome creux. Sortie(t) : soulevement (z, u), ecart (u, chaque moitie vers son cote)
D.ECART = 110
function D.Sortie(t)
    local T = D.T
    local bas = -D.R * 1.05 - 30
    local lift, ecart = bas, D.ECART
    if t >= T.monte then
        local u = min((t - T.monte) / (T.sort1 - T.monte), 1)
        lift = bas * (1 - u) ^ 2.2
    end
    if t >= T.sort1 then
        local u = min((t - T.sort1) / (T.ferme - T.sort1), 1)
        ecart = D.ECART * (1 - u * u * (0.4 + 0.6 * u))        -- de plus en plus vite jusqu'au claquement
    end
    if t >= T.ferme then lift, ecart = 0, 0 end
    return lift, ecart
end

-- V6 (29/11, Toshi sur la V5 : « le demi cercle doit pas sortire droit il doite ce refermee genre il tourne en degre pour ce fermee ») :
-- chaque moitie (quart de sphere lisse de la V3) tourne autour d'une CHARNIERE au sol, sur son bord exterieur (axe horizontal tangent au
-- cercle de base, cote oppose au joint ; D.Point). Au depart elle est OUVERTE, couchee vers l'exterieur (basculee de 90 degres, face
-- creuse vers le ciel) et en partie dans la terre : elle sort du sol ouverte (monte -> ouvert), puis les 2 moities tournent de 90 degres
-- en meme temps (ouvert -> ferme : depart lent, fermeture rapide et lourde) et claquent en haut et au joint. La coque ne passe jamais
-- dans la boule de rayon R (ni sa face interieure dans celle de rayon R - EP) : les joueurs du milieu ne sont pas ecrases.
-- Ouverture(t) : soulevement de la charniere (z, u, < 0 = enterree), angle d'ouverture (degres, 90 = couchee, 0 = fermee)
D.T.ouvert = 1.0
D.OUVERT = 90
D.ENTERRE = -0.5 * D.R          -- charniere enterree quand la moitie est couchee : seul le haut de la coque sort de terre
function D.Ouverture(t)
    local T = D.T
    if t >= T.ferme then return 0, 0 end
    local bas = -D.R - 40
    if t < T.ouvert then
        local u = max((t - T.monte) / (T.ouvert - T.monte), 0)
        return bas + (D.ENTERRE - bas) * (1 - (1 - u) ^ 2.2), D.OUVERT
    end
    local u = min((t - T.ouvert) / (T.ferme - T.ouvert), 1)
    return D.ENTERRE * (1 - sm(0, 1, u)), D.OUVERT * (1 - (0.25 * u + 0.75 * u * u * u))
end

-- V7 (29/11, Toshi sur la V6 : « sa je veux pas tu voie faut qu il sorte deja fermee et sur la terre » ; choix « moities en tournant ») :
-- la CHARNIERE de chaque moitie est au CENTRE, sur la ligne du joint (axe x passant par le centre du dome, au sol). Au depart chaque moitie
-- est entierement SOUS TERRE (basculee de 90 degres vers le bas et l'exterieur) ; elles tournent de 90 degres vers le haut en meme temps
-- (depart lent, puis de plus en plus vite) et claquent au-dessus. L'axe passe par le centre de la sphere : la coque glisse SUR la sphere du
-- dome ferme (rayon R) ; la partie visible est toujours un fuseau du dome final, colle au sol, qui sort de terre le long du cercle de base.
-- Elle ne passe jamais dans le volume interieur (les joueurs du milieu ne sont ni traverses ni ecrases) et n'est jamais posee sur le sol.
-- Rotation(t) -> angle (degres, 90 = sous terre, 0 = fermee) ; DEPART > 90 : la tranche du joint reste sous le sol au debut (pas de
-- scintillement avec le sol)
D.DEPART = 94
function D.Rotation(t)
    local T = D.T
    if t >= T.ferme then return 0 end
    if t <= T.monte then return D.DEPART end
    local u = (t - T.monte) / (T.ferme - T.monte)
    return D.DEPART * (1 - (0.22 * u + 0.78 * u * u * u))
end
-- point / vecteur d'une moitie tournee de beta autour de la charniere centrale (axe x au sol) ; beta > 0 = vers le bas et l'exterieur du
-- cote s (meme sens que D.Point)
function D.PointC(s, beta, x, y, z)
    local b = rad(-s * beta)
    local cb, sb = cos(b), sin(b)
    return x, y * cb - z * sb, y * sb + z * cb
end

-- point d'une moitie deformee : azimut ph (0..pi depuis +x vers le cote s), abscisse u le long du meridien (0 = pied), decalage radial dr
-- (0 = dehors, -EP = dedans) ; rend x, y, z et la normale (vers l'exterieur)
function D.PointMur(s, lift, c, ecart, ph, u, dr)
    local R = D.R
    local rho, z, nr, nz
    if c < 1e-4 then
        rho, z, nr, nz = R, u, 1, 0
    else
        local k = c / R
        rho = R - (1 - cos(k * u)) / k
        z = sin(k * u) / k
        nr, nz = cos(k * u), sin(k * u)
    end
    rho, z = rho + nr * dr, z + nz * dr
    local cx, sy = cos(ph), sin(ph)
    return rho * cx, s * (rho * sy + ecart), z + lift, nr * cx, s * nr * sy, nz
end

-- transformation d'une moitie : rotation autour de l'axe x passant par son bord bas exterieur (y = s R, z = 0), puis soulevement
function D.Point(s, alpha, lift, x, y, z)
    local b = rad(-s * alpha)
    local hy = s * D.R
    local ry = y - hy
    local cb, sb = cos(b), sin(b)
    return x, hy + ry * cb - z * sb, ry * sb + z * cb + lift
end
function D.Vecteur(s, alpha, x, y, z)
    local b = rad(-s * alpha)
    local cb, sb = cos(b), sin(b)
    return x, y * cb - z * sb, y * sb + z * cb
end

-- bords de chaque moitie (roches qui donnent l'epaisseur) : arc du joint (plan y = 0) et arc du pied (sol) ; { x, y, z, tx, ty, tz, genre }
-- (point, tangente) dans le repere de la moitie FERMEE
function D.Bords(s, n)
    local out = {}
    for i = 0, n - 1 do                 -- joint : demi-cercle vertical x = R cos th, z = R sin th
        local th = (i + 0.5) / n * pi
        out[#out + 1] = { D.R * cos(th), 0, D.R * sin(th), -sin(th), 0, cos(th), "joint" }
    end
    for i = 0, n - 1 do                 -- pied : demi-cercle au sol du cote s
        local ph = (i + 0.5) / n * pi
        out[#out + 1] = { D.R * cos(ph), s * D.R * sin(ph), 0, -sin(ph), s * cos(ph), 0, "pied" }
    end
    return out
end

-- maillage de collision : demi-sphere fermee (rayon R_COL) + jupe sous le sol ; liste de sommets { x, y, z } (3 par triangle)
function D.MailleCollision(nl, nb)
    nl, nb = nl or 32, nb or 10
    local R = D.R_COL
    local v = {}
    local function P(i, j)              -- j = -1 : bas de la jupe
        local lon = i / nl * 2 * pi
        if j < 0 then return { R * cos(lon), R * sin(lon), -D.JUPE } end
        local lat = j / nb * (pi / 2)
        return { R * cos(lat) * cos(lon), R * cos(lat) * sin(lon), R * sin(lat) }
    end
    for i = 0, nl - 1 do
        for j = -1, nb - 1 do
            local a, b, c, d = P(i, j), P(i + 1, j), P(i + 1, j + 1), P(i, j + 1)
            v[#v + 1] = a v[#v + 1] = b v[#v + 1] = c
            if j < nb - 1 then v[#v + 1] = a v[#v + 1] = c v[#v + 1] = d end
        end
    end
    return v
end


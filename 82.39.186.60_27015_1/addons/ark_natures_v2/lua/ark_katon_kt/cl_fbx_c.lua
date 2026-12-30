-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_katon_kt/cl_fbx_c.lua
-- cl_fbx_c.lua (26/11/2026) : primitives Fire Ball SANS boule (Katon C « Nuage de cendres », reutilisables) :
-- filaments (planche 8x8 du Flipbook du pack), etincelles (Particle du pack) et chocs « calmes » (sans secousse de camera), dessines
-- dans le MEME champ HDR que cl_fireball.lua (meme halo, meme tonemapper d'Unreal), SANS modifier la bibliotheque :
--   un SAC = un systeme NS_Projectile_3 de cl_fireball.lua rendu invisible (echelle 0,001, enfoui sous le sol, emetteurs bloques)
--   dont on remplit les listes de particules (fb, fb1 : flammes ; et : etincelles). Il meurt seul a la fin de sa duree (FB.Lancer).
-- API (client) : local X = ARK_KATON_KT.FBXC
--   X.Sac(pos, t0, duree, graine) -> sac        X.Entretenir(sac) a chaque image (bloque les emetteurs propres du sac)
--   X.Filament(sac, x, y, z, taille, rot, age, faible)   taille = cote du sprite (la flamme en occupe ~40 %), vie 0,3 s (pack)
--   X.Etincelle(sac, x, y, z, vx, vy, vz, vie, taille, age)
--   X.Choc(pos, { ech, graine, age, calme, etincelles, sans_fumee, sans_marque, lum })   FB.Impact ; calme = sans secousse ;
--          etincelles = nombre garde (cout) ; sans_fumee / sans_marque : pas de fumee sombre / de marque brulee ; lum = id de lumiere partage
local S = ARK_KATON_KT
local X = S.FBXC or {}
S.FBXC = X
local exp, min = math.exp, math.min
local MINI = 0.001                       -- echelle du sac : ses propres sprites (coeur, halos, lumiere) sont sous le pixel
local AVANCE = 1.2                       -- le sac « part » 1,2 s avant t0 : pas d'etincelles propres (Particle : 1re seconde seulement)

function X.Sac(pos, t0, duree, graine)
    local FB = S.FBX
    if not FB or not FB.Lancer then return end
    local a = Vector(pos.x, pos.y, pos.z - 600)
    local v = 10
    local ok, sac = pcall(FB.Lancer, { depart = a, arrivee = a - Vector(0, 0, v * (duree + AVANCE)), t0 = t0 - AVANCE, vitesse = v,
        ech = MINI, graine = graine or 5, impact = false })
    if not ok or type(sac) ~= "table" then return end
    sac.fbxc = true
    if (sac.t or 0) < 0 then sac.t = AVANCE end         -- 1er pas normal (pas de rattrapage d'1,2 s d'emission)
    X.Entretenir(sac)
    return sac
end
function X.Entretenir(sac)
    if not sac then return end
    local a = sac.acc
    if a then a[1], a[2], a[3], a[4] = -1e9, -1e9, -1e9, -1e9 end      -- emetteurs propres (ruban, flipbooks, etincelles) bloques
    if sac.ruban and #sac.ruban > 0 then for i = #sac.ruban, 1, -1 do sac.ruban[i] = nil end end
end
function X.Vivant(sac) return sac and sac.vivant and true or false end

-- flamme du pack (Flipbook : emissif (15, 0) ; faible = Flipbook001 : (1, 0,08) x 2), jouee une fois en 0,3 s
function X.Filament(sac, x, y, z, taille, rot, age, faible)
    if not sac or not sac.vivant then return end
    local L = faible and sac.fb1 or sac.fb
    age = age or 0
    if not L or age >= 0.3 then return end
    L[#L + 1] = { x, y, z, age, taille / sac.ech, rot or 0 }
end
-- etincelle du pack (Particle : emissif (44, 0), freinage exp(-2 t)) ; taille = diametre au milieu de la vie
function X.Etincelle(sac, x, y, z, vx, vy, vz, vie, taille, age)
    if not sac or not sac.vivant or not sac.et then return end
    age = age or 0
    if age >= vie then return end
    if age > 0 then
        local k = (1 - exp(-2 * age)) / 2
        x, y, z = x + vx * k, y + vy * k, z + vz * k
        local d = exp(-2 * age)
        vx, vy, vz = vx * d, vy * d, vz * d
    end
    sac.et[#sac.et + 1] = { x, y, z, vx, vy, vz, age, vie, taille / sac.ech }
end

-- choc NS_Projectile_Hit_3 ; calme : sans secousse (chocs en chaine : une seule secousse, celle du sort)
function X.Choc(pos, o)
    local FB = S.FBX
    if not FB or not FB.Impact then return end
    o = o or {}
    local sec = S.Secouer
    if o.calme then S.Secouer = nil end
    local ok, im = pcall(FB.Impact, pos, { ech = o.ech, graine = o.graine, age = o.age })
    S.Secouer = sec
    if not ok then
        if not X.ERR then X.ERR = true print("[ark_katon] fbx_c choc " .. tostring(im)) end
        return
    end
    if type(im) ~= "table" then return im end
    local n = o.etincelles
    if n then                                            -- moins d'etincelles / d'eclats (cout des passes additives)
        for _, cle in ipairs({ "et", "ec" }) do
            local L = im[cle]
            if type(L) == "table" then for i = #L, n + 1, -1 do L[i] = nil end end
        end
    end
    -- 26/11 style jeu (Toshi : « trop realiste ») : sans fumee sombre ni marque brulee au sol (la lueur orange au sol reste)
    if o.sans_fumee and type(im.fu) == "table" then for i = #im.fu, 1, -1 do im.fu[i] = nil end end
    if o.sans_marque and im.sol and type(FB.MARQUES) == "table" then
        for i = #FB.MARQUES, 1, -1 do
            if type(FB.MARQUES[i]) == "table" and FB.MARQUES[i][1] == im.sol then table.remove(FB.MARQUES, i) break end
        end
    end
    if o.lum and im.lum then im.lum = o.lum end           -- lumiere partagee (une seule pour tout le sort : sol moins jaune)
    return im
end


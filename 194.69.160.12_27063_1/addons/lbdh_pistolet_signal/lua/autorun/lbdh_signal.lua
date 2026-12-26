-- oink.industries
-- lua source: addons/lbdh_pistolet_signal/lua/autorun/lbdh_signal.lua
--[[---------------------------------------------------------------------------
    LBDH - Pistolets de signalisation

    Leuchtpistole 34 (allemands) et pistolet AN-M8 (américains), armes de base
    des sous-officiers et officiers (limule_kits, sh_serverconfig.lua).
    Clic gauche : tirer la fusée. Couleur (rouge, verte, blanche) : emplacement
    « FUSÉE » du menu de customisation d'ARC9 ; son sens se décide en RP.

        lua/autorun/lbdh_signal.lua           Réglages, trajectoire, tir (ce fichier)
        lua/entities/lbdh_fusee_signal.lua    La fusée : impacts, lumière, fumée, son
        lua/weapons/lbdh_signal_base.lua      Le pistolet, commun aux deux camps
        lua/weapons/lbdh_leuchtpistole.lua    Allemands : modèle et place dans la main
        lua/weapons/lbdh_pistolet_m8.lua      Américains : idem

    La fusée n'est pas simulée par la physique : sa position se calcule depuis
    son départ, son élan et le temps écoulé, avec la même formule des deux
    côtés. Le serveur ne fait que chercher les impacts ; chaque client dessine
    la fusée là où la formule la place, sans saccade réseau.

    Modèles et textures (models/lbdh/signal, materials/models/lbdh/signal) :
    pack Workshop Military Stuff 1. Sons de manipulation LP34 :
    weapons/arc9_doi/flaregun/handling, pack Workshop ARC9 LBDH.

    Sons de tir et de la fusée (weapons/arc9_lbdh/signal : Sturmpistole et
    torche d'Enlisted) : fournis par CET addon (sound/, resource.AddFile plus
    bas), car ils n'étaient que dans le pack [TEST], absent de la collection
    de la prod : sur la prod, tir et fusée étaient muets (constat du 18/12).
    Après un envoi, synchroniser le FastDL du panneau Physgun.

    Munitions (18/12) : S.FuseesParKit fusées par kit, plus d'illimité. Le
    pistolet arrive chargé (1) avec le reste en réserve (type de munition
    « lbdh_fusee_signal ») ; reprendre un kit à l'armurerie les redonne.
-----------------------------------------------------------------------------]]

AddCSLuaFile()

LBDH_Signal = LBDH_Signal or {}
local S = LBDH_Signal

S.Couleurs = {
    { nom = "ROUGE",   col = Color(255, 64, 44) },
    { nom = "VERTE",   col = Color(70, 255, 100) },
    { nom = "BLANCHE", col = Color(255, 244, 222) },
}

S.Vitesse   = 1750  -- u/s à la bouche : sommet vers 2 550 u (65 m) en tir vertical
S.Gravite   = 600
S.Chute     = 300   -- vitesse de descente une fois la fusée freinée par l'air (u/s) :
                    -- environ 11 s de vol en tir vertical, elle touche le sol en brûlant
S.Freinage  = 0.45  -- freinage horizontal (par seconde)
S.AuSol     = 12    -- elle brûle encore au sol (s), avant de s'éteindre
S.VolMax    = 40    -- sécurité : une fusée qui ne trouve jamais le sol est retirée (s)
S.Marge     = 80    -- le sommet reste sous le ciel de la carte (u)
S.ParJoueur = 2     -- fusées en vol par tireur (celles posées au sol ne comptent pas)
S.Max       = 12    -- fusées allumées sur toute la carte, en vol ou au sol
S.FuseesParKit = 2  -- fusées données avec le pistolet : une chargée, le reste en réserve

-- Type de munition propre aux pistolets : rien d'autre (caisses, boutique)
-- n'en donne. Déclaré au chargement, dans le même ordre des deux côtés.
S.Munition = "lbdh_fusee_signal"
game.AddAmmoType({
    name = S.Munition,
    dmgtype = DMG_BURN,
    tracer = TRACER_NONE,
    maxcarry = S.FuseesParKit - 1,
})
if CLIENT then
    language.Add(S.Munition .. "_ammo", "Fusées de signalisation")
end

if SERVER then
    for _, nom in ipairs({
        "allumage_1", "allumage_2", "allumage_3", "combustion",
        "tir_loin_1", "tir_loin_2", "tir_loin_3",
        "tir_proche_1", "tir_proche_2", "tir_proche_3",
    }) do
        resource.AddFile("sound/weapons/arc9_lbdh/signal/" .. nom .. ".wav")
    end
    -- Modèle articulé du LP34 (rechargement visible) : AddFile d'un .mdl ajoute
    -- ses .vvd/.vtx ; celui d'un .vmt n'ajoute que le .vtf du même nom, d'où
    -- chaque texture nommée. Le matériau du corps (leuchtpistole34) vient du
    -- pack Workshop Military Stuff 1.
    resource.AddFile("models/lbdh/signal/leuchtpistole34_vue.mdl")
    resource.AddFile("materials/models/lbdh/signal/leuchtpistole34_cartouche.vmt")
    resource.AddFile("materials/models/lbdh/signal/leuchtpistole34_cartouche_d.vtf")
    resource.AddFile("materials/models/lbdh/signal/leuchtpistole34_cartouche_n.vtf")
    -- Icônes des cartouches du menu de customisation (couleur, 19/12)
    for _, c in ipairs({ "rouge", "verte", "blanche" }) do
        resource.AddFile("materials/entities/lbdh_fusee_" .. c .. ".png")
    end
end

-- Position au temps t (s) d'une fusée partie de `depart` avec la vitesse `elan`.
-- Horizontal : freinage exponentiel. Vertical : montée balistique, puis descente
-- lente à vitesse constante.
function S.Position(depart, elan, t)
    local k = S.Freinage
    local f = (1 - math.exp(-k * t)) / k
    local g, vf, vz = S.Gravite, S.Chute, elan.z
    local t1 = math.max((vz + vf) / g, 0)
    local z
    if t <= t1 then
        z = vz * t - 0.5 * g * t * t
    else
        -- tirée vers le bas plus vite que la chute freinée : elle garde sa vitesse
        local v1 = t1 > 0 and -vf or vz
        z = vz * t1 - 0.5 * g * t1 * t1 + v1 * (t - t1)
    end
    return Vector(depart.x + elan.x * f, depart.y + elan.y * f, depart.z + z)
end

-- Le joueur peut-il tirer ? Même réponse des deux côtés : les fusées sont
-- transmises à tous les clients (TRANSMIT_ALWAYS), la prédiction reste juste.
function S.PeutTirer(ply)
    local a_lui, total = 0, 0
    for _, f in ipairs(ents.FindByClass("lbdh_fusee_signal")) do
        total = total + 1
        if f:GetOwner() == ply and f:GetArret() == 0 then a_lui = a_lui + 1 end
    end
    if a_lui >= S.ParJoueur then return false, "Vos deux fusées sont encore en l'air." end
    if total >= S.Max then return false, "Trop de fusées en l'air." end
    return true
end

if SERVER then
    -- Tire une fusée depuis l'arme de `ply`.
    function S.Lancer(ply, couleur)
        local dir = ply:GetAimVector()
        local oeil = ply:GetShootPos()
        local ang = ply:EyeAngles()
        local bout = oeil + dir * 20 + ang:Right() * 4 - ang:Up() * 3
        local tr = util.TraceLine({ start = oeil, endpos = bout, filter = ply, mask = MASK_SOLID })
        local depart = tr.Hit and (tr.HitPos - dir * 4) or bout

        -- Sous le ciel, le sommet reste dans la carte : au-delà, la fusée
        -- toucherait la skybox et disparaîtrait.
        local elan = dir * S.Vitesse
        if elan.z > 0 then
            local haut = util.TraceLine({ start = depart, endpos = depart + Vector(0, 0, 32768), mask = MASK_SOLID_BRUSHONLY })
            if haut.HitSky then
                local place = haut.HitPos.z - depart.z - S.Marge
                local sommet = elan.z * elan.z / (2 * S.Gravite)
                if place > 0 and sommet > place then elan:Mul(math.sqrt(place / sommet)) end
            end
        end

        local f = ents.Create("lbdh_fusee_signal")
        if not IsValid(f) then return end
        local t = CurTime()
        f:SetPos(depart)
        f:SetOwner(ply)
        f:SetCouleur(couleur)
        f:SetDepart(depart)
        f:SetElan(elan)
        f:SetAllumage(t)
        f:SetDebut(t)
        f:Spawn()
        -- détonation proche et lointaine : l'arme (ARC9, ShootSound / DistantShootSound)
        return f
    end
end


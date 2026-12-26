-- oink.industries
-- lua source: addons/lbdh_caisses/lua/lbdh_caisses/cl_caisse3d.lua
--[[
    LBDH - Caisses : dessin des caisses du menu (vitrine, page d'une caisse).

    Les caisses « maison » (models/lbdh/caisses/*.mdl, pack Military Stuff 1, sources dans
    Desktop\CAISSES_LBDH_v01) ont deux os, « corps » et « couvercle », et trois sequences :
    idle, ouvrir (0,8 s, le couvercle bascule et rebondit) et ouvert. Leur texture porte deja
    la lumiere de studio et l'usure (le menu n'a qu'un eclairage d'ambiance) ; on ajoute ici
    deux lampes locales pour que le laiton et l'acier accrochent un reflet (phong).

    Sans le pack (modele absent), on retombe sur l'ancien accessoire c.modele et
    LBDH_Caisses.DessinerProp (cl_apercu.lua) : le menu reste utilisable.
]]

local DUREE_OUVERTURE = 0.8
LBDH_Caisses.DUREE_OUVERTURE = DUREE_OUVERTURE

-- Avant de ceder, la caisse tremble (0,42 s : le son « ouverture » part a la fin, sur le loquet).
-- UNE seule horloge pour la vitrine, la page d'une caisse et l'attente de la roulette : tout ce
-- qui minute l'ouverture passe par ces deux fonctions. Animations reduites : pas de secousse.
local DUREE_SECOUSSE = 0.42
function LBDH_Caisses.DureeSecousse()
    local D = LBDH_Caisses.Style and LBDH_Caisses.Style.Design
    if D and D.animations == false then return 0 end
    return DUREE_SECOUSSE
end
function LBDH_Caisses.DureeTotaleOuverture() return LBDH_Caisses.DureeSecousse() + DUREE_OUVERTURE end

-- t : secondes depuis le clic. Renvoie ouverture (nil tant que la caisse tremble, puis 0..1, non
-- borne en haut) et la secousse : dx, dy (pixels a l'echelle 1) et dlacet (degres), nuls ensuite.
function LBDH_Caisses.PhasesOuverture(t)
    local ds = LBDH_Caisses.DureeSecousse()
    if t < ds then
        local k = 1 - t / ds * 0.4                     -- elle s'amortit un peu avant de ceder
        local f = math.sin(t * 95)
        return nil, f * 5 * k, math.cos(t * 70) * 2 * k, f * 1.4 * k
    end
    return (t - ds) / DUREE_OUVERTURE, 0, 0, 0
end

local presents = {}
local function Present(chemin)
    if presents[chemin] == nil then presents[chemin] = file.Exists(chemin, "GAME") end
    return presents[chemin]
end

-- Modele maison de la caisse, ou nil (pack absent, caisse sans modele maison).
function LBDH_Caisses.ModeleMaison(c)
    if c.modele3d and Present(c.modele3d) then return c.modele3d end
end

local entites = {}
local function Entite(chemin)
    local ent = entites[chemin]
    if not IsValid(ent) then
        -- chargement etale (cl_apercu) : la caisse apparait une image plus tard, sans figer le menu
        if LBDH_Caisses.ModelePret and not LBDH_Caisses.ModelePret(chemin) then return end
        ent = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
        if not IsValid(ent) then return end
        ent:SetNoDraw(true)
        ent:SetPos(vector_origin)
        entites[chemin] = ent
    end
    return ent
end

local DIR -- direction de la camera, la meme que DessinerProp (calculee au premier dessin)

-- c : caisse de la config. x, y, w, h : rectangle ECRAN. lacet : degres (ajoute a c.lacet).
-- lumiere : 0..1 (caisses de cote, « bientot »). ouverture : nil (fermee) ou 0..1 (elle s'ouvre).
function LBDH_Caisses.DessinerCaisse(c, x, y, w, h, clip, lacet, cadre, lumiere, ouverture)
    -- caisses en images (02/10, cl_decor.lua) quand le pack les fournit ; sinon le modele 3D
    if LBDH_Caisses.DessinerCaisseImage and LBDH_Caisses.DessinerCaisseImage(c, x, y, w, h, clip, cadre, lumiere, ouverture) then return true end
    local chemin = LBDH_Caisses.ModeleMaison(c)
    if not chemin then
        return LBDH_Caisses.DessinerProp(c.modele, x, y, w, h, clip, (lacet or 0) - 20, cadre, lumiere)
    end
    local ent = Entite(chemin)
    if not ent then return false end
    DIR = DIR or Vector(1, -1.25, 0.7):GetNormalized()
    ent:SetAngles(Angle(0, (c.lacet or 0) + (lacet or 0), 0))
    local seq = ent:LookupSequence(ouverture and "ouvrir" or "idle")
    if seq and seq >= 0 then
        if ent:GetSequence() ~= seq then ent:ResetSequence(seq) end
        ent:SetPlaybackRate(0)
        ent:SetCycle(math.Clamp(ouverture or 0, 0, 0.999))
    end
    ent:SetupBones()

    local mn, mx = ent:GetModelBounds()
    local centre = (mn + mx) / 2
    local rayon = (mx - mn):Length() / 2
    local fov = 30
    -- cadrage : la sphere englobante est prudente pour une boite, on serre un peu ; quand le couvercle
    -- s'ouvre, la camera recule et monte pour qu'il reste dans le cadre
    local o = ouverture and (1 - (1 - math.Clamp(ouverture, 0, 1)) ^ 3) or 0
    local dist = rayon / math.sin(math.rad(fov / 2)) * (cadre or 1) * 0.86 * (1 + 0.22 * o) * math.max(1, h / w)
    centre = centre + Vector(0, 0, rayon * 0.20 * o)
    -- meme convention que DessinerProp : une caisse en retrait est dessinee dans l'ombre, jamais noire
    local k = (lumiere and lumiere < 1) and (0.25 + 0.5 * lumiere) or 1

    if clip then render.SetScissorRect(clip[1], clip[2], clip[3], clip[4], true) end
    cam.Start3D(centre + DIR * dist, (-DIR):Angle(), fov, x, y, w, h, 1, 4000)
        render.ClearDepth()
        render.SuppressEngineLighting(true)
        render.SetLightingOrigin(centre)
        -- ambiance retenue : la lumiere de studio est deja dans la texture (sinon le laiton brule)
        render.ResetModelLighting(0.66 * k, 0.64 * k, 0.62 * k)
        render.SetModelLighting(BOX_TOP, 0.86 * k, 0.84 * k, 0.80 * k)
        render.SetModelLighting(BOX_BOTTOM, 0.36 * k, 0.35 * k, 0.34 * k)
        -- deux lampes faibles, surtout pour les reflets : la cle (devant a gauche) et le contre-jour laiton
        render.SetLocalModelLights({
            { type = MATERIAL_LIGHT_POINT, color = Vector(0.26, 0.24, 0.20) * k, pos = centre + Vector(-0.2, -1.0, 1.1) * rayon * 3, fiftyPercentDistance = rayon * 6, zeroPercentDistance = rayon * 14 },
            { type = MATERIAL_LIGHT_POINT, color = Vector(0.34, 0.24, 0.11) * k, pos = centre + Vector(0.5, 1.0, 0.7) * rayon * 3, fiftyPercentDistance = rayon * 6, zeroPercentDistance = rayon * 14 },
        })
        ent:DrawModel()
        render.SetLocalModelLights()
        render.SuppressEngineLighting(false)
    cam.End3D()
    if clip then render.SetScissorRect(0, 0, 0, 0, false) end
    return true
end


-- oink.industries
-- lua source: addons/realistic_cardealer_v1.7.6/lua/lbdh_parc/client/24_parc_rendu.lua
--[[ LBDH : parc automobile, le décor, la caméra, la pose du logo, le rendu du véhicule et des vignettes, les envois au serveur et la sortie d'un véhicule, sortis de cl_parc.lua le 11/11 ]]

local P = RCD.Parc
local I = P.I -- (partagé)
local A = Limule.GetAddon("lbdh_parc") -- messages réseau de la lib (shared/20_reseau.lua)
local E -- (partagé)
I.Lier("E", function(v) E = v end)
local Reconstruire -- (partagé)
I.Lier("Reconstruire", function(v) Reconstruire = v end)
local Fermer -- (partagé, posé par 34_parc_scene)
I.Lier("Fermer", function(v) Fermer = v end)
local FOV, Courant, Sorti, Peignable = I.FOV, I.Courant, I.Sorti, I.Peignable -- (partagé)
local Garage, LancerMoteur, BasVisible, BasRendu, PistesSeparees = I.Garage, I.LancerMoteur, I.BasVisible, I.BasRendu, I.PistesSeparees -- (partagé)
local ModeleDe, ApercuDe, PiecesDe = I.ModeleDe, I.ApercuDe, I.PiecesDe -- (partagé)
local PoserPieces, APeindre = I.PoserPieces, I.APeindre -- (partagé)

--------------------------------------------------------------------------------
-- Décor : un atelier calculé d'avance (Blender, modèles Gates of Hell), tiré au hasard à l'ouverture parmi
-- quatre, dans la version du camp (Military Stuff 1 : materials/lbdh/parc/fonds/<décor>_<camp>.jpg, 2560 × 1440,
-- ébauches Desktop\Claude code\CONCESSIONNAIRE-FONDS.html). La caméra est celle du rendu : fixe, plongée de 15°,
-- 40° de champ horizontal en 16/9, visant DECOR.haut au-dessus du centre du véhicule posé au sol. Le véhicule
-- tourne sur lui-même (la caméra tourne autour de lui : même image) ; le zoom recadre l'image AU CENTRE et resserre
-- le champ d'autant, la 3D reste collée au décor. Sans l'image (pack pas à jour) : l'ancien fond flouté.
--------------------------------------------------------------------------------
local DECORS = { "halle", "grange", "ruine", "gare" }
local M = 39.37 -- unités par mètre (1 u = 1 pouce, comme les véhicules convertis de GoH)
-- (valeurs imprimées par le rendu : CAMERA_FOND dist_m=22.5351 cible_z_m=1.3914 rayon_ref_m=4.8248, Tiger I de GoH)
local DECOR = { fov = 40, rapport = 16 / 9, tangage = 15, dist = 22.535 * M, haut = 1.391 * M, rayon = 4.825 * M }
-- lumière posée sur le véhicule, relevée sur chaque rendu : ambiance, dessus, dessous, faces tournées vers la
-- caméra, vers le fond de la scène, vers la gauche et la droite de l'image ; ombre = force de l'ombre au sol
local LUMIERES = {
    halle = { amb = { 0.30, 0.31, 0.34 }, haut = { 0.70, 0.60, 0.46 }, bas = { 0.12, 0.12, 0.12 }, face = { 0.10, 0.10, 0.09 },
        fond = { 0.26, 0.30, 0.38 }, gauche = { 0.14, 0.12, 0.10 }, droite = { 0.06, 0.06, 0.08 }, ombre = 1 },
    grange = { amb = { 0.24, 0.21, 0.17 }, haut = { 0.80, 0.62, 0.40 }, bas = { 0.13, 0.10, 0.07 }, face = { 0.06, 0.05, 0.04 },
        fond = { 0.36, 0.32, 0.26 }, gauche = { 0.04, 0.04, 0.03 }, droite = { 0.06, 0.05, 0.04 }, ombre = 1.1 },
    ruine = { amb = { 0.27, 0.28, 0.30 }, haut = { 0.82, 0.74, 0.60 }, bas = { 0.12, 0.12, 0.11 }, face = { 0.08, 0.08, 0.08 },
        fond = { 0.24, 0.28, 0.34 }, gauche = { 0.18, 0.16, 0.13 }, droite = { 0.06, 0.06, 0.07 }, ombre = 0.9 },
    gare = { amb = { 0.34, 0.36, 0.41 }, haut = { 0.66, 0.60, 0.50 }, bas = { 0.16, 0.14, 0.12 }, face = { 0.30, 0.27, 0.22 },
        fond = { 0.04, 0.05, 0.07 }, gauche = { 0.34, 0.30, 0.24 }, droite = { 0.02, 0.03, 0.04 }, ombre = 1.25 },
}

local function CampJoueur()
    local n = team.GetName(LocalPlayer():Team()) or ""
    if string.find(n, "✠", 1, true) or string.find(n, "Specialite ALL", 1, true) then return "all" end
    return "us"
end

-- tirage : pas deux fois de suite le même atelier
local function ChoisirDecor()
    local camp = CampJoueur()
    local function Chemin(d) return "lbdh/parc/fonds/" .. d .. "_" .. camp .. ".jpg" end
    local dernier = cookie.GetString("lbdh_parc_decor", "")
    local tirage = {}
    for _, d in ipairs(DECORS) do
        if d ~= dernier and file.Exists("materials/" .. Chemin(d), "GAME") then tirage[#tirage + 1] = d end
    end
    if #tirage == 0 and dernier ~= "" and LUMIERES[dernier] and file.Exists("materials/" .. Chemin(dernier), "GAME") then tirage = { dernier } end
    if #tirage == 0 then return nil end
    local d = tirage[math.random(#tirage)]
    local mat = Material(Chemin(d), "smooth")
    if mat:IsError() then return nil end
    cookie.Set("lbdh_parc_decor", d)
    return { nom = d, mat = mat, lum = LUMIERES[d] }
end

-- partie centrale de l'image au rapport de l'écran, resserrée du zoom z : UV et champ horizontal de la caméra
local function CadreDecor(w, h, z)
    local t = math.tan(math.rad(DECOR.fov / 2))
    local tv = t / DECOR.rapport
    local a = w / h
    local tw, th
    if a >= DECOR.rapport then tw, th = t, t / a else tw, th = tv * a, tv end
    tw, th = tw / z, th / z
    return 0.5 - tw / (2 * t), 0.5 - th / (2 * tv), 0.5 + tw / (2 * t), 0.5 + th / (2 * tv), math.deg(2 * math.atan(tw))
end

-- éclairage du décor, tourné avec la caméra (index du cube de lumière : 0 +X, 1 -X, 2 +Y, 3 -Y, 4 +Z, 5 -Z)
local function LumiereDecor(ang)
    local L = E.decor.lum
    local f, d = Angle(0, ang.y, 0):Forward(), Angle(0, ang.y, 0):Right()
    render.ResetModelLighting(L.amb[1], L.amb[2], L.amb[3])
    for idx, n in ipairs({ Vector(1, 0, 0), Vector(-1, 0, 0), Vector(0, 1, 0), Vector(0, -1, 0) }) do
        local cf, cd = n:Dot(f), n:Dot(d)
        local c = {}
        for i = 1, 3 do
            c[i] = L.amb[i] + L.face[i] * math.max(0, -cf) + L.fond[i] * math.max(0, cf) + L.droite[i] * math.max(0, cd) + L.gauche[i] * math.max(0, -cd)
        end
        render.SetModelLighting(idx - 1, c[1], c[2], c[3])
    end
    render.SetModelLighting(4, L.amb[1] + L.haut[1], L.amb[2] + L.haut[2], L.amb[3] + L.haut[3])
    render.SetModelLighting(5, L.bas[1], L.bas[2], L.bas[3])
end

-- ombre au sol sous le véhicule : son empreinte, bords fondus (repère du modèle : elle tourne avec lui)
local MAT_OMBRE = CreateMaterial("lbdh_parc_ombre_sol", "UnlitGeneric", {
    ["$basetexture"] = "color/white", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$translucent"] = "1", ["$nocull"] = "1" })
local function OmbreDecor(mn, mx, z, blend)
    local a = math.Clamp(170 * blend * (E.decor.lum.ombre or 1), 0, 230)
    local m = math.min(mx.x - mn.x, mx.y - mn.y)
    local r, o = m * 0.06, m * 0.34 + 10
    local i0x, i0y, i1x, i1y = mn.x + r, mn.y + r, mx.x - r, mx.y - r
    local o0x, o0y, o1x, o1y = mn.x - o, mn.y - o, mx.x + o, mx.y + o
    z = z + 0.6
    local function S4(x, y, al) mesh.Position(Vector(x, y, z)) mesh.Color(0, 0, 0, al) mesh.AdvanceVertex() end
    render.SetMaterial(MAT_OMBRE)
    render.OverrideDepthEnable(true, false)
    mesh.Begin(MATERIAL_QUADS, 5)
        S4(i0x, i0y, a) S4(i1x, i0y, a) S4(i1x, i1y, a) S4(i0x, i1y, a)
        S4(i0x, i0y, a) S4(o0x, o0y, 0) S4(o1x, o0y, 0) S4(i1x, i0y, a)
        S4(i1x, i0y, a) S4(o1x, o0y, 0) S4(o1x, o1y, 0) S4(i1x, i1y, a)
        S4(i1x, i1y, a) S4(o1x, o1y, 0) S4(o0x, o1y, 0) S4(i0x, i1y, a)
        S4(i0x, i1y, a) S4(o0x, o1y, 0) S4(o0x, o0y, 0) S4(i0x, i0y, a)
    mesh.End()
    render.OverrideDepthEnable(false)
end

-- fumée d'échappement au départ : bouffées fixes dans le décor (le véhicule s'en va, elles restent)
local MAT_FUMEE = Material("particle/smokesprites_0001")
local function Fumees(cam3, deplacement)
    if not E.fumees or #E.fumees == 0 then return end
    cam.Start3D(cam3.pos, cam3.ang, cam3.fov, cam3.vp.x, cam3.vp.y, cam3.vp.w, cam3.vp.h, 4, 12000)
        render.SetMaterial(MAT_FUMEE)
        for k = #E.fumees, 1, -1 do
            local p = E.fumees[k]
            local age = RealTime() - p.t
            if age > 1.8 then
                table.remove(E.fumees, k)
            else
                local q = p.pos - deplacement + Vector(0, 0, age * 34) + p.vent * age
                local s = p.taille * (0.55 + age * 1.2)
                render.DrawSprite(q, s, s, Color(58, 56, 53, 150 * (1 - age / 1.8)))
            end
        end
    cam.End3D()
end

--------------------------------------------------------------------------------
-- Caméra commune (celle de LBDH_Blindes.DessinerApercu) et projection à la main :
-- dans un cam.Start3D à fenêtre réduite, le fov est l'horizontal de la fenêtre.
--------------------------------------------------------------------------------
local function Camera(mn, mx, vp, lacet, vue)
    local centre = (mn + mx) * 0.5
    local rayon = (mx - mn):Length() * 0.5
    if vue.decor then
        -- caméra du décor : à hauteur et distance fixes du point au sol sous le centre du véhicule ;
        -- le véhicule qui roule (deplacement) = la caméra qui recule d'autant
        local ang = Angle(DECOR.tangage, 215 + lacet, 0)
        local cible = Vector(centre.x, centre.y, vue.solz or mn.z) + Vector(0, 0, DECOR.haut) - (vue.deplacement or Vector(0, 0, 0))
        return { pos = cible - ang:Forward() * DECOR.dist, ang = ang, fov = vue.fov, vp = vp, centre = centre, rayon = rayon,
            k = (vp.w / 2) / math.tan(math.rad(vue.fov / 2)), f = ang:Forward(), r = ang:Right(), u = ang:Up() }
    end
    local ang = Angle(vue.tangage, 215 + lacet, 0)
    local dist = rayon / math.tan(math.rad(FOV / 2)) * math.max(1, vp.h / vp.w) * 0.95 * vue.zoom
    local cible = centre + ang:Right() * vue.dx + ang:Up() * vue.dy
    return { pos = cible - ang:Forward() * dist, ang = ang, fov = FOV, vp = vp, centre = centre, rayon = rayon,
        k = (vp.w / 2) / math.tan(math.rad(FOV / 2)), f = ang:Forward(), r = ang:Right(), u = ang:Up() }
end
local function Projeter(cam, p)
    local d = p - cam.pos
    local z = d:Dot(cam.f)
    if z <= 1 then return nil end
    return cam.vp.x + cam.vp.w / 2 + d:Dot(cam.r) / z * cam.k, cam.vp.y + cam.vp.h / 2 - d:Dot(cam.u) / z * cam.k
end

--------------------------------------------------------------------------------
-- Pose du logo DANS le concessionnaire (10/11, sa demande : « enlève le truc du !camo, qu'on puisse modifier
-- directement dans le concessionnaire »). Avant, le point « Logo » ouvrait l'atelier !camo par-dessus le parc. Ici :
-- on choisit l'insigne dans la boîte, on clique sur le véhicule de l'aperçu, le logo épouse la tôle (mêmes fonctions
-- que l'atelier : B.FormeModele, B.ViserForme via la visée de B.DessinerApercu, B.ProjeterLogo), puis « Peindre ».
-- E.logoEdit = { id (entrée du parc), insigne, taille, rot, base, logo = { l, sommets, maille }, visee, msg, sans }
--------------------------------------------------------------------------------
local function LibererLogoEdit()
    local le = E and E.logoEdit
    if le and le.logo and le.logo.maille then le.logo.maille:Destroy() end
    if E then E.logoEdit = nil end
end

local function LogoEdit(e)
    local le = E.logoEdit
    if le and le.id == e.id then return le end
    LibererLogoEdit()
    local B = LBDH_Blindes
    le = { id = e.id, taille = B.LogoTaille.defaut, rot = 0 }
    local g = Garage(e)
    local l = g and g.logo and g.logo.l
    if l and g.logo.sommets then
        le.insigne, le.taille = l.id, l.taille
        le.base = { os = l.os, p = l.p, n = l.n, u0 = l.u }
        -- maillage à nous : celui du garage est détruit à chaque réponse du serveur
        le.logo = { l = table.Copy(l), sommets = g.logo.sommets, maille = B.MailleLogo(l, g.logo.sommets) }
    end
    E.logoEdit = le
    return le
end

local function ModeleLogo(e)
    local v = LBDH_Blindes.Vehicules[e.vid]
    return v and v.modele or e.modele
end

-- La forme du véhicule (ses triangles, ~1 s une fois) puis la suite
local function ChargerFormeLogo(e, suite)
    local B = LBDH_Blindes
    local modele = ModeleLogo(e)
    if B.Formes and B.Formes[modele] then return suite() end
    local le = E.logoEdit
    if le then le.msg = "Chargement de la forme du véhicule…" end
    timer.Simple(0.05, function()
        if not E or E.logoEdit ~= le then return end
        B.FormeModele(modele)
        if le then le.msg = nil end
        suite()
    end)
end

-- Reprojette le logo (insigne, taille, rotation) à l'endroit déjà choisi
local function ReprojeterLogo(e)
    local B, le = LBDH_Blindes, E.logoEdit
    if not le or not le.base or not le.insigne then return end
    local modele = ModeleLogo(e)
    local forme = B.Formes and B.Formes[modele]
    if not forme then
        if le.logo then le.logo.l.id = le.insigne end
        return
    end
    local base = le.base
    local a = math.rad(le.rot)
    local u = base.u0 * math.cos(a) + base.n:Cross(base.u0) * math.sin(a)
    local l = { id = le.insigne, os = base.os, p = base.p, n = base.n, u = u, taille = le.taille }
    local ap = B.Apercus and B.Apercus[e.vid]
    local char = ap and ap.char
    local b = base.b or (IsValid(char) and char:LookupBone(base.os))
    if b and not base.rel then base.rel = B.RelOs(ap and ap.matrices, b) end
    local sommets, raison
    if b then sommets, raison = B.ProjeterLogo(forme, b, l, modele, base.rel) end
    if not sommets then
        le.msg = raison or "Pas de tôle ici."
        return
    end
    if le.logo and le.logo.maille then le.logo.maille:Destroy() end
    le.logo = { l = l, sommets = sommets, maille = B.MailleLogo(l, sommets) }
    le.msg, le.sans = nil, nil
end

-- Clic sur le véhicule : la visée est résolue pendant le prochain rendu (B.DessinerApercu)
local function ViserLogo(e, x, y)
    local le = E.logoEdit
    if not le then return end
    ChargerFormeLogo(e, function()
        local B = LBDH_Blindes
        le.visee = { x = x, y = y, forme = B.Formes and B.Formes[ModeleLogo(e)] }
    end)
end

-- Après le rendu : point visé → repère de l'os, droite du logo = droite de l'écran sur la tôle
local function SuiteLogo(e)
    local B, le = LBDH_Blindes, E.logoEdit
    if not le or le.id ~= e.id then return end
    local r = le.visee and le.visee.resultat
    if r ~= nil then
        le.visee = nil
        local ap = B.Apercus and B.Apercus[e.vid]
        if r and ap and IsValid(ap.char) then
            local modele = ModeleLogo(e)
            local inv = r.bm:GetInverse()
            local pl = inv * r.hit
            local nl = inv * (r.hit + r.n) - pl
            nl:Normalize()
            local dirl = inv * (r.hit + r.dir) - pl
            dirl:Normalize()
            local forme = B.Formes and B.Formes[modele]
            local rel = B.RelOs(ap.matrices, r.b)
            -- normale lissée sur un rayon du tiers de la taille du logo (chanfreins des arêtes)
            local lisse = forme and B.NormaleLissee(forme, r.b, pl, dirl, le.taille / 3, modele, rel)
            if lisse then nl = lisse end
            local d = inv * (r.hit + r.droite) - pl
            d = d - nl * d:Dot(nl)
            if d:LengthSqr() < 1e-6 then d = nl:Cross(Vector(0, 0, 1)) end
            d:Normalize()
            le.base = { b = r.b, os = ap.char:GetBoneName(r.b), p = pl, n = nl, u0 = d, rel = rel }
            ReprojeterLogo(e)
            P.Son(le.logo and "piece" or "clic")
        else
            le.msg = "Clique sur le véhicule."
            P.Son("clic")
        end
    end
    if le.reprojeter and RealTime() > le.reprojeter then
        le.reprojeter = nil
        ChargerFormeLogo(e, function() ReprojeterLogo(e) end)
    end
end

-- Roues simfphys d'un véhicule peignable (10/11, son retour : « les véhicules apparaissent sans leurs roues »). Les
-- jeeps, camions et semi-chenillés Panpito sont inscrits au !camo : ils passent par B.DessinerApercu, prévu pour les
-- chars (galets dans la caisse), qui ne pose aucune roue. On reprend les roues du rendu hors !camo (ModeleDe : essieu
-- du milieu, roues arrière des semi-chenillés retirées, roues fantômes Gredwitch écartées), en modèles libres placés
-- à chaque image sur le véhicule (vue.apres). Rend la liste { ent, pos, ang } et son champ .sol (bas des roues).
local function RouesPeignable(e)
    if e.rouesCS then return e.rouesCS end
    local liste = {}
    e.rouesCS = liste
    local m = ModeleDe(e)
    if not m or not IsValid(m.ent) then return liste end
    for _, r in pairs(m.ent.wheels or {}) do
        if IsValid(r) then
            local c = ClientsideModel(r:GetModel(), RENDERGROUP_OPAQUE)
            if IsValid(c) then
                c:SetNoDraw(true)
                c:SetModelScale(r:GetModelScale())
                liste[#liste + 1] = { ent = c, pos = m.ent:WorldToLocal(r:GetPos()), ang = m.ent:WorldToLocalAngles(r:GetAngles()) }
            end
        end
    end
    if #liste > 0 then liste.sol = m.sol end
    return liste
end

local function Eclairer(centre)
    render.SuppressEngineLighting(true)
    render.SetLightingOrigin(centre)
    render.ResetModelLighting(0.42, 0.43, 0.46)
    render.SetModelLighting(BOX_TOP, 1.05, 1.02, 0.96)
    render.SetModelLighting(BOX_BOTTOM, 0.2, 0.2, 0.18)
end

-- Rend le véhicule `e` dans la fenêtre vp ; rend la caméra et la géométrie (bornes, axe, os des armes)
local function RendreVehicule(e, vp, lacet, vue, blend)
    local geo = E.geo[e.id]
    if Peignable(e) then
        local B = LBDH_Blindes
        local g = Garage(e)
        local camo = g and g.camo or ""
        -- essai d'une peinture des caisses (cadenas) : sur l'aperçu seulement
        local essai = E.essai and E.essai.id == e.id and E.essai or nil
        if essai and essai.camo then camo = essai.camo end
        local hab = essai and essai.hab or (g and g.hab or "")
        local nom = g and g.nom ~= "" and g.nom or nil
        PoserPieces(e, ApercuDe(e))
        -- chenilles séparées des chars Gredwitch : dessinées juste après le char, à sa place
        local pistes = PistesSeparees(e.classe)
        local roues = RouesPeignable(e)
        vue.apres = nil
        if pistes or #roues > 0 then
            e.pistesCS = e.pistesCS or {}
            vue.apres = function(char)
                for _, ro in ipairs(roues) do
                    if IsValid(ro.ent) then
                        ro.ent:SetPos(char:LocalToWorld(ro.pos))
                        ro.ent:SetAngles(char:LocalToWorldAngles(ro.ang))
                        ro.ent:SetupBones()
                        ro.ent:DrawModel()
                    end
                end
                for i, mdl in ipairs(pistes or {}) do
                    local p = e.pistesCS[i]
                    if not IsValid(p) then
                        p = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
                        if not IsValid(p) then continue end
                        p:SetNoDraw(true)
                        e.pistesCS[i] = p
                    end
                    p:SetPos(char:GetPos())
                    p:SetAngles(char:GetAngles())
                    p:SetupBones()
                    p:DrawModel()
                end
            end
        end
        if vue.decor then
            -- bas visible du char (posé par ses os, dès qu'un rendu a relevé leurs matrices) et de ses chenilles
            local a0 = LBDH_Blindes.Apercus and LBDH_Blindes.Apercus[e.vid]
            local bas = BasRendu(e.modele, a0 and a0.matrices) or BasVisible(e.modele)
            for _, mdl in ipairs(pistes or {}) do
                local b = BasVisible(mdl)
                if b and (not bas or b < bas) then bas = b end
            end
            -- un véhicule à roues se pose sur ses pneus, pas sur son châssis
            if roues.sol and (not bas or roues.sol < bas) then bas = roues.sol end
            vue.solz = bas
            vue.camera = function(mn, mx)
                local c = Camera(mn, mx, vp, lacet, vue)
                return c.pos, c.ang, c.fov
            end
            vue.lumiere = LumiereDecor
            vue.sol = function(mn, mx) OmbreDecor(mn, mx, bas or mn.z, blend) end
        end
        render.SetBlend(blend)
        -- logo en cours de pose dans le parc (10/11) : il remplace celui du garage sur l'aperçu, avec sa visée
        local logo, visee = g and g.logo or nil, nil
        local le = E.logoEdit
        if le and le.id == e.id and E.mode == "peinture" and E.pt == 4 then
            if le.sans then logo = nil elseif le.logo then logo = le.logo end
            visee = le.visee
        end
        B.DessinerApercu(e.vid, camo, vp.x, vp.y, vp.w, vp.h, { vp.x, vp.y, vp.x + vp.w, vp.y + vp.h }, lacet, nom,
            hab, logo, visee, vue)
        render.SetBlend(1)
        if le and le.id == e.id then SuiteLogo(e) end
        local a = B.Apercus and B.Apercus[e.vid]
        if not a or not IsValid(a.char) then return nil end
        if not geo then
            local mn, mx = a.char:GetRenderBounds()
            local avant = P.AxeAvant(e.infos, a.char)
            local canon, mg = P.OsArmes(a.char, a.matrices, avant)
            geo = { mn = mn, mx = mx, avant = avant, canon = canon, mg = mg }
            E.geo[e.id] = geo
        end
        if not geo.basVu then
            -- bornes ramenées au bas visible : les repères de la fiche (vitesse au sol) ne visent plus le vide
            local bas = BasRendu(e.modele, a.matrices)
            if bas then
                for _, mdl in ipairs(pistes or {}) do
                    local b = BasVisible(mdl)
                    if b and b < bas then bas = b end
                end
                geo.basVu = true
                if bas > geo.mn.z then geo.mn = Vector(geo.mn.x, geo.mn.y, bas) end
            end
        end
        return Camera(geo.mn, geo.mx, vp, lacet, vue), geo
    end
    local m = ModeleDe(e)
    if not m then return nil end
    local ent = m.ent
    PoserPieces(e, ent)
    local mn, mx = ent:GetRenderBounds()
    if vue.decor then vue.solz = m.sol end
    local cam3 = Camera(mn, mx, vp, lacet, vue)
    cam.Start3D(cam3.pos, cam3.ang, cam3.fov, vp.x, vp.y, vp.w, vp.h, 4, 12000)
        render.ClearDepth()
        if vue.decor then
            render.SuppressEngineLighting(true)
            render.SetLightingOrigin(cam3.centre)
            LumiereDecor(cam3.ang)
            OmbreDecor(mn, mx, m.sol or mn.z, blend)
        else
            Eclairer(cam3.centre)
        end
        render.SetBlend(blend)
        if m.couleur then render.SetColorModulation(m.couleur.r / 255, m.couleur.g / 255, m.couleur.b / 255) end
        ent:DrawModel()
        for _, r in pairs(ent.wheels or {}) do if IsValid(r) then r:DrawModel() end end
        for _, p in ipairs(ent.pistes or {}) do if IsValid(p) then p:DrawModel() end end
        render.SetColorModulation(1, 1, 1)
        render.SetBlend(1)
        if not m.solRendu then
            -- bas posé par les os (voir BasRendu), pour les images suivantes
            m.solRendu = true
            local mats = {}
            for k = 0, ent:GetBoneCount() - 1 do mats[k] = ent:GetBoneMatrix(k) end
            local b = BasRendu(e.modele, mats)
            if b then
                local sol = b
                for _, r in pairs(ent.wheels or {}) do
                    if IsValid(r) then
                        local a, c = r:GetRenderBounds()
                        for _, x in ipairs({ a.x, c.x }) do for _, y in ipairs({ a.y, c.y }) do for _, z in ipairs({ a.z, c.z }) do
                            sol = math.min(sol, r:LocalToWorld(Vector(x, y, z)).z)
                        end end end
                    end
                end
                for _, p in ipairs(ent.pistes or {}) do
                    local bp = BasVisible(p:GetModel())
                    if bp then sol = math.min(sol, bp) end
                end
                m.sol = sol
            end
        end
        if not geo then
            -- matrices des os au repos : justes seulement pendant un rendu
            local mats = {}
            for k = 0, ent:GetBoneCount() - 1 do mats[k] = ent:GetBoneMatrix(k) end
            local avant = P.AxeAvant(e.infos, ent)
            local canon, mg = P.OsArmes(ent, mats, avant)
            -- bas ramené au bas visible (voir BasRendu) pour les repères de la fiche
            geo = { mn = Vector(mn.x, mn.y, math.max(mn.z, m.sol or mn.z)), mx = mx, avant = avant, canon = canon, mg = mg }
            E.geo[e.id] = geo
        end
        render.SuppressEngineLighting(false)
    cam.End3D()
    return cam3, geo
end

--------------------------------------------------------------------------------
-- Vignettes des peintures : rendu du char dans une RT, une par image, gardé
--------------------------------------------------------------------------------
local vignettes, aFaire = {}, {}
local VW, VH = 340, 212 -- format de l'image d'une tuile
local function Vignette(vid, camo, hab)
    local cle = vid .. "|" .. (camo or "") .. "|" .. (hab or "")
    local v = vignettes[cle]
    if not v then
        local nom = "lbdh_parc_v" .. util.CRC(cle)
        local rt = GetRenderTargetEx(nom, VW, VH, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE, 0, 0, IMAGE_FORMAT_RGBA8888)
        local mat = CreateMaterial(nom .. "_m", "UnlitGeneric", { ["$basetexture"] = rt:GetName(), ["$vertexcolor"] = "1" })
        mat:SetTexture("$basetexture", rt)
        v = { rt = rt, mat = mat, vid = vid, camo = camo or "", hab = hab or "" }
        vignettes[cle] = v
        aFaire[#aFaire + 1] = v
    end
    return v.pret and v.mat or nil
end
local function RendreUneVignette()
    local v = table.remove(aFaire, 1)
    if not v or not (LBDH_Blindes and LBDH_Blindes.DessinerApercu) then return end
    render.PushRenderTarget(v.rt)
    local fond = Limule.UI.Colors.Surface2 -- fond des tuiles (Surface2 de la lib)
    render.Clear(fond.r, fond.g, fond.b, 255, true, true)
    LBDH_Blindes.DessinerApercu(v.vid, v.camo, 0, 0, VW, VH, nil, 0, nil, v.hab, nil, nil, { zoom = 0.92, tangage = 18, dx = 0, dy = 0 })
    render.PopRenderTarget()
    v.pret = true
end

--------------------------------------------------------------------------------
-- Envois (mode garage de !camo : vehicule en dernier champ)
--------------------------------------------------------------------------------
local function EnvoyerChoix(e)
    -- regroupe les clics rapides : le serveur n'en garde qu'un toutes les 0,4 s
    timer.Create("LBDH_Parc_Choix", 0.45, 1, function()
        local g = Garage(e)
        if not g then return end
        net.Start("lbdh_blindes_choix")
        net.WriteString(g.camo or "")
        net.WriteString(g.hab or "")
        net.WriteString(e.vid)
        net.SendToServer()
    end)
end
local function EnvoyerNom(e, nom)
    net.Start("lbdh_blindes_nom")
    net.WriteString(nom or "")
    net.WriteString(e.vid)
    net.SendToServer()
end
local function RetirerLogo(e)
    net.Start("lbdh_blindes_logo")
    net.WriteString("")
    net.WriteUInt(0, 16)
    net.WriteString(e.vid)
    net.SendToServer()
end
-- Envoie le logo posé dans le parc (mêmes champs que l'atelier). Rend vrai s'il est parti.
local function PeindreLogo(e)
    local B, le = LBDH_Blindes, E.logoEdit
    if not le or le.id ~= e.id then return false end
    if not le.insigne then
        RetirerLogo(e)
        return true
    end
    if not le.logo then
        le.msg = "Clique d'abord sur le véhicule pour placer le logo."
        return false
    end
    local donnees = B.CoderMaille(le.logo.sommets)
    if #donnees == 0 or #donnees > 60000 then
        le.msg = "Logo trop complexe ici."
        return false
    end
    net.Start("lbdh_blindes_logo")
    net.WriteString(B.EcrireLogo(le.logo.l))
    net.WriteUInt(#donnees, 16)
    net.WriteData(donnees, #donnees)
    net.WriteString(e.vid)
    net.SendToServer()
    return true
end
local function DemanderPlafonds()
    A.Net.SendToServer("etat_demander", {})
end
P.Prevenus = P.Prevenus or {} -- « Me prévenir » demandés (vehicleId -> true), gardés d'un menu à l'autre
local function Plein(e, t)
    local pl = (t or (E and E.plafonds) or {})[e.id]
    return pl ~= nil and pl.max ~= nil and (pl.en_jeu or 0) >= pl.max
end
A.Net.Receive("place_libre", function(d)
    P.Prevenus[d.id] = nil
    P.Notifier("Une place s'est libérée : " .. d.nom .. ".", 8)
    P.Son("enregistrer")
    if E and IsValid(E.frame) then Reconstruire() end
end)
A.Net.Receive("etat", function(d)
    local t, enJeu, dehors = {}, {}, {}
    for _, l in ipairs(d.plafonds) do
        local en, mx, raison = l.en_jeu, l.max, l.raison
        t[l.id] = { en_jeu = en >= 0 and en or nil, max = mx > 0 and mx or nil, raison = raison ~= "" and raison or nil }
    end
    for _, c in ipairs(d.camp) do enJeu[c.id] = c.n end
    for _, x in ipairs(d.dehors) do
        dehors[#dehors + 1] = { id = x.id, m = x.m, sante = x.sante, proche = x.proche }
    end
    if not E or not IsValid(E.frame) then return end
    local e = Courant()
    local change = e and ((E.plafonds[e.id] ~= nil) ~= (t[e.id] ~= nil) or Plein(e) ~= Plein(e, t))
    E.plafonds, E.enjeu, E.dehors = t, enJeu, dehors
    if change then Reconstruire() end
end)
local function BasculerPrevenir(e)
    local on = not P.Prevenus[e.id]
    P.Prevenus[e.id] = on or nil
    A.Net.SendToServer("prevenir", { id = e.id, on = on })
    P.Son(on and "enregistrer" or "retour")
    if on then P.Notifier("Tu seras prévenu quand une place se libère.", 5) end
end

--------------------------------------------------------------------------------
-- Le menu (refait le 11/11 avec les composants de LimuleLib v3 : LimuleUIButton, LimuleUIIconButton,
-- LimuleUIScroll, LimuleUISurface, LimuleUIGrid, LimuleUIEntry, LimuleUISlider, LimuleUIText ; textes, cadres et
-- icônes par UI.TextMid, UI.RoundRect et UI.DrawIcon, couleurs lues dans UI.Colors au moment de dessiner).
-- Disposition validée gardée : bandeau doré et liste à gauche, boutons en bas à gauche, onglets en haut au centre,
-- boîte à droite, le véhicule en 3D au milieu sur le décor.
--------------------------------------------------------------------------------
local function Choisir(id, sansSon)
    if E.sel == id then return end
    E.sel = id
    E.pt = nil
    E.essai = nil
    E.entree = RealTime()
    E.cotes = {}
    local e = Courant()
    if PiecesDe(e) then
        E.mode = "equipement"
    elseif E.mode ~= "peinture" or not APeindre(e) then
        E.mode = "fiche"
    end
    if Peignable(e) then LBDH_Blindes.DemanderGarage(e.vid) end
    if e.acces then A.Net.SendToServer("pieces_demander", { id = e.id }) end
    if not sansSon then P.Son("page") end
    cookie.Set("lbdh_parc_dernier", tostring(id))
    LancerMoteur(e)
    Reconstruire()
    if IsValid(E.liste_p) and E.lignes and IsValid(E.lignes[id]) then E.liste_p:ScrollToChild(E.lignes[id]) end
end

local function Sortir(e)
    if E.sortie then return end
    E.sortie = RealTime()
    P.Son("tenue")
    if E.son then E.son:ChangePitch(140, 0.7) E.son:ChangeVolume(0.38, 0.3) end
    timer.Simple(0.85, function()
        if not E or not IsValid(E.frame) then return end
        A.Net.SendToServer("sortir", { id = e.id })
        -- 18/12 (demande d'Antonio) : dès que le serveur confirme la sortie (liste « vehicleSpawned » du RCD),
        -- le parc se ferme tout seul. Sans confirmation au bout de 1,6 s, c'est un refus (plafond, plateforme
        -- occupée…) : le RCD prévient, le véhicule revient et le menu reste ouvert, comme avant.
        local etat, n = E, 0
        timer.Create("LBDH_Parc_Sortie", 0.1, 16, function()
            n = n + 1
            if E ~= etat or not IsValid(etat.frame) or not etat.sortie then timer.Remove("LBDH_Parc_Sortie") return end
            if Sorti(e) then
                timer.Remove("LBDH_Parc_Sortie")
                if Fermer then Fermer() end
            elseif n >= 16 then
                E.sortie, E.entree = nil, RealTime()
                if E.son then E.son:ChangePitch(100, 0.5) E.son:ChangeVolume(0.2, 0.5) end
            end
        end)
    end)
end

local function ActionPrincipale()
    local x = Courant()
    if not x or not x.acces or E.sortie then P.Son("clic") return end
    if Sorti(x) then
        P.Son("retour")
        A.Net.SendToServer("rentrer", { id = x.id })
    elseif Plein(x) then
        P.Son("clic")
        P.Notifier("Plafond atteint : attends qu'une place se libère.", 4)
    else
        Sortir(x)
    end
end

-- Partagé avec les fichiers suivants du parc
I.M, I.DECOR, I.ChoisirDecor, I.CadreDecor, I.Fumees, I.Projeter = M, DECOR, ChoisirDecor, CadreDecor, Fumees, Projeter
I.LibererLogoEdit, I.LogoEdit, I.ChargerFormeLogo, I.ViserLogo, I.RendreVehicule, I.Vignette = LibererLogoEdit, LogoEdit, ChargerFormeLogo, ViserLogo, RendreVehicule, Vignette
I.RendreUneVignette, I.EnvoyerChoix, I.EnvoyerNom, I.PeindreLogo, I.DemanderPlafonds, I.Plein = RendreUneVignette, EnvoyerChoix, EnvoyerNom, PeindreLogo, DemanderPlafonds, Plein
I.BasculerPrevenir, I.Choisir, I.ActionPrincipale = BasculerPrevenir, Choisir, ActionPrincipale


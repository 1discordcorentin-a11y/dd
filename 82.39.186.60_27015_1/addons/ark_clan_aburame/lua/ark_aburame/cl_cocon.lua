-- oink.industries
-- lua source: addons/ark_clan_aburame/lua/ark_aburame/cl_cocon.lua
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

-- CLAN ABURAME : la RUCHE-COCON (client). Un cocon de soie geant (modele de chrysalide, agrandi et epaissi),
-- anime en quatre temps :
--   TISSAGE   : une tornade d'insectes jaillit du sol et se resserre ; la ruche se revele de la base au sommet
--               (plan de coupe) en grandissant avec un leger rebond ;
--   VIE       : elle respire (echelle non uniforme), tourne tres lentement, des insectes grouillent sur sa peau et
--               des lueurs violettes battent sous la soie ;
--   CHOC      : un coup la fait frissonner et projette une gerbe d'insectes depuis le point touche ;
--   ECLATEMENT: elle se dechire en quatre petales (meme modele, coupe en quartiers par deux plans) qui s'ouvrent,
--               basculent et tombent, pendant qu'une maree d'insectes jaillit du coeur.
-- API : ARK_COCON.Creer({ pos, lacet, echelle = { 2.9, 2.9, 2.5 }, tissage = 1.8 }) -> c
--       c:Choc(pos) ; c:Eclater(duree) ; c:Retirer()
ARK_COCON = ARK_COCON or {}
local CO = ARK_COCON

local MDL = "models/slayn/arkaia/arkaia_kikaichu_cocon/arkaia_kikaichu_cocon.mdl"
local HAUT = Vector(0, 0, 1)
local BAS = Vector(0, 0, -1)
local MAT_LUEUR = CreateMaterial("arkaia_aburame_cocon_lueur", "UnlitGeneric", {
    ["$basetexture"] = "sprites/light_glow02", ["$additive"] = 1, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$nocull"] = 1,
})
local colLueur = Color(160, 90, 255, 0)
local colBarre = Color(150, 95, 230, 230)
local angBarre = Angle(0, 0, 90)
-- corps du modele a l'echelle 1 (mesure sur ses sommets) : rayon 47, de z -6 a z 83 ; les fils de soie descendent
-- jusqu'a z -135 et s'ecartent a 220 u de l'axe
local R_CORPS, Z_BAS, Z_HAUT = 41, -6, 83
local CX, CY = -3.1, 12.6               -- centre du corps dans le repere du modele (decale de l'origine)
local Z_MIN, Z_MAX = -135, 83
-- points de la surface exterieure du corps (x, y, z, normale), extraits du modele : lueurs et insectes s'y posent
local SURFACE = {
    { -9.8, 33.9, 2.6, -0.01, 0.84, 0.54 }, { 0.9, 26.9, 19.0, 0.31, 0.95, -0.02 }, { -24.4, 24.0, 48.1, -0.76, 0.51, -0.40 },
    { -12.5, 14.0, 3.7, -0.97, 0.25, -0.02 }, { -3.4, 35.0, 37.1, -0.15, 0.99, -0.04 }, { -16.2, 5.8, 66.2, -0.88, -0.38, -0.28 },
    { 17.7, 23.6, 49.0, 0.58, 0.25, -0.78 }, { 7.0, 10.7, 15.1, 0.84, 0.06, 0.55 }, { -24.4, 10.9, 54.3, -0.81, 0.00, 0.58 },
    { -11.2, 23.1, 73.3, -0.53, 0.78, 0.32 }, { 13.4, 22.4, 29.1, 0.62, 0.41, -0.66 }, { 10.8, -8.2, 26.7, 0.52, -0.72, -0.45 },
    { -10.3, -11.5, 26.7, -0.28, -0.85, -0.45 }, { 9.6, 20.1, 60.1, 0.48, 0.35, 0.81 }, { -15.9, 3.4, 24.4, -0.36, -0.09, 0.93 },
    { -7.0, -12.6, 43.7, -0.08, -0.77, -0.63 }, { 30.3, 15.1, 25.1, 0.68, -0.41, 0.61 }, { 6.3, -14.2, 54.6, 0.28, -0.95, 0.15 },
    { 24.1, 10.9, 52.8, 0.94, 0.00, -0.33 }, { -19.4, -7.1, 47.6, -0.57, -0.71, -0.42 }, { 19.6, -3.6, 51.5, 0.80, -0.48, -0.37 },
    { 12.5, 6.3, 27.5, 0.94, -0.25, 0.23 }, { 6.3, 16.0, 0.1, 0.84, 0.54, 0.02 }, { -13.0, 21.7, 24.0, -0.30, 0.24, 0.92 },
    { -14.0, 26.1, 57.4, -0.42, 0.58, 0.70 }, { -38.6, 2.2, 42.1, -0.42, 0.67, 0.62 }, { 10.0, 13.8, 73.8, 0.74, 0.05, 0.68 },
    { -10.8, 9.2, 81.7, -0.60, -0.08, 0.80 }, { -27.9, 19.0, 34.6, -0.94, 0.31, -0.16 }, { -31.6, 6.2, 10.1, -0.69, -0.15, 0.71 },
    { 34.9, 5.2, 35.9, 0.41, -0.63, 0.66 }, { -24.2, -4.4, 34.6, -0.80, -0.58, -0.16 }, { -14.9, -23.8, 32.1, -0.75, -0.21, 0.62 },
    { 18.9, 21.4, 14.8, 0.04, 0.99, 0.15 }, { 12.8, -7.4, 4.0, 0.65, -0.51, 0.56 }, { -4.0, -15.0, 8.4, -1.00, -0.05, 0.07 },
    { -21.0, 38.3, 11.3, -0.19, 0.64, 0.75 }, { 1.8, 31.8, 58.1, 0.31, 0.75, 0.59 }, { -16.4, 44.4, 26.5, 0.55, 0.56, 0.62 },
    { -18.4, 32.1, 34.6, -0.58, 0.80, -0.16 }, { -11.7, -10.0, 59.7, -0.17, -0.75, 0.64 }, { -25.3, 40.1, 46.0, 0.34, 0.71, 0.62 },
    { -37.7, 11.8, 22.7, -0.18, 0.76, 0.62 }, { -5.3, -24.4, 51.5, -0.65, -0.44, 0.62 }, { 18.2, 3.6, 65.1, 0.42, -0.21, 0.88 },
}

-- point de surface i en monde (echelle non uniforme, cap du cocon, decale le long de la normale)
local function Surface(c, i, decal, out)
    local q = SURFACE[i]
    local e = c.echelle
    local lx, ly, lz = q[1] * e[1], q[2] * e[2], q[3] * e[3]
    local nx, ny, nz = q[4] / e[1], q[5] / e[2], q[6] / e[3]
    local l = math.sqrt(nx * nx + ny * ny + nz * nz)
    nx, ny, nz = nx / l, ny / l, nz / l
    local ca, sa = math.cos(math.rad(c.lacet)), math.sin(math.rad(c.lacet))
    out.x = c.pos.x + lx * ca - ly * sa + (nx * ca - ny * sa) * decal
    out.y = c.pos.y + lx * sa + ly * ca + (nx * sa + ny * ca) * decal
    out.z = c.pos.z + lz + nz * decal
    return out
end

local SON_RUCHE = "slayn/arkaia/arkaia_ermite_01/aburame_commun/boucle_ruche.wav"

-- LA VUE DU LANCEUR : enferme au coeur de sa ruche, il la voit de DEHORS, en grand. Camera orbitale autour du
-- cocon (la souris tourne autour), assez loin pour le voir entier, jamais dans un mur ; entree et sortie en
-- fondu depuis la vue de jeu. La camera de jeu (ark_core) cede tant que cette vue est active.
local vueDehors                      -- { c = cocon, t0, sortie }
local DIST_VUE = 650                 -- pour un cocon d'echelle 5,4 (corps ~440 u de haut) : il remplit l'ecran
local vueCam, vueAng = Vector(), Angle()
function CO.VueDehors(c) vueDehors = { c = c, t0 = CurTime() } end
local function VueActive(ply)
    return vueDehors ~= nil and ply == LocalPlayer()
end
ARK_CAM_CEDE = ARK_CAM_CEDE or {}
ARK_CAM_CEDE.Ruche = VueActive
hook.Add("CalcView", "ArkAburame_RucheDehors", function(ply, pos, ang, fov)
    if LAB and LAB.actif and not LAB.camJeu then return end
    local v = vueDehors
    if not v or ply ~= LocalPlayer() then return end
    local now = CurTime()
    local k = math.Clamp((now - v.t0) / 0.7, 0, 1)
    if v.sortie and now >= v.sortie then
        local s = math.Clamp((now - v.sortie) / 0.8, 0, 1)
        if s >= 1 then vueDehors = nil return end
        k = math.min(k, 1 - s)
    end
    k = k * k * (3 - 2 * k)
    local c = v.c
    local centre = c.centre
    -- orbite : la souris tourne autour ; on regarde un peu d'en haut, jamais d'en dessous
    vueAng.p = math.Clamp(ang.p + 12, -5, 55)
    vueAng.y = ang.y
    vueAng.r = 0
    local d = DIST_VUE * (c.echelle[1] / 5.4)
    local voulu = centre - vueAng:Forward() * d
    local tr = util.TraceLine({ start = centre, endpos = voulu, mask = MASK_SOLID_BRUSHONLY })
    local cible = tr.Hit and (tr.HitPos + tr.HitNormal * 8) or voulu
    -- depart et retour : la vue de jeu approchee (derriere la tete), pour un fondu sans saut
    local jeu = ply:EyePos() - ang:Forward() * 130 + Vector(0, 0, 12)
    vueCam:Set(LerpVector(k, jeu, cible))
    local regard = (centre - vueCam):Angle()
    vueAng:Set(LerpAngle(k, ang, regard))
    return { origin = vueCam, angles = vueAng, fov = (ARK_CamFov and ARK_CamFov(fov) or fov), drawviewer = true }
end)

local actifs = {}
local Cocon = {}
Cocon.__index = Cocon
local mat = Matrix()
local echV = Vector(1, 1, 1)
local tmp = Vector()

-- rebond de croissance : depasse un peu puis se pose
local function Rebond(k)
    if k >= 1 then return 1 end
    return 1 + math.sin(k * math.pi * 1.25) * (1 - k) * 0.35 - (1 - k) ^ 3
end

local function Dessiner(self)
    local c = self.ArkCocon
    if not c then return end
    local now = CurTime()
    local e = c.echelle
    local naissance = math.Clamp((now - c.t0) / c.tissage, 0, 1)
    local g = Rebond(naissance)
    -- respiration (plus ample juste apres un choc) et frisson
    local souffle = 0.035 * math.sin(now * 1.6)
    if c.tic and now > c.t0 + c.tissage then
        local ph = ((now - c.t0 - c.tissage) % c.tic) / c.tic
        souffle = souffle + 0.05 * math.exp(-ph * 9)
    end
    local frisson = c.choc and math.max(0, 1 - (now - c.choc) / 0.5) or 0
    local fr = frisson * 0.05 * math.sin(now * 55)
    echV.x = e[1] * g * (1 + souffle + fr)
    echV.y = e[2] * g * (1 + souffle - fr)
    echV.z = e[3] * g * (1 - souffle * 0.6)
    mat:Identity()
    mat:Scale(echV)
    self:EnableMatrix("RenderMultiply", mat)
    self:SetAngles(c.ang)
    -- suspendue, elle ondule doucement
    if c.flotte > 0 then
        tmp:Set(c.pos)
        tmp.z = tmp.z + math.sin(now * 0.8) * 6 * g
        self:SetPos(tmp)
    end
    -- revelation de la base du corps au sommet pendant le tissage
    local hBas = c.sol.z - 20
    local hHaut = c.pos.z + Z_HAUT * e[3]
    local ancien = render.EnableClipping(true)
    render.PushCustomClipPlane(BAS, -(hBas + (hHaut - hBas + 40) * math.min(1, naissance * 1.15)))
    local u = 1 - 0.45 * (1 - (c.vie or 1))
    render.SetColorModulation(u, u * 0.92, u)
    self:DrawModel()
    render.SetColorModulation(1, 1, 1)
    render.PopCustomClipPlane()
    render.EnableClipping(ancien)
end

-- petales de l'eclatement : le modele coupe en quartier par deux plans verticaux, deplace et bascule
local function DessinerPetale(self)
    local p = self.ArkPetale
    if not p then return end
    local c = p.cocon
    local now = CurTime()
    local k = math.Clamp((now - c.eclat) / c.dureeEclat, 0, 1)
    local ouvre = 1 - (1 - k) ^ 3
    local e = c.echelle
    -- le petale s'ecarte de l'axe et tombe ; ses deux plans de coupe le suivent (translation seule)
    tmp.x = c.pos.x + p.dir.x * 170 * ouvre
    tmp.y = c.pos.y + p.dir.y * 170 * ouvre
    tmp.z = c.pos.z - 240 * k * k
    self:SetPos(tmp)
    p.ang.p, p.ang.y, p.ang.r = 0, c.ang.y, 0
    self:SetAngles(p.ang)
    echV.x, echV.y, echV.z = e[1], e[2], e[3]
    mat:Identity()
    mat:Scale(echV)
    self:EnableMatrix("RenderMultiply", mat)
    render.SetBlend(1 - math.Clamp((k - 0.55) / 0.45, 0, 1))
    local n1, n2 = p.n1, p.n2
    local ancien = render.EnableClipping(true)
    render.PushCustomClipPlane(n1, n1.x * tmp.x + n1.y * tmp.y)
    render.PushCustomClipPlane(n2, n2.x * tmp.x + n2.y * tmp.y)
    self:DrawModel()
    render.PopCustomClipPlane()
    render.PopCustomClipPlane()
    render.EnableClipping(ancien)
    render.SetBlend(1)
end

function CO.Creer(def)
    local e = def.echelle or { 5, 5, 4.4 }
    -- pose : le corps repose au sol (les fils s'enfoncent) ; suspendu : les fils touchent le sol
    -- le corps est recentre sur le point vise (le modele n'est pas centre sur son origine), pointe a peine enfoncee
    local lacet = def.lacet or 0
    local ca, sa = math.cos(math.rad(lacet)), math.sin(math.rad(lacet))
    local ox, oy = CX * e[1], CY * e[2]
    -- flotte : la pointe du corps se tient a cette hauteur au-dessus du sol (Slayn, 03/11 : « plus haut, la elle rentre
    -- dans le sol ») ; les fils de soie descendent jusqu'au sol, amarres du cocon suspendu
    local pos = Vector(def.pos) + HAUT * ((def.suspendu and -Z_MIN or -Z_BAS) * e[3] + (def.flotte or 0))
    pos.x = pos.x - (ox * ca - oy * sa)
    pos.y = pos.y - (ox * sa + oy * ca)
    local m = ClientsideModel(MDL, RENDERGROUP_OPAQUE)
    if not IsValid(m) then return nil end
    local c = setmetatable({ ent = m, pos = pos, sol = Vector(def.pos), echelle = e, lacet = def.lacet or 0,
        ang = Angle(0, def.lacet or 0, 0), t0 = CurTime(), tissage = def.tissage or 1.8, lueurs = {} }, Cocon)
    c.flotte = def.flotte or 0
    m:SetPos(pos)
    m:SetAngles(c.ang)
    m:SetRenderBounds(Vector(-230, -230, Z_MIN) * 3.2, Vector(230, 230, Z_MAX) * 3.2)
    m.ArkCocon = c
    m.RenderOverride = Dessiner
    -- lueurs sous la soie : points sur un ellipsoide qui battent chacun a leur rythme
    local rx, rz = R_CORPS * e[1], (Z_HAUT - Z_BAS) * e[3] * 0.5
    local cz = pos.z + (Z_HAUT + Z_BAS) * 0.5 * e[3]
    c.centre, c.rx, c.rz = Vector(def.pos.x, def.pos.y, cz), rx, rz
    local points = {}
    for i = 1, #SURFACE do
        c.lueurs[i] = { p = Surface(c, i, 4, Vector()), f = math.Rand(0.8, 2), o = math.Rand(0, 6) }
        points[i] = Surface(c, i, 10, Vector())
    end
    if ARK_ESSAIM then
        -- tissage : tornade d'insectes qui jaillit du sol et se resserre autour du cocon naissant
        -- les insectes arrivent des arbres, des buissons et de l'herbe alentour, puis s'enroulent en tornade
        c.tornade = ARK_ESSAIM.Creer({ pos = c.sol, ancre = c.sol, depart = c.sol + HAUT * 10, departs = ARK_ESSAIM.Sources(c.sol, 28, 750),
            grappes = 120, forme = "colonne", params = { rayon = rx * 1.8, hauteur = rz * 2.4, rotation = 6, echelle = 0.65 },
            voile = 0.45, naissance = 0.25, eclats = 0.4 })
        c.tornade:Forme("colonne", c.tornade.P, 1.6)
        timer.Simple(c.tissage * 0.55, function()
            if c.tornade then c.tornade:Forme("colonne", { ancre = c.sol, rayon = rx * 1.1, hauteur = rz * 2.1, rotation = 8, echelle = 0.5 }, 0.6) end
        end)
        timer.Simple(c.tissage + 0.2, function() if c.tornade then c.tornade:Dissiper(0.8) c.tornade = nil end end)
        -- vie : des insectes grouillent sur la peau du cocon (boule etiree a sa forme)
        timer.Simple(c.tissage * 0.7, function()
            if c.fin then return end
            c.peau = ARK_ESSAIM.Creer({ pos = c.pos, ancre = c.centre, depart = c.sol + HAUT * 20, grappes = #points * 2, forme = "points",
                params = { points = points, echelle = 0.38 }, voile = 0.15, naissance = 0.8, eclats = 0.5 })
        end)
    end
    actifs[#actifs + 1] = c
    return c
end

-- ordres du serveur : 1 tisser, 2 choc (point, reserve restante), 3 eclater (brisee ?)
local parId = {}
net.Receive("ArkAburame_Cocon", function()
    local op, id = net.ReadUInt(2), net.ReadUInt(16)
    if op == 1 then
        local sol, lacet, e, tissage, ttl, tic = net.ReadVector(), net.ReadFloat(), net.ReadFloat(), net.ReadFloat(), net.ReadFloat(), net.ReadFloat()
        local flotte = net.ReadFloat()
        local proprio, coeur, montee, debut = net.ReadEntity(), net.ReadFloat(), net.ReadFloat(), net.ReadFloat()
        if parId[id] then parId[id]:Retirer() end
        local c = CO.Creer({ pos = sol, lacet = lacet, echelle = { e, e, e * 0.88 }, tissage = tissage, flotte = flotte })
        if c then
            c.ttl = CurTime() + ttl c.vie = 1 c.tic = tic c.proprio = proprio parId[id] = c
            -- le grondement de la ruche, porte par le lanceur enferme en son coeur, tenu jusqu'a l'eclatement
            local porteur = IsValid(proprio) and proprio or c.ent
            c.son = IsValid(porteur) and CreateSound(porteur, SON_RUCHE) or nil
            if c.son then
                c.son:SetSoundLevel(82)
                c.son:PlayEx(0, 92)
                c.son:ChangeVolume(1, tissage)
            end
            -- le lanceur voit sa ruche de dehors, en grand
            if proprio == LocalPlayer() then CO.VueDehors(c) end
        end
        -- le lanceur est emporte au coeur du cocon : meme tenue que le serveur, predite ici (aucun a-coup)
        if proprio == LocalPlayer() then
            ARK_ABURAME = ARK_ABURAME or {}
            ARK_ABURAME.Tenues = ARK_ABURAME.Tenues or {}
            ARK_ABURAME.Tenues[proprio] = { de = sol, vers = sol + Vector(0, 0, coeur), t0 = CurTime() + debut, montee = montee,
                fin = CurTime() + ttl }
        end
        return
    end
    local c = parId[id]
    if not c then return end
    if op == 2 then
        local p, frac = net.ReadVector(), net.ReadFloat()
        c:Choc(p)
        c.vie = frac
    elseif op == 3 then
        local brise = net.ReadBool()
        c:Eclater(brise and 1.2 or 1.8)
        parId[id] = nil
        if c.proprio == LocalPlayer() and ARK_ABURAME and ARK_ABURAME.Tenues then ARK_ABURAME.Tenues[c.proprio] = nil end
    end
end)

function Cocon:Choc(p)
    self.choc = CurTime()
    if ARK_ESSAIM and p then
        local g = ARK_ESSAIM.Creer({ pos = p, ancre = p, depart = p, grappes = 14, forme = "nuage",
            params = { rayon = 90, haut = 0, aplati = 0.8, echelle = 0.35 }, voile = 0.2, naissance = 0.05, eclats = 0.6 })
        g:Dissiper(0.9)
    end
end

function Cocon:Eclater(duree)
    duree = duree or 1.6
    if self.eclat then return end
    self.eclat, self.dureeEclat = CurTime(), duree
    -- quatre petales : chacun = le modele coupe en quartier (deux plans passant par l'axe)
    self.petales = {}
    for i = 0, 3 do
        local a = math.rad(self.ang.y + i * 90 + 45)
        local d = Vector(math.cos(a), math.sin(a), 0)
        local a1, a2 = math.rad(self.ang.y + i * 90), math.rad(self.ang.y + i * 90 + 90)
        -- normales des deux plans, tournees vers l'interieur du quartier
        local n1 = Vector(-math.sin(a1), math.cos(a1), 0)
        local n2 = Vector(math.sin(a2), -math.cos(a2), 0)
        local m = ClientsideModel(MDL, RENDERGROUP_OPAQUE)
        if IsValid(m) then
            m:SetPos(self.pos)
            m:SetRenderBounds(Vector(-230, -230, Z_MIN) * 3.2, Vector(230, 230, Z_MAX) * 3.2)
            m.ArkPetale = { cocon = self, dir = d, n1 = n1, n2 = n2, ang = Angle() }
            m.RenderOverride = DessinerPetale
            self.petales[#self.petales + 1] = m
        end
    end
    if IsValid(self.ent) then self.ent:SetNoDraw(true) end
    if ARK_ESSAIM then
        local cz = self.centre
        local b = ARK_ESSAIM.Creer({ pos = cz, ancre = cz, depart = cz, grappes = 140, forme = "nuage",
            params = { rayon = self.rx * 2.6, haut = 0, aplati = 0.55, echelle = 0.9 }, voile = 0.5, naissance = 0.05, eclats = 0.5 })
        b:Dissiper(duree + 0.8)
    end
    if self.peau then self.peau:Forme("tapis", { ancre = self.sol, rayon = self.rx * 2.2, rotation = 0.5, echelle = 0.5 }, 0.6) self.peau:Dissiper(duree) end
    if self.tornade then self.tornade:Dissiper(0.3) end
    if self.son then self.son:FadeOut(1.0) end
    if vueDehors and vueDehors.c == self then vueDehors.sortie = CurTime() + duree * 0.5 end
    self.fin = CurTime() + duree + 0.2
end

function Cocon:Retirer()
    if self.son then self.son:Stop() end
    if vueDehors and vueDehors.c == self then vueDehors.sortie = CurTime() end
    if self.peau then self.peau:Dissiper(0.3) end
    if self.tornade then self.tornade:Dissiper(0.3) end
    self.fin = 0
end

hook.Add("PostDrawTranslucentRenderables", "ArkAburame_Cocons", function(depth, skybox)
    if skybox or depth then return end
    if #actifs == 0 then return end
    local now = CurTime()
    for i = #actifs, 1, -1 do
        local c = actifs[i]
        if c.ttl and now >= c.ttl and not c.eclat then c:Eclater(1.2) end
        if c.fin and now >= c.fin then
            if c.son then c.son:Stop() end
            if IsValid(c.ent) then c.ent:Remove() end
            for _, p in ipairs(c.petales or {}) do if IsValid(p) then p:Remove() end end
            table.remove(actifs, i)
        elseif not c.eclat then
            -- lueurs violettes qui battent sous la soie, une fois le cocon tisse
            local k = math.Clamp((now - c.t0 - c.tissage * 0.8) / 0.6, 0, 1)
            if k > 0 then
                render.SetMaterial(MAT_LUEUR)
                local bat = 0
                if c.tic then bat = math.exp(-(((now - c.t0 - c.tissage) % c.tic) / c.tic) * 6) end
                for _, l in ipairs(c.lueurs) do
                    local f = math.max(0, math.sin(now * l.f * (1 + (1 - (c.vie or 1)) * 2) + l.o))
                    colLueur.a = math.min(255, (120 * f * f + 110 * bat) * k)
                    render.DrawSprite(l.p, 90, 90, colLueur)
                end
                -- reserve de la ruche, au-dessus d'elle, tournee vers le regard
                if c.vie and c.centre then
                    angBarre.y = EyeAngles().y - 90
                    tmp.x, tmp.y, tmp.z = c.centre.x, c.centre.y, c.centre.z + c.rz + 60
                    cam.Start3D2D(tmp, angBarre, 0.6)
                        surface.SetDrawColor(0, 0, 0, 170 * k)
                        surface.DrawRect(-160, 0, 320, 18)
                        colBarre.a = 230 * k
                        surface.SetDrawColor(colBarre)
                        surface.DrawRect(-157, 3, 314 * math.Clamp(c.vie, 0, 1), 12)
                    cam.End3D2D()
                end
            end
        end
    end
end)


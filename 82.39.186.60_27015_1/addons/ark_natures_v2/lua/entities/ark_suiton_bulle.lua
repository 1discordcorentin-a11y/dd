-- oink.industries
-- lua source: addons/ark_natures_v2/lua/entities/ark_suiton_bulle.lua
-- Suiton (Arkaia) : BULLE D'EAU 3D de la Bruine d'eau (rang D), bd9. ADAPTATION demandee par l'user (20/11 ~18:30 : « faire une boule
-- d'eau [...] au-dessus de l'utilisateur et les projectiles sortent de la bulle d'eau » ; ~22:45 : « je veux une bulle en 3d pas un truc
-- flat tu capte ? »). Remplace le sprite plat de bd8 (systeme _bulle, garde au manifeste).
-- Entite serveur (reseau : position, debut, derniere pulsation, instant d'eclat) ; rendu CLIENT : une sphere maillee
-- (arkaia_storm_suiton_bruine_bulle3d.mdl, UV sphere 48 x 32, rayon 48 u, conversion bd9_lanceur_ajouts.py) dessinee 3 fois :
--   1. coque interieure (x 0,86) : croissants blancs ADDITIFS qui tournent (TextureScroll) ;
--   2. coque d'eau (x 0,97) : eau toon cyan translucide, veines de caustique, ecume nette (TextureScroll lent), faces arriere visibles ;
--   3. coque exterieure (x 1) : REFRACT a carte de normales d'ondes = vraie deformation de ce qui est derriere (volume) ;
--   + liseré lumineux face camera pose exactement sur la silhouette (fresnel du bord blanc de bd8, en 3D).
-- bd9b : 4e coque (x 0,985) de veines de caustique additives qui defilent a l'envers -> caustiques qui ondulent ; bord qui scintille.
-- Vie : se forme en 0,3 s (echelle 0 -> 1 avec leger depassement), tremble (echelle par axe, sinus), pulse a chaque jet (NetworkVar
-- Pulse posee par la technique), eclate a ~1,28 s (gonfle et s'efface en 0,12 s ; gouttes et bruine = PCF _bulle_fx).
-- Style toon de la reference de l'user (video Suiton Kama RP). Textures faites ici.

-- bd11 (user 21/11 : « la boule es moche ») : sphere CLAIRE (teinte cyan legere, plus foncee en bas), 3 rubans blancs en orbite,
-- veines fines, reflet toon, liseré epais lumineux + halo ; ecume seulement a la formation (boule qui tourbillonne).

-- bd12 (user 21/11 : « elle es pas assez cartoon ») : rendu DESSIN ANIME : sphere orientee face camera (matcap), contour epais
-- (coque x 1,09), 3 bandes dures + reflets nets, 2 traits de tourbillon qui tournent ; ecume seulement a la formation.

-- bd13 (user 21/11 : « dégeulasse fait comme le tiktok stp ») : COPIE de la bulle Kama RP (rubans de formation, bulle bosselee
-- cyan lumineuse a volutes, reseaux d ecume « gruyere » qui tournent, halo additif). Cel-shading bd12 retire.

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Bulle d'eau (Suiton)"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

ARK_SUITON = ARK_SUITON or {}
local E = ARK_SUITON
local MDL = "models/slayn/arkaia/arkaia_storm/suiton_bruine/arkaia_storm_suiton_bruine_bulle3d.mdl"
local DOS = "slayn/arkaia/arkaia_storm/suiton_bruine/arkaia_storm_suiton_bruine_bulle3d_"
local SPHERE = "models/slayn/arkaia/arkaia_storm/suiton_bruine/arkaia_storm_suiton_bruine_sphere.mdl"   -- bd23 : sphere fine
E.BULLE3D = E.BULLE3D or {
    mdl = MDL,
    rayon = 48,              -- rayon du maillage (u)
    formation = 0.55,        -- s (bd10 : 0,3 -> 0,55 s, formation BIEN visible, user « ya pas d anim quand elle ce forme ? »)
    lisere = 0.95,           -- silhouette dans le sprite du liseré (textures_projectiles_bd8.R_LISERE)
}

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "T0")
    self:NetworkVar("Float", 1, "Pulse")
    self:NetworkVar("Float", 2, "Eclat")
end

function ENT:UpdateTransmitState() return TRANSMIT_PVS end

if SERVER then
    function ENT:Initialize()
        -- 06/12 : le serveur ne monte pas les articles V2 (« Model missing » en console avec MDL) ; l'entite n'est jamais
        -- dessinee (le client dessine ses ClientsideModel, bornes posees a la main) : simple support, comme les autres
        self:SetModel("models/hunter/plates/plate.mdl")
        self:DrawShadow(false)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_NONE)
        self:SetNotSolid(true)
    end

    -- o : { pos, ang, vie (s, defaut 1,6), eclat (s apres le debut, defaut 1,28) }
    function E.BulleEau(o)
        local e = ents.Create("ark_suiton_bulle")
        if not IsValid(e) then return nil end
        e:SetPos(o.pos)
        e:SetAngles(o.ang or angle_zero)
        e:Spawn()
        e:Activate()
        e:SetT0(CurTime())
        e:SetPulse(-1)
        e:SetEclat(o.eclat or 1.28)
        SafeRemoveEntityDelayed(e, o.vie or 1.6)
        return e
    end

    function E.BullePulse(e)
        if IsValid(e) and e:GetClass() == "ark_suiton_bulle" then e:SetPulse(CurTime()) end
    end
    return
end

-- ============================================================= client
local MATS = {}
local function Mat(n)
    if not MATS[n] then MATS[n] = Material(DOS .. n) end
    return MATS[n]
end

-- sortie « avec depassement » (easeOutBack adouci) : 0 -> ~1,07 -> 1
local function Sortie(x)
    local c1 = 1.1
    local c3 = c1 + 1
    return 1 + c3 * (x - 1) ^ 3 + c1 * (x - 1) ^ 2
end

function ENT:Initialize()
    self:SetRenderBounds(Vector(-90, -90, -90), Vector(90, 90, 90))
    self.CSM = ClientsideModel(MDL, RENDERGROUP_TRANSLUCENT)
    if IsValid(self.CSM) then
        self.CSM:SetNoDraw(true)
        self.CSM:SetPos(self:GetPos())
    end
    self.SPH = ClientsideModel(SPHERE, RENDERGROUP_TRANSLUCENT)          -- bd23 : bulle en vraie sphere maillee
    if IsValid(self.SPH) then self.SPH:SetNoDraw(true) end
end

function ENT:OnRemove()
    if IsValid(self.CSM) then self.CSM:Remove() end
    if IsValid(self.SPH) then self.SPH:Remove() end
end

-- echelle par axe et opacite a l'instant t (s depuis le debut)
function ENT:Etat(t)
    local B = E.BULLE3D
    -- bd10 : 0 -> 40 % de la formation : petite boule d'ECUME au centre qui grossit en tourbillonnant (eau encore absente) ;
    -- puis gonflement avec depassement jusqu'a la taille finale (l'onde d'ecume de fin = PCF _bulle_fx a 0,55 s)
    local u = math.Clamp(t / B.formation, 0, 1)
    local f
    if u < 0.4 then
        f = 0.05 + 0.2 * (u / 0.4)
    else
        f = 0.25 + 0.75 * Sortie((u - 0.4) / 0.6)
    end
    if t >= B.formation then f = 1 end
    local w = 2 * math.pi
    local sx = 1 + 0.035 * math.sin(w * 3.1 * t)
    local sy = 1 + 0.035 * math.sin(w * 3.7 * t + 1.3)
    local sz = 1 - 0.03 * math.sin(w * 3.4 * t + 0.6)
    local p = self:GetPulse()
    if p and p > 0 then
        local dp = CurTime() - p
        if dp >= 0 and dp < 0.3 then
            local k = math.sin(dp / 0.3 * math.pi) * (1 - dp / 0.3) * 0.1
            sx, sy, sz = sx * (1 + k), sy * (1 + k), sz * (1 - 0.6 * k)
        end
    end
    local a = 1
    local te = t - (self:GetEclat() or 1.28)
    if te > 0 then
        a = math.Clamp(1 - te / 0.08, 0, 1)            -- bd18 : plus d'agrandissement (double image au fondu), effacement en 0,08 s
    end
    return Vector(sx, sy, sz) * f, a, u
end

function ENT:Draw() end

-- bd16 : la bulle est une SPHERE RENDUE HORS JEU (lancer de rayons : ecume a trous definis en 3D qui tourne, eau toon a fresnel,
-- volutes continues, bord cyan, lueur courte) : 32 images a 24 i/s depuis l'apparition, jouees en sprite face camera ; l'image est
-- choisie ici depuis la naissance de CETTE bulle ($frame), pas de boucle a raccord. Ondulation de la silhouette par l'echelle (+-5 %).
local B16_FPS, B16_N, B16_R = 16, 16, 0.82          -- bd22 (user : « mauvaise qualitee ») : 16 images 1024 px a 16 i/s, UN mip (textures_projectiles_bd8.B22_*)

-- bd24 : bulle = rendu de la Prison pc8 (validee par l'user). Grille du maillage dynamique, ondes, lumieres fixes du monde.
local NL, NB = 40, 28
local GRILLE = {}
local ONDES = {
    { d = Vector(0.3, 0.8, 0.5):GetNormalized(), k = 4.0, w = 3.0, a = 0.029 },
    { d = Vector(-0.7, 0.2, 0.6):GetNormalized(), k = 5.5, w = -3.9, a = 0.021 },
    { d = Vector(0.5, -0.6, -0.4):GetNormalized(), k = 7.0, w = 4.8, a = 0.014 },
    { d = Vector(0, 0, 1), k = 3.0, w = 1.9, a = 0.019 },
}
for j = 0, NB do
    GRILLE[j] = {}
    local lat = -math.pi / 2 + math.pi * j / NB
    for i = 0, NL do
        local lon = 2 * math.pi * i / NL
        local d = Vector(math.cos(lat) * math.cos(lon), math.cos(lat) * math.sin(lon), math.sin(lat))
        local pr = {}
        for k, o in ipairs(ONDES) do pr[k] = d:Dot(o.d) end
        GRILLE[j][i] = { d = d, pr = pr }
    end
end
local LUMIERES = {
    { Vector(0.3, 0.2, 1):GetNormalized(), 0.14, 0.85 },
    { Vector(-0.6, 0.45, 0.5):GetNormalized(), 0.08, 0.6 },
}
local COINS = { { 0, 0 }, { 1, 0 }, { 1, 1 }, { 0, 1 } }

-- 05/12 (optimisation, Slayn : « plus aucune technique ne doit lag ») : grille de la bulle en TABLEAUX DE NOMBRES recycles
-- (comme ark_suiton_prison). Avant : ~25 000 tables / Vector par image -> ramasse-miettes -> a-coups. Memes calculs, meme ordre.
local NV = (NB + 1) * (NL + 1)
local NO = #ONDES
local GX, GY, GZ, GP = {}, {}, {}, {}
local QX, QY, QZ = {}, {}, {}
for k = 1, NO do GP[k] = {} end
for j = 0, NB do
    for i = 0, NL do
        local g = GRILLE[j][i]
        local id = j * (NL + 1) + i + 1
        GX[id], GY[id], GZ[id] = g.d.x, g.d.y, g.d.z
        for k = 1, NO do GP[k][id] = g.pr[k] end
    end
end
for j = 0, NB - 1 do
    for i = 0, NL - 1 do
        local n = (GRILLE[j][i].d + GRILLE[j][i + 1].d + GRILLE[j + 1][i + 1].d + GRILLE[j + 1][i].d) * 0.25
        local q = j * NL + i + 1
        QX[q], QY[q], QZ[q] = n.x, n.y, n.z
    end
end
-- 08/12 soir (relais, FPS de la guerre a 74 joueurs : Bulle +2,9 ms, Prison +2,9 ms par image quand elle est visible) : NIVEAU DE
-- DETAIL selon la taille a l'ecran. La grille 40 x 28 est prise un sommet sur PAS (1, 2 ou 4) : 4 ou 16 fois moins de sommets et
-- d'appels mesh.* quand la boule est petite a l'ecran. Ecart de la silhouette (fleche d'un polygone de n = 40 / PAS cotes,
-- r (1 - cos(pi / n))) : moins d'un pixel (PasGrille). PAS = 1 : grille complete, memes sommets, memes appels qu'avant
-- (D1 = 1, DL = NL + 1). Normales des grands quads (QXP) : moyenne de leurs 4 coins, comme celles des petits.
local PAS, D1, DL = 1, 1, NL + 1
local QXP, QYP, QZP = { [1] = QX }, { [1] = QY }, { [1] = QZ }
for _, p in ipairs({ 2, 4 }) do
    local qx, qy, qz = {}, {}, {}
    for j = 0, NB - p, p do
        for i = 0, NL - p, p do
            local n = (GRILLE[j][i].d + GRILLE[j][i + p].d + GRILLE[j + p][i + p].d + GRILLE[j + p][i].d) * 0.25
            local q = j * NL + i + 1
            qx[q], qy[q], qz[q] = n.x, n.y, n.z
        end
    end
    QXP[p], QYP[p], QZP[p] = qx, qy, qz
end
-- rayon de la boule a l'ecran (px) = Rv / dist x (largeur / 2) / tan(fov / 2), fov horizontal REEL de la vue (GetViewSetup().fov,
-- deja a l'echelle de l'ecran). Fleche : PAS 2 (20 cotes) = 0,0123 r, < 1 px sous 80 px ; PAS 4 (10 cotes) = 0,049 r, < 1 px sous 20 px.
-- 18/12 (relais : version allegee SEULEMENT en modes PERFORMANCE et ULTRA de l'ecran « Mode FPS », regle de Slayn « viser les PC
-- faibles, modes selon le PC ») : taille a l'ecran comptee x 0,5 (boost) ou x 0,35 (ultra), donc grille reduite plus pres, et un
-- seul halo additif au lieu de deux. Mode QUALITE : 1 et deux halos, rendu identique.
local BUL_K, BUL_HALO2 = 1, true
local function LireModeBulle()
    local F = ARK_FPS
    local m = F and isfunction(F.Choix) and F.Choix() or nil
    BUL_K = (m == "boost" and 0.5) or (m == "ultra" and 0.35) or 1
    BUL_HALO2 = BUL_K == 1
end
hook.Add("ARK_FPS_Change", "ArkSuitonBulle_Mode", LireModeBulle)
hook.Add("InitPostEntity", "ArkSuitonBulle_Mode", LireModeBulle)
LireModeBulle()
local function PasGrille(Rv, dist)
    local vs = render.GetViewSetup and render.GetViewSetup()
    local fov = vs and vs.fov or 90
    local larg = vs and vs.width or ScrW()
    local rpx = Rv / math.max(dist, 1) * (larg * 0.5) / math.tan(math.rad(math.Clamp(fov, 1, 170)) * 0.5) * BUL_K
    if rpx < 20 then return 4 elseif rpx < 80 then return 2 end
    return 1
end
local OA, OK, OW = {}, {}, {}
for k, o in ipairs(ONDES) do OA[k], OK[k], OW[k] = o.a, o.k, o.w end
local PX, PY, PZ, FRV, MM, AL = {}, {}, {}, {}, {}, {}
local FOND, DEVANT = {}, {}
-- 06/12 (passe 3) : mesh.Position(x, y, z) en nombres, sans Vector tampon (meme flottant, un appel C de moins par sommet)
-- mode 1 : corps de devant (Cf) ; 2 : fond (Cb) ; 3 : halo additif (h2 = intensite de la coque)
-- 08/12 (optimisation FPS, comme le Futon 09cf29f47) : les quads CONSECUTIFS d'une meme rangee sont emis en BANDE DE TRIANGLES :
-- (i, j+1), (i, j), (i+1, j+1), (i+1, j)... Memes sommets (memes valeurs), memes triangles, meme sens (diagonale (i, j) - (i+1, j+1)
-- comme MATERIAL_QUADS) ; seul l'ordre des 2 triangles d'un quad NON plie change (sans effet). Des sommets doubles relient les suites
-- (triangles vides : aucun pixel). ~42 % d'appels Lua -> C en moins (harnais). STRIP = false : quads comme avant (meme flux).
local STRIP = true
local SEQ = {}                                            -- ordre des sommets a emettre (tableau recycle)
local EX, EY, EZ = 0, 0, 0                                -- oeil de la vue en cours (pose par DrawTranslucent)
-- quad PLIE a l'ecran : v1 et v3 du meme cote du plan (oeil, v0, v2) -> ses 2 triangles se recouvrent et leur ordre compte
-- (bord de la silhouette, ~3 % des quads). Hors pli, les 2 triangles ne partagent aucun pixel : leur ordre ne change rien.
local function Plie(a_)
    local c = a_ + DL + D1
    local x0, y0, z0 = PX[a_] - EX, PY[a_] - EY, PZ[a_] - EZ
    local x2, y2, z2 = PX[c] - EX, PY[c] - EY, PZ[c] - EZ
    local nx, ny, nz = y0 * z2 - z0 * y2, z0 * x2 - x0 * z2, x0 * y2 - y0 * x2
    local b, d = a_ + D1, a_ + DL
    local s1 = nx * (PX[b] - EX) + ny * (PY[b] - EY) + nz * (PZ[b] - EZ)
    local s2 = nx * (PX[d] - EX) + ny * (PY[d] - EY) + nz * (PZ[d] - EZ)
    return s1 * s2 > 0
end
-- relie la suite precedente par des sommets doubles (triangles vides) ; le 1er vrai triangle de x tombe a la parite voulue
local function Joindre(nv, x, impair)
    if nv > 0 then SEQ[nv + 1] = SEQ[nv] SEQ[nv + 2] = x nv = nv + 2 end
    if (nv % 2 == 1) ~= impair then nv = nv + 1 SEQ[nv] = x end
    return nv
end
local function EmettreGrille(L, n, mode, ech, px0, py0, pz0, h2, aB)
    if n == 0 then return end
    local nv = 0
    if STRIP then
        local coupe = true
        for q = 1, n do
            local a_ = L[q]
            if mode ~= 3 and Plie(a_) then                -- quad plie (hors halo additif) : seul, (i+1, j), (i, j), (i+1, j+1), (i, j+1)
                nv = Joindre(nv, a_ + D1, true)              -- depart impair : (v0 v1 v2) puis (v0 v2 v3), l'ordre exact des quads
                SEQ[nv + 1], SEQ[nv + 2], SEQ[nv + 3], SEQ[nv + 4] = a_ + D1, a_, a_ + DL + D1, a_ + DL
                nv = nv + 4
                coupe = true
            else
                if coupe or L[q - 1] ~= a_ - D1 then       -- debut d'une suite (rangee, trou ou apres un pli) : (i, j+1), (i, j)
                    nv = Joindre(nv, a_ + DL, false)
                    SEQ[nv + 1] = a_ + DL SEQ[nv + 2] = a_ nv = nv + 2
                    coupe = false
                end
                SEQ[nv + 1] = a_ + DL + D1 SEQ[nv + 2] = a_ + D1 nv = nv + 2
            end
        end
        mesh.Begin(MATERIAL_TRIANGLE_STRIP, nv - 2)
    else
        for q = 1, n do
            local a_ = L[q]
            SEQ[nv + 1], SEQ[nv + 2], SEQ[nv + 3], SEQ[nv + 4] = a_, a_ + D1, a_ + DL + D1, a_ + DL
            nv = nv + 4
        end
        mesh.Begin(MATERIAL_QUADS, n)
    end
    do
        for v = 1, nv do
            local id = SEQ[v]
            if ech then mesh.Position(px0 + (PX[id] - px0) * ech, py0 + (PY[id] - py0) * ech, pz0 + (PZ[id] - pz0) * ech)
            else mesh.Position(PX[id], PY[id], PZ[id]) end
            if mode == 1 then
                local m = MM[id]
                mesh.Color(28 + 74 * m, 172 + 74 * m, 236 + 19 * m, 255 * AL[id])
            elseif mode == 2 then
                local m = MM[id]
                mesh.Color(22 + 40 * m, 130 + 60 * m, 210 + 30 * m, 255 * AL[id] * 0.6)
            else
                local k = (FRV[id] ^ 4) * h2 * aB
                mesh.Color(40 * k, 210 * k, 255 * k, 255)
            end
            mesh.TexCoord(0, 0.5, 0.5)
            mesh.AdvanceVertex()
        end
    end
    mesh.End()
end

-- 08/12 (optimisation FPS, image identique) : le halo est ADDITIF ($additive + $vertexcolor, sans ecriture de profondeur, brouillard
-- vers le noir) : un quad dont les 4 sommets ont tous leurs canaux < 0,5 (0 une fois mis en octet, arrondi comme tronque) n'ajoute
-- rien a l'image. Ces quads (face a la camera, loin de la silhouette : ~16 % du halo) ne sont plus emis ; les autres gardent leur ordre.
-- Le test refait le calcul exact de la couleur (255 * k, canal le plus fort) de EmettreGrille.
local HALO = {}
local function FiltrerHalo(L, n, h2, aB)
    local m = 0
    for q = 1, n do
        local a_ = L[q]
        if 255 * ((FRV[a_] ^ 4) * h2 * aB) >= 0.5 or 255 * ((FRV[a_ + D1] ^ 4) * h2 * aB) >= 0.5
            or 255 * ((FRV[a_ + DL + D1] ^ 4) * h2 * aB) >= 0.5 or 255 * ((FRV[a_ + DL] ^ 4) * h2 * aB) >= 0.5 then
            m = m + 1
            HALO[m] = a_
        end
    end
    return m
end

local function Sortie24(x)
    local c1 = 1.1
    local c3 = c1 + 1
    return 1 + c3 * (x - 1) ^ 3 + c1 * (x - 1) ^ 2
end

function ENT:DrawTranslucent()
    -- bd16 (relecteur sur bd15 : « assiette blanche a pois bleus », disque plat ; user : « je veux une bulle en 3d pas un truc flat »)
    local csm = self.CSM
    local t = CurTime() - (self:GetT0() or CurTime())
    local s, a, u = self:Etat(t)
    if a <= 0.001 then return end
    local pos = self:GetPos()
    local R = E.BULLE3D.rayon
    local F = E.BULLE3D.formation
    local vers_cam = EyePos() - pos
    if vers_cam:LengthSqr() < 1 then vers_cam = Vector(1, 0, 0) end
    vers_cam:Normalize()
    local haut = EyeAngles():Up()
    haut = haut - vers_cam * haut:Dot(vers_cam)
    if haut:LengthSqr() < 1e-4 then haut = Vector(0, 0, 1) end
    haut:Normalize()
    -- formation : 2 rubans opaques a GROSSES bandes bleu / blanc qui s'enroulent vers le centre
    local aR = a * (t < F * 0.8 and 1 or math.Clamp(1 - (t - F * 0.8) / (F * 0.15), 0, 1))
    if aR > 0.001 and IsValid(csm) then
        local function Ruban(ech, ang, p)
            local m = Matrix()
            m:Scale(ech)
            csm:EnableMatrix("RenderMultiply", m)
            csm:SetPos(p or pos)
            csm:SetAngles(ang)
            csm:SetupBones()
            render.MaterialOverride(Mat("k16_ruban"))
            render.SetBlend(aR)
            csm:DrawModel()
        end
        -- bd18 (relecteur : rubans geants qui retrecissent comme une pelote) : 2 rubans PLUS PETITS qui viennent de l'exterieur (cote
        -- et dessous) et CONVERGENT en spirale vers le point de la bulle ; aucun lien avec le lanceur
        -- bd19 (relecteur : reprendre les GRANDS rubans de bd17, >= 1,2 x le diametre final, enroules autour du centre ; toujours
        -- venus de l'exterieur, jamais du lanceur) : grands rubans qui arrivent de l'exterieur et s'enroulent autour du centre
        local sp = math.Clamp(t / (F * 0.8), 0, 1)
        for i = 0, 1 do
            local th = (i * 180 + 40) + sp * 300
            local rr = R * 1.4 * (1 - sp) ^ 1.5
            local o = Vector(math.cos(math.rad(th)), math.sin(math.rad(th)), (i == 0 and -0.35 or 0.2) * (1 - sp)) * rr
            local k = 1.6 - 0.3 * sp
            Ruban(Vector(k, k, k * 0.85), Angle(18 - 48 * i, (i == 0 and 1 or -1) * t * 560 + i * 180, 25 * i), pos + o)
        end
        render.MaterialOverride(nil)
        render.SetBlend(1)
    end
    -- bd24 : bulle de la Prison pc8 (validee) : boule d'eau cyan lumineuse cabossee qui ondule (maillage dynamique), Fresnel par
    -- sommet, volutes bleu fonce a coeur cyan (4K) qui coulent, halo additif en coques 3D, 2 petits reflets de lumiere fixe ; pas de
    -- victime : eau plus dense au centre. Remplace le rendu bd23 (traits / eau / bord face camera, gardes sur le disque).
    local t_app = F * 0.82
    local aB = a * math.Clamp((t - t_app) / (F * 0.1), 0, 1)
    local sph = self.SPH
    if aB > 0.001 then
        local w = 2 * math.pi
        local moy = (s.x + s.y + s.z) / 3
        local uu = math.Clamp((t - t_app) / 0.35, 0, 1)
        local Rv = R * moy * (0.85 + 0.15 * Sortie24(uu))
        local tour = 260 * (1 - uu) ^ 2
        local cam = EyePos()
        -- (05/12 : tableaux recycles, voir EmettreGrille) pas de victime : eau plus dense au centre
        local px0, py0, pz0 = pos.x, pos.y, pos.z
        local cx, cy, cz = cam.x, cam.y, cam.z
        EX, EY, EZ = cx, cy, cz                               -- 08/12 : oeil pour Plie (bandes)
        local dist = math.sqrt((cx - px0) ^ 2 + (cy - py0) ^ 2 + (cz - pz0) ^ 2)
        PAS = PasGrille(Rv, dist)                -- 08/12 soir : niveau de detail (voir PasGrille)
        D1, DL = PAS, PAS * (NL + 1)
        for jg = 0, NB, PAS do for ig = 0, NL, PAS do
            local id = jg * (NL + 1) + ig + 1
            local dep = 0
            for k = 1, NO do dep = dep + OA[k] * math.sin(OK[k] * GP[k][id] - OW[k] * t) end
            local sr = Rv * (1 + dep)
            local dx, dy, dz = GX[id], GY[id], GZ[id]
            local x, y, z = px0 + dx * sr, py0 + dy * sr, pz0 + dz * sr
            PX[id], PY[id], PZ[id] = x, y, z
            local vx, vy, vz = cx - x, cy - y, cz - z
            local vl = math.sqrt(vx * vx + vy * vy + vz * vz)
            local f = vl > 0 and 1 - math.abs((dx * vx + dy * vy + dz * vz) / vl) or 1
            FRV[id] = f
            MM[id] = f ^ 1.6
            AL[id] = math.min(0.68 + 0.3 * f ^ 2, 0.97) * aB
        end end
        local nf, nd = 0, 0
        local QXa, QYa, QZa = QXP[PAS], QYP[PAS], QZP[PAS]
        for j = 0, NB - PAS, PAS do
            for i = 0, NL - PAS, PAS do
                local a_ = j * (NL + 1) + i + 1
                local b_, c_, d_ = a_ + D1, a_ + DL + D1, a_ + DL
                local mx = (PX[a_] + PX[b_] + PX[c_] + PX[d_]) * 0.25
                local my = (PY[a_] + PY[b_] + PY[c_] + PY[d_]) * 0.25
                local mz = (PZ[a_] + PZ[b_] + PZ[c_] + PZ[d_]) * 0.25
                local q = j * NL + i + 1
                if QXa[q] * (cx - mx) + QYa[q] * (cy - my) + QZa[q] * (cz - mz) < 0 then nf = nf + 1 FOND[nf] = a_
                else nd = nd + 1 DEVANT[nd] = a_ end
            end
        end
        local function Coque(mat, k, ang, r, g, b, bl, dos)
            if not IsValid(sph) then return end
            local m = Matrix()
            m:Scale(Vector(1, 1, 1) * (Rv * k / 48))
            sph:EnableMatrix("RenderMultiply", m)
            sph:SetPos(pos)
            sph:SetAngles(ang)
            sph:SetupBones()
            render.MaterialOverride(mat)
            render.SetColorModulation(r, g, b)
            render.SetBlend(bl)
            if dos then render.CullMode(MATERIAL_CULLMODE_CW) end
            sph:DrawModel()
            if dos then render.CullMode(MATERIAL_CULLMODE_CCW) end
        end
        local function Reinit()
            render.MaterialOverride(nil)
            render.SetColorModulation(1, 1, 1)
            render.SetBlend(1)
        end
        local angA = Angle(8 * math.sin(w * 0.2 * t), 14 * t + tour, 6 * math.sin(w * 0.17 * t + 1))
        local angB = Angle(-9 * math.sin(w * 0.18 * t + 2), -10 * t - 0.6 * tour, 20)
        local MV, PA, PB = Mat("k24_voile"), Mat("k24_pinceau_a"), Mat("k24_pinceau_b")
        render.SetMaterial(MV)
        EmettreGrille(FOND, nf, 2, nil, px0, py0, pz0)
        Coque(PA, 0.97, angA, 0.7, 0.75, 0.85, 0.7 * aB, true)
        Coque(PB, 0.965, angA, 0.7, 0.8, 0.9, 0.5 * aB, true)
        Reinit()
        render.SetMaterial(MV)
        EmettreGrille(DEVANT, nd, 1, nil, px0, py0, pz0)
        Coque(PA, 0.985, angB, 1, 1, 1, aB, false)
        Coque(PB, 0.98, angB, 1, 1, 1, aB, false)
        Reinit()
        render.SetMaterial(Mat("k24_halo"))
        EmettreGrille(HALO, FiltrerHalo(DEVANT, nd, 0.9, aB), 3, 1.045, px0, py0, pz0, 0.9, aB)      -- 08/12 : quads nuls sautes
        if BUL_HALO2 then EmettreGrille(HALO, FiltrerHalo(DEVANT, nd, 0.45, aB), 3, 1.1, px0, py0, pz0, 0.45, aB) end
        render.SetMaterial(Mat("k24_reflet3d"))
        for _, L in ipairs(LUMIERES) do
            local h = L[1] + vers_cam
            h:Normalize()
            local taille = Rv * L[2]
            render.DrawQuadEasy(pos + h * (Rv * 1.012), h, taille, taille * 0.55, Color(190, 245, 255, math.floor(255 * aB * L[3])), 0)
        end
    end
    -- bd18 : GERBE blanche irreguliere a l'impact des rubans (1,2 -> 1,5 x le diametre, avec gouttes), 0,15 s au plus
    -- bd19 : etoile / gerbe plate retiree (relecteur) ; la gerbe d'impact reste en gouttes PCF (c7)
    local te = t - F * 0.78
    if false and te > 0 and te < 0.15 then
        local k = 1.2 + 0.3 * te / 0.15
        local al = te < 0.1 and 1 or (1 - (te - 0.1) / 0.05)
        render.SetMaterial(Mat("k16_eclat"))
        render.DrawQuadEasy(pos, vers_cam, 2 * R * k, 2 * R * k, Color(255, 255, 255, math.floor(255 * al * a)), 180)
    end
end


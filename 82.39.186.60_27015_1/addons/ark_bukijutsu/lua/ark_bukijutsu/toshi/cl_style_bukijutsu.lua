-- oink.industries
-- lua source: addons/ark_bukijutsu/lua/ark_bukijutsu/toshi/cl_style_bukijutsu.lua
-- ark_bukijutsu/toshi/cl_style_bukijutsu.lua (02/12/2026) : theme TenTen du style « Bukijutsu » d'ark_toshi (client, dessin
-- seulement). Les coups, la garde, l'elan, la rotation du corps, les reactions et les effets sont ceux du nouveau combat ; ce
-- fichier ajoute par-dessus, pour un joueur dont le style est « Bukijutsu » :
--   - le grand rouleau vert porte en travers des hanches (etui du rouleau net du rang D) tant qu'il est en mode combat ;
--   - l'arme du coup (Ark_Toshi.Coups[...].arme : kunai, naginata, gourdin), tenue avec la prise mesuree dans Storm
--     (donnees_m1.lua, image par image), avec une trainee doree.
-- V5 (Toshi sur la V4 : « tu peux ameliorer encore sur le fait ou tu switch les armes ») : chaque changement d'arme est mis en
-- scene, comme les armes qui sortent du rouleau dans Storm (clip J12 : eclat du rouleau, pof, l'arme part du rouleau) :
--   - SORTIE, au debut du coup (pendant la prise d'elan, avant le contact) : le sceau du rouleau s'allume et le rouleau se gonfle,
--     un eclat et un petit pof a l'embouchure du cote de la main, un fil de chakra court du rouleau a la main, et l'arme se pose
--     dans la main par une mise a l'echelle rapide (0,3 -> 1,1 -> 1 en 0,13 s) avec un pof leger ;
--   - RETOUR : l'arme precedente quitte la main tout de suite et est aspiree dans le rouleau (0,17 s, elle tourne et rapetisse,
--     trainee de chakra), petit pof a l'arrivee. Jamais deux armes dans la meme main ; la nouvelle arrive 0,045 s apres ;
--   - meme arme d'un coup a l'autre (gourdin, coups 3 -> 4 -> finisher) : la prise passe en 0,12 s de l'ancienne a la nouvelle
--     (plus de saut ni de rotation au changement d'anim, ni au passage de la main gauche a la main droite du finisher) ;
--   - finisher : (V6c : le gourdin ne grandit plus : manche trop epais pour la main, relecture bkm6l) ;
--   - retour en garde : la derniere arme rentre dans le rouleau.
-- V6 (Toshi : « sois minutieux, y a encore des trucs qui vont pas » ; liste du coordinateur, image par image) :
--   - coups 3 a 5 : le gourdin cloute de TenTen (1teneff1_bok, models/ark_bukijutsu/m1/bok.mdl) TENU PAR LE MANCHE, dans l'axe
--     du cote qui frappe du kon de Storm (le kon, perche de 2 m tenue au tiers, traversait le corps et le sol) ;
--   - le rouleau porte de Storm (2tenbod1 : maillage 2teneff1_scr, models/ark_bukijutsu/m1/rouleau_porte.mdl), a sa taille et a
--     sa place du jeu (en travers du bas du dos, 29 u de long, 11 u de diametre), texture du jeu ; il s'allume quand une arme en
--     sort ; les armes sortent et rentrent par l'embouchure du cote de la main ;
--   - kunai x 1,6 (lisible) avec une trainee plus marquee ;
--   - doigts fermes sur le manche (main qui tient l'arme, et l'autre main quand l'anim Storm la pose sur le manche) : rappel
--     BuildBonePositions ajoute APRES celui du proxy d'ark_toshi (ses os sont deja poses : on ne touche que les doigts) ;
--   - orientation : chaque coup est tourne d'un lacet constant (champ « lacet » du coup) pour que l'arme frappe droit devant au
--     contact, et le haut du corps est ramene vers la cible (40 % de l'ecart du buste, borne a 45 degres) ;
--   - finisher : l'arme rentre dans le rouleau des que l'estoc est fini (image 34), avant le retour en garde.
-- V6b (relecture image par image de bkm6b) : rouleau au ton de Storm (echelle de tons compensee, plus de vert fluo) ; un coup
-- dont le depart est recale sur le serveur reste le meme coup ; l'arme est dessinee des la reception du coup (jamais absente
-- entre deux coups).
-- Corps dessine : celui du proxy d'ark_toshi (ply.Ark_Toshi_Proxy.corps) quand il est affiche, sinon le joueur.
-- V6q ALLEGEE (10/12/2026, outils : _travail\m1opt\gen_m1opt.py) : meme image et memes coups que la V6q validee, moins de calcul :
--   os cherches une fois par modele ; maillages des armes prepares a l'entree en jeu ; rien pour un joueur hors du champ de la camera ;
--   plus de doigts au-dela de D_DOIGTS, plus rien au-dela de D_TOUT ; rotations d'os en nombres.
local B = ARK_BUKIJUTSU
local T = B.TOSHI
if not T or not T.Pret then return end
if jit and jit.off then jit.off(true, true) end       -- LuaJIT recompilait sans fin ces fonctions pleines d'appels au moteur (pics) : interpretees
local Z = Vector(0, 0, 1)
local D_DOIGTS, D_TOUT = 2500, 5000                -- u : un doigt y fait moins de 2 px, puis l'arme entiere moins de 10 px
local COTES = { "L", "R" }
local floor, max, min, Clamp, cos, sin, pi = math.floor, math.max, math.min, math.Clamp, math.cos, math.sin, math.pi
local PO, TC, CO, AV = mesh.Position, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex
local M_TR = Material("ark_bukijutsu/fx/bk_trainee")
-- fil de chakra (texture du fil du rang A) vu a travers le corps : du rouleau, dans le dos, a la main, devant (bkm5b : cache)
local M_FIL = CreateMaterial("ark_bk_m1_fil", "UnlitGeneric", { ["$basetexture"] = "ark_bukijutsu/fx/bk_a3_fil", ["$additive"] = "1",
    ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$nocull"] = "1", ["$ignorez"] = "1" })
-- V6o : meme fil, cache par le corps (retour en garde en orbite derriere le dos)
local M_FIL_Z = CreateMaterial("ark_bk_m1_fil_z", "UnlitGeneric", { ["$basetexture"] = "ark_bukijutsu/fx/bk_a3_fil", ["$additive"] = "1",
    ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$nocull"] = "1" })
local M_ECLAT = Material("ark_bukijutsu/fx/bk_a_eclat")
-- lueur du sceau : l'etui du rouleau redessine en additif bleu (bkm5a : un carre de sceau face camera faisait une grille bleue)
local M_LUEUR = CreateMaterial("ark_bk_m1_lueur", "UnlitGeneric", { ["$basetexture"] = "vgui/white", ["$additive"] = "1", ["$nocull"] = "1" })

-- temps des changements d'arme (s)
-- V6d (relecture bkm6n : « le gourdin apparait d'un coup dans la main », « la naginata tombe au sol ») : la nouvelle arme SORT DU
-- ROULEAU et vole jusqu'a la main (VOL), l'ancienne retrecit tout de suite vers la main et vole jusqu'a l'embouchure (RETOUR)
local VOL = 0.13              -- la nouvelle arme vole de l'embouchure du rouleau a la main (0,3 -> 1)
local DELAI_VOL = 0.03        -- quand l'arme d'avant rentre par la meme embouchure : elle part d'abord
local RETOUR = 0.17           -- l'arme precedente est aspiree dans le rouleau
local RETOUR_MAIN = 0.09      -- V6m : meme arme qui change de main (gourdin, coup 4 -> finisher) : retour court et direct (V6n : 0,11 -> 0,09)
local FONDU_PRISE = 0.12      -- meme arme : passage de l'ancienne prise a la nouvelle
local FLASH = 0.22            -- sceau du rouleau (lueur bleue discrete : bkm5b, 0,85 = rouleau tout cyan)

-- armes : modele, axe du manche dans le MDL (x ou z), point de prise (u, sur cet axe), echelle, pointe / base de la trainee
local ARMES = {
    -- V6b : kunai x 0,95 (relectures bkm6f / bkm6i : x 1,3 puis 1,1 = « presque la longueur d'un bras », « 3 longueurs de main » ;
    -- V5 : 0,81 « se lit mal ») ; trainee un peu moins vive
    -- V6d : « bout » = extremite opposee a la pointe (bornes des MDL) : l'arme rentre dans le rouleau la pointe devant, jusqu'au bout
    kunai = { mdl = "models/ark_bukijutsu/kunai.mdl", axe = "x", prise = -9, ech = 0.95, pointe = Vector(16.8, 0, 0), base = Vector(2, 0, 0),
              bout = Vector(-16.4, 0, 0), trainee = { vmin = 150, al = 200 }, retourLent = true },
    naginata = { mdl = "models/ark_bukijutsu/m1/naginata.mdl", axe = "z", prise = 2, ech = 1.15, pointe = Vector(0, 0, 40.9), base = Vector(0, 0, 27),
                 bout = Vector(0, 0, -5.9) },
    kon = { mdl = "models/ark_bukijutsu/m1/kon.mdl", axe = "z", prise = 0, ech = 1.0, pointe = Vector(0, 0, 57.8), base = Vector(0, 0, 44) },
    -- V6 : gourdin cloute (90 u de long dans le MDL : manche 0 -> 31, tete cloutee 31 -> 90), tenu a 9 u du bout du manche,
    -- dans l'axe du kon de Storm vers sa pointe (manche = distance origine -> pointe du kon).
    -- V6b : echelle 0,55 (50 u, ~95 cm, sa taille a elle ~72 u) : a 0,9 (81 u) il etait plus long qu'elle, « longue perche » (bkm6f)
    -- V6c : rayon x 0,8 (manche 1,1 u, comme la hampe de la naginata) : a 1,35 u (et 1,6 au finisher agrandi) le manche traversait la
    -- paume et les doigts restaient en griffe (relecture bkm6l)
    bok = { mdl = "models/ark_bukijutsu/m1/bok.mdl", axe = "z", prise = 9, ech = 0.55, pointe = Vector(0, 0, 90), base = Vector(0, 0, 40),
            manche = 57.8, radial = 0.8, bout = Vector(0, 0, 0) },
}
T.ARMES = ARMES
local STYLE = T.STYLE

-- sequence du coup -> definition (lue dans Ark_Toshi.Coups du style)
local PAR_SEQ
local function ParSeq()
    -- V6p : la variante (sh_ark_bukijutsu_toshi_garde.lua) peut changer le finisher a chaud : table relue
    if PAR_SEQ and not T._ParSeqSale then return PAR_SEQ end
    T._ParSeqSale = nil
    PAR_SEQ = {}
    for cle, c in pairs(Ark_Toshi.Coups or {}) do
        if string.StartWith(cle, STYLE .. "_") and c.arme and c.exec and c.exec[1] and c.exec[1].choix then
            local e = c.exec[1]
            PAR_SEQ[e.choix[1]] = { cle = cle, arme = c.arme, final = c.final, don = c.don, rate = e.rate or 1, jusqua = e.jusqua,
                lacet = c.lacet, rangement = c.rangement, deuxMains = c.deux_mains, face = c.face }
        end
    end
    return PAR_SEQ
end

-- ── maillages v3 et lumiere (meme recette que le rang A / le M1, code propre) ──────────────────────────────────────────────
local LUM = { { type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(0.62, 0.62, 0.66), dir = Vector(0.35, -0.3, -0.89):GetNormalized() } }
local LUM_VIDE = {}
local function Lumiere(oui)
    if oui then
        render.SuppressEngineLighting(true)
        render.ResetModelLighting(0.36, 0.37, 0.42)
        render.SetModelLighting(BOX_TOP, 0.56, 0.57, 0.6)
        render.SetModelLighting(BOX_FRONT, 0.44, 0.45, 0.5)
        render.SetModelLighting(BOX_BACK, 0.4, 0.41, 0.47)
        render.SetModelLighting(BOX_BOTTOM, 0.26, 0.27, 0.33)
        render.SetLocalModelLights(LUM)
    else
        render.SetLocalModelLights(LUM_VIDE)
        render.SuppressEngineLighting(false)
    end
end
local MESHES = {}
local function Maillages(mdl, garder)
    local cle = mdl .. (garder and "#f" or "")
    if MESHES[cle] ~= nil then return MESHES[cle] end
    local ok, data = pcall(util.GetModelMeshes, mdl, 0, 0)
    if not ok or not data or #data == 0 then MESHES[cle] = false return false end
    local L, matC = {}, nil
    for _, g in ipairs(data) do
        local f = string.GetFileFromFilename(g.material or "")
        if string.find(f, "contour", 1, true) and (not garder or garder(f)) then matC = Material(g.material) end
    end
    for _, g in ipairs(data) do
        local nom = g.material or ""
        local f = string.GetFileFromFilename(nom)
        if g.triangles and #g.triangles > 0 and not string.find(f, "contour", 1, true) and (not garder or garder(f)) then
            local m = Mesh()
            m:BuildFromTriangles(g.triangles)
            local mat
            for _, c in ipairs({ "ark_bukijutsu/m1/v3_" .. f, "ark_bukijutsu/v3/" .. f }) do
                local x = Material(c)
                if not x:IsError() then mat = x break end
            end
            L[#L + 1] = { mesh = m, mat = mat or Material(nom) }
            if matC and not matC:IsError() then
                local T2, tr = {}, g.triangles
                for i = 1, #tr - 2, 3 do
                    for _, j in ipairs({ i, i + 2, i + 1 }) do
                        local v = tr[j]
                        local n = v.normal or Z
                        T2[#T2 + 1] = { pos = v.pos + n * 0.4, normal = -n, u = v.u, v = v.v }
                    end
                end
                local mc = Mesh()
                mc:BuildFromTriangles(T2)
                L[#L + 1] = { mesh = mc, mat = matC }
            end
        end
    end
    MESHES[cle] = #L > 0 and L or false
    return MESHES[cle]
end
local function Dessiner(mdl, m, garder)
    local ms = Maillages(mdl, garder)
    if not ms then return end
    Lumiere(true)
    cam.PushModelMatrix(m)
    for _, s in ipairs(ms) do render.SetMaterial(s.mat) s.mesh:Draw() end
    cam.PopModelMatrix()
    Lumiere(false)
end

-- ── courbes ──────────────────────────────────────────────────────────────────────────────────────────────────────────────
local function Lisse(x) x = Clamp(x, 0, 1) return x * x * (3 - 2 * x) end
local function Rebond(x)                                   -- 0 -> 1 avec un depassement (~ +10 %) : l'arme « se pose »
    x = Clamp(x, 0, 1) - 1
    return 1 + 2.70158 * x * x * x + 1.70158 * x * x
end
local function Bosse(age, d) if age < 0 or age > d then return 0 end return sin(pi * age / d) end
local function Bezier(a, c, b, u) local v = 1 - u return a * (v * v) + c * (2 * v * u) + b * (u * u) end
local function Cubique(a, c1, c2, b, u) local v = 1 - u return a * (v * v * v) + c1 * (3 * v * v * u) + c2 * (3 * v * u * u) + b * (u * u * u) end
local function RotAxe(v, k, a)                          -- rotation de v autour de l'axe unitaire k (Rodrigues), a en degres
    local r = math.rad(a)
    local c, s = cos(r), sin(r)
    return v * c + k:Cross(v) * s + k * (k:Dot(v) * (1 - c))
end
-- V6d : tourne le repere (fw, up) d'une fraction t de la rotation la plus courte qui amene le vecteur unitaire a sur b
local function TournerCadre(fw, up, a, b, t, memo)
    local ax = a:Cross(b)
    local s, c = ax:Length(), a:Dot(b)
    if s < 1e-4 then
        if c > 0 then return fw, up end
        ax = (memo and memo.ax) or (math.abs(a.z) < 0.9 and a:Cross(Z) or a:Cross(Vector(1, 0, 0)))
        ax:Normalize()
    else
        ax = ax * (1 / s)
    end
    local th = math.deg(math.atan2(s, c))
    -- V6j : au-dela de 90 degres, l'axe garde le sens de l'image d'avant (sinon bascule de 180 degres en 1 image, bkm7a)
    if memo then
        if memo.ax and th > 90 and ax:Dot(memo.ax) < 0 then ax = -ax th = 360 - th end
        memo.ax = ax
    end
    local ang = th * t
    return RotAxe(fw, ax, ang), RotAxe(up, ax, ang)
end
-- V6d : matrice d'une arme (axes unitaires fw / up, echelle s, rayon propre) dont le point local « anc » est en W
local function MatriceDe(fw, up, s, A, anc, W)
    local m = Matrix()
    m:SetForward(fw) m:SetUp(up) m:SetRight(fw:Cross(up))
    local sr = s * ((A.axe == "z" and A.radial) or 1)
    m:Scale(Vector(sr, sr, s))
    m:SetTranslation(W - m * anc)
    return m
end

-- ── corps affiche et prise ────────────────────────────────────────────────────────────────────────────────────────────────
local function Corps(ply)
    local p = ply.Ark_Toshi_Proxy
    if p and p.map and IsValid(p.corps) and not p.corps:GetNoDraw() then return p.corps end
    return ply
end
-- indice de l'os garde par entite et par modele (modele verifie une fois par image) ; un os absent n'est retenu que si le modele est charge
local NOMS = setmetatable({}, { __mode = "k" })
local function Os(e, nom)
    local N = NOMS[e]
    local im = FrameNumber()
    if not N or N.im ~= im then
        local md = e:GetModel()
        if not N or N.modele ~= md then N = { modele = md, ids = {} } NOMS[e] = N end
        N.im = im
    end
    local i = N.ids[nom]
    if i == nil then
        i = e:LookupBone(nom)
        if i then N.ids[nom] = i
        elseif e:LookupBone("ValveBiped.Bip01_Pelvis") then N.ids[nom] = false end
    end
    if i then return e:GetBoneMatrix(i) end
end
local NOM_MAIN = {}
for _, c in ipairs(COTES) do
    local p = "ValveBiped.Bip01_" .. c .. "_"
    NOM_MAIN[c] = { p .. "Hand", p .. "Finger0", p .. "Finger1", p .. "Finger2", p .. "Finger4", p .. "UpperArm", p .. "Forearm" }
end
-- poing droit : centre de la prise, axe auriculaire -> index (l'arme sort cote pouce), avant = vers les jointures
local function Poing(e)
    local mh, m1, m2, m4 = Os(e, "ValveBiped.Bip01_R_Hand"), Os(e, "ValveBiped.Bip01_R_Finger1"), Os(e, "ValveBiped.Bip01_R_Finger2"), Os(e, "ValveBiped.Bip01_R_Finger4")
    if not (mh and m1 and m2 and m4) then return end
    local ph, p1, p2, p4 = mh:GetTranslation(), m1:GetTranslation(), m2:GetTranslation(), m4:GetTranslation()
    local axe = p1 - p4
    if axe:LengthSqr() < 0.01 then return end
    axe:Normalize()
    local j = (p1 + p2 + p4) / 3
    local avant = j - ph
    avant = avant - axe * avant:Dot(axe)
    if avant:LengthSqr() < 0.01 then return end
    avant:Normalize()
    return j - avant * 0.9, axe, avant
end
-- V6b : centre de prise d'une main ("L" / "R") : un peu en arriere des jointures, decale cote paume (cote du pouce), ou passe
-- le manche ; la normale de la paume est orientee vers la base du pouce
local function Paume(e, cote)
    local s = NOM_MAIN[cote]
    local mh, m0, m1, m2, m4 = Os(e, s[1]), Os(e, s[2]), Os(e, s[3]), Os(e, s[4]), Os(e, s[5])
    if not (mh and m1 and m2 and m4) then return end
    local ph, p1, p2, p4 = mh:GetTranslation(), m1:GetTranslation(), m2:GetTranslation(), m4:GetTranslation()
    local axe = p1 - p4
    if axe:LengthSqr() < 0.01 then return end
    axe:Normalize()
    local j = (p1 + p2 + p4) / 3
    local avant = j - ph
    avant = avant - axe * avant:Dot(axe)
    if avant:LengthSqr() < 0.01 then return end
    avant:Normalize()
    local nrm = axe:Cross(avant)
    if m0 and (m0:GetTranslation() - j):Dot(nrm) < 0 then nrm = -nrm end
    return j - avant * 0.9 + nrm * 1.3
end
-- axe d'arme (unitaire, depuis le pivot G, longueur L) releve au ras du sol s'il s'y enfoncerait (jamais sous le sol)
local function AuDessusDuSol(ply, G, dir, L)
    local gz = ply:GetPos().z + 3
    if L <= 1 or G.z + dir.z * L >= gz then return dir end
    local h = Vector(dir.x, dir.y, 0)
    if h:LengthSqr() < 1e-4 then return dir end
    h:Normalize()
    local dz = Clamp((gz - G.z) / L, -1, 1)
    return h * math.sqrt(1 - dz * dz) + Z * dz
end
local function Rot(m, v) return m:GetForward() * v.x - m:GetRight() * v.y + m:GetUp() * v.z end
-- V6i : points les plus proches de deux segments [a0,a1] et [b0,b1]
local function SegSeg(a0, a1, b0, b1)
    local d1, d2, r = a1 - a0, b1 - b0, a0 - b0
    local a, e, f = d1:Dot(d1), d2:Dot(d2), d2:Dot(r)
    local s, t
    if a < 1e-6 and e < 1e-6 then return a0, b0 end
    if a < 1e-6 then s, t = 0, Clamp(f / e, 0, 1)
    else
        local c = d1:Dot(r)
        if e < 1e-6 then s, t = Clamp(-c / a, 0, 1), 0
        else
            local bb = d1:Dot(d2)
            local den = a * e - bb * bb
            s = den > 1e-6 and Clamp((bb * f - c * e) / den, 0, 1) or 0
            t = (bb * s + f) / e
            if t < 0 then t, s = 0, Clamp(-c / a, 0, 1) elseif t > 1 then t, s = 1, Clamp((bb - c) / a, 0, 1) end
        end
    end
    return a0 + d1 * s, b0 + d2 * t
end
-- V6i (relecture bkm6y : a l'elan du coup 3, main a la hanche et tete du gourdin au-dessus de l'epaule, le manche traversait le
-- torse) : l'arme (de la prise g, direction dir, longueur L) tourne autour de la prise juste assez pour passer hors du torse
-- (capsule bassin -> haut du dos, rayon 6,5 u) et de la tete (sphere de 5,5 u)
-- V6j : capsules du corps de TenTen { a, b, rayon } : torse, cou et tete (la tete monte de 7 u au-dessus de l'os Head1)
-- V6m (relecture bkm7e : a l'arrivee dans la main droite, le manche du gourdin coupait le col / la base du cou) : capsule de la
-- BASE du cou (haut du dos -> Neck1, rayon 5,8 u : col et trapezes), puis cou + tete (4,8 u)
-- bras = true (arme EN MAIN seulement, HorsDuCorps) : + epaules (haut du dos -> UpperArm, 4,2 u : trapezes) et bras (UpperArm ->
-- Forearm, 2,8 u). bkm7g (journal : aucun enfoncement dans les capsules du torse / cou / tete) : au debut du finisher, le
-- gourdin, tenu bras tendu a droite, traversait l'EPAULE droite et la base du cou, que rien ne representait
-- V6n (relecture bkm7j : au finisher, a l'arrivee dans la main droite, le manche passe encore DANS la base du cou et les
-- trapezes, cache vu de face ET vu de dos, alors que le journal ne voyait aucun enfoncement) : large = finisher (gourdin en
-- main droite, elan derriere les epaules) : col, tete et epaules plus larges, et une capsule des TRAPEZES (ligne des epaules
-- remontee vers le cou) que rien ne representait
local function Capsules(corps, bras, large)
    local mp, ms, mt = Os(corps, "ValveBiped.Bip01_Pelvis"), Os(corps, "ValveBiped.Bip01_Spine4"), Os(corps, "ValveBiped.Bip01_Head1")
    if not (mp and ms) then return end
    local t0, t1 = mp:GetTranslation(), ms:GetTranslation()
    local L = { { t0, t1, 6.5 } }
    local n
    if mt then
        local h = mt:GetTranslation()
        local mn = Os(corps, "ValveBiped.Bip01_Neck1")
        if mn then
            n = mn:GetTranslation()
            -- bkm7f : le gourdin passait encore dans le col et la tete au debut du finisher : col 6,3 u, tete 5,6 u (cheveux, bandeau)
            -- bkm7h (journal : aucun enfoncement, mais vu de 3/4 avant le manche passait au ras de l'epaule droite et du col, et
            -- disparaissait derriere : « coupe par le col ») : arme EN MAIN, marge de 2 u autour du col et 1,5 u autour de la tete
            L[#L + 1] = { t1, n, large and (bras == true and 10.5 or 8.5) or (bras == true and 8.3 or 6.3) }
            -- V6o (relecture bkm7k, mineur : au coup 3 la tete cloutee du gourdin frolait le nez, axe a 7,3 u de celui de la
            -- tete) : arme EN MAIN, tete 7,1 -> 8 u (la tete du gourdin est epaisse, le nez depasse de ~5 u)
            -- (bkm7l : 8,6 u + trapezes 6,5 u fermaient le passage au-dessus de l'epaule : le coup 3 ne passait plus par-dessus)
            L[#L + 1] = { n, h + Z * 7, large and (bras == true and 8.6 or 7.1) or (bras == true and 8 or 5.6) }
        else
            L[#L + 1] = { t1, h + Z * 7, 4.8 }
        end
    end
    if bras then
        local U = {}
        for _, c in ipairs(COTES) do
            local mu, mf = Os(corps, NOM_MAIN[c][6]), Os(corps, NOM_MAIN[c][7])
            if mu then
                local u = mu:GetTranslation()
                U[#U + 1] = u
                -- bkm7h : epaule + marge de 2 u ; bras == "epaules" (arme en vol, PousserHors) : epaules seules, sans marge
                if bras == true then
                    L[#L + 1] = { t1, u, large and 7.5 or 6.2 }
                    if mf then L[#L + 1] = { u, mf:GetTranslation(), 3.8 } end
                else
                    L[#L + 1] = { t1, u, large and 6 or 4.2 }
                end
            end
        end
        -- V6n : trapezes (finisher) : des deux epaules, remontees de la moitie de la distance haut du dos -> cou
        -- (V6o essai bkm7l : trapezes aussi hors finisher, 6,5 u : RETIRE, le coup 3 ne passait plus par-dessus l'epaule)
        if large and n and #U == 2 then
            local mo = (n - t1) * 0.5
            L[#L + 1] = { U[1] + mo, U[2] + mo, bras == true and 7 or 5.5 }
        end
    end
    return L
end
-- penetration du segment [a0, a1] dans les capsules : point, normale, profondeur (la plus forte)
-- V6o : memo (facultatif) = cote de chaque capsule ou l'arme etait dessinee a l'image d'avant (normale unitaire, par indice de
-- capsule) : si la normale du segment s'inverse d'une image a l'autre (l'axe de l'arme a franchi l'axe de la capsule), on pousse
-- du cote memorise, jusqu'au rayon, au lieu de basculer de l'autre cote
local function Penetration(caps, a0, a1, dirSecours, memo)
    local best
    for i, C in ipairs(caps) do
        local cc, ct = SegSeg(a0, a1, C[1], C[2])
        local d = cc - ct
        local dist = d:Length()
        if dist < C[3] then
            if dist < 0.1 then d = dirSecours or Z dist = d:Length() if dist < 0.1 then d = Z dist = 1 end end
            local n = d * (1 / dist)
            local pr = C[3] - dist + 0.5
            local mn = memo and memo[i]
            if mn and n:Dot(mn) < 0 then
                local ax = C[2] - C[1]
                if ax:LengthSqr() > 1e-4 then ax:Normalize() mn = mn - ax * mn:Dot(ax) end
                if mn:LengthSqr() > 1e-4 then
                    mn:Normalize()
                    n = mn
                    pr = C[3] - (cc - ct):Dot(mn) + 0.5
                    memo.flips = (memo.flips or 0) + 1
                end
            end
            if not best or pr > best[3] then best = { cc, n, pr } end
        end
    end
    return best
end
-- V6o : met a jour la memoire des cotes (capsules proches du segment dessine : a moins de rayon + 8 u ; sinon oubli)
local function MemoCotes(caps, a0, a1, memo)
    for i, C in ipairs(caps) do
        local cc, ct = SegSeg(a0, a1, C[1], C[2])
        local d = cc - ct
        local dist = d:Length()
        if dist > 0.1 and dist < C[3] + 8 then memo[i] = d * (1 / dist) else memo[i] = nil end
    end
end
-- V6j : arme en vol (sortie / retour) : translation hors du torse, du cou et de la tete (relecture bkm7a : la hampe de la
-- naginata passait dans le torse en rentrant)
-- V6o (relecture bkm7k, B1 : au retour final le gourdin passait de devant le visage a derriere la tete en 1 image : la poussee
-- hors de la tete changeait de cote quand l'axe de l'arme franchissait celui de la tete) : memoire du cote (memo, par vol)
local function PousserHors(corps, m, A, bras, large, memo)
    local caps = Capsules(corps, bras, large)
    if not caps then return m end
    local a, b = A.bout or A.base, A.pointe
    for _ = 1, 3 do
        local P = Penetration(caps, m * a, m * b, nil, memo)
        if not P then break end
        m:SetTranslation(m:GetTranslation() + P[2] * P[3])
    end
    if memo then MemoCotes(caps, m * a, m * b, memo) end
    return m
end
-- V6m (relecture bkm7e) : tout le manche est teste (des 1,5 u de la prise, et le pommeau derriere la main, longueur Lb) ; une
-- capsule ou la main elle-meme se trouve est retrecie juste assez pour que la main reste dehors (sinon la rotation autour de la
-- prise ne peut rien et l'arme partait n'importe ou)
local function HorsDuCorps(corps, g, dir, L, Lb, large)
    local caps0 = Capsules(corps, true, large)
    if not caps0 or L < 8 then return dir end
    local caps = {}
    for _, C in ipairs(caps0) do
        local _, ct = SegSeg(g, g, C[1], C[2])
        local r = min(C[3], g:Distance(ct) - 0.6)
        if r >= 1.5 then caps[#caps + 1] = { C[1], C[2], r } end
    end
    if #caps == 0 then return dir end
    Lb = Lb or 0
    for _ = 1, 6 do
        local pousse = Penetration(caps, g + dir * 1.5, g + dir * L, dir:Cross(Z))
        local arriere = false
        if not pousse and Lb > 1 then
            pousse = Penetration(caps, g - dir * Lb, g - dir * 1, dir:Cross(Z))
            arriere = pousse ~= nil
        end
        if not pousse then break end
        local cible = pousse[1] + pousse[2] * pousse[3]
        local nd = cible - g
        if nd:LengthSqr() < 1 then break end
        nd:Normalize()
        -- on garde la longueur au point pousse : la direction tourne d'autant (pommeau : l'arme tourne a l'oppose)
        dir = arriere and -nd or nd
    end
    return dir
end
-- V6o-8 (relecture n° 12 sur bkm7r : au coup 3 (+1,22 -> +1,26), le gourdin montait devant le visage, axe a 8,2 u de celui de
-- la tete et 5 u des trapezes : la boule cloutee couvrait le nez et l'oeil, puis se posait sur la poitrine) : hors finisher, la
-- PARTIE CLOUTEE seule (de 12 u de la prise a la pointe ; la main peut etre pres du corps) reste a distance du visage (11,5 u de
-- l'axe de la tete : nez ~5 u + boule ~3 u + marge), de la poitrine et du col (10 u) et du dessus des epaules (9 u) ; l'arme tourne
-- autour de la prise juste assez
local function HorsDuVisage(corps, g, dir, L)
    if L < 16 then return dir end
    local mp, m4, mn, mh = Os(corps, "ValveBiped.Bip01_Pelvis"), Os(corps, "ValveBiped.Bip01_Spine4"), Os(corps, "ValveBiped.Bip01_Neck1"), Os(corps, "ValveBiped.Bip01_Head1")
    if not (mp and m4 and mn and mh) then return dir end
    local t0, t1, n, h = mp:GetTranslation(), m4:GetTranslation(), mn:GetTranslation(), mh:GetTranslation()
    local caps = { { t0, t1, 10 }, { t1, n, 10 }, { n, h + Z * 7, 11.5 } }
    local uL, uR = Os(corps, "ValveBiped.Bip01_L_UpperArm"), Os(corps, "ValveBiped.Bip01_R_UpperArm")
    if uL and uR then
        local mo = (n - t1) * 0.5
        caps[#caps + 1] = { uL:GetTranslation() + mo, uR:GetTranslation() + mo, 9 }
    end
    for _ = 1, 6 do
        local P = Penetration(caps, g + dir * 12, g + dir * L, dir:Cross(Z))
        if not P then break end
        local nd = (P[1] + P[2] * P[3]) - g
        if nd:LengthSqr() < 1 then break end
        dir = nd:GetNormalized()
    end
    return dir
end
local function Interp(L, f)
    local n = #L
    local i = floor(f)
    local a, b = L[Clamp(i + 1, 1, n)], L[Clamp(i + 2, 1, n)]
    return a + (b - a) * (f - i)
end
local function Construire(p, fw, up, k, kr)
    local m = Matrix()
    m:SetForward(fw) m:SetUp(up) m:SetRight(fw:Cross(up))
    m:SetTranslation(p)
    kr = k * (kr or 1)                              -- V6c : rayon propre (manche du gourdin, axe z)
    m:Scale(Vector(kr, kr, k))
    return m
end
-- prise Storm (coup « don ») a l'image f : position et axes de l'arme dans le monde
local function PoseDon(corps, don, f)
    local D = B.M1_DONNEES and B.M1_DONNEES[don]
    local mh = D and Os(corps, D.main)
    if not mh then return end
    f = Clamp(f, 0, D.images - 1)
    local fw, up = Rot(mh, Interp(D.F, f)), Rot(mh, Interp(D.U, f))
    fw:Normalize()
    up = up - fw * up:Dot(fw)
    up:Normalize()
    return mh:GetTranslation() + Rot(mh, Interp(D.P, f)), fw, up
end
local function MainGauche(e) local D = e.don and B.M1_DONNEES and B.M1_DONNEES[e.don] return D and D.main == "ValveBiped.Bip01_L_Hand" or false end

-- V6o-7 (relecture n° 11 / bkm7q : au debut du coup 3, selon le timing, le gourdin pendait tete en bas : la main, dont la
-- rotation est limitee (LimiterMain, 1 500 degres/s), est encore tournee comme a la fin du coup d'avant, et la prise Storm, posee
-- dans le repere de la main, oriente le gourdin de travers) : direction Storm du gourdin (paume -> pointe du kon) dans le repere
-- du HAUT DU BUSTE (os Spine4), image par image, lue dans les SMD (outil _travail\M1_V6o_analyse\dir_buste.py) ; si la direction
-- en main s'en ecarte de plus de 45 degres, elle y revient (entierement a 75 degres)
local DIR_BUSTE = {
    cmr00 = { Vector(0.739, 0.539, -0.404), Vector(0.632, 0.092, -0.769), Vector(0.404, -0.466, -0.787), Vector(0.194, -0.860, -0.472), Vector(0.109, -0.992, -0.065), Vector(0.112, -0.968, 0.226), Vector(0.005, -0.969, 0.248), Vector(-0.242, -0.969, 0.044), Vector(-0.460, -0.880, -0.120), Vector(-0.269, -0.809, -0.522), Vector(-0.137, -0.680, -0.720), Vector(-0.174, -0.588, -0.790), Vector(0.004, -0.378, -0.926), Vector(0.990, 0.123, -0.066), Vector(0.928, 0.373, 0.013), Vector(0.799, 0.528, 0.289), Vector(0.810, 0.519, 0.274), Vector(0.833, 0.495, 0.247), Vector(0.862, 0.462, 0.209), Vector(0.889, 0.426, 0.167), Vector(0.905, 0.401, 0.142), Vector(0.916, 0.380, 0.133), Vector(0.922, 0.365, 0.132), Vector(0.925, 0.355, 0.136), Vector(0.927, 0.348, 0.142), Vector(0.928, 0.341, 0.148), Vector(0.930, 0.333, 0.154), Vector(0.933, 0.325, 0.157), Vector(0.936, 0.315, 0.158), Vector(0.919, 0.188, 0.347), Vector(0.910, -0.179, 0.375), Vector(0.914, -0.270, 0.302), Vector(0.928, -0.311, 0.203), Vector(0.955, -0.288, 0.068), Vector(0.976, -0.205, -0.076), Vector(0.977, -0.086, -0.196), Vector(0.955, 0.055, -0.292), Vector(0.908, 0.211, -0.362), Vector(0.837, 0.371, -0.403) },
    cmr01 = { Vector(0.928, 0.323, -0.188), Vector(0.939, 0.322, -0.121), Vector(0.945, 0.322, -0.050), Vector(0.946, 0.323, 0.013), Vector(0.933, 0.351, 0.084), Vector(0.917, 0.376, 0.133), Vector(0.877, 0.406, 0.255), Vector(0.835, 0.358, 0.419), Vector(0.856, 0.197, 0.478), Vector(0.826, 0.039, 0.562), Vector(0.583, 0.480, -0.655), Vector(0.257, 0.431, -0.865), Vector(0.096, 0.189, -0.977), Vector(0.003, 0.090, -0.996), Vector(-0.058, 0.064, -0.996), Vector(-0.115, 0.050, -0.992), Vector(-0.174, 0.033, -0.984), Vector(-0.195, 0.050, -0.980), Vector(-0.218, 0.062, -0.974), Vector(-0.243, 0.066, -0.968), Vector(-0.268, 0.061, -0.961), Vector(-0.294, 0.046, -0.955), Vector(-0.318, 0.019, -0.948), Vector(-0.341, -0.021, -0.940), Vector(-0.455, -0.146, -0.878), Vector(-0.625, -0.201, -0.755), Vector(-0.676, -0.195, -0.711), Vector(-0.538, -0.098, -0.837), Vector(-0.323, 0.032, -0.946), Vector(-0.044, 0.186, -0.982), Vector(0.259, 0.342, -0.903), Vector(0.536, 0.470, -0.701) },
}

-- point de prise par defaut (repere du MDL) : sur l'axe du manche
local function PriseLocale(A) return A.axe == "x" and Vector(A.prise, 0, 0) or Vector(0, 0, A.prise) end

-- matrice BRUTE de l'arme EN MAIN a l'instant now, son echelle et le point de prise (repere du MDL, la ou passe la paume) ;
-- voir MatriceArme (vitesse de rotation limitee) plus bas
-- V6d : plus de mise a l'echelle 0,3 -> 1,1 dans la main (« apparait d'un coup ») : l'arme arrive en volant du rouleau (MatriceSortie)
local function MatriceArmeBrute(ply, e, A, now)
    local corps = Corps(ply)
    local age = max(0, now - e.t0)               -- V6b : coup recu avant son depart (heure du serveur) : 1re image du coup
    local f = age * 30 * e.rate
    local k = A.ech
    -- V6c : plus d'agrandissement au finisher (manche trop epais dans la main, relecture bkm6l)
    if e.don then
        local p, fw, up = PoseDon(corps, e.don, f)
        if p then
            local pv = e.prev
            local wP, mainP
            local wPv, pvDon, pvF                    -- V6p-10 : fondu de prise en cours (coup d'avant, voir DIR_BUSTE plus bas)
            if pv then
                -- V6i (relecture bkm6y : au debut du finisher le gourdin sautait en 1 image de la main gauche, a la hanche, a la
                -- droite, derriere la tete) : fondu sur l'heure client, 0,16 s quand l'arme change de main, et la prise elle-meme
                -- (centre de la paume) glisse d'une main a l'autre
                local Dn = B.M1_DONNEES[e.don]
                local change = pv.main and Dn and pv.main ~= Dn.main
                local w = Lisse((now - (e.tPrise or e.t0)) / (change and 0.16 or FONDU_PRISE))
                if change and w < 1 then wP, mainP = w, pv.main end
                if w < 1 then wPv, pvDon, pvF = w, pv.don, pv.f end
                if w < 1 then
                    local p0, f0, u0 = PoseDon(corps, pv.don, pv.f)
                    if p0 then
                        p = LerpVector(w, p0, p)
                        fw = LerpVector(w, f0, fw)
                        fw:Normalize()
                        up = LerpVector(w, u0, up)
                        up = up - fw * up:Dot(fw)
                        up:Normalize()
                    end
                else
                    e.prev = nil
                end
            end
            local D = B.M1_DONNEES[e.don]
            -- V6b : le manche passe par le CENTRE DE LA PAUME de la main qui tient l'arme (bkm6f : la prise de Storm le laissait
            -- jusqu'a 6,8 u du poignet, cote dos de la main : les doigts se fermaient dans le vide, main « ouverte »)
            local c = Paume(corps, D.main == "ValveBiped.Bip01_L_Hand" and "L" or "R")
            if c and wP and not e.changeMain then
                local c0 = Paume(corps, mainP == "ValveBiped.Bip01_L_Hand" and "L" or "R")
                if c0 then c = LerpVector(wP, c0, c) end
            end
            if A.manche then
                -- V6 : gourdin tenu par le manche : axe du kon (up) vers sa pointe ; prise = centre de la paume
                local mh = Os(corps, D.main)
                local g = c or (mh and p + up * (mh:GetTranslation() - p):Dot(up))
                local dir = g and ((p + up * A.manche) - g)
                if dir and dir:LengthSqr() > 1 then
                    dir:Normalize()
                    dir = AuDessusDuSol(ply, g, dir, (A.pointe.z - A.prise) * k)
                    local DB, fB, kB = DIR_BUSTE[e.don], f, 1
                    if e.final then DB = nil end
                    -- V6p-10 (relecture n° 2 V6p : entre le coup 4 et le finisher, le gourdin plongeait de ~50 degres en une image) :
                    -- la correction du coup d'avant (cmr01) s'arretait net au debut du finisher ; elle s'efface maintenant avec le
                    -- fondu de prise (meme duree, poids 1 - w)
                    if not DB and wPv and DIR_BUSTE[pvDon] then DB, fB, kB = DIR_BUSTE[pvDon], pvF, 1 - wPv end
                    if DB then
                        local ms4 = Os(corps, "ValveBiped.Bip01_Spine4")
                        if ms4 then
                            local dS = Rot(ms4, Interp(DB, Clamp(fB, 0, #DB - 1)))
                            if dS:LengthSqr() > 1e-4 then
                                dS:Normalize()
                                local th = math.deg(math.acos(Clamp(dir:Dot(dS), -1, 1)))
                                local w = Lisse((th - 45) / 30) * kB
                                if w > 0 then
                                    local d3 = w >= 1 and dS or LerpVector(w, dir, dS)
                                    if d3:LengthSqr() > 1e-4 then
                                        dir = d3:GetNormalized()
                                    end
                                end
                            end
                        end
                    end
                    -- V6o-5 (relecture n° 11 sur bkm7o, B3 : sur 2 prises sur 6, au debut du coup 3, le gourdin arrivait dans la
                    -- main TETE EN BAS, boule sous le genou, puis se retournait d'un coup) : dans les anims Storm (cmr00 / cmr01) la
                    -- pointe du kon ne descend jamais sous le bassin ; c'est le fondu d'anim du corps (main encore dans la pose du coup
                    -- d'avant) qui la faisait pendre. Pendant les 0,35 premieres secondes d'un coup (fondu jusqu'a 0,45 s), la pointe
                    -- reste au-dessus du bassin - 6 u : l'arme est relevee autour de la prise, cap horizontal garde (memorise si
                    -- elle pend a la verticale)
                    -- bkm7p : la hauteur seule ne suffit pas (main haute, bras tendu : gourdin vertical tete en bas, pointe pourtant
                    -- au-dessus de la cuisse) : hors finisher, le gourdin ne pointe JAMAIS a plus de ~15 degres sous l'horizontale
                    -- (dans cmr00 / cmr01 la direction du kon est toujours au-dessus de l'horizontale ; le finisher cmr02 fait un
                    -- moulinet complet voulu par Storm : pas touche)
                    if not e.final then
                        local wfl = 1 - Lisse((age - 0.35) / 0.1)
                        local mp = Os(corps, "ValveBiped.Bip01_Pelvis")
                        local Lt = (A.pointe.z - A.prise) * k
                        if mp and Lt > 1 then
                            local dzmin = max(-0.25, Clamp((mp:GetTranslation().z - 6 - g.z) / Lt, -1, 0.95) * wfl - 0.25 * (1 - wfl))
                            wfl = 1
                            local hz = Vector(dir.x, dir.y, 0)
                            if hz:LengthSqr() > 0.04 then e.capPlancher = hz:GetNormalized() end
                            if not e.capPlancher then                       -- pend a la verticale des la 1re image : vers l'exterieur
                                local o = g - mp:GetTranslation()
                                o.z = 0
                                if o:LengthSqr() > 1e-4 then e.capPlancher = o:GetNormalized() end
                            end
                            if dir.z < dzmin and e.capPlancher then
                                local dz = dir.z + (dzmin - dir.z) * wfl
                                dir = e.capPlancher * math.sqrt(max(0, 1 - dz * dz)) + Z * dz
                            end
                        end
                    end
                    -- V6q (Toshi, 09/12 : « Met la massue de face tenue avec les 2 main quand tu frappe le sol ») : finisher
                    -- « masse de face » : direction du manche posee par RappelCorps (plan de face du corps, voir FACE_*), torsion
                    -- stable (axe lateral du buste), au-dessus du sol
                    local FC = e.faceM and e.face
                    -- bkq10 : 1re image du finisher de face, avant que RappelCorps n'ait pose la tenue (os deja calcules dans l'image) :
                    -- la massue garde la direction dessinee a l'image d'avant (plus de secousse d'une image vers la pose Storm)
                    if e.faceM and not (FC and now - FC.t < 0.1) then
                        local dA = T._DirArme and T._DirArme[ply]
                        if dA and now - dA.t < 0.25 then dir = dA.d * 1 end
                    end
                    if FC and now - FC.t < 0.1 and (FC.wd or FC.w) > 0 then
                        local d3 = LerpVector(FC.wd or FC.w, dir, FC.D)
                        if d3:LengthSqr() > 1e-4 then
                            dir = d3:GetNormalized()
                            dir = AuDessusDuSol(ply, g, dir, (A.pointe.z - A.prise) * k)
                            local f3 = LerpVector(FC.wd or FC.w, fw, FC.lat)
                            if f3:LengthSqr() > 1e-4 then fw = f3:GetNormalized() end
                        end
                    end
                    dir = HorsDuCorps(corps, g, dir, (A.pointe.z - A.prise) * k, A.prise * k, e.final)
                    if not e.final then dir = HorsDuVisage(corps, g, dir, (A.pointe.z - A.prise) * k) end      -- V6o-8
                    local f2 = fw - dir * fw:Dot(dir)
                    f2:Normalize()
                    -- V6j : reprise par l'autre main (voir Think) : l'arme part EXACTEMENT de sa derniere position ; la main la
                    -- tient la ou elle la touche, puis en 0,16 s la prise glisse jusqu'au manche et l'arme s'oriente
                    if e.changeMain and e.mPrev and c and e.regrip == nil then
                        local up0, fw0, o0 = e.mPrev:GetUp(), e.mPrev:GetForward(), e.mPrev:GetTranslation()
                        up0:Normalize() fw0:Normalize()
                        local zl = Clamp((c - o0):Dot(up0) / k, 0, A.pointe.z * 0.85)
                        e.regrip = { t = CurTime(), up0 = up0, fw0 = fw0, zl = zl, off = (o0 + up0 * (zl * k)) - c }
                    end
                    local RG = e.regrip
                    if RG and c then
                        local w = Lisse((CurTime() - RG.t) / 0.16)
                        if w < 1 then
                            local d2 = LerpVector(w, RG.up0, dir)
                            d2:Normalize()
                            local fb = LerpVector(w, RG.fw0, f2)
                            fb = fb - d2 * fb:Dot(d2)
                            if fb:LengthSqr() < 1e-4 then fb = f2 end
                            fb:Normalize()
                            local zl = RG.zl + (A.prise - RG.zl) * w
                            local gg = c + RG.off * (1 - w)
                            return Construire(gg - d2 * (zl * k), fb, d2, k, A.radial), k, Vector(0, 0, zl)
                        else
                            e.regrip = false
                        end
                    end
                    return Construire(g - dir * (A.prise * k), f2, dir, k, A.radial), k, PriseLocale(A)
                end
            end
            local ax = A.axe == "x" and fw or up
            local ancre = PriseLocale(A)
            if c then
                local d = c - p
                p = p + d - ax * d:Dot(ax)
                -- V6d : point de prise = la paume, sur l'axe (repere du MDL)
                local l = d:Dot(ax) / k
                ancre = A.axe == "x" and Vector(l, 0, 0) or Vector(0, 0, l)
                -- arme a hampe (naginata) : la lame ne rentre pas dans le sol (pivot = la main)
                if A.axe == "z" then
                    local sg = (c - p):Dot(up)
                    local G = p + up * sg
                    local up2 = AuDessusDuSol(ply, G, up, A.pointe.z * k - sg)
                    if up2 ~= up then
                        up = up2
                        fw = fw - up * fw:Dot(up)
                        fw:Normalize()
                        p = G - up * sg
                    end
                end
            end
            return Construire(p, fw, up, k, A.axe == "z" and A.radial or nil), k, ancre
        end
    end
    local c, axe, avant = Poing(corps)
    if not c then return end
    local m = Matrix()
    if A.axe == "x" then
        m:SetForward(axe) m:SetRight(-avant) m:SetUp(axe:Cross(avant))
    else
        m:SetUp(axe) m:SetForward(avant) m:SetRight(avant:Cross(axe))
    end
    m:SetTranslation(c - axe * (A.prise * k))
    m:Scale(Vector(k, k, k))
    return m, k, PriseLocale(A)
end

-- V6k (relecture bkm7a / bkm7c : la naginata « basculait de 180 degres en une image ») : dans l'anim Storm cmb01 la main
-- gauche tourne de 178 degres entre les images 2 et 3 (moulinet). L'arme en main ne tourne jamais plus vite que VIT_ROT (degres
-- par seconde de jeu) autour de sa prise : le moulinet s'etale sur ~0,07 s, les coups normaux (<= 2 000 degres/s) ne changent pas
local VIT_ROT = 2400
local VIT_TORS = 1300
local function MatriceArme(ply, e, A, now)
    local L = e.lim
    if L and L.t == now and L.m then return L.m, L.k, L.anc end
    local m, k, anc = MatriceArmeBrute(ply, e, A, now)
    if not m then return end
    local fwT, upT = m:GetForward(), m:GetUp()
    fwT:Normalize() upT:Normalize()
    -- V6m (relecture bkm7e : « la lame de la naginata tourne de ~90 degres sur son axe en 1-2 images pendant le moulinet ») :
    -- limiteur en deux parts : direction de l'axe de l'arme (VIT_ROT) et torsion autour de son axe (VIT_TORS, plus lente)
    if L and L.fw and now > L.t and now - L.t < 0.1 then
        local dtl = now - L.t
        local x = A.axe == "x"
        local aT, bT = x and fwT or upT, x and upT or fwT
        local aP, bP = x and L.fw or L.up, x and L.up or L.fw
        local c = Clamp(aP:Dot(aT), -1, 1)
        local th = math.deg(math.acos(c))
        local pasS = VIT_ROT * dtl
        local aN, bS = aT, bP
        local limite = false
        if th > 0.3 then
            local ax = aP:Cross(aT)
            if ax:LengthSqr() < 1e-8 then ax = bP:Cross(aP) end
            ax:Normalize()
            local st = min(th, pasS)
            limite = th > pasS
            aN = limite and RotAxe(aP, ax, st) or aT
            bS = RotAxe(bP, ax, st)
        end
        aN:Normalize()
        local bTp, bSp = bT - aN * bT:Dot(aN), bS - aN * bS:Dot(aN)
        local bN = bTp
        if bTp:LengthSqr() > 1e-6 and bSp:LengthSqr() > 1e-6 then
            bTp:Normalize() bSp:Normalize()
            local phi = math.deg(math.atan2(bSp:Cross(bTp):Dot(aN), Clamp(bSp:Dot(bTp), -1, 1)))
            local pasT = VIT_TORS * dtl
            if math.abs(phi) > pasT then limite = true end
            bN = RotAxe(bSp, aN, Clamp(phi, -pasT, pasT))
        end
        if limite and bN:LengthSqr() > 1e-6 then
            bN = bN - aN * bN:Dot(aN)
            bN:Normalize()
            local fwN, upN = x and aN or bN, x and bN or aN
            local g = m * anc
            -- V6m-5 (bkm7i : le journal ne voyait aucun enfoncement, l'image si) : la direction LIMITEE, en retard sur celle
            -- corrigee par HorsDuCorps, peut repasser dans le corps : le gourdin limite est corrige a son tour
            if A.manche then
                local d2 = HorsDuCorps(Corps(ply), g, upN, (A.pointe.z - A.prise) * k, A.prise * k, e.final)
                if not e.final then d2 = HorsDuVisage(Corps(ply), g, d2, (A.pointe.z - A.prise) * k) end    -- V6o-8
                if d2 ~= upN then
                    upN = d2
                    fwN = fwN - upN * fwN:Dot(upN)
                    if fwN:LengthSqr() < 1e-6 then fwN = upN:Cross(Z) end
                    fwN:Normalize()
                end
            end
            m = MatriceDe(fwN, upN, k, A, anc, g)
            fwT, upT = fwN, upN
        end
    end
    e.lim = { t = now, fw = fwT, up = upT, m = m, k = k, anc = anc }
    -- V6q-7 : direction de l'arme a manche en main (le finisher de face part de celle de la fin du coup 4)
    if A.manche and upT then T._DirArme = T._DirArme or {} T._DirArme[ply] = { d = upT * 1, t = now } end
    return m, k, anc
end

-- ── rouleau aux hanches ────────────────────────────────────────────────────────────────────────────────────────────────────
local function EtuiSeul(f) return f == "ark_bk_rouleau" or f == "ark_bk_rouleau_contour" end
local ECH_R = 0.8
local flashs = {}                -- ply -> instants ou le sceau du rouleau s'allume
local function Gonfle(ply, now)
    local g = 0
    for _, t in ipairs(flashs[ply] or {}) do g = max(g, Bosse(now - t, FLASH)) end
    return g
end
local function Flash(ply, t)
    local L = flashs[ply] or {}
    flashs[ply] = L
    L[#L + 1] = t
    while #L > 6 do table.remove(L, 1) end
end
-- V6 : rouleau porte de Storm (2teneff1_scr) : MDL au repere du personnage Storm (origine au sol, bassin a 39,13 u) ; place sur le
-- bassin ValveBiped, axes du corps (avant, droite, haut). Centre du rouleau dans le MDL, demi-longueur (embouchures)
local MDL_SCR = "models/ark_bukijutsu/m1/rouleau_porte.mdl"
local SCR_BASSIN, SCR_C, SCR_DEMI = 39.13, Vector(-10.85, 0, 43.67), 14.65
-- V6b : le rouleau (UnlitGeneric aux couleurs de la texture du jeu) sortait vert fluo, anneaux jaunes (Storm : vert fonce, anneaux
-- bruns, environ 0,6 x la texture) : l'echelle de tons HDR de la scene (1,12 au banc) et l'etalonnage d'Arkaia (cl_ark_reshade)
-- eclaircissent et saturent un materiau non eclaire. $color = TON_SCR / echelle de tons (meme rendu quel que soit l'eclairage de
-- la carte). Pendant l'eclair d'impact d'Arkaia (sh_ark_impact_fx), tout l'ecran est sature, le rouleau aussi
local M_SCR = Material("ark_bukijutsu/m1/v3_ark_bk_m1_scr")
local TON_SCR = 0.32                -- bkm6c : 0,62 donnait encore un vert ~2x plus clair que Storm (etalonnage d'Arkaia en plus)
-- rayon du rouleau (11 u de diametre, coque de contour comprise) et d'une main / d'un avant-bras
local SCR_R, MAIN_R = 5.8, 2.4
local SCR_PENTE = math.sin(math.rad(20))
-- V6c : rouleau x 0,72 (21 u x 8,4 u) : « enorme comme un bidon » (Toshi, V5) ; 29 x 11,6 u a la relecture bkm6l
local SCR_ECH = 0.72
local ecarts = {}                    -- ply -> ecart du rouleau (avant, haut) lisse
local BRAS = { { "ValveBiped.Bip01_R_Hand" }, { "ValveBiped.Bip01_L_Hand" }, { "ValveBiped.Bip01_R_Forearm", "ValveBiped.Bip01_R_Hand" },
               { "ValveBiped.Bip01_L_Forearm", "ValveBiped.Bip01_L_Hand" }, { "ValveBiped.Bip01_R_Forearm" }, { "ValveBiped.Bip01_L_Forearm" } }
local function PointsBras(corps)
    local L = {}
    for _, b in ipairs(BRAS) do
        local m1 = Os(corps, b[1])
        local m2 = b[2] and Os(corps, b[2])
        if m1 and (m2 or not b[2]) then
            L[#L + 1] = m2 and (m1:GetTranslation() + m2:GetTranslation()) * 0.5 or m1:GetTranslation()
        end
    end
    -- poing : centre de la main, un peu vers les jointures
    for _, n in ipairs({ "R", "L" }) do
        local mh, mf = Os(corps, NOM_MAIN[n][1]), Os(corps, NOM_MAIN[n][4])
        if mh and mf then L[#L + 1] = (mh:GetTranslation() + mf:GetTranslation()) * 0.5 end
    end
    return L
end
local function EchelleTons()
    local s = render.GetToneMappingScaleLinear and render.GetToneMappingScaleLinear()
    local x = s and s.x or 1
    if x ~= x or x < 0.05 then x = 1 end
    return x
end
T.EchelleTons = EchelleTons
-- 12/12 : bassin lu dans des os a jour ? (pres des pieds du joueur, a hauteur de hanches) ; sinon (os perimes d'un corps qui n'a pas
-- ete dessine) le rouleau n'est pas pose : il tombait au sol, de travers
local function BassinPlausible(ply, p0)
    local o = ply:GetPos()
    local dx, dy, dz = p0.x - o.x, p0.y - o.y, p0.z - o.z
    return dx * dx + dy * dy <= 64 * 64 and dz >= 6 and dz <= 120
end
T.BassinPlausible = BassinPlausible
local function RouleauPorte(ply, now)
    local corps = Corps(ply)
    local mp, ms, mr, ml = Os(corps, "ValveBiped.Bip01_Pelvis"), Os(corps, "ValveBiped.Bip01_Spine2"), Os(corps, "ValveBiped.Bip01_R_Thigh"), Os(corps, "ValveBiped.Bip01_L_Thigh")
    if not (mp and ms and mr and ml) then return end
    local p0 = mp:GetTranslation()
    if not BassinPlausible(ply, p0) then return end                 -- 12/12 : os perimes, jamais de rouleau au sol
    local haut = ms:GetTranslation() - p0
    haut:Normalize()
    local droite = mr:GetTranslation() - ml:GetTranslation()
    droite = droite - haut * droite:Dot(haut)
    if droite:LengthSqr() < 1e-3 then return end
    droite:Normalize()
    -- V6b : le rouleau suit le bassin, mais son axe ne penche jamais de plus de 20 degres sur l'horizontale (relecture bkm6i : en
    -- garde le bassin roule et le rouleau restait penche de ~30 degres ; pendant les fentes il se mettait de chant)
    local hz = Vector(droite.x, droite.y, 0)
    if hz:LengthSqr() > 1e-3 and math.abs(droite.z) > SCR_PENTE then
        hz:Normalize()
        droite = hz * math.sqrt(1 - SCR_PENTE * SCR_PENTE) + Z * (droite.z > 0 and SCR_PENTE or -SCR_PENTE)
        haut = haut - droite * haut:Dot(droite)
        haut:Normalize()
    end
    local avant = haut:Cross(droite)
    local m = Matrix()
    m:SetForward(avant) m:SetRight(droite) m:SetUp(haut)
    m:SetTranslation(p0 - haut * SCR_BASSIN + avant * (SCR_R * (1 - SCR_ECH)))      -- V6c : plus petit, toujours contre le dos
    -- V6b : jamais dans un bras : une main ou un avant-bras qui passe entre le dos et le rouleau (garde de combat : poing dans le
    -- dos, bkm6c) l'ecarte vers l'arriere / le bas, juste assez, en douceur ; le poing parait alors tenir le rouleau
    local c0 = m * SCR_C
    local da, dh = 0, 0
    for _, P in ipairs(PointsBras(corps)) do
        local d = P - c0
        if math.abs(d:Dot(droite)) < SCR_DEMI * SCR_ECH + 1.5 then
            local a, h = d:Dot(avant), d:Dot(haut)
            local r = math.sqrt(a * a + h * h)
            local besoin = SCR_R * SCR_ECH + MAIN_R - r
            if besoin > 0 and r > 0.01 then
                if a >= -1 then
                    -- dans l'axe main -> centre du rouleau, jamais vers l'avant (le corps)
                    local ua, uh = min(-a / r, 0), -h / r
                    da = min(da, ua * besoin)
                    if math.abs(uh * besoin) > math.abs(dh) then dh = uh * besoin end
                elseif h > 0 then
                    dh = min(dh, -besoin)
                end
            end
        end
    end
    local E = ecarts[ply] or { a = 0, h = 0, t = now }
    ecarts[ply] = E
    local dt = Clamp(now - E.t, 0, 0.1)
    E.t = now
    local function Vers(x, c) return x + (c - x) * Clamp(dt * ((math.abs(c) > math.abs(x)) and 30 or 8), 0, 1) end
    E.a, E.h = Vers(E.a, Clamp(da, -9, 0)), Vers(E.h, Clamp(dh, -7, 7))
    if math.abs(E.a) + math.abs(E.h) > 0.01 then m:SetTranslation(m:GetTranslation() + avant * E.a + haut * E.h) end
    local k = SCR_ECH * (1 + 0.05 * Gonfle(ply, now))
    do
        local c = m * SCR_C
        local g = Matrix()
        g:Translate(c) g:Scale(Vector(k, k, k)) g:Translate(-c)
        m = g * m
    end
    return m, m * SCR_C, m * (SCR_C + Vector(0, SCR_DEMI, 0)), m * (SCR_C - Vector(0, SCR_DEMI, 0))
end
local function Rouleau(ply, now)
    local corps = Corps(ply)
    local mp, ms, mr, ml = Os(corps, "ValveBiped.Bip01_Pelvis"), Os(corps, "ValveBiped.Bip01_Spine2"), Os(corps, "ValveBiped.Bip01_R_Thigh"), Os(corps, "ValveBiped.Bip01_L_Thigh")
    if not (mp and ms and mr and ml) then return end
    local p0 = mp:GetTranslation()
    local haut = ms:GetTranslation() - p0
    haut:Normalize()
    local droite = mr:GetTranslation() - ml:GetTranslation()
    droite = droite - haut * droite:Dot(haut)
    if droite:LengthSqr() < 1e-3 then return end
    droite:Normalize()
    local dos = droite:Cross(haut)
    local a = math.rad(14)
    local axe = droite * cos(a) + haut * sin(a)
    local pos = p0 + haut * 1.5 + dos * 6.5
    local k = ECH_R * (1 + 0.12 * Gonfle(ply, now))           -- V5 : le rouleau se gonfle quand une arme en sort ou y rentre
    local m = Matrix()
    m:SetForward(dos) m:SetRight(-axe) m:SetUp(dos:Cross(axe))
    m:SetTranslation(pos)
    m:Scale(Vector(k, k, k))
    return m, pos, axe, dos, k
end
local function Lueur(mdl, m, garder, g)
    local ms = Maillages(mdl, garder)
    if not ms or g <= 0.01 then return end
    M_LUEUR:SetVector("$color", Vector(0.3, 0.62, 1) * (g / EchelleTons()))
    cam.PushModelMatrix(m)
    render.SetMaterial(M_LUEUR)
    for _, s in ipairs(ms) do s.mesh:Draw() end
    cam.PopModelMatrix()
end
-- embouchure du rouleau du cote de la main qui prend l'arme
local RC = {}                    -- ply -> dernier rouleau dessine {pos, axe, dos, k}
local function Bouche(ply, gauche)
    local r = RC[ply]
    if not r then return end
    return gauche and r.bg or r.bd, r
end

local function Pof(L, pos, R, t0, vite, vc) L[#L + 1] = { pos = pos, R = R, t0 = t0 or CurTime(), g = math.random(1, 999), vite = vite, vc = vc } end
local pofs, etats, retours, eclats = {}, {}, {}, {}
-- V6p (Toshi : « accentuer le switch d'arme [...] des petites fumigènes qui pop à la disparition d'une arme et l'apparition [...] ou
-- une fumi 2 en 1 ») : mode du changement d'arme (variante sh_ark_bukijutsu_toshi_garde.lua, convar ark_bukijutsu_m1_switch) :
--   « vol » (V6o) : l'arme vole du rouleau a la main, l'ancienne y retourne ;
--   « A » : l'ancienne disparait dans un pof (la ou elle est), la nouvelle apparait dans un 2e pof, dans la main, 0,1 s apres ;
--   « B » : UN SEUL pof a la main, l'ancienne disparait dedans et la nouvelle y apparait 0,05 s apres.
-- Pof = la fumee d'invocation des armes de TenTen dans Storm (1efc_smk02 + 1efc_smk07, D.Pof du rang D), jouee x 1,3 plus vite
-- (~0,3 s), petite et nette.
local function ModeSwitch() return T.ModeSwitch and T.ModeSwitch() or "vol" end
local POF_VITE = 1.1                -- V6p-11 : 1,3 -> 1,1 (relecture n° 3 : pof bien visible ~0,1 s seulement)
-- bkm8d (camera de jeu, derriere elle) : pof de 6-9 u, a la main, cache par son corps : invisible a vitesse reelle. Pof du switch :
-- R 12-14 u, avance de 9 u vers la camera de chaque client (billboard de fumee : il passe devant le corps, jamais dedans)
local POF_R, POF_RB, POF_VC = 13, 14, 9                -- V6p-11 : 1re arme R 12 -> 13
-- V6p-7 (relecture n° 1 V6p, bloquant 3 : au coup 2, A et B identiques ; au coup 3 en B, pof noye dans les etoiles d'impact et
-- cache par son corps) : A = 2 pofs SEPARES (disparition, puis apparition 0,17 s apres, chacun R 10) ; B = UN pof plus gros
-- (R 17), pose a l'apparition de la nouvelle arme, AU MILIEU de l'ancienne et de la nouvelle (il couvre les deux), avance de
-- 14 u vers la camera
local POF_RA, POF_RB2, POF_VCB, DELAI_A, DELAI_B = 12, 18, 14, 0.12, 0.03       -- V6p-9 : A 0,17 -> 0,12 s (mains vides 0,1 s au coup 2)
local function CentreArme(e, A) return e.mLast * ((A.pointe + (A.bout or A.base or Vector(0, 0, 0))) * 0.5) end
local function PofDisparition(ply, e, now, R)
    if not (e and e.vis and e.mLast) then return end
    local A = ARMES[e.arme]
    if not A then return end
    local k = e.kLast or A.ech
    Pof(pofs, CentreArme(e, A), R or POF_RA, now, POF_VITE, POF_VC)
end
local ranges = {}                -- ply -> depart (t0) du dernier coup range
local finis = {}                 -- V6d : ply -> fenetre du finisher { t0, fin } (bras libre)
T._Etats = etats

-- 12/12/2026 (Slayn : « ce parchemin [...] ne disparait pas lorsqu'on est en mode staff ou bien en invisibilite ») : rouleau, armes
-- et pofs du M1 jamais dessines pour un joueur invisible (toutes les invisibilites et le mode staff : ARK_IsPlayerInvisible), K.O.
-- (a terre), sans dessin ou transparent. Un corps qui n'est plus dessine n'a plus d'os a jour : le rouleau restait au sol.
local MQ, MQ_IM = setmetatable({}, { __mode = "k" }), setmetatable({}, { __mode = "k" })
local function Alpha(ply)                                    -- sans Color() par image quand le moteur le permet
    if ply.GetColor4Part then local _, _, _, a = ply:GetColor4Part() return a end
    return ply:GetColor().a
end
local function Masque(ply)                                   -- lu une fois par image et par joueur
    local im = FrameNumber()
    if MQ_IM[ply] == im then return MQ[ply] end
    local m = (ARK_IsPlayerInvisible ~= nil and ARK_IsPlayerInvisible(ply)) or ply:GetNWBool("Ark_KO", false) or ply:GetNoDraw()
        or ply:GetRenderMode() == RENDERMODE_NONE or Alpha(ply) <= 0
    m = m and true or false
    MQ[ply], MQ_IM[ply] = m, im
    return m
end
T.Masque = Masque
local EN, EN_IM = setmetatable({}, { __mode = "k" }), setmetatable({}, { __mode = "k" })
local function EnBukijutsu(ply)                              -- lu une fois par image et par joueur
    if not IsValid(ply) then return false end
    local im = FrameNumber()
    if EN_IM[ply] == im then return EN[ply] end
    local oui = false
    if ply:Alive() and not Masque(ply) and ply:GetNWString("Ark_Toshi_Style", "") == STYLE then
        local K = Ark_Toshi.Combat
        oui = K and K.Mode and K.Mode(ply) == "combat" or false
    end
    EN[ply], EN_IM[ply] = oui, im
    return oui
end
local ACTIFS = {}                                            -- joueurs au style Bukijutsu, en mode combat (refait a chaque image par Think)
-- champ de la camera, compte large : la boule de 170 u autour du joueur (arme, trainee et pofs compris) touche-t-elle l'ecran ?
local CAM, AV_, DR_, HA_ = Vector(0, 0, 0), nil, nil, nil
local cH, sH, cV, sV, tri = 0, 1, 0, 1, false
local function LireCamera()
    CAM = EyePos()
    local a = EyeAngles()
    AV_, DR_, HA_ = a:Forward(), a:Right(), a:Up()
    local v = render.GetViewSetup and render.GetViewSetup()
    tri = v and v.fov and v.width and v.height and v.width > 0 and v.height > 0 or false
    if tri then
        local as = v.width / v.height
        local tf = math.tan(math.rad(min(170, v.fov)) / 2)
        local tu = math.tan(math.rad(min(170, v.fov_unscaled or v.fov)) / 2)
        local tH = max(tf, tu, tu * as * 0.75) * 1.04
        local tV = tH / min(as, v.aspect and v.aspect > 0 and v.aspect or as)
        cH = 1 / math.sqrt(1 + tH * tH)
        sH = tH * cH
        cV = 1 / math.sqrt(1 + tV * tV)
        sV = tV * cV
    end
end
local R_VU = 170
local function Vu(ply)
    if ply:IsDormant() then return false end
    local d = ply:WorldSpaceCenter() - CAM
    if d:LengthSqr() > D_TOUT * D_TOUT then return false end
    if not tri then return true end
    local p = d:Dot(AV_)
    if p < -R_VU then return false end
    return math.abs(d:Dot(DR_)) * cH - p * sH <= R_VU and math.abs(d:Dot(HA_)) * cV - p * sV <= R_VU
end
-- coup d'un joueur hors champ : l'arme nouvelle est reputee arrivee (ni pof ni vol rejoues quand il revient a l'ecran)
local function HorsChamp(e, now)
    if e.tPop and now >= e.tPop then e.tPop, e.pofA, e.pofB = nil, nil, nil end
    if e.tVol and now - e.tVol >= VOL then e.tVol = nil end
    if now >= e.t0 - 0.3 and now <= e.fin and not e.tPop and not e.tVol then e.vis = true end      -- elle tient son arme, sans position connue
    e.mLast, e.ancreL, e.manche0 = nil, nil, nil
end
local function Cache(ply) return (ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer()) or Masque(ply) end

-- l'arme qui quitte la main est aspiree dans le rouleau
-- V6b : d = duree du trajet (retour en garde : plus lent, 0,34 s, avec un pof plus franc a l'embouchure, pour qu'on le voie)
-- V6d : part de la DERNIERE matrice dessinee (en main ou en vol), ancree au point de prise (la paume) : l'arme retrecit vers la
-- main au lieu de pendre (la naginata « tombait » au sol, relecture bkm6n)
-- V6m : rapide = changement de MAIN (gourdin, coup 4 -> finisher) : retour court et direct (relecture bkm7e : il descendait
-- aux genoux et y restait ~0,05 s avant de rentrer)
local function Ranger(ply, e, now, d, rapide)
    if not (e and e.vis and e.mLast and e.ancreL) then return end
    local A = ARMES[e.arme]
    if not A then return end
    local fw, up = e.mLast:GetForward(), e.mLast:GetUp()
    fw:Normalize() up:Normalize()
    retours[#retours + 1] = { ply = ply, A = A, fw = fw, up = up, k0 = e.kLast or A.ech, a0 = e.mLast * e.ancreL, ancre = e.ancreL,
        -- V6i-2 (bkm6z) : le retour en garde passe par le haut puis rentre par l'embouchure GAUCHE, du cote des cameras de
        -- tournage (par la droite, son entree etait toujours cachee par le corps)
        t0 = now, gauche = (d and true) or e.gauche, d = d, rapide = rapide }
end
-- V6d : la nouvelle arme sort de l'embouchure du rouleau, pointe devant, dans l'axe du rouleau (vers l'exterieur du corps), et
-- vole jusqu'a la main en grandissant (0,3 -> 1) ; elle ne tourne vers sa prise qu'une fois a cote de la main ; a u = 1 c'est
-- exactement la matrice en main (aucun saut). Le point suivi est la PRISE (le manche arrive dans la main, jamais la tete).
-- Trajet par l'EXTERIEUR du corps : embouchure -> a cote de la hanche (axe du rouleau) -> a cote de la main -> la main
-- (relecture bkm6t : par le milieu, le gourdin du coup 3 traversait le buste et arrivait tete la premiere)
local function MatriceSortie(ply, e, A, m, k, ancre, u)
    local r = RC[ply]
    if not r then return end
    local b = e.gauche and r.bg or r.bd
    local out = b - r.pos
    if out:LengthSqr() < 0.01 then return end
    out:Normalize()
    local fwF, upF = m:GetForward(), m:GetUp()
    fwF:Normalize() upF:Normalize()
    local wo = Lisse((u - 0.4) / 0.6)
    -- V6j-2 (bkm7b : la naginata basculait encore de 180 degres en 1 image pendant son vol) : l'arme sort deja orientee comme
    -- dans la main ; seules sa taille et sa position changent (plus de rotation en vol, donc plus de bascule)
    local fw, up = fwF, upF
    local g = m * ancre
    local s0 = k * 0.3
    local lp = (A.pointe - ancre):Length()
    local p0 = b - out * (lp * s0)                              -- prise encore dans le rouleau, pointe a l'embouchure
    -- V6o (relecture bkm7k, B2 : a l'arrivee dans la main droite du finisher, le manche passait A COTE du poing deja ferme, la
    -- vraie prise venant d'un coup a la fin) : vol en 2 temps. 1) u 0 -> 0,5 : de l'embouchure au point d'entree E, sur l'axe
    -- du manche, D u avant la prise cote pommeau (D = 7 u au plus, 0,6 x la longueur du manche entre la prise et la base) ;
    -- l'arme y arrive dans l'axe et a sa taille. 2) u 0,5 -> 1 : elle glisse DANS L'AXE jusqu'a la prise : le manche passe
    -- dans le poing, l'arme est dans la main des la moitie du vol
    local ax = A.axe == "x" and fw or up                        -- axe du manche, vers la pointe (unitaire)
    local la = A.axe == "x" and ancre.x or ancre.z
    local lb = A.axe == "x" and A.base.x or A.base.z
    -- V6o-5 (relecture n° 11, mineur : en tres gros plan le poing semblait remonter le manche puis redescendre) : 7 -> 5 u
    local D = min(5, 0.6 * math.abs(lb - la) * k)
    local E = g - ax * D
    local U1 = 0.5
    local W, s, ue
    -- V6o-5 (relecture n° 11, mineur : le manche passait juste sous le poing vide avant d'entrer) : arrivee exactement dans l'axe
    local c1, c2 = b + out * 14, E - ax * 8
    if u < U1 then
        local v = u / U1
        ue = 1 - (1 - v) ^ 1.6
        W = Cubique(p0, c1, c2, E, ue)
        s = k * (0.3 + 0.7 * Lisse(v))
        e.vol = { p0 = p0, c1 = c1, c2 = c2, g = E, ue = ue }
    else
        local v = (u - U1) / (1 - U1)
        ue = 1
        W = g - ax * (D * (1 - v) ^ 2)                          -- glisse dans l'axe, se pose en douceur
        s = k
        e.vol = { p0 = p0, c1 = c1, c2 = c2, g = E, ue = 1 }
    end
    local mv = MatriceDe(fw, up, s, A, ancre, W)
    -- V6o (relecture bkm7k, B3 : au coup 3 le gourdin, oriente comme en main tete en bas, pendait le long de la jambe, boule au
    -- genou puis presque au sol, pendant sa sortie) : plancher pendant le vol : le point le plus bas de l'arme reste au-dessus
    -- du bassin - 9 u (releve en Z ; poids 1 jusqu'a u = 0,4, nul a 0,65)
    local wf = 1 - Lisse((u - 0.4) / 0.25)
    local releve = 0
    if wf > 0 then
        local mp = Os(Corps(ply), "ValveBiped.Bip01_Pelvis")
        if mp then
            local zf = mp:GetTranslation().z - 9
            local lo = min((mv * (A.bout or A.base)).z, (mv * A.pointe).z)
            if lo < zf then
                releve = (zf - lo) * wf
                mv:SetTranslation(mv:GetTranslation() + Z * releve)
            end
        end
    end
    -- V6j : hors du corps, sauf a l'arrivee dans la main (u > 0,85 : la matrice rejoint exactement celle de la prise)
    -- V6m (bkm7e : le manche traversait la base du cou pendant ces 3 dernieres images) : poussee gardee et fondue jusqu'a u = 1
    -- V6o : memoire du cote (e.memoS, par sortie)
    if u < 1 then
        local t0 = mv:GetTranslation()
        e.memoS = e.memoS or {}
        PousserHors(Corps(ply), mv, A, "epaules", e.final, e.memoS) -- V6m-5 : et hors des epaules (bkm7i) ; V6n : large au finisher
        if u > 0.85 then mv:SetTranslation(LerpVector(Lisse((1 - u) / 0.15), t0, mv:GetTranslation())) end
    end
    return mv, s, ancre
end

-- V6o (relecture bkm7k, B1 : au retour en garde, le gourdin passait de devant le visage a derriere la tete en 1 image ; essai
-- bkm7l « par l'avant, plus bas » : la cubique coupait au plus court et le gourdin traversait le flanc gauche / l'epaule) : le
-- retour en garde suit une ORBITE autour du corps, calculee a chaque image dans le repere du corps (bassin, avant du rouleau a
-- plat) : de la main (apres l'estoc, devant a droite) il passe par le cote droit, DERRIERE le dos (au-dessus du rouleau), puis
-- revient sur le cote gauche jusqu'a 10 u de l'embouchure gauche, et rentre dans l'axe du rouleau. Rayon >= RMIN_RET (u) de
-- l'axe du bassin, hauteur de la main vers celle de l'embouchure. L'arme vole le manche devant (son axe suit
-- la tangente du trajet, tournee a 1 500 degres/s au plus, sans bascule), puis s'aligne sur l'axe du rouleau avant d'entrer.
local RMIN_RET = 15
local function CheminRetourFinal(r, b, rc, out, u, now)
    local A = r.A
    local mp = Os(Corps(r.ply), "ValveBiped.Bip01_Pelvis")
    local F = rc and rc.m and rc.m:GetForward()
    if not (mp and F) then return end
    F.z = 0
    if F:LengthSqr() < 1e-4 then return end
    F:Normalize()
    local Lg = Z:Cross(F)
    local P0 = mp:GetTranslation()
    local function Cyl(p)
        local q = p - P0
        local x, y = q:Dot(F), q:Dot(Lg)
        return math.deg(math.atan2(y, x)), math.sqrt(x * x + y * y), q.z
    end
    local function Pt(th, rho, h)
        local a = math.rad(th)
        return P0 + F * (rho * cos(a)) + Lg * (rho * sin(a)) + Z * h
    end
    if not r.s0 then local t, rr, h = Cyl(r.a0) r.s0 = { t, rr, h } end
    local Ap = b + out * 10
    local tA, rA, hA = Cyl(Ap)
    local t0, r0, h0 = r.s0[1], r.s0[2], r.s0[3]
    local dDec = -((t0 - tA) % 360)                  -- par l'arriere (la main droite passe derriere le dos)
    if r.sens == nil then r.sens = (dDec > -250) and -1 or 1 end
    local delta = r.sens < 0 and dDec or ((tA - t0) % 360)
    local XO = 0.72
    local function Chemin(x)
        if x <= XO then
            local v = x / XO
            -- bkm7m : rayon ramene plus vite (il partait a 40 u, petit et loin), hauteur descendue plus tot et sans bosse (vu de
            -- profil, a hauteur du menton, il semblait entrer dans la tete en passant derriere)
            local rho = rA + (r0 - rA) * (1 - v) ^ 3
            local w = Clamp(min(v / 0.2, (1 - v) / 0.2), 0, 1)
            rho = rho + max(0, RMIN_RET - rho) * w
            return Pt(t0 + delta * v, rho, h0 + (hA - h0) * (1 - (1 - v) ^ 2))
        end
        return LerpVector((x - XO) / (1 - XO), Ap, b)
    end
    local ue = 1 - (1 - u) ^ 1.3
    local W = Chemin(ue)
    local d = Chemin(min(ue + 0.02, 1)) - W
    if d:LengthSqr() < 1e-6 then d = -out end
    d:Normalize()
    local tgt = LerpVector(Lisse((ue - 0.55) / 0.17), -d, out)
    if tgt:LengthSqr() < 1e-4 then tgt = out * 1 end
    tgt:Normalize()
    if not r.fwC then r.fwC, r.upC, r.memoAx = r.fw, r.up, {} end
    local axC = A.axe == "x" and r.fwC or r.upC
    local dt = Clamp(now - (r.tR or now), 0, 0.05)
    r.tR = now
    local th = math.deg(math.acos(Clamp(axC:Dot(tgt), -1, 1)))
    if th > 0.05 and dt > 0 then
        local fw, up = TournerCadre(r.fwC, r.upC, axC, tgt, min(1, 1500 * dt / th), r.memoAx)
        fw:Normalize()
        up = up - fw * up:Dot(fw)
        up:Normalize()
        r.fwC, r.upC = fw, up
    end
    r.P = Chemin
    return W, r.fwC, r.upC, ue
end

-- ── suivi des coups (anim d'ark_toshi en cours : ply.Ark_Toshi_Anim) ─────────────────────────────────────────────────────
-- 10/12 : joueurs a suivre, cherches 10 fois par seconde (avant : le style de TOUS les joueurs du serveur lu a chaque image) ; soi-meme : a chaque image
local SUIVIS, tSuivis = {}, -1
local function ChercherSuivis(now)
    tSuivis = now + 0.1
    local n = 0
    for _, ply in ipairs(player.GetAll()) do
        if etats[ply] or ply:GetNWString("Ark_Toshi_Style", "") == STYLE then n = n + 1 SUIVIS[n] = ply end
    end
    for k = n + 1, #SUIVIS do SUIVIS[k] = nil end
end
-- 17/12/2026 (FPS) : parmi les porteurs du style, presque tous se promènent hors combat : pour eux, EnBukijutsu lisait la
-- vie, l'invisibilité, la couleur et le style avant d'arriver au mode. Le mode seul est lu d'abord (EnBukijutsu exige le
-- mode « combat » : réponse identique, à chaque image, sans retard). Joueur dormant sans coup en cours ni arme sortie :
-- rien à suivre, rien à dessiner (Vu le refuse) ; repris à l'image de son retour, avant le dessin. Un joueur qui a un état
-- (etats) passe toujours en entier. Interrupteur commun de Toshi : ark_toshi_taches_fond.
function T.PeutEtreActif(ply)             -- dans T : le fichier est a la limite des 200 locaux
    if Ark_Toshi.Fond == false then return true end
    local K = Ark_Toshi.Combat
    if K and K.ModeBrut and K.ModeBrut(ply) ~= "combat" then return false end
    if not ply:IsDormant() then return true end
    local st = ply.Ark_Toshi_Anim
    return st ~= nil and not st.posture
end
hook.Add("Think", "ArkBukijutsuToshi", function()
    local now = CurTime()
    local na = 0
    if now >= tSuivis or now < tSuivis - 0.2 then ChercherSuivis(now)
    else
        local lp = LocalPlayer()
        if IsValid(lp) and SUIVIS[1] ~= lp and T.PeutEtreActif(lp) and EnBukijutsu(lp) then
            local la = false
            for _, x in ipairs(SUIVIS) do if x == lp then la = true break end end
            if not la then ChercherSuivis(now) end
        end
    end
    if #SUIVIS == 0 and #ACTIFS == 0 then return end
    for _, ply in ipairs(SUIVIS) do
        if IsValid(ply) then
        local e = etats[ply]
        local actif = (e or T.PeutEtreActif(ply)) and EnBukijutsu(ply)
        if actif then
            na = na + 1
            ACTIFS[na] = ply
            T._Attacher(ply)
        end
        if actif or e then
        local st = actif and ply.Ark_Toshi_Anim
        local def = st and st.seq and ParSeq()[st.seq]
        -- V6b : meme coup dont le depart glisse vers l'heure du serveur (Ark_Toshi.ConfirmerCoup : st.t0 recale a chaque image) :
        -- on suit son depart sans le relancer (sinon trainee, sortie et eclat du finisher repartaient a chaque image)
        if def and st.t0 and e and e.seq == st.seq and e.t0 ~= st.t0 and math.abs(st.t0 - e.t0) < 0.35 then
            local d = st.t0 - e.t0
            e.t0, e.fin = st.t0, e.fin + d
            if e.range then e.range = e.range + d end
            local F = finis[ply]
            if F and e.final then F.t0, F.fin = F.t0 + d, F.fin + d end
        end
        -- V6b : coup deja range (finisher : l'arme rentre avant la fin de l'anim) : ne pas le recreer a l'image suivante (bkm6g :
        -- l'arme ressortait et rentrait une image sur deux jusqu'a la garde)
        if def and st.t0 and not e and ranges[ply] == st.t0 then def = nil end
        if def and st.t0 and (not e or e.t0 ~= st.t0) then
            local nouvelle = not (e and e.vis and e.arme == def.arme)
            -- V6l (relecture bkm7d : la reprise du gourdin de la main gauche a la droite sautait a travers la tete et la main droite
            -- le tenait par les clous) : quand l'arme change de MAIN, elle rentre dans le rouleau et en ressort dans l'autre main,
            -- comme tous les changements d'arme
            local mainChange = false
            if not nouvelle and e and e.don and def.don and B.M1_DONNEES and B.M1_DONNEES[e.don] and B.M1_DONNEES[def.don]
                and B.M1_DONNEES[e.don].main ~= B.M1_DONNEES[def.don].main then
                nouvelle, mainChange = true, true
            end
            local prev
            if e and e.vis and not nouvelle and e.don and def.don then
                prev = { don = e.don, f = (now - e.t0) * 30 * e.rate,          -- meme arme : on part de la prise en cours
                         main = B.M1_DONNEES and B.M1_DONNEES[e.don] and B.M1_DONNEES[e.don].main }
            end
            local avant = e and e.vis and nouvelle
            local mode = ModeSwitch()
            local aMain = avant and e.mLast and e.ancreL and (e.mLast * e.ancreL)       -- V6p : prise de l'arme qui part (pof B)
            if avant then
                if mode == "vol" then Ranger(ply, e, now, nil, mainChange)
                elseif mode == "A" then PofDisparition(ply, e, now)                    -- V6p : 1er pof, l'ancienne disparait
                end                                                                    -- B : le pof unique est pose plus bas
            end
            local rate = st.rate or def.rate or 1
            local dur = (st.jusqua or def.jusqua or 0.9) / max(rate, 0.01)
            local n = { t0 = st.t0, arme = def.arme, final = def.final, don = def.don, rate = rate, fin = st.t0 + dur, nouvelle = nouvelle,
                prev = prev, hist = {}, lacet = def.lacet, seq = st.seq, deuxMains = def.deuxMains, faceM = def.face }
            n.gauche = MainGauche(n)
            n.tPrise = now                    -- V6i : debut du fondu de prise (heure client ; st.t0 est recale sur le serveur)
            if prev and e and e.mLast then
                local Dn = B.M1_DONNEES and def.don and B.M1_DONNEES[def.don]
                if Dn and prev.main and prev.main ~= Dn.main then n.mPrev, n.changeMain = e.mLast, true end
            end
            if def.rangement then n.range = st.t0 + def.rangement / max(rate, 0.01) end
            etats[ply] = n
            -- V6d : fenetre du finisher (bras libre redresse dans RappelCorps) : du depart a la fin du fondu vers la garde
            -- relecture bkm6t : la fenetre couvre tout le fondu vers la garde (0,3 s) : le bras redresse (pose de la garde) ne retombe
            -- plus vers la pose du finisher avant que la garde soit la
            if def.final then finis[ply] = { t0 = st.t0, fin = st.t0 + dur + 0.42, rate = rate, deuxMains = def.deuxMains, face = def.face } else finis[ply] = nil end
            if nouvelle and mode ~= "vol" then
                -- V6p : A / B : pas de vol ; l'arme apparait dans la main a n.tPop (cachee avant), avec un pof (A : 2e pof, pose au
                -- premier dessin ; B : le pof unique, a la main, tout de suite)
                n.tPop = now + (avant and (mode == "A" and DELAI_A or DELAI_B) or 0.02)
                n.tPop0 = n.tPop
                n.pofA = mode == "A" or not avant
                n.premier = not avant
                if mode == "B" and avant then
                    -- V6p-7 : le pof unique est pose au premier dessin de la nouvelle arme, entre elle et l'ancienne (n.pofB)
                    local A0 = ARMES[e.arme]
                    n.pofB = (A0 and e.mLast and CentreArme(e, A0)) or aMain or ply:WorldSpaceCenter()
                end
            elseif nouvelle then
                -- V6d : l'arme sort du rouleau en volant (MatriceSortie) ; l'arme d'avant part d'abord (DELAI_VOL)
                -- V6l : meme arme qui change de main : elle ressort quand l'autre est presque rentree (pas deux gourdins en grand)
                n.tVol = now + (mainChange and 0.09 or (avant and DELAI_VOL or 0))
                n.tVol0 = n.tVol
                Flash(ply, n.tVol)
                local b = Bouche(ply, n.gauche)
                if b then
                    Pof(pofs, b, 4.5, n.tVol)
                    eclats[#eclats + 1] = { pos = b, t0 = n.tVol, R = 6, bleu = true }
                end
            end
        elseif e and (not EnBukijutsu(ply) or now > (e.range or e.fin + 0.05)) then
            -- retour en garde : la derniere arme rentre dans le rouleau (V6m : 0,27 s, arc moins haut ; relecture bkm7e : « long arc
            -- au-dessus de la tete ~0,3 s sans main »)
            if e.vis and not Masque(ply) then                                -- 12/12 : invisible, rien ne se range a la vue
                if ModeSwitch() == "vol" then Ranger(ply, e, now, 0.27)
                else PofDisparition(ply, e, now, POF_RB) end                         -- V6p : A / B : l'arme part dans un pof
            end
            ranges[ply] = e.t0
            etats[ply] = nil
        end
        end
        end
    end
    for k = na + 1, #ACTIFS do ACTIFS[k] = nil end
end)

hook.Add("PostDrawOpaqueRenderables", "ArkBukijutsuToshi", function(depth, ciel, ciel3d)
    if depth or ciel3d or (ciel and render.GetRenderTarget()) or (#ACTIFS == 0 and #retours == 0) then return end
    local now = CurTime()
    LireCamera()
    for _, ply in ipairs(ACTIFS) do
        if not EnBukijutsu(ply) or Cache(ply) then
            -- rien
        elseif not Vu(ply) then
            if etats[ply] then HorsChamp(etats[ply], now) end
        else
            local mr, pc, bg, bd = RouleauPorte(ply, now)
            if mr then
                if not M_SCR:IsError() then
                    local c = TON_SCR / EchelleTons()
                    M_SCR:SetVector("$color", Vector(c, c, c))
                end
                Dessiner(MDL_SCR, mr)
                RC[ply] = { pos = pc, bg = bg, bd = bd, t = now, m = mr }
            end
            local e = etats[ply]
            local A = e and ARMES[e.arme]
            -- V6b : aussi avant le depart du coup (message recu en avance de l'heure du serveur) : l'arme ne disparait jamais entre
            -- deux coups (bkm6b : gourdin absent ~0,05 s entre le coup 4 et le finisher)
            if A and now >= e.t0 - 0.3 and now <= e.fin then
                local m, k, ancre = MatriceArme(ply, e, A, now)
                if m then
                    -- V6d : arme nouvelle : vol de l'embouchure du rouleau a la main (VOL), puis en main
                    local mv, kv, av = m, k, ancre
                    local cachee = false
                    if e.tPop then
                        if now < e.tPop then cachee = true
                        else
                            local cNeuf = m * ((A.pointe + (A.bout or A.base or Vector(0, 0, 0))) * 0.5)
                            if e.pofB then
                                Pof(pofs, (e.pofB + cNeuf) * 0.5, POF_RB2, now, POF_VITE, POF_VCB)          -- B : un seul pof
                                e.pofB = nil
                            elseif e.pofA then
                                Pof(pofs, cNeuf, e.premier and POF_R or POF_RA, now, POF_VITE, POF_VC)   -- A : 2e pof (1re arme : pof seul, R 12)
                            end
                            e.tPop = nil
                        end
                    end
                    -- V6p : l'arme qui apparait dans le pof se pose avec un petit rebond d'echelle (0,7 -> 1,06 -> 1 en 0,12 s)
                    if not cachee and e.tPop0 and now - e.tPop0 < 0.12 then
                        local x = Clamp((now - e.tPop0) / 0.12, 0, 1)
                        local sc = 0.7 + 0.3 * Rebond(x)
                        local cpt = m * av
                        local g = Matrix() g:Translate(cpt) g:Scale(Vector(sc, sc, sc)) g:Translate(-cpt)
                        mv = g * m
                    end
                    if cachee then
                        -- rien de dessine : la main attend l'arme (poing ferme, RappelCorps)
                    elseif e.tVol then
                        local u = (now - e.tVol) / VOL
                        if u < 1 then
                            local m2, k2, a2 = MatriceSortie(ply, e, A, m, k, ancre, max(u, 0))
                            if m2 then mv, kv, av = m2, k2, a2 end
                        else
                            e.tVol = nil
                            if e.vol then e.vol.ue = 1 end
                            Pof(pofs, m * ancre, 3.5)                    -- pof leger quand l'arme se pose dans la main
                        end
                    end
                    if not cachee then
                    Dessiner(A.mdl, mv)
                    e.vis = true
                    e.tDessin = now
                    e.kLast, e.mLast, e.ancreL = kv, mv, av
                    -- au col (haut du dos -> Neck1), a la tete et a la ligne des epaules, pour la superposer aux images du film
                    e.manche0, e.manche1 = m * Vector(A.axe == "x" and -12 or 0, 0, A.axe == "x" and 0 or -10), m * A.pointe
                    -- V6p : finisher « masse » : a l'image d'impact, poussiere / onde / fissures au sol sous la tete du gourdin
                    -- (cl_style_bukijutsu_masse.lua, T.ImpactMasse)
                    if e.final and e.deuxMains and not e.impactFait and T.MASSE and T.ImpactMasse
                        and now >= e.t0 + T.MASSE.impact / 30 / max(e.rate, 0.01) then
                        e.impactFait = true
                        local pt = mv * A.pointe
                        local tr = util.TraceLine({ start = pt + Z * 24, endpos = pt - Z * 90, mask = MASK_SOLID_BRUSHONLY })
                        T.ImpactMasse(tr.Hit and tr.HitPos or pt, ply)
                    end
                    local h = e.hist
                    if not e.tVol then h[#h + 1] = { p = m * A.pointe, b = m * A.base, t = now } end     -- trainee doree : en main seulement
                    while #h > 10 or (h[1] and now - h[1].t > 0.14) do table.remove(h, 1) end
                    end                                                                -- V6p : if not cachee
                end
            end
        end
    end
    -- armes aspirees dans le rouleau
    for i = #retours, 1, -1 do
        local r = retours[i]
        local u = (now - r.t0) / (r.d or (r.rapide and RETOUR_MAIN) or RETOUR)
        local b, rc
        if IsValid(r.ply) then b, rc = Bouche(r.ply, r.gauche) end
        if u >= 1 or not b then
            if b and not Masque(r.ply) then                                -- 12/12 : devenu invisible pendant le retour : pas de pof
                Pof(pofs, b, r.d and 7 or 4)
                eclats[#eclats + 1] = { pos = b, t0 = now, R = r.d and 9 or 5, bleu = true }
                if not etats[r.ply] then Flash(r.ply, now) end           -- retour en garde (sinon la sortie suivante allume deja le sceau)
            end
            table.remove(retours, i)
        elseif u >= 0 and not Cache(r.ply) then
            -- V6d : l'arme retrecit TOUT DE SUITE vers la main (u^0,4), part sans attendre (trajet lineaire) en arc par le haut et le
            -- cote de la hanche, se couche dans l'axe du rouleau, pointe devant, et rentre par l'embouchure jusqu'au bout
            -- (V6c : depart lent u^1,6, bascule de 200 degres, ancre au milieu de la lame : la naginata « tombait » au sol, bkm6n)
            local A = r.A
            local out = b - rc.pos
            if out:LengthSqr() < 0.01 then out = Z * 1 end
            out:Normalize()
            -- rotation en deux temps : l'arme se redresse d'abord vers le haut et l'exterieur (loin du sol et du corps), puis, petite,
            -- se couche dans l'axe du rouleau, pointe vers l'interieur
            -- (bkm6q : couchee tout de suite, le gourdin du finisher, encore a 0,45, traversait le buste et le visage, prise « main » ;
            -- bkm6r : gardee telle quelle jusqu'a u = 0,3, la naginata filait lame en bas le long de la hanche)
            -- relecture bkm6t : redressee vers le haut, la naginata traversait le visage et le cou. Maintenant : l'arme se tourne
            -- dans l'axe du rouleau, pointe vers l'EXTERIEUR (loin du corps), passe par l'exterieur (a cote de la main, puis a cote
            -- de la hanche, dans l'axe du rouleau) et rentre par l'embouchure, le manche devant, jusqu'a la pointe
            -- V6n (relecture bkm7j, vue « main » : le gourdin lache pendait encore tete en bas jusqu'au genou ~0,03 s) : au
            -- changement de main il se couche dans l'axe du rouleau des u = 0,2
            local fw, up = TournerCadre(r.fw, r.up, A.axe == "x" and r.fw or r.up, out, Lisse(u / (r.rapide and 0.2 or 0.4)))
            local c1, c2 = r.a0 + out * 12 + Z * 7, b + out * 16 + Z * 5
            -- V6i (relecture bkm6y : le gourdin final « flottait » puis disparaissait derriere le bras droit, l'embouchure droite
            -- etant cachee des cameras de gauche) : retour en garde par le HAUT, au-dessus des epaules, puis il descend dans
            -- l'embouchure : visible des deux cotes
            -- V6m (relecture bkm7e : « long arc au-dessus de la tete ») : arc a hauteur d'epaules (26 / 24 -> 14 / 12)
            -- V6o (relecture bkm7k, B1) : le retour en garde suit l'orbite de CheminRetourFinal (plus bas) ; c1 / c2 ne servent
            -- qu'en secours (repere du corps introuvable)
            if r.d then c1, c2 = r.a0 + Z * 8 + out * 4, b + Z * 8 + out * 8 end
            -- V6m (relecture bkm7e : au changement de main, le gourdin lache descendait aux genoux, dans l'axe du rouleau a 16 u de
            -- l'embouchure, et y restait ~0,05 s) : trajet direct vers l'embouchure, un peu au-dessus et a l'exterieur, sans palier
            if r.rapide then c1, c2 = r.a0 + (b - r.a0) * 0.3 + out * 5 + Z * 6, b + out * 5 + Z * 7 end
            -- bkm6o : depart plus franc (la naginata restait ~0,05 s pres de la main en retrecissant)
            -- bkm7f : changement de main a vitesse constante (avec 1,25 il ralentissait encore devant l'embouchure)
            local ue = 1 - (1 - u) ^ (r.rapide and 1 or 1.7)
            local W = Cubique(r.a0, c1, c2, b, ue)
            if r.d then
                local W2, f2, u2, ue2 = CheminRetourFinal(r, b, rc, out, u, now)
                if W2 then W, fw, up, ue = W2, f2, u2, ue2 end
            end
            local anc = LerpVector(Lisse((u - 0.45) / 0.55), r.ancre, A.pointe)
            local s = r.k0 * (1 - 0.85 * u ^ 0.3)
            -- V6n : changement de main : retrecit encore plus vite (0,45 a u = 0,1 ; 0,31 a u = 0,3), ne pend plus jusqu'au genou
            if r.rapide then s = r.k0 * (1 - 0.88 * u ^ 0.2) end
            -- V6i (relecture bkm6y : le kunai « disparaissait », trop vite rapetisse) : les petites armes gardent leur taille
            if A.retourLent then s = r.k0 * (1 - 0.6 * Lisse(u)) end
            local mr = MatriceDe(fw, up, s, A, anc, W)
            -- V6j : hors du corps, sauf a l'entree dans l'embouchure (u > 0,85)
            -- V6o : memoire du cote par retour (r.memo)
            r.memo = r.memo or {}
            local t0r = mr:GetTranslation()
            if u < 0.85 then PousserHors(Corps(r.ply), mr, A, nil, nil, r.memo) end
            -- V6o : journal du retour (a retirer avant serveur) : u, point suivi dans le repere du corps (avant / gauche / haut,
            -- depuis le bassin), poussee, bascules evitees
            Dessiner(A.mdl, mr)
            r.pos, r.b, r.c1, r.c2, r.u = W, b, c1, c2, ue
        end
    end
end)

-- ruban face camera le long d'une suite de points (largeur w, couleurs par point)
local function Ruban(P, w, cam, col, al0, al1)
    local n = #P
    if n < 2 then return end
    mesh.Begin(MATERIAL_QUADS, n - 1)
    for i = 1, n - 1 do
        local a, b = P[i], P[i + 1]
        local t = b - a
        local va = (a - cam):Cross(t)
        if va:LengthSqr() < 1e-6 then va = Z else va:Normalize() end
        local ua, ub = (i - 1) / (n - 1), i / (n - 1)
        local aa, ab = al0 + (al1 - al0) * ua, al0 + (al1 - al0) * ub
        PO(a + va * w) TC(0, ua, 0) CO(col[1], col[2], col[3], aa) AV()
        PO(b + va * w) TC(0, ub, 0) CO(col[1], col[2], col[3], ab) AV()
        PO(b - va * w) TC(0, ub, 1) CO(col[1], col[2], col[3], ab) AV()
        PO(a - va * w) TC(0, ua, 1) CO(col[1], col[2], col[3], aa) AV()
    end
    mesh.End()
end
-- V6p-11 (relecture n° 3 V6p : pofs du switch brefs, mêlés aux éclats d'impact blancs) : sous le pof du switch, une 2e ombre cel
-- gris-bleu plus marquée (même image de la planche 1efc_smk02, décalée en bas à droite, derrière) : la bouffée se détache des éclats
local M_POF_OMBRE = Material("ark_bukijutsu/fx/bk_pof")
local function OmbrePof(c, ag, R, cam)
    local vb = 0.40
    if ag < 0 or ag >= vb then return end
    local fw = c - cam
    fw:Normalize()
    local dr = fw:Cross(Z)
    if dr:LengthSqr() < 1e-4 then dr = Vector(1, 0, 0) end
    dr:Normalize()
    local up = dr:Cross(fw)
    local im = min(11, floor(ag / vb * 12))
    local u0, v0 = (im % 4) * 0.25, floor(im / 4) * 0.25
    local S = R * (0.95 + 0.35 * ag / vb) * 1.08
    local cc = c + (dr * 0.12 - up * 0.12) * S + fw * 3
    render.SetMaterial(M_POF_OMBRE)
    mesh.Begin(MATERIAL_QUADS, 1)
    PO(cc - dr * S + up * S) TC(0, u0, v0) CO(118, 130, 158, 230) AV()
    PO(cc + dr * S + up * S) TC(0, u0 + 0.25, v0) CO(118, 130, 158, 230) AV()
    PO(cc + dr * S - up * S) TC(0, u0 + 0.25, v0 + 0.25) CO(118, 130, 158, 230) AV()
    PO(cc - dr * S - up * S) TC(0, u0, v0 + 0.25) CO(118, 130, 158, 230) AV()
    mesh.End()
end

local function Carre(c, S, cam, r, g, b, a, rot)
    local fw = c - cam
    fw:Normalize()
    local dr = fw:Cross(Z)
    if dr:LengthSqr() < 1e-4 then dr = Vector(1, 0, 0) end
    dr:Normalize()
    local up = dr:Cross(fw)
    if rot then
        local cr, sr = cos(rot), sin(rot)
        dr, up = dr * cr + up * sr, up * cr - dr * sr
    end
    mesh.Begin(MATERIAL_QUADS, 1)
    PO(c - dr * S + up * S) TC(0, 0, 0) CO(r, g, b, a) AV()
    PO(c + dr * S + up * S) TC(0, 1, 0) CO(r, g, b, a) AV()
    PO(c + dr * S - up * S) TC(0, 1, 1) CO(r, g, b, a) AV()
    PO(c - dr * S - up * S) TC(0, 0, 1) CO(r, g, b, a) AV()
    mesh.End()
end

hook.Add("PostDrawTranslucentRenderables", "ArkBukijutsuToshi", function(depth, ciel)
    if depth or ciel or (next(etats) == nil and next(flashs) == nil and #retours == 0 and #eclats == 0 and #pofs == 0) then return end
    local now, cam = CurTime(), EyePos()
    -- trainees dorees (comme les arcs des coups de TenTen dans Storm)
    render.SetMaterial(M_TR)
    for ply, e in pairs(etats) do
        local h = e.hist
        local TR = (ARMES[e.arme] or {}).trainee or {}
        if h and #h >= 2 and now - h[#h].t < 0.05 then
            for i = #h, 2, -1 do
                local a, b = h[i], h[i - 1]
                if (a.p - b.p):Length() / max(a.t - b.t, 0.001) > (TR.vmin or 260) then
                    local u0, u1 = (now - a.t) / 0.14, (now - b.t) / 0.14
                    local al0, al1 = Clamp(1 - u0, 0, 1) * (TR.al or 190), Clamp(1 - u1, 0, 1) * (TR.al or 190)
                    mesh.Begin(MATERIAL_QUADS, 1)
                    PO(a.p) TC(0, u0, 0.5) CO(255, 214, 96, al0) AV()
                    PO(b.p) TC(0, u1, 0.5) CO(255, 214, 96, al1) AV()
                    PO(b.b) TC(0, u1, 1) CO(255, 170, 50, al1 * 0.3) AV()
                    PO(a.b) TC(0, u0, 1) CO(255, 170, 50, al0 * 0.3) AV()
                    mesh.End()
                end
            end
        end
    end
    -- fils de chakra : sillage de l'arme qui sort du rouleau (le long de son vol) et de l'arme qui y retourne
    -- V6d : le fil suit l'arme en vol (V6c : fil seul 0,045 s, puis l'arme apparaissait dans la main)
    render.SetMaterial(M_FIL)
    for ply, e in pairs(etats) do
        local V = e.vol
        if V and e.tVol0 and IsValid(ply) and not Cache(ply) then
            local age = now - e.tVol0
            if age > VOL + 0.1 then e.vol = nil
            elseif age >= 0 then
                local tete = min(V.ue, 1)
                local queue = Lisse((age - VOL * 0.25) / (VOL * 0.85))
                if tete > queue + 0.01 then
                    local P = {}
                    for j = 0, 8 do P[#P + 1] = Cubique(V.p0, V.c1, V.c2, V.g, queue + (tete - queue) * j / 8) end
                    Ruban(P, 1.5, cam, { 160, 220, 255 }, 40, 230)
                end
            end
        end
    end
    for _, r in ipairs(retours) do
        if r.b and r.c1 and IsValid(r.ply) and not Cache(r.ply) then
            local u = Clamp(r.u or 0, 0, 1)
            local P = {}
            local u0 = max(0, u - 0.45)
            for j = 0, 7 do
                local x = u0 + (u - u0) * j / 7
                P[#P + 1] = r.P and r.P(x) or Cubique(r.a0, r.c1, r.c2, r.b, x)       -- V6o : orbite du retour en garde
            end
            -- V6o (bkm7n : vu de 3/4 avant, le fil de l'orbite, derriere elle, se dessinait A TRAVERS le cou) : le fil du retour en
            -- garde est cache par le corps (M_FIL_Z) ; les autres fils restent visibles a travers (bkm5b)
            if r.P then render.SetMaterial(M_FIL_Z) end
            Ruban(P, 1.4, cam, { 170, 220, 255 }, 0, 230)
            if r.P then render.SetMaterial(M_FIL) end
        end
    end
    -- sceau du rouleau : l'etui s'allume en bleu (il se gonfle aussi, voir Rouleau) quand une arme en sort ou y rentre
    for ply, L in pairs(flashs) do
        local r = RC[ply]
        -- 18/12 : entree retiree quand son dernier eclair est fini (Bosse vaut 0 au-dela de FLASH : meme image). Avant, elle restait
        -- jusqu'au depart du joueur et ce crochet ne sortait plus en premiere ligne, a chaque image, chez qui l'avait vue une fois.
        local vif = false
        for _, t in ipairs(L) do if now - t <= FLASH then vif = true break end end
        if not vif then
            flashs[ply] = nil
        elseif IsValid(ply) and r and r.m and now - r.t < 0.2 and not Cache(ply) then
            local g = 0
            for _, t in ipairs(L) do g = max(g, Bosse(now - t, FLASH)) end
            if g > 0 then
                Lueur(MDL_SCR, r.m, nil, 0.09 * g)      -- V6b : rouleau plus fonce, lueur reduite (bkm6e/f : il devenait bleu)
            end
        elseif not IsValid(ply) then
            flashs[ply] = nil
        end
    end
    render.SetMaterial(M_ECLAT)
    for i = #eclats, 1, -1 do
        local x = eclats[i]
        local age = now - x.t0
        if age > 0.18 then table.remove(eclats, i)
        elseif age >= 0 then
            local S = x.R * (0.35 + 0.65 * age / 0.18)
            local a = 255 * (1 - age / 0.18)
            if x.bleu then Carre(x.pos, S, cam, 170, 225, 255, a) else Carre(x.pos, S, cam, 255, 220, 120, a) end
        end
    end
    -- pofs (fumee du rang D)
    local D = B.SORTS and B.SORTS.d
    for i = #pofs, 1, -1 do
        local p = pofs[i]
        local age = now - p.t0
        local ag = age * (p.vite or 1)                                         -- V6p : pof du switch joue plus vite (~0,3 s)
        if ag > 0.45 then table.remove(pofs, i)
        elseif ag >= 0 and D and D.Pof then
            local pos = p.pos
            if p.vc then local v = cam - pos v:Normalize() pos = pos + v * p.vc end      -- V6p : pof du switch avance vers la camera
            if p.vc then OmbrePof(pos, ag, p.R, cam) end                               -- V6p-11 : ombre cel marquee
            D.Pof(pos, ag, p.R, cam, p.g)
        end
    end
end)

-- ── V6 : orientation du corps et doigts fermes sur le manche (rappel d'os du corps du proxy, apres celui d'ark_toshi) ──────
local ROT_HAUT, ROT_MAX = 0.3, 40
local function TournerZ(M, px, py, c, s)                  -- autour de la verticale (c, s : cosinus et sinus)
    local a1, b1, c1, x, a2, b2, c2, y, a3, b3, c3, z, d1, d2, d3, d4 = M:Unpack()
    x, y = x - px, y - py
    M:SetUnpacked(a1 * c - a2 * s, b1 * c - b2 * s, c1 * c - c2 * s, px + x * c - y * s, a1 * s + a2 * c, b1 * s + b2 * c, c1 * s + c2 * c, py + x * s + y * c,
        a3, b3, c3, z, d1, d2, d3, d4)
end
-- rotation de a degres autour de l'axe unitaire ax, en 9 nombres (Rodrigues) : calculee une fois pour toute une liste d'os
local function Rotation(ax, a)
    local r = math.rad(a)
    local c, s = cos(r), sin(r)
    local x, y, z = ax.x, ax.y, ax.z
    local k = 1 - c
    return c + x * x * k, x * y * k - z * s, x * z * k + y * s, y * x * k + z * s, c + y * y * k, y * z * k - x * s, z * x * k - y * s, z * y * k + x * s, c + z * z * k
end
local function Appliquer(M, px, py, pz, r1, r2, r3, r4, r5, r6, r7, r8, r9)
    local a1, b1, c1, x, a2, b2, c2, y, a3, b3, c3, z, d1, d2, d3, d4 = M:Unpack()
    x, y, z = x - px, y - py, z - pz
    M:SetUnpacked(r1 * a1 + r2 * a2 + r3 * a3, r1 * b1 + r2 * b2 + r3 * b3, r1 * c1 + r2 * c2 + r3 * c3, px + r1 * x + r2 * y + r3 * z,
        r4 * a1 + r5 * a2 + r6 * a3, r4 * b1 + r5 * b2 + r6 * b3, r4 * c1 + r5 * c2 + r6 * c3, py + r4 * x + r5 * y + r6 * z,
        r7 * a1 + r8 * a2 + r9 * a3, r7 * b1 + r8 * b2 + r9 * b3, r7 * c1 + r8 * c2 + r9 * c3, pz + r7 * x + r8 * y + r9 * z, d1, d2, d3, d4)
end
local function TournerAxe(M, pv, ax, a) Appliquer(M, pv.x, pv.y, pv.z, Rotation(ax, a)) end
local function TournerListe(corps, L, pv, ax, a)
    local px, py, pz = pv.x, pv.y, pv.z
    local r1, r2, r3, r4, r5, r6, r7, r8, r9 = Rotation(ax, a)
    for k = 1, #L do
        local M = corps:GetBoneMatrix(L[k])
        if M then Appliquer(M, px, py, pz, r1, r2, r3, r4, r5, r6, r7, r8, r9) corps:SetBoneMatrix(L[k], M) end
    end
end
local DOIGTS = { { "1", "11", "12" }, { "2", "21", "22" }, { "3", "31", "32" }, { "4", "41", "42" } }
local ANG_DOIGTS = { 62, 72, 45 }
local function IndexCorps(corps)
    local I = corps.ArkBkOs
    if I then return I end
    I = { sous = {} }
    local function L(n) return corps:LookupBone(n) end
    I.pelvis, I.spine1, I.spine4 = L("ValveBiped.Bip01_Pelvis"), L("ValveBiped.Bip01_Spine1"), L("ValveBiped.Bip01_Spine4")
    I.bg, I.bd = L("ValveBiped.Bip01_L_UpperArm"), L("ValveBiped.Bip01_R_UpperArm")
    for _, c in ipairs(COTES) do
        local H = { main = L("ValveBiped.Bip01_" .. c .. "_Hand"), doigts = {} }
        for d, ch in ipairs(DOIGTS) do
            H.doigts[d] = {}
            for j, s in ipairs(ch) do H.doigts[d][j] = L("ValveBiped.Bip01_" .. c .. "_Finger" .. s) end
        end
        H.pouce = { L("ValveBiped.Bip01_" .. c .. "_Finger0"), L("ValveBiped.Bip01_" .. c .. "_Finger01"), L("ValveBiped.Bip01_" .. c .. "_Finger02") }
        I[c] = H
    end
    local nb = corps:GetBoneCount() or 0
    if I.spine1 then
        for i = 0, nb - 1 do
            local q, n = i, 0
            while q and q >= 0 and n < 64 do
                if q == I.spine1 then I.sous[#I.sous + 1] = i break end
                q, n = corps:GetBoneParent(q), n + 1
            end
        end
    end
    -- V6d : chaines des bras (epaule, coude) et leurs descendants (bras libre redresse au finisher)
    I.ua = { L = I.bg, R = I.bd }
    I.fa = { L = L("ValveBiped.Bip01_L_Forearm"), R = L("ValveBiped.Bip01_R_Forearm") }
    I.sousBras, I.sousAvant, I.sousMain = { L = {}, R = {} }, { L = {}, R = {} }, { L = {}, R = {} }
    for i = 0, nb - 1 do
        local q, n = i, 0
        while q and q >= 0 and n < 64 do
            -- V6m : la main et ses descendants (limiteur de vitesse du poignet, 2e main sur le manche)
            if q == I.L.main then I.sousMain.L[#I.sousMain.L + 1] = i elseif q == I.R.main then I.sousMain.R[#I.sousMain.R + 1] = i end
            if q == I.fa.L then I.sousAvant.L[#I.sousAvant.L + 1] = i elseif q == I.fa.R then I.sousAvant.R[#I.sousAvant.R + 1] = i end
            if q == I.ua.L then I.sousBras.L[#I.sousBras.L + 1] = i break elseif q == I.ua.R then I.sousBras.R[#I.sousBras.R + 1] = i break end
            q, n = corps:GetBoneParent(q), n + 1
        end
    end
    corps.ArkBkOs = I
    return I
end
local function PosOs(corps, i) local m = i and corps:GetBoneMatrix(i) return m and m:GetTranslation() end
-- ferme une main sur le segment a -> b (manche) si elle en est assez pres ; V6d : poids (0..1) = fraction de la fermeture
local LOIN = false                                          -- corps en cours a plus de D_DOIGTS de la camera
local function FermerMain(corps, H, a, b, force, poids)
    if LOIN then return end
    poids = poids or 1
    local d1, d4 = H.doigts[1][1], H.doigts[4][1]
    local p1, p4 = PosOs(corps, d1), PosOs(corps, d4)
    if not (p1 and p4) then return end
    local ax = p1 - p4
    if ax:LengthSqr() < 0.01 then return end
    ax:Normalize()
    local kc = (p1 + p4) * 0.5
    local ab = b - a
    local L2 = ab:LengthSqr()
    if L2 < 1 then return end
    local q = a + ab * Clamp((kc - a):Dot(ab) / L2, 0, 1)
    local n = q - kc
    if not force and n:Length() > 7 then return end
    n = n - ax * n:Dot(ax)
    -- V6b : manche pile sur les jointures : on garde le sens de fermeture de l'image d'avant (la main restait ouverte)
    if n:LengthSqr() < 0.04 then
        if not (force and H.nPrec) then return end
        n = H.nPrec
    end
    n:Normalize()
    H.nPrec = n
    local ferme = true
    for _, ch in ipairs(H.doigts) do
        for j = 1, 3 do
            local i = ch[j]
            local M = i and corps:GetBoneMatrix(i)
            if M then
                local pv = M:GetTranslation()
                local nxt = ch[j + 1] and PosOs(corps, ch[j + 1])
                local dir = nxt and (nxt - pv) or M:GetForward()
                local sg = (ax:Cross(dir)):Dot(n) >= 0 and 1 or -1
                for k = j, 3 do
                    local ik = ch[k]
                    local Mk = ik and corps:GetBoneMatrix(ik)
                    if Mk then TournerAxe(Mk, pv, ax, sg * ANG_DOIGTS[j] * poids) corps:SetBoneMatrix(ik, Mk) end
                end
            end
        end
    end
    for j = 2, 3 do                                     -- pouce : referme un peu sur le manche
        local i = H.pouce[j]
        local M = i and corps:GetBoneMatrix(i)
        if M then
            local pv = M:GetTranslation()
            local dir = M:GetForward()
            local sg = (ax:Cross(dir)):Dot(n) >= 0 and 1 or -1
            for k = j, 3 do
                local ik = H.pouce[k]
                local Mk = ik and corps:GetBoneMatrix(ik)
                if Mk then TournerAxe(Mk, pv, ax, sg * 28 * poids) corps:SetBoneMatrix(ik, Mk) end
            end
        end
    end
    return ferme
end
-- V6d (relecture bkm6n : « bras libre qui pend 0,1-0,15 s, main ouverte a la cuisse », preparation du finisher et juste avant le
-- retour en garde) : pendant la fenetre du finisher, un bras qui ne tient pas l'arme et PEND (bras tendu, a moins de ~35 degres de
-- la verticale) est replie vers la pose qu'il a dans la garde du style, poing ferme :
--   gauche : poing de garde devant la poitrine (la garde a la main gauche devant) ;
--   droite : poing dans le bas du dos, contre le rouleau (la garde a la main droite derriere le dos) : le fondu vers la garde
--   continue sans balayer le corps.
-- Deux rotations par bras (epaule puis coude, solution a deux os, coude vers le pole), dosees par le poids lisse.
-- cible : av (avant du buste), bas, dedans (vers l'axe du corps), en longueurs de bras ; pole du coude : {haut, cote, avant}
local CIBLES_BRAS = {
    L = { av = 0.45, bas = 0.06, dedans = 0.12, pole = { -1, 0.5, -0.2 } },          -- bkm6v : un peu plus haut (poing de garde)
    -- relecture bkm6t (« bras droit qui pend le long du corps, main a la hanche ») : main et coude de la GARDE elle-meme, mesures
    -- sur le SMD de la garde (scratchpad garde_bras.py) : main a 0,47 longueur de bras derriere l'epaule, 0,44 dessous, dans
    -- l'axe ; coude vers l'exterieur (0,40), un peu en arriere et dessous. La garde prend la suite sans changement de pose
    R = { av = -0.47, bas = 0.44, dedans = 0.0, pole = { -0.25, 0.40, -0.17 } },
}
-- bkm6p (journal « bras » du banc) : le critere « pend » seul plafonnait a 0,6 pour le bras gauche (le bras redescendait a la
-- hanche 1-2 images avant le balancier) et ne prenait jamais le bras droit apres le rangement (main a la hanche, t0 + 0,99 a
-- ~1,12 s). L'anim du finisher (2tencmr02) etant fixe, chaque bras a aussi sa fenetre en IMAGES de l'anim (30 i/s x rate) :
--   gauche : la main lache le manche (image ~18) jusqu'au balancier vers l'arriere (image ~25, contact 26) ;
--   droite : des que l'arme rentre (image 34) jusqu'a la fin de la fenetre (la garde prend la suite, meme pose du bras).
local FENETRES_FINISHER = { L = { -3, 1.5 }, L2 = { 27, 2 }, R = { 34, 1.2 } }
-- pose du bras gauche dans la GARDE (SMD de la garde, garde_bras.py) : main devant (0,48), a hauteur d'epaule, vers l'exterieur
-- (0,65) ; coude vers l'exterieur et dessous. Apres l'estoc le bras gauche y va directement : la garde prend la suite sans saut
local GARDE_L = { av = 0.48, bas = 0.015, dedans = -0.645, pole = { -0.26, 0.39, 0.15 } }
local function MelangeCible(A, Bc, m)
    if m <= 0.001 then return A end
    if m >= 0.999 then return Bc end
    local function l(x, y) return x + (y - x) * m end
    return { av = l(A.av, Bc.av), bas = l(A.bas, Bc.bas), dedans = l(A.dedans, Bc.dedans),
             pole = { l(A.pole[1], Bc.pole[1]), l(A.pole[2], Bc.pole[2]), l(A.pole[3], Bc.pole[3]) } }
end
local function PoidsFenetre(c, f)
    local W = FENETRES_FINISHER[c]
    local x = Lisse((f - W[1]) / W[2])
    if W[3] then x = x * (1 - Lisse((f - W[3]) / W[4])) end
    return x
end
local function TournerSous(corps, L, pv, a, b)
    a, b = a:GetNormalized(), b:GetNormalized()
    local ax = a:Cross(b)
    local s = ax:Length()
    if s < 1e-4 then return end
    ax = ax * (1 / s)
    local ang = math.deg(math.atan2(s, a:Dot(b)))
    TournerListe(corps, L, pv, ax, ang)
end
-- poids « pend » du bras c (0..1), sur la pose de l'anim : main SOUS le bassin et bras tourne vers le bas
-- (bkm6o : avec « tendu, a moins de 35 degres de la verticale », le bras qui pend vers le genou dans la fente du finisher, ~40
-- degres, n'etait jamais pris). Les mains de la garde (devant, poing sur le rouleau) sont au-dessus du bassin : jamais prises.
local function Pend(corps, I, c)
    local S, W, P = PosOs(corps, I.ua[c]), PosOs(corps, I[c].main), PosOs(corps, I.pelvis)
    if not (S and W and P) then return 0 end
    local d = S:Distance(W)
    if d < 1 then return 0 end
    local cosV = (S.z - W.z) / d
    return Lisse((P.z + 10 - W.z) / 6) * Lisse((cosV - 0.55) / 0.25)      -- V6i : des la hanche (bkm6y : index pointe, main a la hanche)
end
local function LeverBras(corps, I, c, w, av, cote, C)
    local S, E, W = PosOs(corps, I.ua[c]), PosOs(corps, I.fa[c]), PosOs(corps, I[c].main)
    if not (S and E and W) then return end
    local L1, L2 = S:Distance(E), E:Distance(W)
    local Lt = L1 + L2
    if L1 < 1 or L2 < 1 then return end
    C = C or CIBLES_BRAS[c]
    local T = S + av * (C.av * Lt) - Z * (C.bas * Lt) - cote * (C.dedans * Lt)
    local P = Z * C.pole[1] + cote * C.pole[2] + av * C.pole[3]
    local dv = T - S
    local dl = dv:Length()
    if dl < 0.5 then return end
    local dir = dv * (1 / dl)
    local d = Clamp(dl, math.abs(L1 - L2) + 0.5, Lt * 0.97)
    T = S + dir * d
    local a = (L1 * L1 - L2 * L2 + d * d) / (2 * d)
    local h = math.sqrt(max(L1 * L1 - a * a, 0))
    local p = P - dir * P:Dot(dir)
    if p:LengthSqr() < 1e-4 then p = -Z * 1 end
    p:Normalize()
    local Ec = S + dir * a + p * h
    local ew = LerpVector(w, (E - S):GetNormalized(), (Ec - S):GetNormalized())
    if ew:LengthSqr() < 1e-4 then return end
    ew:Normalize()
    local Ew = S + ew * L1
    TournerSous(corps, I.sousBras[c], S, E - S, Ew - S)
    local W1 = PosOs(corps, I[c].main)
    if not W1 then return end
    TournerSous(corps, I.sousAvant[c], Ew, W1 - Ew, LerpVector(w, W, T) - Ew)
end
-- poing ferme : directions ABSOLUES des phalanges dans le repere de la main (avant = poignet -> jointures, paume = cote du pouce),
-- comme le poing droit de la garde de Lee (SMD de la garde, cinematique directe : phalanges a ~90 puis ~180 degres vers la paume)
-- (bkm6s : la fermeture « en plus » de 62/72/45 degres, sur une main deja a demi fermee par l'anim (cmr02 image 36), faisait
-- passer les doigts a travers la paume : la main paraissait ouverte juste apres le rangement)
local POING = { 88, 176, 250 }
-- V6i : pouce du poing : replie en travers des phalanges moyennes de l'index et du majeur
local function PoucePoing(corps, H, ax, av, nrm, w)
    local P0, Pt = PosOs(corps, H.pouce[1]), nil
    local m1, m2 = PosOs(corps, H.doigts[1][2]), PosOs(corps, H.doigts[2][2])
    if not (P0 and m1 and m2) then return end
    local T = (m1 + m2) * 0.5 + nrm * 0.7
    for jj = 1, 3 do
        local i = H.pouce[jj]
        local M = i and corps:GetBoneMatrix(i)
        if M then
            local pv = M:GetTranslation()
            local nxt = H.pouce[jj + 1] and PosOs(corps, H.pouce[jj + 1])
            local cur = nxt and (nxt - pv) or M:GetForward()
            local want = jj == 3 and (-ax) or (T - pv)
            if jj == 2 then want = (T - ax * 1.2) - pv end
            if cur:LengthSqr() > 1e-6 and want:LengthSqr() > 1e-6 then
                cur:Normalize() want:Normalize()
                local r = cur:Cross(want)
                local sn = r:Length()
                if sn > 1e-4 then
                    r = r * (1 / sn)
                    local an = math.deg(math.atan2(sn, cur:Dot(want))) * w * (jj == 1 and 0.6 or 1)
                    for kk = jj, 3 do
                        local ik = H.pouce[kk]
                        local Mk = ik and corps:GetBoneMatrix(ik)
                        if Mk then TournerAxe(Mk, pv, r, an) corps:SetBoneMatrix(ik, Mk) end
                    end
                end
            end
        end
    end
end
-- main ouverte ? base de la phalange distale de l'index et du majeur DEVANT les jointures (dans l'axe poignet -> jointures) :
-- poing ferme ~ -0,5, main ouverte ou doigts plies a l'envers ~ +0,9 (bkm6x : au coup 4 les doigts plies a l'envers passaient
-- pour fermes avec l'ancien test sur la direction de la phalange)
local function MainOuverte(corps, I, c)
    if LOIN then return false, 0 end
    local H = I[c]
    local ph = PosOs(corps, H.main)
    local p1, p2, p4 = PosOs(corps, H.doigts[1][1]), PosOs(corps, H.doigts[2][1]), PosOs(corps, H.doigts[4][1])
    if not (ph and p1 and p2 and p4) then return false, 0 end
    local ax = p1 - p4
    if ax:LengthSqr() < 0.01 then return false, 0 end
    ax:Normalize()
    local av = (p1 + p2 + p4) / 3 - ph
    av = av - ax * av:Dot(ax)
    if av:LengthSqr() < 0.01 then return false, 0 end
    av:Normalize()
    -- V6m (bkm7g, gros plan main gauche au coup 3 : index tendu, moyenne a -0,41 donc « fermee ») : le doigt LE PLUS ouvert des
    -- deux (index, majeur) decide
    local n, sm = 0, -9
    for d = 1, 2 do
        local k0, k3 = PosOs(corps, H.doigts[d][1]), PosOs(corps, H.doigts[d][3])
        if k0 and k3 then
            local v = k3 - k0
            local l = v:Length()
            if l > 0.05 then sm = max(sm, v:Dot(av) / l) n = n + 1 end
        end
    end
    if n == 0 then return false, 0 end
    -- V6i (relecture bkm6y : a -0,19 deux doigts restaient leves au coup 4) : « fermee » seulement sous -0,35 (poing : ~ -0,5)
    return sm > -0.35, sm
end
local function FermerPoing(corps, I, c, w)
    if LOIN then return end
    local H = I[c]
    local ph, p0 = PosOs(corps, H.main), PosOs(corps, H.pouce[1])
    local p1, p2, p4 = PosOs(corps, H.doigts[1][1]), PosOs(corps, H.doigts[2][1]), PosOs(corps, H.doigts[4][1])
    if not (ph and p0 and p1 and p2 and p4) then return end
    local ax = p1 - p4
    if ax:LengthSqr() < 0.01 then return end
    ax:Normalize()
    local j = (p1 + p2 + p4) / 3
    local av = j - ph
    av = av - ax * av:Dot(ax)
    if av:LengthSqr() < 0.01 then return end
    av:Normalize()
    local nrm = ax:Cross(av)
    if (p0 - j):Dot(nrm) < 0 then nrm = -nrm end
    local k = av:Cross(nrm)
    k:Normalize()
    for _, ch in ipairs(H.doigts) do
        for jj = 1, 3 do
            local i = ch[jj]
            local M = i and corps:GetBoneMatrix(i)
            if M then
                local pv = M:GetTranslation()
                local nxt = ch[jj + 1] and PosOs(corps, ch[jj + 1])
                local cur = nxt and (nxt - pv) or M:GetForward()
                if cur:LengthSqr() > 1e-6 then
                    cur:Normalize()
                    local want = RotAxe(av, k, POING[jj])
                    local r = cur:Cross(want)
                    local sn = r:Length()
                    if sn > 1e-4 then
                        r = r * (1 / sn)
                        local an = math.deg(math.atan2(sn, cur:Dot(want))) * w
                        for kk = jj, 3 do
                            local ik = ch[kk]
                            local Mk = ik and corps:GetBoneMatrix(ik)
                            if Mk then TournerAxe(Mk, pv, r, an) corps:SetBoneMatrix(ik, Mk) end
                        end
                    end
                end
            end
        end
    end
    PoucePoing(corps, H, ax, av, nrm, w)
end
-- ── V6m : mains (Toshi, 03/12 : « fais gaffe au placement des mains ») ───────────────────────────────────────────────────
-- rotation (axe unitaire, angle en degres) qui amene le repere orthonorme (a1, a2, a3) sur (b1, b2, b3)
local function RotEntre(a1, a2, a3, b1, b2, b3)
    local tr = a1:Dot(b1) + a2:Dot(b2) + a3:Dot(b3)
    local th = math.deg(math.acos(Clamp((tr - 1) / 2, -1, 1)))
    if th < 0.05 then return nil, 0 end
    local ax = (a1:Cross(b1) + a2:Cross(b2) + a3:Cross(b3)) * 0.5
    if ax:LengthSqr() < 1e-6 then
        -- ~180 degres : axe = colonne la plus forte de (R + I)
        local best
        for _, v in ipairs({ a1, a2, a3 }) do
            local w = b1 * a1:Dot(v) + b2 * a2:Dot(v) + b3 * a3:Dot(v) + v
            if not best or w:LengthSqr() > best:LengthSqr() then best = w end
        end
        ax = best
    end
    if ax:LengthSqr() < 1e-10 then return nil, 0 end
    ax:Normalize()
    return ax, th
end
-- poignet a vitesse limitee : dans l'anim Storm du coup 2 (naginata, cmb01), la main gauche tourne de 178 degres sur l'avant-bras
-- entre les images 2 et 3 (moulinet) : la main « sautait » et l'arme (limitee, V6k) ne la suivait plus. La rotation de la main
-- dans le repere de l'avant-bras ne change jamais plus vite que VIT_MAIN degres par seconde de jeu ; l'arme, calculee sur la main,
-- suit d'elle-meme
local VIT_MAIN = 1500
local function LimiterMain(corps, I, c, O, now)
    O.lm = O.lm or {}
    local Mf, Mh = I.fa[c] and corps:GetBoneMatrix(I.fa[c]), I[c].main and corps:GetBoneMatrix(I[c].main)
    if not (Mf and Mh) then return end
    local F, Rr, U = Mf:GetForward(), Mf:GetRight(), Mf:GetUp()
    local function Loc(v) return Vector(v:Dot(F), v:Dot(Rr), v:Dot(U)) end
    local function Mon(v) return F * v.x + Rr * v.y + U * v.z end
    local hf, hu = Mh:GetForward(), Mh:GetUp()
    hf:Normalize() hu:Normalize()
    local tf, tu = Loc(hf), Loc(hu)
    local S = O.lm[c]
    if not S or now - S.t > 0.1 or now < S.t then
        O.lm[c] = { t = now, f = tf, u = tu, tp = now }
        return
    end
    if S.t ~= now then
        -- pas depuis la derniere image (S.f / S.u = resultat limite de l'image d'avant)
        local pf, pu = S.f, S.u
        local pr, trr = pu:Cross(pf), tu:Cross(tf)
        local ax, th = RotEntre(pf, pr, pu, tf, trr, tu)
        local pas = VIT_MAIN * (now - S.t)
        if ax and th > pas then
            S.f, S.u = RotAxe(pf, ax, pas), RotAxe(pu, ax, pas)
            S.lim = true
        else
            S.f, S.u, S.lim = tf, tu, false
        end
        S.t = now
    end
    if not S.lim then return end
    -- applique : rotation de la main actuelle vers la main limitee, autour du poignet (main et doigts)
    local wf, wu = Mon(S.f), Mon(S.u)
    wf:Normalize() wu = wu - wf * wu:Dot(wf) wu:Normalize()
    local ax, th = RotEntre(hf, hu:Cross(hf), hu, wf, wu:Cross(wf), wu)
    if ax then TournerListe(corps, I.sousMain[c], Mh:GetTranslation(), ax, th) end
end
-- 2e main sur le manche (gourdin, coups 3 et 4 : Storm tient le kon a deux mains ; sur le gourdin, plus court, la main droite
-- tombait sur la tete cloutee ou a cote) : la paume de la main c est amenee sur l'axe de l'arme (point T) par le bras (deux os,
-- coude du cote ou il est), la main s'aligne sur le manche (jointures dans l'axe), puis les doigts se ferment dessus
local function PaumeI(corps, I, c)
    local H = I[c]
    local ph, p0 = PosOs(corps, H.main), PosOs(corps, H.pouce[1])
    local p1, p2, p4 = PosOs(corps, H.doigts[1][1]), PosOs(corps, H.doigts[2][1]), PosOs(corps, H.doigts[4][1])
    if not (ph and p1 and p2 and p4) then return end
    local ax = p1 - p4
    if ax:LengthSqr() < 0.01 then return end
    ax:Normalize()
    local j = (p1 + p2 + p4) / 3
    local av = j - ph
    av = av - ax * av:Dot(ax)
    if av:LengthSqr() < 0.01 then return end
    av:Normalize()
    local nrm = ax:Cross(av)
    if p0 and (p0 - j):Dot(nrm) < 0 then nrm = -nrm end
    return j - av * 0.9 + nrm * 1.3, ax, ph
end
local function BrasVers(corps, I, c, Wt)
    local S, E, W = PosOs(corps, I.ua[c]), PosOs(corps, I.fa[c]), PosOs(corps, I[c].main)
    if not (S and E and W) then return end
    local L1, L2 = S:Distance(E), E:Distance(W)
    if L1 < 1 or L2 < 1 then return end
    local dv = Wt - S
    local dl = dv:Length()
    if dl < 0.5 then return end
    local dir = dv * (1 / dl)
    local d = Clamp(dl, math.abs(L1 - L2) + 0.5, (L1 + L2) * 0.985)
    local p = (E - S) - dir * (E - S):Dot(dir)                    -- coude : du cote ou il est deja
    if p:LengthSqr() < 1e-4 then p = -Z * 1 end
    p:Normalize()
    local a = (L1 * L1 - L2 * L2 + d * d) / (2 * d)
    local h = math.sqrt(max(L1 * L1 - a * a, 0))
    local Ec = S + dir * a + p * h
    TournerSous(corps, I.sousBras[c], S, E - S, Ec - S)
    local W1 = PosOs(corps, I[c].main)
    if not W1 then return end
    TournerSous(corps, I.sousAvant[c], Ec, W1 - Ec, (S + dir * d) - Ec)
end
local function MainSurManche(corps, I, c, T, dir, w, marteau)
    local P0, ax0, W0 = PaumeI(corps, I, c)
    if not P0 then return end
    -- 1) bras : la paume vers T (dosage w)
    BrasVers(corps, I, c, W0 + ((T - P0) * w))
    -- 2) main : jointures dans l'axe du manche (rotation la plus courte, au poignet)
    local P1, ax1, W1 = PaumeI(corps, I, c)
    if not P1 then return end
    -- V6q (bkq4 : poignet gauche qui basculait de ~190 degres pendant la levee : le sens « le plus proche » s'inversait) :
    -- marteau = prise en marteau imposee (index vers la tete de l'arme, sens de dir)
    local cible = (marteau or ax1:Dot(dir) >= 0) and dir or -dir
    local r = ax1:Cross(cible)
    local s = r:Length()
    if s > 1e-4 then
        r = r * (1 / s)
        local an = math.deg(math.atan2(s, ax1:Dot(cible))) * w
        TournerListe(corps, I.sousMain[c], W1, r, an)
    end
    -- 3) bras, 2e passe : la paume (apres l'alignement) sur T
    local P2, _, W2 = PaumeI(corps, I, c)
    if P2 then BrasVers(corps, I, c, W2 + ((T - P2) * w)) end
end
local function Torsion(corps, I, c)
    local Mf, Mh = I.fa[c] and corps:GetBoneMatrix(I.fa[c]), I[c].main and corps:GetBoneMatrix(I[c].main)
    if not (Mf and Mh) then return 0 end
    local ff, fu, hu = Mf:GetForward(), Mf:GetUp(), Mh:GetUp()
    ff:Normalize()
    hu = hu - ff * hu:Dot(ff)
    fu = fu - ff * fu:Dot(ff)
    if hu:LengthSqr() < 1e-6 or fu:LengthSqr() < 1e-6 then return 0 end
    hu:Normalize() fu:Normalize()
    return math.deg(math.atan2(fu:Cross(hu):Dot(ff), Clamp(fu:Dot(hu), -1, 1)))
end
-- V6q : finisher « masse de face » (voir RappelCorps) : inclinaison max du manche vers l'arriere (degres) quand les mains sont
-- FACE_H u au-dessus des epaules ; ecart des deux mains sur le manche (u) ; pivot du manche (u derriere / sous les epaules)
local FACE_ALPHA, FACE_H, FACE_ECART, FACE_RECUL, FACE_BAS = 45, 14, 6, 4, 4
-- bkq6 : angle du manche (degres au-dessus de l'avant horizontal, dans le plan de la visee) selon la hauteur des mains au-dessus
-- des epaules (en longueurs de bras) ; lineaire entre les points
local FACE_BRAS = 23
local FACE_PTS = { { -0.8, -50 }, { -0.2, 0 }, { 0.3, 45 }, { 0.8, 112 }, { 1.0, 122 } }
local function FaceAngle(hz)
    if hz <= FACE_PTS[1][1] then return FACE_PTS[1][2] end
    for k = 2, #FACE_PTS do
        local a, b = FACE_PTS[k - 1], FACE_PTS[k]
        if hz <= b[1] then return a[2] + (b[2] - a[2]) * (hz - a[1]) / (b[1] - a[1]) end
    end
    return FACE_PTS[#FACE_PTS][2]
end
local FACE_ENTREE, FACE_VISAGE = 0.12, 15     -- relecture n° 1 V6q : entree en 0,12 s (7 images) ; prise >= 11 u devant la tete
local FACE_AVANT = 0.6                 -- bkq1 : manche qui descend : composante vers l'avant d'au moins 0,6 (~37 degres de la verticale)
local orient = {}
local function RappelCorps(corps, nb)
    local ply = corps.ArkBkPly
    if not EnBukijutsu(ply) then return end
    local dc = ply:GetPos():DistToSqr(EyePos())
    if dc > D_TOUT * D_TOUT then return end
    LOIN = dc > D_DOIGTS * D_DOIGTS
    local I = IndexCorps(corps)
    local now = CurTime()
    local e = etats[ply]
    -- orientation : lacet constant du coup (corps entier) + haut du corps ramene vers la visee
    local O = orient[ply] or { v = 0, h = 0, t = now }
    orient[ply] = O
    local dt = Clamp(now - O.t, 0, 0.1)
    O.t = now
    local enCoup = e and now <= (e.range or e.fin)
    local cible = enCoup and (e.lacet or 0) or 0
    O.v = O.v + (cible - O.v) * Clamp(dt * 14, 0, 1)
    O.h = O.h + ((enCoup and 1 or 0) - O.h) * Clamp(dt * 10, 0, 1)
    local pp = PosOs(corps, I.pelvis)
    if pp and math.abs(O.v) > 0.3 then
        local px, py, c, s = pp.x, pp.y, cos(math.rad(O.v)), sin(math.rad(O.v))
        for i = 0, nb - 1 do
            local M = corps:GetBoneMatrix(i)
            if M then TournerZ(M, px, py, c, s) corps:SetBoneMatrix(i, M) end
        end
    end
    local s1, s4, ug, ud = PosOs(corps, I.spine1), PosOs(corps, I.spine4), PosOs(corps, I.bg), PosOs(corps, I.bd)
    if O.h > 0.02 and s1 and s4 and ug and ud then
        local av = (s4 - s1):Cross(ud - ug)
        local ecart = math.NormalizeAngle(math.deg(math.atan2(av.y, av.x)) - ply:EyeAngles().y)
        -- V6o-9 (relecture n° 13 sur bkm7s : au coup 2, la naginata fait tourner tout le corps (cmb01 : le bassin tourne de
        -- ~25 degres par image) ; quand le buste passe dos a la visee, l'ecart saute de +180 a -180 et la correction de +40 a -40
        -- degres : le corps tournait de ~80 degres en UNE image) : correction nulle quand le buste est dos a la visee (pleine
        -- jusqu'a 90 degres d'ecart, nulle a 150) : continue de part et d'autre de +-180
        local wDos = 1 - Lisse((math.abs(ecart) - 90) / 60)
        local a = -Clamp(ecart * ROT_HAUT, -ROT_MAX, ROT_MAX) * O.h * wDos
        if math.abs(a) > 0.3 then
            local px, py, c, s = s1.x, s1.y, cos(math.rad(a)), sin(math.rad(a))
            for _, i in ipairs(I.sous) do
                local M = corps:GetBoneMatrix(i)
                if M then TournerZ(M, px, py, c, s) corps:SetBoneMatrix(i, M) end
            end
        end
    end
    -- V6d : bras libre du finisher (voir LeverBras) ; poids lisse par bras (O.bras), jamais de saut
    local tient
    if e and e.vis and now <= (e.range or e.fin) then
        tient = (e.don and B.M1_DONNEES[e.don] and B.M1_DONNEES[e.don].main == "ValveBiped.Bip01_L_Hand") and "L" or "R"
    end
    O.bras = O.bras or { L = 0, R = 0 }
    local leves = {}
    local F = finis[ply]
    local wt = 0
    -- bkm6v : le geste du finisher part ~0,05 s avant l'heure du serveur (st.t0 recale) : la fenetre s'ouvre 0,12 s avant, en 0,05 s
    if F and now >= F.t0 - 0.12 and now <= F.fin then
        wt = Lisse((now - F.t0 + 0.12) / 0.05) * (1 - Lisse((now - (F.fin - 0.25)) / 0.25))
    elseif F and now > F.fin then
        finis[ply] = nil
    end
    -- V6p-11 (relecture n° 3 V6p : ~1 s apres le depart du gourdin, en garde, les deux bras sautaient 2 images vers la garde de
    -- Lee puis revenaient d'un coup) : a la fin de la fenetre du finisher « masse », le poids lisse 8/s (V6p-9) restait a ~0,36
    -- alors que la cible des bras (pose de garde de TenTen) n'etait plus donnee (LeverBras prenait CIBLES_BRAS = garde de Lee),
    -- puis le lissage repassait a 60/s a la fin de F. Maintenant, pendant 0,8 s apres la masse (hors nouveau coup), meme cible
    -- (la derniere pose de garde de TenTen) et meme lissage 8/s : les bras rejoignent l'anim de garde en douceur
    if F and F.deuxMains then O.masseT = now end
    local apresMasse = O.masseT and now - O.masseT < 0.8 and not (enCoup and not e.final)
    O.cibleM = O.cibleM or {}
    local t1, t4, g1, d1 = PosOs(corps, I.spine1), PosOs(corps, I.spine4), PosOs(corps, I.bg), PosOs(corps, I.bd)
    local av = (t1 and t4 and g1 and d1) and (t4 - t1):Cross(d1 - g1)
    if av then av.z = 0 end
    -- V6d (bkm6r) : main qui vient de lacher son arme (rangement du finisher, passage du gourdin de la main gauche a la droite) :
    -- elle reste en poing 0,35 s (sinon elle s'ouvrait 2-3 images entre la prise sur le manche et le poing du bras redresse)
    O.tenu = O.tenu or {}
    if tient then O.tenu[tient] = now end
    -- relecture bkm6u : bras libre qui pend aussi en fin de coup 4 (bras droit, main ouverte au genou) : pendant tous les coups
    O.wc = (O.wc or 0) + (((tient and 1) or 0) - (O.wc or 0)) * Clamp(dt * 12, 0, 1)
    local ciblesC = {}
    for _, c in ipairs(COTES) do
        local cible = 0
        -- V6p : finisher « masse » : la 2e main est SUR le manche tant que le gourdin est en main (jamais relevee vers la garde)
        local surManche = e and e.deuxMains and e.vis and now <= (e.range or e.fin)
        if c ~= tient and not surManche and av and av:LengthSqr() > 1e-4 then
            local pend = min(1, 1.6 * Pend(corps, I, c))
            cible = O.wc * pend
            if wt > 0.01 then
                local f = (now - F.t0) * 30 * (F.rate or 1)
                local w1 = PoidsFenetre(c, f)
                -- V6p-9 (relecture n° 2 V6p : au depart du gourdin de la masse, le bras gauche sautait en UNE image vers la pose
                -- de garde) : masse a deux mains : les DEUX bras ne vont vers leur pose de garde qu'apres le rangement (image 34),
                -- en rampe sur 8 images de l'anim (~0,23 s)
                if F.deuxMains then w1 = Lisse((f - 34) / 8) end
                local w2 = 0
                -- bkm6w : bras gauche en pose de GARDE pendant tout le finisher (buste penche : le poing « devant la poitrine »
                -- paraissait baisse au debut ; et plus d'aller-retour balancier -> garde)
                if c == "L" then ciblesC[c] = (T.BRAS_GARDE and T.BRAS_GARDE.L) or GARDE_L
                -- V6p : garde de TenTen (variante sh_ark_bukijutsu_toshi_garde.lua) : le bras droit libere au rangement va
                -- directement a SA pose dans cette garde (poing devant) ; sans variante : la garde de Lee (CIBLES_BRAS.R)
                elseif T.BRAS_GARDE then ciblesC[c] = T.BRAS_GARDE.R end
                cible = max(cible, wt * max(w1, w2, pend))
            end
        end
        if F and F.deuxMains and ciblesC[c] then O.cibleM[c] = ciblesC[c]                  -- V6p-11 : garde la cible de la masse
        elseif not ciblesC[c] and apresMasse and c ~= tient then ciblesC[c] = O.cibleM[c] end
        local x = O.bras[c]
        x = x + (cible - x) * Clamp(dt * ((c == tient) and 30 or (((F and F.deuxMains) or apresMasse) and 8 or 60)), 0, 1)       -- V6p-9 / 11 : masse : lisse 8/s
        O.bras[c] = x
        if x > 0.01 and av and av:LengthSqr() > 1e-4 then
            local a2 = av:GetNormalized()
            local cote = c == "L" and (g1 - d1) or (d1 - g1)
            cote.z = 0
            if cote:LengthSqr() > 1e-4 then
                cote:Normalize()
                LeverBras(corps, I, c, x, a2, cote, ciblesC[c])
                leves[c] = x
            end
        end
    end
    -- V6m : poignets a vitesse limitee pendant les coups (moulinet de la naginata : la main ne saute plus de 178 degres)
    if enCoup then
        for _, c in ipairs(COTES) do LimiterMain(corps, I, c, O, now) end
    else
        O.lm = nil
    end
    -- V6q (Toshi, 09/12 : « Met la massue de face tenue avec les 2 main quand tu frappe le sol ») : finisher « masse de face »
    -- (variante masse_face). Dans 2tenhola1 les mains tiennent une chaine ecartee : le gourdin etait tenu de travers. Ici :
    --   - prise = milieu des deux mains de l'anim ramene dans le plan de face du corps (aucun ecart lateral : devant elle) ;
    --   - manche = ligne pivot (un peu derriere et sous le milieu des epaules) -> prise, bras tendus ; incline vers l'arriere
    --     (jusqu'a FACE_ALPHA degres) quand les mains passent au-dessus des epaules : elan derriere la tete, puis coup vertical
    --     devant elle, tete du gourdin vers la cible et au sol (AuDessusDuSol) ;
    --   - main gauche (pommeau) sur la prise, main droite SUR le manche FACE_ECART u au-dessus, jointures dans l'axe ;
    --   - poids : entree 0,15 s depuis le coup 4, sortie sur 7 images de l'anim apres le depart du gourdin (image 34).
    -- MatriceArmeBrute lit e.face (direction, axe lateral, poids).
    local FF = finis[ply]
    if FF and FF.face and e and e.faceM and g1 and d1 then
        local fa = (now - FF.t0) * 30 * (FF.rate or 1)
        local rg = (T.MASSE and T.MASSE.rangement) or 34
        -- relecture n° 1 V6q (B1 : a l'entree depuis le coup 4, poids 0 -> 0,56 en une image : la 1re image du finisher cote client
        -- arrivait ~0,08 s apres l'heure du serveur) : entree comptee depuis la 1re image ou le finisher est vu ici, FACE_ENTREE s
        e.faceT0 = e.faceT0 or now
        local wF = Lisse((now - e.faceT0) / FACE_ENTREE) * (1 - Lisse((fa - rg) / 7))
        local pL, pR = PaumeI(corps, I, "L"), PaumeI(corps, I, "R")
        -- relecture n° 1 V6q (M2 : au sol, la massue pointait 16 a 23 degres a sa droite : le plan suivait les epaules, tournees par
        -- l'anim) : plan du coup = plan vertical de la VISEE (vers la cible)
        local ya = Angle(0, ply:EyeAngles().y, 0)
        local lat = ya:Right()
        -- bkq9 : a la 1re image du finisher le poids des mains vaut 0 et rien n'etait pose : la massue reprenait la pose de
        -- l'anim Storm 1 a 2 images (retombee) : la direction de la massue est posee DES la 1re image, seules les mains attendent
        if pL and pR then
            local avF = ya:Forward()
            local S = (g1 + d1) * 0.5 - avF * FACE_RECUL - Z * FACE_BAS
            local M = (pL + pR) * 0.5
            local G = M - lat * (M - S):Dot(lat)
            -- relecture n° 1 V6q (B2 : pendant la levee, mains et avant-bras passaient au ras du visage / dedans, massue qui tremblait) :
            -- a hauteur de la tete, la prise passe DEVANT le visage (au moins FACE_VISAGE u devant l'os de la tete, dans l'axe de visee)
            local mh = Os(corps, "ValveBiped.Bip01_Head1")
            if mh then
                local H = mh:GetTranslation()
                local dz = G.z - H.z
                local wb = (1 - Lisse((dz - 14) / 6)) * Lisse((dz + 18) / 6)          -- bkq7 : bande elargie vers le haut
                local fg = (G - H):Dot(avF)
                if wb > 0 and fg < FACE_VISAGE then G = G + avF * ((FACE_VISAGE - fg) * wb) end
            end
            -- bkq6 (relecture n° 1 V6q, B2 : massue qui « tremble » pendant la levee) : la direction pivot -> prise tournait d'un coup
            -- quand les mains passaient pres du buste. Maintenant l'angle du manche, dans le plan vertical de la visee, ne depend que
            -- de la HAUTEUR des mains par rapport aux epaules (monotone : il monte avec la levee, retombe avec la frappe) : mains
            -- basses = manche vers l'avant et le bas (tete vers la cible, au sol), mains aux epaules = devant, a l'horizontale,
            -- mains au-dessus de la tete = manche dresse, incline vers l'arriere (elan)
            local hz = (G.z - (g1.z + d1.z) * 0.5) / FACE_BRAS
            local thF = FaceAngle(hz)
            -- relecture n° 2 V6q (B1 : a l'entree, la massue encore levee a la fin du coup 4 retombait a l'horizontale en une image
            -- puis remontait : pose de depart de 2tenhola1, manche horizontal entre les mains) : 1re image = direction REELLE de la
            -- massue a la fin du coup 4 (angle dans le plan de la visee + ecart lateral, resorbe en FACE_ENTREE) ; pendant la
            -- levee l'angle ne redescend jamais ; la frappe commence quand les mains redescendent nettement apres le haut
            if not e.faceTh then
                local th0, l0 = thF, 0
                local dA = T._DirArme and T._DirArme[ply]
                if dA and now - dA.t < 0.25 then
                    -- bkq11 : massue presque de cote a la fin du coup 4 : l'angle et l'ecart lateral reproduisent EXACTEMENT la
                    -- direction dessinee (plus de valeur par defaut ni d'ecart borne, qui faisaient une secousse d'une image)
                    local fx, fz = dA.d:Dot(avF), dA.d.z
                    if fx * fx + fz * fz > 1e-4 then th0 = math.deg(math.atan2(fz, fx)) end
                    l0 = Clamp(dA.d:Dot(lat), -0.999, 0.999)
                end
                e.faceTh, e.faceLat0, e.faceHzMax, e.faceMontee = th0, l0, hz, true
            end
            e.faceHzMax = max(e.faceHzMax, hz)
            if e.faceMontee and e.faceHzMax > 0.5 and hz < e.faceHzMax - 0.2 then e.faceMontee = false end
            local cible = e.faceMontee and max(min(e.faceTh, 135), thF) or thF          -- bkq11 : jamais plus de 135 (derriere)
            local th = e.faceTh
            if e.face and now - e.face.t < 0.1 and now > e.face.t then th = th + (cible - th) * Clamp((now - e.face.t) * 45, 0, 1) end
            e.faceTh = th
            local h = hz
            local D = avF * math.cos(math.rad(th)) + Z * math.sin(math.rad(th))
            local wIn = Lisse((now - e.faceT0) / FACE_ENTREE)
            local l = (e.faceLat0 or 0) * (1 - wIn)
            if l ~= 0 then D = D * math.sqrt(max(0, 1 - l * l)) + lat * l end
            if wF > 0.001 then
                MainSurManche(corps, I, "L", G, D, wF, true)
                local P1 = PaumeI(corps, I, "L")
                MainSurManche(corps, I, "R", (P1 or G) + D * FACE_ECART, D, wF, true)
            end
            do
                e.face = { D = D, lat = lat, w = wF, wd = 1 - Lisse((fa - rg) / 7), t = now }      -- V6q-7 : wd = poids du gourdin
            end
        end
    end
    -- doigts : main qui tient l'arme (toujours), autre main si elle est sur le manche
    local fermees = {}
    local cibleDeux, Tm, dm, mancheD, autreD = 0, nil, nil, nil, nil
    if e and e.vis and e.manche0 and now <= (e.range or e.fin) then
        local tenir = (e.don and B.M1_DONNEES[e.don] and B.M1_DONNEES[e.don].main == "ValveBiped.Bip01_L_Hand") and "L" or "R"
        -- V6b : manche recalcule sur les os de CETTE image (celui du dernier dessin avait une image de retard : dans un geste
        -- rapide le sens de fermeture s'inversait et la main paraissait ouverte, bkm6e)
        local a0, a1 = e.manche0, e.manche1
        local A = ARMES[e.arme]
        local ok, mA = pcall(MatriceArme, ply, e, A, now)
        if ok and mA and A then
            a0, a1 = mA * Vector(A.axe == "x" and -12 or 0, 0, A.axe == "x" and 0 or -10), mA * A.pointe
        end
        if e.tVol or e.tPop then FermerPoing(corps, I, tenir, 1)    -- l'arme vole encore vers la main (V6p : ou va apparaitre) : poing qui l'attend (bkm6t)
        else
            FermerMain(corps, I[tenir], a0, a1, true)
            if MainOuverte(corps, I, tenir) then FermerPoing(corps, I, tenir, 1) end
        end
        fermees[tenir] = true
        local autre = tenir == "L" and "R" or "L"
        -- bkm6v (relecture bkm6u) : la 2e main n'est plus « fermee sur le manche » par l'angle relatif (au coup 4 le manche du gourdin,
        -- plus court que le kon de Storm, s'arrete avant elle : les doigts se pliaient a l'envers, main ouverte a plat) : elle prend
        -- le POING absolu (boucle ci-dessous, poids O.wc)
        -- V6m (« fais gaffe au placement des mains » : 2e main posee sur les armes tenues a deux mains) : quand l'anim Storm met
        -- la 2e main sur le kon (coups 3 et 4, a moins de ~5 u de son axe), elle est amenee SUR LE MANCHE du gourdin, juste
        -- au-dessus de la 1re (3,8 a 10,2 u de la prise ; la tete cloutee commence a 12 u), et ses doigts se ferment dessus
        -- V6p : finisher « masse » (gourdin a DEUX mains, e.deuxMains) : la 2e main reste sur le manche, jusqu'a 10,5 u de la prise
        if ok and mA and A and A.manche and (not e.final or e.deuxMains) and not e.tVol and not e.tPop then
            dm = mA:GetUp()
            dm:Normalize()
            local gM = mA * PriseLocale(A)
            local P2 = PaumeI(corps, I, autre)
            if P2 then
                local rel = P2 - gM
                local axial = rel:Dot(dm)
                local radial = (rel - dm * axial):Length()
                -- bkm7g : seulement si elle est AU-DESSUS de la 1re main sur l'axe (a -36 u, derriere le pommeau, poids 0,1 parasite) ;
                -- au plus 8 u de la prise (a 10,2 u elle touchait la tete cloutee, gros plan du coup 4)
                cibleDeux = (axial > 0 and axial < 45) and (1 - Lisse((radial - 3.5) / 3)) or 0
                -- V6p : masse : la 2e main est SUR l'axe par construction (donnees_m1_masse.lua) ; tenue tant que le gourdin est en main
                -- bkm8f (m6_5 +2,55 : 2e main ouverte a cote du manche a l'impact : le manche, tenu hors du sol, passait sous elle) :
                -- toujours sur le manche, au-dessus de la 1re main (3,8 a 10,5 u), doigts fermes
                if e.deuxMains then cibleDeux = 1 end
                Tm = gM + dm * Clamp(axial, 3.8, e.faceM and 7.5 or (e.deuxMains and 10.5 or 8.0))       -- V6q : de face, mains plus proches
                mancheD, autreD = { a0, a1 }, autre
            end
        end
    end
    -- V6m : 2e main sur le manche, poids lisse (20/s) ; quand le coup change (gourdin -> finisher), elle quitte le manche en
    -- douceur depuis la derniere cible (jamais de saut du bras)
    -- bkq6 (relecture n° 1 V6q, B1 : entre la fin du coup 4 et le debut du finisher, la 2e main lachait le gourdin ~0,07 s puis
    -- revenait) : gourdin toujours en main (meme arme, visible) : la 2e main le lache lentement (5/s), sinon 30/s
    local lent = cibleDeux < (O.deux or 0) and e and ((e.vis and e.arme == "bok" and not e.tVol and not e.tPop)
        or (e.faceM and now - (e.faceT0 or now) < 0.3))          -- bkq9 : entree du finisher de face : la 2e main ne lache pas
    O.deux = (O.deux or 0) + (cibleDeux - (O.deux or 0)) * Clamp(dt * (lent and 1.5 or 30), 0, 1)       -- bkq7 : 5 -> 1,5/s
    if Tm then O.deuxT, O.deuxD, O.deuxC = Tm, dm, autreD end
    if O.deux > 0.01 and O.deuxT and O.deuxC then
        MainSurManche(corps, I, O.deuxC, O.deuxT, O.deuxD, O.deux)
        if O.deux > 0.5 and Tm and mancheD then
            FermerMain(corps, I[autreD], mancheD[1], mancheD[2], true)
            if MainOuverte(corps, I, autreD) then FermerPoing(corps, I, autreD, 1) end
            fermees[autreD] = true
        end
    elseif O.deux <= 0.01 then
        O.deuxT = nil
    end
    -- V6p-7 (relecture n° 1 V6p, bloquant 2 : apres le combo, poings fermes ~0,5 s en garde n° 5 puis mains grandes ouvertes en
    -- UNE image) : garde aux MAINS OUVERTES du jeu (T.GARDE_POINGS faux) et plus aucune arme en main : les poings du finisher se
    -- rouvrent en douceur (poids O.wc, lisse 12/s), sans poing force par le bras redresse ni par le filet de securite
    local mainsLibres = not tient and T.BRAS_GARDE ~= nil and not T.GARDE_POINGS
    for _, c in ipairs(COTES) do
        local w = leves[c] or 0
        if O.tenu[c] and c ~= tient and now - O.tenu[c] < 0.35 then w = 1 end
        -- relecture bkm6t : main libre pendant tout le finisher (bras arriere tendu de l'estoc) : poing ferme, plus de main molle
        if c ~= tient then w = max(w, wt, O.wc) end
        if mainsLibres then
            O.lib = O.lib or {}
            local x = O.lib[c] or w
            x = x + (0 - x) * Clamp(dt * 6, 0, 1)
            O.lib[c] = x
            w = x
        elseif O.lib then
            O.lib[c] = nil
        end
        if w > 0.01 and not fermees[c] then FermerPoing(corps, I, c, w) end
    end
    -- V6p : garde de TenTen (variante sh_ark_bukijutsu_toshi_garde.lua, T.GARDE_POINGS) : POINGS FERMES en garde (les mains de
    -- Storm, reciblees, restent a demi ouvertes) ; poids lisse (10/s) : 1 a l'arret et entre deux combos, 0 pendant les coups
    -- (les mains y suivent les regles ci-dessus). Sans variante (garde de Lee, V6o) : rien ne change.
    O.pg = (O.pg or 0) + (((T.GARDE_POINGS and not enCoup) and 1 or 0) - (O.pg or 0)) * Clamp(dt * 10, 0, 1)
    if O.pg > 0.01 then
        for _, c in ipairs(COTES) do
            if not fermees[c] then FermerPoing(corps, I, c, O.pg) end
        end
    end
    -- bkm6x : filet de securite pendant les coups (main qui tient l'arme ou l'autre) : une main encore ouverte prend le poing
    for _, c in ipairs(COTES) do
        local o, v = MainOuverte(corps, I, c)
        local v2 = v
        if o and not mainsLibres and (c == tient or O.wc > 0.5 or leves[c]) then
            FermerPoing(corps, I, c, 1)
        end
    end
    -- poignets, poignet limite
end
function T._Attacher(ply)
    local p = ply.Ark_Toshi_Proxy
    local c = p and p.corps
    if not IsValid(c) or c.ArkBkRappel then return end
    c.ArkBkRappel = true
    c.ArkBkPly = ply
    c:AddCallback("BuildBonePositions", RappelCorps)
end
hook.Remove("Think", "ArkBukijutsuToshiOs")                  -- (fichier recharge : un seul Think)

-- ── maillages prepares a l'entree en jeu : un modele par image, puis le hook disparait ─────────────────────────────────────
do
    local L, k = { MDL_SCR }, 0
    for _, A in pairs(ARMES) do L[#L + 1] = A.mdl end
    table.sort(L)
    local function Etape()
        k = k + 1
        if L[k] then
            util.PrecacheModel(L[k])
            Maillages(L[k])
        else hook.Remove("Think", "ArkBukijutsuToshiPreparer") end
    end
    local function Partir() hook.Add("Think", "ArkBukijutsuToshiPreparer", Etape) end
    hook.Add("InitPostEntity", "ArkBukijutsuToshiPreparer", function() timer.Simple(1.5, Partir) end)
    if IsValid(LocalPlayer()) then Partir() end
end

hook.Add("EntityRemoved", "ArkBukijutsuToshi", function(ent) if T._DirArme then T._DirArme[ent] = nil end etats[ent] = nil flashs[ent] = nil RC[ent] = nil orient[ent] = nil ecarts[ent] = nil ranges[ent] = nil finis[ent] = nil end)


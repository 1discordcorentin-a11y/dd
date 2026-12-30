-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_vol_apparence.lua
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

-- VOL D'APPARENCE, ce qu'on voit (refonte du 10/12/2026) :
--   1. la sortie par la touche de recharge de chakra ;
--   2. le visage vole (la vraie face de la cible, coupee de sa tete) et la fumee, pour tous ceux qui sont la ;
--   3. la camera courte, pour le lanceur seul.
-- Rien ne tourne hors d'un effet : les crochets de rendu naissent avec lui et meurent avec lui.
if not CLIENT then return end

ARK_VOLAPP = ARK_VOLAPP or {}
local V = ARK_VOLAPP

-- ═══ 1. LA SORTIE ═════════════════════════════════════════════════════════════
--
-- Le serveur surveille deja la vraie recharge, mais celle-ci n'existe qu'en
-- mode combat, arme rengainee. Or un infiltre passe justement son temps
-- rengaine : dans cet etat il aurait appuye sur la touche sans que rien ne se
-- passe. On signale donc l'INTENTION : la touche est lue ici, quel que soit le
-- mode, et le serveur decide.
--
-- Envoi sur le FRONT (appui) et seulement si l'on est deguise : aucun trafic
-- pour les joueurs normaux.

local wasDown = false

hook.Add("Think", "ARK_VolApparence_ChargeKeyExit", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    if not lp:GetNWBool("Ark_VolApparence_Active", false) then
        wasDown = false
        return
    end

    -- Ni chat ni menu ouvert : la touche y sert a taper du texte.
    if vgui.CursorVisible() or gui.IsGameUIVisible() then
        wasDown = false
        return
    end

    local key = Ark_GetKeyCodeForAction and Ark_GetKeyCodeForAction("chakra_charge") or KEY_R
    local down = input.IsButtonDown(key)

    if down and not wasDown then
        net.Start("ARK_VolApparence_Cancel")
        net.SendToServer()
    end

    wasDown = down
end)

-- ═══ 2. LE VISAGE ET LA FUMEE ═════════════════════════════════════════════════

local SON_TISSU  = "slayn/arkaia/arkaia_kuchi/katsuyu/s_swing_cloth_vs.wav"
local SON_VENT   = "ark_sound/uchiha/arkaia_whoosh_01.wav"      -- monte pendant 1 s : lance avant le changement
local SON_FUMEE  = "slayn/arkaia/arkaia_karatachi/smoke_2.wav"
util.PrecacheSound(SON_TISSU)
util.PrecacheSound(SON_VENT)
util.PrecacheSound(SON_FUMEE)

local OS_TETE, OS_MAIN = "ValveBiped.Bip01_Head1", "ValveBiped.Bip01_R_Hand"

-- La face dans le repere de l'os de la tete (releve dans head_01.mdl : X vers le haut du crane, Y vers la nuque).
local FACE_X, FACE_Y = 3.70, -2.60                    -- centre du visage
local AVANT_X, AVANT_Y = 0.172, -0.985                -- devant lui
local HAUT_X, HAUT_Y = 0.985, 0.172                   -- au-dessus de lui
-- Le visage vole est un MASQUE : la face seule, sans cheveux ni bandeau. Ses bords se fondent (front, tempes, machoire) :
-- il est dessine en couches, chacune coupee un peu plus en avant et un peu plus bas (unites depuis le centre de la face).
local COUCHES     = { -2.5, -2.2, -1.9, -1.6, -1.3, -1.0 }
local COUCHES_HAUT = { 3.2, 2.95, 2.7, 2.45, 2.2, 1.95 }                  -- les sourcils sont a 1,3
-- Centre de la face dans le modele de tete au repos, si l'os n'est pas lisible.
local REPOS = Vector(3.61, 0, 67.32)

local SPRITES, TEINTE = {}, {}
do
    -- moyenne de chaque image de fumee : elles tirent sur le bleu, chacune a sa facon ; la teinte les ramene au gris
    local M = {
        { .719, .724, .755 }, { .791, .799, .839 }, { .736, .743, .783 }, { .787, .794, .848 },
        { .823, .829, .877 }, { .752, .757, .800 }, { .812, .863, .904 }, { .781, .835, .881 },
        { .863, .906, .947 }, { .895, .933, .962 }, { .823, .864, .926 }, { .804, .868, .895 },
        { .769, .831, .863 }, { .733, .797, .838 }, { .775, .837, .872 }, { .716, .764, .801 },
    }
    for i, m in ipairs(M) do
        SPRITES[i] = Material(string.format("particle/smokesprites_%04d", i))
        local bas = math.min(m[1], m[2], m[3])
        TEINTE[i] = { bas / m[1], bas / m[2] * 0.985, bas / m[3] * 0.955 }      -- gris, a peine chaud
    end
end

local EFFETS = {}
V.Effets = EFFETS

local COL = Color(255, 255, 255)                      -- couleur et vecteurs de travail, reutilises a chaque image
local vP, vC, vD = Vector(), Vector(), Vector()
local vVers, vOeil = Vector(), Vector()               -- vers l'oeil (oriente les sprites), et l'oeil
local vTete, vMain, vFace, vAvant = Vector(), Vector(), Vector(), Vector()
local aFace, aPose = Angle(), Angle()

local function lisse(a, b, x)
    local t = (x - a) / (b - a)
    if t <= 0 then return 0 elseif t >= 1 then return 1 end
    return t * t * (3 - 2 * t)
end

-- Une bouffee tout contre l'oeil deviendrait un voile plein ecran pour qui se tient a cote : elle s'efface de pres.
local function Proche(p)
    local d = p:Distance(vOeil)
    return d >= 32 and 1 or math.max(0, (d - 10) / 22)
end

-- Centre, avant et haut de la face d'apres la matrice de l'os. Par les ANGLES de la matrice : ses colonnes portent
-- l'echelle du joueur, les axes tires des angles sont toujours unitaires (Right = -Y).
local function FaceDeLOs(m, ech, centre, avant, haut)
    local a = m:GetAngles()
    local x, y = a:Forward(), a:Right()
    y:Mul(-1)
    centre:Set(m:GetTranslation())
    vD:Set(x) vD:Mul(FACE_X * ech) centre:Add(vD)
    vD:Set(y) vD:Mul(FACE_Y * ech) centre:Add(vD)
    avant:Set(x) avant:Mul(AVANT_X)
    vD:Set(y) vD:Mul(AVANT_Y) avant:Add(vD)
    haut:Set(x) haut:Mul(HAUT_X)
    vD:Set(y) vD:Mul(HAUT_Y) haut:Add(vD)
end

-- ── Le visage vole ───────────────────────────────────────────────────────────
local VIDE = "!ArkVolApparence_Vide"
CreateMaterial("ArkVolApparence_Vide", "UnlitGeneric", {
    ["$basetexture"] = "vgui/white", ["$translucent"] = "1", ["$vertexalpha"] = "1", ["$alpha"] = "0",
})

-- cheveux (5), tissu (6) et plaque (7) du bandeau : effaces. Relu a chaque image, la teinte des cheveux se pose en retard.
local function Degarnir(h)
    for i = 5, 7 do
        if h:GetSubMaterial(i) ~= VIDE then h:SetSubMaterial(i, VIDE) end
    end
end

-- d = { tete, flex, peau, sm } : la vraie face de la cible (traits, yeux, sourcils, cicatrices), jamais dessinee par le moteur.
local function CreerVisage(d)
    if not istable(d) or not isstring(d.tete) or d.tete == "" then return nil end
    local h = ClientsideModel(d.tete, RENDERGROUP_OTHER)
    if IsValid(h) then h:SetFlexScale(ARK_TETE_ECHELLE_FLEX or 1.08) end -- yeux : trait et cils (rendu visuel 21/12)
    if not IsValid(h) then return nil end
    h:SetNoDraw(true)
    h:DrawShadow(false)
    local peau = d.peau
    if istable(peau) then peau = Vector(tonumber(peau[1]) or 1, tonumber(peau[2]) or 1, tonumber(peau[3]) or 1) end
    if ARK_HabillerTete then
        ARK_HabillerTete(h, nil, { subMats = d.sm, skin = peau, flexes = d.flex })
    end
    for i = 0, h:GetNumBodyGroups() - 1 do
        if string.find(string.lower(h:GetBodygroupName(i) or ""), "headgear", 1, true) then
            h:SetBodygroup(i, ARK_HAIR_BG_CHAUVE or 1)
            break
        end
    end
    Degarnir(h)
    -- ou est sa face, modele pose a l'origine ? (au repos elle ne bouge plus : lu une fois)
    h:SetPos(vector_origin)
    h:SetAngles(angle_zero)
    h:SetupBones()
    h.ArkVol_Centre, h.ArkVol_Lacet = Vector(REPOS), 0
    local os = h:LookupBone(OS_TETE)
    local m = os and h:GetBoneMatrix(os)
    if m then
        FaceDeLOs(m, 1, vC, vAvant, vP)
        if vC.z > 40 and vC.z < 90 then
            h.ArkVol_Centre:Set(vC)
            h.ArkVol_Lacet = math.deg(math.atan2(vAvant.y, vAvant.x))
        end
    end
    return h
end

-- La fumee est dessinee sans eclairage : elle prend la clarte du lieu, relevee une fois, sinon elle brille la nuit.
local DIRS = { Vector(1, 0, 0), Vector(-1, 0, 0), Vector(0, 1, 0), Vector(0, -1, 0), Vector(0, 0, 1), Vector(0, 0, -1) }
local function Eclairer(e, pos)
    local somme = 0
    for _, n in ipairs(DIRS) do
        local c = render.ComputeLighting(pos, n) + render.ComputeDynamicLighting(pos, n)
        somme = somme + (math.Clamp(c.x, 0.05, 1.2) + math.Clamp(c.y, 0.05, 1.2) + math.Clamp(c.z, 0.05, 1.2)) / 3
    end
    e.clarte = math.Clamp(0.22 + somme / 6 * 1.5, 0.22, 1)
end

local function DessinerVisage(e, pos, ang, echelle, alpha)
    local h = e.visage
    if not IsValid(h) or alpha <= 0.01 or echelle <= 0.02 then return end
    aPose.p, aPose.y, aPose.r = ang.p, ang.y - h.ArkVol_Lacet, ang.r
    vP:Set(h.ArkVol_Centre)
    vP:Mul(echelle)
    vP:Rotate(aPose)
    vC:Set(pos)
    vC:Sub(vP)
    h:SetModelScale(echelle, 0)
    h:SetPos(vC)
    h:SetAngles(aPose)
    h:SetupBones()

    Degarnir(h)

    local avant, bas = ang:Forward(), ang:Up()
    bas:Mul(-1)
    local plan, planBas = avant:Dot(pos), bas:Dot(pos)
    local ancien = render.EnableClipping(true)
    -- Eclaire par le moteur, comme les vrais visages (le soleil tourne autour d'une face dessinee au trait) : un releve
    -- direction par direction la rend grise des qu'elle tourne le dos au soleil. Pris a sa hauteur, pas a ses pieds.
    render.SetLightingOrigin(pos)
    -- Profondeur d'abord, couleur ensuite : translucide d'un coup, on verrait les dents et l'interieur du crane a travers.
    render.PushCustomClipPlane(avant, plan + COUCHES[1] * echelle)
    render.PushCustomClipPlane(bas, planBas - COUCHES_HAUT[1] * echelle)
    render.OverrideColorWriteEnable(true, false)
    h:DrawModel()
    render.OverrideColorWriteEnable(false, false)
    render.PopCustomClipPlane()
    render.PopCustomClipPlane()
    -- au coeur toutes les couches se cumulent et donnent `alpha` ; au bord, une seule
    render.SetBlend(1 - (1 - alpha) ^ (1 / #COUCHES))
    for i = 1, #COUCHES do
        render.PushCustomClipPlane(avant, plan + COUCHES[i] * echelle)
        render.PushCustomClipPlane(bas, planBas - COUCHES_HAUT[i] * echelle)
        h:DrawModel()
        render.PopCustomClipPlane()
        render.PopCustomClipPlane()
    end
    render.SetBlend(1)
    render.EnableClipping(ancien)
end

-- La fumee qui tient lieu de bord au masque : un anneau de petites volutes qui tourne lentement autour de la face.
local BORD = 13
local function DessinerBord(e, pos, ang, echelle, alpha, age)
    if alpha <= 0.01 then return end
    local droite, haut, avant = ang:Right(), ang:Up(), ang:Forward()
    for i = 1, BORD do
        local a = (i + 0.35 * math.sin(i * 2.4)) / BORD * 6.2832 + age * 0.5
        local r = 1 + 0.10 * math.sin(age * 2.6 + i * 1.9)
        vP:Set(pos)
        vD:Set(droite) vD:Mul(math.cos(a) * 3.7 * r * echelle) vP:Add(vD)
        local s = math.sin(a)
        vD:Set(haut) vD:Mul((s * (s > 0 and 3.6 or 4.9) * r) * echelle) vP:Add(vD)
        vD:Set(avant) vD:Mul((s > 0.4 and 0.6 or -1.2) * echelle) vP:Add(vD)          -- au front elle passe devant la coupe
        local m = i % 16 + 1
        local c, l = TEINTE[m], 0.95 * e.clarte * 255
        COL.r, COL.g, COL.b, COL.a = l * c[1], l * c[2], l * c[3], 255 * 0.5 * alpha * Proche(vP)
        local t = (4.2 + 1.2 * math.sin(i * 3.7)) * echelle
        render.SetMaterial(SPRITES[m])
        render.DrawQuadEasy(vP, vVers, t, t, COL, i * 67 + age * (i % 2 == 0 and 40 or -40))
    end
end

-- Face et paume du joueur a cette image. Corps cache ou pas encore pose : un point plausible.
local function LireTete(p, centre, ang)
    local os = p:LookupBone(OS_TETE)
    local m = os and p:GetBoneMatrix(os)
    if not m then
        centre:Set(p:EyePos())
        ang.p, ang.y, ang.r = 0, p:EyeAngles().y, 0
        return
    end
    FaceDeLOs(m, p:GetModelScale(), centre, vAvant, vP)
    ang:Set(vAvant:AngleEx(vP))
end

local function LirePaume(p, sortie)
    local os = p:LookupBone(OS_MAIN)
    local m = os and p:GetBoneMatrix(os)
    if not m then
        sortie:Set(p:WorldSpaceCenter())
        return
    end
    sortie:Set(m:GetAngles():Forward())                -- X de l'os : vers les doigts
    sortie:Mul(3.4 * p:GetModelScale())
    sortie:Add(m:GetTranslation())
end

-- ── La fumee ─────────────────────────────────────────────────────────────────
-- Chaque bouffee : place autour du corps (a, r, h), taille, rotation, naissance. Toute sa vie se calcule avec l'age de
-- l'effet : aucun etat a tenir. Cinq amas : coiffure, tete, buste, jambes, pieds.
local AMAS = {
    { h = 75, dh = 6,  r = 12, n = 10, t = 32 },
    { h = 60, dh = 7,  r = 15, n = 14, t = 34 },
    { h = 42, dh = 9,  r = 17, n = 16, t = 36 },
    { h = 19, dh = 10, r = 16, n = 15, t = 38 },
    { h = 5,  dh = 3,  r = 19, n = 12, t = 27 },
}

local function CreerFumee(debut, montee, depart, retombee, dense)
    local f = { debut = debut, depart = depart, retombee = retombee, dense = dense }
    for _, g in ipairs(AMAS) do
        for i = 1, g.n do
            local h = g.h + math.Rand(-g.dh, g.dh)
            -- `devant` : toujours entre le corps et celui qui regarde, c'est elle qui cache le changement. A l'ouverture
            -- elle est chassee d'un coup ; des autres, quelques volutes filent loin sur les cotes et le bas traine.
            local bas, devant = h < 22, (i * 0.618) % 1 < 0.72           -- reparties tout autour, sans trou
            local volute = not devant and math.random() < 0.8
            f[#f + 1] = {
                a = (i + math.Rand(-0.3, 0.3)) / g.n * 6.2832, r = g.r * math.sqrt(math.Rand(0.05, 1)), h = h,
                t = g.t * math.Rand(0.9, 1.15), rot = math.Rand(0, 360), vr = math.Rand(-26, 26), m = math.random(1, 16),
                lum = math.Clamp(0.70 + 0.28 * (h / 70) + math.Rand(-0.05, 0.05), 0.66, 1),
                ne = debut + montee * (h / 70) + math.Rand(0, 0.07),      -- elle monte des pieds vers la tete
                fuite = volute and math.Rand(1.5, 2) or math.Rand(0.8, 1.3), bas = bas, devant = devant,
                vie = (devant and math.Rand(0.2, 0.34)) or (bas and math.Rand(0.7, 1.1)) or math.Rand(0.6, 1),
            }
        end
    end
    return f
end

-- passe : -1 = les bouffees derriere le corps (dessinees avant le visage), 1 = devant
local DEVANT = 27                                      -- bras, coiffure et genou leve compris
local function DessinerFumee(e, f, base, ech, age, passe, force)
    if age < f.debut then return end
    local fuite = math.max(0, age - f.depart)
    for i = 1, #f do
        local s = f[i]
        local ne = age - s.ne
        local k = fuite / (f.retombee * s.vie)
        if ne > 0 and k < 1 then
            local sortie = 1 - (1 - k) * (1 - k)                          -- chassee d'un coup, puis elle traine
            local r = (s.r + sortie * (s.bas and 46 or 34) * s.fuite) * ech
            local dx, dy = math.cos(s.a + age * 0.35) * r, math.sin(s.a + age * 0.35) * r
            local vers = dx * vVers.x + dy * vVers.y                      -- de combien elle est devant l'axe du corps
            if (s.devant or vers >= 0) == (passe > 0) then
                vP.x, vP.y = base.x + dx, base.y + dy
                vP.z = base.z + (s.h * lisse(-0.05, 0.22, ne) + (s.bas and -s.h * 0.45 or 9) * sortie) * ech
                local loin = 1
                if s.devant then
                    -- avancee sur SA ligne vers l'oeil, et reduite d'autant : meme place a l'ecran, mais devant les bras
                    vD:Set(vOeil)
                    vD:Sub(vP)
                    local part = math.Clamp((DEVANT * ech - vers) / math.max(1, vD:Length()), 0, 0.6)
                    vD:Mul(part)
                    vP:Add(vD)
                    loin = 1 - part
                end
                local a = f.dense * lisse(0, 0.16, ne) * (1 - k) * (1 - k * 0.35) * force * Proche(vP)
                if a > 0.01 then
                    local t = s.t * ech * loin * (0.45 + 0.55 * lisse(0, 0.25, ne) + 0.55 * sortie)
                    local c, l = TEINTE[s.m], s.lum * e.clarte * 255
                    COL.r, COL.g, COL.b, COL.a = l * c[1], l * c[2], l * c[3], 255 * a
                    render.SetMaterial(SPRITES[s.m])
                    render.DrawQuadEasy(vP, vVers, t, t, COL, s.rot + s.vr * age)
                end
            end
        end
    end
end

-- filets laisses par le visage qui voyage : poses a intervalle regulier sur son chemin (pas une image sur l'autre, la
-- trainee serait trouee a bas FPS), ils se defont sur place
local function Filet(e, pos, taille, age)
    local l = e.filets
    if not l then
        e.filets, e.dernierFilet = {}, Vector(pos)
        return
    end
    local pas = taille * 0.3
    local d = pos:Distance(e.dernierFilet)
    while d >= pas and #l < 18 do
        e.dernierFilet = LerpVector(pas / d, e.dernierFilet, pos)
        d = d - pas
        l[#l + 1] = {
            p = e.dernierFilet + VectorRand() * taille * 0.1, t = taille * math.Rand(0.8, 1.2), ne = age, rot = math.Rand(0, 360),
            m = math.random(1, 16), vie = math.Rand(0.4, 0.65), v = math.Rand(3, 8),
        }
    end
end

local function DessinerFilets(e, age, force)
    local l = e.filets
    if not l then return end
    for i = 1, #l do
        local s = l[i]
        local k = (age - s.ne) / s.vie
        if k > 0 and k < 1 then
            vP:Set(s.p)
            vP.z = vP.z + s.v * k
            local t = s.t * (0.7 + k)
            local c, lum = TEINTE[s.m], 0.95 * e.clarte * 255
            COL.r, COL.g, COL.b = lum * c[1], lum * c[2], lum * c[3]
            COL.a = 255 * 0.4 * lisse(0, 0.2, k) * (1 - k) * force * Proche(vP)
            render.SetMaterial(SPRITES[s.m])
            render.DrawQuadEasy(vP, vVers, t, t, COL, s.rot + 30 * k)
        end
    end
end

-- ── Les trois effets ─────────────────────────────────────────────────────────
local function Sonner(e, cle, quand, age, son, pos, niveau, hauteur, volume)
    if age < quand or e[cle] then return end
    e[cle] = true
    if age < quand + 0.25 then sound.Play(son, pos, niveau, hauteur, volume) end
end

local DESSIN = {}

-- La prise : le visage de la cible se decolle, traverse jusqu'a la paume et s'y referme.
DESSIN[V.FX_PRISE] = function(e, age, force)
    local T = V.PRISE
    if not IsValid(e.cible) then return end
    LireTete(e.cible, vTete, aFace)
    LirePaume(e.ply, vMain)
    Sonner(e, "s1", T.contact, age, SON_TISSU, vTete, 68, 82, 0.7)
    Sonner(e, "s2", T.contact, age, SON_VENT, vTete, 66, 175, 0.32)

    local k = lisse(T.contact, T.stocke, age)
    local taille = e.cible:GetModelScale()
    local ech = taille * (1 - 0.16 * lisse(T.contact + 0.05, T.arrache, age)) * (1 - 0.82 * lisse(T.arrache + 0.04, T.stocke, age))
    vFace:Set(vMain)
    vFace:Sub(vTete)
    vFace:Mul(k)
    vFace:Add(vTete)
    -- il passe au-dessus de l'epaule droite du lanceur : sa camera est dans son dos, tout droit il ne le verrait pas
    local arc = math.sin(k * math.pi)
    local cote = math.rad(e.ply:GetRenderAngles().y - 90)
    vFace.x = vFace.x + math.cos(cote) * 13 * arc
    vFace.y = vFace.y + math.sin(cote) * 13 * arc
    vFace.z = vFace.z + 9 * arc
    -- il se detache de la peau avant de partir : jamais confondu avec le vrai visage
    vAvant:Set(aFace:Forward())
    vAvant:Mul(1.6 * lisse(T.contact, T.contact + 0.08, age) * (1 - k))
    vFace:Add(vAvant)
    aFace.r = aFace.r + 14 * k
    local a = 0.95 * lisse(T.contact, T.contact + 0.10, age) * (1 - lisse(T.stocke - 0.06, T.stocke + 0.02, age)) * force
    if age < T.stocke then Filet(e, vFace, 9 * taille, age) end
    DessinerFilets(e, age, force)
    DessinerVisage(e, vFace, aFace, ech, a)
    DessinerBord(e, vFace, aFace, ech, a, age)
end

-- La transformation : il fait apparaitre le visage dans sa main, le pose sur le sien, la fumee monte, le corps change
-- dessous, les mains s'ouvrent et la chassent.
DESSIN[V.FX_TRANSFO] = function(e, age, force)
    local T, p = V.TRANSFO, e.ply
    local base, taille = p:GetPos(), p:GetModelScale()
    Sonner(e, "s1", T.visage, age, SON_TISSU, base, 66, 120, 0.4)
    Sonner(e, "s2", T.change - 0.95, age, SON_VENT, base, 72, 100, 0.55)
    Sonner(e, "s3", T.change - 0.10, age, SON_FUMEE, base, 74, 96, 0.6)
    Sonner(e, "s4", T.decouvre, age, SON_TISSU, base, 70, 70, 0.8)

    DessinerFumee(e, e.fumee, base, taille, age, -1, force)
    if age > T.visage and age < T.couvert + 0.05 then
        LireTete(p, vTete, aFace)
        LirePaume(p, vMain)
        vMain.z = vMain.z + 4.8 * taille
        local pose = lisse(T.couvert - 0.46, T.couvert - 0.14, age)        -- de la paume a son propre visage
        vFace:Set(vTete)
        vFace:Sub(vMain)
        vFace:Mul(pose)
        vFace:Add(vMain)
        vAvant:Set(aFace:Forward())
        vAvant:Mul(1.2 * taille * pose)                                     -- pose SUR la peau, pas dedans
        vFace:Add(vAvant)
        vFace.z = vFace.z + math.sin(age * 3.1) * 0.5 * (1 - pose)
        local y = p:GetRenderAngles().y
        aFace.p = Lerp(pose, 10, aFace.p)
        aFace.y = y + math.AngleDifference(aFace.y, y) * pose - 26 * (1 - pose)      -- tourne vers la camera
        aFace.r = aFace.r * pose
        local ne = lisse(T.visage, T.visage + 0.28, age)
        local ech = taille * Lerp(pose, 0.62 * (0.35 + 0.65 * ne), 1.02)
        if ne < 1 or (pose > 0.02 and pose < 0.98) then Filet(e, vFace, 8 * taille, age) end
        -- plein jusqu'a ce qu'il soit en place (sinon quatre yeux), il ne s'efface que sous les paumes
        local fondu = 1 - lisse(T.couvert - 0.09, T.couvert + 0.03, age)
        DessinerVisage(e, vFace, aFace, ech, 0.97 * ne * fondu * force)
        DessinerBord(e, vFace, aFace, ech, ne * fondu * force * (1 - 0.5 * lisse(0.7, 1, pose)), age)
    end
    DessinerFilets(e, age, force)
    DessinerFumee(e, e.fumee, base, taille, age, 1, force)
end

-- Il reprend son visage : une bouffee, le corps change dessous.
DESSIN[V.FX_RETOUR] = function(e, age, force)
    local base, taille = e.ply:GetPos(), e.ply:GetModelScale()
    Sonner(e, "s1", 0, age, SON_FUMEE, base, 72, 108, 0.5)
    DessinerFumee(e, e.fumee, base, taille, age, -1, force)
    DessinerFumee(e, e.fumee, base, taille, age, 1, force)
end

local function Finir(i)
    local e = EFFETS[i]
    if IsValid(e.visage) then e.visage:Remove() end
    table.remove(EFFETS, i)
end

local function Dessiner(profondeur, ciel)
    if profondeur or ciel then return end
    local maintenant = CurTime()
    vOeil:Set(EyePos())
    vVers:Set(EyeVector())
    vVers:Mul(-1)
    for i = #EFFETS, 1, -1 do
        local e = EFFETS[i]
        local age = maintenant - e.t0
        local force = e.coupe and 1 - (maintenant - e.coupe) / 0.28 or 1
        if age > e.fin or force <= 0 or not IsValid(e.ply) then
            Finir(i)
        elseif not e.ply:IsDormant() then
            if not e.clarte then Eclairer(e, e.ply:WorldSpaceCenter()) end
            DESSIN[e.genre](e, age, force)
        end
    end
    if #EFFETS == 0 then hook.Remove("PostDrawTranslucentRenderables", "ArkVolApparence_Fx") end
end

local function Ajouter(e)
    -- un effet neuf remplace celui du meme genre chez le meme joueur ; la fumee d'un autre finit de se dissiper
    for i = #EFFETS, 1, -1 do
        if not IsValid(EFFETS[i].ply) or (EFFETS[i].ply == e.ply and EFFETS[i].genre == e.genre) then Finir(i) end
    end
    if #EFFETS >= 8 then Finir(1) end
    EFFETS[#EFFETS + 1] = e
    hook.Add("PostDrawTranslucentRenderables", "ArkVolApparence_Fx", Dessiner)
end

-- ═══ 3. LA CAMERA DU LANCEUR ══════════════════════════════════════════════════
--
-- Elle quitte son dos par la droite, se pose de face sur la main qui tient le visage, s'approche, recule quand la fumee
-- s'ouvre pour montrer le nouveau corps, puis rentre par la gauche. Une orbite : en ligne droite elle traverserait le
-- corps. Elle part de la vue de jeu et y revient (donnee par ARK_CINE a chaque image).
local CAM = { aller = 0.85, retour = 2.40, fin = 3.15, coupe = 0.30 }
V.Camera = CAM
local cine                                             -- { t0, lacet, angle (vue de jeu), tour, plan (derniere pose), coupe }
local aVerrou = Angle()

local function PlanCamera(p, _, base)
    local c = cine
    if not c then return base.origin, base.angles, base.fov end
    local T, plan = V.TRANSFO, c.plan
    local age, taille = CurTime() - c.t0, p:GetModelScale()
    local recul = lisse(T.change, T.revele + 0.22, age)
    local approche = lisse(CAM.aller, T.couvert, age)

    -- ce qu'elle regarde : entre la main et le visage, puis tout le corps
    if not c.coupe then plan.hauteur = Lerp(recul, Lerp(approche, 59, 62), 46) * taille end
    vC:Set(p:GetPos())
    vC.z = vC.z + plan.hauteur

    -- La vue de jeu en orbite autour du meme point (0 = devant lui, 180 = dans son dos, 270 = a sa droite). L'angle se
    -- suit sans tour : le joueur peut bouger la souris pendant le retour.
    vD:Set(base.origin)
    vD:Sub(vC)
    local rayon = math.sqrt(vD.x * vD.x + vD.y * vD.y)
    local brut = rayon > 4 and math.deg(math.atan2(vD.y, vD.x)) - c.lacet or 180
    if c.angle then
        c.angle = c.angle + math.AngleDifference(brut, c.angle)
    else
        c.angle = 150 + (brut - 150) % 360
    end

    local angle, r, z, poids, fov                      -- poids : 0 = vue de jeu, 1 = plan
    if c.coupe then
        -- geste coupe : elle rentre vite de la ou elle est, en contournant le corps par le plus court
        local k = lisse(0, CAM.coupe, CurTime() - c.coupe)
        angle = Lerp(k, plan.angle, plan.angle + math.AngleDifference(c.angle, plan.angle))
        r, z, poids, fov = Lerp(k, plan.r, rayon), Lerp(k, plan.z, vD.z), plan.poids * (1 - k), Lerp(k, plan.fov, base.fov)
    else
        local aller, retour = lisse(0, CAM.aller, age), lisse(CAM.retour, CAM.fin, age)
        local face = 316 + 34 * approche + 22 * recul
        if retour > 0 then
            if not c.tour then
                c.tour = 0
                while c.angle + c.tour < face - 60 do c.tour = c.tour + 360 end
            end
            angle = Lerp(retour, face, c.angle + c.tour)
        else
            angle = Lerp(aller, c.angle, face)
        end
        poids = aller * (1 - retour)
        r = Lerp(poids, rayon, Lerp(recul, Lerp(approche, 66, 60), 108) * taille)
        z = Lerp(poids, vD.z, Lerp(recul, 3, 6) * taille)
        fov = Lerp(poids, base.fov, Lerp(recul, 50, 56))
        plan.angle, plan.r, plan.z, plan.poids, plan.fov = angle, r, z, poids, fov
    end
    local rad = math.rad(c.lacet + angle)
    local origine = Vector(vC.x + math.cos(rad) * r, vC.y + math.sin(rad) * r, vC.z + z)
    return origine, LerpAngle(lisse(0, 0.35, poids), base.angles, (vC - origine):Angle()), fov
end

local function RendreCinema()
    if not V.CinemaPose then return end                -- le mode cinema que le joueur a mis lui-meme reste
    V.CinemaPose = nil
    _G.ARK_CINEMA_ACTIVE = false
end

local function FinCamera()
    cine = nil
    hook.Remove("CreateMove", "ArkVolApparence_Regard")
    if ARK_CAM_CEDE then ARK_CAM_CEDE.VolApparence = nil end
    RendreCinema()
end

local function LancerCamera(p)
    if not ARK_CINE or not ARK_CINE.Play then return end
    cine = { t0 = CurTime(), lacet = p:GetRenderAngles().y, plan = {} }
    aVerrou:Set(p:EyeAngles())
    -- deux CalcView se disputent la vue selon l'ordre de chargement : la camera de jeu se retire
    ARK_CAM_CEDE = ARK_CAM_CEDE or {}
    ARK_CAM_CEDE.VolApparence = function(ply) return cine ~= nil and ply == LocalPlayer() end
    -- le corps ne tourne pas sous la camera ; le regard et le HUD sont rendus quand elle repart
    hook.Add("CreateMove", "ArkVolApparence_Regard", function(cmd)
        if not cine or cine.coupe or CurTime() - cine.t0 > CAM.retour then
            hook.Remove("CreateMove", "ArkVolApparence_Regard")
            RendreCinema()
            return
        end
        cmd:SetViewAngles(aVerrou)
    end)
    if not _G.ARK_CINEMA_ACTIVE then
        V.CinemaPose = true
        _G.ARK_CINEMA_ACTIVE = true
    end
    ARK_CINE.Play({ duration = CAM.fin, blendIn = 0.12, blendOut = 0.12, shot = PlanCamera, onEnd = FinCamera })
    -- filet : ARK_CINE s'arrete sans prevenir a la mort
    timer.Create("ArkVolApparence_FinCamera", CAM.fin + 0.1, 1, FinCamera)
end

local function CouperCamera()
    local c = cine
    if not c or c.coupe then return end
    hook.Remove("CreateMove", "ArkVolApparence_Regard")
    RendreCinema()
    if not c.plan.angle then                           -- coupe avant la premiere image
        ARK_CINE.Stop()
        FinCamera()
        return
    end
    c.coupe = CurTime()
    ARK_CINE.Play({ duration = CAM.coupe, blendIn = 0, blendOut = 0, shot = PlanCamera, onEnd = FinCamera })
    timer.Create("ArkVolApparence_FinCamera", CAM.coupe + 0.1, 1, FinCamera)
end

-- ═══ LES MESSAGES ═════════════════════════════════════════════════════════════

-- Le corps change de modele en plein geste : le moteur vide alors ses couches d'animation. On le reprend ou il en etait,
-- sous la fumee.
local function ReprendreGeste(p, modele, seq, vitesse, t0)
    local nom = "ArkVolApparence_Geste_" .. p:EntIndex()
    local T = V.TRANSFO
    timer.Create(nom, 0.03, 0, function()
        local age = CurTime() - t0
        if not IsValid(p) or age > T.fin - 0.3 then timer.Remove(nom) return end
        if age < T.change - 0.1 or p:GetModel() == modele then return end
        timer.Remove(nom)
        local id = p:LookupSequence(seq) or -1
        local d = id >= 0 and p:SequenceDuration(id) or 0
        if d <= 0 or not (ARK_ANIM and ARK_ANIM.JouerLocal) then return end
        ARK_ANIM.JouerLocal(p, seq, false, vitesse, math.Clamp(age * vitesse / d, 0, 0.99), T.fin - age)
    end)
end

local function CouperEffets(p)
    for _, e in ipairs(EFFETS) do
        if e.ply == p and e.genre ~= V.FX_RETOUR and not e.coupe then e.coupe = CurTime() end
    end
    timer.Remove("ArkVolApparence_Geste_" .. p:EntIndex())
    if p == LocalPlayer() then
        V.Liberer(p)
        CouperCamera()
    end
end

net.Receive("ARK_VolApparence_Fx", function()
    local genre, p = net.ReadUInt(3), net.ReadEntity()
    local moi = IsValid(p) and p == LocalPlayer()

    if genre == V.FX_PRISE then
        local cible = net.ReadEntity()
        if not IsValid(p) or not IsValid(cible) then return end
        if moi then V.Figer(p, CurTime() + V.PRISE.stocke - V.PRISE.contact) end
        local c = _G.ArkPlayerModels and _G.ArkPlayerModels[cible:EntIndex()]
        local peau = c and ARK_ToVector and ARK_ToVector(c.skin)
        if peau and ARK_ResolveEffectiveSkin then peau = ARK_ResolveEffectiveSkin(cible, peau) end
        Ajouter({
            genre = genre, ply = p, cible = cible, t0 = CurTime() - V.PRISE.contact, fin = V.PRISE.stocke + 0.75,
            visage = c and CreerVisage({ tete = c.head, flex = c.flexes, sm = c.subMats, peau = peau }),
        })

    elseif genre == V.FX_TRANSFO then
        local seq, vitesse, n = net.ReadString(), net.ReadFloat(), net.ReadUInt(16)
        local json = util.Decompress(net.ReadData(n) or "", 65536)
        if not IsValid(p) then return end
        local T, t0 = V.TRANSFO, CurTime()
        Ajouter({
            genre = genre, ply = p, t0 = t0, fin = T.fin + 0.4, visage = CreerVisage(json and util.JSONToTable(json)),
            fumee = CreerFumee(T.couvert - 0.24, 0.18, T.decouvre, 1.15, 0.8),
        })
        ReprendreGeste(p, p:GetModel(), seq, vitesse, t0)
        if moi then
            V.Figer(p, t0 + T.libre)
            LancerCamera(p)
        end

    elseif not IsValid(p) then
        return

    elseif genre == V.FX_COUPE then
        CouperEffets(p)

    elseif genre == V.FX_RETOUR then
        Ajouter({ genre = genre, ply = p, t0 = CurTime(), fin = 1.7, fumee = CreerFumee(0, 0.04, V.RETOUR_DELAI + 0.16, 1.05, 0.8) })
    end
end)


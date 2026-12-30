-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_raiton/cl_tonnerre_postfx.lua
-- Raiton A Tonnerre divin : post-process de l'eclair. PROTOTYPE LOCAL, rien pousse.
-- v21 (12/11/2026, user via Core sur le film v20 : « Pas assez puissant » + « Trop loin du jeu » ; Core : « l'eclair noie la cible dans
-- une ENORME lueur cyan blanche qui remplit le centre de l'ecran [...] post-process d'impact fort : flash, bloom cyan et filtre bleu »).
-- Le post-process est autorise comme pour le Kirin (recette cl_kirin_postfx.lua, validee). ADAPTATION ASSUMEE : le jeu fait sa lueur par
-- son bloom (glare des materiaux) ; GMod ne l'a pas -> lueur cyan dessinee a l'ecran au point d'impact + flash + filtre + bloom + secousse.
-- v14-v20 : « un cran sous le Kirin » (abandonne : refuse par l'user). Lecon v14 : PAS de contraste fort (il MULTIPLIE : ciel clair = blanc).
-- Fichier propre a la technique : un seul hook nomme, actif seulement apres l'eclair. ARK_POSTFX n'est PAS touche.
-- Declenchement : message reseau "ark_raiton_tonnerre_pfx" (position, delai) envoye par techniques/tonnerre.lua.

local NET = "ark_raiton_tonnerre_pfx"
-- 09/12 (FPS, petits PC) : coupe-circuit du disque de l'enveloppe sans allocation (1 = meme image, aucun Vector cree par image ;
-- 0 = ancien chemin, ~8 000 Vector par image, 545 Ko de dechets par image et balayages du ramasse-miettes de 8 a 15 ms au banc)
local CV_OPTIM = CreateConVar("ark_nv2_tonnerre_optim", "1", { FCVAR_REPLICATED }, "Raiton Tonnerre : enveloppe dessinee sans allocation (1, meme image) ou comme avant (0)", 0, 1)
if SERVER then
    util.AddNetworkString(NET)
    return
end

local T_TENU = 0.03       -- flash plein tenu (Kirin : 0,05)
local T_FLASH = 0.22      -- puis descente (Kirin : 0,26)
local T_FILTRE = 1.1      -- filtre bleu (= Kirin)
local T_VOILE = 2.0       -- voile bleu residuel (Kirin : 2,4)
local T_BLOOM = 1.8       -- bloom (Kirin : 2,0)
-- v25 (12/11, user : « et ajoute du shake post prosccess etc etc ») : secousse plus forte et plus longue, + aberration chromatique et
-- flou radial courts a l'impact (pas de voile bleu ni d'ecran blanc : refuses en v21)
local T_SECOUSSE = 1.1    -- secousse de l'image (v24e : 0,9 ; Kirin : 1,0)
local A_SECOUSSE = 0.032  -- amplitude en fraction de largeur d'ecran (v24e : 0,02 ; Kirin : 0,022)
local T_CA, A_CA = 0.3, 0.007      -- aberration chromatique : duree, decalage max (v25b, banc a25a : 0,45 s a 35 % = image delavee violette)
local T_RAD, N_RAD = 0.25, 4       -- flou radial (zoom) : duree, nombre de copies
local AL_CA, AL_RAD = 0.12, 0.10   -- v25b : alphas (a25a : 0,35 / 0,16 = voile et arcs pales)
-- v21d (relecteur A21, PAS MONTRABLE : « filtre cyan plein ecran 66 % de l'image (jeu 7 %) », « boule blanche floue 1,4 s (jeu : flash
-- bref) », « contraste autour de la cible 17 (jeu 54) » ; Core : « trop gros et flou », decor intact au jeu) : plus de filtre ni de voile
-- plein ecran, bloom limite au quasi-blanc, lueur d'impact = eclat bref et plus petit. La force vient des arcs (effet v19) + secousse.
local T_LUEUR = 0.45      -- eclat cyan au point d'impact : plein 0,1 s puis eteint a 0,45 s (avant : 1,5 s)
local R_LUEUR = 320       -- rayon monde (u) (avant : 520)
local R_COEUR = 110       -- rayon monde du coeur (avant : 190)
local H_LUEUR = 90        -- hauteur du centre au-dessus du sol (avant : 120)
local PORTEE = 2200       -- au-dela, rien. 06/12 (Slayn : l'ecran ne doit changer que pres de l'impact) : 7000 -> 2200 ; le lanceur (portee 1800) est dedans

local debut, lieu
local part = 1      -- vue dégagée en bataille : part gardée de l'effet
local cv = CreateClientConVar("ark_raiton_tonnerre_pfx", "1", true, false, "Raiton A : post-process de l'eclair (1) ou aucun (0)")

function ARK_RAITON_TONNERRE_PFX(pos)
    if not cv:GetBool() then return end
    debut, lieu = CurTime(), pos
    part = ARK_VUE and ARK_VUE.Facteur(nil, pos) or 1
end

-- v25 (user : « pas d'impact au sol ») : lumiere cyan au sol omni001 du jeu (Anm blt00), valeurs lues par l'agent de conversion
-- (RAPPORT_CONV §23). Lancee a l'instant du tir (reception du message), pas apres le delai. Equivalence d'energie jeu -> GMod non lue.
local E0 = { 0, 0.46875, 1.5, 2.53125, 3 }                                         -- images 0-4
local E1 = { 3, 2.916, 2.688, 2.352, 1.944, 1.5, 1.056, 0.648, 0.312, 0.084, 0 }    -- images 45-55
local function Energie(f)
    if f < 4 then local i = math.floor(f) return Lerp(f - i, E0[i + 1], E0[i + 2]) end
    if f < 45 then return 3 end
    if f >= 55 then return 0 end
    local i = math.floor(f - 45) return Lerp(f - 45 - i, E1[i + 1], E1[i + 2])
end
local function LumiereSol(pos)
    local t0 = CurTime()
    hook.Add("Think", "ArkRaitonTonnerreOmni", function()
        local f = math.max((CurTime() - t0) * 30, 0)    -- 06/12 : CurTime() client peut reculer un peu -> f < 0 -> Lerp(nil) (10 erreurs le 06/12)
        if f >= 55 then hook.Remove("Think", "ArkRaitonTonnerreOmni") return end
        local dl = DynamicLight(31249)
        if dl then
            dl.pos = pos + Vector(0, 0, 67)      -- 67 cm x 0,4985 x ECH 2
            dl.r, dl.g, dl.b = 69, 255, 255      -- (0,271 ; 1 ; 1)
            dl.brightness = Energie(f)
            dl.size = 624                        -- coupure 313,2 cm x 0,4985 x 2 = 312 ; v26 (user : « x2 sur la largeur et longeure ») : x2
            dl.decay = 0
            dl.dietime = CurTime() + 0.1
        end
    end)
end

net.Receive(NET, function()
    local pos = net.ReadVector()
    local delai = net.ReadFloat()
    if cv:GetBool() then LumiereSol(pos) end
    if delai > 0 then
        timer.Simple(delai, function() ARK_RAITON_TONNERRE_PFX(pos) end)
    else
        ARK_RAITON_TONNERRE_PFX(pos)
    end
end)

local cm = {
    ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1,
    ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
}
local copie, rad, caR, caB
local glow = Material("sprites/light_glow02_add")      -- degrade radial additif sans bord (base HL2) : lueur d'ecran, pas un asset d'effet

local function Lisse(x) x = math.Clamp(x, 0, 1) return x * x * (3 - 2 * x) end

-- lueur cyan au point d'impact, dessinee a l'ecran (aucune occlusion par le sol = aucun bord) ; coupee si un mur cache l'impact
local function Lueur(t)
    local l
    if t < 0.1 then l = 1 else l = 1 - Lisse((t - 0.1) / (T_LUEUR - 0.1)) end
    if l <= 0.01 then return end
    local c = lieu + Vector(0, 0, H_LUEUR)
    local tr = util.TraceLine({ start = EyePos(), endpos = c, mask = MASK_SOLID_BRUSHONLY })
    if tr.Hit and tr.Fraction < 0.97 then return end
    local sc = c:ToScreen()
    if not sc.visible then return end
    local bord = (c + EyeAngles():Right() * R_LUEUR):ToScreen()
    local r = math.min(math.sqrt((bord.x - sc.x) ^ 2 + (bord.y - sc.y) ^ 2), ScrW() * 0.6)
    local rc = r * R_COEUR / R_LUEUR
    local p = 1 + 0.25 * Lisse(1 - t / 0.25)      -- la lueur s'ouvre un peu plus grande au contact
    cam.Start2D()
    surface.SetMaterial(glow)
    surface.SetDrawColor(70, 200, 255, 255 * 0.5 * l)         -- cyan large (v21d : 0,85 -> 0,5)
    surface.DrawTexturedRect(sc.x - 1.6 * r * p, sc.y - 1.6 * r * p, 3.2 * r * p, 3.2 * r * p)
    surface.SetDrawColor(150, 235, 255, 255 * 0.6 * l)        -- cyan clair (v21d : 0,8 -> 0,6)
    surface.DrawTexturedRect(sc.x - r * p, sc.y - r * p, 2 * r * p, 2 * r * p)
    surface.SetDrawColor(200, 245, 255, 255 * 0.6 * l)        -- coeur cyan tres clair (v21c : 0,9 blanc -> 0,6 ; les lueurs de l'effet v19 font deja le blanc)
    surface.DrawTexturedRect(sc.x - rc * p, sc.y - rc * p, 2 * rc * p, 2 * rc * p)
    cam.End2D()
end

-- v23 : colonne de lueur cyan sur la cible (largeur ~ 2 x 110 u, de 0 a ~520 u de haut), pleine 0,5 s, eteinte a 1,3 s
local T_COL, L_COL, H_COL = 1.3, 110, 520
local function Colonne(t)
    local l = t < 0.5 and 1 or 1 - Lisse((t - 0.5) / (T_COL - 0.5))
    if t < 0.06 then l = t / 0.06 end
    if l <= 0.01 then return end
    local bas, haut = lieu + Vector(0, 0, 20), lieu + Vector(0, 0, H_COL)
    local tr = util.TraceLine({ start = EyePos(), endpos = lieu + Vector(0, 0, 90), mask = MASK_SOLID_BRUSHONLY })
    if tr.Hit and tr.Fraction < 0.97 then return end
    local sb, sh = bas:ToScreen(), haut:ToScreen()
    if not sb.visible then return end
    local cote = (bas + EyeAngles():Right() * L_COL):ToScreen()
    local lx = math.abs(cote.x - sb.x)
    local x, y0, y1 = (sb.x + sh.x) / 2, math.min(sb.y, sh.y), math.max(sb.y, sh.y)
    local hh = (y1 - y0)
    cam.Start2D()
    surface.SetMaterial(glow)
    surface.SetDrawColor(80, 205, 255, 255 * 0.45 * l)        -- colonne cyan (degrade radial etire : bords doux)
    surface.DrawTexturedRect(x - 2.2 * lx, y0 - 0.35 * hh, 4.4 * lx, 1.7 * hh)
    surface.SetDrawColor(170, 238, 255, 255 * 0.45 * l)       -- coeur clair au pied, sur la cible
    surface.DrawTexturedRect(x - 1.3 * lx, y1 - 1.6 * lx, 2.6 * lx, 2.4 * lx)
    cam.End2D()
end

-- v24 : ENVELOPPE. Halo cyan en fondu radial, MELANGE (pas additif : sur un ciel clair l'additif blanchit tout, v21), dessine AVANT les
-- particules (les arcs restent nets par-dessus) et sans test de profondeur (aucun bord au sol). Il noie la cible comme au jeu a 1,0-1,4 s.
-- Texture du degrade fabriquee une fois en memoire (aucun fichier) : disques concentriques, alpha 0 au bord.
local matEnv
local function Enveloppe_Mat()
    if matEnv then return matEnv end
    local rt = GetRenderTargetEx("ArkRaitonTonnerreEnv", 256, 256, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 2, 0, IMAGE_FORMAT_RGBA8888)
    render.PushRenderTarget(rt)
    render.OverrideAlphaWriteEnable(true, true)
    render.Clear(0, 0, 0, 0, true, true)
    render.OverrideBlend(true, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD)
    cam.Start2D()
    draw.NoTexture()
    local N = 64
    for i = 0, N - 1 do
        local r = 127 * (1 - i / N)
        local a = 255 * Lisse(i / (N - 1)) ^ 1.3            -- 0 au bord, 1 au centre, montee douce
        local pts = {}
        for k = 0, 47 do
            local an = k / 48 * math.pi * 2
            pts[#pts + 1] = { x = 128 + math.cos(an) * r, y = 128 + math.sin(an) * r }
        end
        surface.SetDrawColor(255, 255, 255, a)
        surface.DrawPoly(pts)
    end
    cam.End2D()
    render.OverrideBlend(false)
    render.OverrideAlphaWriteEnable(false)
    render.PopRenderTarget()
    matEnv = CreateMaterial("ArkRaitonTonnerreEnv", "UnlitGeneric", { ["$basetexture"] = rt:GetName(), ["$translucent"] = 1,
        ["$vertexalpha"] = 1, ["$vertexcolor"] = 1, ["$ignorez"] = 1, ["$nocull"] = 1 })
    return matEnv
end

-- v24b (banc a24a : la texture fabriquee en memoire sort avec bords durs et bandes sombres) : Enveloppe_Mat abandonnee ; degrade fait par
-- les COULEURS DE SOMMETS d'un disque de triangles face camera (aucune texture, alpha 0 au bord exact, aucun bord possible)
local matBlanc = CreateMaterial("ArkRaitonTonnerreEnv2", "UnlitGeneric", { ["$basetexture"] = "color/white", ["$translucent"] = 1,
    ["$vertexalpha"] = 1, ["$vertexcolor"] = 1, ["$ignorez"] = 1, ["$nocull"] = 1 })
local PROFIL = { { 0, 1 }, { 0.25, 0.92 }, { 0.5, 0.62 }, { 0.75, 0.25 }, { 1, 0 } }      -- (rayon relatif, alpha relatif)
local function DisqueAncien(c, rx, ry, col, a)
    local ang = EyeAngles()
    local dr, du = ang:Right(), ang:Up()
    local S = 40
    mesh.Begin(MATERIAL_TRIANGLES, S * (2 * #PROFIL - 3))
    for k = 0, S - 1 do
        local a0, a1 = k / S * math.pi * 2, (k + 1) / S * math.pi * 2
        local c0, s0, c1, s1 = math.cos(a0), math.sin(a0), math.cos(a1), math.sin(a1)
        local function P(i, cs, sn) local r = PROFIL[i][1] return c + dr * (cs * r * rx) + du * (sn * r * ry) end
        local function V(pos, i) mesh.Position(pos) mesh.Color(col.r, col.g, col.b, a * PROFIL[i][2]) mesh.AdvanceVertex() end
        V(c, 1) V(P(2, c0, s0), 2) V(P(2, c1, s1), 2)                      -- centre
        for i = 2, #PROFIL - 1 do                                       -- anneaux
            V(P(i, c0, s0), i) V(P(i + 1, c0, s0), i + 1) V(P(i + 1, c1, s1), i + 1)
            V(P(i, c0, s0), i) V(P(i + 1, c1, s1), i + 1) V(P(i, c1, s1), i)
        end
    end
    mesh.End()
end

-- 09/12 (FPS, petits PC ; banc du 07/12 : +545 Ko de dechets Lua par image tant que l'enveloppe brille, 91 Mo par lancer, puis 8 a
-- 15 ms de Lua par image pendant 0,3 s pour les balayer ; chez TOUS les joueurs a moins de 2 200 u de l'impact) : meme disque, memes
-- sommets dans le meme ordre, memes couleurs, sans aucune allocation : un seul Vector reutilise (SetUnpacked), cosinus et sinus faits
-- une fois, plus de fonctions creees a chaque segment. Positions calculees en double au lieu de float (ecart < 0,001 u).
local S_DISQUE = 40
local DCOS, DSIN = {}, {}
for k = 0, S_DISQUE do
    local an = k / S_DISQUE * math.pi * 2
    DCOS[k], DSIN[k] = math.cos(an), math.sin(an)
end
local NPROF = #PROFIL
local PR, PA = {}, {}
for i = 1, NPROF do PR[i], PA[i] = PROFIL[i][1], PROFIL[i][2] end
local VD = Vector()
local CX, CY, CZ, RX1, RX2, RX3, UX1, UX2, UX3, RX, RY, CR, CG, CB, AL
local function Sommet(i, cs, sn)
    local r = PR[i]
    local kr, ku = cs * r * RX, sn * r * RY
    VD:SetUnpacked(CX + RX1 * kr + UX1 * ku, CY + RX2 * kr + UX2 * ku, CZ + RX3 * kr + UX3 * ku)
    mesh.Position(VD)
    mesh.Color(CR, CG, CB, AL * PA[i])
    mesh.AdvanceVertex()
end
local function Disque(c, rx, ry, col, a)
    if not CV_OPTIM:GetBool() then return DisqueAncien(c, rx, ry, col, a) end
    local ang = EyeAngles()
    local dr, du = ang:Right(), ang:Up()
    CX, CY, CZ = c.x, c.y, c.z
    RX1, RX2, RX3 = dr.x, dr.y, dr.z
    UX1, UX2, UX3 = du.x, du.y, du.z
    RX, RY, CR, CG, CB, AL = rx, ry, col.r, col.g, col.b, a
    mesh.Begin(MATERIAL_TRIANGLES, S_DISQUE * (2 * NPROF - 3))
    for k = 0, S_DISQUE - 1 do
        local c0, s0, c1, s1 = DCOS[k], DSIN[k], DCOS[k + 1], DSIN[k + 1]
        VD:SetUnpacked(CX, CY, CZ)                                              -- centre
        mesh.Position(VD)
        mesh.Color(CR, CG, CB, AL * PA[1])
        mesh.AdvanceVertex()
        Sommet(2, c0, s0) Sommet(2, c1, s1)
        for i = 2, NPROF - 1 do                                                 -- anneaux
            Sommet(i, c0, s0) Sommet(i + 1, c0, s0) Sommet(i + 1, c1, s1)
            Sommet(i, c0, s0) Sommet(i + 1, c1, s1) Sommet(i, c1, s1)
        end
    end
    mesh.End()
end

-- v24c (relecteur A24 : halo 45 % de l'image contre 12 % au jeu, plein jusqu'a 1,8 s ; voile le sol devant la cible ; cyan pale, pas de
-- coeur blanc-cyan) : demi-taille, pose sur le sol (bas de l'ovale aux pieds), coeur blanc-cyan plus fort, eteint a 1,0 s
local T_ENV, L_ENV, H_ENV, Z_ENV = 1.4, 115, 190, 190      -- (a24b : 1,5 s, 210, 270, 130) ; v24e (A24d « s'eteint un peu tot ») : 1,0 -> 1,4 s
local C_ENV, C_COEUR = Color(110, 222, 255), Color(205, 245, 255)      -- v24e : coeur un peu plus cyan (230,250,255 = silhouette blanche plate)
hook.Add("PreDrawTranslucentRenderables", "ArkRaitonTonnerreEnv", function(prof, ciel)
    if prof or ciel or not debut or not lieu then return end
    local t = CurTime() - debut
    if t < 0 or t > T_ENV then return end
    if EyePos():DistToSqr(lieu) > PORTEE * PORTEE then return end
    local l = t < 0.05 and t / 0.05 or (t < 0.5 and 1 or 1 - Lisse((t - 0.5) / (T_ENV - 0.5)))      -- v24e : plein 0,35 -> 0,5 s
    if l <= 0.01 then return end
    local p = 1 + 0.15 * Lisse(1 - t / 0.2)                -- s'ouvre un peu plus grand au contact
    render.SetMaterial(matBlanc)
    Disque(lieu + Vector(0, 0, Z_ENV), L_ENV * p, H_ENV * p, C_ENV, 200 * l)                -- cyan clair, ~78 % au centre
    -- v24d (relecteur A24c : « coeur blanc dans le ciel au-dessus de la tete, cible nette devant ») : la cible fait ~72 u ; coeur CENTRE
    -- SUR SON CORPS (z 40), petit pour ne pas voiler le sol devant (bas du disque ~ aux pieds)
    Disque(lieu + Vector(0, 0, 42), 85 * p, 70 * p, C_COEUR, 175 * l)      -- v24e (A24d : torse ecrete a 255 sur 82-91 %, jeu 0-24 %) : 235 -> 175, la cible garde un peu de texture      -- coeur blanc-cyan sur la cible (a24c : z 150 = au-dessus de la tete)
end)

hook.Add("RenderScreenspaceEffects", "ArkRaitonTonnerrePfx", function()
    if not debut then return end
    local t = CurTime() - debut
    if t < 0 or t > math.max(T_VOILE, T_BLOOM, T_LUEUR) then
        if t > 0 then debut = nil end
        return
    end
    if lieu and EyePos():DistToSqr(lieu) > PORTEE * PORTEE then return end
    local w, h = ScrW(), ScrH()
    -- 1. secousse de l'image (copie de l'ecran decalee et agrandie, sinusoides lentes, amplitude qui decroit, copie qui s'efface a la fin)
    local s = math.max(0, 1 - t / T_SECOUSSE) * part
    if s > 0 then
        copie = copie or CreateMaterial("ArkRaitonTonnerreCopie2", "UnlitGeneric", { ["$basetexture"] = "_rt_FullFrameFB", ["$ignorez"] = 1, ["$translucent"] = 1 })
        render.UpdateScreenEffectTexture()
        copie:SetTexture("$basetexture", render.GetScreenEffectTexture())
        copie:SetFloat("$alpha", math.min(1, s * 4))
        local a = A_SECOUSSE * s * s * w
        local dx = math.sin(t * 69.1) * a + math.sin(t * 31.4 + 1.3) * a * 0.4
        local dy = math.cos(t * 88.0 + 0.7) * a * 0.8
        local m = A_SECOUSSE * w * 1.5 * s
        render.SetMaterial(copie)
        render.DrawScreenQuadEx(dx - m, dy - m * h / w, w + 2 * m, h + 2 * m * h / w)
    end
    -- v25 : flou radial court (copies de l'ecran agrandies depuis le point d'impact, transparence decroissante)
    local rr = math.max(0, 1 - t / T_RAD) * part
    if rr > 0 and lieu then
        local sc = (lieu + Vector(0, 0, 60)):ToScreen()
        local cx, cy = sc.visible and math.Clamp(sc.x, 0, w) or w / 2, sc.visible and math.Clamp(sc.y, 0, h) or h / 2
        render.UpdateScreenEffectTexture()
        rad = rad or CreateMaterial("ArkRaitonTonnerreRad", "UnlitGeneric", { ["$basetexture"] = "_rt_FullFrameFB", ["$ignorez"] = 1, ["$translucent"] = 1 })
        rad:SetTexture("$basetexture", render.GetScreenEffectTexture())
        render.SetMaterial(rad)
        for k = 1, N_RAD do
            local z = 1 + 0.018 * k * rr
            rad:SetFloat("$alpha", AL_RAD * rr * (1 - (k - 1) / N_RAD))
            render.DrawScreenQuadEx(cx - cx * z, cy - cy * z, w * z, h * z)
        end
    end
    -- v25 : aberration chromatique (copie rouge decalee a droite, copie cyan a gauche ; s'eteint en 0,45 s)
    local ca = math.max(0, 1 - t / T_CA)
    if ca > 0 then
        ca = ca * ca * part
        render.UpdateScreenEffectTexture()
        caR = caR or CreateMaterial("ArkRaitonTonnerreCaR", "UnlitGeneric", { ["$basetexture"] = "_rt_FullFrameFB", ["$ignorez"] = 1, ["$translucent"] = 1, ["$color2"] = "[1 0.15 0.15]" })
        caB = caB or CreateMaterial("ArkRaitonTonnerreCaB", "UnlitGeneric", { ["$basetexture"] = "_rt_FullFrameFB", ["$ignorez"] = 1, ["$translucent"] = 1, ["$color2"] = "[0.15 0.6 1]" })
        local d = A_CA * w * ca
        for _, mt in ipairs({ { caR, d }, { caB, -d } }) do
            mt[1]:SetTexture("$basetexture", render.GetScreenEffectTexture())
            mt[1]:SetFloat("$alpha", AL_CA * ca)
            render.SetMaterial(mt[1])
            render.DrawScreenQuadEx(mt[2], 0, w, h)
        end
    end
    -- 2. grosse lueur cyan au point d'impact (avant le filtre : elle prend la teinte bleue)
    -- v22 (relecteur A22 : « voile gris-blanc plein ecran a l'impact », boule blanche) : eclat rond COUPE (fonction Lueur gardee, non appelee)
    -- v23 (banc a23a : plus de boule, decor intact, mais centre sans coeur lumineux = risque « pas assez puissant » comme v20) :
    -- lueur en COLONNE posee sur la cible (au jeu a 1,40 s : colonne cyan qui descend sur la cible), moderee, fondu lisse
    -- v24 (relecteur A23 : « pas plus fort que la v20 a l'impact », « pas de lueur qui enveloppe la cible : 33 % contre 73 % au jeu ») :
    -- colonne additive remplacee par l'ENVELOPPE (halo cyan semi-opaque sous les arcs, hook 3D plus bas). Colonne gardee, non appelee.
    -- if lieu then Colonne(t) end
    -- 3. flash cyan-blanc bref
    local f = t < 0.02 and (t / 0.02) or (t < T_TENU and 1 or math.max(0, 1 - (t - T_TENU) / (T_FLASH - T_TENU)))
    f = Lisse(f) * part
    -- 4. filtre bleu marque ~1 s puis voile ; contraste presque neutre (lecon v14), la force vient du bleu sature et assombri
    local fi = 1 - Lisse(t / T_FILTRE)
    local v = math.max(0, 1 - t / T_VOILE)
    v = v * v
    -- v21b (banc a21a : tout l'ecran lave de cyan, ciel et sol compris ; au jeu la lueur reste LOCALE, le decor garde ses couleurs) :
    -- filtre global divise par ~2, la force vient de la lueur au point d'impact
    -- v21c : flash / 2,5. v21d : PLUS de filtre ni de voile plein ecran (fi, v inutilises), seulement le flash bref de 0,22 s
    if f > 0.001 then
        cm["$pp_colour_addr"] = 0.05 * f      -- v22 (voile plein ecran A22) : flash / 2,5 ; v25 (« shake post process ») : x2,5, toujours bref (0,22 s)
        cm["$pp_colour_addg"] = 0.07 * f
        cm["$pp_colour_addb"] = 0.09 * f
        cm["$pp_colour_mulb"] = 0
        cm["$pp_colour_mulg"] = 0
        cm["$pp_colour_brightness"] = 0
        cm["$pp_colour_contrast"] = 1
        cm["$pp_colour_colour"] = 1 + 0.2 * f
        DrawColorModify(cm)
    end
    -- 5. bloom cyan sur le quasi-blanc seulement (v21d : seuil 0,65 -> 0,93 ; le ciel clair de GMod ~0,8 ne doit plus deborder)
    local b = math.max(0, 1 - t / T_BLOOM) * part
    if b > 0 then DrawBloom(0.93, 0.5 * b, 5, 5, 1, 1, 0.45, 0.85, 1.0) end      -- v22 : 1,2 -> 0,8 ; v24e (A24d : coins du ciel +27, jeu +10) : 0,8 -> 0,5
end)


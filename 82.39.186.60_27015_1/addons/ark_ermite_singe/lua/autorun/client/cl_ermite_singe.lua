-- oink.industries
-- lua source: addons/ark_ermite_singe/lua/autorun/client/cl_ermite_singe.lua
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

-- ERMITE SINGE, CLIENT (v2, 29/11/2026, apres le refus de la v1 : « trop simple, toujours le meme Enma esprit »).
-- Chaque technique a SA forme, plus aucun Enma spectral :
--
--   Mode         l'EVEIL : le chakra naturel converge vers le lanceur, puis jaillit (onde au sol, colonne de feu
--                d'or, eclats de roche) ; ensuite des flammes d'or lechent ses bras et ses epaules, ses yeux prennent
--                le pigment orange de l'ermite, chaque esquive laisse une image de lui qui glisse et s'efface.
--   Enchainement le BATON VIVANT : Enma, change en baton Adamantin, sort d'une bouffee de fumee aupres du lanceur
--                (qui tient son mudra) et frappe seul : balayage, revers, estoc qui s'allonge, il se plante sous la
--                cible et s'eleve en colonne pour la projeter, deux coups en l'air, puis il devient GEANT et l'ecrase
--                au sol (cratere, onde, eboulis). Trainee d'or sur chaque coup.
--   Invocation   (entite ark_invocation_enma) : Enma en chair, sa criniere vivante, qui bondit, frappe et rugit ;
--                Kongo Roheki = une cage de batons qui jaillissent du sol.
--
-- Rien en plein ecran : tout est dans le monde. Crochets de dessin proteges (Kiri, skybox 3D, passe de profondeur).
if SERVER then return end

ARK_SINGE = ARK_SINGE or {}
local S = ARK_SINGE
hook.Remove("PostPlayerDraw", "ArkSinge_Corps")   -- voile d'or de la v1 (retire)

local sin, cos, min, max, Clamp, pi, abs = math.sin, math.cos, math.min, math.max, math.Clamp, math.pi, math.abs
local Rand = math.Rand
local LerpVector = LerpVector
local UP = Vector(0, 0, 1)

-- ── materiaux ─────────────────────────────────────────────────────────────────────────────────────────────────
local MAT_LUEUR = Material("sprites/light_glow02_add")
local MAT_ANNEAU = Material("effects/select_ring")
local MAT_ETINCELLE = Material("effects/spark")
local FUMEES = { "particle/smokesprites_0001", "particle/smokesprites_0003", "particle/smokesprites_0005",
    "particle/smokesprites_0007", "particle/smokesprites_0009" }
local ECLATS = { "effects/fleck_cement1", "effects/fleck_cement2" }
local MAT_FLAMME = CreateMaterial("ArkSinge_Feu2", "UnlitGeneric", {
    ["$basetexture"] = "effects/fire_cloud1", ["$additive"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
})
local MAT_SILLAGE = CreateMaterial("ArkSinge_Sillage2", "UnlitGeneric", {
    ["$basetexture"] = "vgui/white", ["$additive"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$nocull"] = "1",
})
local MAT_HALO = CreateMaterial("ArkSinge_Halo2", "UnlitGeneric", {
    ["$basetexture"] = "sprites/light_glow02", ["$additive"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
})
local MAT_IMAGE = CreateMaterial("ArkSinge_Image2", "VertexLitGeneric", {
    ["$basetexture"] = "models/debug/debugwhite", ["$additive"] = "1", ["$model"] = "1",
})

local CB = Color(255, 255, 255, 255)
local function Col(r, g, b, a) CB.r, CB.g, CB.b, CB.a = r, g, b, Clamp(a, 0, 255) return CB end
local function Doux(x) x = Clamp(x, 0, 1) return x * x * (3 - 2 * x) end
local function Sortie(x) x = Clamp(x, 0, 1) return 1 - (1 - x) ^ 3 end
local function Entree(x) x = Clamp(x, 0, 1) return x * x * x end
S.Doux, S.Sortie, S.Entree, S.Col = Doux, Sortie, Entree, Col

local function Dessinable(bDepth, bSky3D)
    return not (bDepth or bSky3D or ARK_KIRI_RENDU)
end
S.Dessinable = Dessinable

-- ── particules ────────────────────────────────────────────────────────────────────────────────────────────────
local emetteur
local function Em(pos)
    if not emetteur or not emetteur:IsValid() then emetteur = ParticleEmitter(pos, false) end
    if emetteur then emetteur:SetPos(pos) end
    return emetteur
end
S.Em = Em
local vv = Vector()

local function Braise(em, pos, vit, vie, taille)
    local p = em:Add(MAT_LUEUR, pos)
    if not p then return end
    vv:SetUnpacked(Rand(-1, 1) * vit * 0.35, Rand(-1, 1) * vit * 0.35, vit * Rand(0.6, 1.2))
    p:SetVelocity(vv)
    p:SetDieTime(vie * Rand(0.7, 1.3))
    p:SetStartAlpha(255) p:SetEndAlpha(0)
    local t = (taille or 2.2) * Rand(0.7, 1.3)
    p:SetStartSize(t) p:SetEndSize(0)
    p:SetColor(255, math.random(160, 215), math.random(50, 100))
    p:SetAirResistance(30)
    p:SetGravity(UP * 18)
    p:SetLighting(false)
end

local function Etincelle(em, pos, dir, vit, vie)
    local p = em:Add(MAT_ETINCELLE, pos)
    if not p then return end
    vv:SetUnpacked(dir.x + Rand(-0.7, 0.7), dir.y + Rand(-0.7, 0.7), dir.z + Rand(-0.4, 0.9))
    vv:Normalize()
    vv:Mul(vit * Rand(0.5, 1.2))
    p:SetVelocity(vv)
    p:SetDieTime(vie * Rand(0.6, 1.3))
    p:SetStartAlpha(255) p:SetEndAlpha(0)
    p:SetStartSize(Rand(1, 2.2)) p:SetEndSize(0)
    p:SetStartLength(Rand(10, 26)) p:SetEndLength(2)
    p:SetColor(255, math.random(170, 220), math.random(60, 110))
    p:SetAirResistance(60)
    p:SetGravity(UP * -260)
end

-- poussiere soulevee (lumiere du monde : grise le jour, sombre la nuit)
local function Poussiere(em, pos, s, vh, vie, alpha, vz)
    local p = em:Add(FUMEES[math.random(#FUMEES)], pos)
    if not p then return end
    local a = Rand(0, 2 * pi)
    vv:SetUnpacked(cos(a) * vh * Rand(0.6, 1.1), sin(a) * vh * Rand(0.6, 1.1), vz or Rand(10, 60))
    p:SetVelocity(vv)
    p:SetDieTime(vie * Rand(0.75, 1.25))
    p:SetStartAlpha(alpha) p:SetEndAlpha(0)
    p:SetStartSize(s * 0.5) p:SetEndSize(s * Rand(1.8, 2.6))
    p:SetRoll(Rand(0, 360)) p:SetRollDelta(Rand(-0.6, 0.6))
    local g = math.random(150, 175)
    p:SetColor(g, g - 8, g - 20)
    p:SetAirResistance(70)
    p:SetGravity(UP * 8)
    p:SetLighting(true)
end

local function Eclat(em, pos, vit, haut)
    local p = em:Add(ECLATS[math.random(#ECLATS)], pos)
    if not p then return end
    local a = Rand(0, 2 * pi)
    vv:SetUnpacked(cos(a) * vit * Rand(0.4, 1), sin(a) * vit * Rand(0.4, 1), vit * Rand(0.8, 1.6) * (haut or 1))
    p:SetVelocity(vv)
    p:SetDieTime(Rand(0.9, 1.6))
    p:SetStartAlpha(255) p:SetEndAlpha(255)
    local t = Rand(1.6, 4.2)
    p:SetStartSize(t) p:SetEndSize(t)
    p:SetRoll(Rand(0, 360)) p:SetRollDelta(Rand(-8, 8))
    p:SetColor(120, 110, 100)
    p:SetGravity(UP * -600)
    p:SetCollide(true)
    p:SetBounce(0.25)
    p:SetLighting(true)
end

-- flamme d'or (le chakra naturel du mode)
local function Flamme(em, pos, vel, taille, vie)
    local p = em:Add(MAT_FLAMME, pos)
    if not p then return end
    p:SetVelocity(vel)
    p:SetDieTime(vie * Rand(0.8, 1.2))
    p:SetStartAlpha(math.random(150, 210)) p:SetEndAlpha(0)
    p:SetStartSize(taille * Rand(0.8, 1.2)) p:SetEndSize(taille * 0.25)
    p:SetRoll(Rand(0, 360)) p:SetRollDelta(Rand(-2.5, 2.5))
    p:SetColor(255, math.random(135, 185), math.random(35, 70))
    p:SetAirResistance(40)
    p:SetGravity(UP * 70)
    p:SetLighting(false)
end

-- la fumee blanche d'une invocation (« pouf ») : dense, qui jaillit puis s'arrete et se dissipe
local function FumeeInvocation(pos, rayon, n)
    local em = Em(pos)
    if not em then return end
    for _ = 1, n do
        local p = em:Add(FUMEES[math.random(#FUMEES)], pos + VectorRand() * rayon * 0.2)
        if p then
            local d = VectorRand() d.z = abs(d.z) * 0.8 + 0.1 d:Normalize()
            p:SetVelocity(d * rayon * Rand(2.2, 4.2))
            p:SetDieTime(Rand(1.0, 1.7))
            p:SetStartAlpha(math.random(190, 235)) p:SetEndAlpha(0)
            p:SetStartSize(rayon * Rand(0.35, 0.55)) p:SetEndSize(rayon * Rand(1.0, 1.5))
            p:SetRoll(Rand(0, 360)) p:SetRollDelta(Rand(-1, 1))
            local g = math.random(225, 245)
            p:SetColor(g, g, g)
            p:SetAirResistance(260)
            p:SetGravity(UP * 12)
            p:SetLighting(false)
        end
    end
end
S.Braise, S.Etincelle, S.Poussiere, S.Eclat, S.Flamme, S.FumeeInvocation = Braise, Etincelle, Poussiere, Eclat, Flamme, FumeeInvocation

-- ── dessins ephemeres (anneaux d'onde, eclairs, colonnes), dessines par un seul crochet ─────────────────────
S.eph = S.eph or {}
local EPH = S.eph
--- onde : un anneau qui s'ouvre (normale = son plan), de s0 a s1 en `duree` s
function S.Anneau(pos, normale, s0, s1, duree, r, g, b, a, double)
    EPH[#EPH + 1] = { k = 1, pos = Vector(pos), n = Vector(normale), s0 = s0, s1 = s1, d = duree, t0 = CurTime(),
        r = r or 255, g = g or 195, b = b or 95, a = a or 255, double = double }
end
--- eclair : un sprite qui s'eteint
function S.Eclair(pos, taille, duree, r, g, b, a, hauteur)
    EPH[#EPH + 1] = { k = 2, pos = Vector(pos), s0 = taille, h = hauteur or taille, d = duree, t0 = CurTime(),
        r = r or 255, g = g or 205, b = b or 120, a = a or 255 }
end
--- lueur au sol (disque doux)
function S.LueurSol(pos, taille, duree, r, g, b, a)
    EPH[#EPH + 1] = { k = 3, pos = Vector(pos), s0 = taille, d = duree, t0 = CurTime(),
        r = r or 255, g = g or 160, b = b or 60, a = a or 160 }
end
function S.Lumiere(pos, taille, duree, eclat)
    local dl = DynamicLight(4096 + math.random(0, 255))
    if dl then
        dl.pos = pos dl.r, dl.g, dl.b = 255, 180, 80 dl.brightness = eclat or 3 dl.size = taille
        dl.decay = taille / max(duree, 0.05) dl.dietime = CurTime() + duree
    end
end

-- ── les effets du jeu (PCF de la chaine de Toshi, charges par le fichier partage : S.FX, S.FxPret) ────────────
-- CP1.x = echelle ; CP7 = camera (fondu de proximite), tenu a jour par le moteur ark_kuchi s'il est la.
local function SuiviCam(p)
    if ARK_KUCHI and ARK_KUCHI.SuiviCamera then ARK_KUCHI.SuiviCamera(p) else p:SetControlPoint(7, EyePos()) end
end
--- un effet du jeu pose dans le monde (rend le systeme, ou nil sans les PCF)
function S.FxPos(nom, pos, ang, echelle)
    if not S.FxPret or not nom then return nil end
    local p = CreateParticleSystemNoEntity(nom, pos, ang or angle_zero)
    if not (p and p:IsValid()) then return nil end
    p:SetControlPoint(1, Vector(echelle or 1, 0, 0))
    SuiviCam(p)
    return p
end
--- un effet du jeu qui suit une entite (ses pieds)
function S.FxSur(nom, ent, echelle)
    if not S.FxPret or not nom or not IsValid(ent) then return nil end
    local p = CreateParticleSystem(ent, nom, PATTACH_ABSORIGIN_FOLLOW, 0, vector_origin)
    if not (p and p:IsValid()) then return nil end
    p:SetControlPoint(1, Vector(echelle or 1, 0, 0))
    SuiviCam(p)
    return p
end
--- la fumee d'Enma qui se change (bouffees blanches du jeu) ; repli : notre fumee d'invocation
function S.Fumee(pos, echelle, rayon, n)
    if S.FxPos(S.FX and S.FX.fumee, pos, angle_zero, echelle or 1) then return end
    FumeeInvocation(pos, rayon or 30, n or 20)
end

hook.Add("PostDrawTranslucentRenderables", "ArkSinge_Ephemeres", function(bDepth, _, bSky3D)
    if not Dessinable(bDepth, bSky3D) then return end
    local n = #EPH
    if n == 0 then return end
    local now = CurTime()
    for i = n, 1, -1 do
        local e = EPH[i]
        local x = (now - e.t0) / e.d
        if x >= 1 then
            table.remove(EPH, i)
        elseif x >= 0 then
            if e.k == 1 then
                local k = Sortie(x)
                local s = e.s0 + (e.s1 - e.s0) * k
                render.SetMaterial(MAT_ANNEAU)
                local c = Col(e.r, e.g, e.b, e.a * (1 - x) ^ 1.4)
                render.DrawQuadEasy(e.pos, e.n, s, s, c, x * 60)
                if e.double then render.DrawQuadEasy(e.pos, -e.n, s, s, c, x * 60) end
            elseif e.k == 2 then
                local k = 1 - x
                render.SetMaterial(MAT_LUEUR)
                render.DrawSprite(e.pos, e.s0 * (0.5 + 0.5 * k), e.h * (0.5 + 0.5 * k), Col(e.r, e.g, e.b, e.a * k))
            else
                render.SetMaterial(MAT_LUEUR)
                local k = 1 - x
                render.DrawQuadEasy(e.pos, UP, e.s0, e.s0, Col(e.r, e.g, e.b, e.a * k * k), 0)
            end
        end
    end
end)

-- ── le BATON ADAMANTIN (maillages Lua) ────────────────────────────────────────────────────────────────────────
-- Fut noir d'adamantin (rayon et longueur libres : il s'allonge, il grossit), embouts d'or a chaque bout (taille
-- relative au rayon : ils ne s'etirent pas quand le baton s'allonge).
local MAT_FUT = CreateMaterial("ArkSinge_Fut2", "VertexLitGeneric", {
    ["$basetexture"] = "models/debug/debugwhite", ["$model"] = "1",
    ["$phong"] = "1", ["$phongexponent"] = "20", ["$phongboost"] = "1.6", ["$phongfresnelranges"] = "[0.35 0.8 1]",
    ["$color2"] = "[0.06 0.05 0.05]",
})
local MAT_BAGUE = CreateMaterial("ArkSinge_Bague2", "VertexLitGeneric", {
    ["$basetexture"] = "models/debug/debugwhite", ["$model"] = "1",
    ["$phong"] = "1", ["$phongexponent"] = "14", ["$phongboost"] = "3.5", ["$phongtint"] = "[1 0.82 0.4]",
    ["$phongfresnelranges"] = "[0.5 0.9 1]", ["$color2"] = "[0.9 0.62 0.18]",
})
S.MAT_FUT, S.MAT_BAGUE = MAT_FUT, MAT_BAGUE

local function Cylindre(tris, x0, x1, r0, r1, n)
    for i = 0, n - 1 do
        local a0, a1 = i / n * 2 * pi, (i + 1) / n * 2 * pi
        local c0, s0, c1, s1 = cos(a0), sin(a0), cos(a1), sin(a1)
        local p00 = Vector(x0, c0 * r0, s0 * r0)
        local p01 = Vector(x0, c1 * r0, s1 * r0)
        local p10 = Vector(x1, c0 * r1, s0 * r1)
        local p11 = Vector(x1, c1 * r1, s1 * r1)
        -- normale inclinee si le rayon change (cone)
        local pente = (r0 - r1) / max(abs(x1 - x0), 1e-4)
        local n0 = Vector(pente, c0, s0):GetNormalized()
        local n1 = Vector(pente, c1, s1):GetNormalized()
        tris[#tris + 1] = { pos = p00, normal = n0, u = 0, v = 0 }
        tris[#tris + 1] = { pos = p10, normal = n0, u = 1, v = 0 }
        tris[#tris + 1] = { pos = p11, normal = n1, u = 1, v = 1 }
        tris[#tris + 1] = { pos = p00, normal = n0, u = 0, v = 0 }
        tris[#tris + 1] = { pos = p11, normal = n1, u = 1, v = 1 }
        tris[#tris + 1] = { pos = p01, normal = n1, u = 0, v = 1 }
    end
end

local meshFut, meshEmbout
local function Maillages()
    if meshFut then return meshFut, meshEmbout end
    local fut, emb = {}, {}
    Cylindre(fut, -0.5, 0.5, 1, 1, 18)            -- unite : longueur 1, rayon 1
    -- embout (unites = rayon du fut ; x = 0 au bout du baton, vers l'interieur en x < 0)
    Cylindre(emb, -7.2, -6.6, 1.0, 1.22, 18)       -- bague d'attaque
    Cylindre(emb, -6.6, -5.9, 1.22, 1.22, 18)
    Cylindre(emb, -5.9, -5.5, 1.22, 1.08, 18)
    Cylindre(emb, -5.5, -1.0, 1.1, 1.1, 18)        -- manchon d'or
    Cylindre(emb, -1.0, -0.2, 1.1, 1.25, 18)       -- collerette
    Cylindre(emb, -0.2, 0.45, 1.25, 0.55, 18)      -- bout arrondi
    meshFut = Mesh() meshFut:BuildFromTriangles(fut)
    meshEmbout = Mesh() meshEmbout:BuildFromTriangles(emb)
    return meshFut, meshEmbout
end

local mB = Matrix()
local echB = Vector(1, 1, 1)
local angE = Angle()

-- LE BATON DU JEU (v3, 30/11) : le Kongonyoi du jeu (regle « ressources-rendu-jutsu »),
-- converti par la chaine de Toshi. Debout le long de +Z, de 0 a 123,7 u, rayon 3,1. On le dessine a la longueur et au
-- rayon voulus par une matrice (il s'allonge, il devient geant). Sans le modele, le maillage Lua ci-dessous sert.
S.MDL_KONGO = "models/slayn/arkaia/arkaia_ermite_singe/arkaia_ermite_singe_kongo.mdl"
local KONGO_LONG, KONGO_RAYON, KONGO_CENTRE = 123.7, 3.1, 60.4
local batonJeu
local function BatonJeu()
    if batonJeu == false then return nil end
    if IsValid(batonJeu) then return batonJeu end
    -- (cote client, util.IsValidModel rend faux pour un modele pas encore precharge : on teste le fichier)
    if not file.Exists(S.MDL_KONGO, "GAME") then batonJeu = false return nil end
    batonJeu = ClientsideModel(S.MDL_KONGO, RENDERGROUP_OPAQUE)
    if not IsValid(batonJeu) then batonJeu = false return nil end
    batonJeu:SetNoDraw(true)
    local s = batonJeu:LookupSequence("reference")
    if s and s >= 0 then batonJeu:ResetSequence(s) batonJeu:SetPlaybackRate(0) end
    return batonJeu
end
local mJ, echJ, decJ, angJ = Matrix(), Vector(), Vector(0, 0, -KONGO_CENTRE), Angle()

--- dessine le baton : centre `pos`, axe `ang:Forward()`, longueur `L`, rayon `rad` ; lueur 0..1 = l'or d'Enma
-- qui court sur le fut (il est vivant), additive par-dessus.
function S.DessinerBaton(pos, ang, L, rad, lueur)
    rad = rad or 2.2
    local f = ang:Forward()
    local bj = BatonJeu()
    if bj then
        -- l'axe +Z du modele sur l'axe du baton : tangage + 90 (le haut prend la place de l'avant)
        local a = f:Angle()
        angJ:SetUnpacked(a.p + 90, a.y, 0)
        mJ:Identity()
        echJ:SetUnpacked(rad / KONGO_RAYON, rad / KONGO_RAYON, L / KONGO_LONG)
        mJ:Scale(echJ)
        mJ:Translate(decJ)
        bj:SetPos(pos)
        bj:SetAngles(angJ)
        bj:EnableMatrix("RenderMultiply", mJ)
        bj:InvalidateBoneCache()
        bj:SetupBones()
        bj:DrawModel()
        if lueur and lueur > 0.01 then
            local k = Clamp(lueur, 0, 1)
            render.SetMaterial(MAT_HALO)
            render.DrawBeam(pos - f * (L * 0.5), pos + f * (L * 0.5), rad * 7, 0, 1, Col(255 * k, 165 * k, 55 * k, 255))
        end
        return
    end
    local fut, emb = Maillages()
    -- l'eclairage du monde a cet endroit : un maillage Lua garde sinon l'eclairage du dernier objet dessine (banc e2
    -- du 29/11 : baton tout orange dans la passe translucide)
    local lc = render.GetLightColor(pos)
    local lr, lg, lb = math.min(lc.x, 1.2), math.min(lc.y, 1.2), math.min(lc.z, 1.2)
    render.SetLightingOrigin(pos)
    render.ResetModelLighting(lr * 0.55, lg * 0.55, lb * 0.55)
    render.SetModelLighting(BOX_TOP, lr * 1.1, lg * 1.1, lb * 1.1)
    render.SetLocalModelLights()
    -- fut
    mB:Identity() mB:SetTranslation(pos) mB:SetAngles(ang) echB:SetUnpacked(L, rad, rad) mB:Scale(echB)
    cam.PushModelMatrix(mB, true)
    render.SetMaterial(MAT_FUT) fut:Draw()
    cam.PopModelMatrix()
    -- embouts
    render.SetMaterial(MAT_BAGUE)
    for s = -1, 1, 2 do
        angE:Set(ang)
        if s < 0 then angE:RotateAroundAxis(ang:Up(), 180) end
        mB:Identity() mB:SetTranslation(pos + f * (s * L * 0.5)) mB:SetAngles(angE)
        echB:SetUnpacked(rad, rad, rad) mB:Scale(echB)
        cam.PushModelMatrix(mB, true) emb:Draw() cam.PopModelMatrix()
    end
    -- l'or vivant : un faisceau de lumiere doree le long du fut (un voile de maillage additif ne se dose ni par
    -- SetBlend ni par SetColorModulation : bancs e1-e3 du 29/11, baton tout orange)
    if lueur and lueur > 0.01 then
        local k = Clamp(lueur, 0, 1)
        render.SetMaterial(MAT_HALO)
        render.DrawBeam(pos - f * (L * 0.5), pos + f * (L * 0.5), rad * 7, 0, 1, Col(255 * k, 165 * k, 55 * k, 255))
    end
end

-- le baton tenu par Enma (main droite). Prise mesuree au banc de l'atelier : l'axe avant de anim_attachment_RH suit
-- les doigts (~53 deg), le baton suit l'axe du poing ; tenu au tiers (centre decale de `decale` x L vers le bout).
S.PRISE_BATON = { p = -53.13, y = 0, r = 0, L = 100, decale = 0.12, rad = 1.9 }
local angB = Angle()
--- rend le centre, l'angle et la longueur du baton en main (nil si le modele n'a pas la main)
function S.PoseBatonEnMain(m, echelle)
    if not IsValid(m) then return end
    local id = m.ArkSingeRH
    if id == nil then id = m:LookupAttachment("anim_attachment_RH") or 0 m.ArkSingeRH = id end
    if id <= 0 then return end
    local a = m:GetAttachment(id)
    if not a then return end
    local P = S.PRISE_BATON
    angB:Set(a.Ang)
    angB:RotateAroundAxis(angB:Up(), P.y)
    angB:RotateAroundAxis(angB:Right(), P.p)
    angB:RotateAroundAxis(angB:Forward(), P.r)
    local L = P.L * (echelle or 1)
    return a.Pos + angB:Forward() * (L * P.decale), angB, L
end
function S.BatonEnMain(m, echelle, lueur)
    local c, ang, L = S.PoseBatonEnMain(m, echelle)
    if c then S.DessinerBaton(c, ang, L, S.PRISE_BATON.rad * (echelle or 1), lueur) end
    return c, ang, L
end

-- ── trainee d'or du baton (surface entre la mi-longueur et le bout, sur les dernieres images) ─────────────────
local function NouvelleTrainee() return { pts = {}, n = 0 } end
S.NouvelleTrainee = NouvelleTrainee
--- note la position du baton (deux trainees : une par moitie)
function S.TraineeNoter(T, c, f, L, now)
    local pts = T.pts
    local e = pts[#pts + 1] or {}
    e.t = now
    e.a1 = c + f * (L * 0.24) e.b1 = c + f * (L * 0.5)
    e.a2 = c - f * (L * 0.24) e.b2 = c - f * (L * 0.5)
    pts[#pts + 1] = e
    while #pts > 14 do table.remove(pts, 1) end
end
--- dessine les trainees ; force 0..1 (vitesse du coup)
function S.TraineeDessiner(T, now, duree, force, r, g, b)
    r, g, b = r or 120, g or 118, b or 112   -- v5 : une strie d'air pale (l'or faisait « sort »)
    local pts = T.pts
    -- on oublie les points trop vieux
    while pts[1] and now - pts[1].t > duree do table.remove(pts, 1) end
    local n = #pts
    if n < 2 or force <= 0.02 then return end
    render.SetMaterial(MAT_SILLAGE)
    for moitie = 1, 2 do
        mesh.Begin(MATERIAL_QUADS, n - 1)
        for i = 1, n - 1 do
            local p0, p1 = pts[i], pts[i + 1]
            local k0 = Clamp(1 - (now - p0.t) / duree, 0, 1) * force
            local k1 = Clamp(1 - (now - p1.t) / duree, 0, 1) * force
            local a0, b0 = moitie == 1 and p0.a1 or p0.a2, moitie == 1 and p0.b1 or p0.b2
            local a1, b1 = moitie == 1 and p1.a1 or p1.a2, moitie == 1 and p1.b1 or p1.b2
            -- additif : la couleur elle-meme s'eteint (bord interieur noir, bout dore qui s'efface avec l'age)
            mesh.Position(a0) mesh.Color(0, 0, 0, 255) mesh.TexCoord(0, 0, 0) mesh.AdvanceVertex()
            mesh.Position(b0) mesh.Color(r * k0, g * k0, b * k0, 255) mesh.TexCoord(0, 1, 0) mesh.AdvanceVertex()
            mesh.Position(b1) mesh.Color(r * k1, g * k1, b * k1, 255) mesh.TexCoord(0, 1, 1) mesh.AdvanceVertex()
            mesh.Position(a1) mesh.Color(0, 0, 0, 255) mesh.TexCoord(0, 0, 1) mesh.AdvanceVertex()
        end
        mesh.End()
    end
end

-- ════════════════════════════════════════════════════════════════════════════════════════════════════════════════
--  MODE ERMITE SINGE : l'eveil, les flammes d'or, les images d'esquive
-- ════════════════════════════════════════════════════════════════════════════════════════════════════════════════
S.porteurs = S.porteurs or {}   -- ply -> { t0 = instant du jaillissement, emis, eclat, images }
local P = S.porteurs
local prochainScan = 0

local function Liberer(ply)
    local E = P[ply]
    if E and IsValid(E.copie) then E.copie:Remove() end
    P[ply] = nil
end

hook.Add("Think", "ArkSinge_Porteurs", function()
    local now = CurTime()
    if now < prochainScan then return end
    prochainScan = now + 0.2
    for ply in pairs(P) do
        if not IsValid(ply) or not ply:Alive() or not ply:GetNW2Bool(S.NW_MODE, false) or ply:IsDormant() then
            Liberer(ply)
        end
    end
    for _, ply in player.Iterator() do
        if not ply:IsDormant() then
            if not P[ply] and ply:Alive() and ply:GetNW2Bool(S.NW_MODE, false) then
                P[ply] = { t0 = ply:GetNW2Float(S.NW_MODE_T0, now), emis = 0, eclat = 0, images = {}, jailli = false }
            end
        end
    end
end)

-- les os d'ou montent les flammes (epaules, bras, mains, dos)
local OS_FLAMMES = { "ValveBiped.Bip01_Spine2", "ValveBiped.Bip01_Spine4", "ValveBiped.Bip01_L_UpperArm",
    "ValveBiped.Bip01_R_UpperArm", "ValveBiped.Bip01_L_Forearm", "ValveBiped.Bip01_R_Forearm",
    "ValveBiped.Bip01_L_Hand", "ValveBiped.Bip01_R_Hand", "ValveBiped.Bip01_L_Clavicle", "ValveBiped.Bip01_R_Clavicle" }

local function PosOs(ply, nom)
    ply.ArkSingeOs = ply.ArkSingeOs or {}
    local i = ply.ArkSingeOs[nom]
    if i == nil then i = ply:LookupBone(nom) or -1 ply.ArkSingeOs[nom] = i end
    if i < 0 then return nil end
    local m = ply:GetBoneMatrix(i)
    return m and m:GetTranslation()
end

-- le jaillissement de l'eveil (une fois)
local function Jaillir(ply, E)
    local pos = ply:GetPos()
    local em = Em(pos)
    S.Eclair(pos + UP * 50, 190, 0.3, 255, 200, 110, 200, 280)
    S.Anneau(pos + UP * 3, UP, 40, 560, 0.7, 255, 190, 90, 255)
    S.Anneau(pos + UP * 5, UP, 20, 300, 0.45, 255, 230, 170, 255)
    S.LueurSol(pos + UP * 1.5, 360, 1.0, 255, 150, 50, 180)
    S.Lumiere(pos + UP * 50, 520, 0.6, 4)
    if em then
        for _ = 1, 28 do Poussiere(em, pos + Vector(Rand(-20, 20), Rand(-20, 20), 4), 34, 420, 1.4, 90, Rand(5, 40)) end
        for _ = 1, 22 do Eclat(em, pos + Vector(Rand(-40, 40), Rand(-40, 40), 4), 220, 1.3) end
        -- des langues d'or qui montent en gerbe (petites et nombreuses : 40 grosses flammes faisaient une boule de
        -- feu de katon, banc fv1)
        for _ = 1, 30 do
            local a = Rand(0, 2 * pi)
            local r = Rand(6, 20)
            local p = em:Add(MAT_FLAMME, pos + Vector(cos(a) * r, sin(a) * r, Rand(0, 50)))
            if p then
                p:SetVelocity(Vector(cos(a) * 30, sin(a) * 30, Rand(260, 460)))
                p:SetDieTime(Rand(0.35, 0.55))
                p:SetStartAlpha(200) p:SetEndAlpha(0)
                p:SetStartSize(Rand(7, 12)) p:SetEndSize(2)
                p:SetStartLength(Rand(30, 60)) p:SetEndLength(10)
                p:SetColor(255, math.random(200, 235), math.random(90, 140))
                p:SetAirResistance(60)
            end
        end
        for _ = 1, 30 do Braise(em, pos + Vector(Rand(-30, 30), Rand(-30, 30), Rand(0, 60)), 300, 1.1, 3) end
    end
    util.Decal("Scorch", pos + UP * 8, pos - UP * 16, ply)
end

net.Receive("ArkSinge_Eclat", function()
    local ply = net.ReadEntity()
    local force = net.ReadUInt(4) / 15
    local esquive = net.ReadBool()
    local E = IsValid(ply) and P[ply]
    if not E then return end
    E.eclat = max(E.eclat, force)
    local em = Em(ply:GetPos())
    if esquive then
        -- une image de lui reste ou il etait, glisse d'un pas et s'efface (il n'y etait deja plus)
        local de = IsValid(ply) and ply:GetPos() or vector_origin
        local cote = ply:GetRight() * (math.random(0, 1) == 0 and -1 or 1)
        E.images[#E.images + 1] = { pos = Vector(de), dir = cote, t = CurTime(), seq = ply:GetSequence(), cycle = ply:GetCycle(),
            yaw = ply:GetRenderAngles().y }
        if #E.images > 3 then table.remove(E.images, 1) end
        if em and not S.FxPret then for _ = 1, 8 do Flamme(em, de + Vector(Rand(-10, 10), Rand(-10, 10), Rand(10, 60)), cote * -80 + UP * 60, 10, 0.4) end end
    elseif em and not S.FxPret then
        -- un coup porte : la main s'embrase
        local h = PosOs(ply, "ValveBiped.Bip01_R_Hand") or ply:WorldSpaceCenter()
        for _ = 1, 10 do Flamme(em, h + VectorRand() * 4, VectorRand() * 60 + UP * 50, Rand(8, 13), 0.35) end
    end
end)

local function DessinerImages(ply, E, now)
    if #E.images == 0 then return end
    if not IsValid(E.copie) then
        E.copie = ClientsideModel(ply:GetModel(), RENDERGROUP_TRANSLUCENT)
        if not IsValid(E.copie) then return end
        E.copie:SetNoDraw(true)
    end
    local m = E.copie
    if m:GetModel() ~= ply:GetModel() then m:SetModel(ply:GetModel()) end
    render.SuppressEngineLighting(true)
    render.MaterialOverride(MAT_IMAGE)
    for i = #E.images, 1, -1 do
        local im = E.images[i]
        local x = (now - im.t) / 0.5
        if x >= 1 then
            table.remove(E.images, i)
        else
            -- l'image se detache d'un pas de cote (elle ne recouvre pas le corps : banc m1) et s'eteint
            m:SetPos(im.pos + im.dir * (22 + 46 * Sortie(x)))
            m:SetAngles(Angle(0, im.yaw, 0))
            m:SetSequence(im.seq)
            m:SetCycle(im.cycle)
            m:SetupBones()
            local k = (1 - x) ^ 1.5
            render.SetColorModulation(0.9 * k, 0.5 * k, 0.12 * k)
            render.SetBlend(0.6 * k)
            m:DrawModel()
        end
    end
    render.MaterialOverride(nil)
    render.SetBlend(1)
    render.SetColorModulation(1, 1, 1)
    render.SuppressEngineLighting(false)
end

-- ── L'AME D'ENMA (04/12/2026, Slayn : « quand on active le mode ermite, une sorte d'Enma qui apparait, leger,
-- derriere nous, comme son ame, puis qui disparait en fondu tres tranquillement, en or, comme sur l'image ») ─────
-- Enma se dresse derriere le lanceur pendant le geste d'eveil, dore et translucide (ses propres textures, additives,
-- teintees d'or : on voit ses traits, pas un aplat), le baton en main ; il brille a l'eclat puis s'efface lentement.
-- Temps en s autour de l'eclat de l'eveil (x = 0) ; reglable au banc par S.AME.
S.AME = S.AME or {
    mdl = "models/slayn/arkaia/arkaia_ermite_singe/arkaia_ermite_singe_enma.mdl",
    -- debout, bras le long du corps (ses sequences de jeu sont des coups qui se deplacent : on part de sa pose de
    -- reference et on baisse les bras), le baton dans la main droite ; criniere et queue tombent (S.ChainesEnma)
    seq = "reference", cycle = 0, echelle = 1.5,
    -- rotations des bras autour de leur epaule, dans le repere du modele (ManipulateBoneAngles ne prend pas sur ce
    -- modele : on tourne les matrices dans BuildBonePositions, voir BrasAme)
    bras = { { "r upperarm", Angle(0, 0, 60) }, { "l upperarm", Angle(0, 0, -60) } },
    recul = 46, cote = 0, z = 0,                     -- derriere le lanceur (u), decale de cote, en hauteur
    entree = -1.1, plein = -0.15, tenue = 1.3, fin = 4.3,
    or_r = 1.0, or_g = 0.70, or_b = 0.28,            -- teinte d'or des textures
    traits = 0.75,                                   -- force de ses textures (faces de devant seules)
    voile = 0.14,                                    -- voile d'or uni par-dessus : tout le corps se voit, jambes comprises
    cercle = 150, cercle_r = 62, cercle_h = 0.6,     -- anneau d'or dans son dos (alpha, rayon a l'echelle 1, hauteur buste->tete)
    poussiere = 35,                                  -- grains d'or par seconde qui se detachent de lui
    baton = true, baton_L = 175, baton_rad = 3.2,
    baton_axe = { 0.95, 0.42, -0.08 },               -- axe du baton : haut, cote (vers sa main), avant
    baton_prise = 0.22,                              -- la main tient le baton a ce tiers (vers le bas)
    baton_voile = 1,                                 -- voile du baton (x voile) : 1 = rendu valide par Slayn le 04/12
}
local ames = {}   -- modele -> { m = ClientsideModel fantome, off = decalage du corps a l'origine }
-- les bras de l'ame : chaque os de la liste (et tout ce qui en descend) tourne autour de son pivot, dans le repere du
-- modele. Liste : ent.ArkAmeBras (banc) sinon S.AME.bras.
local mRot, mInv = Matrix(), Matrix()
local function BrasAme(ent, nb)
    local liste = ent.ArkAmeBras or (S.AME and S.AME.bras)
    if not liste or #liste == 0 then return end
    local sous = ent.ArkAmeSous
    if not sous or sous.liste ~= liste then
        sous = { liste = liste }
        for _, e in ipairs(liste) do
            local b = ent:LookupBone(e[1])
            if b then
                local t, dans = { b }, { [b] = true }
                for i = b + 1, nb - 1 do
                    local p = ent:GetBoneParent(i)
                    if p and p >= 0 and dans[p] then dans[i] = true t[#t + 1] = i end
                end
                sous[e[1]] = t
            end
        end
        ent.ArkAmeSous = sous
    end
    mRot:Identity()
    mRot:SetAngles(ent:GetAngles())
    mInv = mRot:GetInverseTR()
    for _, e in ipairs(liste) do
        local t = sous[e[1]]
        local mt = t and ent:GetBoneMatrix(t[1])
        if mt then
            local piv = mt:GetTranslation()
            local R = Matrix()
            R:Translate(piv)
            R = R * mRot
            R:Rotate(e[2])
            R = R * mInv
            R:Translate(-piv)
            for _, i in ipairs(t) do
                local m2 = ent:GetBoneMatrix(i)
                if m2 then ent:SetBoneMatrix(i, R * m2) end
            end
        end
    end
end
function S.BrasAme(m)
    if IsValid(m) and not m.ArkAmeBrasCb then m.ArkAmeBrasCb = m:AddCallback("BuildBonePositions", BrasAme) end
end
local function Fantome(mdl)
    local f = ames[mdl]
    if f ~= nil then return f or nil end
    if not file.Exists(mdl, "GAME") then ames[mdl] = false return nil end
    local m = ClientsideModel(mdl, RENDERGROUP_TRANSLUCENT)
    if not IsValid(m) then ames[mdl] = false return nil end
    m:SetNoDraw(true)
    -- chaque materiau du modele devient son double additif : ses traits restent, le noir devient transparent ;
    -- et un double « profondeur » (alphatest, opaque) pour la passe qui ne garde que ses faces de devant
    local add, prof = {}, {}
    for i, nom in ipairs(m:GetMaterials()) do
        local src = Material(nom)
        local t = src and not src:IsError() and src:GetTexture("$basetexture")
        local tex = (t and not t:IsError()) and t:GetName() or "models/debug/debugwhite"
        local id = "ArkSingeAme_" .. util.CRC(mdl .. "#" .. i)
        CreateMaterial(id, "VertexLitGeneric", {
            ["$basetexture"] = tex, ["$additive"] = "1", ["$model"] = "1",
        })
        local idp = "ArkSingeAmeP_" .. util.CRC(mdl .. "#" .. i)
        CreateMaterial(idp, "VertexLitGeneric", {
            ["$basetexture"] = tex, ["$alphatest"] = "1", ["$alphatestreference"] = "0.4", ["$model"] = "1",
        })
        add[i], prof[i] = "!" .. id, "!" .. idp
        m:SetSubMaterial(i - 1, add[i])
    end
    if mdl ~= S.MDL_KONGO then
        if S.ChainesEnma then S.ChainesEnma(m) end
        S.BrasAme(m)
    end
    f = { m = m, add = add, prof = prof }
    ames[mdl] = f
    return f
end
-- la pose : une image de sa sequence ; ses sequences se deplacent (racine du jeu), on recentre son buste sur le point
-- voulu (decalage mesure une fois, le modele a l'origine)
local function Poser(f, A)
    local m = f.m
    if f.seq ~= A.seq or f.cycle ~= A.cycle or f.ech ~= A.echelle then
        f.seq, f.cycle, f.ech = A.seq, A.cycle, A.echelle
        m:SetModelScale(A.echelle, 0)
        local s = m:LookupSequence(A.seq)
        if not s or s < 0 then s = 0 end
        m:ResetSequence(s)
        m:SetCycle(A.cycle)
        m:SetPlaybackRate(0)
        m:SetPos(vector_origin)
        m:SetAngles(angle_zero)
        m:InvalidateBoneCache()
        m:SetupBones()
        f.osBuste = m:LookupBone("spine1") or m:LookupBone("ValveBiped.Bip01_Spine")
        f.osMain = m:LookupBone("r hand") or m:LookupBone("ValveBiped.Bip01_R_Hand")
        f.osTete = m:LookupBone("head") or m:LookupBone("ValveBiped.Bip01_Head1")
        f.nOs = m:GetBoneCount()
    end
end
local angAme, posAme = Angle(), Vector()
local mBA, echBA, decBA = Matrix(), Vector(), Vector(0, 0, -60.4)
local function AlphaAme(A, x)
    if x < A.entree or x > A.fin then return 0 end
    if x < A.plein then return Doux((x - A.entree) / (A.plein - A.entree)) end
    if x < A.tenue then return 1 end
    return 1 - Doux((x - A.tenue) / (A.fin - A.tenue))
end
local function DessinerAme(ply, E, now, x, em)
    local A = S.AME
    local k = AlphaAme(A, x)
    if k <= 0.003 then return end
    local f = Fantome(A.mdl) or Fantome(S.MODELE)
    if not f then return end
    Poser(f, A)
    local m = f.m
    local yaw = ply:GetRenderAngles().y
    angAme:SetUnpacked(0, yaw, 0)
    local fwd, droite = angAme:Forward(), angAme:Right()
    -- il se dresse : monte un peu en apparaissant
    local monte = (1 - Doux((x - A.entree) / (A.plein - A.entree + 0.4))) * 18
    posAme:Set(ply:GetPos())
    posAme:Add(fwd * -A.recul)
    posAme:Add(droite * A.cote)
    posAme.z = posAme.z + A.z - monte
    -- son buste exactement sur le point voulu : on pose, on lit l'os du buste, on corrige (chaque image : le decalage
    -- mesure une fois au repos etait faux, prise a3)
    m:SetPos(posAme)
    m:SetAngles(angAme)
    m:InvalidateBoneCache()
    m:SetupBones()
    local bb = f.osBuste and f.osBuste >= 0 and m:GetBoneMatrix(f.osBuste)
    if bb then
        local d = bb:GetTranslation() - posAme
        d.z = 0
        local l2 = d:LengthSqr()
        if l2 > 1 and l2 < 640000 then
            m:SetPos(posAme - d)
            m:InvalidateBoneCache()
            m:SetupBones()
        end
    end
    -- eclat de l'eveil : il s'illumine
    local eclat = max(0, 1 - abs(x) / 0.35) * 0.8 + E.eclat * 0.3
    local g = k * (0.85 + eclat)
    render.SuppressEngineLighting(true)
    render.SetLightingOrigin(posAme)
    render.ResetModelLighting(0.55, 0.55, 0.55)
    render.SetModelLighting(BOX_TOP, 1.25, 1.25, 1.25)
    render.SetModelLighting(BOX_FRONT, 0.9, 0.9, 0.9)
    render.SetModelLighting(BOX_BOTTOM, 0.25, 0.25, 0.25)
    -- 0. sa profondeur seule (aucune couleur) : ensuite seules ses faces de devant s'ajoutent. Sans elle, gilet sur
    -- corps et criniere sur tete s'additionnaient et le coeur saturait en un bloc jaune sans traits (prises a3, a4).
    if A.profondeur ~= false then
        for i = 1, #f.prof do m:SetSubMaterial(i - 1, f.prof[i]) end
        render.OverrideColorWriteEnable(true, false)
        m:DrawModel()
        render.OverrideColorWriteEnable(false, false)
        for i = 1, #f.add do m:SetSubMaterial(i - 1, f.add[i]) end
    end
    -- 1. ses traits (ses textures, additives, teintees d'or ; adoucis : le gilet clair saturait)
    local gt = g * (A.traits or 1)
    render.SetColorModulation(A.or_r * gt, A.or_g * gt, A.or_b * gt)
    m:DrawModel()
    -- 2. un voile d'or uni par-dessus : le corps de lumiere
    render.MaterialOverride(MAT_IMAGE)
    local v = A.voile * k * (1 + 1.5 * eclat)
    render.SetColorModulation(1.0 * v, 0.62 * v, 0.18 * v)
    m:DrawModel()
    render.MaterialOverride(nil)
    -- 3. le baton dans sa main, du meme or
    if A.baton then
        local b = Fantome(S.MDL_KONGO)
        local mt = f.osMain and f.osMain >= 0 and m:GetBoneMatrix(f.osMain)
        if b and mt then
            local ax = Vector(A.baton_axe[3], -A.baton_axe[2], A.baton_axe[1])   -- avant, gauche(-droite), haut
            ax:Rotate(angAme)
            ax:Normalize()
            local L, rad = A.baton_L, A.baton_rad
            local c = mt:GetTranslation() + ax * (L * (0.5 - A.baton_prise))
            local a = ax:Angle()
            local bm = b.m
            mBA:Identity()
            echBA:SetUnpacked(rad / 3.1, rad / 3.1, L / 123.7)
            mBA:Scale(echBA)
            mBA:Translate(decBA)
            bm:SetPos(c)
            bm:SetAngles(Angle(a.p + 90, a.y, 0))
            bm:EnableMatrix("RenderMultiply", mBA)
            bm:InvalidateBoneCache()
            bm:SetupBones()
            render.SetColorModulation(A.or_r * gt, A.or_g * gt, A.or_b * gt)
            bm:DrawModel()
            -- son bois est sombre : sans un voile plus fort, seuls ses embouts dores se voyaient (prise a5)
            local vb = v * (A.baton_voile or 3)
            render.MaterialOverride(MAT_IMAGE)
            render.SetColorModulation(1.0 * vb, 0.62 * vb, 0.18 * vb)
            bm:DrawModel()
            render.MaterialOverride(nil)
        end
    end
    render.SetColorModulation(1, 1, 1)
    render.SuppressEngineLighting(false)
    -- 4. sa lueur : un halo d'or doux derriere le buste, plus fort a l'eclat
    local tete = f.osTete and f.osTete >= 0 and m:GetBoneMatrix(f.osTete)
    local hb = tete and tete:GetTranslation() or (posAme + UP * 110 * A.echelle)
    local cb = LerpVector(0.45, posAme + UP * 20, hb)
    render.SetMaterial(MAT_LUEUR)
    render.DrawSprite(cb, 300 * A.echelle, 380 * A.echelle, Col(255, 170, 60, (30 + 90 * eclat) * k))
    -- 5. le cercle d'or derriere lui (l'image de Slayn), a hauteur du buste
    -- un anneau vertical dans son dos (plan perpendiculaire a son regard), centre entre buste et tete, qui s'ouvre en
    -- apparaissant : un trait d'or net + un large halo doux, en faisceaux (vu de cote il devient une ellipse)
    if (A.cercle or 0) > 0 then
        local cc = LerpVector(A.cercle_h or 0.6, posAme + UP * 60 * A.echelle, hb) - fwd * (A.cercle_recul or 14)
        local r = (A.cercle_r or 62) * A.echelle * (0.85 + 0.15 * Doux((x - A.entree) / (A.plein - A.entree)))
        local a = A.cercle * k * (1 + 0.8 * eclat)
        local N = 40
        for passe = 1, 2 do
            render.SetMaterial(passe == 1 and MAT_LUEUR or MAT_SILLAGE)
            local lg = passe == 1 and 22 or 2.2
            local c = passe == 1 and Col(255, 165, 55, a * 0.55) or Col(255, 205, 120, a)
            render.StartBeam(N + 1)
            for s = 0, N do
                local t = s / N * math.pi * 2
                render.AddBeam(cc + droite * (math.cos(t) * r) + UP * (math.sin(t) * r), lg, s / N, c)
            end
            render.EndBeam()
        end
    end
    -- 6. une poussiere d'or qui se detache de lui et monte (son ame se defait)
    if em and f.nOs and f.nOs > 0 then
        E.emisAme = (E.emisAme or 0) + FrameTime() * (A.poussiere or 35) * k
        while E.emisAme >= 1 do
            E.emisAme = E.emisAme - 1
            local bm = m:GetBoneMatrix(math.random(0, f.nOs - 1))
            if bm then
                local p = em:Add(MAT_HALO, bm:GetTranslation() + VectorRand() * 5)
                if p then
                    p:SetVelocity(Vector(Rand(-6, 6), Rand(-6, 6), Rand(18, 45)))
                    p:SetDieTime(Rand(1.0, 1.8))
                    p:SetStartAlpha(math.random(150, 220)) p:SetEndAlpha(0)
                    p:SetStartSize(Rand(3, 6)) p:SetEndSize(Rand(1, 2))
                    p:SetColor(255, math.random(185, 215), math.random(90, 130))
                    p:SetAirResistance(30)
                    p:SetGravity(UP * 12)
                    p:SetLighting(false)
                end
            end
        end
    end
end
S.DessinerAme = DessinerAme

hook.Add("PostDrawTranslucentRenderables", "ArkSinge_Mode", function(bDepth, _, bSky3D)
    if not Dessinable(bDepth, bSky3D) then return end
    if next(P) == nil then return end
    local now, ft = CurTime(), FrameTime()
    local eye = EyePos()
    for ply, E in pairs(P) do
        if not IsValid(ply) then continue end
        local pos = ply:GetPos()
        local d2 = eye:DistToSqr(pos)
        if d2 > 3500 * 3500 then continue end
        E.t0 = ply:GetNW2Float(S.NW_MODE_T0, E.t0)
        local x = now - E.t0
        local proche = d2 < 1600 * 1600
        local em = Em(pos)
        E.eclat = max(0, E.eclat - ft * 2)
        if S.FxPret then
            -- v4 : L'EVEIL DU JEU (implosion, colonne, eclat a 1,6 s = S.EVEIL_ECLAT), lance une fois au debut du
            -- geste ; Hiruzen n'a pas d'aura dans le jeu : rien d'autre ensuite que les images d'esquive
            if not E.fxEveil and x < 0 and x > -S.EVEIL_ECLAT - 0.3 then
                E.fxEveil = true
                local p = S.FxSur(S.FX.jaillissement, ply, 1)
                -- arrive en cours de route (entre dans le champ) : on laisse filer, l'effet n'est pas rejoue en retard
                if p and x > -S.EVEIL_ECLAT + 0.4 then p:StopEmission() end
            end
            DessinerAme(ply, E, now, x, proche and em)
            DessinerImages(ply, E, now)
            continue
        end
        if x < 0 then
            -- 1. LE RASSEMBLEMENT : le chakra naturel converge vers lui (avant le jaillissement)
            local k = Clamp(1 + x / 0.62, 0, 1)
            render.SetMaterial(MAT_LUEUR)
            render.DrawQuadEasy(pos + UP * 1.5, UP, 80 + 120 * k, 80 + 120 * k, Col(255, 150, 50, 30 + 110 * k), now * 30)
            E.emis = E.emis + ft * 90
            if em then
                while E.emis >= 1 do
                    E.emis = E.emis - 1
                    local a = Rand(0, 2 * pi)
                    local r = Rand(90, 150)
                    local p0 = pos + Vector(cos(a) * r, sin(a) * r, Rand(0, 90))
                    local p = em:Add(MAT_LUEUR, p0)
                    if p then
                        p:SetVelocity((ply:WorldSpaceCenter() - p0) * Rand(2.2, 2.8))
                        p:SetDieTime(0.38)
                        p:SetStartAlpha(0) p:SetEndAlpha(255)
                        p:SetStartSize(Rand(2, 4)) p:SetEndSize(1)
                        p:SetColor(255, math.random(170, 220), 90)
                    end
                end
            end
        else
            -- 2. LE JAILLISSEMENT (une fois)
            if not E.jailli then
                E.jailli = true
                if x < 0.5 then Jaillir(ply, E) end
            end
            if x < 0.9 then
                -- la colonne de feu d'or qui monte puis se defait
                local k = 1 - Doux(x / 0.9)
                render.SetMaterial(MAT_LUEUR)
                render.DrawSprite(pos + UP * (90 + 60 * x), 100 * k + 24, 380 * k, Col(255, 170, 70, 170 * k))
                render.DrawSprite(pos + UP * 50, 60 * k + 16, 140 * k, Col(255, 225, 170, 200 * k))
            end
            -- 3. LES FLAMMES D'OR qui lechent les epaules et les bras (plus fortes juste apres l'eveil et aux eclats)
            local debit = (x < 1.2 and 110 or 44) * (1 + 2 * E.eclat) * (proche and 1 or 0.3)
            E.emis = E.emis + ft * debit
            if em and E.emis >= 1 then
                local vel = ply:GetVelocity() * 0.6
                while E.emis >= 1 do
                    E.emis = E.emis - 1
                    local o = PosOs(ply, OS_FLAMMES[math.random(#OS_FLAMMES)])
                    if o then
                        Flamme(em, o + VectorRand() * 3, vel + Vector(Rand(-12, 12), Rand(-12, 12), Rand(50, 95)), Rand(8, 13), Rand(0.32, 0.55))
                    end
                end
            end
            -- une braise de temps en temps
            if proche and math.random() < ft * 6 and em then
                Braise(em, ply:WorldSpaceCenter() + VectorRand() * 12, 60, 1.2, 2)
            end
        end
        -- 4. l'ame d'Enma, puis les images d'esquive
        DessinerAme(ply, E, now, x, proche and em)
        DessinerImages(ply, E, now)
    end
end)

-- les yeux : le pigment orange de l'ermite (sprites doux sous les yeux, pas d'aura sur le corps)
hook.Add("PostPlayerDraw", "ArkSinge_Yeux", function(ply)
    local E = P[ply]
    if not E or ARK_KIRI_RENDU then return end
    if CurTime() < E.t0 then return end
    if EyePos():DistToSqr(ply:GetPos()) > 1800 * 1800 then return end
    local id = ply.ArkSingeYeux
    if id == nil then id = ply:LookupAttachment("eyes") or 0 ply.ArkSingeYeux = id end
    if id <= 0 then return end
    local a = ply:GetAttachment(id)
    if not a or EyePos():DistToSqr(a.Pos) < 900 then return end
    render.SetMaterial(MAT_LUEUR)
    local r, f = a.Ang:Right(), a.Ang:Forward()
    local c = Col(255, 120, 30, 150 + 80 * E.eclat)
    render.DrawSprite(a.Pos + r * 1.35 + f * 0.7 - a.Ang:Up() * 0.5, 2.8, 2.2, c)
    render.DrawSprite(a.Pos - r * 1.35 + f * 0.7 - a.Ang:Up() * 0.5, 2.8, 2.2, c)
end)

-- ════════════════════════════════════════════════════════════════════════════════════════════════════════════════
--  LES GESTES DU BATON (v5, 02/12) : Enchainement du Singe — le LANCEUR manie le Kongonyoi
-- ════════════════════════════════════════════════════════════════════════════════════════════════════════════════
-- Le corps du lanceur joue les gestes de Hiruzen (moteur ark_kuchi) ; le baton du jeu joue la MEME sequence, a la meme
-- origine et au meme lacet que le lanceur (les deux sont cales sur l'origine de Hiruzen dans Storm) : il reste dans ses
-- mains. v5 : c'est de la melee, les impacts ne sont plus dessines a heure fixe mais quand le SERVEUR dit qu'un coup a
-- touche (ArkSinge_Coup) : un coup dans le vide ne fait que siffler. Plus d'anneaux ni d'eclairs dores : l'impact du
-- jeu, de la poussiere, des eclats de roche.
S.ench = S.ench or {}
local PLANS = {
    [1] = { plan = S.ENCH_PLAN, fin = S.ENCH_T.fin },
}

local function Retirer(i)
    local E = S.ench[i]
    if E and IsValid(E.baton) then E.baton:Remove() end
    table.remove(S.ench, i)
end

net.Receive("ArkSinge_Geste", function()
    local lanceur = net.ReadEntity()
    local id = net.ReadUInt(3)
    local t0 = net.ReadFloat()
    local portee = net.ReadUInt(12)
    local P = PLANS[id]
    if not IsValid(lanceur) or not P then return end
    S.InscrireGestes()
    -- un nouveau geste du meme lanceur remplace l'ancien
    for i = #S.ench, 1, -1 do if S.ench[i].lanceur == lanceur then Retirer(i) end end
    local E = { lanceur = lanceur, id = id, plan = P.plan, fin = P.fin, t0 = t0, portee = portee,
        trainee = NouvelleTrainee(), force = 0 }
    -- Enma devient le baton dans la main du lanceur
    if file.Exists(S.MDL_KONGO, "GAME") then
        local m = ClientsideModel(S.MDL_KONGO, RENDERGROUP_OPAQUE)
        if IsValid(m) then
            m:SetNoDraw(true)
            E.baton = m
            E.bout, E.pied = m:LookupBone("kongo_bout_up01"), m:LookupBone("kongo_bout_down01")
        end
    end
    S.Fumee(lanceur:GetPos() + UP * 50 + lanceur:GetForward() * 14, 1.25, 22, 14)
    S.ench[#S.ench + 1] = E
end)

-- le geste coupe (premier coup dans le vide, lanceur interrompu) : le baton redevient Enma tout de suite
net.Receive("ArkSinge_GesteFin", function()
    local lanceur = net.ReadEntity()
    local t = net.ReadFloat()
    for _, E in ipairs(S.ench) do
        if E.lanceur == lanceur and not E.coupe then
            E.coupe = true
            E.fin = min(E.fin, t - E.t0 + 0.12)
        end
    end
end)

-- le geste du plan a l'instant x (s depuis le lancer) : nom de la sequence et cycle
local function GestePlan(plan, x)
    local k = 1
    for i = 1, #plan do if x >= plan[i].debut then k = i end end
    local p = plan[k]
    return p.anim, Clamp((x - p.debut) / (S.ANIMS_HIRUZEN[p.anim] or 1), 0, 0.999)
end

-- LES IMPACTS (envoyes par le serveur quand un coup touche) :
-- 1 coup, 2 coup lourd, 3 coup montant (au sol), 4 ecrasement (au sol), 5 allonge qui touche,
-- 6 cible ecrasee contre un mur (dir = normale du mur), 7 bout du baton qui bute sur un mur (dir = normale)
local angI = Angle()
local function AngleNormale(n)
    -- un effet du jeu « au sol » (haut = +Z) pose sur une surface de normale n
    angI:Set(n:Angle())
    angI.p = angI.p + 90
    return angI
end
function S.Impact(pos, dir, genre, ent)
    local em = Em(pos)
    if not em then return end
    if genre == 1 or genre == 2 then
        S.FxPos(genre == 2 and S.FX.impact_fort or S.FX.impact, pos - dir * 8, (-dir):Angle(), genre == 2 and 1 or 0.8)
        for _ = 1, genre == 2 and 6 or 3 do Poussiere(em, pos + VectorRand() * 6, 10, 90, 0.5, 45, Rand(0, 30)) end
        if genre == 2 and IsValid(ent) then
            -- le coup lourd souleve la poussiere a ses pieds
            local p = ent:GetPos()
            for _ = 1, 8 do Poussiere(em, p + Vector(Rand(-16, 16), Rand(-16, 16), 3), 16, 150, 0.9, 55, Rand(6, 30)) end
        end
    elseif genre == 3 then
        -- le coup montant : le sol creve sous la cible
        S.FxPos(S.FX.impact_fort, pos + UP * 40 - dir * 8, (-dir):Angle(), 1)
        for _ = 1, 18 do Poussiere(em, pos + Vector(Rand(-22, 22), Rand(-22, 22), 4), 26, 200, 1.3, 80, Rand(30, 110)) end
        for _ = 1, 18 do Eclat(em, pos + Vector(Rand(-16, 16), Rand(-16, 16), 6), 240, 1.4) end
    elseif genre == 4 then
        -- L'ECRASEMENT : le choc au sol du jeu (cratere, roches), poussiere qui roule
        S.FxPos(S.FX.choc_sol, pos + UP * 2, angle_zero, 1)
        S.FxPos(S.FX.impact_fort, pos + UP * 24, (-dir):Angle(), 1.1)
        for _ = 1, 34 do Poussiere(em, pos + Vector(Rand(-36, 36), Rand(-36, 36), 4), 40, 380, 1.8, 105, Rand(6, 44)) end
        for _ = 1, 30 do Eclat(em, pos + Vector(Rand(-26, 26), Rand(-26, 26), 6), 300, 1.5) end
        util.ScreenShake(pos, 8, 20, 0.6, 700)
    elseif genre == 5 then
        -- l'allonge touche : impact fort, l'air pousse la poussiere autour
        S.FxPos(S.FX.impact_fort, pos - dir * 10, (-dir):Angle(), 1.2)
        for _ = 1, 12 do Poussiere(em, pos + VectorRand() * 10, 18, 220, 0.8, 60, Rand(-20, 40)) end
        util.ScreenShake(pos, 5, 18, 0.4, 500)
    elseif genre == 6 then
        -- contre le mur : le choc du jeu pose sur le mur, eclats et poussiere qui en tombent
        S.FxPos(S.FX.choc_sol, pos + dir * 2, AngleNormale(dir), 0.8)
        S.FxPos(S.FX.impact_fort, pos + dir * 12, dir:Angle(), 1.2)
        for _ = 1, 20 do Poussiere(em, pos + dir * 10 + VectorRand() * 18, 24, 160, 1.4, 90, Rand(-40, 20)) end
        for _ = 1, 22 do
            local p = em:Add(ECLATS[math.random(#ECLATS)], pos + dir * 6 + VectorRand() * 10)
            if p then
                p:SetVelocity((dir + VectorRand() * 0.6):GetNormalized() * Rand(120, 320))
                p:SetDieTime(Rand(0.9, 1.6))
                p:SetStartAlpha(255) p:SetEndAlpha(255)
                local t = Rand(1.6, 4.2)
                p:SetStartSize(t) p:SetEndSize(t)
                p:SetRoll(Rand(0, 360)) p:SetRollDelta(Rand(-8, 8))
                p:SetColor(120, 110, 100)
                p:SetGravity(UP * -600)
                p:SetCollide(true) p:SetBounce(0.25)
                p:SetLighting(true)
            end
        end
        util.ScreenShake(pos, 7, 20, 0.5, 600)
    elseif genre == 7 then
        S.FxPos(S.FX.impact, pos + dir * 4, dir:Angle(), 0.7)
        for _ = 1, 8 do Poussiere(em, pos + dir * 6, 12, 80, 0.8, 70, Rand(-10, 20)) end
    end
end

net.Receive("ArkSinge_Coup", function()
    local pos = net.ReadVector()
    local dir = net.ReadNormal()
    local genre = net.ReadUInt(4)
    local ent = net.ReadEntity()
    S.Impact(pos, dir, genre, ent)
end)

-- le baton du jeu (opaque) : meme geste que le lanceur, a son origine et a son lacet
local angL = Angle()
hook.Add("PostDrawOpaqueRenderables", "ArkSinge_EnchBaton", function(bDepth, bSky, ciel3d)
    if bDepth or ciel3d or (bSky and render.GetRenderTarget()) or ARK_KIRI_RENDU then return end
    local n = #S.ench
    if n == 0 then return end
    local now = CurTime()
    for i = n, 1, -1 do
        local E = S.ench[i]
        local x = now - E.t0
        local L = E.lanceur
        if x > E.fin + 0.3 or not IsValid(L) then
            Retirer(i)
            continue
        end
        if x < 0 then continue end
        -- la fin : le baton redevient Enma, qui s'en va dans la fumee
        if x > E.fin - 0.12 and not E.rentre then
            E.rentre = true
            S.Fumee(E.centre or L:GetPos() + UP * 50, 1.25, 22, 12)
        end
        local m = E.baton
        if IsValid(m) and not E.rentre then
            local seq, c = GestePlan(E.plan, x)
            local sid = m:LookupSequence(seq)
            if sid and sid >= 0 and m:GetSequence() ~= sid then m:ResetSequence(sid) end
            m:SetPlaybackRate(0)
            m:SetCycle(c)
            m:SetPos(L:GetPos())
            local yaw = L:GetRenderAngles().y
            angL:SetUnpacked(0, yaw, 0)
            m:SetAngles(angL)
            m:InvalidateBoneCache()
            m:SetupBones()
            local pa, pb
            if E.bout and E.pied and E.bout >= 0 and E.pied >= 0 then
                local a, b = m:GetBoneMatrix(E.bout), m:GetBoneMatrix(E.pied)
                if a and b then pa, pb = a:GetTranslation(), b:GetTranslation() end
            end
            m:DrawModel()
            -- les deux bouts : trainee (force = vitesse du bout)
            if pa then
                local f = pa - pb
                local lg = f:Length()
                if lg > 1 then
                    f:Mul(1 / lg)
                    E.centre = (pa + pb) * 0.5
                    local v = E.pBout and pa:Distance(E.pBout) / max(FrameTime(), 0.005) or 0
                    E.pBout = pa
                    E.force = Lerp(0.4, E.force, Clamp((v - 200) / 900, 0, 1))
                    S.TraineeNoter(E.trainee, E.centre, f, lg, now)
                end
            end
        end
    end
end)

hook.Add("PostDrawTranslucentRenderables", "ArkSinge_Ench", function(bDepth, _, bSky3D)
    if not Dessinable(bDepth, bSky3D) then return end
    local now = CurTime()
    for _, E in ipairs(S.ench) do
        if not E.rentre then S.TraineeDessiner(E.trainee, now, 0.12, E.force) end
    end
end)

-- ════════════════════════════════════════════════════════════════════════════════════════════════════════════════
--  LE SCEAU ET LA FUMEE D'INVOCATION D'ENMA (sub_invocation_enma.lua l'envoie juste avant qu'Enma surgisse)
-- ════════════════════════════════════════════════════════════════════════════════════════════════════════════════
S.sceaux = S.sceaux or {}
net.Receive("ArkEnma_Sceau", function()
    local p = net.ReadVector()
    -- v4 : la fumee du jeu (Enma qui se change, a sa taille) ; sans les PCF, notre sceau d'or et notre fumee
    if S.FxPret then
        timer.Simple(0.3, function() S.Fumee(p + UP * 10, 1.4) end)
        return
    end
    S.sceaux[#S.sceaux + 1] = { pos = p, t0 = CurTime() }
    local em = Em(p)
    if em then
        for _ = 1, 16 do Braise(em, p + Vector(Rand(-40, 40), Rand(-40, 40), 2), 160, 1.0, 3) end
    end
    -- la grosse fumee blanche d'invocation (Enma en sort 0,45 s plus tard)
    timer.Simple(0.38, function()
        FumeeInvocation(p + UP * 50, 46, 34)
        S.Eclair(p + UP * 60, 220, 0.3, 255, 240, 220, 255, 300)
        S.Anneau(p + UP * 4, UP, 40, 420, 0.6, 255, 245, 230, 200)
    end)
end)
hook.Add("PostDrawTranslucentRenderables", "ArkSinge_Sceaux", function(bDepth, _, bSky3D)
    if not Dessinable(bDepth, bSky3D) then return end
    local L = S.sceaux
    if #L == 0 then return end
    local now = CurTime()
    for i = #L, 1, -1 do
        local s = L[i]
        local x = now - s.t0
        if x > 1.2 then
            table.remove(L, i)
        else
            local ouvre = Sortie(x / 0.35)
            local fin = 1 - Doux((x - 0.6) / 0.6)
            render.SetMaterial(MAT_LUEUR)
            render.DrawQuadEasy(s.pos + UP * 1.2, UP, 200 * ouvre, 200 * ouvre, Col(255, 160, 50, 140 * fin), 0)
            render.SetMaterial(MAT_ANNEAU)
            render.DrawQuadEasy(s.pos + UP * 2, UP, 170 * ouvre, 170 * ouvre, Col(255, 195, 90, 255 * fin), x * 160)
            render.DrawQuadEasy(s.pos + UP * 2.4, UP, 110 * ouvre, 110 * ouvre, Col(255, 220, 140, 230 * fin), -x * 220)
        end
    end
end)

hook.Add("EntityRemoved", "ArkSinge_Nettoyage", function(ent)
    if P[ent] then Liberer(ent) end
end)


-- oink.industries
-- lua source: addons/closetter/lua/ldt_closetter/client/panels/closet_ui/cl_center_panel.lua
--[[----------------------------------------------------------------------------
    LBDH : le soldat en grand, et les points accrochés à ses pièces.
    Fond sombre, halo chaud, ombre ; on le fait tourner en glissant au clic droit
    (avec de l'élan), la molette rapproche ou éloigne. En bas, discrètes, les pilules de
    cadrage (Tête, Buste, En pied) et de pose (Garde-à-vous, Repos, Marche).

    Un point par pièce réglable : il est posé sur la pièce portée (géométrie,
    cl_pieces.lua), sinon sur l'os correspondant ; il suit le soldat. Son
    étiquette (icône + nom) est rangée dans une colonne à gauche ou à droite
    selon le côté où tombe la pièce, les étiquettes espacées pour ne pas se
    chevaucher. Cliquer l'étiquette ou le point ouvre ses options à droite.

    Le modèle est un ClientsideModel à nous ; `self.model` reste un petit
    objet avec SetModel pour cl_core.lua (changement de modèle venu du serveur).
------------------------------------------------------------------------------]]
-- rechargement à chaud : ce panneau peut être relu avant cl_style.lua / cl_noms.lua
if not LDT_Closetter.Arm then include("ldt_closetter/client/cl_style.lua") end
if not LDT_Closetter.InfoGroupe then include("ldt_closetter/client/cl_noms.lua") end
if not LDT_Closetter.Pieces then include("ldt_closetter/client/cl_pieces.lua") end
local A = LDT_Closetter.Arm
local S, C = A.S, A.C
local PZ = LDT_Closetter.Pieces
-- Ajouts de tenue (insignes, addon lbdh_ajouts_tenue) : facultatifs, lus à l'appel
local function Ajouts() return LBDH_Ajouts and LBDH_Ajouts.Armoire end

local RADIAL = Material("gui/center_gradient")
local GRAD_U = Material("gui/gradient_up")
local GRAD_D = Material("gui/gradient_down")
local OMBRE = CreateMaterial("lbdh_armoire_ombre", "UnlitGeneric", {
    ["$basetexture"] = "particle/particle_glow_04", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$translucent"] = "1", ["$ignorez"] = "1",
})
-- maillage 2D à alpha par sommet (cône de lumière, dégradés)
local MAILLE = CreateMaterial("lbdh_armoire_maille", "UnlitGeneric", {
    ["$basetexture"] = "vgui/white", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$translucent"] = "1", ["$ignorez"] = "1", ["$nocull"] = "1",
})
local VP = Vector()
local function Sommet(x, y, r, g, b, a) VP:SetUnpacked(x, y, 0) mesh.Position(VP) mesh.Color(r, g, b, a) mesh.AdvanceVertex() end
-- quadrilatère (coordonnées écran) aux coins colorés c1..c4 (haut-gauche, haut-droit, bas-droit, bas-gauche)
local function Quad(x1, y1, x2, y2, x3, y3, x4, y4, c1, c2, c3, c4)
    render.SetMaterial(MAILLE)
    mesh.Begin(MATERIAL_QUADS, 1)
    Sommet(x1, y1, c1.r, c1.g, c1.b, c1.a) Sommet(x2, y2, c2.r, c2.g, c2.b, c2.a)
    Sommet(x3, y3, c3.r, c3.g, c3.b, c3.a) Sommet(x4, y4, c4.r, c4.g, c4.b, c4.a)
    mesh.End()
end

--------------------------------------------------------------------------------
-- Fonds derrière le soldat (ébauches du 25/10, commutables par self.fond) :
--   chaud   : halo chaud, sol éclairé, reflet discret
--   studio  : dégradé gris-bleu, ligne de sol, reflet marqué
--   projo   : fond noir, cône de lumière venu d'en haut, sol éclairé
-- derriere(me, w, h, solY) se dessine avant le 3D, devant(me, w, h, solY) après.
--------------------------------------------------------------------------------
local FONDS = {}
-- bande horizontale (coordonnées écran) dont l'alpha s'éteint aux deux bouts : a au centre, 0 aux bords
local function BandeDouce(ox, oy, x1, x2, y1, y2, col, aHaut, aBas)
    local cx = (x1 + x2) / 2
    local c0h, c0b = Color(col.r, col.g, col.b, 0), Color(col.r, col.g, col.b, 0)
    local cah, cab = Color(col.r, col.g, col.b, aHaut), Color(col.r, col.g, col.b, aBas)
    Quad(ox + x1, oy + y1, ox + cx, oy + y1, ox + cx, oy + y2, ox + x1, oy + y2, c0h, cah, cab, c0b)
    Quad(ox + cx, oy + y1, ox + x2, oy + y1, ox + x2, oy + y2, ox + cx, oy + y2, cah, c0h, c0b, cab)
end
-- flaque de lumière au sol : fondu au-dessus de la ligne de sol, plein à la ligne, fondu en dessous
local function Flaque(ox, oy, cx, demi, solY, hautAv, hautAp, col, a)
    BandeDouce(ox, oy, cx - demi, cx + demi, solY - hautAv, solY, col, 0, a)
    BandeDouce(ox, oy, cx - demi, cx + demi, solY, solY + hautAp, col, a, 0)
end
-- cône de lumière aux bords doux : du haut (étroit, alpha a) au sol (large, alpha 0)
local function Cone(ox, oy, cx, yHaut, demiHaut, ySol, demiSol, col, a)
    local c0, ca = Color(col.r, col.g, col.b, 0), Color(col.r, col.g, col.b, a)
    local cSol = Color(col.r, col.g, col.b, a * 0.15)
    -- moitié gauche : bord (0) -> axe (a) ; moitié droite : axe (a) -> bord (0)
    Quad(ox + cx - demiHaut, oy + yHaut, ox + cx, oy + yHaut, ox + cx, oy + ySol, ox + cx - demiSol, oy + ySol, c0, ca, cSol, c0)
    Quad(ox + cx, oy + yHaut, ox + cx + demiHaut, oy + yHaut, ox + cx + demiSol, oy + ySol, ox + cx, oy + ySol, ca, c0, c0, cSol)
end
-- estompe du reflet : du sol (transparent) vers le bas (couleur du fond)
local function Estompe(me, w, h, solY, col)
    local ox, oy = me:LocalToScreen(0, 0)
    -- fondu sur 150 px sous la ligne de sol, puis plein jusqu'en bas
    local y1, y2 = solY + S(10), math.min(h, solY + S(160))
    Quad(ox, oy + y1, ox + w, oy + y1, ox + w, oy + y2, ox, oy + y2, Color(col.r, col.g, col.b, 0), Color(col.r, col.g, col.b, 0), Color(col.r, col.g, col.b, 240), Color(col.r, col.g, col.b, 240))
    if y2 < h then surface.SetDrawColor(col.r, col.g, col.b, 240) surface.DrawRect(0, y2, w, h - y2) end
end
--------------------------------------------------------------------------------
-- Décor 3D : une pièce autour du soldat (sol et quatre murs en textures du jeu, rendues
-- sans éclairage mais assombries par sommet : plus clair près du soldat, sombre vers le
-- haut et les coins), quelques caisses et fûts, de la poussière en suspension.
-- Les maillages sont construits une fois par panneau (IMesh) et détruits avec lui.
--------------------------------------------------------------------------------
local PIECE = 760      -- côté de la pièce (unités) : la caméra (rayon ≤ 190) reste loin des murs et des caisses
local HAUT = 420       -- hauteur des murs : au-dessus du champ, pas de plafond à dessiner
local function MatDecor(nom, tex)
    -- opaque (pas de $vertexalpha) : le sol écrit la profondeur et cache ce qui est dessous
    return CreateMaterial("lbdh_armoire_decor_" .. nom, "UnlitGeneric", { ["$basetexture"] = tex, ["$vertexcolor"] = "1" })
end
local POUSSIERE = Material("sprites/light_glow02")

-- quadrillage n×m de la surface origine + U·u·tailleU + V·v·tailleV, luminosité lum(u, v) ∈ [0, 1]
local function Quadrillage(origine, U, V, tailleU, tailleV, n, m, tuilesU, tuilesV, lum, teinte)
    for i = 0, n - 1 do
        for j = 0, m - 1 do
            for _, c in ipairs({ { i, j }, { i + 1, j }, { i + 1, j + 1 }, { i, j + 1 } }) do
                local u, v = c[1] / n, c[2] / m
                local l = math.Clamp(lum(u, v), 0, 1)
                mesh.Position(origine + U * (u * tailleU) + V * (v * tailleV))
                mesh.TexCoord(0, u * tuilesU, v * tuilesV)
                mesh.Color(teinte.r * l, teinte.g * l, teinte.b * l, 255)
                mesh.AdvanceVertex()
            end
        end
    end
end

local function DetruireDecor(me)
    if not me.decor then return end
    for _, m in ipairs(me.decor.mailles) do if m.maille then m.maille:Destroy() end end
    for _, e in ipairs(me.decor.props) do if IsValid(e) then e:Remove() end end
    me.decor = nil
end

local function ConstruireDecor(me, d)
    DetruireDecor(me)
    me.decor = { mailles = {}, props = {}, nom = d.nom }
    local demi = PIECE / 2
    -- sol
    local matSol = MatDecor(d.nom .. "_sol", d.sol)
    local sol = Mesh(matSol)
    mesh.Begin(sol, MATERIAL_QUADS, 14 * 14)
    Quadrillage(Vector(-demi, -demi, 0), Vector(1, 0, 0), Vector(0, 1, 0), PIECE, PIECE, 14, 14, PIECE / d.tuile, PIECE / d.tuile, function(u, v)
        local r = math.sqrt((u - 0.5) ^ 2 + (v - 0.5) ^ 2) * PIECE / 300
        return d.solBase * math.max(0.03, 1 - r ^ 2)
    end, d.teinte)
    mesh.End()
    me.decor.mailles[#me.decor.mailles + 1] = { mat = matSol, maille = sol }
    -- quatre murs (vus de l'intérieur)
    local matMur = MatDecor(d.nom .. "_mur", d.mur)
    local murs = {
        { Vector(-demi, -demi, 0), Vector(1, 0, 0) }, { Vector(demi, -demi, 0), Vector(0, 1, 0) },
        { Vector(demi, demi, 0), Vector(-1, 0, 0) }, { Vector(-demi, demi, 0), Vector(0, -1, 0) },
    }
    local mur = Mesh(matMur)
    mesh.Begin(mur, MATERIAL_QUADS, 4 * 10 * 6)
    for _, mu in ipairs(murs) do
        Quadrillage(mu[1], mu[2], Vector(0, 0, 1), PIECE, HAUT, 10, 6, PIECE / d.tuile, HAUT / d.tuile, function(u, v)
            local centre = 1 - math.abs(u - 0.5) * 1.3
            local bas = (1 - v) ^ 2.2
            return d.murBase * math.max(0.015, centre * (0.08 + 0.92 * bas))
        end, d.teinte)
    end
    mesh.End()
    me.decor.mailles[#me.decor.mailles + 1] = { mat = matMur, maille = mur }
    -- accessoires le long des murs
    for _, pr in ipairs(d.props or {}) do
        if file.Exists(pr[1], "GAME") then
            local e = ClientsideModel(pr[1], RENDERGROUP_OPAQUE)
            if IsValid(e) then
                e:SetNoDraw(true)
                e:SetPos(pr[2])
                e:SetAngles(pr[3] or Angle(0, 0, 0))
                e:SetupBones()
                me.decor.props[#me.decor.props + 1] = e
            end
        end
    end
    -- poussière
    me.decor.poussiere = {}
    for k = 1, 40 do
        me.decor.poussiere[k] = { p = Vector(math.Rand(-70, 70), math.Rand(-70, 70), math.Rand(4, 100)), ph = math.Rand(0, 6.28), v = math.Rand(1.5, 4) }
    end
end

-- à appeler dans le bloc cam.Start3D, avant le soldat
local function DessinerDecor(me, d)
    if not me.decor or me.decor.nom ~= d.nom then ConstruireDecor(me, d) end
    local dc = me.decor
    for _, m in ipairs(dc.mailles) do
        render.SetMaterial(m.mat)
        m.maille:Draw()
    end
    for _, e in ipairs(dc.props) do if IsValid(e) then e:DrawModel() end end
    -- poussière qui dérive lentement
    local t = CurTime()
    render.SetMaterial(POUSSIERE)
    for _, g in ipairs(dc.poussiere) do
        local p = g.p + Vector(math.sin(t * 0.3 + g.ph) * 6, math.cos(t * 0.23 + g.ph) * 6, ((t * g.v + g.ph * 10) % 110) - 50)
        render.DrawSprite(p, 1.4, 1.4, Color(255, 236, 200, 55))
    end
end

local DECORS = {
    caserne = { nom = "caserne", sol = "wood/woodfloor007a", mur = "wood/woodwall029a", tuile = 96, solBase = 1.0, murBase = 0.8, teinte = Color(255, 236, 210),
        props = {
            { "models/props_junk/wood_crate001a.mdl", Vector(-300, -250, 0), Angle(0, 12, 0) }, { "models/props_junk/wood_crate001a.mdl", Vector(-300, -250, 39), Angle(0, -8, 0) },
            { "models/props_junk/wood_crate002a.mdl", Vector(-320, 180, 0), Angle(0, 25, 0) }, { "models/props_junk/wood_crate001a.mdl", Vector(-250, 320, 0), Angle(0, 40, 0) },
            { "models/props_c17/oildrum001.mdl", Vector(260, -320, 0), Angle(0, 0, 0) }, { "models/props_c17/oildrum001.mdl", Vector(300, -290, 0), Angle(0, 40, 0) },
            { "models/props_junk/wood_pallet001a.mdl", Vector(300, 250, 0), Angle(0, 70, 0) }, { "models/props_junk/wood_crate001a.mdl", Vector(296, 250, 6), Angle(0, 30, 0) },
            { "models/props_c17/furnituretable001a.mdl", Vector(-330, -40, 0), Angle(0, 90, 0) }, { "models/props_c17/furniturechair001a.mdl", Vector(-300, 10, 0), Angle(0, 120, 0) },
            { "models/props_junk/wood_crate002a.mdl", Vector(40, -340, 0), Angle(0, 5, 0) }, { "models/props_junk/metalbucket01a.mdl", Vector(-120, 330, 0), Angle(0, 0, 0) },
        } },
    hangar = { nom = "hangar", sol = "concrete/concretefloor001a", mur = "brick/brickwall001a", tuile = 128, solBase = 1.0, murBase = 0.85, teinte = Color(225, 232, 245),
        props = {
            { "models/props_junk/wood_crate002a.mdl", Vector(-300, -260, 0), Angle(0, 20, 0) }, { "models/props_junk/wood_crate001a.mdl", Vector(-320, 200, 0), Angle(0, -15, 0) },
            { "models/props_c17/oildrum001.mdl", Vector(270, -320, 0), Angle(0, 0, 0) }, { "models/props_c17/oildrum001.mdl", Vector(305, -285, 0), Angle(0, 40, 0) },
            { "models/props_junk/wood_pallet001a.mdl", Vector(300, 260, 0), Angle(0, 60, 0) }, { "models/props_junk/metalbucket01a.mdl", Vector(-330, 60, 0), Angle(0, 0, 0) },
            { "models/props_junk/wood_crate002a.mdl", Vector(60, -340, 0), Angle(0, 5, 0) }, { "models/props_junk/wood_crate001a.mdl", Vector(-200, 330, 0), Angle(0, 50, 0) },
        } },
}

-- assombrissement des bords du cadre (2D, après le 3D)
local GRAD_G, GRAD_DR = Material("vgui/gradient-l"), Material("vgui/gradient-r")
local function Vignette(w, h)
    surface.SetMaterial(GRAD_D) surface.SetDrawColor(0, 0, 0, 150) surface.DrawTexturedRect(0, 0, w, S(220))
    surface.SetMaterial(GRAD_G) surface.SetDrawColor(0, 0, 0, 110) surface.DrawTexturedRect(0, 0, S(160), h)
    surface.SetMaterial(GRAD_DR) surface.SetDrawColor(0, 0, 0, 110) surface.DrawTexturedRect(w - S(160), 0, S(160), h)
end

FONDS.chaud = {
    reflet = 0.16,
    derriere = function(me, w, h, solY)
        local ox, oy = me:LocalToScreen(0, 0)
        surface.SetMaterial(RADIAL) surface.SetDrawColor(120, 100, 64, 120) surface.DrawTexturedRect(-S(60), -S(120), w + S(120), h + S(160))
        -- flaque de lumière au sol
        Flaque(ox, oy, w / 2, S(430), solY, S(60), S(150), Color(170, 140, 90), 70)
    end,
    devant = function(me, w, h, solY) Estompe(me, w, h, solY, Color(20, 19, 20)) end,
}
FONDS.studio = {
    reflet = 0.28,
    derriere = function(me, w, h, solY)
        local ox, oy = me:LocalToScreen(0, 0)
        -- mur gris-bleu éclairé au centre, sol clair à la ligne de sol
        surface.SetMaterial(RADIAL) surface.SetDrawColor(96, 104, 122, 150) surface.DrawTexturedRect(w / 2 - S(640), solY - S(900), S(1280), S(1000))
        Flaque(ox, oy, w / 2, S(440), solY, S(90), S(180), Color(130, 138, 156), 120)
        BandeDouce(ox, oy, w / 2 - S(440), w / 2 + S(440), solY - 1, solY + 1, Color(220, 226, 240), 50, 50)
    end,
    devant = function(me, w, h, solY) Estompe(me, w, h, solY, Color(20, 21, 25)) end,
}
FONDS.projo = {
    reflet = 0.12,
    derriere = function(me, w, h, solY)
        local ox, oy = me:LocalToScreen(0, 0)
        local cx = w / 2
        Cone(ox, oy, cx, -S(60), S(70), solY + S(30), S(560), Color(236, 214, 170), 70)
        Cone(ox, oy, cx, -S(60), S(30), solY + S(30), S(300), Color(236, 214, 170), 50)
        Flaque(ox, oy, cx, S(400), solY, S(40), S(130), Color(236, 214, 170), 70)
    end,
    devant = function(me, w, h, solY) Estompe(me, w, h, solY, Color(16, 15, 16)) end,
}

FONDS.caserne = {
    reflet = 0,
    scene = function(me) DessinerDecor(me, DECORS.caserne) end,
    derriere = function(me, w, h, solY) end,
    devant = function(me, w, h, solY)
        local ox, oy = me:LocalToScreen(0, 0)
        Cone(ox, oy, w / 2, -S(60), S(80), solY + S(40), S(520), Color(255, 226, 170), 34)
        Estompe(me, w, h, solY, Color(14, 12, 10))
        Vignette(w, h)
    end,
}
FONDS.hangar = {
    reflet = 0,
    scene = function(me) DessinerDecor(me, DECORS.hangar) end,
    derriere = function(me, w, h, solY) end,
    devant = function(me, w, h, solY)
        local ox, oy = me:LocalToScreen(0, 0)
        Cone(ox, oy, w / 2, -S(60), S(80), solY + S(40), S(520), Color(220, 230, 255), 30)
        Estompe(me, w, h, solY, Color(10, 11, 14))
        Vignette(w, h)
    end,
}
--------------------------------------------------------------------------------
-- Fonds en image (28/10 soir : le fond « monde » saccadait, RenderView refait à chaque
-- mouvement de caméra, et ne ressemblait à rien) : une image fixe plein écran, à peine
-- agrandie quand on se rapproche du soldat, assombrie sur les bords. Rien à rendre en 3D.
-- Choisi parmi trois ébauches (magasin, ferme, toile) : la toile de studio photo des années 40.
--
-- La toile peinte (et sa plinthe) est une image 2D nette, livrée par Military Stuff 1 (29/10 :
-- floutée et agrandie avec le zoom, elle était « toute floue », et le grain de film la pixelisait).
-- Le plancher est un vrai plan 3D en perspective (texture de lattes qui se répète), éclairé par
-- sommet : flaque du projecteur autour du soldat, sombre vers les bords. Il part du pied de la
-- toile, posée RECUL_TOILE unités derrière le soldat, et l'image est calée pour que sa plinthe
-- tombe sur ce bord. L'ombre est la silhouette du soldat aplatie sur le sol dans le sens du
-- projecteur (OmbreSilhouette). Plancher, ombre et soldat sont rendus ensemble dans l'image
-- sur-échantillonnée. Par-dessus : halo et faisceau du projecteur, poussière dans la lumière.
--------------------------------------------------------------------------------
local RECUL_TOILE = 45          -- distance soldat -> toile (unités)
local TUILE_PLANCHER = 34       -- côté d'une répétition de la texture du plancher (5 lattes de ~13 cm)
local TOILE_RATIO = 928 / 2048  -- hauteur / largeur de l'image de la toile (stockée en 2048×1024)
local MATS
local function MatsToile()
    if MATS then return MATS end
    MATS = {}
    local t = Material("lbdh/armoire/fond_toile.jpg", "smooth")
    MATS.toile = not t:IsError() and t or nil
    -- plancher en bois (texture de lattes répétée, prise au .jpg de Military Stuff 1, avec mipmaps : sans,
    -- les lattes lointaines crénelaient). Deux passes : la seconde, à moitié transparente et décalée de deux
    -- lattes, mélange chaque latte avec une autre (30/10 : la latte très sombre et la latte claire, répétées
    -- tous les 34 u, dessinaient des bandes zébrées, « des rayures » ; le sol uni qui les remplaçait était
    -- « tout blanc »)
    MATS.plancher = CreateMaterial("lbdh_armoire_bois", "UnlitGeneric", { ["$basetexture"] = "vgui/white", ["$vertexcolor"] = "1", ["$ignorez"] = "1" })
    MATS.plancherVoile = CreateMaterial("lbdh_armoire_bois_voile", "UnlitGeneric", { ["$basetexture"] = "vgui/white", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$translucent"] = "1", ["$ignorez"] = "1" })
    local p = Material("lbdh/armoire/plancher.jpg", "noclamp smooth mips")
    MATS.plancherJpg = not p:IsError() and p or nil
    MATS.lueur = CreateMaterial("lbdh_armoire_lueur_t", "UnlitGeneric", { ["$basetexture"] = "particle/particle_glow_04", ["$translucent"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$ignorez"] = "1" })
    return MATS
end
-- 16/12 soir (journal des gels : 59 + 34 ms de .jpg à la première ouverture de l'armoire) : la toile et le plancher
-- se chargent à l'arrivée sur la carte, pendant l'écran de chargement
hook.Add("InitPostEntity", "LDT_Closetter_Toile", function()
    MatsToile()
    if MATS.toile then MATS.toile:Width() end
    if MATS.plancherJpg then MATS.plancherJpg:Width() end
end)

-- repère de la caméra au sol : f vers la caméra, r à sa droite (lacet réel de la caméra : le bord
-- de la toile reste horizontal à l'écran) ; fixe = repère constant pour les coordonnées de texture
local function RepereSol(c)
    local lac = c.camAng and c.camAng.y or (c.lacetCam or 24)
    local a = Angle(0, lac, 0)
    return -a:Forward(), a:Right()
end

-- plancher : quadrillage de 22 × 14, de la toile jusque derrière la caméra. Géométrie, lumière et
-- coordonnées de texture ne dépendent que du lacet de la caméra : les deux maillages (bois, voile) sont
-- construits une fois (IMesh) et redessinés tels quels à chaque image.
local function ConstruirePlancher(c, mat, du, dv, alpha)
    local f, r = RepereSol(c)
    local fixe = Angle(0, c.lacetCam or 24, 0)
    local ff, rf = -fixe:Forward(), fixe:Right()
    local na, nb = 22, 14
    local a0, a1, b0, b1 = -320, 320, -RECUL_TOILE, 760
    local m = Mesh(mat)
    mesh.Begin(m, MATERIAL_QUADS, na * nb)
    for i = 0, na - 1 do
        for j = 0, nb - 1 do
            for _, k in ipairs({ { i, j }, { i + 1, j }, { i + 1, j + 1 }, { i, j + 1 } }) do
                local a = Lerp(k[1] / na, a0, a1)
                -- rangées plus serrées près de la toile (là où le plancher est vu de plus près)
                local b = Lerp((k[2] / nb) ^ 1.6, b0, b1)
                local p = r * a + f * b
                -- flaque du projecteur autour du soldat, assombri sur les côtés et vers la caméra
                local d = math.sqrt(a * a + b * b)
                local l = 0.42 + 0.78 * math.exp(-(d / 105) ^ 2)
                l = l * (1 - 0.5 * math.Clamp((math.abs(a) - 110) / 200, 0, 1))
                mesh.Position(p)
                mesh.TexCoord(0, p:Dot(rf) / TUILE_PLANCHER + du, p:Dot(ff) / TUILE_PLANCHER + dv)
                mesh.Color(math.min(255, 255 * l), math.min(255, 236 * l), math.min(255, 212 * l), alpha)
                mesh.AdvanceVertex()
            end
        end
    end
    mesh.End()
    return m
end
local function DessinerPlancher(c)
    local M = MatsToile()
    local lac = c.camAng and c.camAng.y or (c.lacetCam or 24)
    if not c.plancherMesh or c.plancherLacet ~= lac then
        if c.plancherMesh then c.plancherMesh:Destroy() end
        if c.plancherVoile then c.plancherVoile:Destroy() end
        c.plancherMesh = ConstruirePlancher(c, M.plancher, 0, 0, 255)
        -- décalée de deux lattes sur cinq et d'un peu plus d'un tiers en longueur (les nœuds ne s'alignent pas)
        c.plancherVoile = ConstruirePlancher(c, M.plancherVoile, 0.4, 0.37, 128)
        c.plancherLacet = lac
    end
    -- texture rattachée à chaque image : un matériau créé en Lua peut la perdre (rechargement des
    -- textures, perte du périphérique graphique) et le plancher sortait blanc
    if M.plancherJpg then
        local tex = M.plancherJpg:GetTexture("$basetexture")
        M.plancher:SetTexture("$basetexture", tex)
        M.plancherVoile:SetTexture("$basetexture", tex)
    end
    render.SetMaterial(M.plancher)
    c.plancherMesh:Draw()
    render.SetMaterial(M.plancherVoile)
    c.plancherVoile:Draw()
    -- ombre au pied de la toile (le tissu qui retombe assombrit le plancher sur quelques centimètres)
    local f, r = RepereSol(c)
    local a0, a1, b0 = -320, 320, -RECUL_TOILE
    render.SetMaterial(MAILLE)
    mesh.Begin(MATERIAL_QUADS, 1)
    for _, k in ipairs({ { a0, b0, 170 }, { a1, b0, 170 }, { a1, b0 + 9, 0 }, { a0, b0 + 9, 0 } }) do
        mesh.Position(r * k[1] + f * k[2] + Vector(0, 0, 0.05))
        mesh.Color(0, 0, 0, k[3])
        mesh.AdvanceVertex()
    end
    mesh.End()
end

-- Ombre : ombre de contact, le soldat aplati à la verticale sur le sol (cisaillement appliqué à
-- chaque matrice d'os : EnableMatrix("RenderMultiply") n'agit pas sur un modèle animé), en gris sur
-- blanc dans une cible au quart de la résolution, adoucie en la réduisant de moitié deux fois
-- (filtrage linéaire : moyenne 2×2 pixels à chaque fois). Elle reste sous les pieds quand on fait
-- tourner le soldat (29/10 : l'ombre projetée par le projecteur balayait le sol à chaque rotation à
-- la souris, « nul »). Rend le matériau à poser en multiplication (blanc = rien), agrandi en
-- filtrage linéaire.
local BLANC = Material("models/debug/debugwhite")
local OMB = {}
local function CibleOmbre()
    local ow, oh = math.floor(ScrW() / 4), math.floor(ScrH() / 4)
    if OMB.w ~= ow or OMB.h ~= oh then
        OMB.niveaux = {}
        for n = 0, 2 do
            local lw, lh = math.max(1, math.floor(ow / 2 ^ n)), math.max(1, math.floor(oh / 2 ^ n))
            local nom = "lbdh_armoire_ombre_" .. lw .. "x" .. lh
            local rt = GetRenderTargetEx(nom, lw, lh, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE, 0, 0, IMAGE_FORMAT_RGBA8888)
            OMB.niveaux[n + 1] = { rt = rt, w = lw, h = lh,
                mat = CreateMaterial(nom .. "_mat", "UnlitGeneric", { ["$basetexture"] = nom, ["$ignorez"] = "1" }) }
        end
        OMB.rt, OMB.w, OMB.h = OMB.niveaux[1].rt, ow, oh
    end
    return OMB
end
local function OmbreSilhouette(c, ent, pos, ang, w, h)
    local o = CibleOmbre()
    -- projection sur le sol (z = 0) le long d'une direction, dans le repère du monde (soldat à l'origine)
    local function Projection(D)
        return Matrix({ { 1, 0, -D.x / D.z, 0 }, { 0, 1, -D.y / D.z, 0 }, { 0, 0, 0.01, 0 }, { 0, 0, 0, 1 } })
    end
    -- silhouette aplatie, dessinée en gris uni (lumière blanche pleine × modulation). Les os sont
    -- remis à neuf avant chaque passe : après un dessin, le moteur les recalcule et écrasait l'aplatissement
    local function Silhouette(M, gris)
        ent:InvalidateBoneCache()
        ent:SetupBones()
        for i = 0, ent:GetBoneCount() - 1 do
            local m = ent:GetBoneMatrix(i)
            if m then ent:SetBoneMatrix(i, M * m) end
        end
        render.SetColorModulation(gris, gris, gris)
        ent:DrawModel()
    end
    render.SetScissorRect(0, 0, 0, 0, false)
    render.PushRenderTarget(o.rt)
    render.Clear(255, 255, 255, 255, true, true)
    cam.Start3D(pos, ang, 30, 0, 0, o.w, o.h, 4, 2000)
        render.SuppressEngineLighting(true)
        render.ResetModelLighting(1, 1, 1)
        for b = 0, 5 do render.SetModelLighting(b, 1, 1, 1) end
        render.MaterialOverride(BLANC)
        -- lumière tombant à la verticale : le sol s'assombrit légèrement sous le corps
        Silhouette(Projection(Vector(0, 0, -1)), 0.62)
        -- os remis en place pour le vrai rendu du soldat
        ent:InvalidateBoneCache()
        ent:SetupBones()
        render.MaterialOverride(nil)
        render.SetColorModulation(1, 1, 1)
        render.SuppressEngineLighting(false)
    cam.End3D()
    render.PopRenderTarget()
    render.PushFilterMin(TEXFILTER.LINEAR)
    render.PushFilterMag(TEXFILTER.LINEAR)
    for n = 2, #o.niveaux do
        local dst, src = o.niveaux[n], o.niveaux[n - 1]
        render.PushRenderTarget(dst.rt)
        render.Clear(255, 255, 255, 255, true, true)
        cam.Start2D()
            surface.SetMaterial(src.mat)
            surface.SetDrawColor(255, 255, 255, 255)
            surface.DrawTexturedRect(0, 0, dst.w, dst.h)
        cam.End2D()
        render.PopRenderTarget()
    end
    render.PopFilterMag()
    render.PopFilterMin()
    return o.niveaux[#o.niveaux].mat
end

-- grains de poussière qui dérivent dans le faisceau (au-dessus du soldat, plus large vers le sol)
local GRAINS = {}
for k = 1, 26 do GRAINS[k] = { x = math.random() * 2 - 1, y = math.random(), v = 0.006 + math.random() * 0.01, ph = math.random() * 6.28, r = 1.2 + math.random() * 1.8 } end

FONDS.toile = {
    reflet = 0,
    hausse = -3,
    ombre = OmbreSilhouette,
    scene = function(c) DessinerPlancher(c) end,
    derriere = function(me, w, h, solY)
        local M = MatsToile()
        local c = me.center
        if not IsValid(c) or not c.vue then return end
        local f, r = RepereSol(c)
        -- bas de la toile = bord du plancher, à l'écran
        local _, yBas = PZ.Projeter(c.vue, -f * RECUL_TOILE)
        yBas = yBas or h
        -- la toile n'est agrandie que du strict nécessaire pour couvrir l'écran (agrandie, elle floute) :
        -- plinthe sur le bord du plancher tant qu'il est visible, sinon calée en haut de l'écran
        local z = math.max(1, h / (w * TOILE_RATIO))
        if yBas < h then z = math.max(1, (yBas + S(2)) / (w * TOILE_RATIO)) end
        local iw = w * z
        local ih = iw * TOILE_RATIO
        local y0 = math.Clamp(yBas - ih, h - ih, 0)
        if M.toile then
            surface.SetMaterial(M.toile)
            surface.SetDrawColor(236, 222, 202)
            surface.DrawTexturedRect((w - iw) / 2, y0, iw, ih)
        end
        -- halo du projecteur sur la toile, derrière le haut du corps
        local hx, hy = PZ.Projeter(c.vue, -f * RECUL_TOILE + Vector(0, 0, 50))
        local bx = PZ.Projeter(c.vue, -f * RECUL_TOILE + Vector(0, 0, 50) + r * 70)
        if hx and bx then
            local R = math.abs(bx - hx)
            render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE, BLENDFUNC_ADD)
            surface.SetMaterial(RADIAL)
            surface.SetDrawColor(255, 206, 150, 46)
            surface.DrawTexturedRect(hx - R * 1.3, hy - R * 1.7, R * 2.6, R * 3.2)
            render.OverrideBlend(false)
        end
        -- studio plus contrasté : haut, côtés et bas assombris
        surface.SetMaterial(GRAD_D) surface.SetDrawColor(0, 0, 0, 170) surface.DrawTexturedRect(0, 0, w, S(320))
        surface.SetMaterial(GRAD_G) surface.SetDrawColor(0, 0, 0, 150) surface.DrawTexturedRect(0, 0, S(300), h)
        surface.SetMaterial(GRAD_DR) surface.SetDrawColor(0, 0, 0, 150) surface.DrawTexturedRect(w - S(300), 0, S(300), h)
    end,
    devant = function(me, w, h, solY)
        local M = MatsToile()
        local c = me.center
        local t = CurTime()
        -- faisceau et poussière, centrés sur le soldat
        local cx = IsValid(c) and c.vue and PZ.Projeter(c.vue, c.cible) or w / 2
        local ox, oy = me:LocalToScreen(0, 0)
        Cone(ox, oy, cx, -S(60), S(70), math.min(solY, h) + S(30), S(360), Color(255, 222, 170), 12)
        surface.SetMaterial(M.lueur)
        local bas = math.min(solY, h)
        for _, g in ipairs(GRAINS) do
            local yf = (g.y - t * g.v) % 1
            local y = yf * bas
            local x = cx + g.x * (S(60) + S(260) * yf) + math.sin(t * 0.3 + g.ph) * S(14)
            local a = (10 + 26 * (0.5 + 0.5 * math.sin(t * 1.1 + g.ph))) * math.min(1, yf * 4)
            surface.SetDrawColor(255, 238, 205, a)
            local rr = S(g.r)
            surface.DrawTexturedRect(x - rr, y - rr, rr * 2, rr * 2)
        end
    end,
}

-- projecteur chaud venu d'en haut, face au soldat, contre-jour chaud derrière, côtés et sol sombres
local function EclairerStudio(cible)
    render.SuppressEngineLighting(true)
    render.SetLightingOrigin(cible)
    render.ResetModelLighting(0.16, 0.14, 0.12)
    render.SetModelLighting(BOX_TOP, 1.15, 1.0, 0.8)
    render.SetModelLighting(BOX_FRONT, 0.85, 0.76, 0.62)
    render.SetModelLighting(BOX_BACK, 0.8, 0.64, 0.44)
    render.SetModelLighting(BOX_LEFT, 0.34, 0.3, 0.27)
    render.SetModelLighting(BOX_RIGHT, 0.2, 0.18, 0.16)
    render.SetModelLighting(BOX_BOTTOM, 0.14, 0.1, 0.07)
end
FONDS.toile.eclairer = EclairerStudio

FONDS.DetruireDecor = DetruireDecor

local CADRAGES = { { "Tête", "tete" }, { "Buste", "buste" }, { "En pied", "pied" } }
-- Poses : les séquences qui existent sur le modèle sont proposées
-- (planche du 27/10 : idle_all_01 bras le long du corps, pose_standing_02 main sur la hanche,
-- pose_standing_01 bras croisés ; idle_all_02 ressemble trop au garde-à-vous, écarté)
local POSES = {
    { "Garde-à-vous", { "idle_all_01" } },
    { "Repos", { "pose_standing_02" } },
    { "Bras croisés", { "pose_standing_01" } },
    { "Marche", { "walk_all", "walk_all_moving" } },
}

--------------------------------------------------------------------------------
-- Fond « monde » (choix du 25/10 soir, d'après les menus de HLL, BFV, CoD WWII, Enlisted,
-- Insurgency) : le vrai lieu où se trouve le joueur, rendu depuis la même caméra que le
-- soldat, flouté et assombri sur tout l'écran ; le soldat net par-dessus. Le monde est rendu
-- dans une cible à demi-résolution au PostRender, puis dessiné en 2D par le cadre.
--------------------------------------------------------------------------------
local MONDE_W, MONDE_H = 960, 540
local MONDE_RT = GetRenderTargetEx("lbdh_armoire_monde", MONDE_W, MONDE_H, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_SEPARATE, 0, 0, IMAGE_FORMAT_RGBA8888)
local MONDE_MAT = CreateMaterial("lbdh_armoire_monde_mat", "UnlitGeneric", { ["$basetexture"] = "lbdh_armoire_monde", ["$ignorez"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1" })
local BRUME = Material("particle/particle_smokegrenade")
local LUEUR = CreateMaterial("lbdh_armoire_lueur", "UnlitGeneric", { ["$basetexture"] = "particle/particle_glow_04", ["$translucent"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$ignorez"] = "1" })
-- nappes de brume qui dérivent lentement (derrière le soldat)
local function Brume(w, h, t)
    surface.SetMaterial(BRUME)
    for k = 1, 3 do
        local lw, lh = S(1500), S(950)
        local vitesse = 9 + k * 5
        local x = ((t * vitesse + k * 700) % (w + lw)) - lw
        local y = h * (0.15 + 0.22 * k) - lh / 2 + math.sin(t * 0.11 + k) * S(30)
        surface.SetDrawColor(170, 165, 150, 22)
        surface.DrawTexturedRectRotated(x + lw / 2, y + lh / 2, lw, lh, (k - 2) * 7)
    end
end
-- poussière en suspension (devant, discrète)
local POUSSIERE2D = {}
for k = 1, 22 do POUSSIERE2D[k] = { x = math.random(), y = math.random(), v = 0.004 + math.random() * 0.008, ph = math.random() * 6.28, r = 1.5 + math.random() * 2 } end
local function Poussiere(w, h, t)
    surface.SetMaterial(LUEUR)
    for _, g in ipairs(POUSSIERE2D) do
        local y = ((g.y - t * g.v) % 1) * h
        local x = (g.x + math.sin(t * 0.25 + g.ph) * 0.012) * w
        local a = 14 + 30 * (0.5 + 0.5 * math.sin(t * 1.3 + g.ph))
        surface.SetDrawColor(255, 240, 210, a)
        surface.DrawTexturedRect(x - S(g.r), y - S(g.r), S(g.r) * 2, S(g.r) * 2)
    end
end

-- Caméra dans le monde équivalente à la caméra autour du soldat (origine = pieds du joueur,
-- le soldat regarde là où le joueur regarde)
local function CameraMonde(ply, pos, ang)
    local ancre = ply:GetPos()
    local lacet = ply:EyeAngles().y
    local rel = Vector(pos.x, pos.y, pos.z)
    rel:Rotate(Angle(0, lacet, 0))
    local posW = ancre + rel
    return posW, Angle(ang.p, ang.y + lacet, 0), ancre, lacet
end

-- fov de RenderView (horizontal 4/3 mis à l'échelle de l'écran) équivalent à un fov horizontal donné
local function FovMonde(fovH, w, h)
    return math.deg(2 * math.atan(math.tan(math.rad(fovH / 2)) * (4 / 3) / (w / h)))
end

LDT_Closetter.RenduMonde = false
hook.Add("PrePlayerDraw", "LDT_Closetter_Monde", function() if LDT_Closetter.RenduMonde then return true end end)

--------------------------------------------------------------------------------
-- Sur-échantillonnage du soldat : rendu dans une cible deux fois plus grande que l'écran, puis
-- réduit (filtre bilinéaire = moyenne 2×2). Lisse les bords du modèle quel que soit le réglage
-- d'anticrénelage du joueur (mat_antialias 0 chez beaucoup : bords en escalier sur le pantalon).
--------------------------------------------------------------------------------
-- Couverture : l'alpha de l'image du soldat ne doit pas venir des textures. Beaucoup gardent dans leur
-- canal alpha un masque de reflet ou de phong : casque, sac, yeux sortaient à moitié transparents et la
-- toile se voyait à travers (30/10 : « casque en transparent, sac à dos fantôme, visage sans yeux »).
-- Tout ce qui est dessiné entre MarquerDebut et MarquerFin pose 1 dans le stencil ; CouvrirMarques met
-- ensuite l'alpha à 255 sur ces pixels, sans toucher à la couleur.
local function MarquerDebut()
    render.SetStencilWriteMask(0xFF)
    render.SetStencilTestMask(0xFF)
    render.SetStencilReferenceValue(1)
    render.SetStencilCompareFunction(STENCIL_ALWAYS)
    render.SetStencilPassOperation(STENCIL_REPLACE)
    render.SetStencilFailOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)
    render.SetStencilEnable(true)
end
local function MarquerFin() render.SetStencilEnable(false) end
-- Dans une cible plus grande que l'écran, le dessin 2D (surface.*) reste rogné à la taille de l'écran par
-- le panneau qui peint : seul le quart haut-gauche était couvert (30/10 : « une partie du casque un peu
-- moins transparente »). render.DrawScreenQuad couvre toute la cible.
local BLANC_PLEIN = CreateMaterial("lbdh_armoire_blanc_plein", "UnlitGeneric", { ["$basetexture"] = "vgui/white", ["$ignorez"] = "1" })
local function CouvrirMarques()
    render.SetStencilEnable(true)
    render.SetStencilCompareFunction(STENCIL_EQUAL)
    render.SetStencilPassOperation(STENCIL_KEEP)
    render.OverrideBlend(true, BLEND_ZERO, BLEND_ONE, BLENDFUNC_ADD, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD)
    render.SetMaterial(BLANC_PLEIN)
    render.DrawScreenQuad()
    render.OverrideBlend(false)
    render.SetStencilEnable(false)
end

-- Fluidité (06/11) : à 2× l'image fait 4 fois les pixels de l'écran. Si l'armoire tombe sous ~45 images par
-- seconde pendant une seconde et demie, elle passe à 1,5× (2,25 fois les pixels, bords encore lisses) jusqu'à la
-- prochaine ouverture : jamais de va-et-vient entre les deux. A.SSReinit() à l'ouverture.
local SS = { cibles = {}, facteur = 2 }
function LDT_Closetter.Arm.SSReinit() SS.facteur, SS.lent, SS.moy = 2, 0, nil end
local function CibleSS()
    local ft = RealFrameTime()
    SS.moy = SS.moy and Lerp(0.08, SS.moy, ft) or ft
    if SS.facteur > 1.5 then
        SS.lent = SS.moy > 1 / 45 and (SS.lent or 0) + ft or 0
        if SS.lent > 1.5 then SS.facteur = 1.5 end
    end
    local f = math.min(SS.facteur, 4096 / math.max(ScrW(), 1), 4096 / math.max(ScrH(), 1))
    local sw, sh = math.floor(ScrW() * f), math.floor(ScrH() * f)
    local cle = sw .. "x" .. sh
    local c = SS.cibles[cle]
    if not c then
        local nom = "lbdh_armoire_ss_" .. cle
        c = { w = sw, h = sh }
        c.rt = GetRenderTargetEx(nom, sw, sh, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE, 0, 0, IMAGE_FORMAT_RGBA8888)
        c.mat = CreateMaterial(nom .. "_mat", "UnlitGeneric", { ["$basetexture"] = nom, ["$translucent"] = "1", ["$vertexalpha"] = "1", ["$vertexcolor"] = "1", ["$ignorez"] = "1" })
        SS.cibles[cle] = c
    end
    return c
end

local PANEL = {}
PANEL.FONDS = FONDS

function PANEL:Init()
    self:Dock(FILL)
    self:DockMargin(0, S(16), 0, S(16))
    self.parent = self:GetParent()
    if A.SSReinit then A.SSReinit() end
    self.lacet = 24
    self.vitesse = 0
    self.dist = 118
    self.zoom = 1
    self.cible = Vector(0, 0, 37)
    self.cadrage = "pied"
    self.pose = 1
    self.points = {}
    local me = self
    self.model = { SetModel = function(_, m) me:ChangerModele(m) end }
    self:ChargerModele(self.parent.tenue.modele)
    self:Boutons()
    self:Points()
    self:Appliquer()
    -- le monde est rendu au PostRender (RenderView n'est pas permis pendant le dessin des panneaux)
    hook.Add("PostRender", self, function(me) me:RendreMonde() end)
end

function PANEL:Fond()
    local f = self.fond or LDT_Closetter.Config.ArmoireFond or "toile"
    -- sans les images de la toile (Military Stuff 1 pas encore reçu) : le studio, jamais un plancher blanc
    if f == "toile" then
        local M = MatsToile()
        if not M.toile then return "studio" end
    end
    return f
end

function PANEL:RendreMonde()
    if self:Fond() ~= "monde" or not self.camPos then return end
    local ply = self.parent.ply
    if not IsValid(ply) then return end
    local posW, angW = CameraMonde(ply, self.camPos, self.camAng)
    if self.mondePret and self.mondePos and self.mondePos:DistToSqr(posW) < 0.04
        and math.abs(math.AngleDifference(self.mondeAng.p, angW.p)) < 0.1 and math.abs(math.AngleDifference(self.mondeAng.y, angW.y)) < 0.1
        and CurTime() < (self.mondeQuand or 0) + 2 then
        return
    end
    self.mondePos, self.mondeAng, self.mondeQuand = posW, angW, CurTime()
    LDT_Closetter.RenduMonde = true
    render.PushRenderTarget(MONDE_RT)
        render.Clear(0, 0, 0, 255, true, true)
        render.RenderView({ origin = posW, angles = angW, x = 0, y = 0, w = MONDE_W, h = MONDE_H,
            fov = FovMonde(30, ScrW(), ScrH()), drawviewmodel = false, drawhud = false, drawmonitors = false, dopostprocess = false, znear = 4 })
        render.BlurRenderTarget(MONDE_RT, 8, 8, 3)
    render.PopRenderTarget()
    LDT_Closetter.RenduMonde = false
    self.mondePret = true
end

function PANEL:Entite() return self.ent end

function PANEL:ChargerModele(modele)
    if IsValid(self.ent) then self.ent:Remove() end
    self.ent = ClientsideModel(modele, RENDERGROUP_OPAQUE)
    if not IsValid(self.ent) then return end
    self.ent:SetNoDraw(true)
    self.ent:SetPos(Vector(0, 0, 0))
    self.ent:SetAngles(Angle(0, 0, 0))
    self.poses = {}
    -- seules les poses présentes sur le modèle, et jamais deux fois la même séquence
    local vues = {}
    for _, p in ipairs(POSES) do
        for _, seq in ipairs(p[2]) do
            local id = self.ent:LookupSequence(seq)
            if id and id > 0 and not vues[id] then vues[id] = true self.poses[#self.poses + 1] = { p[1], seq } break end
        end
    end
    self.pose = 1
    self:Poser()
    if self.pilulesPoses then self:Boutons() end
end

function PANEL:ChangerModele(modele)
    self:ChargerModele(modele)
    self:Appliquer()
end

function PANEL:Poser()
    local p = self.poses and self.poses[self.pose]
    if not IsValid(self.ent) or not p then return end
    local seq = self.ent:LookupSequence(p[2])
    if seq > 0 then self.ent:ResetSequence(seq) self.ent:SetCycle(0) self.ent:SetPlaybackRate(1) end
end

function PANEL:OnRemove()
    if IsValid(self.ent) then self.ent:Remove() end
    if self.plancherMesh then self.plancherMesh:Destroy() self.plancherMesh = nil end
    if self.plancherVoile then self.plancherVoile:Destroy() self.plancherVoile = nil end
    FONDS.DetruireDecor(self)
    local AJ = Ajouts()
    if AJ then AJ.Liberer(self) end
end

-- Pilules de cadrage (en bas à gauche) et de pose (en bas à droite)
function PANEL:Boutons()
    for _, p in ipairs(self.pilulesCadrage or {}) do if IsValid(p) then p:Remove() end end
    for _, p in ipairs(self.pilulesPoses or {}) do if IsValid(p) then p:Remove() end end
    self.pilulesCadrage, self.pilulesPoses = {}, {}
    for i, c in ipairs(CADRAGES) do
        local p = self:Add("LDT_Closetter_Pilule")
        p:SetDonnees({ texte = c[1], actif = function() return self.cadrage == c[2] end,
            clic = function() self.cadrage = c[2] end })
        self.pilulesCadrage[i] = p
    end
    for i, po in ipairs(self.poses or {}) do
        local p = self:Add("LDT_Closetter_Pilule")
        p:SetDonnees({ texte = po[1], actif = function() return self.pose == i end,
            clic = function() self.pose = i self:Poser() end })
        self.pilulesPoses[i] = p
    end
    self:InvalidateLayout()
end

-- Les points : un par groupe réglable, plus « Modèle » et « Variante » s'il y a le choix
function PANEL:Points()
    local par = self.parent
    self.points = {}
    local parLibelle = {}
    for _, gr in ipairs(par.groupes or {}) do parLibelle[gr.info.libelle] = gr end
    -- un point qui n'a de sens que si une autre pièce est portée (grade sur le calot…)
    local DEPEND = { ["Grade sur le calot"] = "Coiffure", ["Grade sur le casque"] = "Casque", ["Sur le casque"] = "Casque",
        ["Couvre-casque"] = "Casque", ["Peinture du casque"] = "Casque", ["Insignes du casque"] = "Casque" }
    for _, gr in ipairs(par.groupes or {}) do
        local dep = DEPEND[gr.info.libelle] and parLibelle[DEPEND[gr.info.libelle]]
        local affiche = gr.nom or gr.info.libelle
        self.points[#self.points + 1] = { gr = gr, nom = affiche, ordre = gr.info.ordre, glyphe = PZ.Glyphe(affiche, gr.info.ordre), depend = dep }
    end
    if #(par.decorations or {}) > 0 then
        self.points[#self.points + 1] = { multi = par.decorations, nom = "Décorations", ordre = 55, glyphe = PZ.Glyphe("Décorations", 55) }
    end
    if par.modeles then
        self.points[#self.points + 1] = { modeles = par.modeles, nom = "Modèle", ordre = 0, glyphe = PZ.Glyphe("Modèle", 0) }
    end
    if #(par.skins or {}) > 1 then
        -- variantes de visage (la plupart des tenues) : « Visage », point sur la tête, vignettes du visage
        local visage = PZ.SkinsVisage(par.tenue.modele)
        -- « Visage » seulement si la variante ne change que le visage ; « Variante » (tête et épaules) sinon
        local nomV = visage == "visage" and "Visage" or "Variante"
        self.points[#self.points + 1] = { skins = par.skins, visage = visage, nom = nomV, ordre = visage and 1 or 11, glyphe = PZ.Glyphe(nomV, visage and 1 or 11) }
    end
    -- ajouts de la tenue (barrettes, insignes de branche, DUI, badges de tir...) : un point par groupe
    local AJ = Ajouts()
    if AJ then
        for _, p in ipairs(AJ.Points(par)) do self.points[#self.points + 1] = p end
    end
    -- 08/11 (son retour : « trop de branches sur certains playermodels, 10 grand max ») : au-delà de MAX_POINTS, les
    -- groupes avec / sans les moins importants (ordre le plus élevé : gourde, pelle, musette, jumelles, étui…) sont
    -- réunis dans une seule bulle « Équipement », une vignette par pièce (même mécanique que « Décorations »)
    -- Deux paliers : d'abord l'équipement (ordre 30 et plus : ceinturon, pelle, gourde, trousse, musette, jumelles, étui,
    -- écusson), puis s'il en reste trop les grades et insignes (ordre 20 à 29 : grade, grade du col / du calot, branche,
    -- brassard) dans « Insignes ». La tête, la tenue (manteau, chemise, pantalon, mains) et les points de visage restent.
    local MAX_POINTS = 10
    -- tout = vrai : le palier réunit TOUS ses groupes (une bulle « Sur le casque » complète), pas seulement le nombre
    -- qu'il faut retirer
    local function Fusionner(mini, maxi, nom, ordre, tout)
        if #self.points <= MAX_POINTS then return end
        local cand = {}
        for i, p in ipairs(self.points) do
            local o = p.ordre or 60
            if p.gr and p.gr.vide ~= nil and o >= mini and o <= maxi then cand[#cand + 1] = i end
        end
        if #cand < 2 then return end
        table.sort(cand, function(a, b) return (self.points[a].ordre or 60) > (self.points[b].ordre or 60) end)
        local besoin = tout and #cand or (#self.points - MAX_POINTS + 1)
        local fusion, retirer = {}, {}
        local dep, depCommun = nil, true
        for _, i in ipairs(cand) do
            if #fusion >= besoin then break end
            local p = self.points[i]
            fusion[#fusion + 1] = p.gr
            retirer[i] = true
            -- la bulle réunie ne dépend d'une pièce (le casque) que si tous ses groupes en dépendent
            if #fusion == 1 then dep = p.depend elseif p.depend ~= dep then depCommun = false end
        end
        if #fusion < 2 then return end
        table.sort(fusion, function(a, b) return (a.info.ordre or 60) < (b.info.ordre or 60) end)
        if isfunction(nom) then nom = nom(fusion) end
        local reste = {}
        for i, p in ipairs(self.points) do if not retirer[i] then reste[#reste + 1] = p end end
        reste[#reste + 1] = { multi = fusion, nom = nom, ordre = ordre, glyphe = PZ.Glyphe(nom, ordre), depend = depCommun and dep or nil }
        self.points = reste
    end
    Fusionner(30, 99, "Équipement", 45)
    Fusionner(20, 29, "Insignes", 22)
    -- 10/11 (son retour : « j'avais dit 10 bulles max et ce n'est pas respecté » ; sous-officier allemand : 12 bulles,
    -- dont trois pour le casque). Paliers suivants : ce qui se pose sur le casque (peinture, filet, insignes), puis les
    -- accessoires du visage (lunettes, pilosité, masque).
    Fusionner(3, 3, "Sur le casque", 3, true)
    Fusionner(4, 6, function(groupes)
        if #groupes == 2 then return groupes[1].info.libelle .. " et " .. string.lower(groupes[2].info.libelle) end
        return "Accessoires du visage"
    end, 4, true)
    -- Dernier recours, pour que la règle tienne sur TOUTES les tenues (ajouts de tenue : décorations, agrafes, badges,
    -- barrettes sont des bulles que les paliers ne savent pas réunir) : les bulles les moins importantes (ordre le plus
    -- élevé) passent dans une seule bulle, qui ouvre la liste de ces réglages ; un clic sur l'un ouvre ses vignettes.
    if #self.points > MAX_POINTS then
        local idx = {}
        for i in ipairs(self.points) do idx[i] = i end
        table.sort(idx, function(a, b)
            local oa, ob = self.points[a].ordre or 60, self.points[b].ordre or 60
            if oa ~= ob then return oa > ob end
            return a > b
        end)
        local besoin = #self.points - MAX_POINTS + 1
        local retirer, sous, mini = {}, {}, math.huge
        for k = 1, besoin do
            local p = self.points[idx[k]]
            retirer[idx[k]] = true
            sous[#sous + 1] = p
            mini = math.min(mini, p.ordre or 60)
        end
        table.sort(sous, function(a, b) return (a.ordre or 60) < (b.ordre or 60) end)
        local nom = mini >= 50 and "Décorations et badges" or (mini >= 20 and "Insignes et équipement" or "Autres réglages")
        local reste = {}
        for i, p in ipairs(self.points) do if not retirer[i] then reste[#reste + 1] = p end end
        reste[#reste + 1] = { sous = sous, nom = nom, ordre = mini, glyphe = PZ.Glyphe(nom, mini) }
        self.points = reste
    end
end

-- Met la tenue courante de l'armoire sur le soldat
function PANEL:Appliquer()
    local ent = self.ent
    if not IsValid(ent) then return end
    local t = self.parent.tenue
    if ent:GetModel() ~= t.modele then self:ChargerModele(t.modele) ent = self.ent end
    A.Habiller(ent, t)
end

-- clic gauche = choisir un point ; clic droit maintenu = tourner le soldat
function PANEL:OnMousePressed(code)
    if (code ~= MOUSE_LEFT and code ~= MOUSE_RIGHT) or self.appui then return end
    self.appui = code
    self.glisse = false
    self.pointAppui = code == MOUSE_LEFT and self.pointSurvol or nil
    self.departX, self.departY = gui.MouseX(), gui.MouseY()
    self.dernierX, self.dernierY = self.departX, self.departY
    self.vitesse = 0
    self:MouseCapture(true)
end
function PANEL:OnMouseReleased(code)
    if not self.appui or code ~= self.appui then return end
    self.appui = false
    self:MouseCapture(false)
    if code == MOUSE_LEFT then
        -- un clic : ouvre le point visé, sinon referme la boîte ouverte
        if self.pointAppui then
            self.parent:Ouvrir(self.pointAppui)
        elseif self.parent.pointOuvert then
            self.parent:Ouvrir(self.parent.pointOuvert)
        end
    end
    self.glisse = false
    self.pointAppui = nil
end
-- molette : rapproche (vers la tête) ou éloigne (vers le plein pied), en continu
function PANEL:OnMouseWheeled(delta)
    self.proxCible = math.Clamp((self.proxCible or 0) + delta * 0.2, 0, 2)
    local n = math.Round(self.proxCible)
    self.cadrage = n == 2 and "tete" or (n == 1 and "buste" or "pied")
    self.cadrageVu = self.cadrage
    return true
end

-- pilules en haut, une seule rangée centrée sur l'écran : les cadrages, un espace, les poses
function PANEL:PerformLayout(w, h)
    -- v3 : segments jointifs d'une même barre ; le même pas sert au total (07/11 : la barre partait 18 px à gauche)
    local pas = A.V3 and 0 or S(6)
    local total, n = 0, 0
    for _, p in ipairs(self.pilulesCadrage or {}) do if IsValid(p) then total = total + p:GetWide() + pas n = n + 1 end end
    for _, p in ipairs(self.pilulesPoses or {}) do if IsValid(p) then total = total + p:GetWide() + pas n = n + 1 end end
    if n == 0 then return end
    total = total - pas + ((#(self.pilulesPoses or {}) > 0 and #(self.pilulesCadrage or {}) > 0) and S(28) or 0)
    local x = ScrW() / 2 - self.x - total / 2
    for _, p in ipairs(self.pilulesCadrage or {}) do
        if IsValid(p) then p:SetPos(x, S(14)) x = x + p:GetWide() + pas end
    end
    x = x + S(28)
    for _, p in ipairs(self.pilulesPoses or {}) do
        if IsValid(p) then p:SetPos(x, S(14)) x = x + p:GetWide() + pas end
    end
end

function PANEL:Think()
    local ft = FrameTime()
    if self.appui and not input.IsMouseDown(self.appui) then self:OnMouseReleased(self.appui) end
    if self.appui == MOUSE_RIGHT and not self.glisse then
        -- au-delà de 4 px, l'appui devient un glisser
        if math.abs(gui.MouseX() - self.departX) + math.abs(gui.MouseY() - self.departY) > 4 then self.glisse = true end
    end
    if self.glisse then
        local x, y = gui.MouseX(), gui.MouseY()
        local dx = x - (self.dernierX or x)
        self.dernierX, self.dernierY = x, y
        -- le glisser ne fait que tourner le soldat : la caméra ne s'incline plus (29/10 : « le sol
        -- bouge avec la souris »), le plancher et la toile restent en place
        self.lacet = self.lacet + dx * 0.4
        self.vitesse = dx * 0.4 / math.max(ft, 0.001)
    else
        self.lacet = self.lacet + self.vitesse * ft
        self.vitesse = self.vitesse * math.max(0, 1 - ft * 4)
        if math.abs(self.vitesse) < 2 then self.vitesse = 0 end
    end
    -- étiquette ou point sous la souris
    local survol
    if self:IsHovered() and not self.appui then
        local mx, my = self:CursorPos()
        for _, p in ipairs(self.points) do
            local r = p.hit
            if r and mx >= r[1] and mx <= r[3] and my >= r[2] and my <= r[4] then survol = p break end
            if p.sx and (mx - p.sx) ^ 2 + (my - p.sy) ^ 2 <= S(10) ^ 2 then survol = p break end
        end
    end
    if survol ~= self.pointSurvol then
        self.pointSurvol = survol
        self:SetCursor(survol and "hand" or "arrow")
        if survol then A.Son("survol") end
    end
    self:Camera(ScrW(), ScrH())
end

-- Caméra autour du soldat pour cette image (cible, distance, glissement, murs)
function PANEL:Camera(w, h)
    local par = self.parent
    local ent = self.ent
    if not IsValid(ent) then return end
    -- distance : la hauteur voulue (en unités) remplit l'écran (fov 30 horizontal, vertical = 2·atan(tan(15°)·h/w))
    local tv = math.tan(math.rad(15)) * h / w
    local k = math.min(1, FrameTime() * 7)
    -- proximité : 0 = en pied, 1 = buste, 2 = tête. Les pilules la fixent, la molette la fait glisser
    -- en continu jusqu'au visage ; on interpole entre les trois cadrages.
    local VERS = { pied = 0, buste = 1, tete = 2 }
    if self.cadrage ~= self.cadrageVu then
        self.proxCible = VERS[self.cadrage] or 0
        self.cadrageVu = self.cadrage
    end
    self.proxCible = self.proxCible or 0
    self.prox = Lerp(k, self.prox or self.proxCible, self.proxCible)
    local mins, maxs = ent:GetRenderBounds()
    local haut = math.max(maxs.z - mins.z, 60)
    -- hausse = la caméra est sous la cible (degrés). Un fond peut la changer en plan large : le studio
    -- (toile) la met à hauteur de poitrine, regard un peu plongeant, sinon le plancher n'est qu'un fil
    local Fd = FONDS[self:Fond()]
    local CLES = {
        -- en pied : d'après la hauteur réelle du modèle (les tenues n'ont pas toutes la même taille)
        { Vector(0, 0, mins.z + haut * 0.47), haut * 1.3, Fd and Fd.hausse or 5 },
        { A.Os(ent, "ValveBiped.Bip01_Spine2") + Vector(0, 0, 4), 44, 3 },
        { A.Os(ent, "ValveBiped.Bip01_Head1") + Vector(0, 0, 1), 19, 2 },
    }
    local i0 = math.Clamp(math.floor(self.prox), 0, 1)
    local f = math.Clamp(self.prox - i0, 0, 1)
    local a, b = CLES[i0 + 1], CLES[i0 + 2]
    local cible = LerpVector(f, a[1], b[1])
    local hauteur = Lerp(f, a[2], b[2])
    local hausse = Lerp(f, a[3], b[3])
    self.cible = cible
    -- recul : la caméra s'éloigne juste assez pour que le soldat et les deux colonnes d'étiquettes tiennent
    -- côte à côte (self.reculVoulu, calculé au Paint d'après la place laissée par les étiquettes)
    self.recul = Lerp(k, self.recul or 1, self.reculVoulu or 1)
    local voulu = hauteur * self.recul / (2 * tv)
    -- la caméra ne tourne pas autour du soldat (le fond resterait fixe sinon) : c'est le soldat
    -- qui pivote sur lui-même, la caméra garde un lacet constant
    local dir = Angle(hausse + (self.inclinaison or 0), self.lacetCam or 24, 0):Forward()
    local fond = self:Fond()
    local ply = par.ply
    if fond == "monde" and IsValid(ply) then
        -- la caméra ne traverse pas les murs de la pièce : on la rapproche s'il le faut (en douceur)
        local posW, _, ancre = CameraMonde(ply, self.cible + dir * voulu, Angle(0, 0, 0))
        local depart = ancre + Vector(0, 0, self.cible.z)
        local tr = util.TraceLine({ start = depart, endpos = posW, mask = MASK_SOLID_BRUSHONLY })
        if tr.Hit then voulu = math.max(40, voulu * tr.Fraction - 8) end
    end
    self.dist = Lerp(k, self.dist, voulu)
    -- glissement horizontal (en pixels, vers la gauche) : le soldat se centre dans la place libre entre les deux
    -- colonnes d'étiquettes (self.decalVoulu, calculé au Paint ; la boîte d'options ouverte réduit cette place)
    self.decalPx = Lerp(k, self.decalPx or 0, self.decalVoulu or 0)
    local ang0 = (self.cible - (self.cible + dir * self.dist)):Angle()
    local glisse = ang0:Right() * (self.dist * math.tan(math.rad(15)) * (2 * self.decalPx / w))
    local pos = self.cible + glisse + dir * self.dist
    local ang = ((self.cible + glisse) - pos):Angle()
    self.camPos, self.camAng = pos, ang
    self.vue = PZ.Camera(pos, ang, 30, 0, 0, w, h)
    self:Regard(pos, ang, w, h)
end

--[[ 11/11 (sa demande : reprendre de la scène 3D de LimuleLib 3.0.3 ce qui se branche sans changer l'allure) : la
     tête et les yeux suivent la souris, comme OBJ:ThinkLook de la lib (cl_scene.lua) : paramètres head_yaw /
     head_pitch bornés à 70 % de leur plage, en douceur. Souris hors de l'armoire : il regarde la caméra. ]]
local function BornePose(ent, nom, v, k)
    local id = ent:LookupPoseParameter(nom)
    if not id or id < 0 then return nil end
    local mn, mx = ent:GetPoseParameterRange(id)
    if mn and mx then return math.Clamp(v, mn * k, mx * k) end
    return v
end

function PANEL:Regard(pos, ang, w, h)
    local ent = self.ent
    if not IsValid(ent) then return end
    local cible = pos
    if (self:IsHovered() or self:IsChildHovered()) and not self.glisse then
        -- rayon de la caméra (champ de 30° horizontal, plein écran) vers la souris
        local th = math.tan(math.rad(15))
        local tv = th * h / w
        local dir = ang:Forward() + ang:Right() * ((2 * gui.MouseX() / w - 1) * th) + ang:Up() * ((1 - 2 * gui.MouseY() / h) * tv)
        dir:Normalize()
        cible = pos + dir * self.dist
    end
    local oeil = A.Os(ent, "ValveBiped.Bip01_Head1", Vector(0, 0, 64))
    local lp = WorldToLocal(cible, angle_zero, oeil, Angle(0, (self.lacetCam or 24) - self.lacet, 0))
    local lacet = BornePose(ent, "head_yaw", math.deg(math.atan2(lp.y, lp.x)), 0.7) or 0
    local tangage = BornePose(ent, "head_pitch", -math.deg(math.atan2(lp.z, math.sqrt(lp.x * lp.x + lp.y * lp.y))), 0.7) or 0
    local k = 1 - math.exp(-8 * math.min(FrameTime(), 0.1))
    self.regardL = Lerp(k, self.regardL or 0, lacet)
    self.regardT = Lerp(k, self.regardT or 0, tangage)
    ent:SetPoseParameter("head_yaw", self.regardL)
    ent:SetPoseParameter("head_pitch", self.regardT)
    ent:SetEyeTarget(cible)
end

-- Position d'ancrage d'un point sur le soldat, dans sa pose du moment (nil : pas de point)
local function Ancre(ent, modele, tenue, p)
    if p.ajout or p.ajoutMulti then
        local AJ = Ajouts()
        return AJ and AJ.Ancre(ent, tenue, p)
    end
    local gr = p.gr
    if gr then
        local v = tenue.bg[gr.g.id] or 0
        if v ~= gr.vide then
            local autre = gr.vide or PZ.Autres(gr.g.num, v)
            local pc = PZ.Obtenir(modele, gr.g.id, v, autre)
            if pc and pc.centre then
                local pos = PZ.Position(ent, pc)
                -- sur la tête, le centre d'un casque tombe derrière le visage : on remonte vers la calotte
                if gr.info.ordre < 10 then pos = pos + Vector(0, 0, (pc.rayon or 0) * 0.3) end
                return pos
            end
        end
        return PZ.Repli(ent, gr.info.libelle, gr.info.ordre)
    end
    if p.multi then
        -- sur la première décoration portée, sinon sur la poitrine
        for _, g in ipairs(p.multi) do
            local v = tenue.bg[g.g.id] or 0
            if v ~= g.vide then
                local pc = PZ.Obtenir(modele, g.g.id, v, g.vide)
                if pc and pc.centre then return PZ.Position(ent, pc) end
            end
        end
    end
    return PZ.Repli(ent, p.nom, p.ordre)
end

-- Vrai si les segments AB et CD se coupent (produits vectoriels de part et d'autre)
local function SeCoupent(ax, ay, bx, by, cx, cy, dx, dy)
    local function o(px, py, qx, qy, rx, ry) return (qx - px) * (ry - py) - (qy - py) * (rx - px) end
    return o(ax, ay, bx, by, cx, cy) * o(ax, ay, bx, by, dx, dy) < 0
       and o(cx, cy, dx, dy, ax, ay) * o(cx, cy, dx, dy, bx, by) < 0
end

local LW = 46 -- hauteur d'une bulle (étiquette), en 1080p
-- LimuleLib v3 (06/11, « bulles redessinées ») : bulles plus hautes, nom + pièce portée sur deux lignes
local function LWp() return A.V3 and 56 or LW end

-- Pièce portée pour un point (même règle que la boîte d'options)
function PANEL:ValeurPoint(p)
    local t = self.parent.tenue
    if p.sous then return #p.sous .. " réglages" end
    if p.gr then return p.gr.noms[t.bg[p.gr.g.id] or 0] or "" end
    if p.multi then
        local n = 0
        for _, g in ipairs(p.multi) do if (t.bg[g.g.id] or 0) ~= g.vide then n = n + 1 end end
        return n == 0 and "Aucune portée" or (n .. " portée" .. (n > 1 and "s" or ""))
    end
    if p.ajout or p.ajoutMulti then return LBDH_Ajouts and LBDH_Ajouts.Armoire and LBDH_Ajouts.Armoire.Portee and LBDH_Ajouts.Armoire.Portee(self.parent, p) or "" end
    if p.skins then return (p.visage == "visage" and "Visage " or "Variante ") .. ((t.skin or 0) + 1) end
    if p.modeles then
        for i, m in ipairs(p.modeles) do if string.lower(m) == string.lower(t.modele or "") then return LDT_Closetter.NomModele(p.modeles, i) end end
    end
    return ""
end

-- Range les étiquettes en deux colonnes, espacées, dans la hauteur du panneau, et calcule pour
-- chacune sa colonne (p.lx), son coude (p.kx) et sa hauteur (p.ly). Deux fils d'un même côté ne se
-- croisent pas : si deux obliques se coupent, les deux étiquettes échangent leur rang (30/10 : les
-- fils Grade / Insigne / Badges se croisaient sur la poitrine, les pièces y étant serrées alors que
-- les étiquettes s'étalent).
function PANEL:Disposer(w, h, cx)
    local lw = S(LWp())
    local gauche, droite = {}, {}
    surface.SetFont("LBDHArm_Etiq")
    self.largeurG, self.largeurD = 0, 0
    for _, p in ipairs(self.points) do
        p.hit = nil
        if p.sx then
            local marge = S(36)
            if not p.cote or (p.cote < 0 and p.sx > cx + marge) or (p.cote > 0 and p.sx < cx - marge) then
                p.cote = p.sx < cx and -1 or 1
            end
            local l = p.cote < 0 and gauche or droite
            l[#l + 1] = p
            local tw0 = surface.GetTextSize(p.nom)
            if A.V3 then
                surface.SetFont("LBDHArm_Mini")
                tw0 = math.max(tw0, (surface.GetTextSize(A.Couper(self:ValeurPoint(p), "LBDHArm_Mini", S(220)))))
                surface.SetFont("LBDHArm_Etiq")
            end
            if p.cote < 0 then self.largeurG = math.max(self.largeurG, tw0) else self.largeurD = math.max(self.largeurD, tw0) end
        end
    end
    -- colonnes collées à la silhouette (self.silG / self.silD, calculées au Paint), sans que la plus
    -- longue étiquette ne sorte de la place libre (self.zoneG / self.zoneD : ni sur « Mes tenues », ni
    -- sous la boîte d'options). La caméra recule et recentre le soldat pour que ce soit toujours possible.
    local marge = A.V3 and S(34) or S(20)
    local minG = (self.zoneG or 0) + S(8) + lw + marge + self.largeurG
    local maxD = (self.zoneD or w) - S(8) - lw - marge - self.largeurD
    local colG = math.max((self.silG or (cx - S(200))) - S(24), minG)
    local colD = math.min((self.silD or (cx + S(200))) + S(24), maxD)
    -- coude juste au bord de la silhouette : le trait horizontal ne traverse pas le soldat
    local kxG = math.Clamp((self.silG or (cx - S(130))) + S(30), colG, cx - S(40))
    local kxD = math.Clamp((self.silD or (cx + S(130))) - S(30), cx + S(40), colD)
    local gap, ymin, ymax = S(A.V3 and 64 or 58), S(86), h - S(70)
    local function Placer(liste)
        local y = -math.huge
        for _, p in ipairs(liste) do p.ly = math.max(p.sy, y + gap, ymin) y = p.ly end
        local y2 = math.huge
        for i = #liste, 1, -1 do
            local p = liste[i]
            p.ly = math.min(p.ly, y2 - gap, ymax)
            y2 = p.ly
        end
    end
    for _, liste in ipairs({ gauche, droite }) do
        for _, p in ipairs(liste) do
            p.lx = p.cote < 0 and colG or colD
            p.kx = p.cote < 0 and kxG or kxD
            if (p.cote < 0 and p.sx < p.kx) or (p.cote > 0 and p.sx > p.kx) then p.kx = p.sx end
        end
        table.sort(liste, function(a, b) return a.sy < b.sy end)
        Placer(liste)
        for _ = 1, 6 do
            local change = false
            for i = 1, #liste - 1 do
                for j = i + 1, #liste do
                    local a, b = liste[i], liste[j]
                    if SeCoupent(a.kx, a.ly, a.sx, a.sy, b.kx, b.ly, b.sx, b.sy) then
                        liste[i], liste[j] = b, a
                        Placer(liste)
                        change = true
                    end
                end
            end
            if not change then break end
        end
    end
end

-- Bulles : fond sombre uniforme, pastille de l'icône pleine (dorée pour le point ouvert), fil en
-- équerre (horizontal jusqu'au coude, oblique jusqu'à la pièce) ; p.lx / p.kx / p.ly viennent de Disposer
function PANEL:DessinerPoints(w, h, cx)
    local par = self.parent
    local lw = S(LWp())
    local FOND = Color(16, 16, 20, 225)
    if A.V3 then return self:DessinerPointsV3(w, h, cx) end
    for _, p in ipairs(self.points) do
        if not p.sx or not p.ly or not p.lx then continue end
        local ouvert = par.pointOuvert == p
        local survol = self.pointSurvol == p
        local lx, kx = p.lx, p.kx
        local bx = p.cote < 0 and lx - lw or lx
        -- fils lissés (surface.DrawLine n'a aucun lissage)
        local fil = ouvert and C.or_ or Color(255, 255, 255, survol and 160 or 90)
        A.Trait(self, lx, p.ly, kx, p.ly, S(1), fil)
        A.Trait(self, kx, p.ly, p.sx, p.sy, S(1), fil)
        -- point d'ancrage
        local r = ouvert and S(8) or S(7)
        if p.hors then
            -- pièce hors du cadre : petite pastille discrète au bord, l'étiquette reste cliquable
            A.Arrondi(self, p.sx - S(4), p.sy - S(4), S(8), S(8), S(4), ouvert and C.or_ or Color(255, 255, 255, 90))
        else
            A.Arrondi(self, p.sx - r, p.sy - r, r * 2, r * 2, r, ouvert and C.or_ or C.texte)
            A.Arrondi(self, p.sx - S(3), p.sy - S(3), S(6), S(6), S(3), ouvert and C.surOr or C.fond)
        end
        -- bulle : nom + pastille de l'icône
        surface.SetFont("LBDHArm_Etiq")
        local tw = surface.GetTextSize(p.nom)
        local fond = survol and Color(28, 28, 34, 235) or FOND
        local bxg = p.cote < 0 and bx - S(18) - tw or bx
        if A.V3 and A.Contour then
            A.Contour(self, bxg, p.ly - lw / 2, tw + S(18) + lw, lw, lw / 2, fond, ouvert and C.or_ or C.ligne, 1)
        else
            A.Arrondi(self, bxg, p.ly - lw / 2, tw + S(18) + lw, lw, lw / 2, fond)
        end
        A.Arrondi(self, bx, p.ly - lw / 2, lw, lw, lw / 2, ouvert and C.or_ or (survol and C.survol or C.panel2))
        A.Texte(p.glyphe, "LBDHArm_Fa", bx + lw / 2, p.ly, ouvert and C.surOr or (survol and C.orClair or C.dim), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        local tcol = ouvert and C.or_ or C.texte
        if p.cote < 0 then
            A.Texte(p.nom, "LBDHArm_Etiq", bx - S(10), p.ly, tcol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            p.hit = { bx - S(18) - tw, p.ly - lw / 2, bx + lw, p.ly + lw / 2 }
        else
            A.Texte(p.nom, "LBDHArm_Etiq", bx + lw + S(10), p.ly, tcol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            p.hit = { bx, p.ly - lw / 2, bx + lw + S(18) + tw, p.ly + lw / 2 }
        end
    end
end

-- Bulles v3 (06/11, « bulles redessinées ») : pilule plus haute, icône dans un rond doré, nom et pièce portée
-- sur deux lignes, fils dorés ; la bulle ouverte pleine d'or
function PANEL:DessinerPointsV3(w, h, cx)
    local par = self.parent
    local lw = S(LWp())
    -- teintes opaques (07/11) : le contour est sous le fond, un fond translucide ne faisait que le teinter ; le fil
    -- opaque permet aux deux tronçons de se rejoindre sans surépaisseur au coude
    local FOND = A.Mix(C.ligne, C.bandeau, 0.91)
    -- 08/11 (son retour : « j'aime pas le liseré couleur or dans les bulles ») : contour gris neutre ; l'or ne reste
    -- que sur la bulle ouverte
    local LISERE = A.Mix(C.fond, C.texte, 0.22)
    local LISERE_SURVOL = A.Mix(C.fond, C.texte, 0.45)
    local FIL = A.Mix(C.fond, C.or_, 0.6)
    local HORS = A.Mix(C.fond, C.or_, 0.55)
    for _, p in ipairs(self.points) do
        if not p.sx or not p.ly or not p.lx then continue end
        local ouvert = par.pointOuvert == p
        local survol = self.pointSurvol == p
        local lx, kx = p.lx, p.kx
        -- fils dorés lissés de 2 px (07/11 : DrawLine doublé, en escalier et d'épaisseur variable selon l'angle) ;
        -- pastille d'ancrage dorée, plus fine
        local fil = ouvert and C.or_ or (survol and C.orClair or FIL)
        A.Trait(self, lx, p.ly, kx, p.ly, S(2), fil, true)
        A.Trait(self, kx, p.ly, p.sx, p.sy, S(2), fil, true)
        if p.hors then
            A.Arrondi(self, p.sx - S(4), p.sy - S(4), S(8), S(8), S(4), HORS)
        else
            local r = ouvert and S(8) or S(7)
            A.Arrondi(self, p.sx - r, p.sy - r, r * 2, r * 2, r, C.or_)
            A.Arrondi(self, p.sx - S(3), p.sy - S(3), S(6), S(6), S(3), C.fond)
        end
        local valeur = A.Couper(self:ValeurPoint(p), "LBDHArm_Mini", S(220))
        surface.SetFont("LBDHArm_Etiq")
        local t1 = surface.GetTextSize(p.nom)
        surface.SetFont("LBDHArm_Mini")
        local t2 = valeur ~= "" and surface.GetTextSize(valeur) or 0
        local tw = math.max(t1, t2)
        local bw = lw + S(14) + tw + S(20)
        local bxg = p.cote < 0 and lx - bw or lx
        local y0 = p.ly - lw / 2
        A.Contour(self, bxg, y0, bw, lw, lw / 2, ouvert and C.or_ or (survol and C.panel2 or FOND), ouvert and C.or_ or (survol and LISERE_SURVOL or LISERE), 1)
        -- rond de l'icône, côté soldat
        local ix = p.cote < 0 and bxg + bw - lw / 2 or bxg + lw / 2
        local rr = lw / 2 - S(5)
        A.Arrondi(self, ix - rr, p.ly - rr, rr * 2, rr * 2, rr, ouvert and C.surOr or C.tuileOr)
        A.Texte(p.glyphe, "LBDHArm_FaG", ix, p.ly, C.or_, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        -- nom et pièce portée
        local tx = p.cote < 0 and bxg + S(20) or bxg + lw + S(14)
        local c1 = ouvert and C.surOr or C.texte
        local c2 = ouvert and A.Mix(C.or_, C.surOr, 0.78) or (survol and C.orClair or C.or_)
        if valeur ~= "" then
            A.Texte(p.nom, "LBDHArm_Etiq", tx, p.ly - S(9), c1, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            A.Texte(valeur, "LBDHArm_Mini", tx, p.ly + S(11), c2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        else
            A.Texte(p.nom, "LBDHArm_Etiq", tx, p.ly, c1, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        p.hit = { bxg, y0, bxg + bw, y0 + lw }
    end
end

-- Dessine le fond et le soldat sur tout l'écran : appelé par le cadre dans son Paint, avant
-- ses enfants (colonnes, points). Garde la caméra (self.camPos/camAng/vue) pour les points.
function PANEL:Scene(w, h)
    local par = self.parent
    local ent = self.ent
    if not IsValid(ent) then return end

    local tenue = par:TenueAffichee()
    A.Habiller(ent, tenue)
    ent:SetAngles(Angle(0, (self.lacetCam or 24) - self.lacet, 0))
    ent:FrameAdvance(FrameTime())
    ent:SetupBones()
    if not self.camPos then self:Camera(w, h) end
    local pos, ang, vue = self.camPos, self.camAng, self.vue
    local fond = self:Fond()
    local _, solY = PZ.Projeter(vue, Vector(0, 0, 0))
    solY = solY or h

    -- fond
    local F = FONDS[fond]
    if fond == "monde" then
        if self.mondePret then
            surface.SetMaterial(MONDE_MAT) surface.SetDrawColor(135, 132, 126, 255) surface.DrawTexturedRect(0, 0, w, h)
        end
        -- traitement cinéma : brume, assombri sur les bords et vers le haut, rais de lumière chaude
        local t = CurTime()
        Brume(w, h, t)
        surface.SetMaterial(GRAD_D) surface.SetDrawColor(0, 0, 0, 190) surface.DrawTexturedRect(0, 0, w, S(300))
        surface.SetMaterial(GRAD_U) surface.SetDrawColor(0, 0, 0, 170) surface.DrawTexturedRect(0, h - S(240), w, S(240))
        surface.SetMaterial(RADIAL) surface.SetDrawColor(255, 232, 190, 40) surface.DrawTexturedRect(w / 2 - S(560), S(40), S(1120), h - S(80))
        local ox, oy = par:LocalToScreen(0, 0)
        Cone(ox, oy, w / 2 + S(60) + math.sin(t * 0.2) * S(20), -S(80), S(60), solY + S(60), S(420), Color(255, 226, 170), 26)
        Cone(ox, oy, w / 2 - S(220), -S(80), S(40), solY + S(60), S(300), Color(255, 226, 170), 16)
    elseif F then
        F.derriere(par, w, h, solY)
    end

    local AJ = Ajouts()
    -- décor 3D éventuel et ombre au sol, directement à l'écran
    local eclairer = F and F.eclairer or A.Eclairer
    -- fonds à sol propre (toile) : sol et ombre vont avec le soldat dans l'image sur-échantillonnée
    local solSS = F and F.ombre
    if not solSS then
        cam.Start3D(pos, ang, 30, 0, 0, w, h, 4, 2000)
            eclairer(self.cible)
            if F and F.scene then F.scene(self) end
            -- ombre au sol simple (fonds sans ombre propre)
            render.SetMaterial(OMBRE)
            render.DrawQuadEasy(Vector(0, 0, 0.3), Vector(0, 0, 1), 70, 70, Color(0, 0, 0, 170), 0)
            render.SuppressEngineLighting(false)
        cam.End3D()
    end
    -- l'ombre est calculée avant d'ouvrir l'image du soldat (elle a ses propres cibles de rendu)
    local ombreMat = self.ombreMat
    if solSS and (not ombreMat or SysTime() - (self.ombreT or 0) > 0.05) then
        ombreMat = F.ombre(self, ent, pos, ang, w, h)
        self.ombreMat, self.ombreT = ombreMat, SysTime()
    elseif not solSS then ombreMat = nil end
    -- le soldat, sur-échantillonné
    local ss = CibleSS()
    render.SetScissorRect(0, 0, 0, 0, false)
    render.PushRenderTarget(ss.rt)
    render.Clear(0, 0, 0, 0, true, true)
    render.SetWriteDepthToDestAlpha(false)
    render.OverrideAlphaWriteEnable(true, true)
    render.ClearStencil()
    if solSS then
        MarquerDebut()
        cam.Start3D(pos, ang, 30, 0, 0, ss.w, ss.h, 4, 2000)
            if F.scene then F.scene(self) end
        cam.End3D()
        MarquerFin()
        if ombreMat then
            -- ombre posée en multiplication sur le plancher (l'alpha de l'image ne change pas)
            -- sur toute la cible (surface.* y serait rogné à la taille de l'écran)
            render.PushFilterMin(TEXFILTER.LINEAR)
            render.PushFilterMag(TEXFILTER.LINEAR)
            render.OverrideBlend(true, BLEND_DST_COLOR, BLEND_ZERO, BLENDFUNC_ADD, BLEND_ZERO, BLEND_ONE, BLENDFUNC_ADD)
            render.SetMaterial(ombreMat)
            render.DrawScreenQuad()
            render.OverrideBlend(false)
            render.PopFilterMag()
            render.PopFilterMin()
        end
    end
    cam.Start3D(pos, ang, 30, 0, 0, ss.w, ss.h, 4, 2000)
        eclairer(self.cible)
        if F and F.reflet and F.reflet > 0 then
            -- reflet au sol : le soldat retourné tête en bas sous le plancher (roulis de 180°, les
            -- pieds restent à z = 0), estompé. cam.PushModelMatrix n'agit pas sur DrawModel.
            local lacetEnt = (self.lacetCam or 24) - self.lacet
            ent:SetAngles(Angle(0, lacetEnt, 180))
            ent:SetupBones()
            render.SetBlend(F.reflet)
            if AJ and AJ.Avant then AJ.Avant(self, ent, tenue) end
            ent:DrawModel()
            if AJ then AJ.Dessiner(self, ent, tenue) end
            render.SetBlend(1)
            ent:SetAngles(Angle(0, lacetEnt, 0))
            ent:SetupBones()
        end
        MarquerDebut()
        if AJ and AJ.Avant then AJ.Avant(self, ent, tenue) end
        ent:DrawModel()
        if AJ then AJ.Dessiner(self, ent, tenue) end
        MarquerFin()
        render.SuppressEngineLighting(false)
    cam.End3D()
    -- soldat et plancher opaques dans l'image, quel que soit l'alpha de leurs textures
    CouvrirMarques()
    render.PopRenderTarget()
    render.OverrideAlphaWriteEnable(false)
    render.SetWriteDepthToDestAlpha(true)
    -- composition, réduite avec filtrage linéaire (le dessin 2D de GMod échantillonne au plus proche
    -- tant qu'on ne pousse pas de filtre) ; alpha prémultiplié (la réduction moyenne avec le noir du fond)
    render.PushFilterMin(TEXFILTER.LINEAR)
    render.PushFilterMag(TEXFILTER.LINEAR)
    render.OverrideBlend(true, BLEND_ONE, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD, BLEND_ONE, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
    surface.SetMaterial(ss.mat)
    -- pendant le fondu d'ouverture, la couleur baisse avec l'alpha (prémultiplié), sinon le soldat clignote
    local mul = surface.GetAlphaMultiplier and surface.GetAlphaMultiplier() or 1
    surface.SetDrawColor(255 * mul, 255 * mul, 255 * mul, 255)
    surface.DrawTexturedRect(0, 0, w, h)
    render.PopFilterMag()
    render.PopFilterMin()
    render.OverrideBlend(false)
    if F then F.devant(par, w, h, solY) end
    if fond == "monde" then Poussiere(w, h, CurTime()) end
end

-- Les points et les étiquettes, par-dessus la scène (coordonnées du panneau)
function PANEL:Paint(w, h)
    if A.V3 then
        -- barre du haut (06/11) : une barre arrondie par groupe (cadrages, poses), les segments posés dedans
        for _, liste in ipairs({ self.pilulesCadrage or {}, self.pilulesPoses or {} }) do
            local a, b = liste[1], liste[#liste]
            if IsValid(a) and IsValid(b) and a:IsVisible() then
                local x0, y0 = a:GetPos()
                local x1 = b.x + b:GetWide()
                local hh = a:GetTall() + S(6)
                A.Contour(self, x0 - S(3), y0 - S(3), x1 - x0 + S(6), hh, hh / 2, A.Mix(C.ligne, C.bandeau, 0.92), C.ligne, 1)
            end
        end
    end
    local par = self.parent
    local ent = self.ent
    local vue = self.vue
    if not IsValid(ent) or not vue then return end
    local ox, oy = self:LocalToScreen(0, 0)
    local tenue = par:TenueAffichee()
    local modele = ent:GetModel()
    for _, p in ipairs(self.points) do
        local dep = p.depend
        if dep and (tenue.bg[dep.g.id] or 0) == dep.vide then
            p.sx, p.sy = nil, nil
        else
            local a = Ancre(ent, modele, tenue, p)
            p.sx, p.sy = nil, nil
            if a then
                local sx, sy = PZ.Projeter(vue, a)
                if sx then p.sx, p.sy = sx - ox, sy - oy end
            end
            -- hors du cadre (cadrage Tête ou Buste) : le point disparaît avec sa bulle (08/11, son retour : « tu zoomes
            -- sur la tête, tu ne dois pas voir le pantalon » ; avant, il restait en pastille au bord du cadre)
            p.hors = nil
            if p.sx and (p.sx < S(20) or p.sx > w - S(20) or p.sy < S(64) or p.sy > h - S(60)) then
                p.sx, p.sy = nil, nil
                p.hors = true
            end
        end
    end
    -- axe du soldat à l'écran (la cible de la caméra)
    local pcx = PZ.Projeter(vue, self.cible)
    local cx = pcx and (pcx - ox) or w / 2
    -- silhouette du soldat à l'écran : étendue horizontale des os, plus une marge pour la tenue. Les os juste sous le
    -- cadre comptent aussi (zoom sur la tête : les épaules dépassent en bas alors que leurs os sont hors cadre), pas
    -- les mains ni les jambes loin dessous (le recul de la caméra s'emballait)
    local smn, smx = math.huge, -math.huge
    for bi = 0, ent:GetBoneCount() - 1 do
        local nom = ent:GetBoneName(bi)
        if nom and string.find(nom, "ValveBiped", 1, true) then
            local m = ent:GetBoneMatrix(bi)
            if m then
                local bx, by = PZ.Projeter(vue, m:GetTranslation())
                if bx then
                    bx, by = bx - ox, by - oy
                    if by > -h * 0.15 and by < h * 1.25 then smn, smx = math.min(smn, bx), math.max(smx, bx) end
                end
            end
        end
    end
    if smn < smx then
        local ppu = (vue.w / 2) / (math.max(self.dist or 100, 1) * math.tan(math.rad(15)))
        local marge = 4 * ppu + S(14)
        self.silG, self.silD = smn - marge, smx + marge
    else
        self.silG, self.silD = nil, nil
    end
    -- place libre pour les étiquettes : tout le panneau, qui s'arrête à la boîte d'options quand elle est ouverte
    self.zoneG, self.zoneD = 0, w - (IsValid(par.right) and par.right:IsVisible() and 0 or S(40))
    -- le soldat se centre entre les deux colonnes et la caméra recule s'il n'y tient pas : les étiquettes ne se
    -- posent jamais sur lui
    if self.silG then
        local lw = S(LWp())
        local marge = A.V3 and S(34) or S(20)
        local libreG = self.zoneG + S(8) + lw + marge + (self.largeurG or 0) + S(24)
        local libreD = self.zoneD - S(8) - lw - marge - (self.largeurD or 0) - S(24)
        -- la silhouette (pas l'axe : de trois quarts, elle déborde surtout d'un côté) remplit au plus la place libre ;
        -- le soldat reste au milieu de l'écran et ne glisse que du nécessaire pour y tenir (sinon il glisserait à chaque
        -- tour sur lui-même). Glisser de d pixels déplace la silhouette de -d.
        local libre = math.max(libreD - libreG, S(120))
        self.reculVoulu = math.Clamp((self.recul or 1) * (self.silD - self.silG) / libre, 1, 2)
        local d0 = self.decalPx or 0
        local mini, maxi = self.silD - libreD, self.silG - libreG
        local d = mini <= maxi and math.Clamp(-d0, mini, maxi) or (mini + maxi) / 2
        self.decalVoulu = d0 + d
    end
    self:Disposer(w, h, cx)
    DisableClipping(true)
    self:DessinerPoints(w, h, cx)
    DisableClipping(false)

    -- textes centrés sur l'écran (le panneau s'élargit quand la boîte d'options se ferme)
    local mx = ScrW() / 2 - ox
    -- « Aperçu » sous la barre du haut (07/11 : il tombait dessus, caché par le segment « Garde-à-vous »)
    if par.apercu then
        local ya = S(14) + S(34) + S(10)
        if A.V3 then
            surface.SetFont("LBDHArm_Mini")
            local bw = surface.GetTextSize("Aperçu") + S(24)
            A.Arrondi(self, mx - bw / 2, ya, bw, S(26), S(13), C.tuileOr)
            A.Texte("Aperçu", "LBDHArm_Mini", mx, ya + S(13), C.orClair, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            A.Texte("Aperçu", "LBDHArm_Etiq", mx, ya, C.or_, TEXT_ALIGN_CENTER)
        end
    end
    if A.V3 then
        -- aide courte en gris opaque : les bulles cliquables se comprennent seules (« trop de texte », 25/10)
        A.Texte("Clic droit : tourner  ·  Molette : zoom", "LBDHArm_Mini", mx, h - S(26), C.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    else
        local aide = "Clic droit pour tourner  ·  Molette pour zoomer  ·  Cliquer un point pour changer la pièce"
        A.Texte(aide, "LBDHArm_Mini", mx, h - S(26), Color(236, 234, 229, 120), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

vgui.Register("LDT_Closetter_Center_Panel", PANEL, "DPanel")


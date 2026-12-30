-- oink.industries
-- lua source: addons/ark_creator/lua/ark_creator/cl_creator_pilosite.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
-- Tous droits réservés.
-- ───────────────────────────────────────────────────────────────

--  L'ÉTAPE « PILOSITÉ » DU CRÉATEUR : les onglets « Barbe » et « Couleurs ».
--
--  Sortis de cl_creator_ui.lua le 29/12/2026. Ce fichier-là pesait 66 Ko compressés : au-delà de 64, le jeu du joueur ne reçoit
--  pas un fichier, et tout l'écran disparaît sans erreur côté serveur (scripts/verif_taille_client.py).
--
--  L'écran appelle ArkCreator._Pilosite(E) une fois, à son chargement. E prête ses composants, et ce qui change pendant l'usage :
--      E.k() E.frame() E.step()        l'échelle, la fenêtre, l'étape ouverte
--      E.sale() E.zones(v) E.drag(id)  le personnage est à refaire, les zones à recalculer, un curseur est tenu
-- ───────────────────────────────────────────────────────────────

ArkCreator = ArkCreator or {}

function ArkCreator._Pilosite(E)
local CAT, M, L, X, Y, Snd, img, imgC = E.CAT, E.M, E.L, E.X, E.Y, E.Snd, E.img, E.imgC
local C_W, C_GOLD, C_PLACE, C_TXT, P2, VIG_CHEVEU, CR, D = E.C_W, E.C_GOLD, E.C_PLACE, E.C_TXT, E.P2, E.VIG_CHEVEU, E.CR, E.D
local hoverAmt, scrollCoul, anim, defile, Suivre, Pos, Defilement, sliderX = E.hoverAmt, E.scrollCoul, E.anim, E.defile, E.Suivre, E.Pos, E.Defilement, E.sliderX
local sliderFromMouse, bandeTeintes, drawOnglet, TETE_DEFAUT, SigLibre, BodygroupCheveux, PeindreTete = E.sliderFromMouse, E.bandeTeintes, E.drawOnglet, E.TETE_DEFAUT, E.SigLibre, E.BodygroupCheveux, E.PeindreTete

-- ═══════════════════════════════════════════════════════════════
--  ÉTAPE « PILOSITÉ », ONGLET « BARBE » (ark_pilosite)
-- ═══════════════════════════════════════════════════════════════
--
-- Un onglet de l'étape 3 et pas une étape de plus : les numéros d'étapes sont
-- lus partout. Une rangée par zone du visage, avec une vraie tête par choix,
-- un curseur de longueur, et une couleur pour l'ensemble.
--
-- AUCUN ASSET NEUF : le panneau est celui de l'étape, recomposé en quatre bandes
-- pour n'en garder que le titre et la boîte des couleurs.
--
-- Dans D : pil_<zone> = le choix (0 = rien), pill_<zone> = la longueur (1..10),
-- pilCoul = la teinte du catalogue (0 = celle des sourcils), pilLibre et
-- pilH/S/V = la couleur libre, comme les cheveux.
--
-- Tout est posé sur ArkCreator : ce fichier est près du plafond de 200 locales,
-- ArkCreator.Open de celui des 60 upvalues. ARK_PILOSITE se lit à l'usage, son
-- addon est chargé après celui-ci.
do
    local B = {
        -- 12/12 : six lignes au lieu de cinq (la moustache en a deux, quatre cases
        -- par ligne au plus : la cinquieme sortirait du cadre). Elles tiennent dans
        -- le meme cadre, plus serrees.
        y0 = 308, pas = 60, parLigne = 4,
        nom = { x = 1318 },
        piste = { x = 1324, w = 160 },
        case = { x = 1508, w = 54, h = 54, pas = 62 },
        suit = { x = 1312, y = 748, w = 190, h = 32 },
        coul = { x = 1336, y = 816, lbl = 794, vw = 412, pas = 58, w = 49.5, h = 51.5,
                 cle = "ba", cleG = "baFlG", cleD = "baFlD", defile = "coulBa" },
    }
    local CRANS   = 10
    local CHIFFRE = {}
    for i = 1, CRANS do CHIFFRE[i] = tostring(i) end
    local possible = false

    -- Les clés et les identifiants de zones, assemblés une fois : ils sont lus
    -- à chaque image.
    local cles
    local function Zones()
        if cles or not ARK_PILOSITE then return cles end
        cles = {}
        local rang = 0
        for i, z in ipairs(ARK_PILOSITE.ZONES) do
            -- sans le second modele, ses coupes ne sont pas proposees (NbChoix)
            local n = ARK_PILOSITE.NbChoix and ARK_PILOSITE.NbChoix(z) or #z.choix
            local t = { cle = z.cle, nom = z.nom, n = n, choix = "pil_" .. z.cle, long = "pill_" .. z.cle, cases = {},
                        y = B.y0 + rang * B.pas, px = {}, py = {} }
            for j = 0, t.n do
                t.cases[j] = "pilC" .. i .. "_" .. j
                t.px[j] = B.case.x + (j % B.parLigne) * B.case.pas
                t.py[j] = t.y + math.floor(j / B.parLigne) * B.pas
            end
            rang = rang + math.floor(t.n / B.parLigne) + 1
            cles[i] = t
        end
        B.lignes = rang
        return cles
    end

    -- Vrai quand l'onglet Barbe est à l'écran. `possible` est relevé à la pose
    -- des zones cliquables : le dessin et les clics disent la même chose.
    function ArkCreator._BarbeActive()
        return E.step() == 3 and possible and D.pilOnglet == 2
    end

    function ArkCreator._BarbeReset(dest)
        for _, z in ipairs(Zones() or {}) do dest[z.choix], dest[z.long] = 0, CRANS end
        dest.pilOrigine = nil
    end

    -- La couleur choisie, en trois nombres ; nil = celle des sourcils.
    local function Couleur()
        local r, g, b
        if D.pilLibre then
            -- La couleur relue de la fiche repart telle quelle tant qu'on n'y
            -- touche pas : l'aller-retour par le nuancier l'arrondirait.
            local o = D.pilOrigine
            if o and o.h == D.pilH and o.s == D.pilS and o.v == D.pilV then return { o.r, o.g, o.b } end
            r, g, b = ArkCreator._NuancierRGB("pil")
        elseif (D.pilCoul or 0) > 0 and ARK_TeinteDePlanche then
            r, g, b = ARK_TeinteDePlanche(CAT.Pick(CAT.Cheveux, D.pilCoul))
        end
        return r and { math.Round(r), math.Round(g), math.Round(b) } or nil
    end

    --- Ce qui part au serveur et sur le mannequin ; false = pas de pilosité.
    -- `false` et pas nil : un champ absent veut dire « écran d'avant », et le
    -- serveur garde alors la pilosité de la fiche.
    function ArkCreator._BarbeChoix()
        if D.sexe ~= "homme" or not Zones() then return false end
        local d, porte = { choix = {}, longueur = {} }, false
        for _, z in ipairs(cles) do
            local c = D[z.choix] or 0
            d.choix[z.cle]    = c
            d.longueur[z.cle] = (D[z.long] or CRANS) - 1
            if c > 0 then porte = true end
        end
        if not porte then return false end
        d.teinte = Couleur()
        return d
    end

    --- Remplit l'écran depuis les formes d'un personnage (le chirurgien).
    function ArkCreator._BarbeDepuis(dest, flexes)
        ArkCreator._BarbeReset(dest)
        local d = ARK_PILOSITE and ARK_PILOSITE.Trouver(flexes)
        if not d then return end
        for _, z in ipairs(Zones()) do
            local c = d.choix[z.cle]
            dest[z.choix] = c
            if c > 0 then dest[z.long] = d.longueur[z.cle] + 1 end
        end
        local t = d.teinte
        if not t then return end
        for i, chemin in ipairs(CAT.Cheveux) do
            local r, g, b
            if ARK_TeinteDePlanche then r, g, b = ARK_TeinteDePlanche(chemin) end
            if r == t[1] and g == t[2] and b == t[3] then dest.pilCoul = i return end
        end
        if not ARK_MARQUES then return end
        local h, s, v = ARK_MARQUES.RGBversHSV(t[1], t[2], t[3])
        dest.pilLibre = true
        dest.pilH, dest.pilS, dest.pilV = math.Round(h), math.Round(s * 100), math.Round(v * 100)
        dest.pilOrigine = { h = dest.pilH, s = dest.pilS, v = dest.pilV, r = t[1], g = t[2], b = t[3] }
    end

    --- Pose les zones de l'onglet ; vrai quand il remplace celles des cheveux.
    function ArkCreator._BarbeZones(z)
        possible = D.sexe == "homme" and Zones() ~= nil
            and ARK_PILOSITE.Disponible ~= nil and ARK_PILOSITE.Disponible()
        if not possible or D.pilOnglet ~= 2 then return false end
        for _, zn in ipairs(cles) do
            z(zn.long, B.piste.x - 8, zn.y + 24, B.piste.w + 16, 36)
            for j = 0, zn.n do z(zn.cases[j], zn.px[j], zn.py[j], B.case.w, B.case.h) end
        end
        z("pilSuit", B.suit.x, B.suit.y, B.suit.w, B.suit.h)
        z("pilCoul", B.coul.x, B.coul.y - 3, B.coul.vw, B.coul.h + 6)
        z("baFlG", P2.flG.x, B.coul.y + P2.flG.dy, P2.flG.w, P2.flG.h)
        z("baFlD", P2.flD.x, B.coul.y + P2.flD.dy, P2.flD.w, P2.flD.h)
        return true
    end

    function ArkCreator._BarbePossible() return possible end

    -- ark_cr_panel_pilo.png (1205 x 1521 px, rendu à la moitié), en quatre bandes
    -- sans le texte du milieu : le titre et le haut de la première boîte, le corps
    -- de cette boîte étiré, son bas, puis la boîte des couleurs entière. Bords
    -- arrondis au pixel : des bords flottants laisseraient des joints.
    local BANDES = { { 180, 0, 255 }, { 307.5, 310, 700 }, { 660, 700, 745 }, { 682.5, 1005, 1521 } }
    local function Panneau(bandes, bas)
        bandes, bas = bandes or BANDES, bas or 940.5
        surface.SetMaterial(M("ark_cr_panel_pilo"))
        surface.SetDrawColor(255, 255, 255, 255)
        local p = P2.panel
        local x0, x1 = math.floor(X(p.x)), math.floor(X(p.x + p.w))
        for i = 1, #bandes do
            local b, suite = bandes[i], bandes[i + 1]
            local y0, y1 = math.floor(Y(b[1])), math.floor(Y(suite and suite[1] or bas))
            surface.DrawTexturedRectUV(x0, y0, x1 - x0, y1 - y0, 0, b[2] / 1521, 1, b[3] / 1521)
        end
    end
    ArkCreator._BarbePanneau = Panneau

    -- L'onglet « Cheveux » : une rangée de coupes de plus, et pas de cadre des couleurs.
    local CHEVEUX = { { 180, 0, 310 }, { 335, 310, 700 }, { 594, 700, 1005 }, { 746.5, 1470, 1521 } }
    function ArkCreator._PilPanneauCheveux() Panneau(CHEVEUX, 772) end

    function ArkCreator._BarbeDessiner()
        Panneau()
        ArkCreator._PilOnglets()
        local pi, ca = B.piste, B.case
        for _, z in ipairs(cles) do
            local y = z.y
            local c = D[z.choix] or 0
            draw.SimpleText(z.nom, "ArkCr_Lbl", X(B.nom.x), Y(y + 6), c > 0 and C_W or C_PLACE,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            img("ark_cr_piste_mini", pi.x, y + 42, pi.w, 3, c > 0 and 255 or 70)
            if c > 0 then
                draw.SimpleText(CHIFFRE[D[z.long]] or "", "ArkCr_Val", X(pi.x + pi.w), Y(y + 9), C_GOLD,
                    TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
                img("ark_cr_curseur_mini", sliderX(pi.x, pi.w, Pos(z.long), CRANS) - 17.5, y + 25.75, 35, 35.5)
            end
            -- Ici les cadres seulement : les têtes sont des panneaux enfants, et le
            -- parent peint avant eux.
            for j = 0, z.n do
                local x, yc = z.px[j], z.py[j]
                if c == j then
                    imgC("ark_cr_slot_hair", x - 3, yc - 3, ca.w + 6, ca.h + 6, C_GOLD.r, C_GOLD.g, C_GOLD.b, 255)
                else
                    img("ark_cr_slot_hair", x, yc, ca.w, ca.h)
                end
                local hv = hoverAmt[z.cases[j]] or 0
                if hv > 0.02 and c ~= j then
                    surface.SetDrawColor(255, 255, 255, 18 * hv)
                    surface.DrawRect(X(x), Y(yc), L(ca.w), L(ca.h))
                end
            end
            draw.SimpleText("-", "ArkCr_Lbl", X(ca.x + ca.w / 2), Y(y + ca.h / 2), C_PLACE,
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        local s = B.suit
        drawOnglet(s.x, s.y, s.w, s.h, "Comme les sourcils", not D.pilLibre and (D.pilCoul or 0) == 0, "pilSuit", true)
        bandeTeintes(B.coul, math.min(CR.couleurCheveux, VIG_CHEVEU), "pil", D.pilCoul, D.pilLibre, "")
    end

    --- clic ; vrai s'il a été traité
    function ArkCreator._BarbeClic(id, mx)
        if string.sub(id, 1, 3) ~= "pil" then return false end
        if string.sub(id, 1, 5) == "pill_" then
            if (D["pil_" .. string.sub(id, 6)] or 0) > 0 then E.drag(id) end
            return true
        end
        if id == "pilSuit" then
            Snd("click")
            D.pilLibre, D.pilCoul = false, 0
            E.sale()
            return true
        end
        if id == "pilCoul" then
            local nb = math.min(CR.couleurCheveux, VIG_CHEVEU)
            local i = math.floor((mx - X(B.coul.x) + L(Defilement(B.coul.defile))) / L(B.coul.pas)) + 1
            if i == nb + 1 then
                Snd("click")
                ArkCreator._NuancierOuvrir("pil", "COULEUR DE LA BARBE")
            elseif i >= 1 and i <= nb then
                Snd("click")
                D.pilCoul, D.pilLibre = i, false
                E.sale()
            end
            return true
        end
        local i, j = string.match(id, "^pilC(%d+)_(%d+)$")
        local z = i and cles[tonumber(i)]
        if z then
            j = tonumber(j)
            if D[z.choix] ~= j then
                Snd("click")
                D[z.choix] = j
                E.sale()
            end
            return true
        end
        return false
    end

    --- glissement d'un curseur de longueur ; vrai s'il a été traité
    function ArkCreator._BarbeGlisse(quoi, mx)
        if not isstring(quoi) or string.sub(quoi, 1, 5) ~= "pill_" then return false end
        local n = math.Clamp(math.Round(sliderFromMouse(mx, B.piste.x, B.piste.w, CRANS)), 1, CRANS)
        if n ~= D[quoi] then
            D[quoi] = n
            E.sale()
            Snd("hover")
        end
        return true
    end

    --- molette sur la bande de teintes ; vrai si elle a été traitée
    function ArkCreator._BarbeMolette(id, delta)
        if id ~= "pilCoul" and id ~= "baFlG" and id ~= "baFlD" then return false end
        scrollCoul.ba = math.Clamp(scrollCoul.ba - delta * B.coul.pas, 0, ArkCreator._MaxDefile("coul"))
        return true
    end

    function ArkCreator._BarbeCentrer()
        local b = B.coul
        local v = math.Clamp((math.max(1, D.pilCoul or 0) - 1) * b.pas - (b.vw - b.w) / 2, 0, ArkCreator._MaxDefile("coul"))
        scrollCoul.ba, defile[b.defile] = v, v
    end

    -- ---------- les vignettes : une vraie tête par choix ----------
    --
    -- Dix panneaux, jamais recyclés. La tête est celle du personnage en cours
    -- (peau, bouche, nez, couleur), crâne nu pour que rien ne couvre les favoris.
    local boite, vignettes, vSig = nil, {}, nil

    -- Cadrage par choix, en unités de modèle : hauteur du centre au-dessus de
    -- l'os de tête (qui est au niveau de la bouche), hauteur visible, angle,
    -- avancée du centre.
    local CADRES = {
        moustache = { { 0.5, 5.2, 24, 3 }, { 0.5, 5.2, 24, 3 }, { -0.1, 6.4, 24, 3 },
                      { 0.5, 5.2, 24, 3 }, { 0.5, 5.2, 26, 3 }, { -1.8, 8.6, 24, 2.6 } },
        menton    = { { 0.1, 5.2, 24, 2.6 }, { -0.5, 6.2, 24, 2.6 }, { -2.7, 10.2, 24, 2.2 } },
        barbe     = { { -0.1, 7, 32, 2 }, { -0.1, 7, 32, 2 } },
        favoris   = { { 1.9, 7.6, 58, 1 }, { 1.9, 7.6, 58, 1 }, { 1.9, 7.6, 58, 1 } },
        ombre     = { { 0.9, 7, 32, 2 } },
    }
    local CADRE, DIST = { 0.2, 8.5, 28, 2 }, 40

    local function Cadrer(p, ent)
        ent:SetupBones()
        local os = ent:LookupBone("ValveBiped.Bip01_Head1")
        local m  = os and ent:GetBoneMatrix(os)
        if not m then return end
        -- Les axes de cet os : X vers le haut du crâne, -Y vers l'avant, penchés de dix degrés.
        local a, c = m:GetAngles(), p.ArkCadre
        local avant, haut = a:Right() * 0.985 + a:Forward() * 0.172, a:Forward() * 0.985 - a:Right() * 0.172
        local centre = m:GetTranslation() + haut * c[1] + avant * c[4]
        local r = math.rad(c[3])
        p:SetFOV(math.deg(2 * math.atan(c[2] / 2 / DIST)))
        p:SetLookAt(centre)
        p:SetCamPos(centre + (avant * math.cos(r) + a:Up() * math.sin(r)) * DIST)
        p.ArkCadree = (p.ArkCadree or 0) + 1
    end

    local function Habiller(p)
        local ent = p:GetEntity()
        if not IsValid(ent) then return end
        local bg = BodygroupCheveux(ent)
        if bg >= 0 then ent:SetBodygroup(bg, ARK_HAIR_BG_CHAUVE or 1) end
        PeindreTete(ent)
        if ARK_MateriauCheveuxCaches then ent:SetSubMaterial(5, ARK_MateriauCheveuxCaches()) end

        local d = { choix = { [p.ArkZone] = p.ArkChoix }, longueur = {}, teinte = Couleur() }
        local fx = {}
        for _, cat in ipairs({ "yeux", "sourcils", "machoire", "nez" }) do
            local nom = CAT.Morph(cat, D.sexe, D[cat])
            if nom then fx[nom] = 1 end
        end
        ARK_PILOSITE.Ecrire(fx, d)
        ent.ARK_Flexes = fx
    end

    local function CreerVignettes()
        boite = vgui.Create("DPanel", E.frame())
        boite:SetMouseInputEnabled(false)
        boite.Paint = function() end
        vignettes, vSig = {}, nil
        for i, z in ipairs(cles) do
            for j = 1, z.n do
                local p = vgui.Create("DModelPanel", boite)
                if p.SetPaintBackground then p:SetPaintBackground(false) end
                p:SetMouseInputEnabled(false)
                p:SetAnimated(false)
                p.ArkZone, p.ArkChoix, p.ArkX, p.ArkY = z.cle, j, z.px[j] - B.case.x, z.py[j] - B.y0
                p.ArkCadre = CADRES[z.cle] and CADRES[z.cle][j] or CADRE
                p.LayoutEntity = function(self, ent)
                    -- plusieurs fois : les os d'une entité neuve ne sont pas prêts
                    if (self.ArkCadree or 0) < 5 then Cadrer(self, ent) end
                end
                -- Les formes d'une entité neuve ne sont pas lisibles tout de
                -- suite : on les pose au premier dessin qui les connaît.
                p.PreDrawModel = function(_, ent)
                    local fx = ent.ARK_Flexes
                    if fx and ent.ArkVigPosee ~= fx and ent:GetFlexNum() > 0 then
                        ent.ArkVigPosee = fx
                        for n = 0, ent:GetFlexNum() - 1 do ent:SetFlexWeight(n, fx[ent:GetFlexName(n)] or 0) end
                    end
                end
                p.PostDrawModel = function(_, ent)
                    if ARK_DessinerCheveux then ARK_DessinerCheveux(ent) end
                end
                p:SetModel(TETE_DEFAUT)
                -- meme echelle des formes que la tete du perso (yeux : trait et cils)
                if IsValid(p:GetEntity()) then p:GetEntity():SetFlexScale(ARK_TETE_ECHELLE_FLEX or 1.08) end
                vignettes[#vignettes + 1] = p
            end
        end
    end

    -- Ce qui change l'aspect d'une vignette, replié en quatre nombres comparés à
    -- chaque image.
    local sigA, sigB, sigC, sigD = -1, -1, -1, -1
    function ArkCreator._MajBarbe()
        local visible = IsValid(E.frame()) and ArkCreator._BarbeActive()
            and not (ArkCreator._NuancierOuvert and ArkCreator._NuancierOuvert())
        if not visible then
            if IsValid(boite) then boite:SetVisible(false) end
            return
        end
        if not IsValid(boite) then CreerVignettes() end
        boite:SetVisible(true)
        if boite.ArkK ~= E.k() then
            boite.ArkK = E.k()
            local ca = B.case
            boite:SetPos(X(ca.x), Y(B.y0))
            boite:SetSize(L(B.parLigne * ca.pas), L(B.lignes * B.pas))
            for _, p in ipairs(vignettes) do
                p:SetPos(L(p.ArkX + 2), L(p.ArkY + 2))
                p:SetSize(L(ca.w - 4), L(ca.h - 4))
            end
        end
        local a = SigLibre("pil") + (D.pilCoul or 0) * 1e10
        local b = SigLibre("sourc") + (D.couleurSourcils or 0) * 1e10
        local c = SigLibre("chev") + (D.couleurCheveux or 0) * 1e10
        local d = (D.peau or 0) + (D.machoire or 0) * 1e2 + (D.nez or 0) * 1e4 + (D.sourcils or 0) * 1e6 + (D.yeux or 0) * 1e8
        if not vSig or a ~= sigA or b ~= sigB or c ~= sigC or d ~= sigD then
            vSig, sigA, sigB, sigC, sigD = true, a, b, c, d
            for _, p in ipairs(vignettes) do Habiller(p) end
        end
    end

    function ArkCreator._BarbeAnimer()
        for _, z in ipairs(Zones() or {}) do Suivre(anim, z.long, D[z.long] or CRANS, 17) end
    end

    function ArkCreator._BarbeLiberer()
        if IsValid(boite) then boite:Remove() end
        boite, vignettes, vSig = nil, {}, nil
    end
end

-- ═══════════════════════════════════════════════════════════════
--  ÉTAPE « PILOSITÉ », ONGLET « COULEURS » (29/12/2026, sh_ark_cheveux2.lua)
-- ═══════════════════════════════════════════════════════════════
--
-- Deux couleurs au plus : une seule, un dégradé ou des mèches. Trois vraies têtes montrent la coupe en
-- cours dans chaque façon ; dessous, les bandes de teintes, deux curseurs, des duos tout prêts, puis les sourcils.
-- « Une couleur » ne montre qu'une bande : la seconde et ses réglages n'apparaissent que si on les veut.
--
-- Dans D : chevMode ("" une seule, d ou m), chevP1 et chevP2 (0..100, par pas de 5), et la seconde couleur sous la
-- forme de la première : couleurCheveux2 (la pastille), chev2Libre et chev2H/S/V (la couleur libre).
--
-- Dans une fonction et pas dans un bloc `do` : voir OUTILS, plus bas (plafond de 200 locales).
(function()
    -- « Pointes » (p) est fermé dans sh_ark_cheveux2.lua : trois vignettes, plus larges, sur la même largeur.
    local MODES = { "", "d", "m" }
    local TITRES = { "Une couleur", "Dégradé", "Mèches" }
    local C = {
        onglet = { droite = 1782, y = 240, h = 30, air = 5 },
        tete   = { x = 1312, w = 147, pas = 156 },
        a      = { x = 1336, vw = 412, pas = 58, w = 49.5, h = 51.5, cle = "ch", cleG = "chFlG", cleD = "chFlD", defile = "coulCh" },
        b      = { x = 1336, vw = 412, pas = 58, w = 49.5, h = 51.5, cle = "c2", cleG = "c2FlG", cleD = "c2FlD", defile = "coulC2" },
        s      = { x = 1336, vw = 412, pas = 58, w = 49.5, h = 51.5, cle = "so", cleG = "soFlG", cleD = "soFlD", defile = "coulSo" },
        inverse = { x = 1686, w = 92, h = 34 },
        piste  = { w = 212, x1 = 1313.75, x2 = 1555.25 },
        duo    = { x = 1312, w = 49.5, h = 44, pas = 58.6 },
        crans  = 21,
    }
    -- Des duos tout prêts : première, seconde. Un clic les pose ; tout se règle ensuite.
    local DUOS = {
        { 26, 23, 26, 158, 27, 36 }, { 24, 24, 32, 45, 98, 190 }, { 224, 222, 226, 214, 122, 160 }, { 84, 42, 126, 196, 200, 212 },
        { 26, 36, 66, 52, 176, 176 }, { 72, 46, 34, 196, 108, 46 }, { 120, 34, 26, 226, 176, 92 }, { 30, 30, 32, 218, 218, 222 },
    }
    local CHIFFRES = {}
    for i = 0, 20 do CHIFFRES[i + 1] = tostring(i * 5) end

    local function Dispo() return ARK_CHEVEUX2 ~= nil and ARK_MARQUES ~= nil end

    -- Une coupe qui garde son propre dessin n'a qu'une couleur. autre : "c2_" pour celle qui n'est pas à l'écran.
    local function Compatible(autre)
        return Dispo() and ARK_CHEVEUX2.Compatible(CAT.CoiffureGlobale(D[(autre or "") .. "cheveux"], D.sexe))
    end

    -- Les hauteurs, selon ce qui est montré : le cadre se resserre sur « Une couleur » et sur une coupe qui n'en prend
    -- qu'une. Chez le chirurgien, « Coiffure 1 » et « Coiffure 2 » occupent le haut du cadre.
    local PANNEAU = { { 180, 0, 255 }, { 307.5, 310, 700 }, { 0, 700, 745 }, { 0, 1005, 1050 }, { 0, 1100, 1440 }, { 0, 1440, 1521 } }
    local pose, bas = "", 0
    local function Placer()
        local ok, deux, e = Compatible(), D.chevMode ~= "", ArkCreator.Edition ~= nil and ArkCreator.Edition ~= false
        local cle = (e and "e" or "c") .. (ok and (deux and "2" or "1") or "0")
        if cle == pose then return ok, deux end
        pose = cle E.zones("")
        C.tete.y, C.tete.h, C.noms = e and 343 or 306, e and 95 or 92, e and 449 or 409
        local y = e and 485 or 447
        C.a.lbl, C.a.y = y - 20, y
        y = y + C.a.h
        if ok and deux then
            C.inverse.y, C.b.lbl, C.b.y = y + 4, y + 12, y + 44
            C.piste.y = C.b.y + 100
            y = C.piste.y + 13
        end
        if ok then
            C.duo.lbl, C.duo.y = y + 13, y + 34
            y = C.duo.y + C.duo.h
        end
        y = y + 14                          -- le bas du premier cadre ; le second commence dix-neuf points plus loin
        PANNEAU[3][1], PANNEAU[4][1], PANNEAU[5][1] = y - 11, y + 11.5, y + 34
        C.s.lbl, C.s.y = y + 32, y + 53
        y = C.s.y + C.s.h + 14
        PANNEAU[6][1], bas = y - 11.5, y + 29
        return ok, deux
    end

    -- Une couleur de l'écran, en 0..255. p : "chev" (la première) ou "chev2" (la seconde), avec "c2_" devant pour l'autre coupe.
    local function RGB(p)
        if D[p .. "Libre"] then return ArkCreator._NuancierRGB(p) end
        local i = string.sub(p, -1) == "2" and string.sub(p, 1, -6) .. "couleurCheveux2" or string.sub(p, 1, -5) .. "couleurCheveux"
        local r, g, b
        if ARK_TeinteDePlanche then r, g, b = ARK_TeinteDePlanche(CAT.Pick(CAT.Cheveux, D[i])) end
        return r or 255, g or 255, b or 255
    end

    --- La chaîne à deux couleurs ; nil quand il n'y en a qu'une. autre : "c2_" pour la coupe qui n'est pas à l'écran.
    function ArkCreator._DeuxCouleurs(autre, mode, p1, p2)
        autre = autre or ""
        mode = mode or D[autre .. "chevMode"]
        if not Dispo() or not mode or mode == "" then return nil end
        local r, g, b = RGB(autre .. "chev")
        local r2, g2, b2 = RGB(autre .. "chev2")
        return ARK_CHEVEUX2.Ecrire({ r / 255, g / 255, b / 255 }, mode, p1 or D[autre .. "chevP1"], p2 or D[autre .. "chevP2"],
            { r2 / 255, g2 / 255, b2 / 255 })
    end

    --- Ce que porte le personnage : une seule couleur si la coupe n'en prend qu'une.
    function ArkCreator._CouleurPortee()
        return Compatible() and ArkCreator._CheveuxChoisis() or ArkCreator._PremiereCouleur()
    end

    --- Ce qui part au serveur pour une coupe : ajoute les deux couleurs à `out`.
    function ArkCreator._CouleursEnvoi(out, autre)
        autre = autre or ""
        local mode = D[autre .. "chevMode"]
        if mode == "" or not Compatible(autre) then return out end
        out.chevMode, out.chevP1, out.chevP2 = mode, D[autre .. "chevP1"], D[autre .. "chevP2"]
        out.chevRGB, out.chev2RGB = { RGB(autre .. "chev") }, { RGB(autre .. "chev2") }
        return out
    end

    -- Une couleur relue : la pastille du catalogue si c'en est une, sinon la couleur libre.
    local function Reprendre(cible, p, index, c)
        local r, g, b = math.Round(c[1] * 255), math.Round(c[2] * 255), math.Round(c[3] * 255)
        for i, chemin in ipairs(CAT.Cheveux) do
            local r2, g2, b2
            if ARK_TeinteDePlanche then r2, g2, b2 = ARK_TeinteDePlanche(chemin) end
            if r == r2 and g == g2 and b == b2 then
                cible[index], cible[p .. "Libre"] = i, false
                return
            end
        end
        ArkCreator._ReprendreCouleur(cible, p, string.format("%.4f,%.4f,%.4f", c[1], c[2], c[3]))
    end

    --- Relit la couleur d'une fiche, une ou deux couleurs. autre : "" ou "c2_".
    function ArkCreator._CheveuxDepuis(cible, autre, valeur)
        local l = Dispo() and ARK_CHEVEUX2.Lire(valeur)
        if l and not ARK_CHEVEUX2.Ouvert(l.mode) then l, valeur = nil, ARK_CHEVEUX2.Premiere(valeur) end
        if not l then
            cible[autre .. "chevMode"] = ""
            cible[autre .. "couleurCheveux"] = CAT.IndexCouleurCheveux(valeur)
            ArkCreator._ReprendreCouleur(cible, autre .. "chev", valeur)
            return
        end
        cible[autre .. "chevMode"], cible[autre .. "chevP1"], cible[autre .. "chevP2"] = l.mode, l.p1, l.p2
        Reprendre(cible, autre .. "chev", autre .. "couleurCheveux", l.a)
        Reprendre(cible, autre .. "chev2", autre .. "couleurCheveux2", l.b)
    end

    --- Les sourcils prennent la première couleur des cheveux.
    function ArkCreator._SourcilsSuivent(cible)
        cible.couleurSourcils, cible.sourcLibre = cible.couleurCheveux, cible.chevLibre
        cible.sourcH, cible.sourcS, cible.sourcV = cible.chevH, cible.chevS, cible.chevV
    end

    function ArkCreator._CouleursActive()
        return E.step() == 3 and D.pilOnglet == 3 and Dispo()
    end

    -- ---------- les onglets de l'étape : Cheveux, Couleurs, Barbe ----------
    local LISTE = { { 1, "Cheveux", "pilOng1" }, { 3, "Couleurs", "pilOng3" }, { 2, "Barbe", "pilOng2" } }

    -- La place et la largeur de l'onglet i, comptées depuis la droite ; nil s'il n'existe pas ici.
    -- À trois, ils se serrent : à leur largeur habituelle, le premier couvrirait le sous-titre.
    local function Onglet(i)
        local barbe, deux = ArkCreator._BarbePossible(), Dispo()
        if (i == 1 and not barbe and not deux) or (i == 2 and not deux) or (i == 3 and not barbe) then return nil end
        local apres = (i < 3 and barbe and 1 or 0) + (i < 2 and deux and 1 or 0)
        local w = (barbe and deux) and 68 or 92
        return C.onglet.droite - w - apres * (w + C.onglet.air), w
    end

    function ArkCreator._PilOnglets()
        for i = 1, 3 do
            local o, x, w = LISTE[i], Onglet(i)
            if x then
                local ici = D.pilOnglet == o[1]
                    or (i == 1 and not ArkCreator._BarbeActive() and not ArkCreator._CouleursActive())
                drawOnglet(x, C.onglet.y, w, C.onglet.h, o[2], ici, o[3], true)
            end
        end
    end

    --- Les zones des trois onglets, puis celles de l'onglet ouvert ; faux quand c'est « Cheveux ».
    function ArkCreator._PiloZones(z)
        local barbe = ArkCreator._BarbeZones(z)
        for i = 1, 3 do
            local x, w = Onglet(i)
            if x then z(LISTE[i][3], x, C.onglet.y, w, C.onglet.h) end
        end
        return barbe or ArkCreator._CouleursZones(z)
    end

    function ArkCreator._CouleursZones(z)
        if not ArkCreator._CouleursActive() then return false end
        local ok, deux = Placer()
        E.zones("1")
        ArkCreator._CoupeZones(z)
        local function Bande(id, b)
            z(id, b.x, b.y - 3, b.vw, b.h + 6)
            z(b.cleG, P2.flG.x, b.y + P2.flG.dy, P2.flG.w, P2.flG.h)
            z(b.cleD, P2.flD.x, b.y + P2.flD.dy, P2.flD.w, P2.flD.h)
        end
        for i = 1, #MODES do z("dcMode" .. i, C.tete.x + (i - 1) * C.tete.pas, C.tete.y, C.tete.w, C.tete.h + 24) end
        Bande("coulCheveux", C.a)
        Bande("coulSourcils", C.s)
        if not ok then return true end
        for i = 1, #DUOS do z("dcDuo" .. i, C.duo.x + (i - 1) * C.duo.pas, C.duo.y, C.duo.w, C.duo.h) end
        if not deux then return true end
        Bande("dcSeconde", C.b)
        z("dcInverser", C.inverse.x, C.inverse.y, C.inverse.w, C.inverse.h)
        z("dcP1", C.piste.x1 - 8, C.piste.y - 17, C.piste.w + 16, 36)
        z("dcP2", C.piste.x2 - 8, C.piste.y - 17, C.piste.w + 16, 36)
        return true
    end

    -- Un duo : la première couleur en haut, la seconde en bas, fondues entre les deux.
    local FONDU = Material("vgui/gradient-d")
    local function Duo(d, x, y, w, h, a)
        local x0, y0, l, t = math.floor(X(x)), math.floor(Y(y)), math.floor(L(w)), math.floor(L(h))
        local q = math.floor(t * 0.2)
        surface.SetDrawColor(d[1], d[2], d[3], a)
        surface.DrawRect(x0, y0, l, t - q)
        surface.SetMaterial(FONDU)
        surface.SetDrawColor(d[4], d[5], d[6], a)
        surface.DrawTexturedRect(x0, y0 + q, l, t - q - q)
        surface.DrawRect(x0, y0 + t - q, l, q)
    end

    local function Cadre(x, y, w, h)
        surface.SetDrawColor(C_GOLD.r, C_GOLD.g, C_GOLD.b, 255)
        surface.DrawOutlinedRect(math.floor(X(x - 3)), math.floor(Y(y - 3)), math.ceil(L(w + 6)), math.ceil(L(h + 6)),
            math.max(2, math.Round(L(3))))
    end

    function ArkCreator._CouleursDessiner()
        local ok, deux = Placer()
        ArkCreator._BarbePanneau(PANNEAU, bas)
        ArkCreator._PilOnglets()
        ArkCreator._CoupeOnglets()
        local te = C.tete
        for i = 1, #MODES do
            local x = te.x + (i - 1) * te.pas
            local sel = ok and D.chevMode == MODES[i] or (not ok and i == 1)
            img("ark_cr_slot_hair", x, te.y, te.w, te.h, (ok or i == 1) and 255 or 90)
            if sel then Cadre(x, te.y, te.w, te.h) end
            local hv = hoverAmt["dcMode" .. i] or 0
            if hv > 0.02 and not sel and ok then
                surface.SetDrawColor(255, 255, 255, 18 * hv)
                surface.DrawRect(X(x), Y(te.y), L(te.w), L(te.h))
            end
            draw.SimpleText(TITRES[i], "ArkCr_Lbl", X(x + te.w / 2), Y(C.noms), sel and C_GOLD or ((ok or i == 1) and C_TXT or C_PLACE),
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        local nbc = math.min(CR.couleurCheveux, VIG_CHEVEU)
        bandeTeintes(C.a, nbc, "chev", D.couleurCheveux, D.chevLibre, not ok and "Couleur de cette coupe" or deux and "Première couleur" or "Couleur")
        if ok and deux then
            bandeTeintes(C.b, nbc, "chev2", D.couleurCheveux2, D.chev2Libre, "Seconde couleur")
            drawOnglet(C.inverse.x, C.inverse.y, C.inverse.w, C.inverse.h, "Inverser", false, "dcInverser", true)
            local re = ARK_CHEVEUX2.MODES[D.chevMode].reglages
            for i = 1, 2 do
                local x = (i == 1) and C.piste.x1 or C.piste.x2
                local cle = (i == 1) and "chevP1" or "chevP2"
                draw.SimpleText(re[i].nom, "ArkCr_Lbl", X(x), Y(C.piste.y - 35), C_W, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                img("ark_cr_piste_mini", x, C.piste.y - 1.5, C.piste.w, 3)
                draw.SimpleText(CHIFFRES[D[cle] / 5 + 1] or "", "ArkCr_Lbl", X(x + C.piste.w), Y(C.piste.y - 35), C_GOLD,
                    TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
                img("ark_cr_curseur_mini", x + (anim[cle] or D[cle]) / 100 * C.piste.w - 17.5, C.piste.y - 17.75, 35, 35.5)
            end
        end
        if ok then
            local du = C.duo
            local r, g, b = RGB("chev")
            local r2, g2, b2 = RGB("chev2")
            draw.SimpleText("Duos", "ArkCr_Lbl", X(P2.coulLbl.x), Y(du.lbl), C_W, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            for i, d in ipairs(DUOS) do
                local x = du.x + (i - 1) * du.pas
                local porte = deux and math.abs(r - d[1]) + math.abs(g - d[2]) + math.abs(b - d[3]) + math.abs(r2 - d[4])
                    + math.abs(g2 - d[5]) + math.abs(b2 - d[6]) < 3
                if not porte then
                    surface.SetDrawColor(255, 255, 255, 40 + 120 * (hoverAmt["dcDuo" .. i] or 0))
                    surface.DrawRect(X(x - 1), Y(du.y - 1), L(du.w + 2), L(du.h + 2))
                end
                Duo(d, x, du.y, du.w, du.h, 255)
                if porte then Cadre(x, du.y, du.w, du.h) end
            end
        end
        bandeTeintes(C.s, nbc, "sourc", D.couleurSourcils, D.sourcLibre, "Sourcils")
    end

    -- ---------- les clics ----------
    local function Mode(mode)
        if D.chevMode == mode then return end
        D.chevMode = mode
        local m = ARK_CHEVEUX2.MODES[mode]
        if m then D.chevP1, D.chevP2 = m.reglages[1].defaut, m.reglages[2].defaut end
        E.sale()
    end

    -- Les sourcils qui suivent la première couleur la suivent encore quand elle change ici.
    local function Garder(f)
        local lies = ArkCreator._SourcilsChoisis() == nil
        f()
        if lies then ArkCreator._SourcilsSuivent(D) end
        E.sale()
    end

    local function Libre(p, r, g, b)
        D[p .. "Libre"] = true
        D[p .. "H"], D[p .. "S"], D[p .. "V"] = ArkCreator._ReglageDe(r, g, b)
    end

    local ECHANGE = { "Libre", "H", "S", "V" }
    function ArkCreator._CouleursClic(id, mx)
        if string.sub(id, 1, 6) == "pilOng" then
            local n = tonumber(string.sub(id, 7))
            if D.pilOnglet ~= n then
                Snd("click")
                D.pilOnglet = n
                E.zones("")
            end
            return true
        end
        if id == "c2FlG" or id == "c2FlD" then
            local v = math.Clamp(scrollCoul.c2 + (id == "c2FlG" and -1 or 1) * C.b.pas * 3, 0, ArkCreator._MaxDefile("coul"))
            Snd((v == scrollCoul.c2) and "error" or "click")
            scrollCoul.c2 = v
            return true
        end
        if string.sub(id, 1, 2) ~= "dc" then return false end
        if not Compatible() then Snd("error") return true end
        local i = tonumber(string.match(id, "^dcMode(%d)$"))
        if i then
            Snd("click")
            Mode(MODES[i])
            return true
        end
        if id == "dcSeconde" then
            local nb = math.min(CR.couleurCheveux, VIG_CHEVEU)
            i = math.floor((mx - X(C.b.x) + L(Defilement(C.b.defile))) / L(C.b.pas)) + 1
            if i < 1 or i > nb + 1 then return true end
            Snd("click")
            if i == nb + 1 then
                ArkCreator._NuancierOuvrir("chev2", "SECONDE COULEUR")
            else
                D.couleurCheveux2, D.chev2Libre = i, false
                E.sale()
            end
            return true
        end
        i = tonumber(string.match(id, "^dcDuo(%d)$"))
        if i then
            local p = DUOS[i]
            Snd("click")
            Garder(function()
                Libre("chev", p[1], p[2], p[3])
                Libre("chev2", p[4], p[5], p[6])
            end)
            if D.chevMode == "" then Mode("d") end
            return true
        end
        if D.chevMode == "" then return true end
        if id == "dcInverser" then
            Snd("click")
            Garder(function()
                D.couleurCheveux, D.couleurCheveux2 = D.couleurCheveux2, D.couleurCheveux
                for _, s in ipairs(ECHANGE) do D["chev" .. s], D["chev2" .. s] = D["chev2" .. s], D["chev" .. s] end
            end)
            ArkCreator._CentrerBandes()
        elseif id == "dcP1" or id == "dcP2" then
            E.drag(id)
        end
        return true
    end

    --- glissement d'un des deux curseurs ; vrai s'il a été traité
    function ArkCreator._CouleursGlisse(quoi, mx)
        if quoi ~= "dcP1" and quoi ~= "dcP2" then return false end
        local cle = (quoi == "dcP1") and "chevP1" or "chevP2"
        local n = math.Clamp(math.Round(sliderFromMouse(mx, (quoi == "dcP1") and C.piste.x1 or C.piste.x2, C.piste.w, C.crans)), 1, C.crans)
        local v = (n - 1) * 5
        if v ~= D[cle] then
            D[cle] = v
            E.sale()
            Snd("hover")
        end
        return true
    end

    function ArkCreator._CouleursMolette(id, delta)
        if id ~= "dcSeconde" and id ~= "c2FlG" and id ~= "c2FlD" then return false end
        scrollCoul.c2 = math.Clamp(scrollCoul.c2 - delta * C.b.pas, 0, ArkCreator._MaxDefile("coul"))
        return true
    end

    function ArkCreator._CouleursCentrer()
        local v = math.Clamp((D.couleurCheveux2 - 1) * C.b.pas - (C.b.vw - C.b.w) / 2, 0, ArkCreator._MaxDefile("coul"))
        scrollCoul.c2, defile[C.b.defile] = v, v
    end

    -- La seconde couleur et ses réglages, repliés en deux nombres comparés à chaque image.
    local function Signature()
        if D.chevMode == "" then return 0, 0 end
        return SigLibre("chev2") + (D.couleurCheveux2 or 0) * 1e10,
            D.chevP1 + D.chevP2 * 1e3 + string.byte(D.chevMode) * 1e6
    end

    --- Vrai quand la seconde couleur a changé depuis le dernier appel : la grille des coupes se repeint.
    local vuA, vuB = 0, 0
    function ArkCreator._CouleursBouge()
        local a, b = Signature()
        if a == vuA and b == vuB then return false end
        vuA, vuB = a, b
        return true
    end

    --- « Au hasard » sur cet onglet : une fois sur deux un duo tout prêt, sinon deux teintes du catalogue.
    function ArkCreator._CouleursHasard()
        if not Compatible() then return false end
        Garder(function()
            if math.random() < 0.5 then
                local p = DUOS[math.random(#DUOS)]
                Libre("chev", p[1], p[2], p[3])
                Libre("chev2", p[4], p[5], p[6])
                return
            end
            local n = math.min(CR.couleurCheveux, VIG_CHEVEU)
            D.couleurCheveux, D.chevLibre = math.random(math.min(n, 10)), false
            D.couleurCheveux2, D.chev2Libre = math.random(n), false
            if D.couleurCheveux2 == D.couleurCheveux then D.couleurCheveux2 = D.couleurCheveux % n + 1 end
        end)
        D.chevMode = ""
        Mode(MODES[math.random(2, #MODES)])
        D.chevP1 = math.Clamp(D.chevP1 + math.random(-4, 4) * 5, 5, 95)
        D.chevP2 = math.Clamp(D.chevP2 + math.random(-4, 4) * 5, 5, 95)
        return true
    end

    -- ---------- trois têtes : la coupe en cours, dans chaque façon ----------
    local boite, tetes, sig = nil, {}, {}

    local function Creer()
        boite = vgui.Create("DPanel", E.frame())
        boite:SetMouseInputEnabled(false)
        boite.Paint = function() end
        for i = 1, #MODES do
            local p = vgui.Create("DModelPanel", boite)
            if p.SetPaintBackground then p:SetPaintBackground(false) end
            p:SetMouseInputEnabled(false)
            p:SetAnimated(false)
            p:SetFOV(36.6)          -- l'angle se compte en largeur : 27 sur une vignette de 108, la même tête sur 147
            p:SetCamPos(Vector(33, 13, 74))
            p:SetLookAt(Vector(0, 0, 73.6))
            p.LayoutEntity = function() end
            p.PostDrawModel = function(_, ent)
                if ARK_DessinerCheveux then ARK_DessinerCheveux(ent) end
            end
            tetes[i] = p
        end
    end

    local function Coiffer(p, mode)
        local mdl, bg = TETE_DEFAUT, CAT.CoiffureGlobale(D.cheveux, D.sexe)
        if ARK_ResolveHeadByHairBodygroup then mdl, bg = ARK_ResolveHeadByHairBodygroup(bg) end
        if p:GetModel() ~= mdl then p:SetModel(mdl) end
        local ent = p:GetEntity()
        if not IsValid(ent) then return end
        local idx = BodygroupCheveux(ent)
        if idx >= 0 then ent:SetBodygroup(idx, ARK_BodygroupCraneNu and ARK_BodygroupCraneNu(bg) or bg) end
        PeindreTete(ent)
        local valeur = ArkCreator._PremiereCouleur()
        if mode ~= "" then
            local m = ARK_CHEVEUX2.MODES[mode].reglages
            local ici = D.chevMode == mode
            valeur = ArkCreator._DeuxCouleurs("", mode, ici and D.chevP1 or m[1].defaut, ici and D.chevP2 or m[2].defaut) or valeur
        end
        ARK_PoserPilosite(ent, 5, valeur)
        ARK_PoserCheveuxEntite(ent, nil, bg, { hair = valeur, bandeau_base = ArkCreator._BandeauChoisi() })
        if IsValid(ent.ArkCheveux) then ent.ArkCheveux:SetNoDraw(true) end
    end

    function ArkCreator._CouleursAnimer()
        Suivre(defile, C.b.defile, scrollCoul.c2, 13)
        Suivre(anim, "chevP1", D.chevP1, 17)
        Suivre(anim, "chevP2", D.chevP2, 17)
    end

    function ArkCreator._MajCouleurs()
        local visible = IsValid(E.frame()) and ArkCreator._CouleursActive() and not ArkCreator._NuancierOuvert()
        if not visible then
            if IsValid(boite) then boite:SetVisible(false) end
            return
        end
        local neuf = not IsValid(boite)
        if neuf then Creer() end
        boite:SetVisible(true)
        Placer()
        if boite.ArkK ~= E.k() or boite.ArkY ~= C.tete.y then
            boite.ArkK, boite.ArkY = E.k(), C.tete.y
            boite:SetPos(X(C.tete.x), Y(C.tete.y))
            boite:SetSize(L(C.tete.pas * #MODES), L(C.tete.h))
            for i, p in ipairs(tetes) do
                p:SetPos(L((i - 1) * C.tete.pas + 2), L(2))
                p:SetSize(L(C.tete.w - 4), L(C.tete.h - 4))
            end
        end
        local a = SigLibre("chev") + (D.couleurCheveux or 0) * 1e10
        local b, e = Signature()
        local c = SigLibre("sourc") + (D.couleurSourcils or 0) * 1e10
        local d = D.cheveux + (D.peau or 0) * 1e4 + (D.sexe == "femme" and 1e7 or 0) + (D.bandeau or 0) * 1e8
        if neuf or sig[1] ~= a or sig[2] ~= b or sig[3] ~= c or sig[4] ~= d or sig[5] ~= e then
            sig[1], sig[2], sig[3], sig[4], sig[5] = a, b, c, d, e
            for i, p in ipairs(tetes) do Coiffer(p, Compatible() and MODES[i] or "") end
        end
    end

    function ArkCreator._CouleursLiberer()
        if IsValid(boite) then boite:Remove() end
        boite, tetes, sig = nil, {}, {}
    end
end)()
end


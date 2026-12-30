-- oink.industries
-- lua source: addons/ark_academy/lua/autorun/client/cl_academy_traits.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- ============================================================================
--  ARK_ACADEMY — DESSINER SUR LE TABLEAU, CÔTÉ ÉCRAN
--
--  Deux moitiés :
--    · le RENDU — les traits se peignent sur le tableau du monde, par-dessus la
--      projection, sur la face qu'on regarde ;
--    · la PLANCHE — une surface plein écran où l'instructeur dessine à la souris,
--      avec l'image projetée en fond, une palette et une épaisseur.
--
--  Les traits sont en coordonnées NORMALISÉES, quantifiées sur 12 bits (échelle
--  partagée dans `sh_academy_board.lua`). Le rendu les multiplie par la taille
--  du tableau, la planche par la sienne : le dessin est le même pour tout le
--  monde, quels que soient l'écran et la taille du tableau.
--
--  LE SERVEUR FAIT FOI. On ne peint jamais un trait avant son écho : un trait
--  refusé (tableau repris, trop loin) resterait sinon affiché pour toujours chez
--  celui qui l'a tracé, et il annoterait devant une classe qui ne voit rien.
-- ============================================================================

-- Couleurs fixes des Paint, creees une fois au chargement au lieu d'un Color() neuf a chaque image
-- (09/12/2026, FPS ; outil hisser_couleurs.py du labo fps_menus).
local _CP = { Color(150, 160, 175) }

if SERVER then return end

ARK_ACADEMY = ARK_ACADEMY or {}
ARK_ACADEMY.TraitsCL = ARK_ACADEMY.TraitsCL or {}

local T = ARK_ACADEMY.TraitsCL

local function B() return ARK_ACADEMY.Board end

-- L'encre : douze couleurs franches. Le serveur ne connaît que l'INDICE — la
-- couleur réelle vit ici, donc changer la palette ne casse aucun dessin.
T.INKS = {
    Color(255, 255, 255), Color(20, 20, 24),   Color(226, 60, 60),
    Color(240, 150, 40),  Color(245, 214, 60), Color(96, 210, 110),
    Color(64, 196, 208),  Color(70, 130, 240), Color(150, 110, 235),
    Color(240, 110, 190), Color(150, 90, 50),  Color(150, 160, 170),
}

T.Par = T.Par or {}

local function Etat(idx)
    T.Par[idx] = T.Par[idx] or { traits = {}, version = -1 }
    return T.Par[idx]
end

--- Lit un trait quantifié et le rend en coordonnées réelles.
local function LireTrait()
    local c  = net.ReadUInt(4)
    local w  = net.ReadUInt(6)
    local np = net.ReadUInt(9)

    local b = B()
    local p = {}
    for i = 1, np do
        p[i] = b and b.CoordReelle(net.ReadUInt(b.COORD_BITS)) or 0
    end
    return { c = c, w = w, p = p }
end

-- ── Réception ───────────────────────────────────────────────────────────────

net.Receive("ARK_Academie_TraitAjoute", function()
    local tableau = net.ReadEntity()
    local trait = LireTrait()
    if not IsValid(tableau) then return end

    local e = Etat(tableau:EntIndex())
    e.traits[#e.traits + 1] = trait
    e.version = tableau:GetTraitsVersion()
end)

net.Receive("ARK_Academie_TraitsPlein", function()
    local tableau = net.ReadEntity()
    local premier = net.ReadBool()
    local n = net.ReadUInt(8)

    local traits = {}
    for _ = 1, n do traits[#traits + 1] = LireTrait() end

    if not IsValid(tableau) then return end
    local e = Etat(tableau:EntIndex())

    -- La première tranche remet la feuille à zéro ; les suivantes s'ajoutent.
    if premier then e.traits = {} end
    for _, st in ipairs(traits) do e.traits[#e.traits + 1] = st end
    e.version = tableau:GetTraitsVersion()
end)

net.Receive("ARK_Academie_TraitsVider", function()
    local tableau = net.ReadEntity()
    if not IsValid(tableau) then return end
    local e = Etat(tableau:EntIndex())
    e.traits = {}
    e.version = tableau:GetTraitsVersion()
end)

net.Receive("ARK_Academie_TraitsAnnule", function()
    local tableau = net.ReadEntity()
    if not IsValid(tableau) then return end
    local e = Etat(tableau:EntIndex())
    if #e.traits > 0 then table.remove(e.traits) end
    e.version = tableau:GetTraitsVersion()
end)

--- Réclame l'état complet. Cadencé côté serveur (une par seconde et par joueur).
function T.Demander(tableau)
    if not IsValid(tableau) then return end
    net.Start("ARK_Academie_TraitsDemande")
        net.WriteEntity(tableau)
    net.SendToServer()
end

--- LA RESYNCHRONISATION PARESSEUSE. Le client compare la version qu'il connaît
--- à celle que porte le tableau : si elles diffèrent, il a raté quelque chose
--- (il était trop loin, ou un trait ancien a été évincé) et redemande tout.
--- Appelée depuis le rendu, donc seulement pour un tableau réellement visible.
function T.Verifier(tableau)
    local e = Etat(tableau:EntIndex())
    if e.version == tableau:GetTraitsVersion() then return end

    -- On arme un délai tout de suite : sans ça on redemanderait à chaque image
    -- tant que la réponse n'est pas arrivée.
    if (e.demandeAt or 0) > RealTime() then return end
    e.demandeAt = RealTime() + 1.2
    T.Demander(tableau)
end

--- Les traits d'un tableau, ou nil s'il n'y en a aucun.
function T.Traits(tableau)
    local e = T.Par[tableau:EntIndex()]
    if not e or not e.traits[1] then return nil end
    return e.traits
end

--- Le client oublie un tableau détruit — en miroir du nettoyage serveur. Sans
--- ça, l'index d'entité recyclé fait réapparaître le dessin d'un tableau mort
--- sur un tableau neuf.
hook.Add("EntityRemoved", "ARK_Academie_TraitsCL_Clean", function(ent)
    if IsValid(ent) and ent:GetClass() == "ent_ark_academy_board" then
        T.Par[ent:EntIndex()] = nil
    end
end)

-- ── Le tracé ────────────────────────────────────────────────────────────────
--
--  UN SEUL chemin de tracé, partagé par le monde et la planche. Le rendu du
--  monde travaille dans le repère du tableau, la planche en pixels d'écran :
--  seule change la boîte (x, y, w, h) dans laquelle on projette.

-- Hoistés hors du rendu : ce code tourne par trait, par point et par image
-- (OPTIMISATION.md §2).
local QUAD = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }

local DISC = {}
for i = 0, 11 do
    local a = math.rad(i * 30)
    DISC[i + 1] = { math.cos(a), math.sin(a) }
end
local DISC_POLY = {}
for i = 1, #DISC do DISC_POLY[i] = { x = 0, y = 0 } end

local function Disque(cx, cy, r)
    for i = 1, #DISC do
        DISC_POLY[i].x = cx + DISC[i][1] * r
        DISC_POLY[i].y = cy + DISC[i][2] * r
    end
    surface.DrawPoly(DISC_POLY)
end

--- Trace un trait dans une boîte quelconque.
---
--- `saut` : ne garder qu'un point sur N. De loin, un trait de deux cents points
--- ne se distingue pas d'un trait de cinquante, et c'est autant de polygones
--- économisés.
--- `jointures` : dessiner le disque d'angle. Sous quelques pixels projetés il ne
--- se voit pas, et c'est un polygone de plus PAR POINT.
local function TraitDansRect(p, col, ep, rx, ry, rw, rh, saut, jointures)
    local n = math.floor(#p / 2)
    if n < 1 then return end

    saut = saut or 1
    surface.SetDrawColor(col.r, col.g, col.b, 255)

    local demi = ep * 0.5
    local px, py
    local i = 1
    while i <= n do
        local x = rx + p[i * 2 - 1] * rw
        local y = ry + p[i * 2] * rh

        if px then
            local dx, dy = x - px, y - py
            local len = math.sqrt(dx * dx + dy * dy)
            if len > 0.001 then
                -- L'ENROULEMENT EST CELUI DU DISQUE, ET C'EST TOUT LE SUJET.
                --
                -- `surface.DrawPoly` veut ses sommets dans le SENS HORAIRE, à
                -- l'écran (x vers la droite, y vers le BAS), et il élimine
                -- l'autre sens — en 2D pur COMME en 3D2D. Ce n'est pas une
                -- propriété du repère, c'est une propriété de `DrawPoly` : dans
                -- le même 3D2D, un `DrawRect` ou du texte, eux, restent visibles
                -- même vus de dos.
                --
                -- Le quad était enroulé à l'envers du disque de jointure, et
                -- c'était le SEUL polygone anti-horaire du dépôt : les vingt-neuf
                -- autres sont horaires, y compris les pastilles de cette palette.
                -- Il n'était donc dessiné NULLE PART — ni au tableau, ni sur la
                -- planche. Ce qu'on voyait des deux côtés, c'étaient les
                -- jointures, elles bien enroulées.
                --
                -- Si la planche paraissait quand même pleine, c'est qu'elle pose
                -- un disque sur CHAQUE point échantillonné, sans décimation : les
                -- perles se touchaient. Le tableau du monde, lui, saute un point
                -- sur deux au-delà de 500 unités et coupe les jointures au-delà
                -- de 600 — d'où la file de petits points que voyait la classe.
                -- Même cause, deux symptômes.
                --
                -- On s'aligne donc sur le disque, dont on sait qu'il rend dans
                -- les deux repères.
                local nx, ny = -dy / len * demi, dx / len * demi
                QUAD[1].x, QUAD[1].y = px - nx, py - ny
                QUAD[2].x, QUAD[2].y = x - nx,  y - ny
                QUAD[3].x, QUAD[3].y = x + nx,  y + ny
                QUAD[4].x, QUAD[4].y = px + nx, py + ny
                surface.DrawPoly(QUAD)
            end
            if jointures then Disque(x, y, demi) end
        end

        px, py = x, y
        -- Le dernier point est toujours tracé, même si le saut l'aurait passé :
        -- sinon le trait s'arrête avant sa fin.
        i = (i + saut > n and i < n) and n or (i + saut)
    end
end

T.TraitDansRect = TraitDansRect

-- ── Le rendu sur le tableau du monde ────────────────────────────────────────

function T.Dessiner(tableau, w, h, distance)
    local e = T.Par[tableau:EntIndex()]
    if not e or not e.traits[1] then return end

    -- De loin, on allège : moins de points, pas de jointures. De près le rendu
    -- est strictement identique — c'est la distance qui paie, pas la qualité.
    local saut = 1
    if distance then
        if distance > 800 then saut = 4
        elseif distance > 500 then saut = 2 end
    end

    draw.NoTexture()

    for _, st in ipairs(e.traits) do
        local col = T.INKS[st.c] or T.INKS[1]

        -- L'ÉPAISSEUR EST EN UNITÉS MONDE ICI, pas en pixels : un plancher de
        -- « 1 » dans le repère du tableau vaudrait une unité de monde, soit un
        -- trait énorme. On le rapporte donc à la surface.
        local ep = math.max(h * 0.002, (st.w or 4) * h / 720)

        local jointures = (not distance or distance < 600) and ep > h * 0.004
        TraitDansRect(st.p, col, ep, 0, 0, w, h, saut, jointures)
    end
end

-- ── La planche de dessin ────────────────────────────────────────────────────
--
--  Plein écran, aux proportions du tableau : l'instructeur dessine à la souris
--  par-dessus l'image projetée, et chaque trait fini part au serveur puis
--  apparaît en direct sur le tableau du monde, pour toute la salle.
--
--  Le clavier RESTE AU JEU : une planche de dessin n'en a pas besoin, et le
--  reprendre couperait la parole du joueur. On ferme donc à ÉCHAP via
--  l'interface de jeu, comme les fenêtres de la charte.

local COL_FOND  = Color(8, 10, 14, 240)
local COL_CADRE = Color(96, 108, 128)
local COL_BARRE = Color(18, 22, 30, 235)

-- CE QU'ON S'AUTORISE A AGRANDIR L'IMAGE PROJETEE.
--
-- La planche prenait toute la place disponible, quelle que soit la definition de
-- la source : sur un ecran 1440p, une page rendue en 1280 se retrouvait etiree
-- deux fois. Au-dela d'un tiers d'agrandissement, on ne gagne plus de surface
-- utile, on gagne du flou — et on dessine moins bien sur du flou.
local AGRANDI_MAX = 1.35

local EPAISSEURS = { 3, 5, 8, 14, 22 }

-- Le nombre de points d'un trait, et c'est le MÊME des deux côtés : ce que la
-- main trace, ce que le réseau porte, ce que le serveur garde.
local MAX_POINTS = 200

function ARK_ACADEMY.TraitsCL.Ouvrir(tableau)
    if not IsValid(tableau) then return end
    if IsValid(T.Planche) then T.Planche:Remove() end

    T.Verifier(tableau)

    local bw, bh = tableau:Dimensions()
    local ratio  = bw / math.max(1, bh)

    local couleur, epaisseur = 3, 5   -- rouge, épaisseur moyenne
    local courant                     -- le trait en cours (points normalisés)
    local dernier = 0

    -- LE FOND, C'EST CE QUE LE TABLEAU PROJETTE VRAIMENT — on le lui DEMANDE.
    --
    -- Cette fonction refaisait `ARK_IMAGE.GetMaterial(tableau:GetDiapo())` de son
    -- côté. Or un tableau projette par DEUX chemins, et le lecteur `DHTML`
    -- (images web, vidéos) passe AVANT la diapositive : devant un tableau qui
    -- projetait par HTML, on ne trouvait rien et la planche s'ouvrait sur un
    -- rectangle noir. L'instructeur dessinait à l'aveugle, et son trait
    -- apparaissait de travers sur une image qu'il n'avait jamais vue.
    --
    -- On relit à chaque image, et pas une fois à l'ouverture : une vidéo bouge,
    -- et le lecteur peut n'avoir son matériau qu'après quelques images.
    local dMat, dU, dV, dWeb

    local function Fond()
        if IsValid(tableau) and tableau.MateriauProjete then
            local m, u, v = tableau:MateriauProjete()
            if m then
                dMat, dU, dV = m, u, v
                dWeb = IsValid(tableau.Web)
                return m, u, v
            end
        end

        -- Repli : la diapositive simple, qui ne depend pas du rendu du tableau.
        local url = IsValid(tableau) and tableau:GetDiapo() or ""
        if url ~= "" and ARK_IMAGE and ARK_IMAGE.GetMaterial then
            local m = ARK_IMAGE.GetMaterial(url)
            if m then
                dMat, dU, dV, dWeb = m, 1, 1, false
                return m, 1, 1
            end
        end

        -- DERNIER FILET : LE FOND GELE. Le tableau peut cesser d'etre rendu une
        -- seconde (on s'est tourne, on a recule) et son materiau expire alors.
        -- Retomber au noir en pleine annotation, c'est exactement le defaut
        -- qu'on vient de corriger — en plus court. On garde donc la derniere
        -- image connue : figee, mais au bon endroit.
        --
        -- Sauf si elle appartenait a un lecteur demonte : ce materiau-la ne
        -- vaut plus rien, et l'afficher quand meme serait pire que le noir.
        if dMat and (not dWeb or IsValid(tableau.Web)) then return dMat, dU, dV end
    end

    local f = vgui.Create("EditablePanel")
    f:SetSize(ScrW(), ScrH())
    f:MakePopup()
    f:SetKeyboardInputEnabled(false)
    T.Planche = f

    -- Le tableau qu'on annote : il s'en sert pour ne pas demonter son lecteur
    -- sous nos pieds si on recule en dessinant.
    T.Cible = tableau
    f.OnRemove = function()
        if T.Cible == tableau then T.Cible = nil end
        if T.Planche == f then T.Planche = nil end
    end

    -- ÉCHAP FERME LA PLANCHE, ET N'OUVRE PAS LE MENU. On s'inscrit dans la pile
    -- de la charte plutôt que de poser nos propres crochets : deux mécanismes
    -- concurrents sur la même touche, c'est un ordre de passage qui dépend de
    -- l'ordre de chargement, donc un comportement qui change tout seul.
    --
    -- `ARK_UI` se charge APRÈS `ark_academy` (ordre alphabétique) mais cette
    -- fonction, elle, ne tourne qu'en jeu : la globale est là.
    if ARK_UI and ARK_UI.PrendreEchap then
        ARK_UI.PrendreEchap(f, function(p) p:Remove() end)
    end

    -- géométrie, recalculée à chaque frame
    local zx, zy, zw, zh = 0, 0, 0, 0
    local barreY, pastilleW = 0, 0

    local function Recadrer(w, h, sourceW)
        local marge  = h * 0.09
        local dispoH = h - marge * 2 - h * 0.09   -- réserve la barre du bas
        local dispoW = w - marge * 2

        zw = math.min(dispoW, dispoH * ratio)

        -- ON N'AGRANDIT PAS L'IMAGE AU-DELA DE CE QU'ELLE A DANS LE VENTRE.
        -- Mieux vaut une zone un peu plus petite et nette qu'une zone pleine et
        -- floue : c'est dessus qu'on trace, et un trait pose sur du flou tombe
        -- de travers.
        if sourceW and sourceW > 16 then
            zw = math.min(zw, sourceW * AGRANDI_MAX)
        end

        zh = zw / ratio
        zx = (w - zw) * 0.5
        -- Centree verticalement dans la place disponible : sans ca, une zone
        -- plafonnee resterait collee en haut avec un trou sous elle.
        zy = marge + math.max(0, (dispoH - zh) * 0.5)

        barreY = h - h * 0.09
        -- A L'ECHELLE DE L'ECRAN : en pixels bruts, la palette retrecissait
        -- au-dessus de 1080p pendant que tout le reste grandissait.
        local ech = ScrH() / 1080
        pastilleW = math.min(46 * ech, w / (#T.INKS + #EPAISSEURS + 4))
    end

    f.Paint = function(self, w, h)
        if not IsValid(tableau) then self:Remove() return end

        -- LE FOND SE LIT AVANT LE RECADRAGE : c'est lui qui dit combien de
        -- pixels la source a vraiment, donc jusqu'ou on peut l'etaler.
        --
        -- LES UV VIENNENT AVEC LE MATÉRIAU. Celui d'un `DHTML` est monté dans une
        -- texture puissance de deux : peint en `DrawTexturedRect`, on verrait
        -- l'image tassée dans un coin avec du vide autour, et les traits
        -- tomberaient à côté. La partie utile, c'est donc `u * Width()`.
        local mat, u, v = Fond()
        Recadrer(w, h, mat and (u * mat:Width()) or nil)

        surface.SetDrawColor(COL_FOND)
        surface.DrawRect(0, 0, w, h)

        if mat then
            surface.SetDrawColor(255, 255, 255)
            surface.SetMaterial(mat)
            surface.DrawTexturedRectUV(zx, zy, zw, zh, 0, 0, u, v)
        else
            surface.SetDrawColor(22, 26, 32)
            surface.DrawRect(zx, zy, zw, zh)
        end
        surface.SetDrawColor(COL_CADRE)
        surface.DrawOutlinedRect(zx, zy, zw, zh, 2)

        -- ON DÉLIE LE MATÉRIAU AVANT DE TRACER. Les sommets de `QUAD` et de
        -- `DISC_POLY` n'ont pas de coordonnées de texture : avec le matériau de
        -- la projection encore lié, chaque point échantillonne le texel (0, 0) de
        -- l'image et le multiplie par la couleur d'encre. Devant une vidéo à fond
        -- noir, l'instructeur trace en rouge et ne voit RIEN sortir sur sa propre
        -- planche — pendant que la classe, elle, voit le trait rouge.
        --
        -- Le rendu du monde et les pastilles de la palette le font déjà ; c'est
        -- ici que ça manquait, et ça ne se voyait pas tant que le fond ne trouvait
        -- aucun matériau à lier.
        draw.NoTexture()

        render.SetScissorRect(zx, zy, zx + zw, zy + zh, true)
        local e = T.Par[tableau:EntIndex()]
        if e then
            for _, st in ipairs(e.traits) do
                TraitDansRect(st.p, T.INKS[st.c] or T.INKS[1],
                    math.max(1, st.w * zh / 720), zx, zy, zw, zh, 1, true)
            end
        end
        if courant and #courant.p >= 4 then
            TraitDansRect(courant.p, T.INKS[couleur],
                math.max(1, epaisseur * zh / 720), zx, zy, zw, zh, 1, true)
        end
        render.SetScissorRect(0, 0, 0, 0, false)

        -- la barre : palette + épaisseurs
        surface.SetDrawColor(COL_BARRE)
        surface.DrawRect(0, barreY, w, h - barreY)

        local x  = zx
        local cy = barreY + (h - barreY) * 0.5
        local r  = pastilleW * 0.42

        for i, ink in ipairs(T.INKS) do
            surface.SetDrawColor(ink.r, ink.g, ink.b, 255)
            draw.NoTexture()
            Disque(x + pastilleW * 0.5, cy, r)
            if i == couleur then
                surface.SetDrawColor(255, 255, 255)
                surface.DrawOutlinedRect(x + 2, cy - r - 4, pastilleW - 4, (r + 4) * 2, 2)
            end
            x = x + pastilleW
        end

        x = x + pastilleW * 0.5
        for _, ep in ipairs(EPAISSEURS) do
            surface.SetDrawColor(255, 255, 255, 255)
            draw.NoTexture()
            Disque(x + pastilleW * 0.5, cy, math.max(2, ep * 0.5))
            if ep == epaisseur then
                surface.SetDrawColor(120, 200, 255)
                surface.DrawOutlinedRect(x + 2, cy - r - 4, pastilleW - 4, (r + 4) * 2, 2)
            end
            x = x + pastilleW
        end

        draw.SimpleText("Clic gauche : dessiner   ·   ECHAP : fermer", "DermaDefault",
            w - 12, barreY + (h - barreY) * 0.5, _CP[1],
            TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    f.OnMousePressed = function(self, mc)
        if mc ~= MOUSE_LEFT or not IsValid(tableau) then return end
        local mx, my = self:CursorPos()

        if mx >= zx and mx <= zx + zw and my >= zy and my <= zy + zh then
            courant = { c = couleur, w = epaisseur, p = { (mx - zx) / zw, (my - zy) / zh } }
            dernier = 0
            return
        end

        if my >= barreY then
            local x = zx
            for i = 1, #T.INKS do
                if mx >= x and mx < x + pastilleW then couleur = i return end
                x = x + pastilleW
            end
            x = x + pastilleW * 0.5
            for _, ep in ipairs(EPAISSEURS) do
                if mx >= x and mx < x + pastilleW then epaisseur = ep return end
                x = x + pastilleW
            end
        end
    end

    f.OnMouseReleased = function(_, mc)
        if mc ~= MOUSE_LEFT then return end
        if not courant then return end

        if IsValid(tableau) and #courant.p >= 4 then
            local b = B()
            local np = math.min(#courant.p, MAX_POINTS * 2)

            -- BINAIRE ET QUANTIFIE : plus de JSON compresse sur le fil. Le
            -- serveur lit des largeurs fixes, donc un message forge ne peut
            -- plus lui couter que sa propre taille.
            net.Start("ARK_Academie_TraitAjoute")
                net.WriteEntity(tableau)
                net.WriteUInt(courant.c, 4)
                net.WriteUInt(courant.w, 6)
                net.WriteUInt(np, 9)
                for i = 1, np do
                    net.WriteUInt(b and b.CoordEntier(courant.p[i]) or 0,
                        b and b.COORD_BITS or 12)
                end
            net.SendToServer()
        end

        -- ON NE PEINT PAS AVANT L'ECHO. Le serveur rediffuse a toute la salle,
        -- auteur compris : un trait refuse (tableau repris, trop loin) ne reste
        -- donc pas affiche chez celui qui l'a trace, devant une classe qui ne
        -- voit rien.
        courant = nil
    end

    f.Think = function(self)
        -- Le tableau peut disparaitre pendant qu'on dessine : sans ce garde, la
        -- planche part en erreur Lua a chaque image et reste ouverte.
        if not IsValid(tableau) then self:Remove() return end

        local lp = LocalPlayer()
        if not IsValid(lp) or not lp:Alive() then self:Remove() return end

        -- LE FILET, ET RIEN QUE LE FILET. La version précédente laissait le menu
        -- s'ouvrir pour le rattraper ensuite avec `gui.HideGameUI()` : c'est une
        -- course contre le moteur, et le joueur voyait son menu ÉCHAP s'ouvrir
        -- par-dessus sa planche. ÉCHAP se prend maintenant AVANT que le menu
        -- existe, par les deux crochets en bas de fichier ; ici on ne fait plus
        -- que refermer la planche si le menu s'ouvre quand même (vieux build,
        -- autre addon qui coupe la chaîne).
        if gui.IsGameUIVisible() then self:Remove() return end

        if not courant then return end
        if not input.IsMouseDown(MOUSE_LEFT) then return end

        local t = RealTime()
        if t - dernier < 0.016 then return end
        dernier = t

        local mx, my = self:CursorPos()
        mx = math.Clamp(mx, zx, zx + zw)
        my = math.Clamp(my, zy, zy + zh)

        local n = #courant.p
        -- LE PLAFOND DU TRACÉ EST CELUI DE L'ENVOI. Il était à 220 points
        -- alors que `OnMouseReleased` n'en envoie que 200 (et que le serveur
        -- n'en garde pas plus) : un trait tenu plus de trois secondes revenait
        -- de l'écho amputé de ses vingt derniers points. L'instructeur voyait sa
        -- courbe finir quelque part, la classe la voyait finir ailleurs.
        -- Au même plafond, la coupe se voit PENDANT le tracé, pas après.
        if n / 2 >= MAX_POINTS then return end
        local u, v = (mx - zx) / zw, (my - zy) / zh
        if n >= 2 then
            local du, dv = u - courant.p[n - 1], v - courant.p[n]
            if du * du + dv * dv < 0.00003 then return end
        end
        courant.p[n + 1] = u
        courant.p[n + 2] = v
    end

    return f
end

--- UN ELEVE VIENT DESSINER. Le serveur l'envoie quand il appuie sur E devant un
--- tableau dont l'instructeur a ouvert la planche a la classe.
net.Receive("ARK_Academy_PlancheOuvrir", function()
    local tableau = net.ReadEntity()
    if IsValid(tableau) then ARK_ACADEMY.TraitsCL.Ouvrir(tableau) end
end)

--- Effacer / annuler, appelés depuis le pupitre.
function ARK_ACADEMY.TraitsCL.Vider(tableau)
    if not IsValid(tableau) then return end
    net.Start("ARK_Academie_TraitsVider") net.WriteEntity(tableau) net.SendToServer()
end

function ARK_ACADEMY.TraitsCL.Annuler(tableau)
    if not IsValid(tableau) then return end
    net.Start("ARK_Academie_TraitsAnnule") net.WriteEntity(tableau) net.SendToServer()
end


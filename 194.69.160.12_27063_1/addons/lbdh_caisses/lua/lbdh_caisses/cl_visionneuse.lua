-- oink.industries
-- lua source: addons/lbdh_caisses/lua/lbdh_caisses/cl_visionneuse.lua
--[[
    LBDH - Caisses : la visionneuse. Un clic sur une piece (Collection, Contenu d'une caisse ;
    clic droit dans le Paquetage, ou le clic y selectionne pour vendre) l'ouvre en grand, au
    premier plan : on la fait tourner en glissant la souris, comme dans un inventaire.

    Demande du proprietaire (17/09) ; elle remplace la description qui s'affichait au survol.

    - glisser : lacet et tangage, avec de l'inertie au relachement ; molette : zoom ;
      double-clic : recentrer ; au repos elle tourne lentement toute seule ;
    - fleches (boutons ou clavier) : piece precedente / suivante de la liste affichee ;
    - Echap, la croix, « Retour » ou un clic hors de la scene ferment.

    Elle occupe la place d'un dialogue (fr.dialogue) : Echap la ferme, elle survit au
    rafraichissement de l'ecran. Le rendu 3D est celui des cartes (cl_apercu.lua, DessinerSkin
    avec une « vue » libre : les trois lampes suivent la camera). Les chars ne tournent qu'en
    lacet ; les extras et les lots sont montres a plat.
]]

local C = LBDH_Caisses.Config
local ST = LBDH_Caisses.Style
local P = ST.P
local M, Police, Titre, Maj = ST.M, ST.Police, ST.Titre, ST.Maj
local ETAT = LBDH_Caisses.Etat

local LACET0, TANGAGE0 = 26, 7          -- vue de depart : trois quarts, a peine plongeante
local ZOOM_MIN, ZOOM_MAX = 0.62, 1.45   -- 1 = l'arme remplit la scene ; plus petit = plus pres
local REPOS, VITESSE_REPOS = 3, 11      -- apres 3 s sans geste, elle tourne a 11 degres par seconde

-- Voisin d'un index dans une liste de n elements, en boucle (sens = -1 ou 1).
function LBDH_Caisses.IndexVoisin(i, n, sens)
    if n <= 0 then return 1 end
    return (i - 1 + sens) % n + 1
end

-- Ou gagner la piece : { { caisse, chance ou nil } }. chance = MA chance (nil si je l'ai deja et
-- qu'elle ne sort qu'une fois : elle a quitte le tirage).
function LBDH_Caisses.OuGagner(o)
    local out = {}
    for _, c in ipairs(C.Caisses) do
        if not c.bientot then
            for _, x in ipairs(LBDH_Caisses.Contenu(c)) do
                if x.id == o.id then
                    out[#out + 1] = { c, LBDH_Caisses.ChancesObjets(c)[o.id] }
                    break
                end
            end
        end
    end
    return out
end

local function Chevron(cx, cy, d, sens, col)
    -- v3 (07/11, vérif v3) : chevron Phosphor (lisse) ; sans la police, les traits d'avant
    if ST.V3() and ST.Icone(sens < 0 and "caret-left" or "caret-right", cx, cy, d * 3.2, col, "gras") then return end
    surface.SetDrawColor(col)
    for i = 0, 2 do
        surface.DrawLine(cx - sens * d / 2 + sens * i, cy - d, cx + sens * d / 2 + sens * i, cy)
        surface.DrawLine(cx + sens * d / 2 + sens * i, cy, cx - sens * d / 2 + sens * i, cy + d)
    end
end

-- o : objet du catalogue ; liste : les pieces affichees (navigation) ; contexte : "paquetage"
-- (actions de vente), "collection" ou "contenu".
function LBDH_Caisses.OuvrirVisionneuse(o, liste, contexte)
    local fr = LBDH_Caisses.Menu
    if not IsValid(fr) or not o then return end
    LBDH_Caisses.FermerDialogue()
    liste = (istable(liste) and #liste > 0) and liste or { o }
    local index = 1
    for i, x in ipairs(liste) do if x == o then index = i break end end

    local W, H = fr:GetWide(), fr:GetTall()
    local v = vgui.Create("DPanel", fr)
    fr.dialogue = v
    v:SetPos(0, 0)
    v:SetSize(W, H)
    v:MoveToFront()
    v.t0, v.tObjet = CurTime(), CurTime()
    v.lacet, v.tangage, v.zoom, v.zoomCible = LACET0, TANGAGE0, 1, 1
    v.vLacet, v.vTangage, v.geste = 0, 0, RealTime() - REPOS
    v.vue = { tangage = TANGAGE0, zoom = 1, roulis = 0 }
    ST.Son("onglet", 0.8)

    local infos, gagner
    local lignes = {}
    local LigneCaisse   -- (definie avec le panneau d'infos)
    local function Poser(obj)
        v.objet, v.tObjet = obj, CurTime()
        v.arme, v.nom = LBDH_Caisses.ArmeEtNom(obj)
        gagner = LBDH_Caisses.OuGagner(obj)
        table.sort(gagner, function(a, b) return (a[2] or -1) > (b[2] or -1) end)
        v.zoomCible = 1
        -- (29/09) une rangee cliquable par caisse qui donne la piece
        for _, l in ipairs(lignes) do if IsValid(l) then l:Remove() end end
        lignes = {}
        if LigneCaisse then
            for _, g in ipairs(gagner) do lignes[#lignes + 1] = LigneCaisse(g[1], g[2]) end
        end
    end
    Poser(liste[index])
    local function Naviguer(sens)
        if #liste < 2 then return end
        index = LBDH_Caisses.IndexVoisin(index, #liste, sens)
        Poser(liste[index])
    end
    local function Recentrer()
        v.lacet, v.tangage, v.zoomCible, v.vLacet, v.vTangage = LACET0, TANGAGE0, 1, 0, 0
        v.geste = RealTime()
    end
    v.Naviguer, v.Recentrer = Naviguer, Recentrer   -- (tests pilotes)

    v.Paint = function(s, w, h)
        local a = math.Clamp((CurTime() - s.t0) / 0.2, 0, 1)
        -- le menu derriere : floute (LimuleLib) et presque eteint, il ne doit pas se lire a travers
        if LimuleLib and LimuleLib.UI and LimuleLib.UI.DrawBlur then LimuleLib.UI.DrawBlur(s, 5 * a) end
        ST.Rect(0, 0, w, h, ST.A(P.fond, ST.Ombre(0.955 * a)))
        ST.DegradeBas(0, 0, w, h * 0.3, P.fond, 255 * a)
        ST.DegradeHaut(0, h * 0.72, w, h * 0.28, P.fond, 255 * a)
    end
    v.OnMousePressed = function() LBDH_Caisses.FermerDialogue() end
    v.Think = function(s)
        -- fleches du clavier : piece precedente / suivante (front montant)
        local g, d = input.IsKeyDown(KEY_LEFT), input.IsKeyDown(KEY_RIGHT)
        if g and not s.toucheG then Naviguer(-1) ST.Son("clic", 0.6) end
        if d and not s.toucheD then Naviguer(1) ST.Son("clic", 0.6) end
        s.toucheG, s.toucheD = g, d
    end

    ----------------------------------------------------------------------------
    -- la scene : l'objet, qu'on fait tourner
    ----------------------------------------------------------------------------
    local mg, largeurInfos = ST.MARGE, M(470)
    local scene = vgui.Create("DPanel", v)
    scene:SetPos(mg, M(118))
    scene:SetSize(W - mg * 2 - largeurInfos - M(44), H - M(118) - M(150))
    scene:SetCursor("sizeall")
    v.scene = scene

    local function Tournable(obj) return obj.type == "skin" end
    local function VueLibre(obj) return obj.type == "skin" and obj.genre ~= "char" and obj.genre ~= "char_nom" end

    scene.OnMousePressed = function(s, code)
        if code ~= MOUSE_LEFT or not Tournable(v.objet) then return end
        if s.dernierClic and RealTime() - s.dernierClic < 0.3 then
            s.dernierClic = nil
            Recentrer()
            return
        end
        s.dernierClic = RealTime()
        s.glisse = { gui.MouseX(), gui.MouseY() }
        s:MouseCapture(true)
    end
    local function Lacher(s)
        if not s.glisse then return end
        s.glisse = nil
        s:MouseCapture(false)
    end
    scene.OnMouseReleased = function(s, code) if code == MOUSE_LEFT then Lacher(s) end end
    scene.OnMouseWheeled = function(s, delta)
        if not VueLibre(v.objet) then return end
        v.zoomCible = math.Clamp(v.zoomCible - delta * 0.09, ZOOM_MIN, ZOOM_MAX)
        v.geste = RealTime()
        return true
    end
    scene.Think = function(s)
        local dt = math.min(RealFrameTime(), 0.05)
        if s.glisse then
            if not input.IsMouseDown(MOUSE_LEFT) then Lacher(s) return end
            local mx, my = gui.MouseX(), gui.MouseY()
            local dx, dy = mx - s.glisse[1], my - s.glisse[2]
            s.glisse[1], s.glisse[2] = mx, my
            -- on « tient » l'objet : glisser a droite le tourne vers la droite, glisser vers le bas le bascule
            local dl, dtg = -dx * 0.42, dy * 0.30
            v.lacet = v.lacet + dl
            v.tangage = math.Clamp(v.tangage + dtg, -38, 62)
            if dt > 0 then
                v.vLacet = Lerp(0.35, v.vLacet, dl / dt)
                v.vTangage = Lerp(0.35, v.vTangage, dtg / dt)
            end
            v.geste = RealTime()
        else
            -- inertie, puis rotation lente au repos
            if RealTime() - v.geste > REPOS and Tournable(v.objet) and ST.Design.animations ~= false then
                v.vLacet = Lerp(math.min(1, dt * 1.6), v.vLacet, VITESSE_REPOS)
            else
                v.vLacet = v.vLacet * math.exp(-3.2 * dt)
            end
            v.vTangage = v.vTangage * math.exp(-5 * dt)
            v.lacet = v.lacet + math.Clamp(v.vLacet, -720, 720) * dt
            v.tangage = math.Clamp(v.tangage + math.Clamp(v.vTangage, -360, 360) * dt, -38, 62)
        end
        v.lacet = v.lacet % 360
        v.zoom = Lerp(math.min(1, dt * 10), v.zoom, v.zoomCible)
    end

    scene.Paint = function(s, w, h)
        local obj = v.objet
        local e = ST.Ease((CurTime() - v.t0) / 0.4)
        local eo = ST.Ease((CurTime() - v.tObjet) / 0.28)
        local ox, oy = s:LocalToScreen(0, 0)
        local clip = { ox, oy, ox + w, oy + h }
        local col = ST.CouleurRarete(obj.rarete)
        -- l'objet est centre dans la scene, sous son halo (teinte de la rarete). Pas de « sol » : essaye
        -- le 17/09, un fusil est mince et flottait loin au-dessus de sa ligne.
        local zx, zy, zw, zh = M(40), M(30), w - M(80), h - M(30) - M(110)
        local sol = zy + zh + M(20)
        local cy = zy + zh / 2
        ST.Lueur(w / 2, cy, w * 1.4, zh * 1.7, ST.Melange(P.texte, col, 0.7), 120 * e, clip)
        ST.Lueur(w / 2, cy, w * 0.75, zh * 0.8, col, 60 * e, clip)

        -- l'objet : il arrive de loin a l'ouverture, fond a chaque changement de piece
        local alpha = eo
        local dessine
        if obj.type == "skin" then
            v.vue.tangage, v.vue.zoom = v.tangage, v.zoom * (1 + 0.22 * (1 - e))
            dessine = LBDH_Caisses.DessinerSkin(obj, ox + zx, oy + zy, zw, zh, clip, alpha, v.lacet, v.vue)
        else
            local cote = math.min(zw, zh) * 0.8
            dessine = LBDH_Caisses.DessinerVisuel(obj, ox + (w - cote) / 2, oy + zy + (zh - cote) / 2, cote, cote, clip, alpha, (w - cote) / 2, zy + (zh - cote) / 2)
        end
        if dessine == false then
            ST.Texte("Aperçu indisponible pour cette pièce", Police(18, 400), w / 2, h * 0.45, P.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        -- mode d'emploi, position dans la liste
        local aide = VueLibre(obj) and "Glisse pour tourner  ·  molette pour zoomer  ·  double-clic pour recentrer"
            or (Tournable(obj) and "Glisse pour tourner  ·  double-clic pour recentrer" or "")
        ST.Etiquette(aide, Titre(13, 500), w / 2, sol + M(26), ST.A(P.dim, 255 * e), M(2.6), TEXT_ALIGN_CENTER)
        if #liste > 1 then
            ST.Texte(index .. " / " .. #liste, Police(15, 500), w / 2, sol + M(52), ST.A(P.texte2, 255 * e), TEXT_ALIGN_CENTER)
        end
    end

    -- piece precedente / suivante
    local function Fleche(sens)
        local b = LBDH_Caisses.Bouton(v, function(s, w, h)
            local e = ST.Lisser(s, "survolE", s:IsHovered() and 1 or 0, 14)
            Chevron(w / 2 + sens * M(5) * e, h / 2, M(16), sens, ST.Melange(P.accent3, P.accent2, e))
        end, function() Naviguer(sens) end, true)
        b:SetSize(M(64), M(120))
        b:SetVisible(#liste > 1)
        return b
    end
    local fg, fd = Fleche(-1), Fleche(1)
    fg:SetPos(scene:GetX() - M(8), scene:GetY() + scene:GetTall() * 0.42 - M(60))
    fd:SetPos(scene:GetX() + scene:GetWide() - M(56), scene:GetY() + scene:GetTall() * 0.42 - M(60))

    ----------------------------------------------------------------------------
    -- les informations, a droite
    ----------------------------------------------------------------------------
    infos = vgui.Create("DPanel", v)
    infos:SetPos(W - mg - largeurInfos, M(118))
    infos:SetSize(largeurInfos, H - M(118) - M(80))
    infos.OnMousePressed = function() end
    infos.Paint = function(s, w, h)
        local obj = v.objet
        local e = ST.Ease((CurTime() - v.t0 - 0.08) / 0.4)
        local eo = ST.Ease((CurTime() - v.tObjet) / 0.28)
        local a = 255 * e * (0.35 + 0.65 * eo)
        local dx = M(30) * (1 - e)
        local col = ST.CouleurRarete(obj.rarete)
        local x, y = M(34) + dx, M(34)
        if ST.V3() then
            -- v3 : carte opaque a coins ronds, trait de rarete en pilule a gauche, point de rarete rond
            ST.BoiteFilet(dx, 0, w, h, ST.A(P.s1, 245 * e), ST.A(P.ligne, 255 * e), M(10))
            ST.Pilule(dx + M(8), M(16), M(3), h - M(32), ST.A(col, 255 * e))
            ST.Point(x + M(5), y + M(8), M(10), ST.A(col, a))
        else
            ST.Cadre(dx, 0, w, h, ST.A(P.panneau, 235 * e), ST.A(P.i10, 255 * e))
            ST.Rect(dx, 0, M(3), h, ST.A(col, 255 * e))
            ST.DegradeBas(dx + M(3), 1, w - M(3), M(170), ST.V(col, 0.10 * e))
            ST.Carre(x, y + M(3), M(10), ST.A(col, a))
        end
        ST.Etiquette(ST.Rarete(obj.rarete).nom, Titre(15, 500), x + M(22), y, ST.A(col, a), M(3.6))
        y = y + M(40)
        local maxW = w - M(68)
        local ft = Titre(44, 600)
        ST.Etiquette(ST.Tronquer(Maj(v.arme or v.nom or ""), ft, maxW * 0.94), ft, x, y, ST.A(P.texte, a), M(1.6))
        y = y + M(56)
        if v.arme then
            for ligne in string.gmatch(ST.Couper(v.nom or "", Titre(26, 500), maxW), "[^\n]+") do
                ST.Texte(ligne, Titre(26, 500), x, y, ST.A(P.accent, a))
                y = y + M(34)
            end
        end
        y = y + M(14)
        ST.Rect(x, y, maxW, 1, ST.A(P.i16, a))
        y = y + M(20)

        local function Ligne(etiquette, valeur, couleur)
            ST.Texte(etiquette, Police(16, 400), x, y, ST.A(P.dim, a))
            ST.Texte(valeur, Police(16, 500), x + maxW, y, ST.A(couleur or P.texte, a), TEXT_ALIGN_RIGHT)
            y = y + M(32)
        end
        local possede = LBDH_Caisses.JePossede(obj.id)
        -- (03/10, sa demande) plus de cote ; au marche : qui la vend, et a combien
        if LBDH_Caisses.Vendable(obj) then
            local moinsChere, nb = nil, 0
            for _, an in ipairs((LBDH_Caisses.Marche or {}).annonces or {}) do
                if an.objet == obj.id then
                    nb = nb + 1
                    if not moinsChere or an.prix < moinsChere.prix then moinsChere = an end
                end
            end
            if moinsChere then
                Ligne("Au marché", "vendue par " .. ST.Tronquer(moinsChere.nom ~= "" and moinsChere.nom or "?", Police(16, 500), maxW * 0.45)
                    .. " · " .. LBDH_Caisses.Nombre(moinsChere.prix) .. " pts" .. (nb > 1 and (" (+" .. (nb - 1) .. ")") or ""), P.accent)
            else
                Ligne("Au marché", "aucune annonce", P.texte2)
            end
        else
            Ligne("Au marché", "ne se vend pas", P.texte2)
        end
        Ligne("Dans ton paquetage", possede and "Oui" or "Pas encore", possede and P.accent or P.texte2)
        if obj.type == "skin" and obj.genre ~= "char" and obj.genre ~= "char_nom" then
            for ligne in string.gmatch(ST.Couper("S'équipe dans le menu de l'arme (C), onglet Personnalise.", Police(15, 400), maxW), "[^\n]+") do
                ST.Texte(ligne, Police(15, 400), x, y, ST.A(P.dim, a))
                y = y + M(21)
            end
        end

        -- (29/09, sa demande) les caisses qui donnent cette piece : rangees cliquables, placees dans Think
        y = y + M(14)
        local n = #gagner
        ST.Sur(n > 0 and ("Dans " .. n .. " caisse" .. (n > 1 and "s" or "")) or "Où la gagner", x, y, ST.A(P.dim, a))
        y = y + M(30)
        s.yGagner = y
        if n == 0 then
            ST.Texte("Dans aucune caisse ouverte pour l'instant.", Police(16, 400), x, y, ST.A(P.texte2, a))
        elseif (s.caches or 0) > 0 then
            ST.Texte("+ " .. s.caches .. " autre" .. (s.caches > 1 and "s" or "") .. " : ouvre l'onglet Caisses pour tout voir",
                Police(14, 400), x, s.yCaches or y, ST.A(P.dim, a))
        end
    end

    -- rangee d'une caisse : petite caisse en 3D, nom, prix, ma chance ; un clic ouvre la caisse
    LigneCaisse = function(c, chance)
        local r = LBDH_Caisses.Bouton(infos, nil, function()
            ETAT.caisse, ETAT.resultat = c.id, nil
            LBDH_Caisses.FermerDialogue()
            LBDH_Caisses.Aller("caisses")   -- (02/10) la vitrine, sur cette caisse
        end)
        r.caisse = c
        r.Paint = function(s, w, h)
            local e = ST.Lisser(s, "survolE", s:IsHovered() and 1 or 0, 14)
            if ST.V3() then
                ST.BoiteFilet(0, 0, w, h, ST.Melange(P.s2, P.s3, e), ST.Melange(P.ligne, c.prestige and ST.OR or P.accent, e), M(8))
            else
                ST.Rect(0, 0, w, h, ST.A(P.noir, 90 + 70 * e))
                ST.Contour(0, 0, w, h, ST.Melange(ST.A(P.texte, 22), c.prestige and ST.OR or P.accent, e))
            end
            local ox, oy = s:LocalToScreen(0, 0)
            LBDH_Caisses.DessinerCaisse(c, ox + M(4), oy + M(2), M(64), h - M(4), { ox, oy, ox + w, oy + h }, 0, 1.15, 1)
            local ft = Titre(16, 600)
            ST.Texte(ST.Tronquer(c.nom, ft, w - M(176)), ft, M(76), h / 2 - M(10), c.prestige and ST.OR2 or P.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            ST.Texte(LBDH_Caisses.Nombre(c.prix) .. " pts", Police(13, 400), M(76), h / 2 + M(10), P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            local t = chance and LBDH_Caisses.Pct(chance) or (LBDH_Caisses.JePossede(v.objet.id) and "déjà gagnée" or "—")
            ST.Texte(t, Titre(17, 600), w - M(12), h / 2 - M(7), P.accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            ST.Texte("ta chance", Police(12, 400), w - M(12), h / 2 + M(11), P.dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
        return r
    end
    for _, g in ipairs(gagner) do lignes[#lignes + 1] = LigneCaisse(g[1], g[2]) end

    -- actions, en bas du panneau : vendre / marche depuis le paquetage, sinon « voir la caisse »
    local function DansPaquetage(obj) return contexte == "paquetage" and LBDH_Caisses.Vendable(obj) and LBDH_Caisses.JePossede(obj.id) end
    -- selection pour la vente instantanee : seulement si elle existe encore (coupee le 25/09, C.VenteInstantanee)
    local function Selectionnable(obj) return C.VenteInstantanee and DansPaquetage(obj) end
    local function CaisseOuverte() return gagner[1] and gagner[1][1] or nil end
    local b1 = LBDH_Caisses.Bouton(infos, function(s, w, h)
        local obj = v.objet
        if Selectionnable(obj) then
            local sel = ETAT.selection and ETAT.selection[obj.id]
            ST.Bouton(s, w, h, sel and "Retirer de la sélection" or "Sélectionner pour vendre", sel and "contour" or "plein", 15)
        elseif not LBDH_Caisses.JePossede(obj.id) and CaisseOuverte() then
            ST.Bouton(s, w, h, "Voir la caisse", "plein", 15)
        end
    end, function()
        local obj = v.objet
        if Selectionnable(obj) then
            ETAT.selection = ETAT.selection or {}
            ETAT.selection[obj.id] = (not ETAT.selection[obj.id]) or nil
        elseif not LBDH_Caisses.JePossede(obj.id) and CaisseOuverte() then
            ETAT.caisse, ETAT.resultat = CaisseOuverte().id, nil
            LBDH_Caisses.FermerDialogue()
            LBDH_Caisses.Aller("caisses")   -- (02/10) la vitrine, sur cette caisse
        end
    end, true)
    local b2 = LBDH_Caisses.Bouton(infos, function(s, w, h)
        if DansPaquetage(v.objet) then ST.Bouton(s, w, h, "Mettre en vente au marché", C.VenteInstantanee and "gris" or "plein", 15) end
    end, function()
        if DansPaquetage(v.objet) and LBDH_Caisses.DialogueVente then LBDH_Caisses.DialogueVente(v.objet) end
    end, true)
    b1:SetSize(largeurInfos - M(68), M(50))
    b2:SetSize(largeurInfos - M(68), M(50))
    b2:SetPos(M(34), infos:GetTall() - M(34) - M(50))
    b1:SetPos(M(34), infos:GetTall() - M(34) - M(50) * 2 - M(10))
    infos.Think = function()
        -- pas de bouton sans action (piece deja gagnee vue depuis la collection, piece hors caisses)
        b1:SetVisible(Selectionnable(v.objet) or (not LBDH_Caisses.JePossede(v.objet.id) and CaisseOuverte() ~= nil))
        b2:SetVisible(DansPaquetage(v.objet))
        b1:SetPos(M(34), infos:GetTall() - M(34) - M(50) - (b2:IsVisible() and (M(50) + M(10)) or 0))
        -- rangees des caisses : sous le titre, jusqu'au premier bouton visible (le reste est compte)
        local bas = infos:GetTall() - M(34)
        if b2:IsVisible() then bas = b2:GetY() end
        if b1:IsVisible() then bas = b1:GetY() end
        bas = bas - M(12)
        local y, rh, gap = infos.yGagner or 0, M(48), M(6)
        local place = math.max(0, math.floor((bas - y + gap) / (rh + gap)))
        -- si toutes ne tiennent pas, la derniere place va au texte « + N autres »
        if place < #lignes then place = math.max(0, math.floor((bas - M(24) - y + gap) / (rh + gap))) end
        for k, l in ipairs(lignes) do
            if IsValid(l) then
                l:SetVisible(k <= place)
                l:SetPos(M(34), y + (k - 1) * (rh + gap))
                l:SetSize(largeurInfos - M(68), rh)
            end
        end
        infos.caches = math.max(0, #lignes - place)
        infos.yCaches = y + math.min(place, #lignes) * (rh + gap) + M(2)
    end

    ----------------------------------------------------------------------------
    -- en haut : retour, fermer
    ----------------------------------------------------------------------------
    local retour = LBDH_Caisses.Bouton(v, function(s, w, h)
        local e = ST.Lisser(s, "survolE", s:IsHovered() and 1 or 0, 14)
        local c = ST.Melange(P.dim, P.texte, e)
        Chevron(M(10) - M(3) * e, h / 2, M(7), -1, c)
        ST.Etiquette("Retour", Titre(15, 500), M(30), h / 2, c, M(3), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end, function() LBDH_Caisses.FermerDialogue() end, true)
    retour:SetSize(M(150), M(44))
    retour:SetPos(mg, M(52))
    local fermer = LBDH_Caisses.Bouton(v, function(s, w, h)
        local e = ST.Lisser(s, "survolE", s:IsHovered() and 1 or 0, 14)
        ST.Croix(w / 2, h / 2, M(9), ST.Melange(P.dim, P.texte, e))   -- (icone en v3)
    end, function() LBDH_Caisses.FermerDialogue() end, true)
    fermer:SetSize(M(44), M(44))
    fermer:SetPos(W - mg - M(44), M(52))
    return v
end


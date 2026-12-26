-- oink.industries
-- lua source: addons/lbdh_blindes/lua/lbdh_blindes/cl_menu.lua
--[[
    LBDH - Blindes : atelier de peinture (!camo). CLIENT.

    Refait le 10/11 avec les composants de LimuleLib v3 seulement (sa demande : « il faut les refaire avec la lib
    v3, pas simplement les convertir ») :
      - le cadre, l'en-tête, les cartes et les textes sont dessinés par UI.RoundRect, UI.DrawIcon, UI.Text,
        UI.TextMid et UI.Wrap ; couleurs lues dans UI.Colors au dessin, tailles en UI.S, polices en UI.Font aux
        tailles sûres (13, 14, 20), sans capitales ;
      - boutons LimuleUIButton, croix LimuleUIIconButton, listes LimuleUIScroll, champ du nom LimuleUIEntry (avec
        son compteur), curseurs LimuleUISlider, grille des insignes LimuleUIGrid ; le cadenas est une icône ;
      - sons de la lib (UI.Sound), Échap par le hook OnPauseMenuShow, posé à l'ouverture et retiré à la fermeture.
    Avant : DFrame, DButton peints à la main, DScrollPanel, DLabel, DTextEntry, DNumSlider, DIconLayout, quatre
    polices Bahnschrift, palette en dur, sons du pack du menu (sound/lbdh/blindes_ui).

    Même disposition (variante A choisie sur ébauches le 25/09) : à gauche le grand aperçu 3D du choix en cours (il
    tourne, se fait glisser à la souris, molette = zoom), dessous le résumé du choix ; à droite les onglets :
    camouflages gagnés, peintures d'usine, habillage 3D, nom peint et logo ; en bas Fermer et Appliquer.
    L'aperçu 3D lui-même (B.DessinerApercu, visée et projection du logo) n'a pas changé.

    Sans la lib v3, la commande répond dans le chat. Rien n'est décidé ici : le serveur revalide siège, droits et
    possession à chaque choix (sv_blindes.lua). Messages réseau inchangés.
]]

local B = LBDH_Blindes

-- Limule.UI complète, composants compris (l'or de lbdh_limule3 arrive après le chargement : couleurs lues au dessin).
local COMPOSANTS = { "LimuleUIButton", "LimuleUIIconButton", "LimuleUIEntry", "LimuleUIScroll", "LimuleUISlider",
    "LimuleUIGrid" }
local function UIv3()
    local L = Limule
    if not L or not L.Booted or L.BootError then return nil end
    local UI = L.UI
    if not (UI and UI.Colors and UI.Colors.Accent and UI.Colors.Veil and UI.RoundRect and UI.Font and UI.DrawIcon
        and UI.S and UI.Text and UI.TextW and UI.TextMid and UI.TextMidFit and UI.Wrap and UI.LineH and UI.Mix and UI.Alpha
        and UI.Anim and UI.LerpColor and UI.PC and UI.Sound) then
        return nil
    end
    for _, nom in ipairs(COMPOSANTS) do
        if not vgui.GetControlTable(nom) then return nil end
    end
    return UI
end

--[[ La version anglaise (lbdh_langue) traduit les textes au moment où ils sont dessinés. Un texte coupé en lignes
     avant d'être dessiné lui échappe : il est traduit ici, avant la coupe. ]]
local function Tr(texte)
    local Lg = LBDH_Langue
    if Lg and Lg.T then return Lg.T(texte) end
    return texte
end

--[[ Sons : ceux de la lib. Les anciennes clés du pack du menu sont gardées pour qui appelle encore B.SonMenu. ]]
local SONS = { ouvrir = "open", fermer = "close", onglet = "tab", choisir = "pick", verrou = "refused",
    appliquer = "success", logo_choisir = "pick", logo_poser = "add", peindre = "success", survol = "hover",
    zoom = "step_up", curseur = "slider" }
function B.SonMenu(cle, hauteur)
    local UI = UIv3()
    if UI and SONS[cle] then UI.Sound(SONS[cle], hauteur) end
end

local function CouleurPeinture(vid, id, skin)
    local t = B.Teintes and B.Teintes[vid]
    local v = t and (t[id] or (skin and t[skin]))
    return v and Color(math.min(255, v.x * 128), math.min(255, v.y * 128), math.min(255, v.z * 128)) or nil
end

-- 25/09 : « trier les raretes par ordre croissant, fond grise avec un cadenas si la personne ne l'a pas debloque avec
-- les caisses » : tout le catalogue du char est montre, du plus commun au plus rare
local ORDRE_RARETE = { reglementaire = 1, soigne = 2, rare = 3, distinction = 4, legendaire = 5, heroique = 6 }

-- Rarete affichee : celle de l'objet des caisses, que l'onglet Gestion peut changer
-- (sh_gestion.lua, AppliquerGestion). La rarete de sh_donnees n'est que celle d'origine :
-- sans ca, !camo montrait encore l'ancienne (Cobra King legendaire ici, epique aux caisses).
local function RareteDe(vid, c)
    local parId = LBDH_Caisses and LBDH_Caisses.ObjetParId
    local o = parId and parId[B.IdObjet(vid, c.id)]
    return o and o.rarete or c.rarete
end

-- Nom et couleur d'une rareté : ceux de la Gestion des caisses si elle est chargée (raretés recolorées en jeu)
local function InfoRarete(rarete)
    if not rarete then return nil end
    return LBDH_Caisses and LBDH_Caisses.RareteInfo and LBDH_Caisses.RareteInfo(rarete) or B.Raretes[rarete]
end

local function Catalogue(vid, possedes, habillage)
    local out = {}
    for _, c in ipairs(B.Camos[vid] or {}) do
        if (c.habillage == true) == habillage and B.Materiaux[vid .. ":" .. c.id] then
            out[#out + 1] = { id = c.id, nom = c.nom, rarete = RareteDe(vid, c), verrou = not possedes[c.id] }
        end
    end
    table.sort(out, function(a, b)
        local rang = LBDH_Caisses and LBDH_Caisses.RangRarete or ORDRE_RARETE
        local ra, rb = rang[a.rarete] or 99, rang[b.rarete] or 99
        if ra ~= rb then return ra < rb end
        return a.nom < b.nom
    end)
    return out
end

local silencieux = false -- fenêtre refaite à une autre échelle : pas de son d'ouverture

-- garage (28/10, parc automobile) : { onglet, logo = { l, sommets } } : ouvert depuis le PNJ du parc, hors du char ;
-- les choix partent avec l'identifiant du vehicule et le serveur ne fait que les retenir (PData).
function B.OuvrirMenu(vid, actuel, ids, pinceau, nom, hab_actuel, habs, logo_actuel, garage)
    if IsValid(B.Fenetre) then B.Fenetre:Remove() end
    local v = B.Vehicules[vid]
    if not v then return end
    local UI = UIv3()
    if not UI then
        chat.AddText(Color(210, 160, 50), "[Blindés] ", color_white, "L'atelier de peinture demande LimuleLib v3.")
        return
    end
    ids = ids or {}
    habs = habs or {}

    local S = UI.S
    local etat = { peinture = actuel or "", hab = hab_actuel or "", nom = nom or "", lacet = 0, glisse = nil,
                   onglet = 1, taille = B.LogoTaille.defaut, rot = 0 }
    etat.ouvert = RealTime()
    etat.garage = garage and vid or ""
    B.EtatMenu = etat -- lecture seule, pour les essais
    -- logo actuel du char : placement du serveur ; triangles deja recus par ce client s'il voit son char
    local modele = v.modele
    if logo_actuel and logo_actuel ~= "" then
        local l = B.LireLogo(string.match(logo_actuel, "^([^|]+)|") or "")
        if l then
            etat.logo_id, etat.taille = l.id, l.taille
            etat.base = { os = l.os, p = l.p, n = l.n, u0 = l.u }
            local lp = LocalPlayer()
            local char = IsValid(lp) and lp.GetSimfphys and lp:GetSimfphys() or NULL
            local e = IsValid(char) and B.LogosChars and B.LogosChars[char]
            if e and e.cle == logo_actuel then
                etat.logo = { l = l, sommets = e.sommets, maille = B.MailleLogo(l, e.sommets) }
            end
        end
    end
    if garage and garage.logo and garage.logo.l and garage.logo.sommets then
        local l = garage.logo.l
        etat.logo_id, etat.taille = l.id, l.taille
        etat.base = { os = l.os, p = l.p, n = l.n, u0 = l.u }
        etat.logo = { l = l, sommets = garage.logo.sommets, maille = B.MailleLogo(l, garage.logo.sommets) }
    end
    -- reprojection du logo (taille, rotation, logo choisi) sur la forme deja chargee
    local function Reprojeter()
        local base = etat.base
        if not base or not etat.logo_id then return end
        local forme = B.Formes and B.Formes[modele]
        if not forme then
            -- logo existant : on garde ses triangles tant que rien ne change de forme
            if etat.logo then etat.logo.l.id = etat.logo_id end
            return
        end
        local a = math.rad(etat.rot)
        local u = base.u0 * math.cos(a) + base.n:Cross(base.u0) * math.sin(a)
        local l = { id = etat.logo_id, os = base.os, p = base.p, n = base.n, u = u, taille = etat.taille }
        local ap = B.Apercus[vid] and B.Apercus[vid].char
        local b = base.b or (IsValid(ap) and ap:LookupBone(base.os))
        if b and not base.rel then base.rel = B.RelOs(B.Apercus[vid] and B.Apercus[vid].matrices, b) end
        local sommets, raison
        if b then sommets, raison = B.ProjeterLogo(forme, b, l, modele, base.rel) end
        if not sommets then
            etat.msg = raison or "Pas de tôle ici."
            return
        end
        if etat.logo and etat.logo.maille then etat.logo.maille:Destroy() end
        etat.logo = { l = l, sommets = sommets, maille = B.MailleLogo(l, sommets) }
        etat.msg = nil
    end
    local function ChargerForme(suite)
        if B.Formes and B.Formes[modele] then return suite() end
        etat.msg = "Chargement de la forme du véhicule…"
        -- un temps pour afficher le message : le chargement fige l'image ~1 s
        timer.Simple(0.05, function()
            B.FormeModele(modele)
            etat.msg = nil
            suite()
        end)
    end
    local usine = (B.Usine or {})[vid] or {}
    -- ids / habs : ce que le joueur possede (envoye par le serveur) ; le reste du catalogue est verrouille
    local possedes = {}
    for _, id in ipairs(ids) do possedes[id] = true end
    for _, id in ipairs(habs) do possedes[id] = true end
    local peintures, habillages = Catalogue(vid, possedes, false), Catalogue(vid, possedes, true)
    local function Verrouille(id)
        return id ~= nil and id ~= "" and not B.NumeroUsine(vid, id) and not possedes[id]
    end

    ---------------------------------------------------------------------------
    -- Cadre : plein écran (le voile couvre le jeu), boîte centrée dedans
    ---------------------------------------------------------------------------
    local pad, ecart = S(20), S(8)
    local W = math.min(S(1300), ScrW() - S(40))
    local H = math.min(S(820), ScrH() - S(40))
    local bx, by = math.floor((ScrW() - W) / 2), math.floor((ScrH() - H) / 2)

    -- à gauche l'aperçu et le résumé, à droite les onglets et leurs listes, en bas les deux boutons
    local hautY = by + S(84)
    local bh = S(40)
    local basY = by + H - pad - bh
    local apW = math.floor((W - 3 * pad) * 700 / 1240)
    local lw = W - 3 * pad - apW
    local apX, x0 = bx + pad, bx + pad + apW + pad
    local resumeH = S(30)
    local apH = basY - S(14) - resumeH - ecart - hautY
    local resumeY = hautY + apH + ecart
    local ongletH = S(46)
    local pageY = hautY + ongletH + ecart
    local pageH = basY - S(14) - pageY
    local margeD = S(6)                    -- entre une ligne et la barre de défilement
    local utile = lw - S(8) - margeD       -- largeur d'une ligne quand la barre est là
    local appW, ferW = S(220), S(160)

    local fr = vgui.Create("EditablePanel")
    B.Fenetre = fr
    fr:SetPos(0, 0)
    fr:SetSize(ScrW(), ScrH())
    fr:MakePopup()
    fr:SetAlpha(0)
    fr:AlphaTo(255, 0.16, 0)

    local function Fermer()
        if not IsValid(fr) or fr.ferme then return end
        fr.ferme = true
        UI.Sound("close")
        fr:AlphaTo(0, 0.12, 0, function() if IsValid(fr) then fr:Remove() end end)
    end
    fr.Fermer = Fermer
    fr.Close = Fermer -- l'ancienne fenêtre était un DFrame

    -- Échap : le menu du jeu ne s'ouvre pas, la fenêtre se ferme. Retiré à la fermeture (OnRemove).
    hook.Add("OnPauseMenuShow", "lbdh_blindes_menu", function()
        local f = B.Fenetre
        if not (IsValid(f) and f.Fermer) then return end
        if IsValid(UI.Dialog) then return end -- une fenêtre de la lib par-dessus : c'est elle qui se ferme
        f.Fermer()
        return false
    end)

    fr.Paint = function(_, w, h)
        local C = UI.Colors
        -- voile : la couleur du thème, à l'opacité des autres menus LBDH (celle de la lib est plus dense)
        surface.SetDrawColor(UI.Alpha(C.Veil, 110))
        surface.DrawRect(0, 0, w, h)

        UI.RoundRect(bx, by, W, H, S(12), C.Line)
        UI.RoundRect(bx + 1, by + 1, W - 2, H - 2, S(12) - 1, C.Surface1)

        -- en-tête : icône dans un rond, titre, véhicule
        local r = S(18)
        UI.RoundRect(bx + pad, by + pad, r * 2, r * 2, r, UI.Mix(C.Surface1, C.Accent, 0.16))
        UI.DrawIcon("paint-brush-broad", bx + pad + r, by + pad + r, 18, C.Accent)
        local tx = bx + pad + r * 2 + S(12)
        UI.TextMid("Camouflage", UI.Font(20, 700), tx, by + pad + S(8), C.Text)
        UI.TextMid(v.nom, UI.Font(13, 500), tx, by + pad + S(29), C.Text2)

        -- résumé du choix sous l'aperçu
        local c = B.Camo(vid, etat.peinture)
        local np = c and c.nom or (B.NomUsine(vid, etat.peinture) or "Peinture d'origine")
        local hc = etat.hab ~= "" and B.Camo(vid, etat.hab)
        if Verrouille(etat.peinture) then np = np .. " (à gagner)" end
        local nh = hc and hc.nom .. (Verrouille(etat.hab) and " (à gagner)" or "") or "aucun"
        UI.TextMidFit(fr, "Peinture : " .. np .. "     Habillage 3D : " .. nh, UI.Font(13, 500),
            apX + S(2), resumeY + resumeH / 2, apW - S(4), C.Text2)
    end
    -- un clic sur le voile ne fait rien : la fenêtre se ferme par sa croix, son bouton ou Échap

    local croix = vgui.Create("LimuleUIIconButton", fr)
    croix:SetIcon("x", 16)
    croix:SetPos(bx + W - pad - croix:GetWide(), by + pad + S(4))
    croix.noClickSound = true -- le son de fermeture suffit
    croix.DoClick = Fermer

    ---------------------------------------------------------------------------
    -- Aperçu : le char avec la peinture, l'habillage et le nom choisis
    ---------------------------------------------------------------------------
    -- 28/09 : molette = zoom vers la souris, glisser = tourner et incliner ; onglet du nom avec un logo choisi :
    -- main, fantome du logo sous la souris, clic ou glisser pour le poser, clic droit pour tourner, Maj / Ctrl +
    -- molette pour sa taille / sa rotation.
    local vue = { zoom = 1, tangage = 18, dx = 0, dy = 0 }
    etat.vue = vue
    local function ModeLogo() return etat.onglet == 4 and etat.logo_id ~= nil end
    local function Viser(px, py)
        ChargerForme(function()
            etat.visee = { x = px, y = py, forme = B.Formes and B.Formes[modele] }
        end)
    end
    local icones = {}
    local function Icone(id)
        if not icones[id] then icones[id] = Material("models/lbdh_blindes/logos/" .. id) end
        return icones[id]
    end
    -- son du curseur : plus aigu vers la droite, comme celui d'un LimuleUISlider
    local function SonCurseur(val, mini, maxi)
        UI.Sound("slider", 0.75 + 0.7 * math.Clamp((val - mini) / (maxi - mini), 0, 1))
    end

    local ap = vgui.Create("Panel", fr)
    ap:SetPos(apX, hautY)
    ap:SetSize(apW, apH)
    ap.Think = function(p)
        -- logo tenu : seul le fantome suit la souris ; la projection sur la tole (~0,2 s) se fait au relacher
        p:SetCursor(ModeLogo() and not etat.glisse and "hand" or "sizeall")
    end
    ap.OnMousePressed = function(p, code)
        etat.manuel = true
        p:MouseCapture(true)
        if code == MOUSE_LEFT and ModeLogo() then
            etat.pose = true
            return
        end
        etat.glisse = { gui.MouseX(), gui.MouseY(), etat.lacet, vue.tangage }
    end
    ap.OnMouseReleased = function(p)
        p:MouseCapture(false)
        etat.glisse = nil
        if etat.pose then
            etat.pose = nil
            local px, py = p:ScreenToLocal(gui.MouseX(), gui.MouseY())
            Viser(px, py)
            etat.son_pose = true
        end
    end
    ap.OnMouseWheeled = function(p, delta)
        etat.manuel = true
        if ModeLogo() and (input.IsKeyDown(KEY_LSHIFT) or input.IsKeyDown(KEY_RSHIFT)) then
            etat.taille = math.Clamp(etat.taille + delta * 2, B.LogoTaille.min, B.LogoTaille.max)
            if IsValid(etat.curseur_taille) then etat.curseur_taille:SetValue(etat.taille) end
            etat.reprojeter = RealTime() + 0.2
            SonCurseur(etat.taille, B.LogoTaille.min, B.LogoTaille.max)
            return true
        end
        if ModeLogo() and (input.IsKeyDown(KEY_LCONTROL) or input.IsKeyDown(KEY_RCONTROL)) then
            etat.rot = ((etat.rot + delta * 15 + 180) % 360) - 180
            if IsValid(etat.curseur_rot) then etat.curseur_rot:SetValue(etat.rot) end
            etat.reprojeter = RealTime() + 0.2
            SonCurseur(etat.rot, -180, 180)
            return true
        end
        local ancien = vue.zoom
        local nouveau = math.Clamp(ancien * (delta > 0 and 0.85 or 1 / 0.85), 0.28, 1.35)
        if nouveau == ancien then return true end
        -- le point sous la souris reste sous la souris
        if vue.echelle and vue.echelle > 0 then
            local px, py = p:ScreenToLocal(gui.MouseX(), gui.MouseY())
            local r = 1 - nouveau / ancien
            vue.dx = math.Clamp(vue.dx + (px - p:GetWide() / 2) / vue.echelle * r, -300, 300)
            vue.dy = math.Clamp(vue.dy - (py - p:GetTall() / 2) / vue.echelle * r, -300, 300)
        end
        vue.zoom = nouveau
        if nouveau >= 1 then vue.dx, vue.dy = 0, 0 end
        UI.Sound(delta > 0 and "step_up" or "step_down")
        return true
    end
    ap.OnRemove = function()
        if etat.logo and etat.logo.maille then etat.logo.maille:Destroy() end
        if B.OublierFormes then B.OublierFormes() end
    end
    ap.Paint = function(p, w, h)
        local C = UI.Colors
        UI.RoundRect(0, 0, w, h, S(10), C.Line)
        UI.RoundRect(1, 1, w - 2, h - 2, S(10) - 1, C.Bg)
        if etat.glisse then
            etat.lacet = etat.glisse[3] + (gui.MouseX() - etat.glisse[1]) * 0.5
            vue.tangage = math.Clamp(etat.glisse[4] + (gui.MouseY() - etat.glisse[2]) * 0.3, -5, 75)
        elseif not etat.manuel and etat.onglet ~= 4 then
            etat.lacet = etat.lacet + FrameTime() * 6
        end
        -- le modèle 3D ignore le fondu de la fenêtre : il n'est dessiné qu'une fois la fenêtre tout à fait là
        if fr:GetAlpha() >= 250 and not fr.ferme then
            local x, y = p:LocalToScreen(0, 0)
            local bord = S(2) -- le char ne passe pas sur le filet du cadre
            B.DessinerApercu(vid, etat.peinture, x, y, w, h, { x + bord, y + bord, x + w - bord, y + h - bord },
                etat.lacet, pinceau and etat.nom ~= "" and etat.nom or nil, etat.hab, etat.logo, etat.visee, vue)
        end
        -- point vise resolu pendant le rendu : repere de l'os, droite du logo = droite de l'ecran sur la tole
        local r = etat.visee and etat.visee.resultat
        if r ~= nil then
            etat.visee = nil
            if r then
                local inv = r.bm:GetInverse()
                local pl = inv * r.hit
                local nl = inv * (r.hit + r.n) - pl
                nl:Normalize()
                -- normale lissee sur un rayon du tiers de la taille du logo (chanfreins des aretes)
                local dirl = inv * (r.hit + r.dir) - pl
                dirl:Normalize()
                local forme = B.Formes and B.Formes[modele]
                local rel = B.RelOs(B.Apercus[vid].matrices, r.b)
                local lisse = forme and B.NormaleLissee(forme, r.b, pl, dirl, etat.taille / 3, modele, rel)
                if lisse then nl = lisse end
                local d = inv * (r.hit + r.droite) - pl
                d = d - nl * d:Dot(nl)
                if d:LengthSqr() < 1e-6 then d = nl:Cross(Vector(0, 0, 1)) end
                d:Normalize()
                local ch = B.Apercus[vid].char
                -- la rotation choisie est gardee quand on deplace le logo
                etat.base = { b = r.b, os = ch:GetBoneName(r.b), p = pl, n = nl, u0 = d, rel = rel }
                Reprojeter()
                if etat.son_pose then UI.Sound("add") end
            elseif etat.son_pose then
                etat.msg = "Clique sur le véhicule."
            end
            etat.son_pose = nil
        end
        if etat.reprojeter and RealTime() > etat.reprojeter then
            etat.reprojeter = nil
            ChargerForme(Reprojeter)
        end
        -- fantome du logo sous la souris, a sa taille et sa rotation, avec un reticule
        if ModeLogo() and (p:IsHovered() or etat.pose) and not etat.glisse and etat.logo_id then
            local mx, my = p:ScreenToLocal(gui.MouseX(), gui.MouseY())
            local t = math.max(16, (etat.taille or 12) * (vue.echelle or 1))
            surface.SetMaterial(Icone(etat.logo_id))
            surface.SetDrawColor(255, 255, 255, etat.pose and 110 or 170)
            surface.DrawTexturedRectRotated(mx, my, t, t, etat.rot or 0)
            surface.SetDrawColor(UI.Alpha(C.Accent, 200))
            local c = S(6)
            surface.DrawLine(mx - c, my, mx + c + 1, my)
            surface.DrawLine(mx, my - c, mx, my + c + 1)
        end
        local f13 = UI.Font(13, 500)
        local aide = ModeLogo() and "Clic ou glisser : poser le logo  ·  clic droit : tourner la vue  ·  molette : zoom"
            or "Glisser : tourner et incliner  ·  molette : zoom"
        UI.TextMidFit(p, etat.msg or aide, f13, S(14), S(20), w - S(28), etat.msg and C.Warn or C.Text3)
        if ModeLogo() then
            UI.TextMid("Maj + molette : taille  ·  Ctrl + molette : rotation", f13, S(14), S(40), C.Text3)
        end
        if vue.zoom < 0.99 then
            UI.TextMid(string.format("zoom x%.1f", 1 / vue.zoom), f13, w - S(14), h - S(18), C.Text3, TEXT_ALIGN_RIGHT)
        end
    end

    ---------------------------------------------------------------------------
    -- Onglets et leurs listes
    ---------------------------------------------------------------------------
    local onglets = {
        { titre = "Camouflages", n = #ids .. " / " .. #peintures },
        { titre = "D'usine", n = #usine .. " gratuites" },
        { titre = "Habillage 3D", n = #habs .. " / " .. #habillages },
    }
    if pinceau then onglets[#onglets + 1] = { titre = (B.Plaques and B.Plaques[vid]) and "Nom peint" or "Logo", n = nil } end
    local pages = {}
    local courant = B.NumeroUsine(vid, etat.peinture) and 2 or 1
    if garage and garage.onglet then courant = garage.onglet end
    local function Montrer(i)
        if not pages[i] then return end
        courant = i
        etat.onglet = i
        for k, pg in ipairs(pages) do pg:SetVisible(k == i) end
    end
    fr.Montrer = Montrer

    local ongletEcart = S(6)
    local ongletW = math.floor((lw - ongletEcart * (#onglets - 1)) / #onglets)
    for i, o in ipairs(onglets) do
        local b = vgui.Create("DButton", fr)
        b:SetText("")
        b:SetPos(x0 + (i - 1) * (ongletW + ongletEcart), hautY)
        b:SetSize(ongletW, ongletH)
        b.lbdh_texte = o.titre -- retrouve l'onglet dans les essais
        b.Paint = function(s, w, h)
            local C = UI.Colors
            local actif = courant == i
            local hov = UI.Anim(s, "h", s:IsHovered() and 1 or 0, 18)
            UI.RoundRect(0, 0, w, h, S(8), actif and UI.Mix(C.Surface2, C.Accent, 0.16)
                or UI.LerpColor(UI.PC(s, "bg"), hov, C.Surface2, C.Surface3))
            local f14 = UI.Font(14, 700)
            if o.n then
                UI.TextMid(o.titre, f14, w / 2, h / 2 - S(9), actif and C.Accent or C.Text, TEXT_ALIGN_CENTER)
                UI.TextMid(o.n, UI.Font(13, 500), w / 2, h / 2 + S(10), actif and C.Text2 or C.Text3, TEXT_ALIGN_CENTER)
            else
                UI.TextMid(o.titre, f14, w / 2, h / 2, actif and C.Accent or C.Text, TEXT_ALIGN_CENTER)
            end
            return true
        end
        b.OnCursorEntered = function() UI.Sound("hover") end
        b.DoClick = function()
            if courant ~= i then UI.Sound("tab") end
            Montrer(i)
        end
        local pg = vgui.Create("LimuleUIScroll", fr)
        pg:SetPos(x0, pageY)
        pg:SetSize(lw, pageH)
        pages[i] = pg
    end

    -- ligne de liste : repère de rareté, pastille de couleur de la peinture, nom, étiquette ; verrou : éteinte avec
    -- un cadenas (on peut la voir sur l'aperçu, pas l'appliquer)
    local function Ligne(page, cle, id, texte, rarete, etiquette, couleur, verrou)
        local l = vgui.Create("DButton", page)
        if etat[cle] == id then page.selection = l end
        l:SetText("")
        l:Dock(TOP)
        l:DockMargin(0, 0, margeD, S(5))
        l:SetTall(S(44))
        -- pastille : la teinte de la peinture, assombrie sous un cadenas (couleurs faites une fois, pas au dessin)
        local pastille = couleur and (verrou and Color(couleur.r * 0.55, couleur.g * 0.55, couleur.b * 0.55) or couleur)
        l.Paint = function(p, w, h)
            local C = UI.Colors
            local sel = etat[cle] == id
            local hov = UI.Anim(p, "h", p:IsHovered() and 1 or 0, 18)
            local base = verrou and C.Surface1 or C.Surface2
            local fond = sel and UI.Mix(base, C.Accent, verrou and 0.08 or 0.16)
                or UI.LerpColor(UI.PC(p, "bg"), hov, base, verrou and C.Surface2 or C.Surface3)
            UI.RoundRect(0, 0, w, h, S(8), sel and C.Accent or C.Line)
            UI.RoundRect(1, 1, w - 2, h - 2, S(8) - 1, fond)
            local r = InfoRarete(rarete)
            local rc = r and r.couleur or C.Text3
            UI.RoundRect(S(7), S(9), S(4), h - S(18), S(2), verrou and UI.Mix(base, rc, 0.45) or rc)
            local tx = S(20)
            if pastille then
                UI.RoundRect(tx, math.floor(h / 2) - S(9), S(18), S(18), S(4), pastille)
                tx = tx + S(28)
            elseif page.pastilles then
                -- peinture sans teinte connue : pastille vide, les noms de la liste restent alignés
                UI.RoundRect(tx, math.floor(h / 2) - S(9), S(18), S(18), S(4), C.Line)
                UI.RoundRect(tx + 1, math.floor(h / 2) - S(9) + 1, S(18) - 2, S(18) - 2, S(4) - 1, fond)
                tx = tx + S(28)
            end
            if verrou then
                UI.DrawIcon("lock", tx + S(8), h / 2, 16, C.Text3)
                tx = tx + S(26)
            end
            local etiq = r and r.nom or etiquette or ""
            local f13 = UI.Font(13, 600)
            local tw = etiq ~= "" and UI.TextW(etiq, f13) or 0 -- mesure traduite comme le dessin (lbdh_langue)
            UI.TextMidFit(p, texte, UI.Font(14, 600), tx, h / 2, w - S(14) - tw - S(12) - tx, verrou and C.Text3 or C.Text)
            if etiq ~= "" then
                UI.TextMid(etiq, f13, w - S(14), h / 2, verrou and UI.Mix(base, rc, 0.6) or rc, TEXT_ALIGN_RIGHT)
            end
            return true
        end
        l.OnCursorEntered = function() UI.Sound("hover") end
        l.DoClick = function()
            UI.Sound(verrou and "refused" or "pick")
            etat[cle] = id
        end
        return l
    end
    -- une fois les listes mises en page, chacune descend jusqu'au choix actuel (le tri peut le mettre loin)
    local function AllerAuChoix()
        for _, pg in ipairs(pages) do
            local l = pg.selection
            if IsValid(l) and l:GetY() + l:GetTall() > pg:GetTall() then
                pg:GetVBar():SetScroll(l:GetY() - pg:GetTall() / 2 + l:GetTall() / 2)
            end
        end
    end
    -- note sous une liste, repliée à la largeur de la page ; plusieurs morceaux = autant de phrases mises bout à
    -- bout (chacune traduite à part : la version anglaise ne connaît pas leur assemblage)
    local function Info(page, ...)
        local morceaux = { ... }
        local police = UI.Font(13, 500)
        local pas = UI.LineH(police) + S(3)
        local function Lignes(w)
            local texte = ""
            for _, m in ipairs(morceaux) do texte = texte .. Tr(m) end
            return UI.Wrap(texte, police, w)
        end
        local t = vgui.Create("Panel", page)
        t:Dock(TOP)
        t:DockMargin(S(4), S(6), margeD, S(4))
        t:SetTall(#Lignes(utile - S(4)) * pas)
        t:SetMouseInputEnabled(false)
        t.Paint = function(_, w)
            local col = UI.Colors.Text3
            for k, ligne in ipairs(Lignes(w)) do UI.Text(ligne, police, 0, (k - 1) * pas, col) end
        end
        return t
    end
    local function Titre(page, texte, haut)
        local t = vgui.Create("Panel", page)
        t:Dock(TOP)
        t:DockMargin(S(4), haut, margeD, S(4))
        t:SetTall(S(24))
        t:SetMouseInputEnabled(false)
        t.Paint = function(s, w, h)
            UI.TextMidFit(s, texte, UI.Font(13, 600), 0, h / 2, w, UI.Colors.Text2)
        end
        return t
    end

    -- 1. camouflages : tout le catalogue du char, rarete croissante, verrouilles eteints
    pages[1].pastilles, pages[2].pastilles = true, true -- listes de peintures : une pastille de teinte par ligne
    Ligne(pages[1], "peinture", "", "Peinture d'origine", nil, "D'origine", CouleurPeinture(vid, "", 0))
    for _, c in ipairs(peintures) do
        Ligne(pages[1], "peinture", c.id, c.nom, c.rarete, nil, CouleurPeinture(vid, c.id), c.verrou)
    end
    if #ids < #peintures then Info(pages[1], "Cadenas : à gagner dans les caisses (!caisses). Clique pour le voir sur l'aperçu.") end
    -- 2. peintures d'usine (deja dans le modele, gratuites)
    for _, p in ipairs(usine) do
        Ligne(pages[2], "peinture", B.IdUsine(p[1]), p[2], nil, "Gratuite", CouleurPeinture(vid, nil, p[1]))
    end
    if #usine == 0 then Info(pages[2], "Ce véhicule n'a pas d'autre peinture d'usine.") end
    -- 3. habillage 3D, par-dessus la peinture choisie
    Ligne(pages[3], "hab", "", "Aucun habillage", nil, "")
    for _, c in ipairs(habillages) do Ligne(pages[3], "hab", c.id, c.nom, c.rarete, nil, nil, c.verrou) end
    if #habs < #habillages then
        Info(pages[3], "L'habillage se pose par-dessus la peinture choisie.", " Cadenas : à gagner dans les caisses (!caisses).")
    else
        Info(pages[3], "L'habillage se pose par-dessus la peinture choisie.")
    end
    -- 4. nom peint et logo (ouverts à tous depuis le 01/10)
    if pinceau then
        local pg = pages[4]
        -- le nom ne se peint que sur les vehicules qui ont des bandeaux (B.Plaques) : les vehicules legers n'en ont pas,
        -- le joueur peindrait un nom que personne ne voit (09/10) ; le logo, lui, marche partout
        local avecNom = B.Plaques and B.Plaques[vid] ~= nil
        if avecNom then
            Titre(pg, "Nom peint sur les flancs (" .. B.NomMax .. " caractères au plus)", S(4))
            local function Compteur(val)
                return (utf8.len(val) or #val) .. " / " .. B.NomMax
            end
            local champ = vgui.Create("LimuleUIEntry", pg)
            champ:Dock(TOP)
            champ:DockMargin(0, 0, margeD, S(8))
            champ:SetTall(S(38))
            champ:SetValue(etat.nom)
            champ:SetUnit(Compteur(etat.nom))
            champ.entry.LBDH_LangueBrut = true -- texte du joueur : jamais traduit
            -- pas une lettre de plus que le maximum
            champ.entry.AllowInput = function(e)
                local n = utf8.len(e:GetValue() or "")
                return n ~= nil and n >= B.NomMax
            end
            champ.OnChange = function(s, val)
                etat.nom = val or ""
                s:SetUnit(Compteur(etat.nom))
            end
            fr.champ = champ
            local peindre = vgui.Create("LimuleUIButton", pg)
            peindre:SetVariant("secondary")
            peindre:SetIcon("paint-brush")
            peindre:SetLabel("Peindre le nom")
            peindre:Dock(TOP)
            peindre:DockMargin(0, 0, margeD, 0)
            peindre:SetTall(S(38))
            peindre.lbdh_texte = "Peindre le nom" -- retrouve le bouton dans les essais
            peindre.noClickSound = true
            peindre.DoClick = function()
                net.Start("lbdh_blindes_nom")
                net.WriteString(champ:GetValue() or "")
                net.WriteString(etat.garage)
                net.SendToServer()
                Fermer()
            end
            Info(pg, "Le nom s'affiche sur l'aperçu pendant la saisie ; il se peint à part, sans changer le camouflage.")
        end

        -- logo : un par char, insignes du camp du char ; pose par clic sur l'apercu
        Titre(pg, "Logo peint (un par véhicule, insignes de ton camp)", avecNom and S(12) or S(4))
        local choix = { { id = nil, nom = "Aucun" } }
        for _, lg in ipairs(B.Logos) do
            if lg.camp == v.camp then choix[#choix + 1] = lg end
        end
        local tuile, tuileEcart = S(58), S(6)
        local colonnes = math.max(1, math.floor((utile + tuileEcart) / (tuile + tuileEcart)))
        local rangees = math.ceil(#choix / colonnes)
        local grille = vgui.Create("LimuleUIGrid", pg)
        grille.gap = tuileEcart
        grille:SetColumns(colonnes)
        grille:Dock(TOP)
        grille:DockMargin(0, 0, margeD, S(8))
        grille:SetTall(tuile * rangees + tuileEcart * (rangees - 1))
        for _, lg in ipairs(choix) do
            local b = vgui.Create("DButton", grille)
            b:SetText("")
            b:SetSize(tuile, tuile)
            b.LimuleTip = lg.nom
            b.lbdh_logo = lg.id or "" -- retrouve la tuile dans les essais
            local icone = lg.id and Icone(lg.id) or nil
            b.Paint = function(p, w, h)
                local C = UI.Colors
                local sel = etat.logo_id == lg.id
                local hov = UI.Anim(p, "h", p:IsHovered() and 1 or 0, 18)
                UI.RoundRect(0, 0, w, h, S(8), sel and C.Accent or C.Line)
                UI.RoundRect(1, 1, w - 2, h - 2, S(8) - 1, sel and UI.Mix(C.Surface2, C.Accent, 0.16)
                    or UI.LerpColor(UI.PC(p, "bg"), hov, C.Surface2, C.Surface3))
                if icone then
                    local c = math.min(w, h) - S(10)
                    surface.SetMaterial(icone)
                    surface.SetDrawColor(255, 255, 255, 255)
                    surface.DrawTexturedRect(math.floor((w - c) / 2), math.floor((h - c) / 2), c, c)
                else
                    UI.TextMid("Aucun", UI.Font(13, 500), w / 2, h / 2, C.Text3, TEXT_ALIGN_CENTER)
                end
                return true
            end
            b.OnCursorEntered = function() UI.Sound("hover") end
            b.DoClick = function()
                UI.Sound("pick")
                -- la forme du char se charge des le choix (~1 s une fois) : le premier clic sur le char pose directement
                if lg.id then ChargerForme(function() end) end
                etat.logo_id = lg.id
                if not lg.id then
                    if etat.logo and etat.logo.maille then etat.logo.maille:Destroy() end
                    etat.logo = nil
                elseif etat.logo then
                    etat.logo.l.id = lg.id -- meme forme, autre insigne
                end
            end
        end

        -- curseur : libellé à gauche, LimuleUISlider à droite (il joue son propre son au relâcher)
        local libelleW = S(140)
        local function Curseur(texte, mini, maxi, val, rappel)
            local ligne = vgui.Create("Panel", pg)
            ligne:Dock(TOP)
            ligne:DockMargin(S(4), 0, margeD, S(2))
            ligne:SetTall(S(34))
            local c = vgui.Create("LimuleUISlider", ligne)
            c:SetMinMax(mini, maxi)
            c:SetDecimals(0)
            c:SetFormat(function(x) return tostring(math.Round(x)) end)
            c:SetValue(val)
            c.OnChange = function(_, x) rappel(x) end
            ligne.PerformLayout = function(_, w, h)
                c:SetPos(libelleW, 0)
                c:SetSize(w - libelleW, h)
            end
            ligne.Paint = function(_, _, h)
                UI.TextMid(texte, UI.Font(13, 500), 0, h / 2, UI.Colors.Text2)
            end
            return c
        end
        etat.curseur_taille = Curseur("Taille (pouces)", B.LogoTaille.min, B.LogoTaille.max, etat.taille, function(x)
            etat.taille = math.Round(x)
            etat.reprojeter = RealTime() + 0.2
        end)
        etat.curseur_rot = Curseur("Rotation (degrés)", -180, 180, 0, function(x)
            etat.rot = math.Round(x)
            etat.reprojeter = RealTime() + 0.2
        end)
        local poser = vgui.Create("LimuleUIButton", pg)
        poser:SetVariant("secondary")
        poser:SetIcon("stamp")
        poser:SetLabel("Peindre le logo")
        poser:Dock(TOP)
        poser:DockMargin(0, S(6), margeD, 0)
        poser:SetTall(S(38))
        poser.lbdh_texte = "Peindre le logo" -- retrouve le bouton dans les essais
        poser.noClickSound = true
        poser.DoClick = function()
            if not etat.logo_id then
                net.Start("lbdh_blindes_logo")
                net.WriteString("")
                net.WriteUInt(0, 16)
                net.WriteString(etat.garage)
                net.SendToServer()
                Fermer()
                return
            end
            if not etat.logo then
                etat.msg = "Clique d'abord sur le véhicule pour placer le logo."
                UI.Sound("refused")
                return
            end
            local donnees = B.CoderMaille(etat.logo.sommets)
            if #donnees == 0 or #donnees > 60000 then
                etat.msg = "Logo trop complexe ici."
                UI.Sound("refused")
                return
            end
            net.Start("lbdh_blindes_logo")
            net.WriteString(B.EcrireLogo(etat.logo.l))
            net.WriteUInt(#donnees, 16)
            net.WriteData(donnees, #donnees)
            net.WriteString(etat.garage)
            net.SendToServer()
            Fermer()
        end
        Info(pg, "Choisis un insigne puis clique sur le véhicule dans l'aperçu : le logo épouse la tôle (et suit la tourelle sur un char). « Aucun » puis Peindre le retire.")
    end
    Montrer(pages[courant] and courant or 1)
    timer.Simple(0.1, function() if IsValid(fr) then AllerAuChoix() end end)

    ---------------------------------------------------------------------------
    -- Bas de la fenêtre : Fermer, Appliquer
    ---------------------------------------------------------------------------
    local fermer = vgui.Create("LimuleUIButton", fr)
    fermer:SetVariant("secondary")
    fermer:SetLabel("Fermer")
    fermer:SetPos(bx + pad, basY)
    fermer:SetSize(ferW, bh)
    fermer.lbdh_texte = "Fermer"
    fermer.noClickSound = true -- le son de fermeture suffit
    fermer.DoClick = Fermer

    local function Bloque() return Verrouille(etat.peinture) or Verrouille(etat.hab) end
    local appliquer = vgui.Create("LimuleUIButton", fr)
    appliquer:SetPos(bx + W - pad - appW, basY)
    appliquer.lbdh_texte = "Appliquer"
    appliquer.noClickSound = true
    appliquer.DoClick = function()
        if Bloque() then return end
        net.Start("lbdh_blindes_choix")
        net.WriteString(etat.peinture or "")
        net.WriteString(etat.hab or "")
        net.WriteString(etat.garage)
        net.SendToServer()
        Fermer()
    end
    fr.appliquer = appliquer

    -- un choix sous cadenas se regarde sur l'aperçu mais ne s'applique pas : le bouton s'éteint et le dit
    -- (éteint, un LimuleUIButton répond au clic par le « non » de la lib)
    local bloque
    local function EtatAppliquer()
        local b = Bloque()
        if b == bloque then return end
        bloque = b
        appliquer:SetVariant(b and "secondary" or "primary")
        appliquer:SetIcon(b and "lock" or "check")
        appliquer:SetLabel(b and "À gagner en caisse" or "Appliquer")
        appliquer:SetEnabled(not b)
        appliquer:SetSize(appW, bh) -- SetLabel remet le bouton à la largeur de son libellé
    end
    EtatAppliquer()
    fr.Think = EtatAppliquer

    -- L'échelle de l'interface change : la fenêtre se refait à la bonne taille, les choix en cours sont gardés
    -- (un logo en cours de pose est à reposer).
    fr.Rouvrir = function()
        local o = etat.onglet
        silencieux = true
        B.OuvrirMenu(vid, etat.peinture, ids, pinceau, etat.nom, etat.hab, habs, logo_actuel, garage)
        silencieux = false
        if IsValid(B.Fenetre) and B.Fenetre.Montrer then B.Fenetre.Montrer(o) end
    end

    fr.OnRemove = function()
        -- une fenêtre rouverte a déjà pris la place : son hook Échap reste
        if B.Fenetre == fr then
            B.Fenetre = nil
            hook.Remove("OnPauseMenuShow", "lbdh_blindes_menu")
        end
    end

    if not silencieux then UI.Sound("open") end
    return fr
end

net.Receive("lbdh_blindes_menu", function()
    local vid = net.ReadString()
    local actuel = net.ReadString()
    local n = net.ReadUInt(8)
    local ids = {}
    for i = 1, n do ids[i] = net.ReadString() end
    local pinceau = net.ReadBool()
    local nom = net.ReadString()
    local hab = net.ReadString()
    local habs = {}
    for i = 1, net.ReadUInt(6) do habs[i] = net.ReadString() end
    local logo = net.ReadString()
    B.OuvrirMenu(vid, actuel, ids, pinceau, nom, hab, habs, logo)
end)

hook.Add("Limule.UI.ScaleChanged", "lbdh_blindes_menu", function()
    local f = B.Fenetre
    if not (IsValid(f) and f.Rouvrir) or f.ferme then return end
    timer.Simple(0, function()
        local g = B.Fenetre
        if IsValid(g) and g.Rouvrir and not g.ferme then g.Rouvrir() end
    end)
end)


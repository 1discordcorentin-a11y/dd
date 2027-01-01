-- oink.industries
-- lua source: addons/lp_glide/lua/lp_glide/dir/cl_dir.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : équipements DIR — CLIENT
    - Dessine le triflash (animé entre replié et levé) avec le modèle du véhicule,
      et ses 3 feux clignotants quand il est levé.
    - Écrit le message du PMV sur son écran (lettres orange façon LED) en le
      faisant défiler de droite à gauche, coupé aux bords de l'écran.
    - Menu (touche U, assis dans le véhicule) : texte libre + messages proposés.
    Coût : rien hors du champ de vision ; au-delà de D.DIST_DESSIN, ni texte ni feux.
---------------------------------------------------------------------------]]
local D = LPDir
local vehicules = {} -- [ent] = true (véhicules DIR connus de ce client)

surface.CreateFont("LPDir_LED", { font = "Roboto Mono", size = 64, weight = 900, antialias = true })
surface.CreateFont("LPDir_LED_Flou", { font = "Roboto Mono", size = 64, weight = 900, blursize = 6, additive = true })
surface.CreateFont("LPDir_Titre", { font = "Roboto", size = 22, weight = 700, antialias = true })
surface.CreateFont("LPDir_Texte", { font = "Roboto", size = 17, weight = 500, antialias = true })

local ORANGE = Color(255, 150, 20)
local ORANGE_FLOU = Color(255, 120, 0, 140)
local MAT_FEU = Material("sprites/light_glow02_add")
local FEU = Color(255, 160, 30)

local function Lisse(x) return x * x * (3 - 2 * x) end

-- Écran du PMV dans le monde : centre, direction de la face (vers l'arrière), largeur, hauteur.
-- Cadre relevé (geo.ecran) s'il existe, sinon boîte du modèle « pmv » des accessoires.
function D.Ecran(ent, geo)
    if geo.ecran then
        local hg, bd = ent:LocalToWorld(geo.ecran.hg), ent:LocalToWorld(geo.ecran.bd)
        return (hg + bd) * 0.5 - ent:GetForward() * 0.3, -ent:GetForward(),
            math.abs(geo.ecran.hg.y - geo.ecran.bd.y), math.abs(geo.ecran.hg.z - geo.ecran.bd.z)
    end
    local cfg = geo.pmv
    if not cfg then return end
    local e = ent.lpdPmv
    if not IsValid(e) then
        for _, p in ipairs(ent.lpProps or {}) do
            if IsValid(p.ent) and string.find(p.ent:GetModel() or "", cfg.motif, 1, true) then e = p.ent break end
        end
        if not IsValid(e) then return end
        ent.lpdPmv = e
    end
    local mn, mx = e:GetModelBounds()
    local s = e:GetModelScale() or 1
    -- face arrière : celle dont la normale part vers l'arrière du véhicule
    local avant = e:GetForward()
    local x, face
    if avant:Dot(-ent:GetForward()) >= 0 then
        x, face = mx.x, avant
    else
        x, face = mn.x, -avant
    end
    local local_centre = Vector(x, (mn.y + mx.y) * 0.5, (mn.z + mx.z) * 0.5 + (cfg.decalage_z or 0)) * s
    local centre = e:LocalToWorld(local_centre) + face * 0.3
    return centre, face, (mx.y - mn.y) * s * cfg.largeur, (mx.z - mn.z) * s * cfg.hauteur
end

-- Appelé depuis ENT:Draw (après le modèle du véhicule) : triflash + texte du PMV
function D.Dessiner(ent, csm)
    local geo = D.Geo(ent)
    if not geo then return end
    vehicules[ent] = true

    -- Animation du triflash (interpolation locale, l'état vient du serveur)
    local cible = ent:GetNW2Bool("lpd_tri", false) and 1 or 0
    local f = ent.lpdF or cible
    if f ~= cible then
        local pas = D.VIT_TRI * FrameTime()
        f = cible > f and math.min(cible, f + pas) or math.max(cible, f - pas)
        if not ent.lpdSon then
            ent.lpdSon = CreateSound(ent, "plats/elevator_move_loop1.wav")
            ent.lpdSon:PlayEx(0.35, 140)
        end
    elseif ent.lpdSon then
        ent.lpdSon:Stop()
        ent.lpdSon = nil
        ent:EmitSound("buttons/lever7.wav", 65, 110, 0.5)
    end
    ent.lpdF = f

    local tf = geo.triflash
    local m = ent.lpdTri
    if not IsValid(m) then
        m = ClientsideModel(tf.model, RENDERGROUP_OPAQUE)
        if not IsValid(m) then return end
        m:SetNoDraw(true)
        m:SetModelScale(tf.echelle, 0)
        ent.lpdTri = m
        ent:CallOnRemove("LP_DIR_Nettoyage", function(e)
            if IsValid(e.lpdTri) then e.lpdTri:Remove() end
            if e.lpdSon then e.lpdSon:Stop() end
        end)
    end
    local s = Lisse(f)
    local pos = LerpVector(s, tf.replie.pos, tf.leve.pos)
    local ang = LerpAngle(s, tf.replie.ang, tf.leve.ang)
    m:SetPos(csm:LocalToWorld(pos))
    m:SetAngles(csm:LocalToWorldAngles(ang))
    local picto = D.PICTOS[ent:GetNW2Int("lpd_picto", 1)] or D.PICTOS[1]
    if m:GetSkin() ~= picto.skin then m:SetSkin(picto.skin) end
    m:DrawModel()

    -- Texte du PMV
    local txt = ent:GetNW2String("lpd_txt", "")
    if txt == "" or EyePos():DistToSqr(ent:GetPos()) > D.DIST_DESSIN ^ 2 then return end
    local centre, face, largeur, hauteur = D.Ecran(ent, geo)
    if not centre then return end
    if (EyePos() - centre):Dot(face) <= 0 then return end -- vu de devant : rien à lire

    local echelle = 0.04
    local W, H = largeur / echelle, hauteur / echelle
    local a = face:Angle()
    a:RotateAroundAxis(a:Up(), 90)
    a:RotateAroundAxis(a:Forward(), 90)

    -- Défilement de droite à gauche sur une ligne, coupé aux bords de l'écran
    -- (plans de coupe dans le monde : le texte n'apparaît que dans le cadre).
    local k = H / 80                        -- la police fait 64 de haut : ~80 % de l'écran
    surface.SetFont("LPDir_LED")
    local tw = surface.GetTextSize(txt)     -- largeur du texte (unités de police)
    local demi = (W * 0.5) / k              -- demi-largeur de l'écran (unités de police)
    local vitesse = demi * 0.55             -- un écran traversé en ~3,6 s
    local x = demi - (CurTime() * vitesse) % (demi * 2 + tw + demi * 0.3)

    local droite = a:Forward()              -- axe des X du texte dans le monde (vers la droite du lecteur)
    local bordG = centre - droite * (largeur * 0.5)
    local bordD = centre + droite * (largeur * 0.5)
    local avant = render.EnableClipping(true)
    render.PushCustomClipPlane(droite, droite:Dot(bordG))
    render.PushCustomClipPlane(-droite, (-droite):Dot(bordD))

    cam.Start3D2D(centre, a, echelle)
        local mtx = Matrix()
        mtx:Scale(Vector(k, k, 1))
        cam.PushModelMatrix(mtx, true)
            draw.SimpleText(txt, "LPDir_LED_Flou", x, 0, ORANGE_FLOU, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(txt, "LPDir_LED", x, 0, ORANGE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        cam.PopModelMatrix()
    cam.End3D2D()

    render.PopCustomClipPlane()
    render.PopCustomClipPlane()
    render.EnableClipping(avant)
end

-- Feux du triflash (passe translucide, seulement levé et proche)
hook.Add("PostDrawTranslucentRenderables", "LP_DIR_Feux", function(_, ciel)
    if ciel then return end
    local oeil = EyePos()
    for ent in pairs(vehicules) do
        if not IsValid(ent) then
            vehicules[ent] = nil
        elseif (ent.lpdF or 0) >= 0.999 and IsValid(ent.lpdTri) and oeil:DistToSqr(ent:GetPos()) < D.DIST_DESSIN ^ 2 then
            local geo = D.Geo(ent)
            local m = ent.lpdTri
            -- alternance : feu du haut, puis les deux du bas (motif Photon « alternate »)
            local etape = math.floor(CurTime() / 0.18) % 4
            local haut = etape < 2
            local face = m:GetForward()
            local vue = (oeil - m:GetPos()):GetNormalized():Dot(face)
            if vue > 0 then
                render.SetMaterial(MAT_FEU)
                for i, p in ipairs(geo.triflash.feux) do
                    if (i == 1) == haut then
                        local w = m:LocalToWorld(p * geo.triflash.echelle)
                        render.DrawSprite(w, 34 * vue, 34 * vue, FEU)
                    end
                end
            end
        end
    end
end)

-- Menu du PMV
local function OuvrirMenu(ent)
    if IsValid(D.Menu) then D.Menu:Remove() end
    local fr = vgui.Create("DFrame")
    D.Menu = fr
    fr:SetSize(420, 330)
    fr:Center()
    fr:SetTitle("")
    fr:ShowCloseButton(false)
    fr:MakePopup()
    fr.Paint = function(s, w, h)
        draw.RoundedBox(10, 0, 0, w, h, Color(18, 20, 26, 245))
        draw.SimpleText("Panneau à messages (PMV)", "LPDir_Titre", 18, 16, color_white)
        draw.SimpleText("64 caractères maximum, le message défile sur le panneau", "LPDir_Texte", 18, 42, Color(170, 175, 185))
    end

    local champ = vgui.Create("DTextEntry", fr)
    champ:SetPos(18, 70)
    champ:SetSize(384, 34)
    champ:SetFont("LPDir_Texte")
    champ:SetText(ent:GetNW2String("lpd_txt", ""))
    champ:SetPlaceholderText("Tape ton message…")
    champ.AllowInput = function(s, c) return utf8.len(s:GetValue() or "") >= D.TEXTE_MAX end
    champ:RequestFocus()

    local function Envoyer(txt)
        net.Start("LP_DIR_Texte")
        net.WriteString(D.Nettoyer(txt))
        net.SendToServer()
        fr:Remove()
    end
    champ.OnEnter = function(s) Envoyer(s:GetValue()) end

    local liste = vgui.Create("DIconLayout", fr)
    liste:SetPos(18, 114)
    liste:SetSize(384, 150)
    liste:SetSpaceX(6)
    liste:SetSpaceY(6)
    for _, msg in ipairs(D.MESSAGES) do
        local b = liste:Add("DButton")
        b:SetText(msg)
        b:SetFont("LPDir_Texte")
        b:SizeToContentsX(20)
        b:SetTall(26)
        b:SetTextColor(Color(255, 170, 60))
        b.Paint = function(s, w, h) draw.RoundedBox(6, 0, 0, w, h, s:IsHovered() and Color(60, 50, 30) or Color(36, 38, 46)) end
        b.DoClick = function() champ:SetText(msg) champ:RequestFocus() end
    end

    local function Bouton(texte, x, w, coul, fn)
        local b = vgui.Create("DButton", fr)
        b:SetPos(x, 282)
        b:SetSize(w, 32)
        b:SetText(texte)
        b:SetFont("LPDir_Texte")
        b:SetTextColor(color_white)
        b.Paint = function(s, ww, hh) draw.RoundedBox(6, 0, 0, ww, hh, s:IsHovered() and coul or Color(coul.r * 0.7, coul.g * 0.7, coul.b * 0.7)) end
        b.DoClick = fn
    end
    Bouton("Afficher", 18, 150, Color(210, 120, 20), function() Envoyer(champ:GetValue()) end)
    Bouton("Éteindre", 176, 110, Color(120, 50, 50), function() Envoyer("") end)
    Bouton("Fermer", 294, 108, Color(60, 64, 76), function() fr:Remove() end)
end

hook.Add("PlayerButtonDown", "LP_DIR_Menu", function(ply, bouton)
    if bouton ~= D.TOUCHE_MENU or ply ~= LocalPlayer() or not IsFirstTimePredicted() then return end
    if vgui.GetKeyboardFocus() or gui.IsGameUIVisible() then return end
    local ent = D.VehiculeDe(ply)
    if ent then OuvrirMenu(ent) end
end)

-- Aide discrète en bas d'écran quand on est assis dans un véhicule DIR
hook.Add("HUDPaint", "LP_DIR_Aide", function()
    local ent = D.VehiculeDe(LocalPlayer())
    if not ent then return end
    local picto = D.PICTOS[ent:GetNW2Int("lpd_picto", 1)] or D.PICTOS[1]
    local t = string.format("J : triflash (%s)   B : pictogramme (%s)   N : message du PMV",
        ent:GetNW2Bool("lpd_tri", false) and "levé" or "rabattu", picto.nom)
    surface.SetFont("LPDir_Texte")
    local w = surface.GetTextSize(t)
    -- au-dessus de la capsule lp_hud (file commune du bas) ; sinon ancien emplacement
    -- au-dessus de la capsule lp_hud (file commune du bas, LPHud.BasY, lp_hud ≥ 2.3.12) ;
    -- v210 (16/12) : sans BasY, repli au-dessus de la capsule (avant : ScrH() − 46, caché dessous)
    local y = (LPHud and LPHud.BasY) and LPHud.BasY("glide_dir", 28, 20) or (math.floor(ScrH() * 0.86) - 28)
    local x = ScrW() * 0.5 - w * 0.5 - 12
    draw.RoundedBox(6, x, y, w + 24, 28, Color(15, 17, 22, 200))
    draw.SimpleText(t, "LPDir_Texte", ScrW() * 0.5, y + 14, Color(235, 235, 240), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)


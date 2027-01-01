-- oink.industries
-- lua source: addons/lp_convoyeur/lua/lp_convoyeur/cl_convoyeur.lua
--[[-------------------------------------------------------------------------
    lp_convoyeur : affichage (client)
    - convoyeur en tournée : encadré (temps, à bord, arrêts) + repères des arrêts restants, puis du dépôt ;
    - tout le monde : mallette dessinée dans les mains du porteur (1re et 3e personne), touche pour la poser
      (X par défaut : lp_convoyeur_touche), consigne en bas de l'écran ;
    - étiquettes 3D (régulateur, salle forte, points de collecte, charge), barre d'ouverture d'une mallette.
    Rien n'est décidé ici : le serveur revérifie tout.
---------------------------------------------------------------------------]]
local Cv = LPConv
local cfg = Cv.Config
local H = LPHud
if not H then return end
local S = H.S
local K = H.Config.Couleurs

local MARINE  = K.Marine or { 11, 20, 40 }
local BORD    = K.MarineBord or { 34, 48, 77 }
local IVOIRE  = K.Ivoire or { 243, 239, 227 }
local OR      = K.Or or { 198, 163, 94 }
local GRIS    = K.TexteMarine or { 155, 164, 185 }
local DOUX    = K.DouxMarine or { 155, 164, 185 }
local VERT    = K.Vert or { 70, 190, 110 }
local ROUGE   = K.Rouge or { 229, 72, 77 }

local P, L = {}, {}
local function polices()
    P.Label = H.Police("LPConvLabel", 800, 11)
    P.Titre = H.Police("LPConvTitre", 800, 16)
    P.Texte = H.Police("LPConvTexte", 600, 13)
    P.Petit = H.Police("LPConvPetit", 600, 12)
    for k, v in pairs(P) do L[k] = H.Hauteur(v) end
    local f = (H.Config and H.Config.Polices) or {}
    surface.CreateFont("LPConv3D", { font = f[800] or "Roboto", size = 40, weight = 800, extended = true, antialias = true })
end
polices()
hook.Add("LPHud_Echelle", "LPConv", polices)

---------------------------------------------------------------- état de la tournée
local E = { actif = false }
net.Receive("LPConv.Etat", function()
    E = { actif = net.ReadBool() }
    if not E.actif then return end
    E.fin = net.ReadFloat()
    E.van = net.ReadEntity()
    E.nb = net.ReadUInt(6)
    E.valeur = net.ReadUInt(24)
    E.depot = net.ReadVector()
    E.arrets = {}
    for i = 1, net.ReadUInt(4) do
        E.arrets[i] = { type = net.ReadString(), nom = net.ReadString(), pos = net.ReadVector(), fait = net.ReadBool() }
    end
end)

local function mmss(s)
    s = math.max(0, math.floor(s))
    return string.format("%d:%02d", math.floor(s / 60), s % 60)
end

---------------------------------------------------------------- poser la mallette (touche)
local touche = CreateClientConVar("lp_convoyeur_touche", tostring(cfg.Mallette.Touche or KEY_X), true, false, "Touche pour poser la mallette de fonds (code KEY_*)")
hook.Add("PlayerButtonDown", "LPConv.Lacher", function(ply, bouton)
    if not IsFirstTimePredicted() or ply ~= LocalPlayer() then return end
    if bouton ~= touche:GetInt() or not Cv.Porte(ply) then return end
    if vgui.GetKeyboardFocus() or gui.IsGameUIVisible() then return end
    net.Start("LPConv.Lacher")
    net.SendToServer()
end)

---------------------------------------------------------------- mallette dans les mains (visible par tous)
local modele
local function mallette()
    if IsValid(modele) then return modele end
    local c = cfg.Modeles
    local m = file.Exists(c.Mallette, "GAME") and c.Mallette or c.MalletteSecours   -- 1.0.3 : IsValidModel faux côté client tant que non chargé
    modele = ClientsideModel(m, RENDERGROUP_OPAQUE)
    if IsValid(modele) then modele:SetNoDraw(true) modele:DrawShadow(false) end
    return modele
end
local function dessiner(pos, ang)
    local m = mallette()
    if not IsValid(m) then return end
    local c = (m:OBBMins() + m:OBBMaxs()) * 0.5
    m:SetPos(pos - ang:Forward() * c.x + ang:Right() * c.y - ang:Up() * c.z)
    m:SetAngles(ang)
    m:SetupBones()
    m:DrawModel()
end
-- 3e personne : dans la main droite, le long de la jambe
hook.Add("PostPlayerDraw", "LPConv.Mallette", function(ply)
    if not Cv.Porte(ply) or not ply:Alive() or ply:InVehicle() then return end
    if EyePos():DistToSqr(ply:GetPos()) > 2500 ^ 2 then return end
    local a = Angle(0, ply:EyeAngles().y, 0)
    local os = ply:LookupBone("ValveBiped.Bip01_R_Hand")
    local pos = os and ply:GetBonePosition(os)
    local repli = ply:GetPos() + a:Right() * 12 + a:Forward() * 4 + Vector(0, 0, 32)
    if not pos or pos:DistToSqr(repli) > 30 ^ 2 then pos = repli end
    dessiner(pos - Vector(0, 0, 8), a + Angle(0, 90, 0))
end)
-- 1re personne : en bas à droite de l'écran
hook.Add("PostDrawTranslucentRenderables", "LPConv.Mallette", function(_, ciel)
    if ciel then return end
    local moi = LocalPlayer()
    if not IsValid(moi) or not Cv.Porte(moi) or moi:InVehicle() or moi:ShouldDrawLocalPlayer() then return end
    local a = EyeAngles()
    dessiner(EyePos() + a:Forward() * 18 - a:Up() * 14 + a:Right() * 9, Angle(0, a.y + 90, 0))
end)

---------------------------------------------------------------- étiquettes 3D
local FOND = Color(11, 20, 40, 225)
function Cv.Etiquette(ent, texte, hauteur, rouge)
    local ep = EyePos()
    local pos = ent:GetPos() + Vector(0, 0, hauteur or 60)
    local d2 = ep:DistToSqr(pos)
    if d2 > 320 ^ 2 then return end
    local a = math.Clamp(1 - (math.sqrt(d2) - 240) / 80, 0, 1)
    local ang = Angle(0, (ep - pos):Angle().y + 90, 90)
    cam.Start3D2D(pos, ang, 0.07)
        surface.SetFont("LPConv3D")
        local w = surface.GetTextSize(texte) + 48
        draw.RoundedBox(16, -w / 2, -34, w, 64, ColorAlpha(FOND, 225 * a))
        draw.SimpleText(texte, "LPConv3D", 0, -2, rouge and Color(229, 72, 77, 255 * a) or Color(243, 239, 227, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

function Cv.DessinerMallette(e)
    local fin = e:GetNW2Float("LPConv_OuvreFin", 0)
    if fin > CurTime() then
        local f = 1 - math.Clamp((fin - CurTime()) / cfg.Mallette.Ouverture, 0, 1)
        local ep = EyePos()
        local pos = e:GetPos() + Vector(0, 0, 22)
        if ep:DistToSqr(pos) > 400 ^ 2 then return end
        cam.Start3D2D(pos, Angle(0, (ep - pos):Angle().y + 90, 90), 0.07)
            draw.RoundedBox(12, -170, -30, 340, 60, FOND)
            draw.RoundedBox(6, -150, 4, 300, 12, Color(34, 48, 77))
            draw.RoundedBox(6, -150, 4, 300 * f, 12, Color(198, 163, 94))
            draw.SimpleText("Ouverture · " .. math.ceil(fin - CurTime()) .. " s", "LPConv3D", 0, -12, Color(243, 239, 227), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        cam.End3D2D()
    else
        local volee = e:GetNW2Bool("LPConv_Volee", false)
        local lp = LocalPlayer()
        -- 1.0.6 : consigne « maintiens E » pour qui peut la forcer
        local peut = volee and IsValid(lp) and not (LPConv.EstPolice and LPConv.EstPolice(lp)) and not (LPConv.EstConvoyeur and LPConv.EstConvoyeur(lp))
        Cv.Etiquette(e, peut and "Mallette volée · maintiens E pour forcer" or (volee and "Mallette de fonds (volée)" or "Mallette de fonds"), 20)
    end
end

---------------------------------------------------------------- repère (bord d'écran si hors champ)
local function repere(pos, texte, couleur)
    local ep = EyePos()
    local d = ep:Distance(pos)
    local sc = pos:ToScreen()
    local w, h = ScrW(), ScrH()
    local marge = S(40)
    local x, y = sc.x, sc.y
    if not (sc.visible and x > marge and x < w - marge and y > marge and y < h - marge) then
        local dir = pos - ep
        local a = EyeAngles()
        local fx, fy = dir:Dot(a:Right()), -dir:Dot(a:Up())
        local l = math.sqrt(fx * fx + fy * fy)
        if l < 0.01 then fx, fy, l = 0, 1, 1 end
        fx, fy = fx / l, fy / l
        local k = math.min((w / 2 - marge) / math.max(math.abs(fx), 0.001), (h / 2 - marge) / math.max(math.abs(fy), 0.001))
        x, y = w / 2 + fx * k, h / 2 + fy * k
    end
    H.Rond(x, y, S(15), MARINE, 230)
    H.Rond(x, y, S(12), couleur, 255)
    H.Icone("pin", x, y, S(13), MARINE, 255)
    local m = d * 0.019
    H.Texte(texte .. " · " .. (m >= 1000 and string.format("%.1f km", m / 1000) or string.format("%d m", m)), P.Petit, x, y + S(18), IVOIRE, 255, 1)
end

---------------------------------------------------------------- HUD
local ICONES = { superette = "bag", distributeur = "card", collecte = "money" }
local fondu = 0
hook.Add("HUDPaint", "LPConv", function()
    local moi = LocalPlayer()
    if not IsValid(moi) then return end

    -- consigne de la mallette portée
    if Cv.Porte(moi) and moi:Alive() then
        local nomTouche = string.upper(input.GetKeyName(touche:GetInt()) or "X")
        local volee = moi:GetNW2Bool("LPConv_Volee", false)
        local livraison = moi:GetNW2Bool("LPConv_Livraison", false)
        -- 1.0.8 : consigne à jour (depuis 1.0.6 on force partout : poser, puis maintenir E 10 s)
        local t = volee and ("Mallette volée · " .. H.Argent(moi:GetNW2Int("LPConv_Porte", 0)) .. " · " .. nomTouche
                .. " pour la poser, puis maintiens E dessus " .. (cfg.Mallette.Ouverture or 10) .. " s pour l'ouvrir et prendre l'argent")
            or livraison and ("Mallette du distributeur · G sur le distributeur de la tournée pour l'approvisionner · " .. nomTouche .. " pour la poser")
            or ("Mallette de fonds · " .. H.Argent(moi:GetNW2Int("LPConv_Porte", 0)) .. " · charge-la dans le fourgon (G) · "
                .. nomTouche .. " pour la poser")
        local tw = H.Largeur(t, P.Texte) + S(36)
        local x, y = ScrW() / 2 - tw / 2, ScrH() - S(150)
        H.BoiteBord(x, y, tw, S(34), S(17), MARINE, BORD, 235)
        H.Texte(t, P.Texte, ScrW() / 2, y + (S(34) - L.Texte) / 2, volee and ROUGE or IVOIRE, 255, 1)
    end

    -- 1.0.9 : mallette volée visée → consigne au centre de l'écran ; ouverture en cours → barre de progression
    if moi:Alive() and not moi:InVehicle() then
        local tr = moi:GetEyeTrace()
        local e = tr.Entity
        local mienne = nil
        if IsValid(e) and e:GetClass() == "lp_convoyeur_mallette" and e:GetNW2Bool("LPConv_Volee", false)
            and moi:EyePos():DistToSqr(tr.HitPos) <= (cfg.Distance or 130) ^ 2 then
            mienne = e
        end
        -- ouverture en cours par moi (même si je ne vise plus exactement la mallette)
        -- (recherche limitée à 5 fois par seconde)
        if CurTime() > (Cv.ProchaineRecherche or 0) then
            Cv.ProchaineRecherche = CurTime() + 0.2
            Cv.MonOuverture = nil
            for _, x in ipairs(ents.FindByClass("lp_convoyeur_mallette")) do
                if x:GetNW2Entity("LPConv_OuvrePar") == moi and x:GetNW2Float("LPConv_OuvreFin", 0) > CurTime() then Cv.MonOuverture = x break end
            end
        end
        local ouvre = IsValid(Cv.MonOuverture) and Cv.MonOuverture:GetNW2Float("LPConv_OuvreFin", 0) > CurTime() and Cv.MonOuverture or nil
        local cx, cy = ScrW() / 2, ScrH() / 2 + S(70)
        if IsValid(ouvre) then
            local fin = ouvre:GetNW2Float("LPConv_OuvreFin", 0)
            local duree = cfg.Mallette.Ouverture or 10
            local f = 1 - math.Clamp((fin - CurTime()) / duree, 0, 1)
            local w, h = S(320), S(58)
            H.BoiteBord(cx - w / 2, cy, w, h, S(14), MARINE, BORD, 240)
            H.Texte("Ouverture de la mallette · garde E enfoncé · " .. math.ceil(fin - CurTime()) .. " s", P.Texte, cx, cy + S(9), IVOIRE, 255, 1)
            H.Boite(cx - w / 2 + S(16), cy + S(34), w - S(32), S(10), S(5), BORD, 255)
            H.Boite(cx - w / 2 + S(16), cy + S(34), (w - S(32)) * f, S(10), S(5), OR, 255)
        elseif IsValid(mienne) and not (Cv.EstPolice and Cv.EstPolice(moi)) and not (Cv.EstConvoyeur and Cv.EstConvoyeur(moi)) then
            local v = mienne:GetNW2Int("LPConv_Valeur", 0)
            local t
            if Cv.Porte and Cv.Porte(moi) then
                t = "Pose d'abord ta mallette (" .. string.upper(input.GetKeyName(touche:GetInt()) or "X") .. "), puis maintiens E ici"
            else
                t = "Maintiens E pour ouvrir la mallette" .. (v > 0 and (" · " .. H.Argent(v)) or "")
            end
            local w = H.Largeur(t, P.Texte) + S(40)
            H.BoiteBord(cx - w / 2, cy, w, S(36), S(18), MARINE, BORD, 240)
            H.Texte(t, P.Texte, cx, cy + (S(36) - L.Texte) / 2, OR, 255, 1)
        end
    end

    fondu = H.Lisser(fondu, E.actif and 1 or 0, 8)
    if fondu < 0.02 or not E.arrets then return end
    local a = 255 * fondu
    local reste = (E.fin or 0) - CurTime()

    -- encadré
    local w = S(290)
    local n = #E.arrets
    local resteDistrib = false
    for _, ar in ipairs(E.arrets) do if ar.type == "distributeur" and not ar.fait then resteDistrib = true end end
    local h = S(16) + L.Label + S(4) + L.Titre + S(10) + L.Texte + S(10) + n * (L.Texte + S(8)) + S(8) + L.Petit + S(14)
    if resteDistrib then h = h + L.Petit + S(4) end
    local x, y = ScrW() - w - S(24), ScrH() * 0.30
    local disposition = LPHud and LPHud.Disposition
    if disposition then disposition.Debut("convoi", x, y, w, h, 1, 0) end
    H.BoiteBord(x, y, w, h, S(14), MARINE, BORD, 235 * fondu)
    local cy = y + S(16)
    H.Texte("TRANSPORT DE FONDS", P.Label, x + S(16), cy, OR, a)
    cy = cy + L.Label + S(4)
    H.Texte("Tournée en cours", P.Titre, x + S(16), cy, IVOIRE, a)
    H.Texte(mmss(reste), P.Titre, x + w - S(16), cy, reste < 180 and ROUGE or IVOIRE, a, 2)
    cy = cy + L.Titre + S(10)
    H.Texte("À bord : " .. (E.nb or 0) .. " mallette(s) · " .. H.Argent(E.valeur or 0), P.Texte, x + S(16), cy, GRIS, a)
    cy = cy + L.Texte + S(10)
    local restants = 0
    for _, ar in ipairs(E.arrets) do
        local c = ar.fait and VERT or IVOIRE
        H.Icone(ar.fait and "check" or (ICONES[ar.type] or "pin"), x + S(16) + S(7), cy + L.Texte / 2, S(13), c, a)
        H.Texte(H.Couper(ar.nom, P.Texte, w - S(60)), P.Texte, x + S(16) + S(22), cy, ar.fait and DOUX or IVOIRE, a)
        cy = cy + L.Texte + S(8)
        if not ar.fait then restants = restants + 1 end
    end
    cy = cy + S(8)
    if restants > 0 and resteDistrib then
        H.Texte("Distributeur : prends sa mallette dans le fourgon (G).", P.Petit, x + S(16), cy, DOUX, a)
        cy = cy + L.Petit + S(4)
    end
    H.Texte(restants > 0 and "Arrêts en vert : faits. Collecte : G sur le commerce." or "Tous les arrêts sont faits : retour au dépôt.",
        P.Petit, x + S(16), cy, restants > 0 and DOUX or OR, a)
    if disposition then disposition.Fin() end

    -- repères
    if fondu < 0.9 then return end
    for _, ar in ipairs(E.arrets) do if not ar.fait then repere(ar.pos, ar.nom, OR) end end
    if restants == 0 and E.depot then repere(E.depot, "Dépôt", VERT) end
end)


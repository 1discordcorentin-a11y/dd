-- oink.industries
-- lua source: addons/radio_ww2_fixe_linked/lua/entities/ww2_radio_fixe/cl_init.lua
include("shared.lua")

--[[ Poste radio fixe — client : ce qui se voit en jeu, hors fenêtre.
       - l'étiquette posée au-dessus du poste (nom, fréquence, « Appuie sur E » ou « Hors service ») ;
       - le combiné tenu en main et son câble ;
       - le cadre « Radio fixe » à l'écran tant qu'on tient le combiné.
     La fenêtre de réglage (touche E) est dans cl_fenetre.lua, inclus en bas ; les deux fichiers partagent la
     table WW2FixedRadio.

     Refait le 10/11 avec les primitives de LimuleLib v3 seulement : boîtes en UI.RoundRect, textes en UI.TextMid
     avec UI.Font, couleurs lues dans UI.Colors au dessin, tailles en UI.S, sans capitales. Plus aucun appel à
     l'ancienne lib (LimuleLib v2) ni police créée ici.
     Sans la lib v3 : l'étiquette et le cadre se replient sur du texte du jeu ; la fenêtre répond dans le chat. ]]

WW2FixedRadio = WW2FixedRadio or {}
local M = WW2FixedRadio

local HANDSET_MODEL = "models/radio/w_radio_ww2.mdl"
local RADIO_SWEP = "wep_radio_usa_ww2"

local FREQ_MIN, FREQ_MAX = 90.01, 99.99
local CHAN_MIN, CHAN_MAX = 1, 999
M.FREQ_MIN, M.FREQ_MAX, M.CHAN_MIN, M.CHAN_MAX = FREQ_MIN, FREQ_MAX, CHAN_MIN, CHAN_MAX
M.USE_DISTANCE = 180
M.NOM_DEFAUT = "Poste Radio Fixe"

-- Lib v3 -------------------------------------------------------------------

--[[ Limule.UI prête à dessiner (l'or de lbdh_limule3 arrive après le chargement : couleurs lues au dessin).
     composants = true : les panneaux de la fenêtre doivent être là aussi. Rend nil si la lib n'est pas prête. ]]
local COMPOSANTS = { "LimuleUIButton", "LimuleUIIconButton", "LimuleUIEntry", "LimuleUIToggle" }
function M.UIv3(composants)
    local L = Limule
    if not L or not L.Booted or L.BootError then return nil end
    local UI = L.UI
    if not (UI and UI.Colors and UI.Colors.Accent and UI.Colors.Veil and UI.RoundRect and UI.RoundRectEx and UI.Rect
        and UI.Font and UI.DrawIcon and UI.S and UI.Scale and UI.TextMid and UI.TextMidFit and UI.TextW and UI.Mix
        and UI.Alpha and UI.Sound) then
        return nil
    end
    if composants then
        for _, nom in ipairs(COMPOSANTS) do
            if not vgui.GetControlTable(nom) then return nil end
        end
    end
    return UI
end

--[[ La version anglaise (lbdh_langue) traduit les textes au moment où ils sont dessinés. Ceux qui sont coupés ou
     mis en lignes avant d'être dessinés (notification, texte d'attente d'un champ) sont traduits ici. ]]
function M.Tr(texte)
    local Lg = LBDH_Langue
    if Lg and Lg.T then return Lg.T(texte) end
    return texte
end

-- Retour d'action : notification de LimuleLib v3, sinon une ligne dans le chat.
function M.Dire(texte, erreur)
    local L = Limule
    if L and L.Booted and not L.BootError and L.Notify and L.Notify.Show and L.NOTIFY then
        L.Notify.Show(M.Tr(texte), erreur and L.NOTIFY.ERROR or L.NOTIFY.INFO, 5)
    else
        chat.AddText(Color(210, 160, 50), "[Radio] ", color_white, texte)
    end
end

-- Fréquences ----------------------------------------------------------------

local function ChanToFreq(chan)
    return 90 + math.Clamp(math.Round(tonumber(chan) or CHAN_MIN), CHAN_MIN, CHAN_MAX) / 100
end

local function FreqToChan(freq)
    freq = math.Clamp(tonumber(freq) or FREQ_MIN, FREQ_MIN, FREQ_MAX)
    return math.Clamp(math.Round((freq - 90) * 100), CHAN_MIN, CHAN_MAX)
end

local function FmtChan(chan)
    return string.format("%.2f", ChanToFreq(chan))
end

M.ChanToFreq, M.FreqToChan, M.FmtChan = ChanToFreq, FreqToChan, FmtChan

-- Canaux des autres radios du joueur, pour pouvoir caler le poste dessus.
function M.GetOwnMobileChannel()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply.HasWeapon or not ply:HasWeapon(RADIO_SWEP) then return nil end

    local wep = ply:GetWeapon(RADIO_SWEP)
    if not IsValid(wep) or not wep.GetChannel then return nil end

    local chan = wep:GetChannel()
    return chan >= CHAN_MIN and chan <= CHAN_MAX and chan or nil
end

function M.GetOwnVehicleChannel()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:InVehicle() then return nil end

    local seat = ply:GetVehicle()
    if not IsValid(seat) or not seat:GetNWBool("HasRadio") then return nil end

    local chan = seat:GetNWInt("Channel", 0)
    return chan >= CHAN_MIN and chan <= CHAN_MAX and chan or nil
end

--[[ Courbe de l'oscillo, centrée sur cy, de x à x + w. Une colonne par pixel, reliée à la précédente : le trait
     reste continu quand la courbe monte vite. amp = demi-hauteur, pas = radians par pixel, ep = épaisseur. ]]
function M.Onde(x, cy, w, amp, phase, pas, harmonique, col, ep)
    surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
    x, cy = math.Round(x), math.Round(cy)
    local avant = cy
    for i = 0, w - 1 do
        local env = math.sin((i / w) * math.pi) * amp
        local y = math.sin(i * pas + phase) * env
        if harmonique then y = y + math.sin(i * 0.51 - phase * 1.7) * env * 0.35 end
        y = math.Round(cy + y)
        local haut = math.min(avant, y)
        surface.DrawRect(x + i, haut, 1, math.max(avant, y) - haut + ep)
        avant = y
    end
end

-- Étiquette au-dessus du poste ------------------------------------------------

--[[ Même place et même taille dans le monde qu'avant (27 unités de large, à 38 unités au-dessus du poste, visible
     à moins de 320 unités, pleine sous 200).
     Polices doublées (40, 48 et 28 : le double de 20, 24 et 14) à une échelle de pose réduite : le dessin 3D2D
     agrandit une police comme une image, et à cette taille une police de 24 serait floue de près. UI.Font suit
     l'échelle de l'interface ; l'échelle de pose est divisée par elle : l'étiquette garde la même taille dans le
     monde sur tous les écrans. ]]
local ETIQ_ECHELLE = 0.045
local ETIQ_HAUTEUR = Vector(0, 0, 38)
local ETIQ_MAX, ETIQ_PLEINE = 320, 200
-- Passes de profondeur (lampe torche, SSAO) : le poste oui, l'étiquette non.
local PASSE_PROFONDEUR = bit.bor(STUDIO_SHADOWDEPTHTEXTURE or 0, STUDIO_SSAODEPTHTEXTURE or 0)

-- Dessine l'étiquette centrée sur cx, cy (0, 0 dans le monde). Renvoie sa largeur et sa hauteur.
function M.DessinerEtiquette(UI, nom, canal, allume, cx, cy, alpha)
    local S, C = UI.S, UI.Colors
    local pNom, pFreq, pEtat = UI.Font(40, 700), UI.Font(48, 700), UI.Font(28, 600)

    local w = math.max(S(600), UI.TextW(nom, pNom) + S(112))
    local h = S(196)
    local x, y = math.Round(cx - w / 2), math.Round(cy - h / 2)

    UI.RoundRect(x, y, w, h, S(22), UI.Alpha(C.Surface1, alpha * 0.94))
    -- barre d'accent à gauche, comme le cadre à l'écran
    UI.RoundRect(x + S(18), y + S(26), S(8), h - S(52), S(4), UI.Alpha(C.Accent, alpha))

    UI.TextMid(nom, pNom, cx, y + S(46), UI.Alpha(C.Text, alpha), TEXT_ALIGN_CENTER)
    UI.TextMid(FmtChan(canal) .. " MHz", pFreq, cx, y + S(103), UI.Alpha(C.Accent, alpha), TEXT_ALIGN_CENTER)
    UI.TextMid(allume and "Appuie sur E" or "Hors service", pEtat, cx, y + S(158),
        UI.Alpha(allume and C.Ok or C.Bad, alpha), TEXT_ALIGN_CENTER)
    return w, h
end

-- Sans LimuleLib v3 : les mêmes textes, police du jeu.
local function EtiquetteSansLib(nom, canal, allume, alpha)
    local noir = Color(0, 0, 0, alpha)
    draw.SimpleTextOutlined(nom, "Trebuchet24", 0, -26, Color(235, 235, 235, alpha),
        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, noir)
    draw.SimpleTextOutlined(FmtChan(canal) .. " MHz", "Trebuchet24", 0, 0, Color(210, 160, 50, alpha),
        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, noir)
    draw.SimpleTextOutlined(allume and "Appuie sur E" or "Hors service", "Trebuchet18", 0, 24,
        allume and Color(90, 200, 130, alpha) or Color(239, 95, 103, alpha),
        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, noir)
end

function ENT:Draw(flags)
    self:DrawModel(flags)
end

--[[ Le poste est dessiné aux deux passes (opaque et translucide), comme avant. L'étiquette ne l'est qu'à la
     passe translucide : avant, dessinée aux deux, elle sortait deux fois l'une sur l'autre (texte épaissi). ]]
function ENT:DrawTranslucent(flags)
    self:DrawModel(flags)
    if bit.band(flags or 0, PASSE_PROFONDEUR) ~= 0 then return end

    -- Chantier en cours : la barre de construction de gred_emp_tool s'affiche au
    -- meme endroit, et « Appuie sur E » mentirait (Use est neutralise).
    if not self:IsBuilt() then return end

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local distSqr = lp:GetPos():DistToSqr(self:GetPos())
    if distSqr > ETIQ_MAX * ETIQ_MAX then return end

    local alpha = 255 * math.Clamp(math.Remap(math.sqrt(distSqr), ETIQ_MAX, ETIQ_PLEINE, 0, 1), 0, 1)
    if alpha < 3 then return end

    local nom = (self.GetRadioName and self:GetRadioName()) or ""
    if nom == "" then nom = M.NOM_DEFAUT end
    local canal = (self.GetRadioChannel and self:GetRadioChannel()) or 1
    local allume = self.GetPowered and self:GetPowered() or false

    local ang = Angle(0, lp:EyeAngles().y - 90, 90)
    local pos = self:GetPos() + ETIQ_HAUTEUR

    local UI = M.UIv3()
    if UI then
        cam.Start3D2D(pos, ang, ETIQ_ECHELLE / UI.Scale)
            M.DessinerEtiquette(UI, nom, canal, allume, 0, 0, alpha)
        cam.End3D2D()
    else
        cam.Start3D2D(pos, ang, 0.1)
            EtiquetteSansLib(nom, canal, allume, alpha)
        cam.End3D2D()
    end
end

-- Combine tenu en main + cable ----------------------------------------------

local handsets = {}

local function RemoveHandset(ply)
    if IsValid(handsets[ply]) then handsets[ply]:Remove() end
    handsets[ply] = nil
end

local function GetHandPos(ply)
    if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then
        local ang = EyeAngles()
        local pos = EyePos() + ang:Forward() * 20 + ang:Right() * 9 - ang:Up() * 10
        return pos, ang
    end

    local bone = ply:LookupBone("ValveBiped.Bip01_R_Hand")
    if bone then
        local pos, ang = ply:GetBonePosition(bone)
        if pos and ang then
            return pos + ang:Forward() * 3 + ang:Right() * 2 - ang:Up() * 2, ang
        end
    end

    local ang = ply:EyeAngles()
    return ply:GetShootPos() + ang:Forward() * 16 + ang:Right() * 6 - ang:Up() * 8, ang
end

local function GetRadioCablePos(radio)
    return radio:LocalToWorld(Vector(6, -8, 18))
end

hook.Add("PostDrawTranslucentRenderables", "WW2FixedRadio_DrawHandsetAndCable", function()
    for _, ply in ipairs(player.GetAll()) do
        local radio = ply:GetNWEntity("WW2FixedRadioUsing")
        if not IsValid(ply) or not ply:Alive() or not IsValid(radio) or radio:GetClass() ~= "ww2_radio_fixe" then
            RemoveHandset(ply)
            continue
        end

        if ply:GetPos():DistToSqr(radio:GetPos()) > 280 * 280 then
            RemoveHandset(ply)
            continue
        end

        if not IsValid(handsets[ply]) then
            handsets[ply] = ClientsideModel(HANDSET_MODEL, RENDERGROUP_BOTH)
            if IsValid(handsets[ply]) then
                handsets[ply]:SetNoDraw(true)
            end
        end

        local mdl = handsets[ply]
        if not IsValid(mdl) then continue end

        local pos, ang = GetHandPos(ply)
        local drawAng = Angle(ang.p, ang.y, ang.r)
        drawAng:RotateAroundAxis(drawAng:Forward(), 90)
        drawAng:RotateAroundAxis(drawAng:Right(), 105)
        drawAng:RotateAroundAxis(drawAng:Up(), 10)

        mdl:SetModel(HANDSET_MODEL)
        mdl:SetModelScale(0.85, 0)
        mdl:SetPos(pos)
        mdl:SetAngles(drawAng)
        mdl:SetupBones()
        mdl:DrawModel()

        -- Cable unique : gris/noir, sans texture verte.
        render.SetColorMaterial()
        render.DrawBeam(GetRadioCablePos(radio), pos, 0.85, 0, 1, Color(18, 18, 16, 255))
    end
end)

hook.Add("EntityRemoved", "WW2FixedRadio_RemoveOneHandset", function(ent)
    if handsets[ent] then RemoveHandset(ent) end
end)

hook.Add("ShutDown", "WW2FixedRadio_RemoveHandsets", function()
    for _, ent in pairs(handsets) do
        if IsValid(ent) then ent:Remove() end
    end
end)

-- Cadre « Radio fixe » à l'écran ----------------------------------------------

-- LBDH : le son de prise de parole au combine est joue par lbdh_radio_bruit
-- (radio_ww2_sv), comme pour la portative et les vehicules.
hook.Remove("Think", "WW2FixedRadio_LocalRadioNoise")

--[[ Affiché tant qu'on tient le combiné, en haut à gauche : la fréquence du poste, « Émission » ou « Écoute »,
     et un petit oscillo qui s'anime quand on parle. Même place qu'avant, posée en fractions d'écran (repère
     2560x1440) pour ne pas glisser quand le joueur change l'échelle de la lib ; les tailles sont en UI.S. ]]
local function PlaceHUD()
    return math.Round(ScrW() * 30 / 2560), math.Round(ScrH() * 220 / 1440)
end

local ondeHUD = 0

function M.DessinerHUD(UI, canal, parle)
    local S, C = UI.S, UI.Colors
    local x, y = PlaceHUD()
    local w, h = S(236), S(76)
    local rayon, barre = S(10), S(5)

    -- boîte ; la barre d'accent est le bord gauche d'un fond d'accent que la surface recouvre.
    -- Le contour passe à la couleur d'accent pendant qu'on émet.
    UI.RoundRect(x, y, w, h, rayon, parle and C.Accent or C.Line)
    UI.RoundRect(x + 1, y + 1, barre + rayon * 2, h - 2, rayon - 1, C.Accent)
    UI.RoundRectEx(x + 1 + barre, y + 1, w - 2 - barre, h - 2, rayon - 1, C.Surface1, false, true, false, true)

    local gx = x + S(19)
    UI.TextMid("Radio fixe", UI.Font(13, 600), gx, y + S(20), C.Text3)
    -- largeur mesurée : « MHz » suit la fréquence sans trou ni chevauchement
    local lf = UI.TextMid(FmtChan(canal), UI.Font(24, 700), gx, y + S(49), C.Accent)
    UI.TextMid("MHz", UI.Font(13, 500), gx + lf + S(6), y + S(53), C.Text3)

    -- oscillo à droite, son état au-dessus
    local ox = x + S(142)
    local ow = w - S(142) - S(14)
    UI.TextMid(parle and "Émission" or "Écoute", UI.Font(13, 600), ox + math.floor(ow / 2), y + S(20),
        parle and C.Accent or C.Text3, TEXT_ALIGN_CENTER)
    M.Onde(ox, y + S(50), ow, parle and S(15) or S(3), ondeHUD, 0.18, false,
        UI.Alpha(C.Accent, parle and 255 or 110), math.max(1, S(2)))
    return x, y, w, h
end

-- Sans LimuleLib v3 : la fréquence et l'état sur deux lignes, police du jeu.
local function HUDSansLib(canal, parle)
    local x, y = PlaceHUD()
    draw.SimpleTextOutlined("Radio fixe", "Trebuchet18", x, y, color_white,
        TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, color_black)
    draw.SimpleTextOutlined(FmtChan(canal) .. " MHz", "Trebuchet24", x, y + 20, Color(210, 160, 50),
        TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, color_black)
    draw.SimpleTextOutlined(parle and "Émission" or "Écoute", "Trebuchet18", x, y + 46, color_white,
        TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, color_black)
end

local cvHUD = GetConVar("cl_drawhud")

hook.Add("HUDPaint", "WW2FixedRadio_HUDIndicator", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local radio = ply:GetNWEntity("WW2FixedRadioUsing")
    if not IsValid(radio) or radio:GetClass() ~= "ww2_radio_fixe" then return end
    -- cl_drawhud 0 : rien (le jeu n'appelle déjà plus HUDPaint ; garde pour un appel venu d'ailleurs)
    if cvHUD and not cvHUD:GetBool() then return end

    local parle = ply:IsSpeaking()
    local canal = radio.GetRadioChannel and radio:GetRadioChannel() or 1
    ondeHUD = ondeHUD + FrameTime() * (parle and 8 or 2)

    local UI = M.UIv3()
    if UI then M.DessinerHUD(UI, canal, parle) else HUDSansLib(canal, parle) end
end)

-- Fenêtre de réglage (LimuleLib v3) -------------------------------------------

include("cl_fenetre.lua")


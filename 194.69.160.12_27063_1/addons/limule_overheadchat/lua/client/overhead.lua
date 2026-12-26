-- oink.industries
-- lua source: addons/limule_overheadchat/lua/client/overhead.lua
--[[ limule_overheadchat — le texte d'un /me au-dessus de la tête de celui qui agit. CLIENT.

     Refait le 10/11 avec les primitives de LimuleLib v3 seulement : fond en UI.RoundRect, texte en UI.TextMid avec
     UI.Font, coupé en lignes par UI.Wrap, voile lu dans UI.Colors.Veil au moment de dessiner. Avant : une police
     Montserrat de 100 px créée ici, la coupe en lignes de l'ancienne lib (v2), draw.RoundedBox et couleurs en dur.

     L'apparence validée ne change pas : une bulle sombre et translucide aux coins ronds, le texte en blanc entre
     deux étoiles plus discrètes, 7 secondes puis un fondu d'une seconde, visible jusqu'à 800 unités.
     Le texte est posé sur le jeu, pas sur une surface du thème : blanc, et non UI.Colors.Text.

     Dessin dans le monde (cam.Start3D2D) : le moteur agrandit une police comme une image. Pour rester nette de
     près, la bulle est dessinée à échelle réduite avec une police agrandie : UI.Font(72), soit trois fois le 24,
     98 pixels de ligne en 1080p comme la police de 100 pixels d'avant (UI.Font(48) si le 72 dépassait la plus
     grande police que le jeu sait créer, en très haute définition avec l'échelle de la lib au maximum).
     Toutes les mesures de la bulle sont des fractions de la hauteur de ligne : elle garde la même taille dans le
     monde (3,5 unités par ligne, comme avant) quels que soient l'écran et l'échelle de la lib.

     Rien n'est dessiné quand le joueur a coupé son affichage (cl_drawhud 0).
     Sans la lib v3 : la même bulle en police du jeu, sans erreur. Plus aucun appel à l'ancienne lib. ]]

local activeMessages = {}
local messageDuration = 7
local fadeOutTime = 1

-- Limule.UI avec ce dont la bulle a besoin (couleurs lues dans UI.Colors au moment de dessiner).
local function UIv3()
    local L = Limule
    if not L or not L.Booted or L.BootError then return nil end
    local UI = L.UI
    if not (UI and UI.Colors and UI.Colors.Veil and UI.RoundRect and UI.Font and UI.TextMid and UI.TextW
        and UI.Wrap and UI.LineH and UI.Alpha) then
        return nil
    end
    return UI
end

--[[---------------------------------------------------------------------------
    Mise en page (une fois par message, refaite si l'échelle de la lib change)
-----------------------------------------------------------------------------]]

local HAUTEUR_LIGNE = 3.5       -- unités du monde par ligne de texte (police de 100 px à l'échelle 0,035 avant)
local POLICE_REPLI = "DermaLarge"
local UTF8 = "[%z\1-\127\194-\244][\128-\191]*"

-- Sans la lib seulement : coupe entre les mots, comme UI.Wrap.
local function CouperMots(texte, police, largeur)
    local lignes, ligne = {}, ""

    surface.SetFont(police)
    for mot in string.gmatch(texte, "%S+") do
        local essai = ligne == "" and mot or (ligne .. " " .. mot)
        if ligne ~= "" and surface.GetTextSize(essai) > largeur then
            lignes[#lignes + 1] = ligne
            ligne = mot
        else
            ligne = essai
        end
    end
    lignes[#lignes + 1] = ligne
    return lignes
end

local function Largeur(police, texte)
    surface.SetFont(police)
    return (surface.GetTextSize(texte))
end

--[[ Lignes qui tiennent dans `largeur`. UI.Wrap coupe entre les mots. Un mot plus large que la bulle (seul sur sa
     ligne) est coupé entre deux lettres ; son dernier morceau est remis en tête de ce qui reste, et la coupe entre
     les mots reprend de là : les mots suivants viennent compléter sa ligne. ]]
local function Couper(UI, texte, police, largeur)
    local sortie = {}
    local reste = texte

    -- Chaque tour pose au moins une ligne pleine ; la borne ne sert que de garde-fou.
    for _ = 1, 64 do
        local lignes = UI and UI.Wrap(reste, police, largeur) or CouperMots(reste, police, largeur)
        local trop

        for i, ligne in ipairs(lignes) do
            if Largeur(police, ligne) > largeur then trop = i break end
            sortie[#sortie + 1] = ligne
        end
        if not trop then reste = nil break end

        local bout, pose = "", false
        surface.SetFont(police)
        for c in string.gmatch(lignes[trop], UTF8) do
            if bout ~= "" and surface.GetTextSize(bout .. c) > largeur then
                sortie[#sortie + 1] = bout
                bout, pose = c, true
            else
                bout = bout .. c
            end
        end

        local suite = table.concat(lignes, " ", trop + 1)
        if not pose then
            -- une seule lettre plus large que la bulle : rien à couper, elle garde sa ligne
            sortie[#sortie + 1] = bout
            bout = ""
        end
        reste = (bout ~= "" and suite ~= "") and (bout .. " " .. suite) or (bout .. suite)
        if reste == "" then reste = nil break end
    end

    if reste then sortie[#sortie + 1] = reste end
    if #sortie == 0 then sortie[1] = "" end
    return sortie
end

-- Plus grande police que le jeu sait créer (hauteur en pixels).
local POLICE_MAX = 255

local function MiseEnPage(UI, texte)
    local police, hl
    if UI then
        local taille = 72
        if UI.FontPx and UI.FontPx(taille) > POLICE_MAX then taille = 48 end
        police = UI.Font(taille, 500)
        hl = UI.LineH(police)
    else
        police = POLICE_REPLI
        hl = draw.GetFontHeight(police)
    end

    -- Mêmes proportions qu'avant, en fractions de la hauteur de ligne.
    local lignes = Couper(UI, texte, police, math.Round(hl * 14))
    local wEtoile = Largeur(police, "*")
    local ecart = math.max(1, math.Round(hl * 0.04))
    local margeX, margeY = math.Round(hl * 0.64), math.Round(hl * 0.32)

    local n = #lignes
    local wMax = 0
    local page = { cle = UI and UI.Scale or 0, police = police, hl = hl, lignes = {} }

    for i, ligne in ipairs(lignes) do
        local w = Largeur(police, ligne)
        local total = w
        if i == 1 then total = total + wEtoile + ecart end
        if i == n then total = total + wEtoile + ecart end
        if total > wMax then wMax = total end
        page.lignes[i] = { texte = ligne, w = w, total = total }
    end

    page.w = wMax + margeX * 2
    page.h = n * hl + margeY * 2
    page.margeY = margeY
    page.wEtoile = wEtoile
    page.ecart = ecart
    page.rayon = math.Round(hl * 0.12)
    page.decalage = math.Round(hl * 0.4)   -- vide entre le bas de la bulle et le point d'accroche
    page.echelle = HAUTEUR_LIGNE / hl
    return page
end

local function AddMeMessage(ply, text)
    if not IsValid(ply) then return end

    if string.len(text) > 300 then
        text = string.sub(text, 1, 297) .. "..."
    end

    -- La mise en page est faite au premier dessin : aucune mesure de texte ensuite.
    activeMessages[ply] = {
        time = CurTime(),
        texte = text,
    }
end

net.Receive("Limule_OverheadMe", function()
    local ply = net.ReadEntity()
    local text = net.ReadString()

    if IsValid(ply) and text and text ~= "" then
        AddMeMessage(ply, text)
    end
end)

hook.Add("OnPlayerChat", "LimuleOverheadChat_Me", function(ply, text, teamChat, isDead)
    if not IsValid(ply) then return end

    local lowerText = string.lower(text)
    if string.StartWith(lowerText, "/me ") or string.StartWith(lowerText, ".me ") then
        AddMeMessage(ply, string.sub(text, 5))
    end
end)
local oldChatAddText = chat.AddText
function chat.AddText(...)
    local args = {...}

    local isMe = false
    local textToParse = ""
    local passedPly = nil

    for _, v in ipairs(args) do
        if type(v) == "string" then
            if not isMe and string.match(string.TrimLeft(v), "^%*%*%*") then
                isMe = true
            elseif isMe then
                textToParse = textToParse .. v
            end
        elseif type(v) == "Player" then
            passedPly = v
        end
    end

    if isMe and textToParse ~= "" then
        textToParse = string.Trim(textToParse)

        if IsValid(passedPly) then
            AddMeMessage(passedPly, textToParse)
        else
            local foundPly = nil
            local actionText = textToParse

            for _, p in ipairs(player.GetAll()) do
                local pName = p:Nick()
                local pNameAlt = p:Name()

                if string.StartWith(textToParse, pName) then
                    foundPly = p
                    actionText = string.sub(textToParse, string.len(pName) + 1)
                    break
                elseif string.StartWith(textToParse, pNameAlt) then
                    foundPly = p
                    actionText = string.sub(textToParse, string.len(pNameAlt) + 1)
                    break
                end
            end

            if IsValid(foundPly) then
                AddMeMessage(foundPly, string.Trim(actionText))
            end
        end
    end

    oldChatAddText(...)
end

--[[---------------------------------------------------------------------------
    Dessin
-----------------------------------------------------------------------------]]

local ETOILE = 0.78             -- les deux étoiles, plus discrètes que le texte
local FOND = 0.4                -- opacité de la bulle
local BLANC_REPLI = Color(255, 255, 255)

-- Texte à partir de x, centré à l'œil sur cy, en blanc à l'opacité `alpha` (0 à 255).
local function Ecrire(UI, txt, police, x, cy, alpha)
    if UI then
        UI.TextMid(txt, police, x, cy, UI.Alpha(color_white, alpha))
    else
        BLANC_REPLI.a = alpha
        draw.SimpleText(txt, police, x, cy, BLANC_REPLI, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
end

-- La bulle, posée au-dessus du point (0, 0) et centrée sur lui.
local function Dessiner(UI, page, alpha)
    local w, h = page.w, page.h
    local x = math.Round(-w / 2)
    local y = -h - page.decalage

    if UI then
        UI.RoundRect(x, y, w, h, page.rayon, UI.Alpha(UI.Colors.Veil, alpha * FOND))
    else
        -- sans la lib : la même bulle, à coins droits
        surface.SetDrawColor(0, 0, 0, alpha * FOND)
        surface.DrawRect(x, y, w, h)
    end

    local police, lignes = page.police, page.lignes
    local n = #lignes
    for i = 1, n do
        local ligne = lignes[i]
        local dx = math.Round(-ligne.total / 2)
        local cy = y + page.margeY + (i - 0.5) * page.hl

        if i == 1 then
            Ecrire(UI, "*", police, dx, cy, alpha * ETOILE)
            dx = dx + page.wEtoile + page.ecart
        end

        Ecrire(UI, ligne.texte, police, dx, cy, alpha)

        if i == n then
            Ecrire(UI, "*", police, dx + ligne.w + page.ecart, cy, alpha * ETOILE)
        end
    end
end

local offsetZ = Vector(0, 0, 80)
local cvHud = GetConVar("cl_drawhud")
-- Passes de profondeur (lampe torche, SSAO) : le joueur oui, la bulle non.
local PASSE_PROFONDEUR = bit.bor(STUDIO_SHADOWDEPTHTEXTURE or 0, STUDIO_SSAODEPTHTEXTURE or 0)

hook.Add("PostPlayerDraw", "LimuleOverheadChat_Draw", function(ply, flags)
    if not IsValid(ply) or not ply:Alive() or ply:IsDormant() then return end

    local msg = activeMessages[ply]
    if not msg then return end

    local elapsed = CurTime() - msg.time
    if elapsed > messageDuration then
        activeMessages[ply] = nil
        return
    end

    if bit.band(flags or 0, PASSE_PROFONDEUR) ~= 0 then return end
    cvHud = cvHud or GetConVar("cl_drawhud")
    if cvHud and not cvHud:GetBool() then return end

    local pos = ply:GetPos() + offsetZ

    -- Cache de l'ID d'attachment pour éviter LookupAttachment à chaque frame
    local attachId = ply.Limule_EyesAttachmentID
    if attachId == nil then
        attachId = ply:LookupAttachment("eyes") or -1
        ply.Limule_EyesAttachmentID = attachId
    end

    if attachId > 0 then
        local attach = ply:GetAttachment(attachId)
        if attach then
            pos = attach.Pos + Vector(0, 0, 16)
        end
    end

    -- Utilisation de la distance au carré (DistToSqr) beaucoup plus rapide que Distance
    local distSqr = LocalPlayer():GetPos():DistToSqr(pos)
    if distSqr > 800 * 800 then return end

    local alpha = 255
    if elapsed > (messageDuration - fadeOutTime) then
        alpha = math.Clamp(255 * (1 - (elapsed - (messageDuration - fadeOutTime)) / fadeOutTime), 0, 255)
    end

    local ang = LocalPlayer():EyeAngles()
    ang.p = 0
    ang.r = 0
    ang:RotateAroundAxis(ang:Up(), -90)
    ang:RotateAroundAxis(ang:Forward(), 90)

    -- Mise en page gardée avec le message ; refaite si la lib arrive ou change d'échelle entre-temps.
    local UI = UIv3()
    local page = msg.page
    if not page or page.cle ~= (UI and UI.Scale or 0) then
        page = MiseEnPage(UI, msg.texte)
        msg.page = page
    end

    cam.Start3D2D(pos, ang, page.echelle)
        Dessiner(UI, page, alpha)
    cam.End3D2D()
end)


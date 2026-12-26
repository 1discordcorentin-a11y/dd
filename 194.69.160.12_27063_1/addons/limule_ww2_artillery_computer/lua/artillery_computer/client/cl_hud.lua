-- oink.industries
-- lua source: addons/limule_ww2_artillery_computer/lua/artillery_computer/client/cl_hud.lua
--[[ Calculateur d'Artillerie — rappel de la solution calibrée.

     Une fois la console refermée, le servant garde sous les yeux ce sur quoi
     sa pièce est calée : un cartouche discret en haut de l'écran (azimut,
     distance, élévation) et un marqueur au sol sur le point d'impact, avec la
     gerbe de dispersion attendue. Le serveur confirme ou refuse chaque
     désignation (artillery_computer_target) ; en attendant sa réponse, la
     solution est affichée « transmise ». Tout s'efface quand le servant quitte
     la pièce, meurt, efface la désignation ou change de pièce.

     Refait le 10/11 avec les primitives de LimuleLib v3 seulement, dans les mêmes hooks : cartouche en
     UI.RoundRect, textes en UI.TextMid avec UI.Font(13) et (14), couleurs lues dans UI.Colors au dessin, tailles
     en UI.S ; plus de capitales espacées. Le refus du serveur est une notification de la lib. Le cartouche et
     le marqueur respectent cl_drawhud 0. Sans la lib v3 : une ligne de texte du jeu pour le cartouche, teintes
     fixes pour le marqueur, le chat pour le refus.
     Le marqueur au sol (disque, cercle, réticule dans le monde) garde les tracés de la carte (K.Disc, K.Circle,
     K.Crosshair), à l'échelle 1 : il n'a pas de texte. ]]

ArtilleryComputer = ArtilleryComputer or {}

local B = ArtilleryComputer.Ballistics
local K = ArtilleryComputer.UI
local Tr = ArtilleryComputer.Tr

ArtilleryComputer.Active = nil

local cvHUD = GetConVar("cl_drawhud")
local function HUDCoupe() return cvHUD ~= nil and not cvHUD:GetBool() end

local function currentGun()
    local ply = LocalPlayer()
    if not IsValid(ply) then return nil end
    return ply.Gred_Emp_Ent
end

-- `pending` : envoyée par la console, pas encore confirmée par le serveur.
-- `fromConsole` : la solution vient de notre console (et non de la vue jumelles
-- Gredwitch, qui désigne aussi des points) — seule celle-là a droit au cartouche.
function ArtilleryComputer.SetActive(gun, pos, pending, fromConsole)
    if not IsValid(gun) or not pos then
        ArtilleryComputer.Active = nil
        return
    end

    local gunPos = gun:GetPos()
    local distUnits = B.Distance2D(gunPos, pos)
    ArtilleryComputer.Active = {
        gun         = gun,
        pos         = pos,
        pending     = pending and true or false,
        fromConsole = fromConsole and true or false,
        distUnits = distUnits,
        dist      = B.ToMeters(distUnits),
        azimuth   = B.GetAzimuth(gunPos, pos),
        elevation = B.RangeToElevation(distUnits, B.GetMaxRange(gun)),
        spread    = B.GetSpread(gun, distUnits),
        since     = CurTime(),
    }
end

-- `Confirmed` : dernière solution acceptée par le serveur, celle sur laquelle la
-- pièce est réellement calée. Un refus y ramène le rappel (constaté en jeu le
-- 18/09 : après un refus, le rappel disparaissait alors que la pièce restait
-- calée sur la solution précédente).
function ArtilleryComputer.ClearActive()
    ArtilleryComputer.Active = nil
    ArtilleryComputer.Confirmed = nil
end

-- La solution active de la pièce que le joueur sert, ou rien.
local function activeSolution()
    local a = ArtilleryComputer.Active
    if not a then return nil end

    local gun = currentGun()
    if not IsValid(gun) or not IsValid(a.gun) or a.gun ~= gun then
        ArtilleryComputer.ClearActive()
        return nil
    end
    return a, gun
end

-- Réponse du serveur -----------------------------------------------------------

local lastRefusal, lastRefusalTime = nil, 0

if net and net.Receive then
    net.Receive("artillery_computer_target", function()
        local ok = net.ReadBool()
        if ok then
            local pos = net.ReadVector()
            local gun = currentGun()
            if IsValid(gun) then
                -- Confirmation de ce que la console vient d'envoyer, ou point
                -- désigné autrement (vue jumelles) : marqueur seul dans ce cas.
                local prev = ArtilleryComputer.Active
                local confirms = prev and prev.fromConsole and IsValid(prev.gun) and prev.gun == gun
                    and prev.pos:DistToSqr(pos) < 4
                ArtilleryComputer.SetActive(gun, pos, false, confirms)
                ArtilleryComputer.Confirmed = ArtilleryComputer.Active
            end
            return
        end

        local code = net.ReadString()
        if code == "" then
            -- Désignation effacée côté serveur (Effacer, sortie de la pièce, mort).
            ArtilleryComputer.ClearActive()
        else
            -- Refus : la pièce garde sa solution précédente, le rappel aussi.
            local c = ArtilleryComputer.Confirmed
            ArtilleryComputer.Active = (c and IsValid(c.gun) and c.gun == currentGun()) and c or nil
        end

        -- Un refus répété (vue jumelles Gredwitch qui balaie le terrain) ne
        -- doit pas inonder l'écran : une notification par motif et par 3 s.
        if code ~= "" and ArtilleryComputer.Notify
            and (code ~= lastRefusal or CurTime() - lastRefusalTime > 3) then
            lastRefusal, lastRefusalTime = code, CurTime()
            local text = ArtilleryComputer.StatusText and ArtilleryComputer.StatusText[code]
            ArtilleryComputer.Notify("Solution refusée par le serveur : " .. (text or code), "error", 4,
                "artillerie_refus")
        end
    end)
end

-- Cartouche à l'écran ----------------------------------------------------------

-- Texte posé sur le jeu, sans fond : centré à l'œil sur cy, avec son ombre portée.
local function TexteOmbre(V, txt, police, x, cy, col, ax)
    local d = math.max(1, V.S(1))
    V.TextMid(txt, police, x + d, cy + d, V.Alpha(color_black, 190), ax)
    V.TextMid(txt, police, x, cy, col, ax)
end

hook.Add("HUDPaint", "ArtilleryComputer.HUD", function()
    local cfg = ArtilleryComputer.Config and ArtilleryComputer.Config.UI
    if cfg and cfg.ShowHUD == false then return end
    if HUDCoupe() then return end

    local a, gun = activeSolution()
    if not a or not a.fromConsole then return end
    if IsValid(ArtilleryComputer.Frame) then return end -- la console affiche déjà tout

    local baseYaw, _, _, is360 = B.GetTraverse(gun)
    local aziText = is360 and (K.FormatAzimuth(a.azimuth) .. "°")
        or K.FormatRelative(math.NormalizeAngle(a.azimuth - baseYaw))

    local title = a.pending and "Solution transmise" or "Solution calibrée"
    local line = string.format("%s    ·    %d m    ·    %.1f°", aziText, math.Round(a.dist), a.elevation)

    local V = K.V3()
    if not V then
        -- Sans LimuleLib v3 : le rappel sur une ligne, police du jeu.
        draw.SimpleTextOutlined(Tr(title) .. "  " .. line, "Trebuchet24", ScrW() / 2, 40, color_white,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
        return
    end

    local S, C = V.S, V.Colors
    local fTitre, fLigne = V.Font(13, 700), V.Font(14, 600)
    local ton = a.pending and C.Warn or C.Accent

    local w = math.max(V.TextW(line, fLigne), V.TextW(title, fTitre)) + S(34)
    local h = S(50)
    local x, y = math.floor((ScrW() - w) / 2), S(28)

    V.RoundRect(x, y, w, h, S(8), C.Line)
    V.RoundRect(x + 1, y + 1, w - 2, h - 2, S(8) - 1, C.Surface1)
    V.RoundRect(x + S(8), y + S(9), S(3), h - S(18), S(2), ton) -- filet d'accent, à gauche
    V.TextMid(title, fTitre, x + S(20), y + S(16), ton)
    V.TextMid(line, fLigne, x + S(20), y + S(35), C.Text)

    -- Étiquette au-dessus du point d'impact, quand il est à l'écran (blanc : le texte est sur le jeu).
    if a.pos.ToScreen then
        local scr = a.pos:ToScreen()
        if scr and scr.visible then
            TexteOmbre(V, math.Round(a.dist) .. " m", V.Font(14, 700), scr.x, scr.y - S(22), color_white,
                TEXT_ALIGN_CENTER)
        end
    end
end)

-- Marqueur au sol ---------------------------------------------------------------

hook.Add("PostDrawTranslucentRenderables", "ArtilleryComputer.Marker", function(_, drawingSkybox)
    if drawingSkybox then return end
    if not cam or not cam.Start3D2D then return end

    local cfg = ArtilleryComputer.Config and ArtilleryComputer.Config.UI
    if cfg and cfg.ShowMarker == false then return end
    if HUDCoupe() then return end

    local a = activeSolution()
    if not a then return end

    K.Sync() -- couleurs de la lib v3 lues à cette image (teintes fixes sans elle)
    local C = K.Colors

    -- Le disque matérialise la gerbe de dispersion : ce qui tombera, tombera là.
    local radius = math.max(a.spread or 0, 48)
    local edge = a.pending and C.Warn or C.Impact

    cam.Start3D2D(a.pos + Vector(0, 0, 3), Angle(0, 0, 0), 1)
        K.Disc(0, 0, radius, radius, C.Spread)
        K.Circle(0, 0, radius, radius, edge, 3)
        K.Crosshair(0, 0, math.max(radius * 0.35, 24), edge, 3)
    cam.End3D2D()
end)


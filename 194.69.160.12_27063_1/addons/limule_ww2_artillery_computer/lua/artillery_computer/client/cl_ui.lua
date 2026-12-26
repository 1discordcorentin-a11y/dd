-- oink.industries
-- lua source: addons/limule_ww2_artillery_computer/lua/artillery_computer/client/cl_ui.lua
--[[ Calculateur d'Artillerie — console de conduite de tir.

     Refaite le 10/11 avec les composants de LimuleLib v3 seulement (sa demande : « il faut les refaire avec la
     lib v3, pas simplement les convertir ») :
       · fenêtre : EditablePanel plein écran, voile du thème, boîte centrée en UI.RoundRect, en-tête (icône dans
         un rond, titre, aide), croix LimuleUIIconButton ; plus de cadre de l'ancienne lib ;
       · boutons LimuleUIButton (Calibrer le canon, Effacer, Recentrer, zoom), interrupteur LimuleUIToggle (vue
         aérienne), table de tir dans un LimuleUIScroll, champs LimuleUIEntry (instruments), curseur de distance
         facultatif en LimuleUISlider ;
       · cartes, tuiles, bandeau d'état et textes dessinés par UI.RoundRect, UI.DrawIcon, UI.TextMid et
         UI.TextMidFit ; couleurs lues dans UI.Colors au dessin, tailles en UI.S, polices UI.Font aux tailles
         sûres (13, 14, 20, 24), sans capitales ;
       · retours d'action par Limule.Notify.Show (ArtilleryComputer.Notify), sons par UI.Sound ;
       · Échap ferme la console par le hook OnPauseMenuShow (posé à l'ouverture, retiré à la fermeture).
     Sans la lib v3, la commande répond dans le chat.

     Même disposition qu'avant (1000×760 en 1080p, mise à l'échelle par la lib) :
       · colonne gauche : la pièce, la relecture azimut / distance / élévation, le pointage (barre de traverse,
         jauge d'élévation), la table de tir, et les actions fixes en bas (Calibrer le canon, Effacer)
       · colonne droite : la carte tactique, passive, avec ses outils
       · on règle une ÉLÉVATION (ou une ligne de la table), la console rend la DISTANCE ; la carte suit

     Toute la balistique vit dans sh_ballistics.lua. ]]

ArtilleryComputer = ArtilleryComputer or {}

local B = ArtilleryComputer.Ballistics
local K = ArtilleryComputer.UI          -- kit de l'addon : K.V3(), K.Sync(), primitives de la carte
local Tr = ArtilleryComputer.Tr
local Notify = ArtilleryComputer.Notify

-- Helpers --------------------------------------------------------------------

local function GetGun()
    local ply = LocalPlayer()
    if not IsValid(ply) then return nil end
    return ply.Gred_Emp_Ent
end

-- Motif d'un refus : texte, couleur du thème (nom dans UI.Colors).
local STATUS = {
    OK        = { "",                    "Ok"   },
    TRAVERSE  = { "Hors secteur de tir", "Bad"  },
    RANGE     = { "Hors de portée",      "Bad"  },
    TOO_CLOSE = { "Cible trop proche",   "Warn" },
    NO_GUN    = { "Canon indisponible",  "Bad"  },
}

-- Libellés partagés avec le rappel à l'écran (réponses du serveur).
ArtilleryComputer.StatusText = {}
for code, def in pairs(STATUS) do ArtilleryComputer.StatusText[code] = def[1] end

-- Famille de la pièce : la config la donne en capitales (elle sert aussi ailleurs), l'étiquette l'écrit en
-- casse normale. Une famille inconnue est affichée telle quelle.
local FAMILLES = {
    ["CANON"] = "Canon", ["MORTIER"] = "Mortier", ["OBUSIER"] = "Obusier", ["LANCE-ROQUETTES"] = "Lance-roquettes",
}

local AIDE = "Règle la direction et l'élévation, puis calibre la pièce"

-- Munition -------------------------------------------------------------------

local SHELL_NAMES = {
    HE = "Explosif", APHE = "Perforant-explosif", AP = "Perforant", APCR = "Perforant (APCR)",
    HEAT = "Charge creuse", Smoke = "Fumigène", ["Time-fused"] = "Fusant", Rocket = "Roquette",
}

-- Obus en cours, coups restants, rechargement et délai d'impact : tout vient des variables réseau du pack
-- Gredwitch et de sa cvar répliquée. Chaque morceau est traduit avant l'assemblage (version anglaise).
function ArtilleryComputer.AmmoText(gun)
    if not IsValid(gun) then return "", false end
    local parts, reloading = {}, false

    local types = istable(gun.AmmunitionTypes) and gun.AmmunitionTypes or nil
    local idx = type(gun.GetAmmoType) == "function" and gun:GetAmmoType() or nil
    local shell = types and idx and types[idx]
    if istable(shell) then
        parts[#parts + 1] = Tr(shell.ShellType and (SHELL_NAMES[shell.ShellType] or shell.ShellType) or "Obus")
    end

    local empty = false
    if type(gun.GetAmmo) == "function" then
        local n = tonumber(gun:GetAmmo())
        if n and n < 0 then parts[#parts + 1] = Tr("coups illimités")
        elseif n == 0 then empty = true
        elseif n then parts[#parts + 1] = Tr(string.format(n > 1 and "%d coups" or "%d coup", n)) end
    end

    -- En rechargement ou à vide, l'état prime sur le délai d'impact (place comptée).
    if type(gun.GetIsReloading) == "function" and gun:GetIsReloading() then
        reloading = true
        parts[#parts + 1] = Tr("rechargement…")
    elseif empty then
        reloading = true -- même couleur d'alerte
        parts[#parts + 1] = Tr("à recharger")
    else
        local cv = GetConVar and GetConVar("gred_sv_shell_arrival_time")
        if cv then parts[#parts + 1] = Tr(string.format("impact %d s", math.Round(cv:GetFloat()))) end
    end

    return table.concat(parts, " · "), reloading
end

-- Réseau ---------------------------------------------------------------------

-- Cadence d'envoi : un message du même nom n'est pas renvoyé avant `delai` secondes.
local dernierEnvoi = {}
local function NetStart(nom, delai)
    local now = CurTime()
    if dernierEnvoi[nom] and now < dernierEnvoi[nom] + delai then return false end
    dernierEnvoi[nom] = now
    net.Start(nom)
    return true
end

-- Les notifications jouent le son de leur genre (réussite, avertissement, erreur) : pas d'autre son ici.
local function SendTarget(gun, pos, canFire, statusText)
    if not canFire then
        Notify("Tir refusé : " .. (statusText or "solution invalide"), "error", 3)
        return false
    end

    if not NetStart("gred_net_sendeyetrace", 1.0) then
        Notify("Calculateur en cours de recalage, patientez…", "warn", 2)
        return false
    end

    net.WriteVector(pos)
    net.SendToServer()

    -- Rappel immédiat à l'écran ; le serveur confirme (ou refuse) juste après.
    if ArtilleryComputer.SetActive then ArtilleryComputer.SetActive(gun, pos, true, true) end

    Notify("Canon calibré sur la solution", "success", 3)
    return true
end

local function ClearTarget()
    -- Même traitement que la transmission : un refus de cadence doit se voir,
    -- sinon le bouton paraît avoir effacé la désignation sans rien envoyer.
    if not NetStart("gred_net_removeeyetrace", 0.5) then
        Notify("Calculateur en cours de recalage, patientez…", "warn", 2)
        return false
    end

    net.SendToServer()
    if ArtilleryComputer.ClearActive then ArtilleryComputer.ClearActive() end

    Notify("Désignation effacée", "warn", 3)
    return true
end

-- Échap -----------------------------------------------------------------------

--[[ Le menu du jeu ne s'ouvre pas, la console se ferme (comme les fenêtres de la lib, sans clignotement). Si une
     fenêtre de la lib est ouverte par-dessus, c'est elle qui se ferme d'abord : son hook s'en charge. Pendant le
     fondu de fermeture, Échap reste retenu. Posé à l'ouverture de la console, retiré quand elle disparaît. ]]
local function Echap()
    local fr = ArtilleryComputer.Frame
    if not IsValid(fr) then return end
    local V = Limule and Limule.UI
    if V and IsValid(V.Dialog) then return end
    if fr.Fermer then fr.Fermer() end
    return false
end

-- Console --------------------------------------------------------------------

local COL_PREFIXE, COL_TEXTE = Color(210, 160, 50), Color(230, 230, 230)

-- `silencieux` : sans le son d'ouverture (console refaite après un changement d'échelle).
function ArtilleryComputer.Open(silencieux)
    -- Bascule : une seconde pression referme la console.
    local ancienne = ArtilleryComputer.Frame
    if IsValid(ancienne) then
        if ancienne.Fermer then ancienne.Fermer() else ancienne:Remove() end
        return
    end

    local UI = K.V3()
    if not UI then
        chat.AddText(COL_PREFIXE, "[Artillerie] ", COL_TEXTE, "Le calculateur demande LimuleLib v3.")
        return
    end

    local gun = GetGun()
    if not IsValid(gun) then
        Notify("Vous devez être servant d'une pièce Gredwitch.", "warn", 4)
        return
    end

    if not B.IsSupported(gun) then
        Notify("Cette pièce tire tendu : pas de calcul de tir indirect.", "warn", 4)
        return
    end

    if not gun.MinRotation or not gun.MaxRotation then
        gun.MinRotation = Angle(-180, -180, -180)
        gun.MaxRotation = Angle(180, 180, 180)
    end

    K.Sync()
    local S = UI.S

    -- État de la solution -----------------------------------------------------

    local baseYaw, minYaw, maxYaw, is360 = B.GetTraverse(gun)
    local maxRange = B.GetMaxRange(gun)
    local minRange = B.GetMinRange(maxRange)

    local maxMeters = B.FloorMeters(maxRange)
    local minMeters = math.max(5, math.ceil(B.ToMeters(minRange)))

    -- Un curseur dont min == max diviserait par zéro dans son dessin.
    if minMeters >= maxMeters then minMeters = math.max(1, maxMeters - 1) end
    if maxMeters <= minMeters then maxMeters = minMeters + 1 end

    local E = {
        Gun       = gun,
        GunPos    = gun:GetPos(),
        AziSlider = 0,
        AziWorld  = 0,
        DistM     = 0,
        Elevation = B.MinElevation,
        TargetPos = gun:GetPos(),
        Valid     = false,
        Code      = "NO_GUN",
        Text      = "",
        Ton       = "Bad",   -- couleur du bandeau d'état (nom dans UI.Colors)
        Info      = "",      -- ligne « Solution prête · dispersion »
        Ammo      = "",      -- ligne de munition, relue quatre fois par seconde
        Syncing   = false,
        -- tuiles de relecture : intitulé, valeur, couleur (nom dans UI.Colors)
        Tuiles    = {
            { label = is360 and "Azimut" or "Azimut rel.", value = "—", col = "Text" },
            { label = "Distance", value = "—", col = "Text" },
            { label = "Élévation", value = "—", col = "Text" },
        },
    }

    local gunName  = B.GetGunName(gun)
    local gunLabel = B.GetGunLabel(gun)
    local cfgUI = ArtilleryComputer.Config.UI or {}

    -- Géométrie (pixels écran) ------------------------------------------------
    -- Boîte centrée ; sous l'en-tête, deux colonnes : la fiche (quatre cartes et les actions) et la carte.

    local pad, ecart, ip = S(16), S(12), S(12)
    local W = math.min(S(1000), ScrW() - S(40))
    local H = math.min(S(760), ScrH() - S(40))
    local bx, by = math.floor((ScrW() - W) / 2), math.floor((ScrH() - H) / 2)

    local G = { bx = bx, by = by, W = W, H = H, pad = pad, ip = ip }
    G.hautY = by + S(62)
    G.corpsH = by + H - pad - G.hautY
    G.gx = bx + pad
    G.gw = math.min(S(340), math.floor((W - 2 * pad - ecart) * 0.5))
    G.dx = G.gx + G.gw + ecart
    G.dw = bx + W - pad - G.dx
    G.y1, G.h1 = G.hautY, S(80)                  -- carte : la pièce
    G.y2, G.h2 = G.y1 + G.h1 + S(8), S(92)       -- carte : la solution
    G.y3 = G.y2 + G.h2 + S(8)                    -- carte : le pointage (hauteur selon les instruments)
    G.actH = S(38)
    G.actY = by + H - pad - G.actH

    -- Fenêtre -----------------------------------------------------------------
    -- Plein écran : le voile couvre le jeu, la boîte est centrée dedans.

    local fr = vgui.Create("EditablePanel")
    ArtilleryComputer.Frame = fr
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
    fr.Close = Fermer -- ancien nom (la console était un DFrame), gardé pour qui l'appelle encore

    hook.Add("OnPauseMenuShow", "ArtilleryComputer.Echap", Echap)
    fr.OnRemove = function()
        if ArtilleryComputer.Frame ~= fr then return end -- une autre console a déjà pris la place
        ArtilleryComputer.Frame = nil
        hook.Remove("OnPauseMenuShow", "ArtilleryComputer.Echap")
    end

    local croix = vgui.Create("LimuleUIIconButton", fr)
    croix:SetIcon("x", 16)
    croix:SetPos(bx + W - pad - croix:GetWide(), by + S(17))
    croix.DoClick = Fermer

    -- Colonne droite : carte ---------------------------------------------------

    local map = vgui.Create("ArtilleryMapPanel", fr)
    map:SetPos(G.dx + ip, G.hautY + S(48))
    map:SetSize(G.dw - 2 * ip, G.corpsH - S(48) - ip)

    -- Calibrage : carte de la map si elle existe, sinon grille tactique locale.
    local mapCfg = ArtilleryComputer.Config.Maps and ArtilleryComputer.Config.Maps[string.lower(game.GetMap())]
    local gridMode = true

    if mapCfg then
        local mat = Material(mapCfg.Material)
        if mat and not mat:IsError() then
            map:SetMapMaterial(mapCfg.Material)
            map:SetWorldBounds(mapCfg.WorldMin, mapCfg.WorldMax)
            map:SetUVBounds(mapCfg.UV[1], mapCfg.UV[2], mapCfg.UV[3], mapCfg.UV[4])
            gridMode = false
        end
    end

    if gridMode then
        -- Repère local : trois fois la portée du canon autour de la pièce.
        local span = maxRange * 3
        local gp = E.GunPos
        map:SetWorldBounds(Vector(gp.x - span, gp.y - span, 0), Vector(gp.x + span, gp.y + span, 0))
        map:SetUVBounds(0, 0, 1, 1)
    end

    map:SetGridMode(gridMode)
    map:SetupGun(E.GunPos, maxRange, baseYaw, minYaw, maxYaw, is360)

    -- Outils de la carte, de droite à gauche : zoom, recentrer, vue aérienne.
    -- ZoomBy sans ancre = zoom sur le centre du panneau (le curseur est dans la barre d'outils, hors de la carte).
    local outH = S(28)
    local outY = G.hautY + S(10)

    local function Outil(icone, libelle, clic)
        local b = vgui.Create("LimuleUIButton", fr)
        b:SetVariant("secondary")
        if icone then b:SetIcon(icone) end
        b:SetLabel(libelle or "")
        b:SetTall(outH)
        if not libelle then b:SetWide(outH) end
        b.DoClick = clic
        return b
    end

    local zoomPlus = Outil("plus", nil, function() map:ZoomBy(1) end)
    zoomPlus:SetPos(G.dx + G.dw - ip - outH, outY)
    local zoomMoins = Outil("minus", nil, function() map:ZoomBy(-1) end)
    zoomMoins:SetPos(G.dx + G.dw - ip - outH * 2 - S(4), outY)
    local recentrer = Outil(nil, "Recentrer", function() map:FitToGun() end)
    local outilsX = G.dx + G.dw - ip - outH * 2 - S(4) - S(8) - recentrer:GetWide()
    recentrer:SetPos(outilsX, outY)

    -- Vue aérienne de la map sous la grille (préférence gardée par convar).
    local Aerial = ArtilleryComputer.Aerial
    if Aerial and cfgUI.Aerial ~= false then
        map:SetAerial(Aerial.Enabled())
        local bascule = vgui.Create("LimuleUIToggle", fr)
        bascule:SetValue(map.AerialOn, true)
        outilsX = outilsX - S(12) - bascule:GetWide()
        bascule:SetPos(outilsX, outY + math.floor((outH - bascule:GetTall()) / 2))
        bascule.OnChange = function(_, on)
            map:SetAerial(on)
            Aerial.SetEnabled(on)
        end
        G.aerienneX = outilsX - S(8) -- bord droit du libellé « Vue aérienne », dessiné par la fenêtre
        outilsX = G.aerienneX - UI.TextW("Vue aérienne", UI.Font(13, 500))
    end
    G.titreCarteW = outilsX - S(12) - (G.dx + ip)

    -- Les cibles désignées par les radios (lbdh_radio_appui) sont seulement
    -- entourées sur la carte : le servant pointe lui-même, sans report automatique.

    -- Colonne gauche : le pointage ---------------------------------------------

    -- Le curseur de distance est facultatif (Config.UI.DistanceSlider) : distance et élévation sont la même
    -- grandeur, l'élévation et la table suffisent à la régler. La distance reste lue dans les tuiles.
    local showDistance = cfgUI.DistanceSlider == true
    local instX, instW = G.gx + ip, G.gw - 2 * ip
    local y = G.y3 + S(36)

    -- Barre de traverse : bornée aux butées de la pièce, ou 0–360 pour une pièce panoramique (azimut absolu).
    local sliderAzi
    if is360 then
        sliderAzi = K.CreateTraverseBar(fr, 0, 360, "Azimut (°)", true)
    else
        sliderAzi = K.CreateTraverseBar(fr, math.floor(gun.MinRotation.y), math.ceil(gun.MaxRotation.y),
            "Traverse (°)", false)
    end
    sliderAzi:SetPos(instX, y)
    sliderAzi:SetWide(instW)
    y = y + sliderAzi:GetTall() + S(8)

    local sliderDist
    if showDistance then
        G.distanceY = y + S(10) -- intitulé « Distance (m) », dessiné par la fenêtre
        sliderDist = vgui.Create("LimuleUISlider", fr)
        sliderDist:SetMinMax(minMeters, maxMeters)
        sliderDist:SetDecimals(0)
        sliderDist:SetFormat(function(v) return math.Round(v) .. " m" end)
        sliderDist:SetPos(instX, y + S(20))
        sliderDist:SetSize(instW, S(30))
        y = y + S(50) + S(8)
    end

    local sliderElev = K.CreateElevationDial(fr, B.MinElevation, B.MaxElevation, "Élévation (°)")
    sliderElev:SetDecimals(1)
    sliderElev:SetPos(instX, y)
    sliderElev:SetWide(instW)
    y = y + sliderElev:GetTall()

    G.h3 = y + S(10) - G.y3
    G.y4 = G.y3 + G.h3 + S(8)                               -- carte : la table de tir, qui prend le reste
    G.h4 = math.max(G.actY - S(10) - G.y4, S(70))

    local liste = vgui.Create("LimuleUIScroll", fr)
    liste:SetPos(G.gx + S(8), G.y4 + S(36))
    liste:SetSize(G.gw - S(16), G.h4 - S(36) - S(8))

    -- Moteur de solution ------------------------------------------------------

    local function Vivante() return IsValid(fr) and not fr.ferme end

    local function Refresh()
        E.TargetPos = B.ProjectTarget(E.GunPos, E.AziWorld, B.ToUnits(E.DistM))

        local ok, code = B.Evaluate(E.Gun, E.TargetPos)
        if ok and E.DistM < minMeters - 0.5 then
            ok, code = false, "TOO_CLOSE"
        end

        local etat = STATUS[code]
        E.Valid = ok
        E.Code  = code
        E.Text  = (etat and etat[1]) or "Solution invalide"
        E.Ton   = (etat and etat[2]) or "Bad"
        local spread = B.GetSpread(E.Gun, B.ToUnits(E.DistM))
        -- morceaux traduits avant l'assemblage (version anglaise)
        E.Info = Tr("Solution prête   ") .. "·" .. Tr(string.format("   dispersion ≈ %.1f m", B.ToMeters(spread)))

        local t = E.Tuiles
        t[1].value = is360 and (K.FormatAzimuth(E.AziWorld) .. "°") or K.FormatRelative(E.AziSlider)
        t[2].value, t[2].col = tostring(math.Round(E.DistM)) .. " m", ok and "Text" or E.Ton
        t[3].value, t[3].col = string.format("%.1f°", E.Elevation), ok and "Text" or E.Ton
        sliderElev.Hint = Tr(string.format("portée %d m", math.Round(E.DistM)))

        map.Solution = {
            azimuth   = E.AziWorld,
            distUnits = B.ToUnits(E.DistM),
            elevation = E.Elevation,
            spread    = spread,
            valid     = ok,
        }
    end

    -- Les réglages se rappellent l'un l'autre : Syncing coupe la boucle.
    local function ApplyDistance(meters, fromSlider)
        E.DistM = math.Clamp(meters, minMeters, maxMeters)
        E.Elevation = B.RangeToElevation(B.ToUnits(E.DistM), maxRange)

        E.Syncing = true
        if sliderDist and not fromSlider then sliderDist:SetValue(math.Round(E.DistM)) end
        sliderElev:SetValue(math.Round(E.Elevation, 1))
        E.Syncing = false

        Refresh()
    end

    local function ApplyElevation(elev, fromSlider)
        E.Elevation = math.Clamp(elev, B.MinElevation, B.MaxElevation)
        E.DistM = math.Clamp(B.ToMeters(B.ElevationToRange(E.Elevation, maxRange)), minMeters, maxMeters)

        E.Syncing = true
        if not fromSlider then sliderElev:SetValue(math.Round(E.Elevation, 1)) end
        if sliderDist then sliderDist:SetValue(math.Round(E.DistM)) end
        E.Syncing = false

        Refresh()
    end

    local function ApplyAzimuth(sliderVal, fromSlider)
        E.AziSlider = sliderVal
        E.AziWorld = is360 and sliderVal or (baseYaw + sliderVal)

        if not fromSlider then
            E.Syncing = true
            sliderAzi:SetValue(math.Round(sliderVal))
            E.Syncing = false
        end

        Refresh()
    end

    sliderAzi.OnValueChanged = function(_, val)
        if E.Syncing or not Vivante() then return end
        ApplyAzimuth(val, true)
    end

    if sliderDist then
        sliderDist.OnChange = function(_, val)
            if E.Syncing or not Vivante() then return end
            ApplyDistance(val, true)
        end
    end

    sliderElev.OnValueChanged = function(_, val)
        if E.Syncing or not Vivante() then return end
        ApplyElevation(val, true)
    end

    -- Désignation par un point monde : reprise d'une solution déjà calibrée, pilotage externe (frame.Console).
    local function ApplyWorldPoint(worldPos, quiet)
        local dist = B.ToMeters(B.Distance2D(E.GunPos, worldPos))
        local azi  = B.GetAzimuth(E.GunPos, worldPos)

        local sliderVal
        if is360 then
            sliderVal = (azi % 360 + 360) % 360
        else
            sliderVal = math.Clamp(math.NormalizeAngle(azi - baseYaw),
                gun.MinRotation.y, gun.MaxRotation.y)
        end

        local clamped = (dist > maxMeters + 0.5) or (dist < minMeters - 0.5)
            or (not is360 and math.abs(math.NormalizeAngle(azi - baseYaw) - sliderVal) > 0.5)

        ApplyAzimuth(sliderVal, false)
        ApplyDistance(dist, false)

        if clamped and not quiet then
            Notify("Point hors enveloppe : solution ramenée aux limites de la pièce", "warn", 3)
        end
    end

    -- Correction par crans (portée en mètres, direction en degrés), exposée par frame.Console pour un futur
    -- raccourci. L'azimut d'une pièce panoramique boucle sur 360°, celui d'une pièce bornée s'arrête aux butées.
    local function Correct(deltaMeters, deltaDegrees)
        if deltaMeters ~= 0 then
            ApplyDistance(E.DistM + deltaMeters, false)
        end
        if deltaDegrees ~= 0 then
            local azi = E.AziSlider + deltaDegrees
            if is360 then azi = (azi % 360 + 360) % 360
            else azi = math.Clamp(azi, sliderAzi.Min, sliderAzi.Max) end
            ApplyAzimuth(azi, false)
        end
    end

    -- Table de tir ------------------------------------------------------------

    -- Pas de la table : calé sur Config.UI.AbaqueRows, à baisser pour une table plus courte (le pas est
    -- arrondi au palier rond supérieur).
    local wantedRows = math.max(tonumber(cfgUI.AbaqueRows) or 12, 1)
    local stepM = math.max(1, K.NiceCeil(maxMeters / wantedRows))
    local ligneH = S(22)
    local nLignes = 0

    local function Ligne(distM)
        local elev = B.RangeToElevation(B.ToUnits(distM), maxRange)
        local texteDist, texteElev = distM .. " m", string.format("%.1f°", elev)
        nLignes = nLignes + 1
        local paire = nLignes % 2 == 0

        local b = vgui.Create("DButton", liste)
        b:SetText("")
        b:Dock(TOP)
        b:SetTall(ligneH)
        b:DockMargin(0, 0, S(4), 0)

        b.Paint = function(s, w, h)
            local C = UI.Colors
            local f13 = UI.Font(13, 500)
            local choisie = math.abs(E.DistM - distM) < (stepM / 2)
            local hov = UI.Anim(s, "h", s:IsHovered() and 1 or 0, 20)
            if choisie then
                UI.RoundRect(0, 0, w, h, S(6), UI.Mix(C.Surface2, C.Accent, 0.16))
            else
                if paire then UI.RoundRect(0, 0, w, h, S(6), UI.Alpha(C.Surface3, 110)) end
                if hov > 0 then UI.RoundRect(0, 0, w, h, S(6), UI.Alpha(C.Surface3, 255 * hov)) end
            end
            UI.TextMid(texteDist, f13, S(10), h / 2, (choisie or hov > 0) and C.Text or C.Text2)
            UI.TextMid(texteElev, f13, w - S(10), h / 2,
                choisie and (C.AccentText or C.Accent) or ((hov > 0) and C.Text or C.Text2), TEXT_ALIGN_RIGHT)
            return true
        end

        b.DoClick = function()
            UI.Sound("pick")
            ApplyDistance(distM, false)
        end

        -- la ligne survolée allume son anneau sur la carte
        b.OnCursorEntered = function() map.HoverRing = distM end
        b.OnCursorExited = function()
            if map.HoverRing == distM then map.HoverRing = nil end
        end
    end

    do
        local d = math.max(minMeters, stepM)
        while d < maxMeters do
            Ligne(math.Round(d))
            d = d + stepM
        end
        Ligne(maxMeters)
    end

    -- Actions fixes en bas : immédiates, aucun maintien ni texte de confirmation --

    local effW = S(96)
    local calibrer = vgui.Create("LimuleUIButton", fr)
    calibrer:SetVariant("primary")
    calibrer:SetIcon("crosshair")
    calibrer:SetLabel("Calibrer le canon")
    calibrer:SetPos(G.gx, G.actY)
    calibrer:SetSize(G.gw - S(8) - effW, G.actH)
    calibrer.noClickSound = true -- la notification (réussite ou refus) porte le son
    calibrer.DoClick = function()
        if SendTarget(E.Gun, E.TargetPos, E.Valid, E.Text) then Fermer() end
    end

    local effacer = vgui.Create("LimuleUIButton", fr)
    effacer:SetVariant("secondary")
    effacer:SetLabel("Effacer")
    effacer:SetPos(G.gx + G.gw - effW, G.actY)
    effacer:SetSize(effW, G.actH)
    effacer.noClickSound = true
    effacer.DoClick = function() ClearTarget() end

    -- Dessin --------------------------------------------------------------------

    local function Carte(C, x, yy, w, h)
        UI.RoundRect(x, yy, w, h, S(10), C.Line)
        UI.RoundRect(x + 1, yy + 1, w - 2, h - 2, S(10) - 1, C.Surface2)
    end

    -- Ligne d'information de la pièce : constante, refaite seulement si la langue change.
    local infoPiece, infoLangue
    local function InfoPiece()
        local Lg = LBDH_Langue
        local code = Lg and Lg.Code and Lg.Code() or "fr"
        if code ~= infoLangue then
            infoLangue = code
            infoPiece = Tr(string.format("Portée %d–%d m   ", minMeters, maxMeters)) .. "·   "
                .. Tr(is360 and "Traverse 360°" or string.format("Secteur %d°", math.Round(math.abs(maxYaw - minYaw))))
        end
        return infoPiece
    end

    fr.Paint = function(s, w, h)
        local C = UI.Colors
        local f13, f14 = UI.Font(13, 500), UI.Font(14, 700)
        local gx, gw = G.gx, G.gw

        -- voile : la couleur du thème, à l'opacité des autres menus LBDH
        surface.SetDrawColor(UI.Alpha(C.Veil, 110))
        surface.DrawRect(0, 0, w, h)

        UI.RoundRect(bx, by, W, H, S(12), C.Line)
        UI.RoundRect(bx + 1, by + 1, W - 2, H - 2, S(12) - 1, C.Surface1)

        -- en-tête : icône dans un rond, titre, aide
        local r = S(18)
        UI.RoundRect(bx + pad, by + S(13), r * 2, r * 2, r, UI.Mix(C.Surface1, C.Accent, 0.16))
        UI.DrawIcon("crosshair", bx + pad + r, by + S(13) + r, 18, C.Accent)
        local tx = bx + pad + r * 2 + S(12)
        UI.TextMid("Calculateur d’artillerie", UI.Font(20, 700), tx, by + S(21), C.Text)
        UI.TextMid(AIDE, f13, tx, by + S(42), C.Text2)

        -- carte : la pièce (nom, famille, portée et secteur, munition en cours)
        local y1 = G.y1
        Carte(C, gx, y1, gw, G.h1)
        local famille = Tr(FAMILLES[gunLabel] or gunLabel)
        local fGras = UI.Font(13, 700)
        local ew, eh = UI.TextW(famille, fGras) + S(16), S(22)
        local ex = gx + gw - ip - ew
        UI.RoundRect(ex, y1 + S(11), ew, eh, S(6), UI.Mix(C.Surface2, C.Accent, 0.16))
        UI.TextMid(famille, fGras, ex + ew / 2, y1 + S(11) + eh / 2, C.AccentText or C.Accent, TEXT_ALIGN_CENTER)
        -- le nom en 20 s'il tient à côté de l'étiquette, sinon en 14
        local dispo = gw - 2 * ip - ew - S(10)
        local fNom = UI.Font(20, 700)
        if UI.TextW(gunName, fNom) > dispo then fNom = f14 end
        UI.TextMidFit(s, gunName, fNom, gx + ip, y1 + S(22), dispo, C.Text)
        UI.TextMidFit(s, InfoPiece(), f13, gx + ip, y1 + S(45), gw - 2 * ip, C.Text2)
        UI.TextMidFit(s, E.Ammo ~= "" and E.Ammo or "—", f13, gx + ip, y1 + S(64), gw - 2 * ip,
            E.AmmoAlerte and C.Warn or C.Text)

        -- carte : la solution (trois tuiles séparées par un filet, puis l'état)
        local y2 = G.y2
        Carte(C, gx, y2, gw, G.h2)
        local tw = (gw - 2 * ip) / #E.Tuiles
        local fValeur = UI.Font(24, 700)
        surface.SetDrawColor(C.Line)
        for i, t in ipairs(E.Tuiles) do
            local x = math.floor(gx + ip + (i - 1) * tw)
            if i > 1 then
                surface.SetDrawColor(C.Line)
                surface.DrawRect(x, y2 + S(11), 1, S(44))
                x = x + S(10)
            end
            UI.TextMid(t.label, f13, x, y2 + S(18), C.Text3)
            UI.TextMidFit(s, t.value, fValeur, x, y2 + S(41), tw - S(14), C[t.col] or C.Text)
        end
        surface.SetDrawColor(C.Line)
        surface.DrawRect(gx + ip, y2 + S(60), gw - 2 * ip, 1)
        if E.Valid then
            UI.TextMidFit(s, E.Info, f13, gx + ip, y2 + S(76), gw - 2 * ip, C.Text2)
        else
            local col = C[E.Ton] or C.Bad
            UI.RoundRect(gx + ip, y2 + S(65), gw - 2 * ip, S(22), S(6), UI.Mix(C.Surface2, col, 0.14))
            UI.DrawIcon("warning", gx + ip + S(13), y2 + S(76), 14, col)
            UI.TextMidFit(s, E.Text, fGras, gx + ip + S(26), y2 + S(76), gw - 2 * ip - S(34), col)
        end

        -- carte : le pointage (les instruments sont des panneaux)
        Carte(C, gx, G.y3, gw, G.h3)
        UI.TextMid("Pointage", f14, gx + ip, G.y3 + S(20), C.Text)
        if G.distanceY then UI.TextMid("Distance (m)", f13, gx + ip, G.distanceY, C.Text2) end

        -- carte : la table de tir
        Carte(C, gx, G.y4, gw, G.h4)
        UI.TextMid("Table de tir", f14, gx + ip, G.y4 + S(20), C.Text)
        UI.TextMid("Distance  →  Élévation", f13, gx + gw - ip, G.y4 + S(20), C.Text3, TEXT_ALIGN_RIGHT)

        -- carte de droite : titre, libellé de l'interrupteur
        Carte(C, G.dx, G.hautY, G.dw, G.corpsH)
        UI.TextMidFit(s, gridMode and "Grille tactique" or "Carte tactique", f14, G.dx + ip, G.hautY + S(24),
            G.titreCarteW, C.Text)
        if G.aerienneX then
            UI.TextMid("Vue aérienne", f13, G.aerienneX, G.hautY + S(24), C.Text2, TEXT_ALIGN_RIGHT)
        end
    end
    -- un clic sur le voile ne fait rien : la console se ferme par sa croix, Échap ou la touche d'ouverture

    -- Fermeture automatique si le joueur quitte la pièce ou meurt ; munition relue quatre fois par seconde.
    fr.Think = function(s)
        if s.ferme then return end
        local ply = LocalPlayer()
        if not IsValid(ply) or not ply:Alive() or GetGun() ~= E.Gun or not IsValid(E.Gun) then
            Fermer()
            return
        end
        local now = RealTime()
        if now >= (s.prochaineMunition or 0) then
            s.prochaineMunition = now + 0.25
            E.Ammo, E.AmmoAlerte = ArtilleryComputer.AmmoText(E.Gun)
        end
    end

    -- Amorçage ----------------------------------------------------------------

    -- Une solution déjà calibrée sur cette pièce est reprise telle quelle :
    -- rouvrir la console ne remet pas la conduite de tir à zéro.
    local active = ArtilleryComputer.Active
    if active and active.pos and IsValid(active.gun) and active.gun == gun then
        ApplyWorldPoint(active.pos, true)
    else
        local startAzi
        if is360 then
            startAzi = (gun:GetAngles().y % 360 + 360) % 360
        else
            startAzi = math.Clamp(math.NormalizeAngle(gun:GetAngles().y - baseYaw),
                gun.MinRotation.y, gun.MaxRotation.y)
        end

        ApplyAzimuth(startAzi, false)
        ApplyDistance(maxMeters * 0.6, false)
    end
    E.Ammo, E.AmmoAlerte = ArtilleryComputer.AmmoText(gun)

    -- Le cadrage a besoin des dimensions réelles : une image plus tard.
    timer.Simple(0, function()
        if IsValid(map) then map:FitToGun() end
    end)

    -- Pilotage externe (tests, reprise de solution) : les mêmes entrées que les instruments.
    fr.Console = {
        State           = E,
        ApplyDistance   = function(meters) ApplyDistance(meters, false) end,
        ApplyElevation  = function(elev) ApplyElevation(elev, false) end,
        ApplyAzimuth    = function(sliderVal) ApplyAzimuth(sliderVal, false) end,
        ApplyWorldPoint = function(worldPos, quiet) ApplyWorldPoint(worldPos, quiet) end,
        Correct         = Correct,
    }

    if not silencieux then UI.Sound("open") end
    return fr
end

-- L'échelle de l'interface change : la console se refait à la bonne taille, la solution en cours est gardée.
hook.Add("Limule.UI.ScaleChanged", "ArtilleryComputer.Console", function()
    if not IsValid(ArtilleryComputer.Frame) then return end
    timer.Simple(0, function()
        local ancienne = ArtilleryComputer.Frame
        if not IsValid(ancienne) or ancienne.ferme or not ancienne.Console then return end
        local etat = ancienne.Console.State
        local azi, dist = etat.AziSlider, etat.DistM
        ancienne.ferme = true
        ancienne:Remove()
        ArtilleryComputer.Frame = nil
        local neuve = ArtilleryComputer.Open(true)
        if IsValid(neuve) and neuve.Console then
            neuve.Console.ApplyAzimuth(azi)
            neuve.Console.ApplyDistance(dist)
        end
    end)
end)

-- Accès ----------------------------------------------------------------------

concommand.Add("gred_artillery_computer", function()
    ArtilleryComputer.Open()
end)

-- Diagnostic dans le chat : état du tracé adouci et de la pièce servie.
concommand.Add("artillery_computer_diag", function()
    local gun = GetGun()
    chat.AddText(Color(210, 160, 50), "[Artillerie] ", Color(230, 230, 230),
        "traits : " .. K.SoftLineStatus())
    if ArtilleryComputer.Aerial then
        chat.AddText(Color(210, 160, 50), "[Artillerie] ", Color(230, 230, 230),
            "vue aérienne : " .. ArtilleryComputer.Aerial.Status())
    end
    chat.AddText(Color(210, 160, 50), "[Artillerie] ", Color(230, 230, 230),
        IsValid(gun) and ("pièce : " .. gun:GetClass() .. " (" .. B.GetKind(gun) .. ", "
            .. (B.IsSupported(gun) and "reliée" or "non reliée") .. ")") or "aucune pièce servie")
end)

-- Les touches (ouverture par +zoom, viseur par H) et la reprise des modes de
-- vue Gredwitch vivent dans cl_keys.lua.


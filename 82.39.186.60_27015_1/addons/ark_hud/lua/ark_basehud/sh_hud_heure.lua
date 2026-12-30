-- oink.industries
-- lua source: addons/ark_hud/lua/ark_basehud/sh_hud_heure.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────
--
--  DATE ET HEURE DANS LE HUD (08/12/2026)
--
--  Slayn : « j'aimerais ajouter sur l'HUD l'heure, la date et l'heure. Mais
--  vraiment quelque chose de pas trop visible, propre, qui ne fait pas tâche ».
--
--  L'heure RÉELLE de Paris (heure d'été comprise), la même pour tous : le
--  serveur publie sa base (GlobalInt), le client y ajoute CurTime(). Une
--  horloge de PC fausse ou un autre fuseau ne changent rien.
--
--  Dessin : deux lignes discrètes à gauche du logo Arkaia (cl_logo_server.lua
--  appelle ArkHUD.DessinerHeure avec le cadre du logo). Sous le logo, la place
--  est prise en décembre par le panneau de l'Avent.
--    16:42
--    LUN. 8 DÉC.
--  Les textes ne sont refaits qu'au changement de minute.
--  Le joueur peut la masquer : ark_hud_heure 0.

ARK_HEURE = ARK_HEURE or {}
local H = ARK_HEURE

H.GLOBALE = "Ark_HeureBase"

--- Jours écoulés depuis le 1er janvier 1970 pour une date civile (calendrier
--- grégorien). Logique pure, testée hors jeu (scripts/verif_heure_hud.py).
function H.JoursCivils(y, m, d)
    if m <= 2 then y = y - 1 end
    local era = math.floor(y / 400)
    local yoe = y - era * 400
    local mp = (m + 9) % 12
    local doy = math.floor((153 * mp + 2) / 5) + d - 1
    local doe = yoe * 365 + math.floor(yoe / 4) - math.floor(yoe / 100) + doy
    return era * 146097 + doe - 719468
end

--- Jour du dernier dimanche d'un mois de 31 jours (mars, octobre).
function H.DernierDimanche(y, m)
    local wd = (H.JoursCivils(y, m, 31) + 4) % 7 -- 0 = dimanche (le 1er janvier 1970 était un jeudi)
    return 31 - wd
end

--- Décalage de Paris sur UTC à l'instant `epoch` (secondes UTC) : +2 h du
--- dernier dimanche de mars 1 h UTC au dernier dimanche d'octobre 1 h UTC,
--- +1 h sinon (règle européenne).
function H.DecalageParis(epoch)
    local y = tonumber(os.date("!%Y", epoch))
    local debut = H.JoursCivils(y, 3, H.DernierDimanche(y, 3)) * 86400 + 3600
    local fin = H.JoursCivils(y, 10, H.DernierDimanche(y, 10)) * 86400 + 3600
    if epoch >= debut and epoch < fin then return 7200 end
    return 3600
end

local JOURS = { "DIM.", "LUN.", "MAR.", "MER.", "JEU.", "VEN.", "SAM." }
local MOIS = { "JANV.", "FÉVR.", "MARS", "AVR.", "MAI", "JUIN", "JUIL.", "AOÛT", "SEPT.", "OCT.", "NOV.", "DÉC." }

--- Textes affichés pour l'instant `epoch` : heure (« 16:42 ») et date
--- (« LUN. 8 DÉC. »), à l'heure de Paris.
function H.Textes(epoch)
    local t = os.date("!*t", epoch + H.DecalageParis(epoch))
    return string.format("%02d:%02d", t.hour, t.min), JOURS[t.wday] .. " " .. t.day .. " " .. MOIS[t.month]
end

if SERVER then
    -- Base = heure UTC du serveur moins son CurTime() : le client retrouve l'heure
    -- exacte en y ajoutant CurTime() (synchronisé par le moteur). Republiée toutes
    -- les 10 min contre la dérive.
    local function Publier()
        SetGlobalInt(H.GLOBALE, os.time() - math.floor(CurTime()))
    end
    hook.Add("InitPostEntity", "ARK_Heure_Base", Publier)
    timer.Create("ARK_Heure_Base", 600, 0, Publier)
    if GetGlobalInt(H.GLOBALE, 0) == 0 and CurTime() > 1 then Publier() end -- rechargement à chaud
    return
end

-- ── CLIENT ────────────────────────────────────────────────────────────────
ArkHUD = ArkHUD or {}

local afficher = CreateClientConVar("ark_hud_heure", "1", true, false,
    "HUD Arkaia : date et heure de Paris a gauche du logo (0 = masquees)", 0, 1)

-- Même famille que le HUD (Chinese Rocks), à l'échelle du logo (référence 2560x1440). Chaque texte a sa
-- jumelle floutée, dessinée en noir dessous : lisible sur un ciel blanc, sans cadre ni fond.
local function Polices()
    local u = math.min(ScrW() / 2560, ScrH() / 1440)
    local tH, tD, flou = math.max(12, math.Round(32 * u)), math.max(9, math.Round(20 * u)), math.max(1, math.Round(2 * u))
    surface.CreateFont("ArkHeure_Heure", { font = "Chinese Rocks Rg", size = tH, weight = 500, antialias = true, extended = true })
    surface.CreateFont("ArkHeure_Date", { font = "Chinese Rocks Rg", size = tD, weight = 500, antialias = true, extended = true })
    surface.CreateFont("ArkHeure_HeureFlou", { font = "Chinese Rocks Rg", size = tH, weight = 500, antialias = true,
        extended = true, blursize = flou })
    surface.CreateFont("ArkHeure_DateFlou", { font = "Chinese Rocks Rg", size = tD, weight = 500, antialias = true,
        extended = true, blursize = flou })
end
Polices()
hook.Add("OnScreenSizeChanged", "ArkHeure_Polices", Polices)

local cache = { minute = -1, heure = "", date = "" }
local C_HEURE = Color(255, 255, 255, 205)
local C_DATE = Color(255, 255, 255, 170)
local C_OMBRE = Color(0, 0, 0, 220)

--- L'instant présent en secondes UTC, celui du serveur dès qu'il est connu.
function H.Maintenant()
    local base = GetGlobalInt(H.GLOBALE, 0)
    if base > 0 then return base + math.floor(CurTime()) end
    return os.time()
end

--- Dessine la date et l'heure à gauche du cadre du logo (x, y, w, h en pixels écran).
function ArkHUD.DessinerHeure(lx, ly, lw, lh)
    if not afficher:GetBool() then return end
    if ArkHUD.IsEnabled and not ArkHUD.IsEnabled() then return end
    local epoch = H.Maintenant()
    local minute = math.floor(epoch / 60)
    if minute ~= cache.minute then
        cache.minute = minute
        cache.heure, cache.date = H.Textes(epoch)
    end
    local u = lh / 114 -- échelle du logo (114 px de haut en référence)
    local rx = math.Round(lx - 8 * u)
    local yh = math.Round(ly + 26 * u)
    local yd = math.Round(yh + 33 * u)
    draw.SimpleText(cache.heure, "ArkHeure_HeureFlou", rx, yh, C_OMBRE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    draw.SimpleText(cache.heure, "ArkHeure_Heure", rx, yh, C_HEURE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    draw.SimpleText(cache.date, "ArkHeure_DateFlou", rx, yd, C_OMBRE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    draw.SimpleText(cache.date, "ArkHeure_Date", rx, yd, C_DATE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
end


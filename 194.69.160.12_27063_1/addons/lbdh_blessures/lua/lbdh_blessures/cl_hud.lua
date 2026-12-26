-- oink.industries
-- lua source: addons/lbdh_blessures/lua/lbdh_blessures/cl_hud.lua
--[[ LBDH Blessures — client : cadre d'état (hémorragie, agonie et son chrono) et refus d'arme.

     Les effets d'ambiance (vignette, intensité progressive, flash, son étouffé, battements) sont assurés par ETB
     (content_pr_lbdh/lua/autorun/lowhealth_sh.lua). On ne les redessine pas : ici on n'affiche que l'état et le
     chrono.

     Refait le 10/11 avec les primitives de LimuleLib v3 seulement : cadre en UI.Box (fond et bord arrondis de la
     lib), textes en UI.TextMid avec UI.Font aux tailles sûres (20, 24, 13), couleurs lues dans UI.Colors au moment
     de dessiner, tailles en UI.S. Avant : trois polices Trebuchet créées ici, draw.RoundedBox, couleurs en dur et
     rouge pris dans l'ancienne lib (v2).

     La disposition validée ne change pas : cadre centré en bas de l'écran (à 80 % de la hauteur), bordé de rouge,
     le titre de l'état en rouge, le chrono dessous pendant l'agonie, puis la consigne. Les titres sont écrits en
     casse normale (« Grièvement blessé », « Hémorragie ») : plus de capitales.
     Le chrono passe de 40 à 24 (la plus grande taille sûre de la lib) : il reste la ligne la plus grosse du cadre.

     Le cadre s'efface tant que le joueur est à terre (lbdh_reanimation) : ce système-là prend le relais, le serveur
     ne compte plus ni hémorragie ni agonie, et le chrono resterait figé sur un écran censé ne plus rien afficher.
     Avec cl_drawhud 0, rien n'est dessiné. Sans la lib v3 : les trois lignes en police du jeu, sans cadre.

     Le refus d'arme (« trop blessé ») est une notification de la lib (Limule.Notify.Show) ; sans elle, une ligne
     dans le chat et le son d'avant. Le message réseau LBDH_Blessures_ArmeBloquee ne change pas. ]]

local cfg = LBDH_BLESSURES.Config

--[[ Limule.UI avec ce dont le cadre a besoin. Appelée à chaque image : une fois la lib trouvée, la réponse est
     gardée (la lib ne se décharge pas). Les couleurs sont lues dans UI.Colors au moment de dessiner. ]]
local uiTrouvee
local function UIv3()
    if uiTrouvee then return uiTrouvee end
    local L = Limule
    if not L or not L.Booted or L.BootError then return nil end
    local UI = L.UI
    if not (UI and UI.Colors and UI.Colors.Bad and UI.Box and UI.R and UI.Font and UI.S and UI.TextMid
        and UI.TextW and UI.LineH) then
        return nil
    end
    uiTrouvee = UI
    return UI
end

-- Version anglaise (lbdh_langue) : la pilule de notification coupe un texte trop long, qui ne serait plus reconnu.
local function T(texte)
    local L = LBDH_Langue
    if L and L.T then return L.T(texte) end
    return texte
end

-- ------------------------------------------------------------
-- lowhealthheartbeat.lua (present en double dans military_stuff ET
-- content_pr_lbdh, meme nom de hook) joue ses propres battements en
-- boucle sous 40 PV, en plus de ceux d'ETB. Son garde-fou "not Alive()"
-- rate la fenetre du respawn et son CSoundPatch reste orphelin.
-- On ne touche pas a ses fichiers : military_stuff est duplique par le
-- GMA workshop (conflit CRC, cf. incident prone).
-- ------------------------------------------------------------

local SONS_LOWHEALTHHEARTBEAT = {
    "lowhealthheartbeat/heartbeat1loop.wav",
    "lowhealthheartbeat/heartbeat2loop.wav",
    "lowhealthheartbeat/heartbeat3loop.wav",
}

local function NeutraliserDoublonCoeur()
    hook.Remove("Think", "CheckPlayerHealth")

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    for _, son in ipairs(SONS_LOWHEALTHHEARTBEAT) do
        ply:StopSound(son)
    end
end

hook.Add("Initialize", "LBDH_Blessures_NeutraliseDoublon", NeutraliserDoublonCoeur)
hook.Add("InitPostEntity", "LBDH_Blessures_NeutraliseDoublon", NeutraliserDoublonCoeur)

gameevent.Listen("player_spawn")
hook.Add("player_spawn", "LBDH_Blessures_NeutraliseDoublonSpawn", function(data)
    if not data or Player(data.userid) ~= LocalPlayer() then return end
    NeutraliserDoublonCoeur()
end)

concommand.Add("lbdh_blessures_stop_coeur", function()
    NeutraliserDoublonCoeur()
    print("[LBDH Blessures] Doublon lowhealthheartbeat neutralise.")
end)

--[[---------------------------------------------------------------------------
    Cadre d'état + chrono
-----------------------------------------------------------------------------]]

local TITRE_AGONIE, TITRE_SAIGNE = "Grièvement blessé", "Hémorragie"
local SOUS_AGONIE = "Trouvez un médecin ou vous succomberez à vos blessures"
local SOUS_SAIGNE = "Faites-vous soigner avant que votre état n'empire"

local function FormaterChrono(secondes)
    secondes = math.max(math.ceil(secondes), 0)
    return string.format("%d:%02d", math.floor(secondes / 60), secondes % 60)
end

-- Haut du cadre : 80 % de la hauteur de l'écran, comme avant.
local function Haut() return math.Round(ScrH() * 0.80) end

-- agonie : vrai = grièvement blessé (avec chrono), faux = hémorragie ; reste : secondes avant de succomber.
local function Dessiner(UI, agonie, reste)
    local S, C = UI.S, UI.Colors
    local cx = ScrW() / 2

    local titre = agonie and TITRE_AGONIE or TITRE_SAIGNE
    local sous = agonie and SOUS_AGONIE or SOUS_SAIGNE
    local chrono = agonie and FormaterChrono(reste) or nil

    local pTitre, pChrono, pSous = UI.Font(20, 700), UI.Font(24, 700), UI.Font(13, 500)
    local hTitre, hSous = UI.LineH(pTitre), UI.LineH(pSous)
    local hChrono, lChrono = 0, 0
    if chrono then
        hChrono = UI.LineH(pChrono)
        -- largeur prise sur des « 0 » : le cadre ne bouge pas d'un pixel à chaque seconde
        lChrono = UI.TextW((string.gsub(chrono, "%d", "0")), pChrono)
    end

    local margeL, margeH, ecart = S(22), S(11), S(1)
    local bw = math.max(UI.TextW(titre, pTitre), UI.TextW(sous, pSous), lChrono) + margeL * 2
    local bh = margeH * 2 + hTitre + ecart + hSous + (chrono and (hChrono + ecart) or 0)
    local bx, by = math.Round(cx - bw / 2), Haut()

    -- cadre : surface du thème, bord rouge d'un pixel
    UI.Box(bx, by, bw, bh, C.Surface1, C.Bad, UI.R())

    local y = by + margeH
    UI.TextMid(titre, pTitre, cx, y + hTitre / 2, C.Bad, TEXT_ALIGN_CENTER)
    y = y + hTitre + ecart

    if chrono then
        UI.TextMid(chrono, pChrono, cx, y + hChrono / 2, C.Text, TEXT_ALIGN_CENTER)
        y = y + hChrono + ecart
    end

    UI.TextMid(sous, pSous, cx, y + hSous / 2, C.Text2, TEXT_ALIGN_CENTER)
end

-- Sans LimuleLib v3 : les mêmes lignes en police du jeu, sans cadre.
local COL_DANGER_REPLI = Color(239, 95, 103)

local function DessinerSansLib(agonie, reste)
    local cx, y = ScrW() / 2, Haut() + 16
    local function Ligne(txt, police, col, pas)
        draw.SimpleTextOutlined(txt, police, cx, y, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
        y = y + pas
    end

    Ligne(agonie and TITRE_AGONIE or TITRE_SAIGNE, "Trebuchet24", COL_DANGER_REPLI, 28)
    if agonie then Ligne(FormaterChrono(reste), "Trebuchet24", color_white, 26) end
    Ligne(agonie and SOUS_AGONIE or SOUS_SAIGNE, "Trebuchet18", color_white, 0)
end

local cvHUD = GetConVar("cl_drawhud")

hook.Add("HUDPaint", "LBDH_Blessures_HUD", function()
    if cvHUD and not cvHUD:GetBool() then return end

    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end

    local agonie = ply:GetNWBool("LBDH_Agonie", false)
    local saigne = ply:GetNWBool("LBDH_Saignement", false)
    if not agonie and not saigne then return end

    -- crochet commun aux affichages du jeu : lbdh_reanimation le lève tant que le joueur est à terre.
    -- C'est un nom de crochet, pas un appel à l'ancienne lib.
    if hook.Run("LimuleLib.HUD.Masquer", ply) == true then return end

    local reste = ply:GetNWFloat("LBDH_AgonieFin", 0) - CurTime()
    local UI = UIv3()
    if UI then Dessiner(UI, agonie, reste) else DessinerSansLib(agonie, reste) end
end)

--[[---------------------------------------------------------------------------
    Arme bloquée : « trop blessé pour utiliser cette arme »
-----------------------------------------------------------------------------]]

local COL_CHAT_REFUS = Color(220, 95, 95)

net.Receive("LBDH_Blessures_ArmeBloquee", function()
    local texte = cfg.MsgArmeBloquee

    -- Pilule de la lib (en haut à droite, son d'erreur de la lib). Le serveur n'en envoie qu'une toutes les
    -- 3 secondes ; l'identifiant fait qu'une pilule encore affichée est renouvelée au lieu d'être empilée.
    if UIv3() and Limule.NOTIFY and istable(Limule.Notify) and isfunction(Limule.Notify.Show) then
        Limule.Notify.Show(T(texte), Limule.NOTIFY.ERROR, 3, "lbdh_blessures_arme")
        return
    end

    -- Sans la lib : une ligne dans le chat (chat.AddText lu à l'appel : echat le remplace après le chargement).
    chat.AddText(COL_CHAT_REFUS, texte)
    surface.PlaySound("buttons/button10.wav")
end)


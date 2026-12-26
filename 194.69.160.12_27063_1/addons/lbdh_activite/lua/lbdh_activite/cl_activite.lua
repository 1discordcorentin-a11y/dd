-- oink.industries
-- lua source: addons/lbdh_activite/lua/lbdh_activite/cl_activite.lua
--[[ LBDH Activité du front — client : état reçu du serveur, chat, notifications et sons.
     Le cadre du coin haut-droit est dessiné par cl_front.lua, le vote par cl_vote.lua.
     Les annonces du front vont dans le chat ; un refus personnel (vote) est une notification de la lib.

     Les deux affichages sont refaits avec LimuleLib v3 (Limule.UI) : A.UIv3() dit si la lib et ses composants
     sont là. Plus aucun appel à l'ancienne lib (v2) côté client. ]]

local A = LBDH_Activite

A.Client = A.Client or {
    recu = false,
    phase = "treve", libelle = "", fin = 0, debut = 0, prochainVote = 0, auto = true,
    n = { US = 0, ALL = 0 }, min = 6,
}
A.Vote = A.Vote or { ouvert = false, fin = 0, oui = 0, non = 0, eligibles = 0, participation = 0, monVote = 0 }

--[[ Limule.UI complète, composants compris. Appelée à chaque image par le HUD : une fois la lib trouvée, la
     réponse est gardée (la lib ne se décharge pas). L'or de lbdh_limule3 arrive après le chargement : les
     couleurs sont lues dans UI.Colors au moment de dessiner, jamais copiées ici. ]]
local uiTrouvee
function A.UIv3()
    if uiTrouvee then return uiTrouvee end
    local L = Limule
    if not L or not L.Booted or L.BootError then return nil end
    local UI = L.UI
    if not (UI and UI.Colors and UI.Colors.Accent and UI.RoundRect and UI.RoundRectEx and UI.Font and UI.S
        and UI.TextMid and UI.TextMidFit and UI.TextW and UI.Mix and UI.Alpha and UI.Sound) then
        return nil
    end
    if not vgui.GetControlTable("LimuleUIButton") then return nil end
    uiTrouvee = UI
    return UI
end

-- Version anglaise (lbdh_langue) : traduit un libellé qu'on assemble soi-même (« Oui » + décompte).
function A.T(texte)
    local L = LBDH_Langue
    if L and L.T then return L.T(texte) end
    return texte
end

-- Ouverture du feu : un chasseur P-40 qui passe (son choix du 30/09), livré par
-- le pack Workshop « Content PR LBDH » ; sans lui, l'ancienne sonnerie.
local SON_HOSTILITE = "lbdh_activite/ouverture_feu.ogg"
local SON_HOSTILITE_REPLI = "ambient/alarms/warningbell1.wav"
-- Début de la préparation : le son d'information de la lib (celui de l'ouverture du vote, réglable et coupable
-- dans ses Préférences). Sans la lib : le son d'avant.
local SON_PREPA_REPLI = "buttons/button3.wav"

local function SonHostilite()
    return file.Exists("sound/" .. SON_HOSTILITE, "GAME") and SON_HOSTILITE or SON_HOSTILITE_REPLI
end

local function SonPrepa()
    local UI = A.UIv3()
    if UI then UI.Sound("notif_info") else surface.PlaySound(SON_PREPA_REPLI) end
end

-- Ton 0 du message d'annonce : retour personnel d'une action (vote refusé), voir A.Dire dans sv_activite.lua.
local TON_REFUS = 0

-- Couleurs du chat (texte posé sur le jeu, pas sur une surface du thème : elles ne suivent pas UI.Colors).
local COULEUR_PREFIXE = Color(210, 160, 50)
local COULEURS_TON = {
    [1] = Color(230, 230, 230),
    [2] = Color(220, 95, 95),
    [3] = Color(110, 200, 130),
}

--[[---------------------------------------------------------------------------
    Réseau
-----------------------------------------------------------------------------]]

net.Receive("LBDH_Activite_Etat", function()
    local C = A.Client
    local avant = C.recu and C.phase or nil

    C.phase        = net.ReadString()
    C.libelle      = net.ReadString()
    C.fin          = net.ReadFloat()
    C.debut        = net.ReadFloat()
    C.prochainVote = net.ReadFloat()
    C.auto         = net.ReadBool()
    C.n.US         = net.ReadUInt(8)
    C.n.ALL        = net.ReadUInt(8)
    C.min          = net.ReadUInt(8)
    C.recu         = true

    if avant and avant ~= C.phase then
        if C.phase == "hostilite" then surface.PlaySound(SonHostilite())
        elseif C.phase == "prepa" then SonPrepa() end
    end
end)

net.Receive("LBDH_Activite_Vote", function()
    local V = A.Vote
    local etaitOuvert = V.ouvert

    V.ouvert = net.ReadBool()
    if V.ouvert then
        V.fin           = net.ReadFloat()
        V.oui           = net.ReadUInt(8)
        V.non           = net.ReadUInt(8)
        V.eligibles     = net.ReadUInt(8)
        V.participation = net.ReadUInt(7)
        V.monVote       = net.ReadUInt(2)
    end

    if A.OnVote then A.OnVote(etaitOuvert, V.ouvert) end
end)

net.Receive("LBDH_Activite_Annonce", function()
    local ton = net.ReadUInt(2)
    local texte = net.ReadString()

    -- Refus qui ne regarde que ce joueur : notification de la lib (pilule en haut à droite, son d'avertissement).
    -- Traduit ici : la pilule coupe un texte trop long, qui ne serait plus reconnu par la version anglaise.
    if ton == TON_REFUS and A.UIv3() and Limule.NOTIFY and istable(Limule.Notify) and isfunction(Limule.Notify.Show) then
        Limule.Notify(nil, A.T(texte), Limule.NOTIFY.WARN)
        return
    end

    -- Annonces du front (et tout message sans la lib) : dans le chat.
    -- chat.AddText lu à l'appel : echat le remplace après le chargement des addons.
    chat.AddText(COULEUR_PREFIXE, "[FRONT] ", COULEURS_TON[ton] or COULEURS_TON[1], texte)
end)

-- Le serveur n'envoie rien avant que le client soit prêt : on s'annonce, et on
-- redemande tant que rien n'est arrivé (paquet perdu, rechargement à chaud).
local function Pret(essai)
    if A.Client.recu then return end
    net.Start("LBDH_Activite_Pret")
    net.SendToServer()
    if essai < 4 then
        timer.Simple(10, function() Pret(essai + 1) end)
    end
end

hook.Add("InitPostEntity", "LBDH_Activite_Pret", function() Pret(1) end)
if IsValid(LocalPlayer()) then Pret(1) end


-- oink.industries
-- lua source: addons/lbdh_capture/lua/lbdh_capture/sh_reglages.lua
--[[ LBDH Capture - réglages en jeu (menu LimuleLib → Réglages LBDH →
     « Points de capture »). Partagé : le serveur applique, les clients lisent
     les mêmes valeurs (portée de la boussole, drapeaux, sons).

     La page est toujours inscrite par LimuleLib.ServerConfig.Register (ancienne
     lib) : c'est le seul appel à la v2 qui reste dans l'addon, gardé tel quel en
     attendant la décision globale sur la page « Réglages LBDH ».

     Boutons d'action (admins) : tout remettre à neutre, ou répartir moitié /
     moitié ; ils passent par le même code que lbdh_capture_manche. ]]

LBDH_Capture = LBDH_Capture or {}
local C = LBDH_Capture

C.ReglagesDefaut = {
    Persistance   = true,  -- garder qui tient quoi d'une map (ou d'un redémarrage) à l'autre
    Ordre         = true,  -- ordre de capture par secteurs
    BoussolePortee = 150,  -- mètres
    Drapeaux      = true,  -- drapeau du camp sur l'étoffe du mât
    SonsSecteurs  = true,  -- clairon / cor / cloche quand un secteur tombe
}

-- Valeur d'un réglage (celle du menu, sinon le défaut).
function C.Reglage(cle)
    local r = C.Reglages
    if r and r[cle] ~= nil then return r[cle] end
    return C.ReglagesDefaut[cle]
end

if SERVER then util.AddNetworkString("lbdh_capture_action") end

local ACTIONS = {
    { id = "neutre", nom = "Tout remettre à neutre", icone = "arrow-counter-clockwise", genre = "danger",
      titre = "Tout remettre à neutre ?",
      question = "Remettre TOUS les points de la map à neutre et ouvrir une nouvelle manche ?" },
    { id = "moitie", nom = "Moitié / moitié", icone = "scales", genre = "warn",
      titre = "Répartir moitié / moitié ?",
      question = "Donner à chaque camp la moitié des secteurs côté de sa base (avec un nombre impair, celui du milieu reste neutre) et ouvrir une nouvelle manche ?" },
}

local function Demander(id)
    net.Start("lbdh_capture_action")
        net.WriteString(id)
    net.SendToServer()
end

--[[ Panneau « Actions » de la page des réglages : un bouton par action, avec confirmation.
     10/11 : boutons LimuleUIButton et question UI.Confirm de LimuleLib v3, libellés en casse normale ; plus
     d'appel à l'interface de l'ancienne lib (seule l'inscription de la page, plus bas, y reste). Sans la
     lib v3 : boutons et question standard du jeu. ]]
local function RenduActions(parent)
    local UI = C.UIv3 and C.UIv3() or nil
    local S = UI and UI.S or function(v) return v end
    local bloc = vgui.Create("Panel", parent)
    bloc:Dock(TOP)
    bloc:DockMargin(0, S(14), 0, S(4))
    bloc:DockPadding(0, S(32), 0, 0)
    bloc:SetTall(S(32) + (S(34) + S(8)) * #ACTIONS)
    bloc.Paint = function()
        if UI then
            UI.TextMid("Actions sur la map en cours", UI.Font(14, 700), 0, S(14), UI.Colors.Accent)
        else
            draw.SimpleText("Actions sur la map en cours", "DermaDefaultBold", 0, 14, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    for _, a in ipairs(ACTIONS) do
        local b
        if UI then
            b = vgui.Create("LimuleUIButton", bloc)
            b:SetVariant("secondary")
            b:SetIcon(a.icone)
            b:SetLabel(a.nom)
            b.DoClick = function()
                UI.Confirm({
                    kind = a.genre,
                    title = C.Tr(a.titre),
                    text = C.Tr(a.question),
                    confirm = "Confirmer",
                    cancel = "Annuler",
                    onConfirm = function() Demander(a.id) end,
                })
            end
        else
            b = vgui.Create("DButton", bloc)
            b:SetText(a.nom)
            b.DoClick = function()
                Derma_Query(a.question, "Points de capture", "Confirmer", function() Demander(a.id) end, "Annuler")
            end
        end
        b:Dock(TOP)
        b:SetTall(S(34))
        b:DockMargin(0, 0, 0, S(8))
    end
end

local function Appliquer(cfg)
    C.Reglages = cfg
    C.Config.HUD.BoussolePortee = C.Reglage("BoussolePortee")
    if SERVER then
        local coupe = not C.Reglage("Ordre")
        if C.OrdreCoupe ~= coupe then
            C.OrdreCoupe = coupe
            if C.EnvoyerSnapshot then C.EnvoyerSnapshot() end
        end
    end
    if CLIENT and C.AppliquerDrapeaux then pcall(C.AppliquerDrapeaux) end
end

local function Inscrire()
    if not (LimuleLib and LimuleLib.ServerConfig and LimuleLib.ServerConfig.Register) then return false end
    local D = C.ReglagesDefaut
    LimuleLib.ServerConfig.Register({
        id = "capture",
        name = "Points de capture",
        group = "reglages_lbdh",
        groupName = "Réglages LBDH",
        order = 2,
        fields = {
            { key = "Persistance", name = "Garder les points d'une map à l'autre", type = "bool", header = "Points",
              default = D.Persistance,
              help = "Après un changement de map ou un redémarrage, chaque point revient au camp qui le tenait. "
                  .. "Décoché : tous les points repartent neutres au chargement de la map." },
            { key = "Ordre", name = "Capture dans l'ordre des secteurs", type = "bool",
              default = D.Ordre,
              help = "Coché : un camp ne prend un secteur que s'il tient entièrement le secteur voisin de son côté. "
                  .. "Décoché : tout se capture librement (event)." },
            { key = "BoussolePortee", name = "Portée des points dans la boussole (m)", type = "int",
              default = D.BoussolePortee, min = 50, max = 600,
              help = "Les points plus loin que ça n'apparaissent pas dans la boussole." },
            { key = "Drapeaux", name = "Drapeau du camp sur les mâts", type = "bool", header = "Affichage et sons",
              default = D.Drapeaux,
              help = "Drapeau américain (48 étoiles) ou pavillon de guerre allemand à croix de fer sur l'étoffe ; décoché : étoffe unie à la couleur du camp. "
                  .. "Les textures viennent du pack Content PR LBDH." },
            { key = "SonsSecteurs", name = "Sons quand un secteur tombe", type = "bool",
              default = D.SonsSecteurs,
              help = "Clairon ou cor pour un secteur pris, clairon de retraite ou cloche pour un secteur perdu. "
                  .. "Ce sont les seuls sons de capture restants." },
            { key = "_actions", name = "Actions", type = "custom", render = RenduActions },
        },
        onApply = Appliquer,
    })
    return true
end

if not Inscrire() then
    -- l'autorun passe avant limulelib_loader : on réessaie ensuite (jamais
    -- Inscrire branché tel quel sur un hook : son true couperait hook.Call).
    timer.Simple(0, function() if C.Reglages == nil then Inscrire() end end)
    hook.Add("Initialize", "lbdh_capture_reglages", function() if C.Reglages == nil then Inscrire() end end)
end


-- oink.industries
-- lua source: addons/namerp/lua/autorun/client/cl_namerp.lua
--[[ NameRP — fenêtre « Choisis ton nom » (/name, /changenom, prise d'un poste avec tag). CLIENT.

     Refaite le 10/11 avec les composants de LimuleLib v3 seulement (sa demande : « il faut les refaire avec la lib
     v3, pas simplement les convertir ») :
       - le champ est un LimuleUIEntry (cadre, survol, focus, erreur et compteur par la lib) ;
       - les deux boutons sont des LimuleUIButton (variantes secondary et primary) ;
       - le cadre, la carte et les textes sont dessinés par UI.RoundRect, UI.DrawIcon et UI.TextMid ;
       - couleurs lues dans UI.Colors au moment de dessiner, tailles en UI.S, polices en UI.Font aux tailles
         sûres (13, 20, 24), sans capitales espacées ; plus aucun DFrame, DButton peint à la main ni DLabel.
     L'ancienne fenêtre Derma (verte, DermaLarge) est retirée. Sans la lib v3, le joueur reçoit la question dans la
     boîte de saisie standard du jeu : la fonction ne reste jamais sans réponse.

     Les règles (3 à 30 lettres, pas de chiffres ni de symboles) sont vérifiées ici pour guider le joueur ; le
     serveur garde les siennes. Entrée confirme ; Échap ou « Garder mon nom » ferme sans rien changer. ]]

local NOM_MIN, NOM_MAX = 3, 30

-- Limule.UI complète, composants compris (l'or de lbdh_limule3 arrive après le chargement : couleurs lues au dessin).
local function UIv3()
    local L = Limule
    if not L or not L.Booted or L.BootError then return nil end
    local UI = L.UI
    if not (UI and UI.Colors and UI.Colors.Accent and UI.RoundRect and UI.Font and UI.DrawIcon and UI.S
        and UI.TextMid and UI.TextMidFit and UI.Mix and UI.Sound) then
        return nil
    end
    if not (vgui.GetControlTable("LimuleUIEntry") and vgui.GetControlTable("LimuleUIButton")) then return nil end
    return UI
end

--[[ Règles du nom : nil si bon, sinon le message à écrire en rouge. ]]
local function Verifier(nom)
    nom = string.Trim(nom or "")
    local n = utf8.len(nom) or #nom
    if n < NOM_MIN then return "Au moins " .. NOM_MIN .. " lettres" end
    if n > NOM_MAX then return NOM_MAX .. " lettres au plus" end
    -- lettres (accents compris : octets >= 128), espaces, tirets, apostrophes, points
    if string.find(nom, "[^%a%s%-'%.\128-\255]") then
        return "Lettres, espaces, tirets et apostrophes seulement"
    end
    return nil
end

local function Envoyer(nom)
    net.Start("SubmitNewName")
    net.WriteString(nom)
    net.SendToServer()
end

local Fenetre
local function Ouvrir(UI, prefix)
    if IsValid(Fenetre) then Fenetre:Remove() end
    local S = UI.S
    local W, H = S(460), S(296)
    local marge = S(20)
    local tag = string.Trim(prefix or "")

    -- plein écran : le voile couvre le jeu, la boîte est centrée dedans
    local fr = vgui.Create("EditablePanel")
    Fenetre = fr
    fr:SetPos(0, 0)
    fr:SetSize(ScrW(), ScrH())
    fr:MakePopup()
    fr:SetAlpha(0)
    fr:AlphaTo(255, 0.16, 0)
    local bx, by = math.floor((ScrW() - W) / 2), math.floor((ScrH() - H) / 2)

    local erreur = ""
    local champ

    local function Fermer()
        if not IsValid(fr) or fr.ferme then return end
        fr.ferme = true
        fr:AlphaTo(0, 0.12, 0, function() if IsValid(fr) then fr:Remove() end end)
    end

    fr.Paint = function(_, w, h)
        local C = UI.Colors
        surface.SetDrawColor(0, 0, 0, 110)
        surface.DrawRect(0, 0, w, h)

        UI.RoundRect(bx, by, W, H, S(12), C.Line)
        UI.RoundRect(bx + 1, by + 1, W - 2, H - 2, S(12) - 1, C.Surface1)

        -- en-tête : icône dans un rond, titre, aide
        local r = S(18)
        UI.RoundRect(bx + marge, by + marge, r * 2, r * 2, r, UI.Mix(C.Surface1, C.Accent, 0.16))
        UI.DrawIcon("identification-card", bx + marge + r, by + marge + r, 18, C.Accent)
        local tx = bx + marge + r * 2 + S(12)
        UI.TextMid("Choisis ton nom", UI.Font(20, 700), tx, by + marge + S(8), C.Text)
        UI.TextMid("Prénom et nom de ton personnage, " .. NOM_MIN .. " à " .. NOM_MAX .. " lettres",
            UI.Font(13, 500), tx, by + marge + S(29), C.Text2)

        -- carte « Vu par les autres » : le nom complet en direct, tag du régiment en or
        local cx, cy, cw, ch = bx + marge, by + S(78), W - 2 * marge, S(76)
        UI.RoundRect(cx, cy, cw, ch, S(10), C.Line)
        UI.RoundRect(cx + 1, cy + 1, cw - 2, ch - 2, S(10) - 1, C.Surface2)
        UI.TextMid("Vu par les autres", UI.Font(13, 500), cx + S(14), cy + S(19), C.Text3)
        local gros = UI.Font(24, 700)
        local nx, ncy = cx + S(14), cy + S(50)
        local reste = cw - S(28)
        if tag ~= "" then
            local tw = UI.TextMid(tag, gros, nx, ncy, C.Accent)
            nx, reste = nx + tw + S(10), reste - tw - S(10)
        end
        local nom = IsValid(champ) and string.Trim(champ:GetValue()) or ""
        if nom ~= "" then
            UI.TextMidFit(fr, nom, gros, nx, ncy, reste, C.Text)
        else
            UI.TextMidFit(fr, "Prénom Nom", gros, nx, ncy, reste, C.Text3)
        end

        -- erreur sous le champ
        if erreur ~= "" then
            UI.TextMid(erreur, UI.Font(13, 500), bx + marge + S(2), by + S(218), C.Bad)
        end
    end
    -- un clic sur le voile ne fait rien : la fenêtre se ferme par ses boutons ou par Échap

    local function Compteur(v)
        return (utf8.len(v) or #v) .. " / " .. NOM_MAX
    end

    champ = vgui.Create("LimuleUIEntry", fr)
    champ:SetPos(bx + marge, by + S(166))
    champ:SetSize(W - 2 * marge, S(38))
    champ:SetPlaceholder("Prénom et nom")
    champ:SetUnit(Compteur(""))
    champ.entry.LBDH_LangueBrut = true -- texte du joueur : jamais traduit
    -- pas une lettre de plus que le maximum
    champ.entry.AllowInput = function(e)
        local v = e:GetValue()
        return (utf8.len(v) or #v) >= NOM_MAX
    end
    champ.OnChange = function(s, v)
        s:SetUnit(Compteur(v))
        if erreur ~= "" and not Verifier(v) then
            erreur = ""
            s:SetError(false)
        end
    end

    local function Valider()
        if not IsValid(fr) or fr.ferme then return end
        local nom = string.Trim(champ:GetValue())
        local probleme = Verifier(nom)
        if probleme then
            erreur = probleme
            champ:SetError(true)
            UI.Sound("error")
            return
        end
        UI.Sound("success")
        Envoyer(nom)
        Fermer()
    end
    champ.noEnterSound = true
    champ.OnEnter = Valider

    local ecart = S(12)
    local bw, bh = math.floor((W - 2 * marge - ecart) / 2), S(38)
    local garder = vgui.Create("LimuleUIButton", fr)
    garder:SetVariant("secondary")
    garder:SetLabel("Garder mon nom")
    garder:SetPos(bx + marge, by + H - marge - bh)
    garder:SetSize(bw, bh)
    garder.DoClick = Fermer

    local ok = vgui.Create("LimuleUIButton", fr)
    ok:SetVariant("primary")
    ok:SetIcon("check")
    ok:SetLabel("Confirmer")
    ok:SetPos(bx + marge + bw + ecart, by + H - marge - bh)
    ok:SetSize(bw, bh)
    ok.DoClick = Valider

    -- Échap : le jeu ouvre son menu ; on le referme et on ferme la fenêtre sans rien changer.
    fr.Think = function()
        if gui.IsGameUIVisible() then
            gui.HideGameUI()
            Fermer()
        end
    end

    champ:Focus()
    return fr
end

-- Sans LimuleLib v3 : la boîte de saisie du jeu (le serveur vérifie le nom de toute façon)
local function OuvrirSansLib(prefix)
    Derma_StringRequest("Choisis ton nom",
        "Prénom et nom de ton personnage, " .. NOM_MIN .. " à " .. NOM_MAX .. " lettres"
            .. ((prefix or "") ~= "" and ("\nTag du régiment : " .. prefix) or ""),
        "", function(nom)
            nom = string.Trim(nom or "")
            if not Verifier(nom) then Envoyer(nom) end
        end, nil, "Confirmer", "Garder mon nom")
end

net.Receive("OpenNameMenu", function()
    local prefix = net.ReadString()
    local UI = UIv3()
    if UI then Ouvrir(UI, prefix) else OuvrirSansLib(prefix) end
end)

-- Aperçu hors serveur : namerp_apercu [tag]
concommand.Add("namerp_apercu", function(_, _, args)
    local UI = UIv3()
    if not UI then print("[NameRP] LimuleLib v3 absente") return end
    Ouvrir(UI, args[1] or "41st")
end)


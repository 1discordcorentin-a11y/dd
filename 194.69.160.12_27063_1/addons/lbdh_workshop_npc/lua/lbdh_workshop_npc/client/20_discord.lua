-- oink.industries
-- lua source: addons/lbdh_workshop_npc/lua/lbdh_workshop_npc/client/20_discord.lua
--[[ PNJ d'accueil : fenêtre « Discord LBDH », le lien à copier pour qui voit une page blanche dans l'overlay.
     Ouverte par !liendiscord (chat), limule_lbdh_workshop_npc_discord ou lbdh_discord (console).

     Faite avec les composants de LimuleLib v3 : cadre plein écran (voile UI.Colors.Veil, boîte UI.Box), en-tête
     icône dans un rond + titre UI.Font(20, 700) + aide UI.Font(13, 500), champ LimuleUIEntry, deux LimuleUIButton,
     croix LimuleUIIconButton. Le cadre est à nous plutôt qu'un UI.OpenDialog : la fenêtre de la lib écrit son titre
     et son aide en UI.Font(16) et UI.Font(12), hors des tailles sûres en jeu. Rayon S(12) : celui des autres
     fenêtres LBDH (/name, extras). ]]

local A = Limule.GetAddon("lbdh_workshop_npc")
local P = LBDH_PNJ
local UI = Limule.UI    -- UI.Font, UI.DrawIcon… sont lus à l'appel : lbdh_limule3 les enveloppe après ce fichier

local Fenetre

-- Rechargement à chaud (limule_dev 1) : la fenêtre de l'ancien fichier disparaît.
if IsValid(P.FenetreDiscord) then P.FenetreDiscord:Remove() end

-- refaite = true : la fenêtre était déjà ouverte (échelle, résolution, langue ou lien changés) ; ni son ni fondu.
function P.OuvrirDiscord(refaite)
    local url = P.Lien("discord")
    if not url then return end -- adresse invalide dans la configuration : signalé dans Santé
    if IsValid(Fenetre) then Fenetre:Remove() end

    local S = UI.S
    local W, H = S(500), S(218)
    local marge = S(20)

    -- plein écran : le voile couvre le jeu, la boîte est centrée dedans
    local fr = vgui.Create("EditablePanel")
    Fenetre, P.FenetreDiscord = fr, fr
    fr:SetPos(0, 0)
    fr:SetSize(ScrW(), ScrH())
    fr:MakePopup()
    if not refaite then
        fr:SetAlpha(0)
        fr:AlphaTo(255, 0.16, 0)
    end
    local bx, by = math.floor((ScrW() - W) / 2), math.floor((ScrH() - H) / 2)

    function fr.Fermer()
        if not IsValid(fr) or fr.ferme then return end
        fr.ferme = true
        UI.Sound("close")
        fr:AlphaTo(0, 0.12, 0, function() if IsValid(fr) then fr:Remove() end end)
    end

    local croix = vgui.Create("LimuleUIIconButton", fr)
    croix:SetIcon("x", 16)
    croix:SetPos(bx + W - marge - croix:GetWide(), by + marge + S(4))
    croix.noClickSound = true -- le son est celui de la fermeture
    croix.DoClick = fr.Fermer

    local titre, aide, legende = P.T("discord.titre"), P.T("discord.aide"), P.T("discord.lien")
    fr.Paint = function(_, w, h)
        local C = UI.Colors
        local v = C.Veil
        surface.SetDrawColor(v.r, v.g, v.b, v.a)
        surface.DrawRect(0, 0, w, h)

        UI.Box(bx, by, W, H, C.Surface1, C.Line, S(12))

        -- en-tête : icône dans un rond (le bleu du PNJ Discord), titre, aide
        local r = S(18)
        UI.RoundRect(bx + marge, by + marge, r * 2, r * 2, r, UI.Mix(C.Surface1, C.Info, 0.16))
        UI.DrawIcon("discord-logo", bx + marge + r, by + marge + r, 18, C.Info)
        local tx = bx + marge + r * 2 + S(12)
        UI.TextMid(titre, UI.Font(20, 700), tx, by + marge + S(8), C.Text)
        UI.TextMidFit(fr, aide, UI.Font(13, 500), tx, by + marge + S(29),
            bx + W - marge - croix:GetWide() - S(12) - tx, C.Text2)

        UI.TextMid(legende, UI.Font(13, 500), bx + marge + S(2), by + S(86), C.Text3)
    end
    -- un clic sur le voile ne fait rien : la fenêtre se ferme par la croix ou par Échap

    -- le lien : sélectionné d'un clic, jamais abîmé (toute retouche le remet)
    local champ = vgui.Create("LimuleUIEntry", fr)
    champ:SetPos(bx + marge, by + S(102))
    champ:SetSize(W - 2 * marge, S(38))
    champ.entry.LBDH_LangueBrut = true -- une adresse : jamais traduite
    champ:SetValue(url)
    champ.entry:SelectAllOnFocus(true)
    champ.OnChange = function(s, val)
        if val ~= url then s:SetValue(url) end
    end

    local ecart = S(12)
    local bw, bh = math.floor((W - 2 * marge - ecart) / 2), S(38)

    local copier = vgui.Create("LimuleUIButton", fr)
    fr.copier = copier
    copier:SetVariant("secondary")
    copier.noClickSound = true -- le son est celui de la copie
    -- SetLabel et SetIcon recalculent la largeur : la taille est reposée après eux
    local function Libelle(icone, texte)
        copier:SetIcon(icone)
        copier:SetLabel(texte)
        copier:SetSize(bw, bh)
    end
    Libelle("copy", P.T("discord.copier"))
    copier:SetPos(bx + marge, by + H - marge - bh)
    copier.DoClick = function()
        SetClipboardText(url)
        UI.Sound("copy")
        Libelle("check", P.T("discord.copie"))
        timer.Create("lbdh_pnj_discord_copie", 1.5, 1, function()
            if IsValid(copier) then Libelle("copy", P.T("discord.copier")) end
        end)
    end

    local ouvrir = vgui.Create("LimuleUIButton", fr)
    ouvrir:SetVariant("primary")
    ouvrir:SetIcon("arrow-square-out")
    ouvrir:SetLabel(P.T("discord.ouvrir"))
    ouvrir:SetPos(bx + marge + bw + ecart, by + H - marge - bh)
    ouvrir:SetSize(bw, bh)
    ouvrir.DoClick = function() gui.OpenURL(url) end

    -- Filet : si le menu du jeu s'est ouvert quand même (le hook plus bas l'en empêche), on le referme.
    fr.Think = function()
        if gui.IsGameUIVisible() then
            gui.HideGameUI()
            fr.Fermer()
        end
    end

    if not refaite then UI.Sound("open") end
    return fr
end

-- Échap ferme la fenêtre sans ouvrir le menu du jeu, comme les fenêtres de la lib. Pendant le fondu de fermeture,
-- Échap reste bloqué : le menu du jeu ne s'ouvre pas sous la fenêtre qui disparaît.
hook.Add("OnPauseMenuShow", "lbdh_pnj_discord", function()
    if not IsValid(Fenetre) then return end
    if IsValid(UI.Dialog) then return end -- une fenêtre de la lib par-dessus : elle se ferme d'abord
    Fenetre.Fermer()
    return false
end)

--[[ Les tailles, les libellés des boutons et le lien sont posés à l'ouverture : la fenêtre est refaite quand
     l'échelle de l'interface, la résolution, la langue ou la configuration changent. Au tick suivant, une seule
     fois même si plusieurs changent ensemble. Les couleurs sont lues à chaque dessin : rien à refaire au
     changement de thème. ]]
local function Refaire()
    timer.Create("lbdh_pnj_discord_refaire", 0, 1, function()
        if IsValid(Fenetre) and not Fenetre.ferme then P.OuvrirDiscord(true) end
    end)
end
hook.Add("Limule.UI.ScaleChanged", "lbdh_pnj_discord", Refaire)
hook.Add("OnScreenSizeChanged", "lbdh_pnj_discord", Refaire)
hook.Add("Limule.LanguageChanged", "lbdh_pnj_discord", Refaire)
hook.Add("LBDH_LangueChangee", "lbdh_pnj_discord", Refaire)
hook.Add("Limule.ConfigApplied", "lbdh_pnj_discord", function(id)
    if id == "lbdh_workshop_npc" then Refaire() end
end)

A.Net.Receive("discord", function() P.OuvrirDiscord() end)

-- Ancien nom de la commande, côté client (A.Cmd n'existe que sur le serveur) : gardé pour qui la connaît.
concommand.Add("lbdh_discord", function() P.OuvrirDiscord() end)


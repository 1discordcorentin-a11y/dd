-- oink.industries
-- lua source: addons/lbdh_menu_c/lua/lbdh_menu_c/cl_montant.lua
--[[ Menu C : demande de montant (Donner / Jeter de l'argent).
     Mêmes contrôles que improved_admin_system (client/vgui/context.lua:58-99) : chiffres seulement,
     7 caractères au plus, refus si vide, refus en véhicule. Fenêtre de premier niveau : elle survit à C.

     Refaite le 10/11 avec les composants de LimuleLib v3 seulement, sur la recette des autres fenêtres LBDH :
       - panneau plein écran (voile du thème, boîte centrée en UI.RoundRect), en-tête icône dans un rond, titre
         et aide ;
       - le champ est un LimuleUIEntry (cadre, survol, focus et erreur par la lib), l'unité est la monnaie du serveur ;
       - les deux boutons sont des LimuleUIButton (variantes secondary et primary) ;
       - le refus s'écrit en rouge sous le champ (avant : une ligne dans le chat) ;
       - son d'ouverture et de fermeture, Échap par le hook OnPauseMenuShow (retiré à la fermeture).
     Avant : DFrame, DTextEntry et DButton peints à la main. Sans la lib v3, la demande répond dans le chat. ]]

local M = LBDH_MenuC

local MAX_CHIFFRES = 7
local HOOK = "LBDH_MenuC_Montant"

-- Textes des deux usages. Les refus sont ceux d'improved_admin_system, mot pour mot.
local USAGES = {
    [true] = {
        icone = "hand-coins", titre = "Donner de l'argent", aide = "Au joueur que tu vises", bouton = "Donner",
        commande = "say /give ", vide = "Veuillez inclure un nombre pour donner de l'argent",
    },
    [false] = {
        icone = "money-wavy", titre = "Jeter de l'argent", aide = "L'argent tombe au sol devant toi", bouton = "Jeter",
        commande = "say /dropmoney ", vide = "Veuillez inclure un nombre pour jeter de l'argent",
    },
}
local EN_VEHICULE = "Veuillez sortir du véhicule !"

-- Chiffres seulement, MAX_CHIFFRES au plus.
local function Propre(texte)
    return string.sub(string.gsub(tostring(texte or ""), "%D", ""), 1, MAX_CHIFFRES)
end

-- donner = true : /give au joueur visé ; false : /dropmoney au sol. valeur : montant déjà tapé (fenêtre refaite).
-- refaite = true : la fenêtre remplace celle d'avant (écran ou échelle changés), sans fondu ni son d'ouverture.
function M.DemanderMontant(donner, valeur, refaite)
    donner = donner and true or false
    if IsValid(M.FenMontant) then M.FenMontant:Remove() end

    local UI = M.UI()
    if not UI then
        chat.AddText(Color(210, 160, 50), "[Menu C] ", color_white,
            "La fenêtre demande LimuleLib v3. Dans le chat : /give ou /dropmoney suivi du montant.")
        return
    end

    local U = USAGES[donner]
    local S = UI.S
    local W, H = S(400), S(214)
    local marge = S(20)
    local erreur = ""
    local champ

    -- plein écran : le voile couvre le jeu, la boîte est centrée dedans
    local fr = vgui.Create("EditablePanel")
    M.FenMontant = fr
    fr.donner = donner
    fr:SetPos(0, 0)
    fr:SetSize(ScrW(), ScrH())
    fr:MakePopup()
    if not refaite then
        fr:SetAlpha(0)
        fr:AlphaTo(255, 0.16, 0)
    end
    local bx, by = math.floor((ScrW() - W) / 2), math.floor((ScrH() - H) / 2)

    local function Fermer(sansSon)
        if not IsValid(fr) or fr.ferme then return end
        fr.ferme = true
        if not sansSon then UI.Sound("close") end
        fr:AlphaTo(0, 0.12, 0, function() if IsValid(fr) then fr:Remove() end end)
    end
    fr.Fermer = Fermer

    fr.Paint = function(_, w, h)
        local C = UI.Colors
        -- voile : la couleur du thème, à l'opacité des autres menus LBDH
        surface.SetDrawColor(UI.Alpha(C.Veil, 110))
        surface.DrawRect(0, 0, w, h)

        UI.RoundRect(bx, by, W, H, S(12), C.Line)
        UI.RoundRect(bx + 1, by + 1, W - 2, H - 2, S(12) - 1, C.Surface1)

        -- en-tête : icône dans un rond, titre, aide
        local r = S(18)
        UI.RoundRect(bx + marge, by + marge, r * 2, r * 2, r, UI.Mix(C.Surface1, C.Accent, 0.16))
        UI.DrawIcon(U.icone, bx + marge + r, by + marge + r, 18, C.Accent)
        local tx = bx + marge + r * 2 + S(12)
        UI.TextMid(U.titre, UI.Font(20, 700), tx, by + marge + S(8), C.Text)
        UI.TextMid(U.aide, UI.Font(13, 500), tx, by + marge + S(29), C.Text2)

        -- refus sous le champ
        if erreur ~= "" then
            UI.TextMidFit(fr, erreur, UI.Font(13, 500), bx + marge + S(2), by + S(130), W - 2 * marge - S(4), C.Bad)
        end
    end
    -- un clic sur le voile ne fait rien : la fenêtre se ferme par ses boutons ou par Échap

    champ = vgui.Create("LimuleUIEntry", fr)
    champ:SetPos(bx + marge, by + S(78))
    champ:SetSize(W - 2 * marge, S(38))
    --[[ « Montant » reste écrit tant que le champ est vide. Le texte d'attente de la lib s'efface dès que le champ
         a le focus, et celui-ci l'a dès l'ouverture : il est dessiné ici, à la place du premier caractère. ]]
    champ.PaintOver = function(s, _, h)
        if s:GetValue() ~= "" then return end
        UI.TextMid("Montant", UI.Font(13, 500), S(11), h / 2, UI.Colors.Text3)
    end
    local cfg = GAMEMODE and GAMEMODE.Config
    if cfg and isstring(cfg.currency) and cfg.currency ~= "" then champ:SetUnit(cfg.currency) end
    champ.entry.LBDH_LangueBrut = true -- des chiffres : jamais traduits
    --[[ Une touche qui n'est pas un chiffre, ou un huitième chiffre, est refusée (vrai = refus). Un chiffre tapé
         sur une sélection la remplace : il passe même à 7 chiffres, et OnChange recoupe s'il le faut. ]]
    champ.entry.AllowInput = function(e, car)
        if not string.find(car, "^%d$") then return true end
        if #e:GetValue() < MAX_CHIFFRES then return false end
        if isfunction(e.GetSelectedTextRange) then
            local debut, fin = e:GetSelectedTextRange()
            if debut and fin and debut ~= fin then return false end
        end
        return true
    end
    -- un texte collé passe par ici : il est nettoyé de la même façon
    champ.OnChange = function(s, v)
        local propre = Propre(v)
        if propre ~= v then
            s:SetValue(propre)
            s.entry:SetCaretPos(#propre)
        end
        if erreur ~= "" then
            erreur = ""
            s:SetError(false)
        end
    end
    fr.champ = champ

    local function Refuser(texte)
        erreur = texte
        champ:SetError(true)
        UI.Sound("error")
    end

    local function Valider()
        if not IsValid(fr) or fr.ferme then return end
        local t = Propre(champ:GetValue())
        if #t <= 0 or not tonumber(t) then return Refuser(U.vide) end
        local ply = LocalPlayer()
        if not IsValid(ply) then return end
        if ply:InVehicle() then return Refuser(EN_VEHICULE) end
        ply:ConCommand(U.commande .. t)
        UI.Sound("success")
        Fermer(true)
    end
    fr.Valider = Valider
    champ.noEnterSound = true
    champ.OnEnter = Valider

    local ecart = S(12)
    local bw, bh = math.floor((W - 2 * marge - ecart) / 2), S(38)
    local annuler = vgui.Create("LimuleUIButton", fr)
    annuler:SetVariant("secondary")
    annuler:SetLabel("Annuler")
    annuler:SetPos(bx + marge, by + H - marge - bh)
    annuler:SetSize(bw, bh)
    annuler.DoClick = function() Fermer() end

    local ok = vgui.Create("LimuleUIButton", fr)
    ok:SetVariant("primary")
    ok:SetIcon("check")
    ok:SetLabel(U.bouton)
    ok:SetPos(bx + marge + bw + ecart, by + H - marge - bh)
    ok:SetSize(bw, bh)
    ok.noClickSound = true -- le son dit si la demande part (success) ou non (error)
    ok.DoClick = Valider

    --[[ Échap : le menu du jeu ne s'ouvre pas, la fenêtre se ferme sans rien envoyer (comme les fenêtres de la
         lib). Le hook ne vit que le temps de la fenêtre, fondu de fermeture compris. ]]
    hook.Add("OnPauseMenuShow", HOOK, function()
        if not IsValid(fr) then
            hook.Remove("OnPauseMenuShow", HOOK)
            return
        end
        Fermer()
        return false
    end)
    fr.OnRemove = function()
        if M.FenMontant == fr then
            M.FenMontant = nil
            hook.Remove("OnPauseMenuShow", HOOK)
        end
    end

    if isstring(valeur) and valeur ~= "" then champ:SetValue(Propre(valeur)) end
    champ:Focus()
    if not refaite then UI.Sound("open") end
    return fr
end

--[[ L'échelle de l'interface ou la taille de l'écran change : la fenêtre se refait à la bonne taille, le montant
     tapé est gardé. Les deux hooks sont nécessaires : une largeur d'écran qui change seule ne touche pas à
     l'échelle (elle suit la hauteur), donc Limule.UI.ScaleChanged ne part pas. S'ils partent tous les deux,
     la fenêtre n'est refaite qu'une fois (fr.refaire). ]]
local function Refaire()
    local fr = M.FenMontant
    if not IsValid(fr) or fr.ferme or fr.refaire then return end
    fr.refaire = true
    local donner, valeur = fr.donner, IsValid(fr.champ) and fr.champ:GetValue() or ""
    timer.Simple(0, function()
        if IsValid(M.FenMontant) and M.FenMontant == fr then M.DemanderMontant(donner, valeur, true) end
    end)
end
hook.Add("Limule.UI.ScaleChanged", HOOK, Refaire)
hook.Add("OnScreenSizeChanged", HOOK, Refaire)


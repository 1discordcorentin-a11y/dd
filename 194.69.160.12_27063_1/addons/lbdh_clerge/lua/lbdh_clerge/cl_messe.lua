-- oink.industries
-- lua source: addons/lbdh_clerge/lua/lbdh_clerge/cl_messe.lua
--[[---------------------------------------------------------------------------
    LBDH Clergé · panneau du célébrant (client)
    ---------------------------------------------------------------------------
    Panneau compact sur la droite de l'écran. Le clavier reste au jeu : le
    prêtre marche, et surtout PARLE au micro pendant le sermon ; seule la
    souris sert au panneau. Fermer le panneau n'arrête pas la messe (touche E
    sur le missel pour le rouvrir).

    Refait le 10/11 avec LimuleLib v3 : panneau de côté de K.Fenetre
    (cl_theme.lua, sans voile : l'autel reste visible), boutons LimuleUIButton,
    contenu dans un LimuleUIScroll, formulaires et lectures en lignes à deux
    textes, jauge des étapes en UI.RoundRect, « Interrompre la messe ? » par
    UI.Confirm (avant : Derma_Query). Casse normale ; le latin est teinté par
    l'accent. Même disposition ; le nom de la paroisse est passé dans l'en-tête.
-----------------------------------------------------------------------------]]

local L = LBDH_Clerge
local K = L.UI

local etat = { missel = nil }

local function action(nom, arg)
    if not IsValid(etat.missel) then return end
    net.Start("lbdh_clerge_messe_action")
        net.WriteEntity(etat.missel)
        net.WriteString(nom)
        net.WriteString(arg or "")
    net.SendToServer()
end

local function duree(s)
    s = math.max(0, math.floor(s))
    return string.format("%d:%02d", math.floor(s / 60), s % 60)
end

-- Le latin : le texte du thème tiré vers l'accent.
local function latin(UI)
    return function(Co) return UI.Mix(Co.Text, Co.Accent, 0.4) end
end

--[[---------------------------------------------------------------------------
    CONTENU
    corps : zone qui défile ; pied : boutons fixes du bas ; largeur : celle du texte.
-----------------------------------------------------------------------------]]

-- Avant la messe : annoncer, choisir le formulaire.
local function vueAccueil(UI, corps, largeur)
    local S = UI.S
    local s = etat

    if s.repos > 0 then
        local r = vgui.Create("Panel", corps)
        r:Dock(TOP)
        r:SetTall(S(24))
        r.Paint = function(p, _, h)
            local reste = s.finRepos - CurTime()
            UI.TextMidFit(p, reste > 0 and ("Une messe vient d'être dite ici : prochaine dans " .. duree(reste)) or "Le missel est prêt.",
                UI.Font(13, 500), 0, h / 2, largeur, UI.Colors.Text3)
        end
    end

    local ann = K.Bouton(UI, corps, "Annoncer la messe au village", "secondary", "megaphone", nil, S(40))
    ann:Dock(TOP)
    ann:DockMargin(0, S(6), 0, S(14))
    ann.DoClick = function() action("annoncer") end
    local penser = ann.Think
    ann.Think = function(b)
        local reste = s.finAnnonce - CurTime()
        if b:IsEnabled() ~= (reste <= 0) then b:SetEnabled(reste <= 0) end
        K.Libelle(b, reste > 0 and ("Nouvelle annonce dans " .. duree(reste)) or "Annoncer la messe au village")
        if penser then penser(b) end
    end

    K.Section(UI, corps, "Commencer la messe")

    for _, id in ipairs(L.OrdreMesses) do
        local f = L.Messes[id]
        K.LigneChoix(UI, corps, {
            titre = f.nom, detail = f.aide .. " · " .. #f.etapes .. " étapes", haut = 62, -- sans icône : la description est longue
            clic = function() action("commencer", id) end,
        })
    end

    K.Texte(UI, corps, "Les fidèles restés jusqu'au bout d'une messe complète (" .. math.floor(L.Config.Messe.DureeMin / 60)
        .. " min au moins) reçoivent " .. L.Config.Messe.Recompense .. " $.", 13, 500, "Text3", largeur):DockMargin(0, S(4), 0, 0)
end

-- Pendant la messe, pour le célébrant.
local function vueCelebrant(UI, corps, pied, largeur)
    local S = UI.S
    local s = etat
    local f = L.Messes[s.formulaire]
    if not f then return end
    local e = f.etapes[s.etape]
    if not e then return end

    local haut = vgui.Create("Panel", corps)
    haut:Dock(TOP)
    haut:SetTall(S(56))
    haut.Paint = function(p, w)
        local Co = UI.Colors
        local f13 = UI.Font(13, 500)
        local ecoule = s.ecoule + (CurTime() - s.recu)
        local dw = UI.TextMid(duree(ecoule) .. " · " .. s.fideles .. " fidèle(s)", f13, w, S(9), Co.Text3, TEXT_ALIGN_RIGHT)
        UI.TextMidFit(p, f.nom, UI.Font(13, 700), 0, S(9), w - dw - S(12), Co.Accent)

        -- jauge des étapes
        local by, bh = S(22), S(6)
        UI.RoundRect(0, by, w, bh, bh / 2, Co.Surface3)
        UI.RoundRect(0, by, math.max(bh, math.floor(w * s.etape / #f.etapes)), bh, bh / 2, Co.Accent)

        local manque = L.Config.Messe.DureeMin - ecoule
        local info = manque > 0 and ("Messe complète dans " .. duree(manque)) or "Durée suffisante pour une messe complète"
        UI.TextMidFit(p, info, f13, 0, S(44), w, manque > 0 and Co.Text3 or Co.Ok)
    end

    K.Texte(UI, corps, s.etape .. ". " .. e.titre, 20, 700, "Text", largeur):DockMargin(0, S(8), 0, S(6))
    if e.la ~= "" then K.Texte(UI, corps, e.la, 14, 600, latin(UI), largeur):DockMargin(0, 0, 0, S(6)) end
    K.Texte(UI, corps, e.fr, 13, 500, "Text2", largeur):DockMargin(0, 0, 0, S(12))

    if e.lecture then
        K.Section(UI, corps, s.lue and "Lecture faite" or "Choisir la lecture")
        for i, lec in ipairs(f.lectures[e.lecture] or {}) do
            local b = K.LigneChoix(UI, corps, {
                titre = L.Bible.Reference(lec[1], lec[2], lec[3], lec[4]), detail = lec[5], haut = 54,
                clic = function() action("lecture", tostring(i)) end,
            })
            b:SetEnabled(not s.lue)
        end
    elseif e.libre then
        K.Texte(UI, corps, "Parlez à l'assemblée (micro). Passez à l'étape suivante quand vous avez fini.",
            13, 500, "Text3", largeur)
    end

    -- Navigation, en bas
    local pw, bh = pied:GetWide(), S(38)
    local derniere = s.etape >= #f.etapes
    local suivant = K.Bouton(UI, pied, derniere and "Terminer la messe" or "Étape suivante  ›", "primary", nil, pw, bh)
    suivant:SetPos(0, pied:GetTall() - bh * 2 - S(8))
    suivant.DoClick = function() action(derniere and "terminer" or "suivante") end

    local demi = math.floor((pw - S(8)) / 2)
    local prec = K.Bouton(UI, pied, "‹  Précédente", "secondary", nil, demi, bh)
    prec:SetPos(0, pied:GetTall() - bh)
    prec:SetEnabled(s.etape > 1)
    prec.DoClick = function() action("precedente") end

    local stop = K.BoutonRouge(UI, K.Bouton(UI, pied, "Interrompre", "secondary", nil, demi, bh))
    stop:SetPos(pw - demi, pied:GetTall() - bh)
    stop.DoClick = function()
        UI.Confirm({
            kind = "warn",
            title = K.Tr("Messe"),
            text = K.Tr("Interrompre la messe ? Personne ne sera récompensé."),
            confirm = K.Tr("Interrompre"),
            cancel = K.Tr("Continuer"),
            guard = false,
            onConfirm = function() action("abandonner") end,
        })
    end
end

-- Un autre prêtre célèbre.
local function vueAutre(UI, corps, largeur)
    local S = UI.S
    K.Texte(UI, corps, "La messe est célébrée par " .. (IsValid(etat.celebrant) and etat.celebrant:Nick() or "un autre prêtre") .. ".",
        14, 500, "Text", largeur)
    if LocalPlayer():IsAdmin() then
        local b = K.BoutonRouge(UI, K.Bouton(UI, corps, "Interrompre (admin)", "secondary", nil, nil, S(38)))
        b:Dock(TOP)
        b:DockMargin(0, S(12), 0, 0)
        b.DoClick = function() action("abandonner") end
    end
end

local function reconstruire()
    local fr = K.Ouvertes.Missel
    if not IsValid(fr) or fr.ferme then return end
    local UI = K.v3()
    if not UI then return end
    local S = UI.S

    local celebrant = etat.session and etat.celebrant == LocalPlayer()
    local piedH = celebrant and (S(38) * 2 + S(8)) or 0
    local x, y, w = fr.bx + fr.pad, fr.hautY, fr.W - 2 * fr.pad
    local bas = fr.by + fr.H - fr.pad

    if IsValid(fr.corps) then fr.corps:Remove() end
    if IsValid(fr.pied) then fr.pied:Remove() end

    fr.corps = vgui.Create("LimuleUIScroll", fr)
    fr.corps:SetPos(x, y)
    fr.corps:SetSize(w, bas - piedH - (celebrant and S(12) or 0) - y)

    fr.pied = vgui.Create("Panel", fr)
    fr.pied:SetPos(x, bas - piedH)
    fr.pied:SetSize(w, piedH)

    fr.construit = true
    local largeur = w - S(10) -- barre de défilement

    if not etat.session then
        vueAccueil(UI, fr.corps, largeur)
    elseif celebrant then
        vueCelebrant(UI, fr.corps, fr.pied, largeur)
    else
        vueAutre(UI, fr.corps, largeur)
    end
end

--[[---------------------------------------------------------------------------
    FENÊTRE
-----------------------------------------------------------------------------]]

local function ouvrir()
    local UI = K.v3()
    if not UI then return K.SansLib() end

    K.Fenetre(UI, {
        cle = "Missel", w = 430, h = 640, cote = true,
        icone = "book-open-text", titre = "Missel d'autel", aide = K.Paroisse(),
        refaire = function()
            local construit = IsValid(K.Ouvertes.Missel) and K.Ouvertes.Missel.construit
            ouvrir()
            if construit then reconstruire() end
        end,
        -- Loin du missel (au-delà de l'assemblée), le panneau se ferme.
        penser = function(s)
            if not IsValid(etat.missel) then s.Fermer() return end
            local r = L.Config.Messe.Rayon + 200
            if LocalPlayer():GetPos():DistToSqr(etat.missel:GetPos()) > r * r then s.Fermer() end
        end,
    })
end

net.Receive("lbdh_clerge_messe_ouvrir", function()
    etat.missel = net.ReadEntity()
    ouvrir()
end)

net.Receive("lbdh_clerge_messe_etat", function()
    local missel = net.ReadEntity()
    local session = net.ReadBool()

    local s = { missel = missel, session = session, recu = CurTime() }
    if session then
        s.celebrant  = net.ReadEntity()
        s.formulaire = net.ReadString()
        s.etape      = net.ReadUInt(6)
        s.ecoule     = net.ReadUInt(16)
        s.fideles    = net.ReadUInt(8)
        s.vues       = net.ReadUInt(6)
        s.lue        = net.ReadBool()
    end
    s.repos    = net.ReadFloat()
    s.finRepos = CurTime() + s.repos
    s.finAnnonce = CurTime() + net.ReadFloat()

    local fr = K.Ouvertes.Missel
    local ouvert = IsValid(fr) and not fr.ferme
    if missel ~= etat.missel and ouvert then return end

    -- Même étape, même état : on ne reconstruit pas (le relevé de présence
    -- arrive toutes les 15 s, il ne doit pas faire clignoter le panneau).
    -- Un panneau tout juste rouvert est vide : il se construit toujours.
    local memeVue = ouvert and fr.construit and etat.session == s.session and etat.etape == s.etape
        and etat.lue == s.lue and etat.formulaire == s.formulaire and etat.celebrant == s.celebrant

    if memeVue then
        -- Mise à jour en place : les panneaux déjà construits lisent `etat`.
        for k, v in pairs(s) do etat[k] = v end
    else
        etat = s
        reconstruire()
    end
end)


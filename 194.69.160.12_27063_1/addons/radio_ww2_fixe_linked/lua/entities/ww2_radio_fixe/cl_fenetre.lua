-- oink.industries
-- lua source: addons/radio_ww2_fixe_linked/lua/entities/ww2_radio_fixe/cl_fenetre.lua
--[[ Poste radio fixe — fenêtre de réglage (touche E sur le poste). CLIENT. Inclus par cl_init.lua.

     Refaite le 10/11 avec les composants de LimuleLib v3 seulement (sa demande : « il faut les refaire avec la
     lib v3, pas simplement les convertir ») :
       - les boutons sont des LimuleUIButton, la croix un LimuleUIIconButton, les deux champs des LimuleUIEntry,
         l'interrupteur du staff un LimuleUIToggle ;
       - le cadre, les cartes, le cadran, l'oscillo et les textes sont dessinés par UI.RoundRect, UI.Rect,
         UI.DrawIcon et UI.TextMid, couleurs lues dans UI.Colors au dessin, tailles en UI.S, polices en UI.Font
         aux tailles sûres (13, 14, 20, 24), sans capitales ;
       - le refus passe par Limule.Notify.Show ; son d'ouverture et de fermeture ; Échap ferme la fenêtre par
         OnPauseMenuShow (retiré à la fermeture).
     Avant : fenêtre, boutons, champs et interrupteur de l'ancienne lib (LimuleLib v2) avec un repli en Derma,
     polices créées ici, libellés en capitales. Sans la lib v3, le poste répond dans le chat.

     Même disposition qu'avant. À gauche « Accord de la bande » : la fréquence en cours de réglage, le rappel de
     celle du poste, le cadran (on le glisse à la souris ou on tourne la molette ; les fréquences de la portative
     et du véhicule du joueur y sont repérées), les six pas, la saisie exacte, les deux boutons de calage et le
     bouton qui règle le poste. À droite « État du poste » : nom, alimentation, fréquence, combiné, l'oscillo qui
     s'anime quand on émet, le bouton du combiné, et pour le staff le nom du poste et son interrupteur.

     Le poste ne bouge qu'à la validation. Rien n'est décidé ici : le serveur revérifie la distance, le chantier
     et le rang (nom et alimentation réservés au staff). ]]

local M = WW2FixedRadio
local ChanToFreq, FreqToChan, FmtChan = M.ChanToFreq, M.FreqToChan, M.FmtChan
local CHAN_MIN, CHAN_MAX, FREQ_MIN, FREQ_MAX = M.CHAN_MIN, M.CHAN_MAX, M.FREQ_MIN, M.FREQ_MAX

local DIAL_SPAN = 80        -- canaux visibles d'un bord à l'autre du cadran (0.80 MHz)
local DELAI_REGLAGE = 1.1   -- le serveur ignore un deuxième réglage dans la seconde
local DELAI_COMBINE = 0.6   -- et une deuxième prise du combiné dans la demi-seconde
local NOM_MAX = 32          -- octets gardés par le serveur pour le nom du poste

-- Pas d'accord fin, en canaux (un canal = 0.01 MHz).
local PAS = { { -100, "-1.00" }, { -10, "-0.10" }, { -1, "-0.01" }, { 1, "+0.01" }, { 10, "+0.10" }, { 100, "+1.00" } }

--[[ Cadran d'accord. Bande graduée qui défile sous un curseur fixe : glisser à la souris balaye la bande, la
     molette avance de 0.01 MHz. lire / ecrire travaillent en canal entier (1 à 999) ; reperes() rend les
     fréquences des autres radios du joueur : { canal, libelle, couleur (nom dans UI.Colors) }. ]]
local function Cadran(UI, parent, lire, ecrire, reperes)
    local S = UI.S
    local p = vgui.Create("Panel", parent)
    p:SetCursor("sizewe")
    p:SetMouseInputEnabled(true) -- indispensable pour le glissement et la molette

    p.Paint = function(_, w, h)
        local C = UI.Colors
        local canal = lire()
        local pas = w / DIAL_SPAN
        local cx = math.floor(w / 2)
        local demi = math.ceil(DIAL_SPAN / 2)
        local hautY, baseY = S(24), h - S(28)
        local police = UI.Font(13, 500)

        UI.RoundRect(0, 0, w, h, S(8), C.Line)
        UI.RoundRect(1, 1, w - 2, h - 2, S(8) - 1, C.Surface1)

        for i = math.max(canal - demi, CHAN_MIN), math.min(canal + demi, CHAN_MAX) do
            local x = math.Round(cx + (i - canal) * pas)
            -- atténuation vers les bords : la bande se fond dans le cadre
            local bord = math.Clamp(1 - (math.abs(x - cx) / (w * 0.5) - 0.55) / 0.45, 0, 1)
            if bord > 0 then
                local grand = i % 10 == 0
                local th = grand and S(40) or (i % 5 == 0 and S(26) or S(14))
                UI.Rect(x, baseY - th, 1, th, UI.Alpha(grand and C.Text2 or C.Text3, (grand and 255 or 170) * bord))
                if grand then
                    UI.TextMid(string.format("%.1f", ChanToFreq(i)), police, x, baseY + S(14),
                        UI.Alpha(C.Text2, 255 * bord), TEXT_ALIGN_CENTER)
                end
            end
        end

        -- repères des autres radios du joueur (portative, véhicule) : un trait et son nom au-dessus
        local gras = UI.Font(13, 600)
        for _, r in ipairs(reperes()) do
            local dx = (r.canal - canal) * pas
            if math.abs(dx) <= w * 0.5 - S(6) then
                local x = math.Round(cx + dx)
                local col = C[r.couleur] or C.Text
                UI.RoundRect(x - 1, hautY, 2, baseY - hautY, 1, col)
                -- le nom ne sort pas du cadran quand le repère est près d'un bord
                local demiNom = math.ceil(UI.TextW(r.libelle, gras) / 2) + S(8)
                UI.TextMid(r.libelle, gras, math.Clamp(x, demiNom, w - demiNom), S(13), col, TEXT_ALIGN_CENTER)
            end
        end

        -- curseur fixe au milieu
        UI.RoundRect(cx - 1, hautY + S(6), 2, baseY - hautY - S(4), 1, C.Accent)
        UI.DrawIcon("caret-down", cx, hautY + S(4), 14, C.Accent, "fill")
    end

    p.OnMousePressed = function(s, code)
        if code ~= MOUSE_LEFT then return end
        s.glisse = true
        s.departX = s:CursorPos()
        s.departCanal = lire()
        s:MouseCapture(true)
    end

    p.OnMouseReleased = function(s)
        if not s.glisse then return end
        s.glisse = false
        s:MouseCapture(false)
    end

    p.Think = function(s)
        if not s.glisse then return end
        if not input.IsMouseDown(MOUSE_LEFT) then s:OnMouseReleased() return end
        local dx = s:CursorPos() - (s.departX or 0)
        ecrire(s.departCanal + math.Round(dx / (s:GetWide() / DIAL_SPAN)))
    end

    p.OnMouseWheeled = function(_, delta)
        ecrire(lire() + delta)
        return true
    end

    return p
end

--[[ Ouvre la fenêtre du poste ent. garde : l'état d'une fenêtre qu'on refait à une autre échelle (fréquence en
     cours de réglage, nom et interrupteur du staff pas encore enregistrés) ; sans lui, elle s'ouvre comme la
     première fois. ]]
function M.Ouvrir(ent, garde)
    if not IsValid(ent) then return end
    if IsValid(M.Fenetre) then M.Fenetre:Remove() end

    local UI = M.UIv3(true)
    if not UI then
        chat.AddText(Color(210, 160, 50), "[Radio] ", color_white, "Le réglage du poste demande LimuleLib v3.")
        return
    end

    local S = UI.S
    local ply = LocalPlayer()
    local staff = ply:IsAdmin() -- affichage seulement : le serveur revérifie le rang

    --[[ État du poste, relu à chaque image tant que le poste existe : l'entité réplique tout (NetworkVar et
         NWEntity), la fenêtre se met à jour seule après un réglage. Le dessin ne lit que cette table : il ne
         plante pas pendant le fondu de fermeture si le poste vient d'être retiré. ]]
    local etat = { canal = CHAN_MIN, allume = false, nom = "", tenu = false }
    local function Lire()
        if not IsValid(ent) then return false end
        etat.canal = ent:GetRadioChannel()
        etat.allume = ent:GetPowered()
        etat.nom = ent:GetRadioName()
        etat.tenu = ply:GetNWEntity("WW2FixedRadioUsing") == ent
        return true
    end
    Lire()

    -- Canal en cours de réglage (le poste ne bouge qu'à la validation).
    local voulu = math.Clamp(math.Round(tonumber(garde and garde.voulu) or etat.canal), CHAN_MIN, CHAN_MAX)
    local montre = voulu            -- canal écrit dans le champ de saisie
    local reglageA, envoiPar = -10, nil
    local combineA = -10
    local onde = 0

    local function Choisir(canal)
        voulu = math.Clamp(math.Round(canal), CHAN_MIN, CHAN_MAX)
    end

    local function Reperes()
        local r = {}
        local p = M.GetOwnMobileChannel()
        if p then r[#r + 1] = { canal = p, libelle = "Portative", couleur = "Ok" } end
        local v = M.GetOwnVehicleChannel()
        if v then r[#r + 1] = { canal = v, libelle = "Véhicule", couleur = "Info" } end
        return r
    end

    ---------------------------------------------------------------------------
    -- Géométrie : en-tête, carte de gauche (accord), carte de droite (état)
    ---------------------------------------------------------------------------

    local pad, ecart, m = S(20), S(12), S(16)
    local W, carteH = S(900), S(480)
    local H = S(76) + carteH + pad
    local bx, by = math.floor((ScrW() - W) / 2), math.floor((ScrH() - H) / 2)
    local hautY = by + S(76)
    local droiteW = S(328)
    local gaucheW = W - 2 * pad - ecart - droiteW
    local gx = bx + pad
    local dx = gx + gaucheW + ecart
    local lx, lw = gx + m, gaucheW - 2 * m
    local rx, rw = dx + m, droiteW - 2 * m

    -- carte de droite : le bloc du staff, en bas, remonte le bouton du combiné et raccourcit l'oscillo
    local staffH, combineH = S(152), S(38)
    local staffY = hautY + carteH - m - staffH
    local combineY = (staff and (staffY - S(12)) or (hautY + carteH - m)) - combineH
    local oscY = hautY + S(170)
    local oscH = math.min(combineY - S(28) - oscY, S(190))

    -- plein écran : le voile couvre le jeu, la boîte est centrée dedans
    local fr = vgui.Create("EditablePanel")
    M.Fenetre = fr
    fr.poste = ent
    fr:SetPos(0, 0)
    fr:SetSize(ScrW(), ScrH())
    fr:MakePopup()
    fr:SetAlpha(0)
    fr:AlphaTo(255, 0.16, 0)

    local function Nettoyer()
        if M.Fenetre ~= fr then return end
        hook.Remove("OnPauseMenuShow", "WW2FixedRadio_Fenetre")
        M.Fenetre = nil
    end

    local function Fermer()
        if not IsValid(fr) or fr.ferme then return end
        fr.ferme = true
        UI.Sound("close")
        fr:AlphaTo(0, 0.12, 0, function() if IsValid(fr) then fr:Remove() end end)
    end
    fr.Fermer = Fermer
    -- retirée autrement que par Fermer (nettoyage des panneaux, rechargement) : même ménage
    fr.OnRemove = Nettoyer

    --[[ Échap : le menu du jeu ne s'ouvre pas, la fenêtre se ferme. Retenu aussi pendant le fondu de fermeture ;
         le hook est retiré quand la fenêtre l'est. ]]
    hook.Add("OnPauseMenuShow", "WW2FixedRadio_Fenetre", function()
        if not IsValid(fr) then return end
        Fermer()
        return false
    end)

    local function Carte(C, x, y, w, h)
        UI.RoundRect(x, y, w, h, S(10), C.Line)
        UI.RoundRect(x + 1, y + 1, w - 2, h - 2, S(10) - 1, C.Surface2)
    end

    -- Ligne d'état de la carte de droite : libellé à gauche, valeur à droite, filet dessous.
    local function Rangee(C, y, libelle, valeur, couleur)
        UI.TextMid(libelle, UI.Font(13, 500), rx, y, C.Text3)
        UI.TextMid(valeur, UI.Font(14, 700), rx + rw, y, couleur, TEXT_ALIGN_RIGHT)
        UI.Rect(rx, y + S(14), rw, 1, C.Line)
    end

    fr.Paint = function(_, w, h)
        local C = UI.Colors
        local f13, f14g = UI.Font(13, 500), UI.Font(14, 700)
        -- voile : la couleur du thème, à l'opacité des autres menus LBDH (celle de la lib est plus dense)
        surface.SetDrawColor(UI.Alpha(C.Veil, 110))
        surface.DrawRect(0, 0, w, h)

        UI.RoundRect(bx, by, W, H, S(12), C.Line)
        UI.RoundRect(bx + 1, by + 1, W - 2, H - 2, S(12) - 1, C.Surface1)

        -- en-tête : icône dans un rond, titre, aide
        local r = S(18)
        UI.RoundRect(bx + pad, by + pad, r * 2, r * 2, r, UI.Mix(C.Surface1, C.Accent, 0.16))
        UI.DrawIcon("radio", bx + pad + r, by + pad + r, 18, C.Accent)
        local tx = bx + pad + r * 2 + S(12)
        UI.TextMid("Poste radio fixe", UI.Font(20, 700), tx, by + pad + S(8), C.Text)
        UI.TextMid("Glisse le cadran ou tourne la molette, puis règle le poste", f13, tx, by + pad + S(29), C.Text2)

        -- carte de gauche : fréquence en cours de réglage, rappel de celle du poste
        Carte(C, gx, hautY, gaucheW, carteH)
        UI.TextMid("Accord de la bande", f14g, lx, hautY + S(22), C.Text)
        local cy = hautY + S(58)
        local lf = UI.TextMid(FmtChan(voulu), UI.Font(24, 700), lx, cy, C.Accent)
        UI.TextMid("MHz", UI.Font(14, 600), lx + lf + S(8), cy + S(3), C.Text2)

        local cale = voulu == etat.canal
        local col = cale and C.Ok or C.Warn
        local lt = UI.TextMid(cale and "Poste calé sur cette fréquence"
            or string.format("Poste encore sur %s MHz", FmtChan(etat.canal)), f13, lx + lw, cy, col, TEXT_ALIGN_RIGHT)
        UI.DrawIcon(cale and "check-circle" or "warning", lx + lw - lt - S(13), cy, 14, col)

        -- carte de droite : nom, trois lignes d'état, oscillo
        Carte(C, dx, hautY, droiteW, carteH)
        UI.TextMid("État du poste", f14g, rx, hautY + S(22), C.Text)
        UI.TextMidFit(fr, etat.nom ~= "" and etat.nom or M.NOM_DEFAUT, UI.Font(20, 700), rx, hautY + S(52), rw, C.Text)

        Rangee(C, hautY + S(86), "Alimentation", etat.allume and "En ligne" or "Hors service",
            etat.allume and C.Ok or C.Bad)
        Rangee(C, hautY + S(114), "Fréquence", FmtChan(etat.canal) .. " MHz", C.Accent)
        Rangee(C, hautY + S(142), "Combiné", etat.tenu and "En main" or "Raccroché", etat.tenu and C.Ok or C.Text2)

        -- oscillo : s'anime quand on émet réellement depuis ce poste
        local parle = etat.tenu and etat.allume and ply:IsSpeaking()
        onde = onde + FrameTime() * (parle and 9 or 2.5)
        UI.RoundRect(rx, oscY, rw, oscH, S(8), C.Line)
        UI.RoundRect(rx + 1, oscY + 1, rw - 2, oscH - 2, S(8) - 1, C.Surface1)
        M.Onde(rx + S(8), oscY + oscH / 2, rw - S(16), parle and oscH * 0.36 or oscH * 0.08, onde, 0.16, parle,
            UI.Alpha(parle and C.Accent or C.Text3, parle and 255 or 150), math.max(1, S(2)))
        UI.TextMid(parle and "Transmission en cours" or (etat.tenu and "Prêt à émettre" or "En écoute"),
            UI.Font(13, 600), rx + math.floor(rw / 2), oscY + oscH + S(14), parle and C.Accent or C.Text3,
            TEXT_ALIGN_CENTER)

        -- bloc du staff : nom du poste et interrupteur
        if staff then
            UI.RoundRect(rx, staffY, rw, staffH, S(8), UI.Mix(C.Line, C.Accent, 0.45))
            UI.RoundRect(rx + 1, staffY + 1, rw - 2, staffH - 2, S(8) - 1, C.Surface1)
            UI.DrawIcon("shield-star", rx + S(12) + S(7), staffY + S(18), 14, C.Accent)
            UI.TextMid("Réglages staff", UI.Font(13, 600), rx + S(12) + S(22), staffY + S(18), C.Text2)
            UI.TextMid("Alimentation", f13, rx + S(12), staffY + S(87), C.Text3)
        end
    end
    -- un clic sur le voile ne fait rien : la fenêtre se ferme par sa croix ou par Échap

    local croix = vgui.Create("LimuleUIIconButton", fr)
    croix:SetIcon("x", 16)
    croix:SetPos(bx + W - pad - croix:GetWide(), by + pad + S(4))
    croix.DoClick = Fermer

    -- SetLabel et SetIcon remettent un bouton à la largeur de son libellé : on lui rend sa taille.
    local function Bouton(variante, icone, x, y, w, h)
        local b = vgui.Create("LimuleUIButton", fr)
        b:SetVariant(variante)
        if icone then b:SetIcon(icone) end
        b:SetPos(x, y)
        b:SetSize(w, h)
        b.lw, b.lh = w, h
        return b
    end
    local function Libelle(b, texte, actif)
        if b.texte ~= texte then
            b.texte = texte
            b:SetLabel(texte)
            b:SetSize(b.lw, b.lh)
        end
        if b:IsEnabled() ~= actif then b:SetEnabled(actif) end
    end

    ---------------------------------------------------------------------------
    -- Carte de gauche : cadran, pas, saisie, calages, réglage
    ---------------------------------------------------------------------------

    local cadran = Cadran(UI, fr, function() return voulu end, Choisir, Reperes)
    cadran:SetPos(lx, hautY + S(84))
    cadran:SetSize(lw, S(160))

    local trou = S(8)
    local pasW = math.floor((lw - trou * (#PAS - 1)) / #PAS)
    for i, def in ipairs(PAS) do
        -- le dernier bouton finit pile sur le bord droit du cadran
        local x = lx + (i - 1) * (pasW + trou)
        local b = Bouton("secondary", nil, x, hautY + S(256), i == #PAS and (lx + lw - x) or pasW, S(34))
        Libelle(b, def[2], true)
        b.DoClick = function() Choisir(voulu + def[1]) end
    end

    -- Saisie exacte : Entrée valide ; le point ou la virgule sont acceptés.
    local champW = S(140)
    local champ = vgui.Create("LimuleUIEntry", fr)
    champ:SetPos(lx, hautY + S(300))
    champ:SetSize(champW, S(34))
    champ:SetUnit("MHz")
    champ:SetValue(FmtChan(voulu))
    champ.noEnterSound = true

    --[[ Entrée, ou le champ quitté sans valider : une fréquence valable est prise, une autre est refusée (la
         notification joue son propre son), un champ vidé est simplement remis. Dans tous les cas le champ
         réaffiche la fréquence en cours : appelée deux fois de suite (Entrée fait aussi quitter le champ),
         la deuxième ne fait plus rien. ]]
    local function Saisir(texte)
        texte = string.Trim(tostring(texte or ""))
        local f = tonumber((string.gsub(texte, ",", ".")))
        if f and f >= FREQ_MIN and f <= FREQ_MAX then
            local avant = voulu
            Choisir(FreqToChan(f))
            if voulu ~= avant then UI.Sound("enter") end
        elseif texte ~= "" then
            M.Dire("Fréquence invalide (90.01 - 99.99 MHz).", true)
        end
        montre = voulu
        champ:SetValue(FmtChan(voulu))
    end
    champ.OnEnter = function(_, v) Saisir(v) end
    champ.OnBlur = function(_, v)
        if IsValid(fr) and not fr.ferme then Saisir(v) end
    end

    local calX = lx + champW + trou
    local bPortative = Bouton("secondary", "radio", calX, hautY + S(300), lx + lw - calX, S(34))
    bPortative.DoClick = function()
        local c = M.GetOwnMobileChannel()
        if c then Choisir(c) end
    end

    local bVehicule = Bouton("secondary", "truck", lx, hautY + S(344), lw, S(34))
    bVehicule.DoClick = function()
        local c = M.GetOwnVehicleChannel()
        if c then Choisir(c) end
    end

    -- Envoi au serveur : nom et alimentation ne sont pris que pour le staff, la fréquence pour tous.
    local function Envoyer(nom, allume, par)
        if not Lire() then return end
        net.Start("WW2FixedRadio_Update")
            net.WriteEntity(ent)
            net.WriteString(nom)
            net.WriteString(FmtChan(voulu))
            net.WriteBool(allume)
        net.SendToServer()
        reglageA, envoiPar = RealTime(), par
    end
    local function Attente()
        return RealTime() < reglageA + DELAI_REGLAGE
    end

    local bRegler = Bouton("primary", "check", lx, hautY + carteH - m - S(40), lw, S(40))
    bRegler.DoClick = function()
        if Attente() or voulu == etat.canal then return end
        Envoyer(etat.nom, etat.allume, "regler")
    end

    ---------------------------------------------------------------------------
    -- Carte de droite : combiné, bloc du staff
    ---------------------------------------------------------------------------

    local bCombine = Bouton("primary", "phone", rx, combineY, rw, combineH)
    bCombine.DoClick = function()
        if not Lire() then return end
        if not etat.allume then
            M.Dire("Le poste est hors service.", true)
            return
        end
        if RealTime() < combineA + DELAI_COMBINE then return end
        combineA = RealTime()
        net.Start("WW2FixedRadio_TakeHandset")
            net.WriteEntity(ent)
            net.WriteBool(not etat.tenu)
        net.SendToServer()
    end

    local champNom, bascule, bEnregistrer
    if staff then
        champNom = vgui.Create("LimuleUIEntry", fr)
        champNom:SetPos(rx + S(12), staffY + S(34))
        champNom:SetSize(rw - S(24), S(34))
        -- le texte d'attente est dessiné par le moteur : la version anglaise ne le voit pas passer
        champNom:SetPlaceholder(M.Tr("Nom du poste"))
        champNom:SetValue(garde and garde.nom or etat.nom)
        champNom.entry.LBDH_LangueBrut = true -- texte du joueur : jamais traduit
        -- pas un octet de plus que ce que le serveur garde
        champNom.entry.AllowInput = function(e, car)
            return #e:GetValue() + #tostring(car or "") > NOM_MAX
        end

        bascule = vgui.Create("LimuleUIToggle", fr)
        if garde and garde.allume ~= nil then
            bascule:SetValue(garde.allume, true)
        else
            bascule:SetValue(etat.allume, true)
        end
        bascule:SetPos(rx + rw - S(12) - bascule:GetWide(), staffY + S(87) - math.floor(bascule:GetTall() / 2))

        bEnregistrer = Bouton("secondary", "floppy-disk", rx + S(12), staffY + S(108), rw - S(24), S(34))
        Libelle(bEnregistrer, "Enregistrer", true)
        bEnregistrer.DoClick = function()
            if Attente() then return end
            Envoyer(champNom:GetValue(), bascule:GetValue(), "staff")
        end
    end

    -- Ce qu'il faut garder si la fenêtre est refaite à une autre échelle.
    fr.Garde = function()
        return {
            voulu = voulu,
            nom = IsValid(champNom) and champNom:GetValue() or nil,
            allume = IsValid(bascule) and bascule:GetValue() or nil,
        }
    end

    ---------------------------------------------------------------------------
    -- Libellés et états des boutons, relus à chaque image (ils ne changent que s'il le faut)
    ---------------------------------------------------------------------------

    local function Rafraichir()
        local C = UI.Colors
        local attente = Attente()

        local p = M.GetOwnMobileChannel()
        Libelle(bPortative, p and string.format("Caler sur ma portative (%s)", FmtChan(p)) or "Aucune portative équipée",
            p ~= nil)
        local v = M.GetOwnVehicleChannel()
        Libelle(bVehicule, v and string.format("Caler sur mon véhicule (%s)", FmtChan(v)) or "Pas dans un véhicule radio",
            v ~= nil)

        -- en attente du serveur après un réglage : un deuxième envoi trop tôt serait ignoré
        local occupe = attente and envoiPar == "regler"
        if bRegler:IsBusy() ~= occupe then
            bRegler:SetBusy(occupe, "Réglage…")
            bRegler:SetSize(bRegler.lw, bRegler.lh)
        end
        local change = voulu ~= etat.canal
        -- rien à régler : bouton gris (le libellé grisé reste lisible), sinon bouton d'accent
        local variante = (change or occupe) and "primary" or "secondary"
        if bRegler.variante ~= variante then
            bRegler.variante = variante
            bRegler:SetVariant(variante)
        end
        Libelle(bRegler, change and string.format("Régler le poste sur %s", FmtChan(voulu))
            or "Poste déjà sur cette fréquence", change and not attente)
        if IsValid(bEnregistrer) and bEnregistrer:IsEnabled() == attente then bEnregistrer:SetEnabled(not attente) end

        -- combiné : icône et couleurs selon l'état ; reposées deux fois par seconde (changement de thème)
        local cle = (etat.allume and "1" or "0") .. (etat.tenu and "1" or "0")
        if cle ~= bCombine.cle or RealTime() >= (bCombine.revu or 0) then
            bCombine.cle, bCombine.revu = cle, RealTime() + 0.5
            local icone = not etat.allume and "phone-slash" or (etat.tenu and "phone-x" or "phone")
            if bCombine.icone ~= icone then
                bCombine.icone = icone
                bCombine:SetIcon(icone)
                bCombine:SetSize(bCombine.lw, bCombine.lh)
            end
            if not etat.allume then
                bCombine:SetColors(C.Surface3, C.Hover, C.Text)
            elseif etat.tenu then
                bCombine:SetColors(C.Bad, UI.Mix(C.Bad, C.Text, 0.14), C.OnBad)
            else
                bCombine:SetColors(C.Accent, C.AccentHover, C.OnAccent)
            end
        end
        Libelle(bCombine, not etat.allume and "Poste hors service"
            or (etat.tenu and "Raccrocher le combiné" or "Prendre le combiné"), etat.allume)
    end

    -- Le combiné a un fil : la fenêtre se ferme si on s'éloigne du poste, s'il disparaît ou si on meurt.
    local limite = (M.USE_DISTANCE * M.USE_DISTANCE) * 1.6
    fr.Think = function()
        if fr.ferme then return end
        if not Lire() or not ply:Alive() or ply:GetPos():DistToSqr(ent:GetPos()) > limite then
            Fermer()
            return
        end
        -- le champ suit le cadran tant qu'on n'y tape pas
        if montre ~= voulu and not champ:HasFocus() then
            montre = voulu
            champ:SetValue(FmtChan(voulu))
        end
        Rafraichir()
    end

    Rafraichir()
    if not garde then UI.Sound("open") end
    return fr
end

net.Receive("WW2FixedRadio_Open", function()
    -- Lectures explicites : l'ordre d'evaluation des arguments d'appel n'est pas
    -- garanti par Lua, et un net.Read* mal ordonne desynchronise tout le message.
    local ent = net.ReadEntity()
    net.ReadString() -- nom
    net.ReadString() -- frequence
    net.ReadBool()   -- alimente
    net.ReadBool()   -- combine en main
    -- L'entite replique deja tout ca (NetworkVar + NWEntity) : la fenêtre lit l'etat
    -- en direct et se met a jour toute seule apres un reglage.
    M.Ouvrir(ent)
end)

-- L'échelle de l'interface change : la fenêtre est refaite à la bonne taille, le réglage en cours est gardé.
hook.Add("Limule.UI.ScaleChanged", "WW2FixedRadio_Fenetre", function()
    local fr = M.Fenetre
    if not IsValid(fr) or fr.ferme then return end
    timer.Simple(0, function()
        fr = M.Fenetre
        if IsValid(fr) and not fr.ferme and IsValid(fr.poste) and fr.Garde then M.Ouvrir(fr.poste, fr.Garde()) end
    end)
end)


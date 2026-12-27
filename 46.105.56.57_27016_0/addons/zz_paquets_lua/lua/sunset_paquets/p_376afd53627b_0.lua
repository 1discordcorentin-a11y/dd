-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_376afd53627b.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/sunseteasy_qg/lua/","sunseteasy_qg/cl_menu.lua",[=[
--[[
    QG : les fenêtres du joueur (kit SunsetUI, en Lua pour tout le monde : 32 et 64 bits).
      - à l'entrée : « Mon QG » et les QG où on est invité ;
      - à l'intérieur : les présents, les invitations (propriétaire), sortir, fermer.
    Villas : la fenêtre normale est en DHTML (cl_villa.lua). Ici, la même en Lua pour le 32 bits, que
    le DHTML ferait planter.
]]--

local Q = SunsetQG

local SUI, C            -- SunsetUI se charge après cet addon selon l'ordre alphabétique : lu à l'ouverture

local function Kit()
    SUI = SunsetUI
    C = SUI and SUI.Col
    return SUI ~= nil and SUI.CreateMenu ~= nil
end

------------------------------------------------------------------------ morceaux communs
local function ToucheUtiliser()
    local s = input.LookupBinding("+use")
    return s and input.GetKeyCode(s) or KEY_E
end

-- Fenêtre avec titre, sous-titre et croix ; renvoie le menu, la fenêtre et le y sous l'en-tête
local function Fenetre(w, h, sTitre, sSous)
    if IsValid(Q.vMenu) then Q.vMenu:Remove() end
    local vMenu, vWin = SUI.CreateMenu({ w = w, h = h, iToggleKey = ToucheUtiliser(), bNotice = false })
    Q.vMenu = vMenu

    local iM, iH = SUI.R(1.6), SUI.R(5)
    local vTete = SUI.Container(vWin)
    vTete:SetPos(iM, 0)
    vTete:SetSize(vWin:GetWide() - iM * 2, iH)
    vTete.sTitre, vTete.sSous = sTitre, sSous
    function vTete:Paint(pw, ph)
        local iMax = pw - SUI.R(3.4)
        local sF1, sF2 = SUI.Font("Bold", 1.35), SUI.Font("Medium", 0.85)
        draw.SimpleText(SUI.Ellipsis(self.sTitre, sF1, iMax), sF1, 0, ph * 0.40, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(SUI.Ellipsis(self.sSous, sF2, iMax), sF2, 0, ph * 0.70, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    vWin.vTete = vTete

    local vX = vWin:Add("SUI.Button")
    vX:SetStyle("close")
    vX:SetIcon("x")
    vX:SetSize(SUI.R(2.3), SUI.R(2.3))
    vX:SetPos(vWin:GetWide() - iM - vX:GetWide(), SUI.R(1.35))
    function vX:DoClick() vMenu:Close() end
    return vMenu, vWin, iH
end

local function Bouton(vParent, sTexte, sStyle, x, y, w, h, fClic)
    local v = vParent:Add("SUI.Button")
    v:SetLabel(sTexte)
    v:SetStyle(sStyle)
    v:SetFontSize(0.85)
    v:SetSize(w, h)
    v:SetPos(x, y)
    v.DoClick = fClic
    return v
end

-- Ligne : photo, nom, sous-titre ; renvoie la ligne (les boutons se posent à droite)
local function Ligne(v, iW, iH, sSid64, sNom, sSous, cSous)
    local iA = iH - SUI.R(1.1)
    local vA = SUI.Avatar(v, iA, sSid64, sNom)
    vA:SetPos(SUI.R(0.7), math.Round((iH - iA) / 2))
    v.iDroite = v.iDroite or 0
    function v:Paint(w, h)
        SUI.BoxStroke(SUI.R(0.7), 0, 0, w, h, C.RowO, C.StrokeO)
        local x = SUI.R(1.4) + iA
        local iMax = w - x - self.iDroite - SUI.R(0.8)
        local sF1, sF2 = SUI.Font("Bold", 0.92), SUI.Font("Medium", 0.76)
        draw.SimpleText(SUI.Ellipsis(sNom, sF1, iMax), sF1, x, h * 0.35, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(SUI.Ellipsis(sSous, sF2, iMax), sF2, x, h * 0.68, cSous or C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    return v
end

local function Titre(vParent, sTexte, x, y)
    local v = SUI.Label(vParent, sTexte, "Bold", 0.95, C.Txt)
    v:SetPos(x, y)
    return v
end

local function Personnes(n, iPlaces)
    if n == 0 then return "Personne à l'intérieur" end
    return n .. "/" .. iPlaces .. " à l'intérieur"
end

------------------------------------------------------------------------ fenêtre de l'entrée
net.Receive("SunsetQG:Entree", function()
    local l, iEntree, nMien = Q.Lieu(net.ReadUInt(8)), net.ReadUInt(6), net.ReadUInt(7)
    local t = {}
    for i = 1, net.ReadUInt(5) do
        t[i] = { id = net.ReadUInt(32), sid = net.ReadString(), nom = net.ReadString(), n = net.ReadUInt(7) }
    end
    if l and Kit() then Q.MenuEntree(l, iEntree, nMien, t) end
end)

function Q.MenuEntree(l, iEntree, nMien, tInvites)
    local vMenu, vWin, y = Fenetre(36, 30, l.nom, "Chaque groupe a le sien : les autres joueurs ne vous voient pas.")
    local iM = SUI.R(1.6)
    local w = vWin:GetWide() - iM * 2

    local function Entrer(iSession)
        Q.Envoyer(Q.ACT_ENTRER, function()
            net.WriteUInt(l.id, 8)
            net.WriteUInt(iEntree, 6)
            net.WriteUInt(iSession, 32)
        end)
        vMenu:Close()
    end

    local iH, iB = SUI.R(4.2), SUI.R(7)
    local function Poser(v, iSession, sSid64, sNom, n, sStyle)
        v.iDroite = iB + SUI.R(0.8)
        Ligne(v, v:GetWide(), iH, sSid64, sNom, Personnes(n, l.places), n > 0 and C.Green or nil)
        local bPlein = iSession ~= 0 and n >= l.places
        local vB = Bouton(v, bPlein and "Plein" or "Entrer", sStyle, v:GetWide() - iB - SUI.R(0.8), math.Round((iH - SUI.R(2.4)) / 2),
            iB, SUI.R(2.4), function() Entrer(iSession) end)
        vB:SetEnabled(not bPlein)
    end

    local ply = LocalPlayer()
    local vMoi = SUI.Container(vWin)
    vMoi:SetPos(iM, y)
    vMoi:SetSize(w, iH)
    Poser(vMoi, 0, ply:SteamID64(), "Mon QG", nMien, "accent")
    y = y + iH + SUI.R(1.3)

    Titre(vWin, "Invitations", iM, y)
    y = y + SUI.R(1.9)
    local iReste = vWin:GetTall() - y - SUI.R(1.4)
    if #tInvites == 0 then
        local v = SUI.EmptyPanel(vWin, "users", "Aucune invitation", "Un ami peut t'inviter depuis son QG.")
        v:SetPos(iM, y)
        v:SetSize(w, iReste)
        return
    end
    local vListe = vWin:Add("SUI.Scroll")
    vListe:SetPos(iM, y)
    vListe:SetSize(w, iReste)
    local iBarre = #tInvites * (iH + SUI.R(0.5)) > iReste and SUI.R(0.8) or 0
    for _, s in ipairs(tInvites) do
        local v = vListe:AddRow("DPanel", iH, SUI.R(0.5))
        v:SetWide(w - iBarre)
        Poser(v, s.id, s.sid, "QG de " .. s.nom, s.n, "success")
    end
end

------------------------------------------------------------------------ état de la session
net.Receive("SunsetQG:Etat", function()
    local bOuvrir = net.ReadBool()
    local t = { lieu = net.ReadUInt(8), proprio = net.ReadString(), nom = net.ReadString(), membres = {}, invites = {}, bannis = {}, n = 0 }
    for i = 1, net.ReadUInt(7) do
        local m = { ply = net.ReadEntity(), staff = net.ReadBool() }
        t.membres[i] = m
        if not m.staff then t.n = t.n + 1 end
    end
    for _ = 1, net.ReadUInt(7) do t.invites[net.ReadString()] = true end
    t.mode, t.mdp = net.ReadUInt(2), net.ReadString()       -- villas : accès, et mot de passe pour son propriétaire
    for _ = 1, net.ReadUInt(7) do t.bannis[net.ReadString()] = true end
    local nEssai = net.ReadUInt(16)
    t.essai = nEssai > 0 and CurTime() + nEssai or nil      -- villa à l'essai : heure de fin
    t.bMoi = LocalPlayer():SteamID64() == t.proprio
    Q.Etat = t
    Q.Suivre()                                   -- on vient d'entrer : cache les autres sans attendre
    if bOuvrir then
        local l = Q.Lieu(t.lieu)
        if l and l.villa then Q.OuvrirVilla("dedans") else Q.MenuInterieur() end
    elseif IsValid(Q.vMenu) and Q.vMenu.Rafraichir then
        Q.vMenu:Rafraichir()
    end
end)

-- Sorti du QG (ou expulsé) : la fenêtre de gestion n'a plus de sens
hook.Add("SunsetQG.Change", "SunsetQG:Menu", function()
    if IsValid(Q.vMenu) and Q.vMenu.Rafraichir then Q.vMenu:Close() end
end)

-- Joueurs invitables : seulement les amis Steam connectés, pour que personne ne spamme le serveur d'invitations.
-- Les bannis restent dans la liste, amis ou non, pour pouvoir les débannir.
local function Invitables(sFiltre)
    local moi, t = LocalPlayer(), {}
    local tPresents = {}
    for _, m in ipairs(Q.Etat.membres) do
        if IsValid(m.ply) then tPresents[m.ply] = true end
    end
    sFiltre = string.lower(string.Trim(sFiltre or ""))
    for _, p in ipairs(player.GetAll()) do
        if p ~= moi and not tPresents[p] and not p:IsBot() then
            local sNom = p:Nick()
            local sBas = string.lower(sNom)
            if sFiltre == "" or string.find(sBas, sFiltre, 1, true) then
                if Q.Etat.bannis[p:SteamID64() or ""] then
                    t[#t + 1] = { ply = p, nom = sNom, bas = sBas, rang = 0, sous = "Banni de ta villa", banni = true }     -- en haut
                elseif p:GetFriendStatus() == "friend" then
                    t[#t + 1] = { ply = p, nom = sNom, bas = sBas, rang = 1, sous = "Ami Steam", ami = true }
                end
            end
        end
    end
    table.sort(t, function(a, b)
        if a.rang ~= b.rang then return a.rang < b.rang end
        return a.bas < b.bas
    end)
    return t
end

Q.Invitables = Invitables

-- Vide et remplit une liste sans perdre le défilement
local function Remplir(vListe, f)
    local iPos = vListe:GetVBar():GetScroll()
    vListe:Clear()
    f()
    if iPos > 0 then
        timer.Simple(0, function()
            if IsValid(vListe) then vListe:GetVBar():SetScroll(iPos) end
        end)
    end
end

------------------------------------------------------------------------ villas (32 bits)
-- Réglage de l'accès : deux boutons, et le mot de passe. Renvoie sa hauteur et de quoi le mettre à jour.
local function BlocAcces(vParent, x, y, w, vMenu)
    local iH, iE = SUI.R(2.4), SUI.R(0.5)
    local w2, wOk = math.floor((w - iE) / 2), SUI.R(8)
    local vMdp, vOk, tVu, bSaisir
    local function Afficher()
        local bCle = bSaisir or tVu.mode == Q.MOTDEPASSE
        vMenu.vPublic:SetStyle(bCle and "ghost" or "success")
        vMenu.vCle:SetStyle(bCle and "success" or "ghost")
        vMdp:SetVisible(bCle)
        vOk:SetVisible(bCle)
    end
    vMenu.vPublic = Bouton(vParent, "Tout le monde", "ghost", x, y, w2, iH, function()
        bSaisir = false
        Afficher()
        Q.VillaAcces(Q.PUBLIC)
    end)
    vMenu.vCle = Bouton(vParent, "Mot de passe", "ghost", x + w2 + iE, y, w2, iH, function()
        bSaisir = true
        Afficher()
    end)
    vMdp = vParent:Add("SUI.Entry")
    vMdp:SetPlaceholder("Mot de passe")
    vMdp:SetMaxLength(Q.Config.Villa.MdpMax)
    vMdp:SetPos(x, y + iH + iE)
    vMdp:SetSize(w - wOk - iE, iH)
    local function Valider() Q.VillaAcces(Q.MOTDEPASSE, vMdp:GetValue()) end
    vMdp.OnEnter = Valider
    vOk = Bouton(vParent, "Enregistrer", "ghost", x + w - wOk, y + iH + iE, wOk, iH, Valider)
    return iH * 2 + iE, function(t)
        if not tVu or tVu.mdp ~= t.mdp then vMdp:SetValue(t.mdp) end
        if t.mode == Q.MOTDEPASSE then bSaisir = false end
        tVu = t
        Afficher()
    end
end

local function Refus(vMenu, vWin)
    function vMenu:Refus(s) SUI.Toast(vWin, s, 4, C.Red) end
end

function Q.MenuVillas()
    local i = Q.VillaInfos
    local l = i and Q.Lieu(i.lieu)
    if not l or not Kit() then return end
    local bMienne = i.mienne ~= nil
    local vMenu, vWin, y0 = Fenetre(bMienne and 62 or 38, 38, l.nom,
        bMienne and "Entre chez toi, ou rejoins une villa ouverte." or "Rejoins une villa ouverte.")
    vMenu.sVue = "entree"
    Refus(vMenu, vWin)
    local iM = SUI.R(1.6)
    local W, H = vWin:GetWide(), vWin:GetTall()
    local wG = bMienne and SUI.R(24) or 0
    local ply = LocalPlayer()

    local MajAcces, vMoi, vEntrer
    if bMienne then
        vMoi = SUI.Container(vWin)
        vMoi:SetPos(iM, y0)
        vMoi:SetSize(wG, SUI.R(4.2))
        Ligne(vMoi, wG, SUI.R(4.2), ply:SteamID64(), "Ta villa", Q.VillaFin(i.mienne.fin))
        Titre(vWin, "Qui peut entrer", iM, y0 + SUI.R(5.5))
        local _
        _, MajAcces = BlocAcces(vWin, iM, y0 + SUI.R(7.5), wG, vMenu)
        vEntrer = Bouton(vWin, "Entrer dans ma villa", "accent", iM, H - SUI.R(4.2), wG, SUI.R(2.8), function() Q.VillaEntrer(0) end)
    end

    -- louer, ou prolonger : un deuxième clic confirme avant de payer
    local vLouer, fSur = nil, 0
    if Q.VillaLocation() then
        vLouer = Bouton(vWin, "", bMienne and "ghost" or "accent", iM, H - SUI.R(bMienne and 7.6 or 4.2), bMienne and wG or W - iM * 2, SUI.R(2.8), function()
            if fSur > RealTime() then fSur = 0 Q.VillaLouer() else fSur = RealTime() + 4 end
        end)
        function vLouer:Maj()
            local o = Q.VillaLocation()
            if not o then self:SetVisible(false) return end
            self:SetEnabled(o.manque == "")
            self:SetLabel(o.manque ~= "" and "Il te manque " .. o.manque or fSur > RealTime() and "Payer " .. o.prix .. " ?"
                or (bMienne and "Prolonger de " or "Louer une villa ") .. o.jours .. " jours : " .. o.prix)
        end
        vLouer:Maj()
    end
    if vLouer and not bMienne then H = H - SUI.R(4.2) end         -- la liste s'arrête au-dessus du bouton

    -- essai gratuit, une seule fois ; en cours, le même bouton y retourne
    local vEssai
    if not bMienne and (i.essai or i.minutes > 0) then
        vEssai = Bouton(vWin, "", "success", iM, H - SUI.R(vLouer and 3.4 or 4.2), W - iM * 2, SUI.R(2.8), function()
            if Q.VillaInfos.essai then Q.VillaEntrer(0) else Q.VillaEssayer() end
        end)
        function vEssai:Maj()
            local k = Q.VillaInfos
            self:SetVisible(k.essai ~= nil or k.minutes > 0)
            self:SetLabel(k.essai and "Retourner dans la villa (essai : " .. Q.VillaReste(k.essai) .. ")" or "Essayer " .. k.minutes .. " minutes, seul et une seule fois")
        end
        vEssai:Maj()
        H = H - SUI.R(vLouer and 3.4 or 4.2)
    end

    local x = bMienne and iM * 2 + wG or iM
    local w = W - x - iM
    Titre(vWin, "Villas ouvertes", x, y0)
    local yL = y0 + SUI.R(2)
    local vListe = vWin:Add("SUI.Scroll")
    vListe:SetPos(x, yL)
    vListe:SetSize(w, H - yL - SUI.R(1.4))
    local vVide = SUI.EmptyPanel(vWin, "users", "Aucune villa ouverte", "Dès qu'un propriétaire entre chez lui, sa villa apparaît ici.")
    vVide:SetPos(x, yL)
    vVide:SetSize(w, H - yL - SUI.R(1.4))

    local iH, iB = SUI.R(4), SUI.R(7.4)
    local iOuvert, vChamp                      -- villa dont on tape le mot de passe
    function vMenu:Rafraichir()
        local t = Q.VillaInfos
        if bMienne ~= (t.mienne ~= nil) then Q.MenuVillas() return end   -- vient de louer, ou location finie
        if MajAcces and t.mienne then MajAcces(t.mienne) end
        -- pendant la frappe, la liste attend : la refaire effacerait le texte
        if IsValid(vChamp) and vChamp:HasFocus() and vChamp:GetValue() ~= "" then return end
        vVide:SetVisible(#t.villas == 0)
        Remplir(vListe, function()
            local iLarge = w - SUI.R(0.8)
            for _, s in ipairs(t.villas) do
                local bSuper = LocalPlayer():IsSuperAdmin()
                local bPlein, bSaisie = s.n >= l.places and not bSuper, iOuvert == s.id and s.mdp
                local v = vListe:AddRow("DPanel", iH, SUI.R(0.45))
                v:SetWide(iLarge)
                v.iDroite = iB + SUI.R(0.8)
                local sSous, cSous = "Mot de passe", C.Gold
                if s.essai then sSous = "À l'essai"
                elseif s.invite then sSous, cSous = "Tu es invité", C.Green
                elseif s.publique then sSous, cSous = "Ouverte à tous", C.Green
                elseif not s.mdp then sSous = bSuper and "Mot de passe, pas pour toi (superadmin)" or "Mot de passe déjà donné" end
                Ligne(v, iLarge, iH, s.sid, "Villa de " .. s.nom, sSous .. " · " .. s.n .. "/" .. l.places, cSous)
                local vB = Bouton(v, bPlein and "Pleine" or bSaisie and "Annuler" or "Rejoindre", bSaisie and "ghost" or "success",
                    iLarge - iB - SUI.R(0.6), math.Round((iH - SUI.R(2.3)) / 2), iB, SUI.R(2.3), function()
                        if not s.mdp then Q.VillaEntrer(s.id) return end
                        iOuvert = not bSaisie and s.id or nil
                        vChamp = nil
                        timer.Simple(0, function() if IsValid(vMenu) then vMenu:Rafraichir() end end)
                    end)
                vB:SetEnabled(not bPlein)
                if bSaisie and not bPlein then
                    local vL = vListe:AddRow("DPanel", SUI.R(2.5), SUI.R(0.6))
                    vL:SetWide(iLarge)
                    function vL:Paint() end
                    vChamp = vL:Add("SUI.Entry")
                    vChamp:SetPlaceholder("Mot de passe")
                    vChamp:SetMaxLength(Q.Config.Villa.MdpMax)
                    vChamp:SetSize(iLarge - iB - SUI.R(1.2), SUI.R(2.4))
                    local vC = vChamp
                    local function Valider() Q.VillaEntrer(s.id, vC:GetValue()) end
                    vChamp.OnEnter = Valider
                    Bouton(vL, "Entrer", "accent", iLarge - iB - SUI.R(0.6), 0, iB, SUI.R(2.4), Valider)
                    vChamp:RequestFocus()
                end
            end
        end)
    end
    local fSuite = RealTime() + 3
    function vMenu:OnThink()
        if vLouer then vLouer:Maj() end
        if vEssai then vEssai:Maj() end
        if RealTime() < fSuite then return end
        fSuite = RealTime() + 3
        Q.VillaDemander()
    end
    vMenu:Rafraichir()
end

------------------------------------------------------------------------ fenêtre de l'intérieur
function Q.MenuInterieur()
    local t = Q.Etat
    local l = t and Q.Lieu(t.lieu)
    if not l or not Kit() then return end
    local bMoi = t.bMoi and not t.essai          -- pendant l'essai d'une villa : rien à gérer, il est tout seul
    local vMenu, vWin, y0 = Fenetre(bMoi and 62 or 32, 42, t.bMoi and Q.Dire(l, "Ton QG", "Ta villa") or (Q.Dire(l, "QG de ", "Villa de ") .. t.nom),
        Q.Dire(l, l.nom, t.essai and "Encore " .. Q.VillaReste(t.essai) .. " d'essai, tout seul" or t.mode == Q.PUBLIC and "Ouverte à tous" or "Fermée par un mot de passe"))
    Refus(vMenu, vWin)
    local iM = SUI.R(1.6)
    local W, H = vWin:GetWide(), vWin:GetTall()
    local wG = bMoi and math.Round((W - iM * 3) * 0.46) or (W - iM * 2)     -- colonne des présents
    local iBas = SUI.R(5.2)                                                  -- bandeau des boutons
    local iH, iB = SUI.R(3.5), SUI.R(2.2)

    -- Présents
    local vTitre = Titre(vWin, "", iM, y0)
    local vPresents = vWin:Add("SUI.Scroll")
    vPresents:SetPos(iM, y0 + SUI.R(2))
    vPresents:SetSize(wG, H - y0 - SUI.R(2) - iBas)

    local function ListePresents()
        local e = Q.Etat
        if not e then return end
        vTitre:SetText("À l'intérieur : " .. e.n .. "/" .. l.places)
        vTitre:SizeToContents()
        Remplir(vPresents, function()
            local iLarge = wG - SUI.R(0.8)
            for _, m in ipairs(e.membres) do
                local p = m.ply
                if IsValid(p) then
                    local v = vPresents:AddRow("DPanel", iH, SUI.R(0.45))
                    v:SetWide(iLarge)
                    local sSid = p:SteamID64()
                    local bProprio = sSid == e.proprio
                    local bSortir = bMoi and not bProprio and not m.staff
                    local bBan = bSortir and l.villa
                    v.iDroite = bSortir and (iB * (bBan and 2 or 1) + SUI.R(bBan and 1 or 0.6)) or 0
                    Ligne(v, iLarge, iH, sSid, p:Nick(), m.staff and "Staff" or (bProprio and "Propriétaire" or Q.Dire(l, "Invité", "Visiteur")),
                        bProprio and C.Acc1 or nil)
                    if bSortir then
                        local vB = Bouton(v, "", "close", iLarge - iB - SUI.R(0.6), math.Round((iH - iB) / 2), iB, iB, function()
                            Q.Envoyer(Q.ACT_EXPULSER, function() net.WriteEntity(p) end)
                        end)
                        vB:SetIcon("x")
                        vB:SetTooltip("Faire sortir")
                    end
                    if bBan then
                        local vB = Bouton(v, "", "close", iLarge - iB * 2 - SUI.R(1), math.Round((iH - iB) / 2), iB, iB, function()
                            Q.Envoyer(Q.ACT_BANNIR, function() net.WriteEntity(p) end)
                        end)
                        vB:SetIcon("lock")
                        vB:SetTooltip("Bannir jusqu'à la fermeture de la villa")
                    end
                end
            end
        end)
    end

    -- Invitations (propriétaire seulement)
    local ListeInvites, MajAcces
    if bMoi then
        local xD = iM * 2 + wG
        local wD = W - xD - iM
        if l.villa then
            Titre(vWin, "Qui peut entrer", xD, y0)
            local h
            h, MajAcces = BlocAcces(vWin, xD, y0 + SUI.R(2), wD, vMenu)
            y0 = y0 + h + SUI.R(3.2)
        end
        Titre(vWin, "Inviter un ami Steam", xD, y0)
        local vCherche = vWin:Add("SUI.Entry")
        vCherche:SetPlaceholder("Chercher un ami")
        vCherche:SetIcon("search")
        vCherche:SetMaxLength(32)
        vCherche:SetPos(xD, y0 + SUI.R(2))
        vCherche:SetSize(wD, SUI.R(2.5))

        local yL = y0 + SUI.R(5)
        local vJoueurs = vWin:Add("SUI.Scroll")
        vJoueurs:SetPos(xD, yL)
        vJoueurs:SetSize(wD, H - yL - iBas)
        local vVide = SUI.EmptyPanel(vWin, "search", "Personne", "Aucun ami Steam connecté à inviter.")
        vVide:SetPos(xD, yL)
        vVide:SetSize(wD, H - yL - iBas)

        local wB = SUI.R(6.4)
        ListeInvites = function()
            local e = Q.Etat
            if not e then return end
            local tJ = Invitables(vCherche:GetValue())
            vVide:SetVisible(#tJ == 0)
            Remplir(vJoueurs, function()
                local iLarge = wD - SUI.R(0.8)
                for _, r in ipairs(tJ) do
                    local v = vJoueurs:AddRow("DPanel", iH, SUI.R(0.45))
                    v:SetWide(iLarge)
                    v.iDroite = wB + SUI.R(0.6)
                    local sSid = r.ply:SteamID64()
                    Ligne(v, iLarge, iH, sSid, r.nom, r.sous, r.banni and C.Red or r.ami and C.Green or nil)
                    local bDeja, bBanni = e.invites[sSid] == true, e.bannis[sSid] == true
                    local vB = Bouton(v, bBanni and "Débannir" or bDeja and "Invité" or "Inviter", (bDeja or bBanni) and "ghost" or "success", iLarge - wB - SUI.R(0.6),
                        math.Round((iH - iB) / 2), wB, iB, function()
                            Q.Envoyer(bBanni and Q.ACT_DEBANNIR or Q.ACT_INVITER, function() net.WriteEntity(r.ply) end)
                        end)
                    vB:SetEnabled(bBanni or not bDeja)
                end
            end)
        end
        function vCherche:OnChange() ListeInvites() end
    end

    -- Boutons du bas
    local yB, hB = H - SUI.R(3.9), SUI.R(2.6)
    local sFermer = Q.Dire(l, "Fermer le QG", "Fermer la villa")
    local vSortir = Bouton(vWin, Q.Dire(l, "Sortir du QG", "Sortir de la villa"), "accent", iM, yB, bMoi and SUI.R(l.villa and 19 or 12) or wG, hB, function()
        Q.Envoyer(Q.ACT_SORTIR)
        vMenu:Close()
    end)
    vSortir:SetIcon("back")
    if bMoi then
        -- Deux clics : tout le monde sort
        local w = SUI.R(17)
        local vFermer = Bouton(vWin, sFermer, "danger", W - iM - w, yB, w, hB)
        function vFermer:DoClick()
            if (self.fConfirme or 0) > CurTime() then
                Q.Envoyer(Q.ACT_FERMER)
                vMenu:Close()
                return
            end
            self.fConfirme = CurTime() + 3
            self:SetLabel("Faire sortir tout le monde ?")
            timer.Simple(3, function()
                if IsValid(self) then self:SetLabel(sFermer) end
            end)
        end
    end

    function vMenu:Rafraichir()
        ListePresents()
        if bMoi and l.villa then vSortir:SetLabel(#Q.Etat.membres > 1 and "Sortir (tout le monde sort)" or "Sortir de la villa") end
        if ListeInvites then ListeInvites() end
        if MajAcces and Q.Etat then MajAcces(Q.Etat) end
    end
    vMenu:Rafraichir()
end
]=])
A("addons/sunseteasy_qg/lua/","sunseteasy_qg/cl_villa.lua",[=[
--[[
    Villas : la fenêtre du joueur, en DHTML (page dans cl_villa_page.lua).
      - à l'entrée : sa villa (accès, entrer) et les villas ouvertes ;
      - à l'intérieur : les présents, et pour le propriétaire l'accès et les invitations.
    En 32 bits le DHTML fait planter le jeu : mêmes fenêtres en Lua dans cl_menu.lua.
]]--

local Q = SunsetQG
local CV = Q.Config.Villa

local PHOTO = "asset://garrysmod/materials/sunseteasy_villa/menu_v1.jpg"
local SONS = { click = "garrysmod/ui_click.wav" }
local RAFRAICHIR = 3            -- s entre deux demandes de la liste, fenêtre ouverte

-- true : fenêtres en Lua (joueur en 32 bits, ou réglage sunset_ui_lua)
function Q.EnLua()
    return SunsetUI == nil or SunsetUI.UseLua == nil or SunsetUI.UseLua()
end

------------------------------------------------------------------------ réception
-- Q.VillaInfos : { lieu, entree, mienne = { mode, mdp, fin, n } ou nil, villas = { ... }, minutes, essai }
net.Receive("SunsetQG:Villas", function()
    local bOuvrir = net.ReadBool()
    local t = { lieu = net.ReadUInt(8), entree = net.ReadUInt(6), villas = {} }
    if net.ReadBool() then
        t.mienne = { mode = net.ReadUInt(2), mdp = net.ReadString(), fin = net.ReadUInt(32), n = net.ReadUInt(7) }
    end
    for i = 1, net.ReadUInt(7) do
        t.villas[i] = { id = net.ReadUInt(32), sid = net.ReadString(), nom = net.ReadString(), n = net.ReadUInt(7),
            publique = net.ReadBool(), invite = net.ReadBool(), mdp = net.ReadBool(), essai = net.ReadBool() }
    end
    t.minutes = net.ReadUInt(8)                 -- essai proposé (0 : non)
    local n = net.ReadUInt(16)
    t.essai = n > 0 and CurTime() + n or nil    -- fin de l'essai en cours
    -- invité d'abord, puis ouvertes à tous, puis les plus remplies
    local function Rang(v) return v.invite and 1 or v.publique and 2 or 3 end
    table.sort(t.villas, function(a, b)
        local ra, rb = Rang(a), Rang(b)
        if ra ~= rb then return ra < rb end
        if a.n ~= b.n then return a.n > b.n end
        return a.id < b.id
    end)
    Q.VillaInfos = t
    if bOuvrir then
        Q.OuvrirVilla("entree")
    elseif IsValid(Q.vMenu) and Q.vMenu.sVue == "entree" then
        Q.vMenu:Rafraichir()
    end
end)

net.Receive("SunsetQG:Refus", function()
    local s = net.ReadString()
    if IsValid(Q.vMenu) and Q.vMenu.Refus then
        Q.vMenu:Refus(s)
    else
        notification.AddLegacy(s, NOTIFY_ERROR, 5)
    end
end)

------------------------------------------------------------------------ actions, communes aux deux versions
function Q.VillaDemander()
    local t = Q.VillaInfos
    if not t then return end
    Q.Envoyer(Q.ACT_LISTE, function()
        net.WriteUInt(t.lieu, 8)
        net.WriteUInt(t.entree, 6)
    end)
end

function Q.VillaLouer()
    local t = Q.VillaInfos
    Q.Envoyer(Q.ACT_LOUER, function()
        net.WriteUInt(t and t.lieu or 0, 8)
        net.WriteUInt(t and t.entree or 0, 6)
    end)
end

function Q.VillaEssayer()
    local t = Q.VillaInfos
    if not t then return end
    Q.Envoyer(Q.ACT_ESSAYER, function()
        net.WriteUInt(t.lieu, 8)
        net.WriteUInt(t.entree, 6)
    end)
end

-- « 12 min », puis « 40 s » à la dernière minute
function Q.VillaReste(fFin)
    local n = math.max(0, math.ceil(fFin - CurTime()))
    return n > 60 and math.ceil(n / 60) .. " min" or n .. " s"
end

-- VIP Légendaire payé (pas l'essai gratuit de la boutique) : sa villa est comprise. Même règle que sv_villas.lua
function Q.VillaVIP()
    local moi = LocalPlayer()
    return SunsetVIP ~= nil and SunsetVIP.Est(moi, "viplegendary") and not SunsetVIP.Essai(moi)
end

-- Ce joueur peut-il louer (ou prolonger) ? Pas si sa villa n'a pas de date de fin, ou est comprise dans son VIP.
-- Renvoie { prix, manque } ou nil
-- bEssai : il essaie la villa, donc il n'en a pas.
function Q.VillaLocation(bEssai)
    local t = Q.VillaInfos
    if CV.LocationPrix <= 0 or Q.VillaVIP() or not bEssai and (not t or t.mienne and t.mienne.fin == 0) then return end
    local n = LocalPlayer():getDarkRPVar("money") or 0
    return { prix = Q.Argent(CV.LocationPrix), jours = CV.LocationJours, manque = n < CV.LocationPrix and Q.Argent(CV.LocationPrix - n) or "" }
end

function Q.VillaEntrer(iSession, sMdp)
    local t = Q.VillaInfos
    if not t then return end
    Q.Envoyer(Q.ACT_ENTRER, function()
        net.WriteUInt(t.lieu, 8)
        net.WriteUInt(t.entree, 6)
        net.WriteUInt(iSession, 32)
        net.WriteString(string.sub(sMdp or "", 1, 64))
    end)
end

function Q.VillaAcces(iMode, sMdp)
    Q.Envoyer(Q.ACT_ACCES, function()
        net.WriteUInt(iMode, 2)
        net.WriteString(string.sub(sMdp or "", 1, 64))
    end)
end

function Q.VillaFin(iFin)
    if Q.VillaVIP() and iFin == LocalPlayer():GetNW2Int("SunsetVIPFin", 0) then return "Comprise dans ton VIP Légendaire" end
    return iFin == 0 and "Sans date de fin" or "Jusqu'au " .. Q.Date(iFin)
end

------------------------------------------------------------------------ données pour la page
local function Donnees(sVue)
    local moi = LocalPlayer()
    local t = { vue = sVue, sid = moi:SteamID64(), nom = moi:Nick(), mdpMin = CV.MdpMin, mdpMax = CV.MdpMax }
    if sVue == "entree" then
        local i = Q.VillaInfos
        local l = Q.Lieu(i.lieu)
        if not l then return end
        t.places, t.titre = l.places, l.nom
        t.location = Q.VillaLocation()
        t.sous = i.mienne and "Entre chez toi, ou rejoins une villa ouverte." or t.location and "Loue la tienne, ou rejoins une villa ouverte." or "Rejoins une villa ouverte. Chaque groupe est seul dans la sienne."
        if i.mienne then
            t.mienne = { mode = i.mienne.mode, mdp = i.mienne.mdp, n = i.mienne.n, fin = Q.VillaFin(i.mienne.fin) }
        end
        if i.essai then t.essai = Q.VillaReste(i.essai) elseif i.minutes > 0 then t.minutes = i.minutes end
        t.superadmin = LocalPlayer():IsSuperAdmin()         -- entre partout : mot de passe, ban, villa pleine
        t.villas = {}
        for k, v in ipairs(i.villas) do
            t.villas[k] = { cle = "v" .. v.id, id = v.id, sid = v.sid, nom = v.nom, n = v.n, publique = v.publique, invite = v.invite, mdp = v.mdp, essai = v.essai }
        end
        return t
    end

    local e = Q.Etat
    local l = e and Q.Lieu(e.lieu)
    if not l then return end
    t.places, t.n, t.moi = l.places, e.n, e.bMoi
    t.titre = e.bMoi and "Ta villa" or "Villa de " .. e.nom
    t.sous = e.mode == Q.PUBLIC and "Ouverte à tous" or "Fermée par un mot de passe"
    t.presents = {}
    for _, m in ipairs(e.membres) do
        local p = m.ply
        if IsValid(p) then
            local sSid = p:SteamID64() or ""
            local bProprio = sSid == e.proprio
            t.presents[#t.presents + 1] = {
                cle = "p" .. p:EntIndex(), i = p:EntIndex(), sid = sSid, nom = p:Nick(),
                role = m.staff and "Staff" or bProprio and "Propriétaire" or "Visiteur",
                sortir = e.bMoi and not bProprio and not m.staff,
            }
        end
    end
    if e.essai then                              -- tout seul pendant l'essai : ni accès ni invitations, de quoi la garder
        t.essai = Q.VillaReste(e.essai)
        t.sous = "À l'essai : tu es tout seul ici"
        t.location = Q.VillaLocation(true)
    elseif e.bMoi then
        t.mienne = { mode = e.mode, mdp = e.mdp }
        t.joueurs = {}
        for k, r in ipairs(Q.Invitables("")) do
            local sSid = r.ply:SteamID64() or ""
            t.joueurs[k] = { cle = "j" .. r.ply:EntIndex(), i = r.ply:EntIndex(), sid = sSid, nom = r.nom, sous = r.sous,
                ami = r.ami == true, deja = e.invites[sSid] == true, banni = e.bannis[sSid] == true }
        end
    end
    return t
end
Q.VillaDonnees = Donnees

------------------------------------------------------------------------ fenêtre
-- Par morceaux : RunJavascript coupe les textes trop longs. Coupé entre deux caractères (jamais au
-- milieu d'un « é »), et échappé seulement après la découpe.
local function EnvoyerJSON(vHTML, sJson)
    vHTML:QueueJavascript("window.__b='';")
    local i, n = 1, #sJson
    while i <= n do
        local j = math.min(i + 4095, n)
        while j < n and bit.band(sJson:byte(j + 1), 0xC0) == 0x80 do j = j - 1 end
        vHTML:QueueJavascript("window.__b+='" .. sJson:sub(i, j):gsub("\\", "\\\\"):gsub("'", "\\'") .. "';")
        i = j + 1
    end
    vHTML:QueueJavascript("VillaMaj(JSON.parse(window.__b));")
end

local function Joueur(i)
    local p = Entity(math.floor(tonumber(i) or 0))
    return IsValid(p) and p:IsPlayer() and p or nil
end

local function Touche()
    local s = input.LookupBinding("+use")
    return s and input.GetKeyCode(s) or KEY_E
end

function Q.OuvrirVilla(sVue)
    if Q.EnLua() then
        if sVue == "entree" then Q.MenuVillas() else Q.MenuInterieur() end
        return
    end
    local t = Donnees(sVue)
    if not t then return end
    if IsValid(Q.vMenu) then Q.vMenu:Remove() end

    -- le cadre du kit : Échap, touche E et fondu déjà gérés ; tout le reste est dans la page
    local vMenu = SunsetUI.CreateMenu({ bNoWindow = true, bNotice = false, cDim = Color(0, 0, 0, 0), iToggleKey = Touche() })
    Q.vMenu = vMenu
    vMenu.sVue = sVue
    local vHTML = vgui.Create("DHTML", vMenu)
    vHTML:Dock(FILL)
    vHTML:SetMouseInputEnabled(true)
    vHTML:SetKeyBoardInputEnabled(true)

    local function Action(sNom, f)
        vHTML:AddFunction("gmod", sNom, function(...)
            if IsValid(vMenu) and not vMenu.bClosing then f(...) end
        end)
    end
    Action("Fermer", function() vMenu:Close() end)
    Action("Entrer", function(iSession, sMdp) Q.VillaEntrer(math.max(0, math.floor(tonumber(iSession) or 0)), tostring(sMdp or "")) end)
    Action("Acces", function(iMode, sMdp) Q.VillaAcces(iMode == 1 and Q.PUBLIC or Q.MOTDEPASSE, tostring(sMdp or "")) end)
    Action("Louer", Q.VillaLouer)
    Action("Essayer", Q.VillaEssayer)
    Action("Expulser", function(i)
        local p = Joueur(i)
        if p then Q.Envoyer(Q.ACT_EXPULSER, function() net.WriteEntity(p) end) end
    end)
    Action("Bannir", function(i)
        local p = Joueur(i)
        if p then Q.Envoyer(Q.ACT_BANNIR, function() net.WriteEntity(p) end) end
    end)
    Action("Debannir", function(i)
        local p = Joueur(i)
        if p then Q.Envoyer(Q.ACT_DEBANNIR, function() net.WriteEntity(p) end) end
    end)
    Action("Inviter", function(i)
        local p = Joueur(i)
        if p then Q.Envoyer(Q.ACT_INVITER, function() net.WriteEntity(p) end) end
    end)
    Action("Sortir", function() Q.Envoyer(Q.ACT_SORTIR) vMenu:Close() end)
    Action("FermerVilla", function() Q.Envoyer(Q.ACT_FERMER) vMenu:Close() end)
    Action("Son", function(s) if SONS[s] then surface.PlaySound(SONS[s]) end end)
    -- pendant la frappe, la touche E écrit un « e » ; ensuite elle referme de nouveau
    Action("Saisie", function(b)
        if b then vMenu.iToggleKey = nil else vMenu:SetToggleKey(Touche()) end
    end)
    Action("Pret", function() vHTML:RequestFocus() end)
    Action("Avatar", function(sSid)
        if not SF4 or not SF4.GetAvatarURL then return end
        SF4:GetAvatarURL(tostring(sSid), function(sId, sUrl)
            if not IsValid(vHTML) then return end
            vHTML:QueueJavascript(("VillaAvatar('%s','%s');"):format(string.JavascriptSafe(sId), string.JavascriptSafe(sUrl)))
        end)
    end)

    function vMenu:Rafraichir()
        local tNeuf = Donnees(self.sVue)
        if not tNeuf then self:Close() return end
        local s = util.TableToJSON(tNeuf)
        if s == self.sEnvoye then return end        -- rien de changé
        self.sEnvoye = s
        EnvoyerJSON(vHTML, s)
    end
    function vMenu:Refus(s)
        vHTML:QueueJavascript("VillaRefus('" .. string.JavascriptSafe(s) .. "');")
    end
    function vMenu:OnClose()
        vHTML:QueueJavascript("VillaFerme();")
    end
    -- à l'entrée : la liste vit. À l'intérieur : les joueurs qui arrivent ou partent du serveur.
    local fSuite = RealTime() + RAFRAICHIR
    function vMenu:OnThink()
        if RealTime() < fSuite or self.bClosing then return end
        fSuite = RealTime() + RAFRAICHIR
        if self.sVue == "entree" then Q.VillaDemander() else self:Rafraichir() end
    end

    local sJson = util.TableToJSON(t)
    vMenu.sEnvoye = sJson
    sJson = sJson:gsub("</", "<\\/")                -- un pseudo ne peut pas fermer le script de la page
    local sPage = Q.PageVilla:gsub("__PHOTO__", function() return PHOTO end, 1):gsub("__DONNEES__", function() return sJson end, 1)
    vHTML:SetHTML(sPage)
    vHTML:MakePopup()                               -- sans ça, la frappe n'arrive pas toujours à la page
end
]=])
A("addons/sunseteasy_qg/lua/","sunseteasy_qg/cl_villa_page.lua",[=[
--[[
    Villas : la page HTML de la fenêtre (entrée et intérieur).
    cl_villa.lua l'ouvre, lui donne les données (VillaMaj) et reçoit les clics (gmod.*).
    Tout texte venu d'un joueur passe par textContent : jamais de HTML fabriqué avec un pseudo.
]]--

SunsetQG.PageVilla = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@500;600;700;800&display=swap" rel="stylesheet">
<style>
:root{
    --card:rgba(255,255,255,.04); --card2:rgba(255,255,255,.08);
    --stroke:rgba(255,255,255,.09); --stroke2:rgba(255,255,255,.2);
    --txt:#eef0ff; --muted:#a3a9cb; --muted2:#7d84a6;
    --acc1:#ffb155; --grad:linear-gradient(135deg,#ffb155,#ff7a48 45%,#ff4d6d);
    --green:#2ee6a8; --red:#ff5d6c; --gold:#ffc24b; --blue:#6fb6ff;
}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(min(100vh / 52, 100vw / 82))}
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;font-weight:600;width:100vw;height:100vh;overflow:hidden;color:var(--txt);background:transparent}
svg{width:1rem;height:1rem;flex-shrink:0}
button,input{font-family:inherit;color:inherit}
.cache{display:none !important}

#fond{position:absolute;left:0;top:0;right:0;bottom:0;background:rgba(5,7,16,.72);opacity:0;animation:apparait .2s ease forwards}
@keyframes apparait{to{opacity:1}}
#fenetre{position:absolute;left:50%;top:50%;width:46rem;height:42rem;transform:translate(-50%,-50%);display:flex;flex-direction:column;border-radius:1.2rem;overflow:hidden;background:linear-gradient(160deg,#141a36 0%,#0d1024 60%,#120f22 100%);border:1px solid var(--stroke);box-shadow:0 2.5rem 6rem rgba(0,0,0,.6);animation:ouvre .28s cubic-bezier(.2,.85,.3,1) forwards}
#fenetre.large{width:66rem}
#fenetre.etroite{width:34rem}
@keyframes ouvre{from{opacity:0;transform:translate(-50%,-48.5%) scale(.97)}to{opacity:1;transform:translate(-50%,-50%) scale(1)}}
body.ferme #fond,body.ferme #fenetre{animation:part .12s ease forwards}
@keyframes part{to{opacity:0}}

/* ---------- En-tête : une photo de la villa ---------- */
#tete{position:relative;height:11.4rem;flex-shrink:0;overflow:hidden;background:linear-gradient(180deg,#7fb2e8,#e9dccb 62%,#0e7ba3 63%,#0a5f86)}
#tete img{position:absolute;left:0;top:0;width:100%;height:100%;object-fit:cover;object-position:50% 50%;opacity:0;transition:opacity .3s}
#tete img.ok{opacity:1}
#tete:after{content:'';position:absolute;left:0;top:0;right:0;bottom:0;background:linear-gradient(180deg,rgba(13,16,36,0) 0%,rgba(13,16,36,.08) 40%,rgba(13,16,36,.95) 100%)}
#titres{position:absolute;left:1.6rem;right:5rem;bottom:1rem;z-index:2}
#titres h1{font-size:1.75rem;font-weight:800;line-height:1.15;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;text-shadow:0 .1rem .6rem rgba(0,0,0,.45)}
#titres p{font-size:.86rem;color:#d3d8f0;text-shadow:0 .1rem .4rem rgba(0,0,0,.6);white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#croix{position:absolute;right:1.1rem;top:1.1rem;z-index:3;width:2.3rem;height:2.3rem;border-radius:.7rem;border:1px solid var(--stroke2);background:rgba(10,13,28,.6);display:flex;align-items:center;justify-content:center;cursor:pointer;transition:background .15s}
#croix:hover{background:rgba(255,93,108,.85)}

#corps{flex:1;min-height:0;display:flex;gap:1.6rem;padding:1.3rem 1.6rem 1.5rem}
.col{display:flex;flex-direction:column;min-height:0;min-width:0}
.col.fixe{width:25rem;flex-shrink:0}
.col.reste{flex:1}
h2{font-size:1rem;font-weight:800;margin-bottom:.8rem;display:flex;align-items:center;gap:.6rem;flex-shrink:0}
h2 .nb{font-size:.78rem;font-weight:700;color:var(--muted)}

/* ---------- Boutons, champs ---------- */
.btn{height:2.5rem;padding:0 1.1rem;border-radius:.7rem;border:1px solid var(--stroke);background:var(--card2);font-size:.86rem;font-weight:700;cursor:pointer;display:inline-flex;align-items:center;justify-content:center;gap:.5rem;white-space:nowrap;transition:background .15s,border-color .15s,opacity .15s,filter .15s}
.btn:hover{background:rgba(255,255,255,.14);border-color:var(--stroke2)}
.btn:active{transform:translateY(1px)}
.btn.fort{background:var(--grad);border-color:transparent;color:#22100a;font-weight:800}
.btn.fort:hover{filter:brightness(1.08)}
.btn.vert{background:rgba(46,230,168,.14);border-color:rgba(46,230,168,.35);color:#8ff5d2}
.btn.vert:hover{background:rgba(46,230,168,.26)}
.btn.rouge{background:rgba(255,93,108,.1);border-color:rgba(255,93,108,.32);color:#ff9aa4}
.btn.rouge:hover{background:rgba(255,93,108,.24)}
.btn[disabled]{opacity:.45;cursor:default;pointer-events:none}
.btn.grand{height:3rem;font-size:.96rem;width:100%}
.btn.petit{height:2.1rem;padding:0 .9rem;font-size:.8rem}
.champ{height:2.5rem;border-radius:.7rem;border:1px solid var(--stroke);background:rgba(6,8,20,.55);padding:0 .9rem;font-size:.9rem;font-weight:700;outline:none;min-width:0;-webkit-user-select:text;user-select:text;transition:border-color .15s}
.champ:focus{border-color:var(--acc1)}
.champ::placeholder{color:var(--muted2);font-weight:600}

/* ---------- Qui peut entrer ---------- */
.choix{display:flex;background:rgba(6,8,20,.5);border:1px solid var(--stroke);border-radius:.85rem;padding:.25rem;gap:.25rem}
.choix button{flex:1;height:2.5rem;border:0;border-radius:.65rem;background:transparent;color:var(--muted);font-size:.86rem;font-weight:700;cursor:pointer;display:flex;align-items:center;justify-content:center;gap:.5rem;transition:background .15s,color .15s}
.choix button:hover{color:var(--txt)}
.choix button.on{background:var(--card2);color:var(--txt)}
.choix button.on svg{color:var(--acc1)}
.choix button.on.pub svg{color:var(--green)}
.ligne{display:flex;gap:.6rem;margin-top:.8rem}
.ligne .champ{flex:1}
.aide{font-size:.8rem;color:var(--muted);line-height:1.45;margin-top:.7rem;min-height:2.4rem}

.moi{display:flex;align-items:center;gap:.9rem;margin-bottom:1.2rem}
.moi b{display:block;font-size:.98rem;font-weight:800}
.moi span{font-size:.8rem;color:var(--muted)}
.pousse{flex:1}
#prix{font-size:1.9rem;font-weight:800;line-height:1.2;margin-top:1.2rem;color:var(--acc1)}

/* ---------- Listes ---------- */
.liste{flex:1;min-height:0;overflow-y:auto;display:flex;flex-direction:column;padding-right:.35rem}
::-webkit-scrollbar{width:.4rem}
::-webkit-scrollbar-track{background:transparent}
::-webkit-scrollbar-thumb{background:rgba(255,255,255,.14);border-radius:1rem}
.rang{flex-shrink:0;border-bottom:1px solid rgba(255,255,255,.06)}
.rang .haut{display:flex;align-items:center;gap:.85rem;min-height:3.7rem;padding:.55rem .2rem}
.rang .tx{flex:1;min-width:0}
.rang .tx b{display:block;font-size:.92rem;font-weight:700;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.rang .tx span{display:flex;align-items:center;gap:.4rem;font-size:.78rem;color:var(--muted);white-space:nowrap}
.rang .tx span svg{width:.8rem;height:.8rem}
.rang .tx .pub{color:var(--green)} .rang .tx .cle{color:var(--gold)} .rang .tx .inv{color:var(--blue)} .rang .tx .pro{color:var(--acc1)} .rang .tx .ban{color:#ff9aa4}
.rang .bas{display:none;padding:.1rem .2rem .8rem 3.45rem}
.rang.ouvert .bas{display:block}
.rang .bas .ligne{margin-top:0}
.rang .err{font-size:.8rem;color:#ff9aa4;margin-top:.5rem}
.rang .err:empty{display:none}
.av{position:relative;width:2.4rem;height:2.4rem;border-radius:.75rem;flex-shrink:0;overflow:hidden;background:#2a3157;display:flex;align-items:center;justify-content:center;font-size:.95rem;font-weight:800;color:#cfd6ff}
.av img{position:absolute;left:0;top:0;width:100%;height:100%;object-fit:cover}
.moi .av{width:3rem;height:3rem;border-radius:.9rem;font-size:1.15rem}
.vide{flex:1;display:flex;flex-direction:column;align-items:center;justify-content:center;text-align:center;gap:.45rem;color:var(--muted);padding:0 2rem 1rem}
.vide b{color:var(--txt);font-size:1rem;font-weight:800}
.vide p{font-size:.86rem;line-height:1.5;max-width:24rem}
.ico{width:2.1rem;height:2.1rem;padding:0;border-radius:.6rem}
.recherche{margin-bottom:.5rem;flex-shrink:0}
#pied{display:flex;gap:.8rem;margin-top:1.1rem;flex-shrink:0}

#mot{position:absolute;left:50%;bottom:1.4rem;transform:translate(-50%,1rem);z-index:9;background:#2a1524;border:1px solid rgba(255,93,108,.5);color:#ffd5d9;border-radius:.8rem;padding:.75rem 1.2rem;font-size:.88rem;opacity:0;pointer-events:none;transition:opacity .18s,transform .18s;max-width:80%}
#mot.vu{opacity:1;transform:translate(-50%,0)}
</style>
</head>
<body>
<div id="fond"></div>
<div id="fenetre">
    <div id="tete"><img id="photo" alt=""><div id="titres"><h1 id="titre"></h1><p id="sous"></p></div><div id="croix"></div></div>
    <div id="corps">
        <!-- à l'entrée : ma villa -->
        <div class="col fixe" id="cMienne">
            <div class="moi"><div class="av" id="avMoi"></div><div><b>Ta villa</b><span id="fin"></span></div></div>
            <h2>Qui peut entrer</h2>
            <div id="placeAcces1"></div>
            <div class="pousse"></div>
            <button class="btn" id="bProlonger" style="margin-bottom:.7rem"></button>
            <button class="btn fort grand" id="bMienne"></button>
        </div>
        <!-- à l'entrée : pas de villa, en louer une -->
        <div class="col fixe" id="cLouer">
            <h2 id="tLouer"></h2>
            <p class="aide" style="margin-top:0" id="descr">Une villa avec piscine sur son île, rien que pour toi et tes invités : jacuzzi, sauna, bar, télé, billard, fléchettes, soirées. Tu choisis qui entre.</p>
            <div id="prix"></div><p class="aide" id="duree" style="margin-top:.1rem;min-height:0"></p>
            <div class="pousse"></div>
            <button class="btn vert grand" id="bEssayer" style="margin-bottom:.45rem"></button>
            <p class="aide" id="aideEssai" style="margin:0 0 .5rem;min-height:0"></p>
            <p class="aide" id="manque" style="min-height:0;margin-bottom:.7rem"></p>
            <button class="btn fort grand" id="bLouer"></button>
        </div>
        <!-- à l'entrée : les villas ouvertes -->
        <div class="col reste" id="cListe">
            <h2>Villas ouvertes <span class="nb" id="nbVillas"></span></h2>
            <div class="liste" id="villas"></div>
            <div class="vide" id="videVillas"><b>Aucune villa ouverte pour l'instant</b><p>Dès qu'un propriétaire entre chez lui, sa villa apparaît ici.</p></div>
        </div>
        <!-- à l'intérieur : qui est là -->
        <div class="col reste" id="cPresents">
            <h2>À l'intérieur <span class="nb" id="nbPresents"></span></h2>
            <div class="liste" id="presents"></div>
            <div id="pied"><button class="btn fort" id="bSortir" style="flex:1">Sortir de la villa</button><button class="btn rouge" id="bFermer">Fermer la villa</button></div>
        </div>
        <!-- à l'intérieur : le propriétaire -->
        <div class="col reste" id="cGestion">
            <h2>Qui peut entrer</h2>
            <div id="placeAcces2"></div>
            <h2 style="margin-top:1.1rem">Inviter un ami Steam <span class="nb">sans mot de passe</span></h2>
            <input class="champ recherche" id="cherche" placeholder="Chercher un ami" maxlength="32">
            <div class="liste" id="joueurs"></div>
            <div class="vide" id="videJoueurs"><p></p></div>
        </div>
    </div>
    <div id="mot"></div>
</div>

<!-- réglage de l'accès : un seul bloc, placé dans la colonne qui s'affiche -->
<div class="cache"><div id="acces">
    <div class="choix"><button class="pub" id="mPublic">Tout le monde</button><button id="mCle">Mot de passe</button></div>
    <div class="ligne" id="ligneMdp"><input class="champ" id="mdp" spellcheck="false" autocomplete="off"><button class="btn" id="bMdp">Enregistrer</button></div>
    <p class="aide" id="aideAcces"></p>
</div></div>

<script>
var SVG = {
    croix: '<path d="M6 6l12 12M18 6L6 18"/>',
    monde: '<circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3c3 3 3 15 0 18M12 3c-3 3-3 15 0 18"/>',
    cle: '<rect x="5" y="11" width="14" height="9" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>',
    lettre: '<rect x="3" y="6" width="18" height="13" rx="2"/><path d="M4 8l8 6 8-6"/>'
};
function $(id) { return document.getElementById(id); }
function ico(n) { var d = document.createElement('div'); d.innerHTML = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">' + SVG[n] + '</svg>'; return d.firstChild; }
function el(t, c, s) { var e = document.createElement(t); if (c) e.className = c; if (s !== undefined) e.textContent = s; return e; }
function montrer(e, b) { e.classList.toggle('cache', !b); }
function txt(e, s) { if (e.textContent !== s) e.textContent = s; }
function lua(f) { var a = Array.prototype.slice.call(arguments, 1); if (window.gmod && gmod[f]) gmod[f].apply(gmod, a); }
function liste(a) { return Array.isArray(a) ? a : []; }
function clic(e, f) { e.addEventListener('click', function(ev) { lua('Son', 'click'); f(ev); }); }
function pluriel(n, s) { return n + ' ' + s + (n > 1 ? 's' : ''); }

/* ---------- photos Steam : demandées une fois, gardées ---------- */
var photos = {};
function avatar(e, sid, nom) {
    if (e.dataset.sid === sid) return;
    e.dataset.sid = sid;
    e.textContent = (nom || '?').trim().charAt(0).toUpperCase() || '?';
    if (photos[sid]) poserPhoto(e, photos[sid]);
    else if (photos[sid] === undefined) { photos[sid] = null; lua('Avatar', sid); }
}
function poserPhoto(e, url) { var i = new Image(); i.onload = function() { if (!e.querySelector('img')) e.appendChild(i); }; i.src = url; }
function VillaAvatar(sid, url) {
    photos[sid] = url;
    var t = document.querySelectorAll('.av');
    for (var i = 0; i < t.length; i++) if (t[i].dataset.sid === sid) poserPhoto(t[i], url);
}

/* ---------- listes : une ligne par clé, jamais refaite (la saisie en cours reste en place) ---------- */
function Liste(boite, creer, remplir) {
    var rangs = {};
    this.maj = function(t) {
        var vus = {};
        t.forEach(function(d, i) {
            var r = rangs[d.cle];
            if (!r) { r = rangs[d.cle] = creer(d); boite.appendChild(r.e); }
            r.d = d; r.e.style.order = i; vus[d.cle] = true; remplir(r, d);
        });
        Object.keys(rangs).forEach(function(k) { if (!vus[k]) { boite.removeChild(rangs[k].e); delete rangs[k]; } });
    };
    this.rangs = rangs;
}
function rang() {
    var e = el('div', 'rang'), h = el('div', 'haut'), a = el('div', 'av'), x = el('div', 'tx'), n = el('b'), s = el('span');
    x.appendChild(n); x.appendChild(s); h.appendChild(a); h.appendChild(x); e.appendChild(h);
    return { e: e, haut: h, av: a, nom: n, sous: s, vu: '' };
}
function sousTitre(r, classe, icone, texte, suite) {
    var k = classe + texte + suite; if (r.vu === k) return; r.vu = k;
    r.sous.textContent = '';
    var c = el('span', classe); if (icone) c.appendChild(ico(icone)); c.appendChild(document.createTextNode(texte)); r.sous.appendChild(c);
    if (suite) r.sous.appendChild(document.createTextNode(suite));
}

/* ---------- villas ouvertes ---------- */
var D = null, ouvert = null, attente = 0;
var villas = new Liste($('villas'), function(d) {
    var r = rang();
    r.b = el('button', 'btn petit'); r.haut.appendChild(r.b);
    r.bas = el('div', 'bas'); var l = el('div', 'ligne');
    r.champ = el('input', 'champ'); r.champ.placeholder = 'Mot de passe'; r.champ.maxLength = 64; r.champ.spellcheck = false;
    r.ok = el('button', 'btn fort', 'Entrer'); l.appendChild(r.champ); l.appendChild(r.ok);
    r.err = el('div', 'err'); r.bas.appendChild(l); r.bas.appendChild(r.err); r.e.appendChild(r.bas);
    clic(r.b, function() {
        if (!r.d.mdp) return entrer(r.d.id, '');
        ouvert = ouvert === r.d.cle ? null : r.d.cle; r.err.textContent = ''; afficher();
        if (ouvert) r.champ.focus();
    });
    function valider() { if (r.champ.value) entrer(r.d.id, r.champ.value); else r.champ.focus(); }
    clic(r.ok, valider);
    r.champ.addEventListener('keydown', function(e) { if (e.keyCode === 13) valider(); });
    return r;
}, function(r, d) {
    avatar(r.av, d.sid, d.nom); txt(r.nom, 'Villa de ' + d.nom);
    var reste = ' · ' + d.n + '/' + D.places;
    if (d.essai) sousTitre(r, 'cle', 'cle', 'À l\'essai', reste);
    else if (d.invite) sousTitre(r, 'inv', 'lettre', 'Tu es invité', reste);
    else if (d.publique) sousTitre(r, 'pub', 'monde', 'Ouverte à tous', reste);
    else sousTitre(r, 'cle', 'cle', d.mdp ? 'Mot de passe' : D.superadmin ? 'Mot de passe, pas pour toi (superadmin)' : 'Mot de passe déjà donné', reste);
    var plein = d.n >= D.places && !D.superadmin, o = ouvert === d.cle && d.mdp && !plein;
    r.b.disabled = plein || occupe(); txt(r.b, plein ? 'Pleine' : o ? 'Annuler' : 'Rejoindre');
    r.b.className = 'btn petit' + (o ? '' : ' vert'); r.ok.disabled = occupe();
    r.e.classList.toggle('ouvert', !!o);
});
function majVillas() { if (D && D.vue === 'entree') villas.maj(liste(D.villas)); }

/* ---------- entrer : la fenêtre se ferme quand on est dedans ---------- */
function occupe() { return attente > Date.now(); }
function entrer(id, mdp) {
    if (occupe()) return;
    attente = Date.now() + 4000; lua('Entrer', id, mdp); afficher();
    setTimeout(afficher, 4050);
}
function VillaRefus(s) {
    attente = paye = 0;
    var r = ouvert && villas.rangs[ouvert];
    if (r && D.vue === 'entree') { r.err.textContent = s; r.champ.focus(); r.champ.select(); }
    else { var m = $('mot'); m.textContent = s; m.classList.add('vu'); clearTimeout(m.t); m.t = setTimeout(function() { m.classList.remove('vu'); }, 4000); }
    afficher();
}

/* ---------- présents, joueurs à inviter ---------- */
var presents = new Liste($('presents'), function(d) {
    var r = rang(); r.b = el('button', 'btn petit', 'Faire sortir'); r.haut.appendChild(r.b);
    clic(r.b, function() { lua('Expulser', r.d.i); });
    r.ban = el('button', 'btn rouge petit', 'Bannir'); r.ban.title = 'Il ne pourra plus revenir tant que ta villa reste ouverte'; r.haut.appendChild(r.ban);
    clic(r.ban, function() { lua('Bannir', r.d.i); });
    return r;
}, function(r, d) {
    avatar(r.av, d.sid, d.nom); txt(r.nom, d.nom); montrer(r.b, d.sortir); montrer(r.ban, d.sortir);
    sousTitre(r, d.role === 'Propriétaire' ? 'pro' : '', null, d.role, '');
});
var joueurs = new Liste($('joueurs'), function(d) {
    var r = rang(); r.b = el('button', 'btn petit'); r.haut.appendChild(r.b);
    clic(r.b, function() { lua(r.d.banni ? 'Debannir' : 'Inviter', r.d.i); });
    return r;
}, function(r, d) {
    avatar(r.av, d.sid, d.nom); txt(r.nom, d.nom); sousTitre(r, d.banni ? 'ban' : d.ami ? 'pub' : '', null, d.banni ? 'Banni de ta villa' : d.sous || 'Joueur', '');
    var deja = d.deja && !d.banni; r.b.disabled = deja; txt(r.b, d.banni ? 'Débannir' : deja ? 'Invité' : 'Inviter'); r.b.className = 'btn petit' + (deja || d.banni ? '' : ' vert');
});
function majJoueurs() {
    var f = $('cherche').value.trim().toLowerCase();
    var t = liste(D.joueurs).filter(function(d) { return !f || d.nom.toLowerCase().indexOf(f) >= 0; });
    joueurs.maj(t); montrer($('joueurs'), t.length > 0); montrer($('videJoueurs'), t.length === 0);
    txt($('videJoueurs').firstChild, f ? 'Aucun ami connecté avec ce nom.' : 'Aucun de tes amis Steam n\'est connecté.');
}

/* ---------- accès ---------- */
var modeVu = 0, mdpConnu = null, saisieMode = 0;
function majAcces(v) {
    var mode = saisieMode || v.mode, cle = mode === 2, c = $('mdp');
    // le mot de passe enregistré remplit le champ, sauf si on est en train d'en taper un autre
    if (mdpConnu !== v.mdp) { if (mdpConnu === null || c.value === mdpConnu || document.activeElement !== c) c.value = v.mdp; mdpConnu = v.mdp; }
    if (saisieMode === v.mode) saisieMode = 0;
    $('mPublic').classList.toggle('on', !cle); $('mCle').classList.toggle('on', cle);
    montrer($('ligneMdp'), cle);
    var change = c.value !== v.mdp || v.mode !== 2;
    $('bMdp').disabled = !change; txt($('bMdp'), change ? 'Enregistrer' : 'Enregistré');
    txt($('aideAcces'), !cle ? 'N\'importe quel joueur peut entrer tant que ta villa est ouverte.'
        : 'De ' + D.mdpMin + ' à ' + D.mdpMax + ' caractères, sans espace. N\'utilise pas un mot de passe que tu as ailleurs.');
}
function enregistrer() { lua('Acces', 2, $('mdp').value); }

/* ---------- louer, prolonger : un deuxième clic confirme avant de payer ---------- */
var payer = 0, paye = 0;
function majLocation(o, v) {
    var b = $(v ? 'bProlonger' : 'bLouer'), semaine = o.jours === 7 ? 'une semaine' : o.jours + ' jours', sur = payer > Date.now(), cours = paye > Date.now();
    txt($('prix'), o.prix); txt($('duree'), 'pour ' + semaine + ', avec ton argent en poche.');
    txt($('manque'), o.manque ? 'Il te manque ' + o.manque + ' en poche.' : '');
    b.disabled = !!o.manque || cours;
    txt(b, cours ? 'Paiement...' : sur ? 'Payer ' + o.prix + ' ?' : v ? (o.manque ? 'Prolonger : il te manque ' + o.manque : 'Prolonger d\'' + semaine + ' (' + o.prix + ')') : 'Louer ' + semaine);
}
function louer() {
    if (paye > Date.now()) return;
    if (payer > Date.now()) { payer = 0; paye = Date.now() + 3000; lua('Louer'); setTimeout(afficher, 3050); }
    else { payer = Date.now() + 4000; setTimeout(afficher, 4050); }
    afficher();
}

/* ---------- essayer : quelques minutes, tout seul, une seule fois. En cours : la même colonne, pour la garder ---------- */
function majEssai(dehors, o) {
    var e = D.essai;
    txt($('tLouer'), e ? 'Ton essai : encore ' + e : o ? 'Loue ta villa' : 'Essaie une villa');
    txt($('descr'), e ? 'Pendant l\'essai, personne ne peut te rejoindre.' + (o ? ' Pour garder la villa et inviter tes amis, loue-la.' : '') : 'Une villa avec piscine sur son île, rien que pour toi et tes invités : jacuzzi, sauna, bar, télé, billard, fléchettes, soirées. Tu choisis qui entre.');
    montrer($('prix'), !!o); montrer($('duree'), !!o); montrer($('manque'), !!o); montrer($('bLouer'), !!o);
    montrer($('bEssayer'), dehors && !!(e || D.minutes)); montrer($('aideEssai'), dehors && !e && !!D.minutes);
    txt($('bEssayer'), e ? 'Retourner dans la villa' : 'Essayer ' + D.minutes + ' minutes'); $('bEssayer').disabled = occupe();
    txt($('aideEssai'), 'Gratuit, une seule fois. Tu es tout seul : personne ne peut te rejoindre.');
}

/* ---------- affichage ---------- */
function afficher() {
    if (!D) return;
    var dehors = D.vue === 'entree', v = D.mienne, o = (dehors || D.essai) && D.location || null, louable = !v && !!(o || D.essai || D.minutes), gere = !dehors && D.moi && !D.essai, large = dehors ? !!v || louable : gere || louable;
    $('fenetre').className = large ? 'large' : dehors ? '' : 'etroite';
    txt($('titre'), D.titre); txt($('sous'), D.sous);
    montrer($('cMienne'), dehors && !!v); montrer($('cLouer'), louable); montrer($('bProlonger'), !!v && !!o); if (louable) majEssai(dehors, o); if (o) majLocation(o, v); montrer($('cListe'), dehors); montrer($('cPresents'), !dehors); montrer($('cGestion'), gere);
    if (v) { var p = $(dehors ? 'placeAcces1' : 'placeAcces2'); if ($('acces').parentNode !== p) p.appendChild($('acces')); majAcces(v); }
    if (dehors) {
        if (v) { avatar($('avMoi'), D.sid, D.nom); txt($('fin'), v.fin); txt($('bMienne'), v.n > 0 ? 'Rejoindre ma villa (' + v.n + ' à l\'intérieur)' : 'Entrer dans ma villa'); $('bMienne').disabled = occupe(); }
        var t = liste(D.villas); montrer($('villas'), t.length > 0); montrer($('videVillas'), t.length === 0);
        txt($('nbVillas'), t.length ? String(t.length) : ''); majVillas();
    } else {
        txt($('nbPresents'), D.n + '/' + D.places); presents.maj(liste(D.presents)); montrer($('bFermer'), gere);
        txt($('bSortir'), gere && liste(D.presents).length > 1 ? 'Sortir (tout le monde sort)' : 'Sortir de la villa');
        if (gere) majJoueurs();
    }
    verifierSaisie();
}
function VillaMaj(d) { if (D && D.vue !== d.vue) ouvert = null; D = d; afficher(); }
function VillaFerme() { document.body.classList.add('ferme'); }

// pendant qu'on tape, la touche E ne doit pas fermer la fenêtre. Revérifié à chaque affichage : un champ
// caché ou enlevé ne prévient pas toujours qu'il a perdu la main.
var tape = false;
function verifierSaisie() {
    var a = document.activeElement, b = !!a && a.tagName === 'INPUT' && a.offsetParent !== null;
    if (b !== tape) { tape = b; lua('Saisie', b); }
}
document.addEventListener('focusin', verifierSaisie);
document.addEventListener('focusout', function() { setTimeout(verifierSaisie, 0); });

$('croix').appendChild(ico('croix'));
$('mPublic').insertBefore(ico('monde'), $('mPublic').firstChild); $('mCle').insertBefore(ico('cle'), $('mCle').firstChild);
clic($('croix'), function() { lua('Fermer'); });
$('fond').addEventListener('mousedown', function() { lua('Fermer'); });
clic($('bMienne'), function() { ouvert = null; entrer(0, ''); });
clic($('bLouer'), louer); clic($('bProlonger'), louer);
clic($('bEssayer'), function() {
    if (D.essai) return entrer(0, '');
    if (occupe()) return;
    attente = Date.now() + 4000; lua('Essayer'); afficher(); setTimeout(afficher, 4050);
});
clic($('mPublic'), function() { saisieMode = 0; lua('Acces', 1, ''); afficher(); });
// on montre le champ déjà rempli : rien ne change tant qu'on n'a pas enregistré
clic($('mCle'), function() { if (D.mienne.mode !== 2) { saisieMode = 2; afficher(); $('mdp').focus(); $('mdp').select(); } });
clic($('bMdp'), enregistrer);
$('mdp').addEventListener('input', afficher);
$('mdp').addEventListener('keydown', function(e) { if (e.keyCode === 13 && !$('bMdp').disabled) enregistrer(); });
$('cherche').addEventListener('input', majJoueurs);
clic($('bSortir'), function() { lua('Sortir'); });
var confirme = 0;
clic($('bFermer'), function() {
    var b = $('bFermer');
    if (confirme > Date.now()) return lua('FermerVilla');
    confirme = Date.now() + 3000; b.textContent = 'Faire sortir tout le monde ?';
    setTimeout(function() { b.textContent = 'Fermer la villa'; }, 3000);
});
$('photo').onload = function() { this.classList.add('ok'); };
$('photo').src = '__PHOTO__';
VillaMaj(__DONNEES__);
lua('Pret');
</script>
</body>
</html>]==]
]=])
A("addons/sunseteasy_qg/lua/","sunseteasy_qg/sh_config.lua",[=[
--[[
    QG : réglages et petites fonctions communes au serveur et au client.
]]--

local Q = SunsetQG

Q.Config = {
    -- Valeurs d'un nouveau QG (changeables pour chacun dans /qgadmin)
    Places  = 8,        -- joueurs en même temps dans une session
    Rayon   = 600,      -- taille de l'intérieur autour du point d'arrivée, en unités
    Hauteur = 260,      -- hauteur de l'intérieur au-dessus du point d'arrivée

    Distance = 90,      -- distance pour appuyer sur E (entrée et sortie)

    -- Villas (la villa elle-même est dans l'addon sunseteasy_villa)
    Villa = {
        Places        = 20,     -- joueurs en même temps dans une villa (changeable dans /qgadmin)
        Distance      = 130,    -- distance pour appuyer sur E, depuis le centre de l'objet du spawn
        MdpMin        = 4,      -- longueur du mot de passe, en caractères
        MdpMax        = 16,
        Essais        = 5,      -- mots de passe faux avant de devoir attendre...
        EssaisAttente = 60,     -- ... ce nombre de secondes
        Modele = "models/sunseteasy/villa_entree_v1/entree_villas.mdl",     -- objet animé du spawn
        -- Location avec l'argent du jeu, pour ceux qui n'ont pas de villa avec le job perso (Prix = 0 : pas de location)
        LocationPrix  = 25000000,
        LocationJours = 7,
        -- Essai gratuit, une seule fois par joueur, seul dans la villa (0 : pas d'essai)
        EssaiMinutes  = 15,
        -- Le propriétaire sort : tout le monde sort. Parti sans passer par la porte (amené par le staff, AFK, mort),
        -- il a ce nombre de secondes pour revenir.
        SansProprio   = 10,
    },

    -- Invitations
    InvitationDuree = 600,   -- s : temps pour venir une fois invité
    InvitationDelai = 10,    -- s : avant de pouvoir réinviter la même personne

    -- Refus d'entrer (pour ne pas fuir une scène)
    DelaiCombat = 20,        -- s sans donner ni prendre de dégâts
    BloquerRecherches = true, -- un joueur recherché n'entre pas, et il sort s'il le devient

    -- Armes qu'on peut tenir dans un QG (tout le reste reste rangé)
    Armes = { ["keys"] = true },

    -- Commandes DarkRP permises dans un QG. Les autres (achats, dépôts d'argent, métiers...)
    -- sont bloquées : ce qui serait posé au sol serait vu par tous les groupes.
    Commandes = {
        ["/"] = true, ["a"] = true, ["ooc"] = true, ["g"] = true, ["pm"] = true,
        ["me"] = true, ["w"] = true, ["y"] = true, ["advert"] = true, ["broadcast"] = true,
        ["channel"] = true, ["radio"] = true, ["cr"] = true, ["911"] = true,
        ["credits"] = true, ["vote"] = true,
    },
}

-- Variable réseau du joueur : numéro de sa session (0 = dehors)
Q.NW = "SunsetQG:Session"

-- Liste des QG placés sur la map. Remplie par sv_lieux.lua, reçue par le client.
-- { id, nom, places, rayon, hauteur, arrivee = Vector, yaw, entrees = { { pos = Vector, yaw } }, villa = true ou nil }
Q.Lieux = Q.Lieux or {}

-- Actions du client (net "SunsetQG:Action")
Q.ACT_PRET, Q.ACT_ENTRER, Q.ACT_SORTIR, Q.ACT_INVITER = 1, 2, 3, 4
Q.ACT_EXPULSER, Q.ACT_FERMER, Q.ACT_ADMIN, Q.ACT_MENU = 5, 6, 7, 8
Q.ACT_ACCES, Q.ACT_LISTE = 9, 10
Q.ACT_BANNIR, Q.ACT_DEBANNIR = 11, 12
Q.ACT_LOUER, Q.ACT_ESSAYER = 13, 14

-- Accès à une villa, choisi par son propriétaire
Q.PUBLIC, Q.MOTDEPASSE = 1, 2

-- 25000000 -> « 25 000 000 € »
function Q.Argent(n)
    local s = ("%d"):format(math.floor(n)):reverse():gsub("(%d%d%d)", "%1 "):reverse()
    return string.Trim(s) .. " €"
end

function Q.Date(iFin)
    return os.date("%d/%m/%Y", iFin) .. " à " .. os.date("%H:%M", iFin)
end

function Q.Lieu(iId)
    for _, l in ipairs(Q.Lieux) do
        if l.id == iId then return l end
    end
end

-- Numéro de la session où se trouve ce joueur (0 = aucune)
function Q.SessionDe(ply)
    return ply:GetNWInt(Q.NW, 0)
end

-- Staff en mode spectateur (!spectate) : session du joueur qu'il regarde, -1 quand il ne regarde personne
Q.NWVue = "SunsetQG:Vue"

-- « Ce QG est plein » ou « Cette villa est pleine », selon le lieu
function Q.Dire(l, sQG, sVilla)
    return l and l.villa and sVilla or sQG
end

-- Le QG est utilisable : un intérieur et au moins une entrée
function Q.Pret(l)
    return l.arrivee ~= nil and #l.entrees > 0
end

-- Position à l'intérieur de ce QG ? (cylindre autour du point d'arrivée)
function Q.DansLieu(l, v)
    local a = l.arrivee
    if not a then return false end
    local dz = v.z - a.z
    if dz < -64 or dz > l.hauteur then return false end
    local dx, dy = v.x - a.x, v.y - a.y
    return dx * dx + dy * dy < l.rayon * l.rayon
end

-- Point à viser pour appuyer sur E, et la distance. Pour une villa : l'objet posé devant l'entrée.
function Q.PointEntree(l, e)
    if not l.villa then return e.pos, Q.Config.Distance end
    return e.pos + Angle(0, e.yaw, 0):Forward() * 100, Q.Config.Villa.Distance
end

-- Le joueur est-il à portée de ce point (au sol), en le regardant ? Tout contre, on ne regarde pas l'angle.
function Q.APortee(ply, vPoint, iDistance)
    local d = iDistance or Q.Config.Distance
    local v = ply:GetPos()
    local dx, dy, dz = vPoint.x - v.x, vPoint.y - v.y, vPoint.z - v.z
    local d2 = dx * dx + dy * dy
    if d2 > d * d or math.abs(dz) > 72 then return false end
    if d2 < 40 * 40 then return true end
    local a = ply:EyeAngles():Forward()
    local n = math.sqrt(d2) * math.sqrt(a.x * a.x + a.y * a.y)
    return n < 0.01 or (dx * a.x + dy * a.y) / n > 0.4
end

-- Entrée à portée : le QG et le numéro de l'entrée
function Q.EntreeProche(ply)
    for _, l in ipairs(Q.Lieux) do
        if Q.Pret(l) then
            for i, e in ipairs(l.entrees) do
                if Q.APortee(ply, Q.PointEntree(l, e)) then return l, i end
            end
        end
    end
end

-- Staff en service : pas concerné par les blocages (armes, props...)
function Q.Staff(ply)
    return ply.IsInAdminMod ~= nil and ply:IsInAdminMod() == true
end
]=])
A("addons/sunseteasy_saisons/lua/","sunseteasy_saisons/cartes/rp_rockford_v2b.lua",[=[
--[[
    SunsetEasyRP - Saisons
    Donnees de la carte rp_rockford_v2b

    GENERE par _sources/sunseteasy_automn/build_carte.py a partir de la BSP : ne pas modifier a la
    main (sauf M.deco et les reglages d'ambiance, recopies tels quels a la prochaine generation).
]]--

SunsetSaisons = SunsetSaisons or {}
SunsetSaisons.Cartes = SunsetSaisons.Cartes or {}

local M = {}

-- Texture d'origine -> texture d'automne (fournie par l'addon)
M.textures = {
    ["models/props_foliage/r_maple1"] = "sunseteasy_automn/rockford/r_maple1",
    ["models/props_foliage/r_maple2"] = "sunseteasy_automn/rockford/r_maple2",
    ["models/props_foliage/branches_003"] = "sunseteasy_automn/rockford/branches_003",
    ["models/props_foliage/urban_trees_branches03_mip0"] = "sunseteasy_automn/rockford/urban_trees_branches03",
    ["nature/clifftrees_cardboard01a"] = "sunseteasy_automn/rockford/clifftrees_cardboard01a",
    ["nature/clifftrees_cardboard02a"] = "sunseteasy_automn/rockford/clifftrees_cardboard02a",
    ["nature/ground_grass03"] = "sunseteasy_automn/rockford/ground_grass03",
    ["ajacks/ajacks_grass01"] = "sunseteasy_automn/rockford/ajacks_grass01",
}

-- Materiaux (monde, patchs de cubemap, modeles) qui utilisent ces textures
M.materiaux = {
    "ajacks/ajacks_grass01",
    "maps/rp_rockford_v2b/statua/nature/rockfordgrass1_noprop_wvt_patch",
    "models/ocrp/3dsky/ground_grass03",
    "models/props_foliage/branches_003",
    "models/props_foliage/r_maple1",
    "models/props_foliage/r_maple2",
    "models/props_foliage/urban_trees_branches03_medium",
    "nature/clifftrees_cardboard01a",
    "nature/clifftrees_cardboard02a",
    "nature/ground_grass03",
    "statua/nature/blendgrasssand01",
    "statua/nature/rockfordgrass1",
    "statua/nature/rockfordgrass1_noprop",
}

-- Ambiance : brouillard chaud qui cache aussi la coupure du farz (7500) de la carte
M.brouillard = { debut = 300, fin = 7300, densite = 0.62, couleur = { 196, 176, 150 } }
M.ciel = { teinte = Vector(1.30, 1.14, 0.92) }   -- multiplie le $color du ciel d'origine

-- Types d'arbres : houppier {z bas, z haut, rayon}, tapis au sol {rayon, feuilles}, chute (feuilles/s)
M.types_arbres = {
    [1] = { houppier = { 230, 600, 230 }, sol = { 300, 330 }, chute = 0.55 },   -- r_maple1.mdl
    [2] = { houppier = { 130, 300, 105 }, sol = { 170, 210 }, chute = 0.35 },   -- maple_001_l.mdl
    [3] = { houppier = { 130, 280, 72 }, sol = { 125, 150 }, chute = 0.28 },   -- urban_streettree01.mdl
}

-- Arbres a feuilles caduques : x, y, z, type (323 arbres)
M.arbres = {
    -6785, -7298, 8, 2, -7296, -7296, 8, 2, -7807, -7296, 8, 2, -8578, -7295, 8, 2, -9702, -6146, 8, 2, -9727, -1664, 8, 2,
    -9716, -1152, 8, 2, -9717, -626, 8, 2, -9717, -129, 8, 2, -8893, 1763, 8, 2, -10120, 1560, 8, 2, -9793, 1557, 8, 2,
    -728, 8703, 544, 2, -308, 8704, 544, 2, 179, 8705, 544, 2, 594, 8706, 544, 2, -1208, 8707, 544, 2, -1641, 8706, 544, 2,
    9124, 3984, 1544, 2, 8817, 3944, 1544, 2, 8776, 3248, 1544, 2, 8016, 3238, 1544, 2, 8118, 2973, 1544, 2, 9363, 2536, 1544, 2,
    8918, 2596, 1544, 2, 8405, 2581, 1544, 2, 7901, 2539, 1544, 2, 8801, 2912, 1544, 2, 9451, 3204, 1544, 2, 9285, 3631, 1544, 2,
    8506, 3290, 1544, 2, 10610, 2661, 1544, 2, 10964, 709, 1544, 2, 9954, 1667, 1544, 2, 9964, 800, 1544, 2, 7572, 1334, 1544, 2,
    7517, 1810, 1544, 2, 11678, 2957, 1544, 2, 11360, 2684, 1544, 2, 11686, 3270, 1544, 2, 9427, 5086, 1544, 2, 9405, 7577, 1544, 2,
    10030, 6922, 1544, 2, 9680, 6464, 1544, 2, 11154, 6972, 1544, 2, 11942, 7212, 1544, 2, 11486, 6090, 1544, 2, 11751, 5636, 1544, 2,
    10317, 5719, 1544, 2, 7927, 6240, 1544, 2, 7836, 7449, 1544, 2, -7488, -2080, 8, 3, -6416, -3392, 8, 3, -3840, -6560, 8, 3,
    -2144, -3584, 8, 3, -7008, 3104, 8, 3, -6432, 1984, 8, 3, -8768, 448, 8, 3, -8992, -5072, 8, 3, -7136, -4352, 8, 3,
    -2656, -3584, 8, 3, -3550, -7727, 0, 3, 2582, 3479, 544, 3, 2573, 1930, 544, 3, -8992, -960, 8, 3, 2572, 2704, 544, 3,
    -3559, -7282, 0, 3, -3520, -2656, 8, 3, -7008, -5792, 8, 3, -9504, -2912, 8, 3, -7008, 2080, 8, 3, -6432, 3008, 8, 3,
    -9504, 416, 8, 3, -2720, -6496, 8, 3, -6432, -5760, 8, 3, -7196, -2798, 8, 3, -8824, -2744, 8, 3, -9504, -5088, 8, 3,
    -5312, -6240, 8, 2, -3968, -6240, 8, 2, -448, -5984, 64, 3, -448, -5728, 64, 3, 9723, 6878, 1545, 1, 11702, 5886, 1543, 1,
    9325, 3914, 1545, 1, 8791, 3675, 1545, 1, 8408, 3851, 1545, 1, 7897, 3793, 1545, 1, 7907, 3079, 1545, 1, 8410, 3073, 1545, 1,
    8905, 3131, 1545, 1, 9353, 2965, 1545, 1, 10376, 1006, 1545, 1, 11549, 1991, 1545, 1, 7508, 1457, 1545, 1, 7981, 6548, 1545, 1,
    2956, 8268, 565, 1, 2586, 9000, 572, 1, -48, 6198, 555, 1, 1454, 4432, 545, 1, 930, 338, 560, 1, 468, -1937, 214, 1,
    2113, -1153, 339, 1, 1051, -3806, 94, 1, 1714, -2310, 47, 1, 53, -7573, 87, 1, -1730, -7574, 0, 1, -5947, -6082, 21, 1,
    -611, -13324, 75, 1, 1737, -13926, 340, 1, 2748, -14364, 411, 1, 4473, -13755, 328, 1, 8163, -12514, 313, 1, 9529, -13058, 296, 1,
    10521, -11832, 313, 1, 11816, -11528, 301, 1, 13359, -9681, 282, 1, 14014, -6905, 286, 1, 13878, -3874, 264, 1, 12356, -3997, 313, 1,
    11077, -3230, 379, 1, 11176, -5008, 371, 1, 11450, -6106, 321, 1, 11518, -6994, 313, 1, 10582, -6524, 386, 1, 10130, -5901, 438, 1,
    9774, -4612, 533, 1, 9114, -5324, 664, 1, 8373, -4374, 963, 1, 6932, -4326, 1242, 1, 6214, -4954, 1269, 1, 6522, -6240, 1034, 1,
    7479, -6736, 867, 1, 7317, -5326, 1075, 1, 7962, -7696, 682, 1, 8778, -8666, 495, 1, 8246, -9771, 436, 1, 8309, -10994, 315, 1,
    10711, -4110, 438, 1, 10519, -7988, 338, 1, 9380, -9420, 360, 1, 6315, -10533, 449, 1, 6535, -8839, 735, 1, 6118, -7200, 980, 1,
    4751, -3869, 1423, 1, 4852, -5509, 1219, 1, 4716, -7531, 958, 1, 4702, -9677, 680, 1, 4480, -11136, 318, 1, 6132, -14189, 230, 1,
    6929, -3138, 1426, 1, 8704, -3393, 1028, 1, 7041, -2179, 1526, 1, 9731, -2429, 1531, 1, 11651, -2272, 1538, 1, 14947, 1597, 1371, 1,
    14952, -12, 1379, 1, 14934, -1940, 1359, 1, 14946, 4756, 1393, 1, 14969, 6028, 1384, 1, 14942, 7462, 1393, 1, 15012, 8580, 1344, 1,
    14915, 14909, 1373, 1, 13192, 14657, 1526, 1, 11804, 14599, 1529, 1, 10638, 14640, 1513, 1, 8628, 14432, 1479, 1, 5991, 14621, 1414, 1,
    3299, 14464, 896, 1, -888, 14501, 448, 1, -3344, 14692, 513, 1, -4903, 15104, 620, 1, -6987, 15220, 701, 1, -6027, 14516, 629, 1,
    -8209, 14961, 621, 1, -9377, 15025, 627, 1, -11198, 14957, 492, 1, -12469, 14989, 505, 1, -13688, 15036, 505, 1, -14907, 14919, 505, 1,
    -14047, 13734, 464, 1, -8222, 13639, 678, 1, -11740, 13727, 478, 1, -4374, 13777, 560, 1, 955, 13825, 560, 1, 9755, 13469, 1392, 1,
    10982, 13127, 1529, 1, 12311, 13340, 1528, 1, 13349, 12123, 1529, 1, 13300, 13187, 1528, 1, 12315, 10896, 1529, 1, -2097, 11512, 505, 1,
    -3320, 12143, 538, 1, -5816, 12241, 711, 1, -7824, 12248, 687, 1, -12456, 12168, 491, 1, -13779, 10979, 400, 1, -14725, 9590, 402, 1,
    -13744, 8715, 168, 1, -12508, 7533, 16, 1, -12024, 10033, 259, 1, -14776, 6424, 344, 1, -13633, 5668, 120, 1, -14930, 3912, 398, 1,
    -13816, 4114, 359, 1, -14915, 1777, 413, 1, -13839, 1619, 376, 1, -15047, -1045, 320, 1, -13909, -356, 209, 1, -14685, 651, 435, 1,
    -14797, -2683, 276, 1, -13764, -3629, 66, 1, -13977, -2019, 48, 1, -14796, -5413, 436, 1, -14848, -7377, 423, 1, -13936, -8149, 242, 1,
    -14030, -6795, 294, 1, -15124, -3863, 327, 1, -14877, -9874, 71, 1, -13828, -10837, -2, 1, -14852, -13458, 170, 1, -14840, -14910, 444, 1,
    -13548, -14818, 328, 1, -13634, -13786, 148, 1, -11812, -13486, 89, 1, -11207, -15008, 253, 1, -9741, -13196, -7, 1, -10809, -13601, 58, 1,
    -9670, -15106, 31, 1, -7026, -14812, 115, 1, -7220, -13334, -7, 1, -6149, -13462, 33, 1, -5140, -13856, 60, 1, -3213, -14279, 84, 1,
    -3850, -13755, 43, 1, -4473, -14582, 120, 1, -2092, -13679, 25, 1, -944, -14447, 142, 1, 785, -14257, 358, 1, -2944, 1706, 512, 1,
    -3160, 2839, 452, 1, -3160, 3704, 496, 1, -3572, 6108, 392, 1, -3456, 7428, 470, 1, -3249, 8605, 459, 1, -3796, 9858, 350, 1,
    -5164, 3889, -13, 1, -4765, 2995, 85, 1, -5113, 5654, 34, 1, -4690, 8840, 160, 1, -5320, 9619, 160, 1, -6354, 9654, -5, 1,
    -9435, 9797, 1, 1, 864, -2932, 1, 1, -875, -7527, 16, 1, -1609, -6516, 16, 1, -12620, -14470, 260, 1, 12080, -7952, 313, 1,
    12315, -6361, 313, 1, 9354, -7888, 415, 1, 8956, -6468, 595, 1, 9748, -7018, 420, 1, 7925, -5836, 916, 1, 9557, -3626, 675, 1,
    7565, -3408, 1338, 1, 6988, -8467, 721, 1, 7116, -9777, 538, 1, 10074, -10348, 313, 1, 1550, 12315, 687, 1, 5032, 5667, 1080, 1,
    5168, 6987, 1088, 1, 5456, 6754, 1192, 2, 5020, 7875, 1009, 2, 5316, 8145, 1036, 2, 4872, 6974, 872, 2, 4529, 4905, 533, 2,
    4046, 5477, 528, 2, 2323, 7525, 536, 2, 1584, 10107, 536, 2, 1985, 10065, 536, 2, 379, 10084, 536, 2, -599, 10080, 536, 2,
    -1579, 9972, 536, 2, -2185, 10135, 536, 2, 1737, 6823, 566, 2, 1066, 6672, 566, 2, -234, 6818, 549, 2, 1771, 4593, 536, 2,
    3529, 5684, 532, 2, 2254, 1172, 536, 2, 1722, 1301, 536, 2, 1322, 1150, 536, 2, 152, 1147, 536, 2, 886, 1116, 536, 2,
    1349, 1729, 536, 2, 1240, 2825, 536, 2, 1368, 3655, 536, 2, -297, 5448, 548, 2, 493, 5515, 566, 2, 1698, 5417, 566, 2,
    -7413, -3572, 0, 2, -7385, -4358, 0, 2, -7802, -4068, 0, 2, -8093, -4419, 0, 2, -1886, -4359, 0, 2, -895, -4362, 6, 2,
    582, -6706, 40, 2, -372, -6670, 40, 2, 1170, -5797, 44, 2, -13845, -5587, 239, 1, 10508, -9400, 315, 1, 10736, -10212, 315, 1,
    -6272, -4128, 1, 1, -6416, -3136, 8, 3, -720, 1488, 544, 2, -720, 1856, 544, 2, -544, 2304, 543, 3, -544, 2688, 543, 3,
    -9984, -1888, 8, 2, 348, 9867, 548, 1, 997, 10015, 536, 2, 733, 9822, 544, 2, -93, 9900, 536, 2,
}

-- Lampadaires : x, y, z, lacet
M.lampadaires = {
    -4160, -2055, 8, 180, -3174, -2059, 8, 180, -5182, -2058, 8, 180, -6249, -2096, 8, 180, -8272, -2096, 8, 180, -9798, -1982, 8, 180,
    -11219, -2101, 0, 180, -3062, -6576, 8, 180, -4250, -6576, 8, 180, -6010, -6576, 8, 180, -7088, -6568, 8, 180, -8371, -6576, 8, 180,
    -7009, 5272, 8, 180, -8767, 5264, 8, 180, -2254, 5413, 536, 180, -773, 5261, 536, 180, 853, 5313, 574, 180, 1215, 7440, 544, 180,
    -249, 7440, 544, 180, -2090, 7440, 544, 180, -2166, -8260, 0, 90, -2144, -7264, 0, 90, -2144, -5206, 8, 90, -2160, -3917, 8, 90,
    -2048, -2080, 8, 180, -6448, -5494, 8, 90, -6448, -3978, 8, 90, -6448, -1339, 8, 90, -6448, 139, 8, 90, -6448, 1412, 8, 90,
    -6448, 2807, 8, 90, -6448, 4515, 8, 90, -6456, 6009, 8, 90, -6429, 7245, 0, 90, -6456, 8527, 8, 90, -9008, 8611, 8, 90,
    -9008, 7426, 8, 90, -9008, 6200, 8, 90, -9008, 4378, 8, 90, -9008, 3194, 8, 90, -9008, 1848, 8, 90, -9008, -519, 8, 90,
    -9008, -4796, 8, 90, -9008, -5973, 8, 90, -48, 450, 544, 90, -48, 1609, 544, 90, -48, 2804, 544, 90, -48, 4379, 544, 90,
    3312, 5883, 544, 90, -2352, 5962, 544, 90, -2352, 8347, 544, 90, -2352, 9939, 544, 90, 7528, 4145, 1544, 90, 7520, 2756, 1544, 90,
    9696, 2740, 1544, 270, 9696, 4156, 1544, 270, -2400, -12128, -7, 0, 5080, -11416, 315, 270, -13392, -12142, -16, 0, -12785, -2683, -7, 0,
    -12790, 6611, -8, 0, -13332, 13353, 504, 180, -13320, 14518, 504, 270, -2298, 13351, 511, 90, -2347, 14526, 504, 90, 7267, 13329, 1527, 180,
    13866, 11292, 1528, 180, 14301, 13593, 1536, 90, 14291, 14495, 1528, 90, 14304, 6504, 1536, 90, 32, -1901, 232, 90,
}

-- Bancs : x, y, z, lacet, longueur
M.bancs = {
    -2077, -3324, 9, 0, 100, -6364, -5631, 8, 0, 100, -6358, -3710, 8, 0, 100, -8692, -2851, 9, 0, 100, -8920, -5456, 8, 0, 100,
    -8928, -1345, 9, 0, 100, -8693, 1348, 8, 0, 100, 1776, 5828, 575, 180, 100, 1780, 6287, 575, 180, 100, -2733, -3502, 9, 180, 100,
    -7246, -3822, 8, 180, 100, -9574, -4063, 9, 180, 100, -9577, -608, 8, 180, 100, 958, 7526, 545, 90, 100, -4936, -6490, 8, 90, 100,
    -7835, -6482, 9, 90, 100, -8237, -2719, 9, 270, 100, -3190, -7140, 8, 270, 100, -850, 6885, 537, 270, 100, 804, 8476, 544, 270, 100,
    -12, 8474, 544, 270, 100, -1822, 8930, 544, 90, 100, -987, 8938, 544, 90, 100, -771, 7552, 544, 90, 100, -2082, 7552, 544, 90, 100,
    8688, 3840, 1544, 0, 100, 8688, 3072, 1544, 0, 100, 8128, 3554, 1544, 90, 100, 8128, 3358, 1544, 270, 100, 9120, 3360, 1544, 270, 100,
    9120, 3552, 1544, 90, 100, -4928, -5728, 64, 270, 100, -4352, -5728, 64, 270, 100, -3840, -4736, 64, 0, 100, -3840, -4992, 64, 0, 100,
    -3840, -5248, 64, 0, 100, -3840, -5504, 64, 0, 100, -5056, -5024, 64, 0, 96, -5056, -4928, 64, 0, 96, -5056, -4640, 64, 0, 96,
    -5056, -4736, 64, 0, 96, -4960, -4640, 64, 0, 96, -4960, -4736, 64, 0, 96, -4960, -4928, 64, 0, 96, -4960, -5024, 64, 0, 96,
    -4864, -4640, 64, 0, 96, -4864, -4736, 64, 0, 96, -4864, -4928, 64, 0, 96, -4864, -5024, 64, 0, 96, -4768, -4640, 64, 0, 96,
    -4768, -4736, 64, 0, 96, -4768, -4928, 64, 0, 96, -4768, -5024, 64, 0, 96, -4672, -4640, 64, 0, 96, -4672, -4736, 64, 0, 96,
    -4672, -4928, 64, 0, 96, -4672, -5024, 64, 0, 96, 2448, 4096, 544, 180, 100, 2450, 2561, 544, 180, 100, 2446, 1402, 544, 180, 100,
    -6158, -2730, 6, 270, 100, -1232, 4192, 545, 90, 100, -1648, 4192, 545, 90, 100, -1368, 4647, 544, 90, 100, -1512, 4648, 544, 90, 100,
    -896, 2200, 544, 270, 100, -936, 2648, 544, 180, 100, -1344, 8032, 544, 0, 100, -1472, 8032, 544, 180, 100,
}

-- Centre-ville (mairie + parking) : zone des decorations automatiques
-- (gerbe de mais au pied des lampadaires, citrouille a cote des bancs en exterieur)
M.centre = { pos = Vector(-5000, -4700, 0), rayon = 3200 }

-- Decorations par defaut : { objet, x, y, z, lacet, echelle, skin, empile }
-- z indicatif (recale au sol en jeu) ; empile = hauteur au-dessus du sol (objet pose sur un autre)
M.deco = {
    { "epouvantail", -6080, -5700, 8, 245, 1, 0 },
    { "botte_paille", -5985, -5812, 8, 0, 1, 0 },
    { "botte_paille", -5985, -5788, 8, 0, 1, 0 },
    { "botte_paille", -5985, -5800, 8, 90, 1, 0, 18 },
    { "citrouille", -5985, -5796, 8, 20, 1, 0, 36 },
    { "citrouille", -6150, -5620, 8, 10, 1.2, 0 },
    { "citrouille", -6120, -5790, 8, 70, 0.9, 1 },
    { "citrouille", -6030, -5610, 8, 130, 1.4, 0 },
    { "citrouille", -6195, -5720, 8, 200, 0.8, 2 },
    { "citrouille", -5930, -5690, 8, 250, 1.1, 1 },
    { "citrouille", -6060, -5870, 8, 300, 0.7, 3 },
    { "citrouille", -6235, -5850, 8, 40, 1, 0 },
    { "citrouille", -5905, -5755, 8, 160, 0.8, 2 },
    { "bottes_mais", -6265, -5590, 8, 0, 1, 0 },
    { "bottes_mais", -5895, -5890, 8, 60, 1, 0 },
    { "bottes_mais", -6290, -5960, 8, 120, 1, 0 },
    { "cagette_pommes", -5935, -5850, 8, -20, 1, 0 },
    { "tas_feuilles", -6040, -6150, 8, 0, 1, 0 },
    { "tas_feuilles", -6190, -6330, 8, 90, 0.8, 0 },
    { "rateau", -6010, -6200, 8, 30, 1, 0 },
    { "chrysantheme", -5012, -6367, 8, 0, 1, 0 },
    { "chrysantheme", -4844, -6367, 8, 40, 1, 1 },
    { "chrysantheme", -4436, -6367, 8, 80, 1, 2 },
    { "chrysantheme", -4268, -6367, 8, 120, 1, 0 },
    { "citrouille", -4960, -6428, 8, 30, 1.2, 0 },
    { "citrouille", -4905, -6430, 8, 90, 0.85, 1 },
    { "citrouille", -4380, -6428, 8, 150, 1.2, 0 },
    { "citrouille", -4325, -6430, 8, 210, 0.8, 2 },
    { "chrysantheme", -4790, -6035, 8, 10, 1.1, 1 },
    { "chrysantheme", -4530, -6035, 8, 50, 1.1, 2 },
    { "citrouille", -4822, -6070, 8, 0, 1.3, 0 },
    { "citrouille", -4498, -6070, 8, 180, 1.3, 1 },
    { "tas_feuilles", -5250, -6285, 8, 20, 0.8, 0 },
    { "citrouille", -5365, -6205, 8, 60, 1, 0 },
    { "citrouille", -5350, -6292, 8, 120, 0.75, 3 },
    { "tas_feuilles", -4030, -6285, 8, 200, 0.8, 0 },
    { "citrouille", -3915, -6205, 8, 240, 1.1, 1 },
    { "botte_paille", -3850, -6390, 8, 90, 1, 0 },
    { "citrouille", -3850, -6394, 8, 0, 0.9, 0, 18 },
    { "citrouille", -3880, -6338, 8, 45, 1.3, 0 },
    { "citrouille", -3885, -6432, 8, 100, 0.9, 3 },
    { "bottes_mais", -3845, -6090, 0, 0, 1, 0 },
    { "bottes_mais", -2742, -6440, 8, 0, 1, 0 },
    { "bottes_mais", -2792, -6477, 8, 45, 1, 0 },
    { "tas_feuilles", -2712, -6505, 8, 30, 0.55, 0 },
    { "citrouille", -2695, -6478, 8, 20, 1.2, 0 },
    { "citrouille", -2745, -6522, 8, 140, 0.85, 1 },
    { "chrysantheme", -2742, -6398, 8, 0, 1, 1 },
    { "chrysantheme", -2850, -6477, 8, 60, 1, 2 },
    { "botte_paille", -2738, -6348, 8, 90, 1, 0 },
    { "botte_paille", -2738, -6300, 8, 90, 1, 0 },
    { "citrouille", -2738, -6348, 8, 0, 1, 0, 18 },
    { "citrouille", -2716, -6320, 8, 70, 1.3, 2 },
    { "citrouille", -2740, -6268, 8, 200, 0.8, 3 },
    { "botte_paille", -2905, -6478, 8, 0, 1, 0 },
    { "citrouille", -2905, -6478, 8, 30, 1.1, 1, 18 },
    { "citrouille", -2950, -6482, 8, 110, 0.8, 0 },
    { "chrysantheme", -2995, -6478, 8, 90, 1, 0 },
    { "epouvantail", -1905, -6600, 0, 190, 1, 0 },
    { "botte_paille", -1800, -6700, 0, 0, 1, 0 },
    { "botte_paille", -1800, -6676, 0, 0, 1, 0 },
    { "botte_paille", -1800, -6688, 0, 90, 1, 0, 18 },
    { "citrouille", -1800, -6684, 0, 20, 1, 0, 36 },
    { "citrouille", -1850, -6625, 0, 10, 1.2, 0 },
    { "citrouille", -1755, -6640, 0, 70, 0.9, 1 },
    { "citrouille", -1745, -6728, 0, 130, 1.3, 0 },
    { "citrouille", -1880, -6735, 0, 200, 0.8, 2 },
    { "citrouille", -1960, -6555, 0, 250, 1, 3 },
    { "citrouille", -1700, -6690, 0, 300, 0.7, 1 },
    { "cagette_pommes", -1850, -6700, 0, 20, 1, 0 },
    { "bottes_mais", -2110, -6300, 0, 0, 1, 0 },
    { "bottes_mais", -2110, -6770, 0, 60, 1, 0 },
    { "bottes_mais", -1180, -6770, 0, 120, 1, 0 },
    { "tas_feuilles", -1560, -6585, 0, 0, 1, 0 },
    { "tas_feuilles", -1690, -6445, 0, 90, 0.8, 0 },
    { "rateau", -1500, -6630, 0, 150, 1, 0 },
    { "chrysantheme", -1900, -6305, 0, 0, 1, 1 },
    { "chrysantheme", -1500, -6305, 0, 40, 1, 2 },
    { "chrysantheme", -1180, -6305, 0, 80, 1, 0 },
    { "tombe_nom", -5790, -6395, 8, 272, 1, 0 },
    { "tombe_nom", -5720, -6395, 8, 267, 1, 0 },
    { "tombe_nom", -5650, -6395, 8, 274, 1, 0 },
    { "tombe_nom", -5580, -6395, 8, 268, 1, 0 },
    { "tombe_nom", -5790, -6295, 8, 266, 1, 0 },
    { "tombe_nom", -5720, -6295, 8, 273, 1, 0 },
    { "tombe_nom", -5650, -6295, 8, 269, 1, 0 },
    { "tombe_nom", -5580, -6295, 8, 275, 1, 0 },
    { "tombe_nom", -5790, -6195, 8, 273, 1, 0 },
    { "tombe_nom", -5720, -6195, 8, 265, 1, 0 },
    { "tombe_nom", -5650, -6195, 8, 272, 1, 0 },
    { "tombe_nom", -5580, -6195, 8, 268, 1, 0 },
    { "tombe_nom", -5790, -6095, 8, 268, 1, 0 },
    { "tombe_nom", -5720, -6095, 8, 274, 1, 0 },
    { "tombe_nom", -5650, -6095, 8, 267, 1, 0 },
    { "tombe_nom", -5580, -6095, 8, 271, 1, 0 },
    { "croix_tombale", -5870, -6390, 8, 268, 1, 0 },
    { "squelette_terre", -5880, -6240, 8, 250, 1, 0 },
    { "lanterne", -5845, -6440, 8, 20, 1, 0 },
    { "lanterne", -5535, -6440, 8, 340, 1, 0 },
    { "fantome", -5685, -6245, 8, 290, 1, 0 },
    { "toile_araignee", -5947, -6102, 21, 270, 1, 0, 40 },
    { "chaudron", -4640, -6230, 8, 0, 1, 0 },
    { "citrouille_sculptee", -4600, -6275, 8, 312, 1.1, 0 },
    { "citrouille_sculptee", -4685, -6272, 8, 223, 1, 1 },
    { "citrouille_sculptee", -4640, -6182, 8, 90, 0.9, 2 },
    { "lanterne", -4765, -6062, 8, 0, 1, 0 },
    { "lanterne", -4555, -6062, 8, 0, 1, 0 },
    { "toile_araignee", -5312, -6256, 8, 270, 1, 0, 36 },
    { "toile_araignee", -3968, -6256, 8, 270, 1, 0, 36 },
    { "fantome", -3990, -6320, 8, 200, 1, 0 },
    { "pierre_tombale", -3860, -6200, 8, 180, 1, 1 },
    { "lanterne", -2738, -6300, 8, 10, 1, 0, 18 },
    { "lanterne", -2830, -6478, 8, 340, 1, 0 },
    { "fantome", -2690, -6450, 8, 225, 1, 0 },
    { "toile_araignee", -2708, -6508, 8, 315, 0.8, 0, 36 },
    { "citrouille_sculptee", -2688, -6520, 8, 315, 1.2, 0 },
    { "fantome", -1640, -6470, 0, 200, 1.1, 0 },
    { "lanterne", -1830, -6650, 0, 0, 1, 0 },
    { "squelette_terre", -1420, -6700, 0, 200, 1, 0 },
    { "pierre_tombale", -1360, -6620, 0, 215, 1, 2 },
    { "toile_araignee", -1629, -6516, 0, 180, 1, 0, 40 },
    { "citrouille_sculptee", -1980, -6620, 0, 180, 1.2, 1 },
}

-- Anciennes positions par defaut ("objet@x,y") : retirees d'un fichier data qui les contient encore
-- telles quelles (la nouvelle position est ajoutee a la place)
M.deco_anciennes = {
    "tombe_nom@-6340,-6400", "tombe_nom@-6270,-6400", "tombe_nom@-6200,-6400", "tombe_nom@-6130,-6400",
    "tombe_nom@-6340,-6300", "tombe_nom@-6270,-6300", "tombe_nom@-6200,-6300", "tombe_nom@-6130,-6300",
    "tombe_nom@-6340,-6200", "tombe_nom@-6270,-6200", "tombe_nom@-6200,-6200", "tombe_nom@-6130,-6200",
    "tombe_nom@-6340,-6100", "tombe_nom@-6270,-6100", "tombe_nom@-6200,-6100", "tombe_nom@-6130,-6100",
    "croix_tombale@-6065,-6400", "squelette_terre@-6070,-6275", "lanterne@-6385,-6450", "lanterne@-6085,-6450",
    "fantome@-6235,-6250", "tas_feuilles@-5780,-6300",
}

SunsetSaisons.Cartes["rp_rockford_v2b"] = M
]=])
A("addons/sunseteasy_saisons/lua/","sunseteasy_saisons/cartes/rp_rockford_v2b_hiver.lua",[=[
-- GENERE par _sources/sunseteasy_hiver/build_textures.py a partir de la BSP : ne pas modifier a la main.
-- Textures de la carte remplacees cote client pendant l'hiver (la carte n'est pas modifiee).

SunsetSaisons = SunsetSaisons or {}
SunsetSaisons.Cartes = SunsetSaisons.Cartes or {}
SunsetSaisons.Cartes["rp_rockford_v2b"] = SunsetSaisons.Cartes["rp_rockford_v2b"] or {}

SunsetSaisons.Cartes["rp_rockford_v2b"].hiver = {
    textures = {
        ["ajacks/ajacks_grass01"] = "sunseteasy_saisons/rockford_hiver/neige_herbe",
        ["building_template/roof_template001a"] = "sunseteasy_saisons/rockford_hiver/roof_template001a",
        ["buildings/asph_shingles01"] = "sunseteasy_saisons/rockford_hiver/asph_shingles01",
        ["buildings/asph_shingles02_a"] = "sunseteasy_saisons/rockford_hiver/asph_shingles02_a",
        ["buildings/roof07"] = "sunseteasy_saisons/rockford_hiver/roof07",
        ["buildings/roof08"] = "sunseteasy_saisons/rockford_hiver/roof08",
        ["concrete/urban_sidewalk_02a"] = "sunseteasy_saisons/rockford_hiver/urban_sidewalk_02a",
        ["cs_assault/pavement001a"] = "sunseteasy_saisons/rockford_hiver/pavement001a",
        ["de_dust/groundsand03"] = "sunseteasy_saisons/rockford_hiver/groundsand03",
        ["metal/metalroof008a"] = "sunseteasy_saisons/rockford_hiver/metalroof008a",
        ["metal/offroofa"] = "sunseteasy_saisons/rockford_hiver/offroofa",
        ["models/props_foliage/branches_003"] = "sunseteasy_saisons/rockford_hiver/branches_003",
        ["models/props_foliage/r_maple1"] = "sunseteasy_saisons/rockford_hiver/r_maple1",
        ["models/props_foliage/r_maple2"] = "sunseteasy_saisons/rockford_hiver/r_maple2",
        ["models/props_foliage/urban_trees_branches03_mip0"] = "sunseteasy_saisons/rockford_hiver/urban_trees_branches03",
        ["nature/clifftrees_cardboard01a"] = "sunseteasy_saisons/rockford_hiver/clifftrees_cardboard01a",
        ["nature/clifftrees_cardboard02a"] = "sunseteasy_saisons/rockford_hiver/clifftrees_cardboard02a",
        ["nature/ground_grass03"] = "sunseteasy_saisons/rockford_hiver/neige_herbe",
        ["nature/r_dirt1"] = "sunseteasy_saisons/rockford_hiver/r_dirt1",
        ["ocrp/urban/sidewalk2"] = "sunseteasy_saisons/rockford_hiver/sidewalk2",
        ["wood/milroof001"] = "sunseteasy_saisons/rockford_hiver/milroof001",
    },
    materiaux = {
        "ajacks/ajacks_grass01",
        "building_template/roof_template001a",
        "buildings/asph_shingles01",
        "buildings/asph_shingles02_a",
        "buildings/roof07",
        "buildings/roof08",
        "cs_havana/offroofa",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-14070_2656_456",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-14444_2652_464",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-1919_6177_608",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-2561_4970_608",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-277_1021_608",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-288_2937_608",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-323_5033_608",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-4345_-2326_72",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-5124_-3333_48",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-558_-6262_136",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-5976_-3236_48",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-6657_4958_72",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-6710_-4143_72",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-7410_3755_80",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-756_-5414_136",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-7979_4378_72",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-8000_5009_72",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-8589_3760_80",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-9001_-6589_72",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-9266_4963_72",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_1018_6024_646",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_2317_5959_608",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_447_3964_608",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_827_3945_616",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-10952_-4302_-168",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-1120_-6978_136",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-11784_5106_773",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-13062_2955_454",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-13212_-622_234",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-1362_-4872_72",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-14070_2656_456",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-14444_2652_464",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-1639_-5767_72",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-1919_6177_608",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-2405_-2336_72",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-2416_-6813_72",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-2437_-5159_71",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-2561_4970_608",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-288_2937_608",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-3257_-5256_216",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-3536_-5103_136",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-3938_-1607_72",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-492_427_4952",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-5004_-3276_312",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-5111_-4121_48",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-5566_-5308_136",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-558_-6262_136",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-6710_-4143_72",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-756_-5414_136",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-7891_-2374_72",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-7979_4378_72",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-8004_-1493_48",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-8008_6528_72",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-8033_-5783_40",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-8255_-3155_80",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-8340_-805_48",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-8473_1595_80",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-9209_1733_72",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-9720_-4120_869",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_10553_2228_1640",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_1068_-6928_136",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_11119_7305_1640",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_12339_6480_1608",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_1443_-4978_136",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_1762_8567_608",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_2317_5959_608",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_259_-4849_136",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_447_3964_608",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_540_1895_616",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_7223_6160_1608",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_7589_906_1616",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_8237_5259_1616",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_8307_7220_1640",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_8493_2211_1608",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_8633_1002_1616",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_9964_3562_1608",
        "maps/rp_rockford_v2b/metal/metalroof008a_-12871_10627_404",
        "maps/rp_rockford_v2b/metal/metalroof008a_-14223_13067_584",
        "maps/rp_rockford_v2b/metal/metalroof008a_-4374_-4872_792",
        "maps/rp_rockford_v2b/metal/metalroof008a_-4586_-6816_72",
        "maps/rp_rockford_v2b/metal/metalroof008a_-4687_-5439_792",
        "maps/rp_rockford_v2b/metal/metalroof008a_-5632_-3579_1064",
        "maps/rp_rockford_v2b/metal/metalroof008a_-7995_3288_796",
        "maps/rp_rockford_v2b/metal/metalroof008a_-952_9800_824",
        "maps/rp_rockford_v2b/metal/metalroof008a_-99_14200_264",
        "maps/rp_rockford_v2b/metal/metalroof008a_5402_-12050_392",
        "maps/rp_rockford_v2b/metal/metalroof008a_8744_-9674_488",
        "maps/rp_rockford_v2b/statua/nature/rockfordgrass1_noprop_wvt_patch",
        "maps/rp_rockford_v2b/statua/nature/rockfordgrass1_wvt_patch",
        "models/ocrp/3dsky/asph_shingles02_a",
        "models/ocrp/3dsky/ground_grass03",
        "models/ocrp/3dsky/r_dirt1",
        "models/ocrp/3dsky/roof07",
        "models/ocrp/3dsky/roof_template001a",
        "models/ocrp/3dsky/urban_sidewalk_02a",
        "models/ocrp/cabin/asph_shingles02_a",
        "models/ocrp/tacobell/urban_sidewalk_02a",
        "models/props_foliage/branches_003",
        "models/props_foliage/r_maple1",
        "models/props_foliage/r_maple2",
        "models/props_foliage/urban_trees_branches03_medium",
        "models/rp_koski/offroofa",
        "nature/clifftrees_cardboard01a",
        "nature/clifftrees_cardboard02a",
        "nature/ground_grass03",
        "nature/r_dirt1",
        "ocrp/urban/sidewalk2",
        "statua/nature/blendgrasssand01",
        "statua/nature/rockfordgrass1",
        "statua/nature/rockfordgrass1_noprop",
        "wood/milroof001",
    },
}
]=])


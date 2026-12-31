-- oink.industries
-- lua source: addons/lp_fabrication/lua/lp_fabrication/cl_etabli.lua
--[[-------------------------------------------------------------------------
    lp_fabrication : fenêtre de l'établi (charte « Cadran » : encre, ivoire, or).
    Le client n'envoie que des demandes ; le serveur revérifie tout.
---------------------------------------------------------------------------]]
local F = LPFab
local cfg = F.Config

local K = {
    Encre = Color(14, 17, 22, 250), Carte = Color(18, 21, 27), Tuile = Color(24, 27, 34), Survol = Color(32, 36, 44),
    Bord = Color(40, 44, 52), Ivoire = Color(244, 241, 234), Gris = Color(150, 156, 165), Doux = Color(104, 110, 120),
    Or = Color(216, 178, 110), Vert = Color(91, 208, 138), Rouge = Color(229, 72, 77), Sombre = Color(14, 17, 22),
}
local function police(nom, taille, gras)
    surface.CreateFont("LPFab." .. nom, { font = "Manrope", size = taille, weight = gras, extended = true, antialias = true })
    return "LPFab." .. nom
end
local P = {
    Titre = police("Titre", 24, 800), Texte = police("Texte", 17, 600), Petit = police("Petit", 14, 600),
    Etiq = police("Etiq", 13, 800), Bouton = police("Bouton", 15, 800),
}

local pan

local function envoyer(e, action, a, b)
    if not IsValid(e) then return end
    net.Start(F.NET_ACTION)
    net.WriteEntity(e)
    net.WriteUInt(action, 3)
    if action == F.ACT_DEPOSER or action == F.ACT_RETIRER then net.WriteUInt(a, 3) net.WriteUInt(b, 16)
    elseif action == F.ACT_LANCER or action == F.ACT_PLAN then net.WriteUInt(a, 8) end
    net.SendToServer()
end

local function bouton(parent, texte, couleur, clic)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.Texte, b.Couleur, b.Actif = texte, couleur, true
    b.Paint = function(s, w, h)
        local actif = s.Actif
        local plein = s.Couleur == K.Or or s.Couleur == K.Vert
        local fond = actif and (plein and s.Couleur or (s:IsHovered() and K.Survol or K.Tuile)) or K.Tuile
        draw.RoundedBox(8, 0, 0, w, h, fond)
        draw.SimpleText(s.Texte, P.Bouton, w / 2, h / 2, actif and (plein and K.Sombre or K.Ivoire) or K.Doux, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    b.DoClick = function(s) if s.Actif then surface.PlaySound("ui/buttonclick.wav") clic() end end
    return b
end

-- 0.1.14 : plans d'armes du personnage (envoyés par le serveur ; l'affichage seulement, le serveur revérifie)
F.MesPlans, F.MesPlansPrets = F.MesPlans or {}, F.MesPlansPrets or false
local function aLePlan(ir, r)
    return not (cfg.Plans and cfg.Plans.Actif) or not F.PlanRequis(r) or F.MesPlans[ir] == true
end
local function euros(n) return string.Comma(n) .. " €" end
local function peutPayer(prix)
    local ply = LocalPlayer()
    return not isfunction(ply.canAfford) or ply:canAfford(prix)
end

local function surMoi(id)
    local inv = LocalPlayer().CH_Mining_Inventory
    return istable(inv) and tonumber(inv[id]) or nil
end

local function ouvrir(e)
    if IsValid(pan) then pan:Remove() end
    if not F.EstEtabli(e) then return end
    local W, H = 900, 560
    pan = vgui.Create("DFrame")
    pan:SetSize(W, H)
    pan:Center()
    pan:SetTitle("")
    pan:ShowCloseButton(false)
    pan:SetDraggable(false)
    pan:MakePopup()
    pan.Paint = function(_, w, h)
        draw.RoundedBox(14, 0, 0, w, h, K.Bord)
        draw.RoundedBox(13, 1, 1, w - 2, h - 2, K.Encre)
        draw.SimpleText(cfg.Etabli.Nom, P.Titre, 24, 18, K.Ivoire)
        draw.SimpleText("MATÉRIAUX", P.Etiq, 24, 66, K.Doux)
        draw.SimpleText("ARMES", P.Etiq, 300, 66, K.Doux)
    end
    pan.Think = function(s)
        local ply = LocalPlayer()
        if not IsValid(e) or not ply:Alive() or ply:GetPos():DistToSqr(e:GetPos()) > (cfg.Etabli.Distance + 40) ^ 2 then s:Remove() end
    end
    local fermer = bouton(pan, "Fermer", K.Tuile, function() pan:Remove() end)
    fermer:SetPos(W - 24 - 90, 16) fermer:SetSize(90, 30)

    ---------------------------------------------------------------- matériaux (gauche)
    local y = 88
    for im, m in ipairs(cfg.Matieres) do
        local l = vgui.Create("DPanel", pan)
        l:SetPos(24, y) l:SetSize(260, 92)
        local coul = Color(m.couleur[1], m.couleur[2], m.couleur[3])
        l.Paint = function(_, w, h)
            draw.RoundedBox(10, 0, 0, w, h, K.Carte)
            draw.RoundedBox(4, 14, 17, 8, 8, coul)
            draw.SimpleText(m.nom, P.Texte, 30, 10, K.Ivoire)
            local n = IsValid(e) and F.Stock(e, im) or 0
            draw.SimpleText(n .. " / " .. m.max, P.Texte, w - 14, 10, n > 0 and K.Or or K.Gris, TEXT_ALIGN_RIGHT)
            local moi = m.id ~= "bois" and surMoi(m.id) or nil
            draw.SimpleText(m.id == "bois" and "Pose-les à côté ou tiens-en une" or (moi and ("Sur toi : " .. moi) or "Sac de mineur"), P.Petit, 14, 34, K.Doux)
        end
        local dep = bouton(l, "Déposer", K.Tuile, function()
            if m.id == "bois" then envoyer(e, F.ACT_DEPOSER_BOIS) else envoyer(e, F.ACT_DEPOSER, im, 65535) end
        end)
        dep:SetPos(14, 56) dep:SetSize(112, 26)
        local ret = bouton(l, "Retirer", K.Tuile, function() envoyer(e, F.ACT_RETIRER, im, 65535) end)
        ret:SetPos(134, 56) ret:SetSize(112, 26)
        ret.Think = function(s) s.Actif = IsValid(e) and F.Stock(e, im) > 0 end
        y = y + 100
    end

    ---------------------------------------------------------------- armes (droite)
    local liste = vgui.Create("DScrollPanel", pan)
    liste:SetPos(300, 88) liste:SetSize(W - 300 - 24, H - 88 - 96)
    local barre = liste:GetVBar()
    barre:SetWide(6) barre:SetHideButtons(true)
    barre.Paint = function() end
    barre.btnGrip.Paint = function(_, w, h) draw.RoundedBox(3, 0, 0, w, h, K.Bord) end
    local LW = W - 300 - 24 - 12
    for _, fam in ipairs(cfg.OrdreFamilles) do
        local tete = liste:Add("DPanel")
        tete:Dock(TOP) tete:SetTall(26) tete:DockMargin(0, 4, 0, 2)
        local nom = string.upper(cfg.Familles[fam].nom)
        tete.Paint = function(_, w, h) draw.SimpleText(nom, P.Etiq, 2, h / 2, K.Or, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
        for ir, r in ipairs(F.Recettes) do
            if r.famille == fam then
                local l = liste:Add("DPanel")
                l:Dock(TOP) l:SetTall(54) l:DockMargin(0, 0, 0, 6)
                l.Paint = function(_, w, h)
                    draw.RoundedBox(10, 0, 0, w, h, K.Carte)
                    draw.SimpleText(r.nom, P.Texte, 14, 8, K.Ivoire)
                    draw.SimpleText(r.duree .. " s", P.Petit, 14, 31, K.Doux)
                    if not aLePlan(ir, r) then
                        surface.SetFont(P.Texte)
                        draw.SimpleText("PLAN À ACHETER", P.Etiq, 14 + surface.GetTextSize(r.nom) + 12, 12, K.Doux)
                    end
                    -- 0.1.2 : coûts en noms courts, jamais sous le bouton (ce qui dépasse n'est pas dessiné)
                    local x, limite = 64, w - 150 - 12 - 10
                    surface.SetFont(P.Petit)
                    for im, m in ipairs(cfg.Matieres) do
                        local n = r.cout[im]
                        if n then
                            local ok = IsValid(e) and F.Stock(e, im) >= n
                            local t = n .. " " .. (m.court or m.nom)
                            local tw = surface.GetTextSize(t)
                            if x + tw > limite then break end
                            draw.SimpleText(t, P.Petit, x, 31, ok and K.Vert or K.Rouge)
                            x = x + tw + 12
                        end
                    end
                end
                -- 0.1.14 : sans le plan, le bouton propose de l'acheter (deux clics : prix, puis « Confirmer ? » 4 s)
                local b
                b = bouton(l, "Fabriquer", K.Or, function()
                    if aLePlan(ir, r) then return envoyer(e, F.ACT_LANCER, ir) end
                    if (b.Confirme or 0) > CurTime() then
                        b.Confirme = 0
                        envoyer(e, F.ACT_PLAN, ir)
                    else
                        b.Confirme = CurTime() + 4
                    end
                end)
                b:SetSize(150, 30) b:SetPos(LW - 150 - 12, 12)   -- 0.1.15 : assez large pour « Plan · 250,000 € »
                b.Think = function(s)
                    if aLePlan(ir, r) then
                        s.Texte, s.Couleur = "Fabriquer", K.Or
                        s.Actif = IsValid(e) and F.Etat(e) == "libre" and F.StockSuffit(e, r)
                    else
                        local confirme = (s.Confirme or 0) > CurTime()
                        s.Texte = confirme and "Confirmer ?" or ("Plan · " .. euros(r.plan))
                        s.Couleur = confirme and K.Vert or K.Tuile
                        s.Actif = F.MesPlansPrets and peutPayer(r.plan)
                    end
                end
            end
        end
    end

    ---------------------------------------------------------------- état (bas)
    local bas = vgui.Create("DPanel", pan)
    bas:SetPos(300, H - 84) bas:SetSize(W - 300 - 24, 60)
    local action = bouton(bas, "", K.Vert, function()
        local etat = IsValid(e) and F.Etat(e) or "libre"
        if etat == "pret" then envoyer(e, F.ACT_PRENDRE) elseif etat == "encours" then envoyer(e, F.ACT_ANNULER) end
    end)
    action:SetSize(150, 36) action:SetPos(bas:GetWide() - 150 - 12, 12)
    bas.Paint = function(_, w, h)
        draw.RoundedBox(10, 0, 0, w, h, K.Carte)
        if not IsValid(e) then return end
        local etat = F.Etat(e)
        local r = F.Recettes[e:GetNW2Int("LPFabRecette", 0)]
        if etat == "libre" or not r then
            draw.SimpleText("Établi libre", P.Texte, 14, h / 2, K.Gris, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        elseif etat == "pret" then
            draw.SimpleText(r.nom .. " prête", P.Texte, 14, h / 2, K.Vert, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        else
            local reste = math.max(0, e:GetNW2Float("LPFabFin", 0) - CurTime())
            local k = math.Clamp(1 - reste / r.duree, 0, 1)
            draw.SimpleText(r.nom .. " · " .. math.ceil(reste) .. " s", P.Texte, 14, 10, K.Ivoire)
            draw.RoundedBox(3, 14, 38, w - 190, 6, K.Tuile)
            draw.RoundedBox(3, 14, 38, math.floor((w - 190) * k), 6, K.Or)
        end
    end
    action.Think = function(s)
        local etat = IsValid(e) and F.Etat(e) or "libre"
        s:SetVisible(etat ~= "libre")
        s.Texte = etat == "pret" and "Prendre l'arme" or "Annuler"
        s.Couleur = etat == "pret" and K.Vert or K.Tuile
    end
end

net.Receive(F.NET_OUVRIR, function() ouvrir(net.ReadEntity()) end)

net.Receive(F.NET_PLANS, function()
    local prets, n = net.ReadBool(), net.ReadUInt(8)
    local t = {}
    for _ = 1, n do t[net.ReadUInt(8)] = true end
    F.MesPlans, F.MesPlansPrets = t, prets
end)

net.Receive(F.NET_INFO, function()
    local texte, ok = net.ReadString(), net.ReadBool()
    if LPHud and LPHud.Notifier then
        LPHud.Notifier(texte, ok and 0 or 1, 4)
    else
        notification.AddLegacy(texte, ok and NOTIFY_GENERIC or NOTIFY_ERROR, 4)
        surface.PlaySound(ok and "buttons/button15.wav" or "buttons/button10.wav")
    end
end)


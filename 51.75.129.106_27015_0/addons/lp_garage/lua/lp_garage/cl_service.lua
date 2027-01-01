-- oink.industries
-- lua source: addons/lp_garage/lua/lp_garage/cl_service.lua
--[[-------------------------------------------------------------------------
    lp_garage : fenêtre d'un garage de service (client) — police (rubriques par spécialité), RAID
    Affiche ce que le serveur envoie (droits calculés côté serveur) ; « Sortir » / « Ranger ».
    v1.9.0 : aperçu 3D du véhicule choisi à droite (clic sur une ligne ; par défaut le véhicule sorti ou le premier permis).
---------------------------------------------------------------------------]]
local G = LPGarage
local H = LPHud
local U = G.UI
if not H or not U then return end
local S = H.S
local C, P, L = U.C, U.P, U.L

local choisi     -- classe affichée dans l'aperçu
local teinte = 1 -- 1.11.0 : indice du nuancier (cfg.Couleurs) pour les véhicules à couleur libre (BAC)

local function envoyer(msg, classe, coul)
    net.Start(msg)
    if classe then net.WriteString(classe) end
    if coul then net.WriteUInt(coul, 5) end
    net.SendToServer()
end

function G.OuvrirService(d)
    for k, m in pairs(d.mo or {}) do if m then G.Modeles[k] = m end end
    for k, a in pairs(d.ap or {}) do if istable(a) then G.Apparences = G.Apparences or {} G.Apparences[k] = a end end      -- 1.9.2
    -- lignes : titres de rubrique + véhicules, dans l'ordre des rubriques du serveur
    local lignes = {}
    for _, r in ipairs(d.rub or { { s = "", n = "" } }) do
        local spe = r.s or ""
        local l = {}
        for _, v in ipairs(d.v or {}) do if v.s == spe then l[#l + 1] = v end end
        if #l > 0 then
            lignes[#lignes + 1] = { titre = r.n }
            for _, v in ipairs(l) do lignes[#lignes + 1] = { v = v } end
        end
    end
    local hTitre, hLigne = L.Gras + S(10), S(46)
    local hListe = 0
    for _, l in ipairs(lignes) do hListe = hListe + (l.titre and hTitre or (hLigne + S(6))) end
    hListe = math.min(hListe, S(430))
    local hSorti = d.so and S(70) or 0
    local wListe, wApercu = S(512), S(420)
    -- 1.11.0 : nuancier sous l'aperçu si un véhicule de la liste se sort en couleur libre
    local couleurs = G.Config and G.Config.Couleurs or {}
    local avecTeintes = false
    for _, v in ipairs(d.v or {}) do if v.co == 1 then avecTeintes = true break end end
    if #couleurs < 2 then avecTeintes = false end
    if not couleurs[teinte] then teinte = 1 end
    local hTeintes = avecTeintes and S(58) or 0
    local w = S(24) + wListe + S(16) + wApercu + S(24)
    hListe = math.max(hListe, S(392) - hSorti)
    local h = S(88) + hSorti + hListe + S(24)
    local p, neuve = U.Cadre("service", w, h, d.nom or "Garage de service", d.sous or "", (d.ref == "pompiers" and "siren") or (d.ref == "dir" and "warning") or "police", d.e)
    if not neuve then
        p:SetTall(h)
        for _, c in ipairs(p:GetChildren()) do if c.LPContenu then c:Remove() end end
    end
    p.D = d

    -- aperçu 3D
    local parClasse = {}
    for _, v in ipairs(d.v or {}) do parClasse[v.c] = v end
    if not parClasse[choisi] then
        choisi = d.so and parClasse[d.so.c] and d.so.c or nil
        if not choisi then for _, v in ipairs(d.v or {}) do if v.ok == 1 then choisi = v.c break end end end
        choisi = choisi or (d.v and d.v[1] and d.v[1].c)
    end
    if not IsValid(p.Apercu) then
        p.Apercu = G.ApercuVehicule(p)
        p.Apercu:SetPos(S(24) + wListe + S(16), S(88))
    end
    p.Apercu:SetSize(wApercu, h - S(88) - S(24) - hTeintes)
    local function couleurDe(v)
        if v.co ~= 1 or teinte <= 1 then return nil end
        local c = couleurs[teinte]
        return c and { c[2], c[3], c[4] } or nil
    end
    local function montrer(v)
        if not v then return end
        choisi = v.c
        local sous = (d.so and d.so.c == v.c) and "En service" or (v.ok == 1 and "Disponible" or (v.r ~= "" and v.r or "Non disponible"))
        if v.co == 1 and v.ok == 1 then sous = sous .. "  ·  Teinte : " .. ((couleurs[teinte] or couleurs[1] or { "Origine" })[1]) end
        p.Apercu:Charger(v.c, couleurDe(v), v.n, sous)
    end
    montrer(parClasse[choisi])

    -- 1.11.0 : nuancier (une ligne sous l'aperçu), actif seulement pour un véhicule à couleur libre
    if IsValid(p.Teintes) then p.Teintes:Remove() end
    if avecTeintes then
        local pas, taille = S(34), S(28)
        local nu = vgui.Create("DPanel", p)
        nu.LPContenu = true
        p.Teintes = nu
        nu:SetPos(S(24) + wListe + S(16), h - S(24) - hTeintes + S(12))
        nu:SetSize(wApercu, hTeintes - S(12))
        function nu:Paint(nw, nh)
            local v = parClasse[choisi]
            if not v or v.co ~= 1 then
                H.Texte("Couleur au choix : véhicules banalisés", P.Petit, nw / 2, (nh - L.Petit) / 2, C.Doux, 200, 1)
            end
        end
        local n = math.min(#couleurs, math.floor(wApercu / pas))
        local x0 = (wApercu - (n * pas - (pas - taille))) / 2
        for i = 1, n do
            local c = couleurs[i]
            local b = vgui.Create("DButton", nu)
            b:SetText("")
            b:SetSize(taille, taille)
            b:SetPos(x0 + (i - 1) * pas, (hTeintes - S(12) - taille) / 2)
            b:SetTooltip(c[1])
            function b:Paint(bw, bh)
                local v = parClasse[choisi]
                if not v or v.co ~= 1 then return true end
                if teinte == i then H.Boite(0, 0, bw, bh, bw / 2, C.Or, 255) end
                H.Boite(S(3), S(3), bw - S(6), bh - S(6), (bw - S(6)) / 2, { c[2], c[3], c[4] }, 255)
                if i == 1 then H.Icone("star", bw / 2, bh / 2, S(10), C.Marine, 200) end
                return true
            end
            b.DoClick = function()
                local v = parClasse[choisi]
                if not v or v.co ~= 1 then return end
                surface.PlaySound("ui/buttonclick.wav")
                teinte = i
                montrer(v)
            end
        end
    end

    function p:PaintPlus(pw, ph, a)
        if d.m ~= 1 then
            H.Texte("Réservé aux agents en service.", P.Petit, S(24), S(84), C.Rouge, a)
        end
        if d.so then
            H.Boite(S(24), S(92), wListe, hSorti - S(14), S(12), C.Carte, a)
            H.Texte("En service", P.Petit, S(40), S(102), C.Or, a)
            H.Texte(H.Couper(d.so.n, P.Gras, pw - S(220)), P.Gras, S(40), S(104) + L.Petit, C.Ivoire, a)
        end
    end

    if d.so then
        local b = U.Bouton(p, "Ranger", true, function() envoyer("LPGarage.ServiceRanger") end)
        b.LPContenu = true
        b:SetPos(S(24) + wListe - S(130), S(92) + (hSorti - S(14) - S(36)) / 2)
        b:SetSize(S(118), S(36))
    end

    local sl = vgui.Create("DScrollPanel", p)
    sl.LPContenu = true
    sl:SetPos(S(24), S(88) + hSorti + S(6))
    sl:SetSize(wListe, hListe)
    local vbar = sl:GetVBar()
    vbar:SetWide(S(5))
    function vbar:Paint() end
    function vbar.btnUp:Paint() end
    function vbar.btnDown:Paint() end
    function vbar.btnGrip:Paint(bw, bh) H.Boite(0, 0, bw, bh, S(3), C.Bord, 255) end

    for _, l in ipairs(lignes) do
        if l.titre then
            local t = vgui.Create("DPanel", sl)
            t:Dock(TOP)
            t:SetTall(hTitre)
            function t:Paint(tw, th)
                local titre = string.upper(l.titre)
                H.Texte(titre, P.Petit, S(4), (th - L.Petit) / 2, C.Or, 255)
                local lw = H.Largeur(titre, P.Petit)
                H.Rect(S(14) + lw, th / 2, tw - lw - S(24), 1, C.Bord, 255)
            end
        else
            local v = l.v
            local ok = v.ok == 1
            local ligne = vgui.Create("DPanel", sl)
            ligne:Dock(TOP)
            ligne:DockMargin(0, 0, S(6), S(6))
            ligne:SetTall(hLigne)
            ligne:SetCursor("hand")
            function ligne:OnMousePressed(code) if code == MOUSE_LEFT and choisi ~= v.c then surface.PlaySound("ui/buttonclick.wav") montrer(v) end end
            function ligne:Paint(lw, lh)
                H.Boite(0, 0, lw, lh, S(10), choisi == v.c and C.Bord or C.Carte, 255)
                if choisi == v.c then H.Boite(0, S(10), S(3), lh - S(20), S(2), C.Or, 255) end
                H.Texte(H.Couper(v.n, P.Gras, lw - S(170)), P.Gras, S(14), (lh - L.Gras) / 2 - (ok and 0 or S(7)), ok and C.Ivoire or C.Doux, 255)
                if not ok and v.r ~= "" then
                    H.Texte(H.Couper(v.r, P.Petit, lw - S(170)), P.Petit, S(14), (lh - L.Gras) / 2 + L.Gras - S(5), C.Doux, 255)
                end
                if not ok then H.Icone("lock", lw - S(30), lh / 2, S(14), C.Doux, 255) end
            end
            if ok then
                local b = U.Bouton(ligne, "Sortir", true, function()
                    -- 1.11.0 : la couleur du nuancier part avec la demande (le serveur la refuse hors BAC)
                    envoyer("LPGarage.ServiceSortir", v.c, v.co == 1 and teinte or 1)
                end)
                b:SetSize(S(110), S(32))
                b:SetPos(wListe - S(6) - S(110) - S(8), (hLigne - S(32)) / 2)
                local libre = d.so == nil or d.pl == 1           -- 1.9.9 : « pl » = encore une place (garage avec « max »)
                b:SetEnabled(libre)
                if not libre then b:SetTooltip("Range d'abord un de tes véhicules de service.") end
            end
        end
    end
end


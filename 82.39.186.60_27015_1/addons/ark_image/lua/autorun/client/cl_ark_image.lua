-- oink.industries
-- lua source: addons/ark_image/lua/autorun/client/cl_ark_image.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

local frame

local function sendSpawn(url, w, h)
    net.Start("ARK_Image_Spawn")
        net.WriteString(url)
        net.WriteFloat(w)
        net.WriteFloat(h)
    net.SendToServer()
end

local function openMenu()
    if IsValid(frame) then frame:Remove() end

    frame = vgui.Create("DFrame")
    -- 300 de haut suffisaient AVANT le bouton de redimensionnement. Les boutons
    -- sont ancres en bas, les curseurs en haut : quand la somme des deux depasse
    -- la fenetre, ce sont les curseurs — seuls elements sans bord attitre — qui
    -- se font ecraser et disparaissent SANS erreur. Ils etaient bien crees, mais
    -- invisibles derriere les boutons.
    --
    -- Hauteur recalculee sur le contenu reel : ~140 en haut (titre, aide, champ,
    -- etat), 58 pour les deux curseurs, ~136 pour les quatre boutons.
    frame:SetSize(440, 400)
    frame:Center()
    frame:SetTitle("Poser une image")
    frame:MakePopup()

    local maxSize = ARK_IMAGE.MAX_SIZE or 400

    local hosts = table.concat(ARK_IMAGE.ALLOWED_HOSTS_LIST or {}, ", ")
    local info = vgui.Create("DLabel", frame)
    info:Dock(TOP)
    info:DockMargin(10, 6, 10, 0)
    info:SetWrap(true)
    info:SetAutoStretchVertical(true)
    info:SetText("Lien HTTPS direct vers une image (.png .jpg .gif .webp).\nVise un mur puis « Poser » — ensuite déplace l'image au physgun.\nHébergeurs autorisés : " .. hosts)

    local urlEntry = vgui.Create("DTextEntry", frame)
    urlEntry:Dock(TOP)
    urlEntry:DockMargin(10, 8, 10, 0)
    urlEntry:SetTall(26)
    urlEntry:SetPlaceholderText("https://i.imgur.com/xxxxxxx.png")

    local status = vgui.Create("DLabel", frame)
    status:Dock(TOP)
    status:DockMargin(10, 4, 10, 0)
    status:SetText("")

    local wSlider = vgui.Create("DNumSlider", frame)
    wSlider:Dock(TOP)
    wSlider:DockMargin(10, 6, 10, 0)
    wSlider:SetText("Largeur")
    wSlider:SetMinMax(ARK_IMAGE.MIN_SIZE or 8, maxSize)
    wSlider:SetDecimals(0)
    wSlider:SetValue(120)

    local hSlider = vgui.Create("DNumSlider", frame)
    hSlider:Dock(TOP)
    hSlider:DockMargin(10, 0, 10, 0)
    hSlider:SetText("Hauteur")
    hSlider:SetMinMax(ARK_IMAGE.MIN_SIZE or 8, maxSize)
    hSlider:SetDecimals(0)
    hSlider:SetValue(120)

    local spawnBtn = vgui.Create("DButton", frame)
    spawnBtn:Dock(BOTTOM)
    spawnBtn:DockMargin(10, 4, 10, 10)
    spawnBtn:SetTall(34)
    spawnBtn:SetText("Poser (vise un mur d'abord)")

    local function refresh()
        local url = ARK_IMAGE.NormalizeURL(urlEntry:GetValue())
        local ok, reason = ARK_IMAGE.ValidateURL(url)
        if url == "" then
            status:SetText("")
            spawnBtn:SetEnabled(false)
        elseif ok then
            status:SetTextColor(Color(90, 200, 110))
            status:SetText("URL valide ✔")
            spawnBtn:SetEnabled(true)
        else
            status:SetTextColor(Color(220, 90, 90))
            status:SetText("✖ " .. (reason or "URL invalide"))
            spawnBtn:SetEnabled(false)
        end
    end
    urlEntry.OnChange = refresh
    refresh()

    spawnBtn.DoClick = function()
        local url = ARK_IMAGE.NormalizeURL(urlEntry:GetValue())
        if not ARK_IMAGE.ValidateURL(url) then return end
        sendSpawn(url, math.Round(wSlider:GetValue()), math.Round(hSlider:GetValue()))
    end

    -- ── REDIMENSIONNER UNE IMAGE DEJA POSEE ────────────────────────────────
    --
    -- La taille ne se choisissait qu'a la pose : mal dimensionnee, l'image
    -- devait etre retiree puis reposee en re-visant le mur. On la corrige
    -- desormais sur place, avec les memes curseurs.
    local resize = vgui.Create("DButton", frame)
    resize:Dock(BOTTOM)
    resize:DockMargin(10, 0, 10, 4)
    resize:SetTall(28)
    resize:SetText("Redimensionner l'image visée")
    resize.DoClick = function()
        net.Start("ARK_Image_ResizeAim")
        net.WriteFloat(wSlider:GetValue())
        net.WriteFloat(hSlider:GetValue())
        net.SendToServer()
    end

    -- Les curseurs se calent sur l'image visee : on ajuste a partir de sa taille
    -- reelle plutot que de repartir de 120 et de tatonner. Le bouton dit aussi
    -- clairement quand aucune image n'est visee.
    resize.Think = function(s)
        if (s._prochain or 0) > CurTime() then return end
        s._prochain = CurTime() + 0.25

        local tr = LocalPlayer():GetEyeTrace()
        local e  = tr.Entity
        -- On exige les ACCESSEURS, pas seulement la classe. Une entite peut
        -- porter le nom « ark_image » sans que ses NetworkVar soient encore en
        -- place — elle vient d'entrer dans le champ de vision et SetupDataTables
        -- n'a pas tourne. Tester la classe seule appelait alors une methode
        -- inexistante, et l'erreur revenait a chaque quart de seconde.
        local ok = IsValid(e) and e:GetClass() == "ark_image"
                   and isfunction(e.GetImgWidth) and isfunction(e.GetImgHeight)
                   and LocalPlayer():EyePos():Distance(tr.HitPos) <= 1500

        s:SetEnabled(ok)
        if not ok then
            s:SetText("Redimensionner — vise une image")
            s._vue = nil
            return
        end

        s:SetText("Redimensionner l'image visée")
        -- On ne recopie la taille qu'au CHANGEMENT de cible : sinon les curseurs
        -- se remettraient a la valeur de l'image a chaque quart de seconde,
        -- impossible a regler.
        if s._vue ~= e then
            s._vue = e
            -- Les NetworkVar peuvent valoir 0 le temps que la replication
            -- arrive : on ne recopie que des valeurs plausibles, sinon les
            -- curseurs tomberaient au minimum pour rien.
            local lw = tonumber(e:GetImgWidth())  or 0
            local lh = tonumber(e:GetImgHeight()) or 0
            if lw > 0 then wSlider:SetValue(math.Round(lw)) end
            if lh > 0 then hSlider:SetValue(math.Round(lh)) end
        end
    end

    local rmAim = vgui.Create("DButton", frame)
    rmAim:Dock(BOTTOM)
    rmAim:DockMargin(10, 0, 10, 0)
    rmAim:SetTall(26)
    rmAim:SetText("Retirer l'image visée")
    rmAim.DoClick = function()
        net.Start("ARK_Image_RemoveAim")
        net.SendToServer()
    end

    local rmMine = vgui.Create("DButton", frame)
    rmMine:Dock(BOTTOM)
    rmMine:DockMargin(10, 0, 10, 4)
    rmMine:SetTall(26)
    rmMine:SetText("Retirer toutes mes images")
    rmMine.DoClick = function()
        net.Start("ARK_Image_RemoveMine")
        net.SendToServer()
    end
end

concommand.Add("ark_image", openMenu)

-- Commande chat !image (ouvre le menu cote client).
hook.Add("OnPlayerChat", "ARK_Image_ChatOpen", function(ply, text)
    if ply ~= LocalPlayer() then return end
    local t = string.lower(string.Trim(text or ""))
    if t == "!image" or t == "!images" then
        timer.Simple(0, openMenu)
        return true
    end
end)


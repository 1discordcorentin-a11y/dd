-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/commandc/cl_chat.lua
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

net.Receive("SendProximityChat", function()
    local msgTable = net.ReadTable()

    -- Nature du message, declaree par le serveur : "action" pour /me /na /it,
    -- sinon "say", "hrp", "roll", "faction". Sept sortes de messages passaient
    -- par ce meme tuyau sans se distinguer ; le mode cinema a besoin de savoir
    -- lesquelles sont des actions RP pour ne garder qu'elles.
    local kind = net.ReadString()
    if kind == nil or kind == "" then kind = "say" end

    -- La categorie SCB porte l'information jusqu'a la ligne affichee
    -- (line.chat_category), ce qui permet de filtrer aussi les messages DEJA
    -- a l'ecran quand on change de mode.
    if scb then scb.current_msg_category = kind end
    _G.ARK_CHAT_IncomingKind = kind

    chat.AddText(unpack(msgTable))

    _G.ARK_CHAT_IncomingKind = nil
end)

local ARK_PlayerAction3D = ARK_PlayerAction3D or {}

surface.CreateFont("Ark_PlayerAction3D_Font", {
    font = "Chinese Rocks Rg",
    size = 92,
    weight = 800,
    antialias = true
})

net.Receive("ShowPlayerAction3D", function()
    local ply = net.ReadEntity()
    local text = net.ReadString()
    if not IsValid(ply) or text == "" then return end

    ARK_PlayerAction3D[ply] = {
        text = text,
        endAt = CurTime() + 6
    }
end)

-- AU-DESSUS DE LA VRAIE TETE (20 octobre 2026, report : chez les grands
-- personnages le texte apparaissait dans la tete ou dans le corps). Il etait
-- pose a EyePos() + 16 : la hauteur des yeux ne suit pas l'echelle du modele.
-- ARK_HautDeTete (autorun/client/cl_ark_haut_tete.lua) suit l'os de la tete ;
-- la marge grandit avec le personnage (cheveux, coiffes). Scratchs reutilises.
local MARGE_TEXTE = 14
local posTexte, angTexte = Vector(), Angle()
local colTexte, colContour = Color(255, 255, 255), Color(0, 0, 0)

hook.Add("PostDrawTranslucentRenderables", "ARK_DrawPlayerAction3D", function(bDepth, bSky)
    if ArkCam and ArkCam.Propre then return end   -- mode propre de l'outil de tournage (ark_tournage)
    -- Ciel 3D et passe de profondeur : rien a y dessiner. Reflet de l'eau :
    -- ce texte est au-dessus des tetes, la surface le couperait.
    if bDepth or bSky then return end
    if ARK_VueRefraction and ARK_VueRefraction() then return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local now = CurTime()
    for ply, data in pairs(ARK_PlayerAction3D) do
        if not IsValid(ply) or not data or now > (data.endAt or 0) then
            ARK_PlayerAction3D[ply] = nil
            continue
        end
        if not ply:Alive() then continue end
        -- Hors de l'illusion ou nous sommes (genjutsu) : on ne le voit plus, son texte non plus.
        if ARK_GenjutsuCache ~= nil and ARK_GenjutsuCache(ply) then continue end

        local distSqr = lp:GetPos():DistToSqr(ply:GetPos())
        if distSqr > (900 * 900) then continue end

        if ARK_HautDeTete then
            ARK_HautDeTete(ply, posTexte)
            posTexte.z = posTexte.z + MARGE_TEXTE * (ply:GetModelScale() or 1)
        else
            local e = ply:EyePos()
            posTexte.x, posTexte.y, posTexte.z = e.x, e.y, e.z + 16
        end

        local fade = math.Clamp((data.endAt - now) / 0.6, 0, 1)
        local alpha = math.floor(255 * fade)

        angTexte.p, angTexte.y, angTexte.r = 0, lp:EyeAngles().y - 90, 90
        colTexte.a, colContour.a = alpha, alpha

        cam.Start3D2D(posTexte, angTexte, 0.08)
            draw.SimpleTextOutlined(
                data.text,
                "Ark_PlayerAction3D_Font",
                0,
                0,
                colTexte,
                TEXT_ALIGN_CENTER,
                TEXT_ALIGN_CENTER,
                2,
                colContour
            )
        cam.End3D2D()
    end
end)


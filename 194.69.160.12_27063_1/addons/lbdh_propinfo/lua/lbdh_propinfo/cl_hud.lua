-- oink.industries
-- lua source: addons/lbdh_propinfo/lua/lbdh_propinfo/cl_hud.lua
--[[---------------------------------------------------------------------------
    LBDH Prop Info -- côté client.

    En mode admin (!admin de l'Improved Admin System), quand on vise un prop :
    requête throttlée au serveur puis affichage d'un panneau (auteur + nombre de
    constructions). Hors mode admin, rien n'est dessiné et aucune requête n'est
    envoyée.

    Diagnostic : commande console `lbdh_propinfo_diag` (affiche l'état de la
    détection du mode admin et la dernière réponse serveur). Utile parce que le
    lua client peut rester périmé après un push incrémental : si le diag ne
    répond pas du tout, c'est que le fichier n'est pas à jour -> reconnexion.
-----------------------------------------------------------------------------]]

local Config = LBDH_PropInfo.Config

-- Dernier résultat reçu du serveur (peut concerner un autre prop que la cible
-- actuelle le temps que la réponse arrive : on vérifie l'EntIndex avant d'afficher).
local data = nil

-- Cadencement des requêtes.
local nextQuery = 0   -- pas de requête avant ce temps (anti-spam global)
local refreshAt = 0   -- moment du prochain rafraîchissement périodique

--[[ Fondu d'apparition / disparition.

     `anim` est une progression LINÉAIRE 0->1 ; la courbe ease-in/ease-out est
     appliquée au moment du dessin (math.ease.InOutCubic). Il ne faut pas lisser
     `anim` lui-même avec un Lerp exponentiel : la courbe serait appliquée à une
     valeur déjà amortie et l'accélération de départ disparaîtrait.

     `shown` garde le prop affiché même quand la visée l'a quitté, le temps que
     le fondu de sortie se termine. ]]
local ANIM_IN  = 0.18   -- durée du fondu d'entrée (s)
local ANIM_OUT = 0.15   -- durée du fondu de sortie (s)
local MAX_DIST = 1200   -- au-delà, la cible n'est plus considérée comme visée
local MAX_DIST_SQR = MAX_DIST * MAX_DIST   -- comparé en carré pour éviter une racine par frame

local anim = 0
local shown = NULL

surface.CreateFont("LBDH_PropInfo_Title", {
    font = "Roboto",
    size = 20,
    weight = 700,
    antialias = true,
})
surface.CreateFont("LBDH_PropInfo_Text", {
    font = "Roboto",
    size = 18,
    weight = 500,
    antialias = true,
})
surface.CreateFont("LBDH_PropInfo_Small", {
    font = "Roboto",
    size = 15,
    weight = 400,
    antialias = true,
})

net.Receive("lbdh_propinfo_result", function()
    data = {
        entIndex = net.ReadUInt(13),
        ownerName = net.ReadString(),
        ownerSteam = net.ReadString(),
        props = net.ReadUInt(16),
        total = net.ReadUInt(16),
    }
end)

local function RequestInfo(ent)
    net.Start("lbdh_propinfo_query")
        net.WriteEntity(ent)
    net.SendToServer()
end

--[[---------------------------------------------------------------------------
    Bouton "carnet" : copie le SteamID de l'auteur dans le presse-papiers.

    Le HUD n'est pas un panneau VGUI, donc rien n'est cliquable tant que le
    curseur n'est pas affiché. En mode admin il l'est via F3 (Improved Admin
    System, hook PressF3 -> gui.EnableScreenClicker) ou en maintenant C.
    Le clic est détecté ici sur front montant, en testant vgui.CursorVisible().

    Repli sans curseur : commande console `lbdh_propinfo_copy`.
-----------------------------------------------------------------------------]]
local COPY_ICON = Material("icon16/page_copy.png")
local ICON_SIZE = 16

local copyRect = nil        -- zone cliquable de la dernière frame {x, y, w, h, steam}
local mouseWasDown = false  -- pour ne déclencher qu'au front montant du clic
local copiedUntil = 0       -- affiche "Copié !" jusqu'à ce moment
local copiedSteam = ""      -- SteamID effectivement copié (pour le retour visuel)

local function CopySteamID(steam)
    if not steam or steam == "" then return false end

    SetClipboardText(steam)

    copiedSteam = steam
    copiedUntil = CurTime() + 2

    surface.PlaySound("buttons/button15.wav")
    chat.AddText(Color(214, 168, 84), "[PropInfo] ", Color(235, 235, 235),
        "SteamID copié : ", Color(120, 200, 140), steam)

    return true
end

-- Clic sur le carnet. Appelé en fin de HUDPaint, quand copyRect est à jour.
local function HandleCopyClick()
    local down = input.IsMouseDown(MOUSE_LEFT)
    local pressed = down and not mouseWasDown
    mouseWasDown = down

    if not pressed or not copyRect or not vgui.CursorVisible() then return end

    local mx, my = gui.MousePos()
    local hovering = mx >= copyRect.x and mx <= copyRect.x + copyRect.w
        and my >= copyRect.y and my <= copyRect.y + copyRect.h

    if hovering then
        CopySteamID(copyRect.steam)
    end
end

concommand.Add("lbdh_propinfo_copy", function()
    local steam = data and data.ownerSteam or ""

    if not CopySteamID(steam) then
        print("[PropInfo] Aucun SteamID à copier (vise un prop appartenant à un joueur connecté).")
    end
end)

--[[
    Dessine le panneau. `info` peut être nil (données pas encore reçues).

    La boîte est dimensionnée à partir des lignes réellement dessinées : chaque
    ligne est mesurée AVEC SA PROPRE POLICE et sa hauteur vient de
    surface.GetTextSize. Une taille codée en dur (ou une mesure faite avec la
    mauvaise police) fait déborder le texte dès qu'une ligne change.

    `alpha` (0->1) multiplie TOUT ce qui est dessiné : c'est le fondu.

    `interactive` : le prop est encore visé à cette frame. Pendant le fondu de
    SORTIE le panneau reste visible mais ne doit plus être cliquable, sinon un
    clic sur un panneau en train de disparaître copierait un SteamID périmé.
]]
local function DrawPanel(target, info, alpha, interactive)
    local pad = 12
    local lineGap = 3   -- espace vertical entre deux lignes

    local author = info and info.ownerName or "..."
    local steam = info and info.ownerSteam or ""

    local lines = {
        {text = "PROP  #" .. target:EntIndex(), font = "LBDH_PropInfo_Title", color = Color(214, 168, 84)},
        {text = target:GetModel() or "?",       font = "LBDH_PropInfo_Small", color = Color(160, 165, 172)},
        {text = "Auteur : " .. author,          font = "LBDH_PropInfo_Text",  color = Color(235, 235, 235)},
    }

    if steam ~= "" then
        -- `copy` : cette ligne porte le carnet cliquable, qui prend de la place
        -- à droite du texte et doit donc entrer dans la mesure de largeur.
        lines[#lines + 1] = {text = steam, font = "LBDH_PropInfo_Small", color = Color(130, 135, 142), copy = true}
    end

    lines[#lines + 1] = {
        text = info
            and (info.props .. " constructions  (" .. info.total .. " entités possédées)")
            or "Comptage en cours...",
        font = "LBDH_PropInfo_Text",
        color = Color(120, 200, 140),
    }

    -- Mesure : largeur max et hauteur cumulée des lignes.
    local contentW, contentH = 220, 0
    for i = 1, #lines do
        local line = lines[i]
        surface.SetFont(line.font)

        local w, h = surface.GetTextSize(line.text)
        line.height = h
        line.width = w

        -- La ligne du carnet réserve aussi la place du libellé ("Copier" /
        -- "Copié !"), sinon celui-ci déborderait du fond quand il apparaît.
        local extra = 0
        if line.copy then
            surface.SetFont("LBDH_PropInfo_Small")
            local wHint = math.max(surface.GetTextSize("Copier"), surface.GetTextSize("Copié !"))
            extra = 6 + ICON_SIZE + 6 + wHint
        end

        contentW = math.max(contentW, w + extra)
        contentH = contentH + h + (i < #lines and lineGap or 0)
    end

    local boxW = contentW + pad * 2
    local boxH = contentH + pad * 2

    -- Ancré légèrement en dessous et à droite du réticule.
    local x = ScrW() * 0.5 + 40
    local y = ScrH() * 0.5 - boxH * 0.5

    -- Fond.
    draw.RoundedBox(6, x, y, boxW, boxH, Color(15, 17, 20, 225 * alpha))
    -- Liseré gauche (accent).
    surface.SetDrawColor(214, 168, 84, 255 * alpha) -- doré discret
    surface.DrawRect(x, y, 3, boxH)

    local tx = x + pad
    local ty = y + pad

    copyRect = nil

    for i = 1, #lines do
        local line = lines[i]
        draw.SimpleText(line.text, line.font, tx, ty, ColorAlpha(line.color, 255 * alpha))

        if line.copy then
            local ix = tx + line.width + 6
            local iy = ty + (line.height - ICON_SIZE) * 0.5

            -- Survol : uniquement quand le curseur est réellement utilisable, et
            -- seulement si le panneau n'est pas en train de disparaître.
            local mx, my = gui.MousePos()
            local hovering = interactive and vgui.CursorVisible()
                and mx >= ix and mx <= ix + ICON_SIZE
                and my >= iy and my <= iy + ICON_SIZE

            local justCopied = CurTime() < copiedUntil and copiedSteam == line.text

            if interactive then
                copyRect = {x = ix, y = iy, w = ICON_SIZE, h = ICON_SIZE, steam = line.text}
            end

            surface.SetDrawColor(255, 255, 255, ((hovering or justCopied) and 255 or 150) * alpha)
            surface.SetMaterial(COPY_ICON)
            surface.DrawTexturedRect(ix, iy, ICON_SIZE, ICON_SIZE)

            if justCopied then
                draw.SimpleText("Copié !", "LBDH_PropInfo_Small", ix + ICON_SIZE + 6, ty, Color(120, 200, 140, 255 * alpha))
            elseif hovering then
                draw.SimpleText("Copier", "LBDH_PropInfo_Small", ix + ICON_SIZE + 6, ty, Color(180, 185, 192, 255 * alpha))
            end
        end

        ty = ty + line.height + lineGap
    end
end

hook.Add("HUDPaint", "lbdh_propinfo_hud", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local target = nil

    -- Cible « voulue » : ce qu'on devrait afficher à cette frame. Le test de
    -- distance est ici (et non dans DrawPanel) pour que le dépassement de portée
    -- déclenche le fondu de sortie au lieu d'une coupure sèche.
    if LBDH_PropInfo.IsAdminMode(ply) then
        local ent = ply:GetEyeTrace().Entity
        if IsValid(ent) and LBDH_PropInfo.IsProp(ent) and ply:GetPos():DistToSqr(ent:GetPos()) <= MAX_DIST_SQR then
            target = ent
        end
    end

    if target then
        shown = target
        anim = math.min(anim + FrameTime() / ANIM_IN, 1)

        local idx = target:EntIndex()
        local now = CurTime()

        -- (Re)requête : cible différente, pas encore de données, ou cache périmé.
        local stale = (not data) or data.entIndex ~= idx or now >= refreshAt
        if stale and now >= nextQuery then
            RequestInfo(target)
            nextQuery = now + Config.QueryCooldown
            refreshAt = now + Config.RefreshInterval
        end
    else
        -- Prop supprimé pendant le fondu : rien à dessiner, on coupe net.
        anim = IsValid(shown) and math.max(anim - FrameTime() / ANIM_OUT, 0) or 0
    end

    -- Panneau absent = plus rien de cliquable : sans ça, la zone de la dernière
    -- frame resterait active et un clic ailleurs copierait un vieux SteamID.
    if anim <= 0 then
        copyRect = nil
        shown = NULL
        return
    end

    -- N'affiche les valeurs que si elles correspondent bien à la cible affichée.
    local info = (data and data.entIndex == shown:EntIndex()) and data or nil
    DrawPanel(shown, info, math.ease.InOutCubic(anim), target ~= nil)

    -- Après DrawPanel : copyRect vient d'être recalculé pour cette frame.
    HandleCopyClick()
end)

concommand.Add("lbdh_propinfo_diag", function()
    local ply = LocalPlayer()
    local target = IsValid(ply) and ply:GetEyeTrace().Entity or NULL

    print("=== LBDH PropInfo (client) ===")
    print("  AdminStatus (IPR !admin) : " .. tostring(ply.AdminStatus and ply:AdminStatus()))
    print("  cloaked (SAM)            : " .. tostring(ply.sam_get_nwvar and ply:sam_get_nwvar("cloaked")))
    print("  -> mode admin détecté    : " .. tostring(LBDH_PropInfo.IsAdminMode(ply)))
    print("  Cible visée              : " .. (IsValid(target) and (target:GetClass() .. " #" .. target:EntIndex()) or "aucune"))
    print("  Cible reconnue comme prop: " .. tostring(LBDH_PropInfo.IsProp(target)))

    if data then
        print(string.format("  Dernière réponse serveur : #%d, auteur=%s (%s), %d constructions / %d entités",
            data.entIndex, data.ownerName, data.ownerSteam ~= "" and data.ownerSteam or "-", data.props, data.total))
    else
        print("  Dernière réponse serveur : aucune")
    end
end)


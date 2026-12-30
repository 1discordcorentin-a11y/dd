-- oink.industries
-- lua source: addons/ark_staff/lua/ark_mode/cl_staffmode.lua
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

ARK_STAFF = ARK_STAFF or {}

surface.CreateFont("ARK_StaffESP_Font", {
    font = "Poppins SemiBold",
    size = 50,
    weight = 600,
    antialias = true,
})

-- Taille reduite : l'ancien HUD prenait un tiers de l'ecran par joueur.
surface.CreateFont("ARK_StaffHUD_Name", {
    font = "Poppins SemiBold",
    size = 15,
    weight = 600,
    antialias = true,
})

surface.CreateFont("ARK_StaffHUD_Info", {
    font = "Poppins SemiBold",
    size = 15,
    weight = 600,
    antialias = true,
})

surface.CreateFont("ARK_StaffHUD_HP", {
    font = "Poppins SemiBold",
    size = 14,
    weight = 600,
    antialias = true,
})

surface.CreateFont("ARK_StaffHUD_EnService", {
    font = "Poppins SemiBold",
    size = 28,
    weight = 700,
    antialias = true,
})

local MAX_DISTANCE     = 10000
local ESP_MAX_DISTANCE = 1500
local COLOR_DOT_STAFF  = Color(255, 0, 0)
local COLOR_DOT_NORMAL = Color(0, 255, 0)
local COLOR_BLACK      = Color(0, 0, 0, 255)
local COLOR_ENSERVICE  = Color(255, 255, 255, 255)

local COLOR_CHAKRA_BAR = Color(70, 150, 235)

local HALO_PLAYER = Color(0, 180, 255)
local HALO_STAFF  = Color(255, 80, 80)

-- Couleur d'appartenance : c'est ELLE qui permet de distinguer les joueurs d'un
-- coup d'oeil en mode staff. Konoha en orange, Kiri en bleu.
-- Cle en minuscules : la faction est comparee via string.lower plus bas, une
-- valeur "Konoha" en base ne doit pas passer au travers.
local FACTION_COLORS = {
    konoha   = Color(235, 140, 45),
    kiri     = Color(70, 150, 235),
    suna     = Color(210, 180, 80),
    akatsuki = Color(200, 50, 50),
    vagabond = Color(150, 150, 150),
    nukenin  = Color(180, 50, 50),
}
local DEFAULT_FACTION_COLOR = Color(170, 170, 170)

local function FactionColor(faction)
    if not faction or faction == "" then return DEFAULT_FACTION_COLOR end
    return FACTION_COLORS[string.lower(faction)] or DEFAULT_FACTION_COLOR
end

local CIRCLE_VERTICES = {}
do
    local segments = 32
    for i = 0, segments do
        local a = math.rad((i / segments) * -360)
        CIRCLE_VERTICES[i + 1] = { x = math.sin(a), y = math.cos(a) }
    end
end

local _circleVerts = {}
for i = 1, #CIRCLE_VERTICES do
    _circleVerts[i] = { x = 0, y = 0 }
end

local function DrawFilledCircle(x, y, radius, color)
    for i, v in ipairs(CIRCLE_VERTICES) do
        _circleVerts[i].x = x + v.x * radius
        _circleVerts[i].y = y + v.y * radius
    end
    surface.SetDrawColor(color)
    draw.NoTexture()
    surface.DrawPoly(_circleVerts)
end

local _dotColor = Color(0, 0, 0, 255)
-- Decalages ajoutes en place (Add) a la position fraiche du joueur : meme somme
-- flottante que `pos + Vector(...)`, sans deux Vector jetes par joueur et par image.
local OFFSET_DOT = Vector(0, 0, 90)
local OFFSET_ESP = Vector(0, 0, 20)

local nextUpdate = 0
local cachedPlayers = {}

hook.Add("HUDPaint", "ARK_StaffMode_DrawDots", function()
    local localPly = LocalPlayer()
    if not IsValid(localPly) or not localPly:GetNWBool("ARK_InStaffMode", false) then return end

    local now = CurTime()
    if now > nextUpdate then
        cachedPlayers = player.GetAll()
        nextUpdate = now + 0.05
    end
    if _G.ARK_ECRAN_VIDE then return end   -- écran vide (F6) ; la liste ci-dessus sert aussi aux halos

    local localPos = localPly:GetPos()
    local scrW, scrH = ScrW(), ScrH()

    for _, ply in ipairs(cachedPlayers) do
        if ply == localPly or not IsValid(ply) then continue end

        local pos = ply:GetPos()
        pos:Add(OFFSET_DOT)
        local dist = localPos:Distance(pos)
        if dist > MAX_DISTANCE then continue end

        -- Point colore par VILLAGE : c'est ce qui permet de lire la carte d'un
        -- coup d'oeil, y compris au-dela de la portee des halos et du HUD.
        -- Le staff garde son rouge : savoir ou sont ses collegues prime.
        -- Couleur cachee 2 s par joueur : sans cela on relisait deux netvars
        -- pour CHAQUE joueur a CHAQUE frame.
        local dotColor
        if ply:GetNWBool("ARK_InStaffMode", false) then
            dotColor = COLOR_DOT_STAFF
        else
            if not ply._ArkDotColAt or now > ply._ArkDotColAt then
                ply._ArkDotCol   = FactionColor(ply:GetNWString("CharacterFaction", ""))
                ply._ArkDotColAt = now + 2
            end
            dotColor = ply._ArkDotCol or COLOR_DOT_NORMAL
        end

        local screenPos = pos:ToScreen()
        if not screenPos.visible then
            screenPos.x = math.Clamp(screenPos.x, 20, scrW - 20)
            screenPos.y = math.Clamp(screenPos.y, 20, scrH - 20)
        end

        local alpha = math.Clamp(255 - (dist / MAX_DISTANCE) * 255, 30, 255)
        _dotColor.r = dotColor.r; _dotColor.g = dotColor.g; _dotColor.b = dotColor.b; _dotColor.a = alpha
        DrawFilledCircle(screenPos.x, screenPos.y, math.Clamp(12 - (dist / 2000), 3, 10), _dotColor)
    end
end)

hook.Add("PreDrawHalos", "ARK_StaffMode_Halos", function()
    local localPly = LocalPlayer()
    if not IsValid(localPly) or not localPly:GetNWBool("ARK_InStaffMode", false) then return end

    local staffTbl, playerTbl = {}, {}
    for _, ply in ipairs(cachedPlayers) do
        if ply == localPly or not IsValid(ply) then continue end
        if ply:GetNWBool("ARK_InStaffMode", false) then
            staffTbl[#staffTbl + 1] = ply
        else
            playerTbl[#playerTbl + 1] = ply
        end
    end

    -- ARK.HaloAdd (cull distance + top-N proches) et JAMAIS halo.Add brut sur
    -- la liste complete. halo.Render REDESSINE chaque entite haloee 2 fois de
    -- plus par frame (masque stencil + re-dessin ignoreZ par-dessus) : a 53
    -- joueurs en PVS, l'ancien appel produisait ~200 rendus de joueurs par
    -- frame au lieu de ~53 — tous les hooks PostPlayerDraw/PrePlayerDraw
    -- (accessoires, katanas, flexes, peau) etaient payes 3-4 fois, plus
    -- 4,7 ms/frame de RenderHalos seul. Mesure en staff a 62 joueurs :
    -- 25 FPS, 35% de la fenetre dans le bloc player-draw.
    -- Les halos restent sur les joueurs PROCHES (la ou on les distingue) ;
    -- les points ESP au-dessus des tetes, quasi gratuits, couvrent deja tout
    -- le monde a toute distance.
    -- DEUX GROUPES, PAS UN DE PLUS. Chaque appel a halo.Add declenche une passe
    -- de rendu complete en plus : colorer les halos par village (6 factions)
    -- multiplierait le cout par trois, exactement l'inverse du but recherche.
    -- La distinction par village se fait donc dans le texte et les points, qui
    -- eux sont gratuits.
    --
    -- Plafonds resserres explicitement : 900 unites et 6 joueurs pour le groupe
    -- des joueurs (au-dela, le point ESP suffit a les situer), un peu plus large
    -- pour le staff qui est rare et qu'on veut retrouver de loin.
    if ARK and ARK.HaloAdd then
        if #playerTbl > 0 then ARK.HaloAdd(playerTbl, HALO_PLAYER, 2, 2, 1, true, true, 900, 6) end
        if #staffTbl  > 0 then ARK.HaloAdd(staffTbl,  HALO_STAFF,  2, 2, 1, true, true, 1500, 6) end
    else
        -- Repli sans le limiteur : on borne nous-memes, sinon 60 joueurs en vue
        -- font 3 rendus chacun par frame.
        local function Trim(tbl, maxDist)
            local eye, out, n = EyePos(), {}, 0
            for i = 1, #tbl do
                if n >= 6 then break end
                if eye:DistToSqr(tbl[i]:GetPos()) <= maxDist * maxDist then
                    n = n + 1
                    out[n] = tbl[i]
                end
            end
            return out, n
        end

        local p, pn = Trim(playerTbl, 900)
        local s, sn = Trim(staffTbl, 1500)
        if pn > 0 then halo.Add(p, HALO_PLAYER, 2, 2, 1, true, true) end
        if sn > 0 then halo.Add(s, HALO_STAFF,  2, 2, 1, true, true) end
    end
end)

local espNextUpdate = 0
local espCachedPlayers = {}

local _espCache = {}
local ESP_CACHE_TTL = 0.25

hook.Add("HUDPaint", "ARK_StaffMode_DrawESP", function()
    if _G.ARK_CINEMA_ACTIVE then return end
    local localPly = LocalPlayer()
    if not IsValid(localPly) or not localPly:GetNWBool("ARK_InStaffMode", false) then return end

    local now = CurTime()
    if now > espNextUpdate then
        espCachedPlayers = player.GetAll()
        espNextUpdate = now + 0.5
    end

    local localPos = localPly:GetPos()
    local scrW, scrH = ScrW(), ScrH()

    for _, ply in ipairs(espCachedPlayers) do
        if not IsValid(ply) or ply == localPly then continue end

        local dist = localPos:DistToSqr(ply:GetPos())
        if dist > ESP_MAX_DISTANCE * ESP_MAX_DISTANCE then continue end

        local iHeadBone = ply:LookupBone("ValveBiped.Bip01_Head1")
        if not isnumber(iHeadBone) then continue end

        local vecPos = ply:GetBonePosition(iHeadBone)
        if not vecPos then continue end
        vecPos:Add(OFFSET_ESP)
        local scr = vecPos:ToScreen()
        if not scr.visible then continue end

        local eid = ply:EntIndex()
        local cache = _espCache[eid]
        if not cache or (now - cache.t) > ESP_CACHE_TTL then
            -- On ne calcule QUE ce qui est affiche. Grade, classe et niveau
            -- etaient encore lus et formates a chaque rafraichissement alors
            -- qu'ils ne sont plus dessines : autant de netvars et de
            -- concatenations pour rien, par joueur.
            local playerName = ARK_GetDisplayedRPName and ARK_GetDisplayedRPName(localPly, ply)
                or ply:GetNWString("CharacterName", "N/A")
            local faction    = ply:GetNWString("CharacterFaction", "")

            local currentHP = ply:GetNWInt("Ark_HP", 0)
            local maxHP     = ply:GetNWInt("Ark_MaxHP", 100)
            if maxHP <= 0 then maxHP = 100 end

            local currentChakra = ply:GetNWInt("Ark_Chakra", 0)
            local maxChakra     = ply:GetNWInt("Ark_MaxChakra", 100)
            if maxChakra <= 0 then maxChakra = 100 end

            cache = {
                t            = now,
                playerName   = playerName,
                factionColor = FactionColor(faction),
                hpFrac       = math.Clamp(currentHP / maxHP, 0, 1),
                chFrac       = math.Clamp(currentChakra / maxChakra, 0, 1),
            }
            _espCache[eid] = cache
        end

        -- ── Affichage COMPACT ──────────────────────────────────────────────
        -- Une ligne de texte, deux barres fines. L'ancienne version empilait
        -- cinq boites de 200x22 par joueur : illisible des qu'il y avait du
        -- monde, et 15 draw.RoundedBox par joueur et par frame.
        -- Ici : 1 texte + 4 rectangles pleins, sans coins arrondis (RoundedBox
        -- dessine plusieurs primitives, DrawRect une seule).
        local cx = scr.x
        local cy = scr.y - 34

        local barW, barH, gap = 84, 4, 2
        local halfW = barW / 2
        local fc = cache.factionColor

        -- Nom colore par village : c'est la couleur qui identifie, pas un badge.
        draw.SimpleTextOutlined(cache.playerName, "ARK_StaffHUD_Name",
            cx, cy, fc, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, COLOR_BLACK)

        local hpY = cy + 4
        surface.SetDrawColor(0, 0, 0, 200)
        surface.DrawRect(cx - halfW - 1, hpY - 1, barW + 2, barH + 2)
        surface.SetDrawColor(fc.r, fc.g, fc.b, 255)
        surface.DrawRect(cx - halfW, hpY, barW * cache.hpFrac, barH)

        local chY = hpY + barH + gap
        surface.SetDrawColor(0, 0, 0, 200)
        surface.DrawRect(cx - halfW - 1, chY - 1, barW + 2, barH + 2)
        surface.SetDrawColor(COLOR_CHAKRA_BAR.r, COLOR_CHAKRA_BAR.g, COLOR_CHAKRA_BAR.b, 255)
        surface.DrawRect(cx - halfW, chY, barW * cache.chFrac, barH)
    end

    draw.SimpleTextOutlined("En service", "ARK_StaffHUD_EnService", ScrW() / 2, ScrH() * 0.03, COLOR_ENSERVICE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 2, COLOR_BLACK)
end)

hook.Add("PlayerDisconnected", "ARK_StaffESP_PurgeCache", function(ply)
    if IsValid(ply) then _espCache[ply:EntIndex()] = nil end
end)

-- Les sons qu'un client joue lui-meme pour un staff en mode staff (ou ce
-- qu'il porte) : coupes chez les autres. Le staff, lui, s'entend toujours.
local function JoueurSource(ent)
    if not IsValid(ent) then return nil end
    if ent:IsPlayer() then return ent end
    local o = ent:GetOwner()
    if IsValid(o) and o:IsPlayer() then return o end
    local p = ent:GetParent()
    if IsValid(p) and p:IsPlayer() then return p end
end
hook.Add("EntityEmitSound", "ARK_StaffMode_MuetCL", function(data)
    local p = JoueurSource(data.Entity)
    if p and p ~= LocalPlayer() and p:GetNWBool("ARK_InStaffMode", false) then return false end
end)

hook.Add("PrePlayerDraw", "ARK_StaffMode_SkipPlayerDraw", function(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if ply:GetNWBool("ARK_InStaffMode", false) then
        return true
    end
end)

hook.Add("ShouldDrawLocalPlayer", "ARK_StaffMode_HideLocalBody", function(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if ply:GetNWBool("ARK_InStaffMode", false) then
        return false
    end
end)

hook.Add("PreDrawViewModel", "ARK_StaffMode_HideViewModel", function(vm, ply, weapon)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if ply ~= LocalPlayer() then return end
    if ply:GetNWBool("ARK_InStaffMode", false) then
        return true
    end
end)

hook.Add("PostPlayerDraw", "ARK_StaffMode_WeaponNoDraw", function(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return end

    -- Gate reordonne : GetActiveWeapon n'est appele que si le joueur est en
    -- staff mode OU qu'une arme a ete cachee (branche restore) — plus de
    -- GetActiveWeapon par joueur rendu par frame pour les 99% non-staff.
    if ply:GetNWBool("ARK_InStaffMode", false) then
        local wep = ply:GetActiveWeapon()
        if IsValid(wep) then
            wep:SetNoDraw(true)
            wep._ARK_StaffNoDrawWeapon = true
            ply._ArkStaffWepHidden = true
        end
    elseif ply._ArkStaffWepHidden then
        local wep = ply:GetActiveWeapon()
        if IsValid(wep) and wep._ARK_StaffNoDrawWeapon then
            wep:SetNoDraw(false)
            wep._ARK_StaffNoDrawWeapon = nil
        end
        ply._ArkStaffWepHidden = nil
    end
end)


-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/client/cl_medical_reveil.lua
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

-- SE RÉVEILLER À L'HÔPITAL — ce que voient le blessé et les médecins.
-- (Le serveur : sv_medical_reveil.lua.)
--
--   LE BLESSÉ. Il reprend connaissance : noir complet, puis la vue revient
--   floue et délavée, le cœur cogne, les bords de l'écran battent en rouge
--   avec lui. « GRAVEMENT BLESSÉ » s'affiche, puis un encart reste en bas de
--   l'écran tant qu'il attend : un médecin est prévenu, et les soins d'office
--   tombent au bout de 15 minutes.
--
--   LES MÉDECINS de son hôpital. Un repère rouge sur son lit, à travers les
--   murs et à toute distance ; collé au bord de l'écran avec une flèche quand
--   il est derrière soi (même principe que le ping d'escouade).
--
-- Les deux états ont une échéance (le serveur l'envoie) : rien ne reste
-- collé si un message de fin se perd.

if not CLIENT then return end

local RNDX = include("rndx.lua")
local function S(v) return math.max(1, math.floor(v * (ScrH() / 1080))) end

local ROUGE   = Color(232, 84, 84)
local FOND    = Color(14, 16, 22, 225)
-- couleurs de travail, mutées en place (aucune allocation par image)
local cRouge, cBlanc, cGris, cFond, cNoir = Color(232, 84, 84), Color(240, 240, 240), Color(190, 194, 204), Color(14, 16, 22), Color(0, 0, 0)

local MAT_FLOU = Material("pp/blurscreen")
local MAT_HAUT, MAT_BAS = Material("vgui/gradient-u"), Material("vgui/gradient-d")
local MAT_GAUCHE, MAT_DROITE = Material("vgui/gradient-l"), Material("vgui/gradient-r")
-- `player/heartbeat1.wav` BOUCLE TOUT SEUL. Joue en surface.PlaySound (aucune
-- poignee), il ne s'arretait jamais : le patient soigne gardait le coeur dans
-- les oreilles pour toute sa session (report du 11 octobre 2026). On le lance
-- UNE fois par EmitSound et on le coupe par StopSound, comme cl_yamanaka_chute.
local SON_COEUR = "player/heartbeat1.wav"
local coeurJoue = false

local function Coeur(oui)
    if oui == coeurJoue then return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    coeurJoue = oui
    if oui then lp:EmitSound(SON_COEUR, 60, 100, 0.55) else lp:StopSound(SON_COEUR) end
end

local VILLAGES = { Konoha = "Hôpital de Konoha", Kiri = "Hôpital de Kiri", Suna = "Hôpital de Suna", Nukenin = "Infirmerie" }

local function Rampe(t, a, b) return math.Clamp((t - a) / (b - a), 0, 1) end

-- ── Le blessé ───────────────────────────────────────────────────────────────
local R = { fin = 0, debut = 0, lieu = "", sortie = 0 }

net.Receive("ARK_MED_Reveil", function()
    local fin, faction = net.ReadFloat(), net.ReadString()
    if fin > 0 then
        R.fin, R.debut, R.sortie = fin, CurTime(), 0
        R.lieu = VILLAGES[faction] or "Hôpital"
    elseif R.fin > 0 then
        -- soigné : les effets s'effacent en 1,5 s au lieu de s'éteindre net
        R.sortie = CurTime()
    end
end)

--- Force des effets : 1 en attente, décroît à la sortie, 0 au repos.
local function Force()
    if R.fin <= 0 then return 0 end
    local now = CurTime()
    if now >= R.fin then R.fin = 0 return 0 end
    if R.sortie > 0 then
        local f = 1 - (now - R.sortie) / 1.5
        if f <= 0 then R.fin, R.sortie = 0, 0 return 0 end
        return f
    end
    return 1
end

--- Le battement : rapide au réveil, il s'apaise en une vingtaine de secondes,
--- puis se tait (un son en boucle 15 minutes deviendrait un supplice).
local function Battement(age)
    local periode = 0.75 + math.min(age, 20) * 0.03
    return periode, age < 24
end

local COULEUR = {
    ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1,
    ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
}

-- Le son se decide ici et pas dans HUDPaint : HUD masque (cl_drawhud 0) ou
-- QTE a l'ecran, il s'arrete quand meme a l'heure.
hook.Add("Think", "ARK_MED_Reveil_Coeur", function()
    local veut = false
    if R.fin > 0 and R.sortie == 0 and CurTime() < R.fin then
        local _, audible = Battement(CurTime() - R.debut)
        veut = audible
    end
    if veut ~= coeurJoue then Coeur(veut) end
end)

hook.Add("RenderScreenspaceEffects", "ARK_MED_Reveil", function()
    local f = Force()
    if f <= 0 then return end
    local age = CurTime() - R.debut
    local periode = Battement(age)
    local pouls = math.max(0, math.sin((CurTime() - R.debut) / periode * math.pi * 2)) ^ 4
    -- délavé et un peu rouge, plus fort au réveil
    local reveil = 1 - Rampe(age, 3, 14)
    COULEUR["$pp_colour_colour"] = 1 - f * (0.3 + 0.35 * reveil)
    COULEUR["$pp_colour_contrast"] = 1 + f * 0.08
    COULEUR["$pp_colour_brightness"] = -f * (0.04 + 0.06 * reveil)
    COULEUR["$pp_colour_addr"] = f * (0.02 + 0.05 * pouls)
    DrawColorModify(COULEUR)
end)

local function Flou(force)
    if force <= 0.02 then return end
    surface.SetMaterial(MAT_FLOU)
    surface.SetDrawColor(255, 255, 255, 255)
    for i = 1, 3 do
        MAT_FLOU:SetFloat("$blur", force * i * 2)
        MAT_FLOU:Recompute()
        render.UpdateScreenEffectTexture()
        surface.DrawTexturedRect(0, 0, ScrW(), ScrH())
    end
end

local function Vignette(a, w, h)
    if a <= 1 then return end
    cRouge.r, cRouge.g, cRouge.b, cRouge.a = 150, 10, 10, a
    surface.SetDrawColor(cRouge)
    local e = S(260)
    surface.SetMaterial(MAT_HAUT) surface.DrawTexturedRect(0, 0, w, e)
    surface.SetMaterial(MAT_BAS) surface.DrawTexturedRect(0, h - e, w, e)
    surface.SetMaterial(MAT_GAUCHE) surface.DrawTexturedRect(0, 0, e, h)
    surface.SetMaterial(MAT_DROITE) surface.DrawTexturedRect(w - e, 0, e, h)
end

local function Croix(cx, cy, t, col)
    local b = math.max(2, math.floor(t / 3))
    RNDX.Draw(math.floor(b / 2), cx - b / 2, cy - t / 2, b, t, col)
    RNDX.Draw(math.floor(b / 2), cx - t / 2, cy - b / 2, t, b, col)
end

local function Texte(txt, police, x, y, col, ax)
    cNoir.a = math.min(220, col.a)
    draw.SimpleText(txt, police, x + 2, y + 2, cNoir, ax or TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(txt, police, x, y, col, ax or TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- libellé du compte à rebours, refait une fois par seconde seulement
local resteCache, resteTexte = -1, ""
local function Reste()
    local s = math.max(0, math.floor(R.fin - CurTime()))
    if s ~= resteCache then
        resteCache = s
        resteTexte = string.format("Un médecin a été prévenu · soins d'office dans %d:%02d", math.floor(s / 60), s % 60)
    end
    return resteTexte
end

hook.Add("HUDPaint", "ARK_MED_Reveil", function()
    local f = Force()
    if f <= 0 then return end
    if ARK_QTE and ARK_QTE.IsActive and ARK_QTE.IsActive() then return end   -- le QTE prime
    local w, h = ScrW(), ScrH()
    local now = CurTime()
    local age = now - R.debut

    -- le cœur
    local periode = Battement(age)
    local pouls = math.max(0, math.sin(age / periode * math.pi * 2)) ^ 4

    -- la vue revient floue, les bords battent avec le cœur
    Flou(f * (1 - Rampe(age, 2, 12)) * 3)
    -- forte au reveil, puis un rappel discret : 15 minutes a battre plein
    -- ecran deviendraient insupportables
    Vignette(f * (70 + 120 * pouls) * (age < 30 and 1 or 0.35), w, h)

    -- noir complet au réveil, puis il se lève
    local noir = 1 - Rampe(age, 1.2, 3.8)
    if noir > 0 then
        cNoir.a = math.floor(255 * noir * f)
        surface.SetDrawColor(cNoir)
        surface.DrawRect(0, 0, w, h)
        local a = math.floor(255 * Rampe(age, 0.3, 1.2) * (1 - Rampe(age, 2.6, 3.6)) * f)
        if a > 0 then
            cGris.a = a
            Texte("Vous reprenez connaissance…", "ArkUI_H2", w / 2, h / 2, cGris)
        end
    end

    -- le message, au centre
    local m = Rampe(age, 3.2, 4.2) * (1 - Rampe(age, 9, 10.5)) * f
    if m > 0 then
        cRouge.r, cRouge.g, cRouge.b, cRouge.a = ROUGE.r, ROUGE.g, ROUGE.b, math.floor(255 * m)
        Texte("GRAVEMENT BLESSÉ", "ArkUI_Display", w / 2, h * 0.40, cRouge)
        cBlanc.a = math.floor(240 * m)
        Texte(R.lieu .. " · ne bougez pas, on vient vous soigner", "ArkUI_Body", w / 2, h * 0.40 + S(46), cBlanc)
    end

    -- l'encart, tant qu'il attend
    local e = Rampe(age, 9.5, 10.5) * f
    if e > 0 then
        local cw, ch = S(520), S(64)
        local x, y = (w - cw) / 2, h - ch - S(60)
        cFond.a = math.floor(FOND.a * e)
        RNDX.Draw(S(12), x, y, cw, ch, cFond)
        cRouge.r, cRouge.g, cRouge.b, cRouge.a = ROUGE.r, ROUGE.g, ROUGE.b, math.floor(255 * e)
        RNDX.Draw(S(12), x, y, S(6), ch, cRouge, RNDX.NO_TR + RNDX.NO_BR)
        local r = S(18) * (1 + 0.12 * pouls)
        RNDX.DrawCircle(x + S(40), y + ch / 2, r, cRouge)
        cBlanc.a = math.floor(255 * e)
        Croix(x + S(40), y + ch / 2, S(18), cBlanc)
        Texte("GRAVEMENT BLESSÉ", "ArkUI_H2", x + S(72), y + S(22), cRouge, TEXT_ALIGN_LEFT)
        cGris.a = math.floor(230 * e)
        Texte(Reste(), "ArkUI_Small", x + S(72), y + S(44), cGris, TEXT_ALIGN_LEFT)
    end
end)

-- ── Les médecins : repères sur les lits ────────────────────────────────────
local Detresse = {}          -- liste { idx, pos, nom, fin, metres, texte }

net.Receive("ARK_MED_Detresse", function()
    local avant = {}
    for _, d in ipairs(Detresse) do avant[d.idx] = true end
    local n = net.ReadUInt(5)
    local liste, nouveau = {}, false
    for i = 1, n do
        local d = { idx = net.ReadUInt(8), pos = net.ReadVector(), nom = net.ReadString(), fin = net.ReadFloat(), metres = -1, texte = "" }
        d.pos.z = d.pos.z + 40
        liste[i] = d
        if not avant[d.idx] then nouveau = true end
    end
    Detresse = liste
    if nouveau then
        surface.PlaySound("buttons/blip1.wav")
        if ARK_SendNotification then ARK_SendNotification("Hôpital", "Un blessé attend au lit.", "error", 6) end
    end
end)

local METRE = 0.01905

local POLY = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }   -- reutilise, jamais recree
local function Fleche(x, y, ang, t, col)
    local c, s = math.cos(ang), math.sin(ang)
    POLY[1].x, POLY[1].y = x + c * t, y + s * t
    POLY[2].x, POLY[2].y = x + (-c * 0.6 - s * 0.7) * t, y + (-s * 0.6 + c * 0.7) * t
    POLY[3].x, POLY[3].y = x + (-c * 0.6 + s * 0.7) * t, y + (-s * 0.6 - c * 0.7) * t
    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawPoly(POLY)
end

hook.Add("HUDPaint", "ARK_MED_Detresse", function()
    if #Detresse == 0 then return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local now = CurTime()
    local w, h = ScrW(), ScrH()
    local marge = S(70)
    local oeil = lp:EyePos()
    local pouls = 0.5 + 0.5 * math.sin(now * 4)

    for i = #Detresse, 1, -1 do
        local d = Detresse[i]
        if now >= d.fin then
            table.remove(Detresse, i)
        else
            local scr = d.pos:ToScreen()
            local x, y = scr.x, scr.y
            local hors = not scr.visible or x < marge or x > w - marge or y < marge or y > h - marge
            if hors then
                -- derrière ou hors champ : collé au bord, flèche vers lui
                local dx, dy = x - w / 2, y - h / 2
                if not scr.visible then dx, dy = -dx, -dy end
                local ang = math.atan2(dy, dx)
                local rx, ry = (w / 2 - marge), (h / 2 - marge)
                local k = math.min(rx / math.max(math.abs(math.cos(ang)), 0.001), ry / math.max(math.abs(math.sin(ang)), 0.001))
                x, y = w / 2 + math.cos(ang) * k, h / 2 + math.sin(ang) * k
                cRouge.r, cRouge.g, cRouge.b, cRouge.a = ROUGE.r, ROUGE.g, ROUGE.b, 235
                Fleche(x + math.cos(ang) * S(34), y + math.sin(ang) * S(34), ang, S(12), cRouge)
            end

            -- halo qui pulse, disque, croix blanche
            cRouge.r, cRouge.g, cRouge.b, cRouge.a = ROUGE.r, ROUGE.g, ROUGE.b, math.floor(60 + 60 * pouls)
            RNDX.DrawCircle(x, y, S(26) + S(8) * pouls, cRouge)
            cRouge.a = 240
            RNDX.DrawCircle(x, y, S(20), cRouge)
            cBlanc.a = 255
            Croix(x, y, S(20), cBlanc)

            -- nom et distance (texte refait seulement quand le mètre change)
            local m = math.floor(oeil:Distance(d.pos) * METRE)
            if m ~= d.metres then
                d.metres = m
                d.texte = "Blessé · " .. d.nom .. " · " .. m .. " m"
            end
            cBlanc.a = 245
            Texte(d.texte, "ArkUI_Small", x, y + S(36), cBlanc)
        end
    end
end)


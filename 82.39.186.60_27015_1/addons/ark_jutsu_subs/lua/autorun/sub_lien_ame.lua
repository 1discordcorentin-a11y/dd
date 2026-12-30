-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_lien_ame.lua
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

if SERVER then AddCSLuaFile() end

local JID = "sub_lien_ame"

-- ─── Network strings ───────────────────────────────────────────────────────
if SERVER then
    util.AddNetworkString("ARK_LienAme_TPFx")
    util.AddNetworkString("ARK_LienAme_TransposeFx")
    util.AddNetworkString("ARK_LienAme_Aura")
end

-- ─── SteamIDs des jumeaux (geres via SAM : /liename) ──────────────────────
-- Plus de ConVar/whitelist hardcodee : persiste dans data/ark_lien_ame.json,
-- pilote par la commande SAM ark_sam_liename.lua (ARK_SetLienAme).
if SERVER then
    local LIEN_FILE = "ark_lien_ame.json"
    ARK_LIEN_AME = ARK_LIEN_AME or { sid1 = "", sid2 = "" }

    local function SaveLienAme()
        file.Write(LIEN_FILE, util.TableToJSON(ARK_LIEN_AME, true))
    end

    local function LoadLienAme()
        if file.Exists(LIEN_FILE, "DATA") then
            local t = util.JSONToTable(file.Read(LIEN_FILE, "DATA") or "") or {}
            ARK_LIEN_AME = { sid1 = tostring(t.sid1 or ""), sid2 = tostring(t.sid2 or "") }
        else
            -- Seed des jumeaux actuels (ex-ConVar) ; modifiable ensuite via SAM.
            ARK_LIEN_AME = { sid1 = "STEAM_0:0:608817024", sid2 = "STEAM_0:1:759419917" }
            SaveLienAme()
        end
    end
    LoadLienAme()

    -- API SAM : slot 1|2, steamid "" => retire ce jumeau. Renvoie ok, valeur.
    function ARK_SetLienAme(slot, steamid)
        slot = tonumber(slot)
        steamid = tostring(steamid or ""):Trim()
        if slot == 1 then ARK_LIEN_AME.sid1 = steamid
        elseif slot == 2 then ARK_LIEN_AME.sid2 = steamid
        else return false end
        SaveLienAme()
        return true, steamid
    end
end

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

-- ═══════════════════════════════════════════════════════════════════════════
-- SERVER
-- ═══════════════════════════════════════════════════════════════════════════
if SERVER then include("ark_sv_blocs/autorun/sub_lien_ame.lua")(JID) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/sub_lien_ame.lua, plus envoyee aux joueurs

-- ═══════════════════════════════════════════════════════════════════════════
-- CLIENT
-- ═══════════════════════════════════════════════════════════════════════════
if CLIENT then

-- ─── Cooldowns ────────────────────────────────────────────────────────────
-- LES BARRES LISENT LA RECHARGE REELLE, celle que le serveur a posee (reduction
-- de l'equipement et chance de reset comprises), recue par le canal commun des
-- recharges. Avant, elles affichaient la valeur brute de la config : une barre
-- de 120 s sur une recharge qui en durait 60, ou qui n'existait pas.
-- Une seule recharge pour I et T, partagee par les deux jumeaux (serveur, CLE_LIEN).
local CLE_LIEN = "sub_lien_ame_lien"
local COUL_LIEN = Color(110, 70, 220)

--- Reste et fraction restante d'une recharge, ou nil si elle est finie.
local function Recharge(cle)
    local C = ARK_COMBAT
    local fin = C and C.Cooldowns and C.Cooldowns[cle]
    if not fin then return nil end
    local now = CurTime()
    local reste = fin - now
    if reste <= 0 then return nil end
    local debut = C.CooldownStart and C.CooldownStart[cle] or now
    local total = math.max(fin - debut, 0.01)
    return reste, math.Clamp(reste / total, 0, 1)
end

-- ─── Barres de cooldown ────────
local function RS_Lien(v) return v * (ScrH() / 1080) end

local function DrawLienBar(x, y, barW, barH, frac, color, label)
    surface.SetDrawColor(18, 20, 28, 210)
    surface.DrawRect(x, y, barW, barH)

    surface.SetDrawColor(color.r, color.g, color.b, 235)
    surface.DrawRect(x, y, barW * frac, barH)

    surface.SetDrawColor(255, 255, 255, 70)
    surface.DrawOutlinedRect(x, y, barW, barH, 1)

    local tx = x + barW * 0.5
    local ty = y - RS_Lien(3)
    local black = Color(0, 0, 0, 220)
    for ox = -1, 1 do
        for oy = -1, 1 do
            if ox ~= 0 or oy ~= 0 then
                draw.SimpleText(label, "DermaDefault", tx + ox, ty + oy, black,
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
            end
        end
    end
    draw.SimpleText(label, "DermaDefault", tx, ty,
        Color(200, 180, 255, 220),
        TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
end

hook.Add("ArkCombat_AfterSpeedText", "ARK_LienAme_CooldownBars", function(ply, centerX, textBottomY, speedNum)
    if ply ~= LocalPlayer() then return end
    if not IsValid(ply) or not ply:Alive() then return end
    if not ply:GetNWBool("Ark_LienAme_Active", false) then return end

    surface.SetFont("ArkCombat_HUD_Speed")
    local tw, th = surface.GetTextSize("Vitesse : " .. tostring(speedNum))
    local pad  = RS_Lien(12)
    local barW = RS_Lien(132)
    local barH = math.max(RS_Lien(18), 18)
    -- décalé d'un barW+pad supplémentaire pour ne pas chevaucher le juken parfait
    local x    = centerX + tw * 0.5 + pad + barW + pad
    local y0   = textBottomY - th * 0.5 - barH * 0.5 - RS_Lien(60)

    -- Une barre : Transposition (I) et Teleportation (T) partagent la recharge.
    local rem, frac = Recharge(CLE_LIEN)
    if rem then
        DrawLienBar(x, y0, barW, barH, frac, COUL_LIEN,
            "[I] [T] Lien  " .. math.ceil(rem) .. "s")
    end
end)

-- ─── Particule Transposition (swap) ──────────────────────────────────────
net.Receive("ARK_LienAme_TransposeFx", function()
    local p1 = net.ReadEntity()
    local p2 = net.ReadEntity()
    timer.Simple(0.05, function()
        if IsValid(p1) then
            ParticleEffect("arkaia_aura_senju2_add", p1:GetPos(), Angle(0, 0, 0))
            ParticleEffectAttach("arkaia_aura_senju2_add", PATTACH_ABSORIGIN_FOLLOW, p1, 0)
        end
        if IsValid(p2) then
            ParticleEffect("arkaia_aura_senju2_add", p2:GetPos(), Angle(0, 0, 0))
            ParticleEffectAttach("arkaia_aura_senju2_add", PATTACH_ABSORIGIN_FOLLOW, p2, 0)
        end
    end)
end)

-- ─── Particule TP (arrivée) ───────────────────────────────────────────────
net.Receive("ARK_LienAme_TPFx", function()
    local ply = net.ReadEntity()
    timer.Simple(0.05, function()
        if IsValid(ply) then
            ParticleEffect("arkaia_aura_senju2_add", ply:GetPos(), Angle(0, 0, 0))
            ParticleEffectAttach("arkaia_aura_senju2_add", PATTACH_ABSORIGIN_FOLLOW, ply, 0)
        end
    end)
end)


-- ─── Particules d'aura ────────────────────────────────────────────────────
-- L'AURA SE REPARE TOUTE SEULE. Elle etait posee UNE fois, a la reception d'un
-- seul message : n'importe quel arret global des particules du joueur — la fin
-- de la recharge de chakra, un nettoyage d'effets, une technique — l'eteignait
-- pour de bon, et qui arrivait ensuite a portee ne la voyait jamais. Chaque
-- client la tient maintenant lui-meme d'apres le role du jumeau (une variable
-- reseau), et la recree des qu'elle a disparu.
local AURAS = { [1] = "arkaia_aura_porte8_base_copy", [2] = "arkaia_1_aura_uchiha" }
local Auras = {}       -- [joueur] = { fx = CNewParticleEffect, role = n }
local prochainScan = 0

local function Eteindre(ply)
    local a = Auras[ply]
    if a and a.fx and a.fx:IsValid() then a.fx:StopEmission(false, true) end
    Auras[ply] = nil
end

local function TenirAuras()
    for ply in pairs(Auras) do
        if not IsValid(ply) then Auras[ply] = nil end
    end
    for _, ply in ipairs(player.GetAll()) do
        local role = ply:GetNWInt("Ark_LienAme_Role", 0)
        local voulu = AURAS[role]
        local visible = voulu and ply:Alive() and not ply:IsDormant()
            and not (ARK_IsPlayerInvisible and ARK_IsPlayerInvisible(ply))
        local a = Auras[ply]
        if not visible then
            if a then Eteindre(ply) end
        elseif not a or a.role ~= role or not (a.fx and a.fx:IsValid()) then
            if a then Eteindre(ply) end
            local fx = ply:CreateParticleEffect(voulu,
                { { attachtype = PATTACH_ABSORIGIN_FOLLOW, entity = ply } })
            Auras[ply] = { fx = fx, role = role }
        end
    end
end

hook.Add("Think", "ARK_LienAme_Auras", function()
    local now = CurTime()
    if now < prochainScan then return end
    prochainScan = now + 0.5
    TenirAuras()
end)

-- Le message du serveur ne fait plus que hater la prochaine verification :
-- l'etat, lui, vient du role.
net.Receive("ARK_LienAme_Aura", function()
    net.ReadEntity() net.ReadString() net.ReadBool()
    prochainScan = 0
end)

-- ─── Battement de cœur tant que le lien est actif ────────────────────────
local lienHeartbeatOn = false
hook.Add("Think", "ARK_LienAme_Heartbeat", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local active = lp:GetNWBool("Ark_LienAme_Active", false)
    if active and not lienHeartbeatOn then
        lienHeartbeatOn = true
        lp:EmitSound("player/heartbeat1.wav", 60, 100, 0.5)
    elseif not active and lienHeartbeatOn then
        lienHeartbeatOn = false
        lp:StopSound("player/heartbeat1.wav")
    end
end)

-- ─── Nettoyage sur changement de map ──────────────────────────────────────
hook.Add("PostCleanupMap", "ARK_LienAme_ClientCleanup", function()
    prochainScan = 0
    if lienHeartbeatOn then
        local lp = LocalPlayer()
        if IsValid(lp) then lp:StopSound("player/heartbeat1.wav") end
        lienHeartbeatOn = false
    end
end)

end -- CLIENT


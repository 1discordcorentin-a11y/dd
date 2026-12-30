-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_mirage_solaire.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

--[[ GENJUTSU : LE MIRAGE DU DIEU SOLAIRE (technique reservee de Mangetsu Hinode, commande boutique du 25/11/2026)
Le lanceur concentre son chakra solaire dans son regard. La cible plonge dans une illusion : le ciel se dore, un
soleil colossal (celui de la hache Rita, en or) se leve au-dessus d'elle, la lumiere avale le monde et Mangetsu
n'est plus qu'une silhouette lumineuse, repetee tout autour d'elle (ses gestes semblent venir de partout).
  1. L'ILLUSION (`mirage_duree`) : la cible est etourdie (ARK_CC « stun »).
  2. LE REVEIL : la chaleur (`chaleur_degats`), puis LA DESORIENTATION (`vertige_duree`, ARK_CC « vertige » : la
     cible garde ses actions) : la lumiere se retire peu a peu, les mirages de Mangetsu restent, sa marche part de
     travers (`vertige_derive_marche`), sa visee derive (`vertige_derive_visee`), elle est ralentie (`vertige_ralenti`).
Seule la cible voit l'illusion ; les autres voient les yeux dores du lanceur et un eclat de soleil sur la cible.
Logique : ce fichier ; rendu : subjutsu/cl_mirage_solaire.lua. Nombres : SUB_JUTSU_TREE (panel).
]]
ARK_MIRAGE_SOLAIRE = ARK_MIRAGE_SOLAIRE or {}
local M = ARK_MIRAGE_SOLAIRE
local JID = "sub_mirage_solaire"
M.JID = JID
M.COUCHE_RALENTI = "mirage_solaire"

--- Config du niveau (panel d'equilibrage applique), avec les valeurs internes (choregraphie, sons).
function M.Config(level)
    local entry = SUB_JUTSU_TREE and SUB_JUTSU_TREE[JID]
    local base = entry and entry.levels and entry.levels[level or 1]
    if not base then return end
    if SERVER and ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsuConfig then
        base = ARK_SUBJUTSU_SV.GetJutsuConfig(JID, level or 1) or base
        local copie = ARK_SUBJUTSU_SV.Config and ARK_SUBJUTSU_SV.Config[JID]
        if copie and copie.interne then entry = copie end
    elseif ARK_EQ and ARK_EQ.ApplyToConfig then
        base = ARK_EQ.ApplyToConfig(base, JID, level or 1)
    end
    local cfg = {}
    for k, v in pairs(base) do cfg[k] = v end
    for k, v in pairs(entry.interne or {}) do if cfg[k] == nil then cfg[k] = v end end
    return cfg
end

-- LA MARCHE DE TRAVERS (partage : la prediction du client et le serveur font le meme calcul, au meme CurTime).
-- Pendant la desorientation, l'entree de deplacement tourne d'un angle qui oscille (amplitude en degres, posee sur la
-- cible par le serveur) et s'eteint peu a peu jusqu'a la fin.
hook.Add("SetupMove", "ArkMirage_Marche", function(ply, mv)
    local fin = ply:GetNW2Float("ArkMirage_V1", 0)
    if fin <= 0 then return end
    local now = CurTime()
    if now >= fin then return end
    local amp = ply:GetNW2Float("ArkMirage_Derive", 0)
    if amp <= 0 then return end
    local f, s = mv:GetForwardSpeed(), mv:GetSideSpeed()
    if f == 0 and s == 0 then return end
    local debut = ply:GetNW2Float("ArkMirage_V0", now)
    local k = math.Clamp((fin - now) / math.max(fin - debut, 0.1), 0, 1)
    local a = math.rad(amp * k * math.sin((now - debut) * 1.7 + 0.6))
    local c, sn = math.cos(a), math.sin(a)
    mv:SetForwardSpeed(f * c - s * sn)
    mv:SetSideSpeed(f * sn + s * c)
end)

if CLIENT then
    include("subjutsu/cl_mirage_solaire.lua")
    return
end
AddCSLuaFile()
AddCSLuaFile("subjutsu/cl_mirage_solaire.lua")

util.AddNetworkString("ArkMirage")          -- l'illusion commence : cible + PVS + lanceur
util.AddNetworkString("ArkMirageVertige")   -- le reveil : la desorientation commence (duree reelle)
util.AddNetworkString("ArkMirageFin")       -- tout est coupe avant son terme

hook.Add("InitPostEntity", "ArkMirage_Precache", function()
    local entry = SUB_JUTSU_TREE and SUB_JUTSU_TREE[JID]
    for k, v in pairs(entry and entry.interne or {}) do
        if isstring(v) and string.sub(k, 1, 4) == "son_" then util.PrecacheSound(v) end
    end
end)

local function Num(v, d) return tonumber(v) or d end

--- Niveau du lanceur dans la technique (1 a 5). 08/12 : le jeu ne lisait que le niveau 1, les niveaux 2 a 5
--- regles au panel restaient sans effet.
local function Niveau(ply)
    local n = ARK_GetSubJutsuLevel and tonumber((ARK_GetSubJutsuLevel(ply, JID)))
    return math.Clamp(math.floor(n or 1), 1, 5)
end
M.Niveau = Niveau

local cfgCache, cfgT = {}, {}
local function Cfg(level)
    level = math.Clamp(math.floor(tonumber(level) or 1), 1, 5)
    local now = CurTime()
    if not cfgCache[level] or now >= (cfgT[level] or 0) then
        cfgCache[level] = M.Config(level) or M.Config(1) or cfgCache[level]
        cfgT[level] = now + 1
    end
    return cfgCache[level]
end
M.Cfg = Cfg

--- Le lanceur possede la technique (sub-jutsu appris, donne par le staff, ou kit de l'equilibreur).
local function Possede(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local eq = ARK_EQUILIBREUR_NIVEAU and ARK_EQUILIBREUR_NIVEAU(ply, JID)
    if eq then return eq >= 1 end
    local d = ply.Ark_CharacterData
    local subs = d and d.ark_sub_jutsu
    return subs ~= nil and (tonumber(subs[JID]) or 0) >= 1
end
M.Possede = Possede

local function Dire(ply, texte)
    if ARK_SendNotification then ARK_SendNotification(ply, "Mirage du Dieu Solaire", texte, "warning", 3) end
end

local function Visible(p)
    return IsValid(p) and p:IsPlayer() and p:Alive()
        and not (ARK_IsPlayerInvisible and ARK_IsPlayerInvisible(p))
        and not (ARK_HyugaHorsDeVue and ARK_HyugaHorsDeVue(p))
end

--- Une proie : tout joueur visible autre que le lanceur (comme le Calvaire), ni staff hors du monde.
local function Proie(ply, e)
    return e ~= ply and Visible(e) and not e:GetNWBool("ARK_InStaffMode", false)
end

--- La cible : le joueur sous le viseur, sinon le plus dans l'axe (cone, a portee, sans obstacle).
function M.Cible(ply, portee, cone)
    portee = math.max(64, Num(portee, 1500))
    local oeil = ply:EyePos()
    local axe = ply:GetAimVector()
    local tr = util.TraceHull({ start = oeil, endpos = oeil + axe * portee, filter = ply,
        mins = Vector(-12, -12, -12), maxs = Vector(12, 12, 12), mask = MASK_SHOT_HULL })
    if Proie(ply, tr.Entity) then return tr.Entity end
    local mini = math.cos(math.rad(math.Clamp(Num(cone, 14), 0, 90)))
    local meilleur, mDot = nil, mini
    for _, e in ipairs(player.GetAll()) do
        if e ~= ply and Proie(ply, e) then
            local vers = e:WorldSpaceCenter() - oeil
            local dist = vers:Length()
            if dist >= 16 and dist <= portee then
                local dot = axe:Dot(vers / dist)
                if dot > mDot then
                    local vu = util.TraceLine({ start = oeil, endpos = e:EyePos(), filter = { ply, e }, mask = MASK_SHOT_HULL })
                    if not vu.Hit then meilleur, mDot = e, dot end
                end
            end
        end
    end
    return meilleur
end

M.EnCours = M.EnCours or {}     -- [cible] = { lanceur, fin }

local function Nettoyer(cible)
    if not IsValid(cible) then return end
    cible:SetNW2Float("ArkMirage_V0", 0)
    cible:SetNW2Float("ArkMirage_V1", 0)
    cible:SetNW2Float("ArkMirage_Derive", 0)
end

--- Fin sur `cible`. `coupee` : avant son terme (mort, depart, changement de personnage de la cible ou du lanceur) :
--- etourdissement, desorientation et ralentissement tombent, les clients referment tout, rien n'est inflige.
local function Fin(cible, coupee)
    M.EnCours[cible] = nil
    local id = IsValid(cible) and cible:EntIndex() or 0
    timer.Remove("ArkMirage_" .. id)
    timer.Remove("ArkMirageV_" .. id)
    if not coupee or not IsValid(cible) then return end
    Nettoyer(cible)
    if ARK_CC and ARK_CC.Remove then
        ARK_CC.Remove(cible, "stun", JID)
        ARK_CC.Remove(cible, "vertige", JID)
    end
    if ARK_RemoveSlow then pcall(ARK_RemoveSlow, cible, M.COUCHE_RALENTI) end
    local rf = RecipientFilter()
    rf:AddPVS(cible:GetPos())
    rf:AddPlayer(cible)
    net.Start("ArkMirageFin")
    net.WriteEntity(cible)
    net.Send(rf)
end

local function FinDe(ply)
    for cible, e in pairs(M.EnCours) do
        if cible == ply or e.lanceur == ply then Fin(cible, true) end
    end
    if IsValid(ply) and ply:GetNW2Float("ArkMirage_V1", 0) > 0 then Nettoyer(ply) end
end

--- Le reveil : la chaleur, puis la desorientation (vertige, marche de travers, visee qui derive, ralenti).
local function Reveil(ply, cible, cfg, niveau)
    M.EnCours[cible] = nil
    if not IsValid(cible) or not cible:Alive() then return end
    local degats = math.max(0, Num(cfg.chaleur_degats, 250))
    if degats > 0 and IsValid(ply) and CombatDamage and CombatDamage.ApplyJutsu then
        local ok, r = pcall(CombatDamage.ApplyJutsu, CombatDamage, ply, cible, degats, nil, { jutsu_id = JID })
        if not ok then ErrorNoHalt("[Mirage solaire] " .. tostring(r) .. "\n") end
    end
    if not cible:Alive() then return end
    local voulue = math.max(0, Num(cfg.vertige_duree, 4.5))
    if voulue <= 0 or not (ARK_CC and ARK_CC.Add) then return end
    -- la desorientation passe par ARK_CC : immunites, tenacite, nettoyage a la mort viennent avec
    if not ARK_CC.Add(cible, "vertige", JID, voulue, ply) then return end
    local d = voulue
    if ARK_CC.GetRemaining then
        local r = ARK_CC.GetRemaining(cible, "vertige")
        if r and r > 0 then d = r end
    end
    local now = CurTime()
    cible:SetNW2Float("ArkMirage_V0", now)
    cible:SetNW2Float("ArkMirage_V1", now + d)
    cible:SetNW2Float("ArkMirage_Derive", math.Clamp(Num(cfg.vertige_derive_marche, 35), 0, 90))
    local ralenti = math.Clamp(Num(cfg.vertige_ralenti, 0.2), 0, 0.95)
    if ralenti > 0 and ARK_ApplySlow then ARK_ApplySlow(cible, M.COUCHE_RALENTI, 1 - ralenti, d, ply) end
    local rf = RecipientFilter()
    rf:AddPVS(cible:GetPos())
    rf:AddPlayer(cible)
    if IsValid(ply) then rf:AddPlayer(ply) end
    net.Start("ArkMirageVertige")
    net.WriteEntity(cible)
    net.WriteEntity(ply)
    net.WriteFloat(now)
    net.WriteFloat(d)
    net.WriteUInt(math.Clamp(tonumber(niveau) or 1, 1, 5), 3)
    net.Send(rf)
    -- la desorientation reste suivie : mort, depart ou changement de personnage de l'un des deux la coupe (FinDe)
    local suivi = { lanceur = ply, fin = now + d, vertige = true }
    M.EnCours[cible] = suivi
    timer.Create("ArkMirageV_" .. cible:EntIndex(), d, 1, function()
        if M.EnCours[cible] == suivi then M.EnCours[cible] = nil end
        Nettoyer(cible)
    end)
end

--- Lance l'illusion sur `cible` (appelee par le gestionnaire, et par le banc pour les essais).
--- Rend faux si l'etourdissement est refuse : rien ne part alors. `niveau` : celui du lanceur par defaut.
function M.Lancer(ply, cible, niveau)
    niveau = math.Clamp(math.floor(tonumber(niveau) or Niveau(ply)), 1, 5)
    local cfg = Cfg(niveau)
    if not cfg or not IsValid(cible) then return false end
    local voulue = math.Clamp(Num(cfg.mirage_duree, 2.5), 0.5, 20)
    local accepte = ARK_CC and ARK_CC.Add and ARK_CC.Add(cible, "stun", JID, voulue, ply) == true
    if not accepte then return false end
    -- la duree REELLE de l'etourdissement (la tenacite l'a peut-etre raccourci) : celle de l'illusion
    local now = CurTime()
    local finCC = cible._CC and cible._CC.stun and cible._CC.stun[JID]
    local duree = finCC and math.max(0.1, finCC - now) or voulue
    M.EnCours[cible] = { lanceur = ply, fin = now + duree }
    local rf = RecipientFilter()
    rf:AddPVS(cible:GetPos())
    rf:AddPlayer(cible)
    rf:AddPlayer(ply)
    net.Start("ArkMirage")
    net.WriteEntity(cible)
    net.WriteEntity(ply)
    net.WriteFloat(now)
    net.WriteFloat(duree)
    net.WriteUInt(niveau, 3)
    net.Send(rf)
    timer.Create("ArkMirage_" .. cible:EntIndex(), duree, 1, function() Reveil(ply, cible, cfg, niveau) end)
    return true
end

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}
ARK_JUTSU_HANDLER[JID] = function(ply)
    if not IsValid(ply) or not ply:Alive() or not Possede(ply) then return end
    local niveau = Niveau(ply)
    local cfg = Cfg(niveau)
    if not cfg then return end
    if ARK_IsOnCooldown(ply, JID) then return end
    local cible = M.Cible(ply, cfg.range, cfg.cone)
    if not IsValid(cible) then Dire(ply, "Aucune cible dans ton regard") return end
    if M.EnCours[cible] then return end
    -- une perception assez forte n'est pas atteinte (comme tout genjutsu) : rien de facture
    if ARK_IsPerceptionImmune and ARK_IsPerceptionImmune(cible) then return end
    if not ARK_TryConsumeChakra(ply, Num(cfg.chakra_cost, 160)) then return end
    ARK_SetJutsuCooldown(ply, JID, Num(cfg.cooldown, 80))
    if ARK_ANIM and ARK_ANIM.Play and isstring(cfg.geste) then
        local dur = ARK_ANIM:Play(ply, cfg.geste)
        ply.Ark_AnimLocked = CurTime() + math.min(dur or 1, 1.2)
    end
    if isstring(cfg.son_regard) then sound.Play(cfg.son_regard, ply:EyePos(), 80, 100, 0.9) end
    -- etourdissement refuse : chakra et recharge restent pris (comme l'Entrave d'Izuna), rien d'autre ne part
    M.Lancer(ply, cible, niveau)
end

-- mort, depart ou changement de personnage, de la cible comme du lanceur : tout s'arrete
hook.Add("PlayerDeath", "ArkMirage_Mort", function(ply) FinDe(ply) end)
hook.Add("PlayerDisconnected", "ArkMirage_Depart", function(ply) FinDe(ply) end)
hook.Add("ARK_OnCharacterSelected", "ArkMirage_Personnage", function(ply) FinDe(ply) end)


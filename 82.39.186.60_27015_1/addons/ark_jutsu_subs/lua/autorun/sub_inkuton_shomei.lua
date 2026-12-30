-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_inkuton_shomei.lua
--[[
    INKUTON : SHOMEI MASSATSU (sub_inkuton_shomei) — l'Effacement du Nom
    Technique reservee (Tosen Shen). Config, chiffres du panel et sons : SUB_JUTSU_TREE["sub_inkuton_shomei"].

    - Marques : tant que le lanceur POSSEDE la technique, chaque hit de SON COMPTEUR DE HITS (le « 135 HIT » en haut
      a droite : ARK_ComboCounter_OnDamage, hook ARK_ComboCounterHit ; coups, techniques, projectiles, ticks de
      brulure et de zone) inscrit une marque sur la cible : un hit = une marque, rien n'est filtre en plus. Mannequins
      d'entrainement (hors compteur) : chaque degat pris. Chaque marque vit marque_duree s et expire seule ;
      marques_max au plus par (lanceur, cible).
    - Declenchement : la technique (sa touche) efface la cible marquee qu'il vise ; a marques_max, le sceau part
      seul (sans chakra ni recharge, meme en recharge). Toutes les marques de ce lanceur sur la cible sont consommees.
    - Effet : a l'implosion des marques (interne.impact s apres), degats = marques x degats_par_marque, puis ralenti
      de ralenti_par_marque par marque (plafond ralenti_max) pendant ralenti_duree s. Le nom n'est jamais modifie :
      le pinceau qui le raye, les piques et les mains d'encre sont des dessins du client (subjutsu/cl_inkuton_shomei.lua).
]]
ARK_INKUTON_SHOMEI = ARK_INKUTON_SHOMEI or {}
local S = ARK_INKUTON_SHOMEI
local JID = "sub_inkuton_shomei"
S.JID = JID
S.MODELE = "models/slayn/arkaia/arkaia_inkuton_pinceau/arkaia_inkuton_pinceau.mdl"
S.COUCHE_RALENTI = "inkuton_shomei"

--- Config du niveau (panel d'equilibrage applique), avec les valeurs internes (choregraphie, sons).
function S.Config(level)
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

if CLIENT then
    include("subjutsu/cl_inkuton_shomei.lua")
    -- le pinceau n'est dessine que par le client : precharge chez lui (pas de saccade au premier effacement)
    hook.Add("InitPostEntity", "ArkShomei_PrecacheCl", function() util.PrecacheModel(S.MODELE) end)
    return
end
AddCSLuaFile()
AddCSLuaFile("subjutsu/cl_inkuton_shomei.lua")

util.AddNetworkString("ArkShomei_Corps")       -- marques visibles sur le corps de la cible (PVS)
util.AddNetworkString("ArkShomei_Compte")      -- marques du lanceur sur une cible (lanceur seul)
util.AddNetworkString("ArkShomei_Effacement")  -- le sceau se declenche (PVS de la cible + lanceur)

hook.Add("InitPostEntity", "ArkShomei_Precache", function()
    local entry = SUB_JUTSU_TREE and SUB_JUTSU_TREE[JID]
    for k, v in pairs(entry and entry.interne or {}) do
        if isstring(v) and string.sub(k, 1, 4) == "son_" then util.PrecacheSound(v) end
    end
end)

local function Num(v, d) return tonumber(v) or d end

-- config lue au plus une fois par seconde (un coup porte ne recopie pas la table a chaque fois)
local cfgCache, cfgT = nil, 0
local function Cfg()
    local now = CurTime()
    if not cfgCache or now >= cfgT then
        cfgCache = S.Config(1) or cfgCache
        cfgT = now + 1
    end
    return cfgCache
end
S.Cfg = Cfg

--- Le lanceur possede la technique (jamais par une copie du Sharingan : elle n'apporte pas de marques).
local function Possede(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local eq = ARK_EQUILIBREUR_NIVEAU and ARK_EQUILIBREUR_NIVEAU(ply, JID)
    if eq then return eq >= 1 end
    local d = ply.Ark_CharacterData
    local subs = d and d.ark_sub_jutsu
    return subs ~= nil and (tonumber(subs[JID]) or 0) >= 1
end
S.Possede = Possede

local function CibleValide(e)
    if not IsValid(e) then return false end
    if e:IsPlayer() then return e:Alive() end
    return e.ArkMannequinCible == true
end

-- S.Marques[cible][lanceur] = { echeances (croissantes) } ; S.Dernier[cible][lanceur] = derniere marque
S.Marques = S.Marques or {}
S.Dernier = S.Dernier or {}

local function Total(cible)
    local t, n = S.Marques[cible], 0
    if t then for _, l in pairs(t) do n = n + #l end end
    return n
end

-- mode : 0 = une marque de plus, 1 = des marques ont expire, 2 = marques effacees (le client les fait eclater
-- au coup de pinceau), 3 = marques retirees (mort, depart)
-- Une marque de plus : aux joueurs qui voient la cible (PVS). Les marques qui PARTENT : a tout le monde, sinon
-- celui qui ne voyait pas la cible a cet instant les gardait affichees (retour du joueur, 25/11). Rare et leger.
local function EnvoyerCorps(cible, mode)
    if not IsValid(cible) then return end
    net.Start("ArkShomei_Corps")
    net.WriteEntity(cible)
    net.WriteUInt(math.min(Total(cible), 127), 7)
    net.WriteUInt(mode, 2)
    if mode == 0 then net.SendPVS(cible:GetPos()) else net.Broadcast() end
end

local function EnvoyerCompte(lanceur, cible, n)
    if not IsValid(lanceur) or not lanceur:IsPlayer() or not IsValid(cible) then return end
    net.Start("ArkShomei_Compte")
    net.WriteEntity(cible)
    net.WriteUInt(math.min(n, 127), 7)
    net.Send(lanceur)
end

local Purger

--- Retire toutes les marques posees sur `cible` (mort, disparition).
function S.Vider(cible)
    local t = S.Marques[cible]
    if not t then return end
    S.Marques[cible] = nil
    S.Dernier[cible] = nil
    for lanceur in pairs(t) do EnvoyerCompte(lanceur, cible, 0) end
    EnvoyerCorps(cible, 3)
end

--- Retire toutes les marques d'un lanceur (depart du serveur, changement de personnage) ; son compteur s'eteint.
function S.OublierLanceur(lanceur)
    for cible, t in pairs(S.Marques) do
        if t[lanceur] then
            t[lanceur] = nil
            if S.Dernier[cible] then S.Dernier[cible][lanceur] = nil end
            if not next(t) then S.Marques[cible] = nil S.Dernier[cible] = nil end
            EnvoyerCompte(lanceur, cible, 0)
            EnvoyerCorps(cible, 1)
        end
    end
end

function S.Declencher(lanceur, cible, auto)
    local t = S.Marques[cible]
    local l = t and t[lanceur]
    local n = l and #l or 0
    if n < 1 or not CibleValide(cible) or not IsValid(lanceur) then return false end
    -- lanceur mort : le sceau ne part plus (ni a sa touche, ni seul a marques_max)
    if lanceur:IsPlayer() and not lanceur:Alive() then return false end
    local cfg = Cfg()
    if not cfg then return false end
    -- le sceau consomme toutes les marques de CE lanceur sur la cible
    t[lanceur] = nil
    if S.Dernier[cible] then S.Dernier[cible][lanceur] = nil end
    if not next(t) then S.Marques[cible] = nil S.Dernier[cible] = nil end
    EnvoyerCompte(lanceur, cible, 0)

    local delai = math.max(0.2, Num(cfg.impact, 1.55))
    local rf = RecipientFilter()
    rf:AddPVS(cible:GetPos())
    if lanceur:IsPlayer() then rf:AddPlayer(lanceur) end
    net.Start("ArkShomei_Effacement")
    net.WriteEntity(cible)
    net.WriteEntity(lanceur)
    net.WriteUInt(math.min(n, 127), 7)
    net.WriteFloat(CurTime())
    net.WriteFloat(delai)
    net.WriteFloat(math.max(0, Num(cfg.ralenti_duree, 5)))
    net.WriteBool(auto == true)
    net.Send(rf)
    EnvoyerCorps(cible, 2)

    local degats = n * math.max(0, Num(cfg.degats_par_marque, 30))
    local ralenti = math.Clamp(n * math.max(0, Num(cfg.ralenti_par_marque, 0.02)), 0, math.Clamp(Num(cfg.ralenti_max, 0.7), 0, 0.95))
    local duree = math.max(0, Num(cfg.ralenti_duree, 5))
    timer.Create("ArkShomei_Impact_" .. cible:EntIndex() .. "_" .. lanceur:EntIndex(), delai, 1, function()
        if not IsValid(lanceur) or not CibleValide(cible) then return end
        local inflige = 0
        if degats > 0 and CombatDamage and CombatDamage.ApplyJutsu then
            -- les degats de l'effacement ne posent pas de nouvelle marque
            S.EnEffacement = true
            local ok, r = pcall(CombatDamage.ApplyJutsu, CombatDamage, lanceur, cible, degats, nil, { jutsu_id = JID })
            S.EnEffacement = false
            if ok then inflige = tonumber(r) or 0 else ErrorNoHalt("[Shomei] " .. tostring(r) .. "\n") end
        end
        -- ralenti seulement si le coup a porte (zone sure, invulnerabilite : rien du tout)
        if inflige > 0 and ralenti > 0 and duree > 0 and ARK_ApplySlow and CibleValide(cible) then
            ARK_ApplySlow(cible, S.COUCHE_RALENTI, 1 - ralenti, duree, lanceur)
        end
    end)
    return true
end

--- plancher : ecart minimal (s) avec la marque precedente de ce lanceur sur cette cible (0 = chaque hit compte)
local function AjouterMarque(cible, lanceur, plancher)
    local cfg = Cfg()
    if not cfg then return end
    local now = CurTime()
    local d = S.Dernier[cible]
    if plancher and plancher > 0 and d and d[lanceur] and now - d[lanceur] < plancher then return end
    local t = S.Marques[cible]
    if not t then t = {} S.Marques[cible] = t end
    local l = t[lanceur]
    if not l then l = {} t[lanceur] = l end
    local max = math.Clamp(math.floor(Num(cfg.marques_max, 50)), 1, 127)
    if #l >= max then return end
    l[#l + 1] = now + math.max(1, Num(cfg.marque_duree, 30))
    if not d then d = {} S.Dernier[cible] = d end
    d[lanceur] = now
    EnvoyerCompte(lanceur, cible, #l)
    EnvoyerCorps(cible, 0)
    if not timer.Exists("ArkShomei_Purge") then timer.Create("ArkShomei_Purge", 0.25, 0, Purger) end
    if #l >= max then S.Declencher(lanceur, cible, true) end
end
S.AjouterMarque = AjouterMarque

-- chaque marque expire seule ; le minuteur s'arrete quand plus personne n'est marque
Purger = function()
    local now = CurTime()
    for cible, t in pairs(S.Marques) do
        if not CibleValide(cible) then
            S.Vider(cible)
        else
            local change = false
            for lanceur, l in pairs(t) do
                local k = 0
                while l[k + 1] and l[k + 1] <= now do k = k + 1 end
                if k > 0 then
                    for _ = 1, k do table.remove(l, 1) end
                    change = true
                    EnvoyerCompte(lanceur, cible, #l)
                    if #l == 0 then t[lanceur] = nil end
                end
            end
            if not next(t) then S.Marques[cible] = nil S.Dernier[cible] = nil end
            if change then EnvoyerCorps(cible, 1) end
        end
    end
    if not next(S.Marques) then timer.Remove("ArkShomei_Purge") end
end

-- un hit du compteur de hits du lanceur (le meme que son HUD compte : coups, ticks compris) ; un lanceur mort ne
-- marque plus (sa brulure qui tique encore ne doit pas remplir les marques ni declencher le sceau) ; les degats de
-- l'effacement lui-meme ne marquent pas
hook.Add("ARK_ComboCounterHit", "ArkShomei_Marque", function(attacker, victim, damage)
    if S.EnEffacement or not damage or damage <= 0 then return end
    if not IsValid(attacker) or attacker == victim or not Possede(attacker) or not attacker:Alive() then return end
    if not CibleValide(victim) then return end
    AjouterMarque(victim, attacker, 0)
end)

-- un coup ou un tick sur un mannequin d'entrainement (hors compteur de hits) ; plancher 0,05 s : un meme coup peut
-- arriver en plusieurs morceaux par ce crochet
hook.Add("PostEntityTakeDamage", "ArkShomei_MarqueMannequin", function(ent, dmg, pris)
    if not pris or ent.ArkMannequinCible ~= true or S.EnEffacement then return end
    local a = dmg:GetAttacker()
    if not IsValid(a) or a == ent or not Possede(a) or not a:Alive() then return end
    if dmg:GetDamage() <= 0 then return end
    AjouterMarque(ent, a, 0.05)
end)

local function Visible(p)
    if p:IsPlayer() then
        return p:Alive() and not (ARK_IsPlayerInvisible and ARK_IsPlayerInvisible(p))
            and not (ARK_HyugaHorsDeVue and ARK_HyugaHorsDeVue(p))
    end
    return p.ArkMannequinCible == true
end

--- La cible marquee que vise le lanceur : celle sous le viseur, sinon la plus dans l'axe (cone, a portee, sans
--- obstacle) ; un joueur passe avant un mannequin.
function S.CibleMarquee(ply, portee, cone)
    portee = math.max(64, Num(portee, 2500))
    local oeil = ply:EyePos()
    local axe = ply:GetAimVector()
    local vise = ply:GetEyeTrace().Entity
    local function marquee(e) local t = S.Marques[e] return t ~= nil and t[ply] ~= nil and #t[ply] > 0 end
    if IsValid(vise) and vise ~= ply and marquee(vise) and Visible(vise)
        and vise:WorldSpaceCenter():Distance(oeil) <= portee * 1.05 then
        return vise
    end
    local mini = math.cos(math.rad(math.Clamp(Num(cone, 25), 2, 80)))
    local meilleur, mRang, mDot = nil, 9, mini
    for e in pairs(S.Marques) do
        if IsValid(e) and e ~= ply and marquee(e) and Visible(e) then
            local vers = e:WorldSpaceCenter() - oeil
            local dist = vers:Length()
            if dist >= 16 and dist <= portee then
                local dot = axe:Dot(vers / dist)
                local rang = e:IsPlayer() and 0 or 1
                if dot >= mini and (rang < mRang or (rang == mRang and dot > mDot)) then
                    local vu = util.TraceLine({ start = oeil, endpos = e:WorldSpaceCenter(), filter = { ply, e }, mask = MASK_SHOT_HULL })
                    if not vu.Hit then meilleur, mRang, mDot = e, rang, dot end
                end
            end
        end
    end
    return meilleur
end

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}
ARK_JUTSU_HANDLER[JID] = function(ply)
    if not IsValid(ply) or not ply:Alive() or not Possede(ply) then return end
    local cfg = Cfg()
    if not cfg then return end
    if ARK_IsOnCooldown(ply, JID) then return end
    -- rien a effacer : ni chakra ni recharge
    local cible = S.CibleMarquee(ply, cfg.range, cfg.cone)
    if not IsValid(cible) then return end
    if not ARK_TryConsumeChakra(ply, Num(cfg.chakra_cost, 120)) then return end
    ARK_SetJutsuCooldown(ply, JID, Num(cfg.cooldown, 90))
    -- le geste : il signe le sceau puis leve le bras vers le ciel, d'ou descend le pinceau
    if ARK_ANIM and ARK_ANIM.Play then
        local dur = ARK_ANIM:Play(ply, "ark_scorpion_invocation")
        ply.Ark_AnimLocked = CurTime() + (dur or 1)
    end
    S.Declencher(ply, cible, false)
end

hook.Add("PlayerDeath", "ArkShomei_Mort", function(ply) S.Vider(ply) end)
hook.Add("PlayerDisconnected", "ArkShomei_Depart", function(ply)
    S.Vider(ply)
    S.OublierLanceur(ply)
end)
-- changement de personnage : les marques posees sur lui et par lui etaient celles de l'ancien, effacees
-- (ecouteur de notification : ne renvoie rien)
hook.Add("ARK_OnCharacterSelected", "ArkShomei_Perso", function(ply)
    S.Vider(ply)
    S.OublierLanceur(ply)
end)
hook.Add("EntityRemoved", "ArkShomei_Retrait", function(e)
    if S.Marques[e] then S.Marques[e] = nil S.Dernier[e] = nil end
end)


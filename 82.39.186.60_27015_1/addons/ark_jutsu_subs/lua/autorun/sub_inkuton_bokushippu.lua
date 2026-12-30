-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_inkuton_bokushippu.lua
--[[
    INKUTON : BOKUSHIPPU (sub_inkuton_bokushippu) — le Vent d'Encre
    Technique reservee (Shinryu Chinoike), donnee par le staff. Config et chiffres du panel :
    SUB_JUTSU_TREE["sub_inkuton_bokushippu"] ; rendu : subjutsu/cl_inkuton_bokushippu.lua.

    - Lancement comme la Ruee Eclair (combattant_ruee) : la cible ennemie sous le viseur (4 m de tolerance), sinon
      la plus dans l'axe, a vue et a portee ; arrivee sure derriere elle. Sans cible, rien n'est consomme.
    - Le lanceur se couvre d'encre (elan, interne.elan s), fond sur la cible et, arrive derriere elle : l'encre
      l'enferme AUSSITOT (etourdie stun s, des l'arrivee : 02/12/2026), puis il la frappe d'UN seul coup de pinceau
      (geste « pinceau et parchemin », interne.geste_coup) : interne.coup s apres l'arrivee, degats (jutsu_id) a la
      cible SEULEMENT.
    - zone_delai s apres l'arrivee, l'encre se repand d'elle-meme depuis la cible (pas de geste du lanceur) : une zone
      de zone_rayon u, FIXE la ou se tenait la cible, pendant zone_duree s ; la cible est relachee peu apres (stun).
      Coup rate : la zone part du point d'arrivee. Chaque ennemi qui s'y trouve ou y entre est reduit au silence
      silence s (une fois par ennemi et par lancer) ; tant qu'il y reste, l'encre lui couvre l'ecran (ARK_CC
      « blind », rearme), et le voile tient encore aveugle_apres s apres sa sortie. Aucun degat de zone. Le lanceur
      et ses allies ne sont pas touches.
    - Allies : regles du jeu (escouade partout ; meme village, sauf sur un terrain d'entrainement).
]]
ARK_INKUTON_BOKU = ARK_INKUTON_BOKU or {}
local B = ARK_INKUTON_BOKU
local JID = "sub_inkuton_bokushippu"
B.JID = JID
B.SOURCE = "inkuton_bokushippu"     -- source des controles (ARK_CC)

--- Config du niveau (panel d'equilibrage applique), avec les valeurs internes.
--- 08/12 : le niveau du lanceur est lu (avant, toujours le niveau 1 : les niveaux 2 a 5 du panel restaient morts).
function B.Config(level)
    level = math.Clamp(math.floor(tonumber(level) or 1), 1, 5)
    local entry = SUB_JUTSU_TREE and SUB_JUTSU_TREE[JID]
    if entry and entry.levels and not entry.levels[level] then level = 1 end
    local base = entry and entry.levels and entry.levels[level]
    if not base then return end
    if SERVER and ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsuConfig then
        base = ARK_SUBJUTSU_SV.GetJutsuConfig(JID, level) or base
        local copie = ARK_SUBJUTSU_SV.Config and ARK_SUBJUTSU_SV.Config[JID]
        if copie and copie.interne then entry = copie end
    elseif ARK_EQ and ARK_EQ.ApplyToConfig then
        base = ARK_EQ.ApplyToConfig(base, JID, level)
    end
    local cfg = {}
    for k, v in pairs(base) do cfg[k] = v end
    for k, v in pairs(entry.interne or {}) do if cfg[k] == nil then cfg[k] = v end end
    return cfg
end

if CLIENT then
    include("subjutsu/cl_inkuton_bokushippu.lua")
    return
end
AddCSLuaFile()
AddCSLuaFile("subjutsu/cl_inkuton_bokushippu.lua")

util.AddNetworkString("ArkBoku_Elan")      -- il se couvre d'encre (lanceur, cible, depart, arrivee)
util.AddNetworkString("ArkBoku_Impact")    -- il arrive derriere la cible et leve le pinceau (trainee, delai du coup)
util.AddNetworkString("ArkBoku_Prison")    -- le coup de pinceau porte : la cible est enfermee dans l'encre (ou NULL)
util.AddNetworkString("ArkBoku_Zone")      -- l'encre se repand depuis la cible (centre, rayon, duree, source)

hook.Add("InitPostEntity", "ArkBoku_Precache", function()
    local entry = SUB_JUTSU_TREE and SUB_JUTSU_TREE[JID]
    for k, v in pairs(entry and entry.interne or {}) do
        if isstring(v) and string.sub(k, 1, 4) == "son_" then util.PrecacheSound(v) end
    end
end)

local function Num(v, d) return tonumber(v) or d end

local function Possede(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local eq = ARK_EQUILIBREUR_NIVEAU and ARK_EQUILIBREUR_NIVEAU(ply, JID)
    if eq then return eq >= 1 end
    local d = ply.Ark_CharacterData
    local subs = d and d.ark_sub_jutsu
    return subs ~= nil and (tonumber(subs[JID]) or 0) >= 1
end
B.Possede = Possede

-- ── allies (regles du jeu, comme ark_aburame/sv_commun.lua) ─────────────────────────────────────────────
local function EnTerrain(p)
    return ARK_IsInTrainingZone ~= nil and ARK_IsInTrainingZone(p:GetPos()) == true
end
local function MemeEscouade(a, b)
    local find = _G.ARK_FindPlayerSquad
    if not find then return false end
    local sa = find(a)
    return sa ~= nil and sa == find(b)
end
local function MemeVillage(a, b)
    local fa = a:GetNWString("CharacterFaction", "")
    return fa ~= "" and fa == b:GetNWString("CharacterFaction", "")
end
--- `e` est-il un allie de `ply` (soi compris) ?
function B.Allie(ply, e)
    if not IsValid(e) then return false end
    if e == ply then return true end
    -- 19/12 : escouade de qui decide, lien de telepathie et interdits, comme le tir ami (ARK_AlliesProteges)
    if ARK_AlliesProteges and ARK_AlliesProteges(ply, e) then return true end
    if not e:IsPlayer() then return false end
    -- l'escouade ne se relit ici que sans ARK_AlliesProteges : elle y est deja, avec celle de qui decide (possession)
    if not ARK_AlliesProteges and MemeEscouade(ply, e) then return true end
    if EnTerrain(ply) or EnTerrain(e) then return false end
    return MemeVillage(ply, e)
end

local function Cache(p)
    return p:IsPlayer() and ARK_IsPlayerInvisible ~= nil and ARK_IsPlayerInvisible(p)
end
local function Vivant(e)
    if e:IsPlayer() then return e:Alive() end
    return e.ArkMannequinCible == true
end

-- ── visee et arrivee : celles de la Ruee Eclair (ark_classes/jutsus/sv_combattant_ruee.lua) ───────────
local METRE = ARK_CC_METER_UNITS or 39.37
local TOLERANCE = 4.0 * METRE
local AXE_MIN = 0.35

local function Cible(ply, portee)
    local oeil = ply:EyePos()
    local axe = ply:GetAimVector()
    local tr = util.TraceLine({ start = oeil, endpos = oeil + axe * portee, filter = ply })
    local vise = tr.HitPos
    local best, bestD = nil, math.huge
    local repli, repliS = nil, -1
    local p2 = portee * portee
    for _, e in ipairs(ARK_CiblesCombat and ARK_CiblesCombat() or player.GetAll()) do
        if IsValid(e) and e ~= ply and Vivant(e) and not Cache(e) and not B.Allie(ply, e) then
            local vers = e:GetPos() - ply:GetPos()
            local d2 = vers:LengthSqr()
            if d2 <= p2 then
                local c = e:WorldSpaceCenter()
                local los = util.TraceLine({ start = oeil, endpos = c, filter = ply, mask = MASK_SOLID })
                if not (los.Hit and los.Entity ~= e and los.HitPos:Distance(c) > 48) then
                    local dc = c:DistToSqr(vise)
                    if dc < TOLERANCE * TOLERANCE and dc < bestD then
                        best, bestD = e, dc
                    else
                        local dot = vers:GetNormalized():Dot(axe)
                        if dot >= AXE_MIN then
                            local s = dot - (math.sqrt(d2) / portee) * 0.25
                            if s > repliS then repli, repliS = e, s end
                        end
                    end
                end
            end
        end
    end
    return best or repli
end

local function Arrivee(ply, cible)
    local arriere = cible:GetForward()
    arriere.z = 0
    if arriere:LengthSqr() <= 0.0001 then arriere = cible:GetPos() - ply:GetPos() arriere.z = 0 end
    arriere:Normalize()
    if arriere:LengthSqr() <= 0.0001 then arriere = Vector(1, 0, 0) end
    -- la ruee TRAVERSE la cible : on arrive de l'autre cote, dans le prolongement de la course
    local course = cible:GetPos() - ply:GetPos()
    course.z = 0
    if course:LengthSqr() > 1 then course:Normalize() arriere = -course end
    local droite = arriere:Cross(Vector(0, 0, 1))
    droite:Normalize()
    local base = cible:GetPos()
    local essais = { base - arriere * 70, base - arriere * 95, base - arriere * 70 + droite * 35,
                     base - arriere * 70 - droite * 35, base - arriere * 120 }
    local mins, maxs = Vector(-16, -16, 0), Vector(16, 16, 72)
    for _, c in ipairs(essais) do
        -- meme cote du mur que la cible, un sol praticable, la place d'y tenir
        local mur = util.TraceLine({ start = cible:WorldSpaceCenter(), endpos = c + Vector(0, 0, 36), filter = { ply, cible },
            mask = MASK_SOLID_BRUSHONLY })
        if not mur.Hit then
            local bas = util.TraceHull({ start = c + Vector(0, 0, 96), endpos = c - Vector(0, 0, 256), mins = mins, maxs = maxs,
                filter = { ply, cible }, mask = MASK_PLAYERSOLID })
            if bas.Hit and not bas.StartSolid and not bas.AllSolid and bas.HitNormal.z >= 0.5 then
                return bas.HitPos + Vector(0, 0, 2)
            end
        end
    end
end

-- ── la zone d'encre ────────────────────────────────────────────────────────────────────────────────────
B.Zones = B.Zones or {}

local function Destinataires(pos, ply)
    local rf = RecipientFilter()
    rf:AddPVS(pos)
    if IsValid(ply) then rf:AddPlayer(ply) end
    return rf
end

--- l'encre se repand d'elle-meme depuis `source` (la cible enfermee ; NULL = coup rate) : aucun geste du lanceur
local function Liberer(ply, centre, cfg, source, niveau)
    local z = { lanceur = ply, centre = centre, rayon = math.Clamp(Num(cfg.zone_rayon, 525), 64, 2000),
                fin = CurTime() + math.max(0.5, Num(cfg.zone_duree, 8)), silence = math.max(0, Num(cfg.silence, 3)),
                apres = math.max(0, Num(cfg.aveugle_apres, 1)), muets = {}, prochain = 0,
                niveau = math.Clamp(tonumber(niveau) or 1, 1, 5) }
    B.Zones[#B.Zones + 1] = z
    net.Start("ArkBoku_Zone")
    net.WriteEntity(ply)
    net.WriteVector(centre)
    net.WriteUInt(math.floor(z.rayon), 11)
    net.WriteFloat(z.fin - CurTime())
    net.WriteEntity(IsValid(source) and source or NULL)
    net.Send(Destinataires(centre, ply))
end

local function Sol(pos)
    local tr = util.TraceLine({ start = pos + Vector(0, 0, 20), endpos = pos - Vector(0, 0, 300), mask = MASK_SOLID_BRUSHONLY })
    return tr.Hit and tr.HitPos or pos
end

hook.Add("Think", "ArkBoku_Zones", function()
    if not B.Zones[1] then return end
    local now = CurTime()
    for i = #B.Zones, 1, -1 do
        local z = B.Zones[i]
        -- 19/12 : lanceur parti, sa zone s'eteint (sans lui, plus personne n'y est reconnu comme allie)
        if now >= z.fin or not IsValid(z.lanceur) then
            table.remove(B.Zones, i)
        elseif now >= z.prochain then
            z.prochain = now + 0.2
            local L = z.lanceur
            for _, e in ipairs(ARK_CiblesCombat and ARK_CiblesCombat() or player.GetAll()) do
                -- 19/12 : la distance d'abord, l'allie ensuite (avant : B.Allie sur tous les joueurs, 5 fois par seconde)
                if IsValid(e) and e ~= L and Vivant(e) then
                    local d = e:GetPos() - z.centre
                    if math.abs(d.z) < 220 and d:Length2DSqr() <= z.rayon * z.rayon and not (IsValid(L) and B.Allie(L, e))
                        and ARK_CC and ARK_CC.Add then
                        -- silence : une seule fois par ennemi et par lancer
                        if z.silence > 0 and not z.muets[e] then
                            z.muets[e] = true
                            ARK_CC.Add(e, "silence", B.SOURCE, z.silence, L)
                        end
                        -- l'encre sur l'ecran : rearmee tant qu'il y reste, puis aveugle_apres s apres sa sortie
                        if e:IsPlayer() and ARK_CC.Add(e, "blind", B.SOURCE, z.apres + 0.25, L) then
                            -- niveau du lanceur : le voile du client lit l'opacite de CE niveau
                            if e:GetNWInt("ArkBoku_VoileNiv", 1) ~= z.niveau then e:SetNWInt("ArkBoku_VoileNiv", z.niveau) end
                            e:SetNWFloat("ArkBoku_Voile", now + z.apres + 0.2)
                        end
                    end
                end
            end
        end
    end
end)

-- ── lancement ──────────────────────────────────────────────────────────────────────────────────────────
function B.Lancer(ply)
    if not IsValid(ply) or not ply:Alive() or not Possede(ply) then return end
    local niveau = math.Clamp(math.floor(tonumber(ARK_GetSubJutsuLevel and ARK_GetSubJutsuLevel(ply, JID)) or 1), 1, 5)
    local cfg = B.Config(niveau)
    if not cfg then return end
    if ARK_IsOnCooldown(ply, JID) then return end
    local cible = Cible(ply, math.max(64, Num(cfg.portee, 750)))
    if not IsValid(cible) then return end
    local arrivee = Arrivee(ply, cible)
    if not arrivee then return end
    if not ARK_TryConsumeChakra(ply, Num(cfg.chakra_cost, 350)) then return end
    ARK_SetJutsuCooldown(ply, JID, Num(cfg.cooldown, 45))

    local elan = math.Clamp(Num(cfg.elan, 0.3), 0.1, 1)
    local depart = ply:GetPos()
    if ARK_ANIM and ARK_ANIM.Play then ARK_ANIM:Play(ply, cfg.geste_elan or "ark_melee_rush_start") end
    ply.Ark_AnimLocked = CurTime() + elan + 0.3
    net.Start("ArkBoku_Elan")
    net.WriteEntity(ply)
    net.WriteEntity(cible)
    net.WriteVector(depart)
    net.WriteVector(arrivee)
    net.WriteFloat(elan)
    local rf = Destinataires(depart, ply)
    rf:AddPVS(arrivee)
    net.Send(rf)

    timer.Simple(elan, function()
        if not IsValid(ply) or not ply:Alive() then return end
        -- 19/12 : etourdi, K.O. ou immobilise pendant l'elan, il reste sur place (comme le coup au sol du taijutsu)
        if ply:GetNWBool("IsStunned", false) or ply:GetNWBool("Ark_KO", false)
            or (ARK_CC and ARK_CC.Assomme and ARK_CC.Assomme(ply))
            or (ARK_HakkeTient and ARK_HakkeTient(ply))
            or (ARK_CC and ARK_CC.IsBlocked and ARK_CC.IsBlocked(ply, "move")) then return end
        local d0 = ply:GetPos()
        ply:SetPos(arrivee)
        ply:SetLocalVelocity(vector_origin)
        if IsValid(cible) then ply:SetEyeAngles((cible:WorldSpaceCenter() - (arrivee + Vector(0, 0, 60))):Angle()) end
        -- UN seul coup de pinceau (plus de rafale de coups dans le vide)
        local geste = 0.8
        if ARK_ANIM and ARK_ANIM.Play then
            geste = tonumber(ARK_ANIM:Play(ply, cfg.geste_coup or "arkaia_m_attack_ssp_brushscroll_cmb_04", false,
                Num(cfg.geste_coup_vitesse, 1), Num(cfg.geste_coup_debut, 0))) or geste
        end
        ply.Ark_AnimLocked = CurTime() + geste
        local coup = math.Clamp(Num(cfg.coup, 0.55), 0, 1.5)
        net.Start("ArkBoku_Impact")
        net.WriteEntity(ply)
        net.WriteEntity(IsValid(cible) and cible or NULL)
        net.WriteVector(d0)
        net.WriteVector(arrivee)
        net.WriteFloat(coup)
        net.WriteFloat(geste)
        local rf2 = Destinataires(arrivee, ply)
        rf2:AddPVS(d0)
        net.Send(rf2)

        -- L'ENCRE L'ENFERME DES L'ARRIVEE (retour de xwq, 02/12/2026). En v3, l'etourdissement attendait la fin du coup
        -- de pinceau (`coup`, 0,55 s) : la cible avait le temps d'etourdir Shinryu ou de double-sauter, et le sort ne
        -- servait plus a rien. Il tombe maintenant au moment ou il arrive derriere elle, comme avant le geste ; le coup
        -- de pinceau porte ensuite les degats sur une cible deja tenue.
        local touche = IsValid(cible) and Vivant(cible) and not Cache(cible)
        local stun = math.max(0, Num(cfg.stun, 3))
        if touche and stun > 0 then
            -- (Ark_Stun a son propre etat, IsStunned / Ark_StunEnd, hors ARK_CC ; le lanceur sert a ses gardes)
            if cible:IsPlayer() and cible.Ark_Stun then cible:Ark_Stun(stun, ply)
            elseif ARK_CC and ARK_CC.Add then ARK_CC.Add(cible, "stun", B.SOURCE, stun, ply) end
        end
        net.Start("ArkBoku_Prison")
        net.WriteEntity(ply)
        net.WriteEntity(touche and cible or NULL)
        net.WriteFloat(touche and stun or 0)
        net.Send(Destinataires(IsValid(cible) and cible:GetPos() or arrivee, ply))

        timer.Simple(coup, function()
            -- le coup de pinceau porte : degats a la seule cible de la ruee (le lanceur doit etre encore la)
            if not IsValid(ply) or not ply:Alive() then return end
            -- 19/12 : lanceur etourdi, K.O. ou pris dans les Poings du Hakke entre-temps : le coup ne part pas
            if (ARK_CC and ARK_CC.LanceurTenu and ARK_CC.LanceurTenu(ply)) then return end
            if touche and IsValid(cible) and Vivant(cible) and CombatDamage and CombatDamage.ApplyJutsu then
                local ok, err = pcall(CombatDamage.ApplyJutsu, CombatDamage, ply, cible, math.max(0, Num(cfg.degats, 550)), nil,
                    { jutsu_id = JID })
                if not ok then ErrorNoHalt("[Bokushippu] " .. tostring(err) .. "\n") end
            end
        end)

        -- zone_delai s apres l'arrivee (avant la fin de l'etourdissement), l'encre se repand depuis la cible (ou depuis
        -- l'arrivee si elle a echappe a la ruee)
        local repli = Sol(touche and cible:GetPos() or arrivee)
        timer.Simple(math.max(0, Num(cfg.zone_delai, 2.5)), function()
            -- son encre : lanceur mort ou parti entre-temps, rien ne part
            if not IsValid(ply) or not ply:Alive() then return end
            local source = (touche and IsValid(cible)) and cible or NULL
            Liberer(ply, IsValid(source) and Sol(source:GetPos()) or repli, cfg, source, niveau)
        end)
    end)
end

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}
ARK_JUTSU_HANDLER[JID] = function(ply) B.Lancer(ply) end


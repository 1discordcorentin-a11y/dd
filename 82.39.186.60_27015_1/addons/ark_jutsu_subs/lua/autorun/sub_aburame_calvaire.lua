-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_aburame_calvaire.lua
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

--[[ HIJUTSU ABURAME : LE CALVAIRE DES KIKAICHU (sub-jutsu du clan Aburame, genjutsu)
L'Aburame plonge sa cible dans une illusion de quelques secondes : sous un ciel rouge sang, elle se voit attachee a
une croix, des essaims partout, et des copies du lanceur faites d'insectes l'y clouent de leurs lances (Tsukuyomi
d'Itachi sur Kakashi, en insectes : demande de Slayn du 24/11/2026). Seule la victime voit l'illusion ; les autres la
voient figee, un essaim autour de la tete. A la sortie : degats et ralentissement (le corps croit avoir ete transperce).
Logique : ce fichier ; rendu : subjutsu/cl_aburame_calvaire.lua. Nombres : SUB_JUTSU_TREE (panel), cles cone et illusion_*.
]]
ARK_ABURAME_CALVAIRE = ARK_ABURAME_CALVAIRE or {}
local C = ARK_ABURAME_CALVAIRE
local JID = "sub_aburame_calvaire"
C.JID = JID
C.COUCHE_RALENTI = "aburame_calvaire"

--- Config du niveau (panel d'equilibrage applique), avec les valeurs internes (choregraphie, sons).
--- La fiche n'ecrit que le niveau 1 ; ARK_EQ.CompleterNiveaux en ajoute jusqu'a cinq, et le panel regle chacun
--- (`sub_aburame_calvaire_<cle>_lv<N>`). Un niveau absent retombe sur le plus haut niveau ecrit en dessous.
function C.Config(level)
    local entry = SUB_JUTSU_TREE and SUB_JUTSU_TREE[JID]
    local levels = entry and entry.levels
    if not levels then return end
    level = math.max(1, math.floor(tonumber(level) or 1))
    while level > 1 and not levels[level] do level = level - 1 end
    local base = levels[level]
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
    include("subjutsu/cl_aburame_calvaire.lua")
    return
end
AddCSLuaFile()
AddCSLuaFile("subjutsu/cl_aburame_calvaire.lua")

util.AddNetworkString("ArkCalvaire")   -- l'illusion commence : victime + PVS (essaim autour de la tete) + lanceur
util.AddNetworkString("ArkCalvaireFin")   -- l'illusion ou le reveil est coupe avant son terme : victime + PVS
util.AddNetworkString("ArkCalvaireReveil")   -- le reveil etourdi commence (duree reelle) : victime + PVS

hook.Add("InitPostEntity", "ArkCalvaire_Precache", function()
    local entry = SUB_JUTSU_TREE and SUB_JUTSU_TREE[JID]
    for k, v in pairs(entry and entry.interne or {}) do
        if isstring(v) and string.sub(k, 1, 4) == "son_" then util.PrecacheSound(v) end
    end
end)

local function Num(v, d) return tonumber(v) or d end

--- Niveau du lanceur dans la technique : kit de l'equilibreur, copie du Sharingan, sinon sub-jutsu appris (1 sans
--- lanceur : banc, appels sans joueur).
local function Niveau(ply)
    local n = IsValid(ply) and ply:IsPlayer() and ARK_GetSubJutsuLevel and ARK_GetSubJutsuLevel(ply, JID)
    return math.max(1, math.floor(tonumber(n) or 1))
end
C.Niveau = Niveau

-- 05/12/2026 (staff, relaye par Slayn : « on peut pas changer le stun… faut que l'equilibrage puisse toucher a ca ») :
-- la config etait lue au NIVEAU 1 pour tout le monde, alors que le panel montre cinq niveaux. Les reglages des niveaux
-- 2 a 5 (duree de l'illusion, recharge...) ne servaient jamais. Elle suit maintenant le niveau du lanceur.
local cfgCache = {}   -- [niveau] = { cfg, t }
local function Cfg(ply)
    local lvl = Niveau(ply)
    local now = CurTime()
    local c = cfgCache[lvl]
    if not c or now >= c.t then
        c = { cfg = C.Config(lvl) or (c and c.cfg), t = now + 1 }
        cfgCache[lvl] = c
    end
    return c.cfg, lvl
end
C.Cfg = Cfg

--- Le lanceur possede la technique (sub-jutsu appris, ou kit de l'equilibreur).
local function Possede(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local eq = ARK_EQUILIBREUR_NIVEAU and ARK_EQUILIBREUR_NIVEAU(ply, JID)
    if eq then return eq >= 1 end
    local d = ply.Ark_CharacterData
    local subs = d and d.ark_sub_jutsu
    return subs ~= nil and (tonumber(subs[JID]) or 0) >= 1
end
C.Possede = Possede

--- Clan requis : le champ `clan` de la fiche, compare au clan du personnage (comme hoshigaki_metamorphose.lua) ;
--- le personnage d'equilibrage passe, comme au declencheur du menu de combat.
local function ClanAutorise(ply)
    if ARK_EquilibrageLibre and ARK_EquilibrageLibre(ply) then return true end
    local def = (ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsu and ARK_SUBJUTSU_SV.GetJutsu(JID))
        or (SUB_JUTSU_TREE and SUB_JUTSU_TREE[JID])
    local requis = (def and isstring(def.clan) and def.clan ~= "") and def.clan or "Aburame"
    local c = ply.Ark_CharacterData and ply.Ark_CharacterData.ark_clan or ""
    return string.lower(tostring(c)) == string.lower(requis)
end

local function Dire(ply, texte)
    if ARK_SendNotification then ARK_SendNotification(ply, "Calvaire des Kikaichu", texte, "warning", 3) end
end

local function Visible(p)
    return IsValid(p) and p:IsPlayer() and p:Alive()
        and not (ARK_IsPlayerInvisible and ARK_IsPlayerInvisible(p))
        and not (ARK_HyugaHorsDeVue and ARK_HyugaHorsDeVue(p))
end

--- Une proie : tout joueur visible autre que le lanceur, ninjas de son village compris (Slayn,
--- 24/11/2026 : « il doit pouvoir lancer sur les ninjas de Konoha aussi » ; avant, seulement les adversaires des autres
--- techniques du clan, et le Calvaire repondait « Aucun adversaire vise » dans son village), ni staff hors du monde.
local function Proie(ply, e)
    local AB = ARK_ABURAME
    return e ~= ply and Visible(e) and not (AB ~= nil and AB.Intouchable ~= nil and AB.Intouchable(e))
        -- 19/12 (Audit, regle « aucun controle sur l'escouade ni sur le lien telepathique ») : le village reste une
        -- proie, l'escouade et le lien non
        and not (ARK_AlliesProteges and ARK_AlliesProteges(ply, e))
end

--- La cible : l'adversaire sous le viseur, sinon le plus dans l'axe (cone, a portee, sans obstacle).
function C.Cible(ply, portee, cone)
    portee = math.max(64, Num(portee, 1500))
    local oeil = ply:EyePos()
    local axe = ply:GetAimVector()
    local tr = util.TraceHull({ start = oeil, endpos = oeil + axe * portee, filter = ply,
        mins = Vector(-12, -12, -12), maxs = Vector(12, 12, 12), mask = MASK_SHOT_HULL })
    if Proie(ply, tr.Entity) then return tr.Entity end
    -- demi-angle en degres (panel) ; au-dela de 90, des cibles derriere le lanceur
    local mini = math.cos(math.rad(math.Clamp(Num(cone, 12), 0, 90)))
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

C.EnCours = C.EnCours or {}     -- [victime] = { lanceur, fin }
C.Reveils = C.Reveils or {}     -- [victime] = fin du reveil etourdi
-- Le reveil etourdi est un etourdissement ordinaire (source a part) : il compte dans le budget d'enchainement des
-- etourdissements, la tenacite le raccourcit. L'illusion, elle, est une prise (ARK_STUN_RES.PrisesExemptes).
C.SOURCE_REVEIL = JID .. "_reveil"

local function Prevenir(cible, nom)
    local rf = RecipientFilter()
    rf:AddPVS(cible:GetPos())
    rf:AddPlayer(cible)
    net.Start(nom)
    net.WriteEntity(cible)
    net.Send(rf)
end

--- Fin de l'illusion sur `cible`. `coupee` : avant son terme (mort, depart ou changement de personnage de la
--- victime ou du lanceur) : l'etourdissement tombe, les clients la referment, rien n'est inflige au reveil.
local function Fin(cible, coupee)
    C.EnCours[cible] = nil
    timer.Remove("ArkCalvaire_" .. (IsValid(cible) and cible:EntIndex() or 0))
    if not coupee or not IsValid(cible) then return end
    if ARK_CC and ARK_CC.Remove then ARK_CC.Remove(cible, "stun", JID) end
    Prevenir(cible, "ArkCalvaireFin")
end

--- `ply` meurt, part ou change de personnage : toute illusion dont il est la victime ou le lanceur s'arrete. Son
--- propre reveil etourdi aussi (la mort retire deja l'etourdissement ; ici, les insectes et le vertige des clients).
local function FinDe(ply)
    for cible, e in pairs(C.EnCours) do
        if cible == ply or e.lanceur == ply then Fin(cible, true) end
    end
    if C.Reveils[ply] then
        C.Reveils[ply] = nil
        if IsValid(ply) then
            if ARK_CC and ARK_CC.Remove then ARK_CC.Remove(ply, "stun", C.SOURCE_REVEIL) end
            Prevenir(ply, "ArkCalvaireFin")
        end
    end
end

--- Le reveil : la tete tourne encore. Un vrai etourdissement (tous les jutsu, attaques et deplacements bloques, le
--- meme que respectent toutes les techniques), de `reveil_etourdi` secondes (panel). Rend sa duree reelle (0 si
--- refuse : immunite, budget d'etourdissements epuise...).
function C.Reveil(cible, ply, cfg)
    local voulue = math.Clamp(Num(cfg.reveil_etourdi, 2.5), 0, 30)
    if voulue <= 0 or not (ARK_CC and ARK_CC.Add) then return 0 end
    if not ARK_CC.Add(cible, "stun", C.SOURCE_REVEIL, voulue, ply) then return 0 end
    local now = CurTime()
    local finCC = cible._CC and cible._CC.stun and cible._CC.stun[C.SOURCE_REVEIL]
    local duree = finCC and math.max(0.1, finCC - now) or voulue
    C.Reveils[cible] = now + duree
    timer.Create("ArkCalvaireReveil_" .. cible:EntIndex(), duree, 1, function() C.Reveils[cible] = nil end)
    local rf = RecipientFilter()
    rf:AddPVS(cible:GetPos())
    rf:AddPlayer(cible)
    net.Start("ArkCalvaireReveil")
    net.WriteEntity(cible)
    net.WriteFloat(duree)
    net.Send(rf)
    return duree
end

--- Lance l'illusion sur `cible` (appelee par le gestionnaire, et par le banc pour les essais).
--- Rend faux si l'etourdissement est refuse : rien ne part alors (ni illusion, ni degats, ni ralentissement).
function C.Lancer(ply, cible)
    local cfg = Cfg(ply)
    if not cfg then return false end
    -- la victime ne fait plus rien : elle est ailleurs. Etourdissement refuse (immunite, budget d'etourdissements,
    -- Kamui, gardien Inkuton...) : pas d'illusion (meme regle que sub_entrave_izuna.lua)
    local voulue = math.Clamp(Num(cfg.illusion_duree, 2.6), 0.5, 30)
    local accepte = ARK_CC and ARK_CC.Add and ARK_CC.Add(cible, "stun", JID, voulue, ply) == true
    if not accepte then return false end
    -- la duree REELLE de l'etourdissement (la tenacite l'a peut-etre raccourci) : celle de l'illusion et du reveil
    local now = CurTime()
    local finCC = cible._CC and cible._CC.stun and cible._CC.stun[JID]
    local duree = finCC and math.max(0.1, finCC - now) or voulue
    C.EnCours[cible] = { lanceur = ply, fin = now + duree }
    local rf = RecipientFilter()
    rf:AddPVS(cible:GetPos())
    rf:AddPlayer(cible)
    rf:AddPlayer(ply)
    net.Start("ArkCalvaire")
    net.WriteEntity(cible)
    net.WriteEntity(ply)
    net.WriteFloat(now)
    net.WriteFloat(duree)
    net.Send(rf)
    timer.Create("ArkCalvaire_" .. cible:EntIndex(), duree, 1, function()
        Fin(cible)
        if not IsValid(cible) or not cible:Alive() then return end
        -- l'etourdissement du reveil AVANT les degats : un coup a 0 (esquive, absorbe) interdit pendant 0,12 s tout
        -- etourdissement du meme attaquant (Ark_StunBlockUntil, sv_damage.lua)
        local etourdi = C.Reveil(cible, ply, cfg)
        local degats = math.max(0, Num(cfg.illusion_degats, 220))
        if degats > 0 and IsValid(ply) and CombatDamage and CombatDamage.ApplyJutsu then
            local ok, r = pcall(CombatDamage.ApplyJutsu, CombatDamage, ply, cible, degats, nil, { jutsu_id = JID })
            if not ok then ErrorNoHalt("[Calvaire] " .. tostring(r) .. "\n") end
        end
        -- le ralentissement ne depend pas des degats : degats a 0 au panel, il reste. Il court APRES le reveil etourdi
        -- (pendant, la victime ne bouge de toute facon pas)
        local ralenti = math.Clamp(Num(cfg.illusion_ralenti, 0.35), 0, 0.95)
        local rd = math.max(0, Num(cfg.illusion_ralenti_duree, 3))
        if ralenti > 0 and rd > 0 and ARK_ApplySlow then
            ARK_ApplySlow(cible, C.COUCHE_RALENTI, 1 - ralenti, etourdi + rd, ply)
        end
    end)
    return true
end

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}
ARK_JUTSU_HANDLER[JID] = function(ply)
    if not IsValid(ply) or not ply:Alive() or not Possede(ply) then return end
    -- un hijutsu : le personnage doit etre un Aburame (un sub-jutsu donne a tort ne suffit pas)
    if not ClanAutorise(ply) then Dire(ply, "Réservé au clan Aburame") return end
    local cfg = Cfg(ply)
    if not cfg then return end
    if ARK_IsOnCooldown(ply, JID) then return end
    local cible = C.Cible(ply, cfg.range, cfg.cone)
    if not IsValid(cible) then Dire(ply, "Aucun adversaire visé") return end
    if C.EnCours[cible] then return end
    -- une perception assez forte n'est pas atteinte (comme le genjutsu) : rien de facture
    if ARK_IsPerceptionImmune and ARK_IsPerceptionImmune(cible) then return end
    if not ARK_TryConsumeChakra(ply, Num(cfg.chakra_cost, 150)) then return end
    ARK_SetJutsuCooldown(ply, JID, Num(cfg.cooldown, 75))
    if ARK_ANIM and ARK_ANIM.Play and isstring(cfg.geste) then
        local dur = ARK_ANIM:Play(ply, cfg.geste)
        ply.Ark_AnimLocked = CurTime() + (dur or 1)
    end
    -- etourdissement refuse : chakra et recharge restent pris (comme l'Entrave d'Izuna), rien d'autre ne part
    C.Lancer(ply, cible)
end

-- mort, depart ou changement de personnage, de la victime comme du lanceur : l'illusion s'arrete
hook.Add("PlayerDeath", "ArkCalvaire_Mort", function(ply) FinDe(ply) end)
hook.Add("PlayerDisconnected", "ArkCalvaire_Depart", function(ply) FinDe(ply) end)
hook.Add("ARK_OnCharacterSelected", "ArkCalvaire_Personnage", function(ply) FinDe(ply) end)


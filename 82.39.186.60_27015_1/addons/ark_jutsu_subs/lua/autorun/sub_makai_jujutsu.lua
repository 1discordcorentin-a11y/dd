-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_makai_jujutsu.lua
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

--[[ FŪINJUTSU : MAKAI JUJUTSU (魔界呪術) — technique personnalisée (commande boutique du 18/12/2026, Noroi Bakuha).
Le lanceur pose la main au sol : un sceau violet s'ouvre sous lui et grandit tant qu'il tient le clic droit (le chakra
monte a chaque seconde). Au relache, une sphere de bandelettes maudites se referme sur tout ce que le sceau couvrait :
  * personne n'entre ni ne sort (paroi solide, meme recette que le dome Doton : ark_makai_sphere) ;
  * rien du dehors n'atteint le dedans et inversement : les joueurs enfermes forment un MONDE (ARK_MONDES.OuvrirGroupe) :
    degats, prises, soins, poussees, traces et sons d'un autre monde sont refuses par les gardes communes ;
  * dedans il fait noir ; la NECROSE ronge lentement les ennemis (degats qui montent avec le temps) et coupe une part
    de leurs soins recus ; le lanceur et son escouade sont enfermes aussi, sans la prendre ;
  * a la fin (ou si le lanceur meurt, tombe K.O. ou reste etourdi trop longtemps), la sphere eclate.
Garde-fous : un etourdissement pendant la charge brise le sceau (chakra perdu) ; une seule sphere par lanceur ; ceux
que la technique ne peut pas prendre (mode staff, immunite absolue ou aux controles, autre monde, K.O.) traversent la
paroi et ne sont pas enfermes. Nombres : SUB_JUTSU_TREE (panel, cles makai_*). Rendu : subjutsu/cl_makai_jujutsu.lua
et entities/ark_makai_sphere.lua. Fiche d'ambition : Labo_GMod/makai_jujutsu_lab/AMBITION.md.
]]
ARK_MAKAI = ARK_MAKAI or {}
local MK = ARK_MAKAI
local JID = "sub_makai_jujutsu"
MK.JID = JID
MK.CLASSE = "ark_makai_sphere"
MK.PHASE_CHARGE, MK.PHASE_FERME, MK.PHASE_CLOS, MK.PHASE_ECLAT = 0, 1, 2, 3

local function Num(v, d) return tonumber(v) or d end
MK.Num = Num

--- Config du niveau (panel d'equilibrage applique) + valeurs internes (geste, sons, temps du rendu). La fiche n'ecrit
--- que le niveau 1 ; ARK_EQ.CompleterNiveaux complete jusqu'a cinq et le panel regle chacun.
function MK.Config(level)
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

--- Interne seulement (rendu, sons) : lisible des deux cotes sans niveau.
function MK.Interne(cle, defaut)
    local entry = SUB_JUTSU_TREE and SUB_JUTSU_TREE[JID]
    local v = entry and entry.interne and entry.interne[cle]
    if v == nil then return defaut end
    return v
end

if CLIENT then
    include("subjutsu/cl_makai_jujutsu.lua")
    return
end
AddCSLuaFile()
AddCSLuaFile("subjutsu/cl_makai_jujutsu.lua")

util.AddNetworkString("ArkMakai_Relache")   -- client -> serveur : le lanceur relache le clic droit
util.AddNetworkString("ArkMakai_Cibles")    -- serveur -> membres + PVS : qui prend la nécrose (fissures)

MK.Actives = MK.Actives or {}       -- [lanceur] = sphere
MK.Victimes = MK.Victimes or {}     -- [joueur] = sphere (ennemi enferme, prend la necrose et l'anti-soin)

--- Niveau du lanceur (kit de l'equilibreur, sinon technique apprise ; 1 sans lanceur).
local function Niveau(ply)
    local n = IsValid(ply) and ply:IsPlayer() and ARK_GetSubJutsuLevel and ARK_GetSubJutsuLevel(ply, JID)
    return math.max(1, math.floor(tonumber(n) or 1))
end
MK.Niveau = Niveau

local function Possede(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local eq = ARK_EQUILIBREUR_NIVEAU and ARK_EQUILIBREUR_NIVEAU(ply, JID)
    if eq then return eq >= 1 end
    local d = ply.Ark_CharacterData
    local subs = d and d.ark_sub_jutsu
    return subs ~= nil and (tonumber(subs[JID]) or 0) >= 1
end
MK.Possede = Possede

local function Dire(ply, texte)
    if ARK_SendNotification then ARK_SendNotification(ply, "Makai Jujutsu", texte, "warning", 3) end
end
MK.Dire = Dire

--- Meme escouade ou meme lien telepathique : la regle de CombatDamage (un allie ne prend pas la necrose).
function MK.Allie(a, b)
    if not (IsValid(a) and a:IsPlayer() and IsValid(b) and b:IsPlayer()) then return false end
    if a == b then return true end
    if ARK_FindPlayerSquad then
        local reel = ARK_AttaquantReel and ARK_AttaquantReel(a) or a
        local sa, sb = ARK_FindPlayerSquad(reel), ARK_FindPlayerSquad(b)
        if sa and sb and sa == sb then return true end
    end
    return ARK_TelepathieProtege and ARK_TelepathieProtege(a, b) or false
end

--- La sphere peut-elle enfermer `p` ? Sinon il la traverse (comme le dome Doton : ARK_DOTON.Enfermable). Le lanceur,
--- toujours. Les autres : vivants, ni K.O., ni immunite absolue (mode staff compris), ni immunises aux controles, ni
--- insaisissables, du meme monde que le lanceur ; le personnage d'equilibrage n'est jamais pris.
function MK.Enfermable(lanceur, p)
    if not (IsValid(lanceur) and IsValid(p) and p:IsPlayer()) then return false end
    if p == lanceur then return true end
    if not p:Alive() or p:GetNWBool("Ark_KO", false) then return false end
    if ARK_IsAbsoluteImmune and ARK_IsAbsoluteImmune(p) then return false end
    if ARK_IsCCImmune and ARK_IsCCImmune(p) then return false end
    if ARK_EstInsaisissable and ARK_EstInsaisissable(p) then return false end
    -- (un autre monde que celui de la sphere : vu par la sphere elle-meme, ENT:Libre, qui connait son jeton)
    if ARK_EquilibrageLibre and ARK_EquilibrageLibre(p) then return false end
    return true
end

--- Etourdi en ce moment (ARK_CC, ancien etourdissement, gel) ?
function MK.Etourdi(ply)
    if not IsValid(ply) then return false end
    if ply.Ark_Stunned then return true end
    if ARK_CC and ARK_CC.Has and (ARK_CC.Has(ply, "stun") or ARK_CC.Has(ply, "freeze")) then return true end
    return false
end

--- Le coup sous le lanceur : le sceau se pose au sol (jamais en l'air).
local function Sol(ply)
    local p = ply:GetPos()
    local tr = util.TraceLine({ start = p + Vector(0, 0, 16), endpos = p - Vector(0, 0, 256), filter = ply,
        mask = MASK_PLAYERSOLID_BRUSHONLY })
    return tr.Hit and tr.HitPos or p
end

--- Lance la charge (le gestionnaire, et le banc pour les essais). Rend la sphere, ou nil.
function MK.Lancer(ply)
    local cfg = MK.Config(Niveau(ply))
    if not cfg then return end
    local e = ents.Create(MK.CLASSE)
    if not IsValid(e) then return end
    e:SetPos(Sol(ply))
    e:SetAngles(Angle(0, ply:EyeAngles().y, 0))
    e.mkCfg = cfg
    e.mkLanceur = ply
    e:Spawn()
    e:Activate()
    e:Charger(ply, cfg)
    MK.Actives[ply] = e
    return e
end

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}
ARK_JUTSU_HANDLER[JID] = function(ply)
    if not IsValid(ply) or not ply:Alive() or not Possede(ply) then return end
    if IsValid(MK.Actives[ply]) then return end                      -- une seule sphere par lanceur
    if ARK_IsOnCooldown and ARK_IsOnCooldown(ply, JID) then return end
    -- deja dans un monde a part (Reclusion du Vide, autre sphere) : pas de sphere par-dessus
    if ARK_MONDES and ARK_MONDES.De and ARK_MONDES.De[ply] then Dire(ply, "Impossible ici") return end
    if not ply:IsOnGround() then Dire(ply, "La main doit toucher le sol") return end
    local cfg = MK.Config(Niveau(ply))
    if not cfg then return end
    if not ARK_TryConsumeChakra(ply, Num(cfg.chakra_cost, 110)) then return end
    -- la recharge part des le lancer (comme le Meteore volcanique) : ni double sphere, ni relance pendant la charge
    ARK_SetJutsuCooldown(ply, JID, Num(cfg.cooldown, 120))
    MK.Lancer(ply)
end

-- le relache : un seul message par lancer, sans donnee ; la sphere du joueur seulement, et seulement en charge.
-- Par l'anti-spam (cadence par defaut). Ce fichier (autorun partage) passe avant autorun/server ou il est cree :
-- branche tout de suite s'il est la (rechargement), sinon a l'Initialize. Sans lui, la charge part seule au maxi.
local function Relache(_, ply)
    if not IsValid(ply) then return end
    local e = MK.Actives[ply]
    if IsValid(e) and e:GetPhase() == MK.PHASE_CHARGE and e.mkLanceur == ply then e:Relacher() end
end
local function BrancherRelache()
    if not (ARK_NET_ANTISPAM and ARK_NET_ANTISPAM.Receive) then return false end
    ARK_NET_ANTISPAM.Receive("ArkMakai_Relache", Relache)
    return true
end
-- (l'ecouteur ne rend rien : un booleen rendu a l'Initialize couperait les suivants)
if not BrancherRelache() then hook.Add("Initialize", "ArkMakai_Relache", function() BrancherRelache() end) end

--- Les ennemis enfermes : la sphere les annonce (fissures de la necrose chez les clients).
function MK.AnnoncerCibles(e)
    local liste = {}
    for p, s in pairs(MK.Victimes) do
        if s == e and IsValid(p) then liste[#liste + 1] = p end
    end
    -- aux membres seulement : du dehors, personne ne voit l'interieur (monde a part)
    local rf = RecipientFilter()
    for _, p in ipairs(e.mkMembres or {}) do if IsValid(p) then rf:AddPlayer(p) end end
    net.Start("ArkMakai_Cibles")
    net.WriteEntity(e)
    net.WriteUInt(math.min(#liste, 63), 6)
    for i = 1, math.min(#liste, 63) do net.WriteEntity(liste[i]) end
    net.Send(rf)
end

-- ANTI-SOIN : un ennemi enferme recoit moins de soins (panel : makai_antisoin, 0,5 = -50 %). Pas un ecouteur de
-- ARK_PreHealReceive (hook.Run s'arrete au premier qui repond : il ferait sauter un refus de soin, dont celui des
-- mondes pour les soins venus du dehors) : un champ du soigne, lu par ARK_AddHP (sv_hp.lua), pose et retire ici.
function MK.PoserAntiSoin(p, e)
    if not IsValid(p) then return end
    if ARK_StatutsRefuses and ARK_StatutsRefuses(p) then return end      -- cible qui ne garde aucun statut
    p.Ark_SoinsRecusMalus01 = math.Clamp(Num(e and e.mkCfg and e.mkCfg.makai_antisoin, 0.5), 0, 1)
    p.ArkMakaiAntiSoin = e
end
function MK.RetirerAntiSoin(p, e)
    if not IsValid(p) or (e and p.ArkMakaiAntiSoin ~= e) then return end
    p.Ark_SoinsRecusMalus01 = nil
    p.ArkMakaiAntiSoin = nil
end

-- un enferme meurt, part ou change de personnage : il sort du monde de la sphere (le groupe continue) ; le lanceur :
-- la sphere eclate (la sphere le voit elle-meme a son prochain passage, ici tout de suite)
local function Sortie(ply)
    local e = MK.Actives[ply]
    if IsValid(e) then
        if e:GetPhase() == MK.PHASE_CHARGE then e:Remove() else e:Eclater("lanceur") end
    end
    local v = MK.Victimes[ply]
    if IsValid(v) then v:Retirer(ply) end
    for s in pairs(ARK_MAKAI_LISTE or {}) do
        if IsValid(s) and s.mkDans and s.mkDans[ply] and s.Retirer then s:Retirer(ply) end
    end
end
hook.Add("PlayerDeath", "ArkMakai_Mort", Sortie)
hook.Add("PlayerSilentDeath", "ArkMakai_MortMuette", Sortie)
hook.Add("PlayerSpawn", "ArkMakai_Reapparition", Sortie)
hook.Add("PlayerDisconnected", "ArkMakai_Depart", Sortie)
hook.Add("ARK_OnCharacterSelected", "ArkMakai_Personnage", Sortie)


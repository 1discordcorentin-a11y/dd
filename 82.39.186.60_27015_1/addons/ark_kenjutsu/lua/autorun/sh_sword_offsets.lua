-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/autorun/sh_sword_offsets.lua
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

ArkSwordOffsets = ArkSwordOffsets or {}
ArkSwordOffsets.PlayerOffsets = ArkSwordOffsets.PlayerOffsets or {}
ArkSwordOffsets.GlobalOffsets = ArkSwordOffsets.GlobalOffsets or {}

ArkSwordOffsets.DefaultHandPos = Vector(3, 1, 0)
ArkSwordOffsets.DefaultHandAng = Angle(0, 0, 0)

function ArkSwordOffsets:GetPlayerData(ply, itemID)
    if not IsValid(ply) then return nil end
    -- SteamID64 memorise sur l'entite (convention ArkSID64, OPTIMISATION §2) :
    -- cet accesseur est appele par le rendu dos de chaque porteur visible, a
    -- chaque frame, et SteamID64() est un appel C avec construction de chaine.
    -- L'identifiant ne change jamais pour une entite donnee.
    local sid = ply.ArkSID64
    if not sid then
        sid = ply:SteamID64()
        if not sid then return nil end
        if sid ~= "0" then ply.ArkSID64 = sid end   -- un "0" (joueur pas encore authentifie) n'est pas garde : on relit au prochain appel
    end
    local po = self.PlayerOffsets[sid]
    if not po then return nil end
    return po[itemID]
end

function ArkSwordOffsets:HasHandOffsets(ply, itemID)
    local data = self:GetPlayerData(ply, itemID)
    return data and data.hand ~= nil
end

function ArkSwordOffsets:HasBackOffsets(ply, itemID)
    local data = self:GetPlayerData(ply, itemID)
    return data and data.back ~= nil
end

function ArkSwordOffsets:GetSwepClass(itemID)
    local cfg = ArkItemConfig and ArkItemConfig[itemID]
    return cfg and cfg.swordSWEP or nil
end

local function OffsetToVectors(t)
    if not t then return Vector(0, 0, 0), Angle(0, 0, 0) end
    return Vector(tonumber(t.x) or 0, tonumber(t.y) or 0, tonumber(t.z) or 0),
           Angle(tonumber(t.p) or 0, tonumber(t.w) or 0, tonumber(t.r) or 0)
end

local DefaultScaleCache = setmetatable({}, { __mode = "k" })
local function DefaultAtScale(data, factor)
    if not data or factor == 1 then return data end
    local c = DefaultScaleCache[data]
    if not c or c.factor ~= factor then
        c = { factor = factor, data = { x=data.x,y=data.y,z=data.z,
            p=data.p,w=data.w,r=data.r,s=(tonumber(data.s) or 1)/factor,
            v=data.v,_arkDefault=true } }
        DefaultScaleCache[data] = c
    end
    return c.data
end

-- QUI DECIDE DE LA POSITION ET DE LA TAILLE D'UNE LAME.
--
-- Trois sources, et l'ordre entre elles est tout le sujet :
--
--   1. la sauvegarde PERSO RECENTE, marquee `v`
--   2. le reglage GLOBAL pose par le staff
--   3. la sauvegarde perso ANCIENNE, sans marque
--
-- Le global passait avant TOUTE sauvegarde perso. C'etait deja un correctif : de
-- vieilles positions par-joueur, heritees d'un editeur disparu, masquaient les
-- reglages que le staff venait de poser. Mais le chemin perso ECRIT TOUJOURS
-- (sv_katana_skin.lua) — et comme 32 lames ont un reglage global, plus personne
-- ne pouvait deplacer ni redimensionner l'une d'elles : la sauvegarde partait en
-- base, etait rediffusee a tous les clients, et n'etait jamais relue. Symptome
-- remonte le 23/08 sur la Lame Hashira, « je modifie et ca ne change rien ».
--
-- La marque `v` separe les deux epoques : ce qu'un joueur enregistre DESORMAIS
-- passe devant le global, ce qui trainait AVANT reste derriere. Les 92
-- personnages qui ont deja des offsets en base gardent donc trait pour trait le
-- rendu qu'ils avaient — cette correction ne deplace retroactivement personne.
local MARQUE_PERSO = 2

-- Marque posee par les DEUX canaux de sauvegarde (perso et global) a chaque
-- enregistrement, et seuil de lecture des lames qui posent elles-memes leur
-- modele en main (SWEP.ArkPoseMain : double lame, eventail, flute, faux...).
-- Celles-la n'ont JAMAIS lu le reglage de main : tout ce qui a ete enregistre
-- pour elles avant l'a ete a l'aveugle, et c'est le plus souvent le
-- pre-remplissage par defaut des editeurs, sauvegarde en meme temps que le dos.
-- L'appliquer d'un coup les mettrait de travers chez tout le monde : elles ne
-- lisent que ce qui porte au moins MARQUE_MAIN_DESSINEE. Reste >= MARQUE_PERSO,
-- donc l'arbitrage perso/global des autres lames ne bouge pas.
ArkSwordOffsets.MARQUE_ACTUELLE      = 3
ArkSwordOffsets.MARQUE_MAIN_DESSINEE = 3

--- La source qui fait autorite pour `cle` ("hand" ou "back"), ou nil s'il n'y en a
--- aucune. Une seule fonction pour les quatre accesseurs : position et taille
--- doivent venir du MEME endroit, sinon on melange la taille du staff avec la
--- position du joueur et la lame flotte a cote du dos.
local function Arbitrer(self, ply, itemID, cle)
    local perso = self:GetPlayerData(ply, itemID)
    perso = perso and perso[cle] or nil

    if perso and (tonumber(perso.v) or 0) >= MARQUE_PERSO then
        return perso
    end

    local swepClass = self:GetSwepClass(itemID)
    local global = swepClass and self.GlobalOffsets[swepClass]
    global = global and global[cle] or nil

    if global or perso then return global or perso end
    local cfg = ArkItemConfig and ArkItemConfig[itemID]
    local model = cfg and (cle == "back2" and cfg.backModel2 or cfg.backModel)
    local factor = cfg and tonumber(cfg.backScale) or 1
    if cle == "hand" then
        local swep = swepClass and weapons and weapons.GetStored and weapons.GetStored(swepClass)
        -- Flute, eventail, griffes... ont une prise specifique (parfois animee).
        -- Leur fonction reste le defaut, sans fabriquer un reglage qui la masque.
        if swep and isfunction(swep.ArkPoseMain) then return nil end
        model = swep and swep.WorldModel or (cfg and cfg.model)
        factor = swep and tonumber(swep.WorldModelScale) or 1
    end
    local defaults = model and ArkBladeDefaults and ArkBladeDefaults[model]
    return DefaultAtScale(defaults and defaults[cle], factor)
end

--- La table brute qui fait autorite pour `cle`, exactement celle que lit le rendu
--- (a lire, jamais a muter). Pour l'editeur d'inventaire : il doit s'ouvrir sur
--- ce qui est AFFICHE. Il lisait le global en premier, donc un joueur qui le
--- rouvrait repartait de la position du staff et sa sauvegarde suivante
--- effacait la sienne.
function ArkSwordOffsets:GetEffectiveSource(ply, itemID, cle)
    return Arbitrer(self, ply, itemID, cle)
end

-- La lame pose-t-elle elle-meme son modele en main ? Rend sa table SWEP.
-- ArkPoseMain n'est defini que dans le bloc CLIENT des armes : cote serveur la
-- reponse est toujours non, ce qui ne gene pas, seuls les editeurs (clients)
-- s'en servent.
local function SeDessineSeule(swepClass)
    if not swepClass or not weapons or not weapons.GetStored then return nil end
    local t = weapons.GetStored(swepClass)
    if t and isfunction(t.ArkPoseMain) then return t end
    return nil
end

--- Decalage de main (repere de l'os) que la lame affiche SANS aucun reglage.
--- Une lame qui se dessine elle-meme a son propre placement, evalue ici sur un
--- os neutre ; les autres prennent le defaut commun. Les editeurs s'ouvrent et
--- se reinitialisent dessus : avec le defaut commun, la faux ou la double lame
--- partait de travers des l'ouverture, et ce pre-remplissage etait sauvegarde.
function ArkSwordOffsets:GetDefaultHand(swepClass)
    local t = SeDessineSeule(swepClass)
    if t then
        local p, a = t.ArkPoseMain(Vector(0, 0, 0), Angle(0, 0, 0), t)
        if p and a then return p, a end
    end
    local swep = swepClass and weapons and weapons.GetStored and weapons.GetStored(swepClass)
    local defaults = swep and ArkBladeDefaults and ArkBladeDefaults[swep.WorldModel]
    if defaults and defaults.hand then
        local d = DefaultAtScale(defaults.hand, tonumber(swep.WorldModelScale) or 1)
        local p, a = OffsetToVectors(d)
        return p, a, tonumber(d.s) or 1
    end
    return self.DefaultHandPos, self.DefaultHandAng
end

function ArkSwordOffsets:GetDefaultBack(itemID, secondary)
    local cfg = ArkItemConfig and ArkItemConfig[itemID]
    local model = cfg and (secondary and cfg.backModel2 or cfg.backModel)
    local defaults = model and ArkBladeDefaults and ArkBladeDefaults[model]
    local d = DefaultAtScale(defaults and defaults[secondary and "back2" or "back"], cfg and tonumber(cfg.backScale) or 1)
    if d then
        local p, a = OffsetToVectors(d)
        return p, a, tonumber(d.s) or 1
    end
end

--- `src` (reglage de main) si la lame l'applique vraiment, sinon nil : une lame
--- qui se dessine elle-meme ignore tout reglage anterieur a sa marque. Les
--- editeurs ne doivent pas rouvrir (puis reenregistrer) une valeur invisible.
function ArkSwordOffsets:HandAppliquee(swepClass, src)
    if not src then return nil end
    if SeDessineSeule(swepClass)
        and (tonumber(src.v) or 0) < self.MARQUE_MAIN_DESSINEE then
        return nil
    end
    return src
end

function ArkSwordOffsets:GetEffectiveHandOffsets(ply, itemID)
    local src = Arbitrer(self, ply, itemID, "hand")
    if src then return OffsetToVectors(src) end

    return self.DefaultHandPos, self.DefaultHandAng
end

function ArkSwordOffsets:GetEffectiveBackOffsets(ply, itemID)
    local src = Arbitrer(self, ply, itemID, "back")
    if src then return OffsetToVectors(src) end

    return nil, nil
end

-- Echelle visuelle du modele (cle "s" dans les offsets, 1 = taille normale).
function ArkSwordOffsets:GetEffectiveHandScale(ply, itemID)
    local src = Arbitrer(self, ply, itemID, "hand")
    return src and tonumber(src.s) or 1
end

function ArkSwordOffsets:GetEffectiveBackScale(ply, itemID)
    local src = Arbitrer(self, ply, itemID, "back")
    return src and tonumber(src.s) or 1
end

-- Position, angle ET taille du dos en UN appel, pour le rendu par frame.
--
-- Les deux accesseurs ci-dessus refont chacun l'arbitrage (donc deux lectures
-- de SteamID64) et le premier reconstruit un Vector et un Angle a chaque appel,
-- pour des valeurs qui ne bougent qu'a la sauvegarde. Ici la conversion est
-- memorisee par IDENTITE de la table source : toutes les ecritures du systeme
-- remplacent la table entiere (SetPlayerItemData, SetAllPlayerData, et les
-- quatre ecritures directes de GlobalOffsets par les editeurs et le serveur),
-- jamais un champ en place, donc une nouvelle table = une nouvelle entree et
-- l'ancienne part avec le ramasse-miettes (cles faibles). Un reglage staff pose
-- en direct est donc vu immediatement, sans invalidation a maintenir.
--
-- Le Vector et l'Angle rendus sont PARTAGES : les lire, jamais les muter.
local CacheBack = setmetatable({}, { __mode = "k" })

function ArkSwordOffsets:GetEffectiveBack(ply, itemID)
    local src = Arbitrer(self, ply, itemID, "back")
    if not src then return nil, nil, 1 end

    local c = CacheBack[src]
    if not c then
        local pos, ang = OffsetToVectors(src)
        c = { pos = pos, ang = ang, scale = tonumber(src.s) or 1 }
        CacheBack[src] = c
    end
    return c.pos, c.ang, c.scale
end

-- La SECONDE PIECE du dos (armes a `backModel2`), meme cache et memes regles. Sa
-- taille suit celle de la premiere : rien a rendre de plus. nil sans reglage.
function ArkSwordOffsets:GetEffectiveBack2(ply, itemID)
    local src = Arbitrer(self, ply, itemID, "back2")
    if not src then return nil, nil end

    local c = CacheBack[src]
    if not c then
        local pos, ang = OffsetToVectors(src)
        c = { pos = pos, ang = ang, scale = tonumber(src.s) or 1 }
        CacheBack[src] = c
    end
    return c.pos, c.ang
end

-- Meme chose pour la MAIN, a l'usage du chemin CSM de SWEP:DrawWorldModel
-- (base kenjutsu), lui aussi appele par porteur rendu et par frame. Le SWEP
-- tranchait l'arbitrage trois fois de suite (HasAnyHandOffsets, puis position,
-- puis taille) et reconstruisait Vector et Angle a chaque passage.
--
-- Rend nil, nil, 1 quand aucune source n'existe : c'est exactement le cas ou
-- HasAnyHandOffsets repond faux (perso.hand et global.hand absents), donc
-- l'appelant peut decider de son repli DrawModel sur la seule position.
-- Memes regles que le dos : cache par identite de table source, valeurs
-- rendues PARTAGEES, a lire sans les muter.
local CacheHand = setmetatable({}, { __mode = "k" })

-- `vMin` (optionnel) : marque minimale exigee, pour les lames qui se dessinent
-- elles-memes (MARQUE_MAIN_DESSINEE). En dessous, tout se passe comme s'il n'y
-- avait aucun reglage : l'arme garde son placement d'origine.
function ArkSwordOffsets:GetEffectiveHand(ply, itemID, vMin)
    local src = Arbitrer(self, ply, itemID, "hand")
    if not src then return nil, nil, 1 end
    if vMin and (tonumber(src.v) or 0) < vMin then return nil, nil, 1 end

    local c = CacheHand[src]
    if not c then
        local pos, ang = OffsetToVectors(src)
        c = { pos = pos, ang = ang, scale = tonumber(src.s) or 1 }
        CacheHand[src] = c
    end
    return c.pos, c.ang, c.scale
end

function ArkSwordOffsets:HasAnyHandOffsets(ply, itemID)
    return Arbitrer(self, ply, itemID, "hand") ~= nil
end

function ArkSwordOffsets:SetPlayerItemData(sid, itemID, data)
    if not self.PlayerOffsets[sid] then
        self.PlayerOffsets[sid] = {}
    end
    self.PlayerOffsets[sid][itemID] = data
end

function ArkSwordOffsets:SetAllPlayerData(sid, allData)
    self.PlayerOffsets[sid] = allData
end

if SERVER then
    hook.Add("PlayerDisconnected", "ArkSwordOffsets_CleanupOffsets", function(ply)
        local sid = ply:SteamID64()
        if sid then
            ArkSwordOffsets.PlayerOffsets[sid] = nil
        end
    end)
end

if SERVER then
    util.AddNetworkString("ARK_Sword_SaveOffsets")
    util.AddNetworkString("ARK_Sword_SyncOffsets")
end


-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_katsuyu_symbiose.lua
-- ═══════════════════════════════════════════════════════════════
--  PETITES LIMACES DE SOIN — sub_katsuyu_symbiose
-- ═══════════════════════════════════════════════════════════════
--
-- Le lanceur vise un joueur, allie ou ennemi : une limace miniature se colle
-- sur son epaule. Elle soigne son porteur, et lui seul ; chaque limace posee
-- pompe le chakra du lanceur. A la premiere pose, une limace se colle aussi sur
-- le lanceur : elle le soigne et lui coute du chakra comme les autres.
--
-- LES REGLES.
--  · Plus reservee au Mode Ermite Limace depuis le 10/10 (`interne.mode_requis`
--    = false) ; a `true`, elle ne se lance que mode actif et tout tombe avec lui.
--  · Un joueur ne porte qu'une limace a la fois (registre `Porteur`).
--  · Au plus `max_limaces` sur d'autres joueurs (= le niveau, 1 a 5) ; la
--    suivante fait tomber la plus ancienne. La limace du lanceur ne compte pas, et tombe avec la
--    derniere posee sur autrui.
--  · Viser un porteur de SA limace la reprend, sans cout, meme pendant la
--    recharge. Viser le porteur de la limace d'un autre lanceur : refus, sans cout.
--  · Chaque limace vit `duree_limace` secondes depuis sa pose (10 min), puis se
--    detache. Chakra insuffisant : tout tombe d'un coup, et le cooldown est pose.
--
-- AUCUNE ENTITE PAR LIMACE. L'etat durable est un booleen ARK_NV par
-- porteur (« porte une limace »), en BROADCAST : le client verrouille un rendu
-- dessus. Le modele est un ClientsideModel par porteur
-- (subjutsu/cl_katsuyu_symbiose.lua).
-- Chaque pose ajoute un evenement PVS ephemere pour la division visible.
--
-- UN SEUL TIMER PAR LANCEUR, `KatsuyuSymbiose_Tick_<EntIndex>`. Le lanceur ou
-- un porteur peut disparaitre au milieu d'un tour : chaque etape reverifie que
-- l'etat du lanceur est toujours le meme avant de continuer.

ARK_KATSUYU = ARK_KATSUYU or {}
local JID = "sub_katsuyu_symbiose"
ARK_KATSUYU.JID = JID
-- Le booleen « porte une limace », declare a la fin du registre ARK_NV.
ARK_KATSUYU.NV = "ArkKatsuyuPorte"

--- Les reglages de rendu (table `interne`, hors panel).
function ARK_KATSUYU.Interne()
    local entry = SUB_JUTSU_TREE and SUB_JUTSU_TREE[JID]
    return entry and entry.interne
end

if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("subjutsu/cl_katsuyu_symbiose.lua")
    AddCSLuaFile("subjutsu/cl_katsuyu_division.lua")
else
    include("subjutsu/cl_katsuyu_symbiose.lua")
    include("subjutsu/cl_katsuyu_division.lua")
    return
end

util.AddNetworkString("ArkKatsuyuDivision")

-- Un seul evenement visuel, apres une pose reussie. Aucun timer de jeu ni
-- entite reseau par fragment ; le soin conserve son calendrier habituel.
local function MontrerDivision(lanceur, cible, propre)
    local destinataires = RecipientFilter()
    destinataires:AddPVS(lanceur:EyePos())
    destinataires:AddPVS(cible:EyePos())
    destinataires:AddPlayer(lanceur)
    destinataires:AddPlayer(cible)
    net.Start("ArkKatsuyuDivision")
    net.WriteEntity(lanceur)
    net.WriteEntity(cible)
    net.WriteEntity(IsValid(lanceur.Ark_KatsuyuSummon) and lanceur.Ark_KatsuyuSummon or NULL)
    net.WriteBool(propre)
    net.WriteFloat(CurTime())
    net.Send(destinataires)
end

--- Les valeurs de jeu du niveau (panel compris), et `interne` recollee
--- par-dessous : le code lit une seule table.
function ARK_KATSUYU.Config(level)
    if not ARK_SUBJUTSU_SV or not ARK_SUBJUTSU_SV.GetJutsuConfig then return end
    local base = ARK_SUBJUTSU_SV.GetJutsuConfig(JID, level or 1)
    if not base then return end
    local entry = ARK_SUBJUTSU_SV.Config and ARK_SUBJUTSU_SV.Config[JID]
    local interne = (entry and entry.interne) or ARK_KATSUYU.Interne() or {}
    local cfg = {}
    for k, v in pairs(base) do cfg[k] = v end
    for k, v in pairs(interne) do if cfg[k] == nil then cfg[k] = v end end
    return cfg
end

do
    local interne = ARK_KATSUYU.Interne()
    if interne and interne.son_pose then util.PrecacheSound(interne.son_pose) end
end

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

-- ── L'ETAT ────────────────────────────────────────────────────────────────
-- Lanceurs[lanceur] = {
--   file = { porteur, ... }      -- ordre de pose : file[1] tombe en premier
--   perso = { [porteur] = id }   -- personnage fige a la pose
--   propre = bool                -- la limace du lanceur est posee
--   persoLanceur = id, niveau = n, debut = t, timer = nom }
-- Porteur[joueur] = lanceur      -- une limace par joueur (lanceur compris)
local Lanceurs, Porteur = {}, {}
ARK_KATSUYU.Lanceurs, ARK_KATSUYU.Porteur = Lanceurs, Porteur

local function NomTimer(idx) return "KatsuyuSymbiose_Tick_" .. idx end

--- Le personnage joue : l'argument de selection ecrit avant les hooks, puis la
--- NWVar. Cascade de repli, jamais une source unique (OPTIMISATION.md §6 bis).
local function Perso(p)
    return tonumber(p.ark_char_id) or p:GetNWInt("CharacterId", 0)
end

local function MarquerPorteur(p, porte)
    if not IsValid(p) then return end
    if p:GetNWBool(ARK_KATSUYU.NV, false) ~= porte then p:SetNWBool(ARK_KATSUYU.NV, porte) end
end

--- Tout retirer au lanceur. `cooldown` : la recharge est posee (chakra epuise).
local function ToutRetirer(lanceur, cooldown)
    local L = Lanceurs[lanceur]
    if not L then return end
    Lanceurs[lanceur] = nil
    timer.Remove(L.timer)
    for _, p in ipairs(L.file) do
        if Porteur[p] == lanceur then Porteur[p] = nil; MarquerPorteur(p, false) end
    end
    -- Sa propre limace seulement : il peut porter celle d'un autre lanceur.
    if L.propre and Porteur[lanceur] == lanceur then
        Porteur[lanceur] = nil
        MarquerPorteur(lanceur, false)
    end
    if not IsValid(lanceur) then return end
    ARK_StopDuration(lanceur, JID)
    if cooldown then
        local cfg = ARK_KATSUYU.Config(L.niveau)
        if cfg then ARK_SetJutsuCooldown(lanceur, JID, cfg.cooldown) end
    end
end
ARK_KATSUYU.ToutRetirer = ToutRetirer

--- Retire la limace de `lanceur` posee sur `porteur`. La derniere posee sur
--- autrui emporte celle du lanceur, sauf `garder` (une pose la remplace aussitot).
local function Retirer(lanceur, porteur, garder)
    local L = Lanceurs[lanceur]
    if not L then return end
    for i = #L.file, 1, -1 do
        if L.file[i] == porteur then table.remove(L.file, i) end
    end
    L.perso[porteur] = nil
    L.pose[porteur] = nil
    if Porteur[porteur] == lanceur then Porteur[porteur] = nil; MarquerPorteur(porteur, false) end
    if #L.file == 0 and not garder then ToutRetirer(lanceur) end
end
ARK_KATSUYU.Retirer = Retirer

--- Un porteur qui compte encore : present, vivant, meme personnage.
local function PorteurValide(p, perso)
    return IsValid(p) and p:Alive() and Perso(p) == perso
end

-- ── LE TOUR ───────────────────────────────────────────────────────────────
function ARK_KATSUYU.Tick(lanceur)
    local L = Lanceurs[lanceur]
    if not L then return end
    if not IsValid(lanceur) or not lanceur:Alive() or Perso(lanceur) ~= L.persoLanceur then
        return ToutRetirer(lanceur)
    end
    local cfg = ARK_KATSUYU.Config(L.niveau)
    if not cfg then return ToutRetirer(lanceur) end
    -- Le Mode Ermite Limace s'est arrete (fin, chakra, mort, changement de
    -- personnage) : ses limaces tombent avec lui.
    if cfg.mode_requis and not lanceur.LimaceErmite_Active then return ToutRetirer(lanceur) end

    -- Les porteurs partis, morts ou changes de personnage tombent d'abord.
    for i = #L.file, 1, -1 do
        local p = L.file[i]
        if not PorteurValide(p, L.perso[p]) then
            Retirer(lanceur, p)
            if Lanceurs[lanceur] ~= L then return end
        end
    end

    -- Chaque limace vit `duree_limace` secondes depuis SA pose, puis se detache.
    local duree = tonumber(cfg.duree_limace) or 0
    if duree > 0 then
        for i = #L.file, 1, -1 do
            local p = L.file[i]
            if CurTime() - (L.pose[p] or L.debut) >= duree then
                Retirer(lanceur, p)
                if Lanceurs[lanceur] ~= L then return end
            end
        end
    end

    local n = #L.file + (L.propre and 1 or 0)
    local cout = (tonumber(cfg.chakra_par_limace) or 0) * n
    if cout > 0 and not ARK_TryConsumeChakra(lanceur, cout) then return ToutRetirer(lanceur, true) end

    local soin = tonumber(cfg.soin_porteur) or 0
    if soin <= 0 then return end
    -- Le soin passe par des hooks (ARK_PreHealReceive) : l'etat est reverifie
    -- apres chaque porteur, il a pu tomber entre deux.
    local i = 1
    while L.file[i] do
        local p = L.file[i]
        if IsValid(p) and p:Alive() then ARK_AddHP(p, soin, lanceur) end
        if Lanceurs[lanceur] ~= L then return end
        i = i + 1
    end
    if L.propre and IsValid(lanceur) and lanceur:Alive() then ARK_AddHP(lanceur, soin, lanceur) end
end

-- ── LA POSE ───────────────────────────────────────────────────────────────
local function Utilisable(p)
    return IsValid(p) and p:IsPlayer() and p:Alive() and not p:InVehicle()
        and not (ARK_EstModeStaff and ARK_EstModeStaff(p))
end

--- Le joueur vise, ou nil. Boite de largeur `hitbox`, arretee par les murs.
local function Viser(lanceur, cfg)
    local portee = tonumber(cfg.portee) or 0
    if portee <= 0 then return end
    local h = math.max(0, tonumber(cfg.hitbox) or 0)
    local depart = lanceur:EyePos()
    local fin = depart + lanceur:GetAimVector() * portee
    local tr
    if h > 0 then
        tr = util.TraceHull({ start = depart, endpos = fin, filter = lanceur, mask = MASK_SHOT,
            mins = Vector(-h, -h, -h), maxs = Vector(h, h, h) })
    else
        tr = util.TraceLine({ start = depart, endpos = fin, filter = lanceur, mask = MASK_SHOT })
    end
    local cible = tr.Entity
    if not tr.Hit or not Utilisable(cible) or cible == lanceur then return end
    return cible
end

local function Poser(lanceur, cible, cfg, niveau)
    local L = Lanceurs[lanceur]
    if not L then
        L = { file = {}, perso = {}, pose = {}, propre = false, persoLanceur = Perso(lanceur), niveau = niveau,
              debut = CurTime(), timer = NomTimer(lanceur:EntIndex()) }
        Lanceurs[lanceur] = L
        timer.Create(L.timer, math.max(0.1, tonumber(cfg.intervalle) or 1), 0, function()
            ARK_KATSUYU.Tick(lanceur)
            -- Le lanceur a pu partir pendant le tour : le timer ne lui survit pas.
            if not Lanceurs[lanceur] then timer.Remove(L.timer) end
        end)
        ARK_StartDuration(lanceur, JID, SUB_JUTSU_TREE[JID].name, 1, cfg.couleur_hud, true)
    end
    L.niveau = niveau

    -- La plus ancienne tombe pour faire la place : la suivante arrive aussitot,
    -- la limace du lanceur ne tombe donc pas avec elle.
    local max = math.max(1, math.floor(tonumber(cfg.max_limaces) or 1))
    while #L.file >= max do Retirer(lanceur, L.file[1], true) end

    L.file[#L.file + 1] = cible
    L.perso[cible] = Perso(cible)
    L.pose[cible] = CurTime()
    Porteur[cible] = lanceur
    MarquerPorteur(cible, true)

    -- Sa propre limace, si son epaule est libre (il peut porter celle d'un autre).
    local nouvellePropre = false
    if not L.propre and Porteur[lanceur] == nil then
        nouvellePropre = true
        L.propre = true
        Porteur[lanceur] = lanceur
        MarquerPorteur(lanceur, true)
    end

    MontrerDivision(lanceur, cible, nouvellePropre)
    if ARK_ANIM and ARK_ANIM.Play and cfg.anim_pose then
        local duree = ARK_ANIM:Play(lanceur, cfg.anim_pose)
        if duree and duree > 0 then lanceur.Ark_AnimLocked = CurTime() + duree end
    end
end

ARK_JUTSU_HANDLER[JID] = function(lanceur)
    if not Utilisable(lanceur) then return end
    if lanceur:GetNWBool("IsMudrasActive", false) or lanceur:GetNWBool("Ark_BlockActions", false)
        or (ARK_CC and ARK_CC.IsBlocked and ARK_CC.IsBlocked(lanceur, "jutsu")) then return end
    local niveau = ARK_GetSubJutsuLevel(lanceur, JID)
    if not niveau or niveau <= 0 then return end
    local cfg = ARK_KATSUYU.Config(niveau)
    if not cfg then return end
    if cfg.mode_requis and not lanceur.LimaceErmite_Active then
        lanceur:ChatPrint("[Katsuyu] Il faut être en Mode Ermite Limace.")
        return
    end

    -- Une visee ratee ou refusee ne coute rien.
    local cible = Viser(lanceur, cfg)
    if not cible then return end
    local tenant = Porteur[cible]
    -- Reprendre sa limace : gratuit, et meme pendant la recharge.
    if tenant == lanceur then
        Retirer(lanceur, cible)
        return
    end
    if ARK_IsOnCooldown(lanceur, JID) then return end
    if tenant ~= nil then
        lanceur:ChatPrint("[Katsuyu] Ce joueur porte déjà une limace.")
        return
    end

    if not ARK_TryConsumeChakra(lanceur, cfg.chakra_cost) then return end
    ARK_SetJutsuCooldown(lanceur, JID, cfg.cooldown)
    Poser(lanceur, cible, cfg, niveau)
end

-- ── NETTOYAGE ─────────────────────────────────────────────────────────────
--- Tout ce qui concerne p : la limace qu'il porte, et toutes celles qu'il a
--- posees. Mort, deconnexion, changement de personnage.
function ARK_KATSUYU.Oublier(p)
    local auteur = Porteur[p]
    if auteur ~= nil and auteur ~= p then Retirer(auteur, p) end
    ToutRetirer(p)
    if Porteur[p] == nil then MarquerPorteur(p, false) end
end

function ARK_KATSUYU.Clear()
    local liste = {}
    for lanceur in pairs(Lanceurs) do liste[#liste + 1] = lanceur end
    for _, lanceur in ipairs(liste) do ToutRetirer(lanceur) end
    for p in pairs(Porteur) do Porteur[p] = nil; MarquerPorteur(p, false) end
end

hook.Add("PlayerDeath", "KatsuyuSymbiose_Mort", function(p) ARK_KATSUYU.Oublier(p) end)
hook.Add("PlayerDisconnected", "KatsuyuSymbiose_Deco", function(p) ARK_KATSUYU.Oublier(p) end)
hook.Add("ARK_OnCharacterSelected", "KatsuyuSymbiose_Perso", function(p) ARK_KATSUYU.Oublier(p) end)
hook.Add("PostCleanupMap", "KatsuyuSymbiose_Carte", function() ARK_KATSUYU.Clear() end)


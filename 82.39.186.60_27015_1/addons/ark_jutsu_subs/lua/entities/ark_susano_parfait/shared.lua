-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ark_susano_parfait/shared.lua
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

ENT.Type      = "anim"
ENT.Base      = "base_gmodentity"
ENT.PrintName = "Susanoo Parfait"
ENT.Model     = "models/slayn/arkaia/arkaia_perfectsusanoo/arkaia_perfectsusanoo.mdl"

if SERVER then
    util.PrecacheModel(ENT.Model)
end

-- Les 14 séquences du modèle. La durée listée ici n'est qu'un REPLI : au
-- spawn on interroge SequenceDuration, qui fait autorité (« spawn » tourne à
-- 24 images/s et non 30, s'y fier de tête donnerait un raccord faux).
--
-- `loop` dit si la séquence boucle d'elle-même. Une séquence qui ne boucle
-- pas et qu'on laisse jouer se fige sur sa dernière image : c'est nous qui
-- devons décider ce qui vient après, à la seconde près.
ENT.SEQ = {
    idle    = { name = "idle",     dur = 2.27, loop = true  },
    run     = { name = "run_base", dur = 1.33, loop = true  },
    guard   = { name = "guard",    dur = 2.13, loop = false },
    spawn   = { name = "spawn",    dur = 2.46, loop = false },
    despawn = { name = "dispawn",  dur = 2.00, loop = false },
    jump    = { name = "jump",     dur = 0.67, loop = false },
    land    = { name = "land",     dur = 0.73, loop = false },
}

-- L'enchainement du clic gauche. Quatre coups, du plus vif au plus lourd :
-- attaque5 est la plus courte (0,83 s), elle sert de reprise ; attaque2 est
-- la plus longue (1,80 s), elle finit.
ENT.COMBO = {
    { name = "attaque1", dur = 1.33 },
    { name = "attaque3", dur = 1.40 },
    { name = "attaque5", dur = 0.83 },
    { name = "attaque2", dur = 1.80 },
}

-- Les trois techniques de la touche E, en rotation.
ENT.SKILLS = {
    { name = "skill1", dur = 1.67 },
    { name = "skill2", dur = 1.20 },
    { name = "skill3", dur = 1.57 },
}

-- Décalage vertical du modèle, répliqué : le SetPos serveur et le rendu
-- client doivent lire la même valeur, sinon le porteur voit son Susano à une
-- hauteur et les autres joueurs à une autre.
if SERVER then
    CreateConVar("ark_susano_parfait_z", "-12",
        bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED),
        "Decalage vertical du Susanoo Parfait, en unites", -128, 128)

    -- Taille du colosse. Repliquee pour que le rendu client et la position
    -- serveur restent d'accord.
    CreateConVar("ark_susano_parfait_scale", "1.6",
        bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED),
        "Echelle du Susanoo Parfait", 0.5, 6)

    -- Vitesse de lecture des boucles au repos et en course. Les ailes
    -- battaient trop vite a la vitesse nominale du modele.
    CreateConVar("ark_susano_parfait_animrate", "0.7",
        bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED),
        "Vitesse des animations de repos du Susanoo Parfait", 0.2, 2)
end

function ENT:ArkScale()
    local cv = GetConVar("ark_susano_parfait_scale")
    return cv and cv:GetFloat() or 1.6
end

function ENT:ArkAnimRate()
    local cv = GetConVar("ark_susano_parfait_animrate")
    return cv and cv:GetFloat() or 0.7
end

-- Battement d'ailes. Émis par l'ENTITÉ et non par le porteur : le son suit
-- ainsi le colosse, et il s'arrête net avec lui.
ENT.SND_WINGS = "ark_sound/uchiha/arkaia_susano_ailes.wav"

if SERVER then
    util.PrecacheSound(ENT.SND_WINGS)

    -- Intervalle entre deux battements, et portée. Réglables en jeu : le
    -- rythme juste dépend de la longueur réelle du fichier, qu'on ne connaît
    -- qu'à l'oreille.
    CreateConVar("ark_susano_parfait_wing_delay", "1.15",
        bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED),
        "Secondes entre deux battements d'ailes du Susanoo Parfait", 0.2, 6)
    CreateConVar("ark_susano_parfait_wing_level", "95",
        bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED),
        "Portee du battement d'ailes du Susanoo Parfait", 50, 160)
end

-- ── Inclinaison dans les virages ───────────────────────────────────────
--
-- Un colosse qui vole ne pivote pas à plat comme une tourelle : il s'incline
-- du côté où il part et se penche en avant quand il accélère. C'est ce qui
-- fait la différence entre « un modèle qui suit le joueur » et « quelque
-- chose qui se pilote ».
--
-- Calculée des DEUX côtés à partir de la vélocité plutôt que répliquée : la
-- valeur est déterministe, et un NWFloat de plus par frame pour de la pure
-- cosmétique serait du réseau gaspillé.
local BANK_MAX   = 22    -- roulis maximum, en degrés
local PITCH_MAX  = 10    -- inclinaison avant maximum
local BANK_REF   = 520   -- vitesse à laquelle l'inclinaison est pleine
local BANK_SMOOTH = 3.5  -- plus bas = plus mou

function ENT:ArkComputeLean(owner)
    if not IsValid(owner) then return 0, 0 end

    -- EyeAngles, jamais GetAngles : sur un joueur DISTANT, le client renvoie
    -- 0 pour GetAngles().y — et pour GetNetworkAngles().y aussi (mesuré en
    -- jeu : get=0 / net=0 / eye=243.3). Le repère de calcul était donc les
    -- axes du monde au lieu de ceux du porteur, et l'inclinaison partait dans
    -- la mauvaise direction pour tout le monde sauf le porteur lui-même.
    local yaw = Angle(0, owner:EyeAngles().y, 0)

    -- La vitesse est mesurée sur le DÉPLACEMENT RÉEL du colosse, pas lue sur
    -- le porteur.
    --
    -- owner:GetVelocity() n'est exact que pour le serveur et pour le joueur
    -- local : côté client, celle d'un joueur DISTANT est approximée et tombe
    -- souvent à zéro. L'inclinaison valait donc ~0 pour tous les autres, et
    -- ils voyaient un colosse qui ne penchait jamais — alors que son porteur,
    -- lui, le voyait s'incliner correctement.
    --
    -- Un écart de position divisé par le temps écoulé est juste partout, quel
    -- que soit le réalm et quel que soit le spectateur.
    local now = CurTime()
    local pos = self:GetPos()
    local dt  = now - (self._leanLast or 0)

    local vel = self._leanVel or vector_origin
    if self._leanPos and dt > 0.0001 then
        vel = (pos - self._leanPos) / dt
    end
    self._leanPos  = pos
    self._leanLast = now
    self._leanVel  = vel

    local lateral = vel:Dot(yaw:Right())
    local forward = vel:Dot(yaw:Forward())

    -- Roulis inversé : on s'incline VERS l'intérieur du virage.
    local bank  = -math.Clamp(lateral / BANK_REF, -1, 1) * BANK_MAX
    local pitch = -math.Clamp(forward / BANK_REF, -1, 1) * PITCH_MAX

    local k = math.Clamp(FrameTime() * BANK_SMOOTH, 0, 1)
    self._bank  = Lerp(k, self._bank or 0, bank)
    self._pitch = Lerp(k, self._pitch or 0, pitch)

    return self._pitch, self._bank
end

function ENT:ArkZOffset()
    local cv = GetConVar("ark_susano_parfait_z")
    return cv and cv:GetFloat() or -12
end


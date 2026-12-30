-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_ms_awaken.lua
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

--
-- Éveil du Mangekyou, plan caméra.
--
-- La caméra part de la vue de jeu, tourne autour du joueur jusqu'à venir
-- face à lui, se rapproche de ses yeux, puis revient à la vue de jeu — le
-- tout en fondu aux deux bouts, jamais de coupe sèche (ARK_CINE).
--
-- Les yeux restent clos pendant tout le mouvement : c'est le serveur qui les
-- tient fermés (NWFloat Ark_MSAwaken_Until, lu par le pilote de flex dans
-- cl_characters_ui). Ils s'ouvrent d'un coup à l'expiration, à l'instant même
-- où le handler du MS pose le son et la pupille.

if not CLIENT then return end

-- Le plan, en deux temps. Le premier amène la caméra devant le visage, le
-- second la laisse serrée sur les yeux pendant l'ouverture.
local SWEEP_START  = 215   -- degrés derrière le joueur au départ
local DIST_START   = 155
local DIST_REVEAL  = 34    -- serré sur le visage à l'ouverture
local DIST_END     = 30    -- pousse encore un peu pendant la révélation
local FOV_START    = 82
local FOV_REVEAL   = 45
local FOV_END      = 42

-- LA POUSSÉE SE FAIT AU DÉBUT DE LA RÉVÉLATION, PAS SUR TOUTE SA DURÉE.
-- Le plan reste maintenant deux secondes sur les yeux ouverts : étaler le
-- rapprochement sur tout ce temps donnerait un zoom mou et interminable. On
-- pousse sur le premier tiers, puis on TIENT — c'est le maintien qui laisse
-- regarder la pupille, pas le mouvement.
local POUSSEE = 0.34

local function Smooth(t)
    t = math.Clamp(t, 0, 1)
    return t * t * (3 - 2 * t)
end

net.Receive("ARK_MS_Awaken", function()
    local dur    = net.ReadFloat()
    local reveal = net.ReadFloat()
    if not dur or dur <= 0 then return end
    if not ARK_CINE or not ARK_CINE.Play then return end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    -- Cap figé au départ : sinon l'orbite suivrait la souris et le joueur
    -- pourrait faire tourner son propre plan en bougeant la vue.
    local yaw = ply:EyeAngles().y

    -- Fraction du plan à laquelle la caméra est en face.
    local rev = math.Clamp(reveal / dur, 0.05, 0.95)

    ARK_CINE.Play({
        duration = dur,
        blendIn  = 0.45,

        -- LE RETOUR SE FAIT DANS UN CLIGNEMENT, PAS DANS UN FONDU DE CAMÉRA.
        -- On voyait la caméra repartir du visage vers l'épaule : un trajet, et
        -- donc une machinerie. Les paupières se ferment sur l'œil ouvert et se
        -- rouvrent sur le jeu ; le raccord tombe dans le noir et personne ne le
        -- voit. Le plan d'éveil finit sur un œil : le geste va de soi.
        --
        -- Le fondu de caméra reste, très court, comme filet — si le clignement
        -- ne partait pas (changement de carte, mort), le retour resterait doux
        -- au lieu de couper net.
        blendOut = 0.22,
        blink    = 0.55,

        shot = function(p, t)
            -- EyePos suit la tête : le cadre reste sur les yeux même si le
            -- joueur se déplace pendant le plan.
            local eye = p:EyePos()

            local sweep, dist, fov
            if t <= rev then
                -- Approche : on contourne le joueur en se rapprochant.
                local k = Smooth(t / rev)
                sweep = Lerp(k, SWEEP_START, 0)
                dist  = Lerp(k, DIST_START, DIST_REVEAL)
                fov   = Lerp(k, FOV_START, FOV_REVEAL)
            else
                -- Révélation : face au visage, léger appui vers l'avant, puis
                -- on tient le cadre le temps qu'on voie l'œil.
                local k = Smooth(math.Clamp((t - rev) / ((1 - rev) * POUSSEE), 0, 1))
                sweep = 0
                dist  = Lerp(k, DIST_REVEAL, DIST_END)
                fov   = Lerp(k, FOV_REVEAL, FOV_END)
            end

            local ang    = Angle(0, yaw + sweep, 0)
            local origin = eye + ang:Forward() * dist

            -- Regard toujours porté sur les yeux.
            return origin, (eye - origin):Angle(), fov
        end,
    })
end)


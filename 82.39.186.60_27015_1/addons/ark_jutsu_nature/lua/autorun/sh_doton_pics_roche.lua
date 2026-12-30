-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/autorun/sh_doton_pics_roche.lua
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
-- PICS DE ROCHE : CE QUE LE SERVEUR ET LES CLIENTS CALCULENT A L'IDENTIQUE.
--
-- Le serveur ne pose plus aucun pic ni aucune poussiere : il envoie UN message
-- par lancer (depart, direction, vitesse, nombre, delai, portee, graine) et
-- chaque client refait la trajectoire. Pour que les pics tombent aux memes
-- endroits des deux cotes, le decoupage en pas vit ICI, une seule fois :
-- serveur (degats) et client (visuel) appellent le meme `Plan`.
--
-- Avant (jusqu'au 18/11/2026) : un prop_dynamic + un info_particle_system par
-- pic, cree puis supprime par le serveur, ~640 entites reseau par lancer de
-- niveau 5, chacune envoyee a tout le PVS. Voir sv : doton_pics_roche.lua.

if SERVER then AddCSLuaFile() end

ARK_PICS_ROCHE = ARK_PICS_ROCHE or {}
local PR = ARK_PICS_ROCHE

PR.NET_LANCER = "ArkDotonPics_Lancer"
PR.NET_ARRET  = "ArkDotonPics_Arret"

-- Le pic : meme modele, meme echelle, meme vie qu'avant.
PR.PIC_MODELE  = "models/arkaia/slayn/742/doton_ganchuso.mdl"
PR.PIC_ECHELLE = 0.55
PR.PIC_VIE     = 0.8

-- Les poussieres : memes systemes aux memes points. Ce sont des salves
-- instantanees (emit_instantaneously, vie <= 0,75 s, relu dans les .pcf) :
-- elles s'eteignent seules, comme sous l'ancienne entite.
PR.FX_DEPART   = "arkaia_dust_conquer_settle_2"   -- au lancer, 16 u sous le depart
PR.FX_TRAINEE  = "arkaia_dust_conquer_settle_2"   -- a chaque pic, 16 u sous le pas
PR.FX_IMPACT   = "arkaia_dust_conquer_ring_2"     -- a l'impact, 10 u sous le point
PR.FX_DZ_PAS    = -16
PR.FX_DZ_IMPACT = -10

PR.TRAIL_STEP_UNITS = 68     -- un pic des que 68 u sont parcourues depuis le dernier
PR.DT               = 0.02   -- un pas au plus toutes les 0,02 s, un par tick au plus
PR.DEMI_HULL        = 10     -- boite du projectile : 20 u de cote
PR.DIST_ENVOI       = 3000   -- au-dela du segment parcouru, un joueur ne recoit rien

-- Le message. Vitesse, portee et delai partent en ENTIERS (u/s, u, ms), et le
-- serveur calcule avec ces memes entiers : les deux cotes decoupent la
-- trajectoire avec exactement les memes nombres.
PR.BITS_GRAINE  = 16
PR.BITS_NOMBRE  = 8
PR.BITS_VITESSE = 16
PR.BITS_PORTEE  = 16
PR.BITS_DELAI   = 10      -- millisecondes, 0,4 s au plus
PR.BITS_PAS     = 12
PR.BITS_FRAC    = 16      -- fraction du pas a l'impact : 41 u / 65535, sous le millieme

function PR.Entier(x, bits)
    x = math.floor((tonumber(x) or 0) + 0.5)
    local maxi = 2 ^ bits - 1
    if x < 0 then return 0 elseif x > maxi then return maxi end
    return x
end

-- Duree reelle d'un pas : le serveur avance un pas par tick des que 0,02 s se
-- sont ecoulees. Au tick 30 (prod) c'est donc UN PAS PAR TICK (33 ms), pas
-- 50 par seconde : c'etait deja le cas avec les anciens timer.Create a 0,02.
function PR.PeriodePas()
    local ti = engine and engine.TickInterval and engine.TickInterval() or PR.DT
    if not ti or ti <= 0 then return PR.DT end
    return math.ceil(PR.DT / ti - 1e-6) * ti
end

-- Depart du projectile i, en secondes apres le lancer : celui d'indice i part
-- au premier tick ou (i - 1) x delai est ecoule, le premier au tick qui suit
-- le lancer (l'ancien timer.Simple(0)). Le client s'en sert pour tomber sur
-- les memes ticks que le serveur.
function PR.DepartProjectile(i, delai)
    local ti = engine and engine.TickInterval and engine.TickInterval() or PR.DT
    if not ti or ti <= 0 then ti = PR.DT end
    local ticks = math.ceil((i - 1) * delai / ti - 1e-6)
    if ticks < 1 then ticks = 1 end
    return ticks * ti
end

-- Le decoupage d'un projectile, identique au pas a pas d'origine :
--   pas    : longueur d'un pas (vitesse x 0,02)
--   n      : dernier pas joue (le suivant atteindrait la portee : fin)
--   pic[k] : true si le pas k pose un pic (cumul >= 68 u, puis remise a zero)
--   traine : liste croissante de ces pas
-- Le resultat ne depend que de (vitesse, portee) : un cache par couple.
local CACHE = {}
function PR.Plan(vitesse, portee)
    local cle = vitesse .. ":" .. portee
    local p = CACHE[cle]
    if p then return p end

    local pas = vitesse * PR.DT
    p = { pas = pas, n = 0, pic = {}, traine = {} }
    if pas > 0 then
        local parcouru, depuis = 0, 0
        local k = 0
        while true do
            local suivant = parcouru + pas
            if suivant >= portee then break end
            k = k + 1
            parcouru = suivant
            depuis = depuis + pas
            if depuis >= PR.TRAIL_STEP_UNITS then
                depuis = 0
                p.pic[k] = true
                p.traine[#p.traine + 1] = k
            end
            if k >= 4000 then break end   -- garde : 12 bits de pas sur le reseau
        end
        p.n = k
    end
    CACHE[cle] = p
    return p
end


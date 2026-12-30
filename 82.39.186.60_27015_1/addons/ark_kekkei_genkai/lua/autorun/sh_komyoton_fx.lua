-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/sh_komyoton_fx.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- KOMYOTON : RENDU (socle partagé).
--
-- Le rendu du Komyoton (plumes, ailes, phénix de lumière) est dessiné côté
-- client. Le serveur ne fait qu'annoncer les événements par UN message,
-- ARK_Komyoton_FX, qui porte un code d'opération. Chaque technique enregistre
-- son récepteur dans ARK_KOMYO_FX.Recepteurs[op] (fichiers komyoton/cl_k*.lua).
--
-- Les états portés par un joueur (ailes de l'Envol, forme du Phénix) ne passent
-- PAS par ce message : le client les lit sur les variables réseau
-- (ARK_FxScan), ce qui couvre aussi les joueurs qui arrivent en cours d'effet.
-- La zone de la Pluie se recrée à chaque vague chez qui ne l'a pas encore.
--
-- Boucle client : un Think et un PostDrawTranslucentRenderables qui sortent
-- tout de suite quand aucune scène, particule ou plume libre n'est vivante.

AddCSLuaFile()

-- socle (moteur, plumes) puis techniques : les techniques s'enregistrent dans
-- ARK_KOMYO_FX.Recepteurs, qui doit exister avant leur inclusion
local SOCLE = {
    "komyoton/cl_komyo_moteur.lua",
    "komyoton/cl_komyo_plumes.lua",
}
local TECHNIQUES = {
    "komyoton/cl_k1_plume.lua",
    "komyoton/cl_k2_envol.lua",
    "komyoton/cl_k3_tranchantes.lua",
    "komyoton/cl_k4_pluie.lua",
    "komyoton/cl_k5_phenix.lua",
}

ARK_KOMYO_FX = ARK_KOMYO_FX or {}
local FX = ARK_KOMYO_FX

FX.BITS = 5
FX.OP = {
    K1_IMPACT = 2,      -- plume plantée (décor, ennemi, allié)
    K1_MARQUE = 7,      -- marque de lumière posée (silhouette révélée ou plume plantée)
    K1_GARDE = 8,       -- plume gardienne : bouclier de lumière sur un allié
    K1_BRISE = 9,       -- le bouclier cède
    K1_ECLAT = 10,      -- une marque éclate
    K2_BATTEMENT = 11,  -- Envol : un battement d'ailes
    K2_RETOMBEE = 12,   -- Envol : l'onde de retombée
    K3_LANCE = 13,      -- Ailes Tranchantes : un croissant part (simulé chez chaque client)
    K3_TOUCHE = 14,     -- Ailes Tranchantes : un croissant frappe ou soigne
    K4_VAGUE = 15,      -- Pluie de Plumes : une vague (crée la zone chez qui ne l'a pas)
    K5_ONDE = 16,       -- Phénix : battement qui frappe sous l'oiseau
    K5_PIQUE = 17,      -- Phénix : l'explosion du piqué
    VOL = 18,           -- au lanceur seul : paramètres du vol à prédire (Envol, Phénix)
}

if SERVER then
    for _, f in ipairs(SOCLE) do AddCSLuaFile(f) end
    for _, f in ipairs(TECHNIQUES) do AddCSLuaFile(f) end
    util.AddNetworkString("ARK_Komyoton_FX")

    -- Envoie un événement visuel. ecrire() écrit la charge ; pos : PVS de ce point
    -- (nil = à tous). Un seul envoi par événement (ARK_NET_GUARD compte les appels).
    function FX.Envoyer(op, pos, ecrire)
        net.Start("ARK_Komyoton_FX")
        net.WriteUInt(op, FX.BITS)
        if ecrire then ecrire() end
        if pos then net.SendPVS(pos) else net.Broadcast() end
    end
    -- même chose vers des destinataires précis (joueur, liste ou RecipientFilter)
    function FX.EnvoyerA(op, dest, ecrire)
        net.Start("ARK_Komyoton_FX")
        net.WriteUInt(op, FX.BITS)
        if ecrire then ecrire() end
        net.Send(dest)
    end
    return
end

for _, f in ipairs(SOCLE) do include(f) end
local K, A = ARK_KOMYO, ARK_KOMYO_PLUMES

FX.Recepteurs = FX.Recepteurs or {}
net.Receive("ARK_Komyoton_FX", function()
    local op = net.ReadUInt(FX.BITS)
    local f = FX.Recepteurs[op]
    if f then f() end
end)

-- Scènes actives : { Maj = function(self, t, dt) -> false pour finir, Dessiner = function(self, t), Fin? }
FX.Scenes = FX.Scenes or {}
function FX.Ajouter(sc) FX.Scenes[#FX.Scenes + 1] = sc end

-- distance au carré entre l'œil et un point (cull des scènes lointaines)
function FX.Loin(p, dist)
    local e = K.Oeil()
    local dx, dy, dz = p.x - e.x, p.y - e.y, p.z - e.z
    return dx * dx + dy * dy + dz * dz > dist * dist
end

-- position d'un os, id d'os mis en cache par (entité, modèle) ; écrit dans out. nil si absent.
local cacheOs = setmetatable({}, { __mode = "k" })
function FX.Os(ent, nom, out)
    local mdl = ent:GetModel()
    local c = cacheOs[ent]
    if not c or c.mdl ~= mdl then c = { mdl = mdl } cacheOs[ent] = c end
    local id = c[nom]
    if id == nil then
        id = ent:LookupBone(nom) or false
        c[nom] = id
    end
    if not id then return nil end
    local m = ent:GetBoneMatrix(id)
    if not m then return nil end
    local p = m:GetTranslation()
    out.x, out.y, out.z = p.x, p.y, p.z
    return out
end

-- repère horizontal d'un joueur (avant, droite) écrit dans F, R
function FX.Repere(ply, F, R)
    local y = math.rad(ply:EyeAngles().y)
    F.x, F.y, F.z = math.cos(y), math.sin(y), 0
    R.x, R.y, R.z = math.sin(y), -math.cos(y), 0
end

-- nombre d'émissions à faire cette image pour une cadence (par objet o, clé cle)
function FX.Cadence(o, cle, dt, parSec)
    local acc = o._acc
    if not acc then acc = {} o._acc = acc end
    local v = (acc[cle] or 0) + dt * parSec
    local n = math.floor(v)
    acc[cle] = v - n
    return n
end

-- Effets persistants (états lus sur le réseau : K2, zone K3) : chaque module
-- s'inscrit une fois et lève son drapeau tant qu'il a quelque chose à faire.
FX.Persistants = FX.Persistants or {}
FX.PersistantsActifs = FX.PersistantsActifs or {}
function FX.Persistant(nom, maj, dessiner) FX.Persistants[nom] = { Maj = maj, Dessiner = dessiner } end
function FX.Activer(nom, oui) FX.PersistantsActifs[nom] = oui and true or nil end

local function Actif() return FX.Scenes[1] ~= nil or K.Actif() or A.Actif() or next(FX.PersistantsActifs) ~= nil end

hook.Add("Think", "ARK_Komyoton_FX_Maj", function()
    if not Actif() then return end
    local t, dt = CurTime(), FrameTime()
    local S = FX.Scenes
    for i = #S, 1, -1 do
        local sc = S[i]
        if sc:Maj(t, dt) == false then
            table.remove(S, i)
            if sc.Fin then sc:Fin() end
        end
    end
    for nom in pairs(FX.PersistantsActifs) do
        local m = FX.Persistants[nom]
        if m and m.Maj then m.Maj(t, dt) end
    end
    A.MajLibres(dt)
    K.Maj()
end)

hook.Add("PostDrawTranslucentRenderables", "ARK_Komyoton_FX_Rendu", function(depth, sky)
    if depth or sky then return end
    if not Actif() then return end
    local t = CurTime()
    local S = FX.Scenes
    for i = 1, #S do
        local sc = S[i]
        if sc.Dessiner then sc:Dessiner(t) end
    end
    for nom in pairs(FX.PersistantsActifs) do
        local m = FX.Persistants[nom]
        if m and m.Dessiner then m.Dessiner(t) end
    end
    A.DessinerLibres()
    K.Dessiner()
end)

for _, f in ipairs(TECHNIQUES) do include(f) end


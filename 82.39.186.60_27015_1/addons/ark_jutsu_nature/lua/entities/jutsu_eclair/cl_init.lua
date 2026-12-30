-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/entities/jutsu_eclair/cl_init.lua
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

include("shared.lua")

local PFX_CLOUD = "arkaia_ranton_bigcloud"

local CLOUD_RING_RADIUS_FALLBACK = 240
local CLOUD_RING_COUNT = 5

hook.Add("InitPostEntity", "JutsuEclair_CLPrecache", function()
    if game.PrecacheParticleSystem then
        game.PrecacheParticleSystem(PFX_CLOUD)
    end
end)

function ENT:Initialize()
    self._raiton_cloud_hosts = {}

    local function attach_at_local(local_pos)
        local host = ClientsideModel("models/hunter/plates/plate1x1.mdl", RENDERGROUP_OTHER)
        if not IsValid(host) then return end
        host:SetNoDraw(true)
        host:DrawShadow(false)
        host:SetParent(self)
        host:SetLocalPos(local_pos)
        host:SetLocalAngles(angle_zero)
        ParticleEffectAttach(PFX_CLOUD, PATTACH_ABSORIGIN_FOLLOW, host, 0)
        self._raiton_cloud_hosts[#self._raiton_cloud_hosts + 1] = host
    end

    local ring = self:GetNW2Int("EclairCloudRing", CLOUD_RING_RADIUS_FALLBACK)
    for i = 1, CLOUD_RING_COUNT do
        local a = (i - 1) / CLOUD_RING_COUNT * math.pi * 2
        attach_at_local(Vector(math.cos(a) * ring, math.sin(a) * ring, 0))
    end
end

function ENT:OnRemove()
    local h = self._raiton_cloud_hosts
    if not h then return end
    for _, e in ipairs(h) do
        if IsValid(e) then e:Remove() end
    end
    self._raiton_cloud_hosts = nil
end

function ENT:Draw()
end


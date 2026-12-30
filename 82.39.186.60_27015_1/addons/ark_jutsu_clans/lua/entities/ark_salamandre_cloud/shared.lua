-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/ark_salamandre_cloud/shared.lua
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

ENT.Base = "base_anim"
ENT.Type = "anim"
ENT.PrintName = "Nuage de Poison"
ENT.Author = "Arkaia"
ENT.Category = "Arkaia | Salamandre"
ENT.Spawnable = false

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "Duration")
    self:NetworkVar("Bool", 0, "IsActive")
    -- Le lanceur, porte explicitement : c'est lui qui choisit la fumee que
    -- chaque client affiche (voir StartClientParticles).
    self:NetworkVar("Entity", 0, "Lanceur")
end

if CLIENT then
    -- CULL DISTANCE (OPTIMISATION.md §5). Le .pcf declare une distance de rendu
    -- de 100000 : sans ce garde, un client a 5000 unites simulait, TRIAIT et
    -- rendait quand meme les ~250 sprites translucides du nuage.
    local CULL_DIST_SQR = 2000 * 2000

    -- Le lanceur voit un voile qui colle a son corps (sphere de 70 u, 30
    -- particules/s), les autres le vrai nuage (spheres de 180 et 225 u, 50/s x2).
    -- La variante « lanceur » d'origine reprenait le volume du nuage avec une
    -- alpha de 8 : ~250 grands sprites a plat qui s'empilaient sous sa camera a la
    -- troisieme personne, il ne voyait plus rien (report du 19/10/2026).
    local FX_LANCEUR = "arkaia_cloud_salamandre_player_invocation_2"
    local FX_AUTRES  = "arkaia_cloud_salamandre_2"

    -- Lanceur : la variable dediee, sinon le proprietaire, sinon le parent (le
    -- nuage est pose sur lui). nil tant qu'aucun n'est encore connu.
    function ENT:LanceurConnu()
        local l = self:GetLanceur()
        if IsValid(l) then return l end
        l = self:GetOwner()
        if IsValid(l) then return l end
        l = self:GetParent()
        if IsValid(l) and l:IsPlayer() then return l end
    end

    function ENT:StopClientParticles()
        if IsValid(self.Particle) then
            self.Particle:StopEmissionAndDestroyImmediately()
            self.Particle = nil
        end
    end

    function ENT:StartClientParticles()
        -- Deja en vie : surtout ne pas recreer. L'ancienne version detruisait et
        -- recreait systematiquement, ce qui produisait un cycle
        -- create/destroy/create par nuage et par client au moment du spawn.
        if IsValid(self.Particle) then return end

        -- Lanceur pas encore connu : on attend le prochain sondage plutot que de
        -- figer le mauvais nuage (le nuage dense, chez le lanceur lui-meme).
        local lanceur = self:LanceurConnu()
        if not lanceur then return end
        local sName = (lanceur == LocalPlayer()) and FX_LANCEUR or FX_AUTRES

        self.Particle = CreateParticleSystem(self, sName, PATTACH_ABSORIGIN_FOLLOW)
    end

    -- Sondage 5 Hz, source de verite UNIQUE : la NetworkVar IsActive.
    -- Remplace l'ancien couple net + timer qui pouvait desynchroniser les deux
    -- cotes et emettait un message reseau redondant avec la variable repliquee.
    function ENT:Think()
        if CurTime() < (self.NextFxCheck or 0) then return end
        self.NextFxCheck = CurTime() + 0.2

        local lp = LocalPlayer()
        local wanted = self:GetIsActive() and IsValid(lp)
            and lp:EyePos():DistToSqr(self:GetPos()) <= CULL_DIST_SQR

        if wanted then
            self:StartClientParticles()
        else
            self:StopClientParticles()
        end
    end

    -- Conserve pour compatibilite : d'anciens appels peuvent subsister ailleurs.
    function ENT:UpdateClientParticles(isActive)
        if isActive then self:StartClientParticles() else self:StopClientParticles() end
    end
end


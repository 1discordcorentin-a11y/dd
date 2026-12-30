-- oink.industries
-- lua source: addons/ark_ermite_limace/lua/entities/ark_ermite_katsuyu.lua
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

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Katsuyu"
ENT.Spawnable = false
ENT.AutomaticFrameAdvance = true
ENT.ArkDamageableSummon = true
ENT.ArkFxApresApparition = true

local MODELE = "models/slayn/arkaia/arkaia_ermite_01/summonslug/katsuyu.mdl"

if CLIENT then
    function ENT:Draw() self:DrawModel() end
    return
end

function ENT:Initialize()
    self:SetModel(MODELE)
    self:SetMoveType(MOVETYPE_NONE)
    self:SetSolid(SOLID_BBOX)

    self:SetCollisionBounds(Vector(-95, -24, 0), Vector(120, 24, 52))
    self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
    local cfg = self.Cfg or {}
    self:SetMaxHealth(cfg.pv or 300)
    self:SetHealth(cfg.pv or 300)
    self:Jouer("idle", true)
    self:SetNoDraw(true)
    timer.Simple(cfg.cache or 0.15, function() if IsValid(self) then self:SetNoDraw(false) end end)
    self.Fin = CurTime() + (cfg.vie or 40)
    self.Vus = {}
    self.ProchainScan = CurTime()
    self.Rustling = CurTime()
    self:NextThink(CurTime())
end

-- Invocation frappable (ArkDamageableSummon) : le core et d'autres techniques appellent :Alive() sur
-- toute cible de ce type (sub_crocs_dores, ARK_FindSummonInFront). Sans elle : erreur Lua.
function ENT:Alive() return not self.Mort and self:Health() > 0 end

-- Retrait par n'importe quel chemin (fin normale, nettoyage de carte, staff) : la boucle d'effet chez les
-- clients et la barre de duree du lanceur partent avec Katsuyu.
function ENT:OnRemove()
    if self.IdFx and ARK_ERMITE and ARK_ERMITE.NET_FX then
        net.Start(ARK_ERMITE.NET_FX) net.WriteUInt(3, 2) net.WriteUInt(self.IdFx, 16) net.Broadcast()
    end
    if self.Jid and IsValid(self.Lanceur) and ARK_StopDuration then ARK_StopDuration(self.Lanceur, self.Jid) end
end

function ENT:Jouer(nom, boucle)
    local seq = self:LookupSequence(nom)
    if seq and seq >= 0 then
        self:ResetSequence(seq)
        self:SetCycle(0)
        self:SetPlaybackRate(1)
        self.FinSeq = not boucle and (CurTime() + self:SequenceDuration(seq)) or nil
        if boucle then self.DebutIdle = CurTime() end
    end
end

function ENT:OnTakeDamage(dmg)
    if self.Mort then return end
    local att = dmg:GetAttacker()
    if IsValid(self.Lanceur) and (att == self.Lanceur or (ARK_ERMITE.LimaceAllie and ARK_ERMITE.LimaceAllie(self.Lanceur, att))) then return end
    self:SetHealth(self:Health() - dmg:GetDamage())
    if self:Health() <= 0 then
        self.Mort = true
        if self.SurFin then self.SurFin(self, "detruite") end
        return
    end
    if not self.FinSeq then self:Jouer("coup_" .. math.random(3), false) end
end

function ENT:Think()
    local cfg, t = self.Cfg or {}, CurTime()
    if self.Mort then return end
    if t >= self.Fin or not IsValid(self.Lanceur) or not self.Lanceur:Alive() then
        self.Mort = true
        if self.SurFin then self.SurFin(self, t >= self.Fin and "fin" or "lanceur") end
        return
    end
    if self.FinSeq and t >= self.FinSeq then self.FinSeq = nil self:Jouer("idle", true) end

    if not self.FinSeq and self.DebutIdle and self.SurRustling then
        local c = (t - self.DebutIdle) % 12
        local avant = (self.DernierCycle or c)
        for _, n in ipairs(cfg.t_rustling or {}) do
            if (avant < n and c >= n) then self.SurRustling(self) end
        end
        self.DernierCycle = c
    end
    if t >= self.ProchainScan then
        self.ProchainScan = t + (cfg.periode or 0.5)
        local centre = self:GetPos()
        for _, e in ipairs(ents.FindInSphere(centre, cfg.rayon or 210)) do
            if IsValid(e) and e:IsPlayer() and e:Alive() and not self.Vus[e] and math.abs(e:GetPos().z - centre.z) <= (cfg.hauteur or 210) then
                if e == self.Lanceur or (ARK_InteractionInterdite and ARK_InteractionInterdite(self.Lanceur, e)) then   -- 20/12 : ni un joueur interdit

                elseif ARK_ERMITE.LimaceAllie(self.Lanceur, e) then
                    self.Vus[e] = true
                    if self.SurAllie then self.SurAllie(self, e) end
                elseif cfg.ennemis ~= false and not (ARK_AlliesProteges and ARK_AlliesProteges(self.Lanceur, e)) then   -- 20/12 : escouade d'un autre village
                    self.Vus[e] = true
                    if self.SurEnnemi then self.SurEnnemi(self, e) end
                end
            end
        end
    end
    self:NextThink(t + 0.05)
    return true
end


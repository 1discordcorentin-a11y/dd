-- oink.industries
-- lua source: addons/ark_ermite_commun/lua/entities/ark_inv_corps_cible.lua
-- Zone de corps frappable d'une invocation pilotable (Grand Aoda...) - 12/12/2026.
-- La bete n'est dessinee que chez les clients : sans elle, frapper sa tete ou son corps ne touchait rien, seul le pilote
-- cache au centre des anneaux prenait les coups. Cette boite invisible suit un os de la bete (moteur
-- _invocation_pilotable.lua, D.corps_cible) ; un coup recu est renvoye sur le pilote, qui le paie sur la reserve de PV.
-- Les joueurs la traversent ; le pilote ne la touche pas (proprietaire).
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Corps d'invocation"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OTHER
-- route CombatDamage:Apply et les poings vers OnTakeDamage (ARK_TryDamageSummon)
ENT.ArkDamageableSummon = true

function ENT:Alive()
    local p = self:GetOwner()
    return IsValid(p) and p:Alive()
end

if CLIENT then
    function ENT:Draw() end
    return
end

function ENT:Initialize()
    self:SetModel("models/hunter/blocks/cube025x025x025.mdl")
    self:DrawShadow(false)
    self:SetNoDraw(true)
    self:SetMoveType(MOVETYPE_NONE)
    self:SetSolid(SOLID_BBOX)
    local r = self.ArkInvRayon or 60
    self:SetCollisionBounds(Vector(-r, -r, -r), Vector(r, r, r))
    self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
    self:SetHealth(1000000)
    self.ArkCoups = {}
end

function ENT:OnTakeDamage(dmg)
    local pilote = self:GetOwner()
    if not IsValid(pilote) then return 0 end
    local att = dmg:GetAttacker()
    if att == pilote then return 0 end
    local n = dmg:GetDamage()
    if n <= 0 then return 0 end
    -- une meme attaque qui couvre plusieurs zones (ou le pilote et une zone) ne paie qu'une fois
    local coups = pilote.ArkInvCorpsCoups or {}
    pilote.ArkInvCorpsCoups = coups
    local cle = IsValid(att) and att or game.GetWorld()
    if (coups[cle] or 0) > CurTime() then return 0 end
    coups[cle] = CurTime() + 0.15
    if CombatDamage and CombatDamage.Apply then
        CombatDamage:Apply(pilote, n, "physical", IsValid(att) and att or nil)
    else
        local d = DamageInfo()
        d:SetDamage(n)
        d:SetAttacker(IsValid(att) and att or self)
        d:SetInflictor(self)
        pilote:TakeDamageInfo(d)
    end
    return 0
end


-- oink.industries
-- lua source: addons/lp_gofast/lua/entities/lp_gofast_palette.lua
--[[-------------------------------------------------------------------------
    lp_gofast_palette : la marchandise au point de récupération (créée par le contrat) — v3
    Palette zgo2 + les blocs restants (zgo2_weedblock), empilés dessus (nombre : NW2Int « LPBlocs »).
    E : un équipier prend un bloc dans ses mains ; un agent en service saisit ce qui reste.
---------------------------------------------------------------------------]]
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Marchandise"
ENT.Spawnable = false

function ENT:Initialize()
    local cfg = LPGoFast.Config
    self:SetModel(LPGoFast.Modele(cfg.ModelePalette, cfg.ModelePaletteSecours))
    if SERVER then
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetUseType(SIMPLE_USE)
        local ph = self:GetPhysicsObject()
        if IsValid(ph) then ph:EnableMotion(false) end
    end
end

if SERVER then
    function ENT:Use(ply)
        if IsValid(ply) and ply:IsPlayer() then LPGoFast.PrendrePalette(ply, self) end
    end
    return
end

-- les blocs restants, en piles de 3 × 2 sur la palette (dessinés côté client avec un seul modèle)
local bloc
function ENT:Draw()
    self:DrawModel()
    local n = self:GetNW2Int("LPBlocs", 0)
    if n <= 0 or EyePos():DistToSqr(self:GetPos()) > 2500 ^ 2 then return end
    local cfg = LPGoFast.Config
    if not IsValid(bloc) then
        bloc = ClientsideModel(LPGoFast.Modele(cfg.ModeleBloc, cfg.ModeleBlocSecours), RENDERGROUP_OPAQUE)
        if not IsValid(bloc) then return end
        bloc:SetNoDraw(true)
    end
    local pos, ang = self:GetPos(), self:GetAngles()
    local top = self:OBBMaxs().z
    local mn, mx = bloc:OBBMins(), bloc:OBBMaxs()
    local lx, ly, lz = mx.x - mn.x + 1, mx.y - mn.y + 1, mx.z - mn.z
    local f, r, u = ang:Forward(), ang:Right(), ang:Up()
    for i = 0, n - 1 do
        local col, rang, etage = i % 3, math.floor(i / 3) % 2, math.floor(i / 6)
        local p = pos + u * (top - mn.z + etage * lz) + f * ((col - 1) * lx) + r * ((rang - 0.5) * ly)
        bloc:SetPos(p)
        bloc:SetAngles(ang)
        bloc:SetupBones()
        bloc:DrawModel()
    end
end


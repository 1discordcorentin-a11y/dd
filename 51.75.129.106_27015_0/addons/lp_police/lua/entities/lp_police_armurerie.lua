-- oink.industries
-- lua source: addons/lp_police/lua/entities/lp_police_armurerie.lua
--[[-------------------------------------------------------------------------
    lp_police : armurerie du commissariat (lp_police_armurerie_poser) et arsenal du RAID
    (lp_police_arsenal_poser) : même entité, NW2String « LPType » = "police" ou "raid" (posé avant Spawn).
    v1.12 (05/11/2026) : l'armurerie du commissariat est un PNJ policier debout (l'armurier,
    Config.Dotation.Armurerie.Modele) ; v1.14.4 : l'arsenal du RAID est un PNJ en tenue du RAID (ModeleRaid,
    "auto" = modèle du métier DarkRP du RAID), caisse de munitions seulement si aucun modèle n'est trouvé.
    E par un agent autorisé : fenêtre des armes de service (débloquées par le grade), munitions
    (type et quantité au choix), gilet de service, objets de l'arsenal.
    PNJ : animation d'attente, Think toutes les 0,1 s (comme l'officier de garde). Caisse : aucun Think utile.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Armurerie"
ENT.Category = "Liberty Paris"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.AutomaticFrameAdvance = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

local CAISSE = "models/items/ammocrate_smg1.mdl"

local function config()
    return LPPolice and LPPolice.Config.Dotation and LPPolice.Config.Dotation.Armurerie or {}
end

-- PNJ = modèle de joueur (squelette humain) : on le reconnaît à sa séquence d'attente
function ENT:EstPNJ()
    local s = self:LookupSequence("idle_all_01")
    return s ~= nil and s >= 0
end

function ENT:Animer()
    if not self:EstPNJ() then return end
    self:ResetSequence(self:LookupSequence("idle_all_01"))
    self:SetPlaybackRate(1)
end

-- premier modèle (.mdl) d'une liste de tenues, quelle que soit sa structure (groupes, sous-tables)
local function premierModele(t, prof)
    if (prof or 0) > 4 then return nil end
    if isstring(t) then return (string.EndsWith(string.lower(t), ".mdl") and util.IsValidModel(t)) and t or nil end
    if not istable(t) then return nil end
    for _, v in ipairs(t) do
        local m = premierModele(v, (prof or 0) + 1)
        if m and util.IsValidModel(m) then return m end
    end
    for _, k in ipairs({ "modeles", "models", "liste", "Modeles", "model", "modele" }) do
        local m = premierModele(t[k], (prof or 0) + 1)
        if m and util.IsValidModel(m) then return m end
    end
end

-- tenue du RAID (v1.14.4) : 1. chemin de la config ; 2. modèle du métier DarkRP « … RAID » (Opérateur avant Chef) ;
-- 3. vestiaire RAID de lp_tenues ; 4. modèle de l'armurier de police (PNJ quand même) ; 5. caisse.
local function modeleRaid(A)
    local m = A.ModeleRaid
    if isstring(m) and m ~= "auto" and util.IsValidModel(m) then return m, "config" end
    local metiers = {}
    for _, job in pairs(RPExtraTeams or {}) do
        local nom = string.lower(job.name or "")
        if string.find(nom, "raid", 1, true) then metiers[#metiers + 1] = job end
    end
    table.sort(metiers, function(a, b)
        local ca, cb = string.find(string.lower(a.name), "chef", 1, true) and 1 or 0, string.find(string.lower(b.name), "chef", 1, true) and 1 or 0
        if ca ~= cb then return ca < cb end
        return (a.team or 0) < (b.team or 0)
    end)
    for _, job in ipairs(metiers) do
        local mj = premierModele(job.model)
        if mj then return mj, "métier " .. job.name end
    end
    local vestiaire = LPTenues and LPTenues.Armoires and LPTenues.Armoires.raid
    local mv = premierModele(vestiaire)
    if mv then return mv, "vestiaire lp_tenues" end
    if A.Modele and util.IsValidModel(A.Modele) then return A.Modele, "armurier de police (aucune tenue RAID trouvée)" end
    return CAISSE, "caisse (aucun modèle trouvé)"
end

if SERVER then
    function ENT:Initialize()
        local A = config()
        local raid = self:GetNW2String("LPType", "police") == "raid"
        local mdl, source
        if raid then mdl, source = modeleRaid(A) else mdl = A.Modele or CAISSE end
        if not util.IsValidModel(mdl) then mdl = CAISSE end
        if raid then print("[lp_police] arsenal du RAID : modèle " .. mdl .. " (" .. tostring(source) .. ")") end
        self:SetModel(mdl)
        self.LPPNJ = self:EstPNJ()
        if self.LPPNJ then
            self:SetMoveType(MOVETYPE_NONE)
            self:SetSolid(SOLID_BBOX)
            self:SetCollisionBounds(Vector(-14, -14, 0), Vector(14, 14, 72))
            self:Animer()
        else
            self:PhysicsInit(SOLID_VPHYSICS)
            self:SetMoveType(MOVETYPE_NONE)
            self:SetSolid(SOLID_VPHYSICS)
            local phys = self:GetPhysicsObject()
            if IsValid(phys) then phys:EnableMotion(false) end
        end
        self:SetUseType(SIMPLE_USE)
    end

    function ENT:Think()
        if not self.LPPNJ then
            self:NextThink(CurTime() + 2)
            return true
        end
        self:NextThink(CurTime() + 0.1)
        return true
    end

    -- caisse : couvercle ouvert puis refermé ; PNJ : rien
    function ENT:Ouvrir()
        if self.LPPNJ then return end
        local s = self:LookupSequence("Open")
        if not s or s < 0 then return end
        self:ResetSequence(s)
        timer.Create("LPPolice.Armurerie." .. self:EntIndex(), 1.5, 1, function()
            if not IsValid(self) then return end
            local f = self:LookupSequence("Close")
            if f and f >= 0 then self:ResetSequence(f) end
        end)
    end

    function ENT:Use(activator)
        if LPPolice and LPPolice.Dotation and LPPolice.Dotation.Ouvrir then LPPolice.Dotation.Ouvrir(activator, self) end
    end

    function ENT:CanTool() return false end
    function ENT:OnTakeDamage() end
else
    local DIST = 200 * 200
    function ENT:Initialize() self:Animer() end

    function ENT:Draw()
        self:DrawModel()
        if EyePos():DistToSqr(self:GetPos()) > DIST then return end
        if LPInv and LPInv.DessinerEtiquette then
            if self:GetNW2String("LPType", "police") == "raid" then
                LPInv.DessinerEtiquette(self, "Arsenal du RAID", "E : armes, munitions, gilet, grenades")
            else
                LPInv.DessinerEtiquette(self, "Armurier", "E : armes de service, munitions, gilet")
            end
        end
    end
end


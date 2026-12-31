-- oink.industries
-- lua source: addons/feu_vert_complet/lua/entities/fva_servante.lua
AddCSLuaFile()

ENT.Base = "fva_base"
ENT.PrintName = "Servante à outils"
ENT.Category = "Feu Vert"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.IconOverride = "entities/fva_servante.png"
ENT.Modele = "models/feu_vert_atelier/servante.mdl"

local C = FVA.Config.Servante

function ENT:Etat()
    return string.format( "%d places par mécanicien · rangement personnel", C.Places )
end

if SERVER then
    local function NomArme( cls )
        local w = weapons.Get( cls )
        return w and w.PrintName or cls
    end

    local function Interdite( ply, cls )
        if C.Interdites[cls] then return true end
        local metier = RPExtraTeams and RPExtraTeams[ply:Team()]
        if metier and metier.weapons and table.HasValue( metier.weapons, cls ) then return true end
        local defaut = GAMEMODE and GAMEMODE.Config and GAMEMODE.Config.DefaultWeapons
        return defaut and table.HasValue( defaut, cls ) or false
    end

    function ENT:Creer()
        self.Contenus = {}
    end

    function ENT:Tiroir( ply )
        local id = ply:SteamID64() or "solo"
        self.Contenus[id] = self.Contenus[id] or {}
        return self.Contenus[id]
    end

    function ENT:Actions( ply, liste )
        local tiroir = self:Tiroir( ply )
        local plein = #tiroir >= C.Places
        local arme = ply:GetActiveWeapon()
        if IsValid( arme ) and not Interdite( ply, arme:GetClass() ) then
            liste[#liste + 1] = {
                id = "ranger", texte = "Ranger : " .. NomArme( arme:GetClass() ),
                bloque = plein, detail = plein and "pleine" or string.format( "%d / %d", #tiroir, C.Places ),
            }
        end
        for i, o in ipairs( tiroir ) do
            liste[#liste + 1] = { id = "prendre" .. i, texte = "Prendre : " .. NomArme( o.cls ), detail = ply:HasWeapon( o.cls ) and "déjà en main" or nil, bloque = ply:HasWeapon( o.cls ) }
        end
        if #liste == 0 then
            liste[1] = { id = "vide", texte = "Votre tiroir est vide", detail = "prenez un outil en main pour le ranger", bloque = true }
        end
    end

    function ENT:Action( ply, id )
        local tiroir = self:Tiroir( ply )
        if id == "ranger" then
            local arme = ply:GetActiveWeapon()
            if not IsValid( arme ) or #tiroir >= C.Places then return end
            local cls = arme:GetClass()
            if Interdite( ply, cls ) then return end
            tiroir[#tiroir + 1] = { cls = cls, chargeur = arme:Clip1() }
            ply:StripWeapon( cls )
            self:Son( "items/ammocrate_open.wav", 65 )
        else
            local i = tonumber( string.match( id, "^prendre(%d+)$" ) or "" )
            local o = i and tiroir[i]
            if not o or ply:HasWeapon( o.cls ) then return end
            local arme = FVA.Donner( ply, o.cls )
            if not IsValid( arme ) then return end
            table.remove( tiroir, i )
            if o.chargeur and o.chargeur >= 0 then arme:SetClip1( o.chargeur ) end
            ply:SelectWeapon( o.cls )
            self:Son( "items/ammocrate_close.wav", 65 )
        end
    end
end


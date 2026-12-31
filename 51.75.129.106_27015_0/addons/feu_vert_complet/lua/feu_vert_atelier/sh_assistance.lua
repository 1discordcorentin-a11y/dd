-- oink.industries
-- lua source: addons/feu_vert_complet/lua/feu_vert_atelier/sh_assistance.lua
local ORDRE = { "fva_trousse" }
local RETIRES = { "fva_cric_portable", "fva_cle_roue" }
local HORS_MENU = { "feu_vert_caisse", "feu_vert_roue" }

local function Completer( zones )
    if not zones or not zones[1] then return end
    local liste = zones[1].outils
    for _, cls in ipairs( RETIRES ) do table.RemoveByValue( liste, cls ) end
    for _, cls in ipairs( HORS_MENU ) do table.RemoveByValue( liste, cls ) end
    for _, cls in ipairs( ORDRE ) do
        if not table.HasValue( liste, cls ) then liste[#liste + 1] = cls end
    end
end

local function Integrer()
    if not FeuVert then return end
    for _, cls in ipairs( RETIRES ) do
        if FeuVert.NomsOutils then FeuVert.NomsOutils[cls] = nil end
        if SERVER and FeuVert.Armes then FeuVert.Armes[cls] = nil end
    end
    for cls, o in pairs( FVA.Outils ) do
        if FeuVert.NomsOutils then FeuVert.NomsOutils[cls] = o.nom end
        if SERVER and FeuVert.Armes then FeuVert.Armes[cls] = o.article end
    end
    local master = scripted_ents.GetStored( "feu_vert_master" )
    Completer( master and master.t.FeuVertOutils )
    for _, veh in ipairs( ents.FindByClass( "feu_vert_master" ) ) do Completer( veh.FeuVertOutils ) end
end

hook.Add( "Initialize", "FVA_Assistance", Integrer )
hook.Add( "InitPostEntity", "FVA_Assistance", Integrer )
hook.Add( "OnReloaded", "FVA_Assistance", Integrer )
if GAMEMODE then Integrer() end

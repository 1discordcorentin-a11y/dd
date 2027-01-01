-- oink.industries
-- lua source: lua/autorun/pn_porter.lua
-- « Mettre cette tenue sur moi » : clic droit (menu C) sur un personnage Police Nationale ou BAC.
-- Réservé aux admins : sur un serveur RP, un joueur ne doit pas pouvoir se déguiser en policier.
local MESSAGE = "pn_porter"
local DELAI = 0.5

local function peutPorter( ply, ent )
    return PNTenues.EstTenue( ent ) and not ent:IsPlayer() and ply:IsAdmin()
        and hook.Run( "CanProperty", ply, MESSAGE, ent ) ~= false
end

if SERVER then
    AddCSLuaFile()
    util.AddNetworkString( MESSAGE )

    -- le joueur garde sa tenue quand il réapparaît : ses réglages de modèle suivent ce qu'il porte
    function PNTenues.Retenir( ply )
        local groupes = {}
        for i = 0, ply:GetNumBodyGroups() - 1 do groupes[#groupes + 1] = ply:GetBodygroup( i ) end

        net.Start( MESSAGE )
        net.WriteString( ply:GetModel() )
        net.WriteUInt( ply:GetSkin(), 5 )
        net.WriteString( table.concat( groupes, " " ) )
        net.Send( ply )
    end

    function PNTenues.Porter( ply, ent )
        local tenue = { version = ent:GetSkin() + 1 }
        for cle, n in string.gmatch( ent:GetNWString( "pnChoix" ), "(%w+)=(%d+)" ) do tenue[cle] = tonumber( n ) end

        -- méthode de base : un sélecteur de modèles peut remplacer celle du joueur
        FindMetaTable( "Entity" ).SetModel( ply, ent:GetModel() )
        ply:SetupHands()
        ply:SetSubMaterial()
        ply:SetSkin( ent:GetSkin() )
        for i = 0, ent:GetNumBodyGroups() - 1 do ply:SetBodygroup( i, ent:GetBodygroup( i ) ) end

        ply.pnTenue, ply.pnHautAvant, ply.pnCalotCrs = tenue, nil, ent.pnCalotCrs
        PNTenues.Appliquer( ply, tenue )
        PNTenues.Retenir( ply )
    end

    net.Receive( MESSAGE, function( _, ply )
        local ent = net.ReadEntity()
        if ( ply.pnPorterProchain or 0 ) > CurTime() then return end
        ply.pnPorterProchain = CurTime() + DELAI

        if not ply:Alive() or not properties.CanBeTargeted( ent, ply ) or not peutPorter( ply, ent ) then return end
        PNTenues.Porter( ply, ent )
    end )

    return
end

net.Receive( MESSAGE, function()
    RunConsoleCommand( "cl_playermodel", player_manager.TranslateToPlayerModelName( net.ReadString() ) )
    RunConsoleCommand( "cl_playerskin", net.ReadUInt( 5 ) )
    RunConsoleCommand( "cl_playerbodygroups", net.ReadString() )
end )

properties.Add( MESSAGE, {
    MenuLabel = "Mettre cette tenue sur moi",
    Order = 1,
    MenuIcon = "icon16/user_go.png",
    Filter = function( _, ent, ply ) return IsValid( ent ) and peutPorter( ply, ent ) end,
    Action = function( _, ent )
        net.Start( MESSAGE )
        net.WriteEntity( ent )
        net.SendToServer()
        surface.PlaySound( "items/ammopickup.wav" )
    end,
} )

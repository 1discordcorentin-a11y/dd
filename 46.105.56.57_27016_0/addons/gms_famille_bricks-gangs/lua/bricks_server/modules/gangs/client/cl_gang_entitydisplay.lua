-- oink.industries
-- lua source: addons/gms_famille_bricks-gangs/lua/bricks_server/modules/gangs/client/cl_gang_entitydisplay.lua
local circleSize = 50
-- SUNSET PERF 24/09/2026 : l'anneau etait recalcule a chaque image et pour chaque joueur
-- (DrawArc = 722 triangles et ~1450 tables par appel). Meme centre, rayon et epaisseur
-- qu'avant, mais calcule une seule fois avec 36 segments (roughness 10 degres).
local ringArc
-- SUNSET PERF 21/12/2026 : "meme gang ou gang allie ?" cherche une fois par seconde et par joueur, plus a chaque image
-- (0,14 ms par image pour 18 joueurs, presque toujours pour ne rien dessiner).
local tCouleurs = setmetatable( {}, { __mode = "k" } ) -- [joueur] = couleur de l'anneau, ou false
local tRelire = setmetatable( {}, { __mode = "k" } )   -- [joueur] = quand la rechercher
local function CouleurAnneau( ply )
    local moi = LocalPlayer()
    if( not moi:HasGang() or not IsValid( ply ) or ply == moi ) then return false end

    if( ply:HasGang() and ply:GetGangID() == moi:GetGangID() ) then 
        return BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkGreen
    elseif( BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "associations" ) ) then
        local associationType = moi:GetGangAssociationWith( ply )
        if( associationType ) then 
            return (BRICKS_SERVER.DEVCONFIG.GangAssociationTypes[associationType] or {}).Color
        end
    end
    return false
end

hook.Add( "PostPlayerDraw", "BricksServerHooks_PostPlayerDraw_DrawGangEntityDisplay", function( ply )
    local fNow = RealTime()
    if( (tRelire[ply] or 0) <= fNow ) then
        tRelire[ply] = fNow+1
        tCouleurs[ply] = CouleurAnneau( ply ) or false
    end

    local drawColor = tCouleurs[ply]
    if( not drawColor or not IsValid( ply ) or not ply:Alive() ) then return end
    
    local Distance = LocalPlayer():GetPos():DistToSqr( ply:GetPos() )
    if( Distance > BRICKS_SERVER.CONFIG.GENERAL["3D2D Display Distance"] ) then return end

    cam.Start3D2D( ply:GetPos() + Vector(0, 0, 0.5), ply:GetAngles(), 0.5 )
        local AlphaMulti = 1-(Distance/BRICKS_SERVER.CONFIG.GENERAL["3D2D Display Distance"])
        surface.SetAlphaMultiplier( AlphaMulti )
            -- SUNSET PERF 24/09/2026 : geometrie en cache au lieu de DrawArc (voir en haut du fichier)
            if( not ringArc ) then
                ringArc = BRICKS_SERVER.Func.PrecachedArc( 0, 0, circleSize/1.5, 4, 0, 360, 10 )
            end
            BRICKS_SERVER.Func.DrawCachedArc( ringArc, drawColor )
        surface.SetAlphaMultiplier( 1 )
    cam.End3D2D()
end )

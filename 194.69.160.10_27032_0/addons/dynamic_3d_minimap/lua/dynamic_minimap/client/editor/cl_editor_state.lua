-- oink.industries
-- lua source: addons/dynamic_3d_minimap/lua/dynamic_minimap/client/editor/cl_editor_state.lua
local DM = DynamicMinimap
local Util = DM.Util
local MapData = DM.MapData

DM.Editor = DM.Editor or {}
local Editor = DM.Editor

local UNDO_LIMIT = 24

Editor.State = Editor.State or {
	open           = false,
	mode           = DM.EDITOR_MODE.FACE,
	tool           = DM.TOOL.ROAD,
	doc            = nil,
	baseDoc        = nil,
	dirty          = false,
	saving         = false,
	exitAfterSave  = false,
	saveBaseDoc    = nil,
	saveDoc        = nil,
	saveAck        = false,
	saveRebased    = false,
	selectedFaces  = {},
	faceCount      = 0,
	lastFace       = nil,
	selection      = nil,
	isolate        = false,
	cutaway        = false,
	showPanel      = true,
	showOutliner   = false,
	snap           = 16,
	autoRoad       = false,
	layers         = {},
	undo           = {},
	redo           = {},
	polygonDraft   = nil,
}

local S = Editor.State
local objectIdCounter = 0

local function nextObjectIdentity( list )
	objectIdCounter = objectIdCounter + 1

	local ply = LocalPlayer()
	local identity = "client"

	if IsValid( ply ) then
		identity = tostring( ply:SteamID64() or "0" ) .. ":" .. tostring( ply:UserID() )
	end

	local seed = table.concat( {
		identity,
		game.GetMap(),
		tostring( SysTime() ),
		tostring( objectIdCounter ),
	}, ":" )
	local hash = tonumber( util.CRC( seed ) ) or objectIdCounter
	local id = 100000000 + hash % 1900000000

	while MapData.FindById( list, id ) do
		id = id + 1
		if id > 2000000000 then id = 100000000 end
	end

	return { id = id, uid = string.sub( seed .. ":" .. tostring( hash ), 1, 128 ) }
end

for _, layer in ipairs( DM.LAYER_ORDER ) do
	if S.layers[layer] == nil then S.layers[layer] = true end
end

function Editor.IsOpen() return S.open end
function Editor.GetDoc() return S.doc end
function Editor.IsDirty() return S.dirty end

function Editor.RefreshDirty()
	S.dirty = S.doc ~= nil and not MapData.WireContentEqual( S.doc, S.baseDoc or MapData.GetLive() )
	return S.dirty
end

local function pushUndo()
	if not S.doc then return end

	S.undo[#S.undo + 1] = MapData.Clone( S.doc )
	if #S.undo > UNDO_LIMIT then table.remove( S.undo, 1 ) end

	S.redo = {}
end

Editor.PushUndo = pushUndo

local function invalidateRenderZones()
	DM.Extract.MarkStale()
	if DM.RenderZones and DM.RenderZones.Invalidate then DM.RenderZones.Invalidate() end
end

local function installDoc( doc, markStale )
	S.doc = doc
	MapData.SetDraft( doc )

	if markStale then DM.Extract.MarkStale() end

	Editor.RefreshSelectionMesh()
end

function Editor.Undo()
	if #S.undo == 0 then return end

	local previous = table.remove( S.undo )
	S.redo[#S.redo + 1] = MapData.Clone( S.doc )

	installDoc( previous, true )
	Editor.RefreshDirty()
	Editor.SyncFaceClasses()
end

function Editor.Redo()
	if #S.redo == 0 then return end

	local next_ = table.remove( S.redo )
	S.undo[#S.undo + 1] = MapData.Clone( S.doc )

	installDoc( next_, true )
	Editor.RefreshDirty()
	Editor.SyncFaceClasses()
end

function Editor.SyncFaceClasses()
	local index = DM.Extract.GetIndex()
	if not index or not S.doc then return end

	local roads = S.doc.roads
	for i = 1, #index do
		DM.Extract.RetagRoad( index[i], roads[index[i].id] == true, S.autoRoad )
	end
end

function Editor.ClearFaceSelection()
	S.selectedFaces = {}
	S.faceCount = 0
	S.lastFace = nil

	if Editor.ClearHighlightCache then Editor.ClearHighlightCache() end
	if Editor.RefreshSelectionMesh then Editor.RefreshSelectionMesh() end
end

function Editor.SelectFace( rec, add )
	if not rec then return end

	if add == false then
		if S.selectedFaces[rec.id] then
			S.selectedFaces[rec.id] = nil
			S.faceCount = S.faceCount - 1
			Editor.MarkSelectionDirty( true )
		end
		return
	end

	if not S.selectedFaces[rec.id] then
		S.selectedFaces[rec.id] = rec
		S.faceCount = S.faceCount + 1
		S.lastFace = rec
		Editor.MarkSelectionDirty( false )
	end
end

function Editor.IsFaceSelected( id )
	return S.selectedFaces[id] ~= nil
end

function Editor.GetSelectedFaceCount() return S.faceCount end

function Editor.SelectObject( kind, obj )
	S.selection = obj and { kind = kind, obj = obj } or nil
	hook.Run( "DynamicMinimapEditorSelection", S.selection )
end

function Editor.ToggleObject( kind, obj )
	if not obj then
		Editor.SelectObject( nil, nil )
		return
	end

	if S.selection and S.selection.obj == obj then
		Editor.SelectObject( nil, nil )
		return
	end

	Editor.SelectObject( kind, obj )
end

function Editor.ToggleFace( rec )
	if not rec then return end
	Editor.SelectFace( rec, not S.selectedFaces[rec.id] )
end

function Editor.GetSelection() return S.selection end

local function eachSelectedFace( fn )
	for id, rec in pairs( S.selectedFaces ) do
		fn( id, rec )
	end
end

Editor.EachSelectedFace = eachSelectedFace

function Editor.SetSelectionRoad( isRoad )
	if S.faceCount == 0 then return end

	pushUndo()

	eachSelectedFace( function( id, rec )
		S.doc.roads[id] = isRoad or nil
		DM.Extract.RetagRoad( rec, isRoad, S.autoRoad )
	end )

	S.dirty = true
	DM.Msg( ( isRoad and "tagged " or "cleared " ), S.faceCount, " road faces" )
end

function Editor.AutoDetectRoads()
	local index = DM.Extract.GetIndex()
	if not index then return 0 end

	pushUndo()

	local tagged = 0

	for i = 1, #index do
		local rec = index[i]

		if rec.nz >= 0.7 then
			for _, pattern in ipairs( DM.Extract.RoadMaterials ) do
				if string.find( rec.mat, pattern, 1, true ) then
					if not S.doc.roads[rec.id] then
						S.doc.roads[rec.id] = true
						DM.Extract.RetagRoad( rec, true, S.autoRoad )
						tagged = tagged + 1
					end
					break
				end
			end
		end
	end

	S.dirty = true
	DM.Msg( "auto-detected ", tagged, " road faces" )
	return tagged
end

function Editor.ClearAllRoads()
	pushUndo()

	local index = DM.Extract.GetIndex()
	S.doc.roads = {}

	if index then
		for i = 1, #index do
			DM.Extract.RetagRoad( index[i], false, S.autoRoad )
		end
	end

	S.dirty = true
end

function Editor.SetSelectionColor( color )
	if S.faceCount == 0 then return end

	pushUndo()
	eachSelectedFace( function( id )
		S.doc.faceColors[id] = Util.CopyColor( color )
	end )

	S.dirty = true
end

function Editor.ClearSelectionColor()
	if S.faceCount == 0 then return end

	pushUndo()
	eachSelectedFace( function( id )
		S.doc.faceColors[id] = nil
		S.doc.faceTints[id] = nil
	end )

	S.dirty = true
end

function Editor.TintSelection( delta )
	if S.faceCount == 0 then return end

	pushUndo()
	eachSelectedFace( function( id )
		local current = S.doc.faceTints[id] or 0
		local value = Util.Clamp( current + delta, -0.9, 0.9 )
		S.doc.faceTints[id] = ( math.abs( value ) < 0.01 ) and nil or value
	end )

	S.dirty = true
end

function Editor.HideSelection()
	if S.faceCount == 0 then return end

	pushUndo()
	eachSelectedFace( function( id )
		S.doc.hidden[id] = true
	end )

	local count = S.faceCount
	Editor.ClearFaceSelection()

	S.dirty = true
	DM.Msg( "excluded ", count, " faces from the minimap" )
end

local function spawnPosition( requestedPos )
	if requestedPos then return Util.CopyVector( requestedPos ) end

	if Editor.GetPlacementWorldPos then
		local view = Editor.GetView()

		if view then
			return Editor.GetPlacementWorldPos(
				view.x + view.w * 0.5,
				view.y + view.h * 0.5
			)
		end
	end

	return nil
end

function Editor.AddObject( kind, requestedPos, requestedShape )
	if not S.doc then return nil end
	if kind == DM.OBJ.ZONE and requestedShape == "polygon" then
		Editor.BeginPolygonZone( requestedPos )
		return nil
	end

	local pos = spawnPosition( requestedPos )
	if not pos then return nil end
	pushUndo()

	if kind == DM.OBJ.ZONE then
		local half = Vector( 128, 128, 96 )
		local theme = DM.Themes.GetActive()
		local identity = nextObjectIdentity( S.doc.zones )
		local shape = MapData.NormalizeZoneShape( requestedShape )

		local zone = {
			id     = identity.id,
			uid    = identity.uid,
			name   = "",
			mins   = pos - half + Vector( 0, 0, half.z ),
			maxs   = pos + half + Vector( 0, 0, half.z ),
			color  = Util.CopyColor( theme.ui.zone, 52 ),
			label  = true,
			indoor = false,
			shape  = shape,
			points = {},
		}

		S.doc.zones[#S.doc.zones + 1] = zone
		S.dirty = true
		Editor.SelectObject( DM.OBJ.ZONE, zone )
		return zone
	end

	if kind == DM.OBJ.RENDERZONE then
		local half = Vector( 512, 512, 512 )
		local identity = nextObjectIdentity( S.doc.renderZones )

		local zone = {
			id     = identity.id,
			uid    = identity.uid,
			name   = "",
			mins   = pos - half + Vector( 0, 0, half.z ),
			maxs   = pos + half + Vector( 0, 0, half.z ),
			strict = false,
		}

		S.doc.renderZones[#S.doc.renderZones + 1] = zone
		S.dirty = true
		invalidateRenderZones()
		Editor.SelectObject( DM.OBJ.RENDERZONE, zone )
		return zone
	end

	if kind == DM.OBJ.POI then
		local identity = nextObjectIdentity( S.doc.pois )
		local poi = {
			id    = identity.id,
			uid   = identity.uid,
			name  = "",
			pos   = pos + Vector( 0, 0, 8 ),
			color = Util.CopyColor( DM.Themes.GetActive().ui.poi ),
			icon  = "dot",
		}

		S.doc.pois[#S.doc.pois + 1] = poi
		S.dirty = true
		Editor.SelectObject( DM.OBJ.POI, poi )
		return poi
	end

	return nil
end

function Editor.GetPolygonDraft() return S.polygonDraft end
function Editor.IsDrawingPolygon() return S.polygonDraft ~= nil end

function Editor.BeginPolygonZone( requestedPos )
	if not S.doc then return end

	S.polygonDraft = { points = {}, hover = nil }
	S.mode = DM.EDITOR_MODE.OBJECT
	Editor.ClearFaceSelection()
	Editor.SelectObject( nil, nil )

	if requestedPos then
		S.polygonDraft.points[1] = Util.CopyVector( requestedPos )
	end
end

function Editor.CancelPolygonZone()
	S.polygonDraft = nil
end

function Editor.UpdatePolygonPreview( pos, closeTarget )
	if not S.polygonDraft then return end
	S.polygonDraft.hover = pos and Util.CopyVector( pos ) or nil
	S.polygonDraft.closeTarget = closeTarget == true
end

function Editor.IsPolygonCloseTarget( view, px, py )
	local draft = S.polygonDraft
	if not draft or #draft.points < 3 or not view or not view.projector then return false end

	local firstX, firstY, visible = Util.Project( view.projector, draft.points[1] )
	return visible and ( firstX - px ) ^ 2 + ( firstY - py ) ^ 2 <= 18 ^ 2
end

local function finishPolygonZone()
	local draft = S.polygonDraft
	if not draft or #draft.points < 3 or not S.doc then return false end

	local minX, minY, minZ = math.huge, math.huge, math.huge
	local maxX, maxY, maxZ = -math.huge, -math.huge, -math.huge

	for _, point in ipairs( draft.points ) do
		minX, minY, minZ = math.min( minX, point.x ), math.min( minY, point.y ),
			math.min( minZ, point.z )
		maxX, maxY, maxZ = math.max( maxX, point.x ), math.max( maxY, point.y ),
			math.max( maxZ, point.z )
	end

	local baseZ = minZ - 8
	local identity = nextObjectIdentity( S.doc.zones )
	local zone = {
		id     = identity.id,
		uid    = identity.uid,
		name   = DM.L( "Overlay zone" ) .. " " .. ( #S.doc.zones + 1 ),
		mins   = Vector( minX, minY, baseZ ),
		maxs   = Vector( maxX, maxY, maxZ + 192 ),
		color  = Util.CopyColor( DM.Themes.GetActive().ui.zone, 52 ),
		label  = true,
		indoor = false,
		shape  = "polygon",
		points = {},
	}

	for index, point in ipairs( draft.points ) do

		zone.points[index] = Util.CopyVector( point )
	end

	pushUndo()
	S.doc.zones[#S.doc.zones + 1] = zone
	S.polygonDraft = nil
	S.dirty = true
	Editor.SelectObject( DM.OBJ.ZONE, zone )
	return true
end

function Editor.PlacePolygonPoint( view, px, py, pos )
	local draft = S.polygonDraft
	if not draft or not pos then return false end

	if Editor.IsPolygonCloseTarget( view, px, py ) then
		return finishPolygonZone()
	end

	local previous = draft.points[#draft.points]
	if previous and previous:DistToSqr( pos ) < 16 then return false end

	draft.points[#draft.points + 1] = Util.CopyVector( pos )
	draft.hover = Util.CopyVector( pos )
	return false
end

function Editor.HideProp( prop )
	if not prop or not S.doc then return end

	pushUndo()
	S.doc.hiddenProps[prop.index] = true
	S.dirty = true

	Editor.SelectObject( nil, nil )
	DM.Msg( "excluded prop ", prop.model, " (#", prop.index, ") from the minimap" )
end

function Editor.DeleteSelection()
	if S.selection then
		local kind, obj = S.selection.kind, S.selection.obj

		if kind == DM.OBJ.PROP then
			Editor.HideProp( obj )
			return
		end

		pushUndo()
		local list =
			kind == DM.OBJ.ZONE and S.doc.zones or
			kind == DM.OBJ.RENDERZONE and S.doc.renderZones or
			S.doc.pois

		for i, candidate in ipairs( list ) do
			if candidate == obj then
				table.remove( list, i )
				break
			end
		end

		if kind == DM.OBJ.RENDERZONE then invalidateRenderZones() end

		Editor.SelectObject( nil, nil )
		S.dirty = true
		return
	end

	if S.faceCount > 0 then
		Editor.HideSelection()
	end
end

function Editor.SetZoneBounds( zone, mins, maxs, sourceMins, sourceMaxs, sourcePoints )
	sourceMins = sourceMins or zone.mins
	sourceMaxs = sourceMaxs or zone.maxs
	sourcePoints = sourcePoints or zone.points

	if sourcePoints and #sourcePoints > 0 then
		local oldWidth = math.max( sourceMaxs.x - sourceMins.x, 0.001 )
		local oldDepth = math.max( sourceMaxs.y - sourceMins.y, 0.001 )
		local width = maxs.x - mins.x
		local depth = maxs.y - mins.y
		local lift = mins.z - sourceMins.z
		local points = {}

		for index, point in ipairs( sourcePoints ) do
			points[index] = Vector(
				mins.x + width * ( ( point.x - sourceMins.x ) / oldWidth ),
				mins.y + depth * ( ( point.y - sourceMins.y ) / oldDepth ),
				point.z + lift
			)
		end

		zone.points = points
	end

	zone.mins, zone.maxs = mins, maxs
end

function Editor.NotifyObjectChanged( kind, obj )
	S.dirty = true

	if kind == DM.OBJ.RENDERZONE then invalidateRenderZones() end
	if kind == DM.OBJ.PROP and obj then Editor.StorePropTransform( obj ) end
end

function Editor.StorePropTransform( prop )
	if not S.doc or not prop then return end

	S.doc.propEdits[prop.index] = {
		pos   = Util.CopyVector( prop.pos ),
		ang   = Angle( prop.ang.p, prop.ang.y, prop.ang.r ),
		scale = prop.scale,
	}

	prop.edited = true
	S.dirty = true
end

function Editor.ResetPropTransform( prop )
	if not S.doc or not prop then return end

	pushUndo()
	S.doc.propEdits[prop.index] = nil
	prop.edited = false
	S.dirty = true
end

function Editor.ClearSelectionMarks()
	if S.faceCount == 0 then return end

	pushUndo()

	eachSelectedFace( function( id, rec )
		S.doc.roads[id] = nil
		S.doc.faceColors[id] = nil
		S.doc.faceTints[id] = nil
		DM.Extract.RetagRoad( rec, false, S.autoRoad )
	end )

	S.dirty = true
	Editor.ClearFaceSelection()
	Editor.SelectObject( nil, nil )
end

function Editor.Save( exitAfterSave )
	if not S.doc or S.saving then return end

	S.saving = true
	S.exitAfterSave = exitAfterSave == true
	S.saveBaseDoc = S.baseDoc and MapData.Clone( S.baseDoc ) or nil
	S.saveDoc = MapData.Clone( S.doc )
	S.saveAck = false
	S.saveRebased = false

	if not MapData.Upload( S.doc ) then
		S.saving = false
		S.exitAfterSave = false
		S.saveBaseDoc = nil
		S.saveDoc = nil
		return
	end

	DM.Msg( "uploading map data: ", MapData.Describe( S.doc ) )
end

function Editor.ShowAll()
	pushUndo()
	S.doc.hidden = {}
	S.doc.hiddenProps = {}
	S.dirty = true
end

function Editor.DuplicateSelection()
	local selection = S.selection
	if not selection or not S.doc then return end

	local kind, obj = selection.kind, selection.obj
	if kind == DM.OBJ.PROP then return end

	pushUndo()

	local offset = Vector( 96, 96, 0 )

	if kind == DM.OBJ.POI then
		local identity = nextObjectIdentity( S.doc.pois )
		local copy = {
			id = identity.id,
			uid = identity.uid,
			name = obj.name ~= "" and ( obj.name .. " copy" ) or "",
			pos = obj.pos + offset,
			color = Util.CopyColor( obj.color ),
			icon = obj.icon,
		}

		S.doc.pois[#S.doc.pois + 1] = copy
		S.dirty = true
		Editor.SelectObject( DM.OBJ.POI, copy )
		return
	end

	local list = kind == DM.OBJ.ZONE and S.doc.zones or S.doc.renderZones
	local identity = nextObjectIdentity( list )

	local copy = {
		id = identity.id,
		uid = identity.uid,
		name = obj.name ~= "" and ( obj.name .. " copy" ) or "",
		mins = obj.mins + offset,
		maxs = obj.maxs + offset,
	}

	if kind == DM.OBJ.ZONE then
		copy.color = Util.CopyColor( obj.color )
		copy.label = obj.label
		copy.indoor = obj.indoor
		copy.shape = MapData.NormalizeZoneShape( obj.shape )
		copy.points = {}

		for pointIndex, point in ipairs( obj.points or {} ) do
			copy.points[pointIndex] = point + offset
		end
	else
		copy.strict = obj.strict
		invalidateRenderZones()
	end

	list[#list + 1] = copy
	S.dirty = true
	Editor.SelectObject( kind, copy )
end

function Editor.Reset()
	S.baseDoc = MapData.Clone( MapData.GetLive() )
	installDoc( MapData.Clone( S.baseDoc ), true )
	S.undo, S.redo = {}, {}
	S.dirty = false
	S.saving = false
	S.exitAfterSave = false
	S.saveBaseDoc = nil
	S.saveDoc = nil
	S.saveAck = false
	S.saveRebased = false
	S.polygonDraft = nil
	Editor.ClearFaceSelection()
	Editor.SelectObject( nil, nil )
	Editor.SyncFaceClasses()
	DM.Msg( "editor reset to the saved document" )
end

function Editor.RequestOpen()
	if S.open then return end

	net.Start( DM.NET.EDITOR_REQUEST )
	net.SendToServer()
end

function Editor.Open()
	if S.open then return end
	if not NikNaks.CurrentMap then
		notification.AddLegacy( DM.L( "The map file could not be read; the editor cannot open." ),
			NOTIFY_ERROR, 6 )
		return
	end

	if DM.Fullscreen.IsOpen() then DM.Fullscreen.Close() end

	DM.Bake.RunJob{
		name  = "editor",
		title = DM.L( "PREPARING EDITOR" ),
		kind  = "fullscreen",
		fn    = function( yielder )
			local doc = MapData.Clone( MapData.GetLive() )
			S.baseDoc = MapData.Clone( doc )

			if not DM.Extract.HasIndex() or DM.Extract.IsStale() then
				DM.Extract.BuildIndex( doc, { autoRoad = false }, function( fraction, status )
					yielder( fraction * 0.55, status )
				end )
			else
				yielder( 0.55, "reusing geometry index" )
			end

			if not DM.Props.IsBuilt( doc ) then
				local worldMins, worldMaxs = DM.Extract.GetWorldBounds()
				DM.Props.Build( doc, DM.Themes.GetActive(), worldMins, worldMaxs,
					DM.Config.Get( "dm_sv_height_invert" ), function( fraction, status )
						yielder( 0.55 + fraction * 0.2, status )
					end )
			else
				yielder( 0.75, "reusing prop index" )
			end

			DM.EditorPick.BuildGrid( function( fraction, status )
				yielder( 0.75 + fraction * 0.2, status )
			end )

			S.doc = doc
			MapData.SetDraft( doc )
			Editor.SyncFaceClasses()

			yielder( 1, "opening" )
		end,
			onDone = function( success )
			if not success then

				S.doc = nil
				MapData.SetDraft( nil )
				return
			end

			S.open = true
			S.dirty = false
			S.saving = false
			S.exitAfterSave = false
			S.saveBaseDoc = nil
			S.saveDoc = nil
			S.saveAck = false
			S.saveRebased = false
			S.polygonDraft = nil
			S.undo, S.redo = {}, {}

			local live = MapData.GetLive()
			if S.baseDoc and live and ( ( S.baseDoc.revision or 0 ) ~= ( live.revision or 0 )
				or not MapData.WireContentEqual( S.baseDoc, live ) ) then
				S.doc = MapData.MergeDocuments( S.baseDoc, S.doc, live )
				S.baseDoc = MapData.Clone( live )
				MapData.SetDraft( S.doc )
				Editor.SyncFaceClasses()
			end

			Editor.ClearFaceSelection()
			Editor.SelectObject( nil, nil )
			Editor.ResetCamera()
			Editor.CreateUI()

			hook.Run( "DynamicMinimapEditorOpened" )
		end,
	}
end

function Editor.Close( force )
	if not S.open then return end

	local discarded = Editor.RefreshDirty()
	if discarded and not force then
		Editor.ConfirmExit()
		return
	end

	if discarded then
		S.doc = MapData.Clone( MapData.GetLive() )
		Editor.SyncFaceClasses()
		DM.Props.Invalidate()
	end

	S.open = false

	Editor.DestroyUI()
	Editor.ReleaseSelectionMesh()
	DM.EditorPick.ReleaseGrid()

	MapData.SetDraft( nil )
	S.doc = nil
	S.baseDoc = nil
	S.saving = false
	S.exitAfterSave = false
	S.saveBaseDoc = nil
	S.saveDoc = nil
	S.saveAck = false
	S.saveRebased = false
	S.polygonDraft = nil
	S.undo, S.redo = {}, {}

	Editor.ClearFaceSelection()
	Editor.SelectObject( nil, nil )

	hook.Run( "DynamicMinimapEditorClosed" )
end

local function collectionForKind( doc, kind )
	if kind == DM.OBJ.ZONE then return "zones", doc.zones end
	if kind == DM.OBJ.RENDERZONE then return "renderZones", doc.renderZones end
	if kind == DM.OBJ.POI then return "pois", doc.pois end
	return nil, nil
end

local function restoreObjectSelection( previous, metadata )
	if not previous then return end
	if previous.kind == DM.OBJ.PROP then
		Editor.SelectObject( previous.kind, previous.obj )
		return
	end

	local name, list = collectionForKind( S.doc, previous.kind )
	if not list then return end

	local id = previous.obj and previous.obj.id
	local renamed = id and metadata.renamed[name][id]
	local object = MapData.FindById( list, renamed or id )
	Editor.SelectObject( previous.kind, object )
end

local function rebaseStack( stack, oldBase, live )
	for i = 1, #stack do
		stack[i] = MapData.MergeDocuments( oldBase, stack[i], live )
	end
end

hook.Add( "DynamicMinimapDataChanged", "dm_editor_collaborative_rebase", function( _, reason )
	if reason ~= "server" or not S.open or not S.doc or not S.baseDoc then return end

	local live = MapData.GetLive()
	if not live then return end
	if ( live.revision or 0 ) == ( S.baseDoc.revision or 0 )
		and MapData.WireContentEqual( live, S.baseDoc ) then return end

	if DM.Gizmo and DM.Gizmo.CancelDrag then DM.Gizmo.CancelDrag() end
	local oldBase = S.baseDoc
	local previousSelection = S.selection
	local hadUnsavedChanges = not MapData.WireContentEqual( S.doc, oldBase )
	local merged, metadata = MapData.MergeDocuments( oldBase, S.doc, live )
	local historyCurrent = live

	if S.saveBaseDoc and S.saveDoc then
		historyCurrent = MapData.MergeDocuments( S.saveDoc, S.saveBaseDoc, live )

		local withSavedChanges = MapData.MergeDocuments( S.saveBaseDoc, S.saveDoc, live )
		if MapData.WireContentEqual( withSavedChanges, live ) then S.saveRebased = true end
	end

	rebaseStack( S.undo, oldBase, historyCurrent )
	rebaseStack( S.redo, oldBase, historyCurrent )

	S.baseDoc = MapData.Clone( live )
	installDoc( merged, true )
	S.dirty = not MapData.WireContentEqual( merged, live )

	Editor.SyncFaceClasses()
	restoreObjectSelection( previousSelection, metadata )

	if DM.Props then DM.Props.Invalidate() end
	if Editor.RebuildOutliner then Editor.RebuildOutliner() end
	if Editor.RebuildProperties then Editor.RebuildProperties() end

	if hadUnsavedChanges and S.dirty then
		notification.AddLegacy( DM.L( "Server changes merged; your unsaved editor work was preserved." ),
			NOTIFY_GENERIC, 5 )
	end

	if S.saveAck and S.saveRebased then
		S.saveBaseDoc = nil
		S.saveDoc = nil
		S.saveAck = false
		S.saveRebased = false
	end

	if S.exitAfterSave and not S.saving and not S.dirty then
		timer.Simple( 0, function()
			if S.open then Editor.Close( true ) end
		end )
	end
end )

hook.Add( "DynamicMinimapSaveResult", "dm_editor_collaborative_save", function( ok )
	if not S.open then return end

	S.saving = false

	if not ok then
		S.exitAfterSave = false
		S.saveBaseDoc = nil
		S.saveDoc = nil
		S.saveAck = false
		S.saveRebased = false
		return
	end

	S.saveAck = true
	if S.saveRebased then
		S.saveBaseDoc = nil
		S.saveDoc = nil
		S.saveAck = false
		S.saveRebased = false
	end

	S.dirty = not S.baseDoc or not MapData.WireContentEqual( S.doc, S.baseDoc )

	if S.exitAfterSave and not S.dirty then
		S.exitAfterSave = false
		timer.Simple( 0, function()
			if S.open then Editor.Close( true ) end
		end )
	end
end )

net.Receive( DM.NET.EDITOR_OPEN, function()

	timer.Simple( 0.25, function() Editor.Open() end )
end )

concommand.Add( "dm_editor", function()
	if S.open then
		Editor.Close()
	else
		Editor.RequestOpen()
	end
end, nil, "Opens the Dynamic 3D Minimap map editor." )

hook.Add( "StartCommand", "dm_editor_freeze", function( ply, cmd )
	if not S.open then return end

	cmd:ClearMovement()
	cmd:ClearButtons()
end )

hook.Add( "HUDShouldDraw", "dm_editor_hidehud", function()
	if S.open then return false end
end )


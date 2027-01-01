-- oink.industries
-- lua source: lua/glide_extra_details/glass_mesh.lua
--[[
    glass detection for vehicle packs

    any material with "glass" in its name counts as glass. if yours doesn't,
    or something shouldn't count, add it from your own addon:

        Glide.ExtraDetailsGlass = Glide.ExtraDetailsGlass or {}
        Glide.ExtraDetailsGlass.SpecialMaterials = Glide.ExtraDetailsGlass.SpecialMaterials or {}
        Glide.ExtraDetailsGlass.IgnoreMaterials = Glide.ExtraDetailsGlass.IgnoreMaterials or {}
        Glide.ExtraDetailsGlass.OverrideBaseNames = Glide.ExtraDetailsGlass.OverrideBaseNames or {}

        -- treat as glass
        Glide.ExtraDetailsGlass.SpecialMaterials["models/my_pack/car/window_clean"] = true

        -- never treat as glass
        Glide.ExtraDetailsGlass.IgnoreMaterials["models/my_pack/car/fake_glass_detail"] = true

        -- only needed if the replacement vmt can't be found on its own
        Glide.ExtraDetailsGlass.OverrideBaseNames["window_clean"] = true

    cracked/broken versions go here, named after the material's file name:

        materials/vehicles/glass/cracked/window_clean.vmt
        materials/vehicles/glass/broken/window_clean.vmt

    window_dirty uses window_dirty.vmt if it exists, then window.vmt, then default.vmt.

    the glass needs a proper uv unwrap for the cracks to show. if all of its
    uvs sit on one spot of the texture it'll just turn a single colour.
]]

local ED = Glide.ExtraDetails

ED.GlassMesh = ED.GlassMesh or {}

local GM = ED.GlassMesh

local SPECIAL_GLASS_MATS = {
    ["models/glide/exid/windows"] = true,
    ["models/glide/exid/vehiclelights_trans"] = true,
    ["models/glide/reshed/wac/c172/c172_t_spec"] = true,
    ["models/left4dead/vehicles/bus_glass"] = true,
    ["models/props_vehicles/thedivision2/vh_van01_unique01_trans"] = true,
    ["models/props_vehicles/thedivision2/vh_van01_unique03_trans"] = true,
    ["vehicle_generic_glasswindows2"] = true
}

local OVERRIDE_BASE_NAMES = {
    ["4carz1024_glass2"] = true,
    ["4carz1024_glass"] = true,
    ["pickup_trucks_glass"] = true,
    ["vehicle_glass2"] = true,
    ["bus_glass"] = true
}

local IGNORE_GLASS_MATS = {
    ["models/left4dead/vehicles/police_cab_city_glass_opaq"] = true,
    ["models/props_vehicles/thedivision2/gn_glass_dirty01"] = true
}

Glide.ExtraDetailsGlass = Glide.ExtraDetailsGlass or {}
Glide.ExtraDetailsGlass.SpecialMaterials = Glide.ExtraDetailsGlass.SpecialMaterials or {}
Glide.ExtraDetailsGlass.IgnoreMaterials = Glide.ExtraDetailsGlass.IgnoreMaterials or {}
Glide.ExtraDetailsGlass.OverrideBaseNames = Glide.ExtraDetailsGlass.OverrideBaseNames or {}

GM.DEFAULT_CRACK = "vehicles/glass/cracked/default"
GM.DEFAULT_BROKEN = "vehicles/glass/broken/default"

local CRACK_FOLDER = "vehicles/glass/cracked/"
local BROKEN_FOLDER = "vehicles/glass/broken/"

local function StripVMT( path )
    if not isstring( path ) then return "" end
    path = string.Trim( path ):gsub( "\\", "/" )
    return ( path:gsub( "%.vmt$", "" ) )
end

local function BaseName( path )
    path = StripVMT( path )
    return path:match( "([^/]+)$" ) or path
end

local function ExtraHas( tableName, key )
    local ext = Glide.ExtraDetailsGlass
    local tbl = istable( ext ) and ext[tableName]
    return istable( tbl ) and tbl[key] == true
end

local function StartsWith( str, prefix )
    return isstring( str ) and isstring( prefix ) and prefix ~= "" and str:sub( 1, #prefix ) == prefix
end

-- returns isGlass, isSpecial
function GM.IsGlassMaterial( clean )
    if clean == "" then return false, false end
    if IGNORE_GLASS_MATS[clean] or ExtraHas( "IgnoreMaterials", clean ) then return false, false end
    if SPECIAL_GLASS_MATS[clean] or ExtraHas( "SpecialMaterials", clean ) then return true, true end

    local low = clean:lower()

    if low:find( "glass", 1, true ) or low:find( "unique_trans", 1, true ) then
        return true, false
    end

    return false, false
end

local materialExists = {}
local replacementBases = {}

local function MaterialExists( path )
    path = StripVMT( path )
    if path == "" then return false end

    if materialExists[path] == nil then
        materialExists[path] = file.Exists( "materials/" .. path .. ".vmt", "GAME" )
    end

    return materialExists[path]
end

local function IsOverrideBase( base )
    return OVERRIDE_BASE_NAMES[base] or ExtraHas( "OverrideBaseNames", base )
end

local function HasReplacement( state, base )
    if not isstring( base ) or base == "" then return nil, false end

    local path = ( state == 1 and CRACK_FOLDER or BROKEN_FOLDER ) .. base
    return path, IsOverrideBase( base ) or MaterialExists( path )
end

local function ReplacementBases( state )
    if replacementBases[state] then return replacementBases[state] end

    local cache = {}

    for base in pairs( OVERRIDE_BASE_NAMES ) do cache[base] = true end

    local ext = Glide.ExtraDetailsGlass

    if istable( ext ) and istable( ext.OverrideBaseNames ) then
        for base, on in pairs( ext.OverrideBaseNames ) do
            if on == true then cache[base] = true end
        end
    end

    local folder = state == 1 and CRACK_FOLDER or BROKEN_FOLDER

    for _, f in ipairs( file.Find( "materials/" .. folder .. "*.vmt", "GAME" ) or {} ) do
        local base = StripVMT( f )
        if base ~= "" then cache[base] = true end
    end

    replacementBases[state] = cache

    return cache
end

-- state 1 = cracked, 2 = broken
function GM.PickReplacement( state, base, rootBase )
    local fallback = state == 1 and GM.DEFAULT_CRACK or GM.DEFAULT_BROKEN
    if not isstring( base ) or base == "" then return fallback end

    local path, ok = HasReplacement( state, base )
    if ok then return path end

    if isstring( rootBase ) and rootBase ~= "" and rootBase ~= base then
        path, ok = HasReplacement( state, rootBase )
        if ok then return path end
    end

    -- longest known name this one starts with
    local best

    for known in pairs( ReplacementBases( state ) ) do
        if known ~= "default" and known ~= base and StartsWith( base, known ) and ( not best or #known > #best ) then
            best = known
        end
    end

    if best then
        path, ok = HasReplacement( state, best )
        if ok then return path end
    end

    return fallback
end

-- returns { { idx, orig, base }, ... }, rootBase
function GM.DetectGlassSubmaterials( ent )
    local mats = ent:GetMaterials()
    if not istable( mats ) or #mats == 0 then return end

    local candidates = {}

    for i, m in ipairs( mats ) do
        local clean = StripVMT( m )
        local isGlass, isSpecial = GM.IsGlassMaterial( clean )

        if isGlass then
            candidates[#candidates + 1] = { idx = i - 1, orig = clean, base = BaseName( clean ), special = isSpecial }
        end
    end

    if #candidates == 0 then return end

    local primary = candidates[1]

    for _, c in ipairs( candidates ) do
        if c.special then primary = c break end
    end

    local rootBase = primary.base

    for _, c in ipairs( candidates ) do
        if c.base ~= "" and c.base ~= rootBase and StartsWith( rootBase, c.base ) and #c.base < #rootBase then
            rootBase = c.base
        end
    end

    local selected = {}

    for _, c in ipairs( candidates ) do
        if c.base == rootBase or StartsWith( c.base, rootBase ) then
            selected[#selected + 1] = { idx = c.idx, orig = c.orig, base = c.base }
        end
    end

    if #selected == 0 then return end

    return selected, rootBase
end

local CHUNK_SIZE = 48

local meshCache = {}

local function BodyMask( ent )
    local body, base = 0, 1

    for _, bg in ipairs( ent:GetBodyGroups() or {} ) do
        body = body + ent:GetBodygroup( bg.id ) * base
        base = base * math.max( bg.num or 1, 1 )
    end

    return body
end

local function NewChunk()
    return { v = {}, n = 0, minX = math.huge, minY = math.huge, minZ = math.huge, maxX = -math.huge, maxY = -math.huge, maxZ = -math.huge }
end

local function AddTriangle( chunk, a, b, c )
    local v = chunk.v
    local i = chunk.n * 9

    v[i + 1], v[i + 2], v[i + 3] = a[1], a[2], a[3]
    v[i + 4], v[i + 5], v[i + 6] = b[1], b[2], b[3]
    v[i + 7], v[i + 8], v[i + 9] = c[1], c[2], c[3]
    chunk.n = chunk.n + 1

    for _, p in ipairs( { a, b, c } ) do
        if p[1] < chunk.minX then chunk.minX = p[1] end
        if p[2] < chunk.minY then chunk.minY = p[2] end
        if p[3] < chunk.minZ then chunk.minZ = p[3] end
        if p[1] > chunk.maxX then chunk.maxX = p[1] end
        if p[2] > chunk.maxY then chunk.maxY = p[2] end
        if p[3] > chunk.maxZ then chunk.maxZ = p[3] end
    end
end

-- vertices are in pose space, some models are stored rotated (l4d ones are 90 degrees off)
local function BoneTransforms( ent, bindPoses )
    if ent.SetupBones then pcall( ent.SetupBones, ent ) end

    local toLocal = Matrix()
    toLocal:SetAngles( ent:GetAngles() )
    toLocal:SetTranslation( ent:GetPos() )
    toLocal = toLocal:GetInverseTR()

    local cache = {}

    return function( bone )
        local m = cache[bone]
        if m ~= nil then return m end

        local boneMatrix = ent:GetBoneMatrix( bone )
        local bind = istable( bindPoses ) and ( bindPoses[bone] or bindPoses[bone + 1] )
        local poseToBone = istable( bind ) and bind.matrix

        if boneMatrix then
            m = toLocal * ( poseToBone and boneMatrix * poseToBone or boneMatrix )
        else
            m = false
        end

        cache[bone] = m

        return m
    end
end

local function MainBone( vertex )
    local best, bestW = 0, -1

    for _, w in ipairs( vertex.weights or {} ) do
        if ( w.weight or 0 ) > bestW then best, bestW = w.bone or 0, w.weight or 0 end
    end

    return best
end

-- reads only the glass out of the .mdl/.vvd/.vtx, util.GetModelMeshes builds the whole model and hitches
local function OpenModelFile( path )
    local f = file.Open( path, "rb", "GAME" )
    if not f then return end

    local size = f:Size()
    local r = {}

    function r.Long( at ) f:Seek( at ) return f:ReadLong() end
    function r.Float( at ) f:Seek( at ) return f:ReadFloat() end
    function r.Short( at ) f:Seek( at ) return f:ReadShort() end
    function r.UShort( at ) f:Seek( at ) return f:ReadUShort() end
    function r.Byte( at ) f:Seek( at ) return f:ReadByte() end
    function r.Ok( at, len ) return at >= 0 and at + ( len or 0 ) <= size end
    function r.Close() f:Close() end

    function r.String( at )
        if not r.Ok( at, 1 ) then return "" end
        f:Seek( at )

        local out = {}

        for _ = 1, 260 do
            local b = f:ReadByte()
            if not b or b == 0 then break end
            out[#out + 1] = string.char( b )
        end

        return table.concat( out )
    end

    return r
end

-- parts (optional): only these bodyparts, { [bodypart] = submodel }
local function ReadGlassMeshes( mdlPath, body, isGlass, parts )
    local base = mdlPath:gsub( "%.mdl$", "" )
    local mdl = OpenModelFile( mdlPath )
    if not mdl then return end

    local vvd = OpenModelFile( base .. ".vvd" )
    local vtx = OpenModelFile( base .. ".dx90.vtx" ) or OpenModelFile( base .. ".vtx" )

    local function Done( ... )
        mdl.Close()
        if vvd then vvd.Close() end
        if vtx then vtx.Close() end
        return ...
    end

    if not vvd or not vtx then return Done() end

    local version = mdl.Long( 4 )
    if mdl.Long( 0 ) ~= 0x54534449 or version < 44 or version > 49 then return Done() end -- "IDST"

    local checksum = mdl.Long( 8 )
    if vvd.Long( 8 ) ~= checksum or vtx.Long( 16 ) ~= checksum then return Done() end

    -- bind poses
    local numBones, boneIndex = mdl.Long( 156 ), mdl.Long( 160 )
    if numBones < 1 or numBones > 256 then return Done() end

    local bindPoses = {}

    for b = 0, numBones - 1 do
        local at = boneIndex + b * 216 + 96 -- mstudiobone_t.poseToBone
        if not mdl.Ok( at, 48 ) then return Done() end

        local rows = {}

        for row = 1, 3 do
            rows[row] = {}
            for col = 1, 4 do rows[row][col] = mdl.Float( at + ( ( row - 1 ) * 4 + col - 1 ) * 4 ) end
        end

        rows[4] = { 0, 0, 0, 1 }
        bindPoses[b] = { matrix = Matrix( rows ) }
    end

    -- material names (skin 0)
    local numTex, texIndex = mdl.Long( 204 ), mdl.Long( 208 )
    local numSkinRef, skinIndex = mdl.Long( 220 ), mdl.Long( 228 )
    if numTex < 1 or numTex > 1024 then return Done() end

    local texNames = {}

    for t = 0, numTex - 1 do
        local at = texIndex + t * 64
        texNames[t] = mdl.String( at + mdl.Long( at ) ):gsub( "\\", "/" ):lower()
    end

    local function MeshMaterial( ref )
        local tex = ref

        if ref >= 0 and ref < numSkinRef and mdl.Ok( skinIndex + ref * 2, 2 ) then
            tex = mdl.Short( skinIndex + ref * 2 )
        end

        return texNames[tex]
    end

    -- vvd, lod 0 (fixups put the vertices in order when lods share them)
    local numFixups, fixupStart, vertStart = vvd.Long( 48 ), vvd.Long( 52 ), vvd.Long( 56 )
    local fixups = {}

    for i = 0, numFixups - 1 do
        local at = fixupStart + i * 12
        if vvd.Long( at ) >= 0 then
            fixups[#fixups + 1] = { src = vvd.Long( at + 4 ), n = vvd.Long( at + 8 ) }
        end
    end

    local function RawIndex( i )
        if #fixups == 0 then return i end

        local acc = 0

        for _, fx in ipairs( fixups ) do
            if i < acc + fx.n then return fx.src + ( i - acc ) end
            acc = acc + fx.n
        end
    end

    local vertCache = {}

    local function Vertex( i )
        local v = vertCache[i]
        if v then return v end

        local raw = RawIndex( i )
        if not raw then return end

        local at = vertStart + raw * 48
        if not vvd.Ok( at, 48 ) then return end

        local weights = {}

        for k = 0, math.min( vvd.Byte( at + 15 ), 3 ) - 1 do
            weights[#weights + 1] = { bone = vvd.Byte( at + 12 + k ), weight = vvd.Float( at + k * 4 ) }
        end

        v = {
            pos = Vector( vvd.Float( at + 16 ), vvd.Float( at + 20 ), vvd.Float( at + 24 ) ),
            u = vvd.Float( at + 40 ),
            v = vvd.Float( at + 44 ),
            weights = weights
        }

        vertCache[i] = v

        return v
    end

    -- vtx strip groups, as triangle lists
    local function StripGroupTris( at, meshVerts, firstVert, out )
        local numVerts, vertOffset = vtx.Long( at ), vtx.Long( at + 4 )
        local numIndices, indexOffset = vtx.Long( at + 8 ), vtx.Long( at + 12 )

        if numVerts < 0 or numIndices < 0 or numIndices % 3 ~= 0 then return false end
        if not vtx.Ok( at + vertOffset, numVerts * 9 ) or not vtx.Ok( at + indexOffset, numIndices * 2 ) then return false end

        local map = {}

        for k = 0, numVerts - 1 do
            local orig = vtx.UShort( at + vertOffset + k * 9 + 4 )
            if orig >= meshVerts then return false end
            map[k] = orig
        end

        for k = 0, numIndices - 1 do
            local orig = map[vtx.UShort( at + indexOffset + k * 2 )]
            if not orig then return false end

            local vert = Vertex( firstVert + orig )
            if not vert then return false end

            out[#out + 1] = vert
        end

        return true
    end

    local numBodyParts, bodyPartIndex = mdl.Long( 232 ), mdl.Long( 236 )
    local vtxBodyParts, vtxBodyPartOffset = vtx.Long( 28 ), vtx.Long( 32 )
    if numBodyParts ~= vtxBodyParts or numBodyParts < 1 or numBodyParts > 64 then return Done() end

    local meshes = {}

    for bp = 0, numBodyParts - 1 do
        local bpAt = bodyPartIndex + bp * 16
        local numModels, bpBase, modelIndex = mdl.Long( bpAt + 4 ), mdl.Long( bpAt + 8 ), mdl.Long( bpAt + 12 )
        if numModels < 1 or bpBase < 1 then return Done() end

        local mi = math.floor( body / bpBase ) % numModels
        if parts then mi = parts[bp] end

        if mi and mi < numModels then
            local modelAt = bpAt + modelIndex + mi * 148
            local numMeshes, meshIndex, modelVertIndex = mdl.Long( modelAt + 72 ), mdl.Long( modelAt + 76 ), mdl.Long( modelAt + 84 )

            local vbpAt = vtxBodyPartOffset + bp * 8
            local vModelAt = vbpAt + vtx.Long( vbpAt + 4 ) + mi * 8
            local lodAt = vModelAt + vtx.Long( vModelAt + 4 )
            local vNumMeshes, vMeshOffset = vtx.Long( lodAt ), vtx.Long( lodAt + 4 )
            if vNumMeshes ~= numMeshes then return Done() end

            for me = 0, numMeshes - 1 do
                local meshAt = modelAt + meshIndex + me * 116
                local mat = MeshMaterial( mdl.Long( meshAt ) )

                if mat and isGlass( mat ) then
                    local meshVerts, vertOffset = mdl.Long( meshAt + 8 ), mdl.Long( meshAt + 12 )
                    local firstVert = math.floor( modelVertIndex / 48 ) + vertOffset

                    local vMeshAt = lodAt + vMeshOffset + me * 9
                    local numGroups, groupOffset = vtx.Long( vMeshAt ), vtx.Long( vMeshAt + 4 )

                    -- strip group headers are 25 bytes, 33 from newer compilers
                    local tris

                    for _, groupSize in ipairs( { 25, 33 } ) do
                        local out, ok = {}, true

                        for g = 0, numGroups - 1 do
                            if not StripGroupTris( vMeshAt + groupOffset + g * groupSize, meshVerts, firstVert, out ) then
                                ok = false
                                break
                            end
                        end

                        if ok then tris = out break end
                    end

                    if not tris then return Done() end

                    meshes[#meshes + 1] = { material = mat, triangles = tris }
                end
            end
        end
    end

    return Done( meshes, bindPoses )
end

GM.ReadGlassMeshes = ReadGlassMeshes

-- the points of one bodygroup's submodel in the vehicle's local space (light bodygroups), or false
local partCache = {}

function GM.PartPoints( ent, part, sub )
    local mdl = ent:GetModel()
    if not mdl then return false end

    local key = mdl .. "|" .. part .. "|" .. sub
    if partCache[key] ~= nil then return partCache[key] end

    local ok, meshes, bindPoses = pcall( ReadGlassMeshes, mdl, 0, function() return true end, { [part] = sub } )

    if not ok or not istable( meshes ) or #meshes == 0 then
        partCache[key] = false
        return false
    end

    local transform = BoneTransforms( ent, bindPoses )
    local points, seen = {}, {}

    for _, m in ipairs( meshes ) do
        for _, v in ipairs( m.triangles ) do
            if not seen[v] then
                seen[v] = true

                local t = transform( MainBone( v ) )
                points[#points + 1] = t and t * v.pos or v.pos
            end
        end
    end

    partCache[key] = #points > 0 and points or false

    return partCache[key]
end

-- glass triangles in the vehicle's local space, cached per model + bodygroups
function GM.GetTriangles( ent )
    local mdl = ent:GetModel()
    if not mdl then return false end

    local key = mdl .. "|" .. BodyMask( ent )
    local cached = meshCache[key]
    if cached ~= nil then return cached end

    local selected = GM.DetectGlassSubmaterials( ent )

    if not selected then
        meshCache[key] = false
        return false
    end

    local names, bases = {}, {}

    for _, m in ipairs( selected ) do
        names[m.orig:lower()] = true
        bases[m.base:lower()] = true
    end

    local function IsGlass( mat )
        mat = StripVMT( mat ):lower()
        return names[mat] or bases[BaseName( mat )] or false
    end

    local ok, meshes, bindPoses = pcall( ReadGlassMeshes, mdl, BodyMask( ent ), IsGlass )

    if not ok or not istable( meshes ) or #meshes == 0 then
        ok, meshes, bindPoses = pcall( util.GetModelMeshes, mdl, 0, BodyMask( ent ) )
    end

    if not ok or not istable( meshes ) then
        -- no meshes at all, glass takes damage from anything like the old version
        GM.unavailable = true
        meshCache[key] = false
        return false
    end

    local transform = BoneTransforms( ent, bindPoses )

    local function Place( vertex )
        local m = transform( MainBone( vertex ) )
        return m and m * vertex.pos or vertex.pos
    end

    local chunks = {}
    local chunk = NewChunk()
    local count = 0

    for _, m in ipairs( meshes ) do
        if IsGlass( m.material or "" ) then
            local tris = m.triangles or {}

            for i = 1, #tris - 2, 3 do
                local a, b, c = tris[i], tris[i + 1], tris[i + 2]

                if a.pos and b.pos and c.pos then
                    AddTriangle( chunk, Place( a ), Place( b ), Place( c ) )
                    count = count + 1

                    if chunk.n >= CHUNK_SIZE then
                        chunks[#chunks + 1] = chunk
                        chunk = NewChunk()
                    end
                end
            end
        end
    end

    if chunk.n > 0 then chunks[#chunks + 1] = chunk end

    local data = count > 0 and { chunks = chunks, count = count } or false
    meshCache[key] = data

    return data
end

-- slab test, segment o + d * t for t in 0..1
local function RayHitsBox( c, ox, oy, oz, dx, dy, dz, pad )
    local tmin, tmax = 0, 1

    for axis = 1, 3 do
        local o, d, lo, hi

        if axis == 1 then o, d, lo, hi = ox, dx, c.minX - pad, c.maxX + pad
        elseif axis == 2 then o, d, lo, hi = oy, dy, c.minY - pad, c.maxY + pad
        else o, d, lo, hi = oz, dz, c.minZ - pad, c.maxZ + pad end

        if math.abs( d ) < 1e-9 then
            if o < lo or o > hi then return false end
        else
            local t1, t2 = ( lo - o ) / d, ( hi - o ) / d
            if t1 > t2 then t1, t2 = t2, t1 end
            if t1 > tmin then tmin = t1 end
            if t2 < tmax then tmax = t2 end
            if tmin > tmax then return false end
        end
    end

    return true
end

-- does the segment cross the vehicle's glass? returns fraction, world pos, normal facing the start
function GM.Trace( ent, startPos, endPos )
    local data = GM.GetTriangles( ent )
    if not data then return end

    local s, e = ent:WorldToLocal( startPos ), ent:WorldToLocal( endPos )

    local ox, oy, oz = s[1], s[2], s[3]
    local dx, dy, dz = e[1] - ox, e[2] - oy, e[3] - oz

    local bestT, bnx, bny, bnz

    for _, c in ipairs( data.chunks ) do
        if RayHitsBox( c, ox, oy, oz, dx, dy, dz, 0.5 ) then
            local v = c.v

            for i = 0, c.n - 1 do
                local j = i * 9
                local ax, ay, az = v[j + 1], v[j + 2], v[j + 3]
                local e1x, e1y, e1z = v[j + 4] - ax, v[j + 5] - ay, v[j + 6] - az
                local e2x, e2y, e2z = v[j + 7] - ax, v[j + 8] - ay, v[j + 9] - az

                -- moller-trumbore
                local px, py, pz = dy * e2z - dz * e2y, dz * e2x - dx * e2z, dx * e2y - dy * e2x
                local det = e1x * px + e1y * py + e1z * pz

                if det > 1e-9 or det < -1e-9 then
                    local inv = 1 / det
                    local tx, ty, tz = ox - ax, oy - ay, oz - az
                    local u = ( tx * px + ty * py + tz * pz ) * inv

                    if u >= 0 and u <= 1 then
                        local qx, qy, qz = ty * e1z - tz * e1y, tz * e1x - tx * e1z, tx * e1y - ty * e1x
                        local w = ( dx * qx + dy * qy + dz * qz ) * inv

                        if w >= 0 and u + w <= 1 then
                            local t = ( e2x * qx + e2y * qy + e2z * qz ) * inv

                            if t >= 0 and t <= 1 and ( not bestT or t < bestT ) then
                                bestT = t
                                bnx, bny, bnz = e1y * e2z - e1z * e2y, e1z * e2x - e1x * e2z, e1x * e2y - e1y * e2x
                            end
                        end
                    end
                end
            end
        end
    end

    if not bestT then return end

    local hitLocal = Vector( ox + dx * bestT, oy + dy * bestT, oz + dz * bestT )

    local n = Vector( bnx, bny, bnz )
    n:Normalize()

    if n[1] * dx + n[2] * dy + n[3] * dz > 0 then n = -n end

    local pos = ent:LocalToWorld( hitLocal )
    local normal = ent:LocalToWorld( n ) - ent:GetPos()
    normal:Normalize()

    return bestT, pos, normal
end

function GM.ClearCache()
    meshCache = {}
end


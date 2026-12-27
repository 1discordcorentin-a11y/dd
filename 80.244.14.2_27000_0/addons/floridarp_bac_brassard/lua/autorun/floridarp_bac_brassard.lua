-- oink.industries
-- lua source: addons/floridarp_bac_brassard/lua/autorun/floridarp_bac_brassard.lua
if SERVER then AddCSLuaFile() end

FloridaRPBACBrassard = FloridaRPBACBrassard or {}
local B = FloridaRPBACBrassard

-- Configuration commune. La commande DarkRP du métier BAC est "bac".
B.JobCommands = { bac = true }
B.ChatCommand = "/bras"
B.Arm = "L" -- L = gauche, R = droit
B.Position = 0.53 -- position entre épaule (0) et coude (1)
B.Radius = 3.45 -- rayon de secours pour un humérus de 16 unités Source
B.Width = 3.8 -- légèrement plus étroit
B.Clearance = 0.20 -- espace minimal entre textile et brassard (unités Source)
B.ModelAdjustments = {
    -- Exemple : ["models/mon_agent.mdl"] = { radius = 3.6, width = 3.8, position = 0.50 },
}

local KEY = "FloridaRPBACBrassardOn"
local COMMAND = "floridarp_bac_brassard"

if SERVER then
    local nextToggle = setmetatable({}, { __mode = "k" })

    local function allowed(ply)
        if not IsValid(ply) or not ply:IsPlayer() then return false end
        local job = RPExtraTeams and RPExtraTeams[ply:Team()]
        return job and B.JobCommands[string.lower(tostring(job.command or ""))] == true
    end

    local function notify(ply, text, error)
        if DarkRP and DarkRP.notify then
            DarkRP.notify(ply, error and 1 or 0, 4, text)
        else
            ply:ChatPrint(text)
        end
    end

    local function toggle(ply)
        if not IsValid(ply) or not ply:IsPlayer() then return end
        if (nextToggle[ply] or 0) > CurTime() then return end
        nextToggle[ply] = CurTime() + 0.5
        if not allowed(ply) then
            ply:SetNWBool(KEY, false)
            return notify(ply, "Le brassard est réservé aux agents de la BAC.", true)
        end
        if not ply:Alive() then return end
        local enabled = not ply:GetNWBool(KEY, false)
        ply:SetNWBool(KEY, enabled)
        notify(ply, enabled and "Brassard POLICE mis." or "Brassard POLICE retiré.")
    end

    hook.Add("PlayerSay", "FloridaRPBACBrassard_Chat", function(ply, message)
        if string.lower(string.Trim(message)) ~= B.ChatCommand then return end
        toggle(ply)
        return ""
    end)

    concommand.Add(COMMAND, function(ply) toggle(ply) end)
    local function clear(ply)
        if IsValid(ply) then ply:SetNWBool(KEY, false) end
    end
    hook.Add("PlayerSpawn", "FloridaRPBACBrassard_Spawn", clear)
    hook.Add("PlayerDeath", "FloridaRPBACBrassard_Death", clear)
    hook.Add("OnPlayerChangedTeam", "FloridaRPBACBrassard_Team", clear)
    -- Sécurité si un autre addon modifie l'équipe sans déclencher le hook DarkRP.
    timer.Create("FloridaRPBACBrassard_CheckJob", 2, 0, function()
        for _, ply in ipairs(player.GetAll()) do
            if ply:GetNWBool(KEY, false) and (not allowed(ply) or not ply:Alive()) then
                clear(ply)
            end
        end
    end)
    return
end

-- Texture procédurale : vraie bande orange avec inscription noire autour du bras.
-- Aucun modèle, matériau ou addon Workshop supplémentaire nécessaire.
local W, H = 512, 128
local texture = GetRenderTarget("frp_bac_brassard_police_v1", W, H)
local material = CreateMaterial("frp_bac_brassard_police_mat_v1", "UnlitGeneric", {
    ["$basetexture"] = texture:GetName(),
    ["$vertexcolor"] = "1",
    ["$vertexalpha"] = "1",
    ["$nocull"] = "1",
})
surface.CreateFont("FRPBACBrassardPolice", {
    font = "Arial", size = 54, weight = 1000, antialias = true
})
local ready = false
local function makeTexture()
    if ready then return end
    render.PushRenderTarget(texture)
    render.Clear(249, 112, 12, 255, true, true)
    cam.Start2D()
        surface.SetDrawColor(255, 143, 23, 255)
        surface.DrawRect(0, 8, W, H - 16)
        surface.SetDrawColor(170, 61, 5, 255)
        surface.DrawRect(0, 0, W, 6)
        surface.DrawRect(0, H - 6, W, 6)
        surface.SetDrawColor(255, 184, 71, 255)
        surface.DrawRect(0, 8, W, 2)
        surface.DrawRect(0, H - 10, W, 2)
        draw.SimpleText("POLICE", "FRPBACBrassardPolice", W * 0.25, H * 0.5,
            Color(15, 15, 15), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("POLICE", "FRPBACBrassardPolice", W * 0.75, H * 0.5,
            Color(15, 15, 15), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End2D()
    render.PopRenderTarget()
    ready = true
end
hook.Add("PreRender", "FloridaRPBACBrassard_Texture", makeTexture)
hook.Add("OnScreenSizeChanged", "FloridaRPBACBrassard_RefreshTexture", function()
    ready = false
end)

local segments = 48
local ring = {}
for i = 0, segments do
    -- L'inscription à u=0.25 est centrée sur la partie extérieure.
    local a = (i / segments - 0.25) * math.pi * 2
    ring[i] = { math.cos(a), math.sin(a), i / segments }
end

local function bonePosition(ply, name)
    local bone = ply:LookupBone(name)
    if not bone then return end
    local matrix = ply:GetBoneMatrix(bone)
    if not matrix then return end
    return matrix:GetTranslation()
end

local function emitVertex(pos, normal, u, v, shade)
    mesh.Position(pos)
    mesh.Normal(normal)
    mesh.TexCoord(0, u, v)
    mesh.Color(shade, shade, shade, 255)
    mesh.AdvanceVertex()
end

-- Profil de chaque modèle calculé une seule fois à partir du maillage visuel.
-- Les trois sections épousent le textile et l'anneau est fermé à 360 degrés.
local profiles, cacheCount = {}, 0
local function cross2(ax, ay, bx, by)
    return ax * by - ay * bx
end

local function buildProfile(ply, model, mask, prefix, cfg)
    if type(util.GetModelMeshes) ~= "function" then return end
    local arm = ply:LookupBone(prefix .. "UpperArm")
    local fore = ply:LookupBone(prefix .. "Forearm")
    if arm == nil or fore == nil then return end
    local meshes, poses = util.GetModelMeshes(model, 0, mask)
    if not meshes or not poses or not poses[arm] or not poses[fore] then return end
    local armInverse = poses[arm].matrix
    local elbow = armInverse * poses[fore].matrix:GetInverseTR():GetTranslation()
    local length = elbow:Length()
    if length < 2 or length > 100 then return end
    local axis = elbow:GetNormalized()
    local spine = ply:LookupBone("ValveBiped.Bip01_Spine2")
    local outward
    if spine and poses[spine] then
        outward = -(armInverse * poses[spine].matrix:GetInverseTR():GetTranslation())
        outward = outward - axis * outward:Dot(axis)
    end
    if not outward or outward:LengthSqr() < 0.01 then
        local ref = math.abs(axis.z) < 0.9 and Vector(0,0,1) or Vector(1,0,0)
        outward = ref - axis * ref:Dot(axis)
    end
    outward:Normalize()
    local tangent = axis:Cross(outward):GetNormalized()
    local sidePrefix = string.lower(prefix)
    local relevant = {}
    for i = 0, ply:GetBoneCount() - 1 do
        local name = string.lower(ply:GetBoneName(i) or "")
        if string.find(name, sidePrefix .. "upperarm", 1, true) or
            string.find(name, sidePrefix .. "forearm", 1, true) then relevant[i] = true end
    end
    relevant[arm], relevant[fore] = true, true

    local scale = length / 16
    local half = (cfg.width or B.Width) * scale * 0.5
    local mid = length * (cfg.position or B.Position)
    local slices = {
        {z = mid - half, lines = {}},
        {z = mid, lines = {}},
        {z = mid + half, lines = {}}
    }
    local function weight(v)
        local total = 0
        for _, w in ipairs(v.weights or {}) do
            if relevant[w.bone] then total = total + w.weight end
        end
        return total
    end
    local function section(a,b,c, slice)
        local crossings = {}
        local function edge(p, q)
            local pz, qz = p:Dot(axis)-slice.z, q:Dot(axis)-slice.z
            if math.abs(pz) < 0.00001 then crossings[#crossings+1] = p end
            if pz * qz < -0.0000000001 then
                crossings[#crossings+1] = p + (q-p) * (pz/(pz-qz))
            end
        end
        edge(a,b); edge(b,c); edge(c,a)
        if #crossings < 2 then return end
        local p,q,best = crossings[1], crossings[2], 0
        for i=1,#crossings do
            for j=i+1,#crossings do
                local d=(crossings[i]-crossings[j]):LengthSqr()
                if d>best then p,q,best=crossings[i],crossings[j],d end
            end
        end
        if best < 0.000001 then return end
        local px,py,qx,qy=p:Dot(outward),p:Dot(tangent),q:Dot(outward),q:Dot(tangent)
        -- Écarte accessoires/torse éloignés ; seuls les triangles du bras sont utiles.
        local bound=length*0.52
        if px*px+py*py>bound*bound or qx*qx+qy*qy>bound*bound then return end
        local line={px,py,qx,qy}
        slice.lines[#slice.lines+1]=line
    end
    for _, part in ipairs(meshes) do
        local tris=part.triangles or {}
        for k=1,#tris-2,3 do
            local a,b,c=tris[k],tris[k+1],tris[k+2]
            if a.pos and b.pos and c.pos and
                (weight(a)+weight(b)+weight(c))>=1.2 then
                local pa,pb,pc=armInverse*a.pos,armInverse*b.pos,armInverse*c.pos
                for _,slice in ipairs(slices) do section(pa,pb,pc,slice) end
            end
        end
    end
    local results={}
    for row,slice in ipairs(slices) do
        if #slice.lines<3 then return end
        local minx,miny,maxx,maxy=math.huge,math.huge,-math.huge,-math.huge
        for _,line in ipairs(slice.lines) do
            minx=math.min(minx,line[1],line[3]); maxx=math.max(maxx,line[1],line[3])
            miny=math.min(miny,line[2],line[4]); maxy=math.max(maxy,line[2],line[4])
        end
        local cx,cy=(minx+maxx)*0.5,(miny+maxy)*0.5
        local vertices={}
        for i=0,segments-1 do
            local r=ring[i]
            local dx,dy=r[1],r[2]
            local distance=0
            for _,line in ipairs(slice.lines) do
                local ax,ay=line[1]-cx,line[2]-cy
                local ex,ey=line[3]-line[1],line[4]-line[2]
                local denom=cross2(dx,dy,ex,ey)
                if math.abs(denom)>0.000001 then
                    local t=cross2(ax,ay,ex,ey)/denom
                    local u=cross2(ax,ay,dx,dy)/denom
                    if t>distance and u>=-0.0001 and u<=1.0001 then distance=t end
                end
            end
            -- Aucune section ouverte : le profil automatique est utilisé seulement
            -- si chacun des 48 rayons rencontre le vêtement.
            if distance < 0.4*scale or distance > length*0.50 then return end
            local clearance=(cfg.clearance or B.Clearance)*scale
            local normal=outward*dx+tangent*dy
            local pos=axis*slice.z+outward*cx+tangent*cy+normal*(distance+clearance)
            vertices[i]={pos=pos,normal=normal}
        end
        vertices[segments]=vertices[0] -- fermeture exacte de la couture
        results[row]=vertices
    end
    return results
end
B.BuildArmProfile = buildProfile

local function getProfile(ply, model, prefix, cfg)
    if cfg.radius then return end -- réglage manuel par modèle prioritaire
    local mask, factor = 0, 1
    for i=0,ply:GetNumBodyGroups()-1 do
        mask=mask+ply:GetBodygroup(i)*factor
        factor=factor*math.max(1,ply:GetBodygroupCount(i))
    end
    local key=model.."|"..prefix.."|"..tostring(mask)
    if profiles[key]~=nil then return profiles[key] or nil end
    if cacheCount>=64 then profiles={}; cacheCount=0 end
    cacheCount=cacheCount+1
    local ok,profile=pcall(buildProfile,ply,model,mask,prefix,cfg)
    profiles[key]=ok and profile or false
    return profiles[key] or nil
end

local function drawRows(rows)
    render.SetMaterial(material)
    mesh.Begin(MATERIAL_TRIANGLES, (#rows-1)*segments*2)
    for row=1,#rows-1 do
        local top,bottom=rows[row],rows[row+1]
        local v0,v1=(row-1)/(#rows-1),row/(#rows-1)
        for i=0,segments-1 do
            local a,b,c,d=top[i],top[i+1],bottom[i+1],bottom[i]
            local u0,u1=i/segments,(i+1)/segments
            local function put(p,u,v)
                emitVertex(p.pos,p.normal,u,v,math.floor(218+37*math.max(0,p.normal.z)))
            end
            put(a,u0,v0); put(b,u1,v0); put(c,u1,v1)
            put(a,u0,v0); put(c,u1,v1); put(d,u0,v1)
        end
    end
    mesh.End()
end

hook.Add("PostPlayerDraw", "FloridaRPBACBrassard_Draw", function(ply)
    if not ready or not IsValid(ply) or not ply:Alive() then return end
    if not ply:GetNWBool(KEY, false) or ply:GetNoDraw() then return end

    local side = B.Arm == "R" and "R" or "L"
    local prefix = "ValveBiped.Bip01_" .. side .. "_"
    local model = string.lower(ply:GetModel() or "")
    local cfg=B.ModelAdjustments[model] or {}
    local armBone=ply:LookupBone(prefix.."UpperArm")
    if armBone==nil then return end
    local matrix=ply:GetBoneMatrix(armBone)
    if not matrix then return end
    local profile=getProfile(ply,model,prefix,cfg)
    if profile then
        local rows={}
        for row,vertices in ipairs(profile) do
            local current={}
            for i=0,segments do
                local vertex=vertices[i]
                local pos=matrix*vertex.pos
                local normal=(matrix*(vertex.pos+vertex.normal)-pos):GetNormalized()
                current[i]={pos=pos,normal=normal}
            end
            rows[row]=current
        end
        drawRows(rows)
        return
    end

    -- Secours fermé à 360° pour les modèles sans données de maillage valides.
    local shoulder=matrix:GetTranslation()
    local elbow=bonePosition(ply,prefix.."Forearm")
    if not elbow then return end
    local length=shoulder:Distance(elbow)
    if length<2 or length>100 then return end
    local axis=(elbow-shoulder):GetNormalized()
    local torso=bonePosition(ply,"ValveBiped.Bip01_Spine2")
    local outward=torso and (shoulder-torso) or ply:GetRight()*(side=="L" and -1 or 1)
    outward=outward-axis*outward:Dot(axis)
    if outward:LengthSqr()<0.01 then
        local ref=math.abs(axis.z)<0.9 and Vector(0,0,1) or Vector(1,0,0)
        outward=ref-axis*ref:Dot(axis)
    end
    outward:Normalize()
    local tangent=axis:Cross(outward):GetNormalized()
    local scale=length/16
    local radius=(cfg.radius or B.Radius)*scale
    local depth=(cfg.depth or (cfg.radius or B.Radius)*1.05)*scale
    local half=(cfg.width or B.Width)*scale*0.5
    local center=shoulder+axis*(length*(cfg.position or B.Position))
    local rows={{},{}}
    for row=1,2 do
        local base=center+axis*(row==1 and -half or half)
        for i=0,segments-1 do
            local r=ring[i]
            local n=(outward*(r[1]/radius)+tangent*(r[2]/depth)):GetNormalized()
            rows[row][i]={pos=base+outward*r[1]*radius+tangent*r[2]*depth,normal=n}
        end
        rows[row][segments]=rows[row][0]
    end
    drawRows(rows)
end)


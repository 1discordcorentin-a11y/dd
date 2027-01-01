-- oink.industries
-- lua source: addons/lp_sonorisation/lua/lp_sonorisation/diffusion.lua
-- Diffusion modulaire : têtes sur mât ou trépied, grappes suspendues, caissons.
-- Une entité par tête ou par grappe. Son modèle suit le cran, la courbure et le montage des têtes.
local S=LP_Sono
S.DiffProfiles={{"droit","Droit"},{"doux","Courbe douce"},{"j","Profil en J"}}
S.DiffTilts={-10,-5,0,5,10,15}
S.DiffCapacity={pont=4,pa=12}      -- boîtes admises par type de point, règle de jeu
S.DiffClear=76                     -- passage libre demandé sous une grappe
S.DiffModes={rent="lp_sono_rent",buy="lp_sono_buy",stock="lp_sono_deploy",firm="lp_sono_deploy"}
S.DiffConfigById={}
for _,c in ipairs(S.DiffConfigs) do S.DiffConfigById[c.id]=c end

local up=Vector(0,0,1)
local function family(id) return id:match("^(%a+_%a+)_%d$") end
-- st : h cran, p profil, s 1 si les têtes sont posées.
function S.DiffName(id,st)
    local d=S.DiffProducts[id]
    if d.type=="grappe" then
        local p=S.DiffProfiles[st.p or 2][1]
        if p=="j" and d.n<4 then p="doux" end
        return id.."_"..p
    elseif d.type=="mat" or d.type=="trepied" then
        return family(id).."_"..(st.s==0 and 0 or d.n).."_"..(st.h or 2)
    end
    return id
end
function S.DiffPath(id,st) return "models/lp_sonorisation/"..S.DiffProducts[id].line.."/"..S.DiffName(id,st)..".mdl" end
function S.DiffState(e)
    if not S.DiffProducts[e.LPProduct or ""] then return end
    return {h=e:GetNWInt("lp_diff_h",2),t=e:GetNWInt("lp_diff_t",0),p=e:GetNWInt("lp_diff_p",2),s=e:GetNWInt("lp_diff_s",1)}
end
function S.DiffInfo(e)
    local d=S.DiffProducts[e.LPProduct or ""]
    return d and S.DiffModels[S.DiffName(e.LPProduct,S.DiffState(e))]
end
local watts={}
for id,d in pairs(S.DiffProducts) do
    local brand=S.Brands[d.line]
    watts[id]=d.watts
    S.Products[id]={id=id,line=d.line,kind="speaker",ref=brand.name.." "..d.ref,style=d.style,rating=d.rating,
        reach=d.reach,gain=d.gain,radius=1500,rent=d.rent,diffusion=d,model=S.DiffPath(id,{h=2,p=2,s=1})}
end
local power,gain,placement,free=S.Watts,S.AudioGain,S.Placement,S.SceneHook
function S.Watts(e) return watts[e.LPProduct or ""] or power(e) end
-- Ni le nombre de têtes ni celui des boîtes ne multiplie le niveau. Sans tête posée, aucun son.
function S.AudioGain(e,d,distance)
    if S.DiffProducts[e.LPProduct or ""] and e:GetNWInt("lp_diff_s",1)==0 then return 0 end
    return gain(e,d,distance)
end
-- Ces pièces ont besoin d'un support : la location directe au sol est réservée aux administrateurs.
function S.Placement(p,id,tr)
    if S.DiffProducts[id] and not S.Staff(p,"spawn") then return end
    return placement(p,id,tr)
end

-- L'accroche libre ignore la longueur des grappes : elles passent par le levage contrôlé.
function S.SceneHook(p,item,...)
    if item and S.DiffProducts[item.id] then return end
    return free(p,item,...)
end

-- ---------------------------------------------------------------- Son
function S.SoundOrigin(e)
    local m=S.DiffInfo(e)
    return m and e:LocalToWorld(Vector(m.son[1],0,m.son[2])) or e:WorldSpaceCenter()
end
-- Cosinus entre l'axe de diffusion et l'auditeur. Une grappe vise tout son arc, du haut vers le bas.
function S.SoundDot(e,dir,dist)
    if e.LPProduct=="retour" then
        local a=e:GetAngles()
        return (a:Forward():Dot(dir)*.819+a:Up():Dot(dir)*.574)/dist
    end
    local m=S.DiffInfo(e)
    if not m then return e:GetForward():Dot(dir)/dist end
    local t=e:GetNWInt("lp_diff_t",0)
    local down=math.deg(math.atan2(-dir.z,math.sqrt(dir.x*dir.x+dir.y*dir.y)))
    local a=math.rad(math.Clamp(down,m.arc[1]+t,m.arc[2]+t))
    local f=e:GetAngles():Forward()
    local flat=math.max(1e-6,math.sqrt(f.x*f.x+f.y*f.y))
    return ((f.x*dir.x+f.y*dir.y)/flat*math.cos(a)-dir.z*math.sin(a))/dist
end

-- -------------------------------------------------------- Assemblages
-- Pièces posées à la première étape : {produit,x,y,z}.
function S.DiffLayout(cfg,k,n)
    local id=cfg.items[k]
    if cfg.base then return {{cfg.base,0,0,0}} end
    if cfg.type=="pile" then return {{id,0,0,0},{id,0,0,S.DiffPile[id]}} end
    if cfg.type=="ligne" then
        local t,w={},id=="sub" and 33 or 48
        for i=1,n do t[i]={id,0,(i-(n+1)/2)*w,0} end
        return t
    end
    return {{id,0,0,0}}
end
-- Produits facturés pour un côté complet.
function S.DiffItems(cfg,k,n)
    local t={}
    for _,r in ipairs(S.DiffLayout(cfg,k,n)) do t[#t+1]=r[1] end
    if cfg.base then t[#t+1]=cfg.items[k] end
    return t
end
function S.DiffCost(items,mode)
    local total,load=0,0
    for _,id in ipairs(items) do
        total=total+S.Price(S.Products[id])*(mode=="buy" and S.Stage.buyFactor or 1)
        load=load+S.Watts({LPProduct=id,LPKind=S.Products[id].kind})
    end
    return (mode=="rent" or mode=="buy") and total or 0,load
end
local function volume(id,st)
    if S.DiffProducts[id] then return S.DiffModels[S.DiffName(id,st)].b end
    local g=S.GuideSizes[id]
    return {{-g[2],-g[1],0,g[2],g[1],g[3]}}
end
function S.DiffFilter(ignore)
    return function(e)
        if e.LPSceneGhost or e:IsWeapon() then return false end
        for _,o in ipairs(ignore or {}) do if e==o then return false end end
        return true
    end
end
-- Place disponible pour une pièce. lift : marge au-dessus du sol ou du support.
function S.DiffRoom(id,st,pos,yaw,ignore,lift)
    local site={pos=pos,yaw=yaw}
    local filter=S.DiffFilter(ignore)
    for _,b in ipairs(volume(id,st)) do
        local err=S.SceneSweep(site,b,filter,nil,lift or 3)
        if err then return err end
    end
end
-- Implantation au sol : appui plan sous chaque pièce, puis volume libre.
function S.DiffGround(rows,pos,yaw,ignore,st)
    local site={pos=pos,yaw=yaw}
    local base=S.DiffFilter(ignore)
    local floor=function(e) return not e:IsPlayer() and base(e) end
    local spots={}
    local function rest(x,y)
        local a=S.ScenePos(site,x,y,0)
        local tr=util.TraceLine({start=a+up*24,endpos=a-up*48,filter=floor,mask=MASK_SOLID})
        if not tr.Hit or tr.StartSolid or tr.HitSky then return end
        return tr
    end
    local mid=rest(0,0)
    if not mid then return "Sol absent ou obstacle. Visez une surface dégagée." end
    if mid.HitNormal.z<.95 then return "Sol trop incliné. Choisissez une surface plane." end
    if IsValid(mid.Entity) and (mid.Entity:IsNPC() or (mid.Entity.LPDevice and mid.Entity.LPKind~="rig")) then return "Visez le sol ou un plateau, à côté du matériel." end
    local z=mid.HitPos.z
    for _,r in ipairs(rows) do
        local id=r[1]
        if r[4]==0 then
            local b=volume(id,st)[1]
            for _,b2 in ipairs(volume(id,st)) do if b2[4]-b2[1]>b[4]-b[1] then b=b2 end end
            for _,c in ipairs({{b[1],b[2]},{b[4],b[2]},{b[1],b[5]},{b[4],b[5]}}) do
                local tr=rest(r[2]+c[1]*.8,r[3]+c[2]*.8)
                if not tr then return "Aucun appui sous "..S.Products[id].ref.."." end
                local gap=math.abs(tr.HitPos.z-z)
                if gap>3 then return "Sol irrégulier : "..math.floor(gap+.5).." u d'écart sous "..S.Products[id].ref.."." end
            end
        end
        local at=S.ScenePos({pos=Vector(pos.x,pos.y,z),yaw=yaw},r[2],r[3],r[4])
        local err=S.DiffRoom(id,st,at,yaw,ignore)
        if err then return err end
        spots[#spots+1]={id=id,pos=at,yaw=yaw}
    end
    return nil,spots
end
-- Le caisson visé peut-il recevoir ce mât ? Renvoie la cause du refus et la correction.
function S.DiffMount(b,id)
    local cfg
    for _,c in ipairs(S.DiffConfigs) do if c.base then for _,k in ipairs(c.items) do if k==id then cfg=c end end end end
    if not cfg then return "Cette tête ne se monte pas sur un caisson." end
    if not IsValid(b) or not b.LPDevice or b.LPKind~="sub" then return "Visez un "..S.Products[cfg.base].ref.."." end
    if b.LPProduct~=cfg.base then
        return S.Products[id].ref.." s'emboîte sur "..S.Products[cfg.base].ref..", pas sur "..S.Product(b).ref..". Changez de caisson ou de gamme."
    end
    if b:GetNWString("lp_hook_mat","")~="" or b:GetNWString("lp_hook_dessus","")~="" then return "Ce caisson porte déjà du matériel. Visez un caisson libre." end
end
function S.DiffMastSpot(b,off)
    local m=S.DiffMast[b.LPProduct]
    return b:LocalToWorld(Vector(m[1],m[2],m[3])),b:GetAngles().y+(off or 0)
end
-- Plus grand cran possible, pour proposer une correction.
function S.DiffHeight(id,st,pos,yaw,ignore,want)
    local s={h=want,s=st.s,p=st.p}
    local err=S.DiffRoom(id,s,pos,yaw,ignore)
    if not err then return end
    for h=want-1,1,-1 do
        s.h=h
        if not S.DiffRoom(id,s,pos,yaw,ignore) then return err.." Le cran "..h.." convient." end
    end
    return err
end

-- --------------------------------------------------------- Suspension
local function offset(yaw,off) return (yaw+off)%360 end
function S.DiffHookSpot(t,a,leve,off)
    local at=t:LocalToWorld(Vector(a[2][1],a[2][2],a[2][3]))
    return at-up*leve,offset(t:GetAngles().y,off or 0),at
end
function S.DiffPoint(t,name)
    local module=IsValid(t) and t.LPDevice and S.SceneModules[t.LPProduct]
    for _,a in ipairs(module and module.a or {}) do if a[1]==name and S.DiffCapacity[a[4]] then return a end end
end
-- Point le plus proche de la visée, même occupé ou trop faible : le refus est expliqué.
function S.DiffAim(p,all)
    local eye,aim=p:EyePos(),p:GetAimVector()
    local best,found=.02
    for _,t in ipairs(all) do
        local module=t.LPDevice and S.SceneModules[t.LPProduct]
        if module and module.a and t:GetPos():DistToSqr(eye)<1600^2 then
            for _,a in ipairs(module.a) do
                if S.DiffCapacity[a[4]] and (a[4]=="pa" or a[3][3]==180) then
                    local dir=t:LocalToWorld(Vector(a[2][1],a[2][2],a[2][3]))-eye
                    local off=1-dir:GetNormalized():Dot(aim)
                    if dir:Length()<S.SceneReach and off<best then best,found=off,{t,a} end
                end
            end
        end
    end
    return found and found[1],found and found[2]
end
-- Vérifie un levage. Renvoie l'erreur, ou nil, position, lacet, passage libre.
function S.DiffLift(t,a,id,profile,off)
    local d=S.DiffProducts[id]
    if t:GetNWString("lp_hook_"..a[1],"")~="" then return "Point déjà occupé. Visez un autre point du pont." end
    local cap=S.DiffCapacity[a[4]]
    if d.n>cap then return "Ce point porte "..cap.." boîtes au plus. Réduisez la grappe ou visez un point de diffusion renforcé." end
    local m=S.DiffModels[S.DiffName(id,{p=profile})]
    local pos,yaw,at=S.DiffHookSpot(t,a,m.leve,off)
    local filter=S.DiffFilter({t})
    local tr=util.TraceLine({start=at-up*2,endpos=at-up*2000,filter=function(e) return not e:IsPlayer() and filter(e) end,mask=MASK_SOLID})
    local free=(tr.Hit and at.z-tr.HitPos.z or 2000)-m.leve
    if free<S.DiffClear then
        local best
        for _,c in ipairs({12,8,6,4,3,2,1}) do
            local o=S.DiffModels["grappe_"..c.."_droit"]
            if c<d.n and not best and free+m.leve-o.leve>=S.DiffClear then best=c end
        end
        return "Passage insuffisant sous la grappe : "..math.max(0,math.floor(free)).." u pour "..S.DiffClear..". "..(best and "Passez à "..best.." boîte(s)." or "Ce pont est trop bas.")
    end
    local err=S.DiffRoom(id,{p=profile},pos,yaw,{t},-1e3)
    if err then return err.." Changez l'orientation ou le point." end
    return nil,pos,yaw,free
end
-- Point symétrique sur la même structure.
function S.DiffMirrorPoint(t,name)
    local a=S.DiffPoint(t,name)
    if not a then return end
    for _,o in ipairs(S.SceneModules[t.LPProduct].a) do
        if o~=a and o[4]==a[4] and math.abs(o[2][1]-a[2][1])<3 and math.abs(o[2][2]+a[2][2])<3 and math.abs(o[2][3]-a[2][3])<3 then return o end
    end
end
-- Support lu par le serveur et par le guide.
function S.DiffSupport(e)
    local b=Entity(e:GetNWInt("lp_diff_base",0))
    if IsValid(b) and b.LPDevice then return b,e:GetNWString("lp_diff_hook","") end
end
function S.DiffPair(e)
    local o=Entity(e:GetNWInt("lp_diff_pair",0))
    if IsValid(o) and o.LPDevice and o:GetNWInt("lp_diff_pair",0)==e:EntIndex() then return o end
end
-- Racine d'une colonne : le caisson s'il existe, sinon la tête elle-même.
function S.DiffRoot(e)
    local b=S.DiffSupport(e)
    for _=1,3 do
        if not b or b.LPKind~="sub" then break end
        e=b
        b=S.DiffSupport(e)
    end
    return e
end


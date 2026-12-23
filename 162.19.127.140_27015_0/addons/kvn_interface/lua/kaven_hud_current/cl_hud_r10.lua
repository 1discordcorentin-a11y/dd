-- oink.industries
-- lua source: addons/kvn_interface/lua/kaven_hud_current/cl_hud_r10.lua



KAVEN=KAVEN or {}
local previousHUD=KAVEN.Hud and KAVEN.Hud.Snapshot and KAVEN.Hud.Snapshot()
if KAVEN.Hud and KAVEN.Hud.Destroy then KAVEN.Hud.Destroy() end
local HUD={Version="20260923-2",Revision=12,OptimizationRevision=3}
KAVEN.Hud=HUD
hook.Remove("HUDPaint","kaven_hud")
hook.Remove("HUDShouldDraw","kaven_hud")
local cvEnable = CreateClientConVar("kaven_hud8a_enabled", "1", true, false, "Affiche le HUD Kaven (1 = oui, 0 = non)")

local INK    = Color(15, 42, 51)
local INK2   = Color(20, 62, 73)
local MEDAL  = Color(22, 58, 70)
local TRACK  = Color(45, 69, 76)
local CHALK  = Color(244, 247, 243)
local LAGON  = Color(34, 201, 190)
local LAGONL = Color(127, 232, 220)
local LAGOND = Color(28, 156, 147)
local GOLD   = Color(255, 209, 102)
local GOLDD  = Color(227, 169, 60)
local GOLDL  = Color(255, 237, 184)
local AMBER  = Color(201, 138, 18)
local RED    = Color(240, 106, 90)
local REDD   = Color(224, 74, 58)
local OMBRE180 = Color(8, 24, 32, 180)
local OMBRE150 = Color(8, 24, 32, 150)
local POINTE = Color(232, 165, 75)
local SAUMON = Color(248, 144, 127)





local teintes = {}
local function A(c, a)
    a = math.floor(math.Clamp(a, 0, 255) + 0.5)
    local t = teintes[c]
    if not t then t = {} teintes[c] = t end
    local r = t[a]
    if not r then r = Color(c.r, c.g, c.b, a) t[a] = r end
    return r
end


local W, H, s = ScrW(), ScrH(), math.min(ScrW() / 1920, ScrH() / 1080)
local function S(v) return v * s end

local fontFactor=5
local VITALS_SCALE=1.08
local function buildFonts()
    W, H, s = ScrW(), ScrH(), math.min(ScrW() / 1920, ScrH() / 1080)
    fontFactor=math.max(2,math.min(5,math.floor(256/(44*s))))
    local function f(name, size)
        surface.CreateFont(name, { font = "Kaven Titre", size = math.max(8, math.Round(size * s * fontFactor)), weight = 400, antialias = true, extended = true })
    end
    f("KavenHUD8a_44", 44) f("KavenHUD8a_27", 27) f("KavenHUD8a_24", 24) f("KavenHUD8a_20", 20)
    f("KavenHUD8a_12", 12) f("KavenHUD8a_32", 32) f("KavenHUD8a_16", 16) f("KavenHUD8a_15", 15) f("KavenHUD8a_14", 14) f("KavenHUD8a_13", 13)

    surface.CreateFont("KavenHUD8a_inf", { font = "Arial", size = math.max(8, math.Round(22 * s * fontFactor)), weight = 800, antialias = true, extended = true })
end
buildFonts()
hook.Add("OnScreenSizeChanged", "KavenHUD_Fonts", buildFonts)
hook.Add("InitPostEntity", "KavenHUD_Fonts", buildFonts)




local function vertices(count)
    local points = {}
    for i = 1, count do points[i] = { x = 0, y = 0 } end
    return points
end
local reversedPolys = {}
local fanBuffersR = {}
local function poly(v, col)
    local a = 0
    for i = 1, #v do local p, q = v[i], v[i % #v + 1] a = a + (p.x * q.y - q.x * p.y) end
    if a < 0 then
        local count = #v
        local r = reversedPolys[count]
        if not r then r = {} reversedPolys[count] = r end
        for i = 1, count do r[i] = v[count - i + 1] end
        v = r
    end
    surface.SetDrawColor(col) draw.NoTexture() surface.DrawPoly(v)
end






local fanBuffers = {}
local function fanBuffer(n)
    local b = fanBuffers[n]
    if not b then b = vertices(n + 2) fanBuffers[n] = b end
    return b
end
local function fanFill(cx, cy, v, col)
    local n = #v
    if n < 2 then return end
    local b = fanBuffer(n)
    b[1].x, b[1].y = cx, cy
    for i = 1, n do local p, q = v[i], b[i + 1] q.x, q.y = p.x, p.y end
    b[n + 2].x, b[n + 2].y = v[1].x, v[1].y


    local ax, ay = b[2].x - cx, b[2].y - cy
    local bx, by = b[3].x - cx, b[3].y - cy
    if ax * by - bx * ay < 0 then
        local r = fanBuffersR[n]
        if not r then r = vertices(n + 2) fanBuffersR[n] = r end
        r[1].x, r[1].y = cx, cy
        for i = 1, n + 1 do local p, q = b[n + 3 - i], r[i + 1] q.x, q.y = p.x, p.y end
        b = r
    end
    surface.SetDrawColor(col) draw.NoTexture() surface.DrawPoly(b)
end
local function fan(v, cx, cy, col)
    fanFill(cx, cy, v, col)
end

local circles={}
for _,count in ipairs({16,32,64})do
 local ring,vertices={},{}
 for i=0,count-1 do
  local a=i/count*math.pi*2
  ring[i+1]={x=math.cos(a),y=math.sin(a)}vertices[i+1]={x=0,y=0}
 end
 circles[count]={ring,vertices}
end
local function ellipse(cx,cy,rx,ry,rot,col)
 local size=math.max(rx,ry)/s
 local count=size<7 and 16 or(size<22 and 32 or 64)
 local ring,vertices=circles[count][1],circles[count][2]
 local c,sn=math.cos(rot),math.sin(rot)
 for i=1,count do
  local p,v=ring[i],vertices[i]local x,y=p.x*rx,p.y*ry
  v.x,v.y=cx+x*c-y*sn,cy+x*sn+y*c
 end
 surface.SetDrawColor(col)draw.NoTexture()surface.DrawPoly(vertices)
end
local function circle(x,y,r,col)ellipse(x,y,r,r,0,col)end



local quadVertices = vertices(4)
local QUAD_COINS = { -1, -1, 1, -1, 1, 1, -1, 1 }
local function rquad(cx, cy, w, h, rot, col)
    local c, sn, hw, hh, v = math.cos(rot), math.sin(rot), w / 2, h / 2, quadVertices
    for i = 1, 4 do
        local px, py = QUAD_COINS[i * 2 - 1] * hw, QUAD_COINS[i * 2] * hh
        v[i].x, v[i].y = cx + px * c - py * sn, cy + px * sn + py * c
    end
    poly(v, col)
end

local segmentVertices = vertices(4)
local function seg(a, b, w, col)
    local dx, dy = b.x - a.x, b.y - a.y
    local l = math.sqrt(dx * dx + dy * dy) if l < 0.01 then return end
    local nx, ny = -dy / l * w / 2, dx / l * w / 2
    local v = segmentVertices
    v[1].x,v[1].y = a.x + nx,a.y + ny
    v[2].x,v[2].y = b.x + nx,b.y + ny
    v[3].x,v[3].y = b.x - nx,b.y - ny
    v[4].x,v[4].y = a.x - nx,a.y - ny
    poly(v, col)
end


local function outline(pts, w, col, frac)
    local n, lens, total = #pts, {}, 0
    for i = 1, n do local a, b = pts[i], pts[i % n + 1] lens[i] = math.sqrt((b.x - a.x) ^ 2 + (b.y - a.y) ^ 2) total = total + lens[i] end
    local left = total * (frac or 1)
    for i = 1, n do
        if left <= 0 then break end
        local a, b = pts[i], pts[i % n + 1]
        local t = math.min(1, left / lens[i])
        local e = { x = a.x + (b.x - a.x) * t, y = a.y + (b.y - a.y) * t }
        seg(a,e,w,col) circle(a.x,a.y,w/2,col)
        if t<1 or((frac or 1)<1 and i==n)then circle(e.x,e.y,w/2,col)end
        left = left - lens[i]
    end
end







local function offsetPolygon(out,points,distance)
 for i=1,#points do
  local a,b,c=points[(i-2)%#points+1],points[i],points[i%#points+1]
  local dx1,dy1=b.x-a.x,b.y-a.y
  local dx2,dy2=c.x-b.x,c.y-b.y
  local l1,l2=math.sqrt(dx1*dx1+dy1*dy1),math.sqrt(dx2*dx2+dy2*dy2)
  local nx1,ny1=dy1/l1,-dx1/l1
  local nx2,ny2=dy2/l2,-dx2/l2
  local denom=math.max(.15,1+nx1*nx2+ny1*ny2)
  local o=out[i] if not o then o={} out[i]=o end
  o.x,o.y=b.x+distance*(nx1+nx2)/denom,b.y+distance*(ny1+ny2)/denom
 end
 for i=#out,#points+1,-1 do out[i]=nil end
 return out
end

local function roundPolygon(out,points,radius)
 local n=0
 for i=1,#points do
  local a,b,c=points[(i-2)%#points+1],points[i],points[i%#points+1]
  local l1=math.sqrt((a.x-b.x)^2+(a.y-b.y)^2)
  local l2=math.sqrt((c.x-b.x)^2+(c.y-b.y)^2)
  local d=math.min(radius,l1*.3,l2*.3)
  local px,py=b.x+(a.x-b.x)*d/l1,b.y+(a.y-b.y)*d/l1
  local qx,qy=b.x+(c.x-b.x)*d/l2,b.y+(c.y-b.y)*d/l2
  for j=0,4 do
   local t=j/4 local u=1-t
   n=n+1
   local o=out[n] if not o then o={} out[n]=o end
   o.x,o.y=u*u*px+2*u*t*b.x+t*t*qx,u*u*py+2*u*t*b.y+t*t*qy
  end
 end
 for i=#out,n+1,-1 do out[i]=nil end
 return out
end

local bandVertices = vertices(4)
local function polygonBand(outer,inner,color,fraction)
 local lengths,total=outer.bandLengths,outer.bandTotal
 if outer.bandInner~=inner then
  lengths,total={},0
  for i=1,#outer do
   local j=i%#outer+1
   local dx=(outer[j].x+inner[j].x-outer[i].x-inner[i].x)/2
   local dy=(outer[j].y+inner[j].y-outer[i].y-inner[i].y)/2
   lengths[i]=math.sqrt(dx*dx+dy*dy)total=total+lengths[i]
  end
  outer.bandInner,outer.bandLengths,outer.bandTotal=inner,lengths,total
 end
 local left=total*math.Clamp(fraction or 1,0,1)
 for i=1,#outer do
  if left<=0 then break end
  local j=i%#outer+1 local t=math.min(1,left/lengths[i])
  local v=bandVertices
  v[1].x,v[1].y=outer[i].x,outer[i].y
  v[2].x,v[2].y=Lerp(t,outer[i].x,outer[j].x),Lerp(t,outer[i].y,outer[j].y)
  v[3].x,v[3].y=Lerp(t,inner[i].x,inner[j].x),Lerp(t,inner[i].y,inner[j].y)
  v[4].x,v[4].y=inner[i].x,inner[i].y
  poly(v,color)
  left=left-lengths[i]
 end
end

local function shape(pts, ox, oy, k, cxl, cyl, grow)
    local v = {}
    for i = 1, #pts, 2 do
        local x, y = pts[i] - cxl, pts[i + 1] - cyl
        local l = math.sqrt(x * x + y * y)
        local g = (l > 0 and grow and grow ~= 0) and (l + grow) / l or 1
        v[#v + 1] = { x = ox + x * g * k, y = oy + y * g * k }
    end
    return v
end

local function maskBegin()
    render.ClearStencil() render.SetStencilEnable(true)
    render.SetStencilWriteMask(255) render.SetStencilTestMask(255) render.SetStencilReferenceValue(1)
    render.SetStencilCompareFunction(STENCIL_ALWAYS) render.SetStencilPassOperation(STENCIL_REPLACE)
    render.SetStencilFailOperation(STENCIL_KEEP) render.SetStencilZFailOperation(STENCIL_KEEP)
end
local function maskUse() render.SetStencilCompareFunction(STENCIL_EQUAL) render.SetStencilPassOperation(STENCIL_KEEP) end
local function maskEnd() render.SetStencilEnable(false) end


local waterVertices = vertices(4)
local function water(x0, x1, level, bottom, amp, phase, freq, col)
    local step, w, x = math.max(2, S(4)), x1 - x0, x0
    surface.SetDrawColor(col) draw.NoTexture()
    while x < x1 do
        local xa, xb = x, math.min(x + step, x1)
        local ya = level + math.sin((xa - x0) / w * math.pi * 2 * freq + phase) * amp
        local yb = level + math.sin((xb - x0) / w * math.pi * 2 * freq + phase) * amp
        if ya < bottom or yb < bottom then
            local v = waterVertices
            v[1].x,v[1].y = xa,ya
            v[2].x,v[2].y = xb,yb
            v[3].x,v[3].y = xb,bottom
            v[4].x,v[4].y = xa,bottom
            surface.DrawPoly(v)
        end
        x = xb
    end
end




local mX, vX, aX = Matrix(), Vector(0, 0, 0), Angle(0, 0, 0)
local function pushX(ox, oy, sx, sy, rot, tx, ty)
    local m = mX
    m:Identity()
    vX:SetUnpacked(ox + (tx or 0), oy + (ty or 0), 0)
    m:Translate(vX)
    if rot and rot ~= 0 then aX:SetUnpacked(0, rot, 0) m:Rotate(aX) end
    vX:SetUnpacked(sx or 1, sy or 1, 1)
    m:Scale(vX)
    vX:SetUnpacked(-ox, -oy, 0)
    m:Translate(vX)
    cam.PushModelMatrix(m, true)
end
local function popX() cam.PopModelMatrix() end

local function tw(t, font) surface.SetFont(font) local w = surface.GetTextSize(t) return w/fontFactor end
local function txt(t, font, x, y, col, ax, ay, ow, oc)

    local clipping=DisableClipping(true)
    local m=mX m:Identity() vX:SetUnpacked(x,y,0) m:Translate(vX) vX:SetUnpacked(1/fontFactor,1/fontFactor,1) m:Scale(vX)
    cam.PushModelMatrix(m,true)
    if ow and ow > 0 then draw.SimpleTextOutlined(t, font, 0, 0, col, ax, ay, math.max(1,math.Round(ow*fontFactor)), oc)
    else draw.SimpleText(t, font, 0, 0, col, ax, ay) end
    popX()
    DisableClipping(clipping)
end


local roundedVertices,roundedRing={},{}
for i=1,52 do
 roundedVertices[i]={x=0,y=0}
 local c=math.floor((i-1)/13)local j=(i-1)%13 local a=(c+j/12)*math.pi/2
 roundedRing[i]={x=math.cos(a),y=math.sin(a)}
end
local function roundedBox(radius,x,y,w,h,col)
 if w<=0 or h<=0 then return end
 local r=math.Clamp(radius,0,math.min(w,h)/2)
 local i=0
 for corner=0,3 do
  local cx=x+((corner==0 or corner==3)and w-r or r)
  local cy=y+(corner<2 and h-r or r)
  for j=0,12 do
   i=i+1 local p,v=roundedRing[i],roundedVertices[i]
   v.x=cx+p.x*r v.y=cy+p.y*r
  end
 end
 surface.SetDrawColor(col)draw.NoTexture()surface.DrawPoly(roundedVertices)
end

local function pill(x, y, w, h, fill, border, bw, shadow)
    local r = math.floor(h / 2)
    if shadow then roundedBox(r, x + S(3), y + S(3), w, h, INK) end
    roundedBox(r, x, y, w, h, border)
    roundedBox(math.floor((h - bw * 2) / 2), x + bw, y + bw, w - bw * 2, h - bw * 2, fill)
end





local fmtMemo, fmtN = {}, 0
local function fmt(n)
    local v = math.max(0, math.floor(n + 0.5))
    local r = fmtMemo[v]
    if r then return r end
    local str = tostring(v)
    r = str:reverse():gsub("(%d%d%d)", "%1 "):reverse()
    r = r:gsub("^%s+", "")
    if fmtN > 4000 then fmtMemo, fmtN = {}, 0 end
    fmtMemo[v], fmtN = r, fmtN + 1
    return r
end
local entierMemo = {}
local function entier(v)
    v = math.Round(v)
    local r = entierMemo[v]
    if not r then r = tostring(v) entierMemo[v] = r end
    return r
end
local surMemo = {}
local function sur(prefixe, v)
    local m = surMemo[prefixe]
    if not m then m = {} surMemo[prefixe] = m end
    local r = m[v]
    if not r then r = prefixe .. v m[v] = r end
    return r
end


local function sp(dt, amp, w, d) if dt < 0 or dt > 2.5 then return 0 end return amp * math.exp(-dt * d) * math.sin(dt * w) end
local function ex(dt, d) if dt < 0 or dt > 2 then return 0 end return math.exp(-dt * d) end


local STAR = { 100,0, 127.6,33.5, 170.7,29.3, 166.5,72.4, 200,100, 166.5,127.6, 170.7,170.7, 127.6,166.5, 100,200, 72.4,166.5, 29.3,170.7, 33.5,127.6, 0,100, 33.5,72.4, 29.3,29.3, 72.4,33.5 }
local function starPts(out, cx, cy, r, rot, k)
    local c, sn, n = math.cos(rot), math.sin(rot), 0
    for i = 1, #STAR, 2 do
        local x, y = (STAR[i] - 100) / 100 * r * k, (STAR[i + 1] - 100) / 100 * r * k
        n = n + 1
        local o = out[n] if not o then o = {} out[n] = o end
        o.x, o.y = cx + x * c - y * sn, cy + x * sn + y * c
    end
    return out
end
local function starFill(cx, cy, pts, col)
    fanFill(cx, cy, pts, col)
end






local cachedVitalsGeometry
local geometrieEtoile = { base = {}, decale = {}, inner = {}, outer = {}, bandOuter = {}, bandInner = {}, shadow = {} }
local function vitalsGeometry(cx,cy,r,rot)
 local g=cachedVitalsGeometry
 if g and g.cx==cx and g.cy==cy and g.r==r and g.rot==rot and g.scale==s then return g end
 g=geometrieEtoile
 local base=starPts(g.base,cx,cy,r,rot,1)
 g.cx,g.cy,g.r,g.rot,g.scale=cx,cy,r,rot,s
 roundPolygon(g.inner,base,S(2.4))
 roundPolygon(g.outer,offsetPolygon(g.decale,base,S(8)),S(4.2))
 roundPolygon(g.bandOuter,offsetPolygon(g.decale,base,S(5.5)),S(3.6))
 roundPolygon(g.bandInner,offsetPolygon(g.decale,base,S(1.5)),S(2.7))
 g.bandOuter.bandInner,g.bandOuter.bandLengths,g.bandOuter.bandTotal=nil,nil,nil
 local sh=g.shadow
 for i,p in ipairs(g.outer)do local o=sh[i] if not o then o={} sh[i]=o end o.x,o.y=p.x+S(2),p.y+S(3) end
 for i=#sh,#g.outer+1,-1 do sh[i]=nil end
 cachedVitalsGeometry=g
 return g
end

local HEART={}
local function heartCurve(x0,y0,x1,y1,x2,y2,x3,y3)
 for i=0,11 do
  local t=i/12 local u=1-t
  HEART[#HEART+1]=u*u*u*x0+3*u*u*t*x1+3*u*t*t*x2+t*t*t*x3
  HEART[#HEART+1]=u*u*u*y0+3*u*u*t*y1+3*u*t*t*y2+t*t*t*y3
 end
end
heartCurve(12,20.5,10.5,19,2,12.8,2,7.5)
heartCurve(2,7.5,2,2.2,8,1,12,5.3)
heartCurve(12,5.3,16,1,22,2.2,22,7.5)
heartCurve(22,7.5,22,12.8,13.5,19,12,20.5)
local SHIELD = { 12,2, 20,5, 20,11, 19.2,14.8, 16.8,18.4, 12,22, 7.2,18.4, 4.8,14.8, 4,11, 4,5 }


local PIZZA = { 12,21.5, 19.5,6.2, 18.6,4.4, 16.4,3.0, 14.2,2.3, 12,2.1, 9.8,2.3, 7.6,3.0, 5.4,4.4, 4.5,6.2 }
local CROUTE = { 5.4,7.8, 8.6,6.6, 12,6.2, 15.4,6.6, 18.6,7.8 }
local RONDELLES = { 9.6,10.8,1.7, 14.4,11.4,1.5, 12,16,1.3 }
local CART = { 20,2, 24.5,6, 27.5,12, 29,19, 29.5,27, 29.5,74, 28.5,77, 25.5,78, 14.5,78, 11.5,77, 10.5,74, 10.5,27, 11,19, 12.5,12, 15.5,6 }








local heartMesh, heartKey
local function meshOutline(pts, w, col)
 local n = #pts


 local k = heartKey
 local x1, y1, x2, y2, ww = math.floor(pts[1].x * 1000 + 0.5), math.floor(pts[1].y * 1000 + 0.5), math.floor(pts[2].x * 1000 + 0.5), math.floor(pts[2].y * 1000 + 0.5), math.floor(w * 1000 + 0.5)
 local meme = heartMesh and k and k[1] == n and k[2] == x1 and k[3] == y1 and k[4] == x2 and k[5] == y2
  and k[6] == ww and k[7] == col.r and k[8] == col.g and k[9] == col.b and k[10] == col.a
 if not meme then
  heartKey = { n, x1, y1, x2, y2, ww, col.r, col.g, col.b, col.a }
  local tris = {}
  local function tri(ax, ay, bx, by, cx, cy)
   tris[#tris + 1] = { ax, ay, bx, by, cx, cy }
  end
  local r = w / 2
  local size = r / s
  local count = size < 7 and 16 or (size < 22 and 32 or 64)
  for i = 1, n do
   local a, b = pts[i], pts[i % n + 1]
   local dx, dy = b.x - a.x, b.y - a.y
   local l = math.sqrt(dx * dx + dy * dy)
   if l >= 0.01 then
    local nx, ny = -dy / l * w / 2, dx / l * w / 2
    tri(a.x + nx, a.y + ny, b.x + nx, b.y + ny, b.x - nx, b.y - ny)
    tri(a.x + nx, a.y + ny, b.x - nx, b.y - ny, a.x - nx, a.y - ny)
   end
   for k = 0, count - 1 do
    local a1, a2 = k / count * math.pi * 2, (k + 1) / count * math.pi * 2
    tri(a.x, a.y, a.x + math.cos(a1) * r, a.y + math.sin(a1) * r, a.x + math.cos(a2) * r, a.y + math.sin(a2) * r)
   end
  end
  if heartMesh then heartMesh:Destroy() end
  heartMesh = Mesh()
  mesh.Begin(heartMesh, MATERIAL_TRIANGLES, #tris * 2)
  for _, t in ipairs(tris) do
   for _, o in ipairs({ { 1, 3, 5 }, { 1, 5, 3 } }) do
    for _, j in ipairs(o) do
     mesh.Position(Vector(t[j], t[j + 1], 0))
     mesh.Color(col.r, col.g, col.b, col.a)
     mesh.AdvanceVertex()
    end
   end
  end
  mesh.End()
 end
 render.SetColorMaterial()
 heartMesh:Draw()
end




local formes = {}
local function formeGardee(nom, pts, ox, oy, k, cxl, cyl)
 local f = formes[nom]
 if not (f and f.ox == ox and f.oy == oy and f.k == k) then
  f = { ox = ox, oy = oy, k = k, v = shape(pts, ox, oy, k, cxl, cyl, 0) }
  formes[nom] = f
 end
 return f.v
end
local function drawHeart(x,y,size,col,ol)
 local pts=formeGardee("coeur",HEART,x,y,size/20,12,11)
 if ol and ol>0 then meshOutline(pts,ol*2,INK)end
 fan(pts,x,y,col)
end
local function drawShield(x, y, size, col)
    poly(formeGardee("bouclier", SHIELD, x, y, size / 20, 12, 12), col)
end

local crouteA, crouteB = { x = 0, y = 0 }, { x = 0, y = 0 }
local function drawPizza(x, y, size, col)
    local k = size / 20
    poly(formeGardee("pizza", PIZZA, x, y, k, 12, 12), col)
    for i = 1, #CROUTE - 2, 2 do
        crouteA.x, crouteA.y = x + (CROUTE[i] - 12) * k, y + (CROUTE[i + 1] - 12) * k
        crouteB.x, crouteB.y = x + (CROUTE[i + 2] - 12) * k, y + (CROUTE[i + 3] - 12) * k
        seg(crouteA, crouteB, 1.4 * k, INK)
    end
    for i = 1, #RONDELLES, 3 do
        circle(x + (RONDELLES[i] - 12) * k, y + (RONDELLES[i + 1] - 12) * k, RONDELLES[i + 2] * k, INK)
    end
end


local st = {
    init = false, armorCapacity=previousHUD and previousHUD.armorCapacity or 0, hp = 100, dHp = 100, gHp = 100, ar = 0, dAr = 0, money = 0, dMon = 0,
    hitT = -99, healT = -99, arHitT = -99, gainT = -99, gainAmt = 0,
    shotT = -99, switchT = -99, relDoneT = -99, popT = -99, popAmt = 0, wep = nil, clip = 0,

    faim = nil, dFaim = 100, faimT = -99,
}


local function lireFaim(ply)
    local F = KAVEN.Faim
    if not (F and F.Visible and F.Valeur) or not F.Visible(ply) then return nil end
    return F.Valeur(ply)
end

local function getMoney(ply)
    if ply.getDarkRPVar then return tonumber(ply:getDarkRPVar("money")) end
end



local kDt = 0
local function k(rate) return 1 - math.exp(-rate * kDt) end
local function update(ply, now, dt)
    local hp, ar, money = math.max(0, ply:Health()), math.max(0, ply:Armor()), getMoney(ply)


    st.armorCapacity=math.max(st.armorCapacity,ply.GetMaxArmor and ply:GetMaxArmor() or 100,ar,1)
    if money == nil then money = st.money else
        if not st.moneyReady then st.money,st.dMon=money,money st.moneyReady=true end
    end
    if not st.init then
        st.init = true
        st.hp, st.dHp, st.gHp, st.ar, st.dAr, st.money, st.dMon = hp, hp, hp, ar, ar, money, money
    end
    if hp ~= st.hp then
        local d = hp - st.hp
        if now - st.popT < 0.7 and (d < 0) == (st.popAmt < 0) then st.popAmt = st.popAmt + d else st.popAmt = d end
        st.popT = now
        if d < 0 then st.hitT = now else st.healT = now end
    end
    if ar < st.ar then st.arHitT = now end
    if money > st.money then
        st.gainAmt = (now - st.gainT < 1.2) and (st.gainAmt + money - st.money) or (money - st.money)
        st.gainT = now
    end
    st.hp, st.ar, st.money = hp, ar, money

    kDt = dt
    st.dHp = Lerp(k(10), st.dHp, hp)
    if st.gHp < st.dHp then st.gHp = st.dHp elseif now - st.hitT > 0.45 then st.gHp = Lerp(k(2.2), st.gHp, st.dHp) end
    st.dAr = Lerp(k(9), st.dAr, ar)
    local faim = lireFaim(ply)
    if faim and st.faim and faim > st.faim then st.faimT = now end
    if faim and not st.faim then st.dFaim = faim end
    st.faim = faim
    if faim then st.dFaim = math.abs(faim - st.dFaim) < 0.05 and faim or Lerp(k(6), st.dFaim, faim) end
    st.dMon = math.abs(money - st.dMon) < 1 and money or Lerp(k(4.5), st.dMon, money)

    local wep = ply:GetActiveWeapon()
    if IsValid(wep) then
        local clip = wep:Clip1()
        if wep ~= st.wep then
            st.wep, st.switchT, st.clip = wep, now, clip
        else
            if clip < st.clip then st.shotT = now elseif clip > st.clip and st.clip >= 0 then st.relDoneT = now end
            st.clip = clip
        end
    else
        st.wep = nil
    end
end


local GRAD = Material("gui/gradient")
local function drawVignette(now, critical, hurt)
    if not critical then return end
    local pulse = 0.4 + 0.25 * math.sin(now * 5)
    local v = math.max(hurt * 0.85, pulse)
    if v < 0.02 then return end
    local th = H * 0.3
    surface.SetMaterial(GRAD)
    surface.SetDrawColor(240, 106, 90, 140 * v)
    surface.DrawTexturedRect(0, 0, th, H)
    surface.DrawTexturedRectUV(W - th, 0, th, H, 1, 0, 0, 1)
    surface.DrawTexturedRectRotated(W / 2, th / 2, th, W, -90)
    surface.DrawTexturedRectRotated(W / 2, H - th / 2, th, W, 90)
end



local BULLES = { -0.4, 0.04, 0.42 }
local function drawVitals(ply, now)
    local maxHp = math.max(1, ply:GetMaxHealth())
    local maxAr = math.max(1,st.armorCapacity)
    local frac = math.Clamp(st.dHp / maxHp, 0, 1)
    local gfrac = math.Clamp(st.gHp / maxHp, 0, 1)
    local afrac = math.Clamp(st.dAr / maxAr, 0, 1)
    local low = st.hp / maxHp <= 0.25
    local hpCol = low and RED or LAGON
    local hD, lD, aD = now - st.hitT, now - st.healT, now - st.arHitT
    local hurt = ex(hD, 4.4)
    local beat = low and (math.max(0, math.sin(now * 6.5)) ^ 6) * 0.07 or 0
    local cx, cy = S(102), H - S(98)


    local px, py, ph = S(134), cy - S(43), S(48)
    local num, maxs = entier(st.dHp), sur("/", maxHp)
    local nw, mw = tw(num, "KavenHUD8a_27"), tw(maxs, "KavenHUD8a_13")
    local pw = S(42 + 20 + 6) + nw + S(4) + mw + S(22)
    local hs = 1 + sp(lD, 0.1, 20, 6)
    local eh, el = ex(hD, 5), ex(lD, 4)
    pushX(px, py + ph / 2, hs, hs, 0, sp(hD, 8, 48, 8) * s, 0)
    if eh > 0.02 then local g = S(4) * eh roundedBox(math.floor(ph / 2 + g), px - g, py - g, pw + g * 2, ph + g * 2, A(RED, 255 * eh)) end
    if el > 0.02 then local g = S(5) * el roundedBox(math.floor(ph / 2 + g), px - g, py - g, pw + g * 2, ph + g * 2, A(LAGON, 170 * el)) end
    pill(px, py, pw, ph, CHALK, INK, S(3.5), true)
    drawHeart(px + S(52), py + ph / 2, S(20), hpCol, S(1.4))
    txt(num, "KavenHUD8a_27", px + S(68), py + ph / 2, low and REDD or INK, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    txt(maxs, "KavenHUD8a_13", px + S(68) + nw + S(4), py + ph / 2 + S(5), A(INK, 115), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    popX()


    local kx, ky, kh = px + S(34), cy + S(13), S(30)
    local an = entier(st.dAr)
    local kw = S(9 + 15 + 7 + 82 + 7) + tw(an, "KavenHUD8a_15") + S(12)
    pushX(kx, ky, 1, 1, 0, sp(aD, 6, 52, 9) * s, 0)
    roundedBox(math.floor(kh / 2), kx + S(2), ky + S(2), kw, kh, OMBRE180)
    roundedBox(math.floor(kh / 2), kx, ky, kw, kh, A(CHALK, 90))
    roundedBox(math.floor(kh / 2 - S(2)), kx + S(2), ky + S(2), kw - S(4), kh - S(4), INK)
    drawShield(kx + S(16.5), ky + kh / 2, S(15), CHALK)
    local sx0 = kx + S(31)
    for i = 0, 4 do
        local x, f = sx0 + S(i * 17), math.Clamp(afrac * 5 - i, 0, 1)
        roundedBox(S(3), x, ky + kh / 2 - S(5), S(14), S(10), A(CHALK, 36))
        if f > 0 then roundedBox(math.min(S(3), S(7) * f), x, ky + kh / 2 - S(5), S(14) * f, S(10), CHALK) end
    end
    txt(an, "KavenHUD8a_15", sx0 + S(89), ky + kh / 2, CHALK, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    popX()




    if st.faim then
        local fx, fy, fh = kx, ky + kh + S(6), S(28)
        local ffrac = math.Clamp(st.dFaim / 100, 0, 1)
        local vide, basse = st.faim <= 0, st.faim < 25
        local pulse = 0.5 + 0.5 * math.sin(now * 3.5)
        local fcol = vide and RED or (basse and SAUMON or GOLD)
        local fn = entier(st.faim)
        local fw = S(9 + 15 + 7 + 82 + 7) + tw(fn, "KavenHUD8a_15") + S(12)
        local fs = 1 + sp(now - st.faimT, 0.08, 20, 6)
        pushX(fx, fy + fh / 2, fs, fs, 0)
        roundedBox(math.floor(fh / 2), fx + S(2), fy + S(2), fw, fh, OMBRE180)
        roundedBox(math.floor(fh / 2), fx, fy, fw, fh, vide and A(RED, 255 * (0.35 + 0.65 * pulse)) or A(CHALK, 90))
        roundedBox(math.floor(fh / 2 - S(2)), fx + S(2), fy + S(2), fw - S(4), fh - S(4), INK)
        drawPizza(fx + S(16.5), fy + fh / 2, S(15), fcol)
        local fx0 = fx + S(31)
        for i = 0, 4 do
            local x, f = fx0 + S(i * 17), math.Clamp(ffrac * 5 - i, 0, 1)
            roundedBox(S(3), x, fy + fh / 2 - S(5), S(14), S(10), A(CHALK, 36))
            if f > 0 and not vide then

                local c = (basse and f < 1) and A(SAUMON, 255 * (0.35 + 0.65 * pulse)) or fcol
                roundedBox(math.min(S(3), S(7) * f), x, fy + fh / 2 - S(5), S(14) * f, S(10), c)
            end
        end
        txt(fn, "KavenHUD8a_15", fx0 + S(89), fy + fh / 2, vide and RED or (basse and SAUMON or CHALK), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        popX()
    end


    local R = S(50) * (1 + beat + hurt * 0.04)
    local rot = math.rad(9 + math.sin(now * 38) * hurt * 7)
    local geometry=vitalsGeometry(cx,cy,R,rot)
    local inner,outer,shadow=geometry.inner,geometry.outer,geometry.shadow
    starFill(cx+S(2),cy+S(3),shadow,INK)
    starFill(cx,cy,outer,INK)
    local bandOuter,bandInner=geometry.bandOuter,geometry.bandInner



    if afrac < 1 then
        starFill(cx, cy, bandOuter, TRACK)
        starFill(cx, cy, bandInner, INK)
    end
    if afrac >= 1 then starFill(cx, cy, bandOuter, CHALK) starFill(cx, cy, bandInner, INK)
    elseif afrac > 0 then polygonBand(bandOuter,bandInner,CHALK,afrac) end
    local af=ex(aD,7)
    if af>.02 then polygonBand(bandOuter,bandInner,A(CHALK,110*af),1)end

    local top, bot = cy - R * 1.02, cy + R * 1.02
    local x0, x1 = cx - R * 1.05, cx + R * 1.05
    local amp = S(2.5 + hurt * 8)
    local lvl = bot - frac * (bot - top)
    maskBegin()
    starFill(cx, cy, inner, INK2)
    maskUse()
    water(x0, x1, bot - gfrac * (bot - top), bot, S(1.5), now * 2, 1.2, A(GOLD, 230))
    water(x0, x1, lvl - S(2), bot, amp * 0.8, -now * 2.2 + 1.3, 1.1, A(LAGONL, 140))
    water(x0, x1, lvl, bot, amp, now * 3, 1.5, hpCol)
    local span = math.max(1, bot - lvl)
    for i = 0, 2 do
        local by = bot - ((now * S(17) + i * S(28)) % span)
        if by > lvl + S(5) then circle(cx + BULLES[i + 1] * R + math.sin(now * 2 + i) * S(2), by, S(1.5 + i * 0.5), A(CHALK, 120)) end
    end
    local gx, gy = -0.28 * R, -0.48 * R
    ellipse(cx + gx * math.cos(rot) - gy * math.sin(rot), cy + gx * math.sin(rot) + gy * math.cos(rot), R * 0.3, R * 0.11, rot - math.rad(32), A(CHALK, 40))
    maskEnd()

    pushX(cx, cy, 1, 1, -9)
    txt("K", "KavenHUD8a_44", cx + S(3), cy + S(3), INK, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, S(3), INK)
    txt("K", "KavenHUD8a_44", cx, cy, CHALK, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, S(3), INK)
    popX()


    local u = R / 100
    if hD >= 0 and hD < 0.9 then
        for i = 0, 5 do
            local vx, vy = (i - 2.5) * 34, 190 + (i % 3) * 45
            local x = cx + ((60 + i * 16) - 100 + vx * hD) * u
            local y = lvl + (-vy * hD + 460 * hD * hD) * u
            local r, a = (i % 2 == 1 and 4 or 6) * u, 255 * (1 - hD / 0.9)
            circle(x, y, r + 3 * u, A(INK, a)) circle(x, y, r, A(hpCol, a))
        end
    end

    if aD >= 0 and aD < 0.7 then
        for i, ang in ipairs({ 25, 75, 130, 200, 300 }) do
            local a = math.rad(ang)
            local dist = (112 + aD * (170 + i * 20)) * u
            local x, y = cx + math.sin(a) * dist, cy - math.cos(a) * dist + 240 * aD * aD * u
            local al, r = 255 * (1 - aD / 0.7), math.rad(ang + aD * 720)
            rquad(x, y, 17 * u, 9 * u, r, A(INK, al)) rquad(x, y, 14 * u, 6 * u, r, A(CHALK, al))
        end
    end

    local pD = now - st.popT
    if pD >= 0 and pD < 1.6 and st.popAmt ~= 0 then
        local life = 1 - pD / 1.6
        local a = life > 0.2 and 255 or 255 * life / 0.2
        local t = (st.popAmt > 0 and "+" or "") .. st.popAmt
        local sc = pD < 0.15 and 1 + (0.15 - pD) / 0.15 * 0.4 or 1
        local fx, fy = S(208), py - S(6) - (1 - life) * S(38)
        pushX(fx, fy, sc, sc, 0)
        txt(t, "KavenHUD8a_24", fx + S(2), fy + S(2), A(INK, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM, S(2.5), A(INK, a))
        txt(t, "KavenHUD8a_24", fx, fy, A(st.popAmt < 0 and RED or LAGONL, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM, S(2.5), A(INK, a))
        popX()
    end
end





local RELOAD_ACTS = {}
for _, act in ipairs({ ACT_VM_RELOAD, ACT_VM_RELOAD_SILENCED, ACT_VM_RELOAD_EMPTY, ACT_VM_RELOAD_DEPLOYED, ACT_SHOTGUN_RELOAD_START, ACT_SHOTGUN_RELOAD_FINISH }) do if act then RELOAD_ACTS[act] = true end end





local etiquetteVue,versionEtiquette=nil,0
local function ammoCacheKey(ply,wep,now,tick)
    local ammo=wep:GetPrimaryAmmoType()
    local reserve=ammo>=0 and ply:GetAmmoCount(ammo) or 0
    if wep.GetInfiniteAmmo and wep:GetInfiniteAmmo() then reserve=999999 end
    local vm=ply:GetViewModel()
    local reloading=IsValid(vm) and RELOAD_ACTS[vm:GetSequenceActivity(vm:GetSequence())]



    local animated=reloading or now-st.shotT<=2.5 or now-st.switchT<=2.5 or now-st.relDoneT<=2.5
    local label=wep:GetPrintName() or wep:GetClass()
    if label~=etiquetteVue then etiquetteVue=label versionEtiquette=(versionEtiquette+1)%1000 end



    return (animated and tick or -1) + wep:EntIndex() * 1e7 + math.min(wep:Clip1(), 999) * 1e11,
        math.min(ammo, 999999) + math.min(reserve, 999999) * 1e6 + versionEtiquette * 1e12
end

local function ease(x) x = math.Clamp(x, 0, 1) return 1 - (1 - x) ^ 3 end






local RECT_T, POINTE_T, RRECT_T = vertices(4), vertices(7), vertices(44)
local XF_T = { [4] = vertices(4), [7] = vertices(7), [44] = vertices(44) }
local function rectPts(x, y, w, h)
    local v = RECT_T
    v[1].x, v[1].y = x, y
    v[2].x, v[2].y = x + w, y
    v[3].x, v[3].y = x + w, y + h
    v[4].x, v[4].y = x, y + h
    return v
end
local ARCS = { { 1, -1, -90 }, { 1, 1, 0 }, { -1, 1, 90 }, { -1, -1, 180 } }
local function rrectPts(x, y, w, h, r)
    local v, seg, n = RRECT_T, 10, 0
    r = math.min(r, w / 2, h / 2)
    for k = 1, 4 do
        local a = ARCS[k]

        local cx = a[1] > 0 and (x + w - r) or (x + r)
        local cy = a[2] > 0 and (y + h - r) or (y + r)
        for i = 0, seg do
            local ang = math.rad(a[3] + i / seg * 90)
            n = n + 1
            local p = v[n]
            p.x, p.y = cx + math.cos(ang) * r, cy + math.sin(ang) * r
        end
    end
    return v
end

local function xf(v, ox, oy, rot, ty)
    local c, sn = math.cos(rot), math.sin(rot)
    local n = #v
    local out = XF_T[n]
    for i = 1, n do
        local p, o = v[i], out[i]
        local x, y = p.x - ox, p.y - oy
        o.x, o.y = ox + x * c - y * sn, oy + ty + x * sn + y * c
    end
    return out
end

local TIP = { 13,1, 16,1.6, 18.2,2.7, 19,4, 18.2,5.3, 16,6.4, 13,7 }

local function pointe(ox, oy, k, cxl, cyl, grow)
    local v, n = POINTE_T, 0
    for i = 1, #TIP, 2 do
        local x, y = TIP[i] - cxl, TIP[i + 1] - cyl
        local l = math.sqrt(x * x + y * y)
        local g = (l > 0 and grow and grow ~= 0) and (l + grow) / l or 1
        n = n + 1
        v[n].x, v[n].y = ox + x * g * k, oy + y * g * k
    end
    return v
end

local function drawMag(ox, oy, x0, y0, rot, ty, count, off)
    poly(xf(rrectPts(x0 + S(3), y0 + S(3), S(34), S(80), S(8)), ox, oy, rot, ty), INK)
    poly(xf(rrectPts(x0, y0, S(34), S(80), S(8)), ox, oy, rot, ty), INK)
    poly(xf(rrectPts(x0 + S(3.5), y0 + S(3.5), S(27), S(73), S(5.5)), ox, oy, rot, ty), CHALK)
    poly(xf(rectPts(x0 + S(5), y0 + S(14), S(2), S(40)), ox, oy, rot, ty), A(INK, 30))
    poly(xf(rectPts(x0 + S(27), y0 + S(14), S(2), S(40)), ox, oy, rot, ty), A(INK, 30))
    poly(xf(rrectPts(x0 + S(7), y0 + S(6), S(20), S(58), S(4)), ox, oy, rot, ty), INK)
    maskBegin()
    poly(xf(rrectPts(x0 + S(9), y0 + S(8), S(16), S(54), S(3)), ox, oy, rot, ty), INK2)
    maskUse()
    for i = 0, count - 1 do
        local bx, by = x0 + S(8), y0 + S(6) + S(i * 8) + off
        poly(xf(rectPts(bx + S(0.2), by + S(0.3), S(12.2), S(7.4)), ox, oy, rot, ty), INK)
        poly(xf(rectPts(bx + S(1.6), by + S(1.7), S(9.4), S(4.6)), ox, oy, rot, ty), GOLD)
        poly(xf(pointe(bx + S(14.4), by + S(4), S(0.9), 16, 4, 1.4), ox, oy, rot, ty), INK)
        poly(xf(pointe(bx + S(14.4), by + S(4), S(0.9), 16, 4, 0), ox, oy, rot, ty), POINTE)
        poly(xf(rectPts(bx + S(2.3), by + S(2.2), S(8), S(1.1)), ox, oy, rot, ty), A(CHALK, 128))
    end
    maskEnd()
    poly(xf(rrectPts(x0 - S(2), y0 + S(70), S(38), S(12), S(5)), ox, oy, rot, ty), INK)
end

local function drawAmmo(ply, now)
    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) then return end
    local clip, maxc = wep:Clip1(), wep:GetMaxClip1()
    local at = wep:GetPrimaryAmmoType()
    local res = at >= 0 and ply:GetAmmoCount(at) or 0
    if clip < 0 then
        if res <= 0 then return end
        clip, maxc, res = res, res, nil
    end
    if maxc <= 0 then maxc = math.max(1, clip) end

    local reloading, rf = false, 0
    local vm = ply:GetViewModel()
    if IsValid(vm) and RELOAD_ACTS[vm:GetSequenceActivity(vm:GetSequence())] then reloading, rf = true, math.Clamp(vm:GetCycle(), 0, 1) end

    local lowAmmo = clip <= math.ceil(maxc * 0.3)
    local sD, wD, rD = now - st.shotT, now - st.switchT, now - st.relDoneT
    local kick = math.Clamp(1 - sD * 7, 0, 1)
    local e = (sD >= 0 and sD < 0.14) and ease(sD / 0.14) or 1
    local drop = (wD >= 0 and wD < 1.5) and -S(40) * math.exp(-wD * 7) * math.cos(wD * 18) or 0
    local bump = sp(rD, 0.1, 24, 7)


    local gx, gy = W - S(44), H - S(30)
    pushX(gx, gy, 1 + bump, 1 - sp(wD, 0.28, 20, 6) + bump, 0)



    local inf = res ~= nil and wep.GetInfiniteAmmo ~= nil and wep:GetInfiniteAmmo()
    local cs, rs = entier(clip), res and (inf and "/ " or sur("/ ", res)) or ""
    local cw = math.max(tw(cs, "KavenHUD8a_32"), S(38))
    local rw = res and tw(rs, "KavenHUD8a_16") + (inf and tw("∞", "KavenHUD8a_inf") or 0) or 0
    local h = S(54)
    local w = S(20) + cw + (res and S(6) + rw or 0) + S(40)
    local x, y = W - S(64) - w, gy - h
    pill(x, y, w, h, CHALK, INK, S(3.5), true)
    local nr = x + S(20) + cw
    local ks = 1 + math.Clamp(1 - sD * 8, 0, 1) * 0.16
    pushX(nr, y + h / 2, ks, ks, 0)
    txt(cs, "KavenHUD8a_32", nr, y + h / 2, clip == 0 and REDD or (lowAmmo and AMBER or INK), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    popX()
    if res then txt(rs, "KavenHUD8a_16", nr + S(6), y + h / 2 + S(5), (res == 0 and not inf) and REDD or LAGOND, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
    if inf then txt("∞", "KavenHUD8a_inf", nr + S(6) + tw(rs, "KavenHUD8a_16"), y + h / 2 + S(4), LAGOND, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end


    local label=wep:GetPrintName()or wep:GetClass()
    if label:sub(1,1)=="#"then label=label:sub(2)end
    local name = reloading and "Recharge..." or language.GetPhrase(label)
    local th = S(24)
    local nameWidth=tw(name,"KavenHUD8a_12")
    local tww = math.min(S(270),nameWidth + S(22))
    local tx, ty = x + S(18), y - S(15)
    roundedBox(math.floor(th / 2), tx + S(2), ty + S(2), tww, th, OMBRE150)
    roundedBox(math.floor(th / 2), tx, ty, tww, th, INK)
    local nameScale=math.min(1,(tww-S(18))/math.max(1,nameWidth))
    pushX(tx+tww/2,ty+th/2,nameScale,nameScale,0)
    txt(name, "KavenHUD8a_12", tx + tww / 2, ty + th / 2, reloading and GOLD or LAGONL, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    popX()


    local rel = reloading and rf or 0
    local magY = 0
    if reloading then magY = rel < 0.35 and ease(rel / 0.35) * S(90) or (rel < 0.6 and S(90) or S(90) * (1 - ease((rel - 0.6) / 0.4))) end
    local visible = not (reloading and rel >= 0.3 and rel < 0.62)
    local count = (reloading and rel > 0.55) and math.min(maxc, 7) or math.min(clip, 7)
    if visible then
        drawMag(W - S(64), H - S(28), W - S(81), H - S(108), math.rad(9 - kick * 6), magY + drop, count, reloading and 0 or (1 - e) * S(8))
    end


    local p = sD / 0.5
    if sD >= 0 and p < 1 and not reloading then
        local bx, by = W - S(68) + S(34) * p, H - S(109) + S(-70 * p + 120 * p * p)
        local a, r = 255 * (1 - p * p), math.rad(p * 560)
        rquad(bx, by, S(10), S(16), r, A(INK, a)) rquad(bx, by, S(6.8), S(12.8), r, A(GOLD, a))
    end
    popX()
end



local targets,materials,regionCache={},{},{}
local targetKeys={}
local function target(name,w,h)
 w=math.ceil(w/16)*16 h=math.ceil(h/16)*16

 local kn=targetKeys[name] if not kn then kn={} targetKeys[name]=kn end
 local kw=kn[w] if not kw then kw={} kn[w]=kw end
 local key=kw[h] if not key then key=name.."_"..w.."x"..h kw[h]=key end
 if not targets[key]then
  targets[key]=GetRenderTargetEx("kaven_hud8a_r4_"..key,w,h,RT_SIZE_LITERAL,MATERIAL_RT_DEPTH_SEPARATE,bit.bor(4,8,256,512),0,IMAGE_FORMAT_BGRA8888)
 end
 return targets[key]
end
local function rtMaterial(rt)
 local name=rt:GetName()
 if not materials[name]then
  materials[name]=CreateMaterial(name.."_material","UnlitGeneric",{
   ["$basetexture"]=name,["$translucent"]="1",["$vertexcolor"]="1",["$vertexalpha"]="1",["$ignorez"]="1",["$nolod"]="1"})
 end
 return materials[name]
end
hook.Add("OnScreenSizeChanged","KavenHUD_Regions",function() for k in pairs(regionCache) do regionCache[k]=nil end end)
local function smoothRegion(name,key,x,y,w,h,drawFn,key2)

 local factor=(w*4<=4096 and h*4<=2048)and 4 or 2
 local rw,rh=math.ceil(w*factor/2)*2,math.ceil(h*factor/2)*2
 local m=regionCache[name]
 if not m or m.key~=key or m.key2~=key2 then
  local hi=target("high",rw,rh)
  local lo=target(name,rw/2,rh/2)
  if not hi or not lo or hi:Width()<rw or hi:Height()<rh or lo:Width()<rw/2 or lo:Height()<rh/2 then
   HUD.Smoothed=false drawFn()return
  end
  local clipping=DisableClipping(true)
  render.PushRenderTarget(hi)
  render.OverrideAlphaWriteEnable(true,true)render.Clear(0,0,0,0,true,true)
  cam.Start2D()
  render.OverrideBlend(true,BLEND_SRC_ALPHA,BLEND_ONE_MINUS_SRC_ALPHA,BLENDFUNC_ADD,BLEND_ONE,BLEND_ONE_MINUS_SRC_ALPHA,BLENDFUNC_ADD)
  local matrix=mX
  matrix:Identity()
  matrix:SetField(1,1,factor)matrix:SetField(2,2,factor)
  matrix:SetField(1,4,-x*factor)matrix:SetField(2,4,-y*factor)
  cam.PushModelMatrix(matrix)drawFn()cam.PopModelMatrix()
  render.OverrideBlend(false)cam.End2D()
  render.OverrideAlphaWriteEnable(false,false)render.PopRenderTarget()
  render.PushRenderTarget(lo)
  render.OverrideAlphaWriteEnable(true,true)render.Clear(0,0,0,0)
  cam.Start2D()
  render.OverrideBlend(true,BLEND_ONE,BLEND_ZERO,BLENDFUNC_ADD,BLEND_ONE,BLEND_ZERO,BLENDFUNC_ADD)
  surface.SetMaterial(rtMaterial(hi))surface.SetDrawColor(255,255,255,255)
  surface.DrawTexturedRectUV(0,0,rw/2,rh/2,0,0,rw/hi:Width(),rh/hi:Height())
  render.OverrideBlend(false)cam.End2D()
  render.OverrideAlphaWriteEnable(false,false)render.PopRenderTarget()
  DisableClipping(clipping)
  if not m then m={} regionCache[name]=m end
  m.key,m.key2,m.rt,m.w,m.h,m.u,m.v,m.factor=key,key2,lo,rw/factor,rh/factor,rw/2/lo:Width(),rh/2/lo:Height(),factor
 end
 HUD.Smoothed=true
 surface.SetMaterial(rtMaterial(m.rt))surface.SetDrawColor(255,255,255,255)
 render.OverrideBlend(true,BLEND_ONE,BLEND_ONE_MINUS_SRC_ALPHA,BLENDFUNC_ADD)
 surface.DrawTexturedRectUV(x,y,m.w,m.h,0,0,m.u,m.v)
 render.OverrideBlend(false)
end


local HIDE = { CHudHealth = true, CHudBattery = true, CHudAmmo = true, CHudSecondaryAmmo = true, DarkRP_LocalPlayerHUD = true, CHudCrosshair = true, DarkRP_HUD = true, DarkRP_EntityDisplay = true, DarkRP_ZombieInfo = true }
hook.Add("HUDShouldDraw", "KavenHUD_Hide", function(name)
    if HIDE[name] and cvEnable:GetBool() then return false end
end)

local lastT = RealTime()

local cvDrawHud = GetConVar("cl_drawhud")

local dessinVitals = {}
dessinVitals.f = function() pushX(0,H,VITALS_SCALE,VITALS_SCALE,0)drawVitals(dessinVitals.ply,dessinVitals.now)popX() end
local dessinAmmo = {}
dessinAmmo.f = function() drawAmmo(dessinAmmo.ply,dessinAmmo.now) end
hook.Add("HUDPaint", "KavenHUD_Paint", function()
    if not cvEnable:GetBool() then return end
    if cvDrawHud and not cvDrawHud:GetBool() then return end
    if hook.Run("HUDShouldDraw","KavenHUD") == false then return end
    if KAVEN.Interface and KAVEN.Interface.DessinerNotifications then KAVEN.Interface.DessinerNotifications() end
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then st.init=false st.moneyReady=false st.armorCapacity=0 return end
    local wep = ply:GetActiveWeapon()
    if IsValid(wep) and wep:GetClass() == "gmod_camera" then return end

    W, H, s = ScrW(), ScrH(), math.min(ScrW() / 1920, ScrH() / 1080)
    local now = RealTime()
    local dt = math.Clamp(now - lastT, 0, 0.1)
    lastT = now
    update(ply, now, dt)

    render.PushFilterMag(TEXFILTER.LINEAR)
    render.PushFilterMin(TEXFILTER.LINEAR)
    drawVignette(now, st.hp>0 and st.hp<=5, ex(now - st.hitT, 4.4))
    local tick=math.floor(now*60)

    dessinVitals.ply, dessinVitals.now = ply, now




    local anime = now - st.hitT < 2.5 or now - st.healT < 2.5 or now - st.arHitT < 2.5 or now - st.popT < 1.6
        or math.abs(st.dHp - st.hp) > 0.05 or math.abs(st.gHp - st.dHp) > 0.05 or math.abs(st.dAr - st.ar) > 0.05
        or st.hp <= math.max(1, ply:GetMaxHealth()) * 0.25
        or (st.faim ~= nil and (st.faim < 25 or now - st.faimT < 2.5 or math.abs(st.dFaim - st.faim) > 0.05))



    local tickV = anime and tick or math.floor(now * 15) * 4

    smoothRegion("vitals",tickV*1e6+st.hp*1000+st.ar,0,H-S(260*VITALS_SCALE),S(430*VITALS_SCALE),S(260*VITALS_SCALE),dessinVitals.f,st.faim and (st.faim+1) or 0)
    if KAVEN.Money then KAVEN.Money.Draw()end
    if IsValid(wep)and(wep:Clip1()>=0 or(wep:GetPrimaryAmmoType()>=0 and ply:GetAmmoCount(wep:GetPrimaryAmmoType())>0))then
     dessinAmmo.ply, dessinAmmo.now = ply, now
     local k1,k2=ammoCacheKey(ply,wep,now,tick)
     smoothRegion("ammo",k1,W-S(520),H-S(240),S(520),S(240),dessinAmmo.f,k2)
    end
    render.PopFilterMin()
    render.PopFilterMag()
end)

function HUD.Snapshot()
 return {version=HUD.Version,revision=HUD.Revision,smoothed=HUD.Smoothed,health=st.hp,armor=st.ar,armorCapacity=st.armorCapacity,armorFraction=math.Clamp(st.dAr/math.max(1,st.armorCapacity),0,1),criticalHealth=st.hp>0 and st.hp<=5,money=st.money,displayHealth=st.dHp,displayArmor=st.dAr,displayMoney=st.dMon,moneyReady=st.moneyReady,clip=st.clip,weapon=IsValid(st.wep)and st.wep:GetClass()or nil,hitTime=st.hitT,healTime=st.healT,armorHitTime=st.arHitT,gainTime=st.gainT,shotTime=st.shotT,reloadTime=st.relDoneT,hunger=st.faim,displayHunger=st.dFaim,scale=s,vitalsScale=VITALS_SCALE,fontFactor=fontFactor}
end
function HUD.Destroy()
 if heartMesh then heartMesh:Destroy() heartMesh = nil end
 hook.Remove("HUDPaint","KavenHUD_Paint")
 hook.Remove("HUDShouldDraw","KavenHUD_Hide")
 hook.Remove("OnScreenSizeChanged","KavenHUD_Fonts")
 hook.Remove("InitPostEntity","KavenHUD_Fonts")
end
concommand.Add("kaven_hud_version",function() MsgN("[Kaven HUD] "..HUD.Version) end)


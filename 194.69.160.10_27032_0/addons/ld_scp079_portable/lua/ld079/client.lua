-- oink.industries
-- lua source: addons/ld_scp079_portable/lua/ld079/client.lua
local P = LD079
-- Garder la vue stable pendant la rotation, sans modifier les deltas souris envoyés au serveur.
local fixedView
hook.Add("CreateMove","LD079.Rotate",function(cmd)
    local p = LocalPlayer()
    if not cmd:KeyDown(IN_ATTACK) or not cmd:KeyDown(IN_USE) or not IsValid(p)
        or not p:GetNWBool("079.Grip") or P.editor(p)~="physgun" then
        fixedView = nil
        return
    end
    fixedView = fixedView or cmd:GetViewAngles()
    cmd:SetViewAngles(fixedView)
end)
local mint,dim,shade,amber = Color(135,255,194),Color(49,118,92),Color(13,31,29),Color(255,168,79)
local scan,noise = Color(9,24,21,72),Color(88,207,225,48)
local function rect(c,x,y,w,h)
    surface.SetDrawColor(c)
    surface.DrawRect(x,y,w,h)
end

-- Plan du verre dans le repère compilé. 100 pixels par unité (Vector, Angle, Entity, Weapon?).
function P.screen(pos,a,source,w)
    if not IsValid(source) or pos:DistToSqr(EyePos()) > 600^2 then return end
    local at,rot = LocalToWorld(Vector(2.74,-.8,5.74),Angle(0,90,90),pos,a)
    local t = CurTime()
    local talking = source:GetNWFloat("079.Speech",0) > t
    local reading = IsValid(w) and w:GetNWBool("079.Hacking")
    local glow = reading and amber or mint
    local jump = t%6 < .16 and 12*math.sin(t*90) or 0
    local blink = t%4.7 < .13
    cam.Start3D2D(at,rot,.01)
    rect(shade,-244,-186,488,372)
    rect(dim,-214,-156,428,3)
    for side=-1,1,2 do
        local x = side*94+jump+math.floor(math.sin(t*.8)*3)*4
        local h = blink and 5 or reading and 18 or 43
        rect(dim,x-44,-52-h/2,88,h+6)
        rect(glow,x-36,-55-h/2,72,h)
        if reading then rect(glow,x-42,-88,84,6) end
    end
    for i=-12,12 do
        local h = talking and 12+78*math.abs(math.sin(t*21+i*.53)*math.cos(t*9-i*.31)) or 7+4*math.cos(t*3+i)
        rect(glow,i*15-5-jump,64-h/2,10,h)
    end
    rect(dim,-208,137,416,9)
    if reading then
        local f = 1-(w:GetNWFloat("079.Deadline")-t)/math.max(.1,w:GetNWFloat("079.Time"))
        rect(amber,-208,137,416*math.Clamp(f,0,1),9)
    end
    for y=-182,182,7 do rect(scan,-240,y,480,2) end
    rect(dim,-225,(t*92)%340-170,450,2)
    cam.End3D2D()
    local led = LocalToWorld(Vector(3.15,3,1.72),angle_zero,pos,a)
    cam.Start3D2D(led,rot,.01)
    rect(reading and t%0.25<0.12 and amber or mint,-23,-7,46,14)
    cam.End3D2D()
end

local labels = {
    extract="Maintenez E pour extraire la disquette", pickup="E pour récupérer le lecteur",
    connect="Maintenez E pour connecter SCP-079", returnDisk="Maintenez E pour replacer la disquette",
    purge="Maintenez E pour purger le cœur · 10 min"
}
local function clock(seconds)
    local s = math.max(0,math.ceil(seconds))
    return string.format("%02d:%02d",math.floor(s/60),s%60)
end
local nextActionRefresh = 0
local sampledPlayer, sampledTool
local sampledAction, sampledDuration, sampledZone

-- Interaction locale et diagnostic réservé aux IA (aucune entrée réseau client).
hook.Add("HUDPaint","LD079.Portable",function()
    local p = LocalPlayer()
    local LDUI = _G.LDUI
    if not LDUI or not IsValid(p) then return end
    local S,C = LDUI.S,LDUI.C
    local now = CurTime()
    local failure = GetGlobalFloat("079.Failure",0)
    local purge = GetGlobalFloat("079.Purge",0)
    local ai = p:Team() == TEAM_IA
    local title,body,progress,statusY
    local tool = P.editor(p)
    local realNow = RealTime()
    -- Sample HUD targeting at 20 Hz. Progress remains interpolated every frame.
    if realNow >= nextActionRefresh or p ~= sampledPlayer or tool ~= sampledTool then
        nextActionRefresh = realNow + 0.05
        sampledPlayer, sampledTool = p, tool
        sampledAction, sampledDuration = P.action(p)
        sampledZone = tool and P.aimZone(p,p:GetEyeTrace(),320) or nil
    end
    local action,duration = sampledAction,sampledDuration
    local zone = IsValid(sampledZone) and sampledZone or nil
    if p:GetNWFloat("079.ResultUntil",0)>now then
        title,body = "SCP-079 · Lecteur portable",p:GetNWString("079.Result")
    elseif zone and not P.zoneLocked(zone) and (not action or tool=="permaprops") then
        title = zone:GetClass()=="ld079_home" and "SCP-079 · Confinement" or "SCP-079 · Terminal"
        body = tool=="remover" and "Clic gauche · Supprimer la zone" or "Clic maintenu · Déplacer     E + souris · Tourner"
        if tool=="permaprops" then
            body = zone:GetNWBool("PermaProps") and "PermaProps · R pour actualiser · Clic droit pour supprimer"
                or "PermaProps · Clic gauche pour enregistrer le terminal"
            if zone:GetClass()=="ld079_home" then body = "PermaProps est réservé aux terminaux." end
        end
    elseif failure > 0 and (ai or p:Team() == TEAM_SCP079) then
        -- Sous le panneau du relais (weapon_ld_site_ai), avec une marge de 16 unités LDUI.
        statusY = math.floor(ScrH() * 0.64) + S(ai and 140 or 160) + S(16)
        local left = failure-now
        title = left > 0 and "ASTRA · Défaillance dans "..clock(left) or "ASTRA · Hors ligne"
        body = purge > 0 and "Purge en cours · "..clock(purge-now) or "SCP-079 · Connecté"
        if ai and left > 0 then
            local f = 1-left/300
            local step = math.floor(now*13)
            if step%13 < 1+f*7 then
                for i=1,1+f*9 do rect(noise,0,(step*73+i*157)%ScrH(),ScrW(),S(1+f*5)) end
            end
        end
    elseif action then
        local busy = GetGlobalEntity("079.Busy")
        title = action=="purge" and "ASTRA · Cœur compromis" or "SCP-079 · Support amovible"
        body = labels[action]
        if IsValid(busy) then
            if busy == p and duration>0 then progress = 1-(GetGlobalFloat("079.End")-now)/duration
            else body = "Intervention en cours" end
        end
    elseif purge > 0 then
        local tr = p:GetEyeTrace()
        if IsValid(tr.Entity) and tr.Entity:GetClass()=="ld_astra_dock" and tr.HitPos:DistToSqr(p:EyePos())<120^2 then
            title,body,progress = "ASTRA · Purge en cours",clock(purge-now).." avant restauration",1-(purge-now)/600
        end
    elseif GetGlobalEntity("079.Owner")==p and IsValid(p:GetActiveWeapon()) and p:GetActiveWeapon():GetClass()==P.weapon then
        title,body = "SCP-079 · Lecteur portable","Clic gauche maintenu · Pirater     R · Déposer"
    end
    if not title then return end
    local w,h = S(430),S(66)
    local x,y = (ScrW()-w)/2,statusY or ScrH()*(action and .56 or .76)
    LDUI.PaintBevel(x,y,w,h,S(8),C.void,C.muted)
    draw.SimpleText(title,"LD.Subhead",x+S(16),y+S(10),C.text)
    draw.SimpleText(body,"LD.Body",x+S(16),y+S(34),C.muted)
    if progress then rect(mint,x+S(10),y+h-S(5),(w-S(20))*math.Clamp(progress,0,1),S(2)) end
end)


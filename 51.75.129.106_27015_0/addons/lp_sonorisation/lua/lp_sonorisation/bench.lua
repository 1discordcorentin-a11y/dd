-- oink.industries
-- lua source: addons/lp_sonorisation/lua/lp_sonorisation/bench.lua
-- Deux mesures strictement locales. Aucun identifiant joueur, titre ou lien de flux.
local S=LP_Sono
local key="LP_SonoMeasure"
local phases={"effets actifs","effets suspendus","effets rétablis"}
local running
local function stop()
    running=nil
    S.HideForBench=nil
    hook.Remove("PostRender",key)
end
stop() -- rechargement Lua
local function stats(t)
    table.sort(t)
    return t[math.ceil(#t*.95)]*1000,t[#t]*1000
end
local keys={"A","B"}
local function audio(rows)
    for d,bus in pairs(S.Audio) do
        if IsValid(d) then
            for _,k in ipairs(keys) do
                local s=bus[k]
                if s then
                    local id="#"..d:EntIndex().." "..k
                    local r=rows[id]
                    if not r then
                        r={drift={},bands={},live=0,paused=0,waiting=0}
                        rows[id]=r
                    end
                    if not IsValid(s.ch) or s.ready~=s.count then r.waiting=r.waiting+1
                    elseif s.live then r.live=r.live+1
                    elseif s.hold>0 then r.paused=r.paused+1
                    else
                        local len=s.ch:GetLength()
                        if len>0 and s.aligned then
                            local pos=s.ch:GetTime()
                            local target=math.max(0,(CurTime()-s.start)*s.rate)
                            r.drift[#r.drift+1]=S.LoopDistance(pos,target,len)
                            local gap=0
                            for i=2,s.count do
                                local part=s.parts[i]
                                if IsValid(part) then gap=math.max(gap,S.LoopDistance(pos,part:GetTime(),len))
                                else gap=nil break end
                            end
                            if not gap then r.waiting=r.waiting+1
                            elseif s.count>1 then r.bands[#r.bands+1]=gap end
                        else r.waiting=r.waiting+1 end
                    end
                end
            end
        end
    end
end
local function measure(compare)
    if running then stop() print("[LP] Mesure interrompue.") return end
    if compare then
        local lights=next(S.LightGroups)
        if not lights then
            for e in pairs(S.Known) do
                if IsValid(e) and e.LPKind=="ledwall" and IsValid(e:GetDesk()) and S.MotionEnabled() then lights=true break end
            end
        end
        if not S.EffectsEnabled() or not lights then
            print("[LP] Activez les effets et reliez les appareils avant la mesure.")
            return
        end
    end
    local report,rows={},{}
    local function line(s)
        report[#report+1]=s
        print("[LP] "..s)
    end
    local phase,start,prev=1,SysTime(),nil
    local nextAudio=start
    local samples,total={},0
    local path="lp_sonorisation/"..(compare and "bench" or "session")..".txt"
    running=true
    line(string.format("%dx%d | %d joueurs dont %d bots | %d équipements connus | horloge %.2f s",
        ScrW(),ScrH(),player.GetCount(),#player.GetBots(),table.Count(S.Known),CurTime()))
    print(compare and "[LP] 30 s. Gardez la caméra fixe, fermez la console." or "[LP] Suivi local de 30 s. Continuez votre soirée.")
    hook.Add("PostRender",key,function()
        local now=SysTime()
        if prev and now-prev>2 then
            stop()
            print("[LP] Mesure interrompue après une pause de rendu.")
            return
        end
        if not compare and now>=nextAudio then
            nextAudio=now+.25
            audio(rows)
        end
        if prev and prev-start>=(compare and 4 or 1) then
            local dt=now-prev
            samples[#samples+1]=dt
            total=total+dt
        end
        prev=now
        if now-start<(compare and 10 or 30) then return end
        if #samples>0 and total>0 then
            local p95=stats(samples)
            line(string.format("%s | %.1f FPS | moyenne %.2f ms | p95 %.2f ms | %d images",
                compare and phases[phase] or "Session",#samples/total,1000*total/#samples,p95,#samples))
        end
        if compare and phase<3 then
            phase,start,prev=phase+1,now,nil
            samples,total={},0
            S.HideForBench=phase==2
            return
        end
        stop()
        if not compare and not next(rows) then line("Aucune platine reçue pendant la mesure.") end
        for id,r in SortedPairs(rows) do
            line(string.format("%s | relevés en attente %d, pause %d, direct %d",id,r.waiting,r.paused,r.live))
            for _,field in ipairs({"drift","bands"}) do
                local t=r[field]
                if #t>0 then
                    local p95,peak=stats(t)
                    line(string.format("%s | %s | p95 %.1f ms | max %.1f ms | %d relevés",id,
                        field=="drift" and "écart à l’horloge" or "écart entre bandes",p95,peak,#t))
                end
            end
        end
        if S.CableStatus then line(S.CableStatus()) end
        file.CreateDir("lp_sonorisation")
        local body=table.concat(report,"\n").."\n"
        file.Write(path,body)
        print(file.Read(path,"DATA")==body and "[LP] Rapport local dans data/"..path or "[LP] Écriture du rapport impossible.")
    end)
end
concommand.Add("lp_sono_bench",function() measure(true) end)
concommand.Add("lp_sono_session",function() measure(false) end)


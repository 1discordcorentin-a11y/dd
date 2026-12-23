-- oink.industries
-- lua source: addons/kvn_ressources/lua/autorun/kaven_content_verify.lua









if SERVER then AddCSLuaFile() end
local packs={
    {id="3809430513",name="Personnages",files={"models/worker/garbage_01.mdl","models/player/suits/group1/male_07_open_tie.mdl"}},
    {id="3809430867",name="Objets et metiers",files={"models/sterling/c_enhanced_keys.mdl","models/zerochain/props_trashman/ztm_recycler.mdl","models/freeman/owain_blackjack_table.mdl"}},
    {id="3809431215",name="Voitures 1",files={"models/tdmcars/bus.mdl"}},
    {id="3809431670",name="Voitures 2",files={"models/crsk_autos/aston_martin/db11_2017.mdl"}},
    {id="3847457626",name="Armes",files={"models/weapons/darky_m/rust/w_rock.mdl"}},
    {id="3847458123",name="Accessoires",files={"models/imacpro/imacpro.mdl","models/keyboard/keyboard.mdl"}},
    {id="3809632295",name="Armes Gunsmith",files={"models/weapons/csgo/c_pist_glock_tp.mdl"}},
    {id="3847457626",name="Textures Gunsmith 1",files={"materials/csgoskins/files/antiqued/damascus.vtf"}},
    {id="3847457626",name="Textures Gunsmith 2",files={"materials/csgoskins/files/custom/ak_island_floral.vtf"}},
    {id="3847456965",name="Police",files={"models/crsk_autos/skoda/octavia_vrs_2018.mdl"}},
    {id="3847458123",name="Ajouts",files={"models/gta5/vehicles/seashark/chassis.mdl"}}
}
local function missing()
    local result={}
    for i,pack in ipairs(packs) do
        for _,path in ipairs(pack.files) do
            if not file.Exists(path,"GAME") then result[#result+1]=i break end
        end
    end
    return result
end
if SERVER then
    util.AddNetworkString("kaven_content_status")
    KavenContentStatus=KavenContentStatus or {}
    net.Receive("kaven_content_status",function(bits,ply)
        if bits>32 or CurTime()<(ply.KavenContentReportAt or 0) then return end
        ply.KavenContentReportAt=CurTime()+.1
        local mask=net.ReadUInt(11)
        KavenContentStatus[ply:SteamID64()]={missing=mask,time=os.time()}
        if mask~=0 then print("[KAVEN contenu] Fichiers manquants : "..ply:SteamID64().." (masque "..mask..")") end
    end)
    concommand.Add("kaven_contenu_clients",function(ply)
        if IsValid(ply) and not ply:IsSuperAdmin() then return end
        for _,p in ipairs(player.GetHumans()) do
            local state=KavenContentStatus[p:SteamID64()]
            local names={}
            if state then for i,pack in ipairs(packs) do if bit.band(state.missing,bit.lshift(1,i-1))~=0 then names[#names+1]=pack.name end end end
            local line=p:Nick().." : "..(not state and "verification en attente" or (#names==0 and "contenu present" or table.concat(names,", ")))
            if IsValid(ply) then ply:PrintMessage(HUD_PRINTCONSOLE,line) else print(line) end
        end
    end)
    return
end

KavenContentVerifier=KavenContentVerifier or {}
local V=KavenContentVerifier
V.Missing=missing
V.Packs=packs
local function report()
    local absent=missing()
    local mask=0
    for _,i in ipairs(absent) do mask=bit.bor(mask,bit.lshift(1,i-1)) end
    net.Start("kaven_content_status") net.WriteUInt(mask,11) net.SendToServer()
    file.CreateDir("kaven_optimisation")
    file.Write("kaven_optimisation/content_status.json",util.TableToJSON({missing=absent,time=os.time()},true))
    return absent
end
local function tell(text,kind)
    notification.AddLegacy(text,kind or NOTIFY_GENERIC,10)
    print("[KAVEN contenu] "..text)
end
function V.Check()
    if V.running then return end
    local queue=report()
    if #queue==0 then return end
    local filter=GetConVar("cl_downloadfilter")
    local allowed=GetConVar("cl_allowdownload")
    if (allowed and not allowed:GetBool()) or (filter and (filter:GetString()=="none" or filter:GetString()=="mapsonly")) then
        tell("Contenus manquants : autorise les telechargements du serveur dans les options GMod.",NOTIFY_ERROR)
        return
    end
    V.running=true
    tell("Kaven : recuperation des contenus manquants...")
    local cursor=0
    local function nextPack()
        cursor=cursor+1
        if cursor>#queue then
            V.running=false
            if #report()==0 then
                tell("Contenus recuperes. Reconnecte-toi pour recharger tous les visuels.")
            else
                tell("Contenus incomplets : relance Steam puis reconnecte-toi. Si cela persiste, contacte le staff.",NOTIFY_ERROR)
            end
            return
        end
        local pack=packs[queue[cursor]]
        local finished=false
        local function finish() if finished then return end finished=true timer.Remove("Kaven.ContentTimeout") timer.Simple(.2,nextPack) end
        timer.Create("Kaven.ContentTimeout",600,1,finish)
        steamworks.DownloadUGC(pack.id,function(path)
            if finished then return end
            if path then
                local ok,err=pcall(game.MountGMA,path)
                if not ok then print("[KAVEN contenu] Montage impossible : "..pack.id.." "..tostring(err)) end
            end
            finish()
        end)
    end
    nextPack()
end
hook.Add("InitPostEntity","Kaven.ContentVerifier",function() timer.Simple(10,V.Check) end)
concommand.Add("kaven_contenu_reparer",V.Check)


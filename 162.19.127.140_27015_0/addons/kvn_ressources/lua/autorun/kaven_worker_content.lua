-- oink.industries
-- lua source: addons/kvn_ressources/lua/autorun/kaven_worker_content.lua

local workshop="677125227"
if SERVER then
    AddCSLuaFile()
    resource.AddWorkshop(workshop)
    return
end

file.CreateDir("kaven_content")
local patch=util.Base64Decode("R01BRAMAAAAAAAAAAAAAAAAAAAAAAEthdmVuIFdvcmtlciBNYXRlcmlhbCBBbGlhc2VzAHt9AEthdmVuAAEAAAABAAAAbWF0ZXJpYWxzL21vZGVscy93b3JrZXIvZ2FyYmFnZS90aHJvdGUudm10AGEAAAAAAAAA6w+2yAIAAABtYXRlcmlhbHMvbW9kZWxzL3dvcmtlci9nYXJiYWdlL2NvaHJ0X2ZhY2VtYXAudm10ALIAAAAAAAAA5ES7bgMAAABtYXRlcmlhbHMvbW9kZWxzL3dvcmtlci9nYXJiYWdlL2NvaHJ0X2ZhY2VtYXAyLnZtdACyAAAAAAAAAOREu24AAAAAIlRlZXRoIiB7ICIkYmFzZXRleHR1cmUiICJtb2RlbHMvYmxvb19sdGNvbV96ZWwvY2l0aXplbnMvbW91dGgiICIkbW9kZWwiICIxIiAiJGhhbGZsYW1iZXJ0IiAiMSIgfSJWZXJ0ZXhMaXRHZW5lcmljIiB7ICIkYmFzZXRleHR1cmUiICJtb2RlbHMvYmxvb19sdGNvbV96ZWwvY2l0aXplbnMvZmFjZW1hcHMvY29ocnQiICIkYnVtcG1hcCIgIm1vZGVscy9ibG9vX2x0Y29tX3plbC9jaXRpemVucy9mYWNlbWFwcy9jb2hydF9uIiAiJG1vZGVsIiAiMSIgIiRoYWxmbGFtYmVydCIgIjEiIH0iVmVydGV4TGl0R2VuZXJpYyIgeyAiJGJhc2V0ZXh0dXJlIiAibW9kZWxzL2Jsb29fbHRjb21femVsL2NpdGl6ZW5zL2ZhY2VtYXBzL2NvaHJ0IiAiJGJ1bXBtYXAiICJtb2RlbHMvYmxvb19sdGNvbV96ZWwvY2l0aXplbnMvZmFjZW1hcHMvY29ocnRfbiIgIiRtb2RlbCIgIjEiICIkaGFsZmxhbWJlcnQiICIxIiB94pq+GA==")
local path="kaven_content/worker_material_aliases_v1.dat"
if file.Read(path,"DATA")~=patch then file.Write(path,patch) end
local mounted=game.MountGMA("data/"..path)
file.CreateDir("kaven_optimisation")
file.Write("kaven_optimisation/worker_aliases.json",util.TableToJSON({mounted=mounted or false}))

local marker="materials/models/bloo_ltcom_zel/citizens/facemaps/van_facemap.vmt"
local running=false
local function repair()
    if running or file.Exists(marker,"GAME") then return end
    local filter=GetConVar("cl_downloadfilter")
    local allowed=GetConVar("cl_allowdownload")
    if (allowed and not allowed:GetBool()) or (filter and (filter:GetString()=="none" or filter:GetString()=="mapsonly")) then return end
    running=true
    steamworks.DownloadUGC(workshop,function(path)
        running=false
        local ok=false
        if path then ok=game.MountGMA(path) end
        file.CreateDir("kaven_optimisation")
        file.Write("kaven_optimisation/worker_heads_download.json",util.TableToJSON({mounted=ok or false,present=file.Exists(marker,"GAME"),time=os.time()},true))
        if ok then
            print("[KAVEN] Textures des visages installees. Reconnectez-vous si un visage reste rose.")
        else
            print("[KAVEN] Telechargement des textures de visage en echec : reconnectez-vous pour reessayer.")
        end
    end)
end
hook.Add("InitPostEntity","KavenWorkerFaces",function() timer.Simple(15,repair) end)

timer.Simple(2,repair)


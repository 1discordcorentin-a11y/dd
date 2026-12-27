-- oink.industries
-- lua source: @marnal_caesar/sh_atlas_files.lua

local F={
Folder=SERVER and "marnal_caesar_atlas_server" or "marnal_caesar_atlas",
Package="materials/marnal/vehicules/caesar/atlas",
}
local key
function F.Key()
if key then return key end
local bsp=file.Open("maps/"..game.GetMap()..".bsp","rb","GAME")
if not bsp then return end
local header,size=bsp:Read(1036),bsp:Size()
bsp:Close()
if not header or #header~=1036 then return end
key=game.GetMap().."_"..util.CRC(header..size).."_v4"
return key
end
function F.Paths(kind)
local mapKey=F.Key()
if not mapKey then return end
local name=mapKey..(kind==1 and ".dat" or ".jpg")
return F.Folder.."/"..name,F.Package.."/"..name
end
function F.Find(kind)
local localPath,packagePath=F.Paths(kind)
if not localPath then return end
if file.Exists(packagePath,"GAME") then return packagePath,"GAME" end
if file.Exists(localPath,"DATA") then return localPath,"DATA" end
end

local message="MarnalCaesar.Atlas"
local chunkSize=12000
local limit=32*1024*1024
if SERVER then
util.AddNetworkString(message)
local requested={}
local active={}
local files={}
local function source(kind)
if files[kind]~=nil then return files[kind] end
local path,realm=F.Find(kind)
local size=path and file.Size(path,realm)
files[kind]=size and size>0 and size<=limit and {path=path,realm=realm,size=size} or false
return files[kind]
end
net.Receive(message,function(bits,ply)
if bits~=2 then return end
if net.ReadBool() then
local transfer=active[ply]
if transfer then transfer.ack=true end
return
end
if active[ply] then return end
local kind=net.ReadUInt(1)+1
requested[ply]=requested[ply] or {}
if requested[ply][kind] then return end
requested[ply][kind]=true
local asset=source(kind)
local handle=asset and file.Open(asset.path,"rb",asset.realm)
net.Start(message)
net.WriteUInt(0,2)
net.WriteUInt(kind-1,1)
net.WriteString(F.Key() or "")
net.WriteUInt(handle and asset.size or 0,26)
net.Send(ply)
if handle then active[ply]={file=handle,size=asset.size,ack=true,deadline=RealTime()+15} end
end)
hook.Add("Tick","MarnalCaesar.SendAtlas",function()

for ply,transfer in pairs(active) do
if not IsValid(ply) or RealTime()>transfer.deadline then
transfer.file:Close()
active[ply]=nil
elseif transfer.ack then
local bytes=transfer.file:Read(math.min(chunkSize,transfer.size-transfer.file:Tell()))
if bytes and #bytes>0 then
net.Start(message)
net.WriteUInt(1,2)
net.WriteUInt(#bytes,16)
net.WriteData(bytes,#bytes)
net.Send(ply)
transfer.ack=false
transfer.deadline=RealTime()+15
end
if not bytes or #bytes==0 or transfer.file:Tell()>=transfer.size then
transfer.file:Close()
active[ply]=nil
end
break
end
end
end)
hook.Add("PlayerDisconnected","MarnalCaesar.CloseAtlasSend",function(ply)
if active[ply] then active[ply].file:Close() active[ply]=nil end
requested[ply]=nil
end)
else
local waiting={}
local transfer,deadline,retryAt
F.Downloaded={}
function F.Progress()
if transfer then return transfer.received,transfer.size end
end
function F.Waiting(kind)
return waiting[kind]==true
end
local function finish(ok)
if not transfer then return end
transfer.file:Close()
if ok then
file.Delete(transfer.path)
file.Rename(transfer.temporary,transfer.path)
F.Downloaded[transfer.kind]=file.Size(transfer.path,"DATA")==transfer.size
else
file.Delete(transfer.temporary)
end
waiting[transfer.kind]=nil
transfer=nil
retryAt=RealTime()+.6
end
net.Receive(message,function()
local command=net.ReadUInt(2)
if command==0 then
local kind,mapKey,size=net.ReadUInt(1)+1,net.ReadString(),net.ReadUInt(26)
if not waiting[kind] or transfer then return end
if mapKey~=F.Key() or size==0 or size>limit then waiting[kind]=nil return end
file.CreateDir(F.Folder)
local path=F.Paths(kind)
local temporary=path..".part.dat"
local handle=file.Open(temporary,"wb","DATA")
if not handle then waiting[kind]=nil return end
transfer={kind=kind,file=handle,path=path,temporary=temporary,size=size,received=0}
deadline=RealTime()+15
elseif command==1 and transfer then
local length=net.ReadUInt(16)
if length==0 or length>chunkSize or transfer.received+length>transfer.size then finish(false) return end
local bytes=net.ReadData(length)
if not bytes or #bytes~=length then finish(false) return end
transfer.file:Write(bytes)
transfer.received=transfer.received+length
deadline=RealTime()+15
if transfer.received==transfer.size then
finish(true)
else
net.Start(message) net.WriteBool(true) net.WriteBool(false) net.SendToServer()
end
end
end)
if not game.SinglePlayer() then
for kind=1,2 do if not F.Find(kind) then waiting[kind]=true end end
local requested, registrationDeadline
hook.Add("Think","MarnalCaesar.FetchAtlas",function()
if not IsValid(LocalPlayer()) then return end
if not waiting[1] and not waiting[2] then hook.Remove("Think","MarnalCaesar.FetchAtlas") return end
if deadline and RealTime()>deadline then
if transfer then finish(false) end
if requested then waiting[requested]=nil end
requested,deadline=nil,nil
end
if transfer or (retryAt or 0)>RealTime() then return end
if requested and waiting[requested] then return end


if not util.NetworkStringToID or util.NetworkStringToID(message)==0 then
registrationDeadline=registrationDeadline or RealTime()+8
if RealTime()>=registrationDeadline then
waiting[1],waiting[2]=nil,nil
hook.Remove("Think","MarnalCaesar.FetchAtlas")
end
return
end
registrationDeadline=nil
requested=waiting[1] and 1 or 2
net.Start(message) net.WriteBool(false) net.WriteUInt(requested-1,1) net.SendToServer()
deadline=RealTime()+8
end)
end
hook.Add("ShutDown","MarnalCaesar.CloseAtlasDownload",function() finish(false) end)
end
return F


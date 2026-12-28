-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/phone/client/cl_photos.lua
local Phone = Aeris.Phone
local CFG = Phone.Config.Photo

local THUMB_SUFFIX = "_t.jpg"
local MAX_RECEIVED = 200
local MAX_DOWNLOADS = 4
local REQUEST_RETRY = 8
local UPLOAD_DELAY = 2.3

Phone.Photos = Phone.Photos or {}

local Photos = Phone.Photos

Photos.tDownloads = Photos.tDownloads or {}

local tMaterials = {}
local tQueue
local flNextUpload = 0

function Photos:GetFolder()
	return CFG.Folder .. "/" .. Phone.State.number
end

local function GetReceivedFolder()
	return CFG.Folder .. "/recus"
end

function Photos:GetMaterial(sPath)
	if tMaterials[sPath] == nil then
		tMaterials[sPath] = file.Exists(sPath, "DATA") and Material("data/" .. sPath, "smooth") or false
	end

	return tMaterials[sPath] or nil
end

function Photos:GetThumb(sName)
	return self:GetMaterial(self:GetFolder() .. "/" .. sName .. THUMB_SUFFIX)
end

function Photos:GetFull(sName)
	return self:GetMaterial(self:GetFolder() .. "/" .. sName .. ".jpg")
end

function Photos:Refresh()
	self.tList = {}
	if not Phone.State then return end

	for _, sFile in ipairs(file.Find(self:GetFolder() .. "/*" .. THUMB_SUFFIX, "DATA", "namedesc")) do
		self.tList[#self.tList + 1] = string.sub(sFile, 1, -#THUMB_SUFFIX - 1)
	end
end

function Photos:GetList()
	if not self.tList then self:Refresh() end

	return self.tList
end

function Photos:Delete(sName)
	local sBase = self:GetFolder() .. "/" .. sName
	file.Delete(sBase .. ".jpg")
	file.Delete(sBase .. THUMB_SUFFIX)
	self:Refresh()
end

function Photos:Save(sData, sThumb)
	local sFolder = self:GetFolder()
	local sName = os.date("%Y%m%d_%H%M%S") .. string.format("%03d", math.floor(SysTime() * 1000) % 1000)
	file.CreateDir(sFolder)
	file.Write(sFolder .. "/" .. sName .. ".jpg", sData)
	file.Write(sFolder .. "/" .. sName .. THUMB_SUFFIX, sThumb)
	self:Refresh()

	while #self.tList > CFG.MaxLocal do
		self:Delete(self.tList[#self.tList])
	end

	return sName
end

function Photos:Read(sName)
	return file.Read(self:GetFolder() .. "/" .. sName .. ".jpg", "DATA")
end

function Photos:Upload(sData, fnDone)
	if tQueue or not sData then return false end

	tQueue = {data = sData, done = fnDone}
	local iTotal = math.ceil(#sData / CFG.ChunkBytes)
	local flWait = math.max(flNextUpload - RealTime(), 0)
	flNextUpload = RealTime() + flWait + UPLOAD_DELAY

	for iPart = 1, iTotal do
		timer.Simple(flWait + (iPart - 1) * CFG.ChunkDelay, function()
			local sChunk = string.sub(sData, (iPart - 1) * CFG.ChunkBytes + 1, iPart * CFG.ChunkBytes)
			net.Start("Aeris:Phone:PhotoUpload")
			net.WriteUInt(iPart, 5)
			net.WriteUInt(iTotal, 5)
			net.WriteUInt(#sChunk, 16)
			net.WriteData(sChunk, #sChunk)
			net.SendToServer()
		end)
	end

	timer.Create("aeris/phone/upload", flWait + REQUEST_RETRY, 1, function()
		tQueue = nil
		Phone:Alert("La photo n'a pas pu être envoyée.")
	end)

	return true
end

function Photos:Send(sName, sTo)
	return self:Upload(self:Read(sName), function(sId)
		Phone:SendMessage(sTo, "", sId)
	end)
end

function Photos:IsSending()
	return tQueue ~= nil
end

net.Receive("Aeris:Phone:PhotoReady", function()
	local sId = net.ReadString()
	if not tQueue or not Phone.State then return end

	local tSent = tQueue
	tQueue = nil
	timer.Remove("aeris/phone/upload")
	file.CreateDir(GetReceivedFolder())
	file.Write(GetReceivedFolder() .. "/" .. sId .. ".jpg", tSent.data)
	tMaterials[GetReceivedFolder() .. "/" .. sId .. ".jpg"] = nil
	tSent.done(sId)
end)

local function CountDownloads()
	local iCount = 0
	for _, tDownload in pairs(Photos.tDownloads) do
		if tDownload.retry > CurTime() then iCount = iCount + 1 end
	end

	return iCount
end

function Photos:GetReceived(sId)
	local sPath = GetReceivedFolder() .. "/" .. sId .. ".jpg"
	local mPhoto = self:GetMaterial(sPath)
	if mPhoto then return mPhoto end

	local tDownload = self.tDownloads[sId]
	if tDownload and tDownload.retry > CurTime() then return end
	if CountDownloads() >= MAX_DOWNLOADS then return end

	self.tDownloads[sId] = {parts = {}, retry = CurTime() + REQUEST_RETRY}
	net.Start("Aeris:Phone:PhotoRequest")
	net.WriteString(sId)
	net.SendToServer()
end

net.Receive("Aeris:Phone:PhotoData", function()
	local sId = net.ReadString()
	local iPart, iTotal, iLength = net.ReadUInt(5), net.ReadUInt(5), net.ReadUInt(16)
	local tDownload = Photos.tDownloads[sId]
	if not tDownload then return end

	tDownload.parts[iPart] = net.ReadData(iLength)
	if #tDownload.parts < iTotal then return end

	local sPath = GetReceivedFolder() .. "/" .. sId .. ".jpg"
	file.CreateDir(GetReceivedFolder())
	file.Write(sPath, table.concat(tDownload.parts))
	tMaterials[sPath] = nil
	Photos.tDownloads[sId] = nil
end)

hook.Add("Aeris:Phone:Loaded", "aeris/phone/prepare-photos", function()
	Photos:Refresh()

	local sFolder = GetReceivedFolder()
	for i, sFile in ipairs(file.Find(sFolder .. "/*.jpg", "DATA", "datedesc")) do
		if i > MAX_RECEIVED then file.Delete(sFolder .. "/" .. sFile) end
	end
end)


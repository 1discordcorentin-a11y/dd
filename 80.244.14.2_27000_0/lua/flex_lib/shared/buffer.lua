-- oink.industries
-- lua source: lua/flex_lib/shared/buffer.lua
FlexLib.Buffer = FlexLib.Buffer or {}
FlexLib.Buffer.List = FlexLib.Buffer.List or {} 

if ( SERVER ) then    
    util.AddNetworkString("FlexLib:Buffer")

    function FlexLib.Buffer:Start(tblData, strName, pPlayer)
        local json = util.TableToJSON(tblData or {})

        local strCompress = util.Compress(json)
        local intLength = strCompress:len()

        local intSendSize = 60000
        local intParts = math.ceil(intLength / intSendSize)

        local intStart = 0
        for i = 1, intParts do
            local intEnd = math.min(intStart + intSendSize, intLength)
            local intSize = intEnd - intStart

            net.Start("FlexLib:Buffer")
            net.WriteString(strName)
            net.WriteUInt(i, 8)
            net.WriteUInt(intParts, 8)

            net.WriteUInt(intSize, 32)
            net.WriteData(strCompress:sub(intStart + 1, intEnd + 1), intSize)
            net.Send(pPlayer)
        end
    end

    return 
end

function FlexLib.Buffer:Receive(strName, fn)
    self.List[strName] = fn
end

local tblBuffers = {}

net.Receive("FlexLib:Buffer", function()
    local strName = net.ReadString()
    local intPart = net.ReadUInt(8)
    local intTotal = net.ReadUInt(8)

    local intLength = net.ReadUInt(32)
    local data = net.ReadData(intLength)

    tblBuffers[strName] = ( tblBuffers[strName] or "" ) .. data

    if ( intPart ~= intTotal ) then return end

    local strUncompress = util.Decompress(tblBuffers[strName])
    
    tblBuffers[strName] = nil 

    if ( not strUncompress ) then
        FlexLib:Print("Error", "but couldn't decompressnot ?", strName)
        return
    end

    local tblData = util.JSONToTable(strUncompress)

    if ( FlexLib.Buffer.List[strName] ) then
        FlexLib.Buffer.List[strName](tblData)
    end
end) 

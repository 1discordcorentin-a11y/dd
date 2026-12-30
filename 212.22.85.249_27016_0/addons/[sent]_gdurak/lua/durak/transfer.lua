-- oink.industries
-- lua source: addons/[sent]_gdurak/lua/durak/transfer.lua
durak = durak or {}

durak.TransferIconRadius = 85

function durak.CanTransfer(tbl, seat)
    if not IsValid(tbl) or not tbl.SupportsTransfer or not seat then return false end

    local r = tbl.round
    if not r or r.sub ~= "attack" or r.defender ~= seat then return false end
    if not r.transferAllowed then return false end
    if (r.transferCount or 0) >= (durak.MaxTransfers or 3) then return false end
    if not r.table or #r.table == 0 then return false end

    return true
end

function durak.TransferIconScreen(tbl)
    if not IsValid(tbl) or not tbl.TransferIconPos then return nil end

    local pos = tbl:TransferIconPos(tbl:GetPos(), tbl:GetAngles(), tbl:Top())
    local scr = pos:ToScreen()
    if not scr.visible then return nil end

    return scr.x, scr.y
end

function durak.TransferZoneHit(tbl, mx, my)
    local sx, sy = durak.TransferIconScreen(tbl)
    if not sx then return false end

    return (mx - sx) ^ 2 + (my - sy) ^ 2 <= durak.TransferIconRadius ^ 2
end

function durak.SendTransfer(tbl, card)
    net.Start("durak_play_transfer")
    net.WriteEntity(tbl)
    net.WriteString(card.suit)
    net.WriteString(card.rank)
    net.SendToServer()
end


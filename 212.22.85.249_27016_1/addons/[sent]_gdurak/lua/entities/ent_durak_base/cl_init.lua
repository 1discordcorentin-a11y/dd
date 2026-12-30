-- oink.industries
-- lua source: addons/[sent]_gdurak/lua/entities/ent_durak_base/cl_init.lua
include("shared.lua")

local function readState()
    local left = net.ReadUInt(8)
    local trumpSuit = net.ReadString()
    local trumpRank = net.ReadString()
    local count = net.ReadUInt(8)
    local cards = {}

    for i = 1, count do
        cards[i] = {
            suit = net.ReadString(),
            rank = net.ReadString(),
            x = net.ReadFloat(),
            y = net.ReadFloat(),
            rot = net.ReadFloat(),
        }
    end

    local phase = net.ReadString()
    local votes = net.ReadUInt(8)
    local needed = net.ReadUInt(8)
    local countdownEnd = net.ReadFloat()

    return {
        left = left,
        trumpSuit = trumpSuit,
        trumpRank = trumpRank,
        cards = cards,
        phase = phase,
        votes = votes,
        needed = needed,
        countdownEnd = countdownEnd,
    }
end

net.Receive("durak_table_state", function()
    local tbl = net.ReadEntity()
    local state = readState()
    if IsValid(tbl) then tbl.state = state end
end)

function ENT:Initialize()
    self:SetRenderBounds(Vector(-60, -60, -10), Vector(60, 60, 60))
    self.state = {
        left = 0,
        trumpSuit = "",
        trumpRank = "",
        cards = {},
        phase = "lobby",
        votes = 0,
        needed = 0,
        countdownEnd = 0,
    }

    net.Start("durak_table_request")
    net.WriteEntity(self)
    net.SendToServer()
end

function ENT:Draw()
    self:DrawModel()
end

function ENT:Top()
    return self:OBBMaxs().z - 2
end

function ENT:DeckYaw(ang)
    return ang.y + self.DeckYawOffset
end

function ENT:DeckPos(pos, ang, top)
    local dir = Angle(0, self:DeckYaw(ang), 0):Forward()
    return pos + dir * self.DeckDist + ang:Up() * (top + self.Lift + self.Step)
end

function ENT:DiscardYaw(ang)
    return ang.y + self.DiscardYawOffset
end

function ENT:DiscardPos(pos, ang, top)
    local dir = Angle(0, self:DiscardYaw(ang), 0):Forward()
    return pos + dir * self.DiscardDist + ang:Up() * (top + self.Lift + self.Step)
end

function ENT:HandPos(pos, ang, top, i)
    local yaw = durak.SeatAngle(ang, i)
    local dir = Angle(0, yaw, 0):Forward()
    local point = pos + dir * self.HandDist + Vector(0, 0, top + self.Lift)
    return point, Angle(0, yaw + 180, 0)
end

function ENT:DrawDeck(pos, ang, top)
    local left = self.state.left
    if left <= 0 then return nil end

    local deckPos = self:DeckPos(pos, ang, top)
    durak.DrawDeck(deckPos, self.CardW, self.CardH, left)

    return deckPos
end

function ENT:DrawTrump(ang, pos, top)
    local suit, rank = self.state.trumpSuit, self.state.trumpRank
    if suit == "" or rank == "" then return end

    local dir = Angle(0, self:DeckYaw(ang), 0):Forward()
    local trumpPos = pos + dir * self.TrumpDist + ang:Up() * (top + self.Lift + self.Step + self.TrumpLift)
    durak.Draw(trumpPos, Angle(0, ang.y, 0), suit, rank, self.CardW, self.CardH)
end

function ENT:DrawTable(pos, ang, top)
    for i, c in ipairs(self.state.cards) do
        if not durak.IsThrown(self, c.suit, c.rank) then
            local y = durak.ShiftedY(self, c.y)
            local cardPos = pos + ang:Forward() * c.x + ang:Right() * y + ang:Up() * (top + self.Lift + i * self.Step)
            durak.Draw(cardPos, Angle(0, ang.y + c.rot, 0), c.suit, c.rank, self.CardW, self.CardH)
        end
    end
end

function ENT:DrawHands(pos, ang, top)
    for i = 1, durak.Seats do
        local count = self:GetNWInt("Hand" .. i, 0)
        if count > 0 then
            local base, handAng = self:HandPos(pos, ang, top, i)
            local right = handAng:Right()

            for c = 1, count do
                local spread = (c - (count + 1) / 2) * 1.4
                local cardPos = base + right * spread + ang:Up() * (c * self.Step)
                durak.DrawBack(cardPos, handAng, self.CardW, self.CardH)
            end
        end
    end
end

function ENT:DrawTranslucent()
    self:DrawModel()

    local pos = self:GetPos()
    local ang = self:GetAngles()
    local top = self:Top()

    if self:DrawDeck(pos, ang, top) then
        self:DrawTrump(ang, pos, top)
    end

    self:DrawTable(pos, ang, top)
    self:DrawHands(pos, ang, top)
    durak.DrawFlights(self, pos, ang, top)
    durak.DrawThrows(self, pos, ang, top)
    durak.DrawTakes(self, pos, ang, top)
    durak.DrawBito(self, pos, ang, top)
end


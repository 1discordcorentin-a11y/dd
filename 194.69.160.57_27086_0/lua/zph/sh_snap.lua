-- oink.industries
-- lua source: lua/zph/sh_snap.lua
-- Snapchat: спільні налаштування.
ZPH.SN = ZPH.SN or {}
local SN = ZPH.SN

SN.MaxVideo = 10            -- снеп і шматок історії, секунд
SN.Bitrate = 900
SN.StoryHours = 24
SN.StreakHours = 24         -- обидва мають надіслати снеп за ці години
SN.HourglassHours = 4       -- ⌛ за стільки годин до кінця
SN.RestorePrice = 10000     -- відновити згаслу серію
SN.RestoreWindowHours = 72  -- скільки після згасання можна відновити
SN.MaxCaption = 80
SN.MaxChat = 300
SN.PhotoSeconds = { 3, 5, 10 }
SN.SnapPlusPrice = 50000    -- Snap+ на 30 днів (етап 3)
SN.SnapPlusDays = 30

SN.Yellow = Color(255, 252, 0)
SN.Blue = Color(14, 173, 255)
SN.Red = Color(242, 60, 87)
SN.Purple = Color(162, 89, 255)

function SN.ValidHandle(h)
	h = tostring(h or "")
	if #h < 3 or #h > 15 then return false end
	return h:match("^[%a][%w_%.%-]+$") ~= nil
end


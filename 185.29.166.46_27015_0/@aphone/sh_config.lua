-- oink.industries
-- lua source: @aphone/sh_config.lua

aphone.GPS = {}


aphone.Painting = {
[1] = "akulla/aphone/sticker_1.png",
[2] = "akulla/aphone/sticker_2.png",
[3] = "akulla/aphone/sticker_3.png",
[4] = "akulla/aphone/sticker_4.png",
[5] = "akulla/aphone/sticker_5.png",
[6] = "akulla/aphone/sticker_6.png",
[7] = "akulla/aphone/sticker_7.png",
[8] = "akulla/aphone/sticker_8.png",
[9] = "akulla/aphone/sticker_9.png",
[10] = "akulla/aphone/sticker_10.png",
[11] = "akulla/aphone/sticker_11.png",
[12] = "akulla/aphone/sticker_12.png",
[13] = "akulla/aphone/sticker_13.png",
[14] = "akulla/aphone/sticker_14.png",
[15] = "akulla/aphone/sticker_15.png",
[16] = "akulla/aphone/sticker_16.png",
[17] = "akulla/aphone/sticker_17.png",
[18] = "akulla/aphone/sticker_18.png",
[19] = "akulla/aphone/sticker_19.png",
[20] = "akulla/aphone/sticker_20.png",
[21] = "akulla/aphone/sticker_21.png",
[22] = "akulla/aphone/sticker_22.png",
[23] = "akulla/aphone/sticker_23.png",
[24] = "akulla/aphone/sticker_24.png",
[25] = "akulla/aphone/sticker_25.png",
[26] = "akulla/aphone/sticker_26.png",
[27] = "akulla/aphone/sticker_27.png",
[28] = "akulla/aphone/sticker_28.png",
[29] = "akulla/aphone/sticker_29.png",
[30] = "akulla/aphone/sticker_30.png"
}


aphone.Format = "+33 %s%s%s%s%s%s%s%s"

aphone.OthersHearRadio = true
aphone.Language = "french"
aphone.bank_onlytransfer = false
aphone.never_realname = false
aphone.disable_showingUnknownPlayers = false
aphone.disable_hitman = true
aphone.disable_smileycamera = true
aphone.agressive_smileys_nodrawDetect = false


aphone.DisabledApps = {
darkweb = true,
printer = true,
delivery = true,
cookies = true,
dodgeit = true,
friends = true,
notes = true,
clock = true
}

aphone.Links = {}

local function sameFaction(target, caller)
if not IsValid(target) or not IsValid(caller) then return false end

if not target.GetChar or not caller.GetChar then return true end

local targetChar = target:GetChar()
local callerChar = caller:GetChar()

if not targetChar or not callerChar then return false end

return targetChar:GetFaction() ~= "" and targetChar:GetFaction() == callerChar:GetFaction()
end

aphone.SpecialCallsCooldown = 30
aphone.SpecialCalls = {
{
name = "Commandement",
icon = "paradox_mrp/aphone/icons/clairon.png",
desc = "Joindre un officier de votre faction",
filter = function(target, caller)
if not sameFaction(target, caller) then return false end

if ParadoxMRP and ParadoxMRP.APhone and ParadoxMRP.APhone.IsOfficer then
return ParadoxMRP.APhone.IsOfficer(target)
end

return target:IsAdmin()
end
},
{
name = "Sûreté Militaire",
icon = "paradox_mrp/aphone/icons/vigie.png",
desc = "Alerter la prévôté / police militaire",
filter = function(target, caller)
if not sameFaction(target, caller) then return false end

if ParadoxMRP and ParadoxMRP.Identity and ParadoxMRP.Identity.CanInspect then
return ParadoxMRP.Identity.CanInspect(target)
end

return target:IsAdmin()
end
}
}

aphone.Ringtones = {
{
name = "Old School",
url = "https://akulla.dev/aphone/oldschool_ringtone.mp3"
}
}

aphone.DarkWeb = aphone.DarkWeb or {
config = {
viewing_jobs = {},
killing_jobs = {},
min = -1,
max = -1
}
}

aphone.backgrounds_imgur = {
"3934069807_0",
"3431138760_0",
"3208798107_0",
"3180177695_0",
"2535473356_0",
"2398548153_0",
"2347496489_0",
"2334774600_0",
"1970603730_0",
"1922447093_0",
"1779062337_0",
"1630237813_0",
"1425880340_0",
"1120643971_0",
"629892907_0",
"345797620_0",
"112759026_0",
"13029786_0",
"521609087_0",
"2847364262_0",
"2051571912_0",
"558669269_0",
"2189059952_0"
}

aphone.RadioList = {
{
name = "Rap FR",
url = "http://urbanhitrapfr.ice.infomaniak.ch/urbanhitrapfr-128.mp3",
logo = "https://cdn-profiles.tunein.com/s74407/images/logog.png",
clr = Color(230, 126, 34)
},
{
name = "Rap US",
url = "https://generationfm-underground.ice.infomaniak.ch/generationfm-underground-high.mp3",
logo = "https://cdn.onlineradiobox.com/img/l/6/6376.v4.png",
clr = Color(231, 76, 60)
},
{
name = "NRJ",
logo = "https://images-eu.ssl-images-amazon.com/images/I/61pw4pjJN9L.png",
url = "https://scdn.nrjaudio.fm/fr/30001/mp3_128.mp3?cdn_path=adswizz_lbs9",
clr = Color(255, 100, 100)
},
{
name = "Allzic Chill",
logo = "https://www.allzicradio.com/media/radios/thumb/195x195_allzic-radio-electro-chillout_1400px.png",
url = "https://allzic53.ice.infomaniak.ch/allzic53.mp3",
clr = Color(210, 162, 0)
},
{
name = "Fun Radio",
logo = "https://images-eu.ssl-images-amazon.com/images/I/61SBhLAGLNL.png",
url = "http://streamer-01.rtl.fr/fun-1-44-128?listen=webCwsBCggNCQgLDQUGBAcGBg",
clr = Color(243, 104, 224)
},
{
name = "Mouv'",
logo = "https://i.imgur.com/lgDfnrA.png",
url = "http://direct.mouv.fr/live/mouvxtra-midfi.mp3?ID=33c5hej2c2",
clr = Color(93, 255, 166)
},
{
name = "Skyrock",
logo = "https://www.radio.net/images/broadcasts/c1/bb/8302/3/c300.png",
url = "http://icecast.skyrock.net/s/natio_mp3_128k",
clr = Color(255, 50, 50)
},
{
name = "Radio Russe",
logo = "https://rusradio.ru/icon.png",
url = "https://rusradio.hostingradio.ru/rusradio128.mp3",
clr = Color(219, 44, 58)
}
}

aphone.URLUpload = "https://api.akulla.dev/public/uploads/"
aphone.URLupload_picture = "https://api.akulla.dev/upload_picture"
aphone.URLsend_discord = "https://akulla.dev/aphone/send_discord.php"


-- oink.industries
-- lua source: addons/[sent]_imagestickers-6849439/lua/imagestickers/gurl/url_whitelist.lua
if SERVER then AddCSLuaFile() end

-- Default image host whitelist.
-- Adapted from https://github.com/Metastruct/gurl (public domain), upstream commit 48f845f.
-- Hosts that never serve raw images (pastebins, TTS/audio APIs, video streams, profile pages) are removed.
-- Users can disable any of these or add their own in Options > Image Stickers > URL Whitelist.

local list = {}

local TYPE_SIMPLE=1
local TYPE_PATTERN=2
local TYPE_BLACKLIST=3

local function pattern(pattern)
  list[#list+1]={TYPE_PATTERN,pattern}
end
local function simple(txt)
  list[#list+1]={TYPE_SIMPLE,txt}
end
local function blacklist(txt)
  list[#list+1]={TYPE_BLACKLIST,txt}
end

--  Note:
--  Patterns have ^ and $ forced, so don't add them and make sure your pattern matches whole url
--  "Simple" entries musn't contain slash at the end but all subdomains have to be added as separate entries

-- Dropbox
--- Examples:
---  https://dl.dropboxusercontent.com/u/12345/abc123/abc123.bin
---  https://www.dropbox.com/s/abcd123/efg123.txt?dl=0
---  https://dl.dropboxusercontent.com/content_link/abc123/file?dl=1
simple [[dl.dropboxusercontent.com]]
pattern [[%w+%.dl%.dropboxusercontent%.com/(.+)]]
simple [[www.dropbox.com]]
simple [[dl.dropbox.com]]

-- OneDrive
--- Examples:
---  https://onedrive.live.com/redir?resid=123!178&authkey=!gweg&v=3&ithint=abcd%2cefg
simple [[onedrive.live.com]]
simple [[api.onedrive.com]]

-- Google Drive
--- Examples:
---  https://docs.google.com/uc?export=download&confirm=UYyi&id=0BxUpZqVaDxVPeENDM1RtZDRvaTA
pattern [[docs%.google%.com/uc.+]]
pattern [[drive%.google%.com/uc.+]]

-- Backblaze B2
--- Examples:
--- https://f002.backblazeb2.com/file/djje-CDN/ShareX/0221/1613775658.png
pattern [[(%w+)%.backblazeb2%.com/(.+)]]

-- Imgur
--- Examples:
---  http://i.imgur.com/abcd123.xxx
simple [[i.imgur.com]]

-- Gyazo
--- Examples:
--- https://i.gyazo.com/c3eb33a90ada4de716100e7491fa1a8d.png
simple [[i.gyazo.com]]

-- gitlab
simple [[gitlab.com]]

-- bitbucket
simple [[bitbucket.org]]

-- github / gist
--- Examples:
---  https://raw.githubusercontent.com/LUModder/FWP/master/weapon_template.txt
---  https://raw.github.com/github/explore/master/topics/lua/lua.png
---  https://user-images.githubusercontent.com/13347909/103649539-ef956e80-4f5e-11eb-94dc-d22ee20380e9.png
---  https://avatars2.githubusercontent.com/u/6713261?s=460&v=4
simple [[raw.githubusercontent.com]]
simple [[gist.githubusercontent.com]]
simple [[raw.github.com]]
simple [[cloud.githubusercontent.com]]
simple [[user-images.githubusercontent.com]]
pattern [[avatars(%d*)%.githubusercontent%.com/(.+)]]

-- puush
--- Examples:
---  http://puu.sh/asd/qwe.obj
simple [[puu.sh]]

-- Steam
--- Examples:
---  http://images.akamai.steamusercontent.com/ugc/367407720941694853/74457889F41A19BD66800C71663E9077FA440664/
---  https://steamuserimages-a.akamaihd.net/ugc/1475443067859980096/685F2468519E31C5C214959EC3AA0B0757B01E1B/
---  https://steamcdn-a.akamaihd.net/steamcommunity/public/images/apps/4000/dca12980667e32ab072d79f5dbe91884056a03a2.jpg
simple [[steamuserimages-a.akamaihd.net]]
simple [[steamcdn-a.akamaihd.net]]
pattern [[images%.[%w-_]+%.steamusercontent%.com/(.+)]]
pattern [[avatars%.[%w-_]+%.steamstatic%.com/(.+)]]

-- Discord
--- Examples:
---  https://cdn.discordapp.com/attachments/269175189382758400/421572398689550338/unknown.png
---  https://images-ext-2.discordapp.net/external/UVPTeOLUWSiDXGwwtZ68cofxU1uaA2vMb2ZCjRY8XXU/https/i.imgur.com/j0QGfKN.jpg?width=1202&height=67
---  https://media.discordapp.net/attachments/695591357158391879/1096409191792508958/image.png?width=1432&height=88
pattern [[cdn[%w-_]*%.discordapp%.com/(.+)]]
pattern [[images-([%w%-]+)%.discordapp%.net/external/(.+)]]
pattern [[media%.discordapp%.net/attachments/(.+)]]

-- Reddit
--- Examples:
---  https://i.redd.it/u46wumt13an01.jpg
---  https://i.redditmedia.com/RowF7of6hQJAdnJPfgsA-o7ioo_uUzhwX96bPmnLo0I.jpg?w=320&s=116b72a949b6e4b8ac6c42487ffb9ad2
---  https://preview.redd.it/injjlk3t6lb51.jpg?width=640&height=800&crop=smart&auto=webp&s=19261cc37b68ae0216bb855f8d4a77ef92b76937
simple [[i.redditmedia.com]]
simple [[i.redd.it]]
simple [[preview.redd.it]]

-- Deviant art
--- Examples:
--- https://images-wixmp-ed30a86b8c4ca887773594c2.wixmp.com/f/6641bbbc-78c6-4cce-912f-9ce3ed931446/d9su1ex-94570701-2092-4299-8aa7-19b5f0bd3906.jpg/v1/fit/w_600,h_789,q_70,strp/where_light_and_darkness_meet____video_process__by_jojoesart_d9su1ex-375w-2x.jpg
pattern [[([%w-_]+)%.wixmp%.com/(.+)]]

-- ipfs
--- Examples:
--- https://ipfs.io/ipfs/QmXoypizjW3WknFiJnKLwHCnL72vedxjQkDDP1mXWo6uco/I/m/Ellis_Sigil.jpg
simple [[ipfs.io]]
simple [[dweb.link]]

-- neocities
--- Examples:
--- https://fauux.neocities.org/LainDressSlow.gif
pattern [[([%w-_]+)%.neocities%.org/(.+)]]

-- Soundcloud artwork
--- Examples:
--- https://i1.sndcdn.com/artworks-000046176006-0xtkjy-large.jpg
pattern [[(%w+)%.sndcdn%.com/(.+)]]

-- Youtube Image Hosting
--- Examples:
--- https://i.ytimg.com/vi_webp/NTw9LRFdUeE/maxresdefault.webp
simple [[i.ytimg.com]]

-- Spotify Image CDN
--- Examples:
--- https://i.scdn.co/image/ab67616d0000b27343e93700df19c025747eebd2
simple [[i.scdn.co]]

-- Deezer Image CDN
--- Examples:
--- https://e-cdns-images.dzcdn.net/images/cover/dfa0fb51f7c872d87309943e17e30e81/1000x1000-000000-80-0-0.jpg
pattern [[([%w-_]+)%.dzcdn%.net/(.+)]]

-- Revolt / Stoat
--- Examples:
---  https://static.revolt.chat/emoji/mutant/1f440.svg?rev=3
---  https://autumn.revolt.chat/emojis/01G7J9RTHKEPJM8DM19TX35M8N
---  https://cdn.stoatusercontent.com/attachments/mmCR_bFMLEfBAE8mweH2u4o9_x6DiDtU9JXoSbdvZE/live-bocchi-reaction.gif
simple [[static.revolt.chat]]
simple [[autumn.revolt.chat]]
simple [[cdn.revoltusercontent.com]]
simple [[cdn.stoatusercontent.com]]

-- Nekoweb
--- Examples:
---  https://website.nekoweb.org/path/to/resource
pattern [[([%w-_]+)%.nekoweb%.org/(.+)]]

-- RawGit (raw.githack.com)
--- Examples:
--- https://raw.githack.com/Metastruct/garrysmod-chatsounds/master/sound/chatsounds/autoadd/anime/i%20love%20you.ogg
simple [[raw.githack.com]]
simple [[rawcdn.githack.com]]

-- Statically CDN
--- Examples:
--- https://cdn.statically.io/img/statically.dev/w=300,h=500/cat.jpg
simple [[cdn.statically.io]]

-- Wikipedia / Wikimedia Commons
--- Examples:
---  https://upload.wikimedia.org/wikipedia/commons/a/a9/Example.jpg
---  https://commons.wikimedia.org/wiki/Special:FilePath/Example.jpg
---  https://en.wikipedia.org/wiki/Special:FilePath/Example.jpg
simple [[upload.wikimedia.org]]
pattern [[commons%.wikimedia%.org/wiki/Special:FilePath/(.+)]]
pattern [[([%w-]+)%.wikipedia%.org/wiki/Special:FilePath/(.+)]]

-- Internet Archive
--- Examples:
---  https://archive.org/download/3163616/3163616.png
---  https://ia800300.us.archive.org/1/items/3163616/3163616.png
---  https://web.archive.org/web/2015im_/https://www.google.com/images/srpr/logo11w.png
pattern [[archive%.org/download/(.+)]]
pattern [[ia(%d+)%.us%.archive%.org/(.+)]]
pattern [[web%.archive%.org/web/%d+i[dm]_/(.+)]]

-- Misc image hosts
--- Examples:
---  https://placehold.co/600x400/png
simple [[placehold.co]]
simple [[external-content.duckduckgo.com]]
simple [[pbs.twimg.com]]
simple [[images4.imagebam.com]]
simple [[images2.imgbox.com]]
simple [[i.ibb.co]]
simple [[i.postimg.cc]]
pattern [[([%w-_%.]+)%.disbridge%.com/(.+)]]
pattern [[([%w-_%.]+)%.github%.io/(.+)]]

return list


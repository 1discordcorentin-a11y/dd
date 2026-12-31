-- oink.industries
-- lua source: addons/lp_sonorisation/lua/lp_sonorisation/config.lua
local S = LP_Sono
S.StaffGroups={} -- par action : spawn, save, load, audio, moderation, tools
S.WorkshopID=""
S.RestrictTechnicianVisualProviders=false -- imagerie Imgur, YouTube et Twitch
S.PlacementZones={} -- [nom_de_carte]={deny={{mins={x,y,z},maxs={x,y,z}}},allow={...}}
function S.PlacementAllowed(p,id,pos,yaw,state)
    if not next(S.PlacementZones) or S.Staff(p,"spawn") then return true end
    local zones=S.PlacementZones[game.GetMap()]
    if not zones then return true end
    local product=S.Products[id]
    local bounds=product and product.module
    if S.DiffProducts and S.DiffProducts[id] then
        bounds=S.DiffModels[S.DiffName(id,state or {h=2,p=2,s=1})]
    end
    local size=S.GuideSizes[id]
    local lo=bounds and bounds.lo or (size and {-size[2],-size[1],0}) or {0,0,0}
    local hi=bounds and bounds.hi or (size and {size[2],size[1],size[3]}) or {0,0,0}
    local r=math.rad(yaw or 0)
    local c,s=math.cos(r),math.sin(r)
    local minX,maxX,minY,maxY=math.huge,-math.huge,math.huge,-math.huge
    for _,x in ipairs({lo[1],hi[1]}) do
        for _,y in ipairs({lo[2],hi[2]}) do
            local wx,wy=pos.x+x*c-y*s,pos.y+x*s+y*c
            minX,maxX=math.min(minX,wx),math.max(maxX,wx)
            minY,maxY=math.min(minY,wy),math.max(maxY,wy)
        end
    end
    local lower,upper={minX,minY,pos.z+lo[3]},{maxX,maxY,pos.z+hi[3]}
    local function matches(box,inside)
        for i=1,3 do
            local a,b=box.mins[i],box.maxs[i]
            local low,high=math.min(a,b),math.max(a,b)
            if inside then
                if lower[i]<low or upper[i]>high then return false end
            elseif upper[i]<low or lower[i]>high then return false end
        end
        return true
    end
    for _,box in ipairs(zones.deny or {}) do if matches(box,false) then return false end end
    if not zones.allow or #zones.allow==0 then return true end
    for _,box in ipairs(zones.allow) do if matches(box,true) then return true end end
    return false
end -- [carte]={deny={{mins={x,y,z},maxs={x,y,z}}},allow={...}}

function S.Staff(p,action)
    if not IsValid(p) then return false end
    local groups=S.StaffGroups[action]
    if groups then return p.GetUserGroup and groups[p:GetUserGroup()]==true or false end
    return p:IsAdmin()
end
-- nil pour une boutique externe. Prix entier positif pour la vente F4 au technicien.
S.ToolPrice = nil
-- nil conserve le technicien fourni. Exemple pour un métier existant "TEAM_DJ".
S.ToolJob = nil
-- Médias publics en HTTPS, domaines exacts uniquement. Utiliser un hébergeur de confiance.
S.MediaHosts={["libertyparis-rp.fr"]=true,["i.imgur.com"]=true,["images.pexels.com"]=true,["videos.pexels.com"]=true,
    ["cdn.pixabay.com"]=true,["interactive-examples.mdn.mozilla.net"]=true}
S.VideoAudioLibraries={["libertyparis-rp.fr"]="/storage/video/"}
-- Page publique des lecteurs officiels. Mettre nil pour les désactiver.
S.MediaPlayer="https://libertyparis-rp.fr/lp-sonorisation.html"
function S.VisualProvider(url)
    local host,path=url:match("^https://([%w%.%-]+)(/.*)$")
    if not host then return end
    host=host:lower()
    local route=path:match("^[^?]+")
    local id
    if host=="youtu.be" then
        id=route:match("^/([%w_%-]+)/?$")
    elseif host=="youtube.com" or host=="www.youtube.com" or host=="m.youtube.com" then
        if route=="/watch" then
            id=(path.."&"):match("[?&]v=([%w_%-]+)&")
        else
            id=route:match("^/shorts/([%w_%-]+)/?$") or route:match("^/live/([%w_%-]+)/?$") or route:match("^/embed/([%w_%-]+)/?$")
        end
    elseif host=="twitch.tv" or host=="www.twitch.tv" then
        local channel=route:match("^/([%w_]+)/?$")
        if channel and #channel<=25 then return "twitch",channel:lower() end
    end
    if id and #id==11 then return "youtube",id end
end
S.VisualNames={auto="Spectre d’origine",wave="Vague",rainbow="Dégradé",solid="Couleur fixe",
    black="Écran noir",image="Image",video="Vidéo",title="Texte"}
local formats={image={png=true,jpg=true,jpeg=true,webp=true},video={webm=true,mp4=true}}
local function mediaFile(url,extensions)
    local host,path=url:match("^https://([%w%.%-]+)(/.*)$")
    if not host or path:find("/../",1,true) or path:find("/./",1,true) or path:find("//",1,true) then return end
    local clean=path:gsub("%%(%x%x)",function(code)
        local byte=tonumber(code,16)
        return (byte==32 or byte>=128) and "_" or "%"
    end)
    if not clean:match("^/[%w%._%-%/]+$") or not extensions[path:lower():match("/[^/]+%.([a-z0-9]+)$")] then return end
    return host:lower(),path:gsub("%%(%x%x)",function(code) return "%"..code:upper() end)
end
function S.VideoAudioAllowed(url)
    if type(url)~="string" or #url>360 then return false end
    local host,path=mediaFile(url,formats.video)
    local folder=host and S.VideoAudioLibraries[host]
    return type(folder)=="string" and path:sub(1,#folder)==folder
end
function S.VisualError(mode,value)
    if not S.VisualNames[mode] or type(value)~="string" then return "Contenu inconnu." end
    if mode=="title" then
        if #value>96 or value:find("%c") or not value:find("%S") then return "Saisissez un texte court (96 octets max.)." end
        if utf8 and utf8.len and not utf8.len(value) then return "Texte non valide." end
    elseif formats[mode] then
        if #value>360 or value:find("[%s%c\\#<>\"']") then return "Lien invalide ou trop long (360 caractères)." end
        local host,path=value:match("^https://([%w%.%-]+)(/[^?]*)")
        if not host then return "Collez un lien direct en HTTPS." end
        local provider=S.VisualProvider(value)
        if provider then
            if mode~="video" then return "Choisissez Vidéo pour YouTube ou Twitch." end
            if not S.MediaPlayer then return "Lecteurs en ligne désactivés." end
            return
        end
        if not S.MediaHosts[host:lower()] and not (mode=="video" and S.VideoAudioAllowed(value)) then
            return "Domaine absent de S.MediaHosts (config.lua)."
        end
        if not formats[mode][path:lower():match("%.([a-z0-9]+)$")] then
            return mode=="image" and "Utilisez un PNG, JPG ou WebP direct." or "Utilisez un WebM ou MP4 direct."
        end
    elseif value~="" then return "Ce mode ne prend pas de lien." end
end
S.MaxDevices = 64
S.MaxDesks = 4
S.Hosts = { ["radio.plaza.one"] = true }
-- Répertoires publics sur des hébergeurs de confiance pour les fichiers de la régie.
S.AudioLibraries = { ["libertyparis-rp.fr"] = "/storage/audio/" }
S.AllowAudioFolderApproval=true -- false : seules les bibliothèques et radios configurées sont accessibles.
-- Autorisation limitée à ce flux, sans ouvrir les autres chemins du fournisseur.
S.FunRadioBE="https://funradiobe.ice.infomaniak.ch/funradiobe-high.mp3"
S.FunRadioFR="https://icecast.funradio.fr/fun-1-44-128"
local funHosts={["icecast.funradio.fr"]=true,["icecast.rtl.fr"]=true,["streaming.radio.funradio.fr"]=true}
function S.IsFunRadio(url)
    return type(url)=="string" and (url==S.FunRadioBE or url==S.FunRadioFR)
end
function S.RadioURL(url)
    if type(url)~="string" then return url end
    local scheme,host,path=url:match("^([%a]+)://([^/]+)(/.*)$")
    if not host then return url end
    scheme=scheme:lower()
    if scheme~="http" and scheme~="https" then return url end
    host=host:lower():gsub(scheme=="http" and ":80$" or ":443$","")
    if "https://"..host..path==S.FunRadioBE then return S.FunRadioBE end
    if S.FunRadioFR and funHosts[host] and (path=="/fun-1-44-128" or path:match("^/fun%-1%-44%-128%?listen=[%w_+=%-]+$")) then
        return S.FunRadioFR
    end
    return url
end

-- Les pages de services restent des liens à ouvrir volontairement dans le navigateur.
function S.MusicPage(url)
    if type(url)~="string" or #url>420 or url:find("[%s%c\\<>\"']") then return end
    local host,path=url:match("^https://([%w%.%-]+)(/.*)$")
    if not host then return end
    host=host:lower()
    local route=path:match("^[^?#]+")
    if not route then return end
    local youtubeMusic=host=="music.youtube.com"
    local normalized=(youtubeMusic and "https://www.youtube.com" or "https://"..host)..path:match("^[^#]+")
    local provider,id=S.VisualProvider(normalized)
    if provider=="youtube" then
        local time=(path.."&"):match("[?&]t=([0-9hms]+)&")
        local site=youtubeMusic and "https://music.youtube.com" or "https://www.youtube.com"
        return youtubeMusic and "YouTube Music" or "YouTube",site.."/watch?v="..id..(time and #time<=14 and "&t="..time or "")
    elseif (youtubeMusic or host=="youtube.com" or host=="www.youtube.com" or host=="m.youtube.com") and route=="/playlist" then
        local list=(normalized.."&"):match("[?&]list=([%w_%-]+)&")
        if list and #list<=64 then return "YouTube","https://www.youtube.com/playlist?list="..list end
    elseif provider=="twitch" then
        return "Twitch","https://www.twitch.tv/"..id
    elseif host=="open.spotify.com" then
        route=route:gsub("^/intl%-%a%a/","/")
        local category,code=route:match("^/([a-z]+)/([a-zA-Z0-9]+)/?$")
        if (category=="track" or category=="album" or category=="playlist") and #code==22 then
            return "Spotify","https://open.spotify.com/"..category.."/"..code
        end
    elseif host=="soundcloud.com" or host=="www.soundcloud.com" or host=="m.soundcloud.com" then
        if route:match("^/[%w_%-]+/[%w_%-]+/?$") or route:match("^/[%w_%-]+/sets/[%w_%-]+/?$") then
            return "SoundCloud","https://soundcloud.com"..route
        end
    elseif host:match("^[a-z0-9%-]+%.bandcamp%.com$") then
        if route:match("^/track/[%w_%-]+/?$") or route:match("^/album/[%w_%-]+/?$") then
            return "Bandcamp","https://"..host..route
        end
    end
end
S.Tracks = {
    {"Démo • Half-Life 2 / 16", "sound/music/hl2_song16.mp3"},
    {"Démo • Half-Life 2 / 29", "sound/music/hl2_song29.mp3"},
    {"Nightwave Plaza • Direct", "https://radio.plaza.one/mp3", true}
}
S.Gear = {}
local function gear(id, label, fallback)
    S.Gear[id] = {name = label, model = "models/lp_sonorisation/"..id..".mdl",
        fallback = "models/props_"..fallback..".mdl"}
end
gear("desk", "Régie DJ", "lab/reciever01a")
gear("speaker", "Enceinte de façade", "lab/citizenradio")
gear("sub", "Caisson de basses", "c17/consolebox01a")
gear("head", "Lyre motorisée", "c17/light_floodlight02_off")
gear("wash", "Projecteur LED", "combine/combine_light001a")
gear("laser", "Laser multipoints", "lab/reciever01b")
gear("strobe", "Stroboscope", "lab/reciever01c")
gear("bar", "Barre LED", "lab/reciever01a")
gear("fog", "Machine à fumée", "lab/reciever01d")
gear("confetti", "Canon à confettis", "lab/reciever01a")
gear("flame", "Jet de flammes virtuel", "lab/reciever01d")
gear("sparks", "Fontaine d’étincelles virtuelle", "lab/reciever01a")

S.Scenes = {"Club", "Festival", "Lounge", "Fixe"}
-- Minimum, maximum, valeur initiale, libellé
S.Ranges = {
    Master = {0,100,55,"Volume général (%)"}, Bass = {0,100,65,"Caissons (%)"},
    Radius = {250,4000,1500,"Limite de portée (u)"}, BPM = {50,200,124,"Tempo (BPM)"},
    Hue = {0,359,268,"Teinte (°)"}, Power = {0,100,75,"Intensité (%)"},
    Speed = {0,200,100,"Mouvement (%)"}, Fog = {0,100,0,"Débit de fumée (%)"}
}

local audioFormats={mp3=true,ogg=true,wav=true,flac=true}
S.ApprovedAudioFolders={}
S.AudioFolderLimit=64
local nonPublicSuffix={localhost=true,localdomain=true,lan=true,["local"]=true,internal=true,home=true,test=true,invalid=true,onion=true}
function S.AudioFolder(url)
    if type(url)~="string" or #url>420 then return end
    local host,path=mediaFile(url,audioFormats)
    local suffix=host and host:match("%.([a-z][a-z]+)$")
    if not suffix or nonPublicSuffix[suffix] or host:find("..",1,true) or #host>253 then return end
    for label in host:gmatch("[^.]+") do
        if #label>63 or label:find("^%-") or label:find("%-$") then return end
    end
    if host:sub(1,1)=="." then return end
    return host..path:match("^(.*/)[^/]+$"),host,path
end

function S.ValidSource(url)
    if type(url) ~= "string" or #url > 420 or url:find("[%s%c\\#<>\"']") then return false end
    if url:sub(1,6) == "sound/" then
        for _, entry in ipairs(S.Tracks) do if entry[2] == url then return true end end
        return false
    end
    if S.IsFunRadio(url) then return true end
    local host = url:match("^https://([%w%.%-]+)/")
    if not host then return false end
    host=host:lower()
    if S.Hosts[host]==true then return not S.MusicPage(url) end
    local configured=S.AudioLibraries[host]
    if type(configured)=="string" then
        local _,path=mediaFile(url,audioFormats)
        if path and path:sub(1,#configured)==configured then return true end
    end
    local directory=S.AudioFolder(url)
    return S.AllowAudioFolderApproval and directory~=nil and S.ApprovedAudioFolders[directory]==true or false
end

function S.SourceError(url)
    if S.ValidSource(url) then return end
    if S.MusicPage(url) then return "Utilisez Partager pour proposer cette page aux joueurs proches." end
    if type(url)~="string" or url:sub(1,8)~="https://" then return "Collez un lien public HTTPS ou choisissez un titre de la bibliothèque." end
    if S.AudioFolder(url) then
        if not S.AllowAudioFolderApproval then return "Utilisez une bibliothèque audio autorisée par le serveur." end
        return "Ce dossier audio doit être autorisé par un admin depuis la platine."
    end
    return "Collez un lien direct vers un MP3, OGG, WAV ou FLAC public, ou choisissez une radio du catalogue."
end

function S.CanControl(ply, desk)
    if not S.CharacterReady(ply) then return false end
    return S.Access(ply,desk) or hook.Run("LPSonoCanControl", ply, desk) == true
end

S.MixKeys = {"Cross","GainA","GainB","Master","Bass","Radius","BPM","Hue","Power","Speed","Fog"}
S.Ranges.Cross = {0,100,0,"Fondu   A  ↔  B"}
S.Ranges.GainA = {0,300,100,"Niveau A"}
S.Ranges.GainB = {0,300,100,"Niveau B"}
S.PatchKeys = {"Bank","Trim","AimPan","AimTilt","Tint"}
S.PatchRanges = {
    Bank={1,8,1,"Groupe"}, Trim={0,100,100,"Niveau (%)"},
    AimPan={-180,180,0,"Pan (°)"}, AimTilt={-90,90,23,"Inclinaison (°)"},
    Tint={-1,359,-1,"Teinte (-1 = auto)"}
}
S.LightKeys = {"BPM","Hue","Power","Speed","Fog","Scene","Reactive"}
S.GroupDefaults = {speaker=1,sub=2,head=3,wash=4,laser=5,strobe=6,fog=7,bar=8,confetti=7,flame=7,sparks=7}
S.StageFX={confetti={duration=.8,interval=.09},flame={duration=.7,interval=.06},sparks={duration=1.1,interval=.07}}
function S.IsAudio(e) return e.LPKind=="speaker" or e.LPKind=="sub" end

-- Chaque sortie peut suivre le crossfader ou recevoir une seule platine.
S.Zones = {"Piste", "Bar", "Terrasse", "Accueil"}
S.Routes = {"Mix DJ", "A seule", "B seule", "Vidéo seule"}
for i=1,4 do
    for _,pair in ipairs({
        {"ZoneLevel",{0,100,100,"Niveau (%)"}},
        {"ZoneRoute",{1,#S.Routes,1,"Source"}},
        {"ZoneMute",{0,1,0,"Coupure"}}
    }) do
        local key=pair[1]..i
        table.insert(S.MixKeys,key)
        S.Ranges[key]=pair[2]
    end
end
S.PatchRanges.SoundZone={1,4,1,"Zone audio"}
S.Acoustics = {
    -- Gain transmis, de 0 à 1. Les caissons sont moins atténués.
    wall=0.16, door=0.30, prop=0.54, glass=0.42,
    rear={compact=0.52, club=0.38, festival=0.26},
    interval=0.22, tracesPerTick=8
}

-- Chaque chiffre désigne une mémoire, suivi d'une durée commune en temps.
function S.ParseShow(plan)
    if type(plan)~="string" or #plan>19 then return end
    local order,beats=plan:match("^([1-6]+)@(%d+)$")
    beats=tonumber(beats)
    if not order or #order>16 or not beats or beats<1 or beats>64 then return end
    return order,beats
end


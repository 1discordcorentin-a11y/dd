-- oink.industries
-- lua source: @militaryrp/gamemode/modules/spawnmenu/cl_browser.lua
local UI = Paradox.UI
local C = UI.Theme.colors
local browsers = setmetatable({}, { __mode = "k" })
local urls = {
["asset://garrysmod/html/dupes.html"] = true,
["asset://garrysmod/html/saves.html"] = true,
}

local FALLBACK_TEXT = Color(242, 246, 249)
local FALLBACK_MUTED = Color(175, 191, 204)
local FALLBACK_ACCENT = Color(85, 173, 255)
local FALLBACK_DANGER = Color(232, 86, 86)
local FALLBACK_BORDER = Color(48, 61, 72, 255)
local FALLBACK_SURFACE = Color(23, 30, 37, 255)
local FALLBACK_INPUT = Color(16, 20, 25, 255)
local FALLBACK_WINDOW = Color(16, 20, 25, 240)
local FALLBACK_HOVER = Color(43, 56, 68, 255)
local FALLBACK_SELECTED = Color(25, 51, 74, 255)

local function cssRGBA(col, alphaOverride)
local a = alphaOverride ~= nil and alphaOverride or ((col.a or 255) / 255)

return string.format("rgba(%d,%d,%d,%.3f)", col.r or 0, col.g or 0, col.b or 0, a)
end

local function cssHex(col)
return string.format("#%02x%02x%02x", col.r or 0, col.g or 0, col.b or 0)
end

local function buildCSS()
return string.format([[
@font-face{font-family:Manrope;src:url('asset://garrysmod/resource/fonts/Manrope-Regular.ttf');font-weight:400}
@font-face{font-family:Manrope;src:url('asset://garrysmod/resource/fonts/Manrope-Medium.ttf');font-weight:500}
:root{--nav:224rem;--gap:20rem;--text:%s;--muted:%s;--gold:%s;--danger:%s;--border:%s;--card:%s;--input:%s;--window:%s;--window-solid:%s;--hover:%s;--selected:%s}
*{box-sizing:border-box}body{margin:0;padding:0;background:transparent;font:400 14rem/1.5 Manrope,sans-serif;color:var(--text)}
button,input,a,control{font-family:inherit!important;text-shadow:none!important;outline-color:var(--gold)}
.options{width:var(--nav)!important;inset:0 auto 0 0;overflow-y:auto;overflow-x:hidden;border:1rem solid var(--border);border-radius:0;background:var(--card);padding:8rem}
.options ul{margin:0!important;padding:0!important;background:none!important;border:0!important;border-radius:0;list-style:none}
.options ul li{margin:0;padding:0;border-radius:0;color:var(--text);font-weight:400;transition:background .14s}
.options li.headline,.options li.subtitle{display:none}
.options li.clickable{padding-left:0!important}.options li>a{padding:8rem 12rem;min-height:36rem;display:block;font-size:14rem;color:var(--muted)!important;border:1rem solid transparent;border-radius:0;text-shadow:none!important}
.options li>a:hover{background:var(--hover);color:var(--text)!important}.options li>a.active{color:var(--text)!important;background:var(--selected);border:1rem solid var(--gold)}
.options li ul{padding-left:16rem!important}.options li ul a{font-size:13rem}
div.page{left:calc(var(--nav) + var(--gap))!important;right:0;top:0;bottom:0;overflow:hidden;border:1rem solid var(--border);border-radius:0;background:var(--card)}
workshopcontainer{inset:0!important;padding:16rem 16rem 64rem;background:transparent!important;border-radius:0;overflow-y:auto;overflow-x:hidden}
workshopmessage,loading{position:absolute;left:24rem;right:24rem;top:50%%;transform:translateY(-50%%);margin:0!important;font:400 18rem/1.5 Manrope,sans-serif;color:var(--muted);letter-spacing:0;text-shadow:none}
.options button,controls control,.ugc_settings a{height:auto;min-height:44rem;padding:10rem 12rem;font-size:14rem;font-weight:500;line-height:22rem;color:var(--text);border:1rem solid var(--border);border-radius:2rem;background:var(--input);box-shadow:none;text-shadow:none}
.options button:hover,controls control:hover,.ugc_settings a:hover{background:var(--hover);border-color:var(--gold);text-shadow:none}
.options button.disabled,controls control.disabled{color:var(--muted);background:var(--input);border-color:var(--border)}
workshopicon{margin:8rem;border:1rem solid var(--border);border-radius:0;background-color:var(--input);box-shadow:none}
workshopicon:hover{border-color:var(--gold)}workshopicon name,workshopicon author,workshopicon votes,workshopicon size{background:var(--window);color:var(--text);font-family:inherit;text-shadow:none}
workshopicon name{font-size:14rem;font-weight:500;padding:8rem 12rem}workshopicon author,workshopicon size{font-size:12rem;color:var(--muted)}
workshopicon description{background:var(--window-solid);font:400 13rem/1.5 Manrope,sans-serif;color:var(--text);padding:44rem 12rem 64rem}
workshopicon.installed,workshopicon.disabled{border-color:var(--gold)}workshopicon.invalid{border-color:var(--danger)}
workshopicon.installed name,workshopicon.disabled name,workshopicon.installed author,workshopicon.disabled author{background:var(--window);color:var(--text)}
pagination{bottom:12rem;background:var(--window);color:var(--text);border:1rem solid var(--border);border-radius:0;font-size:14rem;padding:4rem}
pagination .back,pagination .next{background-color:var(--input);border:1rem solid var(--border);border-radius:2rem;height:36rem}
pagination .back:hover,pagination .next:hover{background-color:var(--selected);border-color:var(--gold)}
.ugc_settings_button,.ugc_settings{background:var(--window-solid);color:var(--text);border:1rem solid var(--border);border-radius:0}.ugc_settings_button:hover{background:var(--selected);border-color:var(--gold)}
::-webkit-scrollbar{width:16rem;height:16rem}::-webkit-scrollbar-track{margin:12rem 0 16rem;background:transparent}::-webkit-scrollbar-thumb{background:var(--muted);border:6rem solid transparent;background-clip:padding-box;border-radius:0}::-webkit-scrollbar-corner{background:transparent}
@media(max-width:1100px){:root{--nav:176rem;--gap:16rem}.options{padding:8rem}.options li>a{padding:8rem;font-size:13rem}workshopcontainer{padding:16rem 12rem 60rem}}
]],
cssHex(C.text or FALLBACK_TEXT),
cssHex(C.muted or FALLBACK_MUTED),
cssHex(C.gold or FALLBACK_ACCENT),
cssHex(C.danger or FALLBACK_DANGER),
cssRGBA(C.border or FALLBACK_BORDER),
cssRGBA(C.surface or FALLBACK_SURFACE),
cssRGBA(C.input or FALLBACK_INPUT),
cssRGBA(C.window or FALLBACK_WINDOW, 0.94),
cssRGBA(C.window or FALLBACK_WINDOW, 0.97),
cssRGBA(C.hover or FALLBACK_HOVER),
cssRGBA(C.selected or FALLBACK_SELECTED)
)
end

local function apply(panel)
local data = util.TableToJSON({ css = buildCSS(), scale = UI.Options.scale })
panel:QueueJavascript(string.format([[
        (function(){
            var url=window.location.href.split(/[?#]/)[0];
            if(url!=='asset://garrysmod/html/dupes.html'&&url!=='asset://garrysmod/html/saves.html')return;
            if(!document.head)return;
            var data=%s,style=document.getElementById('paradox-spawn-browser');
            if(!style){style=document.createElement('style');style.id='paradox-spawn-browser';document.head.appendChild(style);}
            document.documentElement.style.fontSize=data.scale+'px';style.textContent=data.css;
        })();
    ]], data))
end

function UI.StyleSpawnBrowser(panel)
browsers[panel] = true

if panel.paradoxSpawnBrowser then return panel end

panel.paradoxSpawnBrowser = true

local ready = panel.OnDocumentReady
panel.OnDocumentReady = function(self, url)
if ready then ready(self, url) end
if urls[url:match("^[^?#]+") or url] then apply(self) end
end

apply(panel)

return panel
end

local function refreshBrowsers()
for panel in pairs(browsers) do
if IsValid(panel) then apply(panel) end
end
end

hook.Add("Paradox.UIScaleChanged", "ParadoxMRP.SpawnBrowser", refreshBrowsers)
hook.Add("Paradox.UIPaletteChanged", "ParadoxMRP.SpawnBrowser", refreshBrowsers)
hook.Add("Paradox.UIThemeChanged", "ParadoxMRP.SpawnBrowser.Theme", refreshBrowsers)


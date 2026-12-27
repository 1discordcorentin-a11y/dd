-- oink.industries
-- lua source: addons/marnal_physblood/lua/ghm_physblood/cl_shadercheck.lua
--[[ ============================================================================
  GHM PhysBlood  -  (c) 2026 Yosuf Nikchighamsari.  All rights reserved.

  This file is part of the published Garry's Mod addon "GHM PhysBlood".
  You are free to install and play with it in Garry's Mod.

  You may NOT decompile, deobfuscate, copy, re-pack, re-upload, resell, or
  redistribute this addon or any part of it, in any form, without the written
  permission of the author. Only the author holds the right to decompile or
  modify this source.

  If you want to use part of this in your own work, ask first.
============================================================================ ]]
local G=GHMPB
G.ShaderCheck=G.ShaderCheck or{ }local SC=G.ShaderCheck
local NOTE_DIR,NOTE_FILE= "ghm_physblood" , "ghm_physblood/shader_notice.txt"local function Size(rel)local s=file.Size(rel, "GAME" )if(not s or s<0)and file.Exists( "garrysmod/" ..rel, "BASE_PATH" )then s=file.Size( "garrysmod/" ..rel, "BASE_PATH" )end
return(s and s>=0)and s or nil
end
function SC.Run( )local pack,pre=G.ShaderPack,G.ShaderPrefix or""local r= {state= "ok" ,missing= { } ,outdated= { } ,old= { } ,total=0,present=0,version=pack and pack.version or"?" ,prefix=pre}if not pack or not pack.files then r.state= "unknown"SC.result=r return r end
local dx11=G.GPU and G.GPU.isDX11
local need,have,missingNeeded=0,0,0
for name,size in SortedPairs(pack.files)do
r.total=r.total+1
local needed= (string.sub(name, -2) == "30" )or dx11
if needed then need=need+1 end
local sz=Size( "shaders/fxc/" ..pre..name.. ".vcs" )if not sz then
r.missing[ #r.missing+1] =name
if needed then missingNeeded=missingNeeded+1 end
else
r.present=r.present+1
if needed then have=have+1 end
if sz~=size then r.outdated[ #r.outdated+1] =name end
end
end
if have==0 then r.state= "missing"elseif#r.outdated>0 then r.state= "outdated"elseif missingNeeded>0 then r.state= "incomplete"end
r.need,r.have,r.missingNeeded=need,have,missingNeeded
local seen= { }for _,f in ipairs(file.Find( "shaders/fxc/ghmpb*.vcs" , "GAME" )or{ } )do
local p=string.match(string.lower(f) , "^(ghmpb[%w]-_)surface_ps30%.vcs$" )if p and p~=string.lower(pre)and not seen[p]then seen[p] =true r.old[ #r.old+1] =p end
end
table.sort(r.old)SC.result=r
return r
end
function SC.Summary(r)r=r or SC.result or SC.Run( )if r.state== "ok"then return"installed (" ..r.version.. " pack)"elseif r.state== "outdated"then return"OUTDATED - update to " ..r.version.. " pack (old shaders cause blue/wrong blood)"elseif r.state== "incomplete"then return"incomplete - " .. (r.need-r.have) .. " of " ..r.need.. " missing (install " ..r.version.. " pack)"elseif r.state== "missing"then return"not installed"end
return"unknown"end
local function Dismissed(r)local s=file.Read(NOTE_FILE, "DATA" )return s~=nil and string.Trim(s) == ( "v2:" ..r.version.. ":" ..r.state)end
local function Dismiss(r)if not file.IsDir(NOTE_DIR, "DATA" )then file.CreateDir(NOTE_DIR)end
file.Write(NOTE_FILE, "v2:" ..r.version.. ":" ..r.state)end
function SC.Text(r)local pack=G.ShaderPack or{ }local t
if r.state== "missing"then
t= "The GHM PhysBlood shader files are not installed, so the mod runs in its Lite renderer (no flowing liquid, no wet, "
.. "glossy film). The Steam Workshop can not deliver compiled shaders: install the " ..r.version.. " shader pack for the full look."elseif r.state== "outdated"then
local missNote= (r.missingNeeded and r.missingNeeded>0)and( " and " ..r.missingNeeded.. " new shader file(s) from " ..r.version.. " are missing" )or""t= "Your installed GHM PhysBlood shaders come from an older version (" .. #r.outdated.. " outdated file(s)" ..missNote.. ").\n\n"
.. "IMPORTANT: Running older shaders with GHM PhysBlood " .. (G.Version or r.version) .. " causes BLUE or broken blood colours "
.. "and missing effects (bullet holes, screen blood).\n\n"
.. "How to fix (takes 30 seconds):\n"
.. "  1. Click \"Download " ..r.version.. " shader pack\" below.\n"
.. "  2. Close Garry's Mod and extract the whole .zip into a folder.\n"
.. "  3. Double-click Install_GHM_PhysBlood_Shaders.bat — it updates your shaders in place."elseif r.state== "incomplete"then
t= "Some GHM PhysBlood shader files are missing (" .. (r.need-r.have) .. " of " ..r.need.. "). "
.. "Missing or mismatched shaders can cause broken or blue blood colours.\n\n"
.. "Download and run the installer of the " ..r.version.. " shader pack again."else
t= "The GHM PhysBlood shaders of this version (" ..r.version.. ") are installed and up to date."end
if#r.old>0 then
t=t.. "\n\nShader sets of earlier versions are installed too (" ..table.concat(r.old, ", " ) .. "): this version does not "
.. "use them. The installer can move them out of the way."end
return t.. "\n\nDownload link: " .. (pack.url or"?" )end
function SC.StartBanner(r)r=r or SC.result
if not r or(r.state~= "outdated"and r.state~= "incomplete" )then
hook.Remove( "HUDPaint" , "ghmpb_shader_outdated_hud" )return
end
local untilT=RealTime( ) +25
hook.Add( "HUDPaint" , "ghmpb_shader_outdated_hud" ,function( )if(G.Lite and G.Lite.on)or not(G.cv and G.cv.enable and G.cv.enable:GetBool( ) )then
hook.Remove( "HUDPaint" , "ghmpb_shader_outdated_hud" )return
end
local rem=untilT-RealTime( )if rem<=0 then
hook.Remove( "HUDPaint" , "ghmpb_shader_outdated_hud" )return
end
local a=math.Clamp(rem/3,0,1) *235
local msg1= "GHM PhysBlood: OUTDATED SHADER PACK DETECTED — old shaders cause BLUE / broken blood!"local msg2= "Download & install the new " ..tostring(r.version) .. " Shader Pack (type ghmpb_shader_check in console)"surface.SetFont( "DermaDefaultBold" )local w1=surface.GetTextSize(msg1)surface.SetFont( "DermaDefault" )local w2=surface.GetTextSize(msg2)local bw=math.max(w1,w2) +32
local bx,by=math.floor( (ScrW( ) -bw) *0.5) ,18
draw.RoundedBox(6,bx,by,bw,46,Color(45,12,12,a) )surface.SetDrawColor(235,90,50,a)surface.DrawOutlinedRect(bx,by,bw,46,1)draw.SimpleText(msg1, "DermaDefaultBold" ,ScrW( ) *0.5,by+14,Color(255,195,90,math.min(255,a+20) ) ,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)draw.SimpleText(msg2, "DermaDefault" ,ScrW( ) *0.5,by+32,Color(240,240,240,math.min(255,a+20) ) ,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)end)end
function SC.Popup(r)r=r or SC.Run( )local pack=G.ShaderPack or{ }if IsValid(SC.frame)then SC.frame:Remove( )end
local fr=vgui.Create( "DFrame" )SC.frame=fr
local isWarn= (r.state== "outdated"or r.state== "incomplete" )fr:SetTitle(r.state== "ok"and"GHM PhysBlood - shaders"or(r.state== "outdated"and( "GHM PhysBlood - SHADER UPDATE REQUIRED (" ..r.version.. ")" )or(r.state== "incomplete"and( "GHM PhysBlood - shader files incomplete (" ..r.version.. ")" )or"GHM PhysBlood - shaders not installed" ) ) )if file.Exists( "materials/ghm_physblood/icon64.png" , "GAME" )then fr:SetIcon( "ghm_physblood/icon64.png" )end
fr:SetSize(math.min(620,ScrW( ) -40) ,isWarn and 345 or 300)fr:Center( )fr:MakePopup( )if isWarn then
local ban=vgui.Create( "DPanel" ,fr)ban:Dock(TOP)ban:SetTall(44)ban:DockMargin(4,4,4,2)function ban:Paint(w,h)draw.RoundedBox(4,0,0,w,h,Color(115,28,22,235) )surface.SetDrawColor(235,100,60,220)surface.DrawOutlinedRect(0,0,w,h,1)draw.SimpleText( "OUTDATED SHADER PACK — OLD SHADERS CAUSE BLUE / BROKEN BLOOD" , "DermaDefaultBold" ,10,13,Color(255,220,120) ,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)draw.SimpleText( "Install the new " ..tostring(r.version) .. " Shader Pack below so blood colours and new effects work properly." , "DermaDefault" ,10,31,Color(245,235,235) ,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)end
end
local txt=vgui.Create( "RichText" ,fr)txt:Dock(FILL)txt:DockMargin(4,4,4,4)txt:InsertColorChange(235,235,235,255)txt:AppendText(SC.Text(r) )function txt:PerformLayout( )if self.SetFontInternal then self:SetFontInternal( "DermaDefault" )end end
local row=vgui.Create( "DPanel" ,fr)row:Dock(BOTTOM)row:SetTall(30)row:DockMargin(4,4,4,2)row:SetPaintBackground(false)local function Btn(text,fn,right,highlight)local b=vgui.Create( "DButton" ,row)b:SetText(text)b:SizeToContentsX(18)b:Dock(right and RIGHT or LEFT)b:DockMargin(right and 6 or 0,0,right and 0 or 6,0)if highlight then
b:SetTextColor(Color(255,255,255) )function b:Paint(w,h)local hov=self:IsHovered( )draw.RoundedBox(4,0,0,w,h,hov and Color(50,155,75)or Color(38,125,60) )end
end
b.DoClick=fn
return b
end
if r.state~= "ok"then
Btn( "Download " ..r.version.. " shader pack" ,function( )gui.OpenURL(pack.url)end,false,true)Btn( "Copy link" ,function( )SetClipboardText(pack.url or"" )chat.AddText(Color(255,180,80) , "[GHM PhysBlood] " ,color_white, "Shader pack download link copied to clipboard." )end)if isWarn and not(G.Lite and G.Lite.on)then
Btn( "Use Lite mode for now" ,function( )if G.Lite and G.Lite.ForceFallback then G.Lite.ForceFallback( "outdated shader pack" )end
hook.Remove( "HUDPaint" , "ghmpb_shader_outdated_hud" )chat.AddText(Color(255,180,80) , "[GHM PhysBlood] " ,color_white, "Switched to Lite mode for this session (normal red blood) until you install the " ..r.version.. " shader pack." )fr:Close( )end)end
end
if pack.page and not isWarn then Btn( "Workshop page" ,function( )gui.OpenURL(pack.page)end)end
if r.state~= "ok"then
Btn( "Don't remind me" ,function( )Dismiss(r)fr:Close( )end,true)Btn( "Later" ,function( )fr:Close( )end,true)else
Btn( "Close" ,function( )fr:Close( )end,true)end
end
function SC.Report(r)r=r or SC.Run( )MsgC(Color(255,180,80) , "[GHM PhysBlood] " ,color_white, "shader files (" ..r.prefix.. ", pack " ..r.version.. "): " ..SC.Summary(r) .. "\n" )if#r.outdated>0 then MsgN( "  older than this version's pack: " ..table.concat(r.outdated, ", " ) )end
if#r.missing>0 and r.state~= "missing"then MsgN( "  missing: " ..table.concat(r.missing, ", " ) )end
if#r.old>0 then MsgN( "  shader sets of earlier versions (unused): " ..table.concat(r.old, ", " ) )end
end
concommand.Add( "ghmpb_shader_check" ,function( )local r=SC.Run( )SC.Report(r)SC.Popup(r)end,nil, "GHM PhysBlood: check the installed shader files against this version's shader pack" )hook.Add( "InitPostEntity" , "ghmpb_shadercheck" ,function( )local tries=0
local reported=false
local function Check( )tries=tries+1
local ok,r=pcall(SC.Run)if not ok or not r then return end
if not reported then
reported=true
SC.Report(r)end
if r.state== "ok"or r.state== "unknown"then return end
if not G.cv.enable:GetBool( )then return end
if r.state== "missing"and G.cv.rendermode and G.cv.rendermode:GetInt( ) ==2 then return end
if gui.IsGameUIVisible and gui.IsGameUIVisible( )and tries<60 then
timer.Simple(2,Check)return
end
if r.state== "outdated"or r.state== "incomplete"then
chat.AddText(Color(255,95,70) , "[GHM PhysBlood] " ,Color(255,220,120) , "OUTDATED SHADER PACK! " ,color_white, "Older shaders cause blue/broken blood in " ..tostring(G.Version or r.version) .. ". Download the new " ..tostring(r.version) .. " Shader Pack (type ghmpb_shader_check)." )SC.StartBanner(r)else
chat.AddText(Color(255,180,80) , "[GHM PhysBlood] " ,color_white, "Shader files: " ..SC.Summary(r) .. " - ghmpb_shader_check for details." )end
if Dismissed(r)then return end
SC.Popup(r)end
timer.Simple(5,Check)end)


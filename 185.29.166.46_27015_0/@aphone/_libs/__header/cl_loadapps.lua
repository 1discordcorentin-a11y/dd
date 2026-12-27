-- oink.industries
-- lua source: @aphone/_libs/__header/cl_loadapps.lua
function aphone.RegisterApp(app)
if not app or not app.name or not app.icon then
print("[APhone] Tried to register a app with missing params")
return
end

if isstring(app.icon) then
local builtin = string.match(app.icon, "^akulla/aphone/(app_[%w_]+%.png)$")

if builtin and not file.Exists("materials/" .. app.icon, "GAME") then
local fallback = "akulla/aphone/frosted/" .. builtin

if file.Exists("materials/" .. fallback, "GAME") then
app.icon = fallback
end
end

app.icon = Material(app.icon, "smooth 1")
end

aphone.RegisteredApps[app.name] = app
end


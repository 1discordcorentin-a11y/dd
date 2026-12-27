-- oink.industries
-- lua source: @militaryrp/gamemode/modules/f4menu/cl_f4_core.lua
ParadoxMRP.F4 = ParadoxMRP.F4 or {}

local UI, MRPUI = Paradox.UI, ParadoxMRP.UI
local R, C = UI.Renderer, UI.Theme.colors
local F4 = ParadoxMRP.F4
local S = {activeView = "jobs", activeSettingsCat = "keys", toggleCooldown = 0}
F4._cl = S

local colModalScrim = Color(8, 10, 14, 178)
local function drawGlassCard(w, h)
R.Rect(0, 0, w, h, 0, C.window)
R.Outline(0, 0, w, h, 0, C.border)
end

function S.label(parent, text, font, x, y, w, h, color, alignment)
local label = UI.Create("DLabel", parent)
label:SetPos(x, y)
label:SetSize(w, h)
label:SetFont(MRPUI.Font(font))
label:SetTextColor(color or C.text)
label:SetContentAlignment(alignment or 4)
label:SetText(text)
MRPUI.StyleLabel(label, font, alignment or 4)

return label
end

function S.scroll(parent, x, y, w, h)
local host = vgui.Create("EditablePanel", parent)
host:SetPos(x, y)
host:SetSize(w, h)
local scroll = UI.Scroll(host)
scroll.paradoxCanvasPadding = 0

return scroll
end

local accents = {
["à"] = "À", ["â"] = "Â", ["ä"] = "Ä", ["ç"] = "Ç", ["è"] = "È", ["é"] = "É",
["ê"] = "Ê", ["ë"] = "Ë", ["î"] = "Î", ["ï"] = "Ï", ["ô"] = "Ô", ["ö"] = "Ö",
["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü", ["œ"] = "Œ",
}

function S.upper(value)
return (string.upper(value):gsub("[\195\197][\128-\191]", accents))
end

local function formatNumber(n)
local s = tostring(math.floor(tonumber(n) or 0))
local out = s:reverse():gsub("(%d%d%d)", "%1 "):reverse()
return string.Trim(out)
end

local function closeModal()
if IsValid(S.activeModal) then
S.activeModal:Remove()
S.activeModal = nil
end
end

local function stopCapture()
S.capturingActionID = nil
S.bindConflictInfo = nil
if ParadoxMRP.Binds then ParadoxMRP.Binds.SetCapturing(false) end
end

function F4.IsOpen()
return IsValid(S.overlay)
end

function F4.GetActiveView()
return S.activeView
end

function F4.Close(immediate)
stopCapture()
closeModal()
if IsValid(S.overlay) then
S.toggleCooldown = CurTime() + 0.25
if immediate == true then S.overlay:Remove() else MRPUI.CloseOverlay(S.overlay) end
S.overlay = nil
end
end


function S.dressPreview(panel, ply)
local ent = panel:GetEntity()
local char = ply:GetChar()
if not IsValid(ent) or not char or ent:GetModel() ~= ply:GetModel() then return end

local uniforms = ParadoxMRP.Uniforms
local hidden = char:GetHideInsignia()
ent:SetSkin(ply:GetSkin())
for _, part in ipairs(ply:GetBodyGroups()) do
local mask = hidden and uniforms.IsLockedBodygroup(part.name)
ent:SetBodygroup(part.id, mask and 0 or ply:GetBodygroup(part.id))
end
if uniforms.CanChooseCamo(ent:GetModel(), ent:SkinCount()) then
uniforms.ApplyCamo(ent, ply:GetNW2Int("MarnalCamouflage", 0))
end
uniforms.WardrobeInsignia(ent, ply, hidden)
local accessories = uniforms.Accessories
if accessories.Profile(ent:GetModel()) or uniforms.Gear.Profile(ent:GetModel()) then
accessories.BindPreview(panel, accessories.ReadEntity(ply), ply)
end
end

function S.regimentName(job)
if not job then return "" end
local unit = job.regiment and ParadoxMRP.JobRegiments[job.regiment]
return unit and unit.name or job:GetCategory() or ""
end


function S.currentJob(ply)
local char = ply:GetChar()
return Paradox.JobsByTeam[ply:Team()] or (char and Paradox.Jobs[char:GetJob()])
end

local function evaluateJobEligibility(ply, job, occupied)
local char = ply:GetChar()
if not char or char:GetFaction() ~= job.faction then return "blocked", "Indisponible" end

local reason = ParadoxMRP.JobDenial(ply, job)
if reason then return "blocked", reason end
if S.currentJob(ply) == job then return "current", "Affectation actuelle" end

local limit = job:GetMaxPlayers()
if limit and limit > 0 and occupied >= limit then return "full", "Complet" end
if ply:InVehicle() then return "blocked", "En véhicule" end
local det = ParadoxMRP.Detention
if det.IsCuffed(ply) or det.IsJailed(ply) or det.IsKnockedOut(ply) then return "blocked", "Indisponible" end

local ranks = ParadoxMRP.Ranks
if ranks and ranks.GetGroupForJob then
local _, _, minimum = ranks.GetGroupForJob(job:GetID())
local rank = ranks.GetPlayerRank(ply)

if minimum and minimum > 1 and (not rank or rank.id < minimum) then return "blocked", "Grade requis" end
end

return "available", "Disponible"
end

local function openConfirmModal(u, titleText, lines, confirmLabel, variant, onConfirm)
closeModal()
if not IsValid(S.overlay) then return end

S.activeModal = vgui.Create("EditablePanel", S.overlay)
S.activeModal:SetPos(0, 0)
S.activeModal:SetSize(S.overlay:GetWide(), S.overlay:GetTall())
S.activeModal:SetZPos(100)
S.activeModal.Paint = function(_, w, h)
surface.SetDrawColor(colModalScrim)
surface.DrawRect(0, 0, w, h)
end

local mw, mh = math.min(u(640), S.overlay:GetWide() - u(48)), math.min(u(340), S.overlay:GetTall() - u(48))
local card = vgui.Create("DPanel", S.activeModal)
card:SetSize(mw, mh)
card:Center()
card.Paint = function(_, w, h)
drawGlassCard(w, h)
draw.SimpleText(titleText, MRPUI.Font("heading"), u(28), u(26), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
R.Rect(u(28), u(68), w - u(56), 1, 0, C.divider)
local y = u(88)
for i, line in ipairs(lines) do
draw.SimpleText(line, MRPUI.Font(i == 1 and "caption16" or "body14"), u(28), y, i == 1 and C.text or C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
y = y + u(30)
end
R.Rect(u(28), h - u(92), w - u(56), 1, 0, C.divider)
end

local cancelBtn = ParadoxMRP.UI.LayoutButton(card)
cancelBtn:SetPos(u(28), mh - u(72))
cancelBtn:SetSize(u(180), u(46))
cancelBtn.paradoxVariant = "ghost"
cancelBtn:SetFont(MRPUI.Font("action"))
cancelBtn:SetText("ANNULER")
cancelBtn.DoClick = closeModal

local okBtn = ParadoxMRP.UI.LayoutButton(card)
okBtn.paradoxVariant = variant or "primary"
okBtn:SetPos(mw - u(248), mh - u(72))
okBtn:SetSize(u(220), u(46))
okBtn:SetFont(MRPUI.Font("action"))
okBtn:SetText(S.upper(confirmLabel or "Confirmer"))
okBtn.DoClick = function()
closeModal()
if onConfirm then onConfirm() end
end
end


S.formatNumber = formatNumber
S.closeModal = closeModal
S.stopCapture = stopCapture
S.evaluateJobEligibility = evaluateJobEligibility
S.openConfirmModal = openConfirmModal


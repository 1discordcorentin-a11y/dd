-- oink.industries
-- lua source: addons/ld_misc/lua/entities/ld_paintball_board/cl_init.lua
include("shared.lua")

LD_Intranet = LD_Intranet or {}
LDUI = LDUI or {}
if not LD_Intranet.BoardTVStart then include("ld_intranet/client/cl_board_tv.lua") end
local SW, SH, PAGE_SIZE = 1440, 840, 11

-- Ajuste un texte a son emplacement fixe dans la carte (string, string,
-- number x/y/largeur/hauteur, Color) ; retour nil.
local function drawTeamText(text, font, x, y, width, height, color)
    surface.SetFont(font)
    local tw, th = surface.GetTextSize(text)
    local scale = math.min(1, width / math.max(tw, 1), height / math.max(th, 1))
    local transform = Matrix()
    transform:Translate(Vector(x, y, 0))
    transform:Scale(Vector(scale, scale, 1))
    cam.PushModelMatrix(transform, true)
    draw.SimpleText(text, font, 0, 0, color)
    cam.PopModelMatrix()
end

-- Bounds adaptes a la grande TV sans modifier ceux des autres ecrans ; nil.
function ENT:Initialize()
    self:SetRenderBounds(Vector(-16, -78, -48), Vector(16, 78, 48))
    self._ldBoardTVBounds = true
end

-- Le marqueur physique reste invisible, comme les TV budget ; retour nil.
function ENT:Draw() end

-- Peint equipes et classement pagine dans le chassis commun ; retour nil.
function ENT:DrawTranslucent()
    if not LDUI.PaintBevel or not LD_Intranet.BoardTVStart or not LD_Paintball or not LD_Paintball.ClientMatch then return end
    local PB, C = LD_Paintball, LDUI.C
    local x, y = LD_Intranet.BoardTVStart(self, {sw = SW, sh = SH, title = "PAINTBALL // ÉQUIPES ET SCORES", accent = C.staffAccent})
    if not x then return end
    local state = PB.ClientMatch
    draw.SimpleText("ZONE D'ENTRAÎNEMENT", "LD.Display", x + 28, y + 52, C.text)
    draw.SimpleText("[E] S'inscrire / gérer", "LD.Headline", x + SW - 28, y + 60, C.muted, TEXT_ALIGN_RIGHT)
    local width = (SW - 56 - 5 * 14) / 6
    local members = {0, 0, 0, 0, 0, 0}
    for _, row in ipairs(state.sorted) do
        if row.active then members[row.team] = members[row.team] + 1 end
    end
    for i, entry in ipairs(PB.Colors) do
        local tx = x + 28 + (i - 1) * (width + 14)
        LDUI.PaintBevel(tx, y + 106, width, 110, 8, C.card)
        surface.SetDrawColor(entry[3])
        surface.DrawRect(tx, y + 106, 4, 110)
        drawTeamText(entry[2], "LD.Headline", tx + 16, y + 116, width - 32, 24, C.text)
        drawTeamText(state.totals[i] .. " pts", "LD.Display", tx + 16, y + 145, width - 32, 32, C.text)
        drawTeamText(members[i] .. " en jeu", "LD.Body", tx + 16, y + 188, width - 32, 18, C.muted)
    end
    draw.SimpleText("CLASSEMENT INDIVIDUEL", "LD.Headline", x + 28, y + 236, C.text)
    draw.SimpleText("ÉQUIPE", "LD.Subhead", x + 720, y + 240, C.muted)
    draw.SimpleText("POINTS", "LD.Subhead", x + 1120, y + 240, C.muted, TEXT_ALIGN_CENTER)
    draw.SimpleText("TOUCHES REÇUES", "LD.Subhead", x + SW - 28, y + 240, C.muted, TEXT_ALIGN_RIGHT)
    local pages = math.max(1, math.ceil(#state.sorted / PAGE_SIZE))
    local page = math.floor(CurTime() / 8) % pages
    local first = page * PAGE_SIZE + 1
    for n = 0, PAGE_SIZE - 1 do
        local rank = first + n
        local row = state.sorted[rank]
        if not row then break end
        local ry = y + 278 + n * 43
        LDUI.PaintBevel(x + 28, ry, SW - 56, 38, 5, C.card)
        surface.SetDrawColor(PB.Colors[row.team][3])
        surface.DrawRect(x + 28, ry, 4, 38)
        draw.SimpleText(rank .. ". " .. PB.FitName(row.name, "LD.Headline", 620), "LD.Headline", x + 44, ry + 19, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(PB.Colors[row.team][2] .. (row.active and "" or " · Retiré"), "LD.Subhead", x + 720, ry + 19, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(row.hits, "LD.Headline", x + 1120, ry + 19, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(row.received, "LD.Headline", x + SW - 65, ry + 19, C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    if #state.sorted == 0 then
        draw.SimpleText("Aucun inscrit · Approchez et appuyez sur E pour choisir une équipe.", "LD.Headline", x + SW / 2, y + 440, C.muted, TEXT_ALIGN_CENTER)
    end
    draw.SimpleText("1 touche = 1 point · Neutralisé " .. PB.GetProtectionDuration() .. " s : protégé, tirs bloqués", "LD.Subhead", x + 28, y + SH - 52, C.muted)
    draw.SimpleText("Équipe fixe jusqu'au reset", "LD.Body", x + 28, y + SH - 28, C.muted)
    LD_Intranet.BoardTVEnd()
end


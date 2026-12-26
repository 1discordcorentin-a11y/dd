-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/entities/lbdh_entr_mine_inerte/cl_init.lua
include("shared.lua")

-- Teinte selon le sort de la mine (sautée / détruite : noircie ; manquée : rougie) et petite étiquette quand on est
-- près : « [E] Neutraliser » pour l'élève, l'état pour les autres.
local TEINTE = {
    [3] = { 0.38, 0.35, 0.32 },   -- DETRUITE
    [4] = { 0.38, 0.35, 0.32 },   -- DETRUITE_HORS
    [5] = { 0.30, 0.27, 0.25 },   -- SAUTEE
    [6] = { 1.00, 0.55, 0.50 },   -- MANQUEE
}

function ENT:Draw()
    local t = TEINTE[self:GetEtat()]
    if t then render.SetColorModulation(t[1], t[2], t[3]) end
    self:DrawModel()
    if t then render.SetColorModulation(1, 1, 1) end
end

local function libelle(self, M)
    local etat = self:GetEtat()
    local ETAT = M.ETAT
    if etat == ETAT.LEURRE then
        local l = M.Leurres[self:GetSorte()]
        return l and Limule.L("lbdh_entr.mines.leurre." .. l.id) or "", "Text2"
    end
    if etat == ETAT.MANQUEE then return Limule.L("lbdh_entr.mines.bilan.e.0"), "Bad" end
    if etat == ETAT.REVELEE then
        if self:GetEleve() == LocalPlayer() then return Limule.L("lbdh_entr.mines.mine_e", { n = self:GetNumero() }), "Accent" end
        return Limule.L("lbdh_entr.mines.fen.etat.1"), "Warn"
    end
    local col = (etat == ETAT.SAUTEE or etat == ETAT.DETRUITE_HORS) and "Bad" or "Ok"
    if etat == ETAT.DETRUITE_HORS then col = "Warn" end
    return Limule.L("lbdh_entr.mines.fen.etat." .. etat), col
end

function ENT:DrawTranslucent()
    local E = LBDH_ENTR
    local M, K = E and E.Mines, E and E.UI
    local UI = Limule and Limule.UI
    if not M or not M.Police3D or not K or not K.Cadre or not UI or not UI.RoundRect then return end
    local lp = LocalPlayer()
    local d = lp:GetPos():Distance(self:GetPos())
    if d > 260 then return end
    local texte, colCle = libelle(self, M)
    if texte == "" then return end
    local C = UI.Colors
    local a = math.Clamp((260 - d) / 60, 0, 1)
    local pos = self:GetPos() + Vector(0, 0, self:OBBMaxs().z + 12)
    cam.Start3D2D(pos, Angle(0, EyeAngles().y - 90, 90), 0.05)
        surface.SetAlphaMultiplier(a)
        -- police FIXE (unités 3D2D, pas d'échelle d'écran) ; boîte à la hauteur de la ligne
        local f = M.Police3D(34, 700)
        local w = UI.TextW(texte, f) + 70
        local h = math.max(56, draw.GetFontHeight(f) + 16)
        K.Cadre(-w / 2, -h, w, h, h / 2, C.Bg, C.Line)
        UI.Dot(-w / 2 + 30, -h / 2, 14, C[colCle] or C.Text)
        draw.SimpleText(texte, f, -w / 2 + 48, -h / 2, C.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        surface.SetAlphaMultiplier(1)
    cam.End3D2D()
end


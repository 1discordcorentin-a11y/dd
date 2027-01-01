-- oink.industries
-- lua source: addons/lp_pipi/lua/lp_pipi/cl_pipi.lua
--[[-------------------------------------------------------------------------
    lp_pipi : client — jet (texture qui défile, léger tremblement), gouttes et éclaboussures à l'impact,
    son de jet (au sol / sur les vêtements, fondu de l'un à l'autre), gouttes sur l'écran de la victime, jauge « Vessie ».
    Coût : liste des joueurs en train de faire pipi relue 4×/s ; rien d'autre hors pipi.
---------------------------------------------------------------------------]]
local P = LPPipi
local cfg = P.Config
local E = P.ETAT

-- 1.0.2 : l'appât (weapon_bugbait, arme du SDF) s'appelle « Caca ». Arme du jeu de base (pas une arme Lua) : on remplace
-- son texte traduit (#HL2_Bugbait), utilisé par le sélecteur d'armes, et son nom dans le fil des morts (weapon_bugbait).
language.Add("HL2_Bugbait", "Caca")
language.Add("weapon_bugbait", "Caca")

local MAT_JET = Material("lp_pipi/jet")
local MAT_GOUTTE = Material("lp_pipi/goutte")
local MAT_ECRAN = Material("lp_pipi/ecran")
local COULEUR = Color(255, 238, 150, 235)

---------------------------------------------------------------- qui fait pipi ?
local actifs = {}
timer.Create("LPPipi.Actifs", 0.25, 0, function()
    actifs = {}
    local oeil = EyePos()
    for _, p in ipairs(player.GetAll()) do
        if p:GetNW2Int("LPPipi", 0) == E.JET and p:GetPos():DistToSqr(oeil) < cfg.Distance ^ 2 then actifs[#actifs + 1] = p end
    end
end)

---------------------------------------------------------------- sons (par joueur)
local sons = {}
local function sonsDe(p)
    local s = sons[p]
    if not s then
        s = { sol = CreateSound(p, "lp_pipi/jet_sol.wav"), tissu = CreateSound(p, "lp_pipi/jet_tissu.wav"), vSol = 0, vTissu = 0 }
        s.sol:SetSoundLevel(64) s.tissu:SetSoundLevel(62)
        sons[p] = s
    end
    return s
end
local function couper(p)
    local s = sons[p]
    if not s then return end
    s.sol:FadeOut(0.15) s.tissu:FadeOut(0.15)
    sons[p] = nil
end

---------------------------------------------------------------- calcul par image (trajectoire + effets)
local etat = {}   -- [joueur] = { pts, tr, emetteur, prochaineGoutte }

hook.Add("Think", "LPPipi", function()
    local vus = {}
    for _, p in ipairs(actifs) do
        if IsValid(p) and p:GetNW2Int("LPPipi", 0) == E.JET then
            vus[p] = true
            local e = etat[p] or {}
            etat[p] = e
            -- le jet « sort » progressivement au début (0,25 s)
            local age = CurTime() - p:GetNW2Float("LPPipiDebut", 0)
            local n = math.max(3, math.min(cfg.Points, math.floor(age / cfg.Pas) + 3))
            e.pts, e.tr = P.Arc(p, n)
            -- son : au sol ou sur quelqu'un
            local s = sonsDe(p)
            local surJoueur = e.tr and IsValid(e.tr.Entity) and e.tr.Entity:IsPlayer()
            local cibleSol, cibleTissu = e.tr and (surJoueur and 0 or 1) or 0.25, surJoueur and 1 or 0
            s.vSol = Lerp(FrameTime() * 8, s.vSol, cibleSol)
            s.vTissu = Lerp(FrameTime() * 8, s.vTissu, cibleTissu)
            if not s.sol:IsPlaying() then s.sol:PlayEx(0, math.random(96, 104)) end
            if not s.tissu:IsPlaying() then s.tissu:PlayEx(0, math.random(96, 104)) end
            s.sol:ChangeVolume(s.vSol * 0.85, 0) s.tissu:ChangeVolume(s.vTissu * 0.9, 0)
            -- gouttes / éclaboussures à l'impact
            if e.tr and CurTime() >= (e.prochaine or 0) then
                e.prochaine = CurTime() + 0.03
                e.emetteur = e.emetteur or ParticleEmitter(e.tr.HitPos, false)
                if e.emetteur then
                    e.emetteur:SetPos(e.tr.HitPos)
                    for _ = 1, surJoueur and 1 or 2 do
                        local g = e.emetteur:Add(MAT_GOUTTE, e.tr.HitPos + e.tr.HitNormal * 1.5)
                        if g then
                            g:SetVelocity(e.tr.HitNormal * math.Rand(25, 70) + VectorRand() * 35)
                            g:SetGravity(Vector(0, 0, -520))
                            g:SetDieTime(math.Rand(0.25, 0.55))
                            g:SetStartAlpha(220) g:SetEndAlpha(0)
                            local t = math.Rand(0.6, 1.5)
                            g:SetStartSize(t) g:SetEndSize(t * 0.6)
                            g:SetColor(255, 236, 150)
                            g:SetCollide(true) g:SetBounce(0.15)
                        end
                    end
                end
            end
        end
    end
    for p, e in pairs(etat) do
        if not vus[p] then
            if e.emetteur then e.emetteur:Finish() end
            etat[p] = nil
            couper(p)
        end
    end
end)

---------------------------------------------------------------- dessin du jet
hook.Add("PostDrawTranslucentRenderables", "LPPipi", function(profondeur, ciel)
    if profondeur or ciel then return end
    local t = CurTime()
    for p, e in pairs(etat) do
        local pts = e.pts
        if IsValid(p) and pts and #pts >= 2 then
            render.SetMaterial(MAT_JET)
            render.StartBeam(#pts)
            for i, pt in ipairs(pts) do
                local k = (i - 1) / (#pts - 1)
                -- léger tremblement du filet (plus marqué loin du départ), largeur qui s'affine puis s'élargit en gouttes
                local trem = Vector(math.sin(t * 23 + i * 0.9), math.cos(t * 19 + i * 1.3), 0) * (0.35 * k)
                local largeur = Lerp(k, 1.15, 0.8) + (k > 0.85 and (k - 0.85) * 2 or 0)
                render.AddBeam(pt + trem, largeur, k * 3 - t * 5.5, COULEUR)
            end
            render.EndBeam()
        end
    end
end)

---------------------------------------------------------------- victime : gouttes sur l'écran
local ecran = 0
net.Receive("LPPipi.Arrose", function()
    ecran = CurTime() + 4
    surface.PlaySound("lp_pipi/fin_gouttes.wav")
end)
hook.Add("HUDPaintBackground", "LPPipi.Ecran", function()
    if ecran <= CurTime() then return end
    local a = math.Clamp((ecran - CurTime()) / 4, 0, 1)
    surface.SetMaterial(MAT_ECRAN)
    surface.SetDrawColor(255, 255, 255, 255 * a)
    local w, h = ScrW(), ScrH()
    local glisse = (1 - a) * h * 0.08            -- les gouttes coulent lentement
    surface.DrawTexturedRectUV(0, glisse, w, h, 0, 0, w / 512, h / 512)
end)

---------------------------------------------------------------- jauge de l'arme
local polices = {}
local function police(n, taille)
    if not polices[n] then polices[n] = (LPHud and LPHud.Police) and LPHud.Police(n, 700, taille) or "DermaDefaultBold" end
    return polices[n]
end
hook.Add("LPHud_Echelle", "LPPipi", function() polices = {} end)
function P.DessinerHUD(w)
    local moi = LocalPlayer()
    local v = P.Vessie(moi) / cfg.Vessie.Max
    if moi:GetNW2Int("LPPipi", 0) == E.JET then
        v = math.max(0, moi:GetNW2Float("LPVessie", 0) - cfg.Vessie.Debit * (CurTime() - moi:GetNW2Float("LPVessieT", CurTime()))) / cfg.Vessie.Max
    end
    local W, H = 260, 54
    local x, y = (ScrW() - W) / 2, ScrH() - 170
    draw.RoundedBox(14, x, y, W, H, Color(11, 20, 40, 215))
    draw.SimpleText("Vessie", police("PipiT", 15), x + 16, y + 9, Color(155, 164, 185))
    draw.SimpleText(math.floor(v * 100 + 0.5) .. " %", police("PipiV", 15), x + W - 16, y + 9, color_white, TEXT_ALIGN_RIGHT)
    draw.RoundedBox(4, x + 16, y + 34, W - 32, 8, Color(34, 48, 77))
    draw.RoundedBox(4, x + 16, y + 34, math.max(8, (W - 32) * v), 8, Color(236, 205, 72))
    if moi:GetNW2Int("LPPipi", 0) == E.RIEN then
        draw.SimpleText(v * cfg.Vessie.Max < cfg.Minimum and "Plus envie : attends un peu" or "Clic gauche maintenu : faire pipi",
            "DermaDefault", ScrW() / 2, y - 16, Color(200, 205, 215), TEXT_ALIGN_CENTER)
    end
end


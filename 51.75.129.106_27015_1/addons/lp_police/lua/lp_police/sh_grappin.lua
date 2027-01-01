-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/sh_grappin.lua
--[[-------------------------------------------------------------------------
    lp_police : grappin du RAID (partagé) — v1.7.5, demande du 23/10

    Arme : « realistic_hook » de l'addon GModStore « Hat's Hook » (Haberdash Software, licence achetée).
    On ne modifie PAS ses fichiers (licence : pas de redistribution de version modifiée) : on traduit en français
    depuis ici, en surchargeant sa définition enregistrée (weapons.GetStored) une fois les armes chargées.
      - nom, catégorie, instructions, description ;
      - affichage à l'écran (longueur de corde, touches, grappins restants) refait au style Liberty Paris.
    Donné à la dotation du RAID (sh_config.lua → Dotation.Corps.raid) : arme de service.
    Réglages de l'addon (console serveur) : hatshook_hookplayers (1 = peut agripper un joueur),
    hatshook_speed, hatshook_ammo (-1 = illimité), hatshook_physics, hatshook_breakpower, hatshook_breakregen.
---------------------------------------------------------------------------]]
local CLASSE = "realistic_hook"

local function traduire()
    local sw = weapons.GetStored(CLASSE)
    if not sw or sw.LPTraduit then return end
    sw.LPTraduit = true
    sw.PrintName = "Grappin"
    sw.Category = "Liberty Paris"
    sw.Author = "Hat's Hook (Haberdash Software)"
    sw.Instructions = "Clic gauche : lancer le grappin"
    sw.Purpose = "Escalader une façade, atteindre un toit, attraper un objet à distance."
    if istable(sw.EquipMenuData) then
        sw.EquipMenuData.desc = "Un grappin.\n\nEscalader les murs ou attraper des objets à distance."
    end
    if not CLIENT then return end

    local H = LPHud
    local S = H and H.S or function(v) return v end
    local function touche(bind, defaut)
        local t = input.LookupBinding(bind)
        return t and string.upper(t) or defaut
    end
    local polices
    local function P()
        if not polices and H then
            polices = { t = H.Police("GrappinTexte", 600, 13), g = H.Police("GrappinGras", 800, 15) }
        end
        return polices
    end
    local C = H and H.Config and H.Config.Couleurs or {}
    local Marine, Bord = C.Marine or { 11, 20, 40 }, C.MarineBord or { 34, 48, 77 }
    local Ivoire, Or, Doux = C.Ivoire or { 243, 239, 227 }, C.Or or { 198, 163, 94 }, C.DouxMarine or { 138, 147, 168 }

    -- jauge (résistance du joueur agrippé, recharge) : 0-100
    local function jauge(cx, y, k, couleur)
        local w, h = S(150), S(6)
        H.Boite(cx - w / 2, y, w, h, h / 2, Marine, 220)
        H.Boite(cx - w / 2, y, math.max(h, w * math.Clamp(k, 0, 100) / 100), h, h / 2, couleur, 255)
    end

    function sw:DrawHUD()
        if not H then return self.BaseClass.DrawHUD(self) end
        local p = P()
        local cx, cy = ScrW() / 2, ScrH() / 2
        local hk = self:GetHook()
        if IsValid(hk) and hk:GetHasHit() then
            local cible = hk:GetTargetEnt()
            local lignes = {
                { touche("+attack", "CLIC GAUCHE"), "Remonter" },
                { touche("+attack2", "CLIC DROIT"), "Descendre" },
                { touche("+reload", "R"), "Lâcher la corde" },
            }
            if not (IsValid(cible) and cible:IsPlayer()) then lignes[#lignes + 1] = { touche("+use", "E"), "Sauter" } end
            local lh = H.Hauteur(p.t) + S(4)
            local w = S(220)
            local h = S(14) + H.Hauteur(p.g) + S(6) + #lignes * lh + S(10)
            local x, y = cx - w / 2, cy + S(40)
            H.BoiteBord(x, y, w, h, S(12), Marine, Bord, 225)
            H.Texte(string.format("Corde · %.1f m", (hk:GetDist() or 0) * 0.019), p.g, cx, y + S(10), Or, 255, 1)
            local yy = y + S(14) + H.Hauteur(p.g) + S(6)
            for _, l in ipairs(lignes) do
                local w1 = H.Largeur(l[1], p.t)
                H.Texte(l[1], p.t, x + S(16), yy, Ivoire, 255)
                H.Texte(l[2], p.t, x + S(16) + math.max(w1, S(70)) + S(8), yy, Doux, 255)
                yy = yy + lh
            end
            if IsValid(cible) and cible:IsPlayer() then jauge(cx, cy + S(24), hk:GetDurability() or 0, { 217, 71, 77 }) end
        elseif self:GetCooldown() > 0 then
            jauge(cx, cy + S(24), self:GetCooldown(), Or)
        end
        if self:Clip1() >= 0 then
            H.Texte("Grappins restants : " .. self:Clip1(), p.g, cx, ScrH() - S(120), Ivoire, 255, 1)
        end
        return self.BaseClass.DrawHUD(self)
    end
end

hook.Add("Initialize", "LPPolice.Grappin", traduire)
hook.Add("InitPostEntity", "LPPolice.Grappin", traduire)
hook.Add("OnReloaded", "LPPolice.Grappin", function()
    local sw = weapons.GetStored(CLASSE)
    if sw then sw.LPTraduit = nil end
    traduire()
end)
traduire()   -- rechargement à chaud de ce fichier


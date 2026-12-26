-- oink.industries
-- lua source: addons/arc9_lbdh/lua/arc9/client/cl_lbdh_alpha_perdu.lua
--[[
    LBDH - Armes noires (02/10, captures de joueurs : MP 34 noir, au menu des caisses et en jeu)

    L'allegement du 01/10 (pack ARC9 LBDH 3729834669) a converti 5 textures d'origine DoI de DXT5 en DXT1 :
    l'outil n'avait pas lu « "$blendtintbybasealpha" "1"  //do not touch this » (commentaire en fin de ligne).
    Leurs materiaux « MWB » teintent en noir ($color2 [0 0 0]) la ou l'alpha de la base vaut 1 : sans alpha,
    partout. Touches : MP 34 et son chargeur, G41 et son chargeur, chargeur du MKb 42.

    Tant que la texture du pack est en DXT1, on habille ces materiaux de leur Usure de campagne (finition de base
    des armes depuis le 02/10, memes UV) et on retire la teinte. Un pack republie avec l'alpha (DXT5) rend la main
    au materiau d'origine : rien a retirer ici le jour ou il l'est.
]]

if SERVER then return end

-- materiau d'origine, sa texture de base dans le pack (format lu), materiau de remplacement (Usure de campagne)
local REPARATIONS = {
    { "models/weapons/arc9_doi/mp34/mp_34o_tex_d", "models/weapons/arc9_doi/mp34/mp_34o_tex_d_rgb",
      "models/weapons/arc9_lbdh/skins/mp34/mp_34o_e3_mixte" },
    { "models/weapons/arc9_doi/mp34/mp_34o_ammo_tex_d", "models/weapons/arc9_doi/mp34/mp_34o_ammo_tex_d_rgb",
      "models/weapons/arc9_lbdh/skins/mp34/mp_34o_ammo_e3_chargeur" },
    { "models/weapons/arc9_doi/g41/gewehr_41_dynmodel_0_gewehr_41", "models/weapons/arc9_doi/g41/gewehr_41_tex_d_rgb",
      "models/weapons/arc9_lbdh/skins/g41/gewehr_41_e3_mixte" },
    { "models/weapons/arc9_doi/g41/gewehr_41_ammo", "models/weapons/arc9_doi/g41/gewehr_41_ammo_tex_d_rgb",
      "models/weapons/arc9_lbdh/skins/g41/gewehr_41_ammo_e3_chargeur" },
    { "models/weapons/arc9_doi/mkb42w/mkb_42_w_ammo", "models/weapons/arc9_doi/mkb42w/mkb_42_w_ammo_rgb",
      "models/weapons/arc9_lbdh/skins/mkb42w/mkb_42_w_ammo_e3_chargeur" },
}

-- Format de la texture montee (en-tete VTF : format sur 4 octets a l'octet 52). 13 = DXT1, 20 = DXT1 alpha 1 bit.
local function FormatVTF(tex)
    local f = file.Open("materials/" .. tex .. ".vtf", "rb", "GAME")
    if not f then return nil end
    f:Seek(52)
    local fmt = f:ReadLong()
    f:Close()
    return fmt
end

local TEXTURES = { "$basetexture", "$bumpmap", "$phongexponenttexture" }
local NOMBRES = { "$phongboost", "$phongalbedoboost" }

local repares = {}
local function Reparer()
    for _, r in ipairs(REPARATIONS) do
        local orig, base, rempl = r[1], r[2], r[3]
        local fmt = not repares[orig] and FormatVTF(base)
        if fmt == 13 or fmt == 20 then
            local m, src = Material(orig), Material(rempl)
            if not m:IsError() and not src:IsError() then
                for _, p in ipairs(TEXTURES) do
                    local t = src:GetTexture(p)
                    if t and not t:IsError() then m:SetTexture(p, t) end
                end
                for _, p in ipairs(NOMBRES) do
                    local v = src:GetFloat(p)
                    if v then m:SetFloat(p, v) end
                end
                -- plus de teinte noire : l'alpha perdu vaut 1 partout
                m:SetVector("$color2", Vector(1, 1, 1))
                m:SetInt("$blendtintbybasealpha", 0)
                m:Recompute()
                repares[orig] = true
            end
        end
    end
end
LBDH_ArmesNoires = { Reparer = Reparer, Repares = repares, Liste = REPARATIONS }

Reparer()
hook.Add("InitPostEntity", "LBDH_ArmesNoires", Reparer)


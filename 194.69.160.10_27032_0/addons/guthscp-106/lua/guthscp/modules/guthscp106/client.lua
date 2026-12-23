-- oink.industries
-- lua source: addons/guthscp-106/lua/guthscp/modules/guthscp106/client.lua
local guthscp = _G.guthscp
local guthscp106 = guthscp.modules.guthscp106
local config = guthscp.configs.guthscp106

local wallCorrosions = {}
local wallCorrosionMaterial = CreateMaterial("LD106.WallCorrosion", "UnlitGeneric", {
    ["$basetexture"] = "guthscp/106/decal_corrosion", ["$translucent"] = "1",
    ["$vertexalpha"] = "1", ["$vertexcolor"] = "1", ["$nocull"] = "0",
})
local wallCracksMaterial = CreateMaterial("LD106.WallCracks", "UnlitGeneric", {
    ["$basetexture"] = "guthscp/106/decal_cracks", ["$translucent"] = "1",
    ["$vertexalpha"] = "1", ["$vertexcolor"] = "1", ["$nocull"] = "0",
})
local wallCorrosionColour = Color(255, 255, 255)

-- Recoit uniquement les surfaces choisies par le serveur ; 32 marques maximum (aucun parametre/retour).
net.Receive("LD106.WallCorrosion", function()
    local pos, normal, ent = net.ReadVector(), net.ReadNormal(), net.ReadEntity()
    local lifetime, growthTime = math.Clamp(net.ReadFloat(), 1, 28), math.Clamp(net.ReadFloat(), 0.1, 8)
    local scale = math.Clamp(net.ReadFloat(), 0.1, 2)
    if IsValid(ent) and ent:IsPlayer() then return end
    if normal:LengthSqr() < 0.5 then return end
    local mark = {pos = pos, normal = normal, started = CurTime(), expires = CurTime() + lifetime,
        growthTime = growthTime, scale = scale, angle = normal.z >= 0.5 and math.Rand(0, 360) or math.Rand(-8, 8)}
    if IsValid(ent) and not ent:IsWorld() then
        mark.entity = ent
        mark.localPos = ent:WorldToLocal(pos)
        mark.localNormal = ent:WorldToLocal(pos + normal) - mark.localPos
    end
    while #wallCorrosions >= 32 do table.remove(wallCorrosions, 1) end
    wallCorrosions[#wallCorrosions + 1] = mark
    -- Quelques particules courtes, creees une seule fois et jamais par frame.
    local viewer = LocalPlayer()
    if not IsValid(viewer) or viewer:GetPos():DistToSqr(pos) > 2048 * 2048 then return end
    local emitter = ParticleEmitter(pos)
    if not emitter then return end
    for _ = 1, 8 do
        local particle = emitter:Add("particle/particle_smokegrenade", pos + normal * 3 + VectorRand() * 10)
        if not particle then continue end
        particle:SetVelocity(normal * math.Rand(3, 10) + Vector(0, 0, math.Rand(6, 16)))
        particle:SetDieTime(math.Rand(1.2, 2.4))
        particle:SetStartAlpha(55)
        particle:SetEndAlpha(0)
        particle:SetStartSize(4)
        particle:SetEndSize(math.Rand(12, 22))
        particle:SetColor(18, 15, 12)
        particle:SetRoll(math.Rand(0, 360))
        particle:SetAirResistance(35)
        particle:SetCollide(false)
    end
    emitter:Finish()
end)

-- Dessine une corrosion progressive sur le mur, avec profondeur et disparition bornee (boolean, boolean, boolean -> nil).
hook.Add("PostDrawTranslucentRenderables", "LD106.WallCorrosion", function(depth, skybox, skybox3D)
    if depth or skybox or skybox3D then return end
    local now, eye = CurTime(), EyePos()
    for i = #wallCorrosions, 1, -1 do
        local mark = wallCorrosions[i]
        if now >= mark.expires or (mark.entity ~= nil and not IsValid(mark.entity))
            or (IsValid(mark.entity) and mark.entity:IsPlayer()) then
            table.remove(wallCorrosions, i)
            continue
        end
        local pos, normal = mark.pos, mark.normal
        if IsValid(mark.entity) then
            pos = mark.entity:LocalToWorld(mark.localPos)
            normal = mark.entity:LocalToWorld(mark.localPos + mark.localNormal) - pos
        end
        if eye:DistToSqr(pos) > 8192 * 8192 then continue end
        local growth = math.Clamp((now - mark.started) / mark.growthTime, 0, 1)
        growth = growth * growth * (3 - 2 * growth)
        growth = growth * mark.scale
        local fade = math.Clamp((mark.expires - now) / 4, 0, 1)
        wallCorrosionColour.a = math.floor(220 * fade)
        render.SetMaterial(wallCracksMaterial)
        render.DrawQuadEasy(pos + normal * 0.6, normal, 112 * growth, 152 * growth, wallCorrosionColour, mark.angle)
        wallCorrosionColour.a = math.floor(245 * fade)
        render.SetMaterial(wallCorrosionMaterial)
        render.DrawQuadEasy(pos + normal * 0.8, normal, 88 * growth, 128 * growth, wallCorrosionColour, mark.angle)
    end
end)

local preyHaloColour = Color(194, 59, 59)
local preyHaloTargets, nextHaloUpdate = {}, 0
-- Les convars repliquees doivent aussi exister dans le realm client pour recevoir la valeur serveur.
local haloEnabled = CreateConVar("ld_scp106_halo_enabled", "1", {FCVAR_ARCHIVE, FCVAR_REPLICATED}, "Enable SCP-106 player silhouettes", 0, 1)
local haloRange = CreateConVar("ld_scp106_halo_range", "16384", {FCVAR_ARCHIVE, FCVAR_REPLICATED}, "SCP-106 silhouette range", 128, 65536)

-- Affiche les joueurs proches a travers les murs ; liste mise en cache a 4 Hz (aucun parametre/retour).
hook.Add("PreDrawHalos", "LD106.PreyHalos", function()
    local ply = LocalPlayer()
    if not haloEnabled:GetBool() or not IsValid(ply) or not ply:Alive() or not guthscp106.is_scp_106(ply) then
        preyHaloTargets, nextHaloUpdate = {}, 0
        return
    end
    if ply:GetViewEntity() ~= ply or guthscp106.is_in_pocket_dimension(ply) or guthscp106.is_containing(ply)
        or guthscp106.is_in_containment_cell(ply) or ply:GetNWBool("LD106WallPhase", false) then return end
    local rangeSqr = haloRange:GetFloat() ^ 2
    if CurTime() >= nextHaloUpdate then
        nextHaloUpdate = CurTime() + 0.25
        local candidates = {}
        for _, target in ipairs(player.GetAll()) do
            if target == ply or not target:Alive() or target:IsDormant() or target:GetNoDraw() or target:GetColor().a == 0
                or target:GetMoveType() == MOVETYPE_OBSERVER then continue end
            local distance = ply:GetPos():DistToSqr(target:GetPos())
            if distance <= rangeSqr then candidates[#candidates + 1] = {player = target, distance = distance} end
        end
        table.sort(candidates, function(a, b) return a.distance < b.distance end)
        preyHaloTargets = {}
        for i = 1, math.min(32, #candidates) do preyHaloTargets[i] = candidates[i].player end
    end
    -- Revalide le cache avant le rendu si une cible vient de mourir/disparaitre.
    for i = #preyHaloTargets, 1, -1 do
        local target = preyHaloTargets[i]
        if not IsValid(target) or not target:Alive() or target:IsDormant() or target:GetNoDraw() or target:GetColor().a == 0
            or target:GetMoveType() == MOVETYPE_OBSERVER or target:GetPos():DistToSqr(ply:GetPos()) > rangeSqr then table.remove(preyHaloTargets, i) end
    end
    if #preyHaloTargets > 0 then halo.Add(preyHaloTargets, preyHaloColour, 2, 2, 1, true, true) end
end)

local wall_colour = {
    ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1,
    ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
}

-- Masque l'interieur des murs pendant le passage, puis rend progressivement la vue (aucun parametre/retour).
hook.Add("RenderScreenspaceEffects", "LD106.WallPassage", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:GetNWBool("LD106WallPhase", false) then return end
    local duration = math.max(0.1, ply:GetNWFloat("LD106WallDuration", 3))
    local elapsed = CurTime() - ply:GetNWFloat("LD106WallStart", CurTime())
    local exitDuration = math.max(0.1, ply:GetNWFloat("LD106WallExitDuration", 5))
    local progress = elapsed < duration and elapsed / duration or (1 + (elapsed - duration) / exitDuration)
    local cover = math.max(0.03, ply:GetNWFloat("LD106WallCover", 0.85))
    local reveal = ply:GetNWFloat("LD106WallReveal", 0.2)
    local darkness = progress < 1 and math.Clamp(progress / cover, 0, 1)
        or (1 - math.Clamp((progress - 1 - reveal) / math.max(0.1, 1 - reveal), 0, 1))
    wall_colour["$pp_colour_brightness"] = -darkness
    wall_colour["$pp_colour_contrast"] = 1 - darkness
    wall_colour["$pp_colour_colour"] = 1 - darkness * 0.7
    DrawColorModify(wall_colour)
end)

guthscp106.custom_menu = guthscp106.custom_menu or nil

local menu_input_convar = CreateClientConVar( 
	"guthscp_106_menu_input", "auto", true, false, 
	"As SCP-106, configure how the ability and sinkhole menus work:\n" ..
	"- Set to 'hold' to turn the input key (i.e. Reload or Use) as a hold key. This will interact with the buttons and close the menu upon release of the key. " ..
	"However this can have strange behaviors in singleplayer.\n" ..
	"- Set to 'toggle' to turn the input key as only a way to open the menu. You will have to interact with the buttons and close the menu by clicking with the mouse.\n" ..
	"- Set to 'auto' (by default) to use the option 'hold', except when playing in singleplayer where the option 'toggle' will be used instead."
)

local dimensionIcon = Material("ld_content/icons/scp-foundation.png", "smooth")

-- Ouvre les capacites dans une fenetre LDUI ; accepte aussi les anciens menus de portails.
-- string, table, number -> nil.
function guthscp106.open_custom_menu(title, options, hold_key)
    local LDUI = _G.LDUI
    if not LDUI or IsValid(guthscp106.custom_menu) or #options == 0 then return end
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end
    local weapon = ply:GetActiveWeapon()
    local S, C = LDUI.S, LDUI.C
    local inputMode = menu_input_convar:GetString()
    local holdMode = inputMode == "hold" or (inputMode == "auto" and not game.SinglePlayer())
    local binding = input.LookupBinding(hold_key == IN_RELOAD and "+reload" or "+use")
    local keyCode = binding and input.GetKeyCode(binding) or nil
    local keyName = string.upper(binding or (hold_key == IN_RELOAD and "R" or "E"))
    local opened, buttons = CurTime(), {}
    local frame = LDUI.Frame({
        title = title == "Sinkhole" and "Passage de corrosion" or title,
        overline = "SCP-106 // CAPACITÉS ANORMALES",
        accent = C.scpBright, bevel = true, draggable = false, menuIdle = false,
        wFrac = 0.55, hFrac = 0.4, minW = 840, maxW = 1040, minH = 400, maxH = 460,
        footerH = 44, noOpenAnim = true,
        onRemove = function(self)
            if guthscp106.custom_menu == self then guthscp106.custom_menu = nil end
        end,
    })
    guthscp106.custom_menu = frame
    frame:SetAlpha(0)
    frame:AlphaTo(255, 0.12, 0)
    local content = frame._content
    content.Paint = function(_, w, h) LDUI.PaintScpBg(w, h, {intensity = 0.3, chrome = false}) end

    local status = vgui.Create("DPanel", content)
    status:Dock(TOP)
    status:SetTall(S(36))
    status:DockMargin(0, 0, 0, S(12))
    status.Paint = function(_, w, h)
        local contained = guthscp106.is_containing(ply) or (config.auto_disable_abilities and guthscp106.is_in_containment_cell(ply))
        local state = contained and "CONFINEMENT" or (guthscp106.is_in_pocket_dimension(ply) and "DANS LA DIMENSION" or "DANS LA FONDATION")
        draw.SimpleText("DÉPLACEMENT DIMENSIONNEL", "LD.Caption", 0, h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(state, "LD.Caption", w, h * 0.5, contained and C.red or C.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    local row = vgui.Create("DPanel", content)
    row:Dock(FILL)
    row.Paint = function() end

    -- Actualise l'etat sans lancer d'action ou de message reseau (Panel, table -> nil).
    local function refresh(button, option)
        local info
        if option.describe then
            info = option.describe()
        else
            -- Compatibilite avec le menu E des portails existants.
            if option.init then option.init(button) end
            info = {label = button:GetText(), action = "Ouvrir le passage", enabled = button:IsEnabled(),
                state = button:IsEnabled() and "Passage disponible" or "Passage indisponible",
                description = "Choisissez votre destination."}
            button:SetText("")
        end
        button._info = info
        button:SetEnabled(info.enabled ~= false and not frame._submitted)
        button:SetTooltip((info.label or "Capacité") .. " — " .. (info.action or "Sélectionner"))
    end

    -- Verrouille avant envoi ; un clic et un relachement simultanes ne lancent qu'une action.
    -- Panel, table -> nil.
    local function submit(button, option)
        if frame._submitted or frame._closing then return end
        refresh(button, option)
        if not button:IsEnabled() then return end
        frame._submitted = true
        for _, other in ipairs(buttons) do other:SetEnabled(false) end
        frame:Close()
        option.action()
    end

    for index, option in ipairs(options) do
        local button = LDUI.Button(row, "", option.primary and "primary" or "secondary", function(self) submit(self, option) end)
        button._option = option
        refresh(button, option)
        button.Paint = function(self, w, h)
            local info = self._info
            local enabled, hovered = self:IsEnabled(), self:IsHovered()
            local accent = enabled and (option.primary and C.red or C.gold) or C.dim
            LDUI.PaintBevel(0, 0, w, h, S(6), option.primary and C.scpBg or C.card, hovered and enabled and accent or C.border)
            surface.SetDrawColor(enabled and accent or C.border)
            surface.DrawRect(S(14), S(36), S(24), S(2))
            draw.SimpleText(option.overline or "PASSAGE DE CORROSION", "LD.Overline", S(14), S(14), C.muted)
            if option.symbol then
                draw.SimpleText(option.symbol, "LD.Display", S(14), S(48), accent)
            elseif option.primary and not dimensionIcon:IsError() then
                surface.SetMaterial(dimensionIcon)
                surface.SetDrawColor(accent)
                surface.DrawTexturedRect(S(14), S(48), S(36), S(36))
            end
            draw.SimpleText(info.label or "Capacité", "LD.Subhead", S(14), S(100), enabled and C.text or C.muted)
            draw.SimpleText(info.state or "", "LD.Small", S(14), S(126), accent)
            surface.SetDrawColor(C.border)
            surface.DrawRect(S(14), S(152), w - S(28), 1)
            draw.DrawText(info.description or "", "LD.Body", S(14), S(166), C.muted, TEXT_ALIGN_LEFT)
            draw.SimpleText(enabled and (info.action or "Sélectionner") or "Indisponible", "LD.Small", S(14), h - S(22), enabled and C.text or C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        buttons[index] = button
    end
    -- Distribue les trois cartes sans largeur fixe, y compris en 720p (Panel, number, number -> nil).
    row.PerformLayout = function(_, w, h)
        local gap = S(12)
        local width = math.floor((w - gap * (#buttons - 1)) / #buttons)
        for index, button in ipairs(buttons) do
            button:SetPos((index - 1) * (width + gap), 0)
            button:SetSize(index == #buttons and w - (index - 1) * (width + gap) or width, h)
        end
    end
    if IsValid(frame._footer) then
        frame._footer.Paint = function(_, w, h)
            surface.SetDrawColor(C.border)
            surface.DrawRect(0, 0, w, 1)
            local hint = holdMode and ("Survolez une carte, puis relâchez " .. keyName .. " pour confirmer.") or "Cliquez sur une carte pour utiliser la capacité."
            draw.SimpleText(hint, "LD.Small", S(16), h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("ÉCHAP · FERMER", "LD.Caption", w - S(16), h * 0.5, C.dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end
    local nextRefresh = 0
    frame.Think = function(self)
        if self._closing or self._submitted then return end
        if not IsValid(ply) or not ply:Alive() or not guthscp106.is_scp_106(ply) or ply:GetActiveWeapon() ~= weapon or guthscp106.is_sinking(ply) then
            self:Close()
            return
        end
        if CurTime() >= nextRefresh then
            nextRefresh = CurTime() + 0.1
            for _, button in ipairs(buttons) do refresh(button, button._option) end
        end
        local held
        if keyCode and keyCode ~= KEY_NONE then
            held = input.IsButtonDown(keyCode)
        else
            held = ply:KeyDown(hold_key)
        end
        if holdMode and not held then
            -- Une ouverture tres breve ne valide pas automatiquement la carte sous le curseur.
            if CurTime() - opened >= 0.2 then
                for _, button in ipairs(buttons) do
                    if button:IsHovered() and button:IsEnabled() then submit(button, button._option) break end
                end
            end
            if not self._closing then self:Close() end
        end
    end
end

hook.Add( "HUDPaint", "guthscp106:sinkholes", function()
	if not config.sinkhole_hud_enabled then return end
	if not guthscp106.is_scp_106() then return end

	local ply = LocalPlayer()
	local eye_pos = ply:EyePos()
	local aim = ply:GetAimVector()

	local font = config.sinkhole_hud_font
	surface.SetFont( font )
	local _, font_height = surface.GetTextSize( "A" )

	for slot_id, slot in pairs( guthscp106.SINKHOLE_SLOTS ) do
		local sinkhole = guthscp106.get_sinkhole( ply, slot )
		if not IsValid( sinkhole ) then continue end

		--  convert position to screen
		local pos = sinkhole:GetPos()
		local screen_pos = pos:ToScreen()
		if not screen_pos.visible then continue end

		--  get direction and distance from eye 
		local dir = pos - eye_pos
		local dir_length = dir:Length()
		local normalized_dir = dir / dir_length

		local alpha = config.sinkhole_hud_alpha

		--  dot product aim & direction and compute alpha out of it
		if config.sinkhole_hud_dynamic_alpha_enabled then
			local min_value = config.sinkhole_hud_minimum_dot
			local dot = math.abs( math.max( min_value, normalized_dir:Dot( aim ) ) )
			alpha = math.Remap( dot, min_value, 1.0, config.sinkhole_hud_minimum_alpha, config.sinkhole_hud_alpha )
		end

		--  get drawing colors
		local text_color = ColorAlpha( config.sinkhole_hud_text_color, alpha )
		local outline_color = ColorAlpha( config.sinkhole_hud_outline_text_color, alpha )
		local text_line = 0

		--  draw name
		draw.SimpleTextOutlined(
			guthscp.helpers.format_message(
				config.translation_hud_sinkhole,
				{
					sinkhole = slot_id,
				}
			),
			font,
			screen_pos.x, screen_pos.y,
			text_color,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER,
			1.0,
			outline_color
		)
		text_line = text_line + 1

		--  draw distance in meters
		local meters = dir_length / 52.5
		if config.sinkhole_hud_show_distance and meters > 5 then
			local text = ( "%dm" ):format( meters )
			draw.SimpleTextOutlined( text, font, screen_pos.x, screen_pos.y + text_line * font_height, text_color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1.0, outline_color )
			text_line = text_line + 1
		end

		--  draw preys counter
		local preys_count = sinkhole:GetNearbyPreysCount()
		if preys_count > 0 then
			text_color = guthscp.helpers.lerp_color( math.abs( math.sin( CurTime() * 3.0 ) ), config.sinkhole_hud_prey1_text_color, config.sinkhole_hud_prey2_text_color )
			outline_color = config.sinkhole_hud_outline_text_color

			local text = guthscp.helpers.format_message(
				config.translation_hud_preys,
				{
					count = preys_count,
				}
			)
			draw.SimpleTextOutlined( text, font, screen_pos.x, screen_pos.y + ( text_line + 0.5 ) * font_height, text_color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1.0, outline_color )
			text_line = text_line + 1
		end
	end
end )


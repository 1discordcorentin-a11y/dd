-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_981703e6fe4b.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/opti_wks_television/lua/","mp_menu/icons.lua",[=[
local spritesheet = spritesheet

--[[--------------------------------------------
	Icons spritesheet
----------------------------------------------]]

local mpSpritesheetMat = Material( "mediaplayer/ui/spritesheet2015-10-7.png" )
local blockSize = 24

local function mpIcon( name, i, j, w, h )
	return {
		name = name,
		mat = mpSpritesheetMat,
		w = w,
		h = h,
		xoffset = i * blockSize,
		yoffset = j * blockSize
	}
end

spritesheet.Register {
	mpIcon( "mp-thumbs-up",			0, 0, 18, 21 ),
	mpIcon( "mp-thumbs-down",		1, 0, 18, 21 ),
	mpIcon( "mp-delete",			2, 0, 15, 20 ),
	mpIcon( "mp-favorite",			3, 0, 21, 21 ),
	mpIcon( "mp-favorite-outline", 	4, 0, 21, 21 ),
	mpIcon( "mp-volume-mute", 		0, 1, 18, 17 ),
	mpIcon( "mp-volume", 			1, 1, 18, 17 ),
	mpIcon( "mp-back", 				2, 1, 16, 17 ),
	mpIcon( "mp-forward", 			3, 1, 16, 17 ),
	mpIcon( "mp-home", 				4, 1, 19, 17 ),
	mpIcon( "mp-close", 			0, 2, 16, 16 ),
	mpIcon( "mp-skip", 				1, 2, 16, 16 ),
	mpIcon( "mp-refresh", 			2, 2, 16, 15 ),
	mpIcon( "mp-plus", 				3, 2, 14, 14 ),
	mpIcon( "mp-repeat", 			4, 2, 18, 18 ),
	mpIcon( "mp-shuffle", 			0, 3, 16, 16 ),
	mpIcon( "mp-replay", 			1, 3, 13, 16 ),
	mpIcon( "mp-lock", 			    2, 3, 12, 16 ),
	mpIcon( "mp-lock-open", 		3, 3, 12, 16 ),

	mpIcon( "mp-play", 				3, 4, 19, 25 ),
	mpIcon( "mp-pause",				4, 4, 22, 24 ),
}


--[[--------------------------------------------
	DIcon
----------------------------------------------]]

local DICON = {}

AccessorFunc( DICON, "m_strIcon", 				"Icon" )
AccessorFunc( DICON, "m_Color", 				"IconColor" )
AccessorFunc( DICON, "m_bKeepAspect", 			"KeepAspect" )

function DICON:Init()

	self:SetIconColor( color_white )
	self:SetMouseInputEnabled( false )
	self:SetKeyboardInputEnabled( false )

	self:SetKeepAspect( false )

	self.IconWidth = 10
	self.IconHeight = 10

end

function DICON:SetIcon( icon )

	self.m_strIcon = icon

	self.IconWidth, self.IconHeight = spritesheet.GetIconSize( icon )

end

function DICON:SizeToContents( strImage )

	self:SetSize( self.IconWidth, self.IconHeight )

end

function DICON:Paint( w, h )
	self:PaintAt( 0, 0, w, h )
end

function DICON:PaintAt( x, y, dw, dh )

	if not self.m_strIcon then return end

	if ( self.m_bKeepAspect ) then

		local w = self.IconWidth
		local h = self.IconHeight

		-- Image is bigger than panel, shrink to suitable size
		if ( w > dw and h > dh ) then

			if ( w > dw ) then

				local diff = dw / w
				w = w * diff
				h = h * diff

			end

			if ( h > dh ) then

				local diff = dh / h
				w = w * diff
				h = h * diff

			end

		end

		if ( w < dw ) then

			local diff = dw / w
			w = w * diff
			h = h * diff

		end

		if ( h < dh ) then

			local diff = dh / h
			w = w * diff
			h = h * diff

		end

		local OffX = ceil((dw - w) * 0.5)
		local OffY = ceil((dh - h) * 0.5)

		spritesheet.DrawIcon( self.m_strIcon, OffX+y, OffY+y, w, h, self.m_Color )
		return true

	end

	spritesheet.DrawIcon( self.m_strIcon, x, y, dw, dh, self.m_Color )
	return true

end

derma.DefineControl( "DIcon", "", DICON, "DPanel" )


--[[--------------------------------------------
	DIconButton
----------------------------------------------]]

local DICONBTN = {}

AccessorFunc( DICONBTN, "m_strIcon", "Icon" )
AccessorFunc( DICONBTN, "m_bStretchToFit", 			"StretchToFit" )

function DICONBTN:Init()

	self:SetDrawBackground( false )
	self:SetDrawBorder( false )
	self:SetStretchToFit( false )

	self:SetCursor( "hand" )
	self.m_Icon = vgui.Create( "DIcon", self )

	self:SetText( "" )

	self:SetColor( Color( 255, 255, 255, 255 ) )

end

function DICONBTN:SetIconVisible( bBool )

	self.m_Icon:SetVisible( bBool )

end

function DICONBTN:SetIcon( strIcon )

	self.m_Icon:SetIcon( strIcon )

end

function DICONBTN:SetColor( col )

	self.m_Icon:SetIconColor( col )

end

function DICONBTN:GetIcon()

	return self.m_Icon:GetIcon()

end

function DICONBTN:SetKeepAspect( bKeep )

	self.m_Icon:SetKeepAspect( bKeep )

end

function DICONBTN:SizeToContents( )

	self.m_Icon:SizeToContents()
	self:SetSize( self.m_Icon:GetWide(), self.m_Icon:GetTall() )

end

function DICONBTN:PerformLayout()

	if ( self.m_bStretchToFit ) then

		self.m_Icon:SetPos( 0, 0 )
		self.m_Icon:SetSize( self:GetSize() )

	else

		self.m_Icon:SizeToContents()
		self.m_Icon:Center()

	end

end

derma.DefineControl( "DIconButton", "", DICONBTN, "DButton" )


--[[--------------------------------------------
	DIconButton
----------------------------------------------]]

local DICONLBLBTN = {}

AccessorFunc( DICONLBLBTN, "m_LabelSpacing", "LabelSpacing" )
AccessorFunc( DICONLBLBTN, "m_Padding", "Padding" )

function DICONLBLBTN:Init()

	self.BaseClass.Init( self )

	self.BtnLbl = vgui.Create( "DLabel", self )
	self.BtnLbl:SetText( "" )

	self:SetLabelSpacing( 4 )
	self:SetPadding( 4 )

end

function DICONLBLBTN:PerformLayout()

	self.m_Icon:SizeToContents()
	self.m_Icon:AlignLeft( self.m_Padding )

	self.BtnLbl:SizeToContents()
	self.BtnLbl:MoveRightOf( self.m_Icon, self.m_LabelSpacing )

	local w = self.BtnLbl:GetPos() + self.BtnLbl:GetWide() + self.m_Padding
	local h = math.max( self.m_Icon:GetTall(), self.BtnLbl:GetTall() )
	self:SetWide( w, h )

	self.m_Icon:CenterVertical()
	self.BtnLbl:CenterVertical()

end

derma.DefineControl( "DIconLabeledButton", "", DICONLBLBTN, "DIconButton" )
]=])
A("addons/opti_wks_television/lua/","mp_menu/playback.lua",[=[
--[[----------------------------------------------------------------------------
	MediaPlayer - Deck de lecture (haut de l'écran, centré)

	Affiche la vidéo en cours : lecture/pause, titre, "Ajoutée par",
	barre de progression avec temps, skip (staff) et volume.
------------------------------------------------------------------------------]]

local ceil = math.ceil
local clamp = math.Clamp

local FormatSeconds = MediaPlayerUtils.FormatSeconds

local PANEL = {}

PANEL.Height = 116
PANEL.Padding = 16
PANEL.SeekMargin = 70   -- réserve latérale pour les libellés de temps
PANEL.VolumeWidth = 150

function PANEL:Init()

	self:SetName( "MediaPlayerDeck" )

	self._privileged = hook.Run( MP.EVENTS.UI.PRIVILEGED_PLAYER ) or false

	self.PlayPauseBtn = vgui.Create( "MP.PlayPauseButton", self )

	self.BtnList = vgui.Create( "DHorizontalList", self )
	self.BtnList:SetSpacing( 6 )

	-- Point d'extension : permet d'ajouter des boutons au deck
	hook.Run( MP.EVENTS.UI.SETUP_PLAYBACK_PANEL, self )

	if self._privileged then
		self.SkipBtn = vgui.Create( "MP.SkipButton" )
		self:AddButton( self.SkipBtn )
	end

	self.Volume = vgui.Create( "MP.VolumeControl", self )

	self.Seekbar = vgui.Create( "MP.Seekbar", self )
	self.Seekbar:Hide()

	hook.Add( MP.EVENTS.UI.MEDIA_PLAYER_CHANGED, self, self.OnMediaPlayerChanged )

end

function PANEL:AddButton( panel )
	self.BtnList:AddItem( panel )
end

function PANEL:OnMediaPlayerChanged( mp )

	self.MediaPlayerId = mp:GetId()

	self:OnMediaChanged( mp:GetMedia() )
	self:OnPlayerStateChanged( mp:GetPlayerState() )

	if not self.MediaChangedHandle then
		self.MediaChangedHandle = function( ... )
			if ValidPanel( self ) then
				self:OnMediaChanged( ... )
			end
		end
		mp:on( MP.EVENTS.MEDIA_CHANGED, self.MediaChangedHandle )
	end

	if not self.PlayerStateChangeHandle then
		self.PlayerStateChangeHandle = function( ... )
			if ValidPanel( self ) then
				self:OnPlayerStateChanged( ... )
			end
		end
		mp:on( MP.EVENTS.PLAYER_STATE_CHANGED, self.PlayerStateChangeHandle )
	end

end

function PANEL:OnMediaChanged( media )

	self._Media = media

	if media then
		self._title = media:Title() or ""
		self._ownerName = media:OwnerName() or "Inconnu"
		self._timed = media:IsTimed()

		local sid = media:OwnerSteamID() or ""
		self:SetTooltip( self._title .. "  —  ajoutée par " .. self._ownerName ..
			( sid ~= "" and ( " (" .. sid .. ")" ) or "" ) )

		self.BtnList:Show()
	else
		self._title = nil
		self._timed = false
		self:SetTooltip( nil )

		self.BtnList:Hide()
	end

	if media and self._timed then
		self.Seekbar:SetMedia( media )
		self.Seekbar:Show()
	else
		self.Seekbar:SetMedia( nil )
		self.Seekbar:Hide()
	end

	-- propage le média à tous les boutons
	for _, btn in pairs( self.BtnList:GetItems() ) do
		if ValidPanel( btn ) and isfunction( btn.SetMedia ) then
			btn:SetMedia( media )
		end
	end

	self.PlayPauseBtn:SetMedia( media )

	self:InvalidateLayout()

end

function PANEL:OnPlayerStateChanged( playerState )

	self.PlayPauseBtn:SetPlayerState( playerState )

end

function PANEL:Paint( w, h )

	MP.Theme.DrawPanelBg( w, h )

	local pad = self.Padding
	local textX = pad + 48 + 14
	local media = self._Media

	if not media then
		draw.SimpleText( "Aucune vidéo en cours", "MP.UI.Title", textX, 28,
			MP.Theme.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		draw.SimpleText( "Ajoute une vidéo depuis le panneau de droite", "MP.UI.Small", textX, 50,
			MP.Theme.Faint, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		return
	end

	local maxw = self._titleMaxW or ( w - textX - pad )

	-- Titre
	draw.SimpleText( MP.Theme.Elide( self._title, "MP.UI.Title", maxw ),
		"MP.UI.Title", textX, 27, MP.Theme.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

	-- Ajoutée par
	surface.SetFont( "MP.UI.Small" )
	local prefix = "Ajoutée par "
	local pw = surface.GetTextSize( prefix )

	draw.SimpleText( prefix, "MP.UI.Small", textX, 49,
		MP.Theme.Faint, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	draw.SimpleText( MP.Theme.Elide( self._ownerName, "MP.UI.Small", maxw - pw ),
		"MP.UI.Small", textX + pw, 49, MP.Theme.SubText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

	-- Séparateur entre les boutons d'action et le volume
	if #self.BtnList:GetItems() > 0 then
		surface.SetDrawColor( MP.Theme.Divider )
		surface.DrawRect( w - pad - self.VolumeWidth - 14, 26, 1, 24 )
	end

	-- Rangée du bas : temps + seekbar, ou badge direct
	local rowY = h - 26

	if self._timed then
		local duration = media:Duration() or 0
		local curTime

		if self.Seekbar._privileged and self.Seekbar:IsEditing() then
			curTime = ( self.Seekbar.m_fSlideX or 0 ) * duration
		else
			curTime = media:CurrentTime()
		end

		curTime = clamp( curTime or 0, 0, duration )

		draw.SimpleText( FormatSeconds( curTime ), "MP.UI.Time", self.SeekMargin - 10, rowY,
			MP.Theme.SubText, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
		draw.SimpleText( FormatSeconds( duration ), "MP.UI.Time", w - self.SeekMargin + 10, rowY,
			MP.Theme.SubText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	else
		-- média non minuté (stream, page web…)
		draw.RoundedBox( 3, pad, rowY - 3, 6, 6, MP.Theme.Danger )
		draw.SimpleText( "EN DIRECT", "MP.UI.Label", pad + 12, rowY,
			MP.Theme.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end

end

function PANEL:PerformLayout()

	local w, h = self:GetSize()
	local pad = self.Padding

	self:SetTall( self.Height )

	self.PlayPauseBtn:SetPos( pad, 14 )

	-- Volume à droite (rangée du haut)
	self.Volume:SetSize( self.VolumeWidth, 28 )
	self.Volume:SetPos( w - pad - self.VolumeWidth, 24 )

	-- Boutons d'action à gauche du volume
	self.BtnList:InvalidateLayout( true )
	local bx = w - pad - self.VolumeWidth - 28 - self.BtnList:GetWide()
	self.BtnList:SetPos( bx, 38 - ceil( self.BtnList:GetTall() / 2 ) )

	-- Largeur max du titre
	local textX = pad + 48 + 14
	local rightLimit

	if self.BtnList:IsVisible() and #self.BtnList:GetItems() > 0 then
		rightLimit = bx
	else
		rightLimit = w - pad - self.VolumeWidth - 14
	end

	self._titleMaxW = rightLimit - textX - 8

	-- Seekbar (rangée du bas)
	self.Seekbar:SetSize( w - self.SeekMargin * 2, 18 )
	self.Seekbar:SetPos( self.SeekMargin, h - 35 )

end

function PANEL:OnRemove()

	hook.Remove( MP.EVENTS.UI.MEDIA_PLAYER_CHANGED, self )

	local mp = MediaPlayer.GetById( self.MediaPlayerId )

	if mp then
		if self.MediaChangedHandle then
			mp:removeListener( MP.EVENTS.MEDIA_CHANGED, self.MediaChangedHandle )
		end
		if self.PlayerStateChangeHandle then
			mp:removeListener( MP.EVENTS.PLAYER_STATE_CHANGED, self.PlayerStateChangeHandle )
		end
	end

end

derma.DefineControl( "MP.Playback", "", PANEL, "EditablePanel" )


--[[--------------------------------------------
	Bouton lecture/pause (rond, accentué)
----------------------------------------------]]

local PLAYPAUSE_BTN = {
	StateIcons = {
		[1] = nil,        -- MP_STATE_ENDED
		[2] = "mp-pause", -- MP_STATE_PLAYING
		[3] = "mp-play"   -- MP_STATE_PAUSED
	}
}

function PLAYPAUSE_BTN:Init()
	self.BaseClass.Init( self )

	self:SetSize( 48, 48 )
	self:SetHighlighted( true )
end

function PLAYPAUSE_BTN:SetPlayerState( playerState )

	self.PlayerState = playerState

	local icon = self.StateIcons[ ( playerState or 0 ) + 1 ]

	self._idle = ( icon == nil )
	self:SetIcon( icon or "mp-play" )

	-- curseur main uniquement pour les joueurs autorisés
	if hook.Run( MP.EVENTS.UI.PRIVILEGED_PLAYER ) then
		self:SetCursor( "hand" )
	else
		self:SetCursor( "arrow" )
	end

	self:InvalidateLayout()

end

function PLAYPAUSE_BTN:PerformLayout()

	self.m_Icon:SizeToContents()
	self.m_Icon:Center()

	-- le triangle "play" paraît décentré : on le décale légèrement
	if self:GetIcon() == "mp-play" then
		local x, y = self.m_Icon:GetPos()
		self.m_Icon:SetPos( x + 2, y )
	end

end

function PLAYPAUSE_BTN:Paint( w, h )

	local col

	if self._idle then
		col = MP.Theme.Disabled
	else
		local f = MP.Theme.HoverFrac( self, self:IsHovered() )
		col = MP.Theme.Mix( MP.Theme.Accent, MP.Theme.AccentHover, f )
	end

	draw.RoundedBox( ceil( w / 2 ), 0, 0, w, h, col )

end

function PLAYPAUSE_BTN:DoClick()

	hook.Run( MP.EVENTS.UI.TOGGLE_PAUSE )

end

derma.DefineControl( "MP.PlayPauseButton", "", PLAYPAUSE_BTN, "MP.SidebarButton" )


--[[--------------------------------------------
	Barre de progression / seek
----------------------------------------------]]

local SEEKBAR = {}

SEEKBAR.BarHeight = 4
SEEKBAR.KnobSize = 12

AccessorFunc( SEEKBAR, "m_Media", "Media" )

function SEEKBAR:Init()

	self.BaseClass.Init( self )

	self._privileged = hook.Run( MP.EVENTS.UI.PRIVILEGED_PLAYER ) or false

	local seekbar = self

	self.Knob:SetSize( self.KnobSize, self.KnobSize )
	self.Knob.Paint = function( knob, w, h )
		local visible = seekbar._privileged and
			( seekbar:IsEditing() or seekbar:IsHovered() or knob:IsHovered() or knob.Depressed )
		local f = MP.Theme.HoverFrac( knob, visible, 14 )

		if f <= 0.01 then return end

		draw.RoundedBox( ceil( w / 2 ), 0, 0, w, h, Color( 255, 255, 255, 255 * f ) )
	end

	self.Knob.OnMousePressed = function( panel, mousecode )
		if not seekbar._privileged then return end
		seekbar:OnStartEditing()
		DButton.OnMousePressed( panel, mousecode )
	end
	self.Knob.OnMouseReleased = function( panel, mousecode )
		seekbar:OnStopEditing()
		DButton.OnMouseReleased( panel, mousecode )
	end

	self:SetCursor( self._privileged and "hand" or "arrow" )

	-- Supprime un enfant caché hérité du DSlider
	for _, child in pairs( self:GetChildren() ) do
		if child ~= self.Knob then
			child:Remove()
		end
	end

end

function SEEKBAR:OnStartEditing()

	-- seuls les admins/propriétaires peuvent naviguer
	if not self._privileged then return end

	hook.Run( MP.EVENTS.UI.START_SEEKING, self )

end

function SEEKBAR:OnStopEditing()

	if not self._privileged then return end

	hook.Run( MP.EVENTS.UI.STOP_SEEKING, self )

	if self.m_Media then
		local seekTime = ceil( ( self.m_fSlideX or 0 ) * self.m_Media:Duration() )
		hook.Run( MP.EVENTS.UI.SEEK, seekTime )
	end

end

function SEEKBAR:OnMousePressed( mcode )
	if not self._privileged then return end
	self:OnStartEditing()
	self.BaseClass.OnMousePressed( self, mcode )
end

function SEEKBAR:OnMouseReleased( mcode )
	self:OnStopEditing()
	self.BaseClass.OnMouseReleased( self, mcode )
end

function SEEKBAR:Think()

	local media = self.m_Media

	if media and not self:IsEditing() then
		local duration = math.max( media:Duration() or 0, 0.001 )
		local progress = ( media:CurrentTime() or 0 ) / duration

		self:SetSlideX( clamp( progress, 0, 1 ) )
		self:InvalidateLayout()
	end

end

function SEEKBAR:Paint( w, h )

	local bh = self.BarHeight
	local y = ceil( h / 2 - bh / 2 )
	local progress = clamp( self.m_fSlideX or 0, 0, 1 )

	draw.RoundedBox( bh / 2, 0, y, w, bh, MP.Theme.Track )

	local pw = ceil( w * progress )
	if pw > 0 then
		draw.RoundedBox( bh / 2, 0, y, math.max( pw, bh ), bh, MP.Theme.Accent )
	end

end

derma.DefineControl( "MP.Seekbar", "", SEEKBAR, "DSlider" )
]=])
A("addons/opti_wks_television/lua/","mp_menu/queue.lua",[=[
--[[----------------------------------------------------------------------------
	MediaPlayer - Panneau de droite

	"Prochaines vidéos" : compteur, bouton AJOUTER, liste de la file
	d'attente en cartes. Pour le staff, un onglet Historique s'ajoute.
------------------------------------------------------------------------------]]

local FormatSeconds = MediaPlayerUtils.FormatSeconds

--[[--------------------------------------------
	Panneau racine (droite)
----------------------------------------------]]

local BOARD = {}

BOARD.HeaderHeight = 64

function BOARD:Init()

	self:SetName( "MediaPlayerQueueBoard" )

	self._queueCount = 0

	local board = self

	-- En-tête : titre + compteur + bouton AJOUTER
	self.Header = vgui.Create( "Panel", self )
	self.Header:Dock( TOP )
	self.Header:SetTall( self.HeaderHeight )
	self.Header.Paint = function( pnl, w, h )
		draw.SimpleText( "PROCHAINES VIDÉOS", "MP.UI.Display", 16, 14,
			MP.Theme.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )

		local count = board._queueCount
		local txt

		if count == 0 then
			txt = "Aucune vidéo en attente"
		elseif count == 1 then
			txt = "1 vidéo en attente"
		else
			txt = count .. " vidéos en attente"
		end

		draw.SimpleText( txt, "MP.UI.Small", 16, 38,
			MP.Theme.SubText, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )

		surface.SetDrawColor( MP.Theme.Divider )
		surface.DrawRect( 12, h - 1, w - 24, 1 )
	end

	self.AddVidBtn = vgui.Create( "MP.AddVideoButton", self.Header )
	self.Header.AddVidBtn = self.AddVidBtn

	self.Header.PerformLayout = function( pnl, w, h )
		board.AddVidBtn:InvalidateLayout( true )
		board.AddVidBtn:CenterVertical()
		board.AddVidBtn:AlignRight( 14 )
	end

	-- Vues de contenu
	self.QueueView = vgui.Create( "MP.QueueList" )

	local staff = MediaPlayer.IsStaff and MediaPlayer.IsStaff( LocalPlayer() )

	-- Onglets segmentés : réservés au staff (Historique)
	if staff then
		self.HistoryView = vgui.Create( "MP.HistoryView" )

		self.Tabs = vgui.Create( "MP.SegmentTabs", self )
		self.Tabs:Dock( TOP )
		self.Tabs:DockMargin( 12, 10, 12, 2 )
	end

	self.Content = vgui.Create( "Panel", self )
	self.Content:Dock( FILL )
	self.Content:DockMargin( 12, 8, 8, 12 )

	self.QueueView:SetParent( self.Content )
	self.QueueView:Dock( FILL )

	if staff then
		self.HistoryView:SetParent( self.Content )
		self.HistoryView:Dock( FILL )

		self.Tabs:AddTab( "File d'attente", self.QueueView )
		self.Tabs:AddTab( "Historique", self.HistoryView )
	end

	hook.Add( MP.EVENTS.UI.MEDIA_PLAYER_CHANGED, self, self.OnMediaPlayerChanged )

end

function BOARD:OnMediaPlayerChanged( mp )

	self.MediaPlayerId = mp:GetId()

	self.AddVidBtn:SetLocked( mp:GetQueueLocked() )

	self:OnQueueChanged( mp:GetMediaQueue() )

	if not self.QueueChangedHandle then
		self.QueueChangedHandle = function( ... )
			if ValidPanel( self ) then
				self:OnQueueChanged( ... )
			end
		end
		mp:on( MP.EVENTS.QUEUE_CHANGED, self.QueueChangedHandle )
	end

end

function BOARD:OnQueueChanged( queue )

	queue = queue or {}

	self._queueCount = table.Count( queue )
	self.QueueView:SetQueue( queue )

end

function BOARD:Paint( w, h )

	MP.Theme.DrawPanelBg( w, h )

end

function BOARD:OnRemove()

	hook.Remove( MP.EVENTS.UI.MEDIA_PLAYER_CHANGED, self )

	local mp = MediaPlayer.GetById( self.MediaPlayerId )

	if mp and self.QueueChangedHandle then
		mp:removeListener( MP.EVENTS.QUEUE_CHANGED, self.QueueChangedHandle )
	end

end

derma.DefineControl( "MP.QueueBoard", "", BOARD, "EditablePanel" )


--[[--------------------------------------------
	Bouton AJOUTER
----------------------------------------------]]

local ADD_VIDEO_BTN = {}

function ADD_VIDEO_BTN:Init()

	-- NE PAS appeler self.BaseClass.Init ici : DIconLabeledButton:Init le fait
	-- déjà, et le rappeler provoquerait une récursion infinie.

	self.BtnLbl = vgui.Create( "DLabel", self )
	self.BtnLbl:SetFont( "MP.UI.Label" )
	self.BtnLbl:SetText( "AJOUTER" )
	self.BtnLbl:SetTextColor( color_white )

	self:SetTall( 32 )
	self:SetPadding( 12 )
	self:SetLabelSpacing( 6 )

	self:SetIcon( "mp-plus" )
	self:SetCursor( "hand" )

end

function ADD_VIDEO_BTN:SetLocked( locked )

	local restricted = ( locked and not hook.Run( MP.EVENTS.UI.PRIVILEGED_PLAYER ) ) or false

	self._locked = restricted

	self:SetDisabled( restricted )
	self:SetIcon( restricted and "mp-lock" or "mp-plus" )
	self:SetTooltip( restricted and "File verrouillée par le staff" or nil )
	self:SetCursor( restricted and "arrow" or "hand" )

end

function ADD_VIDEO_BTN:Paint( w, h )

	local col

	if self._locked then
		col = MP.Theme.Disabled
	else
		local f = MP.Theme.HoverFrac( self, self:IsHovered() )
		col = MP.Theme.Mix( MP.Theme.Accent, MP.Theme.AccentHover, f )
	end

	draw.RoundedBox( 8, 0, 0, w, h, col )

end

function ADD_VIDEO_BTN:DoClick()
	hook.Run( MP.EVENTS.UI.OPEN_REQUEST_MENU )
end

derma.DefineControl( "MP.AddVideoButton", "", ADD_VIDEO_BTN, "DIconLabeledButton" )


--[[--------------------------------------------
	Liste de la file d'attente
----------------------------------------------]]

local QUEUE_LIST = {}

function QUEUE_LIST:Init()

	MP.Theme.StyleScrollBar( self:GetVBar() )

end

function QUEUE_LIST:SetQueue( queue )

	self:Clear()

	local i = 0

	for _, media in pairs( queue ) do
		i = i + 1

		local item = self:Add( "MP.MediaItem" )
		item:Dock( TOP )
		item:DockMargin( 0, 0, 6, 6 )
		item:SetIndex( i )
		item:SetMedia( media )

		-- légère apparition en cascade
		item:SetAlpha( 0 )
		item:AlphaTo( 255, 0.15, 0.025 * ( i - 1 ) )
	end

	self._count = i

end

function QUEUE_LIST:Paint( w, h )

	if ( self._count or 0 ) > 0 then return end

	draw.SimpleText( "File d'attente vide", "MP.UI.Title", w / 2, h / 2 - 14,
		MP.Theme.SubText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	draw.SimpleText( "Clique sur AJOUTER pour proposer une vidéo", "MP.UI.Small", w / 2, h / 2 + 10,
		MP.Theme.Faint, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

end

derma.DefineControl( "MP.QueueList", "", QUEUE_LIST, "DScrollPanel" )


--[[--------------------------------------------
	Carte d'une vidéo en file
----------------------------------------------]]

local MEDIA_ITEM = {}

MEDIA_ITEM.Height = 60
MEDIA_ITEM.ChipSize = 26
MEDIA_ITEM.TextX = 50

AccessorFunc( MEDIA_ITEM, "m_Media", "Media" )

function MEDIA_ITEM:Init()

	self:SetTall( self.Height )

	self.BtnList = vgui.Create( "DHorizontalList", self )
	self.BtnList:SetSpacing( 4 )
	self.BtnList:SetAlpha( 0 )

end

function MEDIA_ITEM:SetIndex( index )
	self._index = index
end

function MEDIA_ITEM:SetMedia( media )

	self.m_Media = media

	self._title = media:Title() or ""
	self._duration = media:IsTimed() and FormatSeconds( media:Duration() or 0 ) or "Direct"
	self._ownerName = media:OwnerName() or "Inconnu"

	local sid = media:OwnerSteamID() or ""
	self:SetTooltip( self._title .. "  —  ajoutée par " .. self._ownerName ..
		( sid ~= "" and ( " (" .. sid .. ")" ) or "" ) )

	-- Point d'extension : permet d'ajouter des boutons à la carte
	hook.Run( MP.EVENTS.UI.SETUP_MEDIA_PANEL, self, media )

	local privileged = hook.Run( MP.EVENTS.UI.PRIVILEGED_PLAYER )

	-- Bouton "Jouer maintenant" (staff/admin) : lance directement cette vidéo
	if privileged then
		self.PlayBtn = vgui.Create( "MP.PlayNowButton" )
		self:AddButton( self.PlayBtn )
	end

	if privileged or media:IsOwner( LocalPlayer() ) then
		self.RemoveBtn = vgui.Create( "MP.RemoveButton" )
		self:AddButton( self.RemoveBtn )
	end

	-- propage le média à tous les boutons
	for _, btn in pairs( self.BtnList:GetItems() ) do
		if ValidPanel( btn ) and isfunction( btn.SetMedia ) then
			btn:SetMedia( media )
		end
	end

end

function MEDIA_ITEM:AddButton( panel )
	self.BtnList:AddItem( panel )
end

function MEDIA_ITEM:Paint( w, h )

	local hovered = self:IsHovered() or self:IsChildHovered()
	local f = MP.Theme.HoverFrac( self, hovered )

	draw.RoundedBox( MP.Theme.CardRadius, 0, 0, w, h,
		MP.Theme.Mix( MP.Theme.Card, MP.Theme.CardHover, f ) )

	-- pastille d'ordre ("suivante" accentuée)
	local first = ( self._index == 1 )
	local chip = self.ChipSize
	local chipY = math.floor( ( h - chip ) / 2 )

	draw.RoundedBox( 6, 12, chipY, chip, chip,
		first and MP.Theme.AccentMuted or MP.Theme.Track )
	draw.SimpleText( self._index or "?", "MP.UI.Tiny", 12 + chip / 2, h / 2,
		first and MP.Theme.AccentHover or MP.Theme.SubText,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

	local textX = self.TextX
	local maxw = self._textMaxW or ( w - textX - 12 )

	draw.SimpleText( MP.Theme.Elide( self._title, "MP.UI.Body", maxw ),
		"MP.UI.Body", textX, 19, MP.Theme.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

	draw.SimpleText(
		MP.Theme.Elide( self._duration .. "  ·  Ajoutée par " .. self._ownerName, "MP.UI.Small", maxw ),
		"MP.UI.Small", textX, 40, MP.Theme.SubText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

	-- les boutons d'action apparaissent au survol
	self.BtnList:SetAlpha( f * 255 )

end

function MEDIA_ITEM:PerformLayout()

	self:SetTall( self.Height )

	self.BtnList:InvalidateLayout( true )
	self.BtnList:AlignRight( 10 )
	self.BtnList:CenterVertical()

	self._textMaxW = self.BtnList:GetPos() - self.TextX - 10

end

derma.DefineControl( "MP.MediaItem", "", MEDIA_ITEM, "Panel" )
]=])
A("addons/opti_wks_television/lua/","mp_menu/sidebar.lua",[=[
--[[----------------------------------------------------------------------------
	MediaPlayer - Menu contextuel (hold C)

	Assemble les deux panneaux du menu :
	- deck de lecture en haut, centré
	- file d'attente / historique à droite
------------------------------------------------------------------------------]]

include "theme.lua"
include "icons.lua"
include "common.lua"
include "horizontal_list.lua"
include "sidebar_tabs.lua"
include "volume_control.lua"
include "playback.lua"
include "queue.lua"
include "voteskip.lua"
include "history.lua"


--[[--------------------------------------------
	Présenteur du menu
----------------------------------------------]]

local SidebarPresenter = {
	hooks = {}
}

AccessorFunc( SidebarPresenter, "m_Media", "Media" )

function SidebarPresenter:RegisterHook( hookname, callback )

	table.insert( self.hooks, hookname )

	hook.Add( hookname, "MP.SidebarPresenter", function(...)
		if MediaPlayer.DEBUG then
			print("MP.EVENTS.UI", hookname)
			PrintTable({...})
		end

		return callback(...)
	end )

end

function SidebarPresenter:SetupEvents()

	local mp = self:GetMedia()

	self:RegisterHook( MP.EVENTS.UI.OPEN_REQUEST_MENU, function()
		self:HideSidebar()
		MediaPlayer.OpenRequestMenu( mp )
	end )

	self:RegisterHook( MP.EVENTS.UI.FAVORITE_MEDIA, function( media )
		-- TODO
	end )

	self:RegisterHook( MP.EVENTS.UI.REMOVE_MEDIA, function( media )
		if not media then return end
		MediaPlayer.RequestRemove( mp, media:UniqueID() )
	end )

	self:RegisterHook( MP.EVENTS.UI.PLAY_MEDIA, function( media )
		if not media then return end
		MediaPlayer.RequestPlay( mp, media:UniqueID() )
	end )

	self:RegisterHook( MP.EVENTS.UI.SKIP_MEDIA, function()
		MediaPlayer.Skip( mp )
	end )

	self:RegisterHook( MP.EVENTS.UI.VOTESKIP, function()
		MediaPlayer.RequestVoteskip( mp )
	end )

	self:RegisterHook( MP.EVENTS.UI.TOGGLE_LOCK, function()
		MediaPlayer.RequestLock( mp )
	end )

	self:RegisterHook( MP.EVENTS.UI.TOGGLE_PAUSE, function()
		MediaPlayer.Pause( mp )
	end )

	self:RegisterHook( MP.EVENTS.UI.TOGGLE_REPEAT, function()
		MediaPlayer.RequestRepeat( mp )
	end )

	self:RegisterHook( MP.EVENTS.UI.TOGGLE_SHUFFLE, function()
		MediaPlayer.RequestShuffle( mp )
	end )

	self:RegisterHook( MP.EVENTS.UI.SEEK, function( seekTime )
		MediaPlayer.Seek( mp, seekTime )
	end )

	self:RegisterHook( MP.EVENTS.UI.PRIVILEGED_PLAYER, function()
		local ply = LocalPlayer()
		return mp:IsPlayerPrivileged(ply)
	end )

end

function SidebarPresenter:ClearEvents()

	for _, hookname in ipairs(self.hooks) do
		hook.Remove( hookname, "MP.SidebarPresenter" )
	end

end

function SidebarPresenter:ShowSidebar( mp )

	self:SetMedia( mp )

	if self.Menu then
		self:HideSidebar()
	end

	self:SetupEvents()

	-- Peut être utilisé pour étendre les fonctionnalités du menu
	hook.Run( MP.EVENTS.UI.SETUP_SIDEBAR, self, mp )

	local scrw, scrh = ScrW(), ScrH()

	--
	-- Conteneur unique, plein écran et transparent.
	--
	-- IMPORTANT : pendant le menu contextuel de GMod, seul le dernier popup
	-- ayant pris le focus reçoit les clics. On regroupe donc le deck et le
	-- panneau de droite dans UN seul popup ; leurs clics passent tous par lui.
	--
	local screen = vgui.Create( "EditablePanel" )
	screen:SetName( "MediaPlayerMenu" )
	screen:SetSize( scrw, scrh )
	screen:SetPos( 0, 0 )
	screen:MakePopup()
	screen:SetMouseInputEnabled( true )
	-- NB: ne PAS désactiver la saisie clavier ici : cela casse la réception
	-- des clics des popups pendant le menu contextuel (idem code d'origine).

	screen.Paint = function() end

	--
	-- Réémission des clics "dans le vide" vers l'écran de la TV.
	--
	-- Le popup plein écran intercepte tous les clics, ce qui empêche le hook
	-- GUIMouseReleased (mediaplayer/cl_screen.lua) de réagir — on ne pouvait
	-- donc plus cliquer l'écran pour passer la pub. Les clics qui touchent un
	-- panneau du menu sont consommés par celui-ci ; ceux qui tombent dans le
	-- vide arrivent ici, et on les transfère à la TV visée par le curseur
	-- (même chemin que le clic d'origine : DispatchScreenTrace -> OnMousePressed).
	--
	local function forwardScreenInput( handler )
		local mx, my = gui.MousePos()
		local aim = gui.ScreenToVector( mx, my )
		MediaPlayer.DispatchScreenTrace( handler, aim )
	end

	screen.OnMousePressed = function() end -- capture, pour recevoir le release
	screen.OnMouseReleased = function( pnl, mcode )
		if mcode == MOUSE_LEFT then
			forwardScreenInput( function( mp, x, y )
				mp:OnMousePressed( x, y )
			end )
		end
	end

	screen.OnMouseWheeled = function( pnl, delta )
		forwardScreenInput( function( mp )
			mp:OnMouseWheeled( delta )
		end )
		return true
	end

	--
	-- Deck de lecture : en haut, centré
	--
	local deck = vgui.Create( "MP.Playback", screen )

	local deckW = math.Clamp( math.floor( scrw * 0.40 ), 520, 680 )
	local deckX = math.floor( ( scrw - deckW ) / 2 )
	local deckY = 28

	deck:SetSize( deckW, deck.Height )
	deck:SetPos( deckX, -deck.Height - 8 )

	deck:SetAlpha( 0 )
	deck:AlphaTo( 255, 0.2, 0 )
	deck:MoveTo( deckX, deckY, 0.28, 0, 0.6 )

	--
	-- File d'attente / historique : à droite
	--
	local board = vgui.Create( "MP.QueueBoard", screen )

	local boardW = 400
	local boardH = math.Clamp( math.floor( scrh * 0.64 ), 420, 720 )
	local boardX = scrw - boardW - 28
	local boardY = math.max(
		math.floor( ( scrh - boardH ) / 2 ),
		deckY + deck.Height + 16
	)

	board:SetSize( boardW, boardH )
	board:SetPos( scrw + 8, boardY )

	board:SetAlpha( 0 )
	board:AlphaTo( 255, 0.2, 0 )
	board:MoveTo( boardX, boardY, 0.28, 0, 0.6 )

	--
	-- Bouton "Passer la vidéo" (voteskip) : en bas, centré
	--
	local voteskip = vgui.Create( "MP.VoteskipBar", screen )

	local vsW, vsH = voteskip.Width, voteskip.Height
	local vsX = math.floor( ( scrw - vsW ) / 2 )
	local vsY = scrh - vsH - 90 -- au-dessus de la barre d'inventaire du bas

	voteskip:SetSize( vsW, vsH )
	voteskip:SetPos( vsX, scrh + 8 )

	voteskip:SetAlpha( 0 )
	voteskip:AlphaTo( 255, 0.2, 0.05 )
	voteskip:MoveTo( vsX, vsY, 0.28, 0.05, 0.6 )

	-- Notifie les panneaux du media player actif
	hook.Run( MP.EVENTS.UI.MEDIA_PLAYER_CHANGED, mp )

	self.Menu = screen

end

function SidebarPresenter:HideSidebar()

	if not self.Menu then return end

	self:ClearEvents()

	if ValidPanel( self.Menu ) then
		self.Menu:Remove() -- retire aussi le deck et le panneau (enfants)
	end

	self.Menu = nil

end


--[[--------------------------------------------
	Helpers de la librairie MediaPlayer
----------------------------------------------]]

function MediaPlayer.ShowSidebar( mp )

	--
	-- Cherche un media player valide pour le menu
	--

	-- D'abord, celui que le joueur regarde
	if not mp then
		local ent = LocalPlayer():GetEyeTrace().Entity
		if IsValid(ent) then
			mp = MediaPlayer.GetByObject( ent )
		end
	end

	-- Sinon, le gamemode le fournit peut-être autrement (système de zones, etc.)
	if not mp then
		mp = hook.Run( "GetMediaPlayer" )
	end

	-- Toujours rien : on abandonne
	if not IsValid(mp) then return end

	SidebarPresenter:ShowSidebar( mp )

end

function MediaPlayer.HideSidebar()

	SidebarPresenter:HideSidebar()

end

hook.Add( "OnContextMenuOpen", "MP.ShowSidebar", function()
	MediaPlayer.ShowSidebar()
end )
hook.Add( "OnContextMenuClose", "MP.HideSidebar", function()
	MediaPlayer.HideSidebar()
end )
]=])
A("addons/opti_wks_television/lua/","mp_menu/sidebar_tabs.lua",[=[
--[[----------------------------------------------------------------------------
	MediaPlayer - Onglets segmentés

	Contrôle à pilule animée utilisé dans le panneau de droite
	(File d'attente / Historique pour le staff).
------------------------------------------------------------------------------]]

local PANEL = {}

PANEL.Height = 36

function PANEL:Init()

	self.Tabs = {}
	self.ActiveIdx = 1

	self:SetTall( self.Height )

end

---
-- Ajoute un onglet : libellé + panneau de contenu (visibilité gérée ici).
--
function PANEL:AddTab( label, contentPanel )

	local idx = #self.Tabs + 1
	local tabs = self

	local btn = vgui.Create( "DButton", self )
	btn:SetText( "" )
	btn:SetCursor( "hand" )

	btn.DoClick = function()
		tabs:SetActive( idx )
	end

	btn.Paint = function( pnl, w, h )
		local active = ( tabs.ActiveIdx == idx )
		local col

		if active then
			col = color_white
		elseif pnl:IsHovered() then
			col = MP.Theme.Text
		else
			col = MP.Theme.SubText
		end

		draw.SimpleText( label, "MP.UI.Label", w / 2, h / 2, col,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end

	self.Tabs[ idx ] = { label = label, panel = contentPanel, btn = btn }

	contentPanel:SetVisible( idx == self.ActiveIdx )

	self:InvalidateLayout()

	return idx

end

function PANEL:SetActive( idx )

	if not self.Tabs[ idx ] then return end

	self.ActiveIdx = idx

	for i, tab in ipairs( self.Tabs ) do
		tab.panel:SetVisible( i == idx )
	end

	-- recalcule le dock du conteneur de contenu
	local parent = self.Tabs[ idx ].panel:GetParent()
	if ValidPanel( parent ) then
		parent:InvalidateLayout()
	end

end

function PANEL:PerformLayout()

	local n = #self.Tabs
	if n == 0 then return end

	local w = self:GetWide()
	local h = self:GetTall()
	local bw = ( w - 6 ) / n

	for i, tab in ipairs( self.Tabs ) do
		tab.btn:SetPos( 3 + ( i - 1 ) * bw, 3 )
		tab.btn:SetSize( bw, h - 6 )
	end

end

function PANEL:Paint( w, h )

	draw.RoundedBox( 8, 0, 0, w, h, MP.Theme.Surface )

	local active = self.Tabs[ self.ActiveIdx ]
	if not active then return end

	-- pilule animée sous l'onglet actif
	local bx = active.btn:GetX()
	local bw = active.btn:GetWide()

	if not self._pillX then
		self._pillX, self._pillW = bx, bw
	else
		local fr = math.Clamp( FrameTime() * 14, 0, 1 )
		self._pillX = self._pillX + ( bx - self._pillX ) * fr
		self._pillW = self._pillW + ( bw - self._pillW ) * fr
	end

	draw.RoundedBox( 6, self._pillX, 3, self._pillW, h - 6, MP.Theme.Accent )

end

derma.DefineControl( "MP.SegmentTabs", "", PANEL, "Panel" )
]=])
A("addons/opti_wks_television/lua/","mp_menu/theme.lua",[=[
--[[----------------------------------------------------------------------------
	MediaPlayer - Thème moderne du menu (hold C)

	Palette, polices et helpers de dessin partagés par tous les panneaux :
	- deck de lecture (haut, centré)
	- panneau file d'attente / historique (droite)
------------------------------------------------------------------------------]]

MP = MP or {}

MP.Theme = {

	-- Fonds
	Bg          = Color( 13, 14, 19, 247 ),   -- panneaux principaux
	Surface     = Color( 24, 26, 34 ),        -- zones surélevées (track des onglets…)
	Card        = Color( 28, 31, 41 ),        -- cartes (vidéos en file)
	CardHover   = Color( 40, 44, 58 ),        -- carte survolée

	-- Accent (rouge-rose, identité "vidéo")
	Accent      = Color( 236, 72, 92 ),
	AccentHover = Color( 248, 98, 116 ),
	AccentMuted = Color( 236, 72, 92, 45 ),

	-- Texte
	Text        = Color( 240, 241, 247 ),
	SubText     = Color( 152, 155, 170 ),
	Faint       = Color( 108, 111, 126 ),

	-- États
	Success     = Color( 80, 200, 120 ),
	Warning     = Color( 230, 180, 60 ),
	Danger      = Color( 226, 84, 84 ),
	Disabled    = Color( 70, 73, 86 ),

	-- Divers
	Divider     = Color( 255, 255, 255, 14 ),
	Track       = Color( 255, 255, 255, 26 ),
	Border      = Color( 255, 255, 255, 24 ),

	Radius      = 12,
	CardRadius  = 8,
}

--[[--------------------------------------------
	Polices
----------------------------------------------]]

surface.CreateFont( "MP.UI.Display", { font = "Roboto", size = 20, weight = 700, antialias = true } )
surface.CreateFont( "MP.UI.Header",  { font = "Roboto", size = 24, weight = 700, antialias = true } )
surface.CreateFont( "MP.UI.Title",   { font = "Roboto", size = 17, weight = 600, antialias = true } )
surface.CreateFont( "MP.UI.Body",    { font = "Roboto", size = 15, weight = 500, antialias = true } )
surface.CreateFont( "MP.UI.Label",   { font = "Roboto", size = 13, weight = 600, antialias = true } )
surface.CreateFont( "MP.UI.Small",   { font = "Roboto", size = 12, weight = 400, antialias = true } )
surface.CreateFont( "MP.UI.Tiny",    { font = "Roboto", size = 11, weight = 700, antialias = true } )
surface.CreateFont( "MP.UI.Time",    { font = "Roboto", size = 13, weight = 500, antialias = true } )

--[[--------------------------------------------
	Helpers de dessin
----------------------------------------------]]

---
-- Mélange deux couleurs (f = 0 → a, f = 1 → b).
--
function MP.Theme.Mix( a, b, f )
	return Color(
		a.r + ( b.r - a.r ) * f,
		a.g + ( b.g - a.g ) * f,
		a.b + ( b.b - a.b ) * f,
		a.a + ( b.a - a.a ) * f
	)
end

---
-- Fraction de survol animée (0..1), stockée sur le panneau.
-- À appeler depuis Paint/Think pour des transitions douces.
--
function MP.Theme.HoverFrac( pnl, hovered, speed )
	local target = hovered and 1 or 0
	local f = pnl.__mpHover or 0

	f = f + ( target - f ) * math.Clamp( FrameTime() * ( speed or 10 ), 0, 1 )

	if math.abs( target - f ) < 0.005 then
		f = target
	end

	pnl.__mpHover = f
	return f
end

---
-- Fond de panneau standard : bord fin + fond arrondi.
--
function MP.Theme.DrawPanelBg( w, h, radius, bgCol )
	radius = radius or MP.Theme.Radius
	bgCol = bgCol or MP.Theme.Bg

	draw.RoundedBox( radius, 0, 0, w, h, MP.Theme.Border )
	draw.RoundedBox( radius - 1, 1, 1, w - 2, h - 2, bgCol )
end

---
-- Tronque un texte avec une ellipse pour tenir dans maxw pixels.
--
local function utf8Cut( text, numChars )
	local byteEnd = utf8.offset( text, numChars + 1 )
	return byteEnd and string.sub( text, 1, byteEnd - 1 ) or text
end

function MP.Theme.Elide( text, font, maxw )
	if not text or maxw <= 0 then return "" end

	surface.SetFont( font )

	local tw = surface.GetTextSize( text )
	if tw <= maxw then return text end

	local suffix = "…"
	local len = utf8.len( text )

	if not len then
		-- texte utf8 invalide : repli octet par octet
		while #text > 1 and select( 1, surface.GetTextSize( text .. suffix ) ) > maxw do
			text = string.sub( text, 1, #text - 1 )
		end
		return text .. suffix
	end

	-- point de départ proportionnel, puis affinage
	local n = math.min( len, math.floor( len * maxw / tw ) + 2 )

	while n > 0 do
		local cut = utf8Cut( text, n )
		if select( 1, surface.GetTextSize( cut .. suffix ) ) <= maxw then
			return cut .. suffix
		end
		n = n - 1
	end

	return suffix
end

---
-- Habille la scrollbar d'un DScrollPanel (fine, discrète).
--
function MP.Theme.StyleScrollBar( vbar )

	vbar:SetWide( 4 )
	vbar:SetHideButtons( true )

	vbar.Paint = function() end

	vbar.btnGrip.Paint = function( grip, w, h )
		local f = MP.Theme.HoverFrac( grip, grip:IsHovered() or grip.Depressed, 12 )
		draw.RoundedBox( 2, 0, 0, w, h,
			MP.Theme.Mix( MP.Theme.Track, Color( 255, 255, 255, 90 ), f ) )
	end

end
]=])
A("addons/opti_wks_television/lua/","mp_menu/volume_control.lua",[=[
--[[----------------------------------------------------------------------------
	MediaPlayer - Contrôle de volume

	Cluster compact (icône mute + slider) intégré au deck de lecture.
------------------------------------------------------------------------------]]

local ceil = math.ceil
local clamp = math.Clamp

local PANEL = {}

PANEL.ButtonSpacing = 10

function PANEL:Init()

	self:SetPaintBackground( false )

	self.VolumeButton = vgui.Create( "MP.VolumeButton", self )
	self.VolumeSlider = vgui.Create( "MP.VolumeSlider", self )

	self:OnVolumeChanged( MediaPlayer.Volume() )

	hook.Add( MP.EVENTS.VOLUME_CHANGED, self, self.OnVolumeChanged )

end

function PANEL:OnVolumeChanged( volume )

	self.VolumeSlider:SetSlideX( volume )

	self:InvalidateChildren()

end

function PANEL:PerformLayout( w, h )

	self.VolumeButton:CenterVertical()
	self.VolumeButton:AlignLeft( 0 )

	local sx = self.VolumeButton:GetWide() + self.ButtonSpacing

	self.VolumeSlider:SetSize( w - sx, h )
	self.VolumeSlider:SetPos( sx, 0 )

end

function PANEL:OnRemove()

	hook.Remove( MP.EVENTS.VOLUME_CHANGED, self )

end

derma.DefineControl( "MP.VolumeControl", "", PANEL, "DPanel" )


--[[--------------------------------------------
	Bouton mute
----------------------------------------------]]

local VOLUME_BUTTON = {}

function VOLUME_BUTTON:Init()

	self.BaseClass.Init( self )

	self:SetIcon( "mp-volume" )
	self:SetSize( 18, 17 )
	self:SetTooltip( "Couper le son" )

end

function VOLUME_BUTTON:Think()

	self.BaseClass.Think( self )

	local muted = ( MediaPlayer.Volume() or 0 ) <= 0

	if muted ~= self._muted then
		self._muted = muted
		self:SetIcon( muted and "mp-volume-mute" or "mp-volume" )
		self:SetTooltip( muted and "Rétablir le son" or "Couper le son" )
	end

end

function VOLUME_BUTTON:DoClick()

	MediaPlayer.ToggleMute()

end

derma.DefineControl( "MP.VolumeButton", "", VOLUME_BUTTON, "MP.SidebarButton" )


--[[--------------------------------------------
	Slider de volume
----------------------------------------------]]

local VOLUME_SLIDER = {}

VOLUME_SLIDER.BarHeight = 4
VOLUME_SLIDER.KnobSize = 10

VOLUME_SLIDER.ScrollIncrement = 0.1 -- sur 1

function VOLUME_SLIDER:Init()

	self.BaseClass.Init( self )

	local slider = self

	self.Knob:SetSize( self.KnobSize, self.KnobSize )
	self.Knob.Paint = function( knob, w, h )
		local visible = slider:IsEditing() or slider:IsHovered()
			or knob:IsHovered() or knob.Depressed
		local f = MP.Theme.HoverFrac( knob, visible, 14 )

		if f <= 0.01 then return end

		draw.RoundedBox( ceil( w / 2 ), 0, 0, w, h, Color( 255, 255, 255, 255 * f ) )
	end

	self:SetCursor( "hand" )

	-- Supprime un enfant caché hérité du DSlider
	for _, child in pairs( self:GetChildren() ) do
		if child ~= self.Knob then
			child:Remove()
		end
	end

end

function VOLUME_SLIDER:Paint( w, h )

	local bh = self.BarHeight
	local y = ceil( h / 2 - bh / 2 )
	local progress = clamp( self.m_fSlideX or 0, 0, 1 )

	draw.RoundedBox( bh / 2, 0, y, w, bh, MP.Theme.Track )

	local pw = ceil( w * progress )
	if pw > 0 then
		draw.RoundedBox( bh / 2, 0, y, math.max( pw, bh ), bh, color_white )
	end

end

function VOLUME_SLIDER:SetSlideX( value )

	if self._lockVolume then return end

	value = clamp( value, 0, 1 )

	self.m_fSlideX = value
	self:InvalidateLayout()

	self._lockVolume = true
	MediaPlayer.Volume( value )
	self._lockVolume = nil

end

function VOLUME_SLIDER:OnMouseWheeled( delta )

	local change = self.ScrollIncrement * delta
	local value = clamp( ( self.m_fSlideX or 0 ) + change, 0, 1 )

	self:SetSlideX( value )

	return true

end

derma.DefineControl( "MP.VolumeSlider", "", VOLUME_SLIDER, "DSlider" )


--[[--------------------------------------------
	Boutons à bascule (compatibilité / extensions)
----------------------------------------------]]

local REPEAT_BTN = {}

function REPEAT_BTN:Init()
	self.BaseClass.Init( self )
	self:SetIcon( "mp-repeat" )
	self:SetTooltip( "Répéter" )
end

function REPEAT_BTN:DoClick()
	self.BaseClass.DoClick( self )
	hook.Run( MP.EVENTS.UI.TOGGLE_REPEAT )
end

derma.DefineControl( "MP.RepeatButton", "", REPEAT_BTN, "MP.SidebarToggleButton" )


local SHUFFLE_BTN = {}

function SHUFFLE_BTN:Init()
	self.BaseClass.Init( self )
	self:SetIcon( "mp-shuffle" )
	self:SetTooltip( "Aléatoire" )
end

function SHUFFLE_BTN:DoClick()
	self.BaseClass.DoClick( self )
	hook.Run( MP.EVENTS.UI.TOGGLE_SHUFFLE )
end

derma.DefineControl( "MP.ShuffleButton", "", SHUFFLE_BTN, "MP.SidebarToggleButton" )


local LOCK_BTN = {}

function LOCK_BTN:Init()
	self.BaseClass.Init( self )
	self:SetIcon( "mp-lock-open" )
	self:SetTooltip( "Verrouiller la file" )
end

function LOCK_BTN:DoClick()
	self.BaseClass.DoClick( self )

	hook.Run( MP.EVENTS.UI.TOGGLE_LOCK )
	self:UpdateIcon()
end

function LOCK_BTN:SetEnabled( bEnabled )
	self.BaseClass.SetEnabled( self, bEnabled )
	self:UpdateIcon()
end

function LOCK_BTN:UpdateIcon()
	local icon = self:GetEnabled() and "mp-lock" or "mp-lock-open"
	self:SetIcon( icon )
end

derma.DefineControl( "MP.LockButton", "", LOCK_BTN, "MP.SidebarToggleButton" )
]=])
A("addons/opti_wks_television/lua/","mp_menu/voteskip.lua",[=[
--[[----------------------------------------------------------------------------
	MediaPlayer - Bouton "Passer la vidéo" (voteskip)

	Bouton orange affiché en bas de l'écran pendant que le menu est ouvert.
	- Staff / privilégié : "Skip la vidéo" (passe directement).
	- Spectateur / VIP : "Passer la vidéo" + nombre de votes (X / Y nécessaires).

	Le nombre de votes requis dépend du nombre de spectateurs (côté serveur),
	il est envoyé au client. Ce panneau ne fait qu'afficher l'état et émettre
	la demande au clic.
------------------------------------------------------------------------------]]

local PANEL = {}

PANEL.Width = 264
PANEL.Height = 54

function PANEL:Init()

	-- "privilégié" = staff ou propriétaire de la TV : skip direct
	self._privileged = hook.Run( MP.EVENTS.UI.PRIVILEGED_PLAYER ) or false

	self.votes = 0
	self.required = 0
	self.voted = false
	self.active = false
	self.owner = false

	self.NextPoll = 0

	self:SetMouseInputEnabled( true )

	hook.Add( MP.EVENTS.UI.MEDIA_PLAYER_CHANGED, self, self.OnMediaPlayerChanged )

end

function PANEL:OnMediaPlayerChanged( mp )
	self.MediaPlayerId = mp:GetId()
	self:Poll()
end

---
-- Relit l'état courant depuis l'objet media player (mis à jour par le réseau).
--
function PANEL:Poll()

	local mp = self.MediaPlayerId and MediaPlayer.GetById( self.MediaPlayerId )

	if not ( mp and IsValid(mp) ) then
		self.active = false
		self:SetCursor( "arrow" )
		return
	end

	-- Actif tant qu'une vidéo est en cours (en lecture ou en pause)
	self.active = mp:GetPlayerState() >= MP_STATE_PLAYING

	-- Le joueur est-il l'auteur de la vidéo en cours ? (skip direct)
	local media = mp:GetMedia()
	self.owner = ( media and media:IsOwner( LocalPlayer() ) ) or false

	local st = mp:GetVoteskipState()
	self.votes = st.votes or 0
	self.required = st.required or 0
	self.voted = st.voted or false

	self:SetCursor( self.active and "hand" or "arrow" )

end

function PANEL:Think()
	local rt = RealTime()
	if rt < self.NextPoll then return end
	self.NextPoll = rt + 0.15

	self:Poll()
end

function PANEL:OnMousePressed( code )
	if not self.active then return end
	if code ~= MOUSE_LEFT then return end

	hook.Run( MP.EVENTS.UI.VOTESKIP )

	-- Retour visuel immédiat pour un vote. Le staff et l'auteur de la vidéo
	-- passent directement (pas de bascule de vote).
	if not self._privileged and not self.owner then
		self.voted = not self.voted
	end

	self.NextPoll = RealTime() + 0.05
end

function PANEL:Paint( w, h )

	if not self.active then return end

	local f = MP.Theme.HoverFrac( self, self:IsHovered() )

	-- Staff ou auteur de la vidéo : passage direct (pas de vote)
	local direct = self._privileged or self.owner

	-- Orange (teinte plus profonde quand le joueur a déjà voté)
	local base = ( self.voted and not direct )
		and Color( 196, 104, 18 )
		or  Color( 240, 138, 28 )
	local hover = Color( 255, 162, 54 )

	draw.RoundedBox( 12, 0, 0, w, h, MP.Theme.Mix( base, hover, f ) )

	if direct then

		-- Staff → "Skip la vidéo" ; auteur de la vidéo → "Passer ma vidéo"
		local label = self._privileged and "Skip la vidéo" or "Passer ma vidéo"

		draw.SimpleText( label, "MP.UI.Title", w / 2, h / 2, color_white,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

	else

		local label = self.voted and "Annuler mon vote" or "Passer la vidéo"

		draw.SimpleText( label, "MP.UI.Body", w / 2, h / 2 - 10, color_white,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

		local sub = string.format( "%d / %d votes nécessaires", self.votes, self.required )

		draw.SimpleText( sub, "MP.UI.Small", w / 2, h / 2 + 11,
			Color( 255, 255, 255, 225 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

	end

end

function PANEL:OnRemove()
	hook.Remove( MP.EVENTS.UI.MEDIA_PLAYER_CHANGED, self )
end

derma.DefineControl( "MP.VoteskipBar", "", PANEL, "Panel" )
]=])
A("addons/opti_wks_workshoplua/lua/","improvedstacker/improvedstacker.lua",[=[
--[[--------------------------------------------------------------------------
	Improved Stacker Module
	
	Author:
		Mista-Tea ([IJWTB] Thomas)
	
	License:
		The MIT License (MIT)

		Copyright (c) 2014-2020 Mista-Tea

		Permission is hereby granted, free of charge, to any person obtaining a copy
		of this software and associated documentation files (the "Software"), to deal
		in the Software without restriction, including without limitation the rights
		to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
		copies of the Software, and to permit persons to whom the Software is
		furnished to do so, subject to the following conditions:

		The above copyright notice and this permission notice shall be included in all
		copies or substantial portions of the Software.

		THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
		IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
		FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
		AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
		LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
		OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
		SOFTWARE.
			
	Changelog:
----------------------------------------------------------------------------]]

local math = math
local hook = hook
local Angle = Angle
local Vector = Vector
local GetConVar = GetConVar
local duplicator = duplicator
local CreateConVar = CreateConVar

--[[--------------------------------------------------------------------------
-- 	Namespace Tables
--------------------------------------------------------------------------]]--

module( "improvedstacker", package.seeall )

--[[--------------------------------------------------------------------------
-- 	Localized Functions & Variables
--------------------------------------------------------------------------]]--

-- enums for determining stack relativity
MODE_WORLD = 1 -- stacking relative to the world
MODE_PROP  = 2 -- stacking relative to the prop

-- lookup table for validating relative values
Modes = {
	[MODE_WORLD] = true,
	[MODE_PROP]  = true,
}

-- enums for determining the direction to stack props
DIRECTION_FRONT = 1
DIRECTION_BACK  = 2
DIRECTION_RIGHT = 3
DIRECTION_LEFT  = 4
DIRECTION_UP    = 5
DIRECTION_DOWN  = 6

-- lookup table for validating direction values
Directions = {
	[DIRECTION_FRONT] = true,
	[DIRECTION_BACK]  = true,
	[DIRECTION_RIGHT] = true,
	[DIRECTION_LEFT]  = true,
	[DIRECTION_UP]    = true,
	[DIRECTION_DOWN]  = true,
}

-- constants used for when stacking relative to the World
ANGLE_ZERO   =  Angle( 0, 0, 0 )
VECTOR_FRONT  = ANGLE_ZERO:Forward()
VECTOR_RIGHT  = ANGLE_ZERO:Right()
VECTOR_UP     = ANGLE_ZERO:Up()
VECTOR_BACK   = -VECTOR_FRONT
VECTOR_LEFT   = -VECTOR_RIGHT
VECTOR_DOWN   = -VECTOR_UP

-- there has been a longstanding problem where stacked entities were an inch apart (figuratively), causing gaps everywhere.
-- as it turns out, fixing this issue is as easy as subtracting 0.5 from the forward component of the offset vector.
MAGIC_OFFSET = -0.5

--[[--------------------------------------------------------------------------
--	Namespace Functions
--------------------------------------------------------------------------]]--

if ( SERVER ) then
	
	-- the tables below are used internally and should only generally be interfaced with
	-- via the functions declared afterward.
	-- basically treat them as private, since they are only public for auto-refresh compatibility
	
	-- holds the current stacked entity count for every player
	m_EntCount  = m_EntCount  or {}
	-- holds the last stacker usage for every player
	m_StackTime = m_StackTime or {}
	-- holds every stacker entity created
	m_Ents      = m_Ents      or {}
		
	--[[--------------------------------------------------------------------------
	-- 	GetEntCount( player, number )
	--]]--
	function GetEntCount( ply, default )
		return m_EntCount[ ply:SteamID() ] or default
	end
	--[[--------------------------------------------------------------------------
	-- 	SetEntCount( player, number )
	--]]--
	function SetEntCount( ply, num )
		m_EntCount[ ply:SteamID() ] = num
	end
	--[[--------------------------------------------------------------------------
	-- 	IncrementEntCount( player, number )
	--]]--
	function IncrementEntCount( ply, num )
		m_EntCount[ ply:SteamID() ] = GetEntCount( ply, 0 ) + (num or 1)
	end
	--[[--------------------------------------------------------------------------
	-- 	DecrementEntCount( player, number )
	--]]--
	function DecrementEntCount( ply, num )
		m_EntCount[ ply:SteamID() ] = ( m_EntCount[ ply:SteamID() ] and m_EntCount[ ply:SteamID() ] - (num or 1) ) or 0
	end
	
	--[[--------------------------------------------------------------------------
	-- 	SetLastStackTime( player, number )
	--]]--
	function SetLastStackTime( ply, num )
		m_StackTime[ ply:SteamID() ] = num
	end
	--[[--------------------------------------------------------------------------
	-- 	GetLastStackTime( player, number )
	--]]--
	function GetLastStackTime( ply, default )
		return m_StackTime[ ply:SteamID() ] or default
	end
	
	--[[--------------------------------------------------------------------------
	--	Initialize( string )
	--
	--	This should be called immediately after including this file so that the follow
	--	variables/functions can use the stacker tool's mode (i.e., the name of the file itself
	--	and what is subsequently used in all of the cvars).
	--]]--
	function Initialize( mode )
		mode = mode or "stacker_improved"
		
		--[[--------------------------------------------------------------------------
		--  Hook :: PlayerInitialSpawn
		
		--	Sets the newly connected player's total stacker ents to 0.
		--	See TOOL:IsExceedingMax() for more details
		--]]--
		hook.Add( "PlayerInitialSpawn", mode.."_set_ent_count", function( ply )
			m_EntCount[ ply:SteamID() ] = 0
		end )
		--[[--------------------------------------------------------------------------
		--  Hook :: PlayerDisconnected
		--
		--	Removes the player from the table when they disconnect (for sanitation).
		--]]--
		hook.Add( "PlayerDisconnected", mode.."_remove_ent_count", function( ply )
			m_EntCount[ ply:SteamID() ] = nil
		end )
		
		--[[--------------------------------------------------------------------------
		-- 	MarkEntity( player, entity, table )
		--
		--	Marks the entity as a stacker entity. This allows the entity to be 
		--	collision-checked in GM.ShouldCollide.
		--]]--
		function MarkEntity( ply, ent, data )
			m_Ents[ ent ] = true
			duplicator.StoreEntityModifier( ent, mode, { StackerEnt = true } )
			ent:SetCustomCollisionCheck( true )
			
			-- when the entity is removed, sanitize our internal m_Ents array
			ent:CallOnRemove( mode, function( ent )
				ClearEntity( ent )
			end )
		end
		--duplicator.RegisterEntityModifier( mode, MarkEntity )
		--[[--------------------------------------------------------------------------
		-- 	ClearEntity( entity )
		--
		--	Removes the entity from the internal m_Ents array for sanitation purposes.
		--	This is called when an entity is just about to be removed.
		--]]--
		function ClearEntity( ent )
			if ( m_Ents[ ent ] ) then m_Ents[ ent ] = nil end
		end
		
		--[[--------------------------------------------------------------------------
		-- 	CanUnfreeze( player, entity, physObject )
		--]]--
		function CanUnfreeze( ply, ent, phys )
			if ( m_Ents[ ent ] ) then print("nope") return false end
		end
		--hook.Add( "CanPlayerUnfreeze", mode, CanUnfreeze )
		--hook.Add( "PhysgunPickup",     mode, CanUnfreeze )
		--hook.Remove( "CanPlayerUnfreeze", mode )
		--hook.Remove( "PhysgunPickup",     mode )
		
		local cvarNoCollideAll
		local cvarNoCollide
		--[[--------------------------------------------------------------------------
		-- 	ShouldCollide( entity, entity )
		--]]--
		function ShouldCollide( a, b )
			if ( not cvarNoCollideAll ) then cvarNoCollideAll = GetConVar( mode.."_force_nocollide_all" ) end
			if ( not cvarNoCollide )    then cvarNoCollide    = GetConVar( mode.."_force_nocollide" )     end
			
			if ( cvarNoCollideAll:GetBool() ) then
				if ( m_Ents[ a ] ) then
					if not ( b:IsPlayer() or b:IsWorld() or b:IsNPC() or b:IsVehicle() ) then return false end
				elseif ( m_Ents[ b ] ) then
					if not ( a:IsPlayer() or a:IsWorld() or b:IsNPC() or b:IsVehicle() ) then return false end
				end
			elseif ( cvarNoCollide:GetBool() ) then
				if ( m_Ents[ a ] and m_Ents[ b ] ) then return false end
			end
		end
		--hook.Add( "ShouldCollide", mode, ShouldCollide )
		--hook.Remove( "ShouldCollide", mode )
	end
	
elseif ( CLIENT ) then
	
	-- the table below is used internally and should only generally be interfaced with
	-- via the functions declared afterward.
	-- basically treat it as private, since it is only public for auto-refresh compatibility
	
	m_Ghosts    = m_Ghosts    or {}
	m_LookingAt = m_LookingAt or nil
	m_LookedAt  = m_LookedAt  or nil
	
	--[[--------------------------------------------------------------------------
	-- 	GetGhosts()
	--]]--
	function GetGhosts()
		return m_Ghosts
	end
	--[[--------------------------------------------------------------------------
	-- 	SetGhosts( table )
	--]]--
	function SetGhosts( tbl )
		m_Ghosts = tbl
	end
	
	--[[--------------------------------------------------------------------------
	-- 	GetLookingAt()
	--]]--
	function GetLookingAt()
		return m_LookingAt
	end
	--[[--------------------------------------------------------------------------
	-- 	SetLookingAt( entity )
	--]]--
	function SetLookingAt( ent )
		m_LookingAt = ent
	end
	
	--[[--------------------------------------------------------------------------
	-- 	GetLookedAt()
	--]]--
	function GetLookedAt()
		return m_LookedAt
	end
	--[[--------------------------------------------------------------------------
	-- 	SetLookedAt( entity )
	--]]--
	function SetLookedAt( ent )
		m_LookedAt = ent
	end
	
	--[[--------------------------------------------------------------------------
	-- 	ReleaseGhosts()
	--	
	--	Attempts to remove all ghosted props in the stack. 
	--	This occurs when the player stops looking at a prop with the stacker tool equipped.
	--]]--
	function ReleaseGhosts()
		if ( #m_Ghosts == 0 ) then return end
		
		for i = 1, #m_Ghosts do
			if ( not IsValid( m_Ghosts[ i ] ) ) then continue end
			SafeRemoveEntityDelayed( m_Ghosts[ i ], 0 )
			m_Ghosts[ i ] = nil
		end
	end
	
	--[[--------------------------------------------------------------------------
	--	Initialize( string )
	--
	--	This should be called immediately after including this file so that the follow
	--	variables/functions can use the stacker tool's mode (i.e., the name of the file itself
	--	and what is subsequently used in all of the cvars).
	--]]--
	function Initialize( mode )
		mode = mode or "stacker_improved"
		
		SETTINGS_DEFAULT = {
			[mode.."_set_max_per_player"]    = "-1",
			[mode.."_set_max_per_stack"]     = "15",
			[mode.."_set_delay"]             = "0.5",
			[mode.."_set_max_offsetx"]       = "200",
			[mode.."_set_max_offsety"]       = "200",
			[mode.."_set_max_offsetz"]       = "200",
			[mode.."_set_force_freeze"]      = "0",
			[mode.."_set_force_weld"]        = "0",
			[mode.."_set_force_nocollide"]   = "0",
			[mode.."_set_force_stayinworld"] = "1",
		}
		
		SETTINGS_SANDBOX = {
			[mode.."_set_max_per_player"]    = "-1",
			[mode.."_set_max_per_stack"]     = "30",
			[mode.."_set_delay"]             = "0.5",
			[mode.."_set_max_offsetx"]       = "1000",
			[mode.."_set_max_offsety"]       = "1000",
			[mode.."_set_max_offsetz"]       = "1000",
			[mode.."_set_force_freeze"]      = "0",
			[mode.."_set_force_weld"]        = "0",
			[mode.."_set_force_nocollide"]   = "0",
			[mode.."_set_force_stayinworld"] = "0",
		}
		
		SETTINGS_DARKRP = {
			[mode.."_set_max_per_player"]    = "50",
			[mode.."_set_max_per_stack"]     = "5",
			[mode.."_set_delay"]             = "1",
			[mode.."_set_max_offsetx"]       = "200",
			[mode.."_set_max_offsety"]       = "200",
			[mode.."_set_max_offsetz"]       = "200",
			[mode.."_set_force_freeze"]      = "1",
			[mode.."_set_force_weld"]        = "0",
			[mode.."_set_force_nocollide"]   = "1",
			[mode.."_set_force_stayinworld"] = "1",
		}
		
		SETTINGS_SINGLEPLAYER = {
			[mode.."_set_max_per_player"]    = "-1",
			[mode.."_set_max_per_stack"]     = "100",
			[mode.."_set_delay"]             = "0",
			[mode.."_set_max_offsetx"]       = "10000",
			[mode.."_set_max_offsety"]       = "10000",
			[mode.."_set_max_offsetz"]       = "10000",
			[mode.."_set_force_freeze"]      = "0",
			[mode.."_set_force_weld"]        = "0",
			[mode.."_set_force_nocollide"]   = "0",
			[mode.."_set_force_stayinworld"] = "0",
		}
	end
	
end

--
-- The functions below are used both serverside and clientside for properly orienting
-- and spacing props in a stack
--

-- Lookup table that holds functions related to determining the direction of a stack
DirectionFunctions = {
	[MODE_WORLD] = {
		[DIRECTION_FRONT] = function() return VECTOR_FRONT end,
		[DIRECTION_BACK]  = function() return VECTOR_BACK  end,
		[DIRECTION_RIGHT] = function() return VECTOR_RIGHT end,
		[DIRECTION_LEFT]  = function() return VECTOR_LEFT  end,
		[DIRECTION_UP]    = function() return VECTOR_UP    end,
		[DIRECTION_DOWN]  = function() return VECTOR_DOWN  end,
	},
	
	[MODE_PROP]  = {
		[DIRECTION_FRONT] = function( angle ) return  angle:Forward() end,
		[DIRECTION_BACK]  = function( angle ) return -angle:Forward() end,
		[DIRECTION_RIGHT] = function( angle ) return  angle:Right()   end,
		[DIRECTION_LEFT]  = function( angle ) return -angle:Right()   end,
		[DIRECTION_UP]    = function( angle ) return  angle:Up()      end,
		[DIRECTION_DOWN]  = function( angle ) return -angle:Up()      end,
	}
}

-- Lookup table that holds functions related to determining the distance to offset each prop in a stack
-- before applying the client's actual x/y/z offset values
DistanceFunctions = {
	[DIRECTION_FRONT] = function( min, max ) return math.abs(max.x - min.x) end,
	[DIRECTION_BACK]  = function( min, max ) return math.abs(max.x - min.x) end,
	[DIRECTION_RIGHT] = function( min, max ) return math.abs(max.y - min.y) end,
	[DIRECTION_LEFT]  = function( min, max ) return math.abs(max.y - min.y) end,
	[DIRECTION_UP]    = function( min, max ) return math.abs(max.z - min.z) end,
	[DIRECTION_DOWN]  = function( min, max ) return math.abs(max.z - min.z) end,
}

-- Lookup table that holds functions related to determining the distance to offset each prop in a stack
-- based on the client's x/y/z offset values
OffsetFunctions = {
	[DIRECTION_FRONT] = function( angle, offset ) return ( angle:Forward() * offset.x) + ( angle:Up()      * offset.z) + ( angle:Right()   * offset.y) end,
	[DIRECTION_BACK]  = function( angle, offset ) return (-angle:Forward() * offset.x) + ( angle:Up()      * offset.z) + (-angle:Right()   * offset.y) end,
	[DIRECTION_RIGHT] = function( angle, offset ) return ( angle:Right()   * offset.x) + ( angle:Up()      * offset.z) + (-angle:Forward() * offset.y) end,
	[DIRECTION_LEFT]  = function( angle, offset ) return (-angle:Right()   * offset.x) + ( angle:Up()      * offset.z) + ( angle:Forward() * offset.y) end,
	[DIRECTION_UP]    = function( angle, offset ) return ( angle:Up()      * offset.x) + (-angle:Forward() * offset.z) + ( angle:Right()   * offset.y) end,
	[DIRECTION_DOWN]  = function( angle, offset ) return (-angle:Up()      * offset.x) + ( angle:Forward() * offset.z) + ( angle:Right()   * offset.y) end,
}

RotationFunctions = {
	[DIRECTION_FRONT] = function( angle ) return  angle:Right(),   angle:Up(),       angle:Forward() end,
	[DIRECTION_BACK]  = function( angle ) return -angle:Right(),   angle:Up(),      -angle:Forward() end,
	[DIRECTION_RIGHT] = function( angle ) return -angle:Forward(), angle:Up(),       angle:Right()   end,
	[DIRECTION_LEFT]  = function( angle ) return  angle:Forward(), angle:Up(),      -angle:Right()   end,
	[DIRECTION_UP]    = function( angle ) return -angle:Right(),   angle:Forward(),  angle:Up()      end,
	[DIRECTION_DOWN]  = function( angle ) return  angle:Right(),   angle:Forward(), -angle:Up()      end,
}

--[[--------------------------------------------------------------------------
-- 	GetDirection( number, number, angle )
--
--	Calculates the direction to point the entity to by depending on whether the stack is
--	created relative to the world or the original prop, and the direction to stack in.
--]]--
function GetDirection( stackMode, stackDir, angle )
	return DirectionFunctions[ stackMode ][ stackDir ]( angle )
end

--[[--------------------------------------------------------------------------
-- 	GetDistance( number, number, entity )
--
--	Calculates the space occupied by the entity depending on the stack direction.
--	This represents the number of units to offset the stack entities so they appear
--	directly in front of the previous entity (depending on direction).
--]]--
function GetDistance( stackMode, stackDir, ent )
	if ( stackMode == MODE_WORLD ) then
		return DistanceFunctions[ stackDir ]( ent:WorldSpaceAABB() )
	elseif ( stackMode == MODE_PROP ) then
		return DistanceFunctions[ stackDir ]( ent:OBBMins(), ent:OBBMaxs() )
	end
end

--[[--------------------------------------------------------------------------
-- 	GetOffset( number, number, angle, vector )
--
--	Calculates a direction vector used for offsetting a stacked entity based on the facing angle of the previous entity.
--	This function uses a lookup table for added optimization as opposed to an if-else block.
--]]--
function GetOffset( stackMode, stackDir, angle, offset )
	-- if stacking relative to the world, apply the magic offset fix to the correct direction
	if ( stackMode == MODE_WORLD ) then
		local direction = DirectionFunctions[ stackMode ][ stackDir ]()
			  direction = direction * MAGIC_OFFSET
		return offset + direction
	-- if stacking relative to the prop, apply the magic offset only to the forward (x) component of the vector
	elseif ( stackMode == MODE_PROP ) then
		local trueOffset = Vector()
		      trueOffset:Set( offset )
			  trueOffset.x = trueOffset.x + MAGIC_OFFSET
		return OffsetFunctions[ stackDir ]( angle, trueOffset )
	end
end

--[[--------------------------------------------------------------------------
-- 	RotateAngle( angle, angle )
--
--	Rotates the first angle by the second angle. This ensures proper rotation
--	along all three axes and prevents various problems related to simply adding
--	two angles together. The first angle is modified directly by refence, so this does not
--	return anything.
--]]--
function RotateAngle( stackMode, stackDir, angle, rotation )
	local axisPitch, axisYaw, axisRoll = RotationFunctions[ stackDir ]( angle )

	angle:RotateAroundAxis( axisPitch,  rotation.p )
	angle:RotateAroundAxis( axisYaw,   -rotation.y )
	angle:RotateAroundAxis( axisRoll,   rotation.r )
end]=])
A("addons/opti_wks_workshoplua/lua/","improvedstacker/localify.lua",[=[
--[[--------------------------------------------------------------------------
	Localify Module
	
	Author:
		Mista-Tea ([IJWTB] Thomas)
	
	License:
		The MIT License (MIT)

		Copyright (c) 2015 Mista-Tea

		Permission is hereby granted, free of charge, to any person obtaining a copy
		of this software and associated documentation files (the "Software"), to deal
		in the Software without restriction, including without limitation the rights
		to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
		copies of the Software, and to permit persons to whom the Software is
		furnished to do so, subject to the following conditions:

		The above copyright notice and this permission notice shall be included in all
		copies or substantial portions of the Software.

		THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
		IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
		FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
		AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
		LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
		OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
		SOFTWARE.
			
	Changelog:
----------------------------------------------------------------------------]]

--[[--------------------------------------------------------------------------
-- 	Namespace Tables
--------------------------------------------------------------------------]]--

module( "localify", package.seeall )

languages = {
	fr        = "French",
}

localizations = localizations or {
	fr        = {},
}

--[[--------------------------------------------------------------------------
-- 	Localized Functions & Variables
--------------------------------------------------------------------------]]--

local error = error
local include = include
local tostring = tostring
local GetConVar = GetConVar
local AddCSLuaFile = AddCSLuaFile

FALLBACK = FALLBACK or "fr"

--[[--------------------------------------------------------------------------
--	Namespace Functions
--------------------------------------------------------------------------]]--

--[[--------------------------------------------------------------------------
-- 	localify.Bind( string, string, string )
--
--	Binds the token <key> and localized phrase <value> to the given language <lang>.
--
--	Example: localify.Bind( "en", "#Hello", "Hello" )
--	Example: localify.Bind( "es", "#Hello", "Hola" )
--	Example: localify.Bind( "fr", "#Hello", "Bonjour" )
--]]--
function Bind( lang, key, value )
	if ( not IsValidLanguage( lang ) ) then error( "Invalid language provided ('"..tostring(lang).."')" ) return end
	
	localizations[ lang:lower() ][ key ] = value
end

--[[--------------------------------------------------------------------------
-- 	localify.Localize( string, string, boolean [optional] )
--
--	Returns the localized phrase associated with the token <key>.
--
--	If a language <lang> is provided, the phrase bound to that language will be returned.
--	If no language is provided, the language will default to the client or server's locale.
--	If a localized phrase is not found and (returnKey) is truthsy, the key will be returned.
--	If a localized phrase is not found and (returnKey) is falsey, the phrase associated with the fallback language (en' by default) will be returned, if any.
--	Otherwise, nil will be returned if no binding exists.
--
--	Example: local str = localify.Localize( "#Hello" )             -- Returns either the locale's binding or the default binding (if any)
--	Example: local str = localify.Localize( "#Hello", "es" )       -- Returns either a Spanish binding, the locale's binding, or the default binding (if any)
--	Example: local str = localify.Localize( "#Hello", "fr" )       -- Returns either a French  binding, the locale's binding, or the default binding (if any)
--	Example: local str = localify.Localize( "#Hello", "de", true ) -- Returns either a German  binding, the locale's binding, or the key
--	Example: local str = localify.Localize( "#Hello",  nil, true ) -- Returns either the locale's binding or the key
--]]--
function Localize( key, lang, returnKey )
	-- If for some reason the given language isn't valid (e.g. user set it themselves), show an
	-- error in console letting them know and try to use the fallback language.
	if ( lang and not IsValidLanguage( lang ) ) then
		ErrorNoHalt( "Invalid localify_language provided ('"..tostring(lang).."')\n" )
		lang = FALLBACK
	end
	
	local tbl = localizations[ (lang and lang:lower()) or GetLocale() ]

	return ( tbl and tbl[ key ] )                                             -- If there is a bind, return it
		or ( returnKey and key )                                              -- If there is no bind and we want to return the key on failure, return the key
		or ( localizations[ FALLBACK ] and localizations[ FALLBACK ][ key ] ) -- If there is a bind in the fallback language, return it
		or nil                                                                -- Otherwise return nil
end



--[[--------------------------------------------------------------------------
-- 	localify.AddLanguage( string, string )
--
--	Adds a non-GMod language <lang> with the given <name> to the table of valid languages.
--
--	Example: localify.AddLanguage( "zom", "Zombie" )
--	Example: localify.AddLanguage( "fil", "Filipino" )
--]]--
function AddLanguage( lang, name )
	if ( IsValidLanguage( lang ) ) then return end
	
	    languages[ lang:lower() ] = name
	localizations[ lang:lower() ] = {}
end

--[[--------------------------------------------------------------------------
-- 	localify.RemoveLanguage( string )
--
--	Removes a language <lang> from the table of valid languages.
--	If the removed language was the fallback language, "en" (English) will be
--	set as the new fallback language automatically.
--
--	Example: localify.RemoveLanguage( "zom" )
--	Example: localify.RemoveLanguage( "fil" )
--]]--
function RemoveLanguage( lang )
	if ( not IsValidLanguage( lang ) ) then return end
	
	    languages[ lang:lower() ] = nil
	localizations[ lang:lower() ] = nil
	
	if ( lang:lower() == FALLBACK ) then FALLBACK = "en" end
end

--[[--------------------------------------------------------------------------
-- 	localify.IsValidLanguage( string )
--
--	Checks if the language <lang> has been added to Localify.
--	Returns true if valid, false if invalid.
--
--	Example: localify.IsValidLanguage( "vi" ) -- Vietnamese is supported by default, so this is true
--	Example: localify.IsValidLanguage( "zz" ) -- false by default, unless manually added
--]]--
function IsValidLanguage( lang )
	return lang and languages[ lang:lower() ]
end

--[[--------------------------------------------------------------------------
-- 	localify.SetFallbackLanguage( string )
--
--	Sets the fallback language <lang> to use when a localized phrase is unavailable.
--	This is set to "en" (English) by default.
--
--	Example: localify.SetFallbackLanguage( "de" ) -- fallback language is now German
--]]--
function SetFallbackLanguage( lang )
	if ( not IsValidLanguage( lang ) ) then error( "Invalid language provided ('"..tostring(lang).."')" ) return end
	
	FALLBACK = lang:lower()
end



--[[--------------------------------------------------------------------------
-- 	localify.GetLocale( player [optional] )
--
--	If used clientside, this will return the passed player's <ply> Localify language setting.
--	If used serverside, this will return the client's Localify language setting.
--
--	Returns the fallback language if the cvar is empty.
--	The cvar holding this value is "gmod_language".
--]]--
function GetLocale( ply )
	return ( SERVER and ply and ply:GetInfo( "localify_language" ):lower() )
	    or ( GetConVarString( "localify_language" ) == "" and FALLBACK or GetConVarString( "localify_language" ):lower() )
end

--[[--------------------------------------------------------------------------
-- 	localify.GetLanguages()
--
--	Returns the table of valid languages and their associated names.
--]]--
function GetLanguages()
	return languages
end

--[[--------------------------------------------------------------------------
-- 	localify.GetLocalizations( string )
--
--	Gets the table of all phrases that have been bound to the passed language <lang>.
--
--	Returns the table of ALL phrases (indexed by language token) if no language <lang> is passed.
--  Returns an empty table if the language is valid but doesn't contain any bound phrases.
--	Returns nil if the language has not been added to Localify.
--
--	Example: localify.GetLocalizations()       -- returns bindings for every language
--	Example: localify.GetLocalizations( "en" ) -- returns all English bindings
--	Example: localify.GetLocalizations( "zz" ) -- returns nil by default
--]]--
function GetLocalizations( lang )
	return ( not lang and localizations ) or ( lang and localizations[ lang:lower() ] ) or nil
end

--[[--------------------------------------------------------------------------
-- 	localify.GetFallbackLanguage()
--
--	Returns the current fallback language ("en" by default).
--]]--
function GetFallbackLanguage()
	return FALLBACK
end



--[[--------------------------------------------------------------------------
-- 	localify.LoadSharedFile( string )
--
--	Loads a file <path> containing localization phrases onto the server and for connecting clients.
--]]--
function LoadSharedFile( path )
	include( path )
	if ( SERVER ) then AddCSLuaFile( path ) end
end

--[[--------------------------------------------------------------------------
-- 	localify.LoadServerFile( string )
--
--	Loads a file <path> containing localization phrases onto the server.
--]]--
function LoadServerFile( path )
	if ( CLIENT ) then return end
	include( path )
end

--[[--------------------------------------------------------------------------
-- 	localify.LoadClientFile( string )
--
--	Loads a file <path> containing localization phrases onto connecting clients.
--]]--
function LoadClientFile( path )
	if ( SERVER ) then AddCSLuaFile( path ) return end
	include( path )
end



if ( CLIENT ) then

	-- Create a client cvar that copies the gmod_language cvar so that we can retrieve it from
	-- the server with ply:GetInfo( "localify_language" )
	CreateClientConVar( "localify_language", GetConVarString( "gmod_language" ), false, true )

	-- Check for changes to the gmod_language cvar and replicate them to localify_language
	cvars.AddChangeCallback( "gmod_language", function( name, old, new )
		if ( not IsValidLanguage( new ) ) then return end
		
		RunConsoleCommand( "localify_language", new )
	end, "localify" )

end
]=])
A("addons/opti_wks_workshoplua/lua/","improvedstacker/localization.lua",[=[
--local prefix = "#tool."..debug.getinfo( 1, "S" ).source:match(".+[/?\\?](.+)%.lua").."."

local prefix = "#tool.stacker_improved."

localify.Bind( "fr",    prefix.."language_fr",    "Français" )

--[[--------------------------------------------------------------------------
-- French Localization
--------------------------------------------------------------------------]]--

-- Paramètres de l'outil
localify.Bind( "fr", prefix.."name",                     "Stacker - Amélioré" )
localify.Bind( "fr", prefix.."desc",                     "Empilez facilement les props dupliqués dans n'importe quelle direction" )
localify.Bind( "fr", prefix.."left",                     "Créer une pile" )
localify.Bind( "fr", prefix.."shift_left",               "Augmenter la taille des piles" )
localify.Bind( "fr", prefix.."right",                    "Créer un seul prop" )
localify.Bind( "fr", prefix.."shift_right",              "Diminuer la taille de la pile" )
localify.Bind( "fr", prefix.."reload",                   "Changer la direction de la pile" )
localify.Bind( "fr", "Undone_stacker_improved",          "Annuler le(s) prop(s) empilé(s)" )
-- Erreurs
localify.Bind( "fr", prefix.."error_blocked_by_server",  "Le serveur vous a empêché de modifier cette variable de console" )
localify.Bind( "fr", prefix.."error_not_admin",          "Vous devez être dans le groupe d'utilisateurs 'admin' pour modifier cette variable de console" )
localify.Bind( "fr", prefix.."error_invalid_argument",   "Vous devez entrer une valeur numérique valide" )
localify.Bind( "fr", prefix.."error_max_per_stack",      "Les props maximum qui peuvent être empilés à la fois sont limités à " )
localify.Bind( "fr", prefix.."error_too_quick",          "Vous utilisez l'empileur trop rapidement" )
localify.Bind( "fr", prefix.."error_max_per_player",     "Limite de l'empileur atteinte" )
localify.Bind( "fr", prefix.."error_not_in_world",       "Les props empilés doivent être engendrés dans le monde" )
localify.Bind( "fr", prefix.."error_max_constraints",    "Échec de la création de la contrainte, très probablement à court d'emplacements d'entité" )
-- Etiquettes
localify.Bind( "fr", prefix.."label_presets",            "Préréglages de l'empileur " )
localify.Bind( "fr", prefix.."label_relative",           "Pile relatif au: " )
localify.Bind( "fr", prefix.."label_direction",          "Direction: " )
localify.Bind( "fr", prefix.."label_count",              "Taille" )
localify.Bind( "fr", prefix.."label_reset_offsets",      "Effacer les décalages" )
localify.Bind( "fr", prefix.."label_reset_angles",       "Effacer les angles" )
localify.Bind( "fr", prefix.."label_show_settings",      "Afficher les paramètres" )
localify.Bind( "fr", prefix.."label_hide_settings",      "Masquer les paramètres" )
localify.Bind( "fr", prefix.."label_x",                  "X  (-derrière, +devant)" )
localify.Bind( "fr", prefix.."label_y",                  "Y  (-gauche, +droite)" )
localify.Bind( "fr", prefix.."label_z",                  "Z  (-bas, +haut)" )
localify.Bind( "fr", prefix.."label_pitch",              "Pitch  (-bas, +haut)" )
localify.Bind( "fr", prefix.."label_yaw",                "Yaw   (-gauche, +droite)" )
localify.Bind( "fr", prefix.."label_roll",               "Roll    (-gauche, +droite)" )
localify.Bind( "fr", prefix.."label_language",           "Langue: " )
localify.Bind( "fr", prefix.."label_credits",            "" )
localify.Bind( "fr", prefix.."label_max_per_stack",      "Taille" )
localify.Bind( "fr", prefix.."label_max_per_player",     "Props par joueur(s)" )
localify.Bind( "fr", prefix.."label_max_offsetx",        "Décalage X maximal" )
localify.Bind( "fr", prefix.."label_max_offsety",        "Décalage Y maximal" )
localify.Bind( "fr", prefix.."label_max_offsetz",        "Décalage Z maximal" )
localify.Bind( "fr", prefix.."label_delay",              "Délai" )
localify.Bind( "fr", prefix.."label_opacity",            "Opacité" )
-- Checkboxes
localify.Bind( "fr", prefix.."checkbox_freeze",          "Geler les props empilés" )
localify.Bind( "fr", prefix.."checkbox_weld",            "Souder les props empilés" )
localify.Bind( "fr", prefix.."checkbox_nocollide",       "No-Collide les props empilés avec les autres" )
localify.Bind( "fr", prefix.."checkbox_nocollide_all",   "No-Collide les props empilés avec TOUT" )
localify.Bind( "fr", prefix.."checkbox_use_shift_key",   "Changer la taille d'empilement avec SHIFT + clic gauche/droite" )
localify.Bind( "fr", prefix.."checkbox_relative",        "Pile par rapport à la nouvelle rotation" )
localify.Bind( "fr", prefix.."checkbox_material",        "Appliquer un matériaux" )
localify.Bind( "fr", prefix.."checkbox_color",           "Appliquer une couleur" )
localify.Bind( "fr", prefix.."checkbox_physprop",        "Appliquer une propriété physique" )
localify.Bind( "fr", prefix.."checkbox_ghost",           "Traverser tout les props dans l'empilement" )
localify.Bind( "fr", prefix.."checkbox_halo",            "Ajouter des halos aux props fantômes" )
localify.Bind( "fr", prefix.."checkbox_halo_color",      "Couleur du halo" )
localify.Bind( "fr", prefix.."checkbox_axis",            "Dessiner l'axe XYZ" )
localify.Bind( "fr", prefix.."checkbox_axis_labels",     "Dessiner des étiquettes d'axe XYZ" )
localify.Bind( "fr", prefix.."checkbox_axis_angles",     "Dessiner des angles d'axe XYZ" )
localify.Bind( "fr", prefix.."checkbox_stayinworld",     "Rester dans le monde" )
-- Comboboxes
localify.Bind( "fr", prefix.."combobox_world",           "Monde" )
localify.Bind( "fr", prefix.."combobox_prop",            "Prop" )
localify.Bind( "fr", prefix.."combobox_direction_up",    "Haut" )
localify.Bind( "fr", prefix.."combobox_direction_down",  "Bas" )
localify.Bind( "fr", prefix.."combobox_direction_front", "Devant" )
localify.Bind( "fr", prefix.."combobox_direction_back",  "Derrière" )
localify.Bind( "fr", prefix.."combobox_direction_right", "Droite" )
localify.Bind( "fr", prefix.."combobox_direction_left",  "Gauche" )
localify.Bind( "fr", prefix.."combobox_default",         "Défaut" )
localify.Bind( "fr", prefix.."combobox_sandbox",         "Sandbox" )
localify.Bind( "fr", prefix.."combobox_darkrp",          "DarkRP" )
localify.Bind( "fr", prefix.."combobox_singleplayer",    "Solo" )
-- HUD
localify.Bind( "fr", prefix.."hud_front",                "Devant" )
localify.Bind( "fr", prefix.."hud_right",                "Droite" )
localify.Bind( "fr", prefix.."hud_up",                   "Haut" )
-- Aide
localify.Bind( "fr", prefix.."help_max_per_player",      "Les props empilés sont limités à chaque joueur." )
localify.Bind( "fr", prefix.."help_max_per_stack",       "Maximum de props par pile (clic gauche)." )
localify.Bind( "fr", prefix.."help_delay",               "Délai (en secondes) entre chaque utilisation de l'Empileur (clic gauche / droit)" )
localify.Bind( "fr", prefix.."help_max_offsetx",         "Distance maximale entre les props empilés (axe X)." )
localify.Bind( "fr", prefix.."help_max_offsety",         "Distance maximale entre les props empilés (axe Y)." )
localify.Bind( "fr", prefix.."help_max_offsetz",         "Distance maximale entre les props empilés (axe Z)." )
localify.Bind( "fr", prefix.."help_freeze",              "Les props empilés sont congelés lorsqu'ils sont spawn." )
localify.Bind( "fr", prefix.."help_weld",                "Les props empilés sont soudés les uns aux autres lors du spawn." )
localify.Bind( "fr", prefix.."help_nocollide",           "Les props empilés ne vont pas entrer en collision avec d'autres props empilés." )
localify.Bind( "fr", prefix.."help_nocollide_all",       "Les props empilés n'entreront en collision avec rien d'autre que les joueurs, les PNJ, les véhicules et le monde." )
localify.Bind( "fr", prefix.."help_stayinworld",         "Empêche la création de props empilés à l'extérieur de la carte." )
-- Attentions
localify.Bind( "fr", prefix.."warning_max_per_player",   "Principalement pour les modes de jeu Roleplay. Pour les modes de jeu Sandbox, cela devrait généralement être illimité (-1)." )
localify.Bind( "fr", prefix.."warning_max_offsetx",      "Principalement pour les modes de jeu Roleplay. Ne modifiez pas à moins de savoir ce que vous faites." )
localify.Bind( "fr", prefix.."warning_max_offsety",      "Principalement pour les modes de jeu Roleplay. Ne modifiez pas à moins de savoir ce que vous faites." )
localify.Bind( "fr", prefix.."warning_max_offsetz",      "Principalement pour les modes de jeu Roleplay. Ne modifiez pas à moins de savoir ce que vous faites." )
localify.Bind( "fr", prefix.."warning_freeze",           "Pour DarkRP." )
localify.Bind( "fr", prefix.."warning_weld",             "Pour DarkRP." )
localify.Bind( "fr", prefix.."warning_nocollide",        "Pour DarkRP." )
localify.Bind( "fr", prefix.."warning_nocollide_all",    "NE PAS CHANGER PENDANT QUE LE SERVEUR FONCTIONNE. Cela utilise le crochet GM.ShouldCollide et est expérimental. Cela fonctionne et est garanti pour arrêter les plantages de Stacker, mais a besoin de plus de tests." )

]=])
A("addons/opti_wks_workshoplua/lua/","mateditor/sh_advmat_footsteps.lua",[=[
-- also used by language.add stuff in stools/advmat.lua
advMat_Table.stepOverrides = {
    none = { name = "None" },
    auto = { name = "Auto" },
    metal = { name = "Metal", snd = "SolidMetal.Step" },
    metalbox = { name = "Metal Box", snd = "Metal_Box.Step" },
    vent = { name = "Vent", snd = "MetalVent.Step" },
    grate = { name = "Grate", snd = "MetalGrate.Step" },
    ladder = { name = "Ladder", snd = "Ladder.Step" },
    weapon = { name = "Weapon", snd = "weapon.Step" },
    grenade = { name = "Grenade", snd = "Grenade.Step" },
    chainlink = { name = "Chain Link", snd = "ChainLink.Step" },

    snow = { name = "Snow", snd = "Snow.Step" },
    dirt = { name = "Dirt", snd = "Dirt.Step" },
    sand = { name = "Sand", snd = "Sand.Step" },
    grass = { name = "Grass", snd = "Grass.Step" },
    gravel = { name = "Gravel", snd = "Gravel.Step" },

    mud = { name = "Mud", snd = "Mud.Step" },
    slime = { name = "Slime", snd = "SlipperySlime.Step" },

    water = { name = "Water", snd = "Water.Step" },
    wade = { name = "Water ( Wade )", snd = "Wade.Step" },

    flesh = { name = "Flesh", snd = "Flesh.Step" },
    -- funny one
    fleshsquish = { name = "Flesh ( Squishy )", snd = "Flesh_Bloody.ImpactHard" },

    concrete = { name = "Concrete", snd = "Concrete.Step" },
    tile = { name = "Tile", snd = "Tile.Step" },
    glass = { name = "Glass", snd = "Glass.Step" },
    drywall = { name = "Drywall", snd = "drywall.Step" },
    celingtile = { name = "Ceiling Tile", snd = "ceiling_tile.Step" },
    glassbottle = { name = "Glass Bottle", snd = "GlassBottle.Step" },

    rubber = { name = "Rubber", snd = "Rubber.Step" },
    cardboard = { name = "Cardboard", snd = "Cardboard.Step" },
    plasticbox = { name = "Plastic Box", snd = "Plastic_Box.Step" },
    plasticbarrel = { name = "Plastic Barrel", snd = "Plastic_Barrel.Step" },

    wood = { name = "Wood", snd = "Wood.Step" },
    woodbox = { name = "Wood Box", snd = "Wood_Box.Step", },
    woodcrate = { name = "Wood Crate", snd = "Wood_Crate.Step" },
    woodpanel = { name = "Wood Panel", snd = "Wood_Panel.Step" },
}

-- best code ever written!
-- PlayerFootstep does not exist on client, in singleplayer!
local singlePlayer = game.SinglePlayer()

if singlePlayer then
    if not SERVER then return end
else
    if not CLIENT then return end
end

local string_find = string.find
local math_random = math.random
local istable = istable
local IsValid = IsValid
local CLIENT = CLIENT

local entsMeta = FindMetaTable( "Entity" )
local GetGroundEntity = entsMeta.GetGroundEntity
local GetGlobalBool = GetGlobalBool


local var = CreateClientConVar( "advmat_cl_overridefootsteps", "1", true, false, "Should player footsteps match the advanced material of the prop they're stepping on?" )
local enabledBool = var:GetBool()
cvars.AddChangeCallback( "advmat_cl_overridefootsteps", function( _, _, new )
    enabledBool = tobool( new )
end, "advmat_cachebool" )

local cachedNames = {}

-- backup sounds, using noise textures
local noiseSounds = {
    concrete = "Concrete.Step",
    plaster = "drywall.Step",
    metal = "SolidMetal.Step",
    wood = "Wood_Panel.Step",
    rock = "Concrete.Step",
}

local oldGroundEnt

local function getGroundEntMatData( ply )
    -- this will never work for other players
    -- other players dont have ground ents on client
    -- thankfully if they're on props they don't play step sounds by default, so this mirrors base behaviour
    if CLIENT and ply ~= LocalPlayer() then return end

    local groundEnt = GetGroundEntity( ply )
    local wasGrace

    if not IsValid( groundEnt ) then
        -- jumping hacks.....
        if not oldGroundEnt then return end
        groundEnt = oldGroundEnt
        oldGroundEnt = nil
        wasGrace = true
    end

    local data = groundEnt.MaterialData
    if not data then return end

    if not wasGrace then
        oldGroundEnt = groundEnt
    end

    return data
end

-- jumping hack
hook.Add( "OnPlayerHitGround", "advmat_footsteps", function( ply )
    if not enabledBool then return end
    getGroundEntMatData( ply )

end )

local infLoop

hook.Add( "PlayerFootstep", "advmat_footsteps", function( ply, _, foot, _, volume, _ )
    if not enabledBool then return end
    if not GetGlobalBool( "advmat_sv_overridefootsteps", false ) then return end
    if infLoop then return end

    local data = getGroundEntMatData( ply )
    if not data then return end

    local theSound
    local override = data.StepOverride
    local texture = data.texture

    -- find the sound!
    if override then
        if override == "none" then return end
        if override ~= "auto" then
            theSound = advMat_Table.stepOverrides[override].snd
        end
    end

    -- find sound from texture?
    if not theSound and texture then
        -- we already checked, no sound
        if data.NoFallbackFootstepSound then return end
        -- find footstep from the material's texture, then cache it in the ent's MaterialData, this way stepsound is wiped for new materials
        local cachedSound = data.CachedFootstepSound
        if cachedSound then
            theSound = cachedSound
        else
            for needle, currOverride in pairs( advMat_Table.stepOverrides ) do
                if string_find( texture, needle ) then
                    theSound = currOverride.snd
                    data.CachedFootstepSound = theSound
                    break
                end
            end
            if not theSound then
                -- no sound
                data.NoFallbackFootstepSound = true
            end
        end
    end

    -- okay find sound from the noise texture?
    if not theSound and data.UseNoise >= 1 and data.NoiseSetting then
        theSound = noiseSounds[ data.NoiseSetting ]
    end

    if not theSound then return end


    if string_find( theSound, "Step" ) then
        local footStr = "Left"
        if foot >= 1 then
            footStr = "Right"
        end

        theSound = theSound .. footStr
    end

    -- shenanigans
    -- needed because the alternative, EmitSound(ing) the raw sound property, needed the "change volume" soundflag, which didn't play sounds on some steps, for seemingly no reason
    local realPath = cachedNames[theSound]
    if not realPath then
        realPath = sound.GetProperties( theSound ).sound
        cachedNames[theSound] = realPath
    end

    if istable( realPath ) then
        realPath = realPath[math_random( 1, #realPath )]
    end

    ply:EmitSound( realPath, 65, 100, volume, CHAN_BODY )

    return true
end )
]=])
A("addons/opti_wks_workshoplua/lua/","mateditor/sh_mateditor.lua",[=[
if SERVER then
	util.AddNetworkString( "AdvMatMaterialize" )
	util.AddNetworkString( "AdvMatDematerialize" )
	util.AddNetworkString( "AdvMatInit" )
	util.AddNetworkString( "AdvMatSync" )
end

local enabledVar = CreateConVar( "advmat_sv_overridefootsteps", "1", { FCVAR_ARCHIVE }, "Enables/disables the advmat clientside footstep sound system." )
SetGlobalBool( "advmat_sv_overridefootsteps", enabledVar:GetBool() )
cvars.AddChangeCallback( "advmat_sv_overridefootsteps", function( _, _, new )
	SetGlobalBool( "advmat_sv_overridefootsteps", tobool( new ) )
end, "advmat_cachebool" )

local IsValid = IsValid

advMat_Table.DetailTranslations = {
	concrete = "detail/noise_detail_01",
	plaster = "detail/plaster_detail_01",
	metal = "detail/metal_detail_01",
	wood = "detail/wood_detail_01",
	rock = "detail/rock_detail_01",
}

-- cache of built "UID"s so mats with the same stuff don't build twice 
advMat_Table.stored = advMat_Table.stored or {}

function advMat_Table:ResetAdvMaterial( ent )
	if ent.MaterialData then
		ent.MaterialData = nil
	end

	if SERVER then
		duplicator.ClearEntityModifier( ent, "material" )
		duplicator.ClearEntityModifier( ent, "MaterialData" )
	end

	ent:SetMaterial( "" )
end

function advMat_Table:ValidateAdvmatData( data )
	local useNoise = data.UseNoise
	if isbool( useNoise ) then
		if useNoise then
			useNoise = 1
		else
			useNoise = 0
		end
	end

	local noiseSetting = data.NoiseSetting
	local oldTexture = data.NoiseTexture
	if oldTexture then
		for setting, translation in pairs( advMat_Table.DetailTranslations ) do
			if translation == oldTexture then
				noiseSetting = setting
				break
			end
		end
	end

	-- 22/12/2026 : ces deux valeurs viennent du joueur, une valeur inconnue faisait des
	-- erreurs chez tout le monde (materiau, bruits de pas)
	local alphaType = tonumber( data.AlphaType ) or 0
	if alphaType ~= 1 and alphaType ~= 2 and alphaType ~= 3 then alphaType = 0 end

	local stepOverride = data.StepOverride or "auto"
	if advMat_Table.stepOverrides and not advMat_Table.stepOverrides[stepOverride] then stepOverride = "auto" end

	local dataValid = {
		texture = data.texture:lower() or "",
		ScaleX = data.ScaleX or 1,
		ScaleY = data.ScaleY or 1,
		OffsetX = data.OffsetX or 0,
		OffsetY = data.OffsetY or 0,
		ROffset = data.ROffset or data.Rotate or 0, -- data.Rotate, catch advmat 2 rotation
		UseBump = data.UseBump or 1,
		UseNoise = useNoise or 0,
		NoiseSetting = noiseSetting or "",
		StepOverride = stepOverride,
		NoiseScaleX = data.NoiseScaleX or 1,
		NoiseScaleY = data.NoiseScaleY or 1,
		NoiseOffsetX = data.NoiseOffsetX or 0,
		NoiseOffsetY = data.NoiseOffsetY or 0,
		NoiseROffset = data.NoiseROffset or 0,
		AlphaType = alphaType,
	}
	return dataValid

end

function advMat_Table:GetMaterialPathId( data )
	local dataValid = self:ValidateAdvmatData( data )

	local texture = string.Trim( dataValid.texture )
	local uid = texture .. "+" .. dataValid.ScaleX .. "+" .. dataValid.ScaleY .. "+" .. dataValid.OffsetX .. "+" .. dataValid.OffsetY .. "+" .. dataValid.ROffset .. "+" .. dataValid.AlphaType

	if dataValid.UseNoise > 0 then
		uid = uid .. "+" .. dataValid.NoiseSetting .. "+" .. dataValid.NoiseScaleX .. "+" .. dataValid.NoiseScaleY .. "+" .. dataValid.NoiseOffsetX .. "+" .. dataValid.NoiseOffsetY .. "+" .. dataValid.NoiseROffset
	end

	if dataValid.UseBump > 0 then
		uid = uid .. "+" .. dataValid.UseBump
	end

	uid = uid:gsub( "%.", "-" )

	return uid, dataValid
end

function advMat_Table:GetStored()
	return self.stored
end

-- indexes are 1 2 3 to catch advmat 2'ed props.
local alphaTypes = {
	[1] = "$alphatest",
	[2] = "$vertexalpha",
	[3] = "$translucent"
}

function advMat_Table:Set( ent, texture, data )
	if not IsValid( ent ) then return end
	data.texture = texture

	if SERVER then
		self:ResetAdvMaterial( ent )
		ent:SetNW2String( "AdvMaterialCRC", util.CRC( tostring( {} ) ) )

		if data.texture == nil or data.texture == "" then
			return
		end

		local uid, dataValid = self:GetMaterialPathId( data )
		ent.MaterialData = dataValid
		duplicator.StoreEntityModifier( ent, "MaterialData", ent.MaterialData )
		duplicator.ClearEntityModifier( ent, "material" )

		timer.Simple( 0, function() -- fix for submaterial tool conflict
			if not IsValid( ent ) then return end
			ent:SetMaterial( "!" .. uid )
		end )
	else
		-- wipe old material
		self:ResetAdvMaterial( ent )

		data = data or {}

		if data.texture == nil or data.texture == "" then
			return
		end

		local uid, dataV = self:GetMaterialPathId( data )

		if not self.stored[uid] then
			local tempMat = Material( dataV.texture )

			local matTable = {
				["$basetexture"] = tempMat:GetName(),
				["$vertexcolor"] = 1
			}

			local iTexture = tempMat:GetTexture( "$basetexture" )
			if not iTexture then return end

			if dataV.AlphaType > 0 then
				matTable[alphaTypes[dataV.AlphaType]] = 1
			end

			for index, currData in pairs( dataV ) do
				if ( index:sub( 1, 1 ) == "$" ) then
					matTable[k] = currData
				end
			end

			if dataV.UseNoise > 0 and advMat_Table.DetailTranslations[dataV.NoiseSetting] then
				matTable["$detail"] = advMat_Table.DetailTranslations[dataV.NoiseSetting]
			end

			local matrix = Matrix()
			matrix:Scale( Vector( 1 / dataV.ScaleX, 1 / dataV.ScaleY, 1 ) )
			matrix:Translate( Vector( dataV.OffsetX, dataV.OffsetY, 0 ) )
			matrix:Rotate( Angle( 0, dataV.ROffset, 0 ) )

			local noiseMatrix = Matrix()
			noiseMatrix:Scale( Vector( 1 / dataV.NoiseScaleX, 1 / dataV.NoiseScaleY, 1 ) )
			noiseMatrix:Translate( Vector( dataV.NoiseOffsetX, dataV.NoiseOffsetY, 0 ) )
			noiseMatrix:Rotate( Angle( 0, dataV.NoiseROffset, 0 ) )

			self.stored[uid] = CreateMaterial( uid, "VertexLitGeneric", matTable )
			self.stored[uid]:SetTexture( "$basetexture", iTexture )
			self.stored[uid]:SetMatrix( "$basetexturetransform", matrix )
			self.stored[uid]:SetMatrix( "$detailtexturetransform", noiseMatrix )

			local bumpTex = tempMat:GetTexture( "$bumpmap" )
			if bumpTex and dataV.UseBump > 0 then
				self.stored[uid]:SetTexture( "$bumpmap", bumpTex )
				self.stored[uid]:SetMatrix( "$bumptransform", matrix )
			else
				self.stored[uid]:SetUndefined( "$bumpmap" )
			end
		end

		ent.MaterialData = dataV

		ent:SetMaterial( "!" .. uid )
	end
end

local requestQueueBatchSize = 50
local bitSize = 17
local divisor = 100

if CLIENT then
	local function readDecimal()
		return net.ReadInt( bitSize ) / divisor
	end

	net.Receive( "AdvMatMaterialize", function()
		local ent = net.ReadEntity()
		if not IsValid( ent ) then return end

		local texture = net.ReadString()
		local data = {
			texture = texture,
			AlphaType = net.ReadUInt( 3 ),
			NoiseOffsetX = readDecimal(),
			NoiseOffsetY = readDecimal(),
			NoiseROffset = readDecimal(),
			NoiseScaleX = readDecimal(),
			NoiseScaleY = readDecimal(),
			NoiseSetting = net.ReadString(),
			OffsetX = readDecimal(),
			OffsetY = readDecimal(),
			ROffset = readDecimal(),
			ScaleX = readDecimal(),
			ScaleY = readDecimal(),
			StepOverride = net.ReadString(),
			UseBump = net.ReadBool() and 1 or 0,
			UseNoise = net.ReadBool() and 1 or 0,
		}

		advMat_Table:Set( ent, texture, data )
	end )

	net.Receive( "AdvMatDematerialize", function()
		local ent = net.ReadEntity()
		if not IsValid( ent ) then return end
		advMat_Table:ResetAdvMaterial( ent )
	end )

	local requestQueue = {}

	local function sendRequestQueue()
		net.Start( "AdvMatSync" )
		for _, netEnt in ipairs( requestQueue ) do
			net.WriteBit( true )
			net.WriteEntity( netEnt )
		end
		net.SendToServer()

		requestQueue = {}
	end

	hook.Add( "EntityNetworkedVarChanged", "AdvMatSync", function( ent, name, old, new )
		if name ~= "AdvMaterialCRC" then return end
		if old == new then return end

		table.insert( requestQueue, ent )

		if #requestQueue >= requestQueueBatchSize then
			sendRequestQueue()
			return
		end

		timer.Create( "AdvMatSyncTimer", 0.05, 1, sendRequestQueue )
	end )
else
	local function writeDecimal( num )
		local mult = math.floor( math.Round( num * divisor ) )
		net.WriteInt( mult, bitSize )
	end

	function advMat_Table:Sync( ent, ply )
		local data = ent.MaterialData

		if data then
			net.Start( "AdvMatMaterialize" )
			net.WriteEntity( ent )
			net.WriteString( data.texture )
			net.WriteUInt( data.AlphaType, 3 )
			writeDecimal( data.NoiseOffsetX )
			writeDecimal( data.NoiseOffsetY )
			writeDecimal( data.NoiseROffset )
			writeDecimal( data.NoiseScaleX )
			writeDecimal( data.NoiseScaleY )
			net.WriteString( data.NoiseSetting )
			writeDecimal( data.OffsetX )
			writeDecimal( data.OffsetY )
			writeDecimal( data.ROffset )
			writeDecimal( data.ScaleX )
			writeDecimal( data.ScaleY )
			net.WriteString( data.StepOverride )
			net.WriteBool( data.UseBump > 0 )
			net.WriteBool( data.UseNoise > 0 )
			net.Send( ply )
		else
			net.Start( "AdvMatDematerialize" )
			net.WriteEntity( ent )
			net.Send( ply )
		end
	end

	local syncTable = {}
	local sendCount = 0
	local wait = 0

	local function runSync()
		if table.IsEmpty( syncTable ) then
			timer.Remove( "AdvMatSyncTimer" )
			return
		end

		if wait > CurTime() then return end

		for ply, entTable in pairs( syncTable ) do
			if IsValid( ply ) and not table.IsEmpty( entTable ) then
				for i, ent in pairs( entTable ) do
					entTable[i] = nil -- avant le return : le 50e partait deux fois

					if IsValid( ent ) then
						advMat_Table:Sync( ent, ply )
						sendCount = sendCount + 1
					end

					if sendCount >= requestQueueBatchSize then
						sendCount = 0
						return
					end
				end
			else
				syncTable[ply] = nil
			end
		end
	end

	local function createSyncTimer()
		if timer.Exists( "AdvMatSyncTimer" ) then return end -- le recreer repoussait l'envoi
		timer.Create( "AdvMatSyncTimer", 0.1, 0, runSync )
	end

	-- Per-player cooldown so a client cannot spam AdvMatSync to keep the server
	-- busy queuing + re-sending material data every packet.
	-- SUNSET 22/12/2026 : meme debit moyen (4 lots/s), mais 20 lots a la suite passent : a
	-- l'arrivee le client en envoie plusieurs d'affilee, et ces props restaient sans materiau
	local syncWindows = setmetatable( {}, { __mode = "k" } )

	net.Receive( "AdvMatSync", function( _, ply )
		if not IsValid( ply ) then return end

		local now = CurTime()
		local window = syncWindows[ply]
		if not window or window.ends <= now then
			window = { ends = now + 5, count = 0 }
			syncWindows[ply] = window
		end
		if window.count >= 20 then return end
		window.count = window.count + 1

		local requestQueue = {}

		for _ = 1, requestQueueBatchSize do
			if not net.ReadBit() then break end
			table.insert( requestQueue, net.ReadEntity() )
		end

		for _, ent in ipairs( requestQueue ) do
			if IsValid( ent ) then
				syncTable[ply] = syncTable[ply] or {}
				table.insert( syncTable[ply], ent )

				createSyncTimer()
			end
		end
	end )

	hook.Add( "LoadGModSave", "advmat_reborn_waitaftersaveload", function() -- even less chance of client 0 overload reliable buffer
		wait = CurTime() + 1

	end )

end

duplicator.RegisterEntityModifier( "MaterialData", function( _, entity, data )
	advMat_Table:Set( entity, data.texture, data )
end )
]=])
A("addons/opti_wks_workshoplua/lua/","sitanywhere/client/sit.lua",[=[
local TAG = "SitAny_"
local useAlt = CreateClientConVar("sitting_use_walk", "1.00", true, true, "Makes sitting require the use of walk, disable this to sit simply by using use", 0, 1)
local forceBinds = CreateClientConVar("sitting_force_left_alt", "0", true, true, "Forces left alt to always act as a walk key for sitting", 0, 1)
local SittingNoAltServer = CreateConVar("sitting_force_no_walk", "0", {FCVAR_NOTIFY, FCVAR_ARCHIVE, FCVAR_REPLICATED}, "Disables the need for using walk to sit anywhere on the server", 0, 1)

CreateClientConVar("sitting_allow_on_me", "1.00", true, true, "Allows people to sit on you", 0, 1)

local function ShouldSit(ply)
	return hook.Run("ShouldSit", ply)
end

local arrow, drawScale, traceDist = Material("widgets/arrow.png"), 0.1, 20
local traceScaled = traceDist / drawScale

local function StartSit(trace)
	local wantedAng = nil
	local cancelled = false
	local start = CurTime()
	local ply = LocalPlayer()

	hook.Add("PostDrawOpaqueRenderables", TAG .. "PostDrawOpaqueRenderables", function(depth, skybox)
		if CurTime() - start <= 0.25 then return end
		if trace.StartPos:Distance(ply:EyePos()) > 10 then
			cancelled, wantedAng = true, nil
			hook.Remove("PostDrawOpaqueRenderables", TAG .. "PostDrawOpaqueRenderables")
			return
		end

		local vec = util.IntersectRayWithPlane(ply:EyePos(), ply:EyeAngles():Forward(), trace.HitPos, Vector(0, 0, 1))
		if not vec then
			return
		end

		local posOnPlane = WorldToLocal(vec, Angle(0, 90, 0), trace.HitPos, Angle(0, 0, 0))
		local testVec = posOnPlane:GetNormal() * traceScaled
		local currentAng = (trace.HitPos - vec):Angle()
		wantedAng = currentAng

		if posOnPlane:Length() < 2 then
			wantedAng = nil
			return
		end

		if wantedAng then
			local goodSit = SitAnywhere.CheckValidAngForSit(trace.HitPos, trace.HitNormal:Angle(), wantedAng.y)
			if not goodSit then wantedAng = nil end
			cam.Start3D2D(trace.HitPos + Vector(0, 0, 1), Angle(0, 0, 0), drawScale)
				surface.SetDrawColor(goodSit and Color(255, 255, 255, 255) or Color(255, 0, 0, 255))
				surface.SetMaterial(arrow)
				surface.DrawTexturedRectRotated(testVec.x * 0.5, testVec.y * -0.5, 2 / drawScale, traceScaled, currentAng.y + 90)
			cam.End3D2D()
		end
	end)

	return function()
		hook.Remove("PostDrawOpaqueRenderables", TAG .. "PostDrawOpaqueRenderables")
		if cancelled then return end

		if CurTime() - start < 0.25 then
			RunConsoleCommand("sit")
			return
		end

		if wantedAng then
			net.Start("SitAnywhere")
				net.WriteInt(SitAnywhere.NET.SitWantedAng, 4)
				net.WriteFloat(wantedAng.y)
				net.WriteVector(trace.StartPos)
				net.WriteVector(trace.Normal)
			net.SendToServer()
			wantedAng = nil
		end
	end
end

local function DoSit(trace)
	if not trace.Hit then return end

	local surfaceAng = trace.HitNormal:Angle() + Angle(-270, 0, 0)

	local playerTrace = not trace.HitWorld and IsValid(trace.Entity) and trace.Entity:IsPlayer()

	local goodSit = SitAnywhere.GetAreaProfile(trace.HitPos + Vector(0, 0, 0.1), 24, true)
	if math.abs(surfaceAng.pitch) >= 15 or not goodSit or playerTrace then
		RunConsoleCommand"sit"
		return
	end

	local valid = SitAnywhere.ValidSitTrace(LocalPlayer(), trace)
	if not valid then
		return
	end

	return StartSit(trace)
end

local currSit
concommand.Add("+sit", function(ply, cmd, args)
	if currSit then return end
	if not IsValid(ply) or not ply.GetEyeTrace then return end
	currSit = DoSit(ply:GetEyeTrace())
end)

concommand.Add("-sit", function(ply, cmd, args)
	if currSit then
		currSit()
		currSit = nil
	end
end)


hook.Add("KeyPress", TAG .. "KeyPress", function(ply, key)
	if not IsFirstTimePredicted() and not game.SinglePlayer() then return end
	if currSit then return end

	if key ~= IN_USE then return end
	local good = not useAlt:GetBool()
	local alwaysSit = ShouldSit(ply)

	if forceBinds:GetBool() then
		if useAlt:GetBool() and input.IsKeyDown(KEY_LALT) then
			good = true
		end
	else
		if useAlt:GetBool() and ply:KeyDown(IN_WALK) then
			good = true
		end
	end

	if SittingNoAltServer:GetBool() then
		good = true
	end

	if alwaysSit == true then
		good = true
	elseif alwaysSit == false then
		good = false
	end

	if not good then return end
	local trace = LocalPlayer():GetEyeTrace()

	if trace.Hit then
		currSit = DoSit(trace)
		hook.Add("KeyRelease", TAG .. "KeyRelease", function(releasePly, releaseKey)
			if not IsFirstTimePredicted() and not game.SinglePlayer() then return end
			if ply ~= releasePly or releaseKey ~= IN_USE then return end
			hook.Remove("KeyRelease", TAG .. "KeyRelease")
			if not currSit then return end

			currSit()
			currSit = nil
		end)
	end
end)]=])
A("addons/opti_wks_workshoplua/lua/","sitanywhere/ground_sit.lua",[=[
SitAnywhere = SitAnywhere or {}
SitAnywhere.GroundSit = true
local TAG = "SitAnyG_"

-- SUNSET PERF 29/10/2026 : capture du 28/10 20h42 (85 joueurs) : SetupMove ci-dessous
-- 0,053 ms/tick cote serveur (chaque commande de chaque joueur), pour un GetNWBool
-- presque toujours faux. Cote serveur, le NWBool TAG ("assis par terre") est
-- recopie dans SitAnywhere.tAssisSol a chaque ecriture (seul ce fichier l'ecrit) :
-- les joueurs debout sortent sur une lecture de table. Cote client, inchange (il
-- recoit le NWBool du serveur). Meme mouvement des deux cotes.
local tAssis
if SERVER then
	SitAnywhere.tAssisSol = SitAnywhere.tAssisSol or setmetatable({}, { __mode = "k" })
	tAssis = SitAnywhere.tAssisSol
	for _, p in ipairs(player.GetAll()) do tAssis[p] = p:GetNWBool(TAG) or nil end -- lua refresh
end

local function setAssis(ply, b)
	ply:SetNWBool(TAG, b)
	if tAssis then tAssis[ply] = b or nil end
end

hook.Add("SetupMove", TAG .. "SetupMove", function(ply, mv)
	if tAssis then
		if not tAssis[ply] then return end
	elseif not ply:GetNWBool(TAG) then
		return
	end

	local butts = mv:GetButtons()

	local getUp = bit.band(butts, IN_JUMP) == IN_JUMP or ply:GetMoveType() ~= MOVETYPE_WALK or ply:InVehicle() or not ply:Alive()

	if getUp then
		setAssis(ply, false)
	end

	local move = bit.band(butts, IN_DUCK) == IN_DUCK

	butts = bit.bxor(bit.bor(butts, bit.bor(IN_JUMP, IN_DUCK)), IN_JUMP)

	if move then
		butts =  bit.bxor(bit.bor(bit.bor(butts, IN_WALK), IN_SPEED), IN_SPEED)

		mv:SetButtons(butts)
		return
	end

	mv:SetButtons(butts)
	mv:SetSideSpeed(0)
	mv:SetForwardSpeed(0)
	mv:SetUpSpeed(0)
end)

hook.Add("CalcMainActivity", TAG .. "CalcMainActivity", function(ply, vel)
	local seq = ply:LookupSequence("pose_ducking_02")
	if ply:GetNWBool(TAG) and seq and vel:Length2DSqr() < 1 then
		return ACT_MP_SWIM, seq
	else
		return
	end
end)


if SERVER then
	local AllowGroundSit = CreateConVar("sitting_allow_ground_sit", "1", {FCVAR_ARCHIVE}, "Allows people to sit on the ground on your server", 0, 1)
	hook.Add("HandleSit", "GroundSit", function(ply, dists, EyeTrace)
		if #dists == 0 and ply:GetInfoNum("sitting_ground_sit", 1) == 1 and AllowGroundSit:GetBool() and ply:EyeAngles().p > 80 then
			local t = hook.Run("OnGroundSit", ply, EyeTrace)
			if t == false then
				return
			end

			if not ply:GetNWBool(TAG) then
				setAssis(ply, true)
				ply.LastSit = CurTime() + 1
				return true
			end
		end
	end)

	concommand.Add("ground_sit", function(ply)
		if AllowGroundSit:GetBool() and (not ply.LastSit or ply.LastSit < CurTime()) then
			setAssis(ply, not ply:GetNWBool(TAG))
			ply.LastSit = CurTime() + 1
		end
	end)
else
	CreateClientConVar("sitting_ground_sit", "1.00", true, true, "Toggles the ability for you to sit on the ground", 0, 1)
end
]=])
A("addons/opti_wks_workshoplua/lua/","sitanywhere/helpers.lua",[=[
SitAnywhere = SitAnywhere or {}
SitAnywhere.NET = {
	["SitWantedAng"] = 0,
	["SitRequestExit"] = 1,
}

SitAnywhere.ClassBlacklist = {
	["gmod_wire_keyboard"] = true,
	["prop_combine_ball"] = true
}

SitAnywhere.DoNotParent = {
	["yava_chunk"] = true
}
SitAnywhere.ModelBlacklist = {
}

local EMETA = FindMetaTable"Entity"

function SitAnywhere.GetAreaProfile(pos, resolution, simple)
	local filter = player.GetAll()
	local dists = {}
	local distsang = {}
	local ang_smallest_hori = nil
	local smallest_hori = 90000
	local angPerIt = (360 / resolution)
	for I = 0, 360, angPerIt do
		local rad = math.rad(I)
		local dir = Vector(math.cos(rad), math.sin(rad), 0)
		local trace = util.QuickTrace(pos + dir * 20 + Vector(0,0,5), Vector(0,0,-15000), filter)
		trace.HorizontalTrace = util.QuickTrace(pos + Vector(0,0,5), dir * 1000, filter)
		trace.Distance  =  trace.StartPos:Distance(trace.HitPos)
		trace.Distance2 = trace.HorizontalTrace.StartPos:Distance(trace.HorizontalTrace.HitPos)
		trace.ang = I

		if (not trace.Hit or trace.Distance > 14) and (not trace.HorizontalTrace.Hit or trace.Distance2 > 20) then
			if simple then return true end
			table.insert(dists, trace)
		end
		if trace.Distance2 < smallest_hori and (not trace.HorizontalTrace.Hit or trace.Distance2 > 3) then
			smallest_hori = trace.Distance2
			ang_smallest_hori = I
		end
		distsang[I] = trace
	end

	if simple then return false end
	return dists, distsang, ang_smallest_hori, smallest_hori
end

function SitAnywhere.CheckValidAngForSit(pos, surfaceAng, ang)
	local rad = math.rad(ang)
	local dir = Vector(math.cos(rad), math.sin(rad), 0)
	local trace2 = util.TraceLine({
		start = pos - dir * (20 - .5) + surfaceAng:Forward() * 5,
		endpos = pos - dir * (20 - .5) + surfaceAng:Forward() * -160,
		filter = player.GetAll()
	})

	local hor_trace = util.TraceLine({
		start = pos + Vector(0, 0, 5),
		endpos = pos + Vector(0, 0, 5) - dir * 1600,
		filter = player.GetAll()
	})

	return hor_trace.StartPos:Distance(hor_trace.HitPos) > 20 and trace2.StartPos:Distance(trace2.HitPos) > 14
end


local SitOnEntsMode = CreateConVar("sitting_ent_mode","3", {FCVAR_NOTIFY, FCVAR_ARCHIVE, FCVAR_REPLICATED}, "0 = No entities\n1 = World entities only\n2 = Self-Owned, World, Unowned\n3 = Any Entity", 0, 3)
--[[
	0 - Can't sit on any ents
	1 - Can't sit on any player ents
	2 - Can only sit on your own ents
	3 - Any
]]

local blacklist = SitAnywhere.ClassBlacklist
local model_blacklist = SitAnywhere.ModelBlacklist

-- Returns true if THIS single entity is a player or a vehicle of any kind.
-- Covers Source vehicles plus the common modded bases (simfphys, LVS, SCars, WAC).
local function isBlockedEnt(ent)
	if not IsValid(ent) then return false end
	if ent:IsPlayer() then return true end
	if ent:IsVehicle() then return true end
	if ent.IsSimfphyscar or ent.LVS or ent.IsScar or ent.isWacAircraft then return true end

	local class = ent:GetClass()
	if class:StartsWith("prop_vehicle")
		or class:StartsWith("gmod_sent_vehicle")
		or class:StartsWith("lvs_")
		or class:StartsWith("simfphys_") then
		return true
	end

	return false
end

-- Hard-blocked sit targets: players and vehicles (walls/props/chairs stay allowed).
-- Walks the parent chain too, because on many cars (esp. simfphys) the surface you
-- aim at is a child prop parented to the vehicle base, not the vehicle entity itself.
function SitAnywhere.IsBlockedSitTarget(ent)
	local depth = 0
	while IsValid(ent) and depth < 16 do
		if isBlockedEnt(ent) then return true end
		ent = ent:GetParent()
		depth = depth + 1
	end
	return false
end

function SitAnywhere.ValidSitTrace(ply, EyeTrace)
	if not EyeTrace.Hit then return false end
	if EyeTrace.HitPos:Distance(EyeTrace.StartPos) > 100 then return false end
	-- checked before the CheckValidSit hook on purpose: nothing can override it
	if not EyeTrace.HitWorld and SitAnywhere.IsBlockedSitTarget(EyeTrace.Entity) then return false end
	local t = hook.Run("CheckValidSit", ply, EyeTrace)

	if t == false or t == true then
		return t
	end

	if not EyeTrace.HitWorld and SitOnEntsMode:GetInt() == 0 then return false end
	if not EyeTrace.HitWorld and blacklist[string.lower(EyeTrace.Entity:GetClass())] then return false end
	if not EyeTrace.HitWorld and EyeTrace.Entity:GetModel() and model_blacklist[string.lower(EyeTrace.Entity:GetModel())] then return false end


	if EMETA.CPPIGetOwner and SitOnEntsMode:GetInt() >= 1 then
		if SitOnEntsMode:GetInt() == 1 then
			if not EyeTrace.HitWorld then
				local owner = EyeTrace.Entity:CPPIGetOwner()
				if type(owner) == "Player" and owner ~= nil and owner:IsValid() and owner:IsPlayer() then
					return false
				end
			end
		elseif SitOnEntsMode:GetInt() == 2 then
			if not EyeTrace.HitWorld then
				local owner = EyeTrace.Entity:CPPIGetOwner()
				if type(owner) == "Player" and owner ~= nil and owner:IsValid() and owner:IsPlayer() and owner ~= ply then
					return false
				end
			end
		end
	end
	return true
end

local seatClass = "prop_vehicle_prisoner_pod"
local PMETA = FindMetaTable"Player"
function PMETA:GetSitters()
	local seats, holders = {}, {}

	local function processSeat(seat, depth)
		depth = (depth or 0) + 1
		if IsValid(seat:GetDriver()) and seat:GetDriver() ~= self then
			table.insert(seats, seat)
		end
		for _, v in pairs(seat:GetChildren()) do
			if IsValid(v) and v:GetClass() == seatClass and IsValid(v:GetDriver()) and #v:GetChildren() > 0 and depth <= 128 then
				processSeat(v, depth)
			end
		end
	end

	local plyVehicle = self:GetVehicle()
	if IsValid(plyVehicle) and plyVehicle:GetClass() == seatClass then
		processSeat(plyVehicle)
	end

	for _, v in pairs(self:GetChildren()) do
		if IsValid(v) and v:GetClass() == seatClass then
			processSeat(v)
		end
	end

	for _, v in pairs(ents.FindByClass("sit_holder")) do
		if v.GetTargetPlayer and v:GetTargetPlayer() == self then
			table.insert(holders, v)
			if v.GetSeat and IsValid(v:GetSeat()) then
				processSeat(v:GetSeat())
			end
		end
	end
	return seats, holders
end

function PMETA:IsPlayerSittingOn(ply)
	local seats = ply:GetSitters()
	for _,v in pairs(seats) do
		if IsValid(v:GetDriver()) and v:GetDriver() == self then return true end
	end
	return false
end

function PMETA:GetSitting()
	if not IsValid(self:GetVehicle()) then return false end
	local veh = self:GetVehicle()
	if veh:GetNWBool("playerdynseat", false) then
		local parent = veh:GetParent()
		if IsValid(parent) and parent:GetClass() == "sit_holder" then
			return veh, parent
		else
			return veh
		end
	end
	return false
end

function PMETA:ExitSit()
	if CLIENT then
		if self ~= LocalPlayer() then return end
		net.Start("SitAnywhere")
			net.WriteInt(SitAnywhere.NET.SitRequestExit, 4)
		net.SendToServer()
	else
		local seat, holder = self:GetSitting()
		SafeRemoveEntity(seat)
		SafeRemoveEntity(holder)

		if SitAnywhere.GroundSit and self:GetNWBool("SitGroundSitting", false) then
			self:SetNWBool("SitGroundSitting", false)
		end
	end
end

function EMETA:IsSitAnywhereSeat()
	if self:GetClass() ~= "prop_vehicle_prisoner_pod" then return false end
	if SERVER and self.playerdynseat then return true end
	return self:GetNWBool("playerdynseat", false)
end]=])


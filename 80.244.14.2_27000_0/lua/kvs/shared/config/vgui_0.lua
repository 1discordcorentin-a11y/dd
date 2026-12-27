-- oink.industries
-- lua source: lua/kvs/shared/config/vgui.lua
return {

	[ 'color' ] = {
		[ 'black' ] 			= Color( 28, 29, 31, 255 ),
		[ 'black_rhard' ]		= Color( 24, 26, 28, 255 ),
		[ 'black_hard' ]		= Color( 18, 20, 22, 255 ),
		[ 'medium_black' ] 		= Color( 35, 35, 35, 255 ),
		[ 'light_black' ] 		= Color( 43, 45, 48, 255 ),
		[ 'white' ] 			= Color( 233, 233, 233, 255 ),
		[ 'gray' ] 				= Color( 88, 92, 85, 255 ),
		[ 'black_alpha' ] 		= Color( 28, 29, 31, 180 ),
		[ 'dark_red' ] 			= Color( 192, 57, 43, 255 ),
		[ 'primary' ] 			= Color( 52, 152, 219, 255 ),
		[ 'primary_hard' ] 		= Color( 32, 122, 179, 255 ),
		[ 'accept_green' ] 		= Color( 32, 195, 108, 255 ),
		[ 'refuse_red' ] 		= Color( 245, 80, 42, 255 ),

		[ 'info' ] 				= Color( 52, 152, 219, 255 ),
		[ 'warning' ] 			= Color( 230, 126, 34, 255 ),
		[ 'danger' ] 			= Color( 192, 57, 43, 255 )
	},

	[ 'toast' ] = {
		[ 'main_color' ] 		= Color( 52, 152, 219, 255 ),
		[ 'default_duration' ] 	= 10,
		[ 'default_margin' ] 	= 15,
		[ 'min_duration' ] 		= 1,
		[ 'max_duration' ] 		= 120,
		[ 'sound' ] = {
			[ 'on_open' ] 		= 'buttons/button19.wav',
			[ 'on_close' ] 		= 'buttons/combine_button1.wav'
		},
	}

}

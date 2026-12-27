-- oink.industries
-- lua source: lua/autorun/sh_settings.lua
--Settings for DarkRP: Sweet Money Printers

SW_MP_settings = {}
SW_MP_settings.Printer_Time = {190, 450} --  number between x1/x2 (random) in seconds (default is between 190 and 450 seconds)
SW_MP_settings.basic_print_amount = math.random(250, 800) -- each print between 250$ and 800$ + level bonus(look below to see level bonus)
SW_MP_settings.printer_lvl_bonus = 0.15 -- 15% extra money printed for each lvl
SW_MP_settings.printer_xp_rate = 1.0 -- XP Rate for each print(the higher the more XP, dont make it too high so players don't make bank. higher printer lvl=more money)


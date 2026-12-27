-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/!lib/cl_ui_icons.lua
-- Icon set shared by every HTML UI (24px, single stroke, currentColor). In a page: jbIcon("wood")
JailBreak.UI = JailBreak.UI or {}

JailBreak.UI.IconsJS = [==[
// Resource icons: 24px, single stroke, currentColor. Shared by the inventory and the craft table.
window.JB_ICONS = {
  wood: '<ellipse cx="5.5" cy="12" rx="3" ry="5.5"/><path d="M5.5 6.5h13c1.7 0 3 2.5 3 5.5s-1.3 5.5-3 5.5h-13M5.5 12v.01M12 10.2h5M11 13.8h3.5"/>',
  plastic: '<rect x="9.2" y="2" width="5.6" height="3" rx=".8"/><path d="M10 5v1.5c0 2-3 2.5-3 5.5v8a1.7 1.7 0 0 0 1.7 1.7h6.6A1.7 1.7 0 0 0 17 20v-8c0-3-3-3.5-3-5.5V5M7 12.5h10M7 17h10"/>',
  metal: '<path d="M2 18.5l2.3-7h10.4l2.3 7z"/><path d="M4.3 11.5L7.8 6.5h9.7l-2.8 5M17.5 6.5l4.5 7-5 5"/>',
  hinge: '<path d="M9.5 4.5h-6a1 1 0 0 0-1 1v13a1 1 0 0 0 1 1h6M14.5 4.5h6a1 1 0 0 1 1 1v13a1 1 0 0 1-1 1h-6"/><rect x="9.5" y="3" width="5" height="18" rx="1"/><path d="M9.5 9h5M9.5 15h5M6 8.5v.01M6 15.5v.01M18 8.5v.01M18 15.5v.01"/>',
  gunpowder: '<path d="M6.5 3h11c2.7 5.5 2.7 12.5 0 18h-11c-2.7-5.5-2.7-12.5 0-18z"/><path d="M5 7.5h14M5 16.5h14"/><path d="M12 9.8c1.5 1.4 2 2 2 2.7a2 2 0 0 1-4 0c0-.7.5-1.3 2-2.7z"/>',
  glue: '<path d="M10.5 6.5l.9-4.5h1.2l.9 4.5"/><rect x="8" y="6.5" width="8" height="3" rx=".5"/><path d="M8.5 9.5C6.8 10.3 6 11.5 6 13v6.5a2 2 0 0 0 2 2h8a2 2 0 0 0 2-2V13c0-1.5-.8-2.7-2.5-3.5M12 12.5c1.5 1.7 2 2.5 2 3.5a2 2 0 0 1-4 0c0-1 .5-1.8 2-3.5z"/>',
  cloth: '<circle cx="5.5" cy="6.5" r="3.5"/><path d="M5.5 3H18.5c1.6 0 2.8 1.6 2.8 3.5S20.1 10 18.5 10H5.5M5.5 6.5v.01"/><path d="M6.5 10v11c2.1-1.5 4.2 1.5 6.3 0s4.2 1.5 6.2 0V10"/>',
  wepkits: '<rect x="3" y="7" width="18" height="12" rx="1"/><path d="M8 7V5h8v2M3 12h18"/><path d="M11 12v2h2v-2"/>',
  money: '<rect x="3" y="6" width="18" height="12" rx="1"/><circle cx="12" cy="12" r="3"/><path d="M6 9v6M18 9v6"/>',
  lockpick: '<g transform="rotate(-42 12 12)"><rect x="1" y="6.8" width="8.5" height="4.6" rx="2.3"/><path d="M9.5 9.1H20c1.6 0 2.5-.9 2.5-2.6M4 16.2H19.5v-2.7"/></g>',
  knife: '<g transform="rotate(45 12 12)"><path d="M9.8 14V6c0-3 1.7-5 4.7-6.5V14z"/><path d="M7.5 14h9"/><path d="M10 14h4v8a1.5 1.5 0 0 1-1.5 1.5h-1A1.5 1.5 0 0 1 10 22z"/></g>',
  pistol: '<path d="M2.5 6H20.5a1 1 0 0 1 1 1v4H12.2l-2.4 8.5H4.7L7 11H4.5a2 2 0 0 1-2-2z"/><path d="M11.2 15h3.3a1.8 1.8 0 0 0 1.8-1.8V11M19 6V4.5"/>',
  rifle: '<path d="M2 10l5-1.5h15V11h-6l-1 2h-2c.3 2 1 3.5 2 5l-2.7 1.5c-1.4-2-2-4-2.1-6.5H9l-1 4H5.5l1-4.5L2 15z"/><path d="M20 8.5V6"/>',
  crowbar: '<path d="M2.5 19.5L13.6 4.9c2.9-3.8 9-2.2 8.8 3.7l-2.2 2.2-1.2-2.4c-.1-2-1.7-2.3-2.7-1L5.2 21.8z"/>',
  cutter: '<g transform="rotate(45 12 12)"><path d="M8.3 7.5C6.8 4 8 1 11 -1l1 2.5L13 -1c3 2 4.2 5 2.7 8.5zM12 1.5v6"/><path d="M8.3 7.5h7.4v3.8H8.3z"/><path d="M9.7 11.3C9.5 15 8 16 8 23M14.3 11.3C14.5 15 16 16 16 23"/></g>',
  hammer: '<g transform="rotate(45 12 12)"><path d="M5 4h9c4 0 5.8 1.4 6.8 4.8-2.2-1.1-4-1.1-6.8 0H5z"/><path d="M9 8.8h3.4V21.5a1 1 0 0 1-1 1H10a1 1 0 0 1-1-1z"/></g>',
  kevlar: '<path d="M7.3 2.5h2.4c0 2.3.9 3.6 2.3 3.6s2.3-1.3 2.3-3.6h2.4c0 3 1.3 4.7 3.4 6V20a1.3 1.3 0 0 1-1.3 1.3H5.2A1.3 1.3 0 0 1 3.9 20V8.5c2.1-1.3 3.4-3 3.4-6z"/><path d="M8 10.5h8M8 14.5V18M12 14.5V18M16 14.5V18"/>',
  helmet: '<path d="M3 15.5V13c0-5.5 3.8-9.5 9-9.5s9 4 9 9.5v2.5a1 1 0 0 1-1 1h-3.5l-1.5 2H9l-1.5-2H4a1 1 0 0 1-1-1z"/><path d="M3 12.5c5.5-1.6 12.5-1.6 18 0"/>',
  painkillers: '<rect x="6" y="2.5" width="12" height="4" rx="1"/><path d="M8 6.5v1C6.2 8.2 5.5 9.5 5.5 11v8.5a2 2 0 0 0 2 2h9a2 2 0 0 0 2-2V11c0-1.5-.7-2.8-2.5-3.5v-1M12 11.5v6M9 14.5h6"/>',
  knuckles: '<circle cx="4.5" cy="8.8" r="2.6"/><circle cx="9.5" cy="7" r="2.6"/><circle cx="14.5" cy="7" r="2.6"/><circle cx="19.5" cy="8.8" r="2.6"/><path d="M3 11.5c.6 5.5 3.6 9 7 9h4c3.4 0 6.4-3.5 7-9l-3.5 1c-.7 2.5-2 3.7-4 3.7h-3c-2 0-3.3-1.2-4-3.7z"/>',
  cigarettes: '<rect x="2" y="14" width="18" height="4" rx="1"/><path d="M15 14v4"/><path d="M17 4c0 2 2 2 2 4s-2 2-2 4"/>',
  tray: '<path d="M2 17h20l-2 3H4z"/><path d="M5 14a5 5 0 0 1 10 0z"/><path d="M17.5 7h3.5l-.6 7h-2.3z"/>',
  bomb: '<circle cx="10" cy="14.5" r="7"/><path d="M12.8 8l2-2 3.7 3.7-2 2M16.7 7.8c.8-2.3 2-3.3 3.8-3.3M20.5 1.5v.2M22.8 6.3v.2"/>',
  hands: '<path d="M8 13V5.5a1.5 1.5 0 0 1 3 0V12M11 11V4.5a1.5 1.5 0 0 1 3 0V12M14 11.5V6a1.5 1.5 0 0 1 3 0v8c0 4-2.5 7-6.5 7-2.6 0-4.2-1.3-5.6-3.4L3.2 14.6a1.5 1.5 0 0 1 2.4-1.8L8 15.5"/>',
  fists: '<path d="M4 10V7a2 2 0 0 1 4 0 2 2 0 0 1 0-1.5 2 2 0 0 1 4 0 2 2 0 0 1 4 0V7a2 2 0 0 1 4 0v7c0 4-2.8 7-7 7h-2c-4.2 0-7-2.5-7-6.5z"/><path d="M8 6v4.5M12 5.5v5M16 6v4.5M4 10.5h8.5a2 2 0 0 1 0 4H9.5"/>',
  pickaxe: '<g transform="rotate(45 12 12)"><path d="M1.5 10.5C5.5 2 18.5 2 22.5 10.5 18 7 6 7 1.5 10.5z"/><path d="M12 8v14.5"/></g>',
  taser: '<path d="M2 6h12.5v6H9.5l-1.6 7.5H3.2L5 12H2z"/><path d="M20 4.5L17 9.5h4.5l-3 5"/>',
  cuffs: '<circle cx="6" cy="16.5" r="4.6"/><rect x="3.6" y="8.7" width="4.8" height="3.6" rx=".6"/><circle cx="18" cy="16.5" r="4.6"/><rect x="15.6" y="8.7" width="4.8" height="3.6" rx=".6"/><path d="M6 8.7C6 5.5 8 4 9.5 4h5C16 4 18 5.5 18 8.7"/>',
  wrench: '<path d="M14.7 6.3a1 1 0 0 0 0 1.4l1.6 1.6a1 1 0 0 0 1.4 0l3.8-3.8a6 6 0 0 1-7.9 7.9l-6.9 6.9a2.1 2.1 0 0 1-3-3l6.9-6.9a6 6 0 0 1 7.9-7.9z"/>',
  keycard: '<rect x="2" y="5" width="20" height="14" rx="2"/><path d="M2 9h20M13 12.5h5.5M13 15.8h3.5"/><rect x="5.5" y="12.2" width="4" height="3.8" rx=".5"/>',
  weapon: '<path d="M8 21.5V11.5c0-4 1.6-7 4-9.3 2.4 2.3 4 5.3 4 9.3v10z"/><path d="M8 12.5h8M8 18h8"/>'
};
window.jbIcon = function (key, cls) {
  return '<svg class="' + (cls || "ico") + '" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">' + (JB_ICONS[key] || "") + '</svg>';
};

// Buy menus (vending machine, dealer): line icons with one stroke width. Closed parts are filled with --cut, the
// background behind the icon, so a front part hides what is behind it. In a page: jbArt(JB_WIDE, "rifle")
// JB_WIDE = 96x56 (dealer cards), JB_SQUARE = 56x56 (vending machine), JB_SMALL = 24x24 (tabs, wallet)
window.JB_WIDE = {
  pistol: '<path d="M14 10l-5-3"/><path d="M42 25v5a3 3 0 0 0 3 3h7a3 3 0 0 0 3-3v-5"/><path class="p" d="M11 20h64v3a2 2 0 0 1-2 2H42l-2 3-6 21a2 2 0 0 1-2 1.500H16a2 2 0 0 1-2-2.500l6-20c-5-1-9-4-9-8z"/><path class="p" d="M14 8h70a2 2 0 0 1 2 2v10H12V10a2 2 0 0 1 2-2z"/><path d="M19 12V16M23 12V16M27 12V16"/><path d="M46 13h13M49 26c-1 2-1 3 0 5"/>',
  revolver: '<path d="M24 13l-6-6M83 10V7"/><path d="M31 28c0 6 2 8 6 8h3c4 0 6-3 6-9"/><path class="p" d="M46 18h26l-3 5H46z"/><rect class="p" x="46" y="10" width="41" height="8" rx="1"/><path class="p" d="M23 13l6-3h17v19H31c-5 5-7 10-7 17a3 3 0 0 1-3 3h-7a3 3 0 0 1-3-3c0-13 10-17 12-33z"/><rect class="p" x="30" y="11" width="16" height="14" rx="3"/><path d="M35 16h6M35 20h6M39 29c-1 1-1 2 0 4"/>',
  deagle: '<path d="M12 9L8 5M83 7V4"/><path d="M45 25v5a3 3 0 0 0 3 3h8a3 3 0 0 0 3-3v-5"/><path class="p" d="M9 21h67v2a2 2 0 0 1-2 2H45l-3 3-5 21a2 2 0 0 1-2 1.500H15a2 2 0 0 1-2-2.500l4-19c-5-1-8-4-8-8z"/><path class="p" d="M12 7h71l6 5v9H10V9a2 2 0 0 1 2-2z"/><path d="M48 7v7h41"/><path d="M17 11V17M21 11V17M25 11V17"/><path d="M22 35h12M20.500 41h12M52 26c-1 2-1 3 0 5"/>',
  smg: '<path class="p" d="M54 26h8c0 8 2 14 6 20l-7 4c-5-7-7-15-7-24z"/><path class="p" d="M31 26h9l1.500 14a2 2 0 0 1-2 2h-5a2 2 0 0 1-2-1.700z"/><path d="M41 26v3a3 3 0 0 0 3 3h7a3 3 0 0 0 3-3v-3"/><path class="p" d="M8 19l18-1v7l-11 2-4 9H8z"/><rect class="p" x="4" y="17" width="4" height="21" rx="1"/><rect class="p" x="81" y="20" width="11" height="4" rx="1"/><rect class="p" x="63" y="15" width="19" height="5" rx="1"/><path d="M82 15v-4"/><path class="p" d="M63 20h18v5a3 3 0 0 1-3 3H66a3 3 0 0 1-3-3z"/><rect class="p" x="26" y="17" width="37" height="9" rx="1"/><path class="p" d="M30 17v-3a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v3z"/><path d="M49 21.500h8"/>',
  rifle: '<path class="p" d="M46 27h9c1 6 3 11 7 16l-7 5c-6-6-9-13-9-21z"/><path class="p" d="M30 27h8l-3 13a2 2 0 0 1-2 2h-4a2 2 0 0 1-2-2z"/><path d="M37 27v3a3 3 0 0 0 3 3h3a3 3 0 0 0 3-3v-3"/><path class="p" d="M3 24l24-5v8l-14 5-7 5a2 2 0 0 1-3-2z"/><rect class="p" x="70" y="20" width="23" height="4" rx="1"/><path d="M86 20v-6M83 14h6"/><rect class="p" x="56" y="15" width="14" height="5" rx="1"/><path class="p" d="M56 20h17v5l-2 2H56z"/><path class="p" d="M27 18c1-2 3-3 6-3h23v12H27z"/><path d="M53 15l2-3h4M33 21h16"/>',
  battle: '<path class="p" d="M46 26h10l2 15-10 2z"/><path class="p" d="M30 26h9l1.500 14a2 2 0 0 1-2 2h-5a2 2 0 0 1-2-1.700z"/><path d="M39 26v3a3 3 0 0 0 3 3h2a3 3 0 0 0 3-3v-3"/><path class="p" d="M3 18h24v8l-12 2-5 8H3z"/><path d="M8 18v18"/><rect class="p" x="75" y="20" width="18" height="4" rx="1"/><path d="M88 20v4"/><rect class="p" x="56" y="15" width="21" height="5" rx="1"/><path d="M77 15v-4"/><path class="p" d="M56 20h20v5a2 2 0 0 1-2 2H56z"/><path d="M61 23.500h10"/><rect class="p" x="26" y="17" width="30" height="9" rx="1"/><path class="p" d="M30 17v-3a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v3z"/><path d="M43 21.500h7"/>',
  sniper: '<path d="M66 31l-5 14M66 31l5 14"/><rect class="p" x="44" y="31" width="9" height="7" rx="1"/><path d="M36 31v2a3 3 0 0 0 3 3h5"/><path class="p" d="M4 22h66v7a2 2 0 0 1-2 2H40l-5 2-2 7a2 2 0 0 1-2 1.500h-4a2 2 0 0 1-2-2.700l1-3.800-9 1-6 3H4a1 1 0 0 1-1-1V23a1 1 0 0 1 1-1z"/><path d="M8 22v16"/><path class="p" d="M18 27h7l-2 4h-5a2 2 0 0 1 0-4z"/><rect class="p" x="56" y="18" width="32" height="4" rx="1"/><rect class="p" x="86" y="17" width="7" height="6" rx="1"/><rect class="p" x="28" y="18" width="28" height="4" rx="1"/><path d="M35 14v4M46 14v4"/><rect class="p" x="38" y="5" width="6" height="4" rx="1"/><path class="p" d="M24 7h5l4 2h15l5-3h7v11h-7l-5-3H33l-4 2h-5z"/>',
  shotgun: '<path class="p" d="M30 27h9l1.500 14a2 2 0 0 1-2 2h-5a2 2 0 0 1-2-1.700z"/><path d="M39.5 27v3a3 3 0 0 0 3 3h4a3 3 0 0 0 3-3v-3"/><path class="p" d="M3 21l23-4v8l-15 4-1 8H3z"/><path d="M89 16v-4"/><rect class="p" x="50" y="16" width="43" height="4" rx="1"/><rect class="p" x="50" y="20" width="36" height="5" rx="1"/><rect class="p" x="56" y="19" width="25" height="9" rx="2"/><path d="M62 22V25M66.3 22V25M70.7 22V25M75 22V25"/><rect class="p" x="26" y="15" width="28" height="12" rx="1"/><path d="M34 20h12"/>',
  dbarrel: '<path d="M34 27v2a5 5 0 0 0 5 5h1a4 4 0 0 0 4-4v-3M40 28c-1 1-1 1 0 2"/><path class="p" d="M3 28l28-9v8l-3 5-4-2L6 41a2 2 0 0 1-3-2z"/><path d="M37 17l-5-4M91 15v-2"/><rect class="p" x="47" y="15" width="46" height="5" rx="1"/><rect class="p" x="47" y="20" width="46" height="5" rx="1"/><path class="p" d="M47 25h25c-1 3-4 5-9 5H47z"/><path class="p" d="M31 19c4-3 7-4 11-4h5v13H31z"/><circle class="d" cx="41" cy="22" r="1.6"/>',
  reddot: '<rect class="p" x="42" y="6" width="12" height="6" rx="1"/><path class="p" d="M37 34h22l3 7H34z"/><rect class="p" x="28" y="41" width="40" height="8" rx="1"/><rect class="p" x="29" y="12" width="38" height="22" rx="3"/><path d="M36 12V34M60 12V34"/><circle class="p" cx="48" cy="23" r="6"/><circle class="d" cx="48" cy="23" r="2"/>',
  minidot: '<rect class="p" x="27" y="42" width="42" height="6" rx="1"/><rect class="p" x="52" y="8" width="20" height="34" rx="4"/><rect class="p" x="57" y="13" width="10" height="17" rx="1"/><circle class="d" cx="62" cy="21" r="1.6"/><path class="p" d="M24 29h16l6 5h26v8H24z"/><path d="M29 33V37M34 33V37"/>',
  holo: '<path class="p" d="M28 40h40l-3 8H31z"/><path class="p" d="M42 12l5-6h21a3 3 0 0 1 3 3v25H42z"/><path class="p" d="M47 14l3-3h15a1 1 0 0 1 1 1v17H47z"/><circle class="p" cx="56.5" cy="20" r="4.5"/><circle class="d" cx="56.5" cy="20" r="1.2"/><path class="p" d="M25 23h17v10h29v7H25z"/><path d="M30 28h7"/>',
  acog: '<path class="p" d="M35 30h22l3 8H32z"/><rect class="p" x="27" y="38" width="38" height="8" rx="1"/><path class="p" d="M36 18l3-6h12l5 6z"/><path class="p" d="M12 15h14l6 3h22l8-5h19a2 2 0 0 1 2 2v18a2 2 0 0 1-2 2H62l-8-5H32l-6 3H12a2 2 0 0 1-2-2V17a2 2 0 0 1 2-2z"/><path d="M16 15v18M76 13v22"/><circle class="p" cx="44" cy="24" r="2.5"/>',
  scope: '<rect class="p" x="37" y="11" width="10" height="9" rx="1"/><path class="p" d="M5 17h13l6 4h36l9-7h21a2 2 0 0 1 2 2v20a2 2 0 0 1-2 2H69l-9-7H24l-6 4H5a2 2 0 0 1-2-2V19a2 2 0 0 1 2-2z"/><path d="M9 17v18M85 14v24"/><rect class="p" x="27" y="18" width="6" height="19" rx="1"/><rect class="p" x="51" y="18" width="6" height="19" rx="1"/><rect class="p" x="23" y="37" width="38" height="7" rx="1"/><circle class="d" cx="42" cy="26" r="2"/>',
  supp: '<rect class="p" x="8" y="23" width="9" height="10" rx="1"/><rect class="p" x="16" y="18" width="72" height="20" rx="3"/><path d="M24 18V38M80 18V38"/><path d="M34 28h36"/>',
  suppak: '<rect class="p" x="6" y="24" width="8" height="8" rx="1"/><rect class="p" x="12" y="21" width="24" height="14" rx="1"/><path d="M18 21V35M24 21V35M30 21V35"/><rect class="p" x="36" y="17" width="53" height="22" rx="3"/><path d="M81 17v22"/>',
  suppsg: '<rect class="p" x="7" y="17" width="9" height="9" rx="1"/><path class="p" d="M16 13h63l10 7v19a2 2 0 0 1-2 2H16a2 2 0 0 1-2-2V15a2 2 0 0 1 2-2z"/><path d="M28 13V41M42 13V41M56 13V41M70 13V41"/>',
  grip: '<path class="p" d="M34 15h28l-4 7 2 23a4 4 0 0 1-4 4H40a4 4 0 0 1-4-4l2-23z"/><path d="M43 28h10M43 34h10M43 40h10"/><rect class="p" x="25" y="7" width="46" height="8" rx="1"/><path d="M34 7V11M41 7V11M48 7V11M55 7V11M62 7V11"/>',
  stop: '<path class="p" d="M24 21h46l-4 17a4 4 0 0 1-4 3h-4a5 5 0 0 1-4-2C46 28 37 23 24 21z"/><path d="M54 28h8M57 34h4"/><rect class="p" x="16" y="13" width="64" height="8" rx="1"/><path d="M24 13V17M32 13V17M40 13V17M48 13V17M56 13V17M64 13V17M72 13V17"/>',
  stock: '<rect class="p" x="46" y="16" width="41" height="11" rx="2"/><path d="M68 16V27M74 16V27M80 16V27"/><path class="p" d="M11 10h9l30 5v13l-12 2-16 16H11a2 2 0 0 1-2-2V12a2 2 0 0 1 2-2z"/><path d="M16 10v36"/><path class="p" d="M22 27v11l11-11z"/>',
  lockpick: '<g transform="rotate(-22 48 28)"><path d="M40 23h36c5 0 7-2 9-6M18 39h50a2 2 0 0 1 2 2v7"/><rect class="p" x="7" y="18" width="34" height="10" rx="5"/><circle class="d" cx="14" cy="23" r="1.6"/></g>',
  crowbar: '<g transform="translate(0 1)"><path d="M13 45L68 15c7-4 15 1 14 9" stroke-width="7"/><path class="cut" d="M13 45L68 15c7-4 15 1 14 9" stroke-width="3"/></g>',
  cutter: '<path d="M10 13L42 25" stroke-width="8"/><path class="cut" d="M10 13L42 25" stroke-width="4"/><path d="M10 43L42 31" stroke-width="8"/><path class="cut" d="M10 43L42 31" stroke-width="4"/><path class="p" d="M50 26c6-11 18-16 35-14-4 10-14 15-29 16z"/><path class="p" d="M50 30c6 11 18 16 35 14-4-10-14-15-29-16z"/><path class="p" d="M42 19h11l5 5v8l-5 5H42l-4-5v-8z"/><circle class="d" cx="44" cy="28" r="1.6"/><circle class="d" cx="52" cy="28" r="1.6"/>',
  hammer: '<g transform="translate(6 1) rotate(-30 48 28) scale(.92)"><rect class="p" x="4" y="24" width="58" height="8" rx="3"/><path d="M12 24v8M18 24v8"/><path class="p" d="M60 17c0-7-3-10-10-13 14-2 23 3 24 13z"/><rect class="p" x="60" y="17" width="14" height="22" rx="0.5"/><rect class="p" x="57" y="39" width="20" height="7" rx="1"/></g>',
  bomb: '<path d="M56 18c3-6 8-8 13-5M74 8l2-4M77 12l4-2M77 17l4 1"/><g transform="rotate(41 43 33)"><rect class="p" x="38" y="11" width="10" height="8" rx="1"/></g><circle class="p" cx="43" cy="33" r="17"/><path d="M32 33a11 11 0 0 1 7-10"/>',
  keycard: '<rect class="p" x="18" y="9" width="60" height="38" rx="4"/><path d="M18 18h60M45 28h24M45 36h15"/><rect class="p" x="26" y="25" width="12" height="14" rx="1"/>',
  magpistol: '<path class="p" d="M32 8h16l-5 35H25z"/><rect class="p" x="22" y="43" width="24" height="6" rx="1"/><path d="M39 16l-3 19"/><path class="p" d="M56 32c0-6 1-9 4-11 3 2 4 5 4 11v17h-8z"/><path d="M56 33h8"/><path class="p" d="M69 32c0-6 1-9 4-11 3 2 4 5 4 11v17h-8z"/><path d="M69 33h8"/>',
  magrifle: '<path class="p" d="M22 8h16c0 13 5 23 13 31l-12 10C28 39 22 25 22 8z"/><path d="M23 18l15-2M26 29l15-5M32 39l12-6"/><path class="p" d="M58 31l2-5c0-6 1-11 3-14 2 3 3 8 3 14l2 5v18h-10z"/><path d="M60 26h6"/><path class="p" d="M73 31l2-5c0-6 1-11 3-14 2 3 3 8 3 14l2 5v18h-10z"/><path d="M75 26h6"/>',
  magsniper: '<path class="p" d="M20 17l3-6h16l6 3v3z"/><rect class="p" x="18" y="17" width="30" height="26" rx="1"/><rect class="p" x="16" y="43" width="34" height="6" rx="1"/><path d="M26 24V36M33 24V36"/><path class="p" d="M58 31l2-5c0-6 1-11 3-14 2 3 3 8 3 14l2 5v18h-10z"/><path d="M60 26h6"/><path class="p" d="M73 31l2-5c0-6 1-11 3-14 2 3 3 8 3 14l2 5v18h-10z"/><path d="M75 26h6"/>',
  shells: '<path class="p" d="M21 12a3 3 0 0 1 3-3h8a3 3 0 0 1 3 3v35H21z"/><path d="M21 36h14"/><path class="p" d="M41 12a3 3 0 0 1 3-3h8a3 3 0 0 1 3 3v35H41z"/><path d="M41 36h14"/><path class="p" d="M61 12a3 3 0 0 1 3-3h8a3 3 0 0 1 3 3v35H61z"/><path d="M61 36h14"/>',
  helmet: '<g transform="translate(20 0)"><path d="M21 41c1 6 5 9 9 9s6-3 6-9"/><path class="p" d="M6 33C5 16 15 7 28 7s21 9 21 22l2 4a2 2 0 0 1-2 3h-7c-3 0-5 1-6 4l-1 2a2 2 0 0 1-2 1h-9a2 2 0 0 1-2-1l-2-4c-1-2-2-2-4-2H8a2 2 0 0 1-2-2z"/><path d="M6 28c13-4 30-4 43 0"/></g>',
  kevlar: '<g transform="translate(20 0)"><path class="p" d="M17 5h6c0 5 2 8 5 8s5-3 5-8h6c0 7 3 11 8 14v28a3 3 0 0 1-3 3H12a3 3 0 0 1-3-3V19c5-3 8-7 8-14z"/><path d="M19 23h18"/><rect class="p" x="15" y="31" width="6" height="10" rx="1"/><rect class="p" x="25" y="31" width="6" height="10" rx="1"/><rect class="p" x="35" y="31" width="6" height="10" rx="1"/></g>',
  kevlar100: '<g transform="translate(20 0)"><path class="p" d="M17 5h6c0 5 2 8 5 8s5-3 5-8h6c0 7 3 11 8 14v28a3 3 0 0 1-3 3H12a3 3 0 0 1-3-3V19c5-3 8-7 8-14z"/><path d="M19 23h18"/><rect class="p" x="15" y="31" width="6" height="10" rx="1"/><rect class="p" x="25" y="31" width="6" height="10" rx="1"/><rect class="p" x="35" y="31" width="6" height="10" rx="1"/></g><circle class="p" cx="69" cy="42" r="9"/><path d="M69 38v8M65 42h8"/>'
};
window.JB_SQUARE = {
  pickaxe: '<g transform="rotate(45 28 28)"><rect class="p" x="25" y="14" width="6" height="40" rx="2"/><path class="p" d="M2 23C11 5 45 5 54 23 44 15 12 15 2 23z"/><rect class="p" x="23" y="7" width="10" height="12" rx="1"/></g>',
  wrench: '<g transform="rotate(45 28 28)"><path class="p" d="M24 26h8v23a4 4 0 0 1-8 0z"/><path class="p" d="M21 3v10l7 4 7-4V3c5 2 8 7 8 12 0 8-6 13-11 14h-8c-5-1-11-6-11-14 0-5 3-10 8-12z"/><circle class="d" cx="28" cy="47" r="1.6"/></g>',
  kevlar: '<path class="p" d="M17 5h6c0 5 2 8 5 8s5-3 5-8h6c0 7 3 11 8 14v28a3 3 0 0 1-3 3H12a3 3 0 0 1-3-3V19c5-3 8-7 8-14z"/><path d="M19 23h18"/><rect class="p" x="15" y="31" width="6" height="10" rx="1"/><rect class="p" x="25" y="31" width="6" height="10" rx="1"/><rect class="p" x="35" y="31" width="6" height="10" rx="1"/>',
  helmet: '<path d="M21 41c1 6 5 9 9 9s6-3 6-9"/><path class="p" d="M6 33C5 16 15 7 28 7s21 9 21 22l2 4a2 2 0 0 1-2 3h-7c-3 0-5 1-6 4l-1 2a2 2 0 0 1-2 1h-9a2 2 0 0 1-2-1l-2-4c-1-2-2-2-4-2H8a2 2 0 0 1-2-2z"/><path d="M6 28c13-4 30-4 43 0"/>',
  cigarettes: '<rect class="p" x="5" y="35" width="46" height="10" rx="2"/><path d="M19 35v10"/><path d="M46 28c0-5-5-5-5-10s5-5 5-10M36 28c0-4-4-4-4-8s4-4 4-8"/>',
  painkillers: '<path class="p" d="M17 14h22v4c4 2 6 5 6 8v21a3 3 0 0 1-3 3H14a3 3 0 0 1-3-3V26c0-3 2-6 6-8z"/><rect class="p" x="14" y="5" width="28" height="9" rx="2"/><path d="M28 28v12M22 34h12"/>',
  repairkit: '<path d="M20 17v-5a3 3 0 0 1 3-3h10a3 3 0 0 1 3 3v5"/><rect class="p" x="5" y="17" width="46" height="31" rx="3"/><path d="M5 30h46"/><rect class="p" x="13" y="26" width="7" height="8" rx="1"/><rect class="p" x="36" y="26" width="7" height="8" rx="1"/>',
  knuckles: '<path class="p" d="M5 25c2 14 9 22 18 22h10c9 0 16-8 18-22l-8 2c-2 8-5 12-11 12h-8c-6 0-9-4-11-12z"/><circle class="p" cx="10.5" cy="21" r="6"/><circle class="p" cx="22" cy="17" r="6"/><circle class="p" cx="34" cy="17" r="6"/><circle class="p" cx="45.5" cy="21" r="6"/>'
};
window.JB_SMALL = {
  money: '<rect class="p" x="2" y="5.5" width="20" height="13" rx="1.5"/><circle class="p" cx="12" cy="12" r="3"/><circle class="d" cx="5.8" cy="12" r="0.9"/><circle class="d" cx="18.2" cy="12" r="0.9"/>',
  dealer: '<path class="p" d="M4 21c0-4 3-6 8-6s8 2 8 6z"/><path class="p" d="M8 8h8v3a4 4 0 0 1-8 0z"/><path class="p" d="M8 8V5.500A2.500 2.500 0 0 1 10.500 3h3A2.500 2.500 0 0 1 16 5.500V8z"/><path d="M5 8h14"/>',
  rifle: '<path class="p" d="M2 10l5-1.500h15V11h-6l-1 2h-2c.3 2 1 3.500 2 5l-2.700 1.500c-1.400-2-2-4-2.100-6.500H9l-1 4H5.500l1-4.500L2 15z"/>',
  optic: '<circle class="p" cx="12" cy="12" r="7"/><path d="M12 2v5M12 17v5M2 12h5M17 12h5"/><circle class="d" cx="12" cy="12" r="1.2"/>',
  crowbar: '<path d="M5 19.500L16 7c2-2.300 5-1 4.500 2" stroke-width="4.6"/><path class="cut" d="M5 19.500L16 7c2-2.300 5-1 4.500 2" stroke-width="1.5999999999999996"/>',
  ammo: '<path class="p" d="M5 21v-9c0-4 1-7 2.500-9 1.500 2 2.500 5 2.500 9v9z"/><path d="M5 13h5"/><path class="p" d="M14 21v-9c0-4 1-7 2.500-9 1.500 2 2.500 5 2.500 9v9z"/><path d="M14 13h5"/>',
  helmet: '<path class="p" d="M3 14.500C2.500 7.500 6.500 4 12 4s9 3.500 9 9l1 2h-5l-1.500 3.500h-5L9 15H3z"/><path d="M3 12.500c6-1.500 12-1.500 18 0"/>'
};
window.jbArt = function (set, key, cls) {
  var box = set === JB_WIDE ? "0 0 96 56" : set === JB_SQUARE ? "0 0 56 56" : "0 0 24 24";
  return '<svg class="art ' + (set === JB_SMALL ? "sm " : "") + (cls || "") + '" viewBox="' + box + '">' + (set[key] || "") + '</svg>';
};
]==]

-- CSS of jbArt, added to the page's own CSS. Each page sets --cut where its background is not bg-700.
JailBreak.UI.ArtCSS = [==[
.art{--cut:var(--bg-700);fill:none;stroke:currentColor;stroke-width:2;stroke-linecap:round;stroke-linejoin:round}
.art.sm{stroke-width:1.6}
.art .p{fill:var(--cut)}
.art .d{fill:currentColor;stroke:none}
.art .cut{stroke:var(--cut)}
]==]


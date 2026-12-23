-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/cl_ordi_web_4.lua


KvnEntreprises = KvnEntreprises or {}
KvnEntreprises.OrdiWeb = KvnEntreprises.OrdiWeb or {}
KvnEntreprises.OrdiWeb.n = 5
KvnEntreprises.OrdiWeb.empreinte = "a3494ce609d3"
KvnEntreprises.OrdiWeb[4] = [==[":{"court":"Galerie du Quai","d":"immo","g":"local","nom":"Galerie du Quai (Ponchettes)","x":13680,"y":-6854,"z":76},"immo_gare_bureau":{"court":"Bureau de l'exploitant","d":"immo","g":"local","nom":"Bureau de l'exploitant (gare routière)","x":-11271,"y":5744,"z":8},"immo_gare_tabac":{"court":"Tabac-presse de la gare routière","d":"immo","g":"local","nom":"Tabac-presse de la gare routière","x":-11144,"y":5972,"z":8},"immo_lascaris":{"court":"Cabinet Lascaris","d":"immo","g":"local","nom":"Cabinet Lascaris (agence immobilière du Palais Floréal)","x":11396,"y":-6764,"z":76},"immo_local6":{"court":"Local 6","d":"immo","g":"local","nom":"Local 6 (ancienne bijouterie, Quartier Nord)","x":-3990,"y":5700,"z":8},"immo_residence_1":{"court":"Option","d":"immo","g":"local","nom":"Option : Résidence moderne, appartement 1 (rez, à côté de la mairie)","x":-6400,"y":1250,"z":8},"immo_residence_2":{"court":"Option","d":"immo","g":"local","nom":"Option : Résidence moderne, appartement 2 (rez)","x":-5500,"y":1250,"z":8},"immo_tabac_bd":{"court":"Tabac-presse du boulevard","d":"immo","g":"local","nom":"Tabac-presse du boulevard (Palais Bellevue)","x":8970,"y":-6688,"z":73},"liv_bar":{"court":"Bar","d":"logistique","g":"destination","nom":"Bar (réassort boissons)","x":-9560,"y":5850,"z":8},"liv_chantier":{"court":"Le Chantier","d":"logistique","g":"destination","nom":"Le Chantier (matériaux, synergie BTP)","x":-2080,"y":6800,"z":8},"liv_garage":{"court":"Garage du dépanneur","d":"logistique","g":"destination","nom":"Garage du dépanneur (pièces auto)","x":-3672,"y":4320,"z":8},"liv_gare":{"court":"Gare routière","d":"logistique","g":"destination","nom":"Gare routière (messagerie colis, entrée des cars)","x":-11300,"y":4730,"z":8},"liv_hopital":{"court":"Hôpital","d":"logistique","g":"destination","nom":"Hôpital (garage des ambulances, matériel médical)","x":-2600,"y":2660,"z":57},"liv_hotel":{"court":"Hôtel Castelmar","d":"logistique","g":"destination","nom":"Hôtel Castelmar (porte de service)","x":8060,"y":-6572,"z":72},"liv_mcdo":{"court":"McDonald's","d":"logistique","g":"destination","nom":"McDonald's (porte de service, livraison cuisine)","x":-3060,"y":8452,"z":8},"liv_motel":{"court":"Motel","d":"logistique","g":"destination","nom":"Motel (réception)","x":9250,"y":-2080,"z":8},"liv_palais":{"court":"Ruelle des Palais","d":"logistique","g":"destination","nom":"Ruelle des Palais (commerces du bord de mer)","x":9164,"y":-6480,"z":72},"liv_superette":{"court":"Supérette de la station essence","d":"logistique","g":"destination","nom":"Supérette de la station essence (Local 1)","x":12272,"y":7300,"z":16},"log_entrepot1":{"court":"Entrepôt 1","d":"logistique","g":"local","nom":"Entrepôt 1 (zone industrielle, cour ouest)","x":-1900,"y":-3216,"z":0},"log_entrepot3":{"court":"Entrepôt 3","d":"logistique","g":"local","nom":"Entrepôt 3 (port, quai nord)","x":2220,"y":-3430,"z":4},"log_entrepot4":{"court":"Entrepôt 4","d":"logistique","g":"local","nom":"Entrepôt 4 (port, quai nord)","x":3740,"y":-3430,"z":4},"log_hangar5":{"court":"Hangar 5","d":"logistique","g":"local","nom":"Hangar 5 (port, quai nord)","x":4744,"y":-3432,"z":4},"log_passe":{"court":"Sortie du cargo","d":"logistique","g":"quai_cargo","nom":"Sortie du cargo : la passe de la digue","x":7300,"y":-10100,"z":-96},"log_quai_cargo":{"court":"Quai du cargo","d":"logistique","g":"quai_cargo","nom":"Quai du cargo (rang 4 Armateur) : poste à quai du bassin","x":4600,"y":-4180,"z":0},"log_usine":{"court":"Usine désaffectée","d":"logistique","g":"local","nom":"Usine désaffectée : plateforme logistique (local haut de gamme)","x":-5944,"y":-3600,"z":8},"pc_boulevard":{"court":"Promenade du front de mer","d":"btp","g":"petit_chantier","nom":"Promenade du front de mer (muret)","x":10080,"y":-8140,"z":72},"pc_gare":{"court":"Parvis de la gare routière","d":"btp","g":"petit_chantier","nom":"Parvis de la gare routière (barrières)","x":-11675,"y":6450,"z":0},"pc_hopital":{"court":"Parking de l'hôpital","d":"btp","g":"petit_chantier","nom":"Parking de l'hôpital (gravats)","x":-3981,"y":2010,"z":0},"pc_jardin":{"court":"Jardin de la rue du bar","d":"btp","g":"petit_chantier","nom":"Jardin de la rue du bar (muret)","x":-8500,"y":4655,"z":8},"pc_mairie":{"court":"Parvis de la mairie","d":"btp","g":"petit_chantier","nom":"Parvis de la mairie (barrières)","x":-7008,"y":2650,"z":8},"pc_mcdo":{"court":"Parking du McDonald's","d":"btp","g":"petit_chantier","nom":"Parking du McDonald's (gravats)","x":-2735,"y":7238,"z":0},"pc_motel":{"court":"Parking du motel","d":"btp","g":"petit_chantier","nom":"Parking du motel (barrières)","x":9632,"y":-2467,"z":0},"pc_ponchettes":{"court":"Place des Ponchettes","d":"btp","g":"petit_chantier","nom":"Place des Ponchettes (muret)","x":13700,"y":-7530,"z":72},"pc_quai":{"court":"Quai nord du port","d":"btp","g":"petit_chantier","nom":"Quai nord du port (gravats)","x":3025,"y":-4062,"z":0},"pc_quai_est":{"court":"Quai est du port","d":"btp","g":"petit_chantier","nom":"Quai est du port (gravats)","x":4350,"y":-4045,"z":0},"pc_quai_ouest":{"court":"Quai ouest du port","d":"btp","g":"petit_chantier","nom":"Quai ouest du port (barrières)","x":2090,"y":-4045,"z":0},"pc_station":{"court":"Cour de la station essence","d":"btp","g":"petit_chantier","nom":"Cour de la station essence (gravats)","x":12025,"y":7938,"z":8},"pc_villa1":{"court":"Allée de la Villa 1","d":"btp","g":"petit_chantier","nom":"Allée de la Villa 1 (muret)","x":12200,"y":2940,"z":8},"reno_bellevue_1b":{"court":"Palais Bellevue, appartement 1B","d":"btp","g":"renovation","nom":"Palais Bellevue, appartement 1B","x":9650,"y":-6764,"z":328},"reno_bellevue_2b":{"court":"Palais Bellevue, appartement 2B","d":"btp","g":"renovation","nom":"Palais Bellevue, appartement 2B","x":9650,"y":-6764,"z":536},"reno_bellevue_3b":{"court":"Palais Bellevue, appartement 3B","d":"btp","g":"renovation","nom":"Palais Bellevue, appartement 3B","x":9650,"y":-6764,"z":728},"reno_bellevue_4b":{"court":"Palais Bellevue, appartement 4B","d":"btp","g":"renovation","nom":"Palais Bellevue, appartement 4B","x":9650,"y":-6764,"z":912},"reno_floreal_1e":{"court":"Palais Floréal, appartement 1E","d":"btp","g":"renovation","nom":"Palais Floréal, appartement 1E","x":11970,"y":-6800,"z":340},"reno_floreal_2e":{"court":"Palais Floréal, appartement 2E","d":"btp","g":"renovation","nom":"Palais Floréal, appartement 2E","x":11970,"y":-6800,"z":516},"reno_floreal_3e":{"court":"Palais Floréal, appartement 3E","d":"btp","g":"renovation","nom":"Palais Floréal, appartement 3E","x":11970,"y":-6800,"z":692},"reno_floreal_4e":{"court":"Palais Floréal, appartement 4E","d":"btp","g":"renovation","nom":"Palais Floréal, appartement 4E","x":11970,"y":-6800,"z":868}};

</script>
<script>


var IC = (function () {
  var T = {
    accueil: '<path d="M3.5 10.6 12 4l8.5 6.6V19a1.5 1.5 0 0 1-1.5 1.5h-4.2v-5.6H9.2v5.6H5A1.5 1.5 0 0 1 3.5 19z"/>',
    missions: '<path d="M12 21s-6.8-6-6.8-11.2a6.8 6.8 0 0 1 13.6 0C18.8 15 12 21 12 21z"/><circle cx="12" cy="9.8" r="2.4"/>',
    quais: '<path d="M2.8 6.5h11v9.8h-11z"/><path d="M13.8 9.6h3.9l3.5 3.4v3.3h-7.4"/><circle cx="7" cy="17.6" r="1.9"/><circle cx="17.2" cy="17.6" r="1.9"/>',
    progression: '<path d="M3.5 19.5h4v-4.5h4.2v-4.5h4.2V6h4.6"/><path d="M17.5 3.5 20.5 6l-3 2.5"/>',
    quetes: '<path d="M5.5 21V3.8"/><path d="M5.5 4.5h11.8l-2.4 4 2.4 4H5.5"/>',
    classement: '<path d="M8 4h8v5.2a4 4 0 0 1-8 0z"/><path d="M8 6H5.2a3 3 0 0 0 3 4.2M16 6h2.8a3 3 0 0 1-3 4.2M12 13.2v3.6M8.5 20.2h7M10 16.8h4"/>',
    stock: '<path d="M3.2 7.8 12 4l8.8 3.8L12 11.6z"/><path d="M3.2 7.8v8.6L12 20.2l8.8-3.8V7.8M12 11.6v8.6"/>',
    materiel: '<path d="M14.7 5.3a4.2 4.2 0 0 0-5.4 5.4L3.8 16.2a1.9 1.9 0 0 0 2.7 2.7L12 13.4a4.2 4.2 0 0 0 5.4-5.4l-2.6 2.6-2.4-.6-.6-2.4z"/>',
    equipe: '<circle cx="9" cy="8.2" r="3.2"/><path d="M3 19.8c0-3.4 2.7-6 6-6s6 2.6 6 6"/><circle cx="17.2" cy="9" r="2.5"/><path d="M16.4 14c2.7.3 4.6 2.6 4.6 5.6"/>',
    comptes: '<path d="M5 20v-6.5M10.3 20V8M15.6 20v-9.5M20.8 20V5M3 20.2h18.5"/>',
    entreprise: '<path d="M4 10.2 5.6 5h12.8l1.6 5.2"/><path d="M4.6 10.2v9.8h14.8v-9.8M4 10.2h16"/><path d="M9.6 20v-5h4.8v5"/>',
    contrats: '<path d="M7 3.2h7l4 4v13.6H7z"/><path d="M14 3.2v4h4M10 12.2h5M10 16h5"/>',
    cadenas: '<rect x="5.5" y="10.8" width="13" height="9.6" rx="2.2"/><path d="M8.6 10.8V8a3.4 3.4 0 0 1 6.8 0v2.8"/>',
    coche: '<path d="M5 12.6l4.4 4.4L19.2 7.2"/>',
    horloge: '<circle cx="12" cy="12" r="8.4"/><path d="M12 7.4V12l3 2"/>',
    gps: '<path d="M3.5 11 20.5 3.5 13 20.5l-1.8-7.6z"/>',
    fleche: '<path d="M5 12h14M13.5 6.5 19 12l-5.5 5.5"/>',
    chevron: '<path d="M9.5 6l6 6-6 6"/>',
    plus: '<path d="M12 5v14M5 12h14"/>',
    moins: '<path d="M6 12h12"/>',
    photo: '<path d="M4 7.5h3.2L9 5h6l1.8 2.5H20v11.5H4z"/><circle cx="12" cy="13" r="3.4"/>',
    telephone: '<rect x="7" y="3" width="10" height="18" rx="2.4"/><path d="M10.6 17.6h2.8"/>',
    eclair: '<path d="M13 3 5.5 13.4h5.4L10.4 21l8-10.6h-5.5z"/>',
    tenue: '<path d="M8.5 4 5 6 3 11l3 1.2V20h12v-7.8L21 11l-2-5-3.5-2a3.5 3.5 0 0 1-7 0z"/>',
    vehicule: '<path d="M3 15.8V11l2.2-4.5h9.2L18 11h1.8a1.6 1.6 0 0 1 1.6 1.6v3.2"/><circle cx="7.2" cy="16.2" r="2"/><circle cx="16.8" cy="16.2" r="2"/><path d="M9.2 16.2h5.6M3 11h15"/>',
    bureau: '<path d="M3 9.5h18M5 9.5V19M19 9.5V19M14.5 9.5V15h4.5"/><rect x="9" y="4" width="6" height="4" rx=".8"/>',
    revente: '<path d="M4 12a8 8 0 0 1 13.7-5.6L20 8.6M20 4v4.6h-4.6"/><path d="M20 12a8 8 0 0 1-13.7 5.6L4 15.4M4 20v-4.6h4.6"/>',
    deco: '<path d="M12 3.5l2.4 5 5.4.7-4 3.8 1 5.4L12 15.8 7.2 18.4l1-5.4-4-3.8 5.4-.7z"/>',
    action: '<path d="M7 4.5v15l12-7.5z"/>',
    employe: '<circle cx="12" cy="8.2" r="3.4"/><path d="M5 20c0-3.9 3.1-7 7-7s7 3.1 7 7"/>',
    bonus: '<path d="M12 3v18M3 12h18M6 6l12 12M18 6 6 18" stroke-width="1.4"/>',
    couronne: '<path d="M3.5 17.5 2.5 7.5l5.5 4L12 5l4 6.5 5.5-4-1 10z"/><path d="M4 20.5h16"/>',
    image: '<rect x="3.5" y="4.5" width="17" height="15" rx="2.4"/><circle cx="9" cy="10" r="1.8"/><path d="M4 17l5-4.5 3.5 3 3-2.5 4.5 4"/>',
    envoyer: '<path d="M12 16V4.5M7 9l5-5 5 5"/><path d="M4.5 15v4.5h15V15"/>',
    oeil: '<path d="M2.5 12s3.5-6.5 9.5-6.5 9.5 6.5 9.5 6.5-3.5 6.5-9.5 6.5S2.5 12 2.5 12z"/><circle cx="12" cy="12" r="2.8"/>',
    relance: '<path d="M4.5 12a7.5 7.5 0 0 1 12.8-5.3L19.5 9M19.5 4.5V9H15"/><path d="M19.5 12a7.5 7.5 0 0 1-12.8 5.3"/>',
    coffre: '<path d="M3.5 10h17v9.5h-17z"/><path d="M3.5 10a3.5 3.5 0 0 1 3.5-4h10a3.5 3.5 0 0 1 3.5 4"/><path d="M10.5 10v3h3v-3"/>',
    porte: '<path d="M5 20V4.5h10V20M15 7h4v13H3"/><circle cx="12.2" cy="12.4" r=".9" fill="currentColor"/>',
     
    pause: '<path d="M9 5.5v13M15 5.5v13"/>',
    chrono: '<circle cx="12" cy="13.6" r="7.4"/><path d="M12 13.6V9.6M9.6 3.2h4.8M18.2 6.4l1.4-1.4"/>',
    alerte: '<path d="M12 4.2 21 19.5H3z"/><path d="M12 10.2v4.2M12 17v.1"/>',
    variante: '<path d="M12 4.5 3.5 8.8 12 13l8.5-4.2z"/><path d="M3.5 12.6 12 16.8l8.5-4.2"/><path d="M3.5 16.4 12 20.6l8.5-4.2"/>'
  };

  function ic(nom, cls) {
    return '<svg class="ic ' + (cls || '') + '" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" ' +
      'stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">' + (T[nom] || '') + '</svg>';
  }

  var n = 0;
  function id(p) { n += 1; return p + n; }

   
  function kristal() {
    var g = id('k');
    return '<svg viewBox="0 0 24 24" aria-hidden="true"><defs><linearGradient id="' + g + '" x1="0" y1="0" x2="0" y2="1">' +
      '<stop offset="0" stop-color="#C9FBF4"/><stop offset=".55" stop-color="#7FE8DC"/><stop offset="1" stop-color="#2FB7AA"/></linearGradient></defs>' +
      '<path d="M12 2.2 20.2 8.4 12 21.8 3.8 8.4z" fill="url(#' + g + ')" stroke="#0A2A2E" stroke-width="1.6" stroke-linejoin="round"/>' +
      '<path d="M3.8 8.4h16.4M12 2.2 8.6 8.4 12 21.8 15.4 8.4z" fill="none" stroke="#0A2A2E" stroke-opacity=".55" stroke-width="1" stroke-linejoin="round"/>' +
      '<path d="M8.6 8.4 12 2.2l3.4 6.2z" fill="#fff" fill-opacity=".55"/></svg>';
  }

   
  function flamme() {
    var g = id('f');
    return '<svg viewBox="0 0 24 24" aria-hidden="true"><defs><linearGradient id="' + g + '" x1="0" y1="1" x2="0" y2="0">' +
      '<stop offset="0" stop-color="#F0752C"/><stop offset=".6" stop-color="#FFB34D"/><stop offset="1" stop-color="#FFE29A"/></linearGradient></defs>' +
      '<path d="M12 22.2c4.3 0 7-2.9 7-6.7 0-3.3-2.2-5.6-3.6-7.5-.4 1.6-1.4 2.6-2.6 3 .4-3.2-1-6.3-3.8-8.8.2 3.6-1.9 5.7-3.6 7.7C4.1 11.6 5 14.8 5 15.5c0 3.8 2.7 6.7 7 6.7z" fill="url(#' + g + ')" stroke="#3A1A08" stroke-width="1.4" stroke-linejoin="round"/>' +
      '<path d="M12 20.4c-1.9 0-3.1-1.3-3.1-3 0-1.8 1.5-3 2.4-4.6.6 1.2 1.6 1.8 2.6 2 .7 1 1.2 1.9 1.2 2.8 0 1.6-1.3 2.8-3.1 2.8z" fill="#FFF4D2" fill-opacity=".85"/></svg>';
  }

  

  var LUM = (function () { var x = -0.52, y = -0.62, z = 0.58, n = Math.sqrt(x * x + y * y + z * z); return [x / n, y / n, z / n]; })();
  function hex(c) { return [parseInt(c.substr(1, 2), 16), parseInt(c.substr(3, 2), 16), parseInt(c.substr(5, 2), 16)]; }
  function rampe(stops, t) {      
    t = Math.max(0, Math.min(1, t));
    for (var i = 1; i < stops.length; i++) {
      if (t <= stops[i][0]) {
        var a = stops[i - 1], b = stops[i], k = (t - a[0]) / (b[0] - a[0]), ca = hex(a[1]), cb = hex(b[1]);
        return 'rgb(' + [0, 1, 2].map(function (j) { return Math.round(ca[j] + (cb[j] - ca[j]) * k); }).join(',') + ')';
      }
    }
    return stops[stops.length - 1][1];
  }
  
  function clarte(nx, ny, p) {
    var l = Math.sqrt(nx * nx + ny * ny) || 1, s = Math.sin(p * Math.PI / 2), c = Math.cos(p * Math.PI / 2);
    var d = (nx / l) * s * LUM[0] + (ny / l) * s * LUM[1] + c * LUM[2];
    return Math.max(0, Math.min(1, (d + 0.15) / 1.1));
  }
  var OR = [[0, '#8E5A14'], [0.28, '#C9892A'], [0.55, '#F2BE4E'], [0.78, '#FFE39A'], [1, '#FFF8DE']];
  var ETEINT = [[0, '#1C3038'], [0.4, '#2E4952'], [0.75, '#4F6B74'], [1, '#7C959C']];
  var SARC = [[0, '#0B6E68'], [0.35, '#17A59B'], [0.65, '#3DD9CC'], [0.85, '#8DF3E8'], [1, '#D6FFFA']];
  function poly(p) { return p.map(function (q) { return q[0].toFixed(2) + ',' + q[1].toFixed(2); }).join(' '); }
  
  function biseau(ext, int, stops, pente) {
    var h = '', n = ext.length;
    for (var i = 0; i < n; i++) {
      var a = ext[i], b = ext[(i + 1) % n], ex = b[0] - a[0], ey = b[1] - a[1];
      h += '<polygon points="' + poly([a, b, int[(i + 1) % n], int[i]]) + '" fill="' + rampe(stops, clarte(ey, -ex, pente)) + '"/>';
    }
    return h;
  }
  function etoile4(cx, cy, R, r, contour) {   
    var h = '', pts = [], i, a;
    for (i = 0; i < 8; i++) { a = Math.PI * i / 4 - Math.PI / 2; var rr = i % 2 ? r : R; pts.push([cx + rr * Math.cos(a), cy + rr * Math.sin(a)]); }
    h += '<polygon points="' + poly(pts) + '" fill="#0F2A30" stroke="#0F2A30" stroke-width="' + contour + '" stroke-linejoin="round"/>';
    for (i = 0; i < 8; i++) {
      var p = pts[i], q = pts[(i + 1) % 8], mx = (p[0] + q[0]) / 2 - cx, my = (p[1] + q[1]) / 2 - cy;
      h += '<polygon points="' + poly([[cx, cy], p, q]) + '" fill="' + rampe(OR, clarte(mx, my, 0.55)) + '"/>';
    }
    return h;
  }

  

  function embleme(opts) {
    opts = opts || {};
    var a = id('e'), b = id('e'), c = id('e'), cb = id('e');
    var or = opts.or;
    var stops = or ? OR : SARC;
    var ext = [[60, 12], [102, 36], [102, 84], [60, 108], [18, 84], [18, 36]];
    var int = ext.map(function (p) { return [60 + (p[0] - 60) * 0.80, 60 + (p[1] - 60) * 0.80]; });
    return '<svg viewBox="0 0 120 120" aria-hidden="true"><defs>' +
      '<linearGradient id="' + a + '" x1="0" y1="0" x2=".35" y2="1"><stop offset="0" stop-color="' + (or ? '#FFF0BE' : '#9AF5EA') + '"/><stop offset=".5" stop-color="' + (or ? '#F6C552' : '#3DD6C9') + '"/><stop offset="1" stop-color="' + (or ? '#C98A26' : '#139C92') + '"/></linearGradient>' +
      '<radialGradient id="' + b + '" cx=".32" cy=".22" r=".75"><stop offset="0" stop-color="#fff" stop-opacity=".55"/><stop offset=".5" stop-color="#fff" stop-opacity=".08"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient>' +
      '<linearGradient id="' + cb + '" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff" stop-opacity="0"/><stop offset="1" stop-color="#062A2C" stop-opacity=".28"/></linearGradient>' +
      '<linearGradient id="' + c + '" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#FFFFFF"/><stop offset="1" stop-color="#E9F6F4"/></linearGradient></defs>' +
      '<path d="M60 12 102 36v48L60 108 18 84V36z" transform="translate(0 5)" fill="#041318" fill-opacity=".85" stroke="#041318" stroke-opacity=".85" stroke-width="7" stroke-linejoin="round"/>' +
      '<path d="M60 12 102 36v48L60 108 18 84V36z" fill="#0F2A30" stroke="#0F2A30" stroke-width="7" stroke-linejoin="round"/>' +
      biseau(ext, int, stops, 0.62) +
      '<polygon points="' + poly(int) + '" fill="url(#' + a + ')"/>' +
      '<polygon points="' + poly(int) + '" fill="url(#' + b + ')"/>' +
      '<polygon points="' + poly(int) + '" fill="url(#' + cb + ')"/>' +
      '<polygon points="' + poly(int) + '" fill="none" stroke="#fff" stroke-opacity=".30" stroke-width="1"/>' +
      '<path d="M60 12 102 36v48L60 108 18 84V36z" fill="none" stroke="#0F2A30" stroke-width="3" stroke-linejoin="round"/>' +
      '<g transform="rotate(-8 60 62)">' +
      '<path d="M60 36 84 48 60 60 36 48z" transform="translate(1.5 3)" fill="#062126" fill-opacity=".35"/>' +
      '<path d="M60 36 84 48 60 60 36 48z" fill="url(#' + c + ')" stroke="#0F2A30" stroke-width="4" stroke-linejoin="round"/>' +
      '<path d="M36 48 60 60v28L36 76z" fill="#DDEFEC" stroke="#0F2A30" stroke-width="4" stroke-linejoin="round"/>' +
      '<path d="M60 60 84 48v28L60 88z" fill="#AFD8D2" stroke="#0F2A30" stroke-width="4" stroke-linejoin="round"/>' +
      '<path d="M39 50.5 59 60.5" stroke="#fff" stroke-opacity=".9" stroke-width="1.6" stroke-linecap="round"/>' +
      '<path d="M48 42 72 54v8" fill="none" stroke="' + (or ? '#E0A93A' : '#22C9BE') + '" stroke-width="5" stroke-linecap="round"/>' +
      '<path d="M49 41.6 70.5 52.4" fill="none" stroke="#fff" stroke-opacity=".45" stroke-width="1.4" stroke-linecap="round"/></g>' +
      etoile4(99, 18, 10.5, 3.6, 4.6) +
      '</svg>';
  }

   
  function logoJoueur() {
    var a = id('l');
    return '<svg viewBox="0 0 120 120" aria-hidden="true"><defs><linearGradient id="' + a + '" x1="0" y1="0" x2="0" y2="1">' +
      '<stop offset="0" stop-color="#1E4E8C"/><stop offset="1" stop-color="#0E2A52"/></linearGradient></defs>' +
      '<circle cx="60" cy="60" r="54" fill="url(#' + a + ')"/><circle cx="60" cy="60" r="48" fill="none" stroke="#F2C14E" stroke-width="3"/>' +
      '<path d="M26 70c8-6 14-6 22 0s14 6 22 0 14-6 22 0" fill="none" stroke="#8CC8FF" stroke-width="5" stroke-linecap="round"/>' +
      '<path d="M26 82c8-6 14-6 22 0s14 6 22 0 14-6 22 0" fill="none" stroke="#8CC8FF" stroke-opacity=".55" stroke-width="5" stroke-linecap="round"/>' +
      '<text x="60" y="58" text-anchor="middle" font-family="Kaven Titre" font-size="30" fill="#fff">AZUR</text></svg>';
  }

  

  function insigneNiveau(nb, opts) {
    opts = opts || {};
    var a = id('n'), b = id('n'), g = id('n');
    var eteint = opts.eteint, stops = eteint ? ETEINT : OR;
    var N = 12, ext = [], i, ang, r;
    for (i = 0; i < N * 2; i++) { r = i % 2 ? 41 : 53; ang = Math.PI * i / N - Math.PI / 2; ext.push([60 + r * Math.cos(ang), 60 + r * Math.sin(ang)]); }
    var fac = '';
    for (i = 0; i < N * 2; i++) {
      var p = ext[i], q = ext[(i + 1) % (N * 2)], ex = q[0] - p[0], ey = q[1] - p[1];
      fac += '<polygon points="' + poly([[60, 60], p, q]) + '" fill="' + rampe(stops, clarte(ey, -ex, 0.5)) + '"/>';
    }
    var fs = String(nb).length > 1 ? 36 : 42;
    var y = 60 + fs * 0.36;
    return '<svg viewBox="0 0 120 120" aria-hidden="true"><defs>' +
      '<radialGradient id="' + a + '" cx=".36" cy=".28" r=".85"><stop offset="0" stop-color="' + (eteint ? '#3C5D67' : '#7CF2E6') + '"/><stop offset=".45" stop-color="' + (eteint ? '#24414B' : '#22C3B7') + '"/><stop offset="1" stop-color="' + (eteint ? '#132A32' : '#0A6F69') + '"/></radialGradient>' +
      '<linearGradient id="' + b + '" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFFFFF"/><stop offset="1" stop-color="' + (eteint ? '#B7C8CC' : '#DDF3EF') + '"/></linearGradient>' +
      '<linearGradient id="' + g + '" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff" stop-opacity=".5"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></linearGradient></defs>' +
      '<polygon points="' + poly(ext) + '" transform="translate(0 4)" fill="#041318" fill-opacity=".9" stroke="#041318" stroke-opacity=".9" stroke-width="4" stroke-linejoin="round"/>' +
      '<polygon points="' + poly(ext) + '" fill="#0F2A30" stroke="#0F2A30" stroke-width="4.5" stroke-linejoin="round"/>' + fac +
      '<polygon points="' + poly(ext) + '" fill="none" stroke="#0F2A30" stroke-width="2.5" stroke-linejoin="round"/>' +
      '<circle cx="60" cy="61.5" r="31" fill="#041318" fill-opacity=".5"/>' +
      '<circle cx="60" cy="60" r="31" fill="url(#' + a + ')" stroke="#0F2A30" stroke-width="4"/>' +
      '<circle cx="60" cy="60" r="26.5" fill="none" stroke="#062A2C" stroke-opacity=".35" stroke-width="2.5"/>' +
      '<path d="M41 52 A20 20 0 0 1 66 39" fill="none" stroke="url(#' + g + ')" stroke-width="4" stroke-linecap="round"/>' +
      '<text x="60" y="' + (y + 2) + '" text-anchor="middle" font-family="Kaven Titre" font-size="' + fs + '" fill="#041318" fill-opacity=".55" stroke="#041318" stroke-opacity=".55" stroke-width="7" stroke-linejoin="round">' + nb + '</text>' +
      '<text x="60" y="' + y + '" text-anchor="middle" font-family="Kaven Titre" font-size="' + fs + '" fill="none" stroke="#0F2A30" stroke-width="7" stroke-linejoin="round">' + nb + '</text>' +
      '<text x="60" y="' + y + '" text-anchor="middle" font-family="Kaven Titre" font-size="' + fs + '" fill="url(#' + b + ')">' + nb + '</text></svg>';
  }

   
  var METAUX = {
    bronze: [[0, '#4A2410'], [0.3, '#8A4E2A'], [0.6, '#C98656'], [0.82, '#F2C29A'], [1, '#FFE6CF']],
    argent: [[0, '#3E4E58'], [0.3, '#7C909D'], [0.6, '#B9C8D1'], [0.82, '#E8F0F4'], [1, '#FFFFFF']],
    or: OR
  };
  function blason(chiffre, metal) {
    var st = METAUX[metal] || OR;
    var ext = [[20, 3], [34, 9], [34, 19], [29, 30], [20, 37], [11, 30], [6, 19], [6, 9]];
    var int = ext.map(function (p) { return [20 + (p[0] - 20) * 0.72, 19.5 + (p[1] - 19.5) * 0.72]; });
    var g = '', n = ext.length, i;
    for (i = 0; i < n; i++) {
      var a = ext[i], b = ext[(i + 1) % n];
      g += '<polygon points="' + poly([a, b, int[(i + 1) % n], int[i]]) + '" fill="' + rampe(st, clarte(b[1] - a[1], -(b[0] - a[0]), 0.6)) + '"/>';
    }
    var bas = [20, int[4][1]];
    var demiG = '<polygon points="' + poly([int[0], bas, int[5], int[6], int[7]]) + '" fill="' + rampe(st, clarte(-1, -0.3, 0.22)) + '"/>';
    var demiD = '<polygon points="' + poly([int[0], int[1], int[2], int[3], bas]) + '" fill="' + rampe(st, clarte(1, 0.3, 0.22)) + '"/>';
    var fs = chiffre.length > 2 ? 9.5 : chiffre.length > 1 ? 11 : 13;
    return '<svg viewBox="0 0 40 40" aria-hidden="true">' +
      '<polygon points="' + poly(ext) + '" transform="translate(0 1.5)" fill="#041318" fill-opacity=".8" stroke="#041318" stroke-opacity=".8" stroke-width="3" stroke-linejoin="round"/>' +
      '<polygon points="' + poly(ext) + '" fill="#0F2A30" stroke="#0F2A30" stroke-width="3" stroke-linejoin="round"/>' + g + demiG + demiD +
      '<polygon points="' + poly(ext) + '" fill="none" stroke="#0F2A30" stroke-width="1.4" stroke-linejoin="round"/>' +
      '<text x="20" y="' + (21 + fs * 0.36) + '" text-anchor="middle" font-family="Kaven Titre" font-size="' + fs + '" fill="#0F2A30">' + chiffre + '</text></svg>';
  }

   
  function portrait(teinte) {
    var a = id('p');
    return '<svg viewBox="0 0 80 80" aria-hidden="true"><defs><linearGradient id="' + a + '" x1="0" y1="0" x2="0" y2="1">' +
      '<stop offset="0" stop-color="' + (teinte || '#3E6E7B') + '"/><stop offset="1" stop-color="#163640"/></linearGradient></defs>' +
      '<rect width="80" height="80" fill="url(#' + a + ')"/>' +
      '<circle cx="40" cy="31" r="13" fill="#0B2128" fill-opacity=".55"/>' +
      '<path d="M14 80c2-15 12-24 26-24s24 9 26 24z" fill="#0B2128" fill-opacity=".55"/></svg>';
  }

  return { ic: ic, kristal: kristal, flamme: flamme, embleme: embleme, logoJoueur: logoJoueur, insigneNiveau: insigneNiveau, blason: blason, portrait: portrait };
})();

</script>
<script>


var S = {
  mode: 'ordi', stat: null, etat: null, extra: null, chambre: null, erreur: null,
  ecran: 'accueil', sous: '', recu: 0, photos: {}, demandees: {}, rendus: {}, rendusDemandes: {}, logos: {}, tenues: null, tenueSel: 0, vehicule: null, vehSel: 0,
  attente: {}, dialogue: null, nouveau: true, anime: false, differe: false,
  classement: { critere: 'ca_semaine', portee: 'domaine' }, choixDomaine: 'logistique', stockCommande: 0,
  soiree: null, soireeRecu: 0, soireeTheme: 0, soireeMinutes: 0,
  pret: false, debut: Date.now(), zoomJeu: false
};
var PAGES = {};

 
function esc(s) {
  return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) {
    return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
  });
}
function nb(x) { x = Number(x); return isFinite(x) ? x : 0; }
function fmt(n) { n = Math.round(nb(n)); var s = String(Math.abs(n)).replace(/\B(?=(\d{3})+(?!\d))/g, ' '); return (n < 0 ? '-' : '') + s; }
function argent(n) { return '<span class="nb">' + fmt(n) + ' $</span>'; }
function kr(n) { return '<span class="kr">' + IC.kristal() + '<span>' + fmt(n) + '</span></span>'; }
function ic(n, c) { return IC.ic(n, c); }
function court(n) {
  n = nb(n);
  if (Math.abs(n) >= 1e6) return (Math.round(n / 1e5) / 10).toString().replace('.', ',') + ' M$';
  if (Math.abs(n) >= 1e4) return Math.round(n / 1000) + ' k$';
  return fmt(n) + ' $';
}
function cellules(n, suffixe) {
  return '<span class="nb">' + fmt(n) + (suffixe ? '<span class="suf">' + suffixe + '</span>' : '') + '</span>';
}
 
function duree(s) {
  s = Math.max(0, Math.ceil(nb(s)));
  if (s >= 3600) { var h = Math.floor(s / 3600), m = Math.ceil((s % 3600) / 60); if (m === 60) { h++; m = 0; } return h + ' h' + (m ? ' ' + (m < 10 ? '0' : '') + m : ''); }
  if (s >= 60) return Math.ceil(s / 60) + ' min';
  return s + ' s';
}
function dureeRef(min) {
  min = nb(min);
  var m = Math.floor(min), s = Math.round((min - m) * 60);
  return (m ? m + ' min' : '') + (s ? (m ? ' ' : '') + s + (m ? '' : ' s') : '');
}
function heure(ts) {
  var d = new Date(ts);
  return d.getHours() + ' h ' + (d.getMinutes() < 10 ? '0' : '') + d.getMinutes();
}
function romain(n) { return ['', 'I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X'][n] || String(n); }
function pluriel(n, mot, motPl) { return fmt(n) + ' ' + (Math.abs(n) > 1 ? (motPl || mot + 's') : mot); }

 
function act(nom, donnees) {
  donnees = donnees || {};
  if (window.gmod && typeof gmod.action === 'function') { gmod.action(String(nom), JSON.stringify(donnees)); return; }
  if (window.APERCU && typeof APERCU.action === 'function') APERCU.action(nom, donnees);
}

var KO = {
  recevoir: function (type, d) {
    try { recevoir(type, d); } catch (e) { if (window.console) console.log('[ordi] ' + type + ' : ' + e.message); }
  },
  taille: function (largeur, hauteur, zoom) {
    S.zoomJeu = true;
    S.taille = [largeur, hauteur, zoom];
    poserTaille();
  }
};



function poserTaille() {
  var W = S.mode === 'chambre' ? 1920 : 1600, H = S.mode === 'chambre' ? 1080 : 900;
  var t = S.taille || [W, H, 1];
  var vw = window.innerWidth, vh = window.innerHeight;
  var mesure = vw > 0 && vh > 0;
  var z = mesure ? Math.min(vw / W, vh / H) : (t[2] || 1);
  document.documentElement.style.zoom = z;
  var e = document.getElementById('ecran');
  if (!e) return;
  var lw = mesure ? vw / z : (t[0] || W), lh = mesure ? vh / z : (t[1] || H);
   
  e.style.transform = 'translate(' + Math.round((lw - W) / 2 * z) / z + 'px,' + Math.round((lh - H) / 2 * z) / z + 'px)';
}
window.KO = KO;

function recevoir(type, d) {
  if (type === 'mode') {
    S.mode = d === 'chambre' ? 'chambre' : 'ordi'; S.tablette = d === 'tablette'; S.nouveau = true;
    
    document.documentElement.style.background = document.body.style.background = S.mode === 'chambre' ? 'transparent' : '';
    

    if (S.taille) KO.taille(S.taille[0], S.taille[1], S.taille[2]);
    rendre(); return;
  }
  if (type === 'statique') { S.stat = d; rendre(); return; }
  if (type === 'etat') {
    S.etat = d || null; S.recu = Date.now(); S.erreur = null;
    if (S.anime) { S.differe = true; return; }
    rendre(); return;
  }
  

  if (type === 'guide') { guider(d); rendre(); return; }
  if (type === 'extra') {
    S.extra = d || null;
    if (d && d.guide) guider(d.guide);
    if (d && d.ordre && d.ordre.texte) toast(d.ordre.texte, d.ordre.ok ? 'ok' : 'erreur');
    if (S.anime) { S.differe = true; return; }
    rendre(); return;
  }
  if (type === 'chambre') { S.chambre = d || null; S.erreur = null; S.bravo = null; S.achatEnCours = null; rendre(); return; }
  

  if (type === 'bourse') {
    if (!S.chambre || !d) return;
    var change = false;
    if (d.portefeuille != null && d.portefeuille !== S.chambre.portefeuille) { S.chambre.portefeuille = d.portefeuille; change = true; }
    if (d.kristaux != null && d.kristaux !== S.chambre.kristaux) { S.chambre.kristaux = d.kristaux; change = true; }
    if (change && !S.achatEnCours && !S.bravo) rendre();
    return;
  }
  if (type === 'soiree') {
    S.soiree = d || null; S.soireeRecu = Date.now();
    if (d && d.texte) toast(d.texte, d.ok ? 'ok' : 'erreur');
    if (!S.anime) rendre();
    return;
  }
  if (type === 'vehicule') {
    var ancien = S.vehicule; S.vehicule = d || null;
    if (ancien && d) (d.paliers || []).forEach(function (p, i) {   
      var a = (ancien.paliers || [])[i];
      if (a && (a.carrosserie !== p.carrosserie || a.modele !== p.modele)) { delete S.rendus['vehicule' + (i + 1)]; delete S.rendusDemandes['vehicule' + (i + 1)]; }
    });
    if (!S.anime) rendre();
    return;
  }
  if (type === 'vehicule_reponse') {
    var tx = S.attente.vehicule; delete S.attente.vehicule;
    if (d && d.ok === false) toast(d.texte || 'Ce n\'est pas possible pour le moment.', 'erreur');
    else if (d && (d.texte || tx)) toast(d.texte || tx, 'ok');
    return;
  }
  if (type === 'tenues') {
    d = d || {};
    if (d.catalogue && !d.catalogue.aucune) S.tenues = d.catalogue;
    var t = S.attente.tenue; delete S.attente.tenue;
    if (t && d.ok === false && d.texte) toast(d.texte, 'erreur'); else if (t && d.ok) toast(t, 'ok');
    if (!S.anime) rendre();
    return;
  }
  if (type === 'reponse') { reponse(d || {}); return; }
  if (type === 'photo') { if (d && d.id) { S.photos[d.id] = d.src || false; poserPhotos(); poserObjets(d.id); } return; }
  if (type === 'logo') { if (d && d.id != null) { S.logos[d.id] = d.src || false; rendre(); } return; }
  if (type === 'rendu') {
    if (!d || !d.quoi) return;
    var cle = d.quoi + (d.palier ? d.palier : '');
    if (d.src !== undefined) { S.rendus[cle] = d.src || false; rendre(); return; }   
    matter(cle, d.noir, d.blanc); return;
  }
  if (type === 'erreur') { S.erreur = String(d || 'Ton entreprise ne répond pas.'); rendre(); return; }
  if (type === 'afficher') { S.nouveau = true; rendre(); return; }
}



function guider(g) {
  if (!g || g.etape !== 'commande' || S.guideVu) return;
  S.guideVu = true; S.ecran = 'missions'; S.sous = '';
  toast('Bienvenue, patron. Clique sur « Prendre » pour lancer ta première commande.', 'ok');
}



function matter(quoi, noir, blanc) {
  if (!noir || !blanc) { S.rendus[quoi] = false; rendre(); return; }
  var a = new Image(), b = new Image(), n = 0;
  function fin() {
    if (++n < 2) return;
    var w = a.naturalWidth, h = a.naturalHeight;
    if (!w || !h || w !== b.naturalWidth || h !== b.naturalHeight) { S.rendus[quoi] = false; return; }
    var c = document.createElement('canvas'); c.width = w; c.height = h;
    var x = c.getContext('2d');
    x.drawImage(a, 0, 0); var A = x.getImageData(0, 0, w, h);
    x.clearRect(0, 0, w, h); x.drawImage(b, 0, 0);
    var B = x.getImageData(0, 0, w, h).data, p = A.data, pleins = 0;
    for (var i = 0; i < p.length; i += 4) {
      var al = 765 - (B[i] - p[i]) - (B[i + 1] - p[i + 1]) - (B[i + 2] - p[i + 2]);
      if (al < 8) { p[i] = p[i + 1] = p[i + 2] = p[i + 3] = 0; continue; }
      if (al < 765) { var f = 765 / al; p[i] = Math.min(255, p[i] * f); p[i + 1] = Math.min(255, p[i + 1] * f); p[i + 2] = Math.min(255, p[i + 2] * f); }
      p[i + 3] = Math.min(255, Math.round(al / 3));
      if (p[i + 3] > 24) pleins++;
    }
    if (pleins < w * h * 0.01) { S.rendus[quoi] = false; return; }
    x.putImageData(A, 0, 0);
    S.rendus[quoi] = c.toDataURL('image/png');
    rendre();
  }
  a.onload = b.onload = fin;
  a.onerror = b.onerror = function () { S.rendus[quoi] = false; };
  a.src = noir; b.src = blanc;
}

 
var TEXTES_OK = {
  niveau: 'Niveau débloqué.', prestige: 'Prestige débloqué.', materiel: 'Chantier lancé.', sauter: 'Terminé tout de suite.',
  embaucher: 'Embauché.', former: 'Formation lancée.', renvoyer: 'Poste libéré.', stock: 'Commande passée : le fournisseur arrive.',
  relancer: 'Nouvelle quête tirée.',
  nom: 'Demande envoyée.', logo: 'Image envoyée aux fondateurs.',
  auto_stock: 'Réglage enregistré.', acheter: 'Bienvenue dans ton entreprise.', revendre: 'Entreprise revendue : l\'argent est sur toi.'
};
function reponse(r) {
  var a = r.action || '';
  if (a === 'encaisser') { finEncaisser(r); return; }
  if (r.code === 'confirmer') {
    var d = S.attente[a] || {};
    

    var poche = E().portefeuille;
    if (poche != null && nb(poche) < nb(r.montant)) {
      delete S.attente[a];
      toast('Il te manque ' + fmt(nb(r.montant) - nb(poche)) + ' $ en poche : retire-les à un distributeur, puis reviens.', 'erreur');
      return;
    }
    dialogue({
      titre: 'Prendre le reste sur toi ?',
      texte: 'La caisse ne suffit pas. Il manque <b>' + argent(r.montant) + '</b> : ils seront pris dans ton portefeuille.',
      ok: 'Payer ' + fmt(r.montant) + ' $ de ma poche', okClasse: 'argent',
      siOk: function () { var x = {}; for (var k in d) x[k] = d[k]; x.confirme = 1; act(a, x); }
    });
    return;
  }
  var envoye = S.attente[a];
  delete S.attente[a];
  if (a === 'acheter') S.achatEnCours = null;
   
  if (a === 'revendre') rendre();
   
  if (a === 'acheter' && (r.code === 'ok' || r.code === 'licence') && S.mode === 'chambre' && envoye) {
    S.bravo = { id: envoye.domaine, neuf: true }; rendre(); return;
  }
  if (a === 'acheter' && S.mode === 'chambre') rendre();
  if (r.code === 'ok' || r.code === 'licence') {
    toast(TEXTES_OK[a] || 'C\'est fait.', 'ok');
  } else {
    toast(r.texte || 'Ce n\'est pas possible pour le moment.', 'erreur');
  }
}
function demander(nom, donnees) { S.attente[nom] = donnees || {}; act(nom, donnees || {}); }

 
function C() { return (S.stat && S.stat.cfg) || {}; }
function Dom() { return (S.stat && S.stat.domaine) || {}; }
function X() { return S.extra || {}; }
function E() { return S.etat || {}; }
function niveau() { return Math.max(1, Math.min(50, nb(E().niveau) || 1)); }
function xpPour(n) { var t = C().xp || []; return nb(t[Math.max(0, Math.min(t.length, n) - 1)]); }
function prixNiveau(n) { var t = C().prix || []; return nb(t[n - 1]); }
function valeurMinute(n) { var t = C().valeur_minute || []; return nb(t[(n || niveau()) - 1]); }
function multPrestige() { return 1 + nb(E().prestige) * nb((C().prestige || {}).bonus || 0.01); }


function multVIP() { var v = nb(E().vip); return v > 1 ? v : 1; }
function rangs() { return Dom().rangs || []; }
function rangDe(n) { var r = rangs(), k = 1; for (var i = 0; i < r.length; i++) if (n >= nb(r[i].niveau)) k = i + 1; return k; }
function rangNom(k) { var r = rangs()[(k || nb(E().rang) || 1) - 1]; return r ? r.nom : ''; }
function rangFin(k) { var r = rangs(); return k < r.length ? nb(r[k].niveau) - 1 : 50; }


function actions() { return Dom().actions || []; }
function actionDe(id) { var l = actions(); for (var i = 0; i < l.length; i++) if (l[i].id === id) return l[i]; return null; }
function cmdServeur() { return X().commandes || null; }
function commandesListe() { var c = cmdServeur(); return c && c.liste ? c.liste : []; }
function commandeDe(id) { var l = commandesListe(); for (var i = 0; i < l.length; i++) if (l[i].id === id) return l[i]; return null; }
function commandesOuvertes() {
  var l = commandesListe();
  if (l.length) return l.filter(function (c) { return c.ouverte; }).length;
  var n = niveau(); return actions().filter(function (a) { return nb(a.niveau) <= n; }).length;
}


function variantesDe(id) {
  var a = actionDe(id);
  if (a && a.variantes && a.variantes.length) return a.variantes.map(function (v) { return { niveau: nb(v.niveau), texte: String(v.texte || '') }; });
  var out = [], NIV = Dom().niveaux || [], l = actions().slice().sort(function (x, y) { return nb(x.niveau) - nb(y.niveau); });
  NIV.forEach(function (nv, i) {
    (nv.variantes || []).forEach(function (t) {
      var lv = i + 1, k = null;
      l.forEach(function (x) { if (nb(x.niveau) <= lv) k = x; });
      if (k && k.id === id) out.push({ niveau: lv, texte: String(t).replace(/^.*? · /, '') });
    });
  });
  return out;
}
 
function variantesDuNiveau(lv) {
  var out = [];
  actions().forEach(function (a) { variantesDe(a.id).forEach(function (v) { if (v.niveau === lv) out.push({ commande: a, texte: v.texte }); }); });
  return out;
}
function multMateriel() {
  var m = E().materiel || {}, b = nb((C().materiel || {}).bonus || 0.04);
  return 1 + b * (nb(m.A) + nb(m.B));
}
 
function chrono(s) { s = Math.max(0, Math.round(nb(s))); return Math.floor(s / 60) + ':' + (s % 60 < 10 ? '0' : '') + (s % 60); }
 
function ench(n) { var p = nb((cmdServeur() || {}).ench_pas || 0.02); return '×' + (1 + nb(n) * p).toFixed(2).replace('.', ','); }
function etatService() {
  var e = E().etat, c = cmdServeur() || {}, ec = c.en_cours;
  if (ec) return { cle: 'actif', t: 'En commande', s: '« ' + ec.titre + ' » · étape ' + nb(ec.etape) + ' sur ' + nb(ec.etapes) };
  if (e === 'afk') return { cle: 'afk', t: 'Absent', s: 'Immobile ou au Salon AFK : rien n\'entre dans la caisse.' };
  if (c.pause) return { cle: 'autonomie', t: 'En pause', s: 'Tes commandes sont en pause : reprends-les depuis la page Commandes.' };
  if (e === 'actif') return { cle: 'actif', t: 'En service', s: 'Tu travailles : ton entreprise rapporte le plus.' };
  if (X().metier_autorise === false) return { cle: 'autonomie', t: 'Autonomie', s: 'Passe Citoyen ou un métier légal pour lancer des missions. Tes employés tournent seuls.' };
  var ou = 'Prends une commande sur la page Commandes pour travailler.';
  if (e === 'inactif') return { cle: 'autonomie', t: 'Autonomie', s: 'Ton équipe tourne sans toi. ' + ou };
  return { cle: 'autonomie', t: 'Autonomie', s: 'Ton équipe tourne sans toi.' };
}
 
function reste(x) { if (!x) return 0; return Math.max(0, nb(x.reste) - (Date.now() - S.recu) / 1000); }
function prixSaut(s) { return Math.ceil(Math.max(0, s) / 60) * nb(C().kristaux_minute || 2); }
function stockPart() { var e = E(); var c = nb(e.capacite) || 1; return Math.max(0, Math.min(1, nb(e.stock) / c)); }
function heuresStock(parHeure) { return parHeure > 0 ? nb(E().stock) / parHeure * 3600 : 0; }
 
function consoSansToi() { return nb(E().ca_h) / nb((C().stock || {}).ca_par_unite || 1000); }
function consoActif() { return (nb(E().ca_h) + valeurMinute() * 45 * multMateriel() * multVIP()) / nb((C().stock || {}).ca_par_unite || 1000); }
function revenuActif() {
  var o = C().objectif_actif || [];
  return Math.max(nb(o[niveau() - 1]) * multPrestige() * multVIP(), nb(E().autonomie_h));
}


function argentMinutes(min) {
  return nb(min) * valeurMinute() / (nb(C().recalage) || 1) * nb((C().quetes || {}).part_argent || 0.8) * multPrestige() * multVIP();
}
function quetePrix(per, coffre) {
  var q = (C().quetes || {})[per] || {};
  var min = coffre ? q.coffre_minutes_argent : q.minutes_argent;
  return { xp: nb(coffre ? q.coffre_xp : q.xp), argent: argentMinutes(min) };
}
function aEntreprise() { return S.etat && !S.etat.aucune; }

 
var LIEUX = window.LIEUX || {};
function lieu(id) { return LIEUX[id] || null; }


var CARTE = null;
function carte() {
  if (CARTE) return CARTE;
  var st = getComputedStyle(document.documentElement);
  function v(n, d) { var x = parseFloat(st.getPropertyValue(n)); return isFinite(x) ? x : d; }
  CARTE = { x0: v('--carte-x0', -12400), x1: v('--carte-x1', 14600), y0: v('--carte-y0', -11000), y1: v('--carte-y1', 12200),
    w: v('--carte-l', 1688), h: v('--carte-h', 1450) };
  return CARTE;
}
 
function plan(cx, cy, largeur, w, h) {
  var K = carte(), upp = (K.x1 - K.x0) / K.w;
  var hm = largeur * h / w, wx0 = cx - largeur / 2, wy1 = cy + hm / 2, s = w / (largeur / upp);
  return 'background-size:' + (K.w * s).toFixed(1) + 'px ' + (K.h * s).toFixed(1) + 'px;' +
    'background-position:' + (-(wx0 - K.x0) / upp * s).toFixed(1) + 'px ' + (-(K.y1 - wy1) / upp * s).toFixed(1) + 'px;';
}


function photo(id, w, h, extra, cls) {
  var l = lieu(id) || { x: 0, y: 0, nom: '' };
  var src = S.photos[id];
  if (src === undefined && !S.demandees[id] && id) { S.demandees[id] = true; photosADemander.push(id); }
  var cartouche = h >= 100 ? '<div class="cartouche">' + ic('photo') + '<span>' + esc(l.court || l.nom || '') + '</span></div>' : '';
  return '<div class="photo' + (src ? '' : ' vide') + (cls ? ' ' + cls : '') + '" data-photo="' + esc(id) + '" data-l="' + w + '" data-h="' + h + '" style="width:' + w + 'px;height:' + h + 'px">' +
    (src ? '<img src="' + esc(src) + '" alt="" onerror="photoRatee(this)">' : '<div class="plan" style="' + plan(l.x, l.y, 3600, w, h) + '"></div><div class="plan-voile"></div><span class="repere" style="left:' + (w / 2) + 'px;top:' + (h / 2) + 'px"></span>' + cartouche) +
    (extra || '') + '<span class="filet-int"></span></div>';
}
var photosADemander = [];
function demanderPhotos() {
  while (photosADemander.length) act('photos', { ids: photosADemander.splice(0, 12) });
}
function photoRatee(img) {
  var p = img.parentNode, id = p && p.getAttribute('data-photo');
  if (id) { S.photos[id] = false; poserPhotos(); }
}
window.photoRatee = photoRatee;
 
function poserPhotos() {
  var l = document.querySelectorAll('[data-photo]');
  for (var i = 0; i < l.length; i++) {
    var el = l[i], id = el.getAttribute('data-photo'), src = S.photos[id];
    var a = el.querySelector('img');
    if (src && (!a || a.getAttribute('src') !== src)) {
      var w = +el.getAttribute('data-l'), h = +el.getAttribute('data-h');
      var tmp = document.createElement('div');
      var extra = '';
      for (var c = el.firstChild; c; c = c.nextSibling) {
        if (c.nodeType === 1 && /(^| )(ombre-bas|legende|surimpr)( |$)/.test(c.className)) extra += c.outerHTML;
      }
      tmp.innerHTML = photo(id, w, h, extra, el.className.replace(/(^| )(photo|vide)(?= |$)/g, '').trim());
      el.parentNode.replaceChild(tmp.firstChild, el);
    } else if (src === false && a) {
      var w2 = +el.getAttribute('data-l'), h2 = +el.getAttribute('data-h'), tmp2 = document.createElement('div');
      tmp2.innerHTML = photo(id, w2, h2);
      el.parentNode.replaceChild(tmp2.firstChild, el);
    }
  }
}

 
function emblemeDe(id) {
  var src = id != null ? S.logos[id] : null;
  if (src) return '<img class="logo-img" src="' + esc(src) + '" alt="">';
  return IC.embleme();
}
function monEmbleme() { return emblemeDe(E().id); }

 
function nav() {
  var e = E(), n = niveau(), l = [];
  var ouvertes = commandesOuvertes();
  var qj = ((e.quetes || {}).jour || {}).liste || [];
  var faites = qj.filter(function (q) { return q.fait; }).length;
  var place = (X().classement || {}).place;
  var nbEmp = (e.employes || []).length, postes = ((C().employes || {}).postes || []).length || 6;
  var contrats = nb((C().contrats || {}).niveau || 20);
  l.push(['accueil', 'Accueil', 'accueil']);
  l.push(['missions', 'Commandes', 'missions', ouvertes ? String(ouvertes) : '']);
  if (Dom().page) l.push([Dom().page.id, Dom().page.nom, Dom().page.ic || 'quais']);
  l.push(0);
  l.push(['progression', 'Progression', 'progression', nb(e.prets) > 0 ? String(nb(e.prets)) : '', nb(e.prets) > 0]);
  l.push(['quetes', 'Quêtes et série', 'quetes', qj.length ? faites + '/' + qj.length : '']);
  l.push(['classement', 'Classements', 'classement', place ? place + 'e' : '']);
  l.push(0);
  l.push(['stock', 'Stock', 'stock', Math.round(stockPart() * 100) + ' %', stockPart() < nb((C().stock || {}).alerte || 0.2) ? 'bas' : false]);
  l.push(['materiel', 'Matériel', 'materiel', e.chantier ? duree(reste(e.chantier)) : '']);
  l.push(['equipe', 'Équipe', 'equipe', nbEmp + '/' + postes]);
  l.push(['comptes', 'Comptes', 'comptes']);
  l.push(0);
  l.push(['entreprise', 'Mon entreprise', 'entreprise']);
  
  var ctr = X().contrats || {}, recus = (ctr.recus || []).length;
  l.push(['contrats', 'Contrats', 'contrats', n < contrats ? 'niv. ' + contrats : recus ? String(recus) : ctr.actif ? 'en cours' : '', recus > 0, n < contrats]);
  return l;
}
function rail(actif) {
  var e = E(), ser = (e.serie || {}).jours;
  var h = '<aside class="rail"><div class="marque"><span class="embleme">' + monEmbleme() + '</span><div><div class="nom">' + esc(e.nom || 'Ton entreprise') + '</div>' +
    '<div class="sous"><span class="nb">' + esc(rangNom()) + ' ·</span> <span class="nb">niv. ' + niveau() + (nb(e.prestige) ? ' · ' + romain(nb(e.prestige)) : '') + '</span></div></div></div><nav class="nav">';
  nav().forEach(function (n) {
    if (!n) { h += '<span class="groupe"></span>'; return; }
    var cls = (n[0] === actif ? 'actif' : '') + (n[5] ? ' ferme' : '');
    var cpt = n[3] ? '<span class="cpt' + (n[4] ? ' vif' : '') + (n[4] === 'bas' ? ' bas' : '') + '">' + (n[5] ? ic('cadenas', 'mini') + ' ' : '') + n[3] + '</span>' : '';
    h += '<button class="' + cls + '" data-ecran="' + n[0] + '">' + ic(n[2]) + '<span>' + n[1] + '</span>' + cpt + '</button>';
  });
  var depuis = X().cree ? Math.max(0, Math.floor((nb(X().serveur_t) - nb(X().cree)) / 86400)) : null;
  h += '</nav><div class="joueur"><span class="avatar">' + IC.portrait('#5A8794') + '</span><div><div class="qui">' + esc(e.pseudo || '') + '</div>' +
    '<div class="ou">' + (depuis === null ? 'Patron' : depuis < 1 ? 'Patron depuis aujourd\'hui' : 'Patron depuis ' + pluriel(depuis, 'jour')) + (ser ? '' : '') + '</div></div></div>' +
    '<div class="quitter"><span class="touche">Échap</span><span>pour quitter l\'ordi</span></div></aside>';
  return h;
}
function puces(sansCaisse) {
  var e = E(), sv = etatService(), pc = Math.round(stockPart() * 100);
  var h = '<span class="puce etat-' + sv.cle + '" title="' + esc(sv.s) + '"><span class="point"></span><b>' + sv.t + '</b></span>';
  if (nb((e.serie || {}).jours)) h += '<span class="puce" title="Série de connexion">' + IC.flamme() + '<b>' + pluriel(nb(e.serie.jours), 'jour') + '</b></span>';
  h += '<span class="puce' + (pc < 20 ? ' bas' : '') + '" title="Stock">Stock <span class="jauge-mini"><i style="width:' + pc + '%"></i></span><b>' + pc + ' %</b></span>';
  if (e.kristaux != null) h += '<span class="puce">' + kr(e.kristaux) + '</span>';
  if (!sansCaisse) h += '<span class="puce caisse">Caisse <span class="somme nb">' + fmt(Math.floor(nb(e.caisse))) + ' $</span><button data-act="encaisser-vite">Encaisser</button></span>';
  return h;
}

 
function rendre() {
  var ecran = document.getElementById('ecran');
  if (!ecran) return;
  var garde = garderChamps(ecran);
  var nouveau = S.nouveau; S.nouveau = false;
  ecran.className = 'ecran' + (S.mode === 'chambre' ? ' hd chambre' : '') + (nouveau ? '' : ' fige');
  var r;
  if (S.mode === 'chambre') r = PAGES.chambre();
  else if (S.erreur && !aEntreprise()) r = PAGES.erreur();
  else if (!S.etat || !S.stat) r = PAGES.chargement();
  else if (S.etat.aucune) r = PAGES.aucune();
  else r = (PAGES[S.ecran] || PAGES.accueil)(S.sous);
  if (r.plein) {
    ecran.innerHTML = '<div class="fond' + (r.fond ? ' ' + r.fond : '') + '"></div><div class="voile ' + (r.voile || '') + '"></div><div class="grain"></div>' + r.corps;
  } else {
    ecran.innerHTML = '<div class="fond"></div><div class="voile"></div><div class="grain"></div>' + (r.sansRail ? '' : rail(r.nav || S.ecran)) +
      '<main class="page' + (r.sansRail ? ' seule' : '') + '"><header class="tete"><h1>' + r.titre + '</h1>' + (r.sous ? '<span class="sous-titre">' + r.sous + '</span>' : '') +
      '<div class="etats">' + (r.tete !== undefined ? r.tete : puces(r.sansCaisse)) + '</div></header><section class="corps">' + r.corps + '</section></main>';
  }
  if (S.dialogue) ecran.insertAdjacentHTML('beforeend', dialogueHTML(S.dialogue));
  if (S.toastHTML) ecran.insertAdjacentHTML('beforeend', S.toastHTML);
  lier(ecran);
  if (r.apres) r.apres(ecran);
  ajusterApercu();
  rendreChamps(ecran, garde);
  demanderPhotos();
  document.body.setAttribute('data-pret', '1');
}
 
function garderChamps(r) {
  var g = { v: {}, focus: null };
  var l = r.querySelectorAll('input[id]');
  for (var i = 0; i < l.length; i++) g.v[l[i].id] = l[i].value;
  if (document.activeElement && document.activeElement.id && document.activeElement.tagName === 'INPUT') {
    g.focus = document.activeElement.id; g.sel = document.activeElement.selectionStart;
  }
  return g;
}
function rendreChamps(r, g) {
  for (var id in g.v) { var el = document.getElementById(id); if (el && el.type !== 'range') { el.value = g.v[id]; if (el.oninput) el.oninput(); } }
  if (g.focus) { var f = document.getElementById(g.focus); if (f) { f.focus(); try { f.setSelectionRange(g.sel, g.sel); } catch (e) {} } }
}
function aller(nom, sous) {
  if (!PAGES[nom]) return;
  S.ecran = nom; S.sous = sous || ''; S.nouveau = true; S.dialogue = null;
  if (nom === 'classement' || nom === 'comptes' || nom === 'quais' || nom === 'entreprise' || nom === 'showroom' || nom === 'soirees' || nom === 'missions' || nom === 'accueil')
    act('extra', { page: nom, critere: S.classement.critere, portee: S.classement.portee });
  if (nom === 'soirees') act('soiree', { ordre: 0 });
  if (nom === 'entreprise' && sous === 'tenues') act('tenue_catalogue', {});
  if (nom === 'entreprise' && sous === 'vehicule') act('vehicule_etat', {});
  rendre();
}
function lier(r) {
  var l = r.querySelectorAll('[data-ecran]'), i;
  for (i = 0; i < l.length; i++) (function (b) { b.addEventListener('click', function () { aller(b.getAttribute('data-ecran'), b.getAttribute('data-sous') || ''); }); })(l[i]);
  l = r.querySelectorAll('[data-act]');
  for (i = 0; i < l.length; i++) (function (b) {
    b.addEventListener('click', function (ev) { ev.stopPropagation(); if (b.disabled || b.classList.contains('off')) return; geste(b.getAttribute('data-act'), b); });
  })(l[i]);
}

 
function geste(nom, b) {
  var a = b.getAttribute('data-a'), bb = b.getAttribute('data-b');
  switch (nom) {
    case 'encaisser': case 'encaisser-vite': encaisser(); return;
    case 'niveau': demander('niveau', {}); return;
    case 'prestige': demander('prestige', {}); return;
    case 'materiel': demander('materiel', { ligne: a }); return;
    case 'sauter': confirmerSaut(a); return;
    case 'embaucher': demander('embaucher', { poste: +a }); return;
    case 'former': demander('former', { poste: +a }); return;
    case 'renvoyer':
      dialogue({ titre: 'Renvoyer ' + esc(bb || '') + ' ?', texte: 'Le poste se libère. Rien n\'est rendu (embauche et formations).', ok: 'Renvoyer', okClasse: 'danger',
        siOk: function () { demander('renvoyer', { poste: +a }); } });
      return;
    case 'stock': demander('stock', { unites: +a || S.stockCommande }); return;
    case 'auto_stock': demander('auto_stock', { on: a === '1' }); return;
    case 'relancer': demander('relancer', { index: +a }); return;
    case 'commande': ordreCommande(a, bb, b); return;
    case 'y_aller':
      var L = lieu(a);
      if (L) act('y_aller', { lieu: a, x: L.x, y: L.y, z: L.z, nom: L.court || L.nom });
      return;
    case 'vehicule_voir': S.vehSel = +a; rendre(); return;
    case 'vehicule_sortir': S.attente.vehicule = 'Ton véhicule est sorti.'; act('vehicule_sortir', { palier: +a }); return;
    case 'vehicule_ranger': S.attente.vehicule = 'Véhicule rangé.'; act('vehicule_ranger', {}); return;
    case 'vehicule_klaxon': act('vehicule_klaxon', { choix: +a }); return;
    case 'vehicule_couleur':
      var vp = (S.vehicule.paliers || [])[vehiculePalier() - 1] || {};
      act('vehicule_couleurs', { palier: vehiculePalier(), carrosserie: a === 'carrosserie' ? +bb : nb(vp.carrosserie), bande: a === 'bande' ? +bb : nb(vp.bande) });
      return;
    case 'vehicule_acheter':
      var vpal = a === 'flocage' ? vehiculePalier() : 0;
      dialogue({ titre: 'Acheter : ' + esc(b.getAttribute('data-nom') || '') + ' ?', texte: 'Payé en Kristaux, à toi pour toujours dans ce domaine, même si tu revends ton entreprise.',
        ok: 'Payer ' + fmt(b.getAttribute('data-prix')) + ' Kristaux', okClasse: 'kristaux',
        siOk: function () { S.attente.vehicule = 'Acheté : c\'est à toi.'; act('vehicule_acheter', { quoi: a, palier: vpal }); } });
      return;
    case 'contrat':
      
      if (a === 'accepter') {
        var KC = C().contrats || {};
        dialogue({ titre: 'Signer avec ' + esc(b.getAttribute('data-nom') || 'cette entreprise') + ' ?',
          texte: 'Pendant ' + nb(KC.duree_min || 30) + ' min, vos commandes rapportent +' + Math.round(nb(KC.bonus || 0.15) * 100) + ' % à vous deux, jusqu\'à ' + court(KC.plafond_bonus || 60000) + ' chacun. Le jeu paie : rien ne passe de l\'un à l\'autre.',
          ok: 'Signer le contrat', siOk: function () { act('contrat', { quoi: 'accepter', id: +bb }); } });
        return;
      }
      if (a === 'proposer' || a === 'refuser' || a === 'annuler') act('contrat', { quoi: a, id: +bb });
      return;
    case 'soiree_theme': S.soireeTheme = +a; rendre(); return;
    case 'soiree_minutes': S.soireeMinutes = +a; rendre(); return;
    case 'soiree': act('soiree', { ordre: +a, theme: S.soireeTheme, minutes: S.soireeMinutes || nb((Dom().soiree || {}).dans_defaut) || 5 }); return;
    case 'soiree_annuler':
      dialogue({ titre: 'Annuler ta soirée ?', texte: 'L\'annonce a déjà fait le tour de la ville : la prochaine soirée attendra le délai habituel.', ok: 'Annuler la soirée', okClasse: 'danger',
        siOk: function () { act('soiree', { ordre: 3 }); } });
      return;
    case 'tenue_voir': S.tenueSel = +a; rendre(); tenue('tenue_choisir', { palier: +a, variante: choisie(+a) }, ''); return;
    case 'tenue_enfiler': tenue('tenue_enfiler', {}, 'Tenue enfilée.'); return;
    case 'tenue_retirer': tenue('tenue_retirer', {}, 'Tenue retirée.'); return;
    case 'tenue_accessoire': tenue('tenue_accessoire', { id: a, actif: bb === '1' }, ''); return;
    case 'tenue_logo': tenue('tenue_logo', { actif: bb === '1' }, ''); return;
    case 'tenue_variante': varianteTenue(a); return;
    case 'tenue_acheter':
      var pal = tenueAffichee();
      dialogue({ titre: 'Acheter : ' + esc(b.getAttribute('data-nom') || '') + ' ?', texte: 'Payé en Kristaux, à toi pour toujours, même si tu revends ton entreprise.',
        ok: 'Payer ' + fmt(b.getAttribute('data-prix')) + ' Kristaux', okClasse: 'kristaux',
        siOk: function () { tenue('tenue_acheter', { genre: a, palier: pal, id: bb || '' }, 'Acheté : c\'est à toi.'); } });
      return;
    case 'nom': envoyerNom(); return;
    case 'logo': envoyerLogo(); return;
    case 'revente': ouvrirRevente(); return;
    case 'classement': S.classement[a] = bb; act('extra', { page: 'classement', critere: S.classement.critere, portee: S.classement.portee }); rendre(); return;
    case 'choix': if (S.choixDomaine !== a) { S.choixDomaine = a; S.changeDom = true; rendre(); } return;
    case 'acheter': confirmerAchat(a); return;
    case 'reessayer': S.erreur = null; S.debut = Date.now(); act('demande', {}); rendre(); return;
    case 'fermer': act('fermer', {}); return;
    case 'dlg-ok': var d = S.dialogue; fermerDialogue(); if (d && d.siOk) d.siOk(); return;
    case 'dlg-non': fermerDialogue(); return;
    case 'sous': aller(S.ecran, a); return;
  }
}



function ordreCommande(ordre, i, b) {
  var c = cmdServeur() || {};
  if (ordre === 'abandonner') {
    var ec = c.en_cours;
    dialogue({ titre: 'Abandonner la commande ?', texte: (ec ? '« ' + esc(ec.titre) + ' » s\'arrête tout de suite. ' : '') + 'Rien n\'est payé' +
      (nb(c.ench) > 0 ? ' et ton enchaînement (<b>' + ench(c.ench) + '</b>) repart de zéro' : '') + '. Une autre te sera proposée dans un instant.',
      ok: 'Abandonner la commande', okClasse: 'danger', siOk: function () { act('commande', { ordre: 'abandonner' }); } });
    return;
  }
  if (ordre === 'y_aller') { var p = c.poste; if (p) act('y_aller', { lieu: 'poste', x: p.x, y: p.y, z: p.z, nom: p.nom }); return; }
  if (ordre === 'choisir') {
     
    if (b) { b.classList.add('attend'); setTimeout(function () { b.classList.remove('attend'); }, 2000); }
    act('commande', { ordre: 'choisir', i: nb(i) }); return;
  }
  if (ordre === 'pause' || ordre === 'reprendre') act('commande', { ordre: ordre });
}

 
function tenue(nom, donnees, texteOk) { if (texteOk) S.attente.tenue = texteOk; act(nom, donnees); }
function tenueAffichee() {
  var c = S.tenues || {};
  return S.tenueSel || (c.porte ? c.palier_porte : 0) || c.palier || c.palier_max || 1;
}
function choisie(p) { var l = (S.tenues || {}).tenues || []; for (var i = 0; i < l.length; i++) if (l[i].palier === p) return l[i].choisie || ''; return ''; }
function varianteTenue(id) {
  var p = tenueAffichee(), t = null, v = null, l = (S.tenues || {}).tenues || [];
  for (var i = 0; i < l.length; i++) if (l[i].palier === p) t = l[i];
  if (!t) return;
  if (id === 'origine') { tenue('tenue_choisir', { palier: p, variante: 'origine' }, ''); return; }
  (t.variantes || []).forEach(function (x) { if (x.id === id) v = x; });
  if (!v) return;
  if (!t.debloquee) { toast('Cette tenue se débloque au niveau ' + t.niveau + '.', 'erreur'); return; }
  if (v.a) { tenue('tenue_choisir', { palier: p, variante: id }, ''); return; }
  if (!v.vendue) { toast(v.prestige ? 'Offerte au prestige V.' : 'Cette variante n\'est pas en vente pour le moment.', 'erreur'); return; }
  var prix = nb(((S.tenues || {}).prix || {}).couleur);
  dialogue({ titre: 'Variante « ' + esc(v.nom) + ' » ?', texte: 'Pour ta tenue ' + esc(t.nom) + '. Payée une fois, portée aussitôt.',
    ok: 'Payer ' + fmt(prix) + ' Kristaux', okClasse: 'kristaux',
    siOk: function () { tenue('tenue_acheter', { genre: 'couleur', palier: p, id: id }, 'Variante achetée et portée.'); } });
}

function confirmerSaut(quoi) {
  var e = E(), x = quoi === 'formation' ? e.formation : e.chantier;
  var s = reste(x), p = prixSaut(s);
  dialogue({
    titre: 'Terminer maintenant ?',
    texte: 'Il reste <b>' + duree(s) + '</b>. Les Kristaux font sauter le temps, jamais l\'XP ni les niveaux. Le prix exact est recalculé par le serveur à la seconde près (2 par minute restante).',
    ok: 'Terminer pour ' + fmt(p) + ' Kristaux', okClasse: 'kristaux',
    siOk: function () { demander('sauter', { quoi: quoi === 'formation' ? 'formation' : 'chantier' }); }
  });
}
function envoyerNom() {
  var c = document.getElementById('champ-nom'), v = c ? c.value.replace(/^\s+|\s+$/g, '') : '';
  if (v.length < 3 || v.length > 28) { toast('Le nom fait de 3 à 28 caractères.', 'erreur'); return; }
  var prix = nb((C().kristaux || {})[X().nom_perso ? 'renommer' : 'nom_perso']);
  dialogue({ titre: 'Appeler ton entreprise « ' + esc(v) + ' » ?', texte: 'Il apparaît partout tout de suite : ton bureau, tes véhicules, les classements.', ok: 'Payer ' + fmt(prix) + ' Kristaux', okClasse: 'kristaux',
    siOk: function () { demander('nom', { nom: v }); } });
}
function envoyerLogo() {
  var c = document.getElementById('champ-logo'), v = c ? c.value.replace(/^\s+|\s+$/g, '') : '';
  if (!/^https:\/\/(i\.imgur\.com|cdn\.discordapp\.com|media\.discordapp\.net)\//.test(v)) {
    toast('Colle le lien direct de ton image (i.imgur.com ou Discord).', 'erreur'); return;
  }
  demander('logo', { lien: v.slice(0, 400) });
}

 
var enc = null;
function encaisser() {
  var e = E();
  if (S.anime || nb(e.caisse) <= 0) { if (nb(e.caisse) <= 0) toast('La caisse est vide.', 'erreur'); return; }
  var resteJour = nb(e.plafond_jour) - nb(e.encaisse_jour);
  var montant = Math.min(nb(e.caisse), nb((C().caisse || {}).plafond || 5000000), resteJour);
  if (montant <= 0) { toast('Plafond du jour atteint : le reste t\'attend dans la caisse.', 'erreur'); return; }
  enc = { avant: nb(e.caisse), montant: montant };
  act('encaisser', {});
  var b = document.getElementById('encaisser');
  if (b) b.classList.add('attend');
}
function finEncaisser(r) {
  var b = document.getElementById('encaisser');
  if (b) b.classList.remove('attend');
  if (r.code !== 'ok' || !enc) { enc = null; toast(r.texte || 'L\'encaissement n\'est pas passé.', 'erreur'); return; }
  var x = enc; enc = null;
  var racine = document.getElementById('ecran');
  var somme = racine.querySelector('#somme'), verse = racine.querySelector('#verse'), v = racine.querySelector('#versement');
  var hero = racine.querySelector('#hero'), lum = racine.querySelector('#lumiere');
  if (!somme || !hero) { toast('Encaissé : ' + fmt(x.montant) + ' $', 'ok'); return; }
  S.anime = true;
  var dur = Math.max(800, Math.min(2500, 600 + x.montant / 260));
  hero.classList.add('encaisse');
  if (b) b.style.display = 'none';
  if (v) v.style.display = 'flex';
  animer(dur, function (k, brut) {
    somme.innerHTML = cellules(x.avant - x.montant * k, '$');
    if (verse) verse.textContent = '+' + fmt(x.montant * k) + ' $';
    var a = Math.min(1, brut * 5);
    if (v) { v.style.opacity = a; v.style.transform = 'translateY(' + (6 * (1 - a)) + 'px)'; }
    if (lum) lum.style.opacity = 1 + 1.4 * Math.sin(Math.PI * Math.min(1, brut * 1.2));
  }, function () {
    setTimeout(function () { S.anime = false; if (S.differe) { S.differe = false; rendre(); } }, 1600);
  });
}
function adoucir(t) { return 1 - Math.pow(1 - t, 3); }
function animer(dur, f, fin) {
  if (window.APERCU && APERCU.gel !== undefined) { f(adoucir(APERCU.gel), APERCU.gel); return; }
  var t0 = performance.now();
  function pas(t) {
    var k = Math.min(1, (t - t0) / dur);
    f(adoucir(k), k);
    if (k < 1) requestAnimationFrame(pas); else if (fin) fin();
  }
  requestAnimationFrame(pas);
}

 
function dialogue(d) { S.dialogue = d; rendre(); var b = document.querySelector('.dlg [data-act="dlg-ok"]'); if (b) b.focus(); }
function fermerDialogue() { if (!S.dialogue) return; S.dialogue = null; rendre(); }
function dialogueHTML(d) {
  if (d.html) return '<div class="voile-modal"></div>' + d.html;
  return '<div class="voile-modal" data-act="dlg-non"></div><div class="panneau dlg"><div class="t">' + d.titre + '</div><div class="d">' + (d.texte || '') + '</div>' +
    '<div class="pied"><button class="btn second" data-act="dlg-non">' + (d.non || 'Annuler') + '</button><button class="btn ' + (d.okClasse || 'principal') + '" data-act="dlg-ok">' + esc(d.ok || 'Confirmer') + '</button></div></div>';
}
var toastMinuterie = null;
function toast(texte, genre) {
  S.toastHTML = '<div class="toast ' + (genre || 'ok') + '">' + ic(genre === 'erreur' ? 'moins' : 'coche') + '<span>' + esc(texte) + '</span></div>';
  var ecran = document.getElementById('ecran'), vieux = ecran && ecran.querySelector('.toast');
  if (vieux) vieux.parentNode.removeChild(vieux);
  if (ecran) ecran.insertAdjacentHTML('beforeend', S.toastHTML);
  clearTimeout(toastMinuterie);
  toastMinuterie = setTimeout(function () {
    S.toastHTML = null;
    var t = document.querySelector('.toast');
    if (t) { t.classList.add('part'); setTimeout(function () { if (t.parentNode) t.parentNode.removeChild(t); }, 260); }
  }, 4200);
}

 
function rafraichirMinuteurs() {
  if (!S.etat || S.anime) return;
  var l = document.querySelectorAll('[data-rebours]');
  for (var i = 0; i < l.length; i++) {
    var el = l[i], quoi = el.getAttribute('data-rebours'), x = quoi === 'formation' ? E().formation : E().chantier;
    var t = x ? (el.getAttribute('data-format') === 'kr' ? fmt(prixSaut(reste(x))) : duree(reste(x))) : '';
    if (el.textContent !== t) el.textContent = t;
  }
  if (!S.etat && !S.erreur && S.mode === 'ordi' && Date.now() - S.debut > 9000) { S.erreur = 'Ton entreprise ne répond pas.'; rendre(); }
}

 
function ajusterApercu() {
  if (S.zoomJeu) { poserTaille(); return; }
  var e = document.getElementById('ecran');
  if (!e) return;
  var W = S.mode === 'chambre' ? 1920 : 1600, H = S.mode === 'chambre' ? 1080 : 900;
  var k = Math.min(window.innerWidth / W, window.innerHeight / H);
  e.style.transform = 'translate(' + ((window.innerWidth - W * k) / 2) + 'px,' + ((window.innerHeight - H * k) / 2) + 'px) scale(' + k + ')';
}
function demarrer() {
  document.addEventListener('keydown', function (e) {
    if (e.key === 'Escape' || e.keyCode === 27) {
      e.preventDefault();
      if (S.dialogue) { fermerDialogue(); return; }
      act('fermer', {});
    }
     
    if (S.mode === 'chambre' && !S.dialogue && !S.bravo && (e.keyCode === 38 || e.keyCode === 40) && S.chambre) {
      var l = S.chambre.domaines || [], k = 0;
      for (var i = 0; i < l.length; i++) if (l[i].id === S.choixDomaine) k = i;
      var n = l[(k + (e.keyCode === 40 ? 1 : l.length - 1)) % (l.length || 1)];
      if (n) { e.preventDefault(); S.choixDomaine = n.id; S.changeDom = true; rendre(); }
    }
  });
  document.addEventListener('contextmenu', function (e) { e.preventDefault(); });
  document.addEventListener('dragstart', function (e) { e.preventDefault(); });
   
  document.addEventListener('mousedown', function (e) { if (e.target && e.target.tagName === 'INPUT' && e.target.type === 'text') act('clavier', {}); }, true);
  window.addEventListener('resize', ajusterApercu);
  setInterval(rafraichirMinuteurs, 5000);
  rendre();
  ajusterApercu();
  S.pret = true;
  act('pret', {});
}
if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', demarrer); else demarrer();

</script>
<script>



 
var ILL = {
  diable: '<path d="M18 8v34h22"/><path d="M18 8l-5-3"/><rect x="21" y="20" width="15" height="19" rx="1.5"/><path d="M21 28h15"/><circle cx="38" cy="45" r="5"/>',
  transpalette: '<path d="M6 41h33v-7h6"/><path d="M45 34 50 14"/><path d="M47 14h6"/><circle cx="11" cy="45" r="2.6"/><circle cx="33" cy="45" r="2.6"/><circle cx="44" cy="45" r="3.2"/>',
  transpalette_e: '<path d="M6 41h28"/><rect x="34" y="24" width="12" height="17" rx="2"/><path d="M44 24l4-12h5"/><circle cx="11" cy="45" r="2.6"/><circle cx="30" cy="45" r="2.6"/><circle cx="41" cy="45" r="3.4"/><path d="M41 28l-3 5h4l-3 5"/>',
  chariot: '<path d="M12 40V27h17l5-10h4v23"/><path d="M38 8v34M44 8v34M38 12h6"/><path d="M44 38h8"/><path d="M15 27l3-11h9"/><circle cx="16" cy="43" r="4"/><circle cx="31" cy="43" r="4"/>',
  telescopique: '<path d="M6 40V28h18l4-8h6v20"/><path d="M26 26 48 10"/><path d="M48 10h6M51 10v6"/><circle cx="12" cy="43" r="4"/><circle cx="30" cy="43" r="4"/>',
  camionnette: '<path d="M5 38V18h28l8 8h6a3 3 0 0 1 3 3v9"/><path d="M33 18v20M5 38h45"/><path d="M36 21v6h10"/><circle cx="14" cy="40" r="4.4"/><circle cx="40" cy="40" r="4.4"/>',
  fourgon: '<path d="M4 39V12h30l9 10h6a3 3 0 0 1 3 3v14"/><path d="M34 12v27M4 39h48"/><path d="M37 15v8h10"/><circle cx="13" cy="41" r="4.4"/><circle cx="42" cy="41" r="4.4"/>',
  porteur: '<rect x="3" y="10" width="32" height="27" rx="1.5"/><path d="M35 19h8l7 8v10H35"/><path d="M38 22v6h9"/><circle cx="11" cy="40" r="4.2"/><circle cx="23" cy="40" r="4.2"/><circle cx="43" cy="40" r="4.2"/>',
  semi: '<rect x="2" y="12" width="34" height="23" rx="1.5"/><path d="M36 33h3V18h7l7 8v9h-4"/><path d="M41 21v5h8"/><circle cx="9" cy="39" r="3.8"/><circle cx="18" cy="39" r="3.8"/><circle cx="44" cy="39" r="3.8"/>',
  flotte: '<rect x="2" y="12" width="34" height="23" rx="1.5"/><path d="M36 33h3V18h7l7 8v9h-4"/><circle cx="9" cy="39" r="3.8"/><circle cx="18" cy="39" r="3.8"/><circle cx="44" cy="39" r="3.8"/><path d="M19 17l2 4.3 4.7.6-3.4 3.2.8 4.6L19 27.5l-4.1 2.2.8-4.6-3.4-3.2 4.7-.6z"/>',
  etageres: '<path d="M10 6v42M46 6v42M10 18h36M10 31h36M10 44h36"/><rect x="14" y="10" width="9" height="8"/><rect x="26" y="23" width="12" height="8"/><rect x="16" y="36" width="8" height="8"/>',
  racks: '<path d="M6 6v42M28 6v42M50 6v42M6 26h44M6 46h44"/><rect x="9" y="14" width="16" height="12"/><rect x="31" y="34" width="16" height="12"/><path d="M9 26h16M31 46h16" stroke-width="3"/>',
  racks_hauts: '<path d="M8 3v47M28 3v47M48 3v47M8 17h40M8 32h40M8 48h40"/><rect x="11" y="7" width="14" height="10"/><rect x="31" y="22" width="14" height="10"/><rect x="11" y="38" width="14" height="10"/>',
  mezzanine: '<path d="M4 26h48M4 48h48M8 26v22M48 26v22"/><path d="M12 48l14-22"/><path d="M15 43h5M18 38h5M21 33h5"/><rect x="32" y="14" width="10" height="12"/><rect x="30" y="38" width="12" height="10"/>',
  auto: '<path d="M8 4v46M48 4v46M8 17h40M8 31h40M8 45h40"/><rect x="12" y="8" width="10" height="9"/><rect x="30" y="22" width="10" height="9"/><path d="M26 4v46" stroke-dasharray="2 3"/><rect x="22" y="35" width="8" height="6" rx="1"/>',
  outil: '<path d="M14 42 34 22"/><path d="M30 14a8 8 0 0 0 10 10l6-6-4-4-6 6-4-4 6-6a8 8 0 0 0-8 4z"/><path d="M10 46l6-2-2-2z"/>'
};
 
var ILL_DOMAINE = {
  logistique: { A: ['diable', 'transpalette', 'transpalette_e', 'chariot', 'telescopique'], B: ['camionnette', 'fourgon', 'porteur', 'semi', 'flotte'],
    C: ['etageres', 'racks', 'racks_hauts', 'mezzanine', 'auto'] }
};
function ill(n) { return '<svg viewBox="0 0 56 56" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">' + (ILL[n] || ILL.outil) + '</svg>'; }
function illPalier(ligne, p) { var t = (ILL_DOMAINE[Dom().id] || {})[ligne]; return ill(t ? t[p - 1] : 'outil'); }
 
function insecable(s) { return String(s).replace(/(\d) (t|kg|m|m²|m³|km|min|h)(?=$|[\s,.)])/g, '$1\u00a0$2'); }
function nomPalier(ligne, p) { var m = (Dom().materiel || {})[ligne] || {}; return insecable((m.paliers || [])[p - 1] || ('Palier ' + romain(p))); }
function anneau(part, couleur) {
  var deg = Math.round(Math.max(0, Math.min(1, part)) * 360);
  var arc = couleur === 'orange' ? '#D8701C 0deg, #FF9F43 ' + Math.round(deg * 0.55) + 'deg, #FFC27E ' + deg + 'deg' : '#1BB3A9 0deg, #5BE6DA ' + deg + 'deg';
  return 'background:conic-gradient(' + arc + ', rgba(0,8,11,.45) ' + deg + 'deg 360deg);';
}



var LIEU_COMMANDE = {
  log_camionnette: ['@local', 'Au quai de ton entrepôt'], log_camion: ['@local', 'Au quai de ton entrepôt'],
  log_livraison: ['liv_mcdo', 'Tes clients en ville'], log_cargo: ['log_quai_cargo', 'Quai du cargo, au port'],
  btp_petit: ['pc_mairie', 'Places, parkings et cours de la ville'], btp_reno: ['immo_tabac_bd', 'Des pièces à rénover en ville'],
  btp_trois: ['pc_hopital', 'Trois chantiers en ville'], btp_grand: ['gc_chantier', 'Les chantiers de la mairie'],
  boite_comptoir: ['bar_comptoir', 'Le comptoir du Bar'], boite_coup_de_feu: ['bar_salle', 'Le Bar, plein à craquer'],
  boite_nuit_club: ['club_piste', 'Le Club souterrain'], boite_soiree_vip: ['club_vip_sud', 'Les salons VIP du Club'],
  visite: ['immo_residence_1', 'Les biens de la ville'], photos: ['immo_floreal_glacier', 'Les biens à photographier'],
  loyers: ['liv_palais', 'Chez tes locataires'], staging: ['immo_galerie', 'Un bien à vendre'],
  hot_arrivee: ['hotel_accueil', 'La réception du Castelmar'], hot_room_service: ['hotel_cuisine', 'L\'office et les chambres'],
  hot_exigeant: ['hotel_voiturier_depose', 'La marquise du palace'], hot_gala: ['hotel_jardin', 'Le jardin et la salle de gala'],
  auto_preparation: ['auto_atelier', 'L\'atelier de la concession'], auto_essai: ['essai_centre', 'Essai routier en ville'],
  auto_exclusif: ['auto_livraison_vip', 'Le dévoilement, puis la livraison']
};
var LOCAL_DEFAUT = { logistique: 'log_hangar5', btp: 'btp_depot_zino', boite: 'bar_comptoir', immo: 'immo_lascaris', hotel: 'hotel_accueil', auto: 'auto_concession' };
function monLocal() { return (X().local && X().local.id) || LOCAL_DEFAUT[Dom().id] || ''; }
function groupe(g) { var l = []; for (var id in LIEUX) if (LIEUX[id].g === g) l.push(id); return l; }
function lieuCommande(id) { var v = (LIEU_COMMANDE[id] || [])[0] || '@local'; return v === '@local' ? monLocal() : v; }
function legendeCommande(id) { return (LIEU_COMMANDE[id] || [])[1] || ''; }
function distance(id) {
  var l = lieu(id), p = E().pos;
  if (!l || !p) return '';
  var d = Math.sqrt(Math.pow(l.x - p[0], 2) + Math.pow(l.y - p[1], 2)) * 0.0254;   
  return d < 1000 ? Math.round(d / 10) * 10 + ' m' : (Math.round(d / 100) / 10).toString().replace('.', ',') + ' km';
}

 
PAGES.chargement = function () {
  var squelette = '<div class="panneau squelette" style="left:0;top:0;width:776px;height:372px"></div><div class="panneau squelette" style="left:800px;top:0;width:496px;height:372px"></div>' +
    '<div class="panneau squelette" style="left:0;top:396px;width:416px;height:384px"></div><div class="panneau squelette" style="left:440px;top:396px;width:416px;height:384px"></div>' +
    '<div class="panneau squelette" style="left:880px;top:396px;width:416px;height:384px"></div><div class="attente-c"><span class="disque"></span><span>Connexion à ton entreprise…</span></div>';
  return { titre: 'Accueil', tete: '', corps: squelette, sansRail: !S.etat, nav: 'accueil' };
};
PAGES.erreur = function () {
  return { plein: true, voile: 'verrou', corps: '<div class="etat-plein"><span class="tuile-ic grand corail">' + ic('moins') + '</span><div class="t">L\'ordi ne répond pas</div>' +
    '<div class="s">' + esc(S.erreur || 'Ton entreprise ne répond pas.') + ' Ta caisse et ton matériel ne bougent pas : rien n\'est perdu.</div>' +
    '<div class="b"><button class="btn principal" data-act="reessayer">' + ic('relance') + 'Réessayer</button><button class="btn second" data-act="fermer">Fermer</button></div></div>' };
};
PAGES.aucune = function () {
  var mairie = 'chambre_commerce';
  return { plein: true, voile: 'verrou', corps: '<div class="etat-plein"><span class="tuile-ic grand">' + ic('entreprise') + '</span><div class="t">Tu n\'as pas d\'entreprise</div>' +
    '<div class="s">Une entreprise s\'achète à la <b>Chambre de commerce</b>, dans le hall de la mairie. Elle te rapporte même quand tu fais autre chose.</div>' +
    '<div class="b"><button class="btn principal" data-act="y_aller" data-a="' + mairie + '">' + ic('gps') + 'Y aller</button><button class="btn second" data-act="fermer">Fermer</button></div></div>' };
};

 
PAGES.accueil = function () {
  var e = E(), n = niveau(), sv = etatService();
  var resteJour = Math.max(0, nb(e.plafond_jour) - nb(e.encaisse_jour));
  var vide = nb(e.caisse) <= 0;
   
  var caisse = Math.floor(nb(e.caisse));
  var hero = '<div class="panneau hero-caisse entre" id="hero"><div class="lumiere" id="lumiere"></div>' +
    '<div class="lbl"><span>Dans la caisse</span></div>' +
    '<div class="somme' + (fmt(caisse).length >= 11 ? ' tres-long' : fmt(caisse).length >= 9 ? ' long' : '') + '" id="somme">' + cellules(caisse, '$') + '</div>' +
    '<div class="jour">Cette semaine : <b>' + argent(e.ca_semaine) + '</b> de chiffre d\'affaires.</div>' +
    '<div class="debits">' +
      '<div class="debit' + (sv.cle === 'actif' ? ' ici' : '') + '"><div class="t"><span class="point"></span>Quand tu travailles</div><div class="v">' + fmt(revenuActif()) + '<small>$/h</small></div>' +
        '<div class="n">' + (sv.cle === 'actif' ? 'Ce que tu touches maintenant' : 'En service, avec tes commandes') + '</div></div>' +
      '<div class="debit' + (sv.cle !== 'actif' ? ' ici' : '') + '"><div class="t"><span class="vide"></span>Sans toi</div><div class="v">' + fmt(e.autonomie_h) + '<small>$/h</small></div>' +
        '<div class="n">Tes employés, même si tu fais autre chose</div></div>' +
    '</div>' +
    '<div class="action"><button class="btn argent' + (vide || resteJour <= 0 ? ' off' : '') + '" id="encaisser" data-act="encaisser"' + (vide || resteJour <= 0 ? ' disabled' : '') + '>' + ic('envoyer') +
      '<span>' + (vide ? 'Caisse vide' : 'Encaisser') + '</span></button>' +
      '<div class="versement" id="versement"><span class="rond">' + ic('coche') + '</span><div><div class="t1">Dans ton portefeuille</div><div class="t2" id="verse">+0 $</div></div></div>' +
      '<div class="plafond" id="plafond">' + (resteJour > 0 ? 'Tu peux encore encaisser<br><b>' + argent(resteJour) + '</b> aujourd\'hui' : 'Plafond du jour atteint :<br><b>le reste attend</b> dans la caisse') + '</div></div>' +
    '</div>';
  return { titre: 'Accueil', sous: esc(Dom().nom || '') + (X().local ? ' · ' + esc(X().local.nom) : ''), sansCaisse: true,
    corps: hero + prochaineEtape() + carteChantier() + carteQuetes() + carteEquipe() };
};

 
function apportsNiveau(n) {
  var l = (Dom().niveaux || [])[n - 1] || {}, out = [];
  if (l.nouveau_rang) out.push({ ic: 'progression', t: 'Rang ' + rangDe(n) + ' : ' + rangNom(rangDe(n)), s: 'Un nouveau métier dans ton entreprise' });
  if (l.action) { var a = actionDe(l.action); if (a) out.push({ ic: 'action', t: a.nom, s: 'Nouvelle commande · ' + dureeRef(a.minutes_ref) }); }
  variantesDuNiveau(n).forEach(function (v) { out.push({ ic: 'variante', t: v.texte, s: 'Variante de « ' + v.commande.nom + ' »' }); });
  (l.materiel || []).forEach(function (m) {
    var pl = (((C().materiel || {}).paliers || {})[m.ligne] || [])[m.palier - 1] || {};
    out.push({ ic: 'materiel', t: ((Dom().materiel || {})[m.ligne] || {}).nom + ' ' + romain(m.palier) + ' : ' + nomPalier(m.ligne, m.palier), s: pl.prix ? 'À acheter ensuite : ' + court(pl.prix) + ', ' + duree(pl.duree_s) + ' de travaux' : '' });
  });
  if (l.employe) out.push({ ic: 'employe', t: 'Poste : ' + l.employe, s: 'Un employé de plus qui tourne sans toi' });
  if (l.tenue) out.push({ ic: 'tenue', t: 'Tenue ' + l.tenue, s: l.vehicule ? 'Et le véhicule : ' + l.vehicule : 'Gratuite pour ton rang' });
  else if (l.vehicule) out.push({ ic: 'vehicule', t: 'Véhicule : ' + l.vehicule, s: 'Gratuit, à sortir depuis Mon entreprise' });
  (l.bureau || []).forEach(function (b) { out.push({ ic: 'bureau', t: b, s: 'Sur ton bureau' }); });
  if (l.bonus) out.push({ ic: 'eclair', t: l.bonus, s: '' });
  return out;
}


function apportsOuSuite(s) {
  var a = apportsNiveau(s);
  for (var k = s + 1; !a.length && k <= 50; k++) {
    var b = apportsNiveau(k);
    if (b.length) a = b.map(function (x) { return { ic: x.ic, t: x.t, s: 'Au niveau ' + k + (x.s ? ' · ' + x.s : '') }; });
  }
  return a;
}
 
var APPORTS_MONTRES = [];
function prochaineEtape() {
  var e = E(), n = niveau(), p = nb(e.prestige), pmax = nb((C().prestige || {}).max || 10);
  var h = '<div class="panneau prochaine entre"><div class="int" style="bottom:auto"><div class="etiquette">Prochaine étape</div></div>';
  var apports, bas;
  if (n < 50 && nb(e.prets) > 0) {
    var s = n + 1;
    h += '<div class="haut"><span class="niv">' + IC.insigneNiveau(s) + '</span><div><div class="t">Niveau ' + s + ' prêt</div><div class="s">' + (nb(e.prets) > 1 ? pluriel(nb(e.prets), 'niveau prêt', 'niveaux prêts') + ' à débloquer' : 'Ta barre d\'XP est pleine') + '</div></div></div>';
    apports = apportsOuSuite(s);
    bas = '<button class="btn second sar" data-act="niveau">Débloquer le niveau ' + s + '<span class="sep"></span><span class="prix">' + argent(e.prix_suivant || prixNiveau(s)) + '</span></button>';
  } else if (n < 50) {
    var s2 = n + 1, a = xpPour(n), b = xpPour(s2), part = b > a ? (nb(e.xp) - a) / (b - a) : 0;
    h += '<div class="haut"><span class="niv">' + IC.insigneNiveau(s2) + '</span><div><div class="t">Vers le niveau ' + s2 + '</div><div class="s">' + fmt(Math.max(0, nb(e.xp) - a)) + ' / ' + fmt(b - a) + ' XP · en travaillant</div></div></div>';
    apports = apportsOuSuite(s2);
    bas = '<div class="barre"><i style="right:0;transform:scaleX(' + Math.max(0, Math.min(1, part)).toFixed(3) + ')"></i></div><button class="btn second" data-ecran="missions">' + ic('missions') + 'Voir les commandes</button>';
  } else if (p < pmax) {
    var cp = prestigeCourant();
    h += '<div class="haut"><span class="niv">' + IC.insigneNiveau(romain(p + 1)) + '</span><div><div class="t">Prestige ' + romain(p + 1) + '</div><div class="s">' + (e.peut_prestige ? 'Prêt : ton XP suffit' : fmt(cp.fait) + ' / ' + fmt(cp.besoin) + ' XP') + '</div></div></div>';
    apports = [{ ic: 'eclair', t: '+1 % sur tout ce que rapporte ton entreprise', s: 'Rien n\'est remis à zéro' }, { ic: 'couronne', t: ((C().prestige || {}).recompenses || [])[p] || '', s: '' }];
    bas = e.peut_prestige ? '<button class="btn second sar" data-act="prestige">Passer prestige ' + romain(p + 1) + '<span class="sep"></span><span class="prix">' + argent(e.prix_prestige) + '</span></button>'
      : '<div class="barre or"><i style="right:0;transform:scaleX(' + cp.part.toFixed(3) + ')"></i></div><button class="btn second" data-ecran="progression" data-sous="prestige">Voir le prestige</button>';
  } else {
    h += '<div class="haut"><span class="niv">' + IC.blason('X', 'or') + '</span><div><div class="t">Légende</div><div class="s">Niveau 50 et prestige X : tout est à toi</div></div></div>';
    apports = [{ ic: 'couronne', t: 'Ton nom est gravé à la mairie', s: 'Et ton bureau Légende d\'or' }];
    bas = '<button class="btn second" data-ecran="classement">' + ic('classement') + 'Voir les classements</button>';
  }
  APPORTS_MONTRES = apports.slice(0, 2).map(function (x) { return x.t; });
  h += '<div class="apports">' + apports.slice(0, 2).map(function (x) {
    return '<div class="apport"><span class="tuile-ic">' + ic(x.ic) + '</span><div><div class="t">' + esc(x.t) + '</div><div class="s">' + esc(x.s) + '</div></div></div>';
  }).join('') + '</div><div class="bas">' + bas + '</div></div>';
  return h;
}
function prestigeCourant() {
  var e = E(), P = C().prestige || {}, p = nb(e.prestige), base = nb(C().xp_total), besoin = base;
  for (var i = 0; i <= p && i < (P.paliers || []).length; i++) besoin += nb(P.paliers[i].xp);
  var avant = besoin - nb(((P.paliers || [])[p] || {}).xp);
  var fait = Math.max(0, nb(e.xp) - avant), tot = besoin - avant;
  return { fait: fait, besoin: tot, part: tot > 0 ? Math.max(0, Math.min(1, fait / tot)) : 0 };
}


function carteChantier() {
  var e = E(), ch = e.chantier, f = e.formation, x = ch || f;
  var h = '<div class="panneau carte-bas chantier entre" style="left:0">';
  if (!x) {
    var sug = materielSuivant(), titre, sous;
    if (!sug) { titre = 'Tout ton matériel est acheté'; sous = 'Tes trois lignes sont au maximum.'; }
    else if (sug.ferme && APPORTS_MONTRES.some(function (t) { return t.indexOf(sug.nom) >= 0; })) { titre = 'Rien à acheter pour l\'instant'; sous = 'Ton prochain achat s\'ouvre au niveau ' + sug.niv + '.'; }
    else { titre = sug.nom; sous = sug.effet; }
    h += '<div class="entete"><span class="etiquette">Matériel</span><span class="petit">' + (sug && !sug.ferme ? 'à acheter' : 'rien en cours') + '</span></div>' +
      '<div class="nom"><div class="titre-p">' + esc(titre) + '</div><div class="petit" style="margin-top:2px">' + esc(sous) + '</div></div>' +
      '<div class="vide-c">' + ic('materiel') + '</div>' +
      '<div class="bas"><button class="btn second" data-ecran="materiel">Voir le matériel</button></div></div>';
    return h;
  }
  var r = reste(x), tot = nb(x.total) || 1, nom, ligne;
  if (ch) { nom = nomPalier(ch.ligne, ch.palier); ligne = ((Dom().materiel || {})[ch.ligne] || {}).nom + ' ' + romain(ch.palier); }
  else { nom = 'Formation : ' + (((C().employes || {}).grades || [])[f.grade - 1] || {}).nom; ligne = posteNom(f.poste); }
  h += '<div class="entete"><span class="etiquette">' + (ch ? 'Amélioration en cours' : 'Formation en cours') + '</span><span class="petit">' + esc(ligne) + '</span></div>' +
    '<div class="nom"><div class="titre-p">' + esc(nom) + '</div><div class="petit" style="margin-top:2px">' + (ch ? (ch.ligne === 'C' ? 'Plus de place dans ton stock une fois fini' : '+4 % sur tes commandes une fois fini') : 'Il rapportera plus une fois formé') + '</div></div>' +
    '<div class="anneau" style="left:28px;top:142px"><div class="fond-a" style="' + anneau(1 - r / tot, 'orange') + '"></div>' +
      '<div class="trou"><span class="v" data-rebours="' + (ch ? 'chantier' : 'formation') + '">' + duree(r) + '</span><span class="u">restantes</span></div></div>' +
    '<div class="infos"><div class="l"><div class="k">Fini vers</div><div class="w">' + heure(Date.now() + r * 1000) + '</div></div>' +
      '<div class="l"><div class="k">Le temps avance</div><div class="w">tant que tu es connecté</div></div></div>' +
    '<div class="bas"><button class="btn kristaux" data-act="sauter" data-a="' + (ch ? 'chantier' : 'formation') + '">Terminer maintenant<span class="sep"></span>' +
      '<span class="kr">' + IC.kristal() + '<span data-rebours="' + (ch ? 'chantier' : 'formation') + '" data-format="kr">' + fmt(prixSaut(r)) + '</span></span></button></div></div>';
  return h;
}
function materielSuivant() {
  var e = E(), m = e.materiel || {}, P = (C().materiel || {}).paliers || {}, n = niveau(), best = null;
  ['A', 'B', 'C'].forEach(function (l) {
    var p = nb(m[l]) + 1, d = (P[l] || [])[p - 1];
    if (d && nb(d.niveau) <= n && !best) best = { ligne: l, p: p, nom: nomPalier(l, p), effet: court(d.prix) + ' · ' + duree(d.duree_s) + ' · ' + (l === 'C' ? 'plus de stock' : '+4 % sur tes commandes') };
  });
  if (best) return best;
  var proche = null;
  ['A', 'B', 'C'].forEach(function (l) {
    var p = nb(m[l]) + 1, d = (P[l] || [])[p - 1];
    if (d && (!proche || nb(d.niveau) < proche.niv)) proche = { ligne: l, p: p, niv: nb(d.niveau), nom: nomPalier(l, p), effet: 'S\'ouvre au niveau ' + d.niveau + ' · ' + court(d.prix) + ' · ' + duree(d.duree_s), ferme: true };
  });
  return proche;
}
function carteQuetes() {
  var q = ((E().quetes || {}).jour || {}), l = q.liste || [], faites = l.filter(function (x) { return x.fait; }).length;
  var cf = quetePrix('jour', true);
  var h = '<div class="panneau carte-bas entre" style="left:440px"><div class="entete"><span class="etiquette">Quêtes du jour</span><span class="petit">' + faites + ' sur ' + l.length + '</span></div>' +
    '<div class="quetes-c">' + (l.length ? l.map(function (x) {
      return '<div class="quete-l"><span class="etat ' + (x.fait ? 'fait' : 'cours') + '">' + (x.fait ? ic('coche') : '<i></i>') + '</span>' +
        '<div class="q"><div class="t' + (x.fait ? ' fait' : '') + '">' + esc(x.texte) + '</div>' +
        '<div class="barre' + (x.fait ? ' fait' : ' orange') + '"><i style="right:0;transform:scaleX(' + Math.min(1, nb(x.prog) / (nb(x.obj) || 1)).toFixed(3) + ')"></i></div></div>' +
        '<span class="n">' + (x.obj >= 10000 ? court(x.prog) : fmt(x.prog) + '/' + fmt(x.obj)) + '</span></div>';
    }).join('') : '<div class="petit">Les quêtes du jour arrivent à 6 h.</div>') + '</div>' +
    '<div class="bas"><div class="coffre-l' + (q.coffre ? ' ouvert' : '') + '"><span class="ci">' + ic('coffre') + '</span><div><div class="t">' + (q.coffre ? 'Coffre du jour ouvert' : 'Coffre du jour') + '</div>' +
      '<div class="s">' + cf.xp + ' XP et ' + argent(cf.argent) + '</div></div><span class="pts">' + l.map(function (x) { return '<i' + (x.fait ? ' class="on"' : '') + '></i>'; }).join('') + '</span></div></div></div>';
  return h;
}
function posteNom(p) { return (Dom().employes || [])[p - 1] || ('Poste ' + p); }
function carteEquipe() {
  var e = E(), emp = e.employes || [], postes = (C().employes || {}).postes || [], n = niveau();
  var parPoste = {}; emp.forEach(function (x) { parPoste[x.poste] = x; });
  var av = [], libre = null, ferme = null;
  for (var p = 1; p <= postes.length && p <= 6; p++) {
    var x = parPoste[p], d = postes[p - 1];
    if (x) av.push('<div class="av"><div class="img">' + IC.portrait(teinte(p)) + '</div><div class="n">' + esc(x.nom) + '</div></div>');
    else if (nb(d.niveau) <= n) { if (!libre) { libre = p; av.push('<div class="av libre"><div class="img">' + ic('plus') + '</div><div class="n">' + esc(court2(posteNom(p))) + '</div></div>'); } }
    else if (!ferme) { ferme = p; av.push('<div class="av ferme"><div class="img">' + ic('cadenas') + '</div><div class="n">niv. ' + d.niveau + '</div></div>'); }
  }
  av = av.slice(Math.max(0, av.length - 4)).join('');
  var bas = libre ? '<button class="btn second" data-act="embaucher" data-a="' + libre + '">Embaucher : ' + esc(court2(posteNom(libre))) + '<span class="sep"></span><span class="prix">' + argent(postes[libre - 1].embauche) + '</span></button>'
    : '<button class="btn second" data-ecran="equipe">Voir l\'équipe</button>';
  var noms = emp.map(function (x) { return x.nom; });
  return '<div class="panneau carte-bas equipe-c entre" style="left:880px"><div class="entete"><span class="etiquette">Ton équipe</span><span class="petit">' + emp.length + ' sur ' + postes.length + ' postes</span></div>' +
    '<div class="grand">' + fmt(e.autonomie_h) + '<small>$/h sans toi</small></div>' +
    '<div class="sous">' + (noms.length ? esc(noms.slice(0, 2).join(' et ')) + (noms.length > 2 ? ' et les autres' : '') + (noms.length > 1 ? ' tournent' : ' tourne') + ' même sans toi.' : 'Personne n\'est encore embauché.') + '</div>' +
    '<div class="avatars">' + av + '</div>' +
    '<div class="activite"><i></i>' + (stockPart() <= 0 ? 'Stock vide : l\'équipe est à l\'arrêt' : 'L\'équipe consomme ' + fmt(consoSansToi()) + ' unités de stock par heure') + '</div>' +
    '<div class="bas">' + bas + '</div></div>';
}
function brasDroit() {
  var b = (C().employes || {}).bras_droit || [100000, 120000];
  return (nb(b[0]) + (nb(b[1]) - nb(b[0])) * (niveau() - 1) / 49) * multVIP();
}
 
function caEmploye(g) { return nb(g.ca_h) * multVIP(); }
 
function benefEmploye(g) {
  var Cs = C().stock || {}, part = nb(Cs.prix_unite || 200) / nb(Cs.ca_par_unite || 1000);
  return caEmploye(g) * (1 - part) - nb(g.salaire_h);
}
function court2(s) { return String(s).replace(/ \(.*$/, ''); }
var TEINTES = ['#4F7F8B', '#6C7F5A', '#7A5F86', '#86705A', '#5A6F86', '#865A63'];
function teinte(p) { return TEINTES[(p - 1) % TEINTES.length]; }



var NOTES = { parfait: ['Parfait', 'or'], bien: ['Bien', 'sar'], passable: ['Passable', 'orange'], echec: ['Raté', 'corail'] };
 
function resumeCourt(s) {
  s = String(s || '').replace(/\s+$/, '');
  if (!s || /[.!?»)]$/.test(s)) return s;
  var k = Math.max(s.lastIndexOf(' : '), s.lastIndexOf(', '));
  return k > 20 ? s.slice(0, k) + '.' : s.replace(/[,;:]$/, '') + '.';
}


function caseMaintenant(c) {
  var ec = c.en_cours, liste = c.liste || [], pro = null;
  liste.forEach(function (x) { if (x.id === c.prochaine) pro = x; });
  var ic0, etat, lbl, titre, sous, barre = '', boutons = '';
  var loin = c.poste && !c.poste.au_poste;
  if (ec) {
    ic0 = 'horloge'; etat = 'cours'; lbl = 'Commande en cours'; titre = ec.titre;
    sous = 'Étape ' + nb(ec.etape) + ' sur ' + nb(ec.etapes) + (ec.consigne ? ' · ' + esc(ec.consigne) : '');
    var seg = ''; for (var k = 1; k <= nb(ec.etapes); k++) seg += '<i class="' + (k < nb(ec.etape) ? 'fait' : k === nb(ec.etape) ? 'ici' : '') + '"></i>';
    barre = '<div class="cm-etapes">' + seg + '</div>';
    boutons = '<button class="btn second alarme" data-act="commande" data-a="abandonner">' + ic('moins') + 'Abandonner la commande</button>';
  } else if (c.pause) {
    ic0 = 'pause'; etat = 'pause'; lbl = 'En pause'; titre = 'Aucune commande proposée';
    sous = 'Reprends quand tu veux : une commande te sera de nouveau proposée.';
    boutons = '<button class="btn principal" data-act="commande" data-a="reprendre">' + ic('action') + 'Reprendre</button>';
  } else if (c.acceptee && pro) {
    ic0 = 'gps'; etat = 'attente'; lbl = 'Commande prise'; titre = pro.titre;
    sous = loin ? 'Rejoins ' + esc(c.poste.nom) + ' : elle commence dès que tu y es.' : esc(c.raison || c.puce || 'Elle commence dans un instant.');
    boutons = (loin ? '<button class="btn second" data-act="commande" data-a="y_aller">' + ic('gps') + 'Y aller</button>' : '') +
      '<button class="btn second" data-act="commande" data-a="pause">' + ic('pause') + 'Mettre en pause</button>';
  } else {
    ic0 = c.service ? 'eclair' : 'horloge'; etat = c.service ? 'service' : 'attente'; lbl = c.offre ? 'Commande proposée' : 'Prochaine commande';
    titre = pro ? pro.titre : 'Aucune commande ouverte';
    sous = !c.service && c.raison ? esc(c.raison)
      : !pro ? 'Les commandes s\'ouvrent avec ton rang.'
      : (loin ? 'Prends-la ici ou maintiens R où que tu sois, puis rejoins ' + esc(c.poste.nom) + '.' : 'Prends-la ici, ou maintiens R où que tu sois. Rien ne part sans toi.');
    boutons = (pro && c.service && pro.ouverte ? '<button class="btn principal" data-act="commande" data-a="choisir" data-b="' + nb(pro.i) + '">' + ic('action') + 'Prendre cette commande</button>' : '') +
      '<button class="btn second" data-act="commande" data-a="pause">' + ic('pause') + 'Mettre en pause</button>';
  }
  var n = nb(c.ench), max = nb(c.ench_max) || 5, pts = '';
  for (var j = 1; j <= max; j++) pts += '<i' + (j <= n ? ' class="on"' : '') + '></i>';
  var enchH = '<div class="cm-ench' + (n >= max ? ' plein' : '') + '"><div class="k">Enchaînement</div><div class="v chiffre">' + ench(n) + '</div><div class="pts">' + pts + '</div></div>';
  return '<div class="panneau cm-maintenant ' + etat + ' entre"><span class="cm-pastille">' + ic(ic0) + '</span>' +
    '<div class="cm-quoi"><div class="etiquette">' + lbl + '</div><div class="titre-p">' + esc(titre) + '</div><div class="cm-sous">' + sous + '</div>' + barre + '</div>' +
    enchH + '<div class="cm-boutons">' + boutons + '</div></div>';
}
function carteCommande(x, c, larg, i) {
  var a = actionDe(x.id) || {}, n = niveau(), ec = c.en_cours, pro = x.id === c.prochaine, cours = ec && ec.id === x.id;
  var w = larg - 24, h = larg > 340 ? 196 : 158;
  var coin = cours ? '<span class="surimpr cm-badge cours">' + ic('horloge') + 'En cours</span>'
    : !x.ouverte ? '<span class="surimpr cm-badge ferme">' + ic('cadenas') + 'Niveau ' + x.niveau + '</span>'
    : pro ? '<span class="surimpr cm-badge pro">' + ic('coche') + (c.acceptee ? 'Prise' : 'Proposée') + '</span>' : '';
  var ph = photo(lieuCommande(x.id), w, h, '<div class="ombre-bas"></div><span class="surimpr cm-rang">Rang ' + nb(x.rang) + '</span>' + coin +
    '<div class="legende">' + ic('missions') + esc(legendeCommande(x.id) || ((lieu(lieuCommande(x.id)) || {}).court || '')) + '</div>');
  var res = resumeCourt(a.resume);
  var chif = x.ouverte
    ? '<div><div class="v">' + dureeRef(x.duree) + '</div><div class="k">durée</div></div><div><div class="v or">' + argent(x.gain) + '</div><div class="k">gain (Bien)</div></div>' +
      '<div><div class="v">+' + fmt(x.xp) + '</div><div class="k">XP</div></div>'
    : '<div><div class="v">' + dureeRef(x.duree) + '</div><div class="k">durée</div></div><div><div class="v">+' + fmt(x.xp) + '</div><div class="k">XP</div></div>' +
      '<div><div class="v">niv. ' + x.niveau + '</div><div class="k">dans ' + Math.max(0, x.niveau - n) + ' niv.</div></div>';
  var no = NOTES[x.note];
  var puces = x.ouverte ? '<div class="cm-puces"><span class="cm-p">' + ic('chrono') + (x.record ? 'Record <b class="nb">' + chrono(x.record) + '</b>' : (x.note ? 'Record dès une note Bien' : 'Pas encore de record')) + '</span>' +
    (no ? '<span class="cm-p note ' + no[1] + '">Dernière : <b>' + no[0] + '</b></span>' : '') +
    (a.braquable ? '<span class="cm-p corail" title="La gendarmerie peut la braquer quand elle est en ville">' + ic('alerte') + 'Braquable</span>' : '') + '</div>' : '';
  var vs = variantesDe(x.id), ouv = vs.filter(function (v) { return v.niveau <= n; }), suiv = vs.filter(function (v) { return v.niveau > n; })[0];
  var lignes = (x.ouverte ? ouv : []).map(function (v) { return '<div class="cm-v ok">' + ic('coche') + '<span>' + esc(v.texte) + '</span></div>'; });
  function ferme(v) { return '<div class="cm-v ferme">' + ic('cadenas') + '<span>' + esc(v.texte) + ' <em class="nb">niv. ' + v.niveau + '</em></span></div>'; }
  if (!x.ouverte) lignes = vs.slice(0, 3).map(ferme);
  else if (suiv) lignes.push(ferme(suiv));
  var tete = '<div class="cm-vt"><span>Variantes</span><span class="nb">' + (vs.length ? (x.ouverte ? ouv.length + ' sur ' + vs.length : pluriel(vs.length, 'à découvrir', 'à découvrir')) : '') + '</span></div>';
  var variantes = vs.length ? '<div class="cm-vars">' + tete + '<div class="cm-vl">' + lignes.join('') + '</div></div>' : '';
  var rangMax = 0; (c.liste || []).forEach(function (y) { if (y.ouverte) rangMax = Math.max(rangMax, nb(y.niveau)); });
  var bas;
  if (cours) bas = '<span class="statut attente cm-b"><i></i>En cours · étape ' + nb(ec.etape) + ' sur ' + nb(ec.etapes) + '</span>';
  else if (!x.ouverte) bas = '<div class="cm-verrou"><div class="barre"><i style="right:0;transform:scaleX(' + Math.min(1, n / Math.max(1, x.niveau)).toFixed(3) + ')"></i></div><span>S\'ouvre au niveau ' + x.niveau + '</span></div>';
   
  else if (ec && pro) bas = '<span class="statut ok cm-b">' + ic('coche') + 'Proposée ensuite</span>';
  else if (ec) bas = '<button class="btn second sar cm-b" data-act="commande" data-a="choisir" data-b="' + nb(x.i) + '">La faire ensuite</button>';
  else if (c.acceptee && pro) bas = '<span class="statut ok cm-b">' + ic('coche') + 'Prise</span>';
  else bas = '<button class="btn ' + (pro ? 'principal' : 'second sar') + ' cm-b" data-act="commande" data-a="choisir" data-b="' + nb(x.i) + '">' + ic('action') + 'Prendre</button>';
  return '<div class="panneau cm-carte' + (larg > 340 ? ' large' : '') + (x.ouverte ? '' : ' ferme') + (pro ? ' pro' : '') + (cours ? ' cours' : '') + ' entre" style="left:' + (i * (larg + 24)) + 'px;width:' + larg + 'px">' + ph +
    '<div class="cm-corps"><div class="cm-t">' + esc(x.titre) + '</div>' + (res ? '<div class="cm-r">' + esc(res) + '</div>' : '') +
    '<div class="cm-chif">' + chif + '</div>' + puces + variantes + '</div><div class="cm-bas">' + bas + '</div></div>';
}


function ajusterCartes(r) {
  var cartes = r.querySelectorAll('.cm-carte');
  for (var i = 0; i < cartes.length; i++) {
    var vl = cartes[i].querySelector('.cm-vl'), bas = cartes[i].querySelector('.cm-bas');
    if (!vl || !bas) continue;
    var limite = bas.getBoundingClientRect().top - 8, plus = vl.querySelector('.cm-v.plus'), cachees = plus ? nb(plus.getAttribute('data-n')) : 0;
    var deborde = function () { var d = vl.lastElementChild; return d && d.getBoundingClientRect().bottom > limite; };
    while (deborde()) {
      var ok = vl.querySelector('.cm-v.ok'), fermees = vl.querySelectorAll('.cm-v.ferme');
      if (ok) {
        vl.removeChild(ok); cachees++;
        if (!plus) { plus = document.createElement('div'); plus.className = 'cm-v plus'; vl.insertBefore(plus, vl.firstChild); }
        plus.setAttribute('data-n', cachees); plus.innerHTML = ic('coche') + '<span>et ' + pluriel(cachees, 'autre déjà ouverte', 'autres déjà ouvertes') + '</span>';
      } else if (fermees.length > 1) vl.removeChild(fermees[fermees.length - 1]);
      else if (plus) { vl.removeChild(plus); plus = null; }
      else break;
    }
    if (deborde()) vl.parentNode.style.display = 'none';
  }
}


function ajusterApres(r) {
  ajusterCartes(r);
  if (document.fonts && document.fonts.ready) document.fonts.ready.then(function () { ajusterCartes(r); });
  setTimeout(function () { ajusterCartes(r); }, 150);
}
PAGES.missions = function () {
  var c = cmdServeur();
  if (!c) {
    var vide = X().aucune || S.extra ? '<div class="t titre-p">Pas encore de commandes</div><div class="texte">Ton entreprise n\'a pas encore de commandes à te proposer.</div>'
      : '<span class="disque"></span><div class="texte">Chargement de tes commandes…</div>';
    return { titre: 'Commandes', corps: '<div class="panneau cm-vide entre">' + vide + '</div>' };
  }
  var l = (c.liste || []).slice(0, 4), larg = l.length >= 4 ? 306 : l.length === 3 ? 416 : 636;
  var cartes = l.map(function (x, i) { return carteCommande(x, c, larg, i); }).join('');
  var ouvertes = l.filter(function (x) { return x.ouverte; }).length;
   
  var sous = X().guide && X().guide.etape === 'commande' ? 'Clique sur « Prendre » pour lancer ta première commande' : pluriel(ouvertes, 'ouverte') + ' sur ' + l.length;
  return { titre: 'Commandes', sous: sous, corps: caseMaintenant(c) + '<div class="cm-cartes">' + cartes + '</div>', apres: ajusterApres };
};

 
PAGES.quais = function () {
  var c = cmdServeur() || {}, e = E(), n = niveau();
  var L = lieu(monLocal()) || { nom: 'Ton entrepôt' };
  var pause = !!c.pause, pro = null;
  (c.liste || []).forEach(function (x) { if (x.id === c.prochaine) pro = x; });
   
  var hero = '<div class="panneau qu-hero entre">' + photo(monLocal(), 560, 315, '<div class="ombre-bas"></div><div class="legende">' + ic('quais') + esc(L.nom) + '</div>') +
    '<div class="qu-etat"><div class="etiquette">Ton entrepôt</div>' +
      '<div class="titre-p">' + (pause ? 'Commandes en pause' : c.poste && c.poste.au_poste ? 'Tu es à ton entrepôt' : 'Les commandes t\'attendent ici') + '</div>' +
      '<div class="texte">' + (pause ? 'Aucune commande ne t\'est proposée tant que tu ne reprends pas.' : 'Une commande prise commence ici, au quai.') + '</div></div>' +
    '<div class="qu-boutons">' + (pause ? '<button class="btn principal" data-act="commande" data-a="reprendre">' + ic('action') + 'Reprendre</button>'
      : '<button class="btn second" data-act="commande" data-a="pause">' + ic('pause') + 'Mettre en pause</button>') +
    '<button class="btn second" data-act="y_aller" data-a="' + esc(monLocal()) + '">' + ic('gps') + 'Y aller</button></div></div>';
  var ec = c.en_cours;
  var cours = '<div class="panneau qu-cours entre"><div class="int" style="bottom:auto"><span class="etiquette">Maintenant</span></div>';
  if (ec) {
    cours += '<div class="qu-m"><div class="titre-p">' + esc(ec.titre) + '</div><div class="petit">Étape ' + nb(ec.etape) + ' sur ' + nb(ec.etapes) + (ec.consigne ? ' · ' + esc(ec.consigne) : '') + '</div>' +
      '<div class="barre orange"><i style="right:0;transform:scaleX(' + (Math.max(0, nb(ec.etape) - 1) / Math.max(1, nb(ec.etapes))).toFixed(3) + ')"></i></div></div>';
  } else {
    cours += '<div class="qu-m"><div class="titre-p">' + (pro ? esc(pro.titre) : 'Aucune commande ouverte') + '</div><div class="petit">' +
      (pause ? 'En pause.' : pro ? 'Proposée : prends-la sur la page Commandes, ou maintiens R ; elle commence au quai.' : 'Les commandes s\'ouvrent avec ton rang.') + '</div>' +
      '<button class="btn second petit-b" data-ecran="missions">' + ic('missions') + 'Voir les commandes</button></div>';
  }
  var rg = rangDe(n), suiv = rangs()[rg];
  cours += '<div class="qu-kv"><div><div class="k">Marchandises</div><div class="w">' + fmt(e.stock) + ' / ' + fmt(e.capacite) + '</div></div>' +
    '<div><div class="k">Ton rang</div><div class="w">' + esc(rangNom(rg)) + '</div></div>' +
    '<div><div class="k">' + (suiv ? 'Prochain rang, niveau ' + suiv.niveau : 'Rang maximum') + '</div><div class="w">' + esc(suiv ? suiv.nom : rangNom(rg)) + '</div></div></div></div>';
  
  var mb = nb((e.materiel || {}).B), P = ((C().materiel || {}).paliers || {}).B || [];
  var flotte = '<div class="panneau qu-flotte entre"><div class="int" style="bottom:auto;display:flex;justify-content:space-between"><span class="etiquette">Ta flotte au quai</span><span class="petit">' + (mb ? 'Flotte ' + romain(mb) + ' sur V' : 'Aucun palier acheté') + '</span></div><div class="paliers">' +
    P.map(function (d, j) {
      var p = j + 1, et = p <= mb ? 'fait' : (e.chantier && e.chantier.ligne === 'B' && e.chantier.palier === p) ? 'cours' : nb(d.niveau) <= n ? 'bientot' : 'ferme';
      return '<div class="palier ' + et + '"><span class="ill">' + illPalier('B', p) + '</span><span class="badge">' + (et === 'fait' ? ic('coche') + 'au quai' : et === 'cours' ? ic('horloge') + 'en route' : et === 'bientot' ? 'à acheter' : ic('cadenas') + 'niv. ' + d.niveau) + '</span>' +
        '<div class="t">' + romain(p) + ' · ' + esc(nomPalier('B', p)) + '</div><div class="s">' + esc((((Dom().effets || {}).B) || [])[j] || '') + '</div></div>';
    }).join('') + '</div></div>';
  
  var dests = groupe('destination'), liv = actionDe('log_livraison') || commandeDe('log_livraison'), nivLiv = liv ? nb(liv.niveau) : 26;
  var dest = '<div class="panneau qu-dest entre"><div class="int" style="bottom:auto;display:flex;justify-content:space-between"><span class="etiquette">Clients de la livraison en direct</span><span class="petit">' + (n >= nivLiv ? 'tirés à chaque commande' : ic('cadenas', 'mini') + ' au niveau ' + nivLiv) + '</span></div>' +
    '<div class="dests">' + dests.slice(0, 8).map(function (id) { var L2 = lieu(id); return '<div class="dest">' + photo(id, 132, 74) + '<div class="n">' + esc(L2.court || L2.nom) + '</div><div class="d">' + distance(id) + '</div></div>'; }).join('') + '</div></div>';
  return { titre: 'Quais et flotte', sous: esc(L.court || L.nom), corps: hero + cours + flotte + dest };
};



function bandeauCommande(id) {
  var a = actionDe(id) || {}, x = commandeDe(id), n = niveau();
  if (!a.id && !x) return '';
  var ouverte = x ? x.ouverte : nb(a.niveau) <= n, vs = variantesDe(id), ouv = vs.filter(function (v) { return v.niveau <= n; });
  var no = x && NOTES[x.note];
  var chif = '<div><div class="v">' + dureeRef(x ? x.duree : a.minutes_ref) + '</div><div class="k">durée</div></div>' +
    (ouverte && x ? '<div><div class="v or">' + argent(x.gain) + '</div><div class="k">gain (Bien)</div></div><div><div class="v' + (x.record ? '' : ' rien') + '">' + (x.record ? chrono(x.record) : 'aucun') + '</div><div class="k">record</div></div>' +
      '<div><div class="v ' + (no ? no[1] : 'rien') + '">' + (no ? no[0] : 'à jouer') + '</div><div class="k">note</div></div>'
      : '<div><div class="v">niv. ' + nb(x ? x.niveau : a.niveau) + '</div><div class="k">elle s\'ouvre</div></div>');
  var prochaineV = vs.filter(function (v) { return v.niveau > n; })[0];
  var montrees = ouverte ? ouv.slice(-2).concat(prochaineV ? [prochaineV] : []) : vs.slice(0, 2);
  var chips = montrees.map(function (v) { return '<span class="cm-chip' + (v.niveau <= n ? '' : ' ferme') + '">' + ic(v.niveau <= n ? 'coche' : 'cadenas') + esc(v.texte) + (v.niveau > n ? ' <em class="nb">niv. ' + v.niveau + '</em>' : '') + '</span>'; }).join('');
  return '<div class="panneau dp-bas cm-bandeau' + (ouverte ? '' : ' ferme') + ' entre">' + photo(lieuCommande(id), 300, 204, '<div class="ombre-bas"></div><span class="surimpr cm-rang">Rang ' + nb(x ? x.rang : a.rang) + '</span>') +
    '<div class="cm-bq"><div class="etiquette">La commande qui se joue ici</div><div class="titre-p">' + esc(x ? x.titre : a.nom) + '</div>' +
      '<div class="texte">' + esc(resumeCourt(a.resume)) + '</div><div class="cm-chips">' + chips + '</div></div>' +
    '<div class="cm-bd"><div class="cm-chif">' + chif + '</div><button class="btn second" data-ecran="missions">' + ic('missions') + 'Voir les commandes</button></div></div>';
}

 
function soireeDans() { var s = S.soiree; if (!s || s.dans == null) return null; return Math.max(0, nb(s.dans) - (Date.now() - S.soireeRecu) / 1000); }
PAGES.soirees = function () {
  var so = Dom().soiree || {}, themes = so.themes || [], s = S.soiree || {}, dans = soireeDans(), prog = nb(s.action) > 0 && dans !== null;
  var bornes = so.dans_min || [5, 30], choixMin = [2, 5, 10, 15, 20, 30].filter(function (m) { return m >= nb(bornes[0]) && m <= nb(bornes[1]); });
  var minutes = S.soireeMinutes || nb(so.dans_defaut) || choixMin[0];
  var th = themes[nb(s.theme) - 1];
  var hero = '<div class="panneau dp-hero entre">' + photo('club_piste', 560, 315, '<div class="ombre-bas"></div><div class="legende">' + ic('eclair') + 'Le Club souterrain</div>') +
    '<div class="dp-etat"><div class="etiquette">Ton affiche</div><div class="dp-affiche"><span class="embleme">' + monEmbleme() + '</span><div><div class="titre-p">' + esc(E().nom || 'Ton club') + '</div>' +
    '<div class="texte">' + (prog ? (nb(s.action) === 2 ? 'Soirée à thème' : 'Soirée') + (th ? ' « ' + esc(th.nom) + ' »' : '') + ' · ouverture dans <b>' + duree(dans) + '</b>' : 'Aucune soirée programmée') + '</div></div></div></div>' +
    '<div class="dp-boutons">' + (prog ? '<button class="btn second" data-act="soiree_annuler">' + ic('moins') + 'Annuler la soirée</button>' : '') +
    '<button class="btn second" data-act="y_aller" data-a="club_piste">' + ic('gps') + 'Y aller</button></div></div>';
   
  var nivS = so.niveaux || { soiree: 38, theme: 47 }, n = niveau();
  function bouton(seuil, ordre, texte) {
    if (!seuil) return '';
    if (nb(seuil) > n) return '<button class="btn second off" disabled>' + ic('cadenas') + texte + ' · niv. ' + seuil + '</button>';
    return '<button class="btn ' + (ordre === 1 ? 'principal' : 'second') + (prog ? ' off' : '') + '" data-act="soiree" data-a="' + ordre + '"' + (prog ? ' disabled' : '') + '>' + ic('eclair') + texte + '</button>';
  }
  var cote = '<div class="panneau dp-cote entre"><div class="int" style="bottom:auto"><span class="etiquette">Programmer une soirée</span></div>' +
    '<div class="dp-form"><div class="h">Thème</div><div class="dp-choix">' +
      '<button class="c' + (S.soireeTheme === 0 ? ' sel' : '') + '" data-act="soiree_theme" data-a="0">Thème du jour</button>' +
      themes.map(function (t, i) { return '<button class="c' + (S.soireeTheme === i + 1 ? ' sel' : '') + '" data-act="soiree_theme" data-a="' + (i + 1) + '">' + esc(t.nom) + '</button>'; }).join('') + '</div>' +
    '<div class="h">Ouverture dans</div><div class="dp-choix">' +
      choixMin.map(function (m) { return '<button class="c' + (minutes === m ? ' sel' : '') + '" data-act="soiree_minutes" data-a="' + m + '">' + m + ' min</button>'; }).join('') + '</div>' +
    '<div class="petit">L\'annonce part à toute la ville. ' + duree(nb(so.duree) || 1200) + ' au club : platines, lumières, tables VIP ; chaque joueur présent compte. ' +
      'Une soirée toutes les 2 h, un événement en ville toutes les 20 min. La soirée à thème impose son dress code à la porte.</div>' +
    '<div class="dp-boutons">' + bouton(nivS.soiree, 1, 'Programmer la soirée') + bouton(nivS.theme, 2, 'Soirée à thème') + '</div></div></div>';
  return { titre: 'Soirées', sous: prog ? 'Soirée programmée' : 'Le club t\'attend', corps: hero + cote + bandeauCommande(Dom().commande_page || 'boite_soiree_vip') };
};

 
var STATUTS_VIP = { commande: ['attente', 'En route'], livree: ['attente', 'Livrée'], payee: ['ok', 'Payée'], annulee: ['non', 'Annulée'], ratee: ['non', 'Ratée'] };
PAGES.showroom = function () {
  var sr = X().showroom || {}, l = sr.livraisons || [];
  var payees = l.filter(function (x) { return x.statut === 'payee'; });
  var total = payees.reduce(function (s, x) { return s + nb(x.commission); }, 0);
  var hero = '<div class="panneau dp-hero entre">' + photo('auto_concession', 560, 315, '<div class="ombre-bas"></div><div class="legende">' + ic('vehicule') + 'Concession : hall d\'exposition</div>') +
    '<div class="dp-etat"><div class="etiquette">Livraisons VIP</div><div class="titre-p">' + (payees.length ? argent(total) + ' de commissions' : 'Aucune commission encore') + '</div>' +
    '<div class="texte">Un joueur achète au concessionnaire : tu prépares sa voiture et tu la lui livres. Le jeu te paie la commission ; lui paie le prix normal.</div></div>' +
    '<div class="dp-boutons"><button class="btn second" data-act="y_aller" data-a="auto_concession">' + ic('gps') + 'Y aller</button></div></div>';
  var cote = '<div class="panneau dp-cote entre"><div class="int" style="bottom:auto;display:flex;justify-content:space-between"><span class="etiquette">Dernières livraisons</span>' +
    '<span class="petit">' + pluriel(l.length, 'livraison') + '</span></div>';
  if (l.length) {
    cote += '<div class="dp-liste">' + l.map(function (x) {
      var st = STATUTS_VIP[x.statut] || ['ferme', x.statut];
      return '<div class="dp-l"><div class="q"><div class="t">' + esc(x.nom) + '</div><div class="s">' + (x.t ? heure(nb(x.t) * 1000) : '') + ' · vendue ' + argent(x.prix) + '</div></div>' +
        '<div class="v">' + (nb(x.commission) ? '+' + argent(x.commission) : '') + '</div><span class="statut ' + st[0] + '">' + esc(st[1]) + '</span></div>';
    }).join('') + '</div>';
  } else {
    cote += '<div class="dp-vide"><span class="tuile-ic grand">' + ic('vehicule') + '</span><div class="titre-p">Pas encore de livraison VIP</div>' +
      '<div class="texte">Les livraisons VIP s\'ouvrent à ton rang maximum. Quand un joueur achète une voiture, la commande arrive ici et à l\'atelier.</div></div>';
  }
  cote += '</div>';
  return { titre: 'Showroom et livraisons', sous: 'La concession', corps: hero + cote + bandeauCommande(Dom().commande_page || 'auto_exclusif') };
};

 
PAGES.stock = function () {
  var e = E(), Cs = C().stock || {}, cap = nb(e.capacite), u = nb(e.stock), pc = stockPart(), n = niveau();
  var manque = Math.max(0, cap - u), prixU = nb(Cs.prix_unite || 200);
  if (!S.stockCommande || S.stockCommande > manque) S.stockCommande = Math.max(1, Math.round(manque / 2));
  var cmd = S.stockCommande;
  var liv = e.livraison, livEnCours = liv && nb(liv.unites) > 0;
  var alerte = pc < nb(Cs.alerte || 0.2);
  var hero = '<div class="panneau st-hero entre' + (alerte ? ' alerte' : '') + '"><div class="etiquette">' + esc((Dom().stock || {}).nom || 'Marchandises') + '</div>' +
    '<div class="st-jauge"><div class="cuve"><i style="height:' + Math.round(pc * 100) + '%"></i></div>' +
      '<div class="st-v"><div class="v">' + fmt(u) + '<small> / ' + fmt(cap) + '</small></div><div class="s">' + Math.round(pc * 100) + ' % · ' + esc(((Dom().stock || {}).unite || 'unité')) + 's</div></div></div>' +
    '<div class="st-tient"><div><div class="k">Sans toi, il tient</div><div class="w">' + (consoSansToi() > 0 ? duree(heuresStock(consoSansToi())) : 'tant que l\'équipe dort') + '</div></div>' +
      '<div><div class="k">En jouant</div><div class="w">' + duree(heuresStock(consoActif())) + '</div></div></div>' +
    '<div class="st-regle">' + ic('stock') + '<span>Ton entreprise vend son stock : 1 unité = ' + argent(Cs.ca_par_unite || 1000) + ' de chiffre d\'affaires, achetée ' + argent(prixU) + '. Sans stock, rien ne se vend.</span></div></div>';
  var cmdH = '<div class="panneau st-cmd entre"><div class="int" style="bottom:auto"><span class="etiquette">Commander</span></div>' +
    (manque <= 0 ? '<div class="st-plein">' + ic('coche') + '<div><div class="titre-p">Ton stock est plein</div><div class="petit">Plus de place : agrandis tes rayonnages (Matériel, ligne C).</div></div></div>'
      : '<div class="st-curseur"><input type="range" id="st-curseur" min="1" max="' + manque + '" step="1" value="' + cmd + '">' +
        '<div class="st-lecture"><div><div class="v" id="st-u">' + fmt(cmd) + '</div><div class="k">unités</div></div><div><div class="v or" id="st-p">' + fmt(cmd * prixU) + ' $</div><div class="k">payés par la caisse</div></div>' +
        '<div><div class="v" id="st-t">' + duree((u + cmd) / Math.max(consoSansToi(), 1e-6) * 3600) + '</div><div class="k">tiendra sans toi</div></div></div></div>' +
        '<div class="st-boutons"><button class="btn second" data-act="stock" data-a="' + manque + '">Remplir<span class="sep"></span><span class="prix">' + argent(manque * prixU) + '</span></button>' +
        '<button class="btn principal" data-act="stock" id="st-commander">Commander<span class="sep"></span><span class="prix" id="st-p2">' + argent(cmd * prixU) + '</span></button></div>') +
    '<div class="st-livraison">' + (livEnCours ? ic('vehicule') + '<span>Le fournisseur arrive avec <b>' + fmt(liv.unites) + ' unités</b>.</span>' : ic('horloge') + '<span>Le fournisseur livre en ' + duree(Cs.livraison_s || 30) + ' après la commande.</span>') + '</div></div>';
  var autoN = nb(Cs.auto || 25), telN = nb(Cs.telephone || 15);
  var auto = '<div class="panneau st-auto entre"><div class="st-opt"><span class="tuile-ic">' + ic('telephone') + '</span><div><div class="t">Commander au téléphone</div><div class="s">' + (n >= telN ? 'Ouvert : plus besoin de revenir au bureau.' : 'S\'ouvre au niveau ' + telN + '.') + '</div></div>' +
      '<span class="statut ' + (n >= telN ? 'ok' : 'ferme') + '">' + (n >= telN ? ic('coche') + 'ouvert' : ic('cadenas') + 'niv. ' + telN) + '</span></div>' +
    '<div class="st-opt"><span class="tuile-ic">' + ic('relance') + '</span><div><div class="t">Commande automatique</div><div class="s">' + (n >= autoN ? 'Sous ' + Math.round(nb(Cs.auto_seuil || 0.25) * 100) + ' %, la caisse recommande seule.' : 'S\'ouvre au niveau ' + autoN + '.') + '</div></div>' +
      (n >= autoN ? '<button class="bascule' + (e.auto_stock ? ' on' : '') + '" data-act="auto_stock" data-a="' + (e.auto_stock ? '0' : '1') + '" aria-label="Commande automatique"><i></i></button>' : '<span class="statut ferme">' + ic('cadenas') + 'niv. ' + autoN + '</span>') + '</div>' +
    (Dom().cassable ? '<div class="st-opt alerte-c"><span class="tuile-ic corail">' + ic('cadenas') + '</span><div><div class="t">Casse de ton entrepôt</div><div class="s">Un gang peut voler 25 % de ton stock quand tu es en ville. Tu es prévenu : défends-le.</div></div></div>' : '') +
    '</div>';
  return { titre: 'Stock', corps: hero + cmdH + auto,
    apres: function (r) {
      var c = r.querySelector('#st-curseur');
      if (!c) return;
      c.oninput = function () {
        S.stockCommande = +c.value;
        r.querySelector('#st-u').textContent = fmt(c.value);
        r.querySelector('#st-p').textContent = fmt(c.value * prixU) + ' $';
        r.querySelector('#st-p2').innerHTML = argent(c.value * prixU);
        r.querySelector('#st-t').textContent = duree((u + +c.value) / Math.max(consoSansToi(), 1e-6) * 3600);
        var b = r.querySelector('#st-commander'); if (b) b.setAttribute('data-a', c.value);
      };
      var b = r.querySelector('#st-commander'); if (b) b.setAttribute('data-a', c.value);
    } };
};

 
 
function deNom(s) { s = String(s || ''); return (/^[aeiouyhâàéèêîïôûAEIOUYHÂÀÉÈÊÎÏÔÛ]/.test(s) ? "d'" : 'de ') + s; }
PAGES.materiel = function () {
  var e = E(), ch = e.chantier, m = e.materiel || {}, n = niveau(), P = (C().materiel || {}).paliers || {};
  var mult = multMateriel(), b = nb((C().materiel || {}).bonus || 0.04), DM = Dom().materiel || {};
  

  var deux = DM.A && DM.B ? deNom(DM.A.nom) + ' et ' + deNom(DM.B.nom) : 'des lignes A et B';
  var tete = '<div class="panneau mat-tete entre"><div class="mat-mult"><div class="etiquette">Tes commandes rapportent</div><div class="v">×' + mult.toFixed(2).replace('.', ',') + '</div>' +
    '<div class="s">' + (ch && ch.ligne !== 'C' ? '×' + (mult + b).toFixed(2).replace('.', ',') + ' à la fin du chantier' : '+4 % par palier ' + esc(deux)) + '</div></div>';
  if (ch) {
    var r = reste(ch);
    tete += '<div class="mat-cours"><span class="ill">' + illPalier(ch.ligne, ch.palier) + '</span><div class="q"><div class="t">' + esc(nomPalier(ch.ligne, ch.palier)) + '</div>' +
      '<div class="barre orange"><i style="right:0;transform:scaleX(' + (1 - r / (nb(ch.total) || 1)).toFixed(3) + ')"></i></div>' +
      '<div class="s"><span data-rebours="chantier">' + duree(r) + '</span> restantes sur ' + duree(ch.total) + ' · fini vers ' + heure(Date.now() + r * 1000) + ' · un chantier à la fois</div></div></div>' +
      '<button class="btn kristaux" data-act="sauter" data-a="chantier">Terminer maintenant<span class="sep"></span><span class="kr">' + IC.kristal() + '<span data-rebours="chantier" data-format="kr">' + fmt(prixSaut(r)) + '</span></span></button>';
  } else {
    tete += '<div class="mat-cours libre"><span class="ill">' + ill('outil') + '</span><div class="q"><div class="t">Aucun chantier</div><div class="s">Choisis le prochain palier d\'une ligne : il se monte pendant que tu joues.</div></div></div>';
  }
  tete += '</div>';
  var desc = { A: '+4 % sur tes commandes par palier', B: '+4 % sur tes commandes par palier', C: 'Place dans le stock' };
  var cap = (C().stock || {}).capacite || [];
  var lignes = ['A', 'B', 'C'].map(function (l, i) {
    var faits = nb(m[l]), info = (Dom().materiel || {})[l] || {}, fx = ((Dom().effets || {})[l] || [])[Math.min(faits, 4)];
    return '<div class="panneau mat-ligne entre" style="top:' + (152 + i * 212) + 'px"><div class="lib"><span class="lettre">' + l + '</span><div class="t">' + esc(info.nom || l) + '</div><div class="s"' + (fx ? ' title="' + esc(fx) + '"' : '') + '>' + (fx && faits < 5 ? esc(fx) : desc[l]) + '</div>' +
      '<div class="c">' + faits + ' palier' + (faits > 1 ? 's' : '') + ' sur 5</div></div><div class="paliers">' + (P[l] || []).map(function (d, j) {
        var p = j + 1, et, badge, bas = '', bouton = '';
        var plus = l === 'C' ? fmt(cap[p] || 0) + ' places' : '';
        if (p <= faits) { et = 'fait'; badge = ic('coche') + 'Fini'; bas = plus || '+4 %'; }
        else if (ch && ch.ligne === l && ch.palier === p) { et = 'cours'; badge = ic('horloge') + '<span data-rebours="chantier">' + duree(reste(ch)) + '</span>'; }
        else if (p === faits + 1 && nb(d.niveau) <= n) { et = 'pret'; badge = 'à acheter'; bas = argent(d.prix) + ' · ' + duree(d.duree_s); bouton = ch ? '' : '<button class="btn principal petit-b" data-act="materiel" data-a="' + l + '">Lancer</button>'; }
        else if (nb(d.niveau) <= n) { et = 'bientot'; badge = 'après ' + romain(p - 1); bas = argent(d.prix) + ' · ' + duree(d.duree_s); }
        else { et = 'ferme'; badge = ic('cadenas') + 'niv. ' + d.niveau; bas = argent(d.prix) + ' · ' + duree(d.duree_s); }
        return '<div class="palier ' + et + '"><span class="ill">' + illPalier(l, p) + '</span>' + (bouton || '<span class="badge">' + badge + '</span>') +
          '<div class="t">' + romain(p) + ' · ' + esc(nomPalier(l, p)) + '</div><div class="s">' + (plus && et !== 'fait' ? plus + '<br>' : '') + '<span class="nb">' + bas + '</span></div>' +
          (et === 'cours' ? '<div class="barre orange"><i style="right:0;transform:scaleX(' + (1 - reste(ch) / (nb(ch.total) || 1)).toFixed(3) + ')"></i></div>' : '') + '</div>';
      }).join('') + '</div></div>';
  }).join('');
  return { titre: 'Matériel', corps: tete + lignes };
};

 
PAGES.equipe = function () {
  var e = E(), emp = e.employes || [], postes = (C().employes || {}).postes || [], grades = (C().employes || {}).grades || [], n = niveau();
  var parPoste = {}; emp.forEach(function (x) { parPoste[x.poste] = x; });
  var gainPoste = grades[0] ? benefEmploye(grades[0]) : 0;
  var gainExpert = grades[2] ? benefEmploye(grades[2]) : 0;
  var tete = '<div class="panneau eq-tete entre"><div class="gauche"><div class="etiquette">Sans toi, ton entreprise rapporte</div><div class="v">' + fmt(e.autonomie_h) + '<small>$/h</small></div></div>' +
    '<div class="milieu kv"><div class="k">Ton équipe</div><div class="w">' + pluriel(emp.length, 'employé') + ' sur ' + postes.length + ' postes · salaires ' + fmt(e.salaires_h) + ' $/h</div></div>' +
    '<div class="droite kv"><div class="k">Chaque poste rempli</div><div class="w">+' + fmt(gainPoste) + ' $/h, puis ' + fmt(gainExpert) + ' $/h une fois Expert</div></div></div>';
  var f = e.formation;
  var cartes = postes.slice(0, 6).map(function (d, i) {
    var p = i + 1, x = parPoste[p], st = 'left:' + ((i % 3) * 440) + 'px;top:' + (i < 3 ? 152 : 474) + 'px';
    if (!x && nb(d.niveau) <= n) {
      return '<div class="panneau emp ouvert entre" style="' + st + '"><span class="portrait">' + ic('plus') + '</span>' +
        '<div class="id"><div class="n">' + esc(court2(posteNom(p))) + '</div><div class="r">Poste ouvert au niveau ' + d.niveau + '</div>' +
        '<div class="grades"><span class="g"><i></i><i></i><i></i></span>Recrue à l\'embauche</div></div>' +
        '<div class="gains"><div class="l">' + ic('fleche') + '<span><b>+' + fmt(gainPoste) + ' $/h</b> pour toi dès l\'embauche</span></div>' +
        '<div class="l">' + ic('fleche') + '<span><b>' + fmt(gainExpert) + ' $/h</b> une fois formé Expert</span></div></div>' +
        '<div class="pied"><button class="btn principal" data-act="embaucher" data-a="' + p + '">Embaucher<span class="sep"></span><span class="prix">' + argent(d.embauche) + '</span></button></div></div>';
    }
    if (!x) {
      return '<div class="panneau emp ferme entre" style="' + st + '"><span class="portrait">' + ic('cadenas') + '</span>' +
        '<div class="id"><div class="n">' + esc(court2(posteNom(p))) + '</div><div class="r">Poste ' + p + ' · +' + fmt(gainPoste) + ' $/h pour toi</div></div>' +
        '<div class="verrou"><div class="l"><span>S\'ouvre au niveau ' + d.niveau + '</span><span>encore ' + pluriel(d.niveau - n, 'niveau', 'niveaux') + '</span></div>' +
        '<div class="barre"><i style="right:0;transform:scaleX(' + (n / d.niveau).toFixed(3) + ')"></i></div>' +
        '<div class="l" style="margin-top:10px"><span>Embauche</span><span>' + argent(d.embauche) + '</span></div></div></div>';
    }
    var bras = p === 1, g = grades[x.grade - 1] || {}, enForm = f && f.poste === p;
    var chif = bras
      ? '<div><div class="v or">' + argent(brasDroit()) + '</div><div class="k">pour toi /h, sans salaire</div></div><div><div class="v">niv. ' + n + '</div><div class="k">il monte avec toi</div></div>'
      : '<div><div class="v">' + argent(caEmploye(g)) + '</div><div class="k">produit /h</div></div><div><div class="v">' + argent(g.salaire_h) + '</div><div class="k">salaire /h</div></div>' +
        '<div><div class="v or">' + argent(benefEmploye(g)) + '</div><div class="k">pour toi /h</div></div>';
    var suivant = grades[x.grade], prixForm = d['formation_' + (x.grade + 1)];
    var pied;
    if (bras) pied = '<span class="petit">Offert avec l\'entreprise, sans salaire, il ne part jamais.</span>';
    else if (enForm) pied = '<button class="btn kristaux" data-act="sauter" data-a="formation">Finir la formation<span class="sep"></span><span class="kr">' + IC.kristal() + '<span data-rebours="formation" data-format="kr">' + fmt(prixSaut(reste(f))) + '</span></span></button>';
    else if (suivant && prixForm) pied = '<button class="btn second' + (f ? ' off' : '') + '" data-act="former" data-a="' + p + '"' + (f ? ' disabled title="Une formation à la fois"' : '') + '>Former ' + esc(suivant.nom) + ' en ' + duree(suivant.formation_s) + '<span class="sep"></span><span class="prix">' + argent(prixForm) + '</span></button>';
    else pied = '<span class="petit">' + ic('coche') + ' Expert : le plus haut grade</span>';
    return '<div class="panneau emp entre" style="' + st + '"><span class="portrait">' + IC.portrait(teinte(p)) + '</span>' + (bras ? '' : '<button class="lien coin" data-act="renvoyer" data-a="' + p + '" data-b="' + esc(x.nom) + '">Renvoyer</button>') +
      '<div class="id"><div class="n">' + esc(x.nom) + '</div><div class="r">' + esc(court2(x.role || posteNom(p))) + (bras ? ' · bras droit' : '') + (x.forme ? ' · formé par toi' : '') + '</div>' +
      '<div class="grades"><span class="g">' + [0, 1, 2].map(function (k) { return '<i' + (k < x.grade ? ' class="on"' : '') + '></i>'; }).join('') + '</span>' + (bras ? 'Chef' : esc(g.nom || '')) + '</div></div>' +
      '<div class="act"><i></i>' + (enForm ? 'En formation : <span data-rebours="formation">' + duree(reste(f)) + '</span>' : stockPart() <= 0 ? 'À l\'arrêt : plus de stock' : 'Au travail') + '</div><div class="chif">' + chif + '</div>' +
      '<div class="pied">' + pied + '</div></div>';
  }).join('');
  return { titre: 'Équipe', sous: 'Tes employés font tourner l\'entreprise sans toi', corps: tete + cartes };
};

 
function pisteNiveaux() {
  var W = 1296, x0 = 48, x1 = 1248, y = 112, n = niveau(), prets = nb(E().prets);
  function Xn(l) { return x0 + (l - 1) * (x1 - x0) / 49; }
  var h = '<svg class="piste-svg" width="' + W + '" height="260" viewBox="0 0 ' + W + ' 260"><defs>' +
    '<linearGradient id="pf" x1="0" x2="1"><stop offset="0" stop-color="#1BB3A9"/><stop offset="1" stop-color="#5BE6DA"/></linearGradient>' +
    '<linearGradient id="pfh" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff" stop-opacity=".45"/><stop offset=".6" stop-color="#fff" stop-opacity="0"/></linearGradient>' +
    '<radialGradient id="nf" cx=".35" cy=".3" r=".8"><stop offset="0" stop-color="#D2FCF6"/><stop offset=".45" stop-color="#3DD6CA"/><stop offset="1" stop-color="#11908A"/></radialGradient>' +
    '<radialGradient id="np" cx=".35" cy=".3" r=".8"><stop offset="0" stop-color="#FFF6D6"/><stop offset=".45" stop-color="#FFD166"/><stop offset="1" stop-color="#D2932C"/></radialGradient>' +
    '<radialGradient id="nv" cx=".4" cy=".3" r=".8"><stop offset="0" stop-color="#1D4550"/><stop offset="1" stop-color="#0B2229"/></radialGradient>' +
    '<radialGradient id="lueur-toi" cx=".5" cy=".5" r=".5"><stop offset="0" stop-color="#7FE8DC" stop-opacity=".35"/><stop offset="1" stop-color="#7FE8DC" stop-opacity="0"/></radialGradient></defs>';
  var monRang = rangDe(n);
  rangs().forEach(function (r, i) {
    var a = Xn(nb(r.niveau));
    h += '<text x="' + (a - 4) + '" y="44" font-family="Kaven Titre" font-size="16" fill="' + (i + 1 === monRang ? '#7FE8DC' : 'rgba(244,247,243,.55)') + '">' + esc(r.nom) + '</text>';
    h += '<text x="' + (a - 4) + '" y="64" font-family="Kaven Fort" font-size="13" fill="rgba(244,247,243,.46)">rang ' + (i + 1) + ' · niveaux ' + r.niveau + ' à ' + rangFin(i + 1) + '</text>';
    if (i) h += '<line x1="' + (a - 14) + '" y1="28" x2="' + (a - 14) + '" y2="146" stroke="rgba(160,236,226,.11)"/>';
  });
  h += '<rect x="' + x0 + '" y="' + (y - 4) + '" width="' + (x1 - x0) + '" height="8" rx="4" fill="rgba(0,8,11,.55)"/>';
  h += '<rect x="' + x0 + '" y="' + (y - 7) + '" width="' + (Xn(n) - x0) + '" height="14" rx="7" fill="#22C9BE" opacity=".14"/>';
  h += '<rect x="' + x0 + '" y="' + (y - 3) + '" width="' + (Xn(n) - x0) + '" height="6" rx="3" fill="url(#pf)"/>';
  h += '<rect x="' + x0 + '" y="' + (y - 3) + '" width="' + (Xn(n) - x0) + '" height="6" rx="3" fill="url(#pfh)"/>';
  if (prets > 0 && n < 50) h += '<rect x="' + Xn(n) + '" y="' + (y - 3) + '" width="' + (Xn(Math.min(50, n + prets)) - Xn(n)) + '" height="6" fill="#FFD166"/>';
  var NIV = Dom().niveaux || [];
  for (var lv = 1; lv <= 50; lv++) {
    var l = NIV[lv - 1] || {}, x = Xn(lv), fait = lv <= n, pret = lv > n && lv <= n + prets;
    var gros = !!(l.nouveau_rang || l.tenue), r2 = gros ? 9 : 4.5;
    var fill = fait ? 'url(#nf)' : pret ? 'url(#np)' : 'rgba(244,247,243,.14)';
    if (gros && !fait && !pret) {
      h += '<circle cx="' + x + '" cy="' + (y + 1.5) + '" r="' + (r2 + 1) + '" fill="#000" opacity=".35"/><circle cx="' + x + '" cy="' + y + '" r="' + r2 + '" fill="url(#nv)" stroke="rgba(244,247,243,.30)" stroke-width="2"/>';
    } else {
      if (gros || fait || pret) h += '<circle cx="' + x + '" cy="' + (y + 1.5) + '" r="' + (r2 + (gros ? 2 : 0.5)) + '" fill="#000" opacity=".35"/>';
      h += '<circle cx="' + x + '" cy="' + y + '" r="' + r2 + '" fill="' + fill + '"' + (gros ? ' stroke="#0F2A33" stroke-width="3"' : '') + '/>';
    }
    if (lv === n) h += '<circle cx="' + x + '" cy="' + y + '" r="26" fill="url(#lueur-toi)"/><circle cx="' + x + '" cy="' + y + '" r="15" fill="none" stroke="#7FE8DC" stroke-width="2"/>';
    if (pret && lv === n + 1) h += '<circle cx="' + x + '" cy="' + y + '" r="12" fill="none" stroke="#FFD166" stroke-opacity=".5" stroke-width="2"/>';
    if (lv % 5 === 0 || lv === 1) h += '<text x="' + x + '" y="' + (y + 34) + '" text-anchor="middle" font-family="Kaven Fort" font-size="13" fill="' + (fait ? 'rgba(244,247,243,.66)' : 'rgba(244,247,243,.36)') + '">' + lv + '</text>';
    h += '<circle cx="' + x + '" cy="' + y + '" r="12" fill="transparent" class="cible" data-niv="' + lv + '"/>';
  }
  h += '<text x="' + Xn(n) + '" y="' + (y - 26) + '" text-anchor="middle" font-family="Kaven Titre" font-size="14" fill="#7FE8DC">toi</text></svg>';
  h += '<div class="bulle sous" id="bulle" style="display:none"></div>';
  return h;
}
PAGES.progression = function (sous) {
  var e = E(), n = niveau(), nav = '<div class="onglets"><button class="' + (sous !== 'prestige' ? 'actif' : '') + '" data-act="sous" data-a="">Niveaux</button>' +
    '<button class="' + (sous === 'prestige' ? 'actif' : '') + '" data-act="sous" data-a="prestige">Prestige' + (nb(e.prestige) ? ' ' + romain(nb(e.prestige)) : '') + '</button></div>';
  if (sous === 'prestige') return { titre: 'Progression', tete: nav, corps: prestige() };
  var prets = nb(e.prets), s = Math.min(50, n + 1), a = xpPour(n), b = xpPour(s);
  var part = n >= 50 ? 1 : prets > 0 ? 1 : b > a ? (nb(e.xp) - a) / (b - a) : 0;
  var bouton = n >= 50 ? '<button class="btn principal" data-act="sous" data-a="prestige">' + ic('couronne') + 'Voir le prestige</button>'
    : prets > 0 ? '<button class="btn principal" data-act="niveau">Débloquer le niveau ' + s + '<span class="sep"></span><span class="prix">' + argent(e.prix_suivant || prixNiveau(s)) + '</span></button>'
    : '<button class="btn principal off" disabled>Niveau ' + s + ' : ' + fmt(Math.max(0, b - nb(e.xp))) + ' XP à gagner</button>';
  var prochains = [];
  for (var k = n + 1; k <= 50 && prochains.length < 3; k++) {
    var ap = apportsNiveau(k);
    prochains.push([k, ap[0] ? ap[0].t : 'Niveau ' + k, ap.slice(1).map(function (x) { return x.t; }).join(', ') || (ap[0] ? ap[0].s : 'Rien de neuf : une marche vers le niveau ' + Math.min(50, k + 1)), prixNiveau(k)]);
  }
  var hero = '<div class="panneau pr-hero entre"><span class="ins">' + IC.insigneNiveau(n) + '</span>' +
    '<div class="rang"><div class="t' + (rangNom(rangDe(n)).length > 20 ? ' tres-long' : rangNom(rangDe(n)).length > 14 ? ' long' : '') + '">' + esc(rangNom(rangDe(n))) + '</div><div class="s">Rang ' + rangDe(n) + ' sur ' + rangs().length + ' · niveau ' + n + ' sur 50 · ' + fmt(e.xp) + ' XP</div>' +
    '<div class="xp"><span>' + (n >= 50 ? 'Niveau maximum' : 'Vers le niveau ' + s) + '</span><b>' + (n >= 50 ? 'Tout est débloqué' : prets > 0 ? 'prêt' + (prets > 1 ? ' · ' + prets + ' niveaux' : '') : fmt(Math.max(0, nb(e.xp) - a)) + ' / ' + fmt(b - a) + ' XP') + '</b></div>' +
    '<div class="barre or"><i style="right:0;transform:scaleX(' + Math.max(0, Math.min(1, part)).toFixed(3) + ')"></i></div></div>' + bouton +
    '<div class="prochains"><div class="etiquette" style="margin-bottom:12px">' + (prochains.length ? 'Les ' + prochains.length + ' prochains niveaux' : 'Niveau 50 atteint') + '</div>' + (prochains.length ? prochains.map(function (p, i) {
      return '<div class="ligne' + (i === 0 && prets > 0 ? ' pret' : '') + '"><span class="nv">' + p[0] + '</span><div><div class="t">' + esc(p[1]) + '</div><div class="s">' + esc(p[2]) + '</div></div><span class="prix">' + argent(p[3]) + '</span></div>';
    }).join('') : '<div class="petit">Le prestige continue l\'aventure : +1 % par prestige, sans rien remettre à zéro.</div>') + '</div></div>';
  var NIV = Dom().niveaux || [];
  var piste = '<div class="panneau pr-piste entre">' + pisteNiveaux() + '<div class="rangs4">' + rangs().map(function (r, i) {
    var de = nb(r.niveau), a2 = rangFin(i + 1), ici = rangDe(n) === i + 1, passe = rangDe(n) > i + 1;
    var tenue = '', veh = '', bur = '', act = '';
    for (var lv = de; lv <= a2; lv++) {
      var l = NIV[lv - 1] || {};
      if (l.action && !act) act = (actionDe(l.action) || {}).nom || '';
      if (l.tenue && !tenue) tenue = court2(l.tenue) + (lv > de ? ' (niveau ' + lv + ')' : '');
      if (l.vehicule && !veh) veh = l.vehicule + (lv > de ? ' (niveau ' + lv + ')' : '');
      if (l.nouveau_rang && l.bureau && l.bureau[0]) bur = court2(String(l.bureau[0]).replace(/^Modèle \d+ : /, ''));
    }
    return '<div class="rang-c' + (ici ? ' ici' : passe ? ' passe' : '') + '">' + (ici ? '<span class="ici-t">Ton rang</span>' : '') +
      '<div class="n">' + esc(r.nom) + '</div><div class="p">Niveaux ' + de + ' à ' + a2 + '</div>' +
      (act ? '<div class="l">' + ic('action') + '<span>' + esc(act) + '</span></div>' : '') + (tenue ? '<div class="l">' + ic('tenue') + '<span>' + esc(tenue) + '</span></div>' : '') +
      (veh ? '<div class="l">' + ic('vehicule') + '<span>' + esc(veh) + '</span></div>' : '') + (bur ? '<div class="l">' + ic('bureau') + '<span>' + esc(bur) + '</span></div>' : '') + '</div>';
  }).join('') + '</div></div>';
  return { titre: 'Progression', tete: nav, corps: hero + piste, apres: bulles };
};
 
function bulles(r) {
  var b = r.querySelector('#bulle'), piste = r.querySelector('.pr-piste');
  if (!b || !piste) return;
  function montrer(lv) {
    var x = 48 + (lv - 1) * 1200 / 49;
    b.innerHTML = '<div class="h"><span>Niveau ' + lv + '</span><span>' + argent(prixNiveau(lv)) + '</span></div>' + (apportsNiveau(lv).length ? apportsNiveau(lv) : [{ ic: 'progression', t: 'Rien de neuf : une marche vers la suite' }]).slice(0, 4).map(function (a) { return '<div class="l">' + ic(a.ic) + esc(a.t) + '</div>'; }).join('');
    b.style.left = Math.max(0, Math.min(1296 - 290, x - 145)) + 'px'; b.style.top = '136px'; b.style.display = 'block';
  }
  var l = r.querySelectorAll('.cible');
  for (var i = 0; i < l.length; i++) (function (c) { c.addEventListener('mouseenter', function () { montrer(+c.getAttribute('data-niv')); }); })(l[i]);
  piste.addEventListener('mouseleave', function () { b.style.display = 'none'; });
  var s = Math.min(50, niveau() + 1);
  if (niveau() < 50) montrer(s);
}
function prestige() {
  var e = E(), P = C().prestige || {}, p = nb(e.prestige), n = niveau(), cp = prestigeCourant(), pmax = nb(P.max || 10);
  var haut = n < 50 ? '<div class="s">S\'ouvre au niveau 50 · tu es au niveau ' + n + '</div>'
    : p >= pmax ? '<div class="s">Prestige X : le plus haut. Ton nom est gravé à la mairie.</div>'
    : '<div class="s">Prestige ' + romain(p + 1) + ' : ' + (e.peut_prestige ? 'ton XP suffit, il est prêt' : fmt(cp.fait) + ' / ' + fmt(cp.besoin) + ' XP') + '</div><div class="barre or" style="width:420px;margin-top:10px"><i style="right:0;transform:scaleX(' + cp.part.toFixed(3) + ')"></i></div>';
  var bouton = n >= 50 && p < pmax && e.peut_prestige ? '<button class="btn principal pr-b" data-act="prestige">Passer prestige ' + romain(p + 1) + '<span class="sep"></span><span class="prix">' + argent(e.prix_prestige) + '</span></button>' : '';
  var hero = '<div class="panneau pr-hero court entre" style="height:176px"><span class="ins' + (p ? '' : ' eteint') + '">' + (p ? IC.blason(romain(p), p <= 3 ? 'bronze' : p <= 7 ? 'argent' : 'or') : IC.insigneNiveau('I', { eteint: true })) + '</span>' +
    '<div class="rang"><div class="t">' + (p ? 'Prestige ' + romain(p) : 'Prestige') + '</div>' + haut +
    '<div class="suite">Rien n\'est remis à zéro. Chaque prestige demande ' + fmt(nb(((P.paliers || [])[0] || {}).xp)) + ' XP et un prix, et ajoute <b>+1 % à tout ce que rapporte ton entreprise</b>, jusqu\'à +' + pmax + ' %.</div></div>' + bouton + '</div>';
  var metal = function (i) { return i < 3 ? 'bronze' : i < 7 ? 'argent' : 'or'; };
  var lignes = (P.paliers || []).map(function (d, i) {
    var fait = i < p, prochain = i === p;
    return '<div class="prestige-l' + (fait ? ' fait' : prochain ? ' prochain' : '') + '" style="top:' + (58 + i * 51) + 'px"><span class="ins">' + IC.blason(romain(i + 1), metal(i)) + '</span><span class="num">Prestige ' + romain(i + 1) + '</span>' +
      '<span class="rev">+' + (i + 1) + ' %</span><span class="rec">' + esc((P.recompenses || [])[i] || '') + '</span><span class="px">' + (fait ? ic('coche') + 'obtenu' : argent(d.prix)) + '</span></div>';
  }).join('');
  return hero + '<div class="panneau pr-liste entre"><div class="int" style="bottom:auto;display:flex;justify-content:space-between"><span class="etiquette">Prestiges I à X</span><span class="petit">revenu de toute l\'entreprise</span></div>' + lignes + '</div>';
}

 
PAGES.classement = function () {
  var c = X().classement || {}, top = c.top || [], cr = S.classement.critere, po = S.classement.portee;
  var NOMS = { ca_semaine: 'Chiffre d\'affaires', niveau: 'Niveau', prestige: 'Prestige' };
  var tete = '<div class="onglets">' + ['ca_semaine', 'niveau', 'prestige'].map(function (k) { return '<button class="' + (cr === k ? 'actif' : '') + '" data-act="classement" data-a="critere" data-b="' + k + '">' + NOMS[k] + '</button>'; }).join('') + '</div>' +
    '<div class="onglets" style="margin-left:8px"><button class="' + (po === 'domaine' ? 'actif' : '') + '" data-act="classement" data-a="portee" data-b="domaine">' + esc(Dom().nom || '') + '</button>' +
    '<button class="' + (po === 'general' ? 'actif' : '') + '" data-act="classement" data-a="portee" data-b="general">Tous les domaines</button></div>';
  function val(p) { return cr === 'ca_semaine' ? argent(p.valeur) : cr === 'niveau' ? 'niv. ' + fmt(p.niveau) : 'prestige ' + (p.prestige ? romain(p.prestige) : '0'); }
  function logo(p) { return '<span class="lg-in">' + emblemeDe(p.entreprise) + '</span>'; }
  if (c.critere && (c.critere !== cr || c.portee !== po)) top = [];
  var podium = '<div class="panneau podium-p entre"><div class="lueur"></div><div class="int" style="bottom:auto;display:flex;justify-content:space-between"><span class="etiquette">' + (cr === 'ca_semaine' ? 'Cette semaine' : 'Depuis toujours') + '</span><span class="petit">' + (cr === 'ca_semaine' ? 'remis à zéro lundi à 6 h' : '') + '</span></div>';
  function marche(i, x, y, d) {
    var p = top[i];
    if (!p) return '<div class="marche vide p' + (i + 1) + '" style="left:' + x + 'px;top:' + y + 'px;width:170px"><div class="cadre" style="width:' + d + 'px;height:' + d + 'px"><div class="in"></div></div><div class="place">' + (i + 1) + (i ? 'e' : 'er') + '</div><div class="n">Place libre</div></div>';
    return '<div class="marche p' + (i + 1) + (p.moi ? ' moi' : '') + '" style="left:' + x + 'px;top:' + y + 'px;width:170px">' + (i === 0 ? '<span class="couronne">' + ic('couronne') + '</span>' : '') +
      '<div class="cadre" style="width:' + d + 'px;height:' + d + 'px"><div class="in">' + logo(p) + '</div></div>' +
      '<div class="place">' + (i + 1) + (i ? 'e' : 'er') + '</div><div class="n">' + esc(p.nom) + '</div><div class="q">' + esc(p.pseudo || '') + (p.prestige ? ' · prestige ' + romain(p.prestige) : '') + '</div><div class="v">' + val(p) + '</div></div>';
  }
  podium += marche(1, 24, 150, 100) + marche(0, 195, 96, 136) + marche(2, 366, 150, 100) + '<div class="socle"></div><div class="regle">' +
    '<div class="l"><span class="tuile-ic or">' + ic('couronne') + '</span><div><div class="t">Le N°1 de la semaine</div><div class="s">Titre « Patron n°1 de la semaine · ' + esc(Dom().nom || '') + ' » pendant 7 jours et une couronne sur son enseigne.</div></div></div>' +
    '<div class="l"><span class="tuile-ic">' + ic('classement') + '</span><div><div class="t">2e et 3e</div><div class="s">Cadre argent et bronze au classement et sur les écrans de la ville.</div></div></div>' +
    '<div class="l"><span class="tuile-ic">' + ic('eclair') + '</span><div><div class="t">Du statut, jamais d\'argent</div><div class="s">Le classement ne rapporte pas d\'argent.</div></div></div></div></div>';
  var lignes = '<div class="entete"><span style="width:50px">Place</span><span style="width:52px"></span><span style="flex:1">Entreprise</span><span>' + NOMS[cr] + '</span></div>';
  if (!c.top) lignes += '<div class="petit vide-l">Chargement du classement…</div>';
  else if (!top.length) lignes += '<div class="petit vide-l">Personne n\'est encore classé. La première place est à prendre.</div>';
   
  else if (top.length <= 3) lignes += '<div class="petit vide-l">' + (top.length === 1 && top[0].moi
    ? 'Tu es seul au classement pour l\'instant : ta place est sur le podium. Les entreprises qui suivent s\'afficheront ici.'
    : 'Tout le monde tient sur le podium pour l\'instant. Les places suivantes s\'afficheront ici.') + '</div>';
  top.slice(3, 10).forEach(function (p, i) {
    lignes += '<div class="cl-ligne' + (p.moi ? ' moi' : '') + '" style="top:' + (56 + i * 60) + 'px"><span class="pl">' + (i + 4) + '</span><span class="lg">' + logo(p) + '</span>' +
      '<div class="q"><div class="t">' + esc(p.nom) + '</div><div class="s">' + esc(p.pseudo || (p.domaine && po === 'general' ? (S.stat.noms || {})[p.domaine] || '' : '')) + '</div></div><span class="v">' + val(p) + '</span></div>';
  });
  var moiDedans = top.some(function (p) { return p.moi; });
  if (c.place && !moiDedans) {
    lignes += '<div class="pointilles" style="top:' + (56 + 7 * 60 + 6) + 'px"><i></i><i></i><i></i></div>';
    lignes += '<div class="cl-ligne moi" style="top:' + (56 + 8 * 60 + 36) + 'px"><span class="pl">' + c.place + '</span><span class="lg">' + logo({ entreprise: E().id }) + '</span>' +
      '<div class="q"><div class="t">' + esc(E().nom) + '</div><div class="s">toi · ' + esc(rangNom()) + '</div></div><span class="v">' + val({ valeur: c.valeur, niveau: niveau(), prestige: nb(E().prestige) }) + '</span></div>';
  }
  if (c.ecart > 0 && c.place > 1) {
    var min = cr === 'ca_semaine' ? Math.ceil(c.ecart / Math.max(1, revenuActif()) * 60) : 0;
    lignes += '<div class="cl-ecart" style="top:' + (56 + 9 * 60 + 56) + 'px">' + ic('fleche') + '<span>Plus que <b>' + (cr === 'ca_semaine' ? argent(c.ecart) : fmt(c.ecart) + ' XP') + '</b> pour passer ' + (c.place - 1) + (c.place - 1 > 1 ? 'e' : 'er') + (min ? ' : environ ' + duree(min * 60) + ' de travail.' : '.') + '</span></div>';
  }
  return { titre: 'Classements', tete: tete, corps: podium + '<div class="panneau liste-c entre">' + lignes + '</div>' };
};

 
PAGES.quetes = function () {
  var e = E(), Q = e.quetes || {}, n = niveau();
  var relancesPermises = ((C().quetes || {}).relances || [9, 35]).filter(function (x) { return n >= x; }).length;
  var relancesRestantes = Math.max(0, relancesPermises - nb((Q.jour || {}).relances));
  function ligne(q, i, per) {
    var pr = quetePrix(per), ratio = Math.min(1, nb(q.prog) / (nb(q.obj) || 1)), gros = nb(q.obj) >= 10000;
    var txt = gros ? court(q.prog) + ' / ' + court(q.obj) : fmt(q.prog) + ' / ' + fmt(q.obj);
    var etat = q.fait ? '<span class="etat fini">' + ic('coche') + '</span>' : '<span class="etat rond" style="' + anneau(ratio, 'orange') + '"><i></i></span>';
    var rel = (!q.fait && per === 'jour' && relancesRestantes > 0) ? '<button class="relance" data-act="relancer" data-a="' + (i + 1) + '" title="Relancer cette quête">' + ic('relance') + '</button>' : '';
    return '<div class="qrow' + (q.fait ? ' fait' : '') + '">' + etat + '<div class="q"><div class="t">' + esc(q.texte) + '</div>' + (q.fait ? '' : '<div class="barre orange"><i style="right:0;transform:scaleX(' + ratio.toFixed(3) + ')"></i></div>') + '</div>' +
      '<div class="rec"><b>' + argent(pr.argent) + '</b><br>+' + pr.xp + ' XP</div>' + (q.fait ? '<span class="n recu">Reçu</span>' : '<span class="n">' + txt + '</span>') + rel + '</div>';
  }
  function bloc(per, titre, quand, top) {
    var p = Q[per] || {}, l = p.liste || [], faites = l.filter(function (q) { return q.fait; }).length, cf = quetePrix(per, true);
    return '<div class="qs-sec" style="top:' + top + 'px"><div class="h"><span class="titre-p">' + titre + '</span><span class="s">' + quand + (per === 'jour' ? ' · ' + (relancesPermises ? pluriel(relancesRestantes, 'relance') + ' aujourd\'hui' : 'relances au niveau ' + ((C().quetes || {}).relances || [9])[0]) : '') + '</span></div>' +
      '<div class="qs-l">' + (l.length ? l.map(function (q, i) { return ligne(q, i, per); }).join('') : '<div class="petit">Les quêtes arrivent ' + quand.replace('nouvelles ', '') + '.</div>') + '</div>' +
      '<div class="coffre-l' + (p.coffre ? ' ouvert' : '') + '"><span class="ci">' + ic('coffre') + '</span><div><div class="t">' + (p.coffre ? 'Coffre ouvert' : faites >= l.length - 1 && l.length ? 'Coffre : plus qu\'une quête' : 'Coffre : les ' + (l.length || 3) + ' quêtes faites') + '</div>' +
      '<div class="s">' + cf.xp + ' XP et ' + argent(cf.argent) + ' dans la caisse</div></div><span class="pts">' + l.map(function (q) { return '<i' + (q.fait ? ' class="on"' : '') + '></i>'; }).join('') + '</span></div></div>';
  }
  var gauche = '<div class="panneau qs-gauche entre">' + bloc('jour', 'Du jour', 'nouvelles demain à 6 h', 24) + bloc('semaine', 'De la semaine', 'nouvelles lundi à 6 h', 400) + '</div>';
  var ser = e.serie || {}, j = nb(ser.jours), paliers = (C().series || {}).paliers || [];
  var minAuj = ser.minutes_jour && nb(ser.minutes) || 0, minMin = nb((C().series || {}).minimum || 20);
  var debut = Math.floor(Math.max(0, j - 1) / 30) * 30, jours = '';
  for (var k = 1; k <= 30; k++) {
    var jj = debut + k, cls = 'j', inner = String(jj), coffre = paliers.some(function (p) { return p.jour === jj; }) || (jj > 30 && jj % 30 === 0);
    if (jj < j || (jj === j && minAuj >= minMin)) cls += ' fait'; else if (jj === j || (jj === j + 1 && minAuj < minMin && j === 0)) cls += ' auj';
    if (coffre) { cls += ' coffre'; if (jj <= j) cls += ' coffre-ouvert'; else inner = ic('coffre'); }
    jours += '<span class="' + cls + '">' + inner + '</span>';
  }
  var prochain = null;
  for (var i = 0; i < paliers.length; i++) if (paliers[i].jour > j) { prochain = paliers[i]; break; }
  if (!prochain && paliers.length) prochain = { jour: (Math.floor(j / 30) + 1) * 30, minutes_argent: paliers[paliers.length - 1].minutes_argent };
  var joker = ser.joker_mois && ser.joker_mois === X().mois ? 0 : nb((C().series || {}).joker || 1);
  var droite = '<div class="panneau qs-droite entre"><div class="lueur"></div>' +
    '<div class="serie-h"><span class="fl">' + IC.flamme() + '</span><div><div class="v">' + pluriel(j, 'jour') + '</div><div class="s">de série</div></div></div>' +
    '<div class="serie-txt">Un jour compte avec ' + minMin + ' minutes actives dans ton entreprise. <b>Aujourd\'hui : ' + (minAuj >= minMin ? 'c\'est compté.' : minAuj + ' min sur ' + minMin + '.') + '</b></div>' +
    '<div class="cal">' + jours + '</div>' +
    (prochain ? '<div class="prochain-coffre"><div class="coffre-l"><span class="ci">' + ic('coffre') + '</span><div><div class="t">Jour ' + prochain.jour + ', dans ' + pluriel(prochain.jour - j, 'jour') + '</div>' +
      '<div class="s">' + argent(argentMinutes(prochain.minutes_argent)) + (prochain.badge ? ' et le badge « ' + esc(prochain.badge) + ' »' : '') + '</div></div></div></div>' : '') +
    '<div class="joker"><span class="tuile-ic">' + ic('eclair') + '</span><div><div class="t">' + (joker ? '1 joker ce mois' : 'Joker du mois utilisé') + '</div><div class="s">' + (joker ? 'Il sauve tout seul un jour manqué.' : 'Le prochain arrive le 1er du mois.') + '</div></div></div></div>';
  return { titre: 'Quêtes et série', corps: gauche + droite };
};

 
var GENRES = {
  action: ['Commande', 'gain'], quete: ['Quête ou coffre', 'gain'], encaissement: ['Encaissement', 'sortie'], niveau: ['Niveau', 'charge'],
  prestige: ['Prestige', 'charge'], materiel: ['Matériel', 'charge'], embauche: ['Embauche', 'charge'], formation: ['Formation', 'charge'],
  stock: ['Stock', 'charge'], stock_auto: ['Stock automatique', 'charge'], casse: ['Casse de l\'entrepôt', 'perte'], convoi_braque: ['Convoi braqué', 'perte'],
  contrat: ['Contrat entre entreprises', 'gain'],
  achat: ['Achat de l\'entreprise', 'charge'], saut_chantier: ['Chantier terminé (Kristaux)', 'info'], saut_formation: ['Formation terminée (Kristaux)', 'info']
};
PAGES.comptes = function () {
  var e = E(), cp = X().comptes || {}, j = cp.journal || [];
  var benefH = revenuActif(), autoH = nb(e.autonomie_h);
  var part = { actions: nb(cp.actions), quetes: nb(cp.quetes), autonomie: Math.max(0, nb(e.ca_semaine) - nb(cp.actions) - nb(cp.quetes)) };
  var tot = part.actions + part.quetes + part.autonomie || 1;
  var hero = '<div class="panneau co-hero entre"><div class="etiquette">Chiffre d\'affaires de la semaine</div><div class="v metal-or">' + cellules(e.ca_semaine, '$') + '</div>' +
    '<div class="co-parts"><div class="barre-parts"><i class="p-a" style="width:' + (part.actions / tot * 100).toFixed(1) + '%"></i><i class="p-q" style="width:' + (part.quetes / tot * 100).toFixed(1) + '%"></i><i class="p-e" style="width:' + (part.autonomie / tot * 100).toFixed(1) + '%"></i></div>' +
    '<div class="legende-p"><span><i class="p-a"></i>Tes commandes <b>' + argent(part.actions) + '</b></span><span><i class="p-q"></i>Quêtes et coffres <b>' + argent(part.quetes) + '</b></span><span><i class="p-e"></i>Ton équipe <b>' + argent(part.autonomie) + '</b></span></div></div></div>';
  var heure = '<div class="panneau co-heure entre"><div class="int" style="bottom:auto"><span class="etiquette">Par heure</span></div><div class="co-kv">' +
    '<div><div class="k">Quand tu travailles</div><div class="w or">' + argent(benefH) + '</div></div><div><div class="k">Sans toi</div><div class="w">' + argent(autoH) + '</div></div>' +
    '<div><div class="k">Ce que produit l\'équipe</div><div class="w">' + argent(e.ca_h) + '</div></div><div><div class="k">Salaires</div><div class="w corail">- ' + argent(e.salaires_h) + '</div></div>' +
    '<div><div class="k">Stock consommé</div><div class="w corail">- ' + argent(consoSansToi() * nb((C().stock || {}).prix_unite || 200)) + '</div></div>' +
    '<div><div class="k">Bénéfice de l\'équipe</div><div class="w">' + argent(e.autonomie_h) + '</div></div></div></div>';
  var lignes = j.slice(0, 11).map(function (l) {
    var g = GENRES[l.genre] || [l.genre, 'info'], m = nb(l.montant), d = new Date(nb(l.t) * 1000);
    var quand = d.getDate() + '/' + (d.getMonth() + 1) + ' ' + d.getHours() + ' h ' + (d.getMinutes() < 10 ? '0' : '') + d.getMinutes();
    var signe = g[1] === 'gain' ? '+' : g[1] === 'sortie' ? '' : '';
    return '<div class="co-l ' + g[1] + '"><span class="q">' + quand + '</span><span class="t">' + esc(g[0]) + (l.detail ? '<small>' + esc(l.detail) + '</small>' : '') + '</span><span class="m">' + (m ? signe + argent(m) : '') + '</span></div>';
  }).join('');
  var journal = '<div class="panneau co-journal entre"><div class="int" style="bottom:auto;display:flex;justify-content:space-between"><span class="etiquette">Derniers mouvements</span><span class="petit">la caisse, le portefeuille et les dépenses</span></div>' +
    '<div class="co-liste">' + (lignes || '<div class="petit vide-l">' + (X().comptes ? 'Rien encore : tes premières commandes apparaîtront ici.' : 'Chargement…') + '</div>') + '</div></div>';
  var rent = nb(cp.investi) > 0 ? Math.min(1, nb(cp.ca_total) / nb(cp.investi)) : 0, a = X().achat || {};
  var investi = '<div class="panneau co-invest entre"><div class="int" style="bottom:auto"><span class="etiquette">Depuis l\'achat</span></div><div class="co-kv deux">' +
    '<div><div class="k">Investi (achat, niveaux, matériel, équipe)</div><div class="w">' + argent(cp.investi) + '</div></div>' +
    '<div><div class="k">Chiffre d\'affaires total</div><div class="w or">' + argent(cp.ca_total) + '</div></div></div>' +
    '<div class="co-rent"><div class="l"><span>Ton chiffre d\'affaires couvre ton investissement</span><b>' + Math.round(rent * 100) + ' %</b></div><div class="barre or"><i style="right:0;transform:scaleX(' + rent.toFixed(3) + ')"></i></div></div>' +
    '<div class="co-plafond"><div class="l"><span>Encaissé aujourd\'hui</span><b>' + court(e.encaisse_jour) + ' / ' + court(e.plafond_jour) + '</b></div><div class="barre"><i style="right:0;transform:scaleX(' + Math.min(1, nb(e.encaisse_jour) / (nb(e.plafond_jour) || 1)).toFixed(3) + ')"></i></div>' +
    '<div class="petit">Au-delà, l\'argent attend dans la caisse : rien n\'est perdu.</div></div>' +
    (a.kristaux ? '' : '<div class="co-revente">' + ic('revente') + '<span>Revendue aujourd\'hui, elle te rendrait <b>' + argent(montantRevente().total) + '</b>.</span></div>') + '</div>';
  return { titre: 'Comptes', corps: hero + heure + journal + investi };
};

 
PAGES.contrats = function () {
  var n = niveau(), K = C().contrats || {}, ouvert = n >= nb(K.niveau || 20);
  var regles = '<div class="ct-regles"><div class="l"><span class="tuile-ic">' + ic('eclair') + '</span><div><div class="t">+' + Math.round(nb(K.bonus || 0.15) * 100) + ' % pour les deux, ' + nb(K.duree_min || 30) + ' min</div><div class="s">Signé, chaque commande des deux patrons rapporte plus, jusqu\'à ' + court(K.plafond_bonus || 60000) + ' chacun.</div></div></div>' +
    '<div class="l"><span class="tuile-ic">' + ic('contrats') + '</span><div><div class="t">' + nb(K.max_par_paire_jour || 3) + ' contrats par jour</div><div class="s">Entre les deux mêmes entreprises, pour que ça reste du vrai commerce.</div></div></div>' +
    '<div class="l"><span class="tuile-ic">' + ic('horloge') + '</span><div><div class="t">Partenaires sérieux</div><div class="s">L\'autre patron doit avoir ' + nb(K.partenaire_heures_min || 20) + ' h de jeu.</div></div></div></div>';
  if (!ouvert) {
    return { titre: 'Contrats', corps: '<div class="panneau ct-ferme entre"><span class="tuile-ic grand">' + ic('cadenas') + '</span><div class="titre-p">Les contrats s\'ouvrent au niveau ' + nb(K.niveau || 20) + '</div>' +
      '<div class="texte">Encore ' + pluriel(nb(K.niveau || 20) - n, 'niveau') + '. Tu pourras alors travailler pour les autres entreprises de la ville, et elles pour toi.</div>' +
      '<div class="barre"><i style="right:0;transform:scaleX(' + (n / nb(K.niveau || 20)).toFixed(3) + ')"></i></div>' + regles + '</div>' };
  }
  
  
  var V = X().contrats || {}, recus = V.recus || [], envoyes = V.envoyes || [], parts = V.partenaires || [], histo = V.historique || [];
  var noms = (S.stat && S.stat.noms) || {};
  function dom(d) { return '<span class="ct-dom">' + esc(noms[d] || d || '') + '</span>'; }
  function ligne(classe, q, droite) { return '<div class="ct-l ' + classe + '">' + q + '<div class="ct-b">' + droite + '</div></div>'; }
  var h = '', place = 780 - 72, n;
  if (V.actif) {
    var A = V.actif, plaf = nb(K.plafond_bonus || 60000), part = Math.min(1, nb(A.bonus) / (plaf || 1));
    h += '<div class="ct-actif"><div class="ct-a-h"><span class="etiquette">Contrat en cours</span><span class="statut ok"><i></i>encore ' + duree(A.reste) + '</span></div>' +
      '<div class="ct-a-n">' + esc(A.nom) + ' ' + dom(A.dom) + '</div><div class="ct-a-q">' + esc(A.quoi) + ' · +' + Math.round(nb(K.bonus || 0.15) * 100) + ' % sur tes commandes</div>' +
      '<div class="ct-a-b"><div class="l"><span>Ton bonus</span><b class="or">' + argent(A.bonus) + '<span class="c46"> / ' + court(plaf) + '</span></b></div>' +
      '<div class="barre or"><i style="right:0;transform:scaleX(' + part.toFixed(3) + ')"></i></div>' +
      '<div class="petit">' + esc(A.nom) + ' a gagné ' + court(A.bonus_lui) + ' grâce à toi. Le jeu paie les deux : rien ne passe de l\'un à l\'autre.</div></div></div>';
    place -= 196;
  }
  if (recus.length) {
    h += '<div class="ct-sec"><span class="etiquette">Propositions reçues</span><span class="petit">' + recus.length + '</span></div>';
    recus.slice(0, 3).forEach(function (c) {
      h += ligne('recu', '<div class="q"><div class="t">' + esc(c.nom) + ' ' + dom(c.dom) + '</div><div class="s">' + esc(c.quoi) + ' · expire dans ' + duree(c.expire) + '</div></div>',
        '<button class="btn second petit-b" data-act="contrat" data-a="refuser" data-b="' + nb(c.id) + '">Refuser</button>' +
        '<button class="btn principal petit-b" data-act="contrat" data-a="accepter" data-b="' + nb(c.id) + '" data-nom="' + esc(c.nom) + '">Signer</button>');
    });
    place -= 40 + Math.min(3, recus.length) * 70;
  }
  if (envoyes.length) {
    h += '<div class="ct-sec"><span class="etiquette">Tes propositions</span><span class="petit">' + envoyes.length + ' / ' + nb(K.propositions_max || 3) + '</span></div>';
    envoyes.slice(0, 3).forEach(function (c) {
      h += ligne('envoye', '<div class="q"><div class="t">' + esc(c.nom) + ' ' + dom(c.dom) + '</div><div class="s">' + esc(c.quoi) + '</div></div>',
        '<span class="statut attente"><i></i>en attente · ' + duree(c.expire) + '</span><button class="btn second petit-b" data-act="contrat" data-a="annuler" data-b="' + nb(c.id) + '">Retirer</button>');
    });
    place -= 40 + Math.min(3, envoyes.length) * 70;
  }
  n = Math.max(0, Math.floor((place - 40) / 70));
  h += '<div class="ct-sec"><span class="etiquette">Proposer un contrat</span><span class="petit">patrons en ville avec qui travailler</span></div>';
  if (!parts.length) {
    h += '<div class="ct-rien"><span class="tuile-ic">' + ic('contrats') + '</span><div><div class="t">Aucun partenaire en ville</div><div class="s">Dès qu\'un patron d\'un métier voisin du tien est connecté, il apparaît ici.</div></div></div>';
  } else {
    parts.slice(0, Math.max(1, n)).forEach(function (p) {
      h += ligne('partenaire' + (p.ok ? '' : ' ferme'), '<div class="q"><div class="t">' + esc(p.nom) + ' ' + dom(p.dom) + '</div><div class="s">' + esc(p.quoi) + ' · ' + (p.pseudo ? esc(p.pseudo) + ' · ' : '') + 'niv. ' + nb(p.niveau) + '</div></div>',
        p.ok ? '<button class="btn second sar petit-b" data-act="contrat" data-a="proposer" data-b="' + nb(p.id) + '">Proposer</button>' : '<span class="ct-pourquoi">' + esc(p.raison || '') + '</span>');
    });
  }
  var lignesH = histo.map(function (c) {
    var et = { finie: ['ok', 'Terminé'], refusee: ['non', 'Refusé'], expiree: ['ferme', 'Expiré'], annulee: ['ferme', 'Annulé'] }[c.etat] || ['ferme', c.etat];
    return '<div class="ct-h"><div class="q"><div class="t">' + esc(c.nom) + '</div><div class="s">' + esc(c.quoi) + '</div></div>' +
      (c.etat === 'finie' ? '<b class="or">+' + court(c.bonus) + '</b>' : '<span class="statut ' + et[0] + '">' + et[1] + '</span>') + '</div>';
  }).join('');
  var cote = '<div class="panneau ct-cote entre"><div class="int" style="bottom:auto"><span class="etiquette">Comment ça marche</span></div>' + regles +
    '<div class="ct-histo"><div class="etiquette">Derniers contrats</div>' + (lignesH || '<div class="petit vide-l">Rien encore : tes contrats terminés s\'afficheront ici.</div>') + '</div></div>';
  return { titre: 'Contrats', sous: 'Entre entreprises de la ville', corps: '<div class="panneau ct-liste entre"><div class="ct-col">' + h + '</div></div>' + cote };
};

 
function sousOnglets(actif) {
  var o = [['', 'Identité'], ['tenues', 'Tenues'], ['vehicule', 'Véhicule'], ['bureau', 'Bureau'], ['revente', 'Revendre']];
  return '<div class="sous-onglets"><div class="onglets">' + o.map(function (x) { return '<button class="' + (x[0] === actif ? 'actif' : '') + '" data-act="sous" data-a="' + x[0] + '">' + x[1] + '</button>'; }).join('') + '</div></div>';
}
PAGES.entreprise = function (sous) {
  if (sous === 'vehicule') return vehicule();
  if (sous === 'tenues') return tenues();
  if (sous === 'bureau') return bureau();
  var e = E(), x = X(), K = C().kristaux || {}, lg = x.logo || {}, n = niveau();
  var perso = !!x.nom_perso, prixNom = nb(perso ? K.renommer : K.nom_perso);
  var statutLogo = { en_attente: '<span class="statut attente"><i></i>En attente de validation</span>', valide: '<span class="statut ok">' + ic('coche') + 'Validé</span>', refuse: '<span class="statut refuse">' + ic('moins') + 'Refusé</span>' }[lg.etat] || '<span class="statut ferme">aucun</span>';
  var texteLogo = lg.etat === 'en_attente' ? 'Envoyé. Les fondateurs le regardent sous 24 h. Tes ' + fmt(lg.kristaux || K.logo) + ' Kristaux ne partent qu\'une fois le logo validé ; refusé, rien n\'est débité.'
    : lg.etat === 'refuse' ? 'Refusé' + (lg.motif ? ' : « ' + esc(lg.motif) + ' »' : '') + '. Rien n\'a été débité. Tu peux en envoyer un autre.'
    : lg.etat === 'valide' ? 'Ton logo est sur ton bureau, tes véhicules et les classements. En changer : ' + fmt(K.changer_logo) + ' Kristaux, débités à la validation.'
    : 'Colle le lien direct de ton image (i.imgur.com ou Discord), PNG ou JPEG, 60 Ko au plus. ' + fmt(K.logo) + ' Kristaux, débités seulement une fois validé.';
  var identite = sousOnglets(sous === 'revente' ? 'revente' : '') +
    '<div class="panneau ent-gauche entre"><div class="int" style="bottom:auto"><span class="etiquette">Ton enseigne</span></div>' +
    '<div class="sol"></div><div class="enseigne"><div class="em">' + monEmbleme() + '</div><div class="n">' + esc(e.nom) + '</div>' +
    '<div class="s">' + esc(e.pseudo || '') + ' · ' + esc(rangNom()) + (x.local ? ' · ' + esc(x.local.court || x.local.nom) : '') + '</div></div>' +
    '<div class="ou-voit"><div class="o">' + ic('bureau') + '<div class="t">Écran du bureau</div><div class="s">ce que voient les autres</div></div>' +
    '<div class="o">' + ic('vehicule') + '<div class="t">Tes véhicules</div><div class="s">avec le flocage</div></div>' +
    '<div class="o">' + ic('classement') + '<div class="t">Classements</div><div class="s">et écrans de la ville</div></div></div></div>' +
    '<div class="panneau ent-droite entre">' +
    '<div class="reglage" style="top:28px"><div class="h"><span class="t">Nom</span><span class="statut ' + (perso ? 'ok' : 'ferme') + '">' + (perso ? 'le tien' : 'générique') + '</span></div>' +
      '<div class="d">' + (perso ? 'Ton nom apparaît partout. Le changer coûte ' + fmt(K.renommer) + ' Kristaux.' : 'Sans nom à toi, ton entreprise garde son numéro. Ton nom apparaît partout, tout de suite.') + '</div>' +
      '<input class="champ" id="champ-nom" type="text" maxlength="28" spellcheck="false" placeholder="' + esc(e.nom) + '">' +
      '<div class="rang-b"><button class="btn principal" data-act="nom">' + (perso ? 'Renommer' : 'Choisir mon nom') + '<span class="sep"></span>' + kr(prixNom) + '</button><span class="petit">3 à 28 lettres, chiffres, espaces</span></div>' +
      '<div class="ligne-h"></div></div>' +
    '<div class="reglage" style="top:262px"><div class="h"><span class="t">Logo</span>' + statutLogo + '</div>' +
      '<div class="logo-envoye"><span class="apercu">' + monEmbleme() + '</span><div class="d" style="margin:0">' + texteLogo + '</div></div>' +
      (lg.etat === 'en_attente' ? '' : '<input class="champ" id="champ-logo" type="text" maxlength="400" spellcheck="false" placeholder="https://i.imgur.com/…png">' +
      '<div class="rang-b"><button class="btn second" data-act="logo">' + ic('envoyer') + 'Envoyer l\'image</button></div>') +
      '<div class="ligne-h"></div></div></div>';
  

  if (sous === 'revente') identite += revente();
  return { titre: 'Mon entreprise', corps: identite, apres: function (r) { if (sous === 'revente') lierRevente(r); } };
};


function hexCouleur(c) { return c ? 'rgb(' + nb(c.r) + ',' + nb(c.g) + ',' + nb(c.b) + ')' : '#888'; }
function vehiculePalier() {
  var v = S.vehicule || {}, l = v.paliers || [], p = S.vehSel || nb(v.sorti);
  if (!p) for (var i = l.length; i >= 1; i--) if (l[i - 1] && l[i - 1].debloque) { p = i; break; }
  return Math.max(1, Math.min(5, p || 1));
}
function vehicule() {
  var v = S.vehicule;
  if (!v) {
    if (!S.vehiculeDemande) { S.vehiculeDemande = true; act('vehicule_etat', {}); }
    return { titre: 'Mon entreprise', corps: sousOnglets('vehicule') + '<div class="panneau ve-scene entre"><div class="scene"><div class="attente-r"><span class="disque"></span>Ton garage arrive…</div></div></div><div class="panneau ve-regl entre"></div>' };
  }
  var l = v.paliers || [], p = vehiculePalier(), pal = l[p - 1] || {}, noms = Dom().vehicules || [];
  var cle = 'vehicule' + p, rendu = S.rendus[cle];
  if (rendu === undefined && !S.rendusDemandes[cle] && pal.modele) { S.rendusDemandes[cle] = true; act('rendu', { quoi: 'vehicule', palier: p, modele: pal.modele, carrosserie: pal.carrosserie }); }
  if (!pal.modele) rendu = false;
  var sorti = nb(v.sorti) === p;
  var bouton = !pal.debloque ? '<button class="btn principal off" disabled>' + ic('cadenas') + 'Niveau ' + nb(pal.niveau) + '</button>'
    : sorti ? '<button class="btn second" data-act="vehicule_ranger">' + ic('cadenas') + 'Le ranger</button>'
    : '<button class="btn principal" data-act="vehicule_sortir" data-a="' + p + '">' + ic('gps') + 'Sortir le véhicule</button>';
  var scene = sousOnglets('vehicule') + '<div class="panneau ve-scene entre"><div class="scene"><div class="halo"></div><div class="sol-v2" style="top:420px;left:20px;right:20px;height:170px"></div>' +
    (rendu ? '<img class="rendu ve-rendu" src="' + rendu + '" alt="">' : rendu === false ? '<div class="modele3d">' + ic('vehicule') + 'Aperçu indisponible</div>' : '<div class="attente-r"><span class="disque"></span>Le jeu prépare l\'aperçu…</div>') +
    '<div class="titre-s"><div class="t">' + esc(court2(noms[p - 1] || pal.nom || 'Véhicule')) + '</div><div class="s">' + esc(pal.nomModele || '') + ' · niveau ' + nb(pal.niveau) + (sorti ? ' · en ville' : '') + '</div></div>' +
    '<div class="droite-s">' + bouton + '</div>' +
    '</div><div class="choix5">' + l.slice(0, 5).map(function (x, i) {
      var e = nb(v.sorti) === i + 1 ? '<div class="e porte">' + ic('gps') + 'en ville</div>' : x.floque ? '<div class="e ok">' + ic('coche') + 'floqué</div>'
        : x.debloque ? '<div class="e ok">' + ic('coche') + 'débloqué</div>' : '<div class="e">' + ic('cadenas') + 'niveau ' + nb(x.niveau) + '</div>';
      return '<div class="c' + (i + 1 === p ? ' sel' : '') + (x.debloque ? '' : ' ferme') + '" data-act="vehicule_voir" data-a="' + (i + 1) + '"><div class="t">' + esc(court2(noms[i] || x.nom || '')) + '</div><div class="s">' + esc(x.nomModele || '') + '</div>' + e + '</div>';
    }).join('') + '</div></div>';
  var C2 = v.couleurs || [], prix = v.prix || {}, op = v.options || {}, liv = v.livree || {};
  function nuancier(quoi, sel) {
    return '<div class="nuancier' + (pal.floque ? '' : ' ferme') + '">' + C2.map(function (c, i) {
      return '<i class="' + (i + 1 === nb(sel) ? 'sel' : '') + '" style="background:' + hexCouleur(c) + '" title="' + esc(c.nom) + '"' + (pal.floque ? ' data-act="vehicule_couleur" data-a="' + quoi + '" data-b="' + (i + 1) + '"' : '') + '></i>';
    }).join('') + '</div>';
  }
  var flocage = pal.floque ? '<div class="reglage ve-r1"><div class="h"><span class="t">Flocage</span><span class="statut ok">' + ic('coche') + 'floqué</span></div>' +
      '<div class="d">Ton logo et ton nom sur les portières, le capot et le hayon. Changer de couleurs est gratuit.</div></div>'
    : '<div class="reglage ve-r1"><div class="h"><span class="t">Livrée ' + esc(liv.nom || '') + '</span><span class="statut ferme">incluse</span></div>' +
      '<div class="d">' + esc(pal.gabarit === false ? 'Ce modèle n\'a pas de livrée peinte : peinture unie aux couleurs du domaine, emblème et nom sur les portières.'
        : liv.texte || 'La livrée de ton domaine, avec son emblème.') + ' Le flocage, en Kristaux, y ajoute ton logo, ton nom et tes couleurs, sur ce véhicule seulement. « Les 5 » floque aussi ceux que tu débloqueras.</div></div>';
  var achatFloc = pal.floque || !pal.debloque ? '' : '<div class="ve-achat"><button class="btn principal" data-act="vehicule_acheter" data-a="flocage" data-prix="' + nb(prix.flocage) + '" data-nom="Flocage de ce véhicule">Floquer ce véhicule<span class="sep"></span>' + kr(prix.flocage) + '</button>' +
    (l.some(function (x) { return x.floque; }) ? '' : '<button class="btn kristaux" data-act="vehicule_acheter" data-a="pack" data-prix="' + nb(prix.pack) + '" data-nom="Flocage des 5 véhicules">Les 5 : ' + kr(prix.pack) + '</button>') + '</div>';
  function option(quoi, nom, a) {
    return '<div class="opt"><span class="t">' + nom + '</span>' + (a ? '<span class="p ok">' + ic('coche') + 'à toi</span>'
      : '<button class="btn kristaux petit-b" data-act="vehicule_acheter" data-a="' + quoi + '" data-prix="' + nb(prix[quoi]) + '" data-nom="' + nom + '">' + kr(prix[quoi]) + '</button>') + '</div>';
  }
  var klaxon = nb(op.klaxon) > 0 ? '<div class="opt"><span class="t">Klaxon</span><span class="klaxons">' + (v.klaxons || []).map(function (k, i) {
      return '<button class="puce-k' + (nb(op.klaxon) === i + 1 ? ' sel' : '') + '" data-act="vehicule_klaxon" data-a="' + (i + 1) + '">' + esc(k) + '</button>'; }).join('') + '</span></div>'
    : option('klaxon', 'Klaxon au choix', false);
  var regl = '<div class="panneau ve-regl entre">' + flocage +
    '<div class="reglage ve-r2"><div class="etiquette">Carrosserie</div>' + nuancier('carrosserie', pal.carrosserie) + '</div>' +
    '<div class="reglage ve-r3"><div class="etiquette">Bande</div>' + nuancier('bande', pal.bande) + '</div>' +
    '<div class="reglage ve-r4"><div class="etiquette" style="margin-bottom:12px">Options, pour tes 5 véhicules</div>' +
      option('jantes', 'Jantes à la couleur de bande', op.jantes) + option('neons', 'Néons de bas de caisse', op.neons) + klaxon + '</div>' +
    achatFloc + '</div>';
  return { titre: 'Mon entreprise', corps: scene + regl };
}



function tenues() {
  var cat = S.tenues, K = C().kristaux || {};
  if (!cat) {
    if (!S.tenuesDemandees) { S.tenuesDemandees = true; act('tenue_catalogue', {}); }
    return { titre: 'Mon entreprise', corps: sousOnglets('tenues') + '<div class="panneau te-scene entre"><div class="scene"><div class="attente-r"><span class="disque"></span>Ta penderie arrive…</div></div></div>' +
      '<div class="panneau te-regl entre"></div>' };
  }
  var l = cat.tenues || [];
  var sel = null, voulu = S.tenueSel || (cat.porte ? cat.palier_porte : 0) || cat.palier || cat.palier_max;
  for (var i = 0; i < l.length; i++) if (l[i].palier === voulu) sel = l[i];
  sel = sel || l[0] || { palier: 1, nom: 'Tenue', variantes: [] };
  var portee = cat.porte && cat.palier_porte === sel.palier;
  var cle = 'tenue' + sel.palier, rendu = S.rendus[cle];
  if (rendu === undefined && !S.rendusDemandes[cle]) { S.rendusDemandes[cle] = true; act('rendu', { quoi: 'tenue', palier: sel.palier }); }
  var bouton = portee ? '<button class="btn second te-b" data-act="tenue_retirer">' + ic('tenue') + 'Retirer la tenue</button>'
    : !sel.debloquee ? '<button class="btn principal te-b off" disabled>' + ic('cadenas') + 'Se débloque au niveau ' + sel.niveau + '</button>'
    : X().metier_autorise === false ? '<button class="btn principal te-b off" disabled>' + ic('cadenas') + 'Pas dans ton métier actuel</button>'
    : '<button class="btn principal te-b" data-act="tenue_enfiler">' + ic('tenue') + 'Enfiler la tenue de l\'entreprise</button>';
  var scene = sousOnglets('tenues') + '<div class="panneau te-scene entre"><div class="scene"><div class="halo"></div><div class="sol-v2" style="top:500px;left:90px;right:90px;height:110px"></div>' +
    (rendu ? '<img class="rendu te-rendu" src="' + rendu + '" alt="">' : rendu === false ? '<div class="modele3d">' + ic('tenue') + 'Aperçu indisponible</div>' : '<div class="attente-r"><span class="disque"></span>Le jeu prépare l\'aperçu…</div>') +
    '<div class="titre-s"><div class="t">' + esc(sel.nom) + '</div><div class="s">' + esc(sel.desc || '') + '</div></div>' +
    '<div class="te-bas">' + bouton + '</div></div></div>';
  var cartes = '<div class="choix5 te-choix">' + l.slice(0, 5).map(function (t) {
    var e = t.palier === cat.palier_porte && cat.porte ? '<div class="e porte">' + ic('coche') + 'portée</div>' : t.debloquee ? '<div class="e ok">' + ic('coche') + 'débloquée</div>'
      : '<div class="e">' + ic('cadenas') + 'niveau ' + t.niveau + '</div>';
    return '<div class="c' + (t === sel ? ' sel' : '') + (t.debloquee ? '' : ' ferme') + '" data-act="tenue_voir" data-a="' + t.palier + '"><div class="t">' + esc(t.nom) + '</div>' + e + '</div>';
  }).join('') + '</div>';
  var vs = sel.variantes || [], aVendre = vs.filter(function (v) { return v.vendue && !v.a; }).length;
  var nuancier = '<div class="nuancier">' + '<i class="origine' + (!sel.choisie ? ' sel' : '') + '" data-act="tenue_variante" data-a="origine" title="D\'origine"></i>' + vs.map(function (v) {
    var cls = (sel.choisie === v.id ? 'sel' : '') + (v.a ? ' a' : v.vendue ? ' vend' : ' non') + (v.prestige ? ' prestige' : '');
    return '<i class="' + cls + '" style="background:' + esc(v.teinte || '#888') + '" data-act="tenue_variante" data-a="' + esc(v.id) + '" title="' + esc(v.nom) + '">' + (v.a ? '' : v.vendue ? '' : ic('cadenas')) + '</i>';
  }).join('') + '</div>';
  var nomSel = '';
  vs.forEach(function (v) { if (v.id === sel.choisie) nomSel = v.nom; });
  var acc = (cat.accessoires || []).map(function (a) {
    var etat = a.a ? '<button class="bascule' + (a.actif ? ' on' : '') + '" data-act="tenue_accessoire" data-a="' + esc(a.id) + '" data-b="' + (a.actif ? '0' : '1') + '"><i></i></button>'
      : a.dispo ? '<button class="btn kristaux petit-b" data-act="tenue_acheter" data-a="accessoire" data-b="' + esc(a.id) + '" data-prix="' + nb(a.prix) + '" data-nom="' + esc(a.nom) + '">' + kr(a.prix) + '</button>'
      : '<span class="p">bientôt</span>';
    return '<div class="opt' + (a.a || a.dispo ? '' : ' ferme') + '"><span class="t">' + esc(a.nom) + '</span>' + etat + '</div>';
  }).join('');
  var lg = cat.logo || {};
  var logo = '<div class="opt' + (lg.a || lg.valide ? '' : ' ferme') + '"><span class="t">Ton logo brodé' + (lg.valide ? '' : ' · dès que ton logo est validé') + '</span>' +
    (lg.a ? '<button class="bascule' + (cat.logo_actif ? ' on' : '') + '" data-act="tenue_logo" data-b="' + (cat.logo_actif ? '0' : '1') + '"><i></i></button>'
      : lg.valide ? '<button class="btn kristaux petit-b" data-act="tenue_acheter" data-a="logo" data-prix="' + nb((cat.prix || {}).logo) + '" data-nom="Logo brodé">' + kr((cat.prix || {}).logo) + '</button>' : '<span class="p">' + kr((cat.prix || {}).logo) + '</span>') + '</div>';
  var regl = '<div class="panneau te-regl entre"><div class="int" style="bottom:auto"><span class="etiquette">Tes ' + l.length + ' tenues : celle de ton rang est gratuite</span></div>' + cartes +
    '<div class="reglage" style="top:186px"><div class="h"><span class="t">Variantes de couleur</span><span class="kr" style="font-family:var(--fort);color:var(--menthe)">' + IC.kristal() + fmt((cat.prix || {}).couleur || K.tenue_couleur) + ' la variante</span></div>' +
      nuancier + '<div class="petit te-v">' + (nomSel ? 'Portée : ' + esc(nomSel) : 'D\'origine') + (sel.debloquee ? '' : ' · tenue pas encore débloquée') + '</div></div>' +
    '<div class="reglage" style="top:318px"><div class="etiquette" style="margin-bottom:12px">Sur la tenue</div>' + logo + acc + '</div>' +
    '<div class="reglage" style="top:600px"><div class="coffre-l"><span class="tuile-ic or">' + ic('couronne') + '</span><div><div class="t">Pack Légende</div><div class="s">' + (sel.pack ? 'À toi pour cette tenue' : 'Les variantes de cette tenue d\'un coup') + '</div></div>' +
      (sel.pack || !aVendre || !sel.debloquee ? '<span class="kr prix-pack">' + (sel.pack ? ic('coche') : IC.kristal() + '<span>' + fmt((cat.prix || {}).pack) + '</span>') + '</span>'
        : '<button class="btn kristaux petit-b prix-pack" data-act="tenue_acheter" data-a="pack" data-prix="' + nb((cat.prix || {}).pack) + '" data-nom="Pack Légende">' + kr((cat.prix || {}).pack) + '</button>') + '</div></div></div>';
  return { titre: 'Mon entreprise', corps: scene + regl };
}
function bureau() {
  var n = niveau(), noms = C().bureaux || [], niv = C().bureau_niveaux || [1, 13, 26, 38, 50], dore = nb(E().prestige) >= 3;
  var pal = 0; niv.forEach(function (lv, i) { if (n >= lv) pal = i + 1; });
  var gauche = sousOnglets('bureau') + '<div class="panneau bu-gauche entre"><div class="int" style="bottom:auto"><span class="etiquette">Ton bureau</span></div>' +
    '<div class="bu-actuel"><span class="tuile-ic grand' + (dore ? ' or' : '') + '">' + ic('bureau') + '</span><div><div class="titre-p">' + esc(court2(noms[pal - 1] || 'Bureau')) + (dore ? ' · en or' : '') + '</div><div class="texte">' + esc((String(noms[pal - 1] || '').match(/\((.*)\)/) || [])[1] || '') + '</div></div></div>' +
    '<div class="bu-paliers">' + noms.map(function (nm, i) {
      var ok = n >= nb(niv[i]);
      return '<div class="bu-p' + (i + 1 === pal ? ' sel' : ok ? ' fait' : ' ferme') + '"><span class="nv">' + niv[i] + '</span><div><div class="t">' + esc(court2(nm)) + '</div><div class="s">' + esc((String(nm).match(/\((.*)\)/) || [])[1] || '') + '</div></div>' +
        (ok ? ic('coche') : ic('cadenas')) + '</div>';
    }).join('') + '</div>' +
    '<div class="bu-regle">' + ic('eclair') + '<span>Ton bureau est fixe : il t\'attend ' + esc(X().bureau || 'dans ton lieu') + '. Il change d\'allure tout seul avec tes rangs.</span></div></div>';
  

  var suivant = noms[pal], lvS = nb(niv[pal]), lvA = nb(niv[pal - 1]) || 1;
  var part = suivant ? Math.max(0, Math.min(1, (n - lvA) / Math.max(1, lvS - lvA))) : 1;
  var droite = '<div class="panneau bu-deco entre"><div class="int" style="bottom:auto"><span class="etiquette">' + (suivant ? 'Prochain bureau' : 'Le plus beau bureau') + '</span></div>' +
    (suivant
      ? '<div class="bu-suivant"><span class="tuile-ic grand">' + ic('bureau') + '</span><div><div class="titre-p">' + esc(court2(suivant)) + '</div><div class="texte">' + esc((String(suivant).match(/\((.*)\)/) || [])[1] || '') + '</div></div></div>' +
        '<div class="bu-avance"><div class="bu-av-l"><span>Niveau ' + n + '</span><]==]


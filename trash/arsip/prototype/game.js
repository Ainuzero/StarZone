(() => {
  "use strict";

  const T = 32; // tile size in world px
  const COLS = 56;
  const ROWS = 20;
  const WORLD_W = COLS * T;
  const WORLD_H = ROWS * T;

  // Tile types
  const VOID = 0;
  const WALL = 1;
  const DOOR = 2;
  const GLASS = 3;
  const FLOOR_CORR = 10;
  const FLOOR_ENGINE = 11;
  const FLOOR_PANTRY = 12;
  const FLOOR_BED_GUEST = 13;
  const FLOOR_BED_MC = 14;
  const FLOOR_BATH = 15;
  const FLOOR_MEETING = 16;
  const FLOOR_COCKPIT = 17;
  const FLOOR_MED = 18;
  const FLOOR_FOOD = 19;
  const FLOOR_WORK = 20;
  const FLOOR_DEPLOY = 21;
  const FLOOR_HAZARD = 22;

  const canvas = document.getElementById("game");
  const ctx = canvas.getContext("2d");

  // UI refs
  const hudName = document.getElementById("hud-name");
  const hudOutfit = document.getElementById("hud-outfit");
  const hudRoom = document.getElementById("hud-room");
  const dialogBox = document.getElementById("dialog-box");
  const dialogSpeaker = document.getElementById("dialog-speaker");
  const dialogText = document.getElementById("dialog-text");
  const interactLabel = document.getElementById("interact-label");
  const btnInteract = document.getElementById("btn-interact");
  const btnSprint = document.getElementById("btn-sprint");
  const titleOverlay = document.getElementById("title-overlay");
  const mcNameInput = document.getElementById("mc-name-input");
  const btnStart = document.getElementById("btn-start");
  const minimapOverlay = document.getElementById("minimap-overlay");
  const minimapCanvas = document.getElementById("minimap-canvas");
  const galaxyOverlay = document.getElementById("galaxy-overlay");
  const galaxyCanvas = document.getElementById("galaxy-canvas");
  const galaxyStatus = document.getElementById("galaxy-status");

  // State
  const state = {
    started: false,
    paused: false,
    mcName: "Ryu",
    outfit: "casual", // "casual" | "eva"
    outfitFlash: 0,
    time: 0,
    sprintToggle: false,
    activeDialog: null,
    activeInteract: null,
    waypoint: null,
    selectedPlanet: 1,
    camera: { x: 0, y: 0, zoom: 1.5 },
  };

  // Player (coordinates in world px; feet center)
  const player = {
    x: 50.5 * T,
    y: 10.2 * T,
    dir: 3, // 0:up, 1:left, 2:down, 3:right
    moving: false,
    animTime: 0,
    halfW: 9,
    halfH: 6,
  };

  // Load spritesheets & sliced Apollo-Era NASA assets
  const sprites = { casual: new Image(), eva: new Image() };
  sprites.casual.src = "assets/ryu-casual.png";
  sprites.eva.src = "assets/ryu-eva.png";

  const loadSliced = (rel) => {
    const img = new Image();
    img.src = `assets/sliced/${rel}`;
    return img;
  };
  const shipExtImg = loadSliced("apollo01-exterior.png");

  const FLOOR_SPRITES = {
    [FLOOR_CORR]: loadSliced("floors/corridor_4.png"),
    [FLOOR_ENGINE]: loadSliced("floors/engine_0.png"),
    [FLOOR_PANTRY]: loadSliced("floors/pantry_0.png"),
    [FLOOR_BED_GUEST]: loadSliced("floors/crew_quarters_0.png"),
    [FLOOR_BED_MC]: loadSliced("floors/crew_quarters_2.png"),
    [FLOOR_BATH]: loadSliced("floors/bathroom_0.png"),
    [FLOOR_MEETING]: loadSliced("floors/meeting_0.png"),
    [FLOOR_COCKPIT]: loadSliced("floors/cockpit_0.png"),
    [FLOOR_WORK]: loadSliced("floors/storage_0.png"),
    [FLOOR_DEPLOY]: loadSliced("floors/engine_4.png"),
  };

  const PROP_SPRITES = {
    reactor: loadSliced("engine/row0_col0.png"),
    fuel_tank: loadSliced("engine/row1_col0.png"),
    console: loadSliced("engine/row3_col0.png"),
    kitchen_counter: loadSliced("pantry/row0_col0.png"),
    bar_counter: loadSliced("pantry/row1_col0.png"),
    fridge: loadSliced("pantry/row2_col0.png"),
    dining_table: loadSliced("pantry/row5_col0.png"),
    shower: loadSliced("bathroom/row0_col0.png"),
    toilet: loadSliced("bathroom/row1_col0.png"),
    sink: loadSliced("bathroom/row2_col0.png"),
    bed_empty: loadSliced("bedroom/row0_col0.png"),
    bed_mc: loadSliced("bedroom/row0_col0.png"),
    desk: loadSliced("bedroom/row1_col0.png"),
    wardrobe: loadSliced("bedroom/row3_col0.png"),
    holo_table: loadSliced("cockpit/row3_col0.png"),
    crate: loadSliced("workshop/row0_col0.png"),
    shelf: loadSliced("workshop/row1_col0.png"),
    workbench: loadSliced("workshop/row2_col0.png"),
    eva_locker: loadSliced("lounge/row1_col1.png"),
    bench: loadSliced("lounge/row0_col1.png"),
    cockpit_console: loadSliced("cockpit/row1_col3.png"),
    captain_chair: loadSliced("cockpit/row0_col1.png"),
  };

  // Starfield
  const stars = Array.from({ length: 240 }, () => ({
    x: Math.random(),
    y: Math.random(),
    s: Math.random() < 0.18 ? 2 : 1,
    p: Math.random() * Math.PI * 2,
    spd: 0.004 + Math.random() * 0.015,
    c: ["#ffffff", "#cfe8ff", "#ffe9c2", "#a5f3fc"][Math.floor(Math.random() * 4)],
  }));

  // Floating dust motes inside the ship
  const motes = Array.from({ length: 42 }, () => ({
    x: (2 + Math.random() * 51) * T,
    y: (2 + Math.random() * 16) * T,
    vx: (Math.random() - 0.5) * 7,
    vy: -3 - Math.random() * 5,
    a: 0.18 + Math.random() * 0.35,
  }));

  // Rooms metadata
  const ROOMS = [
    { id: "engine", name: "Ruang Mesin", x1: 2, y1: 2, x2: 7, y2: 17, floor: FLOOR_ENGINE, color: "#523b2d" },
    { id: "pantry", name: "Pantry (Dapur & Bar)", x1: 9, y1: 2, x2: 17, y2: 7, floor: FLOOR_PANTRY, color: "#6e4e35" },
    { id: "bed_guest", name: "Kamar Lain (Kosong)", x1: 19, y1: 2, x2: 27, y2: 7, floor: FLOOR_BED_GUEST, color: "#4d5975" },
    { id: "bed_mc", name: "Kamar MC", x1: 29, y1: 2, x2: 37, y2: 7, floor: FLOOR_BED_MC, color: "#3d5478" },
    { id: "meeting", name: "Ruang Meeting", x1: 39, y1: 2, x2: 47, y2: 7, floor: FLOOR_MEETING, color: "#36465f" },
    { id: "corridor", name: "Lorong Utama", x1: 9, y1: 9, x2: 47, y2: 11, floor: FLOOR_CORR, color: "#353e4e" },
    { id: "medbay", name: "Ruang Kesehatan", x1: 9, y1: 13, x2: 17, y2: 17, floor: FLOOR_MED, color: "#4e7378" },
    { id: "food", name: "Ruang Produksi Makanan", x1: 19, y1: 13, x2: 27, y2: 17, floor: FLOOR_FOOD, color: "#355d47" },
    { id: "workshop", name: "Gudang & Workshop", x1: 29, y1: 13, x2: 37, y2: 17, floor: FLOOR_WORK, color: "#524a3f" },
    { id: "deploy", name: "Ruang Deploy (Airlock)", x1: 39, y1: 13, x2: 47, y2: 17, floor: FLOOR_DEPLOY, color: "#424a58" },
    { id: "cockpit", name: "Kokpit Apollo 01", x1: 49, y1: 4, x2: 53, y2: 15, floor: FLOOR_COCKPIT, color: "#2d4c66" },
  ];

  // Build map grid
  const map = Array.from({ length: ROWS }, () => Array(COLS).fill(VOID));
  const fillRect = (x1, y1, x2, y2, val) => {
    for (let y = y1; y <= y2; y++) {
      for (let x = x1; x <= x2; x++) {
        if (y >= 0 && y < ROWS && x >= 0 && x < COLS) map[y][x] = val;
      }
    }
  };

  // Hull outer shell
  fillRect(1, 1, 48, 18, WALL);
  // Cockpit rounded nose hull
  fillRect(49, 3, 53, 16, WALL);
  fillRect(54, 5, 54, 14, GLASS);

  // Carve rooms
  for (const r of ROOMS) {
    fillRect(r.x1, r.y1, r.x2, r.y2, r.floor);
  }
  // Cockpit tapered nose floor
  map[4][53] = WALL;
  map[15][53] = WALL;
  map[4][54] = GLASS;
  map[15][54] = GLASS;
  fillRect(53, 5, 53, 14, FLOOR_COCKPIT);
  // Cockpit front glass windows
  map[3][52] = WALL;
  map[16][52] = WALL;

  // En-suite bathrooms inside both bedrooms
  // Kamar Lain bathroom: (19..21, 2..3), wall y=4, door x=20
  fillRect(19, 2, 21, 3, FLOOR_BATH);
  fillRect(19, 4, 22, 4, WALL);
  fillRect(22, 2, 22, 4, WALL);
  map[4][20] = DOOR;

  // Kamar MC bathroom: (29..31, 2..3), wall y=4, door x=30
  fillRect(29, 2, 31, 3, FLOOR_BATH);
  fillRect(29, 4, 32, 4, WALL);
  fillRect(32, 2, 32, 4, WALL);
  map[4][30] = DOOR;

  // Deploy hazard zone near airlock door
  fillRect(42, 16, 44, 17, FLOOR_HAZARD);

  // Automatic doors between rooms and corridor / engine / cockpit
  const doorGroups = [
    { id: "d_engine", tiles: [[8, 9], [8, 10]], vert: true, open: 0 },
    { id: "d_cockpit", tiles: [[48, 9], [48, 10]], vert: true, open: 0 },
    { id: "d_pantry", tiles: [[12, 8], [13, 8]], vert: false, open: 0 },
    { id: "d_bed_g", tiles: [[23, 8], [24, 8]], vert: false, open: 0 },
    { id: "d_bed_m", tiles: [[33, 8], [34, 8]], vert: false, open: 0 },
    { id: "d_meeting", tiles: [[42, 8], [43, 8]], vert: false, open: 0 },
    { id: "d_med", tiles: [[12, 12], [13, 12]], vert: false, open: 0 },
    { id: "d_food", tiles: [[23, 12], [24, 12]], vert: false, open: 0 },
    { id: "d_work", tiles: [[33, 12], [34, 12]], vert: false, open: 0 },
    { id: "d_deploy", tiles: [[42, 12], [43, 12]], vert: false, open: 0 },
    { id: "d_bath_g", tiles: [[20, 4]], vert: false, open: 0 },
    { id: "d_bath_m", tiles: [[30, 4]], vert: false, open: 0 },
  ];
  for (const dg of doorGroups) {
    for (const [x, y] of dg.tiles) map[y][x] = DOOR;
  }

  // Props (solid + visual) in tile units {x, y, w, h, kind, solid, label}
  const PROPS = [
    // Engine Room
    { x: 3.5, y: 8, w: 3, h: 4, kind: "reactor", solid: true },
    { x: 2.3, y: 2.4, w: 2, h: 2.2, kind: "fuel_tank", solid: true },
    { x: 5.2, y: 2.4, w: 2, h: 2.2, kind: "fuel_tank", solid: true },
    { x: 2.3, y: 15, w: 2, h: 2.2, kind: "fuel_tank", solid: true },
    { x: 5.2, y: 15, w: 2, h: 2.2, kind: "fuel_tank", solid: true },
    { x: 5.6, y: 6.2, w: 1.8, h: 1.1, kind: "console", solid: true },

    // Pantry (Kitchen + Bar + Dining)
    { x: 9.2, y: 2.1, w: 5.4, h: 1.1, kind: "kitchen_counter", solid: true },
    { x: 15.5, y: 2.1, w: 1.8, h: 1.4, kind: "fridge", solid: true },
    { x: 9.4, y: 4.5, w: 3.6, h: 1.0, kind: "bar_counter", solid: true },
    { x: 14.3, y: 4.8, w: 2.8, h: 1.2, kind: "dining_table", solid: true },

    // Kamar Lain (Kosong) + En-suite
    { x: 19.2, y: 2.1, w: 1.0, h: 1.1, kind: "shower", solid: true },
    { x: 20.5, y: 2.1, w: 0.9, h: 0.7, kind: "sink", solid: true },
    { x: 21.4, y: 2.6, w: 0.6, h: 0.8, kind: "toilet", solid: true },
    { x: 25.3, y: 2.2, w: 1.8, h: 2.4, kind: "bed_empty", solid: true },
    { x: 23.2, y: 2.2, w: 1.6, h: 1.0, kind: "desk", solid: true },
    { x: 26.2, y: 5.8, w: 1.4, h: 1.2, kind: "wardrobe", solid: true },

    // Kamar MC (Ryu) + En-suite
    { x: 29.2, y: 2.1, w: 1.0, h: 1.1, kind: "shower", solid: true },
    { x: 30.5, y: 2.1, w: 0.9, h: 0.7, kind: "sink", solid: true },
    { x: 31.4, y: 2.6, w: 0.6, h: 0.8, kind: "toilet", solid: true },
    { x: 35.1, y: 2.2, w: 2.1, h: 2.5, kind: "bed_mc", solid: true },
    { x: 33.0, y: 2.2, w: 1.6, h: 1.0, kind: "desk", solid: true },
    { x: 36.1, y: 5.8, w: 1.4, h: 1.2, kind: "wardrobe", solid: true },

    // Ruang Meeting
    { x: 41.2, y: 3.7, w: 4.4, h: 2.3, kind: "holo_table", solid: true },
    { x: 41.5, y: 2.1, w: 3.8, h: 0.7, kind: "wall_screen", solid: true },

    // Medbay
    { x: 9.5, y: 15.0, w: 1.8, h: 2.2, kind: "med_bed", solid: true },
    { x: 12.2, y: 15.0, w: 1.8, h: 2.2, kind: "med_bed", solid: true },
    { x: 15.4, y: 15.2, w: 1.8, h: 1.9, kind: "med_pod", solid: true },
    { x: 15.3, y: 13.1, w: 2.0, h: 0.8, kind: "med_cabinet", solid: true },

    // Produksi Makanan
    { x: 19.5, y: 14.3, w: 2.6, h: 1.2, kind: "hydro_bed", solid: true },
    { x: 19.5, y: 16.0, w: 2.6, h: 1.2, kind: "hydro_bed", solid: true },
    { x: 23.6, y: 14.3, w: 1.3, h: 2.3, kind: "bioreactor", solid: true },
    { x: 25.4, y: 14.3, w: 1.3, h: 2.3, kind: "bioreactor", solid: true },

    // Gudang & Workshop
    { x: 29.4, y: 14.8, w: 1.5, h: 1.3, kind: "crate", solid: true },
    { x: 31.1, y: 15.2, w: 1.4, h: 1.4, kind: "crate", solid: true },
    { x: 33.4, y: 14.8, w: 2.6, h: 1.3, kind: "workbench", solid: true },
    { x: 36.2, y: 13.3, w: 1.4, h: 2.6, kind: "shelf", solid: true },

    // Ruang Deploy (Airlock)
    { x: 39.3, y: 13.5, w: 1.5, h: 2.6, kind: "eva_locker", solid: true },
    { x: 45.2, y: 14.2, w: 1.9, h: 2.2, kind: "bench", solid: true },

    // Cockpit
    { x: 52.0, y: 6.2, w: 1.3, h: 7.6, kind: "cockpit_console", solid: true },
    { x: 50.6, y: 9.2, w: 1.1, h: 1.6, kind: "captain_chair", solid: false },
  ];

  // Interactable points
  const INTERACTABLES = [
    {
      x: 52.2 * T, y: 10.0 * T, r: 46,
      label: "Peta Galaksi",
      action: () => openGalaxyMap(),
    },
    {
      x: 52.2 * T, y: 7.2 * T, r: 42,
      label: "Cek Status Apollo 01",
      action: () => showDialog("Komputer Apollo 01", "Model: Apollo 01 (Standard). Lambung 100%, Bahan Bakar 100%, Warp Core: SIAGA. Silakan pasang rute di Peta Galaksi untuk Auto-Pilot."),
    },
    {
      x: 40.1 * T, y: 14.8 * T, r: 48,
      label: "Ganti Baju (Kasual ↔ EVA)",
      action: () => {
        state.outfit = state.outfit === "casual" ? "eva" : "casual";
        state.outfitFlash = 1.0;
        updateHud();
        const msg = state.outfit === "eva"
          ? `${state.mcName} mengenakan Baju Astronot Apollo 01 (EVA Suit). Sistem oksigen & jetpack aktif.`
          : `${state.mcName} melepas Baju Astronot dan kembali memakai seragam kapten kasual.`;
        showDialog("Lemari Baju Astronot", msg);
      },
    },
    {
      x: 43.5 * T, y: 17.0 * T, r: 44,
      label: "Pintu Airlock Deploy",
      action: () => showDialog("Area Deploy", state.outfit === "eva"
        ? "Baju Astronot sudah terpasang! Saat ini Apollo 01 masih berada di orbit—pendaratan planet hadir di Fase 3."
        : "Peringatan: belum mendarat di planet & kamu belum memakai Baju Astronot dari lemari di sebelah kiri."),
    },
    {
      x: 46.1 * T, y: 15.2 * T, r: 40,
      label: "Bangku Tunggu",
      action: () => showDialog(state.mcName, "Bangku panjang untuk kru menunggu sebelum deploy ke permukaan planet."),
    },
    {
      x: 36.1 * T, y: 3.5 * T, r: 48,
      label: "Istirahat di Ranjang",
      action: () => showDialog("Kamar MC", `Stamina ${state.mcName} pulih penuh! (Fitur save game otomatis akan ditambahkan di fase berikutnya.)`),
    },
    {
      x: 26.2 * T, y: 3.5 * T, r: 48,
      label: "Kamar Kosong",
      action: () => showDialog("Kamar Lain", "Kamar ini masih kosong lengkap dengan kamar mandi dalam. Siap ditempati kru pertama atau pasanganmu nanti!"),
    },
    {
      x: 43.4 * T, y: 5.0 * T, r: 52,
      label: "Hologram Galaksi",
      action: () => openGalaxyMap(),
    },
    {
      x: 11.4 * T, y: 4.5 * T, r: 48,
      label: "Pantry & Bar",
      action: () => showDialog("Pantry Apollo 01", "Aroma kopi sintetis dan sup hangat memenuhi bar ini. Tempat favorit untuk kumpul bersama kru nanti."),
    },
    {
      x: 34.6 * T, y: 15.2 * T, r: 48,
      label: "Meja Workshop",
      action: () => showDialog("Gudang & Workshop", "Meja perakitan dan peti penyimpanan siap dipakai untuk mengolah mineral hasil tambang planet (Fase 3)."),
    },
    {
      x: 20.8 * T, y: 15.0 * T, r: 44,
      label: "Cek Tanaman & Herbal",
      action: () => showDialog("Produksi Makanan", "Hidroponik tumbuh subur di bawah lampu grow-light. Cocok untuk obat herbal dan bahan masak Pantry."),
    },
    {
      x: 24.9 * T, y: 15.5 * T, r: 46,
      label: "Tangki Daging Sintetis",
      action: () => showDialog("Bioreaktor Pangan", "Produksi daging sintetis berjalan normal: 98% efisiensi. Suplai pangan kru aman."),
    },
    {
      x: 16.2 * T, y: 15.9 * T, r: 46,
      label: "Pemindai Kesehatan",
      action: () => showDialog("Medbay", `Hasil pindai ${state.mcName}: Detak jantung stabil, tidak ada cedera, kondisi prima!`),
    },
    {
      x: 5.0 * T, y: 10.0 * T, r: 64,
      label: "Inspeksi Warp Core",
      action: () => showDialog("Ruang Mesin", "Reaktor inti Apollo 01 berdenyut stabil di ujung ekor kapal. Pendorong plasma siap membawa kita ke sistem bintang baru."),
    },
    {
      x: 30.8 * T, y: 2.8 * T, r: 34,
      label: "Kamar Mandi MC",
      action: () => showDialog("Kamar Mandi", "Shower air hangat, wastafel, dan toilet bersih — lengkap di dalam kamar pribadi."),
    },
    {
      x: 20.8 * T, y: 2.8 * T, r: 34,
      label: "Kamar Mandi Tamu",
      action: () => showDialog("Kamar Mandi", "Kamar mandi dalam untuk penghuni kamar kedua."),
    },
  ];

  // Galaxy Map planets (Phase 2 preview)
  const PLANETS = [
    { name: "Apollo 01 (Posisi Sekarang)", x: 110, y: 170, r: 6, color: "#57d6ff", desc: "Orbit Stasiun Awal Star Zone", isHome: true },
    { name: "Aethel Prime", x: 255, y: 110, r: 15, color: "#4ade80", desc: "Planet hutan & kehidupan • Kaya herbal & air" },
    { name: "Kharos IV", x: 390, y: 220, r: 18, color: "#f59e0b", desc: "Planet gurun mineral • Tinggi besi & titanium" },
    { name: "Nereia", x: 475, y: 95, r: 14, color: "#60a5fa", desc: "Planet lautan kepulauan • Pemukiman pesisir" },
    { name: "Valkyra Frost", x: 575, y: 195, r: 16, color: "#c4b5fd", desc: "Planet es kristal • Energi warp langka" },
  ];

  // Controls
  const keys = new Set();
  window.addEventListener("keydown", (e) => {
    const k = e.key.toLowerCase();
    if (["arrowup", "arrowdown", "arrowleft", "arrowright", " "].includes(k)) e.preventDefault();
    keys.add(k);
    if (!state.started) return;
    if (k === "e" || k === " ") {
      if (state.activeDialog) closeDialog();
      else if (state.activeInteract) state.activeInteract.action();
    } else if (k === "m") {
      toggleMinimap();
    } else if (k === "escape") {
      minimapOverlay.classList.add("hidden");
      galaxyOverlay.classList.add("hidden");
      closeDialog();
    }
  });
  window.addEventListener("keyup", (e) => keys.delete(e.key.toLowerCase()));

  // Virtual Joystick
  const joyZone = document.getElementById("joystick-zone");
  const joyKnob = document.getElementById("joystick-knob");
  const joy = { active: false, id: null, dx: 0, dy: 0 };

  function updateJoy(clientX, clientY) {
    const rect = joyZone.getBoundingClientRect();
    const cx = rect.left + rect.width / 2;
    const cy = rect.top + rect.height / 2;
    const maxR = rect.width * 0.36;
    let dx = clientX - cx;
    let dy = clientY - cy;
    const dist = Math.hypot(dx, dy);
    if (dist > maxR) {
      dx = (dx / dist) * maxR;
      dy = (dy / dist) * maxR;
    }
    joyKnob.style.transform = `translate(${dx}px, ${dy}px)`;
    joy.dx = dist > 6 ? dx / maxR : 0;
    joy.dy = dist > 6 ? dy / maxR : 0;
  }
  function resetJoy() {
    joy.active = false;
    joy.id = null;
    joy.dx = 0;
    joy.dy = 0;
    joyKnob.style.transform = "translate(0px, 0px)";
  }
  joyZone.addEventListener("pointerdown", (e) => {
    e.preventDefault();
    joy.active = true;
    joy.id = e.pointerId;
    joyZone.setPointerCapture?.(e.pointerId);
    updateJoy(e.clientX, e.clientY);
  });
  joyZone.addEventListener("pointermove", (e) => {
    if (joy.active && e.pointerId === joy.id) updateJoy(e.clientX, e.clientY);
  });
  joyZone.addEventListener("pointerup", (e) => { if (e.pointerId === joy.id) resetJoy(); });
  joyZone.addEventListener("pointercancel", resetJoy);

  btnSprint.addEventListener("click", () => {
    state.sprintToggle = !state.sprintToggle;
    btnSprint.classList.toggle("active", state.sprintToggle);
  });

  btnInteract.addEventListener("click", () => {
    if (!state.started) return;
    if (state.activeDialog) closeDialog();
    else if (state.activeInteract) state.activeInteract.action();
  });

  dialogBox.addEventListener("click", closeDialog);
  document.getElementById("btn-minimap").addEventListener("click", toggleMinimap);
  document.getElementById("btn-close-minimap").addEventListener("click", () => minimapOverlay.classList.add("hidden"));
  document.getElementById("btn-close-galaxy").addEventListener("click", () => galaxyOverlay.classList.add("hidden"));

  document.getElementById("btn-set-autopilot").addEventListener("click", () => {
    const p = PLANETS[state.selectedPlanet];
    if (!p || p.isHome) return;
    state.waypoint = p.name;
    galaxyOverlay.classList.add("hidden");
    showDialog("Auto-Pilot Apollo 01", `Titik tujuan dipasang ke ${p.name}! (Mode terbang manual & auto-pilot luar angkasa akan dibuka di Fase 2.)`);
  });

  galaxyCanvas.addEventListener("click", (e) => {
    const rect = galaxyCanvas.getBoundingClientRect();
    const x = ((e.clientX - rect.left) / rect.width) * galaxyCanvas.width;
    const y = ((e.clientY - rect.top) / rect.height) * galaxyCanvas.height;
    let best = -1, bestD = 36;
    PLANETS.forEach((p, idx) => {
      const d = Math.hypot(p.x - x, p.y - y);
      if (d < bestD && !p.isHome) { bestD = d; best = idx; }
    });
    if (best !== -1) {
      state.selectedPlanet = best;
      drawGalaxyMap();
    }
  });

  btnStart.addEventListener("click", () => {
    const val = mcNameInput.value.trim();
    state.mcName = val || "Ryu";
    state.started = true;
    titleOverlay.classList.add("hidden");
    updateHud();
    showDialog(
      state.mcName,
      `...Tunggu. Ruangan ini... ini kan kokpit Apollo 01 dari game Star Zone?! Coba jalan keluar lorong untuk memeriksa seluruh isi kapal.`
    );
  });

  function updateHud() {
    hudName.textContent = state.mcName;
    hudOutfit.textContent = state.outfit === "eva" ? "EVA SUIT" : "KASUAL";
    hudOutfit.classList.toggle("eva", state.outfit === "eva");
  }

  function showDialog(speaker, text) {
    dialogSpeaker.textContent = speaker;
    dialogText.textContent = text;
    dialogBox.classList.remove("hidden");
    state.activeDialog = text;
  }

  function closeDialog() {
    dialogBox.classList.add("hidden");
    state.activeDialog = null;
  }

  function toggleMinimap() {
    const show = minimapOverlay.classList.contains("hidden");
    minimapOverlay.classList.toggle("hidden", !show);
    if (show) drawMinimap();
  }

  function openGalaxyMap() {
    galaxyOverlay.classList.remove("hidden");
    drawGalaxyMap();
  }

  // Resize & crisp pixel scaling
  function resize() {
    const dpr = Math.min(window.devicePixelRatio || 1, 2);
    canvas.width = Math.floor(window.innerWidth * dpr);
    canvas.height = Math.floor(window.innerHeight * dpr);
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    ctx.imageSmoothingEnabled = false;
    const vw = window.innerWidth;
    const vh = window.innerHeight;
    // Choose a cozy HD-2D zoom tailored to Android landscape & desktop
    state.camera.zoom = vw < 900 ? Math.max(1.2, vh / 310) : Math.max(1.5, Math.min(2.1, vh / 370));
  }
  window.addEventListener("resize", resize);
  resize();

  // Collision checks
  function isSolidTile(tx, ty) {
    if (tx < 0 || ty < 0 || tx >= COLS || ty >= ROWS) return true;
    const t = map[ty][tx];
    return t === VOID || t === WALL || t === GLASS;
  }

  function collides(nx, ny) {
    const x1 = nx - player.halfW;
    const y1 = ny - player.halfH;
    const x2 = nx + player.halfW;
    const y2 = ny + player.halfH;

    const tx1 = Math.floor(x1 / T);
    const ty1 = Math.floor(y1 / T);
    const tx2 = Math.floor(x2 / T);
    const ty2 = Math.floor(y2 / T);
    for (let ty = ty1; ty <= ty2; ty++) {
      for (let tx = tx1; tx <= tx2; tx++) {
        if (isSolidTile(tx, ty)) return true;
      }
    }
    for (const p of PROPS) {
      if (!p.solid) continue;
      const px1 = p.x * T + 2;
      const py1 = p.y * T + 4;
      const px2 = (p.x + p.w) * T - 2;
      const py2 = (p.y + p.h) * T - 2;
      if (x2 > px1 && x1 < px2 && y2 > py1 && y1 < py2) return true;
    }
    return false;
  }

  function currentRoomName() {
    const tx = player.x / T;
    const ty = player.y / T;
    for (const r of ROOMS) {
      if (tx >= r.x1 && tx <= r.x2 + 1 && ty >= r.y1 && ty <= r.y2 + 1) {
        if (r.id === "bed_mc" && tx <= 32 && ty <= 4) return "Kamar Mandi MC";
        if (r.id === "bed_guest" && tx <= 22 && ty <= 4) return "Kamar Mandi Tamu";
        return r.name;
      }
    }
    return "Apollo 01";
  }

  // Update loop
  let last = performance.now();
  function loop(now) {
    const dt = Math.min(0.05, (now - last) / 1000);
    last = now;
    update(dt);
    render();
    requestAnimationFrame(loop);
  }

  function update(dt) {
    state.time += dt;
    if (state.outfitFlash > 0) state.outfitFlash = Math.max(0, state.outfitFlash - dt * 2.5);

    // Move drifting dust motes
    for (const m of motes) {
      m.x += m.vx * dt;
      m.y += m.vy * dt;
      if (m.y < 2 * T) { m.y = 17.5 * T; m.x = (2 + Math.random() * 51) * T; }
    }

    // Player movement
    let ix = joy.dx;
    let iy = joy.dy;
    if (keys.has("w") || keys.has("arrowup")) iy -= 1;
    if (keys.has("s") || keys.has("arrowdown")) iy += 1;
    if (keys.has("a") || keys.has("arrowleft")) ix -= 1;
    if (keys.has("d") || keys.has("arrowright")) ix += 1;

    const modalOpen = !minimapOverlay.classList.contains("hidden") || !galaxyOverlay.classList.contains("hidden");
    if (!state.started || modalOpen) {
      ix = 0; iy = 0;
    }

    const len = Math.hypot(ix, iy);
    if (len > 1) { ix /= len; iy /= len; }

    const sprinting = state.sprintToggle || keys.has("shift");
    const speed = sprinting ? 175 : 112;
    player.moving = len > 0.08;

    if (player.moving) {
      const vx = ix * speed * dt;
      const vy = iy * speed * dt;
      if (!collides(player.x + vx, player.y)) player.x += vx;
      if (!collides(player.x, player.y + vy)) player.y += vy;
      if (Math.abs(ix) > Math.abs(iy)) player.dir = ix > 0 ? 3 : 1;
      else player.dir = iy > 0 ? 2 : 0;
      player.animTime += dt * (sprinting ? 13 : 9);
    } else {
      player.animTime += dt * 2.2;
    }

    // Automatic sliding doors animate open when player approaches
    for (const dg of doorGroups) {
      let near = false;
      for (const [dx, dy] of dg.tiles) {
        const cx = (dx + 0.5) * T;
        const cy = (dy + 0.5) * T;
        if (Math.hypot(player.x - cx, player.y - cy) < 58) near = true;
      }
      dg.open += ((near ? 1 : 0) - dg.open) * Math.min(1, dt * 10);
    }

    // Detect nearest interactable
    let best = null, bestD = Infinity;
    for (const it of INTERACTABLES) {
      const d = Math.hypot(player.x - it.x, player.y - it.y);
      if (d < it.r && d < bestD) { best = it; bestD = d; }
    }
    state.activeInteract = best;
    if (best && state.started && !modalOpen) {
      btnInteract.classList.add("ready");
      interactLabel.textContent = best.label;
      interactLabel.classList.remove("hidden");
    } else {
      btnInteract.classList.remove("ready");
      interactLabel.classList.add("hidden");
    }

    // HUD room
    hudRoom.textContent = currentRoomName();

    // Smooth camera follow
    const vw = window.innerWidth;
    const vh = window.innerHeight;
    const z = state.camera.zoom;
    const targetX = player.x - vw / (2 * z);
    const targetY = player.y - vh / (2 * z);
    state.camera.x += (targetX - state.camera.x) * Math.min(1, dt * 7);
    state.camera.y += (targetY - state.camera.y) * Math.min(1, dt * 7);

    if (!minimapOverlay.classList.contains("hidden")) drawMinimap();
  }

  // Rendering helpers
  function render() {
    const vw = window.innerWidth;
    const vh = window.innerHeight;
    ctx.imageSmoothingEnabled = false;

    // 1. Deep space backdrop + nebula
    const bgGrad = ctx.createLinearGradient(0, 0, vw, vh);
    bgGrad.addColorStop(0, "#050914");
    bgGrad.addColorStop(0.55, "#091326");
    bgGrad.addColorStop(1, "#0d1630");
    ctx.fillStyle = bgGrad;
    ctx.fillRect(0, 0, vw, vh);

    // Nebula soft clouds
    const n1 = ctx.createRadialGradient(vw * 0.82, vh * 0.35, 10, vw * 0.82, vh * 0.35, vw * 0.38);
    n1.addColorStop(0, "rgba(76, 150, 255, 0.16)");
    n1.addColorStop(1, "rgba(76, 150, 255, 0)");
    ctx.fillStyle = n1;
    ctx.fillRect(0, 0, vw, vh);

    const n2 = ctx.createRadialGradient(vw * 0.22, vh * 0.72, 10, vw * 0.22, vh * 0.72, vw * 0.3);
    n2.addColorStop(0, "rgba(242, 158, 75, 0.12)");
    n2.addColorStop(1, "rgba(242, 158, 75, 0)");
    ctx.fillStyle = n2;
    ctx.fillRect(0, 0, vw, vh);

    // Stars
    for (const s of stars) {
      const sx = ((s.x - state.time * s.spd) % 1 + 1) % 1 * vw;
      const sy = s.y * vh;
      const tw = 0.55 + 0.45 * Math.sin(state.time * 2.2 + s.p);
      ctx.globalAlpha = tw;
      ctx.fillStyle = s.c;
      ctx.fillRect(Math.floor(sx), Math.floor(sy), s.s, s.s);
    }
    ctx.globalAlpha = 1;

    ctx.save();
    ctx.scale(state.camera.zoom, state.camera.zoom);
    ctx.translate(-Math.round(state.camera.x), -Math.round(state.camera.y));

    // 2. Engine thruster flames on outer left tail!
    drawThrusters();

    // 3. Tilemap floors & walls
    drawMap();

    // 4. Sliding doors
    drawDoors();

    // 5. Room labels etched softly on floor
    drawFloorBadges();

    // 6. Y-sorted props + player
    const drawList = PROPS.map((p) => ({
      sortY: (p.y + p.h) * T,
      draw: () => drawProp(p),
    }));
    drawList.push({
      sortY: player.y + 4,
      draw: () => drawPlayer(),
    });
    drawList.sort((a, b) => a.sortY - b.sortY);
    for (const item of drawList) item.draw();

    // 7. Ambient HD-2D light pools (additive glow)
    drawLights();

    // 8. Floating dust motes
    for (const m of motes) {
      ctx.fillStyle = `rgba(255, 240, 200, ${m.a * 0.45})`;
      ctx.fillRect(m.x, m.y, 1.5, 1.5);
    }

    // 9. Interact indicator above player target
    if (state.activeInteract && state.started) {
      const bob = Math.sin(state.time * 5) * 2.5;
      const ix = state.activeInteract.x;
      const iy = state.activeInteract.y - 26 + bob;
      ctx.fillStyle = "#f2b84b";
      ctx.beginPath();
      ctx.moveTo(ix, iy + 6);
      ctx.lineTo(ix - 5, iy);
      ctx.lineTo(ix + 5, iy);
      ctx.closePath();
      ctx.fill();
    }

    ctx.restore();

    // 10. Subtle HD-2D cinematic vignette
    const vig = ctx.createRadialGradient(vw / 2, vh / 2, Math.min(vw, vh) * 0.34, vw / 2, vh / 2, Math.max(vw, vh) * 0.72);
    vig.addColorStop(0, "rgba(0,0,0,0)");
    vig.addColorStop(1, "rgba(3,6,14,0.46)");
    ctx.fillStyle = vig;
    ctx.fillRect(0, 0, vw, vh);
  }

  function drawThrusters() {
    const pulse = 0.85 + 0.15 * Math.sin(state.time * 18);
    [4.5, 10, 15.5].forEach((ty, idx) => {
      const big = idx === 1;
      const ny = ty * T;
      const nh = big ? 3.2 * T : 1.7 * T;
      // Nozzle housing
      ctx.fillStyle = "#2b3342";
      ctx.fillRect(0, ny - nh / 2, T * 1.1, nh);
      ctx.fillStyle = "#d4a24c";
      ctx.fillRect(T * 0.25, ny - nh / 2 + 2, 4, nh - 4);
      // Plasma exhaust flame
      const fl = (big ? 92 : 52) * pulse;
      const g = ctx.createLinearGradient(0, ny, -fl, ny);
      g.addColorStop(0, "rgba(255, 240, 190, 0.95)");
      g.addColorStop(0.28, "rgba(87, 214, 255, 0.85)");
      g.addColorStop(1, "rgba(40, 120, 255, 0)");
      ctx.fillStyle = g;
      ctx.beginPath();
      ctx.moveTo(0, ny - nh * 0.36);
      ctx.lineTo(-fl, ny);
      ctx.lineTo(0, ny + nh * 0.36);
      ctx.closePath();
      ctx.fill();
    });
  }

  function drawMap() {
    for (let y = 0; y < ROWS; y++) {
      for (let x = 0; x < COLS; x++) {
        const t = map[y][x];
        if (t === VOID) continue;
        const px = x * T;
        const py = y * T;

        if (t === WALL) {
          // NASA Apollo cream-white armored hull + horizontal orange/navy racing stripe
          ctx.fillStyle = "#bcc6d4";
          ctx.fillRect(px, py, T, T);
          ctx.fillStyle = "#dfe5ee";
          ctx.fillRect(px, py + 2, T, 11);
          ctx.fillStyle = "#8a97aa";
          ctx.fillRect(px, py + T - 5, T, 5);
          // Horizontal NASA racing stripes (orange + navy)
          ctx.fillStyle = "#e07a24";
          ctx.fillRect(px, py + 14, T, 3);
          ctx.fillStyle = "#2b4263";
          ctx.fillRect(px, py + 17, T, 3);
          continue;
        }

        if (t === GLASS) {
          ctx.fillStyle = "#5c6a7d";
          ctx.fillRect(px, py, T * 0.72, T);
          ctx.fillStyle = "rgba(15, 28, 48, 0.85)";
          ctx.fillRect(px + 3, py + 3, T * 0.52, T - 6);
          ctx.fillStyle = "rgba(165, 232, 255, 0.45)";
          ctx.fillRect(px + 5, py + 5, 3, T - 10);
          continue;
        }

        if (t === DOOR) {
          ctx.fillStyle = "#c8d0db";
          ctx.fillRect(px, py, T, T);
          continue;
        }

        // Draw real sliced 32x32 floor texture when loaded
        const floorImg = FLOOR_SPRITES[t];
        if (floorImg && floorImg.complete && floorImg.naturalWidth > 0) {
          ctx.drawImage(floorImg, px, py, T, T);
          if (t === FLOOR_CORR) {
            if (y === 9) { ctx.fillStyle = "rgba(224, 122, 36, 0.72)"; ctx.fillRect(px, py + 1, T, 2); }
            if (y === 11) { ctx.fillStyle = "rgba(43, 66, 99, 0.72)"; ctx.fillRect(px, py + T - 3, T, 2); }
          }
          continue;
        }

        // Floors per room (Apollo-Era NASA palette from reference)
        switch (t) {
          case FLOOR_CORR:
            ctx.fillStyle = (x + y) % 2 === 0 ? "#d7dde6" : "#ced5df";
            ctx.fillRect(px, py, T, T);
            ctx.strokeStyle = "rgba(45, 58, 78, 0.16)";
            ctx.strokeRect(px + 0.5, py + 0.5, T - 1, T - 1);
            if (y === 9) { ctx.fillStyle = "rgba(224, 122, 36, 0.75)"; ctx.fillRect(px, py + 1, T, 2); }
            if (y === 11) { ctx.fillStyle = "rgba(43, 66, 99, 0.75)"; ctx.fillRect(px, py + T - 3, T, 2); }
            break;
          case FLOOR_ENGINE:
            ctx.fillStyle = (x + y) % 2 === 0 ? "#4e5868" : "#444d5c";
            ctx.fillRect(px, py, T, T);
            ctx.fillStyle = "rgba(20, 26, 36, 0.4)";
            for (let gx = 4; gx < T; gx += 6) ctx.fillRect(px + gx, py + 2, 2, T - 4);
            break;
          case FLOOR_PANTRY:
            ctx.fillStyle = (x + y) % 2 === 0 ? "#d4dae2" : "#b8c1ce";
            ctx.fillRect(px, py, T, T);
            break;
          case FLOOR_BED_MC:
            ctx.fillStyle = (x + y) % 2 === 0 ? "#c8d0dc" : "#bcc6d4";
            ctx.fillRect(px, py, T, T);
            break;
          case FLOOR_BED_GUEST:
            ctx.fillStyle = (x + y) % 2 === 0 ? "#ccd3de" : "#c0c8d5";
            ctx.fillRect(px, py, T, T);
            break;
          case FLOOR_BATH:
            ctx.fillStyle = (x + y) % 2 === 0 ? "#7da1b2" : "#6c91a3";
            ctx.fillRect(px, py, T, T);
            break;
          case FLOOR_MEETING:
            ctx.fillStyle = (x + y) % 2 === 0 ? "#384d69" : "#324660";
            ctx.fillRect(px, py, T, T);
            break;
          case FLOOR_COCKPIT:
            ctx.fillStyle = (x + y) % 2 === 0 ? "#dde2ea" : "#d3d9e3";
            ctx.fillRect(px, py, T, T);
            ctx.strokeStyle = "rgba(45, 58, 78, 0.14)";
            ctx.strokeRect(px + 0.5, py + 0.5, T - 1, T - 1);
            break;
          case FLOOR_MED:
            ctx.fillStyle = (x + y) % 2 === 0 ? "#d9eaec" : "#cbe0e2";
            ctx.fillRect(px, py, T, T);
            break;
          case FLOOR_FOOD:
            ctx.fillStyle = (x + y) % 2 === 0 ? "#335444" : "#2c4a3b";
            ctx.fillRect(px, py, T, T);
            break;
          case FLOOR_WORK:
            ctx.fillStyle = (x + y) % 2 === 0 ? "#737b87" : "#666e7a";
            ctx.fillRect(px, py, T, T);
            break;
          case FLOOR_DEPLOY:
            ctx.fillStyle = (x + y) % 2 === 0 ? "#4c5666" : "#424c5c";
            ctx.fillRect(px, py, T, T);
            break;
          case FLOOR_HAZARD:
            ctx.fillStyle = "#2b2e34";
            ctx.fillRect(px, py, T, T);
            ctx.fillStyle = "#eab308";
            for (let i = -T; i < T * 2; i += 12) {
              ctx.beginPath();
              ctx.moveTo(px + i, py + T);
              ctx.lineTo(px + i + 6, py + T);
              ctx.lineTo(px + i + 16, py);
              ctx.lineTo(px + i + 10, py);
              ctx.closePath();
              ctx.fill();
            }
            ctx.save();
            ctx.globalAlpha = 0.65;
            ctx.fillStyle = "#22272f";
            ctx.fillRect(px + 3, py + 3, T - 6, T - 6);
            ctx.restore();
            break;
        }
      }
    }

    // Cozy carpets inside bedrooms & meeting room
    ctx.fillStyle = "rgba(212, 162, 76, 0.25)";
    ctx.fillRect(33.2 * T, 4.7 * T, 3.6 * T, 2.3 * T);
    ctx.strokeStyle = "rgba(242, 184, 75, 0.55)";
    ctx.lineWidth = 1.5;
    ctx.strokeRect(33.2 * T, 4.7 * T, 3.6 * T, 2.3 * T);

    ctx.fillStyle = "rgba(130, 155, 200, 0.2)";
    ctx.fillRect(23.2 * T, 4.8 * T, 3.4 * T, 2.2 * T);

    // Big Airlock Blast Door visual on south wall of Deploy room
    ctx.fillStyle = "#64748b";
    ctx.fillRect(42 * T, 18 * T, 3 * T, 10);
    ctx.fillStyle = "#eab308";
    ctx.fillRect(42 * T + 4, 18 * T + 2, 3 * T - 8, 3);
  }

  function drawDoors() {
    for (const dg of doorGroups) {
      for (const [x, y] of dg.tiles) {
        const px = x * T;
        const py = y * T;
        const slide = dg.open * (T * 0.48);
        ctx.fillStyle = "#4b596e";
        if (dg.vert) {
          ctx.fillRect(px + 11, py, 10, Math.max(0, T / 2 - slide));
          ctx.fillRect(px + 11, py + T / 2 + slide, 10, Math.max(0, T / 2 - slide));
          ctx.fillStyle = dg.open > 0.3 ? "#4ade80" : "#57d6ff";
          ctx.fillRect(px + 15, py + 2, 2, 4);
        } else {
          ctx.fillRect(px, py + 11, Math.max(0, T / 2 - slide), 10);
          ctx.fillRect(px + T / 2 + slide, py + 11, Math.max(0, T / 2 - slide), 10);
          ctx.fillStyle = dg.open > 0.3 ? "#4ade80" : "#57d6ff";
          ctx.fillRect(px + T / 2 - 2, py + 14, 4, 2);
        }
      }
    }
  }

  function drawFloorBadges() {
    ctx.save();
    ctx.font = "bold 9px system-ui, sans-serif";
    ctx.textAlign = "center";
    const labels = [
      ["RUANG MESIN", 5 * T, 13.7 * T, true],
      ["PANTRY", 13.5 * T, 7.2 * T, false],
      ["KAMAR LAIN", 24.5 * T, 7.2 * T, false],
      ["KAMAR MC", 33.8 * T, 7.2 * T, false],
      ["MEETING", 43.4 * T, 7.2 * T, true],
      ["MEDBAY", 13.5 * T, 13.8 * T, false],
      ["PRODUKSI MAKAN", 23.5 * T, 13.8 * T, true],
      ["WORKSHOP", 33.4 * T, 13.8 * T, true],
      ["DEPLOY", 43.4 * T, 13.8 * T, true],
      ["KOKPIT", 50.8 * T, 14.8 * T, false],
    ];
    for (const [text, x, y, dark] of labels) {
      ctx.fillStyle = dark ? "rgba(255,255,255,0.48)" : "rgba(18,28,45,0.48)";
      ctx.fillText(text, x, y);
    }
    ctx.restore();
  }

  function drawProp(p) {
    const x = p.x * T, y = p.y * T, w = p.w * T, h = p.h * T;
    // Contact shadow
    ctx.fillStyle = "rgba(0,0,0,0.28)";
    ctx.fillRect(x + 2, y + h - 4, w - 2, 7);

    // Use sliced pixel-art sprite when available
    const spr = PROP_SPRITES[p.kind];
    if (spr && spr.complete && spr.naturalWidth > 0) {
      const scale = Math.min(w / spr.naturalWidth, h / spr.naturalHeight);
      const dw = Math.round(spr.naturalWidth * scale);
      const dh = Math.round(spr.naturalHeight * scale);
      const dx = Math.round(x + (w - dw) / 2);
      const dy = Math.round(y + h - dh);
      ctx.drawImage(spr, dx, dy, dw, dh);
      return;
    }

    switch (p.kind) {
      case "reactor": {
        const pulse = 0.7 + 0.3 * Math.sin(state.time * 4);
        ctx.fillStyle = "#3b4252";
        ctx.fillRect(x, y, w, h);
        ctx.fillStyle = "#c9963e";
        ctx.fillRect(x + 4, y + 4, w - 8, 6);
        ctx.fillRect(x + 4, y + h - 10, w - 8, 6);
        const cx = x + w / 2, cy = y + h / 2;
        const g = ctx.createRadialGradient(cx, cy, 4, cx, cy, w * 0.42);
        g.addColorStop(0, `rgba(220,250,255,${pulse})`);
        g.addColorStop(0.5, `rgba(87,214,255,${0.85 * pulse})`);
        g.addColorStop(1, "rgba(249,115,22,0.2)");
        ctx.fillStyle = g;
        ctx.beginPath();
        ctx.arc(cx, cy, w * 0.34, 0, Math.PI * 2);
        ctx.fill();
        break;
      }
      case "fuel_tank":
        ctx.fillStyle = "#4b5563";
        ctx.fillRect(x, y, w, h);
        ctx.fillStyle = "#d97706";
        ctx.fillRect(x + 6, y + 8, w - 12, h - 16);
        ctx.fillStyle = "#fde68a";
        ctx.fillRect(x + 10, y + 12, 4, h - 24);
        break;
      case "console":
      case "cockpit_console":
        ctx.fillStyle = "#2b394f";
        ctx.fillRect(x, y, w, h);
        ctx.fillStyle = "#57d6ff";
        for (let py = y + 8; py < y + h - 8; py += 18) {
          ctx.fillRect(x + 6, py, w - 12, 10);
        }
        ctx.fillStyle = "#f2b84b";
        ctx.fillRect(x + 6, y + h / 2 - 4, w - 12, 8);
        break;
      case "captain_chair":
        ctx.fillStyle = "#7c2d12";
        ctx.fillRect(x + 6, y + 8, w - 12, h - 12);
        ctx.fillStyle = "#f2b84b";
        ctx.fillRect(x + 4, y + 6, 4, h - 10);
        ctx.fillRect(x + w - 8, y + 6, 4, h - 10);
        break;
      case "kitchen_counter":
        ctx.fillStyle = "#a8a29e";
        ctx.fillRect(x, y, w, h);
        ctx.fillStyle = "#44403c";
        ctx.fillRect(x + 10, y + 6, 26, 16);
        ctx.fillStyle = "#38bdf8";
        ctx.fillRect(x + 60, y + 6, 28, 16);
        ctx.fillStyle = "#d97706";
        ctx.fillRect(x + 120, y + 6, 18, 16);
        break;
      case "fridge":
        ctx.fillStyle = "#cbd5e1";
        ctx.fillRect(x, y, w, h);
        ctx.fillStyle = "#38bdf8";
        ctx.fillRect(x + w - 10, y + 8, 4, h - 16);
        break;
      case "bar_counter":
        ctx.fillStyle = "#451a03";
        ctx.fillRect(x, y, w, h);
        ctx.fillStyle = "#b45309";
        ctx.fillRect(x + 2, y + 2, w - 4, 10);
        // Stools
        for (let sx = x + 16; sx < x + w - 8; sx += 26) {
          ctx.fillStyle = "#d4a24c";
          ctx.beginPath();
          ctx.arc(sx, y + h + 9, 6, 0, Math.PI * 2);
          ctx.fill();
        }
        break;
      case "dining_table":
        ctx.fillStyle = "#78350f";
        ctx.fillRect(x, y, w, h);
        ctx.fillStyle = "#d4a24c";
        ctx.fillRect(x + 6, y + 6, w - 12, h - 12);
        ctx.fillStyle = "#92400e";
        ctx.fillRect(x + 8, y + 8, w - 16, h - 16);
        break;
      case "bed_mc":
      case "bed_empty":
        ctx.fillStyle = "#78350f";
        ctx.fillRect(x, y, w, h);
        ctx.fillStyle = p.kind === "bed_mc" ? "#2563eb" : "#64748b";
        ctx.fillRect(x + 3, y + 18, w - 6, h - 22);
        ctx.fillStyle = "#f8fafc";
        ctx.fillRect(x + 6, y + 5, w - 12, 16);
        if (p.kind === "bed_mc") {
          ctx.fillStyle = "#f2b84b";
          ctx.fillRect(x + 3, y + 18, w - 6, 5);
        }
        break;
      case "desk":
        ctx.fillStyle = "#644026";
        ctx.fillRect(x, y, w, h);
        ctx.fillStyle = "#57d6ff";
        ctx.fillRect(x + 10, y + 5, 22, 10);
        break;
      case "wardrobe":
        ctx.fillStyle = "#5c3d28";
        ctx.fillRect(x, y, w, h);
        ctx.strokeStyle = "#d4a24c";
        ctx.strokeRect(x + 3, y + 3, w - 6, h - 6);
        break;
      case "shower":
        ctx.fillStyle = "#e0f2fe";
        ctx.fillRect(x, y, w, h);
        ctx.fillStyle = "#38bdf8";
        ctx.beginPath();
        ctx.arc(x + w / 2, y + h / 2, 5, 0, Math.PI * 2);
        ctx.fill();
        break;
      case "sink":
        ctx.fillStyle = "#f8fafc";
        ctx.fillRect(x, y, w, h);
        ctx.fillStyle = "#7dd3fc";
        ctx.fillRect(x + 5, y + 6, w - 10, h - 10);
        break;
      case "toilet":
        ctx.fillStyle = "#f1f5f9";
        ctx.fillRect(x + 2, y + 2, w - 4, h - 4);
        ctx.fillStyle = "#cbd5e1";
        ctx.fillRect(x + 4, y + 10, w - 8, h - 14);
        break;
      case "holo_table":
        ctx.fillStyle = "#334155";
        ctx.fillRect(x, y, w, h);
        ctx.fillStyle = "#0f172a";
        ctx.fillRect(x + 8, y + 8, w - 16, h - 16);
        // Animated galaxy hologram in center
        ctx.save();
        ctx.translate(x + w / 2, y + h / 2);
        ctx.rotate(state.time * 0.6);
        ctx.strokeStyle = "rgba(87,214,255,0.75)";
        ctx.lineWidth = 1.5;
        ctx.beginPath();
        ctx.ellipse(0, 0, 28, 12, 0, 0, Math.PI * 2);
        ctx.stroke();
        ctx.fillStyle = "#f2b84b";
        ctx.beginPath();
        ctx.arc(0, 0, 5, 0, Math.PI * 2);
        ctx.fill();
        ctx.fillStyle = "#4ade80";
        ctx.beginPath();
        ctx.arc(20, 4, 3, 0, Math.PI * 2);
        ctx.fill();
        ctx.restore();
        break;
      case "wall_screen":
        ctx.fillStyle = "#0f172a";
        ctx.fillRect(x, y, w, h);
        ctx.fillStyle = "#38bdf8";
        ctx.fillRect(x + 6, y + 4, w - 12, h - 8);
        break;
      case "med_bed":
        ctx.fillStyle = "#94a3b8";
        ctx.fillRect(x, y, w, h);
        ctx.fillStyle = "#f0fdfa";
        ctx.fillRect(x + 4, y + 4, w - 8, h - 8);
        ctx.fillStyle = "#14b8a6";
        ctx.fillRect(x + 4, y + h - 22, w - 8, 18);
        break;
      case "med_pod":
        ctx.fillStyle = "#64748b";
        ctx.fillRect(x, y, w, h);
        ctx.fillStyle = "rgba(45, 212, 191, 0.6)";
        ctx.fillRect(x + 8, y + 8, w - 16, h - 16);
        break;
      case "med_cabinet":
        ctx.fillStyle = "#f8fafc";
        ctx.fillRect(x, y, w, h);
        ctx.fillStyle = "#ef4444";
        ctx.fillRect(x + w / 2 - 2, y + 5, 4, 12);
        ctx.fillRect(x + w / 2 - 6, y + 9, 12, 4);
        break;
      case "hydro_bed":
        ctx.fillStyle = "#44403c";
        ctx.fillRect(x, y, w, h);
        for (let px = x + 6; px < x + w - 8; px += 16) {
          ctx.fillStyle = "#22c55e";
          ctx.beginPath();
          ctx.arc(px + 4, y + h / 2, 7, 0, Math.PI * 2);
          ctx.fill();
          ctx.fillStyle = "#86efac";
          ctx.beginPath();
          ctx.arc(px + 3, y + h / 2 - 2, 3, 0, Math.PI * 2);
          ctx.fill();
        }
        break;
      case "bioreactor": {
        ctx.fillStyle = "#334155";
        ctx.fillRect(x, y, w, h);
        ctx.fillStyle = "rgba(244, 114, 182, 0.45)";
        ctx.fillRect(x + 5, y + 8, w - 10, h - 16);
        // Synthetic meat core + rising bubbles
        ctx.fillStyle = "#be123c";
        ctx.beginPath();
        ctx.ellipse(x + w / 2, y + h / 2, 10, 16, 0, 0, Math.PI * 2);
        ctx.fill();
        const by = y + h - 12 - ((state.time * 18) % (h - 24));
        ctx.fillStyle = "rgba(255,255,255,0.65)";
        ctx.beginPath();
        ctx.arc(x + w / 2 - 4, by, 2.5, 0, Math.PI * 2);
        ctx.fill();
        break;
      }
      case "crate":
        ctx.fillStyle = "#92400e";
        ctx.fillRect(x, y, w, h);
        ctx.strokeStyle = "#d4a24c";
        ctx.lineWidth = 2;
        ctx.strokeRect(x + 3, y + 3, w - 6, h - 6);
        break;
      case "workbench":
        ctx.fillStyle = "#57534e";
        ctx.fillRect(x, y, w, h);
        ctx.fillStyle = "#a16207";
        ctx.fillRect(x + 4, y + 4, w - 8, h - 8);
        ctx.fillStyle = "#38bdf8";
        ctx.fillRect(x + 12, y + 10, 18, 12);
        break;
      case "shelf":
        ctx.fillStyle = "#3f3f46";
        ctx.fillRect(x, y, w, h);
        ctx.fillStyle = "#f2b84b";
        ctx.fillRect(x + 6, y + 10, w - 12, 8);
        ctx.fillRect(x + 6, y + 34, w - 12, 8);
        ctx.fillRect(x + 6, y + 58, w - 12, 8);
        break;
      case "eva_locker":
        ctx.fillStyle = "#475569";
        ctx.fillRect(x, y, w, h);
        ctx.fillStyle = "#f8fafc";
        ctx.fillRect(x + 5, y + 8, w - 10, 26);
        ctx.fillStyle = "#f59e0b";
        ctx.fillRect(x + 5, y + 38, w - 10, 8);
        ctx.fillStyle = "#57d6ff";
        ctx.fillRect(x + 10, y + 14, w - 20, 10);
        break;
      case "bench":
        ctx.fillStyle = "#64748b";
        ctx.fillRect(x, y, w, h);
        ctx.fillStyle = "#d4a24c";
        ctx.fillRect(x + 8, y + 6, w - 16, h - 12);
        break;
    }
  }

  function drawPlayer() {
    const img = sprites[state.outfit];
    // Soft grounded shadow
    ctx.fillStyle = "rgba(0, 0, 0, 0.36)";
    ctx.beginPath();
    ctx.ellipse(player.x, player.y + 3, 12, 5, 0, 0, Math.PI * 2);
    ctx.fill();

    // Outfit swap flash aura
    if (state.outfitFlash > 0) {
      ctx.fillStyle = `rgba(87, 214, 255, ${state.outfitFlash * 0.6})`;
      ctx.beginPath();
      ctx.arc(player.x, player.y - 14, 24 * (1.2 - state.outfitFlash * 0.3), 0, Math.PI * 2);
      ctx.fill();
    }

    if (img.complete && img.naturalWidth > 0) {
      const F = 64;
      const row = player.moving ? player.dir : 4 + player.dir;
      const col = player.moving ? Math.floor(player.animTime) % 9 : Math.floor(player.animTime) % 2;
      const drawSize = 56;
      ctx.drawImage(
        img,
        col * F, row * F, F, F,
        Math.round(player.x - drawSize / 2),
        Math.round(player.y - drawSize + 10),
        drawSize, drawSize
      );
    }
  }

  function drawLights() {
    ctx.save();
    ctx.globalCompositeOperation = "lighter";
    const pulse = 0.92 + 0.08 * Math.sin(state.time * 3);
    const lights = [
      // Engine warm plasma
      [5 * T, 10 * T, 130 * pulse, "rgba(87,214,255,0.22)"],
      [5 * T, 10 * T, 85 * pulse, "rgba(249,115,22,0.16)"],
      // Pantry cozy warm amber
      [13 * T, 4.8 * T, 120, "rgba(255,195,105,0.18)"],
      // Bedrooms warm lamps
      [25 * T, 4.5 * T, 95, "rgba(255,205,140,0.12)"],
      [35 * T, 4.5 * T, 105, "rgba(255,200,120,0.16)"],
      // Meeting hologram cyan
      [43.4 * T, 4.8 * T, 105 * pulse, "rgba(87,214,255,0.2)"],
      // Medbay crisp mint
      [13.5 * T, 15.5 * T, 110, "rgba(94,234,212,0.14)"],
      // Food production grow-lights
      [21 * T, 15.5 * T, 95, "rgba(74,222,128,0.18)"],
      [25 * T, 15.5 * T, 85, "rgba(244,114,182,0.16)"],
      // Workshop amber lamp
      [34 * T, 15.5 * T, 95, "rgba(251,191,36,0.14)"],
      // Deploy beacon
      [43.5 * T, 16.5 * T, 95, "rgba(234,179,8,0.15)"],
      // Cockpit HUD glow
      [52.5 * T, 10 * T, 135, "rgba(87,214,255,0.22)"],
    ];
    for (const [lx, ly, r, col] of lights) {
      const g = ctx.createRadialGradient(lx, ly, 4, lx, ly, r);
      g.addColorStop(0, col);
      g.addColorStop(1, "rgba(0,0,0,0)");
      ctx.fillStyle = g;
      ctx.fillRect(lx - r, ly - r, r * 2, r * 2);
    }
    ctx.restore();
  }

  function drawMinimap() {
    const mctx = minimapCanvas.getContext("2d");
    const mw = minimapCanvas.width, mh = minimapCanvas.height;
    const sx = mw / COLS, sy = mh / ROWS;
    mctx.fillStyle = "#060b16";
    mctx.fillRect(0, 0, mw, mh);

    for (const r of ROOMS) {
      mctx.fillStyle = r.color;
      mctx.fillRect(r.x1 * sx, r.y1 * sy, (r.x2 - r.x1 + 1) * sx, (r.y2 - r.y1 + 1) * sy);
      mctx.strokeStyle = "rgba(242,184,75,0.4)";
      mctx.strokeRect(r.x1 * sx, r.y1 * sy, (r.x2 - r.x1 + 1) * sx, (r.y2 - r.y1 + 1) * sy);
    }
    // En-suite bathroom indicators
    mctx.fillStyle = "#7dd3fc";
    mctx.fillRect(19 * sx, 2 * sy, 3 * sx, 2 * sy);
    mctx.fillRect(29 * sx, 2 * sy, 3 * sx, 2 * sy);

    // Labels
    mctx.fillStyle = "#fff";
    mctx.font = "bold 9px system-ui, sans-serif";
    mctx.textAlign = "center";
    for (const r of ROOMS) {
      const label = r.name.replace(" (Dapur & Bar)", "").replace(" (Airlock)", "").replace(" (Kosong)", "");
      mctx.fillText(label, ((r.x1 + r.x2 + 1) / 2) * sx, ((r.y1 + r.y2 + 1) / 2) * sy + 3);
    }

    // Player live marker
    const px = (player.x / T) * sx;
    const py = (player.y / T) * sy;
    mctx.fillStyle = "#f2b84b";
    mctx.beginPath();
    mctx.arc(px, py, 5.5, 0, Math.PI * 2);
    mctx.fill();
    mctx.strokeStyle = "#fff";
    mctx.lineWidth = 1.5;
    mctx.stroke();
  }

  function drawGalaxyMap() {
    const gctx = galaxyCanvas.getContext("2d");
    const gw = galaxyCanvas.width, gh = galaxyCanvas.height;
    gctx.fillStyle = "#050914";
    gctx.fillRect(0, 0, gw, gh);

    // Grid
    gctx.strokeStyle = "rgba(87,214,255,0.08)";
    gctx.lineWidth = 1;
    for (let x = 0; x < gw; x += 48) { gctx.beginPath(); gctx.moveTo(x, 0); gctx.lineTo(x, gh); gctx.stroke(); }
    for (let y = 0; y < gh; y += 48) { gctx.beginPath(); gctx.moveTo(0, y); gctx.lineTo(gw, y); gctx.stroke(); }

    // Route line from Apollo 01 to selected planet
    const home = PLANETS[0];
    const target = PLANETS[state.selectedPlanet];
    if (target) {
      gctx.save();
      gctx.setLineDash([7, 6]);
      gctx.strokeStyle = "#f2b84b";
      gctx.lineWidth = 2;
      gctx.beginPath();
      gctx.moveTo(home.x, home.y);
      gctx.lineTo(target.x, target.y);
      gctx.stroke();
      gctx.restore();
    }

    PLANETS.forEach((p, idx) => {
      if (idx === state.selectedPlanet) {
        gctx.strokeStyle = "#f2b84b";
        gctx.lineWidth = 2;
        gctx.beginPath();
        gctx.arc(p.x, p.y, p.r + 7, 0, Math.PI * 2);
        gctx.stroke();
      }
      if (p.isHome && shipExtImg.complete && shipExtImg.naturalWidth > 0) {
        gctx.imageSmoothingEnabled = false;
        gctx.drawImage(shipExtImg, p.x - 24, p.y - 14, 48, 28);
      } else {
        gctx.fillStyle = p.color;
        gctx.beginPath();
        gctx.arc(p.x, p.y, p.r, 0, Math.PI * 2);
        gctx.fill();
      }
      gctx.fillStyle = "#eef3fb";
      gctx.font = "bold 11px system-ui, sans-serif";
      gctx.textAlign = "center";
      gctx.fillText(p.name, p.x, p.y + p.r + 18);
    });

    if (target) {
      galaxyStatus.textContent = `${target.name} — ${target.desc}`;
    }
  }

  requestAnimationFrame(loop);
})();

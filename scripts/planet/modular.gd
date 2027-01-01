extends RefCounted
## Potongan aset2: [lembar, x0, y0, x1, y1 (pada lebar acuan 1400), tinggi di game].
const SHEETS := "res://assets/env/modular/%s.png"
const PIECES := {
    "tembok": ["pertahanan", 38, 158, 200, 266, 105], "pilar": ["pertahanan", 226, 154, 279, 266, 88],
    "menara_batu": ["pertahanan", 78, 364, 192, 566, 220], "menara_kayu": ["pertahanan", 260, 360, 354, 566, 200],
    "pagar": ["pertahanan", 432, 204, 536, 266, 56], "barikade": ["pertahanan", 55, 672, 200, 744, 48],
    "sumur": ["lingkungan", 904, 596, 1012, 729, 110], "jerami": ["lingkungan", 642, 636, 758, 729, 64],
    "bak_air": ["lingkungan", 772, 656, 886, 726, 44], "tong": ["lingkungan", 1024, 642, 1122, 729, 62],
    "peti": ["lingkungan", 1139, 632, 1242, 729, 70], "lentera": ["lingkungan", 1258, 600, 1358, 729, 110],
    "rak_senjata": ["militer", 62, 142, 184, 246, 76], "rak_tombak": ["militer", 394, 140, 508, 246, 84],
    "rak_perisai": ["militer", 560, 168, 678, 246, 62], "zirah": ["militer", 746, 144, 820, 246, 80],
    "tungku": ["militer", 70, 328, 152, 429, 100], "landasan": ["militer", 350, 358, 424, 429, 46],
    "meja_kerja": ["militer", 579, 356, 694, 429, 54], "arang": ["militer", 971, 366, 1072, 429, 40],
    "boneka": ["militer", 64, 512, 154, 610, 70], "sasaran": ["militer", 368, 515, 440, 610, 64],
    "panji_kerajaan": ["militer", 814, 505, 882, 610, 90], "papan": ["militer", 1091, 514, 1196, 609, 72],
    "anglo": ["militer", 1264, 524, 1322, 610, 62],
}
const SWAP := {"sumur": "m:sumur", "peti_kayu": "m:peti", "pagar_kayu": "m:pagar", "tong": "m:tong",
    "tembok": "m:tembok", "pilar_tembok": "m:pilar"}

static var _sheets := {}
static var _cache := {}

static func texture(n: String) -> Texture2D:
    if not _cache.has(n):
        var d: Array = PIECES[n]
        if not _sheets.has(d[0]):
            var full: Image = load(SHEETS % d[0]).get_image()
            if full.is_compressed():
                full.decompress()
            _sheets[d[0]] = full
        var img: Image = _sheets[d[0]]
        var k: float = img.get_width() / 1400.0
        var cut: Image = img.get_region(Rect2i(int(d[1] * k), int(d[2] * k), int((d[3] - d[1]) * k), int((d[4] - d[2]) * k)))
        cut = cut.get_region(cut.get_used_rect())
        var h: int = d[5]
        cut.resize(maxi(1, roundi(cut.get_width() * float(h) / cut.get_height())), h, Image.INTERPOLATE_LANCZOS)
        _cache[n] = ImageTexture.create_from_image(cut)
    return _cache[n]

static func extras(type: String, half: Vector2i) -> Array:
    var list := []
    match type:
        "desa":
            list = [["menara_kayu", -13.5, -10], ["jerami", -5, -9], ["jerami", 12, -5], ["bak_air", -12, 3], ["lentera", -2.5, 9]]
        "kota":
            list = [["tungku", -11, 14], ["arang", -12.8, 14.6], ["landasan", -9.4, 14.6], ["meja_kerja", -7.4, 14.6],
                ["bak_air", -8, 12.4], ["papan", -4, 3.5], ["lentera", -3, 9], ["lentera", 3, 9]]
        "kerajaan":
            list = [["boneka", -15, 14], ["boneka", -13, 14], ["sasaran", -11, 14], ["rak_senjata", -15, 17],
                ["rak_tombak", -12.5, 17], ["rak_perisai", -10, 17], ["zirah", -4.5, 15], ["anglo", -4.5, -12], ["anglo", 4.5, -12],
                ["panji_kerajaan", -4.5, 11], ["panji_kerajaan", 4.5, 11]]
            for sy in [-half.y, half.y]:
                for gx in [-5.4, 5.4]:
                    list.append(["menara_batu", gx, sy + 0.3])
                for bx in [-8.0, 8.0]:
                    list.append(["barikade", bx, sy + signf(sy) * 2.0])
    var out := []
    for e in list:
        out.append(["m:" + e[0], Vector2(e[1], e[2]), "benda"])
    return out

.pragma library
var W = 52, H = 42

// 3x5 pixel font, each glyph is 15 bits read row by row
var F = {A:"010101111101101",B:"110101110101110",C:"011100100100011",D:"110101101101110",E:"111100110100111",
F:"111100110100100",G:"011100101101011",H:"101101111101101",I:"111010010010111",J:"001001001101010",
K:"101101110101101",L:"100100100100111",M:"101111111101101",N:"110101101101101",O:"010101101101010",
P:"110101110100100",Q:"010101101111011",R:"110101110101101",S:"011100010001110",T:"111010010010010",
U:"101101101101111",V:"101101101101010",W:"101101111111101",X:"101101010101101",Y:"101101010010010",
Z:"111001010100111","0":"111101101101111","1":"010110010010111","2":"111001111100111","3":"111001111001111",
"4":"101101111001001","5":"111100111001111","6":"111100111101111","7":"111001001010010",
"8":"111101111101111","9":"111101111001111","-":"000000111000000"," ":"000000000000000"}

function info(code) {
    if (code < 0) return ["LOADING", "cloud"]
    if (code === 0) return ["CLEAR", "clear"]
    if (code <= 2) return ["PARTLY", "partly"]
    if (code === 3) return ["CLOUDY", "cloud"]
    if (code <= 48) return ["FOGGY", "fog"]
    if (code <= 57) return ["DRIZZLE", "rain"]
    if (code <= 67 || (code >= 80 && code <= 82)) return ["RAIN", "rain"]
    if (code <= 86) return ["SNOW", "snow"]
    return ["STORM", "storm"]
}

function draw(city, temp, code, day, failed) {
    var g = []
    for (var i = 0; i < H; i++) g.push(new Array(W).fill(null))
    function box(x, y, w, h, c) {
        for (var j = y; j < y + h; j++)
            for (var k = x; k < x + w; k++)
                if (j >= 0 && j < H && k >= 0 && k < W) g[j][k] = c
    }
    function disc(cx, cy, r, c) {
        for (var y = -r; y <= r; y++)
            for (var x = -r; x <= r; x++)
                if (x * x + y * y <= r * r + r * 0.6) box(cx + x, cy + y, 1, 1, c)
    }
    function wide(s) {
        var w = 0
        for (var n = 0; n < s.length; n++) w += s[n] === "M" ? 6 : 4
        return w - 1
    }
    function text(s, x, y, c, k) {
        for (var n = 0; n < s.length; n++) {
            var m = s[n] === "M", cols = m ? 5 : 3
            var b = m ? "1000111011101011000110001" : (F[s[n]] || F[" "])
            for (var p = 0; p < b.length; p++)
                if (b[p] === "1") box(x + (p % cols) * k, y + Math.floor(p / cols) * k, k, k, c)
            x += (cols + 1) * k
        }
    }

    // frame, matching the desk clock
    box(1, 0, W - 2, H, "#5c3b2e"); box(0, 1, W, H - 2, "#5c3b2e")
    box(1, 1, W - 2, H - 2, "#ecd9c0")
    for (var x = 4; x < W - 5; x += 6) { box(x, 3, 3, 1, "#c49a7c"); box(x, H - 4, 3, 1, "#c49a7c") }
    for (var y = 6; y < H - 7; y += 6) { box(3, y, 1, 3, "#c49a7c"); box(W - 4, y, 1, 3, "#c49a7c") }
    box(5, 5, W - 10, H - 10, "#8a6654")
    var X = 6, Y = 6
    box(X, Y, W - 12, H - 12, "#3b2e2e")
    box(X, Y, W - 12, 8, "#4a3c3a")
    box(X + 2, Y + 3, 2, 2, "#d9774a"); box(X + 5, Y + 3, 2, 2, "#d99a55"); box(X + 8, Y + 3, 2, 2, "#8a9060")
    var name = city.slice(0, 7)
    text(name, X + 39 - wide(name), Y + 2, "#d99a55", 1)

    var d = info(code), kind = d[1]
    var ix = X + 9, iy = Y + 15
    function orb(cx, cy, r) {
        if (day) {
            disc(cx, cy, r, "#e8ab5c")
            var a = r + 2
            var rays = [[0,-a],[0,a],[-a,0],[a,0],[-r,-r],[r,-r],[-r,r],[r,r]]
            for (var i = 0; i < 8; i++) box(cx + rays[i][0], cy + rays[i][1], 1, 1, "#e8ab5c")
        } else {
            disc(cx, cy, r, "#f0dfc4"); disc(cx + 2, cy - 2, r - 1, "#3b2e2e")
        }
    }
    function cloud(cx, cy, c, s) {
        disc(cx - 3, cy + 1, 2, c); disc(cx, cy - 1, 3, c); disc(cx + 3, cy + 1, 2, c)
        box(cx - 4, cy + 1, 9, 3, c); box(cx - 4, cy + 3, 9, 1, s)
    }
    if (kind === "clear") orb(ix, iy, 4)
    else if (kind === "partly") { orb(ix + 2, iy - 3, 3); cloud(ix - 1, iy + 1, "#f0dfc4", "#c4aa94") }
    else if (kind === "fog") {
        for (var f = 0; f < 4; f++) box(ix - 6 + (f % 2) * 2, iy - 4 + f * 3, 11, 1, f % 2 ? "#8a7468" : "#c4aa94")
    } else {
        var wet = kind !== "cloud"
        cloud(ix, iy - (wet ? 2 : 0), wet ? "#c4aa94" : "#f0dfc4", wet ? "#8a7468" : "#c4aa94")
        if (kind === "rain") [-3, 0, 3].forEach(function (o) { box(ix + o, iy + 3, 1, 2, "#8fb0bd"); box(ix + o - 1, iy + 5, 1, 1, "#8fb0bd") })
        if (kind === "snow") [[-3,3],[0,5],[3,3]].forEach(function (p) { box(ix + p[0], iy + p[1], 1, 1, "#fff6e8") })
        if (kind === "storm") { box(ix, iy + 2, 2, 2, "#e8ab5c"); box(ix - 1, iy + 4, 2, 1, "#e8ab5c"); box(ix - 1, iy + 5, 1, 2, "#e8ab5c") }
    }

    var t = temp === null ? "--" : String(temp)
    var tw = t.length * 8 - 2 + 5
    var tx = X + 28 - Math.floor(tw / 2)
    text(t, tx, Y + 10, "#f0dfc4", 2)
    var ox = tx + t.length * 8
    box(ox, Y + 10, 3, 3, "#d99a55"); box(ox + 1, Y + 11, 1, 1, "#3b2e2e")

    var label = failed ? "OFFLINE" : d[0]
    text(label, X + Math.floor((40 - (label.length * 4 - 1)) / 2), Y + 23, "#c4aa94", 1)

    // merge each row into runs so there are fewer rectangles
    var out = []
    for (var r = 0; r < H; r++)
        for (var s = 0; s < W;) {
            var e = s + 1
            while (e < W && g[r][e] === g[r][s]) e++
            if (g[r][s]) out.push({ x: s, y: r, w: e - s, c: g[r][s] })
            s = e
        }
    return out
}

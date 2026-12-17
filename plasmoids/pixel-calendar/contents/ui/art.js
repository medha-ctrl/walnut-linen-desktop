.pragma library
var W = 73, H = 77

// 3x5 pixel font, each glyph is 15 bits read row by row
var F = {A:"010101111101101",B:"110101110101110",C:"011100100100011",D:"110101101101110",E:"111100110100111",
F:"111100110100100",G:"011100101101011",H:"101101111101101",I:"111010010010111",J:"001001001101010",
K:"101101110101101",L:"100100100100111",M:"101111111101101",N:"110101101101101",O:"010101101101010",
P:"110101110100100",Q:"010101101111011",R:"110101110101101",S:"011100010001110",T:"111010010010010",
U:"101101101101111",V:"101101101101010",W:"101101111111101",X:"101101010101101",Y:"101101010010010",
Z:"111001010100111","0":"111101101101111","1":"010110010010111","2":"111001111100111","3":"111001111001111",
"4":"101101111001001","5":"111100111001111","6":"111100111101111","7":"111001001010010",
"8":"111101111101111","9":"111101111001111","-":"000000111000000"," ":"000000000000000"}

function draw(today, shift) {
    var g = []
    for (var i = 0; i < H; i++) g.push(new Array(W).fill(null))
    function box(x, y, w, h, c) {
        for (var j = y; j < y + h; j++)
            for (var k = x; k < x + w; k++)
                if (j >= 0 && j < H && k >= 0 && k < W) g[j][k] = c
    }
    function wide(s) {
        var w = 0
        for (var n = 0; n < s.length; n++) w += (s[n] === "M" || s[n] === "W") ? 6 : 4
        return w - 1
    }
    function text(s, x, y, c, k) {
        for (var n = 0; n < s.length; n++) {
            var m = s[n] === "M" || s[n] === "W", cols = m ? 5 : 3
            var b = m ? (s[n] === "M" ? "1000111011101011000110001" : "1000110001101011101110001") : (F[s[n]] || F[" "])
            for (var p = 0; p < b.length; p++)
                if (b[p] === "1") box(x + (p % cols) * k, y + Math.floor(p / cols) * k, k, k, c)
            x += (cols + 1) * k
        }
    }


    var t = new Date(Math.floor(today / 10000), Math.floor(today / 100) % 100, today % 100)
    var first = new Date(t.getFullYear(), t.getMonth() + shift, 1)
    var y = first.getFullYear(), m = first.getMonth()
    var days = new Date(y, m + 1, 0).getDate(), start = first.getDay()
    var MON = ["JAN","FEB","MAR","APR","MAY","JUN","JUL","AUG","SEP","OCT","NOV","DEC"]
    var DAY = ["SUNDAY","MONDAY","TUESDAY","WEDNESDAY","THURSDAY","FRIDAY","SATURDAY"]
    function mid(s, cx, ty, c, k) { text(s, cx - Math.floor(wide(s) * k / 2), ty, c, k) }

    // page with two older pages peeking out below
    box(2, 4, W - 4, H - 4, "#5c3b2e"); box(3, 4, W - 6, H - 5, "#c4aa94")
    box(1, 3, W - 2, H - 5, "#5c3b2e"); box(2, 3, W - 4, H - 6, "#d9c0a6")
    box(0, 2, W, H - 6, "#5c3b2e");     box(1, 3, W - 2, H - 8, "#f3e2c4")
    // red header and binder rings
    box(1, 3, W - 2, 11, "#9c5b4b"); box(1, 13, W - 2, 1, "#7a4438")
    ;[10, W - 13].forEach(function (x) { box(x, 3, 3, 3, "#3b2e2e"); box(x, 0, 3, 5, "#c4aa94"); box(x + 1, 1, 1, 3, "#8a6654") })
    mid(MON[m] + " " + y, 36, 6, "#f3e2c4", 1)
    for (var x = 3; x < W - 3; x += 4) box(x, 15, 2, 1, "#c49a7c")

    // big date: today, or the 1st of a browsed month
    var big = shift === 0 ? t : first
    mid(String(big.getDate()), 13, 18, "#3b2e2e", 2)
    text(DAY[big.getDay()], 24, 21, "#8a6654", 1)
    ;["01010","11111","11111","01110","00100"].forEach(function (row, j) {
        for (var i = 0; i < 5; i++) if (row[i] === "1") box(64 + i, 21 + j, 1, 1, "#9c5b4b")
    })
    box(4, 30, W - 8, 1, "#c49a7c")

    "SMTWTFS".split("").forEach(function (ch, i) { mid(ch, 6 + i * 10, 33, i ? "#8a9060" : "#9c5b4b", 1) })
    for (var d = 1; d <= days; d++) {
        var cell = start + d - 1
        // a sixth week wraps into the empty cells of the first row
        var col = cell % 7, row = Math.floor(cell / 7) % 5
        var cx = 6 + col * 10, cy = 40 + row * 6
        var now = shift === 0 && d === t.getDate()
        if (now) { box(cx - 4, cy - 1, 9, 7, "#d99a55") }
        mid(String(d), cx, cy, now ? "#3b2e2e" : col ? "#5c3b2e" : "#9c5b4b", 1)
    }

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

.pragma library
var W = 42, H = 49

// 3x5 pixel font, each glyph is 15 bits read row by row
var F = {A:"010101111101101",B:"110101110101110",C:"011100100100011",D:"110101101101110",E:"111100110100111",
F:"111100110100100",G:"011100101101011",H:"101101111101101",I:"111010010010111",J:"001001001101010",
K:"101101110101101",L:"100100100100111",M:"101111111101101",N:"110101101101101",O:"010101101101010",
P:"110101110100100",Q:"010101101111011",R:"110101110101101",S:"011100010001110",T:"111010010010010",
U:"101101101101111",V:"101101101101010",W:"101101111111101",X:"101101010101101",Y:"101101010010010",
Z:"111001010100111","0":"111101101101111","1":"010110010010111","2":"111001111100111","3":"111001111001111",
"4":"101101111001001","5":"111100111001111","6":"111100111101111","7":"111001001010010",
"8":"111101111101111","9":"111101111001111","-":"000000111000000"," ":"000000000000000",":":"000010000010000"}

function draw(left, total, running) {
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



    function disc(cx, cy, r, c) {
        for (var y = -r; y <= r; y++)
            for (var x = -r; x <= r; x++)
                if (x * x + y * y <= r * r + r * 0.6) box(cx + x, cy + y, 1, 1, c)
    }
    var cx = 18, cy = 18
    // shadow, saucer, handle, cup
    disc(cx + 1, cy + 2, 17, "#a8876c")
    disc(cx, cy, 17, "#6f6a48"); disc(cx, cy, 16, "#a39a72"); disc(cx, cy, 13, "#8a8460")
    box(30, 14, 11, 9, "#5c3b2e"); box(31, 15, 9, 7, "#f3e2c4"); box(31, 17, 6, 3, "#8a8460")
    disc(cx, cy, 13, "#5c3b2e"); disc(cx, cy, 12, "#f6e6c8"); disc(cx, cy, 10, "#8a6654")
    disc(cx, cy, 9, "#e2cbaa")

    var part = left / total
    if (left > 0) {
        var r = Math.max(1, Math.round(9 * Math.sqrt(part)))
        disc(cx, cy, r, "#a8744c"); disc(cx, cy, r - 1, "#70432e")
    }
    var heart = part > 0.6 ? ["0110110","1111111","0111110","0011100","0001000"]
              : part > 0.25 ? ["01010","11111","01110","00100"] : []
    heart.forEach(function (row, j) {
        for (var i = 0; i < row.length; i++)
            if (row[i] === "1") box(cx - Math.floor(row.length / 2) + i, cy - 2 + j, 1, 1, "#e8c79a")
    })

    // timer plate
    box(5, 38, 27, 11, "#5c3b2e"); box(6, 39, 25, 9, "#3b2e2e")
    var label = left === 0 ? "BREAK" : ("0" + Math.floor(left / 60)).slice(-2) + ":" + ("0" + left % 60).slice(-2)
    text(label, cx - Math.floor(wide(label) / 2), 41, left === 0 ? "#d99a55" : running ? "#f0dfc4" : "#c4aa94", 1)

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

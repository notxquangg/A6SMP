import SwiftUI

struct PixelScene {
    let rows: [String]
    let sky: [Color]
}

/// Generated pixel-art banners for the News tab.
enum PixelArt {
    static let palette: [Character: Color] = [
        "Y": Color(red: 1.000, green: 0.824, blue: 0.247),
        "y": Color(red: 0.949, green: 0.627, blue: 0.000),
        "O": Color(red: 1.000, green: 0.541, blue: 0.000),
        "K": Color(red: 0.106, green: 0.106, blue: 0.106),
        "W": Color(red: 1.000, green: 1.000, blue: 1.000),
        "w": Color(red: 0.588, green: 0.804, blue: 1.000),
        "B": Color(red: 0.184, green: 0.498, blue: 0.878),
        "b": Color(red: 0.118, green: 0.353, blue: 0.745),
        "G": Color(red: 0.408, green: 0.690, blue: 0.275),
        "g": Color(red: 0.275, green: 0.510, blue: 0.196),
        "D": Color(red: 0.471, green: 0.314, blue: 0.188),
        "T": Color(red: 0.431, green: 0.282, blue: 0.176),
        "t": Color(red: 0.314, green: 0.204, blue: 0.125),
        "P": Color(red: 1.000, green: 0.588, blue: 0.745),
        "p": Color(red: 1.000, green: 0.804, blue: 0.882),
        "R": Color(red: 0.902, green: 0.392, blue: 0.588),
        "A": Color(red: 1.000, green: 0.769, blue: 0.157),
        "a": Color(red: 0.784, green: 0.549, blue: 0.039),
        "L": Color(red: 1.000, green: 0.925, blue: 0.588),
        "N": Color(red: 0.745, green: 0.745, blue: 0.804),
        "n": Color(red: 0.471, green: 0.471, blue: 0.569),
        "S": Color(red: 1.000, green: 0.980, blue: 0.784),
    ]

    static let duck = PixelScene(rows: [
        "..................................",
        "....WWW.............YYYY..........",
        "..WWWWWWW..........YYYYYYWWWW.....",
        "...WWWWWWW........YYYKYYYYWWWWW...",
        "...............OOOYYYYYYYYWWYW....",
        "................OOYYYYYYYY.YY.....",
        "..................YYYYYYYYYYY.....",
        "..................YYYYYYYYYYYY....",
        ".................YYYYYYYYYYYYY....",
        ".................YYYyyyyyYYYYY....",
        ".................YYyyyyyyyYYY.....",
        "BBwwBBwwBBwwBBwwBBYYYYYYYYYYBBwwBB",
        "wwBBwwBBwwBBwwBWwwWYYYYYYwBWwwWBww",
        "BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB",
        "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
    ], sky: [Color(red: 0.471, green: 0.784, blue: 0.961), Color(red: 0.176, green: 0.431, blue: 0.843)])

    static let blossom = PixelScene(rows: [
        "..................................",
        ".......................pPPPPPp....",
        "......pPPPPPp...p.....pPPpPPPPp.p.",
        ".....pPPpPPPpp.......PPPPPPpPPPP..",
        "....PPPPPPpPPPP.....pPPpPPPPPPPpP.",
        "...pPPpPPPPPPPppPPp.PPPPPpPPPPRPP.",
        "...PPPPPpPPPPRPPpPPP.PPRPPPPpPPp..",
        "....PPRPPPPpPPPPPpPPP.PPpPPPPPP...",
        ".....PPpPPPPPPPPPPPP....pRPP......",
        ".p.....PRPP....PPRP......Tt.......",
        "........Ttp.....Tt.p.....Tt..p....",
        "......p.Tt......Tt.......Tt.......",
        "GGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGG",
        "gggggggggggggggggggggggggggggggggg",
        "DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDD",
    ], sky: [Color(red: 1.000, green: 0.784, blue: 0.863), Color(red: 0.588, green: 0.431, blue: 0.784)])

    static let trophy = PixelScene(rows: [
        "...........S..........S...........",
        "..S.........AAAAAAAAA......S......",
        "..........AAALLAAAAaAAA...........",
        ".......S..A.ALLAAAAaA.A........S..",
        "..........A.ALLAAAAaA.A...........",
        "..........AAALAAAAAaAAA..S........",
        ".....S......ALAAAAAaA.............",
        ".............AAAAAaA.........S....",
        "...............AaA................",
        "...............AAA................",
        ".............AAAAAAA..............",
        "..........NNNNNNNNNNNNNN..........",
        "....NNNNNNnnnnnnnnnnnnnnNNNNNN....",
        "....nnnnnnnnnnnnnnnnnnnnnnnnnn....",
        "....nnnnnnnnnnnnnnnnnnnnnnnnnn....",
    ], sky: [Color(red: 0.431, green: 0.275, blue: 0.745), Color(red: 0.137, green: 0.078, blue: 0.314)])

    static func scene(_ id: String) -> PixelScene {
        switch id {
        case "duck": return duck
        case "blossom": return blossom
        default: return trophy
        }
    }
}

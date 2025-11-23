-- Piano Player - Sistema Completo com Interface Profissional
-- LocalScript - Coloque em StarterPlayer > StarterPlayerScripts
-- VERSÃO: 2.0 com DataStore, Edição e Deleção

local VirtualInputManager = game:GetService("VirtualInputManager")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- DataStore Setup
local success, dataStore = pcall(function()
    return DataStoreService:GetDataStore("PianoPlayerMusicas_v2")
end)

if not success then
    warn("❌ Erro ao carregar DataStore!")
    dataStore = nil
end

-- Deletar GUI anterior se existir
for _, existingGui in ipairs(playerGui:GetChildren()) do
    if existingGui.Name == "PianoPlayerGUI" then
        existingGui:Destroy()
    end
end

-- Configurações
local HOLD_TIME = 0.04
local PAUSA_ENTRE_MUSICAS = 5

-- Estado
local isPlaying = false
local shouldStop = false
local currentMusicIndex = 1
local currentTempo = 0.2
local playMode = "random"
local editingMusicIndex = nil

-- Mapeamento de Teclas
local noteMap = {
    ["a"] = "A", ["b"] = "B", ["c"] = "C", ["d"] = "D", ["e"] = "E",
    ["f"] = "F", ["g"] = "G", ["h"] = "H", ["i"] = "I", ["j"] = "J",
    ["k"] = "K", ["l"] = "L", ["m"] = "M", ["n"] = "N", ["o"] = "O",
    ["p"] = "P", ["q"] = "Q", ["r"] = "R", ["s"] = "S", ["t"] = "T",
    ["u"] = "U", ["v"] = "V", ["w"] = "W", ["x"] = "X", ["y"] = "Y",
    ["z"] = "Z", ["0"] = "Zero", ["1"] = "One", ["2"] = "Two", 
    ["3"] = "Three", ["4"] = "Four", ["5"] = "Five", ["6"] = "Six", 
    ["7"] = "Seven", ["8"] = "Eight", ["9"] = "Nine"
}

-- Biblioteca de Músicas
local MUSICAS = {
    {
        nome = "Golden Hour",
        velocidade = 0.13,
        notacao = "[id][pf][sh][pj][sh][pf][id][pf][sh][pj][sh][pf][id][pf][sh][pj][sh][pf][id][pf][sh][pj][sh][pf][us][of][ah][oj][ah][of][us][of][ah][oj][ah][of][us][of][ah][oj][ah][of][Ys][of][ah][oj][ah][of][ys][id][pg][ih][pg][id][ys][id][pg][ih][pg][id][ys][id][pg][ih][pg][id][ys][id][pg][ih][pg][id][ta][us][od][uf][od][us][ta][us][od][uf][od][us][ta][us][od][uf][od][us][ta][us][od][uf][od][us][4qu][eu][tu][eu][tu][ey][4qx]etete[4qu][eu][tu][eu][tu]e[4qu][eu][tu][eu][tu]e[30u][wu][ru][wu][ru][wy][30x]wrwrw[30u][wu][ru][wu][ru]w[@(u][wu][ru][wu][ru]w[29u][qu][eu][qu][eu][qy][29z]qeqeq[29u][qu][eu][qu][eu][qy][29z]qeqeq[18u][0u][wu][0u][wu]0[18ua][0u][wu][0u][wu]0[18us]0[wu]0[wu][0y][18td]0[wu]0[wo]0[4qt]i[ep]tete[4q]e[tp]e[tia]e[4qips]etete[4q]e[tip]e[tus]e[30ua]w[rp]w[ruo]w[30uo]wrw[ru]w[30ruoa]w[rp]w[ruo]w[@(Yroa]w[rp]w[Yro]w[29yo][qyi]eqeq[29]qeqeq[29]qeq[etp]q[29etyo]q[eyi]q[eyu]q[W30ru] [30] [30] [30eup] [30] [30][70tus]3[70]3[70]3[WOryud]||[4fjlx]fhjhf[0etd]fhjhf[upsd]fhjhf[etud]fhjhf[4psfj]||[480afk]||[4hl]v[hl]v[W8hl]v[hl]v[W8hl]v[hl]v[29gz]c[gz]c[Wqtgz]c[gz]c[Wqtgz]c[gz]c[1fklx]s[0wrd]f[0wrd]s[18a]s[0wrd]f[0wrd]s[uoa]sdf[uoad]s[wrua]sdf[wrud]s[1a]sdf[18d]s[0wrak]sdf[0wrd]s[2sl]sdfds[3dz]sdfds[4fjlx]fhjhf[0etd]fhjhf[upsd]fhjhf[etud]fhjhf[4psfj] 444[480afk]||[4hl][8v][Whl]v[hl]v[4hl]v[W8hl]v[4hl]v[W9qtgz]c[gz]c[gz]c[gz]c[4gz]c[gz]c[1fklx]sdf[18d]s[0wra]sdfds[uoa]sdfds[wrua]sdfds[1a]s[1d]f[18d]s[0wra]sdfds[2P]sd[2469f]ds[3P]sd[3790f]ds[46qu][qeu][etu][qeu][etu][qey][46qfx][qe][et][qe][et][qe][46qu][qeu][etu][qeu][etu][qe][46qu][qeu][etu][qeu][etu][qe][350u][0wu][wru][0wu][wru][0wy][350fx][0w][wr][0w][wr][0w][350u][0wu][wru][0wu][wru][0w][@(5u][(wu][wru][(wu][wru][(w][249u][9qu][qeu][9qu][qeu][9qy][249dz][9q][qe][9q][qe][9q][249u][9qu][qeu][9qu][qeu][9qy][249dz][9q][qe][9q][qe][9q][138u][80u][0wu][80u][0wu][80][138ua][80u][0wu][80u][0wu][80][138us][80][0wu][80][0wu][80y][138td][80][0wu][80][0wo][80][4t]i[8p]qeq848[qtp]e[qia]8[4ips]8qeq848[qis]e[qud]8[3ua]7[0p]w[0uo]7[3uo]70w[0ru]7[3ruoa]7[0p]w[0uo]7[@rua]7[0p]w[0uo]7[2yo][6yi]9q96269q96269q[9etp]6[2etyo]6[9eyi]q[9eyu][6wtu]158085158085[1580][8y]5[1t]5[8u]0[8o]5[4t]i[8p]qeq848[qtp]e[qia]8[4ips]8qeq848[qis]e[qud]8[3ua]7[0p]w[0uo]7[3uo]70w[0ru]7[3ruoa]7[0p]w[0uo]7[@rua]7[0p]w[0uo]7[2yo][6yi]9q96269q96269q[9etp]6[2etyo]6[9eyi]q[9eyu]6[W3ru] [70] [70] [3eup] [70] [70][70tus]3[70]3[70]3[WOryud]||[4fjlx]fhjhf[0etd]fhjhf[psd]f[uph]j[psh]f[tud]f[eth]j[tuh]f[4psfj] [80] [80] [6afk] [80] [80][4hl]v[4hl]v[8qhl]v[%hl]v[8qhl]v[%hl]v[29gz]c[qgz]c[Wgz]c[qgz]c[9gz]c[%gz]c[1fklx]sdf[18d]s[0wra]sdfds[oa]s[uod]f[od]s[rua]s[wrd]f[rud]s[1a]sdf[18d]s[0wrak]sdfds[2sl]s[29d]f[2d]s[3dz]s[30d]f[3d]s[4fjlx]fhj[4qh]f[0etd]fhjhf[psd]f[uph]j[psh]f[tud]f[eth]j[tuh]f[4psfj] 444[480afk]||[4hl][8v][Whl]v[hl]v[4hl]v[W8hl]v[4hl]v[W9qtgz]c[gz]c[Wqtgz]c[gz]c[Wtigz]c[gz]c[15fklx]sdf[18d]s[0wra]sdfds[oa]s[uod]f[od]s[rua]s[wrd]f[rud]s[1a]s[1d]f[18d]s[0wra]sdfds[2sl]sd[2469f]ds[3dz]sd[3790f]ds[4f]jlx680et[qetu]|||[4qpj]||[ak]||[8hv]9qW| [gc]||[18fx]| |[80wr]| |[18]||[ak]||[E80wsl]||[dz]||[4qf]jlx| |[qetu]| |[4qpj]||[ak]||[8hv]9wW||[qgc]||[18f]hlx| |[80wr]| |[18]| |[80wE]| |[qetf]x||sl||[up]j| |[0wrf]x||ak||[yo]h| |[(Ewd]z||PJ||[yp]j||ig||[qetd]z||PJ||[up]j| |[(8ws]l||oh||[ts]l||DZ||[Q9ed]z| I e y I[yd] p G d j"
    },
    {
        nome = "I Got No Time",
        velocidade = 0.15,
        notacao = "[60e] [etups] [us] [6e] [0ups] [60e] [etups] [us] [6e] [0ups] [60e] [etups] [us] [6e] [0ups] [60e] [60e] [etups] [6eus] [6e] [0ups][6s] a [etup] [6e] a [0eus] a [6p] s [etuf] [6e] p [0eua] d[9ig] [uf] [9eyd] s [9a] s [wryd] o [8wts] [tuo] [8wt] [wp] [8s] d[qig] [uf] [tipd] s [qa] s [eid] o [8tuf] d [tuos] a [8tp] a [wus] u[0d] s [rya] p [0rO] p [rya] u [0a] [0ru] [9y] [8t] [7rp] a[6s] a [etup] [6e] a [0eus] a [6p] s [etuf] [6e] p [0eua] d[9ig] [uf] [9eyd] s [9a] s [wryd] o [8wts] [tuo] [8wt] [wp] [8s] d[qig] [uf] [tipd] s [qa] s [eid] o [8tuf] d [tuos] a [8tp] a [wus] u[0d] s [rya] p [0rO] p [rya] u [0uf] [0ru] p s [oh]q [pj] [tips] q p [eis] [oh] 8 [pj] [tuos] 8 p [wus] a[0uf] [uf] [ryuf] [ig] [0ruf] [uf] [ryd] d [6d] s [etups] 8 p [etups] [oh]q [pj] [tips] q p [eis] [oh] 8 [pj] [tuof] 8 a [wus] s[0ak] [ak] [ryak] [pj] [0rak] [sl] [ryak] [ak] 6 [pj] [etupf] 8 p [etups] [oh]q [pj] [tips] q p [eis] [oh] 8 [pj] [tuos] 8 p [wus] [uf]0 [uf] [ryuf] [ig] [0ruf] [ryd] d 6 s [etup] 8 p [etups] [oh]q [pj] [tips] q p [eis] [oh] 8 [pj] [tuof] 8 p [wua] s[0a] a [0a] p [0a] s [0a] a 6 s p"
    },
    {
        nome = "It's Been So Long",
        velocidade = 0.13,
        notacao = "[6f] [80] 8 [80d] [7f] [79] 3 [79d] [6d] [80] 8 [80s] [7d] [79] 3 [79s][6s] [80] 8 [80a] [7p] [79] 3 [79a][6s] [80] 8 [80d] [7a] [79] [39O]|[etup]ffffff [wryd] o|s[tuo]sd f sd[eyis]p|sf[tip] g f sd[ryO] f g fd[etu] s||y||sh[680e] f d sh[579w] f dsj[0e*T] h [*T0wg]fsg[9qey] fssf[8qet] g f sd[W0ry] f g fd[680e] s| |66666fff[6f]f3d5 o 5[6o]s[18]sd [18f] [6s]d[7s]p 5[3s]f6 g [6f] [29s]d7ddf[7g][5f]d[18] s [18] 6 7| 5[3s]h6 f [6d] [18s]h5 f [5d][6s]j[!*] h [30g]f[5ws]g[29] fs[4q][29s]f4 g [6f] [18s]d3 f [%g][7f]d6 s [18] [30] [29]| 66[6pj]6[6sl] 6 [6dz] [6ak] 7 7 7 [7pj][1sl] [8pj] [1PJ][pj]8[SL]![*PJ] [!PJ] [*pj][oh]2 [9ig]2[ig][9ig][uf]4 [qig] [3uf][0ts][yd]6 [6ts] 6 6 7 7 3 [0pj][6sl] 6 [6dz] [6ak] 7 7 7 [7pj][1sl] [8pj] [1PJ][pj]8[SL]! [*PJ] [!PJ][*pj][oh]2 [9ig] 2[ig][9ig][uf]4 [qig] [3uf] [0ts][yd]6 [6ts] 6 6 6| |[6p]s[6f]p[1s]f[8p]O[5o]a[5g]o[7a]g[7d]a[1s]f[8h]s[3f]h[0d]s[2a]d[9h]a[3j]h[0g]f[6p]s[6f]p[1s]f[8p]O[5o]a[5g]o[7a]g[7d]a[1s]f[8h]s[3f]h[0d]s[2a]d[9h]a[%f]d[%s]a"
    },
    {
        nome = "Binks no Sake",
        velocidade = 0.16,
        notacao = "[lj] s [kH] s [J] s[jg4]|[tie] g 8 h [tjie]|[hd5]|[yi] [da] 7SdSdSdS[yw]dSdSdSd[d^]|[yigdE]|[g^] h [yiHE]|[jg4]|[tie] s 4 d[tsie]dg[h^]|[yiHE] h [^H] h [yigE]|[spg4]|[tpie]sDds[p4] o [tie]|[J5]khd[yoPE] P [a5] s [yrod]|[tf]|[yid] s t|[uo]|[a5]ha[ysr]js[S5]JS[yrd]kd[utlf]|[tsi9]|[tsI(]|[tso0]|[p4]ss[tsie]|8|[tied] s[p4]|[tsie]|8|[tie]|[p4]ss[tsie]|8|[wtd0] s[p4]|[tqie]|[so92]|[oa30]|[p4]ss[tsie]|3|[wtd0] s[p@]|[wsYE]|2|[ytE]|[p5]ss[wsiE]|8|[widE] s[p4]|[tqie]|[gP5]|[sf6]|[s^]dg[tiW]gh[H4]hg[tiW]|[roiH]hg[h5]gd[wsE8]||[l4] j [tqhe] g [d^] f [yqgE]|[l4] j [tqhe] g [yqdE] g [tsqe]|[yqdE] g [tsqe]|[yqdE] f g J[j5] j [ywhE] g [h8]|[wut]|[l4] j [tqhe] g [d^] f [yqgE]|[l4] j [tqhe] g [yqdE] g [tsqe]|[yqdE] g [tsqe]|[yqdE] f g J[j5] g [wtoh] h [qige]||^|[yigdE] d [gd^] h [yiHE]|[jg4]|[tie] [sg] 4 d[tsie]dg[hd^]|[yiHE] h [^H] h [yigE]|[spg4]|[tpie]sDds[p4] o [tie]|[J5]khd[yoPE] P [a5] s [yrod]|[tf]|[yid] s t|[uo]|[a5]ha[ysr]js[S5]JS[yrd]kd[utlf]|[tsi9]|[tsI(]|[tso0]|[l4] j [tqhe] g [d^] f [yqgE]|[l4] j [tqhe] g [yqdE] g [tsqe]|[yqdE] g [tsqe]|[yqdE] f g J[j5] j [ywhE] g [h8]|[wut]|[l4] j [tqhe] g [d^] f [yqgE]|[l4] j [tqhe] g [yqdE] g [tsqe]|[yqdE] g [tsqe]|[yqdE] f g J[j5] g [wtoh] h [qige]||[p4]ss[tsie]|8|[tied] s[p4]|[tsie]|8|[tie]|[p4]ss[tsie]|8|[wtd0] s[p4]|[tqie]|[so92]|[oa30]|[p4]ss[tsie]|3|[wtd0] s[p@]|[wsYE]|2|[ytE]|[p5]ss[wsiE]|8|[widE] s[p4]|[tqie]|4|[yqE]|[l4] [qj] [the] g [yqdE] f g|[l6] [j0] [the] g [yqdE] g [tsqe]|[yqdE] g [tsqe]|[yqdE] f g J[j5] j [wqh9] g [h5]9q[80]|[l4]6j8[qh] g [d^9] f [qg8]|[l4]6j8[qh] g [yqdE] g [tsqe]|[yqdE] g [tsqe]|[yqdE] f g J[j5] g [wtoh] h [qige]||4|[tqe]|4|[yqE] i4|[tqe]|4|[yqE] i4 q [lj] s [kH] s [hJ] s [qg][je]"
    },
    {
        nome = "Fallen Down",
        velocidade = 0.25,
        notacao = "[tf] [ua] [of] [ua] [of] [ua][tf] [ua] [of] [ua] [of] [ua][ep] [To] [ua] [T] [uo] [Tp][ed] [TS] [ud] [Tf] [uS] [Tp][qf] [ep] [tf] [ep] [tf] [ep][qf] [WO] [tf] [WO] [tg] [W][tf] [us] [of] [us] [od] [uf][rd] [y] [os] [y] [oa] [y][tf] [ua] [of] [ua] [of] [ua][tf] [ua] [of] [ua] [of] [ua][ep] [To] [ua] [T] [uo] [Tp][ed] [TS] [ud] [Tf] [uS] [Tp][qf] [ep] [tf] [ep] [tf] [ep][qf] [WO] [tf] [WO] [tg] [W][tf] [us] [of] [us] [od] [uf][rd] [y] [os] [y] [oa] [y][8tf] [ua] [of] [1ua] [of] [ua][5tf] [ua] [of] [ua] [7of] [ua][6ep] [To] [ua] [T] [uo] [Tp][3ed] [TS] [ud] [Tf] [uS] [Tp][4qf] [ep] [tf] [8ep] [tf] [ep][8qf] [WO] [tf] [%WO] [tg] [W][5tf] [us] [of] [us] [od] [uf][5rd] [y] [4os] [y] [7oa] [y][8tf] [ua] [of] [1ua] [of] [ua][5tf] [ua] [of] [ua] [7of] [ua][6ep] [To] [ua] [T] [uo] [Tp][3ed] [TS] [ud] [Tf] [uS] [Tp][4qf] [ep] [tf] [8ep] [tf] [ep][8qf] [WO] [tf] [%WO] [tg] [W][5tf] [us] [of] [us] [od] [uf][ra] [y] [of] [y] [oa] [y]"
    },
    {
        nome = "Mice On Venus",
        velocidade = 0.85,
        notacao = "[8x] z [whv] [igjl] j [8x] z [6ef] j l x [4qg] j l j [5wadh] [5r] [6efjl] [%Wgl] [5whl] j [4qgjl] [29gj] l [5whk] h [29dg] [qe] [80wh] f [4qs] d s [6esf] g h [4qf] [6qd] s d [sf] e [18h] f [5d] [0f] [80x] z l [wh] z [igl] j [8x] z [6efjl] [%Wgl] [5whl] j [4qgl] [29gj] l [5whk] h [29dg] [qe] [8tsfhl]"
    },
    {
        nome = "Pigstep",
        velocidade = 0.16,
        notacao = "[4q] [0(] [9yidgj] 2 [yi] e [yi] e [yi] e [ipgjz] y [ip] y [ip] e [4q] [0(] [9yidgj] 2 [yi] e [yi] e [yi] e [yipdg] q [yi] q [yi] e [4q] [0(] [9yidgj] 2 [yi] e [yi] e [yi] e [ipgjz] y [ip] y [ip] e [4q] [0(] [9yidgj] 2 [yi] e [yi] e [yi] e [yipg] d D [9f] g G [yih] H j [qJ] k l [6efL] | 4 [qi] [30u] [@(Y] [29y] [ypdg] 9 2 q [ypdg] 9 e q [updf] 9 e q [updf] 9 e q [ypad] 9 r q [ypad] 9 r q [TSpf] e 0 3 [S4qpf] [30] [@(] [29]"
    },
    {
        nome = "Chopin Ballade No. 1",
        velocidade = 0.18,
        notacao = "0 y u O s ap|[te]|[te]|f|[ut]|[ut]|d|[rqe]|[rqe]|0 y u O s ap|[te]|[te]|I|[e(]|[e(]|O|[rW0]|[rW0]||y u O s ap|[te]|[te]|j|[sID]|[sID]|h|[sod]|[sod]|[wi] o a g f D[aD]|[toi]|[toi]|[sf]|[uto]|[uto]|[da]|[rqe]|[rqe]|0 y u O s ap|[te]|[te]|f|[ut]|[ut]|d|[rqe]|[rqe]|0 y u O s ap|[te]|[te]|I|[e(]|[e(]|O|[rW0]|[rW0]||y u O s ap|[eT]|[eT]|j|[weT]|[weT]|j|[yqe]|[yqe]|f|[te0]|[te0]|d|[yqe]|[yqe]|p|[te0]|[te0]|[j9]|[qe]|[qe]|[f0]|[te]|[te]|[qd]|[ye]|[ye]|[pQ]|y|y|[wo]|[ut]|[ut]|f|Q|w|[fW]|d|S|[wd]|f|g|[ge]|[yi]|[yi]|[utf]|[ut]|[ut]|0|[yaW]|[yWP]|a|s|d|[qd]|[ye]|[ye]|[tsqe]|[te]|[te]|[a9]|[qe]|[qe]|[a0]|W|r a[a(]|[rQ]|[rQ]|[rQ9]|[rQ]|[raQ]|9|[wrq]|[wrq]|P|a|d|[D8]|[wf]|t|q|[ed]|[yp]|[s0]|[te]|[te]|[O0]|[yr]|[yr]|[utpe]| |[e6]"
    },
    {
        nome = "Reflection",
        velocidade = 0.18,
        notacao = "6|[rtu]|[rtu]|6|[rtu]|[rtu] u[6a]|[rtus]|[rtu] o[5p]|[Eey]|[Eey]|[6s]|[rtua]|[rtu] o[2u]|[qetu]|[qetu]|[2u]|[qetui]|[qetu] e[5u]|[ry]|% t[6r]|[rtu]|[rtu]|6|[ei]|[eu]|[6s]|[rtua]|[rtu] o[5s]|[Eey]|[Eey]|[6s]Sd|[rtua]|[rtu] o[2u]|[qetu]|[qetu]|[2u]|[qetu]|[qetu] io[5u]|r y % t[6r]|[rtu]|[rtu]|6|[ei]|[eu]|[4u]|[80ep]|[80e] p[4u]|[80e]|[80e] t[3y]|[79w]|[79w]|[3y]|[79w] o [79w] i[4u]|[80ep]|[80e] p[4u]|[80e]|[80e] t[3y]|[79w]|[79w]|3|[79w]|[79w]|[4u]|[80ep]|[80e] p[4u]|[80e]|[80e] t[3y]|[79w]|[79w]|[3y]|[79w] o [79w] i[4u]|[80ep]|[80e] p[4u]|[80e]|[80e] t[3y]|[79w]|[79w]|[79w]||u[6a]|[rtus]|[rtu] o[5p]|[Eey]|[Eey]|[6s]|[rtua]|[rtu] o[2u]|[qetu]|[qetu]|[2u]|[qetui]|[qetu] e[5u]|[ry]|% t[6r]|[rtu]|[rtu]|6|[ei]|[eu]|[6s]|[rtua]|[rtu] o[5s]|[Eey]|[Eey]|[6d]|[rtua]|[rtu] o[2u]|[qetu]|[qetu]|[2u]|[qetu]|[qetu] io[5u]|r y % t[6r]|[rtu]|[rtu]|6|t|y|[4u]|[80ep]|[80e] p[4u]|[80e]|[80e] t[3y]|[79w]|[79w]|[3y]|[79w] o [79w] i[4u]|[80ep]|[80e] p[4u]|[80e]|[80e] t[3y]|[79w]|[79w]|3|[79w]|[79w]|[4u]|[80ep]|[80e] p[4u]|[80e]|[80e] t[3y]|[79w]|[79w]|[3y]|[79w] o [79w] i[4u]|[80ep]|[80e] p[4u]|[80e]|[80e] t[3y]|[79w]|[79w]|[79w]"
    },
    {
    nome = "Young Girl A",
    velocidade = 0.12,
    notacao = "[qti][qti][qti][qti] [qti][qti][qti][qti]| [Wtu][Wtu][Wtu][Wtu] [Wtu][Wtu][Wtu][Wtu]| [euo] [euo] [euo]|[euo]|[euo] [euo] [euo] [wip] [wip] [wip] [wip] [8uo]| [qs] s s a s ds| [qs] s s a s ds| [0a] a a o a sa| [es] s s a s ds| [qs] s s a s ds| [qs] s s a s ds| [0a] a a o a sa| [es] s s a s ds| [ti] [ti] ssssso s ds [ti] [ti] ssssso s ds [uO] [uO] ssssso s ds [uo] [uo] sssdfg f ds [ti] [ti] ssssso s ds [ti] [ti] ssssso s ds [uO] [uO] ssssso s ds [uo] [uo] sssdfg f ds [ti] [ti] ssssso s ds [ti] [ti] ssssso s ds [uO] [uO] ssssso s ds [uo] [uo] sssdfg f ds [ti] [ti] ssssso s ds [ti] [ti] ssssso s ds [uO] [uO] ssssso s ds [uo] [uo] sssdfg f ds q|[ts]|[qs]|[to]| [qs]|[to]|[qs]|[td]| [0f]|[rg]|[0f]|[rd]| [es]|t|[eh]|t| [es]|t|[eh]|t| [es]|t|[es]|[to]| [0f]|[rg]|[0f]|[rd]| [es]|[es]|[es]| [4f] q 4 q [4d] q [4h] q [3f] 0 3 0 [3d] 0 [3h] 0 [6f] e 6 e [6d] e [6f] e [5d]|[wp]|[8p] w [ta]| [4a]s as as4as as| [3s]d sd sd3sd sd| [6d]f df df6df|p [5j]|h h [8f]|d s [4f] q 4 q [4d] q [4h] q [3f] 0 3 0 [3d] 0 [3h] 0 [6f] e 6 e [6d] e [6f] e [5d]|[wp]|[8p] w [ta]| [4a]sqa[4s] [qa]s4a[qs] [4a]sq [3s]d0s[3d] [0s]d3s[0d] [3s]d0 [6d]fed[6f] [ed]f6d[ef] 6 [ep] [5j]|h h [8f]|d s [qf]|f|[wd]|d h [ef]|f|[td]|d h [qf]|f|[wp] p p a [es] a p o p| [ti] [ti] ssssso s ds [ti] [ti] ssssso s ds [uO] [uO] ssssso s ds [uo] [uo] sssdfg f ds [ti] [ti] ssssso s ds [ti] [ti] ssssso s ds [uO] [uO] ssssso s ds [uo] [uo] sssdfg f ds q|[ts]|[qs]|[to]| [qs]|[to]|[qs]|[td]| [0f]|[rg]|[0f]|[rd]| [es]|t|[eh]|t| [es]|t|[eh]|t| [es]|t|[es]|[to]| [0f]|[rg]|[0f]|[rd]| [es]|[es]|[es]| [4f] q 4 q [4d] q [4h] q [3f] 0 3 0 [3d] 0 [3h] 0 [6f] e 6 e [6d] e [6f] e [5d]|[wp]|[8p] w [ta]| [4a]s as as4as as| [3s]d sd sd3sd sd| [6d]f df df6df|p [5j]|h h [8f]|d s [4f] q 4 q [4d] q [4h] q [3f] 0 3 0 [3d] 0 [3h] 0 [6f] e 6 e [6d] e [6f] e [5d]|[wp]|[8p] w [ta]| [4a]s as as4as as| [3s]d sd sd3sd sd| [6d]f df df6df|p [5j]|h h [8f]|d s|| SET TRANSPOSE TO -5 [4f] q 4 q [4d] q [4h] q [3f] 0 3 0 [3d] 0 [3h] 0 [6f] e 6 e [6d] e [6f] e [5d]|p|[8p]|a| [4a]s as as4as as| [3s]d sd sd3sd sd| [6d]f df df6df|p [5j]|h h [8f]|d s [4f] q 4 q [4d] q [4h] q [3f] 0 3 0 [3d] 0 [3h] 0 [6f] e 6 e [6d] e [6f] e [5d]|p|[8p]|a| [4a]s as as4as as| [3s]d sd sd3sd sd| [6d]f df df6df|p [5j]|h h [8f]|d s [qf]|f|[wd]|d h [ef]|f|[td]|d h [qf]|f|[wp] p p a [es] a p o p| [ij]|[ij]|[ij] h[ij]|l O j [Ol] [Oz] [OZ] zOl j [el] j e h [ej] he|h r f [rh] f [th] fth [ej] [ij]|[ij]|[ij] h[ij]|l u j [ul] [uz] [uZ] zul j [el] j e h [ej] he|l r j [rl] z [tZ] ztl [ej] [el] j[eh]|[ej]"
    },
    {
    nome = "It’s Been So Long – FNAF Song 2 (The Living Tombstone)",
    velocidade = 0.15,
    notacao = "[6f]|8 d [7f]|3 d [6d]|8 s [7d]|3 s [6s]|8 a [7p]|3 a [6s]|8 d [7a]|[3O]| [ep]ffffff [wd]|o|s tsd f sd[ys]p|sf i g f sd[yO] f g fd e s|y| sh 6 f d sh5 f d sj * h [*g]fsg9 fs|sf q g f sd0 f g fd 6 s| 66 6fffff d5 o|os 8sd f sd[7s]p|sf 6 g f sd7ddfg fd 8 s|7| sh 6 f d sh5 f d sj * h gfsg9 fs|sf 4 g f sd3 f g fd 6 s| 9| p [6s]|d a 7|p [8s] p Pp S* P P po 9 i|iiuq i u ty 6 t|7| p [6s]|d a 7|p [8s] p Pp S* P P po 9 i|iiuq i u ty 6 t|6 o o| [6p]sfp[8s]fpO[5o]ago[7a]gda [8s]fhs[0f]hds[9a]dha[0j]hgf [6p]sfp[8s]fpO[5o]ago[7a]gda [8s]fhs[0f]hds[9a]dha[%f]dsa [6p]sfp[8s]fpO[5o]ago[7a]gda [8s]fhs[0f]hds[9a]dhf[0l]kjf [6p]sfp[8s]fpO[5o]ago[7a]gda [8s]fhs[$f]hds[4a]|u| [ep]ffffffdw o|os tsd f sd[ys]p|sf i g f sdO f g fd e s|y| sh 6 f d sh5 f d sj * h [*g]fsg9 fs|sf q g f sd0 f g fd 6 s| 666 6 6fffff d5 o|os 8sd f sd[7s]p|sf 6 g f sd7ddfg fd 8 s|7| sh 6 f d sh5 f d sj * h gfsg9 fs|sf 4 g f sd3 f g fd 6 s|9| 66[6p]6 [6s]|d a 7|p [8s] p Pp S* P P po 9 i|iiuq i u ty 6 t|7| p [6s]|d a 7|p [8s] p Pp S* P P po 9 i|iiuq i u ty 6 t|9| [6e] t u [6e] t u| [^E] t u [^E] t o 8| [4i] p s i [%O] d| [5u] o s u [%y] t [6e] t u [6e] t u| [^E] t u [^E] t o 8| [4i] p s i [%O] d| [5o]po i u y t r t"
    },
    {
    nome = "Never Be Alone – FNAF Song 4",
    velocidade = 0.13,
    notacao = "6|p sdf[5d]|s|s [8h]|s f|s [9d]|p sdf 6|p sdf[5d]|s|s [4h]|s f|s [3d]|p O|p 6|p sdf[5d]|s|s [8h]|s f|s [9d]|p sdf 3|a O|d %|s a|s 4|a p|O 3| [6t]|t e|t [5t]|e e|t [8y]|t|9| [4t]|t e|t [6y]|t t|r 3|%| [6t]|t t|[5t]|e|t [8y]|t|2| [4t]|t e|t [6y]|t t|r 3|%| [4u]|u y|u [8u]|e| [6u]|u y|u [5u]|e| [4u]|u y|u [8Y]|u| 6|5|3| [4u]|u y|u [8u]|e| [6u]|u y|u [5u]|e| [4u]|u y|u [8Y]|u| 3|s a|s [%a]|d f| 6|e tyu[5y]|t|t [8o]|t u|t [9y]|e tyu [4y]|t|t [6e]|t @|t [3y]|t y|t [3y]|u i|u 6|e tyu[5y]|t|t [8o]|t u|t [9y]|e tyu [4y]|t|t [6e]|t y|t [3r]|r r|y [3r]|t| [6p]|p sdf[5d]|s|s [8h]|s f|s [9d]|p sdf 6|p sdf[5d]|s|s [4h]|s f|s [3d]|p O|p 6|p sdf[5d]|s|s [8h]|s f|s [9d]|p sdf 3|a O|d %|s a|s 4|a p|O 3|W e|W 6|t t|e [5t]|t e|e [8t]|y|t 9| 4|t t|e [6t]|y t|t [3r]|%| 6|t t|t [5t]|t e|e [8t]|y y|t 2| 4|t t|e [6t]|y t|t [3r]|%| [4u]|u y|u [8u]|e| [6u]|u y|u [5u]|e| [4u]|u y|u [8Y]|u| 6|5| [4u]|u y|u [8u]|e| [6u]|u y|u [5u]|e| [4u]|u y|u [8Y]|u| 3|s [%a]|d f| 6|e tyu[5y]|t|t [8o]|t u|t [9y]|e tyu [4y]|t|t [6e]|t|t [3y]|t y|t [3y]|u i|u 6|e tyu[5y]|t|t [8o]|t u|t [9y]|e tyu [4y]|t|t [6e]|t y|t [3r]|r r|y [3r]|t| [6p]|f f|d [5f]|p asd [8s]|o f|s [9h]|d f|s [6p]|s|s [5o]|a d|s 4|d f|h 3|f h|j [6j]hdfdp[5j]hdfdp [8s]|d f|p 2|p o|p [3a]|P a|d 7|s a|s 4|a p|O 0|D f|u [6e]|we5r|er [8t]rew|0 9|w e|w [6e]|we5r|er [4t]rew|W 3|y u| [6e]|we5r|er [8t]rew|0 9|w e|w [3W]|We%r|rt [4y]trtre[3r]tyu| 6|[6e] [6t]yu[5y]|t|t [8o]|[8t] [8u]|t [2y]|e tyu [4y]|[4t] 4|t [6e]|t|t [3y]|[3t] [3y]|t [%y]|u i|u 6|[6e] [6t]yu[5y]|t|t [8o]|[8t] [8u]|t [2y]|e tyu [4y]|[4t] 4|t [6e]|t y|t [3r]|[3r] [3r]|y r| 6|e tyu[5y]|t|t [8o]|t u|t [9y]|e tyu [4y]|t|t [6e]|t|t [3y]|t y|t [3y]|u i|u 6|e tyu[5y]|t|t [8o]|t u|t [9y]|e tyu [4y]|t|t [6e]|t y|t [3r]|r r|y [3r]|t| [6p]|sdf[5d]|s|s [8h]|s f|s [9d]|p sdf 6|p sdf[5d]|s|s [4h]|s f|s [3d]|p O|p 6|p sdf[5d]|s|s [8h]|s f|s [9d]|p sdf 3|a [3O]|d %|s [3a]|s 4|a [4p]|O 3"
    },
}

-- ============== FUNÇÕES DE DATASTORE ==============

local function salvarMusicas()
    if not dataStore then return false end
    
    local success, err = pcall(function()
        local dados = {}
        for i, musica in ipairs(MUSICAS) do
            dados[i] = {
                nome = musica.nome,
                velocidade = musica.velocidade,
                notacao = musica.notacao
            }
        end
        dataStore:SetAsync("musicas_" .. player.UserId, game:GetService("HttpService"):JSONEncode(dados))
    end)
    
    return success
end

local function carregarMusicas()
    if not dataStore then return false end
    
    local success, dados = pcall(function()
        return dataStore:GetAsync("musicas_" .. player.UserId)
    end)
    
    if success and dados then
        local musicasCarregadas = {}
        pcall(function()
            musicasCarregadas = game:GetService("HttpService"):JSONDecode(dados)
        end)
        
        if #musicasCarregadas > 0 then
            MUSICAS = musicasCarregadas
            return true
        end
    end
    
    return false
end

-- Carregar músicas ao iniciar
carregarMusicas()

-- ============== FUNÇÕES DE PIANO ==============

local function pressKey(key, withShift)
    local keyCode = Enum.KeyCode[key]
    if not keyCode then return end
    
    if withShift then
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.LeftShift, false, game)
        task.wait(0.01)
    end
    
    VirtualInputManager:SendKeyEvent(true, keyCode, false, game)
    task.wait(HOLD_TIME)
    VirtualInputManager:SendKeyEvent(false, keyCode, false, game)
    
    if withShift then
        task.wait(0.01)
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.LeftShift, false, game)
    end
end

local function playNote(note)
    if not note or #note == 0 then return end
    local isUpperCase = note:match("%u") ~= nil
    local noteLower = note:lower()
    if noteMap[noteLower] then
        pressKey(noteMap[noteLower], isUpperCase)
    end
end

local function playChord(chord)
    if not chord or #chord == 0 then return end
    local notes = {}
    for c in chord:gmatch(".") do
        if c:match("[%w]") then
            table.insert(notes, c)
        end
    end
    
    for _, note in ipairs(notes) do
        local isUpperCase = note:match("%u") ~= nil
        local noteLower = note:lower()
        if noteMap[noteLower] then
            local keyCode = Enum.KeyCode[noteMap[noteLower]]
            if isUpperCase then
                VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.LeftShift, false, game)
                task.wait(0.01)
            end
            VirtualInputManager:SendKeyEvent(true, keyCode, false, game)
        end
    end
    
    task.wait(HOLD_TIME)
    
    for _, note in ipairs(notes) do
        local isUpperCase = note:match("%u") ~= nil
        local noteLower = note:lower()
        if noteMap[noteLower] then
            local keyCode = Enum.KeyCode[noteMap[noteLower]]
            VirtualInputManager:SendKeyEvent(false, keyCode, false, game)
            if isUpperCase then
                task.wait(0.01)
                VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.LeftShift, false, game)
            end
        end
    end
end

local function playMusic(notation)
    local i = 1
    while i <= #notation and not shouldStop do
        local char = notation:sub(i, i)
        
        if char == "[" then
            local endPos = notation:find("]", i)
            if endPos then
                local chord = notation:sub(i + 1, endPos - 1)
                playChord(chord)
                i = endPos + 1
                task.wait(currentTempo)
            else
                i = i + 1
            end
        elseif char:match("[%w]") then
            playNote(char)
            task.wait(currentTempo)
            i = i + 1
        elseif char == "|" then
            task.wait(currentTempo * 1.5)
            i = i + 1
        else
            i = i + 1
        end
    end
end

local function playRandomMusic()
    while not shouldStop do
        currentMusicIndex = math.random(1, #MUSICAS)
        local musica = MUSICAS[currentMusicIndex]
        currentTempo = musica.velocidade or 0.2
        
        playMusic(musica.notacao or "")
        
        if not shouldStop then
            task.wait(PAUSA_ENTRE_MUSICAS)
        end
    end
end

local function playSingleMusic(index)
    if MUSICAS[index] then
        local musica = MUSICAS[index]
        currentTempo = musica.velocidade or 0.2
        currentMusicIndex = index
        playMusic(musica.notacao or "")
    end
end

local function nextMusic()
    currentMusicIndex = currentMusicIndex + 1
    if currentMusicIndex > #MUSICAS then
        currentMusicIndex = 1
    end
end

local function previousMusic()
    currentMusicIndex = currentMusicIndex - 1
    if currentMusicIndex < 1 then
        currentMusicIndex = #MUSICAS
    end
end

-- ============== CRIAR INTERFACE ==============

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "PianoPlayerGUI"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

-- Frame Principal
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 500, 0, 500)
mainFrame.Position = UDim2.new(0.5, -250, 0.5, -250)
mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = mainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(60, 60, 80)
mainStroke.Thickness = 2
mainStroke.Parent = mainFrame

-- Header
local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 50)
header.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
header.BorderSizePixel = 0
header.Parent = mainFrame

local headerCorner = Instance.new("UICorner")
headerCorner.CornerRadius = UDim.new(0, 12)
headerCorner.Parent = header

local title = Instance.new("TextLabel")
title.Name = "Title"
title.Size = UDim2.new(1, -100, 1, 0)
title.Position = UDim2.new(0, 15, 0, 0)
title.BackgroundTransparency = 1
title.Text = "🎹 Piano Player v2.0 - IG: @eo_souzz4d_"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 20
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

-- Botão Fechar
local closeButton = Instance.new("TextButton")
closeButton.Name = "CloseButton"
closeButton.Size = UDim2.new(0, 40, 0, 40)
closeButton.Position = UDim2.new(1, -45, 0, 5)
closeButton.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
closeButton.Text = "✕"
closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
closeButton.Font = Enum.Font.GothamBold
closeButton.TextSize = 18
closeButton.BorderSizePixel = 0
closeButton.Parent = header

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 8)
closeCorner.Parent = closeButton

-- Sistema de Tabs
local tabBar = Instance.new("Frame")
tabBar.Name = "TabBar"
tabBar.Size = UDim2.new(1, 0, 0, 45)
tabBar.Position = UDim2.new(0, 0, 0, 50)
tabBar.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
tabBar.BorderSizePixel = 0
tabBar.Parent = mainFrame

local tabButtons = {}
local tabNames = {"Lista", "Criar", "Controle"}
local currentTab = 1

for i, tabName in ipairs(tabNames) do
    local tabButton = Instance.new("TextButton")
    tabButton.Name = "Tab" .. i
    tabButton.Size = UDim2.new(0.33, -5, 1, -10)
    tabButton.Position = UDim2.new((i-1) * 0.33, 2.5, 0, 5)
    tabButton.BackgroundColor3 = i == 1 and Color3.fromRGB(70, 130, 255) or Color3.fromRGB(45, 45, 65)
    tabButton.Text = tabName
    tabButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    tabButton.Font = Enum.Font.GothamBold
    tabButton.TextSize = 14
    tabButton.BorderSizePixel = 0
    tabButton.Parent = tabBar
    
    local tabCorner = Instance.new("UICorner")
    tabCorner.CornerRadius = UDim.new(0, 8)
    tabCorner.Parent = tabButton
    
    table.insert(tabButtons, tabButton)
end

-- Container das Tabs
local contentFrame = Instance.new("Frame")
contentFrame.Name = "ContentFrame"
contentFrame.Size = UDim2.new(1, -20, 1, -115)
contentFrame.Position = UDim2.new(0, 10, 0, 105)
contentFrame.BackgroundTransparency = 1
contentFrame.Parent = mainFrame

-- TAB 1: Lista de Músicas
local listTab = Instance.new("ScrollingFrame")
listTab.Name = "ListTab"
listTab.Size = UDim2.new(1, 0, 1, 0)
listTab.BackgroundTransparency = 1
listTab.BorderSizePixel = 0
listTab.ScrollBarThickness = 6
listTab.ScrollBarImageColor3 = Color3.fromRGB(70, 130, 255)
listTab.CanvasSize = UDim2.new(0, 0, 0, 0)
listTab.Visible = true
listTab.Parent = contentFrame

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 8)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = listTab

-- TAB 2: Criar/Editar Música
local createTab = Instance.new("Frame")
createTab.Name = "CreateTab"
createTab.Size = UDim2.new(1, 0, 1, 0)
createTab.BackgroundTransparency = 1
createTab.Visible = false
createTab.Parent = contentFrame

local createScroll = Instance.new("ScrollingFrame")
createScroll.Size = UDim2.new(1, 0, 1, 0)
createScroll.BackgroundTransparency = 1
createScroll.BorderSizePixel = 0
createScroll.ScrollBarThickness = 6
createScroll.ScrollBarImageColor3 = Color3.fromRGB(70, 130, 255)
createScroll.CanvasSize = UDim2.new(0, 0, 0, 450)
createScroll.Parent = createTab

-- Status de Edição
local editStatusLabel = Instance.new("TextLabel")
editStatusLabel.Size = UDim2.new(1, 0, 0, 20)
editStatusLabel.Position = UDim2.new(0, 0, 0, 0)
editStatusLabel.BackgroundTransparency = 1
editStatusLabel.Text = "📝 Modo: CRIAR NOVA MÚSICA"
editStatusLabel.TextColor3 = Color3.fromRGB(100, 200, 255)
editStatusLabel.Font = Enum.Font.GothamBold
editStatusLabel.TextSize = 12
editStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
editStatusLabel.Parent = createScroll

-- Nome da música
local nameLabel = Instance.new("TextLabel")
nameLabel.Size = UDim2.new(1, 0, 0, 25)
nameLabel.Position = UDim2.new(0, 0, 0, 30)
nameLabel.BackgroundTransparency = 1
nameLabel.Text = "Nome da Música:"
nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
nameLabel.Font = Enum.Font.GothamBold
nameLabel.TextSize = 14
nameLabel.TextXAlignment = Enum.TextXAlignment.Left
nameLabel.Parent = createScroll

local nameInput = Instance.new("TextBox")
nameInput.Size = UDim2.new(1, 0, 0, 35)
nameInput.Position = UDim2.new(0, 0, 0, 60)
nameInput.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
nameInput.Text = ""
nameInput.PlaceholderText = "Digite o nome..."
nameInput.TextColor3 = Color3.fromRGB(255, 255, 255)
nameInput.PlaceholderColor3 = Color3.fromRGB(150, 150, 150)
nameInput.Font = Enum.Font.Gotham
nameInput.TextSize = 14
nameInput.BorderSizePixel = 0
nameInput.Parent = createScroll

local nameCorner = Instance.new("UICorner")
nameCorner.CornerRadius = UDim.new(0, 6)
nameCorner.Parent = nameInput

-- Velocidade
local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(1, 0, 0, 25)
speedLabel.Position = UDim2.new(0, 0, 0, 105)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = "Velocidade (0.10 - 1.00):"
speedLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
speedLabel.Font = Enum.Font.GothamBold
speedLabel.TextSize = 14
speedLabel.TextXAlignment = Enum.TextXAlignment.Left
speedLabel.Parent = createScroll

local speedInput = Instance.new("TextBox")
speedInput.Size = UDim2.new(1, 0, 0, 35)
speedInput.Position = UDim2.new(0, 0, 0, 135)
speedInput.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
speedInput.Text = "0.15"
speedInput.TextColor3 = Color3.fromRGB(255, 255, 255)
speedInput.Font = Enum.Font.Gotham
speedInput.TextSize = 14
speedInput.BorderSizePixel = 0
speedInput.Parent = createScroll

local speedCorner = Instance.new("UICorner")
speedCorner.CornerRadius = UDim.new(0, 6)
speedCorner.Parent = speedInput

-- Notação
local notationLabel = Instance.new("TextLabel")
notationLabel.Size = UDim2.new(1, 0, 0, 25)
notationLabel.Position = UDim2.new(0, 0, 0, 180)
notationLabel.BackgroundTransparency = 1
notationLabel.Text = "Notação Musical:"
notationLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
notationLabel.Font = Enum.Font.GothamBold
notationLabel.TextSize = 14
notationLabel.TextXAlignment = Enum.TextXAlignment.Left
notationLabel.Parent = createScroll

local notationInput = Instance.new("TextBox")
notationInput.Size = UDim2.new(1, 0, 0, 120)
notationInput.Position = UDim2.new(0, 0, 0, 210)
notationInput.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
notationInput.Text = ""
notationInput.PlaceholderText = "Cole a notação aqui..."
notationInput.TextColor3 = Color3.fromRGB(255, 255, 255)
notationInput.PlaceholderColor3 = Color3.fromRGB(150, 150, 150)
notationInput.Font = Enum.Font.Gotham
notationInput.TextSize = 12
notationInput.TextWrapped = true
notationInput.MultiLine = true
notationInput.ClearTextOnFocus = false
notationInput.BorderSizePixel = 0
notationInput.Parent = createScroll

local notationCorner = Instance.new("UICorner")
notationCorner.CornerRadius = UDim.new(0, 6)
notationCorner.Parent = notationInput

-- Botões de Ação
local actionButtonsFrame = Instance.new("Frame")
actionButtonsFrame.Size = UDim2.new(1, 0, 0, 90)
actionButtonsFrame.Position = UDim2.new(0, 0, 0, 340)
actionButtonsFrame.BackgroundTransparency = 1
actionButtonsFrame.Parent = createScroll

-- Botão Adicionar/Salvar
local addButton = Instance.new("TextButton")
addButton.Size = UDim2.new(1, 0, 0, 40)
addButton.Position = UDim2.new(0, 0, 0, 0)
addButton.BackgroundColor3 = Color3.fromRGB(50, 200, 100)
addButton.Text = "➕ Adicionar Música"
addButton.TextColor3 = Color3.fromRGB(255, 255, 255)
addButton.Font = Enum.Font.GothamBold
addButton.TextSize = 16
addButton.BorderSizePixel = 0
addButton.Parent = actionButtonsFrame

local addCorner = Instance.new("UICorner")
addCorner.CornerRadius = UDim.new(0, 8)
addCorner.Parent = addButton

-- Botão Cancelar Edição
local cancelEditButton = Instance.new("TextButton")
cancelEditButton.Size = UDim2.new(1, 0, 0, 40)
cancelEditButton.Position = UDim2.new(0, 0, 0, 50)
cancelEditButton.BackgroundColor3 = Color3.fromRGB(150, 150, 150)
cancelEditButton.Text = "❌ Cancelar"
cancelEditButton.TextColor3 = Color3.fromRGB(255, 255, 255)
cancelEditButton.Font = Enum.Font.GothamBold
cancelEditButton.TextSize = 16
cancelEditButton.BorderSizePixel = 0
cancelEditButton.Visible = false
cancelEditButton.Parent = actionButtonsFrame

local cancelCorner = Instance.new("UICorner")
cancelCorner.CornerRadius = UDim.new(0, 8)
cancelCorner.Parent = cancelEditButton

-- TAB 3: Controle
local controlTab = Instance.new("Frame")
controlTab.Name = "ControlTab"
controlTab.Size = UDim2.new(1, 0, 1, 0)
controlTab.BackgroundTransparency = 1
controlTab.Visible = false
controlTab.Parent = contentFrame

-- Status da Música
local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, 0, 0, 30)
statusLabel.Position = UDim2.new(0, 0, 0, 10)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "🎵 Aguardando..."
statusLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
statusLabel.Font = Enum.Font.GothamBold
statusLabel.TextSize = 16
statusLabel.Parent = controlTab

-- Info da Música
local infoLabel = Instance.new("TextLabel")
infoLabel.Size = UDim2.new(1, 0, 0, 25)
infoLabel.Position = UDim2.new(0, 0, 0, 45)
infoLabel.BackgroundTransparency = 1
infoLabel.Text = "Nenhuma música selecionada"
infoLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
infoLabel.Font = Enum.Font.Gotham
infoLabel.TextSize = 13
infoLabel.Parent = controlTab

-- Controles de Navegação
local navFrame = Instance.new("Frame")
navFrame.Size = UDim2.new(1, 0, 0, 50)
navFrame.Position = UDim2.new(0, 0, 0, 85)
navFrame.BackgroundTransparency = 1
navFrame.Parent = controlTab

local prevButton = Instance.new("TextButton")
prevButton.Size = UDim2.new(0.3, -5, 1, 0)
prevButton.Position = UDim2.new(0, 0, 0, 0)
prevButton.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
prevButton.Text = "◀"
prevButton.TextColor3 = Color3.fromRGB(255, 255, 255)
prevButton.Font = Enum.Font.GothamBold
prevButton.TextSize = 20
prevButton.BorderSizePixel = 0
prevButton.Parent = navFrame

local prevCorner = Instance.new("UICorner")
prevCorner.CornerRadius = UDim.new(0, 8)
prevCorner.Parent = prevButton

local musicIndexLabel = Instance.new("TextLabel")
musicIndexLabel.Size = UDim2.new(0.4, -10, 1, 0)
musicIndexLabel.Position = UDim2.new(0.3, 5, 0, 0)
musicIndexLabel.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
musicIndexLabel.Text = "1 / " .. #MUSICAS
musicIndexLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
musicIndexLabel.Font = Enum.Font.GothamBold
musicIndexLabel.TextSize = 18
musicIndexLabel.BorderSizePixel = 0
musicIndexLabel.Parent = navFrame

local indexCorner = Instance.new("UICorner")
indexCorner.CornerRadius = UDim.new(0, 8)
indexCorner.Parent = musicIndexLabel

local nextButton = Instance.new("TextButton")
nextButton.Size = UDim2.new(0.3, -5, 1, 0)
nextButton.Position = UDim2.new(0.7, 5, 0, 0)
nextButton.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
nextButton.Text = "▶"
nextButton.TextColor3 = Color3.fromRGB(255, 255, 255)
nextButton.Font = Enum.Font.GothamBold
nextButton.TextSize = 20
nextButton.BorderSizePixel = 0
nextButton.Parent = navFrame

local nextCorner = Instance.new("UICorner")
nextCorner.CornerRadius = UDim.new(0, 8)
nextCorner.Parent = nextButton

-- Botões de Controle
local controlButtons = Instance.new("Frame")
controlButtons.Size = UDim2.new(1, 0, 0, 120)
controlButtons.Position = UDim2.new(0, 0, 0, 150)
controlButtons.BackgroundTransparency = 1
controlButtons.Parent = controlTab

local playButton = Instance.new("TextButton")
playButton.Size = UDim2.new(0.48, 0, 0, 50)
playButton.Position = UDim2.new(0, 0, 0, 0)
playButton.BackgroundColor3 = Color3.fromRGB(50, 200, 100)
playButton.Text = "▶ Tocar"
playButton.TextColor3 = Color3.fromRGB(255, 255, 255)
playButton.Font = Enum.Font.GothamBold
playButton.TextSize = 16
playButton.BorderSizePixel = 0
playButton.Parent = controlButtons

local playCorner = Instance.new("UICorner")
playCorner.CornerRadius = UDim.new(0, 8)
playCorner.Parent = playButton

local stopButton = Instance.new("TextButton")
stopButton.Size = UDim2.new(0.48, 0, 0, 50)
stopButton.Position = UDim2.new(0.52, 0, 0, 0)
stopButton.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
stopButton.Text = "⏹ Parar"
stopButton.TextColor3 = Color3.fromRGB(255, 255, 255)
stopButton.Font = Enum.Font.GothamBold
stopButton.TextSize = 16
stopButton.BorderSizePixel = 0
stopButton.Parent = controlButtons

local stopCorner = Instance.new("UICorner")
stopCorner.CornerRadius = UDim.new(0, 8)
stopCorner.Parent = stopButton

local randomButton = Instance.new("TextButton")
randomButton.Size = UDim2.new(1, 0, 0, 50)
randomButton.Position = UDim2.new(0, 0, 0, 60)
randomButton.BackgroundColor3 = Color3.fromRGB(255, 150, 50)
randomButton.Text = "🔀 Modo Aleatório"
randomButton.TextColor3 = Color3.fromRGB(255, 255, 255)
randomButton.Font = Enum.Font.GothamBold
randomButton.TextSize = 16
randomButton.BorderSizePixel = 0
randomButton.Parent = controlButtons

local randomCorner = Instance.new("UICorner")
randomCorner.CornerRadius = UDim.new(0, 8)
randomCorner.Parent = randomButton

-- ============== FUNÇÕES DA INTERFACE ==============

local function cancelEdit()
    editingMusicIndex = nil
    nameInput.Text = ""
    speedInput.Text = "0.15"
    notationInput.Text = ""
    editStatusLabel.Text = "📝 Modo: CRIAR NOVA MÚSICA"
    editStatusLabel.TextColor3 = Color3.fromRGB(100, 200, 255)
    addButton.Text = "➕ Adicionar Música"
    addButton.BackgroundColor3 = Color3.fromRGB(50, 200, 100)
    cancelEditButton.Visible = false
end

local function updateMusicList()
    for _, child in ipairs(listTab:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end
    
    for i, musica in ipairs(MUSICAS) do
        local musicFrame = Instance.new("Frame")
        musicFrame.Size = UDim2.new(1, -10, 0, 75)
        musicFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
        musicFrame.BorderSizePixel = 0
        musicFrame.Parent = listTab
        
        local musicCorner = Instance.new("UICorner")
        musicCorner.CornerRadius = UDim.new(0, 8)
        musicCorner.Parent = musicFrame
        
        local musicName = Instance.new("TextLabel")
        musicName.Size = UDim2.new(0.5, 0, 0, 25)
        musicName.Position = UDim2.new(0, 10, 0, 5)
        musicName.BackgroundTransparency = 1
        musicName.Text = musica.nome
        musicName.TextColor3 = Color3.fromRGB(255, 255, 255)
        musicName.Font = Enum.Font.GothamBold
        musicName.TextSize = 14
        musicName.TextXAlignment = Enum.TextXAlignment.Left
        musicName.Parent = musicFrame
        
        local musicSpeed = Instance.new("TextLabel")
        musicSpeed.Size = UDim2.new(0.5, 0, 0, 20)
        musicSpeed.Position = UDim2.new(0, 10, 0, 30)
        musicSpeed.BackgroundTransparency = 1
        musicSpeed.Text = "Velocidade: " .. tostring(musica.velocidade)
        musicSpeed.TextColor3 = Color3.fromRGB(180, 180, 180)
        musicSpeed.Font = Enum.Font.Gotham
        musicSpeed.TextSize = 12
        musicSpeed.TextXAlignment = Enum.TextXAlignment.Left
        musicSpeed.Parent = musicFrame
        
        local musicNotation = Instance.new("TextLabel")
        musicNotation.Size = UDim2.new(0.5, 0, 0, 20)
        musicNotation.Position = UDim2.new(0, 10, 0, 50)
        musicNotation.BackgroundTransparency = 1
        musicNotation.Text = "Notação: " .. string.sub(musica.notacao, 1, 30) .. "..."
        musicNotation.TextColor3 = Color3.fromRGB(150, 150, 150)
        musicNotation.Font = Enum.Font.Gotham
        musicNotation.TextSize = 10
        musicNotation.TextXAlignment = Enum.TextXAlignment.Left
        musicNotation.Parent = musicFrame
        
        -- Botão Selecionar
        local selectButton = Instance.new("TextButton")
        selectButton.Size = UDim2.new(0, 70, 0, 35)
        selectButton.Position = UDim2.new(1, -220, 0.5, -17.5)
        selectButton.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
        selectButton.Text = "Selecionar"
        selectButton.TextColor3 = Color3.fromRGB(255, 255, 255)
        selectButton.Font = Enum.Font.GothamBold
        selectButton.TextSize = 11
        selectButton.BorderSizePixel = 0
        selectButton.Parent = musicFrame
        
        local selectCorner = Instance.new("UICorner")
        selectCorner.CornerRadius = UDim.new(0, 6)
        selectCorner.Parent = selectButton
        
        selectButton.MouseButton1Click:Connect(function()
            currentMusicIndex = i
            musicIndexLabel.Text = i .. " / " .. #MUSICAS
            infoLabel.Text = musica.nome .. " - Velocidade: " .. musica.velocidade
            statusLabel.Text = "🎵 Música selecionada: " .. musica.nome
            
            local tween = TweenService:Create(selectButton, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(50, 200, 100)})
            tween:Play()
            task.wait(0.2)
            tween = TweenService:Create(selectButton, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(70, 130, 255)})
            tween:Play()
        end)
        
        -- Botão Editar
        local editButton = Instance.new("TextButton")
        editButton.Size = UDim2.new(0, 70, 0, 35)
        editButton.Position = UDim2.new(1, -140, 0.5, -17.5)
        editButton.BackgroundColor3 = Color3.fromRGB(100, 150, 255)
        editButton.Text = "✏️ Editar"
        editButton.TextColor3 = Color3.fromRGB(255, 255, 255)
        editButton.Font = Enum.Font.GothamBold
        editButton.TextSize = 11
        editButton.BorderSizePixel = 0
        editButton.Parent = musicFrame
        
        local editCorner = Instance.new("UICorner")
        editCorner.CornerRadius = UDim.new(0, 6)
        editCorner.Parent = editButton
        
        editButton.MouseButton1Click:Connect(function()
            editingMusicIndex = i
            nameInput.Text = musica.nome
            speedInput.Text = tostring(musica.velocidade)
            notationInput.Text = musica.notacao
            editStatusLabel.Text = "✏️ Modo: EDITANDO MÚSICA #" .. i
            editStatusLabel.TextColor3 = Color3.fromRGB(255, 200, 100)
            addButton.Text = "💾 Salvar Alterações"
            addButton.BackgroundColor3 = Color3.fromRGB(100, 150, 255)
            cancelEditButton.Visible = true
            
            switchTab(2)
            createScroll:CanvasPosition(Vector2.new(0, 0))
        end)
        
        -- Botão Deletar
        local deleteButton = Instance.new("TextButton")
        deleteButton.Size = UDim2.new(0, 70, 0, 35)
        deleteButton.Position = UDim2.new(1, -60, 0.5, -17.5)
        deleteButton.BackgroundColor3 = Color3.fromRGB(255, 100, 100)
        deleteButton.Text = "🗑️ Deletar"
        deleteButton.TextColor3 = Color3.fromRGB(255, 255, 255)
        deleteButton.Font = Enum.Font.GothamBold
        deleteButton.TextSize = 11
        deleteButton.BorderSizePixel = 0
        deleteButton.Parent = musicFrame
        
        local deleteCorner = Instance.new("UICorner")
        deleteCorner.CornerRadius = UDim.new(0, 6)
        deleteCorner.Parent = deleteButton
        
        deleteButton.MouseButton1Click:Connect(function()
            -- Confirmação
            local confirmFrame = Instance.new("Frame")
            confirmFrame.Size = UDim2.new(1, 0, 1, 0)
            confirmFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            confirmFrame.BackgroundTransparency = 0.5
            confirmFrame.BorderSizePixel = 0
            confirmFrame.Parent = screenGui
            confirmFrame.ZIndex = 999
            
            local confirmBox = Instance.new("Frame")
            confirmBox.Size = UDim2.new(0, 300, 0, 150)
            confirmBox.Position = UDim2.new(0.5, -150, 0.5, -75)
            confirmBox.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
            confirmBox.BorderSizePixel = 0
            confirmBox.ZIndex = 1000
            confirmBox.Parent = confirmFrame
            
            local confirmCorner = Instance.new("UICorner")
            confirmCorner.CornerRadius = UDim.new(0, 12)
            confirmCorner.Parent = confirmBox
            
            local confirmText = Instance.new("TextLabel")
            confirmText.Size = UDim2.new(1, -20, 0, 50)
            confirmText.Position = UDim2.new(0, 10, 0, 15)
            confirmText.BackgroundTransparency = 1
            confirmText.Text = "Tem certeza que deseja deletar?\n" .. musica.nome
            confirmText.TextColor3 = Color3.fromRGB(255, 255, 255)
            confirmText.Font = Enum.Font.Gotham
            confirmText.TextSize = 13
            confirmText.TextWrapped = true
            confirmText.Parent = confirmBox
            
            local confirmYesButton = Instance.new("TextButton")
            confirmYesButton.Size = UDim2.new(0.45, 0, 0, 35)
            confirmYesButton.Position = UDim2.new(0.05, 0, 1, -40)
            confirmYesButton.BackgroundColor3 = Color3.fromRGB(255, 100, 100)
            confirmYesButton.Text = "Sim, Deletar"
            confirmYesButton.TextColor3 = Color3.fromRGB(255, 255, 255)
            confirmYesButton.Font = Enum.Font.GothamBold
            confirmYesButton.TextSize = 12
            confirmYesButton.BorderSizePixel = 0
            confirmYesButton.ZIndex = 1001
            confirmYesButton.Parent = confirmBox
            
            local confirmYesCorner = Instance.new("UICorner")
            confirmYesCorner.CornerRadius = UDim.new(0, 6)
            confirmYesCorner.Parent = confirmYesButton
            
            local confirmNoButton = Instance.new("TextButton")
            confirmNoButton.Size = UDim2.new(0.45, 0, 0, 35)
            confirmNoButton.Position = UDim2.new(0.5, 0, 1, -40)
            confirmNoButton.BackgroundColor3 = Color3.fromRGB(100, 100, 150)
            confirmNoButton.Text = "Cancelar"
            confirmNoButton.TextColor3 = Color3.fromRGB(255, 255, 255)
            confirmNoButton.Font = Enum.Font.GothamBold
            confirmNoButton.TextSize = 12
            confirmNoButton.BorderSizePixel = 0
            confirmNoButton.ZIndex = 1001
            confirmNoButton.Parent = confirmBox
            
            local confirmNoCorner = Instance.new("UICorner")
            confirmNoCorner.CornerRadius = UDim.new(0, 6)
            confirmNoCorner.Parent = confirmNoButton
            
            confirmYesButton.MouseButton1Click:Connect(function()
                table.remove(MUSICAS, i)
                salvarMusicas()
                updateMusicList()
                musicIndexLabel.Text = currentMusicIndex .. " / " .. #MUSICAS
                statusLabel.Text = "🗑️ Música deletada!"
                confirmFrame:Destroy()
            end)
            
            confirmNoButton.MouseButton1Click:Connect(function()
                confirmFrame:Destroy()
            end)
        end)
    end
    
    listTab.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y + 10)
end

local function switchTab(tabIndex)
    currentTab = tabIndex
    
    listTab.Visible = (tabIndex == 1)
    createTab.Visible = (tabIndex == 2)
    controlTab.Visible = (tabIndex == 3)
    
    for i, button in ipairs(tabButtons) do
        local color = (i == tabIndex) and Color3.fromRGB(70, 130, 255) or Color3.fromRGB(45, 45, 65)
        TweenService:Create(button, TweenInfo.new(0.2), {BackgroundColor3 = color}):Play()
    end
end

-- ============== EVENTOS ==============

-- Eventos dos Tabs
for i, button in ipairs(tabButtons) do
    button.MouseButton1Click:Connect(function()
        switchTab(i)
    end)
end

-- Evento do Botão Adicionar/Salvar
addButton.MouseButton1Click:Connect(function()
    local nome = nameInput.Text
    local velocidadeText = speedInput.Text
    local notacao = notationInput.Text
    
    if nome == "" or notacao == "" then
        statusLabel.Text = "❌ Preencha nome e notação!"
        statusLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
        task.wait(2)
        statusLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        return
    end
    
    local velocidade = tonumber(velocidadeText) or 0.15
    if velocidade < 0.1 then velocidade = 0.1 end
    if velocidade > 1.0 then velocidade = 1.0 end
    
    if editingMusicIndex then
        -- Modo Edição
        MUSICAS[editingMusicIndex].nome = nome
        MUSICAS[editingMusicIndex].velocidade = velocidade
        MUSICAS[editingMusicIndex].notacao = notacao
        
        statusLabel.Text = "✏️ Música atualizada: " .. nome
        statusLabel.TextColor3 = Color3.fromRGB(100, 200, 255)
        
        cancelEdit()
    else
        -- Modo Criação
        table.insert(MUSICAS, {
            nome = nome,
            velocidade = velocidade,
            notacao = notacao
        })
        
        statusLabel.Text = "✅ Música adicionada: " .. nome
        statusLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
        
        nameInput.Text = ""
        speedInput.Text = "0.15"
        notationInput.Text = ""
    end
    
    salvarMusicas()
    updateMusicList()
    musicIndexLabel.Text = currentMusicIndex .. " / " .. #MUSICAS
    
    local tween = TweenService:Create(addButton, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(100, 255, 150)})
    tween:Play()
    task.wait(0.2)
    tween = TweenService:Create(addButton, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(50, 200, 100)})
    tween:Play()
    
    task.wait(2)
    statusLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
end)

-- Botão Cancelar Edição
cancelEditButton.MouseButton1Click:Connect(function()
    cancelEdit()
end)

-- Eventos dos Botões de Controle
playButton.MouseButton1Click:Connect(function()
    if isPlaying then return end
    
    shouldStop = false
    isPlaying = true
    
    if playMode == "random" then
        statusLabel.Text = "🔀 Modo Aleatório Ativo"
        task.spawn(playRandomMusic)
    else
        local musica = MUSICAS[currentMusicIndex]
        if musica then
            statusLabel.Text = "▶ Tocando: " .. musica.nome
            infoLabel.Text = musica.nome .. " - Velocidade: " .. musica.velocidade
            task.spawn(function()
                playSingleMusic(currentMusicIndex)
                if not shouldStop then
                    isPlaying = false
                    statusLabel.Text = "✅ Música finalizada"
                end
            end)
        end
    end
    
    TweenService:Create(playButton, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(100, 255, 150)}):Play()
end)

stopButton.MouseButton1Click:Connect(function()
    shouldStop = true
    isPlaying = false
    statusLabel.Text = "⏹ Parado"
    
    TweenService:Create(stopButton, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(255, 100, 100)}):Play()
    task.wait(0.2)
    TweenService:Create(stopButton, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(220, 50, 50)}):Play()
    TweenService:Create(playButton, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(50, 200, 100)}):Play()
end)

randomButton.MouseButton1Click:Connect(function()
    if playMode == "random" then
        playMode = "single"
        randomButton.Text = "🎵 Modo Individual"
        randomButton.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
    else
        playMode = "random"
        randomButton.Text = "🔀 Modo Aleatório"
        randomButton.BackgroundColor3 = Color3.fromRGB(255, 150, 50)
    end
    
    if isPlaying then
        shouldStop = true
        task.wait(0.5)
        shouldStop = false
        isPlaying = true
        
        if playMode == "random" then
            task.spawn(playRandomMusic)
        end
    end
end)

prevButton.MouseButton1Click:Connect(function()
    if #MUSICAS == 0 then return end
    previousMusic()
    musicIndexLabel.Text = currentMusicIndex .. " / " .. #MUSICAS
    local musica = MUSICAS[currentMusicIndex]
    if musica then
        infoLabel.Text = musica.nome .. " - Velocidade: " .. musica.velocidade
        statusLabel.Text = "◀ Música anterior: " .. musica.nome
    end
    
    TweenService:Create(prevButton, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(100, 100, 150)}):Play()
    task.wait(0.1)
    TweenService:Create(prevButton, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(60, 60, 80)}):Play()
end)

nextButton.MouseButton1Click:Connect(function()
    if #MUSICAS == 0 then return end
    nextMusic()
    musicIndexLabel.Text = currentMusicIndex .. " / " .. #MUSICAS
    local musica = MUSICAS[currentMusicIndex]
    if musica then
        infoLabel.Text = musica.nome .. " - Velocidade: " .. musica.velocidade
        statusLabel.Text = "▶ Próxima música: " .. musica.nome
    end
    
    TweenService:Create(nextButton, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(100, 100, 150)}):Play()
    task.wait(0.1)
    TweenService:Create(nextButton, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(60, 60, 80)}):Play()
end)

-- Fechar GUI
closeButton.MouseButton1Click:Connect(function()
    shouldStop = true
    isPlaying = false
    
    local tween = TweenService:Create(mainFrame, TweenInfo.new(0.3), {
        Size = UDim2.new(0, 0, 0, 0),
        Position = UDim2.new(0.5, 0, 0.5, 0)
    })
    tween:Play()
    tween.Completed:Wait()
    screenGui:Destroy()
end)

-- Arrastar GUI
local dragging = false
local dragInput, mousePos, framePos

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        mousePos = input.Position
        framePos = mainFrame.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - mousePos
        local newPos = UDim2.new(
            framePos.X.Scale,
            framePos.X.Offset + delta.X,
            framePos.Y.Scale,
            framePos.Y.Offset + delta.Y
        )
        TweenService:Create(mainFrame, TweenInfo.new(0.1), {Position = newPos}):Play()
    end
end)

-- Controles por Teclado
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    if input.KeyCode == Enum.KeyCode.Up then
        shouldStop = true
        isPlaying = false
        statusLabel.Text = "⏹ Parado (Seta UP)"
    elseif input.KeyCode == Enum.KeyCode.Down then
        shouldStop = false
        if not isPlaying then
            isPlaying = true
            statusLabel.Text = "🔄 Reiniciando..."
            if playMode == "random" then
                task.spawn(playRandomMusic)
            else
                if #MUSICAS > 0 then
                    task.spawn(function()
                        playSingleMusic(currentMusicIndex)
                    end)
                end
            end
        end
    elseif input.KeyCode == Enum.KeyCode.Left then
        if #MUSICAS > 0 then
            previousMusic()
            musicIndexLabel.Text = currentMusicIndex .. " / " .. #MUSICAS
            local musica = MUSICAS[currentMusicIndex]
            if musica then
                infoLabel.Text = musica.nome .. " - Velocidade: " .. musica.velocidade
                statusLabel.Text = "◀ Música anterior: " .. musica.nome
            end
        end
    elseif input.KeyCode == Enum.KeyCode.Right then
        if #MUSICAS > 0 then
            nextMusic()
            musicIndexLabel.Text = currentMusicIndex .. " / " .. #MUSICAS
            local musica = MUSICAS[currentMusicIndex]
            if musica then
                infoLabel.Text = musica.nome .. " - Velocidade: " .. musica.velocidade
                statusLabel.Text = "▶ Próxima música: " .. musica.nome
            end
        end
    end
end)

-- Animação de Entrada
mainFrame.Size = UDim2.new(0, 0, 0, 0)
mainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)

local openTween = TweenService:Create(mainFrame, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
    Size = UDim2.new(0, 500, 0, 500),
    Position = UDim2.new(0.5, -250, 0.5, -250)
})
openTween:Play()

-- Inicializar
updateMusicList()
if #MUSICAS > 0 then
    musicIndexLabel.Text = currentMusicIndex .. " / " .. #MUSICAS
    local musica = MUSICAS[currentMusicIndex]
    infoLabel.Text = musica.nome .. " - Velocidade: " .. musica.velocidade
end

print("🎹 Piano Player Pro v2.0 carregado com sucesso!")
print("💾 Sistema de DataStore: " .. (dataStore and "✅ Ativo" or "❌ Inativo"))
print("📝 Total de músicas:", #MUSICAS)
print("⌨️ Controles:")
print("  ↑ UP: Parar")
print("  ↓ DOWN: Reiniciar")
print("  ← LEFT: Música Anterior")
print("  → RIGHT: Próxima Música")
print("🎶 Você pode CRIAR, EDITAR e DELETAR músicas!")

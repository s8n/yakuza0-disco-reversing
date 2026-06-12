#!/usr/bin/env python3
"""Parse Yakuza 0 disco minigame .lbd chart files into CSV + JSON.

Usage:  python3 make_charts.py [GAME_DIR] [OUT_DIR]
Defaults to the cmn.par.unpack folder this was built against, output next to this script.
See FORMAT.md for the file-format spec.
"""
import struct, os, glob, json, sys

DIR = sys.argv[1] if len(sys.argv) > 1 else \
    "/mnt/data/steam/steamapps/common/Yakuza 0/media/data/minigame/disco/cmn.par.unpack"
OUT = sys.argv[2] if len(sys.argv) > 2 else os.path.dirname(os.path.abspath(__file__))
os.makedirs(OUT, exist_ok=True)

TICK_HZ = 3000                            # verified against gameplay video
KEY = {0:'l', 1:'k', 2:'i', 3:'j'}        # btn index -> keyboard key
END = 11                                   # btn value marking end-of-song

# 5x5 grid minus 4 corners, row-major numbering. (x=col, y=row)
ROWS = [
    [None,  0,  1,  2, None],
    [  3,   4,  5,  6,   7 ],
    [  8,   9, 10, 11,  12 ],
    [ 13,  14, 15, 16,  17 ],
    [None, 18, 19, 20, None],
]
CELL_XY = {v:(x,y) for y,row in enumerate(ROWS) for x,v in enumerate(row) if v is not None}

SONGS = {0:"friday", 1:"queen", 2:"make_her_mine", 3:"take_you_home", 4:"disco_queen"}

def parse(p):
    d = open(p,'rb').read()
    n = struct.unpack('>I', d[4:8])[0]
    bpm = struct.unpack('>f', d[12:16])[0]
    recs = [struct.unpack('>IIII', d[64+i*16:64+i*16+16]) for i in range(n)]
    return bpm, recs

def main():
    for trk in range(5):
        for diff in 'enh':
            bpm, recs = parse(f"{DIR}/0{trk}_{diff}.lbd")
            beat = TICK_HZ*60/bpm
            t0 = recs[0][1]
            with open(f"{OUT}/0{trk}_{diff}_{SONGS[trk]}.csv", 'w') as fo:
                fo.write("time_s,beat,delta_ms,cell,x,y,key,flag\n")
                prev = None
                for a,ts,c,e in recs:
                    fl=a>>16; b=a&0xFFFF
                    sec=ts/TICK_HZ
                    dms = '' if prev is None else f'{(ts-prev)/TICK_HZ*1000:.0f}'
                    bt = (ts-t0)/beat
                    if b==END:
                        fo.write(f"{sec:.3f},{bt:.2f},{dms},,,,END,\n"); continue
                    x,y = CELL_XY[e]
                    fo.write(f"{sec:.3f},{bt:.2f},{dms},{e},{x},{y},{KEY[b]},{fl}\n")
                    prev=ts

    summary = {"grid":{"cols":5,"rows":5,"missing_corners":[[0,0],[4,0],[0,4],[4,4]],
                       "cell_to_xy":{str(k):list(v) for k,v in CELL_XY.items()}},
               "key_map":{"0":"l","1":"k","2":"i","3":"j"},
               "wasd":{"up":"w","down":"s","left":"a","right":"d"},
               "tick_hz":TICK_HZ, "tracks":{}}
    for trk in range(5):
        summary["tracks"][trk] = {"song":SONGS[trk], "difficulties":{}}
        for diff in 'enh':
            bpm, recs = parse(f"{DIR}/0{trk}_{diff}.lbd")
            events=[]
            for a,ts,c,e in recs:
                fl=a>>16; b=a&0xFFFF
                if b==END:
                    events.append({"t":ts/TICK_HZ,"end":True}); continue
                x,y = CELL_XY[e]
                events.append({"t":round(ts/TICK_HZ,4),"ticks":ts,"cell":e,"x":x,"y":y,"key":KEY[b],"flag":fl})
            summary["tracks"][trk]["difficulties"][diff] = {"bpm":bpm,"events":events}
    with open(f"{OUT}/all_charts.json",'w') as fo:
        json.dump(summary, fo, indent=2)
    print(f"Wrote 15 CSVs + all_charts.json to {OUT}")

if __name__ == "__main__":
    main()

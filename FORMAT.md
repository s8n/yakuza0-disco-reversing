# Yakuza 0 Disco Minigame — `.lbd` / `.lbx` Format Spec

All multi-byte integers are **big-endian**. Floats are IEEE-754 big-endian.

## Files

- `0[0-4]_[enh].lbd` — one chart per **track** (00–04) × **difficulty** (e=easy, n=normal, h=hard).
- `0[0-4]_[enh].lbx` — sidecar: BGM `.wav` path + source `.lba` path (not needed for playback logic).
- `cmn_data.bin` — VFX/scoring parameters. **Not** grid coordinates; irrelevant to a bot.

| Track | Song |
|-------|------|
| 00 | Friday Night |
| 01 | Queen |
| 02 | Make Her Mine |
| 03 | Take You Home |
| 04 | Disco Queen |

## `.lbd` structure

64-byte header, then `record_count` × 16-byte records.

### Header (64 bytes)

| Offset | Type | Value / meaning |
|--------|------|-----------------|
| 0x00 | u32 | magic `0x0004FFFF` |
| 0x04 | u32 | record count |
| 0x08 | u32 | 0 |
| 0x0C | f32 | BPM of the BGM |
| 0x10 | 3×u32 | hit windows `900, 600, 300` ticks (Perfect / Good / OK) |
| 0x1C | 2×u32 | 0 |
| 0x24 | u32 | `3000` — prompt lead-time (ticks) |
| 0x28 | 3×u32 | mirror windows `600, 300, 900` |
| 0x34 | 3×u32 | 0 |

### Record (16 bytes)

| Field | Type | Meaning |
|-------|------|---------|
| `flag` | u16 | 0 = normal, 1 = special-section START, 2 = special-section END (paired, fall on bar boundaries) |
| `btn`  | u16 | key to press (see map below); `11` (0x0B) = end-of-song terminator, always the last record |
| `ticks`| u32 | absolute time from song start at **3000 Hz** |
| —      | u32 | always 0 |
| `cell` | u32 | target grid square 0–20 (see grid) |

## Timing

Tick rate is **3000 Hz** (verified against gameplay video). One beat = `3000 * 60 / BPM` ticks,
so prompts land on whole beats; double-distance moves span two beats. Seconds = `ticks / 3000`.

## Key map (`btn` → keyboard)

| btn | key |
|-----|-----|
| 0 | `l` |
| 1 | `k` |
| 2 | `i` |
| 3 | `j` |

## Grid (`cell` → position)

5×5 grid with the 4 corners removed (21 cells), numbered **row-major**.
The player walks to the cell with **WASD**, then presses the key. `(x = column, y = row)`:

```
      x0  x1  x2  x3  x4
 y0:   .   0   1   2   .
 y1:   3   4   5   6   7
 y2:   8   9  10  11  12
 y3:  13  14  15  16  17
 y4:   .  18  19  20   .
```


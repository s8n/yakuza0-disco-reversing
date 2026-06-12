#pragma description Yakuza 0 Disco minigame chart (.lbd)
#pragma endian big
#pragma magic [ 00 04 FF FF ] @ 0x00

// Reverse-engineered format, see FORMAT.md.
// All multi-byte integers are big-endian; floats are IEEE-754 big-endian.
// 64-byte header, then record_count x 16-byte records.

// ---- enums -----------------------------------------------------------------

enum Flag : u16 {
    Normal        = 0,  // ordinary prompt
    SpecialStart  = 1,  // special-section START (bar boundary)
    SpecialEnd    = 2,  // special-section END   (bar boundary, paired)
};

// btn -> keyboard key the player presses on the cell.
// 11 (0x0B) is the end-of-song terminator: always the last record.
enum Button : u16 {
    L           = 0,    // 'l'
    K           = 1,    // 'k'
    I           = 2,    // 'i'
    J           = 3,    // 'j'
    EndOfSong   = 11,   // terminator
};

// ---- header ----------------------------------------------------------------

struct Header {
    u32   magic;            // 0x0004FFFF (also enforced by #pragma magic above)
    u32   record_count;
    u32   _zero_08;         // always 0
    float bpm;              // BPM of the BGM

    u32   hit_windows[3];   // 900, 600, 300 ticks (Perfect / Good / OK)
    u32   _zero_1C[2];      // always 0
    u32   prompt_lead;      // 3000 - prompt lead-time (ticks)
    u32   mirror_windows[3];// 600, 300, 900
    u32   _zero_34[3];      // always 0
};

// ---- record ----------------------------------------------------------------

// Tick rate is 3000 Hz: seconds = ticks / 3000.
struct Record {
    Flag    flag;
    Button  btn;
    u32     ticks;          // absolute time from song start @ 3000 Hz
    u32     _zero;          // always 0

    // Target grid square 0-20. 5x5 grid with the 4 corners removed (21 cells),
    // numbered row-major:
    //        x0  x1  x2  x3  x4
    //   y0:   .   0   1   2   .
    //   y1:   3   4   5   6   7
    //   y2:   8   9  10  11  12
    //   y3:  13  14  15  16  17
    //   y4:   .  18  19  20   .
    u32     cell;
};

// ---- file ------------------------------------------------------------------

struct Lbd {
    Header  header;
    Record  records[header.record_count];
};

Lbd lbd @ 0x00;

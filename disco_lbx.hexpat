#pragma description Yakuza 0 Disco minigame sidecar (.lbx)
#pragma endian big

// Reverse-engineered from cmn.par.unpack/0[0-4]_[enh].lbx, see FORMAT.md.
// All multi-byte integers are big-endian; the float is IEEE-754 big-endian.
//
// Layout: two length-prefixed paths (BGM .wav, then source .lba), followed by
// a fixed 24-byte trailer. Path strings are length-prefixed, NOT NUL-terminated.
//
// No #pragma magic: the file starts with the wav-path length (varies per song),
// so there are no fixed identifying bytes to key off. Apply this pattern manually.

// ---- length-prefixed string ------------------------------------------------

struct PString {
    u32  length;            // byte count of the path that follows (no NUL)
    char value[length];
};

// ---- trailer ---------------------------------------------------------------

// 24 bytes, identical structure across all 15 charts. The three nonzero u32s
// are constant (4 / 48 / 10) across every file; meaning not yet determined.
//
// `intro_seconds` is the chart's intro lead-in in seconds, constant per *track*
// (same for e/n/h). It is beat-aligned: value * BPM / 60 is a whole number of
// beats for every song, and the first prompt falls 1-3 beats later:
//   Friday 24.801s = 52 beats (1st prompt @55), Queen 11.460s = 24 (@27),
//   Make Her Mine 18.931s = 36 (@37), Take You Home 18.947s = 36 (@37),
//   Disco Queen 20.000s = 44 (@47).
// Marks the downbeat where the playable phrase begins; likely the BGM
// loop-start point of the song. NOT the cue length nor the full song length.
struct Trailer {
    u32   _zero0;           // always 0
    u32   _zero1;           // always 0
    u32   const_4;          // always 4         (purpose unknown)
    u32   const_48;         // always 48 (0x30) (purpose unknown)
    u32   const_10;         // always 10        (purpose unknown)
    float intro_seconds;    // intro lead-in (s), beat-aligned; see note above
};

// ---- file ------------------------------------------------------------------

struct Lbx {
    PString  bgm_wav;       // BGM .wav path  (Q:\snd\bgm\...)
    PString  source_lba;    // source .lba path (D:\Project\Cima\...)
    Trailer  trailer;
};

Lbx lbx @ 0x00;

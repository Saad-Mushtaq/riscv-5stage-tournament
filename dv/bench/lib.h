typedef unsigned u32;
static u32 seed_ = 12345;
static u32 rnd(void){ seed_ ^= seed_ << 13; seed_ ^= seed_ >> 17; seed_ ^= seed_ << 5; return seed_; }
volatile u32 sink;

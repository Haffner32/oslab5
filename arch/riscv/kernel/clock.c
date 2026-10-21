#include "stdint.h"
#include "sbi.h"

uint64_t TIMECLOCK = 10000000;

uint64_t get_cycles(void) {
    uint64_t cycles;

    asm volatile (
        "rdtime %0"
        : "=r"(cycles)
    );

    return cycles;
}

void clock_set_next_event(void) {
    uint64_t next = get_cycles() + TIMECLOCK;

    sbi_set_timer(next);
}

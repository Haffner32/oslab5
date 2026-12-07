#include "stdint.h"
#include "printk.h"
#include "proc.h"
#include "syscall.h"

struct pt_regs {
     uint64_t x[32];
     uint64_t sepc;
     uint64_t sstatus;
};

void clock_set_next_event(void);

void trap_handler(uint64_t scause, uint64_t sepc, struct pt_regs *regs) {
    uint64_t is_interrupt = scause >> 63;
    uint64_t cause = scause & 0x7fffffffffffffffUL;
   
    if (is_interrupt) {
        if (cause == 5) {  // Supervisor timer interrupt
            clock_set_next_event();
            do_timer();
        } else {
            printk("Unexpected interrupt: scause = %lx, sepc = %lx\n",
                   scause, sepc);
        }
        return;
    }

    if (cause == 8) {      // Environment call from U-Mode
        regs->sepc = sepc;

        switch (regs->x[17]) {  // a7: syscall number
        case 64:             // SYS_WRITE
            regs->x[10] = sys_write(
                (unsigned int)regs->x[10],       // a0: fd
                (const char *)regs->x[11],       // a1: buf
                (size_t)regs->x[12]              // a2: count
            );
            break;

        case 172:            // SYS_GETPID
            regs->x[10] = sys_getpid();          // return value in a0
            break;

        default:
            printk("Unknown syscall: %lu\n", regs->x[17]);
            regs->x[10] = (uint64_t)-1;
            break;
        }

        regs->sepc += 4;     // skip the ecall instruction
        return;
    }
    uint64_t stval;
    asm volatile("csrr %0, stval" : "=r"(stval));
    printk("Unexpected trap: scause = %lx, sepc = %lx\n", scause, sepc);
    while (1) { }
}

#include "stdint.h"
#include "printk.h"

void clock_set_next_event(void);

void trap_handler(uint64_t scause, uint64_t sepc) {
    uint64_t is_interrupt = scause >> 63;
    uint64_t cause = scause & 0x7fffffffffffffffUL;
   
    if (is_interrupt && cause == 5) {
      printk("[S] Supervisor Mode Timer Interrupt\n");

      clock_set_next_event();
    } else {


     printk("Unexpected trap: scause = %lx, spec = %lx\n",
            scause, sepc);
    }
}

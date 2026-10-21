    .extern start_kernel
    .extern sbi_set_timer
    .extern _traps
    .extern mm_init
    .extern task_init

    .section .text.init
    .globl _start

_start:
    la sp, boot_stack_top

    # Initialize physical memory and threads
    call mm_init
    call task_init

    # Set stvec = _traps
    la t0, _traps
    csrw stvec, t0

    # Enable supervisor timer interrupt: sie.STIE = 1
    li t0, (1 << 5)
    csrr t1, sie
    or t1, t1, t0
    csrw sie, t1

    # Schedule first timer interrupt
    rdtime t0
    li t1, 10000000
    add t0, t0, t1
    mv a0, t0
    call sbi_set_timer

    #Enable supervisor interrupts globally: sstatus.SIE = 1
    li t0, (1 << 1)
    csrr t1, sstatus
    or t1, t1, t0
    csrw sstatus, t1
 
    # jump to start_kernel
    call start_kernel

loop:
    j loop

    .section .bss.stack
    .globl boot_stack

boot_stack:
    .space 4096

    .globl boot_stack_top
boot_stack_top:

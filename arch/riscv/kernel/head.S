    #define PHY_START     0x80000000
    #define VM_START      0xffffffe000000000
    #define PA2VA_OFFSET  (VM_START - PHY_START)
    
    .extern start_kernel
    .extern sbi_set_timer
    .extern _traps
    .extern mm_init
    .extern task_init
    .extern virtio_dev_init
    .extern mbr_init

    .section .text.init
    .globl _start

_start:
    la sp, boot_stack_top

    call setup_vm
    call relocate

    # Initialize physical memory and threads
    call mm_init
    call setup_vm_final
    call task_init
    # Initialize virtio dev and mbr reading 
    call virtio_dev_init
    call mbr_init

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
    # li t0, (1 << 1)
    #csrr t1, sstatus
    #or t1, t1, t0
    #csrw sstatus, t1
 
    # jump to start_kernel
    call start_kernel

loop:
    j loop


relocate:
    # Adjust the return address and stack to their high virtual addresses.
    li      t0, PA2VA_OFFSET
    add     ra, ra, t0
    add     sp, sp, t0

    # If the next instruction fetch faults after satp changes,
    # resume at label 1 through its high virtual address.
    la      t1, 1f
    li      t0, PA2VA_OFFSET
    add     t1, t1, t0
    csrw    stvec, t1

    # Enable Sv39 using early_pgtbl.
    la      t0, early_pgtbl
    srli    t0, t0, 12
    li      t1, (8 << 60)
    or      t0, t0, t1
    csrw    satp, t0

    .align 2
1:
    # Flush translations, then restore the normal trap vector.
    sfence.vma zero, zero
    la      t0, _traps
    csrw    stvec, t0
    ret

    .section .bss.stack
    .globl boot_stack

boot_stack:
    .space 4096

    .globl boot_stack_top
boot_stack_top:

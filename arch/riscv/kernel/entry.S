    #include "defs.h"
    .extern trap_handler
    .extern dummy

    .section .text.entry
    .align 2
    .globl _traps
    .globl __dummy
    .globl __switch_to

__switch_to:
    #a0 = prev, a1 = next

    # Save prev context
    sd ra, 32(a0)
    sd sp, 40(a0)
    sd s0, 48(a0)
    sd s1, 56(a0)
    sd s2, 64(a0)
    sd s3, 72(a0)
    sd s4, 80(a0)
    sd s5, 88(a0)
    sd s6, 96(a0)
    sd s7, 104(a0)
    sd s8, 112(a0)
    sd s9, 120(a0)
    sd s10, 128(a0)
    sd s11, 136(a0)

    #Save previous supervisor CSRs.
    csrr t0, sepc
    sd   t0, 144(a0)
    csrr t0, sstatus
    sd   t0, 152(a0)
    csrr t0, sscratch
    sd   t0, 160(a0)

    # Restore next context
    ld ra, 32(a1)
    ld sp, 40(a1)
    ld s0, 48(a1)
    ld s1, 56(a1)
    ld s2, 64(a1)
    ld s3, 72(a1)
    ld s4, 80(a1)
    ld s5, 88(a1)
    ld s6, 96(a1)
    ld s7, 104(a1)
    ld s8, 112(a1)
    ld s9, 120(a1)
    ld s10, 128(a1)
    ld s11, 136(a1)

    # Restore next supervisor CSRs.
    ld t0, 144(a1)
    csrw sepc, t0
    ld t0, 152(a1)
    csrw sstatus, t0
    ld t0, 160(a1)
    csrw sscratch, t0

    # Build satp from next->pgd.
    # pgd is stored as a kernel VA; satp needs its physical page number.
    ld t0, 168(a1)
    li t1, PA2VA_OFFSET
    sub t0, t0, t1
    srli t0, t0, 12

    # Sv39 mode is 8 in satp[63:60].
    li t1, 8
    slli t1, t1, 60
    or t0, t0, t1
    csrw satp, t0

    # Flush translations after changing page tables.
    sfence.vma zero, zero

    ret

__dummy:
     csrrw sp, sscratch, sp
     sret

_traps:
    # Exchange t0 and sscratch to distinguish U-Mode from S-Mode.
    # U-Mode: t0 gets the nonzero kernel stack pointer.
    # S-Mode: sscratch is zero, so t0 becomes zero.
    csrrw t0, sscratch, t0
    beqz  t0, from_kern

from_user:
    # Recover the user's original t0.
    csrrw t0, sscratch, t0

    # Switch from user sp to kernel sp.
    csrrw sp, sscratch, sp

    # Save the user sp at the x2 slot, then recover original t0.
    csrrw t0, sscratch, t0
    sd    t0, -280(sp)
    csrrw t0, sscratch, t0

    # sscratch is zero while handling the trap in S-Mode.
    csrw  sscratch, zero
    j     sd_trap_hdl

from_kern:
    # This was a kernel trap: restore original t0 and keep kernel sp.
    csrrw t0, sscratch, t0
    sd    sp, -280(sp)

sd_trap_hdl:
    addi  sp, sp, -296

    # Save the general-purpose registers.
    sd    x0,   0(sp)
    sd    x1,   8(sp)
    # x2 was saved by the prologue at 16(sp)
    sd    x3,  24(sp)
    sd    x4,  32(sp)
    sd    x5,  40(sp)
    sd    x6,  48(sp)
    sd    x7,  56(sp)
    sd    x8,  64(sp)
    sd    x9,  72(sp)
    sd    x10, 80(sp)
    sd    x11, 88(sp)
    sd    x12, 96(sp)
    sd    x13, 104(sp)
    sd    x14, 112(sp)
    sd    x15, 120(sp)
    sd    x16, 128(sp)
    sd    x17, 136(sp)
    sd    x18, 144(sp)
    sd    x19, 152(sp)
    sd    x20, 160(sp)
    sd    x21, 168(sp)
    sd    x22, 176(sp)
    sd    x23, 184(sp)
    sd    x24, 192(sp)
    sd    x25, 200(sp)
    sd    x26, 208(sp)
    sd    x27, 216(sp)
    sd    x28, 224(sp)
    sd    x29, 232(sp)
    sd    x30, 240(sp)
    sd    x31, 248(sp)

    # Save CSRs after using t0 to preserve its interrupted value.
    csrr  t0, sepc
    sd    t0, 256(sp)
    csrr  t0, sstatus
    sd    t0, 264(sp)

    # trap_handler(scause, sepc, regs)
    csrr  a0, scause
    ld    a1, 256(sp)
    mv    a2, sp

    # 296 is 8 mod 16. Assuming the kernel stack top is 16-byte
    # aligned, pad by 8 for the C call, then remove the pad afterward.
    addi  sp, sp, -8
    call  trap_handler
    .globl __ret_from_fork
__ret_from_fork:
    addi  sp, sp, 8

    # Set sscratch for the next trap. SPP=0 means return to U-Mode;
    # SPP=1 means return to S-Mode.
    ld    t0, 264(sp)
    andi  t0, t0, 0x100
    bnez  t0, return_to_kernel

return_to_user:
    addi  t0, sp, 296             # kernel stack pointer for next U trap
    csrw  sscratch, t0
    j     restore_context

return_to_kernel:
    csrw  sscratch, zero

restore_context:
    # Restore the possibly updated sepc and the saved sstatus.
    ld    t0, 256(sp)
    csrw  sepc, t0
    ld    t0, 264(sp)
    csrw  sstatus, t0

    # Restore registers; restore x2/sp last.
    ld    x1,   8(sp)
    ld    x3,  24(sp)
    ld    x4,  32(sp)
    ld    x5,  40(sp)
    ld    x6,  48(sp)
    ld    x7,  56(sp)
    ld    x8,  64(sp)
    ld    x9,  72(sp)
    ld    x10, 80(sp)
    ld    x11, 88(sp)
    ld    x12, 96(sp)
    ld    x13, 104(sp)
    ld    x14, 112(sp)
    ld    x15, 120(sp)
    ld    x16, 128(sp)
    ld    x17, 136(sp)
    ld    x18, 144(sp)
    ld    x19, 152(sp)
    ld    x20, 160(sp)
    ld    x21, 168(sp)
    ld    x22, 176(sp)
    ld    x23, 184(sp)
    ld    x24, 192(sp)
    ld    x25, 200(sp)
    ld    x26, 208(sp)
    ld    x27, 216(sp)
    ld    x28, 224(sp)
    ld    x29, 232(sp)
    ld    x30, 240(sp)
    ld    x31, 248(sp)

    ld    sp, 16(sp)
    sret

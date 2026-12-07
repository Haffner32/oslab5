
../../vmlinux:     file format elf64-littleriscv


Disassembly of section .text:

ffffffe000200000 <_skernel>:

    .section .text.init
    .globl _start

_start:
    la sp, boot_stack_top
ffffffe000200000:	00009117          	auipc	sp,0x9
ffffffe000200004:	00010113          	mv	sp,sp

    call setup_vm
ffffffe000200008:	641010ef          	jal	ffffffe000201e48 <setup_vm>
    call relocate
ffffffe00020000c:	04c000ef          	jal	ffffffe000200058 <relocate>

    # Initialize physical memory and threads
    call mm_init
ffffffe000200010:	2cd000ef          	jal	ffffffe000200adc <mm_init>
    call setup_vm_final
ffffffe000200014:	6e1010ef          	jal	ffffffe000201ef4 <setup_vm_final>
    call task_init
ffffffe000200018:	611000ef          	jal	ffffffe000200e28 <task_init>

    # Set stvec = _traps
    la t0, _traps
ffffffe00020001c:	00000297          	auipc	t0,0x0
ffffffe000200020:	16828293          	addi	t0,t0,360 # ffffffe000200184 <_traps>
    csrw stvec, t0
ffffffe000200024:	10529073          	csrw	stvec,t0

    # Enable supervisor timer interrupt: sie.STIE = 1
    li t0, (1 << 5)
ffffffe000200028:	02000293          	li	t0,32
    csrr t1, sie
ffffffe00020002c:	10402373          	csrr	t1,sie
    or t1, t1, t0
ffffffe000200030:	00536333          	or	t1,t1,t0
    csrw sie, t1
ffffffe000200034:	10431073          	csrw	sie,t1

    # Schedule first timer interrupt
    rdtime t0
ffffffe000200038:	c01022f3          	rdtime	t0
    li t1, 10000000
ffffffe00020003c:	00989337          	lui	t1,0x989
ffffffe000200040:	6803031b          	addiw	t1,t1,1664 # 989680 <OPENSBI_SIZE+0x789680>
    add t0, t0, t1
ffffffe000200044:	006282b3          	add	t0,t0,t1
    mv a0, t0
ffffffe000200048:	00028513          	mv	a0,t0
    call sbi_set_timer
ffffffe00020004c:	78c010ef          	jal	ffffffe0002017d8 <sbi_set_timer>
    #csrr t1, sstatus
    #or t1, t1, t0
    #csrw sstatus, t1
 
    # jump to start_kernel
    call start_kernel
ffffffe000200050:	284020ef          	jal	ffffffe0002022d4 <start_kernel>

ffffffe000200054 <loop>:

loop:
    j loop
ffffffe000200054:	0000006f          	j	ffffffe000200054 <loop>

ffffffe000200058 <relocate>:


relocate:
    # Adjust the return address and stack to their high virtual addresses.
    li      t0, PA2VA_OFFSET
ffffffe000200058:	fbf0029b          	addiw	t0,zero,-65
ffffffe00020005c:	01f29293          	slli	t0,t0,0x1f
    add     ra, ra, t0
ffffffe000200060:	005080b3          	add	ra,ra,t0
    add     sp, sp, t0
ffffffe000200064:	00510133          	add	sp,sp,t0

    # If the next instruction fetch faults after satp changes,
    # resume at label 1 through its high virtual address.
    la      t1, 1f
ffffffe000200068:	00000317          	auipc	t1,0x0
ffffffe00020006c:	03430313          	addi	t1,t1,52 # ffffffe00020009c <relocate+0x44>
    li      t0, PA2VA_OFFSET
ffffffe000200070:	fbf0029b          	addiw	t0,zero,-65
ffffffe000200074:	01f29293          	slli	t0,t0,0x1f
    add     t1, t1, t0
ffffffe000200078:	00530333          	add	t1,t1,t0
    csrw    stvec, t1
ffffffe00020007c:	10531073          	csrw	stvec,t1

    # Enable Sv39 using early_pgtbl.
    la      t0, early_pgtbl
ffffffe000200080:	0000a297          	auipc	t0,0xa
ffffffe000200084:	f8028293          	addi	t0,t0,-128 # ffffffe00020a000 <early_pgtbl>
    srli    t0, t0, 12
ffffffe000200088:	00c2d293          	srli	t0,t0,0xc
    li      t1, (8 << 60)
ffffffe00020008c:	fff0031b          	addiw	t1,zero,-1
ffffffe000200090:	03f31313          	slli	t1,t1,0x3f
    or      t0, t0, t1
ffffffe000200094:	0062e2b3          	or	t0,t0,t1
    csrw    satp, t0
ffffffe000200098:	18029073          	csrw	satp,t0

    .align 2
1:
    # Flush translations, then restore the normal trap vector.
    sfence.vma zero, zero
ffffffe00020009c:	12000073          	sfence.vma
    la      t0, _traps
ffffffe0002000a0:	00000297          	auipc	t0,0x0
ffffffe0002000a4:	0e428293          	addi	t0,t0,228 # ffffffe000200184 <_traps>
    csrw    stvec, t0
ffffffe0002000a8:	10529073          	csrw	stvec,t0
    ret
ffffffe0002000ac:	00008067          	ret

ffffffe0002000b0 <__switch_to>:

__switch_to:
    #a0 = prev, a1 = next

    # Save prev context
    sd ra, 32(a0)
ffffffe0002000b0:	02153023          	sd	ra,32(a0)
    sd sp, 40(a0)
ffffffe0002000b4:	02253423          	sd	sp,40(a0)
    sd s0, 48(a0)
ffffffe0002000b8:	02853823          	sd	s0,48(a0)
    sd s1, 56(a0)
ffffffe0002000bc:	02953c23          	sd	s1,56(a0)
    sd s2, 64(a0)
ffffffe0002000c0:	05253023          	sd	s2,64(a0)
    sd s3, 72(a0)
ffffffe0002000c4:	05353423          	sd	s3,72(a0)
    sd s4, 80(a0)
ffffffe0002000c8:	05453823          	sd	s4,80(a0)
    sd s5, 88(a0)
ffffffe0002000cc:	05553c23          	sd	s5,88(a0)
    sd s6, 96(a0)
ffffffe0002000d0:	07653023          	sd	s6,96(a0)
    sd s7, 104(a0)
ffffffe0002000d4:	07753423          	sd	s7,104(a0)
    sd s8, 112(a0)
ffffffe0002000d8:	07853823          	sd	s8,112(a0)
    sd s9, 120(a0)
ffffffe0002000dc:	07953c23          	sd	s9,120(a0)
    sd s10, 128(a0)
ffffffe0002000e0:	09a53023          	sd	s10,128(a0)
    sd s11, 136(a0)
ffffffe0002000e4:	09b53423          	sd	s11,136(a0)

    #Save previous supervisor CSRs.
    csrr t0, sepc
ffffffe0002000e8:	141022f3          	csrr	t0,sepc
    sd   t0, 144(a0)
ffffffe0002000ec:	08553823          	sd	t0,144(a0)
    csrr t0, sstatus
ffffffe0002000f0:	100022f3          	csrr	t0,sstatus
    sd   t0, 152(a0)
ffffffe0002000f4:	08553c23          	sd	t0,152(a0)
    csrr t0, sscratch
ffffffe0002000f8:	140022f3          	csrr	t0,sscratch
    sd   t0, 160(a0)
ffffffe0002000fc:	0a553023          	sd	t0,160(a0)

    # Restore next context
    ld ra, 32(a1)
ffffffe000200100:	0205b083          	ld	ra,32(a1)
    ld sp, 40(a1)
ffffffe000200104:	0285b103          	ld	sp,40(a1)
    ld s0, 48(a1)
ffffffe000200108:	0305b403          	ld	s0,48(a1)
    ld s1, 56(a1)
ffffffe00020010c:	0385b483          	ld	s1,56(a1)
    ld s2, 64(a1)
ffffffe000200110:	0405b903          	ld	s2,64(a1)
    ld s3, 72(a1)
ffffffe000200114:	0485b983          	ld	s3,72(a1)
    ld s4, 80(a1)
ffffffe000200118:	0505ba03          	ld	s4,80(a1)
    ld s5, 88(a1)
ffffffe00020011c:	0585ba83          	ld	s5,88(a1)
    ld s6, 96(a1)
ffffffe000200120:	0605bb03          	ld	s6,96(a1)
    ld s7, 104(a1)
ffffffe000200124:	0685bb83          	ld	s7,104(a1)
    ld s8, 112(a1)
ffffffe000200128:	0705bc03          	ld	s8,112(a1)
    ld s9, 120(a1)
ffffffe00020012c:	0785bc83          	ld	s9,120(a1)
    ld s10, 128(a1)
ffffffe000200130:	0805bd03          	ld	s10,128(a1)
    ld s11, 136(a1)
ffffffe000200134:	0885bd83          	ld	s11,136(a1)

    # Restore next supervisor CSRs.
    ld t0, 144(a1)
ffffffe000200138:	0905b283          	ld	t0,144(a1)
    csrw sepc, t0
ffffffe00020013c:	14129073          	csrw	sepc,t0
    ld t0, 152(a1)
ffffffe000200140:	0985b283          	ld	t0,152(a1)
    csrw sstatus, t0
ffffffe000200144:	10029073          	csrw	sstatus,t0
    ld t0, 160(a1)
ffffffe000200148:	0a05b283          	ld	t0,160(a1)
    csrw sscratch, t0
ffffffe00020014c:	14029073          	csrw	sscratch,t0

    # Build satp from next->pgd.
    # pgd is stored as a kernel VA; satp needs its physical page number.
    ld t0, 168(a1)
ffffffe000200150:	0a85b283          	ld	t0,168(a1)
    li t1, PA2VA_OFFSET
ffffffe000200154:	fbf0031b          	addiw	t1,zero,-65
ffffffe000200158:	01f31313          	slli	t1,t1,0x1f
    sub t0, t0, t1
ffffffe00020015c:	406282b3          	sub	t0,t0,t1
    srli t0, t0, 12
ffffffe000200160:	00c2d293          	srli	t0,t0,0xc

    # Sv39 mode is 8 in satp[63:60].
    li t1, 8
ffffffe000200164:	00800313          	li	t1,8
    slli t1, t1, 60
ffffffe000200168:	03c31313          	slli	t1,t1,0x3c
    or t0, t0, t1
ffffffe00020016c:	0062e2b3          	or	t0,t0,t1
    csrw satp, t0
ffffffe000200170:	18029073          	csrw	satp,t0

    # Flush translations after changing page tables.
    sfence.vma zero, zero
ffffffe000200174:	12000073          	sfence.vma

    ret
ffffffe000200178:	00008067          	ret

ffffffe00020017c <__dummy>:

__dummy:
     csrrw sp, sscratch, sp
ffffffe00020017c:	14011173          	csrrw	sp,sscratch,sp
     sret
ffffffe000200180:	10200073          	sret

ffffffe000200184 <_traps>:

_traps:
    # Exchange t0 and sscratch to distinguish U-Mode from S-Mode.
    # U-Mode: t0 gets the nonzero kernel stack pointer.
    # S-Mode: sscratch is zero, so t0 becomes zero.
    csrrw t0, sscratch, t0
ffffffe000200184:	140292f3          	csrrw	t0,sscratch,t0
    beqz  t0, from_kern
ffffffe000200188:	02028063          	beqz	t0,ffffffe0002001a8 <from_kern>

ffffffe00020018c <from_user>:

from_user:
    # Recover the user's original t0.
    csrrw t0, sscratch, t0
ffffffe00020018c:	140292f3          	csrrw	t0,sscratch,t0

    # Switch from user sp to kernel sp.
    csrrw sp, sscratch, sp
ffffffe000200190:	14011173          	csrrw	sp,sscratch,sp

    # Save the user sp at the x2 slot, then recover original t0.
    csrrw t0, sscratch, t0
ffffffe000200194:	140292f3          	csrrw	t0,sscratch,t0
    sd    t0, -280(sp)
ffffffe000200198:	ee513423          	sd	t0,-280(sp) # ffffffe000208ee8 <_sbss+0xee8>
    csrrw t0, sscratch, t0
ffffffe00020019c:	140292f3          	csrrw	t0,sscratch,t0

    # sscratch is zero while handling the trap in S-Mode.
    csrw  sscratch, zero
ffffffe0002001a0:	14001073          	csrw	sscratch,zero
    j     sd_trap_hdl
ffffffe0002001a4:	00c0006f          	j	ffffffe0002001b0 <sd_trap_hdl>

ffffffe0002001a8 <from_kern>:

from_kern:
    # This was a kernel trap: restore original t0 and keep kernel sp.
    csrrw t0, sscratch, t0
ffffffe0002001a8:	140292f3          	csrrw	t0,sscratch,t0
    sd    sp, -280(sp)
ffffffe0002001ac:	ee213423          	sd	sp,-280(sp)

ffffffe0002001b0 <sd_trap_hdl>:

sd_trap_hdl:
    addi  sp, sp, -296
ffffffe0002001b0:	ed810113          	addi	sp,sp,-296

    # Save the general-purpose registers.
    sd    x0,   0(sp)
ffffffe0002001b4:	00013023          	sd	zero,0(sp)
    sd    x1,   8(sp)
ffffffe0002001b8:	00113423          	sd	ra,8(sp)
    # x2 was saved by the prologue at 16(sp)
    sd    x3,  24(sp)
ffffffe0002001bc:	00313c23          	sd	gp,24(sp)
    sd    x4,  32(sp)
ffffffe0002001c0:	02413023          	sd	tp,32(sp)
    sd    x5,  40(sp)
ffffffe0002001c4:	02513423          	sd	t0,40(sp)
    sd    x6,  48(sp)
ffffffe0002001c8:	02613823          	sd	t1,48(sp)
    sd    x7,  56(sp)
ffffffe0002001cc:	02713c23          	sd	t2,56(sp)
    sd    x8,  64(sp)
ffffffe0002001d0:	04813023          	sd	s0,64(sp)
    sd    x9,  72(sp)
ffffffe0002001d4:	04913423          	sd	s1,72(sp)
    sd    x10, 80(sp)
ffffffe0002001d8:	04a13823          	sd	a0,80(sp)
    sd    x11, 88(sp)
ffffffe0002001dc:	04b13c23          	sd	a1,88(sp)
    sd    x12, 96(sp)
ffffffe0002001e0:	06c13023          	sd	a2,96(sp)
    sd    x13, 104(sp)
ffffffe0002001e4:	06d13423          	sd	a3,104(sp)
    sd    x14, 112(sp)
ffffffe0002001e8:	06e13823          	sd	a4,112(sp)
    sd    x15, 120(sp)
ffffffe0002001ec:	06f13c23          	sd	a5,120(sp)
    sd    x16, 128(sp)
ffffffe0002001f0:	09013023          	sd	a6,128(sp)
    sd    x17, 136(sp)
ffffffe0002001f4:	09113423          	sd	a7,136(sp)
    sd    x18, 144(sp)
ffffffe0002001f8:	09213823          	sd	s2,144(sp)
    sd    x19, 152(sp)
ffffffe0002001fc:	09313c23          	sd	s3,152(sp)
    sd    x20, 160(sp)
ffffffe000200200:	0b413023          	sd	s4,160(sp)
    sd    x21, 168(sp)
ffffffe000200204:	0b513423          	sd	s5,168(sp)
    sd    x22, 176(sp)
ffffffe000200208:	0b613823          	sd	s6,176(sp)
    sd    x23, 184(sp)
ffffffe00020020c:	0b713c23          	sd	s7,184(sp)
    sd    x24, 192(sp)
ffffffe000200210:	0d813023          	sd	s8,192(sp)
    sd    x25, 200(sp)
ffffffe000200214:	0d913423          	sd	s9,200(sp)
    sd    x26, 208(sp)
ffffffe000200218:	0da13823          	sd	s10,208(sp)
    sd    x27, 216(sp)
ffffffe00020021c:	0db13c23          	sd	s11,216(sp)
    sd    x28, 224(sp)
ffffffe000200220:	0fc13023          	sd	t3,224(sp)
    sd    x29, 232(sp)
ffffffe000200224:	0fd13423          	sd	t4,232(sp)
    sd    x30, 240(sp)
ffffffe000200228:	0fe13823          	sd	t5,240(sp)
    sd    x31, 248(sp)
ffffffe00020022c:	0ff13c23          	sd	t6,248(sp)

    # Save CSRs after using t0 to preserve its interrupted value.
    csrr  t0, sepc
ffffffe000200230:	141022f3          	csrr	t0,sepc
    sd    t0, 256(sp)
ffffffe000200234:	10513023          	sd	t0,256(sp)
    csrr  t0, sstatus
ffffffe000200238:	100022f3          	csrr	t0,sstatus
    sd    t0, 264(sp)
ffffffe00020023c:	10513423          	sd	t0,264(sp)

    # trap_handler(scause, sepc, regs)
    csrr  a0, scause
ffffffe000200240:	14202573          	csrr	a0,scause
    ld    a1, 256(sp)
ffffffe000200244:	10013583          	ld	a1,256(sp)
    mv    a2, sp
ffffffe000200248:	00010613          	mv	a2,sp

    # 296 is 8 mod 16. Assuming the kernel stack top is 16-byte
    # aligned, pad by 8 for the C call, then remove the pad afterward.
    addi  sp, sp, -8
ffffffe00020024c:	ff810113          	addi	sp,sp,-8
    call  trap_handler
ffffffe000200250:	245010ef          	jal	ffffffe000201c94 <trap_handler>
    addi  sp, sp, 8
ffffffe000200254:	00810113          	addi	sp,sp,8

    # Set sscratch for the next trap. SPP=0 means return to U-Mode;
    # SPP=1 means return to S-Mode.
    ld    t0, 264(sp)
ffffffe000200258:	10813283          	ld	t0,264(sp)
    andi  t0, t0, 0x100
ffffffe00020025c:	1002f293          	andi	t0,t0,256
    bnez  t0, return_to_kernel
ffffffe000200260:	00029863          	bnez	t0,ffffffe000200270 <return_to_kernel>

ffffffe000200264 <return_to_user>:

return_to_user:
    addi  t0, sp, 296             # kernel stack pointer for next U trap
ffffffe000200264:	12810293          	addi	t0,sp,296
    csrw  sscratch, t0
ffffffe000200268:	14029073          	csrw	sscratch,t0
    j     restore_context
ffffffe00020026c:	0080006f          	j	ffffffe000200274 <restore_context>

ffffffe000200270 <return_to_kernel>:

return_to_kernel:
    csrw  sscratch, zero
ffffffe000200270:	14001073          	csrw	sscratch,zero

ffffffe000200274 <restore_context>:

restore_context:
    # Restore the possibly updated sepc and the saved sstatus.
    ld    t0, 256(sp)
ffffffe000200274:	10013283          	ld	t0,256(sp)
    csrw  sepc, t0
ffffffe000200278:	14129073          	csrw	sepc,t0
    ld    t0, 264(sp)
ffffffe00020027c:	10813283          	ld	t0,264(sp)
    csrw  sstatus, t0
ffffffe000200280:	10029073          	csrw	sstatus,t0

    # Restore registers; restore x2/sp last.
    ld    x1,   8(sp)
ffffffe000200284:	00813083          	ld	ra,8(sp)
    ld    x3,  24(sp)
ffffffe000200288:	01813183          	ld	gp,24(sp)
    ld    x4,  32(sp)
ffffffe00020028c:	02013203          	ld	tp,32(sp)
    ld    x5,  40(sp)
ffffffe000200290:	02813283          	ld	t0,40(sp)
    ld    x6,  48(sp)
ffffffe000200294:	03013303          	ld	t1,48(sp)
    ld    x7,  56(sp)
ffffffe000200298:	03813383          	ld	t2,56(sp)
    ld    x8,  64(sp)
ffffffe00020029c:	04013403          	ld	s0,64(sp)
    ld    x9,  72(sp)
ffffffe0002002a0:	04813483          	ld	s1,72(sp)
    ld    x10, 80(sp)
ffffffe0002002a4:	05013503          	ld	a0,80(sp)
    ld    x11, 88(sp)
ffffffe0002002a8:	05813583          	ld	a1,88(sp)
    ld    x12, 96(sp)
ffffffe0002002ac:	06013603          	ld	a2,96(sp)
    ld    x13, 104(sp)
ffffffe0002002b0:	06813683          	ld	a3,104(sp)
    ld    x14, 112(sp)
ffffffe0002002b4:	07013703          	ld	a4,112(sp)
    ld    x15, 120(sp)
ffffffe0002002b8:	07813783          	ld	a5,120(sp)
    ld    x16, 128(sp)
ffffffe0002002bc:	08013803          	ld	a6,128(sp)
    ld    x17, 136(sp)
ffffffe0002002c0:	08813883          	ld	a7,136(sp)
    ld    x18, 144(sp)
ffffffe0002002c4:	09013903          	ld	s2,144(sp)
    ld    x19, 152(sp)
ffffffe0002002c8:	09813983          	ld	s3,152(sp)
    ld    x20, 160(sp)
ffffffe0002002cc:	0a013a03          	ld	s4,160(sp)
    ld    x21, 168(sp)
ffffffe0002002d0:	0a813a83          	ld	s5,168(sp)
    ld    x22, 176(sp)
ffffffe0002002d4:	0b013b03          	ld	s6,176(sp)
    ld    x23, 184(sp)
ffffffe0002002d8:	0b813b83          	ld	s7,184(sp)
    ld    x24, 192(sp)
ffffffe0002002dc:	0c013c03          	ld	s8,192(sp)
    ld    x25, 200(sp)
ffffffe0002002e0:	0c813c83          	ld	s9,200(sp)
    ld    x26, 208(sp)
ffffffe0002002e4:	0d013d03          	ld	s10,208(sp)
    ld    x27, 216(sp)
ffffffe0002002e8:	0d813d83          	ld	s11,216(sp)
    ld    x28, 224(sp)
ffffffe0002002ec:	0e013e03          	ld	t3,224(sp)
    ld    x29, 232(sp)
ffffffe0002002f0:	0e813e83          	ld	t4,232(sp)
    ld    x30, 240(sp)
ffffffe0002002f4:	0f013f03          	ld	t5,240(sp)
    ld    x31, 248(sp)
ffffffe0002002f8:	0f813f83          	ld	t6,248(sp)

    ld    sp, 16(sp)
ffffffe0002002fc:	01013103          	ld	sp,16(sp)
    sret
ffffffe000200300:	10200073          	sret

ffffffe000200304 <get_cycles>:
#include "stdint.h"
#include "sbi.h"

uint64_t TIMECLOCK = 10000000;

uint64_t get_cycles(void) {
ffffffe000200304:	fe010113          	addi	sp,sp,-32
ffffffe000200308:	00813c23          	sd	s0,24(sp)
ffffffe00020030c:	02010413          	addi	s0,sp,32
    uint64_t cycles;

    asm volatile (
ffffffe000200310:	c01027f3          	rdtime	a5
ffffffe000200314:	fef43423          	sd	a5,-24(s0)
        "rdtime %0"
        : "=r"(cycles)
    );

    return cycles;
ffffffe000200318:	fe843783          	ld	a5,-24(s0)
}
ffffffe00020031c:	00078513          	mv	a0,a5
ffffffe000200320:	01813403          	ld	s0,24(sp)
ffffffe000200324:	02010113          	addi	sp,sp,32
ffffffe000200328:	00008067          	ret

ffffffe00020032c <clock_set_next_event>:

void clock_set_next_event(void) {
ffffffe00020032c:	fe010113          	addi	sp,sp,-32
ffffffe000200330:	00113c23          	sd	ra,24(sp)
ffffffe000200334:	00813823          	sd	s0,16(sp)
ffffffe000200338:	02010413          	addi	s0,sp,32
    uint64_t next = get_cycles() + TIMECLOCK;
ffffffe00020033c:	fc9ff0ef          	jal	ffffffe000200304 <get_cycles>
ffffffe000200340:	00050713          	mv	a4,a0
ffffffe000200344:	00005797          	auipc	a5,0x5
ffffffe000200348:	cbc78793          	addi	a5,a5,-836 # ffffffe000205000 <TIMECLOCK>
ffffffe00020034c:	0007b783          	ld	a5,0(a5)
ffffffe000200350:	00f707b3          	add	a5,a4,a5
ffffffe000200354:	fef43423          	sd	a5,-24(s0)

    sbi_set_timer(next);
ffffffe000200358:	fe843503          	ld	a0,-24(s0)
ffffffe00020035c:	47c010ef          	jal	ffffffe0002017d8 <sbi_set_timer>
}
ffffffe000200360:	00000013          	nop
ffffffe000200364:	01813083          	ld	ra,24(sp)
ffffffe000200368:	01013403          	ld	s0,16(sp)
ffffffe00020036c:	02010113          	addi	sp,sp,32
ffffffe000200370:	00008067          	ret

ffffffe000200374 <fixsize>:
#define MAX(a, b) ((a) > (b) ? (a) : (b))

void *free_page_start = &_ekernel;
struct buddy buddy;

static uint64_t fixsize(uint64_t size) {
ffffffe000200374:	fe010113          	addi	sp,sp,-32
ffffffe000200378:	00813c23          	sd	s0,24(sp)
ffffffe00020037c:	02010413          	addi	s0,sp,32
ffffffe000200380:	fea43423          	sd	a0,-24(s0)
    size --;
ffffffe000200384:	fe843783          	ld	a5,-24(s0)
ffffffe000200388:	fff78793          	addi	a5,a5,-1
ffffffe00020038c:	fef43423          	sd	a5,-24(s0)
    size |= size >> 1;
ffffffe000200390:	fe843783          	ld	a5,-24(s0)
ffffffe000200394:	0017d793          	srli	a5,a5,0x1
ffffffe000200398:	fe843703          	ld	a4,-24(s0)
ffffffe00020039c:	00f767b3          	or	a5,a4,a5
ffffffe0002003a0:	fef43423          	sd	a5,-24(s0)
    size |= size >> 2;
ffffffe0002003a4:	fe843783          	ld	a5,-24(s0)
ffffffe0002003a8:	0027d793          	srli	a5,a5,0x2
ffffffe0002003ac:	fe843703          	ld	a4,-24(s0)
ffffffe0002003b0:	00f767b3          	or	a5,a4,a5
ffffffe0002003b4:	fef43423          	sd	a5,-24(s0)
    size |= size >> 4;
ffffffe0002003b8:	fe843783          	ld	a5,-24(s0)
ffffffe0002003bc:	0047d793          	srli	a5,a5,0x4
ffffffe0002003c0:	fe843703          	ld	a4,-24(s0)
ffffffe0002003c4:	00f767b3          	or	a5,a4,a5
ffffffe0002003c8:	fef43423          	sd	a5,-24(s0)
    size |= size >> 8;
ffffffe0002003cc:	fe843783          	ld	a5,-24(s0)
ffffffe0002003d0:	0087d793          	srli	a5,a5,0x8
ffffffe0002003d4:	fe843703          	ld	a4,-24(s0)
ffffffe0002003d8:	00f767b3          	or	a5,a4,a5
ffffffe0002003dc:	fef43423          	sd	a5,-24(s0)
    size |= size >> 16;
ffffffe0002003e0:	fe843783          	ld	a5,-24(s0)
ffffffe0002003e4:	0107d793          	srli	a5,a5,0x10
ffffffe0002003e8:	fe843703          	ld	a4,-24(s0)
ffffffe0002003ec:	00f767b3          	or	a5,a4,a5
ffffffe0002003f0:	fef43423          	sd	a5,-24(s0)
    size |= size >> 32;
ffffffe0002003f4:	fe843783          	ld	a5,-24(s0)
ffffffe0002003f8:	0207d793          	srli	a5,a5,0x20
ffffffe0002003fc:	fe843703          	ld	a4,-24(s0)
ffffffe000200400:	00f767b3          	or	a5,a4,a5
ffffffe000200404:	fef43423          	sd	a5,-24(s0)
    return size + 1;
ffffffe000200408:	fe843783          	ld	a5,-24(s0)
ffffffe00020040c:	00178793          	addi	a5,a5,1
}
ffffffe000200410:	00078513          	mv	a0,a5
ffffffe000200414:	01813403          	ld	s0,24(sp)
ffffffe000200418:	02010113          	addi	sp,sp,32
ffffffe00020041c:	00008067          	ret

ffffffe000200420 <buddy_init>:

void buddy_init() {
ffffffe000200420:	fd010113          	addi	sp,sp,-48
ffffffe000200424:	02113423          	sd	ra,40(sp)
ffffffe000200428:	02813023          	sd	s0,32(sp)
ffffffe00020042c:	03010413          	addi	s0,sp,48
    uint64_t buddy_size = (uint64_t)PHY_SIZE / PGSIZE;
ffffffe000200430:	000087b7          	lui	a5,0x8
ffffffe000200434:	fef43423          	sd	a5,-24(s0)

    if (!IS_POWER_OF_2(buddy_size))
ffffffe000200438:	fe843783          	ld	a5,-24(s0)
ffffffe00020043c:	fff78713          	addi	a4,a5,-1 # 7fff <PGSIZE+0x6fff>
ffffffe000200440:	fe843783          	ld	a5,-24(s0)
ffffffe000200444:	00f777b3          	and	a5,a4,a5
ffffffe000200448:	00078863          	beqz	a5,ffffffe000200458 <buddy_init+0x38>
        buddy_size = fixsize(buddy_size);
ffffffe00020044c:	fe843503          	ld	a0,-24(s0)
ffffffe000200450:	f25ff0ef          	jal	ffffffe000200374 <fixsize>
ffffffe000200454:	fea43423          	sd	a0,-24(s0)

    buddy.size = buddy_size;
ffffffe000200458:	00009797          	auipc	a5,0x9
ffffffe00020045c:	bc878793          	addi	a5,a5,-1080 # ffffffe000209020 <buddy>
ffffffe000200460:	fe843703          	ld	a4,-24(s0)
ffffffe000200464:	00e7b023          	sd	a4,0(a5)
    buddy.bitmap = free_page_start;
ffffffe000200468:	00005797          	auipc	a5,0x5
ffffffe00020046c:	ba078793          	addi	a5,a5,-1120 # ffffffe000205008 <free_page_start>
ffffffe000200470:	0007b703          	ld	a4,0(a5)
ffffffe000200474:	00009797          	auipc	a5,0x9
ffffffe000200478:	bac78793          	addi	a5,a5,-1108 # ffffffe000209020 <buddy>
ffffffe00020047c:	00e7b423          	sd	a4,8(a5)
    free_page_start += 2 * buddy.size * sizeof(*buddy.bitmap);
ffffffe000200480:	00005797          	auipc	a5,0x5
ffffffe000200484:	b8878793          	addi	a5,a5,-1144 # ffffffe000205008 <free_page_start>
ffffffe000200488:	0007b703          	ld	a4,0(a5)
ffffffe00020048c:	00009797          	auipc	a5,0x9
ffffffe000200490:	b9478793          	addi	a5,a5,-1132 # ffffffe000209020 <buddy>
ffffffe000200494:	0007b783          	ld	a5,0(a5)
ffffffe000200498:	00479793          	slli	a5,a5,0x4
ffffffe00020049c:	00f70733          	add	a4,a4,a5
ffffffe0002004a0:	00005797          	auipc	a5,0x5
ffffffe0002004a4:	b6878793          	addi	a5,a5,-1176 # ffffffe000205008 <free_page_start>
ffffffe0002004a8:	00e7b023          	sd	a4,0(a5)
    memset(buddy.bitmap, 0, 2 * buddy.size * sizeof(*buddy.bitmap));
ffffffe0002004ac:	00009797          	auipc	a5,0x9
ffffffe0002004b0:	b7478793          	addi	a5,a5,-1164 # ffffffe000209020 <buddy>
ffffffe0002004b4:	0087b703          	ld	a4,8(a5)
ffffffe0002004b8:	00009797          	auipc	a5,0x9
ffffffe0002004bc:	b6878793          	addi	a5,a5,-1176 # ffffffe000209020 <buddy>
ffffffe0002004c0:	0007b783          	ld	a5,0(a5)
ffffffe0002004c4:	00479793          	slli	a5,a5,0x4
ffffffe0002004c8:	00078613          	mv	a2,a5
ffffffe0002004cc:	00000593          	li	a1,0
ffffffe0002004d0:	00070513          	mv	a0,a4
ffffffe0002004d4:	64d020ef          	jal	ffffffe000203320 <memset>

    uint64_t node_size = buddy.size * 2;
ffffffe0002004d8:	00009797          	auipc	a5,0x9
ffffffe0002004dc:	b4878793          	addi	a5,a5,-1208 # ffffffe000209020 <buddy>
ffffffe0002004e0:	0007b783          	ld	a5,0(a5)
ffffffe0002004e4:	00179793          	slli	a5,a5,0x1
ffffffe0002004e8:	fef43023          	sd	a5,-32(s0)
    for (uint64_t i = 0; i < 2 * buddy.size - 1; ++i) {
ffffffe0002004ec:	fc043c23          	sd	zero,-40(s0)
ffffffe0002004f0:	0500006f          	j	ffffffe000200540 <buddy_init+0x120>
        if (IS_POWER_OF_2(i + 1))
ffffffe0002004f4:	fd843783          	ld	a5,-40(s0)
ffffffe0002004f8:	00178713          	addi	a4,a5,1
ffffffe0002004fc:	fd843783          	ld	a5,-40(s0)
ffffffe000200500:	00f777b3          	and	a5,a4,a5
ffffffe000200504:	00079863          	bnez	a5,ffffffe000200514 <buddy_init+0xf4>
            node_size /= 2;
ffffffe000200508:	fe043783          	ld	a5,-32(s0)
ffffffe00020050c:	0017d793          	srli	a5,a5,0x1
ffffffe000200510:	fef43023          	sd	a5,-32(s0)
        buddy.bitmap[i] = node_size;
ffffffe000200514:	00009797          	auipc	a5,0x9
ffffffe000200518:	b0c78793          	addi	a5,a5,-1268 # ffffffe000209020 <buddy>
ffffffe00020051c:	0087b703          	ld	a4,8(a5)
ffffffe000200520:	fd843783          	ld	a5,-40(s0)
ffffffe000200524:	00379793          	slli	a5,a5,0x3
ffffffe000200528:	00f707b3          	add	a5,a4,a5
ffffffe00020052c:	fe043703          	ld	a4,-32(s0)
ffffffe000200530:	00e7b023          	sd	a4,0(a5)
    for (uint64_t i = 0; i < 2 * buddy.size - 1; ++i) {
ffffffe000200534:	fd843783          	ld	a5,-40(s0)
ffffffe000200538:	00178793          	addi	a5,a5,1
ffffffe00020053c:	fcf43c23          	sd	a5,-40(s0)
ffffffe000200540:	00009797          	auipc	a5,0x9
ffffffe000200544:	ae078793          	addi	a5,a5,-1312 # ffffffe000209020 <buddy>
ffffffe000200548:	0007b783          	ld	a5,0(a5)
ffffffe00020054c:	00179793          	slli	a5,a5,0x1
ffffffe000200550:	fff78793          	addi	a5,a5,-1
ffffffe000200554:	fd843703          	ld	a4,-40(s0)
ffffffe000200558:	f8f76ee3          	bltu	a4,a5,ffffffe0002004f4 <buddy_init+0xd4>
    }

    for (uint64_t pfn = 0; (uint64_t)PFN2PHYS(pfn) < VA2PA((uint64_t)free_page_start); ++pfn) {
ffffffe00020055c:	fc043823          	sd	zero,-48(s0)
ffffffe000200560:	0180006f          	j	ffffffe000200578 <buddy_init+0x158>
        buddy_alloc(1);
ffffffe000200564:	00100513          	li	a0,1
ffffffe000200568:	1fc000ef          	jal	ffffffe000200764 <buddy_alloc>
    for (uint64_t pfn = 0; (uint64_t)PFN2PHYS(pfn) < VA2PA((uint64_t)free_page_start); ++pfn) {
ffffffe00020056c:	fd043783          	ld	a5,-48(s0)
ffffffe000200570:	00178793          	addi	a5,a5,1
ffffffe000200574:	fcf43823          	sd	a5,-48(s0)
ffffffe000200578:	fd043783          	ld	a5,-48(s0)
ffffffe00020057c:	00c79713          	slli	a4,a5,0xc
ffffffe000200580:	00100793          	li	a5,1
ffffffe000200584:	01f79793          	slli	a5,a5,0x1f
ffffffe000200588:	00f70733          	add	a4,a4,a5
ffffffe00020058c:	00005797          	auipc	a5,0x5
ffffffe000200590:	a7c78793          	addi	a5,a5,-1412 # ffffffe000205008 <free_page_start>
ffffffe000200594:	0007b783          	ld	a5,0(a5)
ffffffe000200598:	00078693          	mv	a3,a5
ffffffe00020059c:	04100793          	li	a5,65
ffffffe0002005a0:	01f79793          	slli	a5,a5,0x1f
ffffffe0002005a4:	00f687b3          	add	a5,a3,a5
ffffffe0002005a8:	faf76ee3          	bltu	a4,a5,ffffffe000200564 <buddy_init+0x144>
    }

    printk("...buddy_init done!\n");
ffffffe0002005ac:	00004517          	auipc	a0,0x4
ffffffe0002005b0:	a5450513          	addi	a0,a0,-1452 # ffffffe000204000 <_srodata>
ffffffe0002005b4:	44d020ef          	jal	ffffffe000203200 <printk>
    return;
ffffffe0002005b8:	00000013          	nop
}
ffffffe0002005bc:	02813083          	ld	ra,40(sp)
ffffffe0002005c0:	02013403          	ld	s0,32(sp)
ffffffe0002005c4:	03010113          	addi	sp,sp,48
ffffffe0002005c8:	00008067          	ret

ffffffe0002005cc <buddy_free>:

void buddy_free(uint64_t pfn) {
ffffffe0002005cc:	fc010113          	addi	sp,sp,-64
ffffffe0002005d0:	02813c23          	sd	s0,56(sp)
ffffffe0002005d4:	04010413          	addi	s0,sp,64
ffffffe0002005d8:	fca43423          	sd	a0,-56(s0)
    uint64_t node_size, index = 0;
ffffffe0002005dc:	fe043023          	sd	zero,-32(s0)
    uint64_t left_longest, right_longest;

    node_size = 1;
ffffffe0002005e0:	00100793          	li	a5,1
ffffffe0002005e4:	fef43423          	sd	a5,-24(s0)
    index = pfn + buddy.size - 1;
ffffffe0002005e8:	00009797          	auipc	a5,0x9
ffffffe0002005ec:	a3878793          	addi	a5,a5,-1480 # ffffffe000209020 <buddy>
ffffffe0002005f0:	0007b703          	ld	a4,0(a5)
ffffffe0002005f4:	fc843783          	ld	a5,-56(s0)
ffffffe0002005f8:	00f707b3          	add	a5,a4,a5
ffffffe0002005fc:	fff78793          	addi	a5,a5,-1
ffffffe000200600:	fef43023          	sd	a5,-32(s0)

    for (; buddy.bitmap[index]; index = PARENT(index)) {
ffffffe000200604:	02c0006f          	j	ffffffe000200630 <buddy_free+0x64>
        node_size *= 2;
ffffffe000200608:	fe843783          	ld	a5,-24(s0)
ffffffe00020060c:	00179793          	slli	a5,a5,0x1
ffffffe000200610:	fef43423          	sd	a5,-24(s0)
        if (index == 0)
ffffffe000200614:	fe043783          	ld	a5,-32(s0)
ffffffe000200618:	02078e63          	beqz	a5,ffffffe000200654 <buddy_free+0x88>
    for (; buddy.bitmap[index]; index = PARENT(index)) {
ffffffe00020061c:	fe043783          	ld	a5,-32(s0)
ffffffe000200620:	00178793          	addi	a5,a5,1
ffffffe000200624:	0017d793          	srli	a5,a5,0x1
ffffffe000200628:	fff78793          	addi	a5,a5,-1
ffffffe00020062c:	fef43023          	sd	a5,-32(s0)
ffffffe000200630:	00009797          	auipc	a5,0x9
ffffffe000200634:	9f078793          	addi	a5,a5,-1552 # ffffffe000209020 <buddy>
ffffffe000200638:	0087b703          	ld	a4,8(a5)
ffffffe00020063c:	fe043783          	ld	a5,-32(s0)
ffffffe000200640:	00379793          	slli	a5,a5,0x3
ffffffe000200644:	00f707b3          	add	a5,a4,a5
ffffffe000200648:	0007b783          	ld	a5,0(a5)
ffffffe00020064c:	fa079ee3          	bnez	a5,ffffffe000200608 <buddy_free+0x3c>
ffffffe000200650:	0080006f          	j	ffffffe000200658 <buddy_free+0x8c>
            break;
ffffffe000200654:	00000013          	nop
    }

    buddy.bitmap[index] = node_size;
ffffffe000200658:	00009797          	auipc	a5,0x9
ffffffe00020065c:	9c878793          	addi	a5,a5,-1592 # ffffffe000209020 <buddy>
ffffffe000200660:	0087b703          	ld	a4,8(a5)
ffffffe000200664:	fe043783          	ld	a5,-32(s0)
ffffffe000200668:	00379793          	slli	a5,a5,0x3
ffffffe00020066c:	00f707b3          	add	a5,a4,a5
ffffffe000200670:	fe843703          	ld	a4,-24(s0)
ffffffe000200674:	00e7b023          	sd	a4,0(a5)

    while (index) {
ffffffe000200678:	0d00006f          	j	ffffffe000200748 <buddy_free+0x17c>
        index = PARENT(index);
ffffffe00020067c:	fe043783          	ld	a5,-32(s0)
ffffffe000200680:	00178793          	addi	a5,a5,1
ffffffe000200684:	0017d793          	srli	a5,a5,0x1
ffffffe000200688:	fff78793          	addi	a5,a5,-1
ffffffe00020068c:	fef43023          	sd	a5,-32(s0)
        node_size *= 2;
ffffffe000200690:	fe843783          	ld	a5,-24(s0)
ffffffe000200694:	00179793          	slli	a5,a5,0x1
ffffffe000200698:	fef43423          	sd	a5,-24(s0)

        left_longest = buddy.bitmap[LEFT_LEAF(index)];
ffffffe00020069c:	00009797          	auipc	a5,0x9
ffffffe0002006a0:	98478793          	addi	a5,a5,-1660 # ffffffe000209020 <buddy>
ffffffe0002006a4:	0087b703          	ld	a4,8(a5)
ffffffe0002006a8:	fe043783          	ld	a5,-32(s0)
ffffffe0002006ac:	00479793          	slli	a5,a5,0x4
ffffffe0002006b0:	00878793          	addi	a5,a5,8
ffffffe0002006b4:	00f707b3          	add	a5,a4,a5
ffffffe0002006b8:	0007b783          	ld	a5,0(a5)
ffffffe0002006bc:	fcf43c23          	sd	a5,-40(s0)
        right_longest = buddy.bitmap[RIGHT_LEAF(index)];
ffffffe0002006c0:	00009797          	auipc	a5,0x9
ffffffe0002006c4:	96078793          	addi	a5,a5,-1696 # ffffffe000209020 <buddy>
ffffffe0002006c8:	0087b703          	ld	a4,8(a5)
ffffffe0002006cc:	fe043783          	ld	a5,-32(s0)
ffffffe0002006d0:	00178793          	addi	a5,a5,1
ffffffe0002006d4:	00479793          	slli	a5,a5,0x4
ffffffe0002006d8:	00f707b3          	add	a5,a4,a5
ffffffe0002006dc:	0007b783          	ld	a5,0(a5)
ffffffe0002006e0:	fcf43823          	sd	a5,-48(s0)

        if (left_longest + right_longest == node_size) 
ffffffe0002006e4:	fd843703          	ld	a4,-40(s0)
ffffffe0002006e8:	fd043783          	ld	a5,-48(s0)
ffffffe0002006ec:	00f707b3          	add	a5,a4,a5
ffffffe0002006f0:	fe843703          	ld	a4,-24(s0)
ffffffe0002006f4:	02f71463          	bne	a4,a5,ffffffe00020071c <buddy_free+0x150>
            buddy.bitmap[index] = node_size;
ffffffe0002006f8:	00009797          	auipc	a5,0x9
ffffffe0002006fc:	92878793          	addi	a5,a5,-1752 # ffffffe000209020 <buddy>
ffffffe000200700:	0087b703          	ld	a4,8(a5)
ffffffe000200704:	fe043783          	ld	a5,-32(s0)
ffffffe000200708:	00379793          	slli	a5,a5,0x3
ffffffe00020070c:	00f707b3          	add	a5,a4,a5
ffffffe000200710:	fe843703          	ld	a4,-24(s0)
ffffffe000200714:	00e7b023          	sd	a4,0(a5)
ffffffe000200718:	0300006f          	j	ffffffe000200748 <buddy_free+0x17c>
        else
            buddy.bitmap[index] = MAX(left_longest, right_longest);
ffffffe00020071c:	00009797          	auipc	a5,0x9
ffffffe000200720:	90478793          	addi	a5,a5,-1788 # ffffffe000209020 <buddy>
ffffffe000200724:	0087b703          	ld	a4,8(a5)
ffffffe000200728:	fe043783          	ld	a5,-32(s0)
ffffffe00020072c:	00379793          	slli	a5,a5,0x3
ffffffe000200730:	00f706b3          	add	a3,a4,a5
ffffffe000200734:	fd843703          	ld	a4,-40(s0)
ffffffe000200738:	fd043783          	ld	a5,-48(s0)
ffffffe00020073c:	00e7f463          	bgeu	a5,a4,ffffffe000200744 <buddy_free+0x178>
ffffffe000200740:	00070793          	mv	a5,a4
ffffffe000200744:	00f6b023          	sd	a5,0(a3)
    while (index) {
ffffffe000200748:	fe043783          	ld	a5,-32(s0)
ffffffe00020074c:	f20798e3          	bnez	a5,ffffffe00020067c <buddy_free+0xb0>
    }
}
ffffffe000200750:	00000013          	nop
ffffffe000200754:	00000013          	nop
ffffffe000200758:	03813403          	ld	s0,56(sp)
ffffffe00020075c:	04010113          	addi	sp,sp,64
ffffffe000200760:	00008067          	ret

ffffffe000200764 <buddy_alloc>:

uint64_t buddy_alloc(uint64_t nrpages) {
ffffffe000200764:	fc010113          	addi	sp,sp,-64
ffffffe000200768:	02113c23          	sd	ra,56(sp)
ffffffe00020076c:	02813823          	sd	s0,48(sp)
ffffffe000200770:	04010413          	addi	s0,sp,64
ffffffe000200774:	fca43423          	sd	a0,-56(s0)
    uint64_t index = 0;
ffffffe000200778:	fe043423          	sd	zero,-24(s0)
    uint64_t node_size;
    uint64_t pfn = 0;
ffffffe00020077c:	fc043c23          	sd	zero,-40(s0)

    if (nrpages <= 0)
ffffffe000200780:	fc843783          	ld	a5,-56(s0)
ffffffe000200784:	00079863          	bnez	a5,ffffffe000200794 <buddy_alloc+0x30>
        nrpages = 1;
ffffffe000200788:	00100793          	li	a5,1
ffffffe00020078c:	fcf43423          	sd	a5,-56(s0)
ffffffe000200790:	0240006f          	j	ffffffe0002007b4 <buddy_alloc+0x50>
    else if (!IS_POWER_OF_2(nrpages))
ffffffe000200794:	fc843783          	ld	a5,-56(s0)
ffffffe000200798:	fff78713          	addi	a4,a5,-1
ffffffe00020079c:	fc843783          	ld	a5,-56(s0)
ffffffe0002007a0:	00f777b3          	and	a5,a4,a5
ffffffe0002007a4:	00078863          	beqz	a5,ffffffe0002007b4 <buddy_alloc+0x50>
        nrpages = fixsize(nrpages);
ffffffe0002007a8:	fc843503          	ld	a0,-56(s0)
ffffffe0002007ac:	bc9ff0ef          	jal	ffffffe000200374 <fixsize>
ffffffe0002007b0:	fca43423          	sd	a0,-56(s0)

    if (buddy.bitmap[index] < nrpages)
ffffffe0002007b4:	00009797          	auipc	a5,0x9
ffffffe0002007b8:	86c78793          	addi	a5,a5,-1940 # ffffffe000209020 <buddy>
ffffffe0002007bc:	0087b703          	ld	a4,8(a5)
ffffffe0002007c0:	fe843783          	ld	a5,-24(s0)
ffffffe0002007c4:	00379793          	slli	a5,a5,0x3
ffffffe0002007c8:	00f707b3          	add	a5,a4,a5
ffffffe0002007cc:	0007b783          	ld	a5,0(a5)
ffffffe0002007d0:	fc843703          	ld	a4,-56(s0)
ffffffe0002007d4:	00e7f663          	bgeu	a5,a4,ffffffe0002007e0 <buddy_alloc+0x7c>
        return 0;
ffffffe0002007d8:	00000793          	li	a5,0
ffffffe0002007dc:	1480006f          	j	ffffffe000200924 <buddy_alloc+0x1c0>

    for(node_size = buddy.size; node_size != nrpages; node_size /= 2 ) {
ffffffe0002007e0:	00009797          	auipc	a5,0x9
ffffffe0002007e4:	84078793          	addi	a5,a5,-1984 # ffffffe000209020 <buddy>
ffffffe0002007e8:	0007b783          	ld	a5,0(a5)
ffffffe0002007ec:	fef43023          	sd	a5,-32(s0)
ffffffe0002007f0:	05c0006f          	j	ffffffe00020084c <buddy_alloc+0xe8>
        if (buddy.bitmap[LEFT_LEAF(index)] >= nrpages)
ffffffe0002007f4:	00009797          	auipc	a5,0x9
ffffffe0002007f8:	82c78793          	addi	a5,a5,-2004 # ffffffe000209020 <buddy>
ffffffe0002007fc:	0087b703          	ld	a4,8(a5)
ffffffe000200800:	fe843783          	ld	a5,-24(s0)
ffffffe000200804:	00479793          	slli	a5,a5,0x4
ffffffe000200808:	00878793          	addi	a5,a5,8
ffffffe00020080c:	00f707b3          	add	a5,a4,a5
ffffffe000200810:	0007b783          	ld	a5,0(a5)
ffffffe000200814:	fc843703          	ld	a4,-56(s0)
ffffffe000200818:	00e7ec63          	bltu	a5,a4,ffffffe000200830 <buddy_alloc+0xcc>
            index = LEFT_LEAF(index);
ffffffe00020081c:	fe843783          	ld	a5,-24(s0)
ffffffe000200820:	00179793          	slli	a5,a5,0x1
ffffffe000200824:	00178793          	addi	a5,a5,1
ffffffe000200828:	fef43423          	sd	a5,-24(s0)
ffffffe00020082c:	0140006f          	j	ffffffe000200840 <buddy_alloc+0xdc>
        else
            index = RIGHT_LEAF(index);
ffffffe000200830:	fe843783          	ld	a5,-24(s0)
ffffffe000200834:	00178793          	addi	a5,a5,1
ffffffe000200838:	00179793          	slli	a5,a5,0x1
ffffffe00020083c:	fef43423          	sd	a5,-24(s0)
    for(node_size = buddy.size; node_size != nrpages; node_size /= 2 ) {
ffffffe000200840:	fe043783          	ld	a5,-32(s0)
ffffffe000200844:	0017d793          	srli	a5,a5,0x1
ffffffe000200848:	fef43023          	sd	a5,-32(s0)
ffffffe00020084c:	fe043703          	ld	a4,-32(s0)
ffffffe000200850:	fc843783          	ld	a5,-56(s0)
ffffffe000200854:	faf710e3          	bne	a4,a5,ffffffe0002007f4 <buddy_alloc+0x90>
    }

    buddy.bitmap[index] = 0;
ffffffe000200858:	00008797          	auipc	a5,0x8
ffffffe00020085c:	7c878793          	addi	a5,a5,1992 # ffffffe000209020 <buddy>
ffffffe000200860:	0087b703          	ld	a4,8(a5)
ffffffe000200864:	fe843783          	ld	a5,-24(s0)
ffffffe000200868:	00379793          	slli	a5,a5,0x3
ffffffe00020086c:	00f707b3          	add	a5,a4,a5
ffffffe000200870:	0007b023          	sd	zero,0(a5)
    pfn = (index + 1) * node_size - buddy.size;
ffffffe000200874:	fe843783          	ld	a5,-24(s0)
ffffffe000200878:	00178713          	addi	a4,a5,1
ffffffe00020087c:	fe043783          	ld	a5,-32(s0)
ffffffe000200880:	02f70733          	mul	a4,a4,a5
ffffffe000200884:	00008797          	auipc	a5,0x8
ffffffe000200888:	79c78793          	addi	a5,a5,1948 # ffffffe000209020 <buddy>
ffffffe00020088c:	0007b783          	ld	a5,0(a5)
ffffffe000200890:	40f707b3          	sub	a5,a4,a5
ffffffe000200894:	fcf43c23          	sd	a5,-40(s0)

    while (index) {
ffffffe000200898:	0800006f          	j	ffffffe000200918 <buddy_alloc+0x1b4>
        index = PARENT(index);
ffffffe00020089c:	fe843783          	ld	a5,-24(s0)
ffffffe0002008a0:	00178793          	addi	a5,a5,1
ffffffe0002008a4:	0017d793          	srli	a5,a5,0x1
ffffffe0002008a8:	fff78793          	addi	a5,a5,-1
ffffffe0002008ac:	fef43423          	sd	a5,-24(s0)
        buddy.bitmap[index] = 
            MAX(buddy.bitmap[LEFT_LEAF(index)], buddy.bitmap[RIGHT_LEAF(index)]);
ffffffe0002008b0:	00008797          	auipc	a5,0x8
ffffffe0002008b4:	77078793          	addi	a5,a5,1904 # ffffffe000209020 <buddy>
ffffffe0002008b8:	0087b703          	ld	a4,8(a5)
ffffffe0002008bc:	fe843783          	ld	a5,-24(s0)
ffffffe0002008c0:	00178793          	addi	a5,a5,1
ffffffe0002008c4:	00479793          	slli	a5,a5,0x4
ffffffe0002008c8:	00f707b3          	add	a5,a4,a5
ffffffe0002008cc:	0007b603          	ld	a2,0(a5)
ffffffe0002008d0:	00008797          	auipc	a5,0x8
ffffffe0002008d4:	75078793          	addi	a5,a5,1872 # ffffffe000209020 <buddy>
ffffffe0002008d8:	0087b703          	ld	a4,8(a5)
ffffffe0002008dc:	fe843783          	ld	a5,-24(s0)
ffffffe0002008e0:	00479793          	slli	a5,a5,0x4
ffffffe0002008e4:	00878793          	addi	a5,a5,8
ffffffe0002008e8:	00f707b3          	add	a5,a4,a5
ffffffe0002008ec:	0007b703          	ld	a4,0(a5)
        buddy.bitmap[index] = 
ffffffe0002008f0:	00008797          	auipc	a5,0x8
ffffffe0002008f4:	73078793          	addi	a5,a5,1840 # ffffffe000209020 <buddy>
ffffffe0002008f8:	0087b683          	ld	a3,8(a5)
ffffffe0002008fc:	fe843783          	ld	a5,-24(s0)
ffffffe000200900:	00379793          	slli	a5,a5,0x3
ffffffe000200904:	00f686b3          	add	a3,a3,a5
            MAX(buddy.bitmap[LEFT_LEAF(index)], buddy.bitmap[RIGHT_LEAF(index)]);
ffffffe000200908:	00060793          	mv	a5,a2
ffffffe00020090c:	00e7f463          	bgeu	a5,a4,ffffffe000200914 <buddy_alloc+0x1b0>
ffffffe000200910:	00070793          	mv	a5,a4
        buddy.bitmap[index] = 
ffffffe000200914:	00f6b023          	sd	a5,0(a3)
    while (index) {
ffffffe000200918:	fe843783          	ld	a5,-24(s0)
ffffffe00020091c:	f80790e3          	bnez	a5,ffffffe00020089c <buddy_alloc+0x138>
    }
    
    return pfn;
ffffffe000200920:	fd843783          	ld	a5,-40(s0)
}
ffffffe000200924:	00078513          	mv	a0,a5
ffffffe000200928:	03813083          	ld	ra,56(sp)
ffffffe00020092c:	03013403          	ld	s0,48(sp)
ffffffe000200930:	04010113          	addi	sp,sp,64
ffffffe000200934:	00008067          	ret

ffffffe000200938 <alloc_pages>:


void *alloc_pages(uint64_t nrpages) {
ffffffe000200938:	fd010113          	addi	sp,sp,-48
ffffffe00020093c:	02113423          	sd	ra,40(sp)
ffffffe000200940:	02813023          	sd	s0,32(sp)
ffffffe000200944:	03010413          	addi	s0,sp,48
ffffffe000200948:	fca43c23          	sd	a0,-40(s0)
    uint64_t pfn = buddy_alloc(nrpages);
ffffffe00020094c:	fd843503          	ld	a0,-40(s0)
ffffffe000200950:	e15ff0ef          	jal	ffffffe000200764 <buddy_alloc>
ffffffe000200954:	fea43423          	sd	a0,-24(s0)
    if (pfn == 0)
ffffffe000200958:	fe843783          	ld	a5,-24(s0)
ffffffe00020095c:	00079663          	bnez	a5,ffffffe000200968 <alloc_pages+0x30>
        return 0;
ffffffe000200960:	00000793          	li	a5,0
ffffffe000200964:	0180006f          	j	ffffffe00020097c <alloc_pages+0x44>
    return (void *)(PA2VA(PFN2PHYS(pfn)));
ffffffe000200968:	fe843783          	ld	a5,-24(s0)
ffffffe00020096c:	00c79713          	slli	a4,a5,0xc
ffffffe000200970:	fff00793          	li	a5,-1
ffffffe000200974:	02579793          	slli	a5,a5,0x25
ffffffe000200978:	00f707b3          	add	a5,a4,a5
}
ffffffe00020097c:	00078513          	mv	a0,a5
ffffffe000200980:	02813083          	ld	ra,40(sp)
ffffffe000200984:	02013403          	ld	s0,32(sp)
ffffffe000200988:	03010113          	addi	sp,sp,48
ffffffe00020098c:	00008067          	ret

ffffffe000200990 <alloc_page>:

void *alloc_page() {
ffffffe000200990:	ff010113          	addi	sp,sp,-16
ffffffe000200994:	00113423          	sd	ra,8(sp)
ffffffe000200998:	00813023          	sd	s0,0(sp)
ffffffe00020099c:	01010413          	addi	s0,sp,16
    return alloc_pages(1);
ffffffe0002009a0:	00100513          	li	a0,1
ffffffe0002009a4:	f95ff0ef          	jal	ffffffe000200938 <alloc_pages>
ffffffe0002009a8:	00050793          	mv	a5,a0
}
ffffffe0002009ac:	00078513          	mv	a0,a5
ffffffe0002009b0:	00813083          	ld	ra,8(sp)
ffffffe0002009b4:	00013403          	ld	s0,0(sp)
ffffffe0002009b8:	01010113          	addi	sp,sp,16
ffffffe0002009bc:	00008067          	ret

ffffffe0002009c0 <free_pages>:

void free_pages(void *va) {
ffffffe0002009c0:	fe010113          	addi	sp,sp,-32
ffffffe0002009c4:	00113c23          	sd	ra,24(sp)
ffffffe0002009c8:	00813823          	sd	s0,16(sp)
ffffffe0002009cc:	02010413          	addi	s0,sp,32
ffffffe0002009d0:	fea43423          	sd	a0,-24(s0)
    buddy_free(PHYS2PFN(VA2PA((uint64_t)va)));
ffffffe0002009d4:	fe843703          	ld	a4,-24(s0)
ffffffe0002009d8:	00100793          	li	a5,1
ffffffe0002009dc:	02579793          	slli	a5,a5,0x25
ffffffe0002009e0:	00f707b3          	add	a5,a4,a5
ffffffe0002009e4:	00c7d793          	srli	a5,a5,0xc
ffffffe0002009e8:	00078513          	mv	a0,a5
ffffffe0002009ec:	be1ff0ef          	jal	ffffffe0002005cc <buddy_free>
}
ffffffe0002009f0:	00000013          	nop
ffffffe0002009f4:	01813083          	ld	ra,24(sp)
ffffffe0002009f8:	01013403          	ld	s0,16(sp)
ffffffe0002009fc:	02010113          	addi	sp,sp,32
ffffffe000200a00:	00008067          	ret

ffffffe000200a04 <kalloc>:

void *kalloc() {
ffffffe000200a04:	ff010113          	addi	sp,sp,-16
ffffffe000200a08:	00113423          	sd	ra,8(sp)
ffffffe000200a0c:	00813023          	sd	s0,0(sp)
ffffffe000200a10:	01010413          	addi	s0,sp,16
    // r = kmem.freelist;
    // kmem.freelist = r->next;
    
    // memset((void *)r, 0x0, PGSIZE);
    // return (void *)r;
    return alloc_page();
ffffffe000200a14:	f7dff0ef          	jal	ffffffe000200990 <alloc_page>
ffffffe000200a18:	00050793          	mv	a5,a0
}
ffffffe000200a1c:	00078513          	mv	a0,a5
ffffffe000200a20:	00813083          	ld	ra,8(sp)
ffffffe000200a24:	00013403          	ld	s0,0(sp)
ffffffe000200a28:	01010113          	addi	sp,sp,16
ffffffe000200a2c:	00008067          	ret

ffffffe000200a30 <kfree>:

void kfree(void *addr) {
ffffffe000200a30:	fe010113          	addi	sp,sp,-32
ffffffe000200a34:	00113c23          	sd	ra,24(sp)
ffffffe000200a38:	00813823          	sd	s0,16(sp)
ffffffe000200a3c:	02010413          	addi	s0,sp,32
ffffffe000200a40:	fea43423          	sd	a0,-24(s0)
    // memset(addr, 0x0, (uint64_t)PGSIZE);

    // r = (struct run *)addr;
    // r->next = kmem.freelist;
    // kmem.freelist = r;
    free_pages(addr);
ffffffe000200a44:	fe843503          	ld	a0,-24(s0)
ffffffe000200a48:	f79ff0ef          	jal	ffffffe0002009c0 <free_pages>

    return;
ffffffe000200a4c:	00000013          	nop
}
ffffffe000200a50:	01813083          	ld	ra,24(sp)
ffffffe000200a54:	01013403          	ld	s0,16(sp)
ffffffe000200a58:	02010113          	addi	sp,sp,32
ffffffe000200a5c:	00008067          	ret

ffffffe000200a60 <kfreerange>:

void kfreerange(char *start, char *end) {
ffffffe000200a60:	fd010113          	addi	sp,sp,-48
ffffffe000200a64:	02113423          	sd	ra,40(sp)
ffffffe000200a68:	02813023          	sd	s0,32(sp)
ffffffe000200a6c:	03010413          	addi	s0,sp,48
ffffffe000200a70:	fca43c23          	sd	a0,-40(s0)
ffffffe000200a74:	fcb43823          	sd	a1,-48(s0)
    char *addr = (char *)PGROUNDUP((uintptr_t)start);
ffffffe000200a78:	fd843703          	ld	a4,-40(s0)
ffffffe000200a7c:	000017b7          	lui	a5,0x1
ffffffe000200a80:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe000200a84:	00f70733          	add	a4,a4,a5
ffffffe000200a88:	fffff7b7          	lui	a5,0xfffff
ffffffe000200a8c:	00f777b3          	and	a5,a4,a5
ffffffe000200a90:	fef43423          	sd	a5,-24(s0)
    for (; (uintptr_t)(addr) + PGSIZE <= (uintptr_t)end; addr += PGSIZE) {
ffffffe000200a94:	01c0006f          	j	ffffffe000200ab0 <kfreerange+0x50>
        kfree((void *)addr);
ffffffe000200a98:	fe843503          	ld	a0,-24(s0)
ffffffe000200a9c:	f95ff0ef          	jal	ffffffe000200a30 <kfree>
    for (; (uintptr_t)(addr) + PGSIZE <= (uintptr_t)end; addr += PGSIZE) {
ffffffe000200aa0:	fe843703          	ld	a4,-24(s0)
ffffffe000200aa4:	000017b7          	lui	a5,0x1
ffffffe000200aa8:	00f707b3          	add	a5,a4,a5
ffffffe000200aac:	fef43423          	sd	a5,-24(s0)
ffffffe000200ab0:	fe843703          	ld	a4,-24(s0)
ffffffe000200ab4:	000017b7          	lui	a5,0x1
ffffffe000200ab8:	00f70733          	add	a4,a4,a5
ffffffe000200abc:	fd043783          	ld	a5,-48(s0)
ffffffe000200ac0:	fce7fce3          	bgeu	a5,a4,ffffffe000200a98 <kfreerange+0x38>
    }
}
ffffffe000200ac4:	00000013          	nop
ffffffe000200ac8:	00000013          	nop
ffffffe000200acc:	02813083          	ld	ra,40(sp)
ffffffe000200ad0:	02013403          	ld	s0,32(sp)
ffffffe000200ad4:	03010113          	addi	sp,sp,48
ffffffe000200ad8:	00008067          	ret

ffffffe000200adc <mm_init>:

void mm_init(void) {
ffffffe000200adc:	ff010113          	addi	sp,sp,-16
ffffffe000200ae0:	00113423          	sd	ra,8(sp)
ffffffe000200ae4:	00813023          	sd	s0,0(sp)
ffffffe000200ae8:	01010413          	addi	s0,sp,16
    // kfreerange(_ekernel, (char *)PHY_END+PA2VA_OFFSET);
    buddy_init();
ffffffe000200aec:	935ff0ef          	jal	ffffffe000200420 <buddy_init>
    printk("...mm_init done!\n");
ffffffe000200af0:	00003517          	auipc	a0,0x3
ffffffe000200af4:	52850513          	addi	a0,a0,1320 # ffffffe000204018 <_srodata+0x18>
ffffffe000200af8:	708020ef          	jal	ffffffe000203200 <printk>
}
ffffffe000200afc:	00000013          	nop
ffffffe000200b00:	00813083          	ld	ra,8(sp)
ffffffe000200b04:	00013403          	ld	s0,0(sp)
ffffffe000200b08:	01010113          	addi	sp,sp,16
ffffffe000200b0c:	00008067          	ret

ffffffe000200b10 <get_user_sstatus>:
struct task_struct *idle;           // idle process
struct task_struct *current;        // 指向当前运行线程的 task_struct
struct task_struct *task[NR_TASKS]; // 线程数组，所有的线程都保存在此


static uint64_t get_user_sstatus(void) {
ffffffe000200b10:	fe010113          	addi	sp,sp,-32
ffffffe000200b14:	00813c23          	sd	s0,24(sp)
ffffffe000200b18:	02010413          	addi	s0,sp,32
     uint64_t sstatus;
     asm volatile("csrr %0, sstatus" : "=r"(sstatus));
ffffffe000200b1c:	100027f3          	csrr	a5,sstatus
ffffffe000200b20:	fef43423          	sd	a5,-24(s0)

     sstatus &= ~(1UL << 8);   // SPP = 0: sret returns to U-Mode
ffffffe000200b24:	fe843783          	ld	a5,-24(s0)
ffffffe000200b28:	eff7f793          	andi	a5,a5,-257
ffffffe000200b2c:	fef43423          	sd	a5,-24(s0)
     sstatus |=  (1UL << 18);  // SUM = 1: S-Mode may access user pages
ffffffe000200b30:	fe843703          	ld	a4,-24(s0)
ffffffe000200b34:	000407b7          	lui	a5,0x40
ffffffe000200b38:	00f767b3          	or	a5,a4,a5
ffffffe000200b3c:	fef43423          	sd	a5,-24(s0)
     return sstatus;
ffffffe000200b40:	fe843783          	ld	a5,-24(s0)
}
ffffffe000200b44:	00078513          	mv	a0,a5
ffffffe000200b48:	01813403          	ld	s0,24(sp)
ffffffe000200b4c:	02010113          	addi	sp,sp,32
ffffffe000200b50:	00008067          	ret

ffffffe000200b54 <schedule>:

void schedule(void) {
ffffffe000200b54:	fd010113          	addi	sp,sp,-48
ffffffe000200b58:	02113423          	sd	ra,40(sp)
ffffffe000200b5c:	02813023          	sd	s0,32(sp)
ffffffe000200b60:	03010413          	addi	s0,sp,48
     while (1) {
         uint64_t max_counter = 0;
ffffffe000200b64:	fe043423          	sd	zero,-24(s0)
         struct task_struct *next = idle;
ffffffe000200b68:	00008797          	auipc	a5,0x8
ffffffe000200b6c:	4a078793          	addi	a5,a5,1184 # ffffffe000209008 <idle>
ffffffe000200b70:	0007b783          	ld	a5,0(a5)
ffffffe000200b74:	fef43023          	sd	a5,-32(s0)

        //Find the task with the largest counter
         for (int i = 1; i < NR_TASKS; i++) {
ffffffe000200b78:	00100793          	li	a5,1
ffffffe000200b7c:	fcf42e23          	sw	a5,-36(s0)
ffffffe000200b80:	0900006f          	j	ffffffe000200c10 <schedule+0xbc>
             if (task[i]->state == TASK_RUNNING &&
ffffffe000200b84:	00008717          	auipc	a4,0x8
ffffffe000200b88:	4ac70713          	addi	a4,a4,1196 # ffffffe000209030 <task>
ffffffe000200b8c:	fdc42783          	lw	a5,-36(s0)
ffffffe000200b90:	00379793          	slli	a5,a5,0x3
ffffffe000200b94:	00f707b3          	add	a5,a4,a5
ffffffe000200b98:	0007b783          	ld	a5,0(a5)
ffffffe000200b9c:	0007b783          	ld	a5,0(a5)
ffffffe000200ba0:	06079263          	bnez	a5,ffffffe000200c04 <schedule+0xb0>
                 task[i]->counter > max_counter) {
ffffffe000200ba4:	00008717          	auipc	a4,0x8
ffffffe000200ba8:	48c70713          	addi	a4,a4,1164 # ffffffe000209030 <task>
ffffffe000200bac:	fdc42783          	lw	a5,-36(s0)
ffffffe000200bb0:	00379793          	slli	a5,a5,0x3
ffffffe000200bb4:	00f707b3          	add	a5,a4,a5
ffffffe000200bb8:	0007b783          	ld	a5,0(a5)
ffffffe000200bbc:	0087b783          	ld	a5,8(a5)
             if (task[i]->state == TASK_RUNNING &&
ffffffe000200bc0:	fe843703          	ld	a4,-24(s0)
ffffffe000200bc4:	04f77063          	bgeu	a4,a5,ffffffe000200c04 <schedule+0xb0>
                 max_counter = task[i]->counter;
ffffffe000200bc8:	00008717          	auipc	a4,0x8
ffffffe000200bcc:	46870713          	addi	a4,a4,1128 # ffffffe000209030 <task>
ffffffe000200bd0:	fdc42783          	lw	a5,-36(s0)
ffffffe000200bd4:	00379793          	slli	a5,a5,0x3
ffffffe000200bd8:	00f707b3          	add	a5,a4,a5
ffffffe000200bdc:	0007b783          	ld	a5,0(a5)
ffffffe000200be0:	0087b783          	ld	a5,8(a5)
ffffffe000200be4:	fef43423          	sd	a5,-24(s0)
                 next = task[i];
ffffffe000200be8:	00008717          	auipc	a4,0x8
ffffffe000200bec:	44870713          	addi	a4,a4,1096 # ffffffe000209030 <task>
ffffffe000200bf0:	fdc42783          	lw	a5,-36(s0)
ffffffe000200bf4:	00379793          	slli	a5,a5,0x3
ffffffe000200bf8:	00f707b3          	add	a5,a4,a5
ffffffe000200bfc:	0007b783          	ld	a5,0(a5)
ffffffe000200c00:	fef43023          	sd	a5,-32(s0)
         for (int i = 1; i < NR_TASKS; i++) {
ffffffe000200c04:	fdc42783          	lw	a5,-36(s0)
ffffffe000200c08:	0017879b          	addiw	a5,a5,1
ffffffe000200c0c:	fcf42e23          	sw	a5,-36(s0)
ffffffe000200c10:	fdc42783          	lw	a5,-36(s0)
ffffffe000200c14:	0007871b          	sext.w	a4,a5
ffffffe000200c18:	00400793          	li	a5,4
ffffffe000200c1c:	f6e7d4e3          	bge	a5,a4,ffffffe000200b84 <schedule+0x30>
             }
         }

        //Switch to the thread with the largest counter
         if (max_counter > 0) {
ffffffe000200c20:	fe843783          	ld	a5,-24(s0)
ffffffe000200c24:	00078863          	beqz	a5,ffffffe000200c34 <schedule+0xe0>
            switch_to(next);
ffffffe000200c28:	fe043503          	ld	a0,-32(s0)
ffffffe000200c2c:	124000ef          	jal	ffffffe000200d50 <switch_to>
            return;
ffffffe000200c30:	0880006f          	j	ffffffe000200cb8 <schedule+0x164>
         }
        
        //If every threads counter is 0, set counter to its priority
         for (int i = 1; i < NR_TASKS; i++) {
ffffffe000200c34:	00100793          	li	a5,1
ffffffe000200c38:	fcf42c23          	sw	a5,-40(s0)
ffffffe000200c3c:	0680006f          	j	ffffffe000200ca4 <schedule+0x150>
             if (task[i]->state == TASK_RUNNING) {
ffffffe000200c40:	00008717          	auipc	a4,0x8
ffffffe000200c44:	3f070713          	addi	a4,a4,1008 # ffffffe000209030 <task>
ffffffe000200c48:	fd842783          	lw	a5,-40(s0)
ffffffe000200c4c:	00379793          	slli	a5,a5,0x3
ffffffe000200c50:	00f707b3          	add	a5,a4,a5
ffffffe000200c54:	0007b783          	ld	a5,0(a5)
ffffffe000200c58:	0007b783          	ld	a5,0(a5)
ffffffe000200c5c:	02079e63          	bnez	a5,ffffffe000200c98 <schedule+0x144>
                 task[i]->counter = task[i]->priority;
ffffffe000200c60:	00008717          	auipc	a4,0x8
ffffffe000200c64:	3d070713          	addi	a4,a4,976 # ffffffe000209030 <task>
ffffffe000200c68:	fd842783          	lw	a5,-40(s0)
ffffffe000200c6c:	00379793          	slli	a5,a5,0x3
ffffffe000200c70:	00f707b3          	add	a5,a4,a5
ffffffe000200c74:	0007b703          	ld	a4,0(a5)
ffffffe000200c78:	00008697          	auipc	a3,0x8
ffffffe000200c7c:	3b868693          	addi	a3,a3,952 # ffffffe000209030 <task>
ffffffe000200c80:	fd842783          	lw	a5,-40(s0)
ffffffe000200c84:	00379793          	slli	a5,a5,0x3
ffffffe000200c88:	00f687b3          	add	a5,a3,a5
ffffffe000200c8c:	0007b783          	ld	a5,0(a5)
ffffffe000200c90:	01073703          	ld	a4,16(a4)
ffffffe000200c94:	00e7b423          	sd	a4,8(a5)
         for (int i = 1; i < NR_TASKS; i++) {
ffffffe000200c98:	fd842783          	lw	a5,-40(s0)
ffffffe000200c9c:	0017879b          	addiw	a5,a5,1
ffffffe000200ca0:	fcf42c23          	sw	a5,-40(s0)
ffffffe000200ca4:	fd842783          	lw	a5,-40(s0)
ffffffe000200ca8:	0007871b          	sext.w	a4,a5
ffffffe000200cac:	00400793          	li	a5,4
ffffffe000200cb0:	f8e7d8e3          	bge	a5,a4,ffffffe000200c40 <schedule+0xec>
     while (1) {
ffffffe000200cb4:	eb1ff06f          	j	ffffffe000200b64 <schedule+0x10>
             }
         }
     }
}
ffffffe000200cb8:	02813083          	ld	ra,40(sp)
ffffffe000200cbc:	02013403          	ld	s0,32(sp)
ffffffe000200cc0:	03010113          	addi	sp,sp,48
ffffffe000200cc4:	00008067          	ret

ffffffe000200cc8 <do_timer>:



void do_timer(void) {
ffffffe000200cc8:	ff010113          	addi	sp,sp,-16
ffffffe000200ccc:	00113423          	sd	ra,8(sp)
ffffffe000200cd0:	00813023          	sd	s0,0(sp)
ffffffe000200cd4:	01010413          	addi	s0,sp,16
    if (current == idle || current->counter == 0) {
ffffffe000200cd8:	00008797          	auipc	a5,0x8
ffffffe000200cdc:	33878793          	addi	a5,a5,824 # ffffffe000209010 <current>
ffffffe000200ce0:	0007b703          	ld	a4,0(a5)
ffffffe000200ce4:	00008797          	auipc	a5,0x8
ffffffe000200ce8:	32478793          	addi	a5,a5,804 # ffffffe000209008 <idle>
ffffffe000200cec:	0007b783          	ld	a5,0(a5)
ffffffe000200cf0:	00f70c63          	beq	a4,a5,ffffffe000200d08 <do_timer+0x40>
ffffffe000200cf4:	00008797          	auipc	a5,0x8
ffffffe000200cf8:	31c78793          	addi	a5,a5,796 # ffffffe000209010 <current>
ffffffe000200cfc:	0007b783          	ld	a5,0(a5)
ffffffe000200d00:	0087b783          	ld	a5,8(a5)
ffffffe000200d04:	00079663          	bnez	a5,ffffffe000200d10 <do_timer+0x48>
        schedule();
ffffffe000200d08:	e4dff0ef          	jal	ffffffe000200b54 <schedule>
        return;
ffffffe000200d0c:	0340006f          	j	ffffffe000200d40 <do_timer+0x78>
    }

    current->counter--;
ffffffe000200d10:	00008797          	auipc	a5,0x8
ffffffe000200d14:	30078793          	addi	a5,a5,768 # ffffffe000209010 <current>
ffffffe000200d18:	0007b783          	ld	a5,0(a5)
ffffffe000200d1c:	0087b703          	ld	a4,8(a5)
ffffffe000200d20:	fff70713          	addi	a4,a4,-1
ffffffe000200d24:	00e7b423          	sd	a4,8(a5)

    if (current->counter == 0) {
ffffffe000200d28:	00008797          	auipc	a5,0x8
ffffffe000200d2c:	2e878793          	addi	a5,a5,744 # ffffffe000209010 <current>
ffffffe000200d30:	0007b783          	ld	a5,0(a5)
ffffffe000200d34:	0087b783          	ld	a5,8(a5)
ffffffe000200d38:	00079463          	bnez	a5,ffffffe000200d40 <do_timer+0x78>
       schedule();
ffffffe000200d3c:	e19ff0ef          	jal	ffffffe000200b54 <schedule>
    }
}
ffffffe000200d40:	00813083          	ld	ra,8(sp)
ffffffe000200d44:	00013403          	ld	s0,0(sp)
ffffffe000200d48:	01010113          	addi	sp,sp,16
ffffffe000200d4c:	00008067          	ret

ffffffe000200d50 <switch_to>:


void switch_to(struct task_struct *next) {
ffffffe000200d50:	fc010113          	addi	sp,sp,-64
ffffffe000200d54:	02113c23          	sd	ra,56(sp)
ffffffe000200d58:	02813823          	sd	s0,48(sp)
ffffffe000200d5c:	03213423          	sd	s2,40(sp)
ffffffe000200d60:	04010413          	addi	s0,sp,64
ffffffe000200d64:	fca43423          	sd	a0,-56(s0)
    if (current == next) {
ffffffe000200d68:	00008797          	auipc	a5,0x8
ffffffe000200d6c:	2a878793          	addi	a5,a5,680 # ffffffe000209010 <current>
ffffffe000200d70:	0007b783          	ld	a5,0(a5)
ffffffe000200d74:	fc843703          	ld	a4,-56(s0)
ffffffe000200d78:	08f70c63          	beq	a4,a5,ffffffe000200e10 <switch_to+0xc0>
        return;
    }
    printk("switch to [PID = %d PRIORITY = %d COUNTER = %d]\n",
ffffffe000200d7c:	fc843783          	ld	a5,-56(s0)
ffffffe000200d80:	0187b703          	ld	a4,24(a5)
ffffffe000200d84:	fc843783          	ld	a5,-56(s0)
ffffffe000200d88:	0107b603          	ld	a2,16(a5)
ffffffe000200d8c:	fc843783          	ld	a5,-56(s0)
ffffffe000200d90:	0087b783          	ld	a5,8(a5)
ffffffe000200d94:	00078693          	mv	a3,a5
ffffffe000200d98:	00070593          	mv	a1,a4
ffffffe000200d9c:	00003517          	auipc	a0,0x3
ffffffe000200da0:	29450513          	addi	a0,a0,660 # ffffffe000204030 <_srodata+0x30>
ffffffe000200da4:	45c020ef          	jal	ffffffe000203200 <printk>
           next->pid, next->priority, next->counter);

    struct task_struct *prev = current;
ffffffe000200da8:	00008797          	auipc	a5,0x8
ffffffe000200dac:	26878793          	addi	a5,a5,616 # ffffffe000209010 <current>
ffffffe000200db0:	0007b783          	ld	a5,0(a5)
ffffffe000200db4:	fcf43c23          	sd	a5,-40(s0)
    current = next;
ffffffe000200db8:	00008797          	auipc	a5,0x8
ffffffe000200dbc:	25878793          	addi	a5,a5,600 # ffffffe000209010 <current>
ffffffe000200dc0:	fc843703          	ld	a4,-56(s0)
ffffffe000200dc4:	00e7b023          	sd	a4,0(a5)

    register uint64_t probe asm("s2") = 0xA5A50000UL | prev->pid;
ffffffe000200dc8:	fd843783          	ld	a5,-40(s0)
ffffffe000200dcc:	0187b703          	ld	a4,24(a5)
ffffffe000200dd0:	0a5a57b7          	lui	a5,0xa5a5
ffffffe000200dd4:	00479793          	slli	a5,a5,0x4
ffffffe000200dd8:	00f767b3          	or	a5,a4,a5
ffffffe000200ddc:	00078913          	mv	s2,a5
    asm volatile("" : "+r"(probe));
    __switch_to(prev, next);
ffffffe000200de0:	fc843583          	ld	a1,-56(s0)
ffffffe000200de4:	fd843503          	ld	a0,-40(s0)
ffffffe000200de8:	ac8ff0ef          	jal	ffffffe0002000b0 <__switch_to>

    asm volatile("" : "+r"(probe));
    printk("Resumed PID %d; probe = %lx\n", prev->pid, probe);
ffffffe000200dec:	fd843783          	ld	a5,-40(s0)
ffffffe000200df0:	0187b783          	ld	a5,24(a5) # a5a5018 <PHY_SIZE+0x25a5018>
ffffffe000200df4:	00090713          	mv	a4,s2
ffffffe000200df8:	00070613          	mv	a2,a4
ffffffe000200dfc:	00078593          	mv	a1,a5
ffffffe000200e00:	00003517          	auipc	a0,0x3
ffffffe000200e04:	26850513          	addi	a0,a0,616 # ffffffe000204068 <_srodata+0x68>
ffffffe000200e08:	3f8020ef          	jal	ffffffe000203200 <printk>
ffffffe000200e0c:	0080006f          	j	ffffffe000200e14 <switch_to+0xc4>
        return;
ffffffe000200e10:	00000013          	nop

}
ffffffe000200e14:	03813083          	ld	ra,56(sp)
ffffffe000200e18:	03013403          	ld	s0,48(sp)
ffffffe000200e1c:	02813903          	ld	s2,40(sp)
ffffffe000200e20:	04010113          	addi	sp,sp,64
ffffffe000200e24:	00008067          	ret

ffffffe000200e28 <task_init>:

void task_init() {
ffffffe000200e28:	fb010113          	addi	sp,sp,-80
ffffffe000200e2c:	04113423          	sd	ra,72(sp)
ffffffe000200e30:	04813023          	sd	s0,64(sp)
ffffffe000200e34:	02913c23          	sd	s1,56(sp)
ffffffe000200e38:	05010413          	addi	s0,sp,80
    srand(2024);
ffffffe000200e3c:	7e800513          	li	a0,2024
ffffffe000200e40:	440020ef          	jal	ffffffe000203280 <srand>

    idle = (struct task_struct *) kalloc();
ffffffe000200e44:	bc1ff0ef          	jal	ffffffe000200a04 <kalloc>
ffffffe000200e48:	00050713          	mv	a4,a0
ffffffe000200e4c:	00008797          	auipc	a5,0x8
ffffffe000200e50:	1bc78793          	addi	a5,a5,444 # ffffffe000209008 <idle>
ffffffe000200e54:	00e7b023          	sd	a4,0(a5)
    if (idle == 0) {
ffffffe000200e58:	00008797          	auipc	a5,0x8
ffffffe000200e5c:	1b078793          	addi	a5,a5,432 # ffffffe000209008 <idle>
ffffffe000200e60:	0007b783          	ld	a5,0(a5)
ffffffe000200e64:	00079a63          	bnez	a5,ffffffe000200e78 <task_init+0x50>
        printk("task_init: failed to allocate idle task\n");
ffffffe000200e68:	00003517          	auipc	a0,0x3
ffffffe000200e6c:	22050513          	addi	a0,a0,544 # ffffffe000204088 <_srodata+0x88>
ffffffe000200e70:	390020ef          	jal	ffffffe000203200 <printk>
        return;
ffffffe000200e74:	50c0006f          	j	ffffffe000201380 <task_init+0x558>
    }
    idle->state = TASK_RUNNING;
ffffffe000200e78:	00008797          	auipc	a5,0x8
ffffffe000200e7c:	19078793          	addi	a5,a5,400 # ffffffe000209008 <idle>
ffffffe000200e80:	0007b783          	ld	a5,0(a5)
ffffffe000200e84:	0007b023          	sd	zero,0(a5)
    idle->counter = 0;
ffffffe000200e88:	00008797          	auipc	a5,0x8
ffffffe000200e8c:	18078793          	addi	a5,a5,384 # ffffffe000209008 <idle>
ffffffe000200e90:	0007b783          	ld	a5,0(a5)
ffffffe000200e94:	0007b423          	sd	zero,8(a5)
    idle->priority = 0;
ffffffe000200e98:	00008797          	auipc	a5,0x8
ffffffe000200e9c:	17078793          	addi	a5,a5,368 # ffffffe000209008 <idle>
ffffffe000200ea0:	0007b783          	ld	a5,0(a5)
ffffffe000200ea4:	0007b823          	sd	zero,16(a5)
    idle->pid = 0;
ffffffe000200ea8:	00008797          	auipc	a5,0x8
ffffffe000200eac:	16078793          	addi	a5,a5,352 # ffffffe000209008 <idle>
ffffffe000200eb0:	0007b783          	ld	a5,0(a5)
ffffffe000200eb4:	0007bc23          	sd	zero,24(a5)
    idle->pgd = swapper_pg_dir;
ffffffe000200eb8:	00008797          	auipc	a5,0x8
ffffffe000200ebc:	15078793          	addi	a5,a5,336 # ffffffe000209008 <idle>
ffffffe000200ec0:	0007b783          	ld	a5,0(a5)
ffffffe000200ec4:	0000a717          	auipc	a4,0xa
ffffffe000200ec8:	13c70713          	addi	a4,a4,316 # ffffffe00020b000 <swapper_pg_dir>
ffffffe000200ecc:	0ae7b423          	sd	a4,168(a5)

    current = idle;
ffffffe000200ed0:	00008797          	auipc	a5,0x8
ffffffe000200ed4:	13878793          	addi	a5,a5,312 # ffffffe000209008 <idle>
ffffffe000200ed8:	0007b703          	ld	a4,0(a5)
ffffffe000200edc:	00008797          	auipc	a5,0x8
ffffffe000200ee0:	13478793          	addi	a5,a5,308 # ffffffe000209010 <current>
ffffffe000200ee4:	00e7b023          	sd	a4,0(a5)
    task[0] = idle;	
ffffffe000200ee8:	00008797          	auipc	a5,0x8
ffffffe000200eec:	12078793          	addi	a5,a5,288 # ffffffe000209008 <idle>
ffffffe000200ef0:	0007b703          	ld	a4,0(a5)
ffffffe000200ef4:	00008797          	auipc	a5,0x8
ffffffe000200ef8:	13c78793          	addi	a5,a5,316 # ffffffe000209030 <task>
ffffffe000200efc:	00e7b023          	sd	a4,0(a5)

    //_sramdisk now points to the ELF file, rather than a raw executable.
    Elf64_Ehdr *ehdr = (Elf64_Ehdr *)_sramdisk;
ffffffe000200f00:	00005797          	auipc	a5,0x5
ffffffe000200f04:	10078793          	addi	a5,a5,256 # ffffffe000206000 <_sramdisk>
ffffffe000200f08:	fcf43423          	sd	a5,-56(s0)
    Elf64_Phdr *phdrs =
	(Elf64_Phdr *)(_sramdisk + ehdr->e_phoff);
ffffffe000200f0c:	fc843783          	ld	a5,-56(s0)
ffffffe000200f10:	0207b703          	ld	a4,32(a5)
    Elf64_Phdr *phdrs =
ffffffe000200f14:	00005797          	auipc	a5,0x5
ffffffe000200f18:	0ec78793          	addi	a5,a5,236 # ffffffe000206000 <_sramdisk>
ffffffe000200f1c:	00f707b3          	add	a5,a4,a5
ffffffe000200f20:	fcf43023          	sd	a5,-64(s0)

    for (int i = 1; i < NR_TASKS; i++) {
ffffffe000200f24:	00100793          	li	a5,1
ffffffe000200f28:	fcf42e23          	sw	a5,-36(s0)
ffffffe000200f2c:	4380006f          	j	ffffffe000201364 <task_init+0x53c>
         task[i] = (struct task_struct *)kalloc();
ffffffe000200f30:	ad5ff0ef          	jal	ffffffe000200a04 <kalloc>
ffffffe000200f34:	00050693          	mv	a3,a0
ffffffe000200f38:	00008717          	auipc	a4,0x8
ffffffe000200f3c:	0f870713          	addi	a4,a4,248 # ffffffe000209030 <task>
ffffffe000200f40:	fdc42783          	lw	a5,-36(s0)
ffffffe000200f44:	00379793          	slli	a5,a5,0x3
ffffffe000200f48:	00f707b3          	add	a5,a4,a5
ffffffe000200f4c:	00d7b023          	sd	a3,0(a5)
         if (task[i] == 0) {
ffffffe000200f50:	00008717          	auipc	a4,0x8
ffffffe000200f54:	0e070713          	addi	a4,a4,224 # ffffffe000209030 <task>
ffffffe000200f58:	fdc42783          	lw	a5,-36(s0)
ffffffe000200f5c:	00379793          	slli	a5,a5,0x3
ffffffe000200f60:	00f707b3          	add	a5,a4,a5
ffffffe000200f64:	0007b783          	ld	a5,0(a5)
ffffffe000200f68:	00079a63          	bnez	a5,ffffffe000200f7c <task_init+0x154>
            printk("task_init: failed to allocate task\n");
ffffffe000200f6c:	00003517          	auipc	a0,0x3
ffffffe000200f70:	14c50513          	addi	a0,a0,332 # ffffffe0002040b8 <_srodata+0xb8>
ffffffe000200f74:	28c020ef          	jal	ffffffe000203200 <printk>
            return;
ffffffe000200f78:	4080006f          	j	ffffffe000201380 <task_init+0x558>
         }

        task[i]->mm.mmap = NULL;
ffffffe000200f7c:	00008717          	auipc	a4,0x8
ffffffe000200f80:	0b470713          	addi	a4,a4,180 # ffffffe000209030 <task>
ffffffe000200f84:	fdc42783          	lw	a5,-36(s0)
ffffffe000200f88:	00379793          	slli	a5,a5,0x3
ffffffe000200f8c:	00f707b3          	add	a5,a4,a5
ffffffe000200f90:	0007b783          	ld	a5,0(a5)
ffffffe000200f94:	0a07b823          	sd	zero,176(a5)
	task[i]->pgd = (uint64_t *)alloc_page();
ffffffe000200f98:	00008717          	auipc	a4,0x8
ffffffe000200f9c:	09870713          	addi	a4,a4,152 # ffffffe000209030 <task>
ffffffe000200fa0:	fdc42783          	lw	a5,-36(s0)
ffffffe000200fa4:	00379793          	slli	a5,a5,0x3
ffffffe000200fa8:	00f707b3          	add	a5,a4,a5
ffffffe000200fac:	0007b483          	ld	s1,0(a5)
ffffffe000200fb0:	9e1ff0ef          	jal	ffffffe000200990 <alloc_page>
ffffffe000200fb4:	00050793          	mv	a5,a0
ffffffe000200fb8:	0af4b423          	sd	a5,168(s1)

	if (task[i]->pgd == NULL) {
ffffffe000200fbc:	00008717          	auipc	a4,0x8
ffffffe000200fc0:	07470713          	addi	a4,a4,116 # ffffffe000209030 <task>
ffffffe000200fc4:	fdc42783          	lw	a5,-36(s0)
ffffffe000200fc8:	00379793          	slli	a5,a5,0x3
ffffffe000200fcc:	00f707b3          	add	a5,a4,a5
ffffffe000200fd0:	0007b783          	ld	a5,0(a5)
ffffffe000200fd4:	0a87b783          	ld	a5,168(a5)
ffffffe000200fd8:	02079063          	bnez	a5,ffffffe000200ff8 <task_init+0x1d0>
    		printk("alloc_page failed for task %d\n", i);
ffffffe000200fdc:	fdc42783          	lw	a5,-36(s0)
ffffffe000200fe0:	00078593          	mv	a1,a5
ffffffe000200fe4:	00003517          	auipc	a0,0x3
ffffffe000200fe8:	0fc50513          	addi	a0,a0,252 # ffffffe0002040e0 <_srodata+0xe0>
ffffffe000200fec:	214020ef          	jal	ffffffe000203200 <printk>
    		while (1) { }
ffffffe000200ff0:	00000013          	nop
ffffffe000200ff4:	ffdff06f          	j	ffffffe000200ff0 <task_init+0x1c8>
	}

	printk("copy pgd: dst=%lx src=%lx len=%lx\n",
       		(uint64_t)task[i]->pgd,
ffffffe000200ff8:	00008717          	auipc	a4,0x8
ffffffe000200ffc:	03870713          	addi	a4,a4,56 # ffffffe000209030 <task>
ffffffe000201000:	fdc42783          	lw	a5,-36(s0)
ffffffe000201004:	00379793          	slli	a5,a5,0x3
ffffffe000201008:	00f707b3          	add	a5,a4,a5
ffffffe00020100c:	0007b783          	ld	a5,0(a5)
ffffffe000201010:	0a87b783          	ld	a5,168(a5)
	printk("copy pgd: dst=%lx src=%lx len=%lx\n",
ffffffe000201014:	00078713          	mv	a4,a5
ffffffe000201018:	0000a797          	auipc	a5,0xa
ffffffe00020101c:	fe878793          	addi	a5,a5,-24 # ffffffe00020b000 <swapper_pg_dir>
ffffffe000201020:	000016b7          	lui	a3,0x1
ffffffe000201024:	00078613          	mv	a2,a5
ffffffe000201028:	00070593          	mv	a1,a4
ffffffe00020102c:	00003517          	auipc	a0,0x3
ffffffe000201030:	0d450513          	addi	a0,a0,212 # ffffffe000204100 <_srodata+0x100>
ffffffe000201034:	1cc020ef          	jal	ffffffe000203200 <printk>
       		(uint64_t)swapper_pg_dir,
       		(uint64_t)PGSIZE);
         memcpy(task[i]->pgd, swapper_pg_dir, PGSIZE);
ffffffe000201038:	00008717          	auipc	a4,0x8
ffffffe00020103c:	ff870713          	addi	a4,a4,-8 # ffffffe000209030 <task>
ffffffe000201040:	fdc42783          	lw	a5,-36(s0)
ffffffe000201044:	00379793          	slli	a5,a5,0x3
ffffffe000201048:	00f707b3          	add	a5,a4,a5
ffffffe00020104c:	0007b783          	ld	a5,0(a5)
ffffffe000201050:	0a87b783          	ld	a5,168(a5)
ffffffe000201054:	00001637          	lui	a2,0x1
ffffffe000201058:	0000a597          	auipc	a1,0xa
ffffffe00020105c:	fa858593          	addi	a1,a1,-88 # ffffffe00020b000 <swapper_pg_dir>
ffffffe000201060:	00078513          	mv	a0,a5
ffffffe000201064:	32c020ef          	jal	ffffffe000203390 <memcpy>

         task[i]->state = TASK_RUNNING;
ffffffe000201068:	00008717          	auipc	a4,0x8
ffffffe00020106c:	fc870713          	addi	a4,a4,-56 # ffffffe000209030 <task>
ffffffe000201070:	fdc42783          	lw	a5,-36(s0)
ffffffe000201074:	00379793          	slli	a5,a5,0x3
ffffffe000201078:	00f707b3          	add	a5,a4,a5
ffffffe00020107c:	0007b783          	ld	a5,0(a5)
ffffffe000201080:	0007b023          	sd	zero,0(a5)
         task[i]->counter = 0;
ffffffe000201084:	00008717          	auipc	a4,0x8
ffffffe000201088:	fac70713          	addi	a4,a4,-84 # ffffffe000209030 <task>
ffffffe00020108c:	fdc42783          	lw	a5,-36(s0)
ffffffe000201090:	00379793          	slli	a5,a5,0x3
ffffffe000201094:	00f707b3          	add	a5,a4,a5
ffffffe000201098:	0007b783          	ld	a5,0(a5)
ffffffe00020109c:	0007b423          	sd	zero,8(a5)
         task[i]->priority = 
             rand() % (PRIORITY_MAX - PRIORITY_MIN + 1) + PRIORITY_MIN;
ffffffe0002010a0:	224020ef          	jal	ffffffe0002032c4 <rand>
ffffffe0002010a4:	00050793          	mv	a5,a0
ffffffe0002010a8:	00078713          	mv	a4,a5
ffffffe0002010ac:	00a00793          	li	a5,10
ffffffe0002010b0:	02f767bb          	remw	a5,a4,a5
ffffffe0002010b4:	0007879b          	sext.w	a5,a5
ffffffe0002010b8:	0017879b          	addiw	a5,a5,1
ffffffe0002010bc:	0007869b          	sext.w	a3,a5
         task[i]->priority = 
ffffffe0002010c0:	00008717          	auipc	a4,0x8
ffffffe0002010c4:	f7070713          	addi	a4,a4,-144 # ffffffe000209030 <task>
ffffffe0002010c8:	fdc42783          	lw	a5,-36(s0)
ffffffe0002010cc:	00379793          	slli	a5,a5,0x3
ffffffe0002010d0:	00f707b3          	add	a5,a4,a5
ffffffe0002010d4:	0007b783          	ld	a5,0(a5)
             rand() % (PRIORITY_MAX - PRIORITY_MIN + 1) + PRIORITY_MIN;
ffffffe0002010d8:	00068713          	mv	a4,a3
         task[i]->priority = 
ffffffe0002010dc:	00e7b823          	sd	a4,16(a5)
         task[i]->pid = i;
ffffffe0002010e0:	00008717          	auipc	a4,0x8
ffffffe0002010e4:	f5070713          	addi	a4,a4,-176 # ffffffe000209030 <task>
ffffffe0002010e8:	fdc42783          	lw	a5,-36(s0)
ffffffe0002010ec:	00379793          	slli	a5,a5,0x3
ffffffe0002010f0:	00f707b3          	add	a5,a4,a5
ffffffe0002010f4:	0007b783          	ld	a5,0(a5)
ffffffe0002010f8:	fdc42703          	lw	a4,-36(s0)
ffffffe0002010fc:	00e7bc23          	sd	a4,24(a5)
         task[i]->thread.ra = (uint64_t)__dummy;
ffffffe000201100:	00008717          	auipc	a4,0x8
ffffffe000201104:	f3070713          	addi	a4,a4,-208 # ffffffe000209030 <task>
ffffffe000201108:	fdc42783          	lw	a5,-36(s0)
ffffffe00020110c:	00379793          	slli	a5,a5,0x3
ffffffe000201110:	00f707b3          	add	a5,a4,a5
ffffffe000201114:	0007b783          	ld	a5,0(a5)
ffffffe000201118:	fffff717          	auipc	a4,0xfffff
ffffffe00020111c:	06470713          	addi	a4,a4,100 # ffffffe00020017c <__dummy>
ffffffe000201120:	02e7b023          	sd	a4,32(a5)
         task[i]->thread.sp = (uint64_t)task[i] + PGSIZE;
ffffffe000201124:	00008717          	auipc	a4,0x8
ffffffe000201128:	f0c70713          	addi	a4,a4,-244 # ffffffe000209030 <task>
ffffffe00020112c:	fdc42783          	lw	a5,-36(s0)
ffffffe000201130:	00379793          	slli	a5,a5,0x3
ffffffe000201134:	00f707b3          	add	a5,a4,a5
ffffffe000201138:	0007b783          	ld	a5,0(a5)
ffffffe00020113c:	00078693          	mv	a3,a5
ffffffe000201140:	00008717          	auipc	a4,0x8
ffffffe000201144:	ef070713          	addi	a4,a4,-272 # ffffffe000209030 <task>
ffffffe000201148:	fdc42783          	lw	a5,-36(s0)
ffffffe00020114c:	00379793          	slli	a5,a5,0x3
ffffffe000201150:	00f707b3          	add	a5,a4,a5
ffffffe000201154:	0007b783          	ld	a5,0(a5)
ffffffe000201158:	00001737          	lui	a4,0x1
ffffffe00020115c:	00e68733          	add	a4,a3,a4
ffffffe000201160:	02e7b423          	sd	a4,40(a5)

         task[i]->thread.sepc = ehdr->e_entry;
ffffffe000201164:	00008717          	auipc	a4,0x8
ffffffe000201168:	ecc70713          	addi	a4,a4,-308 # ffffffe000209030 <task>
ffffffe00020116c:	fdc42783          	lw	a5,-36(s0)
ffffffe000201170:	00379793          	slli	a5,a5,0x3
ffffffe000201174:	00f707b3          	add	a5,a4,a5
ffffffe000201178:	0007b783          	ld	a5,0(a5)
ffffffe00020117c:	fc843703          	ld	a4,-56(s0)
ffffffe000201180:	01873703          	ld	a4,24(a4)
ffffffe000201184:	08e7b823          	sd	a4,144(a5)
         task[i]->thread.sstatus = get_user_sstatus();
ffffffe000201188:	00008717          	auipc	a4,0x8
ffffffe00020118c:	ea870713          	addi	a4,a4,-344 # ffffffe000209030 <task>
ffffffe000201190:	fdc42783          	lw	a5,-36(s0)
ffffffe000201194:	00379793          	slli	a5,a5,0x3
ffffffe000201198:	00f707b3          	add	a5,a4,a5
ffffffe00020119c:	0007b483          	ld	s1,0(a5)
ffffffe0002011a0:	971ff0ef          	jal	ffffffe000200b10 <get_user_sstatus>
ffffffe0002011a4:	00050793          	mv	a5,a0
ffffffe0002011a8:	08f4bc23          	sd	a5,152(s1)
         task[i]->thread.sscratch = USER_END;
ffffffe0002011ac:	00008717          	auipc	a4,0x8
ffffffe0002011b0:	e8470713          	addi	a4,a4,-380 # ffffffe000209030 <task>
ffffffe0002011b4:	fdc42783          	lw	a5,-36(s0)
ffffffe0002011b8:	00379793          	slli	a5,a5,0x3
ffffffe0002011bc:	00f707b3          	add	a5,a4,a5
ffffffe0002011c0:	0007b783          	ld	a5,0(a5)
ffffffe0002011c4:	00100713          	li	a4,1
ffffffe0002011c8:	02671713          	slli	a4,a4,0x26
ffffffe0002011cc:	0ae7b023          	sd	a4,160(a5)

         // Load each PT_Load segment into private physical memory, map it at its specified
         // user virtual address and zero its BSS.
         for (int j = 0; j < ehdr->e_phnum; j++) {
ffffffe0002011d0:	fc042c23          	sw	zero,-40(s0)
ffffffe0002011d4:	1180006f          	j	ffffffe0002012ec <task_init+0x4c4>
            Elf64_Phdr *phdr = &phdrs[j];
ffffffe0002011d8:	fd842703          	lw	a4,-40(s0)
ffffffe0002011dc:	00070793          	mv	a5,a4
ffffffe0002011e0:	00379793          	slli	a5,a5,0x3
ffffffe0002011e4:	40e787b3          	sub	a5,a5,a4
ffffffe0002011e8:	00379793          	slli	a5,a5,0x3
ffffffe0002011ec:	00078713          	mv	a4,a5
ffffffe0002011f0:	fc043783          	ld	a5,-64(s0)
ffffffe0002011f4:	00e787b3          	add	a5,a5,a4
ffffffe0002011f8:	faf43c23          	sd	a5,-72(s0)

    	    if (phdr->p_type != PT_LOAD || phdr->p_memsz == 0) {
ffffffe0002011fc:	fb843783          	ld	a5,-72(s0)
ffffffe000201200:	0007a783          	lw	a5,0(a5)
ffffffe000201204:	00078713          	mv	a4,a5
ffffffe000201208:	00100793          	li	a5,1
ffffffe00020120c:	0cf71863          	bne	a4,a5,ffffffe0002012dc <task_init+0x4b4>
ffffffe000201210:	fb843783          	ld	a5,-72(s0)
ffffffe000201214:	0287b783          	ld	a5,40(a5)
ffffffe000201218:	0c078263          	beqz	a5,ffffffe0002012dc <task_init+0x4b4>
        	continue;
    	    }

    	    uint64_t vm_flags = 0;
ffffffe00020121c:	fc043823          	sd	zero,-48(s0)

    	    if (phdr->p_flags & PF_R) vm_flags |= VM_READ;
ffffffe000201220:	fb843783          	ld	a5,-72(s0)
ffffffe000201224:	0047a783          	lw	a5,4(a5)
ffffffe000201228:	0047f793          	andi	a5,a5,4
ffffffe00020122c:	0007879b          	sext.w	a5,a5
ffffffe000201230:	00078863          	beqz	a5,ffffffe000201240 <task_init+0x418>
ffffffe000201234:	fd043783          	ld	a5,-48(s0)
ffffffe000201238:	0027e793          	ori	a5,a5,2
ffffffe00020123c:	fcf43823          	sd	a5,-48(s0)
    	    if (phdr->p_flags & PF_W) vm_flags |= VM_WRITE;
ffffffe000201240:	fb843783          	ld	a5,-72(s0)
ffffffe000201244:	0047a783          	lw	a5,4(a5)
ffffffe000201248:	0027f793          	andi	a5,a5,2
ffffffe00020124c:	0007879b          	sext.w	a5,a5
ffffffe000201250:	00078863          	beqz	a5,ffffffe000201260 <task_init+0x438>
ffffffe000201254:	fd043783          	ld	a5,-48(s0)
ffffffe000201258:	0047e793          	ori	a5,a5,4
ffffffe00020125c:	fcf43823          	sd	a5,-48(s0)
    	    if (phdr->p_flags & PF_X) vm_flags |= VM_EXEC;
ffffffe000201260:	fb843783          	ld	a5,-72(s0)
ffffffe000201264:	0047a783          	lw	a5,4(a5)
ffffffe000201268:	0017f793          	andi	a5,a5,1
ffffffe00020126c:	0007879b          	sext.w	a5,a5
ffffffe000201270:	00078863          	beqz	a5,ffffffe000201280 <task_init+0x458>
ffffffe000201274:	fd043783          	ld	a5,-48(s0)
ffffffe000201278:	0087e793          	ori	a5,a5,8
ffffffe00020127c:	fcf43823          	sd	a5,-48(s0)

    	    if (do_mmap(&task[i]->mm,
ffffffe000201280:	00008717          	auipc	a4,0x8
ffffffe000201284:	db070713          	addi	a4,a4,-592 # ffffffe000209030 <task>
ffffffe000201288:	fdc42783          	lw	a5,-36(s0)
ffffffe00020128c:	00379793          	slli	a5,a5,0x3
ffffffe000201290:	00f707b3          	add	a5,a4,a5
ffffffe000201294:	0007b783          	ld	a5,0(a5)
ffffffe000201298:	0b078513          	addi	a0,a5,176
ffffffe00020129c:	fb843783          	ld	a5,-72(s0)
ffffffe0002012a0:	0107b583          	ld	a1,16(a5)
ffffffe0002012a4:	fb843783          	ld	a5,-72(s0)
ffffffe0002012a8:	0287b603          	ld	a2,40(a5)
ffffffe0002012ac:	fb843783          	ld	a5,-72(s0)
ffffffe0002012b0:	0087b683          	ld	a3,8(a5)
ffffffe0002012b4:	fb843783          	ld	a5,-72(s0)
ffffffe0002012b8:	0207b703          	ld	a4,32(a5)
ffffffe0002012bc:	fd043783          	ld	a5,-48(s0)
ffffffe0002012c0:	23c000ef          	jal	ffffffe0002014fc <do_mmap>
ffffffe0002012c4:	00050793          	mv	a5,a0
ffffffe0002012c8:	00079c63          	bnez	a5,ffffffe0002012e0 <task_init+0x4b8>
                	phdr->p_vaddr,
                	phdr->p_memsz,
                	phdr->p_offset,
                	phdr->p_filesz,
                	vm_flags) == 0) {
        	printk("task_init: failed to create ELF VMA\n");
ffffffe0002012cc:	00003517          	auipc	a0,0x3
ffffffe0002012d0:	e5c50513          	addi	a0,a0,-420 # ffffffe000204128 <_srodata+0x128>
ffffffe0002012d4:	72d010ef          	jal	ffffffe000203200 <printk>
        	return;
ffffffe0002012d8:	0a80006f          	j	ffffffe000201380 <task_init+0x558>
        	continue;
ffffffe0002012dc:	00000013          	nop
         for (int j = 0; j < ehdr->e_phnum; j++) {
ffffffe0002012e0:	fd842783          	lw	a5,-40(s0)
ffffffe0002012e4:	0017879b          	addiw	a5,a5,1
ffffffe0002012e8:	fcf42c23          	sw	a5,-40(s0)
ffffffe0002012ec:	fc843783          	ld	a5,-56(s0)
ffffffe0002012f0:	0387d783          	lhu	a5,56(a5)
ffffffe0002012f4:	0007871b          	sext.w	a4,a5
ffffffe0002012f8:	fd842783          	lw	a5,-40(s0)
ffffffe0002012fc:	0007879b          	sext.w	a5,a5
ffffffe000201300:	ece7cce3          	blt	a5,a4,ffffffe0002011d8 <task_init+0x3b0>
    	    }
        }

        // Give each task a private user stack at the top of user space.
        if (do_mmap(&task[i]->mm,
ffffffe000201304:	00008717          	auipc	a4,0x8
ffffffe000201308:	d2c70713          	addi	a4,a4,-724 # ffffffe000209030 <task>
ffffffe00020130c:	fdc42783          	lw	a5,-36(s0)
ffffffe000201310:	00379793          	slli	a5,a5,0x3
ffffffe000201314:	00f707b3          	add	a5,a4,a5
ffffffe000201318:	0007b783          	ld	a5,0(a5)
ffffffe00020131c:	0b078513          	addi	a0,a5,176
ffffffe000201320:	00700793          	li	a5,7
ffffffe000201324:	00000713          	li	a4,0
ffffffe000201328:	00000693          	li	a3,0
ffffffe00020132c:	00001637          	lui	a2,0x1
ffffffe000201330:	040005b7          	lui	a1,0x4000
ffffffe000201334:	fff58593          	addi	a1,a1,-1 # 3ffffff <OPENSBI_SIZE+0x3dfffff>
ffffffe000201338:	00c59593          	slli	a1,a1,0xc
ffffffe00020133c:	1c0000ef          	jal	ffffffe0002014fc <do_mmap>
ffffffe000201340:	00050793          	mv	a5,a0
ffffffe000201344:	00079a63          	bnez	a5,ffffffe000201358 <task_init+0x530>
            	    USER_END - PGSIZE,
            	    PGSIZE,
            	    0,
            	    0,
            	    VM_ANON | VM_READ | VM_WRITE) == 0) {
    	    printk("task_init: failed to create stack VMA\n");
ffffffe000201348:	00003517          	auipc	a0,0x3
ffffffe00020134c:	e0850513          	addi	a0,a0,-504 # ffffffe000204150 <_srodata+0x150>
ffffffe000201350:	6b1010ef          	jal	ffffffe000203200 <printk>
    	    return;
ffffffe000201354:	02c0006f          	j	ffffffe000201380 <task_init+0x558>
    for (int i = 1; i < NR_TASKS; i++) {
ffffffe000201358:	fdc42783          	lw	a5,-36(s0)
ffffffe00020135c:	0017879b          	addiw	a5,a5,1
ffffffe000201360:	fcf42e23          	sw	a5,-36(s0)
ffffffe000201364:	fdc42783          	lw	a5,-36(s0)
ffffffe000201368:	0007871b          	sext.w	a4,a5
ffffffe00020136c:	00400793          	li	a5,4
ffffffe000201370:	bce7d0e3          	bge	a5,a4,ffffffe000200f30 <task_init+0x108>
	}

     }

    printk("...task_init done!\n");
ffffffe000201374:	00003517          	auipc	a0,0x3
ffffffe000201378:	e0450513          	addi	a0,a0,-508 # ffffffe000204178 <_srodata+0x178>
ffffffe00020137c:	685010ef          	jal	ffffffe000203200 <printk>
}
ffffffe000201380:	04813083          	ld	ra,72(sp)
ffffffe000201384:	04013403          	ld	s0,64(sp)
ffffffe000201388:	03813483          	ld	s1,56(sp)
ffffffe00020138c:	05010113          	addi	sp,sp,80
ffffffe000201390:	00008067          	ret

ffffffe000201394 <dummy>:
int tasks_output_index = 0;
char expected_output[] = "2222222222111111133334222222222211111113";
#include "sbi.h"
#endif

void dummy() {
ffffffe000201394:	fd010113          	addi	sp,sp,-48
ffffffe000201398:	02113423          	sd	ra,40(sp)
ffffffe00020139c:	02813023          	sd	s0,32(sp)
ffffffe0002013a0:	03010413          	addi	s0,sp,48
    uint64_t MOD = 1000000007;
ffffffe0002013a4:	3b9ad7b7          	lui	a5,0x3b9ad
ffffffe0002013a8:	a0778793          	addi	a5,a5,-1529 # 3b9aca07 <PHY_SIZE+0x339aca07>
ffffffe0002013ac:	fcf43c23          	sd	a5,-40(s0)
    uint64_t auto_inc_local_var = 0;
ffffffe0002013b0:	fe043423          	sd	zero,-24(s0)
    int last_counter = -1;
ffffffe0002013b4:	fff00793          	li	a5,-1
ffffffe0002013b8:	fef42223          	sw	a5,-28(s0)
    while (1) {
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
ffffffe0002013bc:	fe442783          	lw	a5,-28(s0)
ffffffe0002013c0:	0007871b          	sext.w	a4,a5
ffffffe0002013c4:	fff00793          	li	a5,-1
ffffffe0002013c8:	00f70e63          	beq	a4,a5,ffffffe0002013e4 <dummy+0x50>
ffffffe0002013cc:	00008797          	auipc	a5,0x8
ffffffe0002013d0:	c4478793          	addi	a5,a5,-956 # ffffffe000209010 <current>
ffffffe0002013d4:	0007b783          	ld	a5,0(a5)
ffffffe0002013d8:	0087b703          	ld	a4,8(a5)
ffffffe0002013dc:	fe442783          	lw	a5,-28(s0)
ffffffe0002013e0:	fcf70ee3          	beq	a4,a5,ffffffe0002013bc <dummy+0x28>
ffffffe0002013e4:	00008797          	auipc	a5,0x8
ffffffe0002013e8:	c2c78793          	addi	a5,a5,-980 # ffffffe000209010 <current>
ffffffe0002013ec:	0007b783          	ld	a5,0(a5)
ffffffe0002013f0:	0087b783          	ld	a5,8(a5)
ffffffe0002013f4:	fc0784e3          	beqz	a5,ffffffe0002013bc <dummy+0x28>
            if (current->counter == 1) {
ffffffe0002013f8:	00008797          	auipc	a5,0x8
ffffffe0002013fc:	c1878793          	addi	a5,a5,-1000 # ffffffe000209010 <current>
ffffffe000201400:	0007b783          	ld	a5,0(a5)
ffffffe000201404:	0087b703          	ld	a4,8(a5)
ffffffe000201408:	00100793          	li	a5,1
ffffffe00020140c:	00f71e63          	bne	a4,a5,ffffffe000201428 <dummy+0x94>
                --(current->counter);   // forced the counter to be zero if this thread is going to be scheduled
ffffffe000201410:	00008797          	auipc	a5,0x8
ffffffe000201414:	c0078793          	addi	a5,a5,-1024 # ffffffe000209010 <current>
ffffffe000201418:	0007b783          	ld	a5,0(a5)
ffffffe00020141c:	0087b703          	ld	a4,8(a5)
ffffffe000201420:	fff70713          	addi	a4,a4,-1
ffffffe000201424:	00e7b423          	sd	a4,8(a5)
            }                           // in case that the new counter is also 1, leading the information not printed.
            last_counter = current->counter;
ffffffe000201428:	00008797          	auipc	a5,0x8
ffffffe00020142c:	be878793          	addi	a5,a5,-1048 # ffffffe000209010 <current>
ffffffe000201430:	0007b783          	ld	a5,0(a5)
ffffffe000201434:	0087b783          	ld	a5,8(a5)
ffffffe000201438:	fef42223          	sw	a5,-28(s0)
            auto_inc_local_var = (auto_inc_local_var + 1) % MOD;
ffffffe00020143c:	fe843783          	ld	a5,-24(s0)
ffffffe000201440:	00178713          	addi	a4,a5,1
ffffffe000201444:	fd843783          	ld	a5,-40(s0)
ffffffe000201448:	02f777b3          	remu	a5,a4,a5
ffffffe00020144c:	fef43423          	sd	a5,-24(s0)
            printk("[PID = %d] is running. auto_inc_local_var = %d\n", current->pid, auto_inc_local_var);
ffffffe000201450:	00008797          	auipc	a5,0x8
ffffffe000201454:	bc078793          	addi	a5,a5,-1088 # ffffffe000209010 <current>
ffffffe000201458:	0007b783          	ld	a5,0(a5)
ffffffe00020145c:	0187b783          	ld	a5,24(a5)
ffffffe000201460:	fe843603          	ld	a2,-24(s0)
ffffffe000201464:	00078593          	mv	a1,a5
ffffffe000201468:	00003517          	auipc	a0,0x3
ffffffe00020146c:	d2850513          	addi	a0,a0,-728 # ffffffe000204190 <_srodata+0x190>
ffffffe000201470:	591010ef          	jal	ffffffe000203200 <printk>
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
ffffffe000201474:	f49ff06f          	j	ffffffe0002013bc <dummy+0x28>

ffffffe000201478 <find_vma>:
            #endif
        }
    }
}

struct vm_area_struct *find_vma(struct mm_struct *mm, uint64_t addr) {
ffffffe000201478:	fd010113          	addi	sp,sp,-48
ffffffe00020147c:	02813423          	sd	s0,40(sp)
ffffffe000201480:	03010413          	addi	s0,sp,48
ffffffe000201484:	fca43c23          	sd	a0,-40(s0)
ffffffe000201488:	fcb43823          	sd	a1,-48(s0)

    if  (mm == NULL) {
ffffffe00020148c:	fd843783          	ld	a5,-40(s0)
ffffffe000201490:	00079663          	bnez	a5,ffffffe00020149c <find_vma+0x24>
	return NULL;
ffffffe000201494:	00000793          	li	a5,0
ffffffe000201498:	0540006f          	j	ffffffe0002014ec <find_vma+0x74>
    }

    for (struct vm_area_struct *vma = mm->mmap;
ffffffe00020149c:	fd843783          	ld	a5,-40(s0)
ffffffe0002014a0:	0007b783          	ld	a5,0(a5)
ffffffe0002014a4:	fef43423          	sd	a5,-24(s0)
ffffffe0002014a8:	0380006f          	j	ffffffe0002014e0 <find_vma+0x68>
         vma != NULL;
         vma = vma->vm_next) {
        if (vma->vm_start <= addr && addr < vma->vm_end) {
ffffffe0002014ac:	fe843783          	ld	a5,-24(s0)
ffffffe0002014b0:	0087b783          	ld	a5,8(a5)
ffffffe0002014b4:	fd043703          	ld	a4,-48(s0)
ffffffe0002014b8:	00f76e63          	bltu	a4,a5,ffffffe0002014d4 <find_vma+0x5c>
ffffffe0002014bc:	fe843783          	ld	a5,-24(s0)
ffffffe0002014c0:	0107b783          	ld	a5,16(a5)
ffffffe0002014c4:	fd043703          	ld	a4,-48(s0)
ffffffe0002014c8:	00f77663          	bgeu	a4,a5,ffffffe0002014d4 <find_vma+0x5c>
           return vma;
ffffffe0002014cc:	fe843783          	ld	a5,-24(s0)
ffffffe0002014d0:	01c0006f          	j	ffffffe0002014ec <find_vma+0x74>
         vma = vma->vm_next) {
ffffffe0002014d4:	fe843783          	ld	a5,-24(s0)
ffffffe0002014d8:	0187b783          	ld	a5,24(a5)
ffffffe0002014dc:	fef43423          	sd	a5,-24(s0)
         vma != NULL;
ffffffe0002014e0:	fe843783          	ld	a5,-24(s0)
ffffffe0002014e4:	fc0794e3          	bnez	a5,ffffffe0002014ac <find_vma+0x34>
         }
      }

     return NULL;
ffffffe0002014e8:	00000793          	li	a5,0
}
ffffffe0002014ec:	00078513          	mv	a0,a5
ffffffe0002014f0:	02813403          	ld	s0,40(sp)
ffffffe0002014f4:	03010113          	addi	sp,sp,48
ffffffe0002014f8:	00008067          	ret

ffffffe0002014fc <do_mmap>:

uint64_t do_mmap(struct mm_struct *mm, uint64_t addr, uint64_t len,
                 uint64_t vm_pgoff, uint64_t vm_filesz, uint64_t flags)
{
ffffffe0002014fc:	fb010113          	addi	sp,sp,-80
ffffffe000201500:	04113423          	sd	ra,72(sp)
ffffffe000201504:	04813023          	sd	s0,64(sp)
ffffffe000201508:	05010413          	addi	s0,sp,80
ffffffe00020150c:	fca43c23          	sd	a0,-40(s0)
ffffffe000201510:	fcb43823          	sd	a1,-48(s0)
ffffffe000201514:	fcc43423          	sd	a2,-56(s0)
ffffffe000201518:	fcd43023          	sd	a3,-64(s0)
ffffffe00020151c:	fae43c23          	sd	a4,-72(s0)
ffffffe000201520:	faf43823          	sd	a5,-80(s0)
    if (mm == NULL || len == 0 || addr + len < addr) {
ffffffe000201524:	fd843783          	ld	a5,-40(s0)
ffffffe000201528:	02078063          	beqz	a5,ffffffe000201548 <do_mmap+0x4c>
ffffffe00020152c:	fc843783          	ld	a5,-56(s0)
ffffffe000201530:	00078c63          	beqz	a5,ffffffe000201548 <do_mmap+0x4c>
ffffffe000201534:	fd043703          	ld	a4,-48(s0)
ffffffe000201538:	fc843783          	ld	a5,-56(s0)
ffffffe00020153c:	00f707b3          	add	a5,a4,a5
ffffffe000201540:	fd043703          	ld	a4,-48(s0)
ffffffe000201544:	00e7f663          	bgeu	a5,a4,ffffffe000201550 <do_mmap+0x54>
        return 0;
ffffffe000201548:	00000793          	li	a5,0
ffffffe00020154c:	0b00006f          	j	ffffffe0002015fc <do_mmap+0x100>
    }

    struct vm_area_struct *vma =
        (struct vm_area_struct *)kalloc();
ffffffe000201550:	cb4ff0ef          	jal	ffffffe000200a04 <kalloc>
ffffffe000201554:	fea43423          	sd	a0,-24(s0)

    if (vma == NULL) {
ffffffe000201558:	fe843783          	ld	a5,-24(s0)
ffffffe00020155c:	00079663          	bnez	a5,ffffffe000201568 <do_mmap+0x6c>
        return 0;
ffffffe000201560:	00000793          	li	a5,0
ffffffe000201564:	0980006f          	j	ffffffe0002015fc <do_mmap+0x100>
    }

    vma->vm_mm = mm;
ffffffe000201568:	fe843783          	ld	a5,-24(s0)
ffffffe00020156c:	fd843703          	ld	a4,-40(s0)
ffffffe000201570:	00e7b023          	sd	a4,0(a5)
    vma->vm_start = addr;
ffffffe000201574:	fe843783          	ld	a5,-24(s0)
ffffffe000201578:	fd043703          	ld	a4,-48(s0)
ffffffe00020157c:	00e7b423          	sd	a4,8(a5)
    vma->vm_end = addr + len;
ffffffe000201580:	fd043703          	ld	a4,-48(s0)
ffffffe000201584:	fc843783          	ld	a5,-56(s0)
ffffffe000201588:	00f70733          	add	a4,a4,a5
ffffffe00020158c:	fe843783          	ld	a5,-24(s0)
ffffffe000201590:	00e7b823          	sd	a4,16(a5)
    vma->vm_flags = flags;
ffffffe000201594:	fe843783          	ld	a5,-24(s0)
ffffffe000201598:	fb043703          	ld	a4,-80(s0)
ffffffe00020159c:	02e7b423          	sd	a4,40(a5)
    vma->vm_pgoff = vm_pgoff;
ffffffe0002015a0:	fe843783          	ld	a5,-24(s0)
ffffffe0002015a4:	fc043703          	ld	a4,-64(s0)
ffffffe0002015a8:	02e7b823          	sd	a4,48(a5)
    vma->vm_filesz = vm_filesz;
ffffffe0002015ac:	fe843783          	ld	a5,-24(s0)
ffffffe0002015b0:	fb843703          	ld	a4,-72(s0)
ffffffe0002015b4:	02e7bc23          	sd	a4,56(a5)

    // Insert at the head of the VMA list.
    vma->vm_prev = NULL;
ffffffe0002015b8:	fe843783          	ld	a5,-24(s0)
ffffffe0002015bc:	0207b023          	sd	zero,32(a5)
    vma->vm_next = mm->mmap;
ffffffe0002015c0:	fd843783          	ld	a5,-40(s0)
ffffffe0002015c4:	0007b703          	ld	a4,0(a5)
ffffffe0002015c8:	fe843783          	ld	a5,-24(s0)
ffffffe0002015cc:	00e7bc23          	sd	a4,24(a5)

    if (mm->mmap != NULL) {
ffffffe0002015d0:	fd843783          	ld	a5,-40(s0)
ffffffe0002015d4:	0007b783          	ld	a5,0(a5)
ffffffe0002015d8:	00078a63          	beqz	a5,ffffffe0002015ec <do_mmap+0xf0>
        mm->mmap->vm_prev = vma;
ffffffe0002015dc:	fd843783          	ld	a5,-40(s0)
ffffffe0002015e0:	0007b783          	ld	a5,0(a5)
ffffffe0002015e4:	fe843703          	ld	a4,-24(s0)
ffffffe0002015e8:	02e7b023          	sd	a4,32(a5)
    }

    mm->mmap = vma;
ffffffe0002015ec:	fd843783          	ld	a5,-40(s0)
ffffffe0002015f0:	fe843703          	ld	a4,-24(s0)
ffffffe0002015f4:	00e7b023          	sd	a4,0(a5)

    return addr;
ffffffe0002015f8:	fd043783          	ld	a5,-48(s0)
}
ffffffe0002015fc:	00078513          	mv	a0,a5
ffffffe000201600:	04813083          	ld	ra,72(sp)
ffffffe000201604:	04013403          	ld	s0,64(sp)
ffffffe000201608:	05010113          	addi	sp,sp,80
ffffffe00020160c:	00008067          	ret

ffffffe000201610 <sbi_ecall>:
    uint64_t arg1,
    uint64_t arg2,
    uint64_t arg3,
    uint64_t arg4,
    uint64_t arg5
) {
ffffffe000201610:	f9010113          	addi	sp,sp,-112
ffffffe000201614:	06813423          	sd	s0,104(sp)
ffffffe000201618:	07010413          	addi	s0,sp,112
ffffffe00020161c:	fca43423          	sd	a0,-56(s0)
ffffffe000201620:	fcb43023          	sd	a1,-64(s0)
ffffffe000201624:	fac43c23          	sd	a2,-72(s0)
ffffffe000201628:	fad43823          	sd	a3,-80(s0)
ffffffe00020162c:	fae43423          	sd	a4,-88(s0)
ffffffe000201630:	faf43023          	sd	a5,-96(s0)
ffffffe000201634:	f9043c23          	sd	a6,-104(s0)
ffffffe000201638:	f9143823          	sd	a7,-112(s0)
    register uint64_t a0 asm("a0") = arg0;
ffffffe00020163c:	fb843503          	ld	a0,-72(s0)
    register uint64_t a1 asm("a1") = arg1;
ffffffe000201640:	fb043583          	ld	a1,-80(s0)
    register uint64_t a2 asm("a2") = arg2;
ffffffe000201644:	fa843603          	ld	a2,-88(s0)
    register uint64_t a3 asm("a3") = arg3;
ffffffe000201648:	fa043683          	ld	a3,-96(s0)
    register uint64_t a4 asm("a4") = arg4;
ffffffe00020164c:	f9843703          	ld	a4,-104(s0)
    register uint64_t a5 asm("a5") = arg5;
ffffffe000201650:	f9043783          	ld	a5,-112(s0)
    register uint64_t a6 asm("a6") = fid;
ffffffe000201654:	fc043803          	ld	a6,-64(s0)
    register uint64_t a7 asm("a7") = eid;
ffffffe000201658:	fc843883          	ld	a7,-56(s0)

    asm volatile (
ffffffe00020165c:	00000073          	ecall
        : "r"(a2), "r"(a3), "r"(a4), "r"(a5),
          "r"(a6), "r"(a7)
        : "memory"
    );

    struct sbiret ret = {
ffffffe000201660:	00050793          	mv	a5,a0
ffffffe000201664:	fcf43823          	sd	a5,-48(s0)
ffffffe000201668:	00058793          	mv	a5,a1
ffffffe00020166c:	fcf43c23          	sd	a5,-40(s0)
        .error = a0,
        .value = a1
    };

    return ret;
ffffffe000201670:	fd043783          	ld	a5,-48(s0)
ffffffe000201674:	fef43023          	sd	a5,-32(s0)
ffffffe000201678:	fd843783          	ld	a5,-40(s0)
ffffffe00020167c:	fef43423          	sd	a5,-24(s0)
ffffffe000201680:	fe043703          	ld	a4,-32(s0)
ffffffe000201684:	fe843783          	ld	a5,-24(s0)
ffffffe000201688:	00070313          	mv	t1,a4
ffffffe00020168c:	00078393          	mv	t2,a5
ffffffe000201690:	00030713          	mv	a4,t1
ffffffe000201694:	00038793          	mv	a5,t2
}
ffffffe000201698:	00070513          	mv	a0,a4
ffffffe00020169c:	00078593          	mv	a1,a5
ffffffe0002016a0:	06813403          	ld	s0,104(sp)
ffffffe0002016a4:	07010113          	addi	sp,sp,112
ffffffe0002016a8:	00008067          	ret

ffffffe0002016ac <sbi_debug_console_write_byte>:

struct sbiret sbi_debug_console_write_byte(uint8_t byte) {
ffffffe0002016ac:	fc010113          	addi	sp,sp,-64
ffffffe0002016b0:	02113c23          	sd	ra,56(sp)
ffffffe0002016b4:	02813823          	sd	s0,48(sp)
ffffffe0002016b8:	03213423          	sd	s2,40(sp)
ffffffe0002016bc:	03313023          	sd	s3,32(sp)
ffffffe0002016c0:	04010413          	addi	s0,sp,64
ffffffe0002016c4:	00050793          	mv	a5,a0
ffffffe0002016c8:	fcf407a3          	sb	a5,-49(s0)
    return sbi_ecall(
ffffffe0002016cc:	fcf44603          	lbu	a2,-49(s0)
ffffffe0002016d0:	00000893          	li	a7,0
ffffffe0002016d4:	00000813          	li	a6,0
ffffffe0002016d8:	00000793          	li	a5,0
ffffffe0002016dc:	00000713          	li	a4,0
ffffffe0002016e0:	00000693          	li	a3,0
ffffffe0002016e4:	00200593          	li	a1,2
ffffffe0002016e8:	44424537          	lui	a0,0x44424
ffffffe0002016ec:	34e50513          	addi	a0,a0,846 # 4442434e <PHY_SIZE+0x3c42434e>
ffffffe0002016f0:	f21ff0ef          	jal	ffffffe000201610 <sbi_ecall>
ffffffe0002016f4:	00050713          	mv	a4,a0
ffffffe0002016f8:	00058793          	mv	a5,a1
ffffffe0002016fc:	fce43823          	sd	a4,-48(s0)
ffffffe000201700:	fcf43c23          	sd	a5,-40(s0)
ffffffe000201704:	fd043703          	ld	a4,-48(s0)
ffffffe000201708:	fd843783          	ld	a5,-40(s0)
ffffffe00020170c:	00070913          	mv	s2,a4
ffffffe000201710:	00078993          	mv	s3,a5
ffffffe000201714:	00090713          	mv	a4,s2
ffffffe000201718:	00098793          	mv	a5,s3
        0x4442434E,   // Debug Console Extension
        0x2,          // Write Byte
        byte,
        0, 0, 0, 0, 0
    );
}
ffffffe00020171c:	00070513          	mv	a0,a4
ffffffe000201720:	00078593          	mv	a1,a5
ffffffe000201724:	03813083          	ld	ra,56(sp)
ffffffe000201728:	03013403          	ld	s0,48(sp)
ffffffe00020172c:	02813903          	ld	s2,40(sp)
ffffffe000201730:	02013983          	ld	s3,32(sp)
ffffffe000201734:	04010113          	addi	sp,sp,64
ffffffe000201738:	00008067          	ret

ffffffe00020173c <sbi_system_reset>:

struct sbiret sbi_system_reset(
    uint32_t reset_type,
    uint32_t reset_reason
) {
ffffffe00020173c:	fc010113          	addi	sp,sp,-64
ffffffe000201740:	02113c23          	sd	ra,56(sp)
ffffffe000201744:	02813823          	sd	s0,48(sp)
ffffffe000201748:	03213423          	sd	s2,40(sp)
ffffffe00020174c:	03313023          	sd	s3,32(sp)
ffffffe000201750:	04010413          	addi	s0,sp,64
ffffffe000201754:	00050793          	mv	a5,a0
ffffffe000201758:	00058713          	mv	a4,a1
ffffffe00020175c:	fcf42623          	sw	a5,-52(s0)
ffffffe000201760:	00070793          	mv	a5,a4
ffffffe000201764:	fcf42423          	sw	a5,-56(s0)
    return sbi_ecall(
ffffffe000201768:	fcc46603          	lwu	a2,-52(s0)
ffffffe00020176c:	fc846683          	lwu	a3,-56(s0)
ffffffe000201770:	00000893          	li	a7,0
ffffffe000201774:	00000813          	li	a6,0
ffffffe000201778:	00000793          	li	a5,0
ffffffe00020177c:	00000713          	li	a4,0
ffffffe000201780:	00000593          	li	a1,0
ffffffe000201784:	53525537          	lui	a0,0x53525
ffffffe000201788:	35450513          	addi	a0,a0,852 # 53525354 <PHY_SIZE+0x4b525354>
ffffffe00020178c:	e85ff0ef          	jal	ffffffe000201610 <sbi_ecall>
ffffffe000201790:	00050713          	mv	a4,a0
ffffffe000201794:	00058793          	mv	a5,a1
ffffffe000201798:	fce43823          	sd	a4,-48(s0)
ffffffe00020179c:	fcf43c23          	sd	a5,-40(s0)
ffffffe0002017a0:	fd043703          	ld	a4,-48(s0)
ffffffe0002017a4:	fd843783          	ld	a5,-40(s0)
ffffffe0002017a8:	00070913          	mv	s2,a4
ffffffe0002017ac:	00078993          	mv	s3,a5
ffffffe0002017b0:	00090713          	mv	a4,s2
ffffffe0002017b4:	00098793          	mv	a5,s3
        0x0,          // System Reset function
        reset_type,
        reset_reason,
        0, 0, 0, 0
    );
}
ffffffe0002017b8:	00070513          	mv	a0,a4
ffffffe0002017bc:	00078593          	mv	a1,a5
ffffffe0002017c0:	03813083          	ld	ra,56(sp)
ffffffe0002017c4:	03013403          	ld	s0,48(sp)
ffffffe0002017c8:	02813903          	ld	s2,40(sp)
ffffffe0002017cc:	02013983          	ld	s3,32(sp)
ffffffe0002017d0:	04010113          	addi	sp,sp,64
ffffffe0002017d4:	00008067          	ret

ffffffe0002017d8 <sbi_set_timer>:

struct sbiret sbi_set_timer(uint64_t stime_value) {
ffffffe0002017d8:	fc010113          	addi	sp,sp,-64
ffffffe0002017dc:	02113c23          	sd	ra,56(sp)
ffffffe0002017e0:	02813823          	sd	s0,48(sp)
ffffffe0002017e4:	03213423          	sd	s2,40(sp)
ffffffe0002017e8:	03313023          	sd	s3,32(sp)
ffffffe0002017ec:	04010413          	addi	s0,sp,64
ffffffe0002017f0:	fca43423          	sd	a0,-56(s0)
    return sbi_ecall(
ffffffe0002017f4:	00000893          	li	a7,0
ffffffe0002017f8:	00000813          	li	a6,0
ffffffe0002017fc:	00000793          	li	a5,0
ffffffe000201800:	00000713          	li	a4,0
ffffffe000201804:	00000693          	li	a3,0
ffffffe000201808:	fc843603          	ld	a2,-56(s0)
ffffffe00020180c:	00000593          	li	a1,0
ffffffe000201810:	54495537          	lui	a0,0x54495
ffffffe000201814:	d4550513          	addi	a0,a0,-699 # 54494d45 <PHY_SIZE+0x4c494d45>
ffffffe000201818:	df9ff0ef          	jal	ffffffe000201610 <sbi_ecall>
ffffffe00020181c:	00050713          	mv	a4,a0
ffffffe000201820:	00058793          	mv	a5,a1
ffffffe000201824:	fce43823          	sd	a4,-48(s0)
ffffffe000201828:	fcf43c23          	sd	a5,-40(s0)
ffffffe00020182c:	fd043703          	ld	a4,-48(s0)
ffffffe000201830:	fd843783          	ld	a5,-40(s0)
ffffffe000201834:	00070913          	mv	s2,a4
ffffffe000201838:	00078993          	mv	s3,a5
ffffffe00020183c:	00090713          	mv	a4,s2
ffffffe000201840:	00098793          	mv	a5,s3
        0x54494D45,
        0,
        stime_value,
        0, 0, 0, 0, 0
        );
}
ffffffe000201844:	00070513          	mv	a0,a4
ffffffe000201848:	00078593          	mv	a1,a5
ffffffe00020184c:	03813083          	ld	ra,56(sp)
ffffffe000201850:	03013403          	ld	s0,48(sp)
ffffffe000201854:	02813903          	ld	s2,40(sp)
ffffffe000201858:	02013983          	ld	s3,32(sp)
ffffffe00020185c:	04010113          	addi	sp,sp,64
ffffffe000201860:	00008067          	ret

ffffffe000201864 <sys_write>:
#include "syscall.h"
#include "printk.h"
#include "proc.h"

int64_t sys_write(unsigned int fd, const char *buf, size_t count)
{
ffffffe000201864:	fc010113          	addi	sp,sp,-64
ffffffe000201868:	02113c23          	sd	ra,56(sp)
ffffffe00020186c:	02813823          	sd	s0,48(sp)
ffffffe000201870:	04010413          	addi	s0,sp,64
ffffffe000201874:	00050793          	mv	a5,a0
ffffffe000201878:	fcb43823          	sd	a1,-48(s0)
ffffffe00020187c:	fcc43423          	sd	a2,-56(s0)
ffffffe000201880:	fcf42e23          	sw	a5,-36(s0)
    if (fd != 1 || (buf == NULL && count != 0)) {
ffffffe000201884:	fdc42783          	lw	a5,-36(s0)
ffffffe000201888:	0007871b          	sext.w	a4,a5
ffffffe00020188c:	00100793          	li	a5,1
ffffffe000201890:	00f71a63          	bne	a4,a5,ffffffe0002018a4 <sys_write+0x40>
ffffffe000201894:	fd043783          	ld	a5,-48(s0)
ffffffe000201898:	00079a63          	bnez	a5,ffffffe0002018ac <sys_write+0x48>
ffffffe00020189c:	fc843783          	ld	a5,-56(s0)
ffffffe0002018a0:	00078663          	beqz	a5,ffffffe0002018ac <sys_write+0x48>
        return -1;
ffffffe0002018a4:	fff00793          	li	a5,-1
ffffffe0002018a8:	04c0006f          	j	ffffffe0002018f4 <sys_write+0x90>
    }

    for (size_t i = 0; i < count; i++) {
ffffffe0002018ac:	fe043423          	sd	zero,-24(s0)
ffffffe0002018b0:	0340006f          	j	ffffffe0002018e4 <sys_write+0x80>
        printk("%c", buf[i]);
ffffffe0002018b4:	fd043703          	ld	a4,-48(s0)
ffffffe0002018b8:	fe843783          	ld	a5,-24(s0)
ffffffe0002018bc:	00f707b3          	add	a5,a4,a5
ffffffe0002018c0:	0007c783          	lbu	a5,0(a5)
ffffffe0002018c4:	0007879b          	sext.w	a5,a5
ffffffe0002018c8:	00078593          	mv	a1,a5
ffffffe0002018cc:	00003517          	auipc	a0,0x3
ffffffe0002018d0:	8f450513          	addi	a0,a0,-1804 # ffffffe0002041c0 <_srodata+0x1c0>
ffffffe0002018d4:	12d010ef          	jal	ffffffe000203200 <printk>
    for (size_t i = 0; i < count; i++) {
ffffffe0002018d8:	fe843783          	ld	a5,-24(s0)
ffffffe0002018dc:	00178793          	addi	a5,a5,1
ffffffe0002018e0:	fef43423          	sd	a5,-24(s0)
ffffffe0002018e4:	fe843703          	ld	a4,-24(s0)
ffffffe0002018e8:	fc843783          	ld	a5,-56(s0)
ffffffe0002018ec:	fcf764e3          	bltu	a4,a5,ffffffe0002018b4 <sys_write+0x50>
    }

    return (int64_t)count;
ffffffe0002018f0:	fc843783          	ld	a5,-56(s0)
}
ffffffe0002018f4:	00078513          	mv	a0,a5
ffffffe0002018f8:	03813083          	ld	ra,56(sp)
ffffffe0002018fc:	03013403          	ld	s0,48(sp)
ffffffe000201900:	04010113          	addi	sp,sp,64
ffffffe000201904:	00008067          	ret

ffffffe000201908 <sys_getpid>:

int64_t sys_getpid(void)
{
ffffffe000201908:	ff010113          	addi	sp,sp,-16
ffffffe00020190c:	00813423          	sd	s0,8(sp)
ffffffe000201910:	01010413          	addi	s0,sp,16
    return (int64_t)current->pid;
ffffffe000201914:	00007797          	auipc	a5,0x7
ffffffe000201918:	6fc78793          	addi	a5,a5,1788 # ffffffe000209010 <current>
ffffffe00020191c:	0007b783          	ld	a5,0(a5)
ffffffe000201920:	0187b783          	ld	a5,24(a5)
}
ffffffe000201924:	00078513          	mv	a0,a5
ffffffe000201928:	00813403          	ld	s0,8(sp)
ffffffe00020192c:	01010113          	addi	sp,sp,16
ffffffe000201930:	00008067          	ret

ffffffe000201934 <page_fault_error>:

void clock_set_next_event(void);

static void page_fault_error(uint64_t cause, uint64_t sepc, uint64_t stval,
                             const char *reason)
{
ffffffe000201934:	fd010113          	addi	sp,sp,-48
ffffffe000201938:	02113423          	sd	ra,40(sp)
ffffffe00020193c:	02813023          	sd	s0,32(sp)
ffffffe000201940:	03010413          	addi	s0,sp,48
ffffffe000201944:	fea43423          	sd	a0,-24(s0)
ffffffe000201948:	feb43023          	sd	a1,-32(s0)
ffffffe00020194c:	fcc43c23          	sd	a2,-40(s0)
ffffffe000201950:	fcd43823          	sd	a3,-48(s0)
    printk("page fault error: %s, cause=%lu, sepc=%lx, stval=%lx\n",
ffffffe000201954:	fd843703          	ld	a4,-40(s0)
ffffffe000201958:	fe043683          	ld	a3,-32(s0)
ffffffe00020195c:	fe843603          	ld	a2,-24(s0)
ffffffe000201960:	fd043583          	ld	a1,-48(s0)
ffffffe000201964:	00003517          	auipc	a0,0x3
ffffffe000201968:	86450513          	addi	a0,a0,-1948 # ffffffe0002041c8 <_srodata+0x1c8>
ffffffe00020196c:	095010ef          	jal	ffffffe000203200 <printk>
           reason, cause, sepc, stval);

    while (1) {
ffffffe000201970:	00000013          	nop
ffffffe000201974:	ffdff06f          	j	ffffffe000201970 <page_fault_error+0x3c>

ffffffe000201978 <do_page_fault>:
    }
}

void do_page_fault(struct pt_regs *regs)
{
ffffffe000201978:	f6010113          	addi	sp,sp,-160
ffffffe00020197c:	08113c23          	sd	ra,152(sp)
ffffffe000201980:	08813823          	sd	s0,144(sp)
ffffffe000201984:	0a010413          	addi	s0,sp,160
ffffffe000201988:	f6a43423          	sd	a0,-152(s0)
    uint64_t scause;
    uint64_t stval;

    asm volatile("csrr %0, scause" : "=r"(scause));
ffffffe00020198c:	142027f3          	csrr	a5,scause
ffffffe000201990:	fef43023          	sd	a5,-32(s0)
    asm volatile("csrr %0, stval" : "=r"(stval));
ffffffe000201994:	143027f3          	csrr	a5,stval
ffffffe000201998:	fcf43c23          	sd	a5,-40(s0)

    uint64_t cause = scause & 0x7fffffffffffffffUL;
ffffffe00020199c:	fe043703          	ld	a4,-32(s0)
ffffffe0002019a0:	fff00793          	li	a5,-1
ffffffe0002019a4:	0017d793          	srli	a5,a5,0x1
ffffffe0002019a8:	00f777b3          	and	a5,a4,a5
ffffffe0002019ac:	fcf43823          	sd	a5,-48(s0)
    uint64_t bad_address = stval;
ffffffe0002019b0:	fd843783          	ld	a5,-40(s0)
ffffffe0002019b4:	fcf43423          	sd	a5,-56(s0)
    printk("[PF] pid=%lu cause=%lu pc=%lx addr=%lx\n",
       current->pid, cause, regs->sepc, bad_address);
ffffffe0002019b8:	00007797          	auipc	a5,0x7
ffffffe0002019bc:	65878793          	addi	a5,a5,1624 # ffffffe000209010 <current>
ffffffe0002019c0:	0007b783          	ld	a5,0(a5)
    printk("[PF] pid=%lu cause=%lu pc=%lx addr=%lx\n",
ffffffe0002019c4:	0187b583          	ld	a1,24(a5)
ffffffe0002019c8:	f6843783          	ld	a5,-152(s0)
ffffffe0002019cc:	1007b783          	ld	a5,256(a5)
ffffffe0002019d0:	fc843703          	ld	a4,-56(s0)
ffffffe0002019d4:	00078693          	mv	a3,a5
ffffffe0002019d8:	fd043603          	ld	a2,-48(s0)
ffffffe0002019dc:	00003517          	auipc	a0,0x3
ffffffe0002019e0:	82450513          	addi	a0,a0,-2012 # ffffffe000204200 <_srodata+0x200>
ffffffe0002019e4:	01d010ef          	jal	ffffffe000203200 <printk>

    struct vm_area_struct *vma =
        find_vma(&current->mm, bad_address);
ffffffe0002019e8:	00007797          	auipc	a5,0x7
ffffffe0002019ec:	62878793          	addi	a5,a5,1576 # ffffffe000209010 <current>
ffffffe0002019f0:	0007b783          	ld	a5,0(a5)
ffffffe0002019f4:	0b078793          	addi	a5,a5,176
ffffffe0002019f8:	fc843583          	ld	a1,-56(s0)
ffffffe0002019fc:	00078513          	mv	a0,a5
ffffffe000201a00:	a79ff0ef          	jal	ffffffe000201478 <find_vma>
ffffffe000201a04:	fca43023          	sd	a0,-64(s0)

    if (vma == NULL) {
ffffffe000201a08:	fc043783          	ld	a5,-64(s0)
ffffffe000201a0c:	02079263          	bnez	a5,ffffffe000201a30 <do_page_fault+0xb8>
        page_fault_error(cause, regs->sepc, bad_address,
ffffffe000201a10:	f6843783          	ld	a5,-152(s0)
ffffffe000201a14:	1007b783          	ld	a5,256(a5)
ffffffe000201a18:	00003697          	auipc	a3,0x3
ffffffe000201a1c:	81068693          	addi	a3,a3,-2032 # ffffffe000204228 <_srodata+0x228>
ffffffe000201a20:	fc843603          	ld	a2,-56(s0)
ffffffe000201a24:	00078593          	mv	a1,a5
ffffffe000201a28:	fd043503          	ld	a0,-48(s0)
ffffffe000201a2c:	f09ff0ef          	jal	ffffffe000201934 <page_fault_error>
                         "address is outside all VMAs");
    }

    // Check that the VMA permits the access that caused the fault.
    if ((cause == 12 && !(vma->vm_flags & VM_EXEC)) ||
ffffffe000201a30:	fd043703          	ld	a4,-48(s0)
ffffffe000201a34:	00c00793          	li	a5,12
ffffffe000201a38:	00f71a63          	bne	a4,a5,ffffffe000201a4c <do_page_fault+0xd4>
ffffffe000201a3c:	fc043783          	ld	a5,-64(s0)
ffffffe000201a40:	0287b783          	ld	a5,40(a5)
ffffffe000201a44:	0087f793          	andi	a5,a5,8
ffffffe000201a48:	02078e63          	beqz	a5,ffffffe000201a84 <do_page_fault+0x10c>
ffffffe000201a4c:	fd043703          	ld	a4,-48(s0)
ffffffe000201a50:	00d00793          	li	a5,13
ffffffe000201a54:	00f71a63          	bne	a4,a5,ffffffe000201a68 <do_page_fault+0xf0>
        (cause == 13 && !(vma->vm_flags & VM_READ)) ||
ffffffe000201a58:	fc043783          	ld	a5,-64(s0)
ffffffe000201a5c:	0287b783          	ld	a5,40(a5)
ffffffe000201a60:	0027f793          	andi	a5,a5,2
ffffffe000201a64:	02078063          	beqz	a5,ffffffe000201a84 <do_page_fault+0x10c>
ffffffe000201a68:	fd043703          	ld	a4,-48(s0)
ffffffe000201a6c:	00f00793          	li	a5,15
ffffffe000201a70:	02f71a63          	bne	a4,a5,ffffffe000201aa4 <do_page_fault+0x12c>
        (cause == 15 && !(vma->vm_flags & VM_WRITE))) {
ffffffe000201a74:	fc043783          	ld	a5,-64(s0)
ffffffe000201a78:	0287b783          	ld	a5,40(a5)
ffffffe000201a7c:	0047f793          	andi	a5,a5,4
ffffffe000201a80:	02079263          	bnez	a5,ffffffe000201aa4 <do_page_fault+0x12c>
        page_fault_error(cause, regs->sepc, bad_address,
ffffffe000201a84:	f6843783          	ld	a5,-152(s0)
ffffffe000201a88:	1007b783          	ld	a5,256(a5)
ffffffe000201a8c:	00002697          	auipc	a3,0x2
ffffffe000201a90:	7bc68693          	addi	a3,a3,1980 # ffffffe000204248 <_srodata+0x248>
ffffffe000201a94:	fc843603          	ld	a2,-56(s0)
ffffffe000201a98:	00078593          	mv	a1,a5
ffffffe000201a9c:	fd043503          	ld	a0,-48(s0)
ffffffe000201aa0:	e95ff0ef          	jal	ffffffe000201934 <page_fault_error>
                         "access not permitted by VMA");
    }

    // Allocate and zero the faulting page.
    uint64_t page_va = PGROUNDDOWN(bad_address);
ffffffe000201aa4:	fc843703          	ld	a4,-56(s0)
ffffffe000201aa8:	fffff7b7          	lui	a5,0xfffff
ffffffe000201aac:	00f777b3          	and	a5,a4,a5
ffffffe000201ab0:	faf43c23          	sd	a5,-72(s0)
    void *page = alloc_page();
ffffffe000201ab4:	eddfe0ef          	jal	ffffffe000200990 <alloc_page>
ffffffe000201ab8:	faa43823          	sd	a0,-80(s0)

    if (page == NULL) {
ffffffe000201abc:	fb043783          	ld	a5,-80(s0)
ffffffe000201ac0:	02079263          	bnez	a5,ffffffe000201ae4 <do_page_fault+0x16c>
        page_fault_error(cause, regs->sepc, bad_address,
ffffffe000201ac4:	f6843783          	ld	a5,-152(s0)
ffffffe000201ac8:	1007b783          	ld	a5,256(a5) # fffffffffffff100 <VM_END+0xfffff100>
ffffffe000201acc:	00002697          	auipc	a3,0x2
ffffffe000201ad0:	79c68693          	addi	a3,a3,1948 # ffffffe000204268 <_srodata+0x268>
ffffffe000201ad4:	fc843603          	ld	a2,-56(s0)
ffffffe000201ad8:	00078593          	mv	a1,a5
ffffffe000201adc:	fd043503          	ld	a0,-48(s0)
ffffffe000201ae0:	e55ff0ef          	jal	ffffffe000201934 <page_fault_error>
                         "could not allocate page");
    }

    memset(page, 0, PGSIZE);
ffffffe000201ae4:	00001637          	lui	a2,0x1
ffffffe000201ae8:	00000593          	li	a1,0
ffffffe000201aec:	fb043503          	ld	a0,-80(s0)
ffffffe000201af0:	031010ef          	jal	ffffffe000203320 <memset>

    // For ELF-backed VMAs, copy the part of the segment that overlaps
    // this page's file-backed range. The rest stays zero-filled.
    if (!(vma->vm_flags & VM_ANON)) {
ffffffe000201af4:	fc043783          	ld	a5,-64(s0)
ffffffe000201af8:	0287b783          	ld	a5,40(a5)
ffffffe000201afc:	0017f793          	andi	a5,a5,1
ffffffe000201b00:	0c079863          	bnez	a5,ffffffe000201bd0 <do_page_fault+0x258>
        uint64_t page_end = page_va + PGSIZE;
ffffffe000201b04:	fb843703          	ld	a4,-72(s0)
ffffffe000201b08:	000017b7          	lui	a5,0x1
ffffffe000201b0c:	00f707b3          	add	a5,a4,a5
ffffffe000201b10:	faf43423          	sd	a5,-88(s0)
        uint64_t file_end = vma->vm_start + vma->vm_filesz;
ffffffe000201b14:	fc043783          	ld	a5,-64(s0)
ffffffe000201b18:	0087b703          	ld	a4,8(a5) # 1008 <PGSIZE+0x8>
ffffffe000201b1c:	fc043783          	ld	a5,-64(s0)
ffffffe000201b20:	0387b783          	ld	a5,56(a5)
ffffffe000201b24:	00f707b3          	add	a5,a4,a5
ffffffe000201b28:	faf43023          	sd	a5,-96(s0)

        uint64_t copy_start =
            (page_va > vma->vm_start) ? page_va : vma->vm_start;
ffffffe000201b2c:	fc043783          	ld	a5,-64(s0)
ffffffe000201b30:	0087b703          	ld	a4,8(a5)
        uint64_t copy_start =
ffffffe000201b34:	fb843783          	ld	a5,-72(s0)
ffffffe000201b38:	00e7f463          	bgeu	a5,a4,ffffffe000201b40 <do_page_fault+0x1c8>
ffffffe000201b3c:	00070793          	mv	a5,a4
ffffffe000201b40:	f8f43c23          	sd	a5,-104(s0)
        uint64_t copy_end =
ffffffe000201b44:	fa843703          	ld	a4,-88(s0)
ffffffe000201b48:	fa043783          	ld	a5,-96(s0)
ffffffe000201b4c:	00f77463          	bgeu	a4,a5,ffffffe000201b54 <do_page_fault+0x1dc>
ffffffe000201b50:	00070793          	mv	a5,a4
ffffffe000201b54:	f8f43823          	sd	a5,-112(s0)
            (page_end < file_end) ? page_end : file_end;

        if (copy_start < copy_end) {
ffffffe000201b58:	f9843703          	ld	a4,-104(s0)
ffffffe000201b5c:	f9043783          	ld	a5,-112(s0)
ffffffe000201b60:	06f77863          	bgeu	a4,a5,ffffffe000201bd0 <do_page_fault+0x258>
            uint64_t source_offset =
                vma->vm_pgoff + (copy_start - vma->vm_start);
ffffffe000201b64:	fc043783          	ld	a5,-64(s0)
ffffffe000201b68:	0307b703          	ld	a4,48(a5)
ffffffe000201b6c:	fc043783          	ld	a5,-64(s0)
ffffffe000201b70:	0087b783          	ld	a5,8(a5)
ffffffe000201b74:	f9843683          	ld	a3,-104(s0)
ffffffe000201b78:	40f687b3          	sub	a5,a3,a5
            uint64_t source_offset =
ffffffe000201b7c:	00f707b3          	add	a5,a4,a5
ffffffe000201b80:	f8f43423          	sd	a5,-120(s0)
            uint64_t dest_offset = copy_start - page_va;
ffffffe000201b84:	f9843703          	ld	a4,-104(s0)
ffffffe000201b88:	fb843783          	ld	a5,-72(s0)
ffffffe000201b8c:	40f707b3          	sub	a5,a4,a5
ffffffe000201b90:	f8f43023          	sd	a5,-128(s0)
            uint64_t copy_len = copy_end - copy_start;
ffffffe000201b94:	f9043703          	ld	a4,-112(s0)
ffffffe000201b98:	f9843783          	ld	a5,-104(s0)
ffffffe000201b9c:	40f707b3          	sub	a5,a4,a5
ffffffe000201ba0:	f6f43c23          	sd	a5,-136(s0)

            memcpy((char *)page + dest_offset,
ffffffe000201ba4:	fb043703          	ld	a4,-80(s0)
ffffffe000201ba8:	f8043783          	ld	a5,-128(s0)
ffffffe000201bac:	00f706b3          	add	a3,a4,a5
ffffffe000201bb0:	f8843703          	ld	a4,-120(s0)
ffffffe000201bb4:	00004797          	auipc	a5,0x4
ffffffe000201bb8:	44c78793          	addi	a5,a5,1100 # ffffffe000206000 <_sramdisk>
ffffffe000201bbc:	00f707b3          	add	a5,a4,a5
ffffffe000201bc0:	f7843603          	ld	a2,-136(s0)
ffffffe000201bc4:	00078593          	mv	a1,a5
ffffffe000201bc8:	00068513          	mv	a0,a3
ffffffe000201bcc:	7c4010ef          	jal	ffffffe000203390 <memcpy>
                   copy_len);
        }
    }

    // Convert VMA permissions to PTE permissions.
    uint64_t perm = PTE_V | PTE_U;
ffffffe000201bd0:	01100793          	li	a5,17
ffffffe000201bd4:	fef43423          	sd	a5,-24(s0)

    if (vma->vm_flags & VM_READ)  perm |= PTE_R;
ffffffe000201bd8:	fc043783          	ld	a5,-64(s0)
ffffffe000201bdc:	0287b783          	ld	a5,40(a5)
ffffffe000201be0:	0027f793          	andi	a5,a5,2
ffffffe000201be4:	00078863          	beqz	a5,ffffffe000201bf4 <do_page_fault+0x27c>
ffffffe000201be8:	fe843783          	ld	a5,-24(s0)
ffffffe000201bec:	0027e793          	ori	a5,a5,2
ffffffe000201bf0:	fef43423          	sd	a5,-24(s0)
    if (vma->vm_flags & VM_WRITE) perm |= PTE_W;
ffffffe000201bf4:	fc043783          	ld	a5,-64(s0)
ffffffe000201bf8:	0287b783          	ld	a5,40(a5)
ffffffe000201bfc:	0047f793          	andi	a5,a5,4
ffffffe000201c00:	00078863          	beqz	a5,ffffffe000201c10 <do_page_fault+0x298>
ffffffe000201c04:	fe843783          	ld	a5,-24(s0)
ffffffe000201c08:	0047e793          	ori	a5,a5,4
ffffffe000201c0c:	fef43423          	sd	a5,-24(s0)
    if (vma->vm_flags & VM_EXEC)  perm |= PTE_X;
ffffffe000201c10:	fc043783          	ld	a5,-64(s0)
ffffffe000201c14:	0287b783          	ld	a5,40(a5)
ffffffe000201c18:	0087f793          	andi	a5,a5,8
ffffffe000201c1c:	00078863          	beqz	a5,ffffffe000201c2c <do_page_fault+0x2b4>
ffffffe000201c20:	fe843783          	ld	a5,-24(s0)
ffffffe000201c24:	0087e793          	ori	a5,a5,8
ffffffe000201c28:	fef43423          	sd	a5,-24(s0)

    // alloc_page() returns a kernel virtual address; create_mapping()
    // expects a physical address.
    uint64_t page_pa = (uint64_t)page - PA2VA_OFFSET;
ffffffe000201c2c:	fb043703          	ld	a4,-80(s0)
ffffffe000201c30:	04100793          	li	a5,65
ffffffe000201c34:	01f79793          	slli	a5,a5,0x1f
ffffffe000201c38:	00f707b3          	add	a5,a4,a5
ffffffe000201c3c:	f6f43823          	sd	a5,-144(s0)

    create_mapping(current->pgd, page_va, page_pa, PGSIZE, perm);
ffffffe000201c40:	00007797          	auipc	a5,0x7
ffffffe000201c44:	3d078793          	addi	a5,a5,976 # ffffffe000209010 <current>
ffffffe000201c48:	0007b783          	ld	a5,0(a5)
ffffffe000201c4c:	0a87b783          	ld	a5,168(a5)
ffffffe000201c50:	fe843703          	ld	a4,-24(s0)
ffffffe000201c54:	000016b7          	lui	a3,0x1
ffffffe000201c58:	f7043603          	ld	a2,-144(s0)
ffffffe000201c5c:	fb843583          	ld	a1,-72(s0)
ffffffe000201c60:	00078513          	mv	a0,a5
ffffffe000201c64:	3f0000ef          	jal	ffffffe000202054 <create_mapping>
    printk("[PF] mapped va=%lx pa=%lx perm=%lx\n",
ffffffe000201c68:	fe843683          	ld	a3,-24(s0)
ffffffe000201c6c:	f7043603          	ld	a2,-144(s0)
ffffffe000201c70:	fb843583          	ld	a1,-72(s0)
ffffffe000201c74:	00002517          	auipc	a0,0x2
ffffffe000201c78:	60c50513          	addi	a0,a0,1548 # ffffffe000204280 <_srodata+0x280>
ffffffe000201c7c:	584010ef          	jal	ffffffe000203200 <printk>
       page_va, page_pa, perm);
    // Leave regs->sepc unchanged so the faulting instruction is retried.
}
ffffffe000201c80:	00000013          	nop
ffffffe000201c84:	09813083          	ld	ra,152(sp)
ffffffe000201c88:	09013403          	ld	s0,144(sp)
ffffffe000201c8c:	0a010113          	addi	sp,sp,160
ffffffe000201c90:	00008067          	ret

ffffffe000201c94 <trap_handler>:

void trap_handler(uint64_t scause, uint64_t sepc, struct pt_regs *regs) {
ffffffe000201c94:	fb010113          	addi	sp,sp,-80
ffffffe000201c98:	04113423          	sd	ra,72(sp)
ffffffe000201c9c:	04813023          	sd	s0,64(sp)
ffffffe000201ca0:	05010413          	addi	s0,sp,80
ffffffe000201ca4:	fca43423          	sd	a0,-56(s0)
ffffffe000201ca8:	fcb43023          	sd	a1,-64(s0)
ffffffe000201cac:	fac43c23          	sd	a2,-72(s0)
    uint64_t is_interrupt = scause >> 63;
ffffffe000201cb0:	fc843783          	ld	a5,-56(s0)
ffffffe000201cb4:	03f7d793          	srli	a5,a5,0x3f
ffffffe000201cb8:	fef43423          	sd	a5,-24(s0)
    uint64_t cause = scause & 0x7fffffffffffffffUL;
ffffffe000201cbc:	fc843703          	ld	a4,-56(s0)
ffffffe000201cc0:	fff00793          	li	a5,-1
ffffffe000201cc4:	0017d793          	srli	a5,a5,0x1
ffffffe000201cc8:	00f777b3          	and	a5,a4,a5
ffffffe000201ccc:	fef43023          	sd	a5,-32(s0)
   
    if (is_interrupt) {
ffffffe000201cd0:	fe843783          	ld	a5,-24(s0)
ffffffe000201cd4:	02078a63          	beqz	a5,ffffffe000201d08 <trap_handler+0x74>
        if (cause == 5) {  // Supervisor timer interrupt
ffffffe000201cd8:	fe043703          	ld	a4,-32(s0)
ffffffe000201cdc:	00500793          	li	a5,5
ffffffe000201ce0:	00f71863          	bne	a4,a5,ffffffe000201cf0 <trap_handler+0x5c>
            clock_set_next_event();
ffffffe000201ce4:	e48fe0ef          	jal	ffffffe00020032c <clock_set_next_event>
            do_timer();
ffffffe000201ce8:	fe1fe0ef          	jal	ffffffe000200cc8 <do_timer>
        } else {
            printk("Unexpected interrupt: scause = %lx, sepc = %lx\n",
                   scause, sepc);
        }
        return;
ffffffe000201cec:	14c0006f          	j	ffffffe000201e38 <trap_handler+0x1a4>
            printk("Unexpected interrupt: scause = %lx, sepc = %lx\n",
ffffffe000201cf0:	fc043603          	ld	a2,-64(s0)
ffffffe000201cf4:	fc843583          	ld	a1,-56(s0)
ffffffe000201cf8:	00002517          	auipc	a0,0x2
ffffffe000201cfc:	5b050513          	addi	a0,a0,1456 # ffffffe0002042a8 <_srodata+0x2a8>
ffffffe000201d00:	500010ef          	jal	ffffffe000203200 <printk>
        return;
ffffffe000201d04:	1340006f          	j	ffffffe000201e38 <trap_handler+0x1a4>
    }

    if (cause == 8) {      // Environment call from U-Mode
ffffffe000201d08:	fe043703          	ld	a4,-32(s0)
ffffffe000201d0c:	00800793          	li	a5,8
ffffffe000201d10:	0cf71463          	bne	a4,a5,ffffffe000201dd8 <trap_handler+0x144>
        regs->sepc = sepc;
ffffffe000201d14:	fb843783          	ld	a5,-72(s0)
ffffffe000201d18:	fc043703          	ld	a4,-64(s0)
ffffffe000201d1c:	10e7b023          	sd	a4,256(a5)

        switch (regs->x[17]) {  // a7: syscall number
ffffffe000201d20:	fb843783          	ld	a5,-72(s0)
ffffffe000201d24:	0887b783          	ld	a5,136(a5)
ffffffe000201d28:	04000713          	li	a4,64
ffffffe000201d2c:	00e78863          	beq	a5,a4,ffffffe000201d3c <trap_handler+0xa8>
ffffffe000201d30:	0ac00713          	li	a4,172
ffffffe000201d34:	04e78663          	beq	a5,a4,ffffffe000201d80 <trap_handler+0xec>
ffffffe000201d38:	0600006f          	j	ffffffe000201d98 <trap_handler+0x104>
        case 64:             // SYS_WRITE
            regs->x[10] = sys_write(
                (unsigned int)regs->x[10],       // a0: fd
ffffffe000201d3c:	fb843783          	ld	a5,-72(s0)
ffffffe000201d40:	0507b783          	ld	a5,80(a5)
            regs->x[10] = sys_write(
ffffffe000201d44:	0007871b          	sext.w	a4,a5
                (const char *)regs->x[11],       // a1: buf
ffffffe000201d48:	fb843783          	ld	a5,-72(s0)
ffffffe000201d4c:	0587b783          	ld	a5,88(a5)
            regs->x[10] = sys_write(
ffffffe000201d50:	00078693          	mv	a3,a5
                (size_t)regs->x[12]              // a2: count
ffffffe000201d54:	fb843783          	ld	a5,-72(s0)
ffffffe000201d58:	0607b783          	ld	a5,96(a5)
            regs->x[10] = sys_write(
ffffffe000201d5c:	00078613          	mv	a2,a5
ffffffe000201d60:	00068593          	mv	a1,a3
ffffffe000201d64:	00070513          	mv	a0,a4
ffffffe000201d68:	afdff0ef          	jal	ffffffe000201864 <sys_write>
ffffffe000201d6c:	00050793          	mv	a5,a0
ffffffe000201d70:	00078713          	mv	a4,a5
ffffffe000201d74:	fb843783          	ld	a5,-72(s0)
ffffffe000201d78:	04e7b823          	sd	a4,80(a5)
            );
            break;
ffffffe000201d7c:	0440006f          	j	ffffffe000201dc0 <trap_handler+0x12c>

        case 172:            // SYS_GETPID
            regs->x[10] = sys_getpid();          // return value in a0
ffffffe000201d80:	b89ff0ef          	jal	ffffffe000201908 <sys_getpid>
ffffffe000201d84:	00050793          	mv	a5,a0
ffffffe000201d88:	00078713          	mv	a4,a5
ffffffe000201d8c:	fb843783          	ld	a5,-72(s0)
ffffffe000201d90:	04e7b823          	sd	a4,80(a5)
            break;
ffffffe000201d94:	02c0006f          	j	ffffffe000201dc0 <trap_handler+0x12c>

        default:
            printk("Unknown syscall: %lu\n", regs->x[17]);
ffffffe000201d98:	fb843783          	ld	a5,-72(s0)
ffffffe000201d9c:	0887b783          	ld	a5,136(a5)
ffffffe000201da0:	00078593          	mv	a1,a5
ffffffe000201da4:	00002517          	auipc	a0,0x2
ffffffe000201da8:	53450513          	addi	a0,a0,1332 # ffffffe0002042d8 <_srodata+0x2d8>
ffffffe000201dac:	454010ef          	jal	ffffffe000203200 <printk>
            regs->x[10] = (uint64_t)-1;
ffffffe000201db0:	fb843783          	ld	a5,-72(s0)
ffffffe000201db4:	fff00713          	li	a4,-1
ffffffe000201db8:	04e7b823          	sd	a4,80(a5)
            break;
ffffffe000201dbc:	00000013          	nop
        }

        regs->sepc += 4;     // skip the ecall instruction
ffffffe000201dc0:	fb843783          	ld	a5,-72(s0)
ffffffe000201dc4:	1007b783          	ld	a5,256(a5)
ffffffe000201dc8:	00478713          	addi	a4,a5,4
ffffffe000201dcc:	fb843783          	ld	a5,-72(s0)
ffffffe000201dd0:	10e7b023          	sd	a4,256(a5)
        return;
ffffffe000201dd4:	0640006f          	j	ffffffe000201e38 <trap_handler+0x1a4>
    }
    if (cause == 12 || cause == 13 || cause == 15) {
ffffffe000201dd8:	fe043703          	ld	a4,-32(s0)
ffffffe000201ddc:	00c00793          	li	a5,12
ffffffe000201de0:	00f70e63          	beq	a4,a5,ffffffe000201dfc <trap_handler+0x168>
ffffffe000201de4:	fe043703          	ld	a4,-32(s0)
ffffffe000201de8:	00d00793          	li	a5,13
ffffffe000201dec:	00f70863          	beq	a4,a5,ffffffe000201dfc <trap_handler+0x168>
ffffffe000201df0:	fe043703          	ld	a4,-32(s0)
ffffffe000201df4:	00f00793          	li	a5,15
ffffffe000201df8:	00f71e63          	bne	a4,a5,ffffffe000201e14 <trap_handler+0x180>
	regs->sepc = sepc;
ffffffe000201dfc:	fb843783          	ld	a5,-72(s0)
ffffffe000201e00:	fc043703          	ld	a4,-64(s0)
ffffffe000201e04:	10e7b023          	sd	a4,256(a5)
	do_page_fault(regs);
ffffffe000201e08:	fb843503          	ld	a0,-72(s0)
ffffffe000201e0c:	b6dff0ef          	jal	ffffffe000201978 <do_page_fault>
	return;
ffffffe000201e10:	0280006f          	j	ffffffe000201e38 <trap_handler+0x1a4>
    }
    uint64_t stval;
    asm volatile("csrr %0, stval" : "=r"(stval));
ffffffe000201e14:	143027f3          	csrr	a5,stval
ffffffe000201e18:	fcf43c23          	sd	a5,-40(s0)
    printk("Unexpected trap: scause = %lx, sepc = %lx\n", scause, sepc);
ffffffe000201e1c:	fc043603          	ld	a2,-64(s0)
ffffffe000201e20:	fc843583          	ld	a1,-56(s0)
ffffffe000201e24:	00002517          	auipc	a0,0x2
ffffffe000201e28:	4cc50513          	addi	a0,a0,1228 # ffffffe0002042f0 <_srodata+0x2f0>
ffffffe000201e2c:	3d4010ef          	jal	ffffffe000203200 <printk>
    while (1) { }
ffffffe000201e30:	00000013          	nop
ffffffe000201e34:	ffdff06f          	j	ffffffe000201e30 <trap_handler+0x19c>
}
ffffffe000201e38:	04813083          	ld	ra,72(sp)
ffffffe000201e3c:	04013403          	ld	s0,64(sp)
ffffffe000201e40:	05010113          	addi	sp,sp,80
ffffffe000201e44:	00008067          	ret

ffffffe000201e48 <setup_vm>:
extern char _stext[], _etext[], _srodata[], _erodata[];

#define EARLY_PERM (PTE_V | PTE_R | PTE_W | PTE_X)
#define EARLY_PAGE (1UL << 30) // 1GiB

void setup_vm() {
ffffffe000201e48:	fc010113          	addi	sp,sp,-64
ffffffe000201e4c:	02113c23          	sd	ra,56(sp)
ffffffe000201e50:	02813823          	sd	s0,48(sp)
ffffffe000201e54:	04010413          	addi	s0,sp,64
     *     so we only use the root page table, with each root entry corresponding to a 1 GiB region.
     * 3. Set the Page Table Entry permission bits V | R | W | X to 1.
    **/

    //Clear all root page-table entries
    memset(early_pgtbl, 0, sizeof(early_pgtbl));
ffffffe000201e58:	00001637          	lui	a2,0x1
ffffffe000201e5c:	00000593          	li	a1,0
ffffffe000201e60:	00008517          	auipc	a0,0x8
ffffffe000201e64:	1a050513          	addi	a0,a0,416 # ffffffe00020a000 <early_pgtbl>
ffffffe000201e68:	4b8010ef          	jal	ffffffe000203320 <memset>

    //Map the 1 Gib region starting at  0x80000000 with identity mapping.
    uint64_t pa = PHY_START;
ffffffe000201e6c:	00100793          	li	a5,1
ffffffe000201e70:	01f79793          	slli	a5,a5,0x1f
ffffffe000201e74:	fef43423          	sd	a5,-24(s0)
    uint64_t identity_va = PHY_START;
ffffffe000201e78:	00100793          	li	a5,1
ffffffe000201e7c:	01f79793          	slli	a5,a5,0x1f
ffffffe000201e80:	fef43023          	sd	a5,-32(s0)
    uint64_t identity_index = (identity_va >> 30) & 0x1ff;
ffffffe000201e84:	fe043783          	ld	a5,-32(s0)
ffffffe000201e88:	01e7d793          	srli	a5,a5,0x1e
ffffffe000201e8c:	1ff7f793          	andi	a5,a5,511
ffffffe000201e90:	fcf43c23          	sd	a5,-40(s0)

    //Map it to the kernel's high virtual address region
    uint64_t direct_va = VM_START;
ffffffe000201e94:	fff00793          	li	a5,-1
ffffffe000201e98:	02579793          	slli	a5,a5,0x25
ffffffe000201e9c:	fcf43823          	sd	a5,-48(s0)
    uint64_t direct_index = (direct_va >> 30) & 0x1ff;
ffffffe000201ea0:	fd043783          	ld	a5,-48(s0)
ffffffe000201ea4:	01e7d793          	srli	a5,a5,0x1e
ffffffe000201ea8:	1ff7f793          	andi	a5,a5,511
ffffffe000201eac:	fcf43423          	sd	a5,-56(s0)

   //For 1 Gib leaf entry, physical base address goes in PPN[2]
    uint64_t pte = ((pa >> 12) << 10) | EARLY_PERM;
ffffffe000201eb0:	fe843783          	ld	a5,-24(s0)
ffffffe000201eb4:	00c7d793          	srli	a5,a5,0xc
ffffffe000201eb8:	00a79793          	slli	a5,a5,0xa
ffffffe000201ebc:	00f7e793          	ori	a5,a5,15
ffffffe000201ec0:	fcf43023          	sd	a5,-64(s0)

   // early_pgtbl[identity_index] = pte;
    early_pgtbl[direct_index] = pte;
ffffffe000201ec4:	00008717          	auipc	a4,0x8
ffffffe000201ec8:	13c70713          	addi	a4,a4,316 # ffffffe00020a000 <early_pgtbl>
ffffffe000201ecc:	fc843783          	ld	a5,-56(s0)
ffffffe000201ed0:	00379793          	slli	a5,a5,0x3
ffffffe000201ed4:	00f707b3          	add	a5,a4,a5
ffffffe000201ed8:	fc043703          	ld	a4,-64(s0)
ffffffe000201edc:	00e7b023          	sd	a4,0(a5)
}
ffffffe000201ee0:	00000013          	nop
ffffffe000201ee4:	03813083          	ld	ra,56(sp)
ffffffe000201ee8:	03013403          	ld	s0,48(sp)
ffffffe000201eec:	04010113          	addi	sp,sp,64
ffffffe000201ef0:	00008067          	ret

ffffffe000201ef4 <setup_vm_final>:

void setup_vm_final() {
ffffffe000201ef4:	fc010113          	addi	sp,sp,-64
ffffffe000201ef8:	02113c23          	sd	ra,56(sp)
ffffffe000201efc:	02813823          	sd	s0,48(sp)
ffffffe000201f00:	04010413          	addi	s0,sp,64
    memset(swapper_pg_dir, 0x0, PGSIZE);
ffffffe000201f04:	00001637          	lui	a2,0x1
ffffffe000201f08:	00000593          	li	a1,0
ffffffe000201f0c:	00009517          	auipc	a0,0x9
ffffffe000201f10:	0f450513          	addi	a0,a0,244 # ffffffe00020b000 <swapper_pg_dir>
ffffffe000201f14:	40c010ef          	jal	ffffffe000203320 <memset>

    // No OpenSBI mapping required

    // mapping kernel text X|-|R|V
    create_mapping(swapper_pg_dir,
ffffffe000201f18:	ffffe597          	auipc	a1,0xffffe
ffffffe000201f1c:	0e858593          	addi	a1,a1,232 # ffffffe000200000 <_skernel>
                   (uint64_t)_stext,
                   PHY_START + ((uint64_t)_stext - VM_START),
ffffffe000201f20:	ffffe717          	auipc	a4,0xffffe
ffffffe000201f24:	0e070713          	addi	a4,a4,224 # ffffffe000200000 <_skernel>
    create_mapping(swapper_pg_dir,
ffffffe000201f28:	04100793          	li	a5,65
ffffffe000201f2c:	01f79793          	slli	a5,a5,0x1f
ffffffe000201f30:	00f70633          	add	a2,a4,a5
                   (uint64_t)_etext - (uint64_t)_stext,
ffffffe000201f34:	00001717          	auipc	a4,0x1
ffffffe000201f38:	4d870713          	addi	a4,a4,1240 # ffffffe00020340c <_etext>
ffffffe000201f3c:	ffffe797          	auipc	a5,0xffffe
ffffffe000201f40:	0c478793          	addi	a5,a5,196 # ffffffe000200000 <_skernel>
    create_mapping(swapper_pg_dir,
ffffffe000201f44:	40f707b3          	sub	a5,a4,a5
ffffffe000201f48:	00b00713          	li	a4,11
ffffffe000201f4c:	00078693          	mv	a3,a5
ffffffe000201f50:	00009517          	auipc	a0,0x9
ffffffe000201f54:	0b050513          	addi	a0,a0,176 # ffffffe00020b000 <swapper_pg_dir>
ffffffe000201f58:	0fc000ef          	jal	ffffffe000202054 <create_mapping>
                   PTE_V | PTE_R | PTE_X);

    // mapping kernel rodata -|-|R|V
    create_mapping(swapper_pg_dir,
ffffffe000201f5c:	00002597          	auipc	a1,0x2
ffffffe000201f60:	0a458593          	addi	a1,a1,164 # ffffffe000204000 <_srodata>
                   (uint64_t)_srodata,
                   PHY_START + ((uint64_t)_srodata - VM_START),
ffffffe000201f64:	00002717          	auipc	a4,0x2
ffffffe000201f68:	09c70713          	addi	a4,a4,156 # ffffffe000204000 <_srodata>
    create_mapping(swapper_pg_dir,
ffffffe000201f6c:	04100793          	li	a5,65
ffffffe000201f70:	01f79793          	slli	a5,a5,0x1f
ffffffe000201f74:	00f70633          	add	a2,a4,a5
                   (uint64_t)_erodata - (uint64_t)_srodata,
ffffffe000201f78:	00002717          	auipc	a4,0x2
ffffffe000201f7c:	48070713          	addi	a4,a4,1152 # ffffffe0002043f8 <_erodata>
ffffffe000201f80:	00002797          	auipc	a5,0x2
ffffffe000201f84:	08078793          	addi	a5,a5,128 # ffffffe000204000 <_srodata>
    create_mapping(swapper_pg_dir,
ffffffe000201f88:	40f707b3          	sub	a5,a4,a5
ffffffe000201f8c:	00300713          	li	a4,3
ffffffe000201f90:	00078693          	mv	a3,a5
ffffffe000201f94:	00009517          	auipc	a0,0x9
ffffffe000201f98:	06c50513          	addi	a0,a0,108 # ffffffe00020b000 <swapper_pg_dir>
ffffffe000201f9c:	0b8000ef          	jal	ffffffe000202054 <create_mapping>
                   PTE_V | PTE_R);
    
    // mapping other memory -|W|R|V
    uint64_t rw_start = PGROUNDUP((uint64_t)_erodata);
ffffffe000201fa0:	00002717          	auipc	a4,0x2
ffffffe000201fa4:	45870713          	addi	a4,a4,1112 # ffffffe0002043f8 <_erodata>
ffffffe000201fa8:	000017b7          	lui	a5,0x1
ffffffe000201fac:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe000201fb0:	00f70733          	add	a4,a4,a5
ffffffe000201fb4:	fffff7b7          	lui	a5,0xfffff
ffffffe000201fb8:	00f777b3          	and	a5,a4,a5
ffffffe000201fbc:	fef43423          	sd	a5,-24(s0)
    uint64_t rw_pa = rw_start - PA2VA_OFFSET;
ffffffe000201fc0:	fe843703          	ld	a4,-24(s0)
ffffffe000201fc4:	04100793          	li	a5,65
ffffffe000201fc8:	01f79793          	slli	a5,a5,0x1f
ffffffe000201fcc:	00f707b3          	add	a5,a4,a5
ffffffe000201fd0:	fef43023          	sd	a5,-32(s0)
    uint64_t rw_size = (PHY_END + PA2VA_OFFSET) - rw_start;
ffffffe000201fd4:	c0100793          	li	a5,-1023
ffffffe000201fd8:	01b79713          	slli	a4,a5,0x1b
ffffffe000201fdc:	fe843783          	ld	a5,-24(s0)
ffffffe000201fe0:	40f707b3          	sub	a5,a4,a5
ffffffe000201fe4:	fcf43c23          	sd	a5,-40(s0)

    create_mapping(swapper_pg_dir, rw_start, rw_pa, rw_size,
ffffffe000201fe8:	00700713          	li	a4,7
ffffffe000201fec:	fd843683          	ld	a3,-40(s0)
ffffffe000201ff0:	fe043603          	ld	a2,-32(s0)
ffffffe000201ff4:	fe843583          	ld	a1,-24(s0)
ffffffe000201ff8:	00009517          	auipc	a0,0x9
ffffffe000201ffc:	00850513          	addi	a0,a0,8 # ffffffe00020b000 <swapper_pg_dir>
ffffffe000202000:	054000ef          	jal	ffffffe000202054 <create_mapping>
               PTE_V | PTE_R | PTE_W);
    
    // set satp with swapper_pg_dir

    // YOUR CODE HERE
    uint64_t root_pa = (uint64_t)swapper_pg_dir - PA2VA_OFFSET;
ffffffe000202004:	00009717          	auipc	a4,0x9
ffffffe000202008:	ffc70713          	addi	a4,a4,-4 # ffffffe00020b000 <swapper_pg_dir>
ffffffe00020200c:	04100793          	li	a5,65
ffffffe000202010:	01f79793          	slli	a5,a5,0x1f
ffffffe000202014:	00f707b3          	add	a5,a4,a5
ffffffe000202018:	fcf43823          	sd	a5,-48(s0)
    uint64_t satp_value = (8UL << 60) | (root_pa >> 12);
ffffffe00020201c:	fd043783          	ld	a5,-48(s0)
ffffffe000202020:	00c7d713          	srli	a4,a5,0xc
ffffffe000202024:	fff00793          	li	a5,-1
ffffffe000202028:	03f79793          	slli	a5,a5,0x3f
ffffffe00020202c:	00f767b3          	or	a5,a4,a5
ffffffe000202030:	fcf43423          	sd	a5,-56(s0)
    asm volatile("csrw satp, %0" :: "r"(satp_value) : "memory");
ffffffe000202034:	fc843783          	ld	a5,-56(s0)
ffffffe000202038:	18079073          	csrw	satp,a5

    // flush TLB
    asm volatile("sfence.vma zero, zero");
ffffffe00020203c:	12000073          	sfence.vma
    return;
ffffffe000202040:	00000013          	nop
}
ffffffe000202044:	03813083          	ld	ra,56(sp)
ffffffe000202048:	03013403          	ld	s0,48(sp)
ffffffe00020204c:	04010113          	addi	sp,sp,64
ffffffe000202050:	00008067          	ret

ffffffe000202054 <create_mapping>:

void create_mapping(uint64_t *pgtbl, uint64_t va, uint64_t pa, uint64_t sz, uint64_t perm) {
ffffffe000202054:	f3010113          	addi	sp,sp,-208
ffffffe000202058:	0c113423          	sd	ra,200(sp)
ffffffe00020205c:	0c813023          	sd	s0,192(sp)
ffffffe000202060:	0d010413          	addi	s0,sp,208
ffffffe000202064:	f4a43c23          	sd	a0,-168(s0)
ffffffe000202068:	f4b43823          	sd	a1,-176(s0)
ffffffe00020206c:	f4c43423          	sd	a2,-184(s0)
ffffffe000202070:	f4d43023          	sd	a3,-192(s0)
ffffffe000202074:	f2e43c23          	sd	a4,-200(s0)
     *
     * You may use kalloc() to allocate a page for a page-table directory when creating
     * multi-level page tables.
     * You may use the V bit to check whether a page-table entry exists.
    **/
    if (sz == 0)
ffffffe000202078:	f4043783          	ld	a5,-192(s0)
ffffffe00020207c:	22078e63          	beqz	a5,ffffffe0002022b8 <create_mapping+0x264>
        return;

    // The virtual and physical ranges must have the same offset within a page.
    uint64_t offset = va & (PGSIZE - 1);
ffffffe000202080:	f5043703          	ld	a4,-176(s0)
ffffffe000202084:	000017b7          	lui	a5,0x1
ffffffe000202088:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe00020208c:	00f777b3          	and	a5,a4,a5
ffffffe000202090:	fcf43023          	sd	a5,-64(s0)
    if ((pa & (PGSIZE - 1)) != offset)
ffffffe000202094:	f4843703          	ld	a4,-184(s0)
ffffffe000202098:	000017b7          	lui	a5,0x1
ffffffe00020209c:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe0002020a0:	00f777b3          	and	a5,a4,a5
ffffffe0002020a4:	fc043703          	ld	a4,-64(s0)
ffffffe0002020a8:	20f71c63          	bne	a4,a5,ffffffe0002022c0 <create_mapping+0x26c>
        return;

    // Map every 4 KiB page touched by the requested range.
    uint64_t va_page = va - offset;
ffffffe0002020ac:	f5043703          	ld	a4,-176(s0)
ffffffe0002020b0:	fc043783          	ld	a5,-64(s0)
ffffffe0002020b4:	40f707b3          	sub	a5,a4,a5
ffffffe0002020b8:	fef43423          	sd	a5,-24(s0)
    uint64_t pa_page = pa - offset;
ffffffe0002020bc:	f4843703          	ld	a4,-184(s0)
ffffffe0002020c0:	fc043783          	ld	a5,-64(s0)
ffffffe0002020c4:	40f707b3          	sub	a5,a4,a5
ffffffe0002020c8:	fef43023          	sd	a5,-32(s0)
    uint64_t pages = (offset + sz + PGSIZE - 1) / PGSIZE;
ffffffe0002020cc:	fc043703          	ld	a4,-64(s0)
ffffffe0002020d0:	f4043783          	ld	a5,-192(s0)
ffffffe0002020d4:	00f70733          	add	a4,a4,a5
ffffffe0002020d8:	000017b7          	lui	a5,0x1
ffffffe0002020dc:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe0002020e0:	00f707b3          	add	a5,a4,a5
ffffffe0002020e4:	00c7d793          	srli	a5,a5,0xc
ffffffe0002020e8:	faf43c23          	sd	a5,-72(s0)

    uint64_t *root = pgtbl;
ffffffe0002020ec:	f5843783          	ld	a5,-168(s0)
ffffffe0002020f0:	faf43823          	sd	a5,-80(s0)
    for (uint64_t n = 0; n < pages; n++) {
ffffffe0002020f4:	fc043c23          	sd	zero,-40(s0)
ffffffe0002020f8:	1b00006f          	j	ffffffe0002022a8 <create_mapping+0x254>
        uint64_t *table = root;
ffffffe0002020fc:	fb043783          	ld	a5,-80(s0)
ffffffe000202100:	fcf43823          	sd	a5,-48(s0)
        uint64_t vpn2 = (va_page >> 30) & 0x1ff;
ffffffe000202104:	fe843783          	ld	a5,-24(s0)
ffffffe000202108:	01e7d793          	srli	a5,a5,0x1e
ffffffe00020210c:	1ff7f793          	andi	a5,a5,511
ffffffe000202110:	faf43423          	sd	a5,-88(s0)
        uint64_t vpn1 = (va_page >> 21) & 0x1ff;
ffffffe000202114:	fe843783          	ld	a5,-24(s0)
ffffffe000202118:	0157d793          	srli	a5,a5,0x15
ffffffe00020211c:	1ff7f793          	andi	a5,a5,511
ffffffe000202120:	faf43023          	sd	a5,-96(s0)
        uint64_t vpn0 = (va_page >> 12) & 0x1ff;
ffffffe000202124:	fe843783          	ld	a5,-24(s0)
ffffffe000202128:	00c7d793          	srli	a5,a5,0xc
ffffffe00020212c:	1ff7f793          	andi	a5,a5,511
ffffffe000202130:	f8f43c23          	sd	a5,-104(s0)

        // Walk the level-2 and level-1 entries, allocating tables as needed.
        uint64_t indices[2] = { vpn2, vpn1 };
ffffffe000202134:	fa843783          	ld	a5,-88(s0)
ffffffe000202138:	f6f43423          	sd	a5,-152(s0)
ffffffe00020213c:	fa043783          	ld	a5,-96(s0)
ffffffe000202140:	f6f43823          	sd	a5,-144(s0)

        for (int level = 0; level < 2; level++) {
ffffffe000202144:	fc042623          	sw	zero,-52(s0)
ffffffe000202148:	0f80006f          	j	ffffffe000202240 <create_mapping+0x1ec>
            uint64_t *entry = &table[indices[level]];
ffffffe00020214c:	fcc42783          	lw	a5,-52(s0)
ffffffe000202150:	00379793          	slli	a5,a5,0x3
ffffffe000202154:	ff078793          	addi	a5,a5,-16
ffffffe000202158:	008787b3          	add	a5,a5,s0
ffffffe00020215c:	f787b783          	ld	a5,-136(a5)
ffffffe000202160:	00379793          	slli	a5,a5,0x3
ffffffe000202164:	fd043703          	ld	a4,-48(s0)
ffffffe000202168:	00f707b3          	add	a5,a4,a5
ffffffe00020216c:	f8f43823          	sd	a5,-112(s0)

            if (!(*entry & PTE_V)) {
ffffffe000202170:	f9043783          	ld	a5,-112(s0)
ffffffe000202174:	0007b783          	ld	a5,0(a5)
ffffffe000202178:	0017f793          	andi	a5,a5,1
ffffffe00020217c:	06079263          	bnez	a5,ffffffe0002021e0 <create_mapping+0x18c>
                uint64_t *next = (uint64_t *)kalloc();
ffffffe000202180:	885fe0ef          	jal	ffffffe000200a04 <kalloc>
ffffffe000202184:	f8a43423          	sd	a0,-120(s0)
                if (next == 0) {
ffffffe000202188:	f8843783          	ld	a5,-120(s0)
ffffffe00020218c:	00079a63          	bnez	a5,ffffffe0002021a0 <create_mapping+0x14c>
                    printk("create_mapping: kalloc failed\n");
ffffffe000202190:	00002517          	auipc	a0,0x2
ffffffe000202194:	19050513          	addi	a0,a0,400 # ffffffe000204320 <_srodata+0x320>
ffffffe000202198:	068010ef          	jal	ffffffe000203200 <printk>
                    return; // Prefer your project's panic routine here, if it has one.
ffffffe00020219c:	1280006f          	j	ffffffe0002022c4 <create_mapping+0x270>
                }

                memset(next, 0, PGSIZE);
ffffffe0002021a0:	00001637          	lui	a2,0x1
ffffffe0002021a4:	00000593          	li	a1,0
ffffffe0002021a8:	f8843503          	ld	a0,-120(s0)
ffffffe0002021ac:	174010ef          	jal	ffffffe000203320 <memset>

                // PTEs contain physical page numbers. kalloc() returned a VA.
                uint64_t next_pa = (uint64_t)next - PA2VA_OFFSET;
ffffffe0002021b0:	f8843703          	ld	a4,-120(s0)
ffffffe0002021b4:	04100793          	li	a5,65
ffffffe0002021b8:	01f79793          	slli	a5,a5,0x1f
ffffffe0002021bc:	00f707b3          	add	a5,a4,a5
ffffffe0002021c0:	f8f43023          	sd	a5,-128(s0)
                *entry = ((next_pa >> 12) << 10) | PTE_V;
ffffffe0002021c4:	f8043783          	ld	a5,-128(s0)
ffffffe0002021c8:	00c7d793          	srli	a5,a5,0xc
ffffffe0002021cc:	00a79793          	slli	a5,a5,0xa
ffffffe0002021d0:	0017e713          	ori	a4,a5,1
ffffffe0002021d4:	f9043783          	ld	a5,-112(s0)
ffffffe0002021d8:	00e7b023          	sd	a4,0(a5)
ffffffe0002021dc:	0240006f          	j	ffffffe000202200 <create_mapping+0x1ac>
            } else if (*entry & PTE_RWX_MASK) {
ffffffe0002021e0:	f9043783          	ld	a5,-112(s0)
ffffffe0002021e4:	0007b783          	ld	a5,0(a5)
ffffffe0002021e8:	00e7f793          	andi	a5,a5,14
ffffffe0002021ec:	00078a63          	beqz	a5,ffffffe000202200 <create_mapping+0x1ac>
                // An intermediate entry must point to another page table,
                // not be a leaf mapping.
                printk("create_mapping: unexpected leaf entry\n");
ffffffe0002021f0:	00002517          	auipc	a0,0x2
ffffffe0002021f4:	15050513          	addi	a0,a0,336 # ffffffe000204340 <_srodata+0x340>
ffffffe0002021f8:	008010ef          	jal	ffffffe000203200 <printk>
                return;
ffffffe0002021fc:	0c80006f          	j	ffffffe0002022c4 <create_mapping+0x270>
            }

            // Decode the child table's physical address, then convert it to a VA
            // so the kernel can access the table while building the mapping.
            uint64_t child_pa = ((*entry >> 10) & PTE_PPN_MASK) << 12;
ffffffe000202200:	f9043783          	ld	a5,-112(s0)
ffffffe000202204:	0007b783          	ld	a5,0(a5)
ffffffe000202208:	00a7d793          	srli	a5,a5,0xa
ffffffe00020220c:	00c79713          	slli	a4,a5,0xc
ffffffe000202210:	fff007b7          	lui	a5,0xfff00
ffffffe000202214:	0087d793          	srli	a5,a5,0x8
ffffffe000202218:	00f777b3          	and	a5,a4,a5
ffffffe00020221c:	f6f43c23          	sd	a5,-136(s0)
            table = (uint64_t *)(child_pa + PA2VA_OFFSET);
ffffffe000202220:	f7843703          	ld	a4,-136(s0)
ffffffe000202224:	fbf00793          	li	a5,-65
ffffffe000202228:	01f79793          	slli	a5,a5,0x1f
ffffffe00020222c:	00f707b3          	add	a5,a4,a5
ffffffe000202230:	fcf43823          	sd	a5,-48(s0)
        for (int level = 0; level < 2; level++) {
ffffffe000202234:	fcc42783          	lw	a5,-52(s0)
ffffffe000202238:	0017879b          	addiw	a5,a5,1 # fffffffffff00001 <VM_END+0xfff00001>
ffffffe00020223c:	fcf42623          	sw	a5,-52(s0)
ffffffe000202240:	fcc42783          	lw	a5,-52(s0)
ffffffe000202244:	0007871b          	sext.w	a4,a5
ffffffe000202248:	00100793          	li	a5,1
ffffffe00020224c:	f0e7d0e3          	bge	a5,a4,ffffffe00020214c <create_mapping+0xf8>
        }

        // Install the level-0 leaf PTE for this 4 KiB page.
        table[vpn0] = ((pa_page >> 12) << 10) | (perm & 0xff);
ffffffe000202250:	fe043783          	ld	a5,-32(s0)
ffffffe000202254:	00c7d793          	srli	a5,a5,0xc
ffffffe000202258:	00a79693          	slli	a3,a5,0xa
ffffffe00020225c:	f3843783          	ld	a5,-200(s0)
ffffffe000202260:	0ff7f713          	zext.b	a4,a5
ffffffe000202264:	f9843783          	ld	a5,-104(s0)
ffffffe000202268:	00379793          	slli	a5,a5,0x3
ffffffe00020226c:	fd043603          	ld	a2,-48(s0)
ffffffe000202270:	00f607b3          	add	a5,a2,a5
ffffffe000202274:	00e6e733          	or	a4,a3,a4
ffffffe000202278:	00e7b023          	sd	a4,0(a5)

        va_page += PGSIZE;
ffffffe00020227c:	fe843703          	ld	a4,-24(s0)
ffffffe000202280:	000017b7          	lui	a5,0x1
ffffffe000202284:	00f707b3          	add	a5,a4,a5
ffffffe000202288:	fef43423          	sd	a5,-24(s0)
        pa_page += PGSIZE;
ffffffe00020228c:	fe043703          	ld	a4,-32(s0)
ffffffe000202290:	000017b7          	lui	a5,0x1
ffffffe000202294:	00f707b3          	add	a5,a4,a5
ffffffe000202298:	fef43023          	sd	a5,-32(s0)
    for (uint64_t n = 0; n < pages; n++) {
ffffffe00020229c:	fd843783          	ld	a5,-40(s0)
ffffffe0002022a0:	00178793          	addi	a5,a5,1 # 1001 <PGSIZE+0x1>
ffffffe0002022a4:	fcf43c23          	sd	a5,-40(s0)
ffffffe0002022a8:	fd843703          	ld	a4,-40(s0)
ffffffe0002022ac:	fb843783          	ld	a5,-72(s0)
ffffffe0002022b0:	e4f766e3          	bltu	a4,a5,ffffffe0002020fc <create_mapping+0xa8>
ffffffe0002022b4:	0100006f          	j	ffffffe0002022c4 <create_mapping+0x270>
        return;
ffffffe0002022b8:	00000013          	nop
ffffffe0002022bc:	0080006f          	j	ffffffe0002022c4 <create_mapping+0x270>
        return;
ffffffe0002022c0:	00000013          	nop
    }
}
ffffffe0002022c4:	0c813083          	ld	ra,200(sp)
ffffffe0002022c8:	0c013403          	ld	s0,192(sp)
ffffffe0002022cc:	0d010113          	addi	sp,sp,208
ffffffe0002022d0:	00008067          	ret

ffffffe0002022d4 <start_kernel>:
#include "printk.h"
#include "proc.h"

extern void test();

int start_kernel() {
ffffffe0002022d4:	ff010113          	addi	sp,sp,-16
ffffffe0002022d8:	00113423          	sd	ra,8(sp)
ffffffe0002022dc:	00813023          	sd	s0,0(sp)
ffffffe0002022e0:	01010413          	addi	s0,sp,16
    printk("2024");
ffffffe0002022e4:	00002517          	auipc	a0,0x2
ffffffe0002022e8:	08450513          	addi	a0,a0,132 # ffffffe000204368 <_srodata+0x368>
ffffffe0002022ec:	715000ef          	jal	ffffffe000203200 <printk>
    printk(" ZJU Operating System\n");
ffffffe0002022f0:	00002517          	auipc	a0,0x2
ffffffe0002022f4:	08050513          	addi	a0,a0,128 # ffffffe000204370 <_srodata+0x370>
ffffffe0002022f8:	709000ef          	jal	ffffffe000203200 <printk>

    schedule();
ffffffe0002022fc:	859fe0ef          	jal	ffffffe000200b54 <schedule>
    test();
ffffffe000202300:	01c000ef          	jal	ffffffe00020231c <test>
    return 0;
ffffffe000202304:	00000793          	li	a5,0
}
ffffffe000202308:	00078513          	mv	a0,a5
ffffffe00020230c:	00813083          	ld	ra,8(sp)
ffffffe000202310:	00013403          	ld	s0,0(sp)
ffffffe000202314:	01010113          	addi	sp,sp,16
ffffffe000202318:	00008067          	ret

ffffffe00020231c <test>:
#include "sbi.h"

#include "printk.h"

void test() {
ffffffe00020231c:	fe010113          	addi	sp,sp,-32
ffffffe000202320:	00113c23          	sd	ra,24(sp)
ffffffe000202324:	00813823          	sd	s0,16(sp)
ffffffe000202328:	02010413          	addi	s0,sp,32
    int i = 0;
ffffffe00020232c:	fe042623          	sw	zero,-20(s0)
    while (1) {
        if ((++i) % 100000000 == 0) {
ffffffe000202330:	fec42783          	lw	a5,-20(s0)
ffffffe000202334:	0017879b          	addiw	a5,a5,1
ffffffe000202338:	fef42623          	sw	a5,-20(s0)
ffffffe00020233c:	fec42783          	lw	a5,-20(s0)
ffffffe000202340:	00078713          	mv	a4,a5
ffffffe000202344:	05f5e7b7          	lui	a5,0x5f5e
ffffffe000202348:	1007879b          	addiw	a5,a5,256 # 5f5e100 <OPENSBI_SIZE+0x5d5e100>
ffffffe00020234c:	02f767bb          	remw	a5,a4,a5
ffffffe000202350:	0007879b          	sext.w	a5,a5
ffffffe000202354:	fc079ee3          	bnez	a5,ffffffe000202330 <test+0x14>
            printk("kernel is running!\n");
ffffffe000202358:	00002517          	auipc	a0,0x2
ffffffe00020235c:	03050513          	addi	a0,a0,48 # ffffffe000204388 <_srodata+0x388>
ffffffe000202360:	6a1000ef          	jal	ffffffe000203200 <printk>
            i = 0;
ffffffe000202364:	fe042623          	sw	zero,-20(s0)
        if ((++i) % 100000000 == 0) {
ffffffe000202368:	fc9ff06f          	j	ffffffe000202330 <test+0x14>

ffffffe00020236c <putc>:
// credit: 45gfg9 <45gfg9@45gfg9.net>

#include "printk.h"
#include "sbi.h"

int putc(int c) {
ffffffe00020236c:	fe010113          	addi	sp,sp,-32
ffffffe000202370:	00113c23          	sd	ra,24(sp)
ffffffe000202374:	00813823          	sd	s0,16(sp)
ffffffe000202378:	02010413          	addi	s0,sp,32
ffffffe00020237c:	00050793          	mv	a5,a0
ffffffe000202380:	fef42623          	sw	a5,-20(s0)
    sbi_debug_console_write_byte(c);
ffffffe000202384:	fec42783          	lw	a5,-20(s0)
ffffffe000202388:	0ff7f793          	zext.b	a5,a5
ffffffe00020238c:	00078513          	mv	a0,a5
ffffffe000202390:	b1cff0ef          	jal	ffffffe0002016ac <sbi_debug_console_write_byte>
    return (char)c;
ffffffe000202394:	fec42783          	lw	a5,-20(s0)
ffffffe000202398:	0ff7f793          	zext.b	a5,a5
ffffffe00020239c:	0007879b          	sext.w	a5,a5
}
ffffffe0002023a0:	00078513          	mv	a0,a5
ffffffe0002023a4:	01813083          	ld	ra,24(sp)
ffffffe0002023a8:	01013403          	ld	s0,16(sp)
ffffffe0002023ac:	02010113          	addi	sp,sp,32
ffffffe0002023b0:	00008067          	ret

ffffffe0002023b4 <isspace>:
    bool sign;
    int width;
    int prec;
};

int isspace(int c) {
ffffffe0002023b4:	fe010113          	addi	sp,sp,-32
ffffffe0002023b8:	00813c23          	sd	s0,24(sp)
ffffffe0002023bc:	02010413          	addi	s0,sp,32
ffffffe0002023c0:	00050793          	mv	a5,a0
ffffffe0002023c4:	fef42623          	sw	a5,-20(s0)
    return c == ' ' || (c >= '\t' && c <= '\r');
ffffffe0002023c8:	fec42783          	lw	a5,-20(s0)
ffffffe0002023cc:	0007871b          	sext.w	a4,a5
ffffffe0002023d0:	02000793          	li	a5,32
ffffffe0002023d4:	02f70263          	beq	a4,a5,ffffffe0002023f8 <isspace+0x44>
ffffffe0002023d8:	fec42783          	lw	a5,-20(s0)
ffffffe0002023dc:	0007871b          	sext.w	a4,a5
ffffffe0002023e0:	00800793          	li	a5,8
ffffffe0002023e4:	00e7de63          	bge	a5,a4,ffffffe000202400 <isspace+0x4c>
ffffffe0002023e8:	fec42783          	lw	a5,-20(s0)
ffffffe0002023ec:	0007871b          	sext.w	a4,a5
ffffffe0002023f0:	00d00793          	li	a5,13
ffffffe0002023f4:	00e7c663          	blt	a5,a4,ffffffe000202400 <isspace+0x4c>
ffffffe0002023f8:	00100793          	li	a5,1
ffffffe0002023fc:	0080006f          	j	ffffffe000202404 <isspace+0x50>
ffffffe000202400:	00000793          	li	a5,0
}
ffffffe000202404:	00078513          	mv	a0,a5
ffffffe000202408:	01813403          	ld	s0,24(sp)
ffffffe00020240c:	02010113          	addi	sp,sp,32
ffffffe000202410:	00008067          	ret

ffffffe000202414 <strtol>:

long strtol(const char *restrict nptr, char **restrict endptr, int base) {
ffffffe000202414:	fb010113          	addi	sp,sp,-80
ffffffe000202418:	04113423          	sd	ra,72(sp)
ffffffe00020241c:	04813023          	sd	s0,64(sp)
ffffffe000202420:	05010413          	addi	s0,sp,80
ffffffe000202424:	fca43423          	sd	a0,-56(s0)
ffffffe000202428:	fcb43023          	sd	a1,-64(s0)
ffffffe00020242c:	00060793          	mv	a5,a2
ffffffe000202430:	faf42e23          	sw	a5,-68(s0)
    long ret = 0;
ffffffe000202434:	fe043423          	sd	zero,-24(s0)
    bool neg = false;
ffffffe000202438:	fe0403a3          	sb	zero,-25(s0)
    const char *p = nptr;
ffffffe00020243c:	fc843783          	ld	a5,-56(s0)
ffffffe000202440:	fcf43c23          	sd	a5,-40(s0)

    while (isspace(*p)) {
ffffffe000202444:	0100006f          	j	ffffffe000202454 <strtol+0x40>
        p++;
ffffffe000202448:	fd843783          	ld	a5,-40(s0)
ffffffe00020244c:	00178793          	addi	a5,a5,1
ffffffe000202450:	fcf43c23          	sd	a5,-40(s0)
    while (isspace(*p)) {
ffffffe000202454:	fd843783          	ld	a5,-40(s0)
ffffffe000202458:	0007c783          	lbu	a5,0(a5)
ffffffe00020245c:	0007879b          	sext.w	a5,a5
ffffffe000202460:	00078513          	mv	a0,a5
ffffffe000202464:	f51ff0ef          	jal	ffffffe0002023b4 <isspace>
ffffffe000202468:	00050793          	mv	a5,a0
ffffffe00020246c:	fc079ee3          	bnez	a5,ffffffe000202448 <strtol+0x34>
    }

    if (*p == '-') {
ffffffe000202470:	fd843783          	ld	a5,-40(s0)
ffffffe000202474:	0007c783          	lbu	a5,0(a5)
ffffffe000202478:	00078713          	mv	a4,a5
ffffffe00020247c:	02d00793          	li	a5,45
ffffffe000202480:	00f71e63          	bne	a4,a5,ffffffe00020249c <strtol+0x88>
        neg = true;
ffffffe000202484:	00100793          	li	a5,1
ffffffe000202488:	fef403a3          	sb	a5,-25(s0)
        p++;
ffffffe00020248c:	fd843783          	ld	a5,-40(s0)
ffffffe000202490:	00178793          	addi	a5,a5,1
ffffffe000202494:	fcf43c23          	sd	a5,-40(s0)
ffffffe000202498:	0240006f          	j	ffffffe0002024bc <strtol+0xa8>
    } else if (*p == '+') {
ffffffe00020249c:	fd843783          	ld	a5,-40(s0)
ffffffe0002024a0:	0007c783          	lbu	a5,0(a5)
ffffffe0002024a4:	00078713          	mv	a4,a5
ffffffe0002024a8:	02b00793          	li	a5,43
ffffffe0002024ac:	00f71863          	bne	a4,a5,ffffffe0002024bc <strtol+0xa8>
        p++;
ffffffe0002024b0:	fd843783          	ld	a5,-40(s0)
ffffffe0002024b4:	00178793          	addi	a5,a5,1
ffffffe0002024b8:	fcf43c23          	sd	a5,-40(s0)
    }

    if (base == 0) {
ffffffe0002024bc:	fbc42783          	lw	a5,-68(s0)
ffffffe0002024c0:	0007879b          	sext.w	a5,a5
ffffffe0002024c4:	06079c63          	bnez	a5,ffffffe00020253c <strtol+0x128>
        if (*p == '0') {
ffffffe0002024c8:	fd843783          	ld	a5,-40(s0)
ffffffe0002024cc:	0007c783          	lbu	a5,0(a5)
ffffffe0002024d0:	00078713          	mv	a4,a5
ffffffe0002024d4:	03000793          	li	a5,48
ffffffe0002024d8:	04f71e63          	bne	a4,a5,ffffffe000202534 <strtol+0x120>
            p++;
ffffffe0002024dc:	fd843783          	ld	a5,-40(s0)
ffffffe0002024e0:	00178793          	addi	a5,a5,1
ffffffe0002024e4:	fcf43c23          	sd	a5,-40(s0)
            if (*p == 'x' || *p == 'X') {
ffffffe0002024e8:	fd843783          	ld	a5,-40(s0)
ffffffe0002024ec:	0007c783          	lbu	a5,0(a5)
ffffffe0002024f0:	00078713          	mv	a4,a5
ffffffe0002024f4:	07800793          	li	a5,120
ffffffe0002024f8:	00f70c63          	beq	a4,a5,ffffffe000202510 <strtol+0xfc>
ffffffe0002024fc:	fd843783          	ld	a5,-40(s0)
ffffffe000202500:	0007c783          	lbu	a5,0(a5)
ffffffe000202504:	00078713          	mv	a4,a5
ffffffe000202508:	05800793          	li	a5,88
ffffffe00020250c:	00f71e63          	bne	a4,a5,ffffffe000202528 <strtol+0x114>
                base = 16;
ffffffe000202510:	01000793          	li	a5,16
ffffffe000202514:	faf42e23          	sw	a5,-68(s0)
                p++;
ffffffe000202518:	fd843783          	ld	a5,-40(s0)
ffffffe00020251c:	00178793          	addi	a5,a5,1
ffffffe000202520:	fcf43c23          	sd	a5,-40(s0)
ffffffe000202524:	0180006f          	j	ffffffe00020253c <strtol+0x128>
            } else {
                base = 8;
ffffffe000202528:	00800793          	li	a5,8
ffffffe00020252c:	faf42e23          	sw	a5,-68(s0)
ffffffe000202530:	00c0006f          	j	ffffffe00020253c <strtol+0x128>
            }
        } else {
            base = 10;
ffffffe000202534:	00a00793          	li	a5,10
ffffffe000202538:	faf42e23          	sw	a5,-68(s0)
        }
    }

    while (1) {
        int digit;
        if (*p >= '0' && *p <= '9') {
ffffffe00020253c:	fd843783          	ld	a5,-40(s0)
ffffffe000202540:	0007c783          	lbu	a5,0(a5)
ffffffe000202544:	00078713          	mv	a4,a5
ffffffe000202548:	02f00793          	li	a5,47
ffffffe00020254c:	02e7f863          	bgeu	a5,a4,ffffffe00020257c <strtol+0x168>
ffffffe000202550:	fd843783          	ld	a5,-40(s0)
ffffffe000202554:	0007c783          	lbu	a5,0(a5)
ffffffe000202558:	00078713          	mv	a4,a5
ffffffe00020255c:	03900793          	li	a5,57
ffffffe000202560:	00e7ee63          	bltu	a5,a4,ffffffe00020257c <strtol+0x168>
            digit = *p - '0';
ffffffe000202564:	fd843783          	ld	a5,-40(s0)
ffffffe000202568:	0007c783          	lbu	a5,0(a5)
ffffffe00020256c:	0007879b          	sext.w	a5,a5
ffffffe000202570:	fd07879b          	addiw	a5,a5,-48
ffffffe000202574:	fcf42a23          	sw	a5,-44(s0)
ffffffe000202578:	0800006f          	j	ffffffe0002025f8 <strtol+0x1e4>
        } else if (*p >= 'a' && *p <= 'z') {
ffffffe00020257c:	fd843783          	ld	a5,-40(s0)
ffffffe000202580:	0007c783          	lbu	a5,0(a5)
ffffffe000202584:	00078713          	mv	a4,a5
ffffffe000202588:	06000793          	li	a5,96
ffffffe00020258c:	02e7f863          	bgeu	a5,a4,ffffffe0002025bc <strtol+0x1a8>
ffffffe000202590:	fd843783          	ld	a5,-40(s0)
ffffffe000202594:	0007c783          	lbu	a5,0(a5)
ffffffe000202598:	00078713          	mv	a4,a5
ffffffe00020259c:	07a00793          	li	a5,122
ffffffe0002025a0:	00e7ee63          	bltu	a5,a4,ffffffe0002025bc <strtol+0x1a8>
            digit = *p - ('a' - 10);
ffffffe0002025a4:	fd843783          	ld	a5,-40(s0)
ffffffe0002025a8:	0007c783          	lbu	a5,0(a5)
ffffffe0002025ac:	0007879b          	sext.w	a5,a5
ffffffe0002025b0:	fa97879b          	addiw	a5,a5,-87
ffffffe0002025b4:	fcf42a23          	sw	a5,-44(s0)
ffffffe0002025b8:	0400006f          	j	ffffffe0002025f8 <strtol+0x1e4>
        } else if (*p >= 'A' && *p <= 'Z') {
ffffffe0002025bc:	fd843783          	ld	a5,-40(s0)
ffffffe0002025c0:	0007c783          	lbu	a5,0(a5)
ffffffe0002025c4:	00078713          	mv	a4,a5
ffffffe0002025c8:	04000793          	li	a5,64
ffffffe0002025cc:	06e7f863          	bgeu	a5,a4,ffffffe00020263c <strtol+0x228>
ffffffe0002025d0:	fd843783          	ld	a5,-40(s0)
ffffffe0002025d4:	0007c783          	lbu	a5,0(a5)
ffffffe0002025d8:	00078713          	mv	a4,a5
ffffffe0002025dc:	05a00793          	li	a5,90
ffffffe0002025e0:	04e7ee63          	bltu	a5,a4,ffffffe00020263c <strtol+0x228>
            digit = *p - ('A' - 10);
ffffffe0002025e4:	fd843783          	ld	a5,-40(s0)
ffffffe0002025e8:	0007c783          	lbu	a5,0(a5)
ffffffe0002025ec:	0007879b          	sext.w	a5,a5
ffffffe0002025f0:	fc97879b          	addiw	a5,a5,-55
ffffffe0002025f4:	fcf42a23          	sw	a5,-44(s0)
        } else {
            break;
        }

        if (digit >= base) {
ffffffe0002025f8:	fd442783          	lw	a5,-44(s0)
ffffffe0002025fc:	00078713          	mv	a4,a5
ffffffe000202600:	fbc42783          	lw	a5,-68(s0)
ffffffe000202604:	0007071b          	sext.w	a4,a4
ffffffe000202608:	0007879b          	sext.w	a5,a5
ffffffe00020260c:	02f75663          	bge	a4,a5,ffffffe000202638 <strtol+0x224>
            break;
        }

        ret = ret * base + digit;
ffffffe000202610:	fbc42703          	lw	a4,-68(s0)
ffffffe000202614:	fe843783          	ld	a5,-24(s0)
ffffffe000202618:	02f70733          	mul	a4,a4,a5
ffffffe00020261c:	fd442783          	lw	a5,-44(s0)
ffffffe000202620:	00f707b3          	add	a5,a4,a5
ffffffe000202624:	fef43423          	sd	a5,-24(s0)
        p++;
ffffffe000202628:	fd843783          	ld	a5,-40(s0)
ffffffe00020262c:	00178793          	addi	a5,a5,1
ffffffe000202630:	fcf43c23          	sd	a5,-40(s0)
    while (1) {
ffffffe000202634:	f09ff06f          	j	ffffffe00020253c <strtol+0x128>
            break;
ffffffe000202638:	00000013          	nop
    }

    if (endptr) {
ffffffe00020263c:	fc043783          	ld	a5,-64(s0)
ffffffe000202640:	00078863          	beqz	a5,ffffffe000202650 <strtol+0x23c>
        *endptr = (char *)p;
ffffffe000202644:	fc043783          	ld	a5,-64(s0)
ffffffe000202648:	fd843703          	ld	a4,-40(s0)
ffffffe00020264c:	00e7b023          	sd	a4,0(a5)
    }

    return neg ? -ret : ret;
ffffffe000202650:	fe744783          	lbu	a5,-25(s0)
ffffffe000202654:	0ff7f793          	zext.b	a5,a5
ffffffe000202658:	00078863          	beqz	a5,ffffffe000202668 <strtol+0x254>
ffffffe00020265c:	fe843783          	ld	a5,-24(s0)
ffffffe000202660:	40f007b3          	neg	a5,a5
ffffffe000202664:	0080006f          	j	ffffffe00020266c <strtol+0x258>
ffffffe000202668:	fe843783          	ld	a5,-24(s0)
}
ffffffe00020266c:	00078513          	mv	a0,a5
ffffffe000202670:	04813083          	ld	ra,72(sp)
ffffffe000202674:	04013403          	ld	s0,64(sp)
ffffffe000202678:	05010113          	addi	sp,sp,80
ffffffe00020267c:	00008067          	ret

ffffffe000202680 <puts_wo_nl>:

// puts without newline
static int puts_wo_nl(int (*putch)(int), const char *s) {
ffffffe000202680:	fd010113          	addi	sp,sp,-48
ffffffe000202684:	02113423          	sd	ra,40(sp)
ffffffe000202688:	02813023          	sd	s0,32(sp)
ffffffe00020268c:	03010413          	addi	s0,sp,48
ffffffe000202690:	fca43c23          	sd	a0,-40(s0)
ffffffe000202694:	fcb43823          	sd	a1,-48(s0)
    if (!s) {
ffffffe000202698:	fd043783          	ld	a5,-48(s0)
ffffffe00020269c:	00079863          	bnez	a5,ffffffe0002026ac <puts_wo_nl+0x2c>
        s = "(null)";
ffffffe0002026a0:	00002797          	auipc	a5,0x2
ffffffe0002026a4:	d0078793          	addi	a5,a5,-768 # ffffffe0002043a0 <_srodata+0x3a0>
ffffffe0002026a8:	fcf43823          	sd	a5,-48(s0)
    }
    const char *p = s;
ffffffe0002026ac:	fd043783          	ld	a5,-48(s0)
ffffffe0002026b0:	fef43423          	sd	a5,-24(s0)
    while (*p) {
ffffffe0002026b4:	0240006f          	j	ffffffe0002026d8 <puts_wo_nl+0x58>
        putch(*p++);
ffffffe0002026b8:	fe843783          	ld	a5,-24(s0)
ffffffe0002026bc:	00178713          	addi	a4,a5,1
ffffffe0002026c0:	fee43423          	sd	a4,-24(s0)
ffffffe0002026c4:	0007c783          	lbu	a5,0(a5)
ffffffe0002026c8:	0007871b          	sext.w	a4,a5
ffffffe0002026cc:	fd843783          	ld	a5,-40(s0)
ffffffe0002026d0:	00070513          	mv	a0,a4
ffffffe0002026d4:	000780e7          	jalr	a5
    while (*p) {
ffffffe0002026d8:	fe843783          	ld	a5,-24(s0)
ffffffe0002026dc:	0007c783          	lbu	a5,0(a5)
ffffffe0002026e0:	fc079ce3          	bnez	a5,ffffffe0002026b8 <puts_wo_nl+0x38>
    }
    return p - s;
ffffffe0002026e4:	fe843703          	ld	a4,-24(s0)
ffffffe0002026e8:	fd043783          	ld	a5,-48(s0)
ffffffe0002026ec:	40f707b3          	sub	a5,a4,a5
ffffffe0002026f0:	0007879b          	sext.w	a5,a5
}
ffffffe0002026f4:	00078513          	mv	a0,a5
ffffffe0002026f8:	02813083          	ld	ra,40(sp)
ffffffe0002026fc:	02013403          	ld	s0,32(sp)
ffffffe000202700:	03010113          	addi	sp,sp,48
ffffffe000202704:	00008067          	ret

ffffffe000202708 <print_dec_int>:

static int print_dec_int(int (*putch)(int), unsigned long num, bool is_signed, struct fmt_flags *flags) {
ffffffe000202708:	f9010113          	addi	sp,sp,-112
ffffffe00020270c:	06113423          	sd	ra,104(sp)
ffffffe000202710:	06813023          	sd	s0,96(sp)
ffffffe000202714:	07010413          	addi	s0,sp,112
ffffffe000202718:	faa43423          	sd	a0,-88(s0)
ffffffe00020271c:	fab43023          	sd	a1,-96(s0)
ffffffe000202720:	00060793          	mv	a5,a2
ffffffe000202724:	f8d43823          	sd	a3,-112(s0)
ffffffe000202728:	f8f40fa3          	sb	a5,-97(s0)
    if (is_signed && num == 0x8000000000000000UL) {
ffffffe00020272c:	f9f44783          	lbu	a5,-97(s0)
ffffffe000202730:	0ff7f793          	zext.b	a5,a5
ffffffe000202734:	02078663          	beqz	a5,ffffffe000202760 <print_dec_int+0x58>
ffffffe000202738:	fa043703          	ld	a4,-96(s0)
ffffffe00020273c:	fff00793          	li	a5,-1
ffffffe000202740:	03f79793          	slli	a5,a5,0x3f
ffffffe000202744:	00f71e63          	bne	a4,a5,ffffffe000202760 <print_dec_int+0x58>
        // special case for 0x8000000000000000
        return puts_wo_nl(putch, "-9223372036854775808");
ffffffe000202748:	00002597          	auipc	a1,0x2
ffffffe00020274c:	c6058593          	addi	a1,a1,-928 # ffffffe0002043a8 <_srodata+0x3a8>
ffffffe000202750:	fa843503          	ld	a0,-88(s0)
ffffffe000202754:	f2dff0ef          	jal	ffffffe000202680 <puts_wo_nl>
ffffffe000202758:	00050793          	mv	a5,a0
ffffffe00020275c:	2a00006f          	j	ffffffe0002029fc <print_dec_int+0x2f4>
    }

    if (flags->prec == 0 && num == 0) {
ffffffe000202760:	f9043783          	ld	a5,-112(s0)
ffffffe000202764:	00c7a783          	lw	a5,12(a5)
ffffffe000202768:	00079a63          	bnez	a5,ffffffe00020277c <print_dec_int+0x74>
ffffffe00020276c:	fa043783          	ld	a5,-96(s0)
ffffffe000202770:	00079663          	bnez	a5,ffffffe00020277c <print_dec_int+0x74>
        return 0;
ffffffe000202774:	00000793          	li	a5,0
ffffffe000202778:	2840006f          	j	ffffffe0002029fc <print_dec_int+0x2f4>
    }

    bool neg = false;
ffffffe00020277c:	fe0407a3          	sb	zero,-17(s0)

    if (is_signed && (long)num < 0) {
ffffffe000202780:	f9f44783          	lbu	a5,-97(s0)
ffffffe000202784:	0ff7f793          	zext.b	a5,a5
ffffffe000202788:	02078063          	beqz	a5,ffffffe0002027a8 <print_dec_int+0xa0>
ffffffe00020278c:	fa043783          	ld	a5,-96(s0)
ffffffe000202790:	0007dc63          	bgez	a5,ffffffe0002027a8 <print_dec_int+0xa0>
        neg = true;
ffffffe000202794:	00100793          	li	a5,1
ffffffe000202798:	fef407a3          	sb	a5,-17(s0)
        num = -num;
ffffffe00020279c:	fa043783          	ld	a5,-96(s0)
ffffffe0002027a0:	40f007b3          	neg	a5,a5
ffffffe0002027a4:	faf43023          	sd	a5,-96(s0)
    }

    char buf[20];
    int decdigits = 0;
ffffffe0002027a8:	fe042423          	sw	zero,-24(s0)

    bool has_sign_char = is_signed && (neg || flags->sign || flags->spaceflag);
ffffffe0002027ac:	f9f44783          	lbu	a5,-97(s0)
ffffffe0002027b0:	0ff7f793          	zext.b	a5,a5
ffffffe0002027b4:	02078863          	beqz	a5,ffffffe0002027e4 <print_dec_int+0xdc>
ffffffe0002027b8:	fef44783          	lbu	a5,-17(s0)
ffffffe0002027bc:	0ff7f793          	zext.b	a5,a5
ffffffe0002027c0:	00079e63          	bnez	a5,ffffffe0002027dc <print_dec_int+0xd4>
ffffffe0002027c4:	f9043783          	ld	a5,-112(s0)
ffffffe0002027c8:	0057c783          	lbu	a5,5(a5)
ffffffe0002027cc:	00079863          	bnez	a5,ffffffe0002027dc <print_dec_int+0xd4>
ffffffe0002027d0:	f9043783          	ld	a5,-112(s0)
ffffffe0002027d4:	0047c783          	lbu	a5,4(a5)
ffffffe0002027d8:	00078663          	beqz	a5,ffffffe0002027e4 <print_dec_int+0xdc>
ffffffe0002027dc:	00100793          	li	a5,1
ffffffe0002027e0:	0080006f          	j	ffffffe0002027e8 <print_dec_int+0xe0>
ffffffe0002027e4:	00000793          	li	a5,0
ffffffe0002027e8:	fcf40ba3          	sb	a5,-41(s0)
ffffffe0002027ec:	fd744783          	lbu	a5,-41(s0)
ffffffe0002027f0:	0017f793          	andi	a5,a5,1
ffffffe0002027f4:	fcf40ba3          	sb	a5,-41(s0)

    do {
        buf[decdigits++] = num % 10 + '0';
ffffffe0002027f8:	fa043703          	ld	a4,-96(s0)
ffffffe0002027fc:	00a00793          	li	a5,10
ffffffe000202800:	02f777b3          	remu	a5,a4,a5
ffffffe000202804:	0ff7f713          	zext.b	a4,a5
ffffffe000202808:	fe842783          	lw	a5,-24(s0)
ffffffe00020280c:	0017869b          	addiw	a3,a5,1
ffffffe000202810:	fed42423          	sw	a3,-24(s0)
ffffffe000202814:	0307071b          	addiw	a4,a4,48
ffffffe000202818:	0ff77713          	zext.b	a4,a4
ffffffe00020281c:	ff078793          	addi	a5,a5,-16
ffffffe000202820:	008787b3          	add	a5,a5,s0
ffffffe000202824:	fce78423          	sb	a4,-56(a5)
        num /= 10;
ffffffe000202828:	fa043703          	ld	a4,-96(s0)
ffffffe00020282c:	00a00793          	li	a5,10
ffffffe000202830:	02f757b3          	divu	a5,a4,a5
ffffffe000202834:	faf43023          	sd	a5,-96(s0)
    } while (num);
ffffffe000202838:	fa043783          	ld	a5,-96(s0)
ffffffe00020283c:	fa079ee3          	bnez	a5,ffffffe0002027f8 <print_dec_int+0xf0>

    if (flags->prec == -1 && flags->zeroflag) {
ffffffe000202840:	f9043783          	ld	a5,-112(s0)
ffffffe000202844:	00c7a783          	lw	a5,12(a5)
ffffffe000202848:	00078713          	mv	a4,a5
ffffffe00020284c:	fff00793          	li	a5,-1
ffffffe000202850:	02f71063          	bne	a4,a5,ffffffe000202870 <print_dec_int+0x168>
ffffffe000202854:	f9043783          	ld	a5,-112(s0)
ffffffe000202858:	0037c783          	lbu	a5,3(a5)
ffffffe00020285c:	00078a63          	beqz	a5,ffffffe000202870 <print_dec_int+0x168>
        flags->prec = flags->width;
ffffffe000202860:	f9043783          	ld	a5,-112(s0)
ffffffe000202864:	0087a703          	lw	a4,8(a5)
ffffffe000202868:	f9043783          	ld	a5,-112(s0)
ffffffe00020286c:	00e7a623          	sw	a4,12(a5)
    }

    int written = 0;
ffffffe000202870:	fe042223          	sw	zero,-28(s0)

    for (int i = flags->width - __MAX(decdigits, flags->prec) - has_sign_char; i > 0; i--) {
ffffffe000202874:	f9043783          	ld	a5,-112(s0)
ffffffe000202878:	0087a703          	lw	a4,8(a5)
ffffffe00020287c:	fe842783          	lw	a5,-24(s0)
ffffffe000202880:	fcf42823          	sw	a5,-48(s0)
ffffffe000202884:	f9043783          	ld	a5,-112(s0)
ffffffe000202888:	00c7a783          	lw	a5,12(a5)
ffffffe00020288c:	fcf42623          	sw	a5,-52(s0)
ffffffe000202890:	fd042783          	lw	a5,-48(s0)
ffffffe000202894:	00078593          	mv	a1,a5
ffffffe000202898:	fcc42783          	lw	a5,-52(s0)
ffffffe00020289c:	00078613          	mv	a2,a5
ffffffe0002028a0:	0006069b          	sext.w	a3,a2
ffffffe0002028a4:	0005879b          	sext.w	a5,a1
ffffffe0002028a8:	00f6d463          	bge	a3,a5,ffffffe0002028b0 <print_dec_int+0x1a8>
ffffffe0002028ac:	00058613          	mv	a2,a1
ffffffe0002028b0:	0006079b          	sext.w	a5,a2
ffffffe0002028b4:	40f707bb          	subw	a5,a4,a5
ffffffe0002028b8:	0007871b          	sext.w	a4,a5
ffffffe0002028bc:	fd744783          	lbu	a5,-41(s0)
ffffffe0002028c0:	0007879b          	sext.w	a5,a5
ffffffe0002028c4:	40f707bb          	subw	a5,a4,a5
ffffffe0002028c8:	fef42023          	sw	a5,-32(s0)
ffffffe0002028cc:	0280006f          	j	ffffffe0002028f4 <print_dec_int+0x1ec>
        putch(' ');
ffffffe0002028d0:	fa843783          	ld	a5,-88(s0)
ffffffe0002028d4:	02000513          	li	a0,32
ffffffe0002028d8:	000780e7          	jalr	a5
        ++written;
ffffffe0002028dc:	fe442783          	lw	a5,-28(s0)
ffffffe0002028e0:	0017879b          	addiw	a5,a5,1
ffffffe0002028e4:	fef42223          	sw	a5,-28(s0)
    for (int i = flags->width - __MAX(decdigits, flags->prec) - has_sign_char; i > 0; i--) {
ffffffe0002028e8:	fe042783          	lw	a5,-32(s0)
ffffffe0002028ec:	fff7879b          	addiw	a5,a5,-1
ffffffe0002028f0:	fef42023          	sw	a5,-32(s0)
ffffffe0002028f4:	fe042783          	lw	a5,-32(s0)
ffffffe0002028f8:	0007879b          	sext.w	a5,a5
ffffffe0002028fc:	fcf04ae3          	bgtz	a5,ffffffe0002028d0 <print_dec_int+0x1c8>
    }

    if (has_sign_char) {
ffffffe000202900:	fd744783          	lbu	a5,-41(s0)
ffffffe000202904:	0ff7f793          	zext.b	a5,a5
ffffffe000202908:	04078463          	beqz	a5,ffffffe000202950 <print_dec_int+0x248>
        putch(neg ? '-' : flags->sign ? '+' : ' ');
ffffffe00020290c:	fef44783          	lbu	a5,-17(s0)
ffffffe000202910:	0ff7f793          	zext.b	a5,a5
ffffffe000202914:	00078663          	beqz	a5,ffffffe000202920 <print_dec_int+0x218>
ffffffe000202918:	02d00793          	li	a5,45
ffffffe00020291c:	01c0006f          	j	ffffffe000202938 <print_dec_int+0x230>
ffffffe000202920:	f9043783          	ld	a5,-112(s0)
ffffffe000202924:	0057c783          	lbu	a5,5(a5)
ffffffe000202928:	00078663          	beqz	a5,ffffffe000202934 <print_dec_int+0x22c>
ffffffe00020292c:	02b00793          	li	a5,43
ffffffe000202930:	0080006f          	j	ffffffe000202938 <print_dec_int+0x230>
ffffffe000202934:	02000793          	li	a5,32
ffffffe000202938:	fa843703          	ld	a4,-88(s0)
ffffffe00020293c:	00078513          	mv	a0,a5
ffffffe000202940:	000700e7          	jalr	a4
        ++written;
ffffffe000202944:	fe442783          	lw	a5,-28(s0)
ffffffe000202948:	0017879b          	addiw	a5,a5,1
ffffffe00020294c:	fef42223          	sw	a5,-28(s0)
    }

    for (int i = decdigits; i < flags->prec - has_sign_char; i++) {
ffffffe000202950:	fe842783          	lw	a5,-24(s0)
ffffffe000202954:	fcf42e23          	sw	a5,-36(s0)
ffffffe000202958:	0280006f          	j	ffffffe000202980 <print_dec_int+0x278>
        putch('0');
ffffffe00020295c:	fa843783          	ld	a5,-88(s0)
ffffffe000202960:	03000513          	li	a0,48
ffffffe000202964:	000780e7          	jalr	a5
        ++written;
ffffffe000202968:	fe442783          	lw	a5,-28(s0)
ffffffe00020296c:	0017879b          	addiw	a5,a5,1
ffffffe000202970:	fef42223          	sw	a5,-28(s0)
    for (int i = decdigits; i < flags->prec - has_sign_char; i++) {
ffffffe000202974:	fdc42783          	lw	a5,-36(s0)
ffffffe000202978:	0017879b          	addiw	a5,a5,1
ffffffe00020297c:	fcf42e23          	sw	a5,-36(s0)
ffffffe000202980:	f9043783          	ld	a5,-112(s0)
ffffffe000202984:	00c7a703          	lw	a4,12(a5)
ffffffe000202988:	fd744783          	lbu	a5,-41(s0)
ffffffe00020298c:	0007879b          	sext.w	a5,a5
ffffffe000202990:	40f707bb          	subw	a5,a4,a5
ffffffe000202994:	0007871b          	sext.w	a4,a5
ffffffe000202998:	fdc42783          	lw	a5,-36(s0)
ffffffe00020299c:	0007879b          	sext.w	a5,a5
ffffffe0002029a0:	fae7cee3          	blt	a5,a4,ffffffe00020295c <print_dec_int+0x254>
    }

    for (int i = decdigits - 1; i >= 0; i--) {
ffffffe0002029a4:	fe842783          	lw	a5,-24(s0)
ffffffe0002029a8:	fff7879b          	addiw	a5,a5,-1
ffffffe0002029ac:	fcf42c23          	sw	a5,-40(s0)
ffffffe0002029b0:	03c0006f          	j	ffffffe0002029ec <print_dec_int+0x2e4>
        putch(buf[i]);
ffffffe0002029b4:	fd842783          	lw	a5,-40(s0)
ffffffe0002029b8:	ff078793          	addi	a5,a5,-16
ffffffe0002029bc:	008787b3          	add	a5,a5,s0
ffffffe0002029c0:	fc87c783          	lbu	a5,-56(a5)
ffffffe0002029c4:	0007871b          	sext.w	a4,a5
ffffffe0002029c8:	fa843783          	ld	a5,-88(s0)
ffffffe0002029cc:	00070513          	mv	a0,a4
ffffffe0002029d0:	000780e7          	jalr	a5
        ++written;
ffffffe0002029d4:	fe442783          	lw	a5,-28(s0)
ffffffe0002029d8:	0017879b          	addiw	a5,a5,1
ffffffe0002029dc:	fef42223          	sw	a5,-28(s0)
    for (int i = decdigits - 1; i >= 0; i--) {
ffffffe0002029e0:	fd842783          	lw	a5,-40(s0)
ffffffe0002029e4:	fff7879b          	addiw	a5,a5,-1
ffffffe0002029e8:	fcf42c23          	sw	a5,-40(s0)
ffffffe0002029ec:	fd842783          	lw	a5,-40(s0)
ffffffe0002029f0:	0007879b          	sext.w	a5,a5
ffffffe0002029f4:	fc07d0e3          	bgez	a5,ffffffe0002029b4 <print_dec_int+0x2ac>
    }

    return written;
ffffffe0002029f8:	fe442783          	lw	a5,-28(s0)
}
ffffffe0002029fc:	00078513          	mv	a0,a5
ffffffe000202a00:	06813083          	ld	ra,104(sp)
ffffffe000202a04:	06013403          	ld	s0,96(sp)
ffffffe000202a08:	07010113          	addi	sp,sp,112
ffffffe000202a0c:	00008067          	ret

ffffffe000202a10 <vprintfmt>:

int vprintfmt(int (*putch)(int), const char *fmt, va_list vl) {
ffffffe000202a10:	f4010113          	addi	sp,sp,-192
ffffffe000202a14:	0a113c23          	sd	ra,184(sp)
ffffffe000202a18:	0a813823          	sd	s0,176(sp)
ffffffe000202a1c:	0c010413          	addi	s0,sp,192
ffffffe000202a20:	f4a43c23          	sd	a0,-168(s0)
ffffffe000202a24:	f4b43823          	sd	a1,-176(s0)
ffffffe000202a28:	f4c43423          	sd	a2,-184(s0)
    static const char lowerxdigits[] = "0123456789abcdef";
    static const char upperxdigits[] = "0123456789ABCDEF";

    struct fmt_flags flags = {};
ffffffe000202a2c:	f8043023          	sd	zero,-128(s0)
ffffffe000202a30:	f8043423          	sd	zero,-120(s0)

    int written = 0;
ffffffe000202a34:	fe042623          	sw	zero,-20(s0)

    for (; *fmt; fmt++) {
ffffffe000202a38:	7a40006f          	j	ffffffe0002031dc <vprintfmt+0x7cc>
        if (flags.in_format) {
ffffffe000202a3c:	f8044783          	lbu	a5,-128(s0)
ffffffe000202a40:	72078e63          	beqz	a5,ffffffe00020317c <vprintfmt+0x76c>
            if (*fmt == '#') {
ffffffe000202a44:	f5043783          	ld	a5,-176(s0)
ffffffe000202a48:	0007c783          	lbu	a5,0(a5)
ffffffe000202a4c:	00078713          	mv	a4,a5
ffffffe000202a50:	02300793          	li	a5,35
ffffffe000202a54:	00f71863          	bne	a4,a5,ffffffe000202a64 <vprintfmt+0x54>
                flags.sharpflag = true;
ffffffe000202a58:	00100793          	li	a5,1
ffffffe000202a5c:	f8f40123          	sb	a5,-126(s0)
ffffffe000202a60:	7700006f          	j	ffffffe0002031d0 <vprintfmt+0x7c0>
            } else if (*fmt == '0') {
ffffffe000202a64:	f5043783          	ld	a5,-176(s0)
ffffffe000202a68:	0007c783          	lbu	a5,0(a5)
ffffffe000202a6c:	00078713          	mv	a4,a5
ffffffe000202a70:	03000793          	li	a5,48
ffffffe000202a74:	00f71863          	bne	a4,a5,ffffffe000202a84 <vprintfmt+0x74>
                flags.zeroflag = true;
ffffffe000202a78:	00100793          	li	a5,1
ffffffe000202a7c:	f8f401a3          	sb	a5,-125(s0)
ffffffe000202a80:	7500006f          	j	ffffffe0002031d0 <vprintfmt+0x7c0>
            } else if (*fmt == 'l' || *fmt == 'z' || *fmt == 't' || *fmt == 'j') {
ffffffe000202a84:	f5043783          	ld	a5,-176(s0)
ffffffe000202a88:	0007c783          	lbu	a5,0(a5)
ffffffe000202a8c:	00078713          	mv	a4,a5
ffffffe000202a90:	06c00793          	li	a5,108
ffffffe000202a94:	04f70063          	beq	a4,a5,ffffffe000202ad4 <vprintfmt+0xc4>
ffffffe000202a98:	f5043783          	ld	a5,-176(s0)
ffffffe000202a9c:	0007c783          	lbu	a5,0(a5)
ffffffe000202aa0:	00078713          	mv	a4,a5
ffffffe000202aa4:	07a00793          	li	a5,122
ffffffe000202aa8:	02f70663          	beq	a4,a5,ffffffe000202ad4 <vprintfmt+0xc4>
ffffffe000202aac:	f5043783          	ld	a5,-176(s0)
ffffffe000202ab0:	0007c783          	lbu	a5,0(a5)
ffffffe000202ab4:	00078713          	mv	a4,a5
ffffffe000202ab8:	07400793          	li	a5,116
ffffffe000202abc:	00f70c63          	beq	a4,a5,ffffffe000202ad4 <vprintfmt+0xc4>
ffffffe000202ac0:	f5043783          	ld	a5,-176(s0)
ffffffe000202ac4:	0007c783          	lbu	a5,0(a5)
ffffffe000202ac8:	00078713          	mv	a4,a5
ffffffe000202acc:	06a00793          	li	a5,106
ffffffe000202ad0:	00f71863          	bne	a4,a5,ffffffe000202ae0 <vprintfmt+0xd0>
                // l: long, z: size_t, t: ptrdiff_t, j: intmax_t
                flags.longflag = true;
ffffffe000202ad4:	00100793          	li	a5,1
ffffffe000202ad8:	f8f400a3          	sb	a5,-127(s0)
ffffffe000202adc:	6f40006f          	j	ffffffe0002031d0 <vprintfmt+0x7c0>
            } else if (*fmt == '+') {
ffffffe000202ae0:	f5043783          	ld	a5,-176(s0)
ffffffe000202ae4:	0007c783          	lbu	a5,0(a5)
ffffffe000202ae8:	00078713          	mv	a4,a5
ffffffe000202aec:	02b00793          	li	a5,43
ffffffe000202af0:	00f71863          	bne	a4,a5,ffffffe000202b00 <vprintfmt+0xf0>
                flags.sign = true;
ffffffe000202af4:	00100793          	li	a5,1
ffffffe000202af8:	f8f402a3          	sb	a5,-123(s0)
ffffffe000202afc:	6d40006f          	j	ffffffe0002031d0 <vprintfmt+0x7c0>
            } else if (*fmt == ' ') {
ffffffe000202b00:	f5043783          	ld	a5,-176(s0)
ffffffe000202b04:	0007c783          	lbu	a5,0(a5)
ffffffe000202b08:	00078713          	mv	a4,a5
ffffffe000202b0c:	02000793          	li	a5,32
ffffffe000202b10:	00f71863          	bne	a4,a5,ffffffe000202b20 <vprintfmt+0x110>
                flags.spaceflag = true;
ffffffe000202b14:	00100793          	li	a5,1
ffffffe000202b18:	f8f40223          	sb	a5,-124(s0)
ffffffe000202b1c:	6b40006f          	j	ffffffe0002031d0 <vprintfmt+0x7c0>
            } else if (*fmt == '*') {
ffffffe000202b20:	f5043783          	ld	a5,-176(s0)
ffffffe000202b24:	0007c783          	lbu	a5,0(a5)
ffffffe000202b28:	00078713          	mv	a4,a5
ffffffe000202b2c:	02a00793          	li	a5,42
ffffffe000202b30:	00f71e63          	bne	a4,a5,ffffffe000202b4c <vprintfmt+0x13c>
                flags.width = va_arg(vl, int);
ffffffe000202b34:	f4843783          	ld	a5,-184(s0)
ffffffe000202b38:	00878713          	addi	a4,a5,8
ffffffe000202b3c:	f4e43423          	sd	a4,-184(s0)
ffffffe000202b40:	0007a783          	lw	a5,0(a5)
ffffffe000202b44:	f8f42423          	sw	a5,-120(s0)
ffffffe000202b48:	6880006f          	j	ffffffe0002031d0 <vprintfmt+0x7c0>
            } else if (*fmt >= '1' && *fmt <= '9') {
ffffffe000202b4c:	f5043783          	ld	a5,-176(s0)
ffffffe000202b50:	0007c783          	lbu	a5,0(a5)
ffffffe000202b54:	00078713          	mv	a4,a5
ffffffe000202b58:	03000793          	li	a5,48
ffffffe000202b5c:	04e7f663          	bgeu	a5,a4,ffffffe000202ba8 <vprintfmt+0x198>
ffffffe000202b60:	f5043783          	ld	a5,-176(s0)
ffffffe000202b64:	0007c783          	lbu	a5,0(a5)
ffffffe000202b68:	00078713          	mv	a4,a5
ffffffe000202b6c:	03900793          	li	a5,57
ffffffe000202b70:	02e7ec63          	bltu	a5,a4,ffffffe000202ba8 <vprintfmt+0x198>
                flags.width = strtol(fmt, (char **)&fmt, 10);
ffffffe000202b74:	f5043783          	ld	a5,-176(s0)
ffffffe000202b78:	f5040713          	addi	a4,s0,-176
ffffffe000202b7c:	00a00613          	li	a2,10
ffffffe000202b80:	00070593          	mv	a1,a4
ffffffe000202b84:	00078513          	mv	a0,a5
ffffffe000202b88:	88dff0ef          	jal	ffffffe000202414 <strtol>
ffffffe000202b8c:	00050793          	mv	a5,a0
ffffffe000202b90:	0007879b          	sext.w	a5,a5
ffffffe000202b94:	f8f42423          	sw	a5,-120(s0)
                fmt--;
ffffffe000202b98:	f5043783          	ld	a5,-176(s0)
ffffffe000202b9c:	fff78793          	addi	a5,a5,-1
ffffffe000202ba0:	f4f43823          	sd	a5,-176(s0)
ffffffe000202ba4:	62c0006f          	j	ffffffe0002031d0 <vprintfmt+0x7c0>
            } else if (*fmt == '.') {
ffffffe000202ba8:	f5043783          	ld	a5,-176(s0)
ffffffe000202bac:	0007c783          	lbu	a5,0(a5)
ffffffe000202bb0:	00078713          	mv	a4,a5
ffffffe000202bb4:	02e00793          	li	a5,46
ffffffe000202bb8:	06f71863          	bne	a4,a5,ffffffe000202c28 <vprintfmt+0x218>
                fmt++;
ffffffe000202bbc:	f5043783          	ld	a5,-176(s0)
ffffffe000202bc0:	00178793          	addi	a5,a5,1
ffffffe000202bc4:	f4f43823          	sd	a5,-176(s0)
                if (*fmt == '*') {
ffffffe000202bc8:	f5043783          	ld	a5,-176(s0)
ffffffe000202bcc:	0007c783          	lbu	a5,0(a5)
ffffffe000202bd0:	00078713          	mv	a4,a5
ffffffe000202bd4:	02a00793          	li	a5,42
ffffffe000202bd8:	00f71e63          	bne	a4,a5,ffffffe000202bf4 <vprintfmt+0x1e4>
                    flags.prec = va_arg(vl, int);
ffffffe000202bdc:	f4843783          	ld	a5,-184(s0)
ffffffe000202be0:	00878713          	addi	a4,a5,8
ffffffe000202be4:	f4e43423          	sd	a4,-184(s0)
ffffffe000202be8:	0007a783          	lw	a5,0(a5)
ffffffe000202bec:	f8f42623          	sw	a5,-116(s0)
ffffffe000202bf0:	5e00006f          	j	ffffffe0002031d0 <vprintfmt+0x7c0>
                } else {
                    flags.prec = strtol(fmt, (char **)&fmt, 10);
ffffffe000202bf4:	f5043783          	ld	a5,-176(s0)
ffffffe000202bf8:	f5040713          	addi	a4,s0,-176
ffffffe000202bfc:	00a00613          	li	a2,10
ffffffe000202c00:	00070593          	mv	a1,a4
ffffffe000202c04:	00078513          	mv	a0,a5
ffffffe000202c08:	80dff0ef          	jal	ffffffe000202414 <strtol>
ffffffe000202c0c:	00050793          	mv	a5,a0
ffffffe000202c10:	0007879b          	sext.w	a5,a5
ffffffe000202c14:	f8f42623          	sw	a5,-116(s0)
                    fmt--;
ffffffe000202c18:	f5043783          	ld	a5,-176(s0)
ffffffe000202c1c:	fff78793          	addi	a5,a5,-1
ffffffe000202c20:	f4f43823          	sd	a5,-176(s0)
ffffffe000202c24:	5ac0006f          	j	ffffffe0002031d0 <vprintfmt+0x7c0>
                }
            } else if (*fmt == 'x' || *fmt == 'X' || *fmt == 'p') {
ffffffe000202c28:	f5043783          	ld	a5,-176(s0)
ffffffe000202c2c:	0007c783          	lbu	a5,0(a5)
ffffffe000202c30:	00078713          	mv	a4,a5
ffffffe000202c34:	07800793          	li	a5,120
ffffffe000202c38:	02f70663          	beq	a4,a5,ffffffe000202c64 <vprintfmt+0x254>
ffffffe000202c3c:	f5043783          	ld	a5,-176(s0)
ffffffe000202c40:	0007c783          	lbu	a5,0(a5)
ffffffe000202c44:	00078713          	mv	a4,a5
ffffffe000202c48:	05800793          	li	a5,88
ffffffe000202c4c:	00f70c63          	beq	a4,a5,ffffffe000202c64 <vprintfmt+0x254>
ffffffe000202c50:	f5043783          	ld	a5,-176(s0)
ffffffe000202c54:	0007c783          	lbu	a5,0(a5)
ffffffe000202c58:	00078713          	mv	a4,a5
ffffffe000202c5c:	07000793          	li	a5,112
ffffffe000202c60:	30f71263          	bne	a4,a5,ffffffe000202f64 <vprintfmt+0x554>
                bool is_long = *fmt == 'p' || flags.longflag;
ffffffe000202c64:	f5043783          	ld	a5,-176(s0)
ffffffe000202c68:	0007c783          	lbu	a5,0(a5)
ffffffe000202c6c:	00078713          	mv	a4,a5
ffffffe000202c70:	07000793          	li	a5,112
ffffffe000202c74:	00f70663          	beq	a4,a5,ffffffe000202c80 <vprintfmt+0x270>
ffffffe000202c78:	f8144783          	lbu	a5,-127(s0)
ffffffe000202c7c:	00078663          	beqz	a5,ffffffe000202c88 <vprintfmt+0x278>
ffffffe000202c80:	00100793          	li	a5,1
ffffffe000202c84:	0080006f          	j	ffffffe000202c8c <vprintfmt+0x27c>
ffffffe000202c88:	00000793          	li	a5,0
ffffffe000202c8c:	faf403a3          	sb	a5,-89(s0)
ffffffe000202c90:	fa744783          	lbu	a5,-89(s0)
ffffffe000202c94:	0017f793          	andi	a5,a5,1
ffffffe000202c98:	faf403a3          	sb	a5,-89(s0)

                unsigned long num = is_long ? va_arg(vl, unsigned long) : va_arg(vl, unsigned int);
ffffffe000202c9c:	fa744783          	lbu	a5,-89(s0)
ffffffe000202ca0:	0ff7f793          	zext.b	a5,a5
ffffffe000202ca4:	00078c63          	beqz	a5,ffffffe000202cbc <vprintfmt+0x2ac>
ffffffe000202ca8:	f4843783          	ld	a5,-184(s0)
ffffffe000202cac:	00878713          	addi	a4,a5,8
ffffffe000202cb0:	f4e43423          	sd	a4,-184(s0)
ffffffe000202cb4:	0007b783          	ld	a5,0(a5)
ffffffe000202cb8:	01c0006f          	j	ffffffe000202cd4 <vprintfmt+0x2c4>
ffffffe000202cbc:	f4843783          	ld	a5,-184(s0)
ffffffe000202cc0:	00878713          	addi	a4,a5,8
ffffffe000202cc4:	f4e43423          	sd	a4,-184(s0)
ffffffe000202cc8:	0007a783          	lw	a5,0(a5)
ffffffe000202ccc:	02079793          	slli	a5,a5,0x20
ffffffe000202cd0:	0207d793          	srli	a5,a5,0x20
ffffffe000202cd4:	fef43023          	sd	a5,-32(s0)

                if (flags.prec == 0 && num == 0 && *fmt != 'p') {
ffffffe000202cd8:	f8c42783          	lw	a5,-116(s0)
ffffffe000202cdc:	02079463          	bnez	a5,ffffffe000202d04 <vprintfmt+0x2f4>
ffffffe000202ce0:	fe043783          	ld	a5,-32(s0)
ffffffe000202ce4:	02079063          	bnez	a5,ffffffe000202d04 <vprintfmt+0x2f4>
ffffffe000202ce8:	f5043783          	ld	a5,-176(s0)
ffffffe000202cec:	0007c783          	lbu	a5,0(a5)
ffffffe000202cf0:	00078713          	mv	a4,a5
ffffffe000202cf4:	07000793          	li	a5,112
ffffffe000202cf8:	00f70663          	beq	a4,a5,ffffffe000202d04 <vprintfmt+0x2f4>
                    flags.in_format = false;
ffffffe000202cfc:	f8040023          	sb	zero,-128(s0)
ffffffe000202d00:	4d00006f          	j	ffffffe0002031d0 <vprintfmt+0x7c0>
                    continue;
                }

                // 0x prefix for pointers, or, if # flag is set and non-zero
                bool prefix = *fmt == 'p' || (flags.sharpflag && num != 0);
ffffffe000202d04:	f5043783          	ld	a5,-176(s0)
ffffffe000202d08:	0007c783          	lbu	a5,0(a5)
ffffffe000202d0c:	00078713          	mv	a4,a5
ffffffe000202d10:	07000793          	li	a5,112
ffffffe000202d14:	00f70a63          	beq	a4,a5,ffffffe000202d28 <vprintfmt+0x318>
ffffffe000202d18:	f8244783          	lbu	a5,-126(s0)
ffffffe000202d1c:	00078a63          	beqz	a5,ffffffe000202d30 <vprintfmt+0x320>
ffffffe000202d20:	fe043783          	ld	a5,-32(s0)
ffffffe000202d24:	00078663          	beqz	a5,ffffffe000202d30 <vprintfmt+0x320>
ffffffe000202d28:	00100793          	li	a5,1
ffffffe000202d2c:	0080006f          	j	ffffffe000202d34 <vprintfmt+0x324>
ffffffe000202d30:	00000793          	li	a5,0
ffffffe000202d34:	faf40323          	sb	a5,-90(s0)
ffffffe000202d38:	fa644783          	lbu	a5,-90(s0)
ffffffe000202d3c:	0017f793          	andi	a5,a5,1
ffffffe000202d40:	faf40323          	sb	a5,-90(s0)

                int hexdigits = 0;
ffffffe000202d44:	fc042e23          	sw	zero,-36(s0)
                const char *xdigits = *fmt == 'X' ? upperxdigits : lowerxdigits;
ffffffe000202d48:	f5043783          	ld	a5,-176(s0)
ffffffe000202d4c:	0007c783          	lbu	a5,0(a5)
ffffffe000202d50:	00078713          	mv	a4,a5
ffffffe000202d54:	05800793          	li	a5,88
ffffffe000202d58:	00f71863          	bne	a4,a5,ffffffe000202d68 <vprintfmt+0x358>
ffffffe000202d5c:	00001797          	auipc	a5,0x1
ffffffe000202d60:	66478793          	addi	a5,a5,1636 # ffffffe0002043c0 <upperxdigits.1>
ffffffe000202d64:	00c0006f          	j	ffffffe000202d70 <vprintfmt+0x360>
ffffffe000202d68:	00001797          	auipc	a5,0x1
ffffffe000202d6c:	67078793          	addi	a5,a5,1648 # ffffffe0002043d8 <lowerxdigits.0>
ffffffe000202d70:	f8f43c23          	sd	a5,-104(s0)
                char buf[2 * sizeof(unsigned long)];

                do {
                    buf[hexdigits++] = xdigits[num & 0xf];
ffffffe000202d74:	fe043783          	ld	a5,-32(s0)
ffffffe000202d78:	00f7f793          	andi	a5,a5,15
ffffffe000202d7c:	f9843703          	ld	a4,-104(s0)
ffffffe000202d80:	00f70733          	add	a4,a4,a5
ffffffe000202d84:	fdc42783          	lw	a5,-36(s0)
ffffffe000202d88:	0017869b          	addiw	a3,a5,1
ffffffe000202d8c:	fcd42e23          	sw	a3,-36(s0)
ffffffe000202d90:	00074703          	lbu	a4,0(a4)
ffffffe000202d94:	ff078793          	addi	a5,a5,-16
ffffffe000202d98:	008787b3          	add	a5,a5,s0
ffffffe000202d9c:	f8e78023          	sb	a4,-128(a5)
                    num >>= 4;
ffffffe000202da0:	fe043783          	ld	a5,-32(s0)
ffffffe000202da4:	0047d793          	srli	a5,a5,0x4
ffffffe000202da8:	fef43023          	sd	a5,-32(s0)
                } while (num);
ffffffe000202dac:	fe043783          	ld	a5,-32(s0)
ffffffe000202db0:	fc0792e3          	bnez	a5,ffffffe000202d74 <vprintfmt+0x364>

                if (flags.prec == -1 && flags.zeroflag) {
ffffffe000202db4:	f8c42783          	lw	a5,-116(s0)
ffffffe000202db8:	00078713          	mv	a4,a5
ffffffe000202dbc:	fff00793          	li	a5,-1
ffffffe000202dc0:	02f71663          	bne	a4,a5,ffffffe000202dec <vprintfmt+0x3dc>
ffffffe000202dc4:	f8344783          	lbu	a5,-125(s0)
ffffffe000202dc8:	02078263          	beqz	a5,ffffffe000202dec <vprintfmt+0x3dc>
                    flags.prec = flags.width - 2 * prefix;
ffffffe000202dcc:	f8842703          	lw	a4,-120(s0)
ffffffe000202dd0:	fa644783          	lbu	a5,-90(s0)
ffffffe000202dd4:	0007879b          	sext.w	a5,a5
ffffffe000202dd8:	0017979b          	slliw	a5,a5,0x1
ffffffe000202ddc:	0007879b          	sext.w	a5,a5
ffffffe000202de0:	40f707bb          	subw	a5,a4,a5
ffffffe000202de4:	0007879b          	sext.w	a5,a5
ffffffe000202de8:	f8f42623          	sw	a5,-116(s0)
                }

                for (int i = flags.width - 2 * prefix - __MAX(hexdigits, flags.prec); i > 0; i--) {
ffffffe000202dec:	f8842703          	lw	a4,-120(s0)
ffffffe000202df0:	fa644783          	lbu	a5,-90(s0)
ffffffe000202df4:	0007879b          	sext.w	a5,a5
ffffffe000202df8:	0017979b          	slliw	a5,a5,0x1
ffffffe000202dfc:	0007879b          	sext.w	a5,a5
ffffffe000202e00:	40f707bb          	subw	a5,a4,a5
ffffffe000202e04:	0007871b          	sext.w	a4,a5
ffffffe000202e08:	fdc42783          	lw	a5,-36(s0)
ffffffe000202e0c:	f8f42a23          	sw	a5,-108(s0)
ffffffe000202e10:	f8c42783          	lw	a5,-116(s0)
ffffffe000202e14:	f8f42823          	sw	a5,-112(s0)
ffffffe000202e18:	f9442783          	lw	a5,-108(s0)
ffffffe000202e1c:	00078593          	mv	a1,a5
ffffffe000202e20:	f9042783          	lw	a5,-112(s0)
ffffffe000202e24:	00078613          	mv	a2,a5
ffffffe000202e28:	0006069b          	sext.w	a3,a2
ffffffe000202e2c:	0005879b          	sext.w	a5,a1
ffffffe000202e30:	00f6d463          	bge	a3,a5,ffffffe000202e38 <vprintfmt+0x428>
ffffffe000202e34:	00058613          	mv	a2,a1
ffffffe000202e38:	0006079b          	sext.w	a5,a2
ffffffe000202e3c:	40f707bb          	subw	a5,a4,a5
ffffffe000202e40:	fcf42c23          	sw	a5,-40(s0)
ffffffe000202e44:	0280006f          	j	ffffffe000202e6c <vprintfmt+0x45c>
                    putch(' ');
ffffffe000202e48:	f5843783          	ld	a5,-168(s0)
ffffffe000202e4c:	02000513          	li	a0,32
ffffffe000202e50:	000780e7          	jalr	a5
                    ++written;
ffffffe000202e54:	fec42783          	lw	a5,-20(s0)
ffffffe000202e58:	0017879b          	addiw	a5,a5,1
ffffffe000202e5c:	fef42623          	sw	a5,-20(s0)
                for (int i = flags.width - 2 * prefix - __MAX(hexdigits, flags.prec); i > 0; i--) {
ffffffe000202e60:	fd842783          	lw	a5,-40(s0)
ffffffe000202e64:	fff7879b          	addiw	a5,a5,-1
ffffffe000202e68:	fcf42c23          	sw	a5,-40(s0)
ffffffe000202e6c:	fd842783          	lw	a5,-40(s0)
ffffffe000202e70:	0007879b          	sext.w	a5,a5
ffffffe000202e74:	fcf04ae3          	bgtz	a5,ffffffe000202e48 <vprintfmt+0x438>
                }

                if (prefix) {
ffffffe000202e78:	fa644783          	lbu	a5,-90(s0)
ffffffe000202e7c:	0ff7f793          	zext.b	a5,a5
ffffffe000202e80:	04078463          	beqz	a5,ffffffe000202ec8 <vprintfmt+0x4b8>
                    putch('0');
ffffffe000202e84:	f5843783          	ld	a5,-168(s0)
ffffffe000202e88:	03000513          	li	a0,48
ffffffe000202e8c:	000780e7          	jalr	a5
                    putch(*fmt == 'X' ? 'X' : 'x');
ffffffe000202e90:	f5043783          	ld	a5,-176(s0)
ffffffe000202e94:	0007c783          	lbu	a5,0(a5)
ffffffe000202e98:	00078713          	mv	a4,a5
ffffffe000202e9c:	05800793          	li	a5,88
ffffffe000202ea0:	00f71663          	bne	a4,a5,ffffffe000202eac <vprintfmt+0x49c>
ffffffe000202ea4:	05800793          	li	a5,88
ffffffe000202ea8:	0080006f          	j	ffffffe000202eb0 <vprintfmt+0x4a0>
ffffffe000202eac:	07800793          	li	a5,120
ffffffe000202eb0:	f5843703          	ld	a4,-168(s0)
ffffffe000202eb4:	00078513          	mv	a0,a5
ffffffe000202eb8:	000700e7          	jalr	a4
                    written += 2;
ffffffe000202ebc:	fec42783          	lw	a5,-20(s0)
ffffffe000202ec0:	0027879b          	addiw	a5,a5,2
ffffffe000202ec4:	fef42623          	sw	a5,-20(s0)
                }

                for (int i = hexdigits; i < flags.prec; i++) {
ffffffe000202ec8:	fdc42783          	lw	a5,-36(s0)
ffffffe000202ecc:	fcf42a23          	sw	a5,-44(s0)
ffffffe000202ed0:	0280006f          	j	ffffffe000202ef8 <vprintfmt+0x4e8>
                    putch('0');
ffffffe000202ed4:	f5843783          	ld	a5,-168(s0)
ffffffe000202ed8:	03000513          	li	a0,48
ffffffe000202edc:	000780e7          	jalr	a5
                    ++written;
ffffffe000202ee0:	fec42783          	lw	a5,-20(s0)
ffffffe000202ee4:	0017879b          	addiw	a5,a5,1
ffffffe000202ee8:	fef42623          	sw	a5,-20(s0)
                for (int i = hexdigits; i < flags.prec; i++) {
ffffffe000202eec:	fd442783          	lw	a5,-44(s0)
ffffffe000202ef0:	0017879b          	addiw	a5,a5,1
ffffffe000202ef4:	fcf42a23          	sw	a5,-44(s0)
ffffffe000202ef8:	f8c42703          	lw	a4,-116(s0)
ffffffe000202efc:	fd442783          	lw	a5,-44(s0)
ffffffe000202f00:	0007879b          	sext.w	a5,a5
ffffffe000202f04:	fce7c8e3          	blt	a5,a4,ffffffe000202ed4 <vprintfmt+0x4c4>
                }

                for (int i = hexdigits - 1; i >= 0; i--) {
ffffffe000202f08:	fdc42783          	lw	a5,-36(s0)
ffffffe000202f0c:	fff7879b          	addiw	a5,a5,-1
ffffffe000202f10:	fcf42823          	sw	a5,-48(s0)
ffffffe000202f14:	03c0006f          	j	ffffffe000202f50 <vprintfmt+0x540>
                    putch(buf[i]);
ffffffe000202f18:	fd042783          	lw	a5,-48(s0)
ffffffe000202f1c:	ff078793          	addi	a5,a5,-16
ffffffe000202f20:	008787b3          	add	a5,a5,s0
ffffffe000202f24:	f807c783          	lbu	a5,-128(a5)
ffffffe000202f28:	0007871b          	sext.w	a4,a5
ffffffe000202f2c:	f5843783          	ld	a5,-168(s0)
ffffffe000202f30:	00070513          	mv	a0,a4
ffffffe000202f34:	000780e7          	jalr	a5
                    ++written;
ffffffe000202f38:	fec42783          	lw	a5,-20(s0)
ffffffe000202f3c:	0017879b          	addiw	a5,a5,1
ffffffe000202f40:	fef42623          	sw	a5,-20(s0)
                for (int i = hexdigits - 1; i >= 0; i--) {
ffffffe000202f44:	fd042783          	lw	a5,-48(s0)
ffffffe000202f48:	fff7879b          	addiw	a5,a5,-1
ffffffe000202f4c:	fcf42823          	sw	a5,-48(s0)
ffffffe000202f50:	fd042783          	lw	a5,-48(s0)
ffffffe000202f54:	0007879b          	sext.w	a5,a5
ffffffe000202f58:	fc07d0e3          	bgez	a5,ffffffe000202f18 <vprintfmt+0x508>
                }

                flags.in_format = false;
ffffffe000202f5c:	f8040023          	sb	zero,-128(s0)
            } else if (*fmt == 'x' || *fmt == 'X' || *fmt == 'p') {
ffffffe000202f60:	2700006f          	j	ffffffe0002031d0 <vprintfmt+0x7c0>
            } else if (*fmt == 'd' || *fmt == 'i' || *fmt == 'u') {
ffffffe000202f64:	f5043783          	ld	a5,-176(s0)
ffffffe000202f68:	0007c783          	lbu	a5,0(a5)
ffffffe000202f6c:	00078713          	mv	a4,a5
ffffffe000202f70:	06400793          	li	a5,100
ffffffe000202f74:	02f70663          	beq	a4,a5,ffffffe000202fa0 <vprintfmt+0x590>
ffffffe000202f78:	f5043783          	ld	a5,-176(s0)
ffffffe000202f7c:	0007c783          	lbu	a5,0(a5)
ffffffe000202f80:	00078713          	mv	a4,a5
ffffffe000202f84:	06900793          	li	a5,105
ffffffe000202f88:	00f70c63          	beq	a4,a5,ffffffe000202fa0 <vprintfmt+0x590>
ffffffe000202f8c:	f5043783          	ld	a5,-176(s0)
ffffffe000202f90:	0007c783          	lbu	a5,0(a5)
ffffffe000202f94:	00078713          	mv	a4,a5
ffffffe000202f98:	07500793          	li	a5,117
ffffffe000202f9c:	08f71063          	bne	a4,a5,ffffffe00020301c <vprintfmt+0x60c>
                long num = flags.longflag ? va_arg(vl, long) : va_arg(vl, int);
ffffffe000202fa0:	f8144783          	lbu	a5,-127(s0)
ffffffe000202fa4:	00078c63          	beqz	a5,ffffffe000202fbc <vprintfmt+0x5ac>
ffffffe000202fa8:	f4843783          	ld	a5,-184(s0)
ffffffe000202fac:	00878713          	addi	a4,a5,8
ffffffe000202fb0:	f4e43423          	sd	a4,-184(s0)
ffffffe000202fb4:	0007b783          	ld	a5,0(a5)
ffffffe000202fb8:	0140006f          	j	ffffffe000202fcc <vprintfmt+0x5bc>
ffffffe000202fbc:	f4843783          	ld	a5,-184(s0)
ffffffe000202fc0:	00878713          	addi	a4,a5,8
ffffffe000202fc4:	f4e43423          	sd	a4,-184(s0)
ffffffe000202fc8:	0007a783          	lw	a5,0(a5)
ffffffe000202fcc:	faf43423          	sd	a5,-88(s0)

                written += print_dec_int(putch, num, *fmt != 'u', &flags);
ffffffe000202fd0:	fa843583          	ld	a1,-88(s0)
ffffffe000202fd4:	f5043783          	ld	a5,-176(s0)
ffffffe000202fd8:	0007c783          	lbu	a5,0(a5)
ffffffe000202fdc:	0007871b          	sext.w	a4,a5
ffffffe000202fe0:	07500793          	li	a5,117
ffffffe000202fe4:	40f707b3          	sub	a5,a4,a5
ffffffe000202fe8:	00f037b3          	snez	a5,a5
ffffffe000202fec:	0ff7f793          	zext.b	a5,a5
ffffffe000202ff0:	f8040713          	addi	a4,s0,-128
ffffffe000202ff4:	00070693          	mv	a3,a4
ffffffe000202ff8:	00078613          	mv	a2,a5
ffffffe000202ffc:	f5843503          	ld	a0,-168(s0)
ffffffe000203000:	f08ff0ef          	jal	ffffffe000202708 <print_dec_int>
ffffffe000203004:	00050793          	mv	a5,a0
ffffffe000203008:	fec42703          	lw	a4,-20(s0)
ffffffe00020300c:	00f707bb          	addw	a5,a4,a5
ffffffe000203010:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000203014:	f8040023          	sb	zero,-128(s0)
            } else if (*fmt == 'd' || *fmt == 'i' || *fmt == 'u') {
ffffffe000203018:	1b80006f          	j	ffffffe0002031d0 <vprintfmt+0x7c0>
            } else if (*fmt == 'n') {
ffffffe00020301c:	f5043783          	ld	a5,-176(s0)
ffffffe000203020:	0007c783          	lbu	a5,0(a5)
ffffffe000203024:	00078713          	mv	a4,a5
ffffffe000203028:	06e00793          	li	a5,110
ffffffe00020302c:	04f71c63          	bne	a4,a5,ffffffe000203084 <vprintfmt+0x674>
                if (flags.longflag) {
ffffffe000203030:	f8144783          	lbu	a5,-127(s0)
ffffffe000203034:	02078463          	beqz	a5,ffffffe00020305c <vprintfmt+0x64c>
                    long *n = va_arg(vl, long *);
ffffffe000203038:	f4843783          	ld	a5,-184(s0)
ffffffe00020303c:	00878713          	addi	a4,a5,8
ffffffe000203040:	f4e43423          	sd	a4,-184(s0)
ffffffe000203044:	0007b783          	ld	a5,0(a5)
ffffffe000203048:	faf43823          	sd	a5,-80(s0)
                    *n = written;
ffffffe00020304c:	fec42703          	lw	a4,-20(s0)
ffffffe000203050:	fb043783          	ld	a5,-80(s0)
ffffffe000203054:	00e7b023          	sd	a4,0(a5)
ffffffe000203058:	0240006f          	j	ffffffe00020307c <vprintfmt+0x66c>
                } else {
                    int *n = va_arg(vl, int *);
ffffffe00020305c:	f4843783          	ld	a5,-184(s0)
ffffffe000203060:	00878713          	addi	a4,a5,8
ffffffe000203064:	f4e43423          	sd	a4,-184(s0)
ffffffe000203068:	0007b783          	ld	a5,0(a5)
ffffffe00020306c:	faf43c23          	sd	a5,-72(s0)
                    *n = written;
ffffffe000203070:	fb843783          	ld	a5,-72(s0)
ffffffe000203074:	fec42703          	lw	a4,-20(s0)
ffffffe000203078:	00e7a023          	sw	a4,0(a5)
                }
                flags.in_format = false;
ffffffe00020307c:	f8040023          	sb	zero,-128(s0)
ffffffe000203080:	1500006f          	j	ffffffe0002031d0 <vprintfmt+0x7c0>
            } else if (*fmt == 's') {
ffffffe000203084:	f5043783          	ld	a5,-176(s0)
ffffffe000203088:	0007c783          	lbu	a5,0(a5)
ffffffe00020308c:	00078713          	mv	a4,a5
ffffffe000203090:	07300793          	li	a5,115
ffffffe000203094:	02f71e63          	bne	a4,a5,ffffffe0002030d0 <vprintfmt+0x6c0>
                const char *s = va_arg(vl, const char *);
ffffffe000203098:	f4843783          	ld	a5,-184(s0)
ffffffe00020309c:	00878713          	addi	a4,a5,8
ffffffe0002030a0:	f4e43423          	sd	a4,-184(s0)
ffffffe0002030a4:	0007b783          	ld	a5,0(a5)
ffffffe0002030a8:	fcf43023          	sd	a5,-64(s0)
                written += puts_wo_nl(putch, s);
ffffffe0002030ac:	fc043583          	ld	a1,-64(s0)
ffffffe0002030b0:	f5843503          	ld	a0,-168(s0)
ffffffe0002030b4:	dccff0ef          	jal	ffffffe000202680 <puts_wo_nl>
ffffffe0002030b8:	00050793          	mv	a5,a0
ffffffe0002030bc:	fec42703          	lw	a4,-20(s0)
ffffffe0002030c0:	00f707bb          	addw	a5,a4,a5
ffffffe0002030c4:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe0002030c8:	f8040023          	sb	zero,-128(s0)
ffffffe0002030cc:	1040006f          	j	ffffffe0002031d0 <vprintfmt+0x7c0>
            } else if (*fmt == 'c') {
ffffffe0002030d0:	f5043783          	ld	a5,-176(s0)
ffffffe0002030d4:	0007c783          	lbu	a5,0(a5)
ffffffe0002030d8:	00078713          	mv	a4,a5
ffffffe0002030dc:	06300793          	li	a5,99
ffffffe0002030e0:	02f71e63          	bne	a4,a5,ffffffe00020311c <vprintfmt+0x70c>
                int ch = va_arg(vl, int);
ffffffe0002030e4:	f4843783          	ld	a5,-184(s0)
ffffffe0002030e8:	00878713          	addi	a4,a5,8
ffffffe0002030ec:	f4e43423          	sd	a4,-184(s0)
ffffffe0002030f0:	0007a783          	lw	a5,0(a5)
ffffffe0002030f4:	fcf42623          	sw	a5,-52(s0)
                putch(ch);
ffffffe0002030f8:	fcc42703          	lw	a4,-52(s0)
ffffffe0002030fc:	f5843783          	ld	a5,-168(s0)
ffffffe000203100:	00070513          	mv	a0,a4
ffffffe000203104:	000780e7          	jalr	a5
                ++written;
ffffffe000203108:	fec42783          	lw	a5,-20(s0)
ffffffe00020310c:	0017879b          	addiw	a5,a5,1
ffffffe000203110:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000203114:	f8040023          	sb	zero,-128(s0)
ffffffe000203118:	0b80006f          	j	ffffffe0002031d0 <vprintfmt+0x7c0>
            } else if (*fmt == '%') {
ffffffe00020311c:	f5043783          	ld	a5,-176(s0)
ffffffe000203120:	0007c783          	lbu	a5,0(a5)
ffffffe000203124:	00078713          	mv	a4,a5
ffffffe000203128:	02500793          	li	a5,37
ffffffe00020312c:	02f71263          	bne	a4,a5,ffffffe000203150 <vprintfmt+0x740>
                putch('%');
ffffffe000203130:	f5843783          	ld	a5,-168(s0)
ffffffe000203134:	02500513          	li	a0,37
ffffffe000203138:	000780e7          	jalr	a5
                ++written;
ffffffe00020313c:	fec42783          	lw	a5,-20(s0)
ffffffe000203140:	0017879b          	addiw	a5,a5,1
ffffffe000203144:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000203148:	f8040023          	sb	zero,-128(s0)
ffffffe00020314c:	0840006f          	j	ffffffe0002031d0 <vprintfmt+0x7c0>
            } else {
                putch(*fmt);
ffffffe000203150:	f5043783          	ld	a5,-176(s0)
ffffffe000203154:	0007c783          	lbu	a5,0(a5)
ffffffe000203158:	0007871b          	sext.w	a4,a5
ffffffe00020315c:	f5843783          	ld	a5,-168(s0)
ffffffe000203160:	00070513          	mv	a0,a4
ffffffe000203164:	000780e7          	jalr	a5
                ++written;
ffffffe000203168:	fec42783          	lw	a5,-20(s0)
ffffffe00020316c:	0017879b          	addiw	a5,a5,1
ffffffe000203170:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000203174:	f8040023          	sb	zero,-128(s0)
ffffffe000203178:	0580006f          	j	ffffffe0002031d0 <vprintfmt+0x7c0>
            }
        } else if (*fmt == '%') {
ffffffe00020317c:	f5043783          	ld	a5,-176(s0)
ffffffe000203180:	0007c783          	lbu	a5,0(a5)
ffffffe000203184:	00078713          	mv	a4,a5
ffffffe000203188:	02500793          	li	a5,37
ffffffe00020318c:	02f71063          	bne	a4,a5,ffffffe0002031ac <vprintfmt+0x79c>
            flags = (struct fmt_flags) {.in_format = true, .prec = -1};
ffffffe000203190:	f8043023          	sd	zero,-128(s0)
ffffffe000203194:	f8043423          	sd	zero,-120(s0)
ffffffe000203198:	00100793          	li	a5,1
ffffffe00020319c:	f8f40023          	sb	a5,-128(s0)
ffffffe0002031a0:	fff00793          	li	a5,-1
ffffffe0002031a4:	f8f42623          	sw	a5,-116(s0)
ffffffe0002031a8:	0280006f          	j	ffffffe0002031d0 <vprintfmt+0x7c0>
        } else {
            putch(*fmt);
ffffffe0002031ac:	f5043783          	ld	a5,-176(s0)
ffffffe0002031b0:	0007c783          	lbu	a5,0(a5)
ffffffe0002031b4:	0007871b          	sext.w	a4,a5
ffffffe0002031b8:	f5843783          	ld	a5,-168(s0)
ffffffe0002031bc:	00070513          	mv	a0,a4
ffffffe0002031c0:	000780e7          	jalr	a5
            ++written;
ffffffe0002031c4:	fec42783          	lw	a5,-20(s0)
ffffffe0002031c8:	0017879b          	addiw	a5,a5,1
ffffffe0002031cc:	fef42623          	sw	a5,-20(s0)
    for (; *fmt; fmt++) {
ffffffe0002031d0:	f5043783          	ld	a5,-176(s0)
ffffffe0002031d4:	00178793          	addi	a5,a5,1
ffffffe0002031d8:	f4f43823          	sd	a5,-176(s0)
ffffffe0002031dc:	f5043783          	ld	a5,-176(s0)
ffffffe0002031e0:	0007c783          	lbu	a5,0(a5)
ffffffe0002031e4:	84079ce3          	bnez	a5,ffffffe000202a3c <vprintfmt+0x2c>
        }
    }

    return written;
ffffffe0002031e8:	fec42783          	lw	a5,-20(s0)
}
ffffffe0002031ec:	00078513          	mv	a0,a5
ffffffe0002031f0:	0b813083          	ld	ra,184(sp)
ffffffe0002031f4:	0b013403          	ld	s0,176(sp)
ffffffe0002031f8:	0c010113          	addi	sp,sp,192
ffffffe0002031fc:	00008067          	ret

ffffffe000203200 <printk>:

int printk(const char* s, ...) {
ffffffe000203200:	f9010113          	addi	sp,sp,-112
ffffffe000203204:	02113423          	sd	ra,40(sp)
ffffffe000203208:	02813023          	sd	s0,32(sp)
ffffffe00020320c:	03010413          	addi	s0,sp,48
ffffffe000203210:	fca43c23          	sd	a0,-40(s0)
ffffffe000203214:	00b43423          	sd	a1,8(s0)
ffffffe000203218:	00c43823          	sd	a2,16(s0)
ffffffe00020321c:	00d43c23          	sd	a3,24(s0)
ffffffe000203220:	02e43023          	sd	a4,32(s0)
ffffffe000203224:	02f43423          	sd	a5,40(s0)
ffffffe000203228:	03043823          	sd	a6,48(s0)
ffffffe00020322c:	03143c23          	sd	a7,56(s0)
    int res = 0;
ffffffe000203230:	fe042623          	sw	zero,-20(s0)
    va_list vl;
    va_start(vl, s);
ffffffe000203234:	04040793          	addi	a5,s0,64
ffffffe000203238:	fcf43823          	sd	a5,-48(s0)
ffffffe00020323c:	fd043783          	ld	a5,-48(s0)
ffffffe000203240:	fc878793          	addi	a5,a5,-56
ffffffe000203244:	fef43023          	sd	a5,-32(s0)
    res = vprintfmt(putc, s, vl);
ffffffe000203248:	fe043783          	ld	a5,-32(s0)
ffffffe00020324c:	00078613          	mv	a2,a5
ffffffe000203250:	fd843583          	ld	a1,-40(s0)
ffffffe000203254:	fffff517          	auipc	a0,0xfffff
ffffffe000203258:	11850513          	addi	a0,a0,280 # ffffffe00020236c <putc>
ffffffe00020325c:	fb4ff0ef          	jal	ffffffe000202a10 <vprintfmt>
ffffffe000203260:	00050793          	mv	a5,a0
ffffffe000203264:	fef42623          	sw	a5,-20(s0)
    va_end(vl);
    return res;
ffffffe000203268:	fec42783          	lw	a5,-20(s0)
}
ffffffe00020326c:	00078513          	mv	a0,a5
ffffffe000203270:	02813083          	ld	ra,40(sp)
ffffffe000203274:	02013403          	ld	s0,32(sp)
ffffffe000203278:	07010113          	addi	sp,sp,112
ffffffe00020327c:	00008067          	ret

ffffffe000203280 <srand>:
#include "stdint.h"
#include "stdlib.h"

static uint64_t seed;

void srand(unsigned s) {
ffffffe000203280:	fe010113          	addi	sp,sp,-32
ffffffe000203284:	00813c23          	sd	s0,24(sp)
ffffffe000203288:	02010413          	addi	s0,sp,32
ffffffe00020328c:	00050793          	mv	a5,a0
ffffffe000203290:	fef42623          	sw	a5,-20(s0)
    seed = s - 1;
ffffffe000203294:	fec42783          	lw	a5,-20(s0)
ffffffe000203298:	fff7879b          	addiw	a5,a5,-1
ffffffe00020329c:	0007879b          	sext.w	a5,a5
ffffffe0002032a0:	02079713          	slli	a4,a5,0x20
ffffffe0002032a4:	02075713          	srli	a4,a4,0x20
ffffffe0002032a8:	00006797          	auipc	a5,0x6
ffffffe0002032ac:	d7078793          	addi	a5,a5,-656 # ffffffe000209018 <seed>
ffffffe0002032b0:	00e7b023          	sd	a4,0(a5)
}
ffffffe0002032b4:	00000013          	nop
ffffffe0002032b8:	01813403          	ld	s0,24(sp)
ffffffe0002032bc:	02010113          	addi	sp,sp,32
ffffffe0002032c0:	00008067          	ret

ffffffe0002032c4 <rand>:

int rand(void) {
ffffffe0002032c4:	ff010113          	addi	sp,sp,-16
ffffffe0002032c8:	00813423          	sd	s0,8(sp)
ffffffe0002032cc:	01010413          	addi	s0,sp,16
    seed = 6364136223846793005ULL * seed + 1;
ffffffe0002032d0:	00006797          	auipc	a5,0x6
ffffffe0002032d4:	d4878793          	addi	a5,a5,-696 # ffffffe000209018 <seed>
ffffffe0002032d8:	0007b703          	ld	a4,0(a5)
ffffffe0002032dc:	00001797          	auipc	a5,0x1
ffffffe0002032e0:	11478793          	addi	a5,a5,276 # ffffffe0002043f0 <lowerxdigits.0+0x18>
ffffffe0002032e4:	0007b783          	ld	a5,0(a5)
ffffffe0002032e8:	02f707b3          	mul	a5,a4,a5
ffffffe0002032ec:	00178713          	addi	a4,a5,1
ffffffe0002032f0:	00006797          	auipc	a5,0x6
ffffffe0002032f4:	d2878793          	addi	a5,a5,-728 # ffffffe000209018 <seed>
ffffffe0002032f8:	00e7b023          	sd	a4,0(a5)
    return seed >> 33;
ffffffe0002032fc:	00006797          	auipc	a5,0x6
ffffffe000203300:	d1c78793          	addi	a5,a5,-740 # ffffffe000209018 <seed>
ffffffe000203304:	0007b783          	ld	a5,0(a5)
ffffffe000203308:	0217d793          	srli	a5,a5,0x21
ffffffe00020330c:	0007879b          	sext.w	a5,a5
}
ffffffe000203310:	00078513          	mv	a0,a5
ffffffe000203314:	00813403          	ld	s0,8(sp)
ffffffe000203318:	01010113          	addi	sp,sp,16
ffffffe00020331c:	00008067          	ret

ffffffe000203320 <memset>:
#include "string.h"
#include "stdint.h"

void *memset(void *dest, int c, uint64_t n) {
ffffffe000203320:	fc010113          	addi	sp,sp,-64
ffffffe000203324:	02813c23          	sd	s0,56(sp)
ffffffe000203328:	04010413          	addi	s0,sp,64
ffffffe00020332c:	fca43c23          	sd	a0,-40(s0)
ffffffe000203330:	00058793          	mv	a5,a1
ffffffe000203334:	fcc43423          	sd	a2,-56(s0)
ffffffe000203338:	fcf42a23          	sw	a5,-44(s0)
    char *s = (char *)dest;
ffffffe00020333c:	fd843783          	ld	a5,-40(s0)
ffffffe000203340:	fef43023          	sd	a5,-32(s0)
    for (uint64_t i = 0; i < n; ++i) {
ffffffe000203344:	fe043423          	sd	zero,-24(s0)
ffffffe000203348:	0280006f          	j	ffffffe000203370 <memset+0x50>
        s[i] = c;
ffffffe00020334c:	fe043703          	ld	a4,-32(s0)
ffffffe000203350:	fe843783          	ld	a5,-24(s0)
ffffffe000203354:	00f707b3          	add	a5,a4,a5
ffffffe000203358:	fd442703          	lw	a4,-44(s0)
ffffffe00020335c:	0ff77713          	zext.b	a4,a4
ffffffe000203360:	00e78023          	sb	a4,0(a5)
    for (uint64_t i = 0; i < n; ++i) {
ffffffe000203364:	fe843783          	ld	a5,-24(s0)
ffffffe000203368:	00178793          	addi	a5,a5,1
ffffffe00020336c:	fef43423          	sd	a5,-24(s0)
ffffffe000203370:	fe843703          	ld	a4,-24(s0)
ffffffe000203374:	fc843783          	ld	a5,-56(s0)
ffffffe000203378:	fcf76ae3          	bltu	a4,a5,ffffffe00020334c <memset+0x2c>
    }
    return dest;
ffffffe00020337c:	fd843783          	ld	a5,-40(s0)
}
ffffffe000203380:	00078513          	mv	a0,a5
ffffffe000203384:	03813403          	ld	s0,56(sp)
ffffffe000203388:	04010113          	addi	sp,sp,64
ffffffe00020338c:	00008067          	ret

ffffffe000203390 <memcpy>:

void *memcpy(void *dst, const void *src, uint64_t n)
{
ffffffe000203390:	fb010113          	addi	sp,sp,-80
ffffffe000203394:	04813423          	sd	s0,72(sp)
ffffffe000203398:	05010413          	addi	s0,sp,80
ffffffe00020339c:	fca43423          	sd	a0,-56(s0)
ffffffe0002033a0:	fcb43023          	sd	a1,-64(s0)
ffffffe0002033a4:	fac43c23          	sd	a2,-72(s0)
    unsigned char *d = dst;
ffffffe0002033a8:	fc843783          	ld	a5,-56(s0)
ffffffe0002033ac:	fef43023          	sd	a5,-32(s0)
    const unsigned char *s = src;
ffffffe0002033b0:	fc043783          	ld	a5,-64(s0)
ffffffe0002033b4:	fcf43c23          	sd	a5,-40(s0)

    for (uint64_t i = 0; i < n; i++) {
ffffffe0002033b8:	fe043423          	sd	zero,-24(s0)
ffffffe0002033bc:	0300006f          	j	ffffffe0002033ec <memcpy+0x5c>
        d[i] = s[i];
ffffffe0002033c0:	fd843703          	ld	a4,-40(s0)
ffffffe0002033c4:	fe843783          	ld	a5,-24(s0)
ffffffe0002033c8:	00f70733          	add	a4,a4,a5
ffffffe0002033cc:	fe043683          	ld	a3,-32(s0)
ffffffe0002033d0:	fe843783          	ld	a5,-24(s0)
ffffffe0002033d4:	00f687b3          	add	a5,a3,a5
ffffffe0002033d8:	00074703          	lbu	a4,0(a4)
ffffffe0002033dc:	00e78023          	sb	a4,0(a5)
    for (uint64_t i = 0; i < n; i++) {
ffffffe0002033e0:	fe843783          	ld	a5,-24(s0)
ffffffe0002033e4:	00178793          	addi	a5,a5,1
ffffffe0002033e8:	fef43423          	sd	a5,-24(s0)
ffffffe0002033ec:	fe843703          	ld	a4,-24(s0)
ffffffe0002033f0:	fb843783          	ld	a5,-72(s0)
ffffffe0002033f4:	fcf766e3          	bltu	a4,a5,ffffffe0002033c0 <memcpy+0x30>
    }

    return dst;
ffffffe0002033f8:	fc843783          	ld	a5,-56(s0)
}
ffffffe0002033fc:	00078513          	mv	a0,a5
ffffffe000203400:	04813403          	ld	s0,72(sp)
ffffffe000203404:	05010113          	addi	sp,sp,80
ffffffe000203408:	00008067          	ret

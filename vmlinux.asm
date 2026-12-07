
../../vmlinux:     file format elf64-littleriscv


Disassembly of section .text:

ffffffe000200000 <_skernel>:

    .section .text.init
    .globl _start

_start:
    la sp, boot_stack_top
ffffffe000200000:	00008117          	auipc	sp,0x8
ffffffe000200004:	00010113          	mv	sp,sp

    call setup_vm
ffffffe000200008:	1b1010ef          	jal	ffffffe0002019b8 <setup_vm>
    call relocate
ffffffe00020000c:	04c000ef          	jal	ffffffe000200058 <relocate>

    # Initialize physical memory and threads
    call mm_init
ffffffe000200010:	2cd000ef          	jal	ffffffe000200adc <mm_init>
    call setup_vm_final
ffffffe000200014:	251010ef          	jal	ffffffe000201a64 <setup_vm_final>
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
ffffffe00020004c:	698010ef          	jal	ffffffe0002016e4 <sbi_set_timer>
    #csrr t1, sstatus
    #or t1, t1, t0
    #csrw sstatus, t1
 
    # jump to start_kernel
    call start_kernel
ffffffe000200050:	5f5010ef          	jal	ffffffe000201e44 <start_kernel>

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
ffffffe000200080:	00009297          	auipc	t0,0x9
ffffffe000200084:	f8028293          	addi	t0,t0,-128 # ffffffe000209000 <early_pgtbl>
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
ffffffe000200198:	ee513423          	sd	t0,-280(sp) # ffffffe000207ee8 <_sbss+0xee8>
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
ffffffe000200250:	5f0010ef          	jal	ffffffe000201840 <trap_handler>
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
ffffffe000200344:	00004797          	auipc	a5,0x4
ffffffe000200348:	cbc78793          	addi	a5,a5,-836 # ffffffe000204000 <TIMECLOCK>
ffffffe00020034c:	0007b783          	ld	a5,0(a5)
ffffffe000200350:	00f707b3          	add	a5,a4,a5
ffffffe000200354:	fef43423          	sd	a5,-24(s0)

    sbi_set_timer(next);
ffffffe000200358:	fe843503          	ld	a0,-24(s0)
ffffffe00020035c:	388010ef          	jal	ffffffe0002016e4 <sbi_set_timer>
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
ffffffe000200458:	00008797          	auipc	a5,0x8
ffffffe00020045c:	bc878793          	addi	a5,a5,-1080 # ffffffe000208020 <buddy>
ffffffe000200460:	fe843703          	ld	a4,-24(s0)
ffffffe000200464:	00e7b023          	sd	a4,0(a5)
    buddy.bitmap = free_page_start;
ffffffe000200468:	00004797          	auipc	a5,0x4
ffffffe00020046c:	ba078793          	addi	a5,a5,-1120 # ffffffe000204008 <free_page_start>
ffffffe000200470:	0007b703          	ld	a4,0(a5)
ffffffe000200474:	00008797          	auipc	a5,0x8
ffffffe000200478:	bac78793          	addi	a5,a5,-1108 # ffffffe000208020 <buddy>
ffffffe00020047c:	00e7b423          	sd	a4,8(a5)
    free_page_start += 2 * buddy.size * sizeof(*buddy.bitmap);
ffffffe000200480:	00004797          	auipc	a5,0x4
ffffffe000200484:	b8878793          	addi	a5,a5,-1144 # ffffffe000204008 <free_page_start>
ffffffe000200488:	0007b703          	ld	a4,0(a5)
ffffffe00020048c:	00008797          	auipc	a5,0x8
ffffffe000200490:	b9478793          	addi	a5,a5,-1132 # ffffffe000208020 <buddy>
ffffffe000200494:	0007b783          	ld	a5,0(a5)
ffffffe000200498:	00479793          	slli	a5,a5,0x4
ffffffe00020049c:	00f70733          	add	a4,a4,a5
ffffffe0002004a0:	00004797          	auipc	a5,0x4
ffffffe0002004a4:	b6878793          	addi	a5,a5,-1176 # ffffffe000204008 <free_page_start>
ffffffe0002004a8:	00e7b023          	sd	a4,0(a5)
    memset(buddy.bitmap, 0, 2 * buddy.size * sizeof(*buddy.bitmap));
ffffffe0002004ac:	00008797          	auipc	a5,0x8
ffffffe0002004b0:	b7478793          	addi	a5,a5,-1164 # ffffffe000208020 <buddy>
ffffffe0002004b4:	0087b703          	ld	a4,8(a5)
ffffffe0002004b8:	00008797          	auipc	a5,0x8
ffffffe0002004bc:	b6878793          	addi	a5,a5,-1176 # ffffffe000208020 <buddy>
ffffffe0002004c0:	0007b783          	ld	a5,0(a5)
ffffffe0002004c4:	00479793          	slli	a5,a5,0x4
ffffffe0002004c8:	00078613          	mv	a2,a5
ffffffe0002004cc:	00000593          	li	a1,0
ffffffe0002004d0:	00070513          	mv	a0,a4
ffffffe0002004d4:	1bd020ef          	jal	ffffffe000202e90 <memset>

    uint64_t node_size = buddy.size * 2;
ffffffe0002004d8:	00008797          	auipc	a5,0x8
ffffffe0002004dc:	b4878793          	addi	a5,a5,-1208 # ffffffe000208020 <buddy>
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
ffffffe000200514:	00008797          	auipc	a5,0x8
ffffffe000200518:	b0c78793          	addi	a5,a5,-1268 # ffffffe000208020 <buddy>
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
ffffffe000200540:	00008797          	auipc	a5,0x8
ffffffe000200544:	ae078793          	addi	a5,a5,-1312 # ffffffe000208020 <buddy>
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
ffffffe00020058c:	00004797          	auipc	a5,0x4
ffffffe000200590:	a7c78793          	addi	a5,a5,-1412 # ffffffe000204008 <free_page_start>
ffffffe000200594:	0007b783          	ld	a5,0(a5)
ffffffe000200598:	00078693          	mv	a3,a5
ffffffe00020059c:	04100793          	li	a5,65
ffffffe0002005a0:	01f79793          	slli	a5,a5,0x1f
ffffffe0002005a4:	00f687b3          	add	a5,a3,a5
ffffffe0002005a8:	faf76ee3          	bltu	a4,a5,ffffffe000200564 <buddy_init+0x144>
    }

    printk("...buddy_init done!\n");
ffffffe0002005ac:	00003517          	auipc	a0,0x3
ffffffe0002005b0:	a5450513          	addi	a0,a0,-1452 # ffffffe000203000 <_srodata>
ffffffe0002005b4:	7bc020ef          	jal	ffffffe000202d70 <printk>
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
ffffffe0002005e8:	00008797          	auipc	a5,0x8
ffffffe0002005ec:	a3878793          	addi	a5,a5,-1480 # ffffffe000208020 <buddy>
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
ffffffe000200630:	00008797          	auipc	a5,0x8
ffffffe000200634:	9f078793          	addi	a5,a5,-1552 # ffffffe000208020 <buddy>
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
ffffffe000200658:	00008797          	auipc	a5,0x8
ffffffe00020065c:	9c878793          	addi	a5,a5,-1592 # ffffffe000208020 <buddy>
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
ffffffe00020069c:	00008797          	auipc	a5,0x8
ffffffe0002006a0:	98478793          	addi	a5,a5,-1660 # ffffffe000208020 <buddy>
ffffffe0002006a4:	0087b703          	ld	a4,8(a5)
ffffffe0002006a8:	fe043783          	ld	a5,-32(s0)
ffffffe0002006ac:	00479793          	slli	a5,a5,0x4
ffffffe0002006b0:	00878793          	addi	a5,a5,8
ffffffe0002006b4:	00f707b3          	add	a5,a4,a5
ffffffe0002006b8:	0007b783          	ld	a5,0(a5)
ffffffe0002006bc:	fcf43c23          	sd	a5,-40(s0)
        right_longest = buddy.bitmap[RIGHT_LEAF(index)];
ffffffe0002006c0:	00008797          	auipc	a5,0x8
ffffffe0002006c4:	96078793          	addi	a5,a5,-1696 # ffffffe000208020 <buddy>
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
ffffffe0002006f8:	00008797          	auipc	a5,0x8
ffffffe0002006fc:	92878793          	addi	a5,a5,-1752 # ffffffe000208020 <buddy>
ffffffe000200700:	0087b703          	ld	a4,8(a5)
ffffffe000200704:	fe043783          	ld	a5,-32(s0)
ffffffe000200708:	00379793          	slli	a5,a5,0x3
ffffffe00020070c:	00f707b3          	add	a5,a4,a5
ffffffe000200710:	fe843703          	ld	a4,-24(s0)
ffffffe000200714:	00e7b023          	sd	a4,0(a5)
ffffffe000200718:	0300006f          	j	ffffffe000200748 <buddy_free+0x17c>
        else
            buddy.bitmap[index] = MAX(left_longest, right_longest);
ffffffe00020071c:	00008797          	auipc	a5,0x8
ffffffe000200720:	90478793          	addi	a5,a5,-1788 # ffffffe000208020 <buddy>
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
ffffffe0002007b4:	00008797          	auipc	a5,0x8
ffffffe0002007b8:	86c78793          	addi	a5,a5,-1940 # ffffffe000208020 <buddy>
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
ffffffe0002007e0:	00008797          	auipc	a5,0x8
ffffffe0002007e4:	84078793          	addi	a5,a5,-1984 # ffffffe000208020 <buddy>
ffffffe0002007e8:	0007b783          	ld	a5,0(a5)
ffffffe0002007ec:	fef43023          	sd	a5,-32(s0)
ffffffe0002007f0:	05c0006f          	j	ffffffe00020084c <buddy_alloc+0xe8>
        if (buddy.bitmap[LEFT_LEAF(index)] >= nrpages)
ffffffe0002007f4:	00008797          	auipc	a5,0x8
ffffffe0002007f8:	82c78793          	addi	a5,a5,-2004 # ffffffe000208020 <buddy>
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
ffffffe000200858:	00007797          	auipc	a5,0x7
ffffffe00020085c:	7c878793          	addi	a5,a5,1992 # ffffffe000208020 <buddy>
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
ffffffe000200884:	00007797          	auipc	a5,0x7
ffffffe000200888:	79c78793          	addi	a5,a5,1948 # ffffffe000208020 <buddy>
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
ffffffe0002008b0:	00007797          	auipc	a5,0x7
ffffffe0002008b4:	77078793          	addi	a5,a5,1904 # ffffffe000208020 <buddy>
ffffffe0002008b8:	0087b703          	ld	a4,8(a5)
ffffffe0002008bc:	fe843783          	ld	a5,-24(s0)
ffffffe0002008c0:	00178793          	addi	a5,a5,1
ffffffe0002008c4:	00479793          	slli	a5,a5,0x4
ffffffe0002008c8:	00f707b3          	add	a5,a4,a5
ffffffe0002008cc:	0007b603          	ld	a2,0(a5)
ffffffe0002008d0:	00007797          	auipc	a5,0x7
ffffffe0002008d4:	75078793          	addi	a5,a5,1872 # ffffffe000208020 <buddy>
ffffffe0002008d8:	0087b703          	ld	a4,8(a5)
ffffffe0002008dc:	fe843783          	ld	a5,-24(s0)
ffffffe0002008e0:	00479793          	slli	a5,a5,0x4
ffffffe0002008e4:	00878793          	addi	a5,a5,8
ffffffe0002008e8:	00f707b3          	add	a5,a4,a5
ffffffe0002008ec:	0007b703          	ld	a4,0(a5)
        buddy.bitmap[index] = 
ffffffe0002008f0:	00007797          	auipc	a5,0x7
ffffffe0002008f4:	73078793          	addi	a5,a5,1840 # ffffffe000208020 <buddy>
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
ffffffe000200af0:	00002517          	auipc	a0,0x2
ffffffe000200af4:	52850513          	addi	a0,a0,1320 # ffffffe000203018 <_srodata+0x18>
ffffffe000200af8:	278020ef          	jal	ffffffe000202d70 <printk>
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
ffffffe000200b68:	00007797          	auipc	a5,0x7
ffffffe000200b6c:	4a078793          	addi	a5,a5,1184 # ffffffe000208008 <idle>
ffffffe000200b70:	0007b783          	ld	a5,0(a5)
ffffffe000200b74:	fef43023          	sd	a5,-32(s0)

        //Find the task with the largest counter
         for (int i = 1; i < NR_TASKS; i++) {
ffffffe000200b78:	00100793          	li	a5,1
ffffffe000200b7c:	fcf42e23          	sw	a5,-36(s0)
ffffffe000200b80:	0900006f          	j	ffffffe000200c10 <schedule+0xbc>
             if (task[i]->state == TASK_RUNNING &&
ffffffe000200b84:	00007717          	auipc	a4,0x7
ffffffe000200b88:	4ac70713          	addi	a4,a4,1196 # ffffffe000208030 <task>
ffffffe000200b8c:	fdc42783          	lw	a5,-36(s0)
ffffffe000200b90:	00379793          	slli	a5,a5,0x3
ffffffe000200b94:	00f707b3          	add	a5,a4,a5
ffffffe000200b98:	0007b783          	ld	a5,0(a5)
ffffffe000200b9c:	0007b783          	ld	a5,0(a5)
ffffffe000200ba0:	06079263          	bnez	a5,ffffffe000200c04 <schedule+0xb0>
                 task[i]->counter > max_counter) {
ffffffe000200ba4:	00007717          	auipc	a4,0x7
ffffffe000200ba8:	48c70713          	addi	a4,a4,1164 # ffffffe000208030 <task>
ffffffe000200bac:	fdc42783          	lw	a5,-36(s0)
ffffffe000200bb0:	00379793          	slli	a5,a5,0x3
ffffffe000200bb4:	00f707b3          	add	a5,a4,a5
ffffffe000200bb8:	0007b783          	ld	a5,0(a5)
ffffffe000200bbc:	0087b783          	ld	a5,8(a5)
             if (task[i]->state == TASK_RUNNING &&
ffffffe000200bc0:	fe843703          	ld	a4,-24(s0)
ffffffe000200bc4:	04f77063          	bgeu	a4,a5,ffffffe000200c04 <schedule+0xb0>
                 max_counter = task[i]->counter;
ffffffe000200bc8:	00007717          	auipc	a4,0x7
ffffffe000200bcc:	46870713          	addi	a4,a4,1128 # ffffffe000208030 <task>
ffffffe000200bd0:	fdc42783          	lw	a5,-36(s0)
ffffffe000200bd4:	00379793          	slli	a5,a5,0x3
ffffffe000200bd8:	00f707b3          	add	a5,a4,a5
ffffffe000200bdc:	0007b783          	ld	a5,0(a5)
ffffffe000200be0:	0087b783          	ld	a5,8(a5)
ffffffe000200be4:	fef43423          	sd	a5,-24(s0)
                 next = task[i];
ffffffe000200be8:	00007717          	auipc	a4,0x7
ffffffe000200bec:	44870713          	addi	a4,a4,1096 # ffffffe000208030 <task>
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
ffffffe000200c40:	00007717          	auipc	a4,0x7
ffffffe000200c44:	3f070713          	addi	a4,a4,1008 # ffffffe000208030 <task>
ffffffe000200c48:	fd842783          	lw	a5,-40(s0)
ffffffe000200c4c:	00379793          	slli	a5,a5,0x3
ffffffe000200c50:	00f707b3          	add	a5,a4,a5
ffffffe000200c54:	0007b783          	ld	a5,0(a5)
ffffffe000200c58:	0007b783          	ld	a5,0(a5)
ffffffe000200c5c:	02079e63          	bnez	a5,ffffffe000200c98 <schedule+0x144>
                 task[i]->counter = task[i]->priority;
ffffffe000200c60:	00007717          	auipc	a4,0x7
ffffffe000200c64:	3d070713          	addi	a4,a4,976 # ffffffe000208030 <task>
ffffffe000200c68:	fd842783          	lw	a5,-40(s0)
ffffffe000200c6c:	00379793          	slli	a5,a5,0x3
ffffffe000200c70:	00f707b3          	add	a5,a4,a5
ffffffe000200c74:	0007b703          	ld	a4,0(a5)
ffffffe000200c78:	00007697          	auipc	a3,0x7
ffffffe000200c7c:	3b868693          	addi	a3,a3,952 # ffffffe000208030 <task>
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
ffffffe000200cd8:	00007797          	auipc	a5,0x7
ffffffe000200cdc:	33878793          	addi	a5,a5,824 # ffffffe000208010 <current>
ffffffe000200ce0:	0007b703          	ld	a4,0(a5)
ffffffe000200ce4:	00007797          	auipc	a5,0x7
ffffffe000200ce8:	32478793          	addi	a5,a5,804 # ffffffe000208008 <idle>
ffffffe000200cec:	0007b783          	ld	a5,0(a5)
ffffffe000200cf0:	00f70c63          	beq	a4,a5,ffffffe000200d08 <do_timer+0x40>
ffffffe000200cf4:	00007797          	auipc	a5,0x7
ffffffe000200cf8:	31c78793          	addi	a5,a5,796 # ffffffe000208010 <current>
ffffffe000200cfc:	0007b783          	ld	a5,0(a5)
ffffffe000200d00:	0087b783          	ld	a5,8(a5)
ffffffe000200d04:	00079663          	bnez	a5,ffffffe000200d10 <do_timer+0x48>
        schedule();
ffffffe000200d08:	e4dff0ef          	jal	ffffffe000200b54 <schedule>
        return;
ffffffe000200d0c:	0340006f          	j	ffffffe000200d40 <do_timer+0x78>
    }

    current->counter--;
ffffffe000200d10:	00007797          	auipc	a5,0x7
ffffffe000200d14:	30078793          	addi	a5,a5,768 # ffffffe000208010 <current>
ffffffe000200d18:	0007b783          	ld	a5,0(a5)
ffffffe000200d1c:	0087b703          	ld	a4,8(a5)
ffffffe000200d20:	fff70713          	addi	a4,a4,-1
ffffffe000200d24:	00e7b423          	sd	a4,8(a5)

    if (current->counter == 0) {
ffffffe000200d28:	00007797          	auipc	a5,0x7
ffffffe000200d2c:	2e878793          	addi	a5,a5,744 # ffffffe000208010 <current>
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
ffffffe000200d68:	00007797          	auipc	a5,0x7
ffffffe000200d6c:	2a878793          	addi	a5,a5,680 # ffffffe000208010 <current>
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
ffffffe000200d9c:	00002517          	auipc	a0,0x2
ffffffe000200da0:	29450513          	addi	a0,a0,660 # ffffffe000203030 <_srodata+0x30>
ffffffe000200da4:	7cd010ef          	jal	ffffffe000202d70 <printk>
           next->pid, next->priority, next->counter);

    struct task_struct *prev = current;
ffffffe000200da8:	00007797          	auipc	a5,0x7
ffffffe000200dac:	26878793          	addi	a5,a5,616 # ffffffe000208010 <current>
ffffffe000200db0:	0007b783          	ld	a5,0(a5)
ffffffe000200db4:	fcf43c23          	sd	a5,-40(s0)
    current = next;
ffffffe000200db8:	00007797          	auipc	a5,0x7
ffffffe000200dbc:	25878793          	addi	a5,a5,600 # ffffffe000208010 <current>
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
ffffffe000200e00:	00002517          	auipc	a0,0x2
ffffffe000200e04:	26850513          	addi	a0,a0,616 # ffffffe000203068 <_srodata+0x68>
ffffffe000200e08:	769010ef          	jal	ffffffe000202d70 <printk>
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
ffffffe000200e28:	f9010113          	addi	sp,sp,-112
ffffffe000200e2c:	06113423          	sd	ra,104(sp)
ffffffe000200e30:	06813023          	sd	s0,96(sp)
ffffffe000200e34:	04913c23          	sd	s1,88(sp)
ffffffe000200e38:	07010413          	addi	s0,sp,112
    srand(2024);
ffffffe000200e3c:	7e800513          	li	a0,2024
ffffffe000200e40:	7b1010ef          	jal	ffffffe000202df0 <srand>

    idle = (struct task_struct *) kalloc();
ffffffe000200e44:	bc1ff0ef          	jal	ffffffe000200a04 <kalloc>
ffffffe000200e48:	00050713          	mv	a4,a0
ffffffe000200e4c:	00007797          	auipc	a5,0x7
ffffffe000200e50:	1bc78793          	addi	a5,a5,444 # ffffffe000208008 <idle>
ffffffe000200e54:	00e7b023          	sd	a4,0(a5)
    if (idle == 0) {
ffffffe000200e58:	00007797          	auipc	a5,0x7
ffffffe000200e5c:	1b078793          	addi	a5,a5,432 # ffffffe000208008 <idle>
ffffffe000200e60:	0007b783          	ld	a5,0(a5)
ffffffe000200e64:	00079a63          	bnez	a5,ffffffe000200e78 <task_init+0x50>
        printk("task_init: failed to allocate idle task\n");
ffffffe000200e68:	00002517          	auipc	a0,0x2
ffffffe000200e6c:	22050513          	addi	a0,a0,544 # ffffffe000203088 <_srodata+0x88>
ffffffe000200e70:	701010ef          	jal	ffffffe000202d70 <printk>
        return;
ffffffe000200e74:	5b00006f          	j	ffffffe000201424 <task_init+0x5fc>
    }
    idle->state = TASK_RUNNING;
ffffffe000200e78:	00007797          	auipc	a5,0x7
ffffffe000200e7c:	19078793          	addi	a5,a5,400 # ffffffe000208008 <idle>
ffffffe000200e80:	0007b783          	ld	a5,0(a5)
ffffffe000200e84:	0007b023          	sd	zero,0(a5)
    idle->counter = 0;
ffffffe000200e88:	00007797          	auipc	a5,0x7
ffffffe000200e8c:	18078793          	addi	a5,a5,384 # ffffffe000208008 <idle>
ffffffe000200e90:	0007b783          	ld	a5,0(a5)
ffffffe000200e94:	0007b423          	sd	zero,8(a5)
    idle->priority = 0;
ffffffe000200e98:	00007797          	auipc	a5,0x7
ffffffe000200e9c:	17078793          	addi	a5,a5,368 # ffffffe000208008 <idle>
ffffffe000200ea0:	0007b783          	ld	a5,0(a5)
ffffffe000200ea4:	0007b823          	sd	zero,16(a5)
    idle->pid = 0;
ffffffe000200ea8:	00007797          	auipc	a5,0x7
ffffffe000200eac:	16078793          	addi	a5,a5,352 # ffffffe000208008 <idle>
ffffffe000200eb0:	0007b783          	ld	a5,0(a5)
ffffffe000200eb4:	0007bc23          	sd	zero,24(a5)
    idle->pgd = swapper_pg_dir;
ffffffe000200eb8:	00007797          	auipc	a5,0x7
ffffffe000200ebc:	15078793          	addi	a5,a5,336 # ffffffe000208008 <idle>
ffffffe000200ec0:	0007b783          	ld	a5,0(a5)
ffffffe000200ec4:	00009717          	auipc	a4,0x9
ffffffe000200ec8:	13c70713          	addi	a4,a4,316 # ffffffe00020a000 <swapper_pg_dir>
ffffffe000200ecc:	0ae7b423          	sd	a4,168(a5)

    current = idle;
ffffffe000200ed0:	00007797          	auipc	a5,0x7
ffffffe000200ed4:	13878793          	addi	a5,a5,312 # ffffffe000208008 <idle>
ffffffe000200ed8:	0007b703          	ld	a4,0(a5)
ffffffe000200edc:	00007797          	auipc	a5,0x7
ffffffe000200ee0:	13478793          	addi	a5,a5,308 # ffffffe000208010 <current>
ffffffe000200ee4:	00e7b023          	sd	a4,0(a5)
    task[0] = idle;	
ffffffe000200ee8:	00007797          	auipc	a5,0x7
ffffffe000200eec:	12078793          	addi	a5,a5,288 # ffffffe000208008 <idle>
ffffffe000200ef0:	0007b703          	ld	a4,0(a5)
ffffffe000200ef4:	00007797          	auipc	a5,0x7
ffffffe000200ef8:	13c78793          	addi	a5,a5,316 # ffffffe000208030 <task>
ffffffe000200efc:	00e7b023          	sd	a4,0(a5)

    //_sramdisk now points to the ELF file, rather than a raw executable.
    Elf64_Ehdr *ehdr = (Elf64_Ehdr *)_sramdisk;
ffffffe000200f00:	00004797          	auipc	a5,0x4
ffffffe000200f04:	10078793          	addi	a5,a5,256 # ffffffe000205000 <_sramdisk>
ffffffe000200f08:	fcf43423          	sd	a5,-56(s0)
    Elf64_Phdr *phdrs =
	(Elf64_Phdr *)(_sramdisk + ehdr->e_phoff);
ffffffe000200f0c:	fc843783          	ld	a5,-56(s0)
ffffffe000200f10:	0207b703          	ld	a4,32(a5)
    Elf64_Phdr *phdrs =
ffffffe000200f14:	00004797          	auipc	a5,0x4
ffffffe000200f18:	0ec78793          	addi	a5,a5,236 # ffffffe000205000 <_sramdisk>
ffffffe000200f1c:	00f707b3          	add	a5,a4,a5
ffffffe000200f20:	fcf43023          	sd	a5,-64(s0)

    for (int i = 1; i < NR_TASKS; i++) {
ffffffe000200f24:	00100793          	li	a5,1
ffffffe000200f28:	fcf42e23          	sw	a5,-36(s0)
ffffffe000200f2c:	4dc0006f          	j	ffffffe000201408 <task_init+0x5e0>
         task[i] = (struct task_struct *)kalloc();
ffffffe000200f30:	ad5ff0ef          	jal	ffffffe000200a04 <kalloc>
ffffffe000200f34:	00050693          	mv	a3,a0
ffffffe000200f38:	00007717          	auipc	a4,0x7
ffffffe000200f3c:	0f870713          	addi	a4,a4,248 # ffffffe000208030 <task>
ffffffe000200f40:	fdc42783          	lw	a5,-36(s0)
ffffffe000200f44:	00379793          	slli	a5,a5,0x3
ffffffe000200f48:	00f707b3          	add	a5,a4,a5
ffffffe000200f4c:	00d7b023          	sd	a3,0(a5)
         if (task[i] == 0) {
ffffffe000200f50:	00007717          	auipc	a4,0x7
ffffffe000200f54:	0e070713          	addi	a4,a4,224 # ffffffe000208030 <task>
ffffffe000200f58:	fdc42783          	lw	a5,-36(s0)
ffffffe000200f5c:	00379793          	slli	a5,a5,0x3
ffffffe000200f60:	00f707b3          	add	a5,a4,a5
ffffffe000200f64:	0007b783          	ld	a5,0(a5)
ffffffe000200f68:	00079a63          	bnez	a5,ffffffe000200f7c <task_init+0x154>
            printk("task_init: failed to allocate task\n");
ffffffe000200f6c:	00002517          	auipc	a0,0x2
ffffffe000200f70:	14c50513          	addi	a0,a0,332 # ffffffe0002030b8 <_srodata+0xb8>
ffffffe000200f74:	5fd010ef          	jal	ffffffe000202d70 <printk>
            return;
ffffffe000200f78:	4ac0006f          	j	ffffffe000201424 <task_init+0x5fc>
         }
	task[i]->pgd = (uint64_t *)alloc_page();
ffffffe000200f7c:	00007717          	auipc	a4,0x7
ffffffe000200f80:	0b470713          	addi	a4,a4,180 # ffffffe000208030 <task>
ffffffe000200f84:	fdc42783          	lw	a5,-36(s0)
ffffffe000200f88:	00379793          	slli	a5,a5,0x3
ffffffe000200f8c:	00f707b3          	add	a5,a4,a5
ffffffe000200f90:	0007b483          	ld	s1,0(a5)
ffffffe000200f94:	9fdff0ef          	jal	ffffffe000200990 <alloc_page>
ffffffe000200f98:	00050793          	mv	a5,a0
ffffffe000200f9c:	0af4b423          	sd	a5,168(s1)

	if (task[i]->pgd == NULL) {
ffffffe000200fa0:	00007717          	auipc	a4,0x7
ffffffe000200fa4:	09070713          	addi	a4,a4,144 # ffffffe000208030 <task>
ffffffe000200fa8:	fdc42783          	lw	a5,-36(s0)
ffffffe000200fac:	00379793          	slli	a5,a5,0x3
ffffffe000200fb0:	00f707b3          	add	a5,a4,a5
ffffffe000200fb4:	0007b783          	ld	a5,0(a5)
ffffffe000200fb8:	0a87b783          	ld	a5,168(a5)
ffffffe000200fbc:	02079063          	bnez	a5,ffffffe000200fdc <task_init+0x1b4>
    		printk("alloc_page failed for task %d\n", i);
ffffffe000200fc0:	fdc42783          	lw	a5,-36(s0)
ffffffe000200fc4:	00078593          	mv	a1,a5
ffffffe000200fc8:	00002517          	auipc	a0,0x2
ffffffe000200fcc:	11850513          	addi	a0,a0,280 # ffffffe0002030e0 <_srodata+0xe0>
ffffffe000200fd0:	5a1010ef          	jal	ffffffe000202d70 <printk>
    		while (1) { }
ffffffe000200fd4:	00000013          	nop
ffffffe000200fd8:	ffdff06f          	j	ffffffe000200fd4 <task_init+0x1ac>
	}

	printk("copy pgd: dst=%lx src=%lx len=%lx\n",
       		(uint64_t)task[i]->pgd,
ffffffe000200fdc:	00007717          	auipc	a4,0x7
ffffffe000200fe0:	05470713          	addi	a4,a4,84 # ffffffe000208030 <task>
ffffffe000200fe4:	fdc42783          	lw	a5,-36(s0)
ffffffe000200fe8:	00379793          	slli	a5,a5,0x3
ffffffe000200fec:	00f707b3          	add	a5,a4,a5
ffffffe000200ff0:	0007b783          	ld	a5,0(a5)
ffffffe000200ff4:	0a87b783          	ld	a5,168(a5)
	printk("copy pgd: dst=%lx src=%lx len=%lx\n",
ffffffe000200ff8:	00078713          	mv	a4,a5
ffffffe000200ffc:	00009797          	auipc	a5,0x9
ffffffe000201000:	00478793          	addi	a5,a5,4 # ffffffe00020a000 <swapper_pg_dir>
ffffffe000201004:	000016b7          	lui	a3,0x1
ffffffe000201008:	00078613          	mv	a2,a5
ffffffe00020100c:	00070593          	mv	a1,a4
ffffffe000201010:	00002517          	auipc	a0,0x2
ffffffe000201014:	0f050513          	addi	a0,a0,240 # ffffffe000203100 <_srodata+0x100>
ffffffe000201018:	559010ef          	jal	ffffffe000202d70 <printk>
       		(uint64_t)swapper_pg_dir,
       		(uint64_t)PGSIZE);
         memcpy(task[i]->pgd, swapper_pg_dir, PGSIZE);
ffffffe00020101c:	00007717          	auipc	a4,0x7
ffffffe000201020:	01470713          	addi	a4,a4,20 # ffffffe000208030 <task>
ffffffe000201024:	fdc42783          	lw	a5,-36(s0)
ffffffe000201028:	00379793          	slli	a5,a5,0x3
ffffffe00020102c:	00f707b3          	add	a5,a4,a5
ffffffe000201030:	0007b783          	ld	a5,0(a5)
ffffffe000201034:	0a87b783          	ld	a5,168(a5)
ffffffe000201038:	00001637          	lui	a2,0x1
ffffffe00020103c:	00009597          	auipc	a1,0x9
ffffffe000201040:	fc458593          	addi	a1,a1,-60 # ffffffe00020a000 <swapper_pg_dir>
ffffffe000201044:	00078513          	mv	a0,a5
ffffffe000201048:	6b9010ef          	jal	ffffffe000202f00 <memcpy>

         task[i]->state = TASK_RUNNING;
ffffffe00020104c:	00007717          	auipc	a4,0x7
ffffffe000201050:	fe470713          	addi	a4,a4,-28 # ffffffe000208030 <task>
ffffffe000201054:	fdc42783          	lw	a5,-36(s0)
ffffffe000201058:	00379793          	slli	a5,a5,0x3
ffffffe00020105c:	00f707b3          	add	a5,a4,a5
ffffffe000201060:	0007b783          	ld	a5,0(a5)
ffffffe000201064:	0007b023          	sd	zero,0(a5)
         task[i]->counter = 0;
ffffffe000201068:	00007717          	auipc	a4,0x7
ffffffe00020106c:	fc870713          	addi	a4,a4,-56 # ffffffe000208030 <task>
ffffffe000201070:	fdc42783          	lw	a5,-36(s0)
ffffffe000201074:	00379793          	slli	a5,a5,0x3
ffffffe000201078:	00f707b3          	add	a5,a4,a5
ffffffe00020107c:	0007b783          	ld	a5,0(a5)
ffffffe000201080:	0007b423          	sd	zero,8(a5)
         task[i]->priority = 
             rand() % (PRIORITY_MAX - PRIORITY_MIN + 1) + PRIORITY_MIN;
ffffffe000201084:	5b1010ef          	jal	ffffffe000202e34 <rand>
ffffffe000201088:	00050793          	mv	a5,a0
ffffffe00020108c:	00078713          	mv	a4,a5
ffffffe000201090:	00a00793          	li	a5,10
ffffffe000201094:	02f767bb          	remw	a5,a4,a5
ffffffe000201098:	0007879b          	sext.w	a5,a5
ffffffe00020109c:	0017879b          	addiw	a5,a5,1
ffffffe0002010a0:	0007869b          	sext.w	a3,a5
         task[i]->priority = 
ffffffe0002010a4:	00007717          	auipc	a4,0x7
ffffffe0002010a8:	f8c70713          	addi	a4,a4,-116 # ffffffe000208030 <task>
ffffffe0002010ac:	fdc42783          	lw	a5,-36(s0)
ffffffe0002010b0:	00379793          	slli	a5,a5,0x3
ffffffe0002010b4:	00f707b3          	add	a5,a4,a5
ffffffe0002010b8:	0007b783          	ld	a5,0(a5)
             rand() % (PRIORITY_MAX - PRIORITY_MIN + 1) + PRIORITY_MIN;
ffffffe0002010bc:	00068713          	mv	a4,a3
         task[i]->priority = 
ffffffe0002010c0:	00e7b823          	sd	a4,16(a5)
         task[i]->pid = i;
ffffffe0002010c4:	00007717          	auipc	a4,0x7
ffffffe0002010c8:	f6c70713          	addi	a4,a4,-148 # ffffffe000208030 <task>
ffffffe0002010cc:	fdc42783          	lw	a5,-36(s0)
ffffffe0002010d0:	00379793          	slli	a5,a5,0x3
ffffffe0002010d4:	00f707b3          	add	a5,a4,a5
ffffffe0002010d8:	0007b783          	ld	a5,0(a5)
ffffffe0002010dc:	fdc42703          	lw	a4,-36(s0)
ffffffe0002010e0:	00e7bc23          	sd	a4,24(a5)
         task[i]->thread.ra = (uint64_t)__dummy;
ffffffe0002010e4:	00007717          	auipc	a4,0x7
ffffffe0002010e8:	f4c70713          	addi	a4,a4,-180 # ffffffe000208030 <task>
ffffffe0002010ec:	fdc42783          	lw	a5,-36(s0)
ffffffe0002010f0:	00379793          	slli	a5,a5,0x3
ffffffe0002010f4:	00f707b3          	add	a5,a4,a5
ffffffe0002010f8:	0007b783          	ld	a5,0(a5)
ffffffe0002010fc:	fffff717          	auipc	a4,0xfffff
ffffffe000201100:	08070713          	addi	a4,a4,128 # ffffffe00020017c <__dummy>
ffffffe000201104:	02e7b023          	sd	a4,32(a5)
         task[i]->thread.sp = (uint64_t)task[i] + PGSIZE;
ffffffe000201108:	00007717          	auipc	a4,0x7
ffffffe00020110c:	f2870713          	addi	a4,a4,-216 # ffffffe000208030 <task>
ffffffe000201110:	fdc42783          	lw	a5,-36(s0)
ffffffe000201114:	00379793          	slli	a5,a5,0x3
ffffffe000201118:	00f707b3          	add	a5,a4,a5
ffffffe00020111c:	0007b783          	ld	a5,0(a5)
ffffffe000201120:	00078693          	mv	a3,a5
ffffffe000201124:	00007717          	auipc	a4,0x7
ffffffe000201128:	f0c70713          	addi	a4,a4,-244 # ffffffe000208030 <task>
ffffffe00020112c:	fdc42783          	lw	a5,-36(s0)
ffffffe000201130:	00379793          	slli	a5,a5,0x3
ffffffe000201134:	00f707b3          	add	a5,a4,a5
ffffffe000201138:	0007b783          	ld	a5,0(a5)
ffffffe00020113c:	00001737          	lui	a4,0x1
ffffffe000201140:	00e68733          	add	a4,a3,a4
ffffffe000201144:	02e7b423          	sd	a4,40(a5)

         task[i]->thread.sepc = ehdr->e_entry;
ffffffe000201148:	00007717          	auipc	a4,0x7
ffffffe00020114c:	ee870713          	addi	a4,a4,-280 # ffffffe000208030 <task>
ffffffe000201150:	fdc42783          	lw	a5,-36(s0)
ffffffe000201154:	00379793          	slli	a5,a5,0x3
ffffffe000201158:	00f707b3          	add	a5,a4,a5
ffffffe00020115c:	0007b783          	ld	a5,0(a5)
ffffffe000201160:	fc843703          	ld	a4,-56(s0)
ffffffe000201164:	01873703          	ld	a4,24(a4)
ffffffe000201168:	08e7b823          	sd	a4,144(a5)
         task[i]->thread.sstatus = get_user_sstatus();
ffffffe00020116c:	00007717          	auipc	a4,0x7
ffffffe000201170:	ec470713          	addi	a4,a4,-316 # ffffffe000208030 <task>
ffffffe000201174:	fdc42783          	lw	a5,-36(s0)
ffffffe000201178:	00379793          	slli	a5,a5,0x3
ffffffe00020117c:	00f707b3          	add	a5,a4,a5
ffffffe000201180:	0007b483          	ld	s1,0(a5)
ffffffe000201184:	98dff0ef          	jal	ffffffe000200b10 <get_user_sstatus>
ffffffe000201188:	00050793          	mv	a5,a0
ffffffe00020118c:	08f4bc23          	sd	a5,152(s1)
         task[i]->thread.sscratch = USER_END;
ffffffe000201190:	00007717          	auipc	a4,0x7
ffffffe000201194:	ea070713          	addi	a4,a4,-352 # ffffffe000208030 <task>
ffffffe000201198:	fdc42783          	lw	a5,-36(s0)
ffffffe00020119c:	00379793          	slli	a5,a5,0x3
ffffffe0002011a0:	00f707b3          	add	a5,a4,a5
ffffffe0002011a4:	0007b783          	ld	a5,0(a5)
ffffffe0002011a8:	00100713          	li	a4,1
ffffffe0002011ac:	02671713          	slli	a4,a4,0x26
ffffffe0002011b0:	0ae7b023          	sd	a4,160(a5)

         // Load each PT_Load segment into private physical memory, map it at its specified
         // user virtual address and zero its BSS.
         for (int j = 0; j < ehdr->e_phnum; j++) {
ffffffe0002011b4:	fc042c23          	sw	zero,-40(s0)
ffffffe0002011b8:	1c40006f          	j	ffffffe00020137c <task_init+0x554>
            Elf64_Phdr *phdr = &phdrs[j];
ffffffe0002011bc:	fd842703          	lw	a4,-40(s0)
ffffffe0002011c0:	00070793          	mv	a5,a4
ffffffe0002011c4:	00379793          	slli	a5,a5,0x3
ffffffe0002011c8:	40e787b3          	sub	a5,a5,a4
ffffffe0002011cc:	00379793          	slli	a5,a5,0x3
ffffffe0002011d0:	00078713          	mv	a4,a5
ffffffe0002011d4:	fc043783          	ld	a5,-64(s0)
ffffffe0002011d8:	00e787b3          	add	a5,a5,a4
ffffffe0002011dc:	faf43823          	sd	a5,-80(s0)

            if (phdr->p_type != PT_LOAD || phdr->p_memsz == 0)
ffffffe0002011e0:	fb043783          	ld	a5,-80(s0)
ffffffe0002011e4:	0007a783          	lw	a5,0(a5)
ffffffe0002011e8:	00078713          	mv	a4,a5
ffffffe0002011ec:	00100793          	li	a5,1
ffffffe0002011f0:	16f71e63          	bne	a4,a5,ffffffe00020136c <task_init+0x544>
ffffffe0002011f4:	fb043783          	ld	a5,-80(s0)
ffffffe0002011f8:	0287b783          	ld	a5,40(a5)
ffffffe0002011fc:	16078863          	beqz	a5,ffffffe00020136c <task_init+0x544>
                continue;

            uint64_t page_off = phdr->p_vaddr & (PGSIZE - 1);
ffffffe000201200:	fb043783          	ld	a5,-80(s0)
ffffffe000201204:	0107b703          	ld	a4,16(a5)
ffffffe000201208:	000017b7          	lui	a5,0x1
ffffffe00020120c:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe000201210:	00f777b3          	and	a5,a4,a5
ffffffe000201214:	faf43423          	sd	a5,-88(s0)
            uint64_t pages =
                (page_off + phdr->p_memsz + PGSIZE - 1) / PGSIZE;
ffffffe000201218:	fb043783          	ld	a5,-80(s0)
ffffffe00020121c:	0287b703          	ld	a4,40(a5)
ffffffe000201220:	fa843783          	ld	a5,-88(s0)
ffffffe000201224:	00f70733          	add	a4,a4,a5
ffffffe000201228:	000017b7          	lui	a5,0x1
ffffffe00020122c:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe000201230:	00f707b3          	add	a5,a4,a5
            uint64_t pages =
ffffffe000201234:	00c7d793          	srli	a5,a5,0xc
ffffffe000201238:	faf43023          	sd	a5,-96(s0)

            void *seg_mem = alloc_pages(pages);
ffffffe00020123c:	fa043503          	ld	a0,-96(s0)
ffffffe000201240:	ef8ff0ef          	jal	ffffffe000200938 <alloc_pages>
ffffffe000201244:	f8a43c23          	sd	a0,-104(s0)
            if (seg_mem == 0) {
ffffffe000201248:	f9843783          	ld	a5,-104(s0)
ffffffe00020124c:	00079a63          	bnez	a5,ffffffe000201260 <task_init+0x438>
                printk("task_init: failed to allocate ELF segment\n");
ffffffe000201250:	00002517          	auipc	a0,0x2
ffffffe000201254:	ed850513          	addi	a0,a0,-296 # ffffffe000203128 <_srodata+0x128>
ffffffe000201258:	319010ef          	jal	ffffffe000202d70 <printk>
                return;
ffffffe00020125c:	1c80006f          	j	ffffffe000201424 <task_init+0x5fc>
            }

            /* Zero first; this also initializes the p_memsz - p_filesz BSS tail. */
            memset(seg_mem, 0, pages * PGSIZE);
ffffffe000201260:	fa043783          	ld	a5,-96(s0)
ffffffe000201264:	00c79793          	slli	a5,a5,0xc
ffffffe000201268:	00078613          	mv	a2,a5
ffffffe00020126c:	00000593          	li	a1,0
ffffffe000201270:	f9843503          	ld	a0,-104(s0)
ffffffe000201274:	41d010ef          	jal	ffffffe000202e90 <memset>

            /* Copy file contents to the segment's offset within the allocated pages. */
            memcpy((char *)seg_mem + page_off,
ffffffe000201278:	f9843703          	ld	a4,-104(s0)
ffffffe00020127c:	fa843783          	ld	a5,-88(s0)
ffffffe000201280:	00f706b3          	add	a3,a4,a5
                   _sramdisk + phdr->p_offset,
ffffffe000201284:	fb043783          	ld	a5,-80(s0)
ffffffe000201288:	0087b703          	ld	a4,8(a5)
            memcpy((char *)seg_mem + page_off,
ffffffe00020128c:	00004797          	auipc	a5,0x4
ffffffe000201290:	d7478793          	addi	a5,a5,-652 # ffffffe000205000 <_sramdisk>
ffffffe000201294:	00f70733          	add	a4,a4,a5
ffffffe000201298:	fb043783          	ld	a5,-80(s0)
ffffffe00020129c:	0207b783          	ld	a5,32(a5)
ffffffe0002012a0:	00078613          	mv	a2,a5
ffffffe0002012a4:	00070593          	mv	a1,a4
ffffffe0002012a8:	00068513          	mv	a0,a3
ffffffe0002012ac:	455010ef          	jal	ffffffe000202f00 <memcpy>
                   phdr->p_filesz);

            /* Convert ELF R/W/X flags to this kernel's PTE permission bits. */
            uint64_t perm = PTE_V | PTE_U;
ffffffe0002012b0:	01100793          	li	a5,17
ffffffe0002012b4:	fcf43823          	sd	a5,-48(s0)
            if (phdr->p_flags & PF_R) perm |= PTE_R;
ffffffe0002012b8:	fb043783          	ld	a5,-80(s0)
ffffffe0002012bc:	0047a783          	lw	a5,4(a5)
ffffffe0002012c0:	0047f793          	andi	a5,a5,4
ffffffe0002012c4:	0007879b          	sext.w	a5,a5
ffffffe0002012c8:	00078863          	beqz	a5,ffffffe0002012d8 <task_init+0x4b0>
ffffffe0002012cc:	fd043783          	ld	a5,-48(s0)
ffffffe0002012d0:	0027e793          	ori	a5,a5,2
ffffffe0002012d4:	fcf43823          	sd	a5,-48(s0)
            if (phdr->p_flags & PF_W) perm |= PTE_W;
ffffffe0002012d8:	fb043783          	ld	a5,-80(s0)
ffffffe0002012dc:	0047a783          	lw	a5,4(a5)
ffffffe0002012e0:	0027f793          	andi	a5,a5,2
ffffffe0002012e4:	0007879b          	sext.w	a5,a5
ffffffe0002012e8:	00078863          	beqz	a5,ffffffe0002012f8 <task_init+0x4d0>
ffffffe0002012ec:	fd043783          	ld	a5,-48(s0)
ffffffe0002012f0:	0047e793          	ori	a5,a5,4
ffffffe0002012f4:	fcf43823          	sd	a5,-48(s0)
            if (phdr->p_flags & PF_X) perm |= PTE_X;
ffffffe0002012f8:	fb043783          	ld	a5,-80(s0)
ffffffe0002012fc:	0047a783          	lw	a5,4(a5)
ffffffe000201300:	0017f793          	andi	a5,a5,1
ffffffe000201304:	0007879b          	sext.w	a5,a5
ffffffe000201308:	00078863          	beqz	a5,ffffffe000201318 <task_init+0x4f0>
ffffffe00020130c:	fd043783          	ld	a5,-48(s0)
ffffffe000201310:	0087e793          	ori	a5,a5,8
ffffffe000201314:	fcf43823          	sd	a5,-48(s0)

            create_mapping(task[i]->pgd,
ffffffe000201318:	00007717          	auipc	a4,0x7
ffffffe00020131c:	d1870713          	addi	a4,a4,-744 # ffffffe000208030 <task>
ffffffe000201320:	fdc42783          	lw	a5,-36(s0)
ffffffe000201324:	00379793          	slli	a5,a5,0x3
ffffffe000201328:	00f707b3          	add	a5,a4,a5
ffffffe00020132c:	0007b783          	ld	a5,0(a5)
ffffffe000201330:	0a87b503          	ld	a0,168(a5)
ffffffe000201334:	fb043783          	ld	a5,-80(s0)
ffffffe000201338:	0107b583          	ld	a1,16(a5)
                           phdr->p_vaddr,
                           VA2PA((uint64_t)seg_mem) + page_off,
ffffffe00020133c:	f9843703          	ld	a4,-104(s0)
ffffffe000201340:	fa843783          	ld	a5,-88(s0)
ffffffe000201344:	00f70733          	add	a4,a4,a5
            create_mapping(task[i]->pgd,
ffffffe000201348:	04100793          	li	a5,65
ffffffe00020134c:	01f79793          	slli	a5,a5,0x1f
ffffffe000201350:	00f70633          	add	a2,a4,a5
ffffffe000201354:	fb043783          	ld	a5,-80(s0)
ffffffe000201358:	0287b783          	ld	a5,40(a5)
ffffffe00020135c:	fd043703          	ld	a4,-48(s0)
ffffffe000201360:	00078693          	mv	a3,a5
ffffffe000201364:	061000ef          	jal	ffffffe000201bc4 <create_mapping>
ffffffe000201368:	0080006f          	j	ffffffe000201370 <task_init+0x548>
                continue;
ffffffe00020136c:	00000013          	nop
         for (int j = 0; j < ehdr->e_phnum; j++) {
ffffffe000201370:	fd842783          	lw	a5,-40(s0)
ffffffe000201374:	0017879b          	addiw	a5,a5,1
ffffffe000201378:	fcf42c23          	sw	a5,-40(s0)
ffffffe00020137c:	fc843783          	ld	a5,-56(s0)
ffffffe000201380:	0387d783          	lhu	a5,56(a5)
ffffffe000201384:	0007871b          	sext.w	a4,a5
ffffffe000201388:	fd842783          	lw	a5,-40(s0)
ffffffe00020138c:	0007879b          	sext.w	a5,a5
ffffffe000201390:	e2e7c6e3          	blt	a5,a4,ffffffe0002011bc <task_init+0x394>
                           phdr->p_memsz,
                           perm);
        }

        // Give each task a private user stack at the top of user space.
        void *user_stack = alloc_page();
ffffffe000201394:	dfcff0ef          	jal	ffffffe000200990 <alloc_page>
ffffffe000201398:	faa43c23          	sd	a0,-72(s0)
        if (user_stack == 0) {
ffffffe00020139c:	fb843783          	ld	a5,-72(s0)
ffffffe0002013a0:	00079a63          	bnez	a5,ffffffe0002013b4 <task_init+0x58c>
            printk("task_init: failed to allocate user stack\n");
ffffffe0002013a4:	00002517          	auipc	a0,0x2
ffffffe0002013a8:	db450513          	addi	a0,a0,-588 # ffffffe000203158 <_srodata+0x158>
ffffffe0002013ac:	1c5010ef          	jal	ffffffe000202d70 <printk>
            return;
ffffffe0002013b0:	0740006f          	j	ffffffe000201424 <task_init+0x5fc>
        }
        
        create_mapping(task[i]->pgd,
ffffffe0002013b4:	00007717          	auipc	a4,0x7
ffffffe0002013b8:	c7c70713          	addi	a4,a4,-900 # ffffffe000208030 <task>
ffffffe0002013bc:	fdc42783          	lw	a5,-36(s0)
ffffffe0002013c0:	00379793          	slli	a5,a5,0x3
ffffffe0002013c4:	00f707b3          	add	a5,a4,a5
ffffffe0002013c8:	0007b783          	ld	a5,0(a5)
ffffffe0002013cc:	0a87b503          	ld	a0,168(a5)
                       USER_END - PGSIZE,
                       VA2PA((uint64_t)user_stack),
ffffffe0002013d0:	fb843703          	ld	a4,-72(s0)
        create_mapping(task[i]->pgd,
ffffffe0002013d4:	04100793          	li	a5,65
ffffffe0002013d8:	01f79793          	slli	a5,a5,0x1f
ffffffe0002013dc:	00f707b3          	add	a5,a4,a5
ffffffe0002013e0:	01700713          	li	a4,23
ffffffe0002013e4:	000016b7          	lui	a3,0x1
ffffffe0002013e8:	00078613          	mv	a2,a5
ffffffe0002013ec:	040007b7          	lui	a5,0x4000
ffffffe0002013f0:	fff78793          	addi	a5,a5,-1 # 3ffffff <OPENSBI_SIZE+0x3dfffff>
ffffffe0002013f4:	00c79593          	slli	a1,a5,0xc
ffffffe0002013f8:	7cc000ef          	jal	ffffffe000201bc4 <create_mapping>
    for (int i = 1; i < NR_TASKS; i++) {
ffffffe0002013fc:	fdc42783          	lw	a5,-36(s0)
ffffffe000201400:	0017879b          	addiw	a5,a5,1
ffffffe000201404:	fcf42e23          	sw	a5,-36(s0)
ffffffe000201408:	fdc42783          	lw	a5,-36(s0)
ffffffe00020140c:	0007871b          	sext.w	a4,a5
ffffffe000201410:	00400793          	li	a5,4
ffffffe000201414:	b0e7dee3          	bge	a5,a4,ffffffe000200f30 <task_init+0x108>
                       PGSIZE,
                       PTE_V | PTE_R | PTE_W | PTE_U);

     }

    printk("...task_init done!\n");
ffffffe000201418:	00002517          	auipc	a0,0x2
ffffffe00020141c:	d7050513          	addi	a0,a0,-656 # ffffffe000203188 <_srodata+0x188>
ffffffe000201420:	151010ef          	jal	ffffffe000202d70 <printk>
}
ffffffe000201424:	06813083          	ld	ra,104(sp)
ffffffe000201428:	06013403          	ld	s0,96(sp)
ffffffe00020142c:	05813483          	ld	s1,88(sp)
ffffffe000201430:	07010113          	addi	sp,sp,112
ffffffe000201434:	00008067          	ret

ffffffe000201438 <dummy>:
int tasks_output_index = 0;
char expected_output[] = "2222222222111111133334222222222211111113";
#include "sbi.h"
#endif

void dummy() {
ffffffe000201438:	fd010113          	addi	sp,sp,-48
ffffffe00020143c:	02113423          	sd	ra,40(sp)
ffffffe000201440:	02813023          	sd	s0,32(sp)
ffffffe000201444:	03010413          	addi	s0,sp,48
    uint64_t MOD = 1000000007;
ffffffe000201448:	3b9ad7b7          	lui	a5,0x3b9ad
ffffffe00020144c:	a0778793          	addi	a5,a5,-1529 # 3b9aca07 <PHY_SIZE+0x339aca07>
ffffffe000201450:	fcf43c23          	sd	a5,-40(s0)
    uint64_t auto_inc_local_var = 0;
ffffffe000201454:	fe043423          	sd	zero,-24(s0)
    int last_counter = -1;
ffffffe000201458:	fff00793          	li	a5,-1
ffffffe00020145c:	fef42223          	sw	a5,-28(s0)
    while (1) {
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
ffffffe000201460:	fe442783          	lw	a5,-28(s0)
ffffffe000201464:	0007871b          	sext.w	a4,a5
ffffffe000201468:	fff00793          	li	a5,-1
ffffffe00020146c:	00f70e63          	beq	a4,a5,ffffffe000201488 <dummy+0x50>
ffffffe000201470:	00007797          	auipc	a5,0x7
ffffffe000201474:	ba078793          	addi	a5,a5,-1120 # ffffffe000208010 <current>
ffffffe000201478:	0007b783          	ld	a5,0(a5)
ffffffe00020147c:	0087b703          	ld	a4,8(a5)
ffffffe000201480:	fe442783          	lw	a5,-28(s0)
ffffffe000201484:	fcf70ee3          	beq	a4,a5,ffffffe000201460 <dummy+0x28>
ffffffe000201488:	00007797          	auipc	a5,0x7
ffffffe00020148c:	b8878793          	addi	a5,a5,-1144 # ffffffe000208010 <current>
ffffffe000201490:	0007b783          	ld	a5,0(a5)
ffffffe000201494:	0087b783          	ld	a5,8(a5)
ffffffe000201498:	fc0784e3          	beqz	a5,ffffffe000201460 <dummy+0x28>
            if (current->counter == 1) {
ffffffe00020149c:	00007797          	auipc	a5,0x7
ffffffe0002014a0:	b7478793          	addi	a5,a5,-1164 # ffffffe000208010 <current>
ffffffe0002014a4:	0007b783          	ld	a5,0(a5)
ffffffe0002014a8:	0087b703          	ld	a4,8(a5)
ffffffe0002014ac:	00100793          	li	a5,1
ffffffe0002014b0:	00f71e63          	bne	a4,a5,ffffffe0002014cc <dummy+0x94>
                --(current->counter);   // forced the counter to be zero if this thread is going to be scheduled
ffffffe0002014b4:	00007797          	auipc	a5,0x7
ffffffe0002014b8:	b5c78793          	addi	a5,a5,-1188 # ffffffe000208010 <current>
ffffffe0002014bc:	0007b783          	ld	a5,0(a5)
ffffffe0002014c0:	0087b703          	ld	a4,8(a5)
ffffffe0002014c4:	fff70713          	addi	a4,a4,-1
ffffffe0002014c8:	00e7b423          	sd	a4,8(a5)
            }                           // in case that the new counter is also 1, leading the information not printed.
            last_counter = current->counter;
ffffffe0002014cc:	00007797          	auipc	a5,0x7
ffffffe0002014d0:	b4478793          	addi	a5,a5,-1212 # ffffffe000208010 <current>
ffffffe0002014d4:	0007b783          	ld	a5,0(a5)
ffffffe0002014d8:	0087b783          	ld	a5,8(a5)
ffffffe0002014dc:	fef42223          	sw	a5,-28(s0)
            auto_inc_local_var = (auto_inc_local_var + 1) % MOD;
ffffffe0002014e0:	fe843783          	ld	a5,-24(s0)
ffffffe0002014e4:	00178713          	addi	a4,a5,1
ffffffe0002014e8:	fd843783          	ld	a5,-40(s0)
ffffffe0002014ec:	02f777b3          	remu	a5,a4,a5
ffffffe0002014f0:	fef43423          	sd	a5,-24(s0)
            printk("[PID = %d] is running. auto_inc_local_var = %d\n", current->pid, auto_inc_local_var);
ffffffe0002014f4:	00007797          	auipc	a5,0x7
ffffffe0002014f8:	b1c78793          	addi	a5,a5,-1252 # ffffffe000208010 <current>
ffffffe0002014fc:	0007b783          	ld	a5,0(a5)
ffffffe000201500:	0187b783          	ld	a5,24(a5)
ffffffe000201504:	fe843603          	ld	a2,-24(s0)
ffffffe000201508:	00078593          	mv	a1,a5
ffffffe00020150c:	00002517          	auipc	a0,0x2
ffffffe000201510:	c9450513          	addi	a0,a0,-876 # ffffffe0002031a0 <_srodata+0x1a0>
ffffffe000201514:	05d010ef          	jal	ffffffe000202d70 <printk>
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
ffffffe000201518:	f49ff06f          	j	ffffffe000201460 <dummy+0x28>

ffffffe00020151c <sbi_ecall>:
    uint64_t arg1,
    uint64_t arg2,
    uint64_t arg3,
    uint64_t arg4,
    uint64_t arg5
) {
ffffffe00020151c:	f9010113          	addi	sp,sp,-112
ffffffe000201520:	06813423          	sd	s0,104(sp)
ffffffe000201524:	07010413          	addi	s0,sp,112
ffffffe000201528:	fca43423          	sd	a0,-56(s0)
ffffffe00020152c:	fcb43023          	sd	a1,-64(s0)
ffffffe000201530:	fac43c23          	sd	a2,-72(s0)
ffffffe000201534:	fad43823          	sd	a3,-80(s0)
ffffffe000201538:	fae43423          	sd	a4,-88(s0)
ffffffe00020153c:	faf43023          	sd	a5,-96(s0)
ffffffe000201540:	f9043c23          	sd	a6,-104(s0)
ffffffe000201544:	f9143823          	sd	a7,-112(s0)
    register uint64_t a0 asm("a0") = arg0;
ffffffe000201548:	fb843503          	ld	a0,-72(s0)
    register uint64_t a1 asm("a1") = arg1;
ffffffe00020154c:	fb043583          	ld	a1,-80(s0)
    register uint64_t a2 asm("a2") = arg2;
ffffffe000201550:	fa843603          	ld	a2,-88(s0)
    register uint64_t a3 asm("a3") = arg3;
ffffffe000201554:	fa043683          	ld	a3,-96(s0)
    register uint64_t a4 asm("a4") = arg4;
ffffffe000201558:	f9843703          	ld	a4,-104(s0)
    register uint64_t a5 asm("a5") = arg5;
ffffffe00020155c:	f9043783          	ld	a5,-112(s0)
    register uint64_t a6 asm("a6") = fid;
ffffffe000201560:	fc043803          	ld	a6,-64(s0)
    register uint64_t a7 asm("a7") = eid;
ffffffe000201564:	fc843883          	ld	a7,-56(s0)

    asm volatile (
ffffffe000201568:	00000073          	ecall
        : "r"(a2), "r"(a3), "r"(a4), "r"(a5),
          "r"(a6), "r"(a7)
        : "memory"
    );

    struct sbiret ret = {
ffffffe00020156c:	00050793          	mv	a5,a0
ffffffe000201570:	fcf43823          	sd	a5,-48(s0)
ffffffe000201574:	00058793          	mv	a5,a1
ffffffe000201578:	fcf43c23          	sd	a5,-40(s0)
        .error = a0,
        .value = a1
    };

    return ret;
ffffffe00020157c:	fd043783          	ld	a5,-48(s0)
ffffffe000201580:	fef43023          	sd	a5,-32(s0)
ffffffe000201584:	fd843783          	ld	a5,-40(s0)
ffffffe000201588:	fef43423          	sd	a5,-24(s0)
ffffffe00020158c:	fe043703          	ld	a4,-32(s0)
ffffffe000201590:	fe843783          	ld	a5,-24(s0)
ffffffe000201594:	00070313          	mv	t1,a4
ffffffe000201598:	00078393          	mv	t2,a5
ffffffe00020159c:	00030713          	mv	a4,t1
ffffffe0002015a0:	00038793          	mv	a5,t2
}
ffffffe0002015a4:	00070513          	mv	a0,a4
ffffffe0002015a8:	00078593          	mv	a1,a5
ffffffe0002015ac:	06813403          	ld	s0,104(sp)
ffffffe0002015b0:	07010113          	addi	sp,sp,112
ffffffe0002015b4:	00008067          	ret

ffffffe0002015b8 <sbi_debug_console_write_byte>:

struct sbiret sbi_debug_console_write_byte(uint8_t byte) {
ffffffe0002015b8:	fc010113          	addi	sp,sp,-64
ffffffe0002015bc:	02113c23          	sd	ra,56(sp)
ffffffe0002015c0:	02813823          	sd	s0,48(sp)
ffffffe0002015c4:	03213423          	sd	s2,40(sp)
ffffffe0002015c8:	03313023          	sd	s3,32(sp)
ffffffe0002015cc:	04010413          	addi	s0,sp,64
ffffffe0002015d0:	00050793          	mv	a5,a0
ffffffe0002015d4:	fcf407a3          	sb	a5,-49(s0)
    return sbi_ecall(
ffffffe0002015d8:	fcf44603          	lbu	a2,-49(s0)
ffffffe0002015dc:	00000893          	li	a7,0
ffffffe0002015e0:	00000813          	li	a6,0
ffffffe0002015e4:	00000793          	li	a5,0
ffffffe0002015e8:	00000713          	li	a4,0
ffffffe0002015ec:	00000693          	li	a3,0
ffffffe0002015f0:	00200593          	li	a1,2
ffffffe0002015f4:	44424537          	lui	a0,0x44424
ffffffe0002015f8:	34e50513          	addi	a0,a0,846 # 4442434e <PHY_SIZE+0x3c42434e>
ffffffe0002015fc:	f21ff0ef          	jal	ffffffe00020151c <sbi_ecall>
ffffffe000201600:	00050713          	mv	a4,a0
ffffffe000201604:	00058793          	mv	a5,a1
ffffffe000201608:	fce43823          	sd	a4,-48(s0)
ffffffe00020160c:	fcf43c23          	sd	a5,-40(s0)
ffffffe000201610:	fd043703          	ld	a4,-48(s0)
ffffffe000201614:	fd843783          	ld	a5,-40(s0)
ffffffe000201618:	00070913          	mv	s2,a4
ffffffe00020161c:	00078993          	mv	s3,a5
ffffffe000201620:	00090713          	mv	a4,s2
ffffffe000201624:	00098793          	mv	a5,s3
        0x4442434E,   // Debug Console Extension
        0x2,          // Write Byte
        byte,
        0, 0, 0, 0, 0
    );
}
ffffffe000201628:	00070513          	mv	a0,a4
ffffffe00020162c:	00078593          	mv	a1,a5
ffffffe000201630:	03813083          	ld	ra,56(sp)
ffffffe000201634:	03013403          	ld	s0,48(sp)
ffffffe000201638:	02813903          	ld	s2,40(sp)
ffffffe00020163c:	02013983          	ld	s3,32(sp)
ffffffe000201640:	04010113          	addi	sp,sp,64
ffffffe000201644:	00008067          	ret

ffffffe000201648 <sbi_system_reset>:

struct sbiret sbi_system_reset(
    uint32_t reset_type,
    uint32_t reset_reason
) {
ffffffe000201648:	fc010113          	addi	sp,sp,-64
ffffffe00020164c:	02113c23          	sd	ra,56(sp)
ffffffe000201650:	02813823          	sd	s0,48(sp)
ffffffe000201654:	03213423          	sd	s2,40(sp)
ffffffe000201658:	03313023          	sd	s3,32(sp)
ffffffe00020165c:	04010413          	addi	s0,sp,64
ffffffe000201660:	00050793          	mv	a5,a0
ffffffe000201664:	00058713          	mv	a4,a1
ffffffe000201668:	fcf42623          	sw	a5,-52(s0)
ffffffe00020166c:	00070793          	mv	a5,a4
ffffffe000201670:	fcf42423          	sw	a5,-56(s0)
    return sbi_ecall(
ffffffe000201674:	fcc46603          	lwu	a2,-52(s0)
ffffffe000201678:	fc846683          	lwu	a3,-56(s0)
ffffffe00020167c:	00000893          	li	a7,0
ffffffe000201680:	00000813          	li	a6,0
ffffffe000201684:	00000793          	li	a5,0
ffffffe000201688:	00000713          	li	a4,0
ffffffe00020168c:	00000593          	li	a1,0
ffffffe000201690:	53525537          	lui	a0,0x53525
ffffffe000201694:	35450513          	addi	a0,a0,852 # 53525354 <PHY_SIZE+0x4b525354>
ffffffe000201698:	e85ff0ef          	jal	ffffffe00020151c <sbi_ecall>
ffffffe00020169c:	00050713          	mv	a4,a0
ffffffe0002016a0:	00058793          	mv	a5,a1
ffffffe0002016a4:	fce43823          	sd	a4,-48(s0)
ffffffe0002016a8:	fcf43c23          	sd	a5,-40(s0)
ffffffe0002016ac:	fd043703          	ld	a4,-48(s0)
ffffffe0002016b0:	fd843783          	ld	a5,-40(s0)
ffffffe0002016b4:	00070913          	mv	s2,a4
ffffffe0002016b8:	00078993          	mv	s3,a5
ffffffe0002016bc:	00090713          	mv	a4,s2
ffffffe0002016c0:	00098793          	mv	a5,s3
        0x0,          // System Reset function
        reset_type,
        reset_reason,
        0, 0, 0, 0
    );
}
ffffffe0002016c4:	00070513          	mv	a0,a4
ffffffe0002016c8:	00078593          	mv	a1,a5
ffffffe0002016cc:	03813083          	ld	ra,56(sp)
ffffffe0002016d0:	03013403          	ld	s0,48(sp)
ffffffe0002016d4:	02813903          	ld	s2,40(sp)
ffffffe0002016d8:	02013983          	ld	s3,32(sp)
ffffffe0002016dc:	04010113          	addi	sp,sp,64
ffffffe0002016e0:	00008067          	ret

ffffffe0002016e4 <sbi_set_timer>:

struct sbiret sbi_set_timer(uint64_t stime_value) {
ffffffe0002016e4:	fc010113          	addi	sp,sp,-64
ffffffe0002016e8:	02113c23          	sd	ra,56(sp)
ffffffe0002016ec:	02813823          	sd	s0,48(sp)
ffffffe0002016f0:	03213423          	sd	s2,40(sp)
ffffffe0002016f4:	03313023          	sd	s3,32(sp)
ffffffe0002016f8:	04010413          	addi	s0,sp,64
ffffffe0002016fc:	fca43423          	sd	a0,-56(s0)
    return sbi_ecall(
ffffffe000201700:	00000893          	li	a7,0
ffffffe000201704:	00000813          	li	a6,0
ffffffe000201708:	00000793          	li	a5,0
ffffffe00020170c:	00000713          	li	a4,0
ffffffe000201710:	00000693          	li	a3,0
ffffffe000201714:	fc843603          	ld	a2,-56(s0)
ffffffe000201718:	00000593          	li	a1,0
ffffffe00020171c:	54495537          	lui	a0,0x54495
ffffffe000201720:	d4550513          	addi	a0,a0,-699 # 54494d45 <PHY_SIZE+0x4c494d45>
ffffffe000201724:	df9ff0ef          	jal	ffffffe00020151c <sbi_ecall>
ffffffe000201728:	00050713          	mv	a4,a0
ffffffe00020172c:	00058793          	mv	a5,a1
ffffffe000201730:	fce43823          	sd	a4,-48(s0)
ffffffe000201734:	fcf43c23          	sd	a5,-40(s0)
ffffffe000201738:	fd043703          	ld	a4,-48(s0)
ffffffe00020173c:	fd843783          	ld	a5,-40(s0)
ffffffe000201740:	00070913          	mv	s2,a4
ffffffe000201744:	00078993          	mv	s3,a5
ffffffe000201748:	00090713          	mv	a4,s2
ffffffe00020174c:	00098793          	mv	a5,s3
        0x54494D45,
        0,
        stime_value,
        0, 0, 0, 0, 0
        );
}
ffffffe000201750:	00070513          	mv	a0,a4
ffffffe000201754:	00078593          	mv	a1,a5
ffffffe000201758:	03813083          	ld	ra,56(sp)
ffffffe00020175c:	03013403          	ld	s0,48(sp)
ffffffe000201760:	02813903          	ld	s2,40(sp)
ffffffe000201764:	02013983          	ld	s3,32(sp)
ffffffe000201768:	04010113          	addi	sp,sp,64
ffffffe00020176c:	00008067          	ret

ffffffe000201770 <sys_write>:
#include "syscall.h"
#include "printk.h"
#include "proc.h"

int64_t sys_write(unsigned int fd, const char *buf, size_t count)
{
ffffffe000201770:	fc010113          	addi	sp,sp,-64
ffffffe000201774:	02113c23          	sd	ra,56(sp)
ffffffe000201778:	02813823          	sd	s0,48(sp)
ffffffe00020177c:	04010413          	addi	s0,sp,64
ffffffe000201780:	00050793          	mv	a5,a0
ffffffe000201784:	fcb43823          	sd	a1,-48(s0)
ffffffe000201788:	fcc43423          	sd	a2,-56(s0)
ffffffe00020178c:	fcf42e23          	sw	a5,-36(s0)
    if (fd != 1 || (buf == NULL && count != 0)) {
ffffffe000201790:	fdc42783          	lw	a5,-36(s0)
ffffffe000201794:	0007871b          	sext.w	a4,a5
ffffffe000201798:	00100793          	li	a5,1
ffffffe00020179c:	00f71a63          	bne	a4,a5,ffffffe0002017b0 <sys_write+0x40>
ffffffe0002017a0:	fd043783          	ld	a5,-48(s0)
ffffffe0002017a4:	00079a63          	bnez	a5,ffffffe0002017b8 <sys_write+0x48>
ffffffe0002017a8:	fc843783          	ld	a5,-56(s0)
ffffffe0002017ac:	00078663          	beqz	a5,ffffffe0002017b8 <sys_write+0x48>
        return -1;
ffffffe0002017b0:	fff00793          	li	a5,-1
ffffffe0002017b4:	04c0006f          	j	ffffffe000201800 <sys_write+0x90>
    }

    for (size_t i = 0; i < count; i++) {
ffffffe0002017b8:	fe043423          	sd	zero,-24(s0)
ffffffe0002017bc:	0340006f          	j	ffffffe0002017f0 <sys_write+0x80>
        printk("%c", buf[i]);
ffffffe0002017c0:	fd043703          	ld	a4,-48(s0)
ffffffe0002017c4:	fe843783          	ld	a5,-24(s0)
ffffffe0002017c8:	00f707b3          	add	a5,a4,a5
ffffffe0002017cc:	0007c783          	lbu	a5,0(a5)
ffffffe0002017d0:	0007879b          	sext.w	a5,a5
ffffffe0002017d4:	00078593          	mv	a1,a5
ffffffe0002017d8:	00002517          	auipc	a0,0x2
ffffffe0002017dc:	9f850513          	addi	a0,a0,-1544 # ffffffe0002031d0 <_srodata+0x1d0>
ffffffe0002017e0:	590010ef          	jal	ffffffe000202d70 <printk>
    for (size_t i = 0; i < count; i++) {
ffffffe0002017e4:	fe843783          	ld	a5,-24(s0)
ffffffe0002017e8:	00178793          	addi	a5,a5,1
ffffffe0002017ec:	fef43423          	sd	a5,-24(s0)
ffffffe0002017f0:	fe843703          	ld	a4,-24(s0)
ffffffe0002017f4:	fc843783          	ld	a5,-56(s0)
ffffffe0002017f8:	fcf764e3          	bltu	a4,a5,ffffffe0002017c0 <sys_write+0x50>
    }

    return (int64_t)count;
ffffffe0002017fc:	fc843783          	ld	a5,-56(s0)
}
ffffffe000201800:	00078513          	mv	a0,a5
ffffffe000201804:	03813083          	ld	ra,56(sp)
ffffffe000201808:	03013403          	ld	s0,48(sp)
ffffffe00020180c:	04010113          	addi	sp,sp,64
ffffffe000201810:	00008067          	ret

ffffffe000201814 <sys_getpid>:

int64_t sys_getpid(void)
{
ffffffe000201814:	ff010113          	addi	sp,sp,-16
ffffffe000201818:	00813423          	sd	s0,8(sp)
ffffffe00020181c:	01010413          	addi	s0,sp,16
    return (int64_t)current->pid;
ffffffe000201820:	00006797          	auipc	a5,0x6
ffffffe000201824:	7f078793          	addi	a5,a5,2032 # ffffffe000208010 <current>
ffffffe000201828:	0007b783          	ld	a5,0(a5)
ffffffe00020182c:	0187b783          	ld	a5,24(a5)
}
ffffffe000201830:	00078513          	mv	a0,a5
ffffffe000201834:	00813403          	ld	s0,8(sp)
ffffffe000201838:	01010113          	addi	sp,sp,16
ffffffe00020183c:	00008067          	ret

ffffffe000201840 <trap_handler>:
     uint64_t sstatus;
};

void clock_set_next_event(void);

void trap_handler(uint64_t scause, uint64_t sepc, struct pt_regs *regs) {
ffffffe000201840:	fb010113          	addi	sp,sp,-80
ffffffe000201844:	04113423          	sd	ra,72(sp)
ffffffe000201848:	04813023          	sd	s0,64(sp)
ffffffe00020184c:	05010413          	addi	s0,sp,80
ffffffe000201850:	fca43423          	sd	a0,-56(s0)
ffffffe000201854:	fcb43023          	sd	a1,-64(s0)
ffffffe000201858:	fac43c23          	sd	a2,-72(s0)
    uint64_t is_interrupt = scause >> 63;
ffffffe00020185c:	fc843783          	ld	a5,-56(s0)
ffffffe000201860:	03f7d793          	srli	a5,a5,0x3f
ffffffe000201864:	fef43423          	sd	a5,-24(s0)
    uint64_t cause = scause & 0x7fffffffffffffffUL;
ffffffe000201868:	fc843703          	ld	a4,-56(s0)
ffffffe00020186c:	fff00793          	li	a5,-1
ffffffe000201870:	0017d793          	srli	a5,a5,0x1
ffffffe000201874:	00f777b3          	and	a5,a4,a5
ffffffe000201878:	fef43023          	sd	a5,-32(s0)
   
    if (is_interrupt) {
ffffffe00020187c:	fe843783          	ld	a5,-24(s0)
ffffffe000201880:	02078a63          	beqz	a5,ffffffe0002018b4 <trap_handler+0x74>
        if (cause == 5) {  // Supervisor timer interrupt
ffffffe000201884:	fe043703          	ld	a4,-32(s0)
ffffffe000201888:	00500793          	li	a5,5
ffffffe00020188c:	00f71863          	bne	a4,a5,ffffffe00020189c <trap_handler+0x5c>
            clock_set_next_event();
ffffffe000201890:	a9dfe0ef          	jal	ffffffe00020032c <clock_set_next_event>
            do_timer();
ffffffe000201894:	c34ff0ef          	jal	ffffffe000200cc8 <do_timer>
        } else {
            printk("Unexpected interrupt: scause = %lx, sepc = %lx\n",
                   scause, sepc);
        }
        return;
ffffffe000201898:	1100006f          	j	ffffffe0002019a8 <trap_handler+0x168>
            printk("Unexpected interrupt: scause = %lx, sepc = %lx\n",
ffffffe00020189c:	fc043603          	ld	a2,-64(s0)
ffffffe0002018a0:	fc843583          	ld	a1,-56(s0)
ffffffe0002018a4:	00002517          	auipc	a0,0x2
ffffffe0002018a8:	93450513          	addi	a0,a0,-1740 # ffffffe0002031d8 <_srodata+0x1d8>
ffffffe0002018ac:	4c4010ef          	jal	ffffffe000202d70 <printk>
        return;
ffffffe0002018b0:	0f80006f          	j	ffffffe0002019a8 <trap_handler+0x168>
    }

    if (cause == 8) {      // Environment call from U-Mode
ffffffe0002018b4:	fe043703          	ld	a4,-32(s0)
ffffffe0002018b8:	00800793          	li	a5,8
ffffffe0002018bc:	0cf71463          	bne	a4,a5,ffffffe000201984 <trap_handler+0x144>
        regs->sepc = sepc;
ffffffe0002018c0:	fb843783          	ld	a5,-72(s0)
ffffffe0002018c4:	fc043703          	ld	a4,-64(s0)
ffffffe0002018c8:	10e7b023          	sd	a4,256(a5)

        switch (regs->x[17]) {  // a7: syscall number
ffffffe0002018cc:	fb843783          	ld	a5,-72(s0)
ffffffe0002018d0:	0887b783          	ld	a5,136(a5)
ffffffe0002018d4:	04000713          	li	a4,64
ffffffe0002018d8:	00e78863          	beq	a5,a4,ffffffe0002018e8 <trap_handler+0xa8>
ffffffe0002018dc:	0ac00713          	li	a4,172
ffffffe0002018e0:	04e78663          	beq	a5,a4,ffffffe00020192c <trap_handler+0xec>
ffffffe0002018e4:	0600006f          	j	ffffffe000201944 <trap_handler+0x104>
        case 64:             // SYS_WRITE
            regs->x[10] = sys_write(
                (unsigned int)regs->x[10],       // a0: fd
ffffffe0002018e8:	fb843783          	ld	a5,-72(s0)
ffffffe0002018ec:	0507b783          	ld	a5,80(a5)
            regs->x[10] = sys_write(
ffffffe0002018f0:	0007871b          	sext.w	a4,a5
                (const char *)regs->x[11],       // a1: buf
ffffffe0002018f4:	fb843783          	ld	a5,-72(s0)
ffffffe0002018f8:	0587b783          	ld	a5,88(a5)
            regs->x[10] = sys_write(
ffffffe0002018fc:	00078693          	mv	a3,a5
                (size_t)regs->x[12]              // a2: count
ffffffe000201900:	fb843783          	ld	a5,-72(s0)
ffffffe000201904:	0607b783          	ld	a5,96(a5)
            regs->x[10] = sys_write(
ffffffe000201908:	00078613          	mv	a2,a5
ffffffe00020190c:	00068593          	mv	a1,a3
ffffffe000201910:	00070513          	mv	a0,a4
ffffffe000201914:	e5dff0ef          	jal	ffffffe000201770 <sys_write>
ffffffe000201918:	00050793          	mv	a5,a0
ffffffe00020191c:	00078713          	mv	a4,a5
ffffffe000201920:	fb843783          	ld	a5,-72(s0)
ffffffe000201924:	04e7b823          	sd	a4,80(a5)
            );
            break;
ffffffe000201928:	0440006f          	j	ffffffe00020196c <trap_handler+0x12c>

        case 172:            // SYS_GETPID
            regs->x[10] = sys_getpid();          // return value in a0
ffffffe00020192c:	ee9ff0ef          	jal	ffffffe000201814 <sys_getpid>
ffffffe000201930:	00050793          	mv	a5,a0
ffffffe000201934:	00078713          	mv	a4,a5
ffffffe000201938:	fb843783          	ld	a5,-72(s0)
ffffffe00020193c:	04e7b823          	sd	a4,80(a5)
            break;
ffffffe000201940:	02c0006f          	j	ffffffe00020196c <trap_handler+0x12c>

        default:
            printk("Unknown syscall: %lu\n", regs->x[17]);
ffffffe000201944:	fb843783          	ld	a5,-72(s0)
ffffffe000201948:	0887b783          	ld	a5,136(a5)
ffffffe00020194c:	00078593          	mv	a1,a5
ffffffe000201950:	00002517          	auipc	a0,0x2
ffffffe000201954:	8b850513          	addi	a0,a0,-1864 # ffffffe000203208 <_srodata+0x208>
ffffffe000201958:	418010ef          	jal	ffffffe000202d70 <printk>
            regs->x[10] = (uint64_t)-1;
ffffffe00020195c:	fb843783          	ld	a5,-72(s0)
ffffffe000201960:	fff00713          	li	a4,-1
ffffffe000201964:	04e7b823          	sd	a4,80(a5)
            break;
ffffffe000201968:	00000013          	nop
        }

        regs->sepc += 4;     // skip the ecall instruction
ffffffe00020196c:	fb843783          	ld	a5,-72(s0)
ffffffe000201970:	1007b783          	ld	a5,256(a5)
ffffffe000201974:	00478713          	addi	a4,a5,4
ffffffe000201978:	fb843783          	ld	a5,-72(s0)
ffffffe00020197c:	10e7b023          	sd	a4,256(a5)
        return;
ffffffe000201980:	0280006f          	j	ffffffe0002019a8 <trap_handler+0x168>
    }
    uint64_t stval;
    asm volatile("csrr %0, stval" : "=r"(stval));
ffffffe000201984:	143027f3          	csrr	a5,stval
ffffffe000201988:	fcf43c23          	sd	a5,-40(s0)
    printk("Unexpected trap: scause = %lx, sepc = %lx\n", scause, sepc);
ffffffe00020198c:	fc043603          	ld	a2,-64(s0)
ffffffe000201990:	fc843583          	ld	a1,-56(s0)
ffffffe000201994:	00002517          	auipc	a0,0x2
ffffffe000201998:	88c50513          	addi	a0,a0,-1908 # ffffffe000203220 <_srodata+0x220>
ffffffe00020199c:	3d4010ef          	jal	ffffffe000202d70 <printk>
    while (1) { }
ffffffe0002019a0:	00000013          	nop
ffffffe0002019a4:	ffdff06f          	j	ffffffe0002019a0 <trap_handler+0x160>
}
ffffffe0002019a8:	04813083          	ld	ra,72(sp)
ffffffe0002019ac:	04013403          	ld	s0,64(sp)
ffffffe0002019b0:	05010113          	addi	sp,sp,80
ffffffe0002019b4:	00008067          	ret

ffffffe0002019b8 <setup_vm>:
extern char _stext[], _etext[], _srodata[], _erodata[];

#define EARLY_PERM (PTE_V | PTE_R | PTE_W | PTE_X)
#define EARLY_PAGE (1UL << 30) // 1GiB

void setup_vm() {
ffffffe0002019b8:	fc010113          	addi	sp,sp,-64
ffffffe0002019bc:	02113c23          	sd	ra,56(sp)
ffffffe0002019c0:	02813823          	sd	s0,48(sp)
ffffffe0002019c4:	04010413          	addi	s0,sp,64
     *     so we only use the root page table, with each root entry corresponding to a 1 GiB region.
     * 3. Set the Page Table Entry permission bits V | R | W | X to 1.
    **/

    //Clear all root page-table entries
    memset(early_pgtbl, 0, sizeof(early_pgtbl));
ffffffe0002019c8:	00001637          	lui	a2,0x1
ffffffe0002019cc:	00000593          	li	a1,0
ffffffe0002019d0:	00007517          	auipc	a0,0x7
ffffffe0002019d4:	63050513          	addi	a0,a0,1584 # ffffffe000209000 <early_pgtbl>
ffffffe0002019d8:	4b8010ef          	jal	ffffffe000202e90 <memset>

    //Map the 1 Gib region starting at  0x80000000 with identity mapping.
    uint64_t pa = PHY_START;
ffffffe0002019dc:	00100793          	li	a5,1
ffffffe0002019e0:	01f79793          	slli	a5,a5,0x1f
ffffffe0002019e4:	fef43423          	sd	a5,-24(s0)
    uint64_t identity_va = PHY_START;
ffffffe0002019e8:	00100793          	li	a5,1
ffffffe0002019ec:	01f79793          	slli	a5,a5,0x1f
ffffffe0002019f0:	fef43023          	sd	a5,-32(s0)
    uint64_t identity_index = (identity_va >> 30) & 0x1ff;
ffffffe0002019f4:	fe043783          	ld	a5,-32(s0)
ffffffe0002019f8:	01e7d793          	srli	a5,a5,0x1e
ffffffe0002019fc:	1ff7f793          	andi	a5,a5,511
ffffffe000201a00:	fcf43c23          	sd	a5,-40(s0)

    //Map it to the kernel's high virtual address region
    uint64_t direct_va = VM_START;
ffffffe000201a04:	fff00793          	li	a5,-1
ffffffe000201a08:	02579793          	slli	a5,a5,0x25
ffffffe000201a0c:	fcf43823          	sd	a5,-48(s0)
    uint64_t direct_index = (direct_va >> 30) & 0x1ff;
ffffffe000201a10:	fd043783          	ld	a5,-48(s0)
ffffffe000201a14:	01e7d793          	srli	a5,a5,0x1e
ffffffe000201a18:	1ff7f793          	andi	a5,a5,511
ffffffe000201a1c:	fcf43423          	sd	a5,-56(s0)

   //For 1 Gib leaf entry, physical base address goes in PPN[2]
    uint64_t pte = ((pa >> 12) << 10) | EARLY_PERM;
ffffffe000201a20:	fe843783          	ld	a5,-24(s0)
ffffffe000201a24:	00c7d793          	srli	a5,a5,0xc
ffffffe000201a28:	00a79793          	slli	a5,a5,0xa
ffffffe000201a2c:	00f7e793          	ori	a5,a5,15
ffffffe000201a30:	fcf43023          	sd	a5,-64(s0)

   // early_pgtbl[identity_index] = pte;
    early_pgtbl[direct_index] = pte;
ffffffe000201a34:	00007717          	auipc	a4,0x7
ffffffe000201a38:	5cc70713          	addi	a4,a4,1484 # ffffffe000209000 <early_pgtbl>
ffffffe000201a3c:	fc843783          	ld	a5,-56(s0)
ffffffe000201a40:	00379793          	slli	a5,a5,0x3
ffffffe000201a44:	00f707b3          	add	a5,a4,a5
ffffffe000201a48:	fc043703          	ld	a4,-64(s0)
ffffffe000201a4c:	00e7b023          	sd	a4,0(a5)
}
ffffffe000201a50:	00000013          	nop
ffffffe000201a54:	03813083          	ld	ra,56(sp)
ffffffe000201a58:	03013403          	ld	s0,48(sp)
ffffffe000201a5c:	04010113          	addi	sp,sp,64
ffffffe000201a60:	00008067          	ret

ffffffe000201a64 <setup_vm_final>:

void setup_vm_final() {
ffffffe000201a64:	fc010113          	addi	sp,sp,-64
ffffffe000201a68:	02113c23          	sd	ra,56(sp)
ffffffe000201a6c:	02813823          	sd	s0,48(sp)
ffffffe000201a70:	04010413          	addi	s0,sp,64
    memset(swapper_pg_dir, 0x0, PGSIZE);
ffffffe000201a74:	00001637          	lui	a2,0x1
ffffffe000201a78:	00000593          	li	a1,0
ffffffe000201a7c:	00008517          	auipc	a0,0x8
ffffffe000201a80:	58450513          	addi	a0,a0,1412 # ffffffe00020a000 <swapper_pg_dir>
ffffffe000201a84:	40c010ef          	jal	ffffffe000202e90 <memset>

    // No OpenSBI mapping required

    // mapping kernel text X|-|R|V
    create_mapping(swapper_pg_dir,
ffffffe000201a88:	ffffe597          	auipc	a1,0xffffe
ffffffe000201a8c:	57858593          	addi	a1,a1,1400 # ffffffe000200000 <_skernel>
                   (uint64_t)_stext,
                   PHY_START + ((uint64_t)_stext - VM_START),
ffffffe000201a90:	ffffe717          	auipc	a4,0xffffe
ffffffe000201a94:	57070713          	addi	a4,a4,1392 # ffffffe000200000 <_skernel>
    create_mapping(swapper_pg_dir,
ffffffe000201a98:	04100793          	li	a5,65
ffffffe000201a9c:	01f79793          	slli	a5,a5,0x1f
ffffffe000201aa0:	00f70633          	add	a2,a4,a5
                   (uint64_t)_etext - (uint64_t)_stext,
ffffffe000201aa4:	00001717          	auipc	a4,0x1
ffffffe000201aa8:	4d870713          	addi	a4,a4,1240 # ffffffe000202f7c <_etext>
ffffffe000201aac:	ffffe797          	auipc	a5,0xffffe
ffffffe000201ab0:	55478793          	addi	a5,a5,1364 # ffffffe000200000 <_skernel>
    create_mapping(swapper_pg_dir,
ffffffe000201ab4:	40f707b3          	sub	a5,a4,a5
ffffffe000201ab8:	00b00713          	li	a4,11
ffffffe000201abc:	00078693          	mv	a3,a5
ffffffe000201ac0:	00008517          	auipc	a0,0x8
ffffffe000201ac4:	54050513          	addi	a0,a0,1344 # ffffffe00020a000 <swapper_pg_dir>
ffffffe000201ac8:	0fc000ef          	jal	ffffffe000201bc4 <create_mapping>
                   PTE_V | PTE_R | PTE_X);

    // mapping kernel rodata -|-|R|V
    create_mapping(swapper_pg_dir,
ffffffe000201acc:	00001597          	auipc	a1,0x1
ffffffe000201ad0:	53458593          	addi	a1,a1,1332 # ffffffe000203000 <_srodata>
                   (uint64_t)_srodata,
                   PHY_START + ((uint64_t)_srodata - VM_START),
ffffffe000201ad4:	00001717          	auipc	a4,0x1
ffffffe000201ad8:	52c70713          	addi	a4,a4,1324 # ffffffe000203000 <_srodata>
    create_mapping(swapper_pg_dir,
ffffffe000201adc:	04100793          	li	a5,65
ffffffe000201ae0:	01f79793          	slli	a5,a5,0x1f
ffffffe000201ae4:	00f70633          	add	a2,a4,a5
                   (uint64_t)_erodata - (uint64_t)_srodata,
ffffffe000201ae8:	00002717          	auipc	a4,0x2
ffffffe000201aec:	84070713          	addi	a4,a4,-1984 # ffffffe000203328 <_erodata>
ffffffe000201af0:	00001797          	auipc	a5,0x1
ffffffe000201af4:	51078793          	addi	a5,a5,1296 # ffffffe000203000 <_srodata>
    create_mapping(swapper_pg_dir,
ffffffe000201af8:	40f707b3          	sub	a5,a4,a5
ffffffe000201afc:	00300713          	li	a4,3
ffffffe000201b00:	00078693          	mv	a3,a5
ffffffe000201b04:	00008517          	auipc	a0,0x8
ffffffe000201b08:	4fc50513          	addi	a0,a0,1276 # ffffffe00020a000 <swapper_pg_dir>
ffffffe000201b0c:	0b8000ef          	jal	ffffffe000201bc4 <create_mapping>
                   PTE_V | PTE_R);
    
    // mapping other memory -|W|R|V
    uint64_t rw_start = PGROUNDUP((uint64_t)_erodata);
ffffffe000201b10:	00002717          	auipc	a4,0x2
ffffffe000201b14:	81870713          	addi	a4,a4,-2024 # ffffffe000203328 <_erodata>
ffffffe000201b18:	000017b7          	lui	a5,0x1
ffffffe000201b1c:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe000201b20:	00f70733          	add	a4,a4,a5
ffffffe000201b24:	fffff7b7          	lui	a5,0xfffff
ffffffe000201b28:	00f777b3          	and	a5,a4,a5
ffffffe000201b2c:	fef43423          	sd	a5,-24(s0)
    uint64_t rw_pa = rw_start - PA2VA_OFFSET;
ffffffe000201b30:	fe843703          	ld	a4,-24(s0)
ffffffe000201b34:	04100793          	li	a5,65
ffffffe000201b38:	01f79793          	slli	a5,a5,0x1f
ffffffe000201b3c:	00f707b3          	add	a5,a4,a5
ffffffe000201b40:	fef43023          	sd	a5,-32(s0)
    uint64_t rw_size = (PHY_END + PA2VA_OFFSET) - rw_start;
ffffffe000201b44:	c0100793          	li	a5,-1023
ffffffe000201b48:	01b79713          	slli	a4,a5,0x1b
ffffffe000201b4c:	fe843783          	ld	a5,-24(s0)
ffffffe000201b50:	40f707b3          	sub	a5,a4,a5
ffffffe000201b54:	fcf43c23          	sd	a5,-40(s0)

    create_mapping(swapper_pg_dir, rw_start, rw_pa, rw_size,
ffffffe000201b58:	00700713          	li	a4,7
ffffffe000201b5c:	fd843683          	ld	a3,-40(s0)
ffffffe000201b60:	fe043603          	ld	a2,-32(s0)
ffffffe000201b64:	fe843583          	ld	a1,-24(s0)
ffffffe000201b68:	00008517          	auipc	a0,0x8
ffffffe000201b6c:	49850513          	addi	a0,a0,1176 # ffffffe00020a000 <swapper_pg_dir>
ffffffe000201b70:	054000ef          	jal	ffffffe000201bc4 <create_mapping>
               PTE_V | PTE_R | PTE_W);
    
    // set satp with swapper_pg_dir

    // YOUR CODE HERE
    uint64_t root_pa = (uint64_t)swapper_pg_dir - PA2VA_OFFSET;
ffffffe000201b74:	00008717          	auipc	a4,0x8
ffffffe000201b78:	48c70713          	addi	a4,a4,1164 # ffffffe00020a000 <swapper_pg_dir>
ffffffe000201b7c:	04100793          	li	a5,65
ffffffe000201b80:	01f79793          	slli	a5,a5,0x1f
ffffffe000201b84:	00f707b3          	add	a5,a4,a5
ffffffe000201b88:	fcf43823          	sd	a5,-48(s0)
    uint64_t satp_value = (8UL << 60) | (root_pa >> 12);
ffffffe000201b8c:	fd043783          	ld	a5,-48(s0)
ffffffe000201b90:	00c7d713          	srli	a4,a5,0xc
ffffffe000201b94:	fff00793          	li	a5,-1
ffffffe000201b98:	03f79793          	slli	a5,a5,0x3f
ffffffe000201b9c:	00f767b3          	or	a5,a4,a5
ffffffe000201ba0:	fcf43423          	sd	a5,-56(s0)
    asm volatile("csrw satp, %0" :: "r"(satp_value) : "memory");
ffffffe000201ba4:	fc843783          	ld	a5,-56(s0)
ffffffe000201ba8:	18079073          	csrw	satp,a5

    // flush TLB
    asm volatile("sfence.vma zero, zero");
ffffffe000201bac:	12000073          	sfence.vma
    return;
ffffffe000201bb0:	00000013          	nop
}
ffffffe000201bb4:	03813083          	ld	ra,56(sp)
ffffffe000201bb8:	03013403          	ld	s0,48(sp)
ffffffe000201bbc:	04010113          	addi	sp,sp,64
ffffffe000201bc0:	00008067          	ret

ffffffe000201bc4 <create_mapping>:

void create_mapping(uint64_t *pgtbl, uint64_t va, uint64_t pa, uint64_t sz, uint64_t perm) {
ffffffe000201bc4:	f3010113          	addi	sp,sp,-208
ffffffe000201bc8:	0c113423          	sd	ra,200(sp)
ffffffe000201bcc:	0c813023          	sd	s0,192(sp)
ffffffe000201bd0:	0d010413          	addi	s0,sp,208
ffffffe000201bd4:	f4a43c23          	sd	a0,-168(s0)
ffffffe000201bd8:	f4b43823          	sd	a1,-176(s0)
ffffffe000201bdc:	f4c43423          	sd	a2,-184(s0)
ffffffe000201be0:	f4d43023          	sd	a3,-192(s0)
ffffffe000201be4:	f2e43c23          	sd	a4,-200(s0)
     *
     * You may use kalloc() to allocate a page for a page-table directory when creating
     * multi-level page tables.
     * You may use the V bit to check whether a page-table entry exists.
    **/
    if (sz == 0)
ffffffe000201be8:	f4043783          	ld	a5,-192(s0)
ffffffe000201bec:	22078e63          	beqz	a5,ffffffe000201e28 <create_mapping+0x264>
        return;

    // The virtual and physical ranges must have the same offset within a page.
    uint64_t offset = va & (PGSIZE - 1);
ffffffe000201bf0:	f5043703          	ld	a4,-176(s0)
ffffffe000201bf4:	000017b7          	lui	a5,0x1
ffffffe000201bf8:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe000201bfc:	00f777b3          	and	a5,a4,a5
ffffffe000201c00:	fcf43023          	sd	a5,-64(s0)
    if ((pa & (PGSIZE - 1)) != offset)
ffffffe000201c04:	f4843703          	ld	a4,-184(s0)
ffffffe000201c08:	000017b7          	lui	a5,0x1
ffffffe000201c0c:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe000201c10:	00f777b3          	and	a5,a4,a5
ffffffe000201c14:	fc043703          	ld	a4,-64(s0)
ffffffe000201c18:	20f71c63          	bne	a4,a5,ffffffe000201e30 <create_mapping+0x26c>
        return;

    // Map every 4 KiB page touched by the requested range.
    uint64_t va_page = va - offset;
ffffffe000201c1c:	f5043703          	ld	a4,-176(s0)
ffffffe000201c20:	fc043783          	ld	a5,-64(s0)
ffffffe000201c24:	40f707b3          	sub	a5,a4,a5
ffffffe000201c28:	fef43423          	sd	a5,-24(s0)
    uint64_t pa_page = pa - offset;
ffffffe000201c2c:	f4843703          	ld	a4,-184(s0)
ffffffe000201c30:	fc043783          	ld	a5,-64(s0)
ffffffe000201c34:	40f707b3          	sub	a5,a4,a5
ffffffe000201c38:	fef43023          	sd	a5,-32(s0)
    uint64_t pages = (offset + sz + PGSIZE - 1) / PGSIZE;
ffffffe000201c3c:	fc043703          	ld	a4,-64(s0)
ffffffe000201c40:	f4043783          	ld	a5,-192(s0)
ffffffe000201c44:	00f70733          	add	a4,a4,a5
ffffffe000201c48:	000017b7          	lui	a5,0x1
ffffffe000201c4c:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe000201c50:	00f707b3          	add	a5,a4,a5
ffffffe000201c54:	00c7d793          	srli	a5,a5,0xc
ffffffe000201c58:	faf43c23          	sd	a5,-72(s0)

    uint64_t *root = pgtbl;
ffffffe000201c5c:	f5843783          	ld	a5,-168(s0)
ffffffe000201c60:	faf43823          	sd	a5,-80(s0)
    for (uint64_t n = 0; n < pages; n++) {
ffffffe000201c64:	fc043c23          	sd	zero,-40(s0)
ffffffe000201c68:	1b00006f          	j	ffffffe000201e18 <create_mapping+0x254>
        uint64_t *table = root;
ffffffe000201c6c:	fb043783          	ld	a5,-80(s0)
ffffffe000201c70:	fcf43823          	sd	a5,-48(s0)
        uint64_t vpn2 = (va_page >> 30) & 0x1ff;
ffffffe000201c74:	fe843783          	ld	a5,-24(s0)
ffffffe000201c78:	01e7d793          	srli	a5,a5,0x1e
ffffffe000201c7c:	1ff7f793          	andi	a5,a5,511
ffffffe000201c80:	faf43423          	sd	a5,-88(s0)
        uint64_t vpn1 = (va_page >> 21) & 0x1ff;
ffffffe000201c84:	fe843783          	ld	a5,-24(s0)
ffffffe000201c88:	0157d793          	srli	a5,a5,0x15
ffffffe000201c8c:	1ff7f793          	andi	a5,a5,511
ffffffe000201c90:	faf43023          	sd	a5,-96(s0)
        uint64_t vpn0 = (va_page >> 12) & 0x1ff;
ffffffe000201c94:	fe843783          	ld	a5,-24(s0)
ffffffe000201c98:	00c7d793          	srli	a5,a5,0xc
ffffffe000201c9c:	1ff7f793          	andi	a5,a5,511
ffffffe000201ca0:	f8f43c23          	sd	a5,-104(s0)

        // Walk the level-2 and level-1 entries, allocating tables as needed.
        uint64_t indices[2] = { vpn2, vpn1 };
ffffffe000201ca4:	fa843783          	ld	a5,-88(s0)
ffffffe000201ca8:	f6f43423          	sd	a5,-152(s0)
ffffffe000201cac:	fa043783          	ld	a5,-96(s0)
ffffffe000201cb0:	f6f43823          	sd	a5,-144(s0)

        for (int level = 0; level < 2; level++) {
ffffffe000201cb4:	fc042623          	sw	zero,-52(s0)
ffffffe000201cb8:	0f80006f          	j	ffffffe000201db0 <create_mapping+0x1ec>
            uint64_t *entry = &table[indices[level]];
ffffffe000201cbc:	fcc42783          	lw	a5,-52(s0)
ffffffe000201cc0:	00379793          	slli	a5,a5,0x3
ffffffe000201cc4:	ff078793          	addi	a5,a5,-16
ffffffe000201cc8:	008787b3          	add	a5,a5,s0
ffffffe000201ccc:	f787b783          	ld	a5,-136(a5)
ffffffe000201cd0:	00379793          	slli	a5,a5,0x3
ffffffe000201cd4:	fd043703          	ld	a4,-48(s0)
ffffffe000201cd8:	00f707b3          	add	a5,a4,a5
ffffffe000201cdc:	f8f43823          	sd	a5,-112(s0)

            if (!(*entry & PTE_V)) {
ffffffe000201ce0:	f9043783          	ld	a5,-112(s0)
ffffffe000201ce4:	0007b783          	ld	a5,0(a5)
ffffffe000201ce8:	0017f793          	andi	a5,a5,1
ffffffe000201cec:	06079263          	bnez	a5,ffffffe000201d50 <create_mapping+0x18c>
                uint64_t *next = (uint64_t *)kalloc();
ffffffe000201cf0:	d15fe0ef          	jal	ffffffe000200a04 <kalloc>
ffffffe000201cf4:	f8a43423          	sd	a0,-120(s0)
                if (next == 0) {
ffffffe000201cf8:	f8843783          	ld	a5,-120(s0)
ffffffe000201cfc:	00079a63          	bnez	a5,ffffffe000201d10 <create_mapping+0x14c>
                    printk("create_mapping: kalloc failed\n");
ffffffe000201d00:	00001517          	auipc	a0,0x1
ffffffe000201d04:	55050513          	addi	a0,a0,1360 # ffffffe000203250 <_srodata+0x250>
ffffffe000201d08:	068010ef          	jal	ffffffe000202d70 <printk>
                    return; // Prefer your project's panic routine here, if it has one.
ffffffe000201d0c:	1280006f          	j	ffffffe000201e34 <create_mapping+0x270>
                }

                memset(next, 0, PGSIZE);
ffffffe000201d10:	00001637          	lui	a2,0x1
ffffffe000201d14:	00000593          	li	a1,0
ffffffe000201d18:	f8843503          	ld	a0,-120(s0)
ffffffe000201d1c:	174010ef          	jal	ffffffe000202e90 <memset>

                // PTEs contain physical page numbers. kalloc() returned a VA.
                uint64_t next_pa = (uint64_t)next - PA2VA_OFFSET;
ffffffe000201d20:	f8843703          	ld	a4,-120(s0)
ffffffe000201d24:	04100793          	li	a5,65
ffffffe000201d28:	01f79793          	slli	a5,a5,0x1f
ffffffe000201d2c:	00f707b3          	add	a5,a4,a5
ffffffe000201d30:	f8f43023          	sd	a5,-128(s0)
                *entry = ((next_pa >> 12) << 10) | PTE_V;
ffffffe000201d34:	f8043783          	ld	a5,-128(s0)
ffffffe000201d38:	00c7d793          	srli	a5,a5,0xc
ffffffe000201d3c:	00a79793          	slli	a5,a5,0xa
ffffffe000201d40:	0017e713          	ori	a4,a5,1
ffffffe000201d44:	f9043783          	ld	a5,-112(s0)
ffffffe000201d48:	00e7b023          	sd	a4,0(a5)
ffffffe000201d4c:	0240006f          	j	ffffffe000201d70 <create_mapping+0x1ac>
            } else if (*entry & PTE_RWX_MASK) {
ffffffe000201d50:	f9043783          	ld	a5,-112(s0)
ffffffe000201d54:	0007b783          	ld	a5,0(a5)
ffffffe000201d58:	00e7f793          	andi	a5,a5,14
ffffffe000201d5c:	00078a63          	beqz	a5,ffffffe000201d70 <create_mapping+0x1ac>
                // An intermediate entry must point to another page table,
                // not be a leaf mapping.
                printk("create_mapping: unexpected leaf entry\n");
ffffffe000201d60:	00001517          	auipc	a0,0x1
ffffffe000201d64:	51050513          	addi	a0,a0,1296 # ffffffe000203270 <_srodata+0x270>
ffffffe000201d68:	008010ef          	jal	ffffffe000202d70 <printk>
                return;
ffffffe000201d6c:	0c80006f          	j	ffffffe000201e34 <create_mapping+0x270>
            }

            // Decode the child table's physical address, then convert it to a VA
            // so the kernel can access the table while building the mapping.
            uint64_t child_pa = ((*entry >> 10) & PTE_PPN_MASK) << 12;
ffffffe000201d70:	f9043783          	ld	a5,-112(s0)
ffffffe000201d74:	0007b783          	ld	a5,0(a5)
ffffffe000201d78:	00a7d793          	srli	a5,a5,0xa
ffffffe000201d7c:	00c79713          	slli	a4,a5,0xc
ffffffe000201d80:	fff007b7          	lui	a5,0xfff00
ffffffe000201d84:	0087d793          	srli	a5,a5,0x8
ffffffe000201d88:	00f777b3          	and	a5,a4,a5
ffffffe000201d8c:	f6f43c23          	sd	a5,-136(s0)
            table = (uint64_t *)(child_pa + PA2VA_OFFSET);
ffffffe000201d90:	f7843703          	ld	a4,-136(s0)
ffffffe000201d94:	fbf00793          	li	a5,-65
ffffffe000201d98:	01f79793          	slli	a5,a5,0x1f
ffffffe000201d9c:	00f707b3          	add	a5,a4,a5
ffffffe000201da0:	fcf43823          	sd	a5,-48(s0)
        for (int level = 0; level < 2; level++) {
ffffffe000201da4:	fcc42783          	lw	a5,-52(s0)
ffffffe000201da8:	0017879b          	addiw	a5,a5,1 # fffffffffff00001 <VM_END+0xfff00001>
ffffffe000201dac:	fcf42623          	sw	a5,-52(s0)
ffffffe000201db0:	fcc42783          	lw	a5,-52(s0)
ffffffe000201db4:	0007871b          	sext.w	a4,a5
ffffffe000201db8:	00100793          	li	a5,1
ffffffe000201dbc:	f0e7d0e3          	bge	a5,a4,ffffffe000201cbc <create_mapping+0xf8>
        }

        // Install the level-0 leaf PTE for this 4 KiB page.
        table[vpn0] = ((pa_page >> 12) << 10) | (perm & 0xff);
ffffffe000201dc0:	fe043783          	ld	a5,-32(s0)
ffffffe000201dc4:	00c7d793          	srli	a5,a5,0xc
ffffffe000201dc8:	00a79693          	slli	a3,a5,0xa
ffffffe000201dcc:	f3843783          	ld	a5,-200(s0)
ffffffe000201dd0:	0ff7f713          	zext.b	a4,a5
ffffffe000201dd4:	f9843783          	ld	a5,-104(s0)
ffffffe000201dd8:	00379793          	slli	a5,a5,0x3
ffffffe000201ddc:	fd043603          	ld	a2,-48(s0)
ffffffe000201de0:	00f607b3          	add	a5,a2,a5
ffffffe000201de4:	00e6e733          	or	a4,a3,a4
ffffffe000201de8:	00e7b023          	sd	a4,0(a5)

        va_page += PGSIZE;
ffffffe000201dec:	fe843703          	ld	a4,-24(s0)
ffffffe000201df0:	000017b7          	lui	a5,0x1
ffffffe000201df4:	00f707b3          	add	a5,a4,a5
ffffffe000201df8:	fef43423          	sd	a5,-24(s0)
        pa_page += PGSIZE;
ffffffe000201dfc:	fe043703          	ld	a4,-32(s0)
ffffffe000201e00:	000017b7          	lui	a5,0x1
ffffffe000201e04:	00f707b3          	add	a5,a4,a5
ffffffe000201e08:	fef43023          	sd	a5,-32(s0)
    for (uint64_t n = 0; n < pages; n++) {
ffffffe000201e0c:	fd843783          	ld	a5,-40(s0)
ffffffe000201e10:	00178793          	addi	a5,a5,1 # 1001 <PGSIZE+0x1>
ffffffe000201e14:	fcf43c23          	sd	a5,-40(s0)
ffffffe000201e18:	fd843703          	ld	a4,-40(s0)
ffffffe000201e1c:	fb843783          	ld	a5,-72(s0)
ffffffe000201e20:	e4f766e3          	bltu	a4,a5,ffffffe000201c6c <create_mapping+0xa8>
ffffffe000201e24:	0100006f          	j	ffffffe000201e34 <create_mapping+0x270>
        return;
ffffffe000201e28:	00000013          	nop
ffffffe000201e2c:	0080006f          	j	ffffffe000201e34 <create_mapping+0x270>
        return;
ffffffe000201e30:	00000013          	nop
    }
}
ffffffe000201e34:	0c813083          	ld	ra,200(sp)
ffffffe000201e38:	0c013403          	ld	s0,192(sp)
ffffffe000201e3c:	0d010113          	addi	sp,sp,208
ffffffe000201e40:	00008067          	ret

ffffffe000201e44 <start_kernel>:
#include "printk.h"
#include "proc.h"

extern void test();

int start_kernel() {
ffffffe000201e44:	ff010113          	addi	sp,sp,-16
ffffffe000201e48:	00113423          	sd	ra,8(sp)
ffffffe000201e4c:	00813023          	sd	s0,0(sp)
ffffffe000201e50:	01010413          	addi	s0,sp,16
    printk("2024");
ffffffe000201e54:	00001517          	auipc	a0,0x1
ffffffe000201e58:	44450513          	addi	a0,a0,1092 # ffffffe000203298 <_srodata+0x298>
ffffffe000201e5c:	715000ef          	jal	ffffffe000202d70 <printk>
    printk(" ZJU Operating System\n");
ffffffe000201e60:	00001517          	auipc	a0,0x1
ffffffe000201e64:	44050513          	addi	a0,a0,1088 # ffffffe0002032a0 <_srodata+0x2a0>
ffffffe000201e68:	709000ef          	jal	ffffffe000202d70 <printk>

    schedule();
ffffffe000201e6c:	ce9fe0ef          	jal	ffffffe000200b54 <schedule>
    test();
ffffffe000201e70:	01c000ef          	jal	ffffffe000201e8c <test>
    return 0;
ffffffe000201e74:	00000793          	li	a5,0
}
ffffffe000201e78:	00078513          	mv	a0,a5
ffffffe000201e7c:	00813083          	ld	ra,8(sp)
ffffffe000201e80:	00013403          	ld	s0,0(sp)
ffffffe000201e84:	01010113          	addi	sp,sp,16
ffffffe000201e88:	00008067          	ret

ffffffe000201e8c <test>:
#include "sbi.h"

#include "printk.h"

void test() {
ffffffe000201e8c:	fe010113          	addi	sp,sp,-32
ffffffe000201e90:	00113c23          	sd	ra,24(sp)
ffffffe000201e94:	00813823          	sd	s0,16(sp)
ffffffe000201e98:	02010413          	addi	s0,sp,32
    int i = 0;
ffffffe000201e9c:	fe042623          	sw	zero,-20(s0)
    while (1) {
        if ((++i) % 100000000 == 0) {
ffffffe000201ea0:	fec42783          	lw	a5,-20(s0)
ffffffe000201ea4:	0017879b          	addiw	a5,a5,1
ffffffe000201ea8:	fef42623          	sw	a5,-20(s0)
ffffffe000201eac:	fec42783          	lw	a5,-20(s0)
ffffffe000201eb0:	00078713          	mv	a4,a5
ffffffe000201eb4:	05f5e7b7          	lui	a5,0x5f5e
ffffffe000201eb8:	1007879b          	addiw	a5,a5,256 # 5f5e100 <OPENSBI_SIZE+0x5d5e100>
ffffffe000201ebc:	02f767bb          	remw	a5,a4,a5
ffffffe000201ec0:	0007879b          	sext.w	a5,a5
ffffffe000201ec4:	fc079ee3          	bnez	a5,ffffffe000201ea0 <test+0x14>
            printk("kernel is running!\n");
ffffffe000201ec8:	00001517          	auipc	a0,0x1
ffffffe000201ecc:	3f050513          	addi	a0,a0,1008 # ffffffe0002032b8 <_srodata+0x2b8>
ffffffe000201ed0:	6a1000ef          	jal	ffffffe000202d70 <printk>
            i = 0;
ffffffe000201ed4:	fe042623          	sw	zero,-20(s0)
        if ((++i) % 100000000 == 0) {
ffffffe000201ed8:	fc9ff06f          	j	ffffffe000201ea0 <test+0x14>

ffffffe000201edc <putc>:
// credit: 45gfg9 <45gfg9@45gfg9.net>

#include "printk.h"
#include "sbi.h"

int putc(int c) {
ffffffe000201edc:	fe010113          	addi	sp,sp,-32
ffffffe000201ee0:	00113c23          	sd	ra,24(sp)
ffffffe000201ee4:	00813823          	sd	s0,16(sp)
ffffffe000201ee8:	02010413          	addi	s0,sp,32
ffffffe000201eec:	00050793          	mv	a5,a0
ffffffe000201ef0:	fef42623          	sw	a5,-20(s0)
    sbi_debug_console_write_byte(c);
ffffffe000201ef4:	fec42783          	lw	a5,-20(s0)
ffffffe000201ef8:	0ff7f793          	zext.b	a5,a5
ffffffe000201efc:	00078513          	mv	a0,a5
ffffffe000201f00:	eb8ff0ef          	jal	ffffffe0002015b8 <sbi_debug_console_write_byte>
    return (char)c;
ffffffe000201f04:	fec42783          	lw	a5,-20(s0)
ffffffe000201f08:	0ff7f793          	zext.b	a5,a5
ffffffe000201f0c:	0007879b          	sext.w	a5,a5
}
ffffffe000201f10:	00078513          	mv	a0,a5
ffffffe000201f14:	01813083          	ld	ra,24(sp)
ffffffe000201f18:	01013403          	ld	s0,16(sp)
ffffffe000201f1c:	02010113          	addi	sp,sp,32
ffffffe000201f20:	00008067          	ret

ffffffe000201f24 <isspace>:
    bool sign;
    int width;
    int prec;
};

int isspace(int c) {
ffffffe000201f24:	fe010113          	addi	sp,sp,-32
ffffffe000201f28:	00813c23          	sd	s0,24(sp)
ffffffe000201f2c:	02010413          	addi	s0,sp,32
ffffffe000201f30:	00050793          	mv	a5,a0
ffffffe000201f34:	fef42623          	sw	a5,-20(s0)
    return c == ' ' || (c >= '\t' && c <= '\r');
ffffffe000201f38:	fec42783          	lw	a5,-20(s0)
ffffffe000201f3c:	0007871b          	sext.w	a4,a5
ffffffe000201f40:	02000793          	li	a5,32
ffffffe000201f44:	02f70263          	beq	a4,a5,ffffffe000201f68 <isspace+0x44>
ffffffe000201f48:	fec42783          	lw	a5,-20(s0)
ffffffe000201f4c:	0007871b          	sext.w	a4,a5
ffffffe000201f50:	00800793          	li	a5,8
ffffffe000201f54:	00e7de63          	bge	a5,a4,ffffffe000201f70 <isspace+0x4c>
ffffffe000201f58:	fec42783          	lw	a5,-20(s0)
ffffffe000201f5c:	0007871b          	sext.w	a4,a5
ffffffe000201f60:	00d00793          	li	a5,13
ffffffe000201f64:	00e7c663          	blt	a5,a4,ffffffe000201f70 <isspace+0x4c>
ffffffe000201f68:	00100793          	li	a5,1
ffffffe000201f6c:	0080006f          	j	ffffffe000201f74 <isspace+0x50>
ffffffe000201f70:	00000793          	li	a5,0
}
ffffffe000201f74:	00078513          	mv	a0,a5
ffffffe000201f78:	01813403          	ld	s0,24(sp)
ffffffe000201f7c:	02010113          	addi	sp,sp,32
ffffffe000201f80:	00008067          	ret

ffffffe000201f84 <strtol>:

long strtol(const char *restrict nptr, char **restrict endptr, int base) {
ffffffe000201f84:	fb010113          	addi	sp,sp,-80
ffffffe000201f88:	04113423          	sd	ra,72(sp)
ffffffe000201f8c:	04813023          	sd	s0,64(sp)
ffffffe000201f90:	05010413          	addi	s0,sp,80
ffffffe000201f94:	fca43423          	sd	a0,-56(s0)
ffffffe000201f98:	fcb43023          	sd	a1,-64(s0)
ffffffe000201f9c:	00060793          	mv	a5,a2
ffffffe000201fa0:	faf42e23          	sw	a5,-68(s0)
    long ret = 0;
ffffffe000201fa4:	fe043423          	sd	zero,-24(s0)
    bool neg = false;
ffffffe000201fa8:	fe0403a3          	sb	zero,-25(s0)
    const char *p = nptr;
ffffffe000201fac:	fc843783          	ld	a5,-56(s0)
ffffffe000201fb0:	fcf43c23          	sd	a5,-40(s0)

    while (isspace(*p)) {
ffffffe000201fb4:	0100006f          	j	ffffffe000201fc4 <strtol+0x40>
        p++;
ffffffe000201fb8:	fd843783          	ld	a5,-40(s0)
ffffffe000201fbc:	00178793          	addi	a5,a5,1
ffffffe000201fc0:	fcf43c23          	sd	a5,-40(s0)
    while (isspace(*p)) {
ffffffe000201fc4:	fd843783          	ld	a5,-40(s0)
ffffffe000201fc8:	0007c783          	lbu	a5,0(a5)
ffffffe000201fcc:	0007879b          	sext.w	a5,a5
ffffffe000201fd0:	00078513          	mv	a0,a5
ffffffe000201fd4:	f51ff0ef          	jal	ffffffe000201f24 <isspace>
ffffffe000201fd8:	00050793          	mv	a5,a0
ffffffe000201fdc:	fc079ee3          	bnez	a5,ffffffe000201fb8 <strtol+0x34>
    }

    if (*p == '-') {
ffffffe000201fe0:	fd843783          	ld	a5,-40(s0)
ffffffe000201fe4:	0007c783          	lbu	a5,0(a5)
ffffffe000201fe8:	00078713          	mv	a4,a5
ffffffe000201fec:	02d00793          	li	a5,45
ffffffe000201ff0:	00f71e63          	bne	a4,a5,ffffffe00020200c <strtol+0x88>
        neg = true;
ffffffe000201ff4:	00100793          	li	a5,1
ffffffe000201ff8:	fef403a3          	sb	a5,-25(s0)
        p++;
ffffffe000201ffc:	fd843783          	ld	a5,-40(s0)
ffffffe000202000:	00178793          	addi	a5,a5,1
ffffffe000202004:	fcf43c23          	sd	a5,-40(s0)
ffffffe000202008:	0240006f          	j	ffffffe00020202c <strtol+0xa8>
    } else if (*p == '+') {
ffffffe00020200c:	fd843783          	ld	a5,-40(s0)
ffffffe000202010:	0007c783          	lbu	a5,0(a5)
ffffffe000202014:	00078713          	mv	a4,a5
ffffffe000202018:	02b00793          	li	a5,43
ffffffe00020201c:	00f71863          	bne	a4,a5,ffffffe00020202c <strtol+0xa8>
        p++;
ffffffe000202020:	fd843783          	ld	a5,-40(s0)
ffffffe000202024:	00178793          	addi	a5,a5,1
ffffffe000202028:	fcf43c23          	sd	a5,-40(s0)
    }

    if (base == 0) {
ffffffe00020202c:	fbc42783          	lw	a5,-68(s0)
ffffffe000202030:	0007879b          	sext.w	a5,a5
ffffffe000202034:	06079c63          	bnez	a5,ffffffe0002020ac <strtol+0x128>
        if (*p == '0') {
ffffffe000202038:	fd843783          	ld	a5,-40(s0)
ffffffe00020203c:	0007c783          	lbu	a5,0(a5)
ffffffe000202040:	00078713          	mv	a4,a5
ffffffe000202044:	03000793          	li	a5,48
ffffffe000202048:	04f71e63          	bne	a4,a5,ffffffe0002020a4 <strtol+0x120>
            p++;
ffffffe00020204c:	fd843783          	ld	a5,-40(s0)
ffffffe000202050:	00178793          	addi	a5,a5,1
ffffffe000202054:	fcf43c23          	sd	a5,-40(s0)
            if (*p == 'x' || *p == 'X') {
ffffffe000202058:	fd843783          	ld	a5,-40(s0)
ffffffe00020205c:	0007c783          	lbu	a5,0(a5)
ffffffe000202060:	00078713          	mv	a4,a5
ffffffe000202064:	07800793          	li	a5,120
ffffffe000202068:	00f70c63          	beq	a4,a5,ffffffe000202080 <strtol+0xfc>
ffffffe00020206c:	fd843783          	ld	a5,-40(s0)
ffffffe000202070:	0007c783          	lbu	a5,0(a5)
ffffffe000202074:	00078713          	mv	a4,a5
ffffffe000202078:	05800793          	li	a5,88
ffffffe00020207c:	00f71e63          	bne	a4,a5,ffffffe000202098 <strtol+0x114>
                base = 16;
ffffffe000202080:	01000793          	li	a5,16
ffffffe000202084:	faf42e23          	sw	a5,-68(s0)
                p++;
ffffffe000202088:	fd843783          	ld	a5,-40(s0)
ffffffe00020208c:	00178793          	addi	a5,a5,1
ffffffe000202090:	fcf43c23          	sd	a5,-40(s0)
ffffffe000202094:	0180006f          	j	ffffffe0002020ac <strtol+0x128>
            } else {
                base = 8;
ffffffe000202098:	00800793          	li	a5,8
ffffffe00020209c:	faf42e23          	sw	a5,-68(s0)
ffffffe0002020a0:	00c0006f          	j	ffffffe0002020ac <strtol+0x128>
            }
        } else {
            base = 10;
ffffffe0002020a4:	00a00793          	li	a5,10
ffffffe0002020a8:	faf42e23          	sw	a5,-68(s0)
        }
    }

    while (1) {
        int digit;
        if (*p >= '0' && *p <= '9') {
ffffffe0002020ac:	fd843783          	ld	a5,-40(s0)
ffffffe0002020b0:	0007c783          	lbu	a5,0(a5)
ffffffe0002020b4:	00078713          	mv	a4,a5
ffffffe0002020b8:	02f00793          	li	a5,47
ffffffe0002020bc:	02e7f863          	bgeu	a5,a4,ffffffe0002020ec <strtol+0x168>
ffffffe0002020c0:	fd843783          	ld	a5,-40(s0)
ffffffe0002020c4:	0007c783          	lbu	a5,0(a5)
ffffffe0002020c8:	00078713          	mv	a4,a5
ffffffe0002020cc:	03900793          	li	a5,57
ffffffe0002020d0:	00e7ee63          	bltu	a5,a4,ffffffe0002020ec <strtol+0x168>
            digit = *p - '0';
ffffffe0002020d4:	fd843783          	ld	a5,-40(s0)
ffffffe0002020d8:	0007c783          	lbu	a5,0(a5)
ffffffe0002020dc:	0007879b          	sext.w	a5,a5
ffffffe0002020e0:	fd07879b          	addiw	a5,a5,-48
ffffffe0002020e4:	fcf42a23          	sw	a5,-44(s0)
ffffffe0002020e8:	0800006f          	j	ffffffe000202168 <strtol+0x1e4>
        } else if (*p >= 'a' && *p <= 'z') {
ffffffe0002020ec:	fd843783          	ld	a5,-40(s0)
ffffffe0002020f0:	0007c783          	lbu	a5,0(a5)
ffffffe0002020f4:	00078713          	mv	a4,a5
ffffffe0002020f8:	06000793          	li	a5,96
ffffffe0002020fc:	02e7f863          	bgeu	a5,a4,ffffffe00020212c <strtol+0x1a8>
ffffffe000202100:	fd843783          	ld	a5,-40(s0)
ffffffe000202104:	0007c783          	lbu	a5,0(a5)
ffffffe000202108:	00078713          	mv	a4,a5
ffffffe00020210c:	07a00793          	li	a5,122
ffffffe000202110:	00e7ee63          	bltu	a5,a4,ffffffe00020212c <strtol+0x1a8>
            digit = *p - ('a' - 10);
ffffffe000202114:	fd843783          	ld	a5,-40(s0)
ffffffe000202118:	0007c783          	lbu	a5,0(a5)
ffffffe00020211c:	0007879b          	sext.w	a5,a5
ffffffe000202120:	fa97879b          	addiw	a5,a5,-87
ffffffe000202124:	fcf42a23          	sw	a5,-44(s0)
ffffffe000202128:	0400006f          	j	ffffffe000202168 <strtol+0x1e4>
        } else if (*p >= 'A' && *p <= 'Z') {
ffffffe00020212c:	fd843783          	ld	a5,-40(s0)
ffffffe000202130:	0007c783          	lbu	a5,0(a5)
ffffffe000202134:	00078713          	mv	a4,a5
ffffffe000202138:	04000793          	li	a5,64
ffffffe00020213c:	06e7f863          	bgeu	a5,a4,ffffffe0002021ac <strtol+0x228>
ffffffe000202140:	fd843783          	ld	a5,-40(s0)
ffffffe000202144:	0007c783          	lbu	a5,0(a5)
ffffffe000202148:	00078713          	mv	a4,a5
ffffffe00020214c:	05a00793          	li	a5,90
ffffffe000202150:	04e7ee63          	bltu	a5,a4,ffffffe0002021ac <strtol+0x228>
            digit = *p - ('A' - 10);
ffffffe000202154:	fd843783          	ld	a5,-40(s0)
ffffffe000202158:	0007c783          	lbu	a5,0(a5)
ffffffe00020215c:	0007879b          	sext.w	a5,a5
ffffffe000202160:	fc97879b          	addiw	a5,a5,-55
ffffffe000202164:	fcf42a23          	sw	a5,-44(s0)
        } else {
            break;
        }

        if (digit >= base) {
ffffffe000202168:	fd442783          	lw	a5,-44(s0)
ffffffe00020216c:	00078713          	mv	a4,a5
ffffffe000202170:	fbc42783          	lw	a5,-68(s0)
ffffffe000202174:	0007071b          	sext.w	a4,a4
ffffffe000202178:	0007879b          	sext.w	a5,a5
ffffffe00020217c:	02f75663          	bge	a4,a5,ffffffe0002021a8 <strtol+0x224>
            break;
        }

        ret = ret * base + digit;
ffffffe000202180:	fbc42703          	lw	a4,-68(s0)
ffffffe000202184:	fe843783          	ld	a5,-24(s0)
ffffffe000202188:	02f70733          	mul	a4,a4,a5
ffffffe00020218c:	fd442783          	lw	a5,-44(s0)
ffffffe000202190:	00f707b3          	add	a5,a4,a5
ffffffe000202194:	fef43423          	sd	a5,-24(s0)
        p++;
ffffffe000202198:	fd843783          	ld	a5,-40(s0)
ffffffe00020219c:	00178793          	addi	a5,a5,1
ffffffe0002021a0:	fcf43c23          	sd	a5,-40(s0)
    while (1) {
ffffffe0002021a4:	f09ff06f          	j	ffffffe0002020ac <strtol+0x128>
            break;
ffffffe0002021a8:	00000013          	nop
    }

    if (endptr) {
ffffffe0002021ac:	fc043783          	ld	a5,-64(s0)
ffffffe0002021b0:	00078863          	beqz	a5,ffffffe0002021c0 <strtol+0x23c>
        *endptr = (char *)p;
ffffffe0002021b4:	fc043783          	ld	a5,-64(s0)
ffffffe0002021b8:	fd843703          	ld	a4,-40(s0)
ffffffe0002021bc:	00e7b023          	sd	a4,0(a5)
    }

    return neg ? -ret : ret;
ffffffe0002021c0:	fe744783          	lbu	a5,-25(s0)
ffffffe0002021c4:	0ff7f793          	zext.b	a5,a5
ffffffe0002021c8:	00078863          	beqz	a5,ffffffe0002021d8 <strtol+0x254>
ffffffe0002021cc:	fe843783          	ld	a5,-24(s0)
ffffffe0002021d0:	40f007b3          	neg	a5,a5
ffffffe0002021d4:	0080006f          	j	ffffffe0002021dc <strtol+0x258>
ffffffe0002021d8:	fe843783          	ld	a5,-24(s0)
}
ffffffe0002021dc:	00078513          	mv	a0,a5
ffffffe0002021e0:	04813083          	ld	ra,72(sp)
ffffffe0002021e4:	04013403          	ld	s0,64(sp)
ffffffe0002021e8:	05010113          	addi	sp,sp,80
ffffffe0002021ec:	00008067          	ret

ffffffe0002021f0 <puts_wo_nl>:

// puts without newline
static int puts_wo_nl(int (*putch)(int), const char *s) {
ffffffe0002021f0:	fd010113          	addi	sp,sp,-48
ffffffe0002021f4:	02113423          	sd	ra,40(sp)
ffffffe0002021f8:	02813023          	sd	s0,32(sp)
ffffffe0002021fc:	03010413          	addi	s0,sp,48
ffffffe000202200:	fca43c23          	sd	a0,-40(s0)
ffffffe000202204:	fcb43823          	sd	a1,-48(s0)
    if (!s) {
ffffffe000202208:	fd043783          	ld	a5,-48(s0)
ffffffe00020220c:	00079863          	bnez	a5,ffffffe00020221c <puts_wo_nl+0x2c>
        s = "(null)";
ffffffe000202210:	00001797          	auipc	a5,0x1
ffffffe000202214:	0c078793          	addi	a5,a5,192 # ffffffe0002032d0 <_srodata+0x2d0>
ffffffe000202218:	fcf43823          	sd	a5,-48(s0)
    }
    const char *p = s;
ffffffe00020221c:	fd043783          	ld	a5,-48(s0)
ffffffe000202220:	fef43423          	sd	a5,-24(s0)
    while (*p) {
ffffffe000202224:	0240006f          	j	ffffffe000202248 <puts_wo_nl+0x58>
        putch(*p++);
ffffffe000202228:	fe843783          	ld	a5,-24(s0)
ffffffe00020222c:	00178713          	addi	a4,a5,1
ffffffe000202230:	fee43423          	sd	a4,-24(s0)
ffffffe000202234:	0007c783          	lbu	a5,0(a5)
ffffffe000202238:	0007871b          	sext.w	a4,a5
ffffffe00020223c:	fd843783          	ld	a5,-40(s0)
ffffffe000202240:	00070513          	mv	a0,a4
ffffffe000202244:	000780e7          	jalr	a5
    while (*p) {
ffffffe000202248:	fe843783          	ld	a5,-24(s0)
ffffffe00020224c:	0007c783          	lbu	a5,0(a5)
ffffffe000202250:	fc079ce3          	bnez	a5,ffffffe000202228 <puts_wo_nl+0x38>
    }
    return p - s;
ffffffe000202254:	fe843703          	ld	a4,-24(s0)
ffffffe000202258:	fd043783          	ld	a5,-48(s0)
ffffffe00020225c:	40f707b3          	sub	a5,a4,a5
ffffffe000202260:	0007879b          	sext.w	a5,a5
}
ffffffe000202264:	00078513          	mv	a0,a5
ffffffe000202268:	02813083          	ld	ra,40(sp)
ffffffe00020226c:	02013403          	ld	s0,32(sp)
ffffffe000202270:	03010113          	addi	sp,sp,48
ffffffe000202274:	00008067          	ret

ffffffe000202278 <print_dec_int>:

static int print_dec_int(int (*putch)(int), unsigned long num, bool is_signed, struct fmt_flags *flags) {
ffffffe000202278:	f9010113          	addi	sp,sp,-112
ffffffe00020227c:	06113423          	sd	ra,104(sp)
ffffffe000202280:	06813023          	sd	s0,96(sp)
ffffffe000202284:	07010413          	addi	s0,sp,112
ffffffe000202288:	faa43423          	sd	a0,-88(s0)
ffffffe00020228c:	fab43023          	sd	a1,-96(s0)
ffffffe000202290:	00060793          	mv	a5,a2
ffffffe000202294:	f8d43823          	sd	a3,-112(s0)
ffffffe000202298:	f8f40fa3          	sb	a5,-97(s0)
    if (is_signed && num == 0x8000000000000000UL) {
ffffffe00020229c:	f9f44783          	lbu	a5,-97(s0)
ffffffe0002022a0:	0ff7f793          	zext.b	a5,a5
ffffffe0002022a4:	02078663          	beqz	a5,ffffffe0002022d0 <print_dec_int+0x58>
ffffffe0002022a8:	fa043703          	ld	a4,-96(s0)
ffffffe0002022ac:	fff00793          	li	a5,-1
ffffffe0002022b0:	03f79793          	slli	a5,a5,0x3f
ffffffe0002022b4:	00f71e63          	bne	a4,a5,ffffffe0002022d0 <print_dec_int+0x58>
        // special case for 0x8000000000000000
        return puts_wo_nl(putch, "-9223372036854775808");
ffffffe0002022b8:	00001597          	auipc	a1,0x1
ffffffe0002022bc:	02058593          	addi	a1,a1,32 # ffffffe0002032d8 <_srodata+0x2d8>
ffffffe0002022c0:	fa843503          	ld	a0,-88(s0)
ffffffe0002022c4:	f2dff0ef          	jal	ffffffe0002021f0 <puts_wo_nl>
ffffffe0002022c8:	00050793          	mv	a5,a0
ffffffe0002022cc:	2a00006f          	j	ffffffe00020256c <print_dec_int+0x2f4>
    }

    if (flags->prec == 0 && num == 0) {
ffffffe0002022d0:	f9043783          	ld	a5,-112(s0)
ffffffe0002022d4:	00c7a783          	lw	a5,12(a5)
ffffffe0002022d8:	00079a63          	bnez	a5,ffffffe0002022ec <print_dec_int+0x74>
ffffffe0002022dc:	fa043783          	ld	a5,-96(s0)
ffffffe0002022e0:	00079663          	bnez	a5,ffffffe0002022ec <print_dec_int+0x74>
        return 0;
ffffffe0002022e4:	00000793          	li	a5,0
ffffffe0002022e8:	2840006f          	j	ffffffe00020256c <print_dec_int+0x2f4>
    }

    bool neg = false;
ffffffe0002022ec:	fe0407a3          	sb	zero,-17(s0)

    if (is_signed && (long)num < 0) {
ffffffe0002022f0:	f9f44783          	lbu	a5,-97(s0)
ffffffe0002022f4:	0ff7f793          	zext.b	a5,a5
ffffffe0002022f8:	02078063          	beqz	a5,ffffffe000202318 <print_dec_int+0xa0>
ffffffe0002022fc:	fa043783          	ld	a5,-96(s0)
ffffffe000202300:	0007dc63          	bgez	a5,ffffffe000202318 <print_dec_int+0xa0>
        neg = true;
ffffffe000202304:	00100793          	li	a5,1
ffffffe000202308:	fef407a3          	sb	a5,-17(s0)
        num = -num;
ffffffe00020230c:	fa043783          	ld	a5,-96(s0)
ffffffe000202310:	40f007b3          	neg	a5,a5
ffffffe000202314:	faf43023          	sd	a5,-96(s0)
    }

    char buf[20];
    int decdigits = 0;
ffffffe000202318:	fe042423          	sw	zero,-24(s0)

    bool has_sign_char = is_signed && (neg || flags->sign || flags->spaceflag);
ffffffe00020231c:	f9f44783          	lbu	a5,-97(s0)
ffffffe000202320:	0ff7f793          	zext.b	a5,a5
ffffffe000202324:	02078863          	beqz	a5,ffffffe000202354 <print_dec_int+0xdc>
ffffffe000202328:	fef44783          	lbu	a5,-17(s0)
ffffffe00020232c:	0ff7f793          	zext.b	a5,a5
ffffffe000202330:	00079e63          	bnez	a5,ffffffe00020234c <print_dec_int+0xd4>
ffffffe000202334:	f9043783          	ld	a5,-112(s0)
ffffffe000202338:	0057c783          	lbu	a5,5(a5)
ffffffe00020233c:	00079863          	bnez	a5,ffffffe00020234c <print_dec_int+0xd4>
ffffffe000202340:	f9043783          	ld	a5,-112(s0)
ffffffe000202344:	0047c783          	lbu	a5,4(a5)
ffffffe000202348:	00078663          	beqz	a5,ffffffe000202354 <print_dec_int+0xdc>
ffffffe00020234c:	00100793          	li	a5,1
ffffffe000202350:	0080006f          	j	ffffffe000202358 <print_dec_int+0xe0>
ffffffe000202354:	00000793          	li	a5,0
ffffffe000202358:	fcf40ba3          	sb	a5,-41(s0)
ffffffe00020235c:	fd744783          	lbu	a5,-41(s0)
ffffffe000202360:	0017f793          	andi	a5,a5,1
ffffffe000202364:	fcf40ba3          	sb	a5,-41(s0)

    do {
        buf[decdigits++] = num % 10 + '0';
ffffffe000202368:	fa043703          	ld	a4,-96(s0)
ffffffe00020236c:	00a00793          	li	a5,10
ffffffe000202370:	02f777b3          	remu	a5,a4,a5
ffffffe000202374:	0ff7f713          	zext.b	a4,a5
ffffffe000202378:	fe842783          	lw	a5,-24(s0)
ffffffe00020237c:	0017869b          	addiw	a3,a5,1
ffffffe000202380:	fed42423          	sw	a3,-24(s0)
ffffffe000202384:	0307071b          	addiw	a4,a4,48
ffffffe000202388:	0ff77713          	zext.b	a4,a4
ffffffe00020238c:	ff078793          	addi	a5,a5,-16
ffffffe000202390:	008787b3          	add	a5,a5,s0
ffffffe000202394:	fce78423          	sb	a4,-56(a5)
        num /= 10;
ffffffe000202398:	fa043703          	ld	a4,-96(s0)
ffffffe00020239c:	00a00793          	li	a5,10
ffffffe0002023a0:	02f757b3          	divu	a5,a4,a5
ffffffe0002023a4:	faf43023          	sd	a5,-96(s0)
    } while (num);
ffffffe0002023a8:	fa043783          	ld	a5,-96(s0)
ffffffe0002023ac:	fa079ee3          	bnez	a5,ffffffe000202368 <print_dec_int+0xf0>

    if (flags->prec == -1 && flags->zeroflag) {
ffffffe0002023b0:	f9043783          	ld	a5,-112(s0)
ffffffe0002023b4:	00c7a783          	lw	a5,12(a5)
ffffffe0002023b8:	00078713          	mv	a4,a5
ffffffe0002023bc:	fff00793          	li	a5,-1
ffffffe0002023c0:	02f71063          	bne	a4,a5,ffffffe0002023e0 <print_dec_int+0x168>
ffffffe0002023c4:	f9043783          	ld	a5,-112(s0)
ffffffe0002023c8:	0037c783          	lbu	a5,3(a5)
ffffffe0002023cc:	00078a63          	beqz	a5,ffffffe0002023e0 <print_dec_int+0x168>
        flags->prec = flags->width;
ffffffe0002023d0:	f9043783          	ld	a5,-112(s0)
ffffffe0002023d4:	0087a703          	lw	a4,8(a5)
ffffffe0002023d8:	f9043783          	ld	a5,-112(s0)
ffffffe0002023dc:	00e7a623          	sw	a4,12(a5)
    }

    int written = 0;
ffffffe0002023e0:	fe042223          	sw	zero,-28(s0)

    for (int i = flags->width - __MAX(decdigits, flags->prec) - has_sign_char; i > 0; i--) {
ffffffe0002023e4:	f9043783          	ld	a5,-112(s0)
ffffffe0002023e8:	0087a703          	lw	a4,8(a5)
ffffffe0002023ec:	fe842783          	lw	a5,-24(s0)
ffffffe0002023f0:	fcf42823          	sw	a5,-48(s0)
ffffffe0002023f4:	f9043783          	ld	a5,-112(s0)
ffffffe0002023f8:	00c7a783          	lw	a5,12(a5)
ffffffe0002023fc:	fcf42623          	sw	a5,-52(s0)
ffffffe000202400:	fd042783          	lw	a5,-48(s0)
ffffffe000202404:	00078593          	mv	a1,a5
ffffffe000202408:	fcc42783          	lw	a5,-52(s0)
ffffffe00020240c:	00078613          	mv	a2,a5
ffffffe000202410:	0006069b          	sext.w	a3,a2
ffffffe000202414:	0005879b          	sext.w	a5,a1
ffffffe000202418:	00f6d463          	bge	a3,a5,ffffffe000202420 <print_dec_int+0x1a8>
ffffffe00020241c:	00058613          	mv	a2,a1
ffffffe000202420:	0006079b          	sext.w	a5,a2
ffffffe000202424:	40f707bb          	subw	a5,a4,a5
ffffffe000202428:	0007871b          	sext.w	a4,a5
ffffffe00020242c:	fd744783          	lbu	a5,-41(s0)
ffffffe000202430:	0007879b          	sext.w	a5,a5
ffffffe000202434:	40f707bb          	subw	a5,a4,a5
ffffffe000202438:	fef42023          	sw	a5,-32(s0)
ffffffe00020243c:	0280006f          	j	ffffffe000202464 <print_dec_int+0x1ec>
        putch(' ');
ffffffe000202440:	fa843783          	ld	a5,-88(s0)
ffffffe000202444:	02000513          	li	a0,32
ffffffe000202448:	000780e7          	jalr	a5
        ++written;
ffffffe00020244c:	fe442783          	lw	a5,-28(s0)
ffffffe000202450:	0017879b          	addiw	a5,a5,1
ffffffe000202454:	fef42223          	sw	a5,-28(s0)
    for (int i = flags->width - __MAX(decdigits, flags->prec) - has_sign_char; i > 0; i--) {
ffffffe000202458:	fe042783          	lw	a5,-32(s0)
ffffffe00020245c:	fff7879b          	addiw	a5,a5,-1
ffffffe000202460:	fef42023          	sw	a5,-32(s0)
ffffffe000202464:	fe042783          	lw	a5,-32(s0)
ffffffe000202468:	0007879b          	sext.w	a5,a5
ffffffe00020246c:	fcf04ae3          	bgtz	a5,ffffffe000202440 <print_dec_int+0x1c8>
    }

    if (has_sign_char) {
ffffffe000202470:	fd744783          	lbu	a5,-41(s0)
ffffffe000202474:	0ff7f793          	zext.b	a5,a5
ffffffe000202478:	04078463          	beqz	a5,ffffffe0002024c0 <print_dec_int+0x248>
        putch(neg ? '-' : flags->sign ? '+' : ' ');
ffffffe00020247c:	fef44783          	lbu	a5,-17(s0)
ffffffe000202480:	0ff7f793          	zext.b	a5,a5
ffffffe000202484:	00078663          	beqz	a5,ffffffe000202490 <print_dec_int+0x218>
ffffffe000202488:	02d00793          	li	a5,45
ffffffe00020248c:	01c0006f          	j	ffffffe0002024a8 <print_dec_int+0x230>
ffffffe000202490:	f9043783          	ld	a5,-112(s0)
ffffffe000202494:	0057c783          	lbu	a5,5(a5)
ffffffe000202498:	00078663          	beqz	a5,ffffffe0002024a4 <print_dec_int+0x22c>
ffffffe00020249c:	02b00793          	li	a5,43
ffffffe0002024a0:	0080006f          	j	ffffffe0002024a8 <print_dec_int+0x230>
ffffffe0002024a4:	02000793          	li	a5,32
ffffffe0002024a8:	fa843703          	ld	a4,-88(s0)
ffffffe0002024ac:	00078513          	mv	a0,a5
ffffffe0002024b0:	000700e7          	jalr	a4
        ++written;
ffffffe0002024b4:	fe442783          	lw	a5,-28(s0)
ffffffe0002024b8:	0017879b          	addiw	a5,a5,1
ffffffe0002024bc:	fef42223          	sw	a5,-28(s0)
    }

    for (int i = decdigits; i < flags->prec - has_sign_char; i++) {
ffffffe0002024c0:	fe842783          	lw	a5,-24(s0)
ffffffe0002024c4:	fcf42e23          	sw	a5,-36(s0)
ffffffe0002024c8:	0280006f          	j	ffffffe0002024f0 <print_dec_int+0x278>
        putch('0');
ffffffe0002024cc:	fa843783          	ld	a5,-88(s0)
ffffffe0002024d0:	03000513          	li	a0,48
ffffffe0002024d4:	000780e7          	jalr	a5
        ++written;
ffffffe0002024d8:	fe442783          	lw	a5,-28(s0)
ffffffe0002024dc:	0017879b          	addiw	a5,a5,1
ffffffe0002024e0:	fef42223          	sw	a5,-28(s0)
    for (int i = decdigits; i < flags->prec - has_sign_char; i++) {
ffffffe0002024e4:	fdc42783          	lw	a5,-36(s0)
ffffffe0002024e8:	0017879b          	addiw	a5,a5,1
ffffffe0002024ec:	fcf42e23          	sw	a5,-36(s0)
ffffffe0002024f0:	f9043783          	ld	a5,-112(s0)
ffffffe0002024f4:	00c7a703          	lw	a4,12(a5)
ffffffe0002024f8:	fd744783          	lbu	a5,-41(s0)
ffffffe0002024fc:	0007879b          	sext.w	a5,a5
ffffffe000202500:	40f707bb          	subw	a5,a4,a5
ffffffe000202504:	0007871b          	sext.w	a4,a5
ffffffe000202508:	fdc42783          	lw	a5,-36(s0)
ffffffe00020250c:	0007879b          	sext.w	a5,a5
ffffffe000202510:	fae7cee3          	blt	a5,a4,ffffffe0002024cc <print_dec_int+0x254>
    }

    for (int i = decdigits - 1; i >= 0; i--) {
ffffffe000202514:	fe842783          	lw	a5,-24(s0)
ffffffe000202518:	fff7879b          	addiw	a5,a5,-1
ffffffe00020251c:	fcf42c23          	sw	a5,-40(s0)
ffffffe000202520:	03c0006f          	j	ffffffe00020255c <print_dec_int+0x2e4>
        putch(buf[i]);
ffffffe000202524:	fd842783          	lw	a5,-40(s0)
ffffffe000202528:	ff078793          	addi	a5,a5,-16
ffffffe00020252c:	008787b3          	add	a5,a5,s0
ffffffe000202530:	fc87c783          	lbu	a5,-56(a5)
ffffffe000202534:	0007871b          	sext.w	a4,a5
ffffffe000202538:	fa843783          	ld	a5,-88(s0)
ffffffe00020253c:	00070513          	mv	a0,a4
ffffffe000202540:	000780e7          	jalr	a5
        ++written;
ffffffe000202544:	fe442783          	lw	a5,-28(s0)
ffffffe000202548:	0017879b          	addiw	a5,a5,1
ffffffe00020254c:	fef42223          	sw	a5,-28(s0)
    for (int i = decdigits - 1; i >= 0; i--) {
ffffffe000202550:	fd842783          	lw	a5,-40(s0)
ffffffe000202554:	fff7879b          	addiw	a5,a5,-1
ffffffe000202558:	fcf42c23          	sw	a5,-40(s0)
ffffffe00020255c:	fd842783          	lw	a5,-40(s0)
ffffffe000202560:	0007879b          	sext.w	a5,a5
ffffffe000202564:	fc07d0e3          	bgez	a5,ffffffe000202524 <print_dec_int+0x2ac>
    }

    return written;
ffffffe000202568:	fe442783          	lw	a5,-28(s0)
}
ffffffe00020256c:	00078513          	mv	a0,a5
ffffffe000202570:	06813083          	ld	ra,104(sp)
ffffffe000202574:	06013403          	ld	s0,96(sp)
ffffffe000202578:	07010113          	addi	sp,sp,112
ffffffe00020257c:	00008067          	ret

ffffffe000202580 <vprintfmt>:

int vprintfmt(int (*putch)(int), const char *fmt, va_list vl) {
ffffffe000202580:	f4010113          	addi	sp,sp,-192
ffffffe000202584:	0a113c23          	sd	ra,184(sp)
ffffffe000202588:	0a813823          	sd	s0,176(sp)
ffffffe00020258c:	0c010413          	addi	s0,sp,192
ffffffe000202590:	f4a43c23          	sd	a0,-168(s0)
ffffffe000202594:	f4b43823          	sd	a1,-176(s0)
ffffffe000202598:	f4c43423          	sd	a2,-184(s0)
    static const char lowerxdigits[] = "0123456789abcdef";
    static const char upperxdigits[] = "0123456789ABCDEF";

    struct fmt_flags flags = {};
ffffffe00020259c:	f8043023          	sd	zero,-128(s0)
ffffffe0002025a0:	f8043423          	sd	zero,-120(s0)

    int written = 0;
ffffffe0002025a4:	fe042623          	sw	zero,-20(s0)

    for (; *fmt; fmt++) {
ffffffe0002025a8:	7a40006f          	j	ffffffe000202d4c <vprintfmt+0x7cc>
        if (flags.in_format) {
ffffffe0002025ac:	f8044783          	lbu	a5,-128(s0)
ffffffe0002025b0:	72078e63          	beqz	a5,ffffffe000202cec <vprintfmt+0x76c>
            if (*fmt == '#') {
ffffffe0002025b4:	f5043783          	ld	a5,-176(s0)
ffffffe0002025b8:	0007c783          	lbu	a5,0(a5)
ffffffe0002025bc:	00078713          	mv	a4,a5
ffffffe0002025c0:	02300793          	li	a5,35
ffffffe0002025c4:	00f71863          	bne	a4,a5,ffffffe0002025d4 <vprintfmt+0x54>
                flags.sharpflag = true;
ffffffe0002025c8:	00100793          	li	a5,1
ffffffe0002025cc:	f8f40123          	sb	a5,-126(s0)
ffffffe0002025d0:	7700006f          	j	ffffffe000202d40 <vprintfmt+0x7c0>
            } else if (*fmt == '0') {
ffffffe0002025d4:	f5043783          	ld	a5,-176(s0)
ffffffe0002025d8:	0007c783          	lbu	a5,0(a5)
ffffffe0002025dc:	00078713          	mv	a4,a5
ffffffe0002025e0:	03000793          	li	a5,48
ffffffe0002025e4:	00f71863          	bne	a4,a5,ffffffe0002025f4 <vprintfmt+0x74>
                flags.zeroflag = true;
ffffffe0002025e8:	00100793          	li	a5,1
ffffffe0002025ec:	f8f401a3          	sb	a5,-125(s0)
ffffffe0002025f0:	7500006f          	j	ffffffe000202d40 <vprintfmt+0x7c0>
            } else if (*fmt == 'l' || *fmt == 'z' || *fmt == 't' || *fmt == 'j') {
ffffffe0002025f4:	f5043783          	ld	a5,-176(s0)
ffffffe0002025f8:	0007c783          	lbu	a5,0(a5)
ffffffe0002025fc:	00078713          	mv	a4,a5
ffffffe000202600:	06c00793          	li	a5,108
ffffffe000202604:	04f70063          	beq	a4,a5,ffffffe000202644 <vprintfmt+0xc4>
ffffffe000202608:	f5043783          	ld	a5,-176(s0)
ffffffe00020260c:	0007c783          	lbu	a5,0(a5)
ffffffe000202610:	00078713          	mv	a4,a5
ffffffe000202614:	07a00793          	li	a5,122
ffffffe000202618:	02f70663          	beq	a4,a5,ffffffe000202644 <vprintfmt+0xc4>
ffffffe00020261c:	f5043783          	ld	a5,-176(s0)
ffffffe000202620:	0007c783          	lbu	a5,0(a5)
ffffffe000202624:	00078713          	mv	a4,a5
ffffffe000202628:	07400793          	li	a5,116
ffffffe00020262c:	00f70c63          	beq	a4,a5,ffffffe000202644 <vprintfmt+0xc4>
ffffffe000202630:	f5043783          	ld	a5,-176(s0)
ffffffe000202634:	0007c783          	lbu	a5,0(a5)
ffffffe000202638:	00078713          	mv	a4,a5
ffffffe00020263c:	06a00793          	li	a5,106
ffffffe000202640:	00f71863          	bne	a4,a5,ffffffe000202650 <vprintfmt+0xd0>
                // l: long, z: size_t, t: ptrdiff_t, j: intmax_t
                flags.longflag = true;
ffffffe000202644:	00100793          	li	a5,1
ffffffe000202648:	f8f400a3          	sb	a5,-127(s0)
ffffffe00020264c:	6f40006f          	j	ffffffe000202d40 <vprintfmt+0x7c0>
            } else if (*fmt == '+') {
ffffffe000202650:	f5043783          	ld	a5,-176(s0)
ffffffe000202654:	0007c783          	lbu	a5,0(a5)
ffffffe000202658:	00078713          	mv	a4,a5
ffffffe00020265c:	02b00793          	li	a5,43
ffffffe000202660:	00f71863          	bne	a4,a5,ffffffe000202670 <vprintfmt+0xf0>
                flags.sign = true;
ffffffe000202664:	00100793          	li	a5,1
ffffffe000202668:	f8f402a3          	sb	a5,-123(s0)
ffffffe00020266c:	6d40006f          	j	ffffffe000202d40 <vprintfmt+0x7c0>
            } else if (*fmt == ' ') {
ffffffe000202670:	f5043783          	ld	a5,-176(s0)
ffffffe000202674:	0007c783          	lbu	a5,0(a5)
ffffffe000202678:	00078713          	mv	a4,a5
ffffffe00020267c:	02000793          	li	a5,32
ffffffe000202680:	00f71863          	bne	a4,a5,ffffffe000202690 <vprintfmt+0x110>
                flags.spaceflag = true;
ffffffe000202684:	00100793          	li	a5,1
ffffffe000202688:	f8f40223          	sb	a5,-124(s0)
ffffffe00020268c:	6b40006f          	j	ffffffe000202d40 <vprintfmt+0x7c0>
            } else if (*fmt == '*') {
ffffffe000202690:	f5043783          	ld	a5,-176(s0)
ffffffe000202694:	0007c783          	lbu	a5,0(a5)
ffffffe000202698:	00078713          	mv	a4,a5
ffffffe00020269c:	02a00793          	li	a5,42
ffffffe0002026a0:	00f71e63          	bne	a4,a5,ffffffe0002026bc <vprintfmt+0x13c>
                flags.width = va_arg(vl, int);
ffffffe0002026a4:	f4843783          	ld	a5,-184(s0)
ffffffe0002026a8:	00878713          	addi	a4,a5,8
ffffffe0002026ac:	f4e43423          	sd	a4,-184(s0)
ffffffe0002026b0:	0007a783          	lw	a5,0(a5)
ffffffe0002026b4:	f8f42423          	sw	a5,-120(s0)
ffffffe0002026b8:	6880006f          	j	ffffffe000202d40 <vprintfmt+0x7c0>
            } else if (*fmt >= '1' && *fmt <= '9') {
ffffffe0002026bc:	f5043783          	ld	a5,-176(s0)
ffffffe0002026c0:	0007c783          	lbu	a5,0(a5)
ffffffe0002026c4:	00078713          	mv	a4,a5
ffffffe0002026c8:	03000793          	li	a5,48
ffffffe0002026cc:	04e7f663          	bgeu	a5,a4,ffffffe000202718 <vprintfmt+0x198>
ffffffe0002026d0:	f5043783          	ld	a5,-176(s0)
ffffffe0002026d4:	0007c783          	lbu	a5,0(a5)
ffffffe0002026d8:	00078713          	mv	a4,a5
ffffffe0002026dc:	03900793          	li	a5,57
ffffffe0002026e0:	02e7ec63          	bltu	a5,a4,ffffffe000202718 <vprintfmt+0x198>
                flags.width = strtol(fmt, (char **)&fmt, 10);
ffffffe0002026e4:	f5043783          	ld	a5,-176(s0)
ffffffe0002026e8:	f5040713          	addi	a4,s0,-176
ffffffe0002026ec:	00a00613          	li	a2,10
ffffffe0002026f0:	00070593          	mv	a1,a4
ffffffe0002026f4:	00078513          	mv	a0,a5
ffffffe0002026f8:	88dff0ef          	jal	ffffffe000201f84 <strtol>
ffffffe0002026fc:	00050793          	mv	a5,a0
ffffffe000202700:	0007879b          	sext.w	a5,a5
ffffffe000202704:	f8f42423          	sw	a5,-120(s0)
                fmt--;
ffffffe000202708:	f5043783          	ld	a5,-176(s0)
ffffffe00020270c:	fff78793          	addi	a5,a5,-1
ffffffe000202710:	f4f43823          	sd	a5,-176(s0)
ffffffe000202714:	62c0006f          	j	ffffffe000202d40 <vprintfmt+0x7c0>
            } else if (*fmt == '.') {
ffffffe000202718:	f5043783          	ld	a5,-176(s0)
ffffffe00020271c:	0007c783          	lbu	a5,0(a5)
ffffffe000202720:	00078713          	mv	a4,a5
ffffffe000202724:	02e00793          	li	a5,46
ffffffe000202728:	06f71863          	bne	a4,a5,ffffffe000202798 <vprintfmt+0x218>
                fmt++;
ffffffe00020272c:	f5043783          	ld	a5,-176(s0)
ffffffe000202730:	00178793          	addi	a5,a5,1
ffffffe000202734:	f4f43823          	sd	a5,-176(s0)
                if (*fmt == '*') {
ffffffe000202738:	f5043783          	ld	a5,-176(s0)
ffffffe00020273c:	0007c783          	lbu	a5,0(a5)
ffffffe000202740:	00078713          	mv	a4,a5
ffffffe000202744:	02a00793          	li	a5,42
ffffffe000202748:	00f71e63          	bne	a4,a5,ffffffe000202764 <vprintfmt+0x1e4>
                    flags.prec = va_arg(vl, int);
ffffffe00020274c:	f4843783          	ld	a5,-184(s0)
ffffffe000202750:	00878713          	addi	a4,a5,8
ffffffe000202754:	f4e43423          	sd	a4,-184(s0)
ffffffe000202758:	0007a783          	lw	a5,0(a5)
ffffffe00020275c:	f8f42623          	sw	a5,-116(s0)
ffffffe000202760:	5e00006f          	j	ffffffe000202d40 <vprintfmt+0x7c0>
                } else {
                    flags.prec = strtol(fmt, (char **)&fmt, 10);
ffffffe000202764:	f5043783          	ld	a5,-176(s0)
ffffffe000202768:	f5040713          	addi	a4,s0,-176
ffffffe00020276c:	00a00613          	li	a2,10
ffffffe000202770:	00070593          	mv	a1,a4
ffffffe000202774:	00078513          	mv	a0,a5
ffffffe000202778:	80dff0ef          	jal	ffffffe000201f84 <strtol>
ffffffe00020277c:	00050793          	mv	a5,a0
ffffffe000202780:	0007879b          	sext.w	a5,a5
ffffffe000202784:	f8f42623          	sw	a5,-116(s0)
                    fmt--;
ffffffe000202788:	f5043783          	ld	a5,-176(s0)
ffffffe00020278c:	fff78793          	addi	a5,a5,-1
ffffffe000202790:	f4f43823          	sd	a5,-176(s0)
ffffffe000202794:	5ac0006f          	j	ffffffe000202d40 <vprintfmt+0x7c0>
                }
            } else if (*fmt == 'x' || *fmt == 'X' || *fmt == 'p') {
ffffffe000202798:	f5043783          	ld	a5,-176(s0)
ffffffe00020279c:	0007c783          	lbu	a5,0(a5)
ffffffe0002027a0:	00078713          	mv	a4,a5
ffffffe0002027a4:	07800793          	li	a5,120
ffffffe0002027a8:	02f70663          	beq	a4,a5,ffffffe0002027d4 <vprintfmt+0x254>
ffffffe0002027ac:	f5043783          	ld	a5,-176(s0)
ffffffe0002027b0:	0007c783          	lbu	a5,0(a5)
ffffffe0002027b4:	00078713          	mv	a4,a5
ffffffe0002027b8:	05800793          	li	a5,88
ffffffe0002027bc:	00f70c63          	beq	a4,a5,ffffffe0002027d4 <vprintfmt+0x254>
ffffffe0002027c0:	f5043783          	ld	a5,-176(s0)
ffffffe0002027c4:	0007c783          	lbu	a5,0(a5)
ffffffe0002027c8:	00078713          	mv	a4,a5
ffffffe0002027cc:	07000793          	li	a5,112
ffffffe0002027d0:	30f71263          	bne	a4,a5,ffffffe000202ad4 <vprintfmt+0x554>
                bool is_long = *fmt == 'p' || flags.longflag;
ffffffe0002027d4:	f5043783          	ld	a5,-176(s0)
ffffffe0002027d8:	0007c783          	lbu	a5,0(a5)
ffffffe0002027dc:	00078713          	mv	a4,a5
ffffffe0002027e0:	07000793          	li	a5,112
ffffffe0002027e4:	00f70663          	beq	a4,a5,ffffffe0002027f0 <vprintfmt+0x270>
ffffffe0002027e8:	f8144783          	lbu	a5,-127(s0)
ffffffe0002027ec:	00078663          	beqz	a5,ffffffe0002027f8 <vprintfmt+0x278>
ffffffe0002027f0:	00100793          	li	a5,1
ffffffe0002027f4:	0080006f          	j	ffffffe0002027fc <vprintfmt+0x27c>
ffffffe0002027f8:	00000793          	li	a5,0
ffffffe0002027fc:	faf403a3          	sb	a5,-89(s0)
ffffffe000202800:	fa744783          	lbu	a5,-89(s0)
ffffffe000202804:	0017f793          	andi	a5,a5,1
ffffffe000202808:	faf403a3          	sb	a5,-89(s0)

                unsigned long num = is_long ? va_arg(vl, unsigned long) : va_arg(vl, unsigned int);
ffffffe00020280c:	fa744783          	lbu	a5,-89(s0)
ffffffe000202810:	0ff7f793          	zext.b	a5,a5
ffffffe000202814:	00078c63          	beqz	a5,ffffffe00020282c <vprintfmt+0x2ac>
ffffffe000202818:	f4843783          	ld	a5,-184(s0)
ffffffe00020281c:	00878713          	addi	a4,a5,8
ffffffe000202820:	f4e43423          	sd	a4,-184(s0)
ffffffe000202824:	0007b783          	ld	a5,0(a5)
ffffffe000202828:	01c0006f          	j	ffffffe000202844 <vprintfmt+0x2c4>
ffffffe00020282c:	f4843783          	ld	a5,-184(s0)
ffffffe000202830:	00878713          	addi	a4,a5,8
ffffffe000202834:	f4e43423          	sd	a4,-184(s0)
ffffffe000202838:	0007a783          	lw	a5,0(a5)
ffffffe00020283c:	02079793          	slli	a5,a5,0x20
ffffffe000202840:	0207d793          	srli	a5,a5,0x20
ffffffe000202844:	fef43023          	sd	a5,-32(s0)

                if (flags.prec == 0 && num == 0 && *fmt != 'p') {
ffffffe000202848:	f8c42783          	lw	a5,-116(s0)
ffffffe00020284c:	02079463          	bnez	a5,ffffffe000202874 <vprintfmt+0x2f4>
ffffffe000202850:	fe043783          	ld	a5,-32(s0)
ffffffe000202854:	02079063          	bnez	a5,ffffffe000202874 <vprintfmt+0x2f4>
ffffffe000202858:	f5043783          	ld	a5,-176(s0)
ffffffe00020285c:	0007c783          	lbu	a5,0(a5)
ffffffe000202860:	00078713          	mv	a4,a5
ffffffe000202864:	07000793          	li	a5,112
ffffffe000202868:	00f70663          	beq	a4,a5,ffffffe000202874 <vprintfmt+0x2f4>
                    flags.in_format = false;
ffffffe00020286c:	f8040023          	sb	zero,-128(s0)
ffffffe000202870:	4d00006f          	j	ffffffe000202d40 <vprintfmt+0x7c0>
                    continue;
                }

                // 0x prefix for pointers, or, if # flag is set and non-zero
                bool prefix = *fmt == 'p' || (flags.sharpflag && num != 0);
ffffffe000202874:	f5043783          	ld	a5,-176(s0)
ffffffe000202878:	0007c783          	lbu	a5,0(a5)
ffffffe00020287c:	00078713          	mv	a4,a5
ffffffe000202880:	07000793          	li	a5,112
ffffffe000202884:	00f70a63          	beq	a4,a5,ffffffe000202898 <vprintfmt+0x318>
ffffffe000202888:	f8244783          	lbu	a5,-126(s0)
ffffffe00020288c:	00078a63          	beqz	a5,ffffffe0002028a0 <vprintfmt+0x320>
ffffffe000202890:	fe043783          	ld	a5,-32(s0)
ffffffe000202894:	00078663          	beqz	a5,ffffffe0002028a0 <vprintfmt+0x320>
ffffffe000202898:	00100793          	li	a5,1
ffffffe00020289c:	0080006f          	j	ffffffe0002028a4 <vprintfmt+0x324>
ffffffe0002028a0:	00000793          	li	a5,0
ffffffe0002028a4:	faf40323          	sb	a5,-90(s0)
ffffffe0002028a8:	fa644783          	lbu	a5,-90(s0)
ffffffe0002028ac:	0017f793          	andi	a5,a5,1
ffffffe0002028b0:	faf40323          	sb	a5,-90(s0)

                int hexdigits = 0;
ffffffe0002028b4:	fc042e23          	sw	zero,-36(s0)
                const char *xdigits = *fmt == 'X' ? upperxdigits : lowerxdigits;
ffffffe0002028b8:	f5043783          	ld	a5,-176(s0)
ffffffe0002028bc:	0007c783          	lbu	a5,0(a5)
ffffffe0002028c0:	00078713          	mv	a4,a5
ffffffe0002028c4:	05800793          	li	a5,88
ffffffe0002028c8:	00f71863          	bne	a4,a5,ffffffe0002028d8 <vprintfmt+0x358>
ffffffe0002028cc:	00001797          	auipc	a5,0x1
ffffffe0002028d0:	a2478793          	addi	a5,a5,-1500 # ffffffe0002032f0 <upperxdigits.1>
ffffffe0002028d4:	00c0006f          	j	ffffffe0002028e0 <vprintfmt+0x360>
ffffffe0002028d8:	00001797          	auipc	a5,0x1
ffffffe0002028dc:	a3078793          	addi	a5,a5,-1488 # ffffffe000203308 <lowerxdigits.0>
ffffffe0002028e0:	f8f43c23          	sd	a5,-104(s0)
                char buf[2 * sizeof(unsigned long)];

                do {
                    buf[hexdigits++] = xdigits[num & 0xf];
ffffffe0002028e4:	fe043783          	ld	a5,-32(s0)
ffffffe0002028e8:	00f7f793          	andi	a5,a5,15
ffffffe0002028ec:	f9843703          	ld	a4,-104(s0)
ffffffe0002028f0:	00f70733          	add	a4,a4,a5
ffffffe0002028f4:	fdc42783          	lw	a5,-36(s0)
ffffffe0002028f8:	0017869b          	addiw	a3,a5,1
ffffffe0002028fc:	fcd42e23          	sw	a3,-36(s0)
ffffffe000202900:	00074703          	lbu	a4,0(a4)
ffffffe000202904:	ff078793          	addi	a5,a5,-16
ffffffe000202908:	008787b3          	add	a5,a5,s0
ffffffe00020290c:	f8e78023          	sb	a4,-128(a5)
                    num >>= 4;
ffffffe000202910:	fe043783          	ld	a5,-32(s0)
ffffffe000202914:	0047d793          	srli	a5,a5,0x4
ffffffe000202918:	fef43023          	sd	a5,-32(s0)
                } while (num);
ffffffe00020291c:	fe043783          	ld	a5,-32(s0)
ffffffe000202920:	fc0792e3          	bnez	a5,ffffffe0002028e4 <vprintfmt+0x364>

                if (flags.prec == -1 && flags.zeroflag) {
ffffffe000202924:	f8c42783          	lw	a5,-116(s0)
ffffffe000202928:	00078713          	mv	a4,a5
ffffffe00020292c:	fff00793          	li	a5,-1
ffffffe000202930:	02f71663          	bne	a4,a5,ffffffe00020295c <vprintfmt+0x3dc>
ffffffe000202934:	f8344783          	lbu	a5,-125(s0)
ffffffe000202938:	02078263          	beqz	a5,ffffffe00020295c <vprintfmt+0x3dc>
                    flags.prec = flags.width - 2 * prefix;
ffffffe00020293c:	f8842703          	lw	a4,-120(s0)
ffffffe000202940:	fa644783          	lbu	a5,-90(s0)
ffffffe000202944:	0007879b          	sext.w	a5,a5
ffffffe000202948:	0017979b          	slliw	a5,a5,0x1
ffffffe00020294c:	0007879b          	sext.w	a5,a5
ffffffe000202950:	40f707bb          	subw	a5,a4,a5
ffffffe000202954:	0007879b          	sext.w	a5,a5
ffffffe000202958:	f8f42623          	sw	a5,-116(s0)
                }

                for (int i = flags.width - 2 * prefix - __MAX(hexdigits, flags.prec); i > 0; i--) {
ffffffe00020295c:	f8842703          	lw	a4,-120(s0)
ffffffe000202960:	fa644783          	lbu	a5,-90(s0)
ffffffe000202964:	0007879b          	sext.w	a5,a5
ffffffe000202968:	0017979b          	slliw	a5,a5,0x1
ffffffe00020296c:	0007879b          	sext.w	a5,a5
ffffffe000202970:	40f707bb          	subw	a5,a4,a5
ffffffe000202974:	0007871b          	sext.w	a4,a5
ffffffe000202978:	fdc42783          	lw	a5,-36(s0)
ffffffe00020297c:	f8f42a23          	sw	a5,-108(s0)
ffffffe000202980:	f8c42783          	lw	a5,-116(s0)
ffffffe000202984:	f8f42823          	sw	a5,-112(s0)
ffffffe000202988:	f9442783          	lw	a5,-108(s0)
ffffffe00020298c:	00078593          	mv	a1,a5
ffffffe000202990:	f9042783          	lw	a5,-112(s0)
ffffffe000202994:	00078613          	mv	a2,a5
ffffffe000202998:	0006069b          	sext.w	a3,a2
ffffffe00020299c:	0005879b          	sext.w	a5,a1
ffffffe0002029a0:	00f6d463          	bge	a3,a5,ffffffe0002029a8 <vprintfmt+0x428>
ffffffe0002029a4:	00058613          	mv	a2,a1
ffffffe0002029a8:	0006079b          	sext.w	a5,a2
ffffffe0002029ac:	40f707bb          	subw	a5,a4,a5
ffffffe0002029b0:	fcf42c23          	sw	a5,-40(s0)
ffffffe0002029b4:	0280006f          	j	ffffffe0002029dc <vprintfmt+0x45c>
                    putch(' ');
ffffffe0002029b8:	f5843783          	ld	a5,-168(s0)
ffffffe0002029bc:	02000513          	li	a0,32
ffffffe0002029c0:	000780e7          	jalr	a5
                    ++written;
ffffffe0002029c4:	fec42783          	lw	a5,-20(s0)
ffffffe0002029c8:	0017879b          	addiw	a5,a5,1
ffffffe0002029cc:	fef42623          	sw	a5,-20(s0)
                for (int i = flags.width - 2 * prefix - __MAX(hexdigits, flags.prec); i > 0; i--) {
ffffffe0002029d0:	fd842783          	lw	a5,-40(s0)
ffffffe0002029d4:	fff7879b          	addiw	a5,a5,-1
ffffffe0002029d8:	fcf42c23          	sw	a5,-40(s0)
ffffffe0002029dc:	fd842783          	lw	a5,-40(s0)
ffffffe0002029e0:	0007879b          	sext.w	a5,a5
ffffffe0002029e4:	fcf04ae3          	bgtz	a5,ffffffe0002029b8 <vprintfmt+0x438>
                }

                if (prefix) {
ffffffe0002029e8:	fa644783          	lbu	a5,-90(s0)
ffffffe0002029ec:	0ff7f793          	zext.b	a5,a5
ffffffe0002029f0:	04078463          	beqz	a5,ffffffe000202a38 <vprintfmt+0x4b8>
                    putch('0');
ffffffe0002029f4:	f5843783          	ld	a5,-168(s0)
ffffffe0002029f8:	03000513          	li	a0,48
ffffffe0002029fc:	000780e7          	jalr	a5
                    putch(*fmt == 'X' ? 'X' : 'x');
ffffffe000202a00:	f5043783          	ld	a5,-176(s0)
ffffffe000202a04:	0007c783          	lbu	a5,0(a5)
ffffffe000202a08:	00078713          	mv	a4,a5
ffffffe000202a0c:	05800793          	li	a5,88
ffffffe000202a10:	00f71663          	bne	a4,a5,ffffffe000202a1c <vprintfmt+0x49c>
ffffffe000202a14:	05800793          	li	a5,88
ffffffe000202a18:	0080006f          	j	ffffffe000202a20 <vprintfmt+0x4a0>
ffffffe000202a1c:	07800793          	li	a5,120
ffffffe000202a20:	f5843703          	ld	a4,-168(s0)
ffffffe000202a24:	00078513          	mv	a0,a5
ffffffe000202a28:	000700e7          	jalr	a4
                    written += 2;
ffffffe000202a2c:	fec42783          	lw	a5,-20(s0)
ffffffe000202a30:	0027879b          	addiw	a5,a5,2
ffffffe000202a34:	fef42623          	sw	a5,-20(s0)
                }

                for (int i = hexdigits; i < flags.prec; i++) {
ffffffe000202a38:	fdc42783          	lw	a5,-36(s0)
ffffffe000202a3c:	fcf42a23          	sw	a5,-44(s0)
ffffffe000202a40:	0280006f          	j	ffffffe000202a68 <vprintfmt+0x4e8>
                    putch('0');
ffffffe000202a44:	f5843783          	ld	a5,-168(s0)
ffffffe000202a48:	03000513          	li	a0,48
ffffffe000202a4c:	000780e7          	jalr	a5
                    ++written;
ffffffe000202a50:	fec42783          	lw	a5,-20(s0)
ffffffe000202a54:	0017879b          	addiw	a5,a5,1
ffffffe000202a58:	fef42623          	sw	a5,-20(s0)
                for (int i = hexdigits; i < flags.prec; i++) {
ffffffe000202a5c:	fd442783          	lw	a5,-44(s0)
ffffffe000202a60:	0017879b          	addiw	a5,a5,1
ffffffe000202a64:	fcf42a23          	sw	a5,-44(s0)
ffffffe000202a68:	f8c42703          	lw	a4,-116(s0)
ffffffe000202a6c:	fd442783          	lw	a5,-44(s0)
ffffffe000202a70:	0007879b          	sext.w	a5,a5
ffffffe000202a74:	fce7c8e3          	blt	a5,a4,ffffffe000202a44 <vprintfmt+0x4c4>
                }

                for (int i = hexdigits - 1; i >= 0; i--) {
ffffffe000202a78:	fdc42783          	lw	a5,-36(s0)
ffffffe000202a7c:	fff7879b          	addiw	a5,a5,-1
ffffffe000202a80:	fcf42823          	sw	a5,-48(s0)
ffffffe000202a84:	03c0006f          	j	ffffffe000202ac0 <vprintfmt+0x540>
                    putch(buf[i]);
ffffffe000202a88:	fd042783          	lw	a5,-48(s0)
ffffffe000202a8c:	ff078793          	addi	a5,a5,-16
ffffffe000202a90:	008787b3          	add	a5,a5,s0
ffffffe000202a94:	f807c783          	lbu	a5,-128(a5)
ffffffe000202a98:	0007871b          	sext.w	a4,a5
ffffffe000202a9c:	f5843783          	ld	a5,-168(s0)
ffffffe000202aa0:	00070513          	mv	a0,a4
ffffffe000202aa4:	000780e7          	jalr	a5
                    ++written;
ffffffe000202aa8:	fec42783          	lw	a5,-20(s0)
ffffffe000202aac:	0017879b          	addiw	a5,a5,1
ffffffe000202ab0:	fef42623          	sw	a5,-20(s0)
                for (int i = hexdigits - 1; i >= 0; i--) {
ffffffe000202ab4:	fd042783          	lw	a5,-48(s0)
ffffffe000202ab8:	fff7879b          	addiw	a5,a5,-1
ffffffe000202abc:	fcf42823          	sw	a5,-48(s0)
ffffffe000202ac0:	fd042783          	lw	a5,-48(s0)
ffffffe000202ac4:	0007879b          	sext.w	a5,a5
ffffffe000202ac8:	fc07d0e3          	bgez	a5,ffffffe000202a88 <vprintfmt+0x508>
                }

                flags.in_format = false;
ffffffe000202acc:	f8040023          	sb	zero,-128(s0)
            } else if (*fmt == 'x' || *fmt == 'X' || *fmt == 'p') {
ffffffe000202ad0:	2700006f          	j	ffffffe000202d40 <vprintfmt+0x7c0>
            } else if (*fmt == 'd' || *fmt == 'i' || *fmt == 'u') {
ffffffe000202ad4:	f5043783          	ld	a5,-176(s0)
ffffffe000202ad8:	0007c783          	lbu	a5,0(a5)
ffffffe000202adc:	00078713          	mv	a4,a5
ffffffe000202ae0:	06400793          	li	a5,100
ffffffe000202ae4:	02f70663          	beq	a4,a5,ffffffe000202b10 <vprintfmt+0x590>
ffffffe000202ae8:	f5043783          	ld	a5,-176(s0)
ffffffe000202aec:	0007c783          	lbu	a5,0(a5)
ffffffe000202af0:	00078713          	mv	a4,a5
ffffffe000202af4:	06900793          	li	a5,105
ffffffe000202af8:	00f70c63          	beq	a4,a5,ffffffe000202b10 <vprintfmt+0x590>
ffffffe000202afc:	f5043783          	ld	a5,-176(s0)
ffffffe000202b00:	0007c783          	lbu	a5,0(a5)
ffffffe000202b04:	00078713          	mv	a4,a5
ffffffe000202b08:	07500793          	li	a5,117
ffffffe000202b0c:	08f71063          	bne	a4,a5,ffffffe000202b8c <vprintfmt+0x60c>
                long num = flags.longflag ? va_arg(vl, long) : va_arg(vl, int);
ffffffe000202b10:	f8144783          	lbu	a5,-127(s0)
ffffffe000202b14:	00078c63          	beqz	a5,ffffffe000202b2c <vprintfmt+0x5ac>
ffffffe000202b18:	f4843783          	ld	a5,-184(s0)
ffffffe000202b1c:	00878713          	addi	a4,a5,8
ffffffe000202b20:	f4e43423          	sd	a4,-184(s0)
ffffffe000202b24:	0007b783          	ld	a5,0(a5)
ffffffe000202b28:	0140006f          	j	ffffffe000202b3c <vprintfmt+0x5bc>
ffffffe000202b2c:	f4843783          	ld	a5,-184(s0)
ffffffe000202b30:	00878713          	addi	a4,a5,8
ffffffe000202b34:	f4e43423          	sd	a4,-184(s0)
ffffffe000202b38:	0007a783          	lw	a5,0(a5)
ffffffe000202b3c:	faf43423          	sd	a5,-88(s0)

                written += print_dec_int(putch, num, *fmt != 'u', &flags);
ffffffe000202b40:	fa843583          	ld	a1,-88(s0)
ffffffe000202b44:	f5043783          	ld	a5,-176(s0)
ffffffe000202b48:	0007c783          	lbu	a5,0(a5)
ffffffe000202b4c:	0007871b          	sext.w	a4,a5
ffffffe000202b50:	07500793          	li	a5,117
ffffffe000202b54:	40f707b3          	sub	a5,a4,a5
ffffffe000202b58:	00f037b3          	snez	a5,a5
ffffffe000202b5c:	0ff7f793          	zext.b	a5,a5
ffffffe000202b60:	f8040713          	addi	a4,s0,-128
ffffffe000202b64:	00070693          	mv	a3,a4
ffffffe000202b68:	00078613          	mv	a2,a5
ffffffe000202b6c:	f5843503          	ld	a0,-168(s0)
ffffffe000202b70:	f08ff0ef          	jal	ffffffe000202278 <print_dec_int>
ffffffe000202b74:	00050793          	mv	a5,a0
ffffffe000202b78:	fec42703          	lw	a4,-20(s0)
ffffffe000202b7c:	00f707bb          	addw	a5,a4,a5
ffffffe000202b80:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000202b84:	f8040023          	sb	zero,-128(s0)
            } else if (*fmt == 'd' || *fmt == 'i' || *fmt == 'u') {
ffffffe000202b88:	1b80006f          	j	ffffffe000202d40 <vprintfmt+0x7c0>
            } else if (*fmt == 'n') {
ffffffe000202b8c:	f5043783          	ld	a5,-176(s0)
ffffffe000202b90:	0007c783          	lbu	a5,0(a5)
ffffffe000202b94:	00078713          	mv	a4,a5
ffffffe000202b98:	06e00793          	li	a5,110
ffffffe000202b9c:	04f71c63          	bne	a4,a5,ffffffe000202bf4 <vprintfmt+0x674>
                if (flags.longflag) {
ffffffe000202ba0:	f8144783          	lbu	a5,-127(s0)
ffffffe000202ba4:	02078463          	beqz	a5,ffffffe000202bcc <vprintfmt+0x64c>
                    long *n = va_arg(vl, long *);
ffffffe000202ba8:	f4843783          	ld	a5,-184(s0)
ffffffe000202bac:	00878713          	addi	a4,a5,8
ffffffe000202bb0:	f4e43423          	sd	a4,-184(s0)
ffffffe000202bb4:	0007b783          	ld	a5,0(a5)
ffffffe000202bb8:	faf43823          	sd	a5,-80(s0)
                    *n = written;
ffffffe000202bbc:	fec42703          	lw	a4,-20(s0)
ffffffe000202bc0:	fb043783          	ld	a5,-80(s0)
ffffffe000202bc4:	00e7b023          	sd	a4,0(a5)
ffffffe000202bc8:	0240006f          	j	ffffffe000202bec <vprintfmt+0x66c>
                } else {
                    int *n = va_arg(vl, int *);
ffffffe000202bcc:	f4843783          	ld	a5,-184(s0)
ffffffe000202bd0:	00878713          	addi	a4,a5,8
ffffffe000202bd4:	f4e43423          	sd	a4,-184(s0)
ffffffe000202bd8:	0007b783          	ld	a5,0(a5)
ffffffe000202bdc:	faf43c23          	sd	a5,-72(s0)
                    *n = written;
ffffffe000202be0:	fb843783          	ld	a5,-72(s0)
ffffffe000202be4:	fec42703          	lw	a4,-20(s0)
ffffffe000202be8:	00e7a023          	sw	a4,0(a5)
                }
                flags.in_format = false;
ffffffe000202bec:	f8040023          	sb	zero,-128(s0)
ffffffe000202bf0:	1500006f          	j	ffffffe000202d40 <vprintfmt+0x7c0>
            } else if (*fmt == 's') {
ffffffe000202bf4:	f5043783          	ld	a5,-176(s0)
ffffffe000202bf8:	0007c783          	lbu	a5,0(a5)
ffffffe000202bfc:	00078713          	mv	a4,a5
ffffffe000202c00:	07300793          	li	a5,115
ffffffe000202c04:	02f71e63          	bne	a4,a5,ffffffe000202c40 <vprintfmt+0x6c0>
                const char *s = va_arg(vl, const char *);
ffffffe000202c08:	f4843783          	ld	a5,-184(s0)
ffffffe000202c0c:	00878713          	addi	a4,a5,8
ffffffe000202c10:	f4e43423          	sd	a4,-184(s0)
ffffffe000202c14:	0007b783          	ld	a5,0(a5)
ffffffe000202c18:	fcf43023          	sd	a5,-64(s0)
                written += puts_wo_nl(putch, s);
ffffffe000202c1c:	fc043583          	ld	a1,-64(s0)
ffffffe000202c20:	f5843503          	ld	a0,-168(s0)
ffffffe000202c24:	dccff0ef          	jal	ffffffe0002021f0 <puts_wo_nl>
ffffffe000202c28:	00050793          	mv	a5,a0
ffffffe000202c2c:	fec42703          	lw	a4,-20(s0)
ffffffe000202c30:	00f707bb          	addw	a5,a4,a5
ffffffe000202c34:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000202c38:	f8040023          	sb	zero,-128(s0)
ffffffe000202c3c:	1040006f          	j	ffffffe000202d40 <vprintfmt+0x7c0>
            } else if (*fmt == 'c') {
ffffffe000202c40:	f5043783          	ld	a5,-176(s0)
ffffffe000202c44:	0007c783          	lbu	a5,0(a5)
ffffffe000202c48:	00078713          	mv	a4,a5
ffffffe000202c4c:	06300793          	li	a5,99
ffffffe000202c50:	02f71e63          	bne	a4,a5,ffffffe000202c8c <vprintfmt+0x70c>
                int ch = va_arg(vl, int);
ffffffe000202c54:	f4843783          	ld	a5,-184(s0)
ffffffe000202c58:	00878713          	addi	a4,a5,8
ffffffe000202c5c:	f4e43423          	sd	a4,-184(s0)
ffffffe000202c60:	0007a783          	lw	a5,0(a5)
ffffffe000202c64:	fcf42623          	sw	a5,-52(s0)
                putch(ch);
ffffffe000202c68:	fcc42703          	lw	a4,-52(s0)
ffffffe000202c6c:	f5843783          	ld	a5,-168(s0)
ffffffe000202c70:	00070513          	mv	a0,a4
ffffffe000202c74:	000780e7          	jalr	a5
                ++written;
ffffffe000202c78:	fec42783          	lw	a5,-20(s0)
ffffffe000202c7c:	0017879b          	addiw	a5,a5,1
ffffffe000202c80:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000202c84:	f8040023          	sb	zero,-128(s0)
ffffffe000202c88:	0b80006f          	j	ffffffe000202d40 <vprintfmt+0x7c0>
            } else if (*fmt == '%') {
ffffffe000202c8c:	f5043783          	ld	a5,-176(s0)
ffffffe000202c90:	0007c783          	lbu	a5,0(a5)
ffffffe000202c94:	00078713          	mv	a4,a5
ffffffe000202c98:	02500793          	li	a5,37
ffffffe000202c9c:	02f71263          	bne	a4,a5,ffffffe000202cc0 <vprintfmt+0x740>
                putch('%');
ffffffe000202ca0:	f5843783          	ld	a5,-168(s0)
ffffffe000202ca4:	02500513          	li	a0,37
ffffffe000202ca8:	000780e7          	jalr	a5
                ++written;
ffffffe000202cac:	fec42783          	lw	a5,-20(s0)
ffffffe000202cb0:	0017879b          	addiw	a5,a5,1
ffffffe000202cb4:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000202cb8:	f8040023          	sb	zero,-128(s0)
ffffffe000202cbc:	0840006f          	j	ffffffe000202d40 <vprintfmt+0x7c0>
            } else {
                putch(*fmt);
ffffffe000202cc0:	f5043783          	ld	a5,-176(s0)
ffffffe000202cc4:	0007c783          	lbu	a5,0(a5)
ffffffe000202cc8:	0007871b          	sext.w	a4,a5
ffffffe000202ccc:	f5843783          	ld	a5,-168(s0)
ffffffe000202cd0:	00070513          	mv	a0,a4
ffffffe000202cd4:	000780e7          	jalr	a5
                ++written;
ffffffe000202cd8:	fec42783          	lw	a5,-20(s0)
ffffffe000202cdc:	0017879b          	addiw	a5,a5,1
ffffffe000202ce0:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000202ce4:	f8040023          	sb	zero,-128(s0)
ffffffe000202ce8:	0580006f          	j	ffffffe000202d40 <vprintfmt+0x7c0>
            }
        } else if (*fmt == '%') {
ffffffe000202cec:	f5043783          	ld	a5,-176(s0)
ffffffe000202cf0:	0007c783          	lbu	a5,0(a5)
ffffffe000202cf4:	00078713          	mv	a4,a5
ffffffe000202cf8:	02500793          	li	a5,37
ffffffe000202cfc:	02f71063          	bne	a4,a5,ffffffe000202d1c <vprintfmt+0x79c>
            flags = (struct fmt_flags) {.in_format = true, .prec = -1};
ffffffe000202d00:	f8043023          	sd	zero,-128(s0)
ffffffe000202d04:	f8043423          	sd	zero,-120(s0)
ffffffe000202d08:	00100793          	li	a5,1
ffffffe000202d0c:	f8f40023          	sb	a5,-128(s0)
ffffffe000202d10:	fff00793          	li	a5,-1
ffffffe000202d14:	f8f42623          	sw	a5,-116(s0)
ffffffe000202d18:	0280006f          	j	ffffffe000202d40 <vprintfmt+0x7c0>
        } else {
            putch(*fmt);
ffffffe000202d1c:	f5043783          	ld	a5,-176(s0)
ffffffe000202d20:	0007c783          	lbu	a5,0(a5)
ffffffe000202d24:	0007871b          	sext.w	a4,a5
ffffffe000202d28:	f5843783          	ld	a5,-168(s0)
ffffffe000202d2c:	00070513          	mv	a0,a4
ffffffe000202d30:	000780e7          	jalr	a5
            ++written;
ffffffe000202d34:	fec42783          	lw	a5,-20(s0)
ffffffe000202d38:	0017879b          	addiw	a5,a5,1
ffffffe000202d3c:	fef42623          	sw	a5,-20(s0)
    for (; *fmt; fmt++) {
ffffffe000202d40:	f5043783          	ld	a5,-176(s0)
ffffffe000202d44:	00178793          	addi	a5,a5,1
ffffffe000202d48:	f4f43823          	sd	a5,-176(s0)
ffffffe000202d4c:	f5043783          	ld	a5,-176(s0)
ffffffe000202d50:	0007c783          	lbu	a5,0(a5)
ffffffe000202d54:	84079ce3          	bnez	a5,ffffffe0002025ac <vprintfmt+0x2c>
        }
    }

    return written;
ffffffe000202d58:	fec42783          	lw	a5,-20(s0)
}
ffffffe000202d5c:	00078513          	mv	a0,a5
ffffffe000202d60:	0b813083          	ld	ra,184(sp)
ffffffe000202d64:	0b013403          	ld	s0,176(sp)
ffffffe000202d68:	0c010113          	addi	sp,sp,192
ffffffe000202d6c:	00008067          	ret

ffffffe000202d70 <printk>:

int printk(const char* s, ...) {
ffffffe000202d70:	f9010113          	addi	sp,sp,-112
ffffffe000202d74:	02113423          	sd	ra,40(sp)
ffffffe000202d78:	02813023          	sd	s0,32(sp)
ffffffe000202d7c:	03010413          	addi	s0,sp,48
ffffffe000202d80:	fca43c23          	sd	a0,-40(s0)
ffffffe000202d84:	00b43423          	sd	a1,8(s0)
ffffffe000202d88:	00c43823          	sd	a2,16(s0)
ffffffe000202d8c:	00d43c23          	sd	a3,24(s0)
ffffffe000202d90:	02e43023          	sd	a4,32(s0)
ffffffe000202d94:	02f43423          	sd	a5,40(s0)
ffffffe000202d98:	03043823          	sd	a6,48(s0)
ffffffe000202d9c:	03143c23          	sd	a7,56(s0)
    int res = 0;
ffffffe000202da0:	fe042623          	sw	zero,-20(s0)
    va_list vl;
    va_start(vl, s);
ffffffe000202da4:	04040793          	addi	a5,s0,64
ffffffe000202da8:	fcf43823          	sd	a5,-48(s0)
ffffffe000202dac:	fd043783          	ld	a5,-48(s0)
ffffffe000202db0:	fc878793          	addi	a5,a5,-56
ffffffe000202db4:	fef43023          	sd	a5,-32(s0)
    res = vprintfmt(putc, s, vl);
ffffffe000202db8:	fe043783          	ld	a5,-32(s0)
ffffffe000202dbc:	00078613          	mv	a2,a5
ffffffe000202dc0:	fd843583          	ld	a1,-40(s0)
ffffffe000202dc4:	fffff517          	auipc	a0,0xfffff
ffffffe000202dc8:	11850513          	addi	a0,a0,280 # ffffffe000201edc <putc>
ffffffe000202dcc:	fb4ff0ef          	jal	ffffffe000202580 <vprintfmt>
ffffffe000202dd0:	00050793          	mv	a5,a0
ffffffe000202dd4:	fef42623          	sw	a5,-20(s0)
    va_end(vl);
    return res;
ffffffe000202dd8:	fec42783          	lw	a5,-20(s0)
}
ffffffe000202ddc:	00078513          	mv	a0,a5
ffffffe000202de0:	02813083          	ld	ra,40(sp)
ffffffe000202de4:	02013403          	ld	s0,32(sp)
ffffffe000202de8:	07010113          	addi	sp,sp,112
ffffffe000202dec:	00008067          	ret

ffffffe000202df0 <srand>:
#include "stdint.h"
#include "stdlib.h"

static uint64_t seed;

void srand(unsigned s) {
ffffffe000202df0:	fe010113          	addi	sp,sp,-32
ffffffe000202df4:	00813c23          	sd	s0,24(sp)
ffffffe000202df8:	02010413          	addi	s0,sp,32
ffffffe000202dfc:	00050793          	mv	a5,a0
ffffffe000202e00:	fef42623          	sw	a5,-20(s0)
    seed = s - 1;
ffffffe000202e04:	fec42783          	lw	a5,-20(s0)
ffffffe000202e08:	fff7879b          	addiw	a5,a5,-1
ffffffe000202e0c:	0007879b          	sext.w	a5,a5
ffffffe000202e10:	02079713          	slli	a4,a5,0x20
ffffffe000202e14:	02075713          	srli	a4,a4,0x20
ffffffe000202e18:	00005797          	auipc	a5,0x5
ffffffe000202e1c:	20078793          	addi	a5,a5,512 # ffffffe000208018 <seed>
ffffffe000202e20:	00e7b023          	sd	a4,0(a5)
}
ffffffe000202e24:	00000013          	nop
ffffffe000202e28:	01813403          	ld	s0,24(sp)
ffffffe000202e2c:	02010113          	addi	sp,sp,32
ffffffe000202e30:	00008067          	ret

ffffffe000202e34 <rand>:

int rand(void) {
ffffffe000202e34:	ff010113          	addi	sp,sp,-16
ffffffe000202e38:	00813423          	sd	s0,8(sp)
ffffffe000202e3c:	01010413          	addi	s0,sp,16
    seed = 6364136223846793005ULL * seed + 1;
ffffffe000202e40:	00005797          	auipc	a5,0x5
ffffffe000202e44:	1d878793          	addi	a5,a5,472 # ffffffe000208018 <seed>
ffffffe000202e48:	0007b703          	ld	a4,0(a5)
ffffffe000202e4c:	00000797          	auipc	a5,0x0
ffffffe000202e50:	4d478793          	addi	a5,a5,1236 # ffffffe000203320 <lowerxdigits.0+0x18>
ffffffe000202e54:	0007b783          	ld	a5,0(a5)
ffffffe000202e58:	02f707b3          	mul	a5,a4,a5
ffffffe000202e5c:	00178713          	addi	a4,a5,1
ffffffe000202e60:	00005797          	auipc	a5,0x5
ffffffe000202e64:	1b878793          	addi	a5,a5,440 # ffffffe000208018 <seed>
ffffffe000202e68:	00e7b023          	sd	a4,0(a5)
    return seed >> 33;
ffffffe000202e6c:	00005797          	auipc	a5,0x5
ffffffe000202e70:	1ac78793          	addi	a5,a5,428 # ffffffe000208018 <seed>
ffffffe000202e74:	0007b783          	ld	a5,0(a5)
ffffffe000202e78:	0217d793          	srli	a5,a5,0x21
ffffffe000202e7c:	0007879b          	sext.w	a5,a5
}
ffffffe000202e80:	00078513          	mv	a0,a5
ffffffe000202e84:	00813403          	ld	s0,8(sp)
ffffffe000202e88:	01010113          	addi	sp,sp,16
ffffffe000202e8c:	00008067          	ret

ffffffe000202e90 <memset>:
#include "string.h"
#include "stdint.h"

void *memset(void *dest, int c, uint64_t n) {
ffffffe000202e90:	fc010113          	addi	sp,sp,-64
ffffffe000202e94:	02813c23          	sd	s0,56(sp)
ffffffe000202e98:	04010413          	addi	s0,sp,64
ffffffe000202e9c:	fca43c23          	sd	a0,-40(s0)
ffffffe000202ea0:	00058793          	mv	a5,a1
ffffffe000202ea4:	fcc43423          	sd	a2,-56(s0)
ffffffe000202ea8:	fcf42a23          	sw	a5,-44(s0)
    char *s = (char *)dest;
ffffffe000202eac:	fd843783          	ld	a5,-40(s0)
ffffffe000202eb0:	fef43023          	sd	a5,-32(s0)
    for (uint64_t i = 0; i < n; ++i) {
ffffffe000202eb4:	fe043423          	sd	zero,-24(s0)
ffffffe000202eb8:	0280006f          	j	ffffffe000202ee0 <memset+0x50>
        s[i] = c;
ffffffe000202ebc:	fe043703          	ld	a4,-32(s0)
ffffffe000202ec0:	fe843783          	ld	a5,-24(s0)
ffffffe000202ec4:	00f707b3          	add	a5,a4,a5
ffffffe000202ec8:	fd442703          	lw	a4,-44(s0)
ffffffe000202ecc:	0ff77713          	zext.b	a4,a4
ffffffe000202ed0:	00e78023          	sb	a4,0(a5)
    for (uint64_t i = 0; i < n; ++i) {
ffffffe000202ed4:	fe843783          	ld	a5,-24(s0)
ffffffe000202ed8:	00178793          	addi	a5,a5,1
ffffffe000202edc:	fef43423          	sd	a5,-24(s0)
ffffffe000202ee0:	fe843703          	ld	a4,-24(s0)
ffffffe000202ee4:	fc843783          	ld	a5,-56(s0)
ffffffe000202ee8:	fcf76ae3          	bltu	a4,a5,ffffffe000202ebc <memset+0x2c>
    }
    return dest;
ffffffe000202eec:	fd843783          	ld	a5,-40(s0)
}
ffffffe000202ef0:	00078513          	mv	a0,a5
ffffffe000202ef4:	03813403          	ld	s0,56(sp)
ffffffe000202ef8:	04010113          	addi	sp,sp,64
ffffffe000202efc:	00008067          	ret

ffffffe000202f00 <memcpy>:

void *memcpy(void *dst, const void *src, uint64_t n)
{
ffffffe000202f00:	fb010113          	addi	sp,sp,-80
ffffffe000202f04:	04813423          	sd	s0,72(sp)
ffffffe000202f08:	05010413          	addi	s0,sp,80
ffffffe000202f0c:	fca43423          	sd	a0,-56(s0)
ffffffe000202f10:	fcb43023          	sd	a1,-64(s0)
ffffffe000202f14:	fac43c23          	sd	a2,-72(s0)
    unsigned char *d = dst;
ffffffe000202f18:	fc843783          	ld	a5,-56(s0)
ffffffe000202f1c:	fef43023          	sd	a5,-32(s0)
    const unsigned char *s = src;
ffffffe000202f20:	fc043783          	ld	a5,-64(s0)
ffffffe000202f24:	fcf43c23          	sd	a5,-40(s0)

    for (uint64_t i = 0; i < n; i++) {
ffffffe000202f28:	fe043423          	sd	zero,-24(s0)
ffffffe000202f2c:	0300006f          	j	ffffffe000202f5c <memcpy+0x5c>
        d[i] = s[i];
ffffffe000202f30:	fd843703          	ld	a4,-40(s0)
ffffffe000202f34:	fe843783          	ld	a5,-24(s0)
ffffffe000202f38:	00f70733          	add	a4,a4,a5
ffffffe000202f3c:	fe043683          	ld	a3,-32(s0)
ffffffe000202f40:	fe843783          	ld	a5,-24(s0)
ffffffe000202f44:	00f687b3          	add	a5,a3,a5
ffffffe000202f48:	00074703          	lbu	a4,0(a4)
ffffffe000202f4c:	00e78023          	sb	a4,0(a5)
    for (uint64_t i = 0; i < n; i++) {
ffffffe000202f50:	fe843783          	ld	a5,-24(s0)
ffffffe000202f54:	00178793          	addi	a5,a5,1
ffffffe000202f58:	fef43423          	sd	a5,-24(s0)
ffffffe000202f5c:	fe843703          	ld	a4,-24(s0)
ffffffe000202f60:	fb843783          	ld	a5,-72(s0)
ffffffe000202f64:	fcf766e3          	bltu	a4,a5,ffffffe000202f30 <memcpy+0x30>
    }

    return dst;
ffffffe000202f68:	fc843783          	ld	a5,-56(s0)
}
ffffffe000202f6c:	00078513          	mv	a0,a5
ffffffe000202f70:	04813403          	ld	s0,72(sp)
ffffffe000202f74:	05010113          	addi	sp,sp,80
ffffffe000202f78:	00008067          	ret

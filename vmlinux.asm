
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
ffffffe000200008:	444020ef          	jal	ffffffe00020244c <setup_vm>
    call relocate
ffffffe00020000c:	04c000ef          	jal	ffffffe000200058 <relocate>

    # Initialize physical memory and threads
    call mm_init
ffffffe000200010:	2cd000ef          	jal	ffffffe000200adc <mm_init>
    call setup_vm_final
ffffffe000200014:	4e4020ef          	jal	ffffffe0002024f8 <setup_vm_final>
    call task_init
ffffffe000200018:	619000ef          	jal	ffffffe000200e30 <task_init>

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
ffffffe00020004c:	569010ef          	jal	ffffffe000201db4 <sbi_set_timer>
    #csrr t1, sstatus
    #or t1, t1, t0
    #csrw sstatus, t1
 
    # jump to start_kernel
    call start_kernel
ffffffe000200050:	089020ef          	jal	ffffffe0002028d8 <start_kernel>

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
ffffffe000200250:	020020ef          	jal	ffffffe000202270 <trap_handler>

ffffffe000200254 <__ret_from_fork>:
    .globl __ret_from_fork
__ret_from_fork:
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
ffffffe00020035c:	259010ef          	jal	ffffffe000201db4 <sbi_set_timer>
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
ffffffe00020045c:	bd078793          	addi	a5,a5,-1072 # ffffffe000209028 <buddy>
ffffffe000200460:	fe843703          	ld	a4,-24(s0)
ffffffe000200464:	00e7b023          	sd	a4,0(a5)
    buddy.bitmap = free_page_start;
ffffffe000200468:	00005797          	auipc	a5,0x5
ffffffe00020046c:	ba078793          	addi	a5,a5,-1120 # ffffffe000205008 <free_page_start>
ffffffe000200470:	0007b703          	ld	a4,0(a5)
ffffffe000200474:	00009797          	auipc	a5,0x9
ffffffe000200478:	bb478793          	addi	a5,a5,-1100 # ffffffe000209028 <buddy>
ffffffe00020047c:	00e7b423          	sd	a4,8(a5)
    free_page_start += 2 * buddy.size * sizeof(*buddy.bitmap);
ffffffe000200480:	00005797          	auipc	a5,0x5
ffffffe000200484:	b8878793          	addi	a5,a5,-1144 # ffffffe000205008 <free_page_start>
ffffffe000200488:	0007b703          	ld	a4,0(a5)
ffffffe00020048c:	00009797          	auipc	a5,0x9
ffffffe000200490:	b9c78793          	addi	a5,a5,-1124 # ffffffe000209028 <buddy>
ffffffe000200494:	0007b783          	ld	a5,0(a5)
ffffffe000200498:	00479793          	slli	a5,a5,0x4
ffffffe00020049c:	00f70733          	add	a4,a4,a5
ffffffe0002004a0:	00005797          	auipc	a5,0x5
ffffffe0002004a4:	b6878793          	addi	a5,a5,-1176 # ffffffe000205008 <free_page_start>
ffffffe0002004a8:	00e7b023          	sd	a4,0(a5)
    memset(buddy.bitmap, 0, 2 * buddy.size * sizeof(*buddy.bitmap));
ffffffe0002004ac:	00009797          	auipc	a5,0x9
ffffffe0002004b0:	b7c78793          	addi	a5,a5,-1156 # ffffffe000209028 <buddy>
ffffffe0002004b4:	0087b703          	ld	a4,8(a5)
ffffffe0002004b8:	00009797          	auipc	a5,0x9
ffffffe0002004bc:	b7078793          	addi	a5,a5,-1168 # ffffffe000209028 <buddy>
ffffffe0002004c0:	0007b783          	ld	a5,0(a5)
ffffffe0002004c4:	00479793          	slli	a5,a5,0x4
ffffffe0002004c8:	00078613          	mv	a2,a5
ffffffe0002004cc:	00000593          	li	a1,0
ffffffe0002004d0:	00070513          	mv	a0,a4
ffffffe0002004d4:	450030ef          	jal	ffffffe000203924 <memset>

    uint64_t node_size = buddy.size * 2;
ffffffe0002004d8:	00009797          	auipc	a5,0x9
ffffffe0002004dc:	b5078793          	addi	a5,a5,-1200 # ffffffe000209028 <buddy>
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
ffffffe000200518:	b1478793          	addi	a5,a5,-1260 # ffffffe000209028 <buddy>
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
ffffffe000200544:	ae878793          	addi	a5,a5,-1304 # ffffffe000209028 <buddy>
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
ffffffe0002005b4:	250030ef          	jal	ffffffe000203804 <printk>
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
ffffffe0002005ec:	a4078793          	addi	a5,a5,-1472 # ffffffe000209028 <buddy>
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
ffffffe000200634:	9f878793          	addi	a5,a5,-1544 # ffffffe000209028 <buddy>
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
ffffffe00020065c:	9d078793          	addi	a5,a5,-1584 # ffffffe000209028 <buddy>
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
ffffffe0002006a0:	98c78793          	addi	a5,a5,-1652 # ffffffe000209028 <buddy>
ffffffe0002006a4:	0087b703          	ld	a4,8(a5)
ffffffe0002006a8:	fe043783          	ld	a5,-32(s0)
ffffffe0002006ac:	00479793          	slli	a5,a5,0x4
ffffffe0002006b0:	00878793          	addi	a5,a5,8
ffffffe0002006b4:	00f707b3          	add	a5,a4,a5
ffffffe0002006b8:	0007b783          	ld	a5,0(a5)
ffffffe0002006bc:	fcf43c23          	sd	a5,-40(s0)
        right_longest = buddy.bitmap[RIGHT_LEAF(index)];
ffffffe0002006c0:	00009797          	auipc	a5,0x9
ffffffe0002006c4:	96878793          	addi	a5,a5,-1688 # ffffffe000209028 <buddy>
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
ffffffe0002006fc:	93078793          	addi	a5,a5,-1744 # ffffffe000209028 <buddy>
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
ffffffe000200720:	90c78793          	addi	a5,a5,-1780 # ffffffe000209028 <buddy>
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
ffffffe0002007b8:	87478793          	addi	a5,a5,-1932 # ffffffe000209028 <buddy>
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
ffffffe0002007e4:	84878793          	addi	a5,a5,-1976 # ffffffe000209028 <buddy>
ffffffe0002007e8:	0007b783          	ld	a5,0(a5)
ffffffe0002007ec:	fef43023          	sd	a5,-32(s0)
ffffffe0002007f0:	05c0006f          	j	ffffffe00020084c <buddy_alloc+0xe8>
        if (buddy.bitmap[LEFT_LEAF(index)] >= nrpages)
ffffffe0002007f4:	00009797          	auipc	a5,0x9
ffffffe0002007f8:	83478793          	addi	a5,a5,-1996 # ffffffe000209028 <buddy>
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
ffffffe00020085c:	7d078793          	addi	a5,a5,2000 # ffffffe000209028 <buddy>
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
ffffffe000200888:	7a478793          	addi	a5,a5,1956 # ffffffe000209028 <buddy>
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
ffffffe0002008b4:	77878793          	addi	a5,a5,1912 # ffffffe000209028 <buddy>
ffffffe0002008b8:	0087b703          	ld	a4,8(a5)
ffffffe0002008bc:	fe843783          	ld	a5,-24(s0)
ffffffe0002008c0:	00178793          	addi	a5,a5,1
ffffffe0002008c4:	00479793          	slli	a5,a5,0x4
ffffffe0002008c8:	00f707b3          	add	a5,a4,a5
ffffffe0002008cc:	0007b603          	ld	a2,0(a5)
ffffffe0002008d0:	00008797          	auipc	a5,0x8
ffffffe0002008d4:	75878793          	addi	a5,a5,1880 # ffffffe000209028 <buddy>
ffffffe0002008d8:	0087b703          	ld	a4,8(a5)
ffffffe0002008dc:	fe843783          	ld	a5,-24(s0)
ffffffe0002008e0:	00479793          	slli	a5,a5,0x4
ffffffe0002008e4:	00878793          	addi	a5,a5,8
ffffffe0002008e8:	00f707b3          	add	a5,a4,a5
ffffffe0002008ec:	0007b703          	ld	a4,0(a5)
        buddy.bitmap[index] = 
ffffffe0002008f0:	00008797          	auipc	a5,0x8
ffffffe0002008f4:	73878793          	addi	a5,a5,1848 # ffffffe000209028 <buddy>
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
ffffffe000200af8:	50d020ef          	jal	ffffffe000203804 <printk>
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
uint64_t nr_tasks;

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
         for (int i = 1; i < nr_tasks; i++) {
ffffffe000200b78:	00100793          	li	a5,1
ffffffe000200b7c:	fcf42e23          	sw	a5,-36(s0)
ffffffe000200b80:	0900006f          	j	ffffffe000200c10 <schedule+0xbc>
             if (task[i]->state == TASK_RUNNING &&
ffffffe000200b84:	00008717          	auipc	a4,0x8
ffffffe000200b88:	4b470713          	addi	a4,a4,1204 # ffffffe000209038 <task>
ffffffe000200b8c:	fdc42783          	lw	a5,-36(s0)
ffffffe000200b90:	00379793          	slli	a5,a5,0x3
ffffffe000200b94:	00f707b3          	add	a5,a4,a5
ffffffe000200b98:	0007b783          	ld	a5,0(a5)
ffffffe000200b9c:	0007b783          	ld	a5,0(a5)
ffffffe000200ba0:	06079263          	bnez	a5,ffffffe000200c04 <schedule+0xb0>
                 task[i]->counter > max_counter) {
ffffffe000200ba4:	00008717          	auipc	a4,0x8
ffffffe000200ba8:	49470713          	addi	a4,a4,1172 # ffffffe000209038 <task>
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
ffffffe000200bcc:	47070713          	addi	a4,a4,1136 # ffffffe000209038 <task>
ffffffe000200bd0:	fdc42783          	lw	a5,-36(s0)
ffffffe000200bd4:	00379793          	slli	a5,a5,0x3
ffffffe000200bd8:	00f707b3          	add	a5,a4,a5
ffffffe000200bdc:	0007b783          	ld	a5,0(a5)
ffffffe000200be0:	0087b783          	ld	a5,8(a5)
ffffffe000200be4:	fef43423          	sd	a5,-24(s0)
                 next = task[i];
ffffffe000200be8:	00008717          	auipc	a4,0x8
ffffffe000200bec:	45070713          	addi	a4,a4,1104 # ffffffe000209038 <task>
ffffffe000200bf0:	fdc42783          	lw	a5,-36(s0)
ffffffe000200bf4:	00379793          	slli	a5,a5,0x3
ffffffe000200bf8:	00f707b3          	add	a5,a4,a5
ffffffe000200bfc:	0007b783          	ld	a5,0(a5)
ffffffe000200c00:	fef43023          	sd	a5,-32(s0)
         for (int i = 1; i < nr_tasks; i++) {
ffffffe000200c04:	fdc42783          	lw	a5,-36(s0)
ffffffe000200c08:	0017879b          	addiw	a5,a5,1
ffffffe000200c0c:	fcf42e23          	sw	a5,-36(s0)
ffffffe000200c10:	fdc42703          	lw	a4,-36(s0)
ffffffe000200c14:	00008797          	auipc	a5,0x8
ffffffe000200c18:	40478793          	addi	a5,a5,1028 # ffffffe000209018 <nr_tasks>
ffffffe000200c1c:	0007b783          	ld	a5,0(a5)
ffffffe000200c20:	f6f762e3          	bltu	a4,a5,ffffffe000200b84 <schedule+0x30>
             }
         }

        //Switch to the thread with the largest counter
         if (max_counter > 0) {
ffffffe000200c24:	fe843783          	ld	a5,-24(s0)
ffffffe000200c28:	00078863          	beqz	a5,ffffffe000200c38 <schedule+0xe4>
            switch_to(next);
ffffffe000200c2c:	fe043503          	ld	a0,-32(s0)
ffffffe000200c30:	128000ef          	jal	ffffffe000200d58 <switch_to>
            return;
ffffffe000200c34:	08c0006f          	j	ffffffe000200cc0 <schedule+0x16c>
         }
        
        //If every threads counter is 0, set counter to its priority
         for (int i = 1; i < nr_tasks; i++) {
ffffffe000200c38:	00100793          	li	a5,1
ffffffe000200c3c:	fcf42c23          	sw	a5,-40(s0)
ffffffe000200c40:	0680006f          	j	ffffffe000200ca8 <schedule+0x154>
             if (task[i]->state == TASK_RUNNING) {
ffffffe000200c44:	00008717          	auipc	a4,0x8
ffffffe000200c48:	3f470713          	addi	a4,a4,1012 # ffffffe000209038 <task>
ffffffe000200c4c:	fd842783          	lw	a5,-40(s0)
ffffffe000200c50:	00379793          	slli	a5,a5,0x3
ffffffe000200c54:	00f707b3          	add	a5,a4,a5
ffffffe000200c58:	0007b783          	ld	a5,0(a5)
ffffffe000200c5c:	0007b783          	ld	a5,0(a5)
ffffffe000200c60:	02079e63          	bnez	a5,ffffffe000200c9c <schedule+0x148>
                 task[i]->counter = task[i]->priority;
ffffffe000200c64:	00008717          	auipc	a4,0x8
ffffffe000200c68:	3d470713          	addi	a4,a4,980 # ffffffe000209038 <task>
ffffffe000200c6c:	fd842783          	lw	a5,-40(s0)
ffffffe000200c70:	00379793          	slli	a5,a5,0x3
ffffffe000200c74:	00f707b3          	add	a5,a4,a5
ffffffe000200c78:	0007b703          	ld	a4,0(a5)
ffffffe000200c7c:	00008697          	auipc	a3,0x8
ffffffe000200c80:	3bc68693          	addi	a3,a3,956 # ffffffe000209038 <task>
ffffffe000200c84:	fd842783          	lw	a5,-40(s0)
ffffffe000200c88:	00379793          	slli	a5,a5,0x3
ffffffe000200c8c:	00f687b3          	add	a5,a3,a5
ffffffe000200c90:	0007b783          	ld	a5,0(a5)
ffffffe000200c94:	01073703          	ld	a4,16(a4)
ffffffe000200c98:	00e7b423          	sd	a4,8(a5)
         for (int i = 1; i < nr_tasks; i++) {
ffffffe000200c9c:	fd842783          	lw	a5,-40(s0)
ffffffe000200ca0:	0017879b          	addiw	a5,a5,1
ffffffe000200ca4:	fcf42c23          	sw	a5,-40(s0)
ffffffe000200ca8:	fd842703          	lw	a4,-40(s0)
ffffffe000200cac:	00008797          	auipc	a5,0x8
ffffffe000200cb0:	36c78793          	addi	a5,a5,876 # ffffffe000209018 <nr_tasks>
ffffffe000200cb4:	0007b783          	ld	a5,0(a5)
ffffffe000200cb8:	f8f766e3          	bltu	a4,a5,ffffffe000200c44 <schedule+0xf0>
     while (1) {
ffffffe000200cbc:	ea9ff06f          	j	ffffffe000200b64 <schedule+0x10>
             }
         }
     }
}
ffffffe000200cc0:	02813083          	ld	ra,40(sp)
ffffffe000200cc4:	02013403          	ld	s0,32(sp)
ffffffe000200cc8:	03010113          	addi	sp,sp,48
ffffffe000200ccc:	00008067          	ret

ffffffe000200cd0 <do_timer>:



void do_timer(void) {
ffffffe000200cd0:	ff010113          	addi	sp,sp,-16
ffffffe000200cd4:	00113423          	sd	ra,8(sp)
ffffffe000200cd8:	00813023          	sd	s0,0(sp)
ffffffe000200cdc:	01010413          	addi	s0,sp,16
    if (current == idle || current->counter == 0) {
ffffffe000200ce0:	00008797          	auipc	a5,0x8
ffffffe000200ce4:	33078793          	addi	a5,a5,816 # ffffffe000209010 <current>
ffffffe000200ce8:	0007b703          	ld	a4,0(a5)
ffffffe000200cec:	00008797          	auipc	a5,0x8
ffffffe000200cf0:	31c78793          	addi	a5,a5,796 # ffffffe000209008 <idle>
ffffffe000200cf4:	0007b783          	ld	a5,0(a5)
ffffffe000200cf8:	00f70c63          	beq	a4,a5,ffffffe000200d10 <do_timer+0x40>
ffffffe000200cfc:	00008797          	auipc	a5,0x8
ffffffe000200d00:	31478793          	addi	a5,a5,788 # ffffffe000209010 <current>
ffffffe000200d04:	0007b783          	ld	a5,0(a5)
ffffffe000200d08:	0087b783          	ld	a5,8(a5)
ffffffe000200d0c:	00079663          	bnez	a5,ffffffe000200d18 <do_timer+0x48>
        schedule();
ffffffe000200d10:	e45ff0ef          	jal	ffffffe000200b54 <schedule>
        return;
ffffffe000200d14:	0340006f          	j	ffffffe000200d48 <do_timer+0x78>
    }

    current->counter--;
ffffffe000200d18:	00008797          	auipc	a5,0x8
ffffffe000200d1c:	2f878793          	addi	a5,a5,760 # ffffffe000209010 <current>
ffffffe000200d20:	0007b783          	ld	a5,0(a5)
ffffffe000200d24:	0087b703          	ld	a4,8(a5)
ffffffe000200d28:	fff70713          	addi	a4,a4,-1
ffffffe000200d2c:	00e7b423          	sd	a4,8(a5)

    if (current->counter == 0) {
ffffffe000200d30:	00008797          	auipc	a5,0x8
ffffffe000200d34:	2e078793          	addi	a5,a5,736 # ffffffe000209010 <current>
ffffffe000200d38:	0007b783          	ld	a5,0(a5)
ffffffe000200d3c:	0087b783          	ld	a5,8(a5)
ffffffe000200d40:	00079463          	bnez	a5,ffffffe000200d48 <do_timer+0x78>
       schedule();
ffffffe000200d44:	e11ff0ef          	jal	ffffffe000200b54 <schedule>
    }
}
ffffffe000200d48:	00813083          	ld	ra,8(sp)
ffffffe000200d4c:	00013403          	ld	s0,0(sp)
ffffffe000200d50:	01010113          	addi	sp,sp,16
ffffffe000200d54:	00008067          	ret

ffffffe000200d58 <switch_to>:


void switch_to(struct task_struct *next) {
ffffffe000200d58:	fc010113          	addi	sp,sp,-64
ffffffe000200d5c:	02113c23          	sd	ra,56(sp)
ffffffe000200d60:	02813823          	sd	s0,48(sp)
ffffffe000200d64:	03213423          	sd	s2,40(sp)
ffffffe000200d68:	04010413          	addi	s0,sp,64
ffffffe000200d6c:	fca43423          	sd	a0,-56(s0)
    if (current == next) {
ffffffe000200d70:	00008797          	auipc	a5,0x8
ffffffe000200d74:	2a078793          	addi	a5,a5,672 # ffffffe000209010 <current>
ffffffe000200d78:	0007b783          	ld	a5,0(a5)
ffffffe000200d7c:	fc843703          	ld	a4,-56(s0)
ffffffe000200d80:	08f70c63          	beq	a4,a5,ffffffe000200e18 <switch_to+0xc0>
        return;
    }
    printk("switch to [PID = %d PRIORITY = %d COUNTER = %d]\n",
ffffffe000200d84:	fc843783          	ld	a5,-56(s0)
ffffffe000200d88:	0187b703          	ld	a4,24(a5)
ffffffe000200d8c:	fc843783          	ld	a5,-56(s0)
ffffffe000200d90:	0107b603          	ld	a2,16(a5)
ffffffe000200d94:	fc843783          	ld	a5,-56(s0)
ffffffe000200d98:	0087b783          	ld	a5,8(a5)
ffffffe000200d9c:	00078693          	mv	a3,a5
ffffffe000200da0:	00070593          	mv	a1,a4
ffffffe000200da4:	00003517          	auipc	a0,0x3
ffffffe000200da8:	28c50513          	addi	a0,a0,652 # ffffffe000204030 <_srodata+0x30>
ffffffe000200dac:	259020ef          	jal	ffffffe000203804 <printk>
           next->pid, next->priority, next->counter);

    struct task_struct *prev = current;
ffffffe000200db0:	00008797          	auipc	a5,0x8
ffffffe000200db4:	26078793          	addi	a5,a5,608 # ffffffe000209010 <current>
ffffffe000200db8:	0007b783          	ld	a5,0(a5)
ffffffe000200dbc:	fcf43c23          	sd	a5,-40(s0)
    current = next;
ffffffe000200dc0:	00008797          	auipc	a5,0x8
ffffffe000200dc4:	25078793          	addi	a5,a5,592 # ffffffe000209010 <current>
ffffffe000200dc8:	fc843703          	ld	a4,-56(s0)
ffffffe000200dcc:	00e7b023          	sd	a4,0(a5)

    register uint64_t probe asm("s2") = 0xA5A50000UL | prev->pid;
ffffffe000200dd0:	fd843783          	ld	a5,-40(s0)
ffffffe000200dd4:	0187b703          	ld	a4,24(a5)
ffffffe000200dd8:	0a5a57b7          	lui	a5,0xa5a5
ffffffe000200ddc:	00479793          	slli	a5,a5,0x4
ffffffe000200de0:	00f767b3          	or	a5,a4,a5
ffffffe000200de4:	00078913          	mv	s2,a5
    asm volatile("" : "+r"(probe));
    __switch_to(prev, next);
ffffffe000200de8:	fc843583          	ld	a1,-56(s0)
ffffffe000200dec:	fd843503          	ld	a0,-40(s0)
ffffffe000200df0:	ac0ff0ef          	jal	ffffffe0002000b0 <__switch_to>

    asm volatile("" : "+r"(probe));
    printk("Resumed PID %d; probe = %lx\n", prev->pid, probe);
ffffffe000200df4:	fd843783          	ld	a5,-40(s0)
ffffffe000200df8:	0187b783          	ld	a5,24(a5) # a5a5018 <PHY_SIZE+0x25a5018>
ffffffe000200dfc:	00090713          	mv	a4,s2
ffffffe000200e00:	00070613          	mv	a2,a4
ffffffe000200e04:	00078593          	mv	a1,a5
ffffffe000200e08:	00003517          	auipc	a0,0x3
ffffffe000200e0c:	26050513          	addi	a0,a0,608 # ffffffe000204068 <_srodata+0x68>
ffffffe000200e10:	1f5020ef          	jal	ffffffe000203804 <printk>
ffffffe000200e14:	0080006f          	j	ffffffe000200e1c <switch_to+0xc4>
        return;
ffffffe000200e18:	00000013          	nop

}
ffffffe000200e1c:	03813083          	ld	ra,56(sp)
ffffffe000200e20:	03013403          	ld	s0,48(sp)
ffffffe000200e24:	02813903          	ld	s2,40(sp)
ffffffe000200e28:	04010113          	addi	sp,sp,64
ffffffe000200e2c:	00008067          	ret

ffffffe000200e30 <task_init>:

void task_init() {
ffffffe000200e30:	fb010113          	addi	sp,sp,-80
ffffffe000200e34:	04113423          	sd	ra,72(sp)
ffffffe000200e38:	04813023          	sd	s0,64(sp)
ffffffe000200e3c:	02913c23          	sd	s1,56(sp)
ffffffe000200e40:	05010413          	addi	s0,sp,80
    srand(2024);
ffffffe000200e44:	7e800513          	li	a0,2024
ffffffe000200e48:	23d020ef          	jal	ffffffe000203884 <srand>

    idle = (struct task_struct *) kalloc();
ffffffe000200e4c:	bb9ff0ef          	jal	ffffffe000200a04 <kalloc>
ffffffe000200e50:	00050713          	mv	a4,a0
ffffffe000200e54:	00008797          	auipc	a5,0x8
ffffffe000200e58:	1b478793          	addi	a5,a5,436 # ffffffe000209008 <idle>
ffffffe000200e5c:	00e7b023          	sd	a4,0(a5)
    if (idle == 0) {
ffffffe000200e60:	00008797          	auipc	a5,0x8
ffffffe000200e64:	1a878793          	addi	a5,a5,424 # ffffffe000209008 <idle>
ffffffe000200e68:	0007b783          	ld	a5,0(a5)
ffffffe000200e6c:	00079a63          	bnez	a5,ffffffe000200e80 <task_init+0x50>
        printk("task_init: failed to allocate idle task\n");
ffffffe000200e70:	00003517          	auipc	a0,0x3
ffffffe000200e74:	21850513          	addi	a0,a0,536 # ffffffe000204088 <_srodata+0x88>
ffffffe000200e78:	18d020ef          	jal	ffffffe000203804 <printk>
        return;
ffffffe000200e7c:	5200006f          	j	ffffffe00020139c <task_init+0x56c>
    }
    idle->state = TASK_RUNNING;
ffffffe000200e80:	00008797          	auipc	a5,0x8
ffffffe000200e84:	18878793          	addi	a5,a5,392 # ffffffe000209008 <idle>
ffffffe000200e88:	0007b783          	ld	a5,0(a5)
ffffffe000200e8c:	0007b023          	sd	zero,0(a5)
    idle->counter = 0;
ffffffe000200e90:	00008797          	auipc	a5,0x8
ffffffe000200e94:	17878793          	addi	a5,a5,376 # ffffffe000209008 <idle>
ffffffe000200e98:	0007b783          	ld	a5,0(a5)
ffffffe000200e9c:	0007b423          	sd	zero,8(a5)
    idle->priority = 0;
ffffffe000200ea0:	00008797          	auipc	a5,0x8
ffffffe000200ea4:	16878793          	addi	a5,a5,360 # ffffffe000209008 <idle>
ffffffe000200ea8:	0007b783          	ld	a5,0(a5)
ffffffe000200eac:	0007b823          	sd	zero,16(a5)
    idle->pid = 0;
ffffffe000200eb0:	00008797          	auipc	a5,0x8
ffffffe000200eb4:	15878793          	addi	a5,a5,344 # ffffffe000209008 <idle>
ffffffe000200eb8:	0007b783          	ld	a5,0(a5)
ffffffe000200ebc:	0007bc23          	sd	zero,24(a5)
    idle->pgd = swapper_pg_dir;
ffffffe000200ec0:	00008797          	auipc	a5,0x8
ffffffe000200ec4:	14878793          	addi	a5,a5,328 # ffffffe000209008 <idle>
ffffffe000200ec8:	0007b783          	ld	a5,0(a5)
ffffffe000200ecc:	0000a717          	auipc	a4,0xa
ffffffe000200ed0:	13470713          	addi	a4,a4,308 # ffffffe00020b000 <swapper_pg_dir>
ffffffe000200ed4:	0ae7b423          	sd	a4,168(a5)

    current = idle;
ffffffe000200ed8:	00008797          	auipc	a5,0x8
ffffffe000200edc:	13078793          	addi	a5,a5,304 # ffffffe000209008 <idle>
ffffffe000200ee0:	0007b703          	ld	a4,0(a5)
ffffffe000200ee4:	00008797          	auipc	a5,0x8
ffffffe000200ee8:	12c78793          	addi	a5,a5,300 # ffffffe000209010 <current>
ffffffe000200eec:	00e7b023          	sd	a4,0(a5)
    task[0] = idle;	
ffffffe000200ef0:	00008797          	auipc	a5,0x8
ffffffe000200ef4:	11878793          	addi	a5,a5,280 # ffffffe000209008 <idle>
ffffffe000200ef8:	0007b703          	ld	a4,0(a5)
ffffffe000200efc:	00008797          	auipc	a5,0x8
ffffffe000200f00:	13c78793          	addi	a5,a5,316 # ffffffe000209038 <task>
ffffffe000200f04:	00e7b023          	sd	a4,0(a5)

    //_sramdisk now points to the ELF file, rather than a raw executable.
    Elf64_Ehdr *ehdr = (Elf64_Ehdr *)_sramdisk;
ffffffe000200f08:	00005797          	auipc	a5,0x5
ffffffe000200f0c:	0f878793          	addi	a5,a5,248 # ffffffe000206000 <_sramdisk>
ffffffe000200f10:	fcf43423          	sd	a5,-56(s0)
    Elf64_Phdr *phdrs =
	(Elf64_Phdr *)(_sramdisk + ehdr->e_phoff);
ffffffe000200f14:	fc843783          	ld	a5,-56(s0)
ffffffe000200f18:	0207b703          	ld	a4,32(a5)
    Elf64_Phdr *phdrs =
ffffffe000200f1c:	00005797          	auipc	a5,0x5
ffffffe000200f20:	0e478793          	addi	a5,a5,228 # ffffffe000206000 <_sramdisk>
ffffffe000200f24:	00f707b3          	add	a5,a4,a5
ffffffe000200f28:	fcf43023          	sd	a5,-64(s0)

    nr_tasks = 2;
ffffffe000200f2c:	00008797          	auipc	a5,0x8
ffffffe000200f30:	0ec78793          	addi	a5,a5,236 # ffffffe000209018 <nr_tasks>
ffffffe000200f34:	00200713          	li	a4,2
ffffffe000200f38:	00e7b023          	sd	a4,0(a5)
    for (int i = 1; i < nr_tasks; i++) {
ffffffe000200f3c:	00100793          	li	a5,1
ffffffe000200f40:	fcf42e23          	sw	a5,-36(s0)
ffffffe000200f44:	4380006f          	j	ffffffe00020137c <task_init+0x54c>
         task[i] = (struct task_struct *)kalloc();
ffffffe000200f48:	abdff0ef          	jal	ffffffe000200a04 <kalloc>
ffffffe000200f4c:	00050693          	mv	a3,a0
ffffffe000200f50:	00008717          	auipc	a4,0x8
ffffffe000200f54:	0e870713          	addi	a4,a4,232 # ffffffe000209038 <task>
ffffffe000200f58:	fdc42783          	lw	a5,-36(s0)
ffffffe000200f5c:	00379793          	slli	a5,a5,0x3
ffffffe000200f60:	00f707b3          	add	a5,a4,a5
ffffffe000200f64:	00d7b023          	sd	a3,0(a5)
         if (task[i] == 0) {
ffffffe000200f68:	00008717          	auipc	a4,0x8
ffffffe000200f6c:	0d070713          	addi	a4,a4,208 # ffffffe000209038 <task>
ffffffe000200f70:	fdc42783          	lw	a5,-36(s0)
ffffffe000200f74:	00379793          	slli	a5,a5,0x3
ffffffe000200f78:	00f707b3          	add	a5,a4,a5
ffffffe000200f7c:	0007b783          	ld	a5,0(a5)
ffffffe000200f80:	00079a63          	bnez	a5,ffffffe000200f94 <task_init+0x164>
            printk("task_init: failed to allocate task\n");
ffffffe000200f84:	00003517          	auipc	a0,0x3
ffffffe000200f88:	13450513          	addi	a0,a0,308 # ffffffe0002040b8 <_srodata+0xb8>
ffffffe000200f8c:	079020ef          	jal	ffffffe000203804 <printk>
            return;
ffffffe000200f90:	40c0006f          	j	ffffffe00020139c <task_init+0x56c>
         }

        task[i]->mm.mmap = NULL;
ffffffe000200f94:	00008717          	auipc	a4,0x8
ffffffe000200f98:	0a470713          	addi	a4,a4,164 # ffffffe000209038 <task>
ffffffe000200f9c:	fdc42783          	lw	a5,-36(s0)
ffffffe000200fa0:	00379793          	slli	a5,a5,0x3
ffffffe000200fa4:	00f707b3          	add	a5,a4,a5
ffffffe000200fa8:	0007b783          	ld	a5,0(a5)
ffffffe000200fac:	0a07b823          	sd	zero,176(a5)
	task[i]->pgd = (uint64_t *)alloc_page();
ffffffe000200fb0:	00008717          	auipc	a4,0x8
ffffffe000200fb4:	08870713          	addi	a4,a4,136 # ffffffe000209038 <task>
ffffffe000200fb8:	fdc42783          	lw	a5,-36(s0)
ffffffe000200fbc:	00379793          	slli	a5,a5,0x3
ffffffe000200fc0:	00f707b3          	add	a5,a4,a5
ffffffe000200fc4:	0007b483          	ld	s1,0(a5)
ffffffe000200fc8:	9c9ff0ef          	jal	ffffffe000200990 <alloc_page>
ffffffe000200fcc:	00050793          	mv	a5,a0
ffffffe000200fd0:	0af4b423          	sd	a5,168(s1)

	if (task[i]->pgd == NULL) {
ffffffe000200fd4:	00008717          	auipc	a4,0x8
ffffffe000200fd8:	06470713          	addi	a4,a4,100 # ffffffe000209038 <task>
ffffffe000200fdc:	fdc42783          	lw	a5,-36(s0)
ffffffe000200fe0:	00379793          	slli	a5,a5,0x3
ffffffe000200fe4:	00f707b3          	add	a5,a4,a5
ffffffe000200fe8:	0007b783          	ld	a5,0(a5)
ffffffe000200fec:	0a87b783          	ld	a5,168(a5)
ffffffe000200ff0:	02079063          	bnez	a5,ffffffe000201010 <task_init+0x1e0>
    		printk("alloc_page failed for task %d\n", i);
ffffffe000200ff4:	fdc42783          	lw	a5,-36(s0)
ffffffe000200ff8:	00078593          	mv	a1,a5
ffffffe000200ffc:	00003517          	auipc	a0,0x3
ffffffe000201000:	0e450513          	addi	a0,a0,228 # ffffffe0002040e0 <_srodata+0xe0>
ffffffe000201004:	001020ef          	jal	ffffffe000203804 <printk>
    		while (1) { }
ffffffe000201008:	00000013          	nop
ffffffe00020100c:	ffdff06f          	j	ffffffe000201008 <task_init+0x1d8>
	}

	printk("copy pgd: dst=%lx src=%lx len=%lx\n",
       		(uint64_t)task[i]->pgd,
ffffffe000201010:	00008717          	auipc	a4,0x8
ffffffe000201014:	02870713          	addi	a4,a4,40 # ffffffe000209038 <task>
ffffffe000201018:	fdc42783          	lw	a5,-36(s0)
ffffffe00020101c:	00379793          	slli	a5,a5,0x3
ffffffe000201020:	00f707b3          	add	a5,a4,a5
ffffffe000201024:	0007b783          	ld	a5,0(a5)
ffffffe000201028:	0a87b783          	ld	a5,168(a5)
	printk("copy pgd: dst=%lx src=%lx len=%lx\n",
ffffffe00020102c:	00078713          	mv	a4,a5
ffffffe000201030:	0000a797          	auipc	a5,0xa
ffffffe000201034:	fd078793          	addi	a5,a5,-48 # ffffffe00020b000 <swapper_pg_dir>
ffffffe000201038:	000016b7          	lui	a3,0x1
ffffffe00020103c:	00078613          	mv	a2,a5
ffffffe000201040:	00070593          	mv	a1,a4
ffffffe000201044:	00003517          	auipc	a0,0x3
ffffffe000201048:	0bc50513          	addi	a0,a0,188 # ffffffe000204100 <_srodata+0x100>
ffffffe00020104c:	7b8020ef          	jal	ffffffe000203804 <printk>
       		(uint64_t)swapper_pg_dir,
       		(uint64_t)PGSIZE);
         memcpy(task[i]->pgd, swapper_pg_dir, PGSIZE);
ffffffe000201050:	00008717          	auipc	a4,0x8
ffffffe000201054:	fe870713          	addi	a4,a4,-24 # ffffffe000209038 <task>
ffffffe000201058:	fdc42783          	lw	a5,-36(s0)
ffffffe00020105c:	00379793          	slli	a5,a5,0x3
ffffffe000201060:	00f707b3          	add	a5,a4,a5
ffffffe000201064:	0007b783          	ld	a5,0(a5)
ffffffe000201068:	0a87b783          	ld	a5,168(a5)
ffffffe00020106c:	00001637          	lui	a2,0x1
ffffffe000201070:	0000a597          	auipc	a1,0xa
ffffffe000201074:	f9058593          	addi	a1,a1,-112 # ffffffe00020b000 <swapper_pg_dir>
ffffffe000201078:	00078513          	mv	a0,a5
ffffffe00020107c:	119020ef          	jal	ffffffe000203994 <memcpy>

         task[i]->state = TASK_RUNNING;
ffffffe000201080:	00008717          	auipc	a4,0x8
ffffffe000201084:	fb870713          	addi	a4,a4,-72 # ffffffe000209038 <task>
ffffffe000201088:	fdc42783          	lw	a5,-36(s0)
ffffffe00020108c:	00379793          	slli	a5,a5,0x3
ffffffe000201090:	00f707b3          	add	a5,a4,a5
ffffffe000201094:	0007b783          	ld	a5,0(a5)
ffffffe000201098:	0007b023          	sd	zero,0(a5)
         task[i]->counter = 0;
ffffffe00020109c:	00008717          	auipc	a4,0x8
ffffffe0002010a0:	f9c70713          	addi	a4,a4,-100 # ffffffe000209038 <task>
ffffffe0002010a4:	fdc42783          	lw	a5,-36(s0)
ffffffe0002010a8:	00379793          	slli	a5,a5,0x3
ffffffe0002010ac:	00f707b3          	add	a5,a4,a5
ffffffe0002010b0:	0007b783          	ld	a5,0(a5)
ffffffe0002010b4:	0007b423          	sd	zero,8(a5)
         task[i]->priority = 
             rand() % (PRIORITY_MAX - PRIORITY_MIN + 1) + PRIORITY_MIN;
ffffffe0002010b8:	011020ef          	jal	ffffffe0002038c8 <rand>
ffffffe0002010bc:	00050793          	mv	a5,a0
ffffffe0002010c0:	00078713          	mv	a4,a5
ffffffe0002010c4:	00a00793          	li	a5,10
ffffffe0002010c8:	02f767bb          	remw	a5,a4,a5
ffffffe0002010cc:	0007879b          	sext.w	a5,a5
ffffffe0002010d0:	0017879b          	addiw	a5,a5,1
ffffffe0002010d4:	0007869b          	sext.w	a3,a5
         task[i]->priority = 
ffffffe0002010d8:	00008717          	auipc	a4,0x8
ffffffe0002010dc:	f6070713          	addi	a4,a4,-160 # ffffffe000209038 <task>
ffffffe0002010e0:	fdc42783          	lw	a5,-36(s0)
ffffffe0002010e4:	00379793          	slli	a5,a5,0x3
ffffffe0002010e8:	00f707b3          	add	a5,a4,a5
ffffffe0002010ec:	0007b783          	ld	a5,0(a5)
             rand() % (PRIORITY_MAX - PRIORITY_MIN + 1) + PRIORITY_MIN;
ffffffe0002010f0:	00068713          	mv	a4,a3
         task[i]->priority = 
ffffffe0002010f4:	00e7b823          	sd	a4,16(a5)
         task[i]->pid = i;
ffffffe0002010f8:	00008717          	auipc	a4,0x8
ffffffe0002010fc:	f4070713          	addi	a4,a4,-192 # ffffffe000209038 <task>
ffffffe000201100:	fdc42783          	lw	a5,-36(s0)
ffffffe000201104:	00379793          	slli	a5,a5,0x3
ffffffe000201108:	00f707b3          	add	a5,a4,a5
ffffffe00020110c:	0007b783          	ld	a5,0(a5)
ffffffe000201110:	fdc42703          	lw	a4,-36(s0)
ffffffe000201114:	00e7bc23          	sd	a4,24(a5)
         task[i]->thread.ra = (uint64_t)__dummy;
ffffffe000201118:	00008717          	auipc	a4,0x8
ffffffe00020111c:	f2070713          	addi	a4,a4,-224 # ffffffe000209038 <task>
ffffffe000201120:	fdc42783          	lw	a5,-36(s0)
ffffffe000201124:	00379793          	slli	a5,a5,0x3
ffffffe000201128:	00f707b3          	add	a5,a4,a5
ffffffe00020112c:	0007b783          	ld	a5,0(a5)
ffffffe000201130:	fffff717          	auipc	a4,0xfffff
ffffffe000201134:	04c70713          	addi	a4,a4,76 # ffffffe00020017c <__dummy>
ffffffe000201138:	02e7b023          	sd	a4,32(a5)
         task[i]->thread.sp = (uint64_t)task[i] + PGSIZE;
ffffffe00020113c:	00008717          	auipc	a4,0x8
ffffffe000201140:	efc70713          	addi	a4,a4,-260 # ffffffe000209038 <task>
ffffffe000201144:	fdc42783          	lw	a5,-36(s0)
ffffffe000201148:	00379793          	slli	a5,a5,0x3
ffffffe00020114c:	00f707b3          	add	a5,a4,a5
ffffffe000201150:	0007b783          	ld	a5,0(a5)
ffffffe000201154:	00078693          	mv	a3,a5
ffffffe000201158:	00008717          	auipc	a4,0x8
ffffffe00020115c:	ee070713          	addi	a4,a4,-288 # ffffffe000209038 <task>
ffffffe000201160:	fdc42783          	lw	a5,-36(s0)
ffffffe000201164:	00379793          	slli	a5,a5,0x3
ffffffe000201168:	00f707b3          	add	a5,a4,a5
ffffffe00020116c:	0007b783          	ld	a5,0(a5)
ffffffe000201170:	00001737          	lui	a4,0x1
ffffffe000201174:	00e68733          	add	a4,a3,a4
ffffffe000201178:	02e7b423          	sd	a4,40(a5)

         task[i]->thread.sepc = ehdr->e_entry;
ffffffe00020117c:	00008717          	auipc	a4,0x8
ffffffe000201180:	ebc70713          	addi	a4,a4,-324 # ffffffe000209038 <task>
ffffffe000201184:	fdc42783          	lw	a5,-36(s0)
ffffffe000201188:	00379793          	slli	a5,a5,0x3
ffffffe00020118c:	00f707b3          	add	a5,a4,a5
ffffffe000201190:	0007b783          	ld	a5,0(a5)
ffffffe000201194:	fc843703          	ld	a4,-56(s0)
ffffffe000201198:	01873703          	ld	a4,24(a4)
ffffffe00020119c:	08e7b823          	sd	a4,144(a5)
         task[i]->thread.sstatus = get_user_sstatus();
ffffffe0002011a0:	00008717          	auipc	a4,0x8
ffffffe0002011a4:	e9870713          	addi	a4,a4,-360 # ffffffe000209038 <task>
ffffffe0002011a8:	fdc42783          	lw	a5,-36(s0)
ffffffe0002011ac:	00379793          	slli	a5,a5,0x3
ffffffe0002011b0:	00f707b3          	add	a5,a4,a5
ffffffe0002011b4:	0007b483          	ld	s1,0(a5)
ffffffe0002011b8:	959ff0ef          	jal	ffffffe000200b10 <get_user_sstatus>
ffffffe0002011bc:	00050793          	mv	a5,a0
ffffffe0002011c0:	08f4bc23          	sd	a5,152(s1)
         task[i]->thread.sscratch = USER_END;
ffffffe0002011c4:	00008717          	auipc	a4,0x8
ffffffe0002011c8:	e7470713          	addi	a4,a4,-396 # ffffffe000209038 <task>
ffffffe0002011cc:	fdc42783          	lw	a5,-36(s0)
ffffffe0002011d0:	00379793          	slli	a5,a5,0x3
ffffffe0002011d4:	00f707b3          	add	a5,a4,a5
ffffffe0002011d8:	0007b783          	ld	a5,0(a5)
ffffffe0002011dc:	00100713          	li	a4,1
ffffffe0002011e0:	02671713          	slli	a4,a4,0x26
ffffffe0002011e4:	0ae7b023          	sd	a4,160(a5)

         // Load each PT_Load segment into private physical memory, map it at its specified
         // user virtual address and zero its BSS.
         for (int j = 0; j < ehdr->e_phnum; j++) {
ffffffe0002011e8:	fc042c23          	sw	zero,-40(s0)
ffffffe0002011ec:	1180006f          	j	ffffffe000201304 <task_init+0x4d4>
            Elf64_Phdr *phdr = &phdrs[j];
ffffffe0002011f0:	fd842703          	lw	a4,-40(s0)
ffffffe0002011f4:	00070793          	mv	a5,a4
ffffffe0002011f8:	00379793          	slli	a5,a5,0x3
ffffffe0002011fc:	40e787b3          	sub	a5,a5,a4
ffffffe000201200:	00379793          	slli	a5,a5,0x3
ffffffe000201204:	00078713          	mv	a4,a5
ffffffe000201208:	fc043783          	ld	a5,-64(s0)
ffffffe00020120c:	00e787b3          	add	a5,a5,a4
ffffffe000201210:	faf43c23          	sd	a5,-72(s0)

    	    if (phdr->p_type != PT_LOAD || phdr->p_memsz == 0) {
ffffffe000201214:	fb843783          	ld	a5,-72(s0)
ffffffe000201218:	0007a783          	lw	a5,0(a5)
ffffffe00020121c:	00078713          	mv	a4,a5
ffffffe000201220:	00100793          	li	a5,1
ffffffe000201224:	0cf71863          	bne	a4,a5,ffffffe0002012f4 <task_init+0x4c4>
ffffffe000201228:	fb843783          	ld	a5,-72(s0)
ffffffe00020122c:	0287b783          	ld	a5,40(a5)
ffffffe000201230:	0c078263          	beqz	a5,ffffffe0002012f4 <task_init+0x4c4>
        	continue;
    	    }

    	    uint64_t vm_flags = 0;
ffffffe000201234:	fc043823          	sd	zero,-48(s0)

    	    if (phdr->p_flags & PF_R) vm_flags |= VM_READ;
ffffffe000201238:	fb843783          	ld	a5,-72(s0)
ffffffe00020123c:	0047a783          	lw	a5,4(a5)
ffffffe000201240:	0047f793          	andi	a5,a5,4
ffffffe000201244:	0007879b          	sext.w	a5,a5
ffffffe000201248:	00078863          	beqz	a5,ffffffe000201258 <task_init+0x428>
ffffffe00020124c:	fd043783          	ld	a5,-48(s0)
ffffffe000201250:	0027e793          	ori	a5,a5,2
ffffffe000201254:	fcf43823          	sd	a5,-48(s0)
    	    if (phdr->p_flags & PF_W) vm_flags |= VM_WRITE;
ffffffe000201258:	fb843783          	ld	a5,-72(s0)
ffffffe00020125c:	0047a783          	lw	a5,4(a5)
ffffffe000201260:	0027f793          	andi	a5,a5,2
ffffffe000201264:	0007879b          	sext.w	a5,a5
ffffffe000201268:	00078863          	beqz	a5,ffffffe000201278 <task_init+0x448>
ffffffe00020126c:	fd043783          	ld	a5,-48(s0)
ffffffe000201270:	0047e793          	ori	a5,a5,4
ffffffe000201274:	fcf43823          	sd	a5,-48(s0)
    	    if (phdr->p_flags & PF_X) vm_flags |= VM_EXEC;
ffffffe000201278:	fb843783          	ld	a5,-72(s0)
ffffffe00020127c:	0047a783          	lw	a5,4(a5)
ffffffe000201280:	0017f793          	andi	a5,a5,1
ffffffe000201284:	0007879b          	sext.w	a5,a5
ffffffe000201288:	00078863          	beqz	a5,ffffffe000201298 <task_init+0x468>
ffffffe00020128c:	fd043783          	ld	a5,-48(s0)
ffffffe000201290:	0087e793          	ori	a5,a5,8
ffffffe000201294:	fcf43823          	sd	a5,-48(s0)

    	    if (do_mmap(&task[i]->mm,
ffffffe000201298:	00008717          	auipc	a4,0x8
ffffffe00020129c:	da070713          	addi	a4,a4,-608 # ffffffe000209038 <task>
ffffffe0002012a0:	fdc42783          	lw	a5,-36(s0)
ffffffe0002012a4:	00379793          	slli	a5,a5,0x3
ffffffe0002012a8:	00f707b3          	add	a5,a4,a5
ffffffe0002012ac:	0007b783          	ld	a5,0(a5)
ffffffe0002012b0:	0b078513          	addi	a0,a5,176
ffffffe0002012b4:	fb843783          	ld	a5,-72(s0)
ffffffe0002012b8:	0107b583          	ld	a1,16(a5)
ffffffe0002012bc:	fb843783          	ld	a5,-72(s0)
ffffffe0002012c0:	0287b603          	ld	a2,40(a5)
ffffffe0002012c4:	fb843783          	ld	a5,-72(s0)
ffffffe0002012c8:	0087b683          	ld	a3,8(a5)
ffffffe0002012cc:	fb843783          	ld	a5,-72(s0)
ffffffe0002012d0:	0207b703          	ld	a4,32(a5)
ffffffe0002012d4:	fd043783          	ld	a5,-48(s0)
ffffffe0002012d8:	240000ef          	jal	ffffffe000201518 <do_mmap>
ffffffe0002012dc:	00050793          	mv	a5,a0
ffffffe0002012e0:	00079c63          	bnez	a5,ffffffe0002012f8 <task_init+0x4c8>
                	phdr->p_vaddr,
                	phdr->p_memsz,
                	phdr->p_offset,
                	phdr->p_filesz,
                	vm_flags) == 0) {
        	printk("task_init: failed to create ELF VMA\n");
ffffffe0002012e4:	00003517          	auipc	a0,0x3
ffffffe0002012e8:	e4450513          	addi	a0,a0,-444 # ffffffe000204128 <_srodata+0x128>
ffffffe0002012ec:	518020ef          	jal	ffffffe000203804 <printk>
        	return;
ffffffe0002012f0:	0ac0006f          	j	ffffffe00020139c <task_init+0x56c>
        	continue;
ffffffe0002012f4:	00000013          	nop
         for (int j = 0; j < ehdr->e_phnum; j++) {
ffffffe0002012f8:	fd842783          	lw	a5,-40(s0)
ffffffe0002012fc:	0017879b          	addiw	a5,a5,1
ffffffe000201300:	fcf42c23          	sw	a5,-40(s0)
ffffffe000201304:	fc843783          	ld	a5,-56(s0)
ffffffe000201308:	0387d783          	lhu	a5,56(a5)
ffffffe00020130c:	0007871b          	sext.w	a4,a5
ffffffe000201310:	fd842783          	lw	a5,-40(s0)
ffffffe000201314:	0007879b          	sext.w	a5,a5
ffffffe000201318:	ece7cce3          	blt	a5,a4,ffffffe0002011f0 <task_init+0x3c0>
    	    }
        }

        // Give each task a private user stack at the top of user space.
        if (do_mmap(&task[i]->mm,
ffffffe00020131c:	00008717          	auipc	a4,0x8
ffffffe000201320:	d1c70713          	addi	a4,a4,-740 # ffffffe000209038 <task>
ffffffe000201324:	fdc42783          	lw	a5,-36(s0)
ffffffe000201328:	00379793          	slli	a5,a5,0x3
ffffffe00020132c:	00f707b3          	add	a5,a4,a5
ffffffe000201330:	0007b783          	ld	a5,0(a5)
ffffffe000201334:	0b078513          	addi	a0,a5,176
ffffffe000201338:	00700793          	li	a5,7
ffffffe00020133c:	00000713          	li	a4,0
ffffffe000201340:	00000693          	li	a3,0
ffffffe000201344:	00001637          	lui	a2,0x1
ffffffe000201348:	040005b7          	lui	a1,0x4000
ffffffe00020134c:	fff58593          	addi	a1,a1,-1 # 3ffffff <OPENSBI_SIZE+0x3dfffff>
ffffffe000201350:	00c59593          	slli	a1,a1,0xc
ffffffe000201354:	1c4000ef          	jal	ffffffe000201518 <do_mmap>
ffffffe000201358:	00050793          	mv	a5,a0
ffffffe00020135c:	00079a63          	bnez	a5,ffffffe000201370 <task_init+0x540>
            	    USER_END - PGSIZE,
            	    PGSIZE,
            	    0,
            	    0,
            	    VM_ANON | VM_READ | VM_WRITE) == 0) {
    	    printk("task_init: failed to create stack VMA\n");
ffffffe000201360:	00003517          	auipc	a0,0x3
ffffffe000201364:	df050513          	addi	a0,a0,-528 # ffffffe000204150 <_srodata+0x150>
ffffffe000201368:	49c020ef          	jal	ffffffe000203804 <printk>
    	    return;
ffffffe00020136c:	0300006f          	j	ffffffe00020139c <task_init+0x56c>
    for (int i = 1; i < nr_tasks; i++) {
ffffffe000201370:	fdc42783          	lw	a5,-36(s0)
ffffffe000201374:	0017879b          	addiw	a5,a5,1
ffffffe000201378:	fcf42e23          	sw	a5,-36(s0)
ffffffe00020137c:	fdc42703          	lw	a4,-36(s0)
ffffffe000201380:	00008797          	auipc	a5,0x8
ffffffe000201384:	c9878793          	addi	a5,a5,-872 # ffffffe000209018 <nr_tasks>
ffffffe000201388:	0007b783          	ld	a5,0(a5)
ffffffe00020138c:	baf76ee3          	bltu	a4,a5,ffffffe000200f48 <task_init+0x118>
	}

     }

    printk("...task_init done!\n");
ffffffe000201390:	00003517          	auipc	a0,0x3
ffffffe000201394:	de850513          	addi	a0,a0,-536 # ffffffe000204178 <_srodata+0x178>
ffffffe000201398:	46c020ef          	jal	ffffffe000203804 <printk>
}
ffffffe00020139c:	04813083          	ld	ra,72(sp)
ffffffe0002013a0:	04013403          	ld	s0,64(sp)
ffffffe0002013a4:	03813483          	ld	s1,56(sp)
ffffffe0002013a8:	05010113          	addi	sp,sp,80
ffffffe0002013ac:	00008067          	ret

ffffffe0002013b0 <dummy>:
int tasks_output_index = 0;
char expected_output[] = "2222222222111111133334222222222211111113";
#include "sbi.h"
#endif

void dummy() {
ffffffe0002013b0:	fd010113          	addi	sp,sp,-48
ffffffe0002013b4:	02113423          	sd	ra,40(sp)
ffffffe0002013b8:	02813023          	sd	s0,32(sp)
ffffffe0002013bc:	03010413          	addi	s0,sp,48
    uint64_t MOD = 1000000007;
ffffffe0002013c0:	3b9ad7b7          	lui	a5,0x3b9ad
ffffffe0002013c4:	a0778793          	addi	a5,a5,-1529 # 3b9aca07 <PHY_SIZE+0x339aca07>
ffffffe0002013c8:	fcf43c23          	sd	a5,-40(s0)
    uint64_t auto_inc_local_var = 0;
ffffffe0002013cc:	fe043423          	sd	zero,-24(s0)
    int last_counter = -1;
ffffffe0002013d0:	fff00793          	li	a5,-1
ffffffe0002013d4:	fef42223          	sw	a5,-28(s0)
    while (1) {
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
ffffffe0002013d8:	fe442783          	lw	a5,-28(s0)
ffffffe0002013dc:	0007871b          	sext.w	a4,a5
ffffffe0002013e0:	fff00793          	li	a5,-1
ffffffe0002013e4:	00f70e63          	beq	a4,a5,ffffffe000201400 <dummy+0x50>
ffffffe0002013e8:	00008797          	auipc	a5,0x8
ffffffe0002013ec:	c2878793          	addi	a5,a5,-984 # ffffffe000209010 <current>
ffffffe0002013f0:	0007b783          	ld	a5,0(a5)
ffffffe0002013f4:	0087b703          	ld	a4,8(a5)
ffffffe0002013f8:	fe442783          	lw	a5,-28(s0)
ffffffe0002013fc:	fcf70ee3          	beq	a4,a5,ffffffe0002013d8 <dummy+0x28>
ffffffe000201400:	00008797          	auipc	a5,0x8
ffffffe000201404:	c1078793          	addi	a5,a5,-1008 # ffffffe000209010 <current>
ffffffe000201408:	0007b783          	ld	a5,0(a5)
ffffffe00020140c:	0087b783          	ld	a5,8(a5)
ffffffe000201410:	fc0784e3          	beqz	a5,ffffffe0002013d8 <dummy+0x28>
            if (current->counter == 1) {
ffffffe000201414:	00008797          	auipc	a5,0x8
ffffffe000201418:	bfc78793          	addi	a5,a5,-1028 # ffffffe000209010 <current>
ffffffe00020141c:	0007b783          	ld	a5,0(a5)
ffffffe000201420:	0087b703          	ld	a4,8(a5)
ffffffe000201424:	00100793          	li	a5,1
ffffffe000201428:	00f71e63          	bne	a4,a5,ffffffe000201444 <dummy+0x94>
                --(current->counter);   // forced the counter to be zero if this thread is going to be scheduled
ffffffe00020142c:	00008797          	auipc	a5,0x8
ffffffe000201430:	be478793          	addi	a5,a5,-1052 # ffffffe000209010 <current>
ffffffe000201434:	0007b783          	ld	a5,0(a5)
ffffffe000201438:	0087b703          	ld	a4,8(a5)
ffffffe00020143c:	fff70713          	addi	a4,a4,-1
ffffffe000201440:	00e7b423          	sd	a4,8(a5)
            }                           // in case that the new counter is also 1, leading the information not printed.
            last_counter = current->counter;
ffffffe000201444:	00008797          	auipc	a5,0x8
ffffffe000201448:	bcc78793          	addi	a5,a5,-1076 # ffffffe000209010 <current>
ffffffe00020144c:	0007b783          	ld	a5,0(a5)
ffffffe000201450:	0087b783          	ld	a5,8(a5)
ffffffe000201454:	fef42223          	sw	a5,-28(s0)
            auto_inc_local_var = (auto_inc_local_var + 1) % MOD;
ffffffe000201458:	fe843783          	ld	a5,-24(s0)
ffffffe00020145c:	00178713          	addi	a4,a5,1
ffffffe000201460:	fd843783          	ld	a5,-40(s0)
ffffffe000201464:	02f777b3          	remu	a5,a4,a5
ffffffe000201468:	fef43423          	sd	a5,-24(s0)
            printk("[PID = %d] is running. auto_inc_local_var = %d\n", current->pid, auto_inc_local_var);
ffffffe00020146c:	00008797          	auipc	a5,0x8
ffffffe000201470:	ba478793          	addi	a5,a5,-1116 # ffffffe000209010 <current>
ffffffe000201474:	0007b783          	ld	a5,0(a5)
ffffffe000201478:	0187b783          	ld	a5,24(a5)
ffffffe00020147c:	fe843603          	ld	a2,-24(s0)
ffffffe000201480:	00078593          	mv	a1,a5
ffffffe000201484:	00003517          	auipc	a0,0x3
ffffffe000201488:	d0c50513          	addi	a0,a0,-756 # ffffffe000204190 <_srodata+0x190>
ffffffe00020148c:	378020ef          	jal	ffffffe000203804 <printk>
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
ffffffe000201490:	f49ff06f          	j	ffffffe0002013d8 <dummy+0x28>

ffffffe000201494 <find_vma>:
            #endif
        }
    }
}

struct vm_area_struct *find_vma(struct mm_struct *mm, uint64_t addr) {
ffffffe000201494:	fd010113          	addi	sp,sp,-48
ffffffe000201498:	02813423          	sd	s0,40(sp)
ffffffe00020149c:	03010413          	addi	s0,sp,48
ffffffe0002014a0:	fca43c23          	sd	a0,-40(s0)
ffffffe0002014a4:	fcb43823          	sd	a1,-48(s0)

    if  (mm == NULL) {
ffffffe0002014a8:	fd843783          	ld	a5,-40(s0)
ffffffe0002014ac:	00079663          	bnez	a5,ffffffe0002014b8 <find_vma+0x24>
	return NULL;
ffffffe0002014b0:	00000793          	li	a5,0
ffffffe0002014b4:	0540006f          	j	ffffffe000201508 <find_vma+0x74>
    }

    for (struct vm_area_struct *vma = mm->mmap;
ffffffe0002014b8:	fd843783          	ld	a5,-40(s0)
ffffffe0002014bc:	0007b783          	ld	a5,0(a5)
ffffffe0002014c0:	fef43423          	sd	a5,-24(s0)
ffffffe0002014c4:	0380006f          	j	ffffffe0002014fc <find_vma+0x68>
         vma != NULL;
         vma = vma->vm_next) {
        if (vma->vm_start <= addr && addr < vma->vm_end) {
ffffffe0002014c8:	fe843783          	ld	a5,-24(s0)
ffffffe0002014cc:	0087b783          	ld	a5,8(a5)
ffffffe0002014d0:	fd043703          	ld	a4,-48(s0)
ffffffe0002014d4:	00f76e63          	bltu	a4,a5,ffffffe0002014f0 <find_vma+0x5c>
ffffffe0002014d8:	fe843783          	ld	a5,-24(s0)
ffffffe0002014dc:	0107b783          	ld	a5,16(a5)
ffffffe0002014e0:	fd043703          	ld	a4,-48(s0)
ffffffe0002014e4:	00f77663          	bgeu	a4,a5,ffffffe0002014f0 <find_vma+0x5c>
           return vma;
ffffffe0002014e8:	fe843783          	ld	a5,-24(s0)
ffffffe0002014ec:	01c0006f          	j	ffffffe000201508 <find_vma+0x74>
         vma = vma->vm_next) {
ffffffe0002014f0:	fe843783          	ld	a5,-24(s0)
ffffffe0002014f4:	0187b783          	ld	a5,24(a5)
ffffffe0002014f8:	fef43423          	sd	a5,-24(s0)
         vma != NULL;
ffffffe0002014fc:	fe843783          	ld	a5,-24(s0)
ffffffe000201500:	fc0794e3          	bnez	a5,ffffffe0002014c8 <find_vma+0x34>
         }
      }

     return NULL;
ffffffe000201504:	00000793          	li	a5,0
}
ffffffe000201508:	00078513          	mv	a0,a5
ffffffe00020150c:	02813403          	ld	s0,40(sp)
ffffffe000201510:	03010113          	addi	sp,sp,48
ffffffe000201514:	00008067          	ret

ffffffe000201518 <do_mmap>:

uint64_t do_mmap(struct mm_struct *mm, uint64_t addr, uint64_t len,
                 uint64_t vm_pgoff, uint64_t vm_filesz, uint64_t flags)
{
ffffffe000201518:	fb010113          	addi	sp,sp,-80
ffffffe00020151c:	04113423          	sd	ra,72(sp)
ffffffe000201520:	04813023          	sd	s0,64(sp)
ffffffe000201524:	05010413          	addi	s0,sp,80
ffffffe000201528:	fca43c23          	sd	a0,-40(s0)
ffffffe00020152c:	fcb43823          	sd	a1,-48(s0)
ffffffe000201530:	fcc43423          	sd	a2,-56(s0)
ffffffe000201534:	fcd43023          	sd	a3,-64(s0)
ffffffe000201538:	fae43c23          	sd	a4,-72(s0)
ffffffe00020153c:	faf43823          	sd	a5,-80(s0)
    if (mm == NULL || len == 0 || addr + len < addr) {
ffffffe000201540:	fd843783          	ld	a5,-40(s0)
ffffffe000201544:	02078063          	beqz	a5,ffffffe000201564 <do_mmap+0x4c>
ffffffe000201548:	fc843783          	ld	a5,-56(s0)
ffffffe00020154c:	00078c63          	beqz	a5,ffffffe000201564 <do_mmap+0x4c>
ffffffe000201550:	fd043703          	ld	a4,-48(s0)
ffffffe000201554:	fc843783          	ld	a5,-56(s0)
ffffffe000201558:	00f707b3          	add	a5,a4,a5
ffffffe00020155c:	fd043703          	ld	a4,-48(s0)
ffffffe000201560:	00e7f663          	bgeu	a5,a4,ffffffe00020156c <do_mmap+0x54>
        return 0;
ffffffe000201564:	00000793          	li	a5,0
ffffffe000201568:	0b00006f          	j	ffffffe000201618 <do_mmap+0x100>
    }

    struct vm_area_struct *vma =
        (struct vm_area_struct *)kalloc();
ffffffe00020156c:	c98ff0ef          	jal	ffffffe000200a04 <kalloc>
ffffffe000201570:	fea43423          	sd	a0,-24(s0)

    if (vma == NULL) {
ffffffe000201574:	fe843783          	ld	a5,-24(s0)
ffffffe000201578:	00079663          	bnez	a5,ffffffe000201584 <do_mmap+0x6c>
        return 0;
ffffffe00020157c:	00000793          	li	a5,0
ffffffe000201580:	0980006f          	j	ffffffe000201618 <do_mmap+0x100>
    }

    vma->vm_mm = mm;
ffffffe000201584:	fe843783          	ld	a5,-24(s0)
ffffffe000201588:	fd843703          	ld	a4,-40(s0)
ffffffe00020158c:	00e7b023          	sd	a4,0(a5)
    vma->vm_start = addr;
ffffffe000201590:	fe843783          	ld	a5,-24(s0)
ffffffe000201594:	fd043703          	ld	a4,-48(s0)
ffffffe000201598:	00e7b423          	sd	a4,8(a5)
    vma->vm_end = addr + len;
ffffffe00020159c:	fd043703          	ld	a4,-48(s0)
ffffffe0002015a0:	fc843783          	ld	a5,-56(s0)
ffffffe0002015a4:	00f70733          	add	a4,a4,a5
ffffffe0002015a8:	fe843783          	ld	a5,-24(s0)
ffffffe0002015ac:	00e7b823          	sd	a4,16(a5)
    vma->vm_flags = flags;
ffffffe0002015b0:	fe843783          	ld	a5,-24(s0)
ffffffe0002015b4:	fb043703          	ld	a4,-80(s0)
ffffffe0002015b8:	02e7b423          	sd	a4,40(a5)
    vma->vm_pgoff = vm_pgoff;
ffffffe0002015bc:	fe843783          	ld	a5,-24(s0)
ffffffe0002015c0:	fc043703          	ld	a4,-64(s0)
ffffffe0002015c4:	02e7b823          	sd	a4,48(a5)
    vma->vm_filesz = vm_filesz;
ffffffe0002015c8:	fe843783          	ld	a5,-24(s0)
ffffffe0002015cc:	fb843703          	ld	a4,-72(s0)
ffffffe0002015d0:	02e7bc23          	sd	a4,56(a5)

    // Insert at the head of the VMA list.
    vma->vm_prev = NULL;
ffffffe0002015d4:	fe843783          	ld	a5,-24(s0)
ffffffe0002015d8:	0207b023          	sd	zero,32(a5)
    vma->vm_next = mm->mmap;
ffffffe0002015dc:	fd843783          	ld	a5,-40(s0)
ffffffe0002015e0:	0007b703          	ld	a4,0(a5)
ffffffe0002015e4:	fe843783          	ld	a5,-24(s0)
ffffffe0002015e8:	00e7bc23          	sd	a4,24(a5)

    if (mm->mmap != NULL) {
ffffffe0002015ec:	fd843783          	ld	a5,-40(s0)
ffffffe0002015f0:	0007b783          	ld	a5,0(a5)
ffffffe0002015f4:	00078a63          	beqz	a5,ffffffe000201608 <do_mmap+0xf0>
        mm->mmap->vm_prev = vma;
ffffffe0002015f8:	fd843783          	ld	a5,-40(s0)
ffffffe0002015fc:	0007b783          	ld	a5,0(a5)
ffffffe000201600:	fe843703          	ld	a4,-24(s0)
ffffffe000201604:	02e7b023          	sd	a4,32(a5)
    }

    mm->mmap = vma;
ffffffe000201608:	fd843783          	ld	a5,-40(s0)
ffffffe00020160c:	fe843703          	ld	a4,-24(s0)
ffffffe000201610:	00e7b023          	sd	a4,0(a5)

    return addr;
ffffffe000201614:	fd043783          	ld	a5,-48(s0)
}
ffffffe000201618:	00078513          	mv	a0,a5
ffffffe00020161c:	04813083          	ld	ra,72(sp)
ffffffe000201620:	04013403          	ld	s0,64(sp)
ffffffe000201624:	05010113          	addi	sp,sp,80
ffffffe000201628:	00008067          	ret

ffffffe00020162c <walk_user_pte>:
/*
 * Return the level-0 PTE for va, or NULL if an intermediate
 * page-table entry is missing. This lab uses 4 KiB user pages.
 */
static uint64_t *walk_user_pte(uint64_t *root, uint64_t va)
{
ffffffe00020162c:	fb010113          	addi	sp,sp,-80
ffffffe000201630:	04813423          	sd	s0,72(sp)
ffffffe000201634:	05010413          	addi	s0,sp,80
ffffffe000201638:	faa43c23          	sd	a0,-72(s0)
ffffffe00020163c:	fab43823          	sd	a1,-80(s0)
    uint64_t *table = root;
ffffffe000201640:	fb843783          	ld	a5,-72(s0)
ffffffe000201644:	fef43423          	sd	a5,-24(s0)

    for (int level = 2; level > 0; level--) {
ffffffe000201648:	00200793          	li	a5,2
ffffffe00020164c:	fef42223          	sw	a5,-28(s0)
ffffffe000201650:	0b40006f          	j	ffffffe000201704 <walk_user_pte+0xd8>
        uint64_t index = (va >> (12 + 9 * level)) & 0x1ff;
ffffffe000201654:	fe442783          	lw	a5,-28(s0)
ffffffe000201658:	00078713          	mv	a4,a5
ffffffe00020165c:	00070793          	mv	a5,a4
ffffffe000201660:	0037979b          	slliw	a5,a5,0x3
ffffffe000201664:	00e787bb          	addw	a5,a5,a4
ffffffe000201668:	0007879b          	sext.w	a5,a5
ffffffe00020166c:	00c7879b          	addiw	a5,a5,12
ffffffe000201670:	0007879b          	sext.w	a5,a5
ffffffe000201674:	00078713          	mv	a4,a5
ffffffe000201678:	fb043783          	ld	a5,-80(s0)
ffffffe00020167c:	00e7d7b3          	srl	a5,a5,a4
ffffffe000201680:	1ff7f793          	andi	a5,a5,511
ffffffe000201684:	fcf43823          	sd	a5,-48(s0)
        uint64_t pte = table[index];
ffffffe000201688:	fd043783          	ld	a5,-48(s0)
ffffffe00020168c:	00379793          	slli	a5,a5,0x3
ffffffe000201690:	fe843703          	ld	a4,-24(s0)
ffffffe000201694:	00f707b3          	add	a5,a4,a5
ffffffe000201698:	0007b783          	ld	a5,0(a5)
ffffffe00020169c:	fcf43423          	sd	a5,-56(s0)

        if (!(pte & PTE_V)) {
ffffffe0002016a0:	fc843783          	ld	a5,-56(s0)
ffffffe0002016a4:	0017f793          	andi	a5,a5,1
ffffffe0002016a8:	00079663          	bnez	a5,ffffffe0002016b4 <walk_user_pte+0x88>
            return NULL;
ffffffe0002016ac:	00000793          	li	a5,0
ffffffe0002016b0:	0800006f          	j	ffffffe000201730 <walk_user_pte+0x104>
        }

        // This lab does not use superpage mappings for user memory.
        if (pte & PTE_RWX_MASK) {
ffffffe0002016b4:	fc843783          	ld	a5,-56(s0)
ffffffe0002016b8:	00e7f793          	andi	a5,a5,14
ffffffe0002016bc:	00078663          	beqz	a5,ffffffe0002016c8 <walk_user_pte+0x9c>
            return NULL;
ffffffe0002016c0:	00000793          	li	a5,0
ffffffe0002016c4:	06c0006f          	j	ffffffe000201730 <walk_user_pte+0x104>
        }

        uint64_t next_pa = ((pte >> 10) & PTE_PPN_MASK) << 12;
ffffffe0002016c8:	fc843783          	ld	a5,-56(s0)
ffffffe0002016cc:	00a7d793          	srli	a5,a5,0xa
ffffffe0002016d0:	00c79713          	slli	a4,a5,0xc
ffffffe0002016d4:	fff007b7          	lui	a5,0xfff00
ffffffe0002016d8:	0087d793          	srli	a5,a5,0x8
ffffffe0002016dc:	00f777b3          	and	a5,a4,a5
ffffffe0002016e0:	fcf43023          	sd	a5,-64(s0)
        table = (uint64_t *)(next_pa + PA2VA_OFFSET);
ffffffe0002016e4:	fc043703          	ld	a4,-64(s0)
ffffffe0002016e8:	fbf00793          	li	a5,-65
ffffffe0002016ec:	01f79793          	slli	a5,a5,0x1f
ffffffe0002016f0:	00f707b3          	add	a5,a4,a5
ffffffe0002016f4:	fef43423          	sd	a5,-24(s0)
    for (int level = 2; level > 0; level--) {
ffffffe0002016f8:	fe442783          	lw	a5,-28(s0)
ffffffe0002016fc:	fff7879b          	addiw	a5,a5,-1 # ffffffffffefffff <VM_END+0xffefffff>
ffffffe000201700:	fef42223          	sw	a5,-28(s0)
ffffffe000201704:	fe442783          	lw	a5,-28(s0)
ffffffe000201708:	0007879b          	sext.w	a5,a5
ffffffe00020170c:	f4f044e3          	bgtz	a5,ffffffe000201654 <walk_user_pte+0x28>
    }

    uint64_t index = (va >> 12) & 0x1ff;
ffffffe000201710:	fb043783          	ld	a5,-80(s0)
ffffffe000201714:	00c7d793          	srli	a5,a5,0xc
ffffffe000201718:	1ff7f793          	andi	a5,a5,511
ffffffe00020171c:	fcf43c23          	sd	a5,-40(s0)
    return &table[index];
ffffffe000201720:	fd843783          	ld	a5,-40(s0)
ffffffe000201724:	00379793          	slli	a5,a5,0x3
ffffffe000201728:	fe843703          	ld	a4,-24(s0)
ffffffe00020172c:	00f707b3          	add	a5,a4,a5
}
ffffffe000201730:	00078513          	mv	a0,a5
ffffffe000201734:	04813403          	ld	s0,72(sp)
ffffffe000201738:	05010113          	addi	sp,sp,80
ffffffe00020173c:	00008067          	ret

ffffffe000201740 <copy_vmas>:

static int copy_vmas(struct task_struct *child)
{
ffffffe000201740:	fd010113          	addi	sp,sp,-48
ffffffe000201744:	02113423          	sd	ra,40(sp)
ffffffe000201748:	02813023          	sd	s0,32(sp)
ffffffe00020174c:	03010413          	addi	s0,sp,48
ffffffe000201750:	fca43c23          	sd	a0,-40(s0)
    for (struct vm_area_struct *vma = current->mm.mmap;
ffffffe000201754:	00008797          	auipc	a5,0x8
ffffffe000201758:	8bc78793          	addi	a5,a5,-1860 # ffffffe000209010 <current>
ffffffe00020175c:	0007b783          	ld	a5,0(a5)
ffffffe000201760:	0b07b783          	ld	a5,176(a5)
ffffffe000201764:	fef43423          	sd	a5,-24(s0)
ffffffe000201768:	0600006f          	j	ffffffe0002017c8 <copy_vmas+0x88>
         vma != NULL;
         vma = vma->vm_next) {
        if (do_mmap(&child->mm,
ffffffe00020176c:	fd843783          	ld	a5,-40(s0)
ffffffe000201770:	0b078513          	addi	a0,a5,176
ffffffe000201774:	fe843783          	ld	a5,-24(s0)
ffffffe000201778:	0087b583          	ld	a1,8(a5)
                    vma->vm_start,
                    vma->vm_end - vma->vm_start,
ffffffe00020177c:	fe843783          	ld	a5,-24(s0)
ffffffe000201780:	0107b703          	ld	a4,16(a5)
ffffffe000201784:	fe843783          	ld	a5,-24(s0)
ffffffe000201788:	0087b783          	ld	a5,8(a5)
        if (do_mmap(&child->mm,
ffffffe00020178c:	40f70633          	sub	a2,a4,a5
ffffffe000201790:	fe843783          	ld	a5,-24(s0)
ffffffe000201794:	0307b683          	ld	a3,48(a5)
ffffffe000201798:	fe843783          	ld	a5,-24(s0)
ffffffe00020179c:	0387b703          	ld	a4,56(a5)
ffffffe0002017a0:	fe843783          	ld	a5,-24(s0)
ffffffe0002017a4:	0287b783          	ld	a5,40(a5)
ffffffe0002017a8:	d71ff0ef          	jal	ffffffe000201518 <do_mmap>
ffffffe0002017ac:	00050793          	mv	a5,a0
ffffffe0002017b0:	00079663          	bnez	a5,ffffffe0002017bc <copy_vmas+0x7c>
                    vma->vm_pgoff,
                    vma->vm_filesz,
                    vma->vm_flags) == 0) {
            return -1;
ffffffe0002017b4:	fff00793          	li	a5,-1
ffffffe0002017b8:	01c0006f          	j	ffffffe0002017d4 <copy_vmas+0x94>
         vma = vma->vm_next) {
ffffffe0002017bc:	fe843783          	ld	a5,-24(s0)
ffffffe0002017c0:	0187b783          	ld	a5,24(a5)
ffffffe0002017c4:	fef43423          	sd	a5,-24(s0)
         vma != NULL;
ffffffe0002017c8:	fe843783          	ld	a5,-24(s0)
ffffffe0002017cc:	fa0790e3          	bnez	a5,ffffffe00020176c <copy_vmas+0x2c>
        }
    }

    return 0;
ffffffe0002017d0:	00000793          	li	a5,0
}
ffffffe0002017d4:	00078513          	mv	a0,a5
ffffffe0002017d8:	02813083          	ld	ra,40(sp)
ffffffe0002017dc:	02013403          	ld	s0,32(sp)
ffffffe0002017e0:	03010113          	addi	sp,sp,48
ffffffe0002017e4:	00008067          	ret

ffffffe0002017e8 <copy_mapped_user_pages>:

static int copy_mapped_user_pages(struct task_struct *child)
{
ffffffe0002017e8:	f8010113          	addi	sp,sp,-128
ffffffe0002017ec:	06113c23          	sd	ra,120(sp)
ffffffe0002017f0:	06813823          	sd	s0,112(sp)
ffffffe0002017f4:	08010413          	addi	s0,sp,128
ffffffe0002017f8:	f8a43423          	sd	a0,-120(s0)
    for (struct vm_area_struct *vma = current->mm.mmap;
ffffffe0002017fc:	00008797          	auipc	a5,0x8
ffffffe000201800:	81478793          	addi	a5,a5,-2028 # ffffffe000209010 <current>
ffffffe000201804:	0007b783          	ld	a5,0(a5)
ffffffe000201808:	0b07b783          	ld	a5,176(a5)
ffffffe00020180c:	fef43423          	sd	a5,-24(s0)
ffffffe000201810:	1940006f          	j	ffffffe0002019a4 <copy_mapped_user_pages+0x1bc>
         vma != NULL;
         vma = vma->vm_next) {
        uint64_t va_start = PGROUNDDOWN(vma->vm_start);
ffffffe000201814:	fe843783          	ld	a5,-24(s0)
ffffffe000201818:	0087b703          	ld	a4,8(a5)
ffffffe00020181c:	fffff7b7          	lui	a5,0xfffff
ffffffe000201820:	00f777b3          	and	a5,a4,a5
ffffffe000201824:	fcf43c23          	sd	a5,-40(s0)
        uint64_t va_end = PGROUNDUP(vma->vm_end);
ffffffe000201828:	fe843783          	ld	a5,-24(s0)
ffffffe00020182c:	0107b703          	ld	a4,16(a5) # fffffffffffff010 <VM_END+0xfffff010>
ffffffe000201830:	000017b7          	lui	a5,0x1
ffffffe000201834:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe000201838:	00f70733          	add	a4,a4,a5
ffffffe00020183c:	fffff7b7          	lui	a5,0xfffff
ffffffe000201840:	00f777b3          	and	a5,a4,a5
ffffffe000201844:	fcf43823          	sd	a5,-48(s0)

        for (uint64_t va = va_start; va < va_end; va += PGSIZE) {
ffffffe000201848:	fd843783          	ld	a5,-40(s0)
ffffffe00020184c:	fef43023          	sd	a5,-32(s0)
ffffffe000201850:	13c0006f          	j	ffffffe00020198c <copy_mapped_user_pages+0x1a4>
            uint64_t *parent_pte = walk_user_pte(current->pgd, va);
ffffffe000201854:	00007797          	auipc	a5,0x7
ffffffe000201858:	7bc78793          	addi	a5,a5,1980 # ffffffe000209010 <current>
ffffffe00020185c:	0007b783          	ld	a5,0(a5)
ffffffe000201860:	0a87b783          	ld	a5,168(a5)
ffffffe000201864:	fe043583          	ld	a1,-32(s0)
ffffffe000201868:	00078513          	mv	a0,a5
ffffffe00020186c:	dc1ff0ef          	jal	ffffffe00020162c <walk_user_pte>
ffffffe000201870:	fca43423          	sd	a0,-56(s0)

            if (parent_pte == NULL ||
ffffffe000201874:	fc843783          	ld	a5,-56(s0)
ffffffe000201878:	0e078c63          	beqz	a5,ffffffe000201970 <copy_mapped_user_pages+0x188>
                !(*parent_pte & PTE_V) ||
ffffffe00020187c:	fc843783          	ld	a5,-56(s0)
ffffffe000201880:	0007b783          	ld	a5,0(a5)
ffffffe000201884:	0017f793          	andi	a5,a5,1
            if (parent_pte == NULL ||
ffffffe000201888:	0e078463          	beqz	a5,ffffffe000201970 <copy_mapped_user_pages+0x188>
                !(*parent_pte & PTE_RWX_MASK)) {
ffffffe00020188c:	fc843783          	ld	a5,-56(s0)
ffffffe000201890:	0007b783          	ld	a5,0(a5)
ffffffe000201894:	00e7f793          	andi	a5,a5,14
                !(*parent_pte & PTE_V) ||
ffffffe000201898:	0c078c63          	beqz	a5,ffffffe000201970 <copy_mapped_user_pages+0x188>
                // This VMA page has not been demand-paged yet.
                continue;
            }

            uint64_t *child_pte = walk_user_pte(child->pgd, va);
ffffffe00020189c:	f8843783          	ld	a5,-120(s0)
ffffffe0002018a0:	0a87b783          	ld	a5,168(a5)
ffffffe0002018a4:	fe043583          	ld	a1,-32(s0)
ffffffe0002018a8:	00078513          	mv	a0,a5
ffffffe0002018ac:	d81ff0ef          	jal	ffffffe00020162c <walk_user_pte>
ffffffe0002018b0:	fca43023          	sd	a0,-64(s0)
            if (child_pte != NULL && (*child_pte & PTE_V)) {
ffffffe0002018b4:	fc043783          	ld	a5,-64(s0)
ffffffe0002018b8:	00078a63          	beqz	a5,ffffffe0002018cc <copy_mapped_user_pages+0xe4>
ffffffe0002018bc:	fc043783          	ld	a5,-64(s0)
ffffffe0002018c0:	0007b783          	ld	a5,0(a5)
ffffffe0002018c4:	0017f793          	andi	a5,a5,1
ffffffe0002018c8:	0a079863          	bnez	a5,ffffffe000201978 <copy_mapped_user_pages+0x190>
                // Avoid copying a page twice if rounded VMA ranges overlap.
                continue;
            }

            void *child_page = alloc_page();
ffffffe0002018cc:	8c4ff0ef          	jal	ffffffe000200990 <alloc_page>
ffffffe0002018d0:	faa43c23          	sd	a0,-72(s0)
            if (child_page == NULL) {
ffffffe0002018d4:	fb843783          	ld	a5,-72(s0)
ffffffe0002018d8:	00079663          	bnez	a5,ffffffe0002018e4 <copy_mapped_user_pages+0xfc>
                return -1;
ffffffe0002018dc:	fff00793          	li	a5,-1
ffffffe0002018e0:	0d00006f          	j	ffffffe0002019b0 <copy_mapped_user_pages+0x1c8>
            }

            uint64_t parent_pa =
                ((*parent_pte >> 10) & PTE_PPN_MASK) << 12;
ffffffe0002018e4:	fc843783          	ld	a5,-56(s0)
ffffffe0002018e8:	0007b783          	ld	a5,0(a5)
ffffffe0002018ec:	00a7d793          	srli	a5,a5,0xa
ffffffe0002018f0:	00c79713          	slli	a4,a5,0xc
            uint64_t parent_pa =
ffffffe0002018f4:	fff007b7          	lui	a5,0xfff00
ffffffe0002018f8:	0087d793          	srli	a5,a5,0x8
ffffffe0002018fc:	00f777b3          	and	a5,a4,a5
ffffffe000201900:	faf43823          	sd	a5,-80(s0)
            void *parent_page = (void *)(parent_pa + PA2VA_OFFSET);
ffffffe000201904:	fb043703          	ld	a4,-80(s0)
ffffffe000201908:	fbf00793          	li	a5,-65
ffffffe00020190c:	01f79793          	slli	a5,a5,0x1f
ffffffe000201910:	00f707b3          	add	a5,a4,a5
ffffffe000201914:	faf43423          	sd	a5,-88(s0)

            memcpy(child_page, parent_page, PGSIZE);
ffffffe000201918:	00001637          	lui	a2,0x1
ffffffe00020191c:	fa843583          	ld	a1,-88(s0)
ffffffe000201920:	fb843503          	ld	a0,-72(s0)
ffffffe000201924:	070020ef          	jal	ffffffe000203994 <memcpy>

            uint64_t child_pa =
                (uint64_t)child_page - PA2VA_OFFSET;
ffffffe000201928:	fb843703          	ld	a4,-72(s0)
            uint64_t child_pa =
ffffffe00020192c:	04100793          	li	a5,65
ffffffe000201930:	01f79793          	slli	a5,a5,0x1f
ffffffe000201934:	00f707b3          	add	a5,a4,a5
ffffffe000201938:	faf43023          	sd	a5,-96(s0)
            uint64_t perm = *parent_pte & 0xff;
ffffffe00020193c:	fc843783          	ld	a5,-56(s0)
ffffffe000201940:	0007b783          	ld	a5,0(a5) # fffffffffff00000 <VM_END+0xfff00000>
ffffffe000201944:	0ff7f793          	zext.b	a5,a5
ffffffe000201948:	f8f43c23          	sd	a5,-104(s0)

            create_mapping(child->pgd, va, child_pa, PGSIZE, perm);
ffffffe00020194c:	f8843783          	ld	a5,-120(s0)
ffffffe000201950:	0a87b783          	ld	a5,168(a5)
ffffffe000201954:	f9843703          	ld	a4,-104(s0)
ffffffe000201958:	000016b7          	lui	a3,0x1
ffffffe00020195c:	fa043603          	ld	a2,-96(s0)
ffffffe000201960:	fe043583          	ld	a1,-32(s0)
ffffffe000201964:	00078513          	mv	a0,a5
ffffffe000201968:	4f1000ef          	jal	ffffffe000202658 <create_mapping>
ffffffe00020196c:	0100006f          	j	ffffffe00020197c <copy_mapped_user_pages+0x194>
                continue;
ffffffe000201970:	00000013          	nop
ffffffe000201974:	0080006f          	j	ffffffe00020197c <copy_mapped_user_pages+0x194>
                continue;
ffffffe000201978:	00000013          	nop
        for (uint64_t va = va_start; va < va_end; va += PGSIZE) {
ffffffe00020197c:	fe043703          	ld	a4,-32(s0)
ffffffe000201980:	000017b7          	lui	a5,0x1
ffffffe000201984:	00f707b3          	add	a5,a4,a5
ffffffe000201988:	fef43023          	sd	a5,-32(s0)
ffffffe00020198c:	fe043703          	ld	a4,-32(s0)
ffffffe000201990:	fd043783          	ld	a5,-48(s0)
ffffffe000201994:	ecf760e3          	bltu	a4,a5,ffffffe000201854 <copy_mapped_user_pages+0x6c>
         vma = vma->vm_next) {
ffffffe000201998:	fe843783          	ld	a5,-24(s0)
ffffffe00020199c:	0187b783          	ld	a5,24(a5) # 1018 <PGSIZE+0x18>
ffffffe0002019a0:	fef43423          	sd	a5,-24(s0)
         vma != NULL;
ffffffe0002019a4:	fe843783          	ld	a5,-24(s0)
ffffffe0002019a8:	e60796e3          	bnez	a5,ffffffe000201814 <copy_mapped_user_pages+0x2c>
        }
    }

    return 0;
ffffffe0002019ac:	00000793          	li	a5,0
}
ffffffe0002019b0:	00078513          	mv	a0,a5
ffffffe0002019b4:	07813083          	ld	ra,120(sp)
ffffffe0002019b8:	07013403          	ld	s0,112(sp)
ffffffe0002019bc:	08010113          	addi	sp,sp,128
ffffffe0002019c0:	00008067          	ret

ffffffe0002019c4 <do_fork>:

uint64_t do_fork(struct pt_regs *regs)
{
ffffffe0002019c4:	fc010113          	addi	sp,sp,-64
ffffffe0002019c8:	02113c23          	sd	ra,56(sp)
ffffffe0002019cc:	02813823          	sd	s0,48(sp)
ffffffe0002019d0:	04010413          	addi	s0,sp,64
ffffffe0002019d4:	fca43423          	sd	a0,-56(s0)
    if (nr_tasks >= NR_TASKS) {
ffffffe0002019d8:	00007797          	auipc	a5,0x7
ffffffe0002019dc:	64078793          	addi	a5,a5,1600 # ffffffe000209018 <nr_tasks>
ffffffe0002019e0:	0007b703          	ld	a4,0(a5)
ffffffe0002019e4:	00800793          	li	a5,8
ffffffe0002019e8:	00e7fc63          	bgeu	a5,a4,ffffffe000201a00 <do_fork+0x3c>
        printk("do_fork: task table is full\n");
ffffffe0002019ec:	00002517          	auipc	a0,0x2
ffffffe0002019f0:	7d450513          	addi	a0,a0,2004 # ffffffe0002041c0 <_srodata+0x1c0>
ffffffe0002019f4:	611010ef          	jal	ffffffe000203804 <printk>
        return (uint64_t)-1;
ffffffe0002019f8:	fff00793          	li	a5,-1
ffffffe0002019fc:	1dc0006f          	j	ffffffe000201bd8 <do_fork+0x214>

    /*
     * regs points into the parent's kernel-stack page.
     * Preserve its offset when locating the copied child frame.
     */
    uint64_t regs_offset = (uint64_t)regs - (uint64_t)current;
ffffffe000201a00:	fc843783          	ld	a5,-56(s0)
ffffffe000201a04:	00007717          	auipc	a4,0x7
ffffffe000201a08:	60c70713          	addi	a4,a4,1548 # ffffffe000209010 <current>
ffffffe000201a0c:	00073703          	ld	a4,0(a4)
ffffffe000201a10:	40e787b3          	sub	a5,a5,a4
ffffffe000201a14:	fef43423          	sd	a5,-24(s0)

    struct task_struct *child =
        (struct task_struct *)kalloc();
ffffffe000201a18:	fedfe0ef          	jal	ffffffe000200a04 <kalloc>
ffffffe000201a1c:	fea43023          	sd	a0,-32(s0)

    if (child == NULL) {
ffffffe000201a20:	fe043783          	ld	a5,-32(s0)
ffffffe000201a24:	00079c63          	bnez	a5,ffffffe000201a3c <do_fork+0x78>
        printk("do_fork: cannot allocate child task page\n");
ffffffe000201a28:	00002517          	auipc	a0,0x2
ffffffe000201a2c:	7b850513          	addi	a0,a0,1976 # ffffffe0002041e0 <_srodata+0x1e0>
ffffffe000201a30:	5d5010ef          	jal	ffffffe000203804 <printk>
        return (uint64_t)-1;
ffffffe000201a34:	fff00793          	li	a5,-1
ffffffe000201a38:	1a00006f          	j	ffffffe000201bd8 <do_fork+0x214>
    }

    // Copy task_struct and the active kernel stack, including the trap frame.
    memcpy(child, current, PGSIZE);
ffffffe000201a3c:	00007797          	auipc	a5,0x7
ffffffe000201a40:	5d478793          	addi	a5,a5,1492 # ffffffe000209010 <current>
ffffffe000201a44:	0007b783          	ld	a5,0(a5)
ffffffe000201a48:	00001637          	lui	a2,0x1
ffffffe000201a4c:	00078593          	mv	a1,a5
ffffffe000201a50:	fe043503          	ld	a0,-32(s0)
ffffffe000201a54:	741010ef          	jal	ffffffe000203994 <memcpy>

    child->pid = nr_tasks;
ffffffe000201a58:	00007797          	auipc	a5,0x7
ffffffe000201a5c:	5c078793          	addi	a5,a5,1472 # ffffffe000209018 <nr_tasks>
ffffffe000201a60:	0007b703          	ld	a4,0(a5)
ffffffe000201a64:	fe043783          	ld	a5,-32(s0)
ffffffe000201a68:	00e7bc23          	sd	a4,24(a5)
    child->state = TASK_RUNNING;
ffffffe000201a6c:	fe043783          	ld	a5,-32(s0)
ffffffe000201a70:	0007b023          	sd	zero,0(a5)

    child->mm.mmap = NULL;
ffffffe000201a74:	fe043783          	ld	a5,-32(s0)
ffffffe000201a78:	0a07b823          	sd	zero,176(a5)

    // Give the child a fresh root page table with the kernel mappings.
    child->pgd = (uint64_t *)alloc_page();
ffffffe000201a7c:	f15fe0ef          	jal	ffffffe000200990 <alloc_page>
ffffffe000201a80:	00050713          	mv	a4,a0
ffffffe000201a84:	fe043783          	ld	a5,-32(s0)
ffffffe000201a88:	0ae7b423          	sd	a4,168(a5)
    if (child->pgd == NULL) {
ffffffe000201a8c:	fe043783          	ld	a5,-32(s0)
ffffffe000201a90:	0a87b783          	ld	a5,168(a5)
ffffffe000201a94:	00079c63          	bnez	a5,ffffffe000201aac <do_fork+0xe8>
        printk("do_fork: cannot allocate child page table\n");
ffffffe000201a98:	00002517          	auipc	a0,0x2
ffffffe000201a9c:	77850513          	addi	a0,a0,1912 # ffffffe000204210 <_srodata+0x210>
ffffffe000201aa0:	565010ef          	jal	ffffffe000203804 <printk>
        return (uint64_t)-1;
ffffffe000201aa4:	fff00793          	li	a5,-1
ffffffe000201aa8:	1300006f          	j	ffffffe000201bd8 <do_fork+0x214>
    }
    memcpy(child->pgd, swapper_pg_dir, PGSIZE);
ffffffe000201aac:	fe043783          	ld	a5,-32(s0)
ffffffe000201ab0:	0a87b783          	ld	a5,168(a5)
ffffffe000201ab4:	00001637          	lui	a2,0x1
ffffffe000201ab8:	00009597          	auipc	a1,0x9
ffffffe000201abc:	54858593          	addi	a1,a1,1352 # ffffffe00020b000 <swapper_pg_dir>
ffffffe000201ac0:	00078513          	mv	a0,a5
ffffffe000201ac4:	6d1010ef          	jal	ffffffe000203994 <memcpy>

    if (copy_vmas(child) != 0) {
ffffffe000201ac8:	fe043503          	ld	a0,-32(s0)
ffffffe000201acc:	c75ff0ef          	jal	ffffffe000201740 <copy_vmas>
ffffffe000201ad0:	00050793          	mv	a5,a0
ffffffe000201ad4:	00078c63          	beqz	a5,ffffffe000201aec <do_fork+0x128>
        printk("do_fork: cannot copy VMA list\n");
ffffffe000201ad8:	00002517          	auipc	a0,0x2
ffffffe000201adc:	76850513          	addi	a0,a0,1896 # ffffffe000204240 <_srodata+0x240>
ffffffe000201ae0:	525010ef          	jal	ffffffe000203804 <printk>
        return (uint64_t)-1;
ffffffe000201ae4:	fff00793          	li	a5,-1
ffffffe000201ae8:	0f00006f          	j	ffffffe000201bd8 <do_fork+0x214>
    }

    if (copy_mapped_user_pages(child) != 0) {
ffffffe000201aec:	fe043503          	ld	a0,-32(s0)
ffffffe000201af0:	cf9ff0ef          	jal	ffffffe0002017e8 <copy_mapped_user_pages>
ffffffe000201af4:	00050793          	mv	a5,a0
ffffffe000201af8:	00078c63          	beqz	a5,ffffffe000201b10 <do_fork+0x14c>
        printk("do_fork: cannot copy mapped user page\n");
ffffffe000201afc:	00002517          	auipc	a0,0x2
ffffffe000201b00:	76450513          	addi	a0,a0,1892 # ffffffe000204260 <_srodata+0x260>
ffffffe000201b04:	501010ef          	jal	ffffffe000203804 <printk>
        return (uint64_t)-1;
ffffffe000201b08:	fff00793          	li	a5,-1
ffffffe000201b0c:	0cc0006f          	j	ffffffe000201bd8 <do_fork+0x214>
    }

    struct pt_regs *child_regs =
        (struct pt_regs *)((uint64_t)child + regs_offset);
ffffffe000201b10:	fe043703          	ld	a4,-32(s0)
ffffffe000201b14:	fe843783          	ld	a5,-24(s0)
ffffffe000201b18:	00f707b3          	add	a5,a4,a5
    struct pt_regs *child_regs =
ffffffe000201b1c:	fcf43c23          	sd	a5,-40(s0)

    // Parent's fork() returns the child PID; child's fork() returns 0.
    child_regs->x[10] = 0;
ffffffe000201b20:	fd843783          	ld	a5,-40(s0)
ffffffe000201b24:	0407b823          	sd	zero,80(a5)

    // Resume after the ecall instruction in the child.
    child_regs->sepc += 4;
ffffffe000201b28:	fd843783          	ld	a5,-40(s0)
ffffffe000201b2c:	1007b783          	ld	a5,256(a5)
ffffffe000201b30:	00478713          	addi	a4,a5,4
ffffffe000201b34:	fd843783          	ld	a5,-40(s0)
ffffffe000201b38:	10e7b023          	sd	a4,256(a5)

    /*
     * entry.S pads the stack by 8 bytes before calling trap_handler.
     * The child resumes at the instruction that removes that padding.
     */
    child->thread.ra = (uint64_t)__ret_from_fork;
ffffffe000201b3c:	ffffe717          	auipc	a4,0xffffe
ffffffe000201b40:	71870713          	addi	a4,a4,1816 # ffffffe000200254 <__ret_from_fork>
ffffffe000201b44:	fe043783          	ld	a5,-32(s0)
ffffffe000201b48:	02e7b023          	sd	a4,32(a5)
    child->thread.sp = (uint64_t)child_regs - 8;
ffffffe000201b4c:	fd843783          	ld	a5,-40(s0)
ffffffe000201b50:	ff878713          	addi	a4,a5,-8
ffffffe000201b54:	fe043783          	ld	a5,-32(s0)
ffffffe000201b58:	02e7b423          	sd	a4,40(a5)

    // The child begins in S-mode trap-return code.
    child->thread.sscratch = 0;
ffffffe000201b5c:	fe043783          	ld	a5,-32(s0)
ffffffe000201b60:	0a07b023          	sd	zero,160(a5)

    // Publish the fully initialized child to the scheduler.
    task[nr_tasks] = child;
ffffffe000201b64:	00007797          	auipc	a5,0x7
ffffffe000201b68:	4b478793          	addi	a5,a5,1204 # ffffffe000209018 <nr_tasks>
ffffffe000201b6c:	0007b783          	ld	a5,0(a5)
ffffffe000201b70:	00007717          	auipc	a4,0x7
ffffffe000201b74:	4c870713          	addi	a4,a4,1224 # ffffffe000209038 <task>
ffffffe000201b78:	00379793          	slli	a5,a5,0x3
ffffffe000201b7c:	00f707b3          	add	a5,a4,a5
ffffffe000201b80:	fe043703          	ld	a4,-32(s0)
ffffffe000201b84:	00e7b023          	sd	a4,0(a5)
    nr_tasks++;
ffffffe000201b88:	00007797          	auipc	a5,0x7
ffffffe000201b8c:	49078793          	addi	a5,a5,1168 # ffffffe000209018 <nr_tasks>
ffffffe000201b90:	0007b783          	ld	a5,0(a5)
ffffffe000201b94:	00178713          	addi	a4,a5,1
ffffffe000201b98:	00007797          	auipc	a5,0x7
ffffffe000201b9c:	48078793          	addi	a5,a5,1152 # ffffffe000209018 <nr_tasks>
ffffffe000201ba0:	00e7b023          	sd	a4,0(a5)

    printk("[PID = %lu] forked from [PID = %lu]\n",
ffffffe000201ba4:	fe043783          	ld	a5,-32(s0)
ffffffe000201ba8:	0187b703          	ld	a4,24(a5)
           child->pid, current->pid);
ffffffe000201bac:	00007797          	auipc	a5,0x7
ffffffe000201bb0:	46478793          	addi	a5,a5,1124 # ffffffe000209010 <current>
ffffffe000201bb4:	0007b783          	ld	a5,0(a5)
    printk("[PID = %lu] forked from [PID = %lu]\n",
ffffffe000201bb8:	0187b783          	ld	a5,24(a5)
ffffffe000201bbc:	00078613          	mv	a2,a5
ffffffe000201bc0:	00070593          	mv	a1,a4
ffffffe000201bc4:	00002517          	auipc	a0,0x2
ffffffe000201bc8:	6c450513          	addi	a0,a0,1732 # ffffffe000204288 <_srodata+0x288>
ffffffe000201bcc:	439010ef          	jal	ffffffe000203804 <printk>

    return child->pid;
ffffffe000201bd0:	fe043783          	ld	a5,-32(s0)
ffffffe000201bd4:	0187b783          	ld	a5,24(a5)
}
ffffffe000201bd8:	00078513          	mv	a0,a5
ffffffe000201bdc:	03813083          	ld	ra,56(sp)
ffffffe000201be0:	03013403          	ld	s0,48(sp)
ffffffe000201be4:	04010113          	addi	sp,sp,64
ffffffe000201be8:	00008067          	ret

ffffffe000201bec <sbi_ecall>:
    uint64_t arg1,
    uint64_t arg2,
    uint64_t arg3,
    uint64_t arg4,
    uint64_t arg5
) {
ffffffe000201bec:	f9010113          	addi	sp,sp,-112
ffffffe000201bf0:	06813423          	sd	s0,104(sp)
ffffffe000201bf4:	07010413          	addi	s0,sp,112
ffffffe000201bf8:	fca43423          	sd	a0,-56(s0)
ffffffe000201bfc:	fcb43023          	sd	a1,-64(s0)
ffffffe000201c00:	fac43c23          	sd	a2,-72(s0)
ffffffe000201c04:	fad43823          	sd	a3,-80(s0)
ffffffe000201c08:	fae43423          	sd	a4,-88(s0)
ffffffe000201c0c:	faf43023          	sd	a5,-96(s0)
ffffffe000201c10:	f9043c23          	sd	a6,-104(s0)
ffffffe000201c14:	f9143823          	sd	a7,-112(s0)
    register uint64_t a0 asm("a0") = arg0;
ffffffe000201c18:	fb843503          	ld	a0,-72(s0)
    register uint64_t a1 asm("a1") = arg1;
ffffffe000201c1c:	fb043583          	ld	a1,-80(s0)
    register uint64_t a2 asm("a2") = arg2;
ffffffe000201c20:	fa843603          	ld	a2,-88(s0)
    register uint64_t a3 asm("a3") = arg3;
ffffffe000201c24:	fa043683          	ld	a3,-96(s0)
    register uint64_t a4 asm("a4") = arg4;
ffffffe000201c28:	f9843703          	ld	a4,-104(s0)
    register uint64_t a5 asm("a5") = arg5;
ffffffe000201c2c:	f9043783          	ld	a5,-112(s0)
    register uint64_t a6 asm("a6") = fid;
ffffffe000201c30:	fc043803          	ld	a6,-64(s0)
    register uint64_t a7 asm("a7") = eid;
ffffffe000201c34:	fc843883          	ld	a7,-56(s0)

    asm volatile (
ffffffe000201c38:	00000073          	ecall
        : "r"(a2), "r"(a3), "r"(a4), "r"(a5),
          "r"(a6), "r"(a7)
        : "memory"
    );

    struct sbiret ret = {
ffffffe000201c3c:	00050793          	mv	a5,a0
ffffffe000201c40:	fcf43823          	sd	a5,-48(s0)
ffffffe000201c44:	00058793          	mv	a5,a1
ffffffe000201c48:	fcf43c23          	sd	a5,-40(s0)
        .error = a0,
        .value = a1
    };

    return ret;
ffffffe000201c4c:	fd043783          	ld	a5,-48(s0)
ffffffe000201c50:	fef43023          	sd	a5,-32(s0)
ffffffe000201c54:	fd843783          	ld	a5,-40(s0)
ffffffe000201c58:	fef43423          	sd	a5,-24(s0)
ffffffe000201c5c:	fe043703          	ld	a4,-32(s0)
ffffffe000201c60:	fe843783          	ld	a5,-24(s0)
ffffffe000201c64:	00070313          	mv	t1,a4
ffffffe000201c68:	00078393          	mv	t2,a5
ffffffe000201c6c:	00030713          	mv	a4,t1
ffffffe000201c70:	00038793          	mv	a5,t2
}
ffffffe000201c74:	00070513          	mv	a0,a4
ffffffe000201c78:	00078593          	mv	a1,a5
ffffffe000201c7c:	06813403          	ld	s0,104(sp)
ffffffe000201c80:	07010113          	addi	sp,sp,112
ffffffe000201c84:	00008067          	ret

ffffffe000201c88 <sbi_debug_console_write_byte>:

struct sbiret sbi_debug_console_write_byte(uint8_t byte) {
ffffffe000201c88:	fc010113          	addi	sp,sp,-64
ffffffe000201c8c:	02113c23          	sd	ra,56(sp)
ffffffe000201c90:	02813823          	sd	s0,48(sp)
ffffffe000201c94:	03213423          	sd	s2,40(sp)
ffffffe000201c98:	03313023          	sd	s3,32(sp)
ffffffe000201c9c:	04010413          	addi	s0,sp,64
ffffffe000201ca0:	00050793          	mv	a5,a0
ffffffe000201ca4:	fcf407a3          	sb	a5,-49(s0)
    return sbi_ecall(
ffffffe000201ca8:	fcf44603          	lbu	a2,-49(s0)
ffffffe000201cac:	00000893          	li	a7,0
ffffffe000201cb0:	00000813          	li	a6,0
ffffffe000201cb4:	00000793          	li	a5,0
ffffffe000201cb8:	00000713          	li	a4,0
ffffffe000201cbc:	00000693          	li	a3,0
ffffffe000201cc0:	00200593          	li	a1,2
ffffffe000201cc4:	44424537          	lui	a0,0x44424
ffffffe000201cc8:	34e50513          	addi	a0,a0,846 # 4442434e <PHY_SIZE+0x3c42434e>
ffffffe000201ccc:	f21ff0ef          	jal	ffffffe000201bec <sbi_ecall>
ffffffe000201cd0:	00050713          	mv	a4,a0
ffffffe000201cd4:	00058793          	mv	a5,a1
ffffffe000201cd8:	fce43823          	sd	a4,-48(s0)
ffffffe000201cdc:	fcf43c23          	sd	a5,-40(s0)
ffffffe000201ce0:	fd043703          	ld	a4,-48(s0)
ffffffe000201ce4:	fd843783          	ld	a5,-40(s0)
ffffffe000201ce8:	00070913          	mv	s2,a4
ffffffe000201cec:	00078993          	mv	s3,a5
ffffffe000201cf0:	00090713          	mv	a4,s2
ffffffe000201cf4:	00098793          	mv	a5,s3
        0x4442434E,   // Debug Console Extension
        0x2,          // Write Byte
        byte,
        0, 0, 0, 0, 0
    );
}
ffffffe000201cf8:	00070513          	mv	a0,a4
ffffffe000201cfc:	00078593          	mv	a1,a5
ffffffe000201d00:	03813083          	ld	ra,56(sp)
ffffffe000201d04:	03013403          	ld	s0,48(sp)
ffffffe000201d08:	02813903          	ld	s2,40(sp)
ffffffe000201d0c:	02013983          	ld	s3,32(sp)
ffffffe000201d10:	04010113          	addi	sp,sp,64
ffffffe000201d14:	00008067          	ret

ffffffe000201d18 <sbi_system_reset>:

struct sbiret sbi_system_reset(
    uint32_t reset_type,
    uint32_t reset_reason
) {
ffffffe000201d18:	fc010113          	addi	sp,sp,-64
ffffffe000201d1c:	02113c23          	sd	ra,56(sp)
ffffffe000201d20:	02813823          	sd	s0,48(sp)
ffffffe000201d24:	03213423          	sd	s2,40(sp)
ffffffe000201d28:	03313023          	sd	s3,32(sp)
ffffffe000201d2c:	04010413          	addi	s0,sp,64
ffffffe000201d30:	00050793          	mv	a5,a0
ffffffe000201d34:	00058713          	mv	a4,a1
ffffffe000201d38:	fcf42623          	sw	a5,-52(s0)
ffffffe000201d3c:	00070793          	mv	a5,a4
ffffffe000201d40:	fcf42423          	sw	a5,-56(s0)
    return sbi_ecall(
ffffffe000201d44:	fcc46603          	lwu	a2,-52(s0)
ffffffe000201d48:	fc846683          	lwu	a3,-56(s0)
ffffffe000201d4c:	00000893          	li	a7,0
ffffffe000201d50:	00000813          	li	a6,0
ffffffe000201d54:	00000793          	li	a5,0
ffffffe000201d58:	00000713          	li	a4,0
ffffffe000201d5c:	00000593          	li	a1,0
ffffffe000201d60:	53525537          	lui	a0,0x53525
ffffffe000201d64:	35450513          	addi	a0,a0,852 # 53525354 <PHY_SIZE+0x4b525354>
ffffffe000201d68:	e85ff0ef          	jal	ffffffe000201bec <sbi_ecall>
ffffffe000201d6c:	00050713          	mv	a4,a0
ffffffe000201d70:	00058793          	mv	a5,a1
ffffffe000201d74:	fce43823          	sd	a4,-48(s0)
ffffffe000201d78:	fcf43c23          	sd	a5,-40(s0)
ffffffe000201d7c:	fd043703          	ld	a4,-48(s0)
ffffffe000201d80:	fd843783          	ld	a5,-40(s0)
ffffffe000201d84:	00070913          	mv	s2,a4
ffffffe000201d88:	00078993          	mv	s3,a5
ffffffe000201d8c:	00090713          	mv	a4,s2
ffffffe000201d90:	00098793          	mv	a5,s3
        0x0,          // System Reset function
        reset_type,
        reset_reason,
        0, 0, 0, 0
    );
}
ffffffe000201d94:	00070513          	mv	a0,a4
ffffffe000201d98:	00078593          	mv	a1,a5
ffffffe000201d9c:	03813083          	ld	ra,56(sp)
ffffffe000201da0:	03013403          	ld	s0,48(sp)
ffffffe000201da4:	02813903          	ld	s2,40(sp)
ffffffe000201da8:	02013983          	ld	s3,32(sp)
ffffffe000201dac:	04010113          	addi	sp,sp,64
ffffffe000201db0:	00008067          	ret

ffffffe000201db4 <sbi_set_timer>:

struct sbiret sbi_set_timer(uint64_t stime_value) {
ffffffe000201db4:	fc010113          	addi	sp,sp,-64
ffffffe000201db8:	02113c23          	sd	ra,56(sp)
ffffffe000201dbc:	02813823          	sd	s0,48(sp)
ffffffe000201dc0:	03213423          	sd	s2,40(sp)
ffffffe000201dc4:	03313023          	sd	s3,32(sp)
ffffffe000201dc8:	04010413          	addi	s0,sp,64
ffffffe000201dcc:	fca43423          	sd	a0,-56(s0)
    return sbi_ecall(
ffffffe000201dd0:	00000893          	li	a7,0
ffffffe000201dd4:	00000813          	li	a6,0
ffffffe000201dd8:	00000793          	li	a5,0
ffffffe000201ddc:	00000713          	li	a4,0
ffffffe000201de0:	00000693          	li	a3,0
ffffffe000201de4:	fc843603          	ld	a2,-56(s0)
ffffffe000201de8:	00000593          	li	a1,0
ffffffe000201dec:	54495537          	lui	a0,0x54495
ffffffe000201df0:	d4550513          	addi	a0,a0,-699 # 54494d45 <PHY_SIZE+0x4c494d45>
ffffffe000201df4:	df9ff0ef          	jal	ffffffe000201bec <sbi_ecall>
ffffffe000201df8:	00050713          	mv	a4,a0
ffffffe000201dfc:	00058793          	mv	a5,a1
ffffffe000201e00:	fce43823          	sd	a4,-48(s0)
ffffffe000201e04:	fcf43c23          	sd	a5,-40(s0)
ffffffe000201e08:	fd043703          	ld	a4,-48(s0)
ffffffe000201e0c:	fd843783          	ld	a5,-40(s0)
ffffffe000201e10:	00070913          	mv	s2,a4
ffffffe000201e14:	00078993          	mv	s3,a5
ffffffe000201e18:	00090713          	mv	a4,s2
ffffffe000201e1c:	00098793          	mv	a5,s3
        0x54494D45,
        0,
        stime_value,
        0, 0, 0, 0, 0
        );
}
ffffffe000201e20:	00070513          	mv	a0,a4
ffffffe000201e24:	00078593          	mv	a1,a5
ffffffe000201e28:	03813083          	ld	ra,56(sp)
ffffffe000201e2c:	03013403          	ld	s0,48(sp)
ffffffe000201e30:	02813903          	ld	s2,40(sp)
ffffffe000201e34:	02013983          	ld	s3,32(sp)
ffffffe000201e38:	04010113          	addi	sp,sp,64
ffffffe000201e3c:	00008067          	ret

ffffffe000201e40 <sys_write>:
#include "syscall.h"
#include "printk.h"
#include "proc.h"

int64_t sys_write(unsigned int fd, const char *buf, size_t count)
{
ffffffe000201e40:	fc010113          	addi	sp,sp,-64
ffffffe000201e44:	02113c23          	sd	ra,56(sp)
ffffffe000201e48:	02813823          	sd	s0,48(sp)
ffffffe000201e4c:	04010413          	addi	s0,sp,64
ffffffe000201e50:	00050793          	mv	a5,a0
ffffffe000201e54:	fcb43823          	sd	a1,-48(s0)
ffffffe000201e58:	fcc43423          	sd	a2,-56(s0)
ffffffe000201e5c:	fcf42e23          	sw	a5,-36(s0)
    if (fd != 1 || (buf == NULL && count != 0)) {
ffffffe000201e60:	fdc42783          	lw	a5,-36(s0)
ffffffe000201e64:	0007871b          	sext.w	a4,a5
ffffffe000201e68:	00100793          	li	a5,1
ffffffe000201e6c:	00f71a63          	bne	a4,a5,ffffffe000201e80 <sys_write+0x40>
ffffffe000201e70:	fd043783          	ld	a5,-48(s0)
ffffffe000201e74:	00079a63          	bnez	a5,ffffffe000201e88 <sys_write+0x48>
ffffffe000201e78:	fc843783          	ld	a5,-56(s0)
ffffffe000201e7c:	00078663          	beqz	a5,ffffffe000201e88 <sys_write+0x48>
        return -1;
ffffffe000201e80:	fff00793          	li	a5,-1
ffffffe000201e84:	04c0006f          	j	ffffffe000201ed0 <sys_write+0x90>
    }

    for (size_t i = 0; i < count; i++) {
ffffffe000201e88:	fe043423          	sd	zero,-24(s0)
ffffffe000201e8c:	0340006f          	j	ffffffe000201ec0 <sys_write+0x80>
        printk("%c", buf[i]);
ffffffe000201e90:	fd043703          	ld	a4,-48(s0)
ffffffe000201e94:	fe843783          	ld	a5,-24(s0)
ffffffe000201e98:	00f707b3          	add	a5,a4,a5
ffffffe000201e9c:	0007c783          	lbu	a5,0(a5)
ffffffe000201ea0:	0007879b          	sext.w	a5,a5
ffffffe000201ea4:	00078593          	mv	a1,a5
ffffffe000201ea8:	00002517          	auipc	a0,0x2
ffffffe000201eac:	40850513          	addi	a0,a0,1032 # ffffffe0002042b0 <_srodata+0x2b0>
ffffffe000201eb0:	155010ef          	jal	ffffffe000203804 <printk>
    for (size_t i = 0; i < count; i++) {
ffffffe000201eb4:	fe843783          	ld	a5,-24(s0)
ffffffe000201eb8:	00178793          	addi	a5,a5,1
ffffffe000201ebc:	fef43423          	sd	a5,-24(s0)
ffffffe000201ec0:	fe843703          	ld	a4,-24(s0)
ffffffe000201ec4:	fc843783          	ld	a5,-56(s0)
ffffffe000201ec8:	fcf764e3          	bltu	a4,a5,ffffffe000201e90 <sys_write+0x50>
    }

    return (int64_t)count;
ffffffe000201ecc:	fc843783          	ld	a5,-56(s0)
}
ffffffe000201ed0:	00078513          	mv	a0,a5
ffffffe000201ed4:	03813083          	ld	ra,56(sp)
ffffffe000201ed8:	03013403          	ld	s0,48(sp)
ffffffe000201edc:	04010113          	addi	sp,sp,64
ffffffe000201ee0:	00008067          	ret

ffffffe000201ee4 <sys_getpid>:

int64_t sys_getpid(void)
{
ffffffe000201ee4:	ff010113          	addi	sp,sp,-16
ffffffe000201ee8:	00813423          	sd	s0,8(sp)
ffffffe000201eec:	01010413          	addi	s0,sp,16
    return (int64_t)current->pid;
ffffffe000201ef0:	00007797          	auipc	a5,0x7
ffffffe000201ef4:	12078793          	addi	a5,a5,288 # ffffffe000209010 <current>
ffffffe000201ef8:	0007b783          	ld	a5,0(a5)
ffffffe000201efc:	0187b783          	ld	a5,24(a5)
}
ffffffe000201f00:	00078513          	mv	a0,a5
ffffffe000201f04:	00813403          	ld	s0,8(sp)
ffffffe000201f08:	01010113          	addi	sp,sp,16
ffffffe000201f0c:	00008067          	ret

ffffffe000201f10 <page_fault_error>:

void clock_set_next_event(void);

static void page_fault_error(uint64_t cause, uint64_t sepc, uint64_t stval,
                             const char *reason)
{
ffffffe000201f10:	fd010113          	addi	sp,sp,-48
ffffffe000201f14:	02113423          	sd	ra,40(sp)
ffffffe000201f18:	02813023          	sd	s0,32(sp)
ffffffe000201f1c:	03010413          	addi	s0,sp,48
ffffffe000201f20:	fea43423          	sd	a0,-24(s0)
ffffffe000201f24:	feb43023          	sd	a1,-32(s0)
ffffffe000201f28:	fcc43c23          	sd	a2,-40(s0)
ffffffe000201f2c:	fcd43823          	sd	a3,-48(s0)
    printk("page fault error: %s, cause=%lu, sepc=%lx, stval=%lx\n",
ffffffe000201f30:	fd843703          	ld	a4,-40(s0)
ffffffe000201f34:	fe043683          	ld	a3,-32(s0)
ffffffe000201f38:	fe843603          	ld	a2,-24(s0)
ffffffe000201f3c:	fd043583          	ld	a1,-48(s0)
ffffffe000201f40:	00002517          	auipc	a0,0x2
ffffffe000201f44:	37850513          	addi	a0,a0,888 # ffffffe0002042b8 <_srodata+0x2b8>
ffffffe000201f48:	0bd010ef          	jal	ffffffe000203804 <printk>
           reason, cause, sepc, stval);

    while (1) {
ffffffe000201f4c:	00000013          	nop
ffffffe000201f50:	ffdff06f          	j	ffffffe000201f4c <page_fault_error+0x3c>

ffffffe000201f54 <do_page_fault>:
    }
}

void do_page_fault(struct pt_regs *regs)
{
ffffffe000201f54:	f6010113          	addi	sp,sp,-160
ffffffe000201f58:	08113c23          	sd	ra,152(sp)
ffffffe000201f5c:	08813823          	sd	s0,144(sp)
ffffffe000201f60:	0a010413          	addi	s0,sp,160
ffffffe000201f64:	f6a43423          	sd	a0,-152(s0)
    uint64_t scause;
    uint64_t stval;

    asm volatile("csrr %0, scause" : "=r"(scause));
ffffffe000201f68:	142027f3          	csrr	a5,scause
ffffffe000201f6c:	fef43023          	sd	a5,-32(s0)
    asm volatile("csrr %0, stval" : "=r"(stval));
ffffffe000201f70:	143027f3          	csrr	a5,stval
ffffffe000201f74:	fcf43c23          	sd	a5,-40(s0)

    uint64_t cause = scause & 0x7fffffffffffffffUL;
ffffffe000201f78:	fe043703          	ld	a4,-32(s0)
ffffffe000201f7c:	fff00793          	li	a5,-1
ffffffe000201f80:	0017d793          	srli	a5,a5,0x1
ffffffe000201f84:	00f777b3          	and	a5,a4,a5
ffffffe000201f88:	fcf43823          	sd	a5,-48(s0)
    uint64_t bad_address = stval;
ffffffe000201f8c:	fd843783          	ld	a5,-40(s0)
ffffffe000201f90:	fcf43423          	sd	a5,-56(s0)
    printk("[PF] pid=%lu cause=%lu pc=%lx addr=%lx\n",
       current->pid, cause, regs->sepc, bad_address);
ffffffe000201f94:	00007797          	auipc	a5,0x7
ffffffe000201f98:	07c78793          	addi	a5,a5,124 # ffffffe000209010 <current>
ffffffe000201f9c:	0007b783          	ld	a5,0(a5)
    printk("[PF] pid=%lu cause=%lu pc=%lx addr=%lx\n",
ffffffe000201fa0:	0187b583          	ld	a1,24(a5)
ffffffe000201fa4:	f6843783          	ld	a5,-152(s0)
ffffffe000201fa8:	1007b783          	ld	a5,256(a5)
ffffffe000201fac:	fc843703          	ld	a4,-56(s0)
ffffffe000201fb0:	00078693          	mv	a3,a5
ffffffe000201fb4:	fd043603          	ld	a2,-48(s0)
ffffffe000201fb8:	00002517          	auipc	a0,0x2
ffffffe000201fbc:	33850513          	addi	a0,a0,824 # ffffffe0002042f0 <_srodata+0x2f0>
ffffffe000201fc0:	045010ef          	jal	ffffffe000203804 <printk>

    struct vm_area_struct *vma =
        find_vma(&current->mm, bad_address);
ffffffe000201fc4:	00007797          	auipc	a5,0x7
ffffffe000201fc8:	04c78793          	addi	a5,a5,76 # ffffffe000209010 <current>
ffffffe000201fcc:	0007b783          	ld	a5,0(a5)
ffffffe000201fd0:	0b078793          	addi	a5,a5,176
ffffffe000201fd4:	fc843583          	ld	a1,-56(s0)
ffffffe000201fd8:	00078513          	mv	a0,a5
ffffffe000201fdc:	cb8ff0ef          	jal	ffffffe000201494 <find_vma>
ffffffe000201fe0:	fca43023          	sd	a0,-64(s0)

    if (vma == NULL) {
ffffffe000201fe4:	fc043783          	ld	a5,-64(s0)
ffffffe000201fe8:	02079263          	bnez	a5,ffffffe00020200c <do_page_fault+0xb8>
        page_fault_error(cause, regs->sepc, bad_address,
ffffffe000201fec:	f6843783          	ld	a5,-152(s0)
ffffffe000201ff0:	1007b783          	ld	a5,256(a5)
ffffffe000201ff4:	00002697          	auipc	a3,0x2
ffffffe000201ff8:	32468693          	addi	a3,a3,804 # ffffffe000204318 <_srodata+0x318>
ffffffe000201ffc:	fc843603          	ld	a2,-56(s0)
ffffffe000202000:	00078593          	mv	a1,a5
ffffffe000202004:	fd043503          	ld	a0,-48(s0)
ffffffe000202008:	f09ff0ef          	jal	ffffffe000201f10 <page_fault_error>
                         "address is outside all VMAs");
    }

    // Check that the VMA permits the access that caused the fault.
    if ((cause == 12 && !(vma->vm_flags & VM_EXEC)) ||
ffffffe00020200c:	fd043703          	ld	a4,-48(s0)
ffffffe000202010:	00c00793          	li	a5,12
ffffffe000202014:	00f71a63          	bne	a4,a5,ffffffe000202028 <do_page_fault+0xd4>
ffffffe000202018:	fc043783          	ld	a5,-64(s0)
ffffffe00020201c:	0287b783          	ld	a5,40(a5)
ffffffe000202020:	0087f793          	andi	a5,a5,8
ffffffe000202024:	02078e63          	beqz	a5,ffffffe000202060 <do_page_fault+0x10c>
ffffffe000202028:	fd043703          	ld	a4,-48(s0)
ffffffe00020202c:	00d00793          	li	a5,13
ffffffe000202030:	00f71a63          	bne	a4,a5,ffffffe000202044 <do_page_fault+0xf0>
        (cause == 13 && !(vma->vm_flags & VM_READ)) ||
ffffffe000202034:	fc043783          	ld	a5,-64(s0)
ffffffe000202038:	0287b783          	ld	a5,40(a5)
ffffffe00020203c:	0027f793          	andi	a5,a5,2
ffffffe000202040:	02078063          	beqz	a5,ffffffe000202060 <do_page_fault+0x10c>
ffffffe000202044:	fd043703          	ld	a4,-48(s0)
ffffffe000202048:	00f00793          	li	a5,15
ffffffe00020204c:	02f71a63          	bne	a4,a5,ffffffe000202080 <do_page_fault+0x12c>
        (cause == 15 && !(vma->vm_flags & VM_WRITE))) {
ffffffe000202050:	fc043783          	ld	a5,-64(s0)
ffffffe000202054:	0287b783          	ld	a5,40(a5)
ffffffe000202058:	0047f793          	andi	a5,a5,4
ffffffe00020205c:	02079263          	bnez	a5,ffffffe000202080 <do_page_fault+0x12c>
        page_fault_error(cause, regs->sepc, bad_address,
ffffffe000202060:	f6843783          	ld	a5,-152(s0)
ffffffe000202064:	1007b783          	ld	a5,256(a5)
ffffffe000202068:	00002697          	auipc	a3,0x2
ffffffe00020206c:	2d068693          	addi	a3,a3,720 # ffffffe000204338 <_srodata+0x338>
ffffffe000202070:	fc843603          	ld	a2,-56(s0)
ffffffe000202074:	00078593          	mv	a1,a5
ffffffe000202078:	fd043503          	ld	a0,-48(s0)
ffffffe00020207c:	e95ff0ef          	jal	ffffffe000201f10 <page_fault_error>
                         "access not permitted by VMA");
    }

    // Allocate and zero the faulting page.
    uint64_t page_va = PGROUNDDOWN(bad_address);
ffffffe000202080:	fc843703          	ld	a4,-56(s0)
ffffffe000202084:	fffff7b7          	lui	a5,0xfffff
ffffffe000202088:	00f777b3          	and	a5,a4,a5
ffffffe00020208c:	faf43c23          	sd	a5,-72(s0)
    void *page = alloc_page();
ffffffe000202090:	901fe0ef          	jal	ffffffe000200990 <alloc_page>
ffffffe000202094:	faa43823          	sd	a0,-80(s0)

    if (page == NULL) {
ffffffe000202098:	fb043783          	ld	a5,-80(s0)
ffffffe00020209c:	02079263          	bnez	a5,ffffffe0002020c0 <do_page_fault+0x16c>
        page_fault_error(cause, regs->sepc, bad_address,
ffffffe0002020a0:	f6843783          	ld	a5,-152(s0)
ffffffe0002020a4:	1007b783          	ld	a5,256(a5) # fffffffffffff100 <VM_END+0xfffff100>
ffffffe0002020a8:	00002697          	auipc	a3,0x2
ffffffe0002020ac:	2b068693          	addi	a3,a3,688 # ffffffe000204358 <_srodata+0x358>
ffffffe0002020b0:	fc843603          	ld	a2,-56(s0)
ffffffe0002020b4:	00078593          	mv	a1,a5
ffffffe0002020b8:	fd043503          	ld	a0,-48(s0)
ffffffe0002020bc:	e55ff0ef          	jal	ffffffe000201f10 <page_fault_error>
                         "could not allocate page");
    }

    memset(page, 0, PGSIZE);
ffffffe0002020c0:	00001637          	lui	a2,0x1
ffffffe0002020c4:	00000593          	li	a1,0
ffffffe0002020c8:	fb043503          	ld	a0,-80(s0)
ffffffe0002020cc:	059010ef          	jal	ffffffe000203924 <memset>

    // For ELF-backed VMAs, copy the part of the segment that overlaps
    // this page's file-backed range. The rest stays zero-filled.
    if (!(vma->vm_flags & VM_ANON)) {
ffffffe0002020d0:	fc043783          	ld	a5,-64(s0)
ffffffe0002020d4:	0287b783          	ld	a5,40(a5)
ffffffe0002020d8:	0017f793          	andi	a5,a5,1
ffffffe0002020dc:	0c079863          	bnez	a5,ffffffe0002021ac <do_page_fault+0x258>
        uint64_t page_end = page_va + PGSIZE;
ffffffe0002020e0:	fb843703          	ld	a4,-72(s0)
ffffffe0002020e4:	000017b7          	lui	a5,0x1
ffffffe0002020e8:	00f707b3          	add	a5,a4,a5
ffffffe0002020ec:	faf43423          	sd	a5,-88(s0)
        uint64_t file_end = vma->vm_start + vma->vm_filesz;
ffffffe0002020f0:	fc043783          	ld	a5,-64(s0)
ffffffe0002020f4:	0087b703          	ld	a4,8(a5) # 1008 <PGSIZE+0x8>
ffffffe0002020f8:	fc043783          	ld	a5,-64(s0)
ffffffe0002020fc:	0387b783          	ld	a5,56(a5)
ffffffe000202100:	00f707b3          	add	a5,a4,a5
ffffffe000202104:	faf43023          	sd	a5,-96(s0)

        uint64_t copy_start =
            (page_va > vma->vm_start) ? page_va : vma->vm_start;
ffffffe000202108:	fc043783          	ld	a5,-64(s0)
ffffffe00020210c:	0087b703          	ld	a4,8(a5)
        uint64_t copy_start =
ffffffe000202110:	fb843783          	ld	a5,-72(s0)
ffffffe000202114:	00e7f463          	bgeu	a5,a4,ffffffe00020211c <do_page_fault+0x1c8>
ffffffe000202118:	00070793          	mv	a5,a4
ffffffe00020211c:	f8f43c23          	sd	a5,-104(s0)
        uint64_t copy_end =
ffffffe000202120:	fa843703          	ld	a4,-88(s0)
ffffffe000202124:	fa043783          	ld	a5,-96(s0)
ffffffe000202128:	00f77463          	bgeu	a4,a5,ffffffe000202130 <do_page_fault+0x1dc>
ffffffe00020212c:	00070793          	mv	a5,a4
ffffffe000202130:	f8f43823          	sd	a5,-112(s0)
            (page_end < file_end) ? page_end : file_end;

        if (copy_start < copy_end) {
ffffffe000202134:	f9843703          	ld	a4,-104(s0)
ffffffe000202138:	f9043783          	ld	a5,-112(s0)
ffffffe00020213c:	06f77863          	bgeu	a4,a5,ffffffe0002021ac <do_page_fault+0x258>
            uint64_t source_offset =
                vma->vm_pgoff + (copy_start - vma->vm_start);
ffffffe000202140:	fc043783          	ld	a5,-64(s0)
ffffffe000202144:	0307b703          	ld	a4,48(a5)
ffffffe000202148:	fc043783          	ld	a5,-64(s0)
ffffffe00020214c:	0087b783          	ld	a5,8(a5)
ffffffe000202150:	f9843683          	ld	a3,-104(s0)
ffffffe000202154:	40f687b3          	sub	a5,a3,a5
            uint64_t source_offset =
ffffffe000202158:	00f707b3          	add	a5,a4,a5
ffffffe00020215c:	f8f43423          	sd	a5,-120(s0)
            uint64_t dest_offset = copy_start - page_va;
ffffffe000202160:	f9843703          	ld	a4,-104(s0)
ffffffe000202164:	fb843783          	ld	a5,-72(s0)
ffffffe000202168:	40f707b3          	sub	a5,a4,a5
ffffffe00020216c:	f8f43023          	sd	a5,-128(s0)
            uint64_t copy_len = copy_end - copy_start;
ffffffe000202170:	f9043703          	ld	a4,-112(s0)
ffffffe000202174:	f9843783          	ld	a5,-104(s0)
ffffffe000202178:	40f707b3          	sub	a5,a4,a5
ffffffe00020217c:	f6f43c23          	sd	a5,-136(s0)

            memcpy((char *)page + dest_offset,
ffffffe000202180:	fb043703          	ld	a4,-80(s0)
ffffffe000202184:	f8043783          	ld	a5,-128(s0)
ffffffe000202188:	00f706b3          	add	a3,a4,a5
ffffffe00020218c:	f8843703          	ld	a4,-120(s0)
ffffffe000202190:	00004797          	auipc	a5,0x4
ffffffe000202194:	e7078793          	addi	a5,a5,-400 # ffffffe000206000 <_sramdisk>
ffffffe000202198:	00f707b3          	add	a5,a4,a5
ffffffe00020219c:	f7843603          	ld	a2,-136(s0)
ffffffe0002021a0:	00078593          	mv	a1,a5
ffffffe0002021a4:	00068513          	mv	a0,a3
ffffffe0002021a8:	7ec010ef          	jal	ffffffe000203994 <memcpy>
                   copy_len);
        }
    }

    // Convert VMA permissions to PTE permissions.
    uint64_t perm = PTE_V | PTE_U;
ffffffe0002021ac:	01100793          	li	a5,17
ffffffe0002021b0:	fef43423          	sd	a5,-24(s0)

    if (vma->vm_flags & VM_READ)  perm |= PTE_R;
ffffffe0002021b4:	fc043783          	ld	a5,-64(s0)
ffffffe0002021b8:	0287b783          	ld	a5,40(a5)
ffffffe0002021bc:	0027f793          	andi	a5,a5,2
ffffffe0002021c0:	00078863          	beqz	a5,ffffffe0002021d0 <do_page_fault+0x27c>
ffffffe0002021c4:	fe843783          	ld	a5,-24(s0)
ffffffe0002021c8:	0027e793          	ori	a5,a5,2
ffffffe0002021cc:	fef43423          	sd	a5,-24(s0)
    if (vma->vm_flags & VM_WRITE) perm |= PTE_W;
ffffffe0002021d0:	fc043783          	ld	a5,-64(s0)
ffffffe0002021d4:	0287b783          	ld	a5,40(a5)
ffffffe0002021d8:	0047f793          	andi	a5,a5,4
ffffffe0002021dc:	00078863          	beqz	a5,ffffffe0002021ec <do_page_fault+0x298>
ffffffe0002021e0:	fe843783          	ld	a5,-24(s0)
ffffffe0002021e4:	0047e793          	ori	a5,a5,4
ffffffe0002021e8:	fef43423          	sd	a5,-24(s0)
    if (vma->vm_flags & VM_EXEC)  perm |= PTE_X;
ffffffe0002021ec:	fc043783          	ld	a5,-64(s0)
ffffffe0002021f0:	0287b783          	ld	a5,40(a5)
ffffffe0002021f4:	0087f793          	andi	a5,a5,8
ffffffe0002021f8:	00078863          	beqz	a5,ffffffe000202208 <do_page_fault+0x2b4>
ffffffe0002021fc:	fe843783          	ld	a5,-24(s0)
ffffffe000202200:	0087e793          	ori	a5,a5,8
ffffffe000202204:	fef43423          	sd	a5,-24(s0)

    // alloc_page() returns a kernel virtual address; create_mapping()
    // expects a physical address.
    uint64_t page_pa = (uint64_t)page - PA2VA_OFFSET;
ffffffe000202208:	fb043703          	ld	a4,-80(s0)
ffffffe00020220c:	04100793          	li	a5,65
ffffffe000202210:	01f79793          	slli	a5,a5,0x1f
ffffffe000202214:	00f707b3          	add	a5,a4,a5
ffffffe000202218:	f6f43823          	sd	a5,-144(s0)

    create_mapping(current->pgd, page_va, page_pa, PGSIZE, perm);
ffffffe00020221c:	00007797          	auipc	a5,0x7
ffffffe000202220:	df478793          	addi	a5,a5,-524 # ffffffe000209010 <current>
ffffffe000202224:	0007b783          	ld	a5,0(a5)
ffffffe000202228:	0a87b783          	ld	a5,168(a5)
ffffffe00020222c:	fe843703          	ld	a4,-24(s0)
ffffffe000202230:	000016b7          	lui	a3,0x1
ffffffe000202234:	f7043603          	ld	a2,-144(s0)
ffffffe000202238:	fb843583          	ld	a1,-72(s0)
ffffffe00020223c:	00078513          	mv	a0,a5
ffffffe000202240:	418000ef          	jal	ffffffe000202658 <create_mapping>
    printk("[PF] mapped va=%lx pa=%lx perm=%lx\n",
ffffffe000202244:	fe843683          	ld	a3,-24(s0)
ffffffe000202248:	f7043603          	ld	a2,-144(s0)
ffffffe00020224c:	fb843583          	ld	a1,-72(s0)
ffffffe000202250:	00002517          	auipc	a0,0x2
ffffffe000202254:	12050513          	addi	a0,a0,288 # ffffffe000204370 <_srodata+0x370>
ffffffe000202258:	5ac010ef          	jal	ffffffe000203804 <printk>
       page_va, page_pa, perm);
    // Leave regs->sepc unchanged so the faulting instruction is retried.
}
ffffffe00020225c:	00000013          	nop
ffffffe000202260:	09813083          	ld	ra,152(sp)
ffffffe000202264:	09013403          	ld	s0,144(sp)
ffffffe000202268:	0a010113          	addi	sp,sp,160
ffffffe00020226c:	00008067          	ret

ffffffe000202270 <trap_handler>:

void trap_handler(uint64_t scause, uint64_t sepc, struct pt_regs *regs) {
ffffffe000202270:	fb010113          	addi	sp,sp,-80
ffffffe000202274:	04113423          	sd	ra,72(sp)
ffffffe000202278:	04813023          	sd	s0,64(sp)
ffffffe00020227c:	05010413          	addi	s0,sp,80
ffffffe000202280:	fca43423          	sd	a0,-56(s0)
ffffffe000202284:	fcb43023          	sd	a1,-64(s0)
ffffffe000202288:	fac43c23          	sd	a2,-72(s0)
    uint64_t is_interrupt = scause >> 63;
ffffffe00020228c:	fc843783          	ld	a5,-56(s0)
ffffffe000202290:	03f7d793          	srli	a5,a5,0x3f
ffffffe000202294:	fef43423          	sd	a5,-24(s0)
    uint64_t cause = scause & 0x7fffffffffffffffUL;
ffffffe000202298:	fc843703          	ld	a4,-56(s0)
ffffffe00020229c:	fff00793          	li	a5,-1
ffffffe0002022a0:	0017d793          	srli	a5,a5,0x1
ffffffe0002022a4:	00f777b3          	and	a5,a4,a5
ffffffe0002022a8:	fef43023          	sd	a5,-32(s0)
   
    if (is_interrupt) {
ffffffe0002022ac:	fe843783          	ld	a5,-24(s0)
ffffffe0002022b0:	02078a63          	beqz	a5,ffffffe0002022e4 <trap_handler+0x74>
        if (cause == 5) {  // Supervisor timer interrupt
ffffffe0002022b4:	fe043703          	ld	a4,-32(s0)
ffffffe0002022b8:	00500793          	li	a5,5
ffffffe0002022bc:	00f71863          	bne	a4,a5,ffffffe0002022cc <trap_handler+0x5c>
            clock_set_next_event();
ffffffe0002022c0:	86cfe0ef          	jal	ffffffe00020032c <clock_set_next_event>
            do_timer();
ffffffe0002022c4:	a0dfe0ef          	jal	ffffffe000200cd0 <do_timer>
        } else {
            printk("Unexpected interrupt: scause = %lx, sepc = %lx\n",
                   scause, sepc);
        }
        return;
ffffffe0002022c8:	1740006f          	j	ffffffe00020243c <trap_handler+0x1cc>
            printk("Unexpected interrupt: scause = %lx, sepc = %lx\n",
ffffffe0002022cc:	fc043603          	ld	a2,-64(s0)
ffffffe0002022d0:	fc843583          	ld	a1,-56(s0)
ffffffe0002022d4:	00002517          	auipc	a0,0x2
ffffffe0002022d8:	0c450513          	addi	a0,a0,196 # ffffffe000204398 <_srodata+0x398>
ffffffe0002022dc:	528010ef          	jal	ffffffe000203804 <printk>
        return;
ffffffe0002022e0:	15c0006f          	j	ffffffe00020243c <trap_handler+0x1cc>
    }

    if (cause == 8) {      // Environment call from U-Mode
ffffffe0002022e4:	fe043703          	ld	a4,-32(s0)
ffffffe0002022e8:	00800793          	li	a5,8
ffffffe0002022ec:	0ef71863          	bne	a4,a5,ffffffe0002023dc <trap_handler+0x16c>
        regs->sepc = sepc;
ffffffe0002022f0:	fb843783          	ld	a5,-72(s0)
ffffffe0002022f4:	fc043703          	ld	a4,-64(s0)
ffffffe0002022f8:	10e7b023          	sd	a4,256(a5)

        switch (regs->x[17]) {  // a7: syscall number
ffffffe0002022fc:	fb843783          	ld	a5,-72(s0)
ffffffe000202300:	0887b783          	ld	a5,136(a5)
ffffffe000202304:	0dc00713          	li	a4,220
ffffffe000202308:	06e78e63          	beq	a5,a4,ffffffe000202384 <trap_handler+0x114>
ffffffe00020230c:	0dc00713          	li	a4,220
ffffffe000202310:	08f76663          	bltu	a4,a5,ffffffe00020239c <trap_handler+0x12c>
ffffffe000202314:	04000713          	li	a4,64
ffffffe000202318:	00e78863          	beq	a5,a4,ffffffe000202328 <trap_handler+0xb8>
ffffffe00020231c:	0ac00713          	li	a4,172
ffffffe000202320:	04e78663          	beq	a5,a4,ffffffe00020236c <trap_handler+0xfc>
ffffffe000202324:	0780006f          	j	ffffffe00020239c <trap_handler+0x12c>
        case 64:             // SYS_WRITE
            regs->x[10] = sys_write(
                (unsigned int)regs->x[10],       // a0: fd
ffffffe000202328:	fb843783          	ld	a5,-72(s0)
ffffffe00020232c:	0507b783          	ld	a5,80(a5)
            regs->x[10] = sys_write(
ffffffe000202330:	0007871b          	sext.w	a4,a5
                (const char *)regs->x[11],       // a1: buf
ffffffe000202334:	fb843783          	ld	a5,-72(s0)
ffffffe000202338:	0587b783          	ld	a5,88(a5)
            regs->x[10] = sys_write(
ffffffe00020233c:	00078693          	mv	a3,a5
                (size_t)regs->x[12]              // a2: count
ffffffe000202340:	fb843783          	ld	a5,-72(s0)
ffffffe000202344:	0607b783          	ld	a5,96(a5)
            regs->x[10] = sys_write(
ffffffe000202348:	00078613          	mv	a2,a5
ffffffe00020234c:	00068593          	mv	a1,a3
ffffffe000202350:	00070513          	mv	a0,a4
ffffffe000202354:	aedff0ef          	jal	ffffffe000201e40 <sys_write>
ffffffe000202358:	00050793          	mv	a5,a0
ffffffe00020235c:	00078713          	mv	a4,a5
ffffffe000202360:	fb843783          	ld	a5,-72(s0)
ffffffe000202364:	04e7b823          	sd	a4,80(a5)
            );
            break;
ffffffe000202368:	05c0006f          	j	ffffffe0002023c4 <trap_handler+0x154>

        case 172:            // SYS_GETPID
            regs->x[10] = sys_getpid();          // return value in a0
ffffffe00020236c:	b79ff0ef          	jal	ffffffe000201ee4 <sys_getpid>
ffffffe000202370:	00050793          	mv	a5,a0
ffffffe000202374:	00078713          	mv	a4,a5
ffffffe000202378:	fb843783          	ld	a5,-72(s0)
ffffffe00020237c:	04e7b823          	sd	a4,80(a5)
            break;
ffffffe000202380:	0440006f          	j	ffffffe0002023c4 <trap_handler+0x154>

	case SYS_CLONE:
	   regs->x[10] = do_fork(regs);
ffffffe000202384:	fb843503          	ld	a0,-72(s0)
ffffffe000202388:	e3cff0ef          	jal	ffffffe0002019c4 <do_fork>
ffffffe00020238c:	00050713          	mv	a4,a0
ffffffe000202390:	fb843783          	ld	a5,-72(s0)
ffffffe000202394:	04e7b823          	sd	a4,80(a5)
	   break;
ffffffe000202398:	02c0006f          	j	ffffffe0002023c4 <trap_handler+0x154>

        default:
            printk("Unknown syscall: %lu\n", regs->x[17]);
ffffffe00020239c:	fb843783          	ld	a5,-72(s0)
ffffffe0002023a0:	0887b783          	ld	a5,136(a5)
ffffffe0002023a4:	00078593          	mv	a1,a5
ffffffe0002023a8:	00002517          	auipc	a0,0x2
ffffffe0002023ac:	02050513          	addi	a0,a0,32 # ffffffe0002043c8 <_srodata+0x3c8>
ffffffe0002023b0:	454010ef          	jal	ffffffe000203804 <printk>
            regs->x[10] = (uint64_t)-1;
ffffffe0002023b4:	fb843783          	ld	a5,-72(s0)
ffffffe0002023b8:	fff00713          	li	a4,-1
ffffffe0002023bc:	04e7b823          	sd	a4,80(a5)
            break;
ffffffe0002023c0:	00000013          	nop
        }

        regs->sepc += 4;     // skip the ecall instruction
ffffffe0002023c4:	fb843783          	ld	a5,-72(s0)
ffffffe0002023c8:	1007b783          	ld	a5,256(a5)
ffffffe0002023cc:	00478713          	addi	a4,a5,4
ffffffe0002023d0:	fb843783          	ld	a5,-72(s0)
ffffffe0002023d4:	10e7b023          	sd	a4,256(a5)
        return;
ffffffe0002023d8:	0640006f          	j	ffffffe00020243c <trap_handler+0x1cc>
    }
    if (cause == 12 || cause == 13 || cause == 15) {
ffffffe0002023dc:	fe043703          	ld	a4,-32(s0)
ffffffe0002023e0:	00c00793          	li	a5,12
ffffffe0002023e4:	00f70e63          	beq	a4,a5,ffffffe000202400 <trap_handler+0x190>
ffffffe0002023e8:	fe043703          	ld	a4,-32(s0)
ffffffe0002023ec:	00d00793          	li	a5,13
ffffffe0002023f0:	00f70863          	beq	a4,a5,ffffffe000202400 <trap_handler+0x190>
ffffffe0002023f4:	fe043703          	ld	a4,-32(s0)
ffffffe0002023f8:	00f00793          	li	a5,15
ffffffe0002023fc:	00f71e63          	bne	a4,a5,ffffffe000202418 <trap_handler+0x1a8>
	regs->sepc = sepc;
ffffffe000202400:	fb843783          	ld	a5,-72(s0)
ffffffe000202404:	fc043703          	ld	a4,-64(s0)
ffffffe000202408:	10e7b023          	sd	a4,256(a5)
	do_page_fault(regs);
ffffffe00020240c:	fb843503          	ld	a0,-72(s0)
ffffffe000202410:	b45ff0ef          	jal	ffffffe000201f54 <do_page_fault>
	return;
ffffffe000202414:	0280006f          	j	ffffffe00020243c <trap_handler+0x1cc>
    }
    uint64_t stval;
    asm volatile("csrr %0, stval" : "=r"(stval));
ffffffe000202418:	143027f3          	csrr	a5,stval
ffffffe00020241c:	fcf43c23          	sd	a5,-40(s0)
    printk("Unexpected trap: scause = %lx, sepc = %lx\n", scause, sepc);
ffffffe000202420:	fc043603          	ld	a2,-64(s0)
ffffffe000202424:	fc843583          	ld	a1,-56(s0)
ffffffe000202428:	00002517          	auipc	a0,0x2
ffffffe00020242c:	fb850513          	addi	a0,a0,-72 # ffffffe0002043e0 <_srodata+0x3e0>
ffffffe000202430:	3d4010ef          	jal	ffffffe000203804 <printk>
    while (1) { }
ffffffe000202434:	00000013          	nop
ffffffe000202438:	ffdff06f          	j	ffffffe000202434 <trap_handler+0x1c4>
}
ffffffe00020243c:	04813083          	ld	ra,72(sp)
ffffffe000202440:	04013403          	ld	s0,64(sp)
ffffffe000202444:	05010113          	addi	sp,sp,80
ffffffe000202448:	00008067          	ret

ffffffe00020244c <setup_vm>:
extern char _stext[], _etext[], _srodata[], _erodata[];

#define EARLY_PERM (PTE_V | PTE_R | PTE_W | PTE_X)
#define EARLY_PAGE (1UL << 30) // 1GiB

void setup_vm() {
ffffffe00020244c:	fc010113          	addi	sp,sp,-64
ffffffe000202450:	02113c23          	sd	ra,56(sp)
ffffffe000202454:	02813823          	sd	s0,48(sp)
ffffffe000202458:	04010413          	addi	s0,sp,64
     *     so we only use the root page table, with each root entry corresponding to a 1 GiB region.
     * 3. Set the Page Table Entry permission bits V | R | W | X to 1.
    **/

    //Clear all root page-table entries
    memset(early_pgtbl, 0, sizeof(early_pgtbl));
ffffffe00020245c:	00001637          	lui	a2,0x1
ffffffe000202460:	00000593          	li	a1,0
ffffffe000202464:	00008517          	auipc	a0,0x8
ffffffe000202468:	b9c50513          	addi	a0,a0,-1124 # ffffffe00020a000 <early_pgtbl>
ffffffe00020246c:	4b8010ef          	jal	ffffffe000203924 <memset>

    //Map the 1 Gib region starting at  0x80000000 with identity mapping.
    uint64_t pa = PHY_START;
ffffffe000202470:	00100793          	li	a5,1
ffffffe000202474:	01f79793          	slli	a5,a5,0x1f
ffffffe000202478:	fef43423          	sd	a5,-24(s0)
    uint64_t identity_va = PHY_START;
ffffffe00020247c:	00100793          	li	a5,1
ffffffe000202480:	01f79793          	slli	a5,a5,0x1f
ffffffe000202484:	fef43023          	sd	a5,-32(s0)
    uint64_t identity_index = (identity_va >> 30) & 0x1ff;
ffffffe000202488:	fe043783          	ld	a5,-32(s0)
ffffffe00020248c:	01e7d793          	srli	a5,a5,0x1e
ffffffe000202490:	1ff7f793          	andi	a5,a5,511
ffffffe000202494:	fcf43c23          	sd	a5,-40(s0)

    //Map it to the kernel's high virtual address region
    uint64_t direct_va = VM_START;
ffffffe000202498:	fff00793          	li	a5,-1
ffffffe00020249c:	02579793          	slli	a5,a5,0x25
ffffffe0002024a0:	fcf43823          	sd	a5,-48(s0)
    uint64_t direct_index = (direct_va >> 30) & 0x1ff;
ffffffe0002024a4:	fd043783          	ld	a5,-48(s0)
ffffffe0002024a8:	01e7d793          	srli	a5,a5,0x1e
ffffffe0002024ac:	1ff7f793          	andi	a5,a5,511
ffffffe0002024b0:	fcf43423          	sd	a5,-56(s0)

   //For 1 Gib leaf entry, physical base address goes in PPN[2]
    uint64_t pte = ((pa >> 12) << 10) | EARLY_PERM;
ffffffe0002024b4:	fe843783          	ld	a5,-24(s0)
ffffffe0002024b8:	00c7d793          	srli	a5,a5,0xc
ffffffe0002024bc:	00a79793          	slli	a5,a5,0xa
ffffffe0002024c0:	00f7e793          	ori	a5,a5,15
ffffffe0002024c4:	fcf43023          	sd	a5,-64(s0)

   // early_pgtbl[identity_index] = pte;
    early_pgtbl[direct_index] = pte;
ffffffe0002024c8:	00008717          	auipc	a4,0x8
ffffffe0002024cc:	b3870713          	addi	a4,a4,-1224 # ffffffe00020a000 <early_pgtbl>
ffffffe0002024d0:	fc843783          	ld	a5,-56(s0)
ffffffe0002024d4:	00379793          	slli	a5,a5,0x3
ffffffe0002024d8:	00f707b3          	add	a5,a4,a5
ffffffe0002024dc:	fc043703          	ld	a4,-64(s0)
ffffffe0002024e0:	00e7b023          	sd	a4,0(a5)
}
ffffffe0002024e4:	00000013          	nop
ffffffe0002024e8:	03813083          	ld	ra,56(sp)
ffffffe0002024ec:	03013403          	ld	s0,48(sp)
ffffffe0002024f0:	04010113          	addi	sp,sp,64
ffffffe0002024f4:	00008067          	ret

ffffffe0002024f8 <setup_vm_final>:

void setup_vm_final() {
ffffffe0002024f8:	fc010113          	addi	sp,sp,-64
ffffffe0002024fc:	02113c23          	sd	ra,56(sp)
ffffffe000202500:	02813823          	sd	s0,48(sp)
ffffffe000202504:	04010413          	addi	s0,sp,64
    memset(swapper_pg_dir, 0x0, PGSIZE);
ffffffe000202508:	00001637          	lui	a2,0x1
ffffffe00020250c:	00000593          	li	a1,0
ffffffe000202510:	00009517          	auipc	a0,0x9
ffffffe000202514:	af050513          	addi	a0,a0,-1296 # ffffffe00020b000 <swapper_pg_dir>
ffffffe000202518:	40c010ef          	jal	ffffffe000203924 <memset>

    // No OpenSBI mapping required

    // mapping kernel text X|-|R|V
    create_mapping(swapper_pg_dir,
ffffffe00020251c:	ffffe597          	auipc	a1,0xffffe
ffffffe000202520:	ae458593          	addi	a1,a1,-1308 # ffffffe000200000 <_skernel>
                   (uint64_t)_stext,
                   PHY_START + ((uint64_t)_stext - VM_START),
ffffffe000202524:	ffffe717          	auipc	a4,0xffffe
ffffffe000202528:	adc70713          	addi	a4,a4,-1316 # ffffffe000200000 <_skernel>
    create_mapping(swapper_pg_dir,
ffffffe00020252c:	04100793          	li	a5,65
ffffffe000202530:	01f79793          	slli	a5,a5,0x1f
ffffffe000202534:	00f70633          	add	a2,a4,a5
                   (uint64_t)_etext - (uint64_t)_stext,
ffffffe000202538:	00001717          	auipc	a4,0x1
ffffffe00020253c:	4d870713          	addi	a4,a4,1240 # ffffffe000203a10 <_etext>
ffffffe000202540:	ffffe797          	auipc	a5,0xffffe
ffffffe000202544:	ac078793          	addi	a5,a5,-1344 # ffffffe000200000 <_skernel>
    create_mapping(swapper_pg_dir,
ffffffe000202548:	40f707b3          	sub	a5,a4,a5
ffffffe00020254c:	00b00713          	li	a4,11
ffffffe000202550:	00078693          	mv	a3,a5
ffffffe000202554:	00009517          	auipc	a0,0x9
ffffffe000202558:	aac50513          	addi	a0,a0,-1364 # ffffffe00020b000 <swapper_pg_dir>
ffffffe00020255c:	0fc000ef          	jal	ffffffe000202658 <create_mapping>
                   PTE_V | PTE_R | PTE_X);

    // mapping kernel rodata -|-|R|V
    create_mapping(swapper_pg_dir,
ffffffe000202560:	00002597          	auipc	a1,0x2
ffffffe000202564:	aa058593          	addi	a1,a1,-1376 # ffffffe000204000 <_srodata>
                   (uint64_t)_srodata,
                   PHY_START + ((uint64_t)_srodata - VM_START),
ffffffe000202568:	00002717          	auipc	a4,0x2
ffffffe00020256c:	a9870713          	addi	a4,a4,-1384 # ffffffe000204000 <_srodata>
    create_mapping(swapper_pg_dir,
ffffffe000202570:	04100793          	li	a5,65
ffffffe000202574:	01f79793          	slli	a5,a5,0x1f
ffffffe000202578:	00f70633          	add	a2,a4,a5
                   (uint64_t)_erodata - (uint64_t)_srodata,
ffffffe00020257c:	00002717          	auipc	a4,0x2
ffffffe000202580:	f6c70713          	addi	a4,a4,-148 # ffffffe0002044e8 <_erodata>
ffffffe000202584:	00002797          	auipc	a5,0x2
ffffffe000202588:	a7c78793          	addi	a5,a5,-1412 # ffffffe000204000 <_srodata>
    create_mapping(swapper_pg_dir,
ffffffe00020258c:	40f707b3          	sub	a5,a4,a5
ffffffe000202590:	00300713          	li	a4,3
ffffffe000202594:	00078693          	mv	a3,a5
ffffffe000202598:	00009517          	auipc	a0,0x9
ffffffe00020259c:	a6850513          	addi	a0,a0,-1432 # ffffffe00020b000 <swapper_pg_dir>
ffffffe0002025a0:	0b8000ef          	jal	ffffffe000202658 <create_mapping>
                   PTE_V | PTE_R);
    
    // mapping other memory -|W|R|V
    uint64_t rw_start = PGROUNDUP((uint64_t)_erodata);
ffffffe0002025a4:	00002717          	auipc	a4,0x2
ffffffe0002025a8:	f4470713          	addi	a4,a4,-188 # ffffffe0002044e8 <_erodata>
ffffffe0002025ac:	000017b7          	lui	a5,0x1
ffffffe0002025b0:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe0002025b4:	00f70733          	add	a4,a4,a5
ffffffe0002025b8:	fffff7b7          	lui	a5,0xfffff
ffffffe0002025bc:	00f777b3          	and	a5,a4,a5
ffffffe0002025c0:	fef43423          	sd	a5,-24(s0)
    uint64_t rw_pa = rw_start - PA2VA_OFFSET;
ffffffe0002025c4:	fe843703          	ld	a4,-24(s0)
ffffffe0002025c8:	04100793          	li	a5,65
ffffffe0002025cc:	01f79793          	slli	a5,a5,0x1f
ffffffe0002025d0:	00f707b3          	add	a5,a4,a5
ffffffe0002025d4:	fef43023          	sd	a5,-32(s0)
    uint64_t rw_size = (PHY_END + PA2VA_OFFSET) - rw_start;
ffffffe0002025d8:	c0100793          	li	a5,-1023
ffffffe0002025dc:	01b79713          	slli	a4,a5,0x1b
ffffffe0002025e0:	fe843783          	ld	a5,-24(s0)
ffffffe0002025e4:	40f707b3          	sub	a5,a4,a5
ffffffe0002025e8:	fcf43c23          	sd	a5,-40(s0)

    create_mapping(swapper_pg_dir, rw_start, rw_pa, rw_size,
ffffffe0002025ec:	00700713          	li	a4,7
ffffffe0002025f0:	fd843683          	ld	a3,-40(s0)
ffffffe0002025f4:	fe043603          	ld	a2,-32(s0)
ffffffe0002025f8:	fe843583          	ld	a1,-24(s0)
ffffffe0002025fc:	00009517          	auipc	a0,0x9
ffffffe000202600:	a0450513          	addi	a0,a0,-1532 # ffffffe00020b000 <swapper_pg_dir>
ffffffe000202604:	054000ef          	jal	ffffffe000202658 <create_mapping>
               PTE_V | PTE_R | PTE_W);
    
    // set satp with swapper_pg_dir

    // YOUR CODE HERE
    uint64_t root_pa = (uint64_t)swapper_pg_dir - PA2VA_OFFSET;
ffffffe000202608:	00009717          	auipc	a4,0x9
ffffffe00020260c:	9f870713          	addi	a4,a4,-1544 # ffffffe00020b000 <swapper_pg_dir>
ffffffe000202610:	04100793          	li	a5,65
ffffffe000202614:	01f79793          	slli	a5,a5,0x1f
ffffffe000202618:	00f707b3          	add	a5,a4,a5
ffffffe00020261c:	fcf43823          	sd	a5,-48(s0)
    uint64_t satp_value = (8UL << 60) | (root_pa >> 12);
ffffffe000202620:	fd043783          	ld	a5,-48(s0)
ffffffe000202624:	00c7d713          	srli	a4,a5,0xc
ffffffe000202628:	fff00793          	li	a5,-1
ffffffe00020262c:	03f79793          	slli	a5,a5,0x3f
ffffffe000202630:	00f767b3          	or	a5,a4,a5
ffffffe000202634:	fcf43423          	sd	a5,-56(s0)
    asm volatile("csrw satp, %0" :: "r"(satp_value) : "memory");
ffffffe000202638:	fc843783          	ld	a5,-56(s0)
ffffffe00020263c:	18079073          	csrw	satp,a5

    // flush TLB
    asm volatile("sfence.vma zero, zero");
ffffffe000202640:	12000073          	sfence.vma
    return;
ffffffe000202644:	00000013          	nop
}
ffffffe000202648:	03813083          	ld	ra,56(sp)
ffffffe00020264c:	03013403          	ld	s0,48(sp)
ffffffe000202650:	04010113          	addi	sp,sp,64
ffffffe000202654:	00008067          	ret

ffffffe000202658 <create_mapping>:

void create_mapping(uint64_t *pgtbl, uint64_t va, uint64_t pa, uint64_t sz, uint64_t perm) {
ffffffe000202658:	f3010113          	addi	sp,sp,-208
ffffffe00020265c:	0c113423          	sd	ra,200(sp)
ffffffe000202660:	0c813023          	sd	s0,192(sp)
ffffffe000202664:	0d010413          	addi	s0,sp,208
ffffffe000202668:	f4a43c23          	sd	a0,-168(s0)
ffffffe00020266c:	f4b43823          	sd	a1,-176(s0)
ffffffe000202670:	f4c43423          	sd	a2,-184(s0)
ffffffe000202674:	f4d43023          	sd	a3,-192(s0)
ffffffe000202678:	f2e43c23          	sd	a4,-200(s0)
     *
     * You may use kalloc() to allocate a page for a page-table directory when creating
     * multi-level page tables.
     * You may use the V bit to check whether a page-table entry exists.
    **/
    if (sz == 0)
ffffffe00020267c:	f4043783          	ld	a5,-192(s0)
ffffffe000202680:	22078e63          	beqz	a5,ffffffe0002028bc <create_mapping+0x264>
        return;

    // The virtual and physical ranges must have the same offset within a page.
    uint64_t offset = va & (PGSIZE - 1);
ffffffe000202684:	f5043703          	ld	a4,-176(s0)
ffffffe000202688:	000017b7          	lui	a5,0x1
ffffffe00020268c:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe000202690:	00f777b3          	and	a5,a4,a5
ffffffe000202694:	fcf43023          	sd	a5,-64(s0)
    if ((pa & (PGSIZE - 1)) != offset)
ffffffe000202698:	f4843703          	ld	a4,-184(s0)
ffffffe00020269c:	000017b7          	lui	a5,0x1
ffffffe0002026a0:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe0002026a4:	00f777b3          	and	a5,a4,a5
ffffffe0002026a8:	fc043703          	ld	a4,-64(s0)
ffffffe0002026ac:	20f71c63          	bne	a4,a5,ffffffe0002028c4 <create_mapping+0x26c>
        return;

    // Map every 4 KiB page touched by the requested range.
    uint64_t va_page = va - offset;
ffffffe0002026b0:	f5043703          	ld	a4,-176(s0)
ffffffe0002026b4:	fc043783          	ld	a5,-64(s0)
ffffffe0002026b8:	40f707b3          	sub	a5,a4,a5
ffffffe0002026bc:	fef43423          	sd	a5,-24(s0)
    uint64_t pa_page = pa - offset;
ffffffe0002026c0:	f4843703          	ld	a4,-184(s0)
ffffffe0002026c4:	fc043783          	ld	a5,-64(s0)
ffffffe0002026c8:	40f707b3          	sub	a5,a4,a5
ffffffe0002026cc:	fef43023          	sd	a5,-32(s0)
    uint64_t pages = (offset + sz + PGSIZE - 1) / PGSIZE;
ffffffe0002026d0:	fc043703          	ld	a4,-64(s0)
ffffffe0002026d4:	f4043783          	ld	a5,-192(s0)
ffffffe0002026d8:	00f70733          	add	a4,a4,a5
ffffffe0002026dc:	000017b7          	lui	a5,0x1
ffffffe0002026e0:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe0002026e4:	00f707b3          	add	a5,a4,a5
ffffffe0002026e8:	00c7d793          	srli	a5,a5,0xc
ffffffe0002026ec:	faf43c23          	sd	a5,-72(s0)

    uint64_t *root = pgtbl;
ffffffe0002026f0:	f5843783          	ld	a5,-168(s0)
ffffffe0002026f4:	faf43823          	sd	a5,-80(s0)
    for (uint64_t n = 0; n < pages; n++) {
ffffffe0002026f8:	fc043c23          	sd	zero,-40(s0)
ffffffe0002026fc:	1b00006f          	j	ffffffe0002028ac <create_mapping+0x254>
        uint64_t *table = root;
ffffffe000202700:	fb043783          	ld	a5,-80(s0)
ffffffe000202704:	fcf43823          	sd	a5,-48(s0)
        uint64_t vpn2 = (va_page >> 30) & 0x1ff;
ffffffe000202708:	fe843783          	ld	a5,-24(s0)
ffffffe00020270c:	01e7d793          	srli	a5,a5,0x1e
ffffffe000202710:	1ff7f793          	andi	a5,a5,511
ffffffe000202714:	faf43423          	sd	a5,-88(s0)
        uint64_t vpn1 = (va_page >> 21) & 0x1ff;
ffffffe000202718:	fe843783          	ld	a5,-24(s0)
ffffffe00020271c:	0157d793          	srli	a5,a5,0x15
ffffffe000202720:	1ff7f793          	andi	a5,a5,511
ffffffe000202724:	faf43023          	sd	a5,-96(s0)
        uint64_t vpn0 = (va_page >> 12) & 0x1ff;
ffffffe000202728:	fe843783          	ld	a5,-24(s0)
ffffffe00020272c:	00c7d793          	srli	a5,a5,0xc
ffffffe000202730:	1ff7f793          	andi	a5,a5,511
ffffffe000202734:	f8f43c23          	sd	a5,-104(s0)

        // Walk the level-2 and level-1 entries, allocating tables as needed.
        uint64_t indices[2] = { vpn2, vpn1 };
ffffffe000202738:	fa843783          	ld	a5,-88(s0)
ffffffe00020273c:	f6f43423          	sd	a5,-152(s0)
ffffffe000202740:	fa043783          	ld	a5,-96(s0)
ffffffe000202744:	f6f43823          	sd	a5,-144(s0)

        for (int level = 0; level < 2; level++) {
ffffffe000202748:	fc042623          	sw	zero,-52(s0)
ffffffe00020274c:	0f80006f          	j	ffffffe000202844 <create_mapping+0x1ec>
            uint64_t *entry = &table[indices[level]];
ffffffe000202750:	fcc42783          	lw	a5,-52(s0)
ffffffe000202754:	00379793          	slli	a5,a5,0x3
ffffffe000202758:	ff078793          	addi	a5,a5,-16
ffffffe00020275c:	008787b3          	add	a5,a5,s0
ffffffe000202760:	f787b783          	ld	a5,-136(a5)
ffffffe000202764:	00379793          	slli	a5,a5,0x3
ffffffe000202768:	fd043703          	ld	a4,-48(s0)
ffffffe00020276c:	00f707b3          	add	a5,a4,a5
ffffffe000202770:	f8f43823          	sd	a5,-112(s0)

            if (!(*entry & PTE_V)) {
ffffffe000202774:	f9043783          	ld	a5,-112(s0)
ffffffe000202778:	0007b783          	ld	a5,0(a5)
ffffffe00020277c:	0017f793          	andi	a5,a5,1
ffffffe000202780:	06079263          	bnez	a5,ffffffe0002027e4 <create_mapping+0x18c>
                uint64_t *next = (uint64_t *)kalloc();
ffffffe000202784:	a80fe0ef          	jal	ffffffe000200a04 <kalloc>
ffffffe000202788:	f8a43423          	sd	a0,-120(s0)
                if (next == 0) {
ffffffe00020278c:	f8843783          	ld	a5,-120(s0)
ffffffe000202790:	00079a63          	bnez	a5,ffffffe0002027a4 <create_mapping+0x14c>
                    printk("create_mapping: kalloc failed\n");
ffffffe000202794:	00002517          	auipc	a0,0x2
ffffffe000202798:	c7c50513          	addi	a0,a0,-900 # ffffffe000204410 <_srodata+0x410>
ffffffe00020279c:	068010ef          	jal	ffffffe000203804 <printk>
                    return; // Prefer your project's panic routine here, if it has one.
ffffffe0002027a0:	1280006f          	j	ffffffe0002028c8 <create_mapping+0x270>
                }

                memset(next, 0, PGSIZE);
ffffffe0002027a4:	00001637          	lui	a2,0x1
ffffffe0002027a8:	00000593          	li	a1,0
ffffffe0002027ac:	f8843503          	ld	a0,-120(s0)
ffffffe0002027b0:	174010ef          	jal	ffffffe000203924 <memset>

                // PTEs contain physical page numbers. kalloc() returned a VA.
                uint64_t next_pa = (uint64_t)next - PA2VA_OFFSET;
ffffffe0002027b4:	f8843703          	ld	a4,-120(s0)
ffffffe0002027b8:	04100793          	li	a5,65
ffffffe0002027bc:	01f79793          	slli	a5,a5,0x1f
ffffffe0002027c0:	00f707b3          	add	a5,a4,a5
ffffffe0002027c4:	f8f43023          	sd	a5,-128(s0)
                *entry = ((next_pa >> 12) << 10) | PTE_V;
ffffffe0002027c8:	f8043783          	ld	a5,-128(s0)
ffffffe0002027cc:	00c7d793          	srli	a5,a5,0xc
ffffffe0002027d0:	00a79793          	slli	a5,a5,0xa
ffffffe0002027d4:	0017e713          	ori	a4,a5,1
ffffffe0002027d8:	f9043783          	ld	a5,-112(s0)
ffffffe0002027dc:	00e7b023          	sd	a4,0(a5)
ffffffe0002027e0:	0240006f          	j	ffffffe000202804 <create_mapping+0x1ac>
            } else if (*entry & PTE_RWX_MASK) {
ffffffe0002027e4:	f9043783          	ld	a5,-112(s0)
ffffffe0002027e8:	0007b783          	ld	a5,0(a5)
ffffffe0002027ec:	00e7f793          	andi	a5,a5,14
ffffffe0002027f0:	00078a63          	beqz	a5,ffffffe000202804 <create_mapping+0x1ac>
                // An intermediate entry must point to another page table,
                // not be a leaf mapping.
                printk("create_mapping: unexpected leaf entry\n");
ffffffe0002027f4:	00002517          	auipc	a0,0x2
ffffffe0002027f8:	c3c50513          	addi	a0,a0,-964 # ffffffe000204430 <_srodata+0x430>
ffffffe0002027fc:	008010ef          	jal	ffffffe000203804 <printk>
                return;
ffffffe000202800:	0c80006f          	j	ffffffe0002028c8 <create_mapping+0x270>
            }

            // Decode the child table's physical address, then convert it to a VA
            // so the kernel can access the table while building the mapping.
            uint64_t child_pa = ((*entry >> 10) & PTE_PPN_MASK) << 12;
ffffffe000202804:	f9043783          	ld	a5,-112(s0)
ffffffe000202808:	0007b783          	ld	a5,0(a5)
ffffffe00020280c:	00a7d793          	srli	a5,a5,0xa
ffffffe000202810:	00c79713          	slli	a4,a5,0xc
ffffffe000202814:	fff007b7          	lui	a5,0xfff00
ffffffe000202818:	0087d793          	srli	a5,a5,0x8
ffffffe00020281c:	00f777b3          	and	a5,a4,a5
ffffffe000202820:	f6f43c23          	sd	a5,-136(s0)
            table = (uint64_t *)(child_pa + PA2VA_OFFSET);
ffffffe000202824:	f7843703          	ld	a4,-136(s0)
ffffffe000202828:	fbf00793          	li	a5,-65
ffffffe00020282c:	01f79793          	slli	a5,a5,0x1f
ffffffe000202830:	00f707b3          	add	a5,a4,a5
ffffffe000202834:	fcf43823          	sd	a5,-48(s0)
        for (int level = 0; level < 2; level++) {
ffffffe000202838:	fcc42783          	lw	a5,-52(s0)
ffffffe00020283c:	0017879b          	addiw	a5,a5,1 # fffffffffff00001 <VM_END+0xfff00001>
ffffffe000202840:	fcf42623          	sw	a5,-52(s0)
ffffffe000202844:	fcc42783          	lw	a5,-52(s0)
ffffffe000202848:	0007871b          	sext.w	a4,a5
ffffffe00020284c:	00100793          	li	a5,1
ffffffe000202850:	f0e7d0e3          	bge	a5,a4,ffffffe000202750 <create_mapping+0xf8>
        }

        // Install the level-0 leaf PTE for this 4 KiB page.
        table[vpn0] = ((pa_page >> 12) << 10) | (perm & 0xff);
ffffffe000202854:	fe043783          	ld	a5,-32(s0)
ffffffe000202858:	00c7d793          	srli	a5,a5,0xc
ffffffe00020285c:	00a79693          	slli	a3,a5,0xa
ffffffe000202860:	f3843783          	ld	a5,-200(s0)
ffffffe000202864:	0ff7f713          	zext.b	a4,a5
ffffffe000202868:	f9843783          	ld	a5,-104(s0)
ffffffe00020286c:	00379793          	slli	a5,a5,0x3
ffffffe000202870:	fd043603          	ld	a2,-48(s0)
ffffffe000202874:	00f607b3          	add	a5,a2,a5
ffffffe000202878:	00e6e733          	or	a4,a3,a4
ffffffe00020287c:	00e7b023          	sd	a4,0(a5)

        va_page += PGSIZE;
ffffffe000202880:	fe843703          	ld	a4,-24(s0)
ffffffe000202884:	000017b7          	lui	a5,0x1
ffffffe000202888:	00f707b3          	add	a5,a4,a5
ffffffe00020288c:	fef43423          	sd	a5,-24(s0)
        pa_page += PGSIZE;
ffffffe000202890:	fe043703          	ld	a4,-32(s0)
ffffffe000202894:	000017b7          	lui	a5,0x1
ffffffe000202898:	00f707b3          	add	a5,a4,a5
ffffffe00020289c:	fef43023          	sd	a5,-32(s0)
    for (uint64_t n = 0; n < pages; n++) {
ffffffe0002028a0:	fd843783          	ld	a5,-40(s0)
ffffffe0002028a4:	00178793          	addi	a5,a5,1 # 1001 <PGSIZE+0x1>
ffffffe0002028a8:	fcf43c23          	sd	a5,-40(s0)
ffffffe0002028ac:	fd843703          	ld	a4,-40(s0)
ffffffe0002028b0:	fb843783          	ld	a5,-72(s0)
ffffffe0002028b4:	e4f766e3          	bltu	a4,a5,ffffffe000202700 <create_mapping+0xa8>
ffffffe0002028b8:	0100006f          	j	ffffffe0002028c8 <create_mapping+0x270>
        return;
ffffffe0002028bc:	00000013          	nop
ffffffe0002028c0:	0080006f          	j	ffffffe0002028c8 <create_mapping+0x270>
        return;
ffffffe0002028c4:	00000013          	nop
    }
}
ffffffe0002028c8:	0c813083          	ld	ra,200(sp)
ffffffe0002028cc:	0c013403          	ld	s0,192(sp)
ffffffe0002028d0:	0d010113          	addi	sp,sp,208
ffffffe0002028d4:	00008067          	ret

ffffffe0002028d8 <start_kernel>:
#include "printk.h"
#include "proc.h"

extern void test();

int start_kernel() {
ffffffe0002028d8:	ff010113          	addi	sp,sp,-16
ffffffe0002028dc:	00113423          	sd	ra,8(sp)
ffffffe0002028e0:	00813023          	sd	s0,0(sp)
ffffffe0002028e4:	01010413          	addi	s0,sp,16
    printk("2024");
ffffffe0002028e8:	00002517          	auipc	a0,0x2
ffffffe0002028ec:	b7050513          	addi	a0,a0,-1168 # ffffffe000204458 <_srodata+0x458>
ffffffe0002028f0:	715000ef          	jal	ffffffe000203804 <printk>
    printk(" ZJU Operating System\n");
ffffffe0002028f4:	00002517          	auipc	a0,0x2
ffffffe0002028f8:	b6c50513          	addi	a0,a0,-1172 # ffffffe000204460 <_srodata+0x460>
ffffffe0002028fc:	709000ef          	jal	ffffffe000203804 <printk>

    schedule();
ffffffe000202900:	a54fe0ef          	jal	ffffffe000200b54 <schedule>
    test();
ffffffe000202904:	01c000ef          	jal	ffffffe000202920 <test>
    return 0;
ffffffe000202908:	00000793          	li	a5,0
}
ffffffe00020290c:	00078513          	mv	a0,a5
ffffffe000202910:	00813083          	ld	ra,8(sp)
ffffffe000202914:	00013403          	ld	s0,0(sp)
ffffffe000202918:	01010113          	addi	sp,sp,16
ffffffe00020291c:	00008067          	ret

ffffffe000202920 <test>:
#include "sbi.h"

#include "printk.h"

void test() {
ffffffe000202920:	fe010113          	addi	sp,sp,-32
ffffffe000202924:	00113c23          	sd	ra,24(sp)
ffffffe000202928:	00813823          	sd	s0,16(sp)
ffffffe00020292c:	02010413          	addi	s0,sp,32
    int i = 0;
ffffffe000202930:	fe042623          	sw	zero,-20(s0)
    while (1) {
        if ((++i) % 100000000 == 0) {
ffffffe000202934:	fec42783          	lw	a5,-20(s0)
ffffffe000202938:	0017879b          	addiw	a5,a5,1
ffffffe00020293c:	fef42623          	sw	a5,-20(s0)
ffffffe000202940:	fec42783          	lw	a5,-20(s0)
ffffffe000202944:	00078713          	mv	a4,a5
ffffffe000202948:	05f5e7b7          	lui	a5,0x5f5e
ffffffe00020294c:	1007879b          	addiw	a5,a5,256 # 5f5e100 <OPENSBI_SIZE+0x5d5e100>
ffffffe000202950:	02f767bb          	remw	a5,a4,a5
ffffffe000202954:	0007879b          	sext.w	a5,a5
ffffffe000202958:	fc079ee3          	bnez	a5,ffffffe000202934 <test+0x14>
            printk("kernel is running!\n");
ffffffe00020295c:	00002517          	auipc	a0,0x2
ffffffe000202960:	b1c50513          	addi	a0,a0,-1252 # ffffffe000204478 <_srodata+0x478>
ffffffe000202964:	6a1000ef          	jal	ffffffe000203804 <printk>
            i = 0;
ffffffe000202968:	fe042623          	sw	zero,-20(s0)
        if ((++i) % 100000000 == 0) {
ffffffe00020296c:	fc9ff06f          	j	ffffffe000202934 <test+0x14>

ffffffe000202970 <putc>:
// credit: 45gfg9 <45gfg9@45gfg9.net>

#include "printk.h"
#include "sbi.h"

int putc(int c) {
ffffffe000202970:	fe010113          	addi	sp,sp,-32
ffffffe000202974:	00113c23          	sd	ra,24(sp)
ffffffe000202978:	00813823          	sd	s0,16(sp)
ffffffe00020297c:	02010413          	addi	s0,sp,32
ffffffe000202980:	00050793          	mv	a5,a0
ffffffe000202984:	fef42623          	sw	a5,-20(s0)
    sbi_debug_console_write_byte(c);
ffffffe000202988:	fec42783          	lw	a5,-20(s0)
ffffffe00020298c:	0ff7f793          	zext.b	a5,a5
ffffffe000202990:	00078513          	mv	a0,a5
ffffffe000202994:	af4ff0ef          	jal	ffffffe000201c88 <sbi_debug_console_write_byte>
    return (char)c;
ffffffe000202998:	fec42783          	lw	a5,-20(s0)
ffffffe00020299c:	0ff7f793          	zext.b	a5,a5
ffffffe0002029a0:	0007879b          	sext.w	a5,a5
}
ffffffe0002029a4:	00078513          	mv	a0,a5
ffffffe0002029a8:	01813083          	ld	ra,24(sp)
ffffffe0002029ac:	01013403          	ld	s0,16(sp)
ffffffe0002029b0:	02010113          	addi	sp,sp,32
ffffffe0002029b4:	00008067          	ret

ffffffe0002029b8 <isspace>:
    bool sign;
    int width;
    int prec;
};

int isspace(int c) {
ffffffe0002029b8:	fe010113          	addi	sp,sp,-32
ffffffe0002029bc:	00813c23          	sd	s0,24(sp)
ffffffe0002029c0:	02010413          	addi	s0,sp,32
ffffffe0002029c4:	00050793          	mv	a5,a0
ffffffe0002029c8:	fef42623          	sw	a5,-20(s0)
    return c == ' ' || (c >= '\t' && c <= '\r');
ffffffe0002029cc:	fec42783          	lw	a5,-20(s0)
ffffffe0002029d0:	0007871b          	sext.w	a4,a5
ffffffe0002029d4:	02000793          	li	a5,32
ffffffe0002029d8:	02f70263          	beq	a4,a5,ffffffe0002029fc <isspace+0x44>
ffffffe0002029dc:	fec42783          	lw	a5,-20(s0)
ffffffe0002029e0:	0007871b          	sext.w	a4,a5
ffffffe0002029e4:	00800793          	li	a5,8
ffffffe0002029e8:	00e7de63          	bge	a5,a4,ffffffe000202a04 <isspace+0x4c>
ffffffe0002029ec:	fec42783          	lw	a5,-20(s0)
ffffffe0002029f0:	0007871b          	sext.w	a4,a5
ffffffe0002029f4:	00d00793          	li	a5,13
ffffffe0002029f8:	00e7c663          	blt	a5,a4,ffffffe000202a04 <isspace+0x4c>
ffffffe0002029fc:	00100793          	li	a5,1
ffffffe000202a00:	0080006f          	j	ffffffe000202a08 <isspace+0x50>
ffffffe000202a04:	00000793          	li	a5,0
}
ffffffe000202a08:	00078513          	mv	a0,a5
ffffffe000202a0c:	01813403          	ld	s0,24(sp)
ffffffe000202a10:	02010113          	addi	sp,sp,32
ffffffe000202a14:	00008067          	ret

ffffffe000202a18 <strtol>:

long strtol(const char *restrict nptr, char **restrict endptr, int base) {
ffffffe000202a18:	fb010113          	addi	sp,sp,-80
ffffffe000202a1c:	04113423          	sd	ra,72(sp)
ffffffe000202a20:	04813023          	sd	s0,64(sp)
ffffffe000202a24:	05010413          	addi	s0,sp,80
ffffffe000202a28:	fca43423          	sd	a0,-56(s0)
ffffffe000202a2c:	fcb43023          	sd	a1,-64(s0)
ffffffe000202a30:	00060793          	mv	a5,a2
ffffffe000202a34:	faf42e23          	sw	a5,-68(s0)
    long ret = 0;
ffffffe000202a38:	fe043423          	sd	zero,-24(s0)
    bool neg = false;
ffffffe000202a3c:	fe0403a3          	sb	zero,-25(s0)
    const char *p = nptr;
ffffffe000202a40:	fc843783          	ld	a5,-56(s0)
ffffffe000202a44:	fcf43c23          	sd	a5,-40(s0)

    while (isspace(*p)) {
ffffffe000202a48:	0100006f          	j	ffffffe000202a58 <strtol+0x40>
        p++;
ffffffe000202a4c:	fd843783          	ld	a5,-40(s0)
ffffffe000202a50:	00178793          	addi	a5,a5,1
ffffffe000202a54:	fcf43c23          	sd	a5,-40(s0)
    while (isspace(*p)) {
ffffffe000202a58:	fd843783          	ld	a5,-40(s0)
ffffffe000202a5c:	0007c783          	lbu	a5,0(a5)
ffffffe000202a60:	0007879b          	sext.w	a5,a5
ffffffe000202a64:	00078513          	mv	a0,a5
ffffffe000202a68:	f51ff0ef          	jal	ffffffe0002029b8 <isspace>
ffffffe000202a6c:	00050793          	mv	a5,a0
ffffffe000202a70:	fc079ee3          	bnez	a5,ffffffe000202a4c <strtol+0x34>
    }

    if (*p == '-') {
ffffffe000202a74:	fd843783          	ld	a5,-40(s0)
ffffffe000202a78:	0007c783          	lbu	a5,0(a5)
ffffffe000202a7c:	00078713          	mv	a4,a5
ffffffe000202a80:	02d00793          	li	a5,45
ffffffe000202a84:	00f71e63          	bne	a4,a5,ffffffe000202aa0 <strtol+0x88>
        neg = true;
ffffffe000202a88:	00100793          	li	a5,1
ffffffe000202a8c:	fef403a3          	sb	a5,-25(s0)
        p++;
ffffffe000202a90:	fd843783          	ld	a5,-40(s0)
ffffffe000202a94:	00178793          	addi	a5,a5,1
ffffffe000202a98:	fcf43c23          	sd	a5,-40(s0)
ffffffe000202a9c:	0240006f          	j	ffffffe000202ac0 <strtol+0xa8>
    } else if (*p == '+') {
ffffffe000202aa0:	fd843783          	ld	a5,-40(s0)
ffffffe000202aa4:	0007c783          	lbu	a5,0(a5)
ffffffe000202aa8:	00078713          	mv	a4,a5
ffffffe000202aac:	02b00793          	li	a5,43
ffffffe000202ab0:	00f71863          	bne	a4,a5,ffffffe000202ac0 <strtol+0xa8>
        p++;
ffffffe000202ab4:	fd843783          	ld	a5,-40(s0)
ffffffe000202ab8:	00178793          	addi	a5,a5,1
ffffffe000202abc:	fcf43c23          	sd	a5,-40(s0)
    }

    if (base == 0) {
ffffffe000202ac0:	fbc42783          	lw	a5,-68(s0)
ffffffe000202ac4:	0007879b          	sext.w	a5,a5
ffffffe000202ac8:	06079c63          	bnez	a5,ffffffe000202b40 <strtol+0x128>
        if (*p == '0') {
ffffffe000202acc:	fd843783          	ld	a5,-40(s0)
ffffffe000202ad0:	0007c783          	lbu	a5,0(a5)
ffffffe000202ad4:	00078713          	mv	a4,a5
ffffffe000202ad8:	03000793          	li	a5,48
ffffffe000202adc:	04f71e63          	bne	a4,a5,ffffffe000202b38 <strtol+0x120>
            p++;
ffffffe000202ae0:	fd843783          	ld	a5,-40(s0)
ffffffe000202ae4:	00178793          	addi	a5,a5,1
ffffffe000202ae8:	fcf43c23          	sd	a5,-40(s0)
            if (*p == 'x' || *p == 'X') {
ffffffe000202aec:	fd843783          	ld	a5,-40(s0)
ffffffe000202af0:	0007c783          	lbu	a5,0(a5)
ffffffe000202af4:	00078713          	mv	a4,a5
ffffffe000202af8:	07800793          	li	a5,120
ffffffe000202afc:	00f70c63          	beq	a4,a5,ffffffe000202b14 <strtol+0xfc>
ffffffe000202b00:	fd843783          	ld	a5,-40(s0)
ffffffe000202b04:	0007c783          	lbu	a5,0(a5)
ffffffe000202b08:	00078713          	mv	a4,a5
ffffffe000202b0c:	05800793          	li	a5,88
ffffffe000202b10:	00f71e63          	bne	a4,a5,ffffffe000202b2c <strtol+0x114>
                base = 16;
ffffffe000202b14:	01000793          	li	a5,16
ffffffe000202b18:	faf42e23          	sw	a5,-68(s0)
                p++;
ffffffe000202b1c:	fd843783          	ld	a5,-40(s0)
ffffffe000202b20:	00178793          	addi	a5,a5,1
ffffffe000202b24:	fcf43c23          	sd	a5,-40(s0)
ffffffe000202b28:	0180006f          	j	ffffffe000202b40 <strtol+0x128>
            } else {
                base = 8;
ffffffe000202b2c:	00800793          	li	a5,8
ffffffe000202b30:	faf42e23          	sw	a5,-68(s0)
ffffffe000202b34:	00c0006f          	j	ffffffe000202b40 <strtol+0x128>
            }
        } else {
            base = 10;
ffffffe000202b38:	00a00793          	li	a5,10
ffffffe000202b3c:	faf42e23          	sw	a5,-68(s0)
        }
    }

    while (1) {
        int digit;
        if (*p >= '0' && *p <= '9') {
ffffffe000202b40:	fd843783          	ld	a5,-40(s0)
ffffffe000202b44:	0007c783          	lbu	a5,0(a5)
ffffffe000202b48:	00078713          	mv	a4,a5
ffffffe000202b4c:	02f00793          	li	a5,47
ffffffe000202b50:	02e7f863          	bgeu	a5,a4,ffffffe000202b80 <strtol+0x168>
ffffffe000202b54:	fd843783          	ld	a5,-40(s0)
ffffffe000202b58:	0007c783          	lbu	a5,0(a5)
ffffffe000202b5c:	00078713          	mv	a4,a5
ffffffe000202b60:	03900793          	li	a5,57
ffffffe000202b64:	00e7ee63          	bltu	a5,a4,ffffffe000202b80 <strtol+0x168>
            digit = *p - '0';
ffffffe000202b68:	fd843783          	ld	a5,-40(s0)
ffffffe000202b6c:	0007c783          	lbu	a5,0(a5)
ffffffe000202b70:	0007879b          	sext.w	a5,a5
ffffffe000202b74:	fd07879b          	addiw	a5,a5,-48
ffffffe000202b78:	fcf42a23          	sw	a5,-44(s0)
ffffffe000202b7c:	0800006f          	j	ffffffe000202bfc <strtol+0x1e4>
        } else if (*p >= 'a' && *p <= 'z') {
ffffffe000202b80:	fd843783          	ld	a5,-40(s0)
ffffffe000202b84:	0007c783          	lbu	a5,0(a5)
ffffffe000202b88:	00078713          	mv	a4,a5
ffffffe000202b8c:	06000793          	li	a5,96
ffffffe000202b90:	02e7f863          	bgeu	a5,a4,ffffffe000202bc0 <strtol+0x1a8>
ffffffe000202b94:	fd843783          	ld	a5,-40(s0)
ffffffe000202b98:	0007c783          	lbu	a5,0(a5)
ffffffe000202b9c:	00078713          	mv	a4,a5
ffffffe000202ba0:	07a00793          	li	a5,122
ffffffe000202ba4:	00e7ee63          	bltu	a5,a4,ffffffe000202bc0 <strtol+0x1a8>
            digit = *p - ('a' - 10);
ffffffe000202ba8:	fd843783          	ld	a5,-40(s0)
ffffffe000202bac:	0007c783          	lbu	a5,0(a5)
ffffffe000202bb0:	0007879b          	sext.w	a5,a5
ffffffe000202bb4:	fa97879b          	addiw	a5,a5,-87
ffffffe000202bb8:	fcf42a23          	sw	a5,-44(s0)
ffffffe000202bbc:	0400006f          	j	ffffffe000202bfc <strtol+0x1e4>
        } else if (*p >= 'A' && *p <= 'Z') {
ffffffe000202bc0:	fd843783          	ld	a5,-40(s0)
ffffffe000202bc4:	0007c783          	lbu	a5,0(a5)
ffffffe000202bc8:	00078713          	mv	a4,a5
ffffffe000202bcc:	04000793          	li	a5,64
ffffffe000202bd0:	06e7f863          	bgeu	a5,a4,ffffffe000202c40 <strtol+0x228>
ffffffe000202bd4:	fd843783          	ld	a5,-40(s0)
ffffffe000202bd8:	0007c783          	lbu	a5,0(a5)
ffffffe000202bdc:	00078713          	mv	a4,a5
ffffffe000202be0:	05a00793          	li	a5,90
ffffffe000202be4:	04e7ee63          	bltu	a5,a4,ffffffe000202c40 <strtol+0x228>
            digit = *p - ('A' - 10);
ffffffe000202be8:	fd843783          	ld	a5,-40(s0)
ffffffe000202bec:	0007c783          	lbu	a5,0(a5)
ffffffe000202bf0:	0007879b          	sext.w	a5,a5
ffffffe000202bf4:	fc97879b          	addiw	a5,a5,-55
ffffffe000202bf8:	fcf42a23          	sw	a5,-44(s0)
        } else {
            break;
        }

        if (digit >= base) {
ffffffe000202bfc:	fd442783          	lw	a5,-44(s0)
ffffffe000202c00:	00078713          	mv	a4,a5
ffffffe000202c04:	fbc42783          	lw	a5,-68(s0)
ffffffe000202c08:	0007071b          	sext.w	a4,a4
ffffffe000202c0c:	0007879b          	sext.w	a5,a5
ffffffe000202c10:	02f75663          	bge	a4,a5,ffffffe000202c3c <strtol+0x224>
            break;
        }

        ret = ret * base + digit;
ffffffe000202c14:	fbc42703          	lw	a4,-68(s0)
ffffffe000202c18:	fe843783          	ld	a5,-24(s0)
ffffffe000202c1c:	02f70733          	mul	a4,a4,a5
ffffffe000202c20:	fd442783          	lw	a5,-44(s0)
ffffffe000202c24:	00f707b3          	add	a5,a4,a5
ffffffe000202c28:	fef43423          	sd	a5,-24(s0)
        p++;
ffffffe000202c2c:	fd843783          	ld	a5,-40(s0)
ffffffe000202c30:	00178793          	addi	a5,a5,1
ffffffe000202c34:	fcf43c23          	sd	a5,-40(s0)
    while (1) {
ffffffe000202c38:	f09ff06f          	j	ffffffe000202b40 <strtol+0x128>
            break;
ffffffe000202c3c:	00000013          	nop
    }

    if (endptr) {
ffffffe000202c40:	fc043783          	ld	a5,-64(s0)
ffffffe000202c44:	00078863          	beqz	a5,ffffffe000202c54 <strtol+0x23c>
        *endptr = (char *)p;
ffffffe000202c48:	fc043783          	ld	a5,-64(s0)
ffffffe000202c4c:	fd843703          	ld	a4,-40(s0)
ffffffe000202c50:	00e7b023          	sd	a4,0(a5)
    }

    return neg ? -ret : ret;
ffffffe000202c54:	fe744783          	lbu	a5,-25(s0)
ffffffe000202c58:	0ff7f793          	zext.b	a5,a5
ffffffe000202c5c:	00078863          	beqz	a5,ffffffe000202c6c <strtol+0x254>
ffffffe000202c60:	fe843783          	ld	a5,-24(s0)
ffffffe000202c64:	40f007b3          	neg	a5,a5
ffffffe000202c68:	0080006f          	j	ffffffe000202c70 <strtol+0x258>
ffffffe000202c6c:	fe843783          	ld	a5,-24(s0)
}
ffffffe000202c70:	00078513          	mv	a0,a5
ffffffe000202c74:	04813083          	ld	ra,72(sp)
ffffffe000202c78:	04013403          	ld	s0,64(sp)
ffffffe000202c7c:	05010113          	addi	sp,sp,80
ffffffe000202c80:	00008067          	ret

ffffffe000202c84 <puts_wo_nl>:

// puts without newline
static int puts_wo_nl(int (*putch)(int), const char *s) {
ffffffe000202c84:	fd010113          	addi	sp,sp,-48
ffffffe000202c88:	02113423          	sd	ra,40(sp)
ffffffe000202c8c:	02813023          	sd	s0,32(sp)
ffffffe000202c90:	03010413          	addi	s0,sp,48
ffffffe000202c94:	fca43c23          	sd	a0,-40(s0)
ffffffe000202c98:	fcb43823          	sd	a1,-48(s0)
    if (!s) {
ffffffe000202c9c:	fd043783          	ld	a5,-48(s0)
ffffffe000202ca0:	00079863          	bnez	a5,ffffffe000202cb0 <puts_wo_nl+0x2c>
        s = "(null)";
ffffffe000202ca4:	00001797          	auipc	a5,0x1
ffffffe000202ca8:	7ec78793          	addi	a5,a5,2028 # ffffffe000204490 <_srodata+0x490>
ffffffe000202cac:	fcf43823          	sd	a5,-48(s0)
    }
    const char *p = s;
ffffffe000202cb0:	fd043783          	ld	a5,-48(s0)
ffffffe000202cb4:	fef43423          	sd	a5,-24(s0)
    while (*p) {
ffffffe000202cb8:	0240006f          	j	ffffffe000202cdc <puts_wo_nl+0x58>
        putch(*p++);
ffffffe000202cbc:	fe843783          	ld	a5,-24(s0)
ffffffe000202cc0:	00178713          	addi	a4,a5,1
ffffffe000202cc4:	fee43423          	sd	a4,-24(s0)
ffffffe000202cc8:	0007c783          	lbu	a5,0(a5)
ffffffe000202ccc:	0007871b          	sext.w	a4,a5
ffffffe000202cd0:	fd843783          	ld	a5,-40(s0)
ffffffe000202cd4:	00070513          	mv	a0,a4
ffffffe000202cd8:	000780e7          	jalr	a5
    while (*p) {
ffffffe000202cdc:	fe843783          	ld	a5,-24(s0)
ffffffe000202ce0:	0007c783          	lbu	a5,0(a5)
ffffffe000202ce4:	fc079ce3          	bnez	a5,ffffffe000202cbc <puts_wo_nl+0x38>
    }
    return p - s;
ffffffe000202ce8:	fe843703          	ld	a4,-24(s0)
ffffffe000202cec:	fd043783          	ld	a5,-48(s0)
ffffffe000202cf0:	40f707b3          	sub	a5,a4,a5
ffffffe000202cf4:	0007879b          	sext.w	a5,a5
}
ffffffe000202cf8:	00078513          	mv	a0,a5
ffffffe000202cfc:	02813083          	ld	ra,40(sp)
ffffffe000202d00:	02013403          	ld	s0,32(sp)
ffffffe000202d04:	03010113          	addi	sp,sp,48
ffffffe000202d08:	00008067          	ret

ffffffe000202d0c <print_dec_int>:

static int print_dec_int(int (*putch)(int), unsigned long num, bool is_signed, struct fmt_flags *flags) {
ffffffe000202d0c:	f9010113          	addi	sp,sp,-112
ffffffe000202d10:	06113423          	sd	ra,104(sp)
ffffffe000202d14:	06813023          	sd	s0,96(sp)
ffffffe000202d18:	07010413          	addi	s0,sp,112
ffffffe000202d1c:	faa43423          	sd	a0,-88(s0)
ffffffe000202d20:	fab43023          	sd	a1,-96(s0)
ffffffe000202d24:	00060793          	mv	a5,a2
ffffffe000202d28:	f8d43823          	sd	a3,-112(s0)
ffffffe000202d2c:	f8f40fa3          	sb	a5,-97(s0)
    if (is_signed && num == 0x8000000000000000UL) {
ffffffe000202d30:	f9f44783          	lbu	a5,-97(s0)
ffffffe000202d34:	0ff7f793          	zext.b	a5,a5
ffffffe000202d38:	02078663          	beqz	a5,ffffffe000202d64 <print_dec_int+0x58>
ffffffe000202d3c:	fa043703          	ld	a4,-96(s0)
ffffffe000202d40:	fff00793          	li	a5,-1
ffffffe000202d44:	03f79793          	slli	a5,a5,0x3f
ffffffe000202d48:	00f71e63          	bne	a4,a5,ffffffe000202d64 <print_dec_int+0x58>
        // special case for 0x8000000000000000
        return puts_wo_nl(putch, "-9223372036854775808");
ffffffe000202d4c:	00001597          	auipc	a1,0x1
ffffffe000202d50:	74c58593          	addi	a1,a1,1868 # ffffffe000204498 <_srodata+0x498>
ffffffe000202d54:	fa843503          	ld	a0,-88(s0)
ffffffe000202d58:	f2dff0ef          	jal	ffffffe000202c84 <puts_wo_nl>
ffffffe000202d5c:	00050793          	mv	a5,a0
ffffffe000202d60:	2a00006f          	j	ffffffe000203000 <print_dec_int+0x2f4>
    }

    if (flags->prec == 0 && num == 0) {
ffffffe000202d64:	f9043783          	ld	a5,-112(s0)
ffffffe000202d68:	00c7a783          	lw	a5,12(a5)
ffffffe000202d6c:	00079a63          	bnez	a5,ffffffe000202d80 <print_dec_int+0x74>
ffffffe000202d70:	fa043783          	ld	a5,-96(s0)
ffffffe000202d74:	00079663          	bnez	a5,ffffffe000202d80 <print_dec_int+0x74>
        return 0;
ffffffe000202d78:	00000793          	li	a5,0
ffffffe000202d7c:	2840006f          	j	ffffffe000203000 <print_dec_int+0x2f4>
    }

    bool neg = false;
ffffffe000202d80:	fe0407a3          	sb	zero,-17(s0)

    if (is_signed && (long)num < 0) {
ffffffe000202d84:	f9f44783          	lbu	a5,-97(s0)
ffffffe000202d88:	0ff7f793          	zext.b	a5,a5
ffffffe000202d8c:	02078063          	beqz	a5,ffffffe000202dac <print_dec_int+0xa0>
ffffffe000202d90:	fa043783          	ld	a5,-96(s0)
ffffffe000202d94:	0007dc63          	bgez	a5,ffffffe000202dac <print_dec_int+0xa0>
        neg = true;
ffffffe000202d98:	00100793          	li	a5,1
ffffffe000202d9c:	fef407a3          	sb	a5,-17(s0)
        num = -num;
ffffffe000202da0:	fa043783          	ld	a5,-96(s0)
ffffffe000202da4:	40f007b3          	neg	a5,a5
ffffffe000202da8:	faf43023          	sd	a5,-96(s0)
    }

    char buf[20];
    int decdigits = 0;
ffffffe000202dac:	fe042423          	sw	zero,-24(s0)

    bool has_sign_char = is_signed && (neg || flags->sign || flags->spaceflag);
ffffffe000202db0:	f9f44783          	lbu	a5,-97(s0)
ffffffe000202db4:	0ff7f793          	zext.b	a5,a5
ffffffe000202db8:	02078863          	beqz	a5,ffffffe000202de8 <print_dec_int+0xdc>
ffffffe000202dbc:	fef44783          	lbu	a5,-17(s0)
ffffffe000202dc0:	0ff7f793          	zext.b	a5,a5
ffffffe000202dc4:	00079e63          	bnez	a5,ffffffe000202de0 <print_dec_int+0xd4>
ffffffe000202dc8:	f9043783          	ld	a5,-112(s0)
ffffffe000202dcc:	0057c783          	lbu	a5,5(a5)
ffffffe000202dd0:	00079863          	bnez	a5,ffffffe000202de0 <print_dec_int+0xd4>
ffffffe000202dd4:	f9043783          	ld	a5,-112(s0)
ffffffe000202dd8:	0047c783          	lbu	a5,4(a5)
ffffffe000202ddc:	00078663          	beqz	a5,ffffffe000202de8 <print_dec_int+0xdc>
ffffffe000202de0:	00100793          	li	a5,1
ffffffe000202de4:	0080006f          	j	ffffffe000202dec <print_dec_int+0xe0>
ffffffe000202de8:	00000793          	li	a5,0
ffffffe000202dec:	fcf40ba3          	sb	a5,-41(s0)
ffffffe000202df0:	fd744783          	lbu	a5,-41(s0)
ffffffe000202df4:	0017f793          	andi	a5,a5,1
ffffffe000202df8:	fcf40ba3          	sb	a5,-41(s0)

    do {
        buf[decdigits++] = num % 10 + '0';
ffffffe000202dfc:	fa043703          	ld	a4,-96(s0)
ffffffe000202e00:	00a00793          	li	a5,10
ffffffe000202e04:	02f777b3          	remu	a5,a4,a5
ffffffe000202e08:	0ff7f713          	zext.b	a4,a5
ffffffe000202e0c:	fe842783          	lw	a5,-24(s0)
ffffffe000202e10:	0017869b          	addiw	a3,a5,1
ffffffe000202e14:	fed42423          	sw	a3,-24(s0)
ffffffe000202e18:	0307071b          	addiw	a4,a4,48
ffffffe000202e1c:	0ff77713          	zext.b	a4,a4
ffffffe000202e20:	ff078793          	addi	a5,a5,-16
ffffffe000202e24:	008787b3          	add	a5,a5,s0
ffffffe000202e28:	fce78423          	sb	a4,-56(a5)
        num /= 10;
ffffffe000202e2c:	fa043703          	ld	a4,-96(s0)
ffffffe000202e30:	00a00793          	li	a5,10
ffffffe000202e34:	02f757b3          	divu	a5,a4,a5
ffffffe000202e38:	faf43023          	sd	a5,-96(s0)
    } while (num);
ffffffe000202e3c:	fa043783          	ld	a5,-96(s0)
ffffffe000202e40:	fa079ee3          	bnez	a5,ffffffe000202dfc <print_dec_int+0xf0>

    if (flags->prec == -1 && flags->zeroflag) {
ffffffe000202e44:	f9043783          	ld	a5,-112(s0)
ffffffe000202e48:	00c7a783          	lw	a5,12(a5)
ffffffe000202e4c:	00078713          	mv	a4,a5
ffffffe000202e50:	fff00793          	li	a5,-1
ffffffe000202e54:	02f71063          	bne	a4,a5,ffffffe000202e74 <print_dec_int+0x168>
ffffffe000202e58:	f9043783          	ld	a5,-112(s0)
ffffffe000202e5c:	0037c783          	lbu	a5,3(a5)
ffffffe000202e60:	00078a63          	beqz	a5,ffffffe000202e74 <print_dec_int+0x168>
        flags->prec = flags->width;
ffffffe000202e64:	f9043783          	ld	a5,-112(s0)
ffffffe000202e68:	0087a703          	lw	a4,8(a5)
ffffffe000202e6c:	f9043783          	ld	a5,-112(s0)
ffffffe000202e70:	00e7a623          	sw	a4,12(a5)
    }

    int written = 0;
ffffffe000202e74:	fe042223          	sw	zero,-28(s0)

    for (int i = flags->width - __MAX(decdigits, flags->prec) - has_sign_char; i > 0; i--) {
ffffffe000202e78:	f9043783          	ld	a5,-112(s0)
ffffffe000202e7c:	0087a703          	lw	a4,8(a5)
ffffffe000202e80:	fe842783          	lw	a5,-24(s0)
ffffffe000202e84:	fcf42823          	sw	a5,-48(s0)
ffffffe000202e88:	f9043783          	ld	a5,-112(s0)
ffffffe000202e8c:	00c7a783          	lw	a5,12(a5)
ffffffe000202e90:	fcf42623          	sw	a5,-52(s0)
ffffffe000202e94:	fd042783          	lw	a5,-48(s0)
ffffffe000202e98:	00078593          	mv	a1,a5
ffffffe000202e9c:	fcc42783          	lw	a5,-52(s0)
ffffffe000202ea0:	00078613          	mv	a2,a5
ffffffe000202ea4:	0006069b          	sext.w	a3,a2
ffffffe000202ea8:	0005879b          	sext.w	a5,a1
ffffffe000202eac:	00f6d463          	bge	a3,a5,ffffffe000202eb4 <print_dec_int+0x1a8>
ffffffe000202eb0:	00058613          	mv	a2,a1
ffffffe000202eb4:	0006079b          	sext.w	a5,a2
ffffffe000202eb8:	40f707bb          	subw	a5,a4,a5
ffffffe000202ebc:	0007871b          	sext.w	a4,a5
ffffffe000202ec0:	fd744783          	lbu	a5,-41(s0)
ffffffe000202ec4:	0007879b          	sext.w	a5,a5
ffffffe000202ec8:	40f707bb          	subw	a5,a4,a5
ffffffe000202ecc:	fef42023          	sw	a5,-32(s0)
ffffffe000202ed0:	0280006f          	j	ffffffe000202ef8 <print_dec_int+0x1ec>
        putch(' ');
ffffffe000202ed4:	fa843783          	ld	a5,-88(s0)
ffffffe000202ed8:	02000513          	li	a0,32
ffffffe000202edc:	000780e7          	jalr	a5
        ++written;
ffffffe000202ee0:	fe442783          	lw	a5,-28(s0)
ffffffe000202ee4:	0017879b          	addiw	a5,a5,1
ffffffe000202ee8:	fef42223          	sw	a5,-28(s0)
    for (int i = flags->width - __MAX(decdigits, flags->prec) - has_sign_char; i > 0; i--) {
ffffffe000202eec:	fe042783          	lw	a5,-32(s0)
ffffffe000202ef0:	fff7879b          	addiw	a5,a5,-1
ffffffe000202ef4:	fef42023          	sw	a5,-32(s0)
ffffffe000202ef8:	fe042783          	lw	a5,-32(s0)
ffffffe000202efc:	0007879b          	sext.w	a5,a5
ffffffe000202f00:	fcf04ae3          	bgtz	a5,ffffffe000202ed4 <print_dec_int+0x1c8>
    }

    if (has_sign_char) {
ffffffe000202f04:	fd744783          	lbu	a5,-41(s0)
ffffffe000202f08:	0ff7f793          	zext.b	a5,a5
ffffffe000202f0c:	04078463          	beqz	a5,ffffffe000202f54 <print_dec_int+0x248>
        putch(neg ? '-' : flags->sign ? '+' : ' ');
ffffffe000202f10:	fef44783          	lbu	a5,-17(s0)
ffffffe000202f14:	0ff7f793          	zext.b	a5,a5
ffffffe000202f18:	00078663          	beqz	a5,ffffffe000202f24 <print_dec_int+0x218>
ffffffe000202f1c:	02d00793          	li	a5,45
ffffffe000202f20:	01c0006f          	j	ffffffe000202f3c <print_dec_int+0x230>
ffffffe000202f24:	f9043783          	ld	a5,-112(s0)
ffffffe000202f28:	0057c783          	lbu	a5,5(a5)
ffffffe000202f2c:	00078663          	beqz	a5,ffffffe000202f38 <print_dec_int+0x22c>
ffffffe000202f30:	02b00793          	li	a5,43
ffffffe000202f34:	0080006f          	j	ffffffe000202f3c <print_dec_int+0x230>
ffffffe000202f38:	02000793          	li	a5,32
ffffffe000202f3c:	fa843703          	ld	a4,-88(s0)
ffffffe000202f40:	00078513          	mv	a0,a5
ffffffe000202f44:	000700e7          	jalr	a4
        ++written;
ffffffe000202f48:	fe442783          	lw	a5,-28(s0)
ffffffe000202f4c:	0017879b          	addiw	a5,a5,1
ffffffe000202f50:	fef42223          	sw	a5,-28(s0)
    }

    for (int i = decdigits; i < flags->prec - has_sign_char; i++) {
ffffffe000202f54:	fe842783          	lw	a5,-24(s0)
ffffffe000202f58:	fcf42e23          	sw	a5,-36(s0)
ffffffe000202f5c:	0280006f          	j	ffffffe000202f84 <print_dec_int+0x278>
        putch('0');
ffffffe000202f60:	fa843783          	ld	a5,-88(s0)
ffffffe000202f64:	03000513          	li	a0,48
ffffffe000202f68:	000780e7          	jalr	a5
        ++written;
ffffffe000202f6c:	fe442783          	lw	a5,-28(s0)
ffffffe000202f70:	0017879b          	addiw	a5,a5,1
ffffffe000202f74:	fef42223          	sw	a5,-28(s0)
    for (int i = decdigits; i < flags->prec - has_sign_char; i++) {
ffffffe000202f78:	fdc42783          	lw	a5,-36(s0)
ffffffe000202f7c:	0017879b          	addiw	a5,a5,1
ffffffe000202f80:	fcf42e23          	sw	a5,-36(s0)
ffffffe000202f84:	f9043783          	ld	a5,-112(s0)
ffffffe000202f88:	00c7a703          	lw	a4,12(a5)
ffffffe000202f8c:	fd744783          	lbu	a5,-41(s0)
ffffffe000202f90:	0007879b          	sext.w	a5,a5
ffffffe000202f94:	40f707bb          	subw	a5,a4,a5
ffffffe000202f98:	0007871b          	sext.w	a4,a5
ffffffe000202f9c:	fdc42783          	lw	a5,-36(s0)
ffffffe000202fa0:	0007879b          	sext.w	a5,a5
ffffffe000202fa4:	fae7cee3          	blt	a5,a4,ffffffe000202f60 <print_dec_int+0x254>
    }

    for (int i = decdigits - 1; i >= 0; i--) {
ffffffe000202fa8:	fe842783          	lw	a5,-24(s0)
ffffffe000202fac:	fff7879b          	addiw	a5,a5,-1
ffffffe000202fb0:	fcf42c23          	sw	a5,-40(s0)
ffffffe000202fb4:	03c0006f          	j	ffffffe000202ff0 <print_dec_int+0x2e4>
        putch(buf[i]);
ffffffe000202fb8:	fd842783          	lw	a5,-40(s0)
ffffffe000202fbc:	ff078793          	addi	a5,a5,-16
ffffffe000202fc0:	008787b3          	add	a5,a5,s0
ffffffe000202fc4:	fc87c783          	lbu	a5,-56(a5)
ffffffe000202fc8:	0007871b          	sext.w	a4,a5
ffffffe000202fcc:	fa843783          	ld	a5,-88(s0)
ffffffe000202fd0:	00070513          	mv	a0,a4
ffffffe000202fd4:	000780e7          	jalr	a5
        ++written;
ffffffe000202fd8:	fe442783          	lw	a5,-28(s0)
ffffffe000202fdc:	0017879b          	addiw	a5,a5,1
ffffffe000202fe0:	fef42223          	sw	a5,-28(s0)
    for (int i = decdigits - 1; i >= 0; i--) {
ffffffe000202fe4:	fd842783          	lw	a5,-40(s0)
ffffffe000202fe8:	fff7879b          	addiw	a5,a5,-1
ffffffe000202fec:	fcf42c23          	sw	a5,-40(s0)
ffffffe000202ff0:	fd842783          	lw	a5,-40(s0)
ffffffe000202ff4:	0007879b          	sext.w	a5,a5
ffffffe000202ff8:	fc07d0e3          	bgez	a5,ffffffe000202fb8 <print_dec_int+0x2ac>
    }

    return written;
ffffffe000202ffc:	fe442783          	lw	a5,-28(s0)
}
ffffffe000203000:	00078513          	mv	a0,a5
ffffffe000203004:	06813083          	ld	ra,104(sp)
ffffffe000203008:	06013403          	ld	s0,96(sp)
ffffffe00020300c:	07010113          	addi	sp,sp,112
ffffffe000203010:	00008067          	ret

ffffffe000203014 <vprintfmt>:

int vprintfmt(int (*putch)(int), const char *fmt, va_list vl) {
ffffffe000203014:	f4010113          	addi	sp,sp,-192
ffffffe000203018:	0a113c23          	sd	ra,184(sp)
ffffffe00020301c:	0a813823          	sd	s0,176(sp)
ffffffe000203020:	0c010413          	addi	s0,sp,192
ffffffe000203024:	f4a43c23          	sd	a0,-168(s0)
ffffffe000203028:	f4b43823          	sd	a1,-176(s0)
ffffffe00020302c:	f4c43423          	sd	a2,-184(s0)
    static const char lowerxdigits[] = "0123456789abcdef";
    static const char upperxdigits[] = "0123456789ABCDEF";

    struct fmt_flags flags = {};
ffffffe000203030:	f8043023          	sd	zero,-128(s0)
ffffffe000203034:	f8043423          	sd	zero,-120(s0)

    int written = 0;
ffffffe000203038:	fe042623          	sw	zero,-20(s0)

    for (; *fmt; fmt++) {
ffffffe00020303c:	7a40006f          	j	ffffffe0002037e0 <vprintfmt+0x7cc>
        if (flags.in_format) {
ffffffe000203040:	f8044783          	lbu	a5,-128(s0)
ffffffe000203044:	72078e63          	beqz	a5,ffffffe000203780 <vprintfmt+0x76c>
            if (*fmt == '#') {
ffffffe000203048:	f5043783          	ld	a5,-176(s0)
ffffffe00020304c:	0007c783          	lbu	a5,0(a5)
ffffffe000203050:	00078713          	mv	a4,a5
ffffffe000203054:	02300793          	li	a5,35
ffffffe000203058:	00f71863          	bne	a4,a5,ffffffe000203068 <vprintfmt+0x54>
                flags.sharpflag = true;
ffffffe00020305c:	00100793          	li	a5,1
ffffffe000203060:	f8f40123          	sb	a5,-126(s0)
ffffffe000203064:	7700006f          	j	ffffffe0002037d4 <vprintfmt+0x7c0>
            } else if (*fmt == '0') {
ffffffe000203068:	f5043783          	ld	a5,-176(s0)
ffffffe00020306c:	0007c783          	lbu	a5,0(a5)
ffffffe000203070:	00078713          	mv	a4,a5
ffffffe000203074:	03000793          	li	a5,48
ffffffe000203078:	00f71863          	bne	a4,a5,ffffffe000203088 <vprintfmt+0x74>
                flags.zeroflag = true;
ffffffe00020307c:	00100793          	li	a5,1
ffffffe000203080:	f8f401a3          	sb	a5,-125(s0)
ffffffe000203084:	7500006f          	j	ffffffe0002037d4 <vprintfmt+0x7c0>
            } else if (*fmt == 'l' || *fmt == 'z' || *fmt == 't' || *fmt == 'j') {
ffffffe000203088:	f5043783          	ld	a5,-176(s0)
ffffffe00020308c:	0007c783          	lbu	a5,0(a5)
ffffffe000203090:	00078713          	mv	a4,a5
ffffffe000203094:	06c00793          	li	a5,108
ffffffe000203098:	04f70063          	beq	a4,a5,ffffffe0002030d8 <vprintfmt+0xc4>
ffffffe00020309c:	f5043783          	ld	a5,-176(s0)
ffffffe0002030a0:	0007c783          	lbu	a5,0(a5)
ffffffe0002030a4:	00078713          	mv	a4,a5
ffffffe0002030a8:	07a00793          	li	a5,122
ffffffe0002030ac:	02f70663          	beq	a4,a5,ffffffe0002030d8 <vprintfmt+0xc4>
ffffffe0002030b0:	f5043783          	ld	a5,-176(s0)
ffffffe0002030b4:	0007c783          	lbu	a5,0(a5)
ffffffe0002030b8:	00078713          	mv	a4,a5
ffffffe0002030bc:	07400793          	li	a5,116
ffffffe0002030c0:	00f70c63          	beq	a4,a5,ffffffe0002030d8 <vprintfmt+0xc4>
ffffffe0002030c4:	f5043783          	ld	a5,-176(s0)
ffffffe0002030c8:	0007c783          	lbu	a5,0(a5)
ffffffe0002030cc:	00078713          	mv	a4,a5
ffffffe0002030d0:	06a00793          	li	a5,106
ffffffe0002030d4:	00f71863          	bne	a4,a5,ffffffe0002030e4 <vprintfmt+0xd0>
                // l: long, z: size_t, t: ptrdiff_t, j: intmax_t
                flags.longflag = true;
ffffffe0002030d8:	00100793          	li	a5,1
ffffffe0002030dc:	f8f400a3          	sb	a5,-127(s0)
ffffffe0002030e0:	6f40006f          	j	ffffffe0002037d4 <vprintfmt+0x7c0>
            } else if (*fmt == '+') {
ffffffe0002030e4:	f5043783          	ld	a5,-176(s0)
ffffffe0002030e8:	0007c783          	lbu	a5,0(a5)
ffffffe0002030ec:	00078713          	mv	a4,a5
ffffffe0002030f0:	02b00793          	li	a5,43
ffffffe0002030f4:	00f71863          	bne	a4,a5,ffffffe000203104 <vprintfmt+0xf0>
                flags.sign = true;
ffffffe0002030f8:	00100793          	li	a5,1
ffffffe0002030fc:	f8f402a3          	sb	a5,-123(s0)
ffffffe000203100:	6d40006f          	j	ffffffe0002037d4 <vprintfmt+0x7c0>
            } else if (*fmt == ' ') {
ffffffe000203104:	f5043783          	ld	a5,-176(s0)
ffffffe000203108:	0007c783          	lbu	a5,0(a5)
ffffffe00020310c:	00078713          	mv	a4,a5
ffffffe000203110:	02000793          	li	a5,32
ffffffe000203114:	00f71863          	bne	a4,a5,ffffffe000203124 <vprintfmt+0x110>
                flags.spaceflag = true;
ffffffe000203118:	00100793          	li	a5,1
ffffffe00020311c:	f8f40223          	sb	a5,-124(s0)
ffffffe000203120:	6b40006f          	j	ffffffe0002037d4 <vprintfmt+0x7c0>
            } else if (*fmt == '*') {
ffffffe000203124:	f5043783          	ld	a5,-176(s0)
ffffffe000203128:	0007c783          	lbu	a5,0(a5)
ffffffe00020312c:	00078713          	mv	a4,a5
ffffffe000203130:	02a00793          	li	a5,42
ffffffe000203134:	00f71e63          	bne	a4,a5,ffffffe000203150 <vprintfmt+0x13c>
                flags.width = va_arg(vl, int);
ffffffe000203138:	f4843783          	ld	a5,-184(s0)
ffffffe00020313c:	00878713          	addi	a4,a5,8
ffffffe000203140:	f4e43423          	sd	a4,-184(s0)
ffffffe000203144:	0007a783          	lw	a5,0(a5)
ffffffe000203148:	f8f42423          	sw	a5,-120(s0)
ffffffe00020314c:	6880006f          	j	ffffffe0002037d4 <vprintfmt+0x7c0>
            } else if (*fmt >= '1' && *fmt <= '9') {
ffffffe000203150:	f5043783          	ld	a5,-176(s0)
ffffffe000203154:	0007c783          	lbu	a5,0(a5)
ffffffe000203158:	00078713          	mv	a4,a5
ffffffe00020315c:	03000793          	li	a5,48
ffffffe000203160:	04e7f663          	bgeu	a5,a4,ffffffe0002031ac <vprintfmt+0x198>
ffffffe000203164:	f5043783          	ld	a5,-176(s0)
ffffffe000203168:	0007c783          	lbu	a5,0(a5)
ffffffe00020316c:	00078713          	mv	a4,a5
ffffffe000203170:	03900793          	li	a5,57
ffffffe000203174:	02e7ec63          	bltu	a5,a4,ffffffe0002031ac <vprintfmt+0x198>
                flags.width = strtol(fmt, (char **)&fmt, 10);
ffffffe000203178:	f5043783          	ld	a5,-176(s0)
ffffffe00020317c:	f5040713          	addi	a4,s0,-176
ffffffe000203180:	00a00613          	li	a2,10
ffffffe000203184:	00070593          	mv	a1,a4
ffffffe000203188:	00078513          	mv	a0,a5
ffffffe00020318c:	88dff0ef          	jal	ffffffe000202a18 <strtol>
ffffffe000203190:	00050793          	mv	a5,a0
ffffffe000203194:	0007879b          	sext.w	a5,a5
ffffffe000203198:	f8f42423          	sw	a5,-120(s0)
                fmt--;
ffffffe00020319c:	f5043783          	ld	a5,-176(s0)
ffffffe0002031a0:	fff78793          	addi	a5,a5,-1
ffffffe0002031a4:	f4f43823          	sd	a5,-176(s0)
ffffffe0002031a8:	62c0006f          	j	ffffffe0002037d4 <vprintfmt+0x7c0>
            } else if (*fmt == '.') {
ffffffe0002031ac:	f5043783          	ld	a5,-176(s0)
ffffffe0002031b0:	0007c783          	lbu	a5,0(a5)
ffffffe0002031b4:	00078713          	mv	a4,a5
ffffffe0002031b8:	02e00793          	li	a5,46
ffffffe0002031bc:	06f71863          	bne	a4,a5,ffffffe00020322c <vprintfmt+0x218>
                fmt++;
ffffffe0002031c0:	f5043783          	ld	a5,-176(s0)
ffffffe0002031c4:	00178793          	addi	a5,a5,1
ffffffe0002031c8:	f4f43823          	sd	a5,-176(s0)
                if (*fmt == '*') {
ffffffe0002031cc:	f5043783          	ld	a5,-176(s0)
ffffffe0002031d0:	0007c783          	lbu	a5,0(a5)
ffffffe0002031d4:	00078713          	mv	a4,a5
ffffffe0002031d8:	02a00793          	li	a5,42
ffffffe0002031dc:	00f71e63          	bne	a4,a5,ffffffe0002031f8 <vprintfmt+0x1e4>
                    flags.prec = va_arg(vl, int);
ffffffe0002031e0:	f4843783          	ld	a5,-184(s0)
ffffffe0002031e4:	00878713          	addi	a4,a5,8
ffffffe0002031e8:	f4e43423          	sd	a4,-184(s0)
ffffffe0002031ec:	0007a783          	lw	a5,0(a5)
ffffffe0002031f0:	f8f42623          	sw	a5,-116(s0)
ffffffe0002031f4:	5e00006f          	j	ffffffe0002037d4 <vprintfmt+0x7c0>
                } else {
                    flags.prec = strtol(fmt, (char **)&fmt, 10);
ffffffe0002031f8:	f5043783          	ld	a5,-176(s0)
ffffffe0002031fc:	f5040713          	addi	a4,s0,-176
ffffffe000203200:	00a00613          	li	a2,10
ffffffe000203204:	00070593          	mv	a1,a4
ffffffe000203208:	00078513          	mv	a0,a5
ffffffe00020320c:	80dff0ef          	jal	ffffffe000202a18 <strtol>
ffffffe000203210:	00050793          	mv	a5,a0
ffffffe000203214:	0007879b          	sext.w	a5,a5
ffffffe000203218:	f8f42623          	sw	a5,-116(s0)
                    fmt--;
ffffffe00020321c:	f5043783          	ld	a5,-176(s0)
ffffffe000203220:	fff78793          	addi	a5,a5,-1
ffffffe000203224:	f4f43823          	sd	a5,-176(s0)
ffffffe000203228:	5ac0006f          	j	ffffffe0002037d4 <vprintfmt+0x7c0>
                }
            } else if (*fmt == 'x' || *fmt == 'X' || *fmt == 'p') {
ffffffe00020322c:	f5043783          	ld	a5,-176(s0)
ffffffe000203230:	0007c783          	lbu	a5,0(a5)
ffffffe000203234:	00078713          	mv	a4,a5
ffffffe000203238:	07800793          	li	a5,120
ffffffe00020323c:	02f70663          	beq	a4,a5,ffffffe000203268 <vprintfmt+0x254>
ffffffe000203240:	f5043783          	ld	a5,-176(s0)
ffffffe000203244:	0007c783          	lbu	a5,0(a5)
ffffffe000203248:	00078713          	mv	a4,a5
ffffffe00020324c:	05800793          	li	a5,88
ffffffe000203250:	00f70c63          	beq	a4,a5,ffffffe000203268 <vprintfmt+0x254>
ffffffe000203254:	f5043783          	ld	a5,-176(s0)
ffffffe000203258:	0007c783          	lbu	a5,0(a5)
ffffffe00020325c:	00078713          	mv	a4,a5
ffffffe000203260:	07000793          	li	a5,112
ffffffe000203264:	30f71263          	bne	a4,a5,ffffffe000203568 <vprintfmt+0x554>
                bool is_long = *fmt == 'p' || flags.longflag;
ffffffe000203268:	f5043783          	ld	a5,-176(s0)
ffffffe00020326c:	0007c783          	lbu	a5,0(a5)
ffffffe000203270:	00078713          	mv	a4,a5
ffffffe000203274:	07000793          	li	a5,112
ffffffe000203278:	00f70663          	beq	a4,a5,ffffffe000203284 <vprintfmt+0x270>
ffffffe00020327c:	f8144783          	lbu	a5,-127(s0)
ffffffe000203280:	00078663          	beqz	a5,ffffffe00020328c <vprintfmt+0x278>
ffffffe000203284:	00100793          	li	a5,1
ffffffe000203288:	0080006f          	j	ffffffe000203290 <vprintfmt+0x27c>
ffffffe00020328c:	00000793          	li	a5,0
ffffffe000203290:	faf403a3          	sb	a5,-89(s0)
ffffffe000203294:	fa744783          	lbu	a5,-89(s0)
ffffffe000203298:	0017f793          	andi	a5,a5,1
ffffffe00020329c:	faf403a3          	sb	a5,-89(s0)

                unsigned long num = is_long ? va_arg(vl, unsigned long) : va_arg(vl, unsigned int);
ffffffe0002032a0:	fa744783          	lbu	a5,-89(s0)
ffffffe0002032a4:	0ff7f793          	zext.b	a5,a5
ffffffe0002032a8:	00078c63          	beqz	a5,ffffffe0002032c0 <vprintfmt+0x2ac>
ffffffe0002032ac:	f4843783          	ld	a5,-184(s0)
ffffffe0002032b0:	00878713          	addi	a4,a5,8
ffffffe0002032b4:	f4e43423          	sd	a4,-184(s0)
ffffffe0002032b8:	0007b783          	ld	a5,0(a5)
ffffffe0002032bc:	01c0006f          	j	ffffffe0002032d8 <vprintfmt+0x2c4>
ffffffe0002032c0:	f4843783          	ld	a5,-184(s0)
ffffffe0002032c4:	00878713          	addi	a4,a5,8
ffffffe0002032c8:	f4e43423          	sd	a4,-184(s0)
ffffffe0002032cc:	0007a783          	lw	a5,0(a5)
ffffffe0002032d0:	02079793          	slli	a5,a5,0x20
ffffffe0002032d4:	0207d793          	srli	a5,a5,0x20
ffffffe0002032d8:	fef43023          	sd	a5,-32(s0)

                if (flags.prec == 0 && num == 0 && *fmt != 'p') {
ffffffe0002032dc:	f8c42783          	lw	a5,-116(s0)
ffffffe0002032e0:	02079463          	bnez	a5,ffffffe000203308 <vprintfmt+0x2f4>
ffffffe0002032e4:	fe043783          	ld	a5,-32(s0)
ffffffe0002032e8:	02079063          	bnez	a5,ffffffe000203308 <vprintfmt+0x2f4>
ffffffe0002032ec:	f5043783          	ld	a5,-176(s0)
ffffffe0002032f0:	0007c783          	lbu	a5,0(a5)
ffffffe0002032f4:	00078713          	mv	a4,a5
ffffffe0002032f8:	07000793          	li	a5,112
ffffffe0002032fc:	00f70663          	beq	a4,a5,ffffffe000203308 <vprintfmt+0x2f4>
                    flags.in_format = false;
ffffffe000203300:	f8040023          	sb	zero,-128(s0)
ffffffe000203304:	4d00006f          	j	ffffffe0002037d4 <vprintfmt+0x7c0>
                    continue;
                }

                // 0x prefix for pointers, or, if # flag is set and non-zero
                bool prefix = *fmt == 'p' || (flags.sharpflag && num != 0);
ffffffe000203308:	f5043783          	ld	a5,-176(s0)
ffffffe00020330c:	0007c783          	lbu	a5,0(a5)
ffffffe000203310:	00078713          	mv	a4,a5
ffffffe000203314:	07000793          	li	a5,112
ffffffe000203318:	00f70a63          	beq	a4,a5,ffffffe00020332c <vprintfmt+0x318>
ffffffe00020331c:	f8244783          	lbu	a5,-126(s0)
ffffffe000203320:	00078a63          	beqz	a5,ffffffe000203334 <vprintfmt+0x320>
ffffffe000203324:	fe043783          	ld	a5,-32(s0)
ffffffe000203328:	00078663          	beqz	a5,ffffffe000203334 <vprintfmt+0x320>
ffffffe00020332c:	00100793          	li	a5,1
ffffffe000203330:	0080006f          	j	ffffffe000203338 <vprintfmt+0x324>
ffffffe000203334:	00000793          	li	a5,0
ffffffe000203338:	faf40323          	sb	a5,-90(s0)
ffffffe00020333c:	fa644783          	lbu	a5,-90(s0)
ffffffe000203340:	0017f793          	andi	a5,a5,1
ffffffe000203344:	faf40323          	sb	a5,-90(s0)

                int hexdigits = 0;
ffffffe000203348:	fc042e23          	sw	zero,-36(s0)
                const char *xdigits = *fmt == 'X' ? upperxdigits : lowerxdigits;
ffffffe00020334c:	f5043783          	ld	a5,-176(s0)
ffffffe000203350:	0007c783          	lbu	a5,0(a5)
ffffffe000203354:	00078713          	mv	a4,a5
ffffffe000203358:	05800793          	li	a5,88
ffffffe00020335c:	00f71863          	bne	a4,a5,ffffffe00020336c <vprintfmt+0x358>
ffffffe000203360:	00001797          	auipc	a5,0x1
ffffffe000203364:	15078793          	addi	a5,a5,336 # ffffffe0002044b0 <upperxdigits.1>
ffffffe000203368:	00c0006f          	j	ffffffe000203374 <vprintfmt+0x360>
ffffffe00020336c:	00001797          	auipc	a5,0x1
ffffffe000203370:	15c78793          	addi	a5,a5,348 # ffffffe0002044c8 <lowerxdigits.0>
ffffffe000203374:	f8f43c23          	sd	a5,-104(s0)
                char buf[2 * sizeof(unsigned long)];

                do {
                    buf[hexdigits++] = xdigits[num & 0xf];
ffffffe000203378:	fe043783          	ld	a5,-32(s0)
ffffffe00020337c:	00f7f793          	andi	a5,a5,15
ffffffe000203380:	f9843703          	ld	a4,-104(s0)
ffffffe000203384:	00f70733          	add	a4,a4,a5
ffffffe000203388:	fdc42783          	lw	a5,-36(s0)
ffffffe00020338c:	0017869b          	addiw	a3,a5,1
ffffffe000203390:	fcd42e23          	sw	a3,-36(s0)
ffffffe000203394:	00074703          	lbu	a4,0(a4)
ffffffe000203398:	ff078793          	addi	a5,a5,-16
ffffffe00020339c:	008787b3          	add	a5,a5,s0
ffffffe0002033a0:	f8e78023          	sb	a4,-128(a5)
                    num >>= 4;
ffffffe0002033a4:	fe043783          	ld	a5,-32(s0)
ffffffe0002033a8:	0047d793          	srli	a5,a5,0x4
ffffffe0002033ac:	fef43023          	sd	a5,-32(s0)
                } while (num);
ffffffe0002033b0:	fe043783          	ld	a5,-32(s0)
ffffffe0002033b4:	fc0792e3          	bnez	a5,ffffffe000203378 <vprintfmt+0x364>

                if (flags.prec == -1 && flags.zeroflag) {
ffffffe0002033b8:	f8c42783          	lw	a5,-116(s0)
ffffffe0002033bc:	00078713          	mv	a4,a5
ffffffe0002033c0:	fff00793          	li	a5,-1
ffffffe0002033c4:	02f71663          	bne	a4,a5,ffffffe0002033f0 <vprintfmt+0x3dc>
ffffffe0002033c8:	f8344783          	lbu	a5,-125(s0)
ffffffe0002033cc:	02078263          	beqz	a5,ffffffe0002033f0 <vprintfmt+0x3dc>
                    flags.prec = flags.width - 2 * prefix;
ffffffe0002033d0:	f8842703          	lw	a4,-120(s0)
ffffffe0002033d4:	fa644783          	lbu	a5,-90(s0)
ffffffe0002033d8:	0007879b          	sext.w	a5,a5
ffffffe0002033dc:	0017979b          	slliw	a5,a5,0x1
ffffffe0002033e0:	0007879b          	sext.w	a5,a5
ffffffe0002033e4:	40f707bb          	subw	a5,a4,a5
ffffffe0002033e8:	0007879b          	sext.w	a5,a5
ffffffe0002033ec:	f8f42623          	sw	a5,-116(s0)
                }

                for (int i = flags.width - 2 * prefix - __MAX(hexdigits, flags.prec); i > 0; i--) {
ffffffe0002033f0:	f8842703          	lw	a4,-120(s0)
ffffffe0002033f4:	fa644783          	lbu	a5,-90(s0)
ffffffe0002033f8:	0007879b          	sext.w	a5,a5
ffffffe0002033fc:	0017979b          	slliw	a5,a5,0x1
ffffffe000203400:	0007879b          	sext.w	a5,a5
ffffffe000203404:	40f707bb          	subw	a5,a4,a5
ffffffe000203408:	0007871b          	sext.w	a4,a5
ffffffe00020340c:	fdc42783          	lw	a5,-36(s0)
ffffffe000203410:	f8f42a23          	sw	a5,-108(s0)
ffffffe000203414:	f8c42783          	lw	a5,-116(s0)
ffffffe000203418:	f8f42823          	sw	a5,-112(s0)
ffffffe00020341c:	f9442783          	lw	a5,-108(s0)
ffffffe000203420:	00078593          	mv	a1,a5
ffffffe000203424:	f9042783          	lw	a5,-112(s0)
ffffffe000203428:	00078613          	mv	a2,a5
ffffffe00020342c:	0006069b          	sext.w	a3,a2
ffffffe000203430:	0005879b          	sext.w	a5,a1
ffffffe000203434:	00f6d463          	bge	a3,a5,ffffffe00020343c <vprintfmt+0x428>
ffffffe000203438:	00058613          	mv	a2,a1
ffffffe00020343c:	0006079b          	sext.w	a5,a2
ffffffe000203440:	40f707bb          	subw	a5,a4,a5
ffffffe000203444:	fcf42c23          	sw	a5,-40(s0)
ffffffe000203448:	0280006f          	j	ffffffe000203470 <vprintfmt+0x45c>
                    putch(' ');
ffffffe00020344c:	f5843783          	ld	a5,-168(s0)
ffffffe000203450:	02000513          	li	a0,32
ffffffe000203454:	000780e7          	jalr	a5
                    ++written;
ffffffe000203458:	fec42783          	lw	a5,-20(s0)
ffffffe00020345c:	0017879b          	addiw	a5,a5,1
ffffffe000203460:	fef42623          	sw	a5,-20(s0)
                for (int i = flags.width - 2 * prefix - __MAX(hexdigits, flags.prec); i > 0; i--) {
ffffffe000203464:	fd842783          	lw	a5,-40(s0)
ffffffe000203468:	fff7879b          	addiw	a5,a5,-1
ffffffe00020346c:	fcf42c23          	sw	a5,-40(s0)
ffffffe000203470:	fd842783          	lw	a5,-40(s0)
ffffffe000203474:	0007879b          	sext.w	a5,a5
ffffffe000203478:	fcf04ae3          	bgtz	a5,ffffffe00020344c <vprintfmt+0x438>
                }

                if (prefix) {
ffffffe00020347c:	fa644783          	lbu	a5,-90(s0)
ffffffe000203480:	0ff7f793          	zext.b	a5,a5
ffffffe000203484:	04078463          	beqz	a5,ffffffe0002034cc <vprintfmt+0x4b8>
                    putch('0');
ffffffe000203488:	f5843783          	ld	a5,-168(s0)
ffffffe00020348c:	03000513          	li	a0,48
ffffffe000203490:	000780e7          	jalr	a5
                    putch(*fmt == 'X' ? 'X' : 'x');
ffffffe000203494:	f5043783          	ld	a5,-176(s0)
ffffffe000203498:	0007c783          	lbu	a5,0(a5)
ffffffe00020349c:	00078713          	mv	a4,a5
ffffffe0002034a0:	05800793          	li	a5,88
ffffffe0002034a4:	00f71663          	bne	a4,a5,ffffffe0002034b0 <vprintfmt+0x49c>
ffffffe0002034a8:	05800793          	li	a5,88
ffffffe0002034ac:	0080006f          	j	ffffffe0002034b4 <vprintfmt+0x4a0>
ffffffe0002034b0:	07800793          	li	a5,120
ffffffe0002034b4:	f5843703          	ld	a4,-168(s0)
ffffffe0002034b8:	00078513          	mv	a0,a5
ffffffe0002034bc:	000700e7          	jalr	a4
                    written += 2;
ffffffe0002034c0:	fec42783          	lw	a5,-20(s0)
ffffffe0002034c4:	0027879b          	addiw	a5,a5,2
ffffffe0002034c8:	fef42623          	sw	a5,-20(s0)
                }

                for (int i = hexdigits; i < flags.prec; i++) {
ffffffe0002034cc:	fdc42783          	lw	a5,-36(s0)
ffffffe0002034d0:	fcf42a23          	sw	a5,-44(s0)
ffffffe0002034d4:	0280006f          	j	ffffffe0002034fc <vprintfmt+0x4e8>
                    putch('0');
ffffffe0002034d8:	f5843783          	ld	a5,-168(s0)
ffffffe0002034dc:	03000513          	li	a0,48
ffffffe0002034e0:	000780e7          	jalr	a5
                    ++written;
ffffffe0002034e4:	fec42783          	lw	a5,-20(s0)
ffffffe0002034e8:	0017879b          	addiw	a5,a5,1
ffffffe0002034ec:	fef42623          	sw	a5,-20(s0)
                for (int i = hexdigits; i < flags.prec; i++) {
ffffffe0002034f0:	fd442783          	lw	a5,-44(s0)
ffffffe0002034f4:	0017879b          	addiw	a5,a5,1
ffffffe0002034f8:	fcf42a23          	sw	a5,-44(s0)
ffffffe0002034fc:	f8c42703          	lw	a4,-116(s0)
ffffffe000203500:	fd442783          	lw	a5,-44(s0)
ffffffe000203504:	0007879b          	sext.w	a5,a5
ffffffe000203508:	fce7c8e3          	blt	a5,a4,ffffffe0002034d8 <vprintfmt+0x4c4>
                }

                for (int i = hexdigits - 1; i >= 0; i--) {
ffffffe00020350c:	fdc42783          	lw	a5,-36(s0)
ffffffe000203510:	fff7879b          	addiw	a5,a5,-1
ffffffe000203514:	fcf42823          	sw	a5,-48(s0)
ffffffe000203518:	03c0006f          	j	ffffffe000203554 <vprintfmt+0x540>
                    putch(buf[i]);
ffffffe00020351c:	fd042783          	lw	a5,-48(s0)
ffffffe000203520:	ff078793          	addi	a5,a5,-16
ffffffe000203524:	008787b3          	add	a5,a5,s0
ffffffe000203528:	f807c783          	lbu	a5,-128(a5)
ffffffe00020352c:	0007871b          	sext.w	a4,a5
ffffffe000203530:	f5843783          	ld	a5,-168(s0)
ffffffe000203534:	00070513          	mv	a0,a4
ffffffe000203538:	000780e7          	jalr	a5
                    ++written;
ffffffe00020353c:	fec42783          	lw	a5,-20(s0)
ffffffe000203540:	0017879b          	addiw	a5,a5,1
ffffffe000203544:	fef42623          	sw	a5,-20(s0)
                for (int i = hexdigits - 1; i >= 0; i--) {
ffffffe000203548:	fd042783          	lw	a5,-48(s0)
ffffffe00020354c:	fff7879b          	addiw	a5,a5,-1
ffffffe000203550:	fcf42823          	sw	a5,-48(s0)
ffffffe000203554:	fd042783          	lw	a5,-48(s0)
ffffffe000203558:	0007879b          	sext.w	a5,a5
ffffffe00020355c:	fc07d0e3          	bgez	a5,ffffffe00020351c <vprintfmt+0x508>
                }

                flags.in_format = false;
ffffffe000203560:	f8040023          	sb	zero,-128(s0)
            } else if (*fmt == 'x' || *fmt == 'X' || *fmt == 'p') {
ffffffe000203564:	2700006f          	j	ffffffe0002037d4 <vprintfmt+0x7c0>
            } else if (*fmt == 'd' || *fmt == 'i' || *fmt == 'u') {
ffffffe000203568:	f5043783          	ld	a5,-176(s0)
ffffffe00020356c:	0007c783          	lbu	a5,0(a5)
ffffffe000203570:	00078713          	mv	a4,a5
ffffffe000203574:	06400793          	li	a5,100
ffffffe000203578:	02f70663          	beq	a4,a5,ffffffe0002035a4 <vprintfmt+0x590>
ffffffe00020357c:	f5043783          	ld	a5,-176(s0)
ffffffe000203580:	0007c783          	lbu	a5,0(a5)
ffffffe000203584:	00078713          	mv	a4,a5
ffffffe000203588:	06900793          	li	a5,105
ffffffe00020358c:	00f70c63          	beq	a4,a5,ffffffe0002035a4 <vprintfmt+0x590>
ffffffe000203590:	f5043783          	ld	a5,-176(s0)
ffffffe000203594:	0007c783          	lbu	a5,0(a5)
ffffffe000203598:	00078713          	mv	a4,a5
ffffffe00020359c:	07500793          	li	a5,117
ffffffe0002035a0:	08f71063          	bne	a4,a5,ffffffe000203620 <vprintfmt+0x60c>
                long num = flags.longflag ? va_arg(vl, long) : va_arg(vl, int);
ffffffe0002035a4:	f8144783          	lbu	a5,-127(s0)
ffffffe0002035a8:	00078c63          	beqz	a5,ffffffe0002035c0 <vprintfmt+0x5ac>
ffffffe0002035ac:	f4843783          	ld	a5,-184(s0)
ffffffe0002035b0:	00878713          	addi	a4,a5,8
ffffffe0002035b4:	f4e43423          	sd	a4,-184(s0)
ffffffe0002035b8:	0007b783          	ld	a5,0(a5)
ffffffe0002035bc:	0140006f          	j	ffffffe0002035d0 <vprintfmt+0x5bc>
ffffffe0002035c0:	f4843783          	ld	a5,-184(s0)
ffffffe0002035c4:	00878713          	addi	a4,a5,8
ffffffe0002035c8:	f4e43423          	sd	a4,-184(s0)
ffffffe0002035cc:	0007a783          	lw	a5,0(a5)
ffffffe0002035d0:	faf43423          	sd	a5,-88(s0)

                written += print_dec_int(putch, num, *fmt != 'u', &flags);
ffffffe0002035d4:	fa843583          	ld	a1,-88(s0)
ffffffe0002035d8:	f5043783          	ld	a5,-176(s0)
ffffffe0002035dc:	0007c783          	lbu	a5,0(a5)
ffffffe0002035e0:	0007871b          	sext.w	a4,a5
ffffffe0002035e4:	07500793          	li	a5,117
ffffffe0002035e8:	40f707b3          	sub	a5,a4,a5
ffffffe0002035ec:	00f037b3          	snez	a5,a5
ffffffe0002035f0:	0ff7f793          	zext.b	a5,a5
ffffffe0002035f4:	f8040713          	addi	a4,s0,-128
ffffffe0002035f8:	00070693          	mv	a3,a4
ffffffe0002035fc:	00078613          	mv	a2,a5
ffffffe000203600:	f5843503          	ld	a0,-168(s0)
ffffffe000203604:	f08ff0ef          	jal	ffffffe000202d0c <print_dec_int>
ffffffe000203608:	00050793          	mv	a5,a0
ffffffe00020360c:	fec42703          	lw	a4,-20(s0)
ffffffe000203610:	00f707bb          	addw	a5,a4,a5
ffffffe000203614:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000203618:	f8040023          	sb	zero,-128(s0)
            } else if (*fmt == 'd' || *fmt == 'i' || *fmt == 'u') {
ffffffe00020361c:	1b80006f          	j	ffffffe0002037d4 <vprintfmt+0x7c0>
            } else if (*fmt == 'n') {
ffffffe000203620:	f5043783          	ld	a5,-176(s0)
ffffffe000203624:	0007c783          	lbu	a5,0(a5)
ffffffe000203628:	00078713          	mv	a4,a5
ffffffe00020362c:	06e00793          	li	a5,110
ffffffe000203630:	04f71c63          	bne	a4,a5,ffffffe000203688 <vprintfmt+0x674>
                if (flags.longflag) {
ffffffe000203634:	f8144783          	lbu	a5,-127(s0)
ffffffe000203638:	02078463          	beqz	a5,ffffffe000203660 <vprintfmt+0x64c>
                    long *n = va_arg(vl, long *);
ffffffe00020363c:	f4843783          	ld	a5,-184(s0)
ffffffe000203640:	00878713          	addi	a4,a5,8
ffffffe000203644:	f4e43423          	sd	a4,-184(s0)
ffffffe000203648:	0007b783          	ld	a5,0(a5)
ffffffe00020364c:	faf43823          	sd	a5,-80(s0)
                    *n = written;
ffffffe000203650:	fec42703          	lw	a4,-20(s0)
ffffffe000203654:	fb043783          	ld	a5,-80(s0)
ffffffe000203658:	00e7b023          	sd	a4,0(a5)
ffffffe00020365c:	0240006f          	j	ffffffe000203680 <vprintfmt+0x66c>
                } else {
                    int *n = va_arg(vl, int *);
ffffffe000203660:	f4843783          	ld	a5,-184(s0)
ffffffe000203664:	00878713          	addi	a4,a5,8
ffffffe000203668:	f4e43423          	sd	a4,-184(s0)
ffffffe00020366c:	0007b783          	ld	a5,0(a5)
ffffffe000203670:	faf43c23          	sd	a5,-72(s0)
                    *n = written;
ffffffe000203674:	fb843783          	ld	a5,-72(s0)
ffffffe000203678:	fec42703          	lw	a4,-20(s0)
ffffffe00020367c:	00e7a023          	sw	a4,0(a5)
                }
                flags.in_format = false;
ffffffe000203680:	f8040023          	sb	zero,-128(s0)
ffffffe000203684:	1500006f          	j	ffffffe0002037d4 <vprintfmt+0x7c0>
            } else if (*fmt == 's') {
ffffffe000203688:	f5043783          	ld	a5,-176(s0)
ffffffe00020368c:	0007c783          	lbu	a5,0(a5)
ffffffe000203690:	00078713          	mv	a4,a5
ffffffe000203694:	07300793          	li	a5,115
ffffffe000203698:	02f71e63          	bne	a4,a5,ffffffe0002036d4 <vprintfmt+0x6c0>
                const char *s = va_arg(vl, const char *);
ffffffe00020369c:	f4843783          	ld	a5,-184(s0)
ffffffe0002036a0:	00878713          	addi	a4,a5,8
ffffffe0002036a4:	f4e43423          	sd	a4,-184(s0)
ffffffe0002036a8:	0007b783          	ld	a5,0(a5)
ffffffe0002036ac:	fcf43023          	sd	a5,-64(s0)
                written += puts_wo_nl(putch, s);
ffffffe0002036b0:	fc043583          	ld	a1,-64(s0)
ffffffe0002036b4:	f5843503          	ld	a0,-168(s0)
ffffffe0002036b8:	dccff0ef          	jal	ffffffe000202c84 <puts_wo_nl>
ffffffe0002036bc:	00050793          	mv	a5,a0
ffffffe0002036c0:	fec42703          	lw	a4,-20(s0)
ffffffe0002036c4:	00f707bb          	addw	a5,a4,a5
ffffffe0002036c8:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe0002036cc:	f8040023          	sb	zero,-128(s0)
ffffffe0002036d0:	1040006f          	j	ffffffe0002037d4 <vprintfmt+0x7c0>
            } else if (*fmt == 'c') {
ffffffe0002036d4:	f5043783          	ld	a5,-176(s0)
ffffffe0002036d8:	0007c783          	lbu	a5,0(a5)
ffffffe0002036dc:	00078713          	mv	a4,a5
ffffffe0002036e0:	06300793          	li	a5,99
ffffffe0002036e4:	02f71e63          	bne	a4,a5,ffffffe000203720 <vprintfmt+0x70c>
                int ch = va_arg(vl, int);
ffffffe0002036e8:	f4843783          	ld	a5,-184(s0)
ffffffe0002036ec:	00878713          	addi	a4,a5,8
ffffffe0002036f0:	f4e43423          	sd	a4,-184(s0)
ffffffe0002036f4:	0007a783          	lw	a5,0(a5)
ffffffe0002036f8:	fcf42623          	sw	a5,-52(s0)
                putch(ch);
ffffffe0002036fc:	fcc42703          	lw	a4,-52(s0)
ffffffe000203700:	f5843783          	ld	a5,-168(s0)
ffffffe000203704:	00070513          	mv	a0,a4
ffffffe000203708:	000780e7          	jalr	a5
                ++written;
ffffffe00020370c:	fec42783          	lw	a5,-20(s0)
ffffffe000203710:	0017879b          	addiw	a5,a5,1
ffffffe000203714:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000203718:	f8040023          	sb	zero,-128(s0)
ffffffe00020371c:	0b80006f          	j	ffffffe0002037d4 <vprintfmt+0x7c0>
            } else if (*fmt == '%') {
ffffffe000203720:	f5043783          	ld	a5,-176(s0)
ffffffe000203724:	0007c783          	lbu	a5,0(a5)
ffffffe000203728:	00078713          	mv	a4,a5
ffffffe00020372c:	02500793          	li	a5,37
ffffffe000203730:	02f71263          	bne	a4,a5,ffffffe000203754 <vprintfmt+0x740>
                putch('%');
ffffffe000203734:	f5843783          	ld	a5,-168(s0)
ffffffe000203738:	02500513          	li	a0,37
ffffffe00020373c:	000780e7          	jalr	a5
                ++written;
ffffffe000203740:	fec42783          	lw	a5,-20(s0)
ffffffe000203744:	0017879b          	addiw	a5,a5,1
ffffffe000203748:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe00020374c:	f8040023          	sb	zero,-128(s0)
ffffffe000203750:	0840006f          	j	ffffffe0002037d4 <vprintfmt+0x7c0>
            } else {
                putch(*fmt);
ffffffe000203754:	f5043783          	ld	a5,-176(s0)
ffffffe000203758:	0007c783          	lbu	a5,0(a5)
ffffffe00020375c:	0007871b          	sext.w	a4,a5
ffffffe000203760:	f5843783          	ld	a5,-168(s0)
ffffffe000203764:	00070513          	mv	a0,a4
ffffffe000203768:	000780e7          	jalr	a5
                ++written;
ffffffe00020376c:	fec42783          	lw	a5,-20(s0)
ffffffe000203770:	0017879b          	addiw	a5,a5,1
ffffffe000203774:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000203778:	f8040023          	sb	zero,-128(s0)
ffffffe00020377c:	0580006f          	j	ffffffe0002037d4 <vprintfmt+0x7c0>
            }
        } else if (*fmt == '%') {
ffffffe000203780:	f5043783          	ld	a5,-176(s0)
ffffffe000203784:	0007c783          	lbu	a5,0(a5)
ffffffe000203788:	00078713          	mv	a4,a5
ffffffe00020378c:	02500793          	li	a5,37
ffffffe000203790:	02f71063          	bne	a4,a5,ffffffe0002037b0 <vprintfmt+0x79c>
            flags = (struct fmt_flags) {.in_format = true, .prec = -1};
ffffffe000203794:	f8043023          	sd	zero,-128(s0)
ffffffe000203798:	f8043423          	sd	zero,-120(s0)
ffffffe00020379c:	00100793          	li	a5,1
ffffffe0002037a0:	f8f40023          	sb	a5,-128(s0)
ffffffe0002037a4:	fff00793          	li	a5,-1
ffffffe0002037a8:	f8f42623          	sw	a5,-116(s0)
ffffffe0002037ac:	0280006f          	j	ffffffe0002037d4 <vprintfmt+0x7c0>
        } else {
            putch(*fmt);
ffffffe0002037b0:	f5043783          	ld	a5,-176(s0)
ffffffe0002037b4:	0007c783          	lbu	a5,0(a5)
ffffffe0002037b8:	0007871b          	sext.w	a4,a5
ffffffe0002037bc:	f5843783          	ld	a5,-168(s0)
ffffffe0002037c0:	00070513          	mv	a0,a4
ffffffe0002037c4:	000780e7          	jalr	a5
            ++written;
ffffffe0002037c8:	fec42783          	lw	a5,-20(s0)
ffffffe0002037cc:	0017879b          	addiw	a5,a5,1
ffffffe0002037d0:	fef42623          	sw	a5,-20(s0)
    for (; *fmt; fmt++) {
ffffffe0002037d4:	f5043783          	ld	a5,-176(s0)
ffffffe0002037d8:	00178793          	addi	a5,a5,1
ffffffe0002037dc:	f4f43823          	sd	a5,-176(s0)
ffffffe0002037e0:	f5043783          	ld	a5,-176(s0)
ffffffe0002037e4:	0007c783          	lbu	a5,0(a5)
ffffffe0002037e8:	84079ce3          	bnez	a5,ffffffe000203040 <vprintfmt+0x2c>
        }
    }

    return written;
ffffffe0002037ec:	fec42783          	lw	a5,-20(s0)
}
ffffffe0002037f0:	00078513          	mv	a0,a5
ffffffe0002037f4:	0b813083          	ld	ra,184(sp)
ffffffe0002037f8:	0b013403          	ld	s0,176(sp)
ffffffe0002037fc:	0c010113          	addi	sp,sp,192
ffffffe000203800:	00008067          	ret

ffffffe000203804 <printk>:

int printk(const char* s, ...) {
ffffffe000203804:	f9010113          	addi	sp,sp,-112
ffffffe000203808:	02113423          	sd	ra,40(sp)
ffffffe00020380c:	02813023          	sd	s0,32(sp)
ffffffe000203810:	03010413          	addi	s0,sp,48
ffffffe000203814:	fca43c23          	sd	a0,-40(s0)
ffffffe000203818:	00b43423          	sd	a1,8(s0)
ffffffe00020381c:	00c43823          	sd	a2,16(s0)
ffffffe000203820:	00d43c23          	sd	a3,24(s0)
ffffffe000203824:	02e43023          	sd	a4,32(s0)
ffffffe000203828:	02f43423          	sd	a5,40(s0)
ffffffe00020382c:	03043823          	sd	a6,48(s0)
ffffffe000203830:	03143c23          	sd	a7,56(s0)
    int res = 0;
ffffffe000203834:	fe042623          	sw	zero,-20(s0)
    va_list vl;
    va_start(vl, s);
ffffffe000203838:	04040793          	addi	a5,s0,64
ffffffe00020383c:	fcf43823          	sd	a5,-48(s0)
ffffffe000203840:	fd043783          	ld	a5,-48(s0)
ffffffe000203844:	fc878793          	addi	a5,a5,-56
ffffffe000203848:	fef43023          	sd	a5,-32(s0)
    res = vprintfmt(putc, s, vl);
ffffffe00020384c:	fe043783          	ld	a5,-32(s0)
ffffffe000203850:	00078613          	mv	a2,a5
ffffffe000203854:	fd843583          	ld	a1,-40(s0)
ffffffe000203858:	fffff517          	auipc	a0,0xfffff
ffffffe00020385c:	11850513          	addi	a0,a0,280 # ffffffe000202970 <putc>
ffffffe000203860:	fb4ff0ef          	jal	ffffffe000203014 <vprintfmt>
ffffffe000203864:	00050793          	mv	a5,a0
ffffffe000203868:	fef42623          	sw	a5,-20(s0)
    va_end(vl);
    return res;
ffffffe00020386c:	fec42783          	lw	a5,-20(s0)
}
ffffffe000203870:	00078513          	mv	a0,a5
ffffffe000203874:	02813083          	ld	ra,40(sp)
ffffffe000203878:	02013403          	ld	s0,32(sp)
ffffffe00020387c:	07010113          	addi	sp,sp,112
ffffffe000203880:	00008067          	ret

ffffffe000203884 <srand>:
#include "stdint.h"
#include "stdlib.h"

static uint64_t seed;

void srand(unsigned s) {
ffffffe000203884:	fe010113          	addi	sp,sp,-32
ffffffe000203888:	00813c23          	sd	s0,24(sp)
ffffffe00020388c:	02010413          	addi	s0,sp,32
ffffffe000203890:	00050793          	mv	a5,a0
ffffffe000203894:	fef42623          	sw	a5,-20(s0)
    seed = s - 1;
ffffffe000203898:	fec42783          	lw	a5,-20(s0)
ffffffe00020389c:	fff7879b          	addiw	a5,a5,-1
ffffffe0002038a0:	0007879b          	sext.w	a5,a5
ffffffe0002038a4:	02079713          	slli	a4,a5,0x20
ffffffe0002038a8:	02075713          	srli	a4,a4,0x20
ffffffe0002038ac:	00005797          	auipc	a5,0x5
ffffffe0002038b0:	77478793          	addi	a5,a5,1908 # ffffffe000209020 <seed>
ffffffe0002038b4:	00e7b023          	sd	a4,0(a5)
}
ffffffe0002038b8:	00000013          	nop
ffffffe0002038bc:	01813403          	ld	s0,24(sp)
ffffffe0002038c0:	02010113          	addi	sp,sp,32
ffffffe0002038c4:	00008067          	ret

ffffffe0002038c8 <rand>:

int rand(void) {
ffffffe0002038c8:	ff010113          	addi	sp,sp,-16
ffffffe0002038cc:	00813423          	sd	s0,8(sp)
ffffffe0002038d0:	01010413          	addi	s0,sp,16
    seed = 6364136223846793005ULL * seed + 1;
ffffffe0002038d4:	00005797          	auipc	a5,0x5
ffffffe0002038d8:	74c78793          	addi	a5,a5,1868 # ffffffe000209020 <seed>
ffffffe0002038dc:	0007b703          	ld	a4,0(a5)
ffffffe0002038e0:	00001797          	auipc	a5,0x1
ffffffe0002038e4:	c0078793          	addi	a5,a5,-1024 # ffffffe0002044e0 <lowerxdigits.0+0x18>
ffffffe0002038e8:	0007b783          	ld	a5,0(a5)
ffffffe0002038ec:	02f707b3          	mul	a5,a4,a5
ffffffe0002038f0:	00178713          	addi	a4,a5,1
ffffffe0002038f4:	00005797          	auipc	a5,0x5
ffffffe0002038f8:	72c78793          	addi	a5,a5,1836 # ffffffe000209020 <seed>
ffffffe0002038fc:	00e7b023          	sd	a4,0(a5)
    return seed >> 33;
ffffffe000203900:	00005797          	auipc	a5,0x5
ffffffe000203904:	72078793          	addi	a5,a5,1824 # ffffffe000209020 <seed>
ffffffe000203908:	0007b783          	ld	a5,0(a5)
ffffffe00020390c:	0217d793          	srli	a5,a5,0x21
ffffffe000203910:	0007879b          	sext.w	a5,a5
}
ffffffe000203914:	00078513          	mv	a0,a5
ffffffe000203918:	00813403          	ld	s0,8(sp)
ffffffe00020391c:	01010113          	addi	sp,sp,16
ffffffe000203920:	00008067          	ret

ffffffe000203924 <memset>:
#include "string.h"
#include "stdint.h"

void *memset(void *dest, int c, uint64_t n) {
ffffffe000203924:	fc010113          	addi	sp,sp,-64
ffffffe000203928:	02813c23          	sd	s0,56(sp)
ffffffe00020392c:	04010413          	addi	s0,sp,64
ffffffe000203930:	fca43c23          	sd	a0,-40(s0)
ffffffe000203934:	00058793          	mv	a5,a1
ffffffe000203938:	fcc43423          	sd	a2,-56(s0)
ffffffe00020393c:	fcf42a23          	sw	a5,-44(s0)
    char *s = (char *)dest;
ffffffe000203940:	fd843783          	ld	a5,-40(s0)
ffffffe000203944:	fef43023          	sd	a5,-32(s0)
    for (uint64_t i = 0; i < n; ++i) {
ffffffe000203948:	fe043423          	sd	zero,-24(s0)
ffffffe00020394c:	0280006f          	j	ffffffe000203974 <memset+0x50>
        s[i] = c;
ffffffe000203950:	fe043703          	ld	a4,-32(s0)
ffffffe000203954:	fe843783          	ld	a5,-24(s0)
ffffffe000203958:	00f707b3          	add	a5,a4,a5
ffffffe00020395c:	fd442703          	lw	a4,-44(s0)
ffffffe000203960:	0ff77713          	zext.b	a4,a4
ffffffe000203964:	00e78023          	sb	a4,0(a5)
    for (uint64_t i = 0; i < n; ++i) {
ffffffe000203968:	fe843783          	ld	a5,-24(s0)
ffffffe00020396c:	00178793          	addi	a5,a5,1
ffffffe000203970:	fef43423          	sd	a5,-24(s0)
ffffffe000203974:	fe843703          	ld	a4,-24(s0)
ffffffe000203978:	fc843783          	ld	a5,-56(s0)
ffffffe00020397c:	fcf76ae3          	bltu	a4,a5,ffffffe000203950 <memset+0x2c>
    }
    return dest;
ffffffe000203980:	fd843783          	ld	a5,-40(s0)
}
ffffffe000203984:	00078513          	mv	a0,a5
ffffffe000203988:	03813403          	ld	s0,56(sp)
ffffffe00020398c:	04010113          	addi	sp,sp,64
ffffffe000203990:	00008067          	ret

ffffffe000203994 <memcpy>:

void *memcpy(void *dst, const void *src, uint64_t n)
{
ffffffe000203994:	fb010113          	addi	sp,sp,-80
ffffffe000203998:	04813423          	sd	s0,72(sp)
ffffffe00020399c:	05010413          	addi	s0,sp,80
ffffffe0002039a0:	fca43423          	sd	a0,-56(s0)
ffffffe0002039a4:	fcb43023          	sd	a1,-64(s0)
ffffffe0002039a8:	fac43c23          	sd	a2,-72(s0)
    unsigned char *d = dst;
ffffffe0002039ac:	fc843783          	ld	a5,-56(s0)
ffffffe0002039b0:	fef43023          	sd	a5,-32(s0)
    const unsigned char *s = src;
ffffffe0002039b4:	fc043783          	ld	a5,-64(s0)
ffffffe0002039b8:	fcf43c23          	sd	a5,-40(s0)

    for (uint64_t i = 0; i < n; i++) {
ffffffe0002039bc:	fe043423          	sd	zero,-24(s0)
ffffffe0002039c0:	0300006f          	j	ffffffe0002039f0 <memcpy+0x5c>
        d[i] = s[i];
ffffffe0002039c4:	fd843703          	ld	a4,-40(s0)
ffffffe0002039c8:	fe843783          	ld	a5,-24(s0)
ffffffe0002039cc:	00f70733          	add	a4,a4,a5
ffffffe0002039d0:	fe043683          	ld	a3,-32(s0)
ffffffe0002039d4:	fe843783          	ld	a5,-24(s0)
ffffffe0002039d8:	00f687b3          	add	a5,a3,a5
ffffffe0002039dc:	00074703          	lbu	a4,0(a4)
ffffffe0002039e0:	00e78023          	sb	a4,0(a5)
    for (uint64_t i = 0; i < n; i++) {
ffffffe0002039e4:	fe843783          	ld	a5,-24(s0)
ffffffe0002039e8:	00178793          	addi	a5,a5,1
ffffffe0002039ec:	fef43423          	sd	a5,-24(s0)
ffffffe0002039f0:	fe843703          	ld	a4,-24(s0)
ffffffe0002039f4:	fb843783          	ld	a5,-72(s0)
ffffffe0002039f8:	fcf766e3          	bltu	a4,a5,ffffffe0002039c4 <memcpy+0x30>
    }

    return dst;
ffffffe0002039fc:	fc843783          	ld	a5,-56(s0)
}
ffffffe000203a00:	00078513          	mv	a0,a5
ffffffe000203a04:	04813403          	ld	s0,72(sp)
ffffffe000203a08:	05010113          	addi	sp,sp,80
ffffffe000203a0c:	00008067          	ret

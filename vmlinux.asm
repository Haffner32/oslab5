
../../vmlinux:     file format elf64-littleriscv


Disassembly of section .text:

ffffffe000200000 <_skernel>:

    .section .text.init
    .globl _start

_start:
    la sp, boot_stack_top
ffffffe000200000:	0000d117          	auipc	sp,0xd
ffffffe000200004:	00010113          	mv	sp,sp

    call setup_vm
ffffffe000200008:	648020ef          	jal	ffffffe000202650 <setup_vm>
    call relocate
ffffffe00020000c:	04c000ef          	jal	ffffffe000200058 <relocate>

    # Initialize physical memory and threads
    call mm_init
ffffffe000200010:	2cd000ef          	jal	ffffffe000200adc <mm_init>
    call setup_vm_final
ffffffe000200014:	6e8020ef          	jal	ffffffe0002026fc <setup_vm_final>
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
ffffffe00020004c:	5bd010ef          	jal	ffffffe000201e08 <sbi_set_timer>
    #csrr t1, sstatus
    #or t1, t1, t0
    #csrw sstatus, t1
 
    # jump to start_kernel
    call start_kernel
ffffffe000200050:	28d020ef          	jal	ffffffe000202adc <start_kernel>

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
ffffffe000200080:	0000e297          	auipc	t0,0xe
ffffffe000200084:	f8028293          	addi	t0,t0,-128 # ffffffe00020e000 <early_pgtbl>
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
ffffffe000200198:	ee513423          	sd	t0,-280(sp) # ffffffe00020cee8 <_sbss+0xee8>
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
ffffffe000200250:	1d4020ef          	jal	ffffffe000202424 <trap_handler>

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
ffffffe000200344:	00008797          	auipc	a5,0x8
ffffffe000200348:	cbc78793          	addi	a5,a5,-836 # ffffffe000208000 <TIMECLOCK>
ffffffe00020034c:	0007b783          	ld	a5,0(a5)
ffffffe000200350:	00f707b3          	add	a5,a4,a5
ffffffe000200354:	fef43423          	sd	a5,-24(s0)

    sbi_set_timer(next);
ffffffe000200358:	fe843503          	ld	a0,-24(s0)
ffffffe00020035c:	2ad010ef          	jal	ffffffe000201e08 <sbi_set_timer>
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
ffffffe000200458:	0000d797          	auipc	a5,0xd
ffffffe00020045c:	be878793          	addi	a5,a5,-1048 # ffffffe00020d040 <buddy>
ffffffe000200460:	fe843703          	ld	a4,-24(s0)
ffffffe000200464:	00e7b023          	sd	a4,0(a5)
    buddy.bitmap = free_page_start;
ffffffe000200468:	00008797          	auipc	a5,0x8
ffffffe00020046c:	ba078793          	addi	a5,a5,-1120 # ffffffe000208008 <free_page_start>
ffffffe000200470:	0007b703          	ld	a4,0(a5)
ffffffe000200474:	0000d797          	auipc	a5,0xd
ffffffe000200478:	bcc78793          	addi	a5,a5,-1076 # ffffffe00020d040 <buddy>
ffffffe00020047c:	00e7b423          	sd	a4,8(a5)
    free_page_start += 2 * buddy.size * sizeof(*buddy.bitmap);
ffffffe000200480:	00008797          	auipc	a5,0x8
ffffffe000200484:	b8878793          	addi	a5,a5,-1144 # ffffffe000208008 <free_page_start>
ffffffe000200488:	0007b703          	ld	a4,0(a5)
ffffffe00020048c:	0000d797          	auipc	a5,0xd
ffffffe000200490:	bb478793          	addi	a5,a5,-1100 # ffffffe00020d040 <buddy>
ffffffe000200494:	0007b783          	ld	a5,0(a5)
ffffffe000200498:	00479793          	slli	a5,a5,0x4
ffffffe00020049c:	00f70733          	add	a4,a4,a5
ffffffe0002004a0:	00008797          	auipc	a5,0x8
ffffffe0002004a4:	b6878793          	addi	a5,a5,-1176 # ffffffe000208008 <free_page_start>
ffffffe0002004a8:	00e7b023          	sd	a4,0(a5)
    memset(buddy.bitmap, 0, 2 * buddy.size * sizeof(*buddy.bitmap));
ffffffe0002004ac:	0000d797          	auipc	a5,0xd
ffffffe0002004b0:	b9478793          	addi	a5,a5,-1132 # ffffffe00020d040 <buddy>
ffffffe0002004b4:	0087b703          	ld	a4,8(a5)
ffffffe0002004b8:	0000d797          	auipc	a5,0xd
ffffffe0002004bc:	b8878793          	addi	a5,a5,-1144 # ffffffe00020d040 <buddy>
ffffffe0002004c0:	0007b783          	ld	a5,0(a5)
ffffffe0002004c4:	00479793          	slli	a5,a5,0x4
ffffffe0002004c8:	00078613          	mv	a2,a5
ffffffe0002004cc:	00000593          	li	a1,0
ffffffe0002004d0:	00070513          	mv	a0,a4
ffffffe0002004d4:	654030ef          	jal	ffffffe000203b28 <memset>

    uint64_t node_size = buddy.size * 2;
ffffffe0002004d8:	0000d797          	auipc	a5,0xd
ffffffe0002004dc:	b6878793          	addi	a5,a5,-1176 # ffffffe00020d040 <buddy>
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
ffffffe000200514:	0000d797          	auipc	a5,0xd
ffffffe000200518:	b2c78793          	addi	a5,a5,-1236 # ffffffe00020d040 <buddy>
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
ffffffe000200540:	0000d797          	auipc	a5,0xd
ffffffe000200544:	b0078793          	addi	a5,a5,-1280 # ffffffe00020d040 <buddy>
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
ffffffe00020058c:	00008797          	auipc	a5,0x8
ffffffe000200590:	a7c78793          	addi	a5,a5,-1412 # ffffffe000208008 <free_page_start>
ffffffe000200594:	0007b783          	ld	a5,0(a5)
ffffffe000200598:	00078693          	mv	a3,a5
ffffffe00020059c:	04100793          	li	a5,65
ffffffe0002005a0:	01f79793          	slli	a5,a5,0x1f
ffffffe0002005a4:	00f687b3          	add	a5,a3,a5
ffffffe0002005a8:	faf76ee3          	bltu	a4,a5,ffffffe000200564 <buddy_init+0x144>
    }

    printk("...buddy_init done!\n");
ffffffe0002005ac:	00006517          	auipc	a0,0x6
ffffffe0002005b0:	a5450513          	addi	a0,a0,-1452 # ffffffe000206000 <_srodata>
ffffffe0002005b4:	454030ef          	jal	ffffffe000203a08 <printk>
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
ffffffe0002005e8:	0000d797          	auipc	a5,0xd
ffffffe0002005ec:	a5878793          	addi	a5,a5,-1448 # ffffffe00020d040 <buddy>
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
ffffffe000200630:	0000d797          	auipc	a5,0xd
ffffffe000200634:	a1078793          	addi	a5,a5,-1520 # ffffffe00020d040 <buddy>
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
ffffffe000200658:	0000d797          	auipc	a5,0xd
ffffffe00020065c:	9e878793          	addi	a5,a5,-1560 # ffffffe00020d040 <buddy>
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
ffffffe00020069c:	0000d797          	auipc	a5,0xd
ffffffe0002006a0:	9a478793          	addi	a5,a5,-1628 # ffffffe00020d040 <buddy>
ffffffe0002006a4:	0087b703          	ld	a4,8(a5)
ffffffe0002006a8:	fe043783          	ld	a5,-32(s0)
ffffffe0002006ac:	00479793          	slli	a5,a5,0x4
ffffffe0002006b0:	00878793          	addi	a5,a5,8
ffffffe0002006b4:	00f707b3          	add	a5,a4,a5
ffffffe0002006b8:	0007b783          	ld	a5,0(a5)
ffffffe0002006bc:	fcf43c23          	sd	a5,-40(s0)
        right_longest = buddy.bitmap[RIGHT_LEAF(index)];
ffffffe0002006c0:	0000d797          	auipc	a5,0xd
ffffffe0002006c4:	98078793          	addi	a5,a5,-1664 # ffffffe00020d040 <buddy>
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
ffffffe0002006f8:	0000d797          	auipc	a5,0xd
ffffffe0002006fc:	94878793          	addi	a5,a5,-1720 # ffffffe00020d040 <buddy>
ffffffe000200700:	0087b703          	ld	a4,8(a5)
ffffffe000200704:	fe043783          	ld	a5,-32(s0)
ffffffe000200708:	00379793          	slli	a5,a5,0x3
ffffffe00020070c:	00f707b3          	add	a5,a4,a5
ffffffe000200710:	fe843703          	ld	a4,-24(s0)
ffffffe000200714:	00e7b023          	sd	a4,0(a5)
ffffffe000200718:	0300006f          	j	ffffffe000200748 <buddy_free+0x17c>
        else
            buddy.bitmap[index] = MAX(left_longest, right_longest);
ffffffe00020071c:	0000d797          	auipc	a5,0xd
ffffffe000200720:	92478793          	addi	a5,a5,-1756 # ffffffe00020d040 <buddy>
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
ffffffe0002007b4:	0000d797          	auipc	a5,0xd
ffffffe0002007b8:	88c78793          	addi	a5,a5,-1908 # ffffffe00020d040 <buddy>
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
ffffffe0002007e0:	0000d797          	auipc	a5,0xd
ffffffe0002007e4:	86078793          	addi	a5,a5,-1952 # ffffffe00020d040 <buddy>
ffffffe0002007e8:	0007b783          	ld	a5,0(a5)
ffffffe0002007ec:	fef43023          	sd	a5,-32(s0)
ffffffe0002007f0:	05c0006f          	j	ffffffe00020084c <buddy_alloc+0xe8>
        if (buddy.bitmap[LEFT_LEAF(index)] >= nrpages)
ffffffe0002007f4:	0000d797          	auipc	a5,0xd
ffffffe0002007f8:	84c78793          	addi	a5,a5,-1972 # ffffffe00020d040 <buddy>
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
ffffffe000200858:	0000c797          	auipc	a5,0xc
ffffffe00020085c:	7e878793          	addi	a5,a5,2024 # ffffffe00020d040 <buddy>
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
ffffffe000200884:	0000c797          	auipc	a5,0xc
ffffffe000200888:	7bc78793          	addi	a5,a5,1980 # ffffffe00020d040 <buddy>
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
ffffffe0002008b0:	0000c797          	auipc	a5,0xc
ffffffe0002008b4:	79078793          	addi	a5,a5,1936 # ffffffe00020d040 <buddy>
ffffffe0002008b8:	0087b703          	ld	a4,8(a5)
ffffffe0002008bc:	fe843783          	ld	a5,-24(s0)
ffffffe0002008c0:	00178793          	addi	a5,a5,1
ffffffe0002008c4:	00479793          	slli	a5,a5,0x4
ffffffe0002008c8:	00f707b3          	add	a5,a4,a5
ffffffe0002008cc:	0007b603          	ld	a2,0(a5)
ffffffe0002008d0:	0000c797          	auipc	a5,0xc
ffffffe0002008d4:	77078793          	addi	a5,a5,1904 # ffffffe00020d040 <buddy>
ffffffe0002008d8:	0087b703          	ld	a4,8(a5)
ffffffe0002008dc:	fe843783          	ld	a5,-24(s0)
ffffffe0002008e0:	00479793          	slli	a5,a5,0x4
ffffffe0002008e4:	00878793          	addi	a5,a5,8
ffffffe0002008e8:	00f707b3          	add	a5,a4,a5
ffffffe0002008ec:	0007b703          	ld	a4,0(a5)
        buddy.bitmap[index] = 
ffffffe0002008f0:	0000c797          	auipc	a5,0xc
ffffffe0002008f4:	75078793          	addi	a5,a5,1872 # ffffffe00020d040 <buddy>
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
ffffffe000200af0:	00005517          	auipc	a0,0x5
ffffffe000200af4:	52850513          	addi	a0,a0,1320 # ffffffe000206018 <_srodata+0x18>
ffffffe000200af8:	711020ef          	jal	ffffffe000203a08 <printk>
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
ffffffe000200b68:	0000c797          	auipc	a5,0xc
ffffffe000200b6c:	4a078793          	addi	a5,a5,1184 # ffffffe00020d008 <idle>
ffffffe000200b70:	0007b783          	ld	a5,0(a5)
ffffffe000200b74:	fef43023          	sd	a5,-32(s0)

        //Find the task with the largest counter
         for (int i = 1; i < nr_tasks; i++) {
ffffffe000200b78:	00100793          	li	a5,1
ffffffe000200b7c:	fcf42e23          	sw	a5,-36(s0)
ffffffe000200b80:	0900006f          	j	ffffffe000200c10 <schedule+0xbc>
             if (task[i]->state == TASK_RUNNING &&
ffffffe000200b84:	0000c717          	auipc	a4,0xc
ffffffe000200b88:	4cc70713          	addi	a4,a4,1228 # ffffffe00020d050 <task>
ffffffe000200b8c:	fdc42783          	lw	a5,-36(s0)
ffffffe000200b90:	00379793          	slli	a5,a5,0x3
ffffffe000200b94:	00f707b3          	add	a5,a4,a5
ffffffe000200b98:	0007b783          	ld	a5,0(a5)
ffffffe000200b9c:	0007b783          	ld	a5,0(a5)
ffffffe000200ba0:	06079263          	bnez	a5,ffffffe000200c04 <schedule+0xb0>
                 task[i]->counter > max_counter) {
ffffffe000200ba4:	0000c717          	auipc	a4,0xc
ffffffe000200ba8:	4ac70713          	addi	a4,a4,1196 # ffffffe00020d050 <task>
ffffffe000200bac:	fdc42783          	lw	a5,-36(s0)
ffffffe000200bb0:	00379793          	slli	a5,a5,0x3
ffffffe000200bb4:	00f707b3          	add	a5,a4,a5
ffffffe000200bb8:	0007b783          	ld	a5,0(a5)
ffffffe000200bbc:	0087b783          	ld	a5,8(a5)
             if (task[i]->state == TASK_RUNNING &&
ffffffe000200bc0:	fe843703          	ld	a4,-24(s0)
ffffffe000200bc4:	04f77063          	bgeu	a4,a5,ffffffe000200c04 <schedule+0xb0>
                 max_counter = task[i]->counter;
ffffffe000200bc8:	0000c717          	auipc	a4,0xc
ffffffe000200bcc:	48870713          	addi	a4,a4,1160 # ffffffe00020d050 <task>
ffffffe000200bd0:	fdc42783          	lw	a5,-36(s0)
ffffffe000200bd4:	00379793          	slli	a5,a5,0x3
ffffffe000200bd8:	00f707b3          	add	a5,a4,a5
ffffffe000200bdc:	0007b783          	ld	a5,0(a5)
ffffffe000200be0:	0087b783          	ld	a5,8(a5)
ffffffe000200be4:	fef43423          	sd	a5,-24(s0)
                 next = task[i];
ffffffe000200be8:	0000c717          	auipc	a4,0xc
ffffffe000200bec:	46870713          	addi	a4,a4,1128 # ffffffe00020d050 <task>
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
ffffffe000200c14:	0000c797          	auipc	a5,0xc
ffffffe000200c18:	40478793          	addi	a5,a5,1028 # ffffffe00020d018 <nr_tasks>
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
ffffffe000200c44:	0000c717          	auipc	a4,0xc
ffffffe000200c48:	40c70713          	addi	a4,a4,1036 # ffffffe00020d050 <task>
ffffffe000200c4c:	fd842783          	lw	a5,-40(s0)
ffffffe000200c50:	00379793          	slli	a5,a5,0x3
ffffffe000200c54:	00f707b3          	add	a5,a4,a5
ffffffe000200c58:	0007b783          	ld	a5,0(a5)
ffffffe000200c5c:	0007b783          	ld	a5,0(a5)
ffffffe000200c60:	02079e63          	bnez	a5,ffffffe000200c9c <schedule+0x148>
                 task[i]->counter = task[i]->priority;
ffffffe000200c64:	0000c717          	auipc	a4,0xc
ffffffe000200c68:	3ec70713          	addi	a4,a4,1004 # ffffffe00020d050 <task>
ffffffe000200c6c:	fd842783          	lw	a5,-40(s0)
ffffffe000200c70:	00379793          	slli	a5,a5,0x3
ffffffe000200c74:	00f707b3          	add	a5,a4,a5
ffffffe000200c78:	0007b703          	ld	a4,0(a5)
ffffffe000200c7c:	0000c697          	auipc	a3,0xc
ffffffe000200c80:	3d468693          	addi	a3,a3,980 # ffffffe00020d050 <task>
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
ffffffe000200cac:	0000c797          	auipc	a5,0xc
ffffffe000200cb0:	36c78793          	addi	a5,a5,876 # ffffffe00020d018 <nr_tasks>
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
ffffffe000200ce0:	0000c797          	auipc	a5,0xc
ffffffe000200ce4:	33078793          	addi	a5,a5,816 # ffffffe00020d010 <current>
ffffffe000200ce8:	0007b703          	ld	a4,0(a5)
ffffffe000200cec:	0000c797          	auipc	a5,0xc
ffffffe000200cf0:	31c78793          	addi	a5,a5,796 # ffffffe00020d008 <idle>
ffffffe000200cf4:	0007b783          	ld	a5,0(a5)
ffffffe000200cf8:	00f70c63          	beq	a4,a5,ffffffe000200d10 <do_timer+0x40>
ffffffe000200cfc:	0000c797          	auipc	a5,0xc
ffffffe000200d00:	31478793          	addi	a5,a5,788 # ffffffe00020d010 <current>
ffffffe000200d04:	0007b783          	ld	a5,0(a5)
ffffffe000200d08:	0087b783          	ld	a5,8(a5)
ffffffe000200d0c:	00079663          	bnez	a5,ffffffe000200d18 <do_timer+0x48>
        schedule();
ffffffe000200d10:	e45ff0ef          	jal	ffffffe000200b54 <schedule>
        return;
ffffffe000200d14:	0340006f          	j	ffffffe000200d48 <do_timer+0x78>
    }

    current->counter--;
ffffffe000200d18:	0000c797          	auipc	a5,0xc
ffffffe000200d1c:	2f878793          	addi	a5,a5,760 # ffffffe00020d010 <current>
ffffffe000200d20:	0007b783          	ld	a5,0(a5)
ffffffe000200d24:	0087b703          	ld	a4,8(a5)
ffffffe000200d28:	fff70713          	addi	a4,a4,-1
ffffffe000200d2c:	00e7b423          	sd	a4,8(a5)

    if (current->counter == 0) {
ffffffe000200d30:	0000c797          	auipc	a5,0xc
ffffffe000200d34:	2e078793          	addi	a5,a5,736 # ffffffe00020d010 <current>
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
ffffffe000200d70:	0000c797          	auipc	a5,0xc
ffffffe000200d74:	2a078793          	addi	a5,a5,672 # ffffffe00020d010 <current>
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
ffffffe000200da4:	00005517          	auipc	a0,0x5
ffffffe000200da8:	28c50513          	addi	a0,a0,652 # ffffffe000206030 <_srodata+0x30>
ffffffe000200dac:	45d020ef          	jal	ffffffe000203a08 <printk>
           next->pid, next->priority, next->counter);

    struct task_struct *prev = current;
ffffffe000200db0:	0000c797          	auipc	a5,0xc
ffffffe000200db4:	26078793          	addi	a5,a5,608 # ffffffe00020d010 <current>
ffffffe000200db8:	0007b783          	ld	a5,0(a5)
ffffffe000200dbc:	fcf43c23          	sd	a5,-40(s0)
    current = next;
ffffffe000200dc0:	0000c797          	auipc	a5,0xc
ffffffe000200dc4:	25078793          	addi	a5,a5,592 # ffffffe00020d010 <current>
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
ffffffe000200e08:	00005517          	auipc	a0,0x5
ffffffe000200e0c:	26050513          	addi	a0,a0,608 # ffffffe000206068 <_srodata+0x68>
ffffffe000200e10:	3f9020ef          	jal	ffffffe000203a08 <printk>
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
ffffffe000200e48:	441020ef          	jal	ffffffe000203a88 <srand>
    idle = (struct task_struct *) kalloc();
ffffffe000200e4c:	bb9ff0ef          	jal	ffffffe000200a04 <kalloc>
ffffffe000200e50:	00050713          	mv	a4,a0
ffffffe000200e54:	0000c797          	auipc	a5,0xc
ffffffe000200e58:	1b478793          	addi	a5,a5,436 # ffffffe00020d008 <idle>
ffffffe000200e5c:	00e7b023          	sd	a4,0(a5)
    if (idle == 0) {
ffffffe000200e60:	0000c797          	auipc	a5,0xc
ffffffe000200e64:	1a878793          	addi	a5,a5,424 # ffffffe00020d008 <idle>
ffffffe000200e68:	0007b783          	ld	a5,0(a5)
ffffffe000200e6c:	00079a63          	bnez	a5,ffffffe000200e80 <task_init+0x50>
        printk("task_init: failed to allocate idle task\n");
ffffffe000200e70:	00005517          	auipc	a0,0x5
ffffffe000200e74:	21850513          	addi	a0,a0,536 # ffffffe000206088 <_srodata+0x88>
ffffffe000200e78:	391020ef          	jal	ffffffe000203a08 <printk>
        return;
ffffffe000200e7c:	5740006f          	j	ffffffe0002013f0 <task_init+0x5c0>
    }
    idle->state = TASK_RUNNING;
ffffffe000200e80:	0000c797          	auipc	a5,0xc
ffffffe000200e84:	18878793          	addi	a5,a5,392 # ffffffe00020d008 <idle>
ffffffe000200e88:	0007b783          	ld	a5,0(a5)
ffffffe000200e8c:	0007b023          	sd	zero,0(a5)
    idle->counter = 0;
ffffffe000200e90:	0000c797          	auipc	a5,0xc
ffffffe000200e94:	17878793          	addi	a5,a5,376 # ffffffe00020d008 <idle>
ffffffe000200e98:	0007b783          	ld	a5,0(a5)
ffffffe000200e9c:	0007b423          	sd	zero,8(a5)
    idle->priority = 0;
ffffffe000200ea0:	0000c797          	auipc	a5,0xc
ffffffe000200ea4:	16878793          	addi	a5,a5,360 # ffffffe00020d008 <idle>
ffffffe000200ea8:	0007b783          	ld	a5,0(a5)
ffffffe000200eac:	0007b823          	sd	zero,16(a5)
    idle->pid = 0;
ffffffe000200eb0:	0000c797          	auipc	a5,0xc
ffffffe000200eb4:	15878793          	addi	a5,a5,344 # ffffffe00020d008 <idle>
ffffffe000200eb8:	0007b783          	ld	a5,0(a5)
ffffffe000200ebc:	0007bc23          	sd	zero,24(a5)
    idle->pgd = swapper_pg_dir;
ffffffe000200ec0:	0000c797          	auipc	a5,0xc
ffffffe000200ec4:	14878793          	addi	a5,a5,328 # ffffffe00020d008 <idle>
ffffffe000200ec8:	0007b783          	ld	a5,0(a5)
ffffffe000200ecc:	0000e717          	auipc	a4,0xe
ffffffe000200ed0:	13470713          	addi	a4,a4,308 # ffffffe00020f000 <swapper_pg_dir>
ffffffe000200ed4:	0ae7b423          	sd	a4,168(a5)

    current = idle;
ffffffe000200ed8:	0000c797          	auipc	a5,0xc
ffffffe000200edc:	13078793          	addi	a5,a5,304 # ffffffe00020d008 <idle>
ffffffe000200ee0:	0007b703          	ld	a4,0(a5)
ffffffe000200ee4:	0000c797          	auipc	a5,0xc
ffffffe000200ee8:	12c78793          	addi	a5,a5,300 # ffffffe00020d010 <current>
ffffffe000200eec:	00e7b023          	sd	a4,0(a5)
    task[0] = idle;	
ffffffe000200ef0:	0000c797          	auipc	a5,0xc
ffffffe000200ef4:	11878793          	addi	a5,a5,280 # ffffffe00020d008 <idle>
ffffffe000200ef8:	0007b703          	ld	a4,0(a5)
ffffffe000200efc:	0000c797          	auipc	a5,0xc
ffffffe000200f00:	15478793          	addi	a5,a5,340 # ffffffe00020d050 <task>
ffffffe000200f04:	00e7b023          	sd	a4,0(a5)

    //_sramdisk now points to the ELF file, rather than a raw executable.
    Elf64_Ehdr *ehdr = (Elf64_Ehdr *)_sramdisk;
ffffffe000200f08:	00008797          	auipc	a5,0x8
ffffffe000200f0c:	0f878793          	addi	a5,a5,248 # ffffffe000209000 <_sramdisk>
ffffffe000200f10:	fcf43423          	sd	a5,-56(s0)
    Elf64_Phdr *phdrs =
	(Elf64_Phdr *)(_sramdisk + ehdr->e_phoff);
ffffffe000200f14:	fc843783          	ld	a5,-56(s0)
ffffffe000200f18:	0207b703          	ld	a4,32(a5)
    Elf64_Phdr *phdrs =
ffffffe000200f1c:	00008797          	auipc	a5,0x8
ffffffe000200f20:	0e478793          	addi	a5,a5,228 # ffffffe000209000 <_sramdisk>
ffffffe000200f24:	00f707b3          	add	a5,a4,a5
ffffffe000200f28:	fcf43023          	sd	a5,-64(s0)

    nr_tasks = 2;
ffffffe000200f2c:	0000c797          	auipc	a5,0xc
ffffffe000200f30:	0ec78793          	addi	a5,a5,236 # ffffffe00020d018 <nr_tasks>
ffffffe000200f34:	00200713          	li	a4,2
ffffffe000200f38:	00e7b023          	sd	a4,0(a5)
    for (int i = 1; i < nr_tasks; i++) {
ffffffe000200f3c:	00100793          	li	a5,1
ffffffe000200f40:	fcf42e23          	sw	a5,-36(s0)
ffffffe000200f44:	48c0006f          	j	ffffffe0002013d0 <task_init+0x5a0>
         task[i] = (struct task_struct *)kalloc();
ffffffe000200f48:	abdff0ef          	jal	ffffffe000200a04 <kalloc>
ffffffe000200f4c:	00050693          	mv	a3,a0
ffffffe000200f50:	0000c717          	auipc	a4,0xc
ffffffe000200f54:	10070713          	addi	a4,a4,256 # ffffffe00020d050 <task>
ffffffe000200f58:	fdc42783          	lw	a5,-36(s0)
ffffffe000200f5c:	00379793          	slli	a5,a5,0x3
ffffffe000200f60:	00f707b3          	add	a5,a4,a5
ffffffe000200f64:	00d7b023          	sd	a3,0(a5)
         if (task[i] == 0) {
ffffffe000200f68:	0000c717          	auipc	a4,0xc
ffffffe000200f6c:	0e870713          	addi	a4,a4,232 # ffffffe00020d050 <task>
ffffffe000200f70:	fdc42783          	lw	a5,-36(s0)
ffffffe000200f74:	00379793          	slli	a5,a5,0x3
ffffffe000200f78:	00f707b3          	add	a5,a4,a5
ffffffe000200f7c:	0007b783          	ld	a5,0(a5)
ffffffe000200f80:	00079a63          	bnez	a5,ffffffe000200f94 <task_init+0x164>
            printk("task_init: failed to allocate task\n");
ffffffe000200f84:	00005517          	auipc	a0,0x5
ffffffe000200f88:	13450513          	addi	a0,a0,308 # ffffffe0002060b8 <_srodata+0xb8>
ffffffe000200f8c:	27d020ef          	jal	ffffffe000203a08 <printk>
            return;
ffffffe000200f90:	4600006f          	j	ffffffe0002013f0 <task_init+0x5c0>
         }

	task[i]->files = file_init();
ffffffe000200f94:	0000c717          	auipc	a4,0xc
ffffffe000200f98:	0bc70713          	addi	a4,a4,188 # ffffffe00020d050 <task>
ffffffe000200f9c:	fdc42783          	lw	a5,-36(s0)
ffffffe000200fa0:	00379793          	slli	a5,a5,0x3
ffffffe000200fa4:	00f707b3          	add	a5,a4,a5
ffffffe000200fa8:	0007b483          	ld	s1,0(a5)
ffffffe000200fac:	208030ef          	jal	ffffffe0002041b4 <file_init>
ffffffe000200fb0:	00050793          	mv	a5,a0
ffffffe000200fb4:	0af4bc23          	sd	a5,184(s1)
	if (task[i]->files == NULL) {
ffffffe000200fb8:	0000c717          	auipc	a4,0xc
ffffffe000200fbc:	09870713          	addi	a4,a4,152 # ffffffe00020d050 <task>
ffffffe000200fc0:	fdc42783          	lw	a5,-36(s0)
ffffffe000200fc4:	00379793          	slli	a5,a5,0x3
ffffffe000200fc8:	00f707b3          	add	a5,a4,a5
ffffffe000200fcc:	0007b783          	ld	a5,0(a5)
ffffffe000200fd0:	0b87b783          	ld	a5,184(a5)
ffffffe000200fd4:	00079a63          	bnez	a5,ffffffe000200fe8 <task_init+0x1b8>
    		printk("task_init: failed to allocate file table\n");
ffffffe000200fd8:	00005517          	auipc	a0,0x5
ffffffe000200fdc:	10850513          	addi	a0,a0,264 # ffffffe0002060e0 <_srodata+0xe0>
ffffffe000200fe0:	229020ef          	jal	ffffffe000203a08 <printk>
    		return;
ffffffe000200fe4:	40c0006f          	j	ffffffe0002013f0 <task_init+0x5c0>
	}

        task[i]->mm.mmap = NULL;
ffffffe000200fe8:	0000c717          	auipc	a4,0xc
ffffffe000200fec:	06870713          	addi	a4,a4,104 # ffffffe00020d050 <task>
ffffffe000200ff0:	fdc42783          	lw	a5,-36(s0)
ffffffe000200ff4:	00379793          	slli	a5,a5,0x3
ffffffe000200ff8:	00f707b3          	add	a5,a4,a5
ffffffe000200ffc:	0007b783          	ld	a5,0(a5)
ffffffe000201000:	0a07b823          	sd	zero,176(a5)
	task[i]->pgd = (uint64_t *)alloc_page();
ffffffe000201004:	0000c717          	auipc	a4,0xc
ffffffe000201008:	04c70713          	addi	a4,a4,76 # ffffffe00020d050 <task>
ffffffe00020100c:	fdc42783          	lw	a5,-36(s0)
ffffffe000201010:	00379793          	slli	a5,a5,0x3
ffffffe000201014:	00f707b3          	add	a5,a4,a5
ffffffe000201018:	0007b483          	ld	s1,0(a5)
ffffffe00020101c:	975ff0ef          	jal	ffffffe000200990 <alloc_page>
ffffffe000201020:	00050793          	mv	a5,a0
ffffffe000201024:	0af4b423          	sd	a5,168(s1)

	if (task[i]->pgd == NULL) {
ffffffe000201028:	0000c717          	auipc	a4,0xc
ffffffe00020102c:	02870713          	addi	a4,a4,40 # ffffffe00020d050 <task>
ffffffe000201030:	fdc42783          	lw	a5,-36(s0)
ffffffe000201034:	00379793          	slli	a5,a5,0x3
ffffffe000201038:	00f707b3          	add	a5,a4,a5
ffffffe00020103c:	0007b783          	ld	a5,0(a5)
ffffffe000201040:	0a87b783          	ld	a5,168(a5)
ffffffe000201044:	02079063          	bnez	a5,ffffffe000201064 <task_init+0x234>
    		printk("alloc_page failed for task %d\n", i);
ffffffe000201048:	fdc42783          	lw	a5,-36(s0)
ffffffe00020104c:	00078593          	mv	a1,a5
ffffffe000201050:	00005517          	auipc	a0,0x5
ffffffe000201054:	0c050513          	addi	a0,a0,192 # ffffffe000206110 <_srodata+0x110>
ffffffe000201058:	1b1020ef          	jal	ffffffe000203a08 <printk>
    		while (1) { }
ffffffe00020105c:	00000013          	nop
ffffffe000201060:	ffdff06f          	j	ffffffe00020105c <task_init+0x22c>
	}

	printk("copy pgd: dst=%lx src=%lx len=%lx\n",
       		(uint64_t)task[i]->pgd,
ffffffe000201064:	0000c717          	auipc	a4,0xc
ffffffe000201068:	fec70713          	addi	a4,a4,-20 # ffffffe00020d050 <task>
ffffffe00020106c:	fdc42783          	lw	a5,-36(s0)
ffffffe000201070:	00379793          	slli	a5,a5,0x3
ffffffe000201074:	00f707b3          	add	a5,a4,a5
ffffffe000201078:	0007b783          	ld	a5,0(a5)
ffffffe00020107c:	0a87b783          	ld	a5,168(a5)
	printk("copy pgd: dst=%lx src=%lx len=%lx\n",
ffffffe000201080:	00078713          	mv	a4,a5
ffffffe000201084:	0000e797          	auipc	a5,0xe
ffffffe000201088:	f7c78793          	addi	a5,a5,-132 # ffffffe00020f000 <swapper_pg_dir>
ffffffe00020108c:	000016b7          	lui	a3,0x1
ffffffe000201090:	00078613          	mv	a2,a5
ffffffe000201094:	00070593          	mv	a1,a4
ffffffe000201098:	00005517          	auipc	a0,0x5
ffffffe00020109c:	09850513          	addi	a0,a0,152 # ffffffe000206130 <_srodata+0x130>
ffffffe0002010a0:	169020ef          	jal	ffffffe000203a08 <printk>
       		(uint64_t)swapper_pg_dir,
       		(uint64_t)PGSIZE);
         memcpy(task[i]->pgd, swapper_pg_dir, PGSIZE);
ffffffe0002010a4:	0000c717          	auipc	a4,0xc
ffffffe0002010a8:	fac70713          	addi	a4,a4,-84 # ffffffe00020d050 <task>
ffffffe0002010ac:	fdc42783          	lw	a5,-36(s0)
ffffffe0002010b0:	00379793          	slli	a5,a5,0x3
ffffffe0002010b4:	00f707b3          	add	a5,a4,a5
ffffffe0002010b8:	0007b783          	ld	a5,0(a5)
ffffffe0002010bc:	0a87b783          	ld	a5,168(a5)
ffffffe0002010c0:	00001637          	lui	a2,0x1
ffffffe0002010c4:	0000e597          	auipc	a1,0xe
ffffffe0002010c8:	f3c58593          	addi	a1,a1,-196 # ffffffe00020f000 <swapper_pg_dir>
ffffffe0002010cc:	00078513          	mv	a0,a5
ffffffe0002010d0:	2c9020ef          	jal	ffffffe000203b98 <memcpy>

         task[i]->state = TASK_RUNNING;
ffffffe0002010d4:	0000c717          	auipc	a4,0xc
ffffffe0002010d8:	f7c70713          	addi	a4,a4,-132 # ffffffe00020d050 <task>
ffffffe0002010dc:	fdc42783          	lw	a5,-36(s0)
ffffffe0002010e0:	00379793          	slli	a5,a5,0x3
ffffffe0002010e4:	00f707b3          	add	a5,a4,a5
ffffffe0002010e8:	0007b783          	ld	a5,0(a5)
ffffffe0002010ec:	0007b023          	sd	zero,0(a5)
         task[i]->counter = 0;
ffffffe0002010f0:	0000c717          	auipc	a4,0xc
ffffffe0002010f4:	f6070713          	addi	a4,a4,-160 # ffffffe00020d050 <task>
ffffffe0002010f8:	fdc42783          	lw	a5,-36(s0)
ffffffe0002010fc:	00379793          	slli	a5,a5,0x3
ffffffe000201100:	00f707b3          	add	a5,a4,a5
ffffffe000201104:	0007b783          	ld	a5,0(a5)
ffffffe000201108:	0007b423          	sd	zero,8(a5)
         task[i]->priority = 
             rand() % (PRIORITY_MAX - PRIORITY_MIN + 1) + PRIORITY_MIN;
ffffffe00020110c:	1c1020ef          	jal	ffffffe000203acc <rand>
ffffffe000201110:	00050793          	mv	a5,a0
ffffffe000201114:	00078713          	mv	a4,a5
ffffffe000201118:	00a00793          	li	a5,10
ffffffe00020111c:	02f767bb          	remw	a5,a4,a5
ffffffe000201120:	0007879b          	sext.w	a5,a5
ffffffe000201124:	0017879b          	addiw	a5,a5,1
ffffffe000201128:	0007869b          	sext.w	a3,a5
         task[i]->priority = 
ffffffe00020112c:	0000c717          	auipc	a4,0xc
ffffffe000201130:	f2470713          	addi	a4,a4,-220 # ffffffe00020d050 <task>
ffffffe000201134:	fdc42783          	lw	a5,-36(s0)
ffffffe000201138:	00379793          	slli	a5,a5,0x3
ffffffe00020113c:	00f707b3          	add	a5,a4,a5
ffffffe000201140:	0007b783          	ld	a5,0(a5)
             rand() % (PRIORITY_MAX - PRIORITY_MIN + 1) + PRIORITY_MIN;
ffffffe000201144:	00068713          	mv	a4,a3
         task[i]->priority = 
ffffffe000201148:	00e7b823          	sd	a4,16(a5)
         task[i]->pid = i;
ffffffe00020114c:	0000c717          	auipc	a4,0xc
ffffffe000201150:	f0470713          	addi	a4,a4,-252 # ffffffe00020d050 <task>
ffffffe000201154:	fdc42783          	lw	a5,-36(s0)
ffffffe000201158:	00379793          	slli	a5,a5,0x3
ffffffe00020115c:	00f707b3          	add	a5,a4,a5
ffffffe000201160:	0007b783          	ld	a5,0(a5)
ffffffe000201164:	fdc42703          	lw	a4,-36(s0)
ffffffe000201168:	00e7bc23          	sd	a4,24(a5)
         task[i]->thread.ra = (uint64_t)__dummy;
ffffffe00020116c:	0000c717          	auipc	a4,0xc
ffffffe000201170:	ee470713          	addi	a4,a4,-284 # ffffffe00020d050 <task>
ffffffe000201174:	fdc42783          	lw	a5,-36(s0)
ffffffe000201178:	00379793          	slli	a5,a5,0x3
ffffffe00020117c:	00f707b3          	add	a5,a4,a5
ffffffe000201180:	0007b783          	ld	a5,0(a5)
ffffffe000201184:	fffff717          	auipc	a4,0xfffff
ffffffe000201188:	ff870713          	addi	a4,a4,-8 # ffffffe00020017c <__dummy>
ffffffe00020118c:	02e7b023          	sd	a4,32(a5)
         task[i]->thread.sp = (uint64_t)task[i] + PGSIZE;
ffffffe000201190:	0000c717          	auipc	a4,0xc
ffffffe000201194:	ec070713          	addi	a4,a4,-320 # ffffffe00020d050 <task>
ffffffe000201198:	fdc42783          	lw	a5,-36(s0)
ffffffe00020119c:	00379793          	slli	a5,a5,0x3
ffffffe0002011a0:	00f707b3          	add	a5,a4,a5
ffffffe0002011a4:	0007b783          	ld	a5,0(a5)
ffffffe0002011a8:	00078693          	mv	a3,a5
ffffffe0002011ac:	0000c717          	auipc	a4,0xc
ffffffe0002011b0:	ea470713          	addi	a4,a4,-348 # ffffffe00020d050 <task>
ffffffe0002011b4:	fdc42783          	lw	a5,-36(s0)
ffffffe0002011b8:	00379793          	slli	a5,a5,0x3
ffffffe0002011bc:	00f707b3          	add	a5,a4,a5
ffffffe0002011c0:	0007b783          	ld	a5,0(a5)
ffffffe0002011c4:	00001737          	lui	a4,0x1
ffffffe0002011c8:	00e68733          	add	a4,a3,a4
ffffffe0002011cc:	02e7b423          	sd	a4,40(a5)

         task[i]->thread.sepc = ehdr->e_entry;
ffffffe0002011d0:	0000c717          	auipc	a4,0xc
ffffffe0002011d4:	e8070713          	addi	a4,a4,-384 # ffffffe00020d050 <task>
ffffffe0002011d8:	fdc42783          	lw	a5,-36(s0)
ffffffe0002011dc:	00379793          	slli	a5,a5,0x3
ffffffe0002011e0:	00f707b3          	add	a5,a4,a5
ffffffe0002011e4:	0007b783          	ld	a5,0(a5)
ffffffe0002011e8:	fc843703          	ld	a4,-56(s0)
ffffffe0002011ec:	01873703          	ld	a4,24(a4)
ffffffe0002011f0:	08e7b823          	sd	a4,144(a5)
         task[i]->thread.sstatus = get_user_sstatus();
ffffffe0002011f4:	0000c717          	auipc	a4,0xc
ffffffe0002011f8:	e5c70713          	addi	a4,a4,-420 # ffffffe00020d050 <task>
ffffffe0002011fc:	fdc42783          	lw	a5,-36(s0)
ffffffe000201200:	00379793          	slli	a5,a5,0x3
ffffffe000201204:	00f707b3          	add	a5,a4,a5
ffffffe000201208:	0007b483          	ld	s1,0(a5)
ffffffe00020120c:	905ff0ef          	jal	ffffffe000200b10 <get_user_sstatus>
ffffffe000201210:	00050793          	mv	a5,a0
ffffffe000201214:	08f4bc23          	sd	a5,152(s1)
         task[i]->thread.sscratch = USER_END;
ffffffe000201218:	0000c717          	auipc	a4,0xc
ffffffe00020121c:	e3870713          	addi	a4,a4,-456 # ffffffe00020d050 <task>
ffffffe000201220:	fdc42783          	lw	a5,-36(s0)
ffffffe000201224:	00379793          	slli	a5,a5,0x3
ffffffe000201228:	00f707b3          	add	a5,a4,a5
ffffffe00020122c:	0007b783          	ld	a5,0(a5)
ffffffe000201230:	00100713          	li	a4,1
ffffffe000201234:	02671713          	slli	a4,a4,0x26
ffffffe000201238:	0ae7b023          	sd	a4,160(a5)

         // Load each PT_Load segment into private physical memory, map it at its specified
         // user virtual address and zero its BSS.
         for (int j = 0; j < ehdr->e_phnum; j++) {
ffffffe00020123c:	fc042c23          	sw	zero,-40(s0)
ffffffe000201240:	1180006f          	j	ffffffe000201358 <task_init+0x528>
            Elf64_Phdr *phdr = &phdrs[j];
ffffffe000201244:	fd842703          	lw	a4,-40(s0)
ffffffe000201248:	00070793          	mv	a5,a4
ffffffe00020124c:	00379793          	slli	a5,a5,0x3
ffffffe000201250:	40e787b3          	sub	a5,a5,a4
ffffffe000201254:	00379793          	slli	a5,a5,0x3
ffffffe000201258:	00078713          	mv	a4,a5
ffffffe00020125c:	fc043783          	ld	a5,-64(s0)
ffffffe000201260:	00e787b3          	add	a5,a5,a4
ffffffe000201264:	faf43c23          	sd	a5,-72(s0)

    	    if (phdr->p_type != PT_LOAD || phdr->p_memsz == 0) {
ffffffe000201268:	fb843783          	ld	a5,-72(s0)
ffffffe00020126c:	0007a783          	lw	a5,0(a5)
ffffffe000201270:	00078713          	mv	a4,a5
ffffffe000201274:	00100793          	li	a5,1
ffffffe000201278:	0cf71863          	bne	a4,a5,ffffffe000201348 <task_init+0x518>
ffffffe00020127c:	fb843783          	ld	a5,-72(s0)
ffffffe000201280:	0287b783          	ld	a5,40(a5)
ffffffe000201284:	0c078263          	beqz	a5,ffffffe000201348 <task_init+0x518>
        	continue;
    	    }

    	    uint64_t vm_flags = 0;
ffffffe000201288:	fc043823          	sd	zero,-48(s0)

    	    if (phdr->p_flags & PF_R) vm_flags |= VM_READ;
ffffffe00020128c:	fb843783          	ld	a5,-72(s0)
ffffffe000201290:	0047a783          	lw	a5,4(a5)
ffffffe000201294:	0047f793          	andi	a5,a5,4
ffffffe000201298:	0007879b          	sext.w	a5,a5
ffffffe00020129c:	00078863          	beqz	a5,ffffffe0002012ac <task_init+0x47c>
ffffffe0002012a0:	fd043783          	ld	a5,-48(s0)
ffffffe0002012a4:	0027e793          	ori	a5,a5,2
ffffffe0002012a8:	fcf43823          	sd	a5,-48(s0)
    	    if (phdr->p_flags & PF_W) vm_flags |= VM_WRITE;
ffffffe0002012ac:	fb843783          	ld	a5,-72(s0)
ffffffe0002012b0:	0047a783          	lw	a5,4(a5)
ffffffe0002012b4:	0027f793          	andi	a5,a5,2
ffffffe0002012b8:	0007879b          	sext.w	a5,a5
ffffffe0002012bc:	00078863          	beqz	a5,ffffffe0002012cc <task_init+0x49c>
ffffffe0002012c0:	fd043783          	ld	a5,-48(s0)
ffffffe0002012c4:	0047e793          	ori	a5,a5,4
ffffffe0002012c8:	fcf43823          	sd	a5,-48(s0)
    	    if (phdr->p_flags & PF_X) vm_flags |= VM_EXEC;
ffffffe0002012cc:	fb843783          	ld	a5,-72(s0)
ffffffe0002012d0:	0047a783          	lw	a5,4(a5)
ffffffe0002012d4:	0017f793          	andi	a5,a5,1
ffffffe0002012d8:	0007879b          	sext.w	a5,a5
ffffffe0002012dc:	00078863          	beqz	a5,ffffffe0002012ec <task_init+0x4bc>
ffffffe0002012e0:	fd043783          	ld	a5,-48(s0)
ffffffe0002012e4:	0087e793          	ori	a5,a5,8
ffffffe0002012e8:	fcf43823          	sd	a5,-48(s0)

    	    if (do_mmap(&task[i]->mm,
ffffffe0002012ec:	0000c717          	auipc	a4,0xc
ffffffe0002012f0:	d6470713          	addi	a4,a4,-668 # ffffffe00020d050 <task>
ffffffe0002012f4:	fdc42783          	lw	a5,-36(s0)
ffffffe0002012f8:	00379793          	slli	a5,a5,0x3
ffffffe0002012fc:	00f707b3          	add	a5,a4,a5
ffffffe000201300:	0007b783          	ld	a5,0(a5)
ffffffe000201304:	0b078513          	addi	a0,a5,176
ffffffe000201308:	fb843783          	ld	a5,-72(s0)
ffffffe00020130c:	0107b583          	ld	a1,16(a5)
ffffffe000201310:	fb843783          	ld	a5,-72(s0)
ffffffe000201314:	0287b603          	ld	a2,40(a5)
ffffffe000201318:	fb843783          	ld	a5,-72(s0)
ffffffe00020131c:	0087b683          	ld	a3,8(a5)
ffffffe000201320:	fb843783          	ld	a5,-72(s0)
ffffffe000201324:	0207b703          	ld	a4,32(a5)
ffffffe000201328:	fd043783          	ld	a5,-48(s0)
ffffffe00020132c:	240000ef          	jal	ffffffe00020156c <do_mmap>
ffffffe000201330:	00050793          	mv	a5,a0
ffffffe000201334:	00079c63          	bnez	a5,ffffffe00020134c <task_init+0x51c>
                	phdr->p_vaddr,
                	phdr->p_memsz,
                	phdr->p_offset,
                	phdr->p_filesz,
                	vm_flags) == 0) {
        	printk("task_init: failed to create ELF VMA\n");
ffffffe000201338:	00005517          	auipc	a0,0x5
ffffffe00020133c:	e2050513          	addi	a0,a0,-480 # ffffffe000206158 <_srodata+0x158>
ffffffe000201340:	6c8020ef          	jal	ffffffe000203a08 <printk>
        	return;
ffffffe000201344:	0ac0006f          	j	ffffffe0002013f0 <task_init+0x5c0>
        	continue;
ffffffe000201348:	00000013          	nop
         for (int j = 0; j < ehdr->e_phnum; j++) {
ffffffe00020134c:	fd842783          	lw	a5,-40(s0)
ffffffe000201350:	0017879b          	addiw	a5,a5,1
ffffffe000201354:	fcf42c23          	sw	a5,-40(s0)
ffffffe000201358:	fc843783          	ld	a5,-56(s0)
ffffffe00020135c:	0387d783          	lhu	a5,56(a5)
ffffffe000201360:	0007871b          	sext.w	a4,a5
ffffffe000201364:	fd842783          	lw	a5,-40(s0)
ffffffe000201368:	0007879b          	sext.w	a5,a5
ffffffe00020136c:	ece7cce3          	blt	a5,a4,ffffffe000201244 <task_init+0x414>
    	    }
        }

        // Give each task a private user stack at the top of user space.
        if (do_mmap(&task[i]->mm,
ffffffe000201370:	0000c717          	auipc	a4,0xc
ffffffe000201374:	ce070713          	addi	a4,a4,-800 # ffffffe00020d050 <task>
ffffffe000201378:	fdc42783          	lw	a5,-36(s0)
ffffffe00020137c:	00379793          	slli	a5,a5,0x3
ffffffe000201380:	00f707b3          	add	a5,a4,a5
ffffffe000201384:	0007b783          	ld	a5,0(a5)
ffffffe000201388:	0b078513          	addi	a0,a5,176
ffffffe00020138c:	00700793          	li	a5,7
ffffffe000201390:	00000713          	li	a4,0
ffffffe000201394:	00000693          	li	a3,0
ffffffe000201398:	00001637          	lui	a2,0x1
ffffffe00020139c:	040005b7          	lui	a1,0x4000
ffffffe0002013a0:	fff58593          	addi	a1,a1,-1 # 3ffffff <OPENSBI_SIZE+0x3dfffff>
ffffffe0002013a4:	00c59593          	slli	a1,a1,0xc
ffffffe0002013a8:	1c4000ef          	jal	ffffffe00020156c <do_mmap>
ffffffe0002013ac:	00050793          	mv	a5,a0
ffffffe0002013b0:	00079a63          	bnez	a5,ffffffe0002013c4 <task_init+0x594>
            	    USER_END - PGSIZE,
            	    PGSIZE,
            	    0,
            	    0,
            	    VM_ANON | VM_READ | VM_WRITE) == 0) {
    	    printk("task_init: failed to create stack VMA\n");
ffffffe0002013b4:	00005517          	auipc	a0,0x5
ffffffe0002013b8:	dcc50513          	addi	a0,a0,-564 # ffffffe000206180 <_srodata+0x180>
ffffffe0002013bc:	64c020ef          	jal	ffffffe000203a08 <printk>
    	    return;
ffffffe0002013c0:	0300006f          	j	ffffffe0002013f0 <task_init+0x5c0>
    for (int i = 1; i < nr_tasks; i++) {
ffffffe0002013c4:	fdc42783          	lw	a5,-36(s0)
ffffffe0002013c8:	0017879b          	addiw	a5,a5,1
ffffffe0002013cc:	fcf42e23          	sw	a5,-36(s0)
ffffffe0002013d0:	fdc42703          	lw	a4,-36(s0)
ffffffe0002013d4:	0000c797          	auipc	a5,0xc
ffffffe0002013d8:	c4478793          	addi	a5,a5,-956 # ffffffe00020d018 <nr_tasks>
ffffffe0002013dc:	0007b783          	ld	a5,0(a5)
ffffffe0002013e0:	b6f764e3          	bltu	a4,a5,ffffffe000200f48 <task_init+0x118>
	}

     }

    printk("...task_init done!\n");
ffffffe0002013e4:	00005517          	auipc	a0,0x5
ffffffe0002013e8:	dc450513          	addi	a0,a0,-572 # ffffffe0002061a8 <_srodata+0x1a8>
ffffffe0002013ec:	61c020ef          	jal	ffffffe000203a08 <printk>
}
ffffffe0002013f0:	04813083          	ld	ra,72(sp)
ffffffe0002013f4:	04013403          	ld	s0,64(sp)
ffffffe0002013f8:	03813483          	ld	s1,56(sp)
ffffffe0002013fc:	05010113          	addi	sp,sp,80
ffffffe000201400:	00008067          	ret

ffffffe000201404 <dummy>:
int tasks_output_index = 0;
char expected_output[] = "2222222222111111133334222222222211111113";
#include "sbi.h"
#endif

void dummy() {
ffffffe000201404:	fd010113          	addi	sp,sp,-48
ffffffe000201408:	02113423          	sd	ra,40(sp)
ffffffe00020140c:	02813023          	sd	s0,32(sp)
ffffffe000201410:	03010413          	addi	s0,sp,48
    uint64_t MOD = 1000000007;
ffffffe000201414:	3b9ad7b7          	lui	a5,0x3b9ad
ffffffe000201418:	a0778793          	addi	a5,a5,-1529 # 3b9aca07 <PHY_SIZE+0x339aca07>
ffffffe00020141c:	fcf43c23          	sd	a5,-40(s0)
    uint64_t auto_inc_local_var = 0;
ffffffe000201420:	fe043423          	sd	zero,-24(s0)
    int last_counter = -1;
ffffffe000201424:	fff00793          	li	a5,-1
ffffffe000201428:	fef42223          	sw	a5,-28(s0)
    while (1) {
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
ffffffe00020142c:	fe442783          	lw	a5,-28(s0)
ffffffe000201430:	0007871b          	sext.w	a4,a5
ffffffe000201434:	fff00793          	li	a5,-1
ffffffe000201438:	00f70e63          	beq	a4,a5,ffffffe000201454 <dummy+0x50>
ffffffe00020143c:	0000c797          	auipc	a5,0xc
ffffffe000201440:	bd478793          	addi	a5,a5,-1068 # ffffffe00020d010 <current>
ffffffe000201444:	0007b783          	ld	a5,0(a5)
ffffffe000201448:	0087b703          	ld	a4,8(a5)
ffffffe00020144c:	fe442783          	lw	a5,-28(s0)
ffffffe000201450:	fcf70ee3          	beq	a4,a5,ffffffe00020142c <dummy+0x28>
ffffffe000201454:	0000c797          	auipc	a5,0xc
ffffffe000201458:	bbc78793          	addi	a5,a5,-1092 # ffffffe00020d010 <current>
ffffffe00020145c:	0007b783          	ld	a5,0(a5)
ffffffe000201460:	0087b783          	ld	a5,8(a5)
ffffffe000201464:	fc0784e3          	beqz	a5,ffffffe00020142c <dummy+0x28>
            if (current->counter == 1) {
ffffffe000201468:	0000c797          	auipc	a5,0xc
ffffffe00020146c:	ba878793          	addi	a5,a5,-1112 # ffffffe00020d010 <current>
ffffffe000201470:	0007b783          	ld	a5,0(a5)
ffffffe000201474:	0087b703          	ld	a4,8(a5)
ffffffe000201478:	00100793          	li	a5,1
ffffffe00020147c:	00f71e63          	bne	a4,a5,ffffffe000201498 <dummy+0x94>
                --(current->counter);   // forced the counter to be zero if this thread is going to be scheduled
ffffffe000201480:	0000c797          	auipc	a5,0xc
ffffffe000201484:	b9078793          	addi	a5,a5,-1136 # ffffffe00020d010 <current>
ffffffe000201488:	0007b783          	ld	a5,0(a5)
ffffffe00020148c:	0087b703          	ld	a4,8(a5)
ffffffe000201490:	fff70713          	addi	a4,a4,-1
ffffffe000201494:	00e7b423          	sd	a4,8(a5)
            }                           // in case that the new counter is also 1, leading the information not printed.
            last_counter = current->counter;
ffffffe000201498:	0000c797          	auipc	a5,0xc
ffffffe00020149c:	b7878793          	addi	a5,a5,-1160 # ffffffe00020d010 <current>
ffffffe0002014a0:	0007b783          	ld	a5,0(a5)
ffffffe0002014a4:	0087b783          	ld	a5,8(a5)
ffffffe0002014a8:	fef42223          	sw	a5,-28(s0)
            auto_inc_local_var = (auto_inc_local_var + 1) % MOD;
ffffffe0002014ac:	fe843783          	ld	a5,-24(s0)
ffffffe0002014b0:	00178713          	addi	a4,a5,1
ffffffe0002014b4:	fd843783          	ld	a5,-40(s0)
ffffffe0002014b8:	02f777b3          	remu	a5,a4,a5
ffffffe0002014bc:	fef43423          	sd	a5,-24(s0)
            printk("[PID = %d] is running. auto_inc_local_var = %d\n", current->pid, auto_inc_local_var);
ffffffe0002014c0:	0000c797          	auipc	a5,0xc
ffffffe0002014c4:	b5078793          	addi	a5,a5,-1200 # ffffffe00020d010 <current>
ffffffe0002014c8:	0007b783          	ld	a5,0(a5)
ffffffe0002014cc:	0187b783          	ld	a5,24(a5)
ffffffe0002014d0:	fe843603          	ld	a2,-24(s0)
ffffffe0002014d4:	00078593          	mv	a1,a5
ffffffe0002014d8:	00005517          	auipc	a0,0x5
ffffffe0002014dc:	ce850513          	addi	a0,a0,-792 # ffffffe0002061c0 <_srodata+0x1c0>
ffffffe0002014e0:	528020ef          	jal	ffffffe000203a08 <printk>
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
ffffffe0002014e4:	f49ff06f          	j	ffffffe00020142c <dummy+0x28>

ffffffe0002014e8 <find_vma>:
            #endif
        }
    }
}

struct vm_area_struct *find_vma(struct mm_struct *mm, uint64_t addr) {
ffffffe0002014e8:	fd010113          	addi	sp,sp,-48
ffffffe0002014ec:	02813423          	sd	s0,40(sp)
ffffffe0002014f0:	03010413          	addi	s0,sp,48
ffffffe0002014f4:	fca43c23          	sd	a0,-40(s0)
ffffffe0002014f8:	fcb43823          	sd	a1,-48(s0)

    if  (mm == NULL) {
ffffffe0002014fc:	fd843783          	ld	a5,-40(s0)
ffffffe000201500:	00079663          	bnez	a5,ffffffe00020150c <find_vma+0x24>
	return NULL;
ffffffe000201504:	00000793          	li	a5,0
ffffffe000201508:	0540006f          	j	ffffffe00020155c <find_vma+0x74>
    }

    for (struct vm_area_struct *vma = mm->mmap;
ffffffe00020150c:	fd843783          	ld	a5,-40(s0)
ffffffe000201510:	0007b783          	ld	a5,0(a5)
ffffffe000201514:	fef43423          	sd	a5,-24(s0)
ffffffe000201518:	0380006f          	j	ffffffe000201550 <find_vma+0x68>
         vma != NULL;
         vma = vma->vm_next) {
        if (vma->vm_start <= addr && addr < vma->vm_end) {
ffffffe00020151c:	fe843783          	ld	a5,-24(s0)
ffffffe000201520:	0087b783          	ld	a5,8(a5)
ffffffe000201524:	fd043703          	ld	a4,-48(s0)
ffffffe000201528:	00f76e63          	bltu	a4,a5,ffffffe000201544 <find_vma+0x5c>
ffffffe00020152c:	fe843783          	ld	a5,-24(s0)
ffffffe000201530:	0107b783          	ld	a5,16(a5)
ffffffe000201534:	fd043703          	ld	a4,-48(s0)
ffffffe000201538:	00f77663          	bgeu	a4,a5,ffffffe000201544 <find_vma+0x5c>
           return vma;
ffffffe00020153c:	fe843783          	ld	a5,-24(s0)
ffffffe000201540:	01c0006f          	j	ffffffe00020155c <find_vma+0x74>
         vma = vma->vm_next) {
ffffffe000201544:	fe843783          	ld	a5,-24(s0)
ffffffe000201548:	0187b783          	ld	a5,24(a5)
ffffffe00020154c:	fef43423          	sd	a5,-24(s0)
         vma != NULL;
ffffffe000201550:	fe843783          	ld	a5,-24(s0)
ffffffe000201554:	fc0794e3          	bnez	a5,ffffffe00020151c <find_vma+0x34>
         }
      }

     return NULL;
ffffffe000201558:	00000793          	li	a5,0
}
ffffffe00020155c:	00078513          	mv	a0,a5
ffffffe000201560:	02813403          	ld	s0,40(sp)
ffffffe000201564:	03010113          	addi	sp,sp,48
ffffffe000201568:	00008067          	ret

ffffffe00020156c <do_mmap>:

uint64_t do_mmap(struct mm_struct *mm, uint64_t addr, uint64_t len,
                 uint64_t vm_pgoff, uint64_t vm_filesz, uint64_t flags)
{
ffffffe00020156c:	fb010113          	addi	sp,sp,-80
ffffffe000201570:	04113423          	sd	ra,72(sp)
ffffffe000201574:	04813023          	sd	s0,64(sp)
ffffffe000201578:	05010413          	addi	s0,sp,80
ffffffe00020157c:	fca43c23          	sd	a0,-40(s0)
ffffffe000201580:	fcb43823          	sd	a1,-48(s0)
ffffffe000201584:	fcc43423          	sd	a2,-56(s0)
ffffffe000201588:	fcd43023          	sd	a3,-64(s0)
ffffffe00020158c:	fae43c23          	sd	a4,-72(s0)
ffffffe000201590:	faf43823          	sd	a5,-80(s0)
    if (mm == NULL || len == 0 || addr + len < addr) {
ffffffe000201594:	fd843783          	ld	a5,-40(s0)
ffffffe000201598:	02078063          	beqz	a5,ffffffe0002015b8 <do_mmap+0x4c>
ffffffe00020159c:	fc843783          	ld	a5,-56(s0)
ffffffe0002015a0:	00078c63          	beqz	a5,ffffffe0002015b8 <do_mmap+0x4c>
ffffffe0002015a4:	fd043703          	ld	a4,-48(s0)
ffffffe0002015a8:	fc843783          	ld	a5,-56(s0)
ffffffe0002015ac:	00f707b3          	add	a5,a4,a5
ffffffe0002015b0:	fd043703          	ld	a4,-48(s0)
ffffffe0002015b4:	00e7f663          	bgeu	a5,a4,ffffffe0002015c0 <do_mmap+0x54>
        return 0;
ffffffe0002015b8:	00000793          	li	a5,0
ffffffe0002015bc:	0b00006f          	j	ffffffe00020166c <do_mmap+0x100>
    }

    struct vm_area_struct *vma =
        (struct vm_area_struct *)kalloc();
ffffffe0002015c0:	c44ff0ef          	jal	ffffffe000200a04 <kalloc>
ffffffe0002015c4:	fea43423          	sd	a0,-24(s0)

    if (vma == NULL) {
ffffffe0002015c8:	fe843783          	ld	a5,-24(s0)
ffffffe0002015cc:	00079663          	bnez	a5,ffffffe0002015d8 <do_mmap+0x6c>
        return 0;
ffffffe0002015d0:	00000793          	li	a5,0
ffffffe0002015d4:	0980006f          	j	ffffffe00020166c <do_mmap+0x100>
    }

    vma->vm_mm = mm;
ffffffe0002015d8:	fe843783          	ld	a5,-24(s0)
ffffffe0002015dc:	fd843703          	ld	a4,-40(s0)
ffffffe0002015e0:	00e7b023          	sd	a4,0(a5)
    vma->vm_start = addr;
ffffffe0002015e4:	fe843783          	ld	a5,-24(s0)
ffffffe0002015e8:	fd043703          	ld	a4,-48(s0)
ffffffe0002015ec:	00e7b423          	sd	a4,8(a5)
    vma->vm_end = addr + len;
ffffffe0002015f0:	fd043703          	ld	a4,-48(s0)
ffffffe0002015f4:	fc843783          	ld	a5,-56(s0)
ffffffe0002015f8:	00f70733          	add	a4,a4,a5
ffffffe0002015fc:	fe843783          	ld	a5,-24(s0)
ffffffe000201600:	00e7b823          	sd	a4,16(a5)
    vma->vm_flags = flags;
ffffffe000201604:	fe843783          	ld	a5,-24(s0)
ffffffe000201608:	fb043703          	ld	a4,-80(s0)
ffffffe00020160c:	02e7b423          	sd	a4,40(a5)
    vma->vm_pgoff = vm_pgoff;
ffffffe000201610:	fe843783          	ld	a5,-24(s0)
ffffffe000201614:	fc043703          	ld	a4,-64(s0)
ffffffe000201618:	02e7b823          	sd	a4,48(a5)
    vma->vm_filesz = vm_filesz;
ffffffe00020161c:	fe843783          	ld	a5,-24(s0)
ffffffe000201620:	fb843703          	ld	a4,-72(s0)
ffffffe000201624:	02e7bc23          	sd	a4,56(a5)

    // Insert at the head of the VMA list.
    vma->vm_prev = NULL;
ffffffe000201628:	fe843783          	ld	a5,-24(s0)
ffffffe00020162c:	0207b023          	sd	zero,32(a5)
    vma->vm_next = mm->mmap;
ffffffe000201630:	fd843783          	ld	a5,-40(s0)
ffffffe000201634:	0007b703          	ld	a4,0(a5)
ffffffe000201638:	fe843783          	ld	a5,-24(s0)
ffffffe00020163c:	00e7bc23          	sd	a4,24(a5)

    if (mm->mmap != NULL) {
ffffffe000201640:	fd843783          	ld	a5,-40(s0)
ffffffe000201644:	0007b783          	ld	a5,0(a5)
ffffffe000201648:	00078a63          	beqz	a5,ffffffe00020165c <do_mmap+0xf0>
        mm->mmap->vm_prev = vma;
ffffffe00020164c:	fd843783          	ld	a5,-40(s0)
ffffffe000201650:	0007b783          	ld	a5,0(a5)
ffffffe000201654:	fe843703          	ld	a4,-24(s0)
ffffffe000201658:	02e7b023          	sd	a4,32(a5)
    }

    mm->mmap = vma;
ffffffe00020165c:	fd843783          	ld	a5,-40(s0)
ffffffe000201660:	fe843703          	ld	a4,-24(s0)
ffffffe000201664:	00e7b023          	sd	a4,0(a5)

    return addr;
ffffffe000201668:	fd043783          	ld	a5,-48(s0)
}
ffffffe00020166c:	00078513          	mv	a0,a5
ffffffe000201670:	04813083          	ld	ra,72(sp)
ffffffe000201674:	04013403          	ld	s0,64(sp)
ffffffe000201678:	05010113          	addi	sp,sp,80
ffffffe00020167c:	00008067          	ret

ffffffe000201680 <walk_user_pte>:
/*
 * Return the level-0 PTE for va, or NULL if an intermediate
 * page-table entry is missing. This lab uses 4 KiB user pages.
 */
static uint64_t *walk_user_pte(uint64_t *root, uint64_t va)
{
ffffffe000201680:	fb010113          	addi	sp,sp,-80
ffffffe000201684:	04813423          	sd	s0,72(sp)
ffffffe000201688:	05010413          	addi	s0,sp,80
ffffffe00020168c:	faa43c23          	sd	a0,-72(s0)
ffffffe000201690:	fab43823          	sd	a1,-80(s0)
    uint64_t *table = root;
ffffffe000201694:	fb843783          	ld	a5,-72(s0)
ffffffe000201698:	fef43423          	sd	a5,-24(s0)

    for (int level = 2; level > 0; level--) {
ffffffe00020169c:	00200793          	li	a5,2
ffffffe0002016a0:	fef42223          	sw	a5,-28(s0)
ffffffe0002016a4:	0b40006f          	j	ffffffe000201758 <walk_user_pte+0xd8>
        uint64_t index = (va >> (12 + 9 * level)) & 0x1ff;
ffffffe0002016a8:	fe442783          	lw	a5,-28(s0)
ffffffe0002016ac:	00078713          	mv	a4,a5
ffffffe0002016b0:	00070793          	mv	a5,a4
ffffffe0002016b4:	0037979b          	slliw	a5,a5,0x3
ffffffe0002016b8:	00e787bb          	addw	a5,a5,a4
ffffffe0002016bc:	0007879b          	sext.w	a5,a5
ffffffe0002016c0:	00c7879b          	addiw	a5,a5,12
ffffffe0002016c4:	0007879b          	sext.w	a5,a5
ffffffe0002016c8:	00078713          	mv	a4,a5
ffffffe0002016cc:	fb043783          	ld	a5,-80(s0)
ffffffe0002016d0:	00e7d7b3          	srl	a5,a5,a4
ffffffe0002016d4:	1ff7f793          	andi	a5,a5,511
ffffffe0002016d8:	fcf43823          	sd	a5,-48(s0)
        uint64_t pte = table[index];
ffffffe0002016dc:	fd043783          	ld	a5,-48(s0)
ffffffe0002016e0:	00379793          	slli	a5,a5,0x3
ffffffe0002016e4:	fe843703          	ld	a4,-24(s0)
ffffffe0002016e8:	00f707b3          	add	a5,a4,a5
ffffffe0002016ec:	0007b783          	ld	a5,0(a5)
ffffffe0002016f0:	fcf43423          	sd	a5,-56(s0)

        if (!(pte & PTE_V)) {
ffffffe0002016f4:	fc843783          	ld	a5,-56(s0)
ffffffe0002016f8:	0017f793          	andi	a5,a5,1
ffffffe0002016fc:	00079663          	bnez	a5,ffffffe000201708 <walk_user_pte+0x88>
            return NULL;
ffffffe000201700:	00000793          	li	a5,0
ffffffe000201704:	0800006f          	j	ffffffe000201784 <walk_user_pte+0x104>
        }

        // This lab does not use superpage mappings for user memory.
        if (pte & PTE_RWX_MASK) {
ffffffe000201708:	fc843783          	ld	a5,-56(s0)
ffffffe00020170c:	00e7f793          	andi	a5,a5,14
ffffffe000201710:	00078663          	beqz	a5,ffffffe00020171c <walk_user_pte+0x9c>
            return NULL;
ffffffe000201714:	00000793          	li	a5,0
ffffffe000201718:	06c0006f          	j	ffffffe000201784 <walk_user_pte+0x104>
        }

        uint64_t next_pa = ((pte >> 10) & PTE_PPN_MASK) << 12;
ffffffe00020171c:	fc843783          	ld	a5,-56(s0)
ffffffe000201720:	00a7d793          	srli	a5,a5,0xa
ffffffe000201724:	00c79713          	slli	a4,a5,0xc
ffffffe000201728:	fff007b7          	lui	a5,0xfff00
ffffffe00020172c:	0087d793          	srli	a5,a5,0x8
ffffffe000201730:	00f777b3          	and	a5,a4,a5
ffffffe000201734:	fcf43023          	sd	a5,-64(s0)
        table = (uint64_t *)(next_pa + PA2VA_OFFSET);
ffffffe000201738:	fc043703          	ld	a4,-64(s0)
ffffffe00020173c:	fbf00793          	li	a5,-65
ffffffe000201740:	01f79793          	slli	a5,a5,0x1f
ffffffe000201744:	00f707b3          	add	a5,a4,a5
ffffffe000201748:	fef43423          	sd	a5,-24(s0)
    for (int level = 2; level > 0; level--) {
ffffffe00020174c:	fe442783          	lw	a5,-28(s0)
ffffffe000201750:	fff7879b          	addiw	a5,a5,-1 # ffffffffffefffff <VM_END+0xffefffff>
ffffffe000201754:	fef42223          	sw	a5,-28(s0)
ffffffe000201758:	fe442783          	lw	a5,-28(s0)
ffffffe00020175c:	0007879b          	sext.w	a5,a5
ffffffe000201760:	f4f044e3          	bgtz	a5,ffffffe0002016a8 <walk_user_pte+0x28>
    }

    uint64_t index = (va >> 12) & 0x1ff;
ffffffe000201764:	fb043783          	ld	a5,-80(s0)
ffffffe000201768:	00c7d793          	srli	a5,a5,0xc
ffffffe00020176c:	1ff7f793          	andi	a5,a5,511
ffffffe000201770:	fcf43c23          	sd	a5,-40(s0)
    return &table[index];
ffffffe000201774:	fd843783          	ld	a5,-40(s0)
ffffffe000201778:	00379793          	slli	a5,a5,0x3
ffffffe00020177c:	fe843703          	ld	a4,-24(s0)
ffffffe000201780:	00f707b3          	add	a5,a4,a5
}
ffffffe000201784:	00078513          	mv	a0,a5
ffffffe000201788:	04813403          	ld	s0,72(sp)
ffffffe00020178c:	05010113          	addi	sp,sp,80
ffffffe000201790:	00008067          	ret

ffffffe000201794 <copy_vmas>:

static int copy_vmas(struct task_struct *child)
{
ffffffe000201794:	fd010113          	addi	sp,sp,-48
ffffffe000201798:	02113423          	sd	ra,40(sp)
ffffffe00020179c:	02813023          	sd	s0,32(sp)
ffffffe0002017a0:	03010413          	addi	s0,sp,48
ffffffe0002017a4:	fca43c23          	sd	a0,-40(s0)
    for (struct vm_area_struct *vma = current->mm.mmap;
ffffffe0002017a8:	0000c797          	auipc	a5,0xc
ffffffe0002017ac:	86878793          	addi	a5,a5,-1944 # ffffffe00020d010 <current>
ffffffe0002017b0:	0007b783          	ld	a5,0(a5)
ffffffe0002017b4:	0b07b783          	ld	a5,176(a5)
ffffffe0002017b8:	fef43423          	sd	a5,-24(s0)
ffffffe0002017bc:	0600006f          	j	ffffffe00020181c <copy_vmas+0x88>
         vma != NULL;
         vma = vma->vm_next) {
        if (do_mmap(&child->mm,
ffffffe0002017c0:	fd843783          	ld	a5,-40(s0)
ffffffe0002017c4:	0b078513          	addi	a0,a5,176
ffffffe0002017c8:	fe843783          	ld	a5,-24(s0)
ffffffe0002017cc:	0087b583          	ld	a1,8(a5)
                    vma->vm_start,
                    vma->vm_end - vma->vm_start,
ffffffe0002017d0:	fe843783          	ld	a5,-24(s0)
ffffffe0002017d4:	0107b703          	ld	a4,16(a5)
ffffffe0002017d8:	fe843783          	ld	a5,-24(s0)
ffffffe0002017dc:	0087b783          	ld	a5,8(a5)
        if (do_mmap(&child->mm,
ffffffe0002017e0:	40f70633          	sub	a2,a4,a5
ffffffe0002017e4:	fe843783          	ld	a5,-24(s0)
ffffffe0002017e8:	0307b683          	ld	a3,48(a5)
ffffffe0002017ec:	fe843783          	ld	a5,-24(s0)
ffffffe0002017f0:	0387b703          	ld	a4,56(a5)
ffffffe0002017f4:	fe843783          	ld	a5,-24(s0)
ffffffe0002017f8:	0287b783          	ld	a5,40(a5)
ffffffe0002017fc:	d71ff0ef          	jal	ffffffe00020156c <do_mmap>
ffffffe000201800:	00050793          	mv	a5,a0
ffffffe000201804:	00079663          	bnez	a5,ffffffe000201810 <copy_vmas+0x7c>
                    vma->vm_pgoff,
                    vma->vm_filesz,
                    vma->vm_flags) == 0) {
            return -1;
ffffffe000201808:	fff00793          	li	a5,-1
ffffffe00020180c:	01c0006f          	j	ffffffe000201828 <copy_vmas+0x94>
         vma = vma->vm_next) {
ffffffe000201810:	fe843783          	ld	a5,-24(s0)
ffffffe000201814:	0187b783          	ld	a5,24(a5)
ffffffe000201818:	fef43423          	sd	a5,-24(s0)
         vma != NULL;
ffffffe00020181c:	fe843783          	ld	a5,-24(s0)
ffffffe000201820:	fa0790e3          	bnez	a5,ffffffe0002017c0 <copy_vmas+0x2c>
        }
    }

    return 0;
ffffffe000201824:	00000793          	li	a5,0
}
ffffffe000201828:	00078513          	mv	a0,a5
ffffffe00020182c:	02813083          	ld	ra,40(sp)
ffffffe000201830:	02013403          	ld	s0,32(sp)
ffffffe000201834:	03010113          	addi	sp,sp,48
ffffffe000201838:	00008067          	ret

ffffffe00020183c <copy_mapped_user_pages>:

static int copy_mapped_user_pages(struct task_struct *child)
{
ffffffe00020183c:	f8010113          	addi	sp,sp,-128
ffffffe000201840:	06113c23          	sd	ra,120(sp)
ffffffe000201844:	06813823          	sd	s0,112(sp)
ffffffe000201848:	08010413          	addi	s0,sp,128
ffffffe00020184c:	f8a43423          	sd	a0,-120(s0)
    for (struct vm_area_struct *vma = current->mm.mmap;
ffffffe000201850:	0000b797          	auipc	a5,0xb
ffffffe000201854:	7c078793          	addi	a5,a5,1984 # ffffffe00020d010 <current>
ffffffe000201858:	0007b783          	ld	a5,0(a5)
ffffffe00020185c:	0b07b783          	ld	a5,176(a5)
ffffffe000201860:	fef43423          	sd	a5,-24(s0)
ffffffe000201864:	1940006f          	j	ffffffe0002019f8 <copy_mapped_user_pages+0x1bc>
         vma != NULL;
         vma = vma->vm_next) {
        uint64_t va_start = PGROUNDDOWN(vma->vm_start);
ffffffe000201868:	fe843783          	ld	a5,-24(s0)
ffffffe00020186c:	0087b703          	ld	a4,8(a5)
ffffffe000201870:	fffff7b7          	lui	a5,0xfffff
ffffffe000201874:	00f777b3          	and	a5,a4,a5
ffffffe000201878:	fcf43c23          	sd	a5,-40(s0)
        uint64_t va_end = PGROUNDUP(vma->vm_end);
ffffffe00020187c:	fe843783          	ld	a5,-24(s0)
ffffffe000201880:	0107b703          	ld	a4,16(a5) # fffffffffffff010 <VM_END+0xfffff010>
ffffffe000201884:	000017b7          	lui	a5,0x1
ffffffe000201888:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe00020188c:	00f70733          	add	a4,a4,a5
ffffffe000201890:	fffff7b7          	lui	a5,0xfffff
ffffffe000201894:	00f777b3          	and	a5,a4,a5
ffffffe000201898:	fcf43823          	sd	a5,-48(s0)

        for (uint64_t va = va_start; va < va_end; va += PGSIZE) {
ffffffe00020189c:	fd843783          	ld	a5,-40(s0)
ffffffe0002018a0:	fef43023          	sd	a5,-32(s0)
ffffffe0002018a4:	13c0006f          	j	ffffffe0002019e0 <copy_mapped_user_pages+0x1a4>
            uint64_t *parent_pte = walk_user_pte(current->pgd, va);
ffffffe0002018a8:	0000b797          	auipc	a5,0xb
ffffffe0002018ac:	76878793          	addi	a5,a5,1896 # ffffffe00020d010 <current>
ffffffe0002018b0:	0007b783          	ld	a5,0(a5)
ffffffe0002018b4:	0a87b783          	ld	a5,168(a5)
ffffffe0002018b8:	fe043583          	ld	a1,-32(s0)
ffffffe0002018bc:	00078513          	mv	a0,a5
ffffffe0002018c0:	dc1ff0ef          	jal	ffffffe000201680 <walk_user_pte>
ffffffe0002018c4:	fca43423          	sd	a0,-56(s0)

            if (parent_pte == NULL ||
ffffffe0002018c8:	fc843783          	ld	a5,-56(s0)
ffffffe0002018cc:	0e078c63          	beqz	a5,ffffffe0002019c4 <copy_mapped_user_pages+0x188>
                !(*parent_pte & PTE_V) ||
ffffffe0002018d0:	fc843783          	ld	a5,-56(s0)
ffffffe0002018d4:	0007b783          	ld	a5,0(a5)
ffffffe0002018d8:	0017f793          	andi	a5,a5,1
            if (parent_pte == NULL ||
ffffffe0002018dc:	0e078463          	beqz	a5,ffffffe0002019c4 <copy_mapped_user_pages+0x188>
                !(*parent_pte & PTE_RWX_MASK)) {
ffffffe0002018e0:	fc843783          	ld	a5,-56(s0)
ffffffe0002018e4:	0007b783          	ld	a5,0(a5)
ffffffe0002018e8:	00e7f793          	andi	a5,a5,14
                !(*parent_pte & PTE_V) ||
ffffffe0002018ec:	0c078c63          	beqz	a5,ffffffe0002019c4 <copy_mapped_user_pages+0x188>
                // This VMA page has not been demand-paged yet.
                continue;
            }

            uint64_t *child_pte = walk_user_pte(child->pgd, va);
ffffffe0002018f0:	f8843783          	ld	a5,-120(s0)
ffffffe0002018f4:	0a87b783          	ld	a5,168(a5)
ffffffe0002018f8:	fe043583          	ld	a1,-32(s0)
ffffffe0002018fc:	00078513          	mv	a0,a5
ffffffe000201900:	d81ff0ef          	jal	ffffffe000201680 <walk_user_pte>
ffffffe000201904:	fca43023          	sd	a0,-64(s0)
            if (child_pte != NULL && (*child_pte & PTE_V)) {
ffffffe000201908:	fc043783          	ld	a5,-64(s0)
ffffffe00020190c:	00078a63          	beqz	a5,ffffffe000201920 <copy_mapped_user_pages+0xe4>
ffffffe000201910:	fc043783          	ld	a5,-64(s0)
ffffffe000201914:	0007b783          	ld	a5,0(a5)
ffffffe000201918:	0017f793          	andi	a5,a5,1
ffffffe00020191c:	0a079863          	bnez	a5,ffffffe0002019cc <copy_mapped_user_pages+0x190>
                // Avoid copying a page twice if rounded VMA ranges overlap.
                continue;
            }

            void *child_page = alloc_page();
ffffffe000201920:	870ff0ef          	jal	ffffffe000200990 <alloc_page>
ffffffe000201924:	faa43c23          	sd	a0,-72(s0)
            if (child_page == NULL) {
ffffffe000201928:	fb843783          	ld	a5,-72(s0)
ffffffe00020192c:	00079663          	bnez	a5,ffffffe000201938 <copy_mapped_user_pages+0xfc>
                return -1;
ffffffe000201930:	fff00793          	li	a5,-1
ffffffe000201934:	0d00006f          	j	ffffffe000201a04 <copy_mapped_user_pages+0x1c8>
            }

            uint64_t parent_pa =
                ((*parent_pte >> 10) & PTE_PPN_MASK) << 12;
ffffffe000201938:	fc843783          	ld	a5,-56(s0)
ffffffe00020193c:	0007b783          	ld	a5,0(a5)
ffffffe000201940:	00a7d793          	srli	a5,a5,0xa
ffffffe000201944:	00c79713          	slli	a4,a5,0xc
            uint64_t parent_pa =
ffffffe000201948:	fff007b7          	lui	a5,0xfff00
ffffffe00020194c:	0087d793          	srli	a5,a5,0x8
ffffffe000201950:	00f777b3          	and	a5,a4,a5
ffffffe000201954:	faf43823          	sd	a5,-80(s0)
            void *parent_page = (void *)(parent_pa + PA2VA_OFFSET);
ffffffe000201958:	fb043703          	ld	a4,-80(s0)
ffffffe00020195c:	fbf00793          	li	a5,-65
ffffffe000201960:	01f79793          	slli	a5,a5,0x1f
ffffffe000201964:	00f707b3          	add	a5,a4,a5
ffffffe000201968:	faf43423          	sd	a5,-88(s0)

            memcpy(child_page, parent_page, PGSIZE);
ffffffe00020196c:	00001637          	lui	a2,0x1
ffffffe000201970:	fa843583          	ld	a1,-88(s0)
ffffffe000201974:	fb843503          	ld	a0,-72(s0)
ffffffe000201978:	220020ef          	jal	ffffffe000203b98 <memcpy>

            uint64_t child_pa =
                (uint64_t)child_page - PA2VA_OFFSET;
ffffffe00020197c:	fb843703          	ld	a4,-72(s0)
            uint64_t child_pa =
ffffffe000201980:	04100793          	li	a5,65
ffffffe000201984:	01f79793          	slli	a5,a5,0x1f
ffffffe000201988:	00f707b3          	add	a5,a4,a5
ffffffe00020198c:	faf43023          	sd	a5,-96(s0)
            uint64_t perm = *parent_pte & 0xff;
ffffffe000201990:	fc843783          	ld	a5,-56(s0)
ffffffe000201994:	0007b783          	ld	a5,0(a5) # fffffffffff00000 <VM_END+0xfff00000>
ffffffe000201998:	0ff7f793          	zext.b	a5,a5
ffffffe00020199c:	f8f43c23          	sd	a5,-104(s0)

            create_mapping(child->pgd, va, child_pa, PGSIZE, perm);
ffffffe0002019a0:	f8843783          	ld	a5,-120(s0)
ffffffe0002019a4:	0a87b783          	ld	a5,168(a5)
ffffffe0002019a8:	f9843703          	ld	a4,-104(s0)
ffffffe0002019ac:	000016b7          	lui	a3,0x1
ffffffe0002019b0:	fa043603          	ld	a2,-96(s0)
ffffffe0002019b4:	fe043583          	ld	a1,-32(s0)
ffffffe0002019b8:	00078513          	mv	a0,a5
ffffffe0002019bc:	6a1000ef          	jal	ffffffe00020285c <create_mapping>
ffffffe0002019c0:	0100006f          	j	ffffffe0002019d0 <copy_mapped_user_pages+0x194>
                continue;
ffffffe0002019c4:	00000013          	nop
ffffffe0002019c8:	0080006f          	j	ffffffe0002019d0 <copy_mapped_user_pages+0x194>
                continue;
ffffffe0002019cc:	00000013          	nop
        for (uint64_t va = va_start; va < va_end; va += PGSIZE) {
ffffffe0002019d0:	fe043703          	ld	a4,-32(s0)
ffffffe0002019d4:	000017b7          	lui	a5,0x1
ffffffe0002019d8:	00f707b3          	add	a5,a4,a5
ffffffe0002019dc:	fef43023          	sd	a5,-32(s0)
ffffffe0002019e0:	fe043703          	ld	a4,-32(s0)
ffffffe0002019e4:	fd043783          	ld	a5,-48(s0)
ffffffe0002019e8:	ecf760e3          	bltu	a4,a5,ffffffe0002018a8 <copy_mapped_user_pages+0x6c>
         vma = vma->vm_next) {
ffffffe0002019ec:	fe843783          	ld	a5,-24(s0)
ffffffe0002019f0:	0187b783          	ld	a5,24(a5) # 1018 <PGSIZE+0x18>
ffffffe0002019f4:	fef43423          	sd	a5,-24(s0)
         vma != NULL;
ffffffe0002019f8:	fe843783          	ld	a5,-24(s0)
ffffffe0002019fc:	e60796e3          	bnez	a5,ffffffe000201868 <copy_mapped_user_pages+0x2c>
        }
    }

    return 0;
ffffffe000201a00:	00000793          	li	a5,0
}
ffffffe000201a04:	00078513          	mv	a0,a5
ffffffe000201a08:	07813083          	ld	ra,120(sp)
ffffffe000201a0c:	07013403          	ld	s0,112(sp)
ffffffe000201a10:	08010113          	addi	sp,sp,128
ffffffe000201a14:	00008067          	ret

ffffffe000201a18 <do_fork>:

uint64_t do_fork(struct pt_regs *regs)
{
ffffffe000201a18:	fc010113          	addi	sp,sp,-64
ffffffe000201a1c:	02113c23          	sd	ra,56(sp)
ffffffe000201a20:	02813823          	sd	s0,48(sp)
ffffffe000201a24:	04010413          	addi	s0,sp,64
ffffffe000201a28:	fca43423          	sd	a0,-56(s0)
    if (nr_tasks >= NR_TASKS) {
ffffffe000201a2c:	0000b797          	auipc	a5,0xb
ffffffe000201a30:	5ec78793          	addi	a5,a5,1516 # ffffffe00020d018 <nr_tasks>
ffffffe000201a34:	0007b703          	ld	a4,0(a5)
ffffffe000201a38:	00100793          	li	a5,1
ffffffe000201a3c:	00e7fc63          	bgeu	a5,a4,ffffffe000201a54 <do_fork+0x3c>
        printk("do_fork: task table is full\n");
ffffffe000201a40:	00004517          	auipc	a0,0x4
ffffffe000201a44:	7b050513          	addi	a0,a0,1968 # ffffffe0002061f0 <_srodata+0x1f0>
ffffffe000201a48:	7c1010ef          	jal	ffffffe000203a08 <printk>
        return (uint64_t)-1;
ffffffe000201a4c:	fff00793          	li	a5,-1
ffffffe000201a50:	1dc0006f          	j	ffffffe000201c2c <do_fork+0x214>

    /*
     * regs points into the parent's kernel-stack page.
     * Preserve its offset when locating the copied child frame.
     */
    uint64_t regs_offset = (uint64_t)regs - (uint64_t)current;
ffffffe000201a54:	fc843783          	ld	a5,-56(s0)
ffffffe000201a58:	0000b717          	auipc	a4,0xb
ffffffe000201a5c:	5b870713          	addi	a4,a4,1464 # ffffffe00020d010 <current>
ffffffe000201a60:	00073703          	ld	a4,0(a4)
ffffffe000201a64:	40e787b3          	sub	a5,a5,a4
ffffffe000201a68:	fef43423          	sd	a5,-24(s0)

    struct task_struct *child =
        (struct task_struct *)kalloc();
ffffffe000201a6c:	f99fe0ef          	jal	ffffffe000200a04 <kalloc>
ffffffe000201a70:	fea43023          	sd	a0,-32(s0)

    if (child == NULL) {
ffffffe000201a74:	fe043783          	ld	a5,-32(s0)
ffffffe000201a78:	00079c63          	bnez	a5,ffffffe000201a90 <do_fork+0x78>
        printk("do_fork: cannot allocate child task page\n");
ffffffe000201a7c:	00004517          	auipc	a0,0x4
ffffffe000201a80:	79450513          	addi	a0,a0,1940 # ffffffe000206210 <_srodata+0x210>
ffffffe000201a84:	785010ef          	jal	ffffffe000203a08 <printk>
        return (uint64_t)-1;
ffffffe000201a88:	fff00793          	li	a5,-1
ffffffe000201a8c:	1a00006f          	j	ffffffe000201c2c <do_fork+0x214>
    }

    // Copy task_struct and the active kernel stack, including the trap frame.
    memcpy(child, current, PGSIZE);
ffffffe000201a90:	0000b797          	auipc	a5,0xb
ffffffe000201a94:	58078793          	addi	a5,a5,1408 # ffffffe00020d010 <current>
ffffffe000201a98:	0007b783          	ld	a5,0(a5)
ffffffe000201a9c:	00001637          	lui	a2,0x1
ffffffe000201aa0:	00078593          	mv	a1,a5
ffffffe000201aa4:	fe043503          	ld	a0,-32(s0)
ffffffe000201aa8:	0f0020ef          	jal	ffffffe000203b98 <memcpy>

    child->pid = nr_tasks;
ffffffe000201aac:	0000b797          	auipc	a5,0xb
ffffffe000201ab0:	56c78793          	addi	a5,a5,1388 # ffffffe00020d018 <nr_tasks>
ffffffe000201ab4:	0007b703          	ld	a4,0(a5)
ffffffe000201ab8:	fe043783          	ld	a5,-32(s0)
ffffffe000201abc:	00e7bc23          	sd	a4,24(a5)
    child->state = TASK_RUNNING;
ffffffe000201ac0:	fe043783          	ld	a5,-32(s0)
ffffffe000201ac4:	0007b023          	sd	zero,0(a5)

    child->mm.mmap = NULL;
ffffffe000201ac8:	fe043783          	ld	a5,-32(s0)
ffffffe000201acc:	0a07b823          	sd	zero,176(a5)

    // Give the child a fresh root page table with the kernel mappings.
    child->pgd = (uint64_t *)alloc_page();
ffffffe000201ad0:	ec1fe0ef          	jal	ffffffe000200990 <alloc_page>
ffffffe000201ad4:	00050713          	mv	a4,a0
ffffffe000201ad8:	fe043783          	ld	a5,-32(s0)
ffffffe000201adc:	0ae7b423          	sd	a4,168(a5)
    if (child->pgd == NULL) {
ffffffe000201ae0:	fe043783          	ld	a5,-32(s0)
ffffffe000201ae4:	0a87b783          	ld	a5,168(a5)
ffffffe000201ae8:	00079c63          	bnez	a5,ffffffe000201b00 <do_fork+0xe8>
        printk("do_fork: cannot allocate child page table\n");
ffffffe000201aec:	00004517          	auipc	a0,0x4
ffffffe000201af0:	75450513          	addi	a0,a0,1876 # ffffffe000206240 <_srodata+0x240>
ffffffe000201af4:	715010ef          	jal	ffffffe000203a08 <printk>
        return (uint64_t)-1;
ffffffe000201af8:	fff00793          	li	a5,-1
ffffffe000201afc:	1300006f          	j	ffffffe000201c2c <do_fork+0x214>
    }
    memcpy(child->pgd, swapper_pg_dir, PGSIZE);
ffffffe000201b00:	fe043783          	ld	a5,-32(s0)
ffffffe000201b04:	0a87b783          	ld	a5,168(a5)
ffffffe000201b08:	00001637          	lui	a2,0x1
ffffffe000201b0c:	0000d597          	auipc	a1,0xd
ffffffe000201b10:	4f458593          	addi	a1,a1,1268 # ffffffe00020f000 <swapper_pg_dir>
ffffffe000201b14:	00078513          	mv	a0,a5
ffffffe000201b18:	080020ef          	jal	ffffffe000203b98 <memcpy>

    if (copy_vmas(child) != 0) {
ffffffe000201b1c:	fe043503          	ld	a0,-32(s0)
ffffffe000201b20:	c75ff0ef          	jal	ffffffe000201794 <copy_vmas>
ffffffe000201b24:	00050793          	mv	a5,a0
ffffffe000201b28:	00078c63          	beqz	a5,ffffffe000201b40 <do_fork+0x128>
        printk("do_fork: cannot copy VMA list\n");
ffffffe000201b2c:	00004517          	auipc	a0,0x4
ffffffe000201b30:	74450513          	addi	a0,a0,1860 # ffffffe000206270 <_srodata+0x270>
ffffffe000201b34:	6d5010ef          	jal	ffffffe000203a08 <printk>
        return (uint64_t)-1;
ffffffe000201b38:	fff00793          	li	a5,-1
ffffffe000201b3c:	0f00006f          	j	ffffffe000201c2c <do_fork+0x214>
    }

    if (copy_mapped_user_pages(child) != 0) {
ffffffe000201b40:	fe043503          	ld	a0,-32(s0)
ffffffe000201b44:	cf9ff0ef          	jal	ffffffe00020183c <copy_mapped_user_pages>
ffffffe000201b48:	00050793          	mv	a5,a0
ffffffe000201b4c:	00078c63          	beqz	a5,ffffffe000201b64 <do_fork+0x14c>
        printk("do_fork: cannot copy mapped user page\n");
ffffffe000201b50:	00004517          	auipc	a0,0x4
ffffffe000201b54:	74050513          	addi	a0,a0,1856 # ffffffe000206290 <_srodata+0x290>
ffffffe000201b58:	6b1010ef          	jal	ffffffe000203a08 <printk>
        return (uint64_t)-1;
ffffffe000201b5c:	fff00793          	li	a5,-1
ffffffe000201b60:	0cc0006f          	j	ffffffe000201c2c <do_fork+0x214>
    }

    struct pt_regs *child_regs =
        (struct pt_regs *)((uint64_t)child + regs_offset);
ffffffe000201b64:	fe043703          	ld	a4,-32(s0)
ffffffe000201b68:	fe843783          	ld	a5,-24(s0)
ffffffe000201b6c:	00f707b3          	add	a5,a4,a5
    struct pt_regs *child_regs =
ffffffe000201b70:	fcf43c23          	sd	a5,-40(s0)

    // Parent's fork() returns the child PID; child's fork() returns 0.
    child_regs->x[10] = 0;
ffffffe000201b74:	fd843783          	ld	a5,-40(s0)
ffffffe000201b78:	0407b823          	sd	zero,80(a5)

    // Resume after the ecall instruction in the child.
    child_regs->sepc += 4;
ffffffe000201b7c:	fd843783          	ld	a5,-40(s0)
ffffffe000201b80:	1007b783          	ld	a5,256(a5)
ffffffe000201b84:	00478713          	addi	a4,a5,4
ffffffe000201b88:	fd843783          	ld	a5,-40(s0)
ffffffe000201b8c:	10e7b023          	sd	a4,256(a5)

    /*
     * entry.S pads the stack by 8 bytes before calling trap_handler.
     * The child resumes at the instruction that removes that padding.
     */
    child->thread.ra = (uint64_t)__ret_from_fork;
ffffffe000201b90:	ffffe717          	auipc	a4,0xffffe
ffffffe000201b94:	6c470713          	addi	a4,a4,1732 # ffffffe000200254 <__ret_from_fork>
ffffffe000201b98:	fe043783          	ld	a5,-32(s0)
ffffffe000201b9c:	02e7b023          	sd	a4,32(a5)
    child->thread.sp = (uint64_t)child_regs - 8;
ffffffe000201ba0:	fd843783          	ld	a5,-40(s0)
ffffffe000201ba4:	ff878713          	addi	a4,a5,-8
ffffffe000201ba8:	fe043783          	ld	a5,-32(s0)
ffffffe000201bac:	02e7b423          	sd	a4,40(a5)

    // The child begins in S-mode trap-return code.
    child->thread.sscratch = 0;
ffffffe000201bb0:	fe043783          	ld	a5,-32(s0)
ffffffe000201bb4:	0a07b023          	sd	zero,160(a5)

    // Publish the fully initialized child to the scheduler.
    task[nr_tasks] = child;
ffffffe000201bb8:	0000b797          	auipc	a5,0xb
ffffffe000201bbc:	46078793          	addi	a5,a5,1120 # ffffffe00020d018 <nr_tasks>
ffffffe000201bc0:	0007b783          	ld	a5,0(a5)
ffffffe000201bc4:	0000b717          	auipc	a4,0xb
ffffffe000201bc8:	48c70713          	addi	a4,a4,1164 # ffffffe00020d050 <task>
ffffffe000201bcc:	00379793          	slli	a5,a5,0x3
ffffffe000201bd0:	00f707b3          	add	a5,a4,a5
ffffffe000201bd4:	fe043703          	ld	a4,-32(s0)
ffffffe000201bd8:	00e7b023          	sd	a4,0(a5)
    nr_tasks++;
ffffffe000201bdc:	0000b797          	auipc	a5,0xb
ffffffe000201be0:	43c78793          	addi	a5,a5,1084 # ffffffe00020d018 <nr_tasks>
ffffffe000201be4:	0007b783          	ld	a5,0(a5)
ffffffe000201be8:	00178713          	addi	a4,a5,1
ffffffe000201bec:	0000b797          	auipc	a5,0xb
ffffffe000201bf0:	42c78793          	addi	a5,a5,1068 # ffffffe00020d018 <nr_tasks>
ffffffe000201bf4:	00e7b023          	sd	a4,0(a5)

    printk("[PID = %lu] forked from [PID = %lu]\n",
ffffffe000201bf8:	fe043783          	ld	a5,-32(s0)
ffffffe000201bfc:	0187b703          	ld	a4,24(a5)
           child->pid, current->pid);
ffffffe000201c00:	0000b797          	auipc	a5,0xb
ffffffe000201c04:	41078793          	addi	a5,a5,1040 # ffffffe00020d010 <current>
ffffffe000201c08:	0007b783          	ld	a5,0(a5)
    printk("[PID = %lu] forked from [PID = %lu]\n",
ffffffe000201c0c:	0187b783          	ld	a5,24(a5)
ffffffe000201c10:	00078613          	mv	a2,a5
ffffffe000201c14:	00070593          	mv	a1,a4
ffffffe000201c18:	00004517          	auipc	a0,0x4
ffffffe000201c1c:	6a050513          	addi	a0,a0,1696 # ffffffe0002062b8 <_srodata+0x2b8>
ffffffe000201c20:	5e9010ef          	jal	ffffffe000203a08 <printk>

    return child->pid;
ffffffe000201c24:	fe043783          	ld	a5,-32(s0)
ffffffe000201c28:	0187b783          	ld	a5,24(a5)
}
ffffffe000201c2c:	00078513          	mv	a0,a5
ffffffe000201c30:	03813083          	ld	ra,56(sp)
ffffffe000201c34:	03013403          	ld	s0,48(sp)
ffffffe000201c38:	04010113          	addi	sp,sp,64
ffffffe000201c3c:	00008067          	ret

ffffffe000201c40 <sbi_ecall>:
    uint64_t arg1,
    uint64_t arg2,
    uint64_t arg3,
    uint64_t arg4,
    uint64_t arg5
) {
ffffffe000201c40:	f9010113          	addi	sp,sp,-112
ffffffe000201c44:	06813423          	sd	s0,104(sp)
ffffffe000201c48:	07010413          	addi	s0,sp,112
ffffffe000201c4c:	fca43423          	sd	a0,-56(s0)
ffffffe000201c50:	fcb43023          	sd	a1,-64(s0)
ffffffe000201c54:	fac43c23          	sd	a2,-72(s0)
ffffffe000201c58:	fad43823          	sd	a3,-80(s0)
ffffffe000201c5c:	fae43423          	sd	a4,-88(s0)
ffffffe000201c60:	faf43023          	sd	a5,-96(s0)
ffffffe000201c64:	f9043c23          	sd	a6,-104(s0)
ffffffe000201c68:	f9143823          	sd	a7,-112(s0)
    register uint64_t a0 asm("a0") = arg0;
ffffffe000201c6c:	fb843503          	ld	a0,-72(s0)
    register uint64_t a1 asm("a1") = arg1;
ffffffe000201c70:	fb043583          	ld	a1,-80(s0)
    register uint64_t a2 asm("a2") = arg2;
ffffffe000201c74:	fa843603          	ld	a2,-88(s0)
    register uint64_t a3 asm("a3") = arg3;
ffffffe000201c78:	fa043683          	ld	a3,-96(s0)
    register uint64_t a4 asm("a4") = arg4;
ffffffe000201c7c:	f9843703          	ld	a4,-104(s0)
    register uint64_t a5 asm("a5") = arg5;
ffffffe000201c80:	f9043783          	ld	a5,-112(s0)
    register uint64_t a6 asm("a6") = fid;
ffffffe000201c84:	fc043803          	ld	a6,-64(s0)
    register uint64_t a7 asm("a7") = eid;
ffffffe000201c88:	fc843883          	ld	a7,-56(s0)

    asm volatile (
ffffffe000201c8c:	00000073          	ecall
        : "r"(a2), "r"(a3), "r"(a4), "r"(a5),
          "r"(a6), "r"(a7)
        : "memory"
    );

    struct sbiret ret = {
ffffffe000201c90:	00050793          	mv	a5,a0
ffffffe000201c94:	fcf43823          	sd	a5,-48(s0)
ffffffe000201c98:	00058793          	mv	a5,a1
ffffffe000201c9c:	fcf43c23          	sd	a5,-40(s0)
        .error = a0,
        .value = a1
    };

    return ret;
ffffffe000201ca0:	fd043783          	ld	a5,-48(s0)
ffffffe000201ca4:	fef43023          	sd	a5,-32(s0)
ffffffe000201ca8:	fd843783          	ld	a5,-40(s0)
ffffffe000201cac:	fef43423          	sd	a5,-24(s0)
ffffffe000201cb0:	fe043703          	ld	a4,-32(s0)
ffffffe000201cb4:	fe843783          	ld	a5,-24(s0)
ffffffe000201cb8:	00070313          	mv	t1,a4
ffffffe000201cbc:	00078393          	mv	t2,a5
ffffffe000201cc0:	00030713          	mv	a4,t1
ffffffe000201cc4:	00038793          	mv	a5,t2
}
ffffffe000201cc8:	00070513          	mv	a0,a4
ffffffe000201ccc:	00078593          	mv	a1,a5
ffffffe000201cd0:	06813403          	ld	s0,104(sp)
ffffffe000201cd4:	07010113          	addi	sp,sp,112
ffffffe000201cd8:	00008067          	ret

ffffffe000201cdc <sbi_debug_console_write_byte>:

struct sbiret sbi_debug_console_write_byte(uint8_t byte) {
ffffffe000201cdc:	fc010113          	addi	sp,sp,-64
ffffffe000201ce0:	02113c23          	sd	ra,56(sp)
ffffffe000201ce4:	02813823          	sd	s0,48(sp)
ffffffe000201ce8:	03213423          	sd	s2,40(sp)
ffffffe000201cec:	03313023          	sd	s3,32(sp)
ffffffe000201cf0:	04010413          	addi	s0,sp,64
ffffffe000201cf4:	00050793          	mv	a5,a0
ffffffe000201cf8:	fcf407a3          	sb	a5,-49(s0)
    return sbi_ecall(
ffffffe000201cfc:	fcf44603          	lbu	a2,-49(s0)
ffffffe000201d00:	00000893          	li	a7,0
ffffffe000201d04:	00000813          	li	a6,0
ffffffe000201d08:	00000793          	li	a5,0
ffffffe000201d0c:	00000713          	li	a4,0
ffffffe000201d10:	00000693          	li	a3,0
ffffffe000201d14:	00200593          	li	a1,2
ffffffe000201d18:	44424537          	lui	a0,0x44424
ffffffe000201d1c:	34e50513          	addi	a0,a0,846 # 4442434e <PHY_SIZE+0x3c42434e>
ffffffe000201d20:	f21ff0ef          	jal	ffffffe000201c40 <sbi_ecall>
ffffffe000201d24:	00050713          	mv	a4,a0
ffffffe000201d28:	00058793          	mv	a5,a1
ffffffe000201d2c:	fce43823          	sd	a4,-48(s0)
ffffffe000201d30:	fcf43c23          	sd	a5,-40(s0)
ffffffe000201d34:	fd043703          	ld	a4,-48(s0)
ffffffe000201d38:	fd843783          	ld	a5,-40(s0)
ffffffe000201d3c:	00070913          	mv	s2,a4
ffffffe000201d40:	00078993          	mv	s3,a5
ffffffe000201d44:	00090713          	mv	a4,s2
ffffffe000201d48:	00098793          	mv	a5,s3
        0x4442434E,   // Debug Console Extension
        0x2,          // Write Byte
        byte,
        0, 0, 0, 0, 0
    );
}
ffffffe000201d4c:	00070513          	mv	a0,a4
ffffffe000201d50:	00078593          	mv	a1,a5
ffffffe000201d54:	03813083          	ld	ra,56(sp)
ffffffe000201d58:	03013403          	ld	s0,48(sp)
ffffffe000201d5c:	02813903          	ld	s2,40(sp)
ffffffe000201d60:	02013983          	ld	s3,32(sp)
ffffffe000201d64:	04010113          	addi	sp,sp,64
ffffffe000201d68:	00008067          	ret

ffffffe000201d6c <sbi_system_reset>:

struct sbiret sbi_system_reset(
    uint32_t reset_type,
    uint32_t reset_reason
) {
ffffffe000201d6c:	fc010113          	addi	sp,sp,-64
ffffffe000201d70:	02113c23          	sd	ra,56(sp)
ffffffe000201d74:	02813823          	sd	s0,48(sp)
ffffffe000201d78:	03213423          	sd	s2,40(sp)
ffffffe000201d7c:	03313023          	sd	s3,32(sp)
ffffffe000201d80:	04010413          	addi	s0,sp,64
ffffffe000201d84:	00050793          	mv	a5,a0
ffffffe000201d88:	00058713          	mv	a4,a1
ffffffe000201d8c:	fcf42623          	sw	a5,-52(s0)
ffffffe000201d90:	00070793          	mv	a5,a4
ffffffe000201d94:	fcf42423          	sw	a5,-56(s0)
    return sbi_ecall(
ffffffe000201d98:	fcc46603          	lwu	a2,-52(s0)
ffffffe000201d9c:	fc846683          	lwu	a3,-56(s0)
ffffffe000201da0:	00000893          	li	a7,0
ffffffe000201da4:	00000813          	li	a6,0
ffffffe000201da8:	00000793          	li	a5,0
ffffffe000201dac:	00000713          	li	a4,0
ffffffe000201db0:	00000593          	li	a1,0
ffffffe000201db4:	53525537          	lui	a0,0x53525
ffffffe000201db8:	35450513          	addi	a0,a0,852 # 53525354 <PHY_SIZE+0x4b525354>
ffffffe000201dbc:	e85ff0ef          	jal	ffffffe000201c40 <sbi_ecall>
ffffffe000201dc0:	00050713          	mv	a4,a0
ffffffe000201dc4:	00058793          	mv	a5,a1
ffffffe000201dc8:	fce43823          	sd	a4,-48(s0)
ffffffe000201dcc:	fcf43c23          	sd	a5,-40(s0)
ffffffe000201dd0:	fd043703          	ld	a4,-48(s0)
ffffffe000201dd4:	fd843783          	ld	a5,-40(s0)
ffffffe000201dd8:	00070913          	mv	s2,a4
ffffffe000201ddc:	00078993          	mv	s3,a5
ffffffe000201de0:	00090713          	mv	a4,s2
ffffffe000201de4:	00098793          	mv	a5,s3
        0x0,          // System Reset function
        reset_type,
        reset_reason,
        0, 0, 0, 0
    );
}
ffffffe000201de8:	00070513          	mv	a0,a4
ffffffe000201dec:	00078593          	mv	a1,a5
ffffffe000201df0:	03813083          	ld	ra,56(sp)
ffffffe000201df4:	03013403          	ld	s0,48(sp)
ffffffe000201df8:	02813903          	ld	s2,40(sp)
ffffffe000201dfc:	02013983          	ld	s3,32(sp)
ffffffe000201e00:	04010113          	addi	sp,sp,64
ffffffe000201e04:	00008067          	ret

ffffffe000201e08 <sbi_set_timer>:

struct sbiret sbi_set_timer(uint64_t stime_value) {
ffffffe000201e08:	fc010113          	addi	sp,sp,-64
ffffffe000201e0c:	02113c23          	sd	ra,56(sp)
ffffffe000201e10:	02813823          	sd	s0,48(sp)
ffffffe000201e14:	03213423          	sd	s2,40(sp)
ffffffe000201e18:	03313023          	sd	s3,32(sp)
ffffffe000201e1c:	04010413          	addi	s0,sp,64
ffffffe000201e20:	fca43423          	sd	a0,-56(s0)
    return sbi_ecall(
ffffffe000201e24:	00000893          	li	a7,0
ffffffe000201e28:	00000813          	li	a6,0
ffffffe000201e2c:	00000793          	li	a5,0
ffffffe000201e30:	00000713          	li	a4,0
ffffffe000201e34:	00000693          	li	a3,0
ffffffe000201e38:	fc843603          	ld	a2,-56(s0)
ffffffe000201e3c:	00000593          	li	a1,0
ffffffe000201e40:	54495537          	lui	a0,0x54495
ffffffe000201e44:	d4550513          	addi	a0,a0,-699 # 54494d45 <PHY_SIZE+0x4c494d45>
ffffffe000201e48:	df9ff0ef          	jal	ffffffe000201c40 <sbi_ecall>
ffffffe000201e4c:	00050713          	mv	a4,a0
ffffffe000201e50:	00058793          	mv	a5,a1
ffffffe000201e54:	fce43823          	sd	a4,-48(s0)
ffffffe000201e58:	fcf43c23          	sd	a5,-40(s0)
ffffffe000201e5c:	fd043703          	ld	a4,-48(s0)
ffffffe000201e60:	fd843783          	ld	a5,-40(s0)
ffffffe000201e64:	00070913          	mv	s2,a4
ffffffe000201e68:	00078993          	mv	s3,a5
ffffffe000201e6c:	00090713          	mv	a4,s2
ffffffe000201e70:	00098793          	mv	a5,s3
        0x54494D45,
        0,
        stime_value,
        0, 0, 0, 0, 0
        );
}
ffffffe000201e74:	00070513          	mv	a0,a4
ffffffe000201e78:	00078593          	mv	a1,a5
ffffffe000201e7c:	03813083          	ld	ra,56(sp)
ffffffe000201e80:	03013403          	ld	s0,48(sp)
ffffffe000201e84:	02813903          	ld	s2,40(sp)
ffffffe000201e88:	02013983          	ld	s3,32(sp)
ffffffe000201e8c:	04010113          	addi	sp,sp,64
ffffffe000201e90:	00008067          	ret

ffffffe000201e94 <sbi_debug_console_read>:

struct sbiret sbi_debug_console_read(uint64_t num_bytes, uint64_t base_addr_lo, uint64_t base_addr_hi) {
ffffffe000201e94:	fb010113          	addi	sp,sp,-80
ffffffe000201e98:	04113423          	sd	ra,72(sp)
ffffffe000201e9c:	04813023          	sd	s0,64(sp)
ffffffe000201ea0:	03213c23          	sd	s2,56(sp)
ffffffe000201ea4:	03313823          	sd	s3,48(sp)
ffffffe000201ea8:	05010413          	addi	s0,sp,80
ffffffe000201eac:	fca43423          	sd	a0,-56(s0)
ffffffe000201eb0:	fcb43023          	sd	a1,-64(s0)
ffffffe000201eb4:	fac43c23          	sd	a2,-72(s0)
    return sbi_ecall(
ffffffe000201eb8:	00000893          	li	a7,0
ffffffe000201ebc:	00000813          	li	a6,0
ffffffe000201ec0:	00000793          	li	a5,0
ffffffe000201ec4:	fb843703          	ld	a4,-72(s0)
ffffffe000201ec8:	fc043683          	ld	a3,-64(s0)
ffffffe000201ecc:	fc843603          	ld	a2,-56(s0)
ffffffe000201ed0:	00100593          	li	a1,1
ffffffe000201ed4:	44424537          	lui	a0,0x44424
ffffffe000201ed8:	34e50513          	addi	a0,a0,846 # 4442434e <PHY_SIZE+0x3c42434e>
ffffffe000201edc:	d65ff0ef          	jal	ffffffe000201c40 <sbi_ecall>
ffffffe000201ee0:	00050713          	mv	a4,a0
ffffffe000201ee4:	00058793          	mv	a5,a1
ffffffe000201ee8:	fce43823          	sd	a4,-48(s0)
ffffffe000201eec:	fcf43c23          	sd	a5,-40(s0)
ffffffe000201ef0:	fd043703          	ld	a4,-48(s0)
ffffffe000201ef4:	fd843783          	ld	a5,-40(s0)
ffffffe000201ef8:	00070913          	mv	s2,a4
ffffffe000201efc:	00078993          	mv	s3,a5
ffffffe000201f00:	00090713          	mv	a4,s2
ffffffe000201f04:	00098793          	mv	a5,s3
	num_bytes,
	base_addr_lo,
	base_addr_hi,
	0, 0, 0
	);
}
ffffffe000201f08:	00070513          	mv	a0,a4
ffffffe000201f0c:	00078593          	mv	a1,a5
ffffffe000201f10:	04813083          	ld	ra,72(sp)
ffffffe000201f14:	04013403          	ld	s0,64(sp)
ffffffe000201f18:	03813903          	ld	s2,56(sp)
ffffffe000201f1c:	03013983          	ld	s3,48(sp)
ffffffe000201f20:	05010113          	addi	sp,sp,80
ffffffe000201f24:	00008067          	ret

ffffffe000201f28 <sys_write>:
#include "printk.h"
#include "proc.h"
#include "fs.h"

int64_t sys_write(unsigned int fd, const char *buf, size_t count)
{
ffffffe000201f28:	fc010113          	addi	sp,sp,-64
ffffffe000201f2c:	02113c23          	sd	ra,56(sp)
ffffffe000201f30:	02813823          	sd	s0,48(sp)
ffffffe000201f34:	04010413          	addi	s0,sp,64
ffffffe000201f38:	00050793          	mv	a5,a0
ffffffe000201f3c:	fcb43823          	sd	a1,-48(s0)
ffffffe000201f40:	fcc43423          	sd	a2,-56(s0)
ffffffe000201f44:	fcf42e23          	sw	a5,-36(s0)
    int64_t ret;
    struct file *file = &(current->files->fd_array[fd]);
ffffffe000201f48:	0000b797          	auipc	a5,0xb
ffffffe000201f4c:	0c878793          	addi	a5,a5,200 # ffffffe00020d010 <current>
ffffffe000201f50:	0007b783          	ld	a5,0(a5)
ffffffe000201f54:	0b87b683          	ld	a3,184(a5)
ffffffe000201f58:	fdc46703          	lwu	a4,-36(s0)
ffffffe000201f5c:	00070793          	mv	a5,a4
ffffffe000201f60:	00479793          	slli	a5,a5,0x4
ffffffe000201f64:	00e787b3          	add	a5,a5,a4
ffffffe000201f68:	00379793          	slli	a5,a5,0x3
ffffffe000201f6c:	00f687b3          	add	a5,a3,a5
ffffffe000201f70:	fef43423          	sd	a5,-24(s0)
    if (file->opened == 0) {
ffffffe000201f74:	fe843783          	ld	a5,-24(s0)
ffffffe000201f78:	0007a783          	lw	a5,0(a5)
ffffffe000201f7c:	00079c63          	bnez	a5,ffffffe000201f94 <sys_write+0x6c>
	printk("file not opened\n");
ffffffe000201f80:	00004517          	auipc	a0,0x4
ffffffe000201f84:	36050513          	addi	a0,a0,864 # ffffffe0002062e0 <_srodata+0x2e0>
ffffffe000201f88:	281010ef          	jal	ffffffe000203a08 <printk>
	return ERROR_FILE_NOT_OPEN;
ffffffe000201f8c:	0ff00793          	li	a5,255
ffffffe000201f90:	03c0006f          	j	ffffffe000201fcc <sys_write+0xa4>
    } else {
	if (file->perms & FILE_WRITABLE) {
ffffffe000201f94:	fe843783          	ld	a5,-24(s0)
ffffffe000201f98:	0047a783          	lw	a5,4(a5)
ffffffe000201f9c:	0027f793          	andi	a5,a5,2
ffffffe000201fa0:	0007879b          	sext.w	a5,a5
ffffffe000201fa4:	02078463          	beqz	a5,ffffffe000201fcc <sys_write+0xa4>
	ret = file->write(file, buf, count);
ffffffe000201fa8:	fe843783          	ld	a5,-24(s0)
ffffffe000201fac:	0287b783          	ld	a5,40(a5)
ffffffe000201fb0:	fc843603          	ld	a2,-56(s0)
ffffffe000201fb4:	fd043583          	ld	a1,-48(s0)
ffffffe000201fb8:	fe843503          	ld	a0,-24(s0)
ffffffe000201fbc:	000780e7          	jalr	a5
ffffffe000201fc0:	fea43023          	sd	a0,-32(s0)
	return ret;
ffffffe000201fc4:	fe043783          	ld	a5,-32(s0)
ffffffe000201fc8:	0040006f          	j	ffffffe000201fcc <sys_write+0xa4>
    	}
    }
}
ffffffe000201fcc:	00078513          	mv	a0,a5
ffffffe000201fd0:	03813083          	ld	ra,56(sp)
ffffffe000201fd4:	03013403          	ld	s0,48(sp)
ffffffe000201fd8:	04010113          	addi	sp,sp,64
ffffffe000201fdc:	00008067          	ret

ffffffe000201fe0 <sys_getpid>:

int64_t sys_getpid(void)
{
ffffffe000201fe0:	ff010113          	addi	sp,sp,-16
ffffffe000201fe4:	00813423          	sd	s0,8(sp)
ffffffe000201fe8:	01010413          	addi	s0,sp,16
    return (int64_t)current->pid;
ffffffe000201fec:	0000b797          	auipc	a5,0xb
ffffffe000201ff0:	02478793          	addi	a5,a5,36 # ffffffe00020d010 <current>
ffffffe000201ff4:	0007b783          	ld	a5,0(a5)
ffffffe000201ff8:	0187b783          	ld	a5,24(a5)
}
ffffffe000201ffc:	00078513          	mv	a0,a5
ffffffe000202000:	00813403          	ld	s0,8(sp)
ffffffe000202004:	01010113          	addi	sp,sp,16
ffffffe000202008:	00008067          	ret

ffffffe00020200c <sys_read>:

int64_t sys_read(unsigned int fd, char *buf, size_t count) {
ffffffe00020200c:	fc010113          	addi	sp,sp,-64
ffffffe000202010:	02113c23          	sd	ra,56(sp)
ffffffe000202014:	02813823          	sd	s0,48(sp)
ffffffe000202018:	04010413          	addi	s0,sp,64
ffffffe00020201c:	00050793          	mv	a5,a0
ffffffe000202020:	fcb43823          	sd	a1,-48(s0)
ffffffe000202024:	fcc43423          	sd	a2,-56(s0)
ffffffe000202028:	fcf42e23          	sw	a5,-36(s0)
    int64_t ret;
    struct file *file = &(current->files->fd_array[fd]);
ffffffe00020202c:	0000b797          	auipc	a5,0xb
ffffffe000202030:	fe478793          	addi	a5,a5,-28 # ffffffe00020d010 <current>
ffffffe000202034:	0007b783          	ld	a5,0(a5)
ffffffe000202038:	0b87b683          	ld	a3,184(a5)
ffffffe00020203c:	fdc46703          	lwu	a4,-36(s0)
ffffffe000202040:	00070793          	mv	a5,a4
ffffffe000202044:	00479793          	slli	a5,a5,0x4
ffffffe000202048:	00e787b3          	add	a5,a5,a4
ffffffe00020204c:	00379793          	slli	a5,a5,0x3
ffffffe000202050:	00f687b3          	add	a5,a3,a5
ffffffe000202054:	fef43423          	sd	a5,-24(s0)
    if (file->opened == 0) {
ffffffe000202058:	fe843783          	ld	a5,-24(s0)
ffffffe00020205c:	0007a783          	lw	a5,0(a5)
ffffffe000202060:	00079c63          	bnez	a5,ffffffe000202078 <sys_read+0x6c>
	printk("file not opened\n");
ffffffe000202064:	00004517          	auipc	a0,0x4
ffffffe000202068:	27c50513          	addi	a0,a0,636 # ffffffe0002062e0 <_srodata+0x2e0>
ffffffe00020206c:	19d010ef          	jal	ffffffe000203a08 <printk>
	return ERROR_FILE_NOT_OPEN;
ffffffe000202070:	0ff00793          	li	a5,255
ffffffe000202074:	03c0006f          	j	ffffffe0002020b0 <sys_read+0xa4>
    } else {
	if (file->perms & FILE_READABLE) {
ffffffe000202078:	fe843783          	ld	a5,-24(s0)
ffffffe00020207c:	0047a783          	lw	a5,4(a5)
ffffffe000202080:	0017f793          	andi	a5,a5,1
ffffffe000202084:	0007879b          	sext.w	a5,a5
ffffffe000202088:	02078463          	beqz	a5,ffffffe0002020b0 <sys_read+0xa4>
	    ret = file->read(file, buf, count);
ffffffe00020208c:	fe843783          	ld	a5,-24(s0)
ffffffe000202090:	0307b783          	ld	a5,48(a5)
ffffffe000202094:	fc843603          	ld	a2,-56(s0)
ffffffe000202098:	fd043583          	ld	a1,-48(s0)
ffffffe00020209c:	fe843503          	ld	a0,-24(s0)
ffffffe0002020a0:	000780e7          	jalr	a5
ffffffe0002020a4:	fea43023          	sd	a0,-32(s0)
	    return ret;
ffffffe0002020a8:	fe043783          	ld	a5,-32(s0)
ffffffe0002020ac:	0040006f          	j	ffffffe0002020b0 <sys_read+0xa4>
	}
    }
}
ffffffe0002020b0:	00078513          	mv	a0,a5
ffffffe0002020b4:	03813083          	ld	ra,56(sp)
ffffffe0002020b8:	03013403          	ld	s0,48(sp)
ffffffe0002020bc:	04010113          	addi	sp,sp,64
ffffffe0002020c0:	00008067          	ret

ffffffe0002020c4 <page_fault_error>:

void clock_set_next_event(void);

static void page_fault_error(uint64_t cause, uint64_t sepc, uint64_t stval,
                             const char *reason)
{
ffffffe0002020c4:	fd010113          	addi	sp,sp,-48
ffffffe0002020c8:	02113423          	sd	ra,40(sp)
ffffffe0002020cc:	02813023          	sd	s0,32(sp)
ffffffe0002020d0:	03010413          	addi	s0,sp,48
ffffffe0002020d4:	fea43423          	sd	a0,-24(s0)
ffffffe0002020d8:	feb43023          	sd	a1,-32(s0)
ffffffe0002020dc:	fcc43c23          	sd	a2,-40(s0)
ffffffe0002020e0:	fcd43823          	sd	a3,-48(s0)
    printk("page fault error: %s, cause=%lu, sepc=%lx, stval=%lx\n",
ffffffe0002020e4:	fd843703          	ld	a4,-40(s0)
ffffffe0002020e8:	fe043683          	ld	a3,-32(s0)
ffffffe0002020ec:	fe843603          	ld	a2,-24(s0)
ffffffe0002020f0:	fd043583          	ld	a1,-48(s0)
ffffffe0002020f4:	00004517          	auipc	a0,0x4
ffffffe0002020f8:	20450513          	addi	a0,a0,516 # ffffffe0002062f8 <_srodata+0x2f8>
ffffffe0002020fc:	10d010ef          	jal	ffffffe000203a08 <printk>
           reason, cause, sepc, stval);

    while (1) {
ffffffe000202100:	00000013          	nop
ffffffe000202104:	ffdff06f          	j	ffffffe000202100 <page_fault_error+0x3c>

ffffffe000202108 <do_page_fault>:
    }
}

void do_page_fault(struct pt_regs *regs)
{
ffffffe000202108:	f6010113          	addi	sp,sp,-160
ffffffe00020210c:	08113c23          	sd	ra,152(sp)
ffffffe000202110:	08813823          	sd	s0,144(sp)
ffffffe000202114:	0a010413          	addi	s0,sp,160
ffffffe000202118:	f6a43423          	sd	a0,-152(s0)
    uint64_t scause;
    uint64_t stval;

    asm volatile("csrr %0, scause" : "=r"(scause));
ffffffe00020211c:	142027f3          	csrr	a5,scause
ffffffe000202120:	fef43023          	sd	a5,-32(s0)
    asm volatile("csrr %0, stval" : "=r"(stval));
ffffffe000202124:	143027f3          	csrr	a5,stval
ffffffe000202128:	fcf43c23          	sd	a5,-40(s0)

    uint64_t cause = scause & 0x7fffffffffffffffUL;
ffffffe00020212c:	fe043703          	ld	a4,-32(s0)
ffffffe000202130:	fff00793          	li	a5,-1
ffffffe000202134:	0017d793          	srli	a5,a5,0x1
ffffffe000202138:	00f777b3          	and	a5,a4,a5
ffffffe00020213c:	fcf43823          	sd	a5,-48(s0)
    uint64_t bad_address = stval;
ffffffe000202140:	fd843783          	ld	a5,-40(s0)
ffffffe000202144:	fcf43423          	sd	a5,-56(s0)
    printk("[PF] pid=%lu cause=%lu pc=%lx addr=%lx\n",
       current->pid, cause, regs->sepc, bad_address);
ffffffe000202148:	0000b797          	auipc	a5,0xb
ffffffe00020214c:	ec878793          	addi	a5,a5,-312 # ffffffe00020d010 <current>
ffffffe000202150:	0007b783          	ld	a5,0(a5)
    printk("[PF] pid=%lu cause=%lu pc=%lx addr=%lx\n",
ffffffe000202154:	0187b583          	ld	a1,24(a5)
ffffffe000202158:	f6843783          	ld	a5,-152(s0)
ffffffe00020215c:	1007b783          	ld	a5,256(a5)
ffffffe000202160:	fc843703          	ld	a4,-56(s0)
ffffffe000202164:	00078693          	mv	a3,a5
ffffffe000202168:	fd043603          	ld	a2,-48(s0)
ffffffe00020216c:	00004517          	auipc	a0,0x4
ffffffe000202170:	1c450513          	addi	a0,a0,452 # ffffffe000206330 <_srodata+0x330>
ffffffe000202174:	095010ef          	jal	ffffffe000203a08 <printk>

    struct vm_area_struct *vma =
        find_vma(&current->mm, bad_address);
ffffffe000202178:	0000b797          	auipc	a5,0xb
ffffffe00020217c:	e9878793          	addi	a5,a5,-360 # ffffffe00020d010 <current>
ffffffe000202180:	0007b783          	ld	a5,0(a5)
ffffffe000202184:	0b078793          	addi	a5,a5,176
ffffffe000202188:	fc843583          	ld	a1,-56(s0)
ffffffe00020218c:	00078513          	mv	a0,a5
ffffffe000202190:	b58ff0ef          	jal	ffffffe0002014e8 <find_vma>
ffffffe000202194:	fca43023          	sd	a0,-64(s0)

    if (vma == NULL) {
ffffffe000202198:	fc043783          	ld	a5,-64(s0)
ffffffe00020219c:	02079263          	bnez	a5,ffffffe0002021c0 <do_page_fault+0xb8>
        page_fault_error(cause, regs->sepc, bad_address,
ffffffe0002021a0:	f6843783          	ld	a5,-152(s0)
ffffffe0002021a4:	1007b783          	ld	a5,256(a5)
ffffffe0002021a8:	00004697          	auipc	a3,0x4
ffffffe0002021ac:	1b068693          	addi	a3,a3,432 # ffffffe000206358 <_srodata+0x358>
ffffffe0002021b0:	fc843603          	ld	a2,-56(s0)
ffffffe0002021b4:	00078593          	mv	a1,a5
ffffffe0002021b8:	fd043503          	ld	a0,-48(s0)
ffffffe0002021bc:	f09ff0ef          	jal	ffffffe0002020c4 <page_fault_error>
                         "address is outside all VMAs");
    }

    // Check that the VMA permits the access that caused the fault.
    if ((cause == 12 && !(vma->vm_flags & VM_EXEC)) ||
ffffffe0002021c0:	fd043703          	ld	a4,-48(s0)
ffffffe0002021c4:	00c00793          	li	a5,12
ffffffe0002021c8:	00f71a63          	bne	a4,a5,ffffffe0002021dc <do_page_fault+0xd4>
ffffffe0002021cc:	fc043783          	ld	a5,-64(s0)
ffffffe0002021d0:	0287b783          	ld	a5,40(a5)
ffffffe0002021d4:	0087f793          	andi	a5,a5,8
ffffffe0002021d8:	02078e63          	beqz	a5,ffffffe000202214 <do_page_fault+0x10c>
ffffffe0002021dc:	fd043703          	ld	a4,-48(s0)
ffffffe0002021e0:	00d00793          	li	a5,13
ffffffe0002021e4:	00f71a63          	bne	a4,a5,ffffffe0002021f8 <do_page_fault+0xf0>
        (cause == 13 && !(vma->vm_flags & VM_READ)) ||
ffffffe0002021e8:	fc043783          	ld	a5,-64(s0)
ffffffe0002021ec:	0287b783          	ld	a5,40(a5)
ffffffe0002021f0:	0027f793          	andi	a5,a5,2
ffffffe0002021f4:	02078063          	beqz	a5,ffffffe000202214 <do_page_fault+0x10c>
ffffffe0002021f8:	fd043703          	ld	a4,-48(s0)
ffffffe0002021fc:	00f00793          	li	a5,15
ffffffe000202200:	02f71a63          	bne	a4,a5,ffffffe000202234 <do_page_fault+0x12c>
        (cause == 15 && !(vma->vm_flags & VM_WRITE))) {
ffffffe000202204:	fc043783          	ld	a5,-64(s0)
ffffffe000202208:	0287b783          	ld	a5,40(a5)
ffffffe00020220c:	0047f793          	andi	a5,a5,4
ffffffe000202210:	02079263          	bnez	a5,ffffffe000202234 <do_page_fault+0x12c>
        page_fault_error(cause, regs->sepc, bad_address,
ffffffe000202214:	f6843783          	ld	a5,-152(s0)
ffffffe000202218:	1007b783          	ld	a5,256(a5)
ffffffe00020221c:	00004697          	auipc	a3,0x4
ffffffe000202220:	15c68693          	addi	a3,a3,348 # ffffffe000206378 <_srodata+0x378>
ffffffe000202224:	fc843603          	ld	a2,-56(s0)
ffffffe000202228:	00078593          	mv	a1,a5
ffffffe00020222c:	fd043503          	ld	a0,-48(s0)
ffffffe000202230:	e95ff0ef          	jal	ffffffe0002020c4 <page_fault_error>
                         "access not permitted by VMA");
    }

    // Allocate and zero the faulting page.
    uint64_t page_va = PGROUNDDOWN(bad_address);
ffffffe000202234:	fc843703          	ld	a4,-56(s0)
ffffffe000202238:	fffff7b7          	lui	a5,0xfffff
ffffffe00020223c:	00f777b3          	and	a5,a4,a5
ffffffe000202240:	faf43c23          	sd	a5,-72(s0)
    void *page = alloc_page();
ffffffe000202244:	f4cfe0ef          	jal	ffffffe000200990 <alloc_page>
ffffffe000202248:	faa43823          	sd	a0,-80(s0)

    if (page == NULL) {
ffffffe00020224c:	fb043783          	ld	a5,-80(s0)
ffffffe000202250:	02079263          	bnez	a5,ffffffe000202274 <do_page_fault+0x16c>
        page_fault_error(cause, regs->sepc, bad_address,
ffffffe000202254:	f6843783          	ld	a5,-152(s0)
ffffffe000202258:	1007b783          	ld	a5,256(a5) # fffffffffffff100 <VM_END+0xfffff100>
ffffffe00020225c:	00004697          	auipc	a3,0x4
ffffffe000202260:	13c68693          	addi	a3,a3,316 # ffffffe000206398 <_srodata+0x398>
ffffffe000202264:	fc843603          	ld	a2,-56(s0)
ffffffe000202268:	00078593          	mv	a1,a5
ffffffe00020226c:	fd043503          	ld	a0,-48(s0)
ffffffe000202270:	e55ff0ef          	jal	ffffffe0002020c4 <page_fault_error>
                         "could not allocate page");
    }

    memset(page, 0, PGSIZE);
ffffffe000202274:	00001637          	lui	a2,0x1
ffffffe000202278:	00000593          	li	a1,0
ffffffe00020227c:	fb043503          	ld	a0,-80(s0)
ffffffe000202280:	0a9010ef          	jal	ffffffe000203b28 <memset>

    // For ELF-backed VMAs, copy the part of the segment that overlaps
    // this page's file-backed range. The rest stays zero-filled.
    if (!(vma->vm_flags & VM_ANON)) {
ffffffe000202284:	fc043783          	ld	a5,-64(s0)
ffffffe000202288:	0287b783          	ld	a5,40(a5)
ffffffe00020228c:	0017f793          	andi	a5,a5,1
ffffffe000202290:	0c079863          	bnez	a5,ffffffe000202360 <do_page_fault+0x258>
        uint64_t page_end = page_va + PGSIZE;
ffffffe000202294:	fb843703          	ld	a4,-72(s0)
ffffffe000202298:	000017b7          	lui	a5,0x1
ffffffe00020229c:	00f707b3          	add	a5,a4,a5
ffffffe0002022a0:	faf43423          	sd	a5,-88(s0)
        uint64_t file_end = vma->vm_start + vma->vm_filesz;
ffffffe0002022a4:	fc043783          	ld	a5,-64(s0)
ffffffe0002022a8:	0087b703          	ld	a4,8(a5) # 1008 <PGSIZE+0x8>
ffffffe0002022ac:	fc043783          	ld	a5,-64(s0)
ffffffe0002022b0:	0387b783          	ld	a5,56(a5)
ffffffe0002022b4:	00f707b3          	add	a5,a4,a5
ffffffe0002022b8:	faf43023          	sd	a5,-96(s0)

        uint64_t copy_start =
            (page_va > vma->vm_start) ? page_va : vma->vm_start;
ffffffe0002022bc:	fc043783          	ld	a5,-64(s0)
ffffffe0002022c0:	0087b703          	ld	a4,8(a5)
        uint64_t copy_start =
ffffffe0002022c4:	fb843783          	ld	a5,-72(s0)
ffffffe0002022c8:	00e7f463          	bgeu	a5,a4,ffffffe0002022d0 <do_page_fault+0x1c8>
ffffffe0002022cc:	00070793          	mv	a5,a4
ffffffe0002022d0:	f8f43c23          	sd	a5,-104(s0)
        uint64_t copy_end =
ffffffe0002022d4:	fa843703          	ld	a4,-88(s0)
ffffffe0002022d8:	fa043783          	ld	a5,-96(s0)
ffffffe0002022dc:	00f77463          	bgeu	a4,a5,ffffffe0002022e4 <do_page_fault+0x1dc>
ffffffe0002022e0:	00070793          	mv	a5,a4
ffffffe0002022e4:	f8f43823          	sd	a5,-112(s0)
            (page_end < file_end) ? page_end : file_end;

        if (copy_start < copy_end) {
ffffffe0002022e8:	f9843703          	ld	a4,-104(s0)
ffffffe0002022ec:	f9043783          	ld	a5,-112(s0)
ffffffe0002022f0:	06f77863          	bgeu	a4,a5,ffffffe000202360 <do_page_fault+0x258>
            uint64_t source_offset =
                vma->vm_pgoff + (copy_start - vma->vm_start);
ffffffe0002022f4:	fc043783          	ld	a5,-64(s0)
ffffffe0002022f8:	0307b703          	ld	a4,48(a5)
ffffffe0002022fc:	fc043783          	ld	a5,-64(s0)
ffffffe000202300:	0087b783          	ld	a5,8(a5)
ffffffe000202304:	f9843683          	ld	a3,-104(s0)
ffffffe000202308:	40f687b3          	sub	a5,a3,a5
            uint64_t source_offset =
ffffffe00020230c:	00f707b3          	add	a5,a4,a5
ffffffe000202310:	f8f43423          	sd	a5,-120(s0)
            uint64_t dest_offset = copy_start - page_va;
ffffffe000202314:	f9843703          	ld	a4,-104(s0)
ffffffe000202318:	fb843783          	ld	a5,-72(s0)
ffffffe00020231c:	40f707b3          	sub	a5,a4,a5
ffffffe000202320:	f8f43023          	sd	a5,-128(s0)
            uint64_t copy_len = copy_end - copy_start;
ffffffe000202324:	f9043703          	ld	a4,-112(s0)
ffffffe000202328:	f9843783          	ld	a5,-104(s0)
ffffffe00020232c:	40f707b3          	sub	a5,a4,a5
ffffffe000202330:	f6f43c23          	sd	a5,-136(s0)

            memcpy((char *)page + dest_offset,
ffffffe000202334:	fb043703          	ld	a4,-80(s0)
ffffffe000202338:	f8043783          	ld	a5,-128(s0)
ffffffe00020233c:	00f706b3          	add	a3,a4,a5
ffffffe000202340:	f8843703          	ld	a4,-120(s0)
ffffffe000202344:	00007797          	auipc	a5,0x7
ffffffe000202348:	cbc78793          	addi	a5,a5,-836 # ffffffe000209000 <_sramdisk>
ffffffe00020234c:	00f707b3          	add	a5,a4,a5
ffffffe000202350:	f7843603          	ld	a2,-136(s0)
ffffffe000202354:	00078593          	mv	a1,a5
ffffffe000202358:	00068513          	mv	a0,a3
ffffffe00020235c:	03d010ef          	jal	ffffffe000203b98 <memcpy>
                   copy_len);
        }
    }

    // Convert VMA permissions to PTE permissions.
    uint64_t perm = PTE_V | PTE_U;
ffffffe000202360:	01100793          	li	a5,17
ffffffe000202364:	fef43423          	sd	a5,-24(s0)

    if (vma->vm_flags & VM_READ)  perm |= PTE_R;
ffffffe000202368:	fc043783          	ld	a5,-64(s0)
ffffffe00020236c:	0287b783          	ld	a5,40(a5)
ffffffe000202370:	0027f793          	andi	a5,a5,2
ffffffe000202374:	00078863          	beqz	a5,ffffffe000202384 <do_page_fault+0x27c>
ffffffe000202378:	fe843783          	ld	a5,-24(s0)
ffffffe00020237c:	0027e793          	ori	a5,a5,2
ffffffe000202380:	fef43423          	sd	a5,-24(s0)
    if (vma->vm_flags & VM_WRITE) perm |= PTE_W;
ffffffe000202384:	fc043783          	ld	a5,-64(s0)
ffffffe000202388:	0287b783          	ld	a5,40(a5)
ffffffe00020238c:	0047f793          	andi	a5,a5,4
ffffffe000202390:	00078863          	beqz	a5,ffffffe0002023a0 <do_page_fault+0x298>
ffffffe000202394:	fe843783          	ld	a5,-24(s0)
ffffffe000202398:	0047e793          	ori	a5,a5,4
ffffffe00020239c:	fef43423          	sd	a5,-24(s0)
    if (vma->vm_flags & VM_EXEC)  perm |= PTE_X;
ffffffe0002023a0:	fc043783          	ld	a5,-64(s0)
ffffffe0002023a4:	0287b783          	ld	a5,40(a5)
ffffffe0002023a8:	0087f793          	andi	a5,a5,8
ffffffe0002023ac:	00078863          	beqz	a5,ffffffe0002023bc <do_page_fault+0x2b4>
ffffffe0002023b0:	fe843783          	ld	a5,-24(s0)
ffffffe0002023b4:	0087e793          	ori	a5,a5,8
ffffffe0002023b8:	fef43423          	sd	a5,-24(s0)

    // alloc_page() returns a kernel virtual address; create_mapping()
    // expects a physical address.
    uint64_t page_pa = (uint64_t)page - PA2VA_OFFSET;
ffffffe0002023bc:	fb043703          	ld	a4,-80(s0)
ffffffe0002023c0:	04100793          	li	a5,65
ffffffe0002023c4:	01f79793          	slli	a5,a5,0x1f
ffffffe0002023c8:	00f707b3          	add	a5,a4,a5
ffffffe0002023cc:	f6f43823          	sd	a5,-144(s0)

    create_mapping(current->pgd, page_va, page_pa, PGSIZE, perm);
ffffffe0002023d0:	0000b797          	auipc	a5,0xb
ffffffe0002023d4:	c4078793          	addi	a5,a5,-960 # ffffffe00020d010 <current>
ffffffe0002023d8:	0007b783          	ld	a5,0(a5)
ffffffe0002023dc:	0a87b783          	ld	a5,168(a5)
ffffffe0002023e0:	fe843703          	ld	a4,-24(s0)
ffffffe0002023e4:	000016b7          	lui	a3,0x1
ffffffe0002023e8:	f7043603          	ld	a2,-144(s0)
ffffffe0002023ec:	fb843583          	ld	a1,-72(s0)
ffffffe0002023f0:	00078513          	mv	a0,a5
ffffffe0002023f4:	468000ef          	jal	ffffffe00020285c <create_mapping>
    printk("[PF] mapped va=%lx pa=%lx perm=%lx\n",
ffffffe0002023f8:	fe843683          	ld	a3,-24(s0)
ffffffe0002023fc:	f7043603          	ld	a2,-144(s0)
ffffffe000202400:	fb843583          	ld	a1,-72(s0)
ffffffe000202404:	00004517          	auipc	a0,0x4
ffffffe000202408:	fac50513          	addi	a0,a0,-84 # ffffffe0002063b0 <_srodata+0x3b0>
ffffffe00020240c:	5fc010ef          	jal	ffffffe000203a08 <printk>
       page_va, page_pa, perm);
    // Leave regs->sepc unchanged so the faulting instruction is retried.
}
ffffffe000202410:	00000013          	nop
ffffffe000202414:	09813083          	ld	ra,152(sp)
ffffffe000202418:	09013403          	ld	s0,144(sp)
ffffffe00020241c:	0a010113          	addi	sp,sp,160
ffffffe000202420:	00008067          	ret

ffffffe000202424 <trap_handler>:

void trap_handler(uint64_t scause, uint64_t sepc, struct pt_regs *regs) {
ffffffe000202424:	fb010113          	addi	sp,sp,-80
ffffffe000202428:	04113423          	sd	ra,72(sp)
ffffffe00020242c:	04813023          	sd	s0,64(sp)
ffffffe000202430:	05010413          	addi	s0,sp,80
ffffffe000202434:	fca43423          	sd	a0,-56(s0)
ffffffe000202438:	fcb43023          	sd	a1,-64(s0)
ffffffe00020243c:	fac43c23          	sd	a2,-72(s0)
    uint64_t is_interrupt = scause >> 63;
ffffffe000202440:	fc843783          	ld	a5,-56(s0)
ffffffe000202444:	03f7d793          	srli	a5,a5,0x3f
ffffffe000202448:	fef43423          	sd	a5,-24(s0)
    uint64_t cause = scause & 0x7fffffffffffffffUL;
ffffffe00020244c:	fc843703          	ld	a4,-56(s0)
ffffffe000202450:	fff00793          	li	a5,-1
ffffffe000202454:	0017d793          	srli	a5,a5,0x1
ffffffe000202458:	00f777b3          	and	a5,a4,a5
ffffffe00020245c:	fef43023          	sd	a5,-32(s0)
   
    if (is_interrupt) {
ffffffe000202460:	fe843783          	ld	a5,-24(s0)
ffffffe000202464:	02078a63          	beqz	a5,ffffffe000202498 <trap_handler+0x74>
        if (cause == 5) {  // Supervisor timer interrupt
ffffffe000202468:	fe043703          	ld	a4,-32(s0)
ffffffe00020246c:	00500793          	li	a5,5
ffffffe000202470:	00f71863          	bne	a4,a5,ffffffe000202480 <trap_handler+0x5c>
            clock_set_next_event();
ffffffe000202474:	eb9fd0ef          	jal	ffffffe00020032c <clock_set_next_event>
            do_timer();
ffffffe000202478:	859fe0ef          	jal	ffffffe000200cd0 <do_timer>
        } else {
            printk("Unexpected interrupt: scause = %lx, sepc = %lx\n",
                   scause, sepc);
        }
        return;
ffffffe00020247c:	1c40006f          	j	ffffffe000202640 <trap_handler+0x21c>
            printk("Unexpected interrupt: scause = %lx, sepc = %lx\n",
ffffffe000202480:	fc043603          	ld	a2,-64(s0)
ffffffe000202484:	fc843583          	ld	a1,-56(s0)
ffffffe000202488:	00004517          	auipc	a0,0x4
ffffffe00020248c:	f5050513          	addi	a0,a0,-176 # ffffffe0002063d8 <_srodata+0x3d8>
ffffffe000202490:	578010ef          	jal	ffffffe000203a08 <printk>
        return;
ffffffe000202494:	1ac0006f          	j	ffffffe000202640 <trap_handler+0x21c>
    }

    if (cause == 8) {      // Environment call from U-Mode
ffffffe000202498:	fe043703          	ld	a4,-32(s0)
ffffffe00020249c:	00800793          	li	a5,8
ffffffe0002024a0:	14f71063          	bne	a4,a5,ffffffe0002025e0 <trap_handler+0x1bc>
        regs->sepc = sepc;
ffffffe0002024a4:	fb843783          	ld	a5,-72(s0)
ffffffe0002024a8:	fc043703          	ld	a4,-64(s0)
ffffffe0002024ac:	10e7b023          	sd	a4,256(a5)

        switch (regs->x[17]) {  // a7: syscall number
ffffffe0002024b0:	fb843783          	ld	a5,-72(s0)
ffffffe0002024b4:	0887b783          	ld	a5,136(a5)
ffffffe0002024b8:	0dc00713          	li	a4,220
ffffffe0002024bc:	08e78463          	beq	a5,a4,ffffffe000202544 <trap_handler+0x120>
ffffffe0002024c0:	0dc00713          	li	a4,220
ffffffe0002024c4:	0cf76e63          	bltu	a4,a5,ffffffe0002025a0 <trap_handler+0x17c>
ffffffe0002024c8:	0ac00713          	li	a4,172
ffffffe0002024cc:	06e78063          	beq	a5,a4,ffffffe00020252c <trap_handler+0x108>
ffffffe0002024d0:	0ac00713          	li	a4,172
ffffffe0002024d4:	0cf76663          	bltu	a4,a5,ffffffe0002025a0 <trap_handler+0x17c>
ffffffe0002024d8:	03f00713          	li	a4,63
ffffffe0002024dc:	08e78063          	beq	a5,a4,ffffffe00020255c <trap_handler+0x138>
ffffffe0002024e0:	04000713          	li	a4,64
ffffffe0002024e4:	0ae79e63          	bne	a5,a4,ffffffe0002025a0 <trap_handler+0x17c>
        case 64:             // SYS_WRITE
            regs->x[10] = sys_write(
                (unsigned int)regs->x[10],       // a0: fd
ffffffe0002024e8:	fb843783          	ld	a5,-72(s0)
ffffffe0002024ec:	0507b783          	ld	a5,80(a5)
            regs->x[10] = sys_write(
ffffffe0002024f0:	0007871b          	sext.w	a4,a5
                (const char *)regs->x[11],       // a1: buf
ffffffe0002024f4:	fb843783          	ld	a5,-72(s0)
ffffffe0002024f8:	0587b783          	ld	a5,88(a5)
            regs->x[10] = sys_write(
ffffffe0002024fc:	00078693          	mv	a3,a5
                (size_t)regs->x[12]              // a2: count
ffffffe000202500:	fb843783          	ld	a5,-72(s0)
ffffffe000202504:	0607b783          	ld	a5,96(a5)
            regs->x[10] = sys_write(
ffffffe000202508:	00078613          	mv	a2,a5
ffffffe00020250c:	00068593          	mv	a1,a3
ffffffe000202510:	00070513          	mv	a0,a4
ffffffe000202514:	a15ff0ef          	jal	ffffffe000201f28 <sys_write>
ffffffe000202518:	00050793          	mv	a5,a0
ffffffe00020251c:	00078713          	mv	a4,a5
ffffffe000202520:	fb843783          	ld	a5,-72(s0)
ffffffe000202524:	04e7b823          	sd	a4,80(a5)
            );
            break;
ffffffe000202528:	0a00006f          	j	ffffffe0002025c8 <trap_handler+0x1a4>

        case 172:            // SYS_GETPID
            regs->x[10] = sys_getpid();          // return value in a0
ffffffe00020252c:	ab5ff0ef          	jal	ffffffe000201fe0 <sys_getpid>
ffffffe000202530:	00050793          	mv	a5,a0
ffffffe000202534:	00078713          	mv	a4,a5
ffffffe000202538:	fb843783          	ld	a5,-72(s0)
ffffffe00020253c:	04e7b823          	sd	a4,80(a5)
            break;
ffffffe000202540:	0880006f          	j	ffffffe0002025c8 <trap_handler+0x1a4>

	case SYS_CLONE:
	   regs->x[10] = do_fork(regs);
ffffffe000202544:	fb843503          	ld	a0,-72(s0)
ffffffe000202548:	cd0ff0ef          	jal	ffffffe000201a18 <do_fork>
ffffffe00020254c:	00050713          	mv	a4,a0
ffffffe000202550:	fb843783          	ld	a5,-72(s0)
ffffffe000202554:	04e7b823          	sd	a4,80(a5)
	   break;
ffffffe000202558:	0700006f          	j	ffffffe0002025c8 <trap_handler+0x1a4>

	case 63:          //SYS_READ
	    regs->x[10] = sys_read(
               (unsigned int)regs->x[10],
ffffffe00020255c:	fb843783          	ld	a5,-72(s0)
ffffffe000202560:	0507b783          	ld	a5,80(a5)
	    regs->x[10] = sys_read(
ffffffe000202564:	0007871b          	sext.w	a4,a5
	       (char *)regs->x[11],
ffffffe000202568:	fb843783          	ld	a5,-72(s0)
ffffffe00020256c:	0587b783          	ld	a5,88(a5)
	    regs->x[10] = sys_read(
ffffffe000202570:	00078693          	mv	a3,a5
		(size_t)regs->x[12]
ffffffe000202574:	fb843783          	ld	a5,-72(s0)
ffffffe000202578:	0607b783          	ld	a5,96(a5)
	    regs->x[10] = sys_read(
ffffffe00020257c:	00078613          	mv	a2,a5
ffffffe000202580:	00068593          	mv	a1,a3
ffffffe000202584:	00070513          	mv	a0,a4
ffffffe000202588:	a85ff0ef          	jal	ffffffe00020200c <sys_read>
ffffffe00020258c:	00050793          	mv	a5,a0
ffffffe000202590:	00078713          	mv	a4,a5
ffffffe000202594:	fb843783          	ld	a5,-72(s0)
ffffffe000202598:	04e7b823          	sd	a4,80(a5)
	    );
	    break;
ffffffe00020259c:	02c0006f          	j	ffffffe0002025c8 <trap_handler+0x1a4>

        default:
            printk("Unknown syscall: %lu\n", regs->x[17]);
ffffffe0002025a0:	fb843783          	ld	a5,-72(s0)
ffffffe0002025a4:	0887b783          	ld	a5,136(a5)
ffffffe0002025a8:	00078593          	mv	a1,a5
ffffffe0002025ac:	00004517          	auipc	a0,0x4
ffffffe0002025b0:	e5c50513          	addi	a0,a0,-420 # ffffffe000206408 <_srodata+0x408>
ffffffe0002025b4:	454010ef          	jal	ffffffe000203a08 <printk>
            regs->x[10] = (uint64_t)-1;
ffffffe0002025b8:	fb843783          	ld	a5,-72(s0)
ffffffe0002025bc:	fff00713          	li	a4,-1
ffffffe0002025c0:	04e7b823          	sd	a4,80(a5)
            break;
ffffffe0002025c4:	00000013          	nop
        }

        regs->sepc += 4;     // skip the ecall instruction
ffffffe0002025c8:	fb843783          	ld	a5,-72(s0)
ffffffe0002025cc:	1007b783          	ld	a5,256(a5)
ffffffe0002025d0:	00478713          	addi	a4,a5,4
ffffffe0002025d4:	fb843783          	ld	a5,-72(s0)
ffffffe0002025d8:	10e7b023          	sd	a4,256(a5)
        return;
ffffffe0002025dc:	0640006f          	j	ffffffe000202640 <trap_handler+0x21c>
    }
    if (cause == 12 || cause == 13 || cause == 15) {
ffffffe0002025e0:	fe043703          	ld	a4,-32(s0)
ffffffe0002025e4:	00c00793          	li	a5,12
ffffffe0002025e8:	00f70e63          	beq	a4,a5,ffffffe000202604 <trap_handler+0x1e0>
ffffffe0002025ec:	fe043703          	ld	a4,-32(s0)
ffffffe0002025f0:	00d00793          	li	a5,13
ffffffe0002025f4:	00f70863          	beq	a4,a5,ffffffe000202604 <trap_handler+0x1e0>
ffffffe0002025f8:	fe043703          	ld	a4,-32(s0)
ffffffe0002025fc:	00f00793          	li	a5,15
ffffffe000202600:	00f71e63          	bne	a4,a5,ffffffe00020261c <trap_handler+0x1f8>
	regs->sepc = sepc;
ffffffe000202604:	fb843783          	ld	a5,-72(s0)
ffffffe000202608:	fc043703          	ld	a4,-64(s0)
ffffffe00020260c:	10e7b023          	sd	a4,256(a5)
	do_page_fault(regs);
ffffffe000202610:	fb843503          	ld	a0,-72(s0)
ffffffe000202614:	af5ff0ef          	jal	ffffffe000202108 <do_page_fault>
	return;
ffffffe000202618:	0280006f          	j	ffffffe000202640 <trap_handler+0x21c>
    }
    uint64_t stval;
    asm volatile("csrr %0, stval" : "=r"(stval));
ffffffe00020261c:	143027f3          	csrr	a5,stval
ffffffe000202620:	fcf43c23          	sd	a5,-40(s0)
    printk("Unexpected trap: scause = %lx, sepc = %lx\n", scause, sepc);
ffffffe000202624:	fc043603          	ld	a2,-64(s0)
ffffffe000202628:	fc843583          	ld	a1,-56(s0)
ffffffe00020262c:	00004517          	auipc	a0,0x4
ffffffe000202630:	df450513          	addi	a0,a0,-524 # ffffffe000206420 <_srodata+0x420>
ffffffe000202634:	3d4010ef          	jal	ffffffe000203a08 <printk>
    while (1) { }
ffffffe000202638:	00000013          	nop
ffffffe00020263c:	ffdff06f          	j	ffffffe000202638 <trap_handler+0x214>
}
ffffffe000202640:	04813083          	ld	ra,72(sp)
ffffffe000202644:	04013403          	ld	s0,64(sp)
ffffffe000202648:	05010113          	addi	sp,sp,80
ffffffe00020264c:	00008067          	ret

ffffffe000202650 <setup_vm>:
extern char _stext[], _etext[], _srodata[], _erodata[];

#define EARLY_PERM (PTE_V | PTE_R | PTE_W | PTE_X)
#define EARLY_PAGE (1UL << 30) // 1GiB

void setup_vm() {
ffffffe000202650:	fc010113          	addi	sp,sp,-64
ffffffe000202654:	02113c23          	sd	ra,56(sp)
ffffffe000202658:	02813823          	sd	s0,48(sp)
ffffffe00020265c:	04010413          	addi	s0,sp,64
     *     so we only use the root page table, with each root entry corresponding to a 1 GiB region.
     * 3. Set the Page Table Entry permission bits V | R | W | X to 1.
    **/

    //Clear all root page-table entries
    memset(early_pgtbl, 0, sizeof(early_pgtbl));
ffffffe000202660:	00001637          	lui	a2,0x1
ffffffe000202664:	00000593          	li	a1,0
ffffffe000202668:	0000c517          	auipc	a0,0xc
ffffffe00020266c:	99850513          	addi	a0,a0,-1640 # ffffffe00020e000 <early_pgtbl>
ffffffe000202670:	4b8010ef          	jal	ffffffe000203b28 <memset>

    //Map the 1 Gib region starting at  0x80000000 with identity mapping.
    uint64_t pa = PHY_START;
ffffffe000202674:	00100793          	li	a5,1
ffffffe000202678:	01f79793          	slli	a5,a5,0x1f
ffffffe00020267c:	fef43423          	sd	a5,-24(s0)
    uint64_t identity_va = PHY_START;
ffffffe000202680:	00100793          	li	a5,1
ffffffe000202684:	01f79793          	slli	a5,a5,0x1f
ffffffe000202688:	fef43023          	sd	a5,-32(s0)
    uint64_t identity_index = (identity_va >> 30) & 0x1ff;
ffffffe00020268c:	fe043783          	ld	a5,-32(s0)
ffffffe000202690:	01e7d793          	srli	a5,a5,0x1e
ffffffe000202694:	1ff7f793          	andi	a5,a5,511
ffffffe000202698:	fcf43c23          	sd	a5,-40(s0)

    //Map it to the kernel's high virtual address region
    uint64_t direct_va = VM_START;
ffffffe00020269c:	fff00793          	li	a5,-1
ffffffe0002026a0:	02579793          	slli	a5,a5,0x25
ffffffe0002026a4:	fcf43823          	sd	a5,-48(s0)
    uint64_t direct_index = (direct_va >> 30) & 0x1ff;
ffffffe0002026a8:	fd043783          	ld	a5,-48(s0)
ffffffe0002026ac:	01e7d793          	srli	a5,a5,0x1e
ffffffe0002026b0:	1ff7f793          	andi	a5,a5,511
ffffffe0002026b4:	fcf43423          	sd	a5,-56(s0)

   //For 1 Gib leaf entry, physical base address goes in PPN[2]
    uint64_t pte = ((pa >> 12) << 10) | EARLY_PERM;
ffffffe0002026b8:	fe843783          	ld	a5,-24(s0)
ffffffe0002026bc:	00c7d793          	srli	a5,a5,0xc
ffffffe0002026c0:	00a79793          	slli	a5,a5,0xa
ffffffe0002026c4:	00f7e793          	ori	a5,a5,15
ffffffe0002026c8:	fcf43023          	sd	a5,-64(s0)

   // early_pgtbl[identity_index] = pte;
    early_pgtbl[direct_index] = pte;
ffffffe0002026cc:	0000c717          	auipc	a4,0xc
ffffffe0002026d0:	93470713          	addi	a4,a4,-1740 # ffffffe00020e000 <early_pgtbl>
ffffffe0002026d4:	fc843783          	ld	a5,-56(s0)
ffffffe0002026d8:	00379793          	slli	a5,a5,0x3
ffffffe0002026dc:	00f707b3          	add	a5,a4,a5
ffffffe0002026e0:	fc043703          	ld	a4,-64(s0)
ffffffe0002026e4:	00e7b023          	sd	a4,0(a5)
}
ffffffe0002026e8:	00000013          	nop
ffffffe0002026ec:	03813083          	ld	ra,56(sp)
ffffffe0002026f0:	03013403          	ld	s0,48(sp)
ffffffe0002026f4:	04010113          	addi	sp,sp,64
ffffffe0002026f8:	00008067          	ret

ffffffe0002026fc <setup_vm_final>:

void setup_vm_final() {
ffffffe0002026fc:	fc010113          	addi	sp,sp,-64
ffffffe000202700:	02113c23          	sd	ra,56(sp)
ffffffe000202704:	02813823          	sd	s0,48(sp)
ffffffe000202708:	04010413          	addi	s0,sp,64
    memset(swapper_pg_dir, 0x0, PGSIZE);
ffffffe00020270c:	00001637          	lui	a2,0x1
ffffffe000202710:	00000593          	li	a1,0
ffffffe000202714:	0000d517          	auipc	a0,0xd
ffffffe000202718:	8ec50513          	addi	a0,a0,-1812 # ffffffe00020f000 <swapper_pg_dir>
ffffffe00020271c:	40c010ef          	jal	ffffffe000203b28 <memset>

    // No OpenSBI mapping required

    // mapping kernel text X|-|R|V
    create_mapping(swapper_pg_dir,
ffffffe000202720:	ffffe597          	auipc	a1,0xffffe
ffffffe000202724:	8e058593          	addi	a1,a1,-1824 # ffffffe000200000 <_skernel>
                   (uint64_t)_stext,
                   PHY_START + ((uint64_t)_stext - VM_START),
ffffffe000202728:	ffffe717          	auipc	a4,0xffffe
ffffffe00020272c:	8d870713          	addi	a4,a4,-1832 # ffffffe000200000 <_skernel>
    create_mapping(swapper_pg_dir,
ffffffe000202730:	04100793          	li	a5,65
ffffffe000202734:	01f79793          	slli	a5,a5,0x1f
ffffffe000202738:	00f70633          	add	a2,a4,a5
                   (uint64_t)_etext - (uint64_t)_stext,
ffffffe00020273c:	00003717          	auipc	a4,0x3
ffffffe000202740:	b7c70713          	addi	a4,a4,-1156 # ffffffe0002052b8 <_etext>
ffffffe000202744:	ffffe797          	auipc	a5,0xffffe
ffffffe000202748:	8bc78793          	addi	a5,a5,-1860 # ffffffe000200000 <_skernel>
    create_mapping(swapper_pg_dir,
ffffffe00020274c:	40f707b3          	sub	a5,a4,a5
ffffffe000202750:	00b00713          	li	a4,11
ffffffe000202754:	00078693          	mv	a3,a5
ffffffe000202758:	0000d517          	auipc	a0,0xd
ffffffe00020275c:	8a850513          	addi	a0,a0,-1880 # ffffffe00020f000 <swapper_pg_dir>
ffffffe000202760:	0fc000ef          	jal	ffffffe00020285c <create_mapping>
                   PTE_V | PTE_R | PTE_X);

    // mapping kernel rodata -|-|R|V
    create_mapping(swapper_pg_dir,
ffffffe000202764:	00004597          	auipc	a1,0x4
ffffffe000202768:	89c58593          	addi	a1,a1,-1892 # ffffffe000206000 <_srodata>
                   (uint64_t)_srodata,
                   PHY_START + ((uint64_t)_srodata - VM_START),
ffffffe00020276c:	00004717          	auipc	a4,0x4
ffffffe000202770:	89470713          	addi	a4,a4,-1900 # ffffffe000206000 <_srodata>
    create_mapping(swapper_pg_dir,
ffffffe000202774:	04100793          	li	a5,65
ffffffe000202778:	01f79793          	slli	a5,a5,0x1f
ffffffe00020277c:	00f70633          	add	a2,a4,a5
                   (uint64_t)_erodata - (uint64_t)_srodata,
ffffffe000202780:	00004717          	auipc	a4,0x4
ffffffe000202784:	e7270713          	addi	a4,a4,-398 # ffffffe0002065f2 <_erodata>
ffffffe000202788:	00004797          	auipc	a5,0x4
ffffffe00020278c:	87878793          	addi	a5,a5,-1928 # ffffffe000206000 <_srodata>
    create_mapping(swapper_pg_dir,
ffffffe000202790:	40f707b3          	sub	a5,a4,a5
ffffffe000202794:	00300713          	li	a4,3
ffffffe000202798:	00078693          	mv	a3,a5
ffffffe00020279c:	0000d517          	auipc	a0,0xd
ffffffe0002027a0:	86450513          	addi	a0,a0,-1948 # ffffffe00020f000 <swapper_pg_dir>
ffffffe0002027a4:	0b8000ef          	jal	ffffffe00020285c <create_mapping>
                   PTE_V | PTE_R);
    
    // mapping other memory -|W|R|V
    uint64_t rw_start = PGROUNDUP((uint64_t)_erodata);
ffffffe0002027a8:	00004717          	auipc	a4,0x4
ffffffe0002027ac:	e4a70713          	addi	a4,a4,-438 # ffffffe0002065f2 <_erodata>
ffffffe0002027b0:	000017b7          	lui	a5,0x1
ffffffe0002027b4:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe0002027b8:	00f70733          	add	a4,a4,a5
ffffffe0002027bc:	fffff7b7          	lui	a5,0xfffff
ffffffe0002027c0:	00f777b3          	and	a5,a4,a5
ffffffe0002027c4:	fef43423          	sd	a5,-24(s0)
    uint64_t rw_pa = rw_start - PA2VA_OFFSET;
ffffffe0002027c8:	fe843703          	ld	a4,-24(s0)
ffffffe0002027cc:	04100793          	li	a5,65
ffffffe0002027d0:	01f79793          	slli	a5,a5,0x1f
ffffffe0002027d4:	00f707b3          	add	a5,a4,a5
ffffffe0002027d8:	fef43023          	sd	a5,-32(s0)
    uint64_t rw_size = (PHY_END + PA2VA_OFFSET) - rw_start;
ffffffe0002027dc:	c0100793          	li	a5,-1023
ffffffe0002027e0:	01b79713          	slli	a4,a5,0x1b
ffffffe0002027e4:	fe843783          	ld	a5,-24(s0)
ffffffe0002027e8:	40f707b3          	sub	a5,a4,a5
ffffffe0002027ec:	fcf43c23          	sd	a5,-40(s0)

    create_mapping(swapper_pg_dir, rw_start, rw_pa, rw_size,
ffffffe0002027f0:	00700713          	li	a4,7
ffffffe0002027f4:	fd843683          	ld	a3,-40(s0)
ffffffe0002027f8:	fe043603          	ld	a2,-32(s0)
ffffffe0002027fc:	fe843583          	ld	a1,-24(s0)
ffffffe000202800:	0000d517          	auipc	a0,0xd
ffffffe000202804:	80050513          	addi	a0,a0,-2048 # ffffffe00020f000 <swapper_pg_dir>
ffffffe000202808:	054000ef          	jal	ffffffe00020285c <create_mapping>
               PTE_V | PTE_R | PTE_W);
    
    // set satp with swapper_pg_dir

    // YOUR CODE HERE
    uint64_t root_pa = (uint64_t)swapper_pg_dir - PA2VA_OFFSET;
ffffffe00020280c:	0000c717          	auipc	a4,0xc
ffffffe000202810:	7f470713          	addi	a4,a4,2036 # ffffffe00020f000 <swapper_pg_dir>
ffffffe000202814:	04100793          	li	a5,65
ffffffe000202818:	01f79793          	slli	a5,a5,0x1f
ffffffe00020281c:	00f707b3          	add	a5,a4,a5
ffffffe000202820:	fcf43823          	sd	a5,-48(s0)
    uint64_t satp_value = (8UL << 60) | (root_pa >> 12);
ffffffe000202824:	fd043783          	ld	a5,-48(s0)
ffffffe000202828:	00c7d713          	srli	a4,a5,0xc
ffffffe00020282c:	fff00793          	li	a5,-1
ffffffe000202830:	03f79793          	slli	a5,a5,0x3f
ffffffe000202834:	00f767b3          	or	a5,a4,a5
ffffffe000202838:	fcf43423          	sd	a5,-56(s0)
    asm volatile("csrw satp, %0" :: "r"(satp_value) : "memory");
ffffffe00020283c:	fc843783          	ld	a5,-56(s0)
ffffffe000202840:	18079073          	csrw	satp,a5

    // flush TLB
    asm volatile("sfence.vma zero, zero");
ffffffe000202844:	12000073          	sfence.vma
    return;
ffffffe000202848:	00000013          	nop
}
ffffffe00020284c:	03813083          	ld	ra,56(sp)
ffffffe000202850:	03013403          	ld	s0,48(sp)
ffffffe000202854:	04010113          	addi	sp,sp,64
ffffffe000202858:	00008067          	ret

ffffffe00020285c <create_mapping>:

void create_mapping(uint64_t *pgtbl, uint64_t va, uint64_t pa, uint64_t sz, uint64_t perm) {
ffffffe00020285c:	f3010113          	addi	sp,sp,-208
ffffffe000202860:	0c113423          	sd	ra,200(sp)
ffffffe000202864:	0c813023          	sd	s0,192(sp)
ffffffe000202868:	0d010413          	addi	s0,sp,208
ffffffe00020286c:	f4a43c23          	sd	a0,-168(s0)
ffffffe000202870:	f4b43823          	sd	a1,-176(s0)
ffffffe000202874:	f4c43423          	sd	a2,-184(s0)
ffffffe000202878:	f4d43023          	sd	a3,-192(s0)
ffffffe00020287c:	f2e43c23          	sd	a4,-200(s0)
     *
     * You may use kalloc() to allocate a page for a page-table directory when creating
     * multi-level page tables.
     * You may use the V bit to check whether a page-table entry exists.
    **/
    if (sz == 0)
ffffffe000202880:	f4043783          	ld	a5,-192(s0)
ffffffe000202884:	22078e63          	beqz	a5,ffffffe000202ac0 <create_mapping+0x264>
        return;

    // The virtual and physical ranges must have the same offset within a page.
    uint64_t offset = va & (PGSIZE - 1);
ffffffe000202888:	f5043703          	ld	a4,-176(s0)
ffffffe00020288c:	000017b7          	lui	a5,0x1
ffffffe000202890:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe000202894:	00f777b3          	and	a5,a4,a5
ffffffe000202898:	fcf43023          	sd	a5,-64(s0)
    if ((pa & (PGSIZE - 1)) != offset)
ffffffe00020289c:	f4843703          	ld	a4,-184(s0)
ffffffe0002028a0:	000017b7          	lui	a5,0x1
ffffffe0002028a4:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe0002028a8:	00f777b3          	and	a5,a4,a5
ffffffe0002028ac:	fc043703          	ld	a4,-64(s0)
ffffffe0002028b0:	20f71c63          	bne	a4,a5,ffffffe000202ac8 <create_mapping+0x26c>
        return;

    // Map every 4 KiB page touched by the requested range.
    uint64_t va_page = va - offset;
ffffffe0002028b4:	f5043703          	ld	a4,-176(s0)
ffffffe0002028b8:	fc043783          	ld	a5,-64(s0)
ffffffe0002028bc:	40f707b3          	sub	a5,a4,a5
ffffffe0002028c0:	fef43423          	sd	a5,-24(s0)
    uint64_t pa_page = pa - offset;
ffffffe0002028c4:	f4843703          	ld	a4,-184(s0)
ffffffe0002028c8:	fc043783          	ld	a5,-64(s0)
ffffffe0002028cc:	40f707b3          	sub	a5,a4,a5
ffffffe0002028d0:	fef43023          	sd	a5,-32(s0)
    uint64_t pages = (offset + sz + PGSIZE - 1) / PGSIZE;
ffffffe0002028d4:	fc043703          	ld	a4,-64(s0)
ffffffe0002028d8:	f4043783          	ld	a5,-192(s0)
ffffffe0002028dc:	00f70733          	add	a4,a4,a5
ffffffe0002028e0:	000017b7          	lui	a5,0x1
ffffffe0002028e4:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe0002028e8:	00f707b3          	add	a5,a4,a5
ffffffe0002028ec:	00c7d793          	srli	a5,a5,0xc
ffffffe0002028f0:	faf43c23          	sd	a5,-72(s0)

    uint64_t *root = pgtbl;
ffffffe0002028f4:	f5843783          	ld	a5,-168(s0)
ffffffe0002028f8:	faf43823          	sd	a5,-80(s0)
    for (uint64_t n = 0; n < pages; n++) {
ffffffe0002028fc:	fc043c23          	sd	zero,-40(s0)
ffffffe000202900:	1b00006f          	j	ffffffe000202ab0 <create_mapping+0x254>
        uint64_t *table = root;
ffffffe000202904:	fb043783          	ld	a5,-80(s0)
ffffffe000202908:	fcf43823          	sd	a5,-48(s0)
        uint64_t vpn2 = (va_page >> 30) & 0x1ff;
ffffffe00020290c:	fe843783          	ld	a5,-24(s0)
ffffffe000202910:	01e7d793          	srli	a5,a5,0x1e
ffffffe000202914:	1ff7f793          	andi	a5,a5,511
ffffffe000202918:	faf43423          	sd	a5,-88(s0)
        uint64_t vpn1 = (va_page >> 21) & 0x1ff;
ffffffe00020291c:	fe843783          	ld	a5,-24(s0)
ffffffe000202920:	0157d793          	srli	a5,a5,0x15
ffffffe000202924:	1ff7f793          	andi	a5,a5,511
ffffffe000202928:	faf43023          	sd	a5,-96(s0)
        uint64_t vpn0 = (va_page >> 12) & 0x1ff;
ffffffe00020292c:	fe843783          	ld	a5,-24(s0)
ffffffe000202930:	00c7d793          	srli	a5,a5,0xc
ffffffe000202934:	1ff7f793          	andi	a5,a5,511
ffffffe000202938:	f8f43c23          	sd	a5,-104(s0)

        // Walk the level-2 and level-1 entries, allocating tables as needed.
        uint64_t indices[2] = { vpn2, vpn1 };
ffffffe00020293c:	fa843783          	ld	a5,-88(s0)
ffffffe000202940:	f6f43423          	sd	a5,-152(s0)
ffffffe000202944:	fa043783          	ld	a5,-96(s0)
ffffffe000202948:	f6f43823          	sd	a5,-144(s0)

        for (int level = 0; level < 2; level++) {
ffffffe00020294c:	fc042623          	sw	zero,-52(s0)
ffffffe000202950:	0f80006f          	j	ffffffe000202a48 <create_mapping+0x1ec>
            uint64_t *entry = &table[indices[level]];
ffffffe000202954:	fcc42783          	lw	a5,-52(s0)
ffffffe000202958:	00379793          	slli	a5,a5,0x3
ffffffe00020295c:	ff078793          	addi	a5,a5,-16
ffffffe000202960:	008787b3          	add	a5,a5,s0
ffffffe000202964:	f787b783          	ld	a5,-136(a5)
ffffffe000202968:	00379793          	slli	a5,a5,0x3
ffffffe00020296c:	fd043703          	ld	a4,-48(s0)
ffffffe000202970:	00f707b3          	add	a5,a4,a5
ffffffe000202974:	f8f43823          	sd	a5,-112(s0)

            if (!(*entry & PTE_V)) {
ffffffe000202978:	f9043783          	ld	a5,-112(s0)
ffffffe00020297c:	0007b783          	ld	a5,0(a5)
ffffffe000202980:	0017f793          	andi	a5,a5,1
ffffffe000202984:	06079263          	bnez	a5,ffffffe0002029e8 <create_mapping+0x18c>
                uint64_t *next = (uint64_t *)kalloc();
ffffffe000202988:	87cfe0ef          	jal	ffffffe000200a04 <kalloc>
ffffffe00020298c:	f8a43423          	sd	a0,-120(s0)
                if (next == 0) {
ffffffe000202990:	f8843783          	ld	a5,-120(s0)
ffffffe000202994:	00079a63          	bnez	a5,ffffffe0002029a8 <create_mapping+0x14c>
                    printk("create_mapping: kalloc failed\n");
ffffffe000202998:	00004517          	auipc	a0,0x4
ffffffe00020299c:	ab850513          	addi	a0,a0,-1352 # ffffffe000206450 <_srodata+0x450>
ffffffe0002029a0:	068010ef          	jal	ffffffe000203a08 <printk>
                    return; // Prefer your project's panic routine here, if it has one.
ffffffe0002029a4:	1280006f          	j	ffffffe000202acc <create_mapping+0x270>
                }

                memset(next, 0, PGSIZE);
ffffffe0002029a8:	00001637          	lui	a2,0x1
ffffffe0002029ac:	00000593          	li	a1,0
ffffffe0002029b0:	f8843503          	ld	a0,-120(s0)
ffffffe0002029b4:	174010ef          	jal	ffffffe000203b28 <memset>

                // PTEs contain physical page numbers. kalloc() returned a VA.
                uint64_t next_pa = (uint64_t)next - PA2VA_OFFSET;
ffffffe0002029b8:	f8843703          	ld	a4,-120(s0)
ffffffe0002029bc:	04100793          	li	a5,65
ffffffe0002029c0:	01f79793          	slli	a5,a5,0x1f
ffffffe0002029c4:	00f707b3          	add	a5,a4,a5
ffffffe0002029c8:	f8f43023          	sd	a5,-128(s0)
                *entry = ((next_pa >> 12) << 10) | PTE_V;
ffffffe0002029cc:	f8043783          	ld	a5,-128(s0)
ffffffe0002029d0:	00c7d793          	srli	a5,a5,0xc
ffffffe0002029d4:	00a79793          	slli	a5,a5,0xa
ffffffe0002029d8:	0017e713          	ori	a4,a5,1
ffffffe0002029dc:	f9043783          	ld	a5,-112(s0)
ffffffe0002029e0:	00e7b023          	sd	a4,0(a5)
ffffffe0002029e4:	0240006f          	j	ffffffe000202a08 <create_mapping+0x1ac>
            } else if (*entry & PTE_RWX_MASK) {
ffffffe0002029e8:	f9043783          	ld	a5,-112(s0)
ffffffe0002029ec:	0007b783          	ld	a5,0(a5)
ffffffe0002029f0:	00e7f793          	andi	a5,a5,14
ffffffe0002029f4:	00078a63          	beqz	a5,ffffffe000202a08 <create_mapping+0x1ac>
                // An intermediate entry must point to another page table,
                // not be a leaf mapping.
                printk("create_mapping: unexpected leaf entry\n");
ffffffe0002029f8:	00004517          	auipc	a0,0x4
ffffffe0002029fc:	a7850513          	addi	a0,a0,-1416 # ffffffe000206470 <_srodata+0x470>
ffffffe000202a00:	008010ef          	jal	ffffffe000203a08 <printk>
                return;
ffffffe000202a04:	0c80006f          	j	ffffffe000202acc <create_mapping+0x270>
            }

            // Decode the child table's physical address, then convert it to a VA
            // so the kernel can access the table while building the mapping.
            uint64_t child_pa = ((*entry >> 10) & PTE_PPN_MASK) << 12;
ffffffe000202a08:	f9043783          	ld	a5,-112(s0)
ffffffe000202a0c:	0007b783          	ld	a5,0(a5)
ffffffe000202a10:	00a7d793          	srli	a5,a5,0xa
ffffffe000202a14:	00c79713          	slli	a4,a5,0xc
ffffffe000202a18:	fff007b7          	lui	a5,0xfff00
ffffffe000202a1c:	0087d793          	srli	a5,a5,0x8
ffffffe000202a20:	00f777b3          	and	a5,a4,a5
ffffffe000202a24:	f6f43c23          	sd	a5,-136(s0)
            table = (uint64_t *)(child_pa + PA2VA_OFFSET);
ffffffe000202a28:	f7843703          	ld	a4,-136(s0)
ffffffe000202a2c:	fbf00793          	li	a5,-65
ffffffe000202a30:	01f79793          	slli	a5,a5,0x1f
ffffffe000202a34:	00f707b3          	add	a5,a4,a5
ffffffe000202a38:	fcf43823          	sd	a5,-48(s0)
        for (int level = 0; level < 2; level++) {
ffffffe000202a3c:	fcc42783          	lw	a5,-52(s0)
ffffffe000202a40:	0017879b          	addiw	a5,a5,1 # fffffffffff00001 <VM_END+0xfff00001>
ffffffe000202a44:	fcf42623          	sw	a5,-52(s0)
ffffffe000202a48:	fcc42783          	lw	a5,-52(s0)
ffffffe000202a4c:	0007871b          	sext.w	a4,a5
ffffffe000202a50:	00100793          	li	a5,1
ffffffe000202a54:	f0e7d0e3          	bge	a5,a4,ffffffe000202954 <create_mapping+0xf8>
        }

        // Install the level-0 leaf PTE for this 4 KiB page.
        table[vpn0] = ((pa_page >> 12) << 10) | (perm & 0xff);
ffffffe000202a58:	fe043783          	ld	a5,-32(s0)
ffffffe000202a5c:	00c7d793          	srli	a5,a5,0xc
ffffffe000202a60:	00a79693          	slli	a3,a5,0xa
ffffffe000202a64:	f3843783          	ld	a5,-200(s0)
ffffffe000202a68:	0ff7f713          	zext.b	a4,a5
ffffffe000202a6c:	f9843783          	ld	a5,-104(s0)
ffffffe000202a70:	00379793          	slli	a5,a5,0x3
ffffffe000202a74:	fd043603          	ld	a2,-48(s0)
ffffffe000202a78:	00f607b3          	add	a5,a2,a5
ffffffe000202a7c:	00e6e733          	or	a4,a3,a4
ffffffe000202a80:	00e7b023          	sd	a4,0(a5)

        va_page += PGSIZE;
ffffffe000202a84:	fe843703          	ld	a4,-24(s0)
ffffffe000202a88:	000017b7          	lui	a5,0x1
ffffffe000202a8c:	00f707b3          	add	a5,a4,a5
ffffffe000202a90:	fef43423          	sd	a5,-24(s0)
        pa_page += PGSIZE;
ffffffe000202a94:	fe043703          	ld	a4,-32(s0)
ffffffe000202a98:	000017b7          	lui	a5,0x1
ffffffe000202a9c:	00f707b3          	add	a5,a4,a5
ffffffe000202aa0:	fef43023          	sd	a5,-32(s0)
    for (uint64_t n = 0; n < pages; n++) {
ffffffe000202aa4:	fd843783          	ld	a5,-40(s0)
ffffffe000202aa8:	00178793          	addi	a5,a5,1 # 1001 <PGSIZE+0x1>
ffffffe000202aac:	fcf43c23          	sd	a5,-40(s0)
ffffffe000202ab0:	fd843703          	ld	a4,-40(s0)
ffffffe000202ab4:	fb843783          	ld	a5,-72(s0)
ffffffe000202ab8:	e4f766e3          	bltu	a4,a5,ffffffe000202904 <create_mapping+0xa8>
ffffffe000202abc:	0100006f          	j	ffffffe000202acc <create_mapping+0x270>
        return;
ffffffe000202ac0:	00000013          	nop
ffffffe000202ac4:	0080006f          	j	ffffffe000202acc <create_mapping+0x270>
        return;
ffffffe000202ac8:	00000013          	nop
    }
}
ffffffe000202acc:	0c813083          	ld	ra,200(sp)
ffffffe000202ad0:	0c013403          	ld	s0,192(sp)
ffffffe000202ad4:	0d010113          	addi	sp,sp,208
ffffffe000202ad8:	00008067          	ret

ffffffe000202adc <start_kernel>:
#include "printk.h"
#include "proc.h"

extern void test();

int start_kernel() {
ffffffe000202adc:	ff010113          	addi	sp,sp,-16
ffffffe000202ae0:	00113423          	sd	ra,8(sp)
ffffffe000202ae4:	00813023          	sd	s0,0(sp)
ffffffe000202ae8:	01010413          	addi	s0,sp,16
    printk("2024");
ffffffe000202aec:	00004517          	auipc	a0,0x4
ffffffe000202af0:	9ac50513          	addi	a0,a0,-1620 # ffffffe000206498 <_srodata+0x498>
ffffffe000202af4:	715000ef          	jal	ffffffe000203a08 <printk>
    printk(" ZJU Operating System\n");
ffffffe000202af8:	00004517          	auipc	a0,0x4
ffffffe000202afc:	9a850513          	addi	a0,a0,-1624 # ffffffe0002064a0 <_srodata+0x4a0>
ffffffe000202b00:	709000ef          	jal	ffffffe000203a08 <printk>

    schedule();
ffffffe000202b04:	850fe0ef          	jal	ffffffe000200b54 <schedule>
    test();
ffffffe000202b08:	01c000ef          	jal	ffffffe000202b24 <test>
    return 0;
ffffffe000202b0c:	00000793          	li	a5,0
}
ffffffe000202b10:	00078513          	mv	a0,a5
ffffffe000202b14:	00813083          	ld	ra,8(sp)
ffffffe000202b18:	00013403          	ld	s0,0(sp)
ffffffe000202b1c:	01010113          	addi	sp,sp,16
ffffffe000202b20:	00008067          	ret

ffffffe000202b24 <test>:
#include "sbi.h"

#include "printk.h"

void test() {
ffffffe000202b24:	fe010113          	addi	sp,sp,-32
ffffffe000202b28:	00113c23          	sd	ra,24(sp)
ffffffe000202b2c:	00813823          	sd	s0,16(sp)
ffffffe000202b30:	02010413          	addi	s0,sp,32
    int i = 0;
ffffffe000202b34:	fe042623          	sw	zero,-20(s0)
    while (1) {
        if ((++i) % 100000000 == 0) {
ffffffe000202b38:	fec42783          	lw	a5,-20(s0)
ffffffe000202b3c:	0017879b          	addiw	a5,a5,1
ffffffe000202b40:	fef42623          	sw	a5,-20(s0)
ffffffe000202b44:	fec42783          	lw	a5,-20(s0)
ffffffe000202b48:	00078713          	mv	a4,a5
ffffffe000202b4c:	05f5e7b7          	lui	a5,0x5f5e
ffffffe000202b50:	1007879b          	addiw	a5,a5,256 # 5f5e100 <OPENSBI_SIZE+0x5d5e100>
ffffffe000202b54:	02f767bb          	remw	a5,a4,a5
ffffffe000202b58:	0007879b          	sext.w	a5,a5
ffffffe000202b5c:	fc079ee3          	bnez	a5,ffffffe000202b38 <test+0x14>
            printk("kernel is running!\n");
ffffffe000202b60:	00004517          	auipc	a0,0x4
ffffffe000202b64:	95850513          	addi	a0,a0,-1704 # ffffffe0002064b8 <_srodata+0x4b8>
ffffffe000202b68:	6a1000ef          	jal	ffffffe000203a08 <printk>
            i = 0;
ffffffe000202b6c:	fe042623          	sw	zero,-20(s0)
        if ((++i) % 100000000 == 0) {
ffffffe000202b70:	fc9ff06f          	j	ffffffe000202b38 <test+0x14>

ffffffe000202b74 <putc>:
// credit: 45gfg9 <45gfg9@45gfg9.net>

#include "printk.h"
#include "sbi.h"

int putc(int c) {
ffffffe000202b74:	fe010113          	addi	sp,sp,-32
ffffffe000202b78:	00113c23          	sd	ra,24(sp)
ffffffe000202b7c:	00813823          	sd	s0,16(sp)
ffffffe000202b80:	02010413          	addi	s0,sp,32
ffffffe000202b84:	00050793          	mv	a5,a0
ffffffe000202b88:	fef42623          	sw	a5,-20(s0)
    sbi_debug_console_write_byte(c);
ffffffe000202b8c:	fec42783          	lw	a5,-20(s0)
ffffffe000202b90:	0ff7f793          	zext.b	a5,a5
ffffffe000202b94:	00078513          	mv	a0,a5
ffffffe000202b98:	944ff0ef          	jal	ffffffe000201cdc <sbi_debug_console_write_byte>
    return (char)c;
ffffffe000202b9c:	fec42783          	lw	a5,-20(s0)
ffffffe000202ba0:	0ff7f793          	zext.b	a5,a5
ffffffe000202ba4:	0007879b          	sext.w	a5,a5
}
ffffffe000202ba8:	00078513          	mv	a0,a5
ffffffe000202bac:	01813083          	ld	ra,24(sp)
ffffffe000202bb0:	01013403          	ld	s0,16(sp)
ffffffe000202bb4:	02010113          	addi	sp,sp,32
ffffffe000202bb8:	00008067          	ret

ffffffe000202bbc <isspace>:
    bool sign;
    int width;
    int prec;
};

int isspace(int c) {
ffffffe000202bbc:	fe010113          	addi	sp,sp,-32
ffffffe000202bc0:	00813c23          	sd	s0,24(sp)
ffffffe000202bc4:	02010413          	addi	s0,sp,32
ffffffe000202bc8:	00050793          	mv	a5,a0
ffffffe000202bcc:	fef42623          	sw	a5,-20(s0)
    return c == ' ' || (c >= '\t' && c <= '\r');
ffffffe000202bd0:	fec42783          	lw	a5,-20(s0)
ffffffe000202bd4:	0007871b          	sext.w	a4,a5
ffffffe000202bd8:	02000793          	li	a5,32
ffffffe000202bdc:	02f70263          	beq	a4,a5,ffffffe000202c00 <isspace+0x44>
ffffffe000202be0:	fec42783          	lw	a5,-20(s0)
ffffffe000202be4:	0007871b          	sext.w	a4,a5
ffffffe000202be8:	00800793          	li	a5,8
ffffffe000202bec:	00e7de63          	bge	a5,a4,ffffffe000202c08 <isspace+0x4c>
ffffffe000202bf0:	fec42783          	lw	a5,-20(s0)
ffffffe000202bf4:	0007871b          	sext.w	a4,a5
ffffffe000202bf8:	00d00793          	li	a5,13
ffffffe000202bfc:	00e7c663          	blt	a5,a4,ffffffe000202c08 <isspace+0x4c>
ffffffe000202c00:	00100793          	li	a5,1
ffffffe000202c04:	0080006f          	j	ffffffe000202c0c <isspace+0x50>
ffffffe000202c08:	00000793          	li	a5,0
}
ffffffe000202c0c:	00078513          	mv	a0,a5
ffffffe000202c10:	01813403          	ld	s0,24(sp)
ffffffe000202c14:	02010113          	addi	sp,sp,32
ffffffe000202c18:	00008067          	ret

ffffffe000202c1c <strtol>:

long strtol(const char *restrict nptr, char **restrict endptr, int base) {
ffffffe000202c1c:	fb010113          	addi	sp,sp,-80
ffffffe000202c20:	04113423          	sd	ra,72(sp)
ffffffe000202c24:	04813023          	sd	s0,64(sp)
ffffffe000202c28:	05010413          	addi	s0,sp,80
ffffffe000202c2c:	fca43423          	sd	a0,-56(s0)
ffffffe000202c30:	fcb43023          	sd	a1,-64(s0)
ffffffe000202c34:	00060793          	mv	a5,a2
ffffffe000202c38:	faf42e23          	sw	a5,-68(s0)
    long ret = 0;
ffffffe000202c3c:	fe043423          	sd	zero,-24(s0)
    bool neg = false;
ffffffe000202c40:	fe0403a3          	sb	zero,-25(s0)
    const char *p = nptr;
ffffffe000202c44:	fc843783          	ld	a5,-56(s0)
ffffffe000202c48:	fcf43c23          	sd	a5,-40(s0)

    while (isspace(*p)) {
ffffffe000202c4c:	0100006f          	j	ffffffe000202c5c <strtol+0x40>
        p++;
ffffffe000202c50:	fd843783          	ld	a5,-40(s0)
ffffffe000202c54:	00178793          	addi	a5,a5,1
ffffffe000202c58:	fcf43c23          	sd	a5,-40(s0)
    while (isspace(*p)) {
ffffffe000202c5c:	fd843783          	ld	a5,-40(s0)
ffffffe000202c60:	0007c783          	lbu	a5,0(a5)
ffffffe000202c64:	0007879b          	sext.w	a5,a5
ffffffe000202c68:	00078513          	mv	a0,a5
ffffffe000202c6c:	f51ff0ef          	jal	ffffffe000202bbc <isspace>
ffffffe000202c70:	00050793          	mv	a5,a0
ffffffe000202c74:	fc079ee3          	bnez	a5,ffffffe000202c50 <strtol+0x34>
    }

    if (*p == '-') {
ffffffe000202c78:	fd843783          	ld	a5,-40(s0)
ffffffe000202c7c:	0007c783          	lbu	a5,0(a5)
ffffffe000202c80:	00078713          	mv	a4,a5
ffffffe000202c84:	02d00793          	li	a5,45
ffffffe000202c88:	00f71e63          	bne	a4,a5,ffffffe000202ca4 <strtol+0x88>
        neg = true;
ffffffe000202c8c:	00100793          	li	a5,1
ffffffe000202c90:	fef403a3          	sb	a5,-25(s0)
        p++;
ffffffe000202c94:	fd843783          	ld	a5,-40(s0)
ffffffe000202c98:	00178793          	addi	a5,a5,1
ffffffe000202c9c:	fcf43c23          	sd	a5,-40(s0)
ffffffe000202ca0:	0240006f          	j	ffffffe000202cc4 <strtol+0xa8>
    } else if (*p == '+') {
ffffffe000202ca4:	fd843783          	ld	a5,-40(s0)
ffffffe000202ca8:	0007c783          	lbu	a5,0(a5)
ffffffe000202cac:	00078713          	mv	a4,a5
ffffffe000202cb0:	02b00793          	li	a5,43
ffffffe000202cb4:	00f71863          	bne	a4,a5,ffffffe000202cc4 <strtol+0xa8>
        p++;
ffffffe000202cb8:	fd843783          	ld	a5,-40(s0)
ffffffe000202cbc:	00178793          	addi	a5,a5,1
ffffffe000202cc0:	fcf43c23          	sd	a5,-40(s0)
    }

    if (base == 0) {
ffffffe000202cc4:	fbc42783          	lw	a5,-68(s0)
ffffffe000202cc8:	0007879b          	sext.w	a5,a5
ffffffe000202ccc:	06079c63          	bnez	a5,ffffffe000202d44 <strtol+0x128>
        if (*p == '0') {
ffffffe000202cd0:	fd843783          	ld	a5,-40(s0)
ffffffe000202cd4:	0007c783          	lbu	a5,0(a5)
ffffffe000202cd8:	00078713          	mv	a4,a5
ffffffe000202cdc:	03000793          	li	a5,48
ffffffe000202ce0:	04f71e63          	bne	a4,a5,ffffffe000202d3c <strtol+0x120>
            p++;
ffffffe000202ce4:	fd843783          	ld	a5,-40(s0)
ffffffe000202ce8:	00178793          	addi	a5,a5,1
ffffffe000202cec:	fcf43c23          	sd	a5,-40(s0)
            if (*p == 'x' || *p == 'X') {
ffffffe000202cf0:	fd843783          	ld	a5,-40(s0)
ffffffe000202cf4:	0007c783          	lbu	a5,0(a5)
ffffffe000202cf8:	00078713          	mv	a4,a5
ffffffe000202cfc:	07800793          	li	a5,120
ffffffe000202d00:	00f70c63          	beq	a4,a5,ffffffe000202d18 <strtol+0xfc>
ffffffe000202d04:	fd843783          	ld	a5,-40(s0)
ffffffe000202d08:	0007c783          	lbu	a5,0(a5)
ffffffe000202d0c:	00078713          	mv	a4,a5
ffffffe000202d10:	05800793          	li	a5,88
ffffffe000202d14:	00f71e63          	bne	a4,a5,ffffffe000202d30 <strtol+0x114>
                base = 16;
ffffffe000202d18:	01000793          	li	a5,16
ffffffe000202d1c:	faf42e23          	sw	a5,-68(s0)
                p++;
ffffffe000202d20:	fd843783          	ld	a5,-40(s0)
ffffffe000202d24:	00178793          	addi	a5,a5,1
ffffffe000202d28:	fcf43c23          	sd	a5,-40(s0)
ffffffe000202d2c:	0180006f          	j	ffffffe000202d44 <strtol+0x128>
            } else {
                base = 8;
ffffffe000202d30:	00800793          	li	a5,8
ffffffe000202d34:	faf42e23          	sw	a5,-68(s0)
ffffffe000202d38:	00c0006f          	j	ffffffe000202d44 <strtol+0x128>
            }
        } else {
            base = 10;
ffffffe000202d3c:	00a00793          	li	a5,10
ffffffe000202d40:	faf42e23          	sw	a5,-68(s0)
        }
    }

    while (1) {
        int digit;
        if (*p >= '0' && *p <= '9') {
ffffffe000202d44:	fd843783          	ld	a5,-40(s0)
ffffffe000202d48:	0007c783          	lbu	a5,0(a5)
ffffffe000202d4c:	00078713          	mv	a4,a5
ffffffe000202d50:	02f00793          	li	a5,47
ffffffe000202d54:	02e7f863          	bgeu	a5,a4,ffffffe000202d84 <strtol+0x168>
ffffffe000202d58:	fd843783          	ld	a5,-40(s0)
ffffffe000202d5c:	0007c783          	lbu	a5,0(a5)
ffffffe000202d60:	00078713          	mv	a4,a5
ffffffe000202d64:	03900793          	li	a5,57
ffffffe000202d68:	00e7ee63          	bltu	a5,a4,ffffffe000202d84 <strtol+0x168>
            digit = *p - '0';
ffffffe000202d6c:	fd843783          	ld	a5,-40(s0)
ffffffe000202d70:	0007c783          	lbu	a5,0(a5)
ffffffe000202d74:	0007879b          	sext.w	a5,a5
ffffffe000202d78:	fd07879b          	addiw	a5,a5,-48
ffffffe000202d7c:	fcf42a23          	sw	a5,-44(s0)
ffffffe000202d80:	0800006f          	j	ffffffe000202e00 <strtol+0x1e4>
        } else if (*p >= 'a' && *p <= 'z') {
ffffffe000202d84:	fd843783          	ld	a5,-40(s0)
ffffffe000202d88:	0007c783          	lbu	a5,0(a5)
ffffffe000202d8c:	00078713          	mv	a4,a5
ffffffe000202d90:	06000793          	li	a5,96
ffffffe000202d94:	02e7f863          	bgeu	a5,a4,ffffffe000202dc4 <strtol+0x1a8>
ffffffe000202d98:	fd843783          	ld	a5,-40(s0)
ffffffe000202d9c:	0007c783          	lbu	a5,0(a5)
ffffffe000202da0:	00078713          	mv	a4,a5
ffffffe000202da4:	07a00793          	li	a5,122
ffffffe000202da8:	00e7ee63          	bltu	a5,a4,ffffffe000202dc4 <strtol+0x1a8>
            digit = *p - ('a' - 10);
ffffffe000202dac:	fd843783          	ld	a5,-40(s0)
ffffffe000202db0:	0007c783          	lbu	a5,0(a5)
ffffffe000202db4:	0007879b          	sext.w	a5,a5
ffffffe000202db8:	fa97879b          	addiw	a5,a5,-87
ffffffe000202dbc:	fcf42a23          	sw	a5,-44(s0)
ffffffe000202dc0:	0400006f          	j	ffffffe000202e00 <strtol+0x1e4>
        } else if (*p >= 'A' && *p <= 'Z') {
ffffffe000202dc4:	fd843783          	ld	a5,-40(s0)
ffffffe000202dc8:	0007c783          	lbu	a5,0(a5)
ffffffe000202dcc:	00078713          	mv	a4,a5
ffffffe000202dd0:	04000793          	li	a5,64
ffffffe000202dd4:	06e7f863          	bgeu	a5,a4,ffffffe000202e44 <strtol+0x228>
ffffffe000202dd8:	fd843783          	ld	a5,-40(s0)
ffffffe000202ddc:	0007c783          	lbu	a5,0(a5)
ffffffe000202de0:	00078713          	mv	a4,a5
ffffffe000202de4:	05a00793          	li	a5,90
ffffffe000202de8:	04e7ee63          	bltu	a5,a4,ffffffe000202e44 <strtol+0x228>
            digit = *p - ('A' - 10);
ffffffe000202dec:	fd843783          	ld	a5,-40(s0)
ffffffe000202df0:	0007c783          	lbu	a5,0(a5)
ffffffe000202df4:	0007879b          	sext.w	a5,a5
ffffffe000202df8:	fc97879b          	addiw	a5,a5,-55
ffffffe000202dfc:	fcf42a23          	sw	a5,-44(s0)
        } else {
            break;
        }

        if (digit >= base) {
ffffffe000202e00:	fd442783          	lw	a5,-44(s0)
ffffffe000202e04:	00078713          	mv	a4,a5
ffffffe000202e08:	fbc42783          	lw	a5,-68(s0)
ffffffe000202e0c:	0007071b          	sext.w	a4,a4
ffffffe000202e10:	0007879b          	sext.w	a5,a5
ffffffe000202e14:	02f75663          	bge	a4,a5,ffffffe000202e40 <strtol+0x224>
            break;
        }

        ret = ret * base + digit;
ffffffe000202e18:	fbc42703          	lw	a4,-68(s0)
ffffffe000202e1c:	fe843783          	ld	a5,-24(s0)
ffffffe000202e20:	02f70733          	mul	a4,a4,a5
ffffffe000202e24:	fd442783          	lw	a5,-44(s0)
ffffffe000202e28:	00f707b3          	add	a5,a4,a5
ffffffe000202e2c:	fef43423          	sd	a5,-24(s0)
        p++;
ffffffe000202e30:	fd843783          	ld	a5,-40(s0)
ffffffe000202e34:	00178793          	addi	a5,a5,1
ffffffe000202e38:	fcf43c23          	sd	a5,-40(s0)
    while (1) {
ffffffe000202e3c:	f09ff06f          	j	ffffffe000202d44 <strtol+0x128>
            break;
ffffffe000202e40:	00000013          	nop
    }

    if (endptr) {
ffffffe000202e44:	fc043783          	ld	a5,-64(s0)
ffffffe000202e48:	00078863          	beqz	a5,ffffffe000202e58 <strtol+0x23c>
        *endptr = (char *)p;
ffffffe000202e4c:	fc043783          	ld	a5,-64(s0)
ffffffe000202e50:	fd843703          	ld	a4,-40(s0)
ffffffe000202e54:	00e7b023          	sd	a4,0(a5)
    }

    return neg ? -ret : ret;
ffffffe000202e58:	fe744783          	lbu	a5,-25(s0)
ffffffe000202e5c:	0ff7f793          	zext.b	a5,a5
ffffffe000202e60:	00078863          	beqz	a5,ffffffe000202e70 <strtol+0x254>
ffffffe000202e64:	fe843783          	ld	a5,-24(s0)
ffffffe000202e68:	40f007b3          	neg	a5,a5
ffffffe000202e6c:	0080006f          	j	ffffffe000202e74 <strtol+0x258>
ffffffe000202e70:	fe843783          	ld	a5,-24(s0)
}
ffffffe000202e74:	00078513          	mv	a0,a5
ffffffe000202e78:	04813083          	ld	ra,72(sp)
ffffffe000202e7c:	04013403          	ld	s0,64(sp)
ffffffe000202e80:	05010113          	addi	sp,sp,80
ffffffe000202e84:	00008067          	ret

ffffffe000202e88 <puts_wo_nl>:

// puts without newline
static int puts_wo_nl(int (*putch)(int), const char *s) {
ffffffe000202e88:	fd010113          	addi	sp,sp,-48
ffffffe000202e8c:	02113423          	sd	ra,40(sp)
ffffffe000202e90:	02813023          	sd	s0,32(sp)
ffffffe000202e94:	03010413          	addi	s0,sp,48
ffffffe000202e98:	fca43c23          	sd	a0,-40(s0)
ffffffe000202e9c:	fcb43823          	sd	a1,-48(s0)
    if (!s) {
ffffffe000202ea0:	fd043783          	ld	a5,-48(s0)
ffffffe000202ea4:	00079863          	bnez	a5,ffffffe000202eb4 <puts_wo_nl+0x2c>
        s = "(null)";
ffffffe000202ea8:	00003797          	auipc	a5,0x3
ffffffe000202eac:	62878793          	addi	a5,a5,1576 # ffffffe0002064d0 <_srodata+0x4d0>
ffffffe000202eb0:	fcf43823          	sd	a5,-48(s0)
    }
    const char *p = s;
ffffffe000202eb4:	fd043783          	ld	a5,-48(s0)
ffffffe000202eb8:	fef43423          	sd	a5,-24(s0)
    while (*p) {
ffffffe000202ebc:	0240006f          	j	ffffffe000202ee0 <puts_wo_nl+0x58>
        putch(*p++);
ffffffe000202ec0:	fe843783          	ld	a5,-24(s0)
ffffffe000202ec4:	00178713          	addi	a4,a5,1
ffffffe000202ec8:	fee43423          	sd	a4,-24(s0)
ffffffe000202ecc:	0007c783          	lbu	a5,0(a5)
ffffffe000202ed0:	0007871b          	sext.w	a4,a5
ffffffe000202ed4:	fd843783          	ld	a5,-40(s0)
ffffffe000202ed8:	00070513          	mv	a0,a4
ffffffe000202edc:	000780e7          	jalr	a5
    while (*p) {
ffffffe000202ee0:	fe843783          	ld	a5,-24(s0)
ffffffe000202ee4:	0007c783          	lbu	a5,0(a5)
ffffffe000202ee8:	fc079ce3          	bnez	a5,ffffffe000202ec0 <puts_wo_nl+0x38>
    }
    return p - s;
ffffffe000202eec:	fe843703          	ld	a4,-24(s0)
ffffffe000202ef0:	fd043783          	ld	a5,-48(s0)
ffffffe000202ef4:	40f707b3          	sub	a5,a4,a5
ffffffe000202ef8:	0007879b          	sext.w	a5,a5
}
ffffffe000202efc:	00078513          	mv	a0,a5
ffffffe000202f00:	02813083          	ld	ra,40(sp)
ffffffe000202f04:	02013403          	ld	s0,32(sp)
ffffffe000202f08:	03010113          	addi	sp,sp,48
ffffffe000202f0c:	00008067          	ret

ffffffe000202f10 <print_dec_int>:

static int print_dec_int(int (*putch)(int), unsigned long num, bool is_signed, struct fmt_flags *flags) {
ffffffe000202f10:	f9010113          	addi	sp,sp,-112
ffffffe000202f14:	06113423          	sd	ra,104(sp)
ffffffe000202f18:	06813023          	sd	s0,96(sp)
ffffffe000202f1c:	07010413          	addi	s0,sp,112
ffffffe000202f20:	faa43423          	sd	a0,-88(s0)
ffffffe000202f24:	fab43023          	sd	a1,-96(s0)
ffffffe000202f28:	00060793          	mv	a5,a2
ffffffe000202f2c:	f8d43823          	sd	a3,-112(s0)
ffffffe000202f30:	f8f40fa3          	sb	a5,-97(s0)
    if (is_signed && num == 0x8000000000000000UL) {
ffffffe000202f34:	f9f44783          	lbu	a5,-97(s0)
ffffffe000202f38:	0ff7f793          	zext.b	a5,a5
ffffffe000202f3c:	02078663          	beqz	a5,ffffffe000202f68 <print_dec_int+0x58>
ffffffe000202f40:	fa043703          	ld	a4,-96(s0)
ffffffe000202f44:	fff00793          	li	a5,-1
ffffffe000202f48:	03f79793          	slli	a5,a5,0x3f
ffffffe000202f4c:	00f71e63          	bne	a4,a5,ffffffe000202f68 <print_dec_int+0x58>
        // special case for 0x8000000000000000
        return puts_wo_nl(putch, "-9223372036854775808");
ffffffe000202f50:	00003597          	auipc	a1,0x3
ffffffe000202f54:	58858593          	addi	a1,a1,1416 # ffffffe0002064d8 <_srodata+0x4d8>
ffffffe000202f58:	fa843503          	ld	a0,-88(s0)
ffffffe000202f5c:	f2dff0ef          	jal	ffffffe000202e88 <puts_wo_nl>
ffffffe000202f60:	00050793          	mv	a5,a0
ffffffe000202f64:	2a00006f          	j	ffffffe000203204 <print_dec_int+0x2f4>
    }

    if (flags->prec == 0 && num == 0) {
ffffffe000202f68:	f9043783          	ld	a5,-112(s0)
ffffffe000202f6c:	00c7a783          	lw	a5,12(a5)
ffffffe000202f70:	00079a63          	bnez	a5,ffffffe000202f84 <print_dec_int+0x74>
ffffffe000202f74:	fa043783          	ld	a5,-96(s0)
ffffffe000202f78:	00079663          	bnez	a5,ffffffe000202f84 <print_dec_int+0x74>
        return 0;
ffffffe000202f7c:	00000793          	li	a5,0
ffffffe000202f80:	2840006f          	j	ffffffe000203204 <print_dec_int+0x2f4>
    }

    bool neg = false;
ffffffe000202f84:	fe0407a3          	sb	zero,-17(s0)

    if (is_signed && (long)num < 0) {
ffffffe000202f88:	f9f44783          	lbu	a5,-97(s0)
ffffffe000202f8c:	0ff7f793          	zext.b	a5,a5
ffffffe000202f90:	02078063          	beqz	a5,ffffffe000202fb0 <print_dec_int+0xa0>
ffffffe000202f94:	fa043783          	ld	a5,-96(s0)
ffffffe000202f98:	0007dc63          	bgez	a5,ffffffe000202fb0 <print_dec_int+0xa0>
        neg = true;
ffffffe000202f9c:	00100793          	li	a5,1
ffffffe000202fa0:	fef407a3          	sb	a5,-17(s0)
        num = -num;
ffffffe000202fa4:	fa043783          	ld	a5,-96(s0)
ffffffe000202fa8:	40f007b3          	neg	a5,a5
ffffffe000202fac:	faf43023          	sd	a5,-96(s0)
    }

    char buf[20];
    int decdigits = 0;
ffffffe000202fb0:	fe042423          	sw	zero,-24(s0)

    bool has_sign_char = is_signed && (neg || flags->sign || flags->spaceflag);
ffffffe000202fb4:	f9f44783          	lbu	a5,-97(s0)
ffffffe000202fb8:	0ff7f793          	zext.b	a5,a5
ffffffe000202fbc:	02078863          	beqz	a5,ffffffe000202fec <print_dec_int+0xdc>
ffffffe000202fc0:	fef44783          	lbu	a5,-17(s0)
ffffffe000202fc4:	0ff7f793          	zext.b	a5,a5
ffffffe000202fc8:	00079e63          	bnez	a5,ffffffe000202fe4 <print_dec_int+0xd4>
ffffffe000202fcc:	f9043783          	ld	a5,-112(s0)
ffffffe000202fd0:	0057c783          	lbu	a5,5(a5)
ffffffe000202fd4:	00079863          	bnez	a5,ffffffe000202fe4 <print_dec_int+0xd4>
ffffffe000202fd8:	f9043783          	ld	a5,-112(s0)
ffffffe000202fdc:	0047c783          	lbu	a5,4(a5)
ffffffe000202fe0:	00078663          	beqz	a5,ffffffe000202fec <print_dec_int+0xdc>
ffffffe000202fe4:	00100793          	li	a5,1
ffffffe000202fe8:	0080006f          	j	ffffffe000202ff0 <print_dec_int+0xe0>
ffffffe000202fec:	00000793          	li	a5,0
ffffffe000202ff0:	fcf40ba3          	sb	a5,-41(s0)
ffffffe000202ff4:	fd744783          	lbu	a5,-41(s0)
ffffffe000202ff8:	0017f793          	andi	a5,a5,1
ffffffe000202ffc:	fcf40ba3          	sb	a5,-41(s0)

    do {
        buf[decdigits++] = num % 10 + '0';
ffffffe000203000:	fa043703          	ld	a4,-96(s0)
ffffffe000203004:	00a00793          	li	a5,10
ffffffe000203008:	02f777b3          	remu	a5,a4,a5
ffffffe00020300c:	0ff7f713          	zext.b	a4,a5
ffffffe000203010:	fe842783          	lw	a5,-24(s0)
ffffffe000203014:	0017869b          	addiw	a3,a5,1
ffffffe000203018:	fed42423          	sw	a3,-24(s0)
ffffffe00020301c:	0307071b          	addiw	a4,a4,48
ffffffe000203020:	0ff77713          	zext.b	a4,a4
ffffffe000203024:	ff078793          	addi	a5,a5,-16
ffffffe000203028:	008787b3          	add	a5,a5,s0
ffffffe00020302c:	fce78423          	sb	a4,-56(a5)
        num /= 10;
ffffffe000203030:	fa043703          	ld	a4,-96(s0)
ffffffe000203034:	00a00793          	li	a5,10
ffffffe000203038:	02f757b3          	divu	a5,a4,a5
ffffffe00020303c:	faf43023          	sd	a5,-96(s0)
    } while (num);
ffffffe000203040:	fa043783          	ld	a5,-96(s0)
ffffffe000203044:	fa079ee3          	bnez	a5,ffffffe000203000 <print_dec_int+0xf0>

    if (flags->prec == -1 && flags->zeroflag) {
ffffffe000203048:	f9043783          	ld	a5,-112(s0)
ffffffe00020304c:	00c7a783          	lw	a5,12(a5)
ffffffe000203050:	00078713          	mv	a4,a5
ffffffe000203054:	fff00793          	li	a5,-1
ffffffe000203058:	02f71063          	bne	a4,a5,ffffffe000203078 <print_dec_int+0x168>
ffffffe00020305c:	f9043783          	ld	a5,-112(s0)
ffffffe000203060:	0037c783          	lbu	a5,3(a5)
ffffffe000203064:	00078a63          	beqz	a5,ffffffe000203078 <print_dec_int+0x168>
        flags->prec = flags->width;
ffffffe000203068:	f9043783          	ld	a5,-112(s0)
ffffffe00020306c:	0087a703          	lw	a4,8(a5)
ffffffe000203070:	f9043783          	ld	a5,-112(s0)
ffffffe000203074:	00e7a623          	sw	a4,12(a5)
    }

    int written = 0;
ffffffe000203078:	fe042223          	sw	zero,-28(s0)

    for (int i = flags->width - __MAX(decdigits, flags->prec) - has_sign_char; i > 0; i--) {
ffffffe00020307c:	f9043783          	ld	a5,-112(s0)
ffffffe000203080:	0087a703          	lw	a4,8(a5)
ffffffe000203084:	fe842783          	lw	a5,-24(s0)
ffffffe000203088:	fcf42823          	sw	a5,-48(s0)
ffffffe00020308c:	f9043783          	ld	a5,-112(s0)
ffffffe000203090:	00c7a783          	lw	a5,12(a5)
ffffffe000203094:	fcf42623          	sw	a5,-52(s0)
ffffffe000203098:	fd042783          	lw	a5,-48(s0)
ffffffe00020309c:	00078593          	mv	a1,a5
ffffffe0002030a0:	fcc42783          	lw	a5,-52(s0)
ffffffe0002030a4:	00078613          	mv	a2,a5
ffffffe0002030a8:	0006069b          	sext.w	a3,a2
ffffffe0002030ac:	0005879b          	sext.w	a5,a1
ffffffe0002030b0:	00f6d463          	bge	a3,a5,ffffffe0002030b8 <print_dec_int+0x1a8>
ffffffe0002030b4:	00058613          	mv	a2,a1
ffffffe0002030b8:	0006079b          	sext.w	a5,a2
ffffffe0002030bc:	40f707bb          	subw	a5,a4,a5
ffffffe0002030c0:	0007871b          	sext.w	a4,a5
ffffffe0002030c4:	fd744783          	lbu	a5,-41(s0)
ffffffe0002030c8:	0007879b          	sext.w	a5,a5
ffffffe0002030cc:	40f707bb          	subw	a5,a4,a5
ffffffe0002030d0:	fef42023          	sw	a5,-32(s0)
ffffffe0002030d4:	0280006f          	j	ffffffe0002030fc <print_dec_int+0x1ec>
        putch(' ');
ffffffe0002030d8:	fa843783          	ld	a5,-88(s0)
ffffffe0002030dc:	02000513          	li	a0,32
ffffffe0002030e0:	000780e7          	jalr	a5
        ++written;
ffffffe0002030e4:	fe442783          	lw	a5,-28(s0)
ffffffe0002030e8:	0017879b          	addiw	a5,a5,1
ffffffe0002030ec:	fef42223          	sw	a5,-28(s0)
    for (int i = flags->width - __MAX(decdigits, flags->prec) - has_sign_char; i > 0; i--) {
ffffffe0002030f0:	fe042783          	lw	a5,-32(s0)
ffffffe0002030f4:	fff7879b          	addiw	a5,a5,-1
ffffffe0002030f8:	fef42023          	sw	a5,-32(s0)
ffffffe0002030fc:	fe042783          	lw	a5,-32(s0)
ffffffe000203100:	0007879b          	sext.w	a5,a5
ffffffe000203104:	fcf04ae3          	bgtz	a5,ffffffe0002030d8 <print_dec_int+0x1c8>
    }

    if (has_sign_char) {
ffffffe000203108:	fd744783          	lbu	a5,-41(s0)
ffffffe00020310c:	0ff7f793          	zext.b	a5,a5
ffffffe000203110:	04078463          	beqz	a5,ffffffe000203158 <print_dec_int+0x248>
        putch(neg ? '-' : flags->sign ? '+' : ' ');
ffffffe000203114:	fef44783          	lbu	a5,-17(s0)
ffffffe000203118:	0ff7f793          	zext.b	a5,a5
ffffffe00020311c:	00078663          	beqz	a5,ffffffe000203128 <print_dec_int+0x218>
ffffffe000203120:	02d00793          	li	a5,45
ffffffe000203124:	01c0006f          	j	ffffffe000203140 <print_dec_int+0x230>
ffffffe000203128:	f9043783          	ld	a5,-112(s0)
ffffffe00020312c:	0057c783          	lbu	a5,5(a5)
ffffffe000203130:	00078663          	beqz	a5,ffffffe00020313c <print_dec_int+0x22c>
ffffffe000203134:	02b00793          	li	a5,43
ffffffe000203138:	0080006f          	j	ffffffe000203140 <print_dec_int+0x230>
ffffffe00020313c:	02000793          	li	a5,32
ffffffe000203140:	fa843703          	ld	a4,-88(s0)
ffffffe000203144:	00078513          	mv	a0,a5
ffffffe000203148:	000700e7          	jalr	a4
        ++written;
ffffffe00020314c:	fe442783          	lw	a5,-28(s0)
ffffffe000203150:	0017879b          	addiw	a5,a5,1
ffffffe000203154:	fef42223          	sw	a5,-28(s0)
    }

    for (int i = decdigits; i < flags->prec - has_sign_char; i++) {
ffffffe000203158:	fe842783          	lw	a5,-24(s0)
ffffffe00020315c:	fcf42e23          	sw	a5,-36(s0)
ffffffe000203160:	0280006f          	j	ffffffe000203188 <print_dec_int+0x278>
        putch('0');
ffffffe000203164:	fa843783          	ld	a5,-88(s0)
ffffffe000203168:	03000513          	li	a0,48
ffffffe00020316c:	000780e7          	jalr	a5
        ++written;
ffffffe000203170:	fe442783          	lw	a5,-28(s0)
ffffffe000203174:	0017879b          	addiw	a5,a5,1
ffffffe000203178:	fef42223          	sw	a5,-28(s0)
    for (int i = decdigits; i < flags->prec - has_sign_char; i++) {
ffffffe00020317c:	fdc42783          	lw	a5,-36(s0)
ffffffe000203180:	0017879b          	addiw	a5,a5,1
ffffffe000203184:	fcf42e23          	sw	a5,-36(s0)
ffffffe000203188:	f9043783          	ld	a5,-112(s0)
ffffffe00020318c:	00c7a703          	lw	a4,12(a5)
ffffffe000203190:	fd744783          	lbu	a5,-41(s0)
ffffffe000203194:	0007879b          	sext.w	a5,a5
ffffffe000203198:	40f707bb          	subw	a5,a4,a5
ffffffe00020319c:	0007871b          	sext.w	a4,a5
ffffffe0002031a0:	fdc42783          	lw	a5,-36(s0)
ffffffe0002031a4:	0007879b          	sext.w	a5,a5
ffffffe0002031a8:	fae7cee3          	blt	a5,a4,ffffffe000203164 <print_dec_int+0x254>
    }

    for (int i = decdigits - 1; i >= 0; i--) {
ffffffe0002031ac:	fe842783          	lw	a5,-24(s0)
ffffffe0002031b0:	fff7879b          	addiw	a5,a5,-1
ffffffe0002031b4:	fcf42c23          	sw	a5,-40(s0)
ffffffe0002031b8:	03c0006f          	j	ffffffe0002031f4 <print_dec_int+0x2e4>
        putch(buf[i]);
ffffffe0002031bc:	fd842783          	lw	a5,-40(s0)
ffffffe0002031c0:	ff078793          	addi	a5,a5,-16
ffffffe0002031c4:	008787b3          	add	a5,a5,s0
ffffffe0002031c8:	fc87c783          	lbu	a5,-56(a5)
ffffffe0002031cc:	0007871b          	sext.w	a4,a5
ffffffe0002031d0:	fa843783          	ld	a5,-88(s0)
ffffffe0002031d4:	00070513          	mv	a0,a4
ffffffe0002031d8:	000780e7          	jalr	a5
        ++written;
ffffffe0002031dc:	fe442783          	lw	a5,-28(s0)
ffffffe0002031e0:	0017879b          	addiw	a5,a5,1
ffffffe0002031e4:	fef42223          	sw	a5,-28(s0)
    for (int i = decdigits - 1; i >= 0; i--) {
ffffffe0002031e8:	fd842783          	lw	a5,-40(s0)
ffffffe0002031ec:	fff7879b          	addiw	a5,a5,-1
ffffffe0002031f0:	fcf42c23          	sw	a5,-40(s0)
ffffffe0002031f4:	fd842783          	lw	a5,-40(s0)
ffffffe0002031f8:	0007879b          	sext.w	a5,a5
ffffffe0002031fc:	fc07d0e3          	bgez	a5,ffffffe0002031bc <print_dec_int+0x2ac>
    }

    return written;
ffffffe000203200:	fe442783          	lw	a5,-28(s0)
}
ffffffe000203204:	00078513          	mv	a0,a5
ffffffe000203208:	06813083          	ld	ra,104(sp)
ffffffe00020320c:	06013403          	ld	s0,96(sp)
ffffffe000203210:	07010113          	addi	sp,sp,112
ffffffe000203214:	00008067          	ret

ffffffe000203218 <vprintfmt>:

int vprintfmt(int (*putch)(int), const char *fmt, va_list vl) {
ffffffe000203218:	f4010113          	addi	sp,sp,-192
ffffffe00020321c:	0a113c23          	sd	ra,184(sp)
ffffffe000203220:	0a813823          	sd	s0,176(sp)
ffffffe000203224:	0c010413          	addi	s0,sp,192
ffffffe000203228:	f4a43c23          	sd	a0,-168(s0)
ffffffe00020322c:	f4b43823          	sd	a1,-176(s0)
ffffffe000203230:	f4c43423          	sd	a2,-184(s0)
    static const char lowerxdigits[] = "0123456789abcdef";
    static const char upperxdigits[] = "0123456789ABCDEF";

    struct fmt_flags flags = {};
ffffffe000203234:	f8043023          	sd	zero,-128(s0)
ffffffe000203238:	f8043423          	sd	zero,-120(s0)

    int written = 0;
ffffffe00020323c:	fe042623          	sw	zero,-20(s0)

    for (; *fmt; fmt++) {
ffffffe000203240:	7a40006f          	j	ffffffe0002039e4 <vprintfmt+0x7cc>
        if (flags.in_format) {
ffffffe000203244:	f8044783          	lbu	a5,-128(s0)
ffffffe000203248:	72078e63          	beqz	a5,ffffffe000203984 <vprintfmt+0x76c>
            if (*fmt == '#') {
ffffffe00020324c:	f5043783          	ld	a5,-176(s0)
ffffffe000203250:	0007c783          	lbu	a5,0(a5)
ffffffe000203254:	00078713          	mv	a4,a5
ffffffe000203258:	02300793          	li	a5,35
ffffffe00020325c:	00f71863          	bne	a4,a5,ffffffe00020326c <vprintfmt+0x54>
                flags.sharpflag = true;
ffffffe000203260:	00100793          	li	a5,1
ffffffe000203264:	f8f40123          	sb	a5,-126(s0)
ffffffe000203268:	7700006f          	j	ffffffe0002039d8 <vprintfmt+0x7c0>
            } else if (*fmt == '0') {
ffffffe00020326c:	f5043783          	ld	a5,-176(s0)
ffffffe000203270:	0007c783          	lbu	a5,0(a5)
ffffffe000203274:	00078713          	mv	a4,a5
ffffffe000203278:	03000793          	li	a5,48
ffffffe00020327c:	00f71863          	bne	a4,a5,ffffffe00020328c <vprintfmt+0x74>
                flags.zeroflag = true;
ffffffe000203280:	00100793          	li	a5,1
ffffffe000203284:	f8f401a3          	sb	a5,-125(s0)
ffffffe000203288:	7500006f          	j	ffffffe0002039d8 <vprintfmt+0x7c0>
            } else if (*fmt == 'l' || *fmt == 'z' || *fmt == 't' || *fmt == 'j') {
ffffffe00020328c:	f5043783          	ld	a5,-176(s0)
ffffffe000203290:	0007c783          	lbu	a5,0(a5)
ffffffe000203294:	00078713          	mv	a4,a5
ffffffe000203298:	06c00793          	li	a5,108
ffffffe00020329c:	04f70063          	beq	a4,a5,ffffffe0002032dc <vprintfmt+0xc4>
ffffffe0002032a0:	f5043783          	ld	a5,-176(s0)
ffffffe0002032a4:	0007c783          	lbu	a5,0(a5)
ffffffe0002032a8:	00078713          	mv	a4,a5
ffffffe0002032ac:	07a00793          	li	a5,122
ffffffe0002032b0:	02f70663          	beq	a4,a5,ffffffe0002032dc <vprintfmt+0xc4>
ffffffe0002032b4:	f5043783          	ld	a5,-176(s0)
ffffffe0002032b8:	0007c783          	lbu	a5,0(a5)
ffffffe0002032bc:	00078713          	mv	a4,a5
ffffffe0002032c0:	07400793          	li	a5,116
ffffffe0002032c4:	00f70c63          	beq	a4,a5,ffffffe0002032dc <vprintfmt+0xc4>
ffffffe0002032c8:	f5043783          	ld	a5,-176(s0)
ffffffe0002032cc:	0007c783          	lbu	a5,0(a5)
ffffffe0002032d0:	00078713          	mv	a4,a5
ffffffe0002032d4:	06a00793          	li	a5,106
ffffffe0002032d8:	00f71863          	bne	a4,a5,ffffffe0002032e8 <vprintfmt+0xd0>
                // l: long, z: size_t, t: ptrdiff_t, j: intmax_t
                flags.longflag = true;
ffffffe0002032dc:	00100793          	li	a5,1
ffffffe0002032e0:	f8f400a3          	sb	a5,-127(s0)
ffffffe0002032e4:	6f40006f          	j	ffffffe0002039d8 <vprintfmt+0x7c0>
            } else if (*fmt == '+') {
ffffffe0002032e8:	f5043783          	ld	a5,-176(s0)
ffffffe0002032ec:	0007c783          	lbu	a5,0(a5)
ffffffe0002032f0:	00078713          	mv	a4,a5
ffffffe0002032f4:	02b00793          	li	a5,43
ffffffe0002032f8:	00f71863          	bne	a4,a5,ffffffe000203308 <vprintfmt+0xf0>
                flags.sign = true;
ffffffe0002032fc:	00100793          	li	a5,1
ffffffe000203300:	f8f402a3          	sb	a5,-123(s0)
ffffffe000203304:	6d40006f          	j	ffffffe0002039d8 <vprintfmt+0x7c0>
            } else if (*fmt == ' ') {
ffffffe000203308:	f5043783          	ld	a5,-176(s0)
ffffffe00020330c:	0007c783          	lbu	a5,0(a5)
ffffffe000203310:	00078713          	mv	a4,a5
ffffffe000203314:	02000793          	li	a5,32
ffffffe000203318:	00f71863          	bne	a4,a5,ffffffe000203328 <vprintfmt+0x110>
                flags.spaceflag = true;
ffffffe00020331c:	00100793          	li	a5,1
ffffffe000203320:	f8f40223          	sb	a5,-124(s0)
ffffffe000203324:	6b40006f          	j	ffffffe0002039d8 <vprintfmt+0x7c0>
            } else if (*fmt == '*') {
ffffffe000203328:	f5043783          	ld	a5,-176(s0)
ffffffe00020332c:	0007c783          	lbu	a5,0(a5)
ffffffe000203330:	00078713          	mv	a4,a5
ffffffe000203334:	02a00793          	li	a5,42
ffffffe000203338:	00f71e63          	bne	a4,a5,ffffffe000203354 <vprintfmt+0x13c>
                flags.width = va_arg(vl, int);
ffffffe00020333c:	f4843783          	ld	a5,-184(s0)
ffffffe000203340:	00878713          	addi	a4,a5,8
ffffffe000203344:	f4e43423          	sd	a4,-184(s0)
ffffffe000203348:	0007a783          	lw	a5,0(a5)
ffffffe00020334c:	f8f42423          	sw	a5,-120(s0)
ffffffe000203350:	6880006f          	j	ffffffe0002039d8 <vprintfmt+0x7c0>
            } else if (*fmt >= '1' && *fmt <= '9') {
ffffffe000203354:	f5043783          	ld	a5,-176(s0)
ffffffe000203358:	0007c783          	lbu	a5,0(a5)
ffffffe00020335c:	00078713          	mv	a4,a5
ffffffe000203360:	03000793          	li	a5,48
ffffffe000203364:	04e7f663          	bgeu	a5,a4,ffffffe0002033b0 <vprintfmt+0x198>
ffffffe000203368:	f5043783          	ld	a5,-176(s0)
ffffffe00020336c:	0007c783          	lbu	a5,0(a5)
ffffffe000203370:	00078713          	mv	a4,a5
ffffffe000203374:	03900793          	li	a5,57
ffffffe000203378:	02e7ec63          	bltu	a5,a4,ffffffe0002033b0 <vprintfmt+0x198>
                flags.width = strtol(fmt, (char **)&fmt, 10);
ffffffe00020337c:	f5043783          	ld	a5,-176(s0)
ffffffe000203380:	f5040713          	addi	a4,s0,-176
ffffffe000203384:	00a00613          	li	a2,10
ffffffe000203388:	00070593          	mv	a1,a4
ffffffe00020338c:	00078513          	mv	a0,a5
ffffffe000203390:	88dff0ef          	jal	ffffffe000202c1c <strtol>
ffffffe000203394:	00050793          	mv	a5,a0
ffffffe000203398:	0007879b          	sext.w	a5,a5
ffffffe00020339c:	f8f42423          	sw	a5,-120(s0)
                fmt--;
ffffffe0002033a0:	f5043783          	ld	a5,-176(s0)
ffffffe0002033a4:	fff78793          	addi	a5,a5,-1
ffffffe0002033a8:	f4f43823          	sd	a5,-176(s0)
ffffffe0002033ac:	62c0006f          	j	ffffffe0002039d8 <vprintfmt+0x7c0>
            } else if (*fmt == '.') {
ffffffe0002033b0:	f5043783          	ld	a5,-176(s0)
ffffffe0002033b4:	0007c783          	lbu	a5,0(a5)
ffffffe0002033b8:	00078713          	mv	a4,a5
ffffffe0002033bc:	02e00793          	li	a5,46
ffffffe0002033c0:	06f71863          	bne	a4,a5,ffffffe000203430 <vprintfmt+0x218>
                fmt++;
ffffffe0002033c4:	f5043783          	ld	a5,-176(s0)
ffffffe0002033c8:	00178793          	addi	a5,a5,1
ffffffe0002033cc:	f4f43823          	sd	a5,-176(s0)
                if (*fmt == '*') {
ffffffe0002033d0:	f5043783          	ld	a5,-176(s0)
ffffffe0002033d4:	0007c783          	lbu	a5,0(a5)
ffffffe0002033d8:	00078713          	mv	a4,a5
ffffffe0002033dc:	02a00793          	li	a5,42
ffffffe0002033e0:	00f71e63          	bne	a4,a5,ffffffe0002033fc <vprintfmt+0x1e4>
                    flags.prec = va_arg(vl, int);
ffffffe0002033e4:	f4843783          	ld	a5,-184(s0)
ffffffe0002033e8:	00878713          	addi	a4,a5,8
ffffffe0002033ec:	f4e43423          	sd	a4,-184(s0)
ffffffe0002033f0:	0007a783          	lw	a5,0(a5)
ffffffe0002033f4:	f8f42623          	sw	a5,-116(s0)
ffffffe0002033f8:	5e00006f          	j	ffffffe0002039d8 <vprintfmt+0x7c0>
                } else {
                    flags.prec = strtol(fmt, (char **)&fmt, 10);
ffffffe0002033fc:	f5043783          	ld	a5,-176(s0)
ffffffe000203400:	f5040713          	addi	a4,s0,-176
ffffffe000203404:	00a00613          	li	a2,10
ffffffe000203408:	00070593          	mv	a1,a4
ffffffe00020340c:	00078513          	mv	a0,a5
ffffffe000203410:	80dff0ef          	jal	ffffffe000202c1c <strtol>
ffffffe000203414:	00050793          	mv	a5,a0
ffffffe000203418:	0007879b          	sext.w	a5,a5
ffffffe00020341c:	f8f42623          	sw	a5,-116(s0)
                    fmt--;
ffffffe000203420:	f5043783          	ld	a5,-176(s0)
ffffffe000203424:	fff78793          	addi	a5,a5,-1
ffffffe000203428:	f4f43823          	sd	a5,-176(s0)
ffffffe00020342c:	5ac0006f          	j	ffffffe0002039d8 <vprintfmt+0x7c0>
                }
            } else if (*fmt == 'x' || *fmt == 'X' || *fmt == 'p') {
ffffffe000203430:	f5043783          	ld	a5,-176(s0)
ffffffe000203434:	0007c783          	lbu	a5,0(a5)
ffffffe000203438:	00078713          	mv	a4,a5
ffffffe00020343c:	07800793          	li	a5,120
ffffffe000203440:	02f70663          	beq	a4,a5,ffffffe00020346c <vprintfmt+0x254>
ffffffe000203444:	f5043783          	ld	a5,-176(s0)
ffffffe000203448:	0007c783          	lbu	a5,0(a5)
ffffffe00020344c:	00078713          	mv	a4,a5
ffffffe000203450:	05800793          	li	a5,88
ffffffe000203454:	00f70c63          	beq	a4,a5,ffffffe00020346c <vprintfmt+0x254>
ffffffe000203458:	f5043783          	ld	a5,-176(s0)
ffffffe00020345c:	0007c783          	lbu	a5,0(a5)
ffffffe000203460:	00078713          	mv	a4,a5
ffffffe000203464:	07000793          	li	a5,112
ffffffe000203468:	30f71263          	bne	a4,a5,ffffffe00020376c <vprintfmt+0x554>
                bool is_long = *fmt == 'p' || flags.longflag;
ffffffe00020346c:	f5043783          	ld	a5,-176(s0)
ffffffe000203470:	0007c783          	lbu	a5,0(a5)
ffffffe000203474:	00078713          	mv	a4,a5
ffffffe000203478:	07000793          	li	a5,112
ffffffe00020347c:	00f70663          	beq	a4,a5,ffffffe000203488 <vprintfmt+0x270>
ffffffe000203480:	f8144783          	lbu	a5,-127(s0)
ffffffe000203484:	00078663          	beqz	a5,ffffffe000203490 <vprintfmt+0x278>
ffffffe000203488:	00100793          	li	a5,1
ffffffe00020348c:	0080006f          	j	ffffffe000203494 <vprintfmt+0x27c>
ffffffe000203490:	00000793          	li	a5,0
ffffffe000203494:	faf403a3          	sb	a5,-89(s0)
ffffffe000203498:	fa744783          	lbu	a5,-89(s0)
ffffffe00020349c:	0017f793          	andi	a5,a5,1
ffffffe0002034a0:	faf403a3          	sb	a5,-89(s0)

                unsigned long num = is_long ? va_arg(vl, unsigned long) : va_arg(vl, unsigned int);
ffffffe0002034a4:	fa744783          	lbu	a5,-89(s0)
ffffffe0002034a8:	0ff7f793          	zext.b	a5,a5
ffffffe0002034ac:	00078c63          	beqz	a5,ffffffe0002034c4 <vprintfmt+0x2ac>
ffffffe0002034b0:	f4843783          	ld	a5,-184(s0)
ffffffe0002034b4:	00878713          	addi	a4,a5,8
ffffffe0002034b8:	f4e43423          	sd	a4,-184(s0)
ffffffe0002034bc:	0007b783          	ld	a5,0(a5)
ffffffe0002034c0:	01c0006f          	j	ffffffe0002034dc <vprintfmt+0x2c4>
ffffffe0002034c4:	f4843783          	ld	a5,-184(s0)
ffffffe0002034c8:	00878713          	addi	a4,a5,8
ffffffe0002034cc:	f4e43423          	sd	a4,-184(s0)
ffffffe0002034d0:	0007a783          	lw	a5,0(a5)
ffffffe0002034d4:	02079793          	slli	a5,a5,0x20
ffffffe0002034d8:	0207d793          	srli	a5,a5,0x20
ffffffe0002034dc:	fef43023          	sd	a5,-32(s0)

                if (flags.prec == 0 && num == 0 && *fmt != 'p') {
ffffffe0002034e0:	f8c42783          	lw	a5,-116(s0)
ffffffe0002034e4:	02079463          	bnez	a5,ffffffe00020350c <vprintfmt+0x2f4>
ffffffe0002034e8:	fe043783          	ld	a5,-32(s0)
ffffffe0002034ec:	02079063          	bnez	a5,ffffffe00020350c <vprintfmt+0x2f4>
ffffffe0002034f0:	f5043783          	ld	a5,-176(s0)
ffffffe0002034f4:	0007c783          	lbu	a5,0(a5)
ffffffe0002034f8:	00078713          	mv	a4,a5
ffffffe0002034fc:	07000793          	li	a5,112
ffffffe000203500:	00f70663          	beq	a4,a5,ffffffe00020350c <vprintfmt+0x2f4>
                    flags.in_format = false;
ffffffe000203504:	f8040023          	sb	zero,-128(s0)
ffffffe000203508:	4d00006f          	j	ffffffe0002039d8 <vprintfmt+0x7c0>
                    continue;
                }

                // 0x prefix for pointers, or, if # flag is set and non-zero
                bool prefix = *fmt == 'p' || (flags.sharpflag && num != 0);
ffffffe00020350c:	f5043783          	ld	a5,-176(s0)
ffffffe000203510:	0007c783          	lbu	a5,0(a5)
ffffffe000203514:	00078713          	mv	a4,a5
ffffffe000203518:	07000793          	li	a5,112
ffffffe00020351c:	00f70a63          	beq	a4,a5,ffffffe000203530 <vprintfmt+0x318>
ffffffe000203520:	f8244783          	lbu	a5,-126(s0)
ffffffe000203524:	00078a63          	beqz	a5,ffffffe000203538 <vprintfmt+0x320>
ffffffe000203528:	fe043783          	ld	a5,-32(s0)
ffffffe00020352c:	00078663          	beqz	a5,ffffffe000203538 <vprintfmt+0x320>
ffffffe000203530:	00100793          	li	a5,1
ffffffe000203534:	0080006f          	j	ffffffe00020353c <vprintfmt+0x324>
ffffffe000203538:	00000793          	li	a5,0
ffffffe00020353c:	faf40323          	sb	a5,-90(s0)
ffffffe000203540:	fa644783          	lbu	a5,-90(s0)
ffffffe000203544:	0017f793          	andi	a5,a5,1
ffffffe000203548:	faf40323          	sb	a5,-90(s0)

                int hexdigits = 0;
ffffffe00020354c:	fc042e23          	sw	zero,-36(s0)
                const char *xdigits = *fmt == 'X' ? upperxdigits : lowerxdigits;
ffffffe000203550:	f5043783          	ld	a5,-176(s0)
ffffffe000203554:	0007c783          	lbu	a5,0(a5)
ffffffe000203558:	00078713          	mv	a4,a5
ffffffe00020355c:	05800793          	li	a5,88
ffffffe000203560:	00f71863          	bne	a4,a5,ffffffe000203570 <vprintfmt+0x358>
ffffffe000203564:	00003797          	auipc	a5,0x3
ffffffe000203568:	f8c78793          	addi	a5,a5,-116 # ffffffe0002064f0 <upperxdigits.1>
ffffffe00020356c:	00c0006f          	j	ffffffe000203578 <vprintfmt+0x360>
ffffffe000203570:	00003797          	auipc	a5,0x3
ffffffe000203574:	f9878793          	addi	a5,a5,-104 # ffffffe000206508 <lowerxdigits.0>
ffffffe000203578:	f8f43c23          	sd	a5,-104(s0)
                char buf[2 * sizeof(unsigned long)];

                do {
                    buf[hexdigits++] = xdigits[num & 0xf];
ffffffe00020357c:	fe043783          	ld	a5,-32(s0)
ffffffe000203580:	00f7f793          	andi	a5,a5,15
ffffffe000203584:	f9843703          	ld	a4,-104(s0)
ffffffe000203588:	00f70733          	add	a4,a4,a5
ffffffe00020358c:	fdc42783          	lw	a5,-36(s0)
ffffffe000203590:	0017869b          	addiw	a3,a5,1
ffffffe000203594:	fcd42e23          	sw	a3,-36(s0)
ffffffe000203598:	00074703          	lbu	a4,0(a4)
ffffffe00020359c:	ff078793          	addi	a5,a5,-16
ffffffe0002035a0:	008787b3          	add	a5,a5,s0
ffffffe0002035a4:	f8e78023          	sb	a4,-128(a5)
                    num >>= 4;
ffffffe0002035a8:	fe043783          	ld	a5,-32(s0)
ffffffe0002035ac:	0047d793          	srli	a5,a5,0x4
ffffffe0002035b0:	fef43023          	sd	a5,-32(s0)
                } while (num);
ffffffe0002035b4:	fe043783          	ld	a5,-32(s0)
ffffffe0002035b8:	fc0792e3          	bnez	a5,ffffffe00020357c <vprintfmt+0x364>

                if (flags.prec == -1 && flags.zeroflag) {
ffffffe0002035bc:	f8c42783          	lw	a5,-116(s0)
ffffffe0002035c0:	00078713          	mv	a4,a5
ffffffe0002035c4:	fff00793          	li	a5,-1
ffffffe0002035c8:	02f71663          	bne	a4,a5,ffffffe0002035f4 <vprintfmt+0x3dc>
ffffffe0002035cc:	f8344783          	lbu	a5,-125(s0)
ffffffe0002035d0:	02078263          	beqz	a5,ffffffe0002035f4 <vprintfmt+0x3dc>
                    flags.prec = flags.width - 2 * prefix;
ffffffe0002035d4:	f8842703          	lw	a4,-120(s0)
ffffffe0002035d8:	fa644783          	lbu	a5,-90(s0)
ffffffe0002035dc:	0007879b          	sext.w	a5,a5
ffffffe0002035e0:	0017979b          	slliw	a5,a5,0x1
ffffffe0002035e4:	0007879b          	sext.w	a5,a5
ffffffe0002035e8:	40f707bb          	subw	a5,a4,a5
ffffffe0002035ec:	0007879b          	sext.w	a5,a5
ffffffe0002035f0:	f8f42623          	sw	a5,-116(s0)
                }

                for (int i = flags.width - 2 * prefix - __MAX(hexdigits, flags.prec); i > 0; i--) {
ffffffe0002035f4:	f8842703          	lw	a4,-120(s0)
ffffffe0002035f8:	fa644783          	lbu	a5,-90(s0)
ffffffe0002035fc:	0007879b          	sext.w	a5,a5
ffffffe000203600:	0017979b          	slliw	a5,a5,0x1
ffffffe000203604:	0007879b          	sext.w	a5,a5
ffffffe000203608:	40f707bb          	subw	a5,a4,a5
ffffffe00020360c:	0007871b          	sext.w	a4,a5
ffffffe000203610:	fdc42783          	lw	a5,-36(s0)
ffffffe000203614:	f8f42a23          	sw	a5,-108(s0)
ffffffe000203618:	f8c42783          	lw	a5,-116(s0)
ffffffe00020361c:	f8f42823          	sw	a5,-112(s0)
ffffffe000203620:	f9442783          	lw	a5,-108(s0)
ffffffe000203624:	00078593          	mv	a1,a5
ffffffe000203628:	f9042783          	lw	a5,-112(s0)
ffffffe00020362c:	00078613          	mv	a2,a5
ffffffe000203630:	0006069b          	sext.w	a3,a2
ffffffe000203634:	0005879b          	sext.w	a5,a1
ffffffe000203638:	00f6d463          	bge	a3,a5,ffffffe000203640 <vprintfmt+0x428>
ffffffe00020363c:	00058613          	mv	a2,a1
ffffffe000203640:	0006079b          	sext.w	a5,a2
ffffffe000203644:	40f707bb          	subw	a5,a4,a5
ffffffe000203648:	fcf42c23          	sw	a5,-40(s0)
ffffffe00020364c:	0280006f          	j	ffffffe000203674 <vprintfmt+0x45c>
                    putch(' ');
ffffffe000203650:	f5843783          	ld	a5,-168(s0)
ffffffe000203654:	02000513          	li	a0,32
ffffffe000203658:	000780e7          	jalr	a5
                    ++written;
ffffffe00020365c:	fec42783          	lw	a5,-20(s0)
ffffffe000203660:	0017879b          	addiw	a5,a5,1
ffffffe000203664:	fef42623          	sw	a5,-20(s0)
                for (int i = flags.width - 2 * prefix - __MAX(hexdigits, flags.prec); i > 0; i--) {
ffffffe000203668:	fd842783          	lw	a5,-40(s0)
ffffffe00020366c:	fff7879b          	addiw	a5,a5,-1
ffffffe000203670:	fcf42c23          	sw	a5,-40(s0)
ffffffe000203674:	fd842783          	lw	a5,-40(s0)
ffffffe000203678:	0007879b          	sext.w	a5,a5
ffffffe00020367c:	fcf04ae3          	bgtz	a5,ffffffe000203650 <vprintfmt+0x438>
                }

                if (prefix) {
ffffffe000203680:	fa644783          	lbu	a5,-90(s0)
ffffffe000203684:	0ff7f793          	zext.b	a5,a5
ffffffe000203688:	04078463          	beqz	a5,ffffffe0002036d0 <vprintfmt+0x4b8>
                    putch('0');
ffffffe00020368c:	f5843783          	ld	a5,-168(s0)
ffffffe000203690:	03000513          	li	a0,48
ffffffe000203694:	000780e7          	jalr	a5
                    putch(*fmt == 'X' ? 'X' : 'x');
ffffffe000203698:	f5043783          	ld	a5,-176(s0)
ffffffe00020369c:	0007c783          	lbu	a5,0(a5)
ffffffe0002036a0:	00078713          	mv	a4,a5
ffffffe0002036a4:	05800793          	li	a5,88
ffffffe0002036a8:	00f71663          	bne	a4,a5,ffffffe0002036b4 <vprintfmt+0x49c>
ffffffe0002036ac:	05800793          	li	a5,88
ffffffe0002036b0:	0080006f          	j	ffffffe0002036b8 <vprintfmt+0x4a0>
ffffffe0002036b4:	07800793          	li	a5,120
ffffffe0002036b8:	f5843703          	ld	a4,-168(s0)
ffffffe0002036bc:	00078513          	mv	a0,a5
ffffffe0002036c0:	000700e7          	jalr	a4
                    written += 2;
ffffffe0002036c4:	fec42783          	lw	a5,-20(s0)
ffffffe0002036c8:	0027879b          	addiw	a5,a5,2
ffffffe0002036cc:	fef42623          	sw	a5,-20(s0)
                }

                for (int i = hexdigits; i < flags.prec; i++) {
ffffffe0002036d0:	fdc42783          	lw	a5,-36(s0)
ffffffe0002036d4:	fcf42a23          	sw	a5,-44(s0)
ffffffe0002036d8:	0280006f          	j	ffffffe000203700 <vprintfmt+0x4e8>
                    putch('0');
ffffffe0002036dc:	f5843783          	ld	a5,-168(s0)
ffffffe0002036e0:	03000513          	li	a0,48
ffffffe0002036e4:	000780e7          	jalr	a5
                    ++written;
ffffffe0002036e8:	fec42783          	lw	a5,-20(s0)
ffffffe0002036ec:	0017879b          	addiw	a5,a5,1
ffffffe0002036f0:	fef42623          	sw	a5,-20(s0)
                for (int i = hexdigits; i < flags.prec; i++) {
ffffffe0002036f4:	fd442783          	lw	a5,-44(s0)
ffffffe0002036f8:	0017879b          	addiw	a5,a5,1
ffffffe0002036fc:	fcf42a23          	sw	a5,-44(s0)
ffffffe000203700:	f8c42703          	lw	a4,-116(s0)
ffffffe000203704:	fd442783          	lw	a5,-44(s0)
ffffffe000203708:	0007879b          	sext.w	a5,a5
ffffffe00020370c:	fce7c8e3          	blt	a5,a4,ffffffe0002036dc <vprintfmt+0x4c4>
                }

                for (int i = hexdigits - 1; i >= 0; i--) {
ffffffe000203710:	fdc42783          	lw	a5,-36(s0)
ffffffe000203714:	fff7879b          	addiw	a5,a5,-1
ffffffe000203718:	fcf42823          	sw	a5,-48(s0)
ffffffe00020371c:	03c0006f          	j	ffffffe000203758 <vprintfmt+0x540>
                    putch(buf[i]);
ffffffe000203720:	fd042783          	lw	a5,-48(s0)
ffffffe000203724:	ff078793          	addi	a5,a5,-16
ffffffe000203728:	008787b3          	add	a5,a5,s0
ffffffe00020372c:	f807c783          	lbu	a5,-128(a5)
ffffffe000203730:	0007871b          	sext.w	a4,a5
ffffffe000203734:	f5843783          	ld	a5,-168(s0)
ffffffe000203738:	00070513          	mv	a0,a4
ffffffe00020373c:	000780e7          	jalr	a5
                    ++written;
ffffffe000203740:	fec42783          	lw	a5,-20(s0)
ffffffe000203744:	0017879b          	addiw	a5,a5,1
ffffffe000203748:	fef42623          	sw	a5,-20(s0)
                for (int i = hexdigits - 1; i >= 0; i--) {
ffffffe00020374c:	fd042783          	lw	a5,-48(s0)
ffffffe000203750:	fff7879b          	addiw	a5,a5,-1
ffffffe000203754:	fcf42823          	sw	a5,-48(s0)
ffffffe000203758:	fd042783          	lw	a5,-48(s0)
ffffffe00020375c:	0007879b          	sext.w	a5,a5
ffffffe000203760:	fc07d0e3          	bgez	a5,ffffffe000203720 <vprintfmt+0x508>
                }

                flags.in_format = false;
ffffffe000203764:	f8040023          	sb	zero,-128(s0)
            } else if (*fmt == 'x' || *fmt == 'X' || *fmt == 'p') {
ffffffe000203768:	2700006f          	j	ffffffe0002039d8 <vprintfmt+0x7c0>
            } else if (*fmt == 'd' || *fmt == 'i' || *fmt == 'u') {
ffffffe00020376c:	f5043783          	ld	a5,-176(s0)
ffffffe000203770:	0007c783          	lbu	a5,0(a5)
ffffffe000203774:	00078713          	mv	a4,a5
ffffffe000203778:	06400793          	li	a5,100
ffffffe00020377c:	02f70663          	beq	a4,a5,ffffffe0002037a8 <vprintfmt+0x590>
ffffffe000203780:	f5043783          	ld	a5,-176(s0)
ffffffe000203784:	0007c783          	lbu	a5,0(a5)
ffffffe000203788:	00078713          	mv	a4,a5
ffffffe00020378c:	06900793          	li	a5,105
ffffffe000203790:	00f70c63          	beq	a4,a5,ffffffe0002037a8 <vprintfmt+0x590>
ffffffe000203794:	f5043783          	ld	a5,-176(s0)
ffffffe000203798:	0007c783          	lbu	a5,0(a5)
ffffffe00020379c:	00078713          	mv	a4,a5
ffffffe0002037a0:	07500793          	li	a5,117
ffffffe0002037a4:	08f71063          	bne	a4,a5,ffffffe000203824 <vprintfmt+0x60c>
                long num = flags.longflag ? va_arg(vl, long) : va_arg(vl, int);
ffffffe0002037a8:	f8144783          	lbu	a5,-127(s0)
ffffffe0002037ac:	00078c63          	beqz	a5,ffffffe0002037c4 <vprintfmt+0x5ac>
ffffffe0002037b0:	f4843783          	ld	a5,-184(s0)
ffffffe0002037b4:	00878713          	addi	a4,a5,8
ffffffe0002037b8:	f4e43423          	sd	a4,-184(s0)
ffffffe0002037bc:	0007b783          	ld	a5,0(a5)
ffffffe0002037c0:	0140006f          	j	ffffffe0002037d4 <vprintfmt+0x5bc>
ffffffe0002037c4:	f4843783          	ld	a5,-184(s0)
ffffffe0002037c8:	00878713          	addi	a4,a5,8
ffffffe0002037cc:	f4e43423          	sd	a4,-184(s0)
ffffffe0002037d0:	0007a783          	lw	a5,0(a5)
ffffffe0002037d4:	faf43423          	sd	a5,-88(s0)

                written += print_dec_int(putch, num, *fmt != 'u', &flags);
ffffffe0002037d8:	fa843583          	ld	a1,-88(s0)
ffffffe0002037dc:	f5043783          	ld	a5,-176(s0)
ffffffe0002037e0:	0007c783          	lbu	a5,0(a5)
ffffffe0002037e4:	0007871b          	sext.w	a4,a5
ffffffe0002037e8:	07500793          	li	a5,117
ffffffe0002037ec:	40f707b3          	sub	a5,a4,a5
ffffffe0002037f0:	00f037b3          	snez	a5,a5
ffffffe0002037f4:	0ff7f793          	zext.b	a5,a5
ffffffe0002037f8:	f8040713          	addi	a4,s0,-128
ffffffe0002037fc:	00070693          	mv	a3,a4
ffffffe000203800:	00078613          	mv	a2,a5
ffffffe000203804:	f5843503          	ld	a0,-168(s0)
ffffffe000203808:	f08ff0ef          	jal	ffffffe000202f10 <print_dec_int>
ffffffe00020380c:	00050793          	mv	a5,a0
ffffffe000203810:	fec42703          	lw	a4,-20(s0)
ffffffe000203814:	00f707bb          	addw	a5,a4,a5
ffffffe000203818:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe00020381c:	f8040023          	sb	zero,-128(s0)
            } else if (*fmt == 'd' || *fmt == 'i' || *fmt == 'u') {
ffffffe000203820:	1b80006f          	j	ffffffe0002039d8 <vprintfmt+0x7c0>
            } else if (*fmt == 'n') {
ffffffe000203824:	f5043783          	ld	a5,-176(s0)
ffffffe000203828:	0007c783          	lbu	a5,0(a5)
ffffffe00020382c:	00078713          	mv	a4,a5
ffffffe000203830:	06e00793          	li	a5,110
ffffffe000203834:	04f71c63          	bne	a4,a5,ffffffe00020388c <vprintfmt+0x674>
                if (flags.longflag) {
ffffffe000203838:	f8144783          	lbu	a5,-127(s0)
ffffffe00020383c:	02078463          	beqz	a5,ffffffe000203864 <vprintfmt+0x64c>
                    long *n = va_arg(vl, long *);
ffffffe000203840:	f4843783          	ld	a5,-184(s0)
ffffffe000203844:	00878713          	addi	a4,a5,8
ffffffe000203848:	f4e43423          	sd	a4,-184(s0)
ffffffe00020384c:	0007b783          	ld	a5,0(a5)
ffffffe000203850:	faf43823          	sd	a5,-80(s0)
                    *n = written;
ffffffe000203854:	fec42703          	lw	a4,-20(s0)
ffffffe000203858:	fb043783          	ld	a5,-80(s0)
ffffffe00020385c:	00e7b023          	sd	a4,0(a5)
ffffffe000203860:	0240006f          	j	ffffffe000203884 <vprintfmt+0x66c>
                } else {
                    int *n = va_arg(vl, int *);
ffffffe000203864:	f4843783          	ld	a5,-184(s0)
ffffffe000203868:	00878713          	addi	a4,a5,8
ffffffe00020386c:	f4e43423          	sd	a4,-184(s0)
ffffffe000203870:	0007b783          	ld	a5,0(a5)
ffffffe000203874:	faf43c23          	sd	a5,-72(s0)
                    *n = written;
ffffffe000203878:	fb843783          	ld	a5,-72(s0)
ffffffe00020387c:	fec42703          	lw	a4,-20(s0)
ffffffe000203880:	00e7a023          	sw	a4,0(a5)
                }
                flags.in_format = false;
ffffffe000203884:	f8040023          	sb	zero,-128(s0)
ffffffe000203888:	1500006f          	j	ffffffe0002039d8 <vprintfmt+0x7c0>
            } else if (*fmt == 's') {
ffffffe00020388c:	f5043783          	ld	a5,-176(s0)
ffffffe000203890:	0007c783          	lbu	a5,0(a5)
ffffffe000203894:	00078713          	mv	a4,a5
ffffffe000203898:	07300793          	li	a5,115
ffffffe00020389c:	02f71e63          	bne	a4,a5,ffffffe0002038d8 <vprintfmt+0x6c0>
                const char *s = va_arg(vl, const char *);
ffffffe0002038a0:	f4843783          	ld	a5,-184(s0)
ffffffe0002038a4:	00878713          	addi	a4,a5,8
ffffffe0002038a8:	f4e43423          	sd	a4,-184(s0)
ffffffe0002038ac:	0007b783          	ld	a5,0(a5)
ffffffe0002038b0:	fcf43023          	sd	a5,-64(s0)
                written += puts_wo_nl(putch, s);
ffffffe0002038b4:	fc043583          	ld	a1,-64(s0)
ffffffe0002038b8:	f5843503          	ld	a0,-168(s0)
ffffffe0002038bc:	dccff0ef          	jal	ffffffe000202e88 <puts_wo_nl>
ffffffe0002038c0:	00050793          	mv	a5,a0
ffffffe0002038c4:	fec42703          	lw	a4,-20(s0)
ffffffe0002038c8:	00f707bb          	addw	a5,a4,a5
ffffffe0002038cc:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe0002038d0:	f8040023          	sb	zero,-128(s0)
ffffffe0002038d4:	1040006f          	j	ffffffe0002039d8 <vprintfmt+0x7c0>
            } else if (*fmt == 'c') {
ffffffe0002038d8:	f5043783          	ld	a5,-176(s0)
ffffffe0002038dc:	0007c783          	lbu	a5,0(a5)
ffffffe0002038e0:	00078713          	mv	a4,a5
ffffffe0002038e4:	06300793          	li	a5,99
ffffffe0002038e8:	02f71e63          	bne	a4,a5,ffffffe000203924 <vprintfmt+0x70c>
                int ch = va_arg(vl, int);
ffffffe0002038ec:	f4843783          	ld	a5,-184(s0)
ffffffe0002038f0:	00878713          	addi	a4,a5,8
ffffffe0002038f4:	f4e43423          	sd	a4,-184(s0)
ffffffe0002038f8:	0007a783          	lw	a5,0(a5)
ffffffe0002038fc:	fcf42623          	sw	a5,-52(s0)
                putch(ch);
ffffffe000203900:	fcc42703          	lw	a4,-52(s0)
ffffffe000203904:	f5843783          	ld	a5,-168(s0)
ffffffe000203908:	00070513          	mv	a0,a4
ffffffe00020390c:	000780e7          	jalr	a5
                ++written;
ffffffe000203910:	fec42783          	lw	a5,-20(s0)
ffffffe000203914:	0017879b          	addiw	a5,a5,1
ffffffe000203918:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe00020391c:	f8040023          	sb	zero,-128(s0)
ffffffe000203920:	0b80006f          	j	ffffffe0002039d8 <vprintfmt+0x7c0>
            } else if (*fmt == '%') {
ffffffe000203924:	f5043783          	ld	a5,-176(s0)
ffffffe000203928:	0007c783          	lbu	a5,0(a5)
ffffffe00020392c:	00078713          	mv	a4,a5
ffffffe000203930:	02500793          	li	a5,37
ffffffe000203934:	02f71263          	bne	a4,a5,ffffffe000203958 <vprintfmt+0x740>
                putch('%');
ffffffe000203938:	f5843783          	ld	a5,-168(s0)
ffffffe00020393c:	02500513          	li	a0,37
ffffffe000203940:	000780e7          	jalr	a5
                ++written;
ffffffe000203944:	fec42783          	lw	a5,-20(s0)
ffffffe000203948:	0017879b          	addiw	a5,a5,1
ffffffe00020394c:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000203950:	f8040023          	sb	zero,-128(s0)
ffffffe000203954:	0840006f          	j	ffffffe0002039d8 <vprintfmt+0x7c0>
            } else {
                putch(*fmt);
ffffffe000203958:	f5043783          	ld	a5,-176(s0)
ffffffe00020395c:	0007c783          	lbu	a5,0(a5)
ffffffe000203960:	0007871b          	sext.w	a4,a5
ffffffe000203964:	f5843783          	ld	a5,-168(s0)
ffffffe000203968:	00070513          	mv	a0,a4
ffffffe00020396c:	000780e7          	jalr	a5
                ++written;
ffffffe000203970:	fec42783          	lw	a5,-20(s0)
ffffffe000203974:	0017879b          	addiw	a5,a5,1
ffffffe000203978:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe00020397c:	f8040023          	sb	zero,-128(s0)
ffffffe000203980:	0580006f          	j	ffffffe0002039d8 <vprintfmt+0x7c0>
            }
        } else if (*fmt == '%') {
ffffffe000203984:	f5043783          	ld	a5,-176(s0)
ffffffe000203988:	0007c783          	lbu	a5,0(a5)
ffffffe00020398c:	00078713          	mv	a4,a5
ffffffe000203990:	02500793          	li	a5,37
ffffffe000203994:	02f71063          	bne	a4,a5,ffffffe0002039b4 <vprintfmt+0x79c>
            flags = (struct fmt_flags) {.in_format = true, .prec = -1};
ffffffe000203998:	f8043023          	sd	zero,-128(s0)
ffffffe00020399c:	f8043423          	sd	zero,-120(s0)
ffffffe0002039a0:	00100793          	li	a5,1
ffffffe0002039a4:	f8f40023          	sb	a5,-128(s0)
ffffffe0002039a8:	fff00793          	li	a5,-1
ffffffe0002039ac:	f8f42623          	sw	a5,-116(s0)
ffffffe0002039b0:	0280006f          	j	ffffffe0002039d8 <vprintfmt+0x7c0>
        } else {
            putch(*fmt);
ffffffe0002039b4:	f5043783          	ld	a5,-176(s0)
ffffffe0002039b8:	0007c783          	lbu	a5,0(a5)
ffffffe0002039bc:	0007871b          	sext.w	a4,a5
ffffffe0002039c0:	f5843783          	ld	a5,-168(s0)
ffffffe0002039c4:	00070513          	mv	a0,a4
ffffffe0002039c8:	000780e7          	jalr	a5
            ++written;
ffffffe0002039cc:	fec42783          	lw	a5,-20(s0)
ffffffe0002039d0:	0017879b          	addiw	a5,a5,1
ffffffe0002039d4:	fef42623          	sw	a5,-20(s0)
    for (; *fmt; fmt++) {
ffffffe0002039d8:	f5043783          	ld	a5,-176(s0)
ffffffe0002039dc:	00178793          	addi	a5,a5,1
ffffffe0002039e0:	f4f43823          	sd	a5,-176(s0)
ffffffe0002039e4:	f5043783          	ld	a5,-176(s0)
ffffffe0002039e8:	0007c783          	lbu	a5,0(a5)
ffffffe0002039ec:	84079ce3          	bnez	a5,ffffffe000203244 <vprintfmt+0x2c>
        }
    }

    return written;
ffffffe0002039f0:	fec42783          	lw	a5,-20(s0)
}
ffffffe0002039f4:	00078513          	mv	a0,a5
ffffffe0002039f8:	0b813083          	ld	ra,184(sp)
ffffffe0002039fc:	0b013403          	ld	s0,176(sp)
ffffffe000203a00:	0c010113          	addi	sp,sp,192
ffffffe000203a04:	00008067          	ret

ffffffe000203a08 <printk>:

int printk(const char* s, ...) {
ffffffe000203a08:	f9010113          	addi	sp,sp,-112
ffffffe000203a0c:	02113423          	sd	ra,40(sp)
ffffffe000203a10:	02813023          	sd	s0,32(sp)
ffffffe000203a14:	03010413          	addi	s0,sp,48
ffffffe000203a18:	fca43c23          	sd	a0,-40(s0)
ffffffe000203a1c:	00b43423          	sd	a1,8(s0)
ffffffe000203a20:	00c43823          	sd	a2,16(s0)
ffffffe000203a24:	00d43c23          	sd	a3,24(s0)
ffffffe000203a28:	02e43023          	sd	a4,32(s0)
ffffffe000203a2c:	02f43423          	sd	a5,40(s0)
ffffffe000203a30:	03043823          	sd	a6,48(s0)
ffffffe000203a34:	03143c23          	sd	a7,56(s0)
    int res = 0;
ffffffe000203a38:	fe042623          	sw	zero,-20(s0)
    va_list vl;
    va_start(vl, s);
ffffffe000203a3c:	04040793          	addi	a5,s0,64
ffffffe000203a40:	fcf43823          	sd	a5,-48(s0)
ffffffe000203a44:	fd043783          	ld	a5,-48(s0)
ffffffe000203a48:	fc878793          	addi	a5,a5,-56
ffffffe000203a4c:	fef43023          	sd	a5,-32(s0)
    res = vprintfmt(putc, s, vl);
ffffffe000203a50:	fe043783          	ld	a5,-32(s0)
ffffffe000203a54:	00078613          	mv	a2,a5
ffffffe000203a58:	fd843583          	ld	a1,-40(s0)
ffffffe000203a5c:	fffff517          	auipc	a0,0xfffff
ffffffe000203a60:	11850513          	addi	a0,a0,280 # ffffffe000202b74 <putc>
ffffffe000203a64:	fb4ff0ef          	jal	ffffffe000203218 <vprintfmt>
ffffffe000203a68:	00050793          	mv	a5,a0
ffffffe000203a6c:	fef42623          	sw	a5,-20(s0)
    va_end(vl);
    return res;
ffffffe000203a70:	fec42783          	lw	a5,-20(s0)
}
ffffffe000203a74:	00078513          	mv	a0,a5
ffffffe000203a78:	02813083          	ld	ra,40(sp)
ffffffe000203a7c:	02013403          	ld	s0,32(sp)
ffffffe000203a80:	07010113          	addi	sp,sp,112
ffffffe000203a84:	00008067          	ret

ffffffe000203a88 <srand>:
#include "stdint.h"
#include "stdlib.h"

static uint64_t seed;

void srand(unsigned s) {
ffffffe000203a88:	fe010113          	addi	sp,sp,-32
ffffffe000203a8c:	00813c23          	sd	s0,24(sp)
ffffffe000203a90:	02010413          	addi	s0,sp,32
ffffffe000203a94:	00050793          	mv	a5,a0
ffffffe000203a98:	fef42623          	sw	a5,-20(s0)
    seed = s - 1;
ffffffe000203a9c:	fec42783          	lw	a5,-20(s0)
ffffffe000203aa0:	fff7879b          	addiw	a5,a5,-1
ffffffe000203aa4:	0007879b          	sext.w	a5,a5
ffffffe000203aa8:	02079713          	slli	a4,a5,0x20
ffffffe000203aac:	02075713          	srli	a4,a4,0x20
ffffffe000203ab0:	00009797          	auipc	a5,0x9
ffffffe000203ab4:	57078793          	addi	a5,a5,1392 # ffffffe00020d020 <seed>
ffffffe000203ab8:	00e7b023          	sd	a4,0(a5)
}
ffffffe000203abc:	00000013          	nop
ffffffe000203ac0:	01813403          	ld	s0,24(sp)
ffffffe000203ac4:	02010113          	addi	sp,sp,32
ffffffe000203ac8:	00008067          	ret

ffffffe000203acc <rand>:

int rand(void) {
ffffffe000203acc:	ff010113          	addi	sp,sp,-16
ffffffe000203ad0:	00813423          	sd	s0,8(sp)
ffffffe000203ad4:	01010413          	addi	s0,sp,16
    seed = 6364136223846793005ULL * seed + 1;
ffffffe000203ad8:	00009797          	auipc	a5,0x9
ffffffe000203adc:	54878793          	addi	a5,a5,1352 # ffffffe00020d020 <seed>
ffffffe000203ae0:	0007b703          	ld	a4,0(a5)
ffffffe000203ae4:	00003797          	auipc	a5,0x3
ffffffe000203ae8:	a3c78793          	addi	a5,a5,-1476 # ffffffe000206520 <lowerxdigits.0+0x18>
ffffffe000203aec:	0007b783          	ld	a5,0(a5)
ffffffe000203af0:	02f707b3          	mul	a5,a4,a5
ffffffe000203af4:	00178713          	addi	a4,a5,1
ffffffe000203af8:	00009797          	auipc	a5,0x9
ffffffe000203afc:	52878793          	addi	a5,a5,1320 # ffffffe00020d020 <seed>
ffffffe000203b00:	00e7b023          	sd	a4,0(a5)
    return seed >> 33;
ffffffe000203b04:	00009797          	auipc	a5,0x9
ffffffe000203b08:	51c78793          	addi	a5,a5,1308 # ffffffe00020d020 <seed>
ffffffe000203b0c:	0007b783          	ld	a5,0(a5)
ffffffe000203b10:	0217d793          	srli	a5,a5,0x21
ffffffe000203b14:	0007879b          	sext.w	a5,a5
}
ffffffe000203b18:	00078513          	mv	a0,a5
ffffffe000203b1c:	00813403          	ld	s0,8(sp)
ffffffe000203b20:	01010113          	addi	sp,sp,16
ffffffe000203b24:	00008067          	ret

ffffffe000203b28 <memset>:
#include "string.h"
#include "stdint.h"

void *memset(void *dest, int c, uint64_t n) {
ffffffe000203b28:	fc010113          	addi	sp,sp,-64
ffffffe000203b2c:	02813c23          	sd	s0,56(sp)
ffffffe000203b30:	04010413          	addi	s0,sp,64
ffffffe000203b34:	fca43c23          	sd	a0,-40(s0)
ffffffe000203b38:	00058793          	mv	a5,a1
ffffffe000203b3c:	fcc43423          	sd	a2,-56(s0)
ffffffe000203b40:	fcf42a23          	sw	a5,-44(s0)
    char *s = (char *)dest;
ffffffe000203b44:	fd843783          	ld	a5,-40(s0)
ffffffe000203b48:	fef43023          	sd	a5,-32(s0)
    for (uint64_t i = 0; i < n; ++i) {
ffffffe000203b4c:	fe043423          	sd	zero,-24(s0)
ffffffe000203b50:	0280006f          	j	ffffffe000203b78 <memset+0x50>
        s[i] = c;
ffffffe000203b54:	fe043703          	ld	a4,-32(s0)
ffffffe000203b58:	fe843783          	ld	a5,-24(s0)
ffffffe000203b5c:	00f707b3          	add	a5,a4,a5
ffffffe000203b60:	fd442703          	lw	a4,-44(s0)
ffffffe000203b64:	0ff77713          	zext.b	a4,a4
ffffffe000203b68:	00e78023          	sb	a4,0(a5)
    for (uint64_t i = 0; i < n; ++i) {
ffffffe000203b6c:	fe843783          	ld	a5,-24(s0)
ffffffe000203b70:	00178793          	addi	a5,a5,1
ffffffe000203b74:	fef43423          	sd	a5,-24(s0)
ffffffe000203b78:	fe843703          	ld	a4,-24(s0)
ffffffe000203b7c:	fc843783          	ld	a5,-56(s0)
ffffffe000203b80:	fcf76ae3          	bltu	a4,a5,ffffffe000203b54 <memset+0x2c>
    }
    return dest;
ffffffe000203b84:	fd843783          	ld	a5,-40(s0)
}
ffffffe000203b88:	00078513          	mv	a0,a5
ffffffe000203b8c:	03813403          	ld	s0,56(sp)
ffffffe000203b90:	04010113          	addi	sp,sp,64
ffffffe000203b94:	00008067          	ret

ffffffe000203b98 <memcpy>:

void *memcpy(void *dst, const void *src, uint64_t n)
{
ffffffe000203b98:	fb010113          	addi	sp,sp,-80
ffffffe000203b9c:	04813423          	sd	s0,72(sp)
ffffffe000203ba0:	05010413          	addi	s0,sp,80
ffffffe000203ba4:	fca43423          	sd	a0,-56(s0)
ffffffe000203ba8:	fcb43023          	sd	a1,-64(s0)
ffffffe000203bac:	fac43c23          	sd	a2,-72(s0)
    unsigned char *d = dst;
ffffffe000203bb0:	fc843783          	ld	a5,-56(s0)
ffffffe000203bb4:	fef43023          	sd	a5,-32(s0)
    const unsigned char *s = src;
ffffffe000203bb8:	fc043783          	ld	a5,-64(s0)
ffffffe000203bbc:	fcf43c23          	sd	a5,-40(s0)

    for (uint64_t i = 0; i < n; i++) {
ffffffe000203bc0:	fe043423          	sd	zero,-24(s0)
ffffffe000203bc4:	0300006f          	j	ffffffe000203bf4 <memcpy+0x5c>
        d[i] = s[i];
ffffffe000203bc8:	fd843703          	ld	a4,-40(s0)
ffffffe000203bcc:	fe843783          	ld	a5,-24(s0)
ffffffe000203bd0:	00f70733          	add	a4,a4,a5
ffffffe000203bd4:	fe043683          	ld	a3,-32(s0)
ffffffe000203bd8:	fe843783          	ld	a5,-24(s0)
ffffffe000203bdc:	00f687b3          	add	a5,a3,a5
ffffffe000203be0:	00074703          	lbu	a4,0(a4)
ffffffe000203be4:	00e78023          	sb	a4,0(a5)
    for (uint64_t i = 0; i < n; i++) {
ffffffe000203be8:	fe843783          	ld	a5,-24(s0)
ffffffe000203bec:	00178793          	addi	a5,a5,1
ffffffe000203bf0:	fef43423          	sd	a5,-24(s0)
ffffffe000203bf4:	fe843703          	ld	a4,-24(s0)
ffffffe000203bf8:	fb843783          	ld	a5,-72(s0)
ffffffe000203bfc:	fcf766e3          	bltu	a4,a5,ffffffe000203bc8 <memcpy+0x30>
    }

    return dst;
ffffffe000203c00:	fc843783          	ld	a5,-56(s0)
}
ffffffe000203c04:	00078513          	mv	a0,a5
ffffffe000203c08:	04813403          	ld	s0,72(sp)
ffffffe000203c0c:	05010113          	addi	sp,sp,80
ffffffe000203c10:	00008067          	ret

ffffffe000203c14 <memcmp>:

int memcmp(const void *a, const void *b, uint64_t n)
{
ffffffe000203c14:	fb010113          	addi	sp,sp,-80
ffffffe000203c18:	04813423          	sd	s0,72(sp)
ffffffe000203c1c:	05010413          	addi	s0,sp,80
ffffffe000203c20:	fca43423          	sd	a0,-56(s0)
ffffffe000203c24:	fcb43023          	sd	a1,-64(s0)
ffffffe000203c28:	fac43c23          	sd	a2,-72(s0)
    const unsigned char *x = a;
ffffffe000203c2c:	fc843783          	ld	a5,-56(s0)
ffffffe000203c30:	fef43023          	sd	a5,-32(s0)
    const unsigned char *y = b;
ffffffe000203c34:	fc043783          	ld	a5,-64(s0)
ffffffe000203c38:	fcf43c23          	sd	a5,-40(s0)

    for (uint64_t i = 0; i < n; i++) {
ffffffe000203c3c:	fe043423          	sd	zero,-24(s0)
ffffffe000203c40:	06c0006f          	j	ffffffe000203cac <memcmp+0x98>
        if (x[i] != y[i])
ffffffe000203c44:	fe043703          	ld	a4,-32(s0)
ffffffe000203c48:	fe843783          	ld	a5,-24(s0)
ffffffe000203c4c:	00f707b3          	add	a5,a4,a5
ffffffe000203c50:	0007c683          	lbu	a3,0(a5)
ffffffe000203c54:	fd843703          	ld	a4,-40(s0)
ffffffe000203c58:	fe843783          	ld	a5,-24(s0)
ffffffe000203c5c:	00f707b3          	add	a5,a4,a5
ffffffe000203c60:	0007c783          	lbu	a5,0(a5)
ffffffe000203c64:	00068713          	mv	a4,a3
ffffffe000203c68:	02f70c63          	beq	a4,a5,ffffffe000203ca0 <memcmp+0x8c>
            return (int)x[i] - (int)y[i];
ffffffe000203c6c:	fe043703          	ld	a4,-32(s0)
ffffffe000203c70:	fe843783          	ld	a5,-24(s0)
ffffffe000203c74:	00f707b3          	add	a5,a4,a5
ffffffe000203c78:	0007c783          	lbu	a5,0(a5)
ffffffe000203c7c:	0007871b          	sext.w	a4,a5
ffffffe000203c80:	fd843683          	ld	a3,-40(s0)
ffffffe000203c84:	fe843783          	ld	a5,-24(s0)
ffffffe000203c88:	00f687b3          	add	a5,a3,a5
ffffffe000203c8c:	0007c783          	lbu	a5,0(a5)
ffffffe000203c90:	0007879b          	sext.w	a5,a5
ffffffe000203c94:	40f707bb          	subw	a5,a4,a5
ffffffe000203c98:	0007879b          	sext.w	a5,a5
ffffffe000203c9c:	0200006f          	j	ffffffe000203cbc <memcmp+0xa8>
    for (uint64_t i = 0; i < n; i++) {
ffffffe000203ca0:	fe843783          	ld	a5,-24(s0)
ffffffe000203ca4:	00178793          	addi	a5,a5,1
ffffffe000203ca8:	fef43423          	sd	a5,-24(s0)
ffffffe000203cac:	fe843703          	ld	a4,-24(s0)
ffffffe000203cb0:	fb843783          	ld	a5,-72(s0)
ffffffe000203cb4:	f8f768e3          	bltu	a4,a5,ffffffe000203c44 <memcmp+0x30>
    }
    return 0;
ffffffe000203cb8:	00000793          	li	a5,0
}
ffffffe000203cbc:	00078513          	mv	a0,a5
ffffffe000203cc0:	04813403          	ld	s0,72(sp)
ffffffe000203cc4:	05010113          	addi	sp,sp,80
ffffffe000203cc8:	00008067          	ret

ffffffe000203ccc <strlen>:

uint64_t strlen(const char *s)
{
ffffffe000203ccc:	fd010113          	addi	sp,sp,-48
ffffffe000203cd0:	02813423          	sd	s0,40(sp)
ffffffe000203cd4:	03010413          	addi	s0,sp,48
ffffffe000203cd8:	fca43c23          	sd	a0,-40(s0)
    uint64_t n = 0;
ffffffe000203cdc:	fe043423          	sd	zero,-24(s0)
    while (s[n] != '\0')
ffffffe000203ce0:	0100006f          	j	ffffffe000203cf0 <strlen+0x24>
        n++;
ffffffe000203ce4:	fe843783          	ld	a5,-24(s0)
ffffffe000203ce8:	00178793          	addi	a5,a5,1
ffffffe000203cec:	fef43423          	sd	a5,-24(s0)
    while (s[n] != '\0')
ffffffe000203cf0:	fd843703          	ld	a4,-40(s0)
ffffffe000203cf4:	fe843783          	ld	a5,-24(s0)
ffffffe000203cf8:	00f707b3          	add	a5,a4,a5
ffffffe000203cfc:	0007c783          	lbu	a5,0(a5)
ffffffe000203d00:	fe0792e3          	bnez	a5,ffffffe000203ce4 <strlen+0x18>
    return n;
ffffffe000203d04:	fe843783          	ld	a5,-24(s0)
}
ffffffe000203d08:	00078513          	mv	a0,a5
ffffffe000203d0c:	02813403          	ld	s0,40(sp)
ffffffe000203d10:	03010113          	addi	sp,sp,48
ffffffe000203d14:	00008067          	ret

ffffffe000203d18 <cluster_to_sector>:
struct fat32_volume fat32_volume;

uint8_t fat32_buf[VIRTIO_BLK_SECTOR_SIZE];
uint8_t fat32_table_buf[VIRTIO_BLK_SECTOR_SIZE];

uint64_t cluster_to_sector(uint64_t cluster) {
ffffffe000203d18:	fe010113          	addi	sp,sp,-32
ffffffe000203d1c:	00813c23          	sd	s0,24(sp)
ffffffe000203d20:	02010413          	addi	s0,sp,32
ffffffe000203d24:	fea43423          	sd	a0,-24(s0)
    return (cluster - 2) * fat32_volume.sec_per_cluster + fat32_volume.first_data_sec;
ffffffe000203d28:	fe843783          	ld	a5,-24(s0)
ffffffe000203d2c:	ffe78713          	addi	a4,a5,-2
ffffffe000203d30:	0000c797          	auipc	a5,0xc
ffffffe000203d34:	4d078793          	addi	a5,a5,1232 # ffffffe000210200 <fat32_volume>
ffffffe000203d38:	0107b783          	ld	a5,16(a5)
ffffffe000203d3c:	02f70733          	mul	a4,a4,a5
ffffffe000203d40:	0000c797          	auipc	a5,0xc
ffffffe000203d44:	4c078793          	addi	a5,a5,1216 # ffffffe000210200 <fat32_volume>
ffffffe000203d48:	0007b783          	ld	a5,0(a5)
ffffffe000203d4c:	00f707b3          	add	a5,a4,a5
}
ffffffe000203d50:	00078513          	mv	a0,a5
ffffffe000203d54:	01813403          	ld	s0,24(sp)
ffffffe000203d58:	02010113          	addi	sp,sp,32
ffffffe000203d5c:	00008067          	ret

ffffffe000203d60 <next_cluster>:

uint32_t next_cluster(uint64_t cluster) {
ffffffe000203d60:	fc010113          	addi	sp,sp,-64
ffffffe000203d64:	02113c23          	sd	ra,56(sp)
ffffffe000203d68:	02813823          	sd	s0,48(sp)
ffffffe000203d6c:	04010413          	addi	s0,sp,64
ffffffe000203d70:	fca43423          	sd	a0,-56(s0)
    uint64_t fat_offset = cluster * 4;
ffffffe000203d74:	fc843783          	ld	a5,-56(s0)
ffffffe000203d78:	00279793          	slli	a5,a5,0x2
ffffffe000203d7c:	fef43423          	sd	a5,-24(s0)
    uint64_t fat_sector = fat32_volume.first_fat_sec + fat_offset / VIRTIO_BLK_SECTOR_SIZE;
ffffffe000203d80:	0000c797          	auipc	a5,0xc
ffffffe000203d84:	48078793          	addi	a5,a5,1152 # ffffffe000210200 <fat32_volume>
ffffffe000203d88:	0087b703          	ld	a4,8(a5)
ffffffe000203d8c:	fe843783          	ld	a5,-24(s0)
ffffffe000203d90:	0097d793          	srli	a5,a5,0x9
ffffffe000203d94:	00f707b3          	add	a5,a4,a5
ffffffe000203d98:	fef43023          	sd	a5,-32(s0)
    virtio_blk_read_sector(fat_sector, fat32_table_buf);
ffffffe000203d9c:	0000c597          	auipc	a1,0xc
ffffffe000203da0:	68458593          	addi	a1,a1,1668 # ffffffe000210420 <fat32_table_buf>
ffffffe000203da4:	fe043503          	ld	a0,-32(s0)
ffffffe000203da8:	280010ef          	jal	ffffffe000205028 <virtio_blk_read_sector>
    int index_in_sector = fat_offset % (VIRTIO_BLK_SECTOR_SIZE / sizeof(uint32_t));
ffffffe000203dac:	fe843783          	ld	a5,-24(s0)
ffffffe000203db0:	0007879b          	sext.w	a5,a5
ffffffe000203db4:	07f7f793          	andi	a5,a5,127
ffffffe000203db8:	fcf42e23          	sw	a5,-36(s0)
    return *(uint32_t*)(fat32_table_buf + index_in_sector);
ffffffe000203dbc:	fdc42703          	lw	a4,-36(s0)
ffffffe000203dc0:	0000c797          	auipc	a5,0xc
ffffffe000203dc4:	66078793          	addi	a5,a5,1632 # ffffffe000210420 <fat32_table_buf>
ffffffe000203dc8:	00f707b3          	add	a5,a4,a5
ffffffe000203dcc:	0007a783          	lw	a5,0(a5)
}
ffffffe000203dd0:	00078513          	mv	a0,a5
ffffffe000203dd4:	03813083          	ld	ra,56(sp)
ffffffe000203dd8:	03013403          	ld	s0,48(sp)
ffffffe000203ddc:	04010113          	addi	sp,sp,64
ffffffe000203de0:	00008067          	ret

ffffffe000203de4 <fat32_init>:

void fat32_init(uint64_t lba, uint64_t size) {
ffffffe000203de4:	fe010113          	addi	sp,sp,-32
ffffffe000203de8:	00113c23          	sd	ra,24(sp)
ffffffe000203dec:	00813823          	sd	s0,16(sp)
ffffffe000203df0:	02010413          	addi	s0,sp,32
ffffffe000203df4:	fea43423          	sd	a0,-24(s0)
ffffffe000203df8:	feb43023          	sd	a1,-32(s0)
    virtio_blk_read_sector(lba, (void*)&fat32_header);
ffffffe000203dfc:	0000c597          	auipc	a1,0xc
ffffffe000203e00:	20458593          	addi	a1,a1,516 # ffffffe000210000 <fat32_header>
ffffffe000203e04:	fe843503          	ld	a0,-24(s0)
ffffffe000203e08:	220010ef          	jal	ffffffe000205028 <virtio_blk_read_sector>
    fat32_volume.first_fat_sec = 0/* to calculate */;
ffffffe000203e0c:	0000c797          	auipc	a5,0xc
ffffffe000203e10:	3f478793          	addi	a5,a5,1012 # ffffffe000210200 <fat32_volume>
ffffffe000203e14:	0007b423          	sd	zero,8(a5)
    fat32_volume.sec_per_cluster = 0/* to calculate */;
ffffffe000203e18:	0000c797          	auipc	a5,0xc
ffffffe000203e1c:	3e878793          	addi	a5,a5,1000 # ffffffe000210200 <fat32_volume>
ffffffe000203e20:	0007b823          	sd	zero,16(a5)
    fat32_volume.first_data_sec = 0/* to calculate */;
ffffffe000203e24:	0000c797          	auipc	a5,0xc
ffffffe000203e28:	3dc78793          	addi	a5,a5,988 # ffffffe000210200 <fat32_volume>
ffffffe000203e2c:	0007b023          	sd	zero,0(a5)
    fat32_volume.fat_sz = 0/* to calculate */;
ffffffe000203e30:	0000c797          	auipc	a5,0xc
ffffffe000203e34:	3d078793          	addi	a5,a5,976 # ffffffe000210200 <fat32_volume>
ffffffe000203e38:	0007bc23          	sd	zero,24(a5)
}
ffffffe000203e3c:	00000013          	nop
ffffffe000203e40:	01813083          	ld	ra,24(sp)
ffffffe000203e44:	01013403          	ld	s0,16(sp)
ffffffe000203e48:	02010113          	addi	sp,sp,32
ffffffe000203e4c:	00008067          	ret

ffffffe000203e50 <is_fat32>:

int is_fat32(uint64_t lba) {
ffffffe000203e50:	fe010113          	addi	sp,sp,-32
ffffffe000203e54:	00113c23          	sd	ra,24(sp)
ffffffe000203e58:	00813823          	sd	s0,16(sp)
ffffffe000203e5c:	02010413          	addi	s0,sp,32
ffffffe000203e60:	fea43423          	sd	a0,-24(s0)
    virtio_blk_read_sector(lba, (void*)&fat32_header);
ffffffe000203e64:	0000c597          	auipc	a1,0xc
ffffffe000203e68:	19c58593          	addi	a1,a1,412 # ffffffe000210000 <fat32_header>
ffffffe000203e6c:	fe843503          	ld	a0,-24(s0)
ffffffe000203e70:	1b8010ef          	jal	ffffffe000205028 <virtio_blk_read_sector>
    if (fat32_header.boot_sector_signature != 0xaa55) {
ffffffe000203e74:	0000c797          	auipc	a5,0xc
ffffffe000203e78:	18c78793          	addi	a5,a5,396 # ffffffe000210000 <fat32_header>
ffffffe000203e7c:	1fe7d783          	lhu	a5,510(a5)
ffffffe000203e80:	0007871b          	sext.w	a4,a5
ffffffe000203e84:	0000b7b7          	lui	a5,0xb
ffffffe000203e88:	a5578793          	addi	a5,a5,-1451 # aa55 <PGSIZE+0x9a55>
ffffffe000203e8c:	00f70663          	beq	a4,a5,ffffffe000203e98 <is_fat32+0x48>
        return 0;
ffffffe000203e90:	00000793          	li	a5,0
ffffffe000203e94:	0080006f          	j	ffffffe000203e9c <is_fat32+0x4c>
    }
    return 1;
ffffffe000203e98:	00100793          	li	a5,1
}
ffffffe000203e9c:	00078513          	mv	a0,a5
ffffffe000203ea0:	01813083          	ld	ra,24(sp)
ffffffe000203ea4:	01013403          	ld	s0,16(sp)
ffffffe000203ea8:	02010113          	addi	sp,sp,32
ffffffe000203eac:	00008067          	ret

ffffffe000203eb0 <next_slash>:

int next_slash(const char* path) {  // util function to be used in fat32_open_file
ffffffe000203eb0:	fd010113          	addi	sp,sp,-48
ffffffe000203eb4:	02813423          	sd	s0,40(sp)
ffffffe000203eb8:	03010413          	addi	s0,sp,48
ffffffe000203ebc:	fca43c23          	sd	a0,-40(s0)
    int i = 0;
ffffffe000203ec0:	fe042623          	sw	zero,-20(s0)
    while (path[i] != '\0' && path[i] != '/') {
ffffffe000203ec4:	0100006f          	j	ffffffe000203ed4 <next_slash+0x24>
        i++;
ffffffe000203ec8:	fec42783          	lw	a5,-20(s0)
ffffffe000203ecc:	0017879b          	addiw	a5,a5,1
ffffffe000203ed0:	fef42623          	sw	a5,-20(s0)
    while (path[i] != '\0' && path[i] != '/') {
ffffffe000203ed4:	fec42783          	lw	a5,-20(s0)
ffffffe000203ed8:	fd843703          	ld	a4,-40(s0)
ffffffe000203edc:	00f707b3          	add	a5,a4,a5
ffffffe000203ee0:	0007c783          	lbu	a5,0(a5)
ffffffe000203ee4:	02078063          	beqz	a5,ffffffe000203f04 <next_slash+0x54>
ffffffe000203ee8:	fec42783          	lw	a5,-20(s0)
ffffffe000203eec:	fd843703          	ld	a4,-40(s0)
ffffffe000203ef0:	00f707b3          	add	a5,a4,a5
ffffffe000203ef4:	0007c783          	lbu	a5,0(a5)
ffffffe000203ef8:	00078713          	mv	a4,a5
ffffffe000203efc:	02f00793          	li	a5,47
ffffffe000203f00:	fcf714e3          	bne	a4,a5,ffffffe000203ec8 <next_slash+0x18>
    }
    if (path[i] == '\0') {
ffffffe000203f04:	fec42783          	lw	a5,-20(s0)
ffffffe000203f08:	fd843703          	ld	a4,-40(s0)
ffffffe000203f0c:	00f707b3          	add	a5,a4,a5
ffffffe000203f10:	0007c783          	lbu	a5,0(a5)
ffffffe000203f14:	00079663          	bnez	a5,ffffffe000203f20 <next_slash+0x70>
        return -1;
ffffffe000203f18:	fff00793          	li	a5,-1
ffffffe000203f1c:	0080006f          	j	ffffffe000203f24 <next_slash+0x74>
    }
    return i;
ffffffe000203f20:	fec42783          	lw	a5,-20(s0)
}
ffffffe000203f24:	00078513          	mv	a0,a5
ffffffe000203f28:	02813403          	ld	s0,40(sp)
ffffffe000203f2c:	03010113          	addi	sp,sp,48
ffffffe000203f30:	00008067          	ret

ffffffe000203f34 <to_upper_case>:

void to_upper_case(char *str) {     // util function to be used in fat32_open_file
ffffffe000203f34:	fd010113          	addi	sp,sp,-48
ffffffe000203f38:	02813423          	sd	s0,40(sp)
ffffffe000203f3c:	03010413          	addi	s0,sp,48
ffffffe000203f40:	fca43c23          	sd	a0,-40(s0)
    for (int i = 0; str[i] != '\0'; i++) {
ffffffe000203f44:	fe042623          	sw	zero,-20(s0)
ffffffe000203f48:	0700006f          	j	ffffffe000203fb8 <to_upper_case+0x84>
        if (str[i] >= 'a' && str[i] <= 'z') {
ffffffe000203f4c:	fec42783          	lw	a5,-20(s0)
ffffffe000203f50:	fd843703          	ld	a4,-40(s0)
ffffffe000203f54:	00f707b3          	add	a5,a4,a5
ffffffe000203f58:	0007c783          	lbu	a5,0(a5)
ffffffe000203f5c:	00078713          	mv	a4,a5
ffffffe000203f60:	06000793          	li	a5,96
ffffffe000203f64:	04e7f463          	bgeu	a5,a4,ffffffe000203fac <to_upper_case+0x78>
ffffffe000203f68:	fec42783          	lw	a5,-20(s0)
ffffffe000203f6c:	fd843703          	ld	a4,-40(s0)
ffffffe000203f70:	00f707b3          	add	a5,a4,a5
ffffffe000203f74:	0007c783          	lbu	a5,0(a5)
ffffffe000203f78:	00078713          	mv	a4,a5
ffffffe000203f7c:	07a00793          	li	a5,122
ffffffe000203f80:	02e7e663          	bltu	a5,a4,ffffffe000203fac <to_upper_case+0x78>
            str[i] -= 32;
ffffffe000203f84:	fec42783          	lw	a5,-20(s0)
ffffffe000203f88:	fd843703          	ld	a4,-40(s0)
ffffffe000203f8c:	00f707b3          	add	a5,a4,a5
ffffffe000203f90:	0007c703          	lbu	a4,0(a5)
ffffffe000203f94:	fec42783          	lw	a5,-20(s0)
ffffffe000203f98:	fd843683          	ld	a3,-40(s0)
ffffffe000203f9c:	00f687b3          	add	a5,a3,a5
ffffffe000203fa0:	fe07071b          	addiw	a4,a4,-32
ffffffe000203fa4:	0ff77713          	zext.b	a4,a4
ffffffe000203fa8:	00e78023          	sb	a4,0(a5)
    for (int i = 0; str[i] != '\0'; i++) {
ffffffe000203fac:	fec42783          	lw	a5,-20(s0)
ffffffe000203fb0:	0017879b          	addiw	a5,a5,1
ffffffe000203fb4:	fef42623          	sw	a5,-20(s0)
ffffffe000203fb8:	fec42783          	lw	a5,-20(s0)
ffffffe000203fbc:	fd843703          	ld	a4,-40(s0)
ffffffe000203fc0:	00f707b3          	add	a5,a4,a5
ffffffe000203fc4:	0007c783          	lbu	a5,0(a5)
ffffffe000203fc8:	f80792e3          	bnez	a5,ffffffe000203f4c <to_upper_case+0x18>
        }
    }
}
ffffffe000203fcc:	00000013          	nop
ffffffe000203fd0:	00000013          	nop
ffffffe000203fd4:	02813403          	ld	s0,40(sp)
ffffffe000203fd8:	03010113          	addi	sp,sp,48
ffffffe000203fdc:	00008067          	ret

ffffffe000203fe0 <fat32_open_file>:

struct fat32_file fat32_open_file(const char *path) {
ffffffe000203fe0:	fc010113          	addi	sp,sp,-64
ffffffe000203fe4:	02813c23          	sd	s0,56(sp)
ffffffe000203fe8:	04010413          	addi	s0,sp,64
ffffffe000203fec:	fca43423          	sd	a0,-56(s0)
    struct fat32_file file;
    /* todo: open the file according to path */
    return file;
ffffffe000203ff0:	fd043783          	ld	a5,-48(s0)
ffffffe000203ff4:	fef43023          	sd	a5,-32(s0)
ffffffe000203ff8:	fd842783          	lw	a5,-40(s0)
ffffffe000203ffc:	fef42423          	sw	a5,-24(s0)
ffffffe000204000:	00000793          	li	a5,0
ffffffe000204004:	fe046583          	lwu	a1,-32(s0)
ffffffe000204008:	fff00713          	li	a4,-1
ffffffe00020400c:	02075713          	srli	a4,a4,0x20
ffffffe000204010:	00e5f733          	and	a4,a1,a4
ffffffe000204014:	fff00593          	li	a1,-1
ffffffe000204018:	02059593          	slli	a1,a1,0x20
ffffffe00020401c:	00b7f7b3          	and	a5,a5,a1
ffffffe000204020:	00e7e7b3          	or	a5,a5,a4
ffffffe000204024:	fe446703          	lwu	a4,-28(s0)
ffffffe000204028:	02071713          	slli	a4,a4,0x20
ffffffe00020402c:	fff00593          	li	a1,-1
ffffffe000204030:	0205d593          	srli	a1,a1,0x20
ffffffe000204034:	00b7f7b3          	and	a5,a5,a1
ffffffe000204038:	00e7e7b3          	or	a5,a5,a4
ffffffe00020403c:	00000713          	li	a4,0
ffffffe000204040:	fe846503          	lwu	a0,-24(s0)
ffffffe000204044:	fff00593          	li	a1,-1
ffffffe000204048:	0205d593          	srli	a1,a1,0x20
ffffffe00020404c:	00b575b3          	and	a1,a0,a1
ffffffe000204050:	fff00513          	li	a0,-1
ffffffe000204054:	02051513          	slli	a0,a0,0x20
ffffffe000204058:	00a77733          	and	a4,a4,a0
ffffffe00020405c:	00b76733          	or	a4,a4,a1
ffffffe000204060:	00078613          	mv	a2,a5
ffffffe000204064:	00070693          	mv	a3,a4
ffffffe000204068:	00060713          	mv	a4,a2
ffffffe00020406c:	00068793          	mv	a5,a3
}
ffffffe000204070:	00070513          	mv	a0,a4
ffffffe000204074:	00078593          	mv	a1,a5
ffffffe000204078:	03813403          	ld	s0,56(sp)
ffffffe00020407c:	04010113          	addi	sp,sp,64
ffffffe000204080:	00008067          	ret

ffffffe000204084 <fat32_lseek>:

int64_t fat32_lseek(struct file* file, int64_t offset, uint64_t whence) {
ffffffe000204084:	fd010113          	addi	sp,sp,-48
ffffffe000204088:	02113423          	sd	ra,40(sp)
ffffffe00020408c:	02813023          	sd	s0,32(sp)
ffffffe000204090:	03010413          	addi	s0,sp,48
ffffffe000204094:	fea43423          	sd	a0,-24(s0)
ffffffe000204098:	feb43023          	sd	a1,-32(s0)
ffffffe00020409c:	fcc43c23          	sd	a2,-40(s0)
    if (whence == SEEK_SET) {
ffffffe0002040a0:	fd843783          	ld	a5,-40(s0)
ffffffe0002040a4:	00079863          	bnez	a5,ffffffe0002040b4 <fat32_lseek+0x30>
        file->cfo = 0/* to calculate */;
ffffffe0002040a8:	fe843783          	ld	a5,-24(s0)
ffffffe0002040ac:	0007b423          	sd	zero,8(a5)
ffffffe0002040b0:	0480006f          	j	ffffffe0002040f8 <fat32_lseek+0x74>
    } else if (whence == SEEK_CUR) {
ffffffe0002040b4:	fd843703          	ld	a4,-40(s0)
ffffffe0002040b8:	00100793          	li	a5,1
ffffffe0002040bc:	00f71863          	bne	a4,a5,ffffffe0002040cc <fat32_lseek+0x48>
        file->cfo = 0/* to calculate */;
ffffffe0002040c0:	fe843783          	ld	a5,-24(s0)
ffffffe0002040c4:	0007b423          	sd	zero,8(a5)
ffffffe0002040c8:	0300006f          	j	ffffffe0002040f8 <fat32_lseek+0x74>
    } else if (whence == SEEK_END) {
ffffffe0002040cc:	fd843703          	ld	a4,-40(s0)
ffffffe0002040d0:	00200793          	li	a5,2
ffffffe0002040d4:	00f71863          	bne	a4,a5,ffffffe0002040e4 <fat32_lseek+0x60>
        /* Calculate file length */
        file->cfo = 0/* to calculate */;
ffffffe0002040d8:	fe843783          	ld	a5,-24(s0)
ffffffe0002040dc:	0007b423          	sd	zero,8(a5)
ffffffe0002040e0:	0180006f          	j	ffffffe0002040f8 <fat32_lseek+0x74>
    } else {
        printk("fat32_lseek: whence not implemented\n");
ffffffe0002040e4:	00002517          	auipc	a0,0x2
ffffffe0002040e8:	44450513          	addi	a0,a0,1092 # ffffffe000206528 <lowerxdigits.0+0x20>
ffffffe0002040ec:	91dff0ef          	jal	ffffffe000203a08 <printk>
        while (1);
ffffffe0002040f0:	00000013          	nop
ffffffe0002040f4:	ffdff06f          	j	ffffffe0002040f0 <fat32_lseek+0x6c>
    }
    return file->cfo;
ffffffe0002040f8:	fe843783          	ld	a5,-24(s0)
ffffffe0002040fc:	0087b783          	ld	a5,8(a5)
}
ffffffe000204100:	00078513          	mv	a0,a5
ffffffe000204104:	02813083          	ld	ra,40(sp)
ffffffe000204108:	02013403          	ld	s0,32(sp)
ffffffe00020410c:	03010113          	addi	sp,sp,48
ffffffe000204110:	00008067          	ret

ffffffe000204114 <fat32_table_sector_of_cluster>:

uint64_t fat32_table_sector_of_cluster(uint32_t cluster) {
ffffffe000204114:	fe010113          	addi	sp,sp,-32
ffffffe000204118:	00813c23          	sd	s0,24(sp)
ffffffe00020411c:	02010413          	addi	s0,sp,32
ffffffe000204120:	00050793          	mv	a5,a0
ffffffe000204124:	fef42623          	sw	a5,-20(s0)
    return fat32_volume.first_fat_sec + cluster / (VIRTIO_BLK_SECTOR_SIZE / sizeof(uint32_t));
ffffffe000204128:	0000c797          	auipc	a5,0xc
ffffffe00020412c:	0d878793          	addi	a5,a5,216 # ffffffe000210200 <fat32_volume>
ffffffe000204130:	0087b703          	ld	a4,8(a5)
ffffffe000204134:	fec42783          	lw	a5,-20(s0)
ffffffe000204138:	0077d79b          	srliw	a5,a5,0x7
ffffffe00020413c:	0007879b          	sext.w	a5,a5
ffffffe000204140:	02079793          	slli	a5,a5,0x20
ffffffe000204144:	0207d793          	srli	a5,a5,0x20
ffffffe000204148:	00f707b3          	add	a5,a4,a5
}
ffffffe00020414c:	00078513          	mv	a0,a5
ffffffe000204150:	01813403          	ld	s0,24(sp)
ffffffe000204154:	02010113          	addi	sp,sp,32
ffffffe000204158:	00008067          	ret

ffffffe00020415c <fat32_read>:

int64_t fat32_read(struct file* file, void* buf, uint64_t len) {
ffffffe00020415c:	fd010113          	addi	sp,sp,-48
ffffffe000204160:	02813423          	sd	s0,40(sp)
ffffffe000204164:	03010413          	addi	s0,sp,48
ffffffe000204168:	fea43423          	sd	a0,-24(s0)
ffffffe00020416c:	feb43023          	sd	a1,-32(s0)
ffffffe000204170:	fcc43c23          	sd	a2,-40(s0)
    /* todo: read content to buf, and return read length */
    return 0;
ffffffe000204174:	00000793          	li	a5,0
}
ffffffe000204178:	00078513          	mv	a0,a5
ffffffe00020417c:	02813403          	ld	s0,40(sp)
ffffffe000204180:	03010113          	addi	sp,sp,48
ffffffe000204184:	00008067          	ret

ffffffe000204188 <fat32_write>:

int64_t fat32_write(struct file* file, const void* buf, uint64_t len) {
ffffffe000204188:	fd010113          	addi	sp,sp,-48
ffffffe00020418c:	02813423          	sd	s0,40(sp)
ffffffe000204190:	03010413          	addi	s0,sp,48
ffffffe000204194:	fea43423          	sd	a0,-24(s0)
ffffffe000204198:	feb43023          	sd	a1,-32(s0)
ffffffe00020419c:	fcc43c23          	sd	a2,-40(s0)
    /* todo: fat32_write */
    return 0;
ffffffe0002041a0:	00000793          	li	a5,0
ffffffe0002041a4:	00078513          	mv	a0,a5
ffffffe0002041a8:	02813403          	ld	s0,40(sp)
ffffffe0002041ac:	03010113          	addi	sp,sp,48
ffffffe0002041b0:	00008067          	ret

ffffffe0002041b4 <file_init>:
#include "mm.h"
#include "string.h"
#include "printk.h"
#include "fat32.h"

struct files_struct *file_init() {
ffffffe0002041b4:	fe010113          	addi	sp,sp,-32
ffffffe0002041b8:	00113c23          	sd	ra,24(sp)
ffffffe0002041bc:	00813823          	sd	s0,16(sp)
ffffffe0002041c0:	02010413          	addi	s0,sp,32
    // todo: alloc pages for files_struct, and initialize stdin, stdout, stderr
    uint64_t pages = (sizeof(struct files_struct) + PGSIZE - 1) / PGSIZE;
ffffffe0002041c4:	00100793          	li	a5,1
ffffffe0002041c8:	fef43423          	sd	a5,-24(s0)
    struct files_struct *ret = alloc_pages(pages);
ffffffe0002041cc:	fe843503          	ld	a0,-24(s0)
ffffffe0002041d0:	f68fc0ef          	jal	ffffffe000200938 <alloc_pages>
ffffffe0002041d4:	fea43023          	sd	a0,-32(s0)
     if (ret == NULL) {
ffffffe0002041d8:	fe043783          	ld	a5,-32(s0)
ffffffe0002041dc:	00079663          	bnez	a5,ffffffe0002041e8 <file_init+0x34>
	return NULL;
ffffffe0002041e0:	00000793          	li	a5,0
ffffffe0002041e4:	0dc0006f          	j	ffffffe0002042c0 <file_init+0x10c>
     }
     memset(ret, 0, sizeof(struct files_struct));
ffffffe0002041e8:	000017b7          	lui	a5,0x1
ffffffe0002041ec:	88078613          	addi	a2,a5,-1920 # 880 <PGSIZE-0x780>
ffffffe0002041f0:	00000593          	li	a1,0
ffffffe0002041f4:	fe043503          	ld	a0,-32(s0)
ffffffe0002041f8:	931ff0ef          	jal	ffffffe000203b28 <memset>
    
    // stdin
     ret->fd_array[0].opened = 1;
ffffffe0002041fc:	fe043783          	ld	a5,-32(s0)
ffffffe000204200:	00100713          	li	a4,1
ffffffe000204204:	00e7a023          	sw	a4,0(a5)
     ret->fd_array[0].perms = FILE_READABLE;
ffffffe000204208:	fe043783          	ld	a5,-32(s0)
ffffffe00020420c:	00100713          	li	a4,1
ffffffe000204210:	00e7a223          	sw	a4,4(a5)
     ret->fd_array[0].cfo = 0;
ffffffe000204214:	fe043783          	ld	a5,-32(s0)
ffffffe000204218:	0007b423          	sd	zero,8(a5)
     ret->fd_array[0].lseek = NULL;
ffffffe00020421c:	fe043783          	ld	a5,-32(s0)
ffffffe000204220:	0207b023          	sd	zero,32(a5)
     ret->fd_array[0].write = NULL;
ffffffe000204224:	fe043783          	ld	a5,-32(s0)
ffffffe000204228:	0207b423          	sd	zero,40(a5)
     ret->fd_array[0].read = stdin_read;
ffffffe00020422c:	fe043783          	ld	a5,-32(s0)
ffffffe000204230:	00000717          	auipc	a4,0x0
ffffffe000204234:	46c70713          	addi	a4,a4,1132 # ffffffe00020469c <stdin_read>
ffffffe000204238:	02e7b823          	sd	a4,48(a5)
    // stdout
     ret->fd_array[1].opened = 1;
ffffffe00020423c:	fe043783          	ld	a5,-32(s0)
ffffffe000204240:	00100713          	li	a4,1
ffffffe000204244:	08e7a423          	sw	a4,136(a5)
     ret->fd_array[1].perms = FILE_WRITABLE;
ffffffe000204248:	fe043783          	ld	a5,-32(s0)
ffffffe00020424c:	00200713          	li	a4,2
ffffffe000204250:	08e7a623          	sw	a4,140(a5)
     ret->fd_array[1].cfo = 0;
ffffffe000204254:	fe043783          	ld	a5,-32(s0)
ffffffe000204258:	0807b823          	sd	zero,144(a5)
     ret->fd_array[1].lseek = NULL;
ffffffe00020425c:	fe043783          	ld	a5,-32(s0)
ffffffe000204260:	0a07b423          	sd	zero,168(a5)
     ret->fd_array[1].write = stdout_write;
ffffffe000204264:	fe043783          	ld	a5,-32(s0)
ffffffe000204268:	00000717          	auipc	a4,0x0
ffffffe00020426c:	4b070713          	addi	a4,a4,1200 # ffffffe000204718 <stdout_write>
ffffffe000204270:	0ae7b823          	sd	a4,176(a5)
     ret->fd_array[1].read = NULL;
ffffffe000204274:	fe043783          	ld	a5,-32(s0)
ffffffe000204278:	0a07bc23          	sd	zero,184(a5)
    // stderr
     ret->fd_array[2].opened = 1;
ffffffe00020427c:	fe043783          	ld	a5,-32(s0)
ffffffe000204280:	00100713          	li	a4,1
ffffffe000204284:	10e7a823          	sw	a4,272(a5)
     ret->fd_array[2].perms = FILE_WRITABLE;
ffffffe000204288:	fe043783          	ld	a5,-32(s0)
ffffffe00020428c:	00200713          	li	a4,2
ffffffe000204290:	10e7aa23          	sw	a4,276(a5)
     ret->fd_array[2].cfo = 0;
ffffffe000204294:	fe043783          	ld	a5,-32(s0)
ffffffe000204298:	1007bc23          	sd	zero,280(a5)
     ret->fd_array[2].lseek = NULL;
ffffffe00020429c:	fe043783          	ld	a5,-32(s0)
ffffffe0002042a0:	1207b823          	sd	zero,304(a5)
     ret->fd_array[2].write = stderr_write;
ffffffe0002042a4:	fe043783          	ld	a5,-32(s0)
ffffffe0002042a8:	00000717          	auipc	a4,0x0
ffffffe0002042ac:	57470713          	addi	a4,a4,1396 # ffffffe00020481c <stderr_write>
ffffffe0002042b0:	12e7bc23          	sd	a4,312(a5)
     ret->fd_array[2].read = NULL;
ffffffe0002042b4:	fe043783          	ld	a5,-32(s0)
ffffffe0002042b8:	1407b023          	sd	zero,320(a5)
     return ret;
ffffffe0002042bc:	fe043783          	ld	a5,-32(s0)
}
ffffffe0002042c0:	00078513          	mv	a0,a5
ffffffe0002042c4:	01813083          	ld	ra,24(sp)
ffffffe0002042c8:	01013403          	ld	s0,16(sp)
ffffffe0002042cc:	02010113          	addi	sp,sp,32
ffffffe0002042d0:	00008067          	ret

ffffffe0002042d4 <get_fs_type>:

uint32_t get_fs_type(const char *filename) {
ffffffe0002042d4:	fd010113          	addi	sp,sp,-48
ffffffe0002042d8:	02113423          	sd	ra,40(sp)
ffffffe0002042dc:	02813023          	sd	s0,32(sp)
ffffffe0002042e0:	03010413          	addi	s0,sp,48
ffffffe0002042e4:	fca43c23          	sd	a0,-40(s0)
    uint32_t ret;
    if (memcmp(filename, "/fat32/", 7) == 0) {
ffffffe0002042e8:	00700613          	li	a2,7
ffffffe0002042ec:	00002597          	auipc	a1,0x2
ffffffe0002042f0:	26458593          	addi	a1,a1,612 # ffffffe000206550 <lowerxdigits.0+0x48>
ffffffe0002042f4:	fd843503          	ld	a0,-40(s0)
ffffffe0002042f8:	91dff0ef          	jal	ffffffe000203c14 <memcmp>
ffffffe0002042fc:	00050793          	mv	a5,a0
ffffffe000204300:	00079863          	bnez	a5,ffffffe000204310 <get_fs_type+0x3c>
        ret = FS_TYPE_FAT32;
ffffffe000204304:	00100793          	li	a5,1
ffffffe000204308:	fef42623          	sw	a5,-20(s0)
ffffffe00020430c:	0340006f          	j	ffffffe000204340 <get_fs_type+0x6c>
    } else if (memcmp(filename, "/ext2/", 6) == 0) {
ffffffe000204310:	00600613          	li	a2,6
ffffffe000204314:	00002597          	auipc	a1,0x2
ffffffe000204318:	24458593          	addi	a1,a1,580 # ffffffe000206558 <lowerxdigits.0+0x50>
ffffffe00020431c:	fd843503          	ld	a0,-40(s0)
ffffffe000204320:	8f5ff0ef          	jal	ffffffe000203c14 <memcmp>
ffffffe000204324:	00050793          	mv	a5,a0
ffffffe000204328:	00079863          	bnez	a5,ffffffe000204338 <get_fs_type+0x64>
        ret = FS_TYPE_EXT2;
ffffffe00020432c:	00200793          	li	a5,2
ffffffe000204330:	fef42623          	sw	a5,-20(s0)
ffffffe000204334:	00c0006f          	j	ffffffe000204340 <get_fs_type+0x6c>
    } else {
        ret = -1;
ffffffe000204338:	fff00793          	li	a5,-1
ffffffe00020433c:	fef42623          	sw	a5,-20(s0)
    }
    return ret;
ffffffe000204340:	fec42783          	lw	a5,-20(s0)
}
ffffffe000204344:	00078513          	mv	a0,a5
ffffffe000204348:	02813083          	ld	ra,40(sp)
ffffffe00020434c:	02013403          	ld	s0,32(sp)
ffffffe000204350:	03010113          	addi	sp,sp,48
ffffffe000204354:	00008067          	ret

ffffffe000204358 <file_open>:

int32_t file_open(struct file* file, const char* path, int flags) {
ffffffe000204358:	fc010113          	addi	sp,sp,-64
ffffffe00020435c:	02113c23          	sd	ra,56(sp)
ffffffe000204360:	02813823          	sd	s0,48(sp)
ffffffe000204364:	02913423          	sd	s1,40(sp)
ffffffe000204368:	04010413          	addi	s0,sp,64
ffffffe00020436c:	fca43c23          	sd	a0,-40(s0)
ffffffe000204370:	fcb43823          	sd	a1,-48(s0)
ffffffe000204374:	00060793          	mv	a5,a2
ffffffe000204378:	fcf42623          	sw	a5,-52(s0)
    file->opened = 1;
ffffffe00020437c:	fd843783          	ld	a5,-40(s0)
ffffffe000204380:	00100713          	li	a4,1
ffffffe000204384:	00e7a023          	sw	a4,0(a5)
    file->perms = flags;
ffffffe000204388:	fcc42703          	lw	a4,-52(s0)
ffffffe00020438c:	fd843783          	ld	a5,-40(s0)
ffffffe000204390:	00e7a223          	sw	a4,4(a5)
    file->cfo = 0;
ffffffe000204394:	fd843783          	ld	a5,-40(s0)
ffffffe000204398:	0007b423          	sd	zero,8(a5)
    file->fs_type = get_fs_type(path);
ffffffe00020439c:	fd043503          	ld	a0,-48(s0)
ffffffe0002043a0:	f35ff0ef          	jal	ffffffe0002042d4 <get_fs_type>
ffffffe0002043a4:	00050793          	mv	a5,a0
ffffffe0002043a8:	0007871b          	sext.w	a4,a5
ffffffe0002043ac:	fd843783          	ld	a5,-40(s0)
ffffffe0002043b0:	00e7a823          	sw	a4,16(a5)
    memcpy(file->path, path, strlen(path) + 1);
ffffffe0002043b4:	fd843783          	ld	a5,-40(s0)
ffffffe0002043b8:	03878493          	addi	s1,a5,56
ffffffe0002043bc:	fd043503          	ld	a0,-48(s0)
ffffffe0002043c0:	90dff0ef          	jal	ffffffe000203ccc <strlen>
ffffffe0002043c4:	00050793          	mv	a5,a0
ffffffe0002043c8:	0017879b          	addiw	a5,a5,1
ffffffe0002043cc:	0007879b          	sext.w	a5,a5
ffffffe0002043d0:	00078613          	mv	a2,a5
ffffffe0002043d4:	fd043583          	ld	a1,-48(s0)
ffffffe0002043d8:	00048513          	mv	a0,s1
ffffffe0002043dc:	fbcff0ef          	jal	ffffffe000203b98 <memcpy>

    if (file->fs_type == FS_TYPE_FAT32) {
ffffffe0002043e0:	fd843783          	ld	a5,-40(s0)
ffffffe0002043e4:	0107a783          	lw	a5,16(a5)
ffffffe0002043e8:	00078713          	mv	a4,a5
ffffffe0002043ec:	00100793          	li	a5,1
ffffffe0002043f0:	04f71e63          	bne	a4,a5,ffffffe00020444c <file_open+0xf4>
        file->lseek = fat32_lseek;
ffffffe0002043f4:	fd843783          	ld	a5,-40(s0)
ffffffe0002043f8:	00000717          	auipc	a4,0x0
ffffffe0002043fc:	c8c70713          	addi	a4,a4,-884 # ffffffe000204084 <fat32_lseek>
ffffffe000204400:	02e7b023          	sd	a4,32(a5)
        file->write = fat32_write;
ffffffe000204404:	fd843783          	ld	a5,-40(s0)
ffffffe000204408:	00000717          	auipc	a4,0x0
ffffffe00020440c:	d8070713          	addi	a4,a4,-640 # ffffffe000204188 <fat32_write>
ffffffe000204410:	02e7b423          	sd	a4,40(a5)
        file->read = fat32_read;
ffffffe000204414:	fd843783          	ld	a5,-40(s0)
ffffffe000204418:	00000717          	auipc	a4,0x0
ffffffe00020441c:	d4470713          	addi	a4,a4,-700 # ffffffe00020415c <fat32_read>
ffffffe000204420:	02e7b823          	sd	a4,48(a5)
        file->fat32_file = fat32_open_file(path);
ffffffe000204424:	fd843483          	ld	s1,-40(s0)
ffffffe000204428:	fd043503          	ld	a0,-48(s0)
ffffffe00020442c:	bb5ff0ef          	jal	ffffffe000203fe0 <fat32_open_file>
ffffffe000204430:	00050713          	mv	a4,a0
ffffffe000204434:	00058793          	mv	a5,a1
ffffffe000204438:	00e4aa23          	sw	a4,20(s1)
ffffffe00020443c:	02075693          	srli	a3,a4,0x20
ffffffe000204440:	00d4ac23          	sw	a3,24(s1)
ffffffe000204444:	00f4ae23          	sw	a5,28(s1)
        return -1;
    } else {
        printk("Unknown fs type: %s\n" , path);
        return -1;
    }
}
ffffffe000204448:	0400006f          	j	ffffffe000204488 <file_open+0x130>
    } else if (file->fs_type == FS_TYPE_EXT2) {
ffffffe00020444c:	fd843783          	ld	a5,-40(s0)
ffffffe000204450:	0107a783          	lw	a5,16(a5)
ffffffe000204454:	00078713          	mv	a4,a5
ffffffe000204458:	00200793          	li	a5,2
ffffffe00020445c:	00f71c63          	bne	a4,a5,ffffffe000204474 <file_open+0x11c>
        printk("Unsupport ext2\n");
ffffffe000204460:	00002517          	auipc	a0,0x2
ffffffe000204464:	10050513          	addi	a0,a0,256 # ffffffe000206560 <lowerxdigits.0+0x58>
ffffffe000204468:	da0ff0ef          	jal	ffffffe000203a08 <printk>
        return -1;
ffffffe00020446c:	fff00793          	li	a5,-1
ffffffe000204470:	0180006f          	j	ffffffe000204488 <file_open+0x130>
        printk("Unknown fs type: %s\n" , path);
ffffffe000204474:	fd043583          	ld	a1,-48(s0)
ffffffe000204478:	00002517          	auipc	a0,0x2
ffffffe00020447c:	0f850513          	addi	a0,a0,248 # ffffffe000206570 <lowerxdigits.0+0x68>
ffffffe000204480:	d88ff0ef          	jal	ffffffe000203a08 <printk>
        return -1;
ffffffe000204484:	fff00793          	li	a5,-1
}
ffffffe000204488:	00078513          	mv	a0,a5
ffffffe00020448c:	03813083          	ld	ra,56(sp)
ffffffe000204490:	03013403          	ld	s0,48(sp)
ffffffe000204494:	02813483          	ld	s1,40(sp)
ffffffe000204498:	04010113          	addi	sp,sp,64
ffffffe00020449c:	00008067          	ret

ffffffe0002044a0 <mbr_init>:
#include "fat32.h"

uint8_t mbr_buf[VIRTIO_BLK_SECTOR_SIZE];
struct partition_info partitions[MBR_MAX_PARTITIONS];

void mbr_init() {
ffffffe0002044a0:	fd010113          	addi	sp,sp,-48
ffffffe0002044a4:	02113423          	sd	ra,40(sp)
ffffffe0002044a8:	02813023          	sd	s0,32(sp)
ffffffe0002044ac:	03010413          	addi	s0,sp,48
    virtio_blk_read_sector(0, mbr_buf);
ffffffe0002044b0:	0000c597          	auipc	a1,0xc
ffffffe0002044b4:	17058593          	addi	a1,a1,368 # ffffffe000210620 <mbr_buf>
ffffffe0002044b8:	00000513          	li	a0,0
ffffffe0002044bc:	36d000ef          	jal	ffffffe000205028 <virtio_blk_read_sector>
    struct mbr_layout *mbr = (struct mbr_layout *)mbr_buf;
ffffffe0002044c0:	0000c797          	auipc	a5,0xc
ffffffe0002044c4:	16078793          	addi	a5,a5,352 # ffffffe000210620 <mbr_buf>
ffffffe0002044c8:	fef43023          	sd	a5,-32(s0)
    for (int i = 0; i < 4; i++) {
ffffffe0002044cc:	fe042623          	sw	zero,-20(s0)
ffffffe0002044d0:	0d40006f          	j	ffffffe0002045a4 <mbr_init+0x104>
        if (mbr->partition_table[i].type == 0x83) {
ffffffe0002044d4:	fe043703          	ld	a4,-32(s0)
ffffffe0002044d8:	fec42783          	lw	a5,-20(s0)
ffffffe0002044dc:	01b78793          	addi	a5,a5,27
ffffffe0002044e0:	00479793          	slli	a5,a5,0x4
ffffffe0002044e4:	00f707b3          	add	a5,a4,a5
ffffffe0002044e8:	0127c783          	lbu	a5,18(a5)
ffffffe0002044ec:	00078713          	mv	a4,a5
ffffffe0002044f0:	08300793          	li	a5,131
ffffffe0002044f4:	0af71263          	bne	a4,a5,ffffffe000204598 <mbr_init+0xf8>
            uint32_t lba = mbr->partition_table[i].lba_first_sector;
ffffffe0002044f8:	fe043703          	ld	a4,-32(s0)
ffffffe0002044fc:	fec42783          	lw	a5,-20(s0)
ffffffe000204500:	01b78793          	addi	a5,a5,27
ffffffe000204504:	00479793          	slli	a5,a5,0x4
ffffffe000204508:	00f707b3          	add	a5,a4,a5
ffffffe00020450c:	0167c703          	lbu	a4,22(a5)
ffffffe000204510:	0177c683          	lbu	a3,23(a5)
ffffffe000204514:	00869693          	slli	a3,a3,0x8
ffffffe000204518:	00e6e733          	or	a4,a3,a4
ffffffe00020451c:	0187c683          	lbu	a3,24(a5)
ffffffe000204520:	01069693          	slli	a3,a3,0x10
ffffffe000204524:	00e6e733          	or	a4,a3,a4
ffffffe000204528:	0197c783          	lbu	a5,25(a5)
ffffffe00020452c:	01879793          	slli	a5,a5,0x18
ffffffe000204530:	00e7e7b3          	or	a5,a5,a4
ffffffe000204534:	fcf42e23          	sw	a5,-36(s0)
            partition_init(i + 1, lba, mbr->partition_table[i].sector_count);
ffffffe000204538:	fec42783          	lw	a5,-20(s0)
ffffffe00020453c:	0017879b          	addiw	a5,a5,1
ffffffe000204540:	0007851b          	sext.w	a0,a5
ffffffe000204544:	fdc46583          	lwu	a1,-36(s0)
ffffffe000204548:	fe043703          	ld	a4,-32(s0)
ffffffe00020454c:	fec42783          	lw	a5,-20(s0)
ffffffe000204550:	01b78793          	addi	a5,a5,27
ffffffe000204554:	00479793          	slli	a5,a5,0x4
ffffffe000204558:	00f707b3          	add	a5,a4,a5
ffffffe00020455c:	01a7c703          	lbu	a4,26(a5)
ffffffe000204560:	01b7c683          	lbu	a3,27(a5)
ffffffe000204564:	00869693          	slli	a3,a3,0x8
ffffffe000204568:	00e6e733          	or	a4,a3,a4
ffffffe00020456c:	01c7c683          	lbu	a3,28(a5)
ffffffe000204570:	01069693          	slli	a3,a3,0x10
ffffffe000204574:	00e6e733          	or	a4,a3,a4
ffffffe000204578:	01d7c783          	lbu	a5,29(a5)
ffffffe00020457c:	01879793          	slli	a5,a5,0x18
ffffffe000204580:	00e7e7b3          	or	a5,a5,a4
ffffffe000204584:	0007879b          	sext.w	a5,a5
ffffffe000204588:	02079793          	slli	a5,a5,0x20
ffffffe00020458c:	0207d793          	srli	a5,a5,0x20
ffffffe000204590:	00078613          	mv	a2,a5
ffffffe000204594:	038000ef          	jal	ffffffe0002045cc <partition_init>
    for (int i = 0; i < 4; i++) {
ffffffe000204598:	fec42783          	lw	a5,-20(s0)
ffffffe00020459c:	0017879b          	addiw	a5,a5,1
ffffffe0002045a0:	fef42623          	sw	a5,-20(s0)
ffffffe0002045a4:	fec42783          	lw	a5,-20(s0)
ffffffe0002045a8:	0007871b          	sext.w	a4,a5
ffffffe0002045ac:	00300793          	li	a5,3
ffffffe0002045b0:	f2e7d2e3          	bge	a5,a4,ffffffe0002044d4 <mbr_init+0x34>
        }
    }
}
ffffffe0002045b4:	00000013          	nop
ffffffe0002045b8:	00000013          	nop
ffffffe0002045bc:	02813083          	ld	ra,40(sp)
ffffffe0002045c0:	02013403          	ld	s0,32(sp)
ffffffe0002045c4:	03010113          	addi	sp,sp,48
ffffffe0002045c8:	00008067          	ret

ffffffe0002045cc <partition_init>:

void partition_init(int partion_number, uint64_t start_lba, uint64_t sector_count) {
ffffffe0002045cc:	fd010113          	addi	sp,sp,-48
ffffffe0002045d0:	02113423          	sd	ra,40(sp)
ffffffe0002045d4:	02813023          	sd	s0,32(sp)
ffffffe0002045d8:	03010413          	addi	s0,sp,48
ffffffe0002045dc:	00050793          	mv	a5,a0
ffffffe0002045e0:	feb43023          	sd	a1,-32(s0)
ffffffe0002045e4:	fcc43c23          	sd	a2,-40(s0)
ffffffe0002045e8:	fef42623          	sw	a5,-20(s0)
    if (is_fat32(start_lba)) {
ffffffe0002045ec:	fe043503          	ld	a0,-32(s0)
ffffffe0002045f0:	861ff0ef          	jal	ffffffe000203e50 <is_fat32>
ffffffe0002045f4:	00050793          	mv	a5,a0
ffffffe0002045f8:	02078263          	beqz	a5,ffffffe00020461c <partition_init+0x50>
        fat32_init(start_lba, sector_count);
ffffffe0002045fc:	fd843583          	ld	a1,-40(s0)
ffffffe000204600:	fe043503          	ld	a0,-32(s0)
ffffffe000204604:	fe0ff0ef          	jal	ffffffe000203de4 <fat32_init>
        printk("...fat32 partition #%d init done!\n", partion_number);
ffffffe000204608:	fec42783          	lw	a5,-20(s0)
ffffffe00020460c:	00078593          	mv	a1,a5
ffffffe000204610:	00002517          	auipc	a0,0x2
ffffffe000204614:	f7850513          	addi	a0,a0,-136 # ffffffe000206588 <lowerxdigits.0+0x80>
ffffffe000204618:	bf0ff0ef          	jal	ffffffe000203a08 <printk>
    }
}
ffffffe00020461c:	00000013          	nop
ffffffe000204620:	02813083          	ld	ra,40(sp)
ffffffe000204624:	02013403          	ld	s0,32(sp)
ffffffe000204628:	03010113          	addi	sp,sp,48
ffffffe00020462c:	00008067          	ret

ffffffe000204630 <uart_getchar>:
#include "vfs.h"
#include "sbi.h"
#include "defs.h"
#include "printk.h"

char uart_getchar() {
ffffffe000204630:	fd010113          	addi	sp,sp,-48
ffffffe000204634:	02113423          	sd	ra,40(sp)
ffffffe000204638:	02813023          	sd	s0,32(sp)
ffffffe00020463c:	03010413          	addi	s0,sp,48
    char ret;
    while (1) {
        struct sbiret sbi_result = sbi_debug_console_read(1, ((uint64_t)&ret - PA2VA_OFFSET), 0);
ffffffe000204640:	fef40713          	addi	a4,s0,-17
ffffffe000204644:	04100793          	li	a5,65
ffffffe000204648:	01f79793          	slli	a5,a5,0x1f
ffffffe00020464c:	00f707b3          	add	a5,a4,a5
ffffffe000204650:	00000613          	li	a2,0
ffffffe000204654:	00078593          	mv	a1,a5
ffffffe000204658:	00100513          	li	a0,1
ffffffe00020465c:	839fd0ef          	jal	ffffffe000201e94 <sbi_debug_console_read>
ffffffe000204660:	00050713          	mv	a4,a0
ffffffe000204664:	00058793          	mv	a5,a1
ffffffe000204668:	fce43c23          	sd	a4,-40(s0)
ffffffe00020466c:	fef43023          	sd	a5,-32(s0)
        if (sbi_result.error == 0 && sbi_result.value == 1) {
ffffffe000204670:	fd843783          	ld	a5,-40(s0)
ffffffe000204674:	fc0796e3          	bnez	a5,ffffffe000204640 <uart_getchar+0x10>
ffffffe000204678:	fe043703          	ld	a4,-32(s0)
ffffffe00020467c:	00100793          	li	a5,1
ffffffe000204680:	fcf710e3          	bne	a4,a5,ffffffe000204640 <uart_getchar+0x10>
            break;
        }
    }
    return ret;
ffffffe000204684:	fef44783          	lbu	a5,-17(s0)
}
ffffffe000204688:	00078513          	mv	a0,a5
ffffffe00020468c:	02813083          	ld	ra,40(sp)
ffffffe000204690:	02013403          	ld	s0,32(sp)
ffffffe000204694:	03010113          	addi	sp,sp,48
ffffffe000204698:	00008067          	ret

ffffffe00020469c <stdin_read>:

int64_t stdin_read(struct file *file, void *buf, uint64_t len) {
ffffffe00020469c:	fb010113          	addi	sp,sp,-80
ffffffe0002046a0:	04113423          	sd	ra,72(sp)
ffffffe0002046a4:	04813023          	sd	s0,64(sp)
ffffffe0002046a8:	02913c23          	sd	s1,56(sp)
ffffffe0002046ac:	05010413          	addi	s0,sp,80
ffffffe0002046b0:	fca43423          	sd	a0,-56(s0)
ffffffe0002046b4:	fcb43023          	sd	a1,-64(s0)
ffffffe0002046b8:	fac43c23          	sd	a2,-72(s0)
    // todo: use uart_getchar() to get `len` chars
    char *out = buf;
ffffffe0002046bc:	fc043783          	ld	a5,-64(s0)
ffffffe0002046c0:	fcf43823          	sd	a5,-48(s0)
    for (uint64_t i = 0; i < len; i++) {
ffffffe0002046c4:	fc043c23          	sd	zero,-40(s0)
ffffffe0002046c8:	0280006f          	j	ffffffe0002046f0 <stdin_read+0x54>
	out[i] = uart_getchar();
ffffffe0002046cc:	fd043703          	ld	a4,-48(s0)
ffffffe0002046d0:	fd843783          	ld	a5,-40(s0)
ffffffe0002046d4:	00f704b3          	add	s1,a4,a5
ffffffe0002046d8:	f59ff0ef          	jal	ffffffe000204630 <uart_getchar>
ffffffe0002046dc:	00050793          	mv	a5,a0
ffffffe0002046e0:	00f48023          	sb	a5,0(s1)
    for (uint64_t i = 0; i < len; i++) {
ffffffe0002046e4:	fd843783          	ld	a5,-40(s0)
ffffffe0002046e8:	00178793          	addi	a5,a5,1
ffffffe0002046ec:	fcf43c23          	sd	a5,-40(s0)
ffffffe0002046f0:	fd843703          	ld	a4,-40(s0)
ffffffe0002046f4:	fb843783          	ld	a5,-72(s0)
ffffffe0002046f8:	fcf76ae3          	bltu	a4,a5,ffffffe0002046cc <stdin_read+0x30>
    }
    return len;
ffffffe0002046fc:	fb843783          	ld	a5,-72(s0)
}
ffffffe000204700:	00078513          	mv	a0,a5
ffffffe000204704:	04813083          	ld	ra,72(sp)
ffffffe000204708:	04013403          	ld	s0,64(sp)
ffffffe00020470c:	03813483          	ld	s1,56(sp)
ffffffe000204710:	05010113          	addi	sp,sp,80
ffffffe000204714:	00008067          	ret

ffffffe000204718 <stdout_write>:

int64_t stdout_write(struct file *file, const void *buf, uint64_t len) {
ffffffe000204718:	fa010113          	addi	sp,sp,-96
ffffffe00020471c:	04113c23          	sd	ra,88(sp)
ffffffe000204720:	04813823          	sd	s0,80(sp)
ffffffe000204724:	04913423          	sd	s1,72(sp)
ffffffe000204728:	06010413          	addi	s0,sp,96
ffffffe00020472c:	faa43c23          	sd	a0,-72(s0)
ffffffe000204730:	fab43823          	sd	a1,-80(s0)
ffffffe000204734:	fac43423          	sd	a2,-88(s0)
ffffffe000204738:	00010693          	mv	a3,sp
ffffffe00020473c:	00068493          	mv	s1,a3
    char to_print[len + 1];
ffffffe000204740:	fa843683          	ld	a3,-88(s0)
ffffffe000204744:	00168693          	addi	a3,a3,1 # 1001 <PGSIZE+0x1>
ffffffe000204748:	00068613          	mv	a2,a3
ffffffe00020474c:	fff60613          	addi	a2,a2,-1 # fff <PGSIZE-0x1>
ffffffe000204750:	fcc43823          	sd	a2,-48(s0)
ffffffe000204754:	00068e13          	mv	t3,a3
ffffffe000204758:	00000e93          	li	t4,0
ffffffe00020475c:	03de5613          	srli	a2,t3,0x3d
ffffffe000204760:	003e9893          	slli	a7,t4,0x3
ffffffe000204764:	011668b3          	or	a7,a2,a7
ffffffe000204768:	003e1813          	slli	a6,t3,0x3
ffffffe00020476c:	00068313          	mv	t1,a3
ffffffe000204770:	00000393          	li	t2,0
ffffffe000204774:	03d35613          	srli	a2,t1,0x3d
ffffffe000204778:	00339793          	slli	a5,t2,0x3
ffffffe00020477c:	00f667b3          	or	a5,a2,a5
ffffffe000204780:	00331713          	slli	a4,t1,0x3
ffffffe000204784:	00f68793          	addi	a5,a3,15
ffffffe000204788:	0047d793          	srli	a5,a5,0x4
ffffffe00020478c:	00479793          	slli	a5,a5,0x4
ffffffe000204790:	40f10133          	sub	sp,sp,a5
ffffffe000204794:	00010793          	mv	a5,sp
ffffffe000204798:	00078793          	mv	a5,a5
ffffffe00020479c:	fcf43423          	sd	a5,-56(s0)
    for (int i = 0; i < len; i++) {
ffffffe0002047a0:	fc042e23          	sw	zero,-36(s0)
ffffffe0002047a4:	0300006f          	j	ffffffe0002047d4 <stdout_write+0xbc>
        to_print[i] = ((const char *)buf)[i];
ffffffe0002047a8:	fdc42783          	lw	a5,-36(s0)
ffffffe0002047ac:	fb043703          	ld	a4,-80(s0)
ffffffe0002047b0:	00f707b3          	add	a5,a4,a5
ffffffe0002047b4:	0007c703          	lbu	a4,0(a5)
ffffffe0002047b8:	fc843683          	ld	a3,-56(s0)
ffffffe0002047bc:	fdc42783          	lw	a5,-36(s0)
ffffffe0002047c0:	00f687b3          	add	a5,a3,a5
ffffffe0002047c4:	00e78023          	sb	a4,0(a5)
    for (int i = 0; i < len; i++) {
ffffffe0002047c8:	fdc42783          	lw	a5,-36(s0)
ffffffe0002047cc:	0017879b          	addiw	a5,a5,1
ffffffe0002047d0:	fcf42e23          	sw	a5,-36(s0)
ffffffe0002047d4:	fdc42783          	lw	a5,-36(s0)
ffffffe0002047d8:	fa843703          	ld	a4,-88(s0)
ffffffe0002047dc:	fce7e6e3          	bltu	a5,a4,ffffffe0002047a8 <stdout_write+0x90>
    }
    to_print[len] = 0;
ffffffe0002047e0:	fc843703          	ld	a4,-56(s0)
ffffffe0002047e4:	fa843783          	ld	a5,-88(s0)
ffffffe0002047e8:	00f707b3          	add	a5,a4,a5
ffffffe0002047ec:	00078023          	sb	zero,0(a5)
    return printk(to_print);
ffffffe0002047f0:	fc843503          	ld	a0,-56(s0)
ffffffe0002047f4:	a14ff0ef          	jal	ffffffe000203a08 <printk>
ffffffe0002047f8:	00050793          	mv	a5,a0
ffffffe0002047fc:	00048113          	mv	sp,s1
}
ffffffe000204800:	00078513          	mv	a0,a5
ffffffe000204804:	fa040113          	addi	sp,s0,-96
ffffffe000204808:	05813083          	ld	ra,88(sp)
ffffffe00020480c:	05013403          	ld	s0,80(sp)
ffffffe000204810:	04813483          	ld	s1,72(sp)
ffffffe000204814:	06010113          	addi	sp,sp,96
ffffffe000204818:	00008067          	ret

ffffffe00020481c <stderr_write>:

int64_t stderr_write(struct file *file, const void *buf, uint64_t len) {
ffffffe00020481c:	fa010113          	addi	sp,sp,-96
ffffffe000204820:	04113c23          	sd	ra,88(sp)
ffffffe000204824:	04813823          	sd	s0,80(sp)
ffffffe000204828:	04913423          	sd	s1,72(sp)
ffffffe00020482c:	06010413          	addi	s0,sp,96
ffffffe000204830:	faa43c23          	sd	a0,-72(s0)
ffffffe000204834:	fab43823          	sd	a1,-80(s0)
ffffffe000204838:	fac43423          	sd	a2,-88(s0)
ffffffe00020483c:	00010693          	mv	a3,sp
ffffffe000204840:	00068493          	mv	s1,a3
    char to_print[len + 1];
ffffffe000204844:	fa843683          	ld	a3,-88(s0)
ffffffe000204848:	00168693          	addi	a3,a3,1
ffffffe00020484c:	00068613          	mv	a2,a3
ffffffe000204850:	fff60613          	addi	a2,a2,-1
ffffffe000204854:	fcc43823          	sd	a2,-48(s0)
ffffffe000204858:	00068e13          	mv	t3,a3
ffffffe00020485c:	00000e93          	li	t4,0
ffffffe000204860:	03de5613          	srli	a2,t3,0x3d
ffffffe000204864:	003e9893          	slli	a7,t4,0x3
ffffffe000204868:	011668b3          	or	a7,a2,a7
ffffffe00020486c:	003e1813          	slli	a6,t3,0x3
ffffffe000204870:	00068313          	mv	t1,a3
ffffffe000204874:	00000393          	li	t2,0
ffffffe000204878:	03d35613          	srli	a2,t1,0x3d
ffffffe00020487c:	00339793          	slli	a5,t2,0x3
ffffffe000204880:	00f667b3          	or	a5,a2,a5
ffffffe000204884:	00331713          	slli	a4,t1,0x3
ffffffe000204888:	00f68793          	addi	a5,a3,15
ffffffe00020488c:	0047d793          	srli	a5,a5,0x4
ffffffe000204890:	00479793          	slli	a5,a5,0x4
ffffffe000204894:	40f10133          	sub	sp,sp,a5
ffffffe000204898:	00010793          	mv	a5,sp
ffffffe00020489c:	00078793          	mv	a5,a5
ffffffe0002048a0:	fcf43423          	sd	a5,-56(s0)
    for (int i = 0; i < len; i++) {
ffffffe0002048a4:	fc042e23          	sw	zero,-36(s0)
ffffffe0002048a8:	0300006f          	j	ffffffe0002048d8 <stderr_write+0xbc>
	to_print[i] = ((const char *)buf)[i];
ffffffe0002048ac:	fdc42783          	lw	a5,-36(s0)
ffffffe0002048b0:	fb043703          	ld	a4,-80(s0)
ffffffe0002048b4:	00f707b3          	add	a5,a4,a5
ffffffe0002048b8:	0007c703          	lbu	a4,0(a5)
ffffffe0002048bc:	fc843683          	ld	a3,-56(s0)
ffffffe0002048c0:	fdc42783          	lw	a5,-36(s0)
ffffffe0002048c4:	00f687b3          	add	a5,a3,a5
ffffffe0002048c8:	00e78023          	sb	a4,0(a5)
    for (int i = 0; i < len; i++) {
ffffffe0002048cc:	fdc42783          	lw	a5,-36(s0)
ffffffe0002048d0:	0017879b          	addiw	a5,a5,1
ffffffe0002048d4:	fcf42e23          	sw	a5,-36(s0)
ffffffe0002048d8:	fdc42783          	lw	a5,-36(s0)
ffffffe0002048dc:	fa843703          	ld	a4,-88(s0)
ffffffe0002048e0:	fce7e6e3          	bltu	a5,a4,ffffffe0002048ac <stderr_write+0x90>
    }
    to_print[len] = 0;
ffffffe0002048e4:	fc843703          	ld	a4,-56(s0)
ffffffe0002048e8:	fa843783          	ld	a5,-88(s0)
ffffffe0002048ec:	00f707b3          	add	a5,a4,a5
ffffffe0002048f0:	00078023          	sb	zero,0(a5)
    return printk(to_print);
ffffffe0002048f4:	fc843503          	ld	a0,-56(s0)
ffffffe0002048f8:	910ff0ef          	jal	ffffffe000203a08 <printk>
ffffffe0002048fc:	00050793          	mv	a5,a0
ffffffe000204900:	00048113          	mv	sp,s1

}
ffffffe000204904:	00078513          	mv	a0,a5
ffffffe000204908:	fa040113          	addi	sp,s0,-96
ffffffe00020490c:	05813083          	ld	ra,88(sp)
ffffffe000204910:	05013403          	ld	s0,80(sp)
ffffffe000204914:	04813483          	ld	s1,72(sp)
ffffffe000204918:	06010113          	addi	sp,sp,96
ffffffe00020491c:	00008067          	ret

ffffffe000204920 <in32>:
    return 0;
}

void virtio_dev_init() {
    for (int i = 0; i < VIRTIO_COUNT; i++) {
        uint64_t addr = VIRTIO_START + i * VIRTIO_SIZE;
ffffffe000204920:	fd010113          	addi	sp,sp,-48
ffffffe000204924:	02813423          	sd	s0,40(sp)
ffffffe000204928:	03010413          	addi	s0,sp,48
ffffffe00020492c:	fca43c23          	sd	a0,-40(s0)
        virtio_dev_test(io_to_virt(addr));
    }
ffffffe000204930:	fd843783          	ld	a5,-40(s0)
ffffffe000204934:	0007a783          	lw	a5,0(a5)
ffffffe000204938:	fef42623          	sw	a5,-20(s0)

    if (virtio_blk_regs) {
        virtio_blk_init();
    }
}
ffffffe00020493c:	fec42783          	lw	a5,-20(s0)
ffffffe000204940:	00078513          	mv	a0,a5
ffffffe000204944:	02813403          	ld	s0,40(sp)
ffffffe000204948:	03010113          	addi	sp,sp,48
ffffffe00020494c:	00008067          	ret

ffffffe000204950 <memory_barrier>:
ffffffe000204950:	ff010113          	addi	sp,sp,-16
ffffffe000204954:	00813423          	sd	s0,8(sp)
ffffffe000204958:	01010413          	addi	s0,sp,16
ffffffe00020495c:	0330000f          	fence	rw,rw
ffffffe000204960:	00000013          	nop
ffffffe000204964:	00813403          	ld	s0,8(sp)
ffffffe000204968:	01010113          	addi	sp,sp,16
ffffffe00020496c:	00008067          	ret

ffffffe000204970 <io_to_virt>:
ffffffe000204970:	fe010113          	addi	sp,sp,-32
ffffffe000204974:	00813c23          	sd	s0,24(sp)
ffffffe000204978:	02010413          	addi	s0,sp,32
ffffffe00020497c:	fea43423          	sd	a0,-24(s0)
ffffffe000204980:	fe843703          	ld	a4,-24(s0)
ffffffe000204984:	ff900793          	li	a5,-7
ffffffe000204988:	02379793          	slli	a5,a5,0x23
ffffffe00020498c:	00f707b3          	add	a5,a4,a5
ffffffe000204990:	00078513          	mv	a0,a5
ffffffe000204994:	01813403          	ld	s0,24(sp)
ffffffe000204998:	02010113          	addi	sp,sp,32
ffffffe00020499c:	00008067          	ret

ffffffe0002049a0 <virtio_blk_driver_init>:
void virtio_blk_driver_init() {
ffffffe0002049a0:	ff010113          	addi	sp,sp,-16
ffffffe0002049a4:	00113423          	sd	ra,8(sp)
ffffffe0002049a8:	00813023          	sd	s0,0(sp)
ffffffe0002049ac:	01010413          	addi	s0,sp,16
    virtio_blk_regs->Status = 0;
ffffffe0002049b0:	00008797          	auipc	a5,0x8
ffffffe0002049b4:	67878793          	addi	a5,a5,1656 # ffffffe00020d028 <virtio_blk_regs>
ffffffe0002049b8:	0007b783          	ld	a5,0(a5)
ffffffe0002049bc:	0607a823          	sw	zero,112(a5)
    virtio_blk_regs->Status |= DEVICE_ACKNOWLEDGE;
ffffffe0002049c0:	00008797          	auipc	a5,0x8
ffffffe0002049c4:	66878793          	addi	a5,a5,1640 # ffffffe00020d028 <virtio_blk_regs>
ffffffe0002049c8:	0007b783          	ld	a5,0(a5)
ffffffe0002049cc:	0707a783          	lw	a5,112(a5)
ffffffe0002049d0:	0007871b          	sext.w	a4,a5
ffffffe0002049d4:	00008797          	auipc	a5,0x8
ffffffe0002049d8:	65478793          	addi	a5,a5,1620 # ffffffe00020d028 <virtio_blk_regs>
ffffffe0002049dc:	0007b783          	ld	a5,0(a5)
ffffffe0002049e0:	00176713          	ori	a4,a4,1
ffffffe0002049e4:	0007071b          	sext.w	a4,a4
ffffffe0002049e8:	06e7a823          	sw	a4,112(a5)
    virtio_blk_regs->Status |= DEVICE_DRIVER;
ffffffe0002049ec:	00008797          	auipc	a5,0x8
ffffffe0002049f0:	63c78793          	addi	a5,a5,1596 # ffffffe00020d028 <virtio_blk_regs>
ffffffe0002049f4:	0007b783          	ld	a5,0(a5)
ffffffe0002049f8:	0707a783          	lw	a5,112(a5)
ffffffe0002049fc:	0007871b          	sext.w	a4,a5
ffffffe000204a00:	00008797          	auipc	a5,0x8
ffffffe000204a04:	62878793          	addi	a5,a5,1576 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204a08:	0007b783          	ld	a5,0(a5)
ffffffe000204a0c:	00276713          	ori	a4,a4,2
ffffffe000204a10:	0007071b          	sext.w	a4,a4
ffffffe000204a14:	06e7a823          	sw	a4,112(a5)
    memory_barrier();
ffffffe000204a18:	f39ff0ef          	jal	ffffffe000204950 <memory_barrier>
}
ffffffe000204a1c:	00000013          	nop
ffffffe000204a20:	00813083          	ld	ra,8(sp)
ffffffe000204a24:	00013403          	ld	s0,0(sp)
ffffffe000204a28:	01010113          	addi	sp,sp,16
ffffffe000204a2c:	00008067          	ret

ffffffe000204a30 <virtio_blk_feature_init>:
void virtio_blk_feature_init() {
ffffffe000204a30:	ff010113          	addi	sp,sp,-16
ffffffe000204a34:	00113423          	sd	ra,8(sp)
ffffffe000204a38:	00813023          	sd	s0,0(sp)
ffffffe000204a3c:	01010413          	addi	s0,sp,16
    virtio_blk_regs->DeviceFeaturesSel = 0;
ffffffe000204a40:	00008797          	auipc	a5,0x8
ffffffe000204a44:	5e878793          	addi	a5,a5,1512 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204a48:	0007b783          	ld	a5,0(a5)
ffffffe000204a4c:	0007aa23          	sw	zero,20(a5)
    virtio_blk_regs->DeviceFeaturesSel = 1;
ffffffe000204a50:	00008797          	auipc	a5,0x8
ffffffe000204a54:	5d878793          	addi	a5,a5,1496 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204a58:	0007b783          	ld	a5,0(a5)
ffffffe000204a5c:	00100713          	li	a4,1
ffffffe000204a60:	00e7aa23          	sw	a4,20(a5)
    virtio_blk_regs->DriverFeaturesSel = 0;
ffffffe000204a64:	00008797          	auipc	a5,0x8
ffffffe000204a68:	5c478793          	addi	a5,a5,1476 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204a6c:	0007b783          	ld	a5,0(a5)
ffffffe000204a70:	0207a223          	sw	zero,36(a5)
    virtio_blk_regs->DriverFeatures = 0x30000200;
ffffffe000204a74:	00008797          	auipc	a5,0x8
ffffffe000204a78:	5b478793          	addi	a5,a5,1460 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204a7c:	0007b783          	ld	a5,0(a5)
ffffffe000204a80:	30000737          	lui	a4,0x30000
ffffffe000204a84:	20070713          	addi	a4,a4,512 # 30000200 <PHY_SIZE+0x28000200>
ffffffe000204a88:	02e7a023          	sw	a4,32(a5)
    virtio_blk_regs->DriverFeaturesSel = 1;
ffffffe000204a8c:	00008797          	auipc	a5,0x8
ffffffe000204a90:	59c78793          	addi	a5,a5,1436 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204a94:	0007b783          	ld	a5,0(a5)
ffffffe000204a98:	00100713          	li	a4,1
ffffffe000204a9c:	02e7a223          	sw	a4,36(a5)
    virtio_blk_regs->DriverFeatures = 0x0;
ffffffe000204aa0:	00008797          	auipc	a5,0x8
ffffffe000204aa4:	58878793          	addi	a5,a5,1416 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204aa8:	0007b783          	ld	a5,0(a5)
ffffffe000204aac:	0207a023          	sw	zero,32(a5)
    virtio_blk_regs->Status |= DEVICE_FEATURES_OK;
ffffffe000204ab0:	00008797          	auipc	a5,0x8
ffffffe000204ab4:	57878793          	addi	a5,a5,1400 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204ab8:	0007b783          	ld	a5,0(a5)
ffffffe000204abc:	0707a783          	lw	a5,112(a5)
ffffffe000204ac0:	0007871b          	sext.w	a4,a5
ffffffe000204ac4:	00008797          	auipc	a5,0x8
ffffffe000204ac8:	56478793          	addi	a5,a5,1380 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204acc:	0007b783          	ld	a5,0(a5)
ffffffe000204ad0:	00876713          	ori	a4,a4,8
ffffffe000204ad4:	0007071b          	sext.w	a4,a4
ffffffe000204ad8:	06e7a823          	sw	a4,112(a5)
    memory_barrier();
ffffffe000204adc:	e75ff0ef          	jal	ffffffe000204950 <memory_barrier>
}
ffffffe000204ae0:	00000013          	nop
ffffffe000204ae4:	00813083          	ld	ra,8(sp)
ffffffe000204ae8:	00013403          	ld	s0,0(sp)
ffffffe000204aec:	01010113          	addi	sp,sp,16
ffffffe000204af0:	00008067          	ret

ffffffe000204af4 <virtio_blk_queue_init>:
void virtio_blk_queue_init() {
ffffffe000204af4:	fc010113          	addi	sp,sp,-64
ffffffe000204af8:	02113c23          	sd	ra,56(sp)
ffffffe000204afc:	02813823          	sd	s0,48(sp)
ffffffe000204b00:	04010413          	addi	s0,sp,64
    virtio_blk_ring.num = VIRTIO_QUEUE_SIZE;
ffffffe000204b04:	0000c797          	auipc	a5,0xc
ffffffe000204b08:	d4c78793          	addi	a5,a5,-692 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204b0c:	01000713          	li	a4,16
ffffffe000204b10:	00e79023          	sh	a4,0(a5)
    uint64_t size_of_descs = VIRTIO_QUEUE_SIZE * sizeof(struct virtio_desc);
ffffffe000204b14:	10000793          	li	a5,256
ffffffe000204b18:	fef43023          	sd	a5,-32(s0)
    uint64_t size_of_avail = sizeof(struct virtio_avail);
ffffffe000204b1c:	02600793          	li	a5,38
ffffffe000204b20:	fcf43c23          	sd	a5,-40(s0)
    uint64_t size_of_used = sizeof(struct virtio_used);
ffffffe000204b24:	08800793          	li	a5,136
ffffffe000204b28:	fcf43823          	sd	a5,-48(s0)
    uint64_t pages = alloc_pages(3);
ffffffe000204b2c:	00300513          	li	a0,3
ffffffe000204b30:	e09fb0ef          	jal	ffffffe000200938 <alloc_pages>
ffffffe000204b34:	00050793          	mv	a5,a0
ffffffe000204b38:	fcf43423          	sd	a5,-56(s0)
    virtio_blk_ring.desc = (struct virtio_desc*)(pages);
ffffffe000204b3c:	fc843703          	ld	a4,-56(s0)
ffffffe000204b40:	0000c797          	auipc	a5,0xc
ffffffe000204b44:	d1078793          	addi	a5,a5,-752 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204b48:	00e7b423          	sd	a4,8(a5)
    virtio_blk_ring.avail = (struct virtio_avail*)(pages + PGSIZE);
ffffffe000204b4c:	fc843703          	ld	a4,-56(s0)
ffffffe000204b50:	000017b7          	lui	a5,0x1
ffffffe000204b54:	00f707b3          	add	a5,a4,a5
ffffffe000204b58:	00078713          	mv	a4,a5
ffffffe000204b5c:	0000c797          	auipc	a5,0xc
ffffffe000204b60:	cf478793          	addi	a5,a5,-780 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204b64:	00e7b823          	sd	a4,16(a5)
    virtio_blk_ring.used = (struct virtio_used*)(pages + 2*PGSIZE);
ffffffe000204b68:	fc843703          	ld	a4,-56(s0)
ffffffe000204b6c:	000027b7          	lui	a5,0x2
ffffffe000204b70:	00f707b3          	add	a5,a4,a5
ffffffe000204b74:	00078713          	mv	a4,a5
ffffffe000204b78:	0000c797          	auipc	a5,0xc
ffffffe000204b7c:	cd878793          	addi	a5,a5,-808 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204b80:	00e7bc23          	sd	a4,24(a5)
    virtio_blk_ring.avail->flags = VIRTQ_AVAIL_F_NO_INTERRUPT;
ffffffe000204b84:	0000c797          	auipc	a5,0xc
ffffffe000204b88:	ccc78793          	addi	a5,a5,-820 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204b8c:	0107b783          	ld	a5,16(a5)
ffffffe000204b90:	00100713          	li	a4,1
ffffffe000204b94:	00e79023          	sh	a4,0(a5)
    for (int i = 1; i < VIRTIO_QUEUE_SIZE; i++) {
ffffffe000204b98:	00100793          	li	a5,1
ffffffe000204b9c:	fef42623          	sw	a5,-20(s0)
ffffffe000204ba0:	03c0006f          	j	ffffffe000204bdc <virtio_blk_queue_init+0xe8>
        virtio_blk_ring.desc[i - 1].next = i;
ffffffe000204ba4:	0000c797          	auipc	a5,0xc
ffffffe000204ba8:	cac78793          	addi	a5,a5,-852 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204bac:	0087b703          	ld	a4,8(a5)
ffffffe000204bb0:	fec42783          	lw	a5,-20(s0)
ffffffe000204bb4:	00479793          	slli	a5,a5,0x4
ffffffe000204bb8:	ff078793          	addi	a5,a5,-16
ffffffe000204bbc:	00f707b3          	add	a5,a4,a5
ffffffe000204bc0:	fec42703          	lw	a4,-20(s0)
ffffffe000204bc4:	03071713          	slli	a4,a4,0x30
ffffffe000204bc8:	03075713          	srli	a4,a4,0x30
ffffffe000204bcc:	00e79723          	sh	a4,14(a5)
    for (int i = 1; i < VIRTIO_QUEUE_SIZE; i++) {
ffffffe000204bd0:	fec42783          	lw	a5,-20(s0)
ffffffe000204bd4:	0017879b          	addiw	a5,a5,1
ffffffe000204bd8:	fef42623          	sw	a5,-20(s0)
ffffffe000204bdc:	fec42783          	lw	a5,-20(s0)
ffffffe000204be0:	0007871b          	sext.w	a4,a5
ffffffe000204be4:	00f00793          	li	a5,15
ffffffe000204be8:	fae7dee3          	bge	a5,a4,ffffffe000204ba4 <virtio_blk_queue_init+0xb0>
    virtio_blk_regs->QueueSel = 0;
ffffffe000204bec:	00008797          	auipc	a5,0x8
ffffffe000204bf0:	43c78793          	addi	a5,a5,1084 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204bf4:	0007b783          	ld	a5,0(a5)
ffffffe000204bf8:	0207a823          	sw	zero,48(a5)
    virtio_blk_regs->QueueNum = VIRTIO_QUEUE_SIZE;
ffffffe000204bfc:	00008797          	auipc	a5,0x8
ffffffe000204c00:	42c78793          	addi	a5,a5,1068 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204c04:	0007b783          	ld	a5,0(a5)
ffffffe000204c08:	01000713          	li	a4,16
ffffffe000204c0c:	02e7ac23          	sw	a4,56(a5)
    virtio_blk_regs->QueueAvailLow = 0xffffffff & virt_to_phys((uint64_t)virtio_blk_ring.avail);
ffffffe000204c10:	0000c797          	auipc	a5,0xc
ffffffe000204c14:	c4078793          	addi	a5,a5,-960 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204c18:	0107b783          	ld	a5,16(a5)
ffffffe000204c1c:	0007869b          	sext.w	a3,a5
ffffffe000204c20:	00008797          	auipc	a5,0x8
ffffffe000204c24:	40878793          	addi	a5,a5,1032 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204c28:	0007b783          	ld	a5,0(a5)
ffffffe000204c2c:	80000737          	lui	a4,0x80000
ffffffe000204c30:	00e6873b          	addw	a4,a3,a4
ffffffe000204c34:	0007071b          	sext.w	a4,a4
ffffffe000204c38:	08e7a823          	sw	a4,144(a5)
    virtio_blk_regs->QueueAvailHigh = virt_to_phys((uint64_t)virtio_blk_ring.avail) >> 32;
ffffffe000204c3c:	0000c797          	auipc	a5,0xc
ffffffe000204c40:	c1478793          	addi	a5,a5,-1004 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204c44:	0107b783          	ld	a5,16(a5)
ffffffe000204c48:	00078713          	mv	a4,a5
ffffffe000204c4c:	04100793          	li	a5,65
ffffffe000204c50:	01f79793          	slli	a5,a5,0x1f
ffffffe000204c54:	00f707b3          	add	a5,a4,a5
ffffffe000204c58:	0207d713          	srli	a4,a5,0x20
ffffffe000204c5c:	00008797          	auipc	a5,0x8
ffffffe000204c60:	3cc78793          	addi	a5,a5,972 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204c64:	0007b783          	ld	a5,0(a5)
ffffffe000204c68:	0007071b          	sext.w	a4,a4
ffffffe000204c6c:	08e7aa23          	sw	a4,148(a5)
    virtio_blk_regs->QueueDescLow = 0xffffffff & virt_to_phys((uint64_t)virtio_blk_ring.desc);
ffffffe000204c70:	0000c797          	auipc	a5,0xc
ffffffe000204c74:	be078793          	addi	a5,a5,-1056 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204c78:	0087b783          	ld	a5,8(a5)
ffffffe000204c7c:	0007869b          	sext.w	a3,a5
ffffffe000204c80:	00008797          	auipc	a5,0x8
ffffffe000204c84:	3a878793          	addi	a5,a5,936 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204c88:	0007b783          	ld	a5,0(a5)
ffffffe000204c8c:	80000737          	lui	a4,0x80000
ffffffe000204c90:	00e6873b          	addw	a4,a3,a4
ffffffe000204c94:	0007071b          	sext.w	a4,a4
ffffffe000204c98:	08e7a023          	sw	a4,128(a5)
    virtio_blk_regs->QueueDescHigh = virt_to_phys((uint64_t)virtio_blk_ring.desc) >> 32;
ffffffe000204c9c:	0000c797          	auipc	a5,0xc
ffffffe000204ca0:	bb478793          	addi	a5,a5,-1100 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204ca4:	0087b783          	ld	a5,8(a5)
ffffffe000204ca8:	00078713          	mv	a4,a5
ffffffe000204cac:	04100793          	li	a5,65
ffffffe000204cb0:	01f79793          	slli	a5,a5,0x1f
ffffffe000204cb4:	00f707b3          	add	a5,a4,a5
ffffffe000204cb8:	0207d713          	srli	a4,a5,0x20
ffffffe000204cbc:	00008797          	auipc	a5,0x8
ffffffe000204cc0:	36c78793          	addi	a5,a5,876 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204cc4:	0007b783          	ld	a5,0(a5)
ffffffe000204cc8:	0007071b          	sext.w	a4,a4
ffffffe000204ccc:	08e7a223          	sw	a4,132(a5)
    virtio_blk_regs->QueueUsedLow = 0xffffffff & virt_to_phys((uint64_t)virtio_blk_ring.used);
ffffffe000204cd0:	0000c797          	auipc	a5,0xc
ffffffe000204cd4:	b8078793          	addi	a5,a5,-1152 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204cd8:	0187b783          	ld	a5,24(a5)
ffffffe000204cdc:	0007869b          	sext.w	a3,a5
ffffffe000204ce0:	00008797          	auipc	a5,0x8
ffffffe000204ce4:	34878793          	addi	a5,a5,840 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204ce8:	0007b783          	ld	a5,0(a5)
ffffffe000204cec:	80000737          	lui	a4,0x80000
ffffffe000204cf0:	00e6873b          	addw	a4,a3,a4
ffffffe000204cf4:	0007071b          	sext.w	a4,a4
ffffffe000204cf8:	0ae7a023          	sw	a4,160(a5)
    virtio_blk_regs->QueueUsedHigh = virt_to_phys((uint64_t)virtio_blk_ring.used) >> 32;
ffffffe000204cfc:	0000c797          	auipc	a5,0xc
ffffffe000204d00:	b5478793          	addi	a5,a5,-1196 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204d04:	0187b783          	ld	a5,24(a5)
ffffffe000204d08:	00078713          	mv	a4,a5
ffffffe000204d0c:	04100793          	li	a5,65
ffffffe000204d10:	01f79793          	slli	a5,a5,0x1f
ffffffe000204d14:	00f707b3          	add	a5,a4,a5
ffffffe000204d18:	0207d713          	srli	a4,a5,0x20
ffffffe000204d1c:	00008797          	auipc	a5,0x8
ffffffe000204d20:	30c78793          	addi	a5,a5,780 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204d24:	0007b783          	ld	a5,0(a5)
ffffffe000204d28:	0007071b          	sext.w	a4,a4
ffffffe000204d2c:	0ae7a223          	sw	a4,164(a5)
    memory_barrier();
ffffffe000204d30:	c21ff0ef          	jal	ffffffe000204950 <memory_barrier>
    virtio_blk_regs->QueueReady = 1;
ffffffe000204d34:	00008797          	auipc	a5,0x8
ffffffe000204d38:	2f478793          	addi	a5,a5,756 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204d3c:	0007b783          	ld	a5,0(a5)
ffffffe000204d40:	00100713          	li	a4,1
ffffffe000204d44:	04e7a223          	sw	a4,68(a5)
    memory_barrier();
ffffffe000204d48:	c09ff0ef          	jal	ffffffe000204950 <memory_barrier>
}
ffffffe000204d4c:	00000013          	nop
ffffffe000204d50:	03813083          	ld	ra,56(sp)
ffffffe000204d54:	03013403          	ld	s0,48(sp)
ffffffe000204d58:	04010113          	addi	sp,sp,64
ffffffe000204d5c:	00008067          	ret

ffffffe000204d60 <virtio_blk_config_init>:
void virtio_blk_config_init() {
ffffffe000204d60:	fe010113          	addi	sp,sp,-32
ffffffe000204d64:	00813c23          	sd	s0,24(sp)
ffffffe000204d68:	02010413          	addi	s0,sp,32
    volatile struct virtio_blk_config *config = (struct virtio_blk_config*)(&virtio_blk_regs->Config);
ffffffe000204d6c:	00008797          	auipc	a5,0x8
ffffffe000204d70:	2bc78793          	addi	a5,a5,700 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204d74:	0007b783          	ld	a5,0(a5)
ffffffe000204d78:	10078793          	addi	a5,a5,256
ffffffe000204d7c:	fef43423          	sd	a5,-24(s0)
    uint64_t capacity = ((uint64_t)config->capacity_hi << 32) | config->capacity_lo;
ffffffe000204d80:	fe843783          	ld	a5,-24(s0)
ffffffe000204d84:	0047a783          	lw	a5,4(a5)
ffffffe000204d88:	0007879b          	sext.w	a5,a5
ffffffe000204d8c:	02079793          	slli	a5,a5,0x20
ffffffe000204d90:	0207d793          	srli	a5,a5,0x20
ffffffe000204d94:	02079713          	slli	a4,a5,0x20
ffffffe000204d98:	fe843783          	ld	a5,-24(s0)
ffffffe000204d9c:	0007a783          	lw	a5,0(a5)
ffffffe000204da0:	0007879b          	sext.w	a5,a5
ffffffe000204da4:	02079793          	slli	a5,a5,0x20
ffffffe000204da8:	0207d793          	srli	a5,a5,0x20
ffffffe000204dac:	00f767b3          	or	a5,a4,a5
ffffffe000204db0:	fef43023          	sd	a5,-32(s0)
}
ffffffe000204db4:	00000013          	nop
ffffffe000204db8:	01813403          	ld	s0,24(sp)
ffffffe000204dbc:	02010113          	addi	sp,sp,32
ffffffe000204dc0:	00008067          	ret

ffffffe000204dc4 <virtio_blk_cmd>:
void virtio_blk_cmd(uint32_t type, uint32_t sector, void* buf) {
ffffffe000204dc4:	fe010113          	addi	sp,sp,-32
ffffffe000204dc8:	00113c23          	sd	ra,24(sp)
ffffffe000204dcc:	00813823          	sd	s0,16(sp)
ffffffe000204dd0:	02010413          	addi	s0,sp,32
ffffffe000204dd4:	00050793          	mv	a5,a0
ffffffe000204dd8:	00058713          	mv	a4,a1
ffffffe000204ddc:	fec43023          	sd	a2,-32(s0)
ffffffe000204de0:	fef42623          	sw	a5,-20(s0)
ffffffe000204de4:	00070793          	mv	a5,a4
ffffffe000204de8:	fef42423          	sw	a5,-24(s0)
	virtio_blk_req.type = type;
ffffffe000204dec:	0000c797          	auipc	a5,0xc
ffffffe000204df0:	a8478793          	addi	a5,a5,-1404 # ffffffe000210870 <virtio_blk_req>
ffffffe000204df4:	fec42703          	lw	a4,-20(s0)
ffffffe000204df8:	00e7a023          	sw	a4,0(a5)
    virtio_blk_req.sector = sector;
ffffffe000204dfc:	fe846703          	lwu	a4,-24(s0)
ffffffe000204e00:	0000c797          	auipc	a5,0xc
ffffffe000204e04:	a7078793          	addi	a5,a5,-1424 # ffffffe000210870 <virtio_blk_req>
ffffffe000204e08:	00e7b423          	sd	a4,8(a5)
    virtio_blk_ring.desc[0].addr = virt_to_phys((uint64_t)&virtio_blk_req);
ffffffe000204e0c:	0000c697          	auipc	a3,0xc
ffffffe000204e10:	a6468693          	addi	a3,a3,-1436 # ffffffe000210870 <virtio_blk_req>
ffffffe000204e14:	0000c797          	auipc	a5,0xc
ffffffe000204e18:	a3c78793          	addi	a5,a5,-1476 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204e1c:	0087b783          	ld	a5,8(a5)
ffffffe000204e20:	04100713          	li	a4,65
ffffffe000204e24:	01f71713          	slli	a4,a4,0x1f
ffffffe000204e28:	00e68733          	add	a4,a3,a4
ffffffe000204e2c:	00e7b023          	sd	a4,0(a5)
    virtio_blk_ring.desc[0].len = sizeof(struct virtio_blk_req);
ffffffe000204e30:	0000c797          	auipc	a5,0xc
ffffffe000204e34:	a2078793          	addi	a5,a5,-1504 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204e38:	0087b783          	ld	a5,8(a5)
ffffffe000204e3c:	01000713          	li	a4,16
ffffffe000204e40:	00e7a423          	sw	a4,8(a5)
    virtio_blk_ring.desc[0].flags = VIRTQ_DESC_F_NEXT;
ffffffe000204e44:	0000c797          	auipc	a5,0xc
ffffffe000204e48:	a0c78793          	addi	a5,a5,-1524 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204e4c:	0087b783          	ld	a5,8(a5)
ffffffe000204e50:	00100713          	li	a4,1
ffffffe000204e54:	00e79623          	sh	a4,12(a5)
    virtio_blk_ring.desc[0].next = 1;
ffffffe000204e58:	0000c797          	auipc	a5,0xc
ffffffe000204e5c:	9f878793          	addi	a5,a5,-1544 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204e60:	0087b783          	ld	a5,8(a5)
ffffffe000204e64:	00100713          	li	a4,1
ffffffe000204e68:	00e79723          	sh	a4,14(a5)
    virtio_blk_ring.desc[1].addr = virt_to_phys((uint64_t)buf);
ffffffe000204e6c:	fe043683          	ld	a3,-32(s0)
ffffffe000204e70:	0000c797          	auipc	a5,0xc
ffffffe000204e74:	9e078793          	addi	a5,a5,-1568 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204e78:	0087b783          	ld	a5,8(a5)
ffffffe000204e7c:	01078793          	addi	a5,a5,16
ffffffe000204e80:	04100713          	li	a4,65
ffffffe000204e84:	01f71713          	slli	a4,a4,0x1f
ffffffe000204e88:	00e68733          	add	a4,a3,a4
ffffffe000204e8c:	00e7b023          	sd	a4,0(a5)
    virtio_blk_ring.desc[1].len = VIRTIO_BLK_SECTOR_SIZE;
ffffffe000204e90:	0000c797          	auipc	a5,0xc
ffffffe000204e94:	9c078793          	addi	a5,a5,-1600 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204e98:	0087b783          	ld	a5,8(a5)
ffffffe000204e9c:	01078793          	addi	a5,a5,16
ffffffe000204ea0:	20000713          	li	a4,512
ffffffe000204ea4:	00e7a423          	sw	a4,8(a5)
    if (type == VIRTIO_BLK_T_IN) {
ffffffe000204ea8:	fec42783          	lw	a5,-20(s0)
ffffffe000204eac:	0007879b          	sext.w	a5,a5
ffffffe000204eb0:	02079063          	bnez	a5,ffffffe000204ed0 <virtio_blk_cmd+0x10c>
        virtio_blk_ring.desc[1].flags = VIRTQ_DESC_F_WRITE | VIRTQ_DESC_F_NEXT; 
ffffffe000204eb4:	0000c797          	auipc	a5,0xc
ffffffe000204eb8:	99c78793          	addi	a5,a5,-1636 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204ebc:	0087b783          	ld	a5,8(a5)
ffffffe000204ec0:	01078793          	addi	a5,a5,16
ffffffe000204ec4:	00300713          	li	a4,3
ffffffe000204ec8:	00e79623          	sh	a4,12(a5)
ffffffe000204ecc:	01c0006f          	j	ffffffe000204ee8 <virtio_blk_cmd+0x124>
        virtio_blk_ring.desc[1].flags = VIRTQ_DESC_F_NEXT;
ffffffe000204ed0:	0000c797          	auipc	a5,0xc
ffffffe000204ed4:	98078793          	addi	a5,a5,-1664 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204ed8:	0087b783          	ld	a5,8(a5)
ffffffe000204edc:	01078793          	addi	a5,a5,16
ffffffe000204ee0:	00100713          	li	a4,1
ffffffe000204ee4:	00e79623          	sh	a4,12(a5)
    virtio_blk_ring.desc[1].next = 2;
ffffffe000204ee8:	0000c797          	auipc	a5,0xc
ffffffe000204eec:	96878793          	addi	a5,a5,-1688 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204ef0:	0087b783          	ld	a5,8(a5)
ffffffe000204ef4:	01078793          	addi	a5,a5,16
ffffffe000204ef8:	00200713          	li	a4,2
ffffffe000204efc:	00e79723          	sh	a4,14(a5)
    virtio_blk_ring.desc[2].addr = virt_to_phys((uint64_t)&virtio_blk_status);
ffffffe000204f00:	00008697          	auipc	a3,0x8
ffffffe000204f04:	13868693          	addi	a3,a3,312 # ffffffe00020d038 <virtio_blk_status>
ffffffe000204f08:	0000c797          	auipc	a5,0xc
ffffffe000204f0c:	94878793          	addi	a5,a5,-1720 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204f10:	0087b783          	ld	a5,8(a5)
ffffffe000204f14:	02078793          	addi	a5,a5,32
ffffffe000204f18:	04100713          	li	a4,65
ffffffe000204f1c:	01f71713          	slli	a4,a4,0x1f
ffffffe000204f20:	00e68733          	add	a4,a3,a4
ffffffe000204f24:	00e7b023          	sd	a4,0(a5)
    virtio_blk_ring.desc[2].len = sizeof(virtio_blk_status);
ffffffe000204f28:	0000c797          	auipc	a5,0xc
ffffffe000204f2c:	92878793          	addi	a5,a5,-1752 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204f30:	0087b783          	ld	a5,8(a5)
ffffffe000204f34:	02078793          	addi	a5,a5,32
ffffffe000204f38:	00100713          	li	a4,1
ffffffe000204f3c:	00e7a423          	sw	a4,8(a5)
    virtio_blk_ring.desc[2].flags = VIRTQ_DESC_F_WRITE;
ffffffe000204f40:	0000c797          	auipc	a5,0xc
ffffffe000204f44:	91078793          	addi	a5,a5,-1776 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204f48:	0087b783          	ld	a5,8(a5)
ffffffe000204f4c:	02078793          	addi	a5,a5,32
ffffffe000204f50:	00200713          	li	a4,2
ffffffe000204f54:	00e79623          	sh	a4,12(a5)
    virtio_blk_regs->Status |= DEVICE_DRIVER_OK;
ffffffe000204f58:	00008797          	auipc	a5,0x8
ffffffe000204f5c:	0d078793          	addi	a5,a5,208 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204f60:	0007b783          	ld	a5,0(a5)
ffffffe000204f64:	0707a783          	lw	a5,112(a5)
ffffffe000204f68:	0007871b          	sext.w	a4,a5
ffffffe000204f6c:	00008797          	auipc	a5,0x8
ffffffe000204f70:	0bc78793          	addi	a5,a5,188 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204f74:	0007b783          	ld	a5,0(a5)
ffffffe000204f78:	00476713          	ori	a4,a4,4
ffffffe000204f7c:	0007071b          	sext.w	a4,a4
ffffffe000204f80:	06e7a823          	sw	a4,112(a5)
    virtio_blk_ring.avail->ring[(virtio_blk_ring.avail->idx + 1) % VIRTIO_QUEUE_SIZE] = 0;
ffffffe000204f84:	0000c797          	auipc	a5,0xc
ffffffe000204f88:	8cc78793          	addi	a5,a5,-1844 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204f8c:	0107b683          	ld	a3,16(a5)
ffffffe000204f90:	0000c797          	auipc	a5,0xc
ffffffe000204f94:	8c078793          	addi	a5,a5,-1856 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204f98:	0107b783          	ld	a5,16(a5)
ffffffe000204f9c:	0027d783          	lhu	a5,2(a5)
ffffffe000204fa0:	0007879b          	sext.w	a5,a5
ffffffe000204fa4:	0017879b          	addiw	a5,a5,1
ffffffe000204fa8:	0007879b          	sext.w	a5,a5
ffffffe000204fac:	00078713          	mv	a4,a5
ffffffe000204fb0:	41f7579b          	sraiw	a5,a4,0x1f
ffffffe000204fb4:	01c7d79b          	srliw	a5,a5,0x1c
ffffffe000204fb8:	00f7073b          	addw	a4,a4,a5
ffffffe000204fbc:	00f77713          	andi	a4,a4,15
ffffffe000204fc0:	40f707bb          	subw	a5,a4,a5
ffffffe000204fc4:	0007879b          	sext.w	a5,a5
ffffffe000204fc8:	00179793          	slli	a5,a5,0x1
ffffffe000204fcc:	00f687b3          	add	a5,a3,a5
ffffffe000204fd0:	00079223          	sh	zero,4(a5)
    virtio_blk_ring.avail->idx += 1;
ffffffe000204fd4:	0000c797          	auipc	a5,0xc
ffffffe000204fd8:	87c78793          	addi	a5,a5,-1924 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204fdc:	0107b783          	ld	a5,16(a5)
ffffffe000204fe0:	0027d703          	lhu	a4,2(a5)
ffffffe000204fe4:	0000c797          	auipc	a5,0xc
ffffffe000204fe8:	86c78793          	addi	a5,a5,-1940 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204fec:	0107b783          	ld	a5,16(a5)
ffffffe000204ff0:	0017071b          	addiw	a4,a4,1 # ffffffff80000001 <VM_END+0x80000001>
ffffffe000204ff4:	03071713          	slli	a4,a4,0x30
ffffffe000204ff8:	03075713          	srli	a4,a4,0x30
ffffffe000204ffc:	00e79123          	sh	a4,2(a5)
    virtio_blk_regs->QueueNotify = 0;
ffffffe000205000:	00008797          	auipc	a5,0x8
ffffffe000205004:	02878793          	addi	a5,a5,40 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000205008:	0007b783          	ld	a5,0(a5)
ffffffe00020500c:	0407a823          	sw	zero,80(a5)
    memory_barrier();
ffffffe000205010:	941ff0ef          	jal	ffffffe000204950 <memory_barrier>
}
ffffffe000205014:	00000013          	nop
ffffffe000205018:	01813083          	ld	ra,24(sp)
ffffffe00020501c:	01013403          	ld	s0,16(sp)
ffffffe000205020:	02010113          	addi	sp,sp,32
ffffffe000205024:	00008067          	ret

ffffffe000205028 <virtio_blk_read_sector>:
void virtio_blk_read_sector(uint64_t sector, void *buf) {
ffffffe000205028:	fd010113          	addi	sp,sp,-48
ffffffe00020502c:	02113423          	sd	ra,40(sp)
ffffffe000205030:	02813023          	sd	s0,32(sp)
ffffffe000205034:	03010413          	addi	s0,sp,48
ffffffe000205038:	fca43c23          	sd	a0,-40(s0)
ffffffe00020503c:	fcb43823          	sd	a1,-48(s0)
    uint64_t original_idx = virtio_blk_ring.used->idx;
ffffffe000205040:	0000c797          	auipc	a5,0xc
ffffffe000205044:	81078793          	addi	a5,a5,-2032 # ffffffe000210850 <virtio_blk_ring>
ffffffe000205048:	0187b783          	ld	a5,24(a5)
ffffffe00020504c:	0027d783          	lhu	a5,2(a5)
ffffffe000205050:	fef43423          	sd	a5,-24(s0)
    virtio_blk_cmd(VIRTIO_BLK_T_IN, sector, buf);
ffffffe000205054:	fd843783          	ld	a5,-40(s0)
ffffffe000205058:	0007879b          	sext.w	a5,a5
ffffffe00020505c:	fd043603          	ld	a2,-48(s0)
ffffffe000205060:	00078593          	mv	a1,a5
ffffffe000205064:	00000513          	li	a0,0
ffffffe000205068:	d5dff0ef          	jal	ffffffe000204dc4 <virtio_blk_cmd>
        if (virtio_blk_ring.used->idx != original_idx) {
ffffffe00020506c:	0000b797          	auipc	a5,0xb
ffffffe000205070:	7e478793          	addi	a5,a5,2020 # ffffffe000210850 <virtio_blk_ring>
ffffffe000205074:	0187b783          	ld	a5,24(a5)
ffffffe000205078:	0027d783          	lhu	a5,2(a5)
ffffffe00020507c:	00078713          	mv	a4,a5
ffffffe000205080:	fe843783          	ld	a5,-24(s0)
ffffffe000205084:	00e79463          	bne	a5,a4,ffffffe00020508c <virtio_blk_read_sector+0x64>
ffffffe000205088:	fe5ff06f          	j	ffffffe00020506c <virtio_blk_read_sector+0x44>
            break;
ffffffe00020508c:	00000013          	nop
}
ffffffe000205090:	00000013          	nop
ffffffe000205094:	02813083          	ld	ra,40(sp)
ffffffe000205098:	02013403          	ld	s0,32(sp)
ffffffe00020509c:	03010113          	addi	sp,sp,48
ffffffe0002050a0:	00008067          	ret

ffffffe0002050a4 <virtio_blk_write_sector>:
void virtio_blk_write_sector(uint64_t sector, const void *buf) {
ffffffe0002050a4:	fd010113          	addi	sp,sp,-48
ffffffe0002050a8:	02113423          	sd	ra,40(sp)
ffffffe0002050ac:	02813023          	sd	s0,32(sp)
ffffffe0002050b0:	03010413          	addi	s0,sp,48
ffffffe0002050b4:	fca43c23          	sd	a0,-40(s0)
ffffffe0002050b8:	fcb43823          	sd	a1,-48(s0)
    uint64_t original_idx = virtio_blk_ring.used->idx;
ffffffe0002050bc:	0000b797          	auipc	a5,0xb
ffffffe0002050c0:	79478793          	addi	a5,a5,1940 # ffffffe000210850 <virtio_blk_ring>
ffffffe0002050c4:	0187b783          	ld	a5,24(a5)
ffffffe0002050c8:	0027d783          	lhu	a5,2(a5)
ffffffe0002050cc:	fef43423          	sd	a5,-24(s0)
    virtio_blk_cmd(VIRTIO_BLK_T_OUT, sector, (void*)buf);
ffffffe0002050d0:	fd843783          	ld	a5,-40(s0)
ffffffe0002050d4:	0007879b          	sext.w	a5,a5
ffffffe0002050d8:	fd043603          	ld	a2,-48(s0)
ffffffe0002050dc:	00078593          	mv	a1,a5
ffffffe0002050e0:	00100513          	li	a0,1
ffffffe0002050e4:	ce1ff0ef          	jal	ffffffe000204dc4 <virtio_blk_cmd>
        if (virtio_blk_ring.used->idx != original_idx) {
ffffffe0002050e8:	0000b797          	auipc	a5,0xb
ffffffe0002050ec:	76878793          	addi	a5,a5,1896 # ffffffe000210850 <virtio_blk_ring>
ffffffe0002050f0:	0187b783          	ld	a5,24(a5)
ffffffe0002050f4:	0027d783          	lhu	a5,2(a5)
ffffffe0002050f8:	00078713          	mv	a4,a5
ffffffe0002050fc:	fe843783          	ld	a5,-24(s0)
ffffffe000205100:	00e79463          	bne	a5,a4,ffffffe000205108 <virtio_blk_write_sector+0x64>
ffffffe000205104:	fe5ff06f          	j	ffffffe0002050e8 <virtio_blk_write_sector+0x44>
            break;
ffffffe000205108:	00000013          	nop
}
ffffffe00020510c:	00000013          	nop
ffffffe000205110:	02813083          	ld	ra,40(sp)
ffffffe000205114:	02013403          	ld	s0,32(sp)
ffffffe000205118:	03010113          	addi	sp,sp,48
ffffffe00020511c:	00008067          	ret

ffffffe000205120 <virtio_blk_init>:
void virtio_blk_init() {
ffffffe000205120:	de010113          	addi	sp,sp,-544
ffffffe000205124:	20113c23          	sd	ra,536(sp)
ffffffe000205128:	20813823          	sd	s0,528(sp)
ffffffe00020512c:	22010413          	addi	s0,sp,544
    virtio_blk_driver_init();
ffffffe000205130:	871ff0ef          	jal	ffffffe0002049a0 <virtio_blk_driver_init>
    virtio_blk_feature_init();
ffffffe000205134:	8fdff0ef          	jal	ffffffe000204a30 <virtio_blk_feature_init>
    virtio_blk_config_init();
ffffffe000205138:	c29ff0ef          	jal	ffffffe000204d60 <virtio_blk_config_init>
    virtio_blk_queue_init();
ffffffe00020513c:	9b9ff0ef          	jal	ffffffe000204af4 <virtio_blk_queue_init>
    virtio_blk_read_sector(0, buf);
ffffffe000205140:	df040793          	addi	a5,s0,-528
ffffffe000205144:	00078593          	mv	a1,a5
ffffffe000205148:	00000513          	li	a0,0
ffffffe00020514c:	eddff0ef          	jal	ffffffe000205028 <virtio_blk_read_sector>
    boot_signature[0] = buf[510];
ffffffe000205150:	fee44783          	lbu	a5,-18(s0)
ffffffe000205154:	def40423          	sb	a5,-536(s0)
    boot_signature[1] = buf[511];
ffffffe000205158:	fef44783          	lbu	a5,-17(s0)
ffffffe00020515c:	def404a3          	sb	a5,-535(s0)
    if (boot_signature[0] != 0x55 || boot_signature[1] != 0xaa) {
ffffffe000205160:	de844783          	lbu	a5,-536(s0)
ffffffe000205164:	00078713          	mv	a4,a5
ffffffe000205168:	05500793          	li	a5,85
ffffffe00020516c:	00f71a63          	bne	a4,a5,ffffffe000205180 <virtio_blk_init+0x60>
ffffffe000205170:	de944783          	lbu	a5,-535(s0)
ffffffe000205174:	00078713          	mv	a4,a5
ffffffe000205178:	0aa00793          	li	a5,170
ffffffe00020517c:	00f70c63          	beq	a4,a5,ffffffe000205194 <virtio_blk_init+0x74>
        printk("[S] mbr boot signature not found!\n");
ffffffe000205180:	00001517          	auipc	a0,0x1
ffffffe000205184:	43050513          	addi	a0,a0,1072 # ffffffe0002065b0 <lowerxdigits.0+0xa8>
ffffffe000205188:	881fe0ef          	jal	ffffffe000203a08 <printk>
	while (1) { }
ffffffe00020518c:	00000013          	nop
ffffffe000205190:	ffdff06f          	j	ffffffe00020518c <virtio_blk_init+0x6c>
    printk("...virtio_blk_init done!\n");
ffffffe000205194:	00001517          	auipc	a0,0x1
ffffffe000205198:	44450513          	addi	a0,a0,1092 # ffffffe0002065d8 <lowerxdigits.0+0xd0>
ffffffe00020519c:	86dfe0ef          	jal	ffffffe000203a08 <printk>
}
ffffffe0002051a0:	00000013          	nop
ffffffe0002051a4:	21813083          	ld	ra,536(sp)
ffffffe0002051a8:	21013403          	ld	s0,528(sp)
ffffffe0002051ac:	22010113          	addi	sp,sp,544
ffffffe0002051b0:	00008067          	ret

ffffffe0002051b4 <virtio_dev_test>:
int virtio_dev_test(uint64_t virtio_addr) {
ffffffe0002051b4:	fd010113          	addi	sp,sp,-48
ffffffe0002051b8:	02113423          	sd	ra,40(sp)
ffffffe0002051bc:	02813023          	sd	s0,32(sp)
ffffffe0002051c0:	03010413          	addi	s0,sp,48
ffffffe0002051c4:	fca43c23          	sd	a0,-40(s0)
    void *virtio_space = (char*)(virtio_addr);
ffffffe0002051c8:	fd843783          	ld	a5,-40(s0)
ffffffe0002051cc:	fef43423          	sd	a5,-24(s0)
    struct virtio_regs *virtio_header = virtio_space;
ffffffe0002051d0:	fe843783          	ld	a5,-24(s0)
ffffffe0002051d4:	fef43023          	sd	a5,-32(s0)
    if (in32(&virtio_header->DeviceID) == ID_VIRTIO_BLK) {
ffffffe0002051d8:	fe043783          	ld	a5,-32(s0)
ffffffe0002051dc:	00878793          	addi	a5,a5,8
ffffffe0002051e0:	00078513          	mv	a0,a5
ffffffe0002051e4:	f3cff0ef          	jal	ffffffe000204920 <in32>
ffffffe0002051e8:	00050793          	mv	a5,a0
ffffffe0002051ec:	0007879b          	sext.w	a5,a5
ffffffe0002051f0:	00078713          	mv	a4,a5
ffffffe0002051f4:	00200793          	li	a5,2
ffffffe0002051f8:	00f71a63          	bne	a4,a5,ffffffe00020520c <virtio_dev_test+0x58>
        virtio_blk_regs = virtio_space;
ffffffe0002051fc:	00008797          	auipc	a5,0x8
ffffffe000205200:	e2c78793          	addi	a5,a5,-468 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000205204:	fe843703          	ld	a4,-24(s0)
ffffffe000205208:	00e7b023          	sd	a4,0(a5)
    return 0;
ffffffe00020520c:	00000793          	li	a5,0
}
ffffffe000205210:	00078513          	mv	a0,a5
ffffffe000205214:	02813083          	ld	ra,40(sp)
ffffffe000205218:	02013403          	ld	s0,32(sp)
ffffffe00020521c:	03010113          	addi	sp,sp,48
ffffffe000205220:	00008067          	ret

ffffffe000205224 <virtio_dev_init>:
void virtio_dev_init() {
ffffffe000205224:	fe010113          	addi	sp,sp,-32
ffffffe000205228:	00113c23          	sd	ra,24(sp)
ffffffe00020522c:	00813823          	sd	s0,16(sp)
ffffffe000205230:	02010413          	addi	s0,sp,32
    for (int i = 0; i < VIRTIO_COUNT; i++) {
ffffffe000205234:	fe042623          	sw	zero,-20(s0)
ffffffe000205238:	0480006f          	j	ffffffe000205280 <virtio_dev_init+0x5c>
        uint64_t addr = VIRTIO_START + i * VIRTIO_SIZE;
ffffffe00020523c:	fec42783          	lw	a5,-20(s0)
ffffffe000205240:	00078713          	mv	a4,a5
ffffffe000205244:	000107b7          	lui	a5,0x10
ffffffe000205248:	0017879b          	addiw	a5,a5,1 # 10001 <PGSIZE+0xf001>
ffffffe00020524c:	00f707bb          	addw	a5,a4,a5
ffffffe000205250:	0007879b          	sext.w	a5,a5
ffffffe000205254:	00c7979b          	slliw	a5,a5,0xc
ffffffe000205258:	0007879b          	sext.w	a5,a5
ffffffe00020525c:	fef43023          	sd	a5,-32(s0)
        virtio_dev_test(io_to_virt(addr));
ffffffe000205260:	fe043503          	ld	a0,-32(s0)
ffffffe000205264:	f0cff0ef          	jal	ffffffe000204970 <io_to_virt>
ffffffe000205268:	00050793          	mv	a5,a0
ffffffe00020526c:	00078513          	mv	a0,a5
ffffffe000205270:	f45ff0ef          	jal	ffffffe0002051b4 <virtio_dev_test>
    for (int i = 0; i < VIRTIO_COUNT; i++) {
ffffffe000205274:	fec42783          	lw	a5,-20(s0)
ffffffe000205278:	0017879b          	addiw	a5,a5,1
ffffffe00020527c:	fef42623          	sw	a5,-20(s0)
ffffffe000205280:	fec42783          	lw	a5,-20(s0)
ffffffe000205284:	0007871b          	sext.w	a4,a5
ffffffe000205288:	00700793          	li	a5,7
ffffffe00020528c:	fae7d8e3          	bge	a5,a4,ffffffe00020523c <virtio_dev_init+0x18>
    if (virtio_blk_regs) {
ffffffe000205290:	00008797          	auipc	a5,0x8
ffffffe000205294:	d9878793          	addi	a5,a5,-616 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000205298:	0007b783          	ld	a5,0(a5)
ffffffe00020529c:	00078463          	beqz	a5,ffffffe0002052a4 <virtio_dev_init+0x80>
        virtio_blk_init();
ffffffe0002052a0:	e81ff0ef          	jal	ffffffe000205120 <virtio_blk_init>
}
ffffffe0002052a4:	00000013          	nop
ffffffe0002052a8:	01813083          	ld	ra,24(sp)
ffffffe0002052ac:	01013403          	ld	s0,16(sp)
ffffffe0002052b0:	02010113          	addi	sp,sp,32
ffffffe0002052b4:	00008067          	ret

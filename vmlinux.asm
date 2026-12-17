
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
ffffffe000200008:	5f8020ef          	jal	ffffffe000202600 <setup_vm>
    call relocate
ffffffe00020000c:	04c000ef          	jal	ffffffe000200058 <relocate>

    # Initialize physical memory and threads
    call mm_init
ffffffe000200010:	2cd000ef          	jal	ffffffe000200adc <mm_init>
    call setup_vm_final
ffffffe000200014:	698020ef          	jal	ffffffe0002026ac <setup_vm_final>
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
ffffffe00020004c:	56d010ef          	jal	ffffffe000201db8 <sbi_set_timer>
    #csrr t1, sstatus
    #or t1, t1, t0
    #csrw sstatus, t1
 
    # jump to start_kernel
    call start_kernel
ffffffe000200050:	23d020ef          	jal	ffffffe000202a8c <start_kernel>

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
ffffffe000200250:	184020ef          	jal	ffffffe0002023d4 <trap_handler>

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
ffffffe00020035c:	25d010ef          	jal	ffffffe000201db8 <sbi_set_timer>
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
ffffffe0002004d4:	604030ef          	jal	ffffffe000203ad8 <memset>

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
ffffffe0002005b4:	404030ef          	jal	ffffffe0002039b8 <printk>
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
ffffffe000200af8:	6c1020ef          	jal	ffffffe0002039b8 <printk>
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
ffffffe000200dac:	40d020ef          	jal	ffffffe0002039b8 <printk>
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
ffffffe000200e10:	3a9020ef          	jal	ffffffe0002039b8 <printk>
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
ffffffe000200e48:	3f1020ef          	jal	ffffffe000203a38 <srand>
    file_init();
ffffffe000200e4c:	318030ef          	jal	ffffffe000204164 <file_init>
    idle = (struct task_struct *) kalloc();
ffffffe000200e50:	bb5ff0ef          	jal	ffffffe000200a04 <kalloc>
ffffffe000200e54:	00050713          	mv	a4,a0
ffffffe000200e58:	0000c797          	auipc	a5,0xc
ffffffe000200e5c:	1b078793          	addi	a5,a5,432 # ffffffe00020d008 <idle>
ffffffe000200e60:	00e7b023          	sd	a4,0(a5)
    if (idle == 0) {
ffffffe000200e64:	0000c797          	auipc	a5,0xc
ffffffe000200e68:	1a478793          	addi	a5,a5,420 # ffffffe00020d008 <idle>
ffffffe000200e6c:	0007b783          	ld	a5,0(a5)
ffffffe000200e70:	00079a63          	bnez	a5,ffffffe000200e84 <task_init+0x54>
        printk("task_init: failed to allocate idle task\n");
ffffffe000200e74:	00005517          	auipc	a0,0x5
ffffffe000200e78:	21450513          	addi	a0,a0,532 # ffffffe000206088 <_srodata+0x88>
ffffffe000200e7c:	33d020ef          	jal	ffffffe0002039b8 <printk>
        return;
ffffffe000200e80:	5200006f          	j	ffffffe0002013a0 <task_init+0x570>
    }
    idle->state = TASK_RUNNING;
ffffffe000200e84:	0000c797          	auipc	a5,0xc
ffffffe000200e88:	18478793          	addi	a5,a5,388 # ffffffe00020d008 <idle>
ffffffe000200e8c:	0007b783          	ld	a5,0(a5)
ffffffe000200e90:	0007b023          	sd	zero,0(a5)
    idle->counter = 0;
ffffffe000200e94:	0000c797          	auipc	a5,0xc
ffffffe000200e98:	17478793          	addi	a5,a5,372 # ffffffe00020d008 <idle>
ffffffe000200e9c:	0007b783          	ld	a5,0(a5)
ffffffe000200ea0:	0007b423          	sd	zero,8(a5)
    idle->priority = 0;
ffffffe000200ea4:	0000c797          	auipc	a5,0xc
ffffffe000200ea8:	16478793          	addi	a5,a5,356 # ffffffe00020d008 <idle>
ffffffe000200eac:	0007b783          	ld	a5,0(a5)
ffffffe000200eb0:	0007b823          	sd	zero,16(a5)
    idle->pid = 0;
ffffffe000200eb4:	0000c797          	auipc	a5,0xc
ffffffe000200eb8:	15478793          	addi	a5,a5,340 # ffffffe00020d008 <idle>
ffffffe000200ebc:	0007b783          	ld	a5,0(a5)
ffffffe000200ec0:	0007bc23          	sd	zero,24(a5)
    idle->pgd = swapper_pg_dir;
ffffffe000200ec4:	0000c797          	auipc	a5,0xc
ffffffe000200ec8:	14478793          	addi	a5,a5,324 # ffffffe00020d008 <idle>
ffffffe000200ecc:	0007b783          	ld	a5,0(a5)
ffffffe000200ed0:	0000e717          	auipc	a4,0xe
ffffffe000200ed4:	13070713          	addi	a4,a4,304 # ffffffe00020f000 <swapper_pg_dir>
ffffffe000200ed8:	0ae7b423          	sd	a4,168(a5)

    current = idle;
ffffffe000200edc:	0000c797          	auipc	a5,0xc
ffffffe000200ee0:	12c78793          	addi	a5,a5,300 # ffffffe00020d008 <idle>
ffffffe000200ee4:	0007b703          	ld	a4,0(a5)
ffffffe000200ee8:	0000c797          	auipc	a5,0xc
ffffffe000200eec:	12878793          	addi	a5,a5,296 # ffffffe00020d010 <current>
ffffffe000200ef0:	00e7b023          	sd	a4,0(a5)
    task[0] = idle;	
ffffffe000200ef4:	0000c797          	auipc	a5,0xc
ffffffe000200ef8:	11478793          	addi	a5,a5,276 # ffffffe00020d008 <idle>
ffffffe000200efc:	0007b703          	ld	a4,0(a5)
ffffffe000200f00:	0000c797          	auipc	a5,0xc
ffffffe000200f04:	15078793          	addi	a5,a5,336 # ffffffe00020d050 <task>
ffffffe000200f08:	00e7b023          	sd	a4,0(a5)

    //_sramdisk now points to the ELF file, rather than a raw executable.
    Elf64_Ehdr *ehdr = (Elf64_Ehdr *)_sramdisk;
ffffffe000200f0c:	00008797          	auipc	a5,0x8
ffffffe000200f10:	0f478793          	addi	a5,a5,244 # ffffffe000209000 <_sramdisk>
ffffffe000200f14:	fcf43423          	sd	a5,-56(s0)
    Elf64_Phdr *phdrs =
	(Elf64_Phdr *)(_sramdisk + ehdr->e_phoff);
ffffffe000200f18:	fc843783          	ld	a5,-56(s0)
ffffffe000200f1c:	0207b703          	ld	a4,32(a5)
    Elf64_Phdr *phdrs =
ffffffe000200f20:	00008797          	auipc	a5,0x8
ffffffe000200f24:	0e078793          	addi	a5,a5,224 # ffffffe000209000 <_sramdisk>
ffffffe000200f28:	00f707b3          	add	a5,a4,a5
ffffffe000200f2c:	fcf43023          	sd	a5,-64(s0)

    nr_tasks = 2;
ffffffe000200f30:	0000c797          	auipc	a5,0xc
ffffffe000200f34:	0e878793          	addi	a5,a5,232 # ffffffe00020d018 <nr_tasks>
ffffffe000200f38:	00200713          	li	a4,2
ffffffe000200f3c:	00e7b023          	sd	a4,0(a5)
    for (int i = 1; i < nr_tasks; i++) {
ffffffe000200f40:	00100793          	li	a5,1
ffffffe000200f44:	fcf42e23          	sw	a5,-36(s0)
ffffffe000200f48:	4380006f          	j	ffffffe000201380 <task_init+0x550>
         task[i] = (struct task_struct *)kalloc();
ffffffe000200f4c:	ab9ff0ef          	jal	ffffffe000200a04 <kalloc>
ffffffe000200f50:	00050693          	mv	a3,a0
ffffffe000200f54:	0000c717          	auipc	a4,0xc
ffffffe000200f58:	0fc70713          	addi	a4,a4,252 # ffffffe00020d050 <task>
ffffffe000200f5c:	fdc42783          	lw	a5,-36(s0)
ffffffe000200f60:	00379793          	slli	a5,a5,0x3
ffffffe000200f64:	00f707b3          	add	a5,a4,a5
ffffffe000200f68:	00d7b023          	sd	a3,0(a5)
         if (task[i] == 0) {
ffffffe000200f6c:	0000c717          	auipc	a4,0xc
ffffffe000200f70:	0e470713          	addi	a4,a4,228 # ffffffe00020d050 <task>
ffffffe000200f74:	fdc42783          	lw	a5,-36(s0)
ffffffe000200f78:	00379793          	slli	a5,a5,0x3
ffffffe000200f7c:	00f707b3          	add	a5,a4,a5
ffffffe000200f80:	0007b783          	ld	a5,0(a5)
ffffffe000200f84:	00079a63          	bnez	a5,ffffffe000200f98 <task_init+0x168>
            printk("task_init: failed to allocate task\n");
ffffffe000200f88:	00005517          	auipc	a0,0x5
ffffffe000200f8c:	13050513          	addi	a0,a0,304 # ffffffe0002060b8 <_srodata+0xb8>
ffffffe000200f90:	229020ef          	jal	ffffffe0002039b8 <printk>
            return;
ffffffe000200f94:	40c0006f          	j	ffffffe0002013a0 <task_init+0x570>
         }

        task[i]->mm.mmap = NULL;
ffffffe000200f98:	0000c717          	auipc	a4,0xc
ffffffe000200f9c:	0b870713          	addi	a4,a4,184 # ffffffe00020d050 <task>
ffffffe000200fa0:	fdc42783          	lw	a5,-36(s0)
ffffffe000200fa4:	00379793          	slli	a5,a5,0x3
ffffffe000200fa8:	00f707b3          	add	a5,a4,a5
ffffffe000200fac:	0007b783          	ld	a5,0(a5)
ffffffe000200fb0:	0a07b823          	sd	zero,176(a5)
	task[i]->pgd = (uint64_t *)alloc_page();
ffffffe000200fb4:	0000c717          	auipc	a4,0xc
ffffffe000200fb8:	09c70713          	addi	a4,a4,156 # ffffffe00020d050 <task>
ffffffe000200fbc:	fdc42783          	lw	a5,-36(s0)
ffffffe000200fc0:	00379793          	slli	a5,a5,0x3
ffffffe000200fc4:	00f707b3          	add	a5,a4,a5
ffffffe000200fc8:	0007b483          	ld	s1,0(a5)
ffffffe000200fcc:	9c5ff0ef          	jal	ffffffe000200990 <alloc_page>
ffffffe000200fd0:	00050793          	mv	a5,a0
ffffffe000200fd4:	0af4b423          	sd	a5,168(s1)

	if (task[i]->pgd == NULL) {
ffffffe000200fd8:	0000c717          	auipc	a4,0xc
ffffffe000200fdc:	07870713          	addi	a4,a4,120 # ffffffe00020d050 <task>
ffffffe000200fe0:	fdc42783          	lw	a5,-36(s0)
ffffffe000200fe4:	00379793          	slli	a5,a5,0x3
ffffffe000200fe8:	00f707b3          	add	a5,a4,a5
ffffffe000200fec:	0007b783          	ld	a5,0(a5)
ffffffe000200ff0:	0a87b783          	ld	a5,168(a5)
ffffffe000200ff4:	02079063          	bnez	a5,ffffffe000201014 <task_init+0x1e4>
    		printk("alloc_page failed for task %d\n", i);
ffffffe000200ff8:	fdc42783          	lw	a5,-36(s0)
ffffffe000200ffc:	00078593          	mv	a1,a5
ffffffe000201000:	00005517          	auipc	a0,0x5
ffffffe000201004:	0e050513          	addi	a0,a0,224 # ffffffe0002060e0 <_srodata+0xe0>
ffffffe000201008:	1b1020ef          	jal	ffffffe0002039b8 <printk>
    		while (1) { }
ffffffe00020100c:	00000013          	nop
ffffffe000201010:	ffdff06f          	j	ffffffe00020100c <task_init+0x1dc>
	}

	printk("copy pgd: dst=%lx src=%lx len=%lx\n",
       		(uint64_t)task[i]->pgd,
ffffffe000201014:	0000c717          	auipc	a4,0xc
ffffffe000201018:	03c70713          	addi	a4,a4,60 # ffffffe00020d050 <task>
ffffffe00020101c:	fdc42783          	lw	a5,-36(s0)
ffffffe000201020:	00379793          	slli	a5,a5,0x3
ffffffe000201024:	00f707b3          	add	a5,a4,a5
ffffffe000201028:	0007b783          	ld	a5,0(a5)
ffffffe00020102c:	0a87b783          	ld	a5,168(a5)
	printk("copy pgd: dst=%lx src=%lx len=%lx\n",
ffffffe000201030:	00078713          	mv	a4,a5
ffffffe000201034:	0000e797          	auipc	a5,0xe
ffffffe000201038:	fcc78793          	addi	a5,a5,-52 # ffffffe00020f000 <swapper_pg_dir>
ffffffe00020103c:	000016b7          	lui	a3,0x1
ffffffe000201040:	00078613          	mv	a2,a5
ffffffe000201044:	00070593          	mv	a1,a4
ffffffe000201048:	00005517          	auipc	a0,0x5
ffffffe00020104c:	0b850513          	addi	a0,a0,184 # ffffffe000206100 <_srodata+0x100>
ffffffe000201050:	169020ef          	jal	ffffffe0002039b8 <printk>
       		(uint64_t)swapper_pg_dir,
       		(uint64_t)PGSIZE);
         memcpy(task[i]->pgd, swapper_pg_dir, PGSIZE);
ffffffe000201054:	0000c717          	auipc	a4,0xc
ffffffe000201058:	ffc70713          	addi	a4,a4,-4 # ffffffe00020d050 <task>
ffffffe00020105c:	fdc42783          	lw	a5,-36(s0)
ffffffe000201060:	00379793          	slli	a5,a5,0x3
ffffffe000201064:	00f707b3          	add	a5,a4,a5
ffffffe000201068:	0007b783          	ld	a5,0(a5)
ffffffe00020106c:	0a87b783          	ld	a5,168(a5)
ffffffe000201070:	00001637          	lui	a2,0x1
ffffffe000201074:	0000e597          	auipc	a1,0xe
ffffffe000201078:	f8c58593          	addi	a1,a1,-116 # ffffffe00020f000 <swapper_pg_dir>
ffffffe00020107c:	00078513          	mv	a0,a5
ffffffe000201080:	2c9020ef          	jal	ffffffe000203b48 <memcpy>

         task[i]->state = TASK_RUNNING;
ffffffe000201084:	0000c717          	auipc	a4,0xc
ffffffe000201088:	fcc70713          	addi	a4,a4,-52 # ffffffe00020d050 <task>
ffffffe00020108c:	fdc42783          	lw	a5,-36(s0)
ffffffe000201090:	00379793          	slli	a5,a5,0x3
ffffffe000201094:	00f707b3          	add	a5,a4,a5
ffffffe000201098:	0007b783          	ld	a5,0(a5)
ffffffe00020109c:	0007b023          	sd	zero,0(a5)
         task[i]->counter = 0;
ffffffe0002010a0:	0000c717          	auipc	a4,0xc
ffffffe0002010a4:	fb070713          	addi	a4,a4,-80 # ffffffe00020d050 <task>
ffffffe0002010a8:	fdc42783          	lw	a5,-36(s0)
ffffffe0002010ac:	00379793          	slli	a5,a5,0x3
ffffffe0002010b0:	00f707b3          	add	a5,a4,a5
ffffffe0002010b4:	0007b783          	ld	a5,0(a5)
ffffffe0002010b8:	0007b423          	sd	zero,8(a5)
         task[i]->priority = 
             rand() % (PRIORITY_MAX - PRIORITY_MIN + 1) + PRIORITY_MIN;
ffffffe0002010bc:	1c1020ef          	jal	ffffffe000203a7c <rand>
ffffffe0002010c0:	00050793          	mv	a5,a0
ffffffe0002010c4:	00078713          	mv	a4,a5
ffffffe0002010c8:	00a00793          	li	a5,10
ffffffe0002010cc:	02f767bb          	remw	a5,a4,a5
ffffffe0002010d0:	0007879b          	sext.w	a5,a5
ffffffe0002010d4:	0017879b          	addiw	a5,a5,1
ffffffe0002010d8:	0007869b          	sext.w	a3,a5
         task[i]->priority = 
ffffffe0002010dc:	0000c717          	auipc	a4,0xc
ffffffe0002010e0:	f7470713          	addi	a4,a4,-140 # ffffffe00020d050 <task>
ffffffe0002010e4:	fdc42783          	lw	a5,-36(s0)
ffffffe0002010e8:	00379793          	slli	a5,a5,0x3
ffffffe0002010ec:	00f707b3          	add	a5,a4,a5
ffffffe0002010f0:	0007b783          	ld	a5,0(a5)
             rand() % (PRIORITY_MAX - PRIORITY_MIN + 1) + PRIORITY_MIN;
ffffffe0002010f4:	00068713          	mv	a4,a3
         task[i]->priority = 
ffffffe0002010f8:	00e7b823          	sd	a4,16(a5)
         task[i]->pid = i;
ffffffe0002010fc:	0000c717          	auipc	a4,0xc
ffffffe000201100:	f5470713          	addi	a4,a4,-172 # ffffffe00020d050 <task>
ffffffe000201104:	fdc42783          	lw	a5,-36(s0)
ffffffe000201108:	00379793          	slli	a5,a5,0x3
ffffffe00020110c:	00f707b3          	add	a5,a4,a5
ffffffe000201110:	0007b783          	ld	a5,0(a5)
ffffffe000201114:	fdc42703          	lw	a4,-36(s0)
ffffffe000201118:	00e7bc23          	sd	a4,24(a5)
         task[i]->thread.ra = (uint64_t)__dummy;
ffffffe00020111c:	0000c717          	auipc	a4,0xc
ffffffe000201120:	f3470713          	addi	a4,a4,-204 # ffffffe00020d050 <task>
ffffffe000201124:	fdc42783          	lw	a5,-36(s0)
ffffffe000201128:	00379793          	slli	a5,a5,0x3
ffffffe00020112c:	00f707b3          	add	a5,a4,a5
ffffffe000201130:	0007b783          	ld	a5,0(a5)
ffffffe000201134:	fffff717          	auipc	a4,0xfffff
ffffffe000201138:	04870713          	addi	a4,a4,72 # ffffffe00020017c <__dummy>
ffffffe00020113c:	02e7b023          	sd	a4,32(a5)
         task[i]->thread.sp = (uint64_t)task[i] + PGSIZE;
ffffffe000201140:	0000c717          	auipc	a4,0xc
ffffffe000201144:	f1070713          	addi	a4,a4,-240 # ffffffe00020d050 <task>
ffffffe000201148:	fdc42783          	lw	a5,-36(s0)
ffffffe00020114c:	00379793          	slli	a5,a5,0x3
ffffffe000201150:	00f707b3          	add	a5,a4,a5
ffffffe000201154:	0007b783          	ld	a5,0(a5)
ffffffe000201158:	00078693          	mv	a3,a5
ffffffe00020115c:	0000c717          	auipc	a4,0xc
ffffffe000201160:	ef470713          	addi	a4,a4,-268 # ffffffe00020d050 <task>
ffffffe000201164:	fdc42783          	lw	a5,-36(s0)
ffffffe000201168:	00379793          	slli	a5,a5,0x3
ffffffe00020116c:	00f707b3          	add	a5,a4,a5
ffffffe000201170:	0007b783          	ld	a5,0(a5)
ffffffe000201174:	00001737          	lui	a4,0x1
ffffffe000201178:	00e68733          	add	a4,a3,a4
ffffffe00020117c:	02e7b423          	sd	a4,40(a5)

         task[i]->thread.sepc = ehdr->e_entry;
ffffffe000201180:	0000c717          	auipc	a4,0xc
ffffffe000201184:	ed070713          	addi	a4,a4,-304 # ffffffe00020d050 <task>
ffffffe000201188:	fdc42783          	lw	a5,-36(s0)
ffffffe00020118c:	00379793          	slli	a5,a5,0x3
ffffffe000201190:	00f707b3          	add	a5,a4,a5
ffffffe000201194:	0007b783          	ld	a5,0(a5)
ffffffe000201198:	fc843703          	ld	a4,-56(s0)
ffffffe00020119c:	01873703          	ld	a4,24(a4)
ffffffe0002011a0:	08e7b823          	sd	a4,144(a5)
         task[i]->thread.sstatus = get_user_sstatus();
ffffffe0002011a4:	0000c717          	auipc	a4,0xc
ffffffe0002011a8:	eac70713          	addi	a4,a4,-340 # ffffffe00020d050 <task>
ffffffe0002011ac:	fdc42783          	lw	a5,-36(s0)
ffffffe0002011b0:	00379793          	slli	a5,a5,0x3
ffffffe0002011b4:	00f707b3          	add	a5,a4,a5
ffffffe0002011b8:	0007b483          	ld	s1,0(a5)
ffffffe0002011bc:	955ff0ef          	jal	ffffffe000200b10 <get_user_sstatus>
ffffffe0002011c0:	00050793          	mv	a5,a0
ffffffe0002011c4:	08f4bc23          	sd	a5,152(s1)
         task[i]->thread.sscratch = USER_END;
ffffffe0002011c8:	0000c717          	auipc	a4,0xc
ffffffe0002011cc:	e8870713          	addi	a4,a4,-376 # ffffffe00020d050 <task>
ffffffe0002011d0:	fdc42783          	lw	a5,-36(s0)
ffffffe0002011d4:	00379793          	slli	a5,a5,0x3
ffffffe0002011d8:	00f707b3          	add	a5,a4,a5
ffffffe0002011dc:	0007b783          	ld	a5,0(a5)
ffffffe0002011e0:	00100713          	li	a4,1
ffffffe0002011e4:	02671713          	slli	a4,a4,0x26
ffffffe0002011e8:	0ae7b023          	sd	a4,160(a5)

         // Load each PT_Load segment into private physical memory, map it at its specified
         // user virtual address and zero its BSS.
         for (int j = 0; j < ehdr->e_phnum; j++) {
ffffffe0002011ec:	fc042c23          	sw	zero,-40(s0)
ffffffe0002011f0:	1180006f          	j	ffffffe000201308 <task_init+0x4d8>
            Elf64_Phdr *phdr = &phdrs[j];
ffffffe0002011f4:	fd842703          	lw	a4,-40(s0)
ffffffe0002011f8:	00070793          	mv	a5,a4
ffffffe0002011fc:	00379793          	slli	a5,a5,0x3
ffffffe000201200:	40e787b3          	sub	a5,a5,a4
ffffffe000201204:	00379793          	slli	a5,a5,0x3
ffffffe000201208:	00078713          	mv	a4,a5
ffffffe00020120c:	fc043783          	ld	a5,-64(s0)
ffffffe000201210:	00e787b3          	add	a5,a5,a4
ffffffe000201214:	faf43c23          	sd	a5,-72(s0)

    	    if (phdr->p_type != PT_LOAD || phdr->p_memsz == 0) {
ffffffe000201218:	fb843783          	ld	a5,-72(s0)
ffffffe00020121c:	0007a783          	lw	a5,0(a5)
ffffffe000201220:	00078713          	mv	a4,a5
ffffffe000201224:	00100793          	li	a5,1
ffffffe000201228:	0cf71863          	bne	a4,a5,ffffffe0002012f8 <task_init+0x4c8>
ffffffe00020122c:	fb843783          	ld	a5,-72(s0)
ffffffe000201230:	0287b783          	ld	a5,40(a5)
ffffffe000201234:	0c078263          	beqz	a5,ffffffe0002012f8 <task_init+0x4c8>
        	continue;
    	    }

    	    uint64_t vm_flags = 0;
ffffffe000201238:	fc043823          	sd	zero,-48(s0)

    	    if (phdr->p_flags & PF_R) vm_flags |= VM_READ;
ffffffe00020123c:	fb843783          	ld	a5,-72(s0)
ffffffe000201240:	0047a783          	lw	a5,4(a5)
ffffffe000201244:	0047f793          	andi	a5,a5,4
ffffffe000201248:	0007879b          	sext.w	a5,a5
ffffffe00020124c:	00078863          	beqz	a5,ffffffe00020125c <task_init+0x42c>
ffffffe000201250:	fd043783          	ld	a5,-48(s0)
ffffffe000201254:	0027e793          	ori	a5,a5,2
ffffffe000201258:	fcf43823          	sd	a5,-48(s0)
    	    if (phdr->p_flags & PF_W) vm_flags |= VM_WRITE;
ffffffe00020125c:	fb843783          	ld	a5,-72(s0)
ffffffe000201260:	0047a783          	lw	a5,4(a5)
ffffffe000201264:	0027f793          	andi	a5,a5,2
ffffffe000201268:	0007879b          	sext.w	a5,a5
ffffffe00020126c:	00078863          	beqz	a5,ffffffe00020127c <task_init+0x44c>
ffffffe000201270:	fd043783          	ld	a5,-48(s0)
ffffffe000201274:	0047e793          	ori	a5,a5,4
ffffffe000201278:	fcf43823          	sd	a5,-48(s0)
    	    if (phdr->p_flags & PF_X) vm_flags |= VM_EXEC;
ffffffe00020127c:	fb843783          	ld	a5,-72(s0)
ffffffe000201280:	0047a783          	lw	a5,4(a5)
ffffffe000201284:	0017f793          	andi	a5,a5,1
ffffffe000201288:	0007879b          	sext.w	a5,a5
ffffffe00020128c:	00078863          	beqz	a5,ffffffe00020129c <task_init+0x46c>
ffffffe000201290:	fd043783          	ld	a5,-48(s0)
ffffffe000201294:	0087e793          	ori	a5,a5,8
ffffffe000201298:	fcf43823          	sd	a5,-48(s0)

    	    if (do_mmap(&task[i]->mm,
ffffffe00020129c:	0000c717          	auipc	a4,0xc
ffffffe0002012a0:	db470713          	addi	a4,a4,-588 # ffffffe00020d050 <task>
ffffffe0002012a4:	fdc42783          	lw	a5,-36(s0)
ffffffe0002012a8:	00379793          	slli	a5,a5,0x3
ffffffe0002012ac:	00f707b3          	add	a5,a4,a5
ffffffe0002012b0:	0007b783          	ld	a5,0(a5)
ffffffe0002012b4:	0b078513          	addi	a0,a5,176
ffffffe0002012b8:	fb843783          	ld	a5,-72(s0)
ffffffe0002012bc:	0107b583          	ld	a1,16(a5)
ffffffe0002012c0:	fb843783          	ld	a5,-72(s0)
ffffffe0002012c4:	0287b603          	ld	a2,40(a5)
ffffffe0002012c8:	fb843783          	ld	a5,-72(s0)
ffffffe0002012cc:	0087b683          	ld	a3,8(a5)
ffffffe0002012d0:	fb843783          	ld	a5,-72(s0)
ffffffe0002012d4:	0207b703          	ld	a4,32(a5)
ffffffe0002012d8:	fd043783          	ld	a5,-48(s0)
ffffffe0002012dc:	240000ef          	jal	ffffffe00020151c <do_mmap>
ffffffe0002012e0:	00050793          	mv	a5,a0
ffffffe0002012e4:	00079c63          	bnez	a5,ffffffe0002012fc <task_init+0x4cc>
                	phdr->p_vaddr,
                	phdr->p_memsz,
                	phdr->p_offset,
                	phdr->p_filesz,
                	vm_flags) == 0) {
        	printk("task_init: failed to create ELF VMA\n");
ffffffe0002012e8:	00005517          	auipc	a0,0x5
ffffffe0002012ec:	e4050513          	addi	a0,a0,-448 # ffffffe000206128 <_srodata+0x128>
ffffffe0002012f0:	6c8020ef          	jal	ffffffe0002039b8 <printk>
        	return;
ffffffe0002012f4:	0ac0006f          	j	ffffffe0002013a0 <task_init+0x570>
        	continue;
ffffffe0002012f8:	00000013          	nop
         for (int j = 0; j < ehdr->e_phnum; j++) {
ffffffe0002012fc:	fd842783          	lw	a5,-40(s0)
ffffffe000201300:	0017879b          	addiw	a5,a5,1
ffffffe000201304:	fcf42c23          	sw	a5,-40(s0)
ffffffe000201308:	fc843783          	ld	a5,-56(s0)
ffffffe00020130c:	0387d783          	lhu	a5,56(a5)
ffffffe000201310:	0007871b          	sext.w	a4,a5
ffffffe000201314:	fd842783          	lw	a5,-40(s0)
ffffffe000201318:	0007879b          	sext.w	a5,a5
ffffffe00020131c:	ece7cce3          	blt	a5,a4,ffffffe0002011f4 <task_init+0x3c4>
    	    }
        }

        // Give each task a private user stack at the top of user space.
        if (do_mmap(&task[i]->mm,
ffffffe000201320:	0000c717          	auipc	a4,0xc
ffffffe000201324:	d3070713          	addi	a4,a4,-720 # ffffffe00020d050 <task>
ffffffe000201328:	fdc42783          	lw	a5,-36(s0)
ffffffe00020132c:	00379793          	slli	a5,a5,0x3
ffffffe000201330:	00f707b3          	add	a5,a4,a5
ffffffe000201334:	0007b783          	ld	a5,0(a5)
ffffffe000201338:	0b078513          	addi	a0,a5,176
ffffffe00020133c:	00700793          	li	a5,7
ffffffe000201340:	00000713          	li	a4,0
ffffffe000201344:	00000693          	li	a3,0
ffffffe000201348:	00001637          	lui	a2,0x1
ffffffe00020134c:	040005b7          	lui	a1,0x4000
ffffffe000201350:	fff58593          	addi	a1,a1,-1 # 3ffffff <OPENSBI_SIZE+0x3dfffff>
ffffffe000201354:	00c59593          	slli	a1,a1,0xc
ffffffe000201358:	1c4000ef          	jal	ffffffe00020151c <do_mmap>
ffffffe00020135c:	00050793          	mv	a5,a0
ffffffe000201360:	00079a63          	bnez	a5,ffffffe000201374 <task_init+0x544>
            	    USER_END - PGSIZE,
            	    PGSIZE,
            	    0,
            	    0,
            	    VM_ANON | VM_READ | VM_WRITE) == 0) {
    	    printk("task_init: failed to create stack VMA\n");
ffffffe000201364:	00005517          	auipc	a0,0x5
ffffffe000201368:	dec50513          	addi	a0,a0,-532 # ffffffe000206150 <_srodata+0x150>
ffffffe00020136c:	64c020ef          	jal	ffffffe0002039b8 <printk>
    	    return;
ffffffe000201370:	0300006f          	j	ffffffe0002013a0 <task_init+0x570>
    for (int i = 1; i < nr_tasks; i++) {
ffffffe000201374:	fdc42783          	lw	a5,-36(s0)
ffffffe000201378:	0017879b          	addiw	a5,a5,1
ffffffe00020137c:	fcf42e23          	sw	a5,-36(s0)
ffffffe000201380:	fdc42703          	lw	a4,-36(s0)
ffffffe000201384:	0000c797          	auipc	a5,0xc
ffffffe000201388:	c9478793          	addi	a5,a5,-876 # ffffffe00020d018 <nr_tasks>
ffffffe00020138c:	0007b783          	ld	a5,0(a5)
ffffffe000201390:	baf76ee3          	bltu	a4,a5,ffffffe000200f4c <task_init+0x11c>
	}

     }

    printk("...task_init done!\n");
ffffffe000201394:	00005517          	auipc	a0,0x5
ffffffe000201398:	de450513          	addi	a0,a0,-540 # ffffffe000206178 <_srodata+0x178>
ffffffe00020139c:	61c020ef          	jal	ffffffe0002039b8 <printk>
}
ffffffe0002013a0:	04813083          	ld	ra,72(sp)
ffffffe0002013a4:	04013403          	ld	s0,64(sp)
ffffffe0002013a8:	03813483          	ld	s1,56(sp)
ffffffe0002013ac:	05010113          	addi	sp,sp,80
ffffffe0002013b0:	00008067          	ret

ffffffe0002013b4 <dummy>:
int tasks_output_index = 0;
char expected_output[] = "2222222222111111133334222222222211111113";
#include "sbi.h"
#endif

void dummy() {
ffffffe0002013b4:	fd010113          	addi	sp,sp,-48
ffffffe0002013b8:	02113423          	sd	ra,40(sp)
ffffffe0002013bc:	02813023          	sd	s0,32(sp)
ffffffe0002013c0:	03010413          	addi	s0,sp,48
    uint64_t MOD = 1000000007;
ffffffe0002013c4:	3b9ad7b7          	lui	a5,0x3b9ad
ffffffe0002013c8:	a0778793          	addi	a5,a5,-1529 # 3b9aca07 <PHY_SIZE+0x339aca07>
ffffffe0002013cc:	fcf43c23          	sd	a5,-40(s0)
    uint64_t auto_inc_local_var = 0;
ffffffe0002013d0:	fe043423          	sd	zero,-24(s0)
    int last_counter = -1;
ffffffe0002013d4:	fff00793          	li	a5,-1
ffffffe0002013d8:	fef42223          	sw	a5,-28(s0)
    while (1) {
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
ffffffe0002013dc:	fe442783          	lw	a5,-28(s0)
ffffffe0002013e0:	0007871b          	sext.w	a4,a5
ffffffe0002013e4:	fff00793          	li	a5,-1
ffffffe0002013e8:	00f70e63          	beq	a4,a5,ffffffe000201404 <dummy+0x50>
ffffffe0002013ec:	0000c797          	auipc	a5,0xc
ffffffe0002013f0:	c2478793          	addi	a5,a5,-988 # ffffffe00020d010 <current>
ffffffe0002013f4:	0007b783          	ld	a5,0(a5)
ffffffe0002013f8:	0087b703          	ld	a4,8(a5)
ffffffe0002013fc:	fe442783          	lw	a5,-28(s0)
ffffffe000201400:	fcf70ee3          	beq	a4,a5,ffffffe0002013dc <dummy+0x28>
ffffffe000201404:	0000c797          	auipc	a5,0xc
ffffffe000201408:	c0c78793          	addi	a5,a5,-1012 # ffffffe00020d010 <current>
ffffffe00020140c:	0007b783          	ld	a5,0(a5)
ffffffe000201410:	0087b783          	ld	a5,8(a5)
ffffffe000201414:	fc0784e3          	beqz	a5,ffffffe0002013dc <dummy+0x28>
            if (current->counter == 1) {
ffffffe000201418:	0000c797          	auipc	a5,0xc
ffffffe00020141c:	bf878793          	addi	a5,a5,-1032 # ffffffe00020d010 <current>
ffffffe000201420:	0007b783          	ld	a5,0(a5)
ffffffe000201424:	0087b703          	ld	a4,8(a5)
ffffffe000201428:	00100793          	li	a5,1
ffffffe00020142c:	00f71e63          	bne	a4,a5,ffffffe000201448 <dummy+0x94>
                --(current->counter);   // forced the counter to be zero if this thread is going to be scheduled
ffffffe000201430:	0000c797          	auipc	a5,0xc
ffffffe000201434:	be078793          	addi	a5,a5,-1056 # ffffffe00020d010 <current>
ffffffe000201438:	0007b783          	ld	a5,0(a5)
ffffffe00020143c:	0087b703          	ld	a4,8(a5)
ffffffe000201440:	fff70713          	addi	a4,a4,-1
ffffffe000201444:	00e7b423          	sd	a4,8(a5)
            }                           // in case that the new counter is also 1, leading the information not printed.
            last_counter = current->counter;
ffffffe000201448:	0000c797          	auipc	a5,0xc
ffffffe00020144c:	bc878793          	addi	a5,a5,-1080 # ffffffe00020d010 <current>
ffffffe000201450:	0007b783          	ld	a5,0(a5)
ffffffe000201454:	0087b783          	ld	a5,8(a5)
ffffffe000201458:	fef42223          	sw	a5,-28(s0)
            auto_inc_local_var = (auto_inc_local_var + 1) % MOD;
ffffffe00020145c:	fe843783          	ld	a5,-24(s0)
ffffffe000201460:	00178713          	addi	a4,a5,1
ffffffe000201464:	fd843783          	ld	a5,-40(s0)
ffffffe000201468:	02f777b3          	remu	a5,a4,a5
ffffffe00020146c:	fef43423          	sd	a5,-24(s0)
            printk("[PID = %d] is running. auto_inc_local_var = %d\n", current->pid, auto_inc_local_var);
ffffffe000201470:	0000c797          	auipc	a5,0xc
ffffffe000201474:	ba078793          	addi	a5,a5,-1120 # ffffffe00020d010 <current>
ffffffe000201478:	0007b783          	ld	a5,0(a5)
ffffffe00020147c:	0187b783          	ld	a5,24(a5)
ffffffe000201480:	fe843603          	ld	a2,-24(s0)
ffffffe000201484:	00078593          	mv	a1,a5
ffffffe000201488:	00005517          	auipc	a0,0x5
ffffffe00020148c:	d0850513          	addi	a0,a0,-760 # ffffffe000206190 <_srodata+0x190>
ffffffe000201490:	528020ef          	jal	ffffffe0002039b8 <printk>
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
ffffffe000201494:	f49ff06f          	j	ffffffe0002013dc <dummy+0x28>

ffffffe000201498 <find_vma>:
            #endif
        }
    }
}

struct vm_area_struct *find_vma(struct mm_struct *mm, uint64_t addr) {
ffffffe000201498:	fd010113          	addi	sp,sp,-48
ffffffe00020149c:	02813423          	sd	s0,40(sp)
ffffffe0002014a0:	03010413          	addi	s0,sp,48
ffffffe0002014a4:	fca43c23          	sd	a0,-40(s0)
ffffffe0002014a8:	fcb43823          	sd	a1,-48(s0)

    if  (mm == NULL) {
ffffffe0002014ac:	fd843783          	ld	a5,-40(s0)
ffffffe0002014b0:	00079663          	bnez	a5,ffffffe0002014bc <find_vma+0x24>
	return NULL;
ffffffe0002014b4:	00000793          	li	a5,0
ffffffe0002014b8:	0540006f          	j	ffffffe00020150c <find_vma+0x74>
    }

    for (struct vm_area_struct *vma = mm->mmap;
ffffffe0002014bc:	fd843783          	ld	a5,-40(s0)
ffffffe0002014c0:	0007b783          	ld	a5,0(a5)
ffffffe0002014c4:	fef43423          	sd	a5,-24(s0)
ffffffe0002014c8:	0380006f          	j	ffffffe000201500 <find_vma+0x68>
         vma != NULL;
         vma = vma->vm_next) {
        if (vma->vm_start <= addr && addr < vma->vm_end) {
ffffffe0002014cc:	fe843783          	ld	a5,-24(s0)
ffffffe0002014d0:	0087b783          	ld	a5,8(a5)
ffffffe0002014d4:	fd043703          	ld	a4,-48(s0)
ffffffe0002014d8:	00f76e63          	bltu	a4,a5,ffffffe0002014f4 <find_vma+0x5c>
ffffffe0002014dc:	fe843783          	ld	a5,-24(s0)
ffffffe0002014e0:	0107b783          	ld	a5,16(a5)
ffffffe0002014e4:	fd043703          	ld	a4,-48(s0)
ffffffe0002014e8:	00f77663          	bgeu	a4,a5,ffffffe0002014f4 <find_vma+0x5c>
           return vma;
ffffffe0002014ec:	fe843783          	ld	a5,-24(s0)
ffffffe0002014f0:	01c0006f          	j	ffffffe00020150c <find_vma+0x74>
         vma = vma->vm_next) {
ffffffe0002014f4:	fe843783          	ld	a5,-24(s0)
ffffffe0002014f8:	0187b783          	ld	a5,24(a5)
ffffffe0002014fc:	fef43423          	sd	a5,-24(s0)
         vma != NULL;
ffffffe000201500:	fe843783          	ld	a5,-24(s0)
ffffffe000201504:	fc0794e3          	bnez	a5,ffffffe0002014cc <find_vma+0x34>
         }
      }

     return NULL;
ffffffe000201508:	00000793          	li	a5,0
}
ffffffe00020150c:	00078513          	mv	a0,a5
ffffffe000201510:	02813403          	ld	s0,40(sp)
ffffffe000201514:	03010113          	addi	sp,sp,48
ffffffe000201518:	00008067          	ret

ffffffe00020151c <do_mmap>:

uint64_t do_mmap(struct mm_struct *mm, uint64_t addr, uint64_t len,
                 uint64_t vm_pgoff, uint64_t vm_filesz, uint64_t flags)
{
ffffffe00020151c:	fb010113          	addi	sp,sp,-80
ffffffe000201520:	04113423          	sd	ra,72(sp)
ffffffe000201524:	04813023          	sd	s0,64(sp)
ffffffe000201528:	05010413          	addi	s0,sp,80
ffffffe00020152c:	fca43c23          	sd	a0,-40(s0)
ffffffe000201530:	fcb43823          	sd	a1,-48(s0)
ffffffe000201534:	fcc43423          	sd	a2,-56(s0)
ffffffe000201538:	fcd43023          	sd	a3,-64(s0)
ffffffe00020153c:	fae43c23          	sd	a4,-72(s0)
ffffffe000201540:	faf43823          	sd	a5,-80(s0)
    if (mm == NULL || len == 0 || addr + len < addr) {
ffffffe000201544:	fd843783          	ld	a5,-40(s0)
ffffffe000201548:	02078063          	beqz	a5,ffffffe000201568 <do_mmap+0x4c>
ffffffe00020154c:	fc843783          	ld	a5,-56(s0)
ffffffe000201550:	00078c63          	beqz	a5,ffffffe000201568 <do_mmap+0x4c>
ffffffe000201554:	fd043703          	ld	a4,-48(s0)
ffffffe000201558:	fc843783          	ld	a5,-56(s0)
ffffffe00020155c:	00f707b3          	add	a5,a4,a5
ffffffe000201560:	fd043703          	ld	a4,-48(s0)
ffffffe000201564:	00e7f663          	bgeu	a5,a4,ffffffe000201570 <do_mmap+0x54>
        return 0;
ffffffe000201568:	00000793          	li	a5,0
ffffffe00020156c:	0b00006f          	j	ffffffe00020161c <do_mmap+0x100>
    }

    struct vm_area_struct *vma =
        (struct vm_area_struct *)kalloc();
ffffffe000201570:	c94ff0ef          	jal	ffffffe000200a04 <kalloc>
ffffffe000201574:	fea43423          	sd	a0,-24(s0)

    if (vma == NULL) {
ffffffe000201578:	fe843783          	ld	a5,-24(s0)
ffffffe00020157c:	00079663          	bnez	a5,ffffffe000201588 <do_mmap+0x6c>
        return 0;
ffffffe000201580:	00000793          	li	a5,0
ffffffe000201584:	0980006f          	j	ffffffe00020161c <do_mmap+0x100>
    }

    vma->vm_mm = mm;
ffffffe000201588:	fe843783          	ld	a5,-24(s0)
ffffffe00020158c:	fd843703          	ld	a4,-40(s0)
ffffffe000201590:	00e7b023          	sd	a4,0(a5)
    vma->vm_start = addr;
ffffffe000201594:	fe843783          	ld	a5,-24(s0)
ffffffe000201598:	fd043703          	ld	a4,-48(s0)
ffffffe00020159c:	00e7b423          	sd	a4,8(a5)
    vma->vm_end = addr + len;
ffffffe0002015a0:	fd043703          	ld	a4,-48(s0)
ffffffe0002015a4:	fc843783          	ld	a5,-56(s0)
ffffffe0002015a8:	00f70733          	add	a4,a4,a5
ffffffe0002015ac:	fe843783          	ld	a5,-24(s0)
ffffffe0002015b0:	00e7b823          	sd	a4,16(a5)
    vma->vm_flags = flags;
ffffffe0002015b4:	fe843783          	ld	a5,-24(s0)
ffffffe0002015b8:	fb043703          	ld	a4,-80(s0)
ffffffe0002015bc:	02e7b423          	sd	a4,40(a5)
    vma->vm_pgoff = vm_pgoff;
ffffffe0002015c0:	fe843783          	ld	a5,-24(s0)
ffffffe0002015c4:	fc043703          	ld	a4,-64(s0)
ffffffe0002015c8:	02e7b823          	sd	a4,48(a5)
    vma->vm_filesz = vm_filesz;
ffffffe0002015cc:	fe843783          	ld	a5,-24(s0)
ffffffe0002015d0:	fb843703          	ld	a4,-72(s0)
ffffffe0002015d4:	02e7bc23          	sd	a4,56(a5)

    // Insert at the head of the VMA list.
    vma->vm_prev = NULL;
ffffffe0002015d8:	fe843783          	ld	a5,-24(s0)
ffffffe0002015dc:	0207b023          	sd	zero,32(a5)
    vma->vm_next = mm->mmap;
ffffffe0002015e0:	fd843783          	ld	a5,-40(s0)
ffffffe0002015e4:	0007b703          	ld	a4,0(a5)
ffffffe0002015e8:	fe843783          	ld	a5,-24(s0)
ffffffe0002015ec:	00e7bc23          	sd	a4,24(a5)

    if (mm->mmap != NULL) {
ffffffe0002015f0:	fd843783          	ld	a5,-40(s0)
ffffffe0002015f4:	0007b783          	ld	a5,0(a5)
ffffffe0002015f8:	00078a63          	beqz	a5,ffffffe00020160c <do_mmap+0xf0>
        mm->mmap->vm_prev = vma;
ffffffe0002015fc:	fd843783          	ld	a5,-40(s0)
ffffffe000201600:	0007b783          	ld	a5,0(a5)
ffffffe000201604:	fe843703          	ld	a4,-24(s0)
ffffffe000201608:	02e7b023          	sd	a4,32(a5)
    }

    mm->mmap = vma;
ffffffe00020160c:	fd843783          	ld	a5,-40(s0)
ffffffe000201610:	fe843703          	ld	a4,-24(s0)
ffffffe000201614:	00e7b023          	sd	a4,0(a5)

    return addr;
ffffffe000201618:	fd043783          	ld	a5,-48(s0)
}
ffffffe00020161c:	00078513          	mv	a0,a5
ffffffe000201620:	04813083          	ld	ra,72(sp)
ffffffe000201624:	04013403          	ld	s0,64(sp)
ffffffe000201628:	05010113          	addi	sp,sp,80
ffffffe00020162c:	00008067          	ret

ffffffe000201630 <walk_user_pte>:
/*
 * Return the level-0 PTE for va, or NULL if an intermediate
 * page-table entry is missing. This lab uses 4 KiB user pages.
 */
static uint64_t *walk_user_pte(uint64_t *root, uint64_t va)
{
ffffffe000201630:	fb010113          	addi	sp,sp,-80
ffffffe000201634:	04813423          	sd	s0,72(sp)
ffffffe000201638:	05010413          	addi	s0,sp,80
ffffffe00020163c:	faa43c23          	sd	a0,-72(s0)
ffffffe000201640:	fab43823          	sd	a1,-80(s0)
    uint64_t *table = root;
ffffffe000201644:	fb843783          	ld	a5,-72(s0)
ffffffe000201648:	fef43423          	sd	a5,-24(s0)

    for (int level = 2; level > 0; level--) {
ffffffe00020164c:	00200793          	li	a5,2
ffffffe000201650:	fef42223          	sw	a5,-28(s0)
ffffffe000201654:	0b40006f          	j	ffffffe000201708 <walk_user_pte+0xd8>
        uint64_t index = (va >> (12 + 9 * level)) & 0x1ff;
ffffffe000201658:	fe442783          	lw	a5,-28(s0)
ffffffe00020165c:	00078713          	mv	a4,a5
ffffffe000201660:	00070793          	mv	a5,a4
ffffffe000201664:	0037979b          	slliw	a5,a5,0x3
ffffffe000201668:	00e787bb          	addw	a5,a5,a4
ffffffe00020166c:	0007879b          	sext.w	a5,a5
ffffffe000201670:	00c7879b          	addiw	a5,a5,12
ffffffe000201674:	0007879b          	sext.w	a5,a5
ffffffe000201678:	00078713          	mv	a4,a5
ffffffe00020167c:	fb043783          	ld	a5,-80(s0)
ffffffe000201680:	00e7d7b3          	srl	a5,a5,a4
ffffffe000201684:	1ff7f793          	andi	a5,a5,511
ffffffe000201688:	fcf43823          	sd	a5,-48(s0)
        uint64_t pte = table[index];
ffffffe00020168c:	fd043783          	ld	a5,-48(s0)
ffffffe000201690:	00379793          	slli	a5,a5,0x3
ffffffe000201694:	fe843703          	ld	a4,-24(s0)
ffffffe000201698:	00f707b3          	add	a5,a4,a5
ffffffe00020169c:	0007b783          	ld	a5,0(a5)
ffffffe0002016a0:	fcf43423          	sd	a5,-56(s0)

        if (!(pte & PTE_V)) {
ffffffe0002016a4:	fc843783          	ld	a5,-56(s0)
ffffffe0002016a8:	0017f793          	andi	a5,a5,1
ffffffe0002016ac:	00079663          	bnez	a5,ffffffe0002016b8 <walk_user_pte+0x88>
            return NULL;
ffffffe0002016b0:	00000793          	li	a5,0
ffffffe0002016b4:	0800006f          	j	ffffffe000201734 <walk_user_pte+0x104>
        }

        // This lab does not use superpage mappings for user memory.
        if (pte & PTE_RWX_MASK) {
ffffffe0002016b8:	fc843783          	ld	a5,-56(s0)
ffffffe0002016bc:	00e7f793          	andi	a5,a5,14
ffffffe0002016c0:	00078663          	beqz	a5,ffffffe0002016cc <walk_user_pte+0x9c>
            return NULL;
ffffffe0002016c4:	00000793          	li	a5,0
ffffffe0002016c8:	06c0006f          	j	ffffffe000201734 <walk_user_pte+0x104>
        }

        uint64_t next_pa = ((pte >> 10) & PTE_PPN_MASK) << 12;
ffffffe0002016cc:	fc843783          	ld	a5,-56(s0)
ffffffe0002016d0:	00a7d793          	srli	a5,a5,0xa
ffffffe0002016d4:	00c79713          	slli	a4,a5,0xc
ffffffe0002016d8:	fff007b7          	lui	a5,0xfff00
ffffffe0002016dc:	0087d793          	srli	a5,a5,0x8
ffffffe0002016e0:	00f777b3          	and	a5,a4,a5
ffffffe0002016e4:	fcf43023          	sd	a5,-64(s0)
        table = (uint64_t *)(next_pa + PA2VA_OFFSET);
ffffffe0002016e8:	fc043703          	ld	a4,-64(s0)
ffffffe0002016ec:	fbf00793          	li	a5,-65
ffffffe0002016f0:	01f79793          	slli	a5,a5,0x1f
ffffffe0002016f4:	00f707b3          	add	a5,a4,a5
ffffffe0002016f8:	fef43423          	sd	a5,-24(s0)
    for (int level = 2; level > 0; level--) {
ffffffe0002016fc:	fe442783          	lw	a5,-28(s0)
ffffffe000201700:	fff7879b          	addiw	a5,a5,-1 # ffffffffffefffff <VM_END+0xffefffff>
ffffffe000201704:	fef42223          	sw	a5,-28(s0)
ffffffe000201708:	fe442783          	lw	a5,-28(s0)
ffffffe00020170c:	0007879b          	sext.w	a5,a5
ffffffe000201710:	f4f044e3          	bgtz	a5,ffffffe000201658 <walk_user_pte+0x28>
    }

    uint64_t index = (va >> 12) & 0x1ff;
ffffffe000201714:	fb043783          	ld	a5,-80(s0)
ffffffe000201718:	00c7d793          	srli	a5,a5,0xc
ffffffe00020171c:	1ff7f793          	andi	a5,a5,511
ffffffe000201720:	fcf43c23          	sd	a5,-40(s0)
    return &table[index];
ffffffe000201724:	fd843783          	ld	a5,-40(s0)
ffffffe000201728:	00379793          	slli	a5,a5,0x3
ffffffe00020172c:	fe843703          	ld	a4,-24(s0)
ffffffe000201730:	00f707b3          	add	a5,a4,a5
}
ffffffe000201734:	00078513          	mv	a0,a5
ffffffe000201738:	04813403          	ld	s0,72(sp)
ffffffe00020173c:	05010113          	addi	sp,sp,80
ffffffe000201740:	00008067          	ret

ffffffe000201744 <copy_vmas>:

static int copy_vmas(struct task_struct *child)
{
ffffffe000201744:	fd010113          	addi	sp,sp,-48
ffffffe000201748:	02113423          	sd	ra,40(sp)
ffffffe00020174c:	02813023          	sd	s0,32(sp)
ffffffe000201750:	03010413          	addi	s0,sp,48
ffffffe000201754:	fca43c23          	sd	a0,-40(s0)
    for (struct vm_area_struct *vma = current->mm.mmap;
ffffffe000201758:	0000c797          	auipc	a5,0xc
ffffffe00020175c:	8b878793          	addi	a5,a5,-1864 # ffffffe00020d010 <current>
ffffffe000201760:	0007b783          	ld	a5,0(a5)
ffffffe000201764:	0b07b783          	ld	a5,176(a5)
ffffffe000201768:	fef43423          	sd	a5,-24(s0)
ffffffe00020176c:	0600006f          	j	ffffffe0002017cc <copy_vmas+0x88>
         vma != NULL;
         vma = vma->vm_next) {
        if (do_mmap(&child->mm,
ffffffe000201770:	fd843783          	ld	a5,-40(s0)
ffffffe000201774:	0b078513          	addi	a0,a5,176
ffffffe000201778:	fe843783          	ld	a5,-24(s0)
ffffffe00020177c:	0087b583          	ld	a1,8(a5)
                    vma->vm_start,
                    vma->vm_end - vma->vm_start,
ffffffe000201780:	fe843783          	ld	a5,-24(s0)
ffffffe000201784:	0107b703          	ld	a4,16(a5)
ffffffe000201788:	fe843783          	ld	a5,-24(s0)
ffffffe00020178c:	0087b783          	ld	a5,8(a5)
        if (do_mmap(&child->mm,
ffffffe000201790:	40f70633          	sub	a2,a4,a5
ffffffe000201794:	fe843783          	ld	a5,-24(s0)
ffffffe000201798:	0307b683          	ld	a3,48(a5)
ffffffe00020179c:	fe843783          	ld	a5,-24(s0)
ffffffe0002017a0:	0387b703          	ld	a4,56(a5)
ffffffe0002017a4:	fe843783          	ld	a5,-24(s0)
ffffffe0002017a8:	0287b783          	ld	a5,40(a5)
ffffffe0002017ac:	d71ff0ef          	jal	ffffffe00020151c <do_mmap>
ffffffe0002017b0:	00050793          	mv	a5,a0
ffffffe0002017b4:	00079663          	bnez	a5,ffffffe0002017c0 <copy_vmas+0x7c>
                    vma->vm_pgoff,
                    vma->vm_filesz,
                    vma->vm_flags) == 0) {
            return -1;
ffffffe0002017b8:	fff00793          	li	a5,-1
ffffffe0002017bc:	01c0006f          	j	ffffffe0002017d8 <copy_vmas+0x94>
         vma = vma->vm_next) {
ffffffe0002017c0:	fe843783          	ld	a5,-24(s0)
ffffffe0002017c4:	0187b783          	ld	a5,24(a5)
ffffffe0002017c8:	fef43423          	sd	a5,-24(s0)
         vma != NULL;
ffffffe0002017cc:	fe843783          	ld	a5,-24(s0)
ffffffe0002017d0:	fa0790e3          	bnez	a5,ffffffe000201770 <copy_vmas+0x2c>
        }
    }

    return 0;
ffffffe0002017d4:	00000793          	li	a5,0
}
ffffffe0002017d8:	00078513          	mv	a0,a5
ffffffe0002017dc:	02813083          	ld	ra,40(sp)
ffffffe0002017e0:	02013403          	ld	s0,32(sp)
ffffffe0002017e4:	03010113          	addi	sp,sp,48
ffffffe0002017e8:	00008067          	ret

ffffffe0002017ec <copy_mapped_user_pages>:

static int copy_mapped_user_pages(struct task_struct *child)
{
ffffffe0002017ec:	f8010113          	addi	sp,sp,-128
ffffffe0002017f0:	06113c23          	sd	ra,120(sp)
ffffffe0002017f4:	06813823          	sd	s0,112(sp)
ffffffe0002017f8:	08010413          	addi	s0,sp,128
ffffffe0002017fc:	f8a43423          	sd	a0,-120(s0)
    for (struct vm_area_struct *vma = current->mm.mmap;
ffffffe000201800:	0000c797          	auipc	a5,0xc
ffffffe000201804:	81078793          	addi	a5,a5,-2032 # ffffffe00020d010 <current>
ffffffe000201808:	0007b783          	ld	a5,0(a5)
ffffffe00020180c:	0b07b783          	ld	a5,176(a5)
ffffffe000201810:	fef43423          	sd	a5,-24(s0)
ffffffe000201814:	1940006f          	j	ffffffe0002019a8 <copy_mapped_user_pages+0x1bc>
         vma != NULL;
         vma = vma->vm_next) {
        uint64_t va_start = PGROUNDDOWN(vma->vm_start);
ffffffe000201818:	fe843783          	ld	a5,-24(s0)
ffffffe00020181c:	0087b703          	ld	a4,8(a5)
ffffffe000201820:	fffff7b7          	lui	a5,0xfffff
ffffffe000201824:	00f777b3          	and	a5,a4,a5
ffffffe000201828:	fcf43c23          	sd	a5,-40(s0)
        uint64_t va_end = PGROUNDUP(vma->vm_end);
ffffffe00020182c:	fe843783          	ld	a5,-24(s0)
ffffffe000201830:	0107b703          	ld	a4,16(a5) # fffffffffffff010 <VM_END+0xfffff010>
ffffffe000201834:	000017b7          	lui	a5,0x1
ffffffe000201838:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe00020183c:	00f70733          	add	a4,a4,a5
ffffffe000201840:	fffff7b7          	lui	a5,0xfffff
ffffffe000201844:	00f777b3          	and	a5,a4,a5
ffffffe000201848:	fcf43823          	sd	a5,-48(s0)

        for (uint64_t va = va_start; va < va_end; va += PGSIZE) {
ffffffe00020184c:	fd843783          	ld	a5,-40(s0)
ffffffe000201850:	fef43023          	sd	a5,-32(s0)
ffffffe000201854:	13c0006f          	j	ffffffe000201990 <copy_mapped_user_pages+0x1a4>
            uint64_t *parent_pte = walk_user_pte(current->pgd, va);
ffffffe000201858:	0000b797          	auipc	a5,0xb
ffffffe00020185c:	7b878793          	addi	a5,a5,1976 # ffffffe00020d010 <current>
ffffffe000201860:	0007b783          	ld	a5,0(a5)
ffffffe000201864:	0a87b783          	ld	a5,168(a5)
ffffffe000201868:	fe043583          	ld	a1,-32(s0)
ffffffe00020186c:	00078513          	mv	a0,a5
ffffffe000201870:	dc1ff0ef          	jal	ffffffe000201630 <walk_user_pte>
ffffffe000201874:	fca43423          	sd	a0,-56(s0)

            if (parent_pte == NULL ||
ffffffe000201878:	fc843783          	ld	a5,-56(s0)
ffffffe00020187c:	0e078c63          	beqz	a5,ffffffe000201974 <copy_mapped_user_pages+0x188>
                !(*parent_pte & PTE_V) ||
ffffffe000201880:	fc843783          	ld	a5,-56(s0)
ffffffe000201884:	0007b783          	ld	a5,0(a5)
ffffffe000201888:	0017f793          	andi	a5,a5,1
            if (parent_pte == NULL ||
ffffffe00020188c:	0e078463          	beqz	a5,ffffffe000201974 <copy_mapped_user_pages+0x188>
                !(*parent_pte & PTE_RWX_MASK)) {
ffffffe000201890:	fc843783          	ld	a5,-56(s0)
ffffffe000201894:	0007b783          	ld	a5,0(a5)
ffffffe000201898:	00e7f793          	andi	a5,a5,14
                !(*parent_pte & PTE_V) ||
ffffffe00020189c:	0c078c63          	beqz	a5,ffffffe000201974 <copy_mapped_user_pages+0x188>
                // This VMA page has not been demand-paged yet.
                continue;
            }

            uint64_t *child_pte = walk_user_pte(child->pgd, va);
ffffffe0002018a0:	f8843783          	ld	a5,-120(s0)
ffffffe0002018a4:	0a87b783          	ld	a5,168(a5)
ffffffe0002018a8:	fe043583          	ld	a1,-32(s0)
ffffffe0002018ac:	00078513          	mv	a0,a5
ffffffe0002018b0:	d81ff0ef          	jal	ffffffe000201630 <walk_user_pte>
ffffffe0002018b4:	fca43023          	sd	a0,-64(s0)
            if (child_pte != NULL && (*child_pte & PTE_V)) {
ffffffe0002018b8:	fc043783          	ld	a5,-64(s0)
ffffffe0002018bc:	00078a63          	beqz	a5,ffffffe0002018d0 <copy_mapped_user_pages+0xe4>
ffffffe0002018c0:	fc043783          	ld	a5,-64(s0)
ffffffe0002018c4:	0007b783          	ld	a5,0(a5)
ffffffe0002018c8:	0017f793          	andi	a5,a5,1
ffffffe0002018cc:	0a079863          	bnez	a5,ffffffe00020197c <copy_mapped_user_pages+0x190>
                // Avoid copying a page twice if rounded VMA ranges overlap.
                continue;
            }

            void *child_page = alloc_page();
ffffffe0002018d0:	8c0ff0ef          	jal	ffffffe000200990 <alloc_page>
ffffffe0002018d4:	faa43c23          	sd	a0,-72(s0)
            if (child_page == NULL) {
ffffffe0002018d8:	fb843783          	ld	a5,-72(s0)
ffffffe0002018dc:	00079663          	bnez	a5,ffffffe0002018e8 <copy_mapped_user_pages+0xfc>
                return -1;
ffffffe0002018e0:	fff00793          	li	a5,-1
ffffffe0002018e4:	0d00006f          	j	ffffffe0002019b4 <copy_mapped_user_pages+0x1c8>
            }

            uint64_t parent_pa =
                ((*parent_pte >> 10) & PTE_PPN_MASK) << 12;
ffffffe0002018e8:	fc843783          	ld	a5,-56(s0)
ffffffe0002018ec:	0007b783          	ld	a5,0(a5)
ffffffe0002018f0:	00a7d793          	srli	a5,a5,0xa
ffffffe0002018f4:	00c79713          	slli	a4,a5,0xc
            uint64_t parent_pa =
ffffffe0002018f8:	fff007b7          	lui	a5,0xfff00
ffffffe0002018fc:	0087d793          	srli	a5,a5,0x8
ffffffe000201900:	00f777b3          	and	a5,a4,a5
ffffffe000201904:	faf43823          	sd	a5,-80(s0)
            void *parent_page = (void *)(parent_pa + PA2VA_OFFSET);
ffffffe000201908:	fb043703          	ld	a4,-80(s0)
ffffffe00020190c:	fbf00793          	li	a5,-65
ffffffe000201910:	01f79793          	slli	a5,a5,0x1f
ffffffe000201914:	00f707b3          	add	a5,a4,a5
ffffffe000201918:	faf43423          	sd	a5,-88(s0)

            memcpy(child_page, parent_page, PGSIZE);
ffffffe00020191c:	00001637          	lui	a2,0x1
ffffffe000201920:	fa843583          	ld	a1,-88(s0)
ffffffe000201924:	fb843503          	ld	a0,-72(s0)
ffffffe000201928:	220020ef          	jal	ffffffe000203b48 <memcpy>

            uint64_t child_pa =
                (uint64_t)child_page - PA2VA_OFFSET;
ffffffe00020192c:	fb843703          	ld	a4,-72(s0)
            uint64_t child_pa =
ffffffe000201930:	04100793          	li	a5,65
ffffffe000201934:	01f79793          	slli	a5,a5,0x1f
ffffffe000201938:	00f707b3          	add	a5,a4,a5
ffffffe00020193c:	faf43023          	sd	a5,-96(s0)
            uint64_t perm = *parent_pte & 0xff;
ffffffe000201940:	fc843783          	ld	a5,-56(s0)
ffffffe000201944:	0007b783          	ld	a5,0(a5) # fffffffffff00000 <VM_END+0xfff00000>
ffffffe000201948:	0ff7f793          	zext.b	a5,a5
ffffffe00020194c:	f8f43c23          	sd	a5,-104(s0)

            create_mapping(child->pgd, va, child_pa, PGSIZE, perm);
ffffffe000201950:	f8843783          	ld	a5,-120(s0)
ffffffe000201954:	0a87b783          	ld	a5,168(a5)
ffffffe000201958:	f9843703          	ld	a4,-104(s0)
ffffffe00020195c:	000016b7          	lui	a3,0x1
ffffffe000201960:	fa043603          	ld	a2,-96(s0)
ffffffe000201964:	fe043583          	ld	a1,-32(s0)
ffffffe000201968:	00078513          	mv	a0,a5
ffffffe00020196c:	6a1000ef          	jal	ffffffe00020280c <create_mapping>
ffffffe000201970:	0100006f          	j	ffffffe000201980 <copy_mapped_user_pages+0x194>
                continue;
ffffffe000201974:	00000013          	nop
ffffffe000201978:	0080006f          	j	ffffffe000201980 <copy_mapped_user_pages+0x194>
                continue;
ffffffe00020197c:	00000013          	nop
        for (uint64_t va = va_start; va < va_end; va += PGSIZE) {
ffffffe000201980:	fe043703          	ld	a4,-32(s0)
ffffffe000201984:	000017b7          	lui	a5,0x1
ffffffe000201988:	00f707b3          	add	a5,a4,a5
ffffffe00020198c:	fef43023          	sd	a5,-32(s0)
ffffffe000201990:	fe043703          	ld	a4,-32(s0)
ffffffe000201994:	fd043783          	ld	a5,-48(s0)
ffffffe000201998:	ecf760e3          	bltu	a4,a5,ffffffe000201858 <copy_mapped_user_pages+0x6c>
         vma = vma->vm_next) {
ffffffe00020199c:	fe843783          	ld	a5,-24(s0)
ffffffe0002019a0:	0187b783          	ld	a5,24(a5) # 1018 <PGSIZE+0x18>
ffffffe0002019a4:	fef43423          	sd	a5,-24(s0)
         vma != NULL;
ffffffe0002019a8:	fe843783          	ld	a5,-24(s0)
ffffffe0002019ac:	e60796e3          	bnez	a5,ffffffe000201818 <copy_mapped_user_pages+0x2c>
        }
    }

    return 0;
ffffffe0002019b0:	00000793          	li	a5,0
}
ffffffe0002019b4:	00078513          	mv	a0,a5
ffffffe0002019b8:	07813083          	ld	ra,120(sp)
ffffffe0002019bc:	07013403          	ld	s0,112(sp)
ffffffe0002019c0:	08010113          	addi	sp,sp,128
ffffffe0002019c4:	00008067          	ret

ffffffe0002019c8 <do_fork>:

uint64_t do_fork(struct pt_regs *regs)
{
ffffffe0002019c8:	fc010113          	addi	sp,sp,-64
ffffffe0002019cc:	02113c23          	sd	ra,56(sp)
ffffffe0002019d0:	02813823          	sd	s0,48(sp)
ffffffe0002019d4:	04010413          	addi	s0,sp,64
ffffffe0002019d8:	fca43423          	sd	a0,-56(s0)
    if (nr_tasks >= NR_TASKS) {
ffffffe0002019dc:	0000b797          	auipc	a5,0xb
ffffffe0002019e0:	63c78793          	addi	a5,a5,1596 # ffffffe00020d018 <nr_tasks>
ffffffe0002019e4:	0007b703          	ld	a4,0(a5)
ffffffe0002019e8:	00100793          	li	a5,1
ffffffe0002019ec:	00e7fc63          	bgeu	a5,a4,ffffffe000201a04 <do_fork+0x3c>
        printk("do_fork: task table is full\n");
ffffffe0002019f0:	00004517          	auipc	a0,0x4
ffffffe0002019f4:	7d050513          	addi	a0,a0,2000 # ffffffe0002061c0 <_srodata+0x1c0>
ffffffe0002019f8:	7c1010ef          	jal	ffffffe0002039b8 <printk>
        return (uint64_t)-1;
ffffffe0002019fc:	fff00793          	li	a5,-1
ffffffe000201a00:	1dc0006f          	j	ffffffe000201bdc <do_fork+0x214>

    /*
     * regs points into the parent's kernel-stack page.
     * Preserve its offset when locating the copied child frame.
     */
    uint64_t regs_offset = (uint64_t)regs - (uint64_t)current;
ffffffe000201a04:	fc843783          	ld	a5,-56(s0)
ffffffe000201a08:	0000b717          	auipc	a4,0xb
ffffffe000201a0c:	60870713          	addi	a4,a4,1544 # ffffffe00020d010 <current>
ffffffe000201a10:	00073703          	ld	a4,0(a4)
ffffffe000201a14:	40e787b3          	sub	a5,a5,a4
ffffffe000201a18:	fef43423          	sd	a5,-24(s0)

    struct task_struct *child =
        (struct task_struct *)kalloc();
ffffffe000201a1c:	fe9fe0ef          	jal	ffffffe000200a04 <kalloc>
ffffffe000201a20:	fea43023          	sd	a0,-32(s0)

    if (child == NULL) {
ffffffe000201a24:	fe043783          	ld	a5,-32(s0)
ffffffe000201a28:	00079c63          	bnez	a5,ffffffe000201a40 <do_fork+0x78>
        printk("do_fork: cannot allocate child task page\n");
ffffffe000201a2c:	00004517          	auipc	a0,0x4
ffffffe000201a30:	7b450513          	addi	a0,a0,1972 # ffffffe0002061e0 <_srodata+0x1e0>
ffffffe000201a34:	785010ef          	jal	ffffffe0002039b8 <printk>
        return (uint64_t)-1;
ffffffe000201a38:	fff00793          	li	a5,-1
ffffffe000201a3c:	1a00006f          	j	ffffffe000201bdc <do_fork+0x214>
    }

    // Copy task_struct and the active kernel stack, including the trap frame.
    memcpy(child, current, PGSIZE);
ffffffe000201a40:	0000b797          	auipc	a5,0xb
ffffffe000201a44:	5d078793          	addi	a5,a5,1488 # ffffffe00020d010 <current>
ffffffe000201a48:	0007b783          	ld	a5,0(a5)
ffffffe000201a4c:	00001637          	lui	a2,0x1
ffffffe000201a50:	00078593          	mv	a1,a5
ffffffe000201a54:	fe043503          	ld	a0,-32(s0)
ffffffe000201a58:	0f0020ef          	jal	ffffffe000203b48 <memcpy>

    child->pid = nr_tasks;
ffffffe000201a5c:	0000b797          	auipc	a5,0xb
ffffffe000201a60:	5bc78793          	addi	a5,a5,1468 # ffffffe00020d018 <nr_tasks>
ffffffe000201a64:	0007b703          	ld	a4,0(a5)
ffffffe000201a68:	fe043783          	ld	a5,-32(s0)
ffffffe000201a6c:	00e7bc23          	sd	a4,24(a5)
    child->state = TASK_RUNNING;
ffffffe000201a70:	fe043783          	ld	a5,-32(s0)
ffffffe000201a74:	0007b023          	sd	zero,0(a5)

    child->mm.mmap = NULL;
ffffffe000201a78:	fe043783          	ld	a5,-32(s0)
ffffffe000201a7c:	0a07b823          	sd	zero,176(a5)

    // Give the child a fresh root page table with the kernel mappings.
    child->pgd = (uint64_t *)alloc_page();
ffffffe000201a80:	f11fe0ef          	jal	ffffffe000200990 <alloc_page>
ffffffe000201a84:	00050713          	mv	a4,a0
ffffffe000201a88:	fe043783          	ld	a5,-32(s0)
ffffffe000201a8c:	0ae7b423          	sd	a4,168(a5)
    if (child->pgd == NULL) {
ffffffe000201a90:	fe043783          	ld	a5,-32(s0)
ffffffe000201a94:	0a87b783          	ld	a5,168(a5)
ffffffe000201a98:	00079c63          	bnez	a5,ffffffe000201ab0 <do_fork+0xe8>
        printk("do_fork: cannot allocate child page table\n");
ffffffe000201a9c:	00004517          	auipc	a0,0x4
ffffffe000201aa0:	77450513          	addi	a0,a0,1908 # ffffffe000206210 <_srodata+0x210>
ffffffe000201aa4:	715010ef          	jal	ffffffe0002039b8 <printk>
        return (uint64_t)-1;
ffffffe000201aa8:	fff00793          	li	a5,-1
ffffffe000201aac:	1300006f          	j	ffffffe000201bdc <do_fork+0x214>
    }
    memcpy(child->pgd, swapper_pg_dir, PGSIZE);
ffffffe000201ab0:	fe043783          	ld	a5,-32(s0)
ffffffe000201ab4:	0a87b783          	ld	a5,168(a5)
ffffffe000201ab8:	00001637          	lui	a2,0x1
ffffffe000201abc:	0000d597          	auipc	a1,0xd
ffffffe000201ac0:	54458593          	addi	a1,a1,1348 # ffffffe00020f000 <swapper_pg_dir>
ffffffe000201ac4:	00078513          	mv	a0,a5
ffffffe000201ac8:	080020ef          	jal	ffffffe000203b48 <memcpy>

    if (copy_vmas(child) != 0) {
ffffffe000201acc:	fe043503          	ld	a0,-32(s0)
ffffffe000201ad0:	c75ff0ef          	jal	ffffffe000201744 <copy_vmas>
ffffffe000201ad4:	00050793          	mv	a5,a0
ffffffe000201ad8:	00078c63          	beqz	a5,ffffffe000201af0 <do_fork+0x128>
        printk("do_fork: cannot copy VMA list\n");
ffffffe000201adc:	00004517          	auipc	a0,0x4
ffffffe000201ae0:	76450513          	addi	a0,a0,1892 # ffffffe000206240 <_srodata+0x240>
ffffffe000201ae4:	6d5010ef          	jal	ffffffe0002039b8 <printk>
        return (uint64_t)-1;
ffffffe000201ae8:	fff00793          	li	a5,-1
ffffffe000201aec:	0f00006f          	j	ffffffe000201bdc <do_fork+0x214>
    }

    if (copy_mapped_user_pages(child) != 0) {
ffffffe000201af0:	fe043503          	ld	a0,-32(s0)
ffffffe000201af4:	cf9ff0ef          	jal	ffffffe0002017ec <copy_mapped_user_pages>
ffffffe000201af8:	00050793          	mv	a5,a0
ffffffe000201afc:	00078c63          	beqz	a5,ffffffe000201b14 <do_fork+0x14c>
        printk("do_fork: cannot copy mapped user page\n");
ffffffe000201b00:	00004517          	auipc	a0,0x4
ffffffe000201b04:	76050513          	addi	a0,a0,1888 # ffffffe000206260 <_srodata+0x260>
ffffffe000201b08:	6b1010ef          	jal	ffffffe0002039b8 <printk>
        return (uint64_t)-1;
ffffffe000201b0c:	fff00793          	li	a5,-1
ffffffe000201b10:	0cc0006f          	j	ffffffe000201bdc <do_fork+0x214>
    }

    struct pt_regs *child_regs =
        (struct pt_regs *)((uint64_t)child + regs_offset);
ffffffe000201b14:	fe043703          	ld	a4,-32(s0)
ffffffe000201b18:	fe843783          	ld	a5,-24(s0)
ffffffe000201b1c:	00f707b3          	add	a5,a4,a5
    struct pt_regs *child_regs =
ffffffe000201b20:	fcf43c23          	sd	a5,-40(s0)

    // Parent's fork() returns the child PID; child's fork() returns 0.
    child_regs->x[10] = 0;
ffffffe000201b24:	fd843783          	ld	a5,-40(s0)
ffffffe000201b28:	0407b823          	sd	zero,80(a5)

    // Resume after the ecall instruction in the child.
    child_regs->sepc += 4;
ffffffe000201b2c:	fd843783          	ld	a5,-40(s0)
ffffffe000201b30:	1007b783          	ld	a5,256(a5)
ffffffe000201b34:	00478713          	addi	a4,a5,4
ffffffe000201b38:	fd843783          	ld	a5,-40(s0)
ffffffe000201b3c:	10e7b023          	sd	a4,256(a5)

    /*
     * entry.S pads the stack by 8 bytes before calling trap_handler.
     * The child resumes at the instruction that removes that padding.
     */
    child->thread.ra = (uint64_t)__ret_from_fork;
ffffffe000201b40:	ffffe717          	auipc	a4,0xffffe
ffffffe000201b44:	71470713          	addi	a4,a4,1812 # ffffffe000200254 <__ret_from_fork>
ffffffe000201b48:	fe043783          	ld	a5,-32(s0)
ffffffe000201b4c:	02e7b023          	sd	a4,32(a5)
    child->thread.sp = (uint64_t)child_regs - 8;
ffffffe000201b50:	fd843783          	ld	a5,-40(s0)
ffffffe000201b54:	ff878713          	addi	a4,a5,-8
ffffffe000201b58:	fe043783          	ld	a5,-32(s0)
ffffffe000201b5c:	02e7b423          	sd	a4,40(a5)

    // The child begins in S-mode trap-return code.
    child->thread.sscratch = 0;
ffffffe000201b60:	fe043783          	ld	a5,-32(s0)
ffffffe000201b64:	0a07b023          	sd	zero,160(a5)

    // Publish the fully initialized child to the scheduler.
    task[nr_tasks] = child;
ffffffe000201b68:	0000b797          	auipc	a5,0xb
ffffffe000201b6c:	4b078793          	addi	a5,a5,1200 # ffffffe00020d018 <nr_tasks>
ffffffe000201b70:	0007b783          	ld	a5,0(a5)
ffffffe000201b74:	0000b717          	auipc	a4,0xb
ffffffe000201b78:	4dc70713          	addi	a4,a4,1244 # ffffffe00020d050 <task>
ffffffe000201b7c:	00379793          	slli	a5,a5,0x3
ffffffe000201b80:	00f707b3          	add	a5,a4,a5
ffffffe000201b84:	fe043703          	ld	a4,-32(s0)
ffffffe000201b88:	00e7b023          	sd	a4,0(a5)
    nr_tasks++;
ffffffe000201b8c:	0000b797          	auipc	a5,0xb
ffffffe000201b90:	48c78793          	addi	a5,a5,1164 # ffffffe00020d018 <nr_tasks>
ffffffe000201b94:	0007b783          	ld	a5,0(a5)
ffffffe000201b98:	00178713          	addi	a4,a5,1
ffffffe000201b9c:	0000b797          	auipc	a5,0xb
ffffffe000201ba0:	47c78793          	addi	a5,a5,1148 # ffffffe00020d018 <nr_tasks>
ffffffe000201ba4:	00e7b023          	sd	a4,0(a5)

    printk("[PID = %lu] forked from [PID = %lu]\n",
ffffffe000201ba8:	fe043783          	ld	a5,-32(s0)
ffffffe000201bac:	0187b703          	ld	a4,24(a5)
           child->pid, current->pid);
ffffffe000201bb0:	0000b797          	auipc	a5,0xb
ffffffe000201bb4:	46078793          	addi	a5,a5,1120 # ffffffe00020d010 <current>
ffffffe000201bb8:	0007b783          	ld	a5,0(a5)
    printk("[PID = %lu] forked from [PID = %lu]\n",
ffffffe000201bbc:	0187b783          	ld	a5,24(a5)
ffffffe000201bc0:	00078613          	mv	a2,a5
ffffffe000201bc4:	00070593          	mv	a1,a4
ffffffe000201bc8:	00004517          	auipc	a0,0x4
ffffffe000201bcc:	6c050513          	addi	a0,a0,1728 # ffffffe000206288 <_srodata+0x288>
ffffffe000201bd0:	5e9010ef          	jal	ffffffe0002039b8 <printk>

    return child->pid;
ffffffe000201bd4:	fe043783          	ld	a5,-32(s0)
ffffffe000201bd8:	0187b783          	ld	a5,24(a5)
}
ffffffe000201bdc:	00078513          	mv	a0,a5
ffffffe000201be0:	03813083          	ld	ra,56(sp)
ffffffe000201be4:	03013403          	ld	s0,48(sp)
ffffffe000201be8:	04010113          	addi	sp,sp,64
ffffffe000201bec:	00008067          	ret

ffffffe000201bf0 <sbi_ecall>:
    uint64_t arg1,
    uint64_t arg2,
    uint64_t arg3,
    uint64_t arg4,
    uint64_t arg5
) {
ffffffe000201bf0:	f9010113          	addi	sp,sp,-112
ffffffe000201bf4:	06813423          	sd	s0,104(sp)
ffffffe000201bf8:	07010413          	addi	s0,sp,112
ffffffe000201bfc:	fca43423          	sd	a0,-56(s0)
ffffffe000201c00:	fcb43023          	sd	a1,-64(s0)
ffffffe000201c04:	fac43c23          	sd	a2,-72(s0)
ffffffe000201c08:	fad43823          	sd	a3,-80(s0)
ffffffe000201c0c:	fae43423          	sd	a4,-88(s0)
ffffffe000201c10:	faf43023          	sd	a5,-96(s0)
ffffffe000201c14:	f9043c23          	sd	a6,-104(s0)
ffffffe000201c18:	f9143823          	sd	a7,-112(s0)
    register uint64_t a0 asm("a0") = arg0;
ffffffe000201c1c:	fb843503          	ld	a0,-72(s0)
    register uint64_t a1 asm("a1") = arg1;
ffffffe000201c20:	fb043583          	ld	a1,-80(s0)
    register uint64_t a2 asm("a2") = arg2;
ffffffe000201c24:	fa843603          	ld	a2,-88(s0)
    register uint64_t a3 asm("a3") = arg3;
ffffffe000201c28:	fa043683          	ld	a3,-96(s0)
    register uint64_t a4 asm("a4") = arg4;
ffffffe000201c2c:	f9843703          	ld	a4,-104(s0)
    register uint64_t a5 asm("a5") = arg5;
ffffffe000201c30:	f9043783          	ld	a5,-112(s0)
    register uint64_t a6 asm("a6") = fid;
ffffffe000201c34:	fc043803          	ld	a6,-64(s0)
    register uint64_t a7 asm("a7") = eid;
ffffffe000201c38:	fc843883          	ld	a7,-56(s0)

    asm volatile (
ffffffe000201c3c:	00000073          	ecall
        : "r"(a2), "r"(a3), "r"(a4), "r"(a5),
          "r"(a6), "r"(a7)
        : "memory"
    );

    struct sbiret ret = {
ffffffe000201c40:	00050793          	mv	a5,a0
ffffffe000201c44:	fcf43823          	sd	a5,-48(s0)
ffffffe000201c48:	00058793          	mv	a5,a1
ffffffe000201c4c:	fcf43c23          	sd	a5,-40(s0)
        .error = a0,
        .value = a1
    };

    return ret;
ffffffe000201c50:	fd043783          	ld	a5,-48(s0)
ffffffe000201c54:	fef43023          	sd	a5,-32(s0)
ffffffe000201c58:	fd843783          	ld	a5,-40(s0)
ffffffe000201c5c:	fef43423          	sd	a5,-24(s0)
ffffffe000201c60:	fe043703          	ld	a4,-32(s0)
ffffffe000201c64:	fe843783          	ld	a5,-24(s0)
ffffffe000201c68:	00070313          	mv	t1,a4
ffffffe000201c6c:	00078393          	mv	t2,a5
ffffffe000201c70:	00030713          	mv	a4,t1
ffffffe000201c74:	00038793          	mv	a5,t2
}
ffffffe000201c78:	00070513          	mv	a0,a4
ffffffe000201c7c:	00078593          	mv	a1,a5
ffffffe000201c80:	06813403          	ld	s0,104(sp)
ffffffe000201c84:	07010113          	addi	sp,sp,112
ffffffe000201c88:	00008067          	ret

ffffffe000201c8c <sbi_debug_console_write_byte>:

struct sbiret sbi_debug_console_write_byte(uint8_t byte) {
ffffffe000201c8c:	fc010113          	addi	sp,sp,-64
ffffffe000201c90:	02113c23          	sd	ra,56(sp)
ffffffe000201c94:	02813823          	sd	s0,48(sp)
ffffffe000201c98:	03213423          	sd	s2,40(sp)
ffffffe000201c9c:	03313023          	sd	s3,32(sp)
ffffffe000201ca0:	04010413          	addi	s0,sp,64
ffffffe000201ca4:	00050793          	mv	a5,a0
ffffffe000201ca8:	fcf407a3          	sb	a5,-49(s0)
    return sbi_ecall(
ffffffe000201cac:	fcf44603          	lbu	a2,-49(s0)
ffffffe000201cb0:	00000893          	li	a7,0
ffffffe000201cb4:	00000813          	li	a6,0
ffffffe000201cb8:	00000793          	li	a5,0
ffffffe000201cbc:	00000713          	li	a4,0
ffffffe000201cc0:	00000693          	li	a3,0
ffffffe000201cc4:	00200593          	li	a1,2
ffffffe000201cc8:	44424537          	lui	a0,0x44424
ffffffe000201ccc:	34e50513          	addi	a0,a0,846 # 4442434e <PHY_SIZE+0x3c42434e>
ffffffe000201cd0:	f21ff0ef          	jal	ffffffe000201bf0 <sbi_ecall>
ffffffe000201cd4:	00050713          	mv	a4,a0
ffffffe000201cd8:	00058793          	mv	a5,a1
ffffffe000201cdc:	fce43823          	sd	a4,-48(s0)
ffffffe000201ce0:	fcf43c23          	sd	a5,-40(s0)
ffffffe000201ce4:	fd043703          	ld	a4,-48(s0)
ffffffe000201ce8:	fd843783          	ld	a5,-40(s0)
ffffffe000201cec:	00070913          	mv	s2,a4
ffffffe000201cf0:	00078993          	mv	s3,a5
ffffffe000201cf4:	00090713          	mv	a4,s2
ffffffe000201cf8:	00098793          	mv	a5,s3
        0x4442434E,   // Debug Console Extension
        0x2,          // Write Byte
        byte,
        0, 0, 0, 0, 0
    );
}
ffffffe000201cfc:	00070513          	mv	a0,a4
ffffffe000201d00:	00078593          	mv	a1,a5
ffffffe000201d04:	03813083          	ld	ra,56(sp)
ffffffe000201d08:	03013403          	ld	s0,48(sp)
ffffffe000201d0c:	02813903          	ld	s2,40(sp)
ffffffe000201d10:	02013983          	ld	s3,32(sp)
ffffffe000201d14:	04010113          	addi	sp,sp,64
ffffffe000201d18:	00008067          	ret

ffffffe000201d1c <sbi_system_reset>:

struct sbiret sbi_system_reset(
    uint32_t reset_type,
    uint32_t reset_reason
) {
ffffffe000201d1c:	fc010113          	addi	sp,sp,-64
ffffffe000201d20:	02113c23          	sd	ra,56(sp)
ffffffe000201d24:	02813823          	sd	s0,48(sp)
ffffffe000201d28:	03213423          	sd	s2,40(sp)
ffffffe000201d2c:	03313023          	sd	s3,32(sp)
ffffffe000201d30:	04010413          	addi	s0,sp,64
ffffffe000201d34:	00050793          	mv	a5,a0
ffffffe000201d38:	00058713          	mv	a4,a1
ffffffe000201d3c:	fcf42623          	sw	a5,-52(s0)
ffffffe000201d40:	00070793          	mv	a5,a4
ffffffe000201d44:	fcf42423          	sw	a5,-56(s0)
    return sbi_ecall(
ffffffe000201d48:	fcc46603          	lwu	a2,-52(s0)
ffffffe000201d4c:	fc846683          	lwu	a3,-56(s0)
ffffffe000201d50:	00000893          	li	a7,0
ffffffe000201d54:	00000813          	li	a6,0
ffffffe000201d58:	00000793          	li	a5,0
ffffffe000201d5c:	00000713          	li	a4,0
ffffffe000201d60:	00000593          	li	a1,0
ffffffe000201d64:	53525537          	lui	a0,0x53525
ffffffe000201d68:	35450513          	addi	a0,a0,852 # 53525354 <PHY_SIZE+0x4b525354>
ffffffe000201d6c:	e85ff0ef          	jal	ffffffe000201bf0 <sbi_ecall>
ffffffe000201d70:	00050713          	mv	a4,a0
ffffffe000201d74:	00058793          	mv	a5,a1
ffffffe000201d78:	fce43823          	sd	a4,-48(s0)
ffffffe000201d7c:	fcf43c23          	sd	a5,-40(s0)
ffffffe000201d80:	fd043703          	ld	a4,-48(s0)
ffffffe000201d84:	fd843783          	ld	a5,-40(s0)
ffffffe000201d88:	00070913          	mv	s2,a4
ffffffe000201d8c:	00078993          	mv	s3,a5
ffffffe000201d90:	00090713          	mv	a4,s2
ffffffe000201d94:	00098793          	mv	a5,s3
        0x0,          // System Reset function
        reset_type,
        reset_reason,
        0, 0, 0, 0
    );
}
ffffffe000201d98:	00070513          	mv	a0,a4
ffffffe000201d9c:	00078593          	mv	a1,a5
ffffffe000201da0:	03813083          	ld	ra,56(sp)
ffffffe000201da4:	03013403          	ld	s0,48(sp)
ffffffe000201da8:	02813903          	ld	s2,40(sp)
ffffffe000201dac:	02013983          	ld	s3,32(sp)
ffffffe000201db0:	04010113          	addi	sp,sp,64
ffffffe000201db4:	00008067          	ret

ffffffe000201db8 <sbi_set_timer>:

struct sbiret sbi_set_timer(uint64_t stime_value) {
ffffffe000201db8:	fc010113          	addi	sp,sp,-64
ffffffe000201dbc:	02113c23          	sd	ra,56(sp)
ffffffe000201dc0:	02813823          	sd	s0,48(sp)
ffffffe000201dc4:	03213423          	sd	s2,40(sp)
ffffffe000201dc8:	03313023          	sd	s3,32(sp)
ffffffe000201dcc:	04010413          	addi	s0,sp,64
ffffffe000201dd0:	fca43423          	sd	a0,-56(s0)
    return sbi_ecall(
ffffffe000201dd4:	00000893          	li	a7,0
ffffffe000201dd8:	00000813          	li	a6,0
ffffffe000201ddc:	00000793          	li	a5,0
ffffffe000201de0:	00000713          	li	a4,0
ffffffe000201de4:	00000693          	li	a3,0
ffffffe000201de8:	fc843603          	ld	a2,-56(s0)
ffffffe000201dec:	00000593          	li	a1,0
ffffffe000201df0:	54495537          	lui	a0,0x54495
ffffffe000201df4:	d4550513          	addi	a0,a0,-699 # 54494d45 <PHY_SIZE+0x4c494d45>
ffffffe000201df8:	df9ff0ef          	jal	ffffffe000201bf0 <sbi_ecall>
ffffffe000201dfc:	00050713          	mv	a4,a0
ffffffe000201e00:	00058793          	mv	a5,a1
ffffffe000201e04:	fce43823          	sd	a4,-48(s0)
ffffffe000201e08:	fcf43c23          	sd	a5,-40(s0)
ffffffe000201e0c:	fd043703          	ld	a4,-48(s0)
ffffffe000201e10:	fd843783          	ld	a5,-40(s0)
ffffffe000201e14:	00070913          	mv	s2,a4
ffffffe000201e18:	00078993          	mv	s3,a5
ffffffe000201e1c:	00090713          	mv	a4,s2
ffffffe000201e20:	00098793          	mv	a5,s3
        0x54494D45,
        0,
        stime_value,
        0, 0, 0, 0, 0
        );
}
ffffffe000201e24:	00070513          	mv	a0,a4
ffffffe000201e28:	00078593          	mv	a1,a5
ffffffe000201e2c:	03813083          	ld	ra,56(sp)
ffffffe000201e30:	03013403          	ld	s0,48(sp)
ffffffe000201e34:	02813903          	ld	s2,40(sp)
ffffffe000201e38:	02013983          	ld	s3,32(sp)
ffffffe000201e3c:	04010113          	addi	sp,sp,64
ffffffe000201e40:	00008067          	ret

ffffffe000201e44 <sbi_debug_console_read>:

struct sbiret sbi_debug_console_read(uint64_t num_bytes, uint64_t base_addr_lo, uint64_t base_addr_hi) {
ffffffe000201e44:	fb010113          	addi	sp,sp,-80
ffffffe000201e48:	04113423          	sd	ra,72(sp)
ffffffe000201e4c:	04813023          	sd	s0,64(sp)
ffffffe000201e50:	03213c23          	sd	s2,56(sp)
ffffffe000201e54:	03313823          	sd	s3,48(sp)
ffffffe000201e58:	05010413          	addi	s0,sp,80
ffffffe000201e5c:	fca43423          	sd	a0,-56(s0)
ffffffe000201e60:	fcb43023          	sd	a1,-64(s0)
ffffffe000201e64:	fac43c23          	sd	a2,-72(s0)
    return sbi_ecall(
ffffffe000201e68:	00000893          	li	a7,0
ffffffe000201e6c:	00000813          	li	a6,0
ffffffe000201e70:	00000793          	li	a5,0
ffffffe000201e74:	fb843703          	ld	a4,-72(s0)
ffffffe000201e78:	fc043683          	ld	a3,-64(s0)
ffffffe000201e7c:	fc843603          	ld	a2,-56(s0)
ffffffe000201e80:	00100593          	li	a1,1
ffffffe000201e84:	44424537          	lui	a0,0x44424
ffffffe000201e88:	34e50513          	addi	a0,a0,846 # 4442434e <PHY_SIZE+0x3c42434e>
ffffffe000201e8c:	d65ff0ef          	jal	ffffffe000201bf0 <sbi_ecall>
ffffffe000201e90:	00050713          	mv	a4,a0
ffffffe000201e94:	00058793          	mv	a5,a1
ffffffe000201e98:	fce43823          	sd	a4,-48(s0)
ffffffe000201e9c:	fcf43c23          	sd	a5,-40(s0)
ffffffe000201ea0:	fd043703          	ld	a4,-48(s0)
ffffffe000201ea4:	fd843783          	ld	a5,-40(s0)
ffffffe000201ea8:	00070913          	mv	s2,a4
ffffffe000201eac:	00078993          	mv	s3,a5
ffffffe000201eb0:	00090713          	mv	a4,s2
ffffffe000201eb4:	00098793          	mv	a5,s3
	num_bytes,
	base_addr_lo,
	base_addr_hi,
	0, 0, 0
	);
}
ffffffe000201eb8:	00070513          	mv	a0,a4
ffffffe000201ebc:	00078593          	mv	a1,a5
ffffffe000201ec0:	04813083          	ld	ra,72(sp)
ffffffe000201ec4:	04013403          	ld	s0,64(sp)
ffffffe000201ec8:	03813903          	ld	s2,56(sp)
ffffffe000201ecc:	03013983          	ld	s3,48(sp)
ffffffe000201ed0:	05010113          	addi	sp,sp,80
ffffffe000201ed4:	00008067          	ret

ffffffe000201ed8 <sys_write>:
#include "printk.h"
#include "proc.h"
#include "fs.h"

int64_t sys_write(unsigned int fd, const char *buf, size_t count)
{
ffffffe000201ed8:	fc010113          	addi	sp,sp,-64
ffffffe000201edc:	02113c23          	sd	ra,56(sp)
ffffffe000201ee0:	02813823          	sd	s0,48(sp)
ffffffe000201ee4:	04010413          	addi	s0,sp,64
ffffffe000201ee8:	00050793          	mv	a5,a0
ffffffe000201eec:	fcb43823          	sd	a1,-48(s0)
ffffffe000201ef0:	fcc43423          	sd	a2,-56(s0)
ffffffe000201ef4:	fcf42e23          	sw	a5,-36(s0)
    int64_t ret;
    struct file *file = &(current->files->fd_array[fd]);
ffffffe000201ef8:	0000b797          	auipc	a5,0xb
ffffffe000201efc:	11878793          	addi	a5,a5,280 # ffffffe00020d010 <current>
ffffffe000201f00:	0007b783          	ld	a5,0(a5)
ffffffe000201f04:	0b87b683          	ld	a3,184(a5)
ffffffe000201f08:	fdc46703          	lwu	a4,-36(s0)
ffffffe000201f0c:	00070793          	mv	a5,a4
ffffffe000201f10:	00479793          	slli	a5,a5,0x4
ffffffe000201f14:	00e787b3          	add	a5,a5,a4
ffffffe000201f18:	00379793          	slli	a5,a5,0x3
ffffffe000201f1c:	00f687b3          	add	a5,a3,a5
ffffffe000201f20:	fef43423          	sd	a5,-24(s0)
    if (file->opened == 0) {
ffffffe000201f24:	fe843783          	ld	a5,-24(s0)
ffffffe000201f28:	0007a783          	lw	a5,0(a5)
ffffffe000201f2c:	00079c63          	bnez	a5,ffffffe000201f44 <sys_write+0x6c>
	printk("file not opened\n");
ffffffe000201f30:	00004517          	auipc	a0,0x4
ffffffe000201f34:	38050513          	addi	a0,a0,896 # ffffffe0002062b0 <_srodata+0x2b0>
ffffffe000201f38:	281010ef          	jal	ffffffe0002039b8 <printk>
	return ERROR_FILE_NOT_OPEN;
ffffffe000201f3c:	0ff00793          	li	a5,255
ffffffe000201f40:	03c0006f          	j	ffffffe000201f7c <sys_write+0xa4>
    } else {
	if (file->perms & FILE_WRITABLE) {
ffffffe000201f44:	fe843783          	ld	a5,-24(s0)
ffffffe000201f48:	0047a783          	lw	a5,4(a5)
ffffffe000201f4c:	0027f793          	andi	a5,a5,2
ffffffe000201f50:	0007879b          	sext.w	a5,a5
ffffffe000201f54:	02078463          	beqz	a5,ffffffe000201f7c <sys_write+0xa4>
	ret = file->write(file, buf, count);
ffffffe000201f58:	fe843783          	ld	a5,-24(s0)
ffffffe000201f5c:	0287b783          	ld	a5,40(a5)
ffffffe000201f60:	fc843603          	ld	a2,-56(s0)
ffffffe000201f64:	fd043583          	ld	a1,-48(s0)
ffffffe000201f68:	fe843503          	ld	a0,-24(s0)
ffffffe000201f6c:	000780e7          	jalr	a5
ffffffe000201f70:	fea43023          	sd	a0,-32(s0)
	return ret;
ffffffe000201f74:	fe043783          	ld	a5,-32(s0)
ffffffe000201f78:	0040006f          	j	ffffffe000201f7c <sys_write+0xa4>
    	}
    }
}
ffffffe000201f7c:	00078513          	mv	a0,a5
ffffffe000201f80:	03813083          	ld	ra,56(sp)
ffffffe000201f84:	03013403          	ld	s0,48(sp)
ffffffe000201f88:	04010113          	addi	sp,sp,64
ffffffe000201f8c:	00008067          	ret

ffffffe000201f90 <sys_getpid>:

int64_t sys_getpid(void)
{
ffffffe000201f90:	ff010113          	addi	sp,sp,-16
ffffffe000201f94:	00813423          	sd	s0,8(sp)
ffffffe000201f98:	01010413          	addi	s0,sp,16
    return (int64_t)current->pid;
ffffffe000201f9c:	0000b797          	auipc	a5,0xb
ffffffe000201fa0:	07478793          	addi	a5,a5,116 # ffffffe00020d010 <current>
ffffffe000201fa4:	0007b783          	ld	a5,0(a5)
ffffffe000201fa8:	0187b783          	ld	a5,24(a5)
}
ffffffe000201fac:	00078513          	mv	a0,a5
ffffffe000201fb0:	00813403          	ld	s0,8(sp)
ffffffe000201fb4:	01010113          	addi	sp,sp,16
ffffffe000201fb8:	00008067          	ret

ffffffe000201fbc <sys_read>:

int64_t sys_read(unsigned int fd, char *buf, size_t count) {
ffffffe000201fbc:	fc010113          	addi	sp,sp,-64
ffffffe000201fc0:	02113c23          	sd	ra,56(sp)
ffffffe000201fc4:	02813823          	sd	s0,48(sp)
ffffffe000201fc8:	04010413          	addi	s0,sp,64
ffffffe000201fcc:	00050793          	mv	a5,a0
ffffffe000201fd0:	fcb43823          	sd	a1,-48(s0)
ffffffe000201fd4:	fcc43423          	sd	a2,-56(s0)
ffffffe000201fd8:	fcf42e23          	sw	a5,-36(s0)
    int64_t ret;
    struct file *file = &(current->files->fd_array[fd]);
ffffffe000201fdc:	0000b797          	auipc	a5,0xb
ffffffe000201fe0:	03478793          	addi	a5,a5,52 # ffffffe00020d010 <current>
ffffffe000201fe4:	0007b783          	ld	a5,0(a5)
ffffffe000201fe8:	0b87b683          	ld	a3,184(a5)
ffffffe000201fec:	fdc46703          	lwu	a4,-36(s0)
ffffffe000201ff0:	00070793          	mv	a5,a4
ffffffe000201ff4:	00479793          	slli	a5,a5,0x4
ffffffe000201ff8:	00e787b3          	add	a5,a5,a4
ffffffe000201ffc:	00379793          	slli	a5,a5,0x3
ffffffe000202000:	00f687b3          	add	a5,a3,a5
ffffffe000202004:	fef43423          	sd	a5,-24(s0)
    if (file->opened == 0) {
ffffffe000202008:	fe843783          	ld	a5,-24(s0)
ffffffe00020200c:	0007a783          	lw	a5,0(a5)
ffffffe000202010:	00079c63          	bnez	a5,ffffffe000202028 <sys_read+0x6c>
	printk("file not opened\n");
ffffffe000202014:	00004517          	auipc	a0,0x4
ffffffe000202018:	29c50513          	addi	a0,a0,668 # ffffffe0002062b0 <_srodata+0x2b0>
ffffffe00020201c:	19d010ef          	jal	ffffffe0002039b8 <printk>
	return ERROR_FILE_NOT_OPEN;
ffffffe000202020:	0ff00793          	li	a5,255
ffffffe000202024:	03c0006f          	j	ffffffe000202060 <sys_read+0xa4>
    } else {
	if (file->perms & FILE_READABLE) {
ffffffe000202028:	fe843783          	ld	a5,-24(s0)
ffffffe00020202c:	0047a783          	lw	a5,4(a5)
ffffffe000202030:	0017f793          	andi	a5,a5,1
ffffffe000202034:	0007879b          	sext.w	a5,a5
ffffffe000202038:	02078463          	beqz	a5,ffffffe000202060 <sys_read+0xa4>
	    ret = file->read(file, buf, count);
ffffffe00020203c:	fe843783          	ld	a5,-24(s0)
ffffffe000202040:	0307b783          	ld	a5,48(a5)
ffffffe000202044:	fc843603          	ld	a2,-56(s0)
ffffffe000202048:	fd043583          	ld	a1,-48(s0)
ffffffe00020204c:	fe843503          	ld	a0,-24(s0)
ffffffe000202050:	000780e7          	jalr	a5
ffffffe000202054:	fea43023          	sd	a0,-32(s0)
	    return ret;
ffffffe000202058:	fe043783          	ld	a5,-32(s0)
ffffffe00020205c:	0040006f          	j	ffffffe000202060 <sys_read+0xa4>
	}
    }
}
ffffffe000202060:	00078513          	mv	a0,a5
ffffffe000202064:	03813083          	ld	ra,56(sp)
ffffffe000202068:	03013403          	ld	s0,48(sp)
ffffffe00020206c:	04010113          	addi	sp,sp,64
ffffffe000202070:	00008067          	ret

ffffffe000202074 <page_fault_error>:

void clock_set_next_event(void);

static void page_fault_error(uint64_t cause, uint64_t sepc, uint64_t stval,
                             const char *reason)
{
ffffffe000202074:	fd010113          	addi	sp,sp,-48
ffffffe000202078:	02113423          	sd	ra,40(sp)
ffffffe00020207c:	02813023          	sd	s0,32(sp)
ffffffe000202080:	03010413          	addi	s0,sp,48
ffffffe000202084:	fea43423          	sd	a0,-24(s0)
ffffffe000202088:	feb43023          	sd	a1,-32(s0)
ffffffe00020208c:	fcc43c23          	sd	a2,-40(s0)
ffffffe000202090:	fcd43823          	sd	a3,-48(s0)
    printk("page fault error: %s, cause=%lu, sepc=%lx, stval=%lx\n",
ffffffe000202094:	fd843703          	ld	a4,-40(s0)
ffffffe000202098:	fe043683          	ld	a3,-32(s0)
ffffffe00020209c:	fe843603          	ld	a2,-24(s0)
ffffffe0002020a0:	fd043583          	ld	a1,-48(s0)
ffffffe0002020a4:	00004517          	auipc	a0,0x4
ffffffe0002020a8:	22450513          	addi	a0,a0,548 # ffffffe0002062c8 <_srodata+0x2c8>
ffffffe0002020ac:	10d010ef          	jal	ffffffe0002039b8 <printk>
           reason, cause, sepc, stval);

    while (1) {
ffffffe0002020b0:	00000013          	nop
ffffffe0002020b4:	ffdff06f          	j	ffffffe0002020b0 <page_fault_error+0x3c>

ffffffe0002020b8 <do_page_fault>:
    }
}

void do_page_fault(struct pt_regs *regs)
{
ffffffe0002020b8:	f6010113          	addi	sp,sp,-160
ffffffe0002020bc:	08113c23          	sd	ra,152(sp)
ffffffe0002020c0:	08813823          	sd	s0,144(sp)
ffffffe0002020c4:	0a010413          	addi	s0,sp,160
ffffffe0002020c8:	f6a43423          	sd	a0,-152(s0)
    uint64_t scause;
    uint64_t stval;

    asm volatile("csrr %0, scause" : "=r"(scause));
ffffffe0002020cc:	142027f3          	csrr	a5,scause
ffffffe0002020d0:	fef43023          	sd	a5,-32(s0)
    asm volatile("csrr %0, stval" : "=r"(stval));
ffffffe0002020d4:	143027f3          	csrr	a5,stval
ffffffe0002020d8:	fcf43c23          	sd	a5,-40(s0)

    uint64_t cause = scause & 0x7fffffffffffffffUL;
ffffffe0002020dc:	fe043703          	ld	a4,-32(s0)
ffffffe0002020e0:	fff00793          	li	a5,-1
ffffffe0002020e4:	0017d793          	srli	a5,a5,0x1
ffffffe0002020e8:	00f777b3          	and	a5,a4,a5
ffffffe0002020ec:	fcf43823          	sd	a5,-48(s0)
    uint64_t bad_address = stval;
ffffffe0002020f0:	fd843783          	ld	a5,-40(s0)
ffffffe0002020f4:	fcf43423          	sd	a5,-56(s0)
    printk("[PF] pid=%lu cause=%lu pc=%lx addr=%lx\n",
       current->pid, cause, regs->sepc, bad_address);
ffffffe0002020f8:	0000b797          	auipc	a5,0xb
ffffffe0002020fc:	f1878793          	addi	a5,a5,-232 # ffffffe00020d010 <current>
ffffffe000202100:	0007b783          	ld	a5,0(a5)
    printk("[PF] pid=%lu cause=%lu pc=%lx addr=%lx\n",
ffffffe000202104:	0187b583          	ld	a1,24(a5)
ffffffe000202108:	f6843783          	ld	a5,-152(s0)
ffffffe00020210c:	1007b783          	ld	a5,256(a5)
ffffffe000202110:	fc843703          	ld	a4,-56(s0)
ffffffe000202114:	00078693          	mv	a3,a5
ffffffe000202118:	fd043603          	ld	a2,-48(s0)
ffffffe00020211c:	00004517          	auipc	a0,0x4
ffffffe000202120:	1e450513          	addi	a0,a0,484 # ffffffe000206300 <_srodata+0x300>
ffffffe000202124:	095010ef          	jal	ffffffe0002039b8 <printk>

    struct vm_area_struct *vma =
        find_vma(&current->mm, bad_address);
ffffffe000202128:	0000b797          	auipc	a5,0xb
ffffffe00020212c:	ee878793          	addi	a5,a5,-280 # ffffffe00020d010 <current>
ffffffe000202130:	0007b783          	ld	a5,0(a5)
ffffffe000202134:	0b078793          	addi	a5,a5,176
ffffffe000202138:	fc843583          	ld	a1,-56(s0)
ffffffe00020213c:	00078513          	mv	a0,a5
ffffffe000202140:	b58ff0ef          	jal	ffffffe000201498 <find_vma>
ffffffe000202144:	fca43023          	sd	a0,-64(s0)

    if (vma == NULL) {
ffffffe000202148:	fc043783          	ld	a5,-64(s0)
ffffffe00020214c:	02079263          	bnez	a5,ffffffe000202170 <do_page_fault+0xb8>
        page_fault_error(cause, regs->sepc, bad_address,
ffffffe000202150:	f6843783          	ld	a5,-152(s0)
ffffffe000202154:	1007b783          	ld	a5,256(a5)
ffffffe000202158:	00004697          	auipc	a3,0x4
ffffffe00020215c:	1d068693          	addi	a3,a3,464 # ffffffe000206328 <_srodata+0x328>
ffffffe000202160:	fc843603          	ld	a2,-56(s0)
ffffffe000202164:	00078593          	mv	a1,a5
ffffffe000202168:	fd043503          	ld	a0,-48(s0)
ffffffe00020216c:	f09ff0ef          	jal	ffffffe000202074 <page_fault_error>
                         "address is outside all VMAs");
    }

    // Check that the VMA permits the access that caused the fault.
    if ((cause == 12 && !(vma->vm_flags & VM_EXEC)) ||
ffffffe000202170:	fd043703          	ld	a4,-48(s0)
ffffffe000202174:	00c00793          	li	a5,12
ffffffe000202178:	00f71a63          	bne	a4,a5,ffffffe00020218c <do_page_fault+0xd4>
ffffffe00020217c:	fc043783          	ld	a5,-64(s0)
ffffffe000202180:	0287b783          	ld	a5,40(a5)
ffffffe000202184:	0087f793          	andi	a5,a5,8
ffffffe000202188:	02078e63          	beqz	a5,ffffffe0002021c4 <do_page_fault+0x10c>
ffffffe00020218c:	fd043703          	ld	a4,-48(s0)
ffffffe000202190:	00d00793          	li	a5,13
ffffffe000202194:	00f71a63          	bne	a4,a5,ffffffe0002021a8 <do_page_fault+0xf0>
        (cause == 13 && !(vma->vm_flags & VM_READ)) ||
ffffffe000202198:	fc043783          	ld	a5,-64(s0)
ffffffe00020219c:	0287b783          	ld	a5,40(a5)
ffffffe0002021a0:	0027f793          	andi	a5,a5,2
ffffffe0002021a4:	02078063          	beqz	a5,ffffffe0002021c4 <do_page_fault+0x10c>
ffffffe0002021a8:	fd043703          	ld	a4,-48(s0)
ffffffe0002021ac:	00f00793          	li	a5,15
ffffffe0002021b0:	02f71a63          	bne	a4,a5,ffffffe0002021e4 <do_page_fault+0x12c>
        (cause == 15 && !(vma->vm_flags & VM_WRITE))) {
ffffffe0002021b4:	fc043783          	ld	a5,-64(s0)
ffffffe0002021b8:	0287b783          	ld	a5,40(a5)
ffffffe0002021bc:	0047f793          	andi	a5,a5,4
ffffffe0002021c0:	02079263          	bnez	a5,ffffffe0002021e4 <do_page_fault+0x12c>
        page_fault_error(cause, regs->sepc, bad_address,
ffffffe0002021c4:	f6843783          	ld	a5,-152(s0)
ffffffe0002021c8:	1007b783          	ld	a5,256(a5)
ffffffe0002021cc:	00004697          	auipc	a3,0x4
ffffffe0002021d0:	17c68693          	addi	a3,a3,380 # ffffffe000206348 <_srodata+0x348>
ffffffe0002021d4:	fc843603          	ld	a2,-56(s0)
ffffffe0002021d8:	00078593          	mv	a1,a5
ffffffe0002021dc:	fd043503          	ld	a0,-48(s0)
ffffffe0002021e0:	e95ff0ef          	jal	ffffffe000202074 <page_fault_error>
                         "access not permitted by VMA");
    }

    // Allocate and zero the faulting page.
    uint64_t page_va = PGROUNDDOWN(bad_address);
ffffffe0002021e4:	fc843703          	ld	a4,-56(s0)
ffffffe0002021e8:	fffff7b7          	lui	a5,0xfffff
ffffffe0002021ec:	00f777b3          	and	a5,a4,a5
ffffffe0002021f0:	faf43c23          	sd	a5,-72(s0)
    void *page = alloc_page();
ffffffe0002021f4:	f9cfe0ef          	jal	ffffffe000200990 <alloc_page>
ffffffe0002021f8:	faa43823          	sd	a0,-80(s0)

    if (page == NULL) {
ffffffe0002021fc:	fb043783          	ld	a5,-80(s0)
ffffffe000202200:	02079263          	bnez	a5,ffffffe000202224 <do_page_fault+0x16c>
        page_fault_error(cause, regs->sepc, bad_address,
ffffffe000202204:	f6843783          	ld	a5,-152(s0)
ffffffe000202208:	1007b783          	ld	a5,256(a5) # fffffffffffff100 <VM_END+0xfffff100>
ffffffe00020220c:	00004697          	auipc	a3,0x4
ffffffe000202210:	15c68693          	addi	a3,a3,348 # ffffffe000206368 <_srodata+0x368>
ffffffe000202214:	fc843603          	ld	a2,-56(s0)
ffffffe000202218:	00078593          	mv	a1,a5
ffffffe00020221c:	fd043503          	ld	a0,-48(s0)
ffffffe000202220:	e55ff0ef          	jal	ffffffe000202074 <page_fault_error>
                         "could not allocate page");
    }

    memset(page, 0, PGSIZE);
ffffffe000202224:	00001637          	lui	a2,0x1
ffffffe000202228:	00000593          	li	a1,0
ffffffe00020222c:	fb043503          	ld	a0,-80(s0)
ffffffe000202230:	0a9010ef          	jal	ffffffe000203ad8 <memset>

    // For ELF-backed VMAs, copy the part of the segment that overlaps
    // this page's file-backed range. The rest stays zero-filled.
    if (!(vma->vm_flags & VM_ANON)) {
ffffffe000202234:	fc043783          	ld	a5,-64(s0)
ffffffe000202238:	0287b783          	ld	a5,40(a5)
ffffffe00020223c:	0017f793          	andi	a5,a5,1
ffffffe000202240:	0c079863          	bnez	a5,ffffffe000202310 <do_page_fault+0x258>
        uint64_t page_end = page_va + PGSIZE;
ffffffe000202244:	fb843703          	ld	a4,-72(s0)
ffffffe000202248:	000017b7          	lui	a5,0x1
ffffffe00020224c:	00f707b3          	add	a5,a4,a5
ffffffe000202250:	faf43423          	sd	a5,-88(s0)
        uint64_t file_end = vma->vm_start + vma->vm_filesz;
ffffffe000202254:	fc043783          	ld	a5,-64(s0)
ffffffe000202258:	0087b703          	ld	a4,8(a5) # 1008 <PGSIZE+0x8>
ffffffe00020225c:	fc043783          	ld	a5,-64(s0)
ffffffe000202260:	0387b783          	ld	a5,56(a5)
ffffffe000202264:	00f707b3          	add	a5,a4,a5
ffffffe000202268:	faf43023          	sd	a5,-96(s0)

        uint64_t copy_start =
            (page_va > vma->vm_start) ? page_va : vma->vm_start;
ffffffe00020226c:	fc043783          	ld	a5,-64(s0)
ffffffe000202270:	0087b703          	ld	a4,8(a5)
        uint64_t copy_start =
ffffffe000202274:	fb843783          	ld	a5,-72(s0)
ffffffe000202278:	00e7f463          	bgeu	a5,a4,ffffffe000202280 <do_page_fault+0x1c8>
ffffffe00020227c:	00070793          	mv	a5,a4
ffffffe000202280:	f8f43c23          	sd	a5,-104(s0)
        uint64_t copy_end =
ffffffe000202284:	fa843703          	ld	a4,-88(s0)
ffffffe000202288:	fa043783          	ld	a5,-96(s0)
ffffffe00020228c:	00f77463          	bgeu	a4,a5,ffffffe000202294 <do_page_fault+0x1dc>
ffffffe000202290:	00070793          	mv	a5,a4
ffffffe000202294:	f8f43823          	sd	a5,-112(s0)
            (page_end < file_end) ? page_end : file_end;

        if (copy_start < copy_end) {
ffffffe000202298:	f9843703          	ld	a4,-104(s0)
ffffffe00020229c:	f9043783          	ld	a5,-112(s0)
ffffffe0002022a0:	06f77863          	bgeu	a4,a5,ffffffe000202310 <do_page_fault+0x258>
            uint64_t source_offset =
                vma->vm_pgoff + (copy_start - vma->vm_start);
ffffffe0002022a4:	fc043783          	ld	a5,-64(s0)
ffffffe0002022a8:	0307b703          	ld	a4,48(a5)
ffffffe0002022ac:	fc043783          	ld	a5,-64(s0)
ffffffe0002022b0:	0087b783          	ld	a5,8(a5)
ffffffe0002022b4:	f9843683          	ld	a3,-104(s0)
ffffffe0002022b8:	40f687b3          	sub	a5,a3,a5
            uint64_t source_offset =
ffffffe0002022bc:	00f707b3          	add	a5,a4,a5
ffffffe0002022c0:	f8f43423          	sd	a5,-120(s0)
            uint64_t dest_offset = copy_start - page_va;
ffffffe0002022c4:	f9843703          	ld	a4,-104(s0)
ffffffe0002022c8:	fb843783          	ld	a5,-72(s0)
ffffffe0002022cc:	40f707b3          	sub	a5,a4,a5
ffffffe0002022d0:	f8f43023          	sd	a5,-128(s0)
            uint64_t copy_len = copy_end - copy_start;
ffffffe0002022d4:	f9043703          	ld	a4,-112(s0)
ffffffe0002022d8:	f9843783          	ld	a5,-104(s0)
ffffffe0002022dc:	40f707b3          	sub	a5,a4,a5
ffffffe0002022e0:	f6f43c23          	sd	a5,-136(s0)

            memcpy((char *)page + dest_offset,
ffffffe0002022e4:	fb043703          	ld	a4,-80(s0)
ffffffe0002022e8:	f8043783          	ld	a5,-128(s0)
ffffffe0002022ec:	00f706b3          	add	a3,a4,a5
ffffffe0002022f0:	f8843703          	ld	a4,-120(s0)
ffffffe0002022f4:	00007797          	auipc	a5,0x7
ffffffe0002022f8:	d0c78793          	addi	a5,a5,-756 # ffffffe000209000 <_sramdisk>
ffffffe0002022fc:	00f707b3          	add	a5,a4,a5
ffffffe000202300:	f7843603          	ld	a2,-136(s0)
ffffffe000202304:	00078593          	mv	a1,a5
ffffffe000202308:	00068513          	mv	a0,a3
ffffffe00020230c:	03d010ef          	jal	ffffffe000203b48 <memcpy>
                   copy_len);
        }
    }

    // Convert VMA permissions to PTE permissions.
    uint64_t perm = PTE_V | PTE_U;
ffffffe000202310:	01100793          	li	a5,17
ffffffe000202314:	fef43423          	sd	a5,-24(s0)

    if (vma->vm_flags & VM_READ)  perm |= PTE_R;
ffffffe000202318:	fc043783          	ld	a5,-64(s0)
ffffffe00020231c:	0287b783          	ld	a5,40(a5)
ffffffe000202320:	0027f793          	andi	a5,a5,2
ffffffe000202324:	00078863          	beqz	a5,ffffffe000202334 <do_page_fault+0x27c>
ffffffe000202328:	fe843783          	ld	a5,-24(s0)
ffffffe00020232c:	0027e793          	ori	a5,a5,2
ffffffe000202330:	fef43423          	sd	a5,-24(s0)
    if (vma->vm_flags & VM_WRITE) perm |= PTE_W;
ffffffe000202334:	fc043783          	ld	a5,-64(s0)
ffffffe000202338:	0287b783          	ld	a5,40(a5)
ffffffe00020233c:	0047f793          	andi	a5,a5,4
ffffffe000202340:	00078863          	beqz	a5,ffffffe000202350 <do_page_fault+0x298>
ffffffe000202344:	fe843783          	ld	a5,-24(s0)
ffffffe000202348:	0047e793          	ori	a5,a5,4
ffffffe00020234c:	fef43423          	sd	a5,-24(s0)
    if (vma->vm_flags & VM_EXEC)  perm |= PTE_X;
ffffffe000202350:	fc043783          	ld	a5,-64(s0)
ffffffe000202354:	0287b783          	ld	a5,40(a5)
ffffffe000202358:	0087f793          	andi	a5,a5,8
ffffffe00020235c:	00078863          	beqz	a5,ffffffe00020236c <do_page_fault+0x2b4>
ffffffe000202360:	fe843783          	ld	a5,-24(s0)
ffffffe000202364:	0087e793          	ori	a5,a5,8
ffffffe000202368:	fef43423          	sd	a5,-24(s0)

    // alloc_page() returns a kernel virtual address; create_mapping()
    // expects a physical address.
    uint64_t page_pa = (uint64_t)page - PA2VA_OFFSET;
ffffffe00020236c:	fb043703          	ld	a4,-80(s0)
ffffffe000202370:	04100793          	li	a5,65
ffffffe000202374:	01f79793          	slli	a5,a5,0x1f
ffffffe000202378:	00f707b3          	add	a5,a4,a5
ffffffe00020237c:	f6f43823          	sd	a5,-144(s0)

    create_mapping(current->pgd, page_va, page_pa, PGSIZE, perm);
ffffffe000202380:	0000b797          	auipc	a5,0xb
ffffffe000202384:	c9078793          	addi	a5,a5,-880 # ffffffe00020d010 <current>
ffffffe000202388:	0007b783          	ld	a5,0(a5)
ffffffe00020238c:	0a87b783          	ld	a5,168(a5)
ffffffe000202390:	fe843703          	ld	a4,-24(s0)
ffffffe000202394:	000016b7          	lui	a3,0x1
ffffffe000202398:	f7043603          	ld	a2,-144(s0)
ffffffe00020239c:	fb843583          	ld	a1,-72(s0)
ffffffe0002023a0:	00078513          	mv	a0,a5
ffffffe0002023a4:	468000ef          	jal	ffffffe00020280c <create_mapping>
    printk("[PF] mapped va=%lx pa=%lx perm=%lx\n",
ffffffe0002023a8:	fe843683          	ld	a3,-24(s0)
ffffffe0002023ac:	f7043603          	ld	a2,-144(s0)
ffffffe0002023b0:	fb843583          	ld	a1,-72(s0)
ffffffe0002023b4:	00004517          	auipc	a0,0x4
ffffffe0002023b8:	fcc50513          	addi	a0,a0,-52 # ffffffe000206380 <_srodata+0x380>
ffffffe0002023bc:	5fc010ef          	jal	ffffffe0002039b8 <printk>
       page_va, page_pa, perm);
    // Leave regs->sepc unchanged so the faulting instruction is retried.
}
ffffffe0002023c0:	00000013          	nop
ffffffe0002023c4:	09813083          	ld	ra,152(sp)
ffffffe0002023c8:	09013403          	ld	s0,144(sp)
ffffffe0002023cc:	0a010113          	addi	sp,sp,160
ffffffe0002023d0:	00008067          	ret

ffffffe0002023d4 <trap_handler>:

void trap_handler(uint64_t scause, uint64_t sepc, struct pt_regs *regs) {
ffffffe0002023d4:	fb010113          	addi	sp,sp,-80
ffffffe0002023d8:	04113423          	sd	ra,72(sp)
ffffffe0002023dc:	04813023          	sd	s0,64(sp)
ffffffe0002023e0:	05010413          	addi	s0,sp,80
ffffffe0002023e4:	fca43423          	sd	a0,-56(s0)
ffffffe0002023e8:	fcb43023          	sd	a1,-64(s0)
ffffffe0002023ec:	fac43c23          	sd	a2,-72(s0)
    uint64_t is_interrupt = scause >> 63;
ffffffe0002023f0:	fc843783          	ld	a5,-56(s0)
ffffffe0002023f4:	03f7d793          	srli	a5,a5,0x3f
ffffffe0002023f8:	fef43423          	sd	a5,-24(s0)
    uint64_t cause = scause & 0x7fffffffffffffffUL;
ffffffe0002023fc:	fc843703          	ld	a4,-56(s0)
ffffffe000202400:	fff00793          	li	a5,-1
ffffffe000202404:	0017d793          	srli	a5,a5,0x1
ffffffe000202408:	00f777b3          	and	a5,a4,a5
ffffffe00020240c:	fef43023          	sd	a5,-32(s0)
   
    if (is_interrupt) {
ffffffe000202410:	fe843783          	ld	a5,-24(s0)
ffffffe000202414:	02078a63          	beqz	a5,ffffffe000202448 <trap_handler+0x74>
        if (cause == 5) {  // Supervisor timer interrupt
ffffffe000202418:	fe043703          	ld	a4,-32(s0)
ffffffe00020241c:	00500793          	li	a5,5
ffffffe000202420:	00f71863          	bne	a4,a5,ffffffe000202430 <trap_handler+0x5c>
            clock_set_next_event();
ffffffe000202424:	f09fd0ef          	jal	ffffffe00020032c <clock_set_next_event>
            do_timer();
ffffffe000202428:	8a9fe0ef          	jal	ffffffe000200cd0 <do_timer>
        } else {
            printk("Unexpected interrupt: scause = %lx, sepc = %lx\n",
                   scause, sepc);
        }
        return;
ffffffe00020242c:	1c40006f          	j	ffffffe0002025f0 <trap_handler+0x21c>
            printk("Unexpected interrupt: scause = %lx, sepc = %lx\n",
ffffffe000202430:	fc043603          	ld	a2,-64(s0)
ffffffe000202434:	fc843583          	ld	a1,-56(s0)
ffffffe000202438:	00004517          	auipc	a0,0x4
ffffffe00020243c:	f7050513          	addi	a0,a0,-144 # ffffffe0002063a8 <_srodata+0x3a8>
ffffffe000202440:	578010ef          	jal	ffffffe0002039b8 <printk>
        return;
ffffffe000202444:	1ac0006f          	j	ffffffe0002025f0 <trap_handler+0x21c>
    }

    if (cause == 8) {      // Environment call from U-Mode
ffffffe000202448:	fe043703          	ld	a4,-32(s0)
ffffffe00020244c:	00800793          	li	a5,8
ffffffe000202450:	14f71063          	bne	a4,a5,ffffffe000202590 <trap_handler+0x1bc>
        regs->sepc = sepc;
ffffffe000202454:	fb843783          	ld	a5,-72(s0)
ffffffe000202458:	fc043703          	ld	a4,-64(s0)
ffffffe00020245c:	10e7b023          	sd	a4,256(a5)

        switch (regs->x[17]) {  // a7: syscall number
ffffffe000202460:	fb843783          	ld	a5,-72(s0)
ffffffe000202464:	0887b783          	ld	a5,136(a5)
ffffffe000202468:	0dc00713          	li	a4,220
ffffffe00020246c:	08e78463          	beq	a5,a4,ffffffe0002024f4 <trap_handler+0x120>
ffffffe000202470:	0dc00713          	li	a4,220
ffffffe000202474:	0cf76e63          	bltu	a4,a5,ffffffe000202550 <trap_handler+0x17c>
ffffffe000202478:	0ac00713          	li	a4,172
ffffffe00020247c:	06e78063          	beq	a5,a4,ffffffe0002024dc <trap_handler+0x108>
ffffffe000202480:	0ac00713          	li	a4,172
ffffffe000202484:	0cf76663          	bltu	a4,a5,ffffffe000202550 <trap_handler+0x17c>
ffffffe000202488:	03f00713          	li	a4,63
ffffffe00020248c:	08e78063          	beq	a5,a4,ffffffe00020250c <trap_handler+0x138>
ffffffe000202490:	04000713          	li	a4,64
ffffffe000202494:	0ae79e63          	bne	a5,a4,ffffffe000202550 <trap_handler+0x17c>
        case 64:             // SYS_WRITE
            regs->x[10] = sys_write(
                (unsigned int)regs->x[10],       // a0: fd
ffffffe000202498:	fb843783          	ld	a5,-72(s0)
ffffffe00020249c:	0507b783          	ld	a5,80(a5)
            regs->x[10] = sys_write(
ffffffe0002024a0:	0007871b          	sext.w	a4,a5
                (const char *)regs->x[11],       // a1: buf
ffffffe0002024a4:	fb843783          	ld	a5,-72(s0)
ffffffe0002024a8:	0587b783          	ld	a5,88(a5)
            regs->x[10] = sys_write(
ffffffe0002024ac:	00078693          	mv	a3,a5
                (size_t)regs->x[12]              // a2: count
ffffffe0002024b0:	fb843783          	ld	a5,-72(s0)
ffffffe0002024b4:	0607b783          	ld	a5,96(a5)
            regs->x[10] = sys_write(
ffffffe0002024b8:	00078613          	mv	a2,a5
ffffffe0002024bc:	00068593          	mv	a1,a3
ffffffe0002024c0:	00070513          	mv	a0,a4
ffffffe0002024c4:	a15ff0ef          	jal	ffffffe000201ed8 <sys_write>
ffffffe0002024c8:	00050793          	mv	a5,a0
ffffffe0002024cc:	00078713          	mv	a4,a5
ffffffe0002024d0:	fb843783          	ld	a5,-72(s0)
ffffffe0002024d4:	04e7b823          	sd	a4,80(a5)
            );
            break;
ffffffe0002024d8:	0a00006f          	j	ffffffe000202578 <trap_handler+0x1a4>

        case 172:            // SYS_GETPID
            regs->x[10] = sys_getpid();          // return value in a0
ffffffe0002024dc:	ab5ff0ef          	jal	ffffffe000201f90 <sys_getpid>
ffffffe0002024e0:	00050793          	mv	a5,a0
ffffffe0002024e4:	00078713          	mv	a4,a5
ffffffe0002024e8:	fb843783          	ld	a5,-72(s0)
ffffffe0002024ec:	04e7b823          	sd	a4,80(a5)
            break;
ffffffe0002024f0:	0880006f          	j	ffffffe000202578 <trap_handler+0x1a4>

	case SYS_CLONE:
	   regs->x[10] = do_fork(regs);
ffffffe0002024f4:	fb843503          	ld	a0,-72(s0)
ffffffe0002024f8:	cd0ff0ef          	jal	ffffffe0002019c8 <do_fork>
ffffffe0002024fc:	00050713          	mv	a4,a0
ffffffe000202500:	fb843783          	ld	a5,-72(s0)
ffffffe000202504:	04e7b823          	sd	a4,80(a5)
	   break;
ffffffe000202508:	0700006f          	j	ffffffe000202578 <trap_handler+0x1a4>

	case 63:          //SYS_READ
	    regs->x[10] = sys_read(
               (unsigned int)regs->x[10],
ffffffe00020250c:	fb843783          	ld	a5,-72(s0)
ffffffe000202510:	0507b783          	ld	a5,80(a5)
	    regs->x[10] = sys_read(
ffffffe000202514:	0007871b          	sext.w	a4,a5
	       (char *)regs->x[11],
ffffffe000202518:	fb843783          	ld	a5,-72(s0)
ffffffe00020251c:	0587b783          	ld	a5,88(a5)
	    regs->x[10] = sys_read(
ffffffe000202520:	00078693          	mv	a3,a5
		(size_t)regs->x[12]
ffffffe000202524:	fb843783          	ld	a5,-72(s0)
ffffffe000202528:	0607b783          	ld	a5,96(a5)
	    regs->x[10] = sys_read(
ffffffe00020252c:	00078613          	mv	a2,a5
ffffffe000202530:	00068593          	mv	a1,a3
ffffffe000202534:	00070513          	mv	a0,a4
ffffffe000202538:	a85ff0ef          	jal	ffffffe000201fbc <sys_read>
ffffffe00020253c:	00050793          	mv	a5,a0
ffffffe000202540:	00078713          	mv	a4,a5
ffffffe000202544:	fb843783          	ld	a5,-72(s0)
ffffffe000202548:	04e7b823          	sd	a4,80(a5)
	    );
	    break;
ffffffe00020254c:	02c0006f          	j	ffffffe000202578 <trap_handler+0x1a4>

        default:
            printk("Unknown syscall: %lu\n", regs->x[17]);
ffffffe000202550:	fb843783          	ld	a5,-72(s0)
ffffffe000202554:	0887b783          	ld	a5,136(a5)
ffffffe000202558:	00078593          	mv	a1,a5
ffffffe00020255c:	00004517          	auipc	a0,0x4
ffffffe000202560:	e7c50513          	addi	a0,a0,-388 # ffffffe0002063d8 <_srodata+0x3d8>
ffffffe000202564:	454010ef          	jal	ffffffe0002039b8 <printk>
            regs->x[10] = (uint64_t)-1;
ffffffe000202568:	fb843783          	ld	a5,-72(s0)
ffffffe00020256c:	fff00713          	li	a4,-1
ffffffe000202570:	04e7b823          	sd	a4,80(a5)
            break;
ffffffe000202574:	00000013          	nop
        }

        regs->sepc += 4;     // skip the ecall instruction
ffffffe000202578:	fb843783          	ld	a5,-72(s0)
ffffffe00020257c:	1007b783          	ld	a5,256(a5)
ffffffe000202580:	00478713          	addi	a4,a5,4
ffffffe000202584:	fb843783          	ld	a5,-72(s0)
ffffffe000202588:	10e7b023          	sd	a4,256(a5)
        return;
ffffffe00020258c:	0640006f          	j	ffffffe0002025f0 <trap_handler+0x21c>
    }
    if (cause == 12 || cause == 13 || cause == 15) {
ffffffe000202590:	fe043703          	ld	a4,-32(s0)
ffffffe000202594:	00c00793          	li	a5,12
ffffffe000202598:	00f70e63          	beq	a4,a5,ffffffe0002025b4 <trap_handler+0x1e0>
ffffffe00020259c:	fe043703          	ld	a4,-32(s0)
ffffffe0002025a0:	00d00793          	li	a5,13
ffffffe0002025a4:	00f70863          	beq	a4,a5,ffffffe0002025b4 <trap_handler+0x1e0>
ffffffe0002025a8:	fe043703          	ld	a4,-32(s0)
ffffffe0002025ac:	00f00793          	li	a5,15
ffffffe0002025b0:	00f71e63          	bne	a4,a5,ffffffe0002025cc <trap_handler+0x1f8>
	regs->sepc = sepc;
ffffffe0002025b4:	fb843783          	ld	a5,-72(s0)
ffffffe0002025b8:	fc043703          	ld	a4,-64(s0)
ffffffe0002025bc:	10e7b023          	sd	a4,256(a5)
	do_page_fault(regs);
ffffffe0002025c0:	fb843503          	ld	a0,-72(s0)
ffffffe0002025c4:	af5ff0ef          	jal	ffffffe0002020b8 <do_page_fault>
	return;
ffffffe0002025c8:	0280006f          	j	ffffffe0002025f0 <trap_handler+0x21c>
    }
    uint64_t stval;
    asm volatile("csrr %0, stval" : "=r"(stval));
ffffffe0002025cc:	143027f3          	csrr	a5,stval
ffffffe0002025d0:	fcf43c23          	sd	a5,-40(s0)
    printk("Unexpected trap: scause = %lx, sepc = %lx\n", scause, sepc);
ffffffe0002025d4:	fc043603          	ld	a2,-64(s0)
ffffffe0002025d8:	fc843583          	ld	a1,-56(s0)
ffffffe0002025dc:	00004517          	auipc	a0,0x4
ffffffe0002025e0:	e1450513          	addi	a0,a0,-492 # ffffffe0002063f0 <_srodata+0x3f0>
ffffffe0002025e4:	3d4010ef          	jal	ffffffe0002039b8 <printk>
    while (1) { }
ffffffe0002025e8:	00000013          	nop
ffffffe0002025ec:	ffdff06f          	j	ffffffe0002025e8 <trap_handler+0x214>
}
ffffffe0002025f0:	04813083          	ld	ra,72(sp)
ffffffe0002025f4:	04013403          	ld	s0,64(sp)
ffffffe0002025f8:	05010113          	addi	sp,sp,80
ffffffe0002025fc:	00008067          	ret

ffffffe000202600 <setup_vm>:
extern char _stext[], _etext[], _srodata[], _erodata[];

#define EARLY_PERM (PTE_V | PTE_R | PTE_W | PTE_X)
#define EARLY_PAGE (1UL << 30) // 1GiB

void setup_vm() {
ffffffe000202600:	fc010113          	addi	sp,sp,-64
ffffffe000202604:	02113c23          	sd	ra,56(sp)
ffffffe000202608:	02813823          	sd	s0,48(sp)
ffffffe00020260c:	04010413          	addi	s0,sp,64
     *     so we only use the root page table, with each root entry corresponding to a 1 GiB region.
     * 3. Set the Page Table Entry permission bits V | R | W | X to 1.
    **/

    //Clear all root page-table entries
    memset(early_pgtbl, 0, sizeof(early_pgtbl));
ffffffe000202610:	00001637          	lui	a2,0x1
ffffffe000202614:	00000593          	li	a1,0
ffffffe000202618:	0000c517          	auipc	a0,0xc
ffffffe00020261c:	9e850513          	addi	a0,a0,-1560 # ffffffe00020e000 <early_pgtbl>
ffffffe000202620:	4b8010ef          	jal	ffffffe000203ad8 <memset>

    //Map the 1 Gib region starting at  0x80000000 with identity mapping.
    uint64_t pa = PHY_START;
ffffffe000202624:	00100793          	li	a5,1
ffffffe000202628:	01f79793          	slli	a5,a5,0x1f
ffffffe00020262c:	fef43423          	sd	a5,-24(s0)
    uint64_t identity_va = PHY_START;
ffffffe000202630:	00100793          	li	a5,1
ffffffe000202634:	01f79793          	slli	a5,a5,0x1f
ffffffe000202638:	fef43023          	sd	a5,-32(s0)
    uint64_t identity_index = (identity_va >> 30) & 0x1ff;
ffffffe00020263c:	fe043783          	ld	a5,-32(s0)
ffffffe000202640:	01e7d793          	srli	a5,a5,0x1e
ffffffe000202644:	1ff7f793          	andi	a5,a5,511
ffffffe000202648:	fcf43c23          	sd	a5,-40(s0)

    //Map it to the kernel's high virtual address region
    uint64_t direct_va = VM_START;
ffffffe00020264c:	fff00793          	li	a5,-1
ffffffe000202650:	02579793          	slli	a5,a5,0x25
ffffffe000202654:	fcf43823          	sd	a5,-48(s0)
    uint64_t direct_index = (direct_va >> 30) & 0x1ff;
ffffffe000202658:	fd043783          	ld	a5,-48(s0)
ffffffe00020265c:	01e7d793          	srli	a5,a5,0x1e
ffffffe000202660:	1ff7f793          	andi	a5,a5,511
ffffffe000202664:	fcf43423          	sd	a5,-56(s0)

   //For 1 Gib leaf entry, physical base address goes in PPN[2]
    uint64_t pte = ((pa >> 12) << 10) | EARLY_PERM;
ffffffe000202668:	fe843783          	ld	a5,-24(s0)
ffffffe00020266c:	00c7d793          	srli	a5,a5,0xc
ffffffe000202670:	00a79793          	slli	a5,a5,0xa
ffffffe000202674:	00f7e793          	ori	a5,a5,15
ffffffe000202678:	fcf43023          	sd	a5,-64(s0)

   // early_pgtbl[identity_index] = pte;
    early_pgtbl[direct_index] = pte;
ffffffe00020267c:	0000c717          	auipc	a4,0xc
ffffffe000202680:	98470713          	addi	a4,a4,-1660 # ffffffe00020e000 <early_pgtbl>
ffffffe000202684:	fc843783          	ld	a5,-56(s0)
ffffffe000202688:	00379793          	slli	a5,a5,0x3
ffffffe00020268c:	00f707b3          	add	a5,a4,a5
ffffffe000202690:	fc043703          	ld	a4,-64(s0)
ffffffe000202694:	00e7b023          	sd	a4,0(a5)
}
ffffffe000202698:	00000013          	nop
ffffffe00020269c:	03813083          	ld	ra,56(sp)
ffffffe0002026a0:	03013403          	ld	s0,48(sp)
ffffffe0002026a4:	04010113          	addi	sp,sp,64
ffffffe0002026a8:	00008067          	ret

ffffffe0002026ac <setup_vm_final>:

void setup_vm_final() {
ffffffe0002026ac:	fc010113          	addi	sp,sp,-64
ffffffe0002026b0:	02113c23          	sd	ra,56(sp)
ffffffe0002026b4:	02813823          	sd	s0,48(sp)
ffffffe0002026b8:	04010413          	addi	s0,sp,64
    memset(swapper_pg_dir, 0x0, PGSIZE);
ffffffe0002026bc:	00001637          	lui	a2,0x1
ffffffe0002026c0:	00000593          	li	a1,0
ffffffe0002026c4:	0000d517          	auipc	a0,0xd
ffffffe0002026c8:	93c50513          	addi	a0,a0,-1732 # ffffffe00020f000 <swapper_pg_dir>
ffffffe0002026cc:	40c010ef          	jal	ffffffe000203ad8 <memset>

    // No OpenSBI mapping required

    // mapping kernel text X|-|R|V
    create_mapping(swapper_pg_dir,
ffffffe0002026d0:	ffffe597          	auipc	a1,0xffffe
ffffffe0002026d4:	93058593          	addi	a1,a1,-1744 # ffffffe000200000 <_skernel>
                   (uint64_t)_stext,
                   PHY_START + ((uint64_t)_stext - VM_START),
ffffffe0002026d8:	ffffe717          	auipc	a4,0xffffe
ffffffe0002026dc:	92870713          	addi	a4,a4,-1752 # ffffffe000200000 <_skernel>
    create_mapping(swapper_pg_dir,
ffffffe0002026e0:	04100793          	li	a5,65
ffffffe0002026e4:	01f79793          	slli	a5,a5,0x1f
ffffffe0002026e8:	00f70633          	add	a2,a4,a5
                   (uint64_t)_etext - (uint64_t)_stext,
ffffffe0002026ec:	00003717          	auipc	a4,0x3
ffffffe0002026f0:	b7c70713          	addi	a4,a4,-1156 # ffffffe000205268 <_etext>
ffffffe0002026f4:	ffffe797          	auipc	a5,0xffffe
ffffffe0002026f8:	90c78793          	addi	a5,a5,-1780 # ffffffe000200000 <_skernel>
    create_mapping(swapper_pg_dir,
ffffffe0002026fc:	40f707b3          	sub	a5,a4,a5
ffffffe000202700:	00b00713          	li	a4,11
ffffffe000202704:	00078693          	mv	a3,a5
ffffffe000202708:	0000d517          	auipc	a0,0xd
ffffffe00020270c:	8f850513          	addi	a0,a0,-1800 # ffffffe00020f000 <swapper_pg_dir>
ffffffe000202710:	0fc000ef          	jal	ffffffe00020280c <create_mapping>
                   PTE_V | PTE_R | PTE_X);

    // mapping kernel rodata -|-|R|V
    create_mapping(swapper_pg_dir,
ffffffe000202714:	00004597          	auipc	a1,0x4
ffffffe000202718:	8ec58593          	addi	a1,a1,-1812 # ffffffe000206000 <_srodata>
                   (uint64_t)_srodata,
                   PHY_START + ((uint64_t)_srodata - VM_START),
ffffffe00020271c:	00004717          	auipc	a4,0x4
ffffffe000202720:	8e470713          	addi	a4,a4,-1820 # ffffffe000206000 <_srodata>
    create_mapping(swapper_pg_dir,
ffffffe000202724:	04100793          	li	a5,65
ffffffe000202728:	01f79793          	slli	a5,a5,0x1f
ffffffe00020272c:	00f70633          	add	a2,a4,a5
                   (uint64_t)_erodata - (uint64_t)_srodata,
ffffffe000202730:	00004717          	auipc	a4,0x4
ffffffe000202734:	e9270713          	addi	a4,a4,-366 # ffffffe0002065c2 <_erodata>
ffffffe000202738:	00004797          	auipc	a5,0x4
ffffffe00020273c:	8c878793          	addi	a5,a5,-1848 # ffffffe000206000 <_srodata>
    create_mapping(swapper_pg_dir,
ffffffe000202740:	40f707b3          	sub	a5,a4,a5
ffffffe000202744:	00300713          	li	a4,3
ffffffe000202748:	00078693          	mv	a3,a5
ffffffe00020274c:	0000d517          	auipc	a0,0xd
ffffffe000202750:	8b450513          	addi	a0,a0,-1868 # ffffffe00020f000 <swapper_pg_dir>
ffffffe000202754:	0b8000ef          	jal	ffffffe00020280c <create_mapping>
                   PTE_V | PTE_R);
    
    // mapping other memory -|W|R|V
    uint64_t rw_start = PGROUNDUP((uint64_t)_erodata);
ffffffe000202758:	00004717          	auipc	a4,0x4
ffffffe00020275c:	e6a70713          	addi	a4,a4,-406 # ffffffe0002065c2 <_erodata>
ffffffe000202760:	000017b7          	lui	a5,0x1
ffffffe000202764:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe000202768:	00f70733          	add	a4,a4,a5
ffffffe00020276c:	fffff7b7          	lui	a5,0xfffff
ffffffe000202770:	00f777b3          	and	a5,a4,a5
ffffffe000202774:	fef43423          	sd	a5,-24(s0)
    uint64_t rw_pa = rw_start - PA2VA_OFFSET;
ffffffe000202778:	fe843703          	ld	a4,-24(s0)
ffffffe00020277c:	04100793          	li	a5,65
ffffffe000202780:	01f79793          	slli	a5,a5,0x1f
ffffffe000202784:	00f707b3          	add	a5,a4,a5
ffffffe000202788:	fef43023          	sd	a5,-32(s0)
    uint64_t rw_size = (PHY_END + PA2VA_OFFSET) - rw_start;
ffffffe00020278c:	c0100793          	li	a5,-1023
ffffffe000202790:	01b79713          	slli	a4,a5,0x1b
ffffffe000202794:	fe843783          	ld	a5,-24(s0)
ffffffe000202798:	40f707b3          	sub	a5,a4,a5
ffffffe00020279c:	fcf43c23          	sd	a5,-40(s0)

    create_mapping(swapper_pg_dir, rw_start, rw_pa, rw_size,
ffffffe0002027a0:	00700713          	li	a4,7
ffffffe0002027a4:	fd843683          	ld	a3,-40(s0)
ffffffe0002027a8:	fe043603          	ld	a2,-32(s0)
ffffffe0002027ac:	fe843583          	ld	a1,-24(s0)
ffffffe0002027b0:	0000d517          	auipc	a0,0xd
ffffffe0002027b4:	85050513          	addi	a0,a0,-1968 # ffffffe00020f000 <swapper_pg_dir>
ffffffe0002027b8:	054000ef          	jal	ffffffe00020280c <create_mapping>
               PTE_V | PTE_R | PTE_W);
    
    // set satp with swapper_pg_dir

    // YOUR CODE HERE
    uint64_t root_pa = (uint64_t)swapper_pg_dir - PA2VA_OFFSET;
ffffffe0002027bc:	0000d717          	auipc	a4,0xd
ffffffe0002027c0:	84470713          	addi	a4,a4,-1980 # ffffffe00020f000 <swapper_pg_dir>
ffffffe0002027c4:	04100793          	li	a5,65
ffffffe0002027c8:	01f79793          	slli	a5,a5,0x1f
ffffffe0002027cc:	00f707b3          	add	a5,a4,a5
ffffffe0002027d0:	fcf43823          	sd	a5,-48(s0)
    uint64_t satp_value = (8UL << 60) | (root_pa >> 12);
ffffffe0002027d4:	fd043783          	ld	a5,-48(s0)
ffffffe0002027d8:	00c7d713          	srli	a4,a5,0xc
ffffffe0002027dc:	fff00793          	li	a5,-1
ffffffe0002027e0:	03f79793          	slli	a5,a5,0x3f
ffffffe0002027e4:	00f767b3          	or	a5,a4,a5
ffffffe0002027e8:	fcf43423          	sd	a5,-56(s0)
    asm volatile("csrw satp, %0" :: "r"(satp_value) : "memory");
ffffffe0002027ec:	fc843783          	ld	a5,-56(s0)
ffffffe0002027f0:	18079073          	csrw	satp,a5

    // flush TLB
    asm volatile("sfence.vma zero, zero");
ffffffe0002027f4:	12000073          	sfence.vma
    return;
ffffffe0002027f8:	00000013          	nop
}
ffffffe0002027fc:	03813083          	ld	ra,56(sp)
ffffffe000202800:	03013403          	ld	s0,48(sp)
ffffffe000202804:	04010113          	addi	sp,sp,64
ffffffe000202808:	00008067          	ret

ffffffe00020280c <create_mapping>:

void create_mapping(uint64_t *pgtbl, uint64_t va, uint64_t pa, uint64_t sz, uint64_t perm) {
ffffffe00020280c:	f3010113          	addi	sp,sp,-208
ffffffe000202810:	0c113423          	sd	ra,200(sp)
ffffffe000202814:	0c813023          	sd	s0,192(sp)
ffffffe000202818:	0d010413          	addi	s0,sp,208
ffffffe00020281c:	f4a43c23          	sd	a0,-168(s0)
ffffffe000202820:	f4b43823          	sd	a1,-176(s0)
ffffffe000202824:	f4c43423          	sd	a2,-184(s0)
ffffffe000202828:	f4d43023          	sd	a3,-192(s0)
ffffffe00020282c:	f2e43c23          	sd	a4,-200(s0)
     *
     * You may use kalloc() to allocate a page for a page-table directory when creating
     * multi-level page tables.
     * You may use the V bit to check whether a page-table entry exists.
    **/
    if (sz == 0)
ffffffe000202830:	f4043783          	ld	a5,-192(s0)
ffffffe000202834:	22078e63          	beqz	a5,ffffffe000202a70 <create_mapping+0x264>
        return;

    // The virtual and physical ranges must have the same offset within a page.
    uint64_t offset = va & (PGSIZE - 1);
ffffffe000202838:	f5043703          	ld	a4,-176(s0)
ffffffe00020283c:	000017b7          	lui	a5,0x1
ffffffe000202840:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe000202844:	00f777b3          	and	a5,a4,a5
ffffffe000202848:	fcf43023          	sd	a5,-64(s0)
    if ((pa & (PGSIZE - 1)) != offset)
ffffffe00020284c:	f4843703          	ld	a4,-184(s0)
ffffffe000202850:	000017b7          	lui	a5,0x1
ffffffe000202854:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe000202858:	00f777b3          	and	a5,a4,a5
ffffffe00020285c:	fc043703          	ld	a4,-64(s0)
ffffffe000202860:	20f71c63          	bne	a4,a5,ffffffe000202a78 <create_mapping+0x26c>
        return;

    // Map every 4 KiB page touched by the requested range.
    uint64_t va_page = va - offset;
ffffffe000202864:	f5043703          	ld	a4,-176(s0)
ffffffe000202868:	fc043783          	ld	a5,-64(s0)
ffffffe00020286c:	40f707b3          	sub	a5,a4,a5
ffffffe000202870:	fef43423          	sd	a5,-24(s0)
    uint64_t pa_page = pa - offset;
ffffffe000202874:	f4843703          	ld	a4,-184(s0)
ffffffe000202878:	fc043783          	ld	a5,-64(s0)
ffffffe00020287c:	40f707b3          	sub	a5,a4,a5
ffffffe000202880:	fef43023          	sd	a5,-32(s0)
    uint64_t pages = (offset + sz + PGSIZE - 1) / PGSIZE;
ffffffe000202884:	fc043703          	ld	a4,-64(s0)
ffffffe000202888:	f4043783          	ld	a5,-192(s0)
ffffffe00020288c:	00f70733          	add	a4,a4,a5
ffffffe000202890:	000017b7          	lui	a5,0x1
ffffffe000202894:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe000202898:	00f707b3          	add	a5,a4,a5
ffffffe00020289c:	00c7d793          	srli	a5,a5,0xc
ffffffe0002028a0:	faf43c23          	sd	a5,-72(s0)

    uint64_t *root = pgtbl;
ffffffe0002028a4:	f5843783          	ld	a5,-168(s0)
ffffffe0002028a8:	faf43823          	sd	a5,-80(s0)
    for (uint64_t n = 0; n < pages; n++) {
ffffffe0002028ac:	fc043c23          	sd	zero,-40(s0)
ffffffe0002028b0:	1b00006f          	j	ffffffe000202a60 <create_mapping+0x254>
        uint64_t *table = root;
ffffffe0002028b4:	fb043783          	ld	a5,-80(s0)
ffffffe0002028b8:	fcf43823          	sd	a5,-48(s0)
        uint64_t vpn2 = (va_page >> 30) & 0x1ff;
ffffffe0002028bc:	fe843783          	ld	a5,-24(s0)
ffffffe0002028c0:	01e7d793          	srli	a5,a5,0x1e
ffffffe0002028c4:	1ff7f793          	andi	a5,a5,511
ffffffe0002028c8:	faf43423          	sd	a5,-88(s0)
        uint64_t vpn1 = (va_page >> 21) & 0x1ff;
ffffffe0002028cc:	fe843783          	ld	a5,-24(s0)
ffffffe0002028d0:	0157d793          	srli	a5,a5,0x15
ffffffe0002028d4:	1ff7f793          	andi	a5,a5,511
ffffffe0002028d8:	faf43023          	sd	a5,-96(s0)
        uint64_t vpn0 = (va_page >> 12) & 0x1ff;
ffffffe0002028dc:	fe843783          	ld	a5,-24(s0)
ffffffe0002028e0:	00c7d793          	srli	a5,a5,0xc
ffffffe0002028e4:	1ff7f793          	andi	a5,a5,511
ffffffe0002028e8:	f8f43c23          	sd	a5,-104(s0)

        // Walk the level-2 and level-1 entries, allocating tables as needed.
        uint64_t indices[2] = { vpn2, vpn1 };
ffffffe0002028ec:	fa843783          	ld	a5,-88(s0)
ffffffe0002028f0:	f6f43423          	sd	a5,-152(s0)
ffffffe0002028f4:	fa043783          	ld	a5,-96(s0)
ffffffe0002028f8:	f6f43823          	sd	a5,-144(s0)

        for (int level = 0; level < 2; level++) {
ffffffe0002028fc:	fc042623          	sw	zero,-52(s0)
ffffffe000202900:	0f80006f          	j	ffffffe0002029f8 <create_mapping+0x1ec>
            uint64_t *entry = &table[indices[level]];
ffffffe000202904:	fcc42783          	lw	a5,-52(s0)
ffffffe000202908:	00379793          	slli	a5,a5,0x3
ffffffe00020290c:	ff078793          	addi	a5,a5,-16
ffffffe000202910:	008787b3          	add	a5,a5,s0
ffffffe000202914:	f787b783          	ld	a5,-136(a5)
ffffffe000202918:	00379793          	slli	a5,a5,0x3
ffffffe00020291c:	fd043703          	ld	a4,-48(s0)
ffffffe000202920:	00f707b3          	add	a5,a4,a5
ffffffe000202924:	f8f43823          	sd	a5,-112(s0)

            if (!(*entry & PTE_V)) {
ffffffe000202928:	f9043783          	ld	a5,-112(s0)
ffffffe00020292c:	0007b783          	ld	a5,0(a5)
ffffffe000202930:	0017f793          	andi	a5,a5,1
ffffffe000202934:	06079263          	bnez	a5,ffffffe000202998 <create_mapping+0x18c>
                uint64_t *next = (uint64_t *)kalloc();
ffffffe000202938:	8ccfe0ef          	jal	ffffffe000200a04 <kalloc>
ffffffe00020293c:	f8a43423          	sd	a0,-120(s0)
                if (next == 0) {
ffffffe000202940:	f8843783          	ld	a5,-120(s0)
ffffffe000202944:	00079a63          	bnez	a5,ffffffe000202958 <create_mapping+0x14c>
                    printk("create_mapping: kalloc failed\n");
ffffffe000202948:	00004517          	auipc	a0,0x4
ffffffe00020294c:	ad850513          	addi	a0,a0,-1320 # ffffffe000206420 <_srodata+0x420>
ffffffe000202950:	068010ef          	jal	ffffffe0002039b8 <printk>
                    return; // Prefer your project's panic routine here, if it has one.
ffffffe000202954:	1280006f          	j	ffffffe000202a7c <create_mapping+0x270>
                }

                memset(next, 0, PGSIZE);
ffffffe000202958:	00001637          	lui	a2,0x1
ffffffe00020295c:	00000593          	li	a1,0
ffffffe000202960:	f8843503          	ld	a0,-120(s0)
ffffffe000202964:	174010ef          	jal	ffffffe000203ad8 <memset>

                // PTEs contain physical page numbers. kalloc() returned a VA.
                uint64_t next_pa = (uint64_t)next - PA2VA_OFFSET;
ffffffe000202968:	f8843703          	ld	a4,-120(s0)
ffffffe00020296c:	04100793          	li	a5,65
ffffffe000202970:	01f79793          	slli	a5,a5,0x1f
ffffffe000202974:	00f707b3          	add	a5,a4,a5
ffffffe000202978:	f8f43023          	sd	a5,-128(s0)
                *entry = ((next_pa >> 12) << 10) | PTE_V;
ffffffe00020297c:	f8043783          	ld	a5,-128(s0)
ffffffe000202980:	00c7d793          	srli	a5,a5,0xc
ffffffe000202984:	00a79793          	slli	a5,a5,0xa
ffffffe000202988:	0017e713          	ori	a4,a5,1
ffffffe00020298c:	f9043783          	ld	a5,-112(s0)
ffffffe000202990:	00e7b023          	sd	a4,0(a5)
ffffffe000202994:	0240006f          	j	ffffffe0002029b8 <create_mapping+0x1ac>
            } else if (*entry & PTE_RWX_MASK) {
ffffffe000202998:	f9043783          	ld	a5,-112(s0)
ffffffe00020299c:	0007b783          	ld	a5,0(a5)
ffffffe0002029a0:	00e7f793          	andi	a5,a5,14
ffffffe0002029a4:	00078a63          	beqz	a5,ffffffe0002029b8 <create_mapping+0x1ac>
                // An intermediate entry must point to another page table,
                // not be a leaf mapping.
                printk("create_mapping: unexpected leaf entry\n");
ffffffe0002029a8:	00004517          	auipc	a0,0x4
ffffffe0002029ac:	a9850513          	addi	a0,a0,-1384 # ffffffe000206440 <_srodata+0x440>
ffffffe0002029b0:	008010ef          	jal	ffffffe0002039b8 <printk>
                return;
ffffffe0002029b4:	0c80006f          	j	ffffffe000202a7c <create_mapping+0x270>
            }

            // Decode the child table's physical address, then convert it to a VA
            // so the kernel can access the table while building the mapping.
            uint64_t child_pa = ((*entry >> 10) & PTE_PPN_MASK) << 12;
ffffffe0002029b8:	f9043783          	ld	a5,-112(s0)
ffffffe0002029bc:	0007b783          	ld	a5,0(a5)
ffffffe0002029c0:	00a7d793          	srli	a5,a5,0xa
ffffffe0002029c4:	00c79713          	slli	a4,a5,0xc
ffffffe0002029c8:	fff007b7          	lui	a5,0xfff00
ffffffe0002029cc:	0087d793          	srli	a5,a5,0x8
ffffffe0002029d0:	00f777b3          	and	a5,a4,a5
ffffffe0002029d4:	f6f43c23          	sd	a5,-136(s0)
            table = (uint64_t *)(child_pa + PA2VA_OFFSET);
ffffffe0002029d8:	f7843703          	ld	a4,-136(s0)
ffffffe0002029dc:	fbf00793          	li	a5,-65
ffffffe0002029e0:	01f79793          	slli	a5,a5,0x1f
ffffffe0002029e4:	00f707b3          	add	a5,a4,a5
ffffffe0002029e8:	fcf43823          	sd	a5,-48(s0)
        for (int level = 0; level < 2; level++) {
ffffffe0002029ec:	fcc42783          	lw	a5,-52(s0)
ffffffe0002029f0:	0017879b          	addiw	a5,a5,1 # fffffffffff00001 <VM_END+0xfff00001>
ffffffe0002029f4:	fcf42623          	sw	a5,-52(s0)
ffffffe0002029f8:	fcc42783          	lw	a5,-52(s0)
ffffffe0002029fc:	0007871b          	sext.w	a4,a5
ffffffe000202a00:	00100793          	li	a5,1
ffffffe000202a04:	f0e7d0e3          	bge	a5,a4,ffffffe000202904 <create_mapping+0xf8>
        }

        // Install the level-0 leaf PTE for this 4 KiB page.
        table[vpn0] = ((pa_page >> 12) << 10) | (perm & 0xff);
ffffffe000202a08:	fe043783          	ld	a5,-32(s0)
ffffffe000202a0c:	00c7d793          	srli	a5,a5,0xc
ffffffe000202a10:	00a79693          	slli	a3,a5,0xa
ffffffe000202a14:	f3843783          	ld	a5,-200(s0)
ffffffe000202a18:	0ff7f713          	zext.b	a4,a5
ffffffe000202a1c:	f9843783          	ld	a5,-104(s0)
ffffffe000202a20:	00379793          	slli	a5,a5,0x3
ffffffe000202a24:	fd043603          	ld	a2,-48(s0)
ffffffe000202a28:	00f607b3          	add	a5,a2,a5
ffffffe000202a2c:	00e6e733          	or	a4,a3,a4
ffffffe000202a30:	00e7b023          	sd	a4,0(a5)

        va_page += PGSIZE;
ffffffe000202a34:	fe843703          	ld	a4,-24(s0)
ffffffe000202a38:	000017b7          	lui	a5,0x1
ffffffe000202a3c:	00f707b3          	add	a5,a4,a5
ffffffe000202a40:	fef43423          	sd	a5,-24(s0)
        pa_page += PGSIZE;
ffffffe000202a44:	fe043703          	ld	a4,-32(s0)
ffffffe000202a48:	000017b7          	lui	a5,0x1
ffffffe000202a4c:	00f707b3          	add	a5,a4,a5
ffffffe000202a50:	fef43023          	sd	a5,-32(s0)
    for (uint64_t n = 0; n < pages; n++) {
ffffffe000202a54:	fd843783          	ld	a5,-40(s0)
ffffffe000202a58:	00178793          	addi	a5,a5,1 # 1001 <PGSIZE+0x1>
ffffffe000202a5c:	fcf43c23          	sd	a5,-40(s0)
ffffffe000202a60:	fd843703          	ld	a4,-40(s0)
ffffffe000202a64:	fb843783          	ld	a5,-72(s0)
ffffffe000202a68:	e4f766e3          	bltu	a4,a5,ffffffe0002028b4 <create_mapping+0xa8>
ffffffe000202a6c:	0100006f          	j	ffffffe000202a7c <create_mapping+0x270>
        return;
ffffffe000202a70:	00000013          	nop
ffffffe000202a74:	0080006f          	j	ffffffe000202a7c <create_mapping+0x270>
        return;
ffffffe000202a78:	00000013          	nop
    }
}
ffffffe000202a7c:	0c813083          	ld	ra,200(sp)
ffffffe000202a80:	0c013403          	ld	s0,192(sp)
ffffffe000202a84:	0d010113          	addi	sp,sp,208
ffffffe000202a88:	00008067          	ret

ffffffe000202a8c <start_kernel>:
#include "printk.h"
#include "proc.h"

extern void test();

int start_kernel() {
ffffffe000202a8c:	ff010113          	addi	sp,sp,-16
ffffffe000202a90:	00113423          	sd	ra,8(sp)
ffffffe000202a94:	00813023          	sd	s0,0(sp)
ffffffe000202a98:	01010413          	addi	s0,sp,16
    printk("2024");
ffffffe000202a9c:	00004517          	auipc	a0,0x4
ffffffe000202aa0:	9cc50513          	addi	a0,a0,-1588 # ffffffe000206468 <_srodata+0x468>
ffffffe000202aa4:	715000ef          	jal	ffffffe0002039b8 <printk>
    printk(" ZJU Operating System\n");
ffffffe000202aa8:	00004517          	auipc	a0,0x4
ffffffe000202aac:	9c850513          	addi	a0,a0,-1592 # ffffffe000206470 <_srodata+0x470>
ffffffe000202ab0:	709000ef          	jal	ffffffe0002039b8 <printk>

    schedule();
ffffffe000202ab4:	8a0fe0ef          	jal	ffffffe000200b54 <schedule>
    test();
ffffffe000202ab8:	01c000ef          	jal	ffffffe000202ad4 <test>
    return 0;
ffffffe000202abc:	00000793          	li	a5,0
}
ffffffe000202ac0:	00078513          	mv	a0,a5
ffffffe000202ac4:	00813083          	ld	ra,8(sp)
ffffffe000202ac8:	00013403          	ld	s0,0(sp)
ffffffe000202acc:	01010113          	addi	sp,sp,16
ffffffe000202ad0:	00008067          	ret

ffffffe000202ad4 <test>:
#include "sbi.h"

#include "printk.h"

void test() {
ffffffe000202ad4:	fe010113          	addi	sp,sp,-32
ffffffe000202ad8:	00113c23          	sd	ra,24(sp)
ffffffe000202adc:	00813823          	sd	s0,16(sp)
ffffffe000202ae0:	02010413          	addi	s0,sp,32
    int i = 0;
ffffffe000202ae4:	fe042623          	sw	zero,-20(s0)
    while (1) {
        if ((++i) % 100000000 == 0) {
ffffffe000202ae8:	fec42783          	lw	a5,-20(s0)
ffffffe000202aec:	0017879b          	addiw	a5,a5,1
ffffffe000202af0:	fef42623          	sw	a5,-20(s0)
ffffffe000202af4:	fec42783          	lw	a5,-20(s0)
ffffffe000202af8:	00078713          	mv	a4,a5
ffffffe000202afc:	05f5e7b7          	lui	a5,0x5f5e
ffffffe000202b00:	1007879b          	addiw	a5,a5,256 # 5f5e100 <OPENSBI_SIZE+0x5d5e100>
ffffffe000202b04:	02f767bb          	remw	a5,a4,a5
ffffffe000202b08:	0007879b          	sext.w	a5,a5
ffffffe000202b0c:	fc079ee3          	bnez	a5,ffffffe000202ae8 <test+0x14>
            printk("kernel is running!\n");
ffffffe000202b10:	00004517          	auipc	a0,0x4
ffffffe000202b14:	97850513          	addi	a0,a0,-1672 # ffffffe000206488 <_srodata+0x488>
ffffffe000202b18:	6a1000ef          	jal	ffffffe0002039b8 <printk>
            i = 0;
ffffffe000202b1c:	fe042623          	sw	zero,-20(s0)
        if ((++i) % 100000000 == 0) {
ffffffe000202b20:	fc9ff06f          	j	ffffffe000202ae8 <test+0x14>

ffffffe000202b24 <putc>:
// credit: 45gfg9 <45gfg9@45gfg9.net>

#include "printk.h"
#include "sbi.h"

int putc(int c) {
ffffffe000202b24:	fe010113          	addi	sp,sp,-32
ffffffe000202b28:	00113c23          	sd	ra,24(sp)
ffffffe000202b2c:	00813823          	sd	s0,16(sp)
ffffffe000202b30:	02010413          	addi	s0,sp,32
ffffffe000202b34:	00050793          	mv	a5,a0
ffffffe000202b38:	fef42623          	sw	a5,-20(s0)
    sbi_debug_console_write_byte(c);
ffffffe000202b3c:	fec42783          	lw	a5,-20(s0)
ffffffe000202b40:	0ff7f793          	zext.b	a5,a5
ffffffe000202b44:	00078513          	mv	a0,a5
ffffffe000202b48:	944ff0ef          	jal	ffffffe000201c8c <sbi_debug_console_write_byte>
    return (char)c;
ffffffe000202b4c:	fec42783          	lw	a5,-20(s0)
ffffffe000202b50:	0ff7f793          	zext.b	a5,a5
ffffffe000202b54:	0007879b          	sext.w	a5,a5
}
ffffffe000202b58:	00078513          	mv	a0,a5
ffffffe000202b5c:	01813083          	ld	ra,24(sp)
ffffffe000202b60:	01013403          	ld	s0,16(sp)
ffffffe000202b64:	02010113          	addi	sp,sp,32
ffffffe000202b68:	00008067          	ret

ffffffe000202b6c <isspace>:
    bool sign;
    int width;
    int prec;
};

int isspace(int c) {
ffffffe000202b6c:	fe010113          	addi	sp,sp,-32
ffffffe000202b70:	00813c23          	sd	s0,24(sp)
ffffffe000202b74:	02010413          	addi	s0,sp,32
ffffffe000202b78:	00050793          	mv	a5,a0
ffffffe000202b7c:	fef42623          	sw	a5,-20(s0)
    return c == ' ' || (c >= '\t' && c <= '\r');
ffffffe000202b80:	fec42783          	lw	a5,-20(s0)
ffffffe000202b84:	0007871b          	sext.w	a4,a5
ffffffe000202b88:	02000793          	li	a5,32
ffffffe000202b8c:	02f70263          	beq	a4,a5,ffffffe000202bb0 <isspace+0x44>
ffffffe000202b90:	fec42783          	lw	a5,-20(s0)
ffffffe000202b94:	0007871b          	sext.w	a4,a5
ffffffe000202b98:	00800793          	li	a5,8
ffffffe000202b9c:	00e7de63          	bge	a5,a4,ffffffe000202bb8 <isspace+0x4c>
ffffffe000202ba0:	fec42783          	lw	a5,-20(s0)
ffffffe000202ba4:	0007871b          	sext.w	a4,a5
ffffffe000202ba8:	00d00793          	li	a5,13
ffffffe000202bac:	00e7c663          	blt	a5,a4,ffffffe000202bb8 <isspace+0x4c>
ffffffe000202bb0:	00100793          	li	a5,1
ffffffe000202bb4:	0080006f          	j	ffffffe000202bbc <isspace+0x50>
ffffffe000202bb8:	00000793          	li	a5,0
}
ffffffe000202bbc:	00078513          	mv	a0,a5
ffffffe000202bc0:	01813403          	ld	s0,24(sp)
ffffffe000202bc4:	02010113          	addi	sp,sp,32
ffffffe000202bc8:	00008067          	ret

ffffffe000202bcc <strtol>:

long strtol(const char *restrict nptr, char **restrict endptr, int base) {
ffffffe000202bcc:	fb010113          	addi	sp,sp,-80
ffffffe000202bd0:	04113423          	sd	ra,72(sp)
ffffffe000202bd4:	04813023          	sd	s0,64(sp)
ffffffe000202bd8:	05010413          	addi	s0,sp,80
ffffffe000202bdc:	fca43423          	sd	a0,-56(s0)
ffffffe000202be0:	fcb43023          	sd	a1,-64(s0)
ffffffe000202be4:	00060793          	mv	a5,a2
ffffffe000202be8:	faf42e23          	sw	a5,-68(s0)
    long ret = 0;
ffffffe000202bec:	fe043423          	sd	zero,-24(s0)
    bool neg = false;
ffffffe000202bf0:	fe0403a3          	sb	zero,-25(s0)
    const char *p = nptr;
ffffffe000202bf4:	fc843783          	ld	a5,-56(s0)
ffffffe000202bf8:	fcf43c23          	sd	a5,-40(s0)

    while (isspace(*p)) {
ffffffe000202bfc:	0100006f          	j	ffffffe000202c0c <strtol+0x40>
        p++;
ffffffe000202c00:	fd843783          	ld	a5,-40(s0)
ffffffe000202c04:	00178793          	addi	a5,a5,1
ffffffe000202c08:	fcf43c23          	sd	a5,-40(s0)
    while (isspace(*p)) {
ffffffe000202c0c:	fd843783          	ld	a5,-40(s0)
ffffffe000202c10:	0007c783          	lbu	a5,0(a5)
ffffffe000202c14:	0007879b          	sext.w	a5,a5
ffffffe000202c18:	00078513          	mv	a0,a5
ffffffe000202c1c:	f51ff0ef          	jal	ffffffe000202b6c <isspace>
ffffffe000202c20:	00050793          	mv	a5,a0
ffffffe000202c24:	fc079ee3          	bnez	a5,ffffffe000202c00 <strtol+0x34>
    }

    if (*p == '-') {
ffffffe000202c28:	fd843783          	ld	a5,-40(s0)
ffffffe000202c2c:	0007c783          	lbu	a5,0(a5)
ffffffe000202c30:	00078713          	mv	a4,a5
ffffffe000202c34:	02d00793          	li	a5,45
ffffffe000202c38:	00f71e63          	bne	a4,a5,ffffffe000202c54 <strtol+0x88>
        neg = true;
ffffffe000202c3c:	00100793          	li	a5,1
ffffffe000202c40:	fef403a3          	sb	a5,-25(s0)
        p++;
ffffffe000202c44:	fd843783          	ld	a5,-40(s0)
ffffffe000202c48:	00178793          	addi	a5,a5,1
ffffffe000202c4c:	fcf43c23          	sd	a5,-40(s0)
ffffffe000202c50:	0240006f          	j	ffffffe000202c74 <strtol+0xa8>
    } else if (*p == '+') {
ffffffe000202c54:	fd843783          	ld	a5,-40(s0)
ffffffe000202c58:	0007c783          	lbu	a5,0(a5)
ffffffe000202c5c:	00078713          	mv	a4,a5
ffffffe000202c60:	02b00793          	li	a5,43
ffffffe000202c64:	00f71863          	bne	a4,a5,ffffffe000202c74 <strtol+0xa8>
        p++;
ffffffe000202c68:	fd843783          	ld	a5,-40(s0)
ffffffe000202c6c:	00178793          	addi	a5,a5,1
ffffffe000202c70:	fcf43c23          	sd	a5,-40(s0)
    }

    if (base == 0) {
ffffffe000202c74:	fbc42783          	lw	a5,-68(s0)
ffffffe000202c78:	0007879b          	sext.w	a5,a5
ffffffe000202c7c:	06079c63          	bnez	a5,ffffffe000202cf4 <strtol+0x128>
        if (*p == '0') {
ffffffe000202c80:	fd843783          	ld	a5,-40(s0)
ffffffe000202c84:	0007c783          	lbu	a5,0(a5)
ffffffe000202c88:	00078713          	mv	a4,a5
ffffffe000202c8c:	03000793          	li	a5,48
ffffffe000202c90:	04f71e63          	bne	a4,a5,ffffffe000202cec <strtol+0x120>
            p++;
ffffffe000202c94:	fd843783          	ld	a5,-40(s0)
ffffffe000202c98:	00178793          	addi	a5,a5,1
ffffffe000202c9c:	fcf43c23          	sd	a5,-40(s0)
            if (*p == 'x' || *p == 'X') {
ffffffe000202ca0:	fd843783          	ld	a5,-40(s0)
ffffffe000202ca4:	0007c783          	lbu	a5,0(a5)
ffffffe000202ca8:	00078713          	mv	a4,a5
ffffffe000202cac:	07800793          	li	a5,120
ffffffe000202cb0:	00f70c63          	beq	a4,a5,ffffffe000202cc8 <strtol+0xfc>
ffffffe000202cb4:	fd843783          	ld	a5,-40(s0)
ffffffe000202cb8:	0007c783          	lbu	a5,0(a5)
ffffffe000202cbc:	00078713          	mv	a4,a5
ffffffe000202cc0:	05800793          	li	a5,88
ffffffe000202cc4:	00f71e63          	bne	a4,a5,ffffffe000202ce0 <strtol+0x114>
                base = 16;
ffffffe000202cc8:	01000793          	li	a5,16
ffffffe000202ccc:	faf42e23          	sw	a5,-68(s0)
                p++;
ffffffe000202cd0:	fd843783          	ld	a5,-40(s0)
ffffffe000202cd4:	00178793          	addi	a5,a5,1
ffffffe000202cd8:	fcf43c23          	sd	a5,-40(s0)
ffffffe000202cdc:	0180006f          	j	ffffffe000202cf4 <strtol+0x128>
            } else {
                base = 8;
ffffffe000202ce0:	00800793          	li	a5,8
ffffffe000202ce4:	faf42e23          	sw	a5,-68(s0)
ffffffe000202ce8:	00c0006f          	j	ffffffe000202cf4 <strtol+0x128>
            }
        } else {
            base = 10;
ffffffe000202cec:	00a00793          	li	a5,10
ffffffe000202cf0:	faf42e23          	sw	a5,-68(s0)
        }
    }

    while (1) {
        int digit;
        if (*p >= '0' && *p <= '9') {
ffffffe000202cf4:	fd843783          	ld	a5,-40(s0)
ffffffe000202cf8:	0007c783          	lbu	a5,0(a5)
ffffffe000202cfc:	00078713          	mv	a4,a5
ffffffe000202d00:	02f00793          	li	a5,47
ffffffe000202d04:	02e7f863          	bgeu	a5,a4,ffffffe000202d34 <strtol+0x168>
ffffffe000202d08:	fd843783          	ld	a5,-40(s0)
ffffffe000202d0c:	0007c783          	lbu	a5,0(a5)
ffffffe000202d10:	00078713          	mv	a4,a5
ffffffe000202d14:	03900793          	li	a5,57
ffffffe000202d18:	00e7ee63          	bltu	a5,a4,ffffffe000202d34 <strtol+0x168>
            digit = *p - '0';
ffffffe000202d1c:	fd843783          	ld	a5,-40(s0)
ffffffe000202d20:	0007c783          	lbu	a5,0(a5)
ffffffe000202d24:	0007879b          	sext.w	a5,a5
ffffffe000202d28:	fd07879b          	addiw	a5,a5,-48
ffffffe000202d2c:	fcf42a23          	sw	a5,-44(s0)
ffffffe000202d30:	0800006f          	j	ffffffe000202db0 <strtol+0x1e4>
        } else if (*p >= 'a' && *p <= 'z') {
ffffffe000202d34:	fd843783          	ld	a5,-40(s0)
ffffffe000202d38:	0007c783          	lbu	a5,0(a5)
ffffffe000202d3c:	00078713          	mv	a4,a5
ffffffe000202d40:	06000793          	li	a5,96
ffffffe000202d44:	02e7f863          	bgeu	a5,a4,ffffffe000202d74 <strtol+0x1a8>
ffffffe000202d48:	fd843783          	ld	a5,-40(s0)
ffffffe000202d4c:	0007c783          	lbu	a5,0(a5)
ffffffe000202d50:	00078713          	mv	a4,a5
ffffffe000202d54:	07a00793          	li	a5,122
ffffffe000202d58:	00e7ee63          	bltu	a5,a4,ffffffe000202d74 <strtol+0x1a8>
            digit = *p - ('a' - 10);
ffffffe000202d5c:	fd843783          	ld	a5,-40(s0)
ffffffe000202d60:	0007c783          	lbu	a5,0(a5)
ffffffe000202d64:	0007879b          	sext.w	a5,a5
ffffffe000202d68:	fa97879b          	addiw	a5,a5,-87
ffffffe000202d6c:	fcf42a23          	sw	a5,-44(s0)
ffffffe000202d70:	0400006f          	j	ffffffe000202db0 <strtol+0x1e4>
        } else if (*p >= 'A' && *p <= 'Z') {
ffffffe000202d74:	fd843783          	ld	a5,-40(s0)
ffffffe000202d78:	0007c783          	lbu	a5,0(a5)
ffffffe000202d7c:	00078713          	mv	a4,a5
ffffffe000202d80:	04000793          	li	a5,64
ffffffe000202d84:	06e7f863          	bgeu	a5,a4,ffffffe000202df4 <strtol+0x228>
ffffffe000202d88:	fd843783          	ld	a5,-40(s0)
ffffffe000202d8c:	0007c783          	lbu	a5,0(a5)
ffffffe000202d90:	00078713          	mv	a4,a5
ffffffe000202d94:	05a00793          	li	a5,90
ffffffe000202d98:	04e7ee63          	bltu	a5,a4,ffffffe000202df4 <strtol+0x228>
            digit = *p - ('A' - 10);
ffffffe000202d9c:	fd843783          	ld	a5,-40(s0)
ffffffe000202da0:	0007c783          	lbu	a5,0(a5)
ffffffe000202da4:	0007879b          	sext.w	a5,a5
ffffffe000202da8:	fc97879b          	addiw	a5,a5,-55
ffffffe000202dac:	fcf42a23          	sw	a5,-44(s0)
        } else {
            break;
        }

        if (digit >= base) {
ffffffe000202db0:	fd442783          	lw	a5,-44(s0)
ffffffe000202db4:	00078713          	mv	a4,a5
ffffffe000202db8:	fbc42783          	lw	a5,-68(s0)
ffffffe000202dbc:	0007071b          	sext.w	a4,a4
ffffffe000202dc0:	0007879b          	sext.w	a5,a5
ffffffe000202dc4:	02f75663          	bge	a4,a5,ffffffe000202df0 <strtol+0x224>
            break;
        }

        ret = ret * base + digit;
ffffffe000202dc8:	fbc42703          	lw	a4,-68(s0)
ffffffe000202dcc:	fe843783          	ld	a5,-24(s0)
ffffffe000202dd0:	02f70733          	mul	a4,a4,a5
ffffffe000202dd4:	fd442783          	lw	a5,-44(s0)
ffffffe000202dd8:	00f707b3          	add	a5,a4,a5
ffffffe000202ddc:	fef43423          	sd	a5,-24(s0)
        p++;
ffffffe000202de0:	fd843783          	ld	a5,-40(s0)
ffffffe000202de4:	00178793          	addi	a5,a5,1
ffffffe000202de8:	fcf43c23          	sd	a5,-40(s0)
    while (1) {
ffffffe000202dec:	f09ff06f          	j	ffffffe000202cf4 <strtol+0x128>
            break;
ffffffe000202df0:	00000013          	nop
    }

    if (endptr) {
ffffffe000202df4:	fc043783          	ld	a5,-64(s0)
ffffffe000202df8:	00078863          	beqz	a5,ffffffe000202e08 <strtol+0x23c>
        *endptr = (char *)p;
ffffffe000202dfc:	fc043783          	ld	a5,-64(s0)
ffffffe000202e00:	fd843703          	ld	a4,-40(s0)
ffffffe000202e04:	00e7b023          	sd	a4,0(a5)
    }

    return neg ? -ret : ret;
ffffffe000202e08:	fe744783          	lbu	a5,-25(s0)
ffffffe000202e0c:	0ff7f793          	zext.b	a5,a5
ffffffe000202e10:	00078863          	beqz	a5,ffffffe000202e20 <strtol+0x254>
ffffffe000202e14:	fe843783          	ld	a5,-24(s0)
ffffffe000202e18:	40f007b3          	neg	a5,a5
ffffffe000202e1c:	0080006f          	j	ffffffe000202e24 <strtol+0x258>
ffffffe000202e20:	fe843783          	ld	a5,-24(s0)
}
ffffffe000202e24:	00078513          	mv	a0,a5
ffffffe000202e28:	04813083          	ld	ra,72(sp)
ffffffe000202e2c:	04013403          	ld	s0,64(sp)
ffffffe000202e30:	05010113          	addi	sp,sp,80
ffffffe000202e34:	00008067          	ret

ffffffe000202e38 <puts_wo_nl>:

// puts without newline
static int puts_wo_nl(int (*putch)(int), const char *s) {
ffffffe000202e38:	fd010113          	addi	sp,sp,-48
ffffffe000202e3c:	02113423          	sd	ra,40(sp)
ffffffe000202e40:	02813023          	sd	s0,32(sp)
ffffffe000202e44:	03010413          	addi	s0,sp,48
ffffffe000202e48:	fca43c23          	sd	a0,-40(s0)
ffffffe000202e4c:	fcb43823          	sd	a1,-48(s0)
    if (!s) {
ffffffe000202e50:	fd043783          	ld	a5,-48(s0)
ffffffe000202e54:	00079863          	bnez	a5,ffffffe000202e64 <puts_wo_nl+0x2c>
        s = "(null)";
ffffffe000202e58:	00003797          	auipc	a5,0x3
ffffffe000202e5c:	64878793          	addi	a5,a5,1608 # ffffffe0002064a0 <_srodata+0x4a0>
ffffffe000202e60:	fcf43823          	sd	a5,-48(s0)
    }
    const char *p = s;
ffffffe000202e64:	fd043783          	ld	a5,-48(s0)
ffffffe000202e68:	fef43423          	sd	a5,-24(s0)
    while (*p) {
ffffffe000202e6c:	0240006f          	j	ffffffe000202e90 <puts_wo_nl+0x58>
        putch(*p++);
ffffffe000202e70:	fe843783          	ld	a5,-24(s0)
ffffffe000202e74:	00178713          	addi	a4,a5,1
ffffffe000202e78:	fee43423          	sd	a4,-24(s0)
ffffffe000202e7c:	0007c783          	lbu	a5,0(a5)
ffffffe000202e80:	0007871b          	sext.w	a4,a5
ffffffe000202e84:	fd843783          	ld	a5,-40(s0)
ffffffe000202e88:	00070513          	mv	a0,a4
ffffffe000202e8c:	000780e7          	jalr	a5
    while (*p) {
ffffffe000202e90:	fe843783          	ld	a5,-24(s0)
ffffffe000202e94:	0007c783          	lbu	a5,0(a5)
ffffffe000202e98:	fc079ce3          	bnez	a5,ffffffe000202e70 <puts_wo_nl+0x38>
    }
    return p - s;
ffffffe000202e9c:	fe843703          	ld	a4,-24(s0)
ffffffe000202ea0:	fd043783          	ld	a5,-48(s0)
ffffffe000202ea4:	40f707b3          	sub	a5,a4,a5
ffffffe000202ea8:	0007879b          	sext.w	a5,a5
}
ffffffe000202eac:	00078513          	mv	a0,a5
ffffffe000202eb0:	02813083          	ld	ra,40(sp)
ffffffe000202eb4:	02013403          	ld	s0,32(sp)
ffffffe000202eb8:	03010113          	addi	sp,sp,48
ffffffe000202ebc:	00008067          	ret

ffffffe000202ec0 <print_dec_int>:

static int print_dec_int(int (*putch)(int), unsigned long num, bool is_signed, struct fmt_flags *flags) {
ffffffe000202ec0:	f9010113          	addi	sp,sp,-112
ffffffe000202ec4:	06113423          	sd	ra,104(sp)
ffffffe000202ec8:	06813023          	sd	s0,96(sp)
ffffffe000202ecc:	07010413          	addi	s0,sp,112
ffffffe000202ed0:	faa43423          	sd	a0,-88(s0)
ffffffe000202ed4:	fab43023          	sd	a1,-96(s0)
ffffffe000202ed8:	00060793          	mv	a5,a2
ffffffe000202edc:	f8d43823          	sd	a3,-112(s0)
ffffffe000202ee0:	f8f40fa3          	sb	a5,-97(s0)
    if (is_signed && num == 0x8000000000000000UL) {
ffffffe000202ee4:	f9f44783          	lbu	a5,-97(s0)
ffffffe000202ee8:	0ff7f793          	zext.b	a5,a5
ffffffe000202eec:	02078663          	beqz	a5,ffffffe000202f18 <print_dec_int+0x58>
ffffffe000202ef0:	fa043703          	ld	a4,-96(s0)
ffffffe000202ef4:	fff00793          	li	a5,-1
ffffffe000202ef8:	03f79793          	slli	a5,a5,0x3f
ffffffe000202efc:	00f71e63          	bne	a4,a5,ffffffe000202f18 <print_dec_int+0x58>
        // special case for 0x8000000000000000
        return puts_wo_nl(putch, "-9223372036854775808");
ffffffe000202f00:	00003597          	auipc	a1,0x3
ffffffe000202f04:	5a858593          	addi	a1,a1,1448 # ffffffe0002064a8 <_srodata+0x4a8>
ffffffe000202f08:	fa843503          	ld	a0,-88(s0)
ffffffe000202f0c:	f2dff0ef          	jal	ffffffe000202e38 <puts_wo_nl>
ffffffe000202f10:	00050793          	mv	a5,a0
ffffffe000202f14:	2a00006f          	j	ffffffe0002031b4 <print_dec_int+0x2f4>
    }

    if (flags->prec == 0 && num == 0) {
ffffffe000202f18:	f9043783          	ld	a5,-112(s0)
ffffffe000202f1c:	00c7a783          	lw	a5,12(a5)
ffffffe000202f20:	00079a63          	bnez	a5,ffffffe000202f34 <print_dec_int+0x74>
ffffffe000202f24:	fa043783          	ld	a5,-96(s0)
ffffffe000202f28:	00079663          	bnez	a5,ffffffe000202f34 <print_dec_int+0x74>
        return 0;
ffffffe000202f2c:	00000793          	li	a5,0
ffffffe000202f30:	2840006f          	j	ffffffe0002031b4 <print_dec_int+0x2f4>
    }

    bool neg = false;
ffffffe000202f34:	fe0407a3          	sb	zero,-17(s0)

    if (is_signed && (long)num < 0) {
ffffffe000202f38:	f9f44783          	lbu	a5,-97(s0)
ffffffe000202f3c:	0ff7f793          	zext.b	a5,a5
ffffffe000202f40:	02078063          	beqz	a5,ffffffe000202f60 <print_dec_int+0xa0>
ffffffe000202f44:	fa043783          	ld	a5,-96(s0)
ffffffe000202f48:	0007dc63          	bgez	a5,ffffffe000202f60 <print_dec_int+0xa0>
        neg = true;
ffffffe000202f4c:	00100793          	li	a5,1
ffffffe000202f50:	fef407a3          	sb	a5,-17(s0)
        num = -num;
ffffffe000202f54:	fa043783          	ld	a5,-96(s0)
ffffffe000202f58:	40f007b3          	neg	a5,a5
ffffffe000202f5c:	faf43023          	sd	a5,-96(s0)
    }

    char buf[20];
    int decdigits = 0;
ffffffe000202f60:	fe042423          	sw	zero,-24(s0)

    bool has_sign_char = is_signed && (neg || flags->sign || flags->spaceflag);
ffffffe000202f64:	f9f44783          	lbu	a5,-97(s0)
ffffffe000202f68:	0ff7f793          	zext.b	a5,a5
ffffffe000202f6c:	02078863          	beqz	a5,ffffffe000202f9c <print_dec_int+0xdc>
ffffffe000202f70:	fef44783          	lbu	a5,-17(s0)
ffffffe000202f74:	0ff7f793          	zext.b	a5,a5
ffffffe000202f78:	00079e63          	bnez	a5,ffffffe000202f94 <print_dec_int+0xd4>
ffffffe000202f7c:	f9043783          	ld	a5,-112(s0)
ffffffe000202f80:	0057c783          	lbu	a5,5(a5)
ffffffe000202f84:	00079863          	bnez	a5,ffffffe000202f94 <print_dec_int+0xd4>
ffffffe000202f88:	f9043783          	ld	a5,-112(s0)
ffffffe000202f8c:	0047c783          	lbu	a5,4(a5)
ffffffe000202f90:	00078663          	beqz	a5,ffffffe000202f9c <print_dec_int+0xdc>
ffffffe000202f94:	00100793          	li	a5,1
ffffffe000202f98:	0080006f          	j	ffffffe000202fa0 <print_dec_int+0xe0>
ffffffe000202f9c:	00000793          	li	a5,0
ffffffe000202fa0:	fcf40ba3          	sb	a5,-41(s0)
ffffffe000202fa4:	fd744783          	lbu	a5,-41(s0)
ffffffe000202fa8:	0017f793          	andi	a5,a5,1
ffffffe000202fac:	fcf40ba3          	sb	a5,-41(s0)

    do {
        buf[decdigits++] = num % 10 + '0';
ffffffe000202fb0:	fa043703          	ld	a4,-96(s0)
ffffffe000202fb4:	00a00793          	li	a5,10
ffffffe000202fb8:	02f777b3          	remu	a5,a4,a5
ffffffe000202fbc:	0ff7f713          	zext.b	a4,a5
ffffffe000202fc0:	fe842783          	lw	a5,-24(s0)
ffffffe000202fc4:	0017869b          	addiw	a3,a5,1
ffffffe000202fc8:	fed42423          	sw	a3,-24(s0)
ffffffe000202fcc:	0307071b          	addiw	a4,a4,48
ffffffe000202fd0:	0ff77713          	zext.b	a4,a4
ffffffe000202fd4:	ff078793          	addi	a5,a5,-16
ffffffe000202fd8:	008787b3          	add	a5,a5,s0
ffffffe000202fdc:	fce78423          	sb	a4,-56(a5)
        num /= 10;
ffffffe000202fe0:	fa043703          	ld	a4,-96(s0)
ffffffe000202fe4:	00a00793          	li	a5,10
ffffffe000202fe8:	02f757b3          	divu	a5,a4,a5
ffffffe000202fec:	faf43023          	sd	a5,-96(s0)
    } while (num);
ffffffe000202ff0:	fa043783          	ld	a5,-96(s0)
ffffffe000202ff4:	fa079ee3          	bnez	a5,ffffffe000202fb0 <print_dec_int+0xf0>

    if (flags->prec == -1 && flags->zeroflag) {
ffffffe000202ff8:	f9043783          	ld	a5,-112(s0)
ffffffe000202ffc:	00c7a783          	lw	a5,12(a5)
ffffffe000203000:	00078713          	mv	a4,a5
ffffffe000203004:	fff00793          	li	a5,-1
ffffffe000203008:	02f71063          	bne	a4,a5,ffffffe000203028 <print_dec_int+0x168>
ffffffe00020300c:	f9043783          	ld	a5,-112(s0)
ffffffe000203010:	0037c783          	lbu	a5,3(a5)
ffffffe000203014:	00078a63          	beqz	a5,ffffffe000203028 <print_dec_int+0x168>
        flags->prec = flags->width;
ffffffe000203018:	f9043783          	ld	a5,-112(s0)
ffffffe00020301c:	0087a703          	lw	a4,8(a5)
ffffffe000203020:	f9043783          	ld	a5,-112(s0)
ffffffe000203024:	00e7a623          	sw	a4,12(a5)
    }

    int written = 0;
ffffffe000203028:	fe042223          	sw	zero,-28(s0)

    for (int i = flags->width - __MAX(decdigits, flags->prec) - has_sign_char; i > 0; i--) {
ffffffe00020302c:	f9043783          	ld	a5,-112(s0)
ffffffe000203030:	0087a703          	lw	a4,8(a5)
ffffffe000203034:	fe842783          	lw	a5,-24(s0)
ffffffe000203038:	fcf42823          	sw	a5,-48(s0)
ffffffe00020303c:	f9043783          	ld	a5,-112(s0)
ffffffe000203040:	00c7a783          	lw	a5,12(a5)
ffffffe000203044:	fcf42623          	sw	a5,-52(s0)
ffffffe000203048:	fd042783          	lw	a5,-48(s0)
ffffffe00020304c:	00078593          	mv	a1,a5
ffffffe000203050:	fcc42783          	lw	a5,-52(s0)
ffffffe000203054:	00078613          	mv	a2,a5
ffffffe000203058:	0006069b          	sext.w	a3,a2
ffffffe00020305c:	0005879b          	sext.w	a5,a1
ffffffe000203060:	00f6d463          	bge	a3,a5,ffffffe000203068 <print_dec_int+0x1a8>
ffffffe000203064:	00058613          	mv	a2,a1
ffffffe000203068:	0006079b          	sext.w	a5,a2
ffffffe00020306c:	40f707bb          	subw	a5,a4,a5
ffffffe000203070:	0007871b          	sext.w	a4,a5
ffffffe000203074:	fd744783          	lbu	a5,-41(s0)
ffffffe000203078:	0007879b          	sext.w	a5,a5
ffffffe00020307c:	40f707bb          	subw	a5,a4,a5
ffffffe000203080:	fef42023          	sw	a5,-32(s0)
ffffffe000203084:	0280006f          	j	ffffffe0002030ac <print_dec_int+0x1ec>
        putch(' ');
ffffffe000203088:	fa843783          	ld	a5,-88(s0)
ffffffe00020308c:	02000513          	li	a0,32
ffffffe000203090:	000780e7          	jalr	a5
        ++written;
ffffffe000203094:	fe442783          	lw	a5,-28(s0)
ffffffe000203098:	0017879b          	addiw	a5,a5,1
ffffffe00020309c:	fef42223          	sw	a5,-28(s0)
    for (int i = flags->width - __MAX(decdigits, flags->prec) - has_sign_char; i > 0; i--) {
ffffffe0002030a0:	fe042783          	lw	a5,-32(s0)
ffffffe0002030a4:	fff7879b          	addiw	a5,a5,-1
ffffffe0002030a8:	fef42023          	sw	a5,-32(s0)
ffffffe0002030ac:	fe042783          	lw	a5,-32(s0)
ffffffe0002030b0:	0007879b          	sext.w	a5,a5
ffffffe0002030b4:	fcf04ae3          	bgtz	a5,ffffffe000203088 <print_dec_int+0x1c8>
    }

    if (has_sign_char) {
ffffffe0002030b8:	fd744783          	lbu	a5,-41(s0)
ffffffe0002030bc:	0ff7f793          	zext.b	a5,a5
ffffffe0002030c0:	04078463          	beqz	a5,ffffffe000203108 <print_dec_int+0x248>
        putch(neg ? '-' : flags->sign ? '+' : ' ');
ffffffe0002030c4:	fef44783          	lbu	a5,-17(s0)
ffffffe0002030c8:	0ff7f793          	zext.b	a5,a5
ffffffe0002030cc:	00078663          	beqz	a5,ffffffe0002030d8 <print_dec_int+0x218>
ffffffe0002030d0:	02d00793          	li	a5,45
ffffffe0002030d4:	01c0006f          	j	ffffffe0002030f0 <print_dec_int+0x230>
ffffffe0002030d8:	f9043783          	ld	a5,-112(s0)
ffffffe0002030dc:	0057c783          	lbu	a5,5(a5)
ffffffe0002030e0:	00078663          	beqz	a5,ffffffe0002030ec <print_dec_int+0x22c>
ffffffe0002030e4:	02b00793          	li	a5,43
ffffffe0002030e8:	0080006f          	j	ffffffe0002030f0 <print_dec_int+0x230>
ffffffe0002030ec:	02000793          	li	a5,32
ffffffe0002030f0:	fa843703          	ld	a4,-88(s0)
ffffffe0002030f4:	00078513          	mv	a0,a5
ffffffe0002030f8:	000700e7          	jalr	a4
        ++written;
ffffffe0002030fc:	fe442783          	lw	a5,-28(s0)
ffffffe000203100:	0017879b          	addiw	a5,a5,1
ffffffe000203104:	fef42223          	sw	a5,-28(s0)
    }

    for (int i = decdigits; i < flags->prec - has_sign_char; i++) {
ffffffe000203108:	fe842783          	lw	a5,-24(s0)
ffffffe00020310c:	fcf42e23          	sw	a5,-36(s0)
ffffffe000203110:	0280006f          	j	ffffffe000203138 <print_dec_int+0x278>
        putch('0');
ffffffe000203114:	fa843783          	ld	a5,-88(s0)
ffffffe000203118:	03000513          	li	a0,48
ffffffe00020311c:	000780e7          	jalr	a5
        ++written;
ffffffe000203120:	fe442783          	lw	a5,-28(s0)
ffffffe000203124:	0017879b          	addiw	a5,a5,1
ffffffe000203128:	fef42223          	sw	a5,-28(s0)
    for (int i = decdigits; i < flags->prec - has_sign_char; i++) {
ffffffe00020312c:	fdc42783          	lw	a5,-36(s0)
ffffffe000203130:	0017879b          	addiw	a5,a5,1
ffffffe000203134:	fcf42e23          	sw	a5,-36(s0)
ffffffe000203138:	f9043783          	ld	a5,-112(s0)
ffffffe00020313c:	00c7a703          	lw	a4,12(a5)
ffffffe000203140:	fd744783          	lbu	a5,-41(s0)
ffffffe000203144:	0007879b          	sext.w	a5,a5
ffffffe000203148:	40f707bb          	subw	a5,a4,a5
ffffffe00020314c:	0007871b          	sext.w	a4,a5
ffffffe000203150:	fdc42783          	lw	a5,-36(s0)
ffffffe000203154:	0007879b          	sext.w	a5,a5
ffffffe000203158:	fae7cee3          	blt	a5,a4,ffffffe000203114 <print_dec_int+0x254>
    }

    for (int i = decdigits - 1; i >= 0; i--) {
ffffffe00020315c:	fe842783          	lw	a5,-24(s0)
ffffffe000203160:	fff7879b          	addiw	a5,a5,-1
ffffffe000203164:	fcf42c23          	sw	a5,-40(s0)
ffffffe000203168:	03c0006f          	j	ffffffe0002031a4 <print_dec_int+0x2e4>
        putch(buf[i]);
ffffffe00020316c:	fd842783          	lw	a5,-40(s0)
ffffffe000203170:	ff078793          	addi	a5,a5,-16
ffffffe000203174:	008787b3          	add	a5,a5,s0
ffffffe000203178:	fc87c783          	lbu	a5,-56(a5)
ffffffe00020317c:	0007871b          	sext.w	a4,a5
ffffffe000203180:	fa843783          	ld	a5,-88(s0)
ffffffe000203184:	00070513          	mv	a0,a4
ffffffe000203188:	000780e7          	jalr	a5
        ++written;
ffffffe00020318c:	fe442783          	lw	a5,-28(s0)
ffffffe000203190:	0017879b          	addiw	a5,a5,1
ffffffe000203194:	fef42223          	sw	a5,-28(s0)
    for (int i = decdigits - 1; i >= 0; i--) {
ffffffe000203198:	fd842783          	lw	a5,-40(s0)
ffffffe00020319c:	fff7879b          	addiw	a5,a5,-1
ffffffe0002031a0:	fcf42c23          	sw	a5,-40(s0)
ffffffe0002031a4:	fd842783          	lw	a5,-40(s0)
ffffffe0002031a8:	0007879b          	sext.w	a5,a5
ffffffe0002031ac:	fc07d0e3          	bgez	a5,ffffffe00020316c <print_dec_int+0x2ac>
    }

    return written;
ffffffe0002031b0:	fe442783          	lw	a5,-28(s0)
}
ffffffe0002031b4:	00078513          	mv	a0,a5
ffffffe0002031b8:	06813083          	ld	ra,104(sp)
ffffffe0002031bc:	06013403          	ld	s0,96(sp)
ffffffe0002031c0:	07010113          	addi	sp,sp,112
ffffffe0002031c4:	00008067          	ret

ffffffe0002031c8 <vprintfmt>:

int vprintfmt(int (*putch)(int), const char *fmt, va_list vl) {
ffffffe0002031c8:	f4010113          	addi	sp,sp,-192
ffffffe0002031cc:	0a113c23          	sd	ra,184(sp)
ffffffe0002031d0:	0a813823          	sd	s0,176(sp)
ffffffe0002031d4:	0c010413          	addi	s0,sp,192
ffffffe0002031d8:	f4a43c23          	sd	a0,-168(s0)
ffffffe0002031dc:	f4b43823          	sd	a1,-176(s0)
ffffffe0002031e0:	f4c43423          	sd	a2,-184(s0)
    static const char lowerxdigits[] = "0123456789abcdef";
    static const char upperxdigits[] = "0123456789ABCDEF";

    struct fmt_flags flags = {};
ffffffe0002031e4:	f8043023          	sd	zero,-128(s0)
ffffffe0002031e8:	f8043423          	sd	zero,-120(s0)

    int written = 0;
ffffffe0002031ec:	fe042623          	sw	zero,-20(s0)

    for (; *fmt; fmt++) {
ffffffe0002031f0:	7a40006f          	j	ffffffe000203994 <vprintfmt+0x7cc>
        if (flags.in_format) {
ffffffe0002031f4:	f8044783          	lbu	a5,-128(s0)
ffffffe0002031f8:	72078e63          	beqz	a5,ffffffe000203934 <vprintfmt+0x76c>
            if (*fmt == '#') {
ffffffe0002031fc:	f5043783          	ld	a5,-176(s0)
ffffffe000203200:	0007c783          	lbu	a5,0(a5)
ffffffe000203204:	00078713          	mv	a4,a5
ffffffe000203208:	02300793          	li	a5,35
ffffffe00020320c:	00f71863          	bne	a4,a5,ffffffe00020321c <vprintfmt+0x54>
                flags.sharpflag = true;
ffffffe000203210:	00100793          	li	a5,1
ffffffe000203214:	f8f40123          	sb	a5,-126(s0)
ffffffe000203218:	7700006f          	j	ffffffe000203988 <vprintfmt+0x7c0>
            } else if (*fmt == '0') {
ffffffe00020321c:	f5043783          	ld	a5,-176(s0)
ffffffe000203220:	0007c783          	lbu	a5,0(a5)
ffffffe000203224:	00078713          	mv	a4,a5
ffffffe000203228:	03000793          	li	a5,48
ffffffe00020322c:	00f71863          	bne	a4,a5,ffffffe00020323c <vprintfmt+0x74>
                flags.zeroflag = true;
ffffffe000203230:	00100793          	li	a5,1
ffffffe000203234:	f8f401a3          	sb	a5,-125(s0)
ffffffe000203238:	7500006f          	j	ffffffe000203988 <vprintfmt+0x7c0>
            } else if (*fmt == 'l' || *fmt == 'z' || *fmt == 't' || *fmt == 'j') {
ffffffe00020323c:	f5043783          	ld	a5,-176(s0)
ffffffe000203240:	0007c783          	lbu	a5,0(a5)
ffffffe000203244:	00078713          	mv	a4,a5
ffffffe000203248:	06c00793          	li	a5,108
ffffffe00020324c:	04f70063          	beq	a4,a5,ffffffe00020328c <vprintfmt+0xc4>
ffffffe000203250:	f5043783          	ld	a5,-176(s0)
ffffffe000203254:	0007c783          	lbu	a5,0(a5)
ffffffe000203258:	00078713          	mv	a4,a5
ffffffe00020325c:	07a00793          	li	a5,122
ffffffe000203260:	02f70663          	beq	a4,a5,ffffffe00020328c <vprintfmt+0xc4>
ffffffe000203264:	f5043783          	ld	a5,-176(s0)
ffffffe000203268:	0007c783          	lbu	a5,0(a5)
ffffffe00020326c:	00078713          	mv	a4,a5
ffffffe000203270:	07400793          	li	a5,116
ffffffe000203274:	00f70c63          	beq	a4,a5,ffffffe00020328c <vprintfmt+0xc4>
ffffffe000203278:	f5043783          	ld	a5,-176(s0)
ffffffe00020327c:	0007c783          	lbu	a5,0(a5)
ffffffe000203280:	00078713          	mv	a4,a5
ffffffe000203284:	06a00793          	li	a5,106
ffffffe000203288:	00f71863          	bne	a4,a5,ffffffe000203298 <vprintfmt+0xd0>
                // l: long, z: size_t, t: ptrdiff_t, j: intmax_t
                flags.longflag = true;
ffffffe00020328c:	00100793          	li	a5,1
ffffffe000203290:	f8f400a3          	sb	a5,-127(s0)
ffffffe000203294:	6f40006f          	j	ffffffe000203988 <vprintfmt+0x7c0>
            } else if (*fmt == '+') {
ffffffe000203298:	f5043783          	ld	a5,-176(s0)
ffffffe00020329c:	0007c783          	lbu	a5,0(a5)
ffffffe0002032a0:	00078713          	mv	a4,a5
ffffffe0002032a4:	02b00793          	li	a5,43
ffffffe0002032a8:	00f71863          	bne	a4,a5,ffffffe0002032b8 <vprintfmt+0xf0>
                flags.sign = true;
ffffffe0002032ac:	00100793          	li	a5,1
ffffffe0002032b0:	f8f402a3          	sb	a5,-123(s0)
ffffffe0002032b4:	6d40006f          	j	ffffffe000203988 <vprintfmt+0x7c0>
            } else if (*fmt == ' ') {
ffffffe0002032b8:	f5043783          	ld	a5,-176(s0)
ffffffe0002032bc:	0007c783          	lbu	a5,0(a5)
ffffffe0002032c0:	00078713          	mv	a4,a5
ffffffe0002032c4:	02000793          	li	a5,32
ffffffe0002032c8:	00f71863          	bne	a4,a5,ffffffe0002032d8 <vprintfmt+0x110>
                flags.spaceflag = true;
ffffffe0002032cc:	00100793          	li	a5,1
ffffffe0002032d0:	f8f40223          	sb	a5,-124(s0)
ffffffe0002032d4:	6b40006f          	j	ffffffe000203988 <vprintfmt+0x7c0>
            } else if (*fmt == '*') {
ffffffe0002032d8:	f5043783          	ld	a5,-176(s0)
ffffffe0002032dc:	0007c783          	lbu	a5,0(a5)
ffffffe0002032e0:	00078713          	mv	a4,a5
ffffffe0002032e4:	02a00793          	li	a5,42
ffffffe0002032e8:	00f71e63          	bne	a4,a5,ffffffe000203304 <vprintfmt+0x13c>
                flags.width = va_arg(vl, int);
ffffffe0002032ec:	f4843783          	ld	a5,-184(s0)
ffffffe0002032f0:	00878713          	addi	a4,a5,8
ffffffe0002032f4:	f4e43423          	sd	a4,-184(s0)
ffffffe0002032f8:	0007a783          	lw	a5,0(a5)
ffffffe0002032fc:	f8f42423          	sw	a5,-120(s0)
ffffffe000203300:	6880006f          	j	ffffffe000203988 <vprintfmt+0x7c0>
            } else if (*fmt >= '1' && *fmt <= '9') {
ffffffe000203304:	f5043783          	ld	a5,-176(s0)
ffffffe000203308:	0007c783          	lbu	a5,0(a5)
ffffffe00020330c:	00078713          	mv	a4,a5
ffffffe000203310:	03000793          	li	a5,48
ffffffe000203314:	04e7f663          	bgeu	a5,a4,ffffffe000203360 <vprintfmt+0x198>
ffffffe000203318:	f5043783          	ld	a5,-176(s0)
ffffffe00020331c:	0007c783          	lbu	a5,0(a5)
ffffffe000203320:	00078713          	mv	a4,a5
ffffffe000203324:	03900793          	li	a5,57
ffffffe000203328:	02e7ec63          	bltu	a5,a4,ffffffe000203360 <vprintfmt+0x198>
                flags.width = strtol(fmt, (char **)&fmt, 10);
ffffffe00020332c:	f5043783          	ld	a5,-176(s0)
ffffffe000203330:	f5040713          	addi	a4,s0,-176
ffffffe000203334:	00a00613          	li	a2,10
ffffffe000203338:	00070593          	mv	a1,a4
ffffffe00020333c:	00078513          	mv	a0,a5
ffffffe000203340:	88dff0ef          	jal	ffffffe000202bcc <strtol>
ffffffe000203344:	00050793          	mv	a5,a0
ffffffe000203348:	0007879b          	sext.w	a5,a5
ffffffe00020334c:	f8f42423          	sw	a5,-120(s0)
                fmt--;
ffffffe000203350:	f5043783          	ld	a5,-176(s0)
ffffffe000203354:	fff78793          	addi	a5,a5,-1
ffffffe000203358:	f4f43823          	sd	a5,-176(s0)
ffffffe00020335c:	62c0006f          	j	ffffffe000203988 <vprintfmt+0x7c0>
            } else if (*fmt == '.') {
ffffffe000203360:	f5043783          	ld	a5,-176(s0)
ffffffe000203364:	0007c783          	lbu	a5,0(a5)
ffffffe000203368:	00078713          	mv	a4,a5
ffffffe00020336c:	02e00793          	li	a5,46
ffffffe000203370:	06f71863          	bne	a4,a5,ffffffe0002033e0 <vprintfmt+0x218>
                fmt++;
ffffffe000203374:	f5043783          	ld	a5,-176(s0)
ffffffe000203378:	00178793          	addi	a5,a5,1
ffffffe00020337c:	f4f43823          	sd	a5,-176(s0)
                if (*fmt == '*') {
ffffffe000203380:	f5043783          	ld	a5,-176(s0)
ffffffe000203384:	0007c783          	lbu	a5,0(a5)
ffffffe000203388:	00078713          	mv	a4,a5
ffffffe00020338c:	02a00793          	li	a5,42
ffffffe000203390:	00f71e63          	bne	a4,a5,ffffffe0002033ac <vprintfmt+0x1e4>
                    flags.prec = va_arg(vl, int);
ffffffe000203394:	f4843783          	ld	a5,-184(s0)
ffffffe000203398:	00878713          	addi	a4,a5,8
ffffffe00020339c:	f4e43423          	sd	a4,-184(s0)
ffffffe0002033a0:	0007a783          	lw	a5,0(a5)
ffffffe0002033a4:	f8f42623          	sw	a5,-116(s0)
ffffffe0002033a8:	5e00006f          	j	ffffffe000203988 <vprintfmt+0x7c0>
                } else {
                    flags.prec = strtol(fmt, (char **)&fmt, 10);
ffffffe0002033ac:	f5043783          	ld	a5,-176(s0)
ffffffe0002033b0:	f5040713          	addi	a4,s0,-176
ffffffe0002033b4:	00a00613          	li	a2,10
ffffffe0002033b8:	00070593          	mv	a1,a4
ffffffe0002033bc:	00078513          	mv	a0,a5
ffffffe0002033c0:	80dff0ef          	jal	ffffffe000202bcc <strtol>
ffffffe0002033c4:	00050793          	mv	a5,a0
ffffffe0002033c8:	0007879b          	sext.w	a5,a5
ffffffe0002033cc:	f8f42623          	sw	a5,-116(s0)
                    fmt--;
ffffffe0002033d0:	f5043783          	ld	a5,-176(s0)
ffffffe0002033d4:	fff78793          	addi	a5,a5,-1
ffffffe0002033d8:	f4f43823          	sd	a5,-176(s0)
ffffffe0002033dc:	5ac0006f          	j	ffffffe000203988 <vprintfmt+0x7c0>
                }
            } else if (*fmt == 'x' || *fmt == 'X' || *fmt == 'p') {
ffffffe0002033e0:	f5043783          	ld	a5,-176(s0)
ffffffe0002033e4:	0007c783          	lbu	a5,0(a5)
ffffffe0002033e8:	00078713          	mv	a4,a5
ffffffe0002033ec:	07800793          	li	a5,120
ffffffe0002033f0:	02f70663          	beq	a4,a5,ffffffe00020341c <vprintfmt+0x254>
ffffffe0002033f4:	f5043783          	ld	a5,-176(s0)
ffffffe0002033f8:	0007c783          	lbu	a5,0(a5)
ffffffe0002033fc:	00078713          	mv	a4,a5
ffffffe000203400:	05800793          	li	a5,88
ffffffe000203404:	00f70c63          	beq	a4,a5,ffffffe00020341c <vprintfmt+0x254>
ffffffe000203408:	f5043783          	ld	a5,-176(s0)
ffffffe00020340c:	0007c783          	lbu	a5,0(a5)
ffffffe000203410:	00078713          	mv	a4,a5
ffffffe000203414:	07000793          	li	a5,112
ffffffe000203418:	30f71263          	bne	a4,a5,ffffffe00020371c <vprintfmt+0x554>
                bool is_long = *fmt == 'p' || flags.longflag;
ffffffe00020341c:	f5043783          	ld	a5,-176(s0)
ffffffe000203420:	0007c783          	lbu	a5,0(a5)
ffffffe000203424:	00078713          	mv	a4,a5
ffffffe000203428:	07000793          	li	a5,112
ffffffe00020342c:	00f70663          	beq	a4,a5,ffffffe000203438 <vprintfmt+0x270>
ffffffe000203430:	f8144783          	lbu	a5,-127(s0)
ffffffe000203434:	00078663          	beqz	a5,ffffffe000203440 <vprintfmt+0x278>
ffffffe000203438:	00100793          	li	a5,1
ffffffe00020343c:	0080006f          	j	ffffffe000203444 <vprintfmt+0x27c>
ffffffe000203440:	00000793          	li	a5,0
ffffffe000203444:	faf403a3          	sb	a5,-89(s0)
ffffffe000203448:	fa744783          	lbu	a5,-89(s0)
ffffffe00020344c:	0017f793          	andi	a5,a5,1
ffffffe000203450:	faf403a3          	sb	a5,-89(s0)

                unsigned long num = is_long ? va_arg(vl, unsigned long) : va_arg(vl, unsigned int);
ffffffe000203454:	fa744783          	lbu	a5,-89(s0)
ffffffe000203458:	0ff7f793          	zext.b	a5,a5
ffffffe00020345c:	00078c63          	beqz	a5,ffffffe000203474 <vprintfmt+0x2ac>
ffffffe000203460:	f4843783          	ld	a5,-184(s0)
ffffffe000203464:	00878713          	addi	a4,a5,8
ffffffe000203468:	f4e43423          	sd	a4,-184(s0)
ffffffe00020346c:	0007b783          	ld	a5,0(a5)
ffffffe000203470:	01c0006f          	j	ffffffe00020348c <vprintfmt+0x2c4>
ffffffe000203474:	f4843783          	ld	a5,-184(s0)
ffffffe000203478:	00878713          	addi	a4,a5,8
ffffffe00020347c:	f4e43423          	sd	a4,-184(s0)
ffffffe000203480:	0007a783          	lw	a5,0(a5)
ffffffe000203484:	02079793          	slli	a5,a5,0x20
ffffffe000203488:	0207d793          	srli	a5,a5,0x20
ffffffe00020348c:	fef43023          	sd	a5,-32(s0)

                if (flags.prec == 0 && num == 0 && *fmt != 'p') {
ffffffe000203490:	f8c42783          	lw	a5,-116(s0)
ffffffe000203494:	02079463          	bnez	a5,ffffffe0002034bc <vprintfmt+0x2f4>
ffffffe000203498:	fe043783          	ld	a5,-32(s0)
ffffffe00020349c:	02079063          	bnez	a5,ffffffe0002034bc <vprintfmt+0x2f4>
ffffffe0002034a0:	f5043783          	ld	a5,-176(s0)
ffffffe0002034a4:	0007c783          	lbu	a5,0(a5)
ffffffe0002034a8:	00078713          	mv	a4,a5
ffffffe0002034ac:	07000793          	li	a5,112
ffffffe0002034b0:	00f70663          	beq	a4,a5,ffffffe0002034bc <vprintfmt+0x2f4>
                    flags.in_format = false;
ffffffe0002034b4:	f8040023          	sb	zero,-128(s0)
ffffffe0002034b8:	4d00006f          	j	ffffffe000203988 <vprintfmt+0x7c0>
                    continue;
                }

                // 0x prefix for pointers, or, if # flag is set and non-zero
                bool prefix = *fmt == 'p' || (flags.sharpflag && num != 0);
ffffffe0002034bc:	f5043783          	ld	a5,-176(s0)
ffffffe0002034c0:	0007c783          	lbu	a5,0(a5)
ffffffe0002034c4:	00078713          	mv	a4,a5
ffffffe0002034c8:	07000793          	li	a5,112
ffffffe0002034cc:	00f70a63          	beq	a4,a5,ffffffe0002034e0 <vprintfmt+0x318>
ffffffe0002034d0:	f8244783          	lbu	a5,-126(s0)
ffffffe0002034d4:	00078a63          	beqz	a5,ffffffe0002034e8 <vprintfmt+0x320>
ffffffe0002034d8:	fe043783          	ld	a5,-32(s0)
ffffffe0002034dc:	00078663          	beqz	a5,ffffffe0002034e8 <vprintfmt+0x320>
ffffffe0002034e0:	00100793          	li	a5,1
ffffffe0002034e4:	0080006f          	j	ffffffe0002034ec <vprintfmt+0x324>
ffffffe0002034e8:	00000793          	li	a5,0
ffffffe0002034ec:	faf40323          	sb	a5,-90(s0)
ffffffe0002034f0:	fa644783          	lbu	a5,-90(s0)
ffffffe0002034f4:	0017f793          	andi	a5,a5,1
ffffffe0002034f8:	faf40323          	sb	a5,-90(s0)

                int hexdigits = 0;
ffffffe0002034fc:	fc042e23          	sw	zero,-36(s0)
                const char *xdigits = *fmt == 'X' ? upperxdigits : lowerxdigits;
ffffffe000203500:	f5043783          	ld	a5,-176(s0)
ffffffe000203504:	0007c783          	lbu	a5,0(a5)
ffffffe000203508:	00078713          	mv	a4,a5
ffffffe00020350c:	05800793          	li	a5,88
ffffffe000203510:	00f71863          	bne	a4,a5,ffffffe000203520 <vprintfmt+0x358>
ffffffe000203514:	00003797          	auipc	a5,0x3
ffffffe000203518:	fac78793          	addi	a5,a5,-84 # ffffffe0002064c0 <upperxdigits.1>
ffffffe00020351c:	00c0006f          	j	ffffffe000203528 <vprintfmt+0x360>
ffffffe000203520:	00003797          	auipc	a5,0x3
ffffffe000203524:	fb878793          	addi	a5,a5,-72 # ffffffe0002064d8 <lowerxdigits.0>
ffffffe000203528:	f8f43c23          	sd	a5,-104(s0)
                char buf[2 * sizeof(unsigned long)];

                do {
                    buf[hexdigits++] = xdigits[num & 0xf];
ffffffe00020352c:	fe043783          	ld	a5,-32(s0)
ffffffe000203530:	00f7f793          	andi	a5,a5,15
ffffffe000203534:	f9843703          	ld	a4,-104(s0)
ffffffe000203538:	00f70733          	add	a4,a4,a5
ffffffe00020353c:	fdc42783          	lw	a5,-36(s0)
ffffffe000203540:	0017869b          	addiw	a3,a5,1
ffffffe000203544:	fcd42e23          	sw	a3,-36(s0)
ffffffe000203548:	00074703          	lbu	a4,0(a4)
ffffffe00020354c:	ff078793          	addi	a5,a5,-16
ffffffe000203550:	008787b3          	add	a5,a5,s0
ffffffe000203554:	f8e78023          	sb	a4,-128(a5)
                    num >>= 4;
ffffffe000203558:	fe043783          	ld	a5,-32(s0)
ffffffe00020355c:	0047d793          	srli	a5,a5,0x4
ffffffe000203560:	fef43023          	sd	a5,-32(s0)
                } while (num);
ffffffe000203564:	fe043783          	ld	a5,-32(s0)
ffffffe000203568:	fc0792e3          	bnez	a5,ffffffe00020352c <vprintfmt+0x364>

                if (flags.prec == -1 && flags.zeroflag) {
ffffffe00020356c:	f8c42783          	lw	a5,-116(s0)
ffffffe000203570:	00078713          	mv	a4,a5
ffffffe000203574:	fff00793          	li	a5,-1
ffffffe000203578:	02f71663          	bne	a4,a5,ffffffe0002035a4 <vprintfmt+0x3dc>
ffffffe00020357c:	f8344783          	lbu	a5,-125(s0)
ffffffe000203580:	02078263          	beqz	a5,ffffffe0002035a4 <vprintfmt+0x3dc>
                    flags.prec = flags.width - 2 * prefix;
ffffffe000203584:	f8842703          	lw	a4,-120(s0)
ffffffe000203588:	fa644783          	lbu	a5,-90(s0)
ffffffe00020358c:	0007879b          	sext.w	a5,a5
ffffffe000203590:	0017979b          	slliw	a5,a5,0x1
ffffffe000203594:	0007879b          	sext.w	a5,a5
ffffffe000203598:	40f707bb          	subw	a5,a4,a5
ffffffe00020359c:	0007879b          	sext.w	a5,a5
ffffffe0002035a0:	f8f42623          	sw	a5,-116(s0)
                }

                for (int i = flags.width - 2 * prefix - __MAX(hexdigits, flags.prec); i > 0; i--) {
ffffffe0002035a4:	f8842703          	lw	a4,-120(s0)
ffffffe0002035a8:	fa644783          	lbu	a5,-90(s0)
ffffffe0002035ac:	0007879b          	sext.w	a5,a5
ffffffe0002035b0:	0017979b          	slliw	a5,a5,0x1
ffffffe0002035b4:	0007879b          	sext.w	a5,a5
ffffffe0002035b8:	40f707bb          	subw	a5,a4,a5
ffffffe0002035bc:	0007871b          	sext.w	a4,a5
ffffffe0002035c0:	fdc42783          	lw	a5,-36(s0)
ffffffe0002035c4:	f8f42a23          	sw	a5,-108(s0)
ffffffe0002035c8:	f8c42783          	lw	a5,-116(s0)
ffffffe0002035cc:	f8f42823          	sw	a5,-112(s0)
ffffffe0002035d0:	f9442783          	lw	a5,-108(s0)
ffffffe0002035d4:	00078593          	mv	a1,a5
ffffffe0002035d8:	f9042783          	lw	a5,-112(s0)
ffffffe0002035dc:	00078613          	mv	a2,a5
ffffffe0002035e0:	0006069b          	sext.w	a3,a2
ffffffe0002035e4:	0005879b          	sext.w	a5,a1
ffffffe0002035e8:	00f6d463          	bge	a3,a5,ffffffe0002035f0 <vprintfmt+0x428>
ffffffe0002035ec:	00058613          	mv	a2,a1
ffffffe0002035f0:	0006079b          	sext.w	a5,a2
ffffffe0002035f4:	40f707bb          	subw	a5,a4,a5
ffffffe0002035f8:	fcf42c23          	sw	a5,-40(s0)
ffffffe0002035fc:	0280006f          	j	ffffffe000203624 <vprintfmt+0x45c>
                    putch(' ');
ffffffe000203600:	f5843783          	ld	a5,-168(s0)
ffffffe000203604:	02000513          	li	a0,32
ffffffe000203608:	000780e7          	jalr	a5
                    ++written;
ffffffe00020360c:	fec42783          	lw	a5,-20(s0)
ffffffe000203610:	0017879b          	addiw	a5,a5,1
ffffffe000203614:	fef42623          	sw	a5,-20(s0)
                for (int i = flags.width - 2 * prefix - __MAX(hexdigits, flags.prec); i > 0; i--) {
ffffffe000203618:	fd842783          	lw	a5,-40(s0)
ffffffe00020361c:	fff7879b          	addiw	a5,a5,-1
ffffffe000203620:	fcf42c23          	sw	a5,-40(s0)
ffffffe000203624:	fd842783          	lw	a5,-40(s0)
ffffffe000203628:	0007879b          	sext.w	a5,a5
ffffffe00020362c:	fcf04ae3          	bgtz	a5,ffffffe000203600 <vprintfmt+0x438>
                }

                if (prefix) {
ffffffe000203630:	fa644783          	lbu	a5,-90(s0)
ffffffe000203634:	0ff7f793          	zext.b	a5,a5
ffffffe000203638:	04078463          	beqz	a5,ffffffe000203680 <vprintfmt+0x4b8>
                    putch('0');
ffffffe00020363c:	f5843783          	ld	a5,-168(s0)
ffffffe000203640:	03000513          	li	a0,48
ffffffe000203644:	000780e7          	jalr	a5
                    putch(*fmt == 'X' ? 'X' : 'x');
ffffffe000203648:	f5043783          	ld	a5,-176(s0)
ffffffe00020364c:	0007c783          	lbu	a5,0(a5)
ffffffe000203650:	00078713          	mv	a4,a5
ffffffe000203654:	05800793          	li	a5,88
ffffffe000203658:	00f71663          	bne	a4,a5,ffffffe000203664 <vprintfmt+0x49c>
ffffffe00020365c:	05800793          	li	a5,88
ffffffe000203660:	0080006f          	j	ffffffe000203668 <vprintfmt+0x4a0>
ffffffe000203664:	07800793          	li	a5,120
ffffffe000203668:	f5843703          	ld	a4,-168(s0)
ffffffe00020366c:	00078513          	mv	a0,a5
ffffffe000203670:	000700e7          	jalr	a4
                    written += 2;
ffffffe000203674:	fec42783          	lw	a5,-20(s0)
ffffffe000203678:	0027879b          	addiw	a5,a5,2
ffffffe00020367c:	fef42623          	sw	a5,-20(s0)
                }

                for (int i = hexdigits; i < flags.prec; i++) {
ffffffe000203680:	fdc42783          	lw	a5,-36(s0)
ffffffe000203684:	fcf42a23          	sw	a5,-44(s0)
ffffffe000203688:	0280006f          	j	ffffffe0002036b0 <vprintfmt+0x4e8>
                    putch('0');
ffffffe00020368c:	f5843783          	ld	a5,-168(s0)
ffffffe000203690:	03000513          	li	a0,48
ffffffe000203694:	000780e7          	jalr	a5
                    ++written;
ffffffe000203698:	fec42783          	lw	a5,-20(s0)
ffffffe00020369c:	0017879b          	addiw	a5,a5,1
ffffffe0002036a0:	fef42623          	sw	a5,-20(s0)
                for (int i = hexdigits; i < flags.prec; i++) {
ffffffe0002036a4:	fd442783          	lw	a5,-44(s0)
ffffffe0002036a8:	0017879b          	addiw	a5,a5,1
ffffffe0002036ac:	fcf42a23          	sw	a5,-44(s0)
ffffffe0002036b0:	f8c42703          	lw	a4,-116(s0)
ffffffe0002036b4:	fd442783          	lw	a5,-44(s0)
ffffffe0002036b8:	0007879b          	sext.w	a5,a5
ffffffe0002036bc:	fce7c8e3          	blt	a5,a4,ffffffe00020368c <vprintfmt+0x4c4>
                }

                for (int i = hexdigits - 1; i >= 0; i--) {
ffffffe0002036c0:	fdc42783          	lw	a5,-36(s0)
ffffffe0002036c4:	fff7879b          	addiw	a5,a5,-1
ffffffe0002036c8:	fcf42823          	sw	a5,-48(s0)
ffffffe0002036cc:	03c0006f          	j	ffffffe000203708 <vprintfmt+0x540>
                    putch(buf[i]);
ffffffe0002036d0:	fd042783          	lw	a5,-48(s0)
ffffffe0002036d4:	ff078793          	addi	a5,a5,-16
ffffffe0002036d8:	008787b3          	add	a5,a5,s0
ffffffe0002036dc:	f807c783          	lbu	a5,-128(a5)
ffffffe0002036e0:	0007871b          	sext.w	a4,a5
ffffffe0002036e4:	f5843783          	ld	a5,-168(s0)
ffffffe0002036e8:	00070513          	mv	a0,a4
ffffffe0002036ec:	000780e7          	jalr	a5
                    ++written;
ffffffe0002036f0:	fec42783          	lw	a5,-20(s0)
ffffffe0002036f4:	0017879b          	addiw	a5,a5,1
ffffffe0002036f8:	fef42623          	sw	a5,-20(s0)
                for (int i = hexdigits - 1; i >= 0; i--) {
ffffffe0002036fc:	fd042783          	lw	a5,-48(s0)
ffffffe000203700:	fff7879b          	addiw	a5,a5,-1
ffffffe000203704:	fcf42823          	sw	a5,-48(s0)
ffffffe000203708:	fd042783          	lw	a5,-48(s0)
ffffffe00020370c:	0007879b          	sext.w	a5,a5
ffffffe000203710:	fc07d0e3          	bgez	a5,ffffffe0002036d0 <vprintfmt+0x508>
                }

                flags.in_format = false;
ffffffe000203714:	f8040023          	sb	zero,-128(s0)
            } else if (*fmt == 'x' || *fmt == 'X' || *fmt == 'p') {
ffffffe000203718:	2700006f          	j	ffffffe000203988 <vprintfmt+0x7c0>
            } else if (*fmt == 'd' || *fmt == 'i' || *fmt == 'u') {
ffffffe00020371c:	f5043783          	ld	a5,-176(s0)
ffffffe000203720:	0007c783          	lbu	a5,0(a5)
ffffffe000203724:	00078713          	mv	a4,a5
ffffffe000203728:	06400793          	li	a5,100
ffffffe00020372c:	02f70663          	beq	a4,a5,ffffffe000203758 <vprintfmt+0x590>
ffffffe000203730:	f5043783          	ld	a5,-176(s0)
ffffffe000203734:	0007c783          	lbu	a5,0(a5)
ffffffe000203738:	00078713          	mv	a4,a5
ffffffe00020373c:	06900793          	li	a5,105
ffffffe000203740:	00f70c63          	beq	a4,a5,ffffffe000203758 <vprintfmt+0x590>
ffffffe000203744:	f5043783          	ld	a5,-176(s0)
ffffffe000203748:	0007c783          	lbu	a5,0(a5)
ffffffe00020374c:	00078713          	mv	a4,a5
ffffffe000203750:	07500793          	li	a5,117
ffffffe000203754:	08f71063          	bne	a4,a5,ffffffe0002037d4 <vprintfmt+0x60c>
                long num = flags.longflag ? va_arg(vl, long) : va_arg(vl, int);
ffffffe000203758:	f8144783          	lbu	a5,-127(s0)
ffffffe00020375c:	00078c63          	beqz	a5,ffffffe000203774 <vprintfmt+0x5ac>
ffffffe000203760:	f4843783          	ld	a5,-184(s0)
ffffffe000203764:	00878713          	addi	a4,a5,8
ffffffe000203768:	f4e43423          	sd	a4,-184(s0)
ffffffe00020376c:	0007b783          	ld	a5,0(a5)
ffffffe000203770:	0140006f          	j	ffffffe000203784 <vprintfmt+0x5bc>
ffffffe000203774:	f4843783          	ld	a5,-184(s0)
ffffffe000203778:	00878713          	addi	a4,a5,8
ffffffe00020377c:	f4e43423          	sd	a4,-184(s0)
ffffffe000203780:	0007a783          	lw	a5,0(a5)
ffffffe000203784:	faf43423          	sd	a5,-88(s0)

                written += print_dec_int(putch, num, *fmt != 'u', &flags);
ffffffe000203788:	fa843583          	ld	a1,-88(s0)
ffffffe00020378c:	f5043783          	ld	a5,-176(s0)
ffffffe000203790:	0007c783          	lbu	a5,0(a5)
ffffffe000203794:	0007871b          	sext.w	a4,a5
ffffffe000203798:	07500793          	li	a5,117
ffffffe00020379c:	40f707b3          	sub	a5,a4,a5
ffffffe0002037a0:	00f037b3          	snez	a5,a5
ffffffe0002037a4:	0ff7f793          	zext.b	a5,a5
ffffffe0002037a8:	f8040713          	addi	a4,s0,-128
ffffffe0002037ac:	00070693          	mv	a3,a4
ffffffe0002037b0:	00078613          	mv	a2,a5
ffffffe0002037b4:	f5843503          	ld	a0,-168(s0)
ffffffe0002037b8:	f08ff0ef          	jal	ffffffe000202ec0 <print_dec_int>
ffffffe0002037bc:	00050793          	mv	a5,a0
ffffffe0002037c0:	fec42703          	lw	a4,-20(s0)
ffffffe0002037c4:	00f707bb          	addw	a5,a4,a5
ffffffe0002037c8:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe0002037cc:	f8040023          	sb	zero,-128(s0)
            } else if (*fmt == 'd' || *fmt == 'i' || *fmt == 'u') {
ffffffe0002037d0:	1b80006f          	j	ffffffe000203988 <vprintfmt+0x7c0>
            } else if (*fmt == 'n') {
ffffffe0002037d4:	f5043783          	ld	a5,-176(s0)
ffffffe0002037d8:	0007c783          	lbu	a5,0(a5)
ffffffe0002037dc:	00078713          	mv	a4,a5
ffffffe0002037e0:	06e00793          	li	a5,110
ffffffe0002037e4:	04f71c63          	bne	a4,a5,ffffffe00020383c <vprintfmt+0x674>
                if (flags.longflag) {
ffffffe0002037e8:	f8144783          	lbu	a5,-127(s0)
ffffffe0002037ec:	02078463          	beqz	a5,ffffffe000203814 <vprintfmt+0x64c>
                    long *n = va_arg(vl, long *);
ffffffe0002037f0:	f4843783          	ld	a5,-184(s0)
ffffffe0002037f4:	00878713          	addi	a4,a5,8
ffffffe0002037f8:	f4e43423          	sd	a4,-184(s0)
ffffffe0002037fc:	0007b783          	ld	a5,0(a5)
ffffffe000203800:	faf43823          	sd	a5,-80(s0)
                    *n = written;
ffffffe000203804:	fec42703          	lw	a4,-20(s0)
ffffffe000203808:	fb043783          	ld	a5,-80(s0)
ffffffe00020380c:	00e7b023          	sd	a4,0(a5)
ffffffe000203810:	0240006f          	j	ffffffe000203834 <vprintfmt+0x66c>
                } else {
                    int *n = va_arg(vl, int *);
ffffffe000203814:	f4843783          	ld	a5,-184(s0)
ffffffe000203818:	00878713          	addi	a4,a5,8
ffffffe00020381c:	f4e43423          	sd	a4,-184(s0)
ffffffe000203820:	0007b783          	ld	a5,0(a5)
ffffffe000203824:	faf43c23          	sd	a5,-72(s0)
                    *n = written;
ffffffe000203828:	fb843783          	ld	a5,-72(s0)
ffffffe00020382c:	fec42703          	lw	a4,-20(s0)
ffffffe000203830:	00e7a023          	sw	a4,0(a5)
                }
                flags.in_format = false;
ffffffe000203834:	f8040023          	sb	zero,-128(s0)
ffffffe000203838:	1500006f          	j	ffffffe000203988 <vprintfmt+0x7c0>
            } else if (*fmt == 's') {
ffffffe00020383c:	f5043783          	ld	a5,-176(s0)
ffffffe000203840:	0007c783          	lbu	a5,0(a5)
ffffffe000203844:	00078713          	mv	a4,a5
ffffffe000203848:	07300793          	li	a5,115
ffffffe00020384c:	02f71e63          	bne	a4,a5,ffffffe000203888 <vprintfmt+0x6c0>
                const char *s = va_arg(vl, const char *);
ffffffe000203850:	f4843783          	ld	a5,-184(s0)
ffffffe000203854:	00878713          	addi	a4,a5,8
ffffffe000203858:	f4e43423          	sd	a4,-184(s0)
ffffffe00020385c:	0007b783          	ld	a5,0(a5)
ffffffe000203860:	fcf43023          	sd	a5,-64(s0)
                written += puts_wo_nl(putch, s);
ffffffe000203864:	fc043583          	ld	a1,-64(s0)
ffffffe000203868:	f5843503          	ld	a0,-168(s0)
ffffffe00020386c:	dccff0ef          	jal	ffffffe000202e38 <puts_wo_nl>
ffffffe000203870:	00050793          	mv	a5,a0
ffffffe000203874:	fec42703          	lw	a4,-20(s0)
ffffffe000203878:	00f707bb          	addw	a5,a4,a5
ffffffe00020387c:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000203880:	f8040023          	sb	zero,-128(s0)
ffffffe000203884:	1040006f          	j	ffffffe000203988 <vprintfmt+0x7c0>
            } else if (*fmt == 'c') {
ffffffe000203888:	f5043783          	ld	a5,-176(s0)
ffffffe00020388c:	0007c783          	lbu	a5,0(a5)
ffffffe000203890:	00078713          	mv	a4,a5
ffffffe000203894:	06300793          	li	a5,99
ffffffe000203898:	02f71e63          	bne	a4,a5,ffffffe0002038d4 <vprintfmt+0x70c>
                int ch = va_arg(vl, int);
ffffffe00020389c:	f4843783          	ld	a5,-184(s0)
ffffffe0002038a0:	00878713          	addi	a4,a5,8
ffffffe0002038a4:	f4e43423          	sd	a4,-184(s0)
ffffffe0002038a8:	0007a783          	lw	a5,0(a5)
ffffffe0002038ac:	fcf42623          	sw	a5,-52(s0)
                putch(ch);
ffffffe0002038b0:	fcc42703          	lw	a4,-52(s0)
ffffffe0002038b4:	f5843783          	ld	a5,-168(s0)
ffffffe0002038b8:	00070513          	mv	a0,a4
ffffffe0002038bc:	000780e7          	jalr	a5
                ++written;
ffffffe0002038c0:	fec42783          	lw	a5,-20(s0)
ffffffe0002038c4:	0017879b          	addiw	a5,a5,1
ffffffe0002038c8:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe0002038cc:	f8040023          	sb	zero,-128(s0)
ffffffe0002038d0:	0b80006f          	j	ffffffe000203988 <vprintfmt+0x7c0>
            } else if (*fmt == '%') {
ffffffe0002038d4:	f5043783          	ld	a5,-176(s0)
ffffffe0002038d8:	0007c783          	lbu	a5,0(a5)
ffffffe0002038dc:	00078713          	mv	a4,a5
ffffffe0002038e0:	02500793          	li	a5,37
ffffffe0002038e4:	02f71263          	bne	a4,a5,ffffffe000203908 <vprintfmt+0x740>
                putch('%');
ffffffe0002038e8:	f5843783          	ld	a5,-168(s0)
ffffffe0002038ec:	02500513          	li	a0,37
ffffffe0002038f0:	000780e7          	jalr	a5
                ++written;
ffffffe0002038f4:	fec42783          	lw	a5,-20(s0)
ffffffe0002038f8:	0017879b          	addiw	a5,a5,1
ffffffe0002038fc:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000203900:	f8040023          	sb	zero,-128(s0)
ffffffe000203904:	0840006f          	j	ffffffe000203988 <vprintfmt+0x7c0>
            } else {
                putch(*fmt);
ffffffe000203908:	f5043783          	ld	a5,-176(s0)
ffffffe00020390c:	0007c783          	lbu	a5,0(a5)
ffffffe000203910:	0007871b          	sext.w	a4,a5
ffffffe000203914:	f5843783          	ld	a5,-168(s0)
ffffffe000203918:	00070513          	mv	a0,a4
ffffffe00020391c:	000780e7          	jalr	a5
                ++written;
ffffffe000203920:	fec42783          	lw	a5,-20(s0)
ffffffe000203924:	0017879b          	addiw	a5,a5,1
ffffffe000203928:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe00020392c:	f8040023          	sb	zero,-128(s0)
ffffffe000203930:	0580006f          	j	ffffffe000203988 <vprintfmt+0x7c0>
            }
        } else if (*fmt == '%') {
ffffffe000203934:	f5043783          	ld	a5,-176(s0)
ffffffe000203938:	0007c783          	lbu	a5,0(a5)
ffffffe00020393c:	00078713          	mv	a4,a5
ffffffe000203940:	02500793          	li	a5,37
ffffffe000203944:	02f71063          	bne	a4,a5,ffffffe000203964 <vprintfmt+0x79c>
            flags = (struct fmt_flags) {.in_format = true, .prec = -1};
ffffffe000203948:	f8043023          	sd	zero,-128(s0)
ffffffe00020394c:	f8043423          	sd	zero,-120(s0)
ffffffe000203950:	00100793          	li	a5,1
ffffffe000203954:	f8f40023          	sb	a5,-128(s0)
ffffffe000203958:	fff00793          	li	a5,-1
ffffffe00020395c:	f8f42623          	sw	a5,-116(s0)
ffffffe000203960:	0280006f          	j	ffffffe000203988 <vprintfmt+0x7c0>
        } else {
            putch(*fmt);
ffffffe000203964:	f5043783          	ld	a5,-176(s0)
ffffffe000203968:	0007c783          	lbu	a5,0(a5)
ffffffe00020396c:	0007871b          	sext.w	a4,a5
ffffffe000203970:	f5843783          	ld	a5,-168(s0)
ffffffe000203974:	00070513          	mv	a0,a4
ffffffe000203978:	000780e7          	jalr	a5
            ++written;
ffffffe00020397c:	fec42783          	lw	a5,-20(s0)
ffffffe000203980:	0017879b          	addiw	a5,a5,1
ffffffe000203984:	fef42623          	sw	a5,-20(s0)
    for (; *fmt; fmt++) {
ffffffe000203988:	f5043783          	ld	a5,-176(s0)
ffffffe00020398c:	00178793          	addi	a5,a5,1
ffffffe000203990:	f4f43823          	sd	a5,-176(s0)
ffffffe000203994:	f5043783          	ld	a5,-176(s0)
ffffffe000203998:	0007c783          	lbu	a5,0(a5)
ffffffe00020399c:	84079ce3          	bnez	a5,ffffffe0002031f4 <vprintfmt+0x2c>
        }
    }

    return written;
ffffffe0002039a0:	fec42783          	lw	a5,-20(s0)
}
ffffffe0002039a4:	00078513          	mv	a0,a5
ffffffe0002039a8:	0b813083          	ld	ra,184(sp)
ffffffe0002039ac:	0b013403          	ld	s0,176(sp)
ffffffe0002039b0:	0c010113          	addi	sp,sp,192
ffffffe0002039b4:	00008067          	ret

ffffffe0002039b8 <printk>:

int printk(const char* s, ...) {
ffffffe0002039b8:	f9010113          	addi	sp,sp,-112
ffffffe0002039bc:	02113423          	sd	ra,40(sp)
ffffffe0002039c0:	02813023          	sd	s0,32(sp)
ffffffe0002039c4:	03010413          	addi	s0,sp,48
ffffffe0002039c8:	fca43c23          	sd	a0,-40(s0)
ffffffe0002039cc:	00b43423          	sd	a1,8(s0)
ffffffe0002039d0:	00c43823          	sd	a2,16(s0)
ffffffe0002039d4:	00d43c23          	sd	a3,24(s0)
ffffffe0002039d8:	02e43023          	sd	a4,32(s0)
ffffffe0002039dc:	02f43423          	sd	a5,40(s0)
ffffffe0002039e0:	03043823          	sd	a6,48(s0)
ffffffe0002039e4:	03143c23          	sd	a7,56(s0)
    int res = 0;
ffffffe0002039e8:	fe042623          	sw	zero,-20(s0)
    va_list vl;
    va_start(vl, s);
ffffffe0002039ec:	04040793          	addi	a5,s0,64
ffffffe0002039f0:	fcf43823          	sd	a5,-48(s0)
ffffffe0002039f4:	fd043783          	ld	a5,-48(s0)
ffffffe0002039f8:	fc878793          	addi	a5,a5,-56
ffffffe0002039fc:	fef43023          	sd	a5,-32(s0)
    res = vprintfmt(putc, s, vl);
ffffffe000203a00:	fe043783          	ld	a5,-32(s0)
ffffffe000203a04:	00078613          	mv	a2,a5
ffffffe000203a08:	fd843583          	ld	a1,-40(s0)
ffffffe000203a0c:	fffff517          	auipc	a0,0xfffff
ffffffe000203a10:	11850513          	addi	a0,a0,280 # ffffffe000202b24 <putc>
ffffffe000203a14:	fb4ff0ef          	jal	ffffffe0002031c8 <vprintfmt>
ffffffe000203a18:	00050793          	mv	a5,a0
ffffffe000203a1c:	fef42623          	sw	a5,-20(s0)
    va_end(vl);
    return res;
ffffffe000203a20:	fec42783          	lw	a5,-20(s0)
}
ffffffe000203a24:	00078513          	mv	a0,a5
ffffffe000203a28:	02813083          	ld	ra,40(sp)
ffffffe000203a2c:	02013403          	ld	s0,32(sp)
ffffffe000203a30:	07010113          	addi	sp,sp,112
ffffffe000203a34:	00008067          	ret

ffffffe000203a38 <srand>:
#include "stdint.h"
#include "stdlib.h"

static uint64_t seed;

void srand(unsigned s) {
ffffffe000203a38:	fe010113          	addi	sp,sp,-32
ffffffe000203a3c:	00813c23          	sd	s0,24(sp)
ffffffe000203a40:	02010413          	addi	s0,sp,32
ffffffe000203a44:	00050793          	mv	a5,a0
ffffffe000203a48:	fef42623          	sw	a5,-20(s0)
    seed = s - 1;
ffffffe000203a4c:	fec42783          	lw	a5,-20(s0)
ffffffe000203a50:	fff7879b          	addiw	a5,a5,-1
ffffffe000203a54:	0007879b          	sext.w	a5,a5
ffffffe000203a58:	02079713          	slli	a4,a5,0x20
ffffffe000203a5c:	02075713          	srli	a4,a4,0x20
ffffffe000203a60:	00009797          	auipc	a5,0x9
ffffffe000203a64:	5c078793          	addi	a5,a5,1472 # ffffffe00020d020 <seed>
ffffffe000203a68:	00e7b023          	sd	a4,0(a5)
}
ffffffe000203a6c:	00000013          	nop
ffffffe000203a70:	01813403          	ld	s0,24(sp)
ffffffe000203a74:	02010113          	addi	sp,sp,32
ffffffe000203a78:	00008067          	ret

ffffffe000203a7c <rand>:

int rand(void) {
ffffffe000203a7c:	ff010113          	addi	sp,sp,-16
ffffffe000203a80:	00813423          	sd	s0,8(sp)
ffffffe000203a84:	01010413          	addi	s0,sp,16
    seed = 6364136223846793005ULL * seed + 1;
ffffffe000203a88:	00009797          	auipc	a5,0x9
ffffffe000203a8c:	59878793          	addi	a5,a5,1432 # ffffffe00020d020 <seed>
ffffffe000203a90:	0007b703          	ld	a4,0(a5)
ffffffe000203a94:	00003797          	auipc	a5,0x3
ffffffe000203a98:	a5c78793          	addi	a5,a5,-1444 # ffffffe0002064f0 <lowerxdigits.0+0x18>
ffffffe000203a9c:	0007b783          	ld	a5,0(a5)
ffffffe000203aa0:	02f707b3          	mul	a5,a4,a5
ffffffe000203aa4:	00178713          	addi	a4,a5,1
ffffffe000203aa8:	00009797          	auipc	a5,0x9
ffffffe000203aac:	57878793          	addi	a5,a5,1400 # ffffffe00020d020 <seed>
ffffffe000203ab0:	00e7b023          	sd	a4,0(a5)
    return seed >> 33;
ffffffe000203ab4:	00009797          	auipc	a5,0x9
ffffffe000203ab8:	56c78793          	addi	a5,a5,1388 # ffffffe00020d020 <seed>
ffffffe000203abc:	0007b783          	ld	a5,0(a5)
ffffffe000203ac0:	0217d793          	srli	a5,a5,0x21
ffffffe000203ac4:	0007879b          	sext.w	a5,a5
}
ffffffe000203ac8:	00078513          	mv	a0,a5
ffffffe000203acc:	00813403          	ld	s0,8(sp)
ffffffe000203ad0:	01010113          	addi	sp,sp,16
ffffffe000203ad4:	00008067          	ret

ffffffe000203ad8 <memset>:
#include "string.h"
#include "stdint.h"

void *memset(void *dest, int c, uint64_t n) {
ffffffe000203ad8:	fc010113          	addi	sp,sp,-64
ffffffe000203adc:	02813c23          	sd	s0,56(sp)
ffffffe000203ae0:	04010413          	addi	s0,sp,64
ffffffe000203ae4:	fca43c23          	sd	a0,-40(s0)
ffffffe000203ae8:	00058793          	mv	a5,a1
ffffffe000203aec:	fcc43423          	sd	a2,-56(s0)
ffffffe000203af0:	fcf42a23          	sw	a5,-44(s0)
    char *s = (char *)dest;
ffffffe000203af4:	fd843783          	ld	a5,-40(s0)
ffffffe000203af8:	fef43023          	sd	a5,-32(s0)
    for (uint64_t i = 0; i < n; ++i) {
ffffffe000203afc:	fe043423          	sd	zero,-24(s0)
ffffffe000203b00:	0280006f          	j	ffffffe000203b28 <memset+0x50>
        s[i] = c;
ffffffe000203b04:	fe043703          	ld	a4,-32(s0)
ffffffe000203b08:	fe843783          	ld	a5,-24(s0)
ffffffe000203b0c:	00f707b3          	add	a5,a4,a5
ffffffe000203b10:	fd442703          	lw	a4,-44(s0)
ffffffe000203b14:	0ff77713          	zext.b	a4,a4
ffffffe000203b18:	00e78023          	sb	a4,0(a5)
    for (uint64_t i = 0; i < n; ++i) {
ffffffe000203b1c:	fe843783          	ld	a5,-24(s0)
ffffffe000203b20:	00178793          	addi	a5,a5,1
ffffffe000203b24:	fef43423          	sd	a5,-24(s0)
ffffffe000203b28:	fe843703          	ld	a4,-24(s0)
ffffffe000203b2c:	fc843783          	ld	a5,-56(s0)
ffffffe000203b30:	fcf76ae3          	bltu	a4,a5,ffffffe000203b04 <memset+0x2c>
    }
    return dest;
ffffffe000203b34:	fd843783          	ld	a5,-40(s0)
}
ffffffe000203b38:	00078513          	mv	a0,a5
ffffffe000203b3c:	03813403          	ld	s0,56(sp)
ffffffe000203b40:	04010113          	addi	sp,sp,64
ffffffe000203b44:	00008067          	ret

ffffffe000203b48 <memcpy>:

void *memcpy(void *dst, const void *src, uint64_t n)
{
ffffffe000203b48:	fb010113          	addi	sp,sp,-80
ffffffe000203b4c:	04813423          	sd	s0,72(sp)
ffffffe000203b50:	05010413          	addi	s0,sp,80
ffffffe000203b54:	fca43423          	sd	a0,-56(s0)
ffffffe000203b58:	fcb43023          	sd	a1,-64(s0)
ffffffe000203b5c:	fac43c23          	sd	a2,-72(s0)
    unsigned char *d = dst;
ffffffe000203b60:	fc843783          	ld	a5,-56(s0)
ffffffe000203b64:	fef43023          	sd	a5,-32(s0)
    const unsigned char *s = src;
ffffffe000203b68:	fc043783          	ld	a5,-64(s0)
ffffffe000203b6c:	fcf43c23          	sd	a5,-40(s0)

    for (uint64_t i = 0; i < n; i++) {
ffffffe000203b70:	fe043423          	sd	zero,-24(s0)
ffffffe000203b74:	0300006f          	j	ffffffe000203ba4 <memcpy+0x5c>
        d[i] = s[i];
ffffffe000203b78:	fd843703          	ld	a4,-40(s0)
ffffffe000203b7c:	fe843783          	ld	a5,-24(s0)
ffffffe000203b80:	00f70733          	add	a4,a4,a5
ffffffe000203b84:	fe043683          	ld	a3,-32(s0)
ffffffe000203b88:	fe843783          	ld	a5,-24(s0)
ffffffe000203b8c:	00f687b3          	add	a5,a3,a5
ffffffe000203b90:	00074703          	lbu	a4,0(a4)
ffffffe000203b94:	00e78023          	sb	a4,0(a5)
    for (uint64_t i = 0; i < n; i++) {
ffffffe000203b98:	fe843783          	ld	a5,-24(s0)
ffffffe000203b9c:	00178793          	addi	a5,a5,1
ffffffe000203ba0:	fef43423          	sd	a5,-24(s0)
ffffffe000203ba4:	fe843703          	ld	a4,-24(s0)
ffffffe000203ba8:	fb843783          	ld	a5,-72(s0)
ffffffe000203bac:	fcf766e3          	bltu	a4,a5,ffffffe000203b78 <memcpy+0x30>
    }

    return dst;
ffffffe000203bb0:	fc843783          	ld	a5,-56(s0)
}
ffffffe000203bb4:	00078513          	mv	a0,a5
ffffffe000203bb8:	04813403          	ld	s0,72(sp)
ffffffe000203bbc:	05010113          	addi	sp,sp,80
ffffffe000203bc0:	00008067          	ret

ffffffe000203bc4 <memcmp>:

int memcmp(const void *a, const void *b, uint64_t n)
{
ffffffe000203bc4:	fb010113          	addi	sp,sp,-80
ffffffe000203bc8:	04813423          	sd	s0,72(sp)
ffffffe000203bcc:	05010413          	addi	s0,sp,80
ffffffe000203bd0:	fca43423          	sd	a0,-56(s0)
ffffffe000203bd4:	fcb43023          	sd	a1,-64(s0)
ffffffe000203bd8:	fac43c23          	sd	a2,-72(s0)
    const unsigned char *x = a;
ffffffe000203bdc:	fc843783          	ld	a5,-56(s0)
ffffffe000203be0:	fef43023          	sd	a5,-32(s0)
    const unsigned char *y = b;
ffffffe000203be4:	fc043783          	ld	a5,-64(s0)
ffffffe000203be8:	fcf43c23          	sd	a5,-40(s0)

    for (uint64_t i = 0; i < n; i++) {
ffffffe000203bec:	fe043423          	sd	zero,-24(s0)
ffffffe000203bf0:	06c0006f          	j	ffffffe000203c5c <memcmp+0x98>
        if (x[i] != y[i])
ffffffe000203bf4:	fe043703          	ld	a4,-32(s0)
ffffffe000203bf8:	fe843783          	ld	a5,-24(s0)
ffffffe000203bfc:	00f707b3          	add	a5,a4,a5
ffffffe000203c00:	0007c683          	lbu	a3,0(a5)
ffffffe000203c04:	fd843703          	ld	a4,-40(s0)
ffffffe000203c08:	fe843783          	ld	a5,-24(s0)
ffffffe000203c0c:	00f707b3          	add	a5,a4,a5
ffffffe000203c10:	0007c783          	lbu	a5,0(a5)
ffffffe000203c14:	00068713          	mv	a4,a3
ffffffe000203c18:	02f70c63          	beq	a4,a5,ffffffe000203c50 <memcmp+0x8c>
            return (int)x[i] - (int)y[i];
ffffffe000203c1c:	fe043703          	ld	a4,-32(s0)
ffffffe000203c20:	fe843783          	ld	a5,-24(s0)
ffffffe000203c24:	00f707b3          	add	a5,a4,a5
ffffffe000203c28:	0007c783          	lbu	a5,0(a5)
ffffffe000203c2c:	0007871b          	sext.w	a4,a5
ffffffe000203c30:	fd843683          	ld	a3,-40(s0)
ffffffe000203c34:	fe843783          	ld	a5,-24(s0)
ffffffe000203c38:	00f687b3          	add	a5,a3,a5
ffffffe000203c3c:	0007c783          	lbu	a5,0(a5)
ffffffe000203c40:	0007879b          	sext.w	a5,a5
ffffffe000203c44:	40f707bb          	subw	a5,a4,a5
ffffffe000203c48:	0007879b          	sext.w	a5,a5
ffffffe000203c4c:	0200006f          	j	ffffffe000203c6c <memcmp+0xa8>
    for (uint64_t i = 0; i < n; i++) {
ffffffe000203c50:	fe843783          	ld	a5,-24(s0)
ffffffe000203c54:	00178793          	addi	a5,a5,1
ffffffe000203c58:	fef43423          	sd	a5,-24(s0)
ffffffe000203c5c:	fe843703          	ld	a4,-24(s0)
ffffffe000203c60:	fb843783          	ld	a5,-72(s0)
ffffffe000203c64:	f8f768e3          	bltu	a4,a5,ffffffe000203bf4 <memcmp+0x30>
    }
    return 0;
ffffffe000203c68:	00000793          	li	a5,0
}
ffffffe000203c6c:	00078513          	mv	a0,a5
ffffffe000203c70:	04813403          	ld	s0,72(sp)
ffffffe000203c74:	05010113          	addi	sp,sp,80
ffffffe000203c78:	00008067          	ret

ffffffe000203c7c <strlen>:

uint64_t strlen(const char *s)
{
ffffffe000203c7c:	fd010113          	addi	sp,sp,-48
ffffffe000203c80:	02813423          	sd	s0,40(sp)
ffffffe000203c84:	03010413          	addi	s0,sp,48
ffffffe000203c88:	fca43c23          	sd	a0,-40(s0)
    uint64_t n = 0;
ffffffe000203c8c:	fe043423          	sd	zero,-24(s0)
    while (s[n] != '\0')
ffffffe000203c90:	0100006f          	j	ffffffe000203ca0 <strlen+0x24>
        n++;
ffffffe000203c94:	fe843783          	ld	a5,-24(s0)
ffffffe000203c98:	00178793          	addi	a5,a5,1
ffffffe000203c9c:	fef43423          	sd	a5,-24(s0)
    while (s[n] != '\0')
ffffffe000203ca0:	fd843703          	ld	a4,-40(s0)
ffffffe000203ca4:	fe843783          	ld	a5,-24(s0)
ffffffe000203ca8:	00f707b3          	add	a5,a4,a5
ffffffe000203cac:	0007c783          	lbu	a5,0(a5)
ffffffe000203cb0:	fe0792e3          	bnez	a5,ffffffe000203c94 <strlen+0x18>
    return n;
ffffffe000203cb4:	fe843783          	ld	a5,-24(s0)
}
ffffffe000203cb8:	00078513          	mv	a0,a5
ffffffe000203cbc:	02813403          	ld	s0,40(sp)
ffffffe000203cc0:	03010113          	addi	sp,sp,48
ffffffe000203cc4:	00008067          	ret

ffffffe000203cc8 <cluster_to_sector>:
struct fat32_volume fat32_volume;

uint8_t fat32_buf[VIRTIO_BLK_SECTOR_SIZE];
uint8_t fat32_table_buf[VIRTIO_BLK_SECTOR_SIZE];

uint64_t cluster_to_sector(uint64_t cluster) {
ffffffe000203cc8:	fe010113          	addi	sp,sp,-32
ffffffe000203ccc:	00813c23          	sd	s0,24(sp)
ffffffe000203cd0:	02010413          	addi	s0,sp,32
ffffffe000203cd4:	fea43423          	sd	a0,-24(s0)
    return (cluster - 2) * fat32_volume.sec_per_cluster + fat32_volume.first_data_sec;
ffffffe000203cd8:	fe843783          	ld	a5,-24(s0)
ffffffe000203cdc:	ffe78713          	addi	a4,a5,-2
ffffffe000203ce0:	0000c797          	auipc	a5,0xc
ffffffe000203ce4:	52078793          	addi	a5,a5,1312 # ffffffe000210200 <fat32_volume>
ffffffe000203ce8:	0107b783          	ld	a5,16(a5)
ffffffe000203cec:	02f70733          	mul	a4,a4,a5
ffffffe000203cf0:	0000c797          	auipc	a5,0xc
ffffffe000203cf4:	51078793          	addi	a5,a5,1296 # ffffffe000210200 <fat32_volume>
ffffffe000203cf8:	0007b783          	ld	a5,0(a5)
ffffffe000203cfc:	00f707b3          	add	a5,a4,a5
}
ffffffe000203d00:	00078513          	mv	a0,a5
ffffffe000203d04:	01813403          	ld	s0,24(sp)
ffffffe000203d08:	02010113          	addi	sp,sp,32
ffffffe000203d0c:	00008067          	ret

ffffffe000203d10 <next_cluster>:

uint32_t next_cluster(uint64_t cluster) {
ffffffe000203d10:	fc010113          	addi	sp,sp,-64
ffffffe000203d14:	02113c23          	sd	ra,56(sp)
ffffffe000203d18:	02813823          	sd	s0,48(sp)
ffffffe000203d1c:	04010413          	addi	s0,sp,64
ffffffe000203d20:	fca43423          	sd	a0,-56(s0)
    uint64_t fat_offset = cluster * 4;
ffffffe000203d24:	fc843783          	ld	a5,-56(s0)
ffffffe000203d28:	00279793          	slli	a5,a5,0x2
ffffffe000203d2c:	fef43423          	sd	a5,-24(s0)
    uint64_t fat_sector = fat32_volume.first_fat_sec + fat_offset / VIRTIO_BLK_SECTOR_SIZE;
ffffffe000203d30:	0000c797          	auipc	a5,0xc
ffffffe000203d34:	4d078793          	addi	a5,a5,1232 # ffffffe000210200 <fat32_volume>
ffffffe000203d38:	0087b703          	ld	a4,8(a5)
ffffffe000203d3c:	fe843783          	ld	a5,-24(s0)
ffffffe000203d40:	0097d793          	srli	a5,a5,0x9
ffffffe000203d44:	00f707b3          	add	a5,a4,a5
ffffffe000203d48:	fef43023          	sd	a5,-32(s0)
    virtio_blk_read_sector(fat_sector, fat32_table_buf);
ffffffe000203d4c:	0000c597          	auipc	a1,0xc
ffffffe000203d50:	6d458593          	addi	a1,a1,1748 # ffffffe000210420 <fat32_table_buf>
ffffffe000203d54:	fe043503          	ld	a0,-32(s0)
ffffffe000203d58:	280010ef          	jal	ffffffe000204fd8 <virtio_blk_read_sector>
    int index_in_sector = fat_offset % (VIRTIO_BLK_SECTOR_SIZE / sizeof(uint32_t));
ffffffe000203d5c:	fe843783          	ld	a5,-24(s0)
ffffffe000203d60:	0007879b          	sext.w	a5,a5
ffffffe000203d64:	07f7f793          	andi	a5,a5,127
ffffffe000203d68:	fcf42e23          	sw	a5,-36(s0)
    return *(uint32_t*)(fat32_table_buf + index_in_sector);
ffffffe000203d6c:	fdc42703          	lw	a4,-36(s0)
ffffffe000203d70:	0000c797          	auipc	a5,0xc
ffffffe000203d74:	6b078793          	addi	a5,a5,1712 # ffffffe000210420 <fat32_table_buf>
ffffffe000203d78:	00f707b3          	add	a5,a4,a5
ffffffe000203d7c:	0007a783          	lw	a5,0(a5)
}
ffffffe000203d80:	00078513          	mv	a0,a5
ffffffe000203d84:	03813083          	ld	ra,56(sp)
ffffffe000203d88:	03013403          	ld	s0,48(sp)
ffffffe000203d8c:	04010113          	addi	sp,sp,64
ffffffe000203d90:	00008067          	ret

ffffffe000203d94 <fat32_init>:

void fat32_init(uint64_t lba, uint64_t size) {
ffffffe000203d94:	fe010113          	addi	sp,sp,-32
ffffffe000203d98:	00113c23          	sd	ra,24(sp)
ffffffe000203d9c:	00813823          	sd	s0,16(sp)
ffffffe000203da0:	02010413          	addi	s0,sp,32
ffffffe000203da4:	fea43423          	sd	a0,-24(s0)
ffffffe000203da8:	feb43023          	sd	a1,-32(s0)
    virtio_blk_read_sector(lba, (void*)&fat32_header);
ffffffe000203dac:	0000c597          	auipc	a1,0xc
ffffffe000203db0:	25458593          	addi	a1,a1,596 # ffffffe000210000 <fat32_header>
ffffffe000203db4:	fe843503          	ld	a0,-24(s0)
ffffffe000203db8:	220010ef          	jal	ffffffe000204fd8 <virtio_blk_read_sector>
    fat32_volume.first_fat_sec = 0/* to calculate */;
ffffffe000203dbc:	0000c797          	auipc	a5,0xc
ffffffe000203dc0:	44478793          	addi	a5,a5,1092 # ffffffe000210200 <fat32_volume>
ffffffe000203dc4:	0007b423          	sd	zero,8(a5)
    fat32_volume.sec_per_cluster = 0/* to calculate */;
ffffffe000203dc8:	0000c797          	auipc	a5,0xc
ffffffe000203dcc:	43878793          	addi	a5,a5,1080 # ffffffe000210200 <fat32_volume>
ffffffe000203dd0:	0007b823          	sd	zero,16(a5)
    fat32_volume.first_data_sec = 0/* to calculate */;
ffffffe000203dd4:	0000c797          	auipc	a5,0xc
ffffffe000203dd8:	42c78793          	addi	a5,a5,1068 # ffffffe000210200 <fat32_volume>
ffffffe000203ddc:	0007b023          	sd	zero,0(a5)
    fat32_volume.fat_sz = 0/* to calculate */;
ffffffe000203de0:	0000c797          	auipc	a5,0xc
ffffffe000203de4:	42078793          	addi	a5,a5,1056 # ffffffe000210200 <fat32_volume>
ffffffe000203de8:	0007bc23          	sd	zero,24(a5)
}
ffffffe000203dec:	00000013          	nop
ffffffe000203df0:	01813083          	ld	ra,24(sp)
ffffffe000203df4:	01013403          	ld	s0,16(sp)
ffffffe000203df8:	02010113          	addi	sp,sp,32
ffffffe000203dfc:	00008067          	ret

ffffffe000203e00 <is_fat32>:

int is_fat32(uint64_t lba) {
ffffffe000203e00:	fe010113          	addi	sp,sp,-32
ffffffe000203e04:	00113c23          	sd	ra,24(sp)
ffffffe000203e08:	00813823          	sd	s0,16(sp)
ffffffe000203e0c:	02010413          	addi	s0,sp,32
ffffffe000203e10:	fea43423          	sd	a0,-24(s0)
    virtio_blk_read_sector(lba, (void*)&fat32_header);
ffffffe000203e14:	0000c597          	auipc	a1,0xc
ffffffe000203e18:	1ec58593          	addi	a1,a1,492 # ffffffe000210000 <fat32_header>
ffffffe000203e1c:	fe843503          	ld	a0,-24(s0)
ffffffe000203e20:	1b8010ef          	jal	ffffffe000204fd8 <virtio_blk_read_sector>
    if (fat32_header.boot_sector_signature != 0xaa55) {
ffffffe000203e24:	0000c797          	auipc	a5,0xc
ffffffe000203e28:	1dc78793          	addi	a5,a5,476 # ffffffe000210000 <fat32_header>
ffffffe000203e2c:	1fe7d783          	lhu	a5,510(a5)
ffffffe000203e30:	0007871b          	sext.w	a4,a5
ffffffe000203e34:	0000b7b7          	lui	a5,0xb
ffffffe000203e38:	a5578793          	addi	a5,a5,-1451 # aa55 <PGSIZE+0x9a55>
ffffffe000203e3c:	00f70663          	beq	a4,a5,ffffffe000203e48 <is_fat32+0x48>
        return 0;
ffffffe000203e40:	00000793          	li	a5,0
ffffffe000203e44:	0080006f          	j	ffffffe000203e4c <is_fat32+0x4c>
    }
    return 1;
ffffffe000203e48:	00100793          	li	a5,1
}
ffffffe000203e4c:	00078513          	mv	a0,a5
ffffffe000203e50:	01813083          	ld	ra,24(sp)
ffffffe000203e54:	01013403          	ld	s0,16(sp)
ffffffe000203e58:	02010113          	addi	sp,sp,32
ffffffe000203e5c:	00008067          	ret

ffffffe000203e60 <next_slash>:

int next_slash(const char* path) {  // util function to be used in fat32_open_file
ffffffe000203e60:	fd010113          	addi	sp,sp,-48
ffffffe000203e64:	02813423          	sd	s0,40(sp)
ffffffe000203e68:	03010413          	addi	s0,sp,48
ffffffe000203e6c:	fca43c23          	sd	a0,-40(s0)
    int i = 0;
ffffffe000203e70:	fe042623          	sw	zero,-20(s0)
    while (path[i] != '\0' && path[i] != '/') {
ffffffe000203e74:	0100006f          	j	ffffffe000203e84 <next_slash+0x24>
        i++;
ffffffe000203e78:	fec42783          	lw	a5,-20(s0)
ffffffe000203e7c:	0017879b          	addiw	a5,a5,1
ffffffe000203e80:	fef42623          	sw	a5,-20(s0)
    while (path[i] != '\0' && path[i] != '/') {
ffffffe000203e84:	fec42783          	lw	a5,-20(s0)
ffffffe000203e88:	fd843703          	ld	a4,-40(s0)
ffffffe000203e8c:	00f707b3          	add	a5,a4,a5
ffffffe000203e90:	0007c783          	lbu	a5,0(a5)
ffffffe000203e94:	02078063          	beqz	a5,ffffffe000203eb4 <next_slash+0x54>
ffffffe000203e98:	fec42783          	lw	a5,-20(s0)
ffffffe000203e9c:	fd843703          	ld	a4,-40(s0)
ffffffe000203ea0:	00f707b3          	add	a5,a4,a5
ffffffe000203ea4:	0007c783          	lbu	a5,0(a5)
ffffffe000203ea8:	00078713          	mv	a4,a5
ffffffe000203eac:	02f00793          	li	a5,47
ffffffe000203eb0:	fcf714e3          	bne	a4,a5,ffffffe000203e78 <next_slash+0x18>
    }
    if (path[i] == '\0') {
ffffffe000203eb4:	fec42783          	lw	a5,-20(s0)
ffffffe000203eb8:	fd843703          	ld	a4,-40(s0)
ffffffe000203ebc:	00f707b3          	add	a5,a4,a5
ffffffe000203ec0:	0007c783          	lbu	a5,0(a5)
ffffffe000203ec4:	00079663          	bnez	a5,ffffffe000203ed0 <next_slash+0x70>
        return -1;
ffffffe000203ec8:	fff00793          	li	a5,-1
ffffffe000203ecc:	0080006f          	j	ffffffe000203ed4 <next_slash+0x74>
    }
    return i;
ffffffe000203ed0:	fec42783          	lw	a5,-20(s0)
}
ffffffe000203ed4:	00078513          	mv	a0,a5
ffffffe000203ed8:	02813403          	ld	s0,40(sp)
ffffffe000203edc:	03010113          	addi	sp,sp,48
ffffffe000203ee0:	00008067          	ret

ffffffe000203ee4 <to_upper_case>:

void to_upper_case(char *str) {     // util function to be used in fat32_open_file
ffffffe000203ee4:	fd010113          	addi	sp,sp,-48
ffffffe000203ee8:	02813423          	sd	s0,40(sp)
ffffffe000203eec:	03010413          	addi	s0,sp,48
ffffffe000203ef0:	fca43c23          	sd	a0,-40(s0)
    for (int i = 0; str[i] != '\0'; i++) {
ffffffe000203ef4:	fe042623          	sw	zero,-20(s0)
ffffffe000203ef8:	0700006f          	j	ffffffe000203f68 <to_upper_case+0x84>
        if (str[i] >= 'a' && str[i] <= 'z') {
ffffffe000203efc:	fec42783          	lw	a5,-20(s0)
ffffffe000203f00:	fd843703          	ld	a4,-40(s0)
ffffffe000203f04:	00f707b3          	add	a5,a4,a5
ffffffe000203f08:	0007c783          	lbu	a5,0(a5)
ffffffe000203f0c:	00078713          	mv	a4,a5
ffffffe000203f10:	06000793          	li	a5,96
ffffffe000203f14:	04e7f463          	bgeu	a5,a4,ffffffe000203f5c <to_upper_case+0x78>
ffffffe000203f18:	fec42783          	lw	a5,-20(s0)
ffffffe000203f1c:	fd843703          	ld	a4,-40(s0)
ffffffe000203f20:	00f707b3          	add	a5,a4,a5
ffffffe000203f24:	0007c783          	lbu	a5,0(a5)
ffffffe000203f28:	00078713          	mv	a4,a5
ffffffe000203f2c:	07a00793          	li	a5,122
ffffffe000203f30:	02e7e663          	bltu	a5,a4,ffffffe000203f5c <to_upper_case+0x78>
            str[i] -= 32;
ffffffe000203f34:	fec42783          	lw	a5,-20(s0)
ffffffe000203f38:	fd843703          	ld	a4,-40(s0)
ffffffe000203f3c:	00f707b3          	add	a5,a4,a5
ffffffe000203f40:	0007c703          	lbu	a4,0(a5)
ffffffe000203f44:	fec42783          	lw	a5,-20(s0)
ffffffe000203f48:	fd843683          	ld	a3,-40(s0)
ffffffe000203f4c:	00f687b3          	add	a5,a3,a5
ffffffe000203f50:	fe07071b          	addiw	a4,a4,-32
ffffffe000203f54:	0ff77713          	zext.b	a4,a4
ffffffe000203f58:	00e78023          	sb	a4,0(a5)
    for (int i = 0; str[i] != '\0'; i++) {
ffffffe000203f5c:	fec42783          	lw	a5,-20(s0)
ffffffe000203f60:	0017879b          	addiw	a5,a5,1
ffffffe000203f64:	fef42623          	sw	a5,-20(s0)
ffffffe000203f68:	fec42783          	lw	a5,-20(s0)
ffffffe000203f6c:	fd843703          	ld	a4,-40(s0)
ffffffe000203f70:	00f707b3          	add	a5,a4,a5
ffffffe000203f74:	0007c783          	lbu	a5,0(a5)
ffffffe000203f78:	f80792e3          	bnez	a5,ffffffe000203efc <to_upper_case+0x18>
        }
    }
}
ffffffe000203f7c:	00000013          	nop
ffffffe000203f80:	00000013          	nop
ffffffe000203f84:	02813403          	ld	s0,40(sp)
ffffffe000203f88:	03010113          	addi	sp,sp,48
ffffffe000203f8c:	00008067          	ret

ffffffe000203f90 <fat32_open_file>:

struct fat32_file fat32_open_file(const char *path) {
ffffffe000203f90:	fc010113          	addi	sp,sp,-64
ffffffe000203f94:	02813c23          	sd	s0,56(sp)
ffffffe000203f98:	04010413          	addi	s0,sp,64
ffffffe000203f9c:	fca43423          	sd	a0,-56(s0)
    struct fat32_file file;
    /* todo: open the file according to path */
    return file;
ffffffe000203fa0:	fd043783          	ld	a5,-48(s0)
ffffffe000203fa4:	fef43023          	sd	a5,-32(s0)
ffffffe000203fa8:	fd842783          	lw	a5,-40(s0)
ffffffe000203fac:	fef42423          	sw	a5,-24(s0)
ffffffe000203fb0:	00000793          	li	a5,0
ffffffe000203fb4:	fe046583          	lwu	a1,-32(s0)
ffffffe000203fb8:	fff00713          	li	a4,-1
ffffffe000203fbc:	02075713          	srli	a4,a4,0x20
ffffffe000203fc0:	00e5f733          	and	a4,a1,a4
ffffffe000203fc4:	fff00593          	li	a1,-1
ffffffe000203fc8:	02059593          	slli	a1,a1,0x20
ffffffe000203fcc:	00b7f7b3          	and	a5,a5,a1
ffffffe000203fd0:	00e7e7b3          	or	a5,a5,a4
ffffffe000203fd4:	fe446703          	lwu	a4,-28(s0)
ffffffe000203fd8:	02071713          	slli	a4,a4,0x20
ffffffe000203fdc:	fff00593          	li	a1,-1
ffffffe000203fe0:	0205d593          	srli	a1,a1,0x20
ffffffe000203fe4:	00b7f7b3          	and	a5,a5,a1
ffffffe000203fe8:	00e7e7b3          	or	a5,a5,a4
ffffffe000203fec:	00000713          	li	a4,0
ffffffe000203ff0:	fe846503          	lwu	a0,-24(s0)
ffffffe000203ff4:	fff00593          	li	a1,-1
ffffffe000203ff8:	0205d593          	srli	a1,a1,0x20
ffffffe000203ffc:	00b575b3          	and	a1,a0,a1
ffffffe000204000:	fff00513          	li	a0,-1
ffffffe000204004:	02051513          	slli	a0,a0,0x20
ffffffe000204008:	00a77733          	and	a4,a4,a0
ffffffe00020400c:	00b76733          	or	a4,a4,a1
ffffffe000204010:	00078613          	mv	a2,a5
ffffffe000204014:	00070693          	mv	a3,a4
ffffffe000204018:	00060713          	mv	a4,a2
ffffffe00020401c:	00068793          	mv	a5,a3
}
ffffffe000204020:	00070513          	mv	a0,a4
ffffffe000204024:	00078593          	mv	a1,a5
ffffffe000204028:	03813403          	ld	s0,56(sp)
ffffffe00020402c:	04010113          	addi	sp,sp,64
ffffffe000204030:	00008067          	ret

ffffffe000204034 <fat32_lseek>:

int64_t fat32_lseek(struct file* file, int64_t offset, uint64_t whence) {
ffffffe000204034:	fd010113          	addi	sp,sp,-48
ffffffe000204038:	02113423          	sd	ra,40(sp)
ffffffe00020403c:	02813023          	sd	s0,32(sp)
ffffffe000204040:	03010413          	addi	s0,sp,48
ffffffe000204044:	fea43423          	sd	a0,-24(s0)
ffffffe000204048:	feb43023          	sd	a1,-32(s0)
ffffffe00020404c:	fcc43c23          	sd	a2,-40(s0)
    if (whence == SEEK_SET) {
ffffffe000204050:	fd843783          	ld	a5,-40(s0)
ffffffe000204054:	00079863          	bnez	a5,ffffffe000204064 <fat32_lseek+0x30>
        file->cfo = 0/* to calculate */;
ffffffe000204058:	fe843783          	ld	a5,-24(s0)
ffffffe00020405c:	0007b423          	sd	zero,8(a5)
ffffffe000204060:	0480006f          	j	ffffffe0002040a8 <fat32_lseek+0x74>
    } else if (whence == SEEK_CUR) {
ffffffe000204064:	fd843703          	ld	a4,-40(s0)
ffffffe000204068:	00100793          	li	a5,1
ffffffe00020406c:	00f71863          	bne	a4,a5,ffffffe00020407c <fat32_lseek+0x48>
        file->cfo = 0/* to calculate */;
ffffffe000204070:	fe843783          	ld	a5,-24(s0)
ffffffe000204074:	0007b423          	sd	zero,8(a5)
ffffffe000204078:	0300006f          	j	ffffffe0002040a8 <fat32_lseek+0x74>
    } else if (whence == SEEK_END) {
ffffffe00020407c:	fd843703          	ld	a4,-40(s0)
ffffffe000204080:	00200793          	li	a5,2
ffffffe000204084:	00f71863          	bne	a4,a5,ffffffe000204094 <fat32_lseek+0x60>
        /* Calculate file length */
        file->cfo = 0/* to calculate */;
ffffffe000204088:	fe843783          	ld	a5,-24(s0)
ffffffe00020408c:	0007b423          	sd	zero,8(a5)
ffffffe000204090:	0180006f          	j	ffffffe0002040a8 <fat32_lseek+0x74>
    } else {
        printk("fat32_lseek: whence not implemented\n");
ffffffe000204094:	00002517          	auipc	a0,0x2
ffffffe000204098:	46450513          	addi	a0,a0,1124 # ffffffe0002064f8 <lowerxdigits.0+0x20>
ffffffe00020409c:	91dff0ef          	jal	ffffffe0002039b8 <printk>
        while (1);
ffffffe0002040a0:	00000013          	nop
ffffffe0002040a4:	ffdff06f          	j	ffffffe0002040a0 <fat32_lseek+0x6c>
    }
    return file->cfo;
ffffffe0002040a8:	fe843783          	ld	a5,-24(s0)
ffffffe0002040ac:	0087b783          	ld	a5,8(a5)
}
ffffffe0002040b0:	00078513          	mv	a0,a5
ffffffe0002040b4:	02813083          	ld	ra,40(sp)
ffffffe0002040b8:	02013403          	ld	s0,32(sp)
ffffffe0002040bc:	03010113          	addi	sp,sp,48
ffffffe0002040c0:	00008067          	ret

ffffffe0002040c4 <fat32_table_sector_of_cluster>:

uint64_t fat32_table_sector_of_cluster(uint32_t cluster) {
ffffffe0002040c4:	fe010113          	addi	sp,sp,-32
ffffffe0002040c8:	00813c23          	sd	s0,24(sp)
ffffffe0002040cc:	02010413          	addi	s0,sp,32
ffffffe0002040d0:	00050793          	mv	a5,a0
ffffffe0002040d4:	fef42623          	sw	a5,-20(s0)
    return fat32_volume.first_fat_sec + cluster / (VIRTIO_BLK_SECTOR_SIZE / sizeof(uint32_t));
ffffffe0002040d8:	0000c797          	auipc	a5,0xc
ffffffe0002040dc:	12878793          	addi	a5,a5,296 # ffffffe000210200 <fat32_volume>
ffffffe0002040e0:	0087b703          	ld	a4,8(a5)
ffffffe0002040e4:	fec42783          	lw	a5,-20(s0)
ffffffe0002040e8:	0077d79b          	srliw	a5,a5,0x7
ffffffe0002040ec:	0007879b          	sext.w	a5,a5
ffffffe0002040f0:	02079793          	slli	a5,a5,0x20
ffffffe0002040f4:	0207d793          	srli	a5,a5,0x20
ffffffe0002040f8:	00f707b3          	add	a5,a4,a5
}
ffffffe0002040fc:	00078513          	mv	a0,a5
ffffffe000204100:	01813403          	ld	s0,24(sp)
ffffffe000204104:	02010113          	addi	sp,sp,32
ffffffe000204108:	00008067          	ret

ffffffe00020410c <fat32_read>:

int64_t fat32_read(struct file* file, void* buf, uint64_t len) {
ffffffe00020410c:	fd010113          	addi	sp,sp,-48
ffffffe000204110:	02813423          	sd	s0,40(sp)
ffffffe000204114:	03010413          	addi	s0,sp,48
ffffffe000204118:	fea43423          	sd	a0,-24(s0)
ffffffe00020411c:	feb43023          	sd	a1,-32(s0)
ffffffe000204120:	fcc43c23          	sd	a2,-40(s0)
    /* todo: read content to buf, and return read length */
    return 0;
ffffffe000204124:	00000793          	li	a5,0
}
ffffffe000204128:	00078513          	mv	a0,a5
ffffffe00020412c:	02813403          	ld	s0,40(sp)
ffffffe000204130:	03010113          	addi	sp,sp,48
ffffffe000204134:	00008067          	ret

ffffffe000204138 <fat32_write>:

int64_t fat32_write(struct file* file, const void* buf, uint64_t len) {
ffffffe000204138:	fd010113          	addi	sp,sp,-48
ffffffe00020413c:	02813423          	sd	s0,40(sp)
ffffffe000204140:	03010413          	addi	s0,sp,48
ffffffe000204144:	fea43423          	sd	a0,-24(s0)
ffffffe000204148:	feb43023          	sd	a1,-32(s0)
ffffffe00020414c:	fcc43c23          	sd	a2,-40(s0)
    /* todo: fat32_write */
    return 0;
ffffffe000204150:	00000793          	li	a5,0
ffffffe000204154:	00078513          	mv	a0,a5
ffffffe000204158:	02813403          	ld	s0,40(sp)
ffffffe00020415c:	03010113          	addi	sp,sp,48
ffffffe000204160:	00008067          	ret

ffffffe000204164 <file_init>:
#include "mm.h"
#include "string.h"
#include "printk.h"
#include "fat32.h"

struct files_struct *file_init() {
ffffffe000204164:	fe010113          	addi	sp,sp,-32
ffffffe000204168:	00113c23          	sd	ra,24(sp)
ffffffe00020416c:	00813823          	sd	s0,16(sp)
ffffffe000204170:	02010413          	addi	s0,sp,32
    // todo: alloc pages for files_struct, and initialize stdin, stdout, stderr
    uint64_t pages = (sizeof(struct files_struct) + PGSIZE - 1) / PGSIZE;
ffffffe000204174:	00100793          	li	a5,1
ffffffe000204178:	fef43423          	sd	a5,-24(s0)
    struct files_struct *ret = alloc_pages(pages);
ffffffe00020417c:	fe843503          	ld	a0,-24(s0)
ffffffe000204180:	fb8fc0ef          	jal	ffffffe000200938 <alloc_pages>
ffffffe000204184:	fea43023          	sd	a0,-32(s0)
     if (ret == NULL) {
ffffffe000204188:	fe043783          	ld	a5,-32(s0)
ffffffe00020418c:	00079663          	bnez	a5,ffffffe000204198 <file_init+0x34>
	return NULL;
ffffffe000204190:	00000793          	li	a5,0
ffffffe000204194:	0dc0006f          	j	ffffffe000204270 <file_init+0x10c>
     }
     memset(ret, 0, sizeof(struct files_struct));
ffffffe000204198:	000017b7          	lui	a5,0x1
ffffffe00020419c:	88078613          	addi	a2,a5,-1920 # 880 <PGSIZE-0x780>
ffffffe0002041a0:	00000593          	li	a1,0
ffffffe0002041a4:	fe043503          	ld	a0,-32(s0)
ffffffe0002041a8:	931ff0ef          	jal	ffffffe000203ad8 <memset>
    
    // stdin
     ret->fd_array[0].opened = 1;
ffffffe0002041ac:	fe043783          	ld	a5,-32(s0)
ffffffe0002041b0:	00100713          	li	a4,1
ffffffe0002041b4:	00e7a023          	sw	a4,0(a5)
     ret->fd_array[0].perms = FILE_READABLE;
ffffffe0002041b8:	fe043783          	ld	a5,-32(s0)
ffffffe0002041bc:	00100713          	li	a4,1
ffffffe0002041c0:	00e7a223          	sw	a4,4(a5)
     ret->fd_array[0].cfo = 0;
ffffffe0002041c4:	fe043783          	ld	a5,-32(s0)
ffffffe0002041c8:	0007b423          	sd	zero,8(a5)
     ret->fd_array[0].lseek = NULL;
ffffffe0002041cc:	fe043783          	ld	a5,-32(s0)
ffffffe0002041d0:	0207b023          	sd	zero,32(a5)
     ret->fd_array[0].write = NULL;
ffffffe0002041d4:	fe043783          	ld	a5,-32(s0)
ffffffe0002041d8:	0207b423          	sd	zero,40(a5)
     ret->fd_array[0].read = stdin_read;
ffffffe0002041dc:	fe043783          	ld	a5,-32(s0)
ffffffe0002041e0:	00000717          	auipc	a4,0x0
ffffffe0002041e4:	46c70713          	addi	a4,a4,1132 # ffffffe00020464c <stdin_read>
ffffffe0002041e8:	02e7b823          	sd	a4,48(a5)
    // stdout
     ret->fd_array[1].opened = 1;
ffffffe0002041ec:	fe043783          	ld	a5,-32(s0)
ffffffe0002041f0:	00100713          	li	a4,1
ffffffe0002041f4:	08e7a423          	sw	a4,136(a5)
     ret->fd_array[1].perms = FILE_WRITABLE;
ffffffe0002041f8:	fe043783          	ld	a5,-32(s0)
ffffffe0002041fc:	00200713          	li	a4,2
ffffffe000204200:	08e7a623          	sw	a4,140(a5)
     ret->fd_array[1].cfo = 0;
ffffffe000204204:	fe043783          	ld	a5,-32(s0)
ffffffe000204208:	0807b823          	sd	zero,144(a5)
     ret->fd_array[1].lseek = NULL;
ffffffe00020420c:	fe043783          	ld	a5,-32(s0)
ffffffe000204210:	0a07b423          	sd	zero,168(a5)
     ret->fd_array[1].write = stdout_write;
ffffffe000204214:	fe043783          	ld	a5,-32(s0)
ffffffe000204218:	00000717          	auipc	a4,0x0
ffffffe00020421c:	4b070713          	addi	a4,a4,1200 # ffffffe0002046c8 <stdout_write>
ffffffe000204220:	0ae7b823          	sd	a4,176(a5)
     ret->fd_array[1].read = NULL;
ffffffe000204224:	fe043783          	ld	a5,-32(s0)
ffffffe000204228:	0a07bc23          	sd	zero,184(a5)
    // stderr
     ret->fd_array[2].opened = 1;
ffffffe00020422c:	fe043783          	ld	a5,-32(s0)
ffffffe000204230:	00100713          	li	a4,1
ffffffe000204234:	10e7a823          	sw	a4,272(a5)
     ret->fd_array[2].perms = FILE_WRITABLE;
ffffffe000204238:	fe043783          	ld	a5,-32(s0)
ffffffe00020423c:	00200713          	li	a4,2
ffffffe000204240:	10e7aa23          	sw	a4,276(a5)
     ret->fd_array[2].cfo = 0;
ffffffe000204244:	fe043783          	ld	a5,-32(s0)
ffffffe000204248:	1007bc23          	sd	zero,280(a5)
     ret->fd_array[2].lseek = NULL;
ffffffe00020424c:	fe043783          	ld	a5,-32(s0)
ffffffe000204250:	1207b823          	sd	zero,304(a5)
     ret->fd_array[2].write = stderr_write;
ffffffe000204254:	fe043783          	ld	a5,-32(s0)
ffffffe000204258:	00000717          	auipc	a4,0x0
ffffffe00020425c:	57470713          	addi	a4,a4,1396 # ffffffe0002047cc <stderr_write>
ffffffe000204260:	12e7bc23          	sd	a4,312(a5)
     ret->fd_array[2].read = NULL;
ffffffe000204264:	fe043783          	ld	a5,-32(s0)
ffffffe000204268:	1407b023          	sd	zero,320(a5)
     return ret;
ffffffe00020426c:	fe043783          	ld	a5,-32(s0)
}
ffffffe000204270:	00078513          	mv	a0,a5
ffffffe000204274:	01813083          	ld	ra,24(sp)
ffffffe000204278:	01013403          	ld	s0,16(sp)
ffffffe00020427c:	02010113          	addi	sp,sp,32
ffffffe000204280:	00008067          	ret

ffffffe000204284 <get_fs_type>:

uint32_t get_fs_type(const char *filename) {
ffffffe000204284:	fd010113          	addi	sp,sp,-48
ffffffe000204288:	02113423          	sd	ra,40(sp)
ffffffe00020428c:	02813023          	sd	s0,32(sp)
ffffffe000204290:	03010413          	addi	s0,sp,48
ffffffe000204294:	fca43c23          	sd	a0,-40(s0)
    uint32_t ret;
    if (memcmp(filename, "/fat32/", 7) == 0) {
ffffffe000204298:	00700613          	li	a2,7
ffffffe00020429c:	00002597          	auipc	a1,0x2
ffffffe0002042a0:	28458593          	addi	a1,a1,644 # ffffffe000206520 <lowerxdigits.0+0x48>
ffffffe0002042a4:	fd843503          	ld	a0,-40(s0)
ffffffe0002042a8:	91dff0ef          	jal	ffffffe000203bc4 <memcmp>
ffffffe0002042ac:	00050793          	mv	a5,a0
ffffffe0002042b0:	00079863          	bnez	a5,ffffffe0002042c0 <get_fs_type+0x3c>
        ret = FS_TYPE_FAT32;
ffffffe0002042b4:	00100793          	li	a5,1
ffffffe0002042b8:	fef42623          	sw	a5,-20(s0)
ffffffe0002042bc:	0340006f          	j	ffffffe0002042f0 <get_fs_type+0x6c>
    } else if (memcmp(filename, "/ext2/", 6) == 0) {
ffffffe0002042c0:	00600613          	li	a2,6
ffffffe0002042c4:	00002597          	auipc	a1,0x2
ffffffe0002042c8:	26458593          	addi	a1,a1,612 # ffffffe000206528 <lowerxdigits.0+0x50>
ffffffe0002042cc:	fd843503          	ld	a0,-40(s0)
ffffffe0002042d0:	8f5ff0ef          	jal	ffffffe000203bc4 <memcmp>
ffffffe0002042d4:	00050793          	mv	a5,a0
ffffffe0002042d8:	00079863          	bnez	a5,ffffffe0002042e8 <get_fs_type+0x64>
        ret = FS_TYPE_EXT2;
ffffffe0002042dc:	00200793          	li	a5,2
ffffffe0002042e0:	fef42623          	sw	a5,-20(s0)
ffffffe0002042e4:	00c0006f          	j	ffffffe0002042f0 <get_fs_type+0x6c>
    } else {
        ret = -1;
ffffffe0002042e8:	fff00793          	li	a5,-1
ffffffe0002042ec:	fef42623          	sw	a5,-20(s0)
    }
    return ret;
ffffffe0002042f0:	fec42783          	lw	a5,-20(s0)
}
ffffffe0002042f4:	00078513          	mv	a0,a5
ffffffe0002042f8:	02813083          	ld	ra,40(sp)
ffffffe0002042fc:	02013403          	ld	s0,32(sp)
ffffffe000204300:	03010113          	addi	sp,sp,48
ffffffe000204304:	00008067          	ret

ffffffe000204308 <file_open>:

int32_t file_open(struct file* file, const char* path, int flags) {
ffffffe000204308:	fc010113          	addi	sp,sp,-64
ffffffe00020430c:	02113c23          	sd	ra,56(sp)
ffffffe000204310:	02813823          	sd	s0,48(sp)
ffffffe000204314:	02913423          	sd	s1,40(sp)
ffffffe000204318:	04010413          	addi	s0,sp,64
ffffffe00020431c:	fca43c23          	sd	a0,-40(s0)
ffffffe000204320:	fcb43823          	sd	a1,-48(s0)
ffffffe000204324:	00060793          	mv	a5,a2
ffffffe000204328:	fcf42623          	sw	a5,-52(s0)
    file->opened = 1;
ffffffe00020432c:	fd843783          	ld	a5,-40(s0)
ffffffe000204330:	00100713          	li	a4,1
ffffffe000204334:	00e7a023          	sw	a4,0(a5)
    file->perms = flags;
ffffffe000204338:	fcc42703          	lw	a4,-52(s0)
ffffffe00020433c:	fd843783          	ld	a5,-40(s0)
ffffffe000204340:	00e7a223          	sw	a4,4(a5)
    file->cfo = 0;
ffffffe000204344:	fd843783          	ld	a5,-40(s0)
ffffffe000204348:	0007b423          	sd	zero,8(a5)
    file->fs_type = get_fs_type(path);
ffffffe00020434c:	fd043503          	ld	a0,-48(s0)
ffffffe000204350:	f35ff0ef          	jal	ffffffe000204284 <get_fs_type>
ffffffe000204354:	00050793          	mv	a5,a0
ffffffe000204358:	0007871b          	sext.w	a4,a5
ffffffe00020435c:	fd843783          	ld	a5,-40(s0)
ffffffe000204360:	00e7a823          	sw	a4,16(a5)
    memcpy(file->path, path, strlen(path) + 1);
ffffffe000204364:	fd843783          	ld	a5,-40(s0)
ffffffe000204368:	03878493          	addi	s1,a5,56
ffffffe00020436c:	fd043503          	ld	a0,-48(s0)
ffffffe000204370:	90dff0ef          	jal	ffffffe000203c7c <strlen>
ffffffe000204374:	00050793          	mv	a5,a0
ffffffe000204378:	0017879b          	addiw	a5,a5,1
ffffffe00020437c:	0007879b          	sext.w	a5,a5
ffffffe000204380:	00078613          	mv	a2,a5
ffffffe000204384:	fd043583          	ld	a1,-48(s0)
ffffffe000204388:	00048513          	mv	a0,s1
ffffffe00020438c:	fbcff0ef          	jal	ffffffe000203b48 <memcpy>

    if (file->fs_type == FS_TYPE_FAT32) {
ffffffe000204390:	fd843783          	ld	a5,-40(s0)
ffffffe000204394:	0107a783          	lw	a5,16(a5)
ffffffe000204398:	00078713          	mv	a4,a5
ffffffe00020439c:	00100793          	li	a5,1
ffffffe0002043a0:	04f71e63          	bne	a4,a5,ffffffe0002043fc <file_open+0xf4>
        file->lseek = fat32_lseek;
ffffffe0002043a4:	fd843783          	ld	a5,-40(s0)
ffffffe0002043a8:	00000717          	auipc	a4,0x0
ffffffe0002043ac:	c8c70713          	addi	a4,a4,-884 # ffffffe000204034 <fat32_lseek>
ffffffe0002043b0:	02e7b023          	sd	a4,32(a5)
        file->write = fat32_write;
ffffffe0002043b4:	fd843783          	ld	a5,-40(s0)
ffffffe0002043b8:	00000717          	auipc	a4,0x0
ffffffe0002043bc:	d8070713          	addi	a4,a4,-640 # ffffffe000204138 <fat32_write>
ffffffe0002043c0:	02e7b423          	sd	a4,40(a5)
        file->read = fat32_read;
ffffffe0002043c4:	fd843783          	ld	a5,-40(s0)
ffffffe0002043c8:	00000717          	auipc	a4,0x0
ffffffe0002043cc:	d4470713          	addi	a4,a4,-700 # ffffffe00020410c <fat32_read>
ffffffe0002043d0:	02e7b823          	sd	a4,48(a5)
        file->fat32_file = fat32_open_file(path);
ffffffe0002043d4:	fd843483          	ld	s1,-40(s0)
ffffffe0002043d8:	fd043503          	ld	a0,-48(s0)
ffffffe0002043dc:	bb5ff0ef          	jal	ffffffe000203f90 <fat32_open_file>
ffffffe0002043e0:	00050713          	mv	a4,a0
ffffffe0002043e4:	00058793          	mv	a5,a1
ffffffe0002043e8:	00e4aa23          	sw	a4,20(s1)
ffffffe0002043ec:	02075693          	srli	a3,a4,0x20
ffffffe0002043f0:	00d4ac23          	sw	a3,24(s1)
ffffffe0002043f4:	00f4ae23          	sw	a5,28(s1)
        return -1;
    } else {
        printk("Unknown fs type: %s\n" , path);
        return -1;
    }
}
ffffffe0002043f8:	0400006f          	j	ffffffe000204438 <file_open+0x130>
    } else if (file->fs_type == FS_TYPE_EXT2) {
ffffffe0002043fc:	fd843783          	ld	a5,-40(s0)
ffffffe000204400:	0107a783          	lw	a5,16(a5)
ffffffe000204404:	00078713          	mv	a4,a5
ffffffe000204408:	00200793          	li	a5,2
ffffffe00020440c:	00f71c63          	bne	a4,a5,ffffffe000204424 <file_open+0x11c>
        printk("Unsupport ext2\n");
ffffffe000204410:	00002517          	auipc	a0,0x2
ffffffe000204414:	12050513          	addi	a0,a0,288 # ffffffe000206530 <lowerxdigits.0+0x58>
ffffffe000204418:	da0ff0ef          	jal	ffffffe0002039b8 <printk>
        return -1;
ffffffe00020441c:	fff00793          	li	a5,-1
ffffffe000204420:	0180006f          	j	ffffffe000204438 <file_open+0x130>
        printk("Unknown fs type: %s\n" , path);
ffffffe000204424:	fd043583          	ld	a1,-48(s0)
ffffffe000204428:	00002517          	auipc	a0,0x2
ffffffe00020442c:	11850513          	addi	a0,a0,280 # ffffffe000206540 <lowerxdigits.0+0x68>
ffffffe000204430:	d88ff0ef          	jal	ffffffe0002039b8 <printk>
        return -1;
ffffffe000204434:	fff00793          	li	a5,-1
}
ffffffe000204438:	00078513          	mv	a0,a5
ffffffe00020443c:	03813083          	ld	ra,56(sp)
ffffffe000204440:	03013403          	ld	s0,48(sp)
ffffffe000204444:	02813483          	ld	s1,40(sp)
ffffffe000204448:	04010113          	addi	sp,sp,64
ffffffe00020444c:	00008067          	ret

ffffffe000204450 <mbr_init>:
#include "fat32.h"

uint8_t mbr_buf[VIRTIO_BLK_SECTOR_SIZE];
struct partition_info partitions[MBR_MAX_PARTITIONS];

void mbr_init() {
ffffffe000204450:	fd010113          	addi	sp,sp,-48
ffffffe000204454:	02113423          	sd	ra,40(sp)
ffffffe000204458:	02813023          	sd	s0,32(sp)
ffffffe00020445c:	03010413          	addi	s0,sp,48
    virtio_blk_read_sector(0, mbr_buf);
ffffffe000204460:	0000c597          	auipc	a1,0xc
ffffffe000204464:	1c058593          	addi	a1,a1,448 # ffffffe000210620 <mbr_buf>
ffffffe000204468:	00000513          	li	a0,0
ffffffe00020446c:	36d000ef          	jal	ffffffe000204fd8 <virtio_blk_read_sector>
    struct mbr_layout *mbr = (struct mbr_layout *)mbr_buf;
ffffffe000204470:	0000c797          	auipc	a5,0xc
ffffffe000204474:	1b078793          	addi	a5,a5,432 # ffffffe000210620 <mbr_buf>
ffffffe000204478:	fef43023          	sd	a5,-32(s0)
    for (int i = 0; i < 4; i++) {
ffffffe00020447c:	fe042623          	sw	zero,-20(s0)
ffffffe000204480:	0d40006f          	j	ffffffe000204554 <mbr_init+0x104>
        if (mbr->partition_table[i].type == 0x83) {
ffffffe000204484:	fe043703          	ld	a4,-32(s0)
ffffffe000204488:	fec42783          	lw	a5,-20(s0)
ffffffe00020448c:	01b78793          	addi	a5,a5,27
ffffffe000204490:	00479793          	slli	a5,a5,0x4
ffffffe000204494:	00f707b3          	add	a5,a4,a5
ffffffe000204498:	0127c783          	lbu	a5,18(a5)
ffffffe00020449c:	00078713          	mv	a4,a5
ffffffe0002044a0:	08300793          	li	a5,131
ffffffe0002044a4:	0af71263          	bne	a4,a5,ffffffe000204548 <mbr_init+0xf8>
            uint32_t lba = mbr->partition_table[i].lba_first_sector;
ffffffe0002044a8:	fe043703          	ld	a4,-32(s0)
ffffffe0002044ac:	fec42783          	lw	a5,-20(s0)
ffffffe0002044b0:	01b78793          	addi	a5,a5,27
ffffffe0002044b4:	00479793          	slli	a5,a5,0x4
ffffffe0002044b8:	00f707b3          	add	a5,a4,a5
ffffffe0002044bc:	0167c703          	lbu	a4,22(a5)
ffffffe0002044c0:	0177c683          	lbu	a3,23(a5)
ffffffe0002044c4:	00869693          	slli	a3,a3,0x8
ffffffe0002044c8:	00e6e733          	or	a4,a3,a4
ffffffe0002044cc:	0187c683          	lbu	a3,24(a5)
ffffffe0002044d0:	01069693          	slli	a3,a3,0x10
ffffffe0002044d4:	00e6e733          	or	a4,a3,a4
ffffffe0002044d8:	0197c783          	lbu	a5,25(a5)
ffffffe0002044dc:	01879793          	slli	a5,a5,0x18
ffffffe0002044e0:	00e7e7b3          	or	a5,a5,a4
ffffffe0002044e4:	fcf42e23          	sw	a5,-36(s0)
            partition_init(i + 1, lba, mbr->partition_table[i].sector_count);
ffffffe0002044e8:	fec42783          	lw	a5,-20(s0)
ffffffe0002044ec:	0017879b          	addiw	a5,a5,1
ffffffe0002044f0:	0007851b          	sext.w	a0,a5
ffffffe0002044f4:	fdc46583          	lwu	a1,-36(s0)
ffffffe0002044f8:	fe043703          	ld	a4,-32(s0)
ffffffe0002044fc:	fec42783          	lw	a5,-20(s0)
ffffffe000204500:	01b78793          	addi	a5,a5,27
ffffffe000204504:	00479793          	slli	a5,a5,0x4
ffffffe000204508:	00f707b3          	add	a5,a4,a5
ffffffe00020450c:	01a7c703          	lbu	a4,26(a5)
ffffffe000204510:	01b7c683          	lbu	a3,27(a5)
ffffffe000204514:	00869693          	slli	a3,a3,0x8
ffffffe000204518:	00e6e733          	or	a4,a3,a4
ffffffe00020451c:	01c7c683          	lbu	a3,28(a5)
ffffffe000204520:	01069693          	slli	a3,a3,0x10
ffffffe000204524:	00e6e733          	or	a4,a3,a4
ffffffe000204528:	01d7c783          	lbu	a5,29(a5)
ffffffe00020452c:	01879793          	slli	a5,a5,0x18
ffffffe000204530:	00e7e7b3          	or	a5,a5,a4
ffffffe000204534:	0007879b          	sext.w	a5,a5
ffffffe000204538:	02079793          	slli	a5,a5,0x20
ffffffe00020453c:	0207d793          	srli	a5,a5,0x20
ffffffe000204540:	00078613          	mv	a2,a5
ffffffe000204544:	038000ef          	jal	ffffffe00020457c <partition_init>
    for (int i = 0; i < 4; i++) {
ffffffe000204548:	fec42783          	lw	a5,-20(s0)
ffffffe00020454c:	0017879b          	addiw	a5,a5,1
ffffffe000204550:	fef42623          	sw	a5,-20(s0)
ffffffe000204554:	fec42783          	lw	a5,-20(s0)
ffffffe000204558:	0007871b          	sext.w	a4,a5
ffffffe00020455c:	00300793          	li	a5,3
ffffffe000204560:	f2e7d2e3          	bge	a5,a4,ffffffe000204484 <mbr_init+0x34>
        }
    }
}
ffffffe000204564:	00000013          	nop
ffffffe000204568:	00000013          	nop
ffffffe00020456c:	02813083          	ld	ra,40(sp)
ffffffe000204570:	02013403          	ld	s0,32(sp)
ffffffe000204574:	03010113          	addi	sp,sp,48
ffffffe000204578:	00008067          	ret

ffffffe00020457c <partition_init>:

void partition_init(int partion_number, uint64_t start_lba, uint64_t sector_count) {
ffffffe00020457c:	fd010113          	addi	sp,sp,-48
ffffffe000204580:	02113423          	sd	ra,40(sp)
ffffffe000204584:	02813023          	sd	s0,32(sp)
ffffffe000204588:	03010413          	addi	s0,sp,48
ffffffe00020458c:	00050793          	mv	a5,a0
ffffffe000204590:	feb43023          	sd	a1,-32(s0)
ffffffe000204594:	fcc43c23          	sd	a2,-40(s0)
ffffffe000204598:	fef42623          	sw	a5,-20(s0)
    if (is_fat32(start_lba)) {
ffffffe00020459c:	fe043503          	ld	a0,-32(s0)
ffffffe0002045a0:	861ff0ef          	jal	ffffffe000203e00 <is_fat32>
ffffffe0002045a4:	00050793          	mv	a5,a0
ffffffe0002045a8:	02078263          	beqz	a5,ffffffe0002045cc <partition_init+0x50>
        fat32_init(start_lba, sector_count);
ffffffe0002045ac:	fd843583          	ld	a1,-40(s0)
ffffffe0002045b0:	fe043503          	ld	a0,-32(s0)
ffffffe0002045b4:	fe0ff0ef          	jal	ffffffe000203d94 <fat32_init>
        printk("...fat32 partition #%d init done!\n", partion_number);
ffffffe0002045b8:	fec42783          	lw	a5,-20(s0)
ffffffe0002045bc:	00078593          	mv	a1,a5
ffffffe0002045c0:	00002517          	auipc	a0,0x2
ffffffe0002045c4:	f9850513          	addi	a0,a0,-104 # ffffffe000206558 <lowerxdigits.0+0x80>
ffffffe0002045c8:	bf0ff0ef          	jal	ffffffe0002039b8 <printk>
    }
}
ffffffe0002045cc:	00000013          	nop
ffffffe0002045d0:	02813083          	ld	ra,40(sp)
ffffffe0002045d4:	02013403          	ld	s0,32(sp)
ffffffe0002045d8:	03010113          	addi	sp,sp,48
ffffffe0002045dc:	00008067          	ret

ffffffe0002045e0 <uart_getchar>:
#include "vfs.h"
#include "sbi.h"
#include "defs.h"
#include "printk.h"

char uart_getchar() {
ffffffe0002045e0:	fd010113          	addi	sp,sp,-48
ffffffe0002045e4:	02113423          	sd	ra,40(sp)
ffffffe0002045e8:	02813023          	sd	s0,32(sp)
ffffffe0002045ec:	03010413          	addi	s0,sp,48
    char ret;
    while (1) {
        struct sbiret sbi_result = sbi_debug_console_read(1, ((uint64_t)&ret - PA2VA_OFFSET), 0);
ffffffe0002045f0:	fef40713          	addi	a4,s0,-17
ffffffe0002045f4:	04100793          	li	a5,65
ffffffe0002045f8:	01f79793          	slli	a5,a5,0x1f
ffffffe0002045fc:	00f707b3          	add	a5,a4,a5
ffffffe000204600:	00000613          	li	a2,0
ffffffe000204604:	00078593          	mv	a1,a5
ffffffe000204608:	00100513          	li	a0,1
ffffffe00020460c:	839fd0ef          	jal	ffffffe000201e44 <sbi_debug_console_read>
ffffffe000204610:	00050713          	mv	a4,a0
ffffffe000204614:	00058793          	mv	a5,a1
ffffffe000204618:	fce43c23          	sd	a4,-40(s0)
ffffffe00020461c:	fef43023          	sd	a5,-32(s0)
        if (sbi_result.error == 0 && sbi_result.value == 1) {
ffffffe000204620:	fd843783          	ld	a5,-40(s0)
ffffffe000204624:	fc0796e3          	bnez	a5,ffffffe0002045f0 <uart_getchar+0x10>
ffffffe000204628:	fe043703          	ld	a4,-32(s0)
ffffffe00020462c:	00100793          	li	a5,1
ffffffe000204630:	fcf710e3          	bne	a4,a5,ffffffe0002045f0 <uart_getchar+0x10>
            break;
        }
    }
    return ret;
ffffffe000204634:	fef44783          	lbu	a5,-17(s0)
}
ffffffe000204638:	00078513          	mv	a0,a5
ffffffe00020463c:	02813083          	ld	ra,40(sp)
ffffffe000204640:	02013403          	ld	s0,32(sp)
ffffffe000204644:	03010113          	addi	sp,sp,48
ffffffe000204648:	00008067          	ret

ffffffe00020464c <stdin_read>:

int64_t stdin_read(struct file *file, void *buf, uint64_t len) {
ffffffe00020464c:	fb010113          	addi	sp,sp,-80
ffffffe000204650:	04113423          	sd	ra,72(sp)
ffffffe000204654:	04813023          	sd	s0,64(sp)
ffffffe000204658:	02913c23          	sd	s1,56(sp)
ffffffe00020465c:	05010413          	addi	s0,sp,80
ffffffe000204660:	fca43423          	sd	a0,-56(s0)
ffffffe000204664:	fcb43023          	sd	a1,-64(s0)
ffffffe000204668:	fac43c23          	sd	a2,-72(s0)
    // todo: use uart_getchar() to get `len` chars
    char *out = buf;
ffffffe00020466c:	fc043783          	ld	a5,-64(s0)
ffffffe000204670:	fcf43823          	sd	a5,-48(s0)
    for (uint64_t i = 0; i < len; i++) {
ffffffe000204674:	fc043c23          	sd	zero,-40(s0)
ffffffe000204678:	0280006f          	j	ffffffe0002046a0 <stdin_read+0x54>
	out[i] = uart_getchar();
ffffffe00020467c:	fd043703          	ld	a4,-48(s0)
ffffffe000204680:	fd843783          	ld	a5,-40(s0)
ffffffe000204684:	00f704b3          	add	s1,a4,a5
ffffffe000204688:	f59ff0ef          	jal	ffffffe0002045e0 <uart_getchar>
ffffffe00020468c:	00050793          	mv	a5,a0
ffffffe000204690:	00f48023          	sb	a5,0(s1)
    for (uint64_t i = 0; i < len; i++) {
ffffffe000204694:	fd843783          	ld	a5,-40(s0)
ffffffe000204698:	00178793          	addi	a5,a5,1
ffffffe00020469c:	fcf43c23          	sd	a5,-40(s0)
ffffffe0002046a0:	fd843703          	ld	a4,-40(s0)
ffffffe0002046a4:	fb843783          	ld	a5,-72(s0)
ffffffe0002046a8:	fcf76ae3          	bltu	a4,a5,ffffffe00020467c <stdin_read+0x30>
    }
    return len;
ffffffe0002046ac:	fb843783          	ld	a5,-72(s0)
}
ffffffe0002046b0:	00078513          	mv	a0,a5
ffffffe0002046b4:	04813083          	ld	ra,72(sp)
ffffffe0002046b8:	04013403          	ld	s0,64(sp)
ffffffe0002046bc:	03813483          	ld	s1,56(sp)
ffffffe0002046c0:	05010113          	addi	sp,sp,80
ffffffe0002046c4:	00008067          	ret

ffffffe0002046c8 <stdout_write>:

int64_t stdout_write(struct file *file, const void *buf, uint64_t len) {
ffffffe0002046c8:	fa010113          	addi	sp,sp,-96
ffffffe0002046cc:	04113c23          	sd	ra,88(sp)
ffffffe0002046d0:	04813823          	sd	s0,80(sp)
ffffffe0002046d4:	04913423          	sd	s1,72(sp)
ffffffe0002046d8:	06010413          	addi	s0,sp,96
ffffffe0002046dc:	faa43c23          	sd	a0,-72(s0)
ffffffe0002046e0:	fab43823          	sd	a1,-80(s0)
ffffffe0002046e4:	fac43423          	sd	a2,-88(s0)
ffffffe0002046e8:	00010693          	mv	a3,sp
ffffffe0002046ec:	00068493          	mv	s1,a3
    char to_print[len + 1];
ffffffe0002046f0:	fa843683          	ld	a3,-88(s0)
ffffffe0002046f4:	00168693          	addi	a3,a3,1 # 1001 <PGSIZE+0x1>
ffffffe0002046f8:	00068613          	mv	a2,a3
ffffffe0002046fc:	fff60613          	addi	a2,a2,-1 # fff <PGSIZE-0x1>
ffffffe000204700:	fcc43823          	sd	a2,-48(s0)
ffffffe000204704:	00068e13          	mv	t3,a3
ffffffe000204708:	00000e93          	li	t4,0
ffffffe00020470c:	03de5613          	srli	a2,t3,0x3d
ffffffe000204710:	003e9893          	slli	a7,t4,0x3
ffffffe000204714:	011668b3          	or	a7,a2,a7
ffffffe000204718:	003e1813          	slli	a6,t3,0x3
ffffffe00020471c:	00068313          	mv	t1,a3
ffffffe000204720:	00000393          	li	t2,0
ffffffe000204724:	03d35613          	srli	a2,t1,0x3d
ffffffe000204728:	00339793          	slli	a5,t2,0x3
ffffffe00020472c:	00f667b3          	or	a5,a2,a5
ffffffe000204730:	00331713          	slli	a4,t1,0x3
ffffffe000204734:	00f68793          	addi	a5,a3,15
ffffffe000204738:	0047d793          	srli	a5,a5,0x4
ffffffe00020473c:	00479793          	slli	a5,a5,0x4
ffffffe000204740:	40f10133          	sub	sp,sp,a5
ffffffe000204744:	00010793          	mv	a5,sp
ffffffe000204748:	00078793          	mv	a5,a5
ffffffe00020474c:	fcf43423          	sd	a5,-56(s0)
    for (int i = 0; i < len; i++) {
ffffffe000204750:	fc042e23          	sw	zero,-36(s0)
ffffffe000204754:	0300006f          	j	ffffffe000204784 <stdout_write+0xbc>
        to_print[i] = ((const char *)buf)[i];
ffffffe000204758:	fdc42783          	lw	a5,-36(s0)
ffffffe00020475c:	fb043703          	ld	a4,-80(s0)
ffffffe000204760:	00f707b3          	add	a5,a4,a5
ffffffe000204764:	0007c703          	lbu	a4,0(a5)
ffffffe000204768:	fc843683          	ld	a3,-56(s0)
ffffffe00020476c:	fdc42783          	lw	a5,-36(s0)
ffffffe000204770:	00f687b3          	add	a5,a3,a5
ffffffe000204774:	00e78023          	sb	a4,0(a5)
    for (int i = 0; i < len; i++) {
ffffffe000204778:	fdc42783          	lw	a5,-36(s0)
ffffffe00020477c:	0017879b          	addiw	a5,a5,1
ffffffe000204780:	fcf42e23          	sw	a5,-36(s0)
ffffffe000204784:	fdc42783          	lw	a5,-36(s0)
ffffffe000204788:	fa843703          	ld	a4,-88(s0)
ffffffe00020478c:	fce7e6e3          	bltu	a5,a4,ffffffe000204758 <stdout_write+0x90>
    }
    to_print[len] = 0;
ffffffe000204790:	fc843703          	ld	a4,-56(s0)
ffffffe000204794:	fa843783          	ld	a5,-88(s0)
ffffffe000204798:	00f707b3          	add	a5,a4,a5
ffffffe00020479c:	00078023          	sb	zero,0(a5)
    return printk(to_print);
ffffffe0002047a0:	fc843503          	ld	a0,-56(s0)
ffffffe0002047a4:	a14ff0ef          	jal	ffffffe0002039b8 <printk>
ffffffe0002047a8:	00050793          	mv	a5,a0
ffffffe0002047ac:	00048113          	mv	sp,s1
}
ffffffe0002047b0:	00078513          	mv	a0,a5
ffffffe0002047b4:	fa040113          	addi	sp,s0,-96
ffffffe0002047b8:	05813083          	ld	ra,88(sp)
ffffffe0002047bc:	05013403          	ld	s0,80(sp)
ffffffe0002047c0:	04813483          	ld	s1,72(sp)
ffffffe0002047c4:	06010113          	addi	sp,sp,96
ffffffe0002047c8:	00008067          	ret

ffffffe0002047cc <stderr_write>:

int64_t stderr_write(struct file *file, const void *buf, uint64_t len) {
ffffffe0002047cc:	fa010113          	addi	sp,sp,-96
ffffffe0002047d0:	04113c23          	sd	ra,88(sp)
ffffffe0002047d4:	04813823          	sd	s0,80(sp)
ffffffe0002047d8:	04913423          	sd	s1,72(sp)
ffffffe0002047dc:	06010413          	addi	s0,sp,96
ffffffe0002047e0:	faa43c23          	sd	a0,-72(s0)
ffffffe0002047e4:	fab43823          	sd	a1,-80(s0)
ffffffe0002047e8:	fac43423          	sd	a2,-88(s0)
ffffffe0002047ec:	00010693          	mv	a3,sp
ffffffe0002047f0:	00068493          	mv	s1,a3
    char to_print[len + 1];
ffffffe0002047f4:	fa843683          	ld	a3,-88(s0)
ffffffe0002047f8:	00168693          	addi	a3,a3,1
ffffffe0002047fc:	00068613          	mv	a2,a3
ffffffe000204800:	fff60613          	addi	a2,a2,-1
ffffffe000204804:	fcc43823          	sd	a2,-48(s0)
ffffffe000204808:	00068e13          	mv	t3,a3
ffffffe00020480c:	00000e93          	li	t4,0
ffffffe000204810:	03de5613          	srli	a2,t3,0x3d
ffffffe000204814:	003e9893          	slli	a7,t4,0x3
ffffffe000204818:	011668b3          	or	a7,a2,a7
ffffffe00020481c:	003e1813          	slli	a6,t3,0x3
ffffffe000204820:	00068313          	mv	t1,a3
ffffffe000204824:	00000393          	li	t2,0
ffffffe000204828:	03d35613          	srli	a2,t1,0x3d
ffffffe00020482c:	00339793          	slli	a5,t2,0x3
ffffffe000204830:	00f667b3          	or	a5,a2,a5
ffffffe000204834:	00331713          	slli	a4,t1,0x3
ffffffe000204838:	00f68793          	addi	a5,a3,15
ffffffe00020483c:	0047d793          	srli	a5,a5,0x4
ffffffe000204840:	00479793          	slli	a5,a5,0x4
ffffffe000204844:	40f10133          	sub	sp,sp,a5
ffffffe000204848:	00010793          	mv	a5,sp
ffffffe00020484c:	00078793          	mv	a5,a5
ffffffe000204850:	fcf43423          	sd	a5,-56(s0)
    for (int i = 0; i < len; i++) {
ffffffe000204854:	fc042e23          	sw	zero,-36(s0)
ffffffe000204858:	0300006f          	j	ffffffe000204888 <stderr_write+0xbc>
	to_print[i] = ((const char *)buf)[i];
ffffffe00020485c:	fdc42783          	lw	a5,-36(s0)
ffffffe000204860:	fb043703          	ld	a4,-80(s0)
ffffffe000204864:	00f707b3          	add	a5,a4,a5
ffffffe000204868:	0007c703          	lbu	a4,0(a5)
ffffffe00020486c:	fc843683          	ld	a3,-56(s0)
ffffffe000204870:	fdc42783          	lw	a5,-36(s0)
ffffffe000204874:	00f687b3          	add	a5,a3,a5
ffffffe000204878:	00e78023          	sb	a4,0(a5)
    for (int i = 0; i < len; i++) {
ffffffe00020487c:	fdc42783          	lw	a5,-36(s0)
ffffffe000204880:	0017879b          	addiw	a5,a5,1
ffffffe000204884:	fcf42e23          	sw	a5,-36(s0)
ffffffe000204888:	fdc42783          	lw	a5,-36(s0)
ffffffe00020488c:	fa843703          	ld	a4,-88(s0)
ffffffe000204890:	fce7e6e3          	bltu	a5,a4,ffffffe00020485c <stderr_write+0x90>
    }
    to_print[len] = 0;
ffffffe000204894:	fc843703          	ld	a4,-56(s0)
ffffffe000204898:	fa843783          	ld	a5,-88(s0)
ffffffe00020489c:	00f707b3          	add	a5,a4,a5
ffffffe0002048a0:	00078023          	sb	zero,0(a5)
    return printk(to_print);
ffffffe0002048a4:	fc843503          	ld	a0,-56(s0)
ffffffe0002048a8:	910ff0ef          	jal	ffffffe0002039b8 <printk>
ffffffe0002048ac:	00050793          	mv	a5,a0
ffffffe0002048b0:	00048113          	mv	sp,s1

}
ffffffe0002048b4:	00078513          	mv	a0,a5
ffffffe0002048b8:	fa040113          	addi	sp,s0,-96
ffffffe0002048bc:	05813083          	ld	ra,88(sp)
ffffffe0002048c0:	05013403          	ld	s0,80(sp)
ffffffe0002048c4:	04813483          	ld	s1,72(sp)
ffffffe0002048c8:	06010113          	addi	sp,sp,96
ffffffe0002048cc:	00008067          	ret

ffffffe0002048d0 <in32>:
    return 0;
}

void virtio_dev_init() {
    for (int i = 0; i < VIRTIO_COUNT; i++) {
        uint64_t addr = VIRTIO_START + i * VIRTIO_SIZE;
ffffffe0002048d0:	fd010113          	addi	sp,sp,-48
ffffffe0002048d4:	02813423          	sd	s0,40(sp)
ffffffe0002048d8:	03010413          	addi	s0,sp,48
ffffffe0002048dc:	fca43c23          	sd	a0,-40(s0)
        virtio_dev_test(io_to_virt(addr));
    }
ffffffe0002048e0:	fd843783          	ld	a5,-40(s0)
ffffffe0002048e4:	0007a783          	lw	a5,0(a5)
ffffffe0002048e8:	fef42623          	sw	a5,-20(s0)

    if (virtio_blk_regs) {
        virtio_blk_init();
    }
}
ffffffe0002048ec:	fec42783          	lw	a5,-20(s0)
ffffffe0002048f0:	00078513          	mv	a0,a5
ffffffe0002048f4:	02813403          	ld	s0,40(sp)
ffffffe0002048f8:	03010113          	addi	sp,sp,48
ffffffe0002048fc:	00008067          	ret

ffffffe000204900 <memory_barrier>:
ffffffe000204900:	ff010113          	addi	sp,sp,-16
ffffffe000204904:	00813423          	sd	s0,8(sp)
ffffffe000204908:	01010413          	addi	s0,sp,16
ffffffe00020490c:	0330000f          	fence	rw,rw
ffffffe000204910:	00000013          	nop
ffffffe000204914:	00813403          	ld	s0,8(sp)
ffffffe000204918:	01010113          	addi	sp,sp,16
ffffffe00020491c:	00008067          	ret

ffffffe000204920 <io_to_virt>:
ffffffe000204920:	fe010113          	addi	sp,sp,-32
ffffffe000204924:	00813c23          	sd	s0,24(sp)
ffffffe000204928:	02010413          	addi	s0,sp,32
ffffffe00020492c:	fea43423          	sd	a0,-24(s0)
ffffffe000204930:	fe843703          	ld	a4,-24(s0)
ffffffe000204934:	ff900793          	li	a5,-7
ffffffe000204938:	02379793          	slli	a5,a5,0x23
ffffffe00020493c:	00f707b3          	add	a5,a4,a5
ffffffe000204940:	00078513          	mv	a0,a5
ffffffe000204944:	01813403          	ld	s0,24(sp)
ffffffe000204948:	02010113          	addi	sp,sp,32
ffffffe00020494c:	00008067          	ret

ffffffe000204950 <virtio_blk_driver_init>:
void virtio_blk_driver_init() {
ffffffe000204950:	ff010113          	addi	sp,sp,-16
ffffffe000204954:	00113423          	sd	ra,8(sp)
ffffffe000204958:	00813023          	sd	s0,0(sp)
ffffffe00020495c:	01010413          	addi	s0,sp,16
    virtio_blk_regs->Status = 0;
ffffffe000204960:	00008797          	auipc	a5,0x8
ffffffe000204964:	6c878793          	addi	a5,a5,1736 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204968:	0007b783          	ld	a5,0(a5)
ffffffe00020496c:	0607a823          	sw	zero,112(a5)
    virtio_blk_regs->Status |= DEVICE_ACKNOWLEDGE;
ffffffe000204970:	00008797          	auipc	a5,0x8
ffffffe000204974:	6b878793          	addi	a5,a5,1720 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204978:	0007b783          	ld	a5,0(a5)
ffffffe00020497c:	0707a783          	lw	a5,112(a5)
ffffffe000204980:	0007871b          	sext.w	a4,a5
ffffffe000204984:	00008797          	auipc	a5,0x8
ffffffe000204988:	6a478793          	addi	a5,a5,1700 # ffffffe00020d028 <virtio_blk_regs>
ffffffe00020498c:	0007b783          	ld	a5,0(a5)
ffffffe000204990:	00176713          	ori	a4,a4,1
ffffffe000204994:	0007071b          	sext.w	a4,a4
ffffffe000204998:	06e7a823          	sw	a4,112(a5)
    virtio_blk_regs->Status |= DEVICE_DRIVER;
ffffffe00020499c:	00008797          	auipc	a5,0x8
ffffffe0002049a0:	68c78793          	addi	a5,a5,1676 # ffffffe00020d028 <virtio_blk_regs>
ffffffe0002049a4:	0007b783          	ld	a5,0(a5)
ffffffe0002049a8:	0707a783          	lw	a5,112(a5)
ffffffe0002049ac:	0007871b          	sext.w	a4,a5
ffffffe0002049b0:	00008797          	auipc	a5,0x8
ffffffe0002049b4:	67878793          	addi	a5,a5,1656 # ffffffe00020d028 <virtio_blk_regs>
ffffffe0002049b8:	0007b783          	ld	a5,0(a5)
ffffffe0002049bc:	00276713          	ori	a4,a4,2
ffffffe0002049c0:	0007071b          	sext.w	a4,a4
ffffffe0002049c4:	06e7a823          	sw	a4,112(a5)
    memory_barrier();
ffffffe0002049c8:	f39ff0ef          	jal	ffffffe000204900 <memory_barrier>
}
ffffffe0002049cc:	00000013          	nop
ffffffe0002049d0:	00813083          	ld	ra,8(sp)
ffffffe0002049d4:	00013403          	ld	s0,0(sp)
ffffffe0002049d8:	01010113          	addi	sp,sp,16
ffffffe0002049dc:	00008067          	ret

ffffffe0002049e0 <virtio_blk_feature_init>:
void virtio_blk_feature_init() {
ffffffe0002049e0:	ff010113          	addi	sp,sp,-16
ffffffe0002049e4:	00113423          	sd	ra,8(sp)
ffffffe0002049e8:	00813023          	sd	s0,0(sp)
ffffffe0002049ec:	01010413          	addi	s0,sp,16
    virtio_blk_regs->DeviceFeaturesSel = 0;
ffffffe0002049f0:	00008797          	auipc	a5,0x8
ffffffe0002049f4:	63878793          	addi	a5,a5,1592 # ffffffe00020d028 <virtio_blk_regs>
ffffffe0002049f8:	0007b783          	ld	a5,0(a5)
ffffffe0002049fc:	0007aa23          	sw	zero,20(a5)
    virtio_blk_regs->DeviceFeaturesSel = 1;
ffffffe000204a00:	00008797          	auipc	a5,0x8
ffffffe000204a04:	62878793          	addi	a5,a5,1576 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204a08:	0007b783          	ld	a5,0(a5)
ffffffe000204a0c:	00100713          	li	a4,1
ffffffe000204a10:	00e7aa23          	sw	a4,20(a5)
    virtio_blk_regs->DriverFeaturesSel = 0;
ffffffe000204a14:	00008797          	auipc	a5,0x8
ffffffe000204a18:	61478793          	addi	a5,a5,1556 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204a1c:	0007b783          	ld	a5,0(a5)
ffffffe000204a20:	0207a223          	sw	zero,36(a5)
    virtio_blk_regs->DriverFeatures = 0x30000200;
ffffffe000204a24:	00008797          	auipc	a5,0x8
ffffffe000204a28:	60478793          	addi	a5,a5,1540 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204a2c:	0007b783          	ld	a5,0(a5)
ffffffe000204a30:	30000737          	lui	a4,0x30000
ffffffe000204a34:	20070713          	addi	a4,a4,512 # 30000200 <PHY_SIZE+0x28000200>
ffffffe000204a38:	02e7a023          	sw	a4,32(a5)
    virtio_blk_regs->DriverFeaturesSel = 1;
ffffffe000204a3c:	00008797          	auipc	a5,0x8
ffffffe000204a40:	5ec78793          	addi	a5,a5,1516 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204a44:	0007b783          	ld	a5,0(a5)
ffffffe000204a48:	00100713          	li	a4,1
ffffffe000204a4c:	02e7a223          	sw	a4,36(a5)
    virtio_blk_regs->DriverFeatures = 0x0;
ffffffe000204a50:	00008797          	auipc	a5,0x8
ffffffe000204a54:	5d878793          	addi	a5,a5,1496 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204a58:	0007b783          	ld	a5,0(a5)
ffffffe000204a5c:	0207a023          	sw	zero,32(a5)
    virtio_blk_regs->Status |= DEVICE_FEATURES_OK;
ffffffe000204a60:	00008797          	auipc	a5,0x8
ffffffe000204a64:	5c878793          	addi	a5,a5,1480 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204a68:	0007b783          	ld	a5,0(a5)
ffffffe000204a6c:	0707a783          	lw	a5,112(a5)
ffffffe000204a70:	0007871b          	sext.w	a4,a5
ffffffe000204a74:	00008797          	auipc	a5,0x8
ffffffe000204a78:	5b478793          	addi	a5,a5,1460 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204a7c:	0007b783          	ld	a5,0(a5)
ffffffe000204a80:	00876713          	ori	a4,a4,8
ffffffe000204a84:	0007071b          	sext.w	a4,a4
ffffffe000204a88:	06e7a823          	sw	a4,112(a5)
    memory_barrier();
ffffffe000204a8c:	e75ff0ef          	jal	ffffffe000204900 <memory_barrier>
}
ffffffe000204a90:	00000013          	nop
ffffffe000204a94:	00813083          	ld	ra,8(sp)
ffffffe000204a98:	00013403          	ld	s0,0(sp)
ffffffe000204a9c:	01010113          	addi	sp,sp,16
ffffffe000204aa0:	00008067          	ret

ffffffe000204aa4 <virtio_blk_queue_init>:
void virtio_blk_queue_init() {
ffffffe000204aa4:	fc010113          	addi	sp,sp,-64
ffffffe000204aa8:	02113c23          	sd	ra,56(sp)
ffffffe000204aac:	02813823          	sd	s0,48(sp)
ffffffe000204ab0:	04010413          	addi	s0,sp,64
    virtio_blk_ring.num = VIRTIO_QUEUE_SIZE;
ffffffe000204ab4:	0000c797          	auipc	a5,0xc
ffffffe000204ab8:	d9c78793          	addi	a5,a5,-612 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204abc:	01000713          	li	a4,16
ffffffe000204ac0:	00e79023          	sh	a4,0(a5)
    uint64_t size_of_descs = VIRTIO_QUEUE_SIZE * sizeof(struct virtio_desc);
ffffffe000204ac4:	10000793          	li	a5,256
ffffffe000204ac8:	fef43023          	sd	a5,-32(s0)
    uint64_t size_of_avail = sizeof(struct virtio_avail);
ffffffe000204acc:	02600793          	li	a5,38
ffffffe000204ad0:	fcf43c23          	sd	a5,-40(s0)
    uint64_t size_of_used = sizeof(struct virtio_used);
ffffffe000204ad4:	08800793          	li	a5,136
ffffffe000204ad8:	fcf43823          	sd	a5,-48(s0)
    uint64_t pages = alloc_pages(3);
ffffffe000204adc:	00300513          	li	a0,3
ffffffe000204ae0:	e59fb0ef          	jal	ffffffe000200938 <alloc_pages>
ffffffe000204ae4:	00050793          	mv	a5,a0
ffffffe000204ae8:	fcf43423          	sd	a5,-56(s0)
    virtio_blk_ring.desc = (struct virtio_desc*)(pages);
ffffffe000204aec:	fc843703          	ld	a4,-56(s0)
ffffffe000204af0:	0000c797          	auipc	a5,0xc
ffffffe000204af4:	d6078793          	addi	a5,a5,-672 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204af8:	00e7b423          	sd	a4,8(a5)
    virtio_blk_ring.avail = (struct virtio_avail*)(pages + PGSIZE);
ffffffe000204afc:	fc843703          	ld	a4,-56(s0)
ffffffe000204b00:	000017b7          	lui	a5,0x1
ffffffe000204b04:	00f707b3          	add	a5,a4,a5
ffffffe000204b08:	00078713          	mv	a4,a5
ffffffe000204b0c:	0000c797          	auipc	a5,0xc
ffffffe000204b10:	d4478793          	addi	a5,a5,-700 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204b14:	00e7b823          	sd	a4,16(a5)
    virtio_blk_ring.used = (struct virtio_used*)(pages + 2*PGSIZE);
ffffffe000204b18:	fc843703          	ld	a4,-56(s0)
ffffffe000204b1c:	000027b7          	lui	a5,0x2
ffffffe000204b20:	00f707b3          	add	a5,a4,a5
ffffffe000204b24:	00078713          	mv	a4,a5
ffffffe000204b28:	0000c797          	auipc	a5,0xc
ffffffe000204b2c:	d2878793          	addi	a5,a5,-728 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204b30:	00e7bc23          	sd	a4,24(a5)
    virtio_blk_ring.avail->flags = VIRTQ_AVAIL_F_NO_INTERRUPT;
ffffffe000204b34:	0000c797          	auipc	a5,0xc
ffffffe000204b38:	d1c78793          	addi	a5,a5,-740 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204b3c:	0107b783          	ld	a5,16(a5)
ffffffe000204b40:	00100713          	li	a4,1
ffffffe000204b44:	00e79023          	sh	a4,0(a5)
    for (int i = 1; i < VIRTIO_QUEUE_SIZE; i++) {
ffffffe000204b48:	00100793          	li	a5,1
ffffffe000204b4c:	fef42623          	sw	a5,-20(s0)
ffffffe000204b50:	03c0006f          	j	ffffffe000204b8c <virtio_blk_queue_init+0xe8>
        virtio_blk_ring.desc[i - 1].next = i;
ffffffe000204b54:	0000c797          	auipc	a5,0xc
ffffffe000204b58:	cfc78793          	addi	a5,a5,-772 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204b5c:	0087b703          	ld	a4,8(a5)
ffffffe000204b60:	fec42783          	lw	a5,-20(s0)
ffffffe000204b64:	00479793          	slli	a5,a5,0x4
ffffffe000204b68:	ff078793          	addi	a5,a5,-16
ffffffe000204b6c:	00f707b3          	add	a5,a4,a5
ffffffe000204b70:	fec42703          	lw	a4,-20(s0)
ffffffe000204b74:	03071713          	slli	a4,a4,0x30
ffffffe000204b78:	03075713          	srli	a4,a4,0x30
ffffffe000204b7c:	00e79723          	sh	a4,14(a5)
    for (int i = 1; i < VIRTIO_QUEUE_SIZE; i++) {
ffffffe000204b80:	fec42783          	lw	a5,-20(s0)
ffffffe000204b84:	0017879b          	addiw	a5,a5,1
ffffffe000204b88:	fef42623          	sw	a5,-20(s0)
ffffffe000204b8c:	fec42783          	lw	a5,-20(s0)
ffffffe000204b90:	0007871b          	sext.w	a4,a5
ffffffe000204b94:	00f00793          	li	a5,15
ffffffe000204b98:	fae7dee3          	bge	a5,a4,ffffffe000204b54 <virtio_blk_queue_init+0xb0>
    virtio_blk_regs->QueueSel = 0;
ffffffe000204b9c:	00008797          	auipc	a5,0x8
ffffffe000204ba0:	48c78793          	addi	a5,a5,1164 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204ba4:	0007b783          	ld	a5,0(a5)
ffffffe000204ba8:	0207a823          	sw	zero,48(a5)
    virtio_blk_regs->QueueNum = VIRTIO_QUEUE_SIZE;
ffffffe000204bac:	00008797          	auipc	a5,0x8
ffffffe000204bb0:	47c78793          	addi	a5,a5,1148 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204bb4:	0007b783          	ld	a5,0(a5)
ffffffe000204bb8:	01000713          	li	a4,16
ffffffe000204bbc:	02e7ac23          	sw	a4,56(a5)
    virtio_blk_regs->QueueAvailLow = 0xffffffff & virt_to_phys((uint64_t)virtio_blk_ring.avail);
ffffffe000204bc0:	0000c797          	auipc	a5,0xc
ffffffe000204bc4:	c9078793          	addi	a5,a5,-880 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204bc8:	0107b783          	ld	a5,16(a5)
ffffffe000204bcc:	0007869b          	sext.w	a3,a5
ffffffe000204bd0:	00008797          	auipc	a5,0x8
ffffffe000204bd4:	45878793          	addi	a5,a5,1112 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204bd8:	0007b783          	ld	a5,0(a5)
ffffffe000204bdc:	80000737          	lui	a4,0x80000
ffffffe000204be0:	00e6873b          	addw	a4,a3,a4
ffffffe000204be4:	0007071b          	sext.w	a4,a4
ffffffe000204be8:	08e7a823          	sw	a4,144(a5)
    virtio_blk_regs->QueueAvailHigh = virt_to_phys((uint64_t)virtio_blk_ring.avail) >> 32;
ffffffe000204bec:	0000c797          	auipc	a5,0xc
ffffffe000204bf0:	c6478793          	addi	a5,a5,-924 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204bf4:	0107b783          	ld	a5,16(a5)
ffffffe000204bf8:	00078713          	mv	a4,a5
ffffffe000204bfc:	04100793          	li	a5,65
ffffffe000204c00:	01f79793          	slli	a5,a5,0x1f
ffffffe000204c04:	00f707b3          	add	a5,a4,a5
ffffffe000204c08:	0207d713          	srli	a4,a5,0x20
ffffffe000204c0c:	00008797          	auipc	a5,0x8
ffffffe000204c10:	41c78793          	addi	a5,a5,1052 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204c14:	0007b783          	ld	a5,0(a5)
ffffffe000204c18:	0007071b          	sext.w	a4,a4
ffffffe000204c1c:	08e7aa23          	sw	a4,148(a5)
    virtio_blk_regs->QueueDescLow = 0xffffffff & virt_to_phys((uint64_t)virtio_blk_ring.desc);
ffffffe000204c20:	0000c797          	auipc	a5,0xc
ffffffe000204c24:	c3078793          	addi	a5,a5,-976 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204c28:	0087b783          	ld	a5,8(a5)
ffffffe000204c2c:	0007869b          	sext.w	a3,a5
ffffffe000204c30:	00008797          	auipc	a5,0x8
ffffffe000204c34:	3f878793          	addi	a5,a5,1016 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204c38:	0007b783          	ld	a5,0(a5)
ffffffe000204c3c:	80000737          	lui	a4,0x80000
ffffffe000204c40:	00e6873b          	addw	a4,a3,a4
ffffffe000204c44:	0007071b          	sext.w	a4,a4
ffffffe000204c48:	08e7a023          	sw	a4,128(a5)
    virtio_blk_regs->QueueDescHigh = virt_to_phys((uint64_t)virtio_blk_ring.desc) >> 32;
ffffffe000204c4c:	0000c797          	auipc	a5,0xc
ffffffe000204c50:	c0478793          	addi	a5,a5,-1020 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204c54:	0087b783          	ld	a5,8(a5)
ffffffe000204c58:	00078713          	mv	a4,a5
ffffffe000204c5c:	04100793          	li	a5,65
ffffffe000204c60:	01f79793          	slli	a5,a5,0x1f
ffffffe000204c64:	00f707b3          	add	a5,a4,a5
ffffffe000204c68:	0207d713          	srli	a4,a5,0x20
ffffffe000204c6c:	00008797          	auipc	a5,0x8
ffffffe000204c70:	3bc78793          	addi	a5,a5,956 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204c74:	0007b783          	ld	a5,0(a5)
ffffffe000204c78:	0007071b          	sext.w	a4,a4
ffffffe000204c7c:	08e7a223          	sw	a4,132(a5)
    virtio_blk_regs->QueueUsedLow = 0xffffffff & virt_to_phys((uint64_t)virtio_blk_ring.used);
ffffffe000204c80:	0000c797          	auipc	a5,0xc
ffffffe000204c84:	bd078793          	addi	a5,a5,-1072 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204c88:	0187b783          	ld	a5,24(a5)
ffffffe000204c8c:	0007869b          	sext.w	a3,a5
ffffffe000204c90:	00008797          	auipc	a5,0x8
ffffffe000204c94:	39878793          	addi	a5,a5,920 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204c98:	0007b783          	ld	a5,0(a5)
ffffffe000204c9c:	80000737          	lui	a4,0x80000
ffffffe000204ca0:	00e6873b          	addw	a4,a3,a4
ffffffe000204ca4:	0007071b          	sext.w	a4,a4
ffffffe000204ca8:	0ae7a023          	sw	a4,160(a5)
    virtio_blk_regs->QueueUsedHigh = virt_to_phys((uint64_t)virtio_blk_ring.used) >> 32;
ffffffe000204cac:	0000c797          	auipc	a5,0xc
ffffffe000204cb0:	ba478793          	addi	a5,a5,-1116 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204cb4:	0187b783          	ld	a5,24(a5)
ffffffe000204cb8:	00078713          	mv	a4,a5
ffffffe000204cbc:	04100793          	li	a5,65
ffffffe000204cc0:	01f79793          	slli	a5,a5,0x1f
ffffffe000204cc4:	00f707b3          	add	a5,a4,a5
ffffffe000204cc8:	0207d713          	srli	a4,a5,0x20
ffffffe000204ccc:	00008797          	auipc	a5,0x8
ffffffe000204cd0:	35c78793          	addi	a5,a5,860 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204cd4:	0007b783          	ld	a5,0(a5)
ffffffe000204cd8:	0007071b          	sext.w	a4,a4
ffffffe000204cdc:	0ae7a223          	sw	a4,164(a5)
    memory_barrier();
ffffffe000204ce0:	c21ff0ef          	jal	ffffffe000204900 <memory_barrier>
    virtio_blk_regs->QueueReady = 1;
ffffffe000204ce4:	00008797          	auipc	a5,0x8
ffffffe000204ce8:	34478793          	addi	a5,a5,836 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204cec:	0007b783          	ld	a5,0(a5)
ffffffe000204cf0:	00100713          	li	a4,1
ffffffe000204cf4:	04e7a223          	sw	a4,68(a5)
    memory_barrier();
ffffffe000204cf8:	c09ff0ef          	jal	ffffffe000204900 <memory_barrier>
}
ffffffe000204cfc:	00000013          	nop
ffffffe000204d00:	03813083          	ld	ra,56(sp)
ffffffe000204d04:	03013403          	ld	s0,48(sp)
ffffffe000204d08:	04010113          	addi	sp,sp,64
ffffffe000204d0c:	00008067          	ret

ffffffe000204d10 <virtio_blk_config_init>:
void virtio_blk_config_init() {
ffffffe000204d10:	fe010113          	addi	sp,sp,-32
ffffffe000204d14:	00813c23          	sd	s0,24(sp)
ffffffe000204d18:	02010413          	addi	s0,sp,32
    volatile struct virtio_blk_config *config = (struct virtio_blk_config*)(&virtio_blk_regs->Config);
ffffffe000204d1c:	00008797          	auipc	a5,0x8
ffffffe000204d20:	30c78793          	addi	a5,a5,780 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204d24:	0007b783          	ld	a5,0(a5)
ffffffe000204d28:	10078793          	addi	a5,a5,256
ffffffe000204d2c:	fef43423          	sd	a5,-24(s0)
    uint64_t capacity = ((uint64_t)config->capacity_hi << 32) | config->capacity_lo;
ffffffe000204d30:	fe843783          	ld	a5,-24(s0)
ffffffe000204d34:	0047a783          	lw	a5,4(a5)
ffffffe000204d38:	0007879b          	sext.w	a5,a5
ffffffe000204d3c:	02079793          	slli	a5,a5,0x20
ffffffe000204d40:	0207d793          	srli	a5,a5,0x20
ffffffe000204d44:	02079713          	slli	a4,a5,0x20
ffffffe000204d48:	fe843783          	ld	a5,-24(s0)
ffffffe000204d4c:	0007a783          	lw	a5,0(a5)
ffffffe000204d50:	0007879b          	sext.w	a5,a5
ffffffe000204d54:	02079793          	slli	a5,a5,0x20
ffffffe000204d58:	0207d793          	srli	a5,a5,0x20
ffffffe000204d5c:	00f767b3          	or	a5,a4,a5
ffffffe000204d60:	fef43023          	sd	a5,-32(s0)
}
ffffffe000204d64:	00000013          	nop
ffffffe000204d68:	01813403          	ld	s0,24(sp)
ffffffe000204d6c:	02010113          	addi	sp,sp,32
ffffffe000204d70:	00008067          	ret

ffffffe000204d74 <virtio_blk_cmd>:
void virtio_blk_cmd(uint32_t type, uint32_t sector, void* buf) {
ffffffe000204d74:	fe010113          	addi	sp,sp,-32
ffffffe000204d78:	00113c23          	sd	ra,24(sp)
ffffffe000204d7c:	00813823          	sd	s0,16(sp)
ffffffe000204d80:	02010413          	addi	s0,sp,32
ffffffe000204d84:	00050793          	mv	a5,a0
ffffffe000204d88:	00058713          	mv	a4,a1
ffffffe000204d8c:	fec43023          	sd	a2,-32(s0)
ffffffe000204d90:	fef42623          	sw	a5,-20(s0)
ffffffe000204d94:	00070793          	mv	a5,a4
ffffffe000204d98:	fef42423          	sw	a5,-24(s0)
	virtio_blk_req.type = type;
ffffffe000204d9c:	0000c797          	auipc	a5,0xc
ffffffe000204da0:	ad478793          	addi	a5,a5,-1324 # ffffffe000210870 <virtio_blk_req>
ffffffe000204da4:	fec42703          	lw	a4,-20(s0)
ffffffe000204da8:	00e7a023          	sw	a4,0(a5)
    virtio_blk_req.sector = sector;
ffffffe000204dac:	fe846703          	lwu	a4,-24(s0)
ffffffe000204db0:	0000c797          	auipc	a5,0xc
ffffffe000204db4:	ac078793          	addi	a5,a5,-1344 # ffffffe000210870 <virtio_blk_req>
ffffffe000204db8:	00e7b423          	sd	a4,8(a5)
    virtio_blk_ring.desc[0].addr = virt_to_phys((uint64_t)&virtio_blk_req);
ffffffe000204dbc:	0000c697          	auipc	a3,0xc
ffffffe000204dc0:	ab468693          	addi	a3,a3,-1356 # ffffffe000210870 <virtio_blk_req>
ffffffe000204dc4:	0000c797          	auipc	a5,0xc
ffffffe000204dc8:	a8c78793          	addi	a5,a5,-1396 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204dcc:	0087b783          	ld	a5,8(a5)
ffffffe000204dd0:	04100713          	li	a4,65
ffffffe000204dd4:	01f71713          	slli	a4,a4,0x1f
ffffffe000204dd8:	00e68733          	add	a4,a3,a4
ffffffe000204ddc:	00e7b023          	sd	a4,0(a5)
    virtio_blk_ring.desc[0].len = sizeof(struct virtio_blk_req);
ffffffe000204de0:	0000c797          	auipc	a5,0xc
ffffffe000204de4:	a7078793          	addi	a5,a5,-1424 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204de8:	0087b783          	ld	a5,8(a5)
ffffffe000204dec:	01000713          	li	a4,16
ffffffe000204df0:	00e7a423          	sw	a4,8(a5)
    virtio_blk_ring.desc[0].flags = VIRTQ_DESC_F_NEXT;
ffffffe000204df4:	0000c797          	auipc	a5,0xc
ffffffe000204df8:	a5c78793          	addi	a5,a5,-1444 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204dfc:	0087b783          	ld	a5,8(a5)
ffffffe000204e00:	00100713          	li	a4,1
ffffffe000204e04:	00e79623          	sh	a4,12(a5)
    virtio_blk_ring.desc[0].next = 1;
ffffffe000204e08:	0000c797          	auipc	a5,0xc
ffffffe000204e0c:	a4878793          	addi	a5,a5,-1464 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204e10:	0087b783          	ld	a5,8(a5)
ffffffe000204e14:	00100713          	li	a4,1
ffffffe000204e18:	00e79723          	sh	a4,14(a5)
    virtio_blk_ring.desc[1].addr = virt_to_phys((uint64_t)buf);
ffffffe000204e1c:	fe043683          	ld	a3,-32(s0)
ffffffe000204e20:	0000c797          	auipc	a5,0xc
ffffffe000204e24:	a3078793          	addi	a5,a5,-1488 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204e28:	0087b783          	ld	a5,8(a5)
ffffffe000204e2c:	01078793          	addi	a5,a5,16
ffffffe000204e30:	04100713          	li	a4,65
ffffffe000204e34:	01f71713          	slli	a4,a4,0x1f
ffffffe000204e38:	00e68733          	add	a4,a3,a4
ffffffe000204e3c:	00e7b023          	sd	a4,0(a5)
    virtio_blk_ring.desc[1].len = VIRTIO_BLK_SECTOR_SIZE;
ffffffe000204e40:	0000c797          	auipc	a5,0xc
ffffffe000204e44:	a1078793          	addi	a5,a5,-1520 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204e48:	0087b783          	ld	a5,8(a5)
ffffffe000204e4c:	01078793          	addi	a5,a5,16
ffffffe000204e50:	20000713          	li	a4,512
ffffffe000204e54:	00e7a423          	sw	a4,8(a5)
    if (type == VIRTIO_BLK_T_IN) {
ffffffe000204e58:	fec42783          	lw	a5,-20(s0)
ffffffe000204e5c:	0007879b          	sext.w	a5,a5
ffffffe000204e60:	02079063          	bnez	a5,ffffffe000204e80 <virtio_blk_cmd+0x10c>
        virtio_blk_ring.desc[1].flags = VIRTQ_DESC_F_WRITE | VIRTQ_DESC_F_NEXT; 
ffffffe000204e64:	0000c797          	auipc	a5,0xc
ffffffe000204e68:	9ec78793          	addi	a5,a5,-1556 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204e6c:	0087b783          	ld	a5,8(a5)
ffffffe000204e70:	01078793          	addi	a5,a5,16
ffffffe000204e74:	00300713          	li	a4,3
ffffffe000204e78:	00e79623          	sh	a4,12(a5)
ffffffe000204e7c:	01c0006f          	j	ffffffe000204e98 <virtio_blk_cmd+0x124>
        virtio_blk_ring.desc[1].flags = VIRTQ_DESC_F_NEXT;
ffffffe000204e80:	0000c797          	auipc	a5,0xc
ffffffe000204e84:	9d078793          	addi	a5,a5,-1584 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204e88:	0087b783          	ld	a5,8(a5)
ffffffe000204e8c:	01078793          	addi	a5,a5,16
ffffffe000204e90:	00100713          	li	a4,1
ffffffe000204e94:	00e79623          	sh	a4,12(a5)
    virtio_blk_ring.desc[1].next = 2;
ffffffe000204e98:	0000c797          	auipc	a5,0xc
ffffffe000204e9c:	9b878793          	addi	a5,a5,-1608 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204ea0:	0087b783          	ld	a5,8(a5)
ffffffe000204ea4:	01078793          	addi	a5,a5,16
ffffffe000204ea8:	00200713          	li	a4,2
ffffffe000204eac:	00e79723          	sh	a4,14(a5)
    virtio_blk_ring.desc[2].addr = virt_to_phys((uint64_t)&virtio_blk_status);
ffffffe000204eb0:	00008697          	auipc	a3,0x8
ffffffe000204eb4:	18868693          	addi	a3,a3,392 # ffffffe00020d038 <virtio_blk_status>
ffffffe000204eb8:	0000c797          	auipc	a5,0xc
ffffffe000204ebc:	99878793          	addi	a5,a5,-1640 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204ec0:	0087b783          	ld	a5,8(a5)
ffffffe000204ec4:	02078793          	addi	a5,a5,32
ffffffe000204ec8:	04100713          	li	a4,65
ffffffe000204ecc:	01f71713          	slli	a4,a4,0x1f
ffffffe000204ed0:	00e68733          	add	a4,a3,a4
ffffffe000204ed4:	00e7b023          	sd	a4,0(a5)
    virtio_blk_ring.desc[2].len = sizeof(virtio_blk_status);
ffffffe000204ed8:	0000c797          	auipc	a5,0xc
ffffffe000204edc:	97878793          	addi	a5,a5,-1672 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204ee0:	0087b783          	ld	a5,8(a5)
ffffffe000204ee4:	02078793          	addi	a5,a5,32
ffffffe000204ee8:	00100713          	li	a4,1
ffffffe000204eec:	00e7a423          	sw	a4,8(a5)
    virtio_blk_ring.desc[2].flags = VIRTQ_DESC_F_WRITE;
ffffffe000204ef0:	0000c797          	auipc	a5,0xc
ffffffe000204ef4:	96078793          	addi	a5,a5,-1696 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204ef8:	0087b783          	ld	a5,8(a5)
ffffffe000204efc:	02078793          	addi	a5,a5,32
ffffffe000204f00:	00200713          	li	a4,2
ffffffe000204f04:	00e79623          	sh	a4,12(a5)
    virtio_blk_regs->Status |= DEVICE_DRIVER_OK;
ffffffe000204f08:	00008797          	auipc	a5,0x8
ffffffe000204f0c:	12078793          	addi	a5,a5,288 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204f10:	0007b783          	ld	a5,0(a5)
ffffffe000204f14:	0707a783          	lw	a5,112(a5)
ffffffe000204f18:	0007871b          	sext.w	a4,a5
ffffffe000204f1c:	00008797          	auipc	a5,0x8
ffffffe000204f20:	10c78793          	addi	a5,a5,268 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204f24:	0007b783          	ld	a5,0(a5)
ffffffe000204f28:	00476713          	ori	a4,a4,4
ffffffe000204f2c:	0007071b          	sext.w	a4,a4
ffffffe000204f30:	06e7a823          	sw	a4,112(a5)
    virtio_blk_ring.avail->ring[(virtio_blk_ring.avail->idx + 1) % VIRTIO_QUEUE_SIZE] = 0;
ffffffe000204f34:	0000c797          	auipc	a5,0xc
ffffffe000204f38:	91c78793          	addi	a5,a5,-1764 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204f3c:	0107b683          	ld	a3,16(a5)
ffffffe000204f40:	0000c797          	auipc	a5,0xc
ffffffe000204f44:	91078793          	addi	a5,a5,-1776 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204f48:	0107b783          	ld	a5,16(a5)
ffffffe000204f4c:	0027d783          	lhu	a5,2(a5)
ffffffe000204f50:	0007879b          	sext.w	a5,a5
ffffffe000204f54:	0017879b          	addiw	a5,a5,1
ffffffe000204f58:	0007879b          	sext.w	a5,a5
ffffffe000204f5c:	00078713          	mv	a4,a5
ffffffe000204f60:	41f7579b          	sraiw	a5,a4,0x1f
ffffffe000204f64:	01c7d79b          	srliw	a5,a5,0x1c
ffffffe000204f68:	00f7073b          	addw	a4,a4,a5
ffffffe000204f6c:	00f77713          	andi	a4,a4,15
ffffffe000204f70:	40f707bb          	subw	a5,a4,a5
ffffffe000204f74:	0007879b          	sext.w	a5,a5
ffffffe000204f78:	00179793          	slli	a5,a5,0x1
ffffffe000204f7c:	00f687b3          	add	a5,a3,a5
ffffffe000204f80:	00079223          	sh	zero,4(a5)
    virtio_blk_ring.avail->idx += 1;
ffffffe000204f84:	0000c797          	auipc	a5,0xc
ffffffe000204f88:	8cc78793          	addi	a5,a5,-1844 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204f8c:	0107b783          	ld	a5,16(a5)
ffffffe000204f90:	0027d703          	lhu	a4,2(a5)
ffffffe000204f94:	0000c797          	auipc	a5,0xc
ffffffe000204f98:	8bc78793          	addi	a5,a5,-1860 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204f9c:	0107b783          	ld	a5,16(a5)
ffffffe000204fa0:	0017071b          	addiw	a4,a4,1 # ffffffff80000001 <VM_END+0x80000001>
ffffffe000204fa4:	03071713          	slli	a4,a4,0x30
ffffffe000204fa8:	03075713          	srli	a4,a4,0x30
ffffffe000204fac:	00e79123          	sh	a4,2(a5)
    virtio_blk_regs->QueueNotify = 0;
ffffffe000204fb0:	00008797          	auipc	a5,0x8
ffffffe000204fb4:	07878793          	addi	a5,a5,120 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000204fb8:	0007b783          	ld	a5,0(a5)
ffffffe000204fbc:	0407a823          	sw	zero,80(a5)
    memory_barrier();
ffffffe000204fc0:	941ff0ef          	jal	ffffffe000204900 <memory_barrier>
}
ffffffe000204fc4:	00000013          	nop
ffffffe000204fc8:	01813083          	ld	ra,24(sp)
ffffffe000204fcc:	01013403          	ld	s0,16(sp)
ffffffe000204fd0:	02010113          	addi	sp,sp,32
ffffffe000204fd4:	00008067          	ret

ffffffe000204fd8 <virtio_blk_read_sector>:
void virtio_blk_read_sector(uint64_t sector, void *buf) {
ffffffe000204fd8:	fd010113          	addi	sp,sp,-48
ffffffe000204fdc:	02113423          	sd	ra,40(sp)
ffffffe000204fe0:	02813023          	sd	s0,32(sp)
ffffffe000204fe4:	03010413          	addi	s0,sp,48
ffffffe000204fe8:	fca43c23          	sd	a0,-40(s0)
ffffffe000204fec:	fcb43823          	sd	a1,-48(s0)
    uint64_t original_idx = virtio_blk_ring.used->idx;
ffffffe000204ff0:	0000c797          	auipc	a5,0xc
ffffffe000204ff4:	86078793          	addi	a5,a5,-1952 # ffffffe000210850 <virtio_blk_ring>
ffffffe000204ff8:	0187b783          	ld	a5,24(a5)
ffffffe000204ffc:	0027d783          	lhu	a5,2(a5)
ffffffe000205000:	fef43423          	sd	a5,-24(s0)
    virtio_blk_cmd(VIRTIO_BLK_T_IN, sector, buf);
ffffffe000205004:	fd843783          	ld	a5,-40(s0)
ffffffe000205008:	0007879b          	sext.w	a5,a5
ffffffe00020500c:	fd043603          	ld	a2,-48(s0)
ffffffe000205010:	00078593          	mv	a1,a5
ffffffe000205014:	00000513          	li	a0,0
ffffffe000205018:	d5dff0ef          	jal	ffffffe000204d74 <virtio_blk_cmd>
        if (virtio_blk_ring.used->idx != original_idx) {
ffffffe00020501c:	0000c797          	auipc	a5,0xc
ffffffe000205020:	83478793          	addi	a5,a5,-1996 # ffffffe000210850 <virtio_blk_ring>
ffffffe000205024:	0187b783          	ld	a5,24(a5)
ffffffe000205028:	0027d783          	lhu	a5,2(a5)
ffffffe00020502c:	00078713          	mv	a4,a5
ffffffe000205030:	fe843783          	ld	a5,-24(s0)
ffffffe000205034:	00e79463          	bne	a5,a4,ffffffe00020503c <virtio_blk_read_sector+0x64>
ffffffe000205038:	fe5ff06f          	j	ffffffe00020501c <virtio_blk_read_sector+0x44>
            break;
ffffffe00020503c:	00000013          	nop
}
ffffffe000205040:	00000013          	nop
ffffffe000205044:	02813083          	ld	ra,40(sp)
ffffffe000205048:	02013403          	ld	s0,32(sp)
ffffffe00020504c:	03010113          	addi	sp,sp,48
ffffffe000205050:	00008067          	ret

ffffffe000205054 <virtio_blk_write_sector>:
void virtio_blk_write_sector(uint64_t sector, const void *buf) {
ffffffe000205054:	fd010113          	addi	sp,sp,-48
ffffffe000205058:	02113423          	sd	ra,40(sp)
ffffffe00020505c:	02813023          	sd	s0,32(sp)
ffffffe000205060:	03010413          	addi	s0,sp,48
ffffffe000205064:	fca43c23          	sd	a0,-40(s0)
ffffffe000205068:	fcb43823          	sd	a1,-48(s0)
    uint64_t original_idx = virtio_blk_ring.used->idx;
ffffffe00020506c:	0000b797          	auipc	a5,0xb
ffffffe000205070:	7e478793          	addi	a5,a5,2020 # ffffffe000210850 <virtio_blk_ring>
ffffffe000205074:	0187b783          	ld	a5,24(a5)
ffffffe000205078:	0027d783          	lhu	a5,2(a5)
ffffffe00020507c:	fef43423          	sd	a5,-24(s0)
    virtio_blk_cmd(VIRTIO_BLK_T_OUT, sector, (void*)buf);
ffffffe000205080:	fd843783          	ld	a5,-40(s0)
ffffffe000205084:	0007879b          	sext.w	a5,a5
ffffffe000205088:	fd043603          	ld	a2,-48(s0)
ffffffe00020508c:	00078593          	mv	a1,a5
ffffffe000205090:	00100513          	li	a0,1
ffffffe000205094:	ce1ff0ef          	jal	ffffffe000204d74 <virtio_blk_cmd>
        if (virtio_blk_ring.used->idx != original_idx) {
ffffffe000205098:	0000b797          	auipc	a5,0xb
ffffffe00020509c:	7b878793          	addi	a5,a5,1976 # ffffffe000210850 <virtio_blk_ring>
ffffffe0002050a0:	0187b783          	ld	a5,24(a5)
ffffffe0002050a4:	0027d783          	lhu	a5,2(a5)
ffffffe0002050a8:	00078713          	mv	a4,a5
ffffffe0002050ac:	fe843783          	ld	a5,-24(s0)
ffffffe0002050b0:	00e79463          	bne	a5,a4,ffffffe0002050b8 <virtio_blk_write_sector+0x64>
ffffffe0002050b4:	fe5ff06f          	j	ffffffe000205098 <virtio_blk_write_sector+0x44>
            break;
ffffffe0002050b8:	00000013          	nop
}
ffffffe0002050bc:	00000013          	nop
ffffffe0002050c0:	02813083          	ld	ra,40(sp)
ffffffe0002050c4:	02013403          	ld	s0,32(sp)
ffffffe0002050c8:	03010113          	addi	sp,sp,48
ffffffe0002050cc:	00008067          	ret

ffffffe0002050d0 <virtio_blk_init>:
void virtio_blk_init() {
ffffffe0002050d0:	de010113          	addi	sp,sp,-544
ffffffe0002050d4:	20113c23          	sd	ra,536(sp)
ffffffe0002050d8:	20813823          	sd	s0,528(sp)
ffffffe0002050dc:	22010413          	addi	s0,sp,544
    virtio_blk_driver_init();
ffffffe0002050e0:	871ff0ef          	jal	ffffffe000204950 <virtio_blk_driver_init>
    virtio_blk_feature_init();
ffffffe0002050e4:	8fdff0ef          	jal	ffffffe0002049e0 <virtio_blk_feature_init>
    virtio_blk_config_init();
ffffffe0002050e8:	c29ff0ef          	jal	ffffffe000204d10 <virtio_blk_config_init>
    virtio_blk_queue_init();
ffffffe0002050ec:	9b9ff0ef          	jal	ffffffe000204aa4 <virtio_blk_queue_init>
    virtio_blk_read_sector(0, buf);
ffffffe0002050f0:	df040793          	addi	a5,s0,-528
ffffffe0002050f4:	00078593          	mv	a1,a5
ffffffe0002050f8:	00000513          	li	a0,0
ffffffe0002050fc:	eddff0ef          	jal	ffffffe000204fd8 <virtio_blk_read_sector>
    boot_signature[0] = buf[510];
ffffffe000205100:	fee44783          	lbu	a5,-18(s0)
ffffffe000205104:	def40423          	sb	a5,-536(s0)
    boot_signature[1] = buf[511];
ffffffe000205108:	fef44783          	lbu	a5,-17(s0)
ffffffe00020510c:	def404a3          	sb	a5,-535(s0)
    if (boot_signature[0] != 0x55 || boot_signature[1] != 0xaa) {
ffffffe000205110:	de844783          	lbu	a5,-536(s0)
ffffffe000205114:	00078713          	mv	a4,a5
ffffffe000205118:	05500793          	li	a5,85
ffffffe00020511c:	00f71a63          	bne	a4,a5,ffffffe000205130 <virtio_blk_init+0x60>
ffffffe000205120:	de944783          	lbu	a5,-535(s0)
ffffffe000205124:	00078713          	mv	a4,a5
ffffffe000205128:	0aa00793          	li	a5,170
ffffffe00020512c:	00f70c63          	beq	a4,a5,ffffffe000205144 <virtio_blk_init+0x74>
        printk("[S] mbr boot signature not found!\n");
ffffffe000205130:	00001517          	auipc	a0,0x1
ffffffe000205134:	45050513          	addi	a0,a0,1104 # ffffffe000206580 <lowerxdigits.0+0xa8>
ffffffe000205138:	881fe0ef          	jal	ffffffe0002039b8 <printk>
	while (1) { }
ffffffe00020513c:	00000013          	nop
ffffffe000205140:	ffdff06f          	j	ffffffe00020513c <virtio_blk_init+0x6c>
    printk("...virtio_blk_init done!\n");
ffffffe000205144:	00001517          	auipc	a0,0x1
ffffffe000205148:	46450513          	addi	a0,a0,1124 # ffffffe0002065a8 <lowerxdigits.0+0xd0>
ffffffe00020514c:	86dfe0ef          	jal	ffffffe0002039b8 <printk>
}
ffffffe000205150:	00000013          	nop
ffffffe000205154:	21813083          	ld	ra,536(sp)
ffffffe000205158:	21013403          	ld	s0,528(sp)
ffffffe00020515c:	22010113          	addi	sp,sp,544
ffffffe000205160:	00008067          	ret

ffffffe000205164 <virtio_dev_test>:
int virtio_dev_test(uint64_t virtio_addr) {
ffffffe000205164:	fd010113          	addi	sp,sp,-48
ffffffe000205168:	02113423          	sd	ra,40(sp)
ffffffe00020516c:	02813023          	sd	s0,32(sp)
ffffffe000205170:	03010413          	addi	s0,sp,48
ffffffe000205174:	fca43c23          	sd	a0,-40(s0)
    void *virtio_space = (char*)(virtio_addr);
ffffffe000205178:	fd843783          	ld	a5,-40(s0)
ffffffe00020517c:	fef43423          	sd	a5,-24(s0)
    struct virtio_regs *virtio_header = virtio_space;
ffffffe000205180:	fe843783          	ld	a5,-24(s0)
ffffffe000205184:	fef43023          	sd	a5,-32(s0)
    if (in32(&virtio_header->DeviceID) == ID_VIRTIO_BLK) {
ffffffe000205188:	fe043783          	ld	a5,-32(s0)
ffffffe00020518c:	00878793          	addi	a5,a5,8
ffffffe000205190:	00078513          	mv	a0,a5
ffffffe000205194:	f3cff0ef          	jal	ffffffe0002048d0 <in32>
ffffffe000205198:	00050793          	mv	a5,a0
ffffffe00020519c:	0007879b          	sext.w	a5,a5
ffffffe0002051a0:	00078713          	mv	a4,a5
ffffffe0002051a4:	00200793          	li	a5,2
ffffffe0002051a8:	00f71a63          	bne	a4,a5,ffffffe0002051bc <virtio_dev_test+0x58>
        virtio_blk_regs = virtio_space;
ffffffe0002051ac:	00008797          	auipc	a5,0x8
ffffffe0002051b0:	e7c78793          	addi	a5,a5,-388 # ffffffe00020d028 <virtio_blk_regs>
ffffffe0002051b4:	fe843703          	ld	a4,-24(s0)
ffffffe0002051b8:	00e7b023          	sd	a4,0(a5)
    return 0;
ffffffe0002051bc:	00000793          	li	a5,0
}
ffffffe0002051c0:	00078513          	mv	a0,a5
ffffffe0002051c4:	02813083          	ld	ra,40(sp)
ffffffe0002051c8:	02013403          	ld	s0,32(sp)
ffffffe0002051cc:	03010113          	addi	sp,sp,48
ffffffe0002051d0:	00008067          	ret

ffffffe0002051d4 <virtio_dev_init>:
void virtio_dev_init() {
ffffffe0002051d4:	fe010113          	addi	sp,sp,-32
ffffffe0002051d8:	00113c23          	sd	ra,24(sp)
ffffffe0002051dc:	00813823          	sd	s0,16(sp)
ffffffe0002051e0:	02010413          	addi	s0,sp,32
    for (int i = 0; i < VIRTIO_COUNT; i++) {
ffffffe0002051e4:	fe042623          	sw	zero,-20(s0)
ffffffe0002051e8:	0480006f          	j	ffffffe000205230 <virtio_dev_init+0x5c>
        uint64_t addr = VIRTIO_START + i * VIRTIO_SIZE;
ffffffe0002051ec:	fec42783          	lw	a5,-20(s0)
ffffffe0002051f0:	00078713          	mv	a4,a5
ffffffe0002051f4:	000107b7          	lui	a5,0x10
ffffffe0002051f8:	0017879b          	addiw	a5,a5,1 # 10001 <PGSIZE+0xf001>
ffffffe0002051fc:	00f707bb          	addw	a5,a4,a5
ffffffe000205200:	0007879b          	sext.w	a5,a5
ffffffe000205204:	00c7979b          	slliw	a5,a5,0xc
ffffffe000205208:	0007879b          	sext.w	a5,a5
ffffffe00020520c:	fef43023          	sd	a5,-32(s0)
        virtio_dev_test(io_to_virt(addr));
ffffffe000205210:	fe043503          	ld	a0,-32(s0)
ffffffe000205214:	f0cff0ef          	jal	ffffffe000204920 <io_to_virt>
ffffffe000205218:	00050793          	mv	a5,a0
ffffffe00020521c:	00078513          	mv	a0,a5
ffffffe000205220:	f45ff0ef          	jal	ffffffe000205164 <virtio_dev_test>
    for (int i = 0; i < VIRTIO_COUNT; i++) {
ffffffe000205224:	fec42783          	lw	a5,-20(s0)
ffffffe000205228:	0017879b          	addiw	a5,a5,1
ffffffe00020522c:	fef42623          	sw	a5,-20(s0)
ffffffe000205230:	fec42783          	lw	a5,-20(s0)
ffffffe000205234:	0007871b          	sext.w	a4,a5
ffffffe000205238:	00700793          	li	a5,7
ffffffe00020523c:	fae7d8e3          	bge	a5,a4,ffffffe0002051ec <virtio_dev_init+0x18>
    if (virtio_blk_regs) {
ffffffe000205240:	00008797          	auipc	a5,0x8
ffffffe000205244:	de878793          	addi	a5,a5,-536 # ffffffe00020d028 <virtio_blk_regs>
ffffffe000205248:	0007b783          	ld	a5,0(a5)
ffffffe00020524c:	00078463          	beqz	a5,ffffffe000205254 <virtio_dev_init+0x80>
        virtio_blk_init();
ffffffe000205250:	e81ff0ef          	jal	ffffffe0002050d0 <virtio_blk_init>
}
ffffffe000205254:	00000013          	nop
ffffffe000205258:	01813083          	ld	ra,24(sp)
ffffffe00020525c:	01013403          	ld	s0,16(sp)
ffffffe000205260:	02010113          	addi	sp,sp,32
ffffffe000205264:	00008067          	ret

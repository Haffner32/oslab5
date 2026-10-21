
../../vmlinux:     file format elf64-littleriscv


Disassembly of section .text:

0000000080200000 <_skernel>:

    .section .text.init
    .globl _start

_start:
    la sp, boot_stack_top
    80200000:	00003117          	auipc	sp,0x3
    80200004:	02013103          	ld	sp,32(sp) # 80203020 <_GLOBAL_OFFSET_TABLE_+0x18>

    # Initialize physical memory and threads
    call mm_init
    80200008:	3c4000ef          	jal	802003cc <mm_init>
    call task_init
    8020000c:	470000ef          	jal	8020047c <task_init>

    # Set stvec = _traps
    la t0, _traps
    80200010:	00003297          	auipc	t0,0x3
    80200014:	0202b283          	ld	t0,32(t0) # 80203030 <_GLOBAL_OFFSET_TABLE_+0x28>
    csrw stvec, t0
    80200018:	10529073          	csrw	stvec,t0

    # Enable supervisor timer interrupt: sie.STIE = 1
    li t0, (1 << 5)
    8020001c:	02000293          	li	t0,32
    csrr t1, sie
    80200020:	10402373          	csrr	t1,sie
    or t1, t1, t0
    80200024:	00536333          	or	t1,t1,t0
    csrw sie, t1
    80200028:	10431073          	csrw	sie,t1

    # Schedule first timer interrupt
    rdtime t0
    8020002c:	c01022f3          	rdtime	t0
    li t1, 10000000
    80200030:	00989337          	lui	t1,0x989
    80200034:	6803031b          	addiw	t1,t1,1664 # 989680 <_skernel-0x7f876980>
    add t0, t0, t1
    80200038:	006282b3          	add	t0,t0,t1
    mv a0, t0
    8020003c:	00028513          	mv	a0,t0
    call sbi_set_timer
    80200040:	0c9000ef          	jal	80200908 <sbi_set_timer>

    #Enable supervisor interrupts globally: sstatus.SIE = 1
    li t0, (1 << 1)
    80200044:	00200293          	li	t0,2
    csrr t1, sstatus
    80200048:	10002373          	csrr	t1,sstatus
    or t1, t1, t0
    8020004c:	00536333          	or	t1,t1,t0
    csrw sstatus, t1
    80200050:	10031073          	csrw	sstatus,t1
 
    # jump to start_kernel
    call start_kernel
    80200054:	1cd000ef          	jal	80200a20 <start_kernel>

0000000080200058 <loop>:

loop:
    j loop
    80200058:	0000006f          	j	80200058 <loop>

000000008020005c <__switch_to>:

__switch_to:
    #a0 = prev, a1 = next

    # Save prev context
    sd ra, 32(a0)
    8020005c:	02153023          	sd	ra,32(a0)
    sd sp, 40(a0)
    80200060:	02253423          	sd	sp,40(a0)
    sd s0, 48(a0)
    80200064:	02853823          	sd	s0,48(a0)
    sd s1, 56(a0)
    80200068:	02953c23          	sd	s1,56(a0)
    sd s2, 64(a0)
    8020006c:	05253023          	sd	s2,64(a0)
    sd s3, 72(a0)
    80200070:	05353423          	sd	s3,72(a0)
    sd s4, 80(a0)
    80200074:	05453823          	sd	s4,80(a0)
    sd s5, 88(a0)
    80200078:	05553c23          	sd	s5,88(a0)
    sd s6, 96(a0)
    8020007c:	07653023          	sd	s6,96(a0)
    sd s7, 104(a0)
    80200080:	07753423          	sd	s7,104(a0)
    sd s8, 112(a0)
    80200084:	07853823          	sd	s8,112(a0)
    sd s9, 120(a0)
    80200088:	07953c23          	sd	s9,120(a0)
    sd s10, 128(a0)
    8020008c:	09a53023          	sd	s10,128(a0)
    sd s11, 136(a0)
    80200090:	09b53423          	sd	s11,136(a0)

    # Restore next context
    ld ra, 32(a1)
    80200094:	0205b083          	ld	ra,32(a1)
    ld sp, 40(a1)
    80200098:	0285b103          	ld	sp,40(a1)
    ld s0, 48(a1)
    8020009c:	0305b403          	ld	s0,48(a1)
    ld s1, 56(a1)
    802000a0:	0385b483          	ld	s1,56(a1)
    ld s2, 64(a1)
    802000a4:	0405b903          	ld	s2,64(a1)
    ld s3, 72(a1)
    802000a8:	0485b983          	ld	s3,72(a1)
    ld s4, 80(a1)
    802000ac:	0505ba03          	ld	s4,80(a1)
    ld s5, 88(a1)
    802000b0:	0585ba83          	ld	s5,88(a1)
    ld s6, 96(a1)
    802000b4:	0605bb03          	ld	s6,96(a1)
    ld s7, 104(a1)
    802000b8:	0685bb83          	ld	s7,104(a1)
    ld s8, 112(a1)
    802000bc:	0705bc03          	ld	s8,112(a1)
    ld s9, 120(a1)
    802000c0:	0785bc83          	ld	s9,120(a1)
    ld s10, 128(a1)
    802000c4:	0805bd03          	ld	s10,128(a1)
    ld s11, 136(a1)
    802000c8:	0885bd83          	ld	s11,136(a1)

    ret
    802000cc:	00008067          	ret

00000000802000d0 <__dummy>:

__dummy:
    #1 load address of dummy in t0
     la t0, dummy
    802000d0:	00003297          	auipc	t0,0x3
    802000d4:	f582b283          	ld	t0,-168(t0) # 80203028 <_GLOBAL_OFFSET_TABLE_+0x20>
    #2 write address of dummy to sepc
     csrw sepc, t0
    802000d8:	14129073          	csrw	sepc,t0
    #3  use sret to return from S-mode
     sret
    802000dc:	10200073          	sret

00000000802000e0 <_traps>:

_traps:
    #1. save 32 registers and sepc to stack
    addi sp, sp, -264
    802000e0:	ef810113          	addi	sp,sp,-264

    #save registers
    sd x0, 0(sp)
    802000e4:	00013023          	sd	zero,0(sp)
    sd x1, 8(sp)
    802000e8:	00113423          	sd	ra,8(sp)

    #Save the original value of sp, t0 saved before it is used as temp register
    sd x5, 40(sp)
    802000ec:	02513423          	sd	t0,40(sp)
    addi t0, sp, 264
    802000f0:	10810293          	addi	t0,sp,264
    sd t0, 16(sp)
    802000f4:	00513823          	sd	t0,16(sp)

    sd x3,  24(sp)
    802000f8:	00313c23          	sd	gp,24(sp)
    sd x4,  32(sp)
    802000fc:	02413023          	sd	tp,32(sp)
    sd x6,  48(sp)
    80200100:	02613823          	sd	t1,48(sp)
    sd x7,  56(sp)
    80200104:	02713c23          	sd	t2,56(sp)
    sd x8,  64(sp)
    80200108:	04813023          	sd	s0,64(sp)
    sd x9,  72(sp)
    8020010c:	04913423          	sd	s1,72(sp)
    sd x10, 80(sp)
    80200110:	04a13823          	sd	a0,80(sp)
    sd x11, 88(sp)
    80200114:	04b13c23          	sd	a1,88(sp)
    sd x12, 96(sp)
    80200118:	06c13023          	sd	a2,96(sp)
    sd x13, 104(sp)
    8020011c:	06d13423          	sd	a3,104(sp)
    sd x14, 112(sp)
    80200120:	06e13823          	sd	a4,112(sp)
    sd x15, 120(sp)
    80200124:	06f13c23          	sd	a5,120(sp)
    sd x16, 128(sp)
    80200128:	09013023          	sd	a6,128(sp)
    sd x17, 136(sp)
    8020012c:	09113423          	sd	a7,136(sp)
    sd x18, 144(sp)
    80200130:	09213823          	sd	s2,144(sp)
    sd x19, 152(sp)
    80200134:	09313c23          	sd	s3,152(sp)
    sd x20, 160(sp)
    80200138:	0b413023          	sd	s4,160(sp)
    sd x21, 168(sp)
    8020013c:	0b513423          	sd	s5,168(sp)
    sd x22, 176(sp)
    80200140:	0b613823          	sd	s6,176(sp)
    sd x23, 184(sp)
    80200144:	0b713c23          	sd	s7,184(sp)
    sd x24, 192(sp)
    80200148:	0d813023          	sd	s8,192(sp)
    sd x25, 200(sp)
    8020014c:	0d913423          	sd	s9,200(sp)
    sd x26, 208(sp)
    80200150:	0da13823          	sd	s10,208(sp)
    sd x27, 216(sp)
    80200154:	0db13c23          	sd	s11,216(sp)
    sd x28, 224(sp)
    80200158:	0fc13023          	sd	t3,224(sp)
    sd x29, 232(sp)
    8020015c:	0fd13423          	sd	t4,232(sp)
    sd x30, 240(sp)
    80200160:	0fe13823          	sd	t5,240(sp)
    sd x31, 248(sp)
    80200164:	0ff13c23          	sd	t6,248(sp)

    # Save sepc
    csrr t0, sepc
    80200168:	141022f3          	csrr	t0,sepc
    sd t0, 256(sp)
    8020016c:	10513023          	sd	t0,256(sp)

    # 2. Call trap_handler


    csrr a0, scause
    80200170:	14202573          	csrr	a0,scause
    csrr a1, sepc
    80200174:	141025f3          	csrr	a1,sepc
    call trap_handler
    80200178:	01d000ef          	jal	80200994 <trap_handler>


    #3. Restore sepc and 32 registers from the stack, restore x2/sp last
     ld t0, 256(sp)
    8020017c:	10013283          	ld	t0,256(sp)
     csrw sepc, t0
    80200180:	14129073          	csrw	sepc,t0

    # restore all registers but sp 
    ld x1,   8(sp)
    80200184:	00813083          	ld	ra,8(sp)
    ld x3,  24(sp)
    80200188:	01813183          	ld	gp,24(sp)
    ld x4,  32(sp)
    8020018c:	02013203          	ld	tp,32(sp)
    ld x5,  40(sp)
    80200190:	02813283          	ld	t0,40(sp)
    ld x6,  48(sp)
    80200194:	03013303          	ld	t1,48(sp)
    ld x7,  56(sp)
    80200198:	03813383          	ld	t2,56(sp)
    ld x8,  64(sp)
    8020019c:	04013403          	ld	s0,64(sp)
    ld x9,  72(sp)
    802001a0:	04813483          	ld	s1,72(sp)
    ld x10, 80(sp)
    802001a4:	05013503          	ld	a0,80(sp)
    ld x11, 88(sp)
    802001a8:	05813583          	ld	a1,88(sp)
    ld x12, 96(sp)
    802001ac:	06013603          	ld	a2,96(sp)
    ld x13, 104(sp)
    802001b0:	06813683          	ld	a3,104(sp)
    ld x14, 112(sp)
    802001b4:	07013703          	ld	a4,112(sp)
    ld x15, 120(sp)
    802001b8:	07813783          	ld	a5,120(sp)
    ld x16, 128(sp)
    802001bc:	08013803          	ld	a6,128(sp)
    ld x17, 136(sp)
    802001c0:	08813883          	ld	a7,136(sp)
    ld x18, 144(sp)
    802001c4:	09013903          	ld	s2,144(sp)
    ld x19, 152(sp)
    802001c8:	09813983          	ld	s3,152(sp)
    ld x20, 160(sp)
    802001cc:	0a013a03          	ld	s4,160(sp)
    ld x21, 168(sp)
    802001d0:	0a813a83          	ld	s5,168(sp)
    ld x22, 176(sp)
    802001d4:	0b013b03          	ld	s6,176(sp)
    ld x23, 184(sp)
    802001d8:	0b813b83          	ld	s7,184(sp)
    ld x24, 192(sp)
    802001dc:	0c013c03          	ld	s8,192(sp)
    ld x25, 200(sp)
    802001e0:	0c813c83          	ld	s9,200(sp)
    ld x26, 208(sp)
    802001e4:	0d013d03          	ld	s10,208(sp)
    ld x27, 216(sp)
    802001e8:	0d813d83          	ld	s11,216(sp)
    ld x28, 224(sp)
    802001ec:	0e013e03          	ld	t3,224(sp)
    ld x29, 232(sp)
    802001f0:	0e813e83          	ld	t4,232(sp)
    ld x30, 240(sp)
    802001f4:	0f013f03          	ld	t5,240(sp)
    ld x31, 248(sp)
    802001f8:	0f813f83          	ld	t6,248(sp)

    # Restore original x2/sp last 
    ld sp, 16(sp)
    802001fc:	01013103          	ld	sp,16(sp)


    #4. Return from the trap


    sret 
    80200200:	10200073          	sret

0000000080200204 <get_cycles>:
#include "stdint.h"
#include "sbi.h"

uint64_t TIMECLOCK = 10000000;

uint64_t get_cycles(void) {
    80200204:	fe010113          	addi	sp,sp,-32
    80200208:	00813c23          	sd	s0,24(sp)
    8020020c:	02010413          	addi	s0,sp,32
    uint64_t cycles;

    asm volatile (
    80200210:	c01027f3          	rdtime	a5
    80200214:	fef43423          	sd	a5,-24(s0)
        "rdtime %0"
        : "=r"(cycles)
    );

    return cycles;
    80200218:	fe843783          	ld	a5,-24(s0)
}
    8020021c:	00078513          	mv	a0,a5
    80200220:	01813403          	ld	s0,24(sp)
    80200224:	02010113          	addi	sp,sp,32
    80200228:	00008067          	ret

000000008020022c <clock_set_next_event>:

void clock_set_next_event(void) {
    8020022c:	fe010113          	addi	sp,sp,-32
    80200230:	00113c23          	sd	ra,24(sp)
    80200234:	00813823          	sd	s0,16(sp)
    80200238:	02010413          	addi	s0,sp,32
    uint64_t next = get_cycles() + TIMECLOCK;
    8020023c:	fc9ff0ef          	jal	80200204 <get_cycles>
    80200240:	00050713          	mv	a4,a0
    80200244:	00003797          	auipc	a5,0x3
    80200248:	dbc78793          	addi	a5,a5,-580 # 80203000 <TIMECLOCK>
    8020024c:	0007b783          	ld	a5,0(a5)
    80200250:	00f707b3          	add	a5,a4,a5
    80200254:	fef43423          	sd	a5,-24(s0)

    sbi_set_timer(next);
    80200258:	fe843503          	ld	a0,-24(s0)
    8020025c:	6ac000ef          	jal	80200908 <sbi_set_timer>
}
    80200260:	00000013          	nop
    80200264:	01813083          	ld	ra,24(sp)
    80200268:	01013403          	ld	s0,16(sp)
    8020026c:	02010113          	addi	sp,sp,32
    80200270:	00008067          	ret

0000000080200274 <kalloc>:

struct {
    struct run *freelist;
} kmem;

void *kalloc() {
    80200274:	fe010113          	addi	sp,sp,-32
    80200278:	00113c23          	sd	ra,24(sp)
    8020027c:	00813823          	sd	s0,16(sp)
    80200280:	02010413          	addi	s0,sp,32
    struct run *r;

    r = kmem.freelist;
    80200284:	00005797          	auipc	a5,0x5
    80200288:	d7c78793          	addi	a5,a5,-644 # 80205000 <kmem>
    8020028c:	0007b783          	ld	a5,0(a5)
    80200290:	fef43423          	sd	a5,-24(s0)
    kmem.freelist = r->next;
    80200294:	fe843783          	ld	a5,-24(s0)
    80200298:	0007b703          	ld	a4,0(a5)
    8020029c:	00005797          	auipc	a5,0x5
    802002a0:	d6478793          	addi	a5,a5,-668 # 80205000 <kmem>
    802002a4:	00e7b023          	sd	a4,0(a5)
    
    memset((void *)r, 0x0, PGSIZE);
    802002a8:	00001637          	lui	a2,0x1
    802002ac:	00000593          	li	a1,0
    802002b0:	fe843503          	ld	a0,-24(s0)
    802002b4:	7b4010ef          	jal	80201a68 <memset>
    return (void *)r;
    802002b8:	fe843783          	ld	a5,-24(s0)
}
    802002bc:	00078513          	mv	a0,a5
    802002c0:	01813083          	ld	ra,24(sp)
    802002c4:	01013403          	ld	s0,16(sp)
    802002c8:	02010113          	addi	sp,sp,32
    802002cc:	00008067          	ret

00000000802002d0 <kfree>:

void kfree(void *addr) {
    802002d0:	fd010113          	addi	sp,sp,-48
    802002d4:	02113423          	sd	ra,40(sp)
    802002d8:	02813023          	sd	s0,32(sp)
    802002dc:	03010413          	addi	s0,sp,48
    802002e0:	fca43c23          	sd	a0,-40(s0)
    struct run *r;

    // PGSIZE align 
    *(uintptr_t *)&addr = (uintptr_t)addr & ~(PGSIZE - 1);
    802002e4:	fd843783          	ld	a5,-40(s0)
    802002e8:	00078693          	mv	a3,a5
    802002ec:	fd840793          	addi	a5,s0,-40
    802002f0:	fffff737          	lui	a4,0xfffff
    802002f4:	00e6f733          	and	a4,a3,a4
    802002f8:	00e7b023          	sd	a4,0(a5)

    memset(addr, 0x0, (uint64_t)PGSIZE);
    802002fc:	fd843783          	ld	a5,-40(s0)
    80200300:	00001637          	lui	a2,0x1
    80200304:	00000593          	li	a1,0
    80200308:	00078513          	mv	a0,a5
    8020030c:	75c010ef          	jal	80201a68 <memset>

    r = (struct run *)addr;
    80200310:	fd843783          	ld	a5,-40(s0)
    80200314:	fef43423          	sd	a5,-24(s0)
    r->next = kmem.freelist;
    80200318:	00005797          	auipc	a5,0x5
    8020031c:	ce878793          	addi	a5,a5,-792 # 80205000 <kmem>
    80200320:	0007b703          	ld	a4,0(a5)
    80200324:	fe843783          	ld	a5,-24(s0)
    80200328:	00e7b023          	sd	a4,0(a5)
    kmem.freelist = r;
    8020032c:	00005797          	auipc	a5,0x5
    80200330:	cd478793          	addi	a5,a5,-812 # 80205000 <kmem>
    80200334:	fe843703          	ld	a4,-24(s0)
    80200338:	00e7b023          	sd	a4,0(a5)

    return;
    8020033c:	00000013          	nop
}
    80200340:	02813083          	ld	ra,40(sp)
    80200344:	02013403          	ld	s0,32(sp)
    80200348:	03010113          	addi	sp,sp,48
    8020034c:	00008067          	ret

0000000080200350 <kfreerange>:

void kfreerange(char *start, char *end) {
    80200350:	fd010113          	addi	sp,sp,-48
    80200354:	02113423          	sd	ra,40(sp)
    80200358:	02813023          	sd	s0,32(sp)
    8020035c:	03010413          	addi	s0,sp,48
    80200360:	fca43c23          	sd	a0,-40(s0)
    80200364:	fcb43823          	sd	a1,-48(s0)
    char *addr = (char *)PGROUNDUP((uintptr_t)start);
    80200368:	fd843703          	ld	a4,-40(s0)
    8020036c:	000017b7          	lui	a5,0x1
    80200370:	fff78793          	addi	a5,a5,-1 # fff <_skernel-0x801ff001>
    80200374:	00f70733          	add	a4,a4,a5
    80200378:	fffff7b7          	lui	a5,0xfffff
    8020037c:	00f777b3          	and	a5,a4,a5
    80200380:	fef43423          	sd	a5,-24(s0)
    for (; (uintptr_t)(addr) + PGSIZE <= (uintptr_t)end; addr += PGSIZE) {
    80200384:	01c0006f          	j	802003a0 <kfreerange+0x50>
        kfree((void *)addr);
    80200388:	fe843503          	ld	a0,-24(s0)
    8020038c:	f45ff0ef          	jal	802002d0 <kfree>
    for (; (uintptr_t)(addr) + PGSIZE <= (uintptr_t)end; addr += PGSIZE) {
    80200390:	fe843703          	ld	a4,-24(s0)
    80200394:	000017b7          	lui	a5,0x1
    80200398:	00f707b3          	add	a5,a4,a5
    8020039c:	fef43423          	sd	a5,-24(s0)
    802003a0:	fe843703          	ld	a4,-24(s0)
    802003a4:	000017b7          	lui	a5,0x1
    802003a8:	00f70733          	add	a4,a4,a5
    802003ac:	fd043783          	ld	a5,-48(s0)
    802003b0:	fce7fce3          	bgeu	a5,a4,80200388 <kfreerange+0x38>
    }
}
    802003b4:	00000013          	nop
    802003b8:	00000013          	nop
    802003bc:	02813083          	ld	ra,40(sp)
    802003c0:	02013403          	ld	s0,32(sp)
    802003c4:	03010113          	addi	sp,sp,48
    802003c8:	00008067          	ret

00000000802003cc <mm_init>:

void mm_init(void) {
    802003cc:	ff010113          	addi	sp,sp,-16
    802003d0:	00113423          	sd	ra,8(sp)
    802003d4:	00813023          	sd	s0,0(sp)
    802003d8:	01010413          	addi	s0,sp,16
    kfreerange(_ekernel, (char *)PHY_END);
    802003dc:	01100793          	li	a5,17
    802003e0:	01b79593          	slli	a1,a5,0x1b
    802003e4:	00003517          	auipc	a0,0x3
    802003e8:	c2c53503          	ld	a0,-980(a0) # 80203010 <_GLOBAL_OFFSET_TABLE_+0x8>
    802003ec:	f65ff0ef          	jal	80200350 <kfreerange>
    printk("...mm_init done!\n");
    802003f0:	00002517          	auipc	a0,0x2
    802003f4:	c1050513          	addi	a0,a0,-1008 # 80202000 <_srodata>
    802003f8:	550010ef          	jal	80201948 <printk>
}
    802003fc:	00000013          	nop
    80200400:	00813083          	ld	ra,8(sp)
    80200404:	00013403          	ld	s0,0(sp)
    80200408:	01010113          	addi	sp,sp,16
    8020040c:	00008067          	ret

0000000080200410 <switch_to>:

struct task_struct *idle;           // idle process
struct task_struct *current;        // 指向当前运行线程的 task_struct
struct task_struct *task[NR_TASKS]; // 线程数组，所有的线程都保存在此

void switch_to(struct task_struct *next) {
    80200410:	fd010113          	addi	sp,sp,-48
    80200414:	02113423          	sd	ra,40(sp)
    80200418:	02813023          	sd	s0,32(sp)
    8020041c:	03010413          	addi	s0,sp,48
    80200420:	fca43c23          	sd	a0,-40(s0)
    if (current == next) {
    80200424:	00005797          	auipc	a5,0x5
    80200428:	bec78793          	addi	a5,a5,-1044 # 80205010 <current>
    8020042c:	0007b783          	ld	a5,0(a5)
    80200430:	fd843703          	ld	a4,-40(s0)
    80200434:	02f70a63          	beq	a4,a5,80200468 <switch_to+0x58>
        return;
    }

    struct task_struct *prev = current;
    80200438:	00005797          	auipc	a5,0x5
    8020043c:	bd878793          	addi	a5,a5,-1064 # 80205010 <current>
    80200440:	0007b783          	ld	a5,0(a5)
    80200444:	fef43423          	sd	a5,-24(s0)
    current = next;
    80200448:	00005797          	auipc	a5,0x5
    8020044c:	bc878793          	addi	a5,a5,-1080 # 80205010 <current>
    80200450:	fd843703          	ld	a4,-40(s0)
    80200454:	00e7b023          	sd	a4,0(a5)
    __switch_to(prev, next);
    80200458:	fd843583          	ld	a1,-40(s0)
    8020045c:	fe843503          	ld	a0,-24(s0)
    80200460:	bfdff0ef          	jal	8020005c <__switch_to>
    80200464:	0080006f          	j	8020046c <switch_to+0x5c>
        return;
    80200468:	00000013          	nop
}
    8020046c:	02813083          	ld	ra,40(sp)
    80200470:	02013403          	ld	s0,32(sp)
    80200474:	03010113          	addi	sp,sp,48
    80200478:	00008067          	ret

000000008020047c <task_init>:

void task_init() {
    8020047c:	fe010113          	addi	sp,sp,-32
    80200480:	00113c23          	sd	ra,24(sp)
    80200484:	00813823          	sd	s0,16(sp)
    80200488:	02010413          	addi	s0,sp,32
    srand(2024);
    8020048c:	7e800513          	li	a0,2024
    80200490:	538010ef          	jal	802019c8 <srand>
    // 3. 由于 idle 不参与调度，可以将其 counter / priority 设置为 0
    // 4. 设置 idle 的 pid 为 0
    // 5. 将 current 和 task[0] 指向 idle

    /* YOUR CODE HERE */
    idle = (struct task_struct *) kalloc();
    80200494:	de1ff0ef          	jal	80200274 <kalloc>
    80200498:	00050713          	mv	a4,a0
    8020049c:	00005797          	auipc	a5,0x5
    802004a0:	b6c78793          	addi	a5,a5,-1172 # 80205008 <idle>
    802004a4:	00e7b023          	sd	a4,0(a5)
    idle->state = TASK_RUNNING;
    802004a8:	00005797          	auipc	a5,0x5
    802004ac:	b6078793          	addi	a5,a5,-1184 # 80205008 <idle>
    802004b0:	0007b783          	ld	a5,0(a5)
    802004b4:	0007b023          	sd	zero,0(a5)
    idle->counter = 0;
    802004b8:	00005797          	auipc	a5,0x5
    802004bc:	b5078793          	addi	a5,a5,-1200 # 80205008 <idle>
    802004c0:	0007b783          	ld	a5,0(a5)
    802004c4:	0007b423          	sd	zero,8(a5)
    idle->priority = 0;
    802004c8:	00005797          	auipc	a5,0x5
    802004cc:	b4078793          	addi	a5,a5,-1216 # 80205008 <idle>
    802004d0:	0007b783          	ld	a5,0(a5)
    802004d4:	0007b823          	sd	zero,16(a5)
    idle->pid = 0;
    802004d8:	00005797          	auipc	a5,0x5
    802004dc:	b3078793          	addi	a5,a5,-1232 # 80205008 <idle>
    802004e0:	0007b783          	ld	a5,0(a5)
    802004e4:	0007bc23          	sd	zero,24(a5)

    current = idle;
    802004e8:	00005797          	auipc	a5,0x5
    802004ec:	b2078793          	addi	a5,a5,-1248 # 80205008 <idle>
    802004f0:	0007b703          	ld	a4,0(a5)
    802004f4:	00005797          	auipc	a5,0x5
    802004f8:	b1c78793          	addi	a5,a5,-1252 # 80205010 <current>
    802004fc:	00e7b023          	sd	a4,0(a5)
    task[0] = idle;	
    80200500:	00005797          	auipc	a5,0x5
    80200504:	b0878793          	addi	a5,a5,-1272 # 80205008 <idle>
    80200508:	0007b703          	ld	a4,0(a5)
    8020050c:	00005797          	auipc	a5,0x5
    80200510:	b0c78793          	addi	a5,a5,-1268 # 80205018 <task>
    80200514:	00e7b023          	sd	a4,0(a5)
    // 3. 为 task[1] ~ task[NR_TASKS - 1] 设置 thread_struct 中的 ra 和 sp
    //     - ra 设置为 __dummy（见 4.2.2）的地址
    //     - sp 设置为该线程申请的物理页的高地址

    /* YOUR CODE HERE */
     for (int i = 1; i < NR_TASKS; i++) {
    80200518:	00100793          	li	a5,1
    8020051c:	fef42623          	sw	a5,-20(s0)
    80200520:	10c0006f          	j	8020062c <task_init+0x1b0>
         task[i] = (struct task_struct *)kalloc();
    80200524:	d51ff0ef          	jal	80200274 <kalloc>
    80200528:	00050693          	mv	a3,a0
    8020052c:	00005717          	auipc	a4,0x5
    80200530:	aec70713          	addi	a4,a4,-1300 # 80205018 <task>
    80200534:	fec42783          	lw	a5,-20(s0)
    80200538:	00379793          	slli	a5,a5,0x3
    8020053c:	00f707b3          	add	a5,a4,a5
    80200540:	00d7b023          	sd	a3,0(a5)
         task[i]->state = TASK_RUNNING;
    80200544:	00005717          	auipc	a4,0x5
    80200548:	ad470713          	addi	a4,a4,-1324 # 80205018 <task>
    8020054c:	fec42783          	lw	a5,-20(s0)
    80200550:	00379793          	slli	a5,a5,0x3
    80200554:	00f707b3          	add	a5,a4,a5
    80200558:	0007b783          	ld	a5,0(a5)
    8020055c:	0007b023          	sd	zero,0(a5)
         task[i]->counter = 0;
    80200560:	00005717          	auipc	a4,0x5
    80200564:	ab870713          	addi	a4,a4,-1352 # 80205018 <task>
    80200568:	fec42783          	lw	a5,-20(s0)
    8020056c:	00379793          	slli	a5,a5,0x3
    80200570:	00f707b3          	add	a5,a4,a5
    80200574:	0007b783          	ld	a5,0(a5)
    80200578:	0007b423          	sd	zero,8(a5)
         task[i]->priority = 
             rand() % (PRIORITY_MAX - PRIORITY_MIN + 1) + PRIORITY_MIN;
    8020057c:	490010ef          	jal	80201a0c <rand>
    80200580:	00050793          	mv	a5,a0
    80200584:	00078713          	mv	a4,a5
    80200588:	00a00793          	li	a5,10
    8020058c:	02f767bb          	remw	a5,a4,a5
    80200590:	0007879b          	sext.w	a5,a5
    80200594:	0017879b          	addiw	a5,a5,1
    80200598:	0007869b          	sext.w	a3,a5
         task[i]->priority = 
    8020059c:	00005717          	auipc	a4,0x5
    802005a0:	a7c70713          	addi	a4,a4,-1412 # 80205018 <task>
    802005a4:	fec42783          	lw	a5,-20(s0)
    802005a8:	00379793          	slli	a5,a5,0x3
    802005ac:	00f707b3          	add	a5,a4,a5
    802005b0:	0007b783          	ld	a5,0(a5)
             rand() % (PRIORITY_MAX - PRIORITY_MIN + 1) + PRIORITY_MIN;
    802005b4:	00068713          	mv	a4,a3
         task[i]->priority = 
    802005b8:	00e7b823          	sd	a4,16(a5)
         task[i]->thread.ra = (uint64_t)__dummy;
    802005bc:	00005717          	auipc	a4,0x5
    802005c0:	a5c70713          	addi	a4,a4,-1444 # 80205018 <task>
    802005c4:	fec42783          	lw	a5,-20(s0)
    802005c8:	00379793          	slli	a5,a5,0x3
    802005cc:	00f707b3          	add	a5,a4,a5
    802005d0:	0007b783          	ld	a5,0(a5)
    802005d4:	00003717          	auipc	a4,0x3
    802005d8:	a4473703          	ld	a4,-1468(a4) # 80203018 <_GLOBAL_OFFSET_TABLE_+0x10>
    802005dc:	02e7b023          	sd	a4,32(a5)
         task[i]->thread.sp = (uint64_t)task[i] + PGSIZE;
    802005e0:	00005717          	auipc	a4,0x5
    802005e4:	a3870713          	addi	a4,a4,-1480 # 80205018 <task>
    802005e8:	fec42783          	lw	a5,-20(s0)
    802005ec:	00379793          	slli	a5,a5,0x3
    802005f0:	00f707b3          	add	a5,a4,a5
    802005f4:	0007b783          	ld	a5,0(a5)
    802005f8:	00078693          	mv	a3,a5
    802005fc:	00005717          	auipc	a4,0x5
    80200600:	a1c70713          	addi	a4,a4,-1508 # 80205018 <task>
    80200604:	fec42783          	lw	a5,-20(s0)
    80200608:	00379793          	slli	a5,a5,0x3
    8020060c:	00f707b3          	add	a5,a4,a5
    80200610:	0007b783          	ld	a5,0(a5)
    80200614:	00001737          	lui	a4,0x1
    80200618:	00e68733          	add	a4,a3,a4
    8020061c:	02e7b423          	sd	a4,40(a5)
     for (int i = 1; i < NR_TASKS; i++) {
    80200620:	fec42783          	lw	a5,-20(s0)
    80200624:	0017879b          	addiw	a5,a5,1
    80200628:	fef42623          	sw	a5,-20(s0)
    8020062c:	fec42783          	lw	a5,-20(s0)
    80200630:	0007871b          	sext.w	a4,a5
    80200634:	01f00793          	li	a5,31
    80200638:	eee7d6e3          	bge	a5,a4,80200524 <task_init+0xa8>
     }

    printk("...task_init done!\n");
    8020063c:	00002517          	auipc	a0,0x2
    80200640:	9dc50513          	addi	a0,a0,-1572 # 80202018 <_srodata+0x18>
    80200644:	304010ef          	jal	80201948 <printk>
}
    80200648:	00000013          	nop
    8020064c:	01813083          	ld	ra,24(sp)
    80200650:	01013403          	ld	s0,16(sp)
    80200654:	02010113          	addi	sp,sp,32
    80200658:	00008067          	ret

000000008020065c <dummy>:
int tasks_output_index = 0;
char expected_output[] = "2222222222111111133334222222222211111113";
#include "sbi.h"
#endif

void dummy() {
    8020065c:	fd010113          	addi	sp,sp,-48
    80200660:	02113423          	sd	ra,40(sp)
    80200664:	02813023          	sd	s0,32(sp)
    80200668:	03010413          	addi	s0,sp,48
    uint64_t MOD = 1000000007;
    8020066c:	3b9ad7b7          	lui	a5,0x3b9ad
    80200670:	a0778793          	addi	a5,a5,-1529 # 3b9aca07 <_skernel-0x448535f9>
    80200674:	fcf43c23          	sd	a5,-40(s0)
    uint64_t auto_inc_local_var = 0;
    80200678:	fe043423          	sd	zero,-24(s0)
    int last_counter = -1;
    8020067c:	fff00793          	li	a5,-1
    80200680:	fef42223          	sw	a5,-28(s0)
    while (1) {
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
    80200684:	fe442783          	lw	a5,-28(s0)
    80200688:	0007871b          	sext.w	a4,a5
    8020068c:	fff00793          	li	a5,-1
    80200690:	00f70e63          	beq	a4,a5,802006ac <dummy+0x50>
    80200694:	00005797          	auipc	a5,0x5
    80200698:	97c78793          	addi	a5,a5,-1668 # 80205010 <current>
    8020069c:	0007b783          	ld	a5,0(a5)
    802006a0:	0087b703          	ld	a4,8(a5)
    802006a4:	fe442783          	lw	a5,-28(s0)
    802006a8:	fcf70ee3          	beq	a4,a5,80200684 <dummy+0x28>
    802006ac:	00005797          	auipc	a5,0x5
    802006b0:	96478793          	addi	a5,a5,-1692 # 80205010 <current>
    802006b4:	0007b783          	ld	a5,0(a5)
    802006b8:	0087b783          	ld	a5,8(a5)
    802006bc:	fc0784e3          	beqz	a5,80200684 <dummy+0x28>
            if (current->counter == 1) {
    802006c0:	00005797          	auipc	a5,0x5
    802006c4:	95078793          	addi	a5,a5,-1712 # 80205010 <current>
    802006c8:	0007b783          	ld	a5,0(a5)
    802006cc:	0087b703          	ld	a4,8(a5)
    802006d0:	00100793          	li	a5,1
    802006d4:	00f71e63          	bne	a4,a5,802006f0 <dummy+0x94>
                --(current->counter);   // forced the counter to be zero if this thread is going to be scheduled
    802006d8:	00005797          	auipc	a5,0x5
    802006dc:	93878793          	addi	a5,a5,-1736 # 80205010 <current>
    802006e0:	0007b783          	ld	a5,0(a5)
    802006e4:	0087b703          	ld	a4,8(a5)
    802006e8:	fff70713          	addi	a4,a4,-1 # fff <_skernel-0x801ff001>
    802006ec:	00e7b423          	sd	a4,8(a5)
            }                           // in case that the new counter is also 1, leading the information not printed.
            last_counter = current->counter;
    802006f0:	00005797          	auipc	a5,0x5
    802006f4:	92078793          	addi	a5,a5,-1760 # 80205010 <current>
    802006f8:	0007b783          	ld	a5,0(a5)
    802006fc:	0087b783          	ld	a5,8(a5)
    80200700:	fef42223          	sw	a5,-28(s0)
            auto_inc_local_var = (auto_inc_local_var + 1) % MOD;
    80200704:	fe843783          	ld	a5,-24(s0)
    80200708:	00178713          	addi	a4,a5,1
    8020070c:	fd843783          	ld	a5,-40(s0)
    80200710:	02f777b3          	remu	a5,a4,a5
    80200714:	fef43423          	sd	a5,-24(s0)
            printk("[PID = %d] is running. auto_inc_local_var = %d\n", current->pid, auto_inc_local_var);
    80200718:	00005797          	auipc	a5,0x5
    8020071c:	8f878793          	addi	a5,a5,-1800 # 80205010 <current>
    80200720:	0007b783          	ld	a5,0(a5)
    80200724:	0187b783          	ld	a5,24(a5)
    80200728:	fe843603          	ld	a2,-24(s0)
    8020072c:	00078593          	mv	a1,a5
    80200730:	00002517          	auipc	a0,0x2
    80200734:	90050513          	addi	a0,a0,-1792 # 80202030 <_srodata+0x30>
    80200738:	210010ef          	jal	80201948 <printk>
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
    8020073c:	f49ff06f          	j	80200684 <dummy+0x28>

0000000080200740 <sbi_ecall>:
    uint64_t arg1,
    uint64_t arg2,
    uint64_t arg3,
    uint64_t arg4,
    uint64_t arg5
) {
    80200740:	f9010113          	addi	sp,sp,-112
    80200744:	06813423          	sd	s0,104(sp)
    80200748:	07010413          	addi	s0,sp,112
    8020074c:	fca43423          	sd	a0,-56(s0)
    80200750:	fcb43023          	sd	a1,-64(s0)
    80200754:	fac43c23          	sd	a2,-72(s0)
    80200758:	fad43823          	sd	a3,-80(s0)
    8020075c:	fae43423          	sd	a4,-88(s0)
    80200760:	faf43023          	sd	a5,-96(s0)
    80200764:	f9043c23          	sd	a6,-104(s0)
    80200768:	f9143823          	sd	a7,-112(s0)
    register uint64_t a0 asm("a0") = arg0;
    8020076c:	fb843503          	ld	a0,-72(s0)
    register uint64_t a1 asm("a1") = arg1;
    80200770:	fb043583          	ld	a1,-80(s0)
    register uint64_t a2 asm("a2") = arg2;
    80200774:	fa843603          	ld	a2,-88(s0)
    register uint64_t a3 asm("a3") = arg3;
    80200778:	fa043683          	ld	a3,-96(s0)
    register uint64_t a4 asm("a4") = arg4;
    8020077c:	f9843703          	ld	a4,-104(s0)
    register uint64_t a5 asm("a5") = arg5;
    80200780:	f9043783          	ld	a5,-112(s0)
    register uint64_t a6 asm("a6") = fid;
    80200784:	fc043803          	ld	a6,-64(s0)
    register uint64_t a7 asm("a7") = eid;
    80200788:	fc843883          	ld	a7,-56(s0)

    asm volatile (
    8020078c:	00000073          	ecall
        : "r"(a2), "r"(a3), "r"(a4), "r"(a5),
          "r"(a6), "r"(a7)
        : "memory"
    );

    struct sbiret ret = {
    80200790:	00050793          	mv	a5,a0
    80200794:	fcf43823          	sd	a5,-48(s0)
    80200798:	00058793          	mv	a5,a1
    8020079c:	fcf43c23          	sd	a5,-40(s0)
        .error = a0,
        .value = a1
    };

    return ret;
    802007a0:	fd043783          	ld	a5,-48(s0)
    802007a4:	fef43023          	sd	a5,-32(s0)
    802007a8:	fd843783          	ld	a5,-40(s0)
    802007ac:	fef43423          	sd	a5,-24(s0)
    802007b0:	fe043703          	ld	a4,-32(s0)
    802007b4:	fe843783          	ld	a5,-24(s0)
    802007b8:	00070313          	mv	t1,a4
    802007bc:	00078393          	mv	t2,a5
    802007c0:	00030713          	mv	a4,t1
    802007c4:	00038793          	mv	a5,t2
}
    802007c8:	00070513          	mv	a0,a4
    802007cc:	00078593          	mv	a1,a5
    802007d0:	06813403          	ld	s0,104(sp)
    802007d4:	07010113          	addi	sp,sp,112
    802007d8:	00008067          	ret

00000000802007dc <sbi_debug_console_write_byte>:

struct sbiret sbi_debug_console_write_byte(uint8_t byte) {
    802007dc:	fc010113          	addi	sp,sp,-64
    802007e0:	02113c23          	sd	ra,56(sp)
    802007e4:	02813823          	sd	s0,48(sp)
    802007e8:	03213423          	sd	s2,40(sp)
    802007ec:	03313023          	sd	s3,32(sp)
    802007f0:	04010413          	addi	s0,sp,64
    802007f4:	00050793          	mv	a5,a0
    802007f8:	fcf407a3          	sb	a5,-49(s0)
    return sbi_ecall(
    802007fc:	fcf44603          	lbu	a2,-49(s0)
    80200800:	00000893          	li	a7,0
    80200804:	00000813          	li	a6,0
    80200808:	00000793          	li	a5,0
    8020080c:	00000713          	li	a4,0
    80200810:	00000693          	li	a3,0
    80200814:	00200593          	li	a1,2
    80200818:	44424537          	lui	a0,0x44424
    8020081c:	34e50513          	addi	a0,a0,846 # 4442434e <_skernel-0x3bddbcb2>
    80200820:	f21ff0ef          	jal	80200740 <sbi_ecall>
    80200824:	00050713          	mv	a4,a0
    80200828:	00058793          	mv	a5,a1
    8020082c:	fce43823          	sd	a4,-48(s0)
    80200830:	fcf43c23          	sd	a5,-40(s0)
    80200834:	fd043703          	ld	a4,-48(s0)
    80200838:	fd843783          	ld	a5,-40(s0)
    8020083c:	00070913          	mv	s2,a4
    80200840:	00078993          	mv	s3,a5
    80200844:	00090713          	mv	a4,s2
    80200848:	00098793          	mv	a5,s3
        0x4442434E,   // Debug Console Extension
        0x2,          // Write Byte
        byte,
        0, 0, 0, 0, 0
    );
}
    8020084c:	00070513          	mv	a0,a4
    80200850:	00078593          	mv	a1,a5
    80200854:	03813083          	ld	ra,56(sp)
    80200858:	03013403          	ld	s0,48(sp)
    8020085c:	02813903          	ld	s2,40(sp)
    80200860:	02013983          	ld	s3,32(sp)
    80200864:	04010113          	addi	sp,sp,64
    80200868:	00008067          	ret

000000008020086c <sbi_system_reset>:

struct sbiret sbi_system_reset(
    uint32_t reset_type,
    uint32_t reset_reason
) {
    8020086c:	fc010113          	addi	sp,sp,-64
    80200870:	02113c23          	sd	ra,56(sp)
    80200874:	02813823          	sd	s0,48(sp)
    80200878:	03213423          	sd	s2,40(sp)
    8020087c:	03313023          	sd	s3,32(sp)
    80200880:	04010413          	addi	s0,sp,64
    80200884:	00050793          	mv	a5,a0
    80200888:	00058713          	mv	a4,a1
    8020088c:	fcf42623          	sw	a5,-52(s0)
    80200890:	00070793          	mv	a5,a4
    80200894:	fcf42423          	sw	a5,-56(s0)
    return sbi_ecall(
    80200898:	fcc46603          	lwu	a2,-52(s0)
    8020089c:	fc846683          	lwu	a3,-56(s0)
    802008a0:	00000893          	li	a7,0
    802008a4:	00000813          	li	a6,0
    802008a8:	00000793          	li	a5,0
    802008ac:	00000713          	li	a4,0
    802008b0:	00000593          	li	a1,0
    802008b4:	53525537          	lui	a0,0x53525
    802008b8:	35450513          	addi	a0,a0,852 # 53525354 <_skernel-0x2ccdacac>
    802008bc:	e85ff0ef          	jal	80200740 <sbi_ecall>
    802008c0:	00050713          	mv	a4,a0
    802008c4:	00058793          	mv	a5,a1
    802008c8:	fce43823          	sd	a4,-48(s0)
    802008cc:	fcf43c23          	sd	a5,-40(s0)
    802008d0:	fd043703          	ld	a4,-48(s0)
    802008d4:	fd843783          	ld	a5,-40(s0)
    802008d8:	00070913          	mv	s2,a4
    802008dc:	00078993          	mv	s3,a5
    802008e0:	00090713          	mv	a4,s2
    802008e4:	00098793          	mv	a5,s3
        0x0,          // System Reset function
        reset_type,
        reset_reason,
        0, 0, 0, 0
    );
}
    802008e8:	00070513          	mv	a0,a4
    802008ec:	00078593          	mv	a1,a5
    802008f0:	03813083          	ld	ra,56(sp)
    802008f4:	03013403          	ld	s0,48(sp)
    802008f8:	02813903          	ld	s2,40(sp)
    802008fc:	02013983          	ld	s3,32(sp)
    80200900:	04010113          	addi	sp,sp,64
    80200904:	00008067          	ret

0000000080200908 <sbi_set_timer>:

struct sbiret sbi_set_timer(uint64_t stime_value) {
    80200908:	fc010113          	addi	sp,sp,-64
    8020090c:	02113c23          	sd	ra,56(sp)
    80200910:	02813823          	sd	s0,48(sp)
    80200914:	03213423          	sd	s2,40(sp)
    80200918:	03313023          	sd	s3,32(sp)
    8020091c:	04010413          	addi	s0,sp,64
    80200920:	fca43423          	sd	a0,-56(s0)
    return sbi_ecall(
    80200924:	00000893          	li	a7,0
    80200928:	00000813          	li	a6,0
    8020092c:	00000793          	li	a5,0
    80200930:	00000713          	li	a4,0
    80200934:	00000693          	li	a3,0
    80200938:	fc843603          	ld	a2,-56(s0)
    8020093c:	00000593          	li	a1,0
    80200940:	54495537          	lui	a0,0x54495
    80200944:	d4550513          	addi	a0,a0,-699 # 54494d45 <_skernel-0x2bd6b2bb>
    80200948:	df9ff0ef          	jal	80200740 <sbi_ecall>
    8020094c:	00050713          	mv	a4,a0
    80200950:	00058793          	mv	a5,a1
    80200954:	fce43823          	sd	a4,-48(s0)
    80200958:	fcf43c23          	sd	a5,-40(s0)
    8020095c:	fd043703          	ld	a4,-48(s0)
    80200960:	fd843783          	ld	a5,-40(s0)
    80200964:	00070913          	mv	s2,a4
    80200968:	00078993          	mv	s3,a5
    8020096c:	00090713          	mv	a4,s2
    80200970:	00098793          	mv	a5,s3
        0x54494D45,
        0,
        stime_value,
        0, 0, 0, 0, 0
        );
}
    80200974:	00070513          	mv	a0,a4
    80200978:	00078593          	mv	a1,a5
    8020097c:	03813083          	ld	ra,56(sp)
    80200980:	03013403          	ld	s0,48(sp)
    80200984:	02813903          	ld	s2,40(sp)
    80200988:	02013983          	ld	s3,32(sp)
    8020098c:	04010113          	addi	sp,sp,64
    80200990:	00008067          	ret

0000000080200994 <trap_handler>:
#include "stdint.h"
#include "printk.h"

void clock_set_next_event(void);

void trap_handler(uint64_t scause, uint64_t sepc) {
    80200994:	fd010113          	addi	sp,sp,-48
    80200998:	02113423          	sd	ra,40(sp)
    8020099c:	02813023          	sd	s0,32(sp)
    802009a0:	03010413          	addi	s0,sp,48
    802009a4:	fca43c23          	sd	a0,-40(s0)
    802009a8:	fcb43823          	sd	a1,-48(s0)
    uint64_t is_interrupt = scause >> 63;
    802009ac:	fd843783          	ld	a5,-40(s0)
    802009b0:	03f7d793          	srli	a5,a5,0x3f
    802009b4:	fef43423          	sd	a5,-24(s0)
    uint64_t cause = scause & 0x7fffffffffffffffUL;
    802009b8:	fd843703          	ld	a4,-40(s0)
    802009bc:	fff00793          	li	a5,-1
    802009c0:	0017d793          	srli	a5,a5,0x1
    802009c4:	00f777b3          	and	a5,a4,a5
    802009c8:	fef43023          	sd	a5,-32(s0)
   
    if (is_interrupt && cause == 5) {
    802009cc:	fe843783          	ld	a5,-24(s0)
    802009d0:	02078263          	beqz	a5,802009f4 <trap_handler+0x60>
    802009d4:	fe043703          	ld	a4,-32(s0)
    802009d8:	00500793          	li	a5,5
    802009dc:	00f71c63          	bne	a4,a5,802009f4 <trap_handler+0x60>
      printk("[S] Supervisor Mode Timer Interrupt\n");
    802009e0:	00001517          	auipc	a0,0x1
    802009e4:	68050513          	addi	a0,a0,1664 # 80202060 <_srodata+0x60>
    802009e8:	761000ef          	jal	80201948 <printk>

      clock_set_next_event();
    802009ec:	841ff0ef          	jal	8020022c <clock_set_next_event>
    802009f0:	01c0006f          	j	80200a0c <trap_handler+0x78>
    } else {


     printk("Unexpected trap: scause = %lx, spec = %lx\n",
    802009f4:	fd043603          	ld	a2,-48(s0)
    802009f8:	fd843583          	ld	a1,-40(s0)
    802009fc:	00001517          	auipc	a0,0x1
    80200a00:	68c50513          	addi	a0,a0,1676 # 80202088 <_srodata+0x88>
    80200a04:	745000ef          	jal	80201948 <printk>
            scause, sepc);
    }
}
    80200a08:	00000013          	nop
    80200a0c:	00000013          	nop
    80200a10:	02813083          	ld	ra,40(sp)
    80200a14:	02013403          	ld	s0,32(sp)
    80200a18:	03010113          	addi	sp,sp,48
    80200a1c:	00008067          	ret

0000000080200a20 <start_kernel>:
#include "printk.h"

extern void test();

int start_kernel() {
    80200a20:	ff010113          	addi	sp,sp,-16
    80200a24:	00113423          	sd	ra,8(sp)
    80200a28:	00813023          	sd	s0,0(sp)
    80200a2c:	01010413          	addi	s0,sp,16
    printk("2024");
    80200a30:	00001517          	auipc	a0,0x1
    80200a34:	68850513          	addi	a0,a0,1672 # 802020b8 <_srodata+0xb8>
    80200a38:	711000ef          	jal	80201948 <printk>
    printk(" ZJU Operating System\n");
    80200a3c:	00001517          	auipc	a0,0x1
    80200a40:	68450513          	addi	a0,a0,1668 # 802020c0 <_srodata+0xc0>
    80200a44:	705000ef          	jal	80201948 <printk>

    test();
    80200a48:	01c000ef          	jal	80200a64 <test>
    return 0;
    80200a4c:	00000793          	li	a5,0
}
    80200a50:	00078513          	mv	a0,a5
    80200a54:	00813083          	ld	ra,8(sp)
    80200a58:	00013403          	ld	s0,0(sp)
    80200a5c:	01010113          	addi	sp,sp,16
    80200a60:	00008067          	ret

0000000080200a64 <test>:
#include "sbi.h"

#include "printk.h"

void test() {
    80200a64:	fe010113          	addi	sp,sp,-32
    80200a68:	00113c23          	sd	ra,24(sp)
    80200a6c:	00813823          	sd	s0,16(sp)
    80200a70:	02010413          	addi	s0,sp,32
    int i = 0;
    80200a74:	fe042623          	sw	zero,-20(s0)
    while (1) {
        if ((++i) % 100000000 == 0) {
    80200a78:	fec42783          	lw	a5,-20(s0)
    80200a7c:	0017879b          	addiw	a5,a5,1
    80200a80:	fef42623          	sw	a5,-20(s0)
    80200a84:	fec42783          	lw	a5,-20(s0)
    80200a88:	00078713          	mv	a4,a5
    80200a8c:	05f5e7b7          	lui	a5,0x5f5e
    80200a90:	1007879b          	addiw	a5,a5,256 # 5f5e100 <_skernel-0x7a2a1f00>
    80200a94:	02f767bb          	remw	a5,a4,a5
    80200a98:	0007879b          	sext.w	a5,a5
    80200a9c:	fc079ee3          	bnez	a5,80200a78 <test+0x14>
            printk("kernel is running!\n");
    80200aa0:	00001517          	auipc	a0,0x1
    80200aa4:	63850513          	addi	a0,a0,1592 # 802020d8 <_srodata+0xd8>
    80200aa8:	6a1000ef          	jal	80201948 <printk>
            i = 0;
    80200aac:	fe042623          	sw	zero,-20(s0)
        if ((++i) % 100000000 == 0) {
    80200ab0:	fc9ff06f          	j	80200a78 <test+0x14>

0000000080200ab4 <putc>:
// credit: 45gfg9 <45gfg9@45gfg9.net>

#include "printk.h"
#include "sbi.h"

int putc(int c) {
    80200ab4:	fe010113          	addi	sp,sp,-32
    80200ab8:	00113c23          	sd	ra,24(sp)
    80200abc:	00813823          	sd	s0,16(sp)
    80200ac0:	02010413          	addi	s0,sp,32
    80200ac4:	00050793          	mv	a5,a0
    80200ac8:	fef42623          	sw	a5,-20(s0)
    sbi_debug_console_write_byte(c);
    80200acc:	fec42783          	lw	a5,-20(s0)
    80200ad0:	0ff7f793          	zext.b	a5,a5
    80200ad4:	00078513          	mv	a0,a5
    80200ad8:	d05ff0ef          	jal	802007dc <sbi_debug_console_write_byte>
    return (char)c;
    80200adc:	fec42783          	lw	a5,-20(s0)
    80200ae0:	0ff7f793          	zext.b	a5,a5
    80200ae4:	0007879b          	sext.w	a5,a5
}
    80200ae8:	00078513          	mv	a0,a5
    80200aec:	01813083          	ld	ra,24(sp)
    80200af0:	01013403          	ld	s0,16(sp)
    80200af4:	02010113          	addi	sp,sp,32
    80200af8:	00008067          	ret

0000000080200afc <isspace>:
    bool sign;
    int width;
    int prec;
};

int isspace(int c) {
    80200afc:	fe010113          	addi	sp,sp,-32
    80200b00:	00813c23          	sd	s0,24(sp)
    80200b04:	02010413          	addi	s0,sp,32
    80200b08:	00050793          	mv	a5,a0
    80200b0c:	fef42623          	sw	a5,-20(s0)
    return c == ' ' || (c >= '\t' && c <= '\r');
    80200b10:	fec42783          	lw	a5,-20(s0)
    80200b14:	0007871b          	sext.w	a4,a5
    80200b18:	02000793          	li	a5,32
    80200b1c:	02f70263          	beq	a4,a5,80200b40 <isspace+0x44>
    80200b20:	fec42783          	lw	a5,-20(s0)
    80200b24:	0007871b          	sext.w	a4,a5
    80200b28:	00800793          	li	a5,8
    80200b2c:	00e7de63          	bge	a5,a4,80200b48 <isspace+0x4c>
    80200b30:	fec42783          	lw	a5,-20(s0)
    80200b34:	0007871b          	sext.w	a4,a5
    80200b38:	00d00793          	li	a5,13
    80200b3c:	00e7c663          	blt	a5,a4,80200b48 <isspace+0x4c>
    80200b40:	00100793          	li	a5,1
    80200b44:	0080006f          	j	80200b4c <isspace+0x50>
    80200b48:	00000793          	li	a5,0
}
    80200b4c:	00078513          	mv	a0,a5
    80200b50:	01813403          	ld	s0,24(sp)
    80200b54:	02010113          	addi	sp,sp,32
    80200b58:	00008067          	ret

0000000080200b5c <strtol>:

long strtol(const char *restrict nptr, char **restrict endptr, int base) {
    80200b5c:	fb010113          	addi	sp,sp,-80
    80200b60:	04113423          	sd	ra,72(sp)
    80200b64:	04813023          	sd	s0,64(sp)
    80200b68:	05010413          	addi	s0,sp,80
    80200b6c:	fca43423          	sd	a0,-56(s0)
    80200b70:	fcb43023          	sd	a1,-64(s0)
    80200b74:	00060793          	mv	a5,a2
    80200b78:	faf42e23          	sw	a5,-68(s0)
    long ret = 0;
    80200b7c:	fe043423          	sd	zero,-24(s0)
    bool neg = false;
    80200b80:	fe0403a3          	sb	zero,-25(s0)
    const char *p = nptr;
    80200b84:	fc843783          	ld	a5,-56(s0)
    80200b88:	fcf43c23          	sd	a5,-40(s0)

    while (isspace(*p)) {
    80200b8c:	0100006f          	j	80200b9c <strtol+0x40>
        p++;
    80200b90:	fd843783          	ld	a5,-40(s0)
    80200b94:	00178793          	addi	a5,a5,1
    80200b98:	fcf43c23          	sd	a5,-40(s0)
    while (isspace(*p)) {
    80200b9c:	fd843783          	ld	a5,-40(s0)
    80200ba0:	0007c783          	lbu	a5,0(a5)
    80200ba4:	0007879b          	sext.w	a5,a5
    80200ba8:	00078513          	mv	a0,a5
    80200bac:	f51ff0ef          	jal	80200afc <isspace>
    80200bb0:	00050793          	mv	a5,a0
    80200bb4:	fc079ee3          	bnez	a5,80200b90 <strtol+0x34>
    }

    if (*p == '-') {
    80200bb8:	fd843783          	ld	a5,-40(s0)
    80200bbc:	0007c783          	lbu	a5,0(a5)
    80200bc0:	00078713          	mv	a4,a5
    80200bc4:	02d00793          	li	a5,45
    80200bc8:	00f71e63          	bne	a4,a5,80200be4 <strtol+0x88>
        neg = true;
    80200bcc:	00100793          	li	a5,1
    80200bd0:	fef403a3          	sb	a5,-25(s0)
        p++;
    80200bd4:	fd843783          	ld	a5,-40(s0)
    80200bd8:	00178793          	addi	a5,a5,1
    80200bdc:	fcf43c23          	sd	a5,-40(s0)
    80200be0:	0240006f          	j	80200c04 <strtol+0xa8>
    } else if (*p == '+') {
    80200be4:	fd843783          	ld	a5,-40(s0)
    80200be8:	0007c783          	lbu	a5,0(a5)
    80200bec:	00078713          	mv	a4,a5
    80200bf0:	02b00793          	li	a5,43
    80200bf4:	00f71863          	bne	a4,a5,80200c04 <strtol+0xa8>
        p++;
    80200bf8:	fd843783          	ld	a5,-40(s0)
    80200bfc:	00178793          	addi	a5,a5,1
    80200c00:	fcf43c23          	sd	a5,-40(s0)
    }

    if (base == 0) {
    80200c04:	fbc42783          	lw	a5,-68(s0)
    80200c08:	0007879b          	sext.w	a5,a5
    80200c0c:	06079c63          	bnez	a5,80200c84 <strtol+0x128>
        if (*p == '0') {
    80200c10:	fd843783          	ld	a5,-40(s0)
    80200c14:	0007c783          	lbu	a5,0(a5)
    80200c18:	00078713          	mv	a4,a5
    80200c1c:	03000793          	li	a5,48
    80200c20:	04f71e63          	bne	a4,a5,80200c7c <strtol+0x120>
            p++;
    80200c24:	fd843783          	ld	a5,-40(s0)
    80200c28:	00178793          	addi	a5,a5,1
    80200c2c:	fcf43c23          	sd	a5,-40(s0)
            if (*p == 'x' || *p == 'X') {
    80200c30:	fd843783          	ld	a5,-40(s0)
    80200c34:	0007c783          	lbu	a5,0(a5)
    80200c38:	00078713          	mv	a4,a5
    80200c3c:	07800793          	li	a5,120
    80200c40:	00f70c63          	beq	a4,a5,80200c58 <strtol+0xfc>
    80200c44:	fd843783          	ld	a5,-40(s0)
    80200c48:	0007c783          	lbu	a5,0(a5)
    80200c4c:	00078713          	mv	a4,a5
    80200c50:	05800793          	li	a5,88
    80200c54:	00f71e63          	bne	a4,a5,80200c70 <strtol+0x114>
                base = 16;
    80200c58:	01000793          	li	a5,16
    80200c5c:	faf42e23          	sw	a5,-68(s0)
                p++;
    80200c60:	fd843783          	ld	a5,-40(s0)
    80200c64:	00178793          	addi	a5,a5,1
    80200c68:	fcf43c23          	sd	a5,-40(s0)
    80200c6c:	0180006f          	j	80200c84 <strtol+0x128>
            } else {
                base = 8;
    80200c70:	00800793          	li	a5,8
    80200c74:	faf42e23          	sw	a5,-68(s0)
    80200c78:	00c0006f          	j	80200c84 <strtol+0x128>
            }
        } else {
            base = 10;
    80200c7c:	00a00793          	li	a5,10
    80200c80:	faf42e23          	sw	a5,-68(s0)
        }
    }

    while (1) {
        int digit;
        if (*p >= '0' && *p <= '9') {
    80200c84:	fd843783          	ld	a5,-40(s0)
    80200c88:	0007c783          	lbu	a5,0(a5)
    80200c8c:	00078713          	mv	a4,a5
    80200c90:	02f00793          	li	a5,47
    80200c94:	02e7f863          	bgeu	a5,a4,80200cc4 <strtol+0x168>
    80200c98:	fd843783          	ld	a5,-40(s0)
    80200c9c:	0007c783          	lbu	a5,0(a5)
    80200ca0:	00078713          	mv	a4,a5
    80200ca4:	03900793          	li	a5,57
    80200ca8:	00e7ee63          	bltu	a5,a4,80200cc4 <strtol+0x168>
            digit = *p - '0';
    80200cac:	fd843783          	ld	a5,-40(s0)
    80200cb0:	0007c783          	lbu	a5,0(a5)
    80200cb4:	0007879b          	sext.w	a5,a5
    80200cb8:	fd07879b          	addiw	a5,a5,-48
    80200cbc:	fcf42a23          	sw	a5,-44(s0)
    80200cc0:	0800006f          	j	80200d40 <strtol+0x1e4>
        } else if (*p >= 'a' && *p <= 'z') {
    80200cc4:	fd843783          	ld	a5,-40(s0)
    80200cc8:	0007c783          	lbu	a5,0(a5)
    80200ccc:	00078713          	mv	a4,a5
    80200cd0:	06000793          	li	a5,96
    80200cd4:	02e7f863          	bgeu	a5,a4,80200d04 <strtol+0x1a8>
    80200cd8:	fd843783          	ld	a5,-40(s0)
    80200cdc:	0007c783          	lbu	a5,0(a5)
    80200ce0:	00078713          	mv	a4,a5
    80200ce4:	07a00793          	li	a5,122
    80200ce8:	00e7ee63          	bltu	a5,a4,80200d04 <strtol+0x1a8>
            digit = *p - ('a' - 10);
    80200cec:	fd843783          	ld	a5,-40(s0)
    80200cf0:	0007c783          	lbu	a5,0(a5)
    80200cf4:	0007879b          	sext.w	a5,a5
    80200cf8:	fa97879b          	addiw	a5,a5,-87
    80200cfc:	fcf42a23          	sw	a5,-44(s0)
    80200d00:	0400006f          	j	80200d40 <strtol+0x1e4>
        } else if (*p >= 'A' && *p <= 'Z') {
    80200d04:	fd843783          	ld	a5,-40(s0)
    80200d08:	0007c783          	lbu	a5,0(a5)
    80200d0c:	00078713          	mv	a4,a5
    80200d10:	04000793          	li	a5,64
    80200d14:	06e7f863          	bgeu	a5,a4,80200d84 <strtol+0x228>
    80200d18:	fd843783          	ld	a5,-40(s0)
    80200d1c:	0007c783          	lbu	a5,0(a5)
    80200d20:	00078713          	mv	a4,a5
    80200d24:	05a00793          	li	a5,90
    80200d28:	04e7ee63          	bltu	a5,a4,80200d84 <strtol+0x228>
            digit = *p - ('A' - 10);
    80200d2c:	fd843783          	ld	a5,-40(s0)
    80200d30:	0007c783          	lbu	a5,0(a5)
    80200d34:	0007879b          	sext.w	a5,a5
    80200d38:	fc97879b          	addiw	a5,a5,-55
    80200d3c:	fcf42a23          	sw	a5,-44(s0)
        } else {
            break;
        }

        if (digit >= base) {
    80200d40:	fd442783          	lw	a5,-44(s0)
    80200d44:	00078713          	mv	a4,a5
    80200d48:	fbc42783          	lw	a5,-68(s0)
    80200d4c:	0007071b          	sext.w	a4,a4
    80200d50:	0007879b          	sext.w	a5,a5
    80200d54:	02f75663          	bge	a4,a5,80200d80 <strtol+0x224>
            break;
        }

        ret = ret * base + digit;
    80200d58:	fbc42703          	lw	a4,-68(s0)
    80200d5c:	fe843783          	ld	a5,-24(s0)
    80200d60:	02f70733          	mul	a4,a4,a5
    80200d64:	fd442783          	lw	a5,-44(s0)
    80200d68:	00f707b3          	add	a5,a4,a5
    80200d6c:	fef43423          	sd	a5,-24(s0)
        p++;
    80200d70:	fd843783          	ld	a5,-40(s0)
    80200d74:	00178793          	addi	a5,a5,1
    80200d78:	fcf43c23          	sd	a5,-40(s0)
    while (1) {
    80200d7c:	f09ff06f          	j	80200c84 <strtol+0x128>
            break;
    80200d80:	00000013          	nop
    }

    if (endptr) {
    80200d84:	fc043783          	ld	a5,-64(s0)
    80200d88:	00078863          	beqz	a5,80200d98 <strtol+0x23c>
        *endptr = (char *)p;
    80200d8c:	fc043783          	ld	a5,-64(s0)
    80200d90:	fd843703          	ld	a4,-40(s0)
    80200d94:	00e7b023          	sd	a4,0(a5)
    }

    return neg ? -ret : ret;
    80200d98:	fe744783          	lbu	a5,-25(s0)
    80200d9c:	0ff7f793          	zext.b	a5,a5
    80200da0:	00078863          	beqz	a5,80200db0 <strtol+0x254>
    80200da4:	fe843783          	ld	a5,-24(s0)
    80200da8:	40f007b3          	neg	a5,a5
    80200dac:	0080006f          	j	80200db4 <strtol+0x258>
    80200db0:	fe843783          	ld	a5,-24(s0)
}
    80200db4:	00078513          	mv	a0,a5
    80200db8:	04813083          	ld	ra,72(sp)
    80200dbc:	04013403          	ld	s0,64(sp)
    80200dc0:	05010113          	addi	sp,sp,80
    80200dc4:	00008067          	ret

0000000080200dc8 <puts_wo_nl>:

// puts without newline
static int puts_wo_nl(int (*putch)(int), const char *s) {
    80200dc8:	fd010113          	addi	sp,sp,-48
    80200dcc:	02113423          	sd	ra,40(sp)
    80200dd0:	02813023          	sd	s0,32(sp)
    80200dd4:	03010413          	addi	s0,sp,48
    80200dd8:	fca43c23          	sd	a0,-40(s0)
    80200ddc:	fcb43823          	sd	a1,-48(s0)
    if (!s) {
    80200de0:	fd043783          	ld	a5,-48(s0)
    80200de4:	00079863          	bnez	a5,80200df4 <puts_wo_nl+0x2c>
        s = "(null)";
    80200de8:	00001797          	auipc	a5,0x1
    80200dec:	30878793          	addi	a5,a5,776 # 802020f0 <_srodata+0xf0>
    80200df0:	fcf43823          	sd	a5,-48(s0)
    }
    const char *p = s;
    80200df4:	fd043783          	ld	a5,-48(s0)
    80200df8:	fef43423          	sd	a5,-24(s0)
    while (*p) {
    80200dfc:	0240006f          	j	80200e20 <puts_wo_nl+0x58>
        putch(*p++);
    80200e00:	fe843783          	ld	a5,-24(s0)
    80200e04:	00178713          	addi	a4,a5,1
    80200e08:	fee43423          	sd	a4,-24(s0)
    80200e0c:	0007c783          	lbu	a5,0(a5)
    80200e10:	0007871b          	sext.w	a4,a5
    80200e14:	fd843783          	ld	a5,-40(s0)
    80200e18:	00070513          	mv	a0,a4
    80200e1c:	000780e7          	jalr	a5
    while (*p) {
    80200e20:	fe843783          	ld	a5,-24(s0)
    80200e24:	0007c783          	lbu	a5,0(a5)
    80200e28:	fc079ce3          	bnez	a5,80200e00 <puts_wo_nl+0x38>
    }
    return p - s;
    80200e2c:	fe843703          	ld	a4,-24(s0)
    80200e30:	fd043783          	ld	a5,-48(s0)
    80200e34:	40f707b3          	sub	a5,a4,a5
    80200e38:	0007879b          	sext.w	a5,a5
}
    80200e3c:	00078513          	mv	a0,a5
    80200e40:	02813083          	ld	ra,40(sp)
    80200e44:	02013403          	ld	s0,32(sp)
    80200e48:	03010113          	addi	sp,sp,48
    80200e4c:	00008067          	ret

0000000080200e50 <print_dec_int>:

static int print_dec_int(int (*putch)(int), unsigned long num, bool is_signed, struct fmt_flags *flags) {
    80200e50:	f9010113          	addi	sp,sp,-112
    80200e54:	06113423          	sd	ra,104(sp)
    80200e58:	06813023          	sd	s0,96(sp)
    80200e5c:	07010413          	addi	s0,sp,112
    80200e60:	faa43423          	sd	a0,-88(s0)
    80200e64:	fab43023          	sd	a1,-96(s0)
    80200e68:	00060793          	mv	a5,a2
    80200e6c:	f8d43823          	sd	a3,-112(s0)
    80200e70:	f8f40fa3          	sb	a5,-97(s0)
    if (is_signed && num == 0x8000000000000000UL) {
    80200e74:	f9f44783          	lbu	a5,-97(s0)
    80200e78:	0ff7f793          	zext.b	a5,a5
    80200e7c:	02078663          	beqz	a5,80200ea8 <print_dec_int+0x58>
    80200e80:	fa043703          	ld	a4,-96(s0)
    80200e84:	fff00793          	li	a5,-1
    80200e88:	03f79793          	slli	a5,a5,0x3f
    80200e8c:	00f71e63          	bne	a4,a5,80200ea8 <print_dec_int+0x58>
        // special case for 0x8000000000000000
        return puts_wo_nl(putch, "-9223372036854775808");
    80200e90:	00001597          	auipc	a1,0x1
    80200e94:	26858593          	addi	a1,a1,616 # 802020f8 <_srodata+0xf8>
    80200e98:	fa843503          	ld	a0,-88(s0)
    80200e9c:	f2dff0ef          	jal	80200dc8 <puts_wo_nl>
    80200ea0:	00050793          	mv	a5,a0
    80200ea4:	2a00006f          	j	80201144 <print_dec_int+0x2f4>
    }

    if (flags->prec == 0 && num == 0) {
    80200ea8:	f9043783          	ld	a5,-112(s0)
    80200eac:	00c7a783          	lw	a5,12(a5)
    80200eb0:	00079a63          	bnez	a5,80200ec4 <print_dec_int+0x74>
    80200eb4:	fa043783          	ld	a5,-96(s0)
    80200eb8:	00079663          	bnez	a5,80200ec4 <print_dec_int+0x74>
        return 0;
    80200ebc:	00000793          	li	a5,0
    80200ec0:	2840006f          	j	80201144 <print_dec_int+0x2f4>
    }

    bool neg = false;
    80200ec4:	fe0407a3          	sb	zero,-17(s0)

    if (is_signed && (long)num < 0) {
    80200ec8:	f9f44783          	lbu	a5,-97(s0)
    80200ecc:	0ff7f793          	zext.b	a5,a5
    80200ed0:	02078063          	beqz	a5,80200ef0 <print_dec_int+0xa0>
    80200ed4:	fa043783          	ld	a5,-96(s0)
    80200ed8:	0007dc63          	bgez	a5,80200ef0 <print_dec_int+0xa0>
        neg = true;
    80200edc:	00100793          	li	a5,1
    80200ee0:	fef407a3          	sb	a5,-17(s0)
        num = -num;
    80200ee4:	fa043783          	ld	a5,-96(s0)
    80200ee8:	40f007b3          	neg	a5,a5
    80200eec:	faf43023          	sd	a5,-96(s0)
    }

    char buf[20];
    int decdigits = 0;
    80200ef0:	fe042423          	sw	zero,-24(s0)

    bool has_sign_char = is_signed && (neg || flags->sign || flags->spaceflag);
    80200ef4:	f9f44783          	lbu	a5,-97(s0)
    80200ef8:	0ff7f793          	zext.b	a5,a5
    80200efc:	02078863          	beqz	a5,80200f2c <print_dec_int+0xdc>
    80200f00:	fef44783          	lbu	a5,-17(s0)
    80200f04:	0ff7f793          	zext.b	a5,a5
    80200f08:	00079e63          	bnez	a5,80200f24 <print_dec_int+0xd4>
    80200f0c:	f9043783          	ld	a5,-112(s0)
    80200f10:	0057c783          	lbu	a5,5(a5)
    80200f14:	00079863          	bnez	a5,80200f24 <print_dec_int+0xd4>
    80200f18:	f9043783          	ld	a5,-112(s0)
    80200f1c:	0047c783          	lbu	a5,4(a5)
    80200f20:	00078663          	beqz	a5,80200f2c <print_dec_int+0xdc>
    80200f24:	00100793          	li	a5,1
    80200f28:	0080006f          	j	80200f30 <print_dec_int+0xe0>
    80200f2c:	00000793          	li	a5,0
    80200f30:	fcf40ba3          	sb	a5,-41(s0)
    80200f34:	fd744783          	lbu	a5,-41(s0)
    80200f38:	0017f793          	andi	a5,a5,1
    80200f3c:	fcf40ba3          	sb	a5,-41(s0)

    do {
        buf[decdigits++] = num % 10 + '0';
    80200f40:	fa043703          	ld	a4,-96(s0)
    80200f44:	00a00793          	li	a5,10
    80200f48:	02f777b3          	remu	a5,a4,a5
    80200f4c:	0ff7f713          	zext.b	a4,a5
    80200f50:	fe842783          	lw	a5,-24(s0)
    80200f54:	0017869b          	addiw	a3,a5,1
    80200f58:	fed42423          	sw	a3,-24(s0)
    80200f5c:	0307071b          	addiw	a4,a4,48
    80200f60:	0ff77713          	zext.b	a4,a4
    80200f64:	ff078793          	addi	a5,a5,-16
    80200f68:	008787b3          	add	a5,a5,s0
    80200f6c:	fce78423          	sb	a4,-56(a5)
        num /= 10;
    80200f70:	fa043703          	ld	a4,-96(s0)
    80200f74:	00a00793          	li	a5,10
    80200f78:	02f757b3          	divu	a5,a4,a5
    80200f7c:	faf43023          	sd	a5,-96(s0)
    } while (num);
    80200f80:	fa043783          	ld	a5,-96(s0)
    80200f84:	fa079ee3          	bnez	a5,80200f40 <print_dec_int+0xf0>

    if (flags->prec == -1 && flags->zeroflag) {
    80200f88:	f9043783          	ld	a5,-112(s0)
    80200f8c:	00c7a783          	lw	a5,12(a5)
    80200f90:	00078713          	mv	a4,a5
    80200f94:	fff00793          	li	a5,-1
    80200f98:	02f71063          	bne	a4,a5,80200fb8 <print_dec_int+0x168>
    80200f9c:	f9043783          	ld	a5,-112(s0)
    80200fa0:	0037c783          	lbu	a5,3(a5)
    80200fa4:	00078a63          	beqz	a5,80200fb8 <print_dec_int+0x168>
        flags->prec = flags->width;
    80200fa8:	f9043783          	ld	a5,-112(s0)
    80200fac:	0087a703          	lw	a4,8(a5)
    80200fb0:	f9043783          	ld	a5,-112(s0)
    80200fb4:	00e7a623          	sw	a4,12(a5)
    }

    int written = 0;
    80200fb8:	fe042223          	sw	zero,-28(s0)

    for (int i = flags->width - __MAX(decdigits, flags->prec) - has_sign_char; i > 0; i--) {
    80200fbc:	f9043783          	ld	a5,-112(s0)
    80200fc0:	0087a703          	lw	a4,8(a5)
    80200fc4:	fe842783          	lw	a5,-24(s0)
    80200fc8:	fcf42823          	sw	a5,-48(s0)
    80200fcc:	f9043783          	ld	a5,-112(s0)
    80200fd0:	00c7a783          	lw	a5,12(a5)
    80200fd4:	fcf42623          	sw	a5,-52(s0)
    80200fd8:	fd042783          	lw	a5,-48(s0)
    80200fdc:	00078593          	mv	a1,a5
    80200fe0:	fcc42783          	lw	a5,-52(s0)
    80200fe4:	00078613          	mv	a2,a5
    80200fe8:	0006069b          	sext.w	a3,a2
    80200fec:	0005879b          	sext.w	a5,a1
    80200ff0:	00f6d463          	bge	a3,a5,80200ff8 <print_dec_int+0x1a8>
    80200ff4:	00058613          	mv	a2,a1
    80200ff8:	0006079b          	sext.w	a5,a2
    80200ffc:	40f707bb          	subw	a5,a4,a5
    80201000:	0007871b          	sext.w	a4,a5
    80201004:	fd744783          	lbu	a5,-41(s0)
    80201008:	0007879b          	sext.w	a5,a5
    8020100c:	40f707bb          	subw	a5,a4,a5
    80201010:	fef42023          	sw	a5,-32(s0)
    80201014:	0280006f          	j	8020103c <print_dec_int+0x1ec>
        putch(' ');
    80201018:	fa843783          	ld	a5,-88(s0)
    8020101c:	02000513          	li	a0,32
    80201020:	000780e7          	jalr	a5
        ++written;
    80201024:	fe442783          	lw	a5,-28(s0)
    80201028:	0017879b          	addiw	a5,a5,1
    8020102c:	fef42223          	sw	a5,-28(s0)
    for (int i = flags->width - __MAX(decdigits, flags->prec) - has_sign_char; i > 0; i--) {
    80201030:	fe042783          	lw	a5,-32(s0)
    80201034:	fff7879b          	addiw	a5,a5,-1
    80201038:	fef42023          	sw	a5,-32(s0)
    8020103c:	fe042783          	lw	a5,-32(s0)
    80201040:	0007879b          	sext.w	a5,a5
    80201044:	fcf04ae3          	bgtz	a5,80201018 <print_dec_int+0x1c8>
    }

    if (has_sign_char) {
    80201048:	fd744783          	lbu	a5,-41(s0)
    8020104c:	0ff7f793          	zext.b	a5,a5
    80201050:	04078463          	beqz	a5,80201098 <print_dec_int+0x248>
        putch(neg ? '-' : flags->sign ? '+' : ' ');
    80201054:	fef44783          	lbu	a5,-17(s0)
    80201058:	0ff7f793          	zext.b	a5,a5
    8020105c:	00078663          	beqz	a5,80201068 <print_dec_int+0x218>
    80201060:	02d00793          	li	a5,45
    80201064:	01c0006f          	j	80201080 <print_dec_int+0x230>
    80201068:	f9043783          	ld	a5,-112(s0)
    8020106c:	0057c783          	lbu	a5,5(a5)
    80201070:	00078663          	beqz	a5,8020107c <print_dec_int+0x22c>
    80201074:	02b00793          	li	a5,43
    80201078:	0080006f          	j	80201080 <print_dec_int+0x230>
    8020107c:	02000793          	li	a5,32
    80201080:	fa843703          	ld	a4,-88(s0)
    80201084:	00078513          	mv	a0,a5
    80201088:	000700e7          	jalr	a4
        ++written;
    8020108c:	fe442783          	lw	a5,-28(s0)
    80201090:	0017879b          	addiw	a5,a5,1
    80201094:	fef42223          	sw	a5,-28(s0)
    }

    for (int i = decdigits; i < flags->prec - has_sign_char; i++) {
    80201098:	fe842783          	lw	a5,-24(s0)
    8020109c:	fcf42e23          	sw	a5,-36(s0)
    802010a0:	0280006f          	j	802010c8 <print_dec_int+0x278>
        putch('0');
    802010a4:	fa843783          	ld	a5,-88(s0)
    802010a8:	03000513          	li	a0,48
    802010ac:	000780e7          	jalr	a5
        ++written;
    802010b0:	fe442783          	lw	a5,-28(s0)
    802010b4:	0017879b          	addiw	a5,a5,1
    802010b8:	fef42223          	sw	a5,-28(s0)
    for (int i = decdigits; i < flags->prec - has_sign_char; i++) {
    802010bc:	fdc42783          	lw	a5,-36(s0)
    802010c0:	0017879b          	addiw	a5,a5,1
    802010c4:	fcf42e23          	sw	a5,-36(s0)
    802010c8:	f9043783          	ld	a5,-112(s0)
    802010cc:	00c7a703          	lw	a4,12(a5)
    802010d0:	fd744783          	lbu	a5,-41(s0)
    802010d4:	0007879b          	sext.w	a5,a5
    802010d8:	40f707bb          	subw	a5,a4,a5
    802010dc:	0007871b          	sext.w	a4,a5
    802010e0:	fdc42783          	lw	a5,-36(s0)
    802010e4:	0007879b          	sext.w	a5,a5
    802010e8:	fae7cee3          	blt	a5,a4,802010a4 <print_dec_int+0x254>
    }

    for (int i = decdigits - 1; i >= 0; i--) {
    802010ec:	fe842783          	lw	a5,-24(s0)
    802010f0:	fff7879b          	addiw	a5,a5,-1
    802010f4:	fcf42c23          	sw	a5,-40(s0)
    802010f8:	03c0006f          	j	80201134 <print_dec_int+0x2e4>
        putch(buf[i]);
    802010fc:	fd842783          	lw	a5,-40(s0)
    80201100:	ff078793          	addi	a5,a5,-16
    80201104:	008787b3          	add	a5,a5,s0
    80201108:	fc87c783          	lbu	a5,-56(a5)
    8020110c:	0007871b          	sext.w	a4,a5
    80201110:	fa843783          	ld	a5,-88(s0)
    80201114:	00070513          	mv	a0,a4
    80201118:	000780e7          	jalr	a5
        ++written;
    8020111c:	fe442783          	lw	a5,-28(s0)
    80201120:	0017879b          	addiw	a5,a5,1
    80201124:	fef42223          	sw	a5,-28(s0)
    for (int i = decdigits - 1; i >= 0; i--) {
    80201128:	fd842783          	lw	a5,-40(s0)
    8020112c:	fff7879b          	addiw	a5,a5,-1
    80201130:	fcf42c23          	sw	a5,-40(s0)
    80201134:	fd842783          	lw	a5,-40(s0)
    80201138:	0007879b          	sext.w	a5,a5
    8020113c:	fc07d0e3          	bgez	a5,802010fc <print_dec_int+0x2ac>
    }

    return written;
    80201140:	fe442783          	lw	a5,-28(s0)
}
    80201144:	00078513          	mv	a0,a5
    80201148:	06813083          	ld	ra,104(sp)
    8020114c:	06013403          	ld	s0,96(sp)
    80201150:	07010113          	addi	sp,sp,112
    80201154:	00008067          	ret

0000000080201158 <vprintfmt>:

int vprintfmt(int (*putch)(int), const char *fmt, va_list vl) {
    80201158:	f4010113          	addi	sp,sp,-192
    8020115c:	0a113c23          	sd	ra,184(sp)
    80201160:	0a813823          	sd	s0,176(sp)
    80201164:	0c010413          	addi	s0,sp,192
    80201168:	f4a43c23          	sd	a0,-168(s0)
    8020116c:	f4b43823          	sd	a1,-176(s0)
    80201170:	f4c43423          	sd	a2,-184(s0)
    static const char lowerxdigits[] = "0123456789abcdef";
    static const char upperxdigits[] = "0123456789ABCDEF";

    struct fmt_flags flags = {};
    80201174:	f8043023          	sd	zero,-128(s0)
    80201178:	f8043423          	sd	zero,-120(s0)

    int written = 0;
    8020117c:	fe042623          	sw	zero,-20(s0)

    for (; *fmt; fmt++) {
    80201180:	7a40006f          	j	80201924 <vprintfmt+0x7cc>
        if (flags.in_format) {
    80201184:	f8044783          	lbu	a5,-128(s0)
    80201188:	72078e63          	beqz	a5,802018c4 <vprintfmt+0x76c>
            if (*fmt == '#') {
    8020118c:	f5043783          	ld	a5,-176(s0)
    80201190:	0007c783          	lbu	a5,0(a5)
    80201194:	00078713          	mv	a4,a5
    80201198:	02300793          	li	a5,35
    8020119c:	00f71863          	bne	a4,a5,802011ac <vprintfmt+0x54>
                flags.sharpflag = true;
    802011a0:	00100793          	li	a5,1
    802011a4:	f8f40123          	sb	a5,-126(s0)
    802011a8:	7700006f          	j	80201918 <vprintfmt+0x7c0>
            } else if (*fmt == '0') {
    802011ac:	f5043783          	ld	a5,-176(s0)
    802011b0:	0007c783          	lbu	a5,0(a5)
    802011b4:	00078713          	mv	a4,a5
    802011b8:	03000793          	li	a5,48
    802011bc:	00f71863          	bne	a4,a5,802011cc <vprintfmt+0x74>
                flags.zeroflag = true;
    802011c0:	00100793          	li	a5,1
    802011c4:	f8f401a3          	sb	a5,-125(s0)
    802011c8:	7500006f          	j	80201918 <vprintfmt+0x7c0>
            } else if (*fmt == 'l' || *fmt == 'z' || *fmt == 't' || *fmt == 'j') {
    802011cc:	f5043783          	ld	a5,-176(s0)
    802011d0:	0007c783          	lbu	a5,0(a5)
    802011d4:	00078713          	mv	a4,a5
    802011d8:	06c00793          	li	a5,108
    802011dc:	04f70063          	beq	a4,a5,8020121c <vprintfmt+0xc4>
    802011e0:	f5043783          	ld	a5,-176(s0)
    802011e4:	0007c783          	lbu	a5,0(a5)
    802011e8:	00078713          	mv	a4,a5
    802011ec:	07a00793          	li	a5,122
    802011f0:	02f70663          	beq	a4,a5,8020121c <vprintfmt+0xc4>
    802011f4:	f5043783          	ld	a5,-176(s0)
    802011f8:	0007c783          	lbu	a5,0(a5)
    802011fc:	00078713          	mv	a4,a5
    80201200:	07400793          	li	a5,116
    80201204:	00f70c63          	beq	a4,a5,8020121c <vprintfmt+0xc4>
    80201208:	f5043783          	ld	a5,-176(s0)
    8020120c:	0007c783          	lbu	a5,0(a5)
    80201210:	00078713          	mv	a4,a5
    80201214:	06a00793          	li	a5,106
    80201218:	00f71863          	bne	a4,a5,80201228 <vprintfmt+0xd0>
                // l: long, z: size_t, t: ptrdiff_t, j: intmax_t
                flags.longflag = true;
    8020121c:	00100793          	li	a5,1
    80201220:	f8f400a3          	sb	a5,-127(s0)
    80201224:	6f40006f          	j	80201918 <vprintfmt+0x7c0>
            } else if (*fmt == '+') {
    80201228:	f5043783          	ld	a5,-176(s0)
    8020122c:	0007c783          	lbu	a5,0(a5)
    80201230:	00078713          	mv	a4,a5
    80201234:	02b00793          	li	a5,43
    80201238:	00f71863          	bne	a4,a5,80201248 <vprintfmt+0xf0>
                flags.sign = true;
    8020123c:	00100793          	li	a5,1
    80201240:	f8f402a3          	sb	a5,-123(s0)
    80201244:	6d40006f          	j	80201918 <vprintfmt+0x7c0>
            } else if (*fmt == ' ') {
    80201248:	f5043783          	ld	a5,-176(s0)
    8020124c:	0007c783          	lbu	a5,0(a5)
    80201250:	00078713          	mv	a4,a5
    80201254:	02000793          	li	a5,32
    80201258:	00f71863          	bne	a4,a5,80201268 <vprintfmt+0x110>
                flags.spaceflag = true;
    8020125c:	00100793          	li	a5,1
    80201260:	f8f40223          	sb	a5,-124(s0)
    80201264:	6b40006f          	j	80201918 <vprintfmt+0x7c0>
            } else if (*fmt == '*') {
    80201268:	f5043783          	ld	a5,-176(s0)
    8020126c:	0007c783          	lbu	a5,0(a5)
    80201270:	00078713          	mv	a4,a5
    80201274:	02a00793          	li	a5,42
    80201278:	00f71e63          	bne	a4,a5,80201294 <vprintfmt+0x13c>
                flags.width = va_arg(vl, int);
    8020127c:	f4843783          	ld	a5,-184(s0)
    80201280:	00878713          	addi	a4,a5,8
    80201284:	f4e43423          	sd	a4,-184(s0)
    80201288:	0007a783          	lw	a5,0(a5)
    8020128c:	f8f42423          	sw	a5,-120(s0)
    80201290:	6880006f          	j	80201918 <vprintfmt+0x7c0>
            } else if (*fmt >= '1' && *fmt <= '9') {
    80201294:	f5043783          	ld	a5,-176(s0)
    80201298:	0007c783          	lbu	a5,0(a5)
    8020129c:	00078713          	mv	a4,a5
    802012a0:	03000793          	li	a5,48
    802012a4:	04e7f663          	bgeu	a5,a4,802012f0 <vprintfmt+0x198>
    802012a8:	f5043783          	ld	a5,-176(s0)
    802012ac:	0007c783          	lbu	a5,0(a5)
    802012b0:	00078713          	mv	a4,a5
    802012b4:	03900793          	li	a5,57
    802012b8:	02e7ec63          	bltu	a5,a4,802012f0 <vprintfmt+0x198>
                flags.width = strtol(fmt, (char **)&fmt, 10);
    802012bc:	f5043783          	ld	a5,-176(s0)
    802012c0:	f5040713          	addi	a4,s0,-176
    802012c4:	00a00613          	li	a2,10
    802012c8:	00070593          	mv	a1,a4
    802012cc:	00078513          	mv	a0,a5
    802012d0:	88dff0ef          	jal	80200b5c <strtol>
    802012d4:	00050793          	mv	a5,a0
    802012d8:	0007879b          	sext.w	a5,a5
    802012dc:	f8f42423          	sw	a5,-120(s0)
                fmt--;
    802012e0:	f5043783          	ld	a5,-176(s0)
    802012e4:	fff78793          	addi	a5,a5,-1
    802012e8:	f4f43823          	sd	a5,-176(s0)
    802012ec:	62c0006f          	j	80201918 <vprintfmt+0x7c0>
            } else if (*fmt == '.') {
    802012f0:	f5043783          	ld	a5,-176(s0)
    802012f4:	0007c783          	lbu	a5,0(a5)
    802012f8:	00078713          	mv	a4,a5
    802012fc:	02e00793          	li	a5,46
    80201300:	06f71863          	bne	a4,a5,80201370 <vprintfmt+0x218>
                fmt++;
    80201304:	f5043783          	ld	a5,-176(s0)
    80201308:	00178793          	addi	a5,a5,1
    8020130c:	f4f43823          	sd	a5,-176(s0)
                if (*fmt == '*') {
    80201310:	f5043783          	ld	a5,-176(s0)
    80201314:	0007c783          	lbu	a5,0(a5)
    80201318:	00078713          	mv	a4,a5
    8020131c:	02a00793          	li	a5,42
    80201320:	00f71e63          	bne	a4,a5,8020133c <vprintfmt+0x1e4>
                    flags.prec = va_arg(vl, int);
    80201324:	f4843783          	ld	a5,-184(s0)
    80201328:	00878713          	addi	a4,a5,8
    8020132c:	f4e43423          	sd	a4,-184(s0)
    80201330:	0007a783          	lw	a5,0(a5)
    80201334:	f8f42623          	sw	a5,-116(s0)
    80201338:	5e00006f          	j	80201918 <vprintfmt+0x7c0>
                } else {
                    flags.prec = strtol(fmt, (char **)&fmt, 10);
    8020133c:	f5043783          	ld	a5,-176(s0)
    80201340:	f5040713          	addi	a4,s0,-176
    80201344:	00a00613          	li	a2,10
    80201348:	00070593          	mv	a1,a4
    8020134c:	00078513          	mv	a0,a5
    80201350:	80dff0ef          	jal	80200b5c <strtol>
    80201354:	00050793          	mv	a5,a0
    80201358:	0007879b          	sext.w	a5,a5
    8020135c:	f8f42623          	sw	a5,-116(s0)
                    fmt--;
    80201360:	f5043783          	ld	a5,-176(s0)
    80201364:	fff78793          	addi	a5,a5,-1
    80201368:	f4f43823          	sd	a5,-176(s0)
    8020136c:	5ac0006f          	j	80201918 <vprintfmt+0x7c0>
                }
            } else if (*fmt == 'x' || *fmt == 'X' || *fmt == 'p') {
    80201370:	f5043783          	ld	a5,-176(s0)
    80201374:	0007c783          	lbu	a5,0(a5)
    80201378:	00078713          	mv	a4,a5
    8020137c:	07800793          	li	a5,120
    80201380:	02f70663          	beq	a4,a5,802013ac <vprintfmt+0x254>
    80201384:	f5043783          	ld	a5,-176(s0)
    80201388:	0007c783          	lbu	a5,0(a5)
    8020138c:	00078713          	mv	a4,a5
    80201390:	05800793          	li	a5,88
    80201394:	00f70c63          	beq	a4,a5,802013ac <vprintfmt+0x254>
    80201398:	f5043783          	ld	a5,-176(s0)
    8020139c:	0007c783          	lbu	a5,0(a5)
    802013a0:	00078713          	mv	a4,a5
    802013a4:	07000793          	li	a5,112
    802013a8:	30f71263          	bne	a4,a5,802016ac <vprintfmt+0x554>
                bool is_long = *fmt == 'p' || flags.longflag;
    802013ac:	f5043783          	ld	a5,-176(s0)
    802013b0:	0007c783          	lbu	a5,0(a5)
    802013b4:	00078713          	mv	a4,a5
    802013b8:	07000793          	li	a5,112
    802013bc:	00f70663          	beq	a4,a5,802013c8 <vprintfmt+0x270>
    802013c0:	f8144783          	lbu	a5,-127(s0)
    802013c4:	00078663          	beqz	a5,802013d0 <vprintfmt+0x278>
    802013c8:	00100793          	li	a5,1
    802013cc:	0080006f          	j	802013d4 <vprintfmt+0x27c>
    802013d0:	00000793          	li	a5,0
    802013d4:	faf403a3          	sb	a5,-89(s0)
    802013d8:	fa744783          	lbu	a5,-89(s0)
    802013dc:	0017f793          	andi	a5,a5,1
    802013e0:	faf403a3          	sb	a5,-89(s0)

                unsigned long num = is_long ? va_arg(vl, unsigned long) : va_arg(vl, unsigned int);
    802013e4:	fa744783          	lbu	a5,-89(s0)
    802013e8:	0ff7f793          	zext.b	a5,a5
    802013ec:	00078c63          	beqz	a5,80201404 <vprintfmt+0x2ac>
    802013f0:	f4843783          	ld	a5,-184(s0)
    802013f4:	00878713          	addi	a4,a5,8
    802013f8:	f4e43423          	sd	a4,-184(s0)
    802013fc:	0007b783          	ld	a5,0(a5)
    80201400:	01c0006f          	j	8020141c <vprintfmt+0x2c4>
    80201404:	f4843783          	ld	a5,-184(s0)
    80201408:	00878713          	addi	a4,a5,8
    8020140c:	f4e43423          	sd	a4,-184(s0)
    80201410:	0007a783          	lw	a5,0(a5)
    80201414:	02079793          	slli	a5,a5,0x20
    80201418:	0207d793          	srli	a5,a5,0x20
    8020141c:	fef43023          	sd	a5,-32(s0)

                if (flags.prec == 0 && num == 0 && *fmt != 'p') {
    80201420:	f8c42783          	lw	a5,-116(s0)
    80201424:	02079463          	bnez	a5,8020144c <vprintfmt+0x2f4>
    80201428:	fe043783          	ld	a5,-32(s0)
    8020142c:	02079063          	bnez	a5,8020144c <vprintfmt+0x2f4>
    80201430:	f5043783          	ld	a5,-176(s0)
    80201434:	0007c783          	lbu	a5,0(a5)
    80201438:	00078713          	mv	a4,a5
    8020143c:	07000793          	li	a5,112
    80201440:	00f70663          	beq	a4,a5,8020144c <vprintfmt+0x2f4>
                    flags.in_format = false;
    80201444:	f8040023          	sb	zero,-128(s0)
    80201448:	4d00006f          	j	80201918 <vprintfmt+0x7c0>
                    continue;
                }

                // 0x prefix for pointers, or, if # flag is set and non-zero
                bool prefix = *fmt == 'p' || (flags.sharpflag && num != 0);
    8020144c:	f5043783          	ld	a5,-176(s0)
    80201450:	0007c783          	lbu	a5,0(a5)
    80201454:	00078713          	mv	a4,a5
    80201458:	07000793          	li	a5,112
    8020145c:	00f70a63          	beq	a4,a5,80201470 <vprintfmt+0x318>
    80201460:	f8244783          	lbu	a5,-126(s0)
    80201464:	00078a63          	beqz	a5,80201478 <vprintfmt+0x320>
    80201468:	fe043783          	ld	a5,-32(s0)
    8020146c:	00078663          	beqz	a5,80201478 <vprintfmt+0x320>
    80201470:	00100793          	li	a5,1
    80201474:	0080006f          	j	8020147c <vprintfmt+0x324>
    80201478:	00000793          	li	a5,0
    8020147c:	faf40323          	sb	a5,-90(s0)
    80201480:	fa644783          	lbu	a5,-90(s0)
    80201484:	0017f793          	andi	a5,a5,1
    80201488:	faf40323          	sb	a5,-90(s0)

                int hexdigits = 0;
    8020148c:	fc042e23          	sw	zero,-36(s0)
                const char *xdigits = *fmt == 'X' ? upperxdigits : lowerxdigits;
    80201490:	f5043783          	ld	a5,-176(s0)
    80201494:	0007c783          	lbu	a5,0(a5)
    80201498:	00078713          	mv	a4,a5
    8020149c:	05800793          	li	a5,88
    802014a0:	00f71863          	bne	a4,a5,802014b0 <vprintfmt+0x358>
    802014a4:	00001797          	auipc	a5,0x1
    802014a8:	c6c78793          	addi	a5,a5,-916 # 80202110 <upperxdigits.1>
    802014ac:	00c0006f          	j	802014b8 <vprintfmt+0x360>
    802014b0:	00001797          	auipc	a5,0x1
    802014b4:	c7878793          	addi	a5,a5,-904 # 80202128 <lowerxdigits.0>
    802014b8:	f8f43c23          	sd	a5,-104(s0)
                char buf[2 * sizeof(unsigned long)];

                do {
                    buf[hexdigits++] = xdigits[num & 0xf];
    802014bc:	fe043783          	ld	a5,-32(s0)
    802014c0:	00f7f793          	andi	a5,a5,15
    802014c4:	f9843703          	ld	a4,-104(s0)
    802014c8:	00f70733          	add	a4,a4,a5
    802014cc:	fdc42783          	lw	a5,-36(s0)
    802014d0:	0017869b          	addiw	a3,a5,1
    802014d4:	fcd42e23          	sw	a3,-36(s0)
    802014d8:	00074703          	lbu	a4,0(a4)
    802014dc:	ff078793          	addi	a5,a5,-16
    802014e0:	008787b3          	add	a5,a5,s0
    802014e4:	f8e78023          	sb	a4,-128(a5)
                    num >>= 4;
    802014e8:	fe043783          	ld	a5,-32(s0)
    802014ec:	0047d793          	srli	a5,a5,0x4
    802014f0:	fef43023          	sd	a5,-32(s0)
                } while (num);
    802014f4:	fe043783          	ld	a5,-32(s0)
    802014f8:	fc0792e3          	bnez	a5,802014bc <vprintfmt+0x364>

                if (flags.prec == -1 && flags.zeroflag) {
    802014fc:	f8c42783          	lw	a5,-116(s0)
    80201500:	00078713          	mv	a4,a5
    80201504:	fff00793          	li	a5,-1
    80201508:	02f71663          	bne	a4,a5,80201534 <vprintfmt+0x3dc>
    8020150c:	f8344783          	lbu	a5,-125(s0)
    80201510:	02078263          	beqz	a5,80201534 <vprintfmt+0x3dc>
                    flags.prec = flags.width - 2 * prefix;
    80201514:	f8842703          	lw	a4,-120(s0)
    80201518:	fa644783          	lbu	a5,-90(s0)
    8020151c:	0007879b          	sext.w	a5,a5
    80201520:	0017979b          	slliw	a5,a5,0x1
    80201524:	0007879b          	sext.w	a5,a5
    80201528:	40f707bb          	subw	a5,a4,a5
    8020152c:	0007879b          	sext.w	a5,a5
    80201530:	f8f42623          	sw	a5,-116(s0)
                }

                for (int i = flags.width - 2 * prefix - __MAX(hexdigits, flags.prec); i > 0; i--) {
    80201534:	f8842703          	lw	a4,-120(s0)
    80201538:	fa644783          	lbu	a5,-90(s0)
    8020153c:	0007879b          	sext.w	a5,a5
    80201540:	0017979b          	slliw	a5,a5,0x1
    80201544:	0007879b          	sext.w	a5,a5
    80201548:	40f707bb          	subw	a5,a4,a5
    8020154c:	0007871b          	sext.w	a4,a5
    80201550:	fdc42783          	lw	a5,-36(s0)
    80201554:	f8f42a23          	sw	a5,-108(s0)
    80201558:	f8c42783          	lw	a5,-116(s0)
    8020155c:	f8f42823          	sw	a5,-112(s0)
    80201560:	f9442783          	lw	a5,-108(s0)
    80201564:	00078593          	mv	a1,a5
    80201568:	f9042783          	lw	a5,-112(s0)
    8020156c:	00078613          	mv	a2,a5
    80201570:	0006069b          	sext.w	a3,a2
    80201574:	0005879b          	sext.w	a5,a1
    80201578:	00f6d463          	bge	a3,a5,80201580 <vprintfmt+0x428>
    8020157c:	00058613          	mv	a2,a1
    80201580:	0006079b          	sext.w	a5,a2
    80201584:	40f707bb          	subw	a5,a4,a5
    80201588:	fcf42c23          	sw	a5,-40(s0)
    8020158c:	0280006f          	j	802015b4 <vprintfmt+0x45c>
                    putch(' ');
    80201590:	f5843783          	ld	a5,-168(s0)
    80201594:	02000513          	li	a0,32
    80201598:	000780e7          	jalr	a5
                    ++written;
    8020159c:	fec42783          	lw	a5,-20(s0)
    802015a0:	0017879b          	addiw	a5,a5,1
    802015a4:	fef42623          	sw	a5,-20(s0)
                for (int i = flags.width - 2 * prefix - __MAX(hexdigits, flags.prec); i > 0; i--) {
    802015a8:	fd842783          	lw	a5,-40(s0)
    802015ac:	fff7879b          	addiw	a5,a5,-1
    802015b0:	fcf42c23          	sw	a5,-40(s0)
    802015b4:	fd842783          	lw	a5,-40(s0)
    802015b8:	0007879b          	sext.w	a5,a5
    802015bc:	fcf04ae3          	bgtz	a5,80201590 <vprintfmt+0x438>
                }

                if (prefix) {
    802015c0:	fa644783          	lbu	a5,-90(s0)
    802015c4:	0ff7f793          	zext.b	a5,a5
    802015c8:	04078463          	beqz	a5,80201610 <vprintfmt+0x4b8>
                    putch('0');
    802015cc:	f5843783          	ld	a5,-168(s0)
    802015d0:	03000513          	li	a0,48
    802015d4:	000780e7          	jalr	a5
                    putch(*fmt == 'X' ? 'X' : 'x');
    802015d8:	f5043783          	ld	a5,-176(s0)
    802015dc:	0007c783          	lbu	a5,0(a5)
    802015e0:	00078713          	mv	a4,a5
    802015e4:	05800793          	li	a5,88
    802015e8:	00f71663          	bne	a4,a5,802015f4 <vprintfmt+0x49c>
    802015ec:	05800793          	li	a5,88
    802015f0:	0080006f          	j	802015f8 <vprintfmt+0x4a0>
    802015f4:	07800793          	li	a5,120
    802015f8:	f5843703          	ld	a4,-168(s0)
    802015fc:	00078513          	mv	a0,a5
    80201600:	000700e7          	jalr	a4
                    written += 2;
    80201604:	fec42783          	lw	a5,-20(s0)
    80201608:	0027879b          	addiw	a5,a5,2
    8020160c:	fef42623          	sw	a5,-20(s0)
                }

                for (int i = hexdigits; i < flags.prec; i++) {
    80201610:	fdc42783          	lw	a5,-36(s0)
    80201614:	fcf42a23          	sw	a5,-44(s0)
    80201618:	0280006f          	j	80201640 <vprintfmt+0x4e8>
                    putch('0');
    8020161c:	f5843783          	ld	a5,-168(s0)
    80201620:	03000513          	li	a0,48
    80201624:	000780e7          	jalr	a5
                    ++written;
    80201628:	fec42783          	lw	a5,-20(s0)
    8020162c:	0017879b          	addiw	a5,a5,1
    80201630:	fef42623          	sw	a5,-20(s0)
                for (int i = hexdigits; i < flags.prec; i++) {
    80201634:	fd442783          	lw	a5,-44(s0)
    80201638:	0017879b          	addiw	a5,a5,1
    8020163c:	fcf42a23          	sw	a5,-44(s0)
    80201640:	f8c42703          	lw	a4,-116(s0)
    80201644:	fd442783          	lw	a5,-44(s0)
    80201648:	0007879b          	sext.w	a5,a5
    8020164c:	fce7c8e3          	blt	a5,a4,8020161c <vprintfmt+0x4c4>
                }

                for (int i = hexdigits - 1; i >= 0; i--) {
    80201650:	fdc42783          	lw	a5,-36(s0)
    80201654:	fff7879b          	addiw	a5,a5,-1
    80201658:	fcf42823          	sw	a5,-48(s0)
    8020165c:	03c0006f          	j	80201698 <vprintfmt+0x540>
                    putch(buf[i]);
    80201660:	fd042783          	lw	a5,-48(s0)
    80201664:	ff078793          	addi	a5,a5,-16
    80201668:	008787b3          	add	a5,a5,s0
    8020166c:	f807c783          	lbu	a5,-128(a5)
    80201670:	0007871b          	sext.w	a4,a5
    80201674:	f5843783          	ld	a5,-168(s0)
    80201678:	00070513          	mv	a0,a4
    8020167c:	000780e7          	jalr	a5
                    ++written;
    80201680:	fec42783          	lw	a5,-20(s0)
    80201684:	0017879b          	addiw	a5,a5,1
    80201688:	fef42623          	sw	a5,-20(s0)
                for (int i = hexdigits - 1; i >= 0; i--) {
    8020168c:	fd042783          	lw	a5,-48(s0)
    80201690:	fff7879b          	addiw	a5,a5,-1
    80201694:	fcf42823          	sw	a5,-48(s0)
    80201698:	fd042783          	lw	a5,-48(s0)
    8020169c:	0007879b          	sext.w	a5,a5
    802016a0:	fc07d0e3          	bgez	a5,80201660 <vprintfmt+0x508>
                }

                flags.in_format = false;
    802016a4:	f8040023          	sb	zero,-128(s0)
            } else if (*fmt == 'x' || *fmt == 'X' || *fmt == 'p') {
    802016a8:	2700006f          	j	80201918 <vprintfmt+0x7c0>
            } else if (*fmt == 'd' || *fmt == 'i' || *fmt == 'u') {
    802016ac:	f5043783          	ld	a5,-176(s0)
    802016b0:	0007c783          	lbu	a5,0(a5)
    802016b4:	00078713          	mv	a4,a5
    802016b8:	06400793          	li	a5,100
    802016bc:	02f70663          	beq	a4,a5,802016e8 <vprintfmt+0x590>
    802016c0:	f5043783          	ld	a5,-176(s0)
    802016c4:	0007c783          	lbu	a5,0(a5)
    802016c8:	00078713          	mv	a4,a5
    802016cc:	06900793          	li	a5,105
    802016d0:	00f70c63          	beq	a4,a5,802016e8 <vprintfmt+0x590>
    802016d4:	f5043783          	ld	a5,-176(s0)
    802016d8:	0007c783          	lbu	a5,0(a5)
    802016dc:	00078713          	mv	a4,a5
    802016e0:	07500793          	li	a5,117
    802016e4:	08f71063          	bne	a4,a5,80201764 <vprintfmt+0x60c>
                long num = flags.longflag ? va_arg(vl, long) : va_arg(vl, int);
    802016e8:	f8144783          	lbu	a5,-127(s0)
    802016ec:	00078c63          	beqz	a5,80201704 <vprintfmt+0x5ac>
    802016f0:	f4843783          	ld	a5,-184(s0)
    802016f4:	00878713          	addi	a4,a5,8
    802016f8:	f4e43423          	sd	a4,-184(s0)
    802016fc:	0007b783          	ld	a5,0(a5)
    80201700:	0140006f          	j	80201714 <vprintfmt+0x5bc>
    80201704:	f4843783          	ld	a5,-184(s0)
    80201708:	00878713          	addi	a4,a5,8
    8020170c:	f4e43423          	sd	a4,-184(s0)
    80201710:	0007a783          	lw	a5,0(a5)
    80201714:	faf43423          	sd	a5,-88(s0)

                written += print_dec_int(putch, num, *fmt != 'u', &flags);
    80201718:	fa843583          	ld	a1,-88(s0)
    8020171c:	f5043783          	ld	a5,-176(s0)
    80201720:	0007c783          	lbu	a5,0(a5)
    80201724:	0007871b          	sext.w	a4,a5
    80201728:	07500793          	li	a5,117
    8020172c:	40f707b3          	sub	a5,a4,a5
    80201730:	00f037b3          	snez	a5,a5
    80201734:	0ff7f793          	zext.b	a5,a5
    80201738:	f8040713          	addi	a4,s0,-128
    8020173c:	00070693          	mv	a3,a4
    80201740:	00078613          	mv	a2,a5
    80201744:	f5843503          	ld	a0,-168(s0)
    80201748:	f08ff0ef          	jal	80200e50 <print_dec_int>
    8020174c:	00050793          	mv	a5,a0
    80201750:	fec42703          	lw	a4,-20(s0)
    80201754:	00f707bb          	addw	a5,a4,a5
    80201758:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
    8020175c:	f8040023          	sb	zero,-128(s0)
            } else if (*fmt == 'd' || *fmt == 'i' || *fmt == 'u') {
    80201760:	1b80006f          	j	80201918 <vprintfmt+0x7c0>
            } else if (*fmt == 'n') {
    80201764:	f5043783          	ld	a5,-176(s0)
    80201768:	0007c783          	lbu	a5,0(a5)
    8020176c:	00078713          	mv	a4,a5
    80201770:	06e00793          	li	a5,110
    80201774:	04f71c63          	bne	a4,a5,802017cc <vprintfmt+0x674>
                if (flags.longflag) {
    80201778:	f8144783          	lbu	a5,-127(s0)
    8020177c:	02078463          	beqz	a5,802017a4 <vprintfmt+0x64c>
                    long *n = va_arg(vl, long *);
    80201780:	f4843783          	ld	a5,-184(s0)
    80201784:	00878713          	addi	a4,a5,8
    80201788:	f4e43423          	sd	a4,-184(s0)
    8020178c:	0007b783          	ld	a5,0(a5)
    80201790:	faf43823          	sd	a5,-80(s0)
                    *n = written;
    80201794:	fec42703          	lw	a4,-20(s0)
    80201798:	fb043783          	ld	a5,-80(s0)
    8020179c:	00e7b023          	sd	a4,0(a5)
    802017a0:	0240006f          	j	802017c4 <vprintfmt+0x66c>
                } else {
                    int *n = va_arg(vl, int *);
    802017a4:	f4843783          	ld	a5,-184(s0)
    802017a8:	00878713          	addi	a4,a5,8
    802017ac:	f4e43423          	sd	a4,-184(s0)
    802017b0:	0007b783          	ld	a5,0(a5)
    802017b4:	faf43c23          	sd	a5,-72(s0)
                    *n = written;
    802017b8:	fb843783          	ld	a5,-72(s0)
    802017bc:	fec42703          	lw	a4,-20(s0)
    802017c0:	00e7a023          	sw	a4,0(a5)
                }
                flags.in_format = false;
    802017c4:	f8040023          	sb	zero,-128(s0)
    802017c8:	1500006f          	j	80201918 <vprintfmt+0x7c0>
            } else if (*fmt == 's') {
    802017cc:	f5043783          	ld	a5,-176(s0)
    802017d0:	0007c783          	lbu	a5,0(a5)
    802017d4:	00078713          	mv	a4,a5
    802017d8:	07300793          	li	a5,115
    802017dc:	02f71e63          	bne	a4,a5,80201818 <vprintfmt+0x6c0>
                const char *s = va_arg(vl, const char *);
    802017e0:	f4843783          	ld	a5,-184(s0)
    802017e4:	00878713          	addi	a4,a5,8
    802017e8:	f4e43423          	sd	a4,-184(s0)
    802017ec:	0007b783          	ld	a5,0(a5)
    802017f0:	fcf43023          	sd	a5,-64(s0)
                written += puts_wo_nl(putch, s);
    802017f4:	fc043583          	ld	a1,-64(s0)
    802017f8:	f5843503          	ld	a0,-168(s0)
    802017fc:	dccff0ef          	jal	80200dc8 <puts_wo_nl>
    80201800:	00050793          	mv	a5,a0
    80201804:	fec42703          	lw	a4,-20(s0)
    80201808:	00f707bb          	addw	a5,a4,a5
    8020180c:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
    80201810:	f8040023          	sb	zero,-128(s0)
    80201814:	1040006f          	j	80201918 <vprintfmt+0x7c0>
            } else if (*fmt == 'c') {
    80201818:	f5043783          	ld	a5,-176(s0)
    8020181c:	0007c783          	lbu	a5,0(a5)
    80201820:	00078713          	mv	a4,a5
    80201824:	06300793          	li	a5,99
    80201828:	02f71e63          	bne	a4,a5,80201864 <vprintfmt+0x70c>
                int ch = va_arg(vl, int);
    8020182c:	f4843783          	ld	a5,-184(s0)
    80201830:	00878713          	addi	a4,a5,8
    80201834:	f4e43423          	sd	a4,-184(s0)
    80201838:	0007a783          	lw	a5,0(a5)
    8020183c:	fcf42623          	sw	a5,-52(s0)
                putch(ch);
    80201840:	fcc42703          	lw	a4,-52(s0)
    80201844:	f5843783          	ld	a5,-168(s0)
    80201848:	00070513          	mv	a0,a4
    8020184c:	000780e7          	jalr	a5
                ++written;
    80201850:	fec42783          	lw	a5,-20(s0)
    80201854:	0017879b          	addiw	a5,a5,1
    80201858:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
    8020185c:	f8040023          	sb	zero,-128(s0)
    80201860:	0b80006f          	j	80201918 <vprintfmt+0x7c0>
            } else if (*fmt == '%') {
    80201864:	f5043783          	ld	a5,-176(s0)
    80201868:	0007c783          	lbu	a5,0(a5)
    8020186c:	00078713          	mv	a4,a5
    80201870:	02500793          	li	a5,37
    80201874:	02f71263          	bne	a4,a5,80201898 <vprintfmt+0x740>
                putch('%');
    80201878:	f5843783          	ld	a5,-168(s0)
    8020187c:	02500513          	li	a0,37
    80201880:	000780e7          	jalr	a5
                ++written;
    80201884:	fec42783          	lw	a5,-20(s0)
    80201888:	0017879b          	addiw	a5,a5,1
    8020188c:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
    80201890:	f8040023          	sb	zero,-128(s0)
    80201894:	0840006f          	j	80201918 <vprintfmt+0x7c0>
            } else {
                putch(*fmt);
    80201898:	f5043783          	ld	a5,-176(s0)
    8020189c:	0007c783          	lbu	a5,0(a5)
    802018a0:	0007871b          	sext.w	a4,a5
    802018a4:	f5843783          	ld	a5,-168(s0)
    802018a8:	00070513          	mv	a0,a4
    802018ac:	000780e7          	jalr	a5
                ++written;
    802018b0:	fec42783          	lw	a5,-20(s0)
    802018b4:	0017879b          	addiw	a5,a5,1
    802018b8:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
    802018bc:	f8040023          	sb	zero,-128(s0)
    802018c0:	0580006f          	j	80201918 <vprintfmt+0x7c0>
            }
        } else if (*fmt == '%') {
    802018c4:	f5043783          	ld	a5,-176(s0)
    802018c8:	0007c783          	lbu	a5,0(a5)
    802018cc:	00078713          	mv	a4,a5
    802018d0:	02500793          	li	a5,37
    802018d4:	02f71063          	bne	a4,a5,802018f4 <vprintfmt+0x79c>
            flags = (struct fmt_flags) {.in_format = true, .prec = -1};
    802018d8:	f8043023          	sd	zero,-128(s0)
    802018dc:	f8043423          	sd	zero,-120(s0)
    802018e0:	00100793          	li	a5,1
    802018e4:	f8f40023          	sb	a5,-128(s0)
    802018e8:	fff00793          	li	a5,-1
    802018ec:	f8f42623          	sw	a5,-116(s0)
    802018f0:	0280006f          	j	80201918 <vprintfmt+0x7c0>
        } else {
            putch(*fmt);
    802018f4:	f5043783          	ld	a5,-176(s0)
    802018f8:	0007c783          	lbu	a5,0(a5)
    802018fc:	0007871b          	sext.w	a4,a5
    80201900:	f5843783          	ld	a5,-168(s0)
    80201904:	00070513          	mv	a0,a4
    80201908:	000780e7          	jalr	a5
            ++written;
    8020190c:	fec42783          	lw	a5,-20(s0)
    80201910:	0017879b          	addiw	a5,a5,1
    80201914:	fef42623          	sw	a5,-20(s0)
    for (; *fmt; fmt++) {
    80201918:	f5043783          	ld	a5,-176(s0)
    8020191c:	00178793          	addi	a5,a5,1
    80201920:	f4f43823          	sd	a5,-176(s0)
    80201924:	f5043783          	ld	a5,-176(s0)
    80201928:	0007c783          	lbu	a5,0(a5)
    8020192c:	84079ce3          	bnez	a5,80201184 <vprintfmt+0x2c>
        }
    }

    return written;
    80201930:	fec42783          	lw	a5,-20(s0)
}
    80201934:	00078513          	mv	a0,a5
    80201938:	0b813083          	ld	ra,184(sp)
    8020193c:	0b013403          	ld	s0,176(sp)
    80201940:	0c010113          	addi	sp,sp,192
    80201944:	00008067          	ret

0000000080201948 <printk>:

int printk(const char* s, ...) {
    80201948:	f9010113          	addi	sp,sp,-112
    8020194c:	02113423          	sd	ra,40(sp)
    80201950:	02813023          	sd	s0,32(sp)
    80201954:	03010413          	addi	s0,sp,48
    80201958:	fca43c23          	sd	a0,-40(s0)
    8020195c:	00b43423          	sd	a1,8(s0)
    80201960:	00c43823          	sd	a2,16(s0)
    80201964:	00d43c23          	sd	a3,24(s0)
    80201968:	02e43023          	sd	a4,32(s0)
    8020196c:	02f43423          	sd	a5,40(s0)
    80201970:	03043823          	sd	a6,48(s0)
    80201974:	03143c23          	sd	a7,56(s0)
    int res = 0;
    80201978:	fe042623          	sw	zero,-20(s0)
    va_list vl;
    va_start(vl, s);
    8020197c:	04040793          	addi	a5,s0,64
    80201980:	fcf43823          	sd	a5,-48(s0)
    80201984:	fd043783          	ld	a5,-48(s0)
    80201988:	fc878793          	addi	a5,a5,-56
    8020198c:	fef43023          	sd	a5,-32(s0)
    res = vprintfmt(putc, s, vl);
    80201990:	fe043783          	ld	a5,-32(s0)
    80201994:	00078613          	mv	a2,a5
    80201998:	fd843583          	ld	a1,-40(s0)
    8020199c:	fffff517          	auipc	a0,0xfffff
    802019a0:	11850513          	addi	a0,a0,280 # 80200ab4 <putc>
    802019a4:	fb4ff0ef          	jal	80201158 <vprintfmt>
    802019a8:	00050793          	mv	a5,a0
    802019ac:	fef42623          	sw	a5,-20(s0)
    va_end(vl);
    return res;
    802019b0:	fec42783          	lw	a5,-20(s0)
}
    802019b4:	00078513          	mv	a0,a5
    802019b8:	02813083          	ld	ra,40(sp)
    802019bc:	02013403          	ld	s0,32(sp)
    802019c0:	07010113          	addi	sp,sp,112
    802019c4:	00008067          	ret

00000000802019c8 <srand>:
#include "stdint.h"
#include "stdlib.h"

static uint64_t seed;

void srand(unsigned s) {
    802019c8:	fe010113          	addi	sp,sp,-32
    802019cc:	00813c23          	sd	s0,24(sp)
    802019d0:	02010413          	addi	s0,sp,32
    802019d4:	00050793          	mv	a5,a0
    802019d8:	fef42623          	sw	a5,-20(s0)
    seed = s - 1;
    802019dc:	fec42783          	lw	a5,-20(s0)
    802019e0:	fff7879b          	addiw	a5,a5,-1
    802019e4:	0007879b          	sext.w	a5,a5
    802019e8:	02079713          	slli	a4,a5,0x20
    802019ec:	02075713          	srli	a4,a4,0x20
    802019f0:	00003797          	auipc	a5,0x3
    802019f4:	72878793          	addi	a5,a5,1832 # 80205118 <seed>
    802019f8:	00e7b023          	sd	a4,0(a5)
}
    802019fc:	00000013          	nop
    80201a00:	01813403          	ld	s0,24(sp)
    80201a04:	02010113          	addi	sp,sp,32
    80201a08:	00008067          	ret

0000000080201a0c <rand>:

int rand(void) {
    80201a0c:	ff010113          	addi	sp,sp,-16
    80201a10:	00813423          	sd	s0,8(sp)
    80201a14:	01010413          	addi	s0,sp,16
    seed = 6364136223846793005ULL * seed + 1;
    80201a18:	00003797          	auipc	a5,0x3
    80201a1c:	70078793          	addi	a5,a5,1792 # 80205118 <seed>
    80201a20:	0007b703          	ld	a4,0(a5)
    80201a24:	00000797          	auipc	a5,0x0
    80201a28:	71c78793          	addi	a5,a5,1820 # 80202140 <lowerxdigits.0+0x18>
    80201a2c:	0007b783          	ld	a5,0(a5)
    80201a30:	02f707b3          	mul	a5,a4,a5
    80201a34:	00178713          	addi	a4,a5,1
    80201a38:	00003797          	auipc	a5,0x3
    80201a3c:	6e078793          	addi	a5,a5,1760 # 80205118 <seed>
    80201a40:	00e7b023          	sd	a4,0(a5)
    return seed >> 33;
    80201a44:	00003797          	auipc	a5,0x3
    80201a48:	6d478793          	addi	a5,a5,1748 # 80205118 <seed>
    80201a4c:	0007b783          	ld	a5,0(a5)
    80201a50:	0217d793          	srli	a5,a5,0x21
    80201a54:	0007879b          	sext.w	a5,a5
}
    80201a58:	00078513          	mv	a0,a5
    80201a5c:	00813403          	ld	s0,8(sp)
    80201a60:	01010113          	addi	sp,sp,16
    80201a64:	00008067          	ret

0000000080201a68 <memset>:
#include "string.h"
#include "stdint.h"

void *memset(void *dest, int c, uint64_t n) {
    80201a68:	fc010113          	addi	sp,sp,-64
    80201a6c:	02813c23          	sd	s0,56(sp)
    80201a70:	04010413          	addi	s0,sp,64
    80201a74:	fca43c23          	sd	a0,-40(s0)
    80201a78:	00058793          	mv	a5,a1
    80201a7c:	fcc43423          	sd	a2,-56(s0)
    80201a80:	fcf42a23          	sw	a5,-44(s0)
    char *s = (char *)dest;
    80201a84:	fd843783          	ld	a5,-40(s0)
    80201a88:	fef43023          	sd	a5,-32(s0)
    for (uint64_t i = 0; i < n; ++i) {
    80201a8c:	fe043423          	sd	zero,-24(s0)
    80201a90:	0280006f          	j	80201ab8 <memset+0x50>
        s[i] = c;
    80201a94:	fe043703          	ld	a4,-32(s0)
    80201a98:	fe843783          	ld	a5,-24(s0)
    80201a9c:	00f707b3          	add	a5,a4,a5
    80201aa0:	fd442703          	lw	a4,-44(s0)
    80201aa4:	0ff77713          	zext.b	a4,a4
    80201aa8:	00e78023          	sb	a4,0(a5)
    for (uint64_t i = 0; i < n; ++i) {
    80201aac:	fe843783          	ld	a5,-24(s0)
    80201ab0:	00178793          	addi	a5,a5,1
    80201ab4:	fef43423          	sd	a5,-24(s0)
    80201ab8:	fe843703          	ld	a4,-24(s0)
    80201abc:	fc843783          	ld	a5,-56(s0)
    80201ac0:	fcf76ae3          	bltu	a4,a5,80201a94 <memset+0x2c>
    }
    return dest;
    80201ac4:	fd843783          	ld	a5,-40(s0)
}
    80201ac8:	00078513          	mv	a0,a5
    80201acc:	03813403          	ld	s0,56(sp)
    80201ad0:	04010113          	addi	sp,sp,64
    80201ad4:	00008067          	ret


../../vmlinux:     file format elf64-littleriscv


Disassembly of section .text:

0000000080200000 <_skernel>:

    .section .text.init
    .globl _start

_start:
    la sp, boot_stack_top
    80200000:	00003117          	auipc	sp,0x3
    80200004:	05013103          	ld	sp,80(sp) # 80203050 <_GLOBAL_OFFSET_TABLE_+0x18>

    # Initialize physical memory and threads
    call mm_init
    80200008:	3c4000ef          	jal	802003cc <mm_init>
    call task_init
    8020000c:	698000ef          	jal	802006a4 <task_init>

    # Set stvec = _traps
    la t0, _traps
    80200010:	00003297          	auipc	t0,0x3
    80200014:	0502b283          	ld	t0,80(t0) # 80203060 <_GLOBAL_OFFSET_TABLE_+0x28>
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
    80200040:	435000ef          	jal	80200c74 <sbi_set_timer>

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
    80200054:	53d000ef          	jal	80200d90 <start_kernel>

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
    802000d4:	f882b283          	ld	t0,-120(t0) # 80203058 <_GLOBAL_OFFSET_TABLE_+0x20>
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
    80200178:	389000ef          	jal	80200d00 <trap_handler>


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
    8020025c:	219000ef          	jal	80200c74 <sbi_set_timer>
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
    802002b4:	325010ef          	jal	80201dd8 <memset>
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
    8020030c:	2cd010ef          	jal	80201dd8 <memset>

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
    802003e8:	c5c53503          	ld	a0,-932(a0) # 80203040 <_GLOBAL_OFFSET_TABLE_+0x8>
    802003ec:	f65ff0ef          	jal	80200350 <kfreerange>
    printk("...mm_init done!\n");
    802003f0:	00002517          	auipc	a0,0x2
    802003f4:	c1050513          	addi	a0,a0,-1008 # 80202000 <_srodata>
    802003f8:	0c1010ef          	jal	80201cb8 <printk>
}
    802003fc:	00000013          	nop
    80200400:	00813083          	ld	ra,8(sp)
    80200404:	00013403          	ld	s0,0(sp)
    80200408:	01010113          	addi	sp,sp,16
    8020040c:	00008067          	ret

0000000080200410 <schedule>:
struct task_struct *idle;           // idle process
struct task_struct *current;        // 指向当前运行线程的 task_struct
struct task_struct *task[NR_TASKS]; // 线程数组，所有的线程都保存在此


void schedule(void) {
    80200410:	fd010113          	addi	sp,sp,-48
    80200414:	02113423          	sd	ra,40(sp)
    80200418:	02813023          	sd	s0,32(sp)
    8020041c:	03010413          	addi	s0,sp,48
     while (1) {
         uint64_t max_counter = 0;
    80200420:	fe043423          	sd	zero,-24(s0)
         struct task_struct *next = idle;
    80200424:	00005797          	auipc	a5,0x5
    80200428:	be478793          	addi	a5,a5,-1052 # 80205008 <idle>
    8020042c:	0007b783          	ld	a5,0(a5)
    80200430:	fef43023          	sd	a5,-32(s0)

        //Find the task with the largest counter
         for (int i = 1; i < NR_TASKS; i++) {
    80200434:	00100793          	li	a5,1
    80200438:	fcf42e23          	sw	a5,-36(s0)
    8020043c:	0900006f          	j	802004cc <schedule+0xbc>
             if (task[i]->state == TASK_RUNNING &&
    80200440:	00005717          	auipc	a4,0x5
    80200444:	bd870713          	addi	a4,a4,-1064 # 80205018 <task>
    80200448:	fdc42783          	lw	a5,-36(s0)
    8020044c:	00379793          	slli	a5,a5,0x3
    80200450:	00f707b3          	add	a5,a4,a5
    80200454:	0007b783          	ld	a5,0(a5)
    80200458:	0007b783          	ld	a5,0(a5)
    8020045c:	06079263          	bnez	a5,802004c0 <schedule+0xb0>
                 task[i]->counter > max_counter) {
    80200460:	00005717          	auipc	a4,0x5
    80200464:	bb870713          	addi	a4,a4,-1096 # 80205018 <task>
    80200468:	fdc42783          	lw	a5,-36(s0)
    8020046c:	00379793          	slli	a5,a5,0x3
    80200470:	00f707b3          	add	a5,a4,a5
    80200474:	0007b783          	ld	a5,0(a5)
    80200478:	0087b783          	ld	a5,8(a5)
             if (task[i]->state == TASK_RUNNING &&
    8020047c:	fe843703          	ld	a4,-24(s0)
    80200480:	04f77063          	bgeu	a4,a5,802004c0 <schedule+0xb0>
                 max_counter = task[i]->counter;
    80200484:	00005717          	auipc	a4,0x5
    80200488:	b9470713          	addi	a4,a4,-1132 # 80205018 <task>
    8020048c:	fdc42783          	lw	a5,-36(s0)
    80200490:	00379793          	slli	a5,a5,0x3
    80200494:	00f707b3          	add	a5,a4,a5
    80200498:	0007b783          	ld	a5,0(a5)
    8020049c:	0087b783          	ld	a5,8(a5)
    802004a0:	fef43423          	sd	a5,-24(s0)
                 next = task[i];
    802004a4:	00005717          	auipc	a4,0x5
    802004a8:	b7470713          	addi	a4,a4,-1164 # 80205018 <task>
    802004ac:	fdc42783          	lw	a5,-36(s0)
    802004b0:	00379793          	slli	a5,a5,0x3
    802004b4:	00f707b3          	add	a5,a4,a5
    802004b8:	0007b783          	ld	a5,0(a5)
    802004bc:	fef43023          	sd	a5,-32(s0)
         for (int i = 1; i < NR_TASKS; i++) {
    802004c0:	fdc42783          	lw	a5,-36(s0)
    802004c4:	0017879b          	addiw	a5,a5,1
    802004c8:	fcf42e23          	sw	a5,-36(s0)
    802004cc:	fdc42783          	lw	a5,-36(s0)
    802004d0:	0007871b          	sext.w	a4,a5
    802004d4:	00400793          	li	a5,4
    802004d8:	f6e7d4e3          	bge	a5,a4,80200440 <schedule+0x30>
             }
         }

        //Switch to the thread with the largest counter
         if (max_counter > 0) {
    802004dc:	fe843783          	ld	a5,-24(s0)
    802004e0:	00078863          	beqz	a5,802004f0 <schedule+0xe0>
            switch_to(next);
    802004e4:	fe043503          	ld	a0,-32(s0)
    802004e8:	124000ef          	jal	8020060c <switch_to>
            return;
    802004ec:	0880006f          	j	80200574 <schedule+0x164>
         }
        
        //If every threads counter is 0, set counter to its priority
         for (int i = 1; i < NR_TASKS; i++) {
    802004f0:	00100793          	li	a5,1
    802004f4:	fcf42c23          	sw	a5,-40(s0)
    802004f8:	0680006f          	j	80200560 <schedule+0x150>
             if (task[i]->state == TASK_RUNNING) {
    802004fc:	00005717          	auipc	a4,0x5
    80200500:	b1c70713          	addi	a4,a4,-1252 # 80205018 <task>
    80200504:	fd842783          	lw	a5,-40(s0)
    80200508:	00379793          	slli	a5,a5,0x3
    8020050c:	00f707b3          	add	a5,a4,a5
    80200510:	0007b783          	ld	a5,0(a5)
    80200514:	0007b783          	ld	a5,0(a5)
    80200518:	02079e63          	bnez	a5,80200554 <schedule+0x144>
                 task[i]->counter = task[i]->priority;
    8020051c:	00005717          	auipc	a4,0x5
    80200520:	afc70713          	addi	a4,a4,-1284 # 80205018 <task>
    80200524:	fd842783          	lw	a5,-40(s0)
    80200528:	00379793          	slli	a5,a5,0x3
    8020052c:	00f707b3          	add	a5,a4,a5
    80200530:	0007b703          	ld	a4,0(a5)
    80200534:	00005697          	auipc	a3,0x5
    80200538:	ae468693          	addi	a3,a3,-1308 # 80205018 <task>
    8020053c:	fd842783          	lw	a5,-40(s0)
    80200540:	00379793          	slli	a5,a5,0x3
    80200544:	00f687b3          	add	a5,a3,a5
    80200548:	0007b783          	ld	a5,0(a5)
    8020054c:	01073703          	ld	a4,16(a4)
    80200550:	00e7b423          	sd	a4,8(a5)
         for (int i = 1; i < NR_TASKS; i++) {
    80200554:	fd842783          	lw	a5,-40(s0)
    80200558:	0017879b          	addiw	a5,a5,1
    8020055c:	fcf42c23          	sw	a5,-40(s0)
    80200560:	fd842783          	lw	a5,-40(s0)
    80200564:	0007871b          	sext.w	a4,a5
    80200568:	00400793          	li	a5,4
    8020056c:	f8e7d8e3          	bge	a5,a4,802004fc <schedule+0xec>
     while (1) {
    80200570:	eb1ff06f          	j	80200420 <schedule+0x10>
             }
         }
     }
}
    80200574:	02813083          	ld	ra,40(sp)
    80200578:	02013403          	ld	s0,32(sp)
    8020057c:	03010113          	addi	sp,sp,48
    80200580:	00008067          	ret

0000000080200584 <do_timer>:



void do_timer(void) {
    80200584:	ff010113          	addi	sp,sp,-16
    80200588:	00113423          	sd	ra,8(sp)
    8020058c:	00813023          	sd	s0,0(sp)
    80200590:	01010413          	addi	s0,sp,16
    if (current == idle || current->counter == 0) {
    80200594:	00005797          	auipc	a5,0x5
    80200598:	a7c78793          	addi	a5,a5,-1412 # 80205010 <current>
    8020059c:	0007b703          	ld	a4,0(a5)
    802005a0:	00005797          	auipc	a5,0x5
    802005a4:	a6878793          	addi	a5,a5,-1432 # 80205008 <idle>
    802005a8:	0007b783          	ld	a5,0(a5)
    802005ac:	00f70c63          	beq	a4,a5,802005c4 <do_timer+0x40>
    802005b0:	00005797          	auipc	a5,0x5
    802005b4:	a6078793          	addi	a5,a5,-1440 # 80205010 <current>
    802005b8:	0007b783          	ld	a5,0(a5)
    802005bc:	0087b783          	ld	a5,8(a5)
    802005c0:	00079663          	bnez	a5,802005cc <do_timer+0x48>
        schedule();
    802005c4:	e4dff0ef          	jal	80200410 <schedule>
        return;
    802005c8:	0340006f          	j	802005fc <do_timer+0x78>
    }

    current->counter--;
    802005cc:	00005797          	auipc	a5,0x5
    802005d0:	a4478793          	addi	a5,a5,-1468 # 80205010 <current>
    802005d4:	0007b783          	ld	a5,0(a5)
    802005d8:	0087b703          	ld	a4,8(a5)
    802005dc:	fff70713          	addi	a4,a4,-1
    802005e0:	00e7b423          	sd	a4,8(a5)

    if (current->counter == 0) {
    802005e4:	00005797          	auipc	a5,0x5
    802005e8:	a2c78793          	addi	a5,a5,-1492 # 80205010 <current>
    802005ec:	0007b783          	ld	a5,0(a5)
    802005f0:	0087b783          	ld	a5,8(a5)
    802005f4:	00079463          	bnez	a5,802005fc <do_timer+0x78>
       schedule();
    802005f8:	e19ff0ef          	jal	80200410 <schedule>
    }
}
    802005fc:	00813083          	ld	ra,8(sp)
    80200600:	00013403          	ld	s0,0(sp)
    80200604:	01010113          	addi	sp,sp,16
    80200608:	00008067          	ret

000000008020060c <switch_to>:


void switch_to(struct task_struct *next) {
    8020060c:	fd010113          	addi	sp,sp,-48
    80200610:	02113423          	sd	ra,40(sp)
    80200614:	02813023          	sd	s0,32(sp)
    80200618:	03010413          	addi	s0,sp,48
    8020061c:	fca43c23          	sd	a0,-40(s0)
    if (current == next) {
    80200620:	00005797          	auipc	a5,0x5
    80200624:	9f078793          	addi	a5,a5,-1552 # 80205010 <current>
    80200628:	0007b783          	ld	a5,0(a5)
    8020062c:	fd843703          	ld	a4,-40(s0)
    80200630:	06f70063          	beq	a4,a5,80200690 <switch_to+0x84>
        return;
    }
    printk("switch to [PID = %d PRIORITY = %d COUNTER = %d]\n",
    80200634:	fd843783          	ld	a5,-40(s0)
    80200638:	0187b703          	ld	a4,24(a5)
    8020063c:	fd843783          	ld	a5,-40(s0)
    80200640:	0107b603          	ld	a2,16(a5)
    80200644:	fd843783          	ld	a5,-40(s0)
    80200648:	0087b783          	ld	a5,8(a5)
    8020064c:	00078693          	mv	a3,a5
    80200650:	00070593          	mv	a1,a4
    80200654:	00002517          	auipc	a0,0x2
    80200658:	9c450513          	addi	a0,a0,-1596 # 80202018 <_srodata+0x18>
    8020065c:	65c010ef          	jal	80201cb8 <printk>
           next->pid, next->priority, next->counter);

    struct task_struct *prev = current;
    80200660:	00005797          	auipc	a5,0x5
    80200664:	9b078793          	addi	a5,a5,-1616 # 80205010 <current>
    80200668:	0007b783          	ld	a5,0(a5)
    8020066c:	fef43423          	sd	a5,-24(s0)
    current = next;
    80200670:	00005797          	auipc	a5,0x5
    80200674:	9a078793          	addi	a5,a5,-1632 # 80205010 <current>
    80200678:	fd843703          	ld	a4,-40(s0)
    8020067c:	00e7b023          	sd	a4,0(a5)
    __switch_to(prev, next);
    80200680:	fd843583          	ld	a1,-40(s0)
    80200684:	fe843503          	ld	a0,-24(s0)
    80200688:	9d5ff0ef          	jal	8020005c <__switch_to>
    8020068c:	0080006f          	j	80200694 <switch_to+0x88>
        return;
    80200690:	00000013          	nop
}
    80200694:	02813083          	ld	ra,40(sp)
    80200698:	02013403          	ld	s0,32(sp)
    8020069c:	03010113          	addi	sp,sp,48
    802006a0:	00008067          	ret

00000000802006a4 <task_init>:

void task_init() {
    802006a4:	fe010113          	addi	sp,sp,-32
    802006a8:	00113c23          	sd	ra,24(sp)
    802006ac:	00813823          	sd	s0,16(sp)
    802006b0:	02010413          	addi	s0,sp,32
    srand(2024);
    802006b4:	7e800513          	li	a0,2024
    802006b8:	680010ef          	jal	80201d38 <srand>
    // 3. 由于 idle 不参与调度，可以将其 counter / priority 设置为 0
    // 4. 设置 idle 的 pid 为 0
    // 5. 将 current 和 task[0] 指向 idle

    /* YOUR CODE HERE */
    idle = (struct task_struct *) kalloc();
    802006bc:	bb9ff0ef          	jal	80200274 <kalloc>
    802006c0:	00050713          	mv	a4,a0
    802006c4:	00005797          	auipc	a5,0x5
    802006c8:	94478793          	addi	a5,a5,-1724 # 80205008 <idle>
    802006cc:	00e7b023          	sd	a4,0(a5)
    idle->state = TASK_RUNNING;
    802006d0:	00005797          	auipc	a5,0x5
    802006d4:	93878793          	addi	a5,a5,-1736 # 80205008 <idle>
    802006d8:	0007b783          	ld	a5,0(a5)
    802006dc:	0007b023          	sd	zero,0(a5)
    idle->counter = 0;
    802006e0:	00005797          	auipc	a5,0x5
    802006e4:	92878793          	addi	a5,a5,-1752 # 80205008 <idle>
    802006e8:	0007b783          	ld	a5,0(a5)
    802006ec:	0007b423          	sd	zero,8(a5)
    idle->priority = 0;
    802006f0:	00005797          	auipc	a5,0x5
    802006f4:	91878793          	addi	a5,a5,-1768 # 80205008 <idle>
    802006f8:	0007b783          	ld	a5,0(a5)
    802006fc:	0007b823          	sd	zero,16(a5)
    idle->pid = 0;
    80200700:	00005797          	auipc	a5,0x5
    80200704:	90878793          	addi	a5,a5,-1784 # 80205008 <idle>
    80200708:	0007b783          	ld	a5,0(a5)
    8020070c:	0007bc23          	sd	zero,24(a5)

    current = idle;
    80200710:	00005797          	auipc	a5,0x5
    80200714:	8f878793          	addi	a5,a5,-1800 # 80205008 <idle>
    80200718:	0007b703          	ld	a4,0(a5)
    8020071c:	00005797          	auipc	a5,0x5
    80200720:	8f478793          	addi	a5,a5,-1804 # 80205010 <current>
    80200724:	00e7b023          	sd	a4,0(a5)
    task[0] = idle;	
    80200728:	00005797          	auipc	a5,0x5
    8020072c:	8e078793          	addi	a5,a5,-1824 # 80205008 <idle>
    80200730:	0007b703          	ld	a4,0(a5)
    80200734:	00005797          	auipc	a5,0x5
    80200738:	8e478793          	addi	a5,a5,-1820 # 80205018 <task>
    8020073c:	00e7b023          	sd	a4,0(a5)
    // 3. 为 task[1] ~ task[NR_TASKS - 1] 设置 thread_struct 中的 ra 和 sp
    //     - ra 设置为 __dummy（见 4.2.2）的地址
    //     - sp 设置为该线程申请的物理页的高地址

    /* YOUR CODE HERE */
     for (int i = 1; i < NR_TASKS; i++) {
    80200740:	00100793          	li	a5,1
    80200744:	fef42623          	sw	a5,-20(s0)
    80200748:	12c0006f          	j	80200874 <task_init+0x1d0>
         task[i] = (struct task_struct *)kalloc();
    8020074c:	b29ff0ef          	jal	80200274 <kalloc>
    80200750:	00050693          	mv	a3,a0
    80200754:	00005717          	auipc	a4,0x5
    80200758:	8c470713          	addi	a4,a4,-1852 # 80205018 <task>
    8020075c:	fec42783          	lw	a5,-20(s0)
    80200760:	00379793          	slli	a5,a5,0x3
    80200764:	00f707b3          	add	a5,a4,a5
    80200768:	00d7b023          	sd	a3,0(a5)
         task[i]->state = TASK_RUNNING;
    8020076c:	00005717          	auipc	a4,0x5
    80200770:	8ac70713          	addi	a4,a4,-1876 # 80205018 <task>
    80200774:	fec42783          	lw	a5,-20(s0)
    80200778:	00379793          	slli	a5,a5,0x3
    8020077c:	00f707b3          	add	a5,a4,a5
    80200780:	0007b783          	ld	a5,0(a5)
    80200784:	0007b023          	sd	zero,0(a5)
         task[i]->counter = 0;
    80200788:	00005717          	auipc	a4,0x5
    8020078c:	89070713          	addi	a4,a4,-1904 # 80205018 <task>
    80200790:	fec42783          	lw	a5,-20(s0)
    80200794:	00379793          	slli	a5,a5,0x3
    80200798:	00f707b3          	add	a5,a4,a5
    8020079c:	0007b783          	ld	a5,0(a5)
    802007a0:	0007b423          	sd	zero,8(a5)
         task[i]->priority = 
             rand() % (PRIORITY_MAX - PRIORITY_MIN + 1) + PRIORITY_MIN;
    802007a4:	5d8010ef          	jal	80201d7c <rand>
    802007a8:	00050793          	mv	a5,a0
    802007ac:	00078713          	mv	a4,a5
    802007b0:	00a00793          	li	a5,10
    802007b4:	02f767bb          	remw	a5,a4,a5
    802007b8:	0007879b          	sext.w	a5,a5
    802007bc:	0017879b          	addiw	a5,a5,1
    802007c0:	0007869b          	sext.w	a3,a5
         task[i]->priority = 
    802007c4:	00005717          	auipc	a4,0x5
    802007c8:	85470713          	addi	a4,a4,-1964 # 80205018 <task>
    802007cc:	fec42783          	lw	a5,-20(s0)
    802007d0:	00379793          	slli	a5,a5,0x3
    802007d4:	00f707b3          	add	a5,a4,a5
    802007d8:	0007b783          	ld	a5,0(a5)
             rand() % (PRIORITY_MAX - PRIORITY_MIN + 1) + PRIORITY_MIN;
    802007dc:	00068713          	mv	a4,a3
         task[i]->priority = 
    802007e0:	00e7b823          	sd	a4,16(a5)
         task[i]->pid = i;
    802007e4:	00005717          	auipc	a4,0x5
    802007e8:	83470713          	addi	a4,a4,-1996 # 80205018 <task>
    802007ec:	fec42783          	lw	a5,-20(s0)
    802007f0:	00379793          	slli	a5,a5,0x3
    802007f4:	00f707b3          	add	a5,a4,a5
    802007f8:	0007b783          	ld	a5,0(a5)
    802007fc:	fec42703          	lw	a4,-20(s0)
    80200800:	00e7bc23          	sd	a4,24(a5)
         task[i]->thread.ra = (uint64_t)__dummy;
    80200804:	00005717          	auipc	a4,0x5
    80200808:	81470713          	addi	a4,a4,-2028 # 80205018 <task>
    8020080c:	fec42783          	lw	a5,-20(s0)
    80200810:	00379793          	slli	a5,a5,0x3
    80200814:	00f707b3          	add	a5,a4,a5
    80200818:	0007b783          	ld	a5,0(a5)
    8020081c:	00003717          	auipc	a4,0x3
    80200820:	82c73703          	ld	a4,-2004(a4) # 80203048 <_GLOBAL_OFFSET_TABLE_+0x10>
    80200824:	02e7b023          	sd	a4,32(a5)
         task[i]->thread.sp = (uint64_t)task[i] + PGSIZE;
    80200828:	00004717          	auipc	a4,0x4
    8020082c:	7f070713          	addi	a4,a4,2032 # 80205018 <task>
    80200830:	fec42783          	lw	a5,-20(s0)
    80200834:	00379793          	slli	a5,a5,0x3
    80200838:	00f707b3          	add	a5,a4,a5
    8020083c:	0007b783          	ld	a5,0(a5)
    80200840:	00078693          	mv	a3,a5
    80200844:	00004717          	auipc	a4,0x4
    80200848:	7d470713          	addi	a4,a4,2004 # 80205018 <task>
    8020084c:	fec42783          	lw	a5,-20(s0)
    80200850:	00379793          	slli	a5,a5,0x3
    80200854:	00f707b3          	add	a5,a4,a5
    80200858:	0007b783          	ld	a5,0(a5)
    8020085c:	00001737          	lui	a4,0x1
    80200860:	00e68733          	add	a4,a3,a4
    80200864:	02e7b423          	sd	a4,40(a5)
     for (int i = 1; i < NR_TASKS; i++) {
    80200868:	fec42783          	lw	a5,-20(s0)
    8020086c:	0017879b          	addiw	a5,a5,1
    80200870:	fef42623          	sw	a5,-20(s0)
    80200874:	fec42783          	lw	a5,-20(s0)
    80200878:	0007871b          	sext.w	a4,a5
    8020087c:	00400793          	li	a5,4
    80200880:	ece7d6e3          	bge	a5,a4,8020074c <task_init+0xa8>
     }

    printk("...task_init done!\n");
    80200884:	00001517          	auipc	a0,0x1
    80200888:	7cc50513          	addi	a0,a0,1996 # 80202050 <_srodata+0x50>
    8020088c:	42c010ef          	jal	80201cb8 <printk>
}
    80200890:	00000013          	nop
    80200894:	01813083          	ld	ra,24(sp)
    80200898:	01013403          	ld	s0,16(sp)
    8020089c:	02010113          	addi	sp,sp,32
    802008a0:	00008067          	ret

00000000802008a4 <dummy>:
int tasks_output_index = 0;
char expected_output[] = "2222222222111111133334222222222211111113";
#include "sbi.h"
#endif

void dummy() {
    802008a4:	fd010113          	addi	sp,sp,-48
    802008a8:	02113423          	sd	ra,40(sp)
    802008ac:	02813023          	sd	s0,32(sp)
    802008b0:	03010413          	addi	s0,sp,48
    uint64_t MOD = 1000000007;
    802008b4:	3b9ad7b7          	lui	a5,0x3b9ad
    802008b8:	a0778793          	addi	a5,a5,-1529 # 3b9aca07 <_skernel-0x448535f9>
    802008bc:	fcf43c23          	sd	a5,-40(s0)
    uint64_t auto_inc_local_var = 0;
    802008c0:	fe043423          	sd	zero,-24(s0)
    int last_counter = -1;
    802008c4:	fff00793          	li	a5,-1
    802008c8:	fef42223          	sw	a5,-28(s0)
    while (1) {
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
    802008cc:	fe442783          	lw	a5,-28(s0)
    802008d0:	0007871b          	sext.w	a4,a5
    802008d4:	fff00793          	li	a5,-1
    802008d8:	00f70e63          	beq	a4,a5,802008f4 <dummy+0x50>
    802008dc:	00004797          	auipc	a5,0x4
    802008e0:	73478793          	addi	a5,a5,1844 # 80205010 <current>
    802008e4:	0007b783          	ld	a5,0(a5)
    802008e8:	0087b703          	ld	a4,8(a5)
    802008ec:	fe442783          	lw	a5,-28(s0)
    802008f0:	fcf70ee3          	beq	a4,a5,802008cc <dummy+0x28>
    802008f4:	00004797          	auipc	a5,0x4
    802008f8:	71c78793          	addi	a5,a5,1820 # 80205010 <current>
    802008fc:	0007b783          	ld	a5,0(a5)
    80200900:	0087b783          	ld	a5,8(a5)
    80200904:	fc0784e3          	beqz	a5,802008cc <dummy+0x28>
            if (current->counter == 1) {
    80200908:	00004797          	auipc	a5,0x4
    8020090c:	70878793          	addi	a5,a5,1800 # 80205010 <current>
    80200910:	0007b783          	ld	a5,0(a5)
    80200914:	0087b703          	ld	a4,8(a5)
    80200918:	00100793          	li	a5,1
    8020091c:	00f71e63          	bne	a4,a5,80200938 <dummy+0x94>
                --(current->counter);   // forced the counter to be zero if this thread is going to be scheduled
    80200920:	00004797          	auipc	a5,0x4
    80200924:	6f078793          	addi	a5,a5,1776 # 80205010 <current>
    80200928:	0007b783          	ld	a5,0(a5)
    8020092c:	0087b703          	ld	a4,8(a5)
    80200930:	fff70713          	addi	a4,a4,-1 # fff <_skernel-0x801ff001>
    80200934:	00e7b423          	sd	a4,8(a5)
            }                           // in case that the new counter is also 1, leading the information not printed.
            last_counter = current->counter;
    80200938:	00004797          	auipc	a5,0x4
    8020093c:	6d878793          	addi	a5,a5,1752 # 80205010 <current>
    80200940:	0007b783          	ld	a5,0(a5)
    80200944:	0087b783          	ld	a5,8(a5)
    80200948:	fef42223          	sw	a5,-28(s0)
            auto_inc_local_var = (auto_inc_local_var + 1) % MOD;
    8020094c:	fe843783          	ld	a5,-24(s0)
    80200950:	00178713          	addi	a4,a5,1
    80200954:	fd843783          	ld	a5,-40(s0)
    80200958:	02f777b3          	remu	a5,a4,a5
    8020095c:	fef43423          	sd	a5,-24(s0)
            printk("[PID = %d] is running. auto_inc_local_var = %d\n", current->pid, auto_inc_local_var);
    80200960:	00004797          	auipc	a5,0x4
    80200964:	6b078793          	addi	a5,a5,1712 # 80205010 <current>
    80200968:	0007b783          	ld	a5,0(a5)
    8020096c:	0187b783          	ld	a5,24(a5)
    80200970:	fe843603          	ld	a2,-24(s0)
    80200974:	00078593          	mv	a1,a5
    80200978:	00001517          	auipc	a0,0x1
    8020097c:	6f050513          	addi	a0,a0,1776 # 80202068 <_srodata+0x68>
    80200980:	338010ef          	jal	80201cb8 <printk>
            #if TEST_SCHED
            tasks_output[tasks_output_index++] = current->pid + '0';
    80200984:	00004797          	auipc	a5,0x4
    80200988:	68c78793          	addi	a5,a5,1676 # 80205010 <current>
    8020098c:	0007b783          	ld	a5,0(a5)
    80200990:	0187b783          	ld	a5,24(a5)
    80200994:	0ff7f713          	zext.b	a4,a5
    80200998:	00004797          	auipc	a5,0x4
    8020099c:	6d078793          	addi	a5,a5,1744 # 80205068 <tasks_output_index>
    802009a0:	0007a783          	lw	a5,0(a5)
    802009a4:	0017869b          	addiw	a3,a5,1
    802009a8:	0006861b          	sext.w	a2,a3
    802009ac:	00004697          	auipc	a3,0x4
    802009b0:	6bc68693          	addi	a3,a3,1724 # 80205068 <tasks_output_index>
    802009b4:	00c6a023          	sw	a2,0(a3)
    802009b8:	0307071b          	addiw	a4,a4,48
    802009bc:	0ff77713          	zext.b	a4,a4
    802009c0:	00004697          	auipc	a3,0x4
    802009c4:	68068693          	addi	a3,a3,1664 # 80205040 <tasks_output>
    802009c8:	00f687b3          	add	a5,a3,a5
    802009cc:	00e78023          	sb	a4,0(a5)
            if (tasks_output_index == MAX_OUTPUT) {
    802009d0:	00004797          	auipc	a5,0x4
    802009d4:	69878793          	addi	a5,a5,1688 # 80205068 <tasks_output_index>
    802009d8:	0007a783          	lw	a5,0(a5)
    802009dc:	00078713          	mv	a4,a5
    802009e0:	02800793          	li	a5,40
    802009e4:	eef714e3          	bne	a4,a5,802008cc <dummy+0x28>
                for (int i = 0; i < MAX_OUTPUT; ++i) {
    802009e8:	fe042023          	sw	zero,-32(s0)
    802009ec:	0800006f          	j	80200a6c <dummy+0x1c8>
                    if (tasks_output[i] != expected_output[i]) {
    802009f0:	00004717          	auipc	a4,0x4
    802009f4:	65070713          	addi	a4,a4,1616 # 80205040 <tasks_output>
    802009f8:	fe042783          	lw	a5,-32(s0)
    802009fc:	00f707b3          	add	a5,a4,a5
    80200a00:	0007c683          	lbu	a3,0(a5)
    80200a04:	00002717          	auipc	a4,0x2
    80200a08:	60470713          	addi	a4,a4,1540 # 80203008 <expected_output>
    80200a0c:	fe042783          	lw	a5,-32(s0)
    80200a10:	00f707b3          	add	a5,a4,a5
    80200a14:	0007c783          	lbu	a5,0(a5)
    80200a18:	00068713          	mv	a4,a3
    80200a1c:	04f70263          	beq	a4,a5,80200a60 <dummy+0x1bc>
                        printk("\033[31mTest failed!\033[0m\n");
    80200a20:	00001517          	auipc	a0,0x1
    80200a24:	67850513          	addi	a0,a0,1656 # 80202098 <_srodata+0x98>
    80200a28:	290010ef          	jal	80201cb8 <printk>
                        printk("\033[31m    Expected: %s\033[0m\n", expected_output);
    80200a2c:	00002597          	auipc	a1,0x2
    80200a30:	5dc58593          	addi	a1,a1,1500 # 80203008 <expected_output>
    80200a34:	00001517          	auipc	a0,0x1
    80200a38:	67c50513          	addi	a0,a0,1660 # 802020b0 <_srodata+0xb0>
    80200a3c:	27c010ef          	jal	80201cb8 <printk>
                        printk("\033[31m    Got:      %s\033[0m\n", tasks_output);
    80200a40:	00004597          	auipc	a1,0x4
    80200a44:	60058593          	addi	a1,a1,1536 # 80205040 <tasks_output>
    80200a48:	00001517          	auipc	a0,0x1
    80200a4c:	68850513          	addi	a0,a0,1672 # 802020d0 <_srodata+0xd0>
    80200a50:	268010ef          	jal	80201cb8 <printk>
                        sbi_system_reset(SBI_SRST_RESET_TYPE_SHUTDOWN, SBI_SRST_RESET_REASON_NONE);
    80200a54:	00000593          	li	a1,0
    80200a58:	00000513          	li	a0,0
    80200a5c:	17c000ef          	jal	80200bd8 <sbi_system_reset>
                for (int i = 0; i < MAX_OUTPUT; ++i) {
    80200a60:	fe042783          	lw	a5,-32(s0)
    80200a64:	0017879b          	addiw	a5,a5,1
    80200a68:	fef42023          	sw	a5,-32(s0)
    80200a6c:	fe042783          	lw	a5,-32(s0)
    80200a70:	0007871b          	sext.w	a4,a5
    80200a74:	02700793          	li	a5,39
    80200a78:	f6e7dce3          	bge	a5,a4,802009f0 <dummy+0x14c>
                    }
                }
                printk("\033[32mTest passed!\033[0m\n");
    80200a7c:	00001517          	auipc	a0,0x1
    80200a80:	67450513          	addi	a0,a0,1652 # 802020f0 <_srodata+0xf0>
    80200a84:	234010ef          	jal	80201cb8 <printk>
                printk("\033[32m    Output: %s\033[0m\n", expected_output);
    80200a88:	00002597          	auipc	a1,0x2
    80200a8c:	58058593          	addi	a1,a1,1408 # 80203008 <expected_output>
    80200a90:	00001517          	auipc	a0,0x1
    80200a94:	67850513          	addi	a0,a0,1656 # 80202108 <_srodata+0x108>
    80200a98:	220010ef          	jal	80201cb8 <printk>
                sbi_system_reset(SBI_SRST_RESET_TYPE_SHUTDOWN, SBI_SRST_RESET_REASON_NONE);
    80200a9c:	00000593          	li	a1,0
    80200aa0:	00000513          	li	a0,0
    80200aa4:	134000ef          	jal	80200bd8 <sbi_system_reset>
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
    80200aa8:	e25ff06f          	j	802008cc <dummy+0x28>

0000000080200aac <sbi_ecall>:
    uint64_t arg1,
    uint64_t arg2,
    uint64_t arg3,
    uint64_t arg4,
    uint64_t arg5
) {
    80200aac:	f9010113          	addi	sp,sp,-112
    80200ab0:	06813423          	sd	s0,104(sp)
    80200ab4:	07010413          	addi	s0,sp,112
    80200ab8:	fca43423          	sd	a0,-56(s0)
    80200abc:	fcb43023          	sd	a1,-64(s0)
    80200ac0:	fac43c23          	sd	a2,-72(s0)
    80200ac4:	fad43823          	sd	a3,-80(s0)
    80200ac8:	fae43423          	sd	a4,-88(s0)
    80200acc:	faf43023          	sd	a5,-96(s0)
    80200ad0:	f9043c23          	sd	a6,-104(s0)
    80200ad4:	f9143823          	sd	a7,-112(s0)
    register uint64_t a0 asm("a0") = arg0;
    80200ad8:	fb843503          	ld	a0,-72(s0)
    register uint64_t a1 asm("a1") = arg1;
    80200adc:	fb043583          	ld	a1,-80(s0)
    register uint64_t a2 asm("a2") = arg2;
    80200ae0:	fa843603          	ld	a2,-88(s0)
    register uint64_t a3 asm("a3") = arg3;
    80200ae4:	fa043683          	ld	a3,-96(s0)
    register uint64_t a4 asm("a4") = arg4;
    80200ae8:	f9843703          	ld	a4,-104(s0)
    register uint64_t a5 asm("a5") = arg5;
    80200aec:	f9043783          	ld	a5,-112(s0)
    register uint64_t a6 asm("a6") = fid;
    80200af0:	fc043803          	ld	a6,-64(s0)
    register uint64_t a7 asm("a7") = eid;
    80200af4:	fc843883          	ld	a7,-56(s0)

    asm volatile (
    80200af8:	00000073          	ecall
        : "r"(a2), "r"(a3), "r"(a4), "r"(a5),
          "r"(a6), "r"(a7)
        : "memory"
    );

    struct sbiret ret = {
    80200afc:	00050793          	mv	a5,a0
    80200b00:	fcf43823          	sd	a5,-48(s0)
    80200b04:	00058793          	mv	a5,a1
    80200b08:	fcf43c23          	sd	a5,-40(s0)
        .error = a0,
        .value = a1
    };

    return ret;
    80200b0c:	fd043783          	ld	a5,-48(s0)
    80200b10:	fef43023          	sd	a5,-32(s0)
    80200b14:	fd843783          	ld	a5,-40(s0)
    80200b18:	fef43423          	sd	a5,-24(s0)
    80200b1c:	fe043703          	ld	a4,-32(s0)
    80200b20:	fe843783          	ld	a5,-24(s0)
    80200b24:	00070313          	mv	t1,a4
    80200b28:	00078393          	mv	t2,a5
    80200b2c:	00030713          	mv	a4,t1
    80200b30:	00038793          	mv	a5,t2
}
    80200b34:	00070513          	mv	a0,a4
    80200b38:	00078593          	mv	a1,a5
    80200b3c:	06813403          	ld	s0,104(sp)
    80200b40:	07010113          	addi	sp,sp,112
    80200b44:	00008067          	ret

0000000080200b48 <sbi_debug_console_write_byte>:

struct sbiret sbi_debug_console_write_byte(uint8_t byte) {
    80200b48:	fc010113          	addi	sp,sp,-64
    80200b4c:	02113c23          	sd	ra,56(sp)
    80200b50:	02813823          	sd	s0,48(sp)
    80200b54:	03213423          	sd	s2,40(sp)
    80200b58:	03313023          	sd	s3,32(sp)
    80200b5c:	04010413          	addi	s0,sp,64
    80200b60:	00050793          	mv	a5,a0
    80200b64:	fcf407a3          	sb	a5,-49(s0)
    return sbi_ecall(
    80200b68:	fcf44603          	lbu	a2,-49(s0)
    80200b6c:	00000893          	li	a7,0
    80200b70:	00000813          	li	a6,0
    80200b74:	00000793          	li	a5,0
    80200b78:	00000713          	li	a4,0
    80200b7c:	00000693          	li	a3,0
    80200b80:	00200593          	li	a1,2
    80200b84:	44424537          	lui	a0,0x44424
    80200b88:	34e50513          	addi	a0,a0,846 # 4442434e <_skernel-0x3bddbcb2>
    80200b8c:	f21ff0ef          	jal	80200aac <sbi_ecall>
    80200b90:	00050713          	mv	a4,a0
    80200b94:	00058793          	mv	a5,a1
    80200b98:	fce43823          	sd	a4,-48(s0)
    80200b9c:	fcf43c23          	sd	a5,-40(s0)
    80200ba0:	fd043703          	ld	a4,-48(s0)
    80200ba4:	fd843783          	ld	a5,-40(s0)
    80200ba8:	00070913          	mv	s2,a4
    80200bac:	00078993          	mv	s3,a5
    80200bb0:	00090713          	mv	a4,s2
    80200bb4:	00098793          	mv	a5,s3
        0x4442434E,   // Debug Console Extension
        0x2,          // Write Byte
        byte,
        0, 0, 0, 0, 0
    );
}
    80200bb8:	00070513          	mv	a0,a4
    80200bbc:	00078593          	mv	a1,a5
    80200bc0:	03813083          	ld	ra,56(sp)
    80200bc4:	03013403          	ld	s0,48(sp)
    80200bc8:	02813903          	ld	s2,40(sp)
    80200bcc:	02013983          	ld	s3,32(sp)
    80200bd0:	04010113          	addi	sp,sp,64
    80200bd4:	00008067          	ret

0000000080200bd8 <sbi_system_reset>:

struct sbiret sbi_system_reset(
    uint32_t reset_type,
    uint32_t reset_reason
) {
    80200bd8:	fc010113          	addi	sp,sp,-64
    80200bdc:	02113c23          	sd	ra,56(sp)
    80200be0:	02813823          	sd	s0,48(sp)
    80200be4:	03213423          	sd	s2,40(sp)
    80200be8:	03313023          	sd	s3,32(sp)
    80200bec:	04010413          	addi	s0,sp,64
    80200bf0:	00050793          	mv	a5,a0
    80200bf4:	00058713          	mv	a4,a1
    80200bf8:	fcf42623          	sw	a5,-52(s0)
    80200bfc:	00070793          	mv	a5,a4
    80200c00:	fcf42423          	sw	a5,-56(s0)
    return sbi_ecall(
    80200c04:	fcc46603          	lwu	a2,-52(s0)
    80200c08:	fc846683          	lwu	a3,-56(s0)
    80200c0c:	00000893          	li	a7,0
    80200c10:	00000813          	li	a6,0
    80200c14:	00000793          	li	a5,0
    80200c18:	00000713          	li	a4,0
    80200c1c:	00000593          	li	a1,0
    80200c20:	53525537          	lui	a0,0x53525
    80200c24:	35450513          	addi	a0,a0,852 # 53525354 <_skernel-0x2ccdacac>
    80200c28:	e85ff0ef          	jal	80200aac <sbi_ecall>
    80200c2c:	00050713          	mv	a4,a0
    80200c30:	00058793          	mv	a5,a1
    80200c34:	fce43823          	sd	a4,-48(s0)
    80200c38:	fcf43c23          	sd	a5,-40(s0)
    80200c3c:	fd043703          	ld	a4,-48(s0)
    80200c40:	fd843783          	ld	a5,-40(s0)
    80200c44:	00070913          	mv	s2,a4
    80200c48:	00078993          	mv	s3,a5
    80200c4c:	00090713          	mv	a4,s2
    80200c50:	00098793          	mv	a5,s3
        0x0,          // System Reset function
        reset_type,
        reset_reason,
        0, 0, 0, 0
    );
}
    80200c54:	00070513          	mv	a0,a4
    80200c58:	00078593          	mv	a1,a5
    80200c5c:	03813083          	ld	ra,56(sp)
    80200c60:	03013403          	ld	s0,48(sp)
    80200c64:	02813903          	ld	s2,40(sp)
    80200c68:	02013983          	ld	s3,32(sp)
    80200c6c:	04010113          	addi	sp,sp,64
    80200c70:	00008067          	ret

0000000080200c74 <sbi_set_timer>:

struct sbiret sbi_set_timer(uint64_t stime_value) {
    80200c74:	fc010113          	addi	sp,sp,-64
    80200c78:	02113c23          	sd	ra,56(sp)
    80200c7c:	02813823          	sd	s0,48(sp)
    80200c80:	03213423          	sd	s2,40(sp)
    80200c84:	03313023          	sd	s3,32(sp)
    80200c88:	04010413          	addi	s0,sp,64
    80200c8c:	fca43423          	sd	a0,-56(s0)
    return sbi_ecall(
    80200c90:	00000893          	li	a7,0
    80200c94:	00000813          	li	a6,0
    80200c98:	00000793          	li	a5,0
    80200c9c:	00000713          	li	a4,0
    80200ca0:	00000693          	li	a3,0
    80200ca4:	fc843603          	ld	a2,-56(s0)
    80200ca8:	00000593          	li	a1,0
    80200cac:	54495537          	lui	a0,0x54495
    80200cb0:	d4550513          	addi	a0,a0,-699 # 54494d45 <_skernel-0x2bd6b2bb>
    80200cb4:	df9ff0ef          	jal	80200aac <sbi_ecall>
    80200cb8:	00050713          	mv	a4,a0
    80200cbc:	00058793          	mv	a5,a1
    80200cc0:	fce43823          	sd	a4,-48(s0)
    80200cc4:	fcf43c23          	sd	a5,-40(s0)
    80200cc8:	fd043703          	ld	a4,-48(s0)
    80200ccc:	fd843783          	ld	a5,-40(s0)
    80200cd0:	00070913          	mv	s2,a4
    80200cd4:	00078993          	mv	s3,a5
    80200cd8:	00090713          	mv	a4,s2
    80200cdc:	00098793          	mv	a5,s3
        0x54494D45,
        0,
        stime_value,
        0, 0, 0, 0, 0
        );
}
    80200ce0:	00070513          	mv	a0,a4
    80200ce4:	00078593          	mv	a1,a5
    80200ce8:	03813083          	ld	ra,56(sp)
    80200cec:	03013403          	ld	s0,48(sp)
    80200cf0:	02813903          	ld	s2,40(sp)
    80200cf4:	02013983          	ld	s3,32(sp)
    80200cf8:	04010113          	addi	sp,sp,64
    80200cfc:	00008067          	ret

0000000080200d00 <trap_handler>:
#include "printk.h"
#include "proc.h"

void clock_set_next_event(void);

void trap_handler(uint64_t scause, uint64_t sepc) {
    80200d00:	fd010113          	addi	sp,sp,-48
    80200d04:	02113423          	sd	ra,40(sp)
    80200d08:	02813023          	sd	s0,32(sp)
    80200d0c:	03010413          	addi	s0,sp,48
    80200d10:	fca43c23          	sd	a0,-40(s0)
    80200d14:	fcb43823          	sd	a1,-48(s0)
    uint64_t is_interrupt = scause >> 63;
    80200d18:	fd843783          	ld	a5,-40(s0)
    80200d1c:	03f7d793          	srli	a5,a5,0x3f
    80200d20:	fef43423          	sd	a5,-24(s0)
    uint64_t cause = scause & 0x7fffffffffffffffUL;
    80200d24:	fd843703          	ld	a4,-40(s0)
    80200d28:	fff00793          	li	a5,-1
    80200d2c:	0017d793          	srli	a5,a5,0x1
    80200d30:	00f777b3          	and	a5,a4,a5
    80200d34:	fef43023          	sd	a5,-32(s0)
   
    if (is_interrupt && cause == 5) {
    80200d38:	fe843783          	ld	a5,-24(s0)
    80200d3c:	02078463          	beqz	a5,80200d64 <trap_handler+0x64>
    80200d40:	fe043703          	ld	a4,-32(s0)
    80200d44:	00500793          	li	a5,5
    80200d48:	00f71e63          	bne	a4,a5,80200d64 <trap_handler+0x64>
      printk("[S] Supervisor Mode Timer Interrupt\n");
    80200d4c:	00001517          	auipc	a0,0x1
    80200d50:	3dc50513          	addi	a0,a0,988 # 80202128 <_srodata+0x128>
    80200d54:	765000ef          	jal	80201cb8 <printk>

      clock_set_next_event();
    80200d58:	cd4ff0ef          	jal	8020022c <clock_set_next_event>
      do_timer();
    80200d5c:	829ff0ef          	jal	80200584 <do_timer>
    80200d60:	01c0006f          	j	80200d7c <trap_handler+0x7c>
    } else {


     printk("Unexpected trap: scause = %lx, spec = %lx\n",
    80200d64:	fd043603          	ld	a2,-48(s0)
    80200d68:	fd843583          	ld	a1,-40(s0)
    80200d6c:	00001517          	auipc	a0,0x1
    80200d70:	3e450513          	addi	a0,a0,996 # 80202150 <_srodata+0x150>
    80200d74:	745000ef          	jal	80201cb8 <printk>
            scause, sepc);
    }
}
    80200d78:	00000013          	nop
    80200d7c:	00000013          	nop
    80200d80:	02813083          	ld	ra,40(sp)
    80200d84:	02013403          	ld	s0,32(sp)
    80200d88:	03010113          	addi	sp,sp,48
    80200d8c:	00008067          	ret

0000000080200d90 <start_kernel>:
#include "printk.h"

extern void test();

int start_kernel() {
    80200d90:	ff010113          	addi	sp,sp,-16
    80200d94:	00113423          	sd	ra,8(sp)
    80200d98:	00813023          	sd	s0,0(sp)
    80200d9c:	01010413          	addi	s0,sp,16
    printk("2024");
    80200da0:	00001517          	auipc	a0,0x1
    80200da4:	3e050513          	addi	a0,a0,992 # 80202180 <_srodata+0x180>
    80200da8:	711000ef          	jal	80201cb8 <printk>
    printk(" ZJU Operating System\n");
    80200dac:	00001517          	auipc	a0,0x1
    80200db0:	3dc50513          	addi	a0,a0,988 # 80202188 <_srodata+0x188>
    80200db4:	705000ef          	jal	80201cb8 <printk>

    test();
    80200db8:	01c000ef          	jal	80200dd4 <test>
    return 0;
    80200dbc:	00000793          	li	a5,0
}
    80200dc0:	00078513          	mv	a0,a5
    80200dc4:	00813083          	ld	ra,8(sp)
    80200dc8:	00013403          	ld	s0,0(sp)
    80200dcc:	01010113          	addi	sp,sp,16
    80200dd0:	00008067          	ret

0000000080200dd4 <test>:
#include "sbi.h"

#include "printk.h"

void test() {
    80200dd4:	fe010113          	addi	sp,sp,-32
    80200dd8:	00113c23          	sd	ra,24(sp)
    80200ddc:	00813823          	sd	s0,16(sp)
    80200de0:	02010413          	addi	s0,sp,32
    int i = 0;
    80200de4:	fe042623          	sw	zero,-20(s0)
    while (1) {
        if ((++i) % 100000000 == 0) {
    80200de8:	fec42783          	lw	a5,-20(s0)
    80200dec:	0017879b          	addiw	a5,a5,1
    80200df0:	fef42623          	sw	a5,-20(s0)
    80200df4:	fec42783          	lw	a5,-20(s0)
    80200df8:	00078713          	mv	a4,a5
    80200dfc:	05f5e7b7          	lui	a5,0x5f5e
    80200e00:	1007879b          	addiw	a5,a5,256 # 5f5e100 <_skernel-0x7a2a1f00>
    80200e04:	02f767bb          	remw	a5,a4,a5
    80200e08:	0007879b          	sext.w	a5,a5
    80200e0c:	fc079ee3          	bnez	a5,80200de8 <test+0x14>
            printk("kernel is running!\n");
    80200e10:	00001517          	auipc	a0,0x1
    80200e14:	39050513          	addi	a0,a0,912 # 802021a0 <_srodata+0x1a0>
    80200e18:	6a1000ef          	jal	80201cb8 <printk>
            i = 0;
    80200e1c:	fe042623          	sw	zero,-20(s0)
        if ((++i) % 100000000 == 0) {
    80200e20:	fc9ff06f          	j	80200de8 <test+0x14>

0000000080200e24 <putc>:
// credit: 45gfg9 <45gfg9@45gfg9.net>

#include "printk.h"
#include "sbi.h"

int putc(int c) {
    80200e24:	fe010113          	addi	sp,sp,-32
    80200e28:	00113c23          	sd	ra,24(sp)
    80200e2c:	00813823          	sd	s0,16(sp)
    80200e30:	02010413          	addi	s0,sp,32
    80200e34:	00050793          	mv	a5,a0
    80200e38:	fef42623          	sw	a5,-20(s0)
    sbi_debug_console_write_byte(c);
    80200e3c:	fec42783          	lw	a5,-20(s0)
    80200e40:	0ff7f793          	zext.b	a5,a5
    80200e44:	00078513          	mv	a0,a5
    80200e48:	d01ff0ef          	jal	80200b48 <sbi_debug_console_write_byte>
    return (char)c;
    80200e4c:	fec42783          	lw	a5,-20(s0)
    80200e50:	0ff7f793          	zext.b	a5,a5
    80200e54:	0007879b          	sext.w	a5,a5
}
    80200e58:	00078513          	mv	a0,a5
    80200e5c:	01813083          	ld	ra,24(sp)
    80200e60:	01013403          	ld	s0,16(sp)
    80200e64:	02010113          	addi	sp,sp,32
    80200e68:	00008067          	ret

0000000080200e6c <isspace>:
    bool sign;
    int width;
    int prec;
};

int isspace(int c) {
    80200e6c:	fe010113          	addi	sp,sp,-32
    80200e70:	00813c23          	sd	s0,24(sp)
    80200e74:	02010413          	addi	s0,sp,32
    80200e78:	00050793          	mv	a5,a0
    80200e7c:	fef42623          	sw	a5,-20(s0)
    return c == ' ' || (c >= '\t' && c <= '\r');
    80200e80:	fec42783          	lw	a5,-20(s0)
    80200e84:	0007871b          	sext.w	a4,a5
    80200e88:	02000793          	li	a5,32
    80200e8c:	02f70263          	beq	a4,a5,80200eb0 <isspace+0x44>
    80200e90:	fec42783          	lw	a5,-20(s0)
    80200e94:	0007871b          	sext.w	a4,a5
    80200e98:	00800793          	li	a5,8
    80200e9c:	00e7de63          	bge	a5,a4,80200eb8 <isspace+0x4c>
    80200ea0:	fec42783          	lw	a5,-20(s0)
    80200ea4:	0007871b          	sext.w	a4,a5
    80200ea8:	00d00793          	li	a5,13
    80200eac:	00e7c663          	blt	a5,a4,80200eb8 <isspace+0x4c>
    80200eb0:	00100793          	li	a5,1
    80200eb4:	0080006f          	j	80200ebc <isspace+0x50>
    80200eb8:	00000793          	li	a5,0
}
    80200ebc:	00078513          	mv	a0,a5
    80200ec0:	01813403          	ld	s0,24(sp)
    80200ec4:	02010113          	addi	sp,sp,32
    80200ec8:	00008067          	ret

0000000080200ecc <strtol>:

long strtol(const char *restrict nptr, char **restrict endptr, int base) {
    80200ecc:	fb010113          	addi	sp,sp,-80
    80200ed0:	04113423          	sd	ra,72(sp)
    80200ed4:	04813023          	sd	s0,64(sp)
    80200ed8:	05010413          	addi	s0,sp,80
    80200edc:	fca43423          	sd	a0,-56(s0)
    80200ee0:	fcb43023          	sd	a1,-64(s0)
    80200ee4:	00060793          	mv	a5,a2
    80200ee8:	faf42e23          	sw	a5,-68(s0)
    long ret = 0;
    80200eec:	fe043423          	sd	zero,-24(s0)
    bool neg = false;
    80200ef0:	fe0403a3          	sb	zero,-25(s0)
    const char *p = nptr;
    80200ef4:	fc843783          	ld	a5,-56(s0)
    80200ef8:	fcf43c23          	sd	a5,-40(s0)

    while (isspace(*p)) {
    80200efc:	0100006f          	j	80200f0c <strtol+0x40>
        p++;
    80200f00:	fd843783          	ld	a5,-40(s0)
    80200f04:	00178793          	addi	a5,a5,1
    80200f08:	fcf43c23          	sd	a5,-40(s0)
    while (isspace(*p)) {
    80200f0c:	fd843783          	ld	a5,-40(s0)
    80200f10:	0007c783          	lbu	a5,0(a5)
    80200f14:	0007879b          	sext.w	a5,a5
    80200f18:	00078513          	mv	a0,a5
    80200f1c:	f51ff0ef          	jal	80200e6c <isspace>
    80200f20:	00050793          	mv	a5,a0
    80200f24:	fc079ee3          	bnez	a5,80200f00 <strtol+0x34>
    }

    if (*p == '-') {
    80200f28:	fd843783          	ld	a5,-40(s0)
    80200f2c:	0007c783          	lbu	a5,0(a5)
    80200f30:	00078713          	mv	a4,a5
    80200f34:	02d00793          	li	a5,45
    80200f38:	00f71e63          	bne	a4,a5,80200f54 <strtol+0x88>
        neg = true;
    80200f3c:	00100793          	li	a5,1
    80200f40:	fef403a3          	sb	a5,-25(s0)
        p++;
    80200f44:	fd843783          	ld	a5,-40(s0)
    80200f48:	00178793          	addi	a5,a5,1
    80200f4c:	fcf43c23          	sd	a5,-40(s0)
    80200f50:	0240006f          	j	80200f74 <strtol+0xa8>
    } else if (*p == '+') {
    80200f54:	fd843783          	ld	a5,-40(s0)
    80200f58:	0007c783          	lbu	a5,0(a5)
    80200f5c:	00078713          	mv	a4,a5
    80200f60:	02b00793          	li	a5,43
    80200f64:	00f71863          	bne	a4,a5,80200f74 <strtol+0xa8>
        p++;
    80200f68:	fd843783          	ld	a5,-40(s0)
    80200f6c:	00178793          	addi	a5,a5,1
    80200f70:	fcf43c23          	sd	a5,-40(s0)
    }

    if (base == 0) {
    80200f74:	fbc42783          	lw	a5,-68(s0)
    80200f78:	0007879b          	sext.w	a5,a5
    80200f7c:	06079c63          	bnez	a5,80200ff4 <strtol+0x128>
        if (*p == '0') {
    80200f80:	fd843783          	ld	a5,-40(s0)
    80200f84:	0007c783          	lbu	a5,0(a5)
    80200f88:	00078713          	mv	a4,a5
    80200f8c:	03000793          	li	a5,48
    80200f90:	04f71e63          	bne	a4,a5,80200fec <strtol+0x120>
            p++;
    80200f94:	fd843783          	ld	a5,-40(s0)
    80200f98:	00178793          	addi	a5,a5,1
    80200f9c:	fcf43c23          	sd	a5,-40(s0)
            if (*p == 'x' || *p == 'X') {
    80200fa0:	fd843783          	ld	a5,-40(s0)
    80200fa4:	0007c783          	lbu	a5,0(a5)
    80200fa8:	00078713          	mv	a4,a5
    80200fac:	07800793          	li	a5,120
    80200fb0:	00f70c63          	beq	a4,a5,80200fc8 <strtol+0xfc>
    80200fb4:	fd843783          	ld	a5,-40(s0)
    80200fb8:	0007c783          	lbu	a5,0(a5)
    80200fbc:	00078713          	mv	a4,a5
    80200fc0:	05800793          	li	a5,88
    80200fc4:	00f71e63          	bne	a4,a5,80200fe0 <strtol+0x114>
                base = 16;
    80200fc8:	01000793          	li	a5,16
    80200fcc:	faf42e23          	sw	a5,-68(s0)
                p++;
    80200fd0:	fd843783          	ld	a5,-40(s0)
    80200fd4:	00178793          	addi	a5,a5,1
    80200fd8:	fcf43c23          	sd	a5,-40(s0)
    80200fdc:	0180006f          	j	80200ff4 <strtol+0x128>
            } else {
                base = 8;
    80200fe0:	00800793          	li	a5,8
    80200fe4:	faf42e23          	sw	a5,-68(s0)
    80200fe8:	00c0006f          	j	80200ff4 <strtol+0x128>
            }
        } else {
            base = 10;
    80200fec:	00a00793          	li	a5,10
    80200ff0:	faf42e23          	sw	a5,-68(s0)
        }
    }

    while (1) {
        int digit;
        if (*p >= '0' && *p <= '9') {
    80200ff4:	fd843783          	ld	a5,-40(s0)
    80200ff8:	0007c783          	lbu	a5,0(a5)
    80200ffc:	00078713          	mv	a4,a5
    80201000:	02f00793          	li	a5,47
    80201004:	02e7f863          	bgeu	a5,a4,80201034 <strtol+0x168>
    80201008:	fd843783          	ld	a5,-40(s0)
    8020100c:	0007c783          	lbu	a5,0(a5)
    80201010:	00078713          	mv	a4,a5
    80201014:	03900793          	li	a5,57
    80201018:	00e7ee63          	bltu	a5,a4,80201034 <strtol+0x168>
            digit = *p - '0';
    8020101c:	fd843783          	ld	a5,-40(s0)
    80201020:	0007c783          	lbu	a5,0(a5)
    80201024:	0007879b          	sext.w	a5,a5
    80201028:	fd07879b          	addiw	a5,a5,-48
    8020102c:	fcf42a23          	sw	a5,-44(s0)
    80201030:	0800006f          	j	802010b0 <strtol+0x1e4>
        } else if (*p >= 'a' && *p <= 'z') {
    80201034:	fd843783          	ld	a5,-40(s0)
    80201038:	0007c783          	lbu	a5,0(a5)
    8020103c:	00078713          	mv	a4,a5
    80201040:	06000793          	li	a5,96
    80201044:	02e7f863          	bgeu	a5,a4,80201074 <strtol+0x1a8>
    80201048:	fd843783          	ld	a5,-40(s0)
    8020104c:	0007c783          	lbu	a5,0(a5)
    80201050:	00078713          	mv	a4,a5
    80201054:	07a00793          	li	a5,122
    80201058:	00e7ee63          	bltu	a5,a4,80201074 <strtol+0x1a8>
            digit = *p - ('a' - 10);
    8020105c:	fd843783          	ld	a5,-40(s0)
    80201060:	0007c783          	lbu	a5,0(a5)
    80201064:	0007879b          	sext.w	a5,a5
    80201068:	fa97879b          	addiw	a5,a5,-87
    8020106c:	fcf42a23          	sw	a5,-44(s0)
    80201070:	0400006f          	j	802010b0 <strtol+0x1e4>
        } else if (*p >= 'A' && *p <= 'Z') {
    80201074:	fd843783          	ld	a5,-40(s0)
    80201078:	0007c783          	lbu	a5,0(a5)
    8020107c:	00078713          	mv	a4,a5
    80201080:	04000793          	li	a5,64
    80201084:	06e7f863          	bgeu	a5,a4,802010f4 <strtol+0x228>
    80201088:	fd843783          	ld	a5,-40(s0)
    8020108c:	0007c783          	lbu	a5,0(a5)
    80201090:	00078713          	mv	a4,a5
    80201094:	05a00793          	li	a5,90
    80201098:	04e7ee63          	bltu	a5,a4,802010f4 <strtol+0x228>
            digit = *p - ('A' - 10);
    8020109c:	fd843783          	ld	a5,-40(s0)
    802010a0:	0007c783          	lbu	a5,0(a5)
    802010a4:	0007879b          	sext.w	a5,a5
    802010a8:	fc97879b          	addiw	a5,a5,-55
    802010ac:	fcf42a23          	sw	a5,-44(s0)
        } else {
            break;
        }

        if (digit >= base) {
    802010b0:	fd442783          	lw	a5,-44(s0)
    802010b4:	00078713          	mv	a4,a5
    802010b8:	fbc42783          	lw	a5,-68(s0)
    802010bc:	0007071b          	sext.w	a4,a4
    802010c0:	0007879b          	sext.w	a5,a5
    802010c4:	02f75663          	bge	a4,a5,802010f0 <strtol+0x224>
            break;
        }

        ret = ret * base + digit;
    802010c8:	fbc42703          	lw	a4,-68(s0)
    802010cc:	fe843783          	ld	a5,-24(s0)
    802010d0:	02f70733          	mul	a4,a4,a5
    802010d4:	fd442783          	lw	a5,-44(s0)
    802010d8:	00f707b3          	add	a5,a4,a5
    802010dc:	fef43423          	sd	a5,-24(s0)
        p++;
    802010e0:	fd843783          	ld	a5,-40(s0)
    802010e4:	00178793          	addi	a5,a5,1
    802010e8:	fcf43c23          	sd	a5,-40(s0)
    while (1) {
    802010ec:	f09ff06f          	j	80200ff4 <strtol+0x128>
            break;
    802010f0:	00000013          	nop
    }

    if (endptr) {
    802010f4:	fc043783          	ld	a5,-64(s0)
    802010f8:	00078863          	beqz	a5,80201108 <strtol+0x23c>
        *endptr = (char *)p;
    802010fc:	fc043783          	ld	a5,-64(s0)
    80201100:	fd843703          	ld	a4,-40(s0)
    80201104:	00e7b023          	sd	a4,0(a5)
    }

    return neg ? -ret : ret;
    80201108:	fe744783          	lbu	a5,-25(s0)
    8020110c:	0ff7f793          	zext.b	a5,a5
    80201110:	00078863          	beqz	a5,80201120 <strtol+0x254>
    80201114:	fe843783          	ld	a5,-24(s0)
    80201118:	40f007b3          	neg	a5,a5
    8020111c:	0080006f          	j	80201124 <strtol+0x258>
    80201120:	fe843783          	ld	a5,-24(s0)
}
    80201124:	00078513          	mv	a0,a5
    80201128:	04813083          	ld	ra,72(sp)
    8020112c:	04013403          	ld	s0,64(sp)
    80201130:	05010113          	addi	sp,sp,80
    80201134:	00008067          	ret

0000000080201138 <puts_wo_nl>:

// puts without newline
static int puts_wo_nl(int (*putch)(int), const char *s) {
    80201138:	fd010113          	addi	sp,sp,-48
    8020113c:	02113423          	sd	ra,40(sp)
    80201140:	02813023          	sd	s0,32(sp)
    80201144:	03010413          	addi	s0,sp,48
    80201148:	fca43c23          	sd	a0,-40(s0)
    8020114c:	fcb43823          	sd	a1,-48(s0)
    if (!s) {
    80201150:	fd043783          	ld	a5,-48(s0)
    80201154:	00079863          	bnez	a5,80201164 <puts_wo_nl+0x2c>
        s = "(null)";
    80201158:	00001797          	auipc	a5,0x1
    8020115c:	06078793          	addi	a5,a5,96 # 802021b8 <_srodata+0x1b8>
    80201160:	fcf43823          	sd	a5,-48(s0)
    }
    const char *p = s;
    80201164:	fd043783          	ld	a5,-48(s0)
    80201168:	fef43423          	sd	a5,-24(s0)
    while (*p) {
    8020116c:	0240006f          	j	80201190 <puts_wo_nl+0x58>
        putch(*p++);
    80201170:	fe843783          	ld	a5,-24(s0)
    80201174:	00178713          	addi	a4,a5,1
    80201178:	fee43423          	sd	a4,-24(s0)
    8020117c:	0007c783          	lbu	a5,0(a5)
    80201180:	0007871b          	sext.w	a4,a5
    80201184:	fd843783          	ld	a5,-40(s0)
    80201188:	00070513          	mv	a0,a4
    8020118c:	000780e7          	jalr	a5
    while (*p) {
    80201190:	fe843783          	ld	a5,-24(s0)
    80201194:	0007c783          	lbu	a5,0(a5)
    80201198:	fc079ce3          	bnez	a5,80201170 <puts_wo_nl+0x38>
    }
    return p - s;
    8020119c:	fe843703          	ld	a4,-24(s0)
    802011a0:	fd043783          	ld	a5,-48(s0)
    802011a4:	40f707b3          	sub	a5,a4,a5
    802011a8:	0007879b          	sext.w	a5,a5
}
    802011ac:	00078513          	mv	a0,a5
    802011b0:	02813083          	ld	ra,40(sp)
    802011b4:	02013403          	ld	s0,32(sp)
    802011b8:	03010113          	addi	sp,sp,48
    802011bc:	00008067          	ret

00000000802011c0 <print_dec_int>:

static int print_dec_int(int (*putch)(int), unsigned long num, bool is_signed, struct fmt_flags *flags) {
    802011c0:	f9010113          	addi	sp,sp,-112
    802011c4:	06113423          	sd	ra,104(sp)
    802011c8:	06813023          	sd	s0,96(sp)
    802011cc:	07010413          	addi	s0,sp,112
    802011d0:	faa43423          	sd	a0,-88(s0)
    802011d4:	fab43023          	sd	a1,-96(s0)
    802011d8:	00060793          	mv	a5,a2
    802011dc:	f8d43823          	sd	a3,-112(s0)
    802011e0:	f8f40fa3          	sb	a5,-97(s0)
    if (is_signed && num == 0x8000000000000000UL) {
    802011e4:	f9f44783          	lbu	a5,-97(s0)
    802011e8:	0ff7f793          	zext.b	a5,a5
    802011ec:	02078663          	beqz	a5,80201218 <print_dec_int+0x58>
    802011f0:	fa043703          	ld	a4,-96(s0)
    802011f4:	fff00793          	li	a5,-1
    802011f8:	03f79793          	slli	a5,a5,0x3f
    802011fc:	00f71e63          	bne	a4,a5,80201218 <print_dec_int+0x58>
        // special case for 0x8000000000000000
        return puts_wo_nl(putch, "-9223372036854775808");
    80201200:	00001597          	auipc	a1,0x1
    80201204:	fc058593          	addi	a1,a1,-64 # 802021c0 <_srodata+0x1c0>
    80201208:	fa843503          	ld	a0,-88(s0)
    8020120c:	f2dff0ef          	jal	80201138 <puts_wo_nl>
    80201210:	00050793          	mv	a5,a0
    80201214:	2a00006f          	j	802014b4 <print_dec_int+0x2f4>
    }

    if (flags->prec == 0 && num == 0) {
    80201218:	f9043783          	ld	a5,-112(s0)
    8020121c:	00c7a783          	lw	a5,12(a5)
    80201220:	00079a63          	bnez	a5,80201234 <print_dec_int+0x74>
    80201224:	fa043783          	ld	a5,-96(s0)
    80201228:	00079663          	bnez	a5,80201234 <print_dec_int+0x74>
        return 0;
    8020122c:	00000793          	li	a5,0
    80201230:	2840006f          	j	802014b4 <print_dec_int+0x2f4>
    }

    bool neg = false;
    80201234:	fe0407a3          	sb	zero,-17(s0)

    if (is_signed && (long)num < 0) {
    80201238:	f9f44783          	lbu	a5,-97(s0)
    8020123c:	0ff7f793          	zext.b	a5,a5
    80201240:	02078063          	beqz	a5,80201260 <print_dec_int+0xa0>
    80201244:	fa043783          	ld	a5,-96(s0)
    80201248:	0007dc63          	bgez	a5,80201260 <print_dec_int+0xa0>
        neg = true;
    8020124c:	00100793          	li	a5,1
    80201250:	fef407a3          	sb	a5,-17(s0)
        num = -num;
    80201254:	fa043783          	ld	a5,-96(s0)
    80201258:	40f007b3          	neg	a5,a5
    8020125c:	faf43023          	sd	a5,-96(s0)
    }

    char buf[20];
    int decdigits = 0;
    80201260:	fe042423          	sw	zero,-24(s0)

    bool has_sign_char = is_signed && (neg || flags->sign || flags->spaceflag);
    80201264:	f9f44783          	lbu	a5,-97(s0)
    80201268:	0ff7f793          	zext.b	a5,a5
    8020126c:	02078863          	beqz	a5,8020129c <print_dec_int+0xdc>
    80201270:	fef44783          	lbu	a5,-17(s0)
    80201274:	0ff7f793          	zext.b	a5,a5
    80201278:	00079e63          	bnez	a5,80201294 <print_dec_int+0xd4>
    8020127c:	f9043783          	ld	a5,-112(s0)
    80201280:	0057c783          	lbu	a5,5(a5)
    80201284:	00079863          	bnez	a5,80201294 <print_dec_int+0xd4>
    80201288:	f9043783          	ld	a5,-112(s0)
    8020128c:	0047c783          	lbu	a5,4(a5)
    80201290:	00078663          	beqz	a5,8020129c <print_dec_int+0xdc>
    80201294:	00100793          	li	a5,1
    80201298:	0080006f          	j	802012a0 <print_dec_int+0xe0>
    8020129c:	00000793          	li	a5,0
    802012a0:	fcf40ba3          	sb	a5,-41(s0)
    802012a4:	fd744783          	lbu	a5,-41(s0)
    802012a8:	0017f793          	andi	a5,a5,1
    802012ac:	fcf40ba3          	sb	a5,-41(s0)

    do {
        buf[decdigits++] = num % 10 + '0';
    802012b0:	fa043703          	ld	a4,-96(s0)
    802012b4:	00a00793          	li	a5,10
    802012b8:	02f777b3          	remu	a5,a4,a5
    802012bc:	0ff7f713          	zext.b	a4,a5
    802012c0:	fe842783          	lw	a5,-24(s0)
    802012c4:	0017869b          	addiw	a3,a5,1
    802012c8:	fed42423          	sw	a3,-24(s0)
    802012cc:	0307071b          	addiw	a4,a4,48
    802012d0:	0ff77713          	zext.b	a4,a4
    802012d4:	ff078793          	addi	a5,a5,-16
    802012d8:	008787b3          	add	a5,a5,s0
    802012dc:	fce78423          	sb	a4,-56(a5)
        num /= 10;
    802012e0:	fa043703          	ld	a4,-96(s0)
    802012e4:	00a00793          	li	a5,10
    802012e8:	02f757b3          	divu	a5,a4,a5
    802012ec:	faf43023          	sd	a5,-96(s0)
    } while (num);
    802012f0:	fa043783          	ld	a5,-96(s0)
    802012f4:	fa079ee3          	bnez	a5,802012b0 <print_dec_int+0xf0>

    if (flags->prec == -1 && flags->zeroflag) {
    802012f8:	f9043783          	ld	a5,-112(s0)
    802012fc:	00c7a783          	lw	a5,12(a5)
    80201300:	00078713          	mv	a4,a5
    80201304:	fff00793          	li	a5,-1
    80201308:	02f71063          	bne	a4,a5,80201328 <print_dec_int+0x168>
    8020130c:	f9043783          	ld	a5,-112(s0)
    80201310:	0037c783          	lbu	a5,3(a5)
    80201314:	00078a63          	beqz	a5,80201328 <print_dec_int+0x168>
        flags->prec = flags->width;
    80201318:	f9043783          	ld	a5,-112(s0)
    8020131c:	0087a703          	lw	a4,8(a5)
    80201320:	f9043783          	ld	a5,-112(s0)
    80201324:	00e7a623          	sw	a4,12(a5)
    }

    int written = 0;
    80201328:	fe042223          	sw	zero,-28(s0)

    for (int i = flags->width - __MAX(decdigits, flags->prec) - has_sign_char; i > 0; i--) {
    8020132c:	f9043783          	ld	a5,-112(s0)
    80201330:	0087a703          	lw	a4,8(a5)
    80201334:	fe842783          	lw	a5,-24(s0)
    80201338:	fcf42823          	sw	a5,-48(s0)
    8020133c:	f9043783          	ld	a5,-112(s0)
    80201340:	00c7a783          	lw	a5,12(a5)
    80201344:	fcf42623          	sw	a5,-52(s0)
    80201348:	fd042783          	lw	a5,-48(s0)
    8020134c:	00078593          	mv	a1,a5
    80201350:	fcc42783          	lw	a5,-52(s0)
    80201354:	00078613          	mv	a2,a5
    80201358:	0006069b          	sext.w	a3,a2
    8020135c:	0005879b          	sext.w	a5,a1
    80201360:	00f6d463          	bge	a3,a5,80201368 <print_dec_int+0x1a8>
    80201364:	00058613          	mv	a2,a1
    80201368:	0006079b          	sext.w	a5,a2
    8020136c:	40f707bb          	subw	a5,a4,a5
    80201370:	0007871b          	sext.w	a4,a5
    80201374:	fd744783          	lbu	a5,-41(s0)
    80201378:	0007879b          	sext.w	a5,a5
    8020137c:	40f707bb          	subw	a5,a4,a5
    80201380:	fef42023          	sw	a5,-32(s0)
    80201384:	0280006f          	j	802013ac <print_dec_int+0x1ec>
        putch(' ');
    80201388:	fa843783          	ld	a5,-88(s0)
    8020138c:	02000513          	li	a0,32
    80201390:	000780e7          	jalr	a5
        ++written;
    80201394:	fe442783          	lw	a5,-28(s0)
    80201398:	0017879b          	addiw	a5,a5,1
    8020139c:	fef42223          	sw	a5,-28(s0)
    for (int i = flags->width - __MAX(decdigits, flags->prec) - has_sign_char; i > 0; i--) {
    802013a0:	fe042783          	lw	a5,-32(s0)
    802013a4:	fff7879b          	addiw	a5,a5,-1
    802013a8:	fef42023          	sw	a5,-32(s0)
    802013ac:	fe042783          	lw	a5,-32(s0)
    802013b0:	0007879b          	sext.w	a5,a5
    802013b4:	fcf04ae3          	bgtz	a5,80201388 <print_dec_int+0x1c8>
    }

    if (has_sign_char) {
    802013b8:	fd744783          	lbu	a5,-41(s0)
    802013bc:	0ff7f793          	zext.b	a5,a5
    802013c0:	04078463          	beqz	a5,80201408 <print_dec_int+0x248>
        putch(neg ? '-' : flags->sign ? '+' : ' ');
    802013c4:	fef44783          	lbu	a5,-17(s0)
    802013c8:	0ff7f793          	zext.b	a5,a5
    802013cc:	00078663          	beqz	a5,802013d8 <print_dec_int+0x218>
    802013d0:	02d00793          	li	a5,45
    802013d4:	01c0006f          	j	802013f0 <print_dec_int+0x230>
    802013d8:	f9043783          	ld	a5,-112(s0)
    802013dc:	0057c783          	lbu	a5,5(a5)
    802013e0:	00078663          	beqz	a5,802013ec <print_dec_int+0x22c>
    802013e4:	02b00793          	li	a5,43
    802013e8:	0080006f          	j	802013f0 <print_dec_int+0x230>
    802013ec:	02000793          	li	a5,32
    802013f0:	fa843703          	ld	a4,-88(s0)
    802013f4:	00078513          	mv	a0,a5
    802013f8:	000700e7          	jalr	a4
        ++written;
    802013fc:	fe442783          	lw	a5,-28(s0)
    80201400:	0017879b          	addiw	a5,a5,1
    80201404:	fef42223          	sw	a5,-28(s0)
    }

    for (int i = decdigits; i < flags->prec - has_sign_char; i++) {
    80201408:	fe842783          	lw	a5,-24(s0)
    8020140c:	fcf42e23          	sw	a5,-36(s0)
    80201410:	0280006f          	j	80201438 <print_dec_int+0x278>
        putch('0');
    80201414:	fa843783          	ld	a5,-88(s0)
    80201418:	03000513          	li	a0,48
    8020141c:	000780e7          	jalr	a5
        ++written;
    80201420:	fe442783          	lw	a5,-28(s0)
    80201424:	0017879b          	addiw	a5,a5,1
    80201428:	fef42223          	sw	a5,-28(s0)
    for (int i = decdigits; i < flags->prec - has_sign_char; i++) {
    8020142c:	fdc42783          	lw	a5,-36(s0)
    80201430:	0017879b          	addiw	a5,a5,1
    80201434:	fcf42e23          	sw	a5,-36(s0)
    80201438:	f9043783          	ld	a5,-112(s0)
    8020143c:	00c7a703          	lw	a4,12(a5)
    80201440:	fd744783          	lbu	a5,-41(s0)
    80201444:	0007879b          	sext.w	a5,a5
    80201448:	40f707bb          	subw	a5,a4,a5
    8020144c:	0007871b          	sext.w	a4,a5
    80201450:	fdc42783          	lw	a5,-36(s0)
    80201454:	0007879b          	sext.w	a5,a5
    80201458:	fae7cee3          	blt	a5,a4,80201414 <print_dec_int+0x254>
    }

    for (int i = decdigits - 1; i >= 0; i--) {
    8020145c:	fe842783          	lw	a5,-24(s0)
    80201460:	fff7879b          	addiw	a5,a5,-1
    80201464:	fcf42c23          	sw	a5,-40(s0)
    80201468:	03c0006f          	j	802014a4 <print_dec_int+0x2e4>
        putch(buf[i]);
    8020146c:	fd842783          	lw	a5,-40(s0)
    80201470:	ff078793          	addi	a5,a5,-16
    80201474:	008787b3          	add	a5,a5,s0
    80201478:	fc87c783          	lbu	a5,-56(a5)
    8020147c:	0007871b          	sext.w	a4,a5
    80201480:	fa843783          	ld	a5,-88(s0)
    80201484:	00070513          	mv	a0,a4
    80201488:	000780e7          	jalr	a5
        ++written;
    8020148c:	fe442783          	lw	a5,-28(s0)
    80201490:	0017879b          	addiw	a5,a5,1
    80201494:	fef42223          	sw	a5,-28(s0)
    for (int i = decdigits - 1; i >= 0; i--) {
    80201498:	fd842783          	lw	a5,-40(s0)
    8020149c:	fff7879b          	addiw	a5,a5,-1
    802014a0:	fcf42c23          	sw	a5,-40(s0)
    802014a4:	fd842783          	lw	a5,-40(s0)
    802014a8:	0007879b          	sext.w	a5,a5
    802014ac:	fc07d0e3          	bgez	a5,8020146c <print_dec_int+0x2ac>
    }

    return written;
    802014b0:	fe442783          	lw	a5,-28(s0)
}
    802014b4:	00078513          	mv	a0,a5
    802014b8:	06813083          	ld	ra,104(sp)
    802014bc:	06013403          	ld	s0,96(sp)
    802014c0:	07010113          	addi	sp,sp,112
    802014c4:	00008067          	ret

00000000802014c8 <vprintfmt>:

int vprintfmt(int (*putch)(int), const char *fmt, va_list vl) {
    802014c8:	f4010113          	addi	sp,sp,-192
    802014cc:	0a113c23          	sd	ra,184(sp)
    802014d0:	0a813823          	sd	s0,176(sp)
    802014d4:	0c010413          	addi	s0,sp,192
    802014d8:	f4a43c23          	sd	a0,-168(s0)
    802014dc:	f4b43823          	sd	a1,-176(s0)
    802014e0:	f4c43423          	sd	a2,-184(s0)
    static const char lowerxdigits[] = "0123456789abcdef";
    static const char upperxdigits[] = "0123456789ABCDEF";

    struct fmt_flags flags = {};
    802014e4:	f8043023          	sd	zero,-128(s0)
    802014e8:	f8043423          	sd	zero,-120(s0)

    int written = 0;
    802014ec:	fe042623          	sw	zero,-20(s0)

    for (; *fmt; fmt++) {
    802014f0:	7a40006f          	j	80201c94 <vprintfmt+0x7cc>
        if (flags.in_format) {
    802014f4:	f8044783          	lbu	a5,-128(s0)
    802014f8:	72078e63          	beqz	a5,80201c34 <vprintfmt+0x76c>
            if (*fmt == '#') {
    802014fc:	f5043783          	ld	a5,-176(s0)
    80201500:	0007c783          	lbu	a5,0(a5)
    80201504:	00078713          	mv	a4,a5
    80201508:	02300793          	li	a5,35
    8020150c:	00f71863          	bne	a4,a5,8020151c <vprintfmt+0x54>
                flags.sharpflag = true;
    80201510:	00100793          	li	a5,1
    80201514:	f8f40123          	sb	a5,-126(s0)
    80201518:	7700006f          	j	80201c88 <vprintfmt+0x7c0>
            } else if (*fmt == '0') {
    8020151c:	f5043783          	ld	a5,-176(s0)
    80201520:	0007c783          	lbu	a5,0(a5)
    80201524:	00078713          	mv	a4,a5
    80201528:	03000793          	li	a5,48
    8020152c:	00f71863          	bne	a4,a5,8020153c <vprintfmt+0x74>
                flags.zeroflag = true;
    80201530:	00100793          	li	a5,1
    80201534:	f8f401a3          	sb	a5,-125(s0)
    80201538:	7500006f          	j	80201c88 <vprintfmt+0x7c0>
            } else if (*fmt == 'l' || *fmt == 'z' || *fmt == 't' || *fmt == 'j') {
    8020153c:	f5043783          	ld	a5,-176(s0)
    80201540:	0007c783          	lbu	a5,0(a5)
    80201544:	00078713          	mv	a4,a5
    80201548:	06c00793          	li	a5,108
    8020154c:	04f70063          	beq	a4,a5,8020158c <vprintfmt+0xc4>
    80201550:	f5043783          	ld	a5,-176(s0)
    80201554:	0007c783          	lbu	a5,0(a5)
    80201558:	00078713          	mv	a4,a5
    8020155c:	07a00793          	li	a5,122
    80201560:	02f70663          	beq	a4,a5,8020158c <vprintfmt+0xc4>
    80201564:	f5043783          	ld	a5,-176(s0)
    80201568:	0007c783          	lbu	a5,0(a5)
    8020156c:	00078713          	mv	a4,a5
    80201570:	07400793          	li	a5,116
    80201574:	00f70c63          	beq	a4,a5,8020158c <vprintfmt+0xc4>
    80201578:	f5043783          	ld	a5,-176(s0)
    8020157c:	0007c783          	lbu	a5,0(a5)
    80201580:	00078713          	mv	a4,a5
    80201584:	06a00793          	li	a5,106
    80201588:	00f71863          	bne	a4,a5,80201598 <vprintfmt+0xd0>
                // l: long, z: size_t, t: ptrdiff_t, j: intmax_t
                flags.longflag = true;
    8020158c:	00100793          	li	a5,1
    80201590:	f8f400a3          	sb	a5,-127(s0)
    80201594:	6f40006f          	j	80201c88 <vprintfmt+0x7c0>
            } else if (*fmt == '+') {
    80201598:	f5043783          	ld	a5,-176(s0)
    8020159c:	0007c783          	lbu	a5,0(a5)
    802015a0:	00078713          	mv	a4,a5
    802015a4:	02b00793          	li	a5,43
    802015a8:	00f71863          	bne	a4,a5,802015b8 <vprintfmt+0xf0>
                flags.sign = true;
    802015ac:	00100793          	li	a5,1
    802015b0:	f8f402a3          	sb	a5,-123(s0)
    802015b4:	6d40006f          	j	80201c88 <vprintfmt+0x7c0>
            } else if (*fmt == ' ') {
    802015b8:	f5043783          	ld	a5,-176(s0)
    802015bc:	0007c783          	lbu	a5,0(a5)
    802015c0:	00078713          	mv	a4,a5
    802015c4:	02000793          	li	a5,32
    802015c8:	00f71863          	bne	a4,a5,802015d8 <vprintfmt+0x110>
                flags.spaceflag = true;
    802015cc:	00100793          	li	a5,1
    802015d0:	f8f40223          	sb	a5,-124(s0)
    802015d4:	6b40006f          	j	80201c88 <vprintfmt+0x7c0>
            } else if (*fmt == '*') {
    802015d8:	f5043783          	ld	a5,-176(s0)
    802015dc:	0007c783          	lbu	a5,0(a5)
    802015e0:	00078713          	mv	a4,a5
    802015e4:	02a00793          	li	a5,42
    802015e8:	00f71e63          	bne	a4,a5,80201604 <vprintfmt+0x13c>
                flags.width = va_arg(vl, int);
    802015ec:	f4843783          	ld	a5,-184(s0)
    802015f0:	00878713          	addi	a4,a5,8
    802015f4:	f4e43423          	sd	a4,-184(s0)
    802015f8:	0007a783          	lw	a5,0(a5)
    802015fc:	f8f42423          	sw	a5,-120(s0)
    80201600:	6880006f          	j	80201c88 <vprintfmt+0x7c0>
            } else if (*fmt >= '1' && *fmt <= '9') {
    80201604:	f5043783          	ld	a5,-176(s0)
    80201608:	0007c783          	lbu	a5,0(a5)
    8020160c:	00078713          	mv	a4,a5
    80201610:	03000793          	li	a5,48
    80201614:	04e7f663          	bgeu	a5,a4,80201660 <vprintfmt+0x198>
    80201618:	f5043783          	ld	a5,-176(s0)
    8020161c:	0007c783          	lbu	a5,0(a5)
    80201620:	00078713          	mv	a4,a5
    80201624:	03900793          	li	a5,57
    80201628:	02e7ec63          	bltu	a5,a4,80201660 <vprintfmt+0x198>
                flags.width = strtol(fmt, (char **)&fmt, 10);
    8020162c:	f5043783          	ld	a5,-176(s0)
    80201630:	f5040713          	addi	a4,s0,-176
    80201634:	00a00613          	li	a2,10
    80201638:	00070593          	mv	a1,a4
    8020163c:	00078513          	mv	a0,a5
    80201640:	88dff0ef          	jal	80200ecc <strtol>
    80201644:	00050793          	mv	a5,a0
    80201648:	0007879b          	sext.w	a5,a5
    8020164c:	f8f42423          	sw	a5,-120(s0)
                fmt--;
    80201650:	f5043783          	ld	a5,-176(s0)
    80201654:	fff78793          	addi	a5,a5,-1
    80201658:	f4f43823          	sd	a5,-176(s0)
    8020165c:	62c0006f          	j	80201c88 <vprintfmt+0x7c0>
            } else if (*fmt == '.') {
    80201660:	f5043783          	ld	a5,-176(s0)
    80201664:	0007c783          	lbu	a5,0(a5)
    80201668:	00078713          	mv	a4,a5
    8020166c:	02e00793          	li	a5,46
    80201670:	06f71863          	bne	a4,a5,802016e0 <vprintfmt+0x218>
                fmt++;
    80201674:	f5043783          	ld	a5,-176(s0)
    80201678:	00178793          	addi	a5,a5,1
    8020167c:	f4f43823          	sd	a5,-176(s0)
                if (*fmt == '*') {
    80201680:	f5043783          	ld	a5,-176(s0)
    80201684:	0007c783          	lbu	a5,0(a5)
    80201688:	00078713          	mv	a4,a5
    8020168c:	02a00793          	li	a5,42
    80201690:	00f71e63          	bne	a4,a5,802016ac <vprintfmt+0x1e4>
                    flags.prec = va_arg(vl, int);
    80201694:	f4843783          	ld	a5,-184(s0)
    80201698:	00878713          	addi	a4,a5,8
    8020169c:	f4e43423          	sd	a4,-184(s0)
    802016a0:	0007a783          	lw	a5,0(a5)
    802016a4:	f8f42623          	sw	a5,-116(s0)
    802016a8:	5e00006f          	j	80201c88 <vprintfmt+0x7c0>
                } else {
                    flags.prec = strtol(fmt, (char **)&fmt, 10);
    802016ac:	f5043783          	ld	a5,-176(s0)
    802016b0:	f5040713          	addi	a4,s0,-176
    802016b4:	00a00613          	li	a2,10
    802016b8:	00070593          	mv	a1,a4
    802016bc:	00078513          	mv	a0,a5
    802016c0:	80dff0ef          	jal	80200ecc <strtol>
    802016c4:	00050793          	mv	a5,a0
    802016c8:	0007879b          	sext.w	a5,a5
    802016cc:	f8f42623          	sw	a5,-116(s0)
                    fmt--;
    802016d0:	f5043783          	ld	a5,-176(s0)
    802016d4:	fff78793          	addi	a5,a5,-1
    802016d8:	f4f43823          	sd	a5,-176(s0)
    802016dc:	5ac0006f          	j	80201c88 <vprintfmt+0x7c0>
                }
            } else if (*fmt == 'x' || *fmt == 'X' || *fmt == 'p') {
    802016e0:	f5043783          	ld	a5,-176(s0)
    802016e4:	0007c783          	lbu	a5,0(a5)
    802016e8:	00078713          	mv	a4,a5
    802016ec:	07800793          	li	a5,120
    802016f0:	02f70663          	beq	a4,a5,8020171c <vprintfmt+0x254>
    802016f4:	f5043783          	ld	a5,-176(s0)
    802016f8:	0007c783          	lbu	a5,0(a5)
    802016fc:	00078713          	mv	a4,a5
    80201700:	05800793          	li	a5,88
    80201704:	00f70c63          	beq	a4,a5,8020171c <vprintfmt+0x254>
    80201708:	f5043783          	ld	a5,-176(s0)
    8020170c:	0007c783          	lbu	a5,0(a5)
    80201710:	00078713          	mv	a4,a5
    80201714:	07000793          	li	a5,112
    80201718:	30f71263          	bne	a4,a5,80201a1c <vprintfmt+0x554>
                bool is_long = *fmt == 'p' || flags.longflag;
    8020171c:	f5043783          	ld	a5,-176(s0)
    80201720:	0007c783          	lbu	a5,0(a5)
    80201724:	00078713          	mv	a4,a5
    80201728:	07000793          	li	a5,112
    8020172c:	00f70663          	beq	a4,a5,80201738 <vprintfmt+0x270>
    80201730:	f8144783          	lbu	a5,-127(s0)
    80201734:	00078663          	beqz	a5,80201740 <vprintfmt+0x278>
    80201738:	00100793          	li	a5,1
    8020173c:	0080006f          	j	80201744 <vprintfmt+0x27c>
    80201740:	00000793          	li	a5,0
    80201744:	faf403a3          	sb	a5,-89(s0)
    80201748:	fa744783          	lbu	a5,-89(s0)
    8020174c:	0017f793          	andi	a5,a5,1
    80201750:	faf403a3          	sb	a5,-89(s0)

                unsigned long num = is_long ? va_arg(vl, unsigned long) : va_arg(vl, unsigned int);
    80201754:	fa744783          	lbu	a5,-89(s0)
    80201758:	0ff7f793          	zext.b	a5,a5
    8020175c:	00078c63          	beqz	a5,80201774 <vprintfmt+0x2ac>
    80201760:	f4843783          	ld	a5,-184(s0)
    80201764:	00878713          	addi	a4,a5,8
    80201768:	f4e43423          	sd	a4,-184(s0)
    8020176c:	0007b783          	ld	a5,0(a5)
    80201770:	01c0006f          	j	8020178c <vprintfmt+0x2c4>
    80201774:	f4843783          	ld	a5,-184(s0)
    80201778:	00878713          	addi	a4,a5,8
    8020177c:	f4e43423          	sd	a4,-184(s0)
    80201780:	0007a783          	lw	a5,0(a5)
    80201784:	02079793          	slli	a5,a5,0x20
    80201788:	0207d793          	srli	a5,a5,0x20
    8020178c:	fef43023          	sd	a5,-32(s0)

                if (flags.prec == 0 && num == 0 && *fmt != 'p') {
    80201790:	f8c42783          	lw	a5,-116(s0)
    80201794:	02079463          	bnez	a5,802017bc <vprintfmt+0x2f4>
    80201798:	fe043783          	ld	a5,-32(s0)
    8020179c:	02079063          	bnez	a5,802017bc <vprintfmt+0x2f4>
    802017a0:	f5043783          	ld	a5,-176(s0)
    802017a4:	0007c783          	lbu	a5,0(a5)
    802017a8:	00078713          	mv	a4,a5
    802017ac:	07000793          	li	a5,112
    802017b0:	00f70663          	beq	a4,a5,802017bc <vprintfmt+0x2f4>
                    flags.in_format = false;
    802017b4:	f8040023          	sb	zero,-128(s0)
    802017b8:	4d00006f          	j	80201c88 <vprintfmt+0x7c0>
                    continue;
                }

                // 0x prefix for pointers, or, if # flag is set and non-zero
                bool prefix = *fmt == 'p' || (flags.sharpflag && num != 0);
    802017bc:	f5043783          	ld	a5,-176(s0)
    802017c0:	0007c783          	lbu	a5,0(a5)
    802017c4:	00078713          	mv	a4,a5
    802017c8:	07000793          	li	a5,112
    802017cc:	00f70a63          	beq	a4,a5,802017e0 <vprintfmt+0x318>
    802017d0:	f8244783          	lbu	a5,-126(s0)
    802017d4:	00078a63          	beqz	a5,802017e8 <vprintfmt+0x320>
    802017d8:	fe043783          	ld	a5,-32(s0)
    802017dc:	00078663          	beqz	a5,802017e8 <vprintfmt+0x320>
    802017e0:	00100793          	li	a5,1
    802017e4:	0080006f          	j	802017ec <vprintfmt+0x324>
    802017e8:	00000793          	li	a5,0
    802017ec:	faf40323          	sb	a5,-90(s0)
    802017f0:	fa644783          	lbu	a5,-90(s0)
    802017f4:	0017f793          	andi	a5,a5,1
    802017f8:	faf40323          	sb	a5,-90(s0)

                int hexdigits = 0;
    802017fc:	fc042e23          	sw	zero,-36(s0)
                const char *xdigits = *fmt == 'X' ? upperxdigits : lowerxdigits;
    80201800:	f5043783          	ld	a5,-176(s0)
    80201804:	0007c783          	lbu	a5,0(a5)
    80201808:	00078713          	mv	a4,a5
    8020180c:	05800793          	li	a5,88
    80201810:	00f71863          	bne	a4,a5,80201820 <vprintfmt+0x358>
    80201814:	00001797          	auipc	a5,0x1
    80201818:	9c478793          	addi	a5,a5,-1596 # 802021d8 <upperxdigits.1>
    8020181c:	00c0006f          	j	80201828 <vprintfmt+0x360>
    80201820:	00001797          	auipc	a5,0x1
    80201824:	9d078793          	addi	a5,a5,-1584 # 802021f0 <lowerxdigits.0>
    80201828:	f8f43c23          	sd	a5,-104(s0)
                char buf[2 * sizeof(unsigned long)];

                do {
                    buf[hexdigits++] = xdigits[num & 0xf];
    8020182c:	fe043783          	ld	a5,-32(s0)
    80201830:	00f7f793          	andi	a5,a5,15
    80201834:	f9843703          	ld	a4,-104(s0)
    80201838:	00f70733          	add	a4,a4,a5
    8020183c:	fdc42783          	lw	a5,-36(s0)
    80201840:	0017869b          	addiw	a3,a5,1
    80201844:	fcd42e23          	sw	a3,-36(s0)
    80201848:	00074703          	lbu	a4,0(a4)
    8020184c:	ff078793          	addi	a5,a5,-16
    80201850:	008787b3          	add	a5,a5,s0
    80201854:	f8e78023          	sb	a4,-128(a5)
                    num >>= 4;
    80201858:	fe043783          	ld	a5,-32(s0)
    8020185c:	0047d793          	srli	a5,a5,0x4
    80201860:	fef43023          	sd	a5,-32(s0)
                } while (num);
    80201864:	fe043783          	ld	a5,-32(s0)
    80201868:	fc0792e3          	bnez	a5,8020182c <vprintfmt+0x364>

                if (flags.prec == -1 && flags.zeroflag) {
    8020186c:	f8c42783          	lw	a5,-116(s0)
    80201870:	00078713          	mv	a4,a5
    80201874:	fff00793          	li	a5,-1
    80201878:	02f71663          	bne	a4,a5,802018a4 <vprintfmt+0x3dc>
    8020187c:	f8344783          	lbu	a5,-125(s0)
    80201880:	02078263          	beqz	a5,802018a4 <vprintfmt+0x3dc>
                    flags.prec = flags.width - 2 * prefix;
    80201884:	f8842703          	lw	a4,-120(s0)
    80201888:	fa644783          	lbu	a5,-90(s0)
    8020188c:	0007879b          	sext.w	a5,a5
    80201890:	0017979b          	slliw	a5,a5,0x1
    80201894:	0007879b          	sext.w	a5,a5
    80201898:	40f707bb          	subw	a5,a4,a5
    8020189c:	0007879b          	sext.w	a5,a5
    802018a0:	f8f42623          	sw	a5,-116(s0)
                }

                for (int i = flags.width - 2 * prefix - __MAX(hexdigits, flags.prec); i > 0; i--) {
    802018a4:	f8842703          	lw	a4,-120(s0)
    802018a8:	fa644783          	lbu	a5,-90(s0)
    802018ac:	0007879b          	sext.w	a5,a5
    802018b0:	0017979b          	slliw	a5,a5,0x1
    802018b4:	0007879b          	sext.w	a5,a5
    802018b8:	40f707bb          	subw	a5,a4,a5
    802018bc:	0007871b          	sext.w	a4,a5
    802018c0:	fdc42783          	lw	a5,-36(s0)
    802018c4:	f8f42a23          	sw	a5,-108(s0)
    802018c8:	f8c42783          	lw	a5,-116(s0)
    802018cc:	f8f42823          	sw	a5,-112(s0)
    802018d0:	f9442783          	lw	a5,-108(s0)
    802018d4:	00078593          	mv	a1,a5
    802018d8:	f9042783          	lw	a5,-112(s0)
    802018dc:	00078613          	mv	a2,a5
    802018e0:	0006069b          	sext.w	a3,a2
    802018e4:	0005879b          	sext.w	a5,a1
    802018e8:	00f6d463          	bge	a3,a5,802018f0 <vprintfmt+0x428>
    802018ec:	00058613          	mv	a2,a1
    802018f0:	0006079b          	sext.w	a5,a2
    802018f4:	40f707bb          	subw	a5,a4,a5
    802018f8:	fcf42c23          	sw	a5,-40(s0)
    802018fc:	0280006f          	j	80201924 <vprintfmt+0x45c>
                    putch(' ');
    80201900:	f5843783          	ld	a5,-168(s0)
    80201904:	02000513          	li	a0,32
    80201908:	000780e7          	jalr	a5
                    ++written;
    8020190c:	fec42783          	lw	a5,-20(s0)
    80201910:	0017879b          	addiw	a5,a5,1
    80201914:	fef42623          	sw	a5,-20(s0)
                for (int i = flags.width - 2 * prefix - __MAX(hexdigits, flags.prec); i > 0; i--) {
    80201918:	fd842783          	lw	a5,-40(s0)
    8020191c:	fff7879b          	addiw	a5,a5,-1
    80201920:	fcf42c23          	sw	a5,-40(s0)
    80201924:	fd842783          	lw	a5,-40(s0)
    80201928:	0007879b          	sext.w	a5,a5
    8020192c:	fcf04ae3          	bgtz	a5,80201900 <vprintfmt+0x438>
                }

                if (prefix) {
    80201930:	fa644783          	lbu	a5,-90(s0)
    80201934:	0ff7f793          	zext.b	a5,a5
    80201938:	04078463          	beqz	a5,80201980 <vprintfmt+0x4b8>
                    putch('0');
    8020193c:	f5843783          	ld	a5,-168(s0)
    80201940:	03000513          	li	a0,48
    80201944:	000780e7          	jalr	a5
                    putch(*fmt == 'X' ? 'X' : 'x');
    80201948:	f5043783          	ld	a5,-176(s0)
    8020194c:	0007c783          	lbu	a5,0(a5)
    80201950:	00078713          	mv	a4,a5
    80201954:	05800793          	li	a5,88
    80201958:	00f71663          	bne	a4,a5,80201964 <vprintfmt+0x49c>
    8020195c:	05800793          	li	a5,88
    80201960:	0080006f          	j	80201968 <vprintfmt+0x4a0>
    80201964:	07800793          	li	a5,120
    80201968:	f5843703          	ld	a4,-168(s0)
    8020196c:	00078513          	mv	a0,a5
    80201970:	000700e7          	jalr	a4
                    written += 2;
    80201974:	fec42783          	lw	a5,-20(s0)
    80201978:	0027879b          	addiw	a5,a5,2
    8020197c:	fef42623          	sw	a5,-20(s0)
                }

                for (int i = hexdigits; i < flags.prec; i++) {
    80201980:	fdc42783          	lw	a5,-36(s0)
    80201984:	fcf42a23          	sw	a5,-44(s0)
    80201988:	0280006f          	j	802019b0 <vprintfmt+0x4e8>
                    putch('0');
    8020198c:	f5843783          	ld	a5,-168(s0)
    80201990:	03000513          	li	a0,48
    80201994:	000780e7          	jalr	a5
                    ++written;
    80201998:	fec42783          	lw	a5,-20(s0)
    8020199c:	0017879b          	addiw	a5,a5,1
    802019a0:	fef42623          	sw	a5,-20(s0)
                for (int i = hexdigits; i < flags.prec; i++) {
    802019a4:	fd442783          	lw	a5,-44(s0)
    802019a8:	0017879b          	addiw	a5,a5,1
    802019ac:	fcf42a23          	sw	a5,-44(s0)
    802019b0:	f8c42703          	lw	a4,-116(s0)
    802019b4:	fd442783          	lw	a5,-44(s0)
    802019b8:	0007879b          	sext.w	a5,a5
    802019bc:	fce7c8e3          	blt	a5,a4,8020198c <vprintfmt+0x4c4>
                }

                for (int i = hexdigits - 1; i >= 0; i--) {
    802019c0:	fdc42783          	lw	a5,-36(s0)
    802019c4:	fff7879b          	addiw	a5,a5,-1
    802019c8:	fcf42823          	sw	a5,-48(s0)
    802019cc:	03c0006f          	j	80201a08 <vprintfmt+0x540>
                    putch(buf[i]);
    802019d0:	fd042783          	lw	a5,-48(s0)
    802019d4:	ff078793          	addi	a5,a5,-16
    802019d8:	008787b3          	add	a5,a5,s0
    802019dc:	f807c783          	lbu	a5,-128(a5)
    802019e0:	0007871b          	sext.w	a4,a5
    802019e4:	f5843783          	ld	a5,-168(s0)
    802019e8:	00070513          	mv	a0,a4
    802019ec:	000780e7          	jalr	a5
                    ++written;
    802019f0:	fec42783          	lw	a5,-20(s0)
    802019f4:	0017879b          	addiw	a5,a5,1
    802019f8:	fef42623          	sw	a5,-20(s0)
                for (int i = hexdigits - 1; i >= 0; i--) {
    802019fc:	fd042783          	lw	a5,-48(s0)
    80201a00:	fff7879b          	addiw	a5,a5,-1
    80201a04:	fcf42823          	sw	a5,-48(s0)
    80201a08:	fd042783          	lw	a5,-48(s0)
    80201a0c:	0007879b          	sext.w	a5,a5
    80201a10:	fc07d0e3          	bgez	a5,802019d0 <vprintfmt+0x508>
                }

                flags.in_format = false;
    80201a14:	f8040023          	sb	zero,-128(s0)
            } else if (*fmt == 'x' || *fmt == 'X' || *fmt == 'p') {
    80201a18:	2700006f          	j	80201c88 <vprintfmt+0x7c0>
            } else if (*fmt == 'd' || *fmt == 'i' || *fmt == 'u') {
    80201a1c:	f5043783          	ld	a5,-176(s0)
    80201a20:	0007c783          	lbu	a5,0(a5)
    80201a24:	00078713          	mv	a4,a5
    80201a28:	06400793          	li	a5,100
    80201a2c:	02f70663          	beq	a4,a5,80201a58 <vprintfmt+0x590>
    80201a30:	f5043783          	ld	a5,-176(s0)
    80201a34:	0007c783          	lbu	a5,0(a5)
    80201a38:	00078713          	mv	a4,a5
    80201a3c:	06900793          	li	a5,105
    80201a40:	00f70c63          	beq	a4,a5,80201a58 <vprintfmt+0x590>
    80201a44:	f5043783          	ld	a5,-176(s0)
    80201a48:	0007c783          	lbu	a5,0(a5)
    80201a4c:	00078713          	mv	a4,a5
    80201a50:	07500793          	li	a5,117
    80201a54:	08f71063          	bne	a4,a5,80201ad4 <vprintfmt+0x60c>
                long num = flags.longflag ? va_arg(vl, long) : va_arg(vl, int);
    80201a58:	f8144783          	lbu	a5,-127(s0)
    80201a5c:	00078c63          	beqz	a5,80201a74 <vprintfmt+0x5ac>
    80201a60:	f4843783          	ld	a5,-184(s0)
    80201a64:	00878713          	addi	a4,a5,8
    80201a68:	f4e43423          	sd	a4,-184(s0)
    80201a6c:	0007b783          	ld	a5,0(a5)
    80201a70:	0140006f          	j	80201a84 <vprintfmt+0x5bc>
    80201a74:	f4843783          	ld	a5,-184(s0)
    80201a78:	00878713          	addi	a4,a5,8
    80201a7c:	f4e43423          	sd	a4,-184(s0)
    80201a80:	0007a783          	lw	a5,0(a5)
    80201a84:	faf43423          	sd	a5,-88(s0)

                written += print_dec_int(putch, num, *fmt != 'u', &flags);
    80201a88:	fa843583          	ld	a1,-88(s0)
    80201a8c:	f5043783          	ld	a5,-176(s0)
    80201a90:	0007c783          	lbu	a5,0(a5)
    80201a94:	0007871b          	sext.w	a4,a5
    80201a98:	07500793          	li	a5,117
    80201a9c:	40f707b3          	sub	a5,a4,a5
    80201aa0:	00f037b3          	snez	a5,a5
    80201aa4:	0ff7f793          	zext.b	a5,a5
    80201aa8:	f8040713          	addi	a4,s0,-128
    80201aac:	00070693          	mv	a3,a4
    80201ab0:	00078613          	mv	a2,a5
    80201ab4:	f5843503          	ld	a0,-168(s0)
    80201ab8:	f08ff0ef          	jal	802011c0 <print_dec_int>
    80201abc:	00050793          	mv	a5,a0
    80201ac0:	fec42703          	lw	a4,-20(s0)
    80201ac4:	00f707bb          	addw	a5,a4,a5
    80201ac8:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
    80201acc:	f8040023          	sb	zero,-128(s0)
            } else if (*fmt == 'd' || *fmt == 'i' || *fmt == 'u') {
    80201ad0:	1b80006f          	j	80201c88 <vprintfmt+0x7c0>
            } else if (*fmt == 'n') {
    80201ad4:	f5043783          	ld	a5,-176(s0)
    80201ad8:	0007c783          	lbu	a5,0(a5)
    80201adc:	00078713          	mv	a4,a5
    80201ae0:	06e00793          	li	a5,110
    80201ae4:	04f71c63          	bne	a4,a5,80201b3c <vprintfmt+0x674>
                if (flags.longflag) {
    80201ae8:	f8144783          	lbu	a5,-127(s0)
    80201aec:	02078463          	beqz	a5,80201b14 <vprintfmt+0x64c>
                    long *n = va_arg(vl, long *);
    80201af0:	f4843783          	ld	a5,-184(s0)
    80201af4:	00878713          	addi	a4,a5,8
    80201af8:	f4e43423          	sd	a4,-184(s0)
    80201afc:	0007b783          	ld	a5,0(a5)
    80201b00:	faf43823          	sd	a5,-80(s0)
                    *n = written;
    80201b04:	fec42703          	lw	a4,-20(s0)
    80201b08:	fb043783          	ld	a5,-80(s0)
    80201b0c:	00e7b023          	sd	a4,0(a5)
    80201b10:	0240006f          	j	80201b34 <vprintfmt+0x66c>
                } else {
                    int *n = va_arg(vl, int *);
    80201b14:	f4843783          	ld	a5,-184(s0)
    80201b18:	00878713          	addi	a4,a5,8
    80201b1c:	f4e43423          	sd	a4,-184(s0)
    80201b20:	0007b783          	ld	a5,0(a5)
    80201b24:	faf43c23          	sd	a5,-72(s0)
                    *n = written;
    80201b28:	fb843783          	ld	a5,-72(s0)
    80201b2c:	fec42703          	lw	a4,-20(s0)
    80201b30:	00e7a023          	sw	a4,0(a5)
                }
                flags.in_format = false;
    80201b34:	f8040023          	sb	zero,-128(s0)
    80201b38:	1500006f          	j	80201c88 <vprintfmt+0x7c0>
            } else if (*fmt == 's') {
    80201b3c:	f5043783          	ld	a5,-176(s0)
    80201b40:	0007c783          	lbu	a5,0(a5)
    80201b44:	00078713          	mv	a4,a5
    80201b48:	07300793          	li	a5,115
    80201b4c:	02f71e63          	bne	a4,a5,80201b88 <vprintfmt+0x6c0>
                const char *s = va_arg(vl, const char *);
    80201b50:	f4843783          	ld	a5,-184(s0)
    80201b54:	00878713          	addi	a4,a5,8
    80201b58:	f4e43423          	sd	a4,-184(s0)
    80201b5c:	0007b783          	ld	a5,0(a5)
    80201b60:	fcf43023          	sd	a5,-64(s0)
                written += puts_wo_nl(putch, s);
    80201b64:	fc043583          	ld	a1,-64(s0)
    80201b68:	f5843503          	ld	a0,-168(s0)
    80201b6c:	dccff0ef          	jal	80201138 <puts_wo_nl>
    80201b70:	00050793          	mv	a5,a0
    80201b74:	fec42703          	lw	a4,-20(s0)
    80201b78:	00f707bb          	addw	a5,a4,a5
    80201b7c:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
    80201b80:	f8040023          	sb	zero,-128(s0)
    80201b84:	1040006f          	j	80201c88 <vprintfmt+0x7c0>
            } else if (*fmt == 'c') {
    80201b88:	f5043783          	ld	a5,-176(s0)
    80201b8c:	0007c783          	lbu	a5,0(a5)
    80201b90:	00078713          	mv	a4,a5
    80201b94:	06300793          	li	a5,99
    80201b98:	02f71e63          	bne	a4,a5,80201bd4 <vprintfmt+0x70c>
                int ch = va_arg(vl, int);
    80201b9c:	f4843783          	ld	a5,-184(s0)
    80201ba0:	00878713          	addi	a4,a5,8
    80201ba4:	f4e43423          	sd	a4,-184(s0)
    80201ba8:	0007a783          	lw	a5,0(a5)
    80201bac:	fcf42623          	sw	a5,-52(s0)
                putch(ch);
    80201bb0:	fcc42703          	lw	a4,-52(s0)
    80201bb4:	f5843783          	ld	a5,-168(s0)
    80201bb8:	00070513          	mv	a0,a4
    80201bbc:	000780e7          	jalr	a5
                ++written;
    80201bc0:	fec42783          	lw	a5,-20(s0)
    80201bc4:	0017879b          	addiw	a5,a5,1
    80201bc8:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
    80201bcc:	f8040023          	sb	zero,-128(s0)
    80201bd0:	0b80006f          	j	80201c88 <vprintfmt+0x7c0>
            } else if (*fmt == '%') {
    80201bd4:	f5043783          	ld	a5,-176(s0)
    80201bd8:	0007c783          	lbu	a5,0(a5)
    80201bdc:	00078713          	mv	a4,a5
    80201be0:	02500793          	li	a5,37
    80201be4:	02f71263          	bne	a4,a5,80201c08 <vprintfmt+0x740>
                putch('%');
    80201be8:	f5843783          	ld	a5,-168(s0)
    80201bec:	02500513          	li	a0,37
    80201bf0:	000780e7          	jalr	a5
                ++written;
    80201bf4:	fec42783          	lw	a5,-20(s0)
    80201bf8:	0017879b          	addiw	a5,a5,1
    80201bfc:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
    80201c00:	f8040023          	sb	zero,-128(s0)
    80201c04:	0840006f          	j	80201c88 <vprintfmt+0x7c0>
            } else {
                putch(*fmt);
    80201c08:	f5043783          	ld	a5,-176(s0)
    80201c0c:	0007c783          	lbu	a5,0(a5)
    80201c10:	0007871b          	sext.w	a4,a5
    80201c14:	f5843783          	ld	a5,-168(s0)
    80201c18:	00070513          	mv	a0,a4
    80201c1c:	000780e7          	jalr	a5
                ++written;
    80201c20:	fec42783          	lw	a5,-20(s0)
    80201c24:	0017879b          	addiw	a5,a5,1
    80201c28:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
    80201c2c:	f8040023          	sb	zero,-128(s0)
    80201c30:	0580006f          	j	80201c88 <vprintfmt+0x7c0>
            }
        } else if (*fmt == '%') {
    80201c34:	f5043783          	ld	a5,-176(s0)
    80201c38:	0007c783          	lbu	a5,0(a5)
    80201c3c:	00078713          	mv	a4,a5
    80201c40:	02500793          	li	a5,37
    80201c44:	02f71063          	bne	a4,a5,80201c64 <vprintfmt+0x79c>
            flags = (struct fmt_flags) {.in_format = true, .prec = -1};
    80201c48:	f8043023          	sd	zero,-128(s0)
    80201c4c:	f8043423          	sd	zero,-120(s0)
    80201c50:	00100793          	li	a5,1
    80201c54:	f8f40023          	sb	a5,-128(s0)
    80201c58:	fff00793          	li	a5,-1
    80201c5c:	f8f42623          	sw	a5,-116(s0)
    80201c60:	0280006f          	j	80201c88 <vprintfmt+0x7c0>
        } else {
            putch(*fmt);
    80201c64:	f5043783          	ld	a5,-176(s0)
    80201c68:	0007c783          	lbu	a5,0(a5)
    80201c6c:	0007871b          	sext.w	a4,a5
    80201c70:	f5843783          	ld	a5,-168(s0)
    80201c74:	00070513          	mv	a0,a4
    80201c78:	000780e7          	jalr	a5
            ++written;
    80201c7c:	fec42783          	lw	a5,-20(s0)
    80201c80:	0017879b          	addiw	a5,a5,1
    80201c84:	fef42623          	sw	a5,-20(s0)
    for (; *fmt; fmt++) {
    80201c88:	f5043783          	ld	a5,-176(s0)
    80201c8c:	00178793          	addi	a5,a5,1
    80201c90:	f4f43823          	sd	a5,-176(s0)
    80201c94:	f5043783          	ld	a5,-176(s0)
    80201c98:	0007c783          	lbu	a5,0(a5)
    80201c9c:	84079ce3          	bnez	a5,802014f4 <vprintfmt+0x2c>
        }
    }

    return written;
    80201ca0:	fec42783          	lw	a5,-20(s0)
}
    80201ca4:	00078513          	mv	a0,a5
    80201ca8:	0b813083          	ld	ra,184(sp)
    80201cac:	0b013403          	ld	s0,176(sp)
    80201cb0:	0c010113          	addi	sp,sp,192
    80201cb4:	00008067          	ret

0000000080201cb8 <printk>:

int printk(const char* s, ...) {
    80201cb8:	f9010113          	addi	sp,sp,-112
    80201cbc:	02113423          	sd	ra,40(sp)
    80201cc0:	02813023          	sd	s0,32(sp)
    80201cc4:	03010413          	addi	s0,sp,48
    80201cc8:	fca43c23          	sd	a0,-40(s0)
    80201ccc:	00b43423          	sd	a1,8(s0)
    80201cd0:	00c43823          	sd	a2,16(s0)
    80201cd4:	00d43c23          	sd	a3,24(s0)
    80201cd8:	02e43023          	sd	a4,32(s0)
    80201cdc:	02f43423          	sd	a5,40(s0)
    80201ce0:	03043823          	sd	a6,48(s0)
    80201ce4:	03143c23          	sd	a7,56(s0)
    int res = 0;
    80201ce8:	fe042623          	sw	zero,-20(s0)
    va_list vl;
    va_start(vl, s);
    80201cec:	04040793          	addi	a5,s0,64
    80201cf0:	fcf43823          	sd	a5,-48(s0)
    80201cf4:	fd043783          	ld	a5,-48(s0)
    80201cf8:	fc878793          	addi	a5,a5,-56
    80201cfc:	fef43023          	sd	a5,-32(s0)
    res = vprintfmt(putc, s, vl);
    80201d00:	fe043783          	ld	a5,-32(s0)
    80201d04:	00078613          	mv	a2,a5
    80201d08:	fd843583          	ld	a1,-40(s0)
    80201d0c:	fffff517          	auipc	a0,0xfffff
    80201d10:	11850513          	addi	a0,a0,280 # 80200e24 <putc>
    80201d14:	fb4ff0ef          	jal	802014c8 <vprintfmt>
    80201d18:	00050793          	mv	a5,a0
    80201d1c:	fef42623          	sw	a5,-20(s0)
    va_end(vl);
    return res;
    80201d20:	fec42783          	lw	a5,-20(s0)
}
    80201d24:	00078513          	mv	a0,a5
    80201d28:	02813083          	ld	ra,40(sp)
    80201d2c:	02013403          	ld	s0,32(sp)
    80201d30:	07010113          	addi	sp,sp,112
    80201d34:	00008067          	ret

0000000080201d38 <srand>:
#include "stdint.h"
#include "stdlib.h"

static uint64_t seed;

void srand(unsigned s) {
    80201d38:	fe010113          	addi	sp,sp,-32
    80201d3c:	00813c23          	sd	s0,24(sp)
    80201d40:	02010413          	addi	s0,sp,32
    80201d44:	00050793          	mv	a5,a0
    80201d48:	fef42623          	sw	a5,-20(s0)
    seed = s - 1;
    80201d4c:	fec42783          	lw	a5,-20(s0)
    80201d50:	fff7879b          	addiw	a5,a5,-1
    80201d54:	0007879b          	sext.w	a5,a5
    80201d58:	02079713          	slli	a4,a5,0x20
    80201d5c:	02075713          	srli	a4,a4,0x20
    80201d60:	00003797          	auipc	a5,0x3
    80201d64:	31078793          	addi	a5,a5,784 # 80205070 <seed>
    80201d68:	00e7b023          	sd	a4,0(a5)
}
    80201d6c:	00000013          	nop
    80201d70:	01813403          	ld	s0,24(sp)
    80201d74:	02010113          	addi	sp,sp,32
    80201d78:	00008067          	ret

0000000080201d7c <rand>:

int rand(void) {
    80201d7c:	ff010113          	addi	sp,sp,-16
    80201d80:	00813423          	sd	s0,8(sp)
    80201d84:	01010413          	addi	s0,sp,16
    seed = 6364136223846793005ULL * seed + 1;
    80201d88:	00003797          	auipc	a5,0x3
    80201d8c:	2e878793          	addi	a5,a5,744 # 80205070 <seed>
    80201d90:	0007b703          	ld	a4,0(a5)
    80201d94:	00000797          	auipc	a5,0x0
    80201d98:	47478793          	addi	a5,a5,1140 # 80202208 <lowerxdigits.0+0x18>
    80201d9c:	0007b783          	ld	a5,0(a5)
    80201da0:	02f707b3          	mul	a5,a4,a5
    80201da4:	00178713          	addi	a4,a5,1
    80201da8:	00003797          	auipc	a5,0x3
    80201dac:	2c878793          	addi	a5,a5,712 # 80205070 <seed>
    80201db0:	00e7b023          	sd	a4,0(a5)
    return seed >> 33;
    80201db4:	00003797          	auipc	a5,0x3
    80201db8:	2bc78793          	addi	a5,a5,700 # 80205070 <seed>
    80201dbc:	0007b783          	ld	a5,0(a5)
    80201dc0:	0217d793          	srli	a5,a5,0x21
    80201dc4:	0007879b          	sext.w	a5,a5
}
    80201dc8:	00078513          	mv	a0,a5
    80201dcc:	00813403          	ld	s0,8(sp)
    80201dd0:	01010113          	addi	sp,sp,16
    80201dd4:	00008067          	ret

0000000080201dd8 <memset>:
#include "string.h"
#include "stdint.h"

void *memset(void *dest, int c, uint64_t n) {
    80201dd8:	fc010113          	addi	sp,sp,-64
    80201ddc:	02813c23          	sd	s0,56(sp)
    80201de0:	04010413          	addi	s0,sp,64
    80201de4:	fca43c23          	sd	a0,-40(s0)
    80201de8:	00058793          	mv	a5,a1
    80201dec:	fcc43423          	sd	a2,-56(s0)
    80201df0:	fcf42a23          	sw	a5,-44(s0)
    char *s = (char *)dest;
    80201df4:	fd843783          	ld	a5,-40(s0)
    80201df8:	fef43023          	sd	a5,-32(s0)
    for (uint64_t i = 0; i < n; ++i) {
    80201dfc:	fe043423          	sd	zero,-24(s0)
    80201e00:	0280006f          	j	80201e28 <memset+0x50>
        s[i] = c;
    80201e04:	fe043703          	ld	a4,-32(s0)
    80201e08:	fe843783          	ld	a5,-24(s0)
    80201e0c:	00f707b3          	add	a5,a4,a5
    80201e10:	fd442703          	lw	a4,-44(s0)
    80201e14:	0ff77713          	zext.b	a4,a4
    80201e18:	00e78023          	sb	a4,0(a5)
    for (uint64_t i = 0; i < n; ++i) {
    80201e1c:	fe843783          	ld	a5,-24(s0)
    80201e20:	00178793          	addi	a5,a5,1
    80201e24:	fef43423          	sd	a5,-24(s0)
    80201e28:	fe843703          	ld	a4,-24(s0)
    80201e2c:	fc843783          	ld	a5,-56(s0)
    80201e30:	fcf76ae3          	bltu	a4,a5,80201e04 <memset+0x2c>
    }
    return dest;
    80201e34:	fd843783          	ld	a5,-40(s0)
}
    80201e38:	00078513          	mv	a0,a5
    80201e3c:	03813403          	ld	s0,56(sp)
    80201e40:	04010113          	addi	sp,sp,64
    80201e44:	00008067          	ret

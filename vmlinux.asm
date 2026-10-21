
../../vmlinux:     file format elf64-littleriscv


Disassembly of section .text:

0000000080200000 <_skernel>:

    .section .text.init
    .globl _start

_start:
    la sp, boot_stack_top
    80200000:	00003117          	auipc	sp,0x3
    80200004:	01813103          	ld	sp,24(sp) # 80203018 <_GLOBAL_OFFSET_TABLE_+0x10>

    # Initialize physical memory and threads
    call mm_init
    80200008:	340000ef          	jal	80200348 <mm_init>
    call task_init
    8020000c:	380000ef          	jal	8020038c <task_init>

    # Set stvec = _traps
    la t0, _traps
    80200010:	00003297          	auipc	t0,0x3
    80200014:	0102b283          	ld	t0,16(t0) # 80203020 <_GLOBAL_OFFSET_TABLE_+0x18>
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
    80200040:	630000ef          	jal	80200670 <sbi_set_timer>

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
    80200054:	734000ef          	jal	80200788 <start_kernel>

0000000080200058 <loop>:

loop:
    j loop
    80200058:	0000006f          	j	80200058 <loop>

000000008020005c <_traps>:
    .align 2
    .globl _traps

_traps:
    #1. save 32 registers and sepc to stack
    addi sp, sp, -264
    8020005c:	ef810113          	addi	sp,sp,-264

    #save registers
    sd x0, 0(sp)
    80200060:	00013023          	sd	zero,0(sp)
    sd x1, 8(sp)
    80200064:	00113423          	sd	ra,8(sp)

    #Save the original value of sp, t0 saved before it is used as temp register
    sd x5, 40(sp)
    80200068:	02513423          	sd	t0,40(sp)
    addi t0, sp, 264
    8020006c:	10810293          	addi	t0,sp,264
    sd t0, 16(sp)
    80200070:	00513823          	sd	t0,16(sp)

    sd x3,  24(sp)
    80200074:	00313c23          	sd	gp,24(sp)
    sd x4,  32(sp)
    80200078:	02413023          	sd	tp,32(sp)
    sd x6,  48(sp)
    8020007c:	02613823          	sd	t1,48(sp)
    sd x7,  56(sp)
    80200080:	02713c23          	sd	t2,56(sp)
    sd x8,  64(sp)
    80200084:	04813023          	sd	s0,64(sp)
    sd x9,  72(sp)
    80200088:	04913423          	sd	s1,72(sp)
    sd x10, 80(sp)
    8020008c:	04a13823          	sd	a0,80(sp)
    sd x11, 88(sp)
    80200090:	04b13c23          	sd	a1,88(sp)
    sd x12, 96(sp)
    80200094:	06c13023          	sd	a2,96(sp)
    sd x13, 104(sp)
    80200098:	06d13423          	sd	a3,104(sp)
    sd x14, 112(sp)
    8020009c:	06e13823          	sd	a4,112(sp)
    sd x15, 120(sp)
    802000a0:	06f13c23          	sd	a5,120(sp)
    sd x16, 128(sp)
    802000a4:	09013023          	sd	a6,128(sp)
    sd x17, 136(sp)
    802000a8:	09113423          	sd	a7,136(sp)
    sd x18, 144(sp)
    802000ac:	09213823          	sd	s2,144(sp)
    sd x19, 152(sp)
    802000b0:	09313c23          	sd	s3,152(sp)
    sd x20, 160(sp)
    802000b4:	0b413023          	sd	s4,160(sp)
    sd x21, 168(sp)
    802000b8:	0b513423          	sd	s5,168(sp)
    sd x22, 176(sp)
    802000bc:	0b613823          	sd	s6,176(sp)
    sd x23, 184(sp)
    802000c0:	0b713c23          	sd	s7,184(sp)
    sd x24, 192(sp)
    802000c4:	0d813023          	sd	s8,192(sp)
    sd x25, 200(sp)
    802000c8:	0d913423          	sd	s9,200(sp)
    sd x26, 208(sp)
    802000cc:	0da13823          	sd	s10,208(sp)
    sd x27, 216(sp)
    802000d0:	0db13c23          	sd	s11,216(sp)
    sd x28, 224(sp)
    802000d4:	0fc13023          	sd	t3,224(sp)
    sd x29, 232(sp)
    802000d8:	0fd13423          	sd	t4,232(sp)
    sd x30, 240(sp)
    802000dc:	0fe13823          	sd	t5,240(sp)
    sd x31, 248(sp)
    802000e0:	0ff13c23          	sd	t6,248(sp)

    # Save sepc
    csrr t0, sepc
    802000e4:	141022f3          	csrr	t0,sepc
    sd t0, 256(sp)
    802000e8:	10513023          	sd	t0,256(sp)

    # 2. Call trap_handler


    csrr a0, scause
    802000ec:	14202573          	csrr	a0,scause
    csrr a1, sepc
    802000f0:	141025f3          	csrr	a1,sepc
    call trap_handler
    802000f4:	608000ef          	jal	802006fc <trap_handler>


    #3. Restore sepc and 32 registers from the stack, restore x2/sp last
     ld t0, 256(sp)
    802000f8:	10013283          	ld	t0,256(sp)
     csrw sepc, t0
    802000fc:	14129073          	csrw	sepc,t0

    # restore all registers but sp 
    ld x1,   8(sp)
    80200100:	00813083          	ld	ra,8(sp)
    ld x3,  24(sp)
    80200104:	01813183          	ld	gp,24(sp)
    ld x4,  32(sp)
    80200108:	02013203          	ld	tp,32(sp)
    ld x5,  40(sp)
    8020010c:	02813283          	ld	t0,40(sp)
    ld x6,  48(sp)
    80200110:	03013303          	ld	t1,48(sp)
    ld x7,  56(sp)
    80200114:	03813383          	ld	t2,56(sp)
    ld x8,  64(sp)
    80200118:	04013403          	ld	s0,64(sp)
    ld x9,  72(sp)
    8020011c:	04813483          	ld	s1,72(sp)
    ld x10, 80(sp)
    80200120:	05013503          	ld	a0,80(sp)
    ld x11, 88(sp)
    80200124:	05813583          	ld	a1,88(sp)
    ld x12, 96(sp)
    80200128:	06013603          	ld	a2,96(sp)
    ld x13, 104(sp)
    8020012c:	06813683          	ld	a3,104(sp)
    ld x14, 112(sp)
    80200130:	07013703          	ld	a4,112(sp)
    ld x15, 120(sp)
    80200134:	07813783          	ld	a5,120(sp)
    ld x16, 128(sp)
    80200138:	08013803          	ld	a6,128(sp)
    ld x17, 136(sp)
    8020013c:	08813883          	ld	a7,136(sp)
    ld x18, 144(sp)
    80200140:	09013903          	ld	s2,144(sp)
    ld x19, 152(sp)
    80200144:	09813983          	ld	s3,152(sp)
    ld x20, 160(sp)
    80200148:	0a013a03          	ld	s4,160(sp)
    ld x21, 168(sp)
    8020014c:	0a813a83          	ld	s5,168(sp)
    ld x22, 176(sp)
    80200150:	0b013b03          	ld	s6,176(sp)
    ld x23, 184(sp)
    80200154:	0b813b83          	ld	s7,184(sp)
    ld x24, 192(sp)
    80200158:	0c013c03          	ld	s8,192(sp)
    ld x25, 200(sp)
    8020015c:	0c813c83          	ld	s9,200(sp)
    ld x26, 208(sp)
    80200160:	0d013d03          	ld	s10,208(sp)
    ld x27, 216(sp)
    80200164:	0d813d83          	ld	s11,216(sp)
    ld x28, 224(sp)
    80200168:	0e013e03          	ld	t3,224(sp)
    ld x29, 232(sp)
    8020016c:	0e813e83          	ld	t4,232(sp)
    ld x30, 240(sp)
    80200170:	0f013f03          	ld	t5,240(sp)
    ld x31, 248(sp)
    80200174:	0f813f83          	ld	t6,248(sp)

    # Restore original x2/sp last 
    ld sp, 16(sp)
    80200178:	01013103          	ld	sp,16(sp)


    #4. Return from the trap


    sret 
    8020017c:	10200073          	sret

0000000080200180 <get_cycles>:
#include "stdint.h"
#include "sbi.h"

uint64_t TIMECLOCK = 10000000;

uint64_t get_cycles(void) {
    80200180:	fe010113          	addi	sp,sp,-32
    80200184:	00813c23          	sd	s0,24(sp)
    80200188:	02010413          	addi	s0,sp,32
    uint64_t cycles;

    asm volatile (
    8020018c:	c01027f3          	rdtime	a5
    80200190:	fef43423          	sd	a5,-24(s0)
        "rdtime %0"
        : "=r"(cycles)
    );

    return cycles;
    80200194:	fe843783          	ld	a5,-24(s0)
}
    80200198:	00078513          	mv	a0,a5
    8020019c:	01813403          	ld	s0,24(sp)
    802001a0:	02010113          	addi	sp,sp,32
    802001a4:	00008067          	ret

00000000802001a8 <clock_set_next_event>:

void clock_set_next_event(void) {
    802001a8:	fe010113          	addi	sp,sp,-32
    802001ac:	00113c23          	sd	ra,24(sp)
    802001b0:	00813823          	sd	s0,16(sp)
    802001b4:	02010413          	addi	s0,sp,32
    uint64_t next = get_cycles() + TIMECLOCK;
    802001b8:	fc9ff0ef          	jal	80200180 <get_cycles>
    802001bc:	00050713          	mv	a4,a0
    802001c0:	00003797          	auipc	a5,0x3
    802001c4:	e4078793          	addi	a5,a5,-448 # 80203000 <TIMECLOCK>
    802001c8:	0007b783          	ld	a5,0(a5)
    802001cc:	00f707b3          	add	a5,a4,a5
    802001d0:	fef43423          	sd	a5,-24(s0)

    sbi_set_timer(next);
    802001d4:	fe843503          	ld	a0,-24(s0)
    802001d8:	498000ef          	jal	80200670 <sbi_set_timer>
}
    802001dc:	00000013          	nop
    802001e0:	01813083          	ld	ra,24(sp)
    802001e4:	01013403          	ld	s0,16(sp)
    802001e8:	02010113          	addi	sp,sp,32
    802001ec:	00008067          	ret

00000000802001f0 <kalloc>:

struct {
    struct run *freelist;
} kmem;

void *kalloc() {
    802001f0:	fe010113          	addi	sp,sp,-32
    802001f4:	00113c23          	sd	ra,24(sp)
    802001f8:	00813823          	sd	s0,16(sp)
    802001fc:	02010413          	addi	s0,sp,32
    struct run *r;

    r = kmem.freelist;
    80200200:	00005797          	auipc	a5,0x5
    80200204:	e0078793          	addi	a5,a5,-512 # 80205000 <kmem>
    80200208:	0007b783          	ld	a5,0(a5)
    8020020c:	fef43423          	sd	a5,-24(s0)
    kmem.freelist = r->next;
    80200210:	fe843783          	ld	a5,-24(s0)
    80200214:	0007b703          	ld	a4,0(a5)
    80200218:	00005797          	auipc	a5,0x5
    8020021c:	de878793          	addi	a5,a5,-536 # 80205000 <kmem>
    80200220:	00e7b023          	sd	a4,0(a5)
    
    memset((void *)r, 0x0, PGSIZE);
    80200224:	00001637          	lui	a2,0x1
    80200228:	00000593          	li	a1,0
    8020022c:	fe843503          	ld	a0,-24(s0)
    80200230:	5a0010ef          	jal	802017d0 <memset>
    return (void *)r;
    80200234:	fe843783          	ld	a5,-24(s0)
}
    80200238:	00078513          	mv	a0,a5
    8020023c:	01813083          	ld	ra,24(sp)
    80200240:	01013403          	ld	s0,16(sp)
    80200244:	02010113          	addi	sp,sp,32
    80200248:	00008067          	ret

000000008020024c <kfree>:

void kfree(void *addr) {
    8020024c:	fd010113          	addi	sp,sp,-48
    80200250:	02113423          	sd	ra,40(sp)
    80200254:	02813023          	sd	s0,32(sp)
    80200258:	03010413          	addi	s0,sp,48
    8020025c:	fca43c23          	sd	a0,-40(s0)
    struct run *r;

    // PGSIZE align 
    *(uintptr_t *)&addr = (uintptr_t)addr & ~(PGSIZE - 1);
    80200260:	fd843783          	ld	a5,-40(s0)
    80200264:	00078693          	mv	a3,a5
    80200268:	fd840793          	addi	a5,s0,-40
    8020026c:	fffff737          	lui	a4,0xfffff
    80200270:	00e6f733          	and	a4,a3,a4
    80200274:	00e7b023          	sd	a4,0(a5)

    memset(addr, 0x0, (uint64_t)PGSIZE);
    80200278:	fd843783          	ld	a5,-40(s0)
    8020027c:	00001637          	lui	a2,0x1
    80200280:	00000593          	li	a1,0
    80200284:	00078513          	mv	a0,a5
    80200288:	548010ef          	jal	802017d0 <memset>

    r = (struct run *)addr;
    8020028c:	fd843783          	ld	a5,-40(s0)
    80200290:	fef43423          	sd	a5,-24(s0)
    r->next = kmem.freelist;
    80200294:	00005797          	auipc	a5,0x5
    80200298:	d6c78793          	addi	a5,a5,-660 # 80205000 <kmem>
    8020029c:	0007b703          	ld	a4,0(a5)
    802002a0:	fe843783          	ld	a5,-24(s0)
    802002a4:	00e7b023          	sd	a4,0(a5)
    kmem.freelist = r;
    802002a8:	00005797          	auipc	a5,0x5
    802002ac:	d5878793          	addi	a5,a5,-680 # 80205000 <kmem>
    802002b0:	fe843703          	ld	a4,-24(s0)
    802002b4:	00e7b023          	sd	a4,0(a5)

    return;
    802002b8:	00000013          	nop
}
    802002bc:	02813083          	ld	ra,40(sp)
    802002c0:	02013403          	ld	s0,32(sp)
    802002c4:	03010113          	addi	sp,sp,48
    802002c8:	00008067          	ret

00000000802002cc <kfreerange>:

void kfreerange(char *start, char *end) {
    802002cc:	fd010113          	addi	sp,sp,-48
    802002d0:	02113423          	sd	ra,40(sp)
    802002d4:	02813023          	sd	s0,32(sp)
    802002d8:	03010413          	addi	s0,sp,48
    802002dc:	fca43c23          	sd	a0,-40(s0)
    802002e0:	fcb43823          	sd	a1,-48(s0)
    char *addr = (char *)PGROUNDUP((uintptr_t)start);
    802002e4:	fd843703          	ld	a4,-40(s0)
    802002e8:	000017b7          	lui	a5,0x1
    802002ec:	fff78793          	addi	a5,a5,-1 # fff <_skernel-0x801ff001>
    802002f0:	00f70733          	add	a4,a4,a5
    802002f4:	fffff7b7          	lui	a5,0xfffff
    802002f8:	00f777b3          	and	a5,a4,a5
    802002fc:	fef43423          	sd	a5,-24(s0)
    for (; (uintptr_t)(addr) + PGSIZE <= (uintptr_t)end; addr += PGSIZE) {
    80200300:	01c0006f          	j	8020031c <kfreerange+0x50>
        kfree((void *)addr);
    80200304:	fe843503          	ld	a0,-24(s0)
    80200308:	f45ff0ef          	jal	8020024c <kfree>
    for (; (uintptr_t)(addr) + PGSIZE <= (uintptr_t)end; addr += PGSIZE) {
    8020030c:	fe843703          	ld	a4,-24(s0)
    80200310:	000017b7          	lui	a5,0x1
    80200314:	00f707b3          	add	a5,a4,a5
    80200318:	fef43423          	sd	a5,-24(s0)
    8020031c:	fe843703          	ld	a4,-24(s0)
    80200320:	000017b7          	lui	a5,0x1
    80200324:	00f70733          	add	a4,a4,a5
    80200328:	fd043783          	ld	a5,-48(s0)
    8020032c:	fce7fce3          	bgeu	a5,a4,80200304 <kfreerange+0x38>
    }
}
    80200330:	00000013          	nop
    80200334:	00000013          	nop
    80200338:	02813083          	ld	ra,40(sp)
    8020033c:	02013403          	ld	s0,32(sp)
    80200340:	03010113          	addi	sp,sp,48
    80200344:	00008067          	ret

0000000080200348 <mm_init>:

void mm_init(void) {
    80200348:	ff010113          	addi	sp,sp,-16
    8020034c:	00113423          	sd	ra,8(sp)
    80200350:	00813023          	sd	s0,0(sp)
    80200354:	01010413          	addi	s0,sp,16
    kfreerange(_ekernel, (char *)PHY_END);
    80200358:	01100793          	li	a5,17
    8020035c:	01b79593          	slli	a1,a5,0x1b
    80200360:	00003517          	auipc	a0,0x3
    80200364:	cb053503          	ld	a0,-848(a0) # 80203010 <_GLOBAL_OFFSET_TABLE_+0x8>
    80200368:	f65ff0ef          	jal	802002cc <kfreerange>
    printk("...mm_init done!\n");
    8020036c:	00002517          	auipc	a0,0x2
    80200370:	c9450513          	addi	a0,a0,-876 # 80202000 <_srodata>
    80200374:	33c010ef          	jal	802016b0 <printk>
}
    80200378:	00000013          	nop
    8020037c:	00813083          	ld	ra,8(sp)
    80200380:	00013403          	ld	s0,0(sp)
    80200384:	01010113          	addi	sp,sp,16
    80200388:	00008067          	ret

000000008020038c <task_init>:

struct task_struct *idle;           // idle process
struct task_struct *current;        // 指向当前运行线程的 task_struct
struct task_struct *task[NR_TASKS]; // 线程数组，所有的线程都保存在此

void task_init() {
    8020038c:	ff010113          	addi	sp,sp,-16
    80200390:	00113423          	sd	ra,8(sp)
    80200394:	00813023          	sd	s0,0(sp)
    80200398:	01010413          	addi	s0,sp,16
    srand(2024);
    8020039c:	7e800513          	li	a0,2024
    802003a0:	390010ef          	jal	80201730 <srand>
    //     - ra 设置为 __dummy（见 4.2.2）的地址
    //     - sp 设置为该线程申请的物理页的高地址

    /* YOUR CODE HERE */

    printk("...task_init done!\n");
    802003a4:	00002517          	auipc	a0,0x2
    802003a8:	c7450513          	addi	a0,a0,-908 # 80202018 <_srodata+0x18>
    802003ac:	304010ef          	jal	802016b0 <printk>
}
    802003b0:	00000013          	nop
    802003b4:	00813083          	ld	ra,8(sp)
    802003b8:	00013403          	ld	s0,0(sp)
    802003bc:	01010113          	addi	sp,sp,16
    802003c0:	00008067          	ret

00000000802003c4 <dummy>:
int tasks_output_index = 0;
char expected_output[] = "2222222222111111133334222222222211111113";
#include "sbi.h"
#endif

void dummy() {
    802003c4:	fd010113          	addi	sp,sp,-48
    802003c8:	02113423          	sd	ra,40(sp)
    802003cc:	02813023          	sd	s0,32(sp)
    802003d0:	03010413          	addi	s0,sp,48
    uint64_t MOD = 1000000007;
    802003d4:	3b9ad7b7          	lui	a5,0x3b9ad
    802003d8:	a0778793          	addi	a5,a5,-1529 # 3b9aca07 <_skernel-0x448535f9>
    802003dc:	fcf43c23          	sd	a5,-40(s0)
    uint64_t auto_inc_local_var = 0;
    802003e0:	fe043423          	sd	zero,-24(s0)
    int last_counter = -1;
    802003e4:	fff00793          	li	a5,-1
    802003e8:	fef42223          	sw	a5,-28(s0)
    while (1) {
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
    802003ec:	fe442783          	lw	a5,-28(s0)
    802003f0:	0007871b          	sext.w	a4,a5
    802003f4:	fff00793          	li	a5,-1
    802003f8:	00f70e63          	beq	a4,a5,80200414 <dummy+0x50>
    802003fc:	00005797          	auipc	a5,0x5
    80200400:	c1478793          	addi	a5,a5,-1004 # 80205010 <current>
    80200404:	0007b783          	ld	a5,0(a5)
    80200408:	0087b703          	ld	a4,8(a5)
    8020040c:	fe442783          	lw	a5,-28(s0)
    80200410:	fcf70ee3          	beq	a4,a5,802003ec <dummy+0x28>
    80200414:	00005797          	auipc	a5,0x5
    80200418:	bfc78793          	addi	a5,a5,-1028 # 80205010 <current>
    8020041c:	0007b783          	ld	a5,0(a5)
    80200420:	0087b783          	ld	a5,8(a5)
    80200424:	fc0784e3          	beqz	a5,802003ec <dummy+0x28>
            if (current->counter == 1) {
    80200428:	00005797          	auipc	a5,0x5
    8020042c:	be878793          	addi	a5,a5,-1048 # 80205010 <current>
    80200430:	0007b783          	ld	a5,0(a5)
    80200434:	0087b703          	ld	a4,8(a5)
    80200438:	00100793          	li	a5,1
    8020043c:	00f71e63          	bne	a4,a5,80200458 <dummy+0x94>
                --(current->counter);   // forced the counter to be zero if this thread is going to be scheduled
    80200440:	00005797          	auipc	a5,0x5
    80200444:	bd078793          	addi	a5,a5,-1072 # 80205010 <current>
    80200448:	0007b783          	ld	a5,0(a5)
    8020044c:	0087b703          	ld	a4,8(a5)
    80200450:	fff70713          	addi	a4,a4,-1 # ffffffffffffefff <_ebss+0xffffffff7fdf9edf>
    80200454:	00e7b423          	sd	a4,8(a5)
            }                           // in case that the new counter is also 1, leading the information not printed.
            last_counter = current->counter;
    80200458:	00005797          	auipc	a5,0x5
    8020045c:	bb878793          	addi	a5,a5,-1096 # 80205010 <current>
    80200460:	0007b783          	ld	a5,0(a5)
    80200464:	0087b783          	ld	a5,8(a5)
    80200468:	fef42223          	sw	a5,-28(s0)
            auto_inc_local_var = (auto_inc_local_var + 1) % MOD;
    8020046c:	fe843783          	ld	a5,-24(s0)
    80200470:	00178713          	addi	a4,a5,1
    80200474:	fd843783          	ld	a5,-40(s0)
    80200478:	02f777b3          	remu	a5,a4,a5
    8020047c:	fef43423          	sd	a5,-24(s0)
            printk("[PID = %d] is running. auto_inc_local_var = %d\n", current->pid, auto_inc_local_var);
    80200480:	00005797          	auipc	a5,0x5
    80200484:	b9078793          	addi	a5,a5,-1136 # 80205010 <current>
    80200488:	0007b783          	ld	a5,0(a5)
    8020048c:	0187b783          	ld	a5,24(a5)
    80200490:	fe843603          	ld	a2,-24(s0)
    80200494:	00078593          	mv	a1,a5
    80200498:	00002517          	auipc	a0,0x2
    8020049c:	b9850513          	addi	a0,a0,-1128 # 80202030 <_srodata+0x30>
    802004a0:	210010ef          	jal	802016b0 <printk>
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
    802004a4:	f49ff06f          	j	802003ec <dummy+0x28>

00000000802004a8 <sbi_ecall>:
    uint64_t arg1,
    uint64_t arg2,
    uint64_t arg3,
    uint64_t arg4,
    uint64_t arg5
) {
    802004a8:	f9010113          	addi	sp,sp,-112
    802004ac:	06813423          	sd	s0,104(sp)
    802004b0:	07010413          	addi	s0,sp,112
    802004b4:	fca43423          	sd	a0,-56(s0)
    802004b8:	fcb43023          	sd	a1,-64(s0)
    802004bc:	fac43c23          	sd	a2,-72(s0)
    802004c0:	fad43823          	sd	a3,-80(s0)
    802004c4:	fae43423          	sd	a4,-88(s0)
    802004c8:	faf43023          	sd	a5,-96(s0)
    802004cc:	f9043c23          	sd	a6,-104(s0)
    802004d0:	f9143823          	sd	a7,-112(s0)
    register uint64_t a0 asm("a0") = arg0;
    802004d4:	fb843503          	ld	a0,-72(s0)
    register uint64_t a1 asm("a1") = arg1;
    802004d8:	fb043583          	ld	a1,-80(s0)
    register uint64_t a2 asm("a2") = arg2;
    802004dc:	fa843603          	ld	a2,-88(s0)
    register uint64_t a3 asm("a3") = arg3;
    802004e0:	fa043683          	ld	a3,-96(s0)
    register uint64_t a4 asm("a4") = arg4;
    802004e4:	f9843703          	ld	a4,-104(s0)
    register uint64_t a5 asm("a5") = arg5;
    802004e8:	f9043783          	ld	a5,-112(s0)
    register uint64_t a6 asm("a6") = fid;
    802004ec:	fc043803          	ld	a6,-64(s0)
    register uint64_t a7 asm("a7") = eid;
    802004f0:	fc843883          	ld	a7,-56(s0)

    asm volatile (
    802004f4:	00000073          	ecall
        : "r"(a2), "r"(a3), "r"(a4), "r"(a5),
          "r"(a6), "r"(a7)
        : "memory"
    );

    struct sbiret ret = {
    802004f8:	00050793          	mv	a5,a0
    802004fc:	fcf43823          	sd	a5,-48(s0)
    80200500:	00058793          	mv	a5,a1
    80200504:	fcf43c23          	sd	a5,-40(s0)
        .error = a0,
        .value = a1
    };

    return ret;
    80200508:	fd043783          	ld	a5,-48(s0)
    8020050c:	fef43023          	sd	a5,-32(s0)
    80200510:	fd843783          	ld	a5,-40(s0)
    80200514:	fef43423          	sd	a5,-24(s0)
    80200518:	fe043703          	ld	a4,-32(s0)
    8020051c:	fe843783          	ld	a5,-24(s0)
    80200520:	00070313          	mv	t1,a4
    80200524:	00078393          	mv	t2,a5
    80200528:	00030713          	mv	a4,t1
    8020052c:	00038793          	mv	a5,t2
}
    80200530:	00070513          	mv	a0,a4
    80200534:	00078593          	mv	a1,a5
    80200538:	06813403          	ld	s0,104(sp)
    8020053c:	07010113          	addi	sp,sp,112
    80200540:	00008067          	ret

0000000080200544 <sbi_debug_console_write_byte>:

struct sbiret sbi_debug_console_write_byte(uint8_t byte) {
    80200544:	fc010113          	addi	sp,sp,-64
    80200548:	02113c23          	sd	ra,56(sp)
    8020054c:	02813823          	sd	s0,48(sp)
    80200550:	03213423          	sd	s2,40(sp)
    80200554:	03313023          	sd	s3,32(sp)
    80200558:	04010413          	addi	s0,sp,64
    8020055c:	00050793          	mv	a5,a0
    80200560:	fcf407a3          	sb	a5,-49(s0)
    return sbi_ecall(
    80200564:	fcf44603          	lbu	a2,-49(s0)
    80200568:	00000893          	li	a7,0
    8020056c:	00000813          	li	a6,0
    80200570:	00000793          	li	a5,0
    80200574:	00000713          	li	a4,0
    80200578:	00000693          	li	a3,0
    8020057c:	00200593          	li	a1,2
    80200580:	44424537          	lui	a0,0x44424
    80200584:	34e50513          	addi	a0,a0,846 # 4442434e <_skernel-0x3bddbcb2>
    80200588:	f21ff0ef          	jal	802004a8 <sbi_ecall>
    8020058c:	00050713          	mv	a4,a0
    80200590:	00058793          	mv	a5,a1
    80200594:	fce43823          	sd	a4,-48(s0)
    80200598:	fcf43c23          	sd	a5,-40(s0)
    8020059c:	fd043703          	ld	a4,-48(s0)
    802005a0:	fd843783          	ld	a5,-40(s0)
    802005a4:	00070913          	mv	s2,a4
    802005a8:	00078993          	mv	s3,a5
    802005ac:	00090713          	mv	a4,s2
    802005b0:	00098793          	mv	a5,s3
        0x4442434E,   // Debug Console Extension
        0x2,          // Write Byte
        byte,
        0, 0, 0, 0, 0
    );
}
    802005b4:	00070513          	mv	a0,a4
    802005b8:	00078593          	mv	a1,a5
    802005bc:	03813083          	ld	ra,56(sp)
    802005c0:	03013403          	ld	s0,48(sp)
    802005c4:	02813903          	ld	s2,40(sp)
    802005c8:	02013983          	ld	s3,32(sp)
    802005cc:	04010113          	addi	sp,sp,64
    802005d0:	00008067          	ret

00000000802005d4 <sbi_system_reset>:

struct sbiret sbi_system_reset(
    uint32_t reset_type,
    uint32_t reset_reason
) {
    802005d4:	fc010113          	addi	sp,sp,-64
    802005d8:	02113c23          	sd	ra,56(sp)
    802005dc:	02813823          	sd	s0,48(sp)
    802005e0:	03213423          	sd	s2,40(sp)
    802005e4:	03313023          	sd	s3,32(sp)
    802005e8:	04010413          	addi	s0,sp,64
    802005ec:	00050793          	mv	a5,a0
    802005f0:	00058713          	mv	a4,a1
    802005f4:	fcf42623          	sw	a5,-52(s0)
    802005f8:	00070793          	mv	a5,a4
    802005fc:	fcf42423          	sw	a5,-56(s0)
    return sbi_ecall(
    80200600:	fcc46603          	lwu	a2,-52(s0)
    80200604:	fc846683          	lwu	a3,-56(s0)
    80200608:	00000893          	li	a7,0
    8020060c:	00000813          	li	a6,0
    80200610:	00000793          	li	a5,0
    80200614:	00000713          	li	a4,0
    80200618:	00000593          	li	a1,0
    8020061c:	53525537          	lui	a0,0x53525
    80200620:	35450513          	addi	a0,a0,852 # 53525354 <_skernel-0x2ccdacac>
    80200624:	e85ff0ef          	jal	802004a8 <sbi_ecall>
    80200628:	00050713          	mv	a4,a0
    8020062c:	00058793          	mv	a5,a1
    80200630:	fce43823          	sd	a4,-48(s0)
    80200634:	fcf43c23          	sd	a5,-40(s0)
    80200638:	fd043703          	ld	a4,-48(s0)
    8020063c:	fd843783          	ld	a5,-40(s0)
    80200640:	00070913          	mv	s2,a4
    80200644:	00078993          	mv	s3,a5
    80200648:	00090713          	mv	a4,s2
    8020064c:	00098793          	mv	a5,s3
        0x0,          // System Reset function
        reset_type,
        reset_reason,
        0, 0, 0, 0
    );
}
    80200650:	00070513          	mv	a0,a4
    80200654:	00078593          	mv	a1,a5
    80200658:	03813083          	ld	ra,56(sp)
    8020065c:	03013403          	ld	s0,48(sp)
    80200660:	02813903          	ld	s2,40(sp)
    80200664:	02013983          	ld	s3,32(sp)
    80200668:	04010113          	addi	sp,sp,64
    8020066c:	00008067          	ret

0000000080200670 <sbi_set_timer>:

struct sbiret sbi_set_timer(uint64_t stime_value) {
    80200670:	fc010113          	addi	sp,sp,-64
    80200674:	02113c23          	sd	ra,56(sp)
    80200678:	02813823          	sd	s0,48(sp)
    8020067c:	03213423          	sd	s2,40(sp)
    80200680:	03313023          	sd	s3,32(sp)
    80200684:	04010413          	addi	s0,sp,64
    80200688:	fca43423          	sd	a0,-56(s0)
    return sbi_ecall(
    8020068c:	00000893          	li	a7,0
    80200690:	00000813          	li	a6,0
    80200694:	00000793          	li	a5,0
    80200698:	00000713          	li	a4,0
    8020069c:	00000693          	li	a3,0
    802006a0:	fc843603          	ld	a2,-56(s0)
    802006a4:	00000593          	li	a1,0
    802006a8:	54495537          	lui	a0,0x54495
    802006ac:	d4550513          	addi	a0,a0,-699 # 54494d45 <_skernel-0x2bd6b2bb>
    802006b0:	df9ff0ef          	jal	802004a8 <sbi_ecall>
    802006b4:	00050713          	mv	a4,a0
    802006b8:	00058793          	mv	a5,a1
    802006bc:	fce43823          	sd	a4,-48(s0)
    802006c0:	fcf43c23          	sd	a5,-40(s0)
    802006c4:	fd043703          	ld	a4,-48(s0)
    802006c8:	fd843783          	ld	a5,-40(s0)
    802006cc:	00070913          	mv	s2,a4
    802006d0:	00078993          	mv	s3,a5
    802006d4:	00090713          	mv	a4,s2
    802006d8:	00098793          	mv	a5,s3
        0x54494D45,
        0,
        stime_value,
        0, 0, 0, 0, 0
        );
}
    802006dc:	00070513          	mv	a0,a4
    802006e0:	00078593          	mv	a1,a5
    802006e4:	03813083          	ld	ra,56(sp)
    802006e8:	03013403          	ld	s0,48(sp)
    802006ec:	02813903          	ld	s2,40(sp)
    802006f0:	02013983          	ld	s3,32(sp)
    802006f4:	04010113          	addi	sp,sp,64
    802006f8:	00008067          	ret

00000000802006fc <trap_handler>:
#include "stdint.h"
#include "printk.h"

void clock_set_next_event(void);

void trap_handler(uint64_t scause, uint64_t sepc) {
    802006fc:	fd010113          	addi	sp,sp,-48
    80200700:	02113423          	sd	ra,40(sp)
    80200704:	02813023          	sd	s0,32(sp)
    80200708:	03010413          	addi	s0,sp,48
    8020070c:	fca43c23          	sd	a0,-40(s0)
    80200710:	fcb43823          	sd	a1,-48(s0)
    uint64_t is_interrupt = scause >> 63;
    80200714:	fd843783          	ld	a5,-40(s0)
    80200718:	03f7d793          	srli	a5,a5,0x3f
    8020071c:	fef43423          	sd	a5,-24(s0)
    uint64_t cause = scause & 0x7fffffffffffffffUL;
    80200720:	fd843703          	ld	a4,-40(s0)
    80200724:	fff00793          	li	a5,-1
    80200728:	0017d793          	srli	a5,a5,0x1
    8020072c:	00f777b3          	and	a5,a4,a5
    80200730:	fef43023          	sd	a5,-32(s0)
   
    if (is_interrupt && cause == 5) {
    80200734:	fe843783          	ld	a5,-24(s0)
    80200738:	02078263          	beqz	a5,8020075c <trap_handler+0x60>
    8020073c:	fe043703          	ld	a4,-32(s0)
    80200740:	00500793          	li	a5,5
    80200744:	00f71c63          	bne	a4,a5,8020075c <trap_handler+0x60>
      printk("[S] Supervisor Mode Timer Interrupt\n");
    80200748:	00002517          	auipc	a0,0x2
    8020074c:	91850513          	addi	a0,a0,-1768 # 80202060 <_srodata+0x60>
    80200750:	761000ef          	jal	802016b0 <printk>

      clock_set_next_event();
    80200754:	a55ff0ef          	jal	802001a8 <clock_set_next_event>
    80200758:	01c0006f          	j	80200774 <trap_handler+0x78>
    } else {


     printk("Unexpected trap: scause = %lx, spec = %lx\n",
    8020075c:	fd043603          	ld	a2,-48(s0)
    80200760:	fd843583          	ld	a1,-40(s0)
    80200764:	00002517          	auipc	a0,0x2
    80200768:	92450513          	addi	a0,a0,-1756 # 80202088 <_srodata+0x88>
    8020076c:	745000ef          	jal	802016b0 <printk>
            scause, sepc);
    }
}
    80200770:	00000013          	nop
    80200774:	00000013          	nop
    80200778:	02813083          	ld	ra,40(sp)
    8020077c:	02013403          	ld	s0,32(sp)
    80200780:	03010113          	addi	sp,sp,48
    80200784:	00008067          	ret

0000000080200788 <start_kernel>:
#include "printk.h"

extern void test();

int start_kernel() {
    80200788:	ff010113          	addi	sp,sp,-16
    8020078c:	00113423          	sd	ra,8(sp)
    80200790:	00813023          	sd	s0,0(sp)
    80200794:	01010413          	addi	s0,sp,16
    printk("2024");
    80200798:	00002517          	auipc	a0,0x2
    8020079c:	92050513          	addi	a0,a0,-1760 # 802020b8 <_srodata+0xb8>
    802007a0:	711000ef          	jal	802016b0 <printk>
    printk(" ZJU Operating System\n");
    802007a4:	00002517          	auipc	a0,0x2
    802007a8:	91c50513          	addi	a0,a0,-1764 # 802020c0 <_srodata+0xc0>
    802007ac:	705000ef          	jal	802016b0 <printk>

    test();
    802007b0:	01c000ef          	jal	802007cc <test>
    return 0;
    802007b4:	00000793          	li	a5,0
}
    802007b8:	00078513          	mv	a0,a5
    802007bc:	00813083          	ld	ra,8(sp)
    802007c0:	00013403          	ld	s0,0(sp)
    802007c4:	01010113          	addi	sp,sp,16
    802007c8:	00008067          	ret

00000000802007cc <test>:
#include "sbi.h"

#include "printk.h"

void test() {
    802007cc:	fe010113          	addi	sp,sp,-32
    802007d0:	00113c23          	sd	ra,24(sp)
    802007d4:	00813823          	sd	s0,16(sp)
    802007d8:	02010413          	addi	s0,sp,32
    int i = 0;
    802007dc:	fe042623          	sw	zero,-20(s0)
    while (1) {
        if ((++i) % 100000000 == 0) {
    802007e0:	fec42783          	lw	a5,-20(s0)
    802007e4:	0017879b          	addiw	a5,a5,1
    802007e8:	fef42623          	sw	a5,-20(s0)
    802007ec:	fec42783          	lw	a5,-20(s0)
    802007f0:	00078713          	mv	a4,a5
    802007f4:	05f5e7b7          	lui	a5,0x5f5e
    802007f8:	1007879b          	addiw	a5,a5,256 # 5f5e100 <_skernel-0x7a2a1f00>
    802007fc:	02f767bb          	remw	a5,a4,a5
    80200800:	0007879b          	sext.w	a5,a5
    80200804:	fc079ee3          	bnez	a5,802007e0 <test+0x14>
            printk("kernel is running!\n");
    80200808:	00002517          	auipc	a0,0x2
    8020080c:	8d050513          	addi	a0,a0,-1840 # 802020d8 <_srodata+0xd8>
    80200810:	6a1000ef          	jal	802016b0 <printk>
            i = 0;
    80200814:	fe042623          	sw	zero,-20(s0)
        if ((++i) % 100000000 == 0) {
    80200818:	fc9ff06f          	j	802007e0 <test+0x14>

000000008020081c <putc>:
// credit: 45gfg9 <45gfg9@45gfg9.net>

#include "printk.h"
#include "sbi.h"

int putc(int c) {
    8020081c:	fe010113          	addi	sp,sp,-32
    80200820:	00113c23          	sd	ra,24(sp)
    80200824:	00813823          	sd	s0,16(sp)
    80200828:	02010413          	addi	s0,sp,32
    8020082c:	00050793          	mv	a5,a0
    80200830:	fef42623          	sw	a5,-20(s0)
    sbi_debug_console_write_byte(c);
    80200834:	fec42783          	lw	a5,-20(s0)
    80200838:	0ff7f793          	zext.b	a5,a5
    8020083c:	00078513          	mv	a0,a5
    80200840:	d05ff0ef          	jal	80200544 <sbi_debug_console_write_byte>
    return (char)c;
    80200844:	fec42783          	lw	a5,-20(s0)
    80200848:	0ff7f793          	zext.b	a5,a5
    8020084c:	0007879b          	sext.w	a5,a5
}
    80200850:	00078513          	mv	a0,a5
    80200854:	01813083          	ld	ra,24(sp)
    80200858:	01013403          	ld	s0,16(sp)
    8020085c:	02010113          	addi	sp,sp,32
    80200860:	00008067          	ret

0000000080200864 <isspace>:
    bool sign;
    int width;
    int prec;
};

int isspace(int c) {
    80200864:	fe010113          	addi	sp,sp,-32
    80200868:	00813c23          	sd	s0,24(sp)
    8020086c:	02010413          	addi	s0,sp,32
    80200870:	00050793          	mv	a5,a0
    80200874:	fef42623          	sw	a5,-20(s0)
    return c == ' ' || (c >= '\t' && c <= '\r');
    80200878:	fec42783          	lw	a5,-20(s0)
    8020087c:	0007871b          	sext.w	a4,a5
    80200880:	02000793          	li	a5,32
    80200884:	02f70263          	beq	a4,a5,802008a8 <isspace+0x44>
    80200888:	fec42783          	lw	a5,-20(s0)
    8020088c:	0007871b          	sext.w	a4,a5
    80200890:	00800793          	li	a5,8
    80200894:	00e7de63          	bge	a5,a4,802008b0 <isspace+0x4c>
    80200898:	fec42783          	lw	a5,-20(s0)
    8020089c:	0007871b          	sext.w	a4,a5
    802008a0:	00d00793          	li	a5,13
    802008a4:	00e7c663          	blt	a5,a4,802008b0 <isspace+0x4c>
    802008a8:	00100793          	li	a5,1
    802008ac:	0080006f          	j	802008b4 <isspace+0x50>
    802008b0:	00000793          	li	a5,0
}
    802008b4:	00078513          	mv	a0,a5
    802008b8:	01813403          	ld	s0,24(sp)
    802008bc:	02010113          	addi	sp,sp,32
    802008c0:	00008067          	ret

00000000802008c4 <strtol>:

long strtol(const char *restrict nptr, char **restrict endptr, int base) {
    802008c4:	fb010113          	addi	sp,sp,-80
    802008c8:	04113423          	sd	ra,72(sp)
    802008cc:	04813023          	sd	s0,64(sp)
    802008d0:	05010413          	addi	s0,sp,80
    802008d4:	fca43423          	sd	a0,-56(s0)
    802008d8:	fcb43023          	sd	a1,-64(s0)
    802008dc:	00060793          	mv	a5,a2
    802008e0:	faf42e23          	sw	a5,-68(s0)
    long ret = 0;
    802008e4:	fe043423          	sd	zero,-24(s0)
    bool neg = false;
    802008e8:	fe0403a3          	sb	zero,-25(s0)
    const char *p = nptr;
    802008ec:	fc843783          	ld	a5,-56(s0)
    802008f0:	fcf43c23          	sd	a5,-40(s0)

    while (isspace(*p)) {
    802008f4:	0100006f          	j	80200904 <strtol+0x40>
        p++;
    802008f8:	fd843783          	ld	a5,-40(s0)
    802008fc:	00178793          	addi	a5,a5,1
    80200900:	fcf43c23          	sd	a5,-40(s0)
    while (isspace(*p)) {
    80200904:	fd843783          	ld	a5,-40(s0)
    80200908:	0007c783          	lbu	a5,0(a5)
    8020090c:	0007879b          	sext.w	a5,a5
    80200910:	00078513          	mv	a0,a5
    80200914:	f51ff0ef          	jal	80200864 <isspace>
    80200918:	00050793          	mv	a5,a0
    8020091c:	fc079ee3          	bnez	a5,802008f8 <strtol+0x34>
    }

    if (*p == '-') {
    80200920:	fd843783          	ld	a5,-40(s0)
    80200924:	0007c783          	lbu	a5,0(a5)
    80200928:	00078713          	mv	a4,a5
    8020092c:	02d00793          	li	a5,45
    80200930:	00f71e63          	bne	a4,a5,8020094c <strtol+0x88>
        neg = true;
    80200934:	00100793          	li	a5,1
    80200938:	fef403a3          	sb	a5,-25(s0)
        p++;
    8020093c:	fd843783          	ld	a5,-40(s0)
    80200940:	00178793          	addi	a5,a5,1
    80200944:	fcf43c23          	sd	a5,-40(s0)
    80200948:	0240006f          	j	8020096c <strtol+0xa8>
    } else if (*p == '+') {
    8020094c:	fd843783          	ld	a5,-40(s0)
    80200950:	0007c783          	lbu	a5,0(a5)
    80200954:	00078713          	mv	a4,a5
    80200958:	02b00793          	li	a5,43
    8020095c:	00f71863          	bne	a4,a5,8020096c <strtol+0xa8>
        p++;
    80200960:	fd843783          	ld	a5,-40(s0)
    80200964:	00178793          	addi	a5,a5,1
    80200968:	fcf43c23          	sd	a5,-40(s0)
    }

    if (base == 0) {
    8020096c:	fbc42783          	lw	a5,-68(s0)
    80200970:	0007879b          	sext.w	a5,a5
    80200974:	06079c63          	bnez	a5,802009ec <strtol+0x128>
        if (*p == '0') {
    80200978:	fd843783          	ld	a5,-40(s0)
    8020097c:	0007c783          	lbu	a5,0(a5)
    80200980:	00078713          	mv	a4,a5
    80200984:	03000793          	li	a5,48
    80200988:	04f71e63          	bne	a4,a5,802009e4 <strtol+0x120>
            p++;
    8020098c:	fd843783          	ld	a5,-40(s0)
    80200990:	00178793          	addi	a5,a5,1
    80200994:	fcf43c23          	sd	a5,-40(s0)
            if (*p == 'x' || *p == 'X') {
    80200998:	fd843783          	ld	a5,-40(s0)
    8020099c:	0007c783          	lbu	a5,0(a5)
    802009a0:	00078713          	mv	a4,a5
    802009a4:	07800793          	li	a5,120
    802009a8:	00f70c63          	beq	a4,a5,802009c0 <strtol+0xfc>
    802009ac:	fd843783          	ld	a5,-40(s0)
    802009b0:	0007c783          	lbu	a5,0(a5)
    802009b4:	00078713          	mv	a4,a5
    802009b8:	05800793          	li	a5,88
    802009bc:	00f71e63          	bne	a4,a5,802009d8 <strtol+0x114>
                base = 16;
    802009c0:	01000793          	li	a5,16
    802009c4:	faf42e23          	sw	a5,-68(s0)
                p++;
    802009c8:	fd843783          	ld	a5,-40(s0)
    802009cc:	00178793          	addi	a5,a5,1
    802009d0:	fcf43c23          	sd	a5,-40(s0)
    802009d4:	0180006f          	j	802009ec <strtol+0x128>
            } else {
                base = 8;
    802009d8:	00800793          	li	a5,8
    802009dc:	faf42e23          	sw	a5,-68(s0)
    802009e0:	00c0006f          	j	802009ec <strtol+0x128>
            }
        } else {
            base = 10;
    802009e4:	00a00793          	li	a5,10
    802009e8:	faf42e23          	sw	a5,-68(s0)
        }
    }

    while (1) {
        int digit;
        if (*p >= '0' && *p <= '9') {
    802009ec:	fd843783          	ld	a5,-40(s0)
    802009f0:	0007c783          	lbu	a5,0(a5)
    802009f4:	00078713          	mv	a4,a5
    802009f8:	02f00793          	li	a5,47
    802009fc:	02e7f863          	bgeu	a5,a4,80200a2c <strtol+0x168>
    80200a00:	fd843783          	ld	a5,-40(s0)
    80200a04:	0007c783          	lbu	a5,0(a5)
    80200a08:	00078713          	mv	a4,a5
    80200a0c:	03900793          	li	a5,57
    80200a10:	00e7ee63          	bltu	a5,a4,80200a2c <strtol+0x168>
            digit = *p - '0';
    80200a14:	fd843783          	ld	a5,-40(s0)
    80200a18:	0007c783          	lbu	a5,0(a5)
    80200a1c:	0007879b          	sext.w	a5,a5
    80200a20:	fd07879b          	addiw	a5,a5,-48
    80200a24:	fcf42a23          	sw	a5,-44(s0)
    80200a28:	0800006f          	j	80200aa8 <strtol+0x1e4>
        } else if (*p >= 'a' && *p <= 'z') {
    80200a2c:	fd843783          	ld	a5,-40(s0)
    80200a30:	0007c783          	lbu	a5,0(a5)
    80200a34:	00078713          	mv	a4,a5
    80200a38:	06000793          	li	a5,96
    80200a3c:	02e7f863          	bgeu	a5,a4,80200a6c <strtol+0x1a8>
    80200a40:	fd843783          	ld	a5,-40(s0)
    80200a44:	0007c783          	lbu	a5,0(a5)
    80200a48:	00078713          	mv	a4,a5
    80200a4c:	07a00793          	li	a5,122
    80200a50:	00e7ee63          	bltu	a5,a4,80200a6c <strtol+0x1a8>
            digit = *p - ('a' - 10);
    80200a54:	fd843783          	ld	a5,-40(s0)
    80200a58:	0007c783          	lbu	a5,0(a5)
    80200a5c:	0007879b          	sext.w	a5,a5
    80200a60:	fa97879b          	addiw	a5,a5,-87
    80200a64:	fcf42a23          	sw	a5,-44(s0)
    80200a68:	0400006f          	j	80200aa8 <strtol+0x1e4>
        } else if (*p >= 'A' && *p <= 'Z') {
    80200a6c:	fd843783          	ld	a5,-40(s0)
    80200a70:	0007c783          	lbu	a5,0(a5)
    80200a74:	00078713          	mv	a4,a5
    80200a78:	04000793          	li	a5,64
    80200a7c:	06e7f863          	bgeu	a5,a4,80200aec <strtol+0x228>
    80200a80:	fd843783          	ld	a5,-40(s0)
    80200a84:	0007c783          	lbu	a5,0(a5)
    80200a88:	00078713          	mv	a4,a5
    80200a8c:	05a00793          	li	a5,90
    80200a90:	04e7ee63          	bltu	a5,a4,80200aec <strtol+0x228>
            digit = *p - ('A' - 10);
    80200a94:	fd843783          	ld	a5,-40(s0)
    80200a98:	0007c783          	lbu	a5,0(a5)
    80200a9c:	0007879b          	sext.w	a5,a5
    80200aa0:	fc97879b          	addiw	a5,a5,-55
    80200aa4:	fcf42a23          	sw	a5,-44(s0)
        } else {
            break;
        }

        if (digit >= base) {
    80200aa8:	fd442783          	lw	a5,-44(s0)
    80200aac:	00078713          	mv	a4,a5
    80200ab0:	fbc42783          	lw	a5,-68(s0)
    80200ab4:	0007071b          	sext.w	a4,a4
    80200ab8:	0007879b          	sext.w	a5,a5
    80200abc:	02f75663          	bge	a4,a5,80200ae8 <strtol+0x224>
            break;
        }

        ret = ret * base + digit;
    80200ac0:	fbc42703          	lw	a4,-68(s0)
    80200ac4:	fe843783          	ld	a5,-24(s0)
    80200ac8:	02f70733          	mul	a4,a4,a5
    80200acc:	fd442783          	lw	a5,-44(s0)
    80200ad0:	00f707b3          	add	a5,a4,a5
    80200ad4:	fef43423          	sd	a5,-24(s0)
        p++;
    80200ad8:	fd843783          	ld	a5,-40(s0)
    80200adc:	00178793          	addi	a5,a5,1
    80200ae0:	fcf43c23          	sd	a5,-40(s0)
    while (1) {
    80200ae4:	f09ff06f          	j	802009ec <strtol+0x128>
            break;
    80200ae8:	00000013          	nop
    }

    if (endptr) {
    80200aec:	fc043783          	ld	a5,-64(s0)
    80200af0:	00078863          	beqz	a5,80200b00 <strtol+0x23c>
        *endptr = (char *)p;
    80200af4:	fc043783          	ld	a5,-64(s0)
    80200af8:	fd843703          	ld	a4,-40(s0)
    80200afc:	00e7b023          	sd	a4,0(a5)
    }

    return neg ? -ret : ret;
    80200b00:	fe744783          	lbu	a5,-25(s0)
    80200b04:	0ff7f793          	zext.b	a5,a5
    80200b08:	00078863          	beqz	a5,80200b18 <strtol+0x254>
    80200b0c:	fe843783          	ld	a5,-24(s0)
    80200b10:	40f007b3          	neg	a5,a5
    80200b14:	0080006f          	j	80200b1c <strtol+0x258>
    80200b18:	fe843783          	ld	a5,-24(s0)
}
    80200b1c:	00078513          	mv	a0,a5
    80200b20:	04813083          	ld	ra,72(sp)
    80200b24:	04013403          	ld	s0,64(sp)
    80200b28:	05010113          	addi	sp,sp,80
    80200b2c:	00008067          	ret

0000000080200b30 <puts_wo_nl>:

// puts without newline
static int puts_wo_nl(int (*putch)(int), const char *s) {
    80200b30:	fd010113          	addi	sp,sp,-48
    80200b34:	02113423          	sd	ra,40(sp)
    80200b38:	02813023          	sd	s0,32(sp)
    80200b3c:	03010413          	addi	s0,sp,48
    80200b40:	fca43c23          	sd	a0,-40(s0)
    80200b44:	fcb43823          	sd	a1,-48(s0)
    if (!s) {
    80200b48:	fd043783          	ld	a5,-48(s0)
    80200b4c:	00079863          	bnez	a5,80200b5c <puts_wo_nl+0x2c>
        s = "(null)";
    80200b50:	00001797          	auipc	a5,0x1
    80200b54:	5a078793          	addi	a5,a5,1440 # 802020f0 <_srodata+0xf0>
    80200b58:	fcf43823          	sd	a5,-48(s0)
    }
    const char *p = s;
    80200b5c:	fd043783          	ld	a5,-48(s0)
    80200b60:	fef43423          	sd	a5,-24(s0)
    while (*p) {
    80200b64:	0240006f          	j	80200b88 <puts_wo_nl+0x58>
        putch(*p++);
    80200b68:	fe843783          	ld	a5,-24(s0)
    80200b6c:	00178713          	addi	a4,a5,1
    80200b70:	fee43423          	sd	a4,-24(s0)
    80200b74:	0007c783          	lbu	a5,0(a5)
    80200b78:	0007871b          	sext.w	a4,a5
    80200b7c:	fd843783          	ld	a5,-40(s0)
    80200b80:	00070513          	mv	a0,a4
    80200b84:	000780e7          	jalr	a5
    while (*p) {
    80200b88:	fe843783          	ld	a5,-24(s0)
    80200b8c:	0007c783          	lbu	a5,0(a5)
    80200b90:	fc079ce3          	bnez	a5,80200b68 <puts_wo_nl+0x38>
    }
    return p - s;
    80200b94:	fe843703          	ld	a4,-24(s0)
    80200b98:	fd043783          	ld	a5,-48(s0)
    80200b9c:	40f707b3          	sub	a5,a4,a5
    80200ba0:	0007879b          	sext.w	a5,a5
}
    80200ba4:	00078513          	mv	a0,a5
    80200ba8:	02813083          	ld	ra,40(sp)
    80200bac:	02013403          	ld	s0,32(sp)
    80200bb0:	03010113          	addi	sp,sp,48
    80200bb4:	00008067          	ret

0000000080200bb8 <print_dec_int>:

static int print_dec_int(int (*putch)(int), unsigned long num, bool is_signed, struct fmt_flags *flags) {
    80200bb8:	f9010113          	addi	sp,sp,-112
    80200bbc:	06113423          	sd	ra,104(sp)
    80200bc0:	06813023          	sd	s0,96(sp)
    80200bc4:	07010413          	addi	s0,sp,112
    80200bc8:	faa43423          	sd	a0,-88(s0)
    80200bcc:	fab43023          	sd	a1,-96(s0)
    80200bd0:	00060793          	mv	a5,a2
    80200bd4:	f8d43823          	sd	a3,-112(s0)
    80200bd8:	f8f40fa3          	sb	a5,-97(s0)
    if (is_signed && num == 0x8000000000000000UL) {
    80200bdc:	f9f44783          	lbu	a5,-97(s0)
    80200be0:	0ff7f793          	zext.b	a5,a5
    80200be4:	02078663          	beqz	a5,80200c10 <print_dec_int+0x58>
    80200be8:	fa043703          	ld	a4,-96(s0)
    80200bec:	fff00793          	li	a5,-1
    80200bf0:	03f79793          	slli	a5,a5,0x3f
    80200bf4:	00f71e63          	bne	a4,a5,80200c10 <print_dec_int+0x58>
        // special case for 0x8000000000000000
        return puts_wo_nl(putch, "-9223372036854775808");
    80200bf8:	00001597          	auipc	a1,0x1
    80200bfc:	50058593          	addi	a1,a1,1280 # 802020f8 <_srodata+0xf8>
    80200c00:	fa843503          	ld	a0,-88(s0)
    80200c04:	f2dff0ef          	jal	80200b30 <puts_wo_nl>
    80200c08:	00050793          	mv	a5,a0
    80200c0c:	2a00006f          	j	80200eac <print_dec_int+0x2f4>
    }

    if (flags->prec == 0 && num == 0) {
    80200c10:	f9043783          	ld	a5,-112(s0)
    80200c14:	00c7a783          	lw	a5,12(a5)
    80200c18:	00079a63          	bnez	a5,80200c2c <print_dec_int+0x74>
    80200c1c:	fa043783          	ld	a5,-96(s0)
    80200c20:	00079663          	bnez	a5,80200c2c <print_dec_int+0x74>
        return 0;
    80200c24:	00000793          	li	a5,0
    80200c28:	2840006f          	j	80200eac <print_dec_int+0x2f4>
    }

    bool neg = false;
    80200c2c:	fe0407a3          	sb	zero,-17(s0)

    if (is_signed && (long)num < 0) {
    80200c30:	f9f44783          	lbu	a5,-97(s0)
    80200c34:	0ff7f793          	zext.b	a5,a5
    80200c38:	02078063          	beqz	a5,80200c58 <print_dec_int+0xa0>
    80200c3c:	fa043783          	ld	a5,-96(s0)
    80200c40:	0007dc63          	bgez	a5,80200c58 <print_dec_int+0xa0>
        neg = true;
    80200c44:	00100793          	li	a5,1
    80200c48:	fef407a3          	sb	a5,-17(s0)
        num = -num;
    80200c4c:	fa043783          	ld	a5,-96(s0)
    80200c50:	40f007b3          	neg	a5,a5
    80200c54:	faf43023          	sd	a5,-96(s0)
    }

    char buf[20];
    int decdigits = 0;
    80200c58:	fe042423          	sw	zero,-24(s0)

    bool has_sign_char = is_signed && (neg || flags->sign || flags->spaceflag);
    80200c5c:	f9f44783          	lbu	a5,-97(s0)
    80200c60:	0ff7f793          	zext.b	a5,a5
    80200c64:	02078863          	beqz	a5,80200c94 <print_dec_int+0xdc>
    80200c68:	fef44783          	lbu	a5,-17(s0)
    80200c6c:	0ff7f793          	zext.b	a5,a5
    80200c70:	00079e63          	bnez	a5,80200c8c <print_dec_int+0xd4>
    80200c74:	f9043783          	ld	a5,-112(s0)
    80200c78:	0057c783          	lbu	a5,5(a5)
    80200c7c:	00079863          	bnez	a5,80200c8c <print_dec_int+0xd4>
    80200c80:	f9043783          	ld	a5,-112(s0)
    80200c84:	0047c783          	lbu	a5,4(a5)
    80200c88:	00078663          	beqz	a5,80200c94 <print_dec_int+0xdc>
    80200c8c:	00100793          	li	a5,1
    80200c90:	0080006f          	j	80200c98 <print_dec_int+0xe0>
    80200c94:	00000793          	li	a5,0
    80200c98:	fcf40ba3          	sb	a5,-41(s0)
    80200c9c:	fd744783          	lbu	a5,-41(s0)
    80200ca0:	0017f793          	andi	a5,a5,1
    80200ca4:	fcf40ba3          	sb	a5,-41(s0)

    do {
        buf[decdigits++] = num % 10 + '0';
    80200ca8:	fa043703          	ld	a4,-96(s0)
    80200cac:	00a00793          	li	a5,10
    80200cb0:	02f777b3          	remu	a5,a4,a5
    80200cb4:	0ff7f713          	zext.b	a4,a5
    80200cb8:	fe842783          	lw	a5,-24(s0)
    80200cbc:	0017869b          	addiw	a3,a5,1
    80200cc0:	fed42423          	sw	a3,-24(s0)
    80200cc4:	0307071b          	addiw	a4,a4,48
    80200cc8:	0ff77713          	zext.b	a4,a4
    80200ccc:	ff078793          	addi	a5,a5,-16
    80200cd0:	008787b3          	add	a5,a5,s0
    80200cd4:	fce78423          	sb	a4,-56(a5)
        num /= 10;
    80200cd8:	fa043703          	ld	a4,-96(s0)
    80200cdc:	00a00793          	li	a5,10
    80200ce0:	02f757b3          	divu	a5,a4,a5
    80200ce4:	faf43023          	sd	a5,-96(s0)
    } while (num);
    80200ce8:	fa043783          	ld	a5,-96(s0)
    80200cec:	fa079ee3          	bnez	a5,80200ca8 <print_dec_int+0xf0>

    if (flags->prec == -1 && flags->zeroflag) {
    80200cf0:	f9043783          	ld	a5,-112(s0)
    80200cf4:	00c7a783          	lw	a5,12(a5)
    80200cf8:	00078713          	mv	a4,a5
    80200cfc:	fff00793          	li	a5,-1
    80200d00:	02f71063          	bne	a4,a5,80200d20 <print_dec_int+0x168>
    80200d04:	f9043783          	ld	a5,-112(s0)
    80200d08:	0037c783          	lbu	a5,3(a5)
    80200d0c:	00078a63          	beqz	a5,80200d20 <print_dec_int+0x168>
        flags->prec = flags->width;
    80200d10:	f9043783          	ld	a5,-112(s0)
    80200d14:	0087a703          	lw	a4,8(a5)
    80200d18:	f9043783          	ld	a5,-112(s0)
    80200d1c:	00e7a623          	sw	a4,12(a5)
    }

    int written = 0;
    80200d20:	fe042223          	sw	zero,-28(s0)

    for (int i = flags->width - __MAX(decdigits, flags->prec) - has_sign_char; i > 0; i--) {
    80200d24:	f9043783          	ld	a5,-112(s0)
    80200d28:	0087a703          	lw	a4,8(a5)
    80200d2c:	fe842783          	lw	a5,-24(s0)
    80200d30:	fcf42823          	sw	a5,-48(s0)
    80200d34:	f9043783          	ld	a5,-112(s0)
    80200d38:	00c7a783          	lw	a5,12(a5)
    80200d3c:	fcf42623          	sw	a5,-52(s0)
    80200d40:	fd042783          	lw	a5,-48(s0)
    80200d44:	00078593          	mv	a1,a5
    80200d48:	fcc42783          	lw	a5,-52(s0)
    80200d4c:	00078613          	mv	a2,a5
    80200d50:	0006069b          	sext.w	a3,a2
    80200d54:	0005879b          	sext.w	a5,a1
    80200d58:	00f6d463          	bge	a3,a5,80200d60 <print_dec_int+0x1a8>
    80200d5c:	00058613          	mv	a2,a1
    80200d60:	0006079b          	sext.w	a5,a2
    80200d64:	40f707bb          	subw	a5,a4,a5
    80200d68:	0007871b          	sext.w	a4,a5
    80200d6c:	fd744783          	lbu	a5,-41(s0)
    80200d70:	0007879b          	sext.w	a5,a5
    80200d74:	40f707bb          	subw	a5,a4,a5
    80200d78:	fef42023          	sw	a5,-32(s0)
    80200d7c:	0280006f          	j	80200da4 <print_dec_int+0x1ec>
        putch(' ');
    80200d80:	fa843783          	ld	a5,-88(s0)
    80200d84:	02000513          	li	a0,32
    80200d88:	000780e7          	jalr	a5
        ++written;
    80200d8c:	fe442783          	lw	a5,-28(s0)
    80200d90:	0017879b          	addiw	a5,a5,1
    80200d94:	fef42223          	sw	a5,-28(s0)
    for (int i = flags->width - __MAX(decdigits, flags->prec) - has_sign_char; i > 0; i--) {
    80200d98:	fe042783          	lw	a5,-32(s0)
    80200d9c:	fff7879b          	addiw	a5,a5,-1
    80200da0:	fef42023          	sw	a5,-32(s0)
    80200da4:	fe042783          	lw	a5,-32(s0)
    80200da8:	0007879b          	sext.w	a5,a5
    80200dac:	fcf04ae3          	bgtz	a5,80200d80 <print_dec_int+0x1c8>
    }

    if (has_sign_char) {
    80200db0:	fd744783          	lbu	a5,-41(s0)
    80200db4:	0ff7f793          	zext.b	a5,a5
    80200db8:	04078463          	beqz	a5,80200e00 <print_dec_int+0x248>
        putch(neg ? '-' : flags->sign ? '+' : ' ');
    80200dbc:	fef44783          	lbu	a5,-17(s0)
    80200dc0:	0ff7f793          	zext.b	a5,a5
    80200dc4:	00078663          	beqz	a5,80200dd0 <print_dec_int+0x218>
    80200dc8:	02d00793          	li	a5,45
    80200dcc:	01c0006f          	j	80200de8 <print_dec_int+0x230>
    80200dd0:	f9043783          	ld	a5,-112(s0)
    80200dd4:	0057c783          	lbu	a5,5(a5)
    80200dd8:	00078663          	beqz	a5,80200de4 <print_dec_int+0x22c>
    80200ddc:	02b00793          	li	a5,43
    80200de0:	0080006f          	j	80200de8 <print_dec_int+0x230>
    80200de4:	02000793          	li	a5,32
    80200de8:	fa843703          	ld	a4,-88(s0)
    80200dec:	00078513          	mv	a0,a5
    80200df0:	000700e7          	jalr	a4
        ++written;
    80200df4:	fe442783          	lw	a5,-28(s0)
    80200df8:	0017879b          	addiw	a5,a5,1
    80200dfc:	fef42223          	sw	a5,-28(s0)
    }

    for (int i = decdigits; i < flags->prec - has_sign_char; i++) {
    80200e00:	fe842783          	lw	a5,-24(s0)
    80200e04:	fcf42e23          	sw	a5,-36(s0)
    80200e08:	0280006f          	j	80200e30 <print_dec_int+0x278>
        putch('0');
    80200e0c:	fa843783          	ld	a5,-88(s0)
    80200e10:	03000513          	li	a0,48
    80200e14:	000780e7          	jalr	a5
        ++written;
    80200e18:	fe442783          	lw	a5,-28(s0)
    80200e1c:	0017879b          	addiw	a5,a5,1
    80200e20:	fef42223          	sw	a5,-28(s0)
    for (int i = decdigits; i < flags->prec - has_sign_char; i++) {
    80200e24:	fdc42783          	lw	a5,-36(s0)
    80200e28:	0017879b          	addiw	a5,a5,1
    80200e2c:	fcf42e23          	sw	a5,-36(s0)
    80200e30:	f9043783          	ld	a5,-112(s0)
    80200e34:	00c7a703          	lw	a4,12(a5)
    80200e38:	fd744783          	lbu	a5,-41(s0)
    80200e3c:	0007879b          	sext.w	a5,a5
    80200e40:	40f707bb          	subw	a5,a4,a5
    80200e44:	0007871b          	sext.w	a4,a5
    80200e48:	fdc42783          	lw	a5,-36(s0)
    80200e4c:	0007879b          	sext.w	a5,a5
    80200e50:	fae7cee3          	blt	a5,a4,80200e0c <print_dec_int+0x254>
    }

    for (int i = decdigits - 1; i >= 0; i--) {
    80200e54:	fe842783          	lw	a5,-24(s0)
    80200e58:	fff7879b          	addiw	a5,a5,-1
    80200e5c:	fcf42c23          	sw	a5,-40(s0)
    80200e60:	03c0006f          	j	80200e9c <print_dec_int+0x2e4>
        putch(buf[i]);
    80200e64:	fd842783          	lw	a5,-40(s0)
    80200e68:	ff078793          	addi	a5,a5,-16
    80200e6c:	008787b3          	add	a5,a5,s0
    80200e70:	fc87c783          	lbu	a5,-56(a5)
    80200e74:	0007871b          	sext.w	a4,a5
    80200e78:	fa843783          	ld	a5,-88(s0)
    80200e7c:	00070513          	mv	a0,a4
    80200e80:	000780e7          	jalr	a5
        ++written;
    80200e84:	fe442783          	lw	a5,-28(s0)
    80200e88:	0017879b          	addiw	a5,a5,1
    80200e8c:	fef42223          	sw	a5,-28(s0)
    for (int i = decdigits - 1; i >= 0; i--) {
    80200e90:	fd842783          	lw	a5,-40(s0)
    80200e94:	fff7879b          	addiw	a5,a5,-1
    80200e98:	fcf42c23          	sw	a5,-40(s0)
    80200e9c:	fd842783          	lw	a5,-40(s0)
    80200ea0:	0007879b          	sext.w	a5,a5
    80200ea4:	fc07d0e3          	bgez	a5,80200e64 <print_dec_int+0x2ac>
    }

    return written;
    80200ea8:	fe442783          	lw	a5,-28(s0)
}
    80200eac:	00078513          	mv	a0,a5
    80200eb0:	06813083          	ld	ra,104(sp)
    80200eb4:	06013403          	ld	s0,96(sp)
    80200eb8:	07010113          	addi	sp,sp,112
    80200ebc:	00008067          	ret

0000000080200ec0 <vprintfmt>:

int vprintfmt(int (*putch)(int), const char *fmt, va_list vl) {
    80200ec0:	f4010113          	addi	sp,sp,-192
    80200ec4:	0a113c23          	sd	ra,184(sp)
    80200ec8:	0a813823          	sd	s0,176(sp)
    80200ecc:	0c010413          	addi	s0,sp,192
    80200ed0:	f4a43c23          	sd	a0,-168(s0)
    80200ed4:	f4b43823          	sd	a1,-176(s0)
    80200ed8:	f4c43423          	sd	a2,-184(s0)
    static const char lowerxdigits[] = "0123456789abcdef";
    static const char upperxdigits[] = "0123456789ABCDEF";

    struct fmt_flags flags = {};
    80200edc:	f8043023          	sd	zero,-128(s0)
    80200ee0:	f8043423          	sd	zero,-120(s0)

    int written = 0;
    80200ee4:	fe042623          	sw	zero,-20(s0)

    for (; *fmt; fmt++) {
    80200ee8:	7a40006f          	j	8020168c <vprintfmt+0x7cc>
        if (flags.in_format) {
    80200eec:	f8044783          	lbu	a5,-128(s0)
    80200ef0:	72078e63          	beqz	a5,8020162c <vprintfmt+0x76c>
            if (*fmt == '#') {
    80200ef4:	f5043783          	ld	a5,-176(s0)
    80200ef8:	0007c783          	lbu	a5,0(a5)
    80200efc:	00078713          	mv	a4,a5
    80200f00:	02300793          	li	a5,35
    80200f04:	00f71863          	bne	a4,a5,80200f14 <vprintfmt+0x54>
                flags.sharpflag = true;
    80200f08:	00100793          	li	a5,1
    80200f0c:	f8f40123          	sb	a5,-126(s0)
    80200f10:	7700006f          	j	80201680 <vprintfmt+0x7c0>
            } else if (*fmt == '0') {
    80200f14:	f5043783          	ld	a5,-176(s0)
    80200f18:	0007c783          	lbu	a5,0(a5)
    80200f1c:	00078713          	mv	a4,a5
    80200f20:	03000793          	li	a5,48
    80200f24:	00f71863          	bne	a4,a5,80200f34 <vprintfmt+0x74>
                flags.zeroflag = true;
    80200f28:	00100793          	li	a5,1
    80200f2c:	f8f401a3          	sb	a5,-125(s0)
    80200f30:	7500006f          	j	80201680 <vprintfmt+0x7c0>
            } else if (*fmt == 'l' || *fmt == 'z' || *fmt == 't' || *fmt == 'j') {
    80200f34:	f5043783          	ld	a5,-176(s0)
    80200f38:	0007c783          	lbu	a5,0(a5)
    80200f3c:	00078713          	mv	a4,a5
    80200f40:	06c00793          	li	a5,108
    80200f44:	04f70063          	beq	a4,a5,80200f84 <vprintfmt+0xc4>
    80200f48:	f5043783          	ld	a5,-176(s0)
    80200f4c:	0007c783          	lbu	a5,0(a5)
    80200f50:	00078713          	mv	a4,a5
    80200f54:	07a00793          	li	a5,122
    80200f58:	02f70663          	beq	a4,a5,80200f84 <vprintfmt+0xc4>
    80200f5c:	f5043783          	ld	a5,-176(s0)
    80200f60:	0007c783          	lbu	a5,0(a5)
    80200f64:	00078713          	mv	a4,a5
    80200f68:	07400793          	li	a5,116
    80200f6c:	00f70c63          	beq	a4,a5,80200f84 <vprintfmt+0xc4>
    80200f70:	f5043783          	ld	a5,-176(s0)
    80200f74:	0007c783          	lbu	a5,0(a5)
    80200f78:	00078713          	mv	a4,a5
    80200f7c:	06a00793          	li	a5,106
    80200f80:	00f71863          	bne	a4,a5,80200f90 <vprintfmt+0xd0>
                // l: long, z: size_t, t: ptrdiff_t, j: intmax_t
                flags.longflag = true;
    80200f84:	00100793          	li	a5,1
    80200f88:	f8f400a3          	sb	a5,-127(s0)
    80200f8c:	6f40006f          	j	80201680 <vprintfmt+0x7c0>
            } else if (*fmt == '+') {
    80200f90:	f5043783          	ld	a5,-176(s0)
    80200f94:	0007c783          	lbu	a5,0(a5)
    80200f98:	00078713          	mv	a4,a5
    80200f9c:	02b00793          	li	a5,43
    80200fa0:	00f71863          	bne	a4,a5,80200fb0 <vprintfmt+0xf0>
                flags.sign = true;
    80200fa4:	00100793          	li	a5,1
    80200fa8:	f8f402a3          	sb	a5,-123(s0)
    80200fac:	6d40006f          	j	80201680 <vprintfmt+0x7c0>
            } else if (*fmt == ' ') {
    80200fb0:	f5043783          	ld	a5,-176(s0)
    80200fb4:	0007c783          	lbu	a5,0(a5)
    80200fb8:	00078713          	mv	a4,a5
    80200fbc:	02000793          	li	a5,32
    80200fc0:	00f71863          	bne	a4,a5,80200fd0 <vprintfmt+0x110>
                flags.spaceflag = true;
    80200fc4:	00100793          	li	a5,1
    80200fc8:	f8f40223          	sb	a5,-124(s0)
    80200fcc:	6b40006f          	j	80201680 <vprintfmt+0x7c0>
            } else if (*fmt == '*') {
    80200fd0:	f5043783          	ld	a5,-176(s0)
    80200fd4:	0007c783          	lbu	a5,0(a5)
    80200fd8:	00078713          	mv	a4,a5
    80200fdc:	02a00793          	li	a5,42
    80200fe0:	00f71e63          	bne	a4,a5,80200ffc <vprintfmt+0x13c>
                flags.width = va_arg(vl, int);
    80200fe4:	f4843783          	ld	a5,-184(s0)
    80200fe8:	00878713          	addi	a4,a5,8
    80200fec:	f4e43423          	sd	a4,-184(s0)
    80200ff0:	0007a783          	lw	a5,0(a5)
    80200ff4:	f8f42423          	sw	a5,-120(s0)
    80200ff8:	6880006f          	j	80201680 <vprintfmt+0x7c0>
            } else if (*fmt >= '1' && *fmt <= '9') {
    80200ffc:	f5043783          	ld	a5,-176(s0)
    80201000:	0007c783          	lbu	a5,0(a5)
    80201004:	00078713          	mv	a4,a5
    80201008:	03000793          	li	a5,48
    8020100c:	04e7f663          	bgeu	a5,a4,80201058 <vprintfmt+0x198>
    80201010:	f5043783          	ld	a5,-176(s0)
    80201014:	0007c783          	lbu	a5,0(a5)
    80201018:	00078713          	mv	a4,a5
    8020101c:	03900793          	li	a5,57
    80201020:	02e7ec63          	bltu	a5,a4,80201058 <vprintfmt+0x198>
                flags.width = strtol(fmt, (char **)&fmt, 10);
    80201024:	f5043783          	ld	a5,-176(s0)
    80201028:	f5040713          	addi	a4,s0,-176
    8020102c:	00a00613          	li	a2,10
    80201030:	00070593          	mv	a1,a4
    80201034:	00078513          	mv	a0,a5
    80201038:	88dff0ef          	jal	802008c4 <strtol>
    8020103c:	00050793          	mv	a5,a0
    80201040:	0007879b          	sext.w	a5,a5
    80201044:	f8f42423          	sw	a5,-120(s0)
                fmt--;
    80201048:	f5043783          	ld	a5,-176(s0)
    8020104c:	fff78793          	addi	a5,a5,-1
    80201050:	f4f43823          	sd	a5,-176(s0)
    80201054:	62c0006f          	j	80201680 <vprintfmt+0x7c0>
            } else if (*fmt == '.') {
    80201058:	f5043783          	ld	a5,-176(s0)
    8020105c:	0007c783          	lbu	a5,0(a5)
    80201060:	00078713          	mv	a4,a5
    80201064:	02e00793          	li	a5,46
    80201068:	06f71863          	bne	a4,a5,802010d8 <vprintfmt+0x218>
                fmt++;
    8020106c:	f5043783          	ld	a5,-176(s0)
    80201070:	00178793          	addi	a5,a5,1
    80201074:	f4f43823          	sd	a5,-176(s0)
                if (*fmt == '*') {
    80201078:	f5043783          	ld	a5,-176(s0)
    8020107c:	0007c783          	lbu	a5,0(a5)
    80201080:	00078713          	mv	a4,a5
    80201084:	02a00793          	li	a5,42
    80201088:	00f71e63          	bne	a4,a5,802010a4 <vprintfmt+0x1e4>
                    flags.prec = va_arg(vl, int);
    8020108c:	f4843783          	ld	a5,-184(s0)
    80201090:	00878713          	addi	a4,a5,8
    80201094:	f4e43423          	sd	a4,-184(s0)
    80201098:	0007a783          	lw	a5,0(a5)
    8020109c:	f8f42623          	sw	a5,-116(s0)
    802010a0:	5e00006f          	j	80201680 <vprintfmt+0x7c0>
                } else {
                    flags.prec = strtol(fmt, (char **)&fmt, 10);
    802010a4:	f5043783          	ld	a5,-176(s0)
    802010a8:	f5040713          	addi	a4,s0,-176
    802010ac:	00a00613          	li	a2,10
    802010b0:	00070593          	mv	a1,a4
    802010b4:	00078513          	mv	a0,a5
    802010b8:	80dff0ef          	jal	802008c4 <strtol>
    802010bc:	00050793          	mv	a5,a0
    802010c0:	0007879b          	sext.w	a5,a5
    802010c4:	f8f42623          	sw	a5,-116(s0)
                    fmt--;
    802010c8:	f5043783          	ld	a5,-176(s0)
    802010cc:	fff78793          	addi	a5,a5,-1
    802010d0:	f4f43823          	sd	a5,-176(s0)
    802010d4:	5ac0006f          	j	80201680 <vprintfmt+0x7c0>
                }
            } else if (*fmt == 'x' || *fmt == 'X' || *fmt == 'p') {
    802010d8:	f5043783          	ld	a5,-176(s0)
    802010dc:	0007c783          	lbu	a5,0(a5)
    802010e0:	00078713          	mv	a4,a5
    802010e4:	07800793          	li	a5,120
    802010e8:	02f70663          	beq	a4,a5,80201114 <vprintfmt+0x254>
    802010ec:	f5043783          	ld	a5,-176(s0)
    802010f0:	0007c783          	lbu	a5,0(a5)
    802010f4:	00078713          	mv	a4,a5
    802010f8:	05800793          	li	a5,88
    802010fc:	00f70c63          	beq	a4,a5,80201114 <vprintfmt+0x254>
    80201100:	f5043783          	ld	a5,-176(s0)
    80201104:	0007c783          	lbu	a5,0(a5)
    80201108:	00078713          	mv	a4,a5
    8020110c:	07000793          	li	a5,112
    80201110:	30f71263          	bne	a4,a5,80201414 <vprintfmt+0x554>
                bool is_long = *fmt == 'p' || flags.longflag;
    80201114:	f5043783          	ld	a5,-176(s0)
    80201118:	0007c783          	lbu	a5,0(a5)
    8020111c:	00078713          	mv	a4,a5
    80201120:	07000793          	li	a5,112
    80201124:	00f70663          	beq	a4,a5,80201130 <vprintfmt+0x270>
    80201128:	f8144783          	lbu	a5,-127(s0)
    8020112c:	00078663          	beqz	a5,80201138 <vprintfmt+0x278>
    80201130:	00100793          	li	a5,1
    80201134:	0080006f          	j	8020113c <vprintfmt+0x27c>
    80201138:	00000793          	li	a5,0
    8020113c:	faf403a3          	sb	a5,-89(s0)
    80201140:	fa744783          	lbu	a5,-89(s0)
    80201144:	0017f793          	andi	a5,a5,1
    80201148:	faf403a3          	sb	a5,-89(s0)

                unsigned long num = is_long ? va_arg(vl, unsigned long) : va_arg(vl, unsigned int);
    8020114c:	fa744783          	lbu	a5,-89(s0)
    80201150:	0ff7f793          	zext.b	a5,a5
    80201154:	00078c63          	beqz	a5,8020116c <vprintfmt+0x2ac>
    80201158:	f4843783          	ld	a5,-184(s0)
    8020115c:	00878713          	addi	a4,a5,8
    80201160:	f4e43423          	sd	a4,-184(s0)
    80201164:	0007b783          	ld	a5,0(a5)
    80201168:	01c0006f          	j	80201184 <vprintfmt+0x2c4>
    8020116c:	f4843783          	ld	a5,-184(s0)
    80201170:	00878713          	addi	a4,a5,8
    80201174:	f4e43423          	sd	a4,-184(s0)
    80201178:	0007a783          	lw	a5,0(a5)
    8020117c:	02079793          	slli	a5,a5,0x20
    80201180:	0207d793          	srli	a5,a5,0x20
    80201184:	fef43023          	sd	a5,-32(s0)

                if (flags.prec == 0 && num == 0 && *fmt != 'p') {
    80201188:	f8c42783          	lw	a5,-116(s0)
    8020118c:	02079463          	bnez	a5,802011b4 <vprintfmt+0x2f4>
    80201190:	fe043783          	ld	a5,-32(s0)
    80201194:	02079063          	bnez	a5,802011b4 <vprintfmt+0x2f4>
    80201198:	f5043783          	ld	a5,-176(s0)
    8020119c:	0007c783          	lbu	a5,0(a5)
    802011a0:	00078713          	mv	a4,a5
    802011a4:	07000793          	li	a5,112
    802011a8:	00f70663          	beq	a4,a5,802011b4 <vprintfmt+0x2f4>
                    flags.in_format = false;
    802011ac:	f8040023          	sb	zero,-128(s0)
    802011b0:	4d00006f          	j	80201680 <vprintfmt+0x7c0>
                    continue;
                }

                // 0x prefix for pointers, or, if # flag is set and non-zero
                bool prefix = *fmt == 'p' || (flags.sharpflag && num != 0);
    802011b4:	f5043783          	ld	a5,-176(s0)
    802011b8:	0007c783          	lbu	a5,0(a5)
    802011bc:	00078713          	mv	a4,a5
    802011c0:	07000793          	li	a5,112
    802011c4:	00f70a63          	beq	a4,a5,802011d8 <vprintfmt+0x318>
    802011c8:	f8244783          	lbu	a5,-126(s0)
    802011cc:	00078a63          	beqz	a5,802011e0 <vprintfmt+0x320>
    802011d0:	fe043783          	ld	a5,-32(s0)
    802011d4:	00078663          	beqz	a5,802011e0 <vprintfmt+0x320>
    802011d8:	00100793          	li	a5,1
    802011dc:	0080006f          	j	802011e4 <vprintfmt+0x324>
    802011e0:	00000793          	li	a5,0
    802011e4:	faf40323          	sb	a5,-90(s0)
    802011e8:	fa644783          	lbu	a5,-90(s0)
    802011ec:	0017f793          	andi	a5,a5,1
    802011f0:	faf40323          	sb	a5,-90(s0)

                int hexdigits = 0;
    802011f4:	fc042e23          	sw	zero,-36(s0)
                const char *xdigits = *fmt == 'X' ? upperxdigits : lowerxdigits;
    802011f8:	f5043783          	ld	a5,-176(s0)
    802011fc:	0007c783          	lbu	a5,0(a5)
    80201200:	00078713          	mv	a4,a5
    80201204:	05800793          	li	a5,88
    80201208:	00f71863          	bne	a4,a5,80201218 <vprintfmt+0x358>
    8020120c:	00001797          	auipc	a5,0x1
    80201210:	f0478793          	addi	a5,a5,-252 # 80202110 <upperxdigits.1>
    80201214:	00c0006f          	j	80201220 <vprintfmt+0x360>
    80201218:	00001797          	auipc	a5,0x1
    8020121c:	f1078793          	addi	a5,a5,-240 # 80202128 <lowerxdigits.0>
    80201220:	f8f43c23          	sd	a5,-104(s0)
                char buf[2 * sizeof(unsigned long)];

                do {
                    buf[hexdigits++] = xdigits[num & 0xf];
    80201224:	fe043783          	ld	a5,-32(s0)
    80201228:	00f7f793          	andi	a5,a5,15
    8020122c:	f9843703          	ld	a4,-104(s0)
    80201230:	00f70733          	add	a4,a4,a5
    80201234:	fdc42783          	lw	a5,-36(s0)
    80201238:	0017869b          	addiw	a3,a5,1
    8020123c:	fcd42e23          	sw	a3,-36(s0)
    80201240:	00074703          	lbu	a4,0(a4)
    80201244:	ff078793          	addi	a5,a5,-16
    80201248:	008787b3          	add	a5,a5,s0
    8020124c:	f8e78023          	sb	a4,-128(a5)
                    num >>= 4;
    80201250:	fe043783          	ld	a5,-32(s0)
    80201254:	0047d793          	srli	a5,a5,0x4
    80201258:	fef43023          	sd	a5,-32(s0)
                } while (num);
    8020125c:	fe043783          	ld	a5,-32(s0)
    80201260:	fc0792e3          	bnez	a5,80201224 <vprintfmt+0x364>

                if (flags.prec == -1 && flags.zeroflag) {
    80201264:	f8c42783          	lw	a5,-116(s0)
    80201268:	00078713          	mv	a4,a5
    8020126c:	fff00793          	li	a5,-1
    80201270:	02f71663          	bne	a4,a5,8020129c <vprintfmt+0x3dc>
    80201274:	f8344783          	lbu	a5,-125(s0)
    80201278:	02078263          	beqz	a5,8020129c <vprintfmt+0x3dc>
                    flags.prec = flags.width - 2 * prefix;
    8020127c:	f8842703          	lw	a4,-120(s0)
    80201280:	fa644783          	lbu	a5,-90(s0)
    80201284:	0007879b          	sext.w	a5,a5
    80201288:	0017979b          	slliw	a5,a5,0x1
    8020128c:	0007879b          	sext.w	a5,a5
    80201290:	40f707bb          	subw	a5,a4,a5
    80201294:	0007879b          	sext.w	a5,a5
    80201298:	f8f42623          	sw	a5,-116(s0)
                }

                for (int i = flags.width - 2 * prefix - __MAX(hexdigits, flags.prec); i > 0; i--) {
    8020129c:	f8842703          	lw	a4,-120(s0)
    802012a0:	fa644783          	lbu	a5,-90(s0)
    802012a4:	0007879b          	sext.w	a5,a5
    802012a8:	0017979b          	slliw	a5,a5,0x1
    802012ac:	0007879b          	sext.w	a5,a5
    802012b0:	40f707bb          	subw	a5,a4,a5
    802012b4:	0007871b          	sext.w	a4,a5
    802012b8:	fdc42783          	lw	a5,-36(s0)
    802012bc:	f8f42a23          	sw	a5,-108(s0)
    802012c0:	f8c42783          	lw	a5,-116(s0)
    802012c4:	f8f42823          	sw	a5,-112(s0)
    802012c8:	f9442783          	lw	a5,-108(s0)
    802012cc:	00078593          	mv	a1,a5
    802012d0:	f9042783          	lw	a5,-112(s0)
    802012d4:	00078613          	mv	a2,a5
    802012d8:	0006069b          	sext.w	a3,a2
    802012dc:	0005879b          	sext.w	a5,a1
    802012e0:	00f6d463          	bge	a3,a5,802012e8 <vprintfmt+0x428>
    802012e4:	00058613          	mv	a2,a1
    802012e8:	0006079b          	sext.w	a5,a2
    802012ec:	40f707bb          	subw	a5,a4,a5
    802012f0:	fcf42c23          	sw	a5,-40(s0)
    802012f4:	0280006f          	j	8020131c <vprintfmt+0x45c>
                    putch(' ');
    802012f8:	f5843783          	ld	a5,-168(s0)
    802012fc:	02000513          	li	a0,32
    80201300:	000780e7          	jalr	a5
                    ++written;
    80201304:	fec42783          	lw	a5,-20(s0)
    80201308:	0017879b          	addiw	a5,a5,1
    8020130c:	fef42623          	sw	a5,-20(s0)
                for (int i = flags.width - 2 * prefix - __MAX(hexdigits, flags.prec); i > 0; i--) {
    80201310:	fd842783          	lw	a5,-40(s0)
    80201314:	fff7879b          	addiw	a5,a5,-1
    80201318:	fcf42c23          	sw	a5,-40(s0)
    8020131c:	fd842783          	lw	a5,-40(s0)
    80201320:	0007879b          	sext.w	a5,a5
    80201324:	fcf04ae3          	bgtz	a5,802012f8 <vprintfmt+0x438>
                }

                if (prefix) {
    80201328:	fa644783          	lbu	a5,-90(s0)
    8020132c:	0ff7f793          	zext.b	a5,a5
    80201330:	04078463          	beqz	a5,80201378 <vprintfmt+0x4b8>
                    putch('0');
    80201334:	f5843783          	ld	a5,-168(s0)
    80201338:	03000513          	li	a0,48
    8020133c:	000780e7          	jalr	a5
                    putch(*fmt == 'X' ? 'X' : 'x');
    80201340:	f5043783          	ld	a5,-176(s0)
    80201344:	0007c783          	lbu	a5,0(a5)
    80201348:	00078713          	mv	a4,a5
    8020134c:	05800793          	li	a5,88
    80201350:	00f71663          	bne	a4,a5,8020135c <vprintfmt+0x49c>
    80201354:	05800793          	li	a5,88
    80201358:	0080006f          	j	80201360 <vprintfmt+0x4a0>
    8020135c:	07800793          	li	a5,120
    80201360:	f5843703          	ld	a4,-168(s0)
    80201364:	00078513          	mv	a0,a5
    80201368:	000700e7          	jalr	a4
                    written += 2;
    8020136c:	fec42783          	lw	a5,-20(s0)
    80201370:	0027879b          	addiw	a5,a5,2
    80201374:	fef42623          	sw	a5,-20(s0)
                }

                for (int i = hexdigits; i < flags.prec; i++) {
    80201378:	fdc42783          	lw	a5,-36(s0)
    8020137c:	fcf42a23          	sw	a5,-44(s0)
    80201380:	0280006f          	j	802013a8 <vprintfmt+0x4e8>
                    putch('0');
    80201384:	f5843783          	ld	a5,-168(s0)
    80201388:	03000513          	li	a0,48
    8020138c:	000780e7          	jalr	a5
                    ++written;
    80201390:	fec42783          	lw	a5,-20(s0)
    80201394:	0017879b          	addiw	a5,a5,1
    80201398:	fef42623          	sw	a5,-20(s0)
                for (int i = hexdigits; i < flags.prec; i++) {
    8020139c:	fd442783          	lw	a5,-44(s0)
    802013a0:	0017879b          	addiw	a5,a5,1
    802013a4:	fcf42a23          	sw	a5,-44(s0)
    802013a8:	f8c42703          	lw	a4,-116(s0)
    802013ac:	fd442783          	lw	a5,-44(s0)
    802013b0:	0007879b          	sext.w	a5,a5
    802013b4:	fce7c8e3          	blt	a5,a4,80201384 <vprintfmt+0x4c4>
                }

                for (int i = hexdigits - 1; i >= 0; i--) {
    802013b8:	fdc42783          	lw	a5,-36(s0)
    802013bc:	fff7879b          	addiw	a5,a5,-1
    802013c0:	fcf42823          	sw	a5,-48(s0)
    802013c4:	03c0006f          	j	80201400 <vprintfmt+0x540>
                    putch(buf[i]);
    802013c8:	fd042783          	lw	a5,-48(s0)
    802013cc:	ff078793          	addi	a5,a5,-16
    802013d0:	008787b3          	add	a5,a5,s0
    802013d4:	f807c783          	lbu	a5,-128(a5)
    802013d8:	0007871b          	sext.w	a4,a5
    802013dc:	f5843783          	ld	a5,-168(s0)
    802013e0:	00070513          	mv	a0,a4
    802013e4:	000780e7          	jalr	a5
                    ++written;
    802013e8:	fec42783          	lw	a5,-20(s0)
    802013ec:	0017879b          	addiw	a5,a5,1
    802013f0:	fef42623          	sw	a5,-20(s0)
                for (int i = hexdigits - 1; i >= 0; i--) {
    802013f4:	fd042783          	lw	a5,-48(s0)
    802013f8:	fff7879b          	addiw	a5,a5,-1
    802013fc:	fcf42823          	sw	a5,-48(s0)
    80201400:	fd042783          	lw	a5,-48(s0)
    80201404:	0007879b          	sext.w	a5,a5
    80201408:	fc07d0e3          	bgez	a5,802013c8 <vprintfmt+0x508>
                }

                flags.in_format = false;
    8020140c:	f8040023          	sb	zero,-128(s0)
            } else if (*fmt == 'x' || *fmt == 'X' || *fmt == 'p') {
    80201410:	2700006f          	j	80201680 <vprintfmt+0x7c0>
            } else if (*fmt == 'd' || *fmt == 'i' || *fmt == 'u') {
    80201414:	f5043783          	ld	a5,-176(s0)
    80201418:	0007c783          	lbu	a5,0(a5)
    8020141c:	00078713          	mv	a4,a5
    80201420:	06400793          	li	a5,100
    80201424:	02f70663          	beq	a4,a5,80201450 <vprintfmt+0x590>
    80201428:	f5043783          	ld	a5,-176(s0)
    8020142c:	0007c783          	lbu	a5,0(a5)
    80201430:	00078713          	mv	a4,a5
    80201434:	06900793          	li	a5,105
    80201438:	00f70c63          	beq	a4,a5,80201450 <vprintfmt+0x590>
    8020143c:	f5043783          	ld	a5,-176(s0)
    80201440:	0007c783          	lbu	a5,0(a5)
    80201444:	00078713          	mv	a4,a5
    80201448:	07500793          	li	a5,117
    8020144c:	08f71063          	bne	a4,a5,802014cc <vprintfmt+0x60c>
                long num = flags.longflag ? va_arg(vl, long) : va_arg(vl, int);
    80201450:	f8144783          	lbu	a5,-127(s0)
    80201454:	00078c63          	beqz	a5,8020146c <vprintfmt+0x5ac>
    80201458:	f4843783          	ld	a5,-184(s0)
    8020145c:	00878713          	addi	a4,a5,8
    80201460:	f4e43423          	sd	a4,-184(s0)
    80201464:	0007b783          	ld	a5,0(a5)
    80201468:	0140006f          	j	8020147c <vprintfmt+0x5bc>
    8020146c:	f4843783          	ld	a5,-184(s0)
    80201470:	00878713          	addi	a4,a5,8
    80201474:	f4e43423          	sd	a4,-184(s0)
    80201478:	0007a783          	lw	a5,0(a5)
    8020147c:	faf43423          	sd	a5,-88(s0)

                written += print_dec_int(putch, num, *fmt != 'u', &flags);
    80201480:	fa843583          	ld	a1,-88(s0)
    80201484:	f5043783          	ld	a5,-176(s0)
    80201488:	0007c783          	lbu	a5,0(a5)
    8020148c:	0007871b          	sext.w	a4,a5
    80201490:	07500793          	li	a5,117
    80201494:	40f707b3          	sub	a5,a4,a5
    80201498:	00f037b3          	snez	a5,a5
    8020149c:	0ff7f793          	zext.b	a5,a5
    802014a0:	f8040713          	addi	a4,s0,-128
    802014a4:	00070693          	mv	a3,a4
    802014a8:	00078613          	mv	a2,a5
    802014ac:	f5843503          	ld	a0,-168(s0)
    802014b0:	f08ff0ef          	jal	80200bb8 <print_dec_int>
    802014b4:	00050793          	mv	a5,a0
    802014b8:	fec42703          	lw	a4,-20(s0)
    802014bc:	00f707bb          	addw	a5,a4,a5
    802014c0:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
    802014c4:	f8040023          	sb	zero,-128(s0)
            } else if (*fmt == 'd' || *fmt == 'i' || *fmt == 'u') {
    802014c8:	1b80006f          	j	80201680 <vprintfmt+0x7c0>
            } else if (*fmt == 'n') {
    802014cc:	f5043783          	ld	a5,-176(s0)
    802014d0:	0007c783          	lbu	a5,0(a5)
    802014d4:	00078713          	mv	a4,a5
    802014d8:	06e00793          	li	a5,110
    802014dc:	04f71c63          	bne	a4,a5,80201534 <vprintfmt+0x674>
                if (flags.longflag) {
    802014e0:	f8144783          	lbu	a5,-127(s0)
    802014e4:	02078463          	beqz	a5,8020150c <vprintfmt+0x64c>
                    long *n = va_arg(vl, long *);
    802014e8:	f4843783          	ld	a5,-184(s0)
    802014ec:	00878713          	addi	a4,a5,8
    802014f0:	f4e43423          	sd	a4,-184(s0)
    802014f4:	0007b783          	ld	a5,0(a5)
    802014f8:	faf43823          	sd	a5,-80(s0)
                    *n = written;
    802014fc:	fec42703          	lw	a4,-20(s0)
    80201500:	fb043783          	ld	a5,-80(s0)
    80201504:	00e7b023          	sd	a4,0(a5)
    80201508:	0240006f          	j	8020152c <vprintfmt+0x66c>
                } else {
                    int *n = va_arg(vl, int *);
    8020150c:	f4843783          	ld	a5,-184(s0)
    80201510:	00878713          	addi	a4,a5,8
    80201514:	f4e43423          	sd	a4,-184(s0)
    80201518:	0007b783          	ld	a5,0(a5)
    8020151c:	faf43c23          	sd	a5,-72(s0)
                    *n = written;
    80201520:	fb843783          	ld	a5,-72(s0)
    80201524:	fec42703          	lw	a4,-20(s0)
    80201528:	00e7a023          	sw	a4,0(a5)
                }
                flags.in_format = false;
    8020152c:	f8040023          	sb	zero,-128(s0)
    80201530:	1500006f          	j	80201680 <vprintfmt+0x7c0>
            } else if (*fmt == 's') {
    80201534:	f5043783          	ld	a5,-176(s0)
    80201538:	0007c783          	lbu	a5,0(a5)
    8020153c:	00078713          	mv	a4,a5
    80201540:	07300793          	li	a5,115
    80201544:	02f71e63          	bne	a4,a5,80201580 <vprintfmt+0x6c0>
                const char *s = va_arg(vl, const char *);
    80201548:	f4843783          	ld	a5,-184(s0)
    8020154c:	00878713          	addi	a4,a5,8
    80201550:	f4e43423          	sd	a4,-184(s0)
    80201554:	0007b783          	ld	a5,0(a5)
    80201558:	fcf43023          	sd	a5,-64(s0)
                written += puts_wo_nl(putch, s);
    8020155c:	fc043583          	ld	a1,-64(s0)
    80201560:	f5843503          	ld	a0,-168(s0)
    80201564:	dccff0ef          	jal	80200b30 <puts_wo_nl>
    80201568:	00050793          	mv	a5,a0
    8020156c:	fec42703          	lw	a4,-20(s0)
    80201570:	00f707bb          	addw	a5,a4,a5
    80201574:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
    80201578:	f8040023          	sb	zero,-128(s0)
    8020157c:	1040006f          	j	80201680 <vprintfmt+0x7c0>
            } else if (*fmt == 'c') {
    80201580:	f5043783          	ld	a5,-176(s0)
    80201584:	0007c783          	lbu	a5,0(a5)
    80201588:	00078713          	mv	a4,a5
    8020158c:	06300793          	li	a5,99
    80201590:	02f71e63          	bne	a4,a5,802015cc <vprintfmt+0x70c>
                int ch = va_arg(vl, int);
    80201594:	f4843783          	ld	a5,-184(s0)
    80201598:	00878713          	addi	a4,a5,8
    8020159c:	f4e43423          	sd	a4,-184(s0)
    802015a0:	0007a783          	lw	a5,0(a5)
    802015a4:	fcf42623          	sw	a5,-52(s0)
                putch(ch);
    802015a8:	fcc42703          	lw	a4,-52(s0)
    802015ac:	f5843783          	ld	a5,-168(s0)
    802015b0:	00070513          	mv	a0,a4
    802015b4:	000780e7          	jalr	a5
                ++written;
    802015b8:	fec42783          	lw	a5,-20(s0)
    802015bc:	0017879b          	addiw	a5,a5,1
    802015c0:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
    802015c4:	f8040023          	sb	zero,-128(s0)
    802015c8:	0b80006f          	j	80201680 <vprintfmt+0x7c0>
            } else if (*fmt == '%') {
    802015cc:	f5043783          	ld	a5,-176(s0)
    802015d0:	0007c783          	lbu	a5,0(a5)
    802015d4:	00078713          	mv	a4,a5
    802015d8:	02500793          	li	a5,37
    802015dc:	02f71263          	bne	a4,a5,80201600 <vprintfmt+0x740>
                putch('%');
    802015e0:	f5843783          	ld	a5,-168(s0)
    802015e4:	02500513          	li	a0,37
    802015e8:	000780e7          	jalr	a5
                ++written;
    802015ec:	fec42783          	lw	a5,-20(s0)
    802015f0:	0017879b          	addiw	a5,a5,1
    802015f4:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
    802015f8:	f8040023          	sb	zero,-128(s0)
    802015fc:	0840006f          	j	80201680 <vprintfmt+0x7c0>
            } else {
                putch(*fmt);
    80201600:	f5043783          	ld	a5,-176(s0)
    80201604:	0007c783          	lbu	a5,0(a5)
    80201608:	0007871b          	sext.w	a4,a5
    8020160c:	f5843783          	ld	a5,-168(s0)
    80201610:	00070513          	mv	a0,a4
    80201614:	000780e7          	jalr	a5
                ++written;
    80201618:	fec42783          	lw	a5,-20(s0)
    8020161c:	0017879b          	addiw	a5,a5,1
    80201620:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
    80201624:	f8040023          	sb	zero,-128(s0)
    80201628:	0580006f          	j	80201680 <vprintfmt+0x7c0>
            }
        } else if (*fmt == '%') {
    8020162c:	f5043783          	ld	a5,-176(s0)
    80201630:	0007c783          	lbu	a5,0(a5)
    80201634:	00078713          	mv	a4,a5
    80201638:	02500793          	li	a5,37
    8020163c:	02f71063          	bne	a4,a5,8020165c <vprintfmt+0x79c>
            flags = (struct fmt_flags) {.in_format = true, .prec = -1};
    80201640:	f8043023          	sd	zero,-128(s0)
    80201644:	f8043423          	sd	zero,-120(s0)
    80201648:	00100793          	li	a5,1
    8020164c:	f8f40023          	sb	a5,-128(s0)
    80201650:	fff00793          	li	a5,-1
    80201654:	f8f42623          	sw	a5,-116(s0)
    80201658:	0280006f          	j	80201680 <vprintfmt+0x7c0>
        } else {
            putch(*fmt);
    8020165c:	f5043783          	ld	a5,-176(s0)
    80201660:	0007c783          	lbu	a5,0(a5)
    80201664:	0007871b          	sext.w	a4,a5
    80201668:	f5843783          	ld	a5,-168(s0)
    8020166c:	00070513          	mv	a0,a4
    80201670:	000780e7          	jalr	a5
            ++written;
    80201674:	fec42783          	lw	a5,-20(s0)
    80201678:	0017879b          	addiw	a5,a5,1
    8020167c:	fef42623          	sw	a5,-20(s0)
    for (; *fmt; fmt++) {
    80201680:	f5043783          	ld	a5,-176(s0)
    80201684:	00178793          	addi	a5,a5,1
    80201688:	f4f43823          	sd	a5,-176(s0)
    8020168c:	f5043783          	ld	a5,-176(s0)
    80201690:	0007c783          	lbu	a5,0(a5)
    80201694:	84079ce3          	bnez	a5,80200eec <vprintfmt+0x2c>
        }
    }

    return written;
    80201698:	fec42783          	lw	a5,-20(s0)
}
    8020169c:	00078513          	mv	a0,a5
    802016a0:	0b813083          	ld	ra,184(sp)
    802016a4:	0b013403          	ld	s0,176(sp)
    802016a8:	0c010113          	addi	sp,sp,192
    802016ac:	00008067          	ret

00000000802016b0 <printk>:

int printk(const char* s, ...) {
    802016b0:	f9010113          	addi	sp,sp,-112
    802016b4:	02113423          	sd	ra,40(sp)
    802016b8:	02813023          	sd	s0,32(sp)
    802016bc:	03010413          	addi	s0,sp,48
    802016c0:	fca43c23          	sd	a0,-40(s0)
    802016c4:	00b43423          	sd	a1,8(s0)
    802016c8:	00c43823          	sd	a2,16(s0)
    802016cc:	00d43c23          	sd	a3,24(s0)
    802016d0:	02e43023          	sd	a4,32(s0)
    802016d4:	02f43423          	sd	a5,40(s0)
    802016d8:	03043823          	sd	a6,48(s0)
    802016dc:	03143c23          	sd	a7,56(s0)
    int res = 0;
    802016e0:	fe042623          	sw	zero,-20(s0)
    va_list vl;
    va_start(vl, s);
    802016e4:	04040793          	addi	a5,s0,64
    802016e8:	fcf43823          	sd	a5,-48(s0)
    802016ec:	fd043783          	ld	a5,-48(s0)
    802016f0:	fc878793          	addi	a5,a5,-56
    802016f4:	fef43023          	sd	a5,-32(s0)
    res = vprintfmt(putc, s, vl);
    802016f8:	fe043783          	ld	a5,-32(s0)
    802016fc:	00078613          	mv	a2,a5
    80201700:	fd843583          	ld	a1,-40(s0)
    80201704:	fffff517          	auipc	a0,0xfffff
    80201708:	11850513          	addi	a0,a0,280 # 8020081c <putc>
    8020170c:	fb4ff0ef          	jal	80200ec0 <vprintfmt>
    80201710:	00050793          	mv	a5,a0
    80201714:	fef42623          	sw	a5,-20(s0)
    va_end(vl);
    return res;
    80201718:	fec42783          	lw	a5,-20(s0)
}
    8020171c:	00078513          	mv	a0,a5
    80201720:	02813083          	ld	ra,40(sp)
    80201724:	02013403          	ld	s0,32(sp)
    80201728:	07010113          	addi	sp,sp,112
    8020172c:	00008067          	ret

0000000080201730 <srand>:
#include "stdint.h"
#include "stdlib.h"

static uint64_t seed;

void srand(unsigned s) {
    80201730:	fe010113          	addi	sp,sp,-32
    80201734:	00813c23          	sd	s0,24(sp)
    80201738:	02010413          	addi	s0,sp,32
    8020173c:	00050793          	mv	a5,a0
    80201740:	fef42623          	sw	a5,-20(s0)
    seed = s - 1;
    80201744:	fec42783          	lw	a5,-20(s0)
    80201748:	fff7879b          	addiw	a5,a5,-1
    8020174c:	0007879b          	sext.w	a5,a5
    80201750:	02079713          	slli	a4,a5,0x20
    80201754:	02075713          	srli	a4,a4,0x20
    80201758:	00004797          	auipc	a5,0x4
    8020175c:	9c078793          	addi	a5,a5,-1600 # 80205118 <seed>
    80201760:	00e7b023          	sd	a4,0(a5)
}
    80201764:	00000013          	nop
    80201768:	01813403          	ld	s0,24(sp)
    8020176c:	02010113          	addi	sp,sp,32
    80201770:	00008067          	ret

0000000080201774 <rand>:

int rand(void) {
    80201774:	ff010113          	addi	sp,sp,-16
    80201778:	00813423          	sd	s0,8(sp)
    8020177c:	01010413          	addi	s0,sp,16
    seed = 6364136223846793005ULL * seed + 1;
    80201780:	00004797          	auipc	a5,0x4
    80201784:	99878793          	addi	a5,a5,-1640 # 80205118 <seed>
    80201788:	0007b703          	ld	a4,0(a5)
    8020178c:	00001797          	auipc	a5,0x1
    80201790:	9b478793          	addi	a5,a5,-1612 # 80202140 <lowerxdigits.0+0x18>
    80201794:	0007b783          	ld	a5,0(a5)
    80201798:	02f707b3          	mul	a5,a4,a5
    8020179c:	00178713          	addi	a4,a5,1
    802017a0:	00004797          	auipc	a5,0x4
    802017a4:	97878793          	addi	a5,a5,-1672 # 80205118 <seed>
    802017a8:	00e7b023          	sd	a4,0(a5)
    return seed >> 33;
    802017ac:	00004797          	auipc	a5,0x4
    802017b0:	96c78793          	addi	a5,a5,-1684 # 80205118 <seed>
    802017b4:	0007b783          	ld	a5,0(a5)
    802017b8:	0217d793          	srli	a5,a5,0x21
    802017bc:	0007879b          	sext.w	a5,a5
}
    802017c0:	00078513          	mv	a0,a5
    802017c4:	00813403          	ld	s0,8(sp)
    802017c8:	01010113          	addi	sp,sp,16
    802017cc:	00008067          	ret

00000000802017d0 <memset>:
#include "string.h"
#include "stdint.h"

void *memset(void *dest, int c, uint64_t n) {
    802017d0:	fc010113          	addi	sp,sp,-64
    802017d4:	02813c23          	sd	s0,56(sp)
    802017d8:	04010413          	addi	s0,sp,64
    802017dc:	fca43c23          	sd	a0,-40(s0)
    802017e0:	00058793          	mv	a5,a1
    802017e4:	fcc43423          	sd	a2,-56(s0)
    802017e8:	fcf42a23          	sw	a5,-44(s0)
    char *s = (char *)dest;
    802017ec:	fd843783          	ld	a5,-40(s0)
    802017f0:	fef43023          	sd	a5,-32(s0)
    for (uint64_t i = 0; i < n; ++i) {
    802017f4:	fe043423          	sd	zero,-24(s0)
    802017f8:	0280006f          	j	80201820 <memset+0x50>
        s[i] = c;
    802017fc:	fe043703          	ld	a4,-32(s0)
    80201800:	fe843783          	ld	a5,-24(s0)
    80201804:	00f707b3          	add	a5,a4,a5
    80201808:	fd442703          	lw	a4,-44(s0)
    8020180c:	0ff77713          	zext.b	a4,a4
    80201810:	00e78023          	sb	a4,0(a5)
    for (uint64_t i = 0; i < n; ++i) {
    80201814:	fe843783          	ld	a5,-24(s0)
    80201818:	00178793          	addi	a5,a5,1
    8020181c:	fef43423          	sd	a5,-24(s0)
    80201820:	fe843703          	ld	a4,-24(s0)
    80201824:	fc843783          	ld	a5,-56(s0)
    80201828:	fcf76ae3          	bltu	a4,a5,802017fc <memset+0x2c>
    }
    return dest;
    8020182c:	fd843783          	ld	a5,-40(s0)
}
    80201830:	00078513          	mv	a0,a5
    80201834:	03813403          	ld	s0,56(sp)
    80201838:	04010113          	addi	sp,sp,64
    8020183c:	00008067          	ret

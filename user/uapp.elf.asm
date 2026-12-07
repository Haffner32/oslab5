
uapp.elf:     file format elf64-littleriscv


Disassembly of section .text.init:

0000000000000000 <_start>:
   0:	08c0006f          	j	8c <main>

Disassembly of section .text.getpid:

0000000000000004 <getpid>:
   4:	fe010113          	addi	sp,sp,-32
   8:	00813c23          	sd	s0,24(sp)
   c:	02010413          	addi	s0,sp,32
  10:	fe843783          	ld	a5,-24(s0)
  14:	0ac00893          	li	a7,172
  18:	00000073          	ecall
  1c:	00050793          	mv	a5,a0
  20:	fef43423          	sd	a5,-24(s0)
  24:	fe843783          	ld	a5,-24(s0)
  28:	00078513          	mv	a0,a5
  2c:	01813403          	ld	s0,24(sp)
  30:	02010113          	addi	sp,sp,32
  34:	00008067          	ret

Disassembly of section .text.wait:

0000000000000038 <wait>:
  38:	fd010113          	addi	sp,sp,-48
  3c:	02813423          	sd	s0,40(sp)
  40:	03010413          	addi	s0,sp,48
  44:	00050793          	mv	a5,a0
  48:	fcf42e23          	sw	a5,-36(s0)
  4c:	fe042623          	sw	zero,-20(s0)
  50:	0100006f          	j	60 <wait+0x28>
  54:	fec42783          	lw	a5,-20(s0)
  58:	0017879b          	addiw	a5,a5,1
  5c:	fef42623          	sw	a5,-20(s0)
  60:	fec42783          	lw	a5,-20(s0)
  64:	00078713          	mv	a4,a5
  68:	fdc42783          	lw	a5,-36(s0)
  6c:	0007071b          	sext.w	a4,a4
  70:	0007879b          	sext.w	a5,a5
  74:	fef760e3          	bltu	a4,a5,54 <wait+0x1c>
  78:	00000013          	nop
  7c:	00000013          	nop
  80:	02813403          	ld	s0,40(sp)
  84:	03010113          	addi	sp,sp,48
  88:	00008067          	ret

Disassembly of section .text.main:

000000000000008c <main>:
  8c:	ff010113          	addi	sp,sp,-16
  90:	00113423          	sd	ra,8(sp)
  94:	00813023          	sd	s0,0(sp)
  98:	01010413          	addi	s0,sp,16
  9c:	00000097          	auipc	ra,0x0
  a0:	f68080e7          	jalr	-152(ra) # 4 <getpid>
  a4:	00050593          	mv	a1,a0
  a8:	00004797          	auipc	a5,0x4
  ac:	f5878793          	addi	a5,a5,-168 # 4000 <global_increment>
  b0:	0007b783          	ld	a5,0(a5)
  b4:	00178693          	addi	a3,a5,1
  b8:	00004717          	auipc	a4,0x4
  bc:	f4870713          	addi	a4,a4,-184 # 4000 <global_increment>
  c0:	00d73023          	sd	a3,0(a4)
  c4:	00078613          	mv	a2,a5
  c8:	00002517          	auipc	a0,0x2
  cc:	f3850513          	addi	a0,a0,-200 # 2000 <printf+0x1044>
  d0:	00001097          	auipc	ra,0x1
  d4:	eec080e7          	jalr	-276(ra) # fbc <printf>
  d8:	500007b7          	lui	a5,0x50000
  dc:	fff78513          	addi	a0,a5,-1 # 4fffffff <buffer+0x4fffbfef>
  e0:	00000097          	auipc	ra,0x0
  e4:	f58080e7          	jalr	-168(ra) # 38 <wait>
  e8:	00000013          	nop
  ec:	fb1ff06f          	j	9c <main+0x10>

Disassembly of section .text.putc:

00000000000000f0 <putc>:
  f0:	fe010113          	addi	sp,sp,-32
  f4:	00813c23          	sd	s0,24(sp)
  f8:	02010413          	addi	s0,sp,32
  fc:	00050793          	mv	a5,a0
 100:	fef42623          	sw	a5,-20(s0)
 104:	00004797          	auipc	a5,0x4
 108:	f0478793          	addi	a5,a5,-252 # 4008 <tail>
 10c:	0007a783          	lw	a5,0(a5)
 110:	0017871b          	addiw	a4,a5,1
 114:	0007069b          	sext.w	a3,a4
 118:	00004717          	auipc	a4,0x4
 11c:	ef070713          	addi	a4,a4,-272 # 4008 <tail>
 120:	00d72023          	sw	a3,0(a4)
 124:	fec42703          	lw	a4,-20(s0)
 128:	0ff77713          	zext.b	a4,a4
 12c:	00004697          	auipc	a3,0x4
 130:	ee468693          	addi	a3,a3,-284 # 4010 <buffer>
 134:	00f687b3          	add	a5,a3,a5
 138:	00e78023          	sb	a4,0(a5)
 13c:	fec42783          	lw	a5,-20(s0)
 140:	0ff7f793          	zext.b	a5,a5
 144:	0007879b          	sext.w	a5,a5
 148:	00078513          	mv	a0,a5
 14c:	01813403          	ld	s0,24(sp)
 150:	02010113          	addi	sp,sp,32
 154:	00008067          	ret

Disassembly of section .text.isspace:

0000000000000158 <isspace>:
 158:	fe010113          	addi	sp,sp,-32
 15c:	00813c23          	sd	s0,24(sp)
 160:	02010413          	addi	s0,sp,32
 164:	00050793          	mv	a5,a0
 168:	fef42623          	sw	a5,-20(s0)
 16c:	fec42783          	lw	a5,-20(s0)
 170:	0007871b          	sext.w	a4,a5
 174:	02000793          	li	a5,32
 178:	02f70263          	beq	a4,a5,19c <isspace+0x44>
 17c:	fec42783          	lw	a5,-20(s0)
 180:	0007871b          	sext.w	a4,a5
 184:	00800793          	li	a5,8
 188:	00e7de63          	bge	a5,a4,1a4 <isspace+0x4c>
 18c:	fec42783          	lw	a5,-20(s0)
 190:	0007871b          	sext.w	a4,a5
 194:	00d00793          	li	a5,13
 198:	00e7c663          	blt	a5,a4,1a4 <isspace+0x4c>
 19c:	00100793          	li	a5,1
 1a0:	0080006f          	j	1a8 <isspace+0x50>
 1a4:	00000793          	li	a5,0
 1a8:	00078513          	mv	a0,a5
 1ac:	01813403          	ld	s0,24(sp)
 1b0:	02010113          	addi	sp,sp,32
 1b4:	00008067          	ret

Disassembly of section .text.strtol:

00000000000001b8 <strtol>:
 1b8:	fb010113          	addi	sp,sp,-80
 1bc:	04113423          	sd	ra,72(sp)
 1c0:	04813023          	sd	s0,64(sp)
 1c4:	05010413          	addi	s0,sp,80
 1c8:	fca43423          	sd	a0,-56(s0)
 1cc:	fcb43023          	sd	a1,-64(s0)
 1d0:	00060793          	mv	a5,a2
 1d4:	faf42e23          	sw	a5,-68(s0)
 1d8:	fe043423          	sd	zero,-24(s0)
 1dc:	fe0403a3          	sb	zero,-25(s0)
 1e0:	fc843783          	ld	a5,-56(s0)
 1e4:	fcf43c23          	sd	a5,-40(s0)
 1e8:	0100006f          	j	1f8 <strtol+0x40>
 1ec:	fd843783          	ld	a5,-40(s0)
 1f0:	00178793          	addi	a5,a5,1
 1f4:	fcf43c23          	sd	a5,-40(s0)
 1f8:	fd843783          	ld	a5,-40(s0)
 1fc:	0007c783          	lbu	a5,0(a5)
 200:	0007879b          	sext.w	a5,a5
 204:	00078513          	mv	a0,a5
 208:	00000097          	auipc	ra,0x0
 20c:	f50080e7          	jalr	-176(ra) # 158 <isspace>
 210:	00050793          	mv	a5,a0
 214:	fc079ce3          	bnez	a5,1ec <strtol+0x34>
 218:	fd843783          	ld	a5,-40(s0)
 21c:	0007c783          	lbu	a5,0(a5)
 220:	00078713          	mv	a4,a5
 224:	02d00793          	li	a5,45
 228:	00f71e63          	bne	a4,a5,244 <strtol+0x8c>
 22c:	00100793          	li	a5,1
 230:	fef403a3          	sb	a5,-25(s0)
 234:	fd843783          	ld	a5,-40(s0)
 238:	00178793          	addi	a5,a5,1
 23c:	fcf43c23          	sd	a5,-40(s0)
 240:	0240006f          	j	264 <strtol+0xac>
 244:	fd843783          	ld	a5,-40(s0)
 248:	0007c783          	lbu	a5,0(a5)
 24c:	00078713          	mv	a4,a5
 250:	02b00793          	li	a5,43
 254:	00f71863          	bne	a4,a5,264 <strtol+0xac>
 258:	fd843783          	ld	a5,-40(s0)
 25c:	00178793          	addi	a5,a5,1
 260:	fcf43c23          	sd	a5,-40(s0)
 264:	fbc42783          	lw	a5,-68(s0)
 268:	0007879b          	sext.w	a5,a5
 26c:	06079c63          	bnez	a5,2e4 <strtol+0x12c>
 270:	fd843783          	ld	a5,-40(s0)
 274:	0007c783          	lbu	a5,0(a5)
 278:	00078713          	mv	a4,a5
 27c:	03000793          	li	a5,48
 280:	04f71e63          	bne	a4,a5,2dc <strtol+0x124>
 284:	fd843783          	ld	a5,-40(s0)
 288:	00178793          	addi	a5,a5,1
 28c:	fcf43c23          	sd	a5,-40(s0)
 290:	fd843783          	ld	a5,-40(s0)
 294:	0007c783          	lbu	a5,0(a5)
 298:	00078713          	mv	a4,a5
 29c:	07800793          	li	a5,120
 2a0:	00f70c63          	beq	a4,a5,2b8 <strtol+0x100>
 2a4:	fd843783          	ld	a5,-40(s0)
 2a8:	0007c783          	lbu	a5,0(a5)
 2ac:	00078713          	mv	a4,a5
 2b0:	05800793          	li	a5,88
 2b4:	00f71e63          	bne	a4,a5,2d0 <strtol+0x118>
 2b8:	01000793          	li	a5,16
 2bc:	faf42e23          	sw	a5,-68(s0)
 2c0:	fd843783          	ld	a5,-40(s0)
 2c4:	00178793          	addi	a5,a5,1
 2c8:	fcf43c23          	sd	a5,-40(s0)
 2cc:	0180006f          	j	2e4 <strtol+0x12c>
 2d0:	00800793          	li	a5,8
 2d4:	faf42e23          	sw	a5,-68(s0)
 2d8:	00c0006f          	j	2e4 <strtol+0x12c>
 2dc:	00a00793          	li	a5,10
 2e0:	faf42e23          	sw	a5,-68(s0)
 2e4:	fd843783          	ld	a5,-40(s0)
 2e8:	0007c783          	lbu	a5,0(a5)
 2ec:	00078713          	mv	a4,a5
 2f0:	02f00793          	li	a5,47
 2f4:	02e7f863          	bgeu	a5,a4,324 <strtol+0x16c>
 2f8:	fd843783          	ld	a5,-40(s0)
 2fc:	0007c783          	lbu	a5,0(a5)
 300:	00078713          	mv	a4,a5
 304:	03900793          	li	a5,57
 308:	00e7ee63          	bltu	a5,a4,324 <strtol+0x16c>
 30c:	fd843783          	ld	a5,-40(s0)
 310:	0007c783          	lbu	a5,0(a5)
 314:	0007879b          	sext.w	a5,a5
 318:	fd07879b          	addiw	a5,a5,-48
 31c:	fcf42a23          	sw	a5,-44(s0)
 320:	0800006f          	j	3a0 <strtol+0x1e8>
 324:	fd843783          	ld	a5,-40(s0)
 328:	0007c783          	lbu	a5,0(a5)
 32c:	00078713          	mv	a4,a5
 330:	06000793          	li	a5,96
 334:	02e7f863          	bgeu	a5,a4,364 <strtol+0x1ac>
 338:	fd843783          	ld	a5,-40(s0)
 33c:	0007c783          	lbu	a5,0(a5)
 340:	00078713          	mv	a4,a5
 344:	07a00793          	li	a5,122
 348:	00e7ee63          	bltu	a5,a4,364 <strtol+0x1ac>
 34c:	fd843783          	ld	a5,-40(s0)
 350:	0007c783          	lbu	a5,0(a5)
 354:	0007879b          	sext.w	a5,a5
 358:	fa97879b          	addiw	a5,a5,-87
 35c:	fcf42a23          	sw	a5,-44(s0)
 360:	0400006f          	j	3a0 <strtol+0x1e8>
 364:	fd843783          	ld	a5,-40(s0)
 368:	0007c783          	lbu	a5,0(a5)
 36c:	00078713          	mv	a4,a5
 370:	04000793          	li	a5,64
 374:	06e7f863          	bgeu	a5,a4,3e4 <strtol+0x22c>
 378:	fd843783          	ld	a5,-40(s0)
 37c:	0007c783          	lbu	a5,0(a5)
 380:	00078713          	mv	a4,a5
 384:	05a00793          	li	a5,90
 388:	04e7ee63          	bltu	a5,a4,3e4 <strtol+0x22c>
 38c:	fd843783          	ld	a5,-40(s0)
 390:	0007c783          	lbu	a5,0(a5)
 394:	0007879b          	sext.w	a5,a5
 398:	fc97879b          	addiw	a5,a5,-55
 39c:	fcf42a23          	sw	a5,-44(s0)
 3a0:	fd442783          	lw	a5,-44(s0)
 3a4:	00078713          	mv	a4,a5
 3a8:	fbc42783          	lw	a5,-68(s0)
 3ac:	0007071b          	sext.w	a4,a4
 3b0:	0007879b          	sext.w	a5,a5
 3b4:	02f75663          	bge	a4,a5,3e0 <strtol+0x228>
 3b8:	fbc42703          	lw	a4,-68(s0)
 3bc:	fe843783          	ld	a5,-24(s0)
 3c0:	02f70733          	mul	a4,a4,a5
 3c4:	fd442783          	lw	a5,-44(s0)
 3c8:	00f707b3          	add	a5,a4,a5
 3cc:	fef43423          	sd	a5,-24(s0)
 3d0:	fd843783          	ld	a5,-40(s0)
 3d4:	00178793          	addi	a5,a5,1
 3d8:	fcf43c23          	sd	a5,-40(s0)
 3dc:	f09ff06f          	j	2e4 <strtol+0x12c>
 3e0:	00000013          	nop
 3e4:	fc043783          	ld	a5,-64(s0)
 3e8:	00078863          	beqz	a5,3f8 <strtol+0x240>
 3ec:	fc043783          	ld	a5,-64(s0)
 3f0:	fd843703          	ld	a4,-40(s0)
 3f4:	00e7b023          	sd	a4,0(a5)
 3f8:	fe744783          	lbu	a5,-25(s0)
 3fc:	0ff7f793          	zext.b	a5,a5
 400:	00078863          	beqz	a5,410 <strtol+0x258>
 404:	fe843783          	ld	a5,-24(s0)
 408:	40f007b3          	neg	a5,a5
 40c:	0080006f          	j	414 <strtol+0x25c>
 410:	fe843783          	ld	a5,-24(s0)
 414:	00078513          	mv	a0,a5
 418:	04813083          	ld	ra,72(sp)
 41c:	04013403          	ld	s0,64(sp)
 420:	05010113          	addi	sp,sp,80
 424:	00008067          	ret

Disassembly of section .text.puts_wo_nl:

0000000000000428 <puts_wo_nl>:
 428:	fd010113          	addi	sp,sp,-48
 42c:	02113423          	sd	ra,40(sp)
 430:	02813023          	sd	s0,32(sp)
 434:	03010413          	addi	s0,sp,48
 438:	fca43c23          	sd	a0,-40(s0)
 43c:	fcb43823          	sd	a1,-48(s0)
 440:	fd043783          	ld	a5,-48(s0)
 444:	00079863          	bnez	a5,454 <puts_wo_nl+0x2c>
 448:	00002797          	auipc	a5,0x2
 44c:	be078793          	addi	a5,a5,-1056 # 2028 <printf+0x106c>
 450:	fcf43823          	sd	a5,-48(s0)
 454:	fd043783          	ld	a5,-48(s0)
 458:	fef43423          	sd	a5,-24(s0)
 45c:	0240006f          	j	480 <puts_wo_nl+0x58>
 460:	fe843783          	ld	a5,-24(s0)
 464:	00178713          	addi	a4,a5,1
 468:	fee43423          	sd	a4,-24(s0)
 46c:	0007c783          	lbu	a5,0(a5)
 470:	0007871b          	sext.w	a4,a5
 474:	fd843783          	ld	a5,-40(s0)
 478:	00070513          	mv	a0,a4
 47c:	000780e7          	jalr	a5
 480:	fe843783          	ld	a5,-24(s0)
 484:	0007c783          	lbu	a5,0(a5)
 488:	fc079ce3          	bnez	a5,460 <puts_wo_nl+0x38>
 48c:	fe843703          	ld	a4,-24(s0)
 490:	fd043783          	ld	a5,-48(s0)
 494:	40f707b3          	sub	a5,a4,a5
 498:	0007879b          	sext.w	a5,a5
 49c:	00078513          	mv	a0,a5
 4a0:	02813083          	ld	ra,40(sp)
 4a4:	02013403          	ld	s0,32(sp)
 4a8:	03010113          	addi	sp,sp,48
 4ac:	00008067          	ret

Disassembly of section .text.print_dec_int:

00000000000004b0 <print_dec_int>:
 4b0:	f9010113          	addi	sp,sp,-112
 4b4:	06113423          	sd	ra,104(sp)
 4b8:	06813023          	sd	s0,96(sp)
 4bc:	07010413          	addi	s0,sp,112
 4c0:	faa43423          	sd	a0,-88(s0)
 4c4:	fab43023          	sd	a1,-96(s0)
 4c8:	00060793          	mv	a5,a2
 4cc:	f8d43823          	sd	a3,-112(s0)
 4d0:	f8f40fa3          	sb	a5,-97(s0)
 4d4:	f9f44783          	lbu	a5,-97(s0)
 4d8:	0ff7f793          	zext.b	a5,a5
 4dc:	02078863          	beqz	a5,50c <print_dec_int+0x5c>
 4e0:	fa043703          	ld	a4,-96(s0)
 4e4:	fff00793          	li	a5,-1
 4e8:	03f79793          	slli	a5,a5,0x3f
 4ec:	02f71063          	bne	a4,a5,50c <print_dec_int+0x5c>
 4f0:	00002597          	auipc	a1,0x2
 4f4:	b4058593          	addi	a1,a1,-1216 # 2030 <printf+0x1074>
 4f8:	fa843503          	ld	a0,-88(s0)
 4fc:	00000097          	auipc	ra,0x0
 500:	f2c080e7          	jalr	-212(ra) # 428 <puts_wo_nl>
 504:	00050793          	mv	a5,a0
 508:	2a00006f          	j	7a8 <print_dec_int+0x2f8>
 50c:	f9043783          	ld	a5,-112(s0)
 510:	00c7a783          	lw	a5,12(a5)
 514:	00079a63          	bnez	a5,528 <print_dec_int+0x78>
 518:	fa043783          	ld	a5,-96(s0)
 51c:	00079663          	bnez	a5,528 <print_dec_int+0x78>
 520:	00000793          	li	a5,0
 524:	2840006f          	j	7a8 <print_dec_int+0x2f8>
 528:	fe0407a3          	sb	zero,-17(s0)
 52c:	f9f44783          	lbu	a5,-97(s0)
 530:	0ff7f793          	zext.b	a5,a5
 534:	02078063          	beqz	a5,554 <print_dec_int+0xa4>
 538:	fa043783          	ld	a5,-96(s0)
 53c:	0007dc63          	bgez	a5,554 <print_dec_int+0xa4>
 540:	00100793          	li	a5,1
 544:	fef407a3          	sb	a5,-17(s0)
 548:	fa043783          	ld	a5,-96(s0)
 54c:	40f007b3          	neg	a5,a5
 550:	faf43023          	sd	a5,-96(s0)
 554:	fe042423          	sw	zero,-24(s0)
 558:	f9f44783          	lbu	a5,-97(s0)
 55c:	0ff7f793          	zext.b	a5,a5
 560:	02078863          	beqz	a5,590 <print_dec_int+0xe0>
 564:	fef44783          	lbu	a5,-17(s0)
 568:	0ff7f793          	zext.b	a5,a5
 56c:	00079e63          	bnez	a5,588 <print_dec_int+0xd8>
 570:	f9043783          	ld	a5,-112(s0)
 574:	0057c783          	lbu	a5,5(a5)
 578:	00079863          	bnez	a5,588 <print_dec_int+0xd8>
 57c:	f9043783          	ld	a5,-112(s0)
 580:	0047c783          	lbu	a5,4(a5)
 584:	00078663          	beqz	a5,590 <print_dec_int+0xe0>
 588:	00100793          	li	a5,1
 58c:	0080006f          	j	594 <print_dec_int+0xe4>
 590:	00000793          	li	a5,0
 594:	fcf40ba3          	sb	a5,-41(s0)
 598:	fd744783          	lbu	a5,-41(s0)
 59c:	0017f793          	andi	a5,a5,1
 5a0:	fcf40ba3          	sb	a5,-41(s0)
 5a4:	fa043703          	ld	a4,-96(s0)
 5a8:	00a00793          	li	a5,10
 5ac:	02f777b3          	remu	a5,a4,a5
 5b0:	0ff7f713          	zext.b	a4,a5
 5b4:	fe842783          	lw	a5,-24(s0)
 5b8:	0017869b          	addiw	a3,a5,1
 5bc:	fed42423          	sw	a3,-24(s0)
 5c0:	0307071b          	addiw	a4,a4,48
 5c4:	0ff77713          	zext.b	a4,a4
 5c8:	ff078793          	addi	a5,a5,-16
 5cc:	008787b3          	add	a5,a5,s0
 5d0:	fce78423          	sb	a4,-56(a5)
 5d4:	fa043703          	ld	a4,-96(s0)
 5d8:	00a00793          	li	a5,10
 5dc:	02f757b3          	divu	a5,a4,a5
 5e0:	faf43023          	sd	a5,-96(s0)
 5e4:	fa043783          	ld	a5,-96(s0)
 5e8:	fa079ee3          	bnez	a5,5a4 <print_dec_int+0xf4>
 5ec:	f9043783          	ld	a5,-112(s0)
 5f0:	00c7a783          	lw	a5,12(a5)
 5f4:	00078713          	mv	a4,a5
 5f8:	fff00793          	li	a5,-1
 5fc:	02f71063          	bne	a4,a5,61c <print_dec_int+0x16c>
 600:	f9043783          	ld	a5,-112(s0)
 604:	0037c783          	lbu	a5,3(a5)
 608:	00078a63          	beqz	a5,61c <print_dec_int+0x16c>
 60c:	f9043783          	ld	a5,-112(s0)
 610:	0087a703          	lw	a4,8(a5)
 614:	f9043783          	ld	a5,-112(s0)
 618:	00e7a623          	sw	a4,12(a5)
 61c:	fe042223          	sw	zero,-28(s0)
 620:	f9043783          	ld	a5,-112(s0)
 624:	0087a703          	lw	a4,8(a5)
 628:	fe842783          	lw	a5,-24(s0)
 62c:	fcf42823          	sw	a5,-48(s0)
 630:	f9043783          	ld	a5,-112(s0)
 634:	00c7a783          	lw	a5,12(a5)
 638:	fcf42623          	sw	a5,-52(s0)
 63c:	fd042783          	lw	a5,-48(s0)
 640:	00078593          	mv	a1,a5
 644:	fcc42783          	lw	a5,-52(s0)
 648:	00078613          	mv	a2,a5
 64c:	0006069b          	sext.w	a3,a2
 650:	0005879b          	sext.w	a5,a1
 654:	00f6d463          	bge	a3,a5,65c <print_dec_int+0x1ac>
 658:	00058613          	mv	a2,a1
 65c:	0006079b          	sext.w	a5,a2
 660:	40f707bb          	subw	a5,a4,a5
 664:	0007871b          	sext.w	a4,a5
 668:	fd744783          	lbu	a5,-41(s0)
 66c:	0007879b          	sext.w	a5,a5
 670:	40f707bb          	subw	a5,a4,a5
 674:	fef42023          	sw	a5,-32(s0)
 678:	0280006f          	j	6a0 <print_dec_int+0x1f0>
 67c:	fa843783          	ld	a5,-88(s0)
 680:	02000513          	li	a0,32
 684:	000780e7          	jalr	a5
 688:	fe442783          	lw	a5,-28(s0)
 68c:	0017879b          	addiw	a5,a5,1
 690:	fef42223          	sw	a5,-28(s0)
 694:	fe042783          	lw	a5,-32(s0)
 698:	fff7879b          	addiw	a5,a5,-1
 69c:	fef42023          	sw	a5,-32(s0)
 6a0:	fe042783          	lw	a5,-32(s0)
 6a4:	0007879b          	sext.w	a5,a5
 6a8:	fcf04ae3          	bgtz	a5,67c <print_dec_int+0x1cc>
 6ac:	fd744783          	lbu	a5,-41(s0)
 6b0:	0ff7f793          	zext.b	a5,a5
 6b4:	04078463          	beqz	a5,6fc <print_dec_int+0x24c>
 6b8:	fef44783          	lbu	a5,-17(s0)
 6bc:	0ff7f793          	zext.b	a5,a5
 6c0:	00078663          	beqz	a5,6cc <print_dec_int+0x21c>
 6c4:	02d00793          	li	a5,45
 6c8:	01c0006f          	j	6e4 <print_dec_int+0x234>
 6cc:	f9043783          	ld	a5,-112(s0)
 6d0:	0057c783          	lbu	a5,5(a5)
 6d4:	00078663          	beqz	a5,6e0 <print_dec_int+0x230>
 6d8:	02b00793          	li	a5,43
 6dc:	0080006f          	j	6e4 <print_dec_int+0x234>
 6e0:	02000793          	li	a5,32
 6e4:	fa843703          	ld	a4,-88(s0)
 6e8:	00078513          	mv	a0,a5
 6ec:	000700e7          	jalr	a4
 6f0:	fe442783          	lw	a5,-28(s0)
 6f4:	0017879b          	addiw	a5,a5,1
 6f8:	fef42223          	sw	a5,-28(s0)
 6fc:	fe842783          	lw	a5,-24(s0)
 700:	fcf42e23          	sw	a5,-36(s0)
 704:	0280006f          	j	72c <print_dec_int+0x27c>
 708:	fa843783          	ld	a5,-88(s0)
 70c:	03000513          	li	a0,48
 710:	000780e7          	jalr	a5
 714:	fe442783          	lw	a5,-28(s0)
 718:	0017879b          	addiw	a5,a5,1
 71c:	fef42223          	sw	a5,-28(s0)
 720:	fdc42783          	lw	a5,-36(s0)
 724:	0017879b          	addiw	a5,a5,1
 728:	fcf42e23          	sw	a5,-36(s0)
 72c:	f9043783          	ld	a5,-112(s0)
 730:	00c7a703          	lw	a4,12(a5)
 734:	fd744783          	lbu	a5,-41(s0)
 738:	0007879b          	sext.w	a5,a5
 73c:	40f707bb          	subw	a5,a4,a5
 740:	0007871b          	sext.w	a4,a5
 744:	fdc42783          	lw	a5,-36(s0)
 748:	0007879b          	sext.w	a5,a5
 74c:	fae7cee3          	blt	a5,a4,708 <print_dec_int+0x258>
 750:	fe842783          	lw	a5,-24(s0)
 754:	fff7879b          	addiw	a5,a5,-1
 758:	fcf42c23          	sw	a5,-40(s0)
 75c:	03c0006f          	j	798 <print_dec_int+0x2e8>
 760:	fd842783          	lw	a5,-40(s0)
 764:	ff078793          	addi	a5,a5,-16
 768:	008787b3          	add	a5,a5,s0
 76c:	fc87c783          	lbu	a5,-56(a5)
 770:	0007871b          	sext.w	a4,a5
 774:	fa843783          	ld	a5,-88(s0)
 778:	00070513          	mv	a0,a4
 77c:	000780e7          	jalr	a5
 780:	fe442783          	lw	a5,-28(s0)
 784:	0017879b          	addiw	a5,a5,1
 788:	fef42223          	sw	a5,-28(s0)
 78c:	fd842783          	lw	a5,-40(s0)
 790:	fff7879b          	addiw	a5,a5,-1
 794:	fcf42c23          	sw	a5,-40(s0)
 798:	fd842783          	lw	a5,-40(s0)
 79c:	0007879b          	sext.w	a5,a5
 7a0:	fc07d0e3          	bgez	a5,760 <print_dec_int+0x2b0>
 7a4:	fe442783          	lw	a5,-28(s0)
 7a8:	00078513          	mv	a0,a5
 7ac:	06813083          	ld	ra,104(sp)
 7b0:	06013403          	ld	s0,96(sp)
 7b4:	07010113          	addi	sp,sp,112
 7b8:	00008067          	ret

Disassembly of section .text.vprintfmt:

00000000000007bc <vprintfmt>:
 7bc:	f4010113          	addi	sp,sp,-192
 7c0:	0a113c23          	sd	ra,184(sp)
 7c4:	0a813823          	sd	s0,176(sp)
 7c8:	0c010413          	addi	s0,sp,192
 7cc:	f4a43c23          	sd	a0,-168(s0)
 7d0:	f4b43823          	sd	a1,-176(s0)
 7d4:	f4c43423          	sd	a2,-184(s0)
 7d8:	f8043023          	sd	zero,-128(s0)
 7dc:	f8043423          	sd	zero,-120(s0)
 7e0:	fe042623          	sw	zero,-20(s0)
 7e4:	7b40006f          	j	f98 <vprintfmt+0x7dc>
 7e8:	f8044783          	lbu	a5,-128(s0)
 7ec:	74078663          	beqz	a5,f38 <vprintfmt+0x77c>
 7f0:	f5043783          	ld	a5,-176(s0)
 7f4:	0007c783          	lbu	a5,0(a5)
 7f8:	00078713          	mv	a4,a5
 7fc:	02300793          	li	a5,35
 800:	00f71863          	bne	a4,a5,810 <vprintfmt+0x54>
 804:	00100793          	li	a5,1
 808:	f8f40123          	sb	a5,-126(s0)
 80c:	7800006f          	j	f8c <vprintfmt+0x7d0>
 810:	f5043783          	ld	a5,-176(s0)
 814:	0007c783          	lbu	a5,0(a5)
 818:	00078713          	mv	a4,a5
 81c:	03000793          	li	a5,48
 820:	00f71863          	bne	a4,a5,830 <vprintfmt+0x74>
 824:	00100793          	li	a5,1
 828:	f8f401a3          	sb	a5,-125(s0)
 82c:	7600006f          	j	f8c <vprintfmt+0x7d0>
 830:	f5043783          	ld	a5,-176(s0)
 834:	0007c783          	lbu	a5,0(a5)
 838:	00078713          	mv	a4,a5
 83c:	06c00793          	li	a5,108
 840:	04f70063          	beq	a4,a5,880 <vprintfmt+0xc4>
 844:	f5043783          	ld	a5,-176(s0)
 848:	0007c783          	lbu	a5,0(a5)
 84c:	00078713          	mv	a4,a5
 850:	07a00793          	li	a5,122
 854:	02f70663          	beq	a4,a5,880 <vprintfmt+0xc4>
 858:	f5043783          	ld	a5,-176(s0)
 85c:	0007c783          	lbu	a5,0(a5)
 860:	00078713          	mv	a4,a5
 864:	07400793          	li	a5,116
 868:	00f70c63          	beq	a4,a5,880 <vprintfmt+0xc4>
 86c:	f5043783          	ld	a5,-176(s0)
 870:	0007c783          	lbu	a5,0(a5)
 874:	00078713          	mv	a4,a5
 878:	06a00793          	li	a5,106
 87c:	00f71863          	bne	a4,a5,88c <vprintfmt+0xd0>
 880:	00100793          	li	a5,1
 884:	f8f400a3          	sb	a5,-127(s0)
 888:	7040006f          	j	f8c <vprintfmt+0x7d0>
 88c:	f5043783          	ld	a5,-176(s0)
 890:	0007c783          	lbu	a5,0(a5)
 894:	00078713          	mv	a4,a5
 898:	02b00793          	li	a5,43
 89c:	00f71863          	bne	a4,a5,8ac <vprintfmt+0xf0>
 8a0:	00100793          	li	a5,1
 8a4:	f8f402a3          	sb	a5,-123(s0)
 8a8:	6e40006f          	j	f8c <vprintfmt+0x7d0>
 8ac:	f5043783          	ld	a5,-176(s0)
 8b0:	0007c783          	lbu	a5,0(a5)
 8b4:	00078713          	mv	a4,a5
 8b8:	02000793          	li	a5,32
 8bc:	00f71863          	bne	a4,a5,8cc <vprintfmt+0x110>
 8c0:	00100793          	li	a5,1
 8c4:	f8f40223          	sb	a5,-124(s0)
 8c8:	6c40006f          	j	f8c <vprintfmt+0x7d0>
 8cc:	f5043783          	ld	a5,-176(s0)
 8d0:	0007c783          	lbu	a5,0(a5)
 8d4:	00078713          	mv	a4,a5
 8d8:	02a00793          	li	a5,42
 8dc:	00f71e63          	bne	a4,a5,8f8 <vprintfmt+0x13c>
 8e0:	f4843783          	ld	a5,-184(s0)
 8e4:	00878713          	addi	a4,a5,8
 8e8:	f4e43423          	sd	a4,-184(s0)
 8ec:	0007a783          	lw	a5,0(a5)
 8f0:	f8f42423          	sw	a5,-120(s0)
 8f4:	6980006f          	j	f8c <vprintfmt+0x7d0>
 8f8:	f5043783          	ld	a5,-176(s0)
 8fc:	0007c783          	lbu	a5,0(a5)
 900:	00078713          	mv	a4,a5
 904:	03000793          	li	a5,48
 908:	04e7f863          	bgeu	a5,a4,958 <vprintfmt+0x19c>
 90c:	f5043783          	ld	a5,-176(s0)
 910:	0007c783          	lbu	a5,0(a5)
 914:	00078713          	mv	a4,a5
 918:	03900793          	li	a5,57
 91c:	02e7ee63          	bltu	a5,a4,958 <vprintfmt+0x19c>
 920:	f5043783          	ld	a5,-176(s0)
 924:	f5040713          	addi	a4,s0,-176
 928:	00a00613          	li	a2,10
 92c:	00070593          	mv	a1,a4
 930:	00078513          	mv	a0,a5
 934:	00000097          	auipc	ra,0x0
 938:	884080e7          	jalr	-1916(ra) # 1b8 <strtol>
 93c:	00050793          	mv	a5,a0
 940:	0007879b          	sext.w	a5,a5
 944:	f8f42423          	sw	a5,-120(s0)
 948:	f5043783          	ld	a5,-176(s0)
 94c:	fff78793          	addi	a5,a5,-1
 950:	f4f43823          	sd	a5,-176(s0)
 954:	6380006f          	j	f8c <vprintfmt+0x7d0>
 958:	f5043783          	ld	a5,-176(s0)
 95c:	0007c783          	lbu	a5,0(a5)
 960:	00078713          	mv	a4,a5
 964:	02e00793          	li	a5,46
 968:	06f71a63          	bne	a4,a5,9dc <vprintfmt+0x220>
 96c:	f5043783          	ld	a5,-176(s0)
 970:	00178793          	addi	a5,a5,1
 974:	f4f43823          	sd	a5,-176(s0)
 978:	f5043783          	ld	a5,-176(s0)
 97c:	0007c783          	lbu	a5,0(a5)
 980:	00078713          	mv	a4,a5
 984:	02a00793          	li	a5,42
 988:	00f71e63          	bne	a4,a5,9a4 <vprintfmt+0x1e8>
 98c:	f4843783          	ld	a5,-184(s0)
 990:	00878713          	addi	a4,a5,8
 994:	f4e43423          	sd	a4,-184(s0)
 998:	0007a783          	lw	a5,0(a5)
 99c:	f8f42623          	sw	a5,-116(s0)
 9a0:	5ec0006f          	j	f8c <vprintfmt+0x7d0>
 9a4:	f5043783          	ld	a5,-176(s0)
 9a8:	f5040713          	addi	a4,s0,-176
 9ac:	00a00613          	li	a2,10
 9b0:	00070593          	mv	a1,a4
 9b4:	00078513          	mv	a0,a5
 9b8:	00000097          	auipc	ra,0x0
 9bc:	800080e7          	jalr	-2048(ra) # 1b8 <strtol>
 9c0:	00050793          	mv	a5,a0
 9c4:	0007879b          	sext.w	a5,a5
 9c8:	f8f42623          	sw	a5,-116(s0)
 9cc:	f5043783          	ld	a5,-176(s0)
 9d0:	fff78793          	addi	a5,a5,-1
 9d4:	f4f43823          	sd	a5,-176(s0)
 9d8:	5b40006f          	j	f8c <vprintfmt+0x7d0>
 9dc:	f5043783          	ld	a5,-176(s0)
 9e0:	0007c783          	lbu	a5,0(a5)
 9e4:	00078713          	mv	a4,a5
 9e8:	07800793          	li	a5,120
 9ec:	02f70663          	beq	a4,a5,a18 <vprintfmt+0x25c>
 9f0:	f5043783          	ld	a5,-176(s0)
 9f4:	0007c783          	lbu	a5,0(a5)
 9f8:	00078713          	mv	a4,a5
 9fc:	05800793          	li	a5,88
 a00:	00f70c63          	beq	a4,a5,a18 <vprintfmt+0x25c>
 a04:	f5043783          	ld	a5,-176(s0)
 a08:	0007c783          	lbu	a5,0(a5)
 a0c:	00078713          	mv	a4,a5
 a10:	07000793          	li	a5,112
 a14:	30f71263          	bne	a4,a5,d18 <vprintfmt+0x55c>
 a18:	f5043783          	ld	a5,-176(s0)
 a1c:	0007c783          	lbu	a5,0(a5)
 a20:	00078713          	mv	a4,a5
 a24:	07000793          	li	a5,112
 a28:	00f70663          	beq	a4,a5,a34 <vprintfmt+0x278>
 a2c:	f8144783          	lbu	a5,-127(s0)
 a30:	00078663          	beqz	a5,a3c <vprintfmt+0x280>
 a34:	00100793          	li	a5,1
 a38:	0080006f          	j	a40 <vprintfmt+0x284>
 a3c:	00000793          	li	a5,0
 a40:	faf403a3          	sb	a5,-89(s0)
 a44:	fa744783          	lbu	a5,-89(s0)
 a48:	0017f793          	andi	a5,a5,1
 a4c:	faf403a3          	sb	a5,-89(s0)
 a50:	fa744783          	lbu	a5,-89(s0)
 a54:	0ff7f793          	zext.b	a5,a5
 a58:	00078c63          	beqz	a5,a70 <vprintfmt+0x2b4>
 a5c:	f4843783          	ld	a5,-184(s0)
 a60:	00878713          	addi	a4,a5,8
 a64:	f4e43423          	sd	a4,-184(s0)
 a68:	0007b783          	ld	a5,0(a5)
 a6c:	01c0006f          	j	a88 <vprintfmt+0x2cc>
 a70:	f4843783          	ld	a5,-184(s0)
 a74:	00878713          	addi	a4,a5,8
 a78:	f4e43423          	sd	a4,-184(s0)
 a7c:	0007a783          	lw	a5,0(a5)
 a80:	02079793          	slli	a5,a5,0x20
 a84:	0207d793          	srli	a5,a5,0x20
 a88:	fef43023          	sd	a5,-32(s0)
 a8c:	f8c42783          	lw	a5,-116(s0)
 a90:	02079463          	bnez	a5,ab8 <vprintfmt+0x2fc>
 a94:	fe043783          	ld	a5,-32(s0)
 a98:	02079063          	bnez	a5,ab8 <vprintfmt+0x2fc>
 a9c:	f5043783          	ld	a5,-176(s0)
 aa0:	0007c783          	lbu	a5,0(a5)
 aa4:	00078713          	mv	a4,a5
 aa8:	07000793          	li	a5,112
 aac:	00f70663          	beq	a4,a5,ab8 <vprintfmt+0x2fc>
 ab0:	f8040023          	sb	zero,-128(s0)
 ab4:	4d80006f          	j	f8c <vprintfmt+0x7d0>
 ab8:	f5043783          	ld	a5,-176(s0)
 abc:	0007c783          	lbu	a5,0(a5)
 ac0:	00078713          	mv	a4,a5
 ac4:	07000793          	li	a5,112
 ac8:	00f70a63          	beq	a4,a5,adc <vprintfmt+0x320>
 acc:	f8244783          	lbu	a5,-126(s0)
 ad0:	00078a63          	beqz	a5,ae4 <vprintfmt+0x328>
 ad4:	fe043783          	ld	a5,-32(s0)
 ad8:	00078663          	beqz	a5,ae4 <vprintfmt+0x328>
 adc:	00100793          	li	a5,1
 ae0:	0080006f          	j	ae8 <vprintfmt+0x32c>
 ae4:	00000793          	li	a5,0
 ae8:	faf40323          	sb	a5,-90(s0)
 aec:	fa644783          	lbu	a5,-90(s0)
 af0:	0017f793          	andi	a5,a5,1
 af4:	faf40323          	sb	a5,-90(s0)
 af8:	fc042e23          	sw	zero,-36(s0)
 afc:	f5043783          	ld	a5,-176(s0)
 b00:	0007c783          	lbu	a5,0(a5)
 b04:	00078713          	mv	a4,a5
 b08:	05800793          	li	a5,88
 b0c:	00f71863          	bne	a4,a5,b1c <vprintfmt+0x360>
 b10:	00001797          	auipc	a5,0x1
 b14:	53878793          	addi	a5,a5,1336 # 2048 <upperxdigits.1>
 b18:	00c0006f          	j	b24 <vprintfmt+0x368>
 b1c:	00001797          	auipc	a5,0x1
 b20:	54478793          	addi	a5,a5,1348 # 2060 <lowerxdigits.0>
 b24:	f8f43c23          	sd	a5,-104(s0)
 b28:	fe043783          	ld	a5,-32(s0)
 b2c:	00f7f793          	andi	a5,a5,15
 b30:	f9843703          	ld	a4,-104(s0)
 b34:	00f70733          	add	a4,a4,a5
 b38:	fdc42783          	lw	a5,-36(s0)
 b3c:	0017869b          	addiw	a3,a5,1
 b40:	fcd42e23          	sw	a3,-36(s0)
 b44:	00074703          	lbu	a4,0(a4)
 b48:	ff078793          	addi	a5,a5,-16
 b4c:	008787b3          	add	a5,a5,s0
 b50:	f8e78023          	sb	a4,-128(a5)
 b54:	fe043783          	ld	a5,-32(s0)
 b58:	0047d793          	srli	a5,a5,0x4
 b5c:	fef43023          	sd	a5,-32(s0)
 b60:	fe043783          	ld	a5,-32(s0)
 b64:	fc0792e3          	bnez	a5,b28 <vprintfmt+0x36c>
 b68:	f8c42783          	lw	a5,-116(s0)
 b6c:	00078713          	mv	a4,a5
 b70:	fff00793          	li	a5,-1
 b74:	02f71663          	bne	a4,a5,ba0 <vprintfmt+0x3e4>
 b78:	f8344783          	lbu	a5,-125(s0)
 b7c:	02078263          	beqz	a5,ba0 <vprintfmt+0x3e4>
 b80:	f8842703          	lw	a4,-120(s0)
 b84:	fa644783          	lbu	a5,-90(s0)
 b88:	0007879b          	sext.w	a5,a5
 b8c:	0017979b          	slliw	a5,a5,0x1
 b90:	0007879b          	sext.w	a5,a5
 b94:	40f707bb          	subw	a5,a4,a5
 b98:	0007879b          	sext.w	a5,a5
 b9c:	f8f42623          	sw	a5,-116(s0)
 ba0:	f8842703          	lw	a4,-120(s0)
 ba4:	fa644783          	lbu	a5,-90(s0)
 ba8:	0007879b          	sext.w	a5,a5
 bac:	0017979b          	slliw	a5,a5,0x1
 bb0:	0007879b          	sext.w	a5,a5
 bb4:	40f707bb          	subw	a5,a4,a5
 bb8:	0007871b          	sext.w	a4,a5
 bbc:	fdc42783          	lw	a5,-36(s0)
 bc0:	f8f42a23          	sw	a5,-108(s0)
 bc4:	f8c42783          	lw	a5,-116(s0)
 bc8:	f8f42823          	sw	a5,-112(s0)
 bcc:	f9442783          	lw	a5,-108(s0)
 bd0:	00078593          	mv	a1,a5
 bd4:	f9042783          	lw	a5,-112(s0)
 bd8:	00078613          	mv	a2,a5
 bdc:	0006069b          	sext.w	a3,a2
 be0:	0005879b          	sext.w	a5,a1
 be4:	00f6d463          	bge	a3,a5,bec <vprintfmt+0x430>
 be8:	00058613          	mv	a2,a1
 bec:	0006079b          	sext.w	a5,a2
 bf0:	40f707bb          	subw	a5,a4,a5
 bf4:	fcf42c23          	sw	a5,-40(s0)
 bf8:	0280006f          	j	c20 <vprintfmt+0x464>
 bfc:	f5843783          	ld	a5,-168(s0)
 c00:	02000513          	li	a0,32
 c04:	000780e7          	jalr	a5
 c08:	fec42783          	lw	a5,-20(s0)
 c0c:	0017879b          	addiw	a5,a5,1
 c10:	fef42623          	sw	a5,-20(s0)
 c14:	fd842783          	lw	a5,-40(s0)
 c18:	fff7879b          	addiw	a5,a5,-1
 c1c:	fcf42c23          	sw	a5,-40(s0)
 c20:	fd842783          	lw	a5,-40(s0)
 c24:	0007879b          	sext.w	a5,a5
 c28:	fcf04ae3          	bgtz	a5,bfc <vprintfmt+0x440>
 c2c:	fa644783          	lbu	a5,-90(s0)
 c30:	0ff7f793          	zext.b	a5,a5
 c34:	04078463          	beqz	a5,c7c <vprintfmt+0x4c0>
 c38:	f5843783          	ld	a5,-168(s0)
 c3c:	03000513          	li	a0,48
 c40:	000780e7          	jalr	a5
 c44:	f5043783          	ld	a5,-176(s0)
 c48:	0007c783          	lbu	a5,0(a5)
 c4c:	00078713          	mv	a4,a5
 c50:	05800793          	li	a5,88
 c54:	00f71663          	bne	a4,a5,c60 <vprintfmt+0x4a4>
 c58:	05800793          	li	a5,88
 c5c:	0080006f          	j	c64 <vprintfmt+0x4a8>
 c60:	07800793          	li	a5,120
 c64:	f5843703          	ld	a4,-168(s0)
 c68:	00078513          	mv	a0,a5
 c6c:	000700e7          	jalr	a4
 c70:	fec42783          	lw	a5,-20(s0)
 c74:	0027879b          	addiw	a5,a5,2
 c78:	fef42623          	sw	a5,-20(s0)
 c7c:	fdc42783          	lw	a5,-36(s0)
 c80:	fcf42a23          	sw	a5,-44(s0)
 c84:	0280006f          	j	cac <vprintfmt+0x4f0>
 c88:	f5843783          	ld	a5,-168(s0)
 c8c:	03000513          	li	a0,48
 c90:	000780e7          	jalr	a5
 c94:	fec42783          	lw	a5,-20(s0)
 c98:	0017879b          	addiw	a5,a5,1
 c9c:	fef42623          	sw	a5,-20(s0)
 ca0:	fd442783          	lw	a5,-44(s0)
 ca4:	0017879b          	addiw	a5,a5,1
 ca8:	fcf42a23          	sw	a5,-44(s0)
 cac:	f8c42703          	lw	a4,-116(s0)
 cb0:	fd442783          	lw	a5,-44(s0)
 cb4:	0007879b          	sext.w	a5,a5
 cb8:	fce7c8e3          	blt	a5,a4,c88 <vprintfmt+0x4cc>
 cbc:	fdc42783          	lw	a5,-36(s0)
 cc0:	fff7879b          	addiw	a5,a5,-1
 cc4:	fcf42823          	sw	a5,-48(s0)
 cc8:	03c0006f          	j	d04 <vprintfmt+0x548>
 ccc:	fd042783          	lw	a5,-48(s0)
 cd0:	ff078793          	addi	a5,a5,-16
 cd4:	008787b3          	add	a5,a5,s0
 cd8:	f807c783          	lbu	a5,-128(a5)
 cdc:	0007871b          	sext.w	a4,a5
 ce0:	f5843783          	ld	a5,-168(s0)
 ce4:	00070513          	mv	a0,a4
 ce8:	000780e7          	jalr	a5
 cec:	fec42783          	lw	a5,-20(s0)
 cf0:	0017879b          	addiw	a5,a5,1
 cf4:	fef42623          	sw	a5,-20(s0)
 cf8:	fd042783          	lw	a5,-48(s0)
 cfc:	fff7879b          	addiw	a5,a5,-1
 d00:	fcf42823          	sw	a5,-48(s0)
 d04:	fd042783          	lw	a5,-48(s0)
 d08:	0007879b          	sext.w	a5,a5
 d0c:	fc07d0e3          	bgez	a5,ccc <vprintfmt+0x510>
 d10:	f8040023          	sb	zero,-128(s0)
 d14:	2780006f          	j	f8c <vprintfmt+0x7d0>
 d18:	f5043783          	ld	a5,-176(s0)
 d1c:	0007c783          	lbu	a5,0(a5)
 d20:	00078713          	mv	a4,a5
 d24:	06400793          	li	a5,100
 d28:	02f70663          	beq	a4,a5,d54 <vprintfmt+0x598>
 d2c:	f5043783          	ld	a5,-176(s0)
 d30:	0007c783          	lbu	a5,0(a5)
 d34:	00078713          	mv	a4,a5
 d38:	06900793          	li	a5,105
 d3c:	00f70c63          	beq	a4,a5,d54 <vprintfmt+0x598>
 d40:	f5043783          	ld	a5,-176(s0)
 d44:	0007c783          	lbu	a5,0(a5)
 d48:	00078713          	mv	a4,a5
 d4c:	07500793          	li	a5,117
 d50:	08f71263          	bne	a4,a5,dd4 <vprintfmt+0x618>
 d54:	f8144783          	lbu	a5,-127(s0)
 d58:	00078c63          	beqz	a5,d70 <vprintfmt+0x5b4>
 d5c:	f4843783          	ld	a5,-184(s0)
 d60:	00878713          	addi	a4,a5,8
 d64:	f4e43423          	sd	a4,-184(s0)
 d68:	0007b783          	ld	a5,0(a5)
 d6c:	0140006f          	j	d80 <vprintfmt+0x5c4>
 d70:	f4843783          	ld	a5,-184(s0)
 d74:	00878713          	addi	a4,a5,8
 d78:	f4e43423          	sd	a4,-184(s0)
 d7c:	0007a783          	lw	a5,0(a5)
 d80:	faf43423          	sd	a5,-88(s0)
 d84:	fa843583          	ld	a1,-88(s0)
 d88:	f5043783          	ld	a5,-176(s0)
 d8c:	0007c783          	lbu	a5,0(a5)
 d90:	0007871b          	sext.w	a4,a5
 d94:	07500793          	li	a5,117
 d98:	40f707b3          	sub	a5,a4,a5
 d9c:	00f037b3          	snez	a5,a5
 da0:	0ff7f793          	zext.b	a5,a5
 da4:	f8040713          	addi	a4,s0,-128
 da8:	00070693          	mv	a3,a4
 dac:	00078613          	mv	a2,a5
 db0:	f5843503          	ld	a0,-168(s0)
 db4:	fffff097          	auipc	ra,0xfffff
 db8:	6fc080e7          	jalr	1788(ra) # 4b0 <print_dec_int>
 dbc:	00050793          	mv	a5,a0
 dc0:	fec42703          	lw	a4,-20(s0)
 dc4:	00f707bb          	addw	a5,a4,a5
 dc8:	fef42623          	sw	a5,-20(s0)
 dcc:	f8040023          	sb	zero,-128(s0)
 dd0:	1bc0006f          	j	f8c <vprintfmt+0x7d0>
 dd4:	f5043783          	ld	a5,-176(s0)
 dd8:	0007c783          	lbu	a5,0(a5)
 ddc:	00078713          	mv	a4,a5
 de0:	06e00793          	li	a5,110
 de4:	04f71c63          	bne	a4,a5,e3c <vprintfmt+0x680>
 de8:	f8144783          	lbu	a5,-127(s0)
 dec:	02078463          	beqz	a5,e14 <vprintfmt+0x658>
 df0:	f4843783          	ld	a5,-184(s0)
 df4:	00878713          	addi	a4,a5,8
 df8:	f4e43423          	sd	a4,-184(s0)
 dfc:	0007b783          	ld	a5,0(a5)
 e00:	faf43823          	sd	a5,-80(s0)
 e04:	fec42703          	lw	a4,-20(s0)
 e08:	fb043783          	ld	a5,-80(s0)
 e0c:	00e7b023          	sd	a4,0(a5)
 e10:	0240006f          	j	e34 <vprintfmt+0x678>
 e14:	f4843783          	ld	a5,-184(s0)
 e18:	00878713          	addi	a4,a5,8
 e1c:	f4e43423          	sd	a4,-184(s0)
 e20:	0007b783          	ld	a5,0(a5)
 e24:	faf43c23          	sd	a5,-72(s0)
 e28:	fb843783          	ld	a5,-72(s0)
 e2c:	fec42703          	lw	a4,-20(s0)
 e30:	00e7a023          	sw	a4,0(a5)
 e34:	f8040023          	sb	zero,-128(s0)
 e38:	1540006f          	j	f8c <vprintfmt+0x7d0>
 e3c:	f5043783          	ld	a5,-176(s0)
 e40:	0007c783          	lbu	a5,0(a5)
 e44:	00078713          	mv	a4,a5
 e48:	07300793          	li	a5,115
 e4c:	04f71063          	bne	a4,a5,e8c <vprintfmt+0x6d0>
 e50:	f4843783          	ld	a5,-184(s0)
 e54:	00878713          	addi	a4,a5,8
 e58:	f4e43423          	sd	a4,-184(s0)
 e5c:	0007b783          	ld	a5,0(a5)
 e60:	fcf43023          	sd	a5,-64(s0)
 e64:	fc043583          	ld	a1,-64(s0)
 e68:	f5843503          	ld	a0,-168(s0)
 e6c:	fffff097          	auipc	ra,0xfffff
 e70:	5bc080e7          	jalr	1468(ra) # 428 <puts_wo_nl>
 e74:	00050793          	mv	a5,a0
 e78:	fec42703          	lw	a4,-20(s0)
 e7c:	00f707bb          	addw	a5,a4,a5
 e80:	fef42623          	sw	a5,-20(s0)
 e84:	f8040023          	sb	zero,-128(s0)
 e88:	1040006f          	j	f8c <vprintfmt+0x7d0>
 e8c:	f5043783          	ld	a5,-176(s0)
 e90:	0007c783          	lbu	a5,0(a5)
 e94:	00078713          	mv	a4,a5
 e98:	06300793          	li	a5,99
 e9c:	02f71e63          	bne	a4,a5,ed8 <vprintfmt+0x71c>
 ea0:	f4843783          	ld	a5,-184(s0)
 ea4:	00878713          	addi	a4,a5,8
 ea8:	f4e43423          	sd	a4,-184(s0)
 eac:	0007a783          	lw	a5,0(a5)
 eb0:	fcf42623          	sw	a5,-52(s0)
 eb4:	fcc42703          	lw	a4,-52(s0)
 eb8:	f5843783          	ld	a5,-168(s0)
 ebc:	00070513          	mv	a0,a4
 ec0:	000780e7          	jalr	a5
 ec4:	fec42783          	lw	a5,-20(s0)
 ec8:	0017879b          	addiw	a5,a5,1
 ecc:	fef42623          	sw	a5,-20(s0)
 ed0:	f8040023          	sb	zero,-128(s0)
 ed4:	0b80006f          	j	f8c <vprintfmt+0x7d0>
 ed8:	f5043783          	ld	a5,-176(s0)
 edc:	0007c783          	lbu	a5,0(a5)
 ee0:	00078713          	mv	a4,a5
 ee4:	02500793          	li	a5,37
 ee8:	02f71263          	bne	a4,a5,f0c <vprintfmt+0x750>
 eec:	f5843783          	ld	a5,-168(s0)
 ef0:	02500513          	li	a0,37
 ef4:	000780e7          	jalr	a5
 ef8:	fec42783          	lw	a5,-20(s0)
 efc:	0017879b          	addiw	a5,a5,1
 f00:	fef42623          	sw	a5,-20(s0)
 f04:	f8040023          	sb	zero,-128(s0)
 f08:	0840006f          	j	f8c <vprintfmt+0x7d0>
 f0c:	f5043783          	ld	a5,-176(s0)
 f10:	0007c783          	lbu	a5,0(a5)
 f14:	0007871b          	sext.w	a4,a5
 f18:	f5843783          	ld	a5,-168(s0)
 f1c:	00070513          	mv	a0,a4
 f20:	000780e7          	jalr	a5
 f24:	fec42783          	lw	a5,-20(s0)
 f28:	0017879b          	addiw	a5,a5,1
 f2c:	fef42623          	sw	a5,-20(s0)
 f30:	f8040023          	sb	zero,-128(s0)
 f34:	0580006f          	j	f8c <vprintfmt+0x7d0>
 f38:	f5043783          	ld	a5,-176(s0)
 f3c:	0007c783          	lbu	a5,0(a5)
 f40:	00078713          	mv	a4,a5
 f44:	02500793          	li	a5,37
 f48:	02f71063          	bne	a4,a5,f68 <vprintfmt+0x7ac>
 f4c:	f8043023          	sd	zero,-128(s0)
 f50:	f8043423          	sd	zero,-120(s0)
 f54:	00100793          	li	a5,1
 f58:	f8f40023          	sb	a5,-128(s0)
 f5c:	fff00793          	li	a5,-1
 f60:	f8f42623          	sw	a5,-116(s0)
 f64:	0280006f          	j	f8c <vprintfmt+0x7d0>
 f68:	f5043783          	ld	a5,-176(s0)
 f6c:	0007c783          	lbu	a5,0(a5)
 f70:	0007871b          	sext.w	a4,a5
 f74:	f5843783          	ld	a5,-168(s0)
 f78:	00070513          	mv	a0,a4
 f7c:	000780e7          	jalr	a5
 f80:	fec42783          	lw	a5,-20(s0)
 f84:	0017879b          	addiw	a5,a5,1
 f88:	fef42623          	sw	a5,-20(s0)
 f8c:	f5043783          	ld	a5,-176(s0)
 f90:	00178793          	addi	a5,a5,1
 f94:	f4f43823          	sd	a5,-176(s0)
 f98:	f5043783          	ld	a5,-176(s0)
 f9c:	0007c783          	lbu	a5,0(a5)
 fa0:	840794e3          	bnez	a5,7e8 <vprintfmt+0x2c>
 fa4:	fec42783          	lw	a5,-20(s0)
 fa8:	00078513          	mv	a0,a5
 fac:	0b813083          	ld	ra,184(sp)
 fb0:	0b013403          	ld	s0,176(sp)
 fb4:	0c010113          	addi	sp,sp,192
 fb8:	00008067          	ret

Disassembly of section .text.printf:

0000000000000fbc <printf>:
     fbc:	f8010113          	addi	sp,sp,-128
     fc0:	02113c23          	sd	ra,56(sp)
     fc4:	02813823          	sd	s0,48(sp)
     fc8:	04010413          	addi	s0,sp,64
     fcc:	fca43423          	sd	a0,-56(s0)
     fd0:	00b43423          	sd	a1,8(s0)
     fd4:	00c43823          	sd	a2,16(s0)
     fd8:	00d43c23          	sd	a3,24(s0)
     fdc:	02e43023          	sd	a4,32(s0)
     fe0:	02f43423          	sd	a5,40(s0)
     fe4:	03043823          	sd	a6,48(s0)
     fe8:	03143c23          	sd	a7,56(s0)
     fec:	fe042623          	sw	zero,-20(s0)
     ff0:	04040793          	addi	a5,s0,64
     ff4:	fcf43023          	sd	a5,-64(s0)
     ff8:	fc043783          	ld	a5,-64(s0)
     ffc:	fc878793          	addi	a5,a5,-56
    1000:	fcf43823          	sd	a5,-48(s0)
    1004:	fd043783          	ld	a5,-48(s0)
    1008:	00078613          	mv	a2,a5
    100c:	fc843583          	ld	a1,-56(s0)
    1010:	fffff517          	auipc	a0,0xfffff
    1014:	0e050513          	addi	a0,a0,224 # f0 <putc>
    1018:	fffff097          	auipc	ra,0xfffff
    101c:	7a4080e7          	jalr	1956(ra) # 7bc <vprintfmt>
    1020:	00050793          	mv	a5,a0
    1024:	fef42623          	sw	a5,-20(s0)
    1028:	00100793          	li	a5,1
    102c:	fef43023          	sd	a5,-32(s0)
    1030:	00003797          	auipc	a5,0x3
    1034:	fd878793          	addi	a5,a5,-40 # 4008 <tail>
    1038:	0007a783          	lw	a5,0(a5)
    103c:	0017871b          	addiw	a4,a5,1
    1040:	0007069b          	sext.w	a3,a4
    1044:	00003717          	auipc	a4,0x3
    1048:	fc470713          	addi	a4,a4,-60 # 4008 <tail>
    104c:	00d72023          	sw	a3,0(a4)
    1050:	00003717          	auipc	a4,0x3
    1054:	fc070713          	addi	a4,a4,-64 # 4010 <buffer>
    1058:	00f707b3          	add	a5,a4,a5
    105c:	00078023          	sb	zero,0(a5)
    1060:	00003797          	auipc	a5,0x3
    1064:	fa878793          	addi	a5,a5,-88 # 4008 <tail>
    1068:	0007a603          	lw	a2,0(a5)
    106c:	fe043703          	ld	a4,-32(s0)
    1070:	00003697          	auipc	a3,0x3
    1074:	fa068693          	addi	a3,a3,-96 # 4010 <buffer>
    1078:	fd843783          	ld	a5,-40(s0)
    107c:	04000893          	li	a7,64
    1080:	00070513          	mv	a0,a4
    1084:	00068593          	mv	a1,a3
    1088:	00060613          	mv	a2,a2
    108c:	00000073          	ecall
    1090:	00050793          	mv	a5,a0
    1094:	fcf43c23          	sd	a5,-40(s0)
    1098:	00003797          	auipc	a5,0x3
    109c:	f7078793          	addi	a5,a5,-144 # 4008 <tail>
    10a0:	0007a023          	sw	zero,0(a5)
    10a4:	fec42783          	lw	a5,-20(s0)
    10a8:	00078513          	mv	a0,a5
    10ac:	03813083          	ld	ra,56(sp)
    10b0:	03013403          	ld	s0,48(sp)
    10b4:	08010113          	addi	sp,sp,128
    10b8:	00008067          	ret

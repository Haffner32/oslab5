
uapp:     file format elf64-littleriscv


Disassembly of section .text:

00000000000100e8 <_start>:
   100e8:	08c0006f          	j	10174 <main>

00000000000100ec <getpid>:
   100ec:	fe010113          	addi	sp,sp,-32
   100f0:	00813c23          	sd	s0,24(sp)
   100f4:	02010413          	addi	s0,sp,32
   100f8:	fe843783          	ld	a5,-24(s0)
   100fc:	0ac00893          	li	a7,172
   10100:	00000073          	ecall
   10104:	00050793          	mv	a5,a0
   10108:	fef43423          	sd	a5,-24(s0)
   1010c:	fe843783          	ld	a5,-24(s0)
   10110:	00078513          	mv	a0,a5
   10114:	01813403          	ld	s0,24(sp)
   10118:	02010113          	addi	sp,sp,32
   1011c:	00008067          	ret

0000000000010120 <wait>:
   10120:	fd010113          	addi	sp,sp,-48
   10124:	02813423          	sd	s0,40(sp)
   10128:	03010413          	addi	s0,sp,48
   1012c:	00050793          	mv	a5,a0
   10130:	fcf42e23          	sw	a5,-36(s0)
   10134:	fe042623          	sw	zero,-20(s0)
   10138:	0100006f          	j	10148 <wait+0x28>
   1013c:	fec42783          	lw	a5,-20(s0)
   10140:	0017879b          	addiw	a5,a5,1
   10144:	fef42623          	sw	a5,-20(s0)
   10148:	fec42783          	lw	a5,-20(s0)
   1014c:	00078713          	mv	a4,a5
   10150:	fdc42783          	lw	a5,-36(s0)
   10154:	0007071b          	sext.w	a4,a4
   10158:	0007879b          	sext.w	a5,a5
   1015c:	fef760e3          	bltu	a4,a5,1013c <wait+0x1c>
   10160:	00000013          	nop
   10164:	00000013          	nop
   10168:	02813403          	ld	s0,40(sp)
   1016c:	03010113          	addi	sp,sp,48
   10170:	00008067          	ret

0000000000010174 <main>:
   10174:	ff010113          	addi	sp,sp,-16
   10178:	00113423          	sd	ra,8(sp)
   1017c:	00813023          	sd	s0,0(sp)
   10180:	01010413          	addi	s0,sp,16
   10184:	00000097          	auipc	ra,0x0
   10188:	f68080e7          	jalr	-152(ra) # 100ec <getpid>
   1018c:	00050593          	mv	a1,a0
   10190:	00003797          	auipc	a5,0x3
   10194:	e7078793          	addi	a5,a5,-400 # 13000 <global_increment>
   10198:	0007b783          	ld	a5,0(a5)
   1019c:	00178693          	addi	a3,a5,1
   101a0:	00003717          	auipc	a4,0x3
   101a4:	e6070713          	addi	a4,a4,-416 # 13000 <global_increment>
   101a8:	00d73023          	sd	a3,0(a4)
   101ac:	00078613          	mv	a2,a5
   101b0:	00001517          	auipc	a0,0x1
   101b4:	ff850513          	addi	a0,a0,-8 # 111a8 <printf+0x104>
   101b8:	00001097          	auipc	ra,0x1
   101bc:	eec080e7          	jalr	-276(ra) # 110a4 <printf>
   101c0:	500007b7          	lui	a5,0x50000
   101c4:	fff78513          	addi	a0,a5,-1 # 4fffffff <__BSS_END__+0x4ffecc07>
   101c8:	00000097          	auipc	ra,0x0
   101cc:	f58080e7          	jalr	-168(ra) # 10120 <wait>
   101d0:	00000013          	nop
   101d4:	fb1ff06f          	j	10184 <main+0x10>

00000000000101d8 <putc>:
   101d8:	fe010113          	addi	sp,sp,-32
   101dc:	00813c23          	sd	s0,24(sp)
   101e0:	02010413          	addi	s0,sp,32
   101e4:	00050793          	mv	a5,a0
   101e8:	fef42623          	sw	a5,-20(s0)
   101ec:	00003797          	auipc	a5,0x3
   101f0:	e1c78793          	addi	a5,a5,-484 # 13008 <tail>
   101f4:	0007a783          	lw	a5,0(a5)
   101f8:	0017871b          	addiw	a4,a5,1
   101fc:	0007069b          	sext.w	a3,a4
   10200:	00003717          	auipc	a4,0x3
   10204:	e0870713          	addi	a4,a4,-504 # 13008 <tail>
   10208:	00d72023          	sw	a3,0(a4)
   1020c:	fec42703          	lw	a4,-20(s0)
   10210:	0ff77713          	zext.b	a4,a4
   10214:	00003697          	auipc	a3,0x3
   10218:	dfc68693          	addi	a3,a3,-516 # 13010 <buffer>
   1021c:	00f687b3          	add	a5,a3,a5
   10220:	00e78023          	sb	a4,0(a5)
   10224:	fec42783          	lw	a5,-20(s0)
   10228:	0ff7f793          	zext.b	a5,a5
   1022c:	0007879b          	sext.w	a5,a5
   10230:	00078513          	mv	a0,a5
   10234:	01813403          	ld	s0,24(sp)
   10238:	02010113          	addi	sp,sp,32
   1023c:	00008067          	ret

0000000000010240 <isspace>:
   10240:	fe010113          	addi	sp,sp,-32
   10244:	00813c23          	sd	s0,24(sp)
   10248:	02010413          	addi	s0,sp,32
   1024c:	00050793          	mv	a5,a0
   10250:	fef42623          	sw	a5,-20(s0)
   10254:	fec42783          	lw	a5,-20(s0)
   10258:	0007871b          	sext.w	a4,a5
   1025c:	02000793          	li	a5,32
   10260:	02f70263          	beq	a4,a5,10284 <isspace+0x44>
   10264:	fec42783          	lw	a5,-20(s0)
   10268:	0007871b          	sext.w	a4,a5
   1026c:	00800793          	li	a5,8
   10270:	00e7de63          	bge	a5,a4,1028c <isspace+0x4c>
   10274:	fec42783          	lw	a5,-20(s0)
   10278:	0007871b          	sext.w	a4,a5
   1027c:	00d00793          	li	a5,13
   10280:	00e7c663          	blt	a5,a4,1028c <isspace+0x4c>
   10284:	00100793          	li	a5,1
   10288:	0080006f          	j	10290 <isspace+0x50>
   1028c:	00000793          	li	a5,0
   10290:	00078513          	mv	a0,a5
   10294:	01813403          	ld	s0,24(sp)
   10298:	02010113          	addi	sp,sp,32
   1029c:	00008067          	ret

00000000000102a0 <strtol>:
   102a0:	fb010113          	addi	sp,sp,-80
   102a4:	04113423          	sd	ra,72(sp)
   102a8:	04813023          	sd	s0,64(sp)
   102ac:	05010413          	addi	s0,sp,80
   102b0:	fca43423          	sd	a0,-56(s0)
   102b4:	fcb43023          	sd	a1,-64(s0)
   102b8:	00060793          	mv	a5,a2
   102bc:	faf42e23          	sw	a5,-68(s0)
   102c0:	fe043423          	sd	zero,-24(s0)
   102c4:	fe0403a3          	sb	zero,-25(s0)
   102c8:	fc843783          	ld	a5,-56(s0)
   102cc:	fcf43c23          	sd	a5,-40(s0)
   102d0:	0100006f          	j	102e0 <strtol+0x40>
   102d4:	fd843783          	ld	a5,-40(s0)
   102d8:	00178793          	addi	a5,a5,1
   102dc:	fcf43c23          	sd	a5,-40(s0)
   102e0:	fd843783          	ld	a5,-40(s0)
   102e4:	0007c783          	lbu	a5,0(a5)
   102e8:	0007879b          	sext.w	a5,a5
   102ec:	00078513          	mv	a0,a5
   102f0:	00000097          	auipc	ra,0x0
   102f4:	f50080e7          	jalr	-176(ra) # 10240 <isspace>
   102f8:	00050793          	mv	a5,a0
   102fc:	fc079ce3          	bnez	a5,102d4 <strtol+0x34>
   10300:	fd843783          	ld	a5,-40(s0)
   10304:	0007c783          	lbu	a5,0(a5)
   10308:	00078713          	mv	a4,a5
   1030c:	02d00793          	li	a5,45
   10310:	00f71e63          	bne	a4,a5,1032c <strtol+0x8c>
   10314:	00100793          	li	a5,1
   10318:	fef403a3          	sb	a5,-25(s0)
   1031c:	fd843783          	ld	a5,-40(s0)
   10320:	00178793          	addi	a5,a5,1
   10324:	fcf43c23          	sd	a5,-40(s0)
   10328:	0240006f          	j	1034c <strtol+0xac>
   1032c:	fd843783          	ld	a5,-40(s0)
   10330:	0007c783          	lbu	a5,0(a5)
   10334:	00078713          	mv	a4,a5
   10338:	02b00793          	li	a5,43
   1033c:	00f71863          	bne	a4,a5,1034c <strtol+0xac>
   10340:	fd843783          	ld	a5,-40(s0)
   10344:	00178793          	addi	a5,a5,1
   10348:	fcf43c23          	sd	a5,-40(s0)
   1034c:	fbc42783          	lw	a5,-68(s0)
   10350:	0007879b          	sext.w	a5,a5
   10354:	06079c63          	bnez	a5,103cc <strtol+0x12c>
   10358:	fd843783          	ld	a5,-40(s0)
   1035c:	0007c783          	lbu	a5,0(a5)
   10360:	00078713          	mv	a4,a5
   10364:	03000793          	li	a5,48
   10368:	04f71e63          	bne	a4,a5,103c4 <strtol+0x124>
   1036c:	fd843783          	ld	a5,-40(s0)
   10370:	00178793          	addi	a5,a5,1
   10374:	fcf43c23          	sd	a5,-40(s0)
   10378:	fd843783          	ld	a5,-40(s0)
   1037c:	0007c783          	lbu	a5,0(a5)
   10380:	00078713          	mv	a4,a5
   10384:	07800793          	li	a5,120
   10388:	00f70c63          	beq	a4,a5,103a0 <strtol+0x100>
   1038c:	fd843783          	ld	a5,-40(s0)
   10390:	0007c783          	lbu	a5,0(a5)
   10394:	00078713          	mv	a4,a5
   10398:	05800793          	li	a5,88
   1039c:	00f71e63          	bne	a4,a5,103b8 <strtol+0x118>
   103a0:	01000793          	li	a5,16
   103a4:	faf42e23          	sw	a5,-68(s0)
   103a8:	fd843783          	ld	a5,-40(s0)
   103ac:	00178793          	addi	a5,a5,1
   103b0:	fcf43c23          	sd	a5,-40(s0)
   103b4:	0180006f          	j	103cc <strtol+0x12c>
   103b8:	00800793          	li	a5,8
   103bc:	faf42e23          	sw	a5,-68(s0)
   103c0:	00c0006f          	j	103cc <strtol+0x12c>
   103c4:	00a00793          	li	a5,10
   103c8:	faf42e23          	sw	a5,-68(s0)
   103cc:	fd843783          	ld	a5,-40(s0)
   103d0:	0007c783          	lbu	a5,0(a5)
   103d4:	00078713          	mv	a4,a5
   103d8:	02f00793          	li	a5,47
   103dc:	02e7f863          	bgeu	a5,a4,1040c <strtol+0x16c>
   103e0:	fd843783          	ld	a5,-40(s0)
   103e4:	0007c783          	lbu	a5,0(a5)
   103e8:	00078713          	mv	a4,a5
   103ec:	03900793          	li	a5,57
   103f0:	00e7ee63          	bltu	a5,a4,1040c <strtol+0x16c>
   103f4:	fd843783          	ld	a5,-40(s0)
   103f8:	0007c783          	lbu	a5,0(a5)
   103fc:	0007879b          	sext.w	a5,a5
   10400:	fd07879b          	addiw	a5,a5,-48
   10404:	fcf42a23          	sw	a5,-44(s0)
   10408:	0800006f          	j	10488 <strtol+0x1e8>
   1040c:	fd843783          	ld	a5,-40(s0)
   10410:	0007c783          	lbu	a5,0(a5)
   10414:	00078713          	mv	a4,a5
   10418:	06000793          	li	a5,96
   1041c:	02e7f863          	bgeu	a5,a4,1044c <strtol+0x1ac>
   10420:	fd843783          	ld	a5,-40(s0)
   10424:	0007c783          	lbu	a5,0(a5)
   10428:	00078713          	mv	a4,a5
   1042c:	07a00793          	li	a5,122
   10430:	00e7ee63          	bltu	a5,a4,1044c <strtol+0x1ac>
   10434:	fd843783          	ld	a5,-40(s0)
   10438:	0007c783          	lbu	a5,0(a5)
   1043c:	0007879b          	sext.w	a5,a5
   10440:	fa97879b          	addiw	a5,a5,-87
   10444:	fcf42a23          	sw	a5,-44(s0)
   10448:	0400006f          	j	10488 <strtol+0x1e8>
   1044c:	fd843783          	ld	a5,-40(s0)
   10450:	0007c783          	lbu	a5,0(a5)
   10454:	00078713          	mv	a4,a5
   10458:	04000793          	li	a5,64
   1045c:	06e7f863          	bgeu	a5,a4,104cc <strtol+0x22c>
   10460:	fd843783          	ld	a5,-40(s0)
   10464:	0007c783          	lbu	a5,0(a5)
   10468:	00078713          	mv	a4,a5
   1046c:	05a00793          	li	a5,90
   10470:	04e7ee63          	bltu	a5,a4,104cc <strtol+0x22c>
   10474:	fd843783          	ld	a5,-40(s0)
   10478:	0007c783          	lbu	a5,0(a5)
   1047c:	0007879b          	sext.w	a5,a5
   10480:	fc97879b          	addiw	a5,a5,-55
   10484:	fcf42a23          	sw	a5,-44(s0)
   10488:	fd442783          	lw	a5,-44(s0)
   1048c:	00078713          	mv	a4,a5
   10490:	fbc42783          	lw	a5,-68(s0)
   10494:	0007071b          	sext.w	a4,a4
   10498:	0007879b          	sext.w	a5,a5
   1049c:	02f75663          	bge	a4,a5,104c8 <strtol+0x228>
   104a0:	fbc42703          	lw	a4,-68(s0)
   104a4:	fe843783          	ld	a5,-24(s0)
   104a8:	02f70733          	mul	a4,a4,a5
   104ac:	fd442783          	lw	a5,-44(s0)
   104b0:	00f707b3          	add	a5,a4,a5
   104b4:	fef43423          	sd	a5,-24(s0)
   104b8:	fd843783          	ld	a5,-40(s0)
   104bc:	00178793          	addi	a5,a5,1
   104c0:	fcf43c23          	sd	a5,-40(s0)
   104c4:	f09ff06f          	j	103cc <strtol+0x12c>
   104c8:	00000013          	nop
   104cc:	fc043783          	ld	a5,-64(s0)
   104d0:	00078863          	beqz	a5,104e0 <strtol+0x240>
   104d4:	fc043783          	ld	a5,-64(s0)
   104d8:	fd843703          	ld	a4,-40(s0)
   104dc:	00e7b023          	sd	a4,0(a5)
   104e0:	fe744783          	lbu	a5,-25(s0)
   104e4:	0ff7f793          	zext.b	a5,a5
   104e8:	00078863          	beqz	a5,104f8 <strtol+0x258>
   104ec:	fe843783          	ld	a5,-24(s0)
   104f0:	40f007b3          	neg	a5,a5
   104f4:	0080006f          	j	104fc <strtol+0x25c>
   104f8:	fe843783          	ld	a5,-24(s0)
   104fc:	00078513          	mv	a0,a5
   10500:	04813083          	ld	ra,72(sp)
   10504:	04013403          	ld	s0,64(sp)
   10508:	05010113          	addi	sp,sp,80
   1050c:	00008067          	ret

0000000000010510 <puts_wo_nl>:
   10510:	fd010113          	addi	sp,sp,-48
   10514:	02113423          	sd	ra,40(sp)
   10518:	02813023          	sd	s0,32(sp)
   1051c:	03010413          	addi	s0,sp,48
   10520:	fca43c23          	sd	a0,-40(s0)
   10524:	fcb43823          	sd	a1,-48(s0)
   10528:	fd043783          	ld	a5,-48(s0)
   1052c:	00079863          	bnez	a5,1053c <puts_wo_nl+0x2c>
   10530:	00001797          	auipc	a5,0x1
   10534:	ca078793          	addi	a5,a5,-864 # 111d0 <printf+0x12c>
   10538:	fcf43823          	sd	a5,-48(s0)
   1053c:	fd043783          	ld	a5,-48(s0)
   10540:	fef43423          	sd	a5,-24(s0)
   10544:	0240006f          	j	10568 <puts_wo_nl+0x58>
   10548:	fe843783          	ld	a5,-24(s0)
   1054c:	00178713          	addi	a4,a5,1
   10550:	fee43423          	sd	a4,-24(s0)
   10554:	0007c783          	lbu	a5,0(a5)
   10558:	0007871b          	sext.w	a4,a5
   1055c:	fd843783          	ld	a5,-40(s0)
   10560:	00070513          	mv	a0,a4
   10564:	000780e7          	jalr	a5
   10568:	fe843783          	ld	a5,-24(s0)
   1056c:	0007c783          	lbu	a5,0(a5)
   10570:	fc079ce3          	bnez	a5,10548 <puts_wo_nl+0x38>
   10574:	fe843703          	ld	a4,-24(s0)
   10578:	fd043783          	ld	a5,-48(s0)
   1057c:	40f707b3          	sub	a5,a4,a5
   10580:	0007879b          	sext.w	a5,a5
   10584:	00078513          	mv	a0,a5
   10588:	02813083          	ld	ra,40(sp)
   1058c:	02013403          	ld	s0,32(sp)
   10590:	03010113          	addi	sp,sp,48
   10594:	00008067          	ret

0000000000010598 <print_dec_int>:
   10598:	f9010113          	addi	sp,sp,-112
   1059c:	06113423          	sd	ra,104(sp)
   105a0:	06813023          	sd	s0,96(sp)
   105a4:	07010413          	addi	s0,sp,112
   105a8:	faa43423          	sd	a0,-88(s0)
   105ac:	fab43023          	sd	a1,-96(s0)
   105b0:	00060793          	mv	a5,a2
   105b4:	f8d43823          	sd	a3,-112(s0)
   105b8:	f8f40fa3          	sb	a5,-97(s0)
   105bc:	f9f44783          	lbu	a5,-97(s0)
   105c0:	0ff7f793          	zext.b	a5,a5
   105c4:	02078863          	beqz	a5,105f4 <print_dec_int+0x5c>
   105c8:	fa043703          	ld	a4,-96(s0)
   105cc:	fff00793          	li	a5,-1
   105d0:	03f79793          	slli	a5,a5,0x3f
   105d4:	02f71063          	bne	a4,a5,105f4 <print_dec_int+0x5c>
   105d8:	00001597          	auipc	a1,0x1
   105dc:	c0058593          	addi	a1,a1,-1024 # 111d8 <printf+0x134>
   105e0:	fa843503          	ld	a0,-88(s0)
   105e4:	00000097          	auipc	ra,0x0
   105e8:	f2c080e7          	jalr	-212(ra) # 10510 <puts_wo_nl>
   105ec:	00050793          	mv	a5,a0
   105f0:	2a00006f          	j	10890 <print_dec_int+0x2f8>
   105f4:	f9043783          	ld	a5,-112(s0)
   105f8:	00c7a783          	lw	a5,12(a5)
   105fc:	00079a63          	bnez	a5,10610 <print_dec_int+0x78>
   10600:	fa043783          	ld	a5,-96(s0)
   10604:	00079663          	bnez	a5,10610 <print_dec_int+0x78>
   10608:	00000793          	li	a5,0
   1060c:	2840006f          	j	10890 <print_dec_int+0x2f8>
   10610:	fe0407a3          	sb	zero,-17(s0)
   10614:	f9f44783          	lbu	a5,-97(s0)
   10618:	0ff7f793          	zext.b	a5,a5
   1061c:	02078063          	beqz	a5,1063c <print_dec_int+0xa4>
   10620:	fa043783          	ld	a5,-96(s0)
   10624:	0007dc63          	bgez	a5,1063c <print_dec_int+0xa4>
   10628:	00100793          	li	a5,1
   1062c:	fef407a3          	sb	a5,-17(s0)
   10630:	fa043783          	ld	a5,-96(s0)
   10634:	40f007b3          	neg	a5,a5
   10638:	faf43023          	sd	a5,-96(s0)
   1063c:	fe042423          	sw	zero,-24(s0)
   10640:	f9f44783          	lbu	a5,-97(s0)
   10644:	0ff7f793          	zext.b	a5,a5
   10648:	02078863          	beqz	a5,10678 <print_dec_int+0xe0>
   1064c:	fef44783          	lbu	a5,-17(s0)
   10650:	0ff7f793          	zext.b	a5,a5
   10654:	00079e63          	bnez	a5,10670 <print_dec_int+0xd8>
   10658:	f9043783          	ld	a5,-112(s0)
   1065c:	0057c783          	lbu	a5,5(a5)
   10660:	00079863          	bnez	a5,10670 <print_dec_int+0xd8>
   10664:	f9043783          	ld	a5,-112(s0)
   10668:	0047c783          	lbu	a5,4(a5)
   1066c:	00078663          	beqz	a5,10678 <print_dec_int+0xe0>
   10670:	00100793          	li	a5,1
   10674:	0080006f          	j	1067c <print_dec_int+0xe4>
   10678:	00000793          	li	a5,0
   1067c:	fcf40ba3          	sb	a5,-41(s0)
   10680:	fd744783          	lbu	a5,-41(s0)
   10684:	0017f793          	andi	a5,a5,1
   10688:	fcf40ba3          	sb	a5,-41(s0)
   1068c:	fa043703          	ld	a4,-96(s0)
   10690:	00a00793          	li	a5,10
   10694:	02f777b3          	remu	a5,a4,a5
   10698:	0ff7f713          	zext.b	a4,a5
   1069c:	fe842783          	lw	a5,-24(s0)
   106a0:	0017869b          	addiw	a3,a5,1
   106a4:	fed42423          	sw	a3,-24(s0)
   106a8:	0307071b          	addiw	a4,a4,48
   106ac:	0ff77713          	zext.b	a4,a4
   106b0:	ff078793          	addi	a5,a5,-16
   106b4:	008787b3          	add	a5,a5,s0
   106b8:	fce78423          	sb	a4,-56(a5)
   106bc:	fa043703          	ld	a4,-96(s0)
   106c0:	00a00793          	li	a5,10
   106c4:	02f757b3          	divu	a5,a4,a5
   106c8:	faf43023          	sd	a5,-96(s0)
   106cc:	fa043783          	ld	a5,-96(s0)
   106d0:	fa079ee3          	bnez	a5,1068c <print_dec_int+0xf4>
   106d4:	f9043783          	ld	a5,-112(s0)
   106d8:	00c7a783          	lw	a5,12(a5)
   106dc:	00078713          	mv	a4,a5
   106e0:	fff00793          	li	a5,-1
   106e4:	02f71063          	bne	a4,a5,10704 <print_dec_int+0x16c>
   106e8:	f9043783          	ld	a5,-112(s0)
   106ec:	0037c783          	lbu	a5,3(a5)
   106f0:	00078a63          	beqz	a5,10704 <print_dec_int+0x16c>
   106f4:	f9043783          	ld	a5,-112(s0)
   106f8:	0087a703          	lw	a4,8(a5)
   106fc:	f9043783          	ld	a5,-112(s0)
   10700:	00e7a623          	sw	a4,12(a5)
   10704:	fe042223          	sw	zero,-28(s0)
   10708:	f9043783          	ld	a5,-112(s0)
   1070c:	0087a703          	lw	a4,8(a5)
   10710:	fe842783          	lw	a5,-24(s0)
   10714:	fcf42823          	sw	a5,-48(s0)
   10718:	f9043783          	ld	a5,-112(s0)
   1071c:	00c7a783          	lw	a5,12(a5)
   10720:	fcf42623          	sw	a5,-52(s0)
   10724:	fd042783          	lw	a5,-48(s0)
   10728:	00078593          	mv	a1,a5
   1072c:	fcc42783          	lw	a5,-52(s0)
   10730:	00078613          	mv	a2,a5
   10734:	0006069b          	sext.w	a3,a2
   10738:	0005879b          	sext.w	a5,a1
   1073c:	00f6d463          	bge	a3,a5,10744 <print_dec_int+0x1ac>
   10740:	00058613          	mv	a2,a1
   10744:	0006079b          	sext.w	a5,a2
   10748:	40f707bb          	subw	a5,a4,a5
   1074c:	0007871b          	sext.w	a4,a5
   10750:	fd744783          	lbu	a5,-41(s0)
   10754:	0007879b          	sext.w	a5,a5
   10758:	40f707bb          	subw	a5,a4,a5
   1075c:	fef42023          	sw	a5,-32(s0)
   10760:	0280006f          	j	10788 <print_dec_int+0x1f0>
   10764:	fa843783          	ld	a5,-88(s0)
   10768:	02000513          	li	a0,32
   1076c:	000780e7          	jalr	a5
   10770:	fe442783          	lw	a5,-28(s0)
   10774:	0017879b          	addiw	a5,a5,1
   10778:	fef42223          	sw	a5,-28(s0)
   1077c:	fe042783          	lw	a5,-32(s0)
   10780:	fff7879b          	addiw	a5,a5,-1
   10784:	fef42023          	sw	a5,-32(s0)
   10788:	fe042783          	lw	a5,-32(s0)
   1078c:	0007879b          	sext.w	a5,a5
   10790:	fcf04ae3          	bgtz	a5,10764 <print_dec_int+0x1cc>
   10794:	fd744783          	lbu	a5,-41(s0)
   10798:	0ff7f793          	zext.b	a5,a5
   1079c:	04078463          	beqz	a5,107e4 <print_dec_int+0x24c>
   107a0:	fef44783          	lbu	a5,-17(s0)
   107a4:	0ff7f793          	zext.b	a5,a5
   107a8:	00078663          	beqz	a5,107b4 <print_dec_int+0x21c>
   107ac:	02d00793          	li	a5,45
   107b0:	01c0006f          	j	107cc <print_dec_int+0x234>
   107b4:	f9043783          	ld	a5,-112(s0)
   107b8:	0057c783          	lbu	a5,5(a5)
   107bc:	00078663          	beqz	a5,107c8 <print_dec_int+0x230>
   107c0:	02b00793          	li	a5,43
   107c4:	0080006f          	j	107cc <print_dec_int+0x234>
   107c8:	02000793          	li	a5,32
   107cc:	fa843703          	ld	a4,-88(s0)
   107d0:	00078513          	mv	a0,a5
   107d4:	000700e7          	jalr	a4
   107d8:	fe442783          	lw	a5,-28(s0)
   107dc:	0017879b          	addiw	a5,a5,1
   107e0:	fef42223          	sw	a5,-28(s0)
   107e4:	fe842783          	lw	a5,-24(s0)
   107e8:	fcf42e23          	sw	a5,-36(s0)
   107ec:	0280006f          	j	10814 <print_dec_int+0x27c>
   107f0:	fa843783          	ld	a5,-88(s0)
   107f4:	03000513          	li	a0,48
   107f8:	000780e7          	jalr	a5
   107fc:	fe442783          	lw	a5,-28(s0)
   10800:	0017879b          	addiw	a5,a5,1
   10804:	fef42223          	sw	a5,-28(s0)
   10808:	fdc42783          	lw	a5,-36(s0)
   1080c:	0017879b          	addiw	a5,a5,1
   10810:	fcf42e23          	sw	a5,-36(s0)
   10814:	f9043783          	ld	a5,-112(s0)
   10818:	00c7a703          	lw	a4,12(a5)
   1081c:	fd744783          	lbu	a5,-41(s0)
   10820:	0007879b          	sext.w	a5,a5
   10824:	40f707bb          	subw	a5,a4,a5
   10828:	0007871b          	sext.w	a4,a5
   1082c:	fdc42783          	lw	a5,-36(s0)
   10830:	0007879b          	sext.w	a5,a5
   10834:	fae7cee3          	blt	a5,a4,107f0 <print_dec_int+0x258>
   10838:	fe842783          	lw	a5,-24(s0)
   1083c:	fff7879b          	addiw	a5,a5,-1
   10840:	fcf42c23          	sw	a5,-40(s0)
   10844:	03c0006f          	j	10880 <print_dec_int+0x2e8>
   10848:	fd842783          	lw	a5,-40(s0)
   1084c:	ff078793          	addi	a5,a5,-16
   10850:	008787b3          	add	a5,a5,s0
   10854:	fc87c783          	lbu	a5,-56(a5)
   10858:	0007871b          	sext.w	a4,a5
   1085c:	fa843783          	ld	a5,-88(s0)
   10860:	00070513          	mv	a0,a4
   10864:	000780e7          	jalr	a5
   10868:	fe442783          	lw	a5,-28(s0)
   1086c:	0017879b          	addiw	a5,a5,1
   10870:	fef42223          	sw	a5,-28(s0)
   10874:	fd842783          	lw	a5,-40(s0)
   10878:	fff7879b          	addiw	a5,a5,-1
   1087c:	fcf42c23          	sw	a5,-40(s0)
   10880:	fd842783          	lw	a5,-40(s0)
   10884:	0007879b          	sext.w	a5,a5
   10888:	fc07d0e3          	bgez	a5,10848 <print_dec_int+0x2b0>
   1088c:	fe442783          	lw	a5,-28(s0)
   10890:	00078513          	mv	a0,a5
   10894:	06813083          	ld	ra,104(sp)
   10898:	06013403          	ld	s0,96(sp)
   1089c:	07010113          	addi	sp,sp,112
   108a0:	00008067          	ret

00000000000108a4 <vprintfmt>:
   108a4:	f4010113          	addi	sp,sp,-192
   108a8:	0a113c23          	sd	ra,184(sp)
   108ac:	0a813823          	sd	s0,176(sp)
   108b0:	0c010413          	addi	s0,sp,192
   108b4:	f4a43c23          	sd	a0,-168(s0)
   108b8:	f4b43823          	sd	a1,-176(s0)
   108bc:	f4c43423          	sd	a2,-184(s0)
   108c0:	f8043023          	sd	zero,-128(s0)
   108c4:	f8043423          	sd	zero,-120(s0)
   108c8:	fe042623          	sw	zero,-20(s0)
   108cc:	7b40006f          	j	11080 <vprintfmt+0x7dc>
   108d0:	f8044783          	lbu	a5,-128(s0)
   108d4:	74078663          	beqz	a5,11020 <vprintfmt+0x77c>
   108d8:	f5043783          	ld	a5,-176(s0)
   108dc:	0007c783          	lbu	a5,0(a5)
   108e0:	00078713          	mv	a4,a5
   108e4:	02300793          	li	a5,35
   108e8:	00f71863          	bne	a4,a5,108f8 <vprintfmt+0x54>
   108ec:	00100793          	li	a5,1
   108f0:	f8f40123          	sb	a5,-126(s0)
   108f4:	7800006f          	j	11074 <vprintfmt+0x7d0>
   108f8:	f5043783          	ld	a5,-176(s0)
   108fc:	0007c783          	lbu	a5,0(a5)
   10900:	00078713          	mv	a4,a5
   10904:	03000793          	li	a5,48
   10908:	00f71863          	bne	a4,a5,10918 <vprintfmt+0x74>
   1090c:	00100793          	li	a5,1
   10910:	f8f401a3          	sb	a5,-125(s0)
   10914:	7600006f          	j	11074 <vprintfmt+0x7d0>
   10918:	f5043783          	ld	a5,-176(s0)
   1091c:	0007c783          	lbu	a5,0(a5)
   10920:	00078713          	mv	a4,a5
   10924:	06c00793          	li	a5,108
   10928:	04f70063          	beq	a4,a5,10968 <vprintfmt+0xc4>
   1092c:	f5043783          	ld	a5,-176(s0)
   10930:	0007c783          	lbu	a5,0(a5)
   10934:	00078713          	mv	a4,a5
   10938:	07a00793          	li	a5,122
   1093c:	02f70663          	beq	a4,a5,10968 <vprintfmt+0xc4>
   10940:	f5043783          	ld	a5,-176(s0)
   10944:	0007c783          	lbu	a5,0(a5)
   10948:	00078713          	mv	a4,a5
   1094c:	07400793          	li	a5,116
   10950:	00f70c63          	beq	a4,a5,10968 <vprintfmt+0xc4>
   10954:	f5043783          	ld	a5,-176(s0)
   10958:	0007c783          	lbu	a5,0(a5)
   1095c:	00078713          	mv	a4,a5
   10960:	06a00793          	li	a5,106
   10964:	00f71863          	bne	a4,a5,10974 <vprintfmt+0xd0>
   10968:	00100793          	li	a5,1
   1096c:	f8f400a3          	sb	a5,-127(s0)
   10970:	7040006f          	j	11074 <vprintfmt+0x7d0>
   10974:	f5043783          	ld	a5,-176(s0)
   10978:	0007c783          	lbu	a5,0(a5)
   1097c:	00078713          	mv	a4,a5
   10980:	02b00793          	li	a5,43
   10984:	00f71863          	bne	a4,a5,10994 <vprintfmt+0xf0>
   10988:	00100793          	li	a5,1
   1098c:	f8f402a3          	sb	a5,-123(s0)
   10990:	6e40006f          	j	11074 <vprintfmt+0x7d0>
   10994:	f5043783          	ld	a5,-176(s0)
   10998:	0007c783          	lbu	a5,0(a5)
   1099c:	00078713          	mv	a4,a5
   109a0:	02000793          	li	a5,32
   109a4:	00f71863          	bne	a4,a5,109b4 <vprintfmt+0x110>
   109a8:	00100793          	li	a5,1
   109ac:	f8f40223          	sb	a5,-124(s0)
   109b0:	6c40006f          	j	11074 <vprintfmt+0x7d0>
   109b4:	f5043783          	ld	a5,-176(s0)
   109b8:	0007c783          	lbu	a5,0(a5)
   109bc:	00078713          	mv	a4,a5
   109c0:	02a00793          	li	a5,42
   109c4:	00f71e63          	bne	a4,a5,109e0 <vprintfmt+0x13c>
   109c8:	f4843783          	ld	a5,-184(s0)
   109cc:	00878713          	addi	a4,a5,8
   109d0:	f4e43423          	sd	a4,-184(s0)
   109d4:	0007a783          	lw	a5,0(a5)
   109d8:	f8f42423          	sw	a5,-120(s0)
   109dc:	6980006f          	j	11074 <vprintfmt+0x7d0>
   109e0:	f5043783          	ld	a5,-176(s0)
   109e4:	0007c783          	lbu	a5,0(a5)
   109e8:	00078713          	mv	a4,a5
   109ec:	03000793          	li	a5,48
   109f0:	04e7f863          	bgeu	a5,a4,10a40 <vprintfmt+0x19c>
   109f4:	f5043783          	ld	a5,-176(s0)
   109f8:	0007c783          	lbu	a5,0(a5)
   109fc:	00078713          	mv	a4,a5
   10a00:	03900793          	li	a5,57
   10a04:	02e7ee63          	bltu	a5,a4,10a40 <vprintfmt+0x19c>
   10a08:	f5043783          	ld	a5,-176(s0)
   10a0c:	f5040713          	addi	a4,s0,-176
   10a10:	00a00613          	li	a2,10
   10a14:	00070593          	mv	a1,a4
   10a18:	00078513          	mv	a0,a5
   10a1c:	00000097          	auipc	ra,0x0
   10a20:	884080e7          	jalr	-1916(ra) # 102a0 <strtol>
   10a24:	00050793          	mv	a5,a0
   10a28:	0007879b          	sext.w	a5,a5
   10a2c:	f8f42423          	sw	a5,-120(s0)
   10a30:	f5043783          	ld	a5,-176(s0)
   10a34:	fff78793          	addi	a5,a5,-1
   10a38:	f4f43823          	sd	a5,-176(s0)
   10a3c:	6380006f          	j	11074 <vprintfmt+0x7d0>
   10a40:	f5043783          	ld	a5,-176(s0)
   10a44:	0007c783          	lbu	a5,0(a5)
   10a48:	00078713          	mv	a4,a5
   10a4c:	02e00793          	li	a5,46
   10a50:	06f71a63          	bne	a4,a5,10ac4 <vprintfmt+0x220>
   10a54:	f5043783          	ld	a5,-176(s0)
   10a58:	00178793          	addi	a5,a5,1
   10a5c:	f4f43823          	sd	a5,-176(s0)
   10a60:	f5043783          	ld	a5,-176(s0)
   10a64:	0007c783          	lbu	a5,0(a5)
   10a68:	00078713          	mv	a4,a5
   10a6c:	02a00793          	li	a5,42
   10a70:	00f71e63          	bne	a4,a5,10a8c <vprintfmt+0x1e8>
   10a74:	f4843783          	ld	a5,-184(s0)
   10a78:	00878713          	addi	a4,a5,8
   10a7c:	f4e43423          	sd	a4,-184(s0)
   10a80:	0007a783          	lw	a5,0(a5)
   10a84:	f8f42623          	sw	a5,-116(s0)
   10a88:	5ec0006f          	j	11074 <vprintfmt+0x7d0>
   10a8c:	f5043783          	ld	a5,-176(s0)
   10a90:	f5040713          	addi	a4,s0,-176
   10a94:	00a00613          	li	a2,10
   10a98:	00070593          	mv	a1,a4
   10a9c:	00078513          	mv	a0,a5
   10aa0:	00000097          	auipc	ra,0x0
   10aa4:	800080e7          	jalr	-2048(ra) # 102a0 <strtol>
   10aa8:	00050793          	mv	a5,a0
   10aac:	0007879b          	sext.w	a5,a5
   10ab0:	f8f42623          	sw	a5,-116(s0)
   10ab4:	f5043783          	ld	a5,-176(s0)
   10ab8:	fff78793          	addi	a5,a5,-1
   10abc:	f4f43823          	sd	a5,-176(s0)
   10ac0:	5b40006f          	j	11074 <vprintfmt+0x7d0>
   10ac4:	f5043783          	ld	a5,-176(s0)
   10ac8:	0007c783          	lbu	a5,0(a5)
   10acc:	00078713          	mv	a4,a5
   10ad0:	07800793          	li	a5,120
   10ad4:	02f70663          	beq	a4,a5,10b00 <vprintfmt+0x25c>
   10ad8:	f5043783          	ld	a5,-176(s0)
   10adc:	0007c783          	lbu	a5,0(a5)
   10ae0:	00078713          	mv	a4,a5
   10ae4:	05800793          	li	a5,88
   10ae8:	00f70c63          	beq	a4,a5,10b00 <vprintfmt+0x25c>
   10aec:	f5043783          	ld	a5,-176(s0)
   10af0:	0007c783          	lbu	a5,0(a5)
   10af4:	00078713          	mv	a4,a5
   10af8:	07000793          	li	a5,112
   10afc:	30f71263          	bne	a4,a5,10e00 <vprintfmt+0x55c>
   10b00:	f5043783          	ld	a5,-176(s0)
   10b04:	0007c783          	lbu	a5,0(a5)
   10b08:	00078713          	mv	a4,a5
   10b0c:	07000793          	li	a5,112
   10b10:	00f70663          	beq	a4,a5,10b1c <vprintfmt+0x278>
   10b14:	f8144783          	lbu	a5,-127(s0)
   10b18:	00078663          	beqz	a5,10b24 <vprintfmt+0x280>
   10b1c:	00100793          	li	a5,1
   10b20:	0080006f          	j	10b28 <vprintfmt+0x284>
   10b24:	00000793          	li	a5,0
   10b28:	faf403a3          	sb	a5,-89(s0)
   10b2c:	fa744783          	lbu	a5,-89(s0)
   10b30:	0017f793          	andi	a5,a5,1
   10b34:	faf403a3          	sb	a5,-89(s0)
   10b38:	fa744783          	lbu	a5,-89(s0)
   10b3c:	0ff7f793          	zext.b	a5,a5
   10b40:	00078c63          	beqz	a5,10b58 <vprintfmt+0x2b4>
   10b44:	f4843783          	ld	a5,-184(s0)
   10b48:	00878713          	addi	a4,a5,8
   10b4c:	f4e43423          	sd	a4,-184(s0)
   10b50:	0007b783          	ld	a5,0(a5)
   10b54:	01c0006f          	j	10b70 <vprintfmt+0x2cc>
   10b58:	f4843783          	ld	a5,-184(s0)
   10b5c:	00878713          	addi	a4,a5,8
   10b60:	f4e43423          	sd	a4,-184(s0)
   10b64:	0007a783          	lw	a5,0(a5)
   10b68:	02079793          	slli	a5,a5,0x20
   10b6c:	0207d793          	srli	a5,a5,0x20
   10b70:	fef43023          	sd	a5,-32(s0)
   10b74:	f8c42783          	lw	a5,-116(s0)
   10b78:	02079463          	bnez	a5,10ba0 <vprintfmt+0x2fc>
   10b7c:	fe043783          	ld	a5,-32(s0)
   10b80:	02079063          	bnez	a5,10ba0 <vprintfmt+0x2fc>
   10b84:	f5043783          	ld	a5,-176(s0)
   10b88:	0007c783          	lbu	a5,0(a5)
   10b8c:	00078713          	mv	a4,a5
   10b90:	07000793          	li	a5,112
   10b94:	00f70663          	beq	a4,a5,10ba0 <vprintfmt+0x2fc>
   10b98:	f8040023          	sb	zero,-128(s0)
   10b9c:	4d80006f          	j	11074 <vprintfmt+0x7d0>
   10ba0:	f5043783          	ld	a5,-176(s0)
   10ba4:	0007c783          	lbu	a5,0(a5)
   10ba8:	00078713          	mv	a4,a5
   10bac:	07000793          	li	a5,112
   10bb0:	00f70a63          	beq	a4,a5,10bc4 <vprintfmt+0x320>
   10bb4:	f8244783          	lbu	a5,-126(s0)
   10bb8:	00078a63          	beqz	a5,10bcc <vprintfmt+0x328>
   10bbc:	fe043783          	ld	a5,-32(s0)
   10bc0:	00078663          	beqz	a5,10bcc <vprintfmt+0x328>
   10bc4:	00100793          	li	a5,1
   10bc8:	0080006f          	j	10bd0 <vprintfmt+0x32c>
   10bcc:	00000793          	li	a5,0
   10bd0:	faf40323          	sb	a5,-90(s0)
   10bd4:	fa644783          	lbu	a5,-90(s0)
   10bd8:	0017f793          	andi	a5,a5,1
   10bdc:	faf40323          	sb	a5,-90(s0)
   10be0:	fc042e23          	sw	zero,-36(s0)
   10be4:	f5043783          	ld	a5,-176(s0)
   10be8:	0007c783          	lbu	a5,0(a5)
   10bec:	00078713          	mv	a4,a5
   10bf0:	05800793          	li	a5,88
   10bf4:	00f71863          	bne	a4,a5,10c04 <vprintfmt+0x360>
   10bf8:	00000797          	auipc	a5,0x0
   10bfc:	5f878793          	addi	a5,a5,1528 # 111f0 <upperxdigits.1>
   10c00:	00c0006f          	j	10c0c <vprintfmt+0x368>
   10c04:	00000797          	auipc	a5,0x0
   10c08:	60478793          	addi	a5,a5,1540 # 11208 <lowerxdigits.0>
   10c0c:	f8f43c23          	sd	a5,-104(s0)
   10c10:	fe043783          	ld	a5,-32(s0)
   10c14:	00f7f793          	andi	a5,a5,15
   10c18:	f9843703          	ld	a4,-104(s0)
   10c1c:	00f70733          	add	a4,a4,a5
   10c20:	fdc42783          	lw	a5,-36(s0)
   10c24:	0017869b          	addiw	a3,a5,1
   10c28:	fcd42e23          	sw	a3,-36(s0)
   10c2c:	00074703          	lbu	a4,0(a4)
   10c30:	ff078793          	addi	a5,a5,-16
   10c34:	008787b3          	add	a5,a5,s0
   10c38:	f8e78023          	sb	a4,-128(a5)
   10c3c:	fe043783          	ld	a5,-32(s0)
   10c40:	0047d793          	srli	a5,a5,0x4
   10c44:	fef43023          	sd	a5,-32(s0)
   10c48:	fe043783          	ld	a5,-32(s0)
   10c4c:	fc0792e3          	bnez	a5,10c10 <vprintfmt+0x36c>
   10c50:	f8c42783          	lw	a5,-116(s0)
   10c54:	00078713          	mv	a4,a5
   10c58:	fff00793          	li	a5,-1
   10c5c:	02f71663          	bne	a4,a5,10c88 <vprintfmt+0x3e4>
   10c60:	f8344783          	lbu	a5,-125(s0)
   10c64:	02078263          	beqz	a5,10c88 <vprintfmt+0x3e4>
   10c68:	f8842703          	lw	a4,-120(s0)
   10c6c:	fa644783          	lbu	a5,-90(s0)
   10c70:	0007879b          	sext.w	a5,a5
   10c74:	0017979b          	slliw	a5,a5,0x1
   10c78:	0007879b          	sext.w	a5,a5
   10c7c:	40f707bb          	subw	a5,a4,a5
   10c80:	0007879b          	sext.w	a5,a5
   10c84:	f8f42623          	sw	a5,-116(s0)
   10c88:	f8842703          	lw	a4,-120(s0)
   10c8c:	fa644783          	lbu	a5,-90(s0)
   10c90:	0007879b          	sext.w	a5,a5
   10c94:	0017979b          	slliw	a5,a5,0x1
   10c98:	0007879b          	sext.w	a5,a5
   10c9c:	40f707bb          	subw	a5,a4,a5
   10ca0:	0007871b          	sext.w	a4,a5
   10ca4:	fdc42783          	lw	a5,-36(s0)
   10ca8:	f8f42a23          	sw	a5,-108(s0)
   10cac:	f8c42783          	lw	a5,-116(s0)
   10cb0:	f8f42823          	sw	a5,-112(s0)
   10cb4:	f9442783          	lw	a5,-108(s0)
   10cb8:	00078593          	mv	a1,a5
   10cbc:	f9042783          	lw	a5,-112(s0)
   10cc0:	00078613          	mv	a2,a5
   10cc4:	0006069b          	sext.w	a3,a2
   10cc8:	0005879b          	sext.w	a5,a1
   10ccc:	00f6d463          	bge	a3,a5,10cd4 <vprintfmt+0x430>
   10cd0:	00058613          	mv	a2,a1
   10cd4:	0006079b          	sext.w	a5,a2
   10cd8:	40f707bb          	subw	a5,a4,a5
   10cdc:	fcf42c23          	sw	a5,-40(s0)
   10ce0:	0280006f          	j	10d08 <vprintfmt+0x464>
   10ce4:	f5843783          	ld	a5,-168(s0)
   10ce8:	02000513          	li	a0,32
   10cec:	000780e7          	jalr	a5
   10cf0:	fec42783          	lw	a5,-20(s0)
   10cf4:	0017879b          	addiw	a5,a5,1
   10cf8:	fef42623          	sw	a5,-20(s0)
   10cfc:	fd842783          	lw	a5,-40(s0)
   10d00:	fff7879b          	addiw	a5,a5,-1
   10d04:	fcf42c23          	sw	a5,-40(s0)
   10d08:	fd842783          	lw	a5,-40(s0)
   10d0c:	0007879b          	sext.w	a5,a5
   10d10:	fcf04ae3          	bgtz	a5,10ce4 <vprintfmt+0x440>
   10d14:	fa644783          	lbu	a5,-90(s0)
   10d18:	0ff7f793          	zext.b	a5,a5
   10d1c:	04078463          	beqz	a5,10d64 <vprintfmt+0x4c0>
   10d20:	f5843783          	ld	a5,-168(s0)
   10d24:	03000513          	li	a0,48
   10d28:	000780e7          	jalr	a5
   10d2c:	f5043783          	ld	a5,-176(s0)
   10d30:	0007c783          	lbu	a5,0(a5)
   10d34:	00078713          	mv	a4,a5
   10d38:	05800793          	li	a5,88
   10d3c:	00f71663          	bne	a4,a5,10d48 <vprintfmt+0x4a4>
   10d40:	05800793          	li	a5,88
   10d44:	0080006f          	j	10d4c <vprintfmt+0x4a8>
   10d48:	07800793          	li	a5,120
   10d4c:	f5843703          	ld	a4,-168(s0)
   10d50:	00078513          	mv	a0,a5
   10d54:	000700e7          	jalr	a4
   10d58:	fec42783          	lw	a5,-20(s0)
   10d5c:	0027879b          	addiw	a5,a5,2
   10d60:	fef42623          	sw	a5,-20(s0)
   10d64:	fdc42783          	lw	a5,-36(s0)
   10d68:	fcf42a23          	sw	a5,-44(s0)
   10d6c:	0280006f          	j	10d94 <vprintfmt+0x4f0>
   10d70:	f5843783          	ld	a5,-168(s0)
   10d74:	03000513          	li	a0,48
   10d78:	000780e7          	jalr	a5
   10d7c:	fec42783          	lw	a5,-20(s0)
   10d80:	0017879b          	addiw	a5,a5,1
   10d84:	fef42623          	sw	a5,-20(s0)
   10d88:	fd442783          	lw	a5,-44(s0)
   10d8c:	0017879b          	addiw	a5,a5,1
   10d90:	fcf42a23          	sw	a5,-44(s0)
   10d94:	f8c42703          	lw	a4,-116(s0)
   10d98:	fd442783          	lw	a5,-44(s0)
   10d9c:	0007879b          	sext.w	a5,a5
   10da0:	fce7c8e3          	blt	a5,a4,10d70 <vprintfmt+0x4cc>
   10da4:	fdc42783          	lw	a5,-36(s0)
   10da8:	fff7879b          	addiw	a5,a5,-1
   10dac:	fcf42823          	sw	a5,-48(s0)
   10db0:	03c0006f          	j	10dec <vprintfmt+0x548>
   10db4:	fd042783          	lw	a5,-48(s0)
   10db8:	ff078793          	addi	a5,a5,-16
   10dbc:	008787b3          	add	a5,a5,s0
   10dc0:	f807c783          	lbu	a5,-128(a5)
   10dc4:	0007871b          	sext.w	a4,a5
   10dc8:	f5843783          	ld	a5,-168(s0)
   10dcc:	00070513          	mv	a0,a4
   10dd0:	000780e7          	jalr	a5
   10dd4:	fec42783          	lw	a5,-20(s0)
   10dd8:	0017879b          	addiw	a5,a5,1
   10ddc:	fef42623          	sw	a5,-20(s0)
   10de0:	fd042783          	lw	a5,-48(s0)
   10de4:	fff7879b          	addiw	a5,a5,-1
   10de8:	fcf42823          	sw	a5,-48(s0)
   10dec:	fd042783          	lw	a5,-48(s0)
   10df0:	0007879b          	sext.w	a5,a5
   10df4:	fc07d0e3          	bgez	a5,10db4 <vprintfmt+0x510>
   10df8:	f8040023          	sb	zero,-128(s0)
   10dfc:	2780006f          	j	11074 <vprintfmt+0x7d0>
   10e00:	f5043783          	ld	a5,-176(s0)
   10e04:	0007c783          	lbu	a5,0(a5)
   10e08:	00078713          	mv	a4,a5
   10e0c:	06400793          	li	a5,100
   10e10:	02f70663          	beq	a4,a5,10e3c <vprintfmt+0x598>
   10e14:	f5043783          	ld	a5,-176(s0)
   10e18:	0007c783          	lbu	a5,0(a5)
   10e1c:	00078713          	mv	a4,a5
   10e20:	06900793          	li	a5,105
   10e24:	00f70c63          	beq	a4,a5,10e3c <vprintfmt+0x598>
   10e28:	f5043783          	ld	a5,-176(s0)
   10e2c:	0007c783          	lbu	a5,0(a5)
   10e30:	00078713          	mv	a4,a5
   10e34:	07500793          	li	a5,117
   10e38:	08f71263          	bne	a4,a5,10ebc <vprintfmt+0x618>
   10e3c:	f8144783          	lbu	a5,-127(s0)
   10e40:	00078c63          	beqz	a5,10e58 <vprintfmt+0x5b4>
   10e44:	f4843783          	ld	a5,-184(s0)
   10e48:	00878713          	addi	a4,a5,8
   10e4c:	f4e43423          	sd	a4,-184(s0)
   10e50:	0007b783          	ld	a5,0(a5)
   10e54:	0140006f          	j	10e68 <vprintfmt+0x5c4>
   10e58:	f4843783          	ld	a5,-184(s0)
   10e5c:	00878713          	addi	a4,a5,8
   10e60:	f4e43423          	sd	a4,-184(s0)
   10e64:	0007a783          	lw	a5,0(a5)
   10e68:	faf43423          	sd	a5,-88(s0)
   10e6c:	fa843583          	ld	a1,-88(s0)
   10e70:	f5043783          	ld	a5,-176(s0)
   10e74:	0007c783          	lbu	a5,0(a5)
   10e78:	0007871b          	sext.w	a4,a5
   10e7c:	07500793          	li	a5,117
   10e80:	40f707b3          	sub	a5,a4,a5
   10e84:	00f037b3          	snez	a5,a5
   10e88:	0ff7f793          	zext.b	a5,a5
   10e8c:	f8040713          	addi	a4,s0,-128
   10e90:	00070693          	mv	a3,a4
   10e94:	00078613          	mv	a2,a5
   10e98:	f5843503          	ld	a0,-168(s0)
   10e9c:	fffff097          	auipc	ra,0xfffff
   10ea0:	6fc080e7          	jalr	1788(ra) # 10598 <print_dec_int>
   10ea4:	00050793          	mv	a5,a0
   10ea8:	fec42703          	lw	a4,-20(s0)
   10eac:	00f707bb          	addw	a5,a4,a5
   10eb0:	fef42623          	sw	a5,-20(s0)
   10eb4:	f8040023          	sb	zero,-128(s0)
   10eb8:	1bc0006f          	j	11074 <vprintfmt+0x7d0>
   10ebc:	f5043783          	ld	a5,-176(s0)
   10ec0:	0007c783          	lbu	a5,0(a5)
   10ec4:	00078713          	mv	a4,a5
   10ec8:	06e00793          	li	a5,110
   10ecc:	04f71c63          	bne	a4,a5,10f24 <vprintfmt+0x680>
   10ed0:	f8144783          	lbu	a5,-127(s0)
   10ed4:	02078463          	beqz	a5,10efc <vprintfmt+0x658>
   10ed8:	f4843783          	ld	a5,-184(s0)
   10edc:	00878713          	addi	a4,a5,8
   10ee0:	f4e43423          	sd	a4,-184(s0)
   10ee4:	0007b783          	ld	a5,0(a5)
   10ee8:	faf43823          	sd	a5,-80(s0)
   10eec:	fec42703          	lw	a4,-20(s0)
   10ef0:	fb043783          	ld	a5,-80(s0)
   10ef4:	00e7b023          	sd	a4,0(a5)
   10ef8:	0240006f          	j	10f1c <vprintfmt+0x678>
   10efc:	f4843783          	ld	a5,-184(s0)
   10f00:	00878713          	addi	a4,a5,8
   10f04:	f4e43423          	sd	a4,-184(s0)
   10f08:	0007b783          	ld	a5,0(a5)
   10f0c:	faf43c23          	sd	a5,-72(s0)
   10f10:	fb843783          	ld	a5,-72(s0)
   10f14:	fec42703          	lw	a4,-20(s0)
   10f18:	00e7a023          	sw	a4,0(a5)
   10f1c:	f8040023          	sb	zero,-128(s0)
   10f20:	1540006f          	j	11074 <vprintfmt+0x7d0>
   10f24:	f5043783          	ld	a5,-176(s0)
   10f28:	0007c783          	lbu	a5,0(a5)
   10f2c:	00078713          	mv	a4,a5
   10f30:	07300793          	li	a5,115
   10f34:	04f71063          	bne	a4,a5,10f74 <vprintfmt+0x6d0>
   10f38:	f4843783          	ld	a5,-184(s0)
   10f3c:	00878713          	addi	a4,a5,8
   10f40:	f4e43423          	sd	a4,-184(s0)
   10f44:	0007b783          	ld	a5,0(a5)
   10f48:	fcf43023          	sd	a5,-64(s0)
   10f4c:	fc043583          	ld	a1,-64(s0)
   10f50:	f5843503          	ld	a0,-168(s0)
   10f54:	fffff097          	auipc	ra,0xfffff
   10f58:	5bc080e7          	jalr	1468(ra) # 10510 <puts_wo_nl>
   10f5c:	00050793          	mv	a5,a0
   10f60:	fec42703          	lw	a4,-20(s0)
   10f64:	00f707bb          	addw	a5,a4,a5
   10f68:	fef42623          	sw	a5,-20(s0)
   10f6c:	f8040023          	sb	zero,-128(s0)
   10f70:	1040006f          	j	11074 <vprintfmt+0x7d0>
   10f74:	f5043783          	ld	a5,-176(s0)
   10f78:	0007c783          	lbu	a5,0(a5)
   10f7c:	00078713          	mv	a4,a5
   10f80:	06300793          	li	a5,99
   10f84:	02f71e63          	bne	a4,a5,10fc0 <vprintfmt+0x71c>
   10f88:	f4843783          	ld	a5,-184(s0)
   10f8c:	00878713          	addi	a4,a5,8
   10f90:	f4e43423          	sd	a4,-184(s0)
   10f94:	0007a783          	lw	a5,0(a5)
   10f98:	fcf42623          	sw	a5,-52(s0)
   10f9c:	fcc42703          	lw	a4,-52(s0)
   10fa0:	f5843783          	ld	a5,-168(s0)
   10fa4:	00070513          	mv	a0,a4
   10fa8:	000780e7          	jalr	a5
   10fac:	fec42783          	lw	a5,-20(s0)
   10fb0:	0017879b          	addiw	a5,a5,1
   10fb4:	fef42623          	sw	a5,-20(s0)
   10fb8:	f8040023          	sb	zero,-128(s0)
   10fbc:	0b80006f          	j	11074 <vprintfmt+0x7d0>
   10fc0:	f5043783          	ld	a5,-176(s0)
   10fc4:	0007c783          	lbu	a5,0(a5)
   10fc8:	00078713          	mv	a4,a5
   10fcc:	02500793          	li	a5,37
   10fd0:	02f71263          	bne	a4,a5,10ff4 <vprintfmt+0x750>
   10fd4:	f5843783          	ld	a5,-168(s0)
   10fd8:	02500513          	li	a0,37
   10fdc:	000780e7          	jalr	a5
   10fe0:	fec42783          	lw	a5,-20(s0)
   10fe4:	0017879b          	addiw	a5,a5,1
   10fe8:	fef42623          	sw	a5,-20(s0)
   10fec:	f8040023          	sb	zero,-128(s0)
   10ff0:	0840006f          	j	11074 <vprintfmt+0x7d0>
   10ff4:	f5043783          	ld	a5,-176(s0)
   10ff8:	0007c783          	lbu	a5,0(a5)
   10ffc:	0007871b          	sext.w	a4,a5
   11000:	f5843783          	ld	a5,-168(s0)
   11004:	00070513          	mv	a0,a4
   11008:	000780e7          	jalr	a5
   1100c:	fec42783          	lw	a5,-20(s0)
   11010:	0017879b          	addiw	a5,a5,1
   11014:	fef42623          	sw	a5,-20(s0)
   11018:	f8040023          	sb	zero,-128(s0)
   1101c:	0580006f          	j	11074 <vprintfmt+0x7d0>
   11020:	f5043783          	ld	a5,-176(s0)
   11024:	0007c783          	lbu	a5,0(a5)
   11028:	00078713          	mv	a4,a5
   1102c:	02500793          	li	a5,37
   11030:	02f71063          	bne	a4,a5,11050 <vprintfmt+0x7ac>
   11034:	f8043023          	sd	zero,-128(s0)
   11038:	f8043423          	sd	zero,-120(s0)
   1103c:	00100793          	li	a5,1
   11040:	f8f40023          	sb	a5,-128(s0)
   11044:	fff00793          	li	a5,-1
   11048:	f8f42623          	sw	a5,-116(s0)
   1104c:	0280006f          	j	11074 <vprintfmt+0x7d0>
   11050:	f5043783          	ld	a5,-176(s0)
   11054:	0007c783          	lbu	a5,0(a5)
   11058:	0007871b          	sext.w	a4,a5
   1105c:	f5843783          	ld	a5,-168(s0)
   11060:	00070513          	mv	a0,a4
   11064:	000780e7          	jalr	a5
   11068:	fec42783          	lw	a5,-20(s0)
   1106c:	0017879b          	addiw	a5,a5,1
   11070:	fef42623          	sw	a5,-20(s0)
   11074:	f5043783          	ld	a5,-176(s0)
   11078:	00178793          	addi	a5,a5,1
   1107c:	f4f43823          	sd	a5,-176(s0)
   11080:	f5043783          	ld	a5,-176(s0)
   11084:	0007c783          	lbu	a5,0(a5)
   11088:	840794e3          	bnez	a5,108d0 <vprintfmt+0x2c>
   1108c:	fec42783          	lw	a5,-20(s0)
   11090:	00078513          	mv	a0,a5
   11094:	0b813083          	ld	ra,184(sp)
   11098:	0b013403          	ld	s0,176(sp)
   1109c:	0c010113          	addi	sp,sp,192
   110a0:	00008067          	ret

00000000000110a4 <printf>:
   110a4:	f8010113          	addi	sp,sp,-128
   110a8:	02113c23          	sd	ra,56(sp)
   110ac:	02813823          	sd	s0,48(sp)
   110b0:	04010413          	addi	s0,sp,64
   110b4:	fca43423          	sd	a0,-56(s0)
   110b8:	00b43423          	sd	a1,8(s0)
   110bc:	00c43823          	sd	a2,16(s0)
   110c0:	00d43c23          	sd	a3,24(s0)
   110c4:	02e43023          	sd	a4,32(s0)
   110c8:	02f43423          	sd	a5,40(s0)
   110cc:	03043823          	sd	a6,48(s0)
   110d0:	03143c23          	sd	a7,56(s0)
   110d4:	fe042623          	sw	zero,-20(s0)
   110d8:	04040793          	addi	a5,s0,64
   110dc:	fcf43023          	sd	a5,-64(s0)
   110e0:	fc043783          	ld	a5,-64(s0)
   110e4:	fc878793          	addi	a5,a5,-56
   110e8:	fcf43823          	sd	a5,-48(s0)
   110ec:	fd043783          	ld	a5,-48(s0)
   110f0:	00078613          	mv	a2,a5
   110f4:	fc843583          	ld	a1,-56(s0)
   110f8:	fffff517          	auipc	a0,0xfffff
   110fc:	0e050513          	addi	a0,a0,224 # 101d8 <putc>
   11100:	fffff097          	auipc	ra,0xfffff
   11104:	7a4080e7          	jalr	1956(ra) # 108a4 <vprintfmt>
   11108:	00050793          	mv	a5,a0
   1110c:	fef42623          	sw	a5,-20(s0)
   11110:	00100793          	li	a5,1
   11114:	fef43023          	sd	a5,-32(s0)
   11118:	00002797          	auipc	a5,0x2
   1111c:	ef078793          	addi	a5,a5,-272 # 13008 <tail>
   11120:	0007a783          	lw	a5,0(a5)
   11124:	0017871b          	addiw	a4,a5,1
   11128:	0007069b          	sext.w	a3,a4
   1112c:	00002717          	auipc	a4,0x2
   11130:	edc70713          	addi	a4,a4,-292 # 13008 <tail>
   11134:	00d72023          	sw	a3,0(a4)
   11138:	00002717          	auipc	a4,0x2
   1113c:	ed870713          	addi	a4,a4,-296 # 13010 <buffer>
   11140:	00f707b3          	add	a5,a4,a5
   11144:	00078023          	sb	zero,0(a5)
   11148:	00002797          	auipc	a5,0x2
   1114c:	ec078793          	addi	a5,a5,-320 # 13008 <tail>
   11150:	0007a603          	lw	a2,0(a5)
   11154:	fe043703          	ld	a4,-32(s0)
   11158:	00002697          	auipc	a3,0x2
   1115c:	eb868693          	addi	a3,a3,-328 # 13010 <buffer>
   11160:	fd843783          	ld	a5,-40(s0)
   11164:	04000893          	li	a7,64
   11168:	00070513          	mv	a0,a4
   1116c:	00068593          	mv	a1,a3
   11170:	00060613          	mv	a2,a2
   11174:	00000073          	ecall
   11178:	00050793          	mv	a5,a0
   1117c:	fcf43c23          	sd	a5,-40(s0)
   11180:	00002797          	auipc	a5,0x2
   11184:	e8878793          	addi	a5,a5,-376 # 13008 <tail>
   11188:	0007a023          	sw	zero,0(a5)
   1118c:	fec42783          	lw	a5,-20(s0)
   11190:	00078513          	mv	a0,a5
   11194:	03813083          	ld	ra,56(sp)
   11198:	03013403          	ld	s0,48(sp)
   1119c:	08010113          	addi	sp,sp,128
   111a0:	00008067          	ret

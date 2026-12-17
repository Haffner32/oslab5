#ifndef KERNEL_SYSCALL_H
#define KERNEL_SYSCALL_H
#define SYS_CLONE 220

#include "stdint.h"

int64_t sys_write(unsigned int fd, const char *buf, unsigned long count);
int64_t sys_getpid(void);
int64_t sys_read(unsigned int fd, char *buf, unsigned long count);
#endif

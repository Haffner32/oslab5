#ifndef __SYSCALL_H__
#define __SYSCALL_H__

#define SYS_WRITE  64
#define SYS_GETPID  172
#define SYS_CLONE 220

static inline long write(unsigned int fd, const char *buf,
                         unsigned long count)
{
    register long a0 asm("a0") = (long)fd;
    register long a1 asm("a1") = (long)buf;
    register long a2 asm("a2") = (long)count;
    register long a7 asm("a7") = SYS_WRITE;

    asm volatile("ecall"
                 : "+r"(a0)
                 : "r"(a1), "r"(a2), "r"(a7)
                 : "memory");

    return a0;
}

#endif

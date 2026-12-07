#include "syscall.h"
#include "printk.h"
#include "proc.h"

int64_t sys_write(unsigned int fd, const char *buf, size_t count)
{
    if (fd != 1 || (buf == NULL && count != 0)) {
        return -1;
    }

    for (size_t i = 0; i < count; i++) {
        printk("%c", buf[i]);
    }

    return (int64_t)count;
}

int64_t sys_getpid(void)
{
    return (int64_t)current->pid;
}

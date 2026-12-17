#include "syscall.h"
#include "printk.h"
#include "proc.h"
#include "fs.h"

int64_t sys_write(unsigned int fd, const char *buf, size_t count)
{
    int64_t ret;
    struct file *file = &(current->files->fd_array[fd]);
    if (file->opened == 0) {
	printk("file not opened\n");
	return ERROR_FILE_NOT_OPEN;
    } else {
	if (file->perms & FILE_WRITABLE) {
	ret = file->write(file, buf, count);
	return ret;
    	}
    }
}

int64_t sys_getpid(void)
{
    return (int64_t)current->pid;
}

int64_t sys_read(unsigned int fd, char *buf, size_t count) {
    int64_t ret;
    struct file *file = &(current->files->fd_array[fd]);
    if (file->opened == 0) {
	printk("file not opened\n");
	return ERROR_FILE_NOT_OPEN;
    } else {
	if (file->perms & FILE_READABLE) {
	    ret = file->read(file, buf, count);
	    return ret;
	}
    }
}

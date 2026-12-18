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

int64_t sys_openat(int dirfd, const char *path, int flags)
{

    if (current->files == NULL || path == NULL)
        return -1;

    for (int fd = 3; fd < MAX_FILE_NUMBER; fd++) {
        struct file *file = &current->files->fd_array[fd];

        if (file->opened == 0) {
            if (file_open(file, path, flags) < 0)
                return -1;

            return fd;
        }
    }

    // No free descriptor is available.
    return -1;
}
     

int64_t sys_close(int fd) {

	struct file *file = &(current->files->fd_array[fd]);
        if (fd < 0 || fd >= MAX_FILE_NUMBER) {
		return -1;
	}
	if (!file->opened) {
		return ERROR_FILE_NOT_OPEN;
	}

	file->opened = 0;
	return 0;
}

int64_t sys_lseek(int64_t fd, int64_t offset, int64_t whence) {
	int ret;
	struct file *file = &(current->files->fd_array[fd]);
	if (file->lseek == NULL) {
		return -1;
	}
	if (!file->opened) {
		printk("file not opened\n");
		return ERROR_FILE_NOT_OPEN;
	} else {
		if (file->perms & FILE_WRITABLE) {
			ret = file->lseek(file, offset, whence);
		}
	}
	return ret;
}

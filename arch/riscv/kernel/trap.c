#include "stdint.h"
#include "printk.h"
#include "proc.h"
#include "syscall.h"
#include "mm.h"
#include "vm.h"
#include "defs.h"
#include <string.h>

extern char _sramdisk[];

void clock_set_next_event(void);

static void page_fault_error(uint64_t cause, uint64_t sepc, uint64_t stval,
                             const char *reason)
{
    printk("page fault error: %s, cause=%lu, sepc=%lx, stval=%lx\n",
           reason, cause, sepc, stval);

    while (1) {
    }
}

void do_page_fault(struct pt_regs *regs)
{
    uint64_t scause;
    uint64_t stval;

    asm volatile("csrr %0, scause" : "=r"(scause));
    asm volatile("csrr %0, stval" : "=r"(stval));

    uint64_t cause = scause & 0x7fffffffffffffffUL;
    uint64_t bad_address = stval;
    printk("[PF] pid=%lu cause=%lu pc=%lx addr=%lx\n",
       current->pid, cause, regs->sepc, bad_address);

    struct vm_area_struct *vma =
        find_vma(&current->mm, bad_address);

    if (vma == NULL) {
        page_fault_error(cause, regs->sepc, bad_address,
                         "address is outside all VMAs");
    }

    // Check that the VMA permits the access that caused the fault.
    if ((cause == 12 && !(vma->vm_flags & VM_EXEC)) ||
        (cause == 13 && !(vma->vm_flags & VM_READ)) ||
        (cause == 15 && !(vma->vm_flags & VM_WRITE))) {
        page_fault_error(cause, regs->sepc, bad_address,
                         "access not permitted by VMA");
    }

    // Allocate and zero the faulting page.
    uint64_t page_va = PGROUNDDOWN(bad_address);
    void *page = alloc_page();

    if (page == NULL) {
        page_fault_error(cause, regs->sepc, bad_address,
                         "could not allocate page");
    }

    memset(page, 0, PGSIZE);

    // For ELF-backed VMAs, copy the part of the segment that overlaps
    // this page's file-backed range. The rest stays zero-filled.
    if (!(vma->vm_flags & VM_ANON)) {
        uint64_t page_end = page_va + PGSIZE;
        uint64_t file_end = vma->vm_start + vma->vm_filesz;

        uint64_t copy_start =
            (page_va > vma->vm_start) ? page_va : vma->vm_start;
        uint64_t copy_end =
            (page_end < file_end) ? page_end : file_end;

        if (copy_start < copy_end) {
            uint64_t source_offset =
                vma->vm_pgoff + (copy_start - vma->vm_start);
            uint64_t dest_offset = copy_start - page_va;
            uint64_t copy_len = copy_end - copy_start;

            memcpy((char *)page + dest_offset,
                   _sramdisk + source_offset,
                   copy_len);
        }
    }

    // Convert VMA permissions to PTE permissions.
    uint64_t perm = PTE_V | PTE_U;

    if (vma->vm_flags & VM_READ)  perm |= PTE_R;
    if (vma->vm_flags & VM_WRITE) perm |= PTE_W;
    if (vma->vm_flags & VM_EXEC)  perm |= PTE_X;

    // alloc_page() returns a kernel virtual address; create_mapping()
    // expects a physical address.
    uint64_t page_pa = (uint64_t)page - PA2VA_OFFSET;

    create_mapping(current->pgd, page_va, page_pa, PGSIZE, perm);
    printk("[PF] mapped va=%lx pa=%lx perm=%lx\n",
       page_va, page_pa, perm);
    // Leave regs->sepc unchanged so the faulting instruction is retried.
}

void trap_handler(uint64_t scause, uint64_t sepc, struct pt_regs *regs) {
    uint64_t is_interrupt = scause >> 63;
    uint64_t cause = scause & 0x7fffffffffffffffUL;
   
    if (is_interrupt) {
        if (cause == 5) {  // Supervisor timer interrupt
            clock_set_next_event();
            do_timer();
        } else {
            printk("Unexpected interrupt: scause = %lx, sepc = %lx\n",
                   scause, sepc);
        }
        return;
    }

    if (cause == 8) {      // Environment call from U-Mode
        regs->sepc = sepc;

        switch (regs->x[17]) {  // a7: syscall number
        case 64:             // SYS_WRITE
            regs->x[10] = sys_write(
                (unsigned int)regs->x[10],       // a0: fd
                (const char *)regs->x[11],       // a1: buf
                (size_t)regs->x[12]              // a2: count
            );
            break;

        case 172:            // SYS_GETPID
            regs->x[10] = sys_getpid();          // return value in a0
            break;

	case SYS_CLONE:
	   regs->x[10] = do_fork(regs);
	   break;

	case 63:          //SYS_READ
	    regs->x[10] = sys_read(
               (unsigned int)regs->x[10],
	       (char *)regs->x[11],
		(size_t)regs->x[12]
	    );
	    break;

	case 56: //SYS_OPENAT
	    regs->x[10] = sys_openat(
		(int)regs->x[10],
		(const char *)regs->x[11],
		(int)regs->x[12],
		);
		break;

	case 57:  //SYS_CLOSE
	    regs->x[10] = sys_close(
		(int)regs->x[10]
		);
		break;

	case 62: //SYS_LSEEK
	    regs->x[10] = sys_lseek(
		(int)regs->x[10],
		(int)regs->x[11],
		(int)regs->x[12]
		);
		break;

        default:
            printk("Unknown syscall: %lu\n", regs->x[17]);
            regs->x[10] = (uint64_t)-1;
            break;
        }

        regs->sepc += 4;     // skip the ecall instruction
        return;
    }
    if (cause == 12 || cause == 13 || cause == 15) {
	regs->sepc = sepc;
	do_page_fault(regs);
	return;
    }
    uint64_t stval;
    asm volatile("csrr %0, stval" : "=r"(stval));
    printk("Unexpected trap: scause = %lx, sepc = %lx\n", scause, sepc);
    while (1) { }
}

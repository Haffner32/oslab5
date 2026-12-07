#include "mm.h"
#include "defs.h"
#include "proc.h"
#include "stdlib.h"
#include "printk.h"
#include "vm.h"
#include <string.h>
#include "elf.h"

extern void __dummy();
extern char _sramdisk[];
extern char _eramdisk[];
extern uint64_t swapper_pg_dir[];
extern void __switch_to(struct task_struct *prev,
struct task_struct *next);

struct task_struct *idle;           // idle process
struct task_struct *current;        // 指向当前运行线程的 task_struct
struct task_struct *task[NR_TASKS]; // 线程数组，所有的线程都保存在此
uint64_t nr_tasks;

static uint64_t get_user_sstatus(void) {
     uint64_t sstatus;
     asm volatile("csrr %0, sstatus" : "=r"(sstatus));

     sstatus &= ~(1UL << 8);   // SPP = 0: sret returns to U-Mode
     sstatus |=  (1UL << 18);  // SUM = 1: S-Mode may access user pages
     return sstatus;
}

void schedule(void) {
     while (1) {
         uint64_t max_counter = 0;
         struct task_struct *next = idle;

        //Find the task with the largest counter
         for (int i = 1; i < nr_tasks; i++) {
             if (task[i]->state == TASK_RUNNING &&
                 task[i]->counter > max_counter) {
                 max_counter = task[i]->counter;
                 next = task[i];
             }
         }

        //Switch to the thread with the largest counter
         if (max_counter > 0) {
            switch_to(next);
            return;
         }
        
        //If every threads counter is 0, set counter to its priority
         for (int i = 1; i < nr_tasks; i++) {
             if (task[i]->state == TASK_RUNNING) {
                 task[i]->counter = task[i]->priority;
             }
         }
     }
}



void do_timer(void) {
    if (current == idle || current->counter == 0) {
        schedule();
        return;
    }

    current->counter--;

    if (current->counter == 0) {
       schedule();
    }
}


void switch_to(struct task_struct *next) {
    if (current == next) {
        return;
    }
    printk("switch to [PID = %d PRIORITY = %d COUNTER = %d]\n",
           next->pid, next->priority, next->counter);

    struct task_struct *prev = current;
    current = next;

    register uint64_t probe asm("s2") = 0xA5A50000UL | prev->pid;
    asm volatile("" : "+r"(probe));
    __switch_to(prev, next);

    asm volatile("" : "+r"(probe));
    printk("Resumed PID %d; probe = %lx\n", prev->pid, probe);

}

void task_init() {
    srand(2024);

    idle = (struct task_struct *) kalloc();
    if (idle == 0) {
        printk("task_init: failed to allocate idle task\n");
        return;
    }
    idle->state = TASK_RUNNING;
    idle->counter = 0;
    idle->priority = 0;
    idle->pid = 0;
    idle->pgd = swapper_pg_dir;

    current = idle;
    task[0] = idle;	

    //_sramdisk now points to the ELF file, rather than a raw executable.
    Elf64_Ehdr *ehdr = (Elf64_Ehdr *)_sramdisk;
    Elf64_Phdr *phdrs =
	(Elf64_Phdr *)(_sramdisk + ehdr->e_phoff);

    nr_tasks = 2;
    for (int i = 1; i < nr_tasks; i++) {
         task[i] = (struct task_struct *)kalloc();
         if (task[i] == 0) {
            printk("task_init: failed to allocate task\n");
            return;
         }

        task[i]->mm.mmap = NULL;
	task[i]->pgd = (uint64_t *)alloc_page();

	if (task[i]->pgd == NULL) {
    		printk("alloc_page failed for task %d\n", i);
    		while (1) { }
	}

	printk("copy pgd: dst=%lx src=%lx len=%lx\n",
       		(uint64_t)task[i]->pgd,
       		(uint64_t)swapper_pg_dir,
       		(uint64_t)PGSIZE);
         memcpy(task[i]->pgd, swapper_pg_dir, PGSIZE);

         task[i]->state = TASK_RUNNING;
         task[i]->counter = 0;
         task[i]->priority = 
             rand() % (PRIORITY_MAX - PRIORITY_MIN + 1) + PRIORITY_MIN;
         task[i]->pid = i;
         task[i]->thread.ra = (uint64_t)__dummy;
         task[i]->thread.sp = (uint64_t)task[i] + PGSIZE;

         task[i]->thread.sepc = ehdr->e_entry;
         task[i]->thread.sstatus = get_user_sstatus();
         task[i]->thread.sscratch = USER_END;

         // Load each PT_Load segment into private physical memory, map it at its specified
         // user virtual address and zero its BSS.
         for (int j = 0; j < ehdr->e_phnum; j++) {
            Elf64_Phdr *phdr = &phdrs[j];

    	    if (phdr->p_type != PT_LOAD || phdr->p_memsz == 0) {
        	continue;
    	    }

    	    uint64_t vm_flags = 0;

    	    if (phdr->p_flags & PF_R) vm_flags |= VM_READ;
    	    if (phdr->p_flags & PF_W) vm_flags |= VM_WRITE;
    	    if (phdr->p_flags & PF_X) vm_flags |= VM_EXEC;

    	    if (do_mmap(&task[i]->mm,
                	phdr->p_vaddr,
                	phdr->p_memsz,
                	phdr->p_offset,
                	phdr->p_filesz,
                	vm_flags) == 0) {
        	printk("task_init: failed to create ELF VMA\n");
        	return;
    	    }
        }

        // Give each task a private user stack at the top of user space.
        if (do_mmap(&task[i]->mm,
            	    USER_END - PGSIZE,
            	    PGSIZE,
            	    0,
            	    0,
            	    VM_ANON | VM_READ | VM_WRITE) == 0) {
    	    printk("task_init: failed to create stack VMA\n");
    	    return;
	}

     }

    printk("...task_init done!\n");
}

#if TEST_SCHED
#define MAX_OUTPUT ((NR_TASKS - 1) * 10)
char tasks_output[MAX_OUTPUT];
int tasks_output_index = 0;
char expected_output[] = "2222222222111111133334222222222211111113";
#include "sbi.h"
#endif

void dummy() {
    uint64_t MOD = 1000000007;
    uint64_t auto_inc_local_var = 0;
    int last_counter = -1;
    while (1) {
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
            if (current->counter == 1) {
                --(current->counter);   // forced the counter to be zero if this thread is going to be scheduled
            }                           // in case that the new counter is also 1, leading the information not printed.
            last_counter = current->counter;
            auto_inc_local_var = (auto_inc_local_var + 1) % MOD;
            printk("[PID = %d] is running. auto_inc_local_var = %d\n", current->pid, auto_inc_local_var);
            #if TEST_SCHED
            tasks_output[tasks_output_index++] = current->pid + '0';
            if (tasks_output_index == MAX_OUTPUT) {
                for (int i = 0; i < MAX_OUTPUT; ++i) {
                    if (tasks_output[i] != expected_output[i]) {
                        printk("\033[31mTest failed!\033[0m\n");
                        printk("\033[31m    Expected: %s\033[0m\n", expected_output);
                        printk("\033[31m    Got:      %s\033[0m\n", tasks_output);
                        sbi_system_reset(SBI_SRST_RESET_TYPE_SHUTDOWN, SBI_SRST_RESET_REASON_NONE);
                    }
                }
                printk("\033[32mTest passed!\033[0m\n");
                printk("\033[32m    Output: %s\033[0m\n", expected_output);
                sbi_system_reset(SBI_SRST_RESET_TYPE_SHUTDOWN, SBI_SRST_RESET_REASON_NONE);
            }
            #endif
        }
    }
}

struct vm_area_struct *find_vma(struct mm_struct *mm, uint64_t addr) {

    if  (mm == NULL) {
	return NULL;
    }

    for (struct vm_area_struct *vma = mm->mmap;
         vma != NULL;
         vma = vma->vm_next) {
        if (vma->vm_start <= addr && addr < vma->vm_end) {
           return vma;
         }
      }

     return NULL;
}

uint64_t do_mmap(struct mm_struct *mm, uint64_t addr, uint64_t len,
                 uint64_t vm_pgoff, uint64_t vm_filesz, uint64_t flags)
{
    if (mm == NULL || len == 0 || addr + len < addr) {
        return 0;
    }

    struct vm_area_struct *vma =
        (struct vm_area_struct *)kalloc();

    if (vma == NULL) {
        return 0;
    }

    vma->vm_mm = mm;
    vma->vm_start = addr;
    vma->vm_end = addr + len;
    vma->vm_flags = flags;
    vma->vm_pgoff = vm_pgoff;
    vma->vm_filesz = vm_filesz;

    // Insert at the head of the VMA list.
    vma->vm_prev = NULL;
    vma->vm_next = mm->mmap;

    if (mm->mmap != NULL) {
        mm->mmap->vm_prev = vma;
    }

    mm->mmap = vma;

    return addr;
}

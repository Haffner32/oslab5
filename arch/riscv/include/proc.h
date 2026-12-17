#ifndef __PROC_H__
#define __PROC_H__

#include "stdint.h"

#if TEST_SCHED
#define NR_TASKS (1 + 4)    // 测试时线程数量
#else
#define NR_TASKS (1 + 1)   // 用于控制最大线程数量（idle 线程 + 31 内核线程）
#endif

#define TASK_RUNNING 0      // 为了简化实验，所有的线程都只有一种状态

#define PRIORITY_MIN 1
#define PRIORITY_MAX 10

#define VM_ANON 0x1
#define VM_READ 0x2
#define VM_WRITE 0X4
#define VM_EXEC 0x8

extern uint64_t nr_tasks;
struct mm_struct;

struct vm_area_struct {
    struct mm_struct *vm_mm;
    uint64_t vm_start;
    uint64_t vm_end;
    struct vm_area_struct *vm_next;
    struct vm_area_struct *vm_prev;
    uint64_t vm_flags;
    uint64_t vm_pgoff;
    uint64_t vm_filesz;
};

struct mm_struct {
    struct vm_area_struct *mmap;
};

struct pt_regs {
    uint64_t x[32];
    uint64_t sepc;
    uint64_t sstatus;
};

uint64_t do_fork(struct pt_regs *regs);

/* 线程状态段数据结构 */
struct thread_struct {
    uint64_t ra;
    uint64_t sp;
    uint64_t s[12];
    uint64_t sepc, sstatus, sscratch;
};

/* 线程数据结构 */
struct task_struct {
    uint64_t state;     // 线程状态
    uint64_t counter;   // 运行剩余时间
    uint64_t priority;  // 运行优先级 1 最低 10 最高
    uint64_t pid;       // 线程 id

    struct thread_struct thread;
    uint64_t *pgd; //User-mode page table
    struct mm_struct mm;
    struct files_struct *files;
};

extern struct task_struct *current;

/* 线程初始化，创建 NR_TASKS 个线程 */
void task_init();

/* 在时钟中断处理中被调用，用于判断是否需要进行调度 */
void do_timer();

/* 调度程序，选择出下一个运行的线程 */
void schedule();

/* 线程切换入口函数 */
void switch_to(struct task_struct *next);

/* dummy funciton: 一个循环程序，循环输出自己的 pid 以及一个自增的局部变量 */
void dummy();

struct vm_area_struct *find_vma(struct mm_struct *mm, uint64_t addr);

uint64_t do_mmap(struct mm_struct *mm, uint64_t addr, uint64_t len,
                 uint64_t vm_pgoff, uint64_t vm_filesz, uint64_t flags);

#endif

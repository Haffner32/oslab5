#ifndef __VM_H__
#define __VM_H__

#include "stdint.h"
#include "defs.h"  // provides PA2VA_OFFSET

extern uint64_t early_pgtbl[512];
extern uint64_t swapper_pg_dir[512];

void create_mapping(uint64_t *pgtbl, uint64_t va, uint64_t pa,
                    uint64_t sz, uint64_t perm);

#define PTE_V          (1UL << 0)
#define PTE_R          (1UL << 1)
#define PTE_W          (1UL << 2)
#define PTE_X          (1UL << 3)
#define PTE_U          (1UL << 4)
#define PTE_RWX_MASK   (PTE_R | PTE_W | PTE_X)
#define PTE_PPN_MASK   ((1UL << 44) - 1)

#define VA2PA(va) ((uint64_t)(va) - PA2VA_OFFSET)

#endif

#include <stdint.h>
#include <string.h>
#include "defs.h"
#include "mm.h"
#include "printk.h"
#include "vm.h"

/* early_pgtbl: used by setup_vm to map 1 GiB */
uint64_t early_pgtbl[512] __attribute__((__aligned__(0x1000)));
uint64_t swapper_pg_dir[512] __attribute__((__aligned__(0x1000)));

extern char _stext[], _etext[], _srodata[], _erodata[];

#define EARLY_PERM (PTE_V | PTE_R | PTE_W | PTE_X)
#define EARLY_PAGE (1UL << 30) // 1GiB

void setup_vm() {
    /* 
     * 1. Since this is a 1 GiB mapping, no multi-level page table is needed.
     * 2. Divide the 64-bit VA as follows: | high bit | 9 bit | 30 bit |
     *     The high bits can be ignored.
     *     The middle 9 bits are the index into early_pgtbl.
     *     The low 30 bits are the offset within the region. Note that 30 = 9 + 9 + 12,
     *     so we only use the root page table, with each root entry corresponding to a 1 GiB region.
     * 3. Set the Page Table Entry permission bits V | R | W | X to 1.
    **/

    //Clear all root page-table entries
    memset(early_pgtbl, 0, sizeof(early_pgtbl));

    //Map the 1 Gib region starting at  0x80000000 with identity mapping.
    uint64_t pa = PHY_START;
    uint64_t identity_va = PHY_START;
    uint64_t identity_index = (identity_va >> 30) & 0x1ff;

    //Map it to the kernel's high virtual address region
    uint64_t direct_va = VM_START;
    uint64_t direct_index = (direct_va >> 30) & 0x1ff;

   //For 1 Gib leaf entry, physical base address goes in PPN[2]
    uint64_t pte = ((pa >> 12) << 10) | EARLY_PERM;

   // early_pgtbl[identity_index] = pte;
    early_pgtbl[direct_index] = pte;
}

void setup_vm_final() {
    memset(swapper_pg_dir, 0x0, PGSIZE);

    // No OpenSBI mapping required

    // mapping kernel text X|-|R|V
    create_mapping(swapper_pg_dir,
                   (uint64_t)_stext,
                   PHY_START + ((uint64_t)_stext - VM_START),
                   (uint64_t)_etext - (uint64_t)_stext,
                   PTE_V | PTE_R | PTE_X);

    // mapping kernel rodata -|-|R|V
    create_mapping(swapper_pg_dir,
                   (uint64_t)_srodata,
                   PHY_START + ((uint64_t)_srodata - VM_START),
                   (uint64_t)_erodata - (uint64_t)_srodata,
                   PTE_V | PTE_R);
    
    // mapping other memory -|W|R|V
    uint64_t rw_start = PGROUNDUP((uint64_t)_erodata);
    uint64_t rw_pa = rw_start - PA2VA_OFFSET;
    uint64_t rw_size = (PHY_END + PA2VA_OFFSET) - rw_start;

    create_mapping(swapper_pg_dir, rw_start, rw_pa, rw_size,
               PTE_V | PTE_R | PTE_W);

    // create mapping for Virtio device
    create_mapping(swapper_pg_dir, io_to_virt(VIRTIO_START), VIRTIO_START, VIRTIO_SIZE * VIRTIO_COUNT, PTE_W | PTE_R | PTE_V);
    
    // set satp with swapper_pg_dir

    // YOUR CODE HERE
    uint64_t root_pa = (uint64_t)swapper_pg_dir - PA2VA_OFFSET;
    uint64_t satp_value = (8UL << 60) | (root_pa >> 12);
    asm volatile("csrw satp, %0" :: "r"(satp_value) : "memory");

    // flush TLB
    asm volatile("sfence.vma zero, zero");
    return;
}

void create_mapping(uint64_t *pgtbl, uint64_t va, uint64_t pa, uint64_t sz, uint64_t perm) {
    /*
     * pgtbl is the base address of the root page table.
     * va and pa are the virtual and physical addresses to map.
     * sz is the mapping size, in bytes.
     * perm is the mapping permission (the low 8 bits of the page-table entry).
     *
     * You may use kalloc() to allocate a page for a page-table directory when creating
     * multi-level page tables.
     * You may use the V bit to check whether a page-table entry exists.
    **/
    if (sz == 0)
        return;

    // The virtual and physical ranges must have the same offset within a page.
    uint64_t offset = va & (PGSIZE - 1);
    if ((pa & (PGSIZE - 1)) != offset)
        return;

    // Map every 4 KiB page touched by the requested range.
    uint64_t va_page = va - offset;
    uint64_t pa_page = pa - offset;
    uint64_t pages = (offset + sz + PGSIZE - 1) / PGSIZE;

    uint64_t *root = pgtbl;
    for (uint64_t n = 0; n < pages; n++) {
        uint64_t *table = root;
        uint64_t vpn2 = (va_page >> 30) & 0x1ff;
        uint64_t vpn1 = (va_page >> 21) & 0x1ff;
        uint64_t vpn0 = (va_page >> 12) & 0x1ff;

        // Walk the level-2 and level-1 entries, allocating tables as needed.
        uint64_t indices[2] = { vpn2, vpn1 };

        for (int level = 0; level < 2; level++) {
            uint64_t *entry = &table[indices[level]];

            if (!(*entry & PTE_V)) {
                uint64_t *next = (uint64_t *)kalloc();
                if (next == 0) {
                    printk("create_mapping: kalloc failed\n");
                    return; // Prefer your project's panic routine here, if it has one.
                }

                memset(next, 0, PGSIZE);

                // PTEs contain physical page numbers. kalloc() returned a VA.
                uint64_t next_pa = (uint64_t)next - PA2VA_OFFSET;
                *entry = ((next_pa >> 12) << 10) | PTE_V;
            } else if (*entry & PTE_RWX_MASK) {
                // An intermediate entry must point to another page table,
                // not be a leaf mapping.
                printk("create_mapping: unexpected leaf entry\n");
                return;
            }

            // Decode the child table's physical address, then convert it to a VA
            // so the kernel can access the table while building the mapping.
            uint64_t child_pa = ((*entry >> 10) & PTE_PPN_MASK) << 12;
            table = (uint64_t *)(child_pa + PA2VA_OFFSET);
        }

        // Install the level-0 leaf PTE for this 4 KiB page.
        table[vpn0] = ((pa_page >> 12) << 10) | (perm & 0xff);

        va_page += PGSIZE;
        pa_page += PGSIZE;
    }
}

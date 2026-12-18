#include "fat32.h"
#include "printk.h"
#include "virtio.h"
#include "string.h"
#include "mbr.h"
#include "mm.h"

struct fat32_bpb fat32_header;
struct fat32_volume fat32_volume;

uint8_t fat32_buf[VIRTIO_BLK_SECTOR_SIZE];
uint8_t fat32_table_buf[VIRTIO_BLK_SECTOR_SIZE];

uint64_t cluster_to_sector(uint64_t cluster) {
    return (cluster - 2) * fat32_volume.sec_per_cluster + fat32_volume.first_data_sec;
}

uint32_t next_cluster(uint64_t cluster) {
    uint64_t fat_offset = cluster * 4;
    uint64_t fat_sector = fat32_volume.first_fat_sec + fat_offset / VIRTIO_BLK_SECTOR_SIZE;
    virtio_blk_read_sector(fat_sector, fat32_table_buf);
    int index_in_sector = fat_offset % (VIRTIO_BLK_SECTOR_SIZE / sizeof(uint32_t));
    return *(uint32_t*)(fat32_table_buf + index_in_sector);
}

void fat32_init(uint64_t lba, uint64_t size) {
    virtio_blk_read_sector(lba, (void*)&fat32_header);
    fat32_volume.first_fat_sec = lba + fat32_header.rsvd_sec_cnt;
    fat32_volume.sec_per_cluster = 1;
    fat32_volume.first_data_sec = first_fat_sec + fat32_header.num_fats * fat32_header.fat_sz32;
    fat32_volume.fat_sz = fat32_header.fat_sz32;
}

int is_fat32(uint64_t lba) {
    virtio_blk_read_sector(lba, (void*)&fat32_header);
    if (fat32_header.boot_sector_signature != 0xaa55) {
        return 0;
    }
    return 1;
}

int next_slash(const char* path) {  // util function to be used in fat32_open_file
    int i = 0;
    while (path[i] != '\0' && path[i] != '/') {
        i++;
    }
    if (path[i] == '\0') {
        return -1;
    }
    return i;
}

void to_upper_case(char *str) {     // util function to be used in fat32_open_file
    for (int i = 0; str[i] != '\0'; i++) {
        if (str[i] >= 'a' && str[i] <= 'z') {
            str[i] -= 32;
        }
    }
}

struct fat32_file fat32_open_file(const char *path) {
    struct fat32_file result = {0};

    // Find the filename after the last slash.
    const char *name = path;
    for (const char *p = path; *p != '\0'; p++) {
        if (*p == '/')
            name = p + 1;
    }

    // FAT short names are space-padded to 8 bytes.
    // This lab uses names without extensions.
    uint8_t short_name[8];
    for (int i = 0; i < 8; i++)
        short_name[i] = ' ';

    int i = 0;
    while (name[i] != '\0' && i < 8) {
        char c = name[i];
        if (c >= 'a' && c <= 'z')
            c -= 'a' - 'A';
        short_name[i] = (uint8_t)c;
        i++;
    }

    uint32_t root_cluster = fat32_header.root_clus;
    uint64_t root_sector = cluster_to_sector(root_cluster);
    uint8_t sector_buf[VIRTIO_BLK_SECTOR_SIZE];

    virtio_blk_read_sector(root_sector, sector_buf);

    struct fat32_dir_entry *entries =
        (struct fat32_dir_entry *)sector_buf;

    for (uint32_t i = 0; i < FAT32_ENTRY_PER_SECTOR; i++) {
        if (entries[i].name[0] == 0x00)
            break; // No more entries
        if (entries[i].name[0] == 0xE5)
            continue; // Deleted entry

        if (memcmp(entries[i].name, short_name, 8) == 0) {
            result.cluster =
                ((uint32_t)entries[i].starthi << 16) |
                entries[i].startlow;
            result.dir.cluster = root_cluster;
            result.dir.index = i;
            return result;
        }
    }

    // cluster == 0 indicates that the file was not found.
    return result;
}

int64_t fat32_lseek(struct file* file, int64_t offset, uint64_t whence) {
    if (whence == SEEK_SET) {
        file->cfo = 0/* to calculate */;
    } else if (whence == SEEK_CUR) {
        file->cfo = 0/* to calculate */;
    } else if (whence == SEEK_END) {
        /* Calculate file length */
        file->cfo = 0/* to calculate */;
    } else {
        printk("fat32_lseek: whence not implemented\n");
        while (1);
    }
    return file->cfo;
}

uint64_t fat32_table_sector_of_cluster(uint32_t cluster) {
    return fat32_volume.first_fat_sec + cluster / (VIRTIO_BLK_SECTOR_SIZE / sizeof(uint32_t));
}

int64_t fat32_read(struct file* file, void* buf, uint64_t len) {
    /* todo: read content to buf, and return read length */
    return 0;
}

int64_t fat32_write(struct file* file, const void* buf, uint64_t len) {
    /* todo: fat32_write */
    return 0;
}

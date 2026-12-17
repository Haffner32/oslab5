#ifndef __STRING_H__
#define __STRING_H__

#include "stdint.h"

void *memset(void *, int, uint64_t);
void *memcpy(void *, const void *, uint64_t);
int memcmp(const void *a, const void *b, uint64_t n);
uint64_t strlen(const char *s);
#endif

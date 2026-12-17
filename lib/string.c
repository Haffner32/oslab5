#include "string.h"
#include "stdint.h"

void *memset(void *dest, int c, uint64_t n) {
    char *s = (char *)dest;
    for (uint64_t i = 0; i < n; ++i) {
        s[i] = c;
    }
    return dest;
}

void *memcpy(void *dst, const void *src, uint64_t n)
{
    unsigned char *d = dst;
    const unsigned char *s = src;

    for (uint64_t i = 0; i < n; i++) {
        d[i] = s[i];
    }

    return dst;
}

int memcmp(const void *a, const void *b, uint64_t n)
{
    const unsigned char *x = a;
    const unsigned char *y = b;

    for (uint64_t i = 0; i < n; i++) {
        if (x[i] != y[i])
            return (int)x[i] - (int)y[i];
    }
    return 0;
}

uint64_t strlen(const char *s)
{
    uint64_t n = 0;
    while (s[n] != '\0')
        n++;
    return n;
}

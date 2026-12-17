/*
 * The macOS port, rewritten from the Ghidra output of legacy-encoder.exe.
 * SetConsoleTitleA is Windows only and not needed, so it is dropped.
 */
#include <stdio.h>

static unsigned int legacy_hash(const char *s)
{
    unsigned int h = 0x1505; /* 5381, constant found in Ghidra */
    while (*s) {
        h = (h * 33) ^ (unsigned char)*s++;
    }
    return h;
}

int main(int argc, char **argv)
{
    if (argc != 2) {
        printf("Usage: legacy-encoder <customer-name>\n");
        return 1;
    }

    printf("Customer code: %08X\n", legacy_hash(argv[1]));
    return 0;
}

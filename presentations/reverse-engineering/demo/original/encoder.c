/*
 * The "legacy" Windows tool. In the story, this source code is lost.
 * Build it once as a stripped .exe, then only look at the .exe.
 */
#include <stdio.h>
#include <windows.h>

static unsigned int legacy_hash(const char *s)
{
    unsigned int h = 5381;
    while (*s) {
        h = (h * 33) ^ (unsigned char)*s++;
    }
    return h;
}

int main(int argc, char **argv)
{
    SetConsoleTitleA("Legacy Encoder 1.0");

    if (argc != 2) {
        printf("Usage: legacy-encoder <customer-name>\n");
        return 1;
    }

    printf("Customer code: %08X\n", legacy_hash(argv[1]));
    return 0;
}

#include "../include/myfilefunctions.h"
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

int wordCount(FILE* file, int* lines, int* words, int* chars) {
    if (!file) return -1;
    *lines = *words = *chars = 0;
    int c, in_word = 0;
    while ((c = fgetc(file)) != EOF) {
        (*chars)++;
        if (c == '\n') (*lines)++;
        if (isspace(c)) {
            if (in_word) in_word = 0;
        } else {
            if (!in_word) {
                (*words)++;
                in_word = 1;
            }
        }
    }
    rewind(file);
    return 0;
}

int mygrep(FILE* fp, const char* search_str, char*** matches) {
    if (!fp || !search_str) return -1;
    size_t cap = 5, count = 0;
    *matches = malloc(cap * sizeof(char*));
    if (!*matches) return -1;

    char buffer[256];
    while (fgets(buffer, sizeof(buffer), fp)) {
        if (strstr(buffer, search_str)) {
            if (count == cap) {
                cap *= 2;
                *matches = realloc(*matches, cap * sizeof(char*));
            }
            (*matches)[count] = strdup(buffer);
            count++;
        }
    }
    rewind(fp);
    return (int)count;
}


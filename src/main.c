#include <stdio.h>
#include <stdlib.h>
#include "../include/mystrfunctions.h"
#include "../include/myfilefunctions.h"

int main() {
    printf("--- Testing String Functions ---\n");
    char s1[100] = "Hello";
    char s2[100] = " World";
    printf("mystrlen = %d\n", mystrlen(s1));

    mystrcat(s1, s2);
    printf("After mystrcat: %s\n", s1);

    char copy[100];
    mystrcpy(copy, s1);
    printf("After mystrcpy: %s\n", copy);

    char ncopy[100];
    mystrncpy(ncopy, s1, 5);
    printf("After mystrncpy: %s\n", ncopy);

    printf("\n--- Testing File Functions ---\n");
    FILE *f = fopen("test.txt", "w");
    fprintf(f, "This is a test line\nAnother line with test\n");
    fclose(f);

    f = fopen("test.txt", "r");
    int lines, words, chars;
    wordCount(f, &lines, &words, &chars);
    printf("File has %d lines, %d words, %d chars\n", lines, words, chars);

    char **matches;
    int count = mygrep(f, "test", &matches);
    printf("Found %d matches:\n", count);
    for (int i = 0; i < count; i++) {
        printf("%s", matches[i]);
        free(matches[i]);
    }
    free(matches);
    fclose(f);

    return 0;
}


#ifndef MYFILEFUNCTIONS_H
#define MYFILEFUNCTIONS_H

#include <stdio.h>

// Count the number of lines, words and characters in a file
int wordCount(FILE* file, int* lines, int* words, int* chars);

// Search for lines containing search_str
int mygrep(FILE* fp, const char* search_str, char*** matches);

#endif


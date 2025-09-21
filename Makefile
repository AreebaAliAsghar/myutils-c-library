# Makefile for Feature-3: Static Library Build

CC = gcc
CFLAGS = -Iinclude -Wall -Wextra -g
SRC_DIR = src
OBJ_DIR = obj
BIN_DIR = bin
LIB_DIR = lib

# Source and object files
SRCS = $(wildcard $(SRC_DIR)/*.c)
OBJS = $(patsubst $(SRC_DIR)/%.c,$(OBJ_DIR)/%.o,$(SRCS))

UTIL_OBJS = $(OBJ_DIR)/mystrfunctions.o $(OBJ_DIR)/myfilefunctions.o
MAIN_OBJ  = $(OBJ_DIR)/main.o

# Targets
.PHONY: all clean dirs

all: client client_static

dirs:
	mkdir -p $(OBJ_DIR) $(BIN_DIR) $(LIB_DIR)

# Compile rule
$(OBJ_DIR)/%.o: $(SRC_DIR)/%.c | dirs
	$(CC) $(CFLAGS) -c $< -o $@

# Build direct client (from Feature-2)
client: $(UTIL_OBJS) $(MAIN_OBJ) | dirs
	$(CC) -o $(BIN_DIR)/client $(UTIL_OBJS) $(MAIN_OBJ)

# Build static library from utility objects
$(LIB_DIR)/libmyutils.a: $(UTIL_OBJS) | dirs
	ar rcs $@ $(UTIL_OBJS)
	ranlib $@    # optional, but safe

# Build client linked against static library
client_static: $(MAIN_OBJ) $(LIB_DIR)/libmyutils.a | dirs
	$(CC) -o $(BIN_DIR)/client_static $(MAIN_OBJ) -L$(LIB_DIR) -lmyutils

# Clean build
clean:
	rm -f $(OBJ_DIR)/*.o $(BIN_DIR)/* $(LIB_DIR)/*.a


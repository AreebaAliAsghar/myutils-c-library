# Makefile for Feature-4: build static (.a) and dynamic (.so) libs

CC = gcc
CFLAGS = -Iinclude -Wall -Wextra -g
PICFLAGS = -fPIC
SRC_DIR = src
OBJ_DIR = obj
BIN_DIR = bin
LIB_DIR = lib

SRCS = $(wildcard $(SRC_DIR)/*.c)
OBJS = $(patsubst $(SRC_DIR)/%.c,$(OBJ_DIR)/%.o,$(SRCS))

UTIL_SRCS = $(SRC_DIR)/mystrfunctions.c $(SRC_DIR)/myfilefunctions.c
UTIL_OBJS = $(patsubst $(SRC_DIR)/%.c,$(OBJ_DIR)/%.o,$(UTIL_SRCS))
MAIN_OBJ = $(OBJ_DIR)/main.o

.PHONY: all clean dirs client client_static client_dynamic lib_static lib_shared

all: client_static client_dynamic

dirs:
	mkdir -p $(OBJ_DIR) $(BIN_DIR) $(LIB_DIR)

# compile all objects with PIC (so they can be used for shared library)
$(OBJ_DIR)/%.o: $(SRC_DIR)/%.c | dirs
	$(CC) $(CFLAGS) $(PICFLAGS) -c $< -o $@

# static (legacy) client — links objects directly
client: $(OBJS) | dirs
	$(CC) -o $(BIN_DIR)/client $(OBJS)

# create static library from utility objects
lib_static: $(UTIL_OBJS) | dirs
	ar rcs $(LIB_DIR)/libmyutils.a $(UTIL_OBJS)
	ranlib $(LIB_DIR)/libmyutils.a

# create shared library (dynamic)
lib_shared: $(UTIL_OBJS) | dirs
	$(CC) -shared -o $(LIB_DIR)/libmyutils.so $(UTIL_OBJS)

# client_static: link main with static lib
client_static: lib_static $(MAIN_OBJ) | dirs
	$(CC) -o $(BIN_DIR)/client_static $(MAIN_OBJ) -L$(LIB_DIR) -lmyutils

# client_dynamic: link main with shared lib (linker prefers .so)
client_dynamic: lib_shared $(MAIN_OBJ) | dirs
	$(CC) -o $(BIN_DIR)/client_dynamic $(MAIN_OBJ) -L$(LIB_DIR) -lmyutils

clean:
	rm -rf $(OBJ_DIR)/*.o $(BIN_DIR)/* $(LIB_DIR)/*


#  MAKEFILE 

CC = gcc
CFLAGS = -Iinclude -Wall -Wextra -g
PICFLAGS = -fPIC
SRC_DIR = src
OBJ_DIR = obj
BIN_DIR = bin
LIB_DIR = lib
MAN_DIR = man/man3

SRCS = $(wildcard $(SRC_DIR)/*.c)
OBJS = $(patsubst $(SRC_DIR)/%.c,$(OBJ_DIR)/%.o,$(SRCS))

UTIL_SRCS = $(SRC_DIR)/mystrfunctions.c $(SRC_DIR)/myfilefunctions.c
UTIL_OBJS = $(patsubst $(SRC_DIR)/%.c,$(OBJ_DIR)/%.o,$(UTIL_SRCS))
MAIN_OBJ = $(OBJ_DIR)/main.o

.PHONY: all clean dirs client client_static client_dynamic lib_static lib_shared install uninstall

# Build everything
all: client client_static client_dynamic

dirs:
	mkdir -p $(OBJ_DIR) $(BIN_DIR) $(LIB_DIR) $(MAN_DIR)

# Compile objects with PIC
$(OBJ_DIR)/%.o: $(SRC_DIR)/%.c | dirs
	$(CC) $(CFLAGS) $(PICFLAGS) -c $< -o $@

# Feature-2: Direct compile
client: $(OBJS) | dirs
	$(CC) -o $(BIN_DIR)/client $(OBJS)

# Feature-3: Static library
lib_static: $(UTIL_OBJS) | dirs
	ar rcs $(LIB_DIR)/libmyutils.a $(UTIL_OBJS)
	ranlib $(LIB_DIR)/libmyutils.a

client_static: lib_static $(MAIN_OBJ) | dirs
	$(CC) -o $(BIN_DIR)/client_static $(MAIN_OBJ) -L$(LIB_DIR) -lmyutils

# Feature-4: Shared library
lib_shared: $(UTIL_OBJS) | dirs
	$(CC) -shared -o $(LIB_DIR)/libmyutils.so $(UTIL_OBJS)

client_dynamic: lib_shared $(MAIN_OBJ) | dirs
	$(CC) -o $(BIN_DIR)/client_dynamic $(MAIN_OBJ) -L$(LIB_DIR) -lmyutils

# Feature-5: Install man pages + executables
install: all
	# executables
	sudo cp bin/client /usr/local/bin/client
	sudo cp bin/client_static /usr/local/bin/client_static
	sudo cp bin/client_dynamic /usr/local/bin/client_dynamic
	# man pages (section 3)
	sudo mkdir -p /usr/local/share/man/man3
	sudo cp man/man3/*.3 /usr/local/share/man/man3/
	sudo gzip -f /usr/local/share/man/man3/*.3
	@echo "Installed clients and man pages."

uninstall:
	sudo rm -f /usr/local/bin/client /usr/local/bin/client_static /usr/local/bin/client_dynamic
	sudo rm -f /usr/local/share/man/man3/*.3.gz
	@echo "Uninstalled executables and man pages."

clean:
	rm -rf $(OBJ_DIR)/*.o $(BIN_DIR)/* $(LIB_DIR)/*


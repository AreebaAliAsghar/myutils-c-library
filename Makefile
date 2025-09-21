CC = gcc
CFLAGS = -Iinclude -Wall
SRC = src
OBJ = obj
BIN = bin
TARGET = $(BIN)/client
OBJECTS = $(OBJ)/mystrfunctions.o $(OBJ)/myfilefunctions.o $(OBJ)/main.o

all: $(TARGET)

$(TARGET): $(OBJECTS)
	$(CC) -o $@ $^

$(OBJ)/%.o: $(SRC)/%.c
	$(CC) $(CFLAGS) -c $< -o $@

clean:
	rm -f $(OBJ)/*.o $(BIN)/*


MAKEFLAGS += --no-builtin-rules
.SUFFIXES:

# Set OS - uncomment the one you want
#OS = LINUX
OS = WINDOWS
#OS = MACOSX
#OS = BSD

CC = gcc
CFLAGS = -O2 -Wall

# Windows build
ifeq ($(OS),WINDOWS)
TARGET = teensy_loader_cli.exe
DEFINES = -DUSE_WIN32
LIBS = -lhid -lsetupapi -lwinmm
endif

# Linux build
ifeq ($(OS),LINUX)
TARGET = teensy_loader_cli
DEFINES = -DUSE_LIBUSB
LIBS = -lusb
endif

# Default target
all: $(TARGET)

$(TARGET): teensy_loader_cli.c
	$(CC) $(CFLAGS) -s $(DEFINES) -o $(TARGET) teensy_loader_cli.c $(LIBS)

clean:
	rm -f teensy_loader_cli teensy_loader_cli.exe*

.PHONY: all clean
# Flight Control System - Makefile
#
# Build automation for the Flight Control System simulation
#
# Usage:
#   make          - Build debug version
#   make debug    - Build debug version
#   make release  - Build release version
#   make clean    - Clean build artifacts
#   make run      - Build and run debug version
#   make runrel   - Build and run release version
#   make help     - Show this help

.PHONY: all debug release clean run runrel help distclean

# Project settings
PROJECT = flight_control
GPR_FILE = flight_control.gpr
BIN_DIR = bin
OBJ_DIR = obj

# Default target
all: debug

# Debug build
debug:
	@echo "Building debug version..."
	gprbuild -P $(GPR_FILE) -XBUILD=debug -j0
	@echo "Build complete: $(BIN_DIR)/$(PROJECT)"

# Release build
release:
	@echo "Building release version..."
	gprbuild -P $(GPR_FILE) -XBUILD=release -j0
	@echo "Build complete: $(BIN_DIR)/$(PROJECT)"

# Clean build artifacts
clean:
	@echo "Cleaning build artifacts..."
	gprclean -P $(GPR_FILE) -XBUILD=debug 2>/dev/null || true
	gprclean -P $(GPR_FILE) -XBUILD=release 2>/dev/null || true
	rm -rf $(OBJ_DIR)/debug $(OBJ_DIR)/release
	@echo "Clean complete."

# Full clean including binaries
distclean: clean
	@echo "Removing all generated files..."
	rm -rf $(BIN_DIR)/* $(OBJ_DIR)/*
	@echo "Distclean complete."

# Build and run (debug)
run: debug
	@echo "Running simulation..."
	@echo "========================"
	./$(BIN_DIR)/$(PROJECT)

# Build and run (release)
runrel: release
	@echo "Running simulation (release)..."
	@echo "================================"
	./$(BIN_DIR)/$(PROJECT)

# Show help
help:
	@echo "Flight Control System - Build System"
	@echo ""
	@echo "Available targets:"
	@echo "  make          - Build debug version (default)"
	@echo "  make debug    - Build debug version"
	@echo "  make release  - Build release version"
	@echo "  make clean    - Clean build artifacts"
	@echo "  make distclean- Remove all generated files"
	@echo "  make run      - Build and run debug version"
	@echo "  make runrel   - Build and run release version"
	@echo "  make help     - Show this help"
	@echo ""
	@echo "Requirements:"
	@echo "  - GNAT (Ada compiler)"
	@echo "  - gprbuild"
	@echo "  - GTK3"
	@echo "  - GTKAda"

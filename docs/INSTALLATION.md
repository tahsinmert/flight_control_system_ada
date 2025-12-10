# Installation Guide

This guide covers the installation of all dependencies required to build and run the Flight Control System on macOS.

## Prerequisites

- macOS 11.0 (Big Sur) or later
- Apple Silicon (M1/M2/M3/M4) or Intel Mac
- Xcode Command Line Tools
- Homebrew package manager

## Step 1: Install Xcode Command Line Tools

If not already installed:

```bash
xcode-select --install
```

## Step 2: Install Homebrew

If not already installed:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

For Apple Silicon Macs, add Homebrew to PATH:
```bash
echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
eval "$(/opt/homebrew/bin/brew shellenv)"
```

## Step 3: Install GNAT (Ada Compiler)

### Option A: Using Homebrew (Recommended)

```bash
brew install gnat gprbuild
```

Verify installation:
```bash
gnat --version
gprbuild --version
```

### Option B: Using Alire

Install Alire:
```bash
brew install alire
```

Initialize a workspace:
```bash
alr init --lib my_project
cd my_project
alr with gnat
```

### Option C: GNAT Community Edition

Download from [AdaCore](https://www.adacore.com/download) and follow the installer instructions.

## Step 4: Install GTK3

```bash
brew install gtk+3 cairo pango gdk-pixbuf
```

Verify installation:
```bash
pkg-config --modversion gtk+-3.0
```

Expected output: `3.24.x` or similar.

## Step 5: Install GTKAda

### Option A: Using Alire (Recommended)

```bash
# Create a temporary directory
mkdir -p ~/ada/gtkada-build
cd ~/ada/gtkada-build

# Get GTKAda
alr get gtkada

# Enter the directory and build
cd gtkada_*
alr build
```

### Option B: Build from Source

```bash
# Clone the repository
git clone https://github.com/AdaCore/gtkada.git
cd gtkada

# Configure with appropriate prefix
./configure --prefix=/usr/local

# Build
make

# Install (requires sudo)
sudo make install
```

### Option C: Using pre-built packages

Check if GTKAda is available through your GNAT installation:
```bash
gprconfig --show-targets
```

## Step 6: Configure Environment

Add to your `~/.zshrc` or `~/.bashrc`:

```bash
# GTK/Cairo paths for Apple Silicon
export PKG_CONFIG_PATH="/opt/homebrew/lib/pkgconfig:$PKG_CONFIG_PATH"
export DYLD_LIBRARY_PATH="/opt/homebrew/lib:$DYLD_LIBRARY_PATH"

# GTKAda path (if installed manually)
export GPR_PROJECT_PATH="/usr/local/share/gpr:$GPR_PROJECT_PATH"
```

Reload shell:
```bash
source ~/.zshrc
```

## Step 7: Verify Installation

Create a test file `hello_gtk.adb`:

```ada
with Gtk.Main;
with Gtk.Window;

procedure Hello_Gtk is
   Win : Gtk.Window.Gtk_Window;
begin
   Gtk.Main.Init;
   Gtk.Window.Gtk_New (Win);
   Win.Set_Title ("Hello GTK!");
   Win.Set_Default_Size (400, 300);
   Win.Show_All;
   Gtk.Main.Main;
end Hello_Gtk;
```

Create a project file `hello_gtk.gpr`:

```ada
with "gtkada";

project Hello_Gtk is
   for Source_Dirs use (".");
   for Object_Dir use "obj";
   for Exec_Dir use ".";
   for Main use ("hello_gtk.adb");
end Hello_Gtk;
```

Build and run:
```bash
mkdir -p obj
gprbuild -P hello_gtk.gpr
./hello_gtk
```

If a window appears, the installation is complete!

## Troubleshooting

### Problem: "gtkada.gpr" not found

**Solution:**
```bash
# Find where GTKAda is installed
find /usr/local -name "gtkada.gpr" 2>/dev/null
find /opt/homebrew -name "gtkada.gpr" 2>/dev/null

# Add the path to GPR_PROJECT_PATH
export GPR_PROJECT_PATH="/path/to/gtkada/share/gpr:$GPR_PROJECT_PATH"
```

### Problem: Library not found at runtime

**Solution:**
```bash
# Check library paths
otool -L ./your_executable

# Set library path
export DYLD_LIBRARY_PATH="/opt/homebrew/lib:$DYLD_LIBRARY_PATH"
```

### Problem: Linker errors with Cairo/GTK

**Solution:**
```bash
# Ensure pkg-config finds the libraries
pkg-config --libs gtk+-3.0 cairo

# Add to linker flags if needed
export LDFLAGS="-L/opt/homebrew/lib"
export CPPFLAGS="-I/opt/homebrew/include"
```

### Problem: Apple Silicon compatibility issues

**Solution:**
```bash
# Ensure you're using native ARM64 binaries
file $(which gnat)
# Should show: Mach-O 64-bit executable arm64

# If using Rosetta, reinstall native versions
arch -arm64 brew reinstall gnat gprbuild gtk+3
```

### Problem: Permission denied during make install

**Solution:**
```bash
# Use sudo for system-wide installation
sudo make install

# Or install to user directory
./configure --prefix=$HOME/.local
make
make install
export PATH="$HOME/.local/bin:$PATH"
export GPR_PROJECT_PATH="$HOME/.local/share/gpr:$GPR_PROJECT_PATH"
```

## Version Compatibility

| Component | Minimum Version | Recommended |
|-----------|-----------------|-------------|
| macOS | 11.0 (Big Sur) | 14.0 (Sonoma) |
| GNAT | 2021 | 2023/2024 |
| GTK3 | 3.24.0 | 3.24.38+ |
| GTKAda | 22.0 | 24.0 |
| gprbuild | 22.0 | 24.0 |

## Next Steps

After successful installation:

1. Clone or copy the Flight Control System project
2. Navigate to the project directory
3. Build: `make debug`
4. Run: `./bin/flight_control`

## Support

If you encounter issues:

1. Check the [AdaCore community forum](https://forum.adacore.com/)
2. Review [GTKAda documentation](https://docs.adacore.com/gtkada-docs/)
3. Search [Stack Overflow Ada tag](https://stackoverflow.com/questions/tagged/ada)

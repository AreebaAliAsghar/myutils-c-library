# REPORT.md

## Feature-2: Multi-file Project

### Q1: Explain the linking rule in this part's Makefile: `$(TARGET): $(OBJECTS)`.  
This rule defines how the final executable depends on its object files.  
- `$(TARGET)` is the final program (`bin/client`).  
- `$(OBJECTS)` is the list of compiled `.o` files.  
- When any `.o` file changes, `make` rebuilds the executable by running the recipe (linking with gcc).  

**Difference vs linking against a library:**  
- Here, we link directly with `.o` files.  
- With a library, the Makefile would use `-L` (to specify library path) and `-l` (to specify library name). In that case, we don’t pass individual `.o` files, but instead link against a prebuilt archive (`.a`) or shared object (`.so`).  

---

### Q2: What is a git tag and why is it useful? What is the difference between a simple tag and an annotated tag?  
- A **git tag** marks a specific commit with a name, usually for versioning. It’s useful to identify stable releases.  
- **Lightweight (simple) tag:** just a pointer to a commit (no metadata).  
- **Annotated tag:** stored as a full object with message, tagger name, date, and optional GPG signature. It is the preferred type for official releases.  

---

### Q3: What is the purpose of creating a "Release" on GitHub? What is the significance of attaching binaries (like your client executable) to it?  
- A **GitHub Release** provides a stable downloadable version of your project tied to a git tag.  
- It allows you to publish release notes and distribute binaries.  
- Attaching binaries (like `bin/client`) means others can run your program directly without compiling from source. This is how professional software distribution works.  

## Feature-3: Creating and Using a Static Library

### Q1: Compare the Makefile from Part 2 and Part 3. What are the key differences?
- **Part 2 (Multi-file):** The Makefile compiled all `.c` files separately into `.o` files, and then linked them directly together to produce the executable `bin/client`.
- **Part 3 (Static library):** 
  - A new `lib/libmyutils.a` target is introduced that bundles utility object files (`mystrfunctions.o`, `myfilefunctions.o`) into a static archive using `ar rcs`.
  - A new executable `bin/client_static` is built by linking only `main.o` with the static library using `-Llib -lmyutils`.
  - This separates **library code** from the **driver code** and makes the build system more scalable.

---

### Q2: What is the purpose of the `ar` command? Why is `ranlib` often used immediately after it?
- `ar` creates and maintains **static libraries** (`.a` files). It collects multiple object files into a single archive.
- `ranlib` generates an index (table of contents) inside the archive so that the linker can quickly resolve symbols.  
  On modern systems, `ar rcs` already updates the index, but running `ranlib` ensures portability.

---

### Q3: When you run `nm` on your `client_static` executable, are the symbols for functions like `mystrlen` present? What does this tell you about how static linking works?
- Yes, `nm bin/client_static | grep mystrlen` will show `T mystrlen` (or similar), meaning the function code is included inside the executable.
- This confirms that **static linking copies library code into the final binary**, so the program becomes self-contained.  
- The downside is a larger executable size and no sharing between programs, but the upside is portability (the binary does not need external `.so` files).

## Feature-4: Dynamic Library

### Q1: What is Position-Independent Code (-fPIC) and why is it required?
Position-Independent Code (PIC) is compiled so the generated machine instructions can be relocated at runtime—they do not assume a fixed load address. Shared libraries must use PIC because the OS loader may load the same library at different virtual addresses in different processes. `-fPIC` instructs the compiler to emit code suitable for inclusion in a shared object.

### Q2: Explain the difference in file size between static and dynamic clients.
The **static client** contains the machine code of library functions copied into the executable at link time, so its binary is larger. The **dynamic client** contains only references (DT_NEEDED entries) to the shared library; the actual code lives in `libmyutils.so`, so the executable is smaller and code can be shared between processes that use the same .so.

### Q3: What is LD_LIBRARY_PATH and why was it necessary?
`LD_LIBRARY_PATH` is an environment variable that tells the dynamic loader (ld.so) additional directories to search for shared libraries at runtime. Setting `export LD_LIBRARY_PATH=/path/to/project/lib:$LD_LIBRARY_PATH` was necessary because the loader does not know about project-local library directories by default. This shows the loader is responsible for locating and mapping shared objects before program execution; without finding them the program fails to start.

## Feature-5: Creating and Accessing Man Pages

In this feature, I extended the project with proper documentation and an installation workflow.  

### Man Page Content
I created individual **man pages** for the client program and each library function inside `man/man3/`:

- `client.3` → documents the driver program.  
- `mystrlen.3`, `mystrcpy.3`, `mystrncpy.3`, `mystrcat.3` → string utility functions.  
- `wordCount.3`, `mygrep.3` → file utility functions.  

Each page contains the standard groff sections:
- `.TH` (title header)  
- `.SH NAME` (name and one-line description)  
- `.SH SYNOPSIS` (usage / function prototype)  
- `.SH DESCRIPTION` (detailed explanation)  
- `.SH AUTHOR` (my name and email)  

I verified correctness using:
```bash
man -l man/man3/client.3
man -l man/man3/mystrlen.3


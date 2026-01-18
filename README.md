# Http-server-in-Assembly

It is a very basic and simple HTTP server made entirely in 64-bit assembly (x86-64).  
It serves a single `index.html` file over HTTP on port 8080.

---

## Features

- Written completely in **x86-64 assembly**.
- Serves a single static HTML file (`index.html`) over **HTTP/1.1**.
- Handles simple requests from a web browser on **localhost**.
- Tested on **Linux (Kali WSL)** on **Intel processor**.

---

## Requirements

- `nasm` (Netwide Assembler)
- `ld` (GNU linker)
- Linux environment (64-bit)
- `index.html` file in the **same directory** as the executable

---

## Building the executable

```bash
nasm -f elf64 server.asm -o server.o
```
```bash
ld server.o -o server
```
```bash
./server
```

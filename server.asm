BITS 64
GLOBAL _start

SECTION .data
sockaddr:
	dw 2             ; AF_INET (ipv4 socket family)
	dw 0x901F	 ; port 8080	
	dd 0		 ; INADDR_ANY	
	dq 0
filename:
	db "index.html", 0
http_header:
        db "HTTP/1.1 200 OK",13,10
        db "Content-Type: text/html",13,10
        db "Content-Length: "
        http_header_len equ $ - http_header

http_header_end:
        db 13,10,13,10
        http_header_end_len equ $ - http_header_end

SECTION .bss
	req_buffer   resb 1024
	file_buffer  resb 4096
	len_buffer   resb 16
	file_size    resq 1

SECTION .text
_start:
	; create socket
        mov rax, 41            ; sys_socket
        mov rdi, 2             ; AF_INET
        mov rsi, 1             ; SOCK_STREAM
        xor rdx, rdx           ; protocol = 0
        syscall
        mov r12, rax           ; save server socket

	; bind
        mov rax, 49            ; sys_bind
        mov rdi, r12
        lea rsi, [rel sockaddr]
        mov rdx, 16
        syscall

	; listen
        mov rax, 50            ; sys_listen
        mov rdi, r12
        mov rsi, 5
        syscall

accept_loop:
	; accept
        mov rax, 43            ; sys_accept
        mov rdi, r12
        xor rsi, rsi
        xor rdx, rdx
        syscall
        mov r13, rax           ; client socket

	; read client request
        mov rax, 0
        mov rdi, r13
        lea rsi, [rel req_buffer]
        mov rdx, 1024
        syscall

	; opening index.html
        mov rax, 2
        lea rdi, [rel filename]
        xor rsi, rsi            ; O_RDONLY
        xor rdx, rdx            ; mode ignored
        syscall
        mov r14, rax            ; file descriptor

	; reading file into buffer
        mov rax, 0
        mov rdi, r14
        lea rsi, [rel file_buffer]
        mov rdx, 4096
        syscall
        mov [file_size], rax

	; closing file
        mov rax, 3
    	mov rdi, r14
        syscall

        ; write HTTP header
        mov rax, 1
        mov rdi, r13
        lea rsi, [rel http_header]
        mov rdx, http_header_len
        syscall

	; write Content-Length as ASCII
    	mov rax, [file_size]
        lea rsi, [rel len_buffer + 15]
        mov rbx, rsi
        mov rcx, 10
        test rax, rax
        jnz .len_loop
        mov byte [rsi-1],'0'
        lea rsi, [rsi-1]
        jmp .len_done

.len_loop:
        xor rdx, rdx
        div rcx
        add dl,'0'
        dec rsi
        mov [rsi], dl
        test rax, rax
        jnz .len_loop

.len_done:
        mov rdx, rbx
        sub rdx, rsi
        mov rax, 1
        mov rdi, r13
        syscall

	; write CRLF CRLF
        mov rax, 1
        mov rdi, r13
        lea rsi, [rel http_header_end]
        mov rdx, http_header_end_len
        syscall

	; write file contents
        mov rax, 1
        mov rdi, r13
        lea rsi, [rel file_buffer]
        mov rdx, [file_size]
        syscall

	; closing client socket
        mov rax, 3
        mov rdi, r13
        syscall

        jmp accept_loop


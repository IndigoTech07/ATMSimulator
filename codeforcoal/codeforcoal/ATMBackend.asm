; ATMBackend.asm - MASM x86 (32-bit) Banking System
; Compile: ml /c /coff ATMBackend.asm
; Link DLL: link /DLL /SUBSYSTEM:WINDOWS /DEF:ATMBackend.def ATMBackend.obj

.386
.model flat, stdcall
option casemap:none

.data
    ; User Database Structure: ID(4 bytes) | PIN(4 bytes) | Balance(4 bytes) | IsAdmin(1 byte)
    
    ; User 1: ID=1001, PIN=1234, Balance=5000, Admin=0
    user1_id        DWORD 1001
    user1_pin       DWORD 1234
    user1_balance   DWORD 5000
    user1_admin     BYTE 0
    
    ; User 2: ID=1002, PIN=5678, Balance=3000, Admin=0
    user2_id        DWORD 1002
    user2_pin       DWORD 5678
    user2_balance   DWORD 3000
    user2_admin     BYTE 0
    
    ; User 3: ID=1003, PIN=9012, Balance=7500, Admin=0
    user3_id        DWORD 1003
    user3_pin       DWORD 9012
    user3_balance   DWORD 7500
    user3_admin     BYTE 0
    
    ; Admin: ID=9999, PIN=0000, Balance=0, Admin=1
    admin_id        DWORD 9999
    admin_pin       DWORD 0
    admin_balance   DWORD 0
    admin_flag      BYTE 1
    
    currentUser     DWORD 0
    userCount       DWORD 4

.code

; ============================================
; Login Function (stdcall convention for x86)
; Parameters: [ebp+8] = User ID, [ebp+12] = PIN
; Returns: EAX = 1 (success), 0 (fail), 2 (admin)
; ============================================
LoginUser PROC
    push ebp
    mov ebp, esp
    push ebx
    push esi
    
    mov ecx, [ebp+8]    ; User ID
    mov edx, [ebp+12]   ; PIN
    
    ; Check User 1
    mov eax, user1_id
    cmp ecx, eax
    jne check_user2
    mov eax, user1_pin
    cmp edx, eax
    jne login_fail
    mov currentUser, ecx
    mov al, user1_admin
    test al, al
    jnz login_admin
    mov eax, 1
    jmp login_end
    
check_user2:
    ; Check User 2
    mov eax, user2_id
    cmp ecx, eax
    jne check_user3
    mov eax, user2_pin
    cmp edx, eax
    jne login_fail
    mov currentUser, ecx
    mov al, user2_admin
    test al, al
    jnz login_admin
    mov eax, 1
    jmp login_end
    
check_user3:
    ; Check User 3
    mov eax, user3_id
    cmp ecx, eax
    jne check_admin
    mov eax, user3_pin
    cmp edx, eax
    jne login_fail
    mov currentUser, ecx
    mov al, user3_admin
    test al, al
    jnz login_admin
    mov eax, 1
    jmp login_end
    
check_admin:
    ; Check Admin
    mov eax, admin_id
    cmp ecx, eax
    jne login_fail
    mov eax, admin_pin
    cmp edx, eax
    jne login_fail
    mov currentUser, ecx
    jmp login_admin
    
login_admin:
    mov eax, 2
    jmp login_end
    
login_fail:
    xor eax, eax
    
login_end:
    pop esi
    pop ebx
    mov esp, ebp
    pop ebp
    ret 8  ; Clean up 2 parameters (4 bytes each)
LoginUser ENDP

; ============================================
; Get Balance Function
; Parameters: [ebp+8] = User ID
; Returns: EAX = Balance (-1 if not found)
; ============================================
GetBalance PROC
    push ebp
    mov ebp, esp
    
    mov ecx, [ebp+8]
    
    ; Check User 1
    mov eax, user1_id
    cmp ecx, eax
    jne gb_user2
    mov eax, user1_balance
    jmp gb_end
    
gb_user2:
    ; Check User 2
    mov eax, user2_id
    cmp ecx, eax
    jne gb_user3
    mov eax, user2_balance
    jmp gb_end
    
gb_user3:
    ; Check User 3
    mov eax, user3_id
    cmp ecx, eax
    jne gb_admin
    mov eax, user3_balance
    jmp gb_end
    
gb_admin:
    ; Check Admin
    mov eax, admin_id
    cmp ecx, eax
    jne gb_fail
    mov eax, admin_balance
    jmp gb_end
    
gb_fail:
    mov eax, -1
    
gb_end:
    mov esp, ebp
    pop ebp
    ret 4  ; Clean up 1 parameter
GetBalance ENDP

; ============================================
; Deposit Function
; Parameters: [ebp+8] = User ID, [ebp+12] = Amount
; Returns: EAX = New Balance (-1 if fail)
; ============================================
Deposit PROC
    push ebp
    mov ebp, esp
    
    mov ecx, [ebp+8]    ; User ID
    mov edx, [ebp+12]   ; Amount
    
    ; Check User 1
    mov eax, user1_id
    cmp ecx, eax
    jne dep_user2
    mov eax, user1_balance
    add eax, edx
    mov user1_balance, eax
    jmp dep_end
    
dep_user2:
    ; Check User 2
    mov eax, user2_id
    cmp ecx, eax
    jne dep_user3
    mov eax, user2_balance
    add eax, edx
    mov user2_balance, eax
    jmp dep_end
    
dep_user3:
    ; Check User 3
    mov eax, user3_id
    cmp ecx, eax
    jne dep_fail
    mov eax, user3_balance
    add eax, edx
    mov user3_balance, eax
    jmp dep_end
    
dep_fail:
    mov eax, -1
    
dep_end:
    mov esp, ebp
    pop ebp
    ret 8  ; Clean up 2 parameters
Deposit ENDP

; ============================================
; Withdraw Function
; Parameters: [ebp+8] = User ID, [ebp+12] = Amount
; Returns: EAX = New Balance (-1 if fail, -2 insufficient)
; ============================================
Withdraw PROC
    push ebp
    mov ebp, esp
    
    mov ecx, [ebp+8]    ; User ID
    mov edx, [ebp+12]   ; Amount
    
    ; Check User 1
    mov eax, user1_id
    cmp ecx, eax
    jne wd_user2
    mov eax, user1_balance
    cmp eax, edx
    jl wd_insufficient
    sub eax, edx
    mov user1_balance, eax
    jmp wd_end
    
wd_user2:
    ; Check User 2
    mov eax, user2_id
    cmp ecx, eax
    jne wd_user3
    mov eax, user2_balance
    cmp eax, edx
    jl wd_insufficient
    sub eax, edx
    mov user2_balance, eax
    jmp wd_end
    
wd_user3:
    ; Check User 3
    mov eax, user3_id
    cmp ecx, eax
    jne wd_fail
    mov eax, user3_balance
    cmp eax, edx
    jl wd_insufficient
    sub eax, edx
    mov user3_balance, eax
    jmp wd_end
    
wd_insufficient:
    mov eax, -2
    jmp wd_end
    
wd_fail:
    mov eax, -1
    
wd_end:
    mov esp, ebp
    pop ebp
    ret 8  ; Clean up 2 parameters
Withdraw ENDP

; ============================================
; Change PIN Function
; Parameters: [ebp+8] = User ID, [ebp+12] = Old PIN, [ebp+16] = New PIN
; Returns: EAX = 1 (success), 0 (fail)
; ============================================
ChangePIN PROC
    push ebp
    mov ebp, esp
    push ebx
    
    mov ecx, [ebp+8]    ; User ID
    mov edx, [ebp+12]   ; Old PIN
    mov ebx, [ebp+16]   ; New PIN
    
    ; Check User 1
    mov eax, user1_id
    cmp ecx, eax
    jne cp_user2
    mov eax, user1_pin
    cmp edx, eax
    jne cp_fail
    mov user1_pin, ebx
    mov eax, 1
    jmp cp_end
    
cp_user2:
    ; Check User 2
    mov eax, user2_id
    cmp ecx, eax
    jne cp_user3
    mov eax, user2_pin
    cmp edx, eax
    jne cp_fail
    mov user2_pin, ebx
    mov eax, 1
    jmp cp_end
    
cp_user3:
    ; Check User 3
    mov eax, user3_id
    cmp ecx, eax
    jne cp_fail
    mov eax, user3_pin
    cmp edx, eax
    jne cp_fail
    mov user3_pin, ebx
    mov eax, 1
    jmp cp_end
    
cp_fail:
    xor eax, eax
    
cp_end:
    pop ebx
    mov esp, ebp
    pop ebp
    ret 12  ; Clean up 3 parameters
ChangePIN ENDP

; ============================================
; Get Total Bank Balance (Admin Only)
; Returns: EAX = Total Balance
; ============================================
GetTotalBalance PROC
    push ebp
    mov ebp, esp
    
    mov eax, user1_balance
    add eax, user2_balance
    add eax, user3_balance
    
    mov esp, ebp
    pop ebp
    ret  ; No parameters to clean
GetTotalBalance ENDP

; ============================================
; Get All User IDs (Admin Only)
; Parameters: [ebp+8] = Array pointer
; Returns: EAX = Number of users
; ============================================
GetAllUserIDs PROC
    push ebp
    mov ebp, esp
    push ebx
    push esi
    
    mov ebx, [ebp+8]  ; Array pointer
    
    ; Store User IDs
    mov eax, user1_id
    mov [ebx], eax
    mov eax, user2_id
    mov [ebx+4], eax
    mov eax, user3_id
    mov [ebx+8], eax
    
    mov eax, 3  ; Return count
    
    pop esi
    pop ebx
    mov esp, ebp
    pop ebp
    ret 4  ; Clean up 1 parameter
GetAllUserIDs ENDP

; ============================================
; Get User Balance By Index (Admin Only)
; Parameters: [ebp+8] = User Index (0, 1, 2)
; Returns: EAX = Balance (-1 if invalid)
; ============================================
GetUserBalanceByIndex PROC
    push ebp
    mov ebp, esp
    
    mov ecx, [ebp+8]
    
    cmp ecx, 0
    jne gubi_1
    mov eax, user1_balance
    jmp gubi_end
    
gubi_1:
    cmp ecx, 1
    jne gubi_2
    mov eax, user2_balance
    jmp gubi_end
    
gubi_2:
    cmp ecx, 2
    jne gubi_fail
    mov eax, user3_balance
    jmp gubi_end
    
gubi_fail:
    mov eax, -1
    
gubi_end:
    mov esp, ebp
    pop ebp
    ret 4  ; Clean up 1 parameter
GetUserBalanceByIndex ENDP

END
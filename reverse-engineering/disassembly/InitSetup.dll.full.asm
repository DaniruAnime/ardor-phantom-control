=== FUNCTION 0x10001866 entry0 ===
            ;-- eip:
┌ 35: entry0 (int32_t arg_8h, uint32_t arg_ch, int32_t arg_10h);
│ `- args(sp[0x4..0xc])
│           0x10001866      8bff           mov edi, edi
│           0x10001868      55             push ebp
│           0x10001869      8bec           mov ebp, esp
│           0x1000186b      837d0c01       cmp dword [arg_ch], 1
│       ┌─< 0x1000186f      7505           jne 0x10001876
│       │   0x10001871      e829270000     call fcn.10003f9f
│       │   ; CODE XREF from entry0 @ 0x1000186f(x)
│       └─> 0x10001876      ff7508         push dword [arg_8h]         ; int32_t arg_8h
│           0x10001879      8b4d10         mov ecx, dword [arg_10h]
│           0x1000187c      8b550c         mov edx, dword [arg_ch]
│           0x1000187f      e8ecfeffff     call fcn.10001770
│           0x10001884      59             pop ecx
│           0x10001885      5d             pop ebp
└           0x10001886      c20c00         ret 0xc
=== FUNCTION 0x10003f9f fcn.10003f9f ===
            ; CALL XREF from entry0 @ 0x10001871(x)
┌ 150: fcn.10003f9f ();
│ afv: vars(4:sp[0x8..0x14])
│           0x10003f9f      8bff           mov edi, edi
│           0x10003fa1      55             push ebp
│           0x10003fa2      8bec           mov ebp, esp
│           0x10003fa4      83ec10         sub esp, 0x10
│           0x10003fa7      a100e00010     mov eax, dword [section..data] ; [0x1000e000:4]=0xbb40e64e ; "N\xe6@\xbb\xb1\x19\xbfD\x01"
│           0x10003fac      8365f800       and dword [lpSystemTimeAsFileTime], 0
│           0x10003fb0      8365fc00       and dword [var_4h], 0
│           0x10003fb4      53             push ebx
│           0x10003fb5      57             push edi
│           0x10003fb6      bf4ee640bb     mov edi, 0xbb40e64e
│           0x10003fbb      bb0000ffff     mov ebx, 0xffff0000
│           0x10003fc0      3bc7           cmp eax, edi
│       ┌─< 0x10003fc2      740d           je 0x10003fd1
│       │   0x10003fc4      85c3           test ebx, eax
│      ┌──< 0x10003fc6      7409           je 0x10003fd1
│      ││   0x10003fc8      f7d0           not eax
│      ││   0x10003fca      a304e00010     mov dword [0x1000e004], eax ; [0x1000e004:4]=0x44bf19b1
│     ┌───< 0x10003fcf      eb60           jmp 0x10004031
│     │││   ; CODE XREFS from fcn.10003f9f @ 0x10003fc2(x), 0x10003fc6(x)
│     │└└─> 0x10003fd1      56             push esi
│     │     0x10003fd2      8d45f8         lea eax, [lpSystemTimeAsFileTime]
│     │     0x10003fd5      50             push eax                    ; LPFILETIME lpSystemTimeAsFileTime
│     │     0x10003fd6      ff15b0b00010   call dword [sym.imp.KERNEL32.dll_GetSystemTimeAsFileTime] ; 0x1000b0b0 ; VOID GetSystemTimeAsFileTime(LPFILETIME lpSystemTimeAsFileTime)
│     │     0x10003fdc      8b75fc         mov esi, dword [var_4h]
│     │     0x10003fdf      3375f8         xor esi, dword [lpSystemTimeAsFileTime]
│     │     0x10003fe2      ff1500b00010   call dword [sym.imp.KERNEL32.dll_GetCurrentProcessId] ; 0x1000b000 ; DWORD GetCurrentProcessId(void)
│     │     0x10003fe8      33f0           xor esi, eax
│     │     0x10003fea      ff1524b00010   call dword [sym.imp.KERNEL32.dll_GetCurrentThreadId] ; 0x1000b024 ; "R\xcb" ; DWORD GetCurrentThreadId(void)
│     │     0x10003ff0      33f0           xor esi, eax
│     │     0x10003ff2      ff15acb00010   call dword [sym.imp.KERNEL32.dll_GetTickCount] ; 0x1000b0ac ; DWORD GetTickCount(void)
│     │     0x10003ff8      33f0           xor esi, eax
│     │     0x10003ffa      8d45f0         lea eax, [lpPerformanceCount]
│     │     0x10003ffd      50             push eax                    ; LARGE_INTEGER *lpPerformanceCount
│     │     0x10003ffe      ff15a8b00010   call dword [sym.imp.KERNEL32.dll_QueryPerformanceCounter] ; 0x1000b0a8 ; BOOL QueryPerformanceCounter(LARGE_INTEGER *lpPerformanceCount)
│     │     0x10004004      8b45f4         mov eax, dword [var_ch]
│     │     0x10004007      3345f0         xor eax, dword [lpPerformanceCount]
│     │     0x1000400a      33f0           xor esi, eax
│     │     0x1000400c      3bf7           cmp esi, edi
│     │ ┌─< 0x1000400e      7507           jne 0x10004017
│     │ │   0x10004010      be4fe640bb     mov esi, 0xbb40e64f
│     │┌──< 0x10004015      eb0b           jmp 0x10004022
│     │││   ; CODE XREF from fcn.10003f9f @ 0x1000400e(x)
│     ││└─> 0x10004017      85f3           test ebx, esi
│     ││┌─< 0x10004019      7507           jne 0x10004022
│     │││   0x1000401b      8bc6           mov eax, esi
│     │││   0x1000401d      c1e010         shl eax, 0x10
│     │││   0x10004020      0bf0           or esi, eax
│     │││   ; CODE XREFS from fcn.10003f9f @ 0x10004015(x), 0x10004019(x)
│     │└└─> 0x10004022      893500e00010   mov dword [section..data], esi ; [0x1000e000:4]=0xbb40e64e ; "N\xe6@\xbb\xb1\x19\xbfD\x01"
│     │     0x10004028      f7d6           not esi
│     │     0x1000402a      893504e00010   mov dword [0x1000e004], esi ; [0x1000e004:4]=0x44bf19b1
│     │     0x10004030      5e             pop esi
│     │     ; CODE XREF from fcn.10003f9f @ 0x10003fcf(x)
│     └───> 0x10004031      5f             pop edi
│           0x10004032      5b             pop ebx
│           0x10004033      c9             leave
└           0x10004034      c3             ret
=== FUNCTION 0x10001770 fcn.10001770 ===
            ; CALL XREF from entry0 @ 0x1000187f(x)
┌ 226: fcn.10001770 (int32_t arg_8h);
│ `- args(sp[0x8..0x8]) vars(2:sp[0x4..0x1c])
│           0x10001770      6a0c           push 0xc                    ; 12
│           0x10001772      68a0c50010     push 0x1000c5a0             ; int32_t arg_10h
│           0x10001777      e838260000     call fcn.10003db4
│           0x1000177c      8bf9           mov edi, ecx
│           0x1000177e      8bf2           mov esi, edx
│           0x10001780      8b5d08         mov ebx, dword [arg_8h]
│           0x10001783      33c0           xor eax, eax
│           0x10001785      40             inc eax
│           0x10001786      8945e4         mov dword [var_1ch], eax
│           0x10001789      85f6           test esi, esi
│       ┌─< 0x1000178b      750c           jne 0x10001799
│       │   0x1000178d      391500ef0010   cmp dword [0x1000ef00], edx ; [0x1000ef00:4]=0
│      ┌──< 0x10001793      0f84c5000000   je 0x1000185e
│      ││   ; CODE XREF from fcn.10001770 @ 0x1000178b(x)
│      │└─> 0x10001799      8365fc00       and dword [var_4h], 0
│      │    0x1000179d      3bf0           cmp esi, eax
│      │┌─< 0x1000179f      7405           je 0x100017a6
│      ││   0x100017a1      83fe02         cmp esi, 2                  ; 2
│     ┌───< 0x100017a4      752e           jne 0x100017d4
│     │││   ; CODE XREF from fcn.10001770 @ 0x1000179f(x)
│     ││└─> 0x100017a6      a18cb10010     mov eax, dword [0x1000b18c] ; [0x1000b18c:4]=0
│     ││    0x100017ab      85c0           test eax, eax
│     ││┌─< 0x100017ad      7408           je 0x100017b7
│     │││   0x100017af      57             push edi
│     │││   0x100017b0      56             push esi
│     │││   0x100017b1      53             push ebx
│     │││   0x100017b2      ffd0           call eax
│     │││   0x100017b4      8945e4         mov dword [var_1ch], eax
│     │││   ; CODE XREF from fcn.10001770 @ 0x100017ad(x)
│     ││└─> 0x100017b7      837de400       cmp dword [var_1ch], 0
│     ││┌─< 0x100017bb      0f8496000000   je 0x10001857
│     │││   0x100017c1      57             push edi
│     │││   0x100017c2      56             push esi                    ; uint32_t arg_10h
│     │││   0x100017c3      53             push ebx                    ; int32_t arg_ch
│     │││   0x100017c4      e872feffff     call fcn.1000163b
│     │││   0x100017c9      8945e4         mov dword [var_1ch], eax
│     │││   0x100017cc      85c0           test eax, eax
│    ┌────< 0x100017ce      0f8483000000   je 0x10001857
│    ││││   ; CODE XREF from fcn.10001770 @ 0x100017a4(x)
│    │└───> 0x100017d4      57             push edi
│    │ ││   0x100017d5      56             push esi                    ; int32_t arg_8h
│    │ ││   0x100017d6      53             push ebx                    ; int32_t arg_4h
│    │ ││   0x100017d7      e824f8ffff     call fcn.10001000
│    │ ││   0x100017dc      8945e4         mov dword [var_1ch], eax
│    │ ││   0x100017df      83fe01         cmp esi, 1                  ; 1
│    │┌───< 0x100017e2      7524           jne 0x10001808
│    ││││   0x100017e4      85c0           test eax, eax
│   ┌─────< 0x100017e6      7520           jne 0x10001808
│   │││││   0x100017e8      57             push edi
│   │││││   0x100017e9      50             push eax                    ; int32_t arg_8h
│   │││││   0x100017ea      53             push ebx                    ; int32_t arg_4h
│   │││││   0x100017eb      e810f8ffff     call fcn.10001000
│   │││││   0x100017f0      57             push edi
│   │││││   0x100017f1      6a00           push 0                      ; uint32_t arg_10h
│   │││││   0x100017f3      53             push ebx                    ; int32_t arg_ch
│   │││││   0x100017f4      e842feffff     call fcn.1000163b
│   │││││   0x100017f9      a18cb10010     mov eax, dword [0x1000b18c] ; [0x1000b18c:4]=0
│   │││││   0x100017fe      85c0           test eax, eax
│  ┌──────< 0x10001800      7406           je 0x10001808
│  ││││││   0x10001802      57             push edi
│  ││││││   0x10001803      6a00           push 0
│  ││││││   0x10001805      53             push ebx
│  ││││││   0x10001806      ffd0           call eax
│  ││││││   ; CODE XREFS from fcn.10001770 @ 0x100017e2(x), 0x100017e6(x), 0x10001800(x)
│  └└─└───> 0x10001808      85f6           test esi, esi
│    │┌───< 0x1000180a      7405           je 0x10001811
│    ││││   0x1000180c      83fe03         cmp esi, 3                  ; 3
│   ┌─────< 0x1000180f      7526           jne 0x10001837
│   │││││   ; CODE XREF from fcn.10001770 @ 0x1000180a(x)
│   ││└───> 0x10001811      57             push edi
│   ││ ││   0x10001812      56             push esi                    ; uint32_t arg_10h
│   ││ ││   0x10001813      53             push ebx                    ; int32_t arg_ch
│   ││ ││   0x10001814      e822feffff     call fcn.1000163b
│   ││ ││   0x10001819      85c0           test eax, eax
│   ││┌───< 0x1000181b      7503           jne 0x10001820
│   │││││   0x1000181d      2145e4         and dword [var_1ch], eax
│   │││││   ; CODE XREF from fcn.10001770 @ 0x1000181b(x)
│   ││└───> 0x10001820      837de400       cmp dword [var_1ch], 0
│   ││┌───< 0x10001824      7411           je 0x10001837
│   │││││   0x10001826      a18cb10010     mov eax, dword [0x1000b18c] ; [0x1000b18c:4]=0
│   │││││   0x1000182b      85c0           test eax, eax
│  ┌──────< 0x1000182d      7408           je 0x10001837
│  ││││││   0x1000182f      57             push edi
│  ││││││   0x10001830      56             push esi
│  ││││││   0x10001831      53             push ebx
│  ││││││   0x10001832      ffd0           call eax
│  ││││││   0x10001834      8945e4         mov dword [var_1ch], eax
│  ││││││   ; CODE XREFS from fcn.10001770 @ 0x1000180f(x), 0x10001824(x), 0x1000182d(x)
│  └└─└───> 0x10001837      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294
│    │ ││   0x1000183e      8b45e4         mov eax, dword [var_1ch]
│    │┌───< 0x10001841      eb1d           jmp 0x10001860
..
│    ││││   ; CODE XREFS from fcn.10001770 @ 0x100017bb(x), 0x100017ce(x)
│    └──└─> 0x10001857      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294
│     ││    ; CODE XREF from fcn.10001770 @ 0x10001793(x)
│     │└──> 0x1000185e      33c0           xor eax, eax
│     │     ; CODE XREF from fcn.10001770 @ 0x10001841(x)
│     └───> 0x10001860      e894250000     call fcn.10003df9
└           0x10001865      c3             ret
=== FUNCTION 0x10001080 sym.InitSetup.dll_SetupInit ===
┌ 106: sym.InitSetup.dll_SetupInit (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10001080      56             push esi
│           0x10001081      8b742408       mov esi, dword [arg_8h]
│           0x10001085      85f6           test esi, esi
│       ┌─< 0x10001087      7513           jne 0x1000109c
│       │   0x10001089      68a4c30010     push str.InitSetup:_pszAppdata__NULL. ; 0x1000c3a4 ; "InitSetup: pszAppdata = NULL." ; int32_t arg_408h
│       │   0x1000108e      e88dffffff     call fcn.10001020
│       │   0x10001093      83c404         add esp, 4
│       │   0x10001096      33c0           xor eax, eax
│       │   0x10001098      5e             pop esi
│       │   0x10001099      c20400         ret 4
│       │   ; CODE XREF from sym.InitSetup.dll_SetupInit @ 0x10001087(x)
│       └─> 0x1000109c      56             push esi                    ; LPCWSTR pszPath
│           0x1000109d      ff1530b10010   call dword [sym.imp.SHLWAPI.dll_PathFileExistsW] ; 0x1000b130 ; BOOL PathFileExistsW(LPCWSTR pszPath)
│           0x100010a3      85c0           test eax, eax
│       ┌─< 0x100010a5      7521           jne 0x100010c8
│       │   0x100010a7      68e0c30010     push str.InitSetup:_AppData_Path_Not_Exists. ; 0x1000c3e0 ; "InitSetup: AppData Path Not Exists." ; int32_t arg_408h
│       │   0x100010ac      e86fffffff     call fcn.10001020
│       │   0x100010b1      56             push esi                    ; int32_t arg_40ch
│       │   0x100010b2      6828c40010     push str.InitSetup:_AppData_Path___s. ; 0x1000c428 ; "InitSetup: AppData Path = %s." ; int32_t arg_408h
│       │   0x100010b7      e864ffffff     call fcn.10001020
│       │   0x100010bc      83c40c         add esp, 0xc
│       │   0x100010bf      b801000000     mov eax, 1
│       │   0x100010c4      5e             pop esi
│       │   0x100010c5      c20400         ret 4
│       │   ; CODE XREF from sym.InitSetup.dll_SetupInit @ 0x100010a5(x)
│       └─> 0x100010c8      6a00           push 0                      ; signed int arg_ch
│           0x100010ca      56             push esi                    ; LPCWSTR arg_8h
│           0x100010cb      e820000000     call fcn.100010f0
│           0x100010d0      85c0           test eax, eax
│       ┌─< 0x100010d2      740d           je 0x100010e1
│       │   0x100010d4      6864c40010     push str.InitSetup:_Remove_Folder_OK. ; 0x1000c464 ; "InitSetup: Remove Folder OK." ; int32_t arg_408h
│       │   0x100010d9      e842ffffff     call fcn.10001020
│       │   0x100010de      83c404         add esp, 4
│       │   ; CODE XREF from sym.InitSetup.dll_SetupInit @ 0x100010d2(x)
│       └─> 0x100010e1      b801000000     mov eax, 1
│           0x100010e6      5e             pop esi
└           0x100010e7      c20400         ret 4
=== FUNCTION 0x10001020 fcn.10001020 ===
            ; CALL XREFS from sym.InitSetup.dll_SetupInit @ 0x1000108e(x), 0x100010ac(x), 0x100010b7(x), 0x100010d9(x)
            ; CALL XREF from fcn.100010f0 @ 0x100012a3(x)
┌ 90: fcn.10001020 (int32_t arg_408h, int32_t arg_40ch);
│ `- args(sp[0x4..0x8]) vars(2:sp[0x4..0x404])
│           0x10001020      81ec04040000   sub esp, 0x404
│           0x10001026      a100e00010     mov eax, dword [section..data] ; [0x1000e000:4]=0xbb40e64e ; "N\xe6@\xbb\xb1\x19\xbfD\x01"
│           0x1000102b      33c4           xor eax, esp
│           0x1000102d      8984240004..   mov dword [var_400h], eax
│           0x10001034      8b8c240804..   mov ecx, dword [arg_408h]
│           0x1000103b      8d84240c04..   lea eax, [arg_40ch]
│           0x10001042      50             push eax                    ; int32_t arg_18h
│           0x10001043      51             push ecx                    ; int32_t arg_14h
│           0x10001044      68ff010000     push 0x1ff                  ; 511 ; int32_t arg_10h
│           0x10001049      8d54240c       lea edx, [var_ch]
│           0x1000104d      6800020000     push 0x200                  ; 512 ; int32_t arg_ch
│           0x10001052      52             push edx                    ; int32_t arg_8h
│           0x10001053      e8a2050000     call fcn.100015fa
│           0x10001058      83c414         add esp, 0x14
│           0x1000105b      8d0424         lea eax, [esp]
│           0x1000105e      50             push eax                    ; LPCWSTR lpOutputString
│           0x1000105f      ff1504b00010   call dword [sym.imp.KERNEL32.dll_OutputDebugStringW] ; 0x1000b004 ; VOID OutputDebugStringW(LPCWSTR lpOutputString)
│           0x10001065      8b8c240004..   mov ecx, dword [var_400h]
│           0x1000106c      33cc           xor ecx, esp
│           0x1000106e      e8a1020000     call fcn.10001314
│           0x10001073      81c404040000   add esp, 0x404
└           0x10001079      c3             ret
=== FUNCTION 0x100015fa fcn.100015fa ===
            ; CALL XREF from fcn.10001020 @ 0x10001053(x)
┌ 32: fcn.100015fa (int32_t arg_8h, int32_t arg_ch, int32_t arg_10h, int32_t arg_14h, int32_t arg_18h);
│ `- args(sp[0x4..0x14])
│           0x100015fa      8bff           mov edi, edi
│           0x100015fc      55             push ebp
│           0x100015fd      8bec           mov ebp, esp
│           0x100015ff      ff7518         push dword [arg_18h]        ; int32_t arg_1ch
│           0x10001602      6a00           push 0                      ; int32_t arg_18h
│           0x10001604      ff7514         push dword [arg_14h]        ; uint32_t arg_14h
│           0x10001607      ff7510         push dword [arg_10h]        ; uint32_t arg_10h
│           0x1000160a      ff750c         push dword [arg_ch]         ; uint32_t arg_ch
│           0x1000160d      ff7508         push dword [arg_8h]         ; int32_t arg_8h
│           0x10001610      e8d9feffff     call fcn.100014ee
│           0x10001615      83c418         add esp, 0x18
│           0x10001618      5d             pop ebp
└           0x10001619      c3             ret
=== FUNCTION 0x100014ee fcn.100014ee ===
            ; CALL XREF from fcn.100015fa @ 0x10001610(x)
            ; CALL XREF from fcn.1000161a @ 0x10001631(x)
┌ 268: fcn.100014ee (int32_t arg_8h, uint32_t arg_ch, uint32_t arg_10h, uint32_t arg_14h, int32_t arg_18h, int32_t arg_1ch);
│ `- args(sp[0x4..0x18])
│           0x100014ee      8bff           mov edi, edi
│           0x100014f0      55             push ebp
│           0x100014f1      8bec           mov ebp, esp
│           0x100014f3      53             push ebx
│           0x100014f4      33db           xor ebx, ebx
│           0x100014f6      395d14         cmp dword [arg_14h], ebx
│       ┌─< 0x100014f9      7520           jne 0x1000151b
│       │   0x100014fb      e82e060000     call fcn.10001b2e
│       │   0x10001500      53             push ebx
│       │   0x10001501      53             push ebx
│       │   0x10001502      53             push ebx
│       │   0x10001503      53             push ebx
│       │   0x10001504      53             push ebx
│       │   0x10001505      c70016000000   mov dword [eax], 0x16       ; [0x16:4]=-1 ; 22
│       │   0x1000150b      e8b6050000     call fcn.10001ac6
│       │   0x10001510      83c414         add esp, 0x14
│       │   0x10001513      83c8ff         or eax, 0xffffffff          ; -1
│      ┌──< 0x10001516      e9dc000000     jmp 0x100015f7
│      ││   ; CODE XREF from fcn.100014ee @ 0x100014f9(x)
│      │└─> 0x1000151b      56             push esi
│      │    0x1000151c      8b7508         mov esi, dword [arg_8h]
│      │    0x1000151f      57             push edi
│      │    0x10001520      395d10         cmp dword [arg_10h], ebx
│      │┌─< 0x10001523      7510           jne 0x10001535
│      ││   0x10001525      3bf3           cmp esi, ebx
│     ┌───< 0x10001527      7510           jne 0x10001539
│     │││   0x10001529      395d0c         cmp dword [arg_ch], ebx
│    ┌────< 0x1000152c      7512           jne 0x10001540
│    ││││   0x1000152e      33c0           xor eax, eax
│   ┌─────< 0x10001530      e9c0000000     jmp 0x100015f5
│   │││││   ; CODE XREF from fcn.100014ee @ 0x10001523(x)
│   ││││└─> 0x10001535      3bf3           cmp esi, ebx
│   ││││┌─< 0x10001537      7407           je 0x10001540
│   │││││   ; CODE XREF from fcn.100014ee @ 0x10001527(x)
│   ││└───> 0x10001539      8b7d0c         mov edi, dword [arg_ch]
│   ││ ││   0x1000153c      3bfb           cmp edi, ebx
│   ││┌───< 0x1000153e      7710           ja 0x10001550
│   │││││   ; CODE XREFS from fcn.100014ee @ 0x1000152c(x), 0x10001537(x)
│   │└──└─> 0x10001540      e8e9050000     call fcn.10001b2e
│   │ ││    0x10001545      c70016000000   mov dword [eax], 0x16       ; [0x16:4]=-1 ; 22
│   │ ││┌─< 0x1000154b      e995000000     jmp 0x100015e5
│   │ │││   ; CODE XREF from fcn.100014ee @ 0x1000153e(x)
│   │ └───> 0x10001550      e8d9050000     call fcn.10001b2e
│   │  ││   0x10001555      ff751c         push dword [arg_1ch]
│   │  ││   0x10001558      ff7518         push dword [arg_18h]
│   │  ││   0x1000155b      ff7514         push dword [arg_14h]
│   │  ││   0x1000155e      3b7d10         cmp edi, dword [arg_10h]
│   │ ┌───< 0x10001561      762d           jbe 0x10001590
│   │ │││   0x10001563      8b38           mov edi, dword [eax]
│   │ │││   0x10001565      8b4510         mov eax, dword [arg_10h]
│   │ │││   0x10001568      40             inc eax
│   │ │││   0x10001569      50             push eax                    ; uint32_t arg_14h
│   │ │││   0x1000156a      56             push esi                    ; int32_t arg_10h
│   │ │││   0x1000156b      680a1e0010     push 0x10001e0a             ; '\n\x1e' ; int32_t arg_ch
│   │ │││   0x10001570      e881feffff     call fcn.100013f6
│   │ │││   0x10001575      83c418         add esp, 0x18
│   │ │││   0x10001578      83f8fe         cmp eax, 0xfffffffe
│   │┌────< 0x1000157b      754b           jne 0x100015c8
│   │││││   0x1000157d      e8ac050000     call fcn.10001b2e
│   │││││   0x10001582      833822         cmp dword [eax], 0x22       ; '\"'
│  ┌──────< 0x10001585      756b           jne 0x100015f2
│  ││││││   0x10001587      e8a2050000     call fcn.10001b2e
│  ││││││   0x1000158c      8938           mov dword [eax], edi
│ ┌───────< 0x1000158e      eb62           jmp 0x100015f2
│ │││││││   ; CODE XREF from fcn.100014ee @ 0x10001561(x)
│ ││││└───> 0x10001590      8b18           mov ebx, dword [eax]
│ ││││ ││   0x10001592      57             push edi                    ; uint32_t arg_14h
│ ││││ ││   0x10001593      56             push esi                    ; int32_t arg_10h
│ ││││ ││   0x10001594      680a1e0010     push 0x10001e0a             ; '\n\x1e' ; int32_t arg_ch
│ ││││ ││   0x10001599      e858feffff     call fcn.100013f6
│ ││││ ││   0x1000159e      33c9           xor ecx, ecx
│ ││││ ││   0x100015a0      83c418         add esp, 0x18
│ ││││ ││   0x100015a3      66894c7efe     mov word [esi + edi*2 - 2], cx
│ ││││ ││   0x100015a8      83f8fe         cmp eax, 0xfffffffe
│ ││││┌───< 0x100015ab      7519           jne 0x100015c6
│ │││││││   0x100015ad      837d10ff       cmp dword [arg_10h], 0xffffffff
│ ────────< 0x100015b1      751b           jne 0x100015ce
│ │││││││   0x100015b3      e876050000     call fcn.10001b2e
│ │││││││   0x100015b8      833822         cmp dword [eax], 0x22       ; '\"'
│ ────────< 0x100015bb      7535           jne 0x100015f2
│ │││││││   0x100015bd      e86c050000     call fcn.10001b2e
│ │││││││   0x100015c2      8918           mov dword [eax], ebx
│ ────────< 0x100015c4      eb2c           jmp 0x100015f2
│ │││││││   ; CODE XREF from fcn.100014ee @ 0x100015ab(x)
│ ││││└───> 0x100015c6      33db           xor ebx, ebx
│ ││││ ││   ; CODE XREF from fcn.100014ee @ 0x1000157b(x)
│ │││└────> 0x100015c8      3bc3           cmp eax, ebx
│ │││ ┌───< 0x100015ca      7d29           jge 0x100015f5
│ │││┌────< 0x100015cc      eb02           jmp 0x100015d0
│ │││││││   ; CODE XREF from fcn.100014ee @ 0x100015b1(x)
│ ────────> 0x100015ce      33db           xor ebx, ebx
│ │││││││   ; CODE XREF from fcn.100014ee @ 0x100015cc(x)
│ │││└────> 0x100015d0      33c9           xor ecx, ecx
│ │││ │││   0x100015d2      66890e         mov word [esi], cx
│ │││ │││   0x100015d5      83f8fe         cmp eax, 0xfffffffe
│ │││┌────< 0x100015d8      7518           jne 0x100015f2
│ │││││││   0x100015da      e84f050000     call fcn.10001b2e
│ │││││││   0x100015df      c70022000000   mov dword [eax], 0x22       ; '\"'
│ │││││││                                                              ; [0x22:4]=-1 ; 34
│ │││││││   ; CODE XREF from fcn.100014ee @ 0x1000154b(x)
│ ││││││└─> 0x100015e5      53             push ebx
│ ││││││    0x100015e6      53             push ebx
│ ││││││    0x100015e7      53             push ebx
│ ││││││    0x100015e8      53             push ebx
│ ││││││    0x100015e9      53             push ebx
│ ││││││    0x100015ea      e8d7040000     call fcn.10001ac6
│ ││││││    0x100015ef      83c414         add esp, 0x14
│ ││││││    ; CODE XREFS from fcn.100014ee @ 0x10001585(x), 0x1000158e(x), 0x100015bb(x), 0x100015c4(x), 0x100015d8(x)
│ └└─└────> 0x100015f2      83c8ff         or eax, 0xffffffff          ; -1
│   │ ││    ; CODE XREFS from fcn.100014ee @ 0x10001530(x), 0x100015ca(x)
│   └─└───> 0x100015f5      5f             pop edi
│      │    0x100015f6      5e             pop esi
│      │    ; CODE XREF from fcn.100014ee @ 0x10001516(x)
│      └──> 0x100015f7      5b             pop ebx
│           0x100015f8      5d             pop ebp
└           0x100015f9      c3             ret
=== FUNCTION 0x10001889 fcn.10001889 ===
            ; CODE XREF from fcn.10001314 @ 0x1000131e(x)
┌ 262: fcn.10001889 (int32_t arg_4h, int32_t arg_8h);
│ `- args(sp[0x0..0x4]) vars(3:sp[0x324..0x32c])
│           0x10001889      8bff           mov edi, edi
│           0x1000188b      55             push ebp
│           0x1000188c      8bec           mov ebp, esp
│           0x1000188e      81ec28030000   sub esp, 0x328
│           0x10001894      a320f00010     mov dword [0x1000f020], eax ; [0x1000f020:4]=0
│           0x10001899      890d1cf00010   mov dword [0x1000f01c], ecx ; [0x1000f01c:4]=0
│           0x1000189f      891518f00010   mov dword [0x1000f018], edx ; [0x1000f018:4]=0
│           0x100018a5      891d14f00010   mov dword [0x1000f014], ebx ; [0x1000f014:4]=0
│           0x100018ab      893510f00010   mov dword [0x1000f010], esi ; [0x1000f010:4]=0
│           0x100018b1      893d0cf00010   mov dword [0x1000f00c], edi ; [0x1000f00c:4]=0
│           0x100018b7      668c1538f0..   mov word [0x1000f038], ss   ; [0x1000f038:2]=0
│           0x100018be      668c0d2cf0..   mov word [0x1000f02c], cs   ; [0x1000f02c:2]=0
│           0x100018c5      668c1d08f0..   mov word [0x1000f008], ds   ; [0x1000f008:2]=0
│           0x100018cc      668c0504f0..   mov word [0x1000f004], es   ; [0x1000f004:2]=0
│           0x100018d3      668c2500f0..   mov word [0x1000f000], fs   ; [0x1000f000:2]=0
│           0x100018da      668c2dfcef..   mov word [0x1000effc], gs   ; [0x1000effc:2]=0
│           0x100018e1      9c             pushfd
│           0x100018e2      8f0530f00010   pop dword [0x1000f030]
│           0x100018e8      8b4500         mov eax, dword [ebp]
│           0x100018eb      a324f00010     mov dword [0x1000f024], eax ; [0x1000f024:4]=0
│           0x100018f0      8b4504         mov eax, dword [arg_4h]
│           0x100018f3      a328f00010     mov dword [0x1000f028], eax ; [0x1000f028:4]=0
│           0x100018f8      8d4508         lea eax, [arg_8h]
│           0x100018fb      a334f00010     mov dword [0x1000f034], eax ; [0x1000f034:4]=0
│           0x10001900      8b85e0fcffff   mov eax, dword [var_320h]
│           0x10001906      c70570ef00..   mov dword [0x1000ef70], 0x10001 ; [0x1000ef70:4]=0
│           0x10001910      a128f00010     mov eax, dword [0x1000f028] ; [0x1000f028:4]=0
│           0x10001915      a324ef0010     mov dword [0x1000ef24], eax ; [0x1000ef24:4]=0
│           0x1000191a      c70518ef00..   mov dword [0x1000ef18], 0xc0000409 ; [0x1000ef18:4]=0
│           0x10001924      c7051cef00..   mov dword [0x1000ef1c], 1   ; [0x1000ef1c:4]=0
│           0x1000192e      a100e00010     mov eax, dword [section..data] ; [0x1000e000:4]=0xbb40e64e ; "N\xe6@\xbb\xb1\x19\xbfD\x01"
│           0x10001933      8985d8fcffff   mov dword [var_328h], eax
│           0x10001939      a104e00010     mov eax, dword [0x1000e004] ; [0x1000e004:4]=0x44bf19b1
│           0x1000193e      8985dcfcffff   mov dword [var_324h], eax
│           0x10001944      ff153cb00010   call dword [sym.imp.KERNEL32.dll_IsDebuggerPresent] ; 0x1000b03c ; BOOL IsDebuggerPresent(void)
│           0x1000194a      a368ef0010     mov dword [0x1000ef68], eax ; [0x1000ef68:4]=0
│           0x1000194f      6a01           push 1                      ; 1
│           0x10001951      e8df260000     call fcn.10004035
│           0x10001956      59             pop ecx
│           0x10001957      6a00           push 0                      ; LPTOP_LEVEL_EXCEPTION_FILTER lpTopLevelExceptionFilter
│           0x10001959      ff1538b00010   call dword [sym.imp.KERNEL32.dll_SetUnhandledExceptionFilter] ; 0x1000b038 ; LPTOP_LEVEL_EXCEPTION_FILTER SetUnhandledExceptionFilter(LPTOP_LEVEL_EXCEPTION_FILTER lpTopLevelExceptionFilter)
│           0x1000195f      6890b10010     push 0x1000b190             ; struct _EXCEPTION_POINTERS *ExceptionInfo
│           0x10001964      ff1534b00010   call dword [sym.imp.KERNEL32.dll_UnhandledExceptionFilter] ; 0x1000b034 ; LONG UnhandledExceptionFilter(struct _EXCEPTION_POINTERS *ExceptionInfo)
│           0x1000196a      833d68ef00..   cmp dword [0x1000ef68], 0   ; [0x1000ef68:4]=0
│       ┌─< 0x10001971      7508           jne 0x1000197b
│       │   0x10001973      6a01           push 1                      ; 1
│       │   0x10001975      e8bb260000     call fcn.10004035
│       │   0x1000197a      59             pop ecx
│       │   ; CODE XREF from fcn.10001889 @ 0x10001971(x)
│       └─> 0x1000197b      68090400c0     push 0xc0000409
│           0x10001980      ff1530b00010   call dword [sym.imp.KERNEL32.dll_GetCurrentProcess] ; 0x1000b030 ; HANDLE GetCurrentProcess(void)
│           0x10001986      50             push eax                    ; HANDLE hProcess
│           0x10001987      ff152cb00010   call dword [sym.imp.KERNEL32.dll_TerminateProcess] ; 0x1000b02c ; "z\xcb" ; BOOL TerminateProcess(HANDLE hProcess, UINT uExitCode)
│           0x1000198d      c9             leave
└           0x1000198e      c3             ret
=== FUNCTION 0x10001314 fcn.10001314 ===
            ; XREFS(23)
┌ 15: fcn.10001314 (int32_t arg_4h, int32_t arg_8h);
│ `- args(sp[0x4..0x8]) vars(3:sp[0x320..0x328])
│           0x10001314      3b0d00e00010   cmp ecx, dword [section..data] ; [0x1000e000:4]=0xbb40e64e ; "N\xe6@\xbb\xb1\x19\xbfD\x01"
│       ┌─< 0x1000131a      7502           jne 0x1000131e
│       │   0x1000131c      f3c3           repz ret
│       │   ; CODE XREF from fcn.10001314 @ 0x1000131a(x)
└      ┌└─> 0x1000131e      e966050000     jmp fcn.10001889
=== FUNCTION 0x100010f0 fcn.100010f0 ===
            ; CALL XREF from sym.InitSetup.dll_SetupInit @ 0x100010cb(x)
            ; CALL XREF from fcn.100010f0 @ 0x1000124d(x)
┌ 548: fcn.100010f0 (LPCWSTR arg_8h, signed int arg_ch);
│ `- args(sp[0x4..0x8]) vars(11:sp[0x8..0x678])
│           0x100010f0      55             push ebp
│           0x100010f1      8bec           mov ebp, esp
│           0x100010f3      83e4f8         and esp, 0xfffffff8
│           0x100010f6      81ec70060000   sub esp, 0x670
│           0x100010fc      a100e00010     mov eax, dword [section..data] ; [0x1000e000:4]=0xbb40e64e ; "N\xe6@\xbb\xb1\x19\xbfD\x01"
│           0x10001101      33c4           xor eax, esp
│           0x10001103      8984246c06..   mov dword [var_66ch], eax
│           0x1000110a      56             push esi
│           0x1000110b      57             push edi
│           0x1000110c      8b7d08         mov edi, dword [arg_8h]
│           0x1000110f      897c240c       mov dword [var_ch], edi
│           0x10001113      85ff           test edi, edi
│       ┌─< 0x10001115      0f84e1010000   je 0x100012fc
│       │   0x1000111b      33c0           xor eax, eax
│       │   0x1000111d      663b07         cmp ax, word [edi]
│      ┌──< 0x10001120      0f84d6010000   je 0x100012fc
│      ││   0x10001126      6aff           push 0xffffffffffffffff     ; uint32_t arg_14h
│      ││   0x10001128      57             push edi                    ; int32_t arg_10h
│      ││   0x10001129      8d8c246802..   lea ecx, [var_268h]
│      ││   0x10001130      6804010000     push 0x104                  ; 260 ; uint32_t arg_ch
│      ││   0x10001135      51             push ecx                    ; int32_t arg_8h
│      ││   0x10001136      c744241801..   mov dword [var_18h], 1
│      ││   0x1000113e      e8e0010000     call fcn.10001323
│      ││   0x10001143      8d84247002..   lea eax, [var_268h]
│      ││   0x1000114a      83c410         add esp, 0x10
│      ││   0x1000114d      8d5002         lea edx, [eax + 2]
│      ││   ; CODE XREF from fcn.100010f0 @ 0x10001159(x)
│     ┌───> 0x10001150      668b08         mov cx, word [eax]
│     ╎││   0x10001153      83c002         add eax, 2
│     ╎││   0x10001156      6685c9         test cx, cx
│     └───< 0x10001159      75f5           jne 0x10001150
│      ││   0x1000115b      2bc2           sub eax, edx
│      ││   0x1000115d      d1f8           sar eax, 1
│      ││   0x1000115f      3d01010000     cmp eax, 0x101              ; 257
│     ┌───< 0x10001164      7c1b           jl 0x10001181
│     │││   0x10001166      b801000000     mov eax, 1
│     │││   0x1000116b      5f             pop edi
│     │││   0x1000116c      5e             pop esi
│     │││   0x1000116d      8b8c246c06..   mov ecx, dword [var_66ch]
│     │││   0x10001174      33cc           xor ecx, esp
│     │││   0x10001176      e899010000     call fcn.10001314
│     │││   0x1000117b      8be5           mov esp, ebp
│     │││   0x1000117d      5d             pop ebp
│     │││   0x1000117e      c20800         ret 8
│     │││   ; CODE XREF from fcn.100010f0 @ 0x10001164(x)
│     └───> 0x10001181      ba5c000000     mov edx, 0x5c               ; '\\' ; 92
│      ││   0x10001186      663b94445e..   cmp dx, word [esp + eax*2 + 0x25e]
│     ┌───< 0x1000118e      7414           je 0x100011a4
│     │││   0x10001190      8bca           mov ecx, edx
│     │││   0x10001192      33d2           xor edx, edx
│     │││   0x10001194      66898c4460..   mov word [esp + eax*2 + 0x260], cx
│     │││   0x1000119c      6689944462..   mov word [esp + eax*2 + 0x262], dx
│     │││   ; CODE XREF from fcn.100010f0 @ 0x1000118e(x)
│     └───> 0x100011a4      68a0c40010     push 0x1000c4a0
│      ││   0x100011a9      8d84246402..   lea eax, [var_268h]
│      ││   0x100011b0      50             push eax                    ; int32_t arg_18h
│      ││   0x100011b1      68a4c40010     push 0x1000c4a4             ; int32_t arg_14h
│      ││   0x100011b6      6803010000     push 0x103                  ; 259 ; int32_t arg_10h
│      ││   0x100011bb      8d8c247804..   lea ecx, [lpFileName]
│      ││   0x100011c2      6804010000     push 0x104                  ; 260 ; int32_t arg_ch
│      ││   0x100011c7      51             push ecx                    ; int32_t arg_8h
│      ││   0x100011c8      e84d040000     call fcn.1000161a
│      ││   0x100011cd      83c418         add esp, 0x18
│      ││   0x100011d0      8d542410       lea edx, [lpFindFileData]
│      ││   0x100011d4      52             push edx                    ; LPWIN32_FIND_DATAW lpFindFileData
│      ││   0x100011d5      8d84246c04..   lea eax, [lpFileName]
│      ││   0x100011dc      50             push eax                    ; LPCWSTR lpFileName
│      ││   0x100011dd      ff1508b00010   call dword [sym.imp.KERNEL32.dll_FindFirstFileW] ; 0x1000b008 ; HANDLE FindFirstFileW(LPCWSTR lpFileName, LPWIN32_FIND_DATAW lpFindFileData)
│      ││   0x100011e3      8bf0           mov esi, eax
│      ││   0x100011e5      83feff         cmp esi, 0xffffffff
│     ┌───< 0x100011e8      0f84d7000000   je 0x100012c5
│     │││   0x100011ee      8b3d10b00010   mov edi, dword [sym.imp.KERNEL32.dll_DeleteFileW] ; [0x1000b010:4]=0xcb04 reloc.KERNEL32.dll_DeleteFileW
│     │││   ; CODE XREF from fcn.100010f0 @ 0x10001287(x)
│    ┌────> 0x100011f4      8d4c243c       lea ecx, [var_3ch]
│    ╎│││   0x100011f8      51             push ecx
│    ╎│││   0x100011f9      8d94246402..   lea edx, [var_268h]
│    ╎│││   0x10001200      52             push edx                    ; int32_t arg_18h
│    ╎│││   0x10001201      68a4c40010     push 0x1000c4a4             ; int32_t arg_14h
│    ╎│││   0x10001206      6803010000     push 0x103                  ; 259 ; int32_t arg_10h
│    ╎│││   0x1000120b      8d84247804..   lea eax, [lpFileName]
│    ╎│││   0x10001212      6804010000     push 0x104                  ; 260 ; int32_t arg_ch
│    ╎│││   0x10001217      50             push eax                    ; int32_t arg_8h
│    ╎│││   0x10001218      e8fd030000     call fcn.1000161a
│    ╎│││   0x1000121d      83c418         add esp, 0x18
│    ╎│││   0x10001220      f644241010     test byte [lpFindFileData], 0x10
│   ┌─────< 0x10001225      7431           je 0x10001258
│   │╎│││   0x10001227      668b44243c     mov ax, word [var_3ch]
│   │╎│││   0x1000122c      b92e000000     mov ecx, 0x2e               ; '.' ; 46
│   │╎│││   0x10001231      663bc8         cmp cx, ax
│  ┌──────< 0x10001234      7443           je 0x10001279
│  ││╎│││   0x10001236      ba24000000     mov edx, 0x24               ; '$' ; 36
│  ││╎│││   0x1000123b      663bd0         cmp dx, ax
│ ┌───────< 0x1000123e      7439           je 0x10001279
│ │││╎│││   0x10001240      8b450c         mov eax, dword [arg_ch]
│ │││╎│││   0x10001243      40             inc eax
│ │││╎│││   0x10001244      50             push eax                    ; int32_t arg_ch
│ │││╎│││   0x10001245      8d8c246c04..   lea ecx, [lpFileName]
│ │││╎│││   0x1000124c      51             push ecx                    ; int32_t arg_8h
│ │││╎│││   0x1000124d      e89efeffff     call fcn.100010f0
│ │││╎│││   0x10001252      85c0           test eax, eax
│ ────────< 0x10001254      7455           je 0x100012ab
│ ────────< 0x10001256      eb21           jmp 0x10001279
│ │││╎│││   ; CODE XREF from fcn.100010f0 @ 0x10001225(x)
│ ││└─────> 0x10001258      6880000000     push 0x80                   ; 128 ; DWORD dwFileAttributes
│ ││ ╎│││   0x1000125d      8d94246c04..   lea edx, [lpFileName]
│ ││ ╎│││   0x10001264      52             push edx                    ; LPCWSTR lpFileName
│ ││ ╎│││   0x10001265      ff150cb00010   call dword [sym.imp.KERNEL32.dll_SetFileAttributesW] ; 0x1000b00c ; BOOL SetFileAttributesW(LPCWSTR lpFileName, DWORD dwFileAttributes)
│ ││ ╎│││   0x1000126b      8d84246804..   lea eax, [lpFileName]
│ ││ ╎│││   0x10001272      50             push eax
│ ││ ╎│││   0x10001273      ffd7           call edi
│ ││ ╎│││   0x10001275      85c0           test eax, eax
│ ││┌─────< 0x10001277      7416           je 0x1000128f
│ │││╎│││   ; CODE XREFS from fcn.100010f0 @ 0x10001234(x), 0x1000123e(x), 0x10001256(x)
│ └└──────> 0x10001279      8d4c2410       lea ecx, [var_ch]
│   │╎│││   0x1000127d      51             push ecx                    ; LPWIN32_FIND_DATAW lpFindFileData
│   │╎│││   0x1000127e      56             push esi                    ; HANDLE hFindFile
│   │╎│││   0x1000127f      ff1518b00010   call dword [sym.imp.KERNEL32.dll_FindNextFileW] ; 0x1000b018 ; "\"\xcb" ; BOOL FindNextFileW(HANDLE hFindFile, LPWIN32_FIND_DATAW lpFindFileData)
│   │╎│││   0x10001285      85c0           test eax, eax
│   │└────< 0x10001287      0f8567ffffff   jne 0x100011f4
│   │┌────< 0x1000128d      eb24           jmp 0x100012b3
│   │││││   ; CODE XREF from fcn.100010f0 @ 0x10001277(x)
│   └─────> 0x1000128f      ff1514b00010   call dword [sym.imp.KERNEL32.dll_GetLastError] ; 0x1000b014 ; DWORD GetLastError(void)
│    ││││   0x10001295      50             push eax
│    ││││   0x10001296      8d94246c04..   lea edx, [var_46ch]
│    ││││   0x1000129d      52             push edx
│    ││││   0x1000129e      68b0c40010     push str.DeleteFile__s__err_d ; 0x1000c4b0 ; "DeleteFile %s, err=%d"
│    ││││   0x100012a3      e878fdffff     call fcn.10001020
│    ││││   0x100012a8      83c40c         add esp, 0xc
│    ││││   ; CODE XREF from fcn.100010f0 @ 0x10001254(x)
│ ────────> 0x100012ab      c744240800..   mov dword [var_8h], 0
│    ││││   ; CODE XREF from fcn.100010f0 @ 0x1000128d(x)
│    └────> 0x100012b3      56             push esi                    ; HANDLE hFindFile
│     │││   0x100012b4      ff151cb00010   call dword [sym.imp.KERNEL32.dll_FindClose] ; 0x1000b01c ; "2\xcb" ; BOOL FindClose(HANDLE hFindFile)
│     │││   0x100012ba      837c240800     cmp dword [var_8h], 0
│    ┌────< 0x100012bf      7421           je 0x100012e2
│    ││││   0x100012c1      8b7c240c       mov edi, dword [var_18h]
│    ││││   ; CODE XREF from fcn.100010f0 @ 0x100011e8(x)
│    │└───> 0x100012c5      837d0c00       cmp dword [arg_ch], 0
│    │┌───< 0x100012c9      7e17           jle 0x100012e2
│    ││││   0x100012cb      6880000000     push 0x80                   ; 128 ; DWORD dwFileAttributes
│    ││││   0x100012d0      57             push edi                    ; LPCWSTR lpFileName
│    ││││   0x100012d1      ff150cb00010   call dword [sym.imp.KERNEL32.dll_SetFileAttributesW] ; 0x1000b00c ; BOOL SetFileAttributesW(LPCWSTR lpFileName, DWORD dwFileAttributes)
│    ││││   0x100012d7      57             push edi                    ; LPCWSTR lpPathName
│    ││││   0x100012d8      ff1520b00010   call dword [sym.imp.KERNEL32.dll_RemoveDirectoryW] ; 0x1000b020 ; ">\xcb" ; BOOL RemoveDirectoryW(LPCWSTR lpPathName)
│    ││││   0x100012de      89442408       mov dword [var_18h], eax
│    ││││   ; CODE XREFS from fcn.100010f0 @ 0x100012bf(x), 0x100012c9(x)
│    └└───> 0x100012e2      8b442408       mov eax, dword [var_18h]
│      ││   0x100012e6      5f             pop edi
│      ││   0x100012e7      5e             pop esi
│      ││   0x100012e8      8b8c246c06..   mov ecx, dword [var_66ch]
│      ││   0x100012ef      33cc           xor ecx, esp
│      ││   0x100012f1      e81e000000     call fcn.10001314
│      ││   0x100012f6      8be5           mov esp, ebp
│      ││   0x100012f8      5d             pop ebp
│      ││   0x100012f9      c20800         ret 8
│      ││   ; CODE XREFS from fcn.100010f0 @ 0x10001115(x), 0x10001120(x)
│      └└─> 0x100012fc      8b8c247406..   mov ecx, dword [var_66ch]
│           0x10001303      5f             pop edi
│           0x10001304      5e             pop esi
│           0x10001305      33cc           xor ecx, esp
│           0x10001307      33c0           xor eax, eax
│           0x10001309      e806000000     call fcn.10001314
│           0x1000130e      8be5           mov esp, ebp
│           0x10001310      5d             pop ebp
└           0x10001311      c20800         ret 8
=== FUNCTION 0x10001323 fcn.10001323 ===
            ; CALL XREF from fcn.100010f0 @ 0x1000113e(x)
┌ 211: fcn.10001323 (int32_t arg_8h, uint32_t arg_ch, int32_t arg_10h, uint32_t arg_14h);
│ `- args(sp[0x4..0x10])
│           0x10001323      8bff           mov edi, edi
│           0x10001325      55             push ebp
│           0x10001326      8bec           mov ebp, esp
│           0x10001328      53             push ebx
│           0x10001329      56             push esi
│           0x1000132a      8b7508         mov esi, dword [arg_8h]
│           0x1000132d      57             push edi
│           0x1000132e      33ff           xor edi, edi
│           0x10001330      397d14         cmp dword [arg_14h], edi
│       ┌─< 0x10001333      7510           jne 0x10001345
│       │   0x10001335      3bf7           cmp esi, edi
│      ┌──< 0x10001337      7510           jne 0x10001349
│      ││   0x10001339      397d0c         cmp dword [arg_ch], edi
│     ┌───< 0x1000133c      7512           jne 0x10001350
│     │││   ; CODE XREFS from fcn.10001323 @ 0x10001375(x), 0x100013c4(x)
│   ┌┌────> 0x1000133e      33c0           xor eax, eax
│   ╎╎│││   ; CODE XREFS from fcn.10001323 @ 0x10001369(x), 0x100013dd(x)
│ ┌┌──────> 0x10001340      5f             pop edi
│ ╎╎╎╎│││   0x10001341      5e             pop esi
│ ╎╎╎╎│││   0x10001342      5b             pop ebx
│ ╎╎╎╎│││   0x10001343      5d             pop ebp
│ ╎╎╎╎│││   0x10001344      c3             ret
│ ╎╎╎╎│││   ; CODE XREF from fcn.10001323 @ 0x10001333(x)
│ ╎╎╎╎││└─> 0x10001345      3bf7           cmp esi, edi
│ ╎╎╎╎││┌─< 0x10001347      7407           je 0x10001350
│ ╎╎╎╎│││   ; CODE XREF from fcn.10001323 @ 0x10001337(x)
│ ╎╎╎╎│└──> 0x10001349      8b5d0c         mov ebx, dword [arg_ch]
│ ╎╎╎╎│ │   0x1000134c      3bdf           cmp ebx, edi
│ ╎╎╎╎│┌──< 0x1000134e      771b           ja 0x1000136b
│ ╎╎╎╎│││   ; CODE XREFS from fcn.10001323 @ 0x1000133c(x), 0x10001347(x), 0x10001383(x)
│ ────└─└─> 0x10001350      e8d9070000     call fcn.10001b2e
│ ╎╎╎╎ │    0x10001355      6a16           push 0x16                   ; 22
│ ╎╎╎╎ │    0x10001357      5e             pop esi
│ ╎╎╎╎ │    0x10001358      8930           mov dword [eax], esi
│ ╎╎╎╎ │    ; CODE XREF from fcn.10001323 @ 0x100013f1(x)
│ ╎╎╎╎ │┌─> 0x1000135a      57             push edi
│ ╎╎╎╎ │╎   0x1000135b      57             push edi
│ ╎╎╎╎ │╎   0x1000135c      57             push edi
│ ╎╎╎╎ │╎   0x1000135d      57             push edi
│ ╎╎╎╎ │╎   0x1000135e      57             push edi
│ ╎╎╎╎ │╎   0x1000135f      e862070000     call fcn.10001ac6
│ ╎╎╎╎ │╎   0x10001364      83c414         add esp, 0x14
│ ╎╎╎╎ │╎   0x10001367      8bc6           mov eax, esi
│ └───────< 0x10001369      ebd5           jmp 0x10001340
│  ╎╎╎ │╎   ; CODE XREF from fcn.10001323 @ 0x1000134e(x)
│  ╎╎╎ └──> 0x1000136b      397d14         cmp dword [arg_14h], edi
│  ╎╎╎ ┌──< 0x1000136e      7507           jne 0x10001377
│  ╎╎╎ │╎   0x10001370      33c0           xor eax, eax
│  ╎╎╎ │╎   0x10001372      668906         mov word [esi], ax
│  ╎└─────< 0x10001375      ebc7           jmp 0x1000133e
│  ╎ ╎ │╎   ; CODE XREF from fcn.10001323 @ 0x1000136e(x)
│  ╎ ╎ └──> 0x10001377      8b5510         mov edx, dword [arg_10h]
│  ╎ ╎  ╎   0x1000137a      3bd7           cmp edx, edi
│  ╎ ╎ ┌──< 0x1000137c      7507           jne 0x10001385
│  ╎ ╎ │╎   0x1000137e      33c0           xor eax, eax
│  ╎ ╎ │╎   0x10001380      668906         mov word [esi], ax
│ ────────< 0x10001383      ebcb           jmp 0x10001350
│  ╎ ╎ │╎   ; CODE XREF from fcn.10001323 @ 0x1000137c(x)
│  ╎ ╎ └──> 0x10001385      837d14ff       cmp dword [arg_14h], 0xffffffff
│  ╎ ╎  ╎   0x10001389      8bc6           mov eax, esi
│  ╎ ╎ ┌──< 0x1000138b      7514           jne 0x100013a1
│  ╎ ╎ │╎   ; CODE XREF from fcn.10001323 @ 0x1000139d(x)
│  ╎ ╎┌───> 0x1000138d      0fb70a         movzx ecx, word [edx]
│  ╎ ╎╎│╎   0x10001390      668908         mov word [eax], cx
│  ╎ ╎╎│╎   0x10001393      40             inc eax
│  ╎ ╎╎│╎   0x10001394      40             inc eax
│  ╎ ╎╎│╎   0x10001395      42             inc edx
│  ╎ ╎╎│╎   0x10001396      42             inc edx
│  ╎ ╎╎│╎   0x10001397      663bcf         cmp cx, di
│  ╎┌─────< 0x1000139a      7426           je 0x100013c2
│  ╎│╎╎│╎   0x1000139c      4b             dec ebx
│  ╎│╎└───< 0x1000139d      75ee           jne 0x1000138d
│  ╎│╎┌───< 0x1000139f      eb21           jmp 0x100013c2
│  ╎│╎││╎   ; CODE XREFS from fcn.10001323 @ 0x1000138b(x), 0x100013b6(x)
│ ┌────└──> 0x100013a1      0fb70a         movzx ecx, word [edx]
│ ╎╎│╎│ ╎   0x100013a4      668908         mov word [eax], cx
│ ╎╎│╎│ ╎   0x100013a7      40             inc eax
│ ╎╎│╎│ ╎   0x100013a8      40             inc eax
│ ╎╎│╎│ ╎   0x100013a9      42             inc edx
│ ╎╎│╎│ ╎   0x100013aa      42             inc edx
│ ╎╎│╎│ ╎   0x100013ab      663bcf         cmp cx, di
│ ╎╎│╎│┌──< 0x100013ae      7408           je 0x100013b8
│ ╎╎│╎││╎   0x100013b0      4b             dec ebx
│ ────────< 0x100013b1      7405           je 0x100013b8
│ ╎╎│╎││╎   0x100013b3      ff4d14         dec dword [arg_14h]
│ └───────< 0x100013b6      75e9           jne 0x100013a1
│  ╎│╎││╎   ; CODE XREFS from fcn.10001323 @ 0x100013ae(x), 0x100013b1(x)
│ ─────└──> 0x100013b8      397d14         cmp dword [arg_14h], edi
│  ╎│╎│┌──< 0x100013bb      7505           jne 0x100013c2
│  ╎│╎││╎   0x100013bd      33c9           xor ecx, ecx
│  ╎│╎││╎   0x100013bf      668908         mov word [eax], cx
│  ╎│╎││╎   ; CODE XREFS from fcn.10001323 @ 0x1000139a(x), 0x1000139f(x), 0x100013bb(x)
│  ╎└─└└──> 0x100013c2      3bdf           cmp ebx, edi
│  ╎ └────< 0x100013c4      0f8574ffffff   jne 0x1000133e
│  ╎    ╎   0x100013ca      33c0           xor eax, eax
│  ╎    ╎   0x100013cc      837d14ff       cmp dword [arg_14h], 0xffffffff
│  ╎   ┌──< 0x100013d0      7510           jne 0x100013e2
│  ╎   │╎   0x100013d2      8b4d0c         mov ecx, dword [arg_ch]
│  ╎   │╎   0x100013d5      6a50           push 0x50                   ; 'P' ; 80
│  ╎   │╎   0x100013d7      6689444efe     mov word [esi + ecx*2 - 2], ax
│  ╎   │╎   0x100013dc      58             pop eax
│  └──────< 0x100013dd      e95effffff     jmp 0x10001340
│      │╎   ; CODE XREF from fcn.10001323 @ 0x100013d0(x)
│      └──> 0x100013e2      668906         mov word [esi], ax
│       ╎   0x100013e5      e844070000     call fcn.10001b2e
│       ╎   0x100013ea      6a22           push 0x22                   ; '\"' ; 34
│       ╎   0x100013ec      59             pop ecx
│       ╎   0x100013ed      8908           mov dword [eax], ecx
│       ╎   0x100013ef      8bf1           mov esi, ecx
└       └─< 0x100013f1      e964ffffff     jmp 0x1000135a
=== FUNCTION 0x1000161a fcn.1000161a ===
            ; CALL XREFS from fcn.100010f0 @ 0x100011c8(x), 0x10001218(x)
┌ 33: fcn.1000161a (LPCWSTR arg_8h, int32_t arg_ch, int32_t arg_10h, int32_t arg_14h, int32_t arg_18h);
│ `- args(sp[0x4..0x14])
│           0x1000161a      8bff           mov edi, edi
│           0x1000161c      55             push ebp
│           0x1000161d      8bec           mov ebp, esp
│           0x1000161f      8d4518         lea eax, [arg_18h]
│           0x10001622      50             push eax
│           0x10001623      6a00           push 0
│           0x10001625      ff7514         push dword [arg_14h]
│           0x10001628      ff7510         push dword [arg_10h]
│           0x1000162b      ff750c         push dword [arg_ch]
│           0x1000162e      ff7508         push dword [arg_8h]
│           0x10001631      e8b8feffff     call fcn.100014ee
│           0x10001636      83c418         add esp, 0x18
│           0x10001639      5d             pop ebp
└           0x1000163a      c3             ret
=== FUNCTION 0x10001b2e fcn.10001b2e ===
            ; XREFS(75)
┌ 19: fcn.10001b2e ();
│           0x10001b2e      e8c5100000     call fcn.10002bf8
│           0x10001b33      85c0           test eax, eax
│       ┌─< 0x10001b35      7506           jne 0x10001b3d
│       │   0x10001b37      b870e10010     mov eax, 0x1000e170
│       │   0x10001b3c      c3             ret
│       │   ; CODE XREF from fcn.10001b2e @ 0x10001b35(x)
│       └─> 0x10001b3d      83c008         add eax, 8
└           0x10001b40      c3             ret
=== FUNCTION 0x10002bf8 fcn.10002bf8 ===
            ; CALL XREF from fcn.10001b2e @ 0x10001b2e(x)
            ; CALL XREF from fcn.10001b41 @ 0x10001b41(x)
            ; CALL XREF from fcn.10002c71 @ 0x10002c74(x)
            ; CALL XREF from fcn.10003c32 @ 0x10003c3a(x)
            ; CALL XREF from fcn.10007169 @ 0x1000719c(x)
┌ 121: fcn.10002bf8 ();
│           0x10002bf8      8bff           mov edi, edi
│           0x10002bfa      56             push esi
│           0x10002bfb      57             push edi
│           0x10002bfc      ff1514b00010   call dword [sym.imp.KERNEL32.dll_GetLastError] ; 0x1000b014 ; DWORD GetLastError(void)
│           0x10002c02      ff3578e10010   push dword [0x1000e178]
│           0x10002c08      8bf8           mov edi, eax
│           0x10002c0a      e891feffff     call fcn.10002aa0
│           0x10002c0f      ffd0           call eax
│           0x10002c11      8bf0           mov esi, eax
│           0x10002c13      85f6           test esi, esi
│       ┌─< 0x10002c15      754e           jne 0x10002c65
│       │   0x10002c17      6814020000     push 0x214                  ; 532 ; int32_t arg_ch
│       │   0x10002c1c      6a01           push 1                      ; 1 ; int32_t arg_8h
│       │   0x10002c1e      e865040000     call fcn.10003088
│       │   0x10002c23      8bf0           mov esi, eax
│       │   0x10002c25      59             pop ecx
│       │   0x10002c26      59             pop ecx
│       │   0x10002c27      85f6           test esi, esi
│      ┌──< 0x10002c29      743a           je 0x10002c65
│      ││   0x10002c2b      56             push esi
│      ││   0x10002c2c      ff3578e10010   push dword [0x1000e178]
│      ││   0x10002c32      ff3548f20010   push dword [0x1000f248]     ; FARPROC arg_8h
│      ││   0x10002c38      e8e8fdffff     call fcn.10002a25
│      ││   0x10002c3d      59             pop ecx
│      ││   0x10002c3e      ffd0           call eax
│      ││   0x10002c40      85c0           test eax, eax
│     ┌───< 0x10002c42      7418           je 0x10002c5c
│     │││   0x10002c44      6a00           push 0                      ; int32_t arg_ch
│     │││   0x10002c46      56             push esi                    ; int32_t arg_8h
│     │││   0x10002c47      e8c5feffff     call fcn.10002b11
│     │││   0x10002c4c      59             pop ecx
│     │││   0x10002c4d      59             pop ecx
│     │││   0x10002c4e      ff1524b00010   call dword [sym.imp.KERNEL32.dll_GetCurrentThreadId] ; 0x1000b024 ; "R\xcb" ; DWORD GetCurrentThreadId(void)
│     │││   0x10002c54      834e04ff       or dword [esi + 4], 0xffffffff ; [0xffffffff:4]=-1 ; -1
│     │││   0x10002c58      8906           mov dword [esi], eax
│    ┌────< 0x10002c5a      eb09           jmp 0x10002c65
│    ││││   ; CODE XREF from fcn.10002bf8 @ 0x10002c42(x)
│    │└───> 0x10002c5c      56             push esi                    ; LPCWSTR arg_8h
│    │ ││   0x10002c5d      e853030000     call fcn.10002fb5
│    │ ││   0x10002c62      59             pop ecx
│    │ ││   0x10002c63      33f6           xor esi, esi
│    │ ││   ; CODE XREFS from fcn.10002bf8 @ 0x10002c15(x), 0x10002c29(x), 0x10002c5a(x)
│    └─└└─> 0x10002c65      57             push edi                    ; DWORD dwErrCode
│           0x10002c66      ff155cb00010   call dword [sym.imp.KERNEL32.dll_SetLastError] ; 0x1000b05c ; "`\xcc" ; VOID SetLastError(DWORD dwErrCode)
│           0x10002c6c      5f             pop edi
│           0x10002c6d      8bc6           mov eax, esi
│           0x10002c6f      5e             pop esi
└           0x10002c70      c3             ret
=== FUNCTION 0x1000199e fcn.1000199e ===
            ; XREFS: CODE 0x10001ae7  CALL 0x10003766  CALL 0x10006cc1  
            ; XREFS: CALL 0x10006d05  CALL 0x10006d48  CALL 0x10006d6c  
            ; XREFS: CALL 0x10006d91  
┌ 296: fcn.1000199e (int32_t arg_4h);
│ `- args() vars(23:sp[0x8..0x32c])
│           0x1000199e      8bff           mov edi, edi
│           0x100019a0      55             push ebp
│           0x100019a1      8bec           mov ebp, esp
│           0x100019a3      81ec28030000   sub esp, 0x328
│           0x100019a9      a100e00010     mov eax, dword [section..data] ; [0x1000e000:4]=0xbb40e64e ; "N\xe6@\xbb\xb1\x19\xbfD\x01"
│           0x100019ae      33c5           xor eax, ebp
│           0x100019b0      8945fc         mov dword [var_4h], eax
│           0x100019b3      83a5d8fcff..   and dword [var_328h], 0
│           0x100019ba      53             push ebx
│           0x100019bb      6a4c           push 0x4c                   ; 'L' ; 76 ; int32_t arg_ch
│           0x100019bd      8d85dcfcffff   lea eax, [var_324h]
│           0x100019c3      6a00           push 0                      ; int8_t arg_8h
│           0x100019c5      50             push eax                    ; int32_t arg_4h
│           0x100019c6      e875260000     call fcn.10004040
│           0x100019cb      8d85d8fcffff   lea eax, [var_328h]
│           0x100019d1      898528fdffff   mov dword [ExceptionInfo], eax
│           0x100019d7      8d8530fdffff   lea eax, [var_2d0h]
│           0x100019dd      83c40c         add esp, 0xc
│           0x100019e0      89852cfdffff   mov dword [var_2d4h], eax
│           0x100019e6      8985e0fdffff   mov dword [var_220h], eax
│           0x100019ec      898ddcfdffff   mov dword [var_224h], ecx
│           0x100019f2      8995d8fdffff   mov dword [var_228h], edx
│           0x100019f8      899dd4fdffff   mov dword [var_22ch], ebx
│           0x100019fe      89b5d0fdffff   mov dword [var_230h], esi
│           0x10001a04      89bdccfdffff   mov dword [var_234h], edi
│           0x10001a0a      668c95f8fd..   mov word [var_208h], ss
│           0x10001a11      668c8decfd..   mov word [var_214h], cs
│           0x10001a18      668c9dc8fd..   mov word [var_238h], ds
│           0x10001a1f      668c85c4fd..   mov word [var_23ch], es
│           0x10001a26      668ca5c0fd..   mov word [var_240h], fs
│           0x10001a2d      668cadbcfd..   mov word [var_244h], gs
│           0x10001a34      9c             pushfd
│           0x10001a35      8f85f0fdffff   pop dword [var_210h]
│           0x10001a3b      8b4504         mov eax, dword [arg_4h]
│           0x10001a3e      8d4d04         lea ecx, [arg_4h]
│           0x10001a41      c78530fdff..   mov dword [var_2d0h], 0x10001
│           0x10001a4b      8985e8fdffff   mov dword [var_218h], eax
│           0x10001a51      898df4fdffff   mov dword [var_20ch], ecx
│           0x10001a57      8b49fc         mov ecx, dword [ecx - 4]
│           0x10001a5a      898de4fdffff   mov dword [var_21ch], ecx
│           0x10001a60      c785d8fcff..   mov dword [var_328h], 0xc0000417
│           0x10001a6a      c785dcfcff..   mov dword [var_324h], 1
│           0x10001a74      8985e4fcffff   mov dword [var_31ch], eax
│           0x10001a7a      ff153cb00010   call dword [sym.imp.KERNEL32.dll_IsDebuggerPresent] ; 0x1000b03c ; BOOL IsDebuggerPresent(void)
│           0x10001a80      6a00           push 0                      ; LPTOP_LEVEL_EXCEPTION_FILTER lpTopLevelExceptionFilter
│           0x10001a82      8bd8           mov ebx, eax
│           0x10001a84      ff1538b00010   call dword [sym.imp.KERNEL32.dll_SetUnhandledExceptionFilter] ; 0x1000b038 ; LPTOP_LEVEL_EXCEPTION_FILTER SetUnhandledExceptionFilter(LPTOP_LEVEL_EXCEPTION_FILTER lpTopLevelExceptionFilter)
│           0x10001a8a      8d8528fdffff   lea eax, [ExceptionInfo]
│           0x10001a90      50             push eax                    ; struct _EXCEPTION_POINTERS *ExceptionInfo
│           0x10001a91      ff1534b00010   call dword [sym.imp.KERNEL32.dll_UnhandledExceptionFilter] ; 0x1000b034 ; LONG UnhandledExceptionFilter(struct _EXCEPTION_POINTERS *ExceptionInfo)
│           0x10001a97      85c0           test eax, eax
│       ┌─< 0x10001a99      750c           jne 0x10001aa7
│       │   0x10001a9b      85db           test ebx, ebx
│      ┌──< 0x10001a9d      7508           jne 0x10001aa7
│      ││   0x10001a9f      6a02           push 2                      ; 2
│      ││   0x10001aa1      e88f250000     call fcn.10004035
│      ││   0x10001aa6      59             pop ecx
│      ││   ; CODE XREFS from fcn.1000199e @ 0x10001a99(x), 0x10001a9d(x)
│      └└─> 0x10001aa7      68170400c0     push 0xc0000417
│           0x10001aac      ff1530b00010   call dword [sym.imp.KERNEL32.dll_GetCurrentProcess] ; 0x1000b030 ; HANDLE GetCurrentProcess(void)
│           0x10001ab2      50             push eax                    ; HANDLE hProcess
│           0x10001ab3      ff152cb00010   call dword [sym.imp.KERNEL32.dll_TerminateProcess] ; 0x1000b02c ; "z\xcb" ; BOOL TerminateProcess(HANDLE hProcess, UINT uExitCode)
│           0x10001ab9      8b4dfc         mov ecx, dword [var_4h]
│           0x10001abc      33cd           xor ecx, ebp
│           0x10001abe      5b             pop ebx
│           0x10001abf      e850f8ffff     call fcn.10001314
│           0x10001ac4      c9             leave
└           0x10001ac5      c3             ret
=== FUNCTION 0x10001ac6 fcn.10001ac6 ===
        ╎   ; XREFS(28)
┌ 38: fcn.10001ac6 ();
│       ╎   0x10001ac6      8bff           mov edi, edi
│       ╎   0x10001ac8      55             push ebp
│       ╎   0x10001ac9      8bec           mov ebp, esp
│       ╎   0x10001acb      ff353cf20010   push dword [0x1000f23c]     ; FARPROC arg_8h
│       ╎   0x10001ad1      e84f0f0000     call fcn.10002a25
│       ╎   0x10001ad6      59             pop ecx
│       ╎   0x10001ad7      85c0           test eax, eax
│      ┌──< 0x10001ad9      7403           je 0x10001ade
│      │╎   0x10001adb      5d             pop ebp
│      │╎   0x10001adc      ffe0           jmp eax
│      │╎   ; CODE XREF from fcn.10001ac6 @ 0x10001ad9(x)
│      └──> 0x10001ade      6a02           push 2                      ; 2
│       ╎   0x10001ae0      e850250000     call fcn.10004035
│       ╎   0x10001ae5      59             pop ecx
│       ╎   0x10001ae6      5d             pop ebp
└       └─< 0x10001ae7      e9b2feffff     jmp fcn.1000199e
=== FUNCTION 0x10001b77 fcn.10001b77 ===
            ; CALL XREFS from fcn.100013f6 @ 0x100014ac(x), 0x100014c9(x)
            ; CALL XREF from fcn.10005703 @ 0x10005843(x)
┌ 356: fcn.10001b77 (int32_t arg_8h, int32_t arg_ch);
│ `- args(sp[0x4..0x8]) vars(1:sp[0x8..0x8])
│           0x10001b77      8bff           mov edi, edi
│           0x10001b79      55             push ebp
│           0x10001b7a      8bec           mov ebp, esp
│           0x10001b7c      51             push ecx
│           0x10001b7d      56             push esi
│           0x10001b7e      8b750c         mov esi, dword [arg_ch]
│           0x10001b81      56             push esi                    ; int32_t arg_8h
│           0x10001b82      e842310000     call fcn.10004cc9
│           0x10001b87      89450c         mov dword [arg_ch], eax
│           0x10001b8a      8b460c         mov eax, dword [esi + 0xc]
│           0x10001b8d      59             pop ecx
│           0x10001b8e      a882           test al, 0x82               ; 130
│       ┌─< 0x10001b90      7517           jne 0x10001ba9
│       │   0x10001b92      e897ffffff     call fcn.10001b2e
│       │   0x10001b97      c70009000000   mov dword [eax], 9
│       │   ; CODE XREF from fcn.10001b77 @ 0x10001bb8(x)
│      ┌──> 0x10001b9d      834e0c20       or dword [esi + 0xc], 0x20  ; [0x20:4]=-1 ; 32
│      ╎│   0x10001ba1      83c8ff         or eax, 0xffffffff          ; -1
│     ┌───< 0x10001ba4      e92f010000     jmp 0x10001cd8
│     │╎│   ; CODE XREF from fcn.10001b77 @ 0x10001b90(x)
│     │╎└─> 0x10001ba9      a840           test al, 0x40               ; 64
│     │╎┌─< 0x10001bab      740d           je 0x10001bba
│     │╎│   0x10001bad      e87cffffff     call fcn.10001b2e
│     │╎│   0x10001bb2      c70022000000   mov dword [eax], 0x22       ; '\"'
│     │╎│                                                              ; [0x22:4]=-1 ; 34
│     │└──< 0x10001bb8      ebe3           jmp 0x10001b9d
│     │ │   ; CODE XREF from fcn.10001b77 @ 0x10001bab(x)
│     │ └─> 0x10001bba      53             push ebx
│     │     0x10001bbb      33db           xor ebx, ebx
│     │     0x10001bbd      a801           test al, 1                  ; 1
│     │ ┌─< 0x10001bbf      7416           je 0x10001bd7
│     │ │   0x10001bc1      895e04         mov dword [esi + 4], ebx
│     │ │   0x10001bc4      a810           test al, 0x10               ; 16
│     │┌──< 0x10001bc6      0f8487000000   je 0x10001c53
│     │││   0x10001bcc      8b4e08         mov ecx, dword [esi + 8]
│     │││   0x10001bcf      83e0fe         and eax, 0xfffffffe         ; 4294967294
│     │││   0x10001bd2      890e           mov dword [esi], ecx
│     │││   0x10001bd4      89460c         mov dword [esi + 0xc], eax
│     │││   ; CODE XREF from fcn.10001b77 @ 0x10001bbf(x)
│     ││└─> 0x10001bd7      8b460c         mov eax, dword [esi + 0xc]
│     ││    0x10001bda      83e0ef         and eax, 0xffffffef         ; 4294967279
│     ││    0x10001bdd      83c802         or eax, 2
│     ││    0x10001be0      89460c         mov dword [esi + 0xc], eax
│     ││    0x10001be3      895e04         mov dword [esi + 4], ebx
│     ││    0x10001be6      895dfc         mov dword [var_4h], ebx
│     ││    0x10001be9      a90c010000     test eax, 0x10c             ; 268
│     ││┌─< 0x10001bee      752c           jne 0x10001c1c
│     │││   0x10001bf0      e81f2f0000     call fcn.10004b14
│     │││   0x10001bf5      83c020         add eax, 0x20               ; 32
│     │││   0x10001bf8      3bf0           cmp esi, eax
│    ┌────< 0x10001bfa      740c           je 0x10001c08
│    ││││   0x10001bfc      e8132f0000     call fcn.10004b14
│    ││││   0x10001c01      83c040         add eax, 0x40               ; 64
│    ││││   0x10001c04      3bf0           cmp esi, eax
│   ┌─────< 0x10001c06      750d           jne 0x10001c15
│   │││││   ; CODE XREF from fcn.10001b77 @ 0x10001bfa(x)
│   │└────> 0x10001c08      ff750c         push dword [arg_ch]         ; int32_t arg_8h
│   │ │││   0x10001c0b      e8a02e0000     call fcn.10004ab0
│   │ │││   0x10001c10      59             pop ecx
│   │ │││   0x10001c11      85c0           test eax, eax
│   │┌────< 0x10001c13      7507           jne 0x10001c1c
│   │││││   ; CODE XREF from fcn.10001b77 @ 0x10001c06(x)
│   └─────> 0x10001c15      56             push esi                    ; int32_t arg_8h
│    ││││   0x10001c16      e84c2e0000     call fcn.10004a67
│    ││││   0x10001c1b      59             pop ecx
│    ││││   ; CODE XREFS from fcn.10001b77 @ 0x10001bee(x), 0x10001c13(x)
│    └──└─> 0x10001c1c      f7460c0801..   test dword [esi + 0xc], 0x108
│     ││    0x10001c23      57             push edi
│     ││┌─< 0x10001c24      0f8480000000   je 0x10001caa
│     │││   0x10001c2a      8b4608         mov eax, dword [esi + 8]
│     │││   0x10001c2d      8b3e           mov edi, dword [esi]
│     │││   0x10001c2f      8d4801         lea ecx, [eax + 1]
│     │││   0x10001c32      890e           mov dword [esi], ecx
│     │││   0x10001c34      8b4e18         mov ecx, dword [esi + 0x18]
│     │││   0x10001c37      2bf8           sub edi, eax
│     │││   0x10001c39      49             dec ecx
│     │││   0x10001c3a      3bfb           cmp edi, ebx
│     │││   0x10001c3c      894e04         mov dword [esi + 4], ecx
│    ┌────< 0x10001c3f      7e1d           jle 0x10001c5e
│    ││││   0x10001c41      57             push edi                    ; int32_t arg_10h
│    ││││   0x10001c42      50             push eax                    ; int32_t arg_ch
│    ││││   0x10001c43      ff750c         push dword [arg_ch]         ; int32_t arg_8h
│    ││││   0x10001c46      e8402d0000     call fcn.1000498b
│    ││││   0x10001c4b      83c40c         add esp, 0xc
│    ││││   0x10001c4e      8945fc         mov dword [var_4h], eax
│   ┌─────< 0x10001c51      eb4d           jmp 0x10001ca0
│   │││││   ; CODE XREF from fcn.10001b77 @ 0x10001bc6(x)
│   │││└──> 0x10001c53      83c820         or eax, 0x20                ; 32
│   │││ │   0x10001c56      89460c         mov dword [esi + 0xc], eax
│   │││ │   0x10001c59      83c8ff         or eax, 0xffffffff          ; -1
│   │││┌──< 0x10001c5c      eb79           jmp 0x10001cd7
│   │││││   ; CODE XREF from fcn.10001b77 @ 0x10001c3f(x)
│   │└────> 0x10001c5e      8b4d0c         mov ecx, dword [arg_ch]
│   │ │││   0x10001c61      83f9ff         cmp ecx, 0xffffffff
│   │┌────< 0x10001c64      741b           je 0x10001c81
│   │││││   0x10001c66      83f9fe         cmp ecx, 0xfffffffe
│  ┌──────< 0x10001c69      7416           je 0x10001c81
│  ││││││   0x10001c6b      8bc1           mov eax, ecx
│  ││││││   0x10001c6d      83e01f         and eax, 0x1f               ; 31
│  ││││││   0x10001c70      8bd1           mov edx, ecx
│  ││││││   0x10001c72      c1fa05         sar edx, 5
│  ││││││   0x10001c75      c1e006         shl eax, 6
│  ││││││   0x10001c78      030495c009..   add eax, dword [edx*4 + 0x100109c0] ; [0x100109c0:4]=0
│ ┌───────< 0x10001c7f      eb05           jmp 0x10001c86
│ │││││││   ; CODE XREFS from fcn.10001b77 @ 0x10001c64(x), 0x10001c69(x)
│ │└─└────> 0x10001c81      b888e10010     mov eax, 0x1000e188
│ │ │ │││   ; CODE XREF from fcn.10001b77 @ 0x10001c7f(x)
│ └───────> 0x10001c86      f6400420       test byte [eax + 4], 0x20
│   │┌────< 0x10001c8a      7414           je 0x10001ca0
│   │││││   0x10001c8c      6a02           push 2                      ; 2 ; int32_t arg_14h
│   │││││   0x10001c8e      53             push ebx                    ; int32_t arg_10h
│   │││││   0x10001c8f      53             push ebx                    ; int32_t arg_ch
│   │││││   0x10001c90      51             push ecx                    ; int32_t arg_8h
│   │││││   0x10001c91      e8a9240000     call fcn.1000413f
│   │││││   0x10001c96      23c2           and eax, edx
│   │││││   0x10001c98      83c410         add esp, 0x10
│   │││││   0x10001c9b      83f8ff         cmp eax, 0xffffffff
│  ┌──────< 0x10001c9e      7425           je 0x10001cc5
│  ││││││   ; CODE XREFS from fcn.10001b77 @ 0x10001c51(x), 0x10001c8a(x)
│  │└└────> 0x10001ca0      8b4608         mov eax, dword [esi + 8]
│  │  │││   0x10001ca3      8a4d08         mov cl, byte [arg_8h]
│  │  │││   0x10001ca6      8808           mov byte [eax], cl
│  │ ┌────< 0x10001ca8      eb16           jmp 0x10001cc0
│  │ ││││   ; CODE XREF from fcn.10001b77 @ 0x10001c24(x)
│  │ │││└─> 0x10001caa      33ff           xor edi, edi
│  │ │││    0x10001cac      47             inc edi
│  │ │││    0x10001cad      57             push edi                    ; int32_t arg_10h
│  │ │││    0x10001cae      8d4508         lea eax, [arg_8h]
│  │ │││    0x10001cb1      50             push eax                    ; int32_t arg_ch
│  │ │││    0x10001cb2      ff750c         push dword [arg_ch]         ; int32_t arg_8h
│  │ │││    0x10001cb5      e8d12c0000     call fcn.1000498b
│  │ │││    0x10001cba      83c40c         add esp, 0xc
│  │ │││    0x10001cbd      8945fc         mov dword [var_4h], eax
│  │ │││    ; CODE XREF from fcn.10001b77 @ 0x10001ca8(x)
│  │ └────> 0x10001cc0      397dfc         cmp dword [var_4h], edi
│  │  ││┌─< 0x10001cc3      7409           je 0x10001cce
│  │  │││   ; CODE XREF from fcn.10001b77 @ 0x10001c9e(x)
│  └──────> 0x10001cc5      834e0c20       or dword [esi + 0xc], 0x20  ; [0x20:4]=-1 ; 32
│     │││   0x10001cc9      83c8ff         or eax, 0xffffffff          ; -1
│    ┌────< 0x10001ccc      eb08           jmp 0x10001cd6
│    ││││   ; CODE XREF from fcn.10001b77 @ 0x10001cc3(x)
│    │││└─> 0x10001cce      8b4508         mov eax, dword [arg_8h]
│    │││    0x10001cd1      25ff000000     and eax, 0xff               ; 255
│    │││    ; CODE XREF from fcn.10001b77 @ 0x10001ccc(x)
│    └────> 0x10001cd6      5f             pop edi
│     ││    ; CODE XREF from fcn.10001b77 @ 0x10001c5c(x)
│     │└──> 0x10001cd7      5b             pop ebx
│     │     ; CODE XREF from fcn.10001b77 @ 0x10001ba4(x)
│     └───> 0x10001cd8      5e             pop esi
│           0x10001cd9      c9             leave
└           0x10001cda      c3             ret
=== FUNCTION 0x100013f6 fcn.100013f6 ===
            ; CALL XREFS from fcn.100014ee @ 0x10001570(x), 0x10001599(x)
┌ 248: fcn.100013f6 (int32_t arg_ch, uint32_t arg_10h, uint32_t arg_14h, int32_t arg_18h, int32_t arg_1ch);
│ `- args(sp[0x8..0x18]) vars(4:sp[0x18..0x24])
│           0x100013f6      8bff           mov edi, edi
│           0x100013f8      55             push ebp
│           0x100013f9      8bec           mov ebp, esp
│           0x100013fb      83ec20         sub esp, 0x20
│           0x100013fe      53             push ebx
│           0x100013ff      33db           xor ebx, ebx
│           0x10001401      395d14         cmp dword [arg_14h], ebx
│       ┌─< 0x10001404      7520           jne 0x10001426
│       │   0x10001406      e823070000     call fcn.10001b2e
│       │   0x1000140b      53             push ebx
│       │   0x1000140c      53             push ebx
│       │   0x1000140d      53             push ebx
│       │   0x1000140e      53             push ebx
│       │   0x1000140f      53             push ebx
│       │   0x10001410      c70016000000   mov dword [eax], 0x16       ; [0x16:4]=-1 ; 22
│       │   0x10001416      e8ab060000     call fcn.10001ac6
│       │   0x1000141b      83c414         add esp, 0x14
│       │   0x1000141e      83c8ff         or eax, 0xffffffff          ; -1
│      ┌──< 0x10001421      e9c5000000     jmp 0x100014eb
│      ││   ; CODE XREF from fcn.100013f6 @ 0x10001404(x)
│      │└─> 0x10001426      56             push esi
│      │    0x10001427      8b750c         mov esi, dword [arg_ch]
│      │    0x1000142a      57             push edi
│      │    0x1000142b      8b7d10         mov edi, dword [arg_10h]
│      │    0x1000142e      3bfb           cmp edi, ebx
│      │┌─< 0x10001430      7424           je 0x10001456
│      ││   0x10001432      3bf3           cmp esi, ebx
│     ┌───< 0x10001434      7520           jne 0x10001456
│     │││   0x10001436      e8f3060000     call fcn.10001b2e
│     │││   0x1000143b      53             push ebx
│     │││   0x1000143c      53             push ebx
│     │││   0x1000143d      53             push ebx
│     │││   0x1000143e      53             push ebx
│     │││   0x1000143f      53             push ebx
│     │││   0x10001440      c70016000000   mov dword [eax], 0x16       ; [0x16:4]=-1 ; 22
│     │││   0x10001446      e87b060000     call fcn.10001ac6
│     │││   0x1000144b      83c414         add esp, 0x14
│     │││   0x1000144e      83c8ff         or eax, 0xffffffff          ; -1
│    ┌────< 0x10001451      e993000000     jmp 0x100014e9
│    ││││   ; CODE XREFS from fcn.100013f6 @ 0x10001430(x), 0x10001434(x)
│    │└─└─> 0x10001456      c745ec4200..   mov dword [var_14h], 0x42   ; 'B' ; 66
│    │ │    0x1000145d      8975e8         mov dword [var_18h], esi
│    │ │    0x10001460      8975e0         mov dword [var_20h], esi
│    │ │    0x10001463      81ffffffff3f   cmp edi, 0x3fffffff
│    │ │┌─< 0x10001469      7609           jbe 0x10001474
│    │ ││   0x1000146b      c745e4ffff..   mov dword [var_1ch], 0x7fffffff
│    │┌───< 0x10001472      eb06           jmp 0x1000147a
│    ││││   ; CODE XREF from fcn.100013f6 @ 0x10001469(x)
│    │││└─> 0x10001474      8d043f         lea eax, [edi + edi]
│    │││    0x10001477      8945e4         mov dword [var_1ch], eax
│    │││    ; CODE XREF from fcn.100013f6 @ 0x10001472(x)
│    │└───> 0x1000147a      ff751c         push dword [arg_1ch]
│    │ │    0x1000147d      8d45e0         lea eax, [var_20h]
│    │ │    0x10001480      ff7518         push dword [arg_18h]
│    │ │    0x10001483      ff7514         push dword [arg_14h]
│    │ │    0x10001486      50             push eax
│    │ │    0x10001487      ff5508         call dword [ebp + 8]        ; 8
│    │ │    0x1000148a      83c410         add esp, 0x10
│    │ │    0x1000148d      894514         mov dword [arg_14h], eax
│    │ │    0x10001490      3bf3           cmp esi, ebx
│    │ │┌─< 0x10001492      7455           je 0x100014e9
│    │ ││   0x10001494      3bc3           cmp eax, ebx
│    │┌───< 0x10001496      7c42           jl 0x100014da
│    ││││   0x10001498      ff4de4         dec dword [var_1ch]
│   ┌─────< 0x1000149b      780a           js 0x100014a7
│   │││││   0x1000149d      8b45e0         mov eax, dword [var_20h]
│   │││││   0x100014a0      8818           mov byte [eax], bl
│   │││││   0x100014a2      ff45e0         inc dword [var_20h]
│  ┌──────< 0x100014a5      eb11           jmp 0x100014b8
│  ││││││   ; CODE XREF from fcn.100013f6 @ 0x1000149b(x)
│  │└─────> 0x100014a7      8d45e0         lea eax, [var_20h]
│  │ ││││   0x100014aa      50             push eax
│  │ ││││   0x100014ab      53             push ebx
│  │ ││││   0x100014ac      e8c6060000     call fcn.10001b77
│  │ ││││   0x100014b1      59             pop ecx
│  │ ││││   0x100014b2      59             pop ecx
│  │ ││││   0x100014b3      83f8ff         cmp eax, 0xffffffff
│  │┌─────< 0x100014b6      7422           je 0x100014da
│  ││││││   ; CODE XREF from fcn.100013f6 @ 0x100014a5(x)
│  └──────> 0x100014b8      ff4de4         dec dword [var_1ch]
│  ┌──────< 0x100014bb      7807           js 0x100014c4
│  ││││││   0x100014bd      8b45e0         mov eax, dword [var_20h]
│  ││││││   0x100014c0      8818           mov byte [eax], bl
│ ┌───────< 0x100014c2      eb11           jmp 0x100014d5
│ │││││││   ; CODE XREF from fcn.100013f6 @ 0x100014bb(x)
│ │└──────> 0x100014c4      8d45e0         lea eax, [var_20h]
│ │ │││││   0x100014c7      50             push eax
│ │ │││││   0x100014c8      53             push ebx
│ │ │││││   0x100014c9      e8a9060000     call fcn.10001b77
│ │ │││││   0x100014ce      59             pop ecx
│ │ │││││   0x100014cf      59             pop ecx
│ │ │││││   0x100014d0      83f8ff         cmp eax, 0xffffffff
│ │┌──────< 0x100014d3      7405           je 0x100014da
│ │││││││   ; CODE XREF from fcn.100013f6 @ 0x100014c2(x)
│ └───────> 0x100014d5      8b4514         mov eax, dword [arg_14h]
│ ┌───────< 0x100014d8      eb0f           jmp 0x100014e9
│ │││││││   ; CODE XREFS from fcn.100013f6 @ 0x10001496(x), 0x100014b6(x), 0x100014d3(x)
│ │└└─└───> 0x100014da      33c0           xor eax, eax
│ │  │ ││   0x100014dc      395de4         cmp dword [var_1ch], ebx
│ │  │ ││   0x100014df      6689447efe     mov word [esi + edi*2 - 2], ax
│ │  │ ││   0x100014e4      0f9dc0         setge al
│ │  │ ││   0x100014e7      48             dec eax
│ │  │ ││   0x100014e8      48             dec eax
│ │  │ ││   ; CODE XREFS from fcn.100013f6 @ 0x10001451(x), 0x10001492(x), 0x100014d8(x)
│ └──└──└─> 0x100014e9      5f             pop edi
│      │    0x100014ea      5e             pop esi
│      │    ; CODE XREF from fcn.100013f6 @ 0x10001421(x)
│      └──> 0x100014eb      5b             pop ebx
│           0x100014ec      c9             leave
└           0x100014ed      c3             ret
=== FUNCTION 0x10003b8d fcn.10003b8d ===
            ; CALL XREF from fcn.1000163b @ 0x1000164b(x)
┌ 48: fcn.10003b8d (uint32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10003b8d      8bff           mov edi, edi
│           0x10003b8f      55             push ebp
│           0x10003b90      8bec           mov ebp, esp
│           0x10003b92      33c0           xor eax, eax
│           0x10003b94      394508         cmp dword [arg_8h], eax
│           0x10003b97      6a00           push 0                      ; SIZE_T dwMaximumSize
│           0x10003b99      0f94c0         sete al
│           0x10003b9c      6800100000     push 0x1000                 ; SIZE_T dwInitialSize
│           0x10003ba1      50             push eax                    ; DWORD flOptions
│           0x10003ba2      ff159cb00010   call dword [sym.imp.KERNEL32.dll_HeapCreate] ; 0x1000b09c ; HANDLE HeapCreate(DWORD flOptions, SIZE_T dwInitialSize, SIZE_T dwMaximumSize)
│           0x10003ba8      a394f30010     mov dword [0x1000f394], eax ; [0x1000f394:4]=0
│           0x10003bad      85c0           test eax, eax
│       ┌─< 0x10003baf      7502           jne 0x10003bb3
│       │   0x10003bb1      5d             pop ebp
│       │   0x10003bb2      c3             ret
│       │   ; CODE XREF from fcn.10003b8d @ 0x10003baf(x)
│       └─> 0x10003bb3      33c0           xor eax, eax
│           0x10003bb5      40             inc eax
│           0x10003bb6      a3ac090110     mov dword [0x100109ac], eax ; [0x100109ac:4]=0
│           0x10003bbb      5d             pop ebp
└           0x10003bbc      c3             ret
=== FUNCTION 0x10002e28 fcn.10002e28 ===
            ; CALL XREF from fcn.1000163b @ 0x1000165c(x)
┌ 397: fcn.10002e28 ();
│           0x10002e28      8bff           mov edi, edi
│           0x10002e2a      56             push esi
│           0x10002e2b      57             push edi
│           0x10002e2c      bea8b10010     mov esi, str.KERNEL32.DLL   ; 0x1000b1a8 ; "KERNEL32.DLL"
│           0x10002e31      56             push esi                    ; LPCWSTR lpModuleName
│           0x10002e32      ff1540b00010   call dword [sym.imp.KERNEL32.dll_GetModuleHandleW] ; 0x1000b040 ; HMODULE GetModuleHandleW(LPCWSTR lpModuleName)
│           0x10002e38      85c0           test eax, eax
│       ┌─< 0x10002e3a      7507           jne 0x10002e43
│       │   0x10002e3c      56             push esi                    ; LPCWSTR lpModuleName
│       │   0x10002e3d      e8e0020000     call fcn.10003122
│       │   0x10002e42      59             pop ecx
│       │   ; CODE XREF from fcn.10002e28 @ 0x10002e3a(x)
│       └─> 0x10002e43      8bf8           mov edi, eax
│           0x10002e45      85ff           test edi, edi
│       ┌─< 0x10002e47      0f845e010000   je 0x10002fab
│       │   0x10002e4d      8b3544b00010   mov esi, dword [sym.imp.KERNEL32.dll_GetProcAddress] ; [0x1000b044:4]=0xcc04 reloc.KERNEL32.dll_GetProcAddress
│       │   0x10002e53      68f4b10010     push str.FlsAlloc           ; 0x1000b1f4 ; "FlsAlloc"
│       │   0x10002e58      57             push edi
│       │   0x10002e59      ffd6           call esi
│       │   0x10002e5b      68e8b10010     push str.FlsGetValue        ; 0x1000b1e8 ; "FlsGetValue"
│       │   0x10002e60      57             push edi
│       │   0x10002e61      a340f20010     mov dword [0x1000f240], eax ; [0x1000f240:4]=0
│       │   0x10002e66      ffd6           call esi
│       │   0x10002e68      68dcb10010     push str.FlsSetValue        ; 0x1000b1dc ; "FlsSetValue"
│       │   0x10002e6d      57             push edi
│       │   0x10002e6e      a344f20010     mov dword [0x1000f244], eax ; [0x1000f244:4]=0
│       │   0x10002e73      ffd6           call esi
│       │   0x10002e75      68d4b10010     push str.FlsFree            ; 0x1000b1d4 ; "FlsFree"
│       │   0x10002e7a      57             push edi
│       │   0x10002e7b      a348f20010     mov dword [0x1000f248], eax ; [0x1000f248:4]=0
│       │   0x10002e80      ffd6           call esi
│       │   0x10002e82      833d40f200..   cmp dword [0x1000f240], 0   ; [0x1000f240:4]=0
│       │   0x10002e89      8b3550b00010   mov esi, dword [sym.imp.KERNEL32.dll_TlsSetValue] ; [0x1000b050:4]=0xcc30 reloc.KERNEL32.dll_TlsSetValue ; "0\xcc"
│       │   0x10002e8f      a34cf20010     mov dword [0x1000f24c], eax ; [0x1000f24c:4]=0
│      ┌──< 0x10002e94      7416           je 0x10002eac
│      ││   0x10002e96      833d44f200..   cmp dword [0x1000f244], 0   ; [0x1000f244:4]=0
│     ┌───< 0x10002e9d      740d           je 0x10002eac
│     │││   0x10002e9f      833d48f200..   cmp dword [0x1000f248], 0   ; [0x1000f248:4]=0
│    ┌────< 0x10002ea6      7404           je 0x10002eac
│    ││││   0x10002ea8      85c0           test eax, eax
│   ┌─────< 0x10002eaa      7524           jne 0x10002ed0
│   │││││   ; CODE XREFS from fcn.10002e28 @ 0x10002e94(x), 0x10002e9d(x), 0x10002ea6(x)
│   │└└└──> 0x10002eac      a148b00010     mov eax, dword [sym.imp.KERNEL32.dll_TlsGetValue] ; [0x1000b048:4]=0xcc16 reloc.KERNEL32.dll_TlsGetValue
│   │   │   0x10002eb1      a344f20010     mov dword [0x1000f244], eax ; [0x1000f244:4]=0
│   │   │   0x10002eb6      a154b00010     mov eax, dword [sym.imp.KERNEL32.dll_TlsFree] ; [0x1000b054:4]=0xcc3e reloc.KERNEL32.dll_TlsFree ; ">\xcc"
│   │   │   0x10002ebb      c70540f200..   mov dword [0x1000f240], 0x10002a97 ; [0x1000f240:4]=0
│   │   │   0x10002ec5      893548f20010   mov dword [0x1000f248], esi ; [0x1000f248:4]=0
│   │   │   0x10002ecb      a34cf20010     mov dword [0x1000f24c], eax ; [0x1000f24c:4]=0
│   │   │   ; CODE XREF from fcn.10002e28 @ 0x10002eaa(x)
│   └─────> 0x10002ed0      ff154cb00010   call dword [sym.imp.KERNEL32.dll_TlsAlloc] ; 0x1000b04c ; "$\xcc" ; DWORD TlsAlloc(void)
│       │   0x10002ed6      a37ce10010     mov dword [0x1000e17c], eax ; [0x1000e17c:4]=-1
│       │   0x10002edb      83f8ff         cmp eax, 0xffffffff
│      ┌──< 0x10002ede      0f84cc000000   je 0x10002fb0
│      ││   0x10002ee4      ff3544f20010   push dword [0x1000f244]
│      ││   0x10002eea      50             push eax
│      ││   0x10002eeb      ffd6           call esi
│      ││   0x10002eed      85c0           test eax, eax
│     ┌───< 0x10002eef      0f84bb000000   je 0x10002fb0
│     │││   0x10002ef5      e8ed040000     call fcn.100033e7
│     │││   0x10002efa      ff3540f20010   push dword [0x1000f240]     ; FARPROC arg_8h
│     │││   0x10002f00      e8a5faffff     call fcn.100029aa
│     │││   0x10002f05      ff3544f20010   push dword [0x1000f244]     ; FARPROC arg_8h
│     │││   0x10002f0b      a340f20010     mov dword [0x1000f240], eax ; [0x1000f240:4]=0
│     │││   0x10002f10      e895faffff     call fcn.100029aa
│     │││   0x10002f15      ff3548f20010   push dword [0x1000f248]     ; FARPROC arg_8h
│     │││   0x10002f1b      a344f20010     mov dword [0x1000f244], eax ; [0x1000f244:4]=0
│     │││   0x10002f20      e885faffff     call fcn.100029aa
│     │││   0x10002f25      ff354cf20010   push dword [0x1000f24c]     ; FARPROC arg_8h
│     │││   0x10002f2b      a348f20010     mov dword [0x1000f248], eax ; [0x1000f248:4]=0
│     │││   0x10002f30      e875faffff     call fcn.100029aa
│     │││   0x10002f35      83c410         add esp, 0x10
│     │││   0x10002f38      a34cf20010     mov dword [0x1000f24c], eax ; [0x1000f24c:4]=0
│     │││   0x10002f3d      e8332c0000     call fcn.10005b75
│     │││   0x10002f42      85c0           test eax, eax
│    ┌────< 0x10002f44      7465           je 0x10002fab
│    ││││   0x10002f46      688b2c0010     push fcn.10002c8b           ; 0x10002c8b ; "j\bh\xe8\xc5"
│    ││││   0x10002f4b      ff3540f20010   push dword [0x1000f240]     ; FARPROC arg_8h
│    ││││   0x10002f51      e8cffaffff     call fcn.10002a25
│    ││││   0x10002f56      59             pop ecx
│    ││││   0x10002f57      ffd0           call eax
│    ││││   0x10002f59      a378e10010     mov dword [0x1000e178], eax ; [0x1000e178:4]=-1
│    ││││   0x10002f5e      83f8ff         cmp eax, 0xffffffff
│   ┌─────< 0x10002f61      7448           je 0x10002fab
│   │││││   0x10002f63      6814020000     push 0x214                  ; 532 ; int32_t arg_ch
│   │││││   0x10002f68      6a01           push 1                      ; 1 ; int32_t arg_8h
│   │││││   0x10002f6a      e819010000     call fcn.10003088
│   │││││   0x10002f6f      8bf0           mov esi, eax
│   │││││   0x10002f71      59             pop ecx
│   │││││   0x10002f72      59             pop ecx
│   │││││   0x10002f73      85f6           test esi, esi
│  ┌──────< 0x10002f75      7434           je 0x10002fab
│  ││││││   0x10002f77      56             push esi
│  ││││││   0x10002f78      ff3578e10010   push dword [0x1000e178]
│  ││││││   0x10002f7e      ff3548f20010   push dword [0x1000f248]     ; FARPROC arg_8h
│  ││││││   0x10002f84      e89cfaffff     call fcn.10002a25
│  ││││││   0x10002f89      59             pop ecx
│  ││││││   0x10002f8a      ffd0           call eax
│  ││││││   0x10002f8c      85c0           test eax, eax
│ ┌───────< 0x10002f8e      741b           je 0x10002fab
│ │││││││   0x10002f90      6a00           push 0                      ; int32_t arg_ch
│ │││││││   0x10002f92      56             push esi                    ; int32_t arg_8h
│ │││││││   0x10002f93      e879fbffff     call fcn.10002b11
│ │││││││   0x10002f98      59             pop ecx
│ │││││││   0x10002f99      59             pop ecx
│ │││││││   0x10002f9a      ff1524b00010   call dword [sym.imp.KERNEL32.dll_GetCurrentThreadId] ; 0x1000b024 ; "R\xcb" ; DWORD GetCurrentThreadId(void)
│ │││││││   0x10002fa0      834e04ff       or dword [esi + 4], 0xffffffff ; [0xffffffff:4]=-1 ; -1
│ │││││││   0x10002fa4      8906           mov dword [esi], eax
│ │││││││   0x10002fa6      33c0           xor eax, eax
│ │││││││   0x10002fa8      40             inc eax
│ ────────< 0x10002fa9      eb07           jmp 0x10002fb2
│ │││││││   ; CODE XREFS from fcn.10002e28 @ 0x10002e47(x), 0x10002f44(x), 0x10002f61(x), 0x10002f75(x), 0x10002f8e(x)
│ └└└└──└─> 0x10002fab      e824fbffff     call fcn.10002ad4
│     ││    ; CODE XREFS from fcn.10002e28 @ 0x10002ede(x), 0x10002eef(x)
│     └└──> 0x10002fb0      33c0           xor eax, eax
│           ; CODE XREF from fcn.10002e28 @ 0x10002fa9(x)
│ ────────> 0x10002fb2      5f             pop edi
│           0x10002fb3      5e             pop esi
└           0x10002fb4      c3             ret
=== FUNCTION 0x10003bbd fcn.10003bbd ===
            ; CALL XREFS from fcn.1000163b @ 0x10001665(x), 0x100016f6(x)
┌ 116: fcn.10003bbd ();
│           0x10003bbd      833dac0901..   cmp dword [0x100109ac], 3   ; [0x100109ac:4]=0
│       ┌─< 0x10003bc4      7557           jne 0x10003c1d
│       │   0x10003bc6      53             push ebx
│       │   0x10003bc7      33db           xor ebx, ebx
│       │   0x10003bc9      391d6cf90010   cmp dword [0x1000f96c], ebx ; [0x1000f96c:4]=0
│       │   0x10003bcf      57             push edi
│       │   0x10003bd0      8b3d64b00010   mov edi, dword [sym.imp.KERNEL32.dll_HeapFree] ; [0x1000b064:4]=0xcc88 reloc.KERNEL32.dll_HeapFree
│      ┌──< 0x10003bd6      7e33           jle 0x10003c0b
│      ││   0x10003bd8      56             push esi
│      ││   0x10003bd9      8b3570f90010   mov esi, dword [0x1000f970] ; [0x1000f970:4]=0
│      ││   0x10003bdf      83c610         add esi, 0x10               ; 16
│      ││   ; CODE XREF from fcn.10003bbd @ 0x10003c08(x)
│     ┌───> 0x10003be2      6800800000     push 0x8000                 ; SIZE_T dwSize
│     ╎││   0x10003be7      6a00           push 0                      ; LPVOID lpAddress
│     ╎││   0x10003be9      ff76fc         push dword [esi - 4]
│     ╎││   0x10003bec      ff15a4b00010   call dword [sym.imp.KERNEL32.dll_VirtualFree] ; 0x1000b0a4 ; BOOL VirtualFree(LPVOID lpAddress, SIZE_T dwSize, DWORD dwFreeType)
│     ╎││   0x10003bf2      ff36           push dword [esi]
│     ╎││   0x10003bf4      6a00           push 0
│     ╎││   0x10003bf6      ff3594f30010   push dword [0x1000f394]
│     ╎││   0x10003bfc      ffd7           call edi
│     ╎││   0x10003bfe      83c614         add esi, 0x14               ; 20
│     ╎││   0x10003c01      43             inc ebx
│     ╎││   0x10003c02      3b1d6cf90010   cmp ebx, dword [0x1000f96c] ; [0x1000f96c:4]=0
│     └───< 0x10003c08      7cd8           jl 0x10003be2
│      ││   0x10003c0a      5e             pop esi
│      ││   ; CODE XREF from fcn.10003bbd @ 0x10003bd6(x)
│      └──> 0x10003c0b      ff3570f90010   push dword [0x1000f970]
│       │   0x10003c11      6a00           push 0
│       │   0x10003c13      ff3594f30010   push dword [0x1000f394]
│       │   0x10003c19      ffd7           call edi
│       │   0x10003c1b      5f             pop edi
│       │   0x10003c1c      5b             pop ebx
│       │   ; CODE XREF from fcn.10003bbd @ 0x10003bc4(x)
│       └─> 0x10003c1d      ff3594f30010   push dword [0x1000f394]     ; HANDLE hHeap
│           0x10003c23      ff15a0b00010   call dword [sym.imp.KERNEL32.dll_HeapDestroy] ; 0x1000b0a0 ; BOOL HeapDestroy(HANDLE hHeap)
│           0x10003c29      832594f300..   and dword [0x1000f394], 0   ; [0x1000f394:4]=0
└           0x10003c30      c3             ret
=== FUNCTION 0x10003b41 fcn.10003b41 ===
            ; CALL XREF from fcn.1000163b @ 0x1000166c(x)
┌ 38: fcn.10003b41 ();
│           0x10003b41      8bff           mov edi, edi
│           0x10003b43      56             push esi
│           0x10003b44      b890c50010     mov eax, 0x1000c590
│           0x10003b49      be90c50010     mov esi, 0x1000c590
│           0x10003b4e      57             push edi
│           0x10003b4f      8bf8           mov edi, eax
│           0x10003b51      3bc6           cmp eax, esi
│       ┌─< 0x10003b53      730f           jae 0x10003b64
│       │   ; CODE XREF from fcn.10003b41 @ 0x10003b62(x)
│      ┌──> 0x10003b55      8b07           mov eax, dword [edi]
│      ╎│   0x10003b57      85c0           test eax, eax
│     ┌───< 0x10003b59      7402           je 0x10003b5d
│     │╎│   0x10003b5b      ffd0           call eax
│     │╎│   ; CODE XREF from fcn.10003b41 @ 0x10003b59(x)
│     └───> 0x10003b5d      83c704         add edi, 4
│      ╎│   0x10003b60      3bfe           cmp edi, esi
│      └──< 0x10003b62      72f1           jb 0x10003b55
│       │   ; CODE XREF from fcn.10003b41 @ 0x10003b53(x)
│       └─> 0x10003b64      5f             pop edi
│           0x10003b65      5e             pop esi
└           0x10003b66      c3             ret
=== FUNCTION 0x10003a0a fcn.10003a0a ===
            ; CALL XREF from fcn.1000163b @ 0x1000167c(x)
┌ 311: fcn.10003a0a ();
│ afv: vars(3:sp[0x8..0x10])
│           0x10003a0a      8bff           mov edi, edi
│           0x10003a0c      55             push ebp
│           0x10003a0d      8bec           mov ebp, esp
│           0x10003a0f      a190f30010     mov eax, dword [0x1000f390] ; [0x1000f390:4]=0
│           0x10003a14      83ec0c         sub esp, 0xc
│           0x10003a17      53             push ebx
│           0x10003a18      56             push esi
│           0x10003a19      8b3598b00010   mov esi, dword [sym.imp.KERNEL32.dll_GetEnvironmentStringsW] ; [0x1000b098:4]=0xcd7c reloc.KERNEL32.dll_GetEnvironmentStringsW ; "|\xcd"
│           0x10003a1f      57             push edi
│           0x10003a20      33db           xor ebx, ebx
│           0x10003a22      33ff           xor edi, edi
│           0x10003a24      3bc3           cmp eax, ebx
│       ┌─< 0x10003a26      752e           jne 0x10003a56
│       │   0x10003a28      ffd6           call esi
│       │   0x10003a2a      8bf8           mov edi, eax
│       │   0x10003a2c      3bfb           cmp edi, ebx
│      ┌──< 0x10003a2e      740c           je 0x10003a3c
│      ││   0x10003a30      c70590f300..   mov dword [0x1000f390], 1   ; [0x1000f390:4]=0
│     ┌───< 0x10003a3a      eb23           jmp 0x10003a5f
│     │││   ; CODE XREF from fcn.10003a0a @ 0x10003a2e(x)
│     │└──> 0x10003a3c      ff1514b00010   call dword [sym.imp.KERNEL32.dll_GetLastError] ; 0x1000b014 ; DWORD GetLastError(void)
│     │ │   0x10003a42      83f878         cmp eax, 0x78               ; 'x' ; 120
│     │┌──< 0x10003a45      750a           jne 0x10003a51
│     │││   0x10003a47      6a02           push 2                      ; 2
│     │││   0x10003a49      58             pop eax
│     │││   0x10003a4a      a390f30010     mov dword [0x1000f390], eax ; [0x1000f390:4]=0
│    ┌────< 0x10003a4f      eb05           jmp 0x10003a56
│    ││││   ; CODE XREF from fcn.10003a0a @ 0x10003a45(x)
│    ││└──> 0x10003a51      a190f30010     mov eax, dword [0x1000f390] ; [0x1000f390:4]=0
│    ││ │   ; CODE XREFS from fcn.10003a0a @ 0x10003a26(x), 0x10003a4f(x)
│    └──└─> 0x10003a56      83f801         cmp eax, 1                  ; 1
│     │ ┌─< 0x10003a59      0f8581000000   jne 0x10003ae0
│     │ │   ; CODE XREF from fcn.10003a0a @ 0x10003a3a(x)
│     └───> 0x10003a5f      3bfb           cmp edi, ebx
│      ┌──< 0x10003a61      750f           jne 0x10003a72
│      ││   0x10003a63      ffd6           call esi
│      ││   0x10003a65      8bf8           mov edi, eax
│      ││   0x10003a67      3bfb           cmp edi, ebx
│     ┌───< 0x10003a69      7507           jne 0x10003a72
│     │││   ; CODE XREFS from fcn.10003a0a @ 0x10003ae7(x), 0x10003af3(x), 0x10003b21(x)
│  ┌┌┌────> 0x10003a6b      33c0           xor eax, eax
│ ┌───────< 0x10003a6d      e9ca000000     jmp 0x10003b3c
│ │╎╎╎│││   ; CODE XREFS from fcn.10003a0a @ 0x10003a61(x), 0x10003a69(x)
│ │╎╎╎└└──> 0x10003a72      8bc7           mov eax, edi
│ │╎╎╎  │   0x10003a74      66391f         cmp word [edi], bx
│ │╎╎╎ ┌──< 0x10003a77      740e           je 0x10003a87
│ │╎╎╎ ││   ; CODE XREFS from fcn.10003a0a @ 0x10003a7e(x), 0x10003a85(x)
│ ────┌───> 0x10003a79      40             inc eax
│ │╎╎╎╎││   0x10003a7a      40             inc eax
│ │╎╎╎╎││   0x10003a7b      663918         cmp word [eax], bx
│ ────────< 0x10003a7e      75f9           jne 0x10003a79
│ │╎╎╎╎││   0x10003a80      40             inc eax
│ │╎╎╎╎││   0x10003a81      40             inc eax
│ │╎╎╎╎││   0x10003a82      663918         cmp word [eax], bx
│ │╎╎╎└───< 0x10003a85      75f2           jne 0x10003a79
│ │╎╎╎ ││   ; CODE XREF from fcn.10003a0a @ 0x10003a77(x)
│ │╎╎╎ └──> 0x10003a87      8b3594b00010   mov esi, dword [sym.imp.KERNEL32.dll_WideCharToMultiByte] ; [0x1000b094:4]=0xcd66 reloc.KERNEL32.dll_WideCharToMultiByte ; "f\xcd"
│ │╎╎╎  │   0x10003a8d      53             push ebx
│ │╎╎╎  │   0x10003a8e      53             push ebx
│ │╎╎╎  │   0x10003a8f      53             push ebx
│ │╎╎╎  │   0x10003a90      2bc7           sub eax, edi
│ │╎╎╎  │   0x10003a92      53             push ebx
│ │╎╎╎  │   0x10003a93      d1f8           sar eax, 1
│ │╎╎╎  │   0x10003a95      40             inc eax
│ │╎╎╎  │   0x10003a96      50             push eax
│ │╎╎╎  │   0x10003a97      57             push edi
│ │╎╎╎  │   0x10003a98      53             push ebx
│ │╎╎╎  │   0x10003a99      53             push ebx
│ │╎╎╎  │   0x10003a9a      8945f4         mov dword [var_ch], eax
│ │╎╎╎  │   0x10003a9d      ffd6           call esi
│ │╎╎╎  │   0x10003a9f      8945f8         mov dword [var_8h], eax
│ │╎╎╎  │   0x10003aa2      3bc3           cmp eax, ebx
│ │╎╎╎ ┌──< 0x10003aa4      742f           je 0x10003ad5
│ │╎╎╎ ││   0x10003aa6      50             push eax                    ; int32_t arg_8h
│ │╎╎╎ ││   0x10003aa7      e897f5ffff     call fcn.10003043
│ │╎╎╎ ││   0x10003aac      59             pop ecx
│ │╎╎╎ ││   0x10003aad      8945fc         mov dword [var_4h], eax
│ │╎╎╎ ││   0x10003ab0      3bc3           cmp eax, ebx
│ │╎╎╎┌───< 0x10003ab2      7421           je 0x10003ad5
│ │╎╎╎│││   0x10003ab4      53             push ebx
│ │╎╎╎│││   0x10003ab5      53             push ebx
│ │╎╎╎│││   0x10003ab6      ff75f8         push dword [var_8h]
│ │╎╎╎│││   0x10003ab9      50             push eax
│ │╎╎╎│││   0x10003aba      ff75f4         push dword [var_ch]
│ │╎╎╎│││   0x10003abd      57             push edi
│ │╎╎╎│││   0x10003abe      53             push ebx
│ │╎╎╎│││   0x10003abf      53             push ebx
│ │╎╎╎│││   0x10003ac0      ffd6           call esi
│ │╎╎╎│││   0x10003ac2      85c0           test eax, eax
│ ────────< 0x10003ac4      750c           jne 0x10003ad2
│ │╎╎╎│││   0x10003ac6      ff75fc         push dword [var_4h]         ; LPCWSTR arg_8h
│ │╎╎╎│││   0x10003ac9      e8e7f4ffff     call fcn.10002fb5
│ │╎╎╎│││   0x10003ace      59             pop ecx
│ │╎╎╎│││   0x10003acf      895dfc         mov dword [var_4h], ebx
│ │╎╎╎│││   ; CODE XREF from fcn.10003a0a @ 0x10003ac4(x)
│ ────────> 0x10003ad2      8b5dfc         mov ebx, dword [var_4h]
│ │╎╎╎│││   ; CODE XREFS from fcn.10003a0a @ 0x10003aa4(x), 0x10003ab2(x)
│ │╎╎╎└└──> 0x10003ad5      57             push edi                    ; LPWCH penv
│ │╎╎╎  │   0x10003ad6      ff1590b00010   call dword [sym.imp.KERNEL32.dll_FreeEnvironmentStringsW] ; 0x1000b090 ; "L\xcd" ; BOOL FreeEnvironmentStringsW(LPWCH penv)
│ │╎╎╎  │   0x10003adc      8bc3           mov eax, ebx
│ │╎╎╎ ┌──< 0x10003ade      eb5c           jmp 0x10003b3c
│ │╎╎╎ ││   ; CODE XREF from fcn.10003a0a @ 0x10003a59(x)
│ │╎╎╎ │└─> 0x10003ae0      83f802         cmp eax, 2                  ; 2
│ │╎╎╎ │┌─< 0x10003ae3      7404           je 0x10003ae9
│ │╎╎╎ ││   0x10003ae5      3bc3           cmp eax, ebx
│ │└──────< 0x10003ae7      7582           jne 0x10003a6b
│ │ ╎╎ ││   ; CODE XREF from fcn.10003a0a @ 0x10003ae3(x)
│ │ ╎╎ │└─> 0x10003ae9      ff158cb00010   call dword [sym.imp.KERNEL32.dll_GetEnvironmentStrings] ; 0x1000b08c ; "4\xcd" ; LPCH GetEnvironmentStrings(void)
│ │ ╎╎ │    0x10003aef      8bf0           mov esi, eax
│ │ ╎╎ │    0x10003af1      3bf3           cmp esi, ebx
│ │ └─────< 0x10003af3      0f8472ffffff   je 0x10003a6b
│ │  ╎ │    0x10003af9      381e           cmp byte [esi], bl
│ │  ╎ │┌─< 0x10003afb      740a           je 0x10003b07
│ │  ╎ ││   ; CODE XREFS from fcn.10003a0a @ 0x10003b00(x), 0x10003b05(x)
│ │ ┌─┌───> 0x10003afd      40             inc eax
│ │ ╎╎╎││   0x10003afe      3818           cmp byte [eax], bl
│ │ └─────< 0x10003b00      75fb           jne 0x10003afd
│ │  ╎╎││   0x10003b02      40             inc eax
│ │  ╎╎││   0x10003b03      3818           cmp byte [eax], bl
│ │  ╎└───< 0x10003b05      75f6           jne 0x10003afd
│ │  ╎ ││   ; CODE XREF from fcn.10003a0a @ 0x10003afb(x)
│ │  ╎ │└─> 0x10003b07      2bc6           sub eax, esi
│ │  ╎ │    0x10003b09      40             inc eax
│ │  ╎ │    0x10003b0a      50             push eax                    ; int32_t arg_8h
│ │  ╎ │    0x10003b0b      8945f8         mov dword [var_8h], eax
│ │  ╎ │    0x10003b0e      e830f5ffff     call fcn.10003043
│ │  ╎ │    0x10003b13      8bf8           mov edi, eax
│ │  ╎ │    0x10003b15      59             pop ecx
│ │  ╎ │    0x10003b16      3bfb           cmp edi, ebx
│ │  ╎ │┌─< 0x10003b18      750c           jne 0x10003b26
│ │  ╎ ││   0x10003b1a      56             push esi                    ; LPCH penv
│ │  ╎ ││   0x10003b1b      ff1588b00010   call dword [sym.imp.KERNEL32.dll_FreeEnvironmentStringsA] ; 0x1000b088 ; BOOL FreeEnvironmentStringsA(LPCH penv)
│ │  └────< 0x10003b21      e945ffffff     jmp 0x10003a6b
│ │    ││   ; CODE XREF from fcn.10003a0a @ 0x10003b18(x)
│ │    │└─> 0x10003b26      ff75f8         push dword [var_8h]         ; int32_t arg_10h
│ │    │    0x10003b29      56             push esi                    ; int32_t arg_ch
│ │    │    0x10003b2a      57             push edi                    ; int32_t arg_8h
│ │    │    0x10003b2b      e880390000     call fcn.100074b0
│ │    │    0x10003b30      83c40c         add esp, 0xc
│ │    │    0x10003b33      56             push esi                    ; LPCH penv
│ │    │    0x10003b34      ff1588b00010   call dword [sym.imp.KERNEL32.dll_FreeEnvironmentStringsA] ; 0x1000b088 ; BOOL FreeEnvironmentStringsA(LPCH penv)
│ │    │    0x10003b3a      8bc7           mov eax, edi
│ │    │    ; CODE XREFS from fcn.10003a0a @ 0x10003a6d(x), 0x10003ade(x)
│ └────└──> 0x10003b3c      5f             pop edi
│           0x10003b3d      5e             pop esi
│           0x10003b3e      5b             pop ebx
│           0x10003b3f      c9             leave
└           0x10003b40      c3             ret
=== FUNCTION 0x10003435 fcn.10003435 ===
            ; CALL XREF from fcn.1000163b @ 0x10001686(x)
┌ 582: fcn.10003435 ();
│ afv: vars(6:sp[0x4..0x64])
│           0x10003435      6a54           push 0x54                   ; 'T' ; 84
│           0x10003437      6850c60010     push 0x1000c650             ; int32_t arg_10h
│           0x1000343c      e873090000     call fcn.10003db4
│           0x10003441      33ff           xor edi, edi
│           0x10003443      897dfc         mov dword [var_4h], edi
│           0x10003446      8d459c         lea eax, [lpStartupInfo]
│           0x10003449      50             push eax                    ; LPSTARTUPINFOA lpStartupInfo
│           0x1000344a      ff157cb00010   call dword [sym.imp.KERNEL32.dll_GetStartupInfoA] ; 0x1000b07c ; VOID GetStartupInfoA(LPSTARTUPINFOA lpStartupInfo)
│           0x10003450      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294
│           0x10003457      6a40           push 0x40                   ; '@' ; 64 ; int32_t arg_ch
│           0x10003459      6a20           push 0x20                   ; 32
│           0x1000345b      5e             pop esi
│           0x1000345c      56             push esi                    ; int32_t arg_8h
│           0x1000345d      e826fcffff     call fcn.10003088
│           0x10003462      59             pop ecx
│           0x10003463      59             pop ecx
│           0x10003464      3bc7           cmp eax, edi
│       ┌─< 0x10003466      0f8414020000   je 0x10003680
│       │   0x1000346c      a3c0090110     mov dword [0x100109c0], eax ; [0x100109c0:4]=0
│       │   0x10003471      8935b0090110   mov dword [0x100109b0], esi ; [0x100109b0:4]=0
│       │   0x10003477      8d8800080000   lea ecx, [eax + 0x800]
│      ┌──< 0x1000347d      eb30           jmp 0x100034af
│      ││   ; CODE XREF from fcn.10003435 @ 0x100034b1(x)
│     ┌───> 0x1000347f      c6400400       mov byte [eax + 4], 0
│     ╎││   0x10003483      8308ff         or dword [eax], 0xffffffff  ; [0xffffffff:4]=-1 ; -1
│     ╎││   0x10003486      c640050a       mov byte [eax + 5], 0xa
│     ╎││   0x1000348a      897808         mov dword [eax + 8], edi
│     ╎││   0x1000348d      c6402400       mov byte [eax + 0x24], 0
│     ╎││   0x10003491      c640250a       mov byte [eax + 0x25], 0xa
│     ╎││   0x10003495      c640260a       mov byte [eax + 0x26], 0xa
│     ╎││   0x10003499      897838         mov dword [eax + 0x38], edi
│     ╎││   0x1000349c      c6403400       mov byte [eax + 0x34], 0
│     ╎││   0x100034a0      83c040         add eax, 0x40               ; 64
│     ╎││   0x100034a3      8b0dc0090110   mov ecx, dword [0x100109c0] ; [0x100109c0:4]=0
│     ╎││   0x100034a9      81c100080000   add ecx, 0x800              ; 2048
│     ╎││   ; CODE XREF from fcn.10003435 @ 0x1000347d(x)
│     ╎└──> 0x100034af      3bc1           cmp eax, ecx
│     └───< 0x100034b1      72cc           jb 0x1000347f
│       │   0x100034b3      66397dce       cmp word [var_32h], di
│      ┌──< 0x100034b7      0f840a010000   je 0x100035c7
│      ││   0x100034bd      8b45d0         mov eax, dword [var_30h]
│      ││   0x100034c0      3bc7           cmp eax, edi
│     ┌───< 0x100034c2      0f84ff000000   je 0x100035c7
│     │││   0x100034c8      8b38           mov edi, dword [eax]
│     │││   0x100034ca      8d5804         lea ebx, [eax + 4]
│     │││   0x100034cd      8d043b         lea eax, [ebx + edi]
│     │││   0x100034d0      8945e4         mov dword [var_1ch], eax
│     │││   0x100034d3      be00080000     mov esi, 0x800              ; 2048
│     │││   0x100034d8      3bfe           cmp edi, esi
│    ┌────< 0x100034da      7c02           jl 0x100034de
│    ││││   0x100034dc      8bfe           mov edi, esi
│    ││││   ; CODE XREF from fcn.10003435 @ 0x100034da(x)
│    └────> 0x100034de      c745e00100..   mov dword [var_20h], 1
│    ┌────< 0x100034e5      eb5b           jmp 0x10003542
│    ││││   ; CODE XREF from fcn.10003435 @ 0x10003548(x)
│   ┌─────> 0x100034e7      6a40           push 0x40                   ; '@' ; 64 ; int32_t arg_ch
│   ╎││││   0x100034e9      6a20           push 0x20                   ; 32 ; int32_t arg_8h
│   ╎││││   0x100034eb      e898fbffff     call fcn.10003088
│   ╎││││   0x100034f0      59             pop ecx
│   ╎││││   0x100034f1      59             pop ecx
│   ╎││││   0x100034f2      85c0           test eax, eax
│  ┌──────< 0x100034f4      7456           je 0x1000354c
│  │╎││││   0x100034f6      8b4de0         mov ecx, dword [var_20h]
│  │╎││││   0x100034f9      8d0c8dc009..   lea ecx, [ecx*4 + 0x100109c0]
│  │╎││││   0x10003500      8901           mov dword [ecx], eax
│  │╎││││   0x10003502      8305b00901..   add dword [0x100109b0], 0x20 ; [0x100109b0:4]=0
│  │╎││││   0x10003509      8d9000080000   lea edx, [eax + 0x800]
│ ┌───────< 0x1000350f      eb2a           jmp 0x1000353b
│ ││╎││││   ; CODE XREF from fcn.10003435 @ 0x1000353d(x)
│ ────────> 0x10003511      c6400400       mov byte [eax + 4], 0
│ ││╎││││   0x10003515      8308ff         or dword [eax], 0xffffffff  ; [0xffffffff:4]=-1 ; -1
│ ││╎││││   0x10003518      c640050a       mov byte [eax + 5], 0xa
│ ││╎││││   0x1000351c      83600800       and dword [eax + 8], 0
│ ││╎││││   0x10003520      80602480       and byte [eax + 0x24], 0x80 ; [0x80:1]=255 ; 128
│ ││╎││││   0x10003524      c640250a       mov byte [eax + 0x25], 0xa
│ ││╎││││   0x10003528      c640260a       mov byte [eax + 0x26], 0xa
│ ││╎││││   0x1000352c      83603800       and dword [eax + 0x38], 0
│ ││╎││││   0x10003530      c6403400       mov byte [eax + 0x34], 0
│ ││╎││││   0x10003534      83c040         add eax, 0x40               ; 64
│ ││╎││││   0x10003537      8b11           mov edx, dword [ecx]
│ ││╎││││   0x10003539      03d6           add edx, esi
│ ││╎││││   ; CODE XREF from fcn.10003435 @ 0x1000350f(x)
│ └───────> 0x1000353b      3bc2           cmp eax, edx
│ ────────< 0x1000353d      72d2           jb 0x10003511
│  │╎││││   0x1000353f      ff45e0         inc dword [var_20h]
│  │╎││││   ; CODE XREF from fcn.10003435 @ 0x100034e5(x)
│  │╎└────> 0x10003542      393db0090110   cmp dword [0x100109b0], edi ; [0x100109b0:4]=0
│  │└─────< 0x10003548      7c9d           jl 0x100034e7
│  │ ┌────< 0x1000354a      eb06           jmp 0x10003552
│  │ ││││   ; CODE XREF from fcn.10003435 @ 0x100034f4(x)
│  └──────> 0x1000354c      8b3db0090110   mov edi, dword [0x100109b0] ; [0x100109b0:4]=0
│    ││││   ; CODE XREF from fcn.10003435 @ 0x1000354a(x)
│    └────> 0x10003552      8365e000       and dword [var_20h], 0
│     │││   0x10003556      85ff           test edi, edi
│    ┌────< 0x10003558      7e6d           jle 0x100035c7
│    ││││   ; CODE XREF from fcn.10003435 @ 0x100035c5(x)
│   ┌─────> 0x1000355a      8b45e4         mov eax, dword [var_1ch]
│   ╎││││   0x1000355d      8b08           mov ecx, dword [eax]
│   ╎││││   0x1000355f      83f9ff         cmp ecx, 0xffffffff
│  ┌──────< 0x10003562      7456           je 0x100035ba
│  │╎││││   0x10003564      83f9fe         cmp ecx, 0xfffffffe
│ ┌───────< 0x10003567      7451           je 0x100035ba
│ ││╎││││   0x10003569      8a03           mov al, byte [ebx]
│ ││╎││││   0x1000356b      a801           test al, 1                  ; 1
│ ────────< 0x1000356d      744b           je 0x100035ba
│ ││╎││││   0x1000356f      a808           test al, 8                  ; 8
│ ────────< 0x10003571      750b           jne 0x1000357e
│ ││╎││││   0x10003573      51             push ecx                    ; HANDLE hFile
│ ││╎││││   0x10003574      ff1578b00010   call dword [sym.imp.KERNEL32.dll_GetFileType] ; 0x1000b078 ; DWORD GetFileType(HANDLE hFile)
│ ││╎││││   0x1000357a      85c0           test eax, eax
│ ────────< 0x1000357c      743c           je 0x100035ba
│ ││╎││││   ; CODE XREF from fcn.10003435 @ 0x10003571(x)
│ ────────> 0x1000357e      8b75e0         mov esi, dword [var_20h]
│ ││╎││││   0x10003581      8bc6           mov eax, esi
│ ││╎││││   0x10003583      c1f805         sar eax, 5
│ ││╎││││   0x10003586      83e61f         and esi, 0x1f               ; 31
│ ││╎││││   0x10003589      c1e606         shl esi, 6
│ ││╎││││   0x1000358c      033485c009..   add esi, dword [eax*4 + 0x100109c0] ; [0x100109c0:4]=0
│ ││╎││││   0x10003593      8b45e4         mov eax, dword [var_1ch]
│ ││╎││││   0x10003596      8b00           mov eax, dword [eax]
│ ││╎││││   0x10003598      8906           mov dword [esi], eax
│ ││╎││││   0x1000359a      8a03           mov al, byte [ebx]
│ ││╎││││   0x1000359c      884604         mov byte [esi + 4], al
│ ││╎││││   0x1000359f      68a00f0000     push 0xfa0                  ; 4000 ; DWORD dwSpinCount
│ ││╎││││   0x100035a4      8d460c         lea eax, [esi + 0xc]
│ ││╎││││   0x100035a7      50             push eax                    ; LPCRITICAL_SECTION lpCriticalSection
│ ││╎││││   0x100035a8      e8993d0000     call fcn.10007346
│ ││╎││││   0x100035ad      59             pop ecx
│ ││╎││││   0x100035ae      59             pop ecx
│ ││╎││││   0x100035af      85c0           test eax, eax
│ ────────< 0x100035b1      0f84c9000000   je 0x10003680
│ ││╎││││   0x100035b7      ff4608         inc dword [esi + 8]
│ ││╎││││   ; CODE XREFS from fcn.10003435 @ 0x10003562(x), 0x10003567(x), 0x1000356d(x), 0x1000357c(x)
│ └└──────> 0x100035ba      ff45e0         inc dword [var_20h]
│   ╎││││   0x100035bd      43             inc ebx
│   ╎││││   0x100035be      8345e404       add dword [var_1ch], 4
│   ╎││││   0x100035c2      397de0         cmp dword [var_20h], edi
│   └─────< 0x100035c5      7c93           jl 0x1000355a
│    ││││   ; CODE XREFS from fcn.10003435 @ 0x100034b7(x), 0x100034c2(x), 0x10003558(x)
│    └└└──> 0x100035c7      33db           xor ebx, ebx
│       │   ; CODE XREF from fcn.10003435 @ 0x1000365c(x)
│      ┌──> 0x100035c9      8bf3           mov esi, ebx
│      ╎│   0x100035cb      c1e606         shl esi, 6
│      ╎│   0x100035ce      0335c0090110   add esi, dword [0x100109c0] ; [0x100109c0:4]=0
│      ╎│   0x100035d4      8b06           mov eax, dword [esi]
│      ╎│   0x100035d6      83f8ff         cmp eax, 0xffffffff
│     ┌───< 0x100035d9      740b           je 0x100035e6
│     │╎│   0x100035db      83f8fe         cmp eax, 0xfffffffe
│    ┌────< 0x100035de      7406           je 0x100035e6
│    ││╎│   0x100035e0      804e0480       or byte [esi + 4], 0x80     ; [0x80:1]=255 ; 128
│   ┌─────< 0x100035e4      eb72           jmp 0x10003658
│   │││╎│   ; CODE XREFS from fcn.10003435 @ 0x100035d9(x), 0x100035de(x)
│   │└└───> 0x100035e6      c6460481       mov byte [esi + 4], 0x81    ; [0x81:1]=255 ; 129
│   │  ╎│   0x100035ea      85db           test ebx, ebx
│   │ ┌───< 0x100035ec      7505           jne 0x100035f3
│   │ │╎│   0x100035ee      6af6           push 0xfffffffffffffff6
│   │ │╎│   0x100035f0      58             pop eax
│   │┌────< 0x100035f1      eb0a           jmp 0x100035fd
│   │││╎│   ; CODE XREF from fcn.10003435 @ 0x100035ec(x)
│   ││└───> 0x100035f3      8bc3           mov eax, ebx
│   ││ ╎│   0x100035f5      48             dec eax
│   ││ ╎│   0x100035f6      f7d8           neg eax
│   ││ ╎│   0x100035f8      1bc0           sbb eax, eax
│   ││ ╎│   0x100035fa      83c0f5         add eax, 0xfffffff5
│   ││ ╎│   ; CODE XREF from fcn.10003435 @ 0x100035f1(x)
│   │└────> 0x100035fd      50             push eax                    ; DWORD nStdHandle
│   │  ╎│   0x100035fe      ff1574b00010   call dword [sym.imp.KERNEL32.dll_GetStdHandle] ; 0x1000b074 ; HANDLE GetStdHandle(DWORD nStdHandle)
│   │  ╎│   0x10003604      8bf8           mov edi, eax
│   │  ╎│   0x10003606      83ffff         cmp edi, 0xffffffff
│   │ ┌───< 0x10003609      7443           je 0x1000364e
│   │ │╎│   0x1000360b      85ff           test edi, edi
│   │┌────< 0x1000360d      743f           je 0x1000364e
│   │││╎│   0x1000360f      57             push edi                    ; HANDLE hFile
│   │││╎│   0x10003610      ff1578b00010   call dword [sym.imp.KERNEL32.dll_GetFileType] ; 0x1000b078 ; DWORD GetFileType(HANDLE hFile)
│   │││╎│   0x10003616      85c0           test eax, eax
│  ┌──────< 0x10003618      7434           je 0x1000364e
│  ││││╎│   0x1000361a      893e           mov dword [esi], edi
│  ││││╎│   0x1000361c      25ff000000     and eax, 0xff               ; 255
│  ││││╎│   0x10003621      83f802         cmp eax, 2                  ; 2
│ ┌───────< 0x10003624      7506           jne 0x1000362c
│ │││││╎│   0x10003626      804e0440       or byte [esi + 4], 0x40     ; [0x40:1]=255 ; 64
│ ────────< 0x1000362a      eb09           jmp 0x10003635
│ │││││╎│   ; CODE XREF from fcn.10003435 @ 0x10003624(x)
│ └───────> 0x1000362c      83f803         cmp eax, 3                  ; 3
│ ┌───────< 0x1000362f      7504           jne 0x10003635
│ │││││╎│   0x10003631      804e0408       or byte [esi + 4], 8
│ │││││╎│   ; CODE XREFS from fcn.10003435 @ 0x1000362a(x), 0x1000362f(x)
│ └───────> 0x10003635      68a00f0000     push 0xfa0                  ; 4000 ; DWORD dwSpinCount
│  ││││╎│   0x1000363a      8d460c         lea eax, [esi + 0xc]
│  ││││╎│   0x1000363d      50             push eax                    ; LPCRITICAL_SECTION lpCriticalSection
│  ││││╎│   0x1000363e      e8033d0000     call fcn.10007346
│  ││││╎│   0x10003643      59             pop ecx
│  ││││╎│   0x10003644      59             pop ecx
│  ││││╎│   0x10003645      85c0           test eax, eax
│ ┌───────< 0x10003647      7437           je 0x10003680
│ │││││╎│   0x10003649      ff4608         inc dword [esi + 8]
│ ────────< 0x1000364c      eb0a           jmp 0x10003658
│ │││││╎│   ; CODE XREFS from fcn.10003435 @ 0x10003609(x), 0x1000360d(x), 0x10003618(x)
│ │└─└└───> 0x1000364e      804e0440       or byte [esi + 4], 0x40     ; [0x40:1]=255 ; 64
│ │ │  ╎│   0x10003652      c706feffffff   mov dword [esi], 0xfffffffe ; [0xfffffffe:4]=-1 ; 4294967294
│ │ │  ╎│   ; CODE XREFS from fcn.10003435 @ 0x100035e4(x), 0x1000364c(x)
│ ──└─────> 0x10003658      43             inc ebx
│ │    ╎│   0x10003659      83fb03         cmp ebx, 3                  ; 3
│ │    └──< 0x1000365c      0f8c67ffffff   jl 0x100035c9
│ │     │   0x10003662      ff35b0090110   push dword [0x100109b0]     ; UINT uNumber
│ │     │   0x10003668      ff1570b00010   call dword [sym.imp.KERNEL32.dll_SetHandleCount] ; 0x1000b070 ; UINT SetHandleCount(UINT uNumber)
│ │     │   0x1000366e      33c0           xor eax, eax
│ │    ┌──< 0x10003670      eb11           jmp 0x10003683
..
│ │    ││   ; CODE XREFS from fcn.10003435 @ 0x10003466(x), 0x100035b1(x), 0x10003647(x)
│ └─────└─> 0x10003680      83c8ff         or eax, 0xffffffff          ; -1
│      │    ; CODE XREF from fcn.10003435 @ 0x10003670(x)
│      └──> 0x10003683      e871070000     call fcn.10003df9
└           0x10003688      c3             ret
=== FUNCTION 0x10002ad4 fcn.10002ad4 ===
=== FUNCTION 0x1000394f fcn.1000394f ===
            ; CALL XREF from fcn.1000163b @ 0x10001696(x)
┌ 187: fcn.1000394f ();
│ afv: vars(3:sp[0x8..0x10])
│           0x1000394f      8bff           mov edi, edi
│           0x10003951      55             push ebp
│           0x10003952      8bec           mov ebp, esp
│           0x10003954      83ec0c         sub esp, 0xc
│           0x10003957      53             push ebx
│           0x10003958      33db           xor ebx, ebx
│           0x1000395a      56             push esi
│           0x1000395b      57             push edi
│           0x1000395c      391dcc0a0110   cmp dword [0x10010acc], ebx ; [0x10010acc:4]=0
│       ┌─< 0x10003962      7505           jne 0x10003969
│       │   0x10003964      e8571a0000     call fcn.100053c0
│       │   ; CODE XREF from fcn.1000394f @ 0x10003962(x)
│       └─> 0x10003969      6804010000     push 0x104                  ; 260 ; DWORD nSize
│           0x1000396e      be88f20010     mov esi, 0x1000f288
│           0x10003973      56             push esi                    ; LPSTR lpFilename
│           0x10003974      53             push ebx                    ; HMODULE hModule
│           0x10003975      881d8cf30010   mov byte [0x1000f38c], bl   ; [0x1000f38c:1]=0
│           0x1000397b      ff1584b00010   call dword [sym.imp.KERNEL32.dll_GetModuleFileNameA] ; 0x1000b084 ; DWORD GetModuleFileNameA(HMODULE hModule, LPSTR lpFilename, DWORD nSize)
│           0x10003981      a1d80a0110     mov eax, dword [0x10010ad8] ; [0x10010ad8:4]=0
│           0x10003986      893574f20010   mov dword [0x1000f274], esi ; [0x1000f274:4]=0
│           0x1000398c      3bc3           cmp eax, ebx
│       ┌─< 0x1000398e      7407           je 0x10003997
│       │   0x10003990      8945fc         mov dword [var_4h], eax
│       │   0x10003993      3818           cmp byte [eax], bl
│      ┌──< 0x10003995      7503           jne 0x1000399a
│      ││   ; CODE XREF from fcn.1000394f @ 0x1000398e(x)
│      │└─> 0x10003997      8975fc         mov dword [var_4h], esi
│      │    ; CODE XREF from fcn.1000394f @ 0x10003995(x)
│      └──> 0x1000399a      8b55fc         mov edx, dword [var_4h]
│           0x1000399d      8d45f8         lea eax, [var_8h]
│           0x100039a0      50             push eax                    ; int32_t arg_10h
│           0x100039a1      53             push ebx                    ; uint32_t arg_ch
│           0x100039a2      53             push ebx                    ; uint32_t arg_8h
│           0x100039a3      8d7df4         lea edi, [var_ch]
│           0x100039a6      e80afeffff     call fcn.100037b5
│           0x100039ab      8b45f8         mov eax, dword [var_8h]
│           0x100039ae      83c40c         add esp, 0xc
│           0x100039b1      3dffffff3f     cmp eax, 0x3fffffff
│       ┌─< 0x100039b6      734a           jae 0x10003a02
│       │   0x100039b8      8b4df4         mov ecx, dword [var_ch]
│       │   0x100039bb      83f9ff         cmp ecx, 0xffffffff
│      ┌──< 0x100039be      7342           jae 0x10003a02
│      ││   0x100039c0      8bf8           mov edi, eax
│      ││   0x100039c2      c1e702         shl edi, 2
│      ││   0x100039c5      8d040f         lea eax, [edi + ecx]
│      ││   0x100039c8      3bc1           cmp eax, ecx
│     ┌───< 0x100039ca      7236           jb 0x10003a02
│     │││   0x100039cc      50             push eax                    ; int32_t arg_8h
│     │││   0x100039cd      e871f6ffff     call fcn.10003043
│     │││   0x100039d2      8bf0           mov esi, eax
│     │││   0x100039d4      59             pop ecx
│     │││   0x100039d5      3bf3           cmp esi, ebx
│    ┌────< 0x100039d7      7429           je 0x10003a02
│    ││││   0x100039d9      8b55fc         mov edx, dword [var_4h]
│    ││││   0x100039dc      8d45f8         lea eax, [var_8h]
│    ││││   0x100039df      50             push eax                    ; int32_t arg_10h
│    ││││   0x100039e0      03fe           add edi, esi
│    ││││   0x100039e2      57             push edi                    ; uint32_t arg_ch
│    ││││   0x100039e3      56             push esi                    ; uint32_t arg_8h
│    ││││   0x100039e4      8d7df4         lea edi, [var_ch]
│    ││││   0x100039e7      e8c9fdffff     call fcn.100037b5
│    ││││   0x100039ec      8b45f8         mov eax, dword [var_8h]
│    ││││   0x100039ef      83c40c         add esp, 0xc
│    ││││   0x100039f2      48             dec eax
│    ││││   0x100039f3      a358f20010     mov dword [0x1000f258], eax ; [0x1000f258:4]=0
│    ││││   0x100039f8      89355cf20010   mov dword [0x1000f25c], esi ; [0x1000f25c:4]=0
│    ││││   0x100039fe      33c0           xor eax, eax
│   ┌─────< 0x10003a00      eb03           jmp 0x10003a05
│   │││││   ; CODE XREFS from fcn.1000394f @ 0x100039b6(x), 0x100039be(x), 0x100039ca(x), 0x100039d7(x)
│   │└└└└─> 0x10003a02      83c8ff         or eax, 0xffffffff          ; -1
│   │       ; CODE XREF from fcn.1000394f @ 0x10003a00(x)
│   └─────> 0x10003a05      5f             pop edi
│           0x10003a06      5e             pop esi
│           0x10003a07      5b             pop ebx
│           0x10003a08      c9             leave
└           0x10003a09      c3             ret
=== FUNCTION 0x100036d7 fcn.100036d7 ===
            ; CALL XREF from fcn.1000163b @ 0x1000169f(x)
┌ 222: fcn.100036d7 ();
│           0x100036d7      833dcc0a01..   cmp dword [0x10010acc], 0   ; [0x10010acc:4]=0
│       ┌─< 0x100036de      7505           jne 0x100036e5
│       │   0x100036e0      e8db1c0000     call fcn.100053c0
│       │   ; CODE XREF from fcn.100036d7 @ 0x100036de(x)
│       └─> 0x100036e5      56             push esi
│           0x100036e6      8b3504ef0010   mov esi, dword [0x1000ef04] ; [0x1000ef04:4]=0
│           0x100036ec      57             push edi
│           0x100036ed      33ff           xor edi, edi
│           0x100036ef      85f6           test esi, esi
│       ┌─< 0x100036f1      7518           jne 0x1000370b
│       │   ; CODE XREF from fcn.100036d7 @ 0x10003726(x)
│      ┌──> 0x100036f3      83c8ff         or eax, 0xffffffff          ; -1
│     ┌───< 0x100036f6      e9a0000000     jmp 0x1000379b
│     │╎│   ; CODE XREF from fcn.100036d7 @ 0x1000370f(x)
│    ┌────> 0x100036fb      3c3d           cmp al, 0x3d                ; '=' ; 61
│   ┌─────< 0x100036fd      7401           je 0x10003700
│   │╎│╎│   0x100036ff      47             inc edi
│   │╎│╎│   ; CODE XREF from fcn.100036d7 @ 0x100036fd(x)
│   └─────> 0x10003700      56             push esi                    ; int32_t arg_4h
│    ╎│╎│   0x10003701      e8ca210000     call fcn.100058d0
│    ╎│╎│   0x10003706      59             pop ecx
│    ╎│╎│   0x10003707      8d740601       lea esi, [esi + eax + 1]
│    ╎│╎│   ; CODE XREF from fcn.100036d7 @ 0x100036f1(x)
│    ╎│╎└─> 0x1000370b      8a06           mov al, byte [esi]
│    ╎│╎    0x1000370d      84c0           test al, al
│    └────< 0x1000370f      75ea           jne 0x100036fb
│     │╎    0x10003711      6a04           push 4                      ; 4 ; int32_t arg_ch
│     │╎    0x10003713      47             inc edi
│     │╎    0x10003714      57             push edi                    ; int32_t arg_8h
│     │╎    0x10003715      e86ef9ffff     call fcn.10003088
│     │╎    0x1000371a      8bf8           mov edi, eax
│     │╎    0x1000371c      59             pop ecx
│     │╎    0x1000371d      59             pop ecx
│     │╎    0x1000371e      893d64f20010   mov dword [0x1000f264], edi ; [0x1000f264:4]=0
│     │╎    0x10003724      85ff           test edi, edi
│     │└──< 0x10003726      74cb           je 0x100036f3
│     │     0x10003728      8b3504ef0010   mov esi, dword [0x1000ef04] ; [0x1000ef04:4]=0
│     │     0x1000372e      53             push ebx
│     │ ┌─< 0x1000372f      eb42           jmp 0x10003773
│     │ │   ; CODE XREF from fcn.100036d7 @ 0x10003776(x)
│     │┌──> 0x10003731      56             push esi                    ; int32_t arg_4h
│     │╎│   0x10003732      e899210000     call fcn.100058d0
│     │╎│   0x10003737      8bd8           mov ebx, eax
│     │╎│   0x10003739      43             inc ebx
│     │╎│   0x1000373a      803e3d         cmp byte [esi], 0x3d        ; '='
│     │╎│   0x1000373d      59             pop ecx
│    ┌────< 0x1000373e      7431           je 0x10003771
│    ││╎│   0x10003740      6a01           push 1                      ; 1 ; int32_t arg_ch
│    ││╎│   0x10003742      53             push ebx                    ; int32_t arg_8h
│    ││╎│   0x10003743      e840f9ffff     call fcn.10003088
│    ││╎│   0x10003748      59             pop ecx
│    ││╎│   0x10003749      59             pop ecx
│    ││╎│   0x1000374a      8907           mov dword [edi], eax
│    ││╎│   0x1000374c      85c0           test eax, eax
│   ┌─────< 0x1000374e      744e           je 0x1000379e
│   │││╎│   0x10003750      56             push esi                    ; int32_t arg_10h
│   │││╎│   0x10003751      53             push ebx                    ; int32_t arg_ch
│   │││╎│   0x10003752      50             push eax                    ; int32_t arg_8h
│   │││╎│   0x10003753      e8853c0000     call fcn.100073dd
│   │││╎│   0x10003758      83c40c         add esp, 0xc
│   │││╎│   0x1000375b      85c0           test eax, eax
│  ┌──────< 0x1000375d      740f           je 0x1000376e
│  ││││╎│   0x1000375f      33c0           xor eax, eax
│  ││││╎│   0x10003761      50             push eax
│  ││││╎│   0x10003762      50             push eax
│  ││││╎│   0x10003763      50             push eax
│  ││││╎│   0x10003764      50             push eax
│  ││││╎│   0x10003765      50             push eax
│  ││││╎│   0x10003766      e833e2ffff     call fcn.1000199e
│  ││││╎│   0x1000376b      83c414         add esp, 0x14
│  ││││╎│   ; CODE XREF from fcn.100036d7 @ 0x1000375d(x)
│  └──────> 0x1000376e      83c704         add edi, 4
│   │││╎│   ; CODE XREF from fcn.100036d7 @ 0x1000373e(x)
│   │└────> 0x10003771      03f3           add esi, ebx
│   │ │╎│   ; CODE XREF from fcn.100036d7 @ 0x1000372f(x)
│   │ │╎└─> 0x10003773      803e00         cmp byte [esi], 0
│   │ │└──< 0x10003776      75b9           jne 0x10003731
│   │ │     0x10003778      ff3504ef0010   push dword [0x1000ef04]     ; LPCWSTR arg_8h
│   │ │     0x1000377e      e832f8ffff     call fcn.10002fb5
│   │ │     0x10003783      832504ef00..   and dword [0x1000ef04], 0   ; [0x1000ef04:4]=0
│   │ │     0x1000378a      832700         and dword [edi], 0
│   │ │     0x1000378d      c705c00a01..   mov dword [0x10010ac0], 1   ; [0x10010ac0:4]=0
│   │ │     0x10003797      33c0           xor eax, eax
│   │ │     ; CODE XREF from fcn.100036d7 @ 0x100037b3(x)
│   │ │ ┌─> 0x10003799      59             pop ecx
│   │ │ ╎   0x1000379a      5b             pop ebx
│   │ │ ╎   ; CODE XREF from fcn.100036d7 @ 0x100036f6(x)
│   │ └───> 0x1000379b      5f             pop edi
│   │   ╎   0x1000379c      5e             pop esi
│   │   ╎   0x1000379d      c3             ret
│   │   ╎   ; CODE XREF from fcn.100036d7 @ 0x1000374e(x)
│   └─────> 0x1000379e      ff3564f20010   push dword [0x1000f264]     ; LPCWSTR arg_8h
│       ╎   0x100037a4      e80cf8ffff     call fcn.10002fb5
│       ╎   0x100037a9      832564f200..   and dword [0x1000f264], 0   ; [0x1000f264:4]=0
│       ╎   0x100037b0      83c8ff         or eax, 0xffffffff          ; -1
└       └─< 0x100037b3      ebe4           jmp 0x10003799
=== FUNCTION 0x10003211 fcn.10003211 ===
            ; CALL XREF from fcn.1000163b @ 0x100016aa(x)
┌ 133: fcn.10003211 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10003211      8bff           mov edi, edi
│           0x10003213      55             push ebp
│           0x10003214      8bec           mov ebp, esp
│           0x10003216      833dd00a01..   cmp dword [0x10010ad0], 0   ; [0x10010ad0:4]=0
│       ┌─< 0x1000321d      7419           je 0x10003238
│       │   0x1000321f      68d00a0110     push 0x10010ad0
│       │   0x10003224      e8d73d0000     call fcn.10007000
│       │   0x10003229      59             pop ecx
│       │   0x1000322a      85c0           test eax, eax
│      ┌──< 0x1000322c      740a           je 0x10003238
│      ││   0x1000322e      ff7508         push dword [arg_8h]
│      ││   0x10003231      ff15d00a0110   call dword [0x10010ad0]
│      ││   0x10003237      59             pop ecx
│      ││   ; CODE XREFS from fcn.10003211 @ 0x1000321d(x), 0x1000322c(x)
│      └└─> 0x10003238      e84d260000     call fcn.1000588a
│           0x1000323d      6854b10010     push 0x1000b154             ; uint32_t arg_ch
│           0x10003242      6840b10010     push 0x1000b140             ; int32_t arg_8h
│           0x10003247      e8a1ffffff     call fcn.100031ed
│           0x1000324c      59             pop ecx
│           0x1000324d      59             pop ecx
│           0x1000324e      85c0           test eax, eax
│       ┌─< 0x10003250      7542           jne 0x10003294
│       │   0x10003252      68673b0010     push 0x10003b67             ; 'g;' ; int32_t arg_8h
│       │   0x10003257      e8e93c0000     call fcn.10006f45
│       │   0x1000325c      b838b10010     mov eax, 0x1000b138
│       │   0x10003261      c704243cb1..   mov dword [esp], 0x1000b13c ; [0x1000b13c:4]=0 ; uint32_t arg_8h
│       │   0x10003268      e863ffffff     call fcn.100031d0
│       │   0x1000326d      833dd40a01..   cmp dword [0x10010ad4], 0   ; [0x10010ad4:4]=0
│       │   0x10003274      59             pop ecx
│      ┌──< 0x10003275      741b           je 0x10003292
│      ││   0x10003277      68d40a0110     push 0x10010ad4
│      ││   0x1000327c      e87f3d0000     call fcn.10007000
│      ││   0x10003281      59             pop ecx
│      ││   0x10003282      85c0           test eax, eax
│     ┌───< 0x10003284      740c           je 0x10003292
│     │││   0x10003286      6a00           push 0
│     │││   0x10003288      6a02           push 2                      ; 2
│     │││   0x1000328a      6a00           push 0
│     │││   0x1000328c      ff15d40a0110   call dword [0x10010ad4]
│     │││   ; CODE XREFS from fcn.10003211 @ 0x10003275(x), 0x10003284(x)
│     └└──> 0x10003292      33c0           xor eax, eax
│       │   ; CODE XREF from fcn.10003211 @ 0x10003250(x)
│       └─> 0x10003294      5d             pop ebp
└           0x10003295      c3             ret
=== FUNCTION 0x10003689 fcn.10003689 ===
            ; CALL XREFS from fcn.1000163b @ 0x100016bf(x), 0x100016ec(x)
┌ 78: fcn.10003689 ();
│           0x10003689      8bff           mov edi, edi
│           0x1000368b      56             push esi
│           0x1000368c      57             push edi
│           0x1000368d      bec0090110     mov esi, 0x100109c0
│           ; CODE XREF from fcn.10003689 @ 0x100036d2(x)
│       ┌─> 0x10003692      8b3e           mov edi, dword [esi]
│       ╎   0x10003694      85ff           test edi, edi
│      ┌──< 0x10003696      7431           je 0x100036c9
│      │╎   0x10003698      8d8700080000   lea eax, [edi + 0x800]
│     ┌───< 0x1000369e      eb1a           jmp 0x100036ba
│     ││╎   ; CODE XREF from fcn.10003689 @ 0x100036bc(x)
│    ┌────> 0x100036a0      837f0800       cmp dword [edi + 8], 0
│   ┌─────< 0x100036a4      740a           je 0x100036b0
│   │╎││╎   0x100036a6      8d470c         lea eax, [edi + 0xc]
│   │╎││╎   0x100036a9      50             push eax                    ; LPCRITICAL_SECTION lpCriticalSection
│   │╎││╎   0x100036aa      ff1580b00010   call dword [sym.imp.KERNEL32.dll_DeleteCriticalSection] ; 0x1000b080 ; VOID DeleteCriticalSection(LPCRITICAL_SECTION lpCriticalSection)
│   │╎││╎   ; CODE XREF from fcn.10003689 @ 0x100036a4(x)
│   └─────> 0x100036b0      8b06           mov eax, dword [esi]
│    ╎││╎   0x100036b2      83c740         add edi, 0x40               ; 64
│    ╎││╎   0x100036b5      0500080000     add eax, 0x800              ; 2048
│    ╎││╎   ; CODE XREF from fcn.10003689 @ 0x1000369e(x)
│    ╎└───> 0x100036ba      3bf8           cmp edi, eax
│    └────< 0x100036bc      72e2           jb 0x100036a0
│      │╎   0x100036be      ff36           push dword [esi]            ; LPCWSTR arg_8h
│      │╎   0x100036c0      e8f0f8ffff     call fcn.10002fb5
│      │╎   0x100036c5      832600         and dword [esi], 0
│      │╎   0x100036c8      59             pop ecx
│      │╎   ; CODE XREF from fcn.10003689 @ 0x10003696(x)
│      └──> 0x100036c9      83c604         add esi, 4
│       ╎   0x100036cc      81fec00a0110   cmp esi, 0x10010ac0
│       └─< 0x100036d2      7cbe           jl 0x10003692
│           0x100036d4      5f             pop edi
│           0x100036d5      5e             pop esi
└           0x100036d6      c3             ret
=== FUNCTION 0x100033d8 fcn.100033d8 ===
            ; CALL XREF from fcn.1000163b @ 0x100016e2(x)
┌ 15: fcn.100033d8 ();
│           0x100033d8      6a01           push 1                      ; 1 ; uint32_t arg_10h
│           0x100033da      6a00           push 0                      ; uint32_t arg_ch
│           0x100033dc      6a00           push 0                      ; int32_t arg_8h
│           0x100033de      e8b3feffff     call fcn.10003296
│           0x100033e3      83c40c         add esp, 0xc
└           0x100033e6      c3             ret
=== FUNCTION 0x10003296 fcn.10003296 ===
            ; CALL XREF from fcn.100033c2 @ 0x100033ce(x)
            ; CALL XREF from fcn.100033d8 @ 0x100033de(x)
┌ 300: fcn.10003296 (int32_t arg_8h, uint32_t arg_ch, uint32_t arg_10h);
│ `- args(sp[0x8..0x10]) vars(5:sp[0x4..0x28])
│           0x10003296      6a18           push 0x18                   ; 24
│           0x10003298      6830c60010     push 0x1000c630             ; int32_t arg_10h
│           0x1000329d      e8120b0000     call fcn.10003db4
│           0x100032a2      6a08           push 8                      ; 8 ; int32_t arg_8h
│           0x100032a4      e8482a0000     call fcn.10005cf1
│           0x100032a9      59             pop ecx
│           0x100032aa      8365fc00       and dword [var_4h], 0
│           0x100032ae      33db           xor ebx, ebx
│           0x100032b0      43             inc ebx
│           0x100032b1      391d84f20010   cmp dword [0x1000f284], ebx ; [0x1000f284:4]=0
│       ┌─< 0x100032b7      0f84c5000000   je 0x10003382
│       │   0x100032bd      891d80f20010   mov dword [0x1000f280], ebx ; [0x1000f280:4]=0
│       │   0x100032c3      8a4510         mov al, byte [arg_10h]
│       │   0x100032c6      a27cf20010     mov byte [0x1000f27c], al   ; [0x1000f27c:1]=0
│       │   0x100032cb      837d0c00       cmp dword [arg_ch], 0
│      ┌──< 0x100032cf      0f859d000000   jne 0x10003372
│      ││   0x100032d5      ff35c80a0110   push dword [0x10010ac8]     ; FARPROC arg_8h
│      ││   0x100032db      e845f7ffff     call fcn.10002a25
│      ││   0x100032e0      59             pop ecx
│      ││   0x100032e1      8bf8           mov edi, eax
│      ││   0x100032e3      897dd8         mov dword [var_28h], edi
│      ││   0x100032e6      85ff           test edi, edi
│     ┌───< 0x100032e8      7478           je 0x10003362
│     │││   0x100032ea      ff35c40a0110   push dword [0x10010ac4]     ; FARPROC arg_8h
│     │││   0x100032f0      e830f7ffff     call fcn.10002a25
│     │││   0x100032f5      59             pop ecx
│     │││   0x100032f6      8bf0           mov esi, eax
│     │││   0x100032f8      8975dc         mov dword [var_24h], esi
│     │││   0x100032fb      897de4         mov dword [var_1ch], edi
│     │││   0x100032fe      8975e0         mov dword [var_20h], esi
│     │││   ; CODE XREFS from fcn.10003296 @ 0x10003312(x), 0x10003360(x)
│   ┌┌────> 0x10003301      83ee04         sub esi, 4
│   ╎╎│││   0x10003304      8975dc         mov dword [var_24h], esi
│   ╎╎│││   0x10003307      3bf7           cmp esi, edi
│  ┌──────< 0x10003309      7257           jb 0x10003362
│  │╎╎│││   0x1000330b      e80cf7ffff     call fcn.10002a1c
│  │╎╎│││   0x10003310      3906           cmp dword [esi], eax
│  │└─────< 0x10003312      74ed           je 0x10003301
│  │ ╎│││   0x10003314      3bf7           cmp esi, edi
│  │┌─────< 0x10003316      724a           jb 0x10003362
│  ││╎│││   0x10003318      ff36           push dword [esi]
│  ││╎│││   0x1000331a      e806f7ffff     call fcn.10002a25
│  ││╎│││   0x1000331f      8bf8           mov edi, eax
│  ││╎│││   0x10003321      e8f6f6ffff     call fcn.10002a1c
│  ││╎│││   0x10003326      8906           mov dword [esi], eax
│  ││╎│││   0x10003328      ffd7           call edi
│  ││╎│││   0x1000332a      ff35c80a0110   push dword [0x10010ac8]     ; FARPROC arg_8h
│  ││╎│││   0x10003330      e8f0f6ffff     call fcn.10002a25
│  ││╎│││   0x10003335      8bf8           mov edi, eax
│  ││╎│││   0x10003337      ff35c40a0110   push dword [0x10010ac4]     ; FARPROC arg_8h
│  ││╎│││   0x1000333d      e8e3f6ffff     call fcn.10002a25
│  ││╎│││   0x10003342      83c40c         add esp, 0xc
│  ││╎│││   0x10003345      397de4         cmp dword [var_1ch], edi
│ ┌───────< 0x10003348      7505           jne 0x1000334f
│ │││╎│││   0x1000334a      3945e0         cmp dword [var_20h], eax
│ ────────< 0x1000334d      740e           je 0x1000335d
│ │││╎│││   ; CODE XREF from fcn.10003296 @ 0x10003348(x)
│ └───────> 0x1000334f      897de4         mov dword [var_1ch], edi
│  ││╎│││   0x10003352      897dd8         mov dword [var_28h], edi
│  ││╎│││   0x10003355      8945e0         mov dword [var_20h], eax
│  ││╎│││   0x10003358      8bf0           mov esi, eax
│  ││╎│││   0x1000335a      8975dc         mov dword [var_24h], esi
│  ││╎│││   ; CODE XREF from fcn.10003296 @ 0x1000334d(x)
│ ────────> 0x1000335d      8b7dd8         mov edi, dword [var_28h]
│  ││└────< 0x10003360      eb9f           jmp 0x10003301
│  ││ │││   ; CODE XREFS from fcn.10003296 @ 0x100032e8(x), 0x10003309(x), 0x10003316(x)
│  └└─└───> 0x10003362      6864b10010     push 0x1000b164             ; uint32_t arg_8h
│      ││   0x10003367      b858b10010     mov eax, 0x1000b158
│      ││   0x1000336c      e85ffeffff     call fcn.100031d0
│      ││   0x10003371      59             pop ecx
│      ││   ; CODE XREF from fcn.10003296 @ 0x100032cf(x)
│      └──> 0x10003372      686cb10010     push 0x1000b16c             ; uint32_t arg_8h
│       │   0x10003377      b868b10010     mov eax, 0x1000b168
│       │   0x1000337c      e84ffeffff     call fcn.100031d0
│       │   0x10003381      59             pop ecx
│       │   ; CODE XREF from fcn.10003296 @ 0x100032b7(x)
│       └─> 0x10003382      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294 ; int32_t arg_ch
│           0x10003389      e81f000000     call 0x100033ad
│           0x1000338e      837d1000       cmp dword [arg_10h], 0
│       ┌─< 0x10003392      7528           jne 0x100033bc
│       │   0x10003394      891d84f20010   mov dword [0x1000f284], ebx ; [0x1000f284:4]=0
│       │   0x1000339a      6a08           push 8                      ; 8 ; int32_t arg_8h
│       │   0x1000339c      e876280000     call fcn.10005c17
│       │   0x100033a1      59             pop ecx
│       │   0x100033a2      ff7508         push dword [arg_8h]         ; UINT uExitCode
│       │   0x100033a5      e8fcfdffff     call fcn.100031a6
│       │   0x100033aa      33db           xor ebx, ebx
│       │   0x100033ac      43             inc ebx
│       │   ; CALL XREF from fcn.10003296 @ 0x10003389(x)
│       │   0x100033ad      837d1000       cmp dword [arg_10h], 0
│      ┌──< 0x100033b1      7408           je 0x100033bb
│      ││   0x100033b3      6a08           push 8                      ; 8 ; int32_t arg_8h
│      ││   0x100033b5      e85d280000     call fcn.10005c17
│      ││   0x100033ba      59             pop ecx
│      ││   ; CODE XREF from fcn.10003296 @ 0x100033b1(x)
│      └──> 0x100033bb      c3             ret
│       │   ; CODE XREF from fcn.10003296 @ 0x10003392(x)
│       └─> 0x100033bc      e8380a0000     call fcn.10003df9
└           0x100033c1      c3             ret
=== FUNCTION 0x10002aa0 fcn.10002aa0 ===
            ; CALL XREF from fcn.1000163b @ 0x10001702(x)
            ; CALL XREF from fcn.10002bf8 @ 0x10002c0a(x)
┌ 52: fcn.10002aa0 ();
│           0x10002aa0      8bff           mov edi, edi
│           0x10002aa2      56             push esi
│           0x10002aa3      ff357ce10010   push dword [0x1000e17c]     ; DWORD dwTlsIndex
│           0x10002aa9      ff1548b00010   call dword [sym.imp.KERNEL32.dll_TlsGetValue] ; 0x1000b048 ; LPVOID TlsGetValue(DWORD dwTlsIndex)
│           0x10002aaf      8bf0           mov esi, eax
│           0x10002ab1      85f6           test esi, esi
│       ┌─< 0x10002ab3      751b           jne 0x10002ad0
│       │   0x10002ab5      ff3544f20010   push dword [0x1000f244]     ; FARPROC arg_8h
│       │   0x10002abb      e865ffffff     call fcn.10002a25
│       │   0x10002ac0      59             pop ecx
│       │   0x10002ac1      8bf0           mov esi, eax
│       │   0x10002ac3      56             push esi                    ; LPVOID lpTlsValue
│       │   0x10002ac4      ff357ce10010   push dword [0x1000e17c]     ; DWORD dwTlsIndex
│       │   0x10002aca      ff1550b00010   call dword [sym.imp.KERNEL32.dll_TlsSetValue] ; 0x1000b050 ; "0\xcc" ; BOOL TlsSetValue(DWORD dwTlsIndex, LPVOID lpTlsValue)
│       │   ; CODE XREF from fcn.10002aa0 @ 0x10002ab3(x)
│       └─> 0x10002ad0      8bc6           mov eax, esi
│           0x10002ad2      5e             pop esi
└           0x10002ad3      c3             ret
=== FUNCTION 0x10002a25 fcn.10002a25 ===
            ; XREFS(27)
┌ 114: fcn.10002a25 (FARPROC arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10002a25      8bff           mov edi, edi
│           0x10002a27      55             push ebp
│           0x10002a28      8bec           mov ebp, esp
│           0x10002a2a      56             push esi
│           0x10002a2b      ff357ce10010   push dword [0x1000e17c]
│           0x10002a31      8b3548b00010   mov esi, dword [sym.imp.KERNEL32.dll_TlsGetValue] ; [0x1000b048:4]=0xcc16 reloc.KERNEL32.dll_TlsGetValue
│           0x10002a37      ffd6           call esi
│           0x10002a39      85c0           test eax, eax
│       ┌─< 0x10002a3b      7421           je 0x10002a5e
│       │   0x10002a3d      a178e10010     mov eax, dword [0x1000e178] ; [0x1000e178:4]=-1
│       │   0x10002a42      83f8ff         cmp eax, 0xffffffff
│      ┌──< 0x10002a45      7417           je 0x10002a5e
│      ││   0x10002a47      50             push eax
│      ││   0x10002a48      ff357ce10010   push dword [0x1000e17c]
│      ││   0x10002a4e      ffd6           call esi
│      ││   0x10002a50      ffd0           call eax
│      ││   0x10002a52      85c0           test eax, eax
│     ┌───< 0x10002a54      7408           je 0x10002a5e
│     │││   0x10002a56      8b80fc010000   mov eax, dword [eax + 0x1fc]
│    ┌────< 0x10002a5c      eb27           jmp 0x10002a85
│    ││││   ; CODE XREFS from fcn.10002a25 @ 0x10002a3b(x), 0x10002a45(x), 0x10002a54(x)
│    │└└└─> 0x10002a5e      bea8b10010     mov esi, str.KERNEL32.DLL   ; 0x1000b1a8 ; "KERNEL32.DLL"
│    │      0x10002a63      56             push esi                    ; LPCWSTR lpModuleName
│    │      0x10002a64      ff1540b00010   call dword [sym.imp.KERNEL32.dll_GetModuleHandleW] ; 0x1000b040 ; HMODULE GetModuleHandleW(LPCWSTR lpModuleName)
│    │      0x10002a6a      85c0           test eax, eax
│    │  ┌─< 0x10002a6c      750b           jne 0x10002a79
│    │  │   0x10002a6e      56             push esi                    ; LPCWSTR lpModuleName
│    │  │   0x10002a6f      e8ae060000     call fcn.10003122
│    │  │   0x10002a74      59             pop ecx
│    │  │   0x10002a75      85c0           test eax, eax
│    │ ┌──< 0x10002a77      7418           je 0x10002a91
│    │ ││   ; CODE XREF from fcn.10002a25 @ 0x10002a6c(x)
│    │ │└─> 0x10002a79      68c4b10010     push str.DecodePointer      ; 0x1000b1c4 ; "DecodePointer" ; LPCSTR lpProcName
│    │ │    0x10002a7e      50             push eax                    ; HMODULE hModule
│    │ │    0x10002a7f      ff1544b00010   call dword [sym.imp.KERNEL32.dll_GetProcAddress] ; 0x1000b044 ; FARPROC GetProcAddress(HMODULE hModule, LPCSTR lpProcName)
│    │ │    ; CODE XREF from fcn.10002a25 @ 0x10002a5c(x)
│    └────> 0x10002a85      85c0           test eax, eax
│      │┌─< 0x10002a87      7408           je 0x10002a91
│      ││   0x10002a89      ff7508         push dword [arg_8h]
│      ││   0x10002a8c      ffd0           call eax
│      ││   0x10002a8e      894508         mov dword [arg_8h], eax
│      ││   ; CODE XREFS from fcn.10002a25 @ 0x10002a77(x), 0x10002a87(x)
│      └└─> 0x10002a91      8b4508         mov eax, dword [arg_8h]
│           0x10002a94      5e             pop esi
│           0x10002a95      5d             pop ebp
└           0x10002a96      c3             ret
=== FUNCTION 0x10003088 fcn.10003088 ===
            ; XREFS: CALL 0x1000170e  CALL 0x10002c1e  CALL 0x10002f6a  
            ; XREFS: CALL 0x1000345d  CALL 0x100034eb  CALL 0x10003715  
            ; XREFS: CALL 0x10003743  CALL 0x10004b3c  CALL 0x10004b55  
            ; XREFS: CALL 0x10006edf  CALL 0x10009d5d  
┌ 76: fcn.10003088 (int32_t arg_8h, int32_t arg_ch);
│ `- args(sp[0x4..0x8])
│           0x10003088      8bff           mov edi, edi
│           0x1000308a      55             push ebp
│           0x1000308b      8bec           mov ebp, esp
│           0x1000308d      56             push esi
│           0x1000308e      57             push edi
│           0x1000308f      33f6           xor esi, esi
│           ; CODE XREF from fcn.10003088 @ 0x100030cc(x)
│       ┌─> 0x10003091      6a00           push 0                      ; int32_t arg_10h
│       ╎   0x10003093      ff750c         push dword [arg_ch]         ; signed int arg_ch
│       ╎   0x10003096      ff7508         push dword [arg_8h]         ; int32_t arg_8h
│       ╎   0x10003099      e863380000     call fcn.10006901
│       ╎   0x1000309e      8bf8           mov edi, eax
│       ╎   0x100030a0      83c40c         add esp, 0xc
│       ╎   0x100030a3      85ff           test edi, edi
│      ┌──< 0x100030a5      7527           jne 0x100030ce
│      │╎   0x100030a7      390550f20010   cmp dword [0x1000f250], eax ; [0x1000f250:4]=0
│     ┌───< 0x100030ad      761f           jbe 0x100030ce
│     ││╎   0x100030af      56             push esi                    ; DWORD dwMilliseconds
│     ││╎   0x100030b0      ff1568b00010   call dword [sym.imp.KERNEL32.dll_Sleep] ; 0x1000b068 ; VOID Sleep(DWORD dwMilliseconds)
│     ││╎   0x100030b6      8d86e8030000   lea eax, [esi + 0x3e8]
│     ││╎   0x100030bc      3b0550f20010   cmp eax, dword [0x1000f250] ; [0x1000f250:4]=0
│    ┌────< 0x100030c2      7603           jbe 0x100030c7
│    │││╎   0x100030c4      83c8ff         or eax, 0xffffffff          ; -1
│    │││╎   ; CODE XREF from fcn.10003088 @ 0x100030c2(x)
│    └────> 0x100030c7      8bf0           mov esi, eax
│     ││╎   0x100030c9      83f8ff         cmp eax, 0xffffffff
│     ││└─< 0x100030cc      75c3           jne 0x10003091
│     ││    ; CODE XREFS from fcn.10003088 @ 0x100030a5(x), 0x100030ad(x)
│     └└──> 0x100030ce      8bc7           mov eax, edi
│           0x100030d0      5f             pop edi
│           0x100030d1      5e             pop esi
│           0x100030d2      5d             pop ebp
└           0x100030d3      c3             ret
=== FUNCTION 0x10002b11 fcn.10002b11 ===
            ; CALL XREF from fcn.1000163b @ 0x1000173a(x)
            ; CALL XREF from fcn.10002bf8 @ 0x10002c47(x)
            ; CALL XREF from fcn.10002e28 @ 0x10002f93(x)
┌ 207: fcn.10002b11 (int32_t arg_8h, int32_t arg_ch);
│ `- args(sp[0x8..0xc]) vars(2:sp[0x4..0x1c])
│           0x10002b11      6a0c           push 0xc                    ; 12
│           0x10002b13      68c0c50010     push 0x1000c5c0             ; int32_t arg_10h
│           0x10002b18      e897120000     call fcn.10003db4
│           0x10002b1d      bea8b10010     mov esi, str.KERNEL32.DLL   ; 0x1000b1a8 ; "KERNEL32.DLL"
│           0x10002b22      56             push esi                    ; LPCWSTR lpModuleName
│           0x10002b23      ff1540b00010   call dword [sym.imp.KERNEL32.dll_GetModuleHandleW] ; 0x1000b040 ; HMODULE GetModuleHandleW(LPCWSTR lpModuleName)
│           0x10002b29      85c0           test eax, eax
│       ┌─< 0x10002b2b      7507           jne 0x10002b34
│       │   0x10002b2d      56             push esi                    ; LPCWSTR lpModuleName
│       │   0x10002b2e      e8ef050000     call fcn.10003122
│       │   0x10002b33      59             pop ecx
│       │   ; CODE XREF from fcn.10002b11 @ 0x10002b2b(x)
│       └─> 0x10002b34      8945e4         mov dword [var_1ch], eax
│           0x10002b37      8b7508         mov esi, dword [arg_8h]
│           0x10002b3a      c7465c28b2..   mov dword [esi + 0x5c], 0x1000b228 ; [0x1000b228:4]=0xc0000005
│           0x10002b41      33ff           xor edi, edi
│           0x10002b43      47             inc edi
│           0x10002b44      897e14         mov dword [esi + 0x14], edi
│           0x10002b47      85c0           test eax, eax
│       ┌─< 0x10002b49      7424           je 0x10002b6f
│       │   0x10002b4b      6898b10010     push str.EncodePointer      ; 0x1000b198 ; "EncodePointer"
│       │   0x10002b50      50             push eax
│       │   0x10002b51      8b1d44b00010   mov ebx, dword [sym.imp.KERNEL32.dll_GetProcAddress] ; [0x1000b044:4]=0xcc04 reloc.KERNEL32.dll_GetProcAddress
│       │   0x10002b57      ffd3           call ebx
│       │   0x10002b59      8986f8010000   mov dword [esi + 0x1f8], eax
│       │   0x10002b5f      68c4b10010     push str.DecodePointer      ; 0x1000b1c4 ; "DecodePointer"
│       │   0x10002b64      ff75e4         push dword [var_1ch]
│       │   0x10002b67      ffd3           call ebx
│       │   0x10002b69      8986fc010000   mov dword [esi + 0x1fc], eax
│       │   ; CODE XREF from fcn.10002b11 @ 0x10002b49(x)
│       └─> 0x10002b6f      897e70         mov dword [esi + 0x70], edi
│           0x10002b72      c686c80000..   mov byte [esi + 0xc8], 0x43 ; 'C'
│                                                                      ; [0x43:1]=255 ; 67
│           0x10002b79      c6864b0100..   mov byte [esi + 0x14b], 0x43 ; 'C'
│                                                                      ; [0x43:1]=255 ; 67
│           0x10002b80      c7466860e4..   mov dword [esi + 0x68], 0x1000e460 ; [0x1000e460:4]=0
│           0x10002b87      6a0d           push 0xd                    ; 13 ; int32_t arg_8h
│           0x10002b89      e863310000     call fcn.10005cf1
│           0x10002b8e      59             pop ecx
│           0x10002b8f      8365fc00       and dword [var_4h], 0
│           0x10002b93      ff7668         push dword [esi + 0x68]
│           0x10002b96      ff1558b00010   call dword [sym.imp.KERNEL32.dll_InterlockedIncrement] ; 0x1000b058 ; "H\xcc"
│           0x10002b9c      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294
│           0x10002ba3      e83e000000     call fcn.10002be6
│           0x10002ba8      6a0c           push 0xc                    ; 12 ; int32_t arg_8h
│           0x10002baa      e842310000     call fcn.10005cf1
│           0x10002baf      59             pop ecx
│           0x10002bb0      897dfc         mov dword [var_4h], edi
│           0x10002bb3      8b450c         mov eax, dword [arg_ch]
│           0x10002bb6      89466c         mov dword [esi + 0x6c], eax
│           0x10002bb9      85c0           test eax, eax
│       ┌─< 0x10002bbb      7508           jne 0x10002bc5
│       │   0x10002bbd      a168ea0010     mov eax, dword [0x1000ea68] ; [0x1000ea68:4]=0x1000e990
│       │   0x10002bc2      89466c         mov dword [esi + 0x6c], eax
│       │   ; CODE XREF from fcn.10002b11 @ 0x10002bbb(x)
│       └─> 0x10002bc5      ff766c         push dword [esi + 0x6c]     ; int32_t arg_8h
│           0x10002bc8      e85a290000     call fcn.10005527
│           0x10002bcd      59             pop ecx
│           0x10002bce      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294
│           0x10002bd5      e815000000     call fcn.10002bef
│           0x10002bda      e81a120000     call fcn.10003df9
└           0x10002bdf      c3             ret
=== FUNCTION 0x10002fb5 fcn.10002fb5 ===
            ; XREFS(99)
┌ 133: fcn.10002fb5 (LPCWSTR arg_8h);
│ `- args(sp[0x8..0x8]) vars(2:sp[0x4..0x1c])
│           0x10002fb5      6a0c           push 0xc                    ; 12
│           0x10002fb7      6810c60010     push 0x1000c610             ; int32_t arg_10h
│           0x10002fbc      e8f30d0000     call fcn.10003db4
│           0x10002fc1      8b7508         mov esi, dword [arg_8h]
│           0x10002fc4      85f6           test esi, esi
│       ┌─< 0x10002fc6      7475           je 0x1000303d
│       │   0x10002fc8      833dac0901..   cmp dword [0x100109ac], 3   ; [0x100109ac:4]=0
│      ┌──< 0x10002fcf      7543           jne 0x10003014
│      ││   0x10002fd1      6a04           push 4                      ; 4 ; int32_t arg_8h
│      ││   0x10002fd3      e8192d0000     call fcn.10005cf1
│      ││   0x10002fd8      59             pop ecx
│      ││   0x10002fd9      8365fc00       and dword [var_4h], 0
│      ││   0x10002fdd      56             push esi                    ; int32_t arg_8h
│      ││   0x10002fde      e8412d0000     call fcn.10005d24
│      ││   0x10002fe3      59             pop ecx
│      ││   0x10002fe4      8945e4         mov dword [var_1ch], eax
│      ││   0x10002fe7      85c0           test eax, eax
│     ┌───< 0x10002fe9      7409           je 0x10002ff4
│     │││   0x10002feb      56             push esi                    ; int32_t arg_ch
│     │││   0x10002fec      50             push eax                    ; int32_t arg_8h
│     │││   0x10002fed      e8622d0000     call fcn.10005d54
│     │││   0x10002ff2      59             pop ecx
│     │││   0x10002ff3      59             pop ecx
│     │││   ; CODE XREF from fcn.10002fb5 @ 0x10002fe9(x)
│     └───> 0x10002ff4      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294
│      ││   0x10002ffb      e80b000000     call fcn.1000300b
│      ││   0x10003000      837de400       cmp dword [var_1ch], 0
│     ┌───< 0x10003004      7537           jne 0x1000303d
│     │││   0x10003006      ff7508         push dword [arg_8h]
│    ┌────< 0x10003009      eb0a           jmp 0x10003015
     ││││   ; CALL XREF from fcn.10002fb5 @ 0x10002ffb(x)
..
│    ││││   ; CODE XREF from fcn.10002fb5 @ 0x10002fcf(x)
│    ││└──> 0x10003014      56             push esi
│    ││ │   ; CODE XREF from fcn.10002fb5 @ 0x10003009(x)
│    └────> 0x10003015      6a00           push 0                      ; DWORD dwFlags
│     │ │   0x10003017      ff3594f30010   push dword [0x1000f394]     ; HANDLE hHeap
│     │ │   0x1000301d      ff1564b00010   call dword [sym.imp.KERNEL32.dll_HeapFree] ; 0x1000b064 ; BOOL HeapFree(HANDLE hHeap, DWORD dwFlags, LPVOID lpMem)
│     │ │   0x10003023      85c0           test eax, eax
│     │┌──< 0x10003025      7516           jne 0x1000303d
│     │││   0x10003027      e802ebffff     call fcn.10001b2e
│     │││   0x1000302c      8bf0           mov esi, eax
│     │││   0x1000302e      ff1514b00010   call dword [sym.imp.KERNEL32.dll_GetLastError] ; 0x1000b014 ; DWORD GetLastError(void)
│     │││   0x10003034      50             push eax                    ; int32_t arg_8h
│     │││   0x10003035      e8b2eaffff     call fcn.10001aec
│     │││   0x1000303a      8906           mov dword [esi], eax
│     │││   0x1000303c      59             pop ecx
│     │││   ; CODE XREFS from fcn.10002fb5 @ 0x10002fc6(x), 0x10003004(x), 0x10003025(x)
│     └└└─> 0x1000303d      e8b70d0000     call fcn.10003df9
└           0x10003042      c3             ret
=== FUNCTION 0x10002dba fcn.10002dba ===
            ; CALL XREF from fcn.1000163b @ 0x10001761(x)
┌ 110: fcn.10002dba (uint32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10002dba      8bff           mov edi, edi
│           0x10002dbc      55             push ebp
│           0x10002dbd      8bec           mov ebp, esp
│           0x10002dbf      833d78e100..   cmp dword [0x1000e178], 0xffffffff ; [0x1000e178:4]=-1
│       ┌─< 0x10002dc6      744b           je 0x10002e13
│       │   0x10002dc8      837d0800       cmp dword [arg_8h], 0
│      ┌──< 0x10002dcc      7527           jne 0x10002df5
│      ││   0x10002dce      56             push esi
│      ││   0x10002dcf      ff357ce10010   push dword [0x1000e17c]
│      ││   0x10002dd5      8b3548b00010   mov esi, dword [sym.imp.KERNEL32.dll_TlsGetValue] ; [0x1000b048:4]=0xcc16 reloc.KERNEL32.dll_TlsGetValue
│      ││   0x10002ddb      ffd6           call esi
│      ││   0x10002ddd      85c0           test eax, eax
│     ┌───< 0x10002ddf      7413           je 0x10002df4
│     │││   0x10002de1      ff3578e10010   push dword [0x1000e178]
│     │││   0x10002de7      ff357ce10010   push dword [0x1000e17c]
│     │││   0x10002ded      ffd6           call esi
│     │││   0x10002def      ffd0           call eax
│     │││   0x10002df1      894508         mov dword [arg_8h], eax
│     │││   ; CODE XREF from fcn.10002dba @ 0x10002ddf(x)
│     └───> 0x10002df4      5e             pop esi
│      ││   ; CODE XREF from fcn.10002dba @ 0x10002dcc(x)
│      └──> 0x10002df5      6a00           push 0
│       │   0x10002df7      ff3578e10010   push dword [0x1000e178]
│       │   0x10002dfd      ff3548f20010   push dword [0x1000f248]
│       │   0x10002e03      e81dfcffff     call fcn.10002a25
│       │   0x10002e08      59             pop ecx
│       │   0x10002e09      ffd0           call eax
│       │   0x10002e0b      ff7508         push dword [arg_8h]         ; int32_t arg_8h
│       │   0x10002e0e      e878feffff     call fcn.10002c8b
│       │   ; CODE XREF from fcn.10002dba @ 0x10002dc6(x)
│       └─> 0x10002e13      a17ce10010     mov eax, dword [0x1000e17c] ; [0x1000e17c:4]=-1
│           0x10002e18      83f8ff         cmp eax, 0xffffffff
│       ┌─< 0x10002e1b      7409           je 0x10002e26
│       │   0x10002e1d      6a00           push 0                      ; LPVOID lpTlsValue
│       │   0x10002e1f      50             push eax                    ; DWORD dwTlsIndex
│       │   0x10002e20      ff1550b00010   call dword [sym.imp.KERNEL32.dll_TlsSetValue] ; 0x1000b050 ; "0\xcc" ; BOOL TlsSetValue(DWORD dwTlsIndex, LPVOID lpTlsValue)
│       │   ; CODE XREF from fcn.10002dba @ 0x10002e1b(x)
│       └─> 0x10002e26      5d             pop ebp
└           0x10002e27      c3             ret
=== FUNCTION 0x10003db4 fcn.10003db4 ===
            ; XREFS(27)
┌ 69: fcn.10003db4 (int32_t arg_10h);
│ `- args(sp[0x8..0x8]) vars(5:sp[0x4..0x28])
│           0x10003db4      68103e0010     push 0x10003e10             ; '\x10>'
│           0x10003db9      64ff350000..   push dword fs:[0]
│           0x10003dc0      8b442410       mov eax, dword [arg_10h]
│           0x10003dc4      896c2410       mov dword [arg_10h], ebp
│           0x10003dc8      8d6c2410       lea ebp, [arg_10h]
│           0x10003dcc      2be0           sub esp, eax
│           0x10003dce      53             push ebx
│           0x10003dcf      56             push esi
│           0x10003dd0      57             push edi
│           0x10003dd1      a100e00010     mov eax, dword [section..data] ; [0x1000e000:4]=0xbb40e64e ; "N\xe6@\xbb\xb1\x19\xbfD\x01"
│           0x10003dd6      3145fc         xor dword [var_4h], eax
│           0x10003dd9      33c5           xor eax, ebp
│           0x10003ddb      50             push eax
│           0x10003ddc      8965e8         mov dword [var_18h], esp
│           0x10003ddf      ff75f8         push dword [var_8h]
│           0x10003de2      8b45fc         mov eax, dword [var_4h_2]
│           0x10003de5      c745fcfeff..   mov dword [var_4h_2], 0xfffffffe ; 4294967294
│           0x10003dec      8945f8         mov dword [var_8h], eax
│           0x10003def      8d45f0         lea eax, [var_10h]
│           0x10003df2      64a300000000   mov dword fs:[0], eax
└           0x10003df8      c3             ret
=== FUNCTION 0x1000163b fcn.1000163b ===
            ; CALL XREFS from fcn.10001770 @ 0x100017c4(x), 0x100017f4(x), 0x10001814(x)
┌ 309: fcn.1000163b (int32_t arg_ch, uint32_t arg_10h);
│ `- args(sp[0x8..0xc])
│           0x1000163b      8bff           mov edi, edi
│           0x1000163d      55             push ebp
│           0x1000163e      8bec           mov ebp, esp
│           0x10001640      8b450c         mov eax, dword [arg_ch]
│           0x10001643      56             push esi
│           0x10001644      57             push edi
│           0x10001645      83f801         cmp eax, 1                  ; 1
│       ┌─< 0x10001648      757c           jne 0x100016c6
│       │   0x1000164a      50             push eax
│       │   0x1000164b      e83d250000     call fcn.10003b8d
│       │   0x10001650      59             pop ecx
│       │   0x10001651      85c0           test eax, eax
│      ┌──< 0x10001653      7507           jne 0x1000165c
│      ││   ; CODE XREFS from fcn.1000163b @ 0x1000166a(x), 0x100016d2(x), 0x10001719(x), 0x10001756(x)
│  ┌┌┌┌───> 0x10001655      33c0           xor eax, eax
│ ┌───────< 0x10001657      e90e010000     jmp 0x1000176a
│ │╎╎╎╎││   ; CODE XREF from fcn.1000163b @ 0x10001653(x)
│ │╎╎╎╎└──> 0x1000165c      e8c7170000     call fcn.10002e28
│ │╎╎╎╎ │   0x10001661      85c0           test eax, eax
│ │╎╎╎╎┌──< 0x10001663      7507           jne 0x1000166c
│ │╎╎╎╎││   ; CODE XREF from fcn.1000163b @ 0x10001694(x)
│ ────────> 0x10001665      e853250000     call fcn.10003bbd
│ │└──────< 0x1000166a      ebe9           jmp 0x10001655
│ │ ╎╎╎││   ; CODE XREF from fcn.1000163b @ 0x10001663(x)
│ │ ╎╎╎└──> 0x1000166c      e8d0240000     call fcn.10003b41
│ │ ╎╎╎ │   0x10001671      ff1528b00010   call dword [sym.imp.KERNEL32.dll_GetCommandLineA] ; 0x1000b028 ; "h\xcb" ; LPSTR GetCommandLineA(void)
│ │ ╎╎╎ │   0x10001677      a3d80a0110     mov dword [0x10010ad8], eax ; [0x10010ad8:4]=0
│ │ ╎╎╎ │   0x1000167c      e889230000     call fcn.10003a0a
│ │ ╎╎╎ │   0x10001681      a304ef0010     mov dword [0x1000ef04], eax ; [0x1000ef04:4]=0
│ │ ╎╎╎ │   0x10001686      e8aa1d0000     call fcn.10003435
│ │ ╎╎╎ │   0x1000168b      85c0           test eax, eax
│ │ ╎╎╎┌──< 0x1000168d      7d07           jge 0x10001696
│ │ ╎╎╎││   ; CODE XREF from fcn.1000163b @ 0x100016c4(x)
│ │┌──────> 0x1000168f      e840140000     call fcn.10002ad4
│ ────────< 0x10001694      ebcf           jmp 0x10001665
│ │╎╎╎╎││   ; CODE XREF from fcn.1000163b @ 0x1000168d(x)
│ │╎╎╎╎└──> 0x10001696      e8b4220000     call fcn.1000394f
│ │╎╎╎╎ │   0x1000169b      85c0           test eax, eax
│ │╎╎╎╎┌──< 0x1000169d      7c20           jl 0x100016bf
│ │╎╎╎╎││   0x1000169f      e833200000     call fcn.100036d7
│ │╎╎╎╎││   0x100016a4      85c0           test eax, eax
│ ────────< 0x100016a6      7c17           jl 0x100016bf
│ │╎╎╎╎││   0x100016a8      6a00           push 0
│ │╎╎╎╎││   0x100016aa      e8621b0000     call fcn.10003211
│ │╎╎╎╎││   0x100016af      59             pop ecx
│ │╎╎╎╎││   0x100016b0      85c0           test eax, eax
│ ────────< 0x100016b2      750b           jne 0x100016bf
│ │╎╎╎╎││   0x100016b4      ff0500ef0010   inc dword [0x1000ef00]      ; [0x1000ef00:4]=0
│ ────────< 0x100016ba      e9a8000000     jmp 0x10001767
│ │╎╎╎╎││   ; CODE XREFS from fcn.1000163b @ 0x1000169d(x), 0x100016a6(x), 0x100016b2(x)
│ ─────└──> 0x100016bf      e8c51f0000     call fcn.10003689
│ │└──────< 0x100016c4      ebc9           jmp 0x1000168f
│ │ ╎╎╎ │   ; CODE XREF from fcn.1000163b @ 0x10001648(x)
│ │ ╎╎╎ └─> 0x100016c6      33ff           xor edi, edi
│ │ ╎╎╎     0x100016c8      3bc7           cmp eax, edi
│ │ ╎╎╎ ┌─< 0x100016ca      7531           jne 0x100016fd
│ │ ╎╎╎ │   0x100016cc      393d00ef0010   cmp dword [0x1000ef00], edi ; [0x1000ef00:4]=0
│ │ └─────< 0x100016d2      7e81           jle 0x10001655
│ │  ╎╎ │   0x100016d4      ff0d00ef0010   dec dword [0x1000ef00]      ; [0x1000ef00:4]=0
│ │  ╎╎ │   0x100016da      393d80f20010   cmp dword [0x1000f280], edi ; [0x1000f280:4]=0
│ │  ╎╎┌──< 0x100016e0      7505           jne 0x100016e7
│ │  ╎╎││   0x100016e2      e8f11c0000     call fcn.100033d8
│ │  ╎╎││   ; CODE XREF from fcn.1000163b @ 0x100016e0(x)
│ │  ╎╎└──> 0x100016e7      397d10         cmp dword [arg_10h], edi
│ │  ╎╎┌──< 0x100016ea      757b           jne 0x10001767
│ │  ╎╎││   0x100016ec      e8981f0000     call fcn.10003689
│ │  ╎╎││   0x100016f1      e8de130000     call fcn.10002ad4
│ │  ╎╎││   0x100016f6      e8c2240000     call fcn.10003bbd
│ │ ┌─────< 0x100016fb      eb6a           jmp 0x10001767
│ │ │╎╎││   ; CODE XREF from fcn.1000163b @ 0x100016ca(x)
│ │ │╎╎│└─> 0x100016fd      83f802         cmp eax, 2                  ; 2
│ │ │╎╎│┌─< 0x10001700      7559           jne 0x1000175b
│ │ │╎╎││   0x10001702      e899130000     call fcn.10002aa0
│ │ │╎╎││   0x10001707      6814020000     push 0x214                  ; 532
│ │ │╎╎││   0x1000170c      6a01           push 1                      ; 1
│ │ │╎╎││   0x1000170e      e875190000     call fcn.10003088
│ │ │╎╎││   0x10001713      8bf0           mov esi, eax
│ │ │╎╎││   0x10001715      59             pop ecx
│ │ │╎╎││   0x10001716      59             pop ecx
│ │ │╎╎││   0x10001717      3bf7           cmp esi, edi
│ │ │└────< 0x10001719      0f8436ffffff   je 0x10001655
│ │ │ ╎││   0x1000171f      56             push esi
│ │ │ ╎││   0x10001720      ff3578e10010   push dword [0x1000e178]
│ │ │ ╎││   0x10001726      ff3548f20010   push dword [0x1000f248]
│ │ │ ╎││   0x1000172c      e8f4120000     call fcn.10002a25
│ │ │ ╎││   0x10001731      59             pop ecx
│ │ │ ╎││   0x10001732      ffd0           call eax
│ │ │ ╎││   0x10001734      85c0           test eax, eax
│ │ │┌────< 0x10001736      7417           je 0x1000174f
│ │ ││╎││   0x10001738      57             push edi
│ │ ││╎││   0x10001739      56             push esi
│ │ ││╎││   0x1000173a      e8d2130000     call fcn.10002b11
│ │ ││╎││   0x1000173f      59             pop ecx
│ │ ││╎││   0x10001740      59             pop ecx
│ │ ││╎││   0x10001741      ff1524b00010   call dword [sym.imp.KERNEL32.dll_GetCurrentThreadId] ; 0x1000b024 ; "R\xcb" ; DWORD GetCurrentThreadId(void)
│ │ ││╎││   0x10001747      834e04ff       or dword [esi + 4], 0xffffffff ; [0xffffffff:4]=-1 ; -1
│ │ ││╎││   0x1000174b      8906           mov dword [esi], eax
│ │┌──────< 0x1000174d      eb18           jmp 0x10001767
│ ││││╎││   ; CODE XREF from fcn.1000163b @ 0x10001736(x)
│ │││└────> 0x1000174f      56             push esi
│ │││ ╎││   0x10001750      e860180000     call fcn.10002fb5
│ │││ ╎││   0x10001755      59             pop ecx
│ │││ └───< 0x10001756      e9fafeffff     jmp 0x10001655
│ │││  ││   ; CODE XREF from fcn.1000163b @ 0x10001700(x)
│ │││  │└─> 0x1000175b      83f803         cmp eax, 3                  ; 3
│ │││  │┌─< 0x1000175e      7507           jne 0x10001767
│ │││  ││   0x10001760      57             push edi
│ │││  ││   0x10001761      e854160000     call fcn.10002dba
│ │││  ││   0x10001766      59             pop ecx
│ │││  ││   ; CODE XREFS from fcn.1000163b @ 0x100016ba(x), 0x100016ea(x), 0x100016fb(x), 0x1000174d(x), 0x1000175e(x)
│ ─└└──└└─> 0x10001767      33c0           xor eax, eax
│ │         0x10001769      40             inc eax
│ │         ; CODE XREF from fcn.1000163b @ 0x10001657(x)
│ └───────> 0x1000176a      5f             pop edi
│           0x1000176b      5e             pop esi
│           0x1000176c      5d             pop ebp
└           0x1000176d      c20c00         ret 0xc
=== FUNCTION 0x10001000 fcn.10001000 ===
            ;-- section..text:
            ; CALL XREFS from fcn.10001770 @ 0x100017d7(x), 0x100017eb(x)
┌ 26: fcn.10001000 (int32_t arg_4h, int32_t arg_8h);
│ `- args(sp[0x4..0x8])
│           0x10001000      8b442408       mov eax, dword [arg_8h]     ; [00] -r-x section size 40960 named .text
│           0x10001004      83e801         sub eax, 1
│       ┌─< 0x10001007      7509           jne 0x10001012
│       │   0x10001009      8b442404       mov eax, dword [arg_4h]
│       │   0x1000100d      a364f90010     mov dword [0x1000f964], eax ; [0x1000f964:4]=0
│       │   ; CODE XREF from fcn.10001000 @ 0x10001007(x)
│       └─> 0x10001012      b801000000     mov eax, 1
└           0x10001017      c20c00         ret 0xc
=== FUNCTION 0x10003d92 fcn.10003d92 ===
            ; CALL XREF from fcn.10001770 @ +0xdc(x)
┌ 32: fcn.10003d92 (uint32_t arg_8h, int32_t arg_ch);
│ `- args(sp[0x4..0x8])
│           0x10003d92      8bff           mov edi, edi
│           0x10003d94      55             push ebp
│           0x10003d95      8bec           mov ebp, esp
│           0x10003d97      b863736de0     mov eax, 0xe06d7363
│           0x10003d9c      394508         cmp dword [arg_8h], eax
│       ┌─< 0x10003d9f      750d           jne 0x10003dae
│       │   0x10003da1      ff750c         push dword [arg_ch]         ; int32_t arg_ch
│       │   0x10003da4      50             push eax                    ; int32_t arg_8h
│       │   0x10003da5      e888feffff     call fcn.10003c32
│       │   0x10003daa      59             pop ecx
│       │   0x10003dab      59             pop ecx
│       │   0x10003dac      5d             pop ebp
│       │   0x10003dad      c3             ret
│       │   ; CODE XREF from fcn.10003d92 @ 0x10003d9f(x)
│       └─> 0x10003dae      33c0           xor eax, eax
│           0x10003db0      5d             pop ebp
└           0x10003db1      c3             ret
=== FUNCTION 0x10003c32 fcn.10003c32 ===
            ; CALL XREF from fcn.10003d92 @ 0x10003da5(x)
┌ 352: fcn.10003c32 (int32_t arg_8h, int32_t arg_ch);
│ `- args(sp[0x4..0x8]) vars(2:sp[0x8..0xc])
│           0x10003c32      8bff           mov edi, edi
│           0x10003c34      55             push ebp
│           0x10003c35      8bec           mov ebp, esp
│           0x10003c37      51             push ecx
│           0x10003c38      51             push ecx
│           0x10003c39      56             push esi
│           0x10003c3a      e8b9efffff     call fcn.10002bf8
│           0x10003c3f      8bf0           mov esi, eax
│           0x10003c41      85f6           test esi, esi
│       ┌─< 0x10003c43      0f8446010000   je 0x10003d8f
│       │   0x10003c49      8b565c         mov edx, dword [esi + 0x5c]
│       │   0x10003c4c      a1d8e10010     mov eax, dword [0x1000e1d8] ; [0x1000e1d8:4]=10
│       │   0x10003c51      57             push edi
│       │   0x10003c52      8b7d08         mov edi, dword [arg_8h]
│       │   0x10003c55      8bca           mov ecx, edx
│       │   0x10003c57      53             push ebx
│       │   ; CODE XREF from fcn.10003c32 @ 0x10003c68(x)
│      ┌──> 0x10003c58      3939           cmp dword [ecx], edi
│     ┌───< 0x10003c5a      740e           je 0x10003c6a
│     │╎│   0x10003c5c      8bd8           mov ebx, eax
│     │╎│   0x10003c5e      6bdb0c         imul ebx, ebx, 0xc          ; 12
│     │╎│   0x10003c61      83c10c         add ecx, 0xc                ; 12
│     │╎│   0x10003c64      03da           add ebx, edx
│     │╎│   0x10003c66      3bcb           cmp ecx, ebx
│     │└──< 0x10003c68      72ee           jb 0x10003c58
│     │ │   ; CODE XREF from fcn.10003c32 @ 0x10003c5a(x)
│     └───> 0x10003c6a      6bc00c         imul eax, eax, 0xc          ; 12
│       │   0x10003c6d      03c2           add eax, edx
│       │   0x10003c6f      3bc8           cmp ecx, eax
│      ┌──< 0x10003c71      7308           jae 0x10003c7b
│      ││   0x10003c73      3939           cmp dword [ecx], edi
│     ┌───< 0x10003c75      7504           jne 0x10003c7b
│     │││   0x10003c77      8bc1           mov eax, ecx
│    ┌────< 0x10003c79      eb02           jmp 0x10003c7d
│    ││││   ; CODE XREFS from fcn.10003c32 @ 0x10003c71(x), 0x10003c75(x)
│    │└└──> 0x10003c7b      33c0           xor eax, eax
│    │  │   ; CODE XREF from fcn.10003c32 @ 0x10003c79(x)
│    └────> 0x10003c7d      85c0           test eax, eax
│      ┌──< 0x10003c7f      740a           je 0x10003c8b
│      ││   0x10003c81      8b5808         mov ebx, dword [eax + 8]
│      ││   0x10003c84      895dfc         mov dword [var_4h], ebx
│      ││   0x10003c87      85db           test ebx, ebx
│     ┌───< 0x10003c89      7507           jne 0x10003c92
│     │││   ; CODE XREF from fcn.10003c32 @ 0x10003c7f(x)
│     │└──> 0x10003c8b      33c0           xor eax, eax
│     │┌──< 0x10003c8d      e9fb000000     jmp 0x10003d8d
│     │││   ; CODE XREF from fcn.10003c32 @ 0x10003c89(x)
│     └───> 0x10003c92      83fb05         cmp ebx, 5                  ; 5
│     ┌───< 0x10003c95      750c           jne 0x10003ca3
│     │││   0x10003c97      83600800       and dword [eax + 8], 0
│     │││   0x10003c9b      33c0           xor eax, eax
│     │││   0x10003c9d      40             inc eax
│    ┌────< 0x10003c9e      e9ea000000     jmp 0x10003d8d
│    ││││   ; CODE XREF from fcn.10003c32 @ 0x10003c95(x)
│    │└───> 0x10003ca3      83fb01         cmp ebx, 1                  ; 1
│    │┌───< 0x10003ca6      0f84de000000   je 0x10003d8a
│    ││││   0x10003cac      8b4e60         mov ecx, dword [esi + 0x60]
│    ││││   0x10003caf      894df8         mov dword [var_8h], ecx
│    ││││   0x10003cb2      8b4d0c         mov ecx, dword [arg_ch]
│    ││││   0x10003cb5      894e60         mov dword [esi + 0x60], ecx
│    ││││   0x10003cb8      8b4804         mov ecx, dword [eax + 4]
│    ││││   0x10003cbb      83f908         cmp ecx, 8                  ; 8
│   ┌─────< 0x10003cbe      0f85b8000000   jne 0x10003d7c
│   │││││   0x10003cc4      8b0dcce10010   mov ecx, dword [0x1000e1cc] ; [0x1000e1cc:4]=3
│   │││││   0x10003cca      8b3dd0e10010   mov edi, dword [0x1000e1d0] ; [0x1000e1d0:4]=7
│   │││││   0x10003cd0      8bd1           mov edx, ecx
│   │││││   0x10003cd2      03f9           add edi, ecx
│   │││││   0x10003cd4      3bd7           cmp edx, edi
│  ┌──────< 0x10003cd6      7d24           jge 0x10003cfc
│  ││││││   0x10003cd8      6bc90c         imul ecx, ecx, 0xc          ; 12
│  ││││││   ; CODE XREF from fcn.10003c32 @ 0x10003cf7(x)
│ ┌───────> 0x10003cdb      8b7e5c         mov edi, dword [esi + 0x5c]
│ ╎││││││   0x10003cde      8364390800     and dword [ecx + edi + 8], 0
│ ╎││││││   0x10003ce3      8b3dcce10010   mov edi, dword [0x1000e1cc] ; [0x1000e1cc:4]=3
│ ╎││││││   0x10003ce9      8b1dd0e10010   mov ebx, dword [0x1000e1d0] ; [0x1000e1d0:4]=7
│ ╎││││││   0x10003cef      42             inc edx
│ ╎││││││   0x10003cf0      03df           add ebx, edi
│ ╎││││││   0x10003cf2      83c10c         add ecx, 0xc                ; 12
│ ╎││││││   0x10003cf5      3bd3           cmp edx, ebx
│ └───────< 0x10003cf7      7ce2           jl 0x10003cdb
│  ││││││   0x10003cf9      8b5dfc         mov ebx, dword [var_4h]
│  ││││││   ; CODE XREF from fcn.10003c32 @ 0x10003cd6(x)
│  └──────> 0x10003cfc      8b00           mov eax, dword [eax]
│   │││││   0x10003cfe      8b7e64         mov edi, dword [esi + 0x64]
│   │││││   0x10003d01      3d8e0000c0     cmp eax, 0xc000008e
│  ┌──────< 0x10003d06      7509           jne 0x10003d11
│  ││││││   0x10003d08      c746648300..   mov dword [esi + 0x64], 0x83 ; [0x83:4]=-1 ; 131
│ ┌───────< 0x10003d0f      eb5e           jmp 0x10003d6f
│ │││││││   ; CODE XREF from fcn.10003c32 @ 0x10003d06(x)
│ │└──────> 0x10003d11      3d900000c0     cmp eax, 0xc0000090
│ │┌──────< 0x10003d16      7509           jne 0x10003d21
│ │││││││   0x10003d18      c746648100..   mov dword [esi + 0x64], 0x81 ; [0x81:4]=-1 ; 129
│ ────────< 0x10003d1f      eb4e           jmp 0x10003d6f
│ │││││││   ; CODE XREF from fcn.10003c32 @ 0x10003d16(x)
│ │└──────> 0x10003d21      3d910000c0     cmp eax, 0xc0000091
│ │┌──────< 0x10003d26      7509           jne 0x10003d31
│ │││││││   0x10003d28      c746648400..   mov dword [esi + 0x64], 0x84 ; [0x84:4]=-1 ; 132
│ ────────< 0x10003d2f      eb3e           jmp 0x10003d6f
│ │││││││   ; CODE XREF from fcn.10003c32 @ 0x10003d26(x)
│ │└──────> 0x10003d31      3d930000c0     cmp eax, 0xc0000093
│ │┌──────< 0x10003d36      7509           jne 0x10003d41
│ │││││││   0x10003d38      c746648500..   mov dword [esi + 0x64], 0x85 ; [0x85:4]=-1 ; 133
│ ────────< 0x10003d3f      eb2e           jmp 0x10003d6f
│ │││││││   ; CODE XREF from fcn.10003c32 @ 0x10003d36(x)
│ │└──────> 0x10003d41      3d8d0000c0     cmp eax, 0xc000008d
│ │┌──────< 0x10003d46      7509           jne 0x10003d51
│ │││││││   0x10003d48      c746648200..   mov dword [esi + 0x64], 0x82 ; [0x82:4]=-1 ; 130
│ ────────< 0x10003d4f      eb1e           jmp 0x10003d6f
│ │││││││   ; CODE XREF from fcn.10003c32 @ 0x10003d46(x)
│ │└──────> 0x10003d51      3d8f0000c0     cmp eax, 0xc000008f
│ │┌──────< 0x10003d56      7509           jne 0x10003d61
│ │││││││   0x10003d58      c746648600..   mov dword [esi + 0x64], 0x86 ; [0x86:4]=-1 ; 134
│ ────────< 0x10003d5f      eb0e           jmp 0x10003d6f
│ │││││││   ; CODE XREF from fcn.10003c32 @ 0x10003d56(x)
│ │└──────> 0x10003d61      3d920000c0     cmp eax, 0xc0000092
│ │┌──────< 0x10003d66      7507           jne 0x10003d6f
│ │││││││   0x10003d68      c746648a00..   mov dword [esi + 0x64], 0x8a ; [0x8a:4]=-1 ; 138
│ │││││││   ; XREFS: CODE 0x10003d0f  CODE 0x10003d1f  CODE 0x10003d2f  
│ │││││││   ; XREFS: CODE 0x10003d3f  CODE 0x10003d4f  CODE 0x10003d5f  
│ │││││││   ; XREFS: CODE 0x10003d66  
│ └└──────> 0x10003d6f      ff7664         push dword [esi + 0x64]
│   │││││   0x10003d72      6a08           push 8                      ; 8
│   │││││   0x10003d74      ffd3           call ebx
│   │││││   0x10003d76      59             pop ecx
│   │││││   0x10003d77      897e64         mov dword [esi + 0x64], edi
│  ┌──────< 0x10003d7a      eb07           jmp 0x10003d83
│  ││││││   ; CODE XREF from fcn.10003c32 @ 0x10003cbe(x)
│  │└─────> 0x10003d7c      83600800       and dword [eax + 8], 0
│  │ ││││   0x10003d80      51             push ecx
│  │ ││││   0x10003d81      ffd3           call ebx
│  │ ││││   ; CODE XREF from fcn.10003c32 @ 0x10003d7a(x)
│  └──────> 0x10003d83      8b45f8         mov eax, dword [var_8h]
│    ││││   0x10003d86      59             pop ecx
│    ││││   0x10003d87      894660         mov dword [esi + 0x60], eax
│    ││││   ; CODE XREF from fcn.10003c32 @ 0x10003ca6(x)
│    │└───> 0x10003d8a      83c8ff         or eax, 0xffffffff          ; -1
│    │ ││   ; CODE XREFS from fcn.10003c32 @ 0x10003c8d(x), 0x10003c9e(x)
│    └─└──> 0x10003d8d      5b             pop ebx
│       │   0x10003d8e      5f             pop edi
│       │   ; CODE XREF from fcn.10003c32 @ 0x10003c43(x)
│       └─> 0x10003d8f      5e             pop esi
│           0x10003d90      c9             leave
└           0x10003d91      c3             ret
=== FUNCTION 0x10003df9 fcn.10003df9 ===
            ; XREFS(27)
┌ 20: fcn.10003df9 ();
│ afv: vars(1:sp[0x10..0x10])
│           0x10003df9      8b4df0         mov ecx, dword [var_10h]
│           0x10003dfc      64890d0000..   mov dword fs:[0], ecx
│           0x10003e03      59             pop ecx
│           0x10003e04      5f             pop edi
│           0x10003e05      5f             pop edi
│           0x10003e06      5e             pop esi
│           0x10003e07      5b             pop ebx
│           0x10003e08      8be5           mov esp, ebp
│           0x10003e0a      5d             pop ebp
│           0x10003e0b      51             push ecx
└           0x10003e0c      c3             ret
=== FUNCTION 0x10004035 fcn.10004035 ===
            ; CALL XREFS from fcn.10001889 @ 0x10001951(x), 0x10001975(x)
            ; CALL XREF from fcn.1000199e @ 0x10001aa1(x)
            ; CALL XREF from fcn.10001ac6 @ 0x10001ae0(x)
┌ 8: fcn.10004035 ();
│           0x10004035      8325a40901..   and dword [0x100109a4], 0   ; [0x100109a4:4]=0
└           0x1000403c      c3             ret
=== FUNCTION 0x100079c2 fcn.100079c2 ===
            ; CODE XREF from fcn.10004040 @ 0x10004067(x)
            ; CALL XREF from fcn.100079c2 @ 0x10007a3f(x)
┌ 143: fcn.100079c2 (int32_t arg_8h, int32_t arg_10h);
│ `- args(sp[0x4..0xc]) vars(4:sp[0x8..0x14])
│           0x100079c2      55             push ebp
│           0x100079c3      8bec           mov ebp, esp
│           0x100079c5      83ec10         sub esp, 0x10
│           0x100079c8      897dfc         mov dword [var_4h], edi
│           0x100079cb      8b4508         mov eax, dword [arg_8h]
│           0x100079ce      99             cdq
│           0x100079cf      8bf8           mov edi, eax
│           0x100079d1      33fa           xor edi, edx
│           0x100079d3      2bfa           sub edi, edx
│           0x100079d5      83e70f         and edi, 0xf                ; 15
│           0x100079d8      33fa           xor edi, edx
│           0x100079da      2bfa           sub edi, edx
│           0x100079dc      85ff           test edi, edi
│       ┌─< 0x100079de      753c           jne 0x10007a1c
│       │   0x100079e0      8b4d10         mov ecx, dword [arg_10h]
│       │   0x100079e3      8bd1           mov edx, ecx
│       │   0x100079e5      83e27f         and edx, 0x7f               ; 127
│       │   0x100079e8      8955f4         mov dword [var_ch], edx
│       │   0x100079eb      3bca           cmp ecx, edx
│      ┌──< 0x100079ed      7412           je 0x10007a01
│      ││   0x100079ef      2bca           sub ecx, edx
│      ││   0x100079f1      51             push ecx                    ; int32_t arg_ch
│      ││   0x100079f2      50             push eax                    ; int32_t arg_8h
│      ││   0x100079f3      e873ffffff     call fcn.1000796b
│      ││   0x100079f8      83c408         add esp, 8
│      ││   0x100079fb      8b4508         mov eax, dword [arg_8h]
│      ││   0x100079fe      8b55f4         mov edx, dword [var_ch]
│      ││   ; CODE XREF from fcn.100079c2 @ 0x100079ed(x)
│      └──> 0x10007a01      85d2           test edx, edx
│      ┌──< 0x10007a03      7445           je 0x10007a4a
│      ││   0x10007a05      034510         add eax, dword [arg_10h]
│      ││   0x10007a08      2bc2           sub eax, edx
│      ││   0x10007a0a      8945f8         mov dword [var_8h], eax
│      ││   0x10007a0d      33c0           xor eax, eax
│      ││   0x10007a0f      8b7df8         mov edi, dword [var_8h]
│      ││   0x10007a12      8b4df4         mov ecx, dword [var_ch]
│      ││   0x10007a15      f3aa           rep stosb byte es:[edi], al
│      ││   0x10007a17      8b4508         mov eax, dword [arg_8h]
│     ┌───< 0x10007a1a      eb2e           jmp 0x10007a4a
│     │││   ; CODE XREF from fcn.100079c2 @ 0x100079de(x)
│     ││└─> 0x10007a1c      f7df           neg edi
│     ││    0x10007a1e      83c710         add edi, 0x10               ; 16
│     ││    0x10007a21      897df0         mov dword [var_10h], edi
│     ││    0x10007a24      33c0           xor eax, eax
│     ││    0x10007a26      8b7d08         mov edi, dword [arg_8h]
│     ││    0x10007a29      8b4df0         mov ecx, dword [var_10h]
│     ││    0x10007a2c      f3aa           rep stosb byte es:[edi], al
│     ││    0x10007a2e      8b45f0         mov eax, dword [var_10h]
│     ││    0x10007a31      8b4d08         mov ecx, dword [arg_8h]
│     ││    0x10007a34      8b5510         mov edx, dword [arg_10h]
│     ││    0x10007a37      03c8           add ecx, eax
│     ││    0x10007a39      2bd0           sub edx, eax
│     ││    0x10007a3b      52             push edx
│     ││    0x10007a3c      6a00           push 0                      ; int32_t arg_10h
│     ││    0x10007a3e      51             push ecx                    ; int32_t arg_8h
│     ││    0x10007a3f      e87effffff     call fcn.100079c2
│     ││    0x10007a44      83c40c         add esp, 0xc
│     ││    0x10007a47      8b4508         mov eax, dword [arg_8h]
│     ││    ; CODE XREFS from fcn.100079c2 @ 0x10007a03(x), 0x10007a1a(x)
│     └└──> 0x10007a4a      8b7dfc         mov edi, dword [var_4h]
│           0x10007a4d      8be5           mov esp, ebp
│           0x10007a4f      5d             pop ebp
└           0x10007a50      c3             ret
=== FUNCTION 0x10004040 fcn.10004040 ===
            ; XREFS: CALL 0x100019c6  CALL 0x10004d3c  CALL 0x10004dff  
            ; XREFS: CALL 0x100050df  CALL 0x10005126  CALL 0x100069aa  
            ; XREFS: CALL 0x10008320  CALL 0x10008502  CALL 0x10008cac  
            ; XREFS: CALL 0x10008d83  CALL 0x100096a6  CALL 0x10009cfa  
┌ 122: fcn.10004040 (int32_t arg_4h, int8_t arg_8h, int32_t arg_ch);
│ `- args(sp[0x4..0xc])
│           0x10004040      8b54240c       mov edx, dword [arg_ch]
│           0x10004044      8b4c2404       mov ecx, dword [arg_4h]
│           0x10004048      85d2           test edx, edx
│       ┌─< 0x1000404a      7469           je 0x100040b5
│       │   0x1000404c      33c0           xor eax, eax
│       │   0x1000404e      8a442408       mov al, byte [arg_8h]
│       │   0x10004052      84c0           test al, al
│      ┌──< 0x10004054      7516           jne 0x1000406c
│      ││   0x10004056      81fa00010000   cmp edx, 0x100              ; 256
│     ┌───< 0x1000405c      720e           jb 0x1000406c
│     │││   0x1000405e      833d68f900..   cmp dword [0x1000f968], 0   ; [0x1000f968:4]=0
│    ┌────< 0x10004065      7405           je 0x1000406c
│   ┌─────< 0x10004067      e956390000     jmp fcn.100079c2
│   │││││   ; CODE XREFS from fcn.10004040 @ 0x10004054(x), 0x1000405c(x), 0x10004065(x)
│   │└└└──> 0x1000406c      57             push edi
│   │   │   0x1000406d      8bf9           mov edi, ecx
│   │   │   0x1000406f      83fa04         cmp edx, 4                  ; 4
│   │  ┌──< 0x10004072      7231           jb 0x100040a5
│   │  ││   0x10004074      f7d9           neg ecx
│   │  ││   0x10004076      83e103         and ecx, 3
│   │ ┌───< 0x10004079      740c           je 0x10004087
│   │ │││   0x1000407b      2bd1           sub edx, ecx
│   │ │││   ; CODE XREF from fcn.10004040 @ 0x10004085(x)
│   │┌────> 0x1000407d      8807           mov byte [edi], al
│   │╎│││   0x1000407f      83c701         add edi, 1
│   │╎│││   0x10004082      83e901         sub ecx, 1
│   │└────< 0x10004085      75f6           jne 0x1000407d
│   │ │││   ; CODE XREF from fcn.10004040 @ 0x10004079(x)
│   │ └───> 0x10004087      8bc8           mov ecx, eax
│   │  ││   0x10004089      c1e008         shl eax, 8
│   │  ││   0x1000408c      03c1           add eax, ecx
│   │  ││   0x1000408e      8bc8           mov ecx, eax
│   │  ││   0x10004090      c1e010         shl eax, 0x10
│   │  ││   0x10004093      03c1           add eax, ecx
│   │  ││   0x10004095      8bca           mov ecx, edx
│   │  ││   0x10004097      83e203         and edx, 3
│   │  ││   0x1000409a      c1e902         shr ecx, 2
│   │ ┌───< 0x1000409d      7406           je 0x100040a5
│   │ │││   0x1000409f      f3ab           rep stosd dword es:[edi], eax
│   │ │││   0x100040a1      85d2           test edx, edx
│   │┌────< 0x100040a3      740a           je 0x100040af
│   │││││   ; CODE XREFS from fcn.10004040 @ 0x10004072(x), 0x1000409d(x), 0x100040ad(x)
│  ┌──└└──> 0x100040a5      8807           mov byte [edi], al
│  ╎││  │   0x100040a7      83c701         add edi, 1
│  ╎││  │   0x100040aa      83ea01         sub edx, 1
│  └──────< 0x100040ad      75f6           jne 0x100040a5
│   ││  │   ; CODE XREF from fcn.10004040 @ 0x100040a3(x)
│   │└────> 0x100040af      8b442408       mov eax, dword [arg_4h]
│   │   │   0x100040b3      5f             pop edi
│   │   │   0x100040b4      c3             ret
│   │   │   ; CODE XREF from fcn.10004040 @ 0x1000404a(x)
│   │   └─> 0x100040b5      8b442404       mov eax, dword [arg_4h]
└   │       0x100040b9      c3             ret
=== FUNCTION 0x10001b41 fcn.10001b41 ===
            ; XREFS: CALL 0x10001b5a  CALL 0x1000415c  CALL 0x10004186  
            ; XREFS: CALL 0x100041c7  CALL 0x10004227  CALL 0x10004299  
            ; XREFS: CALL 0x10004302  CALL 0x10004923  CALL 0x10004963  
            ; XREFS: CALL 0x1000499f  CALL 0x100049c8  CALL 0x10004a3d  
            ; XREFS: CALL 0x10007b87  CALL 0x10007ba3  CALL 0x10007be4  
            ; XREFS: CALL 0x10009b7f  CALL 0x10009f6a  CALL 0x10009f93  
┌ 19: fcn.10001b41 ();
│           0x10001b41      e8b2100000     call fcn.10002bf8
│           0x10001b46      85c0           test eax, eax
│       ┌─< 0x10001b48      7506           jne 0x10001b50
│       │   0x10001b4a      b874e10010     mov eax, 0x1000e174
│       │   0x10001b4f      c3             ret
│       │   ; CODE XREF from fcn.10001b41 @ 0x10001b48(x)
│       └─> 0x10001b50      83c00c         add eax, 0xc                ; 12
└           0x10001b53      c3             ret
=== FUNCTION 0x10001aec fcn.10001aec ===
            ; CALL XREF from fcn.10001b54 @ 0x10001b65(x)
            ; CALL XREF from fcn.10002fb5 @ 0x10003035(x)
            ; CALL XREFS from fcn.10006a1f @ 0x10006ba1(x), 0x10006c2e(x)
┌ 66: fcn.10001aec (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10001aec      8bff           mov edi, edi
│           0x10001aee      55             push ebp
│           0x10001aef      8bec           mov ebp, esp
│           0x10001af1      8b4508         mov eax, dword [arg_8h]
│           0x10001af4      33c9           xor ecx, ecx
│           ; CODE XREF from fcn.10001aec @ 0x10001b03(x)
│       ┌─> 0x10001af6      3b04cd08e0..   cmp eax, dword [ecx*8 + 0x1000e008]
│      ┌──< 0x10001afd      7413           je 0x10001b12
│      │╎   0x10001aff      41             inc ecx
│      │╎   0x10001b00      83f92d         cmp ecx, 0x2d               ; '-' ; 45
│      │└─< 0x10001b03      72f1           jb 0x10001af6
│      │    0x10001b05      8d48ed         lea ecx, [eax - 0x13]
│      │    0x10001b08      83f911         cmp ecx, 0x11               ; 17
│      │┌─< 0x10001b0b      770e           ja 0x10001b1b
│      ││   0x10001b0d      6a0d           push 0xd                    ; 13
│      ││   0x10001b0f      58             pop eax
│      ││   0x10001b10      5d             pop ebp
│      ││   0x10001b11      c3             ret
│      ││   ; CODE XREF from fcn.10001aec @ 0x10001afd(x)
│      └──> 0x10001b12      8b04cd0ce0..   mov eax, dword [ecx*8 + 0x1000e00c] ; [0x1000e00c:4]=22
│       │   0x10001b19      5d             pop ebp
│       │   0x10001b1a      c3             ret
│       │   ; CODE XREF from fcn.10001aec @ 0x10001b0b(x)
│       └─> 0x10001b1b      0544ffffff     add eax, 0xffffff44         ; 4294967108
│           0x10001b20      6a0e           push 0xe                    ; 14
│           0x10001b22      59             pop ecx
│           0x10001b23      3bc8           cmp ecx, eax
│           0x10001b25      1bc0           sbb eax, eax
│           0x10001b27      23c1           and eax, ecx
│           0x10001b29      83c008         add eax, 8
│           0x10001b2c      5d             pop ebp
└           0x10001b2d      c3             ret
=== FUNCTION 0x10004cc9 fcn.10004cc9 ===
            ; XREFS: CALL 0x10001b82  CALL 0x10005726  CALL 0x10005737  
            ; XREFS: CALL 0x10005743  CALL 0x10005753  CALL 0x10005774  
            ; XREFS: CALL 0x10005780  CALL 0x1000578c  CALL 0x1000579c  
            ; XREFS: CALL 0x100057bd  CALL 0x100057c9  CALL 0x100057d5  
            ; XREFS: CALL 0x100057e5  CALL 0x10007e99  CALL 0x10007f02  
            ; XREFS: CALL 0x10008abb  CALL 0x10009a28  
┌ 50: fcn.10004cc9 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10004cc9      8bff           mov edi, edi
│           0x10004ccb      55             push ebp
│           0x10004ccc      8bec           mov ebp, esp
│           0x10004cce      8b4508         mov eax, dword [arg_8h]
│           0x10004cd1      56             push esi
│           0x10004cd2      33f6           xor esi, esi
│           0x10004cd4      3bc6           cmp eax, esi
│       ┌─< 0x10004cd6      751d           jne 0x10004cf5
│       │   0x10004cd8      e851ceffff     call fcn.10001b2e
│       │   0x10004cdd      56             push esi
│       │   0x10004cde      56             push esi
│       │   0x10004cdf      56             push esi
│       │   0x10004ce0      56             push esi
│       │   0x10004ce1      56             push esi
│       │   0x10004ce2      c70016000000   mov dword [eax], 0x16       ; [0x16:4]=-1 ; 22
│       │   0x10004ce8      e8d9cdffff     call fcn.10001ac6
│       │   0x10004ced      83c414         add esp, 0x14
│       │   0x10004cf0      83c8ff         or eax, 0xffffffff          ; -1
│      ┌──< 0x10004cf3      eb03           jmp 0x10004cf8
│      ││   ; CODE XREF from fcn.10004cc9 @ 0x10004cd6(x)
│      │└─> 0x10004cf5      8b4010         mov eax, dword [eax + 0x10]
│      │    ; CODE XREF from fcn.10004cc9 @ 0x10004cf3(x)
│      └──> 0x10004cf8      5e             pop esi
│           0x10004cf9      5d             pop ebp
└           0x10004cfa      c3             ret
=== FUNCTION 0x10004b14 fcn.10004b14 ===
            ; CALL XREFS from fcn.10001b77 @ 0x10001bf0(x), 0x10001bfc(x)
            ; CALL XREFS from fcn.10008ab0 @ 0x10008b2e(x), 0x10008b3a(x)
┌ 6: fcn.10004b14 ();
│           0x10004b14      b8e0e10010     mov eax, 0x1000e1e0
└           0x10004b19      c3             ret
=== FUNCTION 0x10004ab0 fcn.10004ab0 ===
            ; CALL XREF from fcn.10001b77 @ 0x10001c0b(x)
            ; CALL XREF from fcn.10004258 @ 0x10004342(x)
            ; CALL XREF from fcn.10008ab0 @ 0x10008b49(x)
┌ 100: fcn.10004ab0 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10004ab0      8bff           mov edi, edi
│           0x10004ab2      55             push ebp
│           0x10004ab3      8bec           mov ebp, esp
│           0x10004ab5      8b4508         mov eax, dword [arg_8h]
│           0x10004ab8      83f8fe         cmp eax, 0xfffffffe
│       ┌─< 0x10004abb      750f           jne 0x10004acc
│       │   0x10004abd      e86cd0ffff     call fcn.10001b2e
│       │   0x10004ac2      c70009000000   mov dword [eax], 9
│       │   0x10004ac8      33c0           xor eax, eax
│       │   0x10004aca      5d             pop ebp
│       │   0x10004acb      c3             ret
│       │   ; CODE XREF from fcn.10004ab0 @ 0x10004abb(x)
│       └─> 0x10004acc      56             push esi
│           0x10004acd      33f6           xor esi, esi
│           0x10004acf      3bc6           cmp eax, esi
│       ┌─< 0x10004ad1      7c08           jl 0x10004adb
│       │   0x10004ad3      3b05b0090110   cmp eax, dword [0x100109b0] ; [0x100109b0:4]=0
│      ┌──< 0x10004ad9      721c           jb 0x10004af7
│      ││   ; CODE XREF from fcn.10004ab0 @ 0x10004ad1(x)
│      │└─> 0x10004adb      e84ed0ffff     call fcn.10001b2e
│      │    0x10004ae0      56             push esi
│      │    0x10004ae1      56             push esi
│      │    0x10004ae2      56             push esi
│      │    0x10004ae3      56             push esi
│      │    0x10004ae4      56             push esi
│      │    0x10004ae5      c70009000000   mov dword [eax], 9
│      │    0x10004aeb      e8d6cfffff     call fcn.10001ac6
│      │    0x10004af0      83c414         add esp, 0x14
│      │    0x10004af3      33c0           xor eax, eax
│      │┌─< 0x10004af5      eb1a           jmp 0x10004b11
│      ││   ; CODE XREF from fcn.10004ab0 @ 0x10004ad9(x)
│      └──> 0x10004af7      8bc8           mov ecx, eax
│       │   0x10004af9      83e01f         and eax, 0x1f               ; 31
│       │   0x10004afc      c1f905         sar ecx, 5
│       │   0x10004aff      8b0c8dc009..   mov ecx, dword [ecx*4 + 0x100109c0] ; [0x100109c0:4]=0
│       │   0x10004b06      c1e006         shl eax, 6
│       │   0x10004b09      0fbe440104     movsx eax, byte [ecx + eax + 4]
│       │   0x10004b0e      83e040         and eax, 0x40               ; 64
│       │   ; CODE XREF from fcn.10004ab0 @ 0x10004af5(x)
│       └─> 0x10004b11      5e             pop esi
│           0x10004b12      5d             pop ebp
└           0x10004b13      c3             ret
=== FUNCTION 0x10004a67 fcn.10004a67 ===
            ; CALL XREF from fcn.10001b77 @ 0x10001c16(x)
            ; CALL XREF from fcn.10008ab0 @ 0x10008b54(x)
┌ 73: fcn.10004a67 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10004a67      8bff           mov edi, edi
│           0x10004a69      55             push ebp
│           0x10004a6a      8bec           mov ebp, esp
│           0x10004a6c      ff0598f30010   inc dword [0x1000f398]      ; [0x1000f398:4]=0
│           0x10004a72      6800100000     push 0x1000                 ; int32_t arg_8h
│           0x10004a77      e8c7e5ffff     call fcn.10003043
│           0x10004a7c      59             pop ecx
│           0x10004a7d      8b4d08         mov ecx, dword [arg_8h]
│           0x10004a80      894108         mov dword [ecx + 8], eax
│           0x10004a83      85c0           test eax, eax
│       ┌─< 0x10004a85      740d           je 0x10004a94
│       │   0x10004a87      83490c08       or dword [ecx + 0xc], 8
│       │   0x10004a8b      c741180010..   mov dword [ecx + 0x18], 0x1000 ; [0x1000:4]=-1
│      ┌──< 0x10004a92      eb11           jmp 0x10004aa5
│      ││   ; CODE XREF from fcn.10004a67 @ 0x10004a85(x)
│      │└─> 0x10004a94      83490c04       or dword [ecx + 0xc], 4
│      │    0x10004a98      8d4114         lea eax, [ecx + 0x14]
│      │    0x10004a9b      894108         mov dword [ecx + 8], eax
│      │    0x10004a9e      c741180200..   mov dword [ecx + 0x18], 2
│      │    ; CODE XREF from fcn.10004a67 @ 0x10004a92(x)
│      └──> 0x10004aa5      8b4108         mov eax, dword [ecx + 8]
│           0x10004aa8      83610400       and dword [ecx + 4], 0
│           0x10004aac      8901           mov dword [ecx], eax
│           0x10004aae      5d             pop ebp
└           0x10004aaf      c3             ret
=== FUNCTION 0x1000498b fcn.1000498b ===
            ; CALL XREFS from fcn.10001b77 @ 0x10001c46(x), 0x10001cb5(x)
            ; CALL XREF from fcn.10007e6a @ 0x10007ea0(x)
            ; CALL XREFS from fcn.10008ab0 @ 0x10008b85(x), 0x10008bfd(x)
┌ 210: fcn.1000498b (int32_t arg_8h, int32_t arg_ch, int32_t arg_10h);
│ `- args(sp[0x8..0x10]) vars(2:sp[0x4..0x1c])
│           0x1000498b      6a10           push 0x10                   ; 16
│           0x1000498d      6890c60010     push 0x1000c690
│           0x10004992      e81df4ffff     call fcn.10003db4
│           0x10004997      8b4508         mov eax, dword [arg_8h]
│           0x1000499a      83f8fe         cmp eax, 0xfffffffe
│       ┌─< 0x1000499d      751b           jne 0x100049ba
│       │   0x1000499f      e89dd1ffff     call fcn.10001b41
│       │   0x100049a4      832000         and dword [eax], 0
│       │   0x100049a7      e882d1ffff     call fcn.10001b2e
│       │   0x100049ac      c70009000000   mov dword [eax], 9
│       │   ; CODE XREF from fcn.1000498b @ 0x100049e7(x)
│      ┌──> 0x100049b2      83c8ff         or eax, 0xffffffff          ; -1
│     ┌───< 0x100049b5      e99d000000     jmp 0x10004a57
│     │╎│   ; CODE XREF from fcn.1000498b @ 0x1000499d(x)
│     │╎└─> 0x100049ba      33ff           xor edi, edi
│     │╎    0x100049bc      3bc7           cmp eax, edi
│     │╎┌─< 0x100049be      7c08           jl 0x100049c8
│     │╎│   0x100049c0      3b05b0090110   cmp eax, dword [0x100109b0] ; [0x100109b0:4]=0
│    ┌────< 0x100049c6      7221           jb 0x100049e9
│    ││╎│   ; CODE XREFS from fcn.1000498b @ 0x100049be(x), 0x10004a07(x)
│   ┌───└─> 0x100049c8      e874d1ffff     call fcn.10001b41
│   ╎││╎    0x100049cd      8938           mov dword [eax], edi
│   ╎││╎    0x100049cf      e85ad1ffff     call fcn.10001b2e
│   ╎││╎    0x100049d4      c70009000000   mov dword [eax], 9
│   ╎││╎    0x100049da      57             push edi
│   ╎││╎    0x100049db      57             push edi
│   ╎││╎    0x100049dc      57             push edi
│   ╎││╎    0x100049dd      57             push edi
│   ╎││╎    0x100049de      57             push edi
│   ╎││╎    0x100049df      e8e2d0ffff     call fcn.10001ac6
│   ╎││╎    0x100049e4      83c414         add esp, 0x14
│   ╎││└──< 0x100049e7      ebc9           jmp 0x100049b2
│   ╎││     ; CODE XREF from fcn.1000498b @ 0x100049c6(x)
│   ╎└────> 0x100049e9      8bc8           mov ecx, eax
│   ╎ │     0x100049eb      c1f905         sar ecx, 5
│   ╎ │     0x100049ee      8d1c8dc009..   lea ebx, [ecx*4 + 0x100109c0]
│   ╎ │     0x100049f5      8bf0           mov esi, eax
│   ╎ │     0x100049f7      83e61f         and esi, 0x1f               ; 31
│   ╎ │     0x100049fa      c1e606         shl esi, 6
│   ╎ │     0x100049fd      8b0b           mov ecx, dword [ebx]
│   ╎ │     0x100049ff      0fbe4c3104     movsx ecx, byte [ecx + esi + 4]
│   ╎ │     0x10004a04      83e101         and ecx, 1
│   └─────< 0x10004a07      74bf           je 0x100049c8
│     │     0x10004a09      50             push eax                    ; int32_t arg_8h
│     │     0x10004a0a      e8fe310000     call fcn.10007c0d
│     │     0x10004a0f      59             pop ecx
│     │     0x10004a10      897dfc         mov dword [var_4h], edi
│     │     0x10004a13      8b03           mov eax, dword [ebx]
│     │     0x10004a15      f644300401     test byte [eax + esi + 4], 1
│     │ ┌─< 0x10004a1a      7416           je 0x10004a32
│     │ │   0x10004a1c      ff7510         push dword [arg_10h]        ; LPCVOID lpBuffer
│     │ │   0x10004a1f      ff750c         push dword [arg_ch]         ; int32_t arg_ch
│     │ │   0x10004a22      ff7508         push dword [arg_8h]         ; int32_t arg_8h
│     │ │   0x10004a25      e82ef8ffff     call fcn.10004258
│     │ │   0x10004a2a      83c40c         add esp, 0xc
│     │ │   0x10004a2d      8945e4         mov dword [var_1ch], eax
│     │┌──< 0x10004a30      eb16           jmp 0x10004a48
│     │││   ; CODE XREF from fcn.1000498b @ 0x10004a1a(x)
│     ││└─> 0x10004a32      e8f7d0ffff     call fcn.10001b2e
│     ││    0x10004a37      c70009000000   mov dword [eax], 9
│     ││    0x10004a3d      e8ffd0ffff     call fcn.10001b41
│     ││    0x10004a42      8938           mov dword [eax], edi
│     ││    0x10004a44      834de4ff       or dword [var_1ch], 0xffffffff ; [0xffffffff:4]=-1 ; -1
│     ││    ; CODE XREF from fcn.1000498b @ 0x10004a30(x)
│     │└──> 0x10004a48      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294
│     │     0x10004a4f      e809000000     call fcn.10004a5d
│     │     0x10004a54      8b45e4         mov eax, dword [var_1ch]
│     │     ; CODE XREF from fcn.1000498b @ 0x100049b5(x)
│     └───> 0x10004a57      e89df3ffff     call fcn.10003df9
└           0x10004a5c      c3             ret
=== FUNCTION 0x1000413f fcn.1000413f ===
            ; CALL XREF from fcn.10001b77 @ 0x10001c91(x)
            ; CALL XREF from fcn.10008ab0 @ 0x10008bd1(x)
┌ 271: fcn.1000413f (int32_t arg_8h, int32_t arg_ch, int32_t arg_10h, int32_t arg_14h);
│ `- args(sp[0x8..0x14]) vars(3:sp[0x4..0x24])
│           0x1000413f      6a14           push 0x14                   ; 20
│           0x10004141      6870c60010     push 0x1000c670
│           0x10004146      e869fcffff     call fcn.10003db4
│           0x1000414b      83ceff         or esi, 0xffffffff          ; -1
│           0x1000414e      8975dc         mov dword [var_24h], esi
│           0x10004151      8975e0         mov dword [var_20h], esi
│           0x10004154      8b4508         mov eax, dword [arg_8h]
│           0x10004157      83f8fe         cmp eax, 0xfffffffe
│       ┌─< 0x1000415a      751c           jne 0x10004178
│       │   0x1000415c      e8e0d9ffff     call fcn.10001b41
│       │   0x10004161      832000         and dword [eax], 0
│       │   0x10004164      e8c5d9ffff     call fcn.10001b2e
│       │   0x10004169      c70009000000   mov dword [eax], 9
│       │   ; CODE XREF from fcn.1000413f @ 0x100041a5(x)
│      ┌──> 0x1000416f      8bc6           mov eax, esi
│      ╎│   0x10004171      8bd6           mov edx, esi
│     ┌───< 0x10004173      e9d0000000     jmp 0x10004248
│     │╎│   ; CODE XREF from fcn.1000413f @ 0x1000415a(x)
│     │╎└─> 0x10004178      33ff           xor edi, edi
│     │╎    0x1000417a      3bc7           cmp eax, edi
│     │╎┌─< 0x1000417c      7c08           jl 0x10004186
│     │╎│   0x1000417e      3b05b0090110   cmp eax, dword [0x100109b0] ; [0x100109b0:4]=0
│    ┌────< 0x10004184      7221           jb 0x100041a7
│    ││╎│   ; CODE XREF from fcn.1000413f @ 0x1000417c(x)
│    ││╎└─> 0x10004186      e8b6d9ffff     call fcn.10001b41
│    ││╎    0x1000418b      8938           mov dword [eax], edi
│    ││╎    0x1000418d      e89cd9ffff     call fcn.10001b2e
│    ││╎    0x10004192      c70009000000   mov dword [eax], 9
│    ││╎    0x10004198      57             push edi
│    ││╎    0x10004199      57             push edi
│    ││╎    0x1000419a      57             push edi
│    ││╎    0x1000419b      57             push edi
│    ││╎    0x1000419c      57             push edi
│    ││╎    0x1000419d      e824d9ffff     call fcn.10001ac6
│    ││╎    0x100041a2      83c414         add esp, 0x14
│    ││└──< 0x100041a5      ebc8           jmp 0x1000416f
│    ││     ; CODE XREF from fcn.1000413f @ 0x10004184(x)
│    └────> 0x100041a7      8bc8           mov ecx, eax
│     │     0x100041a9      c1f905         sar ecx, 5
│     │     0x100041ac      8d1c8dc009..   lea ebx, [ecx*4 + 0x100109c0]
│     │     0x100041b3      8bf0           mov esi, eax
│     │     0x100041b5      83e61f         and esi, 0x1f               ; 31
│     │     0x100041b8      c1e606         shl esi, 6
│     │     0x100041bb      8b0b           mov ecx, dword [ebx]
│     │     0x100041bd      0fbe4c3104     movsx ecx, byte [ecx + esi + 4]
│     │     0x100041c2      83e101         and ecx, 1
│     │ ┌─< 0x100041c5      7526           jne 0x100041ed
│     │ │   0x100041c7      e875d9ffff     call fcn.10001b41
│     │ │   0x100041cc      8938           mov dword [eax], edi
│     │ │   0x100041ce      e85bd9ffff     call fcn.10001b2e
│     │ │   0x100041d3      c70009000000   mov dword [eax], 9
│     │ │   0x100041d9      57             push edi
│     │ │   0x100041da      57             push edi
│     │ │   0x100041db      57             push edi
│     │ │   0x100041dc      57             push edi
│     │ │   0x100041dd      57             push edi
│     │ │   0x100041de      e8e3d8ffff     call fcn.10001ac6
│     │ │   0x100041e3      83c414         add esp, 0x14
│     │ │   0x100041e6      83caff         or edx, 0xffffffff          ; -1
│     │ │   0x100041e9      8bc2           mov eax, edx
│     │┌──< 0x100041eb      eb5b           jmp 0x10004248
│     │││   ; CODE XREF from fcn.1000413f @ 0x100041c5(x)
│     ││└─> 0x100041ed      50             push eax                    ; int32_t arg_8h
│     ││    0x100041ee      e81a3a0000     call fcn.10007c0d
│     ││    0x100041f3      59             pop ecx
│     ││    0x100041f4      897dfc         mov dword [var_4h], edi
│     ││    0x100041f7      8b03           mov eax, dword [ebx]
│     ││    0x100041f9      f644300401     test byte [eax + esi + 4], 1
│     ││┌─< 0x100041fe      741c           je 0x1000421c
│     │││   0x10004200      ff7514         push dword [arg_14h]        ; DWORD dwMoveMethod
│     │││   0x10004203      ff7510         push dword [arg_10h]        ; int32_t arg_10h
│     │││   0x10004206      ff750c         push dword [arg_ch]         ; int32_t arg_ch
│     │││   0x10004209      ff7508         push dword [arg_8h]         ; int32_t arg_8h
│     │││   0x1000420c      e8a9feffff     call fcn.100040ba
│     │││   0x10004211      83c410         add esp, 0x10
│     │││   0x10004214      8945dc         mov dword [var_24h], eax
│     │││   0x10004217      8955e0         mov dword [var_20h], edx
│    ┌────< 0x1000421a      eb1a           jmp 0x10004236
│    ││││   ; CODE XREF from fcn.1000413f @ 0x100041fe(x)
│    │││└─> 0x1000421c      e80dd9ffff     call fcn.10001b2e
│    │││    0x10004221      c70009000000   mov dword [eax], 9
│    │││    0x10004227      e815d9ffff     call fcn.10001b41
│    │││    0x1000422c      8938           mov dword [eax], edi
│    │││    0x1000422e      834ddcff       or dword [var_24h], 0xffffffff ; [0xffffffff:4]=-1 ; -1
│    │││    0x10004232      834de0ff       or dword [var_20h], 0xffffffff ; [0xffffffff:4]=-1 ; -1
│    │││    ; CODE XREF from fcn.1000413f @ 0x1000421a(x)
│    └────> 0x10004236      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294
│     ││    0x1000423d      e80c000000     call fcn.1000424e
│     ││    0x10004242      8b45dc         mov eax, dword [var_24h]
│     ││    0x10004245      8b55e0         mov edx, dword [var_20h]
│     ││    ; CODE XREFS from fcn.1000413f @ 0x10004173(x), 0x100041eb(x)
│     └└──> 0x10004248      e8acfbffff     call fcn.10003df9
└           0x1000424d      c3             ret
=== FUNCTION 0x10002c71 fcn.10002c71 ===
            ; XREFS: CALL 0x10001cee  CALL 0x1000435d  CALL 0x10004f2d  
            ; XREFS: CALL 0x10005236  CALL 0x10005699  CALL 0x100056b0  
            ; XREFS: CALL 0x100070c9  
┌ 26: fcn.10002c71 ();
│           0x10002c71      8bff           mov edi, edi
│           0x10002c73      56             push esi
│           0x10002c74      e87fffffff     call fcn.10002bf8
│           0x10002c79      8bf0           mov esi, eax
│           0x10002c7b      85f6           test esi, esi
│       ┌─< 0x10002c7d      7508           jne 0x10002c87
│       │   0x10002c7f      6a10           push 0x10                   ; 16 ; int32_t arg_8h
│       │   0x10002c81      e8cc040000     call fcn.10003152
│       │   0x10002c86      59             pop ecx
│       │   ; CODE XREF from fcn.10002c71 @ 0x10002c7d(x)
│       └─> 0x10002c87      8bc6           mov eax, esi
│           0x10002c89      5e             pop esi
└           0x10002c8a      c3             ret
=== FUNCTION 0x10003152 fcn.10003152 ===
            ; CALL XREF from fcn.10002c71 @ 0x10002c81(x)
            ; CALL XREF from fcn.10004f21 @ 0x10004f4d(x)
            ; CALL XREF from fcn.1000568d @ 0x100056be(x)
            ; CALL XREF from fcn.10005cf1 @ 0x10005d13(x)
            ; CALL XREF from fcn.10008d90 @ +0x1f(x)
┌ 41: fcn.10003152 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10003152      8bff           mov edi, edi
│           0x10003154      55             push ebp
│           0x10003155      8bec           mov ebp, esp
│           0x10003157      e8893c0000     call fcn.10006de5
│           0x1000315c      ff7508         push dword [arg_8h]         ; int32_t arg_8h
│           0x1000315f      e8d63a0000     call fcn.10006c3a
│           0x10003164      ff3580e10010   push dword [0x1000e180]
│           0x1000316a      e8b6f8ffff     call fcn.10002a25
│           0x1000316f      68ff000000     push 0xff                   ; 255
│           0x10003174      ffd0           call eax
│           0x10003176      83c40c         add esp, 0xc
│           0x10003179      5d             pop ebp
└           0x1000317a      c3             ret
=== FUNCTION 0x10006de5 fcn.10006de5 ===
            ; CALL XREF from fcn.10003152 @ 0x10003157(x)
            ; CALL XREF from fcn.10005c2e @ 0x10005c4a(x)
            ; CALL XREF from fcn.10006837 @ 0x1000685a(x)
┌ 57: fcn.10006de5 ();
│           0x10006de5      6a03           push 3                      ; 3 ; int32_t arg_8h
│           0x10006de7      e8a5270000     call fcn.10009591
│           0x10006dec      59             pop ecx
│           0x10006ded      83f801         cmp eax, 1                  ; 1
│       ┌─< 0x10006df0      7415           je 0x10006e07
│       │   0x10006df2      6a03           push 3                      ; 3 ; int32_t arg_8h
│       │   0x10006df4      e898270000     call fcn.10009591
│       │   0x10006df9      59             pop ecx
│       │   0x10006dfa      85c0           test eax, eax
│      ┌──< 0x10006dfc      751f           jne 0x10006e1d
│      ││   0x10006dfe      833d10ef00..   cmp dword [0x1000ef10], 1   ; [0x1000ef10:4]=0
│     ┌───< 0x10006e05      7516           jne 0x10006e1d
│     │││   ; CODE XREF from fcn.10006de5 @ 0x10006df0(x)
│     ││└─> 0x10006e07      68fc000000     push 0xfc                   ; 252 ; int32_t arg_8h
│     ││    0x10006e0c      e829feffff     call fcn.10006c3a
│     ││    0x10006e11      68ff000000     push 0xff                   ; 255 ; int32_t arg_8h
│     ││    0x10006e16      e81ffeffff     call fcn.10006c3a
│     ││    0x10006e1b      59             pop ecx
│     ││    0x10006e1c      59             pop ecx
│     ││    ; CODE XREFS from fcn.10006de5 @ 0x10006dfc(x), 0x10006e05(x)
└     └└──> 0x10006e1d      c3             ret
=== FUNCTION 0x10006c3a fcn.10006c3a ===
            ; XREFS: CALL 0x1000315f  CALL 0x10005c51  CALL 0x10006861  
            ; XREFS: CALL 0x10006e0c  CALL 0x10006e16  CALL 0x100095fd  
┌ 427: fcn.10006c3a (int32_t arg_8h);
│ `- args(sp[0x4..0x4]) vars(2:sp[0x8..0xc])
│           0x10006c3a      8bff           mov edi, edi
│           0x10006c3c      55             push ebp
│           0x10006c3d      8bec           mov ebp, esp
│           0x10006c3f      51             push ecx
│           0x10006c40      51             push ecx
│           0x10006c41      53             push ebx
│           0x10006c42      8b5d08         mov ebx, dword [arg_8h]
│           0x10006c45      56             push esi
│           0x10006c46      57             push edi
│           0x10006c47      33f6           xor esi, esi
│           0x10006c49      33ff           xor edi, edi
│           0x10006c4b      897dfc         mov dword [var_4h], edi
│           ; CODE XREF from fcn.10006c3a @ 0x10006c5e(x)
│       ┌─> 0x10006c4e      3b1cfdd0eb..   cmp ebx, dword [edi*8 + 0x1000ebd0]
│      ┌──< 0x10006c55      7409           je 0x10006c60
│      │╎   0x10006c57      47             inc edi
│      │╎   0x10006c58      897dfc         mov dword [var_4h], edi
│      │╎   0x10006c5b      83ff17         cmp edi, 0x17               ; 23
│      │└─< 0x10006c5e      72ee           jb 0x10006c4e
│      │    ; CODE XREF from fcn.10006c3a @ 0x10006c55(x)
│      └──> 0x10006c60      83ff17         cmp edi, 0x17               ; 23
│       ┌─< 0x10006c63      0f8377010000   jae 0x10006de0
│       │   0x10006c69      6a03           push 3                      ; 3 ; int32_t arg_8h
│       │   0x10006c6b      e821290000     call fcn.10009591
│       │   0x10006c70      59             pop ecx
│       │   0x10006c71      83f801         cmp eax, 1                  ; 1
│      ┌──< 0x10006c74      0f8434010000   je 0x10006dae
│      ││   0x10006c7a      6a03           push 3                      ; 3 ; int32_t arg_8h
│      ││   0x10006c7c      e810290000     call fcn.10009591
│      ││   0x10006c81      59             pop ecx
│      ││   0x10006c82      85c0           test eax, eax
│     ┌───< 0x10006c84      750d           jne 0x10006c93
│     │││   0x10006c86      833d10ef00..   cmp dword [0x1000ef10], 1   ; [0x1000ef10:4]=0
│    ┌────< 0x10006c8d      0f841b010000   je 0x10006dae
│    ││││   ; CODE XREF from fcn.10006c3a @ 0x10006c84(x)
│    │└───> 0x10006c93      81fbfc000000   cmp ebx, 0xfc               ; 252
│    │┌───< 0x10006c99      0f8441010000   je 0x10006de0
│    ││││   0x10006c9f      6898b90010     push str.Runtime_Error__n_nProgram: ; 0x1000b998 ; "Runtime Error!\n\nProgram:" ; int32_t arg_10h
│    ││││   0x10006ca4      bb14030000     mov ebx, 0x314              ; 788
│    ││││   0x10006ca9      53             push ebx                    ; int32_t arg_ch
│    ││││   0x10006caa      bf38f50010     mov edi, 0x1000f538
│    ││││   0x10006caf      57             push edi                    ; int32_t arg_8h
│    ││││   0x10006cb0      e828070000     call fcn.100073dd
│    ││││   0x10006cb5      83c40c         add esp, 0xc
│    ││││   0x10006cb8      85c0           test eax, eax
│   ┌─────< 0x10006cba      740d           je 0x10006cc9
│   │││││   0x10006cbc      56             push esi
│   │││││   0x10006cbd      56             push esi
│   │││││   0x10006cbe      56             push esi
│   │││││   0x10006cbf      56             push esi
│   │││││   0x10006cc0      56             push esi
│   │││││   0x10006cc1      e8d8acffff     call fcn.1000199e
│   │││││   0x10006cc6      83c414         add esp, 0x14
│   │││││   ; CODE XREF from fcn.10006c3a @ 0x10006cba(x)
│   └─────> 0x10006cc9      6804010000     push 0x104                  ; 260 ; DWORD nSize
│    ││││   0x10006cce      be51f50010     mov esi, 0x1000f551
│    ││││   0x10006cd3      56             push esi                    ; LPSTR lpFilename
│    ││││   0x10006cd4      6a00           push 0                      ; HMODULE hModule
│    ││││   0x10006cd6      c60555f600..   mov byte [0x1000f655], 0    ; [0x1000f655:1]=0
│    ││││   0x10006cdd      ff1584b00010   call dword [sym.imp.KERNEL32.dll_GetModuleFileNameA] ; 0x1000b084 ; DWORD GetModuleFileNameA(HMODULE hModule, LPSTR lpFilename, DWORD nSize)
│    ││││   0x10006ce3      85c0           test eax, eax
│   ┌─────< 0x10006ce5      7526           jne 0x10006d0d
│   │││││   0x10006ce7      6880b90010     push str._program_name_unknown_ ; 0x1000b980 ; "<program name unknown>" ; int32_t arg_10h
│   │││││   0x10006cec      68fb020000     push 0x2fb                  ; 763 ; int32_t arg_ch
│   │││││   0x10006cf1      56             push esi                    ; int32_t arg_8h
│   │││││   0x10006cf2      e8e6060000     call fcn.100073dd
│   │││││   0x10006cf7      83c40c         add esp, 0xc
│   │││││   0x10006cfa      85c0           test eax, eax
│  ┌──────< 0x10006cfc      740f           je 0x10006d0d
│  ││││││   0x10006cfe      33c0           xor eax, eax
│  ││││││   0x10006d00      50             push eax
│  ││││││   0x10006d01      50             push eax
│  ││││││   0x10006d02      50             push eax
│  ││││││   0x10006d03      50             push eax
│  ││││││   0x10006d04      50             push eax
│  ││││││   0x10006d05      e894acffff     call fcn.1000199e
│  ││││││   0x10006d0a      83c414         add esp, 0x14
│  ││││││   ; CODE XREFS from fcn.10006c3a @ 0x10006ce5(x), 0x10006cfc(x)
│  └└─────> 0x10006d0d      56             push esi                    ; int32_t arg_4h
│    ││││   0x10006d0e      e8bdebffff     call fcn.100058d0
│    ││││   0x10006d13      40             inc eax
│    ││││   0x10006d14      59             pop ecx
│    ││││   0x10006d15      83f83c         cmp eax, 0x3c               ; '<' ; 60
│   ┌─────< 0x10006d18      7638           jbe 0x10006d52
│   │││││   0x10006d1a      56             push esi                    ; int32_t arg_4h
│   │││││   0x10006d1b      e8b0ebffff     call fcn.100058d0
│   │││││   0x10006d20      83ee3b         sub esi, 0x3b               ; 59
│   │││││   0x10006d23      03c6           add eax, esi
│   │││││   0x10006d25      6a03           push 3                      ; 3 ; uint32_t arg_14h
│   │││││   0x10006d27      b94cf80010     mov ecx, 0x1000f84c
│   │││││   0x10006d2c      687cb90010     push 0x1000b97c             ; "..." ; int32_t arg_10h
│   │││││   0x10006d31      2bc8           sub ecx, eax
│   │││││   0x10006d33      51             push ecx                    ; uint32_t arg_ch
│   │││││   0x10006d34      50             push eax                    ; int32_t arg_8h
│   │││││   0x10006d35      e8ec1b0000     call fcn.10008926
│   │││││   0x10006d3a      83c414         add esp, 0x14
│   │││││   0x10006d3d      85c0           test eax, eax
│  ┌──────< 0x10006d3f      7411           je 0x10006d52
│  ││││││   0x10006d41      33f6           xor esi, esi
│  ││││││   0x10006d43      56             push esi
│  ││││││   0x10006d44      56             push esi
│  ││││││   0x10006d45      56             push esi
│  ││││││   0x10006d46      56             push esi
│  ││││││   0x10006d47      56             push esi
│  ││││││   0x10006d48      e851acffff     call fcn.1000199e
│  ││││││   0x10006d4d      83c414         add esp, 0x14
│ ┌───────< 0x10006d50      eb02           jmp 0x10006d54
│ │││││││   ; CODE XREFS from fcn.10006c3a @ 0x10006d18(x), 0x10006d3f(x)
│ │└└─────> 0x10006d52      33f6           xor esi, esi
│ │  ││││   ; CODE XREF from fcn.10006c3a @ 0x10006d50(x)
│ └───────> 0x10006d54      6878b90010     push 0x1000b978             ; "\n\n" ; int32_t arg_10h
│    ││││   0x10006d59      53             push ebx                    ; int32_t arg_ch
│    ││││   0x10006d5a      57             push edi                    ; int32_t arg_8h
│    ││││   0x10006d5b      e80b1b0000     call fcn.1000886b
│    ││││   0x10006d60      83c40c         add esp, 0xc
│    ││││   0x10006d63      85c0           test eax, eax
│   ┌─────< 0x10006d65      740d           je 0x10006d74
│   │││││   0x10006d67      56             push esi
│   │││││   0x10006d68      56             push esi
│   │││││   0x10006d69      56             push esi
│   │││││   0x10006d6a      56             push esi
│   │││││   0x10006d6b      56             push esi
│   │││││   0x10006d6c      e82dacffff     call fcn.1000199e
│   │││││   0x10006d71      83c414         add esp, 0x14
│   │││││   ; CODE XREF from fcn.10006c3a @ 0x10006d65(x)
│   └─────> 0x10006d74      8b45fc         mov eax, dword [var_4h]
│    ││││   0x10006d77      ff34c5d4eb..   push dword [eax*8 + 0x1000ebd4] ; int32_t arg_10h
│    ││││   0x10006d7e      53             push ebx                    ; int32_t arg_ch
│    ││││   0x10006d7f      57             push edi                    ; int32_t arg_8h
│    ││││   0x10006d80      e8e61a0000     call fcn.1000886b
│    ││││   0x10006d85      83c40c         add esp, 0xc
│    ││││   0x10006d88      85c0           test eax, eax
│   ┌─────< 0x10006d8a      740d           je 0x10006d99
│   │││││   0x10006d8c      56             push esi
│   │││││   0x10006d8d      56             push esi
│   │││││   0x10006d8e      56             push esi
│   │││││   0x10006d8f      56             push esi
│   │││││   0x10006d90      56             push esi
│   │││││   0x10006d91      e808acffff     call fcn.1000199e
│   │││││   0x10006d96      83c414         add esp, 0x14
│   │││││   ; CODE XREF from fcn.10006c3a @ 0x10006d8a(x)
│   └─────> 0x10006d99      6810200100     push 0x12010                ; int32_t arg_10h
│    ││││   0x10006d9e      6850b90010     push str.Microsoft_Visual_C_Runtime_Library ; 0x1000b950 ; "Microsoft Visual C++ Runtime Library" ; int32_t arg_ch
│    ││││   0x10006da3      57             push edi                    ; int32_t arg_8h
│    ││││   0x10006da4      e87f260000     call fcn.10009428
│    ││││   0x10006da9      83c40c         add esp, 0xc
│   ┌─────< 0x10006dac      eb32           jmp 0x10006de0
│   │││││   ; CODE XREFS from fcn.10006c3a @ 0x10006c74(x), 0x10006c8d(x)
│   │└─└──> 0x10006dae      6af4           push 0xfffffffffffffff4     ; DWORD nStdHandle
│   │ │ │   0x10006db0      ff1574b00010   call dword [sym.imp.KERNEL32.dll_GetStdHandle] ; 0x1000b074 ; HANDLE GetStdHandle(DWORD nStdHandle)
│   │ │ │   0x10006db6      8bd8           mov ebx, eax
│   │ │ │   0x10006db8      3bde           cmp ebx, esi
│   │ │┌──< 0x10006dba      7424           je 0x10006de0
│   │ │││   0x10006dbc      83fbff         cmp ebx, 0xffffffff
│   │┌────< 0x10006dbf      741f           je 0x10006de0
│   │││││   0x10006dc1      6a00           push 0
│   │││││   0x10006dc3      8d45f8         lea eax, [var_8h]
│   │││││   0x10006dc6      50             push eax
│   │││││   0x10006dc7      8d34fdd4eb..   lea esi, [edi*8 + 0x1000ebd4]
│   │││││   0x10006dce      ff36           push dword [esi]            ; int32_t arg_4h
│   │││││   0x10006dd0      e8fbeaffff     call fcn.100058d0
│   │││││   0x10006dd5      59             pop ecx
│   │││││   0x10006dd6      50             push eax                    ; DWORD nNumberOfBytesToWrite
│   │││││   0x10006dd7      ff36           push dword [esi]            ; LPCVOID lpBuffer
│   │││││   0x10006dd9      53             push ebx                    ; HANDLE hFile
│   │││││   0x10006dda      ff15b8b00010   call dword [sym.imp.KERNEL32.dll_WriteFile] ; 0x1000b0b8 ; ",\xce" ; BOOL WriteFile(HANDLE hFile, LPCVOID lpBuffer, DWORD nNumberOfBytesToWrite, LPDWORD lpNumberOfBytesWritten, LPOVERLAPPED lpOverlapped)
│   │││││   ; CODE XREFS from fcn.10006c3a @ 0x10006c63(x), 0x10006c99(x), 0x10006dac(x), 0x10006dba(x), 0x10006dbf(x)
│   └└└└└─> 0x10006de0      5f             pop edi
│           0x10006de1      5e             pop esi
│           0x10006de2      5b             pop ebx
│           0x10006de3      c9             leave
└           0x10006de4      c3             ret
=== FUNCTION 0x1000568d fcn.1000568d ===
            ; CALL XREF from fcn.10001cdb @ 0x10001d16(x)
┌ 106: fcn.1000568d ();
│ afv: vars(2:sp[0x4..0x1c])
│           0x1000568d      6a0c           push 0xc                    ; 12
│           0x1000568f      68f0c60010     push 0x1000c6f0
│           0x10005694      e81be7ffff     call fcn.10003db4
│           0x10005699      e8d3d5ffff     call fcn.10002c71
│           0x1000569e      8bf0           mov esi, eax
│           0x100056a0      a184e90010     mov eax, dword [0x1000e984] ; [0x1000e984:4]=0xfffffffe
│           0x100056a5      854670         test dword [esi + 0x70], eax
│       ┌─< 0x100056a8      7422           je 0x100056cc
│       │   0x100056aa      837e6c00       cmp dword [esi + 0x6c], 0
│      ┌──< 0x100056ae      741c           je 0x100056cc
│      ││   0x100056b0      e8bcd5ffff     call fcn.10002c71
│      ││   0x100056b5      8b706c         mov esi, dword [eax + 0x6c]
│      ││   ; CODE XREF from fcn.1000568d @ 0x100056f5(x)
│     ┌───> 0x100056b8      85f6           test esi, esi
│    ┌────< 0x100056ba      7508           jne 0x100056c4
│    │╎││   0x100056bc      6a20           push 0x20                   ; 32
│    │╎││   0x100056be      e88fdaffff     call fcn.10003152
│    │╎││   0x100056c3      59             pop ecx
│    │╎││   ; CODE XREF from fcn.1000568d @ 0x100056ba(x)
│    └────> 0x100056c4      8bc6           mov eax, esi
│     ╎││   0x100056c6      e82ee7ffff     call fcn.10003df9
│     ╎││   0x100056cb      c3             ret
│     ╎││   ; CODE XREFS from fcn.1000568d @ 0x100056a8(x), 0x100056ae(x)
│     ╎└└─> 0x100056cc      6a0c           push 0xc                    ; 12 ; int32_t arg_8h
│     ╎     0x100056ce      e81e060000     call fcn.10005cf1
│     ╎     0x100056d3      59             pop ecx
│     ╎     0x100056d4      8365fc00       and dword [var_4h], 0
│     ╎     0x100056d8      8d466c         lea eax, [esi + 0x6c]
│     ╎     0x100056db      8b3d68ea0010   mov edi, dword [0x1000ea68] ; [0x1000ea68:4]=0x1000e990
│     ╎     0x100056e1      e869ffffff     call fcn.1000564f
│     ╎     0x100056e6      8945e4         mov dword [var_1ch], eax
│     ╎     0x100056e9      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294
│     ╎     0x100056f0      e802000000     call fcn.100056f7
└     └───< 0x100056f5      ebc1           jmp 0x100056b8
=== FUNCTION 0x10004f21 fcn.10004f21 ===
            ; CALL XREF from fcn.10001cdb @ 0x10001d36(x)
            ; CALL XREF from fcn.10005226 @ 0x10005240(x)
┌ 152: fcn.10004f21 ();
│ afv: vars(2:sp[0x4..0x1c])
│           0x10004f21      6a0c           push 0xc                    ; 12
│           0x10004f23      68b0c60010     push 0x1000c6b0
│           0x10004f28      e887eeffff     call fcn.10003db4
│           0x10004f2d      e83fddffff     call fcn.10002c71
│           0x10004f32      8bf8           mov edi, eax
│           0x10004f34      a184e90010     mov eax, dword [0x1000e984] ; [0x1000e984:4]=0xfffffffe
│           0x10004f39      854770         test dword [edi + 0x70], eax
│       ┌─< 0x10004f3c      741d           je 0x10004f5b
│       │   0x10004f3e      837f6c00       cmp dword [edi + 0x6c], 0
│      ┌──< 0x10004f42      7417           je 0x10004f5b
│      ││   0x10004f44      8b7768         mov esi, dword [edi + 0x68]
│      ││   ; CODE XREF from fcn.10004f21 @ 0x10004fb7(x)
│     ┌───> 0x10004f47      85f6           test esi, esi
│    ┌────< 0x10004f49      7508           jne 0x10004f53
│    │╎││   0x10004f4b      6a20           push 0x20                   ; 32
│    │╎││   0x10004f4d      e800e2ffff     call fcn.10003152
│    │╎││   0x10004f52      59             pop ecx
│    │╎││   ; CODE XREF from fcn.10004f21 @ 0x10004f49(x)
│    └────> 0x10004f53      8bc6           mov eax, esi
│     ╎││   0x10004f55      e89feeffff     call fcn.10003df9
│     ╎││   0x10004f5a      c3             ret
│     ╎││   ; CODE XREFS from fcn.10004f21 @ 0x10004f3c(x), 0x10004f42(x)
│     ╎└└─> 0x10004f5b      6a0d           push 0xd                    ; 13 ; int32_t arg_8h
│     ╎     0x10004f5d      e88f0d0000     call fcn.10005cf1
│     ╎     0x10004f62      59             pop ecx
│     ╎     0x10004f63      8365fc00       and dword [var_4h], 0
│     ╎     0x10004f67      8b7768         mov esi, dword [edi + 0x68]
│     ╎     0x10004f6a      8975e4         mov dword [var_1ch], esi
│     ╎     0x10004f6d      3b3588e80010   cmp esi, dword [0x1000e888] ; [0x1000e888:4]=0x1000e460
│     ╎ ┌─< 0x10004f73      7436           je 0x10004fab
│     ╎ │   0x10004f75      85f6           test esi, esi
│     ╎┌──< 0x10004f77      741a           je 0x10004f93
│     ╎││   0x10004f79      56             push esi
│     ╎││   0x10004f7a      ff1560b00010   call dword [sym.imp.KERNEL32.dll_InterlockedDecrement] ; 0x1000b060 ; "p\xcc"
│     ╎││   0x10004f80      85c0           test eax, eax
│    ┌────< 0x10004f82      750f           jne 0x10004f93
│    │╎││   0x10004f84      81fe60e40010   cmp esi, 0x1000e460
│   ┌─────< 0x10004f8a      7407           je 0x10004f93
│   ││╎││   0x10004f8c      56             push esi
│   ││╎││   0x10004f8d      e823e0ffff     call fcn.10002fb5
│   ││╎││   0x10004f92      59             pop ecx
│   ││╎││   ; CODE XREFS from fcn.10004f21 @ 0x10004f77(x), 0x10004f82(x), 0x10004f8a(x)
│   └└─└──> 0x10004f93      a188e80010     mov eax, dword [0x1000e888] ; [0x1000e888:4]=0x1000e460
│     ╎ │   0x10004f98      894768         mov dword [edi + 0x68], eax
│     ╎ │   0x10004f9b      8b3588e80010   mov esi, dword [0x1000e888] ; [0x1000e888:4]=0x1000e460
│     ╎ │   0x10004fa1      8975e4         mov dword [var_1ch], esi
│     ╎ │   0x10004fa4      56             push esi
│     ╎ │   0x10004fa5      ff1558b00010   call dword [sym.imp.KERNEL32.dll_InterlockedIncrement] ; 0x1000b058 ; "H\xcc"
│     ╎ │   ; CODE XREF from fcn.10004f21 @ 0x10004f73(x)
│     ╎ └─> 0x10004fab      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294
│     ╎     0x10004fb2      e805000000     call fcn.10004fbc
└     └───< 0x10004fb7      eb8e           jmp 0x10004f47
=== FUNCTION 0x10005703 fcn.10005703 ===
            ; CALL XREF from fcn.10001d62 @ 0x10001d77(x)
┌ 391: fcn.10005703 (int16_t arg_8h, int32_t arg_ch);
│ `- args(sp[0x4..0x8]) vars(3:sp[0x8..0x14])
│           0x10005703      8bff           mov edi, edi
│           0x10005705      55             push ebp
│           0x10005706      8bec           mov ebp, esp
│           0x10005708      83ec10         sub esp, 0x10
│           0x1000570b      a100e00010     mov eax, dword [section..data] ; [0x1000e000:4]=0xbb40e64e ; "N\xe6@\xbb\xb1\x19\xbfD\x01"
│           0x10005710      33c5           xor eax, ebp
│           0x10005712      8945fc         mov dword [var_4h], eax
│           0x10005715      53             push ebx
│           0x10005716      56             push esi
│           0x10005717      8b750c         mov esi, dword [arg_ch]
│           0x1000571a      f6460c40       test byte [esi + 0xc], 0x40
│           0x1000571e      57             push edi
│       ┌─< 0x1000571f      0f8536010000   jne 0x1000585b
│       │   0x10005725      56             push esi
│       │   0x10005726      e89ef5ffff     call fcn.10004cc9
│       │   0x1000572b      59             pop ecx
│       │   0x1000572c      bb88e10010     mov ebx, 0x1000e188
│       │   0x10005731      83f8ff         cmp eax, 0xffffffff
│      ┌──< 0x10005734      742e           je 0x10005764
│      ││   0x10005736      56             push esi
│      ││   0x10005737      e88df5ffff     call fcn.10004cc9
│      ││   0x1000573c      59             pop ecx
│      ││   0x1000573d      83f8fe         cmp eax, 0xfffffffe
│     ┌───< 0x10005740      7422           je 0x10005764
│     │││   0x10005742      56             push esi
│     │││   0x10005743      e881f5ffff     call fcn.10004cc9
│     │││   0x10005748      c1f805         sar eax, 5
│     │││   0x1000574b      56             push esi
│     │││   0x1000574c      8d3c85c009..   lea edi, [eax*4 + 0x100109c0]
│     │││   0x10005753      e871f5ffff     call fcn.10004cc9
│     │││   0x10005758      83e01f         and eax, 0x1f               ; 31
│     │││   0x1000575b      59             pop ecx
│     │││   0x1000575c      c1e006         shl eax, 6
│     │││   0x1000575f      0307           add eax, dword [edi]
│     │││   0x10005761      59             pop ecx
│    ┌────< 0x10005762      eb02           jmp 0x10005766
│    ││││   ; CODE XREFS from fcn.10005703 @ 0x10005734(x), 0x10005740(x)
│    │└└──> 0x10005764      8bc3           mov eax, ebx
│    │  │   ; CODE XREF from fcn.10005703 @ 0x10005762(x)
│    └────> 0x10005766      8a4024         mov al, byte [eax + 0x24]
│       │   0x10005769      247f           and al, 0x7f                ; 127
│       │   0x1000576b      3c02           cmp al, 2                   ; 2
│      ┌──< 0x1000576d      0f84e8000000   je 0x1000585b
│      ││   0x10005773      56             push esi
│      ││   0x10005774      e850f5ffff     call fcn.10004cc9
│      ││   0x10005779      59             pop ecx
│      ││   0x1000577a      83f8ff         cmp eax, 0xffffffff
│     ┌───< 0x1000577d      742e           je 0x100057ad
│     │││   0x1000577f      56             push esi
│     │││   0x10005780      e844f5ffff     call fcn.10004cc9
│     │││   0x10005785      59             pop ecx
│     │││   0x10005786      83f8fe         cmp eax, 0xfffffffe
│    ┌────< 0x10005789      7422           je 0x100057ad
│    ││││   0x1000578b      56             push esi
│    ││││   0x1000578c      e838f5ffff     call fcn.10004cc9
│    ││││   0x10005791      c1f805         sar eax, 5
│    ││││   0x10005794      56             push esi
│    ││││   0x10005795      8d3c85c009..   lea edi, [eax*4 + 0x100109c0]
│    ││││   0x1000579c      e828f5ffff     call fcn.10004cc9
│    ││││   0x100057a1      83e01f         and eax, 0x1f               ; 31
│    ││││   0x100057a4      59             pop ecx
│    ││││   0x100057a5      c1e006         shl eax, 6
│    ││││   0x100057a8      0307           add eax, dword [edi]
│    ││││   0x100057aa      59             pop ecx
│   ┌─────< 0x100057ab      eb02           jmp 0x100057af
│   │││││   ; CODE XREFS from fcn.10005703 @ 0x1000577d(x), 0x10005789(x)
│   │└└───> 0x100057ad      8bc3           mov eax, ebx
│   │  ││   ; CODE XREF from fcn.10005703 @ 0x100057ab(x)
│   └─────> 0x100057af      8a4024         mov al, byte [eax + 0x24]
│      ││   0x100057b2      247f           and al, 0x7f                ; 127
│      ││   0x100057b4      3c01           cmp al, 1                   ; 1
│     ┌───< 0x100057b6      0f849f000000   je 0x1000585b
│     │││   0x100057bc      56             push esi
│     │││   0x100057bd      e807f5ffff     call fcn.10004cc9
│     │││   0x100057c2      59             pop ecx
│     │││   0x100057c3      83f8ff         cmp eax, 0xffffffff
│    ┌────< 0x100057c6      742e           je 0x100057f6
│    ││││   0x100057c8      56             push esi
│    ││││   0x100057c9      e8fbf4ffff     call fcn.10004cc9
│    ││││   0x100057ce      59             pop ecx
│    ││││   0x100057cf      83f8fe         cmp eax, 0xfffffffe
│   ┌─────< 0x100057d2      7422           je 0x100057f6
│   │││││   0x100057d4      56             push esi
│   │││││   0x100057d5      e8eff4ffff     call fcn.10004cc9
│   │││││   0x100057da      c1f805         sar eax, 5
│   │││││   0x100057dd      56             push esi
│   │││││   0x100057de      8d3c85c009..   lea edi, [eax*4 + 0x100109c0]
│   │││││   0x100057e5      e8dff4ffff     call fcn.10004cc9
│   │││││   0x100057ea      83e01f         and eax, 0x1f               ; 31
│   │││││   0x100057ed      59             pop ecx
│   │││││   0x100057ee      c1e006         shl eax, 6
│   │││││   0x100057f1      0307           add eax, dword [edi]
│   │││││   0x100057f3      59             pop ecx
│  ┌──────< 0x100057f4      eb02           jmp 0x100057f8
│  ││││││   ; CODE XREFS from fcn.10005703 @ 0x100057c6(x), 0x100057d2(x)
│  │└└────> 0x100057f6      8bc3           mov eax, ebx
│  │  │││   ; CODE XREF from fcn.10005703 @ 0x100057f4(x)
│  └──────> 0x100057f8      f6400480       test byte [eax + 4], 0x80
│    ┌────< 0x100057fc      745d           je 0x1000585b
│    ││││   0x100057fe      ff7508         push dword [arg_8h]         ; int32_t arg_14h
│    ││││   0x10005801      8d45f4         lea eax, [var_ch]
│    ││││   0x10005804      6a05           push 5                      ; 5 ; int32_t arg_10h
│    ││││   0x10005806      50             push eax                    ; int32_t arg_ch
│    ││││   0x10005807      8d45f0         lea eax, [var_10h]
│    ││││   0x1000580a      50             push eax                    ; int32_t arg_8h
│    ││││   0x1000580b      e880350000     call fcn.10008d90
│    ││││   0x10005810      83c410         add esp, 0x10
│    ││││   0x10005813      85c0           test eax, eax
│   ┌─────< 0x10005815      7407           je 0x1000581e
│   │││││   ; CODE XREF from fcn.10005703 @ 0x1000584d(x)
│  ┌──────> 0x10005817      b8ffff0000     mov eax, 0xffff
│ ┌───────< 0x1000581c      eb5d           jmp 0x1000587b
│ │╎│││││   ; CODE XREF from fcn.10005703 @ 0x10005815(x)
│ │╎└─────> 0x1000581e      33ff           xor edi, edi
│ │╎ ││││   0x10005820      397df0         cmp dword [var_10h], edi
│ │╎┌─────< 0x10005823      7e30           jle 0x10005855
│ │╎│││││   ; CODE XREF from fcn.10005703 @ 0x10005853(x)
│ ────────> 0x10005825      ff4e04         dec dword [esi + 4]
│ ────────< 0x10005828      7812           js 0x1000583c
│ │╎│││││   0x1000582a      8b06           mov eax, dword [esi]
│ │╎│││││   0x1000582c      8a4c3df4       mov cl, byte [ebp + edi - 0xc]
│ │╎│││││   0x10005830      8808           mov byte [eax], cl
│ │╎│││││   0x10005832      8b0e           mov ecx, dword [esi]
│ │╎│││││   0x10005834      0fb601         movzx eax, byte [ecx]
│ │╎│││││   0x10005837      41             inc ecx
│ │╎│││││   0x10005838      890e           mov dword [esi], ecx
│ ────────< 0x1000583a      eb0e           jmp 0x1000584a
│ │╎│││││   ; CODE XREF from fcn.10005703 @ 0x10005828(x)
│ ────────> 0x1000583c      0fbe443df4     movsx eax, byte [ebp + edi - 0xc]
│ │╎│││││   0x10005841      56             push esi
│ │╎│││││   0x10005842      50             push eax
│ │╎│││││   0x10005843      e82fc3ffff     call fcn.10001b77
│ │╎│││││   0x10005848      59             pop ecx
│ │╎│││││   0x10005849      59             pop ecx
│ │╎│││││   ; CODE XREF from fcn.10005703 @ 0x1000583a(x)
│ ────────> 0x1000584a      83f8ff         cmp eax, 0xffffffff
│ │└──────< 0x1000584d      74c8           je 0x10005817
│ │ │││││   0x1000584f      47             inc edi
│ │ │││││   0x10005850      3b7df0         cmp edi, dword [var_10h]
│ ────────< 0x10005853      7cd0           jl 0x10005825
│ │ │││││   ; CODE XREF from fcn.10005703 @ 0x10005823(x)
│ │ └─────> 0x10005855      668b4508       mov ax, word [arg_8h]
│ │ ┌─────< 0x10005859      eb20           jmp 0x1000587b
│ │ │││││   ; CODE XREFS from fcn.10005703 @ 0x1000571f(x), 0x1000576d(x), 0x100057b6(x), 0x100057fc(x)
│ │ │└└└└─> 0x1000585b      834604fe       add dword [esi + 4], 0xfffffffe
│ │ │   ┌─< 0x1000585f      780d           js 0x1000586e
│ │ │   │   0x10005861      8b0e           mov ecx, dword [esi]
│ │ │   │   0x10005863      8b4508         mov eax, dword [arg_8h]
│ │ │   │   0x10005866      668901         mov word [ecx], ax
│ │ │   │   0x10005869      830602         add dword [esi], 2
│ │ │  ┌──< 0x1000586c      eb0d           jmp 0x1000587b
│ │ │  ││   ; CODE XREF from fcn.10005703 @ 0x1000585f(x)
│ │ │  │└─> 0x1000586e      0fb74508       movzx eax, word [arg_8h]
│ │ │  │    0x10005872      56             push esi                    ; int32_t arg_ch
│ │ │  │    0x10005873      50             push eax                    ; int32_t arg_8h
│ │ │  │    0x10005874      e837320000     call fcn.10008ab0
│ │ │  │    0x10005879      59             pop ecx
│ │ │  │    0x1000587a      59             pop ecx
│ │ │  │    ; CODE XREFS from fcn.10005703 @ 0x1000581c(x), 0x10005859(x), 0x1000586c(x)
│ └─└──└──> 0x1000587b      8b4dfc         mov ecx, dword [var_4h]
│           0x1000587e      5f             pop edi
│           0x1000587f      5e             pop esi
│           0x10005880      33cd           xor ecx, ebp
│           0x10005882      5b             pop ebx
│           0x10005883      e88cbaffff     call fcn.10001314
│           0x10005888      c9             leave
└           0x10005889      c3             ret
=== FUNCTION 0x10001d62 fcn.10001d62 ===
            ; CALL XREF from fcn.10001d91 @ 0x10001da4(x)
            ; CALL XREFS from fcn.10001db8 @ 0x10001ddf(x), 0x10001dfa(x)
            ; CALL XREFS from fcn.10001db8 @ +0x3b9(x), +0xaf8(x)
┌ 47: fcn.10001d62 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10001d62      8bff           mov edi, edi
│           0x10001d64      55             push ebp
│           0x10001d65      8bec           mov ebp, esp
│           0x10001d67      f6400c40       test byte [eax + 0xc], 0x40
│       ┌─< 0x10001d6b      7406           je 0x10001d73
│       │   0x10001d6d      83780800       cmp dword [eax + 8], 0
│      ┌──< 0x10001d71      741a           je 0x10001d8d
│      ││   ; CODE XREF from fcn.10001d62 @ 0x10001d6b(x)
│      │└─> 0x10001d73      50             push eax
│      │    0x10001d74      ff7508         push dword [arg_8h]
│      │    0x10001d77      e887390000     call fcn.10005703
│      │    0x10001d7c      59             pop ecx
│      │    0x10001d7d      59             pop ecx
│      │    0x10001d7e      b9ffff0000     mov ecx, 0xffff
│      │    0x10001d83      663bc1         cmp ax, cx
│      │┌─< 0x10001d86      7505           jne 0x10001d8d
│      ││   0x10001d88      830eff         or dword [esi], 0xffffffff  ; [0xffffffff:4]=-1 ; -1
│      ││   0x10001d8b      5d             pop ebp
│      ││   0x10001d8c      c3             ret
│      ││   ; CODE XREFS from fcn.10001d62 @ 0x10001d71(x), 0x10001d86(x)
│      └└─> 0x10001d8d      ff06           inc dword [esi]
│           0x10001d8f      5d             pop ebp
└           0x10001d90      c3             ret
=== FUNCTION 0x10001cdb fcn.10001cdb ===
            ; XREFS: CALL 0x10001e6c  CALL 0x10004fd4  CALL 0x1000598f  
            ; XREFS: CALL 0x10005a9a  CALL 0x10007453  CALL 0x100083d0  
            ; XREFS: CALL 0x100085cf  CALL 0x10008c82  CALL 0x10008dc6  
            ; XREFS: CALL 0x10009e11  
┌ 135: fcn.10001cdb (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10001cdb      8bff           mov edi, edi
│           0x10001cdd      55             push ebp
│           0x10001cde      8bec           mov ebp, esp
│           0x10001ce0      8b4508         mov eax, dword [arg_8h]
│           0x10001ce3      56             push esi
│           0x10001ce4      8bf1           mov esi, ecx
│           0x10001ce6      c6460c00       mov byte [esi + 0xc], 0
│           0x10001cea      85c0           test eax, eax
│       ┌─< 0x10001cec      7563           jne 0x10001d51
│       │   0x10001cee      e87e0f0000     call fcn.10002c71
│       │   0x10001cf3      894608         mov dword [esi + 8], eax
│       │   0x10001cf6      8b486c         mov ecx, dword [eax + 0x6c]
│       │   0x10001cf9      890e           mov dword [esi], ecx
│       │   0x10001cfb      8b4868         mov ecx, dword [eax + 0x68]
│       │   0x10001cfe      894e04         mov dword [esi + 4], ecx
│       │   0x10001d01      8b0e           mov ecx, dword [esi]
│       │   0x10001d03      3b0d68ea0010   cmp ecx, dword [0x1000ea68] ; [0x1000ea68:4]=0x1000e990
│      ┌──< 0x10001d09      7412           je 0x10001d1d
│      ││   0x10001d0b      8b0d84e90010   mov ecx, dword [0x1000e984] ; [0x1000e984:4]=0xfffffffe
│      ││   0x10001d11      854870         test dword [eax + 0x70], ecx
│     ┌───< 0x10001d14      7507           jne 0x10001d1d
│     │││   0x10001d16      e872390000     call fcn.1000568d
│     │││   0x10001d1b      8906           mov dword [esi], eax
│     │││   ; CODE XREFS from fcn.10001cdb @ 0x10001d09(x), 0x10001d14(x)
│     └└──> 0x10001d1d      8b4604         mov eax, dword [esi + 4]
│       │   0x10001d20      3b0588e80010   cmp eax, dword [0x1000e888] ; [0x1000e888:4]=0x1000e460
│      ┌──< 0x10001d26      7416           je 0x10001d3e
│      ││   0x10001d28      8b4608         mov eax, dword [esi + 8]
│      ││   0x10001d2b      8b0d84e90010   mov ecx, dword [0x1000e984] ; [0x1000e984:4]=0xfffffffe
│      ││   0x10001d31      854870         test dword [eax + 0x70], ecx
│     ┌───< 0x10001d34      7508           jne 0x10001d3e
│     │││   0x10001d36      e8e6310000     call fcn.10004f21
│     │││   0x10001d3b      894604         mov dword [esi + 4], eax
│     │││   ; CODE XREFS from fcn.10001cdb @ 0x10001d26(x), 0x10001d34(x)
│     └└──> 0x10001d3e      8b4608         mov eax, dword [esi + 8]
│       │   0x10001d41      f6407002       test byte [eax + 0x70], 2
│      ┌──< 0x10001d45      7514           jne 0x10001d5b
│      ││   0x10001d47      83487002       or dword [eax + 0x70], 2
│      ││   0x10001d4b      c6460c01       mov byte [esi + 0xc], 1
│     ┌───< 0x10001d4f      eb0a           jmp 0x10001d5b
│     │││   ; CODE XREF from fcn.10001cdb @ 0x10001cec(x)
│     ││└─> 0x10001d51      8b08           mov ecx, dword [eax]
│     ││    0x10001d53      890e           mov dword [esi], ecx
│     ││    0x10001d55      8b4004         mov eax, dword [eax + 4]
│     ││    0x10001d58      894604         mov dword [esi + 4], eax
│     ││    ; CODE XREFS from fcn.10001cdb @ 0x10001d45(x), 0x10001d4f(x)
│     └└──> 0x10001d5b      8bc6           mov eax, esi
│           0x10001d5d      5e             pop esi
│           0x10001d5e      5d             pop ebp
└           0x10001d5f      c20400         ret 4
=== FUNCTION 0x10005a8c fcn.10005a8c ===
            ; CALL XREF from fcn.10001db8 @ +0x4da(x)
            ; CALL XREF from fcn.1000595b @ 0x100059c3(x)
            ; CALL XREF from fcn.10005ac4 @ 0x10005ace(x)
            ; CALL XREF from fcn.10009e02 @ 0x10009e46(x)
┌ 56: fcn.10005a8c (int8_t arg_8h, int32_t arg_ch);
│ `- args(sp[0x4..0x8]) vars(3:sp[0x8..0x14])
│           0x10005a8c      8bff           mov edi, edi
│           0x10005a8e      55             push ebp
│           0x10005a8f      8bec           mov ebp, esp
│           0x10005a91      83ec10         sub esp, 0x10
│           0x10005a94      ff750c         push dword [arg_ch]
│           0x10005a97      8d4df0         lea ecx, [var_10h]
│           0x10005a9a      e83cc2ffff     call fcn.10001cdb
│           0x10005a9f      0fb64508       movzx eax, byte [arg_8h]
│           0x10005aa3      8b4df0         mov ecx, dword [var_10h]
│           0x10005aa6      8b89c8000000   mov ecx, dword [ecx + 0xc8]
│           0x10005aac      0fb70441       movzx eax, word [ecx + eax*2]
│           0x10005ab0      2500800000     and eax, 0x8000
│           0x10005ab5      807dfc00       cmp byte [var_4h], 0
│       ┌─< 0x10005ab9      7407           je 0x10005ac2
│       │   0x10005abb      8b4df8         mov ecx, dword [var_8h]
│       │   0x10005abe      836170fd       and dword [ecx + 0x70], 0xfffffffd ; [0xfffffffd:4]=-1 ; 4294967293
│       │   ; CODE XREF from fcn.10005a8c @ 0x10005ab9(x)
│       └─> 0x10005ac2      c9             leave
└           0x10005ac3      c3             ret
=== FUNCTION 0x1000595b fcn.1000595b ===
            ; CALL XREFS from fcn.10001db8 @ +0x56e(x), +0xad4(x)
            ; CALL XREF from fcn.10005a72 @ 0x10005a82(x)
┌ 279: fcn.1000595b (uint32_t cbMultiByte, int32_t arg_ch, signed int arg_10h, int32_t arg_14h);
│ `- args(sp[0x4..0x10]) vars(3:sp[0x8..0x14])
│           0x1000595b      8bff           mov edi, edi
│           0x1000595d      55             push ebp
│           0x1000595e      8bec           mov ebp, esp
│           0x10005960      83ec10         sub esp, 0x10
│           0x10005963      53             push ebx
│           0x10005964      56             push esi
│           0x10005965      8b750c         mov esi, dword [arg_ch]
│           0x10005968      33db           xor ebx, ebx
│           0x1000596a      3bf3           cmp esi, ebx
│       ┌─< 0x1000596c      7415           je 0x10005983
│       │   0x1000596e      395d10         cmp dword [arg_10h], ebx
│      ┌──< 0x10005971      7410           je 0x10005983
│      ││   0x10005973      381e           cmp byte [esi], bl
│     ┌───< 0x10005975      7512           jne 0x10005989
│     │││   0x10005977      8b4508         mov eax, dword [cbMultiByte]
│     │││   0x1000597a      3bc3           cmp eax, ebx
│    ┌────< 0x1000597c      7405           je 0x10005983
│    ││││   0x1000597e      33c9           xor ecx, ecx
│    ││││   0x10005980      668908         mov word [eax], cx
│    ││││   ; CODE XREFS from fcn.1000595b @ 0x1000596c(x), 0x10005971(x), 0x1000597c(x)
│    └─└└─> 0x10005983      33c0           xor eax, eax
│     │     ; CODE XREFS from fcn.1000595b @ 0x100059b9(x), 0x10005a1a(x), 0x10005a27(x), 0x10005a46(x)
│   ┌┌─┌┌─> 0x10005985      5e             pop esi
│   ╎╎│╎╎   0x10005986      5b             pop ebx
│   ╎╎│╎╎   0x10005987      c9             leave
│   ╎╎│╎╎   0x10005988      c3             ret
│   ╎╎│╎╎   ; CODE XREF from fcn.1000595b @ 0x10005975(x)
│   ╎╎└───> 0x10005989      ff7514         push dword [arg_14h]
│   ╎╎ ╎╎   0x1000598c      8d4df0         lea ecx, [var_10h]
│   ╎╎ ╎╎   0x1000598f      e847c3ffff     call fcn.10001cdb
│   ╎╎ ╎╎   0x10005994      8b45f0         mov eax, dword [var_10h]
│   ╎╎ ╎╎   0x10005997      395814         cmp dword [eax + 0x14], ebx
│   ╎╎┌───< 0x1000599a      751f           jne 0x100059bb
│   ╎╎│╎╎   0x1000599c      8b4508         mov eax, dword [cbMultiByte]
│   ╎╎│╎╎   0x1000599f      3bc3           cmp eax, ebx
│  ┌──────< 0x100059a1      7407           je 0x100059aa
│  │╎╎│╎╎   0x100059a3      660fb60e       movzx cx, byte [esi]
│  │╎╎│╎╎   0x100059a7      668908         mov word [eax], cx
│  │╎╎│╎╎   ; CODE XREFS from fcn.1000595b @ 0x100059a1(x), 0x10005a6a(x)
│ ┌└──────> 0x100059aa      385dfc         cmp byte [var_4h], bl
│ ╎┌──────< 0x100059ad      7407           je 0x100059b6
│ ╎│╎╎│╎╎   0x100059af      8b45f8         mov eax, dword [var_8h]
│ ╎│╎╎│╎╎   0x100059b2      836070fd       and dword [eax + 0x70], 0xfffffffd ; [0xfffffffd:4]=-1 ; 4294967293
│ ╎│╎╎│╎╎   ; CODE XREF from fcn.1000595b @ 0x100059ad(x)
│ ╎└──────> 0x100059b6      33c0           xor eax, eax
│ ╎ ╎╎│╎╎   0x100059b8      40             inc eax
│ ╎ └─────< 0x100059b9      ebca           jmp 0x10005985
│ ╎  ╎│╎╎   ; CODE XREF from fcn.1000595b @ 0x1000599a(x)
│ ╎  ╎└───> 0x100059bb      8d45f0         lea eax, [var_10h]
│ ╎  ╎ ╎╎   0x100059be      50             push eax
│ ╎  ╎ ╎╎   0x100059bf      0fb606         movzx eax, byte [esi]
│ ╎  ╎ ╎╎   0x100059c2      50             push eax
│ ╎  ╎ ╎╎   0x100059c3      e8c4000000     call fcn.10005a8c
│ ╎  ╎ ╎╎   0x100059c8      59             pop ecx
│ ╎  ╎ ╎╎   0x100059c9      59             pop ecx
│ ╎  ╎ ╎╎   0x100059ca      85c0           test eax, eax
│ ╎  ╎┌───< 0x100059cc      747d           je 0x10005a4b
│ ╎  ╎│╎╎   0x100059ce      8b45f0         mov eax, dword [var_10h]
│ ╎  ╎│╎╎   0x100059d1      8b88ac000000   mov ecx, dword [eax + 0xac]
│ ╎  ╎│╎╎   0x100059d7      83f901         cmp ecx, 1                  ; 1
│ ╎ ┌─────< 0x100059da      7e25           jle 0x10005a01
│ ╎ │╎│╎╎   0x100059dc      394d10         cmp dword [arg_10h], ecx
│ ╎┌──────< 0x100059df      7c20           jl 0x10005a01
│ ╎││╎│╎╎   0x100059e1      33d2           xor edx, edx
│ ╎││╎│╎╎   0x100059e3      395d08         cmp dword [cbMultiByte], ebx
│ ╎││╎│╎╎   0x100059e6      0f95c2         setne dl
│ ╎││╎│╎╎   0x100059e9      52             push edx                    ; LPWSTR lpWideCharStr
│ ╎││╎│╎╎   0x100059ea      ff7508         push dword [cbMultiByte]    ; int cbMultiByte
│ ╎││╎│╎╎   0x100059ed      51             push ecx                    ; LPCCH lpMultiByteStr
│ ╎││╎│╎╎   0x100059ee      56             push esi                    ; DWORD dwFlags
│ ╎││╎│╎╎   0x100059ef      6a09           push 9                      ; 9 ; UINT CodePage
│ ╎││╎│╎╎   0x100059f1      ff7004         push dword [eax + 4]
│ ╎││╎│╎╎   0x100059f4      ff15dcb00010   call dword [sym.imp.KERNEL32.dll_MultiByteToWideChar] ; 0x1000b0dc ; int MultiByteToWideChar(UINT CodePage, DWORD dwFlags, LPCCH lpMultiByteStr, int cbMultiByte, LPWSTR lpWideCharStr, int cchWideChar)
│ ╎││╎│╎╎   0x100059fa      85c0           test eax, eax
│ ╎││╎│╎╎   0x100059fc      8b45f0         mov eax, dword [var_10h]
│ ────────< 0x100059ff      7510           jne 0x10005a11
│ ╎││╎│╎╎   ; CODE XREFS from fcn.1000595b @ 0x100059da(x), 0x100059df(x)
│ ╎└└─────> 0x10005a01      8b4d10         mov ecx, dword [arg_10h]
│ ╎  ╎│╎╎   0x10005a04      3b88ac000000   cmp ecx, dword [eax + 0xac]
│ ╎ ┌─────< 0x10005a0a      7220           jb 0x10005a2c
│ ╎ │╎│╎╎   0x10005a0c      385e01         cmp byte [esi + 1], bl
│ ╎┌──────< 0x10005a0f      741b           je 0x10005a2c
│ ╎││╎│╎╎   ; CODE XREF from fcn.1000595b @ 0x100059ff(x)
│ ────────> 0x10005a11      8b80ac000000   mov eax, dword [eax + 0xac]
│ ╎││╎│╎╎   0x10005a17      385dfc         cmp byte [var_4h], bl
│ ╎││└────< 0x10005a1a      0f8465ffffff   je 0x10005985
│ ╎││ │╎╎   0x10005a20      8b4df8         mov ecx, dword [var_8h]
│ ╎││ │╎╎   0x10005a23      836170fd       and dword [ecx + 0x70], 0xfffffffd ; [0xfffffffd:4]=-1 ; 4294967293
│ ╎││ │└──< 0x10005a27      e959ffffff     jmp 0x10005985
│ ╎││ │ ╎   ; CODE XREFS from fcn.1000595b @ 0x10005a0a(x), 0x10005a0f(x), 0x10005a70(x)
│ ╎└└──┌──> 0x10005a2c      e8fdc0ffff     call fcn.10001b2e
│ ╎   │╎╎   0x10005a31      c7002a000000   mov dword [eax], 0x2a       ; '*'
│ ╎   │╎╎                                                              ; [0x2a:4]=-1 ; 42
│ ╎   │╎╎   0x10005a37      385dfc         cmp byte [var_4h], bl
│ ╎  ┌────< 0x10005a3a      7407           je 0x10005a43
│ ╎  ││╎╎   0x10005a3c      8b45f8         mov eax, dword [var_8h]
│ ╎  ││╎╎   0x10005a3f      836070fd       and dword [eax + 0x70], 0xfffffffd ; [0xfffffffd:4]=-1 ; 4294967293
│ ╎  ││╎╎   ; CODE XREF from fcn.1000595b @ 0x10005a3a(x)
│ ╎  └────> 0x10005a43      83c8ff         or eax, 0xffffffff          ; -1
│ ╎   │╎└─< 0x10005a46      e93affffff     jmp 0x10005985
│ ╎   │╎    ; CODE XREF from fcn.1000595b @ 0x100059cc(x)
│ ╎   └───> 0x10005a4b      33c0           xor eax, eax
│ ╎    ╎    0x10005a4d      395d08         cmp dword [cbMultiByte], ebx
│ ╎    ╎    0x10005a50      0f95c0         setne al
│ ╎    ╎    0x10005a53      50             push eax                    ; LPWSTR lpWideCharStr
│ ╎    ╎    0x10005a54      ff7508         push dword [cbMultiByte]    ; int cbMultiByte
│ ╎    ╎    0x10005a57      8b45f0         mov eax, dword [var_10h]
│ ╎    ╎    0x10005a5a      6a01           push 1                      ; 1 ; LPCCH lpMultiByteStr
│ ╎    ╎    0x10005a5c      56             push esi                    ; DWORD dwFlags
│ ╎    ╎    0x10005a5d      6a09           push 9                      ; 9 ; UINT CodePage
│ ╎    ╎    0x10005a5f      ff7004         push dword [eax + 4]
│ ╎    ╎    0x10005a62      ff15dcb00010   call dword [sym.imp.KERNEL32.dll_MultiByteToWideChar] ; 0x1000b0dc ; int MultiByteToWideChar(UINT CodePage, DWORD dwFlags, LPCCH lpMultiByteStr, int cbMultiByte, LPWSTR lpWideCharStr, int cchWideChar)
│ ╎    ╎    0x10005a68      85c0           test eax, eax
│ └───────< 0x10005a6a      0f853affffff   jne 0x100059aa
└      └──< 0x10005a70      ebba           jmp 0x10005a2c
=== FUNCTION 0x100058d0 fcn.100058d0 ===
            ; XREFS: CALL 0x100023ad  CALL 0x10003701  CALL 0x10003732  
            ; XREFS: CALL 0x10006d0e  CALL 0x10006d1b  CALL 0x10006dd0  
            ; XREFS: CALL 0x10009c82  
┌ 139: fcn.100058d0 (int32_t arg_4h);
│ `- args(sp[0x4..0x4])
│           0x100058d0      8b4c2404       mov ecx, dword [arg_4h]
│           0x100058d4      f7c103000000   test ecx, 3                 ; 3
│       ┌─< 0x100058da      7424           je 0x10005900
│       │   ; CODE XREF from fcn.100058d0 @ 0x100058eb(x)
│      ┌──> 0x100058dc      8a01           mov al, byte [ecx]
│      ╎│   0x100058de      83c101         add ecx, 1
│      ╎│   0x100058e1      84c0           test al, al
│     ┌───< 0x100058e3      744e           je 0x10005933
│     │╎│   0x100058e5      f7c103000000   test ecx, 3                 ; 3
│     │└──< 0x100058eb      75ef           jne 0x100058dc
│     │ │   0x100058ed      0500000000     add eax, 0
│     │ │   0x100058f2      8da4240000..   lea esp, [esp]
│     │ │   0x100058f9      8da4240000..   lea esp, [esp]
│     │ │   ; CODE XREFS from fcn.100058d0 @ 0x100058da(x), 0x10005916(x), 0x10005931(x)
│    ┌─┌└─> 0x10005900      8b01           mov eax, dword [ecx]
│    ╎│╎    0x10005902      bafffefe7e     mov edx, 0x7efefeff
│    ╎│╎    0x10005907      03d0           add edx, eax
│    ╎│╎    0x10005909      83f0ff         xor eax, 0xffffffff         ; -1
│    ╎│╎    0x1000590c      33c2           xor eax, edx
│    ╎│╎    0x1000590e      83c104         add ecx, 4
│    ╎│╎    0x10005911      a900010181     test eax, 0x81010100
│    └────< 0x10005916      74e8           je 0x10005900
│     │╎    0x10005918      8b41fc         mov eax, dword [ecx - 4]
│     │╎    0x1000591b      84c0           test al, al
│     │╎┌─< 0x1000591d      7432           je 0x10005951
│     │╎│   0x1000591f      84e4           test ah, ah
│    ┌────< 0x10005921      7424           je 0x10005947
│    ││╎│   0x10005923      a90000ff00     test eax, 0xff0000
│   ┌─────< 0x10005928      7413           je 0x1000593d
│   │││╎│   0x1000592a      a9000000ff     test eax, 0xff000000
│  ┌──────< 0x1000592f      7402           je 0x10005933
│  ││││└──< 0x10005931      ebcd           jmp 0x10005900
│  ││││ │   ; CODE XREFS from fcn.100058d0 @ 0x100058e3(x), 0x1000592f(x)
│  └──└───> 0x10005933      8d41ff         lea eax, [ecx - 1]
│   ││  │   0x10005936      8b4c2404       mov ecx, dword [arg_4h]
│   ││  │   0x1000593a      2bc1           sub eax, ecx
│   ││  │   0x1000593c      c3             ret
│   ││  │   ; CODE XREF from fcn.100058d0 @ 0x10005928(x)
│   └─────> 0x1000593d      8d41fe         lea eax, [ecx - 2]
│    │  │   0x10005940      8b4c2404       mov ecx, dword [arg_4h]
│    │  │   0x10005944      2bc1           sub eax, ecx
│    │  │   0x10005946      c3             ret
│    │  │   ; CODE XREF from fcn.100058d0 @ 0x10005921(x)
│    └────> 0x10005947      8d41fd         lea eax, [ecx - 3]
│       │   0x1000594a      8b4c2404       mov ecx, dword [arg_4h]
│       │   0x1000594e      2bc1           sub eax, ecx
│       │   0x10005950      c3             ret
│       │   ; CODE XREF from fcn.100058d0 @ 0x1000591d(x)
│       └─> 0x10005951      8d41fc         lea eax, [ecx - 4]
│           0x10005954      8b4c2404       mov ecx, dword [arg_4h]
│           0x10005958      2bc1           sub eax, ecx
└           0x1000595a      c3             ret
=== FUNCTION 0x100058ab fcn.100058ab ===
            ; CALL XREF from fcn.10001db8 @ +0x65a(x)
┌ 22: fcn.100058ab ();
│           0x100058ab      a100e00010     mov eax, dword [section..data] ; [0x1000e000:4]=0xbb40e64e ; "N\xe6@\xbb\xb1\x19\xbfD\x01"
│           0x100058b0      83c801         or eax, 1
│           0x100058b3      33c9           xor ecx, ecx
│           0x100058b5      3905dcf30010   cmp dword [0x1000f3dc], eax ; [0x1000f3dc:4]=0
│           0x100058bb      0f94c1         sete cl
│           0x100058be      8bc1           mov eax, ecx
└           0x100058c0      c3             ret
=== FUNCTION 0x10003043 fcn.10003043 ===
            ; XREFS: CALL 0x100024b4  CALL 0x100039cd  CALL 0x10003aa7  
            ; XREFS: CALL 0x10003b0e  CALL 0x10004a77  CALL 0x10005261  
            ; XREFS: CALL 0x10005c76  
┌ 69: fcn.10003043 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10003043      8bff           mov edi, edi
│           0x10003045      55             push ebp
│           0x10003046      8bec           mov ebp, esp
│           0x10003048      56             push esi
│           0x10003049      57             push edi
│           0x1000304a      33f6           xor esi, esi
│           ; CODE XREF from fcn.10003043 @ 0x10003080(x)
│       ┌─> 0x1000304c      ff7508         push dword [arg_8h]         ; int32_t arg_8h
│       ╎   0x1000304f      e8e3370000     call fcn.10006837
│       ╎   0x10003054      8bf8           mov edi, eax
│       ╎   0x10003056      59             pop ecx
│       ╎   0x10003057      85ff           test edi, edi
│      ┌──< 0x10003059      7527           jne 0x10003082
│      │╎   0x1000305b      390550f20010   cmp dword [0x1000f250], eax ; [0x1000f250:4]=0
│     ┌───< 0x10003061      761f           jbe 0x10003082
│     ││╎   0x10003063      56             push esi                    ; DWORD dwMilliseconds
│     ││╎   0x10003064      ff1568b00010   call dword [sym.imp.KERNEL32.dll_Sleep] ; 0x1000b068 ; VOID Sleep(DWORD dwMilliseconds)
│     ││╎   0x1000306a      8d86e8030000   lea eax, [esi + 0x3e8]
│     ││╎   0x10003070      3b0550f20010   cmp eax, dword [0x1000f250] ; [0x1000f250:4]=0
│    ┌────< 0x10003076      7603           jbe 0x1000307b
│    │││╎   0x10003078      83c8ff         or eax, 0xffffffff          ; -1
│    │││╎   ; CODE XREF from fcn.10003043 @ 0x10003076(x)
│    └────> 0x1000307b      8bf0           mov esi, eax
│     ││╎   0x1000307d      83f8ff         cmp eax, 0xffffffff
│     ││└─< 0x10003080      75ca           jne 0x1000304c
│     ││    ; CODE XREFS from fcn.10003043 @ 0x10003059(x), 0x10003061(x)
│     └└──> 0x10003082      8bc7           mov eax, edi
│           0x10003084      5f             pop edi
│           0x10003085      5e             pop esi
│           0x10003086      5d             pop ebp
└           0x10003087      c3             ret
=== FUNCTION 0x10005ae0 fcn.10005ae0 ===
            ; CALL XREF from fcn.10001db8 @ +0x946(x)
┌ 149: fcn.10005ae0 (uint32_t arg_8h, uint32_t arg_ch, int32_t arg_10h, int32_t arg_14h);
│ `- args(sp[0x4..0x10])
│           0x10005ae0      56             push esi
│           0x10005ae1      8b442414       mov eax, dword [arg_14h]
│           0x10005ae5      0bc0           or eax, eax
│       ┌─< 0x10005ae7      7528           jne 0x10005b11
│       │   0x10005ae9      8b4c2410       mov ecx, dword [arg_10h]
│       │   0x10005aed      8b44240c       mov eax, dword [arg_ch]
│       │   0x10005af1      33d2           xor edx, edx
│       │   0x10005af3      f7f1           div ecx
│       │   0x10005af5      8bd8           mov ebx, eax
│       │   0x10005af7      8b442408       mov eax, dword [arg_8h]
│       │   0x10005afb      f7f1           div ecx
│       │   0x10005afd      8bf0           mov esi, eax
│       │   0x10005aff      8bc3           mov eax, ebx
│       │   0x10005b01      f7642410       mul dword [arg_10h]
│       │   0x10005b05      8bc8           mov ecx, eax
│       │   0x10005b07      8bc6           mov eax, esi
│       │   0x10005b09      f7642410       mul dword [arg_10h]
│       │   0x10005b0d      03d1           add edx, ecx
│      ┌──< 0x10005b0f      eb47           jmp 0x10005b58
│      ││   ; CODE XREF from fcn.10005ae0 @ 0x10005ae7(x)
│      │└─> 0x10005b11      8bc8           mov ecx, eax
│      │    0x10005b13      8b5c2410       mov ebx, dword [arg_10h]
│      │    0x10005b17      8b54240c       mov edx, dword [arg_ch]
│      │    0x10005b1b      8b442408       mov eax, dword [arg_8h]
│      │    ; CODE XREF from fcn.10005ae0 @ 0x10005b29(x)
│      │┌─> 0x10005b1f      d1e9           shr ecx, 1
│      │╎   0x10005b21      d1db           rcr ebx, 1
│      │╎   0x10005b23      d1ea           shr edx, 1
│      │╎   0x10005b25      d1d8           rcr eax, 1
│      │╎   0x10005b27      0bc9           or ecx, ecx
│      │└─< 0x10005b29      75f4           jne 0x10005b1f
│      │    0x10005b2b      f7f3           div ebx
│      │    0x10005b2d      8bf0           mov esi, eax
│      │    0x10005b2f      f7642414       mul dword [arg_14h]
│      │    0x10005b33      8bc8           mov ecx, eax
│      │    0x10005b35      8b442410       mov eax, dword [arg_10h]
│      │    0x10005b39      f7e6           mul esi
│      │    0x10005b3b      03d1           add edx, ecx
│      │┌─< 0x10005b3d      720e           jb 0x10005b4d
│      ││   0x10005b3f      3b54240c       cmp edx, dword [arg_ch]
│     ┌───< 0x10005b43      7708           ja 0x10005b4d
│    ┌────< 0x10005b45      720f           jb 0x10005b56
│    ││││   0x10005b47      3b442408       cmp eax, dword [arg_8h]
│   ┌─────< 0x10005b4b      7609           jbe 0x10005b56
│   │││││   ; CODE XREFS from fcn.10005ae0 @ 0x10005b3d(x), 0x10005b43(x)
│   ││└─└─> 0x10005b4d      4e             dec esi
│   ││ │    0x10005b4e      2b442410       sub eax, dword [arg_10h]
│   ││ │    0x10005b52      1b542414       sbb edx, dword [arg_14h]
│   ││ │    ; CODE XREFS from fcn.10005ae0 @ 0x10005b45(x), 0x10005b4b(x)
│   └└────> 0x10005b56      33db           xor ebx, ebx
│      │    ; CODE XREF from fcn.10005ae0 @ 0x10005b0f(x)
│      └──> 0x10005b58      2b442408       sub eax, dword [arg_8h]
│           0x10005b5c      1b54240c       sbb edx, dword [arg_ch]
│           0x10005b60      f7da           neg edx
│           0x10005b62      f7d8           neg eax
│           0x10005b64      83da00         sbb edx, 0
│           0x10005b67      8bca           mov ecx, edx
│           0x10005b69      8bd3           mov edx, ebx
│           0x10005b6b      8bd9           mov ebx, ecx
│           0x10005b6d      8bc8           mov ecx, eax
│           0x10005b6f      8bc6           mov eax, esi
│           0x10005b71      5e             pop esi
└           0x10005b72      c21000         ret 0x10
=== FUNCTION 0x10001d91 fcn.10001d91 ===
            ; CALL XREFS from fcn.10001db8 @ +0xa50(x), +0xa92(x), +0xb4c(x)
┌ 39: fcn.10001d91 (int32_t arg_8h, signed int arg_ch, int32_t arg_10h);
│ `- args(sp[0x4..0xc])
│           0x10001d91      8bff           mov edi, edi
│           0x10001d93      55             push ebp
│           0x10001d94      8bec           mov ebp, esp
│           0x10001d96      56             push esi
│           0x10001d97      8bf0           mov esi, eax
│       ┌─< 0x10001d99      eb14           jmp 0x10001daf
│       │   ; CODE XREF from fcn.10001d91 @ 0x10001db3(x)
│      ┌──> 0x10001d9b      ff7508         push dword [arg_8h]
│      ╎│   0x10001d9e      8b4510         mov eax, dword [arg_10h]
│      ╎│   0x10001da1      ff4d0c         dec dword [arg_ch]
│      ╎│   0x10001da4      e8b9ffffff     call fcn.10001d62
│      ╎│   0x10001da9      833eff         cmp dword [esi], 0xffffffff
│      ╎│   0x10001dac      59             pop ecx
│     ┌───< 0x10001dad      7406           je 0x10001db5
│     │╎│   ; CODE XREF from fcn.10001d91 @ 0x10001d99(x)
│     │╎└─> 0x10001daf      837d0c00       cmp dword [arg_ch], 0
│     │└──< 0x10001db3      7fe6           jg 0x10001d9b
│     │     ; CODE XREF from fcn.10001d91 @ 0x10001dad(x)
│     └───> 0x10001db5      5e             pop esi
│           0x10001db6      5d             pop ebp
└           0x10001db7      c3             ret
=== FUNCTION 0x10001db8 fcn.10001db8 ===
            ; CALL XREFS from fcn.10001db8 @ +0xa70(x), +0xb25(x)
┌ 82: fcn.10001db8 (signed int arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10001db8      8bff           mov edi, edi
│           0x10001dba      55             push ebp
│           0x10001dbb      8bec           mov ebp, esp
│           0x10001dbd      f6470c40       test byte [edi + 0xc], 0x40
│           0x10001dc1      53             push ebx
│           0x10001dc2      56             push esi
│           0x10001dc3      8bf0           mov esi, eax
│           0x10001dc5      8bd9           mov ebx, ecx
│       ┌─< 0x10001dc7      7437           je 0x10001e00
│       │   0x10001dc9      837f0800       cmp dword [edi + 8], 0
│      ┌──< 0x10001dcd      7531           jne 0x10001e00
│      ││   0x10001dcf      8b4508         mov eax, dword [arg_8h]
│      ││   0x10001dd2      0106           add dword [esi], eax
│     ┌───< 0x10001dd4      eb30           jmp 0x10001e06
│     │││   ; CODE XREF from fcn.10001db8 @ 0x10001e04(x)
│    ┌────> 0x10001dd6      0fb703         movzx eax, word [ebx]
│    ╎│││   0x10001dd9      ff4d08         dec dword [arg_8h]
│    ╎│││   0x10001ddc      50             push eax
│    ╎│││   0x10001ddd      8bc7           mov eax, edi
│    ╎│││   0x10001ddf      e87effffff     call fcn.10001d62
│    ╎│││   0x10001de4      43             inc ebx
│    ╎│││   0x10001de5      43             inc ebx
│    ╎│││   0x10001de6      833eff         cmp dword [esi], 0xffffffff
│    ╎│││   0x10001de9      59             pop ecx
│   ┌─────< 0x10001dea      7514           jne 0x10001e00
│   │╎│││   0x10001dec      e83dfdffff     call fcn.10001b2e
│   │╎│││   0x10001df1      83382a         cmp dword [eax], 0x2a       ; '*'
│  ┌──────< 0x10001df4      7510           jne 0x10001e06
│  ││╎│││   0x10001df6      6a3f           push 0x3f                   ; '?' ; 63
│  ││╎│││   0x10001df8      8bc7           mov eax, edi
│  ││╎│││   0x10001dfa      e863ffffff     call fcn.10001d62
│  ││╎│││   0x10001dff      59             pop ecx
│  ││╎│││   ; CODE XREFS from fcn.10001db8 @ 0x10001dc7(x), 0x10001dcd(x), 0x10001dea(x)
│  │└──└└─> 0x10001e00      837d0800       cmp dword [arg_8h], 0
│  │ └────< 0x10001e04      7fd0           jg 0x10001dd6
│  │  │     ; CODE XREFS from fcn.10001db8 @ 0x10001dd4(x), 0x10001df4(x)
│  └──└───> 0x10001e06      5e             pop esi
│           0x10001e07      5b             pop ebx
│           0x10001e08      5d             pop ebp
└           0x10001e09      c3             ret
=== FUNCTION 0x10003122 fcn.10003122 ===
            ; CALL XREF from fcn.100029aa @ 0x100029f4(x)
            ; CALL XREF from fcn.10002a25 @ 0x10002a6f(x)
            ; CALL XREF from fcn.10002b11 @ 0x10002b2e(x)
            ; CALL XREF from fcn.10002e28 @ 0x10002e3d(x)
┌ 48: fcn.10003122 (LPCWSTR lpModuleName);
│ `- args(sp[0x4..0x4])
│           0x10003122      8bff           mov edi, edi
│           0x10003124      55             push ebp
│           0x10003125      8bec           mov ebp, esp
│           0x10003127      57             push edi
│           0x10003128      bfe8030000     mov edi, 0x3e8              ; 1000
│           ; CODE XREF from fcn.10003122 @ 0x1000314d(x)
│       ┌─> 0x1000312d      57             push edi                    ; DWORD dwMilliseconds
│       ╎   0x1000312e      ff1568b00010   call dword [sym.imp.KERNEL32.dll_Sleep] ; 0x1000b068 ; VOID Sleep(DWORD dwMilliseconds)
│       ╎   0x10003134      ff7508         push dword [lpModuleName]   ; LPCWSTR lpModuleName
│       ╎   0x10003137      ff1540b00010   call dword [sym.imp.KERNEL32.dll_GetModuleHandleW] ; 0x1000b040 ; HMODULE GetModuleHandleW(LPCWSTR lpModuleName)
│       ╎   0x1000313d      81c7e8030000   add edi, 0x3e8              ; 1000
│       ╎   0x10003143      81ff60ea0000   cmp edi, 0xea60
│      ┌──< 0x10003149      7704           ja 0x1000314f
│      │╎   0x1000314b      85c0           test eax, eax
│      │└─< 0x1000314d      74de           je 0x1000312d
│      │    ; CODE XREF from fcn.10003122 @ 0x10003149(x)
│      └──> 0x1000314f      5f             pop edi
│           0x10003150      5d             pop ebp
└           0x10003151      c3             ret
=== FUNCTION 0x100029aa fcn.100029aa ===
            ; XREFS: CALL 0x10002a1e  CALL 0x10002f00  CALL 0x10002f10  
            ; XREFS: CALL 0x10002f20  CALL 0x10002f30  CALL 0x10003426  
            ; XREFS: CALL 0x10005898  CALL 0x10006ea7  CALL 0x10006eb5  
            ; XREFS: CALL 0x10006ec0  CALL 0x10006ee7  CALL 0x100070fb  
            ; XREFS: CALL 0x10009477  CALL 0x1000948c  CALL 0x100094a1  
            ; XREFS: CALL 0x100094b6  CALL 0x100094ce  
┌ 114: fcn.100029aa (FARPROC arg_8h);
│ `- args(sp[0x4..0x4])
│           0x100029aa      8bff           mov edi, edi
│           0x100029ac      55             push ebp
│           0x100029ad      8bec           mov ebp, esp
│           0x100029af      56             push esi
│           0x100029b0      ff357ce10010   push dword [0x1000e17c]
│           0x100029b6      8b3548b00010   mov esi, dword [sym.imp.KERNEL32.dll_TlsGetValue] ; [0x1000b048:4]=0xcc16 reloc.KERNEL32.dll_TlsGetValue
│           0x100029bc      ffd6           call esi
│           0x100029be      85c0           test eax, eax
│       ┌─< 0x100029c0      7421           je 0x100029e3
│       │   0x100029c2      a178e10010     mov eax, dword [0x1000e178] ; [0x1000e178:4]=-1
│       │   0x100029c7      83f8ff         cmp eax, 0xffffffff
│      ┌──< 0x100029ca      7417           je 0x100029e3
│      ││   0x100029cc      50             push eax
│      ││   0x100029cd      ff357ce10010   push dword [0x1000e17c]
│      ││   0x100029d3      ffd6           call esi
│      ││   0x100029d5      ffd0           call eax
│      ││   0x100029d7      85c0           test eax, eax
│     ┌───< 0x100029d9      7408           je 0x100029e3
│     │││   0x100029db      8b80f8010000   mov eax, dword [eax + 0x1f8]
│    ┌────< 0x100029e1      eb27           jmp 0x10002a0a
│    ││││   ; CODE XREFS from fcn.100029aa @ 0x100029c0(x), 0x100029ca(x), 0x100029d9(x)
│    │└└└─> 0x100029e3      bea8b10010     mov esi, str.KERNEL32.DLL   ; 0x1000b1a8 ; "KERNEL32.DLL"
│    │      0x100029e8      56             push esi                    ; LPCWSTR lpModuleName
│    │      0x100029e9      ff1540b00010   call dword [sym.imp.KERNEL32.dll_GetModuleHandleW] ; 0x1000b040 ; HMODULE GetModuleHandleW(LPCWSTR lpModuleName)
│    │      0x100029ef      85c0           test eax, eax
│    │  ┌─< 0x100029f1      750b           jne 0x100029fe
│    │  │   0x100029f3      56             push esi
│    │  │   0x100029f4      e829070000     call fcn.10003122
│    │  │   0x100029f9      59             pop ecx
│    │  │   0x100029fa      85c0           test eax, eax
│    │ ┌──< 0x100029fc      7418           je 0x10002a16
│    │ ││   ; CODE XREF from fcn.100029aa @ 0x100029f1(x)
│    │ │└─> 0x100029fe      6898b10010     push str.EncodePointer      ; 0x1000b198 ; "EncodePointer" ; LPCSTR lpProcName
│    │ │    0x10002a03      50             push eax                    ; HMODULE hModule
│    │ │    0x10002a04      ff1544b00010   call dword [sym.imp.KERNEL32.dll_GetProcAddress] ; 0x1000b044 ; FARPROC GetProcAddress(HMODULE hModule, LPCSTR lpProcName)
│    │ │    ; CODE XREF from fcn.100029aa @ 0x100029e1(x)
│    └────> 0x10002a0a      85c0           test eax, eax
│      │┌─< 0x10002a0c      7408           je 0x10002a16
│      ││   0x10002a0e      ff7508         push dword [arg_8h]
│      ││   0x10002a11      ffd0           call eax
│      ││   0x10002a13      894508         mov dword [arg_8h], eax
│      ││   ; CODE XREFS from fcn.100029aa @ 0x100029fc(x), 0x10002a0c(x)
│      └└─> 0x10002a16      8b4508         mov eax, dword [arg_8h]
│           0x10002a19      5e             pop esi
│           0x10002a1a      5d             pop ebp
└           0x10002a1b      c3             ret
=== FUNCTION 0x10005cf1 fcn.10005cf1 ===
            ; XREFS(21)
┌ 51: fcn.10005cf1 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10005cf1      8bff           mov edi, edi
│           0x10005cf3      55             push ebp
│           0x10005cf4      8bec           mov ebp, esp
│           0x10005cf6      8b4508         mov eax, dword [arg_8h]
│           0x10005cf9      56             push esi
│           0x10005cfa      8d34c5b0ea..   lea esi, [eax*8 + 0x1000eab0]
│           0x10005d01      833e00         cmp dword [esi], 0
│       ┌─< 0x10005d04      7513           jne 0x10005d19
│       │   0x10005d06      50             push eax                    ; int32_t arg_8h
│       │   0x10005d07      e822ffffff     call fcn.10005c2e
│       │   0x10005d0c      59             pop ecx
│       │   0x10005d0d      85c0           test eax, eax
│      ┌──< 0x10005d0f      7508           jne 0x10005d19
│      ││   0x10005d11      6a11           push 0x11                   ; 17
│      ││   0x10005d13      e83ad4ffff     call fcn.10003152
│      ││   0x10005d18      59             pop ecx
│      ││   ; CODE XREFS from fcn.10005cf1 @ 0x10005d04(x), 0x10005d0f(x)
│      └└─> 0x10005d19      ff36           push dword [esi]            ; LPCRITICAL_SECTION lpCriticalSection
│           0x10005d1b      ff15c4b00010   call dword [sym.imp.KERNEL32.dll_EnterCriticalSection] ; 0x1000b0c4 ; "Z\xce" ; VOID EnterCriticalSection(LPCRITICAL_SECTION lpCriticalSection)
│           0x10005d21      5e             pop esi
│           0x10005d22      5d             pop ebp
└           0x10005d23      c3             ret
=== FUNCTION 0x10005c2e fcn.10005c2e ===
            ; CALL XREF from fcn.10005cf1 @ 0x10005d07(x)
┌ 186: fcn.10005c2e (int32_t arg_8h);
│ `- args(sp[0x8..0x8]) vars(2:sp[0x4..0x1c])
│           0x10005c2e      6a0c           push 0xc                    ; 12
│           0x10005c30      6810c70010     push 0x1000c710
│           0x10005c35      e87ae1ffff     call fcn.10003db4
│           0x10005c3a      33ff           xor edi, edi
│           0x10005c3c      47             inc edi
│           0x10005c3d      897de4         mov dword [var_1ch], edi
│           0x10005c40      33db           xor ebx, ebx
│           0x10005c42      391d94f30010   cmp dword [0x1000f394], ebx ; [0x1000f394:4]=0
│       ┌─< 0x10005c48      7518           jne 0x10005c62
│       │   0x10005c4a      e896110000     call fcn.10006de5
│       │   0x10005c4f      6a1e           push 0x1e                   ; 30
│       │   0x10005c51      e8e40f0000     call fcn.10006c3a
│       │   0x10005c56      68ff000000     push 0xff                   ; 255 ; UINT uExitCode
│       │   0x10005c5b      e846d5ffff     call fcn.100031a6
│       │   0x10005c60      59             pop ecx
│       │   0x10005c61      59             pop ecx
│       │   ; CODE XREF from fcn.10005c2e @ 0x10005c48(x)
│       └─> 0x10005c62      8b7508         mov esi, dword [arg_8h]
│           0x10005c65      8d34f5b0ea..   lea esi, [esi*8 + 0x1000eab0]
│           0x10005c6c      391e           cmp dword [esi], ebx
│       ┌─< 0x10005c6e      7404           je 0x10005c74
│       │   0x10005c70      8bc7           mov eax, edi
│      ┌──< 0x10005c72      eb6e           jmp 0x10005ce2
│      ││   ; CODE XREF from fcn.10005c2e @ 0x10005c6e(x)
│      │└─> 0x10005c74      6a18           push 0x18                   ; 24
│      │    0x10005c76      e8c8d3ffff     call fcn.10003043
│      │    0x10005c7b      59             pop ecx
│      │    0x10005c7c      8bf8           mov edi, eax
│      │    0x10005c7e      3bfb           cmp edi, ebx
│      │┌─< 0x10005c80      750f           jne 0x10005c91
│      ││   0x10005c82      e8a7beffff     call fcn.10001b2e
│      ││   0x10005c87      c7000c000000   mov dword [eax], 0xc        ; [0xc:4]=-1 ; 12
│      ││   0x10005c8d      33c0           xor eax, eax
│     ┌───< 0x10005c8f      eb51           jmp 0x10005ce2
│     │││   ; CODE XREF from fcn.10005c2e @ 0x10005c80(x)
│     ││└─> 0x10005c91      6a0a           push 0xa                    ; 10
│     ││    0x10005c93      e859000000     call fcn.10005cf1
│     ││    0x10005c98      59             pop ecx
│     ││    0x10005c99      895dfc         mov dword [var_4h], ebx
│     ││    0x10005c9c      391e           cmp dword [esi], ebx
│     ││┌─< 0x10005c9e      752c           jne 0x10005ccc
│     │││   0x10005ca0      68a00f0000     push 0xfa0                  ; 4000 ; DWORD dwSpinCount
│     │││   0x10005ca5      57             push edi                    ; LPCRITICAL_SECTION lpCriticalSection
│     │││   0x10005ca6      e89b160000     call fcn.10007346
│     │││   0x10005cab      59             pop ecx
│     │││   0x10005cac      59             pop ecx
│     │││   0x10005cad      85c0           test eax, eax
│    ┌────< 0x10005caf      7517           jne 0x10005cc8
│    ││││   0x10005cb1      57             push edi
│    ││││   0x10005cb2      e8fed2ffff     call fcn.10002fb5
│    ││││   0x10005cb7      59             pop ecx
│    ││││   0x10005cb8      e871beffff     call fcn.10001b2e
│    ││││   0x10005cbd      c7000c000000   mov dword [eax], 0xc        ; [0xc:4]=-1 ; 12
│    ││││   0x10005cc3      895de4         mov dword [var_1ch], ebx
│   ┌─────< 0x10005cc6      eb0b           jmp 0x10005cd3
│   │││││   ; CODE XREF from fcn.10005c2e @ 0x10005caf(x)
│   │└────> 0x10005cc8      893e           mov dword [esi], edi
│   │┌────< 0x10005cca      eb07           jmp 0x10005cd3
│   │││││   ; CODE XREF from fcn.10005c2e @ 0x10005c9e(x)
│   ││││└─> 0x10005ccc      57             push edi
│   ││││    0x10005ccd      e8e3d2ffff     call fcn.10002fb5
│   ││││    0x10005cd2      59             pop ecx
│   ││││    ; CODE XREFS from fcn.10005c2e @ 0x10005cc6(x), 0x10005cca(x)
│   └└────> 0x10005cd3      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294
│     ││    0x10005cda      e809000000     call fcn.10005ce8
│     ││    0x10005cdf      8b45e4         mov eax, dword [var_1ch]
│     ││    ; CODE XREFS from fcn.10005c2e @ 0x10005c72(x), 0x10005c8f(x)
│     └└──> 0x10005ce2      e812e1ffff     call fcn.10003df9
└           0x10005ce7      c3             ret
=== FUNCTION 0x10002be6 fcn.10002be6 ===
            ; CALL XREF from fcn.10002b11 @ 0x10002ba3(x)
┌ 9: fcn.10002be6 ();
│           0x10002be6      6a0d           push 0xd                    ; 13 ; int32_t arg_8h
│           0x10002be8      e82a300000     call fcn.10005c17
│           0x10002bed      59             pop ecx
└           0x10002bee      c3             ret
=== FUNCTION 0x10005c17 fcn.10005c17 ===
            ; XREFS(22)
┌ 23: fcn.10005c17 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10005c17      8bff           mov edi, edi
│           0x10005c19      55             push ebp
│           0x10005c1a      8bec           mov ebp, esp
│           0x10005c1c      8b4508         mov eax, dword [arg_8h]
│           0x10005c1f      ff34c5b0ea..   push dword [eax*8 + 0x1000eab0] ; LPCRITICAL_SECTION lpCriticalSection
│           0x10005c26      ff15c8b00010   call dword [sym.imp.KERNEL32.dll_LeaveCriticalSection] ; 0x1000b0c8 ; "r\xce" ; VOID LeaveCriticalSection(LPCRITICAL_SECTION lpCriticalSection)
│           0x10005c2c      5d             pop ebp
└           0x10005c2d      c3             ret
=== FUNCTION 0x10005527 fcn.10005527 ===
            ; CALL XREF from fcn.10002b11 @ 0x10002bc8(x)
            ; CALL XREF from fcn.1000564f @ 0x10005661(x)
┌ 143: fcn.10005527 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10005527      8bff           mov edi, edi
│           0x10005529      55             push ebp
│           0x1000552a      8bec           mov ebp, esp
│           0x1000552c      53             push ebx
│           0x1000552d      56             push esi
│           0x1000552e      8b3558b00010   mov esi, dword [sym.imp.KERNEL32.dll_InterlockedIncrement] ; [0x1000b058:4]=0xcc48 reloc.KERNEL32.dll_InterlockedIncrement ; "H\xcc"
│           0x10005534      57             push edi
│           0x10005535      8b7d08         mov edi, dword [arg_8h]
│           0x10005538      57             push edi
│           0x10005539      ffd6           call esi
│           0x1000553b      8b87b0000000   mov eax, dword [edi + 0xb0]
│           0x10005541      85c0           test eax, eax
│       ┌─< 0x10005543      7403           je 0x10005548
│       │   0x10005545      50             push eax
│       │   0x10005546      ffd6           call esi
│       │   ; CODE XREF from fcn.10005527 @ 0x10005543(x)
│       └─> 0x10005548      8b87b8000000   mov eax, dword [edi + 0xb8]
│           0x1000554e      85c0           test eax, eax
│       ┌─< 0x10005550      7403           je 0x10005555
│       │   0x10005552      50             push eax
│       │   0x10005553      ffd6           call esi
│       │   ; CODE XREF from fcn.10005527 @ 0x10005550(x)
│       └─> 0x10005555      8b87b4000000   mov eax, dword [edi + 0xb4]
│           0x1000555b      85c0           test eax, eax
│       ┌─< 0x1000555d      7403           je 0x10005562
│       │   0x1000555f      50             push eax
│       │   0x10005560      ffd6           call esi
│       │   ; CODE XREF from fcn.10005527 @ 0x1000555d(x)
│       └─> 0x10005562      8b87c0000000   mov eax, dword [edi + 0xc0]
│           0x10005568      85c0           test eax, eax
│       ┌─< 0x1000556a      7403           je 0x1000556f
│       │   0x1000556c      50             push eax
│       │   0x1000556d      ffd6           call esi
│       │   ; CODE XREF from fcn.10005527 @ 0x1000556a(x)
│       └─> 0x1000556f      8d5f50         lea ebx, [edi + 0x50]
│           0x10005572      c745080600..   mov dword [arg_8h], 6
│           ; CODE XREF from fcn.10005527 @ 0x100055a1(x)
│       ┌─> 0x10005579      817bf888e9..   cmp dword [ebx - 8], 0x1000e988
│      ┌──< 0x10005580      7409           je 0x1000558b
│      │╎   0x10005582      8b03           mov eax, dword [ebx]
│      │╎   0x10005584      85c0           test eax, eax
│     ┌───< 0x10005586      7403           je 0x1000558b
│     ││╎   0x10005588      50             push eax
│     ││╎   0x10005589      ffd6           call esi
│     ││╎   ; CODE XREFS from fcn.10005527 @ 0x10005580(x), 0x10005586(x)
│     └└──> 0x1000558b      837bfc00       cmp dword [ebx - 4], 0
│      ┌──< 0x1000558f      740a           je 0x1000559b
│      │╎   0x10005591      8b4304         mov eax, dword [ebx + 4]
│      │╎   0x10005594      85c0           test eax, eax
│     ┌───< 0x10005596      7403           je 0x1000559b
│     ││╎   0x10005598      50             push eax
│     ││╎   0x10005599      ffd6           call esi
│     ││╎   ; CODE XREFS from fcn.10005527 @ 0x1000558f(x), 0x10005596(x)
│     └└──> 0x1000559b      83c310         add ebx, 0x10               ; 16
│       ╎   0x1000559e      ff4d08         dec dword [arg_8h]
│       └─< 0x100055a1      75d6           jne 0x10005579
│           0x100055a3      8b87d4000000   mov eax, dword [edi + 0xd4]
│           0x100055a9      05b4000000     add eax, 0xb4               ; 180
│           0x100055ae      50             push eax
│           0x100055af      ffd6           call esi
│           0x100055b1      5f             pop edi
│           0x100055b2      5e             pop esi
│           0x100055b3      5b             pop ebx
│           0x100055b4      5d             pop ebp
└           0x100055b5      c3             ret
=== FUNCTION 0x10002bef fcn.10002bef ===
            ; CALL XREF from fcn.10002b11 @ 0x10002bd5(x)
┌ 9: fcn.10002bef ();
│           0x10002bef      6a0c           push 0xc                    ; 12
│           0x10002bf1      e821300000     call fcn.10005c17
│           0x10002bf6      59             pop ecx
└           0x10002bf7      c3             ret
=== FUNCTION 0x10002da5 fcn.10002da5 ===
            ; CALL XREF from fcn.10002c8b @ 0x10002d49(x)
┌ 9: fcn.10002da5 ();
│           0x10002da5      6a0d           push 0xd                    ; 13
│           0x10002da7      e86b2e0000     call fcn.10005c17
│           0x10002dac      59             pop ecx
└           0x10002dad      c3             ret
=== FUNCTION 0x100055b6 fcn.100055b6 ===
            ; CALL XREF from fcn.10002c8b @ 0x10002d65(x)
            ; CALL XREF from fcn.1000564f @ 0x1000566c(x)
┌ 153: fcn.100055b6 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x100055b6      8bff           mov edi, edi
│           0x100055b8      55             push ebp
│           0x100055b9      8bec           mov ebp, esp
│           0x100055bb      57             push edi
│           0x100055bc      8b7d08         mov edi, dword [arg_8h]
│           0x100055bf      85ff           test edi, edi
│       ┌─< 0x100055c1      0f8483000000   je 0x1000564a
│       │   0x100055c7      53             push ebx
│       │   0x100055c8      56             push esi
│       │   0x100055c9      8b3560b00010   mov esi, dword [sym.imp.KERNEL32.dll_InterlockedDecrement] ; [0x1000b060:4]=0xcc70 reloc.KERNEL32.dll_InterlockedDecrement ; "p\xcc"
│       │   0x100055cf      57             push edi
│       │   0x100055d0      ffd6           call esi
│       │   0x100055d2      8b87b0000000   mov eax, dword [edi + 0xb0]
│       │   0x100055d8      85c0           test eax, eax
│      ┌──< 0x100055da      7403           je 0x100055df
│      ││   0x100055dc      50             push eax
│      ││   0x100055dd      ffd6           call esi
│      ││   ; CODE XREF from fcn.100055b6 @ 0x100055da(x)
│      └──> 0x100055df      8b87b8000000   mov eax, dword [edi + 0xb8]
│       │   0x100055e5      85c0           test eax, eax
│      ┌──< 0x100055e7      7403           je 0x100055ec
│      ││   0x100055e9      50             push eax
│      ││   0x100055ea      ffd6           call esi
│      ││   ; CODE XREF from fcn.100055b6 @ 0x100055e7(x)
│      └──> 0x100055ec      8b87b4000000   mov eax, dword [edi + 0xb4]
│       │   0x100055f2      85c0           test eax, eax
│      ┌──< 0x100055f4      7403           je 0x100055f9
│      ││   0x100055f6      50             push eax
│      ││   0x100055f7      ffd6           call esi
│      ││   ; CODE XREF from fcn.100055b6 @ 0x100055f4(x)
│      └──> 0x100055f9      8b87c0000000   mov eax, dword [edi + 0xc0]
│       │   0x100055ff      85c0           test eax, eax
│      ┌──< 0x10005601      7403           je 0x10005606
│      ││   0x10005603      50             push eax
│      ││   0x10005604      ffd6           call esi
│      ││   ; CODE XREF from fcn.100055b6 @ 0x10005601(x)
│      └──> 0x10005606      8d5f50         lea ebx, [edi + 0x50]
│       │   0x10005609      c745080600..   mov dword [arg_8h], 6
│       │   ; CODE XREF from fcn.100055b6 @ 0x10005638(x)
│      ┌──> 0x10005610      817bf888e9..   cmp dword [ebx - 8], 0x1000e988
│     ┌───< 0x10005617      7409           je 0x10005622
│     │╎│   0x10005619      8b03           mov eax, dword [ebx]
│     │╎│   0x1000561b      85c0           test eax, eax
│    ┌────< 0x1000561d      7403           je 0x10005622
│    ││╎│   0x1000561f      50             push eax
│    ││╎│   0x10005620      ffd6           call esi
│    ││╎│   ; CODE XREFS from fcn.100055b6 @ 0x10005617(x), 0x1000561d(x)
│    └└───> 0x10005622      837bfc00       cmp dword [ebx - 4], 0
│     ┌───< 0x10005626      740a           je 0x10005632
│     │╎│   0x10005628      8b4304         mov eax, dword [ebx + 4]
│     │╎│   0x1000562b      85c0           test eax, eax
│    ┌────< 0x1000562d      7403           je 0x10005632
│    ││╎│   0x1000562f      50             push eax
│    ││╎│   0x10005630      ffd6           call esi
│    ││╎│   ; CODE XREFS from fcn.100055b6 @ 0x10005626(x), 0x1000562d(x)
│    └└───> 0x10005632      83c310         add ebx, 0x10               ; 16
│      ╎│   0x10005635      ff4d08         dec dword [arg_8h]
│      └──< 0x10005638      75d6           jne 0x10005610
│       │   0x1000563a      8b87d4000000   mov eax, dword [edi + 0xd4]
│       │   0x10005640      05b4000000     add eax, 0xb4               ; 180
│       │   0x10005645      50             push eax
│       │   0x10005646      ffd6           call esi
│       │   0x10005648      5e             pop esi
│       │   0x10005649      5b             pop ebx
│       │   ; CODE XREF from fcn.100055b6 @ 0x100055c1(x)
│       └─> 0x1000564a      8bc7           mov eax, edi
│           0x1000564c      5f             pop edi
│           0x1000564d      5d             pop ebp
└           0x1000564e      c3             ret
=== FUNCTION 0x100053de fcn.100053de ===
            ; CALL XREF from fcn.10002c8b @ 0x10002d81(x)
            ; CALL XREF from fcn.1000564f @ 0x10005680(x)
┌ 329: fcn.100053de (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x100053de      8bff           mov edi, edi
│           0x100053e0      55             push ebp
│           0x100053e1      8bec           mov ebp, esp
│           0x100053e3      53             push ebx
│           0x100053e4      56             push esi
│           0x100053e5      8b7508         mov esi, dword [arg_8h]
│           0x100053e8      8b86bc000000   mov eax, dword [esi + 0xbc]
│           0x100053ee      33db           xor ebx, ebx
│           0x100053f0      57             push edi
│           0x100053f1      3bc3           cmp eax, ebx
│       ┌─< 0x100053f3      746f           je 0x10005464
│       │   0x100053f5      3d68ed0010     cmp eax, 0x1000ed68
│      ┌──< 0x100053fa      7468           je 0x10005464
│      ││   0x100053fc      8b86b0000000   mov eax, dword [esi + 0xb0]
│      ││   0x10005402      3bc3           cmp eax, ebx
│     ┌───< 0x10005404      745e           je 0x10005464
│     │││   0x10005406      3918           cmp dword [eax], ebx
│    ┌────< 0x10005408      755a           jne 0x10005464
│    ││││   0x1000540a      8b86b8000000   mov eax, dword [esi + 0xb8]
│    ││││   0x10005410      3bc3           cmp eax, ebx
│   ┌─────< 0x10005412      7417           je 0x1000542b
│   │││││   0x10005414      3918           cmp dword [eax], ebx
│  ┌──────< 0x10005416      7513           jne 0x1000542b
│  ││││││   0x10005418      50             push eax
│  ││││││   0x10005419      e897dbffff     call fcn.10002fb5
│  ││││││   0x1000541e      ffb6bc000000   push dword [esi + 0xbc]
│  ││││││   0x10005424      e8b4330000     call fcn.100087dd
│  ││││││   0x10005429      59             pop ecx
│  ││││││   0x1000542a      59             pop ecx
│  ││││││   ; CODE XREFS from fcn.100053de @ 0x10005412(x), 0x10005416(x)
│  └└─────> 0x1000542b      8b86b4000000   mov eax, dword [esi + 0xb4]
│    ││││   0x10005431      3bc3           cmp eax, ebx
│   ┌─────< 0x10005433      7417           je 0x1000544c
│   │││││   0x10005435      3918           cmp dword [eax], ebx
│  ┌──────< 0x10005437      7513           jne 0x1000544c
│  ││││││   0x10005439      50             push eax
│  ││││││   0x1000543a      e876dbffff     call fcn.10002fb5
│  ││││││   0x1000543f      ffb6bc000000   push dword [esi + 0xbc]
│  ││││││   0x10005445      e84e330000     call fcn.10008798
│  ││││││   0x1000544a      59             pop ecx
│  ││││││   0x1000544b      59             pop ecx
│  ││││││   ; CODE XREFS from fcn.100053de @ 0x10005433(x), 0x10005437(x)
│  └└─────> 0x1000544c      ffb6b0000000   push dword [esi + 0xb0]
│    ││││   0x10005452      e85edbffff     call fcn.10002fb5
│    ││││   0x10005457      ffb6bc000000   push dword [esi + 0xbc]
│    ││││   0x1000545d      e853dbffff     call fcn.10002fb5
│    ││││   0x10005462      59             pop ecx
│    ││││   0x10005463      59             pop ecx
│    ││││   ; CODE XREFS from fcn.100053de @ 0x100053f3(x), 0x100053fa(x), 0x10005404(x), 0x10005408(x)
│    └└└└─> 0x10005464      8b86c0000000   mov eax, dword [esi + 0xc0]
│           0x1000546a      3bc3           cmp eax, ebx
│       ┌─< 0x1000546c      7444           je 0x100054b2
│       │   0x1000546e      3918           cmp dword [eax], ebx
│      ┌──< 0x10005470      7540           jne 0x100054b2
│      ││   0x10005472      8b86c4000000   mov eax, dword [esi + 0xc4]
│      ││   0x10005478      2dfe000000     sub eax, 0xfe               ; 254
│      ││   0x1000547d      50             push eax
│      ││   0x1000547e      e832dbffff     call fcn.10002fb5
│      ││   0x10005483      8b86cc000000   mov eax, dword [esi + 0xcc]
│      ││   0x10005489      bf80000000     mov edi, 0x80               ; 128
│      ││   0x1000548e      2bc7           sub eax, edi
│      ││   0x10005490      50             push eax
│      ││   0x10005491      e81fdbffff     call fcn.10002fb5
│      ││   0x10005496      8b86d0000000   mov eax, dword [esi + 0xd0]
│      ││   0x1000549c      2bc7           sub eax, edi
│      ││   0x1000549e      50             push eax
│      ││   0x1000549f      e811dbffff     call fcn.10002fb5
│      ││   0x100054a4      ffb6c0000000   push dword [esi + 0xc0]
│      ││   0x100054aa      e806dbffff     call fcn.10002fb5
│      ││   0x100054af      83c410         add esp, 0x10
│      ││   ; CODE XREFS from fcn.100053de @ 0x1000546c(x), 0x10005470(x)
│      └└─> 0x100054b2      8dbed4000000   lea edi, [esi + 0xd4]
│           0x100054b8      8b07           mov eax, dword [edi]
│           0x100054ba      3da8ec0010     cmp eax, 0x1000eca8
│       ┌─< 0x100054bf      7417           je 0x100054d8
│       │   0x100054c1      3998b4000000   cmp dword [eax + 0xb4], ebx
│      ┌──< 0x100054c7      750f           jne 0x100054d8
│      ││   0x100054c9      50             push eax                    ; int32_t arg_8h
│      ││   0x100054ca      e834310000     call fcn.10008603
│      ││   0x100054cf      ff37           push dword [edi]
│      ││   0x100054d1      e8dfdaffff     call fcn.10002fb5
│      ││   0x100054d6      59             pop ecx
│      ││   0x100054d7      59             pop ecx
│      ││   ; CODE XREFS from fcn.100053de @ 0x100054bf(x), 0x100054c7(x)
│      └└─> 0x100054d8      8d7e50         lea edi, [esi + 0x50]
│           0x100054db      c745080600..   mov dword [arg_8h], 6
│           ; CODE XREF from fcn.100053de @ 0x10005519(x)
│       ┌─> 0x100054e2      817ff888e9..   cmp dword [edi - 8], 0x1000e988
│      ┌──< 0x100054e9      7411           je 0x100054fc
│      │╎   0x100054eb      8b07           mov eax, dword [edi]
│      │╎   0x100054ed      3bc3           cmp eax, ebx
│     ┌───< 0x100054ef      740b           je 0x100054fc
│     ││╎   0x100054f1      3918           cmp dword [eax], ebx
│    ┌────< 0x100054f3      7507           jne 0x100054fc
│    │││╎   0x100054f5      50             push eax
│    │││╎   0x100054f6      e8badaffff     call fcn.10002fb5
│    │││╎   0x100054fb      59             pop ecx
│    │││╎   ; CODE XREFS from fcn.100053de @ 0x100054e9(x), 0x100054ef(x), 0x100054f3(x)
│    └└└──> 0x100054fc      395ffc         cmp dword [edi - 4], ebx
│      ┌──< 0x100054ff      7412           je 0x10005513
│      │╎   0x10005501      8b4704         mov eax, dword [edi + 4]
│      │╎   0x10005504      3bc3           cmp eax, ebx
│     ┌───< 0x10005506      740b           je 0x10005513
│     ││╎   0x10005508      3918           cmp dword [eax], ebx
│    ┌────< 0x1000550a      7507           jne 0x10005513
│    │││╎   0x1000550c      50             push eax
│    │││╎   0x1000550d      e8a3daffff     call fcn.10002fb5
│    │││╎   0x10005512      59             pop ecx
│    │││╎   ; CODE XREFS from fcn.100053de @ 0x100054ff(x), 0x10005506(x), 0x1000550a(x)
│    └└└──> 0x10005513      83c710         add edi, 0x10               ; 16
│       ╎   0x10005516      ff4d08         dec dword [arg_8h]
│       └─< 0x10005519      75c7           jne 0x100054e2
│           0x1000551b      56             push esi
│           0x1000551c      e894daffff     call fcn.10002fb5
│           0x10005521      59             pop ecx
│           0x10005522      5f             pop edi
│           0x10005523      5e             pop esi
│           0x10005524      5b             pop ebx
│           0x10005525      5d             pop ebp
└           0x10005526      c3             ret
=== FUNCTION 0x10002db1 fcn.10002db1 ===
            ; CALL XREF from fcn.10002c8b @ 0x10002d8e(x)
┌ 9: fcn.10002db1 ();
│           0x10002db1      6a0c           push 0xc                    ; 12
│           0x10002db3      e85f2e0000     call fcn.10005c17
│           0x10002db8      59             pop ecx
└           0x10002db9      c3             ret
=== FUNCTION 0x10002c8b fcn.10002c8b ===
            ; CALL XREF from fcn.10002dba @ 0x10002e0e(x)
            ; DATA XREF from fcn.10002e28 @ 0x10002f46(x)
┌ 279: fcn.10002c8b (uint32_t arg_8h);
│ `- args(sp[0x8..0x8]) vars(1:sp[0x4..0x4])
│           0x10002c8b      6a08           push 8                      ; 8
│           0x10002c8d      68e8c50010     push 0x1000c5e8
│           0x10002c92      e81d110000     call fcn.10003db4
│           0x10002c97      8b7508         mov esi, dword [arg_8h]
│           0x10002c9a      85f6           test esi, esi
│       ┌─< 0x10002c9c      0f84f8000000   je 0x10002d9a
│       │   0x10002ca2      8b4624         mov eax, dword [esi + 0x24]
│       │   0x10002ca5      85c0           test eax, eax
│      ┌──< 0x10002ca7      7407           je 0x10002cb0
│      ││   0x10002ca9      50             push eax
│      ││   0x10002caa      e806030000     call fcn.10002fb5
│      ││   0x10002caf      59             pop ecx
│      ││   ; CODE XREF from fcn.10002c8b @ 0x10002ca7(x)
│      └──> 0x10002cb0      8b462c         mov eax, dword [esi + 0x2c]
│       │   0x10002cb3      85c0           test eax, eax
│      ┌──< 0x10002cb5      7407           je 0x10002cbe
│      ││   0x10002cb7      50             push eax
│      ││   0x10002cb8      e8f8020000     call fcn.10002fb5
│      ││   0x10002cbd      59             pop ecx
│      ││   ; CODE XREF from fcn.10002c8b @ 0x10002cb5(x)
│      └──> 0x10002cbe      8b4634         mov eax, dword [esi + 0x34]
│       │   0x10002cc1      85c0           test eax, eax
│      ┌──< 0x10002cc3      7407           je 0x10002ccc
│      ││   0x10002cc5      50             push eax
│      ││   0x10002cc6      e8ea020000     call fcn.10002fb5
│      ││   0x10002ccb      59             pop ecx
│      ││   ; CODE XREF from fcn.10002c8b @ 0x10002cc3(x)
│      └──> 0x10002ccc      8b463c         mov eax, dword [esi + 0x3c]
│       │   0x10002ccf      85c0           test eax, eax
│      ┌──< 0x10002cd1      7407           je 0x10002cda
│      ││   0x10002cd3      50             push eax
│      ││   0x10002cd4      e8dc020000     call fcn.10002fb5
│      ││   0x10002cd9      59             pop ecx
│      ││   ; CODE XREF from fcn.10002c8b @ 0x10002cd1(x)
│      └──> 0x10002cda      8b4640         mov eax, dword [esi + 0x40]
│       │   0x10002cdd      85c0           test eax, eax
│      ┌──< 0x10002cdf      7407           je 0x10002ce8
│      ││   0x10002ce1      50             push eax
│      ││   0x10002ce2      e8ce020000     call fcn.10002fb5
│      ││   0x10002ce7      59             pop ecx
│      ││   ; CODE XREF from fcn.10002c8b @ 0x10002cdf(x)
│      └──> 0x10002ce8      8b4644         mov eax, dword [esi + 0x44]
│       │   0x10002ceb      85c0           test eax, eax
│      ┌──< 0x10002ced      7407           je 0x10002cf6
│      ││   0x10002cef      50             push eax
│      ││   0x10002cf0      e8c0020000     call fcn.10002fb5
│      ││   0x10002cf5      59             pop ecx
│      ││   ; CODE XREF from fcn.10002c8b @ 0x10002ced(x)
│      └──> 0x10002cf6      8b4648         mov eax, dword [esi + 0x48]
│       │   0x10002cf9      85c0           test eax, eax
│      ┌──< 0x10002cfb      7407           je 0x10002d04
│      ││   0x10002cfd      50             push eax
│      ││   0x10002cfe      e8b2020000     call fcn.10002fb5
│      ││   0x10002d03      59             pop ecx
│      ││   ; CODE XREF from fcn.10002c8b @ 0x10002cfb(x)
│      └──> 0x10002d04      8b465c         mov eax, dword [esi + 0x5c]
│       │   0x10002d07      3d28b20010     cmp eax, 0x1000b228
│      ┌──< 0x10002d0c      7407           je 0x10002d15
│      ││   0x10002d0e      50             push eax
│      ││   0x10002d0f      e8a1020000     call fcn.10002fb5
│      ││   0x10002d14      59             pop ecx
│      ││   ; CODE XREF from fcn.10002c8b @ 0x10002d0c(x)
│      └──> 0x10002d15      6a0d           push 0xd                    ; 13
│       │   0x10002d17      e8d52f0000     call fcn.10005cf1
│       │   0x10002d1c      59             pop ecx
│       │   0x10002d1d      8365fc00       and dword [var_4h], 0
│       │   0x10002d21      8b7e68         mov edi, dword [esi + 0x68]
│       │   0x10002d24      85ff           test edi, edi
│      ┌──< 0x10002d26      741a           je 0x10002d42
│      ││   0x10002d28      57             push edi
│      ││   0x10002d29      ff1560b00010   call dword [sym.imp.KERNEL32.dll_InterlockedDecrement] ; 0x1000b060 ; "p\xcc"
│      ││   0x10002d2f      85c0           test eax, eax
│     ┌───< 0x10002d31      750f           jne 0x10002d42
│     │││   0x10002d33      81ff60e40010   cmp edi, 0x1000e460
│    ┌────< 0x10002d39      7407           je 0x10002d42
│    ││││   0x10002d3b      57             push edi
│    ││││   0x10002d3c      e874020000     call fcn.10002fb5
│    ││││   0x10002d41      59             pop ecx
│    ││││   ; CODE XREFS from fcn.10002c8b @ 0x10002d26(x), 0x10002d31(x), 0x10002d39(x)
│    └└└──> 0x10002d42      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294
│       │   0x10002d49      e857000000     call fcn.10002da5
│       │   0x10002d4e      6a0c           push 0xc                    ; 12
│       │   0x10002d50      e89c2f0000     call fcn.10005cf1
│       │   0x10002d55      59             pop ecx
│       │   0x10002d56      c745fc0100..   mov dword [var_4h], 1
│       │   0x10002d5d      8b7e6c         mov edi, dword [esi + 0x6c]
│       │   0x10002d60      85ff           test edi, edi
│      ┌──< 0x10002d62      7423           je 0x10002d87
│      ││   0x10002d64      57             push edi
│      ││   0x10002d65      e84c280000     call fcn.100055b6
│      ││   0x10002d6a      59             pop ecx
│      ││   0x10002d6b      3b3d68ea0010   cmp edi, dword [0x1000ea68] ; [0x1000ea68:4]=0x1000e990
│     ┌───< 0x10002d71      7414           je 0x10002d87
│     │││   0x10002d73      81ff90e90010   cmp edi, 0x1000e990
│    ┌────< 0x10002d79      740c           je 0x10002d87
│    ││││   0x10002d7b      833f00         cmp dword [edi], 0
│   ┌─────< 0x10002d7e      7507           jne 0x10002d87
│   │││││   0x10002d80      57             push edi
│   │││││   0x10002d81      e858260000     call fcn.100053de
│   │││││   0x10002d86      59             pop ecx
│   │││││   ; CODE XREFS from fcn.10002c8b @ 0x10002d62(x), 0x10002d71(x), 0x10002d79(x), 0x10002d7e(x)
│   └└└└──> 0x10002d87      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294
│       │   0x10002d8e      e81e000000     call fcn.10002db1
│       │   0x10002d93      56             push esi
│       │   0x10002d94      e81c020000     call fcn.10002fb5
│       │   0x10002d99      59             pop ecx
│       │   ; CODE XREF from fcn.10002c8b @ 0x10002c9c(x)
│       └─> 0x10002d9a      e85a100000     call fcn.10003df9
└           0x10002d9f      c20400         ret 4
=== FUNCTION 0x100033e7 fcn.100033e7 ===
            ; CALL XREF from fcn.10002e28 @ 0x10002ef5(x)
┌ 78: fcn.100033e7 ();
│           0x100033e7      8bff           mov edi, edi
│           0x100033e9      56             push esi
│           0x100033ea      e82df6ffff     call fcn.10002a1c
│           0x100033ef      8bf0           mov esi, eax
│           0x100033f1      56             push esi                    ; int32_t arg_8h
│           0x100033f2      e8af3f0000     call fcn.100073a6
│           0x100033f7      56             push esi                    ; int32_t arg_8h
│           0x100033f8      e83a3f0000     call fcn.10007337
│           0x100033fd      56             push esi                    ; int32_t arg_8h
│           0x100033fe      e88ce5ffff     call fcn.1000198f
│           0x10003403      56             push esi                    ; int32_t arg_8h
│           0x10003404      e81f3f0000     call fcn.10007328
│           0x10003409      56             push esi                    ; int32_t arg_8h
│           0x1000340a      e80a3f0000     call fcn.10007319
│           0x1000340f      56             push esi                    ; int32_t arg_8h
│           0x10003410      e8f23c0000     call fcn.10007107
│           0x10003415      56             push esi
│           0x10003416      e816080000     call fcn.10003c31
│           0x1000341b      56             push esi
│           0x1000341c      e8d53c0000     call fcn.100070f6
│           0x10003421      68c2330010     push fcn.100033c2           ; 0x100033c2
│           0x10003426      e87ff5ffff     call fcn.100029aa
│           0x1000342b      83c424         add esp, 0x24
│           0x1000342e      a380e10010     mov dword [0x1000e180], eax ; [0x1000e180:4]=0x100033c2 fcn.100033c2
│           0x10003433      5e             pop esi
└           0x10003434      c3             ret
=== FUNCTION 0x10002a1c fcn.10002a1c ===
            ; CALL XREFS from fcn.10003296 @ 0x1000330b(x), 0x10003321(x)
            ; CALL XREF from fcn.100033e7 @ 0x100033ea(x)
            ; CALL XREF from fcn.10007169 @ 0x100072b5(x)
            ; CALL XREF from fcn.10009428 @ 0x10009433(x)
┌ 9: fcn.10002a1c ();
│           0x10002a1c      6a00           push 0
│           0x10002a1e      e887ffffff     call fcn.100029aa
│           0x10002a23      59             pop ecx
└           0x10002a24      c3             ret
=== FUNCTION 0x100073a6 fcn.100073a6 ===
            ; CALL XREF from fcn.100033e7 @ 0x100033f2(x)
┌ 15: fcn.100073a6 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x100073a6      8bff           mov edi, edi
│           0x100073a8      55             push ebp
│           0x100073a9      8bec           mov ebp, esp
│           0x100073ab      8b4508         mov eax, dword [arg_8h]
│           0x100073ae      a378f80010     mov dword [0x1000f878], eax ; [0x1000f878:4]=0
│           0x100073b3      5d             pop ebp
└           0x100073b4      c3             ret
=== FUNCTION 0x10007337 fcn.10007337 ===
            ; CALL XREF from fcn.100033e7 @ 0x100033f8(x)
┌ 15: fcn.10007337 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10007337      8bff           mov edi, edi
│           0x10007339      55             push ebp
│           0x1000733a      8bec           mov ebp, esp
│           0x1000733c      8b4508         mov eax, dword [arg_8h]
│           0x1000733f      a374f80010     mov dword [0x1000f874], eax ; [0x1000f874:4]=0
│           0x10007344      5d             pop ebp
└           0x10007345      c3             ret
=== FUNCTION 0x1000198f fcn.1000198f ===
            ; CALL XREF from fcn.100033e7 @ 0x100033fe(x)
┌ 15: fcn.1000198f (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x1000198f      8bff           mov edi, edi
│           0x10001991      55             push ebp
│           0x10001992      8bec           mov ebp, esp
│           0x10001994      8b4508         mov eax, dword [arg_8h]
│           0x10001997      a33cf20010     mov dword [0x1000f23c], eax ; [0x1000f23c:4]=0
│           0x1000199c      5d             pop ebp
└           0x1000199d      c3             ret
=== FUNCTION 0x10007328 fcn.10007328 ===
            ; CALL XREF from fcn.100033e7 @ 0x10003404(x)
┌ 15: fcn.10007328 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10007328      8bff           mov edi, edi
│           0x1000732a      55             push ebp
│           0x1000732b      8bec           mov ebp, esp
│           0x1000732d      8b4508         mov eax, dword [arg_8h]
│           0x10007330      a370f80010     mov dword [0x1000f870], eax ; [0x1000f870:4]=0
│           0x10007335      5d             pop ebp
└           0x10007336      c3             ret
=== FUNCTION 0x10007319 fcn.10007319 ===
            ; CALL XREF from fcn.100033e7 @ 0x1000340a(x)
┌ 15: fcn.10007319 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10007319      8bff           mov edi, edi
│           0x1000731b      55             push ebp
│           0x1000731c      8bec           mov ebp, esp
│           0x1000731e      8b4508         mov eax, dword [arg_8h]
│           0x10007321      a364f80010     mov dword [0x1000f864], eax ; [0x1000f864:4]=0
│           0x10007326      5d             pop ebp
└           0x10007327      c3             ret
=== FUNCTION 0x10007107 fcn.10007107 ===
            ; CALL XREF from fcn.100033e7 @ 0x10003410(x)
┌ 30: fcn.10007107 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10007107      8bff           mov edi, edi
│           0x10007109      55             push ebp
│           0x1000710a      8bec           mov ebp, esp
│           0x1000710c      8b4508         mov eax, dword [arg_8h]
│           0x1000710f      a350f80010     mov dword [0x1000f850], eax ; [0x1000f850:4]=0
│           0x10007114      a354f80010     mov dword [0x1000f854], eax ; [0x1000f854:4]=0
│           0x10007119      a358f80010     mov dword [0x1000f858], eax ; [0x1000f858:4]=0
│           0x1000711e      a35cf80010     mov dword [0x1000f85c], eax ; [0x1000f85c:4]=0
│           0x10007123      5d             pop ebp
└           0x10007124      c3             ret
=== FUNCTION 0x10003c31 fcn.10003c31 ===
            ; CALL XREF from fcn.100033e7 @ 0x10003416(x)
┌ 1: fcn.10003c31 ();
└           0x10003c31      c3             ret
=== FUNCTION 0x100070f6 fcn.100070f6 ===
            ; CALL XREF from fcn.100033e7 @ 0x1000341c(x)
┌ 17: fcn.100070f6 ();
│           0x100070f6      68bd700010     push 0x100070bd
│           0x100070fb      e8aab8ffff     call fcn.100029aa
│           0x10007100      59             pop ecx
│           0x10007101      a34cf80010     mov dword [0x1000f84c], eax ; [0x1000f84c:4]=0
└           0x10007106      c3             ret
=== FUNCTION 0x10005b75 fcn.10005b75 ===
            ; CALL XREF from fcn.10002e28 @ 0x10002f3d(x)
┌ 75: fcn.10005b75 ();
│           0x10005b75      8bff           mov edi, edi
│           0x10005b77      56             push esi
│           0x10005b78      57             push edi
│           0x10005b79      33f6           xor esi, esi
│           0x10005b7b      bfe0f30010     mov edi, 0x1000f3e0
│           ; CODE XREF from fcn.10005b75 @ 0x10005bac(x)
│       ┌─> 0x10005b80      833cf5b4ea..   cmp dword [esi*8 + 0x1000eab4], 1
│      ┌──< 0x10005b88      751e           jne 0x10005ba8
│      │╎   0x10005b8a      8d04f5b0ea..   lea eax, [esi*8 + 0x1000eab0]
│      │╎   0x10005b91      8938           mov dword [eax], edi
│      │╎   0x10005b93      68a00f0000     push 0xfa0                  ; 4000 ; DWORD dwSpinCount
│      │╎   0x10005b98      ff30           push dword [eax]            ; LPCRITICAL_SECTION lpCriticalSection
│      │╎   0x10005b9a      83c718         add edi, 0x18               ; 24
│      │╎   0x10005b9d      e8a4170000     call fcn.10007346
│      │╎   0x10005ba2      59             pop ecx
│      │╎   0x10005ba3      59             pop ecx
│      │╎   0x10005ba4      85c0           test eax, eax
│     ┌───< 0x10005ba6      740c           je 0x10005bb4
│     ││╎   ; CODE XREF from fcn.10005b75 @ 0x10005b88(x)
│     │└──> 0x10005ba8      46             inc esi
│     │ ╎   0x10005ba9      83fe24         cmp esi, 0x24               ; '$' ; 36
│     │ └─< 0x10005bac      7cd2           jl 0x10005b80
│     │     0x10005bae      33c0           xor eax, eax
│     │     0x10005bb0      40             inc eax
│     │     ; CODE XREF from fcn.10005b75 @ 0x10005bbe(x)
│     │ ┌─> 0x10005bb1      5f             pop edi
│     │ ╎   0x10005bb2      5e             pop esi
│     │ ╎   0x10005bb3      c3             ret
│     │ ╎   ; CODE XREF from fcn.10005b75 @ 0x10005ba6(x)
│     └───> 0x10005bb4      8324f5b0ea..   and dword [esi*8 + 0x1000eab0], 0 ; [0x1000eab0:4]=0
│       ╎   0x10005bbc      33c0           xor eax, eax
└       └─< 0x10005bbe      ebf1           jmp 0x10005bb1
=== FUNCTION 0x10005d24 fcn.10005d24 ===
            ; CALL XREF from fcn.10002fb5 @ 0x10002fde(x)
            ; CALL XREFS from fcn.10006a1f @ 0x10006a7a(x), 0x10006aca(x)
            ; CALL XREF from fcn.10009385 @ 0x100093d3(x)
┌ 48: fcn.10005d24 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10005d24      8bff           mov edi, edi
│           0x10005d26      55             push ebp
│           0x10005d27      8bec           mov ebp, esp
│           0x10005d29      8b0d6cf90010   mov ecx, dword [0x1000f96c] ; [0x1000f96c:4]=0
│           0x10005d2f      a170f90010     mov eax, dword [0x1000f970] ; [0x1000f970:4]=0
│           0x10005d34      6bc914         imul ecx, ecx, 0x14         ; 20
│           0x10005d37      03c8           add ecx, eax
│       ┌─< 0x10005d39      eb11           jmp 0x10005d4c
│       │   ; CODE XREF from fcn.10005d24 @ 0x10005d4e(x)
│      ┌──> 0x10005d3b      8b5508         mov edx, dword [arg_8h]
│      ╎│   0x10005d3e      2b500c         sub edx, dword [eax + 0xc]
│      ╎│   0x10005d41      81fa00001000   cmp edx, 0x100000
│     ┌───< 0x10005d47      7209           jb 0x10005d52
│     │╎│   0x10005d49      83c014         add eax, 0x14               ; 20
│     │╎│   ; CODE XREF from fcn.10005d24 @ 0x10005d39(x)
│     │╎└─> 0x10005d4c      3bc1           cmp eax, ecx
│     │└──< 0x10005d4e      72eb           jb 0x10005d3b
│     │     0x10005d50      33c0           xor eax, eax
│     │     ; CODE XREF from fcn.10005d24 @ 0x10005d47(x)
│     └───> 0x10005d52      5d             pop ebp
└           0x10005d53      c3             ret
=== FUNCTION 0x10005d54 fcn.10005d54 ===
            ; CALL XREF from fcn.10002fb5 @ 0x10002fed(x)
            ; CALL XREFS from fcn.10006a1f @ 0x10006ad4(x), 0x10006b21(x)
┌ 790: fcn.10005d54 (int32_t arg_8h, int32_t arg_ch, uint32_t arg_fh);
│ `- args(sp[0x4..0xb]) vars(4:sp[0x8..0x14])
│           0x10005d54      8bff           mov edi, edi
│           0x10005d56      55             push ebp
│           0x10005d57      8bec           mov ebp, esp
│           0x10005d59      83ec10         sub esp, 0x10
│           0x10005d5c      8b4d08         mov ecx, dword [arg_8h]
│           0x10005d5f      8b4110         mov eax, dword [ecx + 0x10]
│           0x10005d62      56             push esi
│           0x10005d63      8b750c         mov esi, dword [arg_ch]
│           0x10005d66      57             push edi
│           0x10005d67      8bfe           mov edi, esi
│           0x10005d69      2b790c         sub edi, dword [ecx + 0xc]
│           0x10005d6c      83c6fc         add esi, 0xfffffffc
│           0x10005d6f      c1ef0f         shr edi, 0xf
│           0x10005d72      8bcf           mov ecx, edi
│           0x10005d74      69c904020000   imul ecx, ecx, 0x204        ; 516
│           0x10005d7a      8d8c014401..   lea ecx, [ecx + eax + 0x144]
│           0x10005d81      894df0         mov dword [var_10h], ecx
│           0x10005d84      8b0e           mov ecx, dword [esi]
│           0x10005d86      49             dec ecx
│           0x10005d87      894dfc         mov dword [var_4h], ecx
│           0x10005d8a      f6c101         test cl, 1                  ; 1
│       ┌─< 0x10005d8d      0f85d3020000   jne 0x10006066
│       │   0x10005d93      53             push ebx
│       │   0x10005d94      8d1c31         lea ebx, [ecx + esi]
│       │   0x10005d97      8b13           mov edx, dword [ebx]
│       │   0x10005d99      8955f4         mov dword [var_ch], edx
│       │   0x10005d9c      8b56fc         mov edx, dword [esi - 4]
│       │   0x10005d9f      8955f8         mov dword [var_8h], edx
│       │   0x10005da2      8b55f4         mov edx, dword [var_ch]
│       │   0x10005da5      895d0c         mov dword [arg_ch], ebx
│       │   0x10005da8      f6c201         test dl, 1                  ; 1
│      ┌──< 0x10005dab      7574           jne 0x10005e21
│      ││   0x10005dad      c1fa04         sar edx, 4
│      ││   0x10005db0      4a             dec edx
│      ││   0x10005db1      83fa3f         cmp edx, 0x3f               ; '?' ; 63
│     ┌───< 0x10005db4      7603           jbe 0x10005db9
│     │││   0x10005db6      6a3f           push 0x3f                   ; '?' ; 63
│     │││   0x10005db8      5a             pop edx
│     │││   ; CODE XREF from fcn.10005d54 @ 0x10005db4(x)
│     └───> 0x10005db9      8b4b04         mov ecx, dword [ebx + 4]
│      ││   0x10005dbc      3b4b08         cmp ecx, dword [ebx + 8]
│     ┌───< 0x10005dbf      7542           jne 0x10005e03
│     │││   0x10005dc1      bb00000080     mov ebx, 0x80000000
│     │││   0x10005dc6      83fa20         cmp edx, 0x20               ; 32
│    ┌────< 0x10005dc9      7319           jae 0x10005de4
│    ││││   0x10005dcb      8bca           mov ecx, edx
│    ││││   0x10005dcd      d3eb           shr ebx, cl
│    ││││   0x10005dcf      8d4c0204       lea ecx, [edx + eax + 4]
│    ││││   0x10005dd3      f7d3           not ebx
│    ││││   0x10005dd5      215cb844       and dword [eax + edi*4 + 0x44], ebx
│    ││││   0x10005dd9      fe09           dec byte [ecx]
│   ┌─────< 0x10005ddb      7523           jne 0x10005e00
│   │││││   0x10005ddd      8b4d08         mov ecx, dword [arg_8h]
│   │││││   0x10005de0      2119           and dword [ecx], ebx
│  ┌──────< 0x10005de2      eb1c           jmp 0x10005e00
│  ││││││   ; CODE XREF from fcn.10005d54 @ 0x10005dc9(x)
│  ││└────> 0x10005de4      8d4ae0         lea ecx, [edx - 0x20]
│  ││ │││   0x10005de7      d3eb           shr ebx, cl
│  ││ │││   0x10005de9      8d4c0204       lea ecx, [edx + eax + 4]
│  ││ │││   0x10005ded      f7d3           not ebx
│  ││ │││   0x10005def      219cb8c400..   and dword [eax + edi*4 + 0xc4], ebx
│  ││ │││   0x10005df6      fe09           dec byte [ecx]
│  ││┌────< 0x10005df8      7506           jne 0x10005e00
│  ││││││   0x10005dfa      8b4d08         mov ecx, dword [arg_8h]
│  ││││││   0x10005dfd      215904         and dword [ecx + 4], ebx
│  ││││││   ; CODE XREFS from fcn.10005d54 @ 0x10005ddb(x), 0x10005de2(x), 0x10005df8(x)
│  └└└────> 0x10005e00      8b5d0c         mov ebx, dword [arg_ch]
│     │││   ; CODE XREF from fcn.10005d54 @ 0x10005dbf(x)
│     └───> 0x10005e03      8b5308         mov edx, dword [ebx + 8]
│      ││   0x10005e06      8b5b04         mov ebx, dword [ebx + 4]
│      ││   0x10005e09      8b4dfc         mov ecx, dword [var_4h]
│      ││   0x10005e0c      034df4         add ecx, dword [var_ch]
│      ││   0x10005e0f      895a04         mov dword [edx + 4], ebx
│      ││   0x10005e12      8b550c         mov edx, dword [arg_ch]
│      ││   0x10005e15      8b5a04         mov ebx, dword [edx + 4]
│      ││   0x10005e18      8b5208         mov edx, dword [edx + 8]
│      ││   0x10005e1b      895308         mov dword [ebx + 8], edx
│      ││   0x10005e1e      894dfc         mov dword [var_4h], ecx
│      ││   ; CODE XREF from fcn.10005d54 @ 0x10005dab(x)
│      └──> 0x10005e21      8bd1           mov edx, ecx
│       │   0x10005e23      c1fa04         sar edx, 4
│       │   0x10005e26      4a             dec edx
│       │   0x10005e27      83fa3f         cmp edx, 0x3f               ; '?' ; 63
│      ┌──< 0x10005e2a      7603           jbe 0x10005e2f
│      ││   0x10005e2c      6a3f           push 0x3f                   ; '?' ; 63
│      ││   0x10005e2e      5a             pop edx
│      ││   ; CODE XREF from fcn.10005d54 @ 0x10005e2a(x)
│      └──> 0x10005e2f      8b5df8         mov ebx, dword [var_8h]
│       │   0x10005e32      83e301         and ebx, 1
│       │   0x10005e35      895df4         mov dword [var_ch], ebx
│      ┌──< 0x10005e38      0f858f000000   jne 0x10005ecd
│      ││   0x10005e3e      2b75f8         sub esi, dword [var_8h]
│      ││   0x10005e41      8b5df8         mov ebx, dword [var_8h]
│      ││   0x10005e44      c1fb04         sar ebx, 4
│      ││   0x10005e47      6a3f           push 0x3f                   ; '?' ; 63
│      ││   0x10005e49      89750c         mov dword [arg_ch], esi
│      ││   0x10005e4c      4b             dec ebx
│      ││   0x10005e4d      5e             pop esi
│      ││   0x10005e4e      3bde           cmp ebx, esi
│     ┌───< 0x10005e50      7602           jbe 0x10005e54
│     │││   0x10005e52      8bde           mov ebx, esi
│     │││   ; CODE XREF from fcn.10005d54 @ 0x10005e50(x)
│     └───> 0x10005e54      034df8         add ecx, dword [var_8h]
│      ││   0x10005e57      8bd1           mov edx, ecx
│      ││   0x10005e59      c1fa04         sar edx, 4
│      ││   0x10005e5c      4a             dec edx
│      ││   0x10005e5d      894dfc         mov dword [var_4h], ecx
│      ││   0x10005e60      3bd6           cmp edx, esi
│     ┌───< 0x10005e62      7602           jbe 0x10005e66
│     │││   0x10005e64      8bd6           mov edx, esi
│     │││   ; CODE XREF from fcn.10005d54 @ 0x10005e62(x)
│     └───> 0x10005e66      3bda           cmp ebx, edx
│     ┌───< 0x10005e68      745e           je 0x10005ec8
│     │││   0x10005e6a      8b4d0c         mov ecx, dword [arg_ch]
│     │││   0x10005e6d      8b7104         mov esi, dword [ecx + 4]
│     │││   0x10005e70      3b7108         cmp esi, dword [ecx + 8]
│    ┌────< 0x10005e73      753b           jne 0x10005eb0
│    ││││   0x10005e75      be00000080     mov esi, 0x80000000
│    ││││   0x10005e7a      83fb20         cmp ebx, 0x20               ; 32
│   ┌─────< 0x10005e7d      7317           jae 0x10005e96
│   │││││   0x10005e7f      8bcb           mov ecx, ebx
│   │││││   0x10005e81      d3ee           shr esi, cl
│   │││││   0x10005e83      f7d6           not esi
│   │││││   0x10005e85      2174b844       and dword [eax + edi*4 + 0x44], esi
│   │││││   0x10005e89      fe4c0304       dec byte [ebx + eax + 4]
│  ┌──────< 0x10005e8d      7521           jne 0x10005eb0
│  ││││││   0x10005e8f      8b4d08         mov ecx, dword [arg_8h]
│  ││││││   0x10005e92      2131           and dword [ecx], esi
│ ┌───────< 0x10005e94      eb1a           jmp 0x10005eb0
│ │││││││   ; CODE XREF from fcn.10005d54 @ 0x10005e7d(x)
│ ││└─────> 0x10005e96      8d4be0         lea ecx, [ebx - 0x20]
│ ││ ││││   0x10005e99      d3ee           shr esi, cl
│ ││ ││││   0x10005e9b      f7d6           not esi
│ ││ ││││   0x10005e9d      21b4b8c400..   and dword [eax + edi*4 + 0xc4], esi
│ ││ ││││   0x10005ea4      fe4c0304       dec byte [ebx + eax + 4]
│ ││┌─────< 0x10005ea8      7506           jne 0x10005eb0
│ │││││││   0x10005eaa      8b4d08         mov ecx, dword [arg_8h]
│ │││││││   0x10005ead      217104         and dword [ecx + 4], esi
│ │││││││   ; CODE XREFS from fcn.10005d54 @ 0x10005e73(x), 0x10005e8d(x), 0x10005e94(x), 0x10005ea8(x)
│ └└└└────> 0x10005eb0      8b4d0c         mov ecx, dword [arg_ch]
│     │││   0x10005eb3      8b7108         mov esi, dword [ecx + 8]
│     │││   0x10005eb6      8b4904         mov ecx, dword [ecx + 4]
│     │││   0x10005eb9      894e04         mov dword [esi + 4], ecx
│     │││   0x10005ebc      8b4d0c         mov ecx, dword [arg_ch]
│     │││   0x10005ebf      8b7104         mov esi, dword [ecx + 4]
│     │││   0x10005ec2      8b4908         mov ecx, dword [ecx + 8]
│     │││   0x10005ec5      894e08         mov dword [esi + 8], ecx
│     │││   ; CODE XREF from fcn.10005d54 @ 0x10005e68(x)
│     └───> 0x10005ec8      8b750c         mov esi, dword [arg_ch]
│     ┌───< 0x10005ecb      eb03           jmp 0x10005ed0
│     │││   ; CODE XREF from fcn.10005d54 @ 0x10005e38(x)
│     │└──> 0x10005ecd      8b5d08         mov ebx, dword [arg_8h]
│     │ │   ; CODE XREF from fcn.10005d54 @ 0x10005ecb(x)
│     └───> 0x10005ed0      837df400       cmp dword [var_ch], 0
│      ┌──< 0x10005ed4      7508           jne 0x10005ede
│      ││   0x10005ed6      3bda           cmp ebx, edx
│     ┌───< 0x10005ed8      0f8480000000   je 0x10005f5e
│     │││   ; CODE XREF from fcn.10005d54 @ 0x10005ed4(x)
│     │└──> 0x10005ede      8b4df0         mov ecx, dword [var_10h]
│     │ │   0x10005ee1      8d0cd1         lea ecx, [ecx + edx*8]
│     │ │   0x10005ee4      8b5904         mov ebx, dword [ecx + 4]
│     │ │   0x10005ee7      894e08         mov dword [esi + 8], ecx
│     │ │   0x10005eea      895e04         mov dword [esi + 4], ebx
│     │ │   0x10005eed      897104         mov dword [ecx + 4], esi
│     │ │   0x10005ef0      8b4e04         mov ecx, dword [esi + 4]
│     │ │   0x10005ef3      897108         mov dword [ecx + 8], esi
│     │ │   0x10005ef6      8b4e04         mov ecx, dword [esi + 4]
│     │ │   0x10005ef9      3b4e08         cmp ecx, dword [esi + 8]
│     │┌──< 0x10005efc      7560           jne 0x10005f5e
│     │││   0x10005efe      8a4c0204       mov cl, byte [edx + eax + 4]
│     │││   0x10005f02      884d0f         mov byte [arg_fh], cl
│     │││   0x10005f05      fec1           inc cl
│     │││   0x10005f07      884c0204       mov byte [edx + eax + 4], cl
│     │││   0x10005f0b      83fa20         cmp edx, 0x20               ; 32
│    ┌────< 0x10005f0e      7325           jae 0x10005f35
│    ││││   0x10005f10      807d0f00       cmp byte [arg_fh], 0
│   ┌─────< 0x10005f14      750e           jne 0x10005f24
│   │││││   0x10005f16      8bca           mov ecx, edx
│   │││││   0x10005f18      bb00000080     mov ebx, 0x80000000
│   │││││   0x10005f1d      d3eb           shr ebx, cl
│   │││││   0x10005f1f      8b4d08         mov ecx, dword [arg_8h]
│   │││││   0x10005f22      0919           or dword [ecx], ebx
│   │││││   ; CODE XREF from fcn.10005d54 @ 0x10005f14(x)
│   └─────> 0x10005f24      bb00000080     mov ebx, 0x80000000
│    ││││   0x10005f29      8bca           mov ecx, edx
│    ││││   0x10005f2b      d3eb           shr ebx, cl
│    ││││   0x10005f2d      8d44b844       lea eax, [eax + edi*4 + 0x44]
│    ││││   0x10005f31      0918           or dword [eax], ebx
│   ┌─────< 0x10005f33      eb29           jmp 0x10005f5e
│   │││││   ; CODE XREF from fcn.10005d54 @ 0x10005f0e(x)
│   │└────> 0x10005f35      807d0f00       cmp byte [arg_fh], 0
│   │┌────< 0x10005f39      7510           jne 0x10005f4b
│   │││││   0x10005f3b      8d4ae0         lea ecx, [edx - 0x20]
│   │││││   0x10005f3e      bb00000080     mov ebx, 0x80000000
│   │││││   0x10005f43      d3eb           shr ebx, cl
│   │││││   0x10005f45      8b4d08         mov ecx, dword [arg_8h]
│   │││││   0x10005f48      095904         or dword [ecx + 4], ebx
│   │││││   ; CODE XREF from fcn.10005d54 @ 0x10005f39(x)
│   │└────> 0x10005f4b      8d4ae0         lea ecx, [edx - 0x20]
│   │ │││   0x10005f4e      ba00000080     mov edx, 0x80000000
│   │ │││   0x10005f53      d3ea           shr edx, cl
│   │ │││   0x10005f55      8d84b8c400..   lea eax, [eax + edi*4 + 0xc4]
│   │ │││   0x10005f5c      0910           or dword [eax], edx
│   │ │││   ; CODE XREFS from fcn.10005d54 @ 0x10005ed8(x), 0x10005efc(x), 0x10005f33(x)
│   └─└└──> 0x10005f5e      8b45fc         mov eax, dword [var_4h]
│       │   0x10005f61      8906           mov dword [esi], eax
│       │   0x10005f63      894430fc       mov dword [eax + esi - 4], eax
│       │   0x10005f67      8b45f0         mov eax, dword [var_10h]
│       │   0x10005f6a      ff08           dec dword [eax]
│      ┌──< 0x10005f6c      0f85f3000000   jne 0x10006065
│      ││   0x10005f72      a130f50010     mov eax, dword [0x1000f530] ; [0x1000f530:4]=0
│      ││   0x10005f77      85c0           test eax, eax
│     ┌───< 0x10005f79      0f84d8000000   je 0x10006057
│     │││   0x10005f7f      8b0d80f90010   mov ecx, dword [0x1000f980] ; [0x1000f980:4]=0
│     │││   0x10005f85      8b35a4b00010   mov esi, dword [sym.imp.KERNEL32.dll_VirtualFree] ; [0x1000b0a4:4]=0xcdb2 reloc.KERNEL32.dll_VirtualFree
│     │││   0x10005f8b      6800400000     push 0x4000
│     │││   0x10005f90      c1e10f         shl ecx, 0xf
│     │││   0x10005f93      03480c         add ecx, dword [eax + 0xc]
│     │││   0x10005f96      bb00800000     mov ebx, 0x8000
│     │││   0x10005f9b      53             push ebx
│     │││   0x10005f9c      51             push ecx
│     │││   0x10005f9d      ffd6           call esi
│     │││   0x10005f9f      8b0d80f90010   mov ecx, dword [0x1000f980] ; [0x1000f980:4]=0
│     │││   0x10005fa5      a130f50010     mov eax, dword [0x1000f530] ; [0x1000f530:4]=0
│     │││   0x10005faa      ba00000080     mov edx, 0x80000000
│     │││   0x10005faf      d3ea           shr edx, cl
│     │││   0x10005fb1      095008         or dword [eax + 8], edx
│     │││   0x10005fb4      a130f50010     mov eax, dword [0x1000f530] ; [0x1000f530:4]=0
│     │││   0x10005fb9      8b4010         mov eax, dword [eax + 0x10]
│     │││   0x10005fbc      8b0d80f90010   mov ecx, dword [0x1000f980] ; [0x1000f980:4]=0
│     │││   0x10005fc2      83a488c400..   and dword [eax + ecx*4 + 0xc4], 0
│     │││   0x10005fca      a130f50010     mov eax, dword [0x1000f530] ; [0x1000f530:4]=0
│     │││   0x10005fcf      8b4010         mov eax, dword [eax + 0x10]
│     │││   0x10005fd2      fe4843         dec byte [eax + 0x43]
│     │││   0x10005fd5      a130f50010     mov eax, dword [0x1000f530] ; [0x1000f530:4]=0
│     │││   0x10005fda      8b4810         mov ecx, dword [eax + 0x10]
│     │││   0x10005fdd      80794300       cmp byte [ecx + 0x43], 0
│    ┌────< 0x10005fe1      7509           jne 0x10005fec
│    ││││   0x10005fe3      836004fe       and dword [eax + 4], 0xfffffffe ; [0xfffffffe:4]=-1 ; 4294967294
│    ││││   0x10005fe7      a130f50010     mov eax, dword [0x1000f530] ; [0x1000f530:4]=0
│    ││││   ; CODE XREF from fcn.10005d54 @ 0x10005fe1(x)
│    └────> 0x10005fec      837808ff       cmp dword [eax + 8], 0xffffffff
│    ┌────< 0x10005ff0      7565           jne 0x10006057
│    ││││   0x10005ff2      53             push ebx
│    ││││   0x10005ff3      6a00           push 0                      ; LPVOID lpMem
│    ││││   0x10005ff5      ff700c         push dword [eax + 0xc]
│    ││││   0x10005ff8      ffd6           call esi
│    ││││   0x10005ffa      a130f50010     mov eax, dword [0x1000f530] ; [0x1000f530:4]=0
│    ││││   0x10005fff      ff7010         push dword [eax + 0x10]
│    ││││   0x10006002      6a00           push 0                      ; DWORD dwFlags
│    ││││   0x10006004      ff3594f30010   push dword [0x1000f394]     ; HANDLE hHeap
│    ││││   0x1000600a      ff1564b00010   call dword [sym.imp.KERNEL32.dll_HeapFree] ; 0x1000b064 ; BOOL HeapFree(HANDLE hHeap, DWORD dwFlags, LPVOID lpMem)
│    ││││   0x10006010      8b0d6cf90010   mov ecx, dword [0x1000f96c] ; [0x1000f96c:4]=0
│    ││││   0x10006016      a130f50010     mov eax, dword [0x1000f530] ; [0x1000f530:4]=0
│    ││││   0x1000601b      6bc914         imul ecx, ecx, 0x14         ; 20
│    ││││   0x1000601e      8b1570f90010   mov edx, dword [0x1000f970] ; [0x1000f970:4]=0
│    ││││   0x10006024      2bc8           sub ecx, eax
│    ││││   0x10006026      8d4c11ec       lea ecx, [ecx + edx - 0x14]
│    ││││   0x1000602a      51             push ecx                    ; int32_t arg_10h
│    ││││   0x1000602b      8d4814         lea ecx, [eax + 0x14]
│    ││││   0x1000602e      51             push ecx                    ; int32_t arg_ch
│    ││││   0x1000602f      50             push eax                    ; int32_t arg_8h
│    ││││   0x10006030      e8eb2f0000     call fcn.10009020
│    ││││   0x10006035      8b4508         mov eax, dword [arg_8h]
│    ││││   0x10006038      83c40c         add esp, 0xc
│    ││││   0x1000603b      ff0d6cf90010   dec dword [0x1000f96c]      ; [0x1000f96c:4]=0
│    ││││   0x10006041      3b0530f50010   cmp eax, dword [0x1000f530] ; [0x1000f530:4]=0
│   ┌─────< 0x10006047      7604           jbe 0x1000604d
│   │││││   0x10006049      836d0814       sub dword [arg_8h], 0x14    ; [0x14:4]=-1 ; 20
│   │││││   ; CODE XREF from fcn.10005d54 @ 0x10006047(x)
│   └─────> 0x1000604d      a170f90010     mov eax, dword [0x1000f970] ; [0x1000f970:4]=0
│    ││││   0x10006052      a378f90010     mov dword [0x1000f978], eax ; [0x1000f978:4]=0
│    ││││   ; CODE XREFS from fcn.10005d54 @ 0x10005f79(x), 0x10005ff0(x)
│    └└───> 0x10006057      8b4508         mov eax, dword [arg_8h]
│      ││   0x1000605a      a330f50010     mov dword [0x1000f530], eax ; [0x1000f530:4]=0
│      ││   0x1000605f      893d80f90010   mov dword [0x1000f980], edi ; [0x1000f980:4]=0
│      ││   ; CODE XREF from fcn.10005d54 @ 0x10005f6c(x)
│      └──> 0x10006065      5b             pop ebx
│       │   ; CODE XREF from fcn.10005d54 @ 0x10005d8d(x)
│       └─> 0x10006066      5f             pop edi
│           0x10006067      5e             pop esi
│           0x10006068      c9             leave
└           0x10006069      c3             ret
=== FUNCTION 0x1000300b fcn.1000300b ===
            ; CALL XREF from fcn.10002fb5 @ 0x10002ffb(x)
┌ 9: fcn.1000300b ();
│           0x1000300b      6a04           push 4                      ; 4
│           0x1000300d      e8052c0000     call fcn.10005c17
│           0x10003012      59             pop ecx
└           0x10003013      c3             ret
=== FUNCTION 0x10006837 fcn.10006837 ===
            ; XREFS: CALL 0x1000304f  CALL 0x10006a35  CALL 0x10008126  
            ; XREFS: CALL 0x100081e8  CALL 0x100082fe  CALL 0x100084e2  
            ; XREFS: CALL 0x10009cd2  
┌ 202: fcn.10006837 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10006837      8bff           mov edi, edi
│           0x10006839      55             push ebp
│           0x1000683a      8bec           mov ebp, esp
│           0x1000683c      56             push esi
│           0x1000683d      8b7508         mov esi, dword [arg_8h]
│           0x10006840      83fee0         cmp esi, 0xffffffe0
│       ┌─< 0x10006843      0f87a1000000   ja 0x100068ea
│       │   0x10006849      53             push ebx
│       │   0x1000684a      57             push edi
│       │   0x1000684b      8b3de0b00010   mov edi, dword [sym.imp.KERNEL32.dll_HeapAlloc] ; [0x1000b0e0:4]=0xced4 reloc.KERNEL32.dll_HeapAlloc
│       │   ; CODE XREF from fcn.10006837 @ 0x100068d1(x)
│      ┌──> 0x10006851      833d94f300..   cmp dword [0x1000f394], 0   ; [0x1000f394:4]=0
│     ┌───< 0x10006858      7518           jne 0x10006872
│     │╎│   0x1000685a      e886050000     call fcn.10006de5
│     │╎│   0x1000685f      6a1e           push 0x1e                   ; 30
│     │╎│   0x10006861      e8d4030000     call fcn.10006c3a
│     │╎│   0x10006866      68ff000000     push 0xff                   ; 255 ; UINT uExitCode
│     │╎│   0x1000686b      e836c9ffff     call fcn.100031a6
│     │╎│   0x10006870      59             pop ecx
│     │╎│   0x10006871      59             pop ecx
│     │╎│   ; CODE XREF from fcn.10006837 @ 0x10006858(x)
│     └───> 0x10006872      a1ac090110     mov eax, dword [0x100109ac] ; [0x100109ac:4]=0
│      ╎│   0x10006877      83f801         cmp eax, 1                  ; 1
│     ┌───< 0x1000687a      750e           jne 0x1000688a
│     │╎│   0x1000687c      85f6           test esi, esi
│    ┌────< 0x1000687e      7404           je 0x10006884
│    ││╎│   0x10006880      8bc6           mov eax, esi
│   ┌─────< 0x10006882      eb03           jmp 0x10006887
│   │││╎│   ; CODE XREF from fcn.10006837 @ 0x1000687e(x)
│   │└────> 0x10006884      33c0           xor eax, eax
│   │ │╎│   0x10006886      40             inc eax
│   │ │╎│   ; CODE XREF from fcn.10006837 @ 0x10006882(x)
│   └─────> 0x10006887      50             push eax
│    ┌────< 0x10006888      eb1c           jmp 0x100068a6
│    ││╎│   ; CODE XREF from fcn.10006837 @ 0x1000687a(x)
│    │└───> 0x1000688a      83f803         cmp eax, 3                  ; 3
│    │┌───< 0x1000688d      750b           jne 0x1000689a
│    ││╎│   0x1000688f      56             push esi                    ; int32_t arg_8h
│    ││╎│   0x10006890      e853ffffff     call fcn.100067e8
│    ││╎│   0x10006895      59             pop ecx
│    ││╎│   0x10006896      85c0           test eax, eax
│   ┌─────< 0x10006898      7516           jne 0x100068b0
│   │││╎│   ; CODE XREF from fcn.10006837 @ 0x1000688d(x)
│   ││└───> 0x1000689a      85f6           test esi, esi
│   ││┌───< 0x1000689c      7501           jne 0x1000689f
│   │││╎│   0x1000689e      46             inc esi
│   │││╎│   ; CODE XREF from fcn.10006837 @ 0x1000689c(x)
│   ││└───> 0x1000689f      83c60f         add esi, 0xf                ; 15
│   ││ ╎│   0x100068a2      83e6f0         and esi, 0xfffffff0         ; 4294967280
│   ││ ╎│   0x100068a5      56             push esi
│   ││ ╎│   ; CODE XREF from fcn.10006837 @ 0x10006888(x)
│   │└────> 0x100068a6      6a00           push 0
│   │  ╎│   0x100068a8      ff3594f30010   push dword [0x1000f394]
│   │  ╎│   0x100068ae      ffd7           call edi
│   │  ╎│   ; CODE XREF from fcn.10006837 @ 0x10006898(x)
│   └─────> 0x100068b0      8bd8           mov ebx, eax
│      ╎│   0x100068b2      85db           test ebx, ebx
│     ┌───< 0x100068b4      752e           jne 0x100068e4
│     │╎│   0x100068b6      6a0c           push 0xc                    ; 12
│     │╎│   0x100068b8      5e             pop esi
│     │╎│   0x100068b9      390590f80010   cmp dword [0x1000f890], eax ; [0x1000f890:4]=0
│    ┌────< 0x100068bf      7415           je 0x100068d6
│    ││╎│   0x100068c1      ff7508         push dword [arg_8h]         ; int32_t arg_8h
│    ││╎│   0x100068c4      e8ec0a0000     call fcn.100073b5
│    ││╎│   0x100068c9      59             pop ecx
│    ││╎│   0x100068ca      85c0           test eax, eax
│   ┌─────< 0x100068cc      740f           je 0x100068dd
│   │││╎│   0x100068ce      8b7508         mov esi, dword [arg_8h]
│   │││└──< 0x100068d1      e97bffffff     jmp 0x10006851
│   │││ │   ; CODE XREF from fcn.10006837 @ 0x100068bf(x)
│   │└────> 0x100068d6      e853b2ffff     call fcn.10001b2e
│   │ │ │   0x100068db      8930           mov dword [eax], esi
│   │ │ │   ; CODE XREF from fcn.10006837 @ 0x100068cc(x)
│   └─────> 0x100068dd      e84cb2ffff     call fcn.10001b2e
│     │ │   0x100068e2      8930           mov dword [eax], esi
│     │ │   ; CODE XREF from fcn.10006837 @ 0x100068b4(x)
│     └───> 0x100068e4      5f             pop edi
│       │   0x100068e5      8bc3           mov eax, ebx
│       │   0x100068e7      5b             pop ebx
│      ┌──< 0x100068e8      eb14           jmp 0x100068fe
│      ││   ; CODE XREF from fcn.10006837 @ 0x10006843(x)
│      │└─> 0x100068ea      56             push esi                    ; int32_t arg_8h
│      │    0x100068eb      e8c50a0000     call fcn.100073b5
│      │    0x100068f0      59             pop ecx
│      │    0x100068f1      e838b2ffff     call fcn.10001b2e
│      │    0x100068f6      c7000c000000   mov dword [eax], 0xc        ; [0xc:4]=-1 ; 12
│      │    0x100068fc      33c0           xor eax, eax
│      │    ; CODE XREF from fcn.10006837 @ 0x100068e8(x)
│      └──> 0x100068fe      5e             pop esi
│           0x100068ff      5d             pop ebp
└           0x10006900      c3             ret
=== FUNCTION 0x10006901 fcn.10006901 ===
            ; CALL XREF from fcn.10003088 @ 0x10003099(x)
┌ 272: fcn.10006901 (int32_t arg_8h, signed int arg_ch, int32_t arg_10h);
│ `- args(sp[0x8..0x10]) vars(2:sp[0x4..0x1c])
│           0x10006901      6a0c           push 0xc                    ; 12
│           0x10006903      6850c70010     push 0x1000c750
│           0x10006908      e8a7d4ffff     call fcn.10003db4
│           0x1000690d      8b4d08         mov ecx, dword [arg_8h]
│           0x10006910      33ff           xor edi, edi
│           0x10006912      3bcf           cmp ecx, edi
│       ┌─< 0x10006914      762e           jbe 0x10006944
│       │   0x10006916      6ae0           push 0xffffffffffffffe0
│       │   0x10006918      58             pop eax
│       │   0x10006919      33d2           xor edx, edx
│       │   0x1000691b      f7f1           div ecx
│       │   0x1000691d      3b450c         cmp eax, dword [arg_ch]
│       │   0x10006920      1bc0           sbb eax, eax
│       │   0x10006922      40             inc eax
│      ┌──< 0x10006923      751f           jne 0x10006944
│      ││   0x10006925      e804b2ffff     call fcn.10001b2e
│      ││   0x1000692a      c7000c000000   mov dword [eax], 0xc        ; [0xc:4]=-1 ; 12
│      ││   0x10006930      57             push edi
│      ││   0x10006931      57             push edi
│      ││   0x10006932      57             push edi
│      ││   0x10006933      57             push edi
│      ││   0x10006934      57             push edi
│      ││   0x10006935      e88cb1ffff     call fcn.10001ac6
│      ││   0x1000693a      83c414         add esp, 0x14
│      ││   ; CODE XREFS from fcn.10006901 @ 0x100069e7(x), 0x100069f3(x)
│    ┌┌───> 0x1000693d      33c0           xor eax, eax
│   ┌─────< 0x1000693f      e9d5000000     jmp 0x10006a19
│   │╎╎││   ; CODE XREFS from fcn.10006901 @ 0x10006914(x), 0x10006923(x)
│   │╎╎└└─> 0x10006944      0faf4d0c       imul ecx, dword [arg_ch]
│   │╎╎     0x10006948      8bf1           mov esi, ecx
│   │╎╎     0x1000694a      897508         mov dword [arg_8h], esi
│   │╎╎     0x1000694d      3bf7           cmp esi, edi
│   │╎╎ ┌─< 0x1000694f      7503           jne 0x10006954
│   │╎╎ │   0x10006951      33f6           xor esi, esi
│   │╎╎ │   0x10006953      46             inc esi
│   │╎╎ │   ; CODE XREFS from fcn.10006901 @ 0x1000694f(x), 0x100069dc(x)
│   │╎╎┌└─> 0x10006954      33db           xor ebx, ebx
│   │╎╎╎    0x10006956      895de4         mov dword [var_1ch], ebx
│   │╎╎╎    0x10006959      83fee0         cmp esi, 0xffffffe0
│   │╎╎╎┌─< 0x1000695c      7769           ja 0x100069c7
│   │╎╎╎│   0x1000695e      833dac0901..   cmp dword [0x100109ac], 3   ; [0x100109ac:4]=0
│  ┌──────< 0x10006965      754b           jne 0x100069b2
│  ││╎╎╎│   0x10006967      83c60f         add esi, 0xf                ; 15
│  ││╎╎╎│   0x1000696a      83e6f0         and esi, 0xfffffff0         ; 4294967280
│  ││╎╎╎│   0x1000696d      89750c         mov dword [arg_ch], esi
│  ││╎╎╎│   0x10006970      8b4508         mov eax, dword [arg_8h]
│  ││╎╎╎│   0x10006973      3b0574f90010   cmp eax, dword [0x1000f974] ; [0x1000f974:4]=0
│ ┌───────< 0x10006979      7737           ja 0x100069b2
│ │││╎╎╎│   0x1000697b      6a04           push 4                      ; 4
│ │││╎╎╎│   0x1000697d      e86ff3ffff     call fcn.10005cf1
│ │││╎╎╎│   0x10006982      59             pop ecx
│ │││╎╎╎│   0x10006983      897dfc         mov dword [var_4h], edi
│ │││╎╎╎│   0x10006986      ff7508         push dword [arg_8h]         ; int32_t arg_8h
│ │││╎╎╎│   0x10006989      e875fbffff     call fcn.10006503
│ │││╎╎╎│   0x1000698e      59             pop ecx
│ │││╎╎╎│   0x1000698f      8945e4         mov dword [var_1ch], eax
│ │││╎╎╎│   0x10006992      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294
│ │││╎╎╎│   0x10006999      e85f000000     call fcn.100069fd
│ │││╎╎╎│   0x1000699e      8b5de4         mov ebx, dword [var_1ch]
│ │││╎╎╎│   0x100069a1      3bdf           cmp ebx, edi
│ ────────< 0x100069a3      7411           je 0x100069b6
│ │││╎╎╎│   0x100069a5      ff7508         push dword [arg_8h]
│ │││╎╎╎│   0x100069a8      57             push edi
│ │││╎╎╎│   0x100069a9      53             push ebx
│ │││╎╎╎│   0x100069aa      e891d6ffff     call fcn.10004040
│ │││╎╎╎│   0x100069af      83c40c         add esp, 0xc
│ │││╎╎╎│   ; CODE XREFS from fcn.10006901 @ 0x10006965(x), 0x10006979(x)
│ └└──────> 0x100069b2      3bdf           cmp ebx, edi
│  ┌──────< 0x100069b4      7561           jne 0x10006a17
│  ││╎╎╎│   ; CODE XREF from fcn.10006901 @ 0x100069a3(x)
│ ────────> 0x100069b6      56             push esi                    ; SIZE_T dwBytes
│  ││╎╎╎│   0x100069b7      6a08           push 8                      ; 8 ; DWORD dwFlags
│  ││╎╎╎│   0x100069b9      ff3594f30010   push dword [0x1000f394]     ; HANDLE hHeap
│  ││╎╎╎│   0x100069bf      ff15e0b00010   call dword [sym.imp.KERNEL32.dll_HeapAlloc] ; 0x1000b0e0 ; LPVOID HeapAlloc(HANDLE hHeap, DWORD dwFlags, SIZE_T dwBytes)
│  ││╎╎╎│   0x100069c5      8bd8           mov ebx, eax
│  ││╎╎╎│   ; CODE XREF from fcn.10006901 @ 0x1000695c(x)
│  ││╎╎╎└─> 0x100069c7      3bdf           cmp ebx, edi
│  ││╎╎╎┌─< 0x100069c9      754c           jne 0x10006a17
│  ││╎╎╎│   0x100069cb      393d90f80010   cmp dword [0x1000f890], edi ; [0x1000f890:4]=0
│ ┌───────< 0x100069d1      7433           je 0x10006a06
│ │││╎╎╎│   0x100069d3      56             push esi                    ; int32_t arg_8h
│ │││╎╎╎│   0x100069d4      e8dc090000     call fcn.100073b5
│ │││╎╎╎│   0x100069d9      59             pop ecx
│ │││╎╎╎│   0x100069da      85c0           test eax, eax
│ │││╎╎└──< 0x100069dc      0f8572ffffff   jne 0x10006954
│ │││╎╎ │   0x100069e2      8b4510         mov eax, dword [arg_10h]
│ │││╎╎ │   0x100069e5      3bc7           cmp eax, edi
│ │││└────< 0x100069e7      0f8450ffffff   je 0x1000693d
│ │││ ╎ │   0x100069ed      c7000c000000   mov dword [eax], 0xc        ; [0xc:4]=-1 ; 12
│ │││ └───< 0x100069f3      e945ffffff     jmp 0x1000693d
..
  │││   │   ; CALL XREF from fcn.10006901 @ 0x10006999(x)
│ │││   │   ; CODE XREF from fcn.10006901 @ 0x100069d1(x)
│ └───────> 0x10006a06      3bdf           cmp ebx, edi
│  ││  ┌──< 0x10006a08      750d           jne 0x10006a17
│  ││  ││   0x10006a0a      8b4510         mov eax, dword [arg_10h]
│  ││  ││   0x10006a0d      3bc7           cmp eax, edi
│  ││ ┌───< 0x10006a0f      7406           je 0x10006a17
│  ││ │││   0x10006a11      c7000c000000   mov dword [eax], 0xc        ; [0xc:4]=-1 ; 12
│  ││ │││   ; CODE XREFS from fcn.10006901 @ 0x100069b4(x), 0x100069c9(x), 0x10006a08(x), 0x10006a0f(x)
│  └──└└└─> 0x10006a17      8bc3           mov eax, ebx
│   │       ; CODE XREF from fcn.10006901 @ 0x1000693f(x)
│   └─────> 0x10006a19      e8dbd3ffff     call fcn.10003df9
└           0x10006a1e      c3             ret
=== FUNCTION 0x10006a1f fcn.10006a1f ===
            ; CALL XREF from fcn.100030d4 @ 0x100030e3(x)
┌ 524: fcn.10006a1f (int32_t arg_8h, int32_t arg_ch);
│ `- args(sp[0x8..0xc]) vars(3:sp[0x4..0x20])
│           0x10006a1f      6a10           push 0x10                   ; 16
│           0x10006a21      6870c70010     push 0x1000c770
│           0x10006a26      e889d3ffff     call fcn.10003db4
│           0x10006a2b      8b5d08         mov ebx, dword [arg_8h]
│           0x10006a2e      85db           test ebx, ebx
│       ┌─< 0x10006a30      750e           jne 0x10006a40
│       │   0x10006a32      ff750c         push dword [arg_ch]
│       │   0x10006a35      e8fdfdffff     call fcn.10006837
│       │   0x10006a3a      59             pop ecx
│      ┌──< 0x10006a3b      e9cc010000     jmp 0x10006c0c
│      ││   ; CODE XREF from fcn.10006a1f @ 0x10006a30(x)
│      │└─> 0x10006a40      8b750c         mov esi, dword [arg_ch]
│      │    0x10006a43      85f6           test esi, esi
│      │┌─< 0x10006a45      750c           jne 0x10006a53
│      ││   0x10006a47      53             push ebx
│      ││   0x10006a48      e868c5ffff     call fcn.10002fb5
│      ││   0x10006a4d      59             pop ecx
│     ┌───< 0x10006a4e      e9b7010000     jmp 0x10006c0a
│     │││   ; CODE XREF from fcn.10006a1f @ 0x10006a45(x)
│     ││└─> 0x10006a53      833dac0901..   cmp dword [0x100109ac], 3   ; [0x100109ac:4]=0
│     ││┌─< 0x10006a5a      0f8593010000   jne 0x10006bf3
│     │││   ; CODE XREF from fcn.10006a1f @ 0x10006b88(x)
│    ┌────> 0x10006a60      33ff           xor edi, edi
│    ╎│││   0x10006a62      897de4         mov dword [var_1ch], edi
│    ╎│││   0x10006a65      83fee0         cmp esi, 0xffffffe0
│   ┌─────< 0x10006a68      0f878a010000   ja 0x10006bf8
│   │╎│││   0x10006a6e      6a04           push 4                      ; 4
│   │╎│││   0x10006a70      e87cf2ffff     call fcn.10005cf1
│   │╎│││   0x10006a75      59             pop ecx
│   │╎│││   0x10006a76      897dfc         mov dword [var_4h], edi
│   │╎│││   0x10006a79      53             push ebx
│   │╎│││   0x10006a7a      e8a5f2ffff     call fcn.10005d24
│   │╎│││   0x10006a7f      59             pop ecx
│   │╎│││   0x10006a80      8945e0         mov dword [var_20h], eax
│   │╎│││   0x10006a83      3bc7           cmp eax, edi
│  ┌──────< 0x10006a85      0f849e000000   je 0x10006b29
│  ││╎│││   0x10006a8b      3b3574f90010   cmp esi, dword [0x1000f974] ; [0x1000f974:4]=0
│ ┌───────< 0x10006a91      7749           ja 0x10006adc
│ │││╎│││   0x10006a93      56             push esi                    ; uint32_t arg_fh
│ │││╎│││   0x10006a94      53             push ebx                    ; int32_t arg_ch
│ │││╎│││   0x10006a95      50             push eax                    ; int32_t arg_8h
│ │││╎│││   0x10006a96      e887f7ffff     call fcn.10006222
│ │││╎│││   0x10006a9b      83c40c         add esp, 0xc
│ │││╎│││   0x10006a9e      85c0           test eax, eax
│ ────────< 0x10006aa0      7405           je 0x10006aa7
│ │││╎│││   0x10006aa2      895de4         mov dword [var_1ch], ebx
│ ────────< 0x10006aa5      eb35           jmp 0x10006adc
│ │││╎│││   ; CODE XREF from fcn.10006a1f @ 0x10006aa0(x)
│ ────────> 0x10006aa7      56             push esi                    ; int32_t arg_8h
│ │││╎│││   0x10006aa8      e856faffff     call fcn.10006503
│ │││╎│││   0x10006aad      59             pop ecx
│ │││╎│││   0x10006aae      8945e4         mov dword [var_1ch], eax
│ │││╎│││   0x10006ab1      3bc7           cmp eax, edi
│ ────────< 0x10006ab3      7427           je 0x10006adc
│ │││╎│││   0x10006ab5      8b43fc         mov eax, dword [ebx - 4]
│ │││╎│││   0x10006ab8      48             dec eax
│ │││╎│││   0x10006ab9      3bc6           cmp eax, esi
│ ────────< 0x10006abb      7202           jb 0x10006abf
│ │││╎│││   0x10006abd      8bc6           mov eax, esi
│ │││╎│││   ; CODE XREF from fcn.10006a1f @ 0x10006abb(x)
│ ────────> 0x10006abf      50             push eax                    ; int32_t arg_10h
│ │││╎│││   0x10006ac0      53             push ebx                    ; int32_t arg_ch
│ │││╎│││   0x10006ac1      ff75e4         push dword [var_1ch]        ; int32_t arg_8h
│ │││╎│││   0x10006ac4      e8e7090000     call fcn.100074b0
│ │││╎│││   0x10006ac9      53             push ebx
│ │││╎│││   0x10006aca      e855f2ffff     call fcn.10005d24
│ │││╎│││   0x10006acf      8945e0         mov dword [var_20h], eax
│ │││╎│││   0x10006ad2      53             push ebx
│ │││╎│││   0x10006ad3      50             push eax
│ │││╎│││   0x10006ad4      e87bf2ffff     call fcn.10005d54
│ │││╎│││   0x10006ad9      83c418         add esp, 0x18
│ │││╎│││   ; CODE XREFS from fcn.10006a1f @ 0x10006a91(x), 0x10006aa5(x), 0x10006ab3(x)
│ └───────> 0x10006adc      397de4         cmp dword [var_1ch], edi
│ ┌───────< 0x10006adf      7548           jne 0x10006b29
│ │││╎│││   0x10006ae1      3bf7           cmp esi, edi
│ ────────< 0x10006ae3      7506           jne 0x10006aeb
│ │││╎│││   0x10006ae5      33f6           xor esi, esi
│ │││╎│││   0x10006ae7      46             inc esi
│ │││╎│││   0x10006ae8      89750c         mov dword [arg_ch], esi
│ │││╎│││   ; CODE XREF from fcn.10006a1f @ 0x10006ae3(x)
│ ────────> 0x10006aeb      83c60f         add esi, 0xf                ; 15
│ │││╎│││   0x10006aee      83e6f0         and esi, 0xfffffff0         ; 4294967280
│ │││╎│││   0x10006af1      89750c         mov dword [arg_ch], esi
│ │││╎│││   0x10006af4      56             push esi                    ; SIZE_T dwBytes
│ │││╎│││   0x10006af5      57             push edi                    ; DWORD dwFlags
│ │││╎│││   0x10006af6      ff3594f30010   push dword [0x1000f394]     ; HANDLE hHeap
│ │││╎│││   0x10006afc      ff15e0b00010   call dword [sym.imp.KERNEL32.dll_HeapAlloc] ; 0x1000b0e0 ; LPVOID HeapAlloc(HANDLE hHeap, DWORD dwFlags, SIZE_T dwBytes)
│ │││╎│││   0x10006b02      8945e4         mov dword [var_1ch], eax
│ │││╎│││   0x10006b05      3bc7           cmp eax, edi
│ ────────< 0x10006b07      7420           je 0x10006b29
│ │││╎│││   0x10006b09      8b43fc         mov eax, dword [ebx - 4]
│ │││╎│││   0x10006b0c      48             dec eax
│ │││╎│││   0x10006b0d      3bc6           cmp eax, esi
│ ────────< 0x10006b0f      7202           jb 0x10006b13
│ │││╎│││   0x10006b11      8bc6           mov eax, esi
│ │││╎│││   ; CODE XREF from fcn.10006a1f @ 0x10006b0f(x)
│ ────────> 0x10006b13      50             push eax                    ; int32_t arg_10h
│ │││╎│││   0x10006b14      53             push ebx                    ; int32_t arg_ch
│ │││╎│││   0x10006b15      ff75e4         push dword [var_1ch]        ; int32_t arg_8h
│ │││╎│││   0x10006b18      e893090000     call fcn.100074b0
│ │││╎│││   0x10006b1d      53             push ebx
│ │││╎│││   0x10006b1e      ff75e0         push dword [var_20h]
│ │││╎│││   0x10006b21      e82ef2ffff     call fcn.10005d54
│ │││╎│││   0x10006b26      83c414         add esp, 0x14
│ │││╎│││   ; CODE XREFS from fcn.10006a1f @ 0x10006a85(x), 0x10006adf(x), 0x10006b07(x)
│ └└──────> 0x10006b29      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294
│   │╎│││   0x10006b30      e82e000000     call fcn.10006b63
│   │╎│││   0x10006b35      837de000       cmp dword [var_20h], 0
│  ┌──────< 0x10006b39      7531           jne 0x10006b6c
│  ││╎│││   0x10006b3b      85f6           test esi, esi
│ ┌───────< 0x10006b3d      7501           jne 0x10006b40
│ │││╎│││   0x10006b3f      46             inc esi
│ │││╎│││   ; CODE XREF from fcn.10006a1f @ 0x10006b3d(x)
│ └───────> 0x10006b40      83c60f         add esi, 0xf                ; 15
│  ││╎│││   0x10006b43      83e6f0         and esi, 0xfffffff0         ; 4294967280
│  ││╎│││   0x10006b46      89750c         mov dword [arg_ch], esi
│  ││╎│││   0x10006b49      56             push esi                    ; SIZE_T dwBytes
│  ││╎│││   0x10006b4a      53             push ebx                    ; LPVOID lpMem
│  ││╎│││   0x10006b4b      6a00           push 0                      ; DWORD dwFlags
│  ││╎│││   0x10006b4d      ff3594f30010   push dword [0x1000f394]     ; HANDLE hHeap
│  ││╎│││   0x10006b53      ff15e8b00010   call dword [sym.imp.KERNEL32.dll_HeapReAlloc] ; 0x1000b0e8 ; LPVOID HeapReAlloc(HANDLE hHeap, DWORD dwFlags, LPVOID lpMem, SIZE_T dwBytes)
│  ││╎│││   0x10006b59      8bf8           mov edi, eax
│ ┌───────< 0x10006b5b      eb12           jmp 0x10006b6f
..
  │││╎│││   ; CALL XREF from fcn.10006a1f @ 0x10006b30(x)
│ │││╎│││   ; CODE XREF from fcn.10006a1f @ 0x10006b39(x)
│ │└──────> 0x10006b6c      8b7de4         mov edi, dword [var_1ch]
│ │ │╎│││   ; CODE XREF from fcn.10006a1f @ 0x10006b5b(x)
│ └───────> 0x10006b6f      85ff           test edi, edi
│  ┌──────< 0x10006b71      0f85bf000000   jne 0x10006c36
│  ││╎│││   0x10006b77      393d90f80010   cmp dword [0x1000f890], edi ; [0x1000f890:4]=0
│ ┌───────< 0x10006b7d      742c           je 0x10006bab
│ │││╎│││   0x10006b7f      56             push esi                    ; int32_t arg_8h
│ │││╎│││   0x10006b80      e830080000     call fcn.100073b5
│ │││╎│││   0x10006b85      59             pop ecx
│ │││╎│││   0x10006b86      85c0           test eax, eax
│ │││└────< 0x10006b88      0f85d2feffff   jne 0x10006a60
│ │││ │││   0x10006b8e      e89bafffff     call fcn.10001b2e
│ │││ │││   0x10006b93      397de0         cmp dword [var_20h], edi
│ │││┌────< 0x10006b96      756c           jne 0x10006c04
│ │││││││   ; CODE XREF from fcn.10006a1f @ 0x10006c17(x)
│ ────────> 0x10006b98      8bf0           mov esi, eax
│ │││││││   0x10006b9a      ff1514b00010   call dword [sym.imp.KERNEL32.dll_GetLastError] ; 0x1000b014 ; DWORD GetLastError(void)
│ │││││││   0x10006ba0      50             push eax
│ │││││││   0x10006ba1      e846afffff     call fcn.10001aec
│ │││││││   0x10006ba6      59             pop ecx
│ │││││││   0x10006ba7      8906           mov dword [esi], eax
│ ────────< 0x10006ba9      eb5f           jmp 0x10006c0a
│ │││││││   ; CODE XREF from fcn.10006a1f @ 0x10006b7d(x)
│ └───────> 0x10006bab      85ff           test edi, edi
│ ┌───────< 0x10006bad      0f8583000000   jne 0x10006c36
│ │││││││   0x10006bb3      e876afffff     call fcn.10001b2e
│ │││││││   0x10006bb8      397de0         cmp dword [var_20h], edi
│ ────────< 0x10006bbb      7468           je 0x10006c25
│ │││││││   0x10006bbd      c7000c000000   mov dword [eax], 0xc        ; [0xc:4]=-1 ; 12
│ ────────< 0x10006bc3      eb71           jmp 0x10006c36
│ │││││││   ; CODE XREF from fcn.10006a1f @ 0x10006bf6(x)
│ ────────> 0x10006bc5      85f6           test esi, esi
│ ────────< 0x10006bc7      7501           jne 0x10006bca
│ │││││││   0x10006bc9      46             inc esi
│ │││││││   ; CODE XREF from fcn.10006a1f @ 0x10006bc7(x)
│ ────────> 0x10006bca      56             push esi                    ; SIZE_T dwBytes
│ │││││││   0x10006bcb      53             push ebx                    ; LPVOID lpMem
│ │││││││   0x10006bcc      6a00           push 0                      ; DWORD dwFlags
│ │││││││   0x10006bce      ff3594f30010   push dword [0x1000f394]     ; HANDLE hHeap
│ │││││││   0x10006bd4      ff15e8b00010   call dword [sym.imp.KERNEL32.dll_HeapReAlloc] ; 0x1000b0e8 ; LPVOID HeapReAlloc(HANDLE hHeap, DWORD dwFlags, LPVOID lpMem, SIZE_T dwBytes)
│ │││││││   0x10006bda      8bf8           mov edi, eax
│ │││││││   0x10006bdc      85ff           test edi, edi
│ ────────< 0x10006bde      7556           jne 0x10006c36
│ │││││││   0x10006be0      390590f80010   cmp dword [0x1000f890], eax ; [0x1000f890:4]=0
│ ────────< 0x10006be6      7434           je 0x10006c1c
│ │││││││   0x10006be8      56             push esi                    ; int32_t arg_8h
│ │││││││   0x10006be9      e8c7070000     call fcn.100073b5
│ │││││││   0x10006bee      59             pop ecx
│ │││││││   0x10006bef      85c0           test eax, eax
│ ────────< 0x10006bf1      741f           je 0x10006c12
│ │││││││   ; CODE XREF from fcn.10006a1f @ 0x10006a5a(x)
│ ││││││└─> 0x10006bf3      83fee0         cmp esi, 0xffffffe0
│ ────────< 0x10006bf6      76cd           jbe 0x10006bc5
│ ││││││    ; CODE XREF from fcn.10006a1f @ 0x10006a68(x)
│ ││└─────> 0x10006bf8      56             push esi                    ; int32_t arg_8h
│ ││ │││    0x10006bf9      e8b7070000     call fcn.100073b5
│ ││ │││    0x10006bfe      59             pop ecx
│ ││ │││    0x10006bff      e82aafffff     call fcn.10001b2e
│ ││ │││    ; CODE XREF from fcn.10006a1f @ 0x10006b96(x)
│ ││ └────> 0x10006c04      c7000c000000   mov dword [eax], 0xc        ; [0xc:4]=-1 ; 12
│ ││  ││    ; CODE XREFS from fcn.10006a1f @ 0x10006a4e(x), 0x10006ba9(x)
│ ────└───> 0x10006c0a      33c0           xor eax, eax
│ ││   │    ; CODE XREFS from fcn.10006a1f @ 0x10006a3b(x), 0x10006c38(x)
│ ││   └┌─> 0x10006c0c      e8e8d1ffff     call fcn.10003df9
│ ││    ╎   0x10006c11      c3             ret
│ ││    ╎   ; CODE XREF from fcn.10006a1f @ 0x10006bf1(x)
│ ────────> 0x10006c12      e817afffff     call fcn.10001b2e
│ ────────< 0x10006c17      e97cffffff     jmp 0x10006b98
│ ││    ╎   ; CODE XREF from fcn.10006a1f @ 0x10006be6(x)
│ ────────> 0x10006c1c      85ff           test edi, edi
│ ││   ┌──< 0x10006c1e      7516           jne 0x10006c36
│ ││   │╎   0x10006c20      e809afffff     call fcn.10001b2e
│ ││   │╎   ; CODE XREF from fcn.10006a1f @ 0x10006bbb(x)
│ ────────> 0x10006c25      8bf0           mov esi, eax
│ ││   │╎   0x10006c27      ff1514b00010   call dword [sym.imp.KERNEL32.dll_GetLastError] ; 0x1000b014 ; DWORD GetLastError(void)
│ ││   │╎   0x10006c2d      50             push eax
│ ││   │╎   0x10006c2e      e8b9aeffff     call fcn.10001aec
│ ││   │╎   0x10006c33      8906           mov dword [esi], eax
│ ││   │╎   0x10006c35      59             pop ecx
│ ││   │╎   ; CODE XREFS from fcn.10006a1f @ 0x10006b71(x), 0x10006bad(x), 0x10006bc3(x), 0x10006bde(x), 0x10006c1e(x)
│ └└───└──> 0x10006c36      8bc7           mov eax, edi
└       └─< 0x10006c38      ebd2           jmp 0x10006c0c
=== FUNCTION 0x1000317b fcn.1000317b ===
            ; CALL XREF from fcn.100031a6 @ 0x100031ae(x)
┌ 43: fcn.1000317b (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x1000317b      8bff           mov edi, edi
│           0x1000317d      55             push ebp
│           0x1000317e      8bec           mov ebp, esp
│           0x10003180      6810b20010     push str.mscoree.dll        ; 0x1000b210 ; "mscoree.dll" ; LPCWSTR lpModuleName
│           0x10003185      ff1540b00010   call dword [sym.imp.KERNEL32.dll_GetModuleHandleW] ; 0x1000b040 ; HMODULE GetModuleHandleW(LPCWSTR lpModuleName)
│           0x1000318b      85c0           test eax, eax
│       ┌─< 0x1000318d      7415           je 0x100031a4
│       │   0x1000318f      6800b20010     push str.CorExitProcess     ; 0x1000b200 ; "CorExitProcess" ; LPCSTR lpProcName
│       │   0x10003194      50             push eax                    ; HMODULE hModule
│       │   0x10003195      ff1544b00010   call dword [sym.imp.KERNEL32.dll_GetProcAddress] ; 0x1000b044 ; FARPROC GetProcAddress(HMODULE hModule, LPCSTR lpProcName)
│       │   0x1000319b      85c0           test eax, eax
│      ┌──< 0x1000319d      7405           je 0x100031a4
│      ││   0x1000319f      ff7508         push dword [arg_8h]
│      ││   0x100031a2      ffd0           call eax
│      ││   ; CODE XREFS from fcn.1000317b @ 0x1000318d(x), 0x1000319d(x)
│      └└─> 0x100031a4      5d             pop ebp
└           0x100031a5      c3             ret
=== FUNCTION 0x10007000 fcn.10007000 ===
            ; CALL XREFS from fcn.10003211 @ 0x10003224(x), 0x1000327c(x)
            ; CALL XREF from fcn.10003df9 @ +0x10f(x)
┌ 166: fcn.10007000 ();
│ afv: vars(6:sp[0xc..0x3c])
│           0x10007000      8bff           mov edi, edi
│           0x10007002      55             push ebp
│           0x10007003      8bec           mov ebp, esp
│           0x10007005      6afe           push 0xfffffffffffffffe
│           0x10007007      68b0c70010     push 0x1000c7b0
│           0x1000700c      68103e0010     push 0x10003e10             ; '\x10>'
│           0x10007011      64a100000000   mov eax, dword fs:[0]
│           0x10007017      50             push eax
│           0x10007018      83ec08         sub esp, 8
│           0x1000701b      53             push ebx
│           0x1000701c      56             push esi
│           0x1000701d      57             push edi
│           0x1000701e      a100e00010     mov eax, dword [section..data] ; [0x1000e000:4]=0xbb40e64e ; "N\xe6@\xbb\xb1\x19\xbfD\x01"
│           0x10007023      3145f8         xor dword [var_8h], eax
│           0x10007026      33c5           xor eax, ebp
│           0x10007028      50             push eax
│           0x10007029      8d45f0         lea eax, [var_10h]
│           0x1000702c      64a300000000   mov dword fs:[0], eax
│           0x10007032      8965e8         mov dword [var_18h], esp
│           0x10007035      c745fc0000..   mov dword [var_4h], 0
│           0x1000703c      6800000010     push 0x10000000             ; int32_t arg_8h
│           0x10007041      e81affffff     call fcn.10006f60
│           0x10007046      83c404         add esp, 4
│           0x10007049      85c0           test eax, eax
│       ┌─< 0x1000704b      7455           je 0x100070a2
│       │   0x1000704d      8b4508         mov eax, dword [var_8h_2]
│       │   0x10007050      2d00000010     sub eax, 0x10000000
│       │   0x10007055      50             push eax                    ; int32_t arg_ch
│       │   0x10007056      6800000010     push 0x10000000             ; int32_t arg_8h
│       │   0x1000705b      e840ffffff     call fcn.10006fa0
│       │   0x10007060      83c408         add esp, 8
│       │   0x10007063      85c0           test eax, eax
│      ┌──< 0x10007065      743b           je 0x100070a2
│      ││   0x10007067      8b4024         mov eax, dword [eax + 0x24]
│      ││   0x1000706a      c1e81f         shr eax, 0x1f
│      ││   0x1000706d      f7d0           not eax
│      ││   0x1000706f      83e001         and eax, 1
│      ││   0x10007072      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294
│      ││   0x10007079      8b4df0         mov ecx, dword [var_10h_2]
│      ││   0x1000707c      64890d0000..   mov dword fs:[0], ecx
│      ││   0x10007083      59             pop ecx
│      ││   0x10007084      5f             pop edi
│      ││   0x10007085      5e             pop esi
│      ││   0x10007086      5b             pop ebx
│      ││   0x10007087      8be5           mov esp, ebp
│      ││   0x10007089      5d             pop ebp
│      ││   0x1000708a      c3             ret
..
│      ││   ; CODE XREFS from fcn.10007000 @ 0x1000704b(x), 0x10007065(x)
│      └└─> 0x100070a2      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294
│           0x100070a9      33c0           xor eax, eax
│           0x100070ab      8b4df0         mov ecx, dword [var_10h_2]
│           0x100070ae      64890d0000..   mov dword fs:[0], ecx
│           0x100070b5      59             pop ecx
│           0x100070b6      5f             pop edi
│           0x100070b7      5e             pop esi
│           0x100070b8      5b             pop ebx
│           0x100070b9      8be5           mov esp, ebp
│           0x100070bb      5d             pop ebp
└           0x100070bc      c3             ret
=== FUNCTION 0x10006f60 fcn.10006f60 ===
            ; CALL XREF from fcn.10007000 @ 0x10007041(x)
┌ 53: fcn.10006f60 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10006f60      8bff           mov edi, edi
│           0x10006f62      55             push ebp
│           0x10006f63      8bec           mov ebp, esp
│           0x10006f65      8b4d08         mov ecx, dword [arg_8h]
│           0x10006f68      b84d5a0000     mov eax, 0x5a4d             ; 'MZ'
│           0x10006f6d      663901         cmp word [ecx], ax
│       ┌─< 0x10006f70      7404           je 0x10006f76
│       │   ; CODE XREF from fcn.10006f60 @ 0x10006f81(x)
│      ┌──> 0x10006f72      33c0           xor eax, eax
│      ╎│   0x10006f74      5d             pop ebp
│      ╎│   0x10006f75      c3             ret
│      ╎│   ; CODE XREF from fcn.10006f60 @ 0x10006f70(x)
│      ╎└─> 0x10006f76      8b413c         mov eax, dword [ecx + 0x3c]
│      ╎    0x10006f79      03c1           add eax, ecx
│      ╎    0x10006f7b      813850450000   cmp dword [eax], 0x4550     ; 'PE'
│      └──< 0x10006f81      75ef           jne 0x10006f72
│           0x10006f83      33d2           xor edx, edx
│           0x10006f85      b90b010000     mov ecx, 0x10b              ; 267
│           0x10006f8a      66394818       cmp word [eax + 0x18], cx
│           0x10006f8e      0f94c2         sete dl
│           0x10006f91      8bc2           mov eax, edx
│           0x10006f93      5d             pop ebp
└           0x10006f94      c3             ret
=== FUNCTION 0x10006fa0 fcn.10006fa0 ===
            ; CALL XREF from fcn.10007000 @ 0x1000705b(x)
┌ 68: fcn.10006fa0 (int32_t arg_8h, int32_t arg_ch);
│ `- args(sp[0x4..0x8])
│           0x10006fa0      8bff           mov edi, edi
│           0x10006fa2      55             push ebp
│           0x10006fa3      8bec           mov ebp, esp
│           0x10006fa5      8b4508         mov eax, dword [arg_8h]
│           0x10006fa8      8b483c         mov ecx, dword [eax + 0x3c]
│           0x10006fab      03c8           add ecx, eax
│           0x10006fad      0fb74114       movzx eax, word [ecx + 0x14]
│           0x10006fb1      53             push ebx
│           0x10006fb2      56             push esi
│           0x10006fb3      0fb77106       movzx esi, word [ecx + 6]
│           0x10006fb7      33d2           xor edx, edx
│           0x10006fb9      57             push edi
│           0x10006fba      8d440818       lea eax, [eax + ecx + 0x18]
│           0x10006fbe      85f6           test esi, esi
│       ┌─< 0x10006fc0      761b           jbe 0x10006fdd
│       │   0x10006fc2      8b7d0c         mov edi, dword [arg_ch]
│       │   ; CODE XREF from fcn.10006fa0 @ 0x10006fdb(x)
│      ┌──> 0x10006fc5      8b480c         mov ecx, dword [eax + 0xc]
│      ╎│   0x10006fc8      3bf9           cmp edi, ecx
│     ┌───< 0x10006fca      7209           jb 0x10006fd5
│     │╎│   0x10006fcc      8b5808         mov ebx, dword [eax + 8]
│     │╎│   0x10006fcf      03d9           add ebx, ecx
│     │╎│   0x10006fd1      3bfb           cmp edi, ebx
│    ┌────< 0x10006fd3      720a           jb 0x10006fdf
│    ││╎│   ; CODE XREF from fcn.10006fa0 @ 0x10006fca(x)
│    │└───> 0x10006fd5      42             inc edx
│    │ ╎│   0x10006fd6      83c028         add eax, 0x28               ; 40
│    │ ╎│   0x10006fd9      3bd6           cmp edx, esi
│    │ └──< 0x10006fdb      72e8           jb 0x10006fc5
│    │  │   ; CODE XREF from fcn.10006fa0 @ 0x10006fc0(x)
│    │  └─> 0x10006fdd      33c0           xor eax, eax
│    │      ; CODE XREF from fcn.10006fa0 @ 0x10006fd3(x)
│    └────> 0x10006fdf      5f             pop edi
│           0x10006fe0      5e             pop esi
│           0x10006fe1      5b             pop ebx
│           0x10006fe2      5d             pop ebp
└           0x10006fe3      c3             ret
=== FUNCTION 0x1000588a fcn.1000588a ===
            ; CALL XREF from fcn.10003211 @ 0x10003238(x)
┌ 33: fcn.1000588a ();
│           0x1000588a      8bff           mov edi, edi
│           0x1000588c      56             push esi
│           0x1000588d      57             push edi
│           0x1000588e      33ff           xor edi, edi
│           ; CODE XREF from fcn.1000588a @ 0x100058a6(x)
│       ┌─> 0x10005890      8db780ea0010   lea esi, [edi + 0x1000ea80]
│       ╎   0x10005896      ff36           push dword [esi]
│       ╎   0x10005898      e80dd1ffff     call fcn.100029aa
│       ╎   0x1000589d      83c704         add edi, 4
│       ╎   0x100058a0      59             pop ecx
│       ╎   0x100058a1      8906           mov dword [esi], eax
│       ╎   0x100058a3      83ff28         cmp edi, 0x28               ; '(' ; 40
│       └─< 0x100058a6      72e8           jb 0x10005890
│           0x100058a8      5f             pop edi
│           0x100058a9      5e             pop esi
└           0x100058aa      c3             ret
=== FUNCTION 0x100031ed fcn.100031ed ===
            ; CALL XREF from fcn.10003211 @ 0x10003247(x)
┌ 36: fcn.100031ed (int32_t arg_8h, uint32_t arg_ch);
│ `- args(sp[0x4..0x8])
│           0x100031ed      8bff           mov edi, edi
│           0x100031ef      55             push ebp
│           0x100031f0      8bec           mov ebp, esp
│           0x100031f2      56             push esi
│           0x100031f3      8b7508         mov esi, dword [arg_8h]
│           0x100031f6      33c0           xor eax, eax
│       ┌─< 0x100031f8      eb0f           jmp 0x10003209
│       │   ; CODE XREF from fcn.100031ed @ 0x1000320c(x)
│      ┌──> 0x100031fa      85c0           test eax, eax
│     ┌───< 0x100031fc      7510           jne 0x1000320e
│     │╎│   0x100031fe      8b0e           mov ecx, dword [esi]
│     │╎│   0x10003200      85c9           test ecx, ecx
│    ┌────< 0x10003202      7402           je 0x10003206
│    ││╎│   0x10003204      ffd1           call ecx
│    ││╎│   ; CODE XREF from fcn.100031ed @ 0x10003202(x)
│    └────> 0x10003206      83c604         add esi, 4
│     │╎│   ; CODE XREF from fcn.100031ed @ 0x100031f8(x)
│     │╎└─> 0x10003209      3b750c         cmp esi, dword [arg_ch]
│     │└──< 0x1000320c      72ec           jb 0x100031fa
│     │     ; CODE XREF from fcn.100031ed @ 0x100031fc(x)
│     └───> 0x1000320e      5e             pop esi
│           0x1000320f      5d             pop ebp
└           0x10003210      c3             ret
=== FUNCTION 0x10006f45 fcn.10006f45 ===
            ; CALL XREF from fcn.10003211 @ 0x10003257(x)
┌ 23: fcn.10006f45 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10006f45      8bff           mov edi, edi
│           0x10006f47      55             push ebp
│           0x10006f48      8bec           mov ebp, esp
│           0x10006f4a      ff7508         push dword [arg_8h]         ; int32_t arg_8h
│           0x10006f4d      e8b7ffffff     call fcn.10006f09
│           0x10006f52      f7d8           neg eax
│           0x10006f54      1bc0           sbb eax, eax
│           0x10006f56      f7d8           neg eax
│           0x10006f58      59             pop ecx
│           0x10006f59      48             dec eax
│           0x10006f5a      5d             pop ebp
└           0x10006f5b      c3             ret
=== FUNCTION 0x10006f09 fcn.10006f09 ===
            ; CALL XREF from fcn.10006f45 @ 0x10006f4d(x)
┌ 54: fcn.10006f09 (int32_t arg_8h);
│ `- args(sp[0x8..0x8]) vars(2:sp[0x4..0x1c])
│           0x10006f09      6a0c           push 0xc                    ; 12
│           0x10006f0b      6890c70010     push 0x1000c790
│           0x10006f10      e89fceffff     call fcn.10003db4
│           0x10006f15      e8a4c2ffff     call fcn.100031be
│           0x10006f1a      8365fc00       and dword [var_4h], 0
│           0x10006f1e      ff7508         push dword [arg_8h]         ; int32_t arg_8h
│           0x10006f21      e8f8feffff     call fcn.10006e1e
│           0x10006f26      59             pop ecx
│           0x10006f27      8945e4         mov dword [var_1ch], eax
│           0x10006f2a      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294
│           0x10006f31      e809000000     call fcn.10006f3f
│           0x10006f36      8b45e4         mov eax, dword [var_1ch]
│           0x10006f39      e8bbceffff     call fcn.10003df9
└           0x10006f3e      c3             ret
=== FUNCTION 0x100031be fcn.100031be ===
            ; CALL XREF from fcn.10006f09 @ 0x10006f15(x)
┌ 9: fcn.100031be ();
│           0x100031be      6a08           push 8                      ; 8
│           0x100031c0      e82c2b0000     call fcn.10005cf1
│           0x100031c5      59             pop ecx
└           0x100031c6      c3             ret
=== FUNCTION 0x10006e1e fcn.10006e1e ===
            ; CALL XREF from fcn.10006f09 @ 0x10006f21(x)
┌ 186: fcn.10006e1e (int32_t arg_8h);
│ `- args(sp[0x4..0x4]) vars(1:sp[0x8..0x8])
│           0x10006e1e      8bff           mov edi, edi
│           0x10006e20      55             push ebp
│           0x10006e21      8bec           mov ebp, esp
│           0x10006e23      51             push ecx
│           0x10006e24      53             push ebx
│           0x10006e25      56             push esi
│           0x10006e26      57             push edi
│           0x10006e27      ff35c80a0110   push dword [0x10010ac8]
│           0x10006e2d      e8f3bbffff     call fcn.10002a25
│           0x10006e32      ff35c40a0110   push dword [0x10010ac4]
│           0x10006e38      8bf8           mov edi, eax
│           0x10006e3a      897dfc         mov dword [var_4h], edi
│           0x10006e3d      e8e3bbffff     call fcn.10002a25
│           0x10006e42      8bf0           mov esi, eax
│           0x10006e44      59             pop ecx
│           0x10006e45      59             pop ecx
│           0x10006e46      3bf7           cmp esi, edi
│       ┌─< 0x10006e48      0f8283000000   jb 0x10006ed1
│       │   0x10006e4e      8bde           mov ebx, esi
│       │   0x10006e50      2bdf           sub ebx, edi
│       │   0x10006e52      8d4304         lea eax, [ebx + 4]
│       │   0x10006e55      83f804         cmp eax, 4                  ; 4
│      ┌──< 0x10006e58      7277           jb 0x10006ed1
│      ││   0x10006e5a      57             push edi                    ; int32_t arg_8h
│      ││   0x10006e5b      e825250000     call fcn.10009385
│      ││   0x10006e60      8bf8           mov edi, eax
│      ││   0x10006e62      8d4304         lea eax, [ebx + 4]
│      ││   0x10006e65      59             pop ecx
│      ││   0x10006e66      3bf8           cmp edi, eax
│     ┌───< 0x10006e68      7348           jae 0x10006eb2
│     │││   0x10006e6a      b800080000     mov eax, 0x800              ; 2048
│     │││   0x10006e6f      3bf8           cmp edi, eax
│    ┌────< 0x10006e71      7302           jae 0x10006e75
│    ││││   0x10006e73      8bc7           mov eax, edi
│    ││││   ; CODE XREF from fcn.10006e1e @ 0x10006e71(x)
│    └────> 0x10006e75      03c7           add eax, edi
│     │││   0x10006e77      3bc7           cmp eax, edi
│    ┌────< 0x10006e79      720f           jb 0x10006e8a
│    ││││   0x10006e7b      50             push eax                    ; uint32_t arg_ch
│    ││││   0x10006e7c      ff75fc         push dword [var_4h]         ; int32_t arg_8h
│    ││││   0x10006e7f      e850c2ffff     call fcn.100030d4
│    ││││   0x10006e84      59             pop ecx
│    ││││   0x10006e85      59             pop ecx
│    ││││   0x10006e86      85c0           test eax, eax
│   ┌─────< 0x10006e88      7516           jne 0x10006ea0
│   │││││   ; CODE XREF from fcn.10006e1e @ 0x10006e79(x)
│   │└────> 0x10006e8a      8d4710         lea eax, [edi + 0x10]
│   │ │││   0x10006e8d      3bc7           cmp eax, edi
│   │┌────< 0x10006e8f      7240           jb 0x10006ed1
│   │││││   0x10006e91      50             push eax                    ; uint32_t arg_ch
│   │││││   0x10006e92      ff75fc         push dword [var_4h]         ; int32_t arg_8h
│   │││││   0x10006e95      e83ac2ffff     call fcn.100030d4
│   │││││   0x10006e9a      59             pop ecx
│   │││││   0x10006e9b      59             pop ecx
│   │││││   0x10006e9c      85c0           test eax, eax
│  ┌──────< 0x10006e9e      7431           je 0x10006ed1
│  ││││││   ; CODE XREF from fcn.10006e1e @ 0x10006e88(x)
│  │└─────> 0x10006ea0      c1fb02         sar ebx, 2
│  │ ││││   0x10006ea3      50             push eax
│  │ ││││   0x10006ea4      8d3498         lea esi, [eax + ebx*4]
│  │ ││││   0x10006ea7      e8febaffff     call fcn.100029aa
│  │ ││││   0x10006eac      59             pop ecx
│  │ ││││   0x10006ead      a3c80a0110     mov dword [0x10010ac8], eax ; [0x10010ac8:4]=0
│  │ ││││   ; CODE XREF from fcn.10006e1e @ 0x10006e68(x)
│  │ │└───> 0x10006eb2      ff7508         push dword [arg_8h]
│  │ │ ││   0x10006eb5      e8f0baffff     call fcn.100029aa
│  │ │ ││   0x10006eba      8906           mov dword [esi], eax
│  │ │ ││   0x10006ebc      83c604         add esi, 4
│  │ │ ││   0x10006ebf      56             push esi
│  │ │ ││   0x10006ec0      e8e5baffff     call fcn.100029aa
│  │ │ ││   0x10006ec5      59             pop ecx
│  │ │ ││   0x10006ec6      a3c40a0110     mov dword [0x10010ac4], eax ; [0x10010ac4:4]=0
│  │ │ ││   0x10006ecb      8b4508         mov eax, dword [arg_8h]
│  │ │ ││   0x10006ece      59             pop ecx
│  │ │┌───< 0x10006ecf      eb02           jmp 0x10006ed3
│  │ ││││   ; CODE XREFS from fcn.10006e1e @ 0x10006e48(x), 0x10006e58(x), 0x10006e8f(x), 0x10006e9e(x)
│  └─└─└└─> 0x10006ed1      33c0           xor eax, eax
│     │     ; CODE XREF from fcn.10006e1e @ 0x10006ecf(x)
│     └───> 0x10006ed3      5f             pop edi
│           0x10006ed4      5e             pop esi
│           0x10006ed5      5b             pop ebx
│           0x10006ed6      c9             leave
└           0x10006ed7      c3             ret
=== FUNCTION 0x10006f3f fcn.10006f3f ===
            ; CALL XREF from fcn.10006f09 @ 0x10006f31(x)
┌ 6: fcn.10006f3f ();
│           0x10006f3f      e883c2ffff     call fcn.100031c7
└           0x10006f44      c3             ret
=== FUNCTION 0x100031c7 fcn.100031c7 ===
            ; CALL XREF from fcn.10006f3f @ 0x10006f3f(x)
┌ 9: fcn.100031c7 ();
│           0x100031c7      6a08           push 8                      ; 8
│           0x100031c9      e8492a0000     call fcn.10005c17
│           0x100031ce      59             pop ecx
└           0x100031cf      c3             ret
=== FUNCTION 0x100031d0 fcn.100031d0 ===
            ; CALL XREF from fcn.10003211 @ 0x10003268(x)
            ; CALL XREFS from fcn.10003296 @ 0x1000336c(x), 0x1000337c(x)
┌ 29: fcn.100031d0 (uint32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x100031d0      8bff           mov edi, edi
│           0x100031d2      55             push ebp
│           0x100031d3      8bec           mov ebp, esp
│           0x100031d5      56             push esi
│           0x100031d6      8bf0           mov esi, eax
│       ┌─< 0x100031d8      eb0b           jmp 0x100031e5
│       │   ; CODE XREF from fcn.100031d0 @ 0x100031e8(x)
│      ┌──> 0x100031da      8b06           mov eax, dword [esi]
│      ╎│   0x100031dc      85c0           test eax, eax
│     ┌───< 0x100031de      7402           je 0x100031e2
│     │╎│   0x100031e0      ffd0           call eax
│     │╎│   ; CODE XREF from fcn.100031d0 @ 0x100031de(x)
│     └───> 0x100031e2      83c604         add esi, 4
│      ╎│   ; CODE XREF from fcn.100031d0 @ 0x100031d8(x)
│      ╎└─> 0x100031e5      3b7508         cmp esi, dword [arg_8h]
│      └──< 0x100031e8      72f0           jb 0x100031da
│           0x100031ea      5e             pop esi
│           0x100031eb      5d             pop ebp
└           0x100031ec      c3             ret
=== FUNCTION 0x100031a6 fcn.100031a6 ===
            ; CALL XREF from fcn.10003296 @ 0x100033a5(x)
            ; CALL XREF from fcn.10005c2e @ 0x10005c5b(x)
            ; CALL XREF from fcn.10006837 @ 0x1000686b(x)
┌ 23: fcn.100031a6 (UINT uExitCode);
│ `- args(sp[0x4..0x4])
│           0x100031a6      8bff           mov edi, edi
│           0x100031a8      55             push ebp
│           0x100031a9      8bec           mov ebp, esp
│           0x100031ab      ff7508         push dword [uExitCode]
│           0x100031ae      e8c8ffffff     call fcn.1000317b
│           0x100031b3      59             pop ecx
│           0x100031b4      ff7508         push dword [uExitCode]      ; UINT uExitCode
└           0x100031b7      ff156cb00010   call dword [sym.imp.KERNEL32.dll_ExitProcess] ; 0x1000b06c ; VOID ExitProcess(UINT uExitCode)
=== FUNCTION 0x10007346 fcn.10007346 ===
            ; CALL XREFS from fcn.10003435 @ 0x100035a8(x), 0x1000363e(x)
            ; CALL XREF from fcn.10005b75 @ 0x10005b9d(x)
            ; CALL XREF from fcn.10005c2e @ 0x10005ca6(x)
            ; CALL XREF from fcn.10007c0d @ 0x10007c57(x)
┌ 49: fcn.10007346 (LPCRITICAL_SECTION lpCriticalSection, DWORD dwSpinCount);
│ `- args(sp[0x8..0xc]) vars(2:sp[0x4..0x1c])
│           0x10007346      6a10           push 0x10                   ; 16
│           0x10007348      6810c80010     push 0x1000c810
│           0x1000734d      e862caffff     call fcn.10003db4
│           0x10007352      8365fc00       and dword [var_4h], 0
│           0x10007356      ff750c         push dword [dwSpinCount]    ; DWORD dwSpinCount
│           0x10007359      ff7508         push dword [lpCriticalSection] ; LPCRITICAL_SECTION lpCriticalSection
│           0x1000735c      ff15f0b00010   call dword [sym.imp.KERNEL32.dll_InitializeCriticalSectionAndSpinCount] ; 0x1000b0f0 ; BOOL InitializeCriticalSectionAndSpinCount(LPCRITICAL_SECTION lpCriticalSection, DWORD dwSpinCount)
│           0x10007362      8945e4         mov dword [var_1ch], eax
│       ┌─< 0x10007365      eb2f           jmp 0x10007396
..
       ││   ; CODE XREF from fcn.10007346 @ +0x42(x)
│       │   ; CODE XREF from fcn.10007346 @ 0x10007365(x)
│       └─> 0x10007396      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294
│           0x1000739d      8b45e4         mov eax, dword [var_1ch]
│           0x100073a0      e854caffff     call fcn.10003df9
└           0x100073a5      c3             ret
=== FUNCTION 0x100053c0 fcn.100053c0 ===
            ; CALL XREF from fcn.100036d7 @ 0x100036e0(x)
            ; CALL XREF from fcn.1000394f @ 0x10003964(x)
┌ 30: fcn.100053c0 ();
│           0x100053c0      833dcc0a01..   cmp dword [0x10010acc], 0   ; [0x10010acc:4]=0
│       ┌─< 0x100053c7      7512           jne 0x100053db
│       │   0x100053c9      6afd           push 0xfffffffffffffffd     ; int32_t arg_8h
│       │   0x100053cb      e856feffff     call fcn.10005226
│       │   0x100053d0      59             pop ecx
│       │   0x100053d1      c705cc0a01..   mov dword [0x10010acc], 1   ; [0x10010acc:4]=0
│       │   ; CODE XREF from fcn.100053c0 @ 0x100053c7(x)
│       └─> 0x100053db      33c0           xor eax, eax
└           0x100053dd      c3             ret
=== FUNCTION 0x10005226 fcn.10005226 ===
            ; CALL XREF from fcn.100053c0 @ 0x100053cb(x)
┌ 399: fcn.10005226 (int32_t arg_8h);
│ `- args(sp[0x8..0x8]) vars(4:sp[0x4..0x24])
│           0x10005226      6a14           push 0x14                   ; 20
│           0x10005228      68d0c60010     push 0x1000c6d0
│           0x1000522d      e882ebffff     call fcn.10003db4
│           0x10005232      834de0ff       or dword [var_20h], 0xffffffff ; [0xffffffff:4]=-1 ; -1
│           0x10005236      e836daffff     call fcn.10002c71
│           0x1000523b      8bf8           mov edi, eax
│           0x1000523d      897ddc         mov dword [var_24h], edi
│           0x10005240      e8dcfcffff     call fcn.10004f21
│           0x10005245      8b5f68         mov ebx, dword [edi + 0x68]
│           0x10005248      8b7508         mov esi, dword [arg_8h]
│           0x1000524b      e875fdffff     call fcn.10004fc5
│           0x10005250      894508         mov dword [arg_8h], eax
│           0x10005253      3b4304         cmp eax, dword [ebx + 4]
│       ┌─< 0x10005256      0f8457010000   je 0x100053b3
│       │   0x1000525c      6820020000     push 0x220                  ; 544
│       │   0x10005261      e8ddddffff     call fcn.10003043
│       │   0x10005266      59             pop ecx
│       │   0x10005267      8bd8           mov ebx, eax
│       │   0x10005269      85db           test ebx, ebx
│      ┌──< 0x1000526b      0f8446010000   je 0x100053b7
│      ││   0x10005271      b988000000     mov ecx, 0x88               ; 136
│      ││   0x10005276      8b7768         mov esi, dword [edi + 0x68]
│      ││   0x10005279      8bfb           mov edi, ebx
│      ││   0x1000527b      f3a5           rep movsd dword es:[edi], dword [esi]
│      ││   0x1000527d      832300         and dword [ebx], 0
│      ││   0x10005280      53             push ebx                    ; int32_t arg_ch
│      ││   0x10005281      ff7508         push dword [arg_8h]         ; int32_t arg_8h
│      ││   0x10005284      e8b8fdffff     call fcn.10005041
│      ││   0x10005289      59             pop ecx
│      ││   0x1000528a      59             pop ecx
│      ││   0x1000528b      8945e0         mov dword [var_20h], eax
│      ││   0x1000528e      85c0           test eax, eax
│     ┌───< 0x10005290      0f85fc000000   jne 0x10005392
│     │││   0x10005296      8b75dc         mov esi, dword [var_24h]
│     │││   0x10005299      ff7668         push dword [esi + 0x68]
│     │││   0x1000529c      ff1560b00010   call dword [sym.imp.KERNEL32.dll_InterlockedDecrement] ; 0x1000b060 ; "p\xcc"
│     │││   0x100052a2      85c0           test eax, eax
│    ┌────< 0x100052a4      7511           jne 0x100052b7
│    ││││   0x100052a6      8b4668         mov eax, dword [esi + 0x68]
│    ││││   0x100052a9      3d60e40010     cmp eax, 0x1000e460
│   ┌─────< 0x100052ae      7407           je 0x100052b7
│   │││││   0x100052b0      50             push eax
│   │││││   0x100052b1      e8ffdcffff     call fcn.10002fb5
│   │││││   0x100052b6      59             pop ecx
│   │││││   ; CODE XREFS from fcn.10005226 @ 0x100052a4(x), 0x100052ae(x)
│   └└────> 0x100052b7      895e68         mov dword [esi + 0x68], ebx
│     │││   0x100052ba      53             push ebx
│     │││   0x100052bb      8b3d58b00010   mov edi, dword [sym.imp.KERNEL32.dll_InterlockedIncrement] ; [0x1000b058:4]=0xcc48 reloc.KERNEL32.dll_InterlockedIncrement ; "H\xcc"
│     │││   0x100052c1      ffd7           call edi
│     │││   0x100052c3      f6467002       test byte [esi + 0x70], 2
│    ┌────< 0x100052c7      0f85ea000000   jne 0x100053b7
│    ││││   0x100052cd      f60584e900..   test byte [0x1000e984], 1   ; [0x1000e984:1]=254
│   ┌─────< 0x100052d4      0f85dd000000   jne 0x100053b7
│   │││││   0x100052da      6a0d           push 0xd                    ; 13
│   │││││   0x100052dc      e8100a0000     call fcn.10005cf1
│   │││││   0x100052e1      59             pop ecx
│   │││││   0x100052e2      8365fc00       and dword [var_4h], 0
│   │││││   0x100052e6      8b4304         mov eax, dword [ebx + 4]
│   │││││   0x100052e9      a3acf30010     mov dword [0x1000f3ac], eax ; [0x1000f3ac:4]=0
│   │││││   0x100052ee      8b4308         mov eax, dword [ebx + 8]
│   │││││   0x100052f1      a3b0f30010     mov dword [0x1000f3b0], eax ; [0x1000f3b0:4]=0
│   │││││   0x100052f6      8b430c         mov eax, dword [ebx + 0xc]
│   │││││   0x100052f9      a3b4f30010     mov dword [0x1000f3b4], eax ; [0x1000f3b4:4]=0
│   │││││   0x100052fe      33c0           xor eax, eax
│   │││││   ; CODE XREF from fcn.10005226 @ 0x10005316(x)
│  ┌──────> 0x10005300      8945e4         mov dword [var_1ch], eax
│  ╎│││││   0x10005303      83f805         cmp eax, 5                  ; 5
│ ┌───────< 0x10005306      7d10           jge 0x10005318
│ │╎│││││   0x10005308      668b4c4310     mov cx, word [ebx + eax*2 + 0x10]
│ │╎│││││   0x1000530d      66890c45a0..   mov word [eax*2 + 0x1000f3a0], cx ; [0x1000f3a0:2]=0
│ │╎│││││   0x10005315      40             inc eax
│ │└──────< 0x10005316      ebe8           jmp 0x10005300
│ │ │││││   ; CODE XREF from fcn.10005226 @ 0x10005306(x)
│ └───────> 0x10005318      33c0           xor eax, eax
│   │││││   ; CODE XREF from fcn.10005226 @ 0x1000532f(x)
│  ┌──────> 0x1000531a      8945e4         mov dword [var_1ch], eax
│  ╎│││││   0x1000531d      3d01010000     cmp eax, 0x101              ; 257
│ ┌───────< 0x10005322      7d0d           jge 0x10005331
│ │╎│││││   0x10005324      8a4c181c       mov cl, byte [eax + ebx + 0x1c]
│ │╎│││││   0x10005328      888880e60010   mov byte [eax + 0x1000e680], cl ; [0x1000e680:1]=0
│ │╎│││││   0x1000532e      40             inc eax
│ │└──────< 0x1000532f      ebe9           jmp 0x1000531a
│ │ │││││   ; CODE XREF from fcn.10005226 @ 0x10005322(x)
│ └───────> 0x10005331      33c0           xor eax, eax
│   │││││   ; CODE XREF from fcn.10005226 @ 0x1000534b(x)
│  ┌──────> 0x10005333      8945e4         mov dword [var_1ch], eax
│  ╎│││││   0x10005336      3d00010000     cmp eax, 0x100              ; 256
│ ┌───────< 0x1000533b      7d10           jge 0x1000534d
│ │╎│││││   0x1000533d      8a8c181d01..   mov cl, byte [eax + ebx + 0x11d]
│ │╎│││││   0x10005344      888888e70010   mov byte [eax + 0x1000e788], cl ; [0x1000e788:1]=0
│ │╎│││││   0x1000534a      40             inc eax
│ │└──────< 0x1000534b      ebe6           jmp 0x10005333
│ │ │││││   ; CODE XREF from fcn.10005226 @ 0x1000533b(x)
│ └───────> 0x1000534d      ff3588e80010   push dword [0x1000e888]
│   │││││   0x10005353      ff1560b00010   call dword [sym.imp.KERNEL32.dll_InterlockedDecrement] ; 0x1000b060 ; "p\xcc"
│   │││││   0x10005359      85c0           test eax, eax
│  ┌──────< 0x1000535b      7513           jne 0x10005370
│  ││││││   0x1000535d      a188e80010     mov eax, dword [0x1000e888] ; [0x1000e888:4]=0x1000e460
│  ││││││   0x10005362      3d60e40010     cmp eax, 0x1000e460
│ ┌───────< 0x10005367      7407           je 0x10005370
│ │││││││   0x10005369      50             push eax
│ │││││││   0x1000536a      e846dcffff     call fcn.10002fb5
│ │││││││   0x1000536f      59             pop ecx
│ │││││││   ; CODE XREFS from fcn.10005226 @ 0x1000535b(x), 0x10005367(x)
│ └└──────> 0x10005370      891d88e80010   mov dword [0x1000e888], ebx ; [0x1000e888:4]=0x1000e460
│   │││││   0x10005376      53             push ebx
│   │││││   0x10005377      ffd7           call edi
│   │││││   0x10005379      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294
│   │││││   0x10005380      e802000000     call fcn.10005387
│  ┌──────< 0x10005385      eb30           jmp 0x100053b7
   ││││││   ; CALL XREF from fcn.10005226 @ 0x10005380(x)
..
│ │││││││   ; CODE XREF from fcn.10005226 @ 0x10005290(x)
│ ││││└───> 0x10005392      83f8ff         cmp eax, 0xffffffff
│ ││││┌───< 0x10005395      7520           jne 0x100053b7
│ │││││││   0x10005397      81fb60e40010   cmp ebx, 0x1000e460
│ ────────< 0x1000539d      7407           je 0x100053a6
│ │││││││   0x1000539f      53             push ebx
│ │││││││   0x100053a0      e810dcffff     call fcn.10002fb5
│ │││││││   0x100053a5      59             pop ecx
│ │││││││   ; CODE XREF from fcn.10005226 @ 0x1000539d(x)
│ ────────> 0x100053a6      e883c7ffff     call fcn.10001b2e
│ │││││││   0x100053ab      c70016000000   mov dword [eax], 0x16       ; [0x16:4]=-1 ; 22
│ ────────< 0x100053b1      eb04           jmp 0x100053b7
│ │││││││   ; CODE XREF from fcn.10005226 @ 0x10005256(x)
│ ││││││└─> 0x100053b3      8365e000       and dword [var_20h], 0
│ ││││││    ; XREFS: CODE 0x1000526b  CODE 0x100052c7  CODE 0x100052d4  
│ ││││││    ; XREFS: CODE 0x10005385  CODE 0x10005390  CODE 0x10005395  
│ ││││││    ; XREFS: CODE 0x100053b1  
│ └└└└└└──> 0x100053b7      8b45e0         mov eax, dword [var_20h]
│           0x100053ba      e83aeaffff     call fcn.10003df9
└           0x100053bf      c3             ret
=== FUNCTION 0x100073dd fcn.100073dd ===
            ; CALL XREF from fcn.100036d7 @ 0x10003753(x)
            ; CALL XREFS from fcn.10006c3a @ 0x10006cb0(x), 0x10006cf2(x)
┌ 104: fcn.100073dd (int32_t arg_8h, int32_t arg_ch, int32_t arg_10h);
│ `- args(sp[0x4..0xc])
│           0x100073dd      8bff           mov edi, edi
│           0x100073df      55             push ebp
│           0x100073e0      8bec           mov ebp, esp
│           0x100073e2      8b4d08         mov ecx, dword [arg_8h]
│           0x100073e5      53             push ebx
│           0x100073e6      33db           xor ebx, ebx
│           0x100073e8      56             push esi
│           0x100073e9      57             push edi
│           0x100073ea      3bcb           cmp ecx, ebx
│       ┌─< 0x100073ec      7407           je 0x100073f5
│       │   0x100073ee      8b7d0c         mov edi, dword [arg_ch]
│       │   0x100073f1      3bfb           cmp edi, ebx
│      ┌──< 0x100073f3      771b           ja 0x10007410
│      ││   ; CODE XREFS from fcn.100073dd @ 0x100073ec(x), 0x10007419(x)
│     ┌─└─> 0x100073f5      e834a7ffff     call fcn.10001b2e
│     ╎│    0x100073fa      6a16           push 0x16                   ; 22
│     ╎│    0x100073fc      5e             pop esi
│     ╎│    0x100073fd      8930           mov dword [eax], esi
│     ╎│    ; CODE XREF from fcn.100073dd @ 0x1000743c(x)
│     ╎│┌─> 0x100073ff      53             push ebx
│     ╎│╎   0x10007400      53             push ebx
│     ╎│╎   0x10007401      53             push ebx
│     ╎│╎   0x10007402      53             push ebx
│     ╎│╎   0x10007403      53             push ebx
│     ╎│╎   0x10007404      e8bda6ffff     call fcn.10001ac6
│     ╎│╎   0x10007409      83c414         add esp, 0x14
│     ╎│╎   0x1000740c      8bc6           mov eax, esi
│    ┌────< 0x1000740e      eb30           jmp 0x10007440
│    │╎│╎   ; CODE XREF from fcn.100073dd @ 0x100073f3(x)
│    │╎└──> 0x10007410      8b7510         mov esi, dword [arg_10h]
│    │╎ ╎   0x10007413      3bf3           cmp esi, ebx
│    │╎┌──< 0x10007415      7504           jne 0x1000741b
│    │╎│╎   0x10007417      8819           mov byte [ecx], bl
│    │└───< 0x10007419      ebda           jmp 0x100073f5
│    │ │╎   ; CODE XREF from fcn.100073dd @ 0x10007415(x)
│    │ └──> 0x1000741b      8bd1           mov edx, ecx
│    │  ╎   ; CODE XREF from fcn.100073dd @ 0x10007428(x)
│    │ ┌──> 0x1000741d      8a06           mov al, byte [esi]
│    │ ╎╎   0x1000741f      8802           mov byte [edx], al
│    │ ╎╎   0x10007421      42             inc edx
│    │ ╎╎   0x10007422      46             inc esi
│    │ ╎╎   0x10007423      3ac3           cmp al, bl
│    │┌───< 0x10007425      7403           je 0x1000742a
│    ││╎╎   0x10007427      4f             dec edi
│    ││└──< 0x10007428      75f3           jne 0x1000741d
│    ││ ╎   ; CODE XREF from fcn.100073dd @ 0x10007425(x)
│    │└───> 0x1000742a      3bfb           cmp edi, ebx
│    │ ┌──< 0x1000742c      7510           jne 0x1000743e
│    │ │╎   0x1000742e      8819           mov byte [ecx], bl
│    │ │╎   0x10007430      e8f9a6ffff     call fcn.10001b2e
│    │ │╎   0x10007435      6a22           push 0x22                   ; '\"' ; 34
│    │ │╎   0x10007437      59             pop ecx
│    │ │╎   0x10007438      8908           mov dword [eax], ecx
│    │ │╎   0x1000743a      8bf1           mov esi, ecx
│    │ │└─< 0x1000743c      ebc1           jmp 0x100073ff
│    │ │    ; CODE XREF from fcn.100073dd @ 0x1000742c(x)
│    │ └──> 0x1000743e      33c0           xor eax, eax
│    │      ; CODE XREF from fcn.100073dd @ 0x1000740e(x)
│    └────> 0x10007440      5f             pop edi
│           0x10007441      5e             pop esi
│           0x10007442      5b             pop ebx
│           0x10007443      5d             pop ebp
└           0x10007444      c3             ret
=== FUNCTION 0x10007498 fcn.10007498 ===
            ; CALL XREFS from fcn.100037b5 @ 0x1000380a(x), 0x100038ef(x), 0x10003912(x)
┌ 24: fcn.10007498 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10007498      8bff           mov edi, edi
│           0x1000749a      55             push ebp
│           0x1000749b      8bec           mov ebp, esp
│           0x1000749d      6a04           push 4                      ; 4 ; int8_t arg_14h
│           0x1000749f      6a00           push 0                      ; uint32_t arg_10h
│           0x100074a1      ff7508         push dword [arg_8h]         ; int8_t arg_ch
│           0x100074a4      6a00           push 0                      ; int32_t arg_8h
│           0x100074a6      e89affffff     call fcn.10007445
│           0x100074ab      83c410         add esp, 0x10
│           0x100074ae      5d             pop ebp
└           0x100074af      c3             ret
=== FUNCTION 0x10007445 fcn.10007445 ===
            ; CALL XREF from fcn.10007498 @ 0x100074a6(x)
┌ 83: fcn.10007445 (int32_t arg_8h, int8_t arg_ch, uint32_t arg_10h, int8_t arg_14h);
│ `- args(sp[0x4..0x10]) vars(4:sp[0x8..0x14])
│           0x10007445      8bff           mov edi, edi
│           0x10007447      55             push ebp
│           0x10007448      8bec           mov ebp, esp
│           0x1000744a      83ec10         sub esp, 0x10
│           0x1000744d      ff7508         push dword [arg_8h]
│           0x10007450      8d4df0         lea ecx, [var_10h]
│           0x10007453      e883a8ffff     call fcn.10001cdb
│           0x10007458      0fb6450c       movzx eax, byte [arg_ch]
│           0x1000745c      8b4df4         mov ecx, dword [var_ch]
│           0x1000745f      8a5514         mov dl, byte [arg_14h]
│           0x10007462      8454011d       test byte [ecx + eax + 0x1d], dl
│       ┌─< 0x10007466      751e           jne 0x10007486
│       │   0x10007468      837d1000       cmp dword [arg_10h], 0
│      ┌──< 0x1000746c      7412           je 0x10007480
│      ││   0x1000746e      8b4df0         mov ecx, dword [var_10h]
│      ││   0x10007471      8b89c8000000   mov ecx, dword [ecx + 0xc8]
│      ││   0x10007477      0fb70441       movzx eax, word [ecx + eax*2]
│      ││   0x1000747b      234510         and eax, dword [arg_10h]
│     ┌───< 0x1000747e      eb02           jmp 0x10007482
│     │││   ; CODE XREF from fcn.10007445 @ 0x1000746c(x)
│     │└──> 0x10007480      33c0           xor eax, eax
│     │ │   ; CODE XREF from fcn.10007445 @ 0x1000747e(x)
│     └───> 0x10007482      85c0           test eax, eax
│      ┌──< 0x10007484      7403           je 0x10007489
│      ││   ; CODE XREF from fcn.10007445 @ 0x10007466(x)
│      │└─> 0x10007486      33c0           xor eax, eax
│      │    0x10007488      40             inc eax
│      │    ; CODE XREF from fcn.10007445 @ 0x10007484(x)
│      └──> 0x10007489      807dfc00       cmp byte [var_4h], 0
│       ┌─< 0x1000748d      7407           je 0x10007496
│       │   0x1000748f      8b4df8         mov ecx, dword [var_8h]
│       │   0x10007492      836170fd       and dword [ecx + 0x70], 0xfffffffd ; [0xfffffffd:4]=-1 ; 4294967293
│       │   ; CODE XREF from fcn.10007445 @ 0x1000748d(x)
│       └─> 0x10007496      c9             leave
└           0x10007497      c3             ret
=== FUNCTION 0x100037b5 fcn.100037b5 ===
            ; CALL XREFS from fcn.1000394f @ 0x100039a6(x), 0x100039e7(x)
┌ 410: fcn.100037b5 (uint32_t arg_8h, uint32_t arg_ch, int32_t arg_10h);
│ `- args(sp[0x4..0xc]) vars(1:sp[0x8..0x8])
│           0x100037b5      8bff           mov edi, edi
│           0x100037b7      55             push ebp
│           0x100037b8      8bec           mov ebp, esp
│           0x100037ba      51             push ecx
│           0x100037bb      8b4d10         mov ecx, dword [arg_10h]
│           0x100037be      53             push ebx
│           0x100037bf      33c0           xor eax, eax
│           0x100037c1      56             push esi
│           0x100037c2      8907           mov dword [edi], eax
│           0x100037c4      8bf2           mov esi, edx
│           0x100037c6      8b550c         mov edx, dword [arg_ch]
│           0x100037c9      c70101000000   mov dword [ecx], 1
│           0x100037cf      394508         cmp dword [arg_8h], eax
│       ┌─< 0x100037d2      7409           je 0x100037dd
│       │   0x100037d4      8b5d08         mov ebx, dword [arg_8h]
│       │   0x100037d7      83450804       add dword [arg_8h], 4
│       │   0x100037db      8913           mov dword [ebx], edx
│       │   ; CODE XREF from fcn.100037b5 @ 0x100037d2(x)
│       └─> 0x100037dd      8945fc         mov dword [var_4h], eax
│           ; CODE XREFS from fcn.100037b5 @ 0x10003835(x), 0x1000383f(x)
│      ┌┌─> 0x100037e0      803e22         cmp byte [esi], 0x22        ; '\"'
│     ┌───< 0x100037e3      7510           jne 0x100037f5
│     │╎╎   0x100037e5      33c0           xor eax, eax
│     │╎╎   0x100037e7      3945fc         cmp dword [var_4h], eax
│     │╎╎   0x100037ea      b322           mov bl, 0x22                ; '\"' ; 34
│     │╎╎   0x100037ec      0f94c0         sete al
│     │╎╎   0x100037ef      46             inc esi
│     │╎╎   0x100037f0      8945fc         mov dword [var_4h], eax
│    ┌────< 0x100037f3      eb3c           jmp 0x10003831
│    ││╎╎   ; CODE XREF from fcn.100037b5 @ 0x100037e3(x)
│    │└───> 0x100037f5      ff07           inc dword [edi]
│    │ ╎╎   0x100037f7      85d2           test edx, edx
│    │┌───< 0x100037f9      7408           je 0x10003803
│    ││╎╎   0x100037fb      8a06           mov al, byte [esi]
│    ││╎╎   0x100037fd      8802           mov byte [edx], al
│    ││╎╎   0x100037ff      42             inc edx
│    ││╎╎   0x10003800      89550c         mov dword [arg_ch], edx
│    ││╎╎   ; CODE XREF from fcn.100037b5 @ 0x100037f9(x)
│    │└───> 0x10003803      8a1e           mov bl, byte [esi]
│    │ ╎╎   0x10003805      0fb6c3         movzx eax, bl
│    │ ╎╎   0x10003808      50             push eax
│    │ ╎╎   0x10003809      46             inc esi
│    │ ╎╎   0x1000380a      e8893c0000     call fcn.10007498
│    │ ╎╎   0x1000380f      59             pop ecx
│    │ ╎╎   0x10003810      85c0           test eax, eax
│    │┌───< 0x10003812      7413           je 0x10003827
│    ││╎╎   0x10003814      ff07           inc dword [edi]
│    ││╎╎   0x10003816      837d0c00       cmp dword [arg_ch], 0
│   ┌─────< 0x1000381a      740a           je 0x10003826
│   │││╎╎   0x1000381c      8b4d0c         mov ecx, dword [arg_ch]
│   │││╎╎   0x1000381f      8a06           mov al, byte [esi]
│   │││╎╎   0x10003821      ff450c         inc dword [arg_ch]
│   │││╎╎   0x10003824      8801           mov byte [ecx], al
│   │││╎╎   ; CODE XREF from fcn.100037b5 @ 0x1000381a(x)
│   └─────> 0x10003826      46             inc esi
│    ││╎╎   ; CODE XREF from fcn.100037b5 @ 0x10003812(x)
│    │└───> 0x10003827      8b550c         mov edx, dword [arg_ch]
│    │ ╎╎   0x1000382a      8b4d10         mov ecx, dword [arg_10h]
│    │ ╎╎   0x1000382d      84db           test bl, bl
│    │┌───< 0x1000382f      7432           je 0x10003863
│    ││╎╎   ; CODE XREF from fcn.100037b5 @ 0x100037f3(x)
│    └────> 0x10003831      837dfc00       cmp dword [var_4h], 0
│     │└──< 0x10003835      75a9           jne 0x100037e0
│     │ ╎   0x10003837      80fb20         cmp bl, 0x20                ; 32
│     │┌──< 0x1000383a      7405           je 0x10003841
│     ││╎   0x1000383c      80fb09         cmp bl, 9                   ; 9
│     ││└─< 0x1000383f      759f           jne 0x100037e0
│     ││    ; CODE XREF from fcn.100037b5 @ 0x1000383a(x)
│     │└──> 0x10003841      85d2           test edx, edx
│     │ ┌─< 0x10003843      7404           je 0x10003849
│     │ │   0x10003845      c642ff00       mov byte [edx - 1], 0
│     │ │   ; CODE XREFS from fcn.100037b5 @ 0x10003843(x), 0x10003864(x)
│     │┌└─> 0x10003849      8365fc00       and dword [var_4h], 0
│     │╎    ; CODE XREF from fcn.100037b5 @ 0x1000393a(x)
│     │╎┌─> 0x1000384d      803e00         cmp byte [esi], 0
│    ┌────< 0x10003850      0f84e9000000   je 0x1000393f
│    ││╎╎   ; CODE XREF from fcn.100037b5 @ 0x10003861(x)
│   ┌─────> 0x10003856      8a06           mov al, byte [esi]
│   ╎││╎╎   0x10003858      3c20           cmp al, 0x20                ; 32
│  ┌──────< 0x1000385a      7404           je 0x10003860
│  │╎││╎╎   0x1000385c      3c09           cmp al, 9                   ; 9
│ ┌───────< 0x1000385e      7506           jne 0x10003866
│ ││╎││╎╎   ; CODE XREF from fcn.100037b5 @ 0x1000385a(x)
│ │└──────> 0x10003860      46             inc esi
│ │ └─────< 0x10003861      ebf3           jmp 0x10003856
│ │  ││╎╎   ; CODE XREF from fcn.100037b5 @ 0x1000382f(x)
│ │  │└───> 0x10003863      4e             dec esi
│ │  │ └──< 0x10003864      ebe3           jmp 0x10003849
│ │  │  ╎   ; CODE XREF from fcn.100037b5 @ 0x1000385e(x)
│ └───────> 0x10003866      803e00         cmp byte [esi], 0
│    │ ┌──< 0x10003869      0f84d0000000   je 0x1000393f
│    │ │╎   0x1000386f      837d0800       cmp dword [arg_8h], 0
│    │┌───< 0x10003873      7409           je 0x1000387e
│    │││╎   0x10003875      8b4508         mov eax, dword [arg_8h]
│    │││╎   0x10003878      83450804       add dword [arg_8h], 4
│    │││╎   0x1000387c      8910           mov dword [eax], edx
│    │││╎   ; CODE XREF from fcn.100037b5 @ 0x10003873(x)
│    │└───> 0x1000387e      ff01           inc dword [ecx]
│    │ │╎   ; CODE XREF from fcn.100037b5 @ 0x10003925(x)
│    │┌───> 0x10003880      33db           xor ebx, ebx
│    │╎│╎   0x10003882      43             inc ebx
│    │╎│╎   0x10003883      33c9           xor ecx, ecx
│   ┌─────< 0x10003885      eb02           jmp 0x10003889
│   ││╎│╎   ; CODE XREF from fcn.100037b5 @ 0x1000388c(x)
│  ┌──────> 0x10003887      46             inc esi
│  ╎││╎│╎   0x10003888      41             inc ecx
│  ╎││╎│╎   ; CODE XREF from fcn.100037b5 @ 0x10003885(x)
│  ╎└─────> 0x10003889      803e5c         cmp byte [esi], 0x5c        ; '\\'
│  └──────< 0x1000388c      74f9           je 0x10003887
│    │╎│╎   0x1000388e      803e22         cmp byte [esi], 0x22        ; '\"'
│   ┌─────< 0x10003891      7526           jne 0x100038b9
│   ││╎│╎   0x10003893      f6c101         test cl, 1                  ; 1
│  ┌──────< 0x10003896      751f           jne 0x100038b7
│  │││╎│╎   0x10003898      837dfc00       cmp dword [var_4h], 0
│ ┌───────< 0x1000389c      740c           je 0x100038aa
│ ││││╎│╎   0x1000389e      8d4601         lea eax, [esi + 1]
│ ││││╎│╎   0x100038a1      803822         cmp byte [eax], 0x22        ; '\"'
│ ────────< 0x100038a4      7504           jne 0x100038aa
│ ││││╎│╎   0x100038a6      8bf0           mov esi, eax
│ ────────< 0x100038a8      eb0d           jmp 0x100038b7
│ ││││╎│╎   ; CODE XREFS from fcn.100037b5 @ 0x1000389c(x), 0x100038a4(x)
│ └───────> 0x100038aa      33c0           xor eax, eax
│  │││╎│╎   0x100038ac      33db           xor ebx, ebx
│  │││╎│╎   0x100038ae      3945fc         cmp dword [var_4h], eax
│  │││╎│╎   0x100038b1      0f94c0         sete al
│  │││╎│╎   0x100038b4      8945fc         mov dword [var_4h], eax
│  │││╎│╎   ; CODE XREFS from fcn.100037b5 @ 0x10003896(x), 0x100038a8(x)
│ ─└──────> 0x100038b7      d1e9           shr ecx, 1
│   ││╎│╎   ; CODE XREF from fcn.100037b5 @ 0x10003891(x)
│   └─────> 0x100038b9      85c9           test ecx, ecx
│   ┌─────< 0x100038bb      7412           je 0x100038cf
│   ││╎│╎   ; CODE XREF from fcn.100037b5 @ 0x100038ca(x)
│  ┌──────> 0x100038bd      49             dec ecx
│  ╎││╎│╎   0x100038be      85d2           test edx, edx
│ ┌───────< 0x100038c0      7404           je 0x100038c6
│ │╎││╎│╎   0x100038c2      c6025c         mov byte [edx], 0x5c        ; '\\'
│ │╎││╎│╎                                                              ; [0x5c:1]=255 ; 92
│ │╎││╎│╎   0x100038c5      42             inc edx
│ │╎││╎│╎   ; CODE XREF from fcn.100037b5 @ 0x100038c0(x)
│ └───────> 0x100038c6      ff07           inc dword [edi]
│  ╎││╎│╎   0x100038c8      85c9           test ecx, ecx
│  └──────< 0x100038ca      75f1           jne 0x100038bd
│   ││╎│╎   0x100038cc      89550c         mov dword [arg_ch], edx
│   ││╎│╎   ; CODE XREF from fcn.100037b5 @ 0x100038bb(x)
│   └─────> 0x100038cf      8a06           mov al, byte [esi]
│    │╎│╎   0x100038d1      84c0           test al, al
│   ┌─────< 0x100038d3      7455           je 0x1000392a
│   ││╎│╎   0x100038d5      837dfc00       cmp dword [var_4h], 0
│  ┌──────< 0x100038d9      7508           jne 0x100038e3
│  │││╎│╎   0x100038db      3c20           cmp al, 0x20                ; 32
│ ┌───────< 0x100038dd      744b           je 0x1000392a
│ ││││╎│╎   0x100038df      3c09           cmp al, 9                   ; 9
│ ────────< 0x100038e1      7447           je 0x1000392a
│ ││││╎│╎   ; CODE XREF from fcn.100037b5 @ 0x100038d9(x)
│ │└──────> 0x100038e3      85db           test ebx, ebx
│ │┌──────< 0x100038e5      743d           je 0x10003924
│ ││││╎│╎   0x100038e7      0fbec0         movsx eax, al
│ ││││╎│╎   0x100038ea      50             push eax
│ ││││╎│╎   0x100038eb      85d2           test edx, edx
│ ────────< 0x100038ed      7423           je 0x10003912
│ ││││╎│╎   0x100038ef      e8a43b0000     call fcn.10007498
│ ││││╎│╎   0x100038f4      59             pop ecx
│ ││││╎│╎   0x100038f5      85c0           test eax, eax
│ ────────< 0x100038f7      740d           je 0x10003906
│ ││││╎│╎   0x100038f9      8a06           mov al, byte [esi]
│ ││││╎│╎   0x100038fb      8b4d0c         mov ecx, dword [arg_ch]
│ ││││╎│╎   0x100038fe      ff450c         inc dword [arg_ch]
│ ││││╎│╎   0x10003901      8801           mov byte [ecx], al
│ ││││╎│╎   0x10003903      46             inc esi
│ ││││╎│╎   0x10003904      ff07           inc dword [edi]
│ ││││╎│╎   ; CODE XREF from fcn.100037b5 @ 0x100038f7(x)
│ ────────> 0x10003906      8b4d0c         mov ecx, dword [arg_ch]
│ ││││╎│╎   0x10003909      8a06           mov al, byte [esi]
│ ││││╎│╎   0x1000390b      ff450c         inc dword [arg_ch]
│ ││││╎│╎   0x1000390e      8801           mov byte [ecx], al
│ ────────< 0x10003910      eb0d           jmp 0x1000391f
│ ││││╎│╎   ; CODE XREF from fcn.100037b5 @ 0x100038ed(x)
│ ────────> 0x10003912      e8813b0000     call fcn.10007498
│ ││││╎│╎   0x10003917      59             pop ecx
│ ││││╎│╎   0x10003918      85c0           test eax, eax
│ ────────< 0x1000391a      7403           je 0x1000391f
│ ││││╎│╎   0x1000391c      46             inc esi
│ ││││╎│╎   0x1000391d      ff07           inc dword [edi]
│ ││││╎│╎   ; CODE XREFS from fcn.100037b5 @ 0x10003910(x), 0x1000391a(x)
│ ────────> 0x1000391f      ff07           inc dword [edi]
│ ││││╎│╎   0x10003921      8b550c         mov edx, dword [arg_ch]
│ ││││╎│╎   ; CODE XREF from fcn.100037b5 @ 0x100038e5(x)
│ │└──────> 0x10003924      46             inc esi
│ │ ││└───< 0x10003925      e956ffffff     jmp 0x10003880
│ │ ││ │╎   ; CODE XREFS from fcn.100037b5 @ 0x100038d3(x), 0x100038dd(x), 0x100038e1(x)
│ └─└─────> 0x1000392a      85d2           test edx, edx
│    │┌───< 0x1000392c      7407           je 0x10003935
│    │││╎   0x1000392e      c60200         mov byte [edx], 0
│    │││╎   0x10003931      42             inc edx
│    │││╎   0x10003932      89550c         mov dword [arg_ch], edx
│    │││╎   ; CODE XREF from fcn.100037b5 @ 0x1000392c(x)
│    │└───> 0x10003935      ff07           inc dword [edi]
│    │ │╎   0x10003937      8b4d10         mov ecx, dword [arg_10h]
│    │ │└─< 0x1000393a      e90effffff     jmp 0x1000384d
│    │ │    ; CODE XREFS from fcn.100037b5 @ 0x10003850(x), 0x10003869(x)
│    └─└──> 0x1000393f      8b4508         mov eax, dword [arg_8h]
│           0x10003942      5e             pop esi
│           0x10003943      5b             pop ebx
│           0x10003944      85c0           test eax, eax
│       ┌─< 0x10003946      7403           je 0x1000394b
│       │   0x10003948      832000         and dword [eax], 0
│       │   ; CODE XREF from fcn.100037b5 @ 0x10003946(x)
│       └─> 0x1000394b      ff01           inc dword [ecx]
│           0x1000394d      c9             leave
└           0x1000394e      c3             ret
=== FUNCTION 0x1000977a fcn.1000977a ===
            ; CODE XREF from fcn.100074b0 @ 0x100074f2(x)
            ; CODE XREF from fcn.10009020 @ 0x10009062(x)
            ; CALL XREF from fcn.1000977a @ 0x10009829(x)
┌ 227: fcn.1000977a (int32_t arg_8h, int32_t arg_ch, int32_t arg_10h);
│ `- args(sp[0x4..0xc]) vars(7:sp[0x8..0x20])
│           0x1000977a      55             push ebp
│           0x1000977b      8bec           mov ebp, esp
│           0x1000977d      83ec1c         sub esp, 0x1c
│           0x10009780      897df4         mov dword [var_ch], edi
│           0x10009783      8975f8         mov dword [var_8h], esi
│           0x10009786      895dfc         mov dword [var_4h], ebx
│           0x10009789      8b5d0c         mov ebx, dword [arg_ch]
│           0x1000978c      8bc3           mov eax, ebx
│           0x1000978e      99             cdq
│           0x1000978f      8bc8           mov ecx, eax
│           0x10009791      8b4508         mov eax, dword [arg_8h]
│           0x10009794      33ca           xor ecx, edx
│           0x10009796      2bca           sub ecx, edx
│           0x10009798      83e10f         and ecx, 0xf                ; 15
│           0x1000979b      33ca           xor ecx, edx
│           0x1000979d      2bca           sub ecx, edx
│           0x1000979f      99             cdq
│           0x100097a0      8bf8           mov edi, eax
│           0x100097a2      33fa           xor edi, edx
│           0x100097a4      2bfa           sub edi, edx
│           0x100097a6      83e70f         and edi, 0xf                ; 15
│           0x100097a9      33fa           xor edi, edx
│           0x100097ab      2bfa           sub edi, edx
│           0x100097ad      8bd1           mov edx, ecx
│           0x100097af      0bd7           or edx, edi
│       ┌─< 0x100097b1      754a           jne 0x100097fd
│       │   0x100097b3      8b7510         mov esi, dword [arg_10h]
│       │   0x100097b6      8bce           mov ecx, esi
│       │   0x100097b8      83e17f         and ecx, 0x7f               ; 127
│       │   0x100097bb      894de8         mov dword [var_18h], ecx
│       │   0x100097be      3bf1           cmp esi, ecx
│      ┌──< 0x100097c0      7413           je 0x100097d5
│      ││   0x100097c2      2bf1           sub esi, ecx
│      ││   0x100097c4      56             push esi                    ; int32_t arg_10h
│      ││   0x100097c5      53             push ebx                    ; int32_t arg_ch
│      ││   0x100097c6      50             push eax                    ; int32_t arg_8h
│      ││   0x100097c7      e827ffffff     call fcn.100096f3
│      ││   0x100097cc      83c40c         add esp, 0xc
│      ││   0x100097cf      8b4508         mov eax, dword [arg_8h]
│      ││   0x100097d2      8b4de8         mov ecx, dword [var_18h]
│      ││   ; CODE XREF from fcn.1000977a @ 0x100097c0(x)
│      └──> 0x100097d5      85c9           test ecx, ecx
│      ┌──< 0x100097d7      7477           je 0x10009850
│      ││   0x100097d9      8b5d10         mov ebx, dword [arg_10h]
│      ││   0x100097dc      8b550c         mov edx, dword [arg_ch]
│      ││   0x100097df      03d3           add edx, ebx
│      ││   0x100097e1      2bd1           sub edx, ecx
│      ││   0x100097e3      8955ec         mov dword [var_14h], edx
│      ││   0x100097e6      03d8           add ebx, eax
│      ││   0x100097e8      2bd9           sub ebx, ecx
│      ││   0x100097ea      895df0         mov dword [var_10h], ebx
│      ││   0x100097ed      8b75ec         mov esi, dword [var_14h]
│      ││   0x100097f0      8b7df0         mov edi, dword [var_10h]
│      ││   0x100097f3      8b4de8         mov ecx, dword [var_18h]
│      ││   0x100097f6      f3a4           rep movsb byte es:[edi], byte [esi]
│      ││   0x100097f8      8b4508         mov eax, dword [arg_8h]
│     ┌───< 0x100097fb      eb53           jmp 0x10009850
│     │││   ; CODE XREF from fcn.1000977a @ 0x100097b1(x)
│     ││└─> 0x100097fd      3bcf           cmp ecx, edi
│     ││┌─< 0x100097ff      7535           jne 0x10009836
│     │││   0x10009801      f7d9           neg ecx
│     │││   0x10009803      83c110         add ecx, 0x10               ; 16
│     │││   0x10009806      894de4         mov dword [var_1ch], ecx
│     │││   0x10009809      8b750c         mov esi, dword [arg_ch]
│     │││   0x1000980c      8b7d08         mov edi, dword [arg_8h]
│     │││   0x1000980f      8b4de4         mov ecx, dword [var_1ch]
│     │││   0x10009812      f3a4           rep movsb byte es:[edi], byte [esi]
│     │││   0x10009814      8b4d08         mov ecx, dword [arg_8h]
│     │││   0x10009817      034de4         add ecx, dword [var_1ch]
│     │││   0x1000981a      8b550c         mov edx, dword [arg_ch]
│     │││   0x1000981d      0355e4         add edx, dword [var_1ch]
│     │││   0x10009820      8b4510         mov eax, dword [arg_10h]
│     │││   0x10009823      2b45e4         sub eax, dword [var_1ch]
│     │││   0x10009826      50             push eax                    ; int32_t arg_10h
│     │││   0x10009827      52             push edx                    ; int32_t arg_ch
│     │││   0x10009828      51             push ecx                    ; int32_t arg_8h
│     │││   0x10009829      e84cffffff     call fcn.1000977a
│     │││   0x1000982e      83c40c         add esp, 0xc
│     │││   0x10009831      8b4508         mov eax, dword [arg_8h]
│    ┌────< 0x10009834      eb1a           jmp 0x10009850
│    ││││   ; CODE XREF from fcn.1000977a @ 0x100097ff(x)
│    │││└─> 0x10009836      8b750c         mov esi, dword [arg_ch]
│    │││    0x10009839      8b7d08         mov edi, dword [arg_8h]
│    │││    0x1000983c      8b4d10         mov ecx, dword [arg_10h]
│    │││    0x1000983f      8bd1           mov edx, ecx
│    │││    0x10009841      c1e902         shr ecx, 2
│    │││    0x10009844      f3a5           rep movsd dword es:[edi], dword [esi]
│    │││    0x10009846      8bca           mov ecx, edx
│    │││    0x10009848      83e103         and ecx, 3
│    │││    0x1000984b      f3a4           rep movsb byte es:[edi], byte [esi]
│    │││    0x1000984d      8b4508         mov eax, dword [arg_8h]
│    │││    ; CODE XREFS from fcn.1000977a @ 0x100097d7(x), 0x100097fb(x), 0x10009834(x)
│    └└└──> 0x10009850      8b5dfc         mov ebx, dword [var_4h]
│           0x10009853      8b75f8         mov esi, dword [var_8h]
│           0x10009856      8b7df4         mov edi, dword [var_ch]
│           0x10009859      8be5           mov esp, ebp
│           0x1000985b      5d             pop ebp
└           0x1000985c      c3             ret
=== FUNCTION 0x100074b0 fcn.100074b0 ===
            ; CALL XREF from fcn.10003a0a @ 0x10003b2b(x)
            ; CALL XREFS from fcn.10006a1f @ 0x10006ac4(x), 0x10006b18(x)
┌ 418: fcn.100074b0 (LPVOID arg_8h, int32_t arg_ch, int32_t arg_10h);
│ `- args(sp[0x4..0xc])
│           0x100074b0      55             push ebp
│           0x100074b1      8bec           mov ebp, esp
│           0x100074b3      57             push edi
│           0x100074b4      56             push esi
│           0x100074b5      8b750c         mov esi, dword [arg_ch]
│           0x100074b8      8b4d10         mov ecx, dword [arg_10h]
│           0x100074bb      8b7d08         mov edi, dword [arg_8h]
│           0x100074be      8bc1           mov eax, ecx
│           0x100074c0      8bd1           mov edx, ecx
│           0x100074c2      03c6           add eax, esi
│           0x100074c4      3bfe           cmp edi, esi
│       ┌─< 0x100074c6      7608           jbe 0x100074d0
│       │   0x100074c8      3bf8           cmp edi, eax
│      ┌──< 0x100074ca      0f82a4010000   jb 0x10007674
│      ││   ; CODE XREF from fcn.100074b0 @ 0x100074c6(x)
│      │└─> 0x100074d0      81f900010000   cmp ecx, 0x100              ; 256
│      │┌─< 0x100074d6      721f           jb 0x100074f7
│      ││   0x100074d8      833d68f900..   cmp dword [0x1000f968], 0   ; [0x1000f968:4]=0
│     ┌───< 0x100074df      7416           je 0x100074f7
│     │││   0x100074e1      57             push edi
│     │││   0x100074e2      56             push esi
│     │││   0x100074e3      83e70f         and edi, 0xf                ; 15
│     │││   0x100074e6      83e60f         and esi, 0xf                ; 15
│     │││   0x100074e9      3bfe           cmp edi, esi
│     │││   0x100074eb      5e             pop esi
│     │││   0x100074ec      5f             pop edi
│    ┌────< 0x100074ed      7508           jne 0x100074f7
│    ││││   0x100074ef      5e             pop esi
│    ││││   0x100074f0      5f             pop edi
│    ││││   0x100074f1      5d             pop ebp
│   ┌─────< 0x100074f2      e983220000     jmp fcn.1000977a
│   │││││   ; CODE XREFS from fcn.100074b0 @ 0x100074d6(x), 0x100074df(x), 0x100074ed(x)
│   │└└─└─> 0x100074f7      f7c703000000   test edi, 3                 ; 3
│   │  │┌─< 0x100074fd      7515           jne 0x10007514
│   │  ││   0x100074ff      c1e902         shr ecx, 2
│   │  ││   0x10007502      83e203         and edx, 3
│   │  ││   0x10007505      83f908         cmp ecx, 8                  ; 8
│   │ ┌───< 0x10007508      722a           jb switch.0x10007534
│   │ │││   ;-- default:                                               ; from 0x10007534
│   │ │││   ; CODE XREF from fcn.100074b0 @ 0x10007534(x)
│   │ │││   0x1000750a      f3a5           rep movsd dword es:[edi], dword [esi]
│   │ │││   ;-- switch:
│   │ │││   0x1000750c      ff24952476..   jmp dword [edx*4 + 0x10007624] ; switch table (4 cases) at 0x10007624
..
│   │ │││   ; CODE XREF from fcn.100074b0 @ 0x100074fd(x)
│   │ ││└─> 0x10007514      8bc7           mov eax, edi
│   │ ││    0x10007516      ba03000000     mov edx, 3
│   │ ││    0x1000751b      83e904         sub ecx, 4
│   │ ││┌─< 0x1000751e      720c           jb 0x1000752c
│   │ │││   0x10007520      83e003         and eax, 3
│   │ │││   0x10007523      03c8           add ecx, eax
│   │ │││   0x10007525      ff24853875..   jmp dword [eax*4 + 0x10007538]
│   │ │││   ; CODE XREF from fcn.100074b0 @ 0x1000751e(x)
│   │ ││└─> 0x1000752c      ff248d3476..   jmp dword [ecx*4 + case.0x1000750c.0] ; 0x10007634
..
│   │ ││    ;-- switch:
│   │ ││    
│   │ ││    ;-- default:                                               ; from 0x1000750c
│   │ ││    ; CODE XREFS from fcn.100074b0 @ 0x10007508(x), 0x1000750c(x)
│   │ ││    ; CODE XREFS from switch.0x10007534 @ +0x32(x), +0x58(x), +0x76(x)
│  ┌─┌└─┌─> 0x10007534      ff248db875..   jmp dword [ecx*4 + 0x100075b8] ; switch table (8 cases) at 0x100075b8
..
   ╎│╎││╎   ; CODE XREF from switch.0x10007534 @ +0x9(x)
    │ ││    ; CODE XREF from fcn.100074b0 @ 0x10007534(x)
│   │ ││    ;-- case 7:                                                ; from 0x10007534
│   │ ││    ; CODE XREF from fcn.100074b0 @ 0x10007534(x)
│   │ ││    0x100075d8      8b448ee4       mov eax, dword [esi + ecx*4 - 0x1c]
│   │ ││    0x100075dc      89448fe4       mov dword [edi + ecx*4 - 0x1c], eax
│   │ ││    ;-- case 6:                                                ; from 0x10007534
│   │ ││    ; CODE XREF from fcn.100074b0 @ 0x10007534(x)
│   │ ││    0x100075e0      8b448ee8       mov eax, dword [esi + ecx*4 - 0x18]
│   │ ││    0x100075e4      89448fe8       mov dword [edi + ecx*4 - 0x18], eax
│   │ ││    ;-- case 5:                                                ; from 0x10007534
│   │ ││    ; CODE XREF from fcn.100074b0 @ 0x10007534(x)
│   │ ││    0x100075e8      8b448eec       mov eax, dword [esi + ecx*4 - 0x14]
│   │ ││    0x100075ec      89448fec       mov dword [edi + ecx*4 - 0x14], eax
│   │ ││    ;-- case 4:                                                ; from 0x10007534
│   │ ││    ; CODE XREF from fcn.100074b0 @ 0x10007534(x)
│   │ ││    0x100075f0      8b448ef0       mov eax, dword [esi + ecx*4 - 0x10]
│   │ ││    0x100075f4      89448ff0       mov dword [edi + ecx*4 - 0x10], eax
│   │ ││    ;-- case 3:                                                ; from 0x10007534
│   │ ││    ; CODE XREF from fcn.100074b0 @ 0x10007534(x)
│   │ ││    0x100075f8      8b448ef4       mov eax, dword [esi + ecx*4 - 0xc]
│   │ ││    0x100075fc      89448ff4       mov dword [edi + ecx*4 - 0xc], eax
│   │ ││    ;-- case 2:                                                ; from 0x10007534
│   │ ││    ; CODE XREF from fcn.100074b0 @ 0x10007534(x)
│   │ ││    0x10007600      8b448ef8       mov eax, dword [esi + ecx*4 - 8]
│   │ ││    0x10007604      89448ff8       mov dword [edi + ecx*4 - 8], eax
│   │ ││    ;-- case 1:                                                ; from 0x10007534
│   │ ││    ; CODE XREF from fcn.100074b0 @ 0x10007534(x)
│   │ ││    0x10007608      8b448efc       mov eax, dword [esi + ecx*4 - 4]
│   │ ││    0x1000760c      89448ffc       mov dword [edi + ecx*4 - 4], eax
│   │ ││    0x10007610      8d048d0000..   lea eax, [ecx*4]
│   │ ││    0x10007617      03f0           add esi, eax
│   │ ││    0x10007619      03f8           add edi, eax
│   │ ││    ;-- case 0:                                                ; from 0x10007534
│   │ ││    ; CODE XREF from fcn.100074b0 @ 0x10007534(x)
│   │ ││    0x1000761b      ff24952476..   jmp dword [edx*4 + 0x10007624]
..
    │ ││    ; CODE XREF from fcn.100074b0 @ 0x1000750c(x)
    │ ││    ; CODE XREFS from switch.0x10007534 @ +0x36(x), +0x5c(x), +0x7a(x)
    │ ││    ; CODE XREF from fcn.100074b0 @ 0x1000761b(x)
│   │ ││    ;-- case 0:                                                ; from 0x1000750c
│   │ ││    ; CODE XREFS from fcn.100074b0 @ 0x1000750c(x), 0x1000752c(x)
│   │ ││    0x10007634      8b4508         mov eax, dword [arg_8h]
│   │ ││    0x10007637      5e             pop esi
│   │ ││    0x10007638      5f             pop edi
│   │ ││    0x10007639      c9             leave
│   │ ││    0x1000763a      c3             ret
..
│   │ ││    ;-- case 1:                                                ; from 0x1000750c
│   │ ││    ; CODE XREF from fcn.100074b0 @ 0x1000750c(x)
│   │ ││    0x1000763c      8a06           mov al, byte [esi]
│   │ ││    0x1000763e      8807           mov byte [edi], al
│   │ ││    0x10007640      8b4508         mov eax, dword [arg_8h]
│   │ ││    0x10007643      5e             pop esi
│   │ ││    0x10007644      5f             pop edi
│   │ ││    0x10007645      c9             leave
│   │ ││    0x10007646      c3             ret
..
│   │ ││    ;-- case 2:                                                ; from 0x1000750c
│   │ ││    ; CODE XREF from fcn.100074b0 @ 0x1000750c(x)
│   │ ││    0x10007648      8a06           mov al, byte [esi]
│   │ ││    0x1000764a      8807           mov byte [edi], al
│   │ ││    0x1000764c      8a4601         mov al, byte [esi + 1]
│   │ ││    0x1000764f      884701         mov byte [edi + 1], al
│   │ ││    0x10007652      8b4508         mov eax, dword [arg_8h]
│   │ ││    0x10007655      5e             pop esi
│   │ ││    0x10007656      5f             pop edi
│   │ ││    0x10007657      c9             leave
│   │ ││    0x10007658      c3             ret
..
│   │ ││    ;-- case 3:                                                ; from 0x1000750c
│   │ ││    ; CODE XREF from fcn.100074b0 @ 0x1000750c(x)
│   │ ││    0x1000765c      8a06           mov al, byte [esi]
│   │ ││    0x1000765e      8807           mov byte [edi], al
│   │ ││    0x10007660      8a4601         mov al, byte [esi + 1]
│   │ ││    0x10007663      884701         mov byte [edi + 1], al
│   │ ││    0x10007666      8a4602         mov al, byte [esi + 2]
│   │ ││    0x10007669      884702         mov byte [edi + 2], al
│   │ ││    0x1000766c      8b4508         mov eax, dword [arg_8h]
│   │ ││    0x1000766f      5e             pop esi
│   │ ││    0x10007670      5f             pop edi
│   │ ││    0x10007671      c9             leave
│   │ ││    0x10007672      c3             ret
..
│   │ ││    ; CODE XREF from fcn.100074b0 @ 0x100074ca(x)
│   │ │└──> 0x10007674      8d7431fc       lea esi, [ecx + esi - 4]
│   │ │     0x10007678      8d7c39fc       lea edi, [ecx + edi - 4]
│   │ │     0x1000767c      f7c703000000   test edi, 3                 ; 3
│   │ │ ┌─< 0x10007682      7524           jne 0x100076a8
│   │ │ │   0x10007684      c1e902         shr ecx, 2
│   │ │ │   0x10007687      83e203         and edx, 3
│   │ │ │   0x1000768a      83f908         cmp ecx, 8                  ; 8
│   │ │┌──< 0x1000768d      720d           jb case.default.0x10007693
│   │ │││   ;-- default:                                               ; from 0x1000769e
│   │ │││   ; CODE XREF from fcn.100074b0 @ 0x1000769e(x)
│   │ │││   0x1000768f      fd             std
│   │ │││   0x10007690      f3a5           rep movsd dword es:[edi], dword [esi]
│   │ │││   0x10007692      fc             cld
│   │ │││   ;-- switch:
│   │ │││   0x10007693      ff2495c077..   jmp dword [edx*4 + 0x100077c0] ; switch table (4 cases) at 0x100077c0
..
│   │ │││   ;-- default:                                               ; from 0x10007693
│   │ │││   ; CODE XREFS from fcn.100074b0 @ 0x1000768d(x), 0x10007693(x)
│   │ │││   ; CODE XREFS from switch.0x100076c0 @ +0x28(x), +0x52(x), +0x80(x)
│ ┌┌─┌─└──> 0x1000769c      f7d9           neg ecx
│ ╎╎│╎│ │   ;-- switch:
│ ╎╎│╎│ │   0x1000769e      ff248d7077..   jmp dword [ecx*4 + 0x10007770] ; switch table (1 cases) at 0x10007770
..
│ ╎╎│╎│ │   ; CODE XREF from fcn.100074b0 @ 0x10007682(x)
│ ╎╎│╎│ └─> 0x100076a8      8bc7           mov eax, edi
│ ╎╎│╎│     0x100076aa      ba03000000     mov edx, 3
│ ╎╎│╎│     0x100076af      83f904         cmp ecx, 4                  ; 4
│ ╎╎│╎│ ┌─< 0x100076b2      720c           jb switch.0x100076c0
│ ╎╎│╎│ │   ;-- default:                                               ; from 0x100076c0
│ ╎╎│╎│ │   ; CODE XREF from fcn.100074b0 @ 0x100076c0(x)
│ ╎╎│╎│ │   0x100076b4      83e003         and eax, 3
│ ╎╎│╎│ │   0x100076b7      2bc8           sub ecx, eax
│ ╎╎│╎│ │   0x100076b9      ff2485c476..   jmp dword [eax*4 + 0x100076c4]
│ ╎╎│╎│ │   ;-- switch:
│ ╎╎│╎│ │   ; CODE XREF from fcn.100074b0 @ 0x100076b2(x)
│ ╎╎│╎│ └─> 0x100076c0      ff248dc077..   jmp dword [ecx*4 + 0x100077c0] ; switch table (4 cases) at 0x100077c0
..
  ╎╎│╎│ │   ; CODE XREF from switch.0x100076c0 @ +0xd(x)
  ╎╎│╎│ │   ; CODE XREF from switch.0x100076c0 @ +0x11(x)
    │││││   ; CODE XREF from switch.0x100076c0 @ +0xa9(x)
│   │ │││   ;-- case 0:                                                ; from 0x1000769e
│   │ │││   ; CODE XREF from fcn.100074b0 @ 0x1000769e(x)
│   │ │││   0x100077b7      ff2495c077..   jmp dword [edx*4 + 0x100077c0]
..
    │ │││   ; XREFS: CODE 0x10007693  CODE 0x100076c0  CODE 0x100076ee  
    │ │││   ; XREFS: CODE 0x10007718  CODE 0x1000774a  CODE 0x100077b7  
    │ │││   ; CODE XREF from switch.0x100076c0 @ +0x94(x)
│   │ ││    ;-- case 0:                                                ; from 0x10007693
│   │ ││    ; CODE XREFS from fcn.100074b0 @ 0x10007693(x), 0x100076c0(x)
│   │ ││    0x100077d0      8b4508         mov eax, dword [arg_8h]
│   │ │     0x100077d3      5e             pop esi
│   │ │     0x100077d4      5f             pop edi
│   │ │     0x100077d5      c9             leave
│   │ │     0x100077d6      c3             ret
..
│   │ │     ;-- case 1:                                                ; from 0x10007693
│   │ │     ; CODE XREFS from fcn.100074b0 @ 0x10007693(x), 0x100076c0(x)
│   │ │     0x100077d8      8a4603         mov al, byte [esi + 3]
│   │ │     0x100077db      884703         mov byte [edi + 3], al
│   │ │     0x100077de      8b4508         mov eax, dword [arg_8h]
│   │ │     0x100077e1      5e             pop esi
│   │ │     0x100077e2      5f             pop edi
│   │ │     0x100077e3      c9             leave
│   │ │     0x100077e4      c3             ret
..
│   │ │     ;-- case 2:                                                ; from 0x10007693
│   │ │     ; CODE XREFS from fcn.100074b0 @ 0x10007693(x), 0x100076c0(x)
│   │ │     0x100077e8      8a4603         mov al, byte [esi + 3]
│   │ │     0x100077eb      884703         mov byte [edi + 3], al
│   │ │     0x100077ee      8a4602         mov al, byte [esi + 2]
│   │ │     0x100077f1      884702         mov byte [edi + 2], al
│   │ │     0x100077f4      8b4508         mov eax, dword [arg_8h]
│   │ │     0x100077f7      5e             pop esi
│   │ │     0x100077f8      5f             pop edi
│   │ │     0x100077f9      c9             leave
│   │ │     0x100077fa      c3             ret
..
│   │ │     ;-- case 3:                                                ; from 0x10007693
│   │ │     ; CODE XREFS from fcn.100074b0 @ 0x10007693(x), 0x100076c0(x)
│   │ │     0x100077fc      8a4603         mov al, byte [esi + 3]
│   │ │     0x100077ff      884703         mov byte [edi + 3], al
│   │ │     0x10007802      8a4602         mov al, byte [esi + 2]
│   │ │     0x10007805      884702         mov byte [edi + 2], al
│   │ │     0x10007808      8a4601         mov al, byte [esi + 1]
│   │ │     0x1000780b      884701         mov byte [edi + 1], al
│   │ │     0x1000780e      8b4508         mov eax, dword [arg_8h]
│   │ │     0x10007811      5e             pop esi
│   │ │     0x10007812      5f             pop edi
│   │ │     0x10007813      c9             leave
└   │ │     0x10007814      c3             ret
=== FUNCTION 0x1000790a fcn.1000790a ===
            ; CALL XREF from fcn.10003df9 @ +0xa0(x)
┌ 23: fcn.1000790a ();
│           0x1000790a      55             push ebp
│           0x1000790b      56             push esi
│           0x1000790c      57             push edi
│           0x1000790d      53             push ebx
│           0x1000790e      8bea           mov ebp, edx
│           0x10007910      33c0           xor eax, eax
│           0x10007912      33db           xor ebx, ebx
│           0x10007914      33d2           xor edx, edx
│           0x10007916      33f6           xor esi, esi
│           0x10007918      33ff           xor edi, edi
│           0x1000791a      ffd1           call ecx
│           0x1000791c      5b             pop ebx
│           0x1000791d      5f             pop edi
│           0x1000791e      5e             pop esi
│           0x1000791f      5d             pop ebp
└           0x10007920      c3             ret
=== FUNCTION 0x1000793a fcn.1000793a ===
            ; CALL XREF from fcn.10003df9 @ +0x12d(x)
┌ 26: fcn.1000793a ();
│           0x1000793a      55             push ebp
│           0x1000793b      8bec           mov ebp, esp
│           0x1000793d      53             push ebx
│           0x1000793e      56             push esi
│           0x1000793f      57             push edi
│           0x10007940      6a00           push 0                      ; PVOID ReturnValue
│           0x10007942      6a00           push 0                      ; PEXCEPTION_RECORD ExceptionRecord
│           0x10007944      684f790010     push 0x1000794f             ; 'Oy' ; PVOID TargetIp
│           0x10007949      51             push ecx                    ; PVOID TargetFrame
│           0x1000794a      e88f280000     call sub.KERNEL32.dll_RtlUnwind ; VOID RtlUnwind(PVOID TargetFrame, PVOID TargetIp, PEXCEPTION_RECORD ExceptionRecord, PVOID ReturnValue)
│           ; DATA XREF from fcn.1000793a @ 0x10007944(r)
│           0x1000794f      5f             pop edi
│           0x10007950      5e             pop esi
│           0x10007951      5b             pop ebx
│           0x10007952      5d             pop ebp
└           0x10007953      c3             ret
=== FUNCTION 0x1000a1de sub.KERNEL32.dll_RtlUnwind ===
            ; CALL XREF from fcn.1000793a @ 0x1000794a(x)
            ; CALL XREF from fcn.1000977a @ +0xf9(x)
┌ 6: VOID sub.KERNEL32.dll_RtlUnwind (PVOID TargetFrame, PVOID TargetIp, PEXCEPTION_RECORD ExceptionRecord, PVOID ReturnValue);
└           0x1000a1de      ff25f4b00010   jmp dword [sym.imp.KERNEL32.dll_RtlUnwind] ; 0x1000b0f4 ; "6\xcf"
=== FUNCTION 0x10007954 fcn.10007954 ===
            ; CALL XREFS from fcn.10003df9 @ +0x144(x), +0x199(x)
┌ 23: fcn.10007954 (int32_t arg_8h, int32_t arg_14h);
│ `- args(sp[0x4..0x8])
│           0x10007954      55             push ebp
│           0x10007955      8b6c2408       mov ebp, dword [arg_8h]
│           0x10007959      52             push edx                    ; int32_t arg_18h
│           0x1000795a      51             push ecx                    ; int32_t arg_14h
│           0x1000795b      ff742414       push dword [arg_14h]        ; int32_t arg_10h
│           0x1000795f      e8b4feffff     call fcn.10007818
│           0x10007964      83c40c         add esp, 0xc
│           0x10007967      5d             pop ebp
└           0x10007968      c20800         ret 8
=== FUNCTION 0x10007818 fcn.10007818 ===
            ; CALL XREFS from fcn.10007818 @ +0xbd(x), +0xe6(x)
            ; CALL XREF from fcn.10007954 @ 0x1000795f(x)
┌ 144: fcn.10007818 (int32_t arg_10h, int32_t arg_14h, int32_t arg_18h);
│ `- args(sp[0x4..0xc]) vars(1:sp[0x20..0x20])
│           0x10007818      53             push ebx
│           0x10007819      56             push esi
│           0x1000781a      57             push edi
│           0x1000781b      8b542410       mov edx, dword [arg_10h]
│           0x1000781f      8b442414       mov eax, dword [arg_14h]
│           0x10007823      8b4c2418       mov ecx, dword [arg_18h]
│           0x10007827      55             push ebp
│           0x10007828      52             push edx
│           0x10007829      50             push eax
│           0x1000782a      51             push ecx
│           0x1000782b      51             push ecx
│           0x1000782c      68a8780010     push 0x100078a8
│           0x10007831      64ff350000..   push dword fs:[0]
│           0x10007838      a100e00010     mov eax, dword [section..data] ; [0x1000e000:4]=0xbb40e64e ; "N\xe6@\xbb\xb1\x19\xbfD\x01"
│           0x1000783d      33c4           xor eax, esp
│           0x1000783f      89442408       mov dword [var_8h], eax
│           0x10007843      6489250000..   mov dword fs:[0], esp
│           ; CODE XREFS from fcn.10007818 @ 0x1000787c(x), 0x10007898(x)
│      ┌┌─> 0x1000784a      8b442430       mov eax, dword [arg_14h]
│      ╎╎   0x1000784e      8b5808         mov ebx, dword [eax + 8]
│      ╎╎   0x10007851      8b4c242c       mov ecx, dword [arg_10h]
│      ╎╎   0x10007855      3319           xor ebx, dword [ecx]
│      ╎╎   0x10007857      8b700c         mov esi, dword [eax + 0xc]
│      ╎╎   0x1000785a      83fefe         cmp esi, 0xfffffffe
│     ┌───< 0x1000785d      743b           je 0x1000789a
│     │╎╎   0x1000785f      8b542434       mov edx, dword [arg_18h]
│     │╎╎   0x10007863      83fafe         cmp edx, 0xfffffffe
│    ┌────< 0x10007866      7404           je 0x1000786c
│    ││╎╎   0x10007868      3bf2           cmp esi, edx
│   ┌─────< 0x1000786a      762e           jbe 0x1000789a
│   │││╎╎   ; CODE XREF from fcn.10007818 @ 0x10007866(x)
│   │└────> 0x1000786c      8d3476         lea esi, [esi + esi*2]
│   │ │╎╎   0x1000786f      8d5cb310       lea ebx, [ebx + esi*4 + 0x10]
│   │ │╎╎   0x10007873      8b0b           mov ecx, dword [ebx]
│   │ │╎╎   0x10007875      89480c         mov dword [eax + 0xc], ecx
│   │ │╎╎   0x10007878      837b0400       cmp dword [ebx + 4], 0
│   │ │└──< 0x1000787c      75cc           jne 0x1000784a
│   │ │ ╎   0x1000787e      6801010000     push 0x101                  ; 257 ; int32_t arg_ch
│   │ │ ╎   0x10007883      8b4308         mov eax, dword [ebx + 8]
│   │ │ ╎   0x10007886      e8ea200000     call fcn.10009975
│   │ │ ╎   0x1000788b      b901000000     mov ecx, 1
│   │ │ ╎   0x10007890      8b4308         mov eax, dword [ebx + 8]
│   │ │ ╎   0x10007893      e8fc200000     call fcn.10009994
│   │ │ └─< 0x10007898      ebb0           jmp 0x1000784a
│   │ │     ; CODE XREFS from fcn.10007818 @ 0x1000785d(x), 0x1000786a(x)
│   └─└───> 0x1000789a      648f050000..   pop dword fs:[0]
│           0x100078a1      83c418         add esp, 0x18
│           0x100078a4      5f             pop edi
│           0x100078a5      5e             pop esi
│           0x100078a6      5b             pop ebx
└           0x100078a7      c3             ret
=== FUNCTION 0x10007921 fcn.10007921 ===
            ; CALL XREF from fcn.10003df9 @ +0x17e(x)
┌ 25: fcn.10007921 ();
│           0x10007921      8bea           mov ebp, edx
│           0x10007923      8bf1           mov esi, ecx
│           0x10007925      8bc1           mov eax, ecx
│           0x10007927      6a01           push 1                      ; 1 ; int32_t arg_ch
│           0x10007929      e847200000     call fcn.10009975
│           0x1000792e      33c0           xor eax, eax
│           0x10007930      33db           xor ebx, ebx
│           0x10007932      33c9           xor ecx, ecx
│           0x10007934      33d2           xor edx, edx
│           0x10007936      33ff           xor edi, edi
└           0x10007938      ffe6           jmp esi
=== FUNCTION 0x10007b96 fcn.10007b96 ===
            ; XREFS: CALL 0x100040d3  CALL 0x10009b5b  CALL 0x10009ec5  
            ; XREFS: CALL 0x10009ef0  CALL 0x10009ef9  CALL 0x10009f05  
┌ 119: fcn.10007b96 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10007b96      8bff           mov edi, edi
│           0x10007b98      55             push ebp
│           0x10007b99      8bec           mov ebp, esp
│           0x10007b9b      8b4508         mov eax, dword [arg_8h]
│           0x10007b9e      83f8fe         cmp eax, 0xfffffffe
│       ┌─< 0x10007ba1      7518           jne 0x10007bbb
│       │   0x10007ba3      e8999fffff     call fcn.10001b41
│       │   0x10007ba8      832000         and dword [eax], 0
│       │   0x10007bab      e87e9fffff     call fcn.10001b2e
│       │   0x10007bb0      c70009000000   mov dword [eax], 9
│       │   0x10007bb6      83c8ff         or eax, 0xffffffff          ; -1
│       │   0x10007bb9      5d             pop ebp
│       │   0x10007bba      c3             ret
│       │   ; CODE XREF from fcn.10007b96 @ 0x10007ba1(x)
│       └─> 0x10007bbb      56             push esi
│           0x10007bbc      33f6           xor esi, esi
│           0x10007bbe      3bc6           cmp eax, esi
│       ┌─< 0x10007bc0      7c22           jl 0x10007be4
│       │   0x10007bc2      3b05b0090110   cmp eax, dword [0x100109b0] ; [0x100109b0:4]=0
│      ┌──< 0x10007bc8      731a           jae 0x10007be4
│      ││   0x10007bca      8bc8           mov ecx, eax
│      ││   0x10007bcc      83e01f         and eax, 0x1f               ; 31
│      ││   0x10007bcf      c1f905         sar ecx, 5
│      ││   0x10007bd2      8b0c8dc009..   mov ecx, dword [ecx*4 + 0x100109c0] ; [0x100109c0:4]=0
│      ││   0x10007bd9      c1e006         shl eax, 6
│      ││   0x10007bdc      03c1           add eax, ecx
│      ││   0x10007bde      f6400401       test byte [eax + 4], 1
│     ┌───< 0x10007be2      7524           jne 0x10007c08
│     │││   ; CODE XREFS from fcn.10007b96 @ 0x10007bc0(x), 0x10007bc8(x)
│     │└└─> 0x10007be4      e8589fffff     call fcn.10001b41
│     │     0x10007be9      8930           mov dword [eax], esi
│     │     0x10007beb      e83e9fffff     call fcn.10001b2e
│     │     0x10007bf0      56             push esi
│     │     0x10007bf1      56             push esi
│     │     0x10007bf2      56             push esi
│     │     0x10007bf3      56             push esi
│     │     0x10007bf4      56             push esi
│     │     0x10007bf5      c70009000000   mov dword [eax], 9
│     │     0x10007bfb      e8c69effff     call fcn.10001ac6
│     │     0x10007c00      83c414         add esp, 0x14
│     │     0x10007c03      83c8ff         or eax, 0xffffffff          ; -1
│     │ ┌─< 0x10007c06      eb02           jmp 0x10007c0a
│     │ │   ; CODE XREF from fcn.10007b96 @ 0x10007be2(x)
│     └───> 0x10007c08      8b00           mov eax, dword [eax]
│       │   ; CODE XREF from fcn.10007b96 @ 0x10007c06(x)
│       └─> 0x10007c0a      5e             pop esi
│           0x10007c0b      5d             pop ebp
└           0x10007c0c      c3             ret
=== FUNCTION 0x10001b54 fcn.10001b54 ===
            ; CALL XREF from fcn.100040ba @ 0x10004114(x)
            ; CALL XREF from fcn.10004258 @ 0x10004932(x)
            ; CALL XREF from fcn.10009eba @ 0x10009f45(x)
┌ 35: fcn.10001b54 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10001b54      8bff           mov edi, edi
│           0x10001b56      55             push ebp
│           0x10001b57      8bec           mov ebp, esp
│           0x10001b59      56             push esi
│           0x10001b5a      e8e2ffffff     call fcn.10001b41
│           0x10001b5f      8b4d08         mov ecx, dword [arg_8h]
│           0x10001b62      51             push ecx
│           0x10001b63      8908           mov dword [eax], ecx
│           0x10001b65      e882ffffff     call fcn.10001aec
│           0x10001b6a      59             pop ecx
│           0x10001b6b      8bf0           mov esi, eax
│           0x10001b6d      e8bcffffff     call fcn.10001b2e
│           0x10001b72      8930           mov dword [eax], esi
│           0x10001b74      5e             pop esi
│           0x10001b75      5d             pop ebp
└           0x10001b76      c3             ret
=== FUNCTION 0x10007c0d fcn.10007c0d ===
            ; CALL XREF from fcn.1000413f @ 0x100041ee(x)
            ; CALL XREF from fcn.1000498b @ 0x10004a0a(x)
            ; CALL XREF from fcn.10009ad6 @ 0x10009b46(x)
            ; CALL XREF from fcn.10009f56 @ 0x10009fd5(x)
┌ 146: fcn.10007c0d (int32_t arg_8h);
│ `- args(sp[0x8..0x8]) vars(2:sp[0x4..0x1c])
│           0x10007c0d      6a0c           push 0xc                    ; 12
│           0x10007c0f      6850c80010     push 0x1000c850
│           0x10007c14      e89bc1ffff     call fcn.10003db4
│           0x10007c19      8b7d08         mov edi, dword [arg_8h]
│           0x10007c1c      8bc7           mov eax, edi
│           0x10007c1e      c1f805         sar eax, 5
│           0x10007c21      8bf7           mov esi, edi
│           0x10007c23      83e61f         and esi, 0x1f               ; 31
│           0x10007c26      c1e606         shl esi, 6
│           0x10007c29      033485c009..   add esi, dword [eax*4 + 0x100109c0] ; [0x100109c0:4]=0
│           0x10007c30      c745e40100..   mov dword [var_1ch], 1
│           0x10007c37      33db           xor ebx, ebx
│           0x10007c39      395e08         cmp dword [esi + 8], ebx
│       ┌─< 0x10007c3c      7536           jne 0x10007c74
│       │   0x10007c3e      6a0a           push 0xa                    ; 10
│       │   0x10007c40      e8ace0ffff     call fcn.10005cf1
│       │   0x10007c45      59             pop ecx
│       │   0x10007c46      895dfc         mov dword [var_4h], ebx
│       │   0x10007c49      395e08         cmp dword [esi + 8], ebx
│      ┌──< 0x10007c4c      751a           jne 0x10007c68
│      ││   0x10007c4e      68a00f0000     push 0xfa0                  ; 4000
│      ││   0x10007c53      8d460c         lea eax, [esi + 0xc]
│      ││   0x10007c56      50             push eax
│      ││   0x10007c57      e8eaf6ffff     call fcn.10007346
│      ││   0x10007c5c      59             pop ecx
│      ││   0x10007c5d      59             pop ecx
│      ││   0x10007c5e      85c0           test eax, eax
│     ┌───< 0x10007c60      7503           jne 0x10007c65
│     │││   0x10007c62      895de4         mov dword [var_1ch], ebx
│     │││   ; CODE XREF from fcn.10007c0d @ 0x10007c60(x)
│     └───> 0x10007c65      ff4608         inc dword [esi + 8]
│      ││   ; CODE XREF from fcn.10007c0d @ 0x10007c4c(x)
│      └──> 0x10007c68      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294
│       │   0x10007c6f      e830000000     call fcn.10007ca4
│       │   ; CODE XREF from fcn.10007c0d @ 0x10007c3c(x)
│       └─> 0x10007c74      395de4         cmp dword [var_1ch], ebx
│       ┌─< 0x10007c77      741d           je 0x10007c96
│       │   0x10007c79      8bc7           mov eax, edi
│       │   0x10007c7b      c1f805         sar eax, 5
│       │   0x10007c7e      83e71f         and edi, 0x1f               ; 31
│       │   0x10007c81      c1e706         shl edi, 6
│       │   0x10007c84      8b0485c009..   mov eax, dword [eax*4 + 0x100109c0] ; [0x100109c0:4]=0
│       │   0x10007c8b      8d44380c       lea eax, [eax + edi + 0xc]
│       │   0x10007c8f      50             push eax                    ; LPCRITICAL_SECTION lpCriticalSection
│       │   0x10007c90      ff15c4b00010   call dword [sym.imp.KERNEL32.dll_EnterCriticalSection] ; 0x1000b0c4 ; "Z\xce" ; VOID EnterCriticalSection(LPCRITICAL_SECTION lpCriticalSection)
│       │   ; CODE XREF from fcn.10007c0d @ 0x10007c77(x)
│       └─> 0x10007c96      8b45e4         mov eax, dword [var_1ch]
│           0x10007c99      e85bc1ffff     call fcn.10003df9
└           0x10007c9e      c3             ret
=== FUNCTION 0x100040ba fcn.100040ba ===
            ; CALL XREF from fcn.1000413f @ 0x1000420c(x)
            ; CALL XREF from fcn.10004258 @ 0x10004337(x)
┌ 133: fcn.100040ba (int32_t arg_8h, int32_t arg_ch, int32_t arg_10h, DWORD dwMoveMethod);
│ `- args(sp[0x4..0x10]) vars(2:sp[0x8..0xc])
│           0x100040ba      8bff           mov edi, edi
│           0x100040bc      55             push ebp
│           0x100040bd      8bec           mov ebp, esp
│           0x100040bf      51             push ecx
│           0x100040c0      51             push ecx
│           0x100040c1      8b450c         mov eax, dword [arg_ch]
│           0x100040c4      56             push esi
│           0x100040c5      8b7508         mov esi, dword [arg_8h]
│           0x100040c8      8945f8         mov dword [lDistanceToMove], eax
│           0x100040cb      8b4510         mov eax, dword [arg_10h]
│           0x100040ce      57             push edi
│           0x100040cf      56             push esi
│           0x100040d0      8945fc         mov dword [lpDistanceToMoveHigh], eax
│           0x100040d3      e8be3a0000     call fcn.10007b96
│           0x100040d8      83cfff         or edi, 0xffffffff          ; -1
│           0x100040db      59             pop ecx
│           0x100040dc      3bc7           cmp eax, edi
│       ┌─< 0x100040de      7511           jne 0x100040f1
│       │   0x100040e0      e849daffff     call fcn.10001b2e
│       │   0x100040e5      c70009000000   mov dword [eax], 9
│       │   ; CODE XREF from fcn.100040ba @ 0x1000411a(x)
│      ┌──> 0x100040eb      8bc7           mov eax, edi
│      ╎│   0x100040ed      8bd7           mov edx, edi
│     ┌───< 0x100040ef      eb4a           jmp 0x1000413b
│     │╎│   ; CODE XREF from fcn.100040ba @ 0x100040de(x)
│     │╎└─> 0x100040f1      ff7514         push dword [dwMoveMethod]   ; DWORD dwMoveMethod
│     │╎    0x100040f4      8d4dfc         lea ecx, [lpDistanceToMoveHigh]
│     │╎    0x100040f7      51             push ecx                    ; PLONG lpDistanceToMoveHigh
│     │╎    0x100040f8      ff75f8         push dword [lDistanceToMove] ; LONG lDistanceToMove
│     │╎    0x100040fb      50             push eax                    ; HANDLE hFile
│     │╎    0x100040fc      ff15b4b00010   call dword [sym.imp.KERNEL32.dll_SetFilePointer] ; 0x1000b0b4 ; DWORD SetFilePointer(HANDLE hFile, LONG lDistanceToMove, PLONG lpDistanceToMoveHigh, DWORD dwMoveMethod)
│     │╎    0x10004102      8945f8         mov dword [lDistanceToMove], eax
│     │╎    0x10004105      3bc7           cmp eax, edi
│     │╎┌─< 0x10004107      7513           jne 0x1000411c
│     │╎│   0x10004109      ff1514b00010   call dword [sym.imp.KERNEL32.dll_GetLastError] ; 0x1000b014 ; DWORD GetLastError(void)
│     │╎│   0x1000410f      85c0           test eax, eax
│    ┌────< 0x10004111      7409           je 0x1000411c
│    ││╎│   0x10004113      50             push eax
│    ││╎│   0x10004114      e83bdaffff     call fcn.10001b54
│    ││╎│   0x10004119      59             pop ecx
│    ││└──< 0x1000411a      ebcf           jmp 0x100040eb
│    ││ │   ; CODE XREFS from fcn.100040ba @ 0x10004107(x), 0x10004111(x)
│    └──└─> 0x1000411c      8bc6           mov eax, esi
│     │     0x1000411e      c1f805         sar eax, 5
│     │     0x10004121      8b0485c009..   mov eax, dword [eax*4 + 0x100109c0] ; [0x100109c0:4]=0
│     │     0x10004128      83e61f         and esi, 0x1f               ; 31
│     │     0x1000412b      c1e606         shl esi, 6
│     │     0x1000412e      8d443004       lea eax, [eax + esi + 4]
│     │     0x10004132      8020fd         and byte [eax], 0xfd        ; [0xfd:1]=255 ; 253
│     │     0x10004135      8b45f8         mov eax, dword [lDistanceToMove]
│     │     0x10004138      8b55fc         mov edx, dword [lpDistanceToMoveHigh]
│     │     ; CODE XREF from fcn.100040ba @ 0x100040ef(x)
│     └───> 0x1000413b      5f             pop edi
│           0x1000413c      5e             pop esi
│           0x1000413d      c9             leave
└           0x1000413e      c3             ret
=== FUNCTION 0x1000424e fcn.1000424e ===
            ; CALL XREF from fcn.1000413f @ 0x1000423d(x)
┌ 10: fcn.1000424e (int32_t arg_8h);
│ `- args(sp[0x8..0x8])
│           0x1000424e      ff7508         push dword [arg_8h]         ; int32_t arg_8h
│           0x10004251      e8573a0000     call fcn.10007cad
│           0x10004256      59             pop ecx
└           0x10004257      c3             ret
=== FUNCTION 0x10007cad fcn.10007cad ===
            ; CALL XREF from fcn.1000424e @ 0x10004251(x)
            ; CALL XREF from fcn.10004a5d @ 0x10004a60(x)
            ; CALL XREF from fcn.10009bad @ 0x10009bb0(x)
            ; CALL XREF from fcn.1000a019 @ 0x1000a01c(x)
┌ 39: fcn.10007cad (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10007cad      8bff           mov edi, edi
│           0x10007caf      55             push ebp
│           0x10007cb0      8bec           mov ebp, esp
│           0x10007cb2      8b4508         mov eax, dword [arg_8h]
│           0x10007cb5      8bc8           mov ecx, eax
│           0x10007cb7      83e01f         and eax, 0x1f               ; 31
│           0x10007cba      c1f905         sar ecx, 5
│           0x10007cbd      8b0c8dc009..   mov ecx, dword [ecx*4 + 0x100109c0] ; [0x100109c0:4]=0
│           0x10007cc4      c1e006         shl eax, 6
│           0x10007cc7      8d44010c       lea eax, [ecx + eax + 0xc]
│           0x10007ccb      50             push eax                    ; LPCRITICAL_SECTION lpCriticalSection
│           0x10007ccc      ff15c8b00010   call dword [sym.imp.KERNEL32.dll_LeaveCriticalSection] ; 0x1000b0c8 ; "r\xce" ; VOID LeaveCriticalSection(LPCRITICAL_SECTION lpCriticalSection)
│           0x10007cd2      5d             pop ebp
└           0x10007cd3      c3             ret
=== FUNCTION 0x10007da0 fcn.10007da0 ===
            ; CALL XREF from fcn.10004258 @ 0x10004262(x)
            ; CODE XREF from fcn.10009dc0 @ 0x10009dd1(x)
            ; CODE XREF from fcn.10009dc0 @ +0x27(x)
┌ 43: fcn.10007da0 (int32_t arg_4h);
│ `- args()
│           0x10007da0      51             push ecx
│           0x10007da1      8d4c2404       lea ecx, [arg_4h]
│           0x10007da5      2bc8           sub ecx, eax
│           0x10007da7      1bc0           sbb eax, eax
│           0x10007da9      f7d0           not eax
│           0x10007dab      23c8           and ecx, eax
│           0x10007dad      8bc4           mov eax, esp
│           0x10007daf      2500f0ffff     and eax, 0xfffff000
│           ; CODE XREF from fcn.10007da0 @ 0x10007dc9(x)
│       ┌─> 0x10007db4      3bc8           cmp ecx, eax
│      ┌──< 0x10007db6      720a           jb 0x10007dc2
│      │╎   0x10007db8      8bc1           mov eax, ecx
│      │╎   0x10007dba      59             pop ecx
│      │╎   0x10007dbb      94             xchg esp, eax
│      │╎   0x10007dbc      8b00           mov eax, dword [eax]
│      │╎   0x10007dbe      890424         mov dword [esp], eax
│      │╎   0x10007dc1      c3             ret
│      │╎   ; CODE XREF from fcn.10007da0 @ 0x10007db6(x)
│      └──> 0x10007dc2      2d00100000     sub eax, 0x1000
│       ╎   0x10007dc7      8500           test dword [eax], eax
└       └─< 0x10007dc9      ebe9           jmp 0x10007db4
=== FUNCTION 0x10005ac4 fcn.10005ac4 ===
            ; CALL XREF from fcn.10004258 @ 0x1000440f(x)
┌ 19: fcn.10005ac4 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10005ac4      8bff           mov edi, edi
│           0x10005ac6      55             push ebp
│           0x10005ac7      8bec           mov ebp, esp
│           0x10005ac9      6a00           push 0
│           0x10005acb      ff7508         push dword [arg_8h]
│           0x10005ace      e8b9ffffff     call fcn.10005a8c
│           0x10005ad3      59             pop ecx
│           0x10005ad4      59             pop ecx
│           0x10005ad5      5d             pop ebp
└           0x10005ad6      c3             ret
=== FUNCTION 0x10005a72 fcn.10005a72 ===
            ; CALL XREFS from fcn.10004258 @ 0x10004439(x), 0x1000445d(x)
┌ 26: fcn.10005a72 (int32_t arg_8h, int32_t arg_ch, int32_t arg_10h);
│ `- args(sp[0x4..0xc])
│           0x10005a72      8bff           mov edi, edi
│           0x10005a74      55             push ebp
│           0x10005a75      8bec           mov ebp, esp
│           0x10005a77      6a00           push 0
│           0x10005a79      ff7510         push dword [arg_10h]
│           0x10005a7c      ff750c         push dword [arg_ch]
│           0x10005a7f      ff7508         push dword [arg_8h]
│           0x10005a82      e8d4feffff     call fcn.1000595b
│           0x10005a87      83c410         add esp, 0x10
│           0x10005a8a      5d             pop ebp
└           0x10005a8b      c3             ret
=== FUNCTION 0x10007cd4 fcn.10007cd4 ===
            ; CALL XREFS from fcn.10004258 @ 0x10004574(x), 0x100045a1(x)
┌ 197: fcn.10007cd4 (LPCWCH lpBuffer);
│ `- args(sp[0x4..0x4]) vars(3:sp[0x8..0x14])
│           0x10007cd4      8bff           mov edi, edi
│           0x10007cd6      55             push ebp
│           0x10007cd7      8bec           mov ebp, esp
│           0x10007cd9      83ec10         sub esp, 0x10
│           0x10007cdc      a100e00010     mov eax, dword [section..data] ; [0x1000e000:4]=0xbb40e64e ; "N\xe6@\xbb\xb1\x19\xbfD\x01"
│           0x10007ce1      33c5           xor eax, ebp
│           0x10007ce3      8945fc         mov dword [var_4h], eax
│           0x10007ce6      56             push esi
│           0x10007ce7      33f6           xor esi, esi
│           0x10007ce9      393590ec0010   cmp dword [0x1000ec90], esi ; [0x1000ec90:4]=2
│       ┌─< 0x10007cef      744f           je 0x10007d40
│       │   0x10007cf1      833dc8ed00..   cmp dword [0x1000edc8], 0xfffffffe ; [0x1000edc8:4]=0xfffffffe
│      ┌──< 0x10007cf8      7505           jne 0x10007cff
│      ││   0x10007cfa      e8981c0000     call fcn.10009997
│      ││   ; CODE XREF from fcn.10007cd4 @ 0x10007cf8(x)
│      └──> 0x10007cff      a1c8ed0010     mov eax, dword [0x1000edc8] ; [0x1000edc8:4]=0xfffffffe
│       │   0x10007d04      83f8ff         cmp eax, 0xffffffff
│      ┌──< 0x10007d07      7507           jne 0x10007d10
│      ││   ; CODE XREFS from fcn.10007cd4 @ 0x10007d2d(x), 0x10007d38(x), 0x10007d65(x), 0x10007d7a(x)
│  ┌┌┌┌───> 0x10007d09      b8ffff0000     mov eax, 0xffff
│ ┌───────< 0x10007d0e      eb70           jmp 0x10007d80
│ │╎╎╎╎││   ; CODE XREF from fcn.10007cd4 @ 0x10007d07(x)
│ │╎╎╎╎└──> 0x10007d10      56             push esi                    ; LPVOID lpReserved
│ │╎╎╎╎ │   0x10007d11      8d4df0         lea ecx, [lpNumberOfCharsWritten]
│ │╎╎╎╎ │   0x10007d14      51             push ecx                    ; LPDWORD lpNumberOfCharsWritten
│ │╎╎╎╎ │   0x10007d15      6a01           push 1                      ; 1 ; DWORD nNumberOfCharsToWrite
│ │╎╎╎╎ │   0x10007d17      8d4d08         lea ecx, [lpBuffer]
│ │╎╎╎╎ │   0x10007d1a      51             push ecx                    ; const VOID *lpBuffer
│ │╎╎╎╎ │   0x10007d1b      50             push eax                    ; HANDLE hConsoleOutput
│ │╎╎╎╎ │   0x10007d1c      ff1504b10010   call dword [sym.imp.KERNEL32.dll_WriteConsoleW] ; 0x1000b104 ; "x\xcf" ; BOOL WriteConsoleW(HANDLE hConsoleOutput, const VOID *lpBuffer, DWORD nNumberOfCharsToWrite, LPDWORD lpNumberOfCharsWritten, LPVOID lpReserved)
│ │╎╎╎╎ │   0x10007d22      85c0           test eax, eax
│ │╎╎╎╎┌──< 0x10007d24      7567           jne 0x10007d8d
│ │╎╎╎╎││   0x10007d26      833d90ec00..   cmp dword [0x1000ec90], 2   ; [0x1000ec90:4]=2
│ │└──────< 0x10007d2d      75da           jne 0x10007d09
│ │ ╎╎╎││   0x10007d2f      ff1514b00010   call dword [sym.imp.KERNEL32.dll_GetLastError] ; 0x1000b014 ; DWORD GetLastError(void)
│ │ ╎╎╎││   0x10007d35      83f878         cmp eax, 0x78               ; 'x' ; 120
│ │ └─────< 0x10007d38      75cf           jne 0x10007d09
│ │  ╎╎││   0x10007d3a      893590ec0010   mov dword [0x1000ec90], esi ; [0x1000ec90:4]=2
│ │  ╎╎││   ; CODE XREF from fcn.10007cd4 @ 0x10007cef(x)
│ │  ╎╎│└─> 0x10007d40      56             push esi
│ │  ╎╎│    0x10007d41      56             push esi
│ │  ╎╎│    0x10007d42      6a05           push 5                      ; 5
│ │  ╎╎│    0x10007d44      8d45f4         lea eax, [var_ch]
│ │  ╎╎│    0x10007d47      50             push eax
│ │  ╎╎│    0x10007d48      6a01           push 1                      ; 1
│ │  ╎╎│    0x10007d4a      8d4508         lea eax, [lpBuffer]
│ │  ╎╎│    0x10007d4d      50             push eax
│ │  ╎╎│    0x10007d4e      56             push esi
│ │  ╎╎│    0x10007d4f      ff1500b10010   call dword [sym.imp.KERNEL32.dll_GetConsoleOutputCP] ; 0x1000b100 ; "b\xcf" ; UINT GetConsoleOutputCP(void)
│ │  ╎╎│    0x10007d55      50             push eax                    ; UINT CodePage
│ │  ╎╎│    0x10007d56      ff1594b00010   call dword [sym.imp.KERNEL32.dll_WideCharToMultiByte] ; 0x1000b094 ; "f\xcd" ; int WideCharToMultiByte(UINT CodePage, DWORD dwFlags, LPCWCH lpWideCharStr, int cchWideChar, LPSTR lpMultiByteStr, int cbMultiByte, LPCCH lpDefaultChar, LPBOOL lpUsedDefaultChar)
│ │  ╎╎│    0x10007d5c      8b0dc8ed0010   mov ecx, dword [0x1000edc8] ; [0x1000edc8:4]=0xfffffffe
│ │  ╎╎│    0x10007d62      83f9ff         cmp ecx, 0xffffffff
│ │  └────< 0x10007d65      74a2           je 0x10007d09
│ │   ╎│    0x10007d67      56             push esi                    ; LPVOID lpReserved
│ │   ╎│    0x10007d68      8d55f0         lea edx, [lpNumberOfCharsWritten]
│ │   ╎│    0x10007d6b      52             push edx                    ; LPDWORD lpNumberOfCharsWritten
│ │   ╎│    0x10007d6c      50             push eax                    ; DWORD nNumberOfCharsToWrite
│ │   ╎│    0x10007d6d      8d45f4         lea eax, [var_ch]
│ │   ╎│    0x10007d70      50             push eax                    ; const VOID *lpBuffer
│ │   ╎│    0x10007d71      51             push ecx                    ; HANDLE hConsoleOutput
│ │   ╎│    0x10007d72      ff15fcb00010   call dword [sym.imp.KERNEL32.dll_WriteConsoleA] ; 0x1000b0fc ; "R\xcf" ; BOOL WriteConsoleA(HANDLE hConsoleOutput, const VOID *lpBuffer, DWORD nNumberOfCharsToWrite, LPDWORD lpNumberOfCharsWritten, LPVOID lpReserved)
│ │   ╎│    0x10007d78      85c0           test eax, eax
│ │   └───< 0x10007d7a      748d           je 0x10007d09
│ │    │    ; CODE XREF from fcn.10007cd4 @ 0x10007d97(x)
│ │    │┌─> 0x10007d7c      668b4508       mov ax, word [lpBuffer]
│ │    │╎   ; CODE XREF from fcn.10007cd4 @ 0x10007d0e(x)
│ └───────> 0x10007d80      8b4dfc         mov ecx, dword [var_4h]
│      │╎   0x10007d83      33cd           xor ecx, ebp
│      │╎   0x10007d85      5e             pop esi
│      │╎   0x10007d86      e88995ffff     call fcn.10001314
│      │╎   0x10007d8b      c9             leave
│      │╎   0x10007d8c      c3             ret
│      │╎   ; CODE XREF from fcn.10007cd4 @ 0x10007d24(x)
│      └──> 0x10007d8d      c70590ec00..   mov dword [0x1000ec90], 1   ; [0x1000ec90:4]=2
└       └─< 0x10007d97      ebe3           jmp 0x10007d7c
=== FUNCTION 0x10004258 fcn.10004258 ===
            ; CALL XREF from fcn.1000498b @ 0x10004a25(x)
┌ 1843: fcn.10004258 (int32_t arg_8h, int32_t arg_ch, LPCVOID lpBuffer);
│ `- args(sp[0x4..0xc]) vars(17:sp[0x8..0x1ae8])
│           0x10004258      8bff           mov edi, edi
│           0x1000425a      55             push ebp
│           0x1000425b      8bec           mov ebp, esp
│           0x1000425d      b8e41a0000     mov eax, 0x1ae4
│           0x10004262      e8393b0000     call fcn.10007da0
│           0x10004267      a100e00010     mov eax, dword [section..data] ; [0x1000e000:4]=0xbb40e64e ; "N\xe6@\xbb\xb1\x19\xbfD\x01"
│           0x1000426c      33c5           xor eax, ebp
│           0x1000426e      8945fc         mov dword [var_4h], eax
│           0x10004271      8b450c         mov eax, dword [arg_ch]
│           0x10004274      56             push esi
│           0x10004275      33f6           xor esi, esi
│           0x10004277      898534e5ffff   mov dword [var_1acch], eax
│           0x1000427d      89b538e5ffff   mov dword [var_1ac8h], esi
│           0x10004283      89b530e5ffff   mov dword [var_1ad0h], esi
│           0x10004289      397510         cmp dword [lpBuffer], esi
│       ┌─< 0x1000428c      7507           jne 0x10004295
│       │   0x1000428e      33c0           xor eax, eax
│      ┌──< 0x10004290      e9e9060000     jmp 0x1000497e
│      ││   ; CODE XREF from fcn.10004258 @ 0x1000428c(x)
│      │└─> 0x10004295      3bc6           cmp eax, esi
│      │┌─< 0x10004297      7527           jne 0x100042c0
│      ││   0x10004299      e8a3d8ffff     call fcn.10001b41
│      ││   0x1000429e      8930           mov dword [eax], esi
│      ││   0x100042a0      e889d8ffff     call fcn.10001b2e
│      ││   0x100042a5      56             push esi
│      ││   0x100042a6      56             push esi
│      ││   0x100042a7      56             push esi
│      ││   0x100042a8      56             push esi
│      ││   0x100042a9      56             push esi
│      ││   0x100042aa      c70016000000   mov dword [eax], 0x16       ; [0x16:4]=-1 ; 22
│      ││   0x100042b0      e811d8ffff     call fcn.10001ac6
│      ││   0x100042b5      83c414         add esp, 0x14
│      ││   0x100042b8      83c8ff         or eax, 0xffffffff          ; -1
│     ┌───< 0x100042bb      e9be060000     jmp 0x1000497e
│     │││   ; CODE XREF from fcn.10004258 @ 0x10004297(x)
│     ││└─> 0x100042c0      53             push ebx
│     ││    0x100042c1      57             push edi
│     ││    0x100042c2      8b7d08         mov edi, dword [arg_8h]
│     ││    0x100042c5      8bc7           mov eax, edi
│     ││    0x100042c7      c1f805         sar eax, 5
│     ││    0x100042ca      8d3485c009..   lea esi, [eax*4 + 0x100109c0]
│     ││    0x100042d1      8b06           mov eax, dword [esi]
│     ││    0x100042d3      83e71f         and edi, 0x1f               ; 31
│     ││    0x100042d6      c1e706         shl edi, 6
│     ││    0x100042d9      03c7           add eax, edi
│     ││    0x100042db      8a5824         mov bl, byte [eax + 0x24]
│     ││    0x100042de      02db           add bl, bl
│     ││    0x100042e0      d0fb           sar bl, 1
│     ││    0x100042e2      89b528e5ffff   mov dword [var_1ad8h], esi
│     ││    0x100042e8      889d27e5ffff   mov byte [var_1ad9h], bl
│     ││    0x100042ee      80fb02         cmp bl, 2                   ; 2
│     ││┌─< 0x100042f1      7405           je 0x100042f8
│     │││   0x100042f3      80fb01         cmp bl, 1                   ; 1
│    ┌────< 0x100042f6      7530           jne 0x10004328
│    ││││   ; CODE XREF from fcn.10004258 @ 0x100042f1(x)
│    │││└─> 0x100042f8      8b4d10         mov ecx, dword [lpBuffer]
│    │││    0x100042fb      f7d1           not ecx
│    │││    0x100042fd      f6c101         test cl, 1                  ; 1
│    │││┌─< 0x10004300      7526           jne 0x10004328
│    ││││   0x10004302      e83ad8ffff     call fcn.10001b41
│    ││││   0x10004307      33f6           xor esi, esi
│    ││││   0x10004309      8930           mov dword [eax], esi
│    ││││   0x1000430b      e81ed8ffff     call fcn.10001b2e
│    ││││   0x10004310      56             push esi
│    ││││   0x10004311      56             push esi
│    ││││   0x10004312      56             push esi
│    ││││   0x10004313      56             push esi
│    ││││   0x10004314      56             push esi
│    ││││   0x10004315      c70016000000   mov dword [eax], 0x16       ; [0x16:4]=-1 ; 22
│    ││││   0x1000431b      e8a6d7ffff     call fcn.10001ac6
│    ││││   0x10004320      83c414         add esp, 0x14
│   ┌─────< 0x10004323      e943060000     jmp 0x1000496b
│   │││││   ; CODE XREFS from fcn.10004258 @ 0x100042f6(x), 0x10004300(x)
│   │└──└─> 0x10004328      f6400420       test byte [eax + 4], 0x20
│   │ ││┌─< 0x1000432c      7411           je 0x1000433f
│   │ │││   0x1000432e      6a02           push 2                      ; 2
│   │ │││   0x10004330      6a00           push 0
│   │ │││   0x10004332      6a00           push 0
│   │ │││   0x10004334      ff7508         push dword [arg_8h]
│   │ │││   0x10004337      e87efdffff     call fcn.100040ba
│   │ │││   0x1000433c      83c410         add esp, 0x10
│   │ │││   ; CODE XREF from fcn.10004258 @ 0x1000432c(x)
│   │ ││└─> 0x1000433f      ff7508         push dword [arg_8h]
│   │ ││    0x10004342      e869070000     call fcn.10004ab0
│   │ ││    0x10004347      59             pop ecx
│   │ ││    0x10004348      85c0           test eax, eax
│   │ ││┌─< 0x1000434a      0f849d020000   je 0x100045ed
│   │ │││   0x10004350      8b06           mov eax, dword [esi]
│   │ │││   0x10004352      f644070480     test byte [edi + eax + 4], 0x80
│   │┌────< 0x10004357      0f8490020000   je 0x100045ed
│   │││││   0x1000435d      e80fe9ffff     call fcn.10002c71
│   │││││   0x10004362      8b406c         mov eax, dword [eax + 0x6c]
│   │││││   0x10004365      33c9           xor ecx, ecx
│   │││││   0x10004367      394814         cmp dword [eax + 0x14], ecx
│   │││││   0x1000436a      8d851ce5ffff   lea eax, [hConsoleHandle]
│   │││││   0x10004370      0f94c1         sete cl
│   │││││   0x10004373      50             push eax                    ; HANDLE hConsoleHandle
│   │││││   0x10004374      8b06           mov eax, dword [esi]
│   │││││   0x10004376      ff3407         push dword [edi + eax]
│   │││││   0x10004379      898d20e5ffff   mov dword [var_1ae0h], ecx
│   │││││   0x1000437f      ff15c0b00010   call dword [sym.imp.KERNEL32.dll_GetConsoleMode] ; 0x1000b0c0 ; "H\xce" ; BOOL GetConsoleMode(HANDLE hConsoleHandle, LPDWORD lpMode)
│   │││││   0x10004385      85c0           test eax, eax
│  ┌──────< 0x10004387      0f8460020000   je 0x100045ed
│  ││││││   0x1000438d      33c9           xor ecx, ecx
│  ││││││   0x1000438f      398d20e5ffff   cmp dword [var_1ae0h], ecx
│ ┌───────< 0x10004395      7408           je 0x1000439f
│ │││││││   0x10004397      84db           test bl, bl
│ ────────< 0x10004399      0f8450020000   je 0x100045ef
│ │││││││   ; CODE XREF from fcn.10004258 @ 0x10004395(x)
│ └───────> 0x1000439f      ff15bcb00010   call dword [sym.imp.KERNEL32.dll_GetConsoleCP] ; 0x1000b0bc ; "8\xce" ; UINT GetConsoleCP(void)
│  ││││││   0x100043a5      8b9d34e5ffff   mov ebx, dword [var_1acch]
│  ││││││   0x100043ab      89851ce5ffff   mov dword [hConsoleHandle], eax
│  ││││││   0x100043b1      33c0           xor eax, eax
│  ││││││   0x100043b3      89853ce5ffff   mov dword [nNumberOfBytesToWrite], eax
│  ││││││   0x100043b9      394510         cmp dword [lpBuffer], eax
│ ┌───────< 0x100043bc      0f8642050000   jbe 0x10004904
│ │││││││   0x100043c2      898544e5ffff   mov dword [var_1abch], eax
│ │││││││   ; CODE XREF from fcn.10004258 @ 0x100045c9(x)
│ ────────> 0x100043c8      8a8527e5ffff   mov al, byte [var_1ad9h]
│ │││││││   0x100043ce      84c0           test al, al
│ ────────< 0x100043d0      0f8567010000   jne 0x1000453d
│ │││││││   0x100043d6      8a0b           mov cl, byte [ebx]
│ │││││││   0x100043d8      8bb528e5ffff   mov esi, dword [var_1ad8h]
│ │││││││   0x100043de      33c0           xor eax, eax
│ │││││││   0x100043e0      80f90a         cmp cl, 0xa                 ; 10
│ │││││││   0x100043e3      0f94c0         sete al
│ │││││││   0x100043e6      898520e5ffff   mov dword [var_1ae0h], eax
│ │││││││   0x100043ec      8b06           mov eax, dword [esi]
│ │││││││   0x100043ee      03c7           add eax, edi
│ │││││││   0x100043f0      83783800       cmp dword [eax + 0x38], 0
│ ────────< 0x100043f4      7415           je 0x1000440b
│ │││││││   0x100043f6      8a5034         mov dl, byte [eax + 0x34]
│ │││││││   0x100043f9      8855f4         mov byte [hFile], dl
│ │││││││   0x100043fc      884df5         mov byte [var_bh], cl
│ │││││││   0x100043ff      83603800       and dword [eax + 0x38], 0
│ │││││││   0x10004403      6a02           push 2                      ; 2
│ │││││││   0x10004405      8d45f4         lea eax, [hFile]
│ │││││││   0x10004408      50             push eax
│ ────────< 0x10004409      eb4b           jmp 0x10004456
│ │││││││   ; CODE XREF from fcn.10004258 @ 0x100043f4(x)
│ ────────> 0x1000440b      0fbec1         movsx eax, cl
│ │││││││   0x1000440e      50             push eax
│ │││││││   0x1000440f      e8b0160000     call fcn.10005ac4
│ │││││││   0x10004414      59             pop ecx
│ │││││││   0x10004415      85c0           test eax, eax
│ ────────< 0x10004417      743a           je 0x10004453
│ │││││││   0x10004419      8b8d34e5ffff   mov ecx, dword [var_1acch]
│ │││││││   0x1000441f      2bcb           sub ecx, ebx
│ │││││││   0x10004421      034d10         add ecx, dword [lpBuffer]
│ │││││││   0x10004424      33c0           xor eax, eax
│ │││││││   0x10004426      40             inc eax
│ │││││││   0x10004427      3bc8           cmp ecx, eax
│ ────────< 0x10004429      0f86a5010000   jbe 0x100045d4
│ │││││││   0x1000442f      6a02           push 2                      ; 2
│ │││││││   0x10004431      8d8540e5ffff   lea eax, [lpWideCharStr]
│ │││││││   0x10004437      53             push ebx
│ │││││││   0x10004438      50             push eax
│ │││││││   0x10004439      e834160000     call fcn.10005a72
│ │││││││   0x1000443e      83c40c         add esp, 0xc
│ │││││││   0x10004441      83f8ff         cmp eax, 0xffffffff
│ ────────< 0x10004444      0f84b1040000   je 0x100048fb
│ │││││││   0x1000444a      43             inc ebx
│ │││││││   0x1000444b      ff8544e5ffff   inc dword [var_1abch]
│ ────────< 0x10004451      eb1b           jmp 0x1000446e
│ │││││││   ; CODE XREF from fcn.10004258 @ 0x10004417(x)
│ ────────> 0x10004453      6a01           push 1                      ; 1
│ │││││││   0x10004455      53             push ebx
│ │││││││   ; CODE XREF from fcn.10004258 @ 0x10004409(x)
│ ────────> 0x10004456      8d8540e5ffff   lea eax, [lpWideCharStr]
│ │││││││   0x1000445c      50             push eax
│ │││││││   0x1000445d      e810160000     call fcn.10005a72
│ │││││││   0x10004462      83c40c         add esp, 0xc
│ │││││││   0x10004465      83f8ff         cmp eax, 0xffffffff
│ ────────< 0x10004468      0f848d040000   je 0x100048fb
│ │││││││   ; CODE XREF from fcn.10004258 @ 0x10004451(x)
│ ────────> 0x1000446e      33c0           xor eax, eax
│ │││││││   0x10004470      50             push eax
│ │││││││   0x10004471      50             push eax
│ │││││││   0x10004472      6a05           push 5                      ; 5
│ │││││││   0x10004474      8d4df4         lea ecx, [hFile]
│ │││││││   0x10004477      51             push ecx
│ │││││││   0x10004478      6a01           push 1                      ; 1
│ │││││││   0x1000447a      8d8d40e5ffff   lea ecx, [lpWideCharStr]
│ │││││││   0x10004480      51             push ecx                    ; LPCWCH lpWideCharStr
│ │││││││   0x10004481      50             push eax                    ; DWORD dwFlags
│ │││││││   0x10004482      ffb51ce5ffff   push dword [hConsoleHandle] ; UINT CodePage
│ │││││││   0x10004488      43             inc ebx
│ │││││││   0x10004489      ff8544e5ffff   inc dword [var_1abch]
│ │││││││   0x1000448f      ff1594b00010   call dword [sym.imp.KERNEL32.dll_WideCharToMultiByte] ; 0x1000b094 ; "f\xcd" ; int WideCharToMultiByte(UINT CodePage, DWORD dwFlags, LPCWCH lpWideCharStr, int cchWideChar, LPSTR lpMultiByteStr, int cbMultiByte, LPCCH lpDefaultChar, LPBOOL lpUsedDefaultChar)
│ │││││││   0x10004495      8bf0           mov esi, eax
│ │││││││   0x10004497      85f6           test esi, esi
│ ────────< 0x10004499      0f845c040000   je 0x100048fb
│ │││││││   0x1000449f      6a00           push 0                      ; LPDWORD lpNumberOfBytesWritten
│ │││││││   0x100044a1      8d853ce5ffff   lea eax, [nNumberOfBytesToWrite]
│ │││││││   0x100044a7      50             push eax                    ; DWORD nNumberOfBytesToWrite
│ │││││││   0x100044a8      56             push esi                    ; LPCVOID lpBuffer
│ │││││││   0x100044a9      8d45f4         lea eax, [hFile]
│ │││││││   0x100044ac      50             push eax                    ; HANDLE hFile
│ │││││││   0x100044ad      8b8528e5ffff   mov eax, dword [var_1ad8h]
│ │││││││   0x100044b3      8b00           mov eax, dword [eax]
│ │││││││   0x100044b5      ff3407         push dword [edi + eax]
│ │││││││   0x100044b8      ff15b8b00010   call dword [sym.imp.KERNEL32.dll_WriteFile] ; 0x1000b0b8 ; ",\xce" ; BOOL WriteFile(HANDLE hFile, LPCVOID lpBuffer, DWORD nNumberOfBytesToWrite, LPDWORD lpNumberOfBytesWritten, LPOVERLAPPED lpOverlapped)
│ │││││││   0x100044be      85c0           test eax, eax
│ ────────< 0x100044c0      0f8429040000   je 0x100048ef
│ │││││││   0x100044c6      8b8544e5ffff   mov eax, dword [var_1abch]
│ │││││││   0x100044cc      8b8d30e5ffff   mov ecx, dword [var_1ad0h]
│ │││││││   0x100044d2      03c1           add eax, ecx
│ │││││││   0x100044d4      39b53ce5ffff   cmp dword [nNumberOfBytesToWrite], esi
│ │││││││   0x100044da      898538e5ffff   mov dword [var_1ac8h], eax
│ ────────< 0x100044e0      0f8c15040000   jl 0x100048fb
│ │││││││   0x100044e6      83bd20e5ff..   cmp dword [var_1ae0h], 0
│ ────────< 0x100044ed      0f84cd000000   je 0x100045c0
│ │││││││   0x100044f3      6a00           push 0                      ; LPDWORD lpNumberOfBytesWritten
│ │││││││   0x100044f5      8d853ce5ffff   lea eax, [nNumberOfBytesToWrite]
│ │││││││   0x100044fb      50             push eax                    ; DWORD nNumberOfBytesToWrite
│ │││││││   0x100044fc      6a01           push 1                      ; 1 ; LPCVOID lpBuffer
│ │││││││   0x100044fe      8d45f4         lea eax, [hFile]
│ │││││││   0x10004501      50             push eax                    ; HANDLE hFile
│ │││││││   0x10004502      8b8528e5ffff   mov eax, dword [var_1ad8h]
│ │││││││   0x10004508      8b00           mov eax, dword [eax]
│ │││││││   0x1000450a      c645f40d       mov byte [hFile], 0xd
│ │││││││   0x1000450e      ff3407         push dword [edi + eax]
│ │││││││   0x10004511      ff15b8b00010   call dword [sym.imp.KERNEL32.dll_WriteFile] ; 0x1000b0b8 ; ",\xce" ; BOOL WriteFile(HANDLE hFile, LPCVOID lpBuffer, DWORD nNumberOfBytesToWrite, LPDWORD lpNumberOfBytesWritten, LPOVERLAPPED lpOverlapped)
│ │││││││   0x10004517      85c0           test eax, eax
│ ────────< 0x10004519      0f84d0030000   je 0x100048ef
│ │││││││   0x1000451f      83bd3ce5ff..   cmp dword [nNumberOfBytesToWrite], 1
│ ────────< 0x10004526      0f8ccf030000   jl 0x100048fb
│ │││││││   0x1000452c      ff8530e5ffff   inc dword [var_1ad0h]
│ │││││││   0x10004532      ff8538e5ffff   inc dword [var_1ac8h]
│ ────────< 0x10004538      e983000000     jmp 0x100045c0
│ │││││││   ; CODE XREF from fcn.10004258 @ 0x100043d0(x)
│ ────────> 0x1000453d      3c01           cmp al, 1                   ; 1
│ ────────< 0x1000453f      7404           je 0x10004545
│ │││││││   0x10004541      3c02           cmp al, 2                   ; 2
│ ────────< 0x10004543      7521           jne 0x10004566
│ │││││││   ; CODE XREF from fcn.10004258 @ 0x1000453f(x)
│ ────────> 0x10004545      0fb733         movzx esi, word [ebx]
│ │││││││   0x10004548      33c9           xor ecx, ecx
│ │││││││   0x1000454a      6683fe0a       cmp si, 0xa                 ; 10
│ │││││││   0x1000454e      0f94c1         sete cl
│ │││││││   0x10004551      43             inc ebx
│ │││││││   0x10004552      43             inc ebx
│ │││││││   0x10004553      838544e5ff..   add dword [var_1abch], 2
│ │││││││   0x1000455a      89b540e5ffff   mov dword [lpWideCharStr], esi
│ │││││││   0x10004560      898d20e5ffff   mov dword [var_1ae0h], ecx
│ │││││││   ; CODE XREF from fcn.10004258 @ 0x10004543(x)
│ ────────> 0x10004566      3c01           cmp al, 1                   ; 1
│ ────────< 0x10004568      7404           je 0x1000456e
│ │││││││   0x1000456a      3c02           cmp al, 2                   ; 2
│ ────────< 0x1000456c      7552           jne 0x100045c0
│ │││││││   ; CODE XREF from fcn.10004258 @ 0x10004568(x)
│ ────────> 0x1000456e      ffb540e5ffff   push dword [lpWideCharStr]
│ │││││││   0x10004574      e85b370000     call fcn.10007cd4
│ │││││││   0x10004579      59             pop ecx
│ │││││││   0x1000457a      663b8540e5..   cmp ax, word [lpWideCharStr]
│ ────────< 0x10004581      0f8568030000   jne 0x100048ef
│ │││││││   0x10004587      838538e5ff..   add dword [var_1ac8h], 2
│ │││││││   0x1000458e      83bd20e5ff..   cmp dword [var_1ae0h], 0
│ ────────< 0x10004595      7429           je 0x100045c0
│ │││││││   0x10004597      6a0d           push 0xd                    ; 13
│ │││││││   0x10004599      58             pop eax
│ │││││││   0x1000459a      50             push eax
│ │││││││   0x1000459b      898540e5ffff   mov dword [lpWideCharStr], eax
│ │││││││   0x100045a1      e82e370000     call fcn.10007cd4
│ │││││││   0x100045a6      59             pop ecx
│ │││││││   0x100045a7      663b8540e5..   cmp ax, word [lpWideCharStr]
│ ────────< 0x100045ae      0f853b030000   jne 0x100048ef
│ │││││││   0x100045b4      ff8538e5ffff   inc dword [var_1ac8h]
│ │││││││   0x100045ba      ff8530e5ffff   inc dword [var_1ad0h]
│ │││││││   ; CODE XREFS from fcn.10004258 @ 0x100044ed(x), 0x10004538(x), 0x1000456c(x), 0x10004595(x)
│ ────────> 0x100045c0      8b4510         mov eax, dword [lpBuffer]
│ │││││││   0x100045c3      398544e5ffff   cmp dword [var_1abch], eax
│ ────────< 0x100045c9      0f82f9fdffff   jb 0x100043c8
│ ────────< 0x100045cf      e927030000     jmp 0x100048fb
│ │││││││   ; CODE XREF from fcn.10004258 @ 0x10004429(x)
│ ────────> 0x100045d4      8b0e           mov ecx, dword [esi]
│ │││││││   0x100045d6      8a13           mov dl, byte [ebx]
│ │││││││   0x100045d8      ff8538e5ffff   inc dword [var_1ac8h]
│ │││││││   0x100045de      88540f34       mov byte [edi + ecx + 0x34], dl
│ │││││││   0x100045e2      8b0e           mov ecx, dword [esi]
│ │││││││   0x100045e4      89440f38       mov dword [edi + ecx + 0x38], eax
│ ────────< 0x100045e8      e90e030000     jmp 0x100048fb
│ │││││││   ; CODE XREFS from fcn.10004258 @ 0x1000434a(x), 0x10004357(x), 0x10004387(x)
│ │└─└──└─> 0x100045ed      33c9           xor ecx, ecx
│ │ │ ││    ; CODE XREF from fcn.10004258 @ 0x10004399(x)
│ ────────> 0x100045ef      8b06           mov eax, dword [esi]
│ │ │ ││    0x100045f1      03c7           add eax, edi
│ │ │ ││    0x100045f3      f6400480       test byte [eax + 4], 0x80
│ │ │ ││┌─< 0x100045f7      0f84bf020000   je 0x100048bc
│ │ │ │││   0x100045fd      8b8534e5ffff   mov eax, dword [var_1acch]
│ │ │ │││   0x10004603      898d40e5ffff   mov dword [lpWideCharStr], ecx
│ │ │ │││   0x10004609      84db           test bl, bl
│ │ │┌────< 0x1000460b      0f85ca000000   jne 0x100046db
│ │ │││││   0x10004611      89853ce5ffff   mov dword [nNumberOfBytesToWrite], eax
│ │ │││││   0x10004617      394d10         cmp dword [lpBuffer], ecx
│ │┌──────< 0x1000461a      0f8620030000   jbe 0x10004940
│ ────────< 0x10004620      eb06           jmp 0x10004628
│ │││││││   ; CODE XREF from fcn.10004258 @ 0x100046d0(x)
│ ────────> 0x10004622      8bb528e5ffff   mov esi, dword [var_1ad8h]
│ │││││││   ; CODE XREF from fcn.10004258 @ 0x10004620(x)
│ ────────> 0x10004628      8b8d3ce5ffff   mov ecx, dword [nNumberOfBytesToWrite]
│ │││││││   0x1000462e      83a544e5ff..   and dword [var_1abch], 0
│ │││││││   0x10004635      2b8d34e5ffff   sub ecx, dword [var_1acch]
│ │││││││   0x1000463b      8d8548e5ffff   lea eax, [var_1ab8h]
│ │││││││   ; CODE XREF from fcn.10004258 @ 0x1000467d(x)
│ ────────> 0x10004641      3b4d10         cmp ecx, dword [lpBuffer]
│ ────────< 0x10004644      7339           jae 0x1000467f
│ │││││││   0x10004646      8b953ce5ffff   mov edx, dword [nNumberOfBytesToWrite]
│ │││││││   0x1000464c      ff853ce5ffff   inc dword [nNumberOfBytesToWrite]
│ │││││││   0x10004652      8a12           mov dl, byte [edx]
│ │││││││   0x10004654      41             inc ecx
│ │││││││   0x10004655      80fa0a         cmp dl, 0xa                 ; 10
│ ────────< 0x10004658      7510           jne 0x1000466a
│ │││││││   0x1000465a      ff8530e5ffff   inc dword [var_1ad0h]
│ │││││││   0x10004660      c6000d         mov byte [eax], 0xd         ; [0xd:1]=255 ; 13
│ │││││││   0x10004663      40             inc eax
│ │││││││   0x10004664      ff8544e5ffff   inc dword [var_1abch]
│ │││││││   ; CODE XREF from fcn.10004258 @ 0x10004658(x)
│ ────────> 0x1000466a      8810           mov byte [eax], dl
│ │││││││   0x1000466c      40             inc eax
│ │││││││   0x1000466d      ff8544e5ffff   inc dword [var_1abch]
│ │││││││   0x10004673      81bd44e5ff..   cmp dword [var_1abch], 0x13ff
│ ────────< 0x1000467d      72c2           jb 0x10004641
│ │││││││   ; CODE XREF from fcn.10004258 @ 0x10004644(x)
│ ────────> 0x1000467f      8bd8           mov ebx, eax
│ │││││││   0x10004681      8d8548e5ffff   lea eax, [var_1ab8h]
│ │││││││   0x10004687      2bd8           sub ebx, eax
│ │││││││   0x10004689      6a00           push 0                      ; LPDWORD lpNumberOfBytesWritten
│ │││││││   0x1000468b      8d852ce5ffff   lea eax, [var_1ad4h]
│ │││││││   0x10004691      50             push eax                    ; DWORD nNumberOfBytesToWrite
│ │││││││   0x10004692      53             push ebx                    ; LPCVOID lpBuffer
│ │││││││   0x10004693      8d8548e5ffff   lea eax, [var_1ab8h]
│ │││││││   0x10004699      50             push eax                    ; HANDLE hFile
│ │││││││   0x1000469a      8b06           mov eax, dword [esi]
│ │││││││   0x1000469c      ff3407         push dword [edi + eax]
│ │││││││   0x1000469f      ff15b8b00010   call dword [sym.imp.KERNEL32.dll_WriteFile] ; 0x1000b0b8 ; ",\xce" ; BOOL WriteFile(HANDLE hFile, LPCVOID lpBuffer, DWORD nNumberOfBytesToWrite, LPDWORD lpNumberOfBytesWritten, LPOVERLAPPED lpOverlapped)
│ │││││││   0x100046a5      85c0           test eax, eax
│ ────────< 0x100046a7      0f8442020000   je 0x100048ef
│ │││││││   0x100046ad      8b852ce5ffff   mov eax, dword [var_1ad4h]
│ │││││││   0x100046b3      018538e5ffff   add dword [var_1ac8h], eax
│ │││││││   0x100046b9      3bc3           cmp eax, ebx
│ ────────< 0x100046bb      0f8c3a020000   jl 0x100048fb
│ │││││││   0x100046c1      8b853ce5ffff   mov eax, dword [nNumberOfBytesToWrite]
│ │││││││   0x100046c7      2b8534e5ffff   sub eax, dword [var_1acch]
│ │││││││   0x100046cd      3b4510         cmp eax, dword [lpBuffer]
│ ────────< 0x100046d0      0f824cffffff   jb 0x10004622
│ ────────< 0x100046d6      e920020000     jmp 0x100048fb
│ │││││││   ; CODE XREF from fcn.10004258 @ 0x1000460b(x)
│ │││└────> 0x100046db      898544e5ffff   mov dword [var_1abch], eax
│ │││ │││   0x100046e1      80fb02         cmp bl, 2                   ; 2
│ │││┌────< 0x100046e4      0f85d1000000   jne 0x100047bb
│ │││││││   0x100046ea      394d10         cmp dword [lpBuffer], ecx
│ ────────< 0x100046ed      0f864d020000   jbe 0x10004940
│ ────────< 0x100046f3      eb06           jmp 0x100046fb
│ │││││││   ; CODE XREF from fcn.10004258 @ 0x100047b0(x)
│ ────────> 0x100046f5      8bb528e5ffff   mov esi, dword [var_1ad8h]
│ │││││││   ; CODE XREF from fcn.10004258 @ 0x100046f3(x)
│ ────────> 0x100046fb      8b8d44e5ffff   mov ecx, dword [var_1abch]
│ │││││││   0x10004701      83a53ce5ff..   and dword [nNumberOfBytesToWrite], 0
│ │││││││   0x10004708      2b8d34e5ffff   sub ecx, dword [var_1acch]
│ │││││││   0x1000470e      8d8548e5ffff   lea eax, [var_1ab8h]
│ │││││││   ; CODE XREF from fcn.10004258 @ 0x1000475d(x)
│ ────────> 0x10004714      3b4d10         cmp ecx, dword [lpBuffer]
│ ────────< 0x10004717      7346           jae 0x1000475f
│ │││││││   0x10004719      8b9544e5ffff   mov edx, dword [var_1abch]
│ │││││││   0x1000471f      838544e5ff..   add dword [var_1abch], 2
│ │││││││   0x10004726      0fb712         movzx edx, word [edx]
│ │││││││   0x10004729      41             inc ecx
│ │││││││   0x1000472a      41             inc ecx
│ │││││││   0x1000472b      6683fa0a       cmp dx, 0xa                 ; 10
│ ────────< 0x1000472f      7516           jne 0x10004747
│ │││││││   0x10004731      838530e5ff..   add dword [var_1ad0h], 2
│ │││││││   0x10004738      6a0d           push 0xd                    ; 13
│ │││││││   0x1000473a      5b             pop ebx
│ │││││││   0x1000473b      668918         mov word [eax], bx
│ │││││││   0x1000473e      40             inc eax
│ │││││││   0x1000473f      40             inc eax
│ │││││││   0x10004740      83853ce5ff..   add dword [nNumberOfBytesToWrite], 2
│ │││││││   ; CODE XREF from fcn.10004258 @ 0x1000472f(x)
│ ────────> 0x10004747      83853ce5ff..   add dword [nNumberOfBytesToWrite], 2
│ │││││││   0x1000474e      668910         mov word [eax], dx
│ │││││││   0x10004751      40             inc eax
│ │││││││   0x10004752      40             inc eax
│ │││││││   0x10004753      81bd3ce5ff..   cmp dword [nNumberOfBytesToWrite], 0x13fe
│ ────────< 0x1000475d      72b5           jb 0x10004714
│ │││││││   ; CODE XREF from fcn.10004258 @ 0x10004717(x)
│ ────────> 0x1000475f      8bd8           mov ebx, eax
│ │││││││   0x10004761      8d8548e5ffff   lea eax, [var_1ab8h]
│ │││││││   0x10004767      2bd8           sub ebx, eax
│ │││││││   0x10004769      6a00           push 0                      ; LPDWORD lpNumberOfBytesWritten
│ │││││││   0x1000476b      8d852ce5ffff   lea eax, [var_1ad4h]
│ │││││││   0x10004771      50             push eax                    ; DWORD nNumberOfBytesToWrite
│ │││││││   0x10004772      53             push ebx                    ; LPCVOID lpBuffer
│ │││││││   0x10004773      8d8548e5ffff   lea eax, [var_1ab8h]
│ │││││││   0x10004779      50             push eax                    ; HANDLE hFile
│ │││││││   0x1000477a      8b06           mov eax, dword [esi]
│ │││││││   0x1000477c      ff3407         push dword [edi + eax]
│ │││││││   0x1000477f      ff15b8b00010   call dword [sym.imp.KERNEL32.dll_WriteFile] ; 0x1000b0b8 ; ",\xce" ; BOOL WriteFile(HANDLE hFile, LPCVOID lpBuffer, DWORD nNumberOfBytesToWrite, LPDWORD lpNumberOfBytesWritten, LPOVERLAPPED lpOverlapped)
│ │││││││   0x10004785      85c0           test eax, eax
│ ────────< 0x10004787      0f8462010000   je 0x100048ef
│ │││││││   0x1000478d      8b852ce5ffff   mov eax, dword [var_1ad4h]
│ │││││││   0x10004793      018538e5ffff   add dword [var_1ac8h], eax
│ │││││││   0x10004799      3bc3           cmp eax, ebx
│ ────────< 0x1000479b      0f8c5a010000   jl 0x100048fb
│ │││││││   0x100047a1      8b8544e5ffff   mov eax, dword [var_1abch]
│ │││││││   0x100047a7      2b8534e5ffff   sub eax, dword [var_1acch]
│ │││││││   0x100047ad      3b4510         cmp eax, dword [lpBuffer]
│ ────────< 0x100047b0      0f823fffffff   jb 0x100046f5
│ ────────< 0x100047b6      e940010000     jmp 0x100048fb
│ │││││││   ; CODE XREF from fcn.10004258 @ 0x100046e4(x)
│ │││└────> 0x100047bb      394d10         cmp dword [lpBuffer], ecx
│ │││┌────< 0x100047be      0f867c010000   jbe 0x10004940
│ │││││││   ; CODE XREF from fcn.10004258 @ 0x100048b4(x)
│ ────────> 0x100047c4      8b8d44e5ffff   mov ecx, dword [var_1abch]
│ │││││││   0x100047ca      83a53ce5ff..   and dword [nNumberOfBytesToWrite], 0
│ │││││││   0x100047d1      2b8d34e5ffff   sub ecx, dword [var_1acch]
│ │││││││   0x100047d7      6a02           push 2                      ; 2
│ │││││││   0x100047d9      8d8548f9ffff   lea eax, [var_6b8h]
│ │││││││   0x100047df      5e             pop esi
│ │││││││   ; CODE XREF from fcn.10004258 @ 0x1000481f(x)
│ ────────> 0x100047e0      3b4d10         cmp ecx, dword [lpBuffer]
│ ────────< 0x100047e3      733c           jae 0x10004821
│ │││││││   0x100047e5      8b9544e5ffff   mov edx, dword [var_1abch]
│ │││││││   0x100047eb      0fb712         movzx edx, word [edx]
│ │││││││   0x100047ee      01b544e5ffff   add dword [var_1abch], esi
│ │││││││   0x100047f4      03ce           add ecx, esi
│ │││││││   0x100047f6      6683fa0a       cmp dx, 0xa                 ; 10
│ ────────< 0x100047fa      750e           jne 0x1000480a
│ │││││││   0x100047fc      6a0d           push 0xd                    ; 13
│ │││││││   0x100047fe      5b             pop ebx
│ │││││││   0x100047ff      668918         mov word [eax], bx
│ │││││││   0x10004802      03c6           add eax, esi
│ │││││││   0x10004804      01b53ce5ffff   add dword [nNumberOfBytesToWrite], esi
│ │││││││   ; CODE XREF from fcn.10004258 @ 0x100047fa(x)
│ ────────> 0x1000480a      01b53ce5ffff   add dword [nNumberOfBytesToWrite], esi
│ │││││││   0x10004810      668910         mov word [eax], dx
│ │││││││   0x10004813      03c6           add eax, esi
│ │││││││   0x10004815      81bd3ce5ff..   cmp dword [nNumberOfBytesToWrite], 0x6a8
│ ────────< 0x1000481f      72bf           jb 0x100047e0
│ │││││││   ; CODE XREF from fcn.10004258 @ 0x100047e3(x)
│ ────────> 0x10004821      33f6           xor esi, esi
│ │││││││   0x10004823      56             push esi
│ │││││││   0x10004824      56             push esi
│ │││││││   0x10004825      68550d0000     push 0xd55                  ; 'U\r' ; 3413
│ │││││││   0x1000482a      8d8df0ebffff   lea ecx, [var_1410h]
│ │││││││   0x10004830      51             push ecx
│ │││││││   0x10004831      8d8d48f9ffff   lea ecx, [var_6b8h]
│ │││││││   0x10004837      2bc1           sub eax, ecx
│ │││││││   0x10004839      99             cdq
│ │││││││   0x1000483a      2bc2           sub eax, edx
│ │││││││   0x1000483c      d1f8           sar eax, 1
│ │││││││   0x1000483e      50             push eax
│ │││││││   0x1000483f      8bc1           mov eax, ecx
│ │││││││   0x10004841      50             push eax                    ; LPCWCH lpWideCharStr
│ │││││││   0x10004842      56             push esi                    ; DWORD dwFlags
│ │││││││   0x10004843      68e9fd0000     push 0xfde9                 ; UINT CodePage
│ │││││││   0x10004848      ff1594b00010   call dword [sym.imp.KERNEL32.dll_WideCharToMultiByte] ; 0x1000b094 ; "f\xcd" ; int WideCharToMultiByte(UINT CodePage, DWORD dwFlags, LPCWCH lpWideCharStr, int cchWideChar, LPSTR lpMultiByteStr, int cbMultiByte, LPCCH lpDefaultChar, LPBOOL lpUsedDefaultChar)
│ │││││││   0x1000484e      8bd8           mov ebx, eax
│ │││││││   0x10004850      3bde           cmp ebx, esi
│ ────────< 0x10004852      0f8497000000   je 0x100048ef
│ │││││││   ; CODE XREF from fcn.10004258 @ 0x1000488b(x)
│ ────────> 0x10004858      6a00           push 0                      ; LPDWORD lpNumberOfBytesWritten
│ │││││││   0x1000485a      8d852ce5ffff   lea eax, [var_1ad4h]
│ │││││││   0x10004860      50             push eax                    ; DWORD nNumberOfBytesToWrite
│ │││││││   0x10004861      8bc3           mov eax, ebx
│ │││││││   0x10004863      2bc6           sub eax, esi
│ │││││││   0x10004865      50             push eax                    ; LPCVOID lpBuffer
│ │││││││   0x10004866      8d8435f0eb..   lea eax, [ebp + esi - 0x1410]
│ │││││││   0x1000486d      50             push eax                    ; HANDLE hFile
│ │││││││   0x1000486e      8b8528e5ffff   mov eax, dword [var_1ad8h]
│ │││││││   0x10004874      8b00           mov eax, dword [eax]
│ │││││││   0x10004876      ff3407         push dword [edi + eax]
│ │││││││   0x10004879      ff15b8b00010   call dword [sym.imp.KERNEL32.dll_WriteFile] ; 0x1000b0b8 ; ",\xce" ; BOOL WriteFile(HANDLE hFile, LPCVOID lpBuffer, DWORD nNumberOfBytesToWrite, LPDWORD lpNumberOfBytesWritten, LPOVERLAPPED lpOverlapped)
│ │││││││   0x1000487f      85c0           test eax, eax
│ ────────< 0x10004881      740c           je 0x1000488f
│ │││││││   0x10004883      03b52ce5ffff   add esi, dword [var_1ad4h]
│ │││││││   0x10004889      3bde           cmp ebx, esi
│ ────────< 0x1000488b      7fcb           jg 0x10004858
│ ────────< 0x1000488d      eb0c           jmp 0x1000489b
│ │││││││   ; CODE XREF from fcn.10004258 @ 0x10004881(x)
│ ────────> 0x1000488f      ff1514b00010   call dword [sym.imp.KERNEL32.dll_GetLastError] ; 0x1000b014 ; DWORD GetLastError(void)
│ │││││││   0x10004895      898540e5ffff   mov dword [lpWideCharStr], eax
│ │││││││   ; CODE XREF from fcn.10004258 @ 0x1000488d(x)
│ ────────> 0x1000489b      3bde           cmp ebx, esi
│ ────────< 0x1000489d      7f5c           jg 0x100048fb
│ │││││││   0x1000489f      8b8544e5ffff   mov eax, dword [var_1abch]
│ │││││││   0x100048a5      2b8534e5ffff   sub eax, dword [var_1acch]
│ │││││││   0x100048ab      898538e5ffff   mov dword [var_1ac8h], eax
│ │││││││   0x100048b1      3b4510         cmp eax, dword [lpBuffer]
│ ────────< 0x100048b4      0f820affffff   jb 0x100047c4
│ ────────< 0x100048ba      eb3f           jmp 0x100048fb
│ │││││││   ; CODE XREF from fcn.10004258 @ 0x100045f7(x)
│ ││││││└─> 0x100048bc      6a00           push 0                      ; LPDWORD lpNumberOfBytesWritten
│ ││││││    0x100048be      8d8d2ce5ffff   lea ecx, [var_1ad4h]
│ ││││││    0x100048c4      51             push ecx                    ; DWORD nNumberOfBytesToWrite
│ ││││││    0x100048c5      ff7510         push dword [lpBuffer]       ; LPCVOID lpBuffer
│ ││││││    0x100048c8      ffb534e5ffff   push dword [var_1acch]      ; HANDLE hFile
│ ││││││    0x100048ce      ff30           push dword [eax]
│ ││││││    0x100048d0      ff15b8b00010   call dword [sym.imp.KERNEL32.dll_WriteFile] ; 0x1000b0b8 ; ",\xce" ; BOOL WriteFile(HANDLE hFile, LPCVOID lpBuffer, DWORD nNumberOfBytesToWrite, LPDWORD lpNumberOfBytesWritten, LPOVERLAPPED lpOverlapped)
│ ││││││    0x100048d6      85c0           test eax, eax
│ ││││││┌─< 0x100048d8      7415           je 0x100048ef
│ │││││││   0x100048da      8b852ce5ffff   mov eax, dword [var_1ad4h]
│ │││││││   0x100048e0      83a540e5ff..   and dword [lpWideCharStr], 0
│ │││││││   0x100048e7      898538e5ffff   mov dword [var_1ac8h], eax
│ ────────< 0x100048ed      eb0c           jmp 0x100048fb
│ │││││││   ; XREFS: CODE 0x100044c0  CODE 0x10004519  CODE 0x10004581  
│ │││││││   ; XREFS: CODE 0x100045ae  CODE 0x100046a7  CODE 0x10004787  
│ │││││││   ; XREFS: CODE 0x10004852  CODE 0x100048d8  
│ ──────└─> 0x100048ef      ff1514b00010   call dword [sym.imp.KERNEL32.dll_GetLastError] ; 0x1000b014 ; DWORD GetLastError(void)
│ ││││││    0x100048f5      898540e5ffff   mov dword [lpWideCharStr], eax
│ ││││││    ; XREFS: CODE 0x10004444  CODE 0x10004468  CODE 0x10004499  
│ ││││││    ; XREFS: CODE 0x100044e0  CODE 0x10004526  CODE 0x100045cf  
│ ││││││    ; XREFS: CODE 0x100045e8  CODE 0x100046bb  CODE 0x100046d6  
│ ││││││    ; XREFS: CODE 0x1000479b  CODE 0x100047b6  CODE 0x1000489d  
│ ││││││    ; XREFS: CODE 0x100048ba  CODE 0x100048ed  
│ ────────> 0x100048fb      83bd38e5ff..   cmp dword [var_1ac8h], 0
│ ││││││┌─< 0x10004902      756c           jne 0x10004970
│ │││││││   ; CODE XREF from fcn.10004258 @ 0x100043bc(x)
│ └───────> 0x10004904      83bd40e5ff..   cmp dword [lpWideCharStr], 0
│ ┌───────< 0x1000490b      742d           je 0x1000493a
│ │││││││   0x1000490d      6a05           push 5                      ; 5
│ │││││││   0x1000490f      5e             pop esi
│ │││││││   0x10004910      39b540e5ffff   cmp dword [lpWideCharStr], esi
│ ────────< 0x10004916      7514           jne 0x1000492c
│ │││││││   0x10004918      e811d2ffff     call fcn.10001b2e
│ │││││││   0x1000491d      c70009000000   mov dword [eax], 9
│ │││││││   0x10004923      e819d2ffff     call fcn.10001b41
│ │││││││   0x10004928      8930           mov dword [eax], esi
│ ────────< 0x1000492a      eb3f           jmp 0x1000496b
│ │││││││   ; CODE XREF from fcn.10004258 @ 0x10004916(x)
│ ────────> 0x1000492c      ffb540e5ffff   push dword [lpWideCharStr]
│ │││││││   0x10004932      e81dd2ffff     call fcn.10001b54
│ │││││││   0x10004937      59             pop ecx
│ ────────< 0x10004938      eb31           jmp 0x1000496b
│ │││││││   ; CODE XREF from fcn.10004258 @ 0x1000490b(x)
│ └───────> 0x1000493a      8bb528e5ffff   mov esi, dword [var_1ad8h]
│  ││││││   ; CODE XREFS from fcn.10004258 @ 0x1000461a(x), 0x100046ed(x), 0x100047be(x)
│ ─└─└────> 0x10004940      8b06           mov eax, dword [esi]
│   │ │││   0x10004942      f644070440     test byte [edi + eax + 4], 0x40
│   │┌────< 0x10004947      740f           je 0x10004958
│   │││││   0x10004949      8b8534e5ffff   mov eax, dword [var_1acch]
│   │││││   0x1000494f      80381a         cmp byte [eax], 0x1a
│  ┌──────< 0x10004952      7504           jne 0x10004958
│  ││││││   0x10004954      33c0           xor eax, eax
│ ┌───────< 0x10004956      eb24           jmp 0x1000497c
│ │││││││   ; CODE XREFS from fcn.10004258 @ 0x10004947(x), 0x10004952(x)
│ │└─└────> 0x10004958      e8d1d1ffff     call fcn.10001b2e
│ │ │ │││   0x1000495d      c7001c000000   mov dword [eax], 0x1c       ; [0x1c:4]=-1 ; 28
│ │ │ │││   0x10004963      e8d9d1ffff     call fcn.10001b41
│ │ │ │││   0x10004968      832000         and dword [eax], 0
│ │ │ │││   ; CODE XREFS from fcn.10004258 @ 0x10004323(x), 0x1000492a(x), 0x10004938(x)
│ ──└─────> 0x1000496b      83c8ff         or eax, 0xffffffff          ; -1
│ │  ┌────< 0x1000496e      eb0c           jmp 0x1000497c
│ │  ││││   ; CODE XREF from fcn.10004258 @ 0x10004902(x)
│ │  │││└─> 0x10004970      8b8538e5ffff   mov eax, dword [var_1ac8h]
│ │  │││    0x10004976      2b8530e5ffff   sub eax, dword [var_1ad0h]
│ │  │││    ; CODE XREFS from fcn.10004258 @ 0x10004956(x), 0x1000496e(x)
│ └──└────> 0x1000497c      5f             pop edi
│     ││    0x1000497d      5b             pop ebx
│     ││    ; CODE XREFS from fcn.10004258 @ 0x10004290(x), 0x100042bb(x)
│     └└──> 0x1000497e      8b4dfc         mov ecx, dword [var_4h]
│           0x10004981      33cd           xor ecx, ebp
│           0x10004983      5e             pop esi
│           0x10004984      e88bc9ffff     call fcn.10001314
│           0x10004989      c9             leave
└           0x1000498a      c3             ret
=== FUNCTION 0x10004a5d fcn.10004a5d ===
            ; CALL XREF from fcn.1000498b @ 0x10004a4f(x)
┌ 10: fcn.10004a5d (int32_t arg_8h);
│ `- args(sp[0x8..0x8])
│           0x10004a5d      ff7508         push dword [arg_8h]
│           0x10004a60      e848320000     call fcn.10007cad
│           0x10004a65      59             pop ecx
└           0x10004a66      c3             ret
=== FUNCTION 0x10007ff4 fcn.10007ff4 ===
            ; CALL XREF from fcn.10004b14 @ +0xb7(x)
┌ 9: fcn.10007ff4 ();
│           0x10007ff4      6a01           push 1                      ; 1 ; uint32_t arg_8h
│           0x10007ff6      e81fffffff     call fcn.10007f1a
│           0x10007ffb      59             pop ecx
└           0x10007ffc      c3             ret
=== FUNCTION 0x10007f1a fcn.10007f1a ===
            ; CALL XREF from fcn.10007ed2 @ 0x10007ee0(x)
            ; CALL XREF from fcn.10007ff4 @ 0x10007ff6(x)
┌ 187: fcn.10007f1a (uint32_t arg_8h);
│ `- args(sp[0x8..0x8]) vars(4:sp[0x4..0x24])
│           0x10007f1a      6a14           push 0x14                   ; 20
│           0x10007f1c      6890c80010     push 0x1000c890
│           0x10007f21      e88ebeffff     call fcn.10003db4
│           0x10007f26      33ff           xor edi, edi
│           0x10007f28      897de4         mov dword [var_1ch], edi
│           0x10007f2b      897ddc         mov dword [var_24h], edi
│           0x10007f2e      6a01           push 1                      ; 1
│           0x10007f30      e8bcddffff     call fcn.10005cf1
│           0x10007f35      59             pop ecx
│           0x10007f36      897dfc         mov dword [var_4h], edi
│           0x10007f39      33f6           xor esi, esi
│           ; CODE XREF from fcn.10007f1a @ 0x10007fb5(x)
│       ┌─> 0x10007f3b      8975e0         mov dword [var_20h], esi
│       ╎   0x10007f3e      3b35a0090110   cmp esi, dword [0x100109a0] ; [0x100109a0:4]=0
│      ┌──< 0x10007f44      0f8d83000000   jge 0x10007fcd
│      │╎   0x10007f4a      a184f90010     mov eax, dword [0x1000f984] ; [0x1000f984:4]=0
│      │╎   0x10007f4f      8d04b0         lea eax, [eax + esi*4]
│      │╎   0x10007f52      3938           cmp dword [eax], edi
│     ┌───< 0x10007f54      745e           je 0x10007fb4
│     ││╎   0x10007f56      8b00           mov eax, dword [eax]
│     ││╎   0x10007f58      f6400c83       test byte [eax + 0xc], 0x83
│    ┌────< 0x10007f5c      7456           je 0x10007fb4
│    │││╎   0x10007f5e      50             push eax                    ; LPCRITICAL_SECTION lpCriticalSection
│    │││╎   0x10007f5f      56             push esi                    ; int32_t arg_8h
│    │││╎   0x10007f60      e8c7ccffff     call fcn.10004c2c
│    │││╎   0x10007f65      59             pop ecx
│    │││╎   0x10007f66      59             pop ecx
│    │││╎   0x10007f67      33d2           xor edx, edx
│    │││╎   0x10007f69      42             inc edx
│    │││╎   0x10007f6a      8955fc         mov dword [var_4h], edx
│    │││╎   0x10007f6d      a184f90010     mov eax, dword [0x1000f984] ; [0x1000f984:4]=0
│    │││╎   0x10007f72      8b04b0         mov eax, dword [eax + esi*4]
│    │││╎   0x10007f75      8b480c         mov ecx, dword [eax + 0xc]
│    │││╎   0x10007f78      f6c183         test cl, 0x83               ; 131
│   ┌─────< 0x10007f7b      742f           je 0x10007fac
│   ││││╎   0x10007f7d      395508         cmp dword [arg_8h], edx
│  ┌──────< 0x10007f80      7511           jne 0x10007f93
│  │││││╎   0x10007f82      50             push eax                    ; int32_t arg_8h
│  │││││╎   0x10007f83      e84affffff     call fcn.10007ed2
│  │││││╎   0x10007f88      59             pop ecx
│  │││││╎   0x10007f89      83f8ff         cmp eax, 0xffffffff
│ ┌───────< 0x10007f8c      741e           je 0x10007fac
│ ││││││╎   0x10007f8e      ff45e4         inc dword [var_1ch]
│ ────────< 0x10007f91      eb19           jmp 0x10007fac
│ ││││││╎   ; CODE XREF from fcn.10007f1a @ 0x10007f80(x)
│ │└──────> 0x10007f93      397d08         cmp dword [arg_8h], edi
│ │┌──────< 0x10007f96      7514           jne 0x10007fac
│ ││││││╎   0x10007f98      f6c102         test cl, 2                  ; 2
│ ────────< 0x10007f9b      740f           je 0x10007fac
│ ││││││╎   0x10007f9d      50             push eax                    ; int32_t arg_8h
│ ││││││╎   0x10007f9e      e82fffffff     call fcn.10007ed2
│ ││││││╎   0x10007fa3      59             pop ecx
│ ││││││╎   0x10007fa4      83f8ff         cmp eax, 0xffffffff
│ ────────< 0x10007fa7      7503           jne 0x10007fac
│ ││││││╎   0x10007fa9      0945dc         or dword [var_24h], eax
│ ││││││╎   ; XREFS: CODE 0x10007f7b  CODE 0x10007f8c  CODE 0x10007f91  
│ ││││││╎   ; XREFS: CODE 0x10007f96  CODE 0x10007f9b  CODE 0x10007fa7  
│ └└└─────> 0x10007fac      897dfc         mov dword [var_4h], edi
│    │││╎   0x10007faf      e808000000     call fcn.10007fbc
│    │││╎   ; CODE XREFS from fcn.10007f1a @ 0x10007f54(x), 0x10007f5c(x)
│    └└───> 0x10007fb4      46             inc esi
│      │└─< 0x10007fb5      eb84           jmp 0x10007f3b
..
       │    ; CALL XREF from fcn.10007f1a @ 0x10007faf(x)
│      │    ; CODE XREF from fcn.10007f1a @ 0x10007f44(x)
│      └──> 0x10007fcd      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294 ; int32_t arg_8h
│           0x10007fd4      e812000000     call fcn.10007feb
│           0x10007fd9      837d0801       cmp dword [arg_8h], 1
│           0x10007fdd      8b45e4         mov eax, dword [var_1ch]
│       ┌─< 0x10007fe0      7403           je 0x10007fe5
│       │   0x10007fe2      8b45dc         mov eax, dword [var_24h]
│       │   ; CODE XREF from fcn.10007f1a @ 0x10007fe0(x)
│       └─> 0x10007fe5      e80fbeffff     call fcn.10003df9
└           0x10007fea      c3             ret
=== FUNCTION 0x10007dcb fcn.10007dcb ===
            ; CALL XREF from fcn.10004b14 @ +0xc5(x)
┌ 150: fcn.10007dcb ();
│ afv: vars(3:sp[0x4..0x20])
│           0x10007dcb      6a10           push 0x10                   ; 16
│           0x10007dcd      6870c80010     push 0x1000c870
│           0x10007dd2      e8ddbfffff     call fcn.10003db4
│           0x10007dd7      33db           xor ebx, ebx
│           0x10007dd9      895de4         mov dword [var_1ch], ebx
│           0x10007ddc      6a01           push 1                      ; 1
│           0x10007dde      e80edfffff     call fcn.10005cf1
│           0x10007de3      59             pop ecx
│           0x10007de4      895dfc         mov dword [var_4h], ebx
│           0x10007de7      6a03           push 3                      ; 3
│           0x10007de9      5f             pop edi
│           ; CODE XREF from fcn.10007dcb @ 0x10007e4a(x)
│       ┌─> 0x10007dea      897de0         mov dword [var_20h], edi
│       ╎   0x10007ded      3b3da0090110   cmp edi, dword [0x100109a0] ; [0x100109a0:4]=0
│      ┌──< 0x10007df3      7d57           jge 0x10007e4c
│      │╎   0x10007df5      8bf7           mov esi, edi
│      │╎   0x10007df7      c1e602         shl esi, 2
│      │╎   0x10007dfa      a184f90010     mov eax, dword [0x1000f984] ; [0x1000f984:4]=0
│      │╎   0x10007dff      03c6           add eax, esi
│      │╎   0x10007e01      3918           cmp dword [eax], ebx
│     ┌───< 0x10007e03      7444           je 0x10007e49
│     ││╎   0x10007e05      8b00           mov eax, dword [eax]
│     ││╎   0x10007e07      f6400c83       test byte [eax + 0xc], 0x83
│    ┌────< 0x10007e0b      740f           je 0x10007e1c
│    │││╎   0x10007e0d      50             push eax                    ; int32_t arg_8h
│    │││╎   0x10007e0e      e8471c0000     call fcn.10009a5a
│    │││╎   0x10007e13      59             pop ecx
│    │││╎   0x10007e14      83f8ff         cmp eax, 0xffffffff
│   ┌─────< 0x10007e17      7403           je 0x10007e1c
│   ││││╎   0x10007e19      ff45e4         inc dword [var_1ch]
│   ││││╎   ; CODE XREFS from fcn.10007dcb @ 0x10007e0b(x), 0x10007e17(x)
│   └└────> 0x10007e1c      83ff14         cmp edi, 0x14               ; 20
│    ┌────< 0x10007e1f      7c28           jl 0x10007e49
│    │││╎   0x10007e21      a184f90010     mov eax, dword [0x1000f984] ; [0x1000f984:4]=0
│    │││╎   0x10007e26      8b0406         mov eax, dword [esi + eax]
│    │││╎   0x10007e29      83c020         add eax, 0x20               ; 32
│    │││╎   0x10007e2c      50             push eax                    ; LPCRITICAL_SECTION lpCriticalSection
│    │││╎   0x10007e2d      ff1580b00010   call dword [sym.imp.KERNEL32.dll_DeleteCriticalSection] ; 0x1000b080 ; VOID DeleteCriticalSection(LPCRITICAL_SECTION lpCriticalSection)
│    │││╎   0x10007e33      a184f90010     mov eax, dword [0x1000f984] ; [0x1000f984:4]=0
│    │││╎   0x10007e38      ff3406         push dword [esi + eax]
│    │││╎   0x10007e3b      e875b1ffff     call fcn.10002fb5
│    │││╎   0x10007e40      59             pop ecx
│    │││╎   0x10007e41      a184f90010     mov eax, dword [0x1000f984] ; [0x1000f984:4]=0
│    │││╎   0x10007e46      891c06         mov dword [esi + eax], ebx
│    │││╎   ; CODE XREFS from fcn.10007dcb @ 0x10007e03(x), 0x10007e1f(x)
│    └└───> 0x10007e49      47             inc edi
│      │└─< 0x10007e4a      eb9e           jmp 0x10007dea
│      │    ; CODE XREF from fcn.10007dcb @ 0x10007df3(x)
│      └──> 0x10007e4c      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294
│           0x10007e53      e809000000     call fcn.10007e61
│           0x10007e58      8b45e4         mov eax, dword [var_1ch]
│           0x10007e5b      e899bfffff     call fcn.10003df9
└           0x10007e60      c3             ret
=== FUNCTION 0x100085c1 fcn.100085c1 ===
            ; CALL XREF from fcn.10004d8e @ 0x10004e2a(x)
            ; CALL XREF from fcn.10009e02 @ 0x10009e87(x)
┌ 66: fcn.100085c1 (int32_t arg_8h, int32_t arg_ch, int32_t arg_10h, int32_t arg_14h, int32_t arg_18h, int32_t arg_1ch, int32_t arg_20h, int32_t arg_24h);
│ `- args(sp[0x4..0x20]) vars(3:sp[0x8..0x14])
│           0x100085c1      8bff           mov edi, edi
│           0x100085c3      55             push ebp
│           0x100085c4      8bec           mov ebp, esp
│           0x100085c6      83ec10         sub esp, 0x10
│           0x100085c9      ff7508         push dword [arg_8h]
│           0x100085cc      8d4df0         lea ecx, [var_10h]
│           0x100085cf      e80797ffff     call fcn.10001cdb
│           0x100085d4      ff7524         push dword [arg_24h]        ; uint32_t arg_20h
│           0x100085d7      8d4df0         lea ecx, [var_10h]
│           0x100085da      ff7520         push dword [arg_20h]        ; LCID Locale
│           0x100085dd      ff751c         push dword [arg_1ch]        ; uint32_t arg_18h
│           0x100085e0      ff7518         push dword [arg_18h]        ; LPWORD arg_14h
│           0x100085e3      ff7514         push dword [arg_14h]        ; int32_t cchSrc
│           0x100085e6      ff7510         push dword [arg_10h]        ; LPCSTR lpSrcStr
│           0x100085e9      ff750c         push dword [arg_ch]         ; DWORD dwInfoType
│           0x100085ec      e816feffff     call fcn.10008407
│           0x100085f1      83c41c         add esp, 0x1c
│           0x100085f4      807dfc00       cmp byte [var_4h], 0
│       ┌─< 0x100085f8      7407           je 0x10008601
│       │   0x100085fa      8b4df8         mov ecx, dword [var_8h]
│       │   0x100085fd      836170fd       and dword [ecx + 0x70], 0xfffffffd ; [0xfffffffd:4]=-1 ; 4294967293
│       │   ; CODE XREF from fcn.100085c1 @ 0x100085f8(x)
│       └─> 0x10008601      c9             leave
└           0x10008602      c3             ret
=== FUNCTION 0x10008407 fcn.10008407 ===
            ; CALL XREF from fcn.100085c1 @ 0x100085ec(x)
┌ 442: fcn.10008407 (DWORD dwInfoType, LPCSTR lpSrcStr, int32_t cchSrc, LPWORD arg_14h, uint32_t arg_18h, LCID Locale, uint32_t arg_20h);
│ `- args(sp[0x4..0x1c]) vars(3:sp[0x8..0x18])
│           0x10008407      8bff           mov edi, edi
│           0x10008409      55             push ebp
│           0x1000840a      8bec           mov ebp, esp
│           0x1000840c      51             push ecx
│           0x1000840d      51             push ecx
│           0x1000840e      a100e00010     mov eax, dword [section..data] ; [0x1000e000:4]=0xbb40e64e ; "N\xe6@\xbb\xb1\x19\xbfD\x01"
│           0x10008413      33c5           xor eax, ebp
│           0x10008415      8945fc         mov dword [var_4h], eax
│           0x10008418      a180f80010     mov eax, dword [0x1000f880] ; [0x1000f880:4]=0
│           0x1000841d      53             push ebx
│           0x1000841e      56             push esi
│           0x1000841f      33db           xor ebx, ebx
│           0x10008421      57             push edi
│           0x10008422      8bf9           mov edi, ecx
│           0x10008424      3bc3           cmp eax, ebx
│       ┌─< 0x10008426      753a           jne 0x10008462
│       │   0x10008428      8d45f8         lea eax, [lpCharType]
│       │   0x1000842b      50             push eax                    ; LPWORD lpCharType
│       │   0x1000842c      33f6           xor esi, esi
│       │   0x1000842e      46             inc esi
│       │   0x1000842f      56             push esi                    ; int cchSrc
│       │   0x10008430      68b4b90010     push 0x1000b9b4             ; LPCWCH lpSrcStr
│       │   0x10008435      56             push esi                    ; DWORD dwInfoType
│       │   0x10008436      ff1514b10010   call dword [sym.imp.KERNEL32.dll_GetStringTypeW] ; 0x1000b114 ; BOOL GetStringTypeW(DWORD dwInfoType, LPCWCH lpSrcStr, int cchSrc, LPWORD lpCharType)
│       │   0x1000843c      85c0           test eax, eax
│      ┌──< 0x1000843e      7408           je 0x10008448
│      ││   0x10008440      893580f80010   mov dword [0x1000f880], esi ; [0x1000f880:4]=0
│     ┌───< 0x10008446      eb34           jmp 0x1000847c
│     │││   ; CODE XREF from fcn.10008407 @ 0x1000843e(x)
│     │└──> 0x10008448      ff1514b00010   call dword [sym.imp.KERNEL32.dll_GetLastError] ; 0x1000b014 ; DWORD GetLastError(void)
│     │ │   0x1000844e      83f878         cmp eax, 0x78               ; 'x' ; 120
│     │┌──< 0x10008451      750a           jne 0x1000845d
│     │││   0x10008453      6a02           push 2                      ; 2
│     │││   0x10008455      58             pop eax
│     │││   0x10008456      a380f80010     mov dword [0x1000f880], eax ; [0x1000f880:4]=0
│    ┌────< 0x1000845b      eb05           jmp 0x10008462
│    ││││   ; CODE XREF from fcn.10008407 @ 0x10008451(x)
│    ││└──> 0x1000845d      a180f80010     mov eax, dword [0x1000f880] ; [0x1000f880:4]=0
│    ││ │   ; CODE XREFS from fcn.10008407 @ 0x10008426(x), 0x1000845b(x)
│    └──└─> 0x10008462      83f802         cmp eax, 2                  ; 2
│     │ ┌─< 0x10008465      0f84cf000000   je 0x1000853a
│     │ │   0x1000846b      3bc3           cmp eax, ebx
│     │┌──< 0x1000846d      0f84c7000000   je 0x1000853a
│     │││   0x10008473      83f801         cmp eax, 1                  ; 1
│    ┌────< 0x10008476      0f85e8000000   jne 0x10008564
│    ││││   ; CODE XREF from fcn.10008407 @ 0x10008446(x)
│    │└───> 0x1000847c      895df8         mov dword [lpCharType], ebx
│    │ ││   0x1000847f      395d18         cmp dword [arg_18h], ebx
│    │┌───< 0x10008482      7508           jne 0x1000848c
│    ││││   0x10008484      8b07           mov eax, dword [edi]
│    ││││   0x10008486      8b4004         mov eax, dword [eax + 4]
│    ││││   0x10008489      894518         mov dword [arg_18h], eax
│    ││││   ; CODE XREF from fcn.10008407 @ 0x10008482(x)
│    │└───> 0x1000848c      8b35dcb00010   mov esi, dword [sym.imp.KERNEL32.dll_MultiByteToWideChar] ; [0x1000b0dc:4]=0xcebe reloc.KERNEL32.dll_MultiByteToWideChar
│    │ ││   0x10008492      33c0           xor eax, eax
│    │ ││   0x10008494      395d20         cmp dword [arg_20h], ebx
│    │ ││   0x10008497      53             push ebx
│    │ ││   0x10008498      53             push ebx
│    │ ││   0x10008499      ff7510         push dword [cchSrc]
│    │ ││   0x1000849c      0f95c0         setne al
│    │ ││   0x1000849f      ff750c         push dword [lpSrcStr]
│    │ ││   0x100084a2      8d04c50100..   lea eax, [eax*8 + 1]
│    │ ││   0x100084a9      50             push eax
│    │ ││   0x100084aa      ff7518         push dword [arg_18h]
│    │ ││   0x100084ad      ffd6           call esi
│    │ ││   0x100084af      8bf8           mov edi, eax
│    │ ││   0x100084b1      3bfb           cmp edi, ebx
│    │┌───< 0x100084b3      0f84ab000000   je 0x10008564
│   ┌─────< 0x100084b9      7e3c           jle 0x100084f7
│   │││││   0x100084bb      81fff0ffff7f   cmp edi, 0x7ffffff0
│  ┌──────< 0x100084c1      7734           ja 0x100084f7
│  ││││││   0x100084c3      8d443f08       lea eax, [edi + edi + 8]
│  ││││││   0x100084c7      3d00040000     cmp eax, 0x400              ; 1024
│ ┌───────< 0x100084cc      7713           ja 0x100084e1
│ │││││││   0x100084ce      e8ed180000     call fcn.10009dc0
│ │││││││   0x100084d3      8bc4           mov eax, esp
│ │││││││   0x100084d5      3bc3           cmp eax, ebx
│ ────────< 0x100084d7      741c           je 0x100084f5
│ │││││││   0x100084d9      c700cccc0000   mov dword [eax], reloc.KERNEL32.dll_GetFileType ; [0xcccc:4]=-1
│ ────────< 0x100084df      eb11           jmp 0x100084f2
│ │││││││   ; CODE XREF from fcn.10008407 @ 0x100084cc(x)
│ └───────> 0x100084e1      50             push eax
│  ││││││   0x100084e2      e850e3ffff     call fcn.10006837
│  ││││││   0x100084e7      59             pop ecx
│  ││││││   0x100084e8      3bc3           cmp eax, ebx
│ ┌───────< 0x100084ea      7409           je 0x100084f5
│ │││││││   0x100084ec      c700dddd0000   mov dword [eax], 0xdddd     ; [0xdddd:4]=-1
│ │││││││   ; CODE XREF from fcn.10008407 @ 0x100084df(x)
│ ────────> 0x100084f2      83c008         add eax, 8
│ │││││││   ; CODE XREFS from fcn.10008407 @ 0x100084d7(x), 0x100084ea(x)
│ └───────> 0x100084f5      8bd8           mov ebx, eax
│  ││││││   ; CODE XREFS from fcn.10008407 @ 0x100084b9(x), 0x100084c1(x)
│  └└─────> 0x100084f7      85db           test ebx, ebx
│   ┌─────< 0x100084f9      7469           je 0x10008564
│   │││││   0x100084fb      8d043f         lea eax, [edi + edi]
│   │││││   0x100084fe      50             push eax
│   │││││   0x100084ff      6a00           push 0
│   │││││   0x10008501      53             push ebx
│   │││││   0x10008502      e839bbffff     call fcn.10004040
│   │││││   0x10008507      83c40c         add esp, 0xc
│   │││││   0x1000850a      57             push edi
│   │││││   0x1000850b      53             push ebx
│   │││││   0x1000850c      ff7510         push dword [cchSrc]
│   │││││   0x1000850f      ff750c         push dword [lpSrcStr]
│   │││││   0x10008512      6a01           push 1                      ; 1
│   │││││   0x10008514      ff7518         push dword [arg_18h]
│   │││││   0x10008517      ffd6           call esi
│   │││││   0x10008519      85c0           test eax, eax
│  ┌──────< 0x1000851b      7411           je 0x1000852e
│  ││││││   0x1000851d      ff7514         push dword [arg_14h]        ; LPWORD lpCharType
│  ││││││   0x10008520      50             push eax                    ; int cchSrc
│  ││││││   0x10008521      53             push ebx                    ; LPCWCH lpSrcStr
│  ││││││   0x10008522      ff7508         push dword [dwInfoType]     ; DWORD dwInfoType
│  ││││││   0x10008525      ff1514b10010   call dword [sym.imp.KERNEL32.dll_GetStringTypeW] ; 0x1000b114 ; BOOL GetStringTypeW(DWORD dwInfoType, LPCWCH lpSrcStr, int cchSrc, LPWORD lpCharType)
│  ││││││   0x1000852b      8945f8         mov dword [lpCharType], eax
│  ││││││   ; CODE XREF from fcn.10008407 @ 0x1000851b(x)
│  └──────> 0x1000852e      53             push ebx                    ; LPCWCH arg_8h
│   │││││   0x1000852f      e8c9faffff     call fcn.10007ffd
│   │││││   0x10008534      8b45f8         mov eax, dword [lpCharType]
│   │││││   0x10008537      59             pop ecx
│  ┌──────< 0x10008538      eb75           jmp 0x100085af
│  ││││││   ; CODE XREFS from fcn.10008407 @ 0x10008465(x), 0x1000846d(x)
│  ││││└└─> 0x1000853a      33f6           xor esi, esi
│  ││││     0x1000853c      395d1c         cmp dword [Locale], ebx
│  ││││ ┌─< 0x1000853f      7508           jne 0x10008549
│  ││││ │   0x10008541      8b07           mov eax, dword [edi]
│  ││││ │   0x10008543      8b4014         mov eax, dword [eax + 0x14]
│  ││││ │   0x10008546      89451c         mov dword [Locale], eax
│  ││││ │   ; CODE XREF from fcn.10008407 @ 0x1000853f(x)
│  ││││ └─> 0x10008549      395d18         cmp dword [arg_18h], ebx
│  ││││ ┌─< 0x1000854c      7508           jne 0x10008556
│  ││││ │   0x1000854e      8b07           mov eax, dword [edi]
│  ││││ │   0x10008550      8b4004         mov eax, dword [eax + 4]
│  ││││ │   0x10008553      894518         mov dword [arg_18h], eax
│  ││││ │   ; CODE XREF from fcn.10008407 @ 0x1000854c(x)
│  ││││ └─> 0x10008556      ff751c         push dword [Locale]         ; LCID Locale
│  ││││     0x10008559      e859160000     call fcn.10009bb7
│  ││││     0x1000855e      59             pop ecx
│  ││││     0x1000855f      83f8ff         cmp eax, 0xffffffff
│  ││││ ┌─< 0x10008562      7504           jne 0x10008568
│  ││││ │   ; CODE XREFS from fcn.10008407 @ 0x10008476(x), 0x100084b3(x), 0x100084f9(x), 0x10008586(x)
│  │└└└┌──> 0x10008564      33c0           xor eax, eax
│  │  ┌───< 0x10008566      eb47           jmp 0x100085af
│  │  │╎│   ; CODE XREF from fcn.10008407 @ 0x10008562(x)
│  │  │╎└─> 0x10008568      3b4518         cmp eax, dword [arg_18h]
│  │  │╎┌─< 0x1000856b      741e           je 0x1000858b
│  │  │╎│   0x1000856d      53             push ebx                    ; int32_t arg_1ch
│  │  │╎│   0x1000856e      53             push ebx                    ; int32_t arg_18h
│  │  │╎│   0x1000856f      8d4d10         lea ecx, [cchSrc]
│  │  │╎│   0x10008572      51             push ecx                    ; int32_t arg_14h
│  │  │╎│   0x10008573      ff750c         push dword [lpSrcStr]       ; int32_t arg_10h
│  │  │╎│   0x10008576      50             push eax                    ; UINT CodePage
│  │  │╎│   0x10008577      ff7518         push dword [arg_18h]        ; int32_t arg_8h
│  │  │╎│   0x1000857a      e881160000     call fcn.10009c00
│  │  │╎│   0x1000857f      8bf0           mov esi, eax
│  │  │╎│   0x10008581      83c418         add esp, 0x18
│  │  │╎│   0x10008584      3bf3           cmp esi, ebx
│  │  │└──< 0x10008586      74dc           je 0x10008564
│  │  │ │   0x10008588      89750c         mov dword [lpSrcStr], esi
│  │  │ │   ; CODE XREF from fcn.10008407 @ 0x1000856b(x)
│  │  │ └─> 0x1000858b      ff7514         push dword [arg_14h]        ; LPWORD lpCharType
│  │  │     0x1000858e      ff7510         push dword [cchSrc]         ; int cchSrc
│  │  │     0x10008591      ff750c         push dword [lpSrcStr]       ; LPCSTR lpSrcStr
│  │  │     0x10008594      ff7508         push dword [dwInfoType]     ; DWORD dwInfoType
│  │  │     0x10008597      ff751c         push dword [Locale]         ; LCID Locale
│  │  │     0x1000859a      ff1510b10010   call dword [sym.imp.KERNEL32.dll_GetStringTypeA] ; 0x1000b110 ; BOOL GetStringTypeA(LCID Locale, DWORD dwInfoType, LPCSTR lpSrcStr, int cchSrc, LPWORD lpCharType)
│  │  │     0x100085a0      8bf8           mov edi, eax
│  │  │     0x100085a2      3bf3           cmp esi, ebx
│  │  │ ┌─< 0x100085a4      7407           je 0x100085ad
│  │  │ │   0x100085a6      56             push esi
│  │  │ │   0x100085a7      e809aaffff     call fcn.10002fb5
│  │  │ │   0x100085ac      59             pop ecx
│  │  │ │   ; CODE XREF from fcn.10008407 @ 0x100085a4(x)
│  │  │ └─> 0x100085ad      8bc7           mov eax, edi
│  │  │     ; CODE XREFS from fcn.10008407 @ 0x10008538(x), 0x10008566(x)
│  └──└───> 0x100085af      8d65ec         lea esp, [var_14h]
│           0x100085b2      5f             pop edi
│           0x100085b3      5e             pop esi
│           0x100085b4      5b             pop ebx
│           0x100085b5      8b4dfc         mov ecx, dword [var_4h]
│           0x100085b8      33cd           xor ecx, ebp
│           0x100085ba      e8558dffff     call fcn.10001314
│           0x100085bf      c9             leave
└           0x100085c0      c3             ret
=== FUNCTION 0x100083c2 fcn.100083c2 ===
            ; CALL XREFS from fcn.10004d8e @ 0x10004e4a(x), 0x10004e6f(x)
┌ 69: fcn.100083c2 (int32_t arg_8h, int32_t arg_ch, int32_t arg_10h, int32_t arg_14h, int32_t arg_18h, int32_t arg_1ch, int32_t arg_20h, int32_t arg_24h, int32_t arg_28h);
│ `- args(sp[0x4..0x24]) vars(3:sp[0x8..0x14])
│           0x100083c2      8bff           mov edi, edi
│           0x100083c4      55             push ebp
│           0x100083c5      8bec           mov ebp, esp
│           0x100083c7      83ec10         sub esp, 0x10
│           0x100083ca      ff7508         push dword [arg_8h]
│           0x100083cd      8d4df0         lea ecx, [var_10h]
│           0x100083d0      e80699ffff     call fcn.10001cdb
│           0x100083d5      ff7528         push dword [arg_28h]
│           0x100083d8      8d4df0         lea ecx, [var_10h]
│           0x100083db      ff7524         push dword [arg_24h]
│           0x100083de      ff7520         push dword [arg_20h]
│           0x100083e1      ff751c         push dword [arg_1ch]
│           0x100083e4      ff7518         push dword [arg_18h]
│           0x100083e7      ff7514         push dword [arg_14h]        ; LPCSTR arg_10h
│           0x100083ea      ff7510         push dword [arg_10h]        ; DWORD dwMapFlags
│           0x100083ed      ff750c         push dword [arg_ch]         ; LCID Locale
│           0x100083f0      e828fcffff     call fcn.1000801d
│           0x100083f5      83c420         add esp, 0x20
│           0x100083f8      807dfc00       cmp byte [var_4h], 0
│       ┌─< 0x100083fc      7407           je 0x10008405
│       │   0x100083fe      8b4df8         mov ecx, dword [var_8h]
│       │   0x10008401      836170fd       and dword [ecx + 0x70], 0xfffffffd ; [0xfffffffd:4]=-1 ; 4294967293
│       │   ; CODE XREF from fcn.100083c2 @ 0x100083fc(x)
│       └─> 0x10008405      c9             leave
└           0x10008406      c3             ret
=== FUNCTION 0x1000801d fcn.1000801d ===
            ; CALL XREF from fcn.100083c2 @ 0x100083f0(x)
┌ 933: fcn.1000801d (LCID Locale, DWORD dwMapFlags, LPCSTR arg_10h, signed int cchSrc, LPSTR lpDestStr, signed int arg_1ch, UINT CodePage, uint32_t arg_24h);
│ `- args(sp[0x4..0x20]) vars(6:sp[0x8..0x24])
│           0x1000801d      8bff           mov edi, edi
│           0x1000801f      55             push ebp
│           0x10008020      8bec           mov ebp, esp
│           0x10008022      83ec14         sub esp, 0x14
│           0x10008025      a100e00010     mov eax, dword [section..data] ; [0x1000e000:4]=0xbb40e64e ; "N\xe6@\xbb\xb1\x19\xbfD\x01"
│           0x1000802a      33c5           xor eax, ebp
│           0x1000802c      8945fc         mov dword [var_4h], eax
│           0x1000802f      53             push ebx
│           0x10008030      56             push esi
│           0x10008031      33db           xor ebx, ebx
│           0x10008033      57             push edi
│           0x10008034      8bf1           mov esi, ecx
│           0x10008036      391d7cf80010   cmp dword [0x1000f87c], ebx ; [0x1000f87c:4]=0
│       ┌─< 0x1000803c      7538           jne 0x10008076
│       │   0x1000803e      53             push ebx                    ; int cchDest
│       │   0x1000803f      53             push ebx                    ; LPWSTR lpDestStr
│       │   0x10008040      33ff           xor edi, edi
│       │   0x10008042      47             inc edi
│       │   0x10008043      57             push edi                    ; int cchSrc
│       │   0x10008044      68b4b90010     push 0x1000b9b4             ; LPCWSTR lpSrcStr
│       │   0x10008049      6800010000     push 0x100                  ; 256 ; DWORD dwMapFlags
│       │   0x1000804e      53             push ebx                    ; LCID Locale
│       │   0x1000804f      ff150cb10010   call dword [sym.imp.KERNEL32.dll_LCMapStringW] ; 0x1000b10c ; int LCMapStringW(LCID Locale, DWORD dwMapFlags, LPCWSTR lpSrcStr, int cchSrc, LPWSTR lpDestStr, int cchDest)
│       │   0x10008055      85c0           test eax, eax
│      ┌──< 0x10008057      7408           je 0x10008061
│      ││   0x10008059      893d7cf80010   mov dword [0x1000f87c], edi ; [0x1000f87c:4]=0
│     ┌───< 0x1000805f      eb15           jmp 0x10008076
│     │││   ; CODE XREF from fcn.1000801d @ 0x10008057(x)
│     │└──> 0x10008061      ff1514b00010   call dword [sym.imp.KERNEL32.dll_GetLastError] ; 0x1000b014 ; DWORD GetLastError(void)
│     │ │   0x10008067      83f878         cmp eax, 0x78               ; 'x' ; 120
│     │┌──< 0x1000806a      750a           jne 0x10008076
│     │││   0x1000806c      c7057cf800..   mov dword [0x1000f87c], 2   ; [0x1000f87c:4]=0
│     │││   ; CODE XREFS from fcn.1000801d @ 0x1000803c(x), 0x1000805f(x), 0x1000806a(x)
│     └└└─> 0x10008076      395d14         cmp dword [cchSrc], ebx
│       ┌─< 0x10008079      7e22           jle 0x1000809d
│       │   0x1000807b      8b4d14         mov ecx, dword [cchSrc]
│       │   0x1000807e      8b4510         mov eax, dword [arg_10h]
│       │   ; CODE XREF from fcn.1000801d @ 0x10008089(x)
│      ┌──> 0x10008081      49             dec ecx
│      ╎│   0x10008082      3818           cmp byte [eax], bl
│     ┌───< 0x10008084      7408           je 0x1000808e
│     │╎│   0x10008086      40             inc eax
│     │╎│   0x10008087      3bcb           cmp ecx, ebx
│     │└──< 0x10008089      75f6           jne 0x10008081
│     │ │   0x1000808b      83c9ff         or ecx, 0xffffffff          ; -1
│     │ │   ; CODE XREF from fcn.1000801d @ 0x10008084(x)
│     └───> 0x1000808e      8b4514         mov eax, dword [cchSrc]
│       │   0x10008091      2bc1           sub eax, ecx
│       │   0x10008093      48             dec eax
│       │   0x10008094      3b4514         cmp eax, dword [cchSrc]
│      ┌──< 0x10008097      7d01           jge 0x1000809a
│      ││   0x10008099      40             inc eax
│      ││   ; CODE XREF from fcn.1000801d @ 0x10008097(x)
│      └──> 0x1000809a      894514         mov dword [cchSrc], eax
│       │   ; CODE XREF from fcn.1000801d @ 0x10008079(x)
│       └─> 0x1000809d      a17cf80010     mov eax, dword [0x1000f87c] ; [0x1000f87c:4]=0
│           0x100080a2      83f802         cmp eax, 2                  ; 2
│       ┌─< 0x100080a5      0f84ac010000   je 0x10008257
│       │   0x100080ab      3bc3           cmp eax, ebx
│      ┌──< 0x100080ad      0f84a4010000   je 0x10008257
│      ││   0x100080b3      83f801         cmp eax, 1                  ; 1
│     ┌───< 0x100080b6      0f85cc010000   jne 0x10008288
│     │││   0x100080bc      895df8         mov dword [cchDest], ebx
│     │││   0x100080bf      395d20         cmp dword [CodePage], ebx
│    ┌────< 0x100080c2      7508           jne 0x100080cc
│    ││││   0x100080c4      8b06           mov eax, dword [esi]
│    ││││   0x100080c6      8b4004         mov eax, dword [eax + 4]
│    ││││   0x100080c9      894520         mov dword [CodePage], eax
│    ││││   ; CODE XREF from fcn.1000801d @ 0x100080c2(x)
│    └────> 0x100080cc      8b35dcb00010   mov esi, dword [sym.imp.KERNEL32.dll_MultiByteToWideChar] ; [0x1000b0dc:4]=0xcebe reloc.KERNEL32.dll_MultiByteToWideChar
│     │││   0x100080d2      33c0           xor eax, eax
│     │││   0x100080d4      395d24         cmp dword [arg_24h], ebx
│     │││   0x100080d7      53             push ebx
│     │││   0x100080d8      53             push ebx
│     │││   0x100080d9      ff7514         push dword [cchSrc]
│     │││   0x100080dc      0f95c0         setne al
│     │││   0x100080df      ff7510         push dword [arg_10h]
│     │││   0x100080e2      8d04c50100..   lea eax, [eax*8 + 1]
│     │││   0x100080e9      50             push eax
│     │││   0x100080ea      ff7520         push dword [CodePage]
│     │││   0x100080ed      ffd6           call esi
│     │││   0x100080ef      8bf8           mov edi, eax
│     │││   0x100080f1      3bfb           cmp edi, ebx
│    ┌────< 0x100080f3      0f848f010000   je 0x10008288
│   ┌─────< 0x100080f9      7e43           jle 0x1000813e
│   │││││   0x100080fb      6ae0           push 0xffffffffffffffe0
│   │││││   0x100080fd      33d2           xor edx, edx
│   │││││   0x100080ff      58             pop eax
│   │││││   0x10008100      f7f7           div edi
│   │││││   0x10008102      83f802         cmp eax, 2                  ; 2
│  ┌──────< 0x10008105      7237           jb 0x1000813e
│  ││││││   0x10008107      8d443f08       lea eax, [edi + edi + 8]
│  ││││││   0x1000810b      3d00040000     cmp eax, 0x400              ; 1024
│ ┌───────< 0x10008110      7713           ja 0x10008125
│ │││││││   0x10008112      e8a91c0000     call fcn.10009dc0
│ │││││││   0x10008117      8bc4           mov eax, esp
│ │││││││   0x10008119      3bc3           cmp eax, ebx
│ ────────< 0x1000811b      741c           je 0x10008139
│ │││││││   0x1000811d      c700cccc0000   mov dword [eax], reloc.KERNEL32.dll_GetFileType ; [0xcccc:4]=-1
│ ────────< 0x10008123      eb11           jmp 0x10008136
│ │││││││   ; CODE XREF from fcn.1000801d @ 0x10008110(x)
│ └───────> 0x10008125      50             push eax
│  ││││││   0x10008126      e80ce7ffff     call fcn.10006837
│  ││││││   0x1000812b      59             pop ecx
│  ││││││   0x1000812c      3bc3           cmp eax, ebx
│ ┌───────< 0x1000812e      7409           je 0x10008139
│ │││││││   0x10008130      c700dddd0000   mov dword [eax], 0xdddd     ; [0xdddd:4]=-1
│ │││││││   ; CODE XREF from fcn.1000801d @ 0x10008123(x)
│ ────────> 0x10008136      83c008         add eax, 8
│ │││││││   ; CODE XREFS from fcn.1000801d @ 0x1000811b(x), 0x1000812e(x)
│ └───────> 0x10008139      8945f4         mov dword [lpSrcStr], eax
│ ┌───────< 0x1000813c      eb03           jmp 0x10008141
│ │││││││   ; CODE XREFS from fcn.1000801d @ 0x100080f9(x), 0x10008105(x)
│ │└└─────> 0x1000813e      895df4         mov dword [lpSrcStr], ebx
│ │  ││││   ; CODE XREF from fcn.1000801d @ 0x1000813c(x)
│ └───────> 0x10008141      395df4         cmp dword [lpSrcStr], ebx
│   ┌─────< 0x10008144      0f843e010000   je 0x10008288
│   │││││   0x1000814a      57             push edi
│   │││││   0x1000814b      ff75f4         push dword [lpSrcStr]
│   │││││   0x1000814e      ff7514         push dword [cchSrc]
│   │││││   0x10008151      ff7510         push dword [arg_10h]
│   │││││   0x10008154      6a01           push 1                      ; 1
│   │││││   0x10008156      ff7520         push dword [CodePage]
│   │││││   0x10008159      ffd6           call esi
│   │││││   0x1000815b      85c0           test eax, eax
│  ┌──────< 0x1000815d      0f84e3000000   je 0x10008246
│  ││││││   0x10008163      8b350cb10010   mov esi, dword [sym.imp.KERNEL32.dll_LCMapStringW] ; [0x1000b10c:4]=0xcf98 reloc.KERNEL32.dll_LCMapStringW
│  ││││││   0x10008169      53             push ebx
│  ││││││   0x1000816a      53             push ebx
│  ││││││   0x1000816b      57             push edi
│  ││││││   0x1000816c      ff75f4         push dword [lpSrcStr]
│  ││││││   0x1000816f      ff750c         push dword [dwMapFlags]
│  ││││││   0x10008172      ff7508         push dword [Locale]
│  ││││││   0x10008175      ffd6           call esi
│  ││││││   0x10008177      8bc8           mov ecx, eax
│  ││││││   0x10008179      894df8         mov dword [cchDest], ecx
│  ││││││   0x1000817c      3bcb           cmp ecx, ebx
│ ┌───────< 0x1000817e      0f84c2000000   je 0x10008246
│ │││││││   0x10008184      f7450c0004..   test dword [dwMapFlags], 0x400
│ ────────< 0x1000818b      7429           je 0x100081b6
│ │││││││   0x1000818d      395d1c         cmp dword [arg_1ch], ebx
│ ────────< 0x10008190      0f84b0000000   je 0x10008246
│ │││││││   0x10008196      3b4d1c         cmp ecx, dword [arg_1ch]
│ ────────< 0x10008199      0f8fa7000000   jg 0x10008246
│ │││││││   0x1000819f      ff751c         push dword [arg_1ch]
│ │││││││   0x100081a2      ff7518         push dword [lpDestStr]
│ │││││││   0x100081a5      57             push edi
│ │││││││   0x100081a6      ff75f4         push dword [lpSrcStr]
│ │││││││   0x100081a9      ff750c         push dword [dwMapFlags]
│ │││││││   0x100081ac      ff7508         push dword [Locale]
│ │││││││   0x100081af      ffd6           call esi
│ ────────< 0x100081b1      e990000000     jmp 0x10008246
│ │││││││   ; CODE XREF from fcn.1000801d @ 0x1000818b(x)
│ ────────> 0x100081b6      3bcb           cmp ecx, ebx
│ ────────< 0x100081b8      7e45           jle 0x100081ff
│ │││││││   0x100081ba      6ae0           push 0xffffffffffffffe0
│ │││││││   0x100081bc      33d2           xor edx, edx
│ │││││││   0x100081be      58             pop eax
│ │││││││   0x100081bf      f7f1           div ecx
│ │││││││   0x100081c1      83f802         cmp eax, 2                  ; 2
│ ────────< 0x100081c4      7239           jb 0x100081ff
│ │││││││   0x100081c6      8d440908       lea eax, [ecx + ecx + 8]
│ │││││││   0x100081ca      3d00040000     cmp eax, 0x400              ; 1024
│ ────────< 0x100081cf      7716           ja 0x100081e7
│ │││││││   0x100081d1      e8ea1b0000     call fcn.10009dc0
│ │││││││   0x100081d6      8bf4           mov esi, esp
│ │││││││   0x100081d8      3bf3           cmp esi, ebx
│ ────────< 0x100081da      746a           je 0x10008246
│ │││││││   0x100081dc      c706cccc0000   mov dword [esi], reloc.KERNEL32.dll_GetFileType ; [0xcccc:4]=-1
│ │││││││   0x100081e2      83c608         add esi, 8
│ ────────< 0x100081e5      eb1a           jmp 0x10008201
│ │││││││   ; CODE XREF from fcn.1000801d @ 0x100081cf(x)
│ ────────> 0x100081e7      50             push eax
│ │││││││   0x100081e8      e84ae6ffff     call fcn.10006837
│ │││││││   0x100081ed      59             pop ecx
│ │││││││   0x100081ee      3bc3           cmp eax, ebx
│ ────────< 0x100081f0      7409           je 0x100081fb
│ │││││││   0x100081f2      c700dddd0000   mov dword [eax], 0xdddd     ; [0xdddd:4]=-1
│ │││││││   0x100081f8      83c008         add eax, 8
│ │││││││   ; CODE XREF from fcn.1000801d @ 0x100081f0(x)
│ ────────> 0x100081fb      8bf0           mov esi, eax
│ ────────< 0x100081fd      eb02           jmp 0x10008201
│ │││││││   ; CODE XREFS from fcn.1000801d @ 0x100081b8(x), 0x100081c4(x)
│ ────────> 0x100081ff      33f6           xor esi, esi
│ │││││││   ; CODE XREFS from fcn.1000801d @ 0x100081e5(x), 0x100081fd(x)
│ ────────> 0x10008201      3bf3           cmp esi, ebx
│ ────────< 0x10008203      7441           je 0x10008246
│ │││││││   0x10008205      ff75f8         push dword [cchDest]        ; int cchDest
│ │││││││   0x10008208      56             push esi                    ; LPWSTR lpDestStr
│ │││││││   0x10008209      57             push edi                    ; int cchSrc
│ │││││││   0x1000820a      ff75f4         push dword [lpSrcStr]       ; LPCWSTR lpSrcStr
│ │││││││   0x1000820d      ff750c         push dword [dwMapFlags]     ; DWORD dwMapFlags
│ │││││││   0x10008210      ff7508         push dword [Locale]         ; LCID Locale
│ │││││││   0x10008213      ff150cb10010   call dword [sym.imp.KERNEL32.dll_LCMapStringW] ; 0x1000b10c ; int LCMapStringW(LCID Locale, DWORD dwMapFlags, LPCWSTR lpSrcStr, int cchSrc, LPWSTR lpDestStr, int cchDest)
│ │││││││   0x10008219      85c0           test eax, eax
│ ────────< 0x1000821b      7422           je 0x1000823f
│ │││││││   0x1000821d      53             push ebx
│ │││││││   0x1000821e      53             push ebx
│ │││││││   0x1000821f      395d1c         cmp dword [arg_1ch], ebx
│ ────────< 0x10008222      7504           jne 0x10008228
│ │││││││   0x10008224      53             push ebx
│ │││││││   0x10008225      53             push ebx
│ ────────< 0x10008226      eb06           jmp 0x1000822e
│ │││││││   ; CODE XREF from fcn.1000801d @ 0x10008222(x)
│ ────────> 0x10008228      ff751c         push dword [arg_1ch]
│ │││││││   0x1000822b      ff7518         push dword [lpDestStr]
│ │││││││   ; CODE XREF from fcn.1000801d @ 0x10008226(x)
│ ────────> 0x1000822e      ff75f8         push dword [cchDest]
│ │││││││   0x10008231      56             push esi                    ; LPCWCH lpWideCharStr
│ │││││││   0x10008232      53             push ebx                    ; DWORD dwFlags
│ │││││││   0x10008233      ff7520         push dword [CodePage]       ; UINT CodePage
│ │││││││   0x10008236      ff1594b00010   call dword [sym.imp.KERNEL32.dll_WideCharToMultiByte] ; 0x1000b094 ; "f\xcd" ; int WideCharToMultiByte(UINT CodePage, DWORD dwFlags, LPCWCH lpWideCharStr, int cchWideChar, LPSTR lpMultiByteStr, int cbMultiByte, LPCCH lpDefaultChar, LPBOOL lpUsedDefaultChar)
│ │││││││   0x1000823c      8945f8         mov dword [cchDest], eax
│ │││││││   ; CODE XREF from fcn.1000801d @ 0x1000821b(x)
│ ────────> 0x1000823f      56             push esi                    ; LPCWCH arg_8h
│ │││││││   0x10008240      e8b8fdffff     call fcn.10007ffd
│ │││││││   0x10008245      59             pop ecx
│ │││││││   ; XREFS: CODE 0x1000815d  CODE 0x1000817e  CODE 0x10008190  
│ │││││││   ; XREFS: CODE 0x10008199  CODE 0x100081b1  CODE 0x100081da  
│ │││││││   ; XREFS: CODE 0x10008203  
│ └└──────> 0x10008246      ff75f4         push dword [lpSrcStr]       ; LPCWCH arg_8h
│   │││││   0x10008249      e8affdffff     call fcn.10007ffd
│   │││││   0x1000824e      8b45f8         mov eax, dword [cchDest]
│   │││││   0x10008251      59             pop ecx
│  ┌──────< 0x10008252      e959010000     jmp 0x100083b0
│  ││││││   ; CODE XREFS from fcn.1000801d @ 0x100080a5(x), 0x100080ad(x)
│  ││││└└─> 0x10008257      895df4         mov dword [lpSrcStr], ebx
│  ││││     0x1000825a      895df0         mov dword [var_10h], ebx
│  ││││     0x1000825d      395d08         cmp dword [Locale], ebx
│  ││││ ┌─< 0x10008260      7508           jne 0x1000826a
│  ││││ │   0x10008262      8b06           mov eax, dword [esi]
│  ││││ │   0x10008264      8b4014         mov eax, dword [eax + 0x14]
│  ││││ │   0x10008267      894508         mov dword [Locale], eax
│  ││││ │   ; CODE XREF from fcn.1000801d @ 0x10008260(x)
│  ││││ └─> 0x1000826a      395d20         cmp dword [CodePage], ebx
│  ││││ ┌─< 0x1000826d      7508           jne 0x10008277
│  ││││ │   0x1000826f      8b06           mov eax, dword [esi]
│  ││││ │   0x10008271      8b4004         mov eax, dword [eax + 4]
│  ││││ │   0x10008274      894520         mov dword [CodePage], eax
│  ││││ │   ; CODE XREF from fcn.1000801d @ 0x1000826d(x)
│  ││││ └─> 0x10008277      ff7508         push dword [Locale]         ; LCID Locale
│  ││││     0x1000827a      e838190000     call fcn.10009bb7
│  ││││     0x1000827f      59             pop ecx
│  ││││     0x10008280      8945ec         mov dword [var_14h], eax
│  ││││     0x10008283      83f8ff         cmp eax, 0xffffffff
│  ││││ ┌─< 0x10008286      7507           jne 0x1000828f
│  ││││ │   ; CODE XREFS from fcn.1000801d @ 0x100080b6(x), 0x100080f3(x), 0x10008144(x), 0x100082b2(x)
│  │└└└┌──> 0x10008288      33c0           xor eax, eax
│  │  ┌───< 0x1000828a      e921010000     jmp 0x100083b0
│  │  │╎│   ; CODE XREF from fcn.1000801d @ 0x10008286(x)
│  │  │╎└─> 0x1000828f      3b4520         cmp eax, dword [CodePage]
│  │  │╎┌─< 0x10008292      0f84db000000   je 0x10008373
│  │  │╎│   0x10008298      53             push ebx                    ; int32_t arg_1ch
│  │  │╎│   0x10008299      53             push ebx                    ; int32_t arg_18h
│  │  │╎│   0x1000829a      8d4d14         lea ecx, [cchSrc]
│  │  │╎│   0x1000829d      51             push ecx                    ; int32_t arg_14h
│  │  │╎│   0x1000829e      ff7510         push dword [arg_10h]        ; int32_t arg_10h
│  │  │╎│   0x100082a1      50             push eax                    ; UINT CodePage
│  │  │╎│   0x100082a2      ff7520         push dword [CodePage]       ; int32_t arg_8h
│  │  │╎│   0x100082a5      e856190000     call fcn.10009c00
│  │  │╎│   0x100082aa      83c418         add esp, 0x18
│  │  │╎│   0x100082ad      8945f4         mov dword [lpSrcStr], eax
│  │  │╎│   0x100082b0      3bc3           cmp eax, ebx
│  │  │└──< 0x100082b2      74d4           je 0x10008288
│  │  │ │   0x100082b4      8b3508b10010   mov esi, dword [sym.imp.KERNEL32.dll_LCMapStringA] ; [0x1000b108:4]=0xcf88 reloc.KERNEL32.dll_LCMapStringA
│  │  │ │   0x100082ba      53             push ebx
│  │  │ │   0x100082bb      53             push ebx
│  │  │ │   0x100082bc      ff7514         push dword [cchSrc]
│  │  │ │   0x100082bf      50             push eax
│  │  │ │   0x100082c0      ff750c         push dword [dwMapFlags]
│  │  │ │   0x100082c3      ff7508         push dword [Locale]
│  │  │ │   0x100082c6      ffd6           call esi
│  │  │ │   0x100082c8      8945f8         mov dword [cchDest], eax
│  │  │ │   0x100082cb      3bc3           cmp eax, ebx
│  │  │┌──< 0x100082cd      7507           jne 0x100082d6
│  │  │││   ; CODE XREFS from fcn.1000801d @ 0x100082f0(x), 0x10008319(x)
│  │┌┌────> 0x100082cf      33f6           xor esi, esi
│ ┌───────< 0x100082d1      e9b7000000     jmp 0x1000838d
│ ││╎╎│││   ; CODE XREF from fcn.1000801d @ 0x100082cd(x)
│ ─────└──> 0x100082d6      7e3d           jle 0x10008315
│ ││╎╎│ │   0x100082d8      83f8e0         cmp eax, 0xffffffe0
│ ││╎╎│┌──< 0x100082db      7738           ja 0x10008315
│ ││╎╎│││   0x100082dd      83c008         add eax, 8
│ ││╎╎│││   0x100082e0      3d00040000     cmp eax, 0x400              ; 1024
│ ────────< 0x100082e5      7716           ja 0x100082fd
│ ││╎╎│││   0x100082e7      e8d41a0000     call fcn.10009dc0
│ ││╎╎│││   0x100082ec      8bfc           mov edi, esp
│ ││╎╎│││   0x100082ee      3bfb           cmp edi, ebx
│ ││└─────< 0x100082f0      74dd           je 0x100082cf
│ ││ ╎│││   0x100082f2      c707cccc0000   mov dword [edi], reloc.KERNEL32.dll_GetFileType ; [0xcccc:4]=-1
│ ││ ╎│││   0x100082f8      83c708         add edi, 8
│ ││┌─────< 0x100082fb      eb1a           jmp 0x10008317
│ │││╎│││   ; CODE XREF from fcn.1000801d @ 0x100082e5(x)
│ ────────> 0x100082fd      50             push eax
│ │││╎│││   0x100082fe      e834e5ffff     call fcn.10006837
│ │││╎│││   0x10008303      59             pop ecx
│ │││╎│││   0x10008304      3bc3           cmp eax, ebx
│ ────────< 0x10008306      7409           je 0x10008311
│ │││╎│││   0x10008308      c700dddd0000   mov dword [eax], 0xdddd     ; [0xdddd:4]=-1
│ │││╎│││   0x1000830e      83c008         add eax, 8
│ │││╎│││   ; CODE XREF from fcn.1000801d @ 0x10008306(x)
│ ────────> 0x10008311      8bf8           mov edi, eax
│ ────────< 0x10008313      eb02           jmp 0x10008317
│ │││╎│││   ; CODE XREFS from fcn.1000801d @ 0x100082d6(x), 0x100082db(x)
│ ─────└──> 0x10008315      33ff           xor edi, edi
│ │││╎│ │   ; CODE XREFS from fcn.1000801d @ 0x100082fb(x), 0x10008313(x)
│ ──└─────> 0x10008317      3bfb           cmp edi, ebx
│ ││ └────< 0x10008319      74b4           je 0x100082cf
│ ││  │ │   0x1000831b      ff75f8         push dword [cchDest]
│ ││  │ │   0x1000831e      53             push ebx
│ ││  │ │   0x1000831f      57             push edi
│ ││  │ │   0x10008320      e81bbdffff     call fcn.10004040
│ ││  │ │   0x10008325      83c40c         add esp, 0xc
│ ││  │ │   0x10008328      ff75f8         push dword [cchDest]
│ ││  │ │   0x1000832b      57             push edi
│ ││  │ │   0x1000832c      ff7514         push dword [cchSrc]
│ ││  │ │   0x1000832f      ff75f4         push dword [lpSrcStr]
│ ││  │ │   0x10008332      ff750c         push dword [dwMapFlags]
│ ││  │ │   0x10008335      ff7508         push dword [Locale]
│ ││  │ │   0x10008338      ffd6           call esi
│ ││  │ │   0x1000833a      8945f8         mov dword [cchDest], eax
│ ││  │ │   0x1000833d      3bc3           cmp eax, ebx
│ ││  │┌──< 0x1000833f      7504           jne 0x10008345
│ ││  │││   0x10008341      33f6           xor esi, esi
│ ││ ┌────< 0x10008343      eb25           jmp 0x1000836a
│ ││ ││││   ; CODE XREF from fcn.1000801d @ 0x1000833f(x)
│ ││ ││└──> 0x10008345      ff751c         push dword [arg_1ch]        ; int32_t arg_1ch
│ ││ ││ │   0x10008348      8d45f8         lea eax, [cchDest]
│ ││ ││ │   0x1000834b      ff7518         push dword [lpDestStr]      ; int32_t arg_18h
│ ││ ││ │   0x1000834e      50             push eax                    ; int32_t arg_14h
│ ││ ││ │   0x1000834f      57             push edi                    ; int32_t arg_10h
│ ││ ││ │   0x10008350      ff7520         push dword [CodePage]       ; UINT CodePage
│ ││ ││ │   0x10008353      ff75ec         push dword [var_14h]        ; int32_t arg_8h
│ ││ ││ │   0x10008356      e8a5180000     call fcn.10009c00
│ ││ ││ │   0x1000835b      8bf0           mov esi, eax
│ ││ ││ │   0x1000835d      8975f0         mov dword [var_10h], esi
│ ││ ││ │   0x10008360      83c418         add esp, 0x18
│ ││ ││ │   0x10008363      f7de           neg esi
│ ││ ││ │   0x10008365      1bf6           sbb esi, esi
│ ││ ││ │   0x10008367      2375f8         and esi, dword [cchDest]
│ ││ ││ │   ; CODE XREF from fcn.1000801d @ 0x10008343(x)
│ ││ └────> 0x1000836a      57             push edi                    ; LPCWCH arg_8h
│ ││  │ │   0x1000836b      e88dfcffff     call fcn.10007ffd
│ ││  │ │   0x10008370      59             pop ecx
│ ││  │┌──< 0x10008371      eb1a           jmp 0x1000838d
│ ││  │││   ; CODE XREF from fcn.1000801d @ 0x10008292(x)
│ ││  ││└─> 0x10008373      ff751c         push dword [arg_1ch]        ; int cchDest
│ ││  ││    0x10008376      ff7518         push dword [lpDestStr]      ; LPSTR lpDestStr
│ ││  ││    0x10008379      ff7514         push dword [cchSrc]         ; int cchSrc
│ ││  ││    0x1000837c      ff7510         push dword [arg_10h]        ; LPCSTR lpSrcStr
│ ││  ││    0x1000837f      ff750c         push dword [dwMapFlags]     ; DWORD dwMapFlags
│ ││  ││    0x10008382      ff7508         push dword [Locale]         ; LCID Locale
│ ││  ││    0x10008385      ff1508b10010   call dword [sym.imp.KERNEL32.dll_LCMapStringA] ; 0x1000b108 ; int LCMapStringA(LCID Locale, DWORD dwMapFlags, LPCSTR lpSrcStr, int cchSrc, LPSTR lpDestStr, int cchDest)
│ ││  ││    0x1000838b      8bf0           mov esi, eax
│ ││  ││    ; CODE XREFS from fcn.1000801d @ 0x100082d1(x), 0x10008371(x)
│ └────└──> 0x1000838d      395df4         cmp dword [lpSrcStr], ebx
│  │  │ ┌─< 0x10008390      7409           je 0x1000839b
│  │  │ │   0x10008392      ff75f4         push dword [lpSrcStr]
│  │  │ │   0x10008395      e81bacffff     call fcn.10002fb5
│  │  │ │   0x1000839a      59             pop ecx
│  │  │ │   ; CODE XREF from fcn.1000801d @ 0x10008390(x)
│  │  │ └─> 0x1000839b      8b45f0         mov eax, dword [var_10h]
│  │  │     0x1000839e      3bc3           cmp eax, ebx
│  │  │ ┌─< 0x100083a0      740c           je 0x100083ae
│  │  │ │   0x100083a2      394518         cmp dword [lpDestStr], eax
│  │  │┌──< 0x100083a5      7407           je 0x100083ae
│  │  │││   0x100083a7      50             push eax
│  │  │││   0x100083a8      e808acffff     call fcn.10002fb5
│  │  │││   0x100083ad      59             pop ecx
│  │  │││   ; CODE XREFS from fcn.1000801d @ 0x100083a0(x), 0x100083a5(x)
│  │  │└└─> 0x100083ae      8bc6           mov eax, esi
│  │  │     ; CODE XREFS from fcn.1000801d @ 0x10008252(x), 0x1000828a(x)
│  └──└───> 0x100083b0      8d65e0         lea esp, [var_20h]
│           0x100083b3      5f             pop edi
│           0x100083b4      5e             pop esi
│           0x100083b5      5b             pop ebx
│           0x100083b6      8b4dfc         mov ecx, dword [var_4h]
│           0x100083b9      33cd           xor ecx, ebp
│           0x100083bb      e8548fffff     call fcn.10001314
│           0x100083c0      c9             leave
└           0x100083c1      c3             ret
=== FUNCTION 0x10004fbc fcn.10004fbc ===
            ; CALL XREF from fcn.10004f21 @ 0x10004fb2(x)
┌ 9: fcn.10004fbc ();
│           0x10004fbc      6a0d           push 0xd                    ; 13
│           0x10004fbe      e8540c0000     call fcn.10005c17
│           0x10004fc3      59             pop ecx
└           0x10004fc4      c3             ret
=== FUNCTION 0x10004fc5 fcn.10004fc5 ===
            ; CALL XREF from fcn.10005041 @ 0x1000505c(x)
            ; CALL XREF from fcn.10005226 @ 0x1000524b(x)
┌ 124: fcn.10004fc5 ();
│ afv: vars(3:sp[0x8..0x14])
│           0x10004fc5      8bff           mov edi, edi
│           0x10004fc7      55             push ebp
│           0x10004fc8      8bec           mov ebp, esp
│           0x10004fca      83ec10         sub esp, 0x10
│           0x10004fcd      53             push ebx
│           0x10004fce      33db           xor ebx, ebx
│           0x10004fd0      53             push ebx
│           0x10004fd1      8d4df0         lea ecx, [var_10h]
│           0x10004fd4      e802cdffff     call fcn.10001cdb
│           0x10004fd9      891d9cf30010   mov dword [0x1000f39c], ebx ; [0x1000f39c:4]=0
│           0x10004fdf      83fefe         cmp esi, 0xfffffffe
│       ┌─< 0x10004fe2      751e           jne 0x10005002
│       │   0x10004fe4      c7059cf300..   mov dword [0x1000f39c], 1   ; [0x1000f39c:4]=0
│       │   0x10004fee      ff15d4b00010   call dword [sym.imp.KERNEL32.dll_GetOEMCP] ; 0x1000b0d4 ; UINT GetOEMCP(void)
│       │   ; CODE XREFS from fcn.10004fc5 @ 0x10005017(x), 0x1000502e(x)
│     ┌┌──> 0x10004ff4      385dfc         cmp byte [var_4h], bl
│    ┌────< 0x10004ff7      7445           je 0x1000503e
│    │╎╎│   0x10004ff9      8b4df8         mov ecx, dword [var_8h]
│    │╎╎│   0x10004ffc      836170fd       and dword [ecx + 0x70], 0xfffffffd ; [0xfffffffd:4]=-1 ; 4294967293
│   ┌─────< 0x10005000      eb3c           jmp 0x1000503e
│   ││╎╎│   ; CODE XREF from fcn.10004fc5 @ 0x10004fe2(x)
│   ││╎╎└─> 0x10005002      83fefd         cmp esi, 0xfffffffd
│   ││╎╎┌─< 0x10005005      7512           jne 0x10005019
│   ││╎╎│   0x10005007      c7059cf300..   mov dword [0x1000f39c], 1   ; [0x1000f39c:4]=0
│   ││╎╎│   0x10005011      ff15d0b00010   call dword [sym.imp.KERNEL32.dll_GetACP] ; 0x1000b0d0 ; UINT GetACP(void)
│   ││└───< 0x10005017      ebdb           jmp 0x10004ff4
│   ││ ╎│   ; CODE XREF from fcn.10004fc5 @ 0x10005005(x)
│   ││ ╎└─> 0x10005019      83fefc         cmp esi, 0xfffffffc
│   ││ ╎┌─< 0x1000501c      7512           jne 0x10005030
│   ││ ╎│   0x1000501e      8b45f0         mov eax, dword [var_10h]
│   ││ ╎│   0x10005021      8b4004         mov eax, dword [eax + 4]
│   ││ ╎│   0x10005024      c7059cf300..   mov dword [0x1000f39c], 1   ; [0x1000f39c:4]=0
│   ││ └──< 0x1000502e      ebc4           jmp 0x10004ff4
│   ││  │   ; CODE XREF from fcn.10004fc5 @ 0x1000501c(x)
│   ││  └─> 0x10005030      385dfc         cmp byte [var_4h], bl
│   ││  ┌─< 0x10005033      7407           je 0x1000503c
│   ││  │   0x10005035      8b45f8         mov eax, dword [var_8h]
│   ││  │   0x10005038      836070fd       and dword [eax + 0x70], 0xfffffffd ; [0xfffffffd:4]=-1 ; 4294967293
│   ││  │   ; CODE XREF from fcn.10004fc5 @ 0x10005033(x)
│   ││  └─> 0x1000503c      8bc6           mov eax, esi
│   ││      ; CODE XREFS from fcn.10004fc5 @ 0x10004ff7(x), 0x10005000(x)
│   └└────> 0x1000503e      5b             pop ebx
│           0x1000503f      c9             leave
└           0x10005040      c3             ret
=== FUNCTION 0x10004d2a fcn.10004d2a ===
            ; CALL XREF from fcn.10005041 @ 0x1000506e(x)
┌ 100: fcn.10004d2a ();
│           0x10004d2a      8bff           mov edi, edi
│           0x10004d2c      56             push esi
│           0x10004d2d      57             push edi
│           0x10004d2e      8bf0           mov esi, eax
│           0x10004d30      6801010000     push 0x101                  ; 257
│           0x10004d35      33ff           xor edi, edi
│           0x10004d37      8d461c         lea eax, [esi + 0x1c]
│           0x10004d3a      57             push edi
│           0x10004d3b      50             push eax
│           0x10004d3c      e8fff2ffff     call fcn.10004040
│           0x10004d41      33c0           xor eax, eax
│           0x10004d43      0fb7c8         movzx ecx, ax
│           0x10004d46      8bc1           mov eax, ecx
│           0x10004d48      897e04         mov dword [esi + 4], edi
│           0x10004d4b      897e08         mov dword [esi + 8], edi
│           0x10004d4e      897e0c         mov dword [esi + 0xc], edi
│           0x10004d51      c1e110         shl ecx, 0x10
│           0x10004d54      0bc1           or eax, ecx
│           0x10004d56      8d7e10         lea edi, [esi + 0x10]
│           0x10004d59      ab             stosd dword es:[edi], eax
│           0x10004d5a      ab             stosd dword es:[edi], eax
│           0x10004d5b      ab             stosd dword es:[edi], eax
│           0x10004d5c      b960e40010     mov ecx, 0x1000e460
│           0x10004d61      83c40c         add esp, 0xc
│           0x10004d64      8d461c         lea eax, [esi + 0x1c]
│           0x10004d67      2bce           sub ecx, esi
│           0x10004d69      bf01010000     mov edi, 0x101              ; 257
│           ; CODE XREF from fcn.10004d2a @ 0x10004d75(x)
│       ┌─> 0x10004d6e      8a1401         mov dl, byte [ecx + eax]
│       ╎   0x10004d71      8810           mov byte [eax], dl
│       ╎   0x10004d73      40             inc eax
│       ╎   0x10004d74      4f             dec edi
│       └─< 0x10004d75      75f7           jne 0x10004d6e
│           0x10004d77      8d861d010000   lea eax, [esi + 0x11d]
│           0x10004d7d      be00010000     mov esi, 0x100              ; 256
│           ; CODE XREF from fcn.10004d2a @ 0x10004d89(x)
│       ┌─> 0x10004d82      8a1408         mov dl, byte [eax + ecx]
│       ╎   0x10004d85      8810           mov byte [eax], dl
│       ╎   0x10004d87      40             inc eax
│       ╎   0x10004d88      4e             dec esi
│       └─< 0x10004d89      75f7           jne 0x10004d82
│           0x10004d8b      5f             pop edi
│           0x10004d8c      5e             pop esi
└           0x10004d8d      c3             ret
=== FUNCTION 0x10004cfb fcn.10004cfb ===
            ; CALL XREFS from fcn.10005041 @ 0x1000518f(x), 0x100051e4(x)
┌ 47: fcn.10004cfb ();
│           0x10004cfb      2da4030000     sub eax, 0x3a4              ; 932
│       ┌─< 0x10004d00      7422           je 0x10004d24
│       │   0x10004d02      83e804         sub eax, 4
│      ┌──< 0x10004d05      7417           je 0x10004d1e
│      ││   0x10004d07      83e80d         sub eax, 0xd                ; 13
│     ┌───< 0x10004d0a      740c           je 0x10004d18
│     │││   0x10004d0c      48             dec eax
│    ┌────< 0x10004d0d      7403           je 0x10004d12
│    ││││   0x10004d0f      33c0           xor eax, eax
│    ││││   0x10004d11      c3             ret
│    ││││   ; CODE XREF from fcn.10004cfb @ 0x10004d0d(x)
│    └────> 0x10004d12      b804040000     mov eax, 0x404              ; 1028
│     │││   0x10004d17      c3             ret
│     │││   ; CODE XREF from fcn.10004cfb @ 0x10004d0a(x)
│     └───> 0x10004d18      b812040000     mov eax, 0x412              ; 1042
│      ││   0x10004d1d      c3             ret
│      ││   ; CODE XREF from fcn.10004cfb @ 0x10004d05(x)
│      └──> 0x10004d1e      b804080000     mov eax, 0x804              ; 2052
│       │   0x10004d23      c3             ret
│       │   ; CODE XREF from fcn.10004cfb @ 0x10004d00(x)
│       └─> 0x10004d24      b811040000     mov eax, 0x411              ; 1041
└           0x10004d29      c3             ret
=== FUNCTION 0x10004d8e fcn.10004d8e ===
            ; CALL XREF from fcn.10005041 @ 0x100051b2(x)
┌ 403: fcn.10004d8e ();
│ afv: vars(9:sp[0x8..0x520])
│           0x10004d8e      8bff           mov edi, edi
│           0x10004d90      55             push ebp
│           0x10004d91      8bec           mov ebp, esp
│           0x10004d93      81ec1c050000   sub esp, 0x51c
│           0x10004d99      a100e00010     mov eax, dword [section..data] ; [0x1000e000:4]=0xbb40e64e ; "N\xe6@\xbb\xb1\x19\xbfD\x01"
│           0x10004d9e      33c5           xor eax, ebp
│           0x10004da0      8945fc         mov dword [var_4h], eax
│           0x10004da3      53             push ebx
│           0x10004da4      57             push edi                    ; LPCPINFO lpCPInfo
│           0x10004da5      8d85e8faffff   lea eax, [CodePage]
│           0x10004dab      50             push eax                    ; UINT CodePage
│           0x10004dac      ff7604         push dword [esi + 4]
│           0x10004daf      ff15ccb00010   call dword [sym.imp.KERNEL32.dll_GetCPInfo] ; 0x1000b0cc ; BOOL GetCPInfo(UINT CodePage, LPCPINFO lpCPInfo)
│           0x10004db5      bf00010000     mov edi, 0x100              ; 256
│           0x10004dba      85c0           test eax, eax
│       ┌─< 0x10004dbc      0f84fb000000   je 0x10004ebd
│       │   0x10004dc2      33c0           xor eax, eax
│       │   ; CODE XREF from fcn.10004d8e @ 0x10004dce(x)
│      ┌──> 0x10004dc4      888405fcfe..   mov byte [ebp + eax - 0x104], al
│      ╎│   0x10004dcb      40             inc eax
│      ╎│   0x10004dcc      3bc7           cmp eax, edi
│      └──< 0x10004dce      72f4           jb 0x10004dc4
│       │   0x10004dd0      8a85eefaffff   mov al, byte [var_512h]
│       │   0x10004dd6      c685fcfeff..   mov byte [var_104h], 0x20   ; ' '
│       │   0x10004ddd      84c0           test al, al
│      ┌──< 0x10004ddf      742e           je 0x10004e0f
│      ││   0x10004de1      8d9deffaffff   lea ebx, [var_511h]
│      ││   ; CODE XREF from fcn.10004d8e @ 0x10004e0d(x)
│     ┌───> 0x10004de7      0fb6c8         movzx ecx, al
│     ╎││   0x10004dea      0fb603         movzx eax, byte [ebx]
│     ╎││   0x10004ded      3bc8           cmp ecx, eax
│    ┌────< 0x10004def      7716           ja 0x10004e07
│    │╎││   0x10004df1      2bc1           sub eax, ecx
│    │╎││   0x10004df3      40             inc eax
│    │╎││   0x10004df4      50             push eax
│    │╎││   0x10004df5      8d940dfcfe..   lea edx, [ebp + ecx - 0x104]
│    │╎││   0x10004dfc      6a20           push 0x20                   ; 32
│    │╎││   0x10004dfe      52             push edx
│    │╎││   0x10004dff      e83cf2ffff     call fcn.10004040
│    │╎││   0x10004e04      83c40c         add esp, 0xc
│    │╎││   ; CODE XREF from fcn.10004d8e @ 0x10004def(x)
│    └────> 0x10004e07      43             inc ebx
│     ╎││   0x10004e08      8a03           mov al, byte [ebx]
│     ╎││   0x10004e0a      43             inc ebx
│     ╎││   0x10004e0b      84c0           test al, al
│     └───< 0x10004e0d      75d8           jne 0x10004de7
│      ││   ; CODE XREF from fcn.10004d8e @ 0x10004ddf(x)
│      └──> 0x10004e0f      6a00           push 0
│       │   0x10004e11      ff760c         push dword [esi + 0xc]
│       │   0x10004e14      8d85fcfaffff   lea eax, [var_504h]
│       │   0x10004e1a      ff7604         push dword [esi + 4]
│       │   0x10004e1d      50             push eax
│       │   0x10004e1e      57             push edi
│       │   0x10004e1f      8d85fcfeffff   lea eax, [var_104h]
│       │   0x10004e25      50             push eax
│       │   0x10004e26      6a01           push 1                      ; 1
│       │   0x10004e28      6a00           push 0
│       │   0x10004e2a      e892370000     call fcn.100085c1
│       │   0x10004e2f      33db           xor ebx, ebx
│       │   0x10004e31      53             push ebx
│       │   0x10004e32      ff7604         push dword [esi + 4]
│       │   0x10004e35      8d85fcfdffff   lea eax, [var_204h]
│       │   0x10004e3b      57             push edi
│       │   0x10004e3c      50             push eax
│       │   0x10004e3d      57             push edi
│       │   0x10004e3e      8d85fcfeffff   lea eax, [var_104h]
│       │   0x10004e44      50             push eax
│       │   0x10004e45      57             push edi
│       │   0x10004e46      ff760c         push dword [esi + 0xc]
│       │   0x10004e49      53             push ebx
│       │   0x10004e4a      e873350000     call fcn.100083c2
│       │   0x10004e4f      83c444         add esp, 0x44
│       │   0x10004e52      53             push ebx
│       │   0x10004e53      ff7604         push dword [esi + 4]
│       │   0x10004e56      8d85fcfcffff   lea eax, [var_304h]
│       │   0x10004e5c      57             push edi
│       │   0x10004e5d      50             push eax
│       │   0x10004e5e      57             push edi
│       │   0x10004e5f      8d85fcfeffff   lea eax, [var_104h]
│       │   0x10004e65      50             push eax
│       │   0x10004e66      6800020000     push 0x200                  ; 512
│       │   0x10004e6b      ff760c         push dword [esi + 0xc]
│       │   0x10004e6e      53             push ebx
│       │   0x10004e6f      e84e350000     call fcn.100083c2
│       │   0x10004e74      83c424         add esp, 0x24
│       │   0x10004e77      33c0           xor eax, eax
│       │   ; CODE XREF from fcn.10004d8e @ 0x10004eb9(x)
│      ┌──> 0x10004e79      0fb78c45fc..   movzx ecx, word [ebp + eax*2 - 0x504]
│      ╎│   0x10004e81      f6c101         test cl, 1                  ; 1
│     ┌───< 0x10004e84      740e           je 0x10004e94
│     │╎│   0x10004e86      804c061d10     or byte [esi + eax + 0x1d], 0x10 ; [0x10:1]=255 ; 16
│     │╎│   0x10004e8b      8a8c05fcfd..   mov cl, byte [ebp + eax - 0x204]
│    ┌────< 0x10004e92      eb11           jmp 0x10004ea5
│    ││╎│   ; CODE XREF from fcn.10004d8e @ 0x10004e84(x)
│    │└───> 0x10004e94      f6c102         test cl, 2                  ; 2
│    │┌───< 0x10004e97      7415           je 0x10004eae
│    ││╎│   0x10004e99      804c061d20     or byte [esi + eax + 0x1d], 0x20 ; [0x20:1]=255 ; 32
│    ││╎│   0x10004e9e      8a8c05fcfc..   mov cl, byte [ebp + eax - 0x304]
│    ││╎│   ; CODE XREF from fcn.10004d8e @ 0x10004e92(x)
│    └────> 0x10004ea5      888c061d01..   mov byte [esi + eax + 0x11d], cl
│    ┌────< 0x10004eac      eb08           jmp 0x10004eb6
│    ││╎│   ; CODE XREF from fcn.10004d8e @ 0x10004e97(x)
│    │└───> 0x10004eae      c684061d01..   mov byte [esi + eax + 0x11d], 0
│    │ ╎│   ; CODE XREF from fcn.10004d8e @ 0x10004eac(x)
│    └────> 0x10004eb6      40             inc eax
│      ╎│   0x10004eb7      3bc7           cmp eax, edi
│      └──< 0x10004eb9      72be           jb 0x10004e79
│      ┌──< 0x10004ebb      eb56           jmp 0x10004f13
│      ││   ; CODE XREF from fcn.10004d8e @ 0x10004dbc(x)
│      │└─> 0x10004ebd      8d861d010000   lea eax, [esi + 0x11d]
│      │    0x10004ec3      c785e4faff..   mov dword [var_51ch], 0xffffff9f ; 4294967199
│      │    0x10004ecd      33c9           xor ecx, ecx
│      │    0x10004ecf      2985e4faffff   sub dword [var_51ch], eax
│      │    ; CODE XREF from fcn.10004d8e @ 0x10004f11(x)
│      │┌─> 0x10004ed5      8b95e4faffff   mov edx, dword [var_51ch]
│      │╎   0x10004edb      8d840e1d01..   lea eax, [esi + ecx + 0x11d]
│      │╎   0x10004ee2      03d0           add edx, eax
│      │╎   0x10004ee4      8d5a20         lea ebx, [edx + 0x20]
│      │╎   0x10004ee7      83fb19         cmp ebx, 0x19               ; 25
│     ┌───< 0x10004eea      770c           ja 0x10004ef8
│     ││╎   0x10004eec      804c0e1d10     or byte [esi + ecx + 0x1d], 0x10 ; [0x10:1]=255 ; 16
│     ││╎   0x10004ef1      8ad1           mov dl, cl
│     ││╎   0x10004ef3      80c220         add dl, 0x20                ; 32
│    ┌────< 0x10004ef6      eb0f           jmp 0x10004f07
│    │││╎   ; CODE XREF from fcn.10004d8e @ 0x10004eea(x)
│    │└───> 0x10004ef8      83fa19         cmp edx, 0x19               ; 25
│    │┌───< 0x10004efb      770e           ja 0x10004f0b
│    │││╎   0x10004efd      804c0e1d20     or byte [esi + ecx + 0x1d], 0x20 ; [0x20:1]=255 ; 32
│    │││╎   0x10004f02      8ad1           mov dl, cl
│    │││╎   0x10004f04      80ea20         sub dl, 0x20                ; 32
│    │││╎   ; CODE XREF from fcn.10004d8e @ 0x10004ef6(x)
│    └────> 0x10004f07      8810           mov byte [eax], dl
│    ┌────< 0x10004f09      eb03           jmp 0x10004f0e
│    │││╎   ; CODE XREF from fcn.10004d8e @ 0x10004efb(x)
│    │└───> 0x10004f0b      c60000         mov byte [eax], 0
│    │ │╎   ; CODE XREF from fcn.10004d8e @ 0x10004f09(x)
│    └────> 0x10004f0e      41             inc ecx
│      │╎   0x10004f0f      3bcf           cmp ecx, edi
│      │└─< 0x10004f11      72c2           jb 0x10004ed5
│      │    ; CODE XREF from fcn.10004d8e @ 0x10004ebb(x)
│      └──> 0x10004f13      8b4dfc         mov ecx, dword [var_4h]
│           0x10004f16      5f             pop edi
│           0x10004f17      33cd           xor ecx, ebp
│           0x10004f19      5b             pop ebx
│           0x10004f1a      e8f5c3ffff     call fcn.10001314
│           0x10004f1f      c9             leave
└           0x10004f20      c3             ret
=== FUNCTION 0x10005041 fcn.10005041 ===
            ; CALL XREF from fcn.10005226 @ 0x10005284(x)
┌ 485: fcn.10005041 (int32_t arg_8h, int32_t arg_ch);
│ `- args(sp[0x4..0x8]) vars(6:sp[0x8..0x24])
│           0x10005041      8bff           mov edi, edi
│           0x10005043      55             push ebp
│           0x10005044      8bec           mov ebp, esp
│           0x10005046      83ec20         sub esp, 0x20
│           0x10005049      a100e00010     mov eax, dword [section..data] ; [0x1000e000:4]=0xbb40e64e ; "N\xe6@\xbb\xb1\x19\xbfD\x01"
│           0x1000504e      33c5           xor eax, ebp
│           0x10005050      8945fc         mov dword [var_4h], eax
│           0x10005053      53             push ebx
│           0x10005054      8b5d0c         mov ebx, dword [arg_ch]
│           0x10005057      56             push esi
│           0x10005058      8b7508         mov esi, dword [arg_8h]
│           0x1000505b      57             push edi
│           0x1000505c      e864ffffff     call fcn.10004fc5
│           0x10005061      8bf8           mov edi, eax
│           0x10005063      33f6           xor esi, esi
│           0x10005065      897d08         mov dword [arg_8h], edi
│           0x10005068      3bfe           cmp edi, esi
│       ┌─< 0x1000506a      750e           jne 0x1000507a
│       │   ; CODE XREF from fcn.10005041 @ 0x1000520e(x)
│      ┌──> 0x1000506c      8bc3           mov eax, ebx
│      ╎│   0x1000506e      e8b7fcffff     call fcn.10004d2a
│      ╎│   ; CODE XREF from fcn.10005041 @ 0x100051b7(x)
│     ┌───> 0x10005073      33c0           xor eax, eax
│    ┌────< 0x10005075      e99d010000     jmp 0x10005217
│    │╎╎│   ; CODE XREF from fcn.10005041 @ 0x1000506a(x)
│    │╎╎└─> 0x1000507a      8975e4         mov dword [var_1ch], esi
│    │╎╎    0x1000507d      33c0           xor eax, eax
│    │╎╎    ; CODE XREF from fcn.10005041 @ 0x10005096(x)
│    │╎╎┌─> 0x1000507f      39b890e80010   cmp dword [eax + 0x1000e890], edi
│   ┌─────< 0x10005085      0f8491000000   je 0x1000511c
│   ││╎╎╎   0x1000508b      ff45e4         inc dword [var_1ch]
│   ││╎╎╎   0x1000508e      83c030         add eax, 0x30               ; 48
│   ││╎╎╎   0x10005091      3df0000000     cmp eax, 0xf0               ; 240
│   ││╎╎└─< 0x10005096      72e7           jb 0x1000507f
│   ││╎╎    0x10005098      81ffe8fd0000   cmp edi, 0xfde8
│   ││╎╎┌─< 0x1000509e      0f8470010000   je 0x10005214
│   ││╎╎│   0x100050a4      81ffe9fd0000   cmp edi, 0xfde9
│  ┌──────< 0x100050aa      0f8464010000   je 0x10005214
│  │││╎╎│   0x100050b0      0fb7c7         movzx eax, di
│  │││╎╎│   0x100050b3      50             push eax                    ; UINT CodePage
│  │││╎╎│   0x100050b4      ff15d8b00010   call dword [sym.imp.KERNEL32.dll_IsValidCodePage] ; 0x1000b0d8 ; BOOL IsValidCodePage(UINT CodePage)
│  │││╎╎│   0x100050ba      85c0           test eax, eax
│ ┌───────< 0x100050bc      0f8452010000   je 0x10005214
│ ││││╎╎│   0x100050c2      8d45e8         lea eax, [lpCPInfo]
│ ││││╎╎│   0x100050c5      50             push eax                    ; LPCPINFO lpCPInfo
│ ││││╎╎│   0x100050c6      57             push edi                    ; UINT CodePage
│ ││││╎╎│   0x100050c7      ff15ccb00010   call dword [sym.imp.KERNEL32.dll_GetCPInfo] ; 0x1000b0cc ; BOOL GetCPInfo(UINT CodePage, LPCPINFO lpCPInfo)
│ ││││╎╎│   0x100050cd      85c0           test eax, eax
│ ────────< 0x100050cf      0f8433010000   je 0x10005208
│ ││││╎╎│   0x100050d5      6801010000     push 0x101                  ; 257
│ ││││╎╎│   0x100050da      8d431c         lea eax, [ebx + 0x1c]
│ ││││╎╎│   0x100050dd      56             push esi
│ ││││╎╎│   0x100050de      50             push eax
│ ││││╎╎│   0x100050df      e85cefffff     call fcn.10004040
│ ││││╎╎│   0x100050e4      33d2           xor edx, edx
│ ││││╎╎│   0x100050e6      42             inc edx
│ ││││╎╎│   0x100050e7      83c40c         add esp, 0xc
│ ││││╎╎│   0x100050ea      897b04         mov dword [ebx + 4], edi
│ ││││╎╎│   0x100050ed      89730c         mov dword [ebx + 0xc], esi
│ ││││╎╎│   0x100050f0      3955e8         cmp dword [lpCPInfo], edx
│ ────────< 0x100050f3      0f86f8000000   jbe 0x100051f1
│ ││││╎╎│   0x100050f9      807dee00       cmp byte [var_12h], 0
│ ────────< 0x100050fd      0f84cf000000   je 0x100051d2
│ ││││╎╎│   0x10005103      8d75ef         lea esi, [var_11h]
│ ││││╎╎│   ; CODE XREF from fcn.10005041 @ 0x100051cc(x)
│ ────────> 0x10005106      8a0e           mov cl, byte [esi]
│ ││││╎╎│   0x10005108      84c9           test cl, cl
│ ────────< 0x1000510a      0f84c2000000   je 0x100051d2
│ ││││╎╎│   0x10005110      0fb646ff       movzx eax, byte [esi - 1]
│ ││││╎╎│   0x10005114      0fb6c9         movzx ecx, cl
│ ────────< 0x10005117      e9a6000000     jmp 0x100051c2
│ ││││╎╎│   ; CODE XREF from fcn.10005041 @ 0x10005085(x)
│ ││└─────> 0x1000511c      6801010000     push 0x101                  ; 257
│ ││ │╎╎│   0x10005121      8d431c         lea eax, [ebx + 0x1c]
│ ││ │╎╎│   0x10005124      56             push esi
│ ││ │╎╎│   0x10005125      50             push eax
│ ││ │╎╎│   0x10005126      e815efffff     call fcn.10004040
│ ││ │╎╎│   0x1000512b      8b4de4         mov ecx, dword [var_1ch]
│ ││ │╎╎│   0x1000512e      83c40c         add esp, 0xc
│ ││ │╎╎│   0x10005131      6bc930         imul ecx, ecx, 0x30         ; 48
│ ││ │╎╎│   0x10005134      8975e0         mov dword [var_20h], esi
│ ││ │╎╎│   0x10005137      8db1a0e80010   lea esi, [ecx + 0x1000e8a0]
│ ││ │╎╎│   0x1000513d      8975e4         mov dword [var_1ch], esi
│ ││┌─────< 0x10005140      eb2a           jmp 0x1000516c
│ ││││╎╎│   ; CODE XREF from fcn.10005041 @ 0x1000516f(x)
│ ────────> 0x10005142      8a4601         mov al, byte [esi + 1]
│ ││││╎╎│   0x10005145      84c0           test al, al
│ ────────< 0x10005147      7428           je 0x10005171
│ ││││╎╎│   0x10005149      0fb63e         movzx edi, byte [esi]
│ ││││╎╎│   0x1000514c      0fb6c0         movzx eax, al
│ ────────< 0x1000514f      eb12           jmp 0x10005163
│ ││││╎╎│   ; CODE XREF from fcn.10005041 @ 0x10005165(x)
│ ────────> 0x10005151      8b45e0         mov eax, dword [var_20h]
│ ││││╎╎│   0x10005154      8a808ce80010   mov al, byte [eax + 0x1000e88c] ; [0x1000e88c:1]=1
│ ││││╎╎│   0x1000515a      08443b1d       or byte [ebx + edi + 0x1d], al
│ ││││╎╎│   0x1000515e      0fb64601       movzx eax, byte [esi + 1]
│ ││││╎╎│   0x10005162      47             inc edi
│ ││││╎╎│   ; CODE XREF from fcn.10005041 @ 0x1000514f(x)
│ ────────> 0x10005163      3bf8           cmp edi, eax
│ ────────< 0x10005165      76ea           jbe 0x10005151
│ ││││╎╎│   0x10005167      8b7d08         mov edi, dword [arg_8h]
│ ││││╎╎│   0x1000516a      46             inc esi
│ ││││╎╎│   0x1000516b      46             inc esi
│ ││││╎╎│   ; CODE XREFS from fcn.10005041 @ 0x10005140(x), 0x10005181(x)
│ ──└─────> 0x1000516c      803e00         cmp byte [esi], 0
│ ────────< 0x1000516f      75d1           jne 0x10005142
│ ││ │╎╎│   ; CODE XREF from fcn.10005041 @ 0x10005147(x)
│ ────────> 0x10005171      8b75e4         mov esi, dword [var_1ch]
│ ││ │╎╎│   0x10005174      ff45e0         inc dword [var_20h]
│ ││ │╎╎│   0x10005177      83c608         add esi, 8
│ ││ │╎╎│   0x1000517a      837de004       cmp dword [var_20h], 4
│ ││ │╎╎│   0x1000517e      8975e4         mov dword [var_1ch], esi
│ ────────< 0x10005181      72e9           jb 0x1000516c
│ ││ │╎╎│   0x10005183      8bc7           mov eax, edi
│ ││ │╎╎│   0x10005185      897b04         mov dword [ebx + 4], edi
│ ││ │╎╎│   0x10005188      c743080100..   mov dword [ebx + 8], 1
│ ││ │╎╎│   0x1000518f      e867fbffff     call fcn.10004cfb
│ ││ │╎╎│   0x10005194      6a06           push 6                      ; 6
│ ││ │╎╎│   0x10005196      89430c         mov dword [ebx + 0xc], eax
│ ││ │╎╎│   0x10005199      8d4310         lea eax, [ebx + 0x10]
│ ││ │╎╎│   0x1000519c      8d8994e80010   lea ecx, [ecx + 0x1000e894]
│ ││ │╎╎│   0x100051a2      5a             pop edx
│ ││ │╎╎│   ; CODE XREF from fcn.10005041 @ 0x100051ae(x)
│ ││┌─────> 0x100051a3      668b31         mov si, word [ecx]
│ ││╎│╎╎│   0x100051a6      41             inc ecx
│ ││╎│╎╎│   0x100051a7      668930         mov word [eax], si
│ ││╎│╎╎│   0x100051aa      41             inc ecx
│ ││╎│╎╎│   0x100051ab      40             inc eax
│ ││╎│╎╎│   0x100051ac      40             inc eax
│ ││╎│╎╎│   0x100051ad      4a             dec edx
│ ││└─────< 0x100051ae      75f3           jne 0x100051a3
│ ││ │╎╎│   ; CODE XREF from fcn.10005041 @ 0x10005206(x)
│ ││┌─────> 0x100051b0      8bf3           mov esi, ebx
│ ││╎│╎╎│   0x100051b2      e8d7fbffff     call fcn.10004d8e
│ ││╎│└───< 0x100051b7      e9b7feffff     jmp 0x10005073
│ ││╎│ ╎│   ; CODE XREF from fcn.10005041 @ 0x100051c4(x)
│ ││╎│┌───> 0x100051bc      804c031d04     or byte [ebx + eax + 0x1d], 4
│ ││╎│╎╎│   0x100051c1      40             inc eax
│ ││╎│╎╎│   ; CODE XREF from fcn.10005041 @ 0x10005117(x)
│ ────────> 0x100051c2      3bc1           cmp eax, ecx
│ ││╎│└───< 0x100051c4      76f6           jbe 0x100051bc
│ ││╎│ ╎│   0x100051c6      46             inc esi
│ ││╎│ ╎│   0x100051c7      46             inc esi
│ ││╎│ ╎│   0x100051c8      807eff00       cmp byte [esi - 1], 0
│ ────────< 0x100051cc      0f8534ffffff   jne 0x10005106
│ ││╎│ ╎│   ; CODE XREFS from fcn.10005041 @ 0x100050fd(x), 0x1000510a(x)
│ ────────> 0x100051d2      8d431e         lea eax, [ebx + 0x1e]
│ ││╎│ ╎│   0x100051d5      b9fe000000     mov ecx, 0xfe               ; 254
│ ││╎│ ╎│   ; CODE XREF from fcn.10005041 @ 0x100051df(x)
│ ││╎│┌───> 0x100051da      800808         or byte [eax], 8
│ ││╎│╎╎│   0x100051dd      40             inc eax
│ ││╎│╎╎│   0x100051de      49             dec ecx
│ ││╎│└───< 0x100051df      75f9           jne 0x100051da
│ ││╎│ ╎│   0x100051e1      8b4304         mov eax, dword [ebx + 4]
│ ││╎│ ╎│   0x100051e4      e812fbffff     call fcn.10004cfb
│ ││╎│ ╎│   0x100051e9      89430c         mov dword [ebx + 0xc], eax
│ ││╎│ ╎│   0x100051ec      895308         mov dword [ebx + 8], edx
│ ││╎│┌───< 0x100051ef      eb03           jmp 0x100051f4
│ ││╎││╎│   ; CODE XREF from fcn.10005041 @ 0x100050f3(x)
│ ────────> 0x100051f1      897308         mov dword [ebx + 8], esi
│ ││╎││╎│   ; CODE XREF from fcn.10005041 @ 0x100051ef(x)
│ ││╎│└───> 0x100051f4      33c0           xor eax, eax
│ ││╎│ ╎│   0x100051f6      0fb7c8         movzx ecx, ax
│ ││╎│ ╎│   0x100051f9      8bc1           mov eax, ecx
│ ││╎│ ╎│   0x100051fb      c1e110         shl ecx, 0x10
│ ││╎│ ╎│   0x100051fe      0bc1           or eax, ecx
│ ││╎│ ╎│   0x10005200      8d7b10         lea edi, [ebx + 0x10]
│ ││╎│ ╎│   0x10005203      ab             stosd dword es:[edi], eax
│ ││╎│ ╎│   0x10005204      ab             stosd dword es:[edi], eax
│ ││╎│ ╎│   0x10005205      ab             stosd dword es:[edi], eax
│ ││└─────< 0x10005206      eba8           jmp 0x100051b0
│ ││ │ ╎│   ; CODE XREF from fcn.10005041 @ 0x100050cf(x)
│ ────────> 0x10005208      39359cf30010   cmp dword [0x1000f39c], esi ; [0x1000f39c:4]=0
│ ││ │ └──< 0x1000520e      0f8558feffff   jne 0x1000506c
│ ││ │  │   ; CODE XREFS from fcn.10005041 @ 0x1000509e(x), 0x100050aa(x), 0x100050bc(x)
│ └└────└─> 0x10005214      83c8ff         or eax, 0xffffffff          ; -1
│    │      ; CODE XREF from fcn.10005041 @ 0x10005075(x)
│    └────> 0x10005217      8b4dfc         mov ecx, dword [var_4h]
│           0x1000521a      5f             pop edi
│           0x1000521b      5e             pop esi
│           0x1000521c      33cd           xor ecx, ebp
│           0x1000521e      5b             pop ebx
│           0x1000521f      e8f0c0ffff     call fcn.10001314
│           0x10005224      c9             leave
└           0x10005225      c3             ret
=== FUNCTION 0x10005387 fcn.10005387 ===
            ; CALL XREF from fcn.10005226 @ 0x10005380(x)
┌ 9: fcn.10005387 ();
│           0x10005387      6a0d           push 0xd                    ; 13
│           0x10005389      e889080000     call fcn.10005c17
│           0x1000538e      59             pop ecx
└           0x1000538f      c3             ret
=== FUNCTION 0x100087dd fcn.100087dd ===
            ; CALL XREF from fcn.100053de @ 0x10005424(x)
┌ 142: fcn.100087dd (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x100087dd      8bff           mov edi, edi
│           0x100087df      55             push ebp
│           0x100087e0      8bec           mov ebp, esp
│           0x100087e2      56             push esi
│           0x100087e3      8b7508         mov esi, dword [arg_8h]
│           0x100087e6      85f6           test esi, esi
│       ┌─< 0x100087e8      747e           je 0x10008868
│       │   0x100087ea      8b460c         mov eax, dword [esi + 0xc]
│       │   0x100087ed      3b0574ed0010   cmp eax, dword [0x1000ed74] ; [0x1000ed74:4]=0x1000f884
│      ┌──< 0x100087f3      7407           je 0x100087fc
│      ││   0x100087f5      50             push eax
│      ││   0x100087f6      e8baa7ffff     call fcn.10002fb5
│      ││   0x100087fb      59             pop ecx
│      ││   ; CODE XREF from fcn.100087dd @ 0x100087f3(x)
│      └──> 0x100087fc      8b4610         mov eax, dword [esi + 0x10]
│       │   0x100087ff      3b0578ed0010   cmp eax, dword [0x1000ed78] ; [0x1000ed78:4]=0x1000f884
│      ┌──< 0x10008805      7407           je 0x1000880e
│      ││   0x10008807      50             push eax
│      ││   0x10008808      e8a8a7ffff     call fcn.10002fb5
│      ││   0x1000880d      59             pop ecx
│      ││   ; CODE XREF from fcn.100087dd @ 0x10008805(x)
│      └──> 0x1000880e      8b4614         mov eax, dword [esi + 0x14]
│       │   0x10008811      3b057ced0010   cmp eax, dword [0x1000ed7c] ; [0x1000ed7c:4]=0x1000f884
│      ┌──< 0x10008817      7407           je 0x10008820
│      ││   0x10008819      50             push eax
│      ││   0x1000881a      e896a7ffff     call fcn.10002fb5
│      ││   0x1000881f      59             pop ecx
│      ││   ; CODE XREF from fcn.100087dd @ 0x10008817(x)
│      └──> 0x10008820      8b4618         mov eax, dword [esi + 0x18]
│       │   0x10008823      3b0580ed0010   cmp eax, dword [0x1000ed80] ; [0x1000ed80:4]=0x1000f884
│      ┌──< 0x10008829      7407           je 0x10008832
│      ││   0x1000882b      50             push eax
│      ││   0x1000882c      e884a7ffff     call fcn.10002fb5
│      ││   0x10008831      59             pop ecx
│      ││   ; CODE XREF from fcn.100087dd @ 0x10008829(x)
│      └──> 0x10008832      8b461c         mov eax, dword [esi + 0x1c]
│       │   0x10008835      3b0584ed0010   cmp eax, dword [0x1000ed84] ; [0x1000ed84:4]=0x1000f884
│      ┌──< 0x1000883b      7407           je 0x10008844
│      ││   0x1000883d      50             push eax
│      ││   0x1000883e      e872a7ffff     call fcn.10002fb5
│      ││   0x10008843      59             pop ecx
│      ││   ; CODE XREF from fcn.100087dd @ 0x1000883b(x)
│      └──> 0x10008844      8b4620         mov eax, dword [esi + 0x20]
│       │   0x10008847      3b0588ed0010   cmp eax, dword [0x1000ed88] ; [0x1000ed88:4]=0x1000f884
│      ┌──< 0x1000884d      7407           je 0x10008856
│      ││   0x1000884f      50             push eax
│      ││   0x10008850      e860a7ffff     call fcn.10002fb5
│      ││   0x10008855      59             pop ecx
│      ││   ; CODE XREF from fcn.100087dd @ 0x1000884d(x)
│      └──> 0x10008856      8b7624         mov esi, dword [esi + 0x24]
│       │   0x10008859      3b358ced0010   cmp esi, dword [0x1000ed8c] ; [0x1000ed8c:4]=0x1000f884
│      ┌──< 0x1000885f      7407           je 0x10008868
│      ││   0x10008861      56             push esi
│      ││   0x10008862      e84ea7ffff     call fcn.10002fb5
│      ││   0x10008867      59             pop ecx
│      ││   ; CODE XREFS from fcn.100087dd @ 0x100087e8(x), 0x1000885f(x)
│      └└─> 0x10008868      5e             pop esi
│           0x10008869      5d             pop ebp
└           0x1000886a      c3             ret
=== FUNCTION 0x10008798 fcn.10008798 ===
            ; CALL XREF from fcn.100053de @ 0x10005445(x)
┌ 69: fcn.10008798 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10008798      8bff           mov edi, edi
│           0x1000879a      55             push ebp
│           0x1000879b      8bec           mov ebp, esp
│           0x1000879d      56             push esi
│           0x1000879e      8b7508         mov esi, dword [arg_8h]
│           0x100087a1      85f6           test esi, esi
│       ┌─< 0x100087a3      7435           je 0x100087da
│       │   0x100087a5      8b06           mov eax, dword [esi]
│       │   0x100087a7      3b0568ed0010   cmp eax, dword [0x1000ed68] ; [0x1000ed68:4]=0x1000ed64
│      ┌──< 0x100087ad      7407           je 0x100087b6
│      ││   0x100087af      50             push eax
│      ││   0x100087b0      e800a8ffff     call fcn.10002fb5
│      ││   0x100087b5      59             pop ecx
│      ││   ; CODE XREF from fcn.10008798 @ 0x100087ad(x)
│      └──> 0x100087b6      8b4604         mov eax, dword [esi + 4]
│       │   0x100087b9      3b056ced0010   cmp eax, dword [0x1000ed6c] ; [0x1000ed6c:4]=0x1000f884
│      ┌──< 0x100087bf      7407           je 0x100087c8
│      ││   0x100087c1      50             push eax
│      ││   0x100087c2      e8eea7ffff     call fcn.10002fb5
│      ││   0x100087c7      59             pop ecx
│      ││   ; CODE XREF from fcn.10008798 @ 0x100087bf(x)
│      └──> 0x100087c8      8b7608         mov esi, dword [esi + 8]
│       │   0x100087cb      3b3570ed0010   cmp esi, dword [0x1000ed70] ; [0x1000ed70:4]=0x1000f884
│      ┌──< 0x100087d1      7407           je 0x100087da
│      ││   0x100087d3      56             push esi
│      ││   0x100087d4      e8dca7ffff     call fcn.10002fb5
│      ││   0x100087d9      59             pop ecx
│      ││   ; CODE XREFS from fcn.10008798 @ 0x100087a3(x), 0x100087d1(x)
│      └└─> 0x100087da      5e             pop esi
│           0x100087db      5d             pop ebp
└           0x100087dc      c3             ret
=== FUNCTION 0x10008603 fcn.10008603 ===
            ; CALL XREF from fcn.100053de @ 0x100054ca(x)
┌ 405: fcn.10008603 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10008603      8bff           mov edi, edi
│           0x10008605      55             push ebp
│           0x10008606      8bec           mov ebp, esp
│           0x10008608      56             push esi
│           0x10008609      8b7508         mov esi, dword [arg_8h]
│           0x1000860c      85f6           test esi, esi
│       ┌─< 0x1000860e      0f8481010000   je 0x10008795
│       │   0x10008614      ff7604         push dword [esi + 4]
│       │   0x10008617      e899a9ffff     call fcn.10002fb5
│       │   0x1000861c      ff7608         push dword [esi + 8]
│       │   0x1000861f      e891a9ffff     call fcn.10002fb5
│       │   0x10008624      ff760c         push dword [esi + 0xc]
│       │   0x10008627      e889a9ffff     call fcn.10002fb5
│       │   0x1000862c      ff7610         push dword [esi + 0x10]
│       │   0x1000862f      e881a9ffff     call fcn.10002fb5
│       │   0x10008634      ff7614         push dword [esi + 0x14]
│       │   0x10008637      e879a9ffff     call fcn.10002fb5
│       │   0x1000863c      ff7618         push dword [esi + 0x18]
│       │   0x1000863f      e871a9ffff     call fcn.10002fb5
│       │   0x10008644      ff36           push dword [esi]
│       │   0x10008646      e86aa9ffff     call fcn.10002fb5
│       │   0x1000864b      ff7620         push dword [esi + 0x20]
│       │   0x1000864e      e862a9ffff     call fcn.10002fb5
│       │   0x10008653      ff7624         push dword [esi + 0x24]
│       │   0x10008656      e85aa9ffff     call fcn.10002fb5
│       │   0x1000865b      ff7628         push dword [esi + 0x28]
│       │   0x1000865e      e852a9ffff     call fcn.10002fb5
│       │   0x10008663      ff762c         push dword [esi + 0x2c]
│       │   0x10008666      e84aa9ffff     call fcn.10002fb5
│       │   0x1000866b      ff7630         push dword [esi + 0x30]
│       │   0x1000866e      e842a9ffff     call fcn.10002fb5
│       │   0x10008673      ff7634         push dword [esi + 0x34]
│       │   0x10008676      e83aa9ffff     call fcn.10002fb5
│       │   0x1000867b      ff761c         push dword [esi + 0x1c]
│       │   0x1000867e      e832a9ffff     call fcn.10002fb5
│       │   0x10008683      ff7638         push dword [esi + 0x38]
│       │   0x10008686      e82aa9ffff     call fcn.10002fb5
│       │   0x1000868b      ff763c         push dword [esi + 0x3c]
│       │   0x1000868e      e822a9ffff     call fcn.10002fb5
│       │   0x10008693      83c440         add esp, 0x40
│       │   0x10008696      ff7640         push dword [esi + 0x40]
│       │   0x10008699      e817a9ffff     call fcn.10002fb5
│       │   0x1000869e      ff7644         push dword [esi + 0x44]
│       │   0x100086a1      e80fa9ffff     call fcn.10002fb5
│       │   0x100086a6      ff7648         push dword [esi + 0x48]
│       │   0x100086a9      e807a9ffff     call fcn.10002fb5
│       │   0x100086ae      ff764c         push dword [esi + 0x4c]
│       │   0x100086b1      e8ffa8ffff     call fcn.10002fb5
│       │   0x100086b6      ff7650         push dword [esi + 0x50]
│       │   0x100086b9      e8f7a8ffff     call fcn.10002fb5
│       │   0x100086be      ff7654         push dword [esi + 0x54]
│       │   0x100086c1      e8efa8ffff     call fcn.10002fb5
│       │   0x100086c6      ff7658         push dword [esi + 0x58]
│       │   0x100086c9      e8e7a8ffff     call fcn.10002fb5
│       │   0x100086ce      ff765c         push dword [esi + 0x5c]
│       │   0x100086d1      e8dfa8ffff     call fcn.10002fb5
│       │   0x100086d6      ff7660         push dword [esi + 0x60]
│       │   0x100086d9      e8d7a8ffff     call fcn.10002fb5
│       │   0x100086de      ff7664         push dword [esi + 0x64]
│       │   0x100086e1      e8cfa8ffff     call fcn.10002fb5
│       │   0x100086e6      ff7668         push dword [esi + 0x68]
│       │   0x100086e9      e8c7a8ffff     call fcn.10002fb5
│       │   0x100086ee      ff766c         push dword [esi + 0x6c]
│       │   0x100086f1      e8bfa8ffff     call fcn.10002fb5
│       │   0x100086f6      ff7670         push dword [esi + 0x70]
│       │   0x100086f9      e8b7a8ffff     call fcn.10002fb5
│       │   0x100086fe      ff7674         push dword [esi + 0x74]
│       │   0x10008701      e8afa8ffff     call fcn.10002fb5
│       │   0x10008706      ff7678         push dword [esi + 0x78]
│       │   0x10008709      e8a7a8ffff     call fcn.10002fb5
│       │   0x1000870e      ff767c         push dword [esi + 0x7c]
│       │   0x10008711      e89fa8ffff     call fcn.10002fb5
│       │   0x10008716      83c440         add esp, 0x40
│       │   0x10008719      ffb680000000   push dword [esi + 0x80]
│       │   0x1000871f      e891a8ffff     call fcn.10002fb5
│       │   0x10008724      ffb684000000   push dword [esi + 0x84]
│       │   0x1000872a      e886a8ffff     call fcn.10002fb5
│       │   0x1000872f      ffb688000000   push dword [esi + 0x88]
│       │   0x10008735      e87ba8ffff     call fcn.10002fb5
│       │   0x1000873a      ffb68c000000   push dword [esi + 0x8c]
│       │   0x10008740      e870a8ffff     call fcn.10002fb5
│       │   0x10008745      ffb690000000   push dword [esi + 0x90]
│       │   0x1000874b      e865a8ffff     call fcn.10002fb5
│       │   0x10008750      ffb694000000   push dword [esi + 0x94]
│       │   0x10008756      e85aa8ffff     call fcn.10002fb5
│       │   0x1000875b      ffb698000000   push dword [esi + 0x98]
│       │   0x10008761      e84fa8ffff     call fcn.10002fb5
│       │   0x10008766      ffb69c000000   push dword [esi + 0x9c]
│       │   0x1000876c      e844a8ffff     call fcn.10002fb5
│       │   0x10008771      ffb6a0000000   push dword [esi + 0xa0]
│       │   0x10008777      e839a8ffff     call fcn.10002fb5
│       │   0x1000877c      ffb6a4000000   push dword [esi + 0xa4]
│       │   0x10008782      e82ea8ffff     call fcn.10002fb5
│       │   0x10008787      ffb6a8000000   push dword [esi + 0xa8]
│       │   0x1000878d      e823a8ffff     call fcn.10002fb5
│       │   0x10008792      83c42c         add esp, 0x2c
│       │   ; CODE XREF from fcn.10008603 @ 0x1000860e(x)
│       └─> 0x10008795      5e             pop esi
│           0x10008796      5d             pop ebp
└           0x10008797      c3             ret
=== FUNCTION 0x1000564f fcn.1000564f ===
            ; CALL XREF from fcn.1000568d @ 0x100056e1(x)
┌ 62: fcn.1000564f ();
│           0x1000564f      85ff           test edi, edi
│       ┌─< 0x10005651      7437           je 0x1000568a
│       │   0x10005653      85c0           test eax, eax
│      ┌──< 0x10005655      7433           je 0x1000568a
│      ││   0x10005657      56             push esi
│      ││   0x10005658      8b30           mov esi, dword [eax]
│      ││   0x1000565a      3bf7           cmp esi, edi
│     ┌───< 0x1000565c      7428           je 0x10005686
│     │││   0x1000565e      57             push edi
│     │││   0x1000565f      8938           mov dword [eax], edi
│     │││   0x10005661      e8c1feffff     call fcn.10005527
│     │││   0x10005666      59             pop ecx
│     │││   0x10005667      85f6           test esi, esi
│    ┌────< 0x10005669      741b           je 0x10005686
│    ││││   0x1000566b      56             push esi
│    ││││   0x1000566c      e845ffffff     call fcn.100055b6
│    ││││   0x10005671      833e00         cmp dword [esi], 0
│    ││││   0x10005674      59             pop ecx
│   ┌─────< 0x10005675      750f           jne 0x10005686
│   │││││   0x10005677      81fe90e90010   cmp esi, 0x1000e990
│  ┌──────< 0x1000567d      7407           je 0x10005686
│  ││││││   0x1000567f      56             push esi
│  ││││││   0x10005680      e859fdffff     call fcn.100053de
│  ││││││   0x10005685      59             pop ecx
│  ││││││   ; CODE XREFS from fcn.1000564f @ 0x1000565c(x), 0x10005669(x), 0x10005675(x), 0x1000567d(x)
│  └└└└───> 0x10005686      8bc7           mov eax, edi
│      ││   0x10005688      5e             pop esi
│      ││   0x10005689      c3             ret
│      ││   ; CODE XREFS from fcn.1000564f @ 0x10005651(x), 0x10005655(x)
│      └└─> 0x1000568a      33c0           xor eax, eax
└           0x1000568c      c3             ret
=== FUNCTION 0x100056f7 fcn.100056f7 ===
            ; CALL XREF from fcn.1000568d @ 0x100056f0(x)
┌ 12: fcn.100056f7 ();
│ afv: vars(1:sp[0x1c..0x1c])
│           0x100056f7      6a0c           push 0xc                    ; 12
│           0x100056f9      e819050000     call fcn.10005c17
│           0x100056fe      59             pop ecx
│           0x100056ff      8b75e4         mov esi, dword [var_1ch]
└           0x10005702      c3             ret
=== FUNCTION 0x10008d90 fcn.10008d90 ===
            ; CALL XREF from fcn.10005703 @ 0x1000580b(x)
┌ 29: fcn.10008d90 (int32_t arg_8h, int32_t arg_ch, int32_t arg_10h, int32_t arg_14h);
│ `- args(sp[0x4..0x10])
│           0x10008d90      8bff           mov edi, edi
│           0x10008d92      55             push ebp
│           0x10008d93      8bec           mov ebp, esp
│           0x10008d95      6a00           push 0                      ; int32_t arg_18h
│           0x10008d97      ff7514         push dword [arg_14h]        ; DWORD dwFlags
│           0x10008d9a      ff7510         push dword [arg_10h]        ; int32_t arg_10h
│           0x10008d9d      ff750c         push dword [arg_ch]         ; uint32_t arg_ch
│           0x10008da0      ff7508         push dword [arg_8h]         ; int32_t arg_8h
│           0x10008da3      e87cfeffff     call fcn.10008c24
│           0x10008da8      83c414         add esp, 0x14
│           0x10008dab      5d             pop ebp
└           0x10008dac      c3             ret
=== FUNCTION 0x10008c24 fcn.10008c24 ===
            ; CALL XREF from fcn.10008d90 @ 0x10008da3(x)
┌ 364: fcn.10008c24 (int32_t arg_8h, uint32_t arg_ch, int32_t arg_10h, DWORD dwFlags, int32_t arg_18h);
│ `- args(sp[0x4..0x14]) vars(3:sp[0x8..0x14])
│           0x10008c24      8bff           mov edi, edi
│           0x10008c26      55             push ebp
│           0x10008c27      8bec           mov ebp, esp
│           0x10008c29      83ec10         sub esp, 0x10
│           0x10008c2c      53             push ebx
│           0x10008c2d      56             push esi
│           0x10008c2e      8b750c         mov esi, dword [arg_ch]
│           0x10008c31      33db           xor ebx, ebx
│           0x10008c33      57             push edi
│           0x10008c34      8b7d10         mov edi, dword [arg_10h]
│           0x10008c37      3bf3           cmp esi, ebx
│       ┌─< 0x10008c39      7514           jne 0x10008c4f
│       │   0x10008c3b      3bfb           cmp edi, ebx
│      ┌──< 0x10008c3d      7610           jbe 0x10008c4f
│      ││   0x10008c3f      8b4508         mov eax, dword [arg_8h]
│      ││   0x10008c42      3bc3           cmp eax, ebx
│     ┌───< 0x10008c44      7402           je 0x10008c48
│     │││   0x10008c46      8918           mov dword [eax], ebx
│     │││   ; CODE XREFS from fcn.10008c24 @ 0x10008c44(x), 0x10008d1d(x), 0x10008d2a(x)
│   ┌┌└───> 0x10008c48      33c0           xor eax, eax
│   ╎╎┌───< 0x10008c4a      e983000000     jmp 0x10008cd2
│   ╎╎│││   ; CODE XREFS from fcn.10008c24 @ 0x10008c39(x), 0x10008c3d(x)
│   ╎╎│└└─> 0x10008c4f      8b4508         mov eax, dword [arg_8h]
│   ╎╎│     0x10008c52      3bc3           cmp eax, ebx
│   ╎╎│ ┌─< 0x10008c54      7403           je 0x10008c59
│   ╎╎│ │   0x10008c56      8308ff         or dword [eax], 0xffffffff  ; [0xffffffff:4]=-1 ; -1
│   ╎╎│ │   ; CODE XREF from fcn.10008c24 @ 0x10008c54(x)
│   ╎╎│ └─> 0x10008c59      81ffffffff7f   cmp edi, 0x7fffffff
│   ╎╎│ ┌─< 0x10008c5f      761b           jbe 0x10008c7c
│   ╎╎│ │   0x10008c61      e8c88effff     call fcn.10001b2e
│   ╎╎│ │   0x10008c66      6a16           push 0x16                   ; 22
│   ╎╎│ │   0x10008c68      5e             pop esi
│   ╎╎│ │   0x10008c69      53             push ebx
│   ╎╎│ │   0x10008c6a      53             push ebx
│   ╎╎│ │   0x10008c6b      53             push ebx
│   ╎╎│ │   0x10008c6c      53             push ebx
│   ╎╎│ │   0x10008c6d      53             push ebx
│   ╎╎│ │   0x10008c6e      8930           mov dword [eax], esi
│   ╎╎│ │   0x10008c70      e8518effff     call fcn.10001ac6
│   ╎╎│ │   0x10008c75      83c414         add esp, 0x14
│   ╎╎│ │   ; CODE XREFS from fcn.10008c24 @ 0x10008cf9(x), 0x10008d06(x)
│  ┌───┌──> 0x10008c78      8bc6           mov eax, esi
│ ┌───────< 0x10008c7a      eb56           jmp 0x10008cd2
│ │╎╎╎│╎│   ; CODE XREF from fcn.10008c24 @ 0x10008c5f(x)
│ │╎╎╎│╎└─> 0x10008c7c      ff7518         push dword [arg_18h]
│ │╎╎╎│╎    0x10008c7f      8d4df0         lea ecx, [var_10h]
│ │╎╎╎│╎    0x10008c82      e85490ffff     call fcn.10001cdb
│ │╎╎╎│╎    0x10008c87      8b45f0         mov eax, dword [var_10h]
│ │╎╎╎│╎    0x10008c8a      395814         cmp dword [eax + 0x14], ebx
│ │╎╎╎│╎┌─< 0x10008c8d      0f859c000000   jne 0x10008d2f
│ │╎╎╎│╎│   0x10008c93      668b4514       mov ax, word [dwFlags]
│ │╎╎╎│╎│   0x10008c97      b9ff000000     mov ecx, 0xff               ; 255
│ │╎╎╎│╎│   0x10008c9c      663bc1         cmp ax, cx
│ ────────< 0x10008c9f      7636           jbe 0x10008cd7
│ │╎╎╎│╎│   0x10008ca1      3bf3           cmp esi, ebx
│ ────────< 0x10008ca3      740f           je 0x10008cb4
│ │╎╎╎│╎│   0x10008ca5      3bfb           cmp edi, ebx
│ ────────< 0x10008ca7      760b           jbe 0x10008cb4
│ │╎╎╎│╎│   0x10008ca9      57             push edi
│ │╎╎╎│╎│   0x10008caa      53             push ebx
│ │╎╎╎│╎│   0x10008cab      56             push esi
│ │╎╎╎│╎│   0x10008cac      e88fb3ffff     call fcn.10004040
│ │╎╎╎│╎│   0x10008cb1      83c40c         add esp, 0xc
│ │╎╎╎│╎│   ; CODE XREFS from fcn.10008c24 @ 0x10008ca3(x), 0x10008ca7(x), 0x10008d50(x), 0x10008d6a(x)
│ ────────> 0x10008cb4      e8758effff     call fcn.10001b2e
│ │╎╎╎│╎│   0x10008cb9      c7002a000000   mov dword [eax], 0x2a       ; '*'
│ │╎╎╎│╎│                                                              ; [0x2a:4]=-1 ; 42
│ │╎╎╎│╎│   0x10008cbf      e86a8effff     call fcn.10001b2e
│ │╎╎╎│╎│   0x10008cc4      8b00           mov eax, dword [eax]
│ │╎╎╎│╎│   0x10008cc6      385dfc         cmp byte [var_4h], bl
│ ────────< 0x10008cc9      7407           je 0x10008cd2
│ │╎╎╎│╎│   0x10008ccb      8b4df8         mov ecx, dword [var_8h]
│ │╎╎╎│╎│   0x10008cce      836170fd       and dword [ecx + 0x70], 0xfffffffd ; [0xfffffffd:4]=-1 ; 4294967293
│ │╎╎╎│╎│   ; CODE XREFS from fcn.10008c24 @ 0x10008c4a(x), 0x10008c7a(x), 0x10008cc9(x)
│ └───└───> 0x10008cd2      5f             pop edi
│  ╎╎╎ ╎│   0x10008cd3      5e             pop esi
│  ╎╎╎ ╎│   0x10008cd4      5b             pop ebx
│  ╎╎╎ ╎│   0x10008cd5      c9             leave
│  ╎╎╎ ╎│   0x10008cd6      c3             ret
│  ╎╎╎ ╎│   ; CODE XREF from fcn.10008c24 @ 0x10008c9f(x)
│ ────────> 0x10008cd7      3bf3           cmp esi, ebx
│  ╎╎╎┌───< 0x10008cd9      7432           je 0x10008d0d
│  ╎╎╎│╎│   0x10008cdb      3bfb           cmp edi, ebx
│ ┌───────< 0x10008cdd      772c           ja 0x10008d0b
│ │╎╎╎│╎│   ; CODE XREFS from fcn.10008c24 @ 0x10008d72(x), 0x10008d7a(x), 0x10008d8b(x)
│ ────────> 0x10008cdf      e84a8effff     call fcn.10001b2e
│ │╎╎╎│╎│   0x10008ce4      6a22           push 0x22                   ; '\"' ; 34
│ │╎╎╎│╎│   0x10008ce6      5e             pop esi
│ │╎╎╎│╎│   0x10008ce7      53             push ebx
│ │╎╎╎│╎│   0x10008ce8      53             push ebx
│ │╎╎╎│╎│   0x10008ce9      53             push ebx
│ │╎╎╎│╎│   0x10008cea      53             push ebx
│ │╎╎╎│╎│   0x10008ceb      53             push ebx
│ │╎╎╎│╎│   0x10008cec      8930           mov dword [eax], esi
│ │╎╎╎│╎│   0x10008cee      e8d38dffff     call fcn.10001ac6
│ │╎╎╎│╎│   0x10008cf3      83c414         add esp, 0x14
│ │╎╎╎│╎│   0x10008cf6      385dfc         cmp byte [var_4h], bl
│ │└──────< 0x10008cf9      0f8479ffffff   je 0x10008c78
│ │ ╎╎│╎│   0x10008cff      8b45f8         mov eax, dword [var_8h]
│ │ ╎╎│╎│   0x10008d02      836070fd       and dword [eax + 0x70], 0xfffffffd ; [0xfffffffd:4]=-1 ; 4294967293
│ │ ╎╎│└──< 0x10008d06      e96dffffff     jmp 0x10008c78
│ │ ╎╎│ │   ; CODE XREF from fcn.10008c24 @ 0x10008cdd(x)
│ └───────> 0x10008d0b      8806           mov byte [esi], al
│   ╎╎│ │   ; CODE XREF from fcn.10008c24 @ 0x10008cd9(x)
│   ╎╎└───> 0x10008d0d      8b4508         mov eax, dword [arg_8h]
│   ╎╎  │   0x10008d10      3bc3           cmp eax, ebx
│   ╎╎ ┌──< 0x10008d12      7406           je 0x10008d1a
│   ╎╎ ││   0x10008d14      c70001000000   mov dword [eax], 1
│   ╎╎ ││   ; CODE XREFS from fcn.10008c24 @ 0x10008d12(x), 0x10008d5b(x), 0x10008d5f(x)
│  ┌──┌└──> 0x10008d1a      385dfc         cmp byte [var_4h], bl
│  ╎└─────< 0x10008d1d      0f8425ffffff   je 0x10008c48
│  ╎ ╎╎ │   0x10008d23      8b45f8         mov eax, dword [var_8h]
│  ╎ ╎╎ │   0x10008d26      836070fd       and dword [eax + 0x70], 0xfffffffd ; [0xfffffffd:4]=-1 ; 4294967293
│  ╎ └────< 0x10008d2a      e919ffffff     jmp 0x10008c48
│  ╎  ╎ │   ; CODE XREF from fcn.10008c24 @ 0x10008c8d(x)
│  ╎  ╎ └─> 0x10008d2f      8d4d0c         lea ecx, [arg_ch]
│  ╎  ╎     0x10008d32      51             push ecx
│  ╎  ╎     0x10008d33      53             push ebx
│  ╎  ╎     0x10008d34      57             push edi
│  ╎  ╎     0x10008d35      56             push esi
│  ╎  ╎     0x10008d36      6a01           push 1                      ; 1 ; LPCWCH lpWideCharStr
│  ╎  ╎     0x10008d38      8d4d14         lea ecx, [dwFlags]
│  ╎  ╎     0x10008d3b      51             push ecx                    ; DWORD dwFlags
│  ╎  ╎     0x10008d3c      53             push ebx                    ; UINT CodePage
│  ╎  ╎     0x10008d3d      895d0c         mov dword [arg_ch], ebx
│  ╎  ╎     0x10008d40      ff7004         push dword [eax + 4]
│  ╎  ╎     0x10008d43      ff1594b00010   call dword [sym.imp.KERNEL32.dll_WideCharToMultiByte] ; 0x1000b094 ; "f\xcd" ; int WideCharToMultiByte(UINT CodePage, DWORD dwFlags, LPCWCH lpWideCharStr, int cchWideChar, LPSTR lpMultiByteStr, int cbMultiByte, LPCCH lpDefaultChar, LPBOOL lpUsedDefaultChar)
│  ╎  ╎     0x10008d49      3bc3           cmp eax, ebx
│  ╎  ╎ ┌─< 0x10008d4b      7414           je 0x10008d61
│  ╎  ╎ │   0x10008d4d      395d0c         cmp dword [arg_ch], ebx
│ ────────< 0x10008d50      0f855effffff   jne 0x10008cb4
│  ╎  ╎ │   0x10008d56      8b4d08         mov ecx, dword [arg_8h]
│  ╎  ╎ │   0x10008d59      3bcb           cmp ecx, ebx
│  └──────< 0x10008d5b      74bd           je 0x10008d1a
│     ╎ │   0x10008d5d      8901           mov dword [ecx], eax
│     └───< 0x10008d5f      ebb9           jmp 0x10008d1a
│       │   ; CODE XREF from fcn.10008c24 @ 0x10008d4b(x)
│       └─> 0x10008d61      ff1514b00010   call dword [sym.imp.KERNEL32.dll_GetLastError] ; 0x1000b014 ; DWORD GetLastError(void)
│           0x10008d67      83f87a         cmp eax, 0x7a               ; 'z' ; 122
│ ────────< 0x10008d6a      0f8544ffffff   jne 0x10008cb4
│           0x10008d70      3bf3           cmp esi, ebx
│ ────────< 0x10008d72      0f8467ffffff   je 0x10008cdf
│           0x10008d78      3bfb           cmp edi, ebx
│ ────────< 0x10008d7a      0f865fffffff   jbe 0x10008cdf
│           0x10008d80      57             push edi
│           0x10008d81      53             push ebx
│           0x10008d82      56             push esi
│           0x10008d83      e8b8b2ffff     call fcn.10004040
│           0x10008d88      83c40c         add esp, 0xc
└ ────────< 0x10008d8b      e94fffffff     jmp 0x10008cdf
=== FUNCTION 0x10008ab0 fcn.10008ab0 ===
            ; CALL XREF from fcn.10005703 @ 0x10005874(x)
┌ 372: fcn.10008ab0 (int32_t arg_8h, int32_t arg_ch);
│ `- args(sp[0x4..0x8]) vars(1:sp[0x8..0x8])
│           0x10008ab0      8bff           mov edi, edi
│           0x10008ab2      55             push ebp
│           0x10008ab3      8bec           mov ebp, esp
│           0x10008ab5      51             push ecx
│           0x10008ab6      56             push esi
│           0x10008ab7      8b750c         mov esi, dword [arg_ch]
│           0x10008aba      56             push esi
│           0x10008abb      e809c2ffff     call fcn.10004cc9
│           0x10008ac0      89450c         mov dword [arg_ch], eax
│           0x10008ac3      8b460c         mov eax, dword [esi + 0xc]
│           0x10008ac6      59             pop ecx
│           0x10008ac7      a882           test al, 0x82               ; 130
│       ┌─< 0x10008ac9      7519           jne 0x10008ae4
│       │   0x10008acb      e85e90ffff     call fcn.10001b2e
│       │   0x10008ad0      c70009000000   mov dword [eax], 9
│       │   ; CODE XREF from fcn.10008ab0 @ 0x10008af3(x)
│      ┌──> 0x10008ad6      834e0c20       or dword [esi + 0xc], 0x20  ; [0x20:4]=-1 ; 32
│      ╎│   ; CODE XREF from fcn.10008ab0 @ 0x10008b98(x)
│     ┌───> 0x10008ada      b8ffff0000     mov eax, 0xffff
│    ┌────< 0x10008adf      e93d010000     jmp 0x10008c21
│    │╎╎│   ; CODE XREF from fcn.10008ab0 @ 0x10008ac9(x)
│    │╎╎└─> 0x10008ae4      a840           test al, 0x40               ; 64
│    │╎╎┌─< 0x10008ae6      740d           je 0x10008af5
│    │╎╎│   0x10008ae8      e84190ffff     call fcn.10001b2e
│    │╎╎│   0x10008aed      c70022000000   mov dword [eax], 0x22       ; '\"'
│    │╎╎│                                                              ; [0x22:4]=-1 ; 34
│    │╎└──< 0x10008af3      ebe1           jmp 0x10008ad6
│    │╎ │   ; CODE XREF from fcn.10008ab0 @ 0x10008ae6(x)
│    │╎ └─> 0x10008af5      a801           test al, 1                  ; 1
│    │╎ ┌─< 0x10008af7      7417           je 0x10008b10
│    │╎ │   0x10008af9      83660400       and dword [esi + 4], 0
│    │╎ │   0x10008afd      a810           test al, 0x10               ; 16
│    │╎┌──< 0x10008aff      0f848d000000   je 0x10008b92
│    │╎││   0x10008b05      8b4e08         mov ecx, dword [esi + 8]
│    │╎││   0x10008b08      83e0fe         and eax, 0xfffffffe         ; 4294967294
│    │╎││   0x10008b0b      890e           mov dword [esi], ecx
│    │╎││   0x10008b0d      89460c         mov dword [esi + 0xc], eax
│    │╎││   ; CODE XREF from fcn.10008ab0 @ 0x10008af7(x)
│    │╎│└─> 0x10008b10      8b460c         mov eax, dword [esi + 0xc]
│    │╎│    0x10008b13      83660400       and dword [esi + 4], 0
│    │╎│    0x10008b17      8365fc00       and dword [var_4h], 0
│    │╎│    0x10008b1b      53             push ebx
│    │╎│    0x10008b1c      6a02           push 2                      ; 2
│    │╎│    0x10008b1e      83e0ef         and eax, 0xffffffef         ; 4294967279
│    │╎│    0x10008b21      5b             pop ebx
│    │╎│    0x10008b22      0bc3           or eax, ebx
│    │╎│    0x10008b24      89460c         mov dword [esi + 0xc], eax
│    │╎│    0x10008b27      a90c010000     test eax, 0x10c             ; 268
│    │╎│┌─< 0x10008b2c      752c           jne 0x10008b5a
│    │╎││   0x10008b2e      e8e1bfffff     call fcn.10004b14
│    │╎││   0x10008b33      83c020         add eax, 0x20               ; 32
│    │╎││   0x10008b36      3bf0           cmp esi, eax
│   ┌─────< 0x10008b38      740c           je 0x10008b46
│   ││╎││   0x10008b3a      e8d5bfffff     call fcn.10004b14
│   ││╎││   0x10008b3f      83c040         add eax, 0x40               ; 64
│   ││╎││   0x10008b42      3bf0           cmp esi, eax
│  ┌──────< 0x10008b44      750d           jne 0x10008b53
│  │││╎││   ; CODE XREF from fcn.10008ab0 @ 0x10008b38(x)
│  │└─────> 0x10008b46      ff750c         push dword [arg_ch]
│  │ │╎││   0x10008b49      e862bfffff     call fcn.10004ab0
│  │ │╎││   0x10008b4e      59             pop ecx
│  │ │╎││   0x10008b4f      85c0           test eax, eax
│  │┌─────< 0x10008b51      7507           jne 0x10008b5a
│  │││╎││   ; CODE XREF from fcn.10008ab0 @ 0x10008b44(x)
│  └──────> 0x10008b53      56             push esi
│   ││╎││   0x10008b54      e80ebfffff     call fcn.10004a67
│   ││╎││   0x10008b59      59             pop ecx
│   ││╎││   ; CODE XREFS from fcn.10008ab0 @ 0x10008b2c(x), 0x10008b51(x)
│   └───└─> 0x10008b5a      f7460c0801..   test dword [esi + 0xc], 0x108
│    │╎│    0x10008b61      57             push edi
│    │╎│┌─< 0x10008b62      0f8483000000   je 0x10008beb
│    │╎││   0x10008b68      8b4608         mov eax, dword [esi + 8]
│    │╎││   0x10008b6b      8b3e           mov edi, dword [esi]
│    │╎││   0x10008b6d      8d4802         lea ecx, [eax + 2]
│    │╎││   0x10008b70      890e           mov dword [esi], ecx
│    │╎││   0x10008b72      8b4e18         mov ecx, dword [esi + 0x18]
│    │╎││   0x10008b75      2bf8           sub edi, eax
│    │╎││   0x10008b77      2bcb           sub ecx, ebx
│    │╎││   0x10008b79      894e04         mov dword [esi + 4], ecx
│    │╎││   0x10008b7c      85ff           test edi, edi
│   ┌─────< 0x10008b7e      7e1d           jle 0x10008b9d
│   ││╎││   0x10008b80      57             push edi
│   ││╎││   0x10008b81      50             push eax
│   ││╎││   0x10008b82      ff750c         push dword [arg_ch]
│   ││╎││   0x10008b85      e801beffff     call fcn.1000498b
│   ││╎││   0x10008b8a      83c40c         add esp, 0xc
│   ││╎││   0x10008b8d      8945fc         mov dword [var_4h], eax
│  ┌──────< 0x10008b90      eb4e           jmp 0x10008be0
│  │││╎││   ; CODE XREF from fcn.10008ab0 @ 0x10008aff(x)
│  │││╎└──> 0x10008b92      83c820         or eax, 0x20                ; 32
│  │││╎ │   0x10008b95      89460c         mov dword [esi + 0xc], eax
│  │││└───< 0x10008b98      e93dffffff     jmp 0x10008ada
│  │││  │   ; CODE XREF from fcn.10008ab0 @ 0x10008b7e(x)
│  │└─────> 0x10008b9d      8b4d0c         mov ecx, dword [arg_ch]
│  │ │  │   0x10008ba0      83f9ff         cmp ecx, 0xffffffff
│  │ │ ┌──< 0x10008ba3      741b           je 0x10008bc0
│  │ │ ││   0x10008ba5      83f9fe         cmp ecx, 0xfffffffe
│  │ │┌───< 0x10008ba8      7416           je 0x10008bc0
│  │ ││││   0x10008baa      8bc1           mov eax, ecx
│  │ ││││   0x10008bac      83e01f         and eax, 0x1f               ; 31
│  │ ││││   0x10008baf      8bd1           mov edx, ecx
│  │ ││││   0x10008bb1      c1fa05         sar edx, 5
│  │ ││││   0x10008bb4      c1e006         shl eax, 6
│  │ ││││   0x10008bb7      030495c009..   add eax, dword [edx*4 + 0x100109c0] ; [0x100109c0:4]=0
│  │┌─────< 0x10008bbe      eb05           jmp 0x10008bc5
│  ││││││   ; CODE XREFS from fcn.10008ab0 @ 0x10008ba3(x), 0x10008ba8(x)
│  │││└└──> 0x10008bc0      b888e10010     mov eax, 0x1000e188
│  │││  │   ; CODE XREF from fcn.10008ab0 @ 0x10008bbe(x)
│  │└─────> 0x10008bc5      f6400420       test byte [eax + 4], 0x20
│  │ │ ┌──< 0x10008bc9      7415           je 0x10008be0
│  │ │ ││   0x10008bcb      53             push ebx
│  │ │ ││   0x10008bcc      6a00           push 0
│  │ │ ││   0x10008bce      6a00           push 0
│  │ │ ││   0x10008bd0      51             push ecx
│  │ │ ││   0x10008bd1      e869b5ffff     call fcn.1000413f
│  │ │ ││   0x10008bd6      23c2           and eax, edx
│  │ │ ││   0x10008bd8      83c410         add esp, 0x10
│  │ │ ││   0x10008bdb      83f8ff         cmp eax, 0xffffffff
│  │ │┌───< 0x10008bde      742d           je 0x10008c0d
│  │ ││││   ; CODE XREFS from fcn.10008ab0 @ 0x10008b90(x), 0x10008bc9(x)
│  └───└──> 0x10008be0      8b4608         mov eax, dword [esi + 8]
│    ││ │   0x10008be3      8b5d08         mov ebx, dword [arg_8h]
│    ││ │   0x10008be6      668918         mov word [eax], bx
│    ││┌──< 0x10008be9      eb1d           jmp 0x10008c08
│    ││││   ; CODE XREF from fcn.10008ab0 @ 0x10008b62(x)
│    │││└─> 0x10008beb      6a02           push 2                      ; 2
│    │││    0x10008bed      8d45fc         lea eax, [var_4h]
│    │││    0x10008bf0      50             push eax
│    │││    0x10008bf1      ff750c         push dword [arg_ch]
│    │││    0x10008bf4      8bfb           mov edi, ebx
│    │││    0x10008bf6      8b5d08         mov ebx, dword [arg_8h]
│    │││    0x10008bf9      66895dfc       mov word [var_4h], bx
│    │││    0x10008bfd      e889bdffff     call fcn.1000498b
│    │││    0x10008c02      83c40c         add esp, 0xc
│    │││    0x10008c05      8945fc         mov dword [var_4h], eax
│    │││    ; CODE XREF from fcn.10008ab0 @ 0x10008be9(x)
│    ││└──> 0x10008c08      397dfc         cmp dword [var_4h], edi
│    ││ ┌─< 0x10008c0b      740b           je 0x10008c18
│    ││ │   ; CODE XREF from fcn.10008ab0 @ 0x10008bde(x)
│    │└───> 0x10008c0d      834e0c20       or dword [esi + 0xc], 0x20  ; [0x20:4]=-1 ; 32
│    │  │   0x10008c11      b8ffff0000     mov eax, 0xffff
│    │ ┌──< 0x10008c16      eb07           jmp 0x10008c1f
│    │ ││   ; CODE XREF from fcn.10008ab0 @ 0x10008c0b(x)
│    │ │└─> 0x10008c18      8bc3           mov eax, ebx
│    │ │    0x10008c1a      25ffff0000     and eax, 0xffff
│    │ │    ; CODE XREF from fcn.10008ab0 @ 0x10008c16(x)
│    │ └──> 0x10008c1f      5f             pop edi
│    │      0x10008c20      5b             pop ebx
│    │      ; CODE XREF from fcn.10008ab0 @ 0x10008adf(x)
│    └────> 0x10008c21      5e             pop esi
│           0x10008c22      c9             leave
└           0x10008c23      c3             ret
=== FUNCTION 0x10005ce8 fcn.10005ce8 ===
            ; CALL XREF from fcn.10005c2e @ 0x10005cda(x)
┌ 9: fcn.10005ce8 ();
│           0x10005ce8      6a0a           push 0xa                    ; 10
│           0x10005cea      e828ffffff     call fcn.10005c17
│           0x10005cef      59             pop ecx
└           0x10005cf0      c3             ret
=== FUNCTION 0x10009020 fcn.10009020 ===
            ; CALL XREF from fcn.10005d54 @ 0x10006030(x)
┌ 418: fcn.10009020 (int32_t arg_8h, int32_t arg_ch, int32_t arg_10h);
│ `- args(sp[0x4..0xc])
│           0x10009020      55             push ebp
│           0x10009021      8bec           mov ebp, esp
│           0x10009023      57             push edi
│           0x10009024      56             push esi
│           0x10009025      8b750c         mov esi, dword [arg_ch]
│           0x10009028      8b4d10         mov ecx, dword [arg_10h]
│           0x1000902b      8b7d08         mov edi, dword [arg_8h]
│           0x1000902e      8bc1           mov eax, ecx
│           0x10009030      8bd1           mov edx, ecx
│           0x10009032      03c6           add eax, esi
│           0x10009034      3bfe           cmp edi, esi
│       ┌─< 0x10009036      7608           jbe 0x10009040
│       │   0x10009038      3bf8           cmp edi, eax
│      ┌──< 0x1000903a      0f82a4010000   jb 0x100091e4
│      ││   ; CODE XREF from fcn.10009020 @ 0x10009036(x)
│      │└─> 0x10009040      81f900010000   cmp ecx, 0x100              ; 256
│      │┌─< 0x10009046      721f           jb 0x10009067
│      ││   0x10009048      833d68f900..   cmp dword [0x1000f968], 0   ; [0x1000f968:4]=0
│     ┌───< 0x1000904f      7416           je 0x10009067
│     │││   0x10009051      57             push edi
│     │││   0x10009052      56             push esi
│     │││   0x10009053      83e70f         and edi, 0xf                ; 15
│     │││   0x10009056      83e60f         and esi, 0xf                ; 15
│     │││   0x10009059      3bfe           cmp edi, esi
│     │││   0x1000905b      5e             pop esi
│     │││   0x1000905c      5f             pop edi
│    ┌────< 0x1000905d      7508           jne 0x10009067
│    ││││   0x1000905f      5e             pop esi
│    ││││   0x10009060      5f             pop edi
│    ││││   0x10009061      5d             pop ebp
│   ┌─────< 0x10009062      e913070000     jmp fcn.1000977a
│   │││││   ; CODE XREFS from fcn.10009020 @ 0x10009046(x), 0x1000904f(x), 0x1000905d(x)
│   │└└─└─> 0x10009067      f7c703000000   test edi, 3                 ; 3
│   │  │┌─< 0x1000906d      7515           jne 0x10009084
│   │  ││   0x1000906f      c1e902         shr ecx, 2
│   │  ││   0x10009072      83e203         and edx, 3
│   │  ││   0x10009075      83f908         cmp ecx, 8                  ; 8
│   │ ┌───< 0x10009078      722a           jb switch.0x100090a4
│   │ │││   ;-- default:                                               ; from 0x100090a4
│   │ │││   ; CODE XREF from fcn.10009020 @ 0x100090a4(x)
│   │ │││   0x1000907a      f3a5           rep movsd dword es:[edi], dword [esi]
│   │ │││   ;-- switch:
│   │ │││   0x1000907c      ff24959491..   jmp dword [edx*4 + 0x10009194] ; switch table (4 cases) at 0x10009194
..
│   │ │││   ; CODE XREF from fcn.10009020 @ 0x1000906d(x)
│   │ ││└─> 0x10009084      8bc7           mov eax, edi
│   │ ││    0x10009086      ba03000000     mov edx, 3
│   │ ││    0x1000908b      83e904         sub ecx, 4
│   │ ││┌─< 0x1000908e      720c           jb 0x1000909c
│   │ │││   0x10009090      83e003         and eax, 3
│   │ │││   0x10009093      03c8           add ecx, eax
│   │ │││   0x10009095      ff2485a890..   jmp dword [eax*4 + 0x100090a8]
│   │ │││   ; CODE XREF from fcn.10009020 @ 0x1000908e(x)
│   │ ││└─> 0x1000909c      ff248da491..   jmp dword [ecx*4 + case.0x1000907c.0] ; 0x100091a4
..
│   │ ││    ;-- switch:
│   │ ││    
│   │ ││    ;-- default:                                               ; from 0x1000907c
│   │ ││    ; CODE XREFS from fcn.10009020 @ 0x10009078(x), 0x1000907c(x)
│   │ ││    ; CODE XREFS from switch.0x100090a4 @ +0x32(x), +0x58(x), +0x76(x)
│  ┌─┌└─┌─> 0x100090a4      ff248d2891..   jmp dword [ecx*4 + 0x10009128] ; switch table (8 cases) at 0x10009128
..
    │  │    ; CODE XREF from fcn.10009020 @ 0x100090a4(x)
│   │  │    ;-- case 7:                                                ; from 0x100090a4
│   │  │    ; CODE XREF from fcn.10009020 @ 0x100090a4(x)
│   │  │    0x10009148      8b448ee4       mov eax, dword [esi + ecx*4 - 0x1c]
│   │  │    0x1000914c      89448fe4       mov dword [edi + ecx*4 - 0x1c], eax
│   │  │    ;-- case 6:                                                ; from 0x100090a4
│   │  │    ; CODE XREF from fcn.10009020 @ 0x100090a4(x)
│   │  │    0x10009150      8b448ee8       mov eax, dword [esi + ecx*4 - 0x18]
│   │  │    0x10009154      89448fe8       mov dword [edi + ecx*4 - 0x18], eax
│   │  │    ;-- case 5:                                                ; from 0x100090a4
│   │  │    ; CODE XREF from fcn.10009020 @ 0x100090a4(x)
│   │  │    0x10009158      8b448eec       mov eax, dword [esi + ecx*4 - 0x14]
│   │  │    0x1000915c      89448fec       mov dword [edi + ecx*4 - 0x14], eax
│   │  │    ;-- case 4:                                                ; from 0x100090a4
│   │  │    ; CODE XREF from fcn.10009020 @ 0x100090a4(x)
│   │  │    0x10009160      8b448ef0       mov eax, dword [esi + ecx*4 - 0x10]
│   │  │    0x10009164      89448ff0       mov dword [edi + ecx*4 - 0x10], eax
│   │  │    ;-- case 3:                                                ; from 0x100090a4
│   │  │    ; CODE XREF from fcn.10009020 @ 0x100090a4(x)
│   │  │    0x10009168      8b448ef4       mov eax, dword [esi + ecx*4 - 0xc]
│   │  │    0x1000916c      89448ff4       mov dword [edi + ecx*4 - 0xc], eax
│   │  │    ;-- case 2:                                                ; from 0x100090a4
│   │  │    ; CODE XREF from fcn.10009020 @ 0x100090a4(x)
│   │  │    0x10009170      8b448ef8       mov eax, dword [esi + ecx*4 - 8]
│   │  │    0x10009174      89448ff8       mov dword [edi + ecx*4 - 8], eax
│   │  │    ;-- case 1:                                                ; from 0x100090a4
│   │  │    ; CODE XREF from fcn.10009020 @ 0x100090a4(x)
│   │  │    0x10009178      8b448efc       mov eax, dword [esi + ecx*4 - 4]
│   │  │    0x1000917c      89448ffc       mov dword [edi + ecx*4 - 4], eax
│   │  │    0x10009180      8d048d0000..   lea eax, [ecx*4]
│   │  │    0x10009187      03f0           add esi, eax
│   │  │    0x10009189      03f8           add edi, eax
│   │  │    ;-- case 0:                                                ; from 0x100090a4
│   │  │    ; CODE XREF from fcn.10009020 @ 0x100090a4(x)
│   │  │    0x1000918b      ff24959491..   jmp dword [edx*4 + 0x10009194]
..
    │  │    ; CODE XREF from fcn.10009020 @ 0x1000907c(x)
    │  │    ; CODE XREFS from switch.0x100090a4 @ +0x36(x), +0x5c(x), +0x7a(x)
    │  │    ; CODE XREF from fcn.10009020 @ 0x1000918b(x)
│   │  │    ;-- case 0:                                                ; from 0x1000907c
│   │  │    ; CODE XREFS from fcn.10009020 @ 0x1000907c(x), 0x1000909c(x)
│   │  │    0x100091a4      8b4508         mov eax, dword [arg_8h]
│   │  │    0x100091a7      5e             pop esi
│   │  │    0x100091a8      5f             pop edi
│   │  │    0x100091a9      c9             leave
│   │  │    0x100091aa      c3             ret
..
│   │  │    ;-- case 1:                                                ; from 0x1000907c
│   │  │    ; CODE XREF from fcn.10009020 @ 0x1000907c(x)
│   │  │    0x100091ac      8a06           mov al, byte [esi]
│   │  │    0x100091ae      8807           mov byte [edi], al
│   │  │    0x100091b0      8b4508         mov eax, dword [arg_8h]
│   │  │    0x100091b3      5e             pop esi
│   │  │    0x100091b4      5f             pop edi
│   │  │    0x100091b5      c9             leave
│   │  │    0x100091b6      c3             ret
..
│   │  │    ;-- case 2:                                                ; from 0x1000907c
│   │  │    ; CODE XREF from fcn.10009020 @ 0x1000907c(x)
│   │  │    0x100091b8      8a06           mov al, byte [esi]
│   │  │    0x100091ba      8807           mov byte [edi], al
│   │  │    0x100091bc      8a4601         mov al, byte [esi + 1]
│   │  │    0x100091bf      884701         mov byte [edi + 1], al
│   │  │    0x100091c2      8b4508         mov eax, dword [arg_8h]
│   │  │    0x100091c5      5e             pop esi
│   │  │    0x100091c6      5f             pop edi
│   │  │    0x100091c7      c9             leave
│   │  │    0x100091c8      c3             ret
..
│   │  │    ;-- case 3:                                                ; from 0x1000907c
│   │  │    ; CODE XREF from fcn.10009020 @ 0x1000907c(x)
│   │  │    0x100091cc      8a06           mov al, byte [esi]
│   │  │    0x100091ce      8807           mov byte [edi], al
│   │  │    0x100091d0      8a4601         mov al, byte [esi + 1]
│   │  │    0x100091d3      884701         mov byte [edi + 1], al
│   │  │    0x100091d6      8a4602         mov al, byte [esi + 2]
│   │  │    0x100091d9      884702         mov byte [edi + 2], al
│   │  │    0x100091dc      8b4508         mov eax, dword [arg_8h]
│   │  │    0x100091df      5e             pop esi
│   │  │    0x100091e0      5f             pop edi
│   │  │    0x100091e1      c9             leave
│   │  │    0x100091e2      c3             ret
..
│   │  │    ; CODE XREF from fcn.10009020 @ 0x1000903a(x)
│   │  └──> 0x100091e4      8d7431fc       lea esi, [ecx + esi - 4]
│   │       0x100091e8      8d7c39fc       lea edi, [ecx + edi - 4]
│   │       0x100091ec      f7c703000000   test edi, 3                 ; 3
│   │   ┌─< 0x100091f2      7524           jne 0x10009218
│   │   │   0x100091f4      c1e902         shr ecx, 2
│   │   │   0x100091f7      83e203         and edx, 3
│   │   │   0x100091fa      83f908         cmp ecx, 8                  ; 8
│   │  ┌──< 0x100091fd      720d           jb case.default.0x10009203
│   │  ││   ;-- default:                                               ; from 0x1000920e
│   │  ││   ; CODE XREF from fcn.10009020 @ 0x1000920e(x)
│   │  ││   0x100091ff      fd             std
│   │  ││   0x10009200      f3a5           rep movsd dword es:[edi], dword [esi]
│   │  ││   0x10009202      fc             cld
│   │  ││   ;-- switch:
│   │  ││   0x10009203      ff24953093..   jmp dword [edx*4 + 0x10009330] ; switch table (4 cases) at 0x10009330
..
│   │  ││   ;-- default:                                               ; from 0x10009203
│   │  ││   ; CODE XREFS from fcn.10009020 @ 0x100091fd(x), 0x10009203(x)
│   │  ││   ; CODE XREFS from switch.0x10009230 @ +0x28(x), +0x52(x), +0x80(x)
│  ┌─┌┌└──> 0x1000920c      f7d9           neg ecx
│  ╎│╎╎ │   ;-- switch:
│  ╎│╎╎ │   0x1000920e      ff248de092..   jmp dword [ecx*4 + 0x100092e0] ; switch table (1 cases) at 0x100092e0
..
│  ╎│╎╎ │   ; CODE XREF from fcn.10009020 @ 0x100091f2(x)
│  ╎│╎╎ └─> 0x10009218      8bc7           mov eax, edi
│  ╎│╎╎     0x1000921a      ba03000000     mov edx, 3
│  ╎│╎╎     0x1000921f      83f904         cmp ecx, 4                  ; 4
│  ╎│╎╎ ┌─< 0x10009222      720c           jb switch.0x10009230
│  ╎│╎╎ │   ;-- default:                                               ; from 0x10009230
│  ╎│╎╎ │   ; CODE XREF from fcn.10009020 @ 0x10009230(x)
│  ╎│╎╎ │   0x10009224      83e003         and eax, 3
│  ╎│╎╎ │   0x10009227      2bc8           sub ecx, eax
│  ╎│╎╎ │   0x10009229      ff24853492..   jmp dword [eax*4 + 0x10009234]
│  ╎│╎╎ │   ;-- switch:
│  ╎│╎╎ │   ; CODE XREF from fcn.10009020 @ 0x10009222(x)
│  ╎│╎╎ └─> 0x10009230      ff248d3093..   jmp dword [ecx*4 + 0x10009330] ; switch table (4 cases) at 0x10009330
..
    │       ; CODE XREF from fcn.10009020 @ 0x1000920e(x)
│   │       ;-- case 0:                                                ; from 0x1000920e
│   │       ; CODE XREF from fcn.10009020 @ 0x1000920e(x)
│   │       0x10009327      ff24953093..   jmp dword [edx*4 + 0x10009330]
..
    │       ; XREFS: CODE 0x10009203  CODE 0x10009230  CODE 0x1000925e  
    │       ; XREFS: CODE 0x10009288  CODE 0x100092ba  CODE 0x10009327  
│   │       ;-- case 0:                                                ; from 0x10009203
│   │       ; CODE XREFS from fcn.10009020 @ 0x10009203(x), 0x10009230(x)
│   │       0x10009340      8b4508         mov eax, dword [arg_8h]
│   │       0x10009343      5e             pop esi
│   │       0x10009344      5f             pop edi
│   │       0x10009345      c9             leave
│   │       0x10009346      c3             ret
..
│   │       ;-- case 1:                                                ; from 0x10009203
│   │       ; CODE XREFS from fcn.10009020 @ 0x10009203(x), 0x10009230(x)
│   │       0x10009348      8a4603         mov al, byte [esi + 3]
│   │       0x1000934b      884703         mov byte [edi + 3], al
│   │       0x1000934e      8b4508         mov eax, dword [arg_8h]
│   │       0x10009351      5e             pop esi
│   │       0x10009352      5f             pop edi
│   │       0x10009353      c9             leave
│   │       0x10009354      c3             ret
..
│   │       ;-- case 2:                                                ; from 0x10009203
│   │       ; CODE XREFS from fcn.10009020 @ 0x10009203(x), 0x10009230(x)
│   │       0x10009358      8a4603         mov al, byte [esi + 3]
│   │       0x1000935b      884703         mov byte [edi + 3], al
│   │       0x1000935e      8a4602         mov al, byte [esi + 2]
│   │       0x10009361      884702         mov byte [edi + 2], al
│   │       0x10009364      8b4508         mov eax, dword [arg_8h]
│   │       0x10009367      5e             pop esi
│   │       0x10009368      5f             pop edi
│   │       0x10009369      c9             leave
│   │       0x1000936a      c3             ret
..
│   │       ;-- case 3:                                                ; from 0x10009203
│   │       ; CODE XREFS from fcn.10009020 @ 0x10009203(x), 0x10009230(x)
│   │       0x1000936c      8a4603         mov al, byte [esi + 3]
│   │       0x1000936f      884703         mov byte [edi + 3], al
│   │       0x10009372      8a4602         mov al, byte [esi + 2]
│   │       0x10009375      884702         mov byte [edi + 2], al
│   │       0x10009378      8a4601         mov al, byte [esi + 1]
│   │       0x1000937b      884701         mov byte [edi + 1], al
│   │       0x1000937e      8b4508         mov eax, dword [arg_8h]
│   │       0x10009381      5e             pop esi
│   │       0x10009382      5f             pop edi
│   │       0x10009383      c9             leave
└   │       0x10009384      c3             ret
=== FUNCTION 0x1000606a fcn.1000606a ===
            ; CALL XREF from fcn.10006503 @ 0x100065c5(x)
┌ 176: fcn.1000606a ();
│           0x1000606a      a17cf90010     mov eax, dword [0x1000f97c] ; [0x1000f97c:4]=0
│           0x1000606f      56             push esi
│           0x10006070      8b356cf90010   mov esi, dword [0x1000f96c] ; [0x1000f96c:4]=0
│           0x10006076      57             push edi
│           0x10006077      33ff           xor edi, edi
│           0x10006079      3bf0           cmp esi, eax
│       ┌─< 0x1000607b      7534           jne 0x100060b1
│       │   0x1000607d      83c010         add eax, 0x10               ; 16
│       │   0x10006080      6bc014         imul eax, eax, 0x14         ; 20
│       │   0x10006083      50             push eax                    ; SIZE_T dwBytes
│       │   0x10006084      ff3570f90010   push dword [0x1000f970]     ; LPVOID lpMem
│       │   0x1000608a      57             push edi                    ; DWORD dwFlags
│       │   0x1000608b      ff3594f30010   push dword [0x1000f394]     ; HANDLE hHeap
│       │   0x10006091      ff15e8b00010   call dword [sym.imp.KERNEL32.dll_HeapReAlloc] ; 0x1000b0e8 ; LPVOID HeapReAlloc(HANDLE hHeap, DWORD dwFlags, LPVOID lpMem, SIZE_T dwBytes)
│       │   0x10006097      3bc7           cmp eax, edi
│      ┌──< 0x10006099      7504           jne 0x1000609f
│      ││   ; CODE XREFS from fcn.1000606a @ 0x100060d2(x), 0x100060fe(x)
│    ┌┌───> 0x1000609b      33c0           xor eax, eax
│   ┌─────< 0x1000609d      eb78           jmp 0x10006117
│   │╎╎││   ; CODE XREF from fcn.1000606a @ 0x10006099(x)
│   │╎╎└──> 0x1000609f      83057cf900..   add dword [0x1000f97c], 0x10 ; [0x1000f97c:4]=0
│   │╎╎ │   0x100060a6      8b356cf90010   mov esi, dword [0x1000f96c] ; [0x1000f96c:4]=0
│   │╎╎ │   0x100060ac      a370f90010     mov dword [0x1000f970], eax ; [0x1000f970:4]=0
│   │╎╎ │   ; CODE XREF from fcn.1000606a @ 0x1000607b(x)
│   │╎╎ └─> 0x100060b1      6bf614         imul esi, esi, 0x14         ; 20
│   │╎╎     0x100060b4      033570f90010   add esi, dword [0x1000f970] ; [0x1000f970:4]=0
│   │╎╎     0x100060ba      68c4410000     push 0x41c4                 ; SIZE_T dwBytes
│   │╎╎     0x100060bf      6a08           push 8                      ; 8 ; DWORD dwFlags
│   │╎╎     0x100060c1      ff3594f30010   push dword [0x1000f394]     ; HANDLE hHeap
│   │╎╎     0x100060c7      ff15e0b00010   call dword [sym.imp.KERNEL32.dll_HeapAlloc] ; 0x1000b0e0 ; LPVOID HeapAlloc(HANDLE hHeap, DWORD dwFlags, SIZE_T dwBytes)
│   │╎╎     0x100060cd      894610         mov dword [esi + 0x10], eax
│   │╎╎     0x100060d0      3bc7           cmp eax, edi
│   │└────< 0x100060d2      74c7           je 0x1000609b
│   │ ╎     0x100060d4      6a04           push 4                      ; 4 ; DWORD flProtect
│   │ ╎     0x100060d6      6800200000     push 0x2000                 ; DWORD flAllocationType
│   │ ╎     0x100060db      6800001000     push 0x100000               ; SIZE_T dwSize
│   │ ╎     0x100060e0      57             push edi                    ; LPVOID lpAddress
│   │ ╎     0x100060e1      ff15e4b00010   call dword [sym.imp.KERNEL32.dll_VirtualAlloc] ; 0x1000b0e4 ; LPVOID VirtualAlloc(LPVOID lpAddress, SIZE_T dwSize, DWORD flAllocationType, DWORD flProtect)
│   │ ╎     0x100060e7      89460c         mov dword [esi + 0xc], eax
│   │ ╎     0x100060ea      3bc7           cmp eax, edi
│   │ ╎ ┌─< 0x100060ec      7512           jne 0x10006100
│   │ ╎ │   0x100060ee      ff7610         push dword [esi + 0x10]
│   │ ╎ │   0x100060f1      57             push edi                    ; DWORD dwFlags
│   │ ╎ │   0x100060f2      ff3594f30010   push dword [0x1000f394]     ; HANDLE hHeap
│   │ ╎ │   0x100060f8      ff1564b00010   call dword [sym.imp.KERNEL32.dll_HeapFree] ; 0x1000b064 ; BOOL HeapFree(HANDLE hHeap, DWORD dwFlags, LPVOID lpMem)
│   │ └───< 0x100060fe      eb9b           jmp 0x1000609b
│   │   │   ; CODE XREF from fcn.1000606a @ 0x100060ec(x)
│   │   └─> 0x10006100      834e08ff       or dword [esi + 8], 0xffffffff ; [0xffffffff:4]=-1 ; -1
│   │       0x10006104      893e           mov dword [esi], edi
│   │       0x10006106      897e04         mov dword [esi + 4], edi
│   │       0x10006109      ff056cf90010   inc dword [0x1000f96c]      ; [0x1000f96c:4]=0
│   │       0x1000610f      8b4610         mov eax, dword [esi + 0x10]
│   │       0x10006112      8308ff         or dword [eax], 0xffffffff  ; [0xffffffff:4]=-1 ; -1
│   │       0x10006115      8bc6           mov eax, esi
│   │       ; CODE XREF from fcn.1000606a @ 0x1000609d(x)
│   └─────> 0x10006117      5f             pop edi
│           0x10006118      5e             pop esi
└           0x10006119      c3             ret
=== FUNCTION 0x1000611a fcn.1000611a ===
            ; CALL XREF from fcn.10006503 @ 0x100065db(x)
┌ 264: fcn.1000611a (int32_t arg_8h);
│ `- args(sp[0x4..0x4]) vars(2:sp[0x8..0xc])
│           0x1000611a      8bff           mov edi, edi
│           0x1000611c      55             push ebp
│           0x1000611d      8bec           mov ebp, esp
│           0x1000611f      51             push ecx
│           0x10006120      51             push ecx
│           0x10006121      8b4d08         mov ecx, dword [arg_8h]
│           0x10006124      8b4108         mov eax, dword [ecx + 8]
│           0x10006127      53             push ebx
│           0x10006128      56             push esi
│           0x10006129      8b7110         mov esi, dword [ecx + 0x10]
│           0x1000612c      57             push edi
│           0x1000612d      33db           xor ebx, ebx
│       ┌─< 0x1000612f      eb03           jmp 0x10006134
│       │   ; CODE XREF from fcn.1000611a @ 0x10006136(x)
│      ┌──> 0x10006131      03c0           add eax, eax
│      ╎│   0x10006133      43             inc ebx
│      ╎│   ; CODE XREF from fcn.1000611a @ 0x1000612f(x)
│      ╎└─> 0x10006134      85c0           test eax, eax
│      └──< 0x10006136      7df9           jge 0x10006131
│           0x10006138      8bc3           mov eax, ebx
│           0x1000613a      69c004020000   imul eax, eax, 0x204        ; 516
│           0x10006140      8d84304401..   lea eax, [eax + esi + 0x144]
│           0x10006147      6a3f           push 0x3f                   ; '?' ; 63
│           0x10006149      8945f8         mov dword [var_8h], eax
│           0x1000614c      5a             pop edx
│           ; CODE XREF from fcn.1000611a @ 0x10006157(x)
│       ┌─> 0x1000614d      894008         mov dword [eax + 8], eax
│       ╎   0x10006150      894004         mov dword [eax + 4], eax
│       ╎   0x10006153      83c008         add eax, 8
│       ╎   0x10006156      4a             dec edx
│       └─< 0x10006157      75f4           jne 0x1000614d
│           0x10006159      6a04           push 4                      ; 4 ; DWORD flProtect
│           0x1000615b      8bfb           mov edi, ebx
│           0x1000615d      6800100000     push 0x1000                 ; DWORD flAllocationType
│           0x10006162      c1e70f         shl edi, 0xf
│           0x10006165      03790c         add edi, dword [ecx + 0xc]
│           0x10006168      6800800000     push 0x8000                 ; SIZE_T dwSize
│           0x1000616d      57             push edi                    ; LPVOID lpAddress
│           0x1000616e      ff15e4b00010   call dword [sym.imp.KERNEL32.dll_VirtualAlloc] ; 0x1000b0e4 ; LPVOID VirtualAlloc(LPVOID lpAddress, SIZE_T dwSize, DWORD flAllocationType, DWORD flProtect)
│           0x10006174      85c0           test eax, eax
│       ┌─< 0x10006176      7508           jne 0x10006180
│       │   0x10006178      83c8ff         or eax, 0xffffffff          ; -1
│      ┌──< 0x1000617b      e99d000000     jmp 0x1000621d
│      ││   ; CODE XREF from fcn.1000611a @ 0x10006176(x)
│      │└─> 0x10006180      8d9700700000   lea edx, [edi + 0x7000]
│      │    0x10006186      8955fc         mov dword [var_4h], edx
│      │    0x10006189      3bfa           cmp edi, edx
│      │┌─< 0x1000618b      7743           ja 0x100061d0
│      ││   0x1000618d      8bca           mov ecx, edx
│      ││   0x1000618f      2bcf           sub ecx, edi
│      ││   0x10006191      c1e90c         shr ecx, 0xc
│      ││   0x10006194      8d4710         lea eax, [edi + 0x10]
│      ││   0x10006197      41             inc ecx
│      ││   ; CODE XREF from fcn.1000611a @ 0x100061cb(x)
│     ┌───> 0x10006198      8348f8ff       or dword [eax - 8], 0xffffffff ; [0xffffffff:4]=-1 ; -1
│     ╎││   0x1000619c      8388ec0f00..   or dword [eax + 0xfec], 0xffffffff ; [0xffffffff:4]=-1 ; -1
│     ╎││   0x100061a3      8d90fc0f0000   lea edx, [eax + 0xffc]
│     ╎││   0x100061a9      8910           mov dword [eax], edx
│     ╎││   0x100061ab      8d90fcefffff   lea edx, [eax - 0x1004]
│     ╎││   0x100061b1      c740fcf00f..   mov dword [eax - 4], 0xff0  ; [0xff0:4]=-1 ; 4080
│     ╎││   0x100061b8      895004         mov dword [eax + 4], edx
│     ╎││   0x100061bb      c780e80f00..   mov dword [eax + 0xfe8], 0xff0 ; [0xff0:4]=-1 ; 4080
│     ╎││   0x100061c5      0500100000     add eax, 0x1000
│     ╎││   0x100061ca      49             dec ecx
│     └───< 0x100061cb      75cb           jne 0x10006198
│      ││   0x100061cd      8b55fc         mov edx, dword [var_4h]
│      ││   ; CODE XREF from fcn.1000611a @ 0x1000618b(x)
│      │└─> 0x100061d0      8b45f8         mov eax, dword [var_8h]
│      │    0x100061d3      05f8010000     add eax, 0x1f8              ; 504
│      │    0x100061d8      8d4f0c         lea ecx, [edi + 0xc]
│      │    0x100061db      894804         mov dword [eax + 4], ecx
│      │    0x100061de      894108         mov dword [ecx + 8], eax
│      │    0x100061e1      8d4a0c         lea ecx, [edx + 0xc]
│      │    0x100061e4      894808         mov dword [eax + 8], ecx
│      │    0x100061e7      894104         mov dword [ecx + 4], eax
│      │    0x100061ea      83649e4400     and dword [esi + ebx*4 + 0x44], 0
│      │    0x100061ef      33ff           xor edi, edi
│      │    0x100061f1      47             inc edi
│      │    0x100061f2      89bc9ec400..   mov dword [esi + ebx*4 + 0xc4], edi
│      │    0x100061f9      8a4643         mov al, byte [esi + 0x43]
│      │    0x100061fc      8ac8           mov cl, al
│      │    0x100061fe      fec1           inc cl
│      │    0x10006200      84c0           test al, al
│      │    0x10006202      8b4508         mov eax, dword [arg_8h]
│      │    0x10006205      884e43         mov byte [esi + 0x43], cl
│      │┌─< 0x10006208      7503           jne 0x1000620d
│      ││   0x1000620a      097804         or dword [eax + 4], edi
│      ││   ; CODE XREF from fcn.1000611a @ 0x10006208(x)
│      │└─> 0x1000620d      ba00000080     mov edx, 0x80000000
│      │    0x10006212      8bcb           mov ecx, ebx
│      │    0x10006214      d3ea           shr edx, cl
│      │    0x10006216      f7d2           not edx
│      │    0x10006218      215008         and dword [eax + 8], edx
│      │    0x1000621b      8bc3           mov eax, ebx
│      │    ; CODE XREF from fcn.1000611a @ 0x1000617b(x)
│      └──> 0x1000621d      5f             pop edi
│           0x1000621e      5e             pop esi
│           0x1000621f      5b             pop ebx
│           0x10006220      c9             leave
└           0x10006221      c3             ret
=== FUNCTION 0x10006503 fcn.10006503 ===
            ; CALL XREF from fcn.100067e8 @ 0x10006810(x)
            ; CALL XREF from fcn.10006901 @ 0x10006989(x)
            ; CALL XREF from fcn.10006a1f @ 0x10006aa8(x)
┌ 741: fcn.10006503 (int32_t arg_8h, uint32_t arg_bh);
│ `- args(sp[0x4..0x7]) vars(5:sp[0x8..0x18])
│           0x10006503      8bff           mov edi, edi
│           0x10006505      55             push ebp
│           0x10006506      8bec           mov ebp, esp
│           0x10006508      83ec14         sub esp, 0x14
│           0x1000650b      a16cf90010     mov eax, dword [0x1000f96c] ; [0x1000f96c:4]=0
│           0x10006510      8b4d08         mov ecx, dword [arg_8h]
│           0x10006513      6bc014         imul eax, eax, 0x14         ; 20
│           0x10006516      030570f90010   add eax, dword [0x1000f970] ; [0x1000f970:4]=0
│           0x1000651c      83c117         add ecx, 0x17               ; 23
│           0x1000651f      83e1f0         and ecx, 0xfffffff0         ; 4294967280
│           0x10006522      894df0         mov dword [var_10h], ecx
│           0x10006525      c1f904         sar ecx, 4
│           0x10006528      53             push ebx
│           0x10006529      49             dec ecx
│           0x1000652a      83f920         cmp ecx, 0x20               ; 32
│           0x1000652d      56             push esi
│           0x1000652e      57             push edi
│       ┌─< 0x1000652f      7d0b           jge 0x1000653c
│       │   0x10006531      83ceff         or esi, 0xffffffff          ; -1
│       │   0x10006534      d3ee           shr esi, cl
│       │   0x10006536      834df8ff       or dword [var_8h], 0xffffffff ; [0xffffffff:4]=-1 ; -1
│      ┌──< 0x1000653a      eb0d           jmp 0x10006549
│      ││   ; CODE XREF from fcn.10006503 @ 0x1000652f(x)
│      │└─> 0x1000653c      83c1e0         add ecx, 0xffffffe0
│      │    0x1000653f      83caff         or edx, 0xffffffff          ; -1
│      │    0x10006542      33f6           xor esi, esi
│      │    0x10006544      d3ea           shr edx, cl
│      │    0x10006546      8955f8         mov dword [var_8h], edx
│      │    ; CODE XREF from fcn.10006503 @ 0x1000653a(x)
│      └──> 0x10006549      8b0d78f90010   mov ecx, dword [0x1000f978] ; [0x1000f978:4]=0
│           0x1000654f      8bd9           mov ebx, ecx
│       ┌─< 0x10006551      eb11           jmp 0x10006564
│       │   ; CODE XREF from fcn.10006503 @ 0x10006569(x)
│      ┌──> 0x10006553      8b5304         mov edx, dword [ebx + 4]
│      ╎│   0x10006556      8b3b           mov edi, dword [ebx]
│      ╎│   0x10006558      2355f8         and edx, dword [var_8h]
│      ╎│   0x1000655b      23fe           and edi, esi
│      ╎│   0x1000655d      0bd7           or edx, edi
│     ┌───< 0x1000655f      750a           jne 0x1000656b
│     │╎│   0x10006561      83c314         add ebx, 0x14               ; 20
│     │╎│   ; CODE XREF from fcn.10006503 @ 0x10006551(x)
│     │╎└─> 0x10006564      895d08         mov dword [arg_8h], ebx
│     │╎    0x10006567      3bd8           cmp ebx, eax
│     │└──< 0x10006569      72e8           jb 0x10006553
│     │     ; CODE XREF from fcn.10006503 @ 0x1000655f(x)
│     └───> 0x1000656b      3bd8           cmp ebx, eax
│       ┌─< 0x1000656d      757f           jne 0x100065ee
│       │   0x1000656f      8b1d70f90010   mov ebx, dword [0x1000f970] ; [0x1000f970:4]=0
│      ┌──< 0x10006575      eb11           jmp 0x10006588
│      ││   ; CODE XREF from fcn.10006503 @ 0x1000658d(x)
│     ┌───> 0x10006577      8b5304         mov edx, dword [ebx + 4]
│     ╎││   0x1000657a      8b3b           mov edi, dword [ebx]
│     ╎││   0x1000657c      2355f8         and edx, dword [var_8h]
│     ╎││   0x1000657f      23fe           and edi, esi
│     ╎││   0x10006581      0bd7           or edx, edi
│    ┌────< 0x10006583      750a           jne 0x1000658f
│    │╎││   0x10006585      83c314         add ebx, 0x14               ; 20
│    │╎││   ; CODE XREF from fcn.10006503 @ 0x10006575(x)
│    │╎└──> 0x10006588      895d08         mov dword [arg_8h], ebx
│    │╎ │   0x1000658b      3bd9           cmp ebx, ecx
│    │└───< 0x1000658d      72e8           jb 0x10006577
│    │  │   ; CODE XREF from fcn.10006503 @ 0x10006583(x)
│    └────> 0x1000658f      3bd9           cmp ebx, ecx
│      ┌──< 0x10006591      755b           jne 0x100065ee
│     ┌───< 0x10006593      eb0c           jmp 0x100065a1
│     │││   ; CODE XREF from fcn.10006503 @ 0x100065a3(x)
│    ┌────> 0x10006595      837b0800       cmp dword [ebx + 8], 0
│   ┌─────< 0x10006599      750a           jne 0x100065a5
│   │╎│││   0x1000659b      83c314         add ebx, 0x14               ; 20
│   │╎│││   0x1000659e      895d08         mov dword [arg_8h], ebx
│   │╎│││   ; CODE XREF from fcn.10006503 @ 0x10006593(x)
│   │╎└───> 0x100065a1      3bd8           cmp ebx, eax
│   │└────< 0x100065a3      72f0           jb 0x10006595
│   │  ││   ; CODE XREF from fcn.10006503 @ 0x10006599(x)
│   └─────> 0x100065a5      3bd8           cmp ebx, eax
│     ┌───< 0x100065a7      7531           jne 0x100065da
│     │││   0x100065a9      8b1d70f90010   mov ebx, dword [0x1000f970] ; [0x1000f970:4]=0
│    ┌────< 0x100065af      eb09           jmp 0x100065ba
│    ││││   ; CODE XREF from fcn.10006503 @ 0x100065bf(x)
│   ┌─────> 0x100065b1      837b0800       cmp dword [ebx + 8], 0
│  ┌──────< 0x100065b5      750a           jne 0x100065c1
│  │╎││││   0x100065b7      83c314         add ebx, 0x14               ; 20
│  │╎││││   ; CODE XREF from fcn.10006503 @ 0x100065af(x)
│  │╎└────> 0x100065ba      895d08         mov dword [arg_8h], ebx
│  │╎ │││   0x100065bd      3bd9           cmp ebx, ecx
│  │└─────< 0x100065bf      72f0           jb 0x100065b1
│  │  │││   ; CODE XREF from fcn.10006503 @ 0x100065b5(x)
│  └──────> 0x100065c1      3bd9           cmp ebx, ecx
│    ┌────< 0x100065c3      7515           jne 0x100065da
│    ││││   0x100065c5      e8a0faffff     call fcn.1000606a
│    ││││   0x100065ca      8bd8           mov ebx, eax
│    ││││   0x100065cc      895d08         mov dword [arg_8h], ebx
│    ││││   0x100065cf      85db           test ebx, ebx
│   ┌─────< 0x100065d1      7507           jne 0x100065da
│   │││││   ; CODE XREF from fcn.10006503 @ 0x100065ec(x)
│  ┌──────> 0x100065d3      33c0           xor eax, eax
│ ┌───────< 0x100065d5      e909020000     jmp 0x100067e3
│ │╎│││││   ; CODE XREFS from fcn.10006503 @ 0x100065a7(x), 0x100065c3(x), 0x100065d1(x)
│ │╎└└└───> 0x100065da      53             push ebx
│ │╎   ││   0x100065db      e83afbffff     call fcn.1000611a
│ │╎   ││   0x100065e0      59             pop ecx
│ │╎   ││   0x100065e1      8b4b10         mov ecx, dword [ebx + 0x10]
│ │╎   ││   0x100065e4      8901           mov dword [ecx], eax
│ │╎   ││   0x100065e6      8b4310         mov eax, dword [ebx + 0x10]
│ │╎   ││   0x100065e9      8338ff         cmp dword [eax], 0xffffffff
│ │└──────< 0x100065ec      74e5           je 0x100065d3
│ │    ││   ; CODE XREFS from fcn.10006503 @ 0x1000656d(x), 0x10006591(x)
│ │    └└─> 0x100065ee      891d78f90010   mov dword [0x1000f978], ebx ; [0x1000f978:4]=0
│ │         0x100065f4      8b4310         mov eax, dword [ebx + 0x10]
│ │         0x100065f7      8b10           mov edx, dword [eax]
│ │         0x100065f9      8955fc         mov dword [var_4h], edx
│ │         0x100065fc      83faff         cmp edx, 0xffffffff
│ │     ┌─< 0x100065ff      7414           je 0x10006615
│ │     │   0x10006601      8b8c90c400..   mov ecx, dword [eax + edx*4 + 0xc4]
│ │     │   0x10006608      8b7c9044       mov edi, dword [eax + edx*4 + 0x44]
│ │     │   0x1000660c      234df8         and ecx, dword [var_8h]
│ │     │   0x1000660f      23fe           and edi, esi
│ │     │   0x10006611      0bcf           or ecx, edi
│ │    ┌──< 0x10006613      7529           jne 0x1000663e
│ │    ││   ; CODE XREF from fcn.10006503 @ 0x100065ff(x)
│ │    │└─> 0x10006615      8365fc00       and dword [var_4h], 0
│ │    │    0x10006619      8b90c4000000   mov edx, dword [eax + 0xc4]
│ │    │    0x1000661f      8d4844         lea ecx, [eax + 0x44]
│ │    │    ; CODE XREF from fcn.10006503 @ 0x10006639(x)
│ │    │┌─> 0x10006622      8b39           mov edi, dword [ecx]
│ │    │╎   0x10006624      2355f8         and edx, dword [var_8h]
│ │    │╎   0x10006627      23fe           and edi, esi
│ │    │╎   0x10006629      0bd7           or edx, edi
│ │   ┌───< 0x1000662b      750e           jne 0x1000663b
│ │   ││╎   0x1000662d      ff45fc         inc dword [var_4h]
│ │   ││╎   0x10006630      8b9184000000   mov edx, dword [ecx + 0x84]
│ │   ││╎   0x10006636      83c104         add ecx, 4
│ │   ││└─< 0x10006639      ebe7           jmp 0x10006622
│ │   ││    ; CODE XREF from fcn.10006503 @ 0x1000662b(x)
│ │   └───> 0x1000663b      8b55fc         mov edx, dword [var_4h]
│ │    │    ; CODE XREF from fcn.10006503 @ 0x10006613(x)
│ │    └──> 0x1000663e      8bca           mov ecx, edx
│ │         0x10006640      69c904020000   imul ecx, ecx, 0x204        ; 516
│ │         0x10006646      8d8c014401..   lea ecx, [ecx + eax + 0x144]
│ │         0x1000664d      894df4         mov dword [var_ch], ecx
│ │         0x10006650      8b4c9044       mov ecx, dword [eax + edx*4 + 0x44]
│ │         0x10006654      33ff           xor edi, edi
│ │         0x10006656      23ce           and ecx, esi
│ │     ┌─< 0x10006658      7512           jne 0x1000666c
│ │     │   0x1000665a      8b8c90c400..   mov ecx, dword [eax + edx*4 + 0xc4]
│ │     │   0x10006661      234df8         and ecx, dword [var_8h]
│ │     │   0x10006664      6a20           push 0x20                   ; 32
│ │     │   0x10006666      5f             pop edi
│ │    ┌──< 0x10006667      eb03           jmp 0x1000666c
│ │    ││   ; CODE XREF from fcn.10006503 @ 0x1000666e(x)
│ │   ┌───> 0x10006669      03c9           add ecx, ecx
│ │   ╎││   0x1000666b      47             inc edi
│ │   ╎││   ; CODE XREFS from fcn.10006503 @ 0x10006658(x), 0x10006667(x)
│ │   ╎└└─> 0x1000666c      85c9           test ecx, ecx
│ │   └───< 0x1000666e      7df9           jge 0x10006669
│ │         0x10006670      8b4df4         mov ecx, dword [var_ch]
│ │         0x10006673      8b54f904       mov edx, dword [ecx + edi*8 + 4]
│ │         0x10006677      8b0a           mov ecx, dword [edx]
│ │         0x10006679      2b4df0         sub ecx, dword [var_10h]
│ │         0x1000667c      8bf1           mov esi, ecx
│ │         0x1000667e      c1fe04         sar esi, 4
│ │         0x10006681      4e             dec esi
│ │         0x10006682      83fe3f         cmp esi, 0x3f               ; '?' ; 63
│ │         0x10006685      894df8         mov dword [var_8h], ecx
│ │     ┌─< 0x10006688      7e03           jle 0x1000668d
│ │     │   0x1000668a      6a3f           push 0x3f                   ; '?' ; 63
│ │     │   0x1000668c      5e             pop esi
│ │     │   ; CODE XREF from fcn.10006503 @ 0x10006688(x)
│ │     └─> 0x1000668d      3bf7           cmp esi, edi
│ │     ┌─< 0x1000668f      0f8401010000   je 0x10006796
│ │     │   0x10006695      8b4a04         mov ecx, dword [edx + 4]
│ │     │   0x10006698      3b4a08         cmp ecx, dword [edx + 8]
│ │    ┌──< 0x1000669b      755c           jne 0x100066f9
│ │    ││   0x1000669d      83ff20         cmp edi, 0x20               ; 32
│ │    ││   0x100066a0      bb00000080     mov ebx, 0x80000000
│ │   ┌───< 0x100066a5      7d26           jge 0x100066cd
│ │   │││   0x100066a7      8bcf           mov ecx, edi
│ │   │││   0x100066a9      d3eb           shr ebx, cl
│ │   │││   0x100066ab      8b4dfc         mov ecx, dword [var_4h]
│ │   │││   0x100066ae      8d7c3804       lea edi, [eax + edi + 4]
│ │   │││   0x100066b2      f7d3           not ebx
│ │   │││   0x100066b4      895dec         mov dword [var_14h], ebx
│ │   │││   0x100066b7      235c8844       and ebx, dword [eax + ecx*4 + 0x44]
│ │   │││   0x100066bb      895c8844       mov dword [eax + ecx*4 + 0x44], ebx
│ │   │││   0x100066bf      fe0f           dec byte [edi]
│ │  ┌────< 0x100066c1      7533           jne 0x100066f6
│ │  ││││   0x100066c3      8b4dec         mov ecx, dword [var_14h]
│ │  ││││   0x100066c6      8b5d08         mov ebx, dword [arg_8h]
│ │  ││││   0x100066c9      210b           and dword [ebx], ecx
│ │ ┌─────< 0x100066cb      eb2c           jmp 0x100066f9
│ │ │││││   ; CODE XREF from fcn.10006503 @ 0x100066a5(x)
│ │ ││└───> 0x100066cd      8d4fe0         lea ecx, [edi - 0x20]
│ │ ││ ││   0x100066d0      d3eb           shr ebx, cl
│ │ ││ ││   0x100066d2      8b4dfc         mov ecx, dword [var_4h]
│ │ ││ ││   0x100066d5      8d8c88c400..   lea ecx, [eax + ecx*4 + 0xc4]
│ │ ││ ││   0x100066dc      8d7c3804       lea edi, [eax + edi + 4]
│ │ ││ ││   0x100066e0      f7d3           not ebx
│ │ ││ ││   0x100066e2      2119           and dword [ecx], ebx
│ │ ││ ││   0x100066e4      fe0f           dec byte [edi]
│ │ ││ ││   0x100066e6      895dec         mov dword [var_14h], ebx
│ │ ││┌───< 0x100066e9      750b           jne 0x100066f6
│ │ │││││   0x100066eb      8b5d08         mov ebx, dword [arg_8h]
│ │ │││││   0x100066ee      8b4dec         mov ecx, dword [var_14h]
│ │ │││││   0x100066f1      214b04         and dword [ebx + 4], ecx
│ │┌──────< 0x100066f4      eb03           jmp 0x100066f9
│ │││││││   ; CODE XREFS from fcn.10006503 @ 0x100066c1(x), 0x100066e9(x)
│ │││└└───> 0x100066f6      8b5d08         mov ebx, dword [arg_8h]
│ │││  ││   ; CODE XREFS from fcn.10006503 @ 0x1000669b(x), 0x100066cb(x), 0x100066f4(x)
│ │└└──└──> 0x100066f9      837df800       cmp dword [var_8h], 0
│ │     │   0x100066fd      8b4a08         mov ecx, dword [edx + 8]
│ │     │   0x10006700      8b7a04         mov edi, dword [edx + 4]
│ │     │   0x10006703      897904         mov dword [ecx + 4], edi
│ │     │   0x10006706      8b4a04         mov ecx, dword [edx + 4]
│ │     │   0x10006709      8b7a08         mov edi, dword [edx + 8]
│ │     │   0x1000670c      897908         mov dword [ecx + 8], edi
│ │    ┌──< 0x1000670f      0f848d000000   je 0x100067a2
│ │    ││   0x10006715      8b4df4         mov ecx, dword [var_ch]
│ │    ││   0x10006718      8d0cf1         lea ecx, [ecx + esi*8]
│ │    ││   0x1000671b      8b7904         mov edi, dword [ecx + 4]
│ │    ││   0x1000671e      894a08         mov dword [edx + 8], ecx
│ │    ││   0x10006721      897a04         mov dword [edx + 4], edi
│ │    ││   0x10006724      895104         mov dword [ecx + 4], edx
│ │    ││   0x10006727      8b4a04         mov ecx, dword [edx + 4]
│ │    ││   0x1000672a      895108         mov dword [ecx + 8], edx
│ │    ││   0x1000672d      8b4a04         mov ecx, dword [edx + 4]
│ │    ││   0x10006730      3b4a08         cmp ecx, dword [edx + 8]
│ │   ┌───< 0x10006733      755e           jne 0x10006793
│ │   │││   0x10006735      8a4c0604       mov cl, byte [esi + eax + 4]
│ │   │││   0x10006739      884d0b         mov byte [arg_bh], cl
│ │   │││   0x1000673c      fec1           inc cl
│ │   │││   0x1000673e      83fe20         cmp esi, 0x20               ; 32
│ │   │││   0x10006741      884c0604       mov byte [esi + eax + 4], cl
│ │  ┌────< 0x10006745      7d23           jge 0x1000676a
│ │  ││││   0x10006747      807d0b00       cmp byte [arg_bh], 0
│ │ ┌─────< 0x1000674b      750b           jne 0x10006758
│ │ │││││   0x1000674d      bf00000080     mov edi, 0x80000000
│ │ │││││   0x10006752      8bce           mov ecx, esi
│ │ │││││   0x10006754      d3ef           shr edi, cl
│ │ │││││   0x10006756      093b           or dword [ebx], edi
│ │ │││││   ; CODE XREF from fcn.10006503 @ 0x1000674b(x)
│ │ └─────> 0x10006758      8bce           mov ecx, esi
│ │  ││││   0x1000675a      bf00000080     mov edi, 0x80000000
│ │  ││││   0x1000675f      d3ef           shr edi, cl
│ │  ││││   0x10006761      8b4dfc         mov ecx, dword [var_4h]
│ │  ││││   0x10006764      097c8844       or dword [eax + ecx*4 + 0x44], edi
│ │ ┌─────< 0x10006768      eb29           jmp 0x10006793
│ │ │││││   ; CODE XREF from fcn.10006503 @ 0x10006745(x)
│ │ │└────> 0x1000676a      807d0b00       cmp byte [arg_bh], 0
│ │ │┌────< 0x1000676e      750d           jne 0x1000677d
│ │ │││││   0x10006770      8d4ee0         lea ecx, [esi - 0x20]
│ │ │││││   0x10006773      bf00000080     mov edi, 0x80000000
│ │ │││││   0x10006778      d3ef           shr edi, cl
│ │ │││││   0x1000677a      097b04         or dword [ebx + 4], edi
│ │ │││││   ; CODE XREF from fcn.10006503 @ 0x1000676e(x)
│ │ │└────> 0x1000677d      8b4dfc         mov ecx, dword [var_4h]
│ │ │ │││   0x10006780      8dbc88c400..   lea edi, [eax + ecx*4 + 0xc4]
│ │ │ │││   0x10006787      8d4ee0         lea ecx, [esi - 0x20]
│ │ │ │││   0x1000678a      be00000080     mov esi, 0x80000000
│ │ │ │││   0x1000678f      d3ee           shr esi, cl
│ │ │ │││   0x10006791      0937           or dword [edi], esi
│ │ │ │││   ; CODE XREFS from fcn.10006503 @ 0x10006733(x), 0x10006768(x)
│ │ └─└───> 0x10006793      8b4df8         mov ecx, dword [var_8h]
│ │    ││   ; CODE XREF from fcn.10006503 @ 0x1000668f(x)
│ │    │└─> 0x10006796      85c9           test ecx, ecx
│ │    │┌─< 0x10006798      740b           je 0x100067a5
│ │    ││   0x1000679a      890a           mov dword [edx], ecx
│ │    ││   0x1000679c      894c11fc       mov dword [ecx + edx - 4], ecx
│ │   ┌───< 0x100067a0      eb03           jmp 0x100067a5
│ │   │││   ; CODE XREF from fcn.10006503 @ 0x1000670f(x)
│ │   │└──> 0x100067a2      8b4df8         mov ecx, dword [var_8h]
│ │   │ │   ; CODE XREFS from fcn.10006503 @ 0x10006798(x), 0x100067a0(x)
│ │   └─└─> 0x100067a5      8b75f0         mov esi, dword [var_10h]
│ │         0x100067a8      03d1           add edx, ecx
│ │         0x100067aa      8d4e01         lea ecx, [esi + 1]
│ │         0x100067ad      890a           mov dword [edx], ecx
│ │         0x100067af      894c32fc       mov dword [edx + esi - 4], ecx
│ │         0x100067b3      8b75f4         mov esi, dword [var_ch]
│ │         0x100067b6      8b0e           mov ecx, dword [esi]
│ │         0x100067b8      8d7901         lea edi, [ecx + 1]
│ │         0x100067bb      893e           mov dword [esi], edi
│ │         0x100067bd      85c9           test ecx, ecx
│ │     ┌─< 0x100067bf      751a           jne 0x100067db
│ │     │   0x100067c1      3b1d30f50010   cmp ebx, dword [0x1000f530] ; [0x1000f530:4]=0
│ │    ┌──< 0x100067c7      7512           jne 0x100067db
│ │    ││   0x100067c9      8b4dfc         mov ecx, dword [var_4h]
│ │    ││   0x100067cc      3b0d80f90010   cmp ecx, dword [0x1000f980] ; [0x1000f980:4]=0
│ │   ┌───< 0x100067d2      7507           jne 0x100067db
│ │   │││   0x100067d4      832530f500..   and dword [0x1000f530], 0   ; [0x1000f530:4]=0
│ │   │││   ; CODE XREFS from fcn.10006503 @ 0x100067bf(x), 0x100067c7(x), 0x100067d2(x)
│ │   └└└─> 0x100067db      8b4dfc         mov ecx, dword [var_4h]
│ │         0x100067de      8908           mov dword [eax], ecx
│ │         0x100067e0      8d4204         lea eax, [edx + 4]
│ │         ; CODE XREF from fcn.10006503 @ 0x100065d5(x)
│ └───────> 0x100067e3      5f             pop edi
│           0x100067e4      5e             pop esi
│           0x100067e5      5b             pop ebx
│           0x100067e6      c9             leave
└           0x100067e7      c3             ret
=== FUNCTION 0x1000682e fcn.1000682e ===
            ; CALL XREF from fcn.100067e8 @ 0x10006820(x)
┌ 9: fcn.1000682e ();
│           0x1000682e      6a04           push 4                      ; 4
│           0x10006830      e8e2f3ffff     call fcn.10005c17
│           0x10006835      59             pop ecx
└           0x10006836      c3             ret
=== FUNCTION 0x100067e8 fcn.100067e8 ===
            ; CALL XREF from fcn.10006837 @ 0x10006890(x)
┌ 70: fcn.100067e8 (int32_t arg_8h);
│ `- args(sp[0x8..0x8]) vars(2:sp[0x4..0x1c])
│           0x100067e8      6a0c           push 0xc                    ; 12
│           0x100067ea      6830c70010     push 0x1000c730
│           0x100067ef      e8c0d5ffff     call fcn.10003db4
│           0x100067f4      8365e400       and dword [var_1ch], 0
│           0x100067f8      8b7508         mov esi, dword [arg_8h]
│           0x100067fb      3b3574f90010   cmp esi, dword [0x1000f974] ; [0x1000f974:4]=0
│       ┌─< 0x10006801      7722           ja 0x10006825
│       │   0x10006803      6a04           push 4                      ; 4
│       │   0x10006805      e8e7f4ffff     call fcn.10005cf1
│       │   0x1000680a      59             pop ecx
│       │   0x1000680b      8365fc00       and dword [var_4h], 0
│       │   0x1000680f      56             push esi
│       │   0x10006810      e8eefcffff     call fcn.10006503
│       │   0x10006815      59             pop ecx
│       │   0x10006816      8945e4         mov dword [var_1ch], eax
│       │   0x10006819      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294
│       │   0x10006820      e809000000     call fcn.1000682e
│       │   ; CODE XREF from fcn.100067e8 @ 0x10006801(x)
│       └─> 0x10006825      8b45e4         mov eax, dword [var_1ch]
│           0x10006828      e8ccd5ffff     call fcn.10003df9
└           0x1000682d      c3             ret
=== FUNCTION 0x100073b5 fcn.100073b5 ===
            ; XREFS: CALL 0x100068c4  CALL 0x100068eb  CALL 0x100069d4  
            ; XREFS: CALL 0x10006b80  CALL 0x10006be9  CALL 0x10006bf9  
┌ 40: fcn.100073b5 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x100073b5      8bff           mov edi, edi
│           0x100073b7      55             push ebp
│           0x100073b8      8bec           mov ebp, esp
│           0x100073ba      ff3578f80010   push dword [0x1000f878]
│           0x100073c0      e860b6ffff     call fcn.10002a25
│           0x100073c5      59             pop ecx
│           0x100073c6      85c0           test eax, eax
│       ┌─< 0x100073c8      740f           je 0x100073d9
│       │   0x100073ca      ff7508         push dword [arg_8h]
│       │   0x100073cd      ffd0           call eax
│       │   0x100073cf      59             pop ecx
│       │   0x100073d0      85c0           test eax, eax
│      ┌──< 0x100073d2      7405           je 0x100073d9
│      ││   0x100073d4      33c0           xor eax, eax
│      ││   0x100073d6      40             inc eax
│      ││   0x100073d7      5d             pop ebp
│      ││   0x100073d8      c3             ret
│      ││   ; CODE XREFS from fcn.100073b5 @ 0x100073c8(x), 0x100073d2(x)
│      └└─> 0x100073d9      33c0           xor eax, eax
│           0x100073db      5d             pop ebp
└           0x100073dc      c3             ret
=== FUNCTION 0x100069fd fcn.100069fd ===
            ; CALL XREF from fcn.10006901 @ 0x10006999(x)
┌ 9: fcn.100069fd ();
│           0x100069fd      6a04           push 4                      ; 4
│           0x100069ff      e813f2ffff     call fcn.10005c17
│           0x10006a04      59             pop ecx
└           0x10006a05      c3             ret
=== FUNCTION 0x10006222 fcn.10006222 ===
            ; CALL XREF from fcn.10006a1f @ 0x10006a96(x)
┌ 737: fcn.10006222 (int32_t arg_8h, int32_t arg_ch, uint32_t arg_fh, int32_t arg_10h, uint32_t arg_13h);
│ `- args(sp[0x4..0xf]) vars(3:sp[0x8..0x10])
│           0x10006222      8bff           mov edi, edi
│           0x10006224      55             push ebp
│           0x10006225      8bec           mov ebp, esp
│           0x10006227      83ec0c         sub esp, 0xc
│           0x1000622a      8b4d08         mov ecx, dword [arg_8h]
│           0x1000622d      8b4110         mov eax, dword [ecx + 0x10]
│           0x10006230      53             push ebx
│           0x10006231      56             push esi
│           0x10006232      8b7510         mov esi, dword [arg_10h]
│           0x10006235      57             push edi
│           0x10006236      8b7d0c         mov edi, dword [arg_ch]
│           0x10006239      8bd7           mov edx, edi
│           0x1000623b      2b510c         sub edx, dword [ecx + 0xc]
│           0x1000623e      83c617         add esi, 0x17               ; 23
│           0x10006241      c1ea0f         shr edx, 0xf
│           0x10006244      8bca           mov ecx, edx
│           0x10006246      69c904020000   imul ecx, ecx, 0x204        ; 516
│           0x1000624c      8d8c014401..   lea ecx, [ecx + eax + 0x144]
│           0x10006253      894df4         mov dword [var_ch], ecx
│           0x10006256      8b4ffc         mov ecx, dword [edi - 4]
│           0x10006259      83e6f0         and esi, 0xfffffff0         ; 4294967280
│           0x1000625c      49             dec ecx
│           0x1000625d      3bf1           cmp esi, ecx
│           0x1000625f      8d7c39fc       lea edi, [ecx + edi - 4]
│           0x10006263      8b1f           mov ebx, dword [edi]
│           0x10006265      894d10         mov dword [arg_10h], ecx
│           0x10006268      895dfc         mov dword [var_4h], ebx
│       ┌─< 0x1000626b      0f8e55010000   jle 0x100063c6
│       │   0x10006271      f6c301         test bl, 1                  ; 1
│      ┌──< 0x10006274      0f8545010000   jne 0x100063bf
│      ││   0x1000627a      03d9           add ebx, ecx
│      ││   0x1000627c      3bf3           cmp esi, ebx
│     ┌───< 0x1000627e      0f8f3b010000   jg 0x100063bf
│     │││   0x10006284      8b4dfc         mov ecx, dword [var_4h]
│     │││   0x10006287      c1f904         sar ecx, 4
│     │││   0x1000628a      49             dec ecx
│     │││   0x1000628b      894df8         mov dword [var_8h], ecx
│     │││   0x1000628e      83f93f         cmp ecx, 0x3f               ; '?' ; 63
│    ┌────< 0x10006291      7606           jbe 0x10006299
│    ││││   0x10006293      6a3f           push 0x3f                   ; '?' ; 63
│    ││││   0x10006295      59             pop ecx
│    ││││   0x10006296      894df8         mov dword [var_8h], ecx
│    ││││   ; CODE XREF from fcn.10006222 @ 0x10006291(x)
│    └────> 0x10006299      8b5f04         mov ebx, dword [edi + 4]
│     │││   0x1000629c      3b5f08         cmp ebx, dword [edi + 8]
│    ┌────< 0x1000629f      7543           jne 0x100062e4
│    ││││   0x100062a1      bb00000080     mov ebx, 0x80000000
│    ││││   0x100062a6      83f920         cmp ecx, 0x20               ; 32
│   ┌─────< 0x100062a9      731a           jae 0x100062c5
│   │││││   0x100062ab      d3eb           shr ebx, cl
│   │││││   0x100062ad      8b4df8         mov ecx, dword [var_8h]
│   │││││   0x100062b0      8d4c0104       lea ecx, [ecx + eax + 4]
│   │││││   0x100062b4      f7d3           not ebx
│   │││││   0x100062b6      215c9044       and dword [eax + edx*4 + 0x44], ebx
│   │││││   0x100062ba      fe09           dec byte [ecx]
│  ┌──────< 0x100062bc      7526           jne 0x100062e4
│  ││││││   0x100062be      8b4d08         mov ecx, dword [arg_8h]
│  ││││││   0x100062c1      2119           and dword [ecx], ebx
│ ┌───────< 0x100062c3      eb1f           jmp 0x100062e4
│ │││││││   ; CODE XREF from fcn.10006222 @ 0x100062a9(x)
│ ││└─────> 0x100062c5      83c1e0         add ecx, 0xffffffe0
│ ││ ││││   0x100062c8      d3eb           shr ebx, cl
│ ││ ││││   0x100062ca      8b4df8         mov ecx, dword [var_8h]
│ ││ ││││   0x100062cd      8d4c0104       lea ecx, [ecx + eax + 4]
│ ││ ││││   0x100062d1      f7d3           not ebx
│ ││ ││││   0x100062d3      219c90c400..   and dword [eax + edx*4 + 0xc4], ebx
│ ││ ││││   0x100062da      fe09           dec byte [ecx]
│ ││┌─────< 0x100062dc      7506           jne 0x100062e4
│ │││││││   0x100062de      8b4d08         mov ecx, dword [arg_8h]
│ │││││││   0x100062e1      215904         and dword [ecx + 4], ebx
│ │││││││   ; CODE XREFS from fcn.10006222 @ 0x1000629f(x), 0x100062bc(x), 0x100062c3(x), 0x100062dc(x)
│ └└└└────> 0x100062e4      8b4f08         mov ecx, dword [edi + 8]
│     │││   0x100062e7      8b5f04         mov ebx, dword [edi + 4]
│     │││   0x100062ea      895904         mov dword [ecx + 4], ebx
│     │││   0x100062ed      8b4f04         mov ecx, dword [edi + 4]
│     │││   0x100062f0      8b7f08         mov edi, dword [edi + 8]
│     │││   0x100062f3      897908         mov dword [ecx + 8], edi
│     │││   0x100062f6      8b4d10         mov ecx, dword [arg_10h]
│     │││   0x100062f9      2bce           sub ecx, esi
│     │││   0x100062fb      014dfc         add dword [var_4h], ecx
│     │││   0x100062fe      837dfc00       cmp dword [var_4h], 0
│    ┌────< 0x10006302      0f8ea5000000   jle 0x100063ad
│    ││││   0x10006308      8b7dfc         mov edi, dword [var_4h]
│    ││││   0x1000630b      8b4d0c         mov ecx, dword [arg_ch]
│    ││││   0x1000630e      c1ff04         sar edi, 4
│    ││││   0x10006311      4f             dec edi
│    ││││   0x10006312      8d4c31fc       lea ecx, [ecx + esi - 4]
│    ││││   0x10006316      83ff3f         cmp edi, 0x3f               ; '?' ; 63
│   ┌─────< 0x10006319      7603           jbe 0x1000631e
│   │││││   0x1000631b      6a3f           push 0x3f                   ; '?' ; 63
│   │││││   0x1000631d      5f             pop edi
│   │││││   ; CODE XREF from fcn.10006222 @ 0x10006319(x)
│   └─────> 0x1000631e      8b5df4         mov ebx, dword [var_ch]
│    ││││   0x10006321      8d1cfb         lea ebx, [ebx + edi*8]
│    ││││   0x10006324      895d10         mov dword [arg_10h], ebx
│    ││││   0x10006327      8b5b04         mov ebx, dword [ebx + 4]
│    ││││   0x1000632a      895904         mov dword [ecx + 4], ebx
│    ││││   0x1000632d      8b5d10         mov ebx, dword [arg_10h]
│    ││││   0x10006330      895908         mov dword [ecx + 8], ebx
│    ││││   0x10006333      894b04         mov dword [ebx + 4], ecx
│    ││││   0x10006336      8b5904         mov ebx, dword [ecx + 4]
│    ││││   0x10006339      894b08         mov dword [ebx + 8], ecx
│    ││││   0x1000633c      8b5904         mov ebx, dword [ecx + 4]
│    ││││   0x1000633f      3b5908         cmp ebx, dword [ecx + 8]
│   ┌─────< 0x10006342      7557           jne 0x1000639b
│   │││││   0x10006344      8a4c0704       mov cl, byte [edi + eax + 4]
│   │││││   0x10006348      884d13         mov byte [arg_13h], cl
│   │││││   0x1000634b      fec1           inc cl
│   │││││   0x1000634d      884c0704       mov byte [edi + eax + 4], cl
│   │││││   0x10006351      83ff20         cmp edi, 0x20               ; 32
│  ┌──────< 0x10006354      731c           jae 0x10006372
│  ││││││   0x10006356      807d1300       cmp byte [arg_13h], 0
│ ┌───────< 0x1000635a      750e           jne 0x1000636a
│ │││││││   0x1000635c      8bcf           mov ecx, edi
│ │││││││   0x1000635e      bb00000080     mov ebx, 0x80000000
│ │││││││   0x10006363      d3eb           shr ebx, cl
│ │││││││   0x10006365      8b4d08         mov ecx, dword [arg_8h]
│ │││││││   0x10006368      0919           or dword [ecx], ebx
│ │││││││   ; CODE XREF from fcn.10006222 @ 0x1000635a(x)
│ └───────> 0x1000636a      8d449044       lea eax, [eax + edx*4 + 0x44]
│  ││││││   0x1000636e      8bcf           mov ecx, edi
│ ┌───────< 0x10006370      eb20           jmp 0x10006392
│ │││││││   ; CODE XREF from fcn.10006222 @ 0x10006354(x)
│ │└──────> 0x10006372      807d1300       cmp byte [arg_13h], 0
│ │┌──────< 0x10006376      7510           jne 0x10006388
│ │││││││   0x10006378      8d4fe0         lea ecx, [edi - 0x20]
│ │││││││   0x1000637b      bb00000080     mov ebx, 0x80000000
│ │││││││   0x10006380      d3eb           shr ebx, cl
│ │││││││   0x10006382      8b4d08         mov ecx, dword [arg_8h]
│ │││││││   0x10006385      095904         or dword [ecx + 4], ebx
│ │││││││   ; CODE XREF from fcn.10006222 @ 0x10006376(x)
│ │└──────> 0x10006388      8d8490c400..   lea eax, [eax + edx*4 + 0xc4]
│ │ │││││   0x1000638f      8d4fe0         lea ecx, [edi - 0x20]
│ │ │││││   ; CODE XREF from fcn.10006222 @ 0x10006370(x)
│ └───────> 0x10006392      ba00000080     mov edx, 0x80000000
│   │││││   0x10006397      d3ea           shr edx, cl
│   │││││   0x10006399      0910           or dword [eax], edx
│   │││││   ; CODE XREF from fcn.10006222 @ 0x10006342(x)
│   └─────> 0x1000639b      8b550c         mov edx, dword [arg_ch]
│    ││││   0x1000639e      8b4dfc         mov ecx, dword [var_4h]
│    ││││   0x100063a1      8d4432fc       lea eax, [edx + esi - 4]
│    ││││   0x100063a5      8908           mov dword [eax], ecx
│    ││││   0x100063a7      894c01fc       mov dword [ecx + eax - 4], ecx
│   ┌─────< 0x100063ab      eb03           jmp 0x100063b0
│   │││││   ; CODE XREF from fcn.10006222 @ 0x10006302(x)
│   │└────> 0x100063ad      8b550c         mov edx, dword [arg_ch]
│   │ │││   ; CODE XREF from fcn.10006222 @ 0x100063ab(x)
│   └─────> 0x100063b0      8d4601         lea eax, [esi + 1]
│     │││   0x100063b3      8942fc         mov dword [edx - 4], eax
│     │││   0x100063b6      894432f8       mov dword [edx + esi - 8], eax
│    ┌────< 0x100063ba      e93c010000     jmp 0x100064fb
│    ││││   ; CODE XREFS from fcn.10006222 @ 0x10006274(x), 0x1000627e(x)
│    │└└──> 0x100063bf      33c0           xor eax, eax
│    │ ┌──< 0x100063c1      e938010000     jmp 0x100064fe
│    │ ││   ; CODE XREF from fcn.10006222 @ 0x1000626b(x)
│    │┌─└─> 0x100063c6      0f8d2f010000   jge 0x100064fb
│    │││    0x100063cc      8b5d0c         mov ebx, dword [arg_ch]
│    │││    0x100063cf      297510         sub dword [arg_10h], esi
│    │││    0x100063d2      8d4e01         lea ecx, [esi + 1]
│    │││    0x100063d5      894bfc         mov dword [ebx - 4], ecx
│    │││    0x100063d8      8d5c33fc       lea ebx, [ebx + esi - 4]
│    │││    0x100063dc      8b7510         mov esi, dword [arg_10h]
│    │││    0x100063df      c1fe04         sar esi, 4
│    │││    0x100063e2      4e             dec esi
│    │││    0x100063e3      895d0c         mov dword [arg_ch], ebx
│    │││    0x100063e6      894bfc         mov dword [ebx - 4], ecx
│    │││    0x100063e9      83fe3f         cmp esi, 0x3f               ; '?' ; 63
│    │││┌─< 0x100063ec      7603           jbe 0x100063f1
│    ││││   0x100063ee      6a3f           push 0x3f                   ; '?' ; 63
│    ││││   0x100063f0      5e             pop esi
│    ││││   ; CODE XREF from fcn.10006222 @ 0x100063ec(x)
│    │││└─> 0x100063f1      f645fc01       test byte [var_4h], 1
│    │││┌─< 0x100063f5      0f8580000000   jne 0x1000647b
│    ││││   0x100063fb      8b75fc         mov esi, dword [var_4h]
│    ││││   0x100063fe      c1fe04         sar esi, 4
│    ││││   0x10006401      4e             dec esi
│    ││││   0x10006402      83fe3f         cmp esi, 0x3f               ; '?' ; 63
│   ┌─────< 0x10006405      7603           jbe 0x1000640a
│   │││││   0x10006407      6a3f           push 0x3f                   ; '?' ; 63
│   │││││   0x10006409      5e             pop esi
│   │││││   ; CODE XREF from fcn.10006222 @ 0x10006405(x)
│   └─────> 0x1000640a      8b4f04         mov ecx, dword [edi + 4]
│    ││││   0x1000640d      3b4f08         cmp ecx, dword [edi + 8]
│   ┌─────< 0x10006410      7542           jne 0x10006454
│   │││││   0x10006412      bb00000080     mov ebx, 0x80000000
│   │││││   0x10006417      83fe20         cmp esi, 0x20               ; 32
│  ┌──────< 0x1000641a      7319           jae 0x10006435
│  ││││││   0x1000641c      8bce           mov ecx, esi
│  ││││││   0x1000641e      d3eb           shr ebx, cl
│  ││││││   0x10006420      8d740604       lea esi, [esi + eax + 4]
│  ││││││   0x10006424      f7d3           not ebx
│  ││││││   0x10006426      215c9044       and dword [eax + edx*4 + 0x44], ebx
│  ││││││   0x1000642a      fe0e           dec byte [esi]
│ ┌───────< 0x1000642c      7523           jne 0x10006451
│ │││││││   0x1000642e      8b4d08         mov ecx, dword [arg_8h]
│ │││││││   0x10006431      2119           and dword [ecx], ebx
│ ────────< 0x10006433      eb1c           jmp 0x10006451
│ │││││││   ; CODE XREF from fcn.10006222 @ 0x1000641a(x)
│ │└──────> 0x10006435      8d4ee0         lea ecx, [esi - 0x20]
│ │ │││││   0x10006438      d3eb           shr ebx, cl
│ │ │││││   0x1000643a      8d4c0604       lea ecx, [esi + eax + 4]
│ │ │││││   0x1000643e      f7d3           not ebx
│ │ │││││   0x10006440      219c90c400..   and dword [eax + edx*4 + 0xc4], ebx
│ │ │││││   0x10006447      fe09           dec byte [ecx]
│ │┌──────< 0x10006449      7506           jne 0x10006451
│ │││││││   0x1000644b      8b4d08         mov ecx, dword [arg_8h]
│ │││││││   0x1000644e      215904         and dword [ecx + 4], ebx
│ │││││││   ; CODE XREFS from fcn.10006222 @ 0x1000642c(x), 0x10006433(x), 0x10006449(x)
│ └└──────> 0x10006451      8b5d0c         mov ebx, dword [arg_ch]
│   │││││   ; CODE XREF from fcn.10006222 @ 0x10006410(x)
│   └─────> 0x10006454      8b4f08         mov ecx, dword [edi + 8]
│    ││││   0x10006457      8b7704         mov esi, dword [edi + 4]
│    ││││   0x1000645a      897104         mov dword [ecx + 4], esi
│    ││││   0x1000645d      8b7708         mov esi, dword [edi + 8]
│    ││││   0x10006460      8b4f04         mov ecx, dword [edi + 4]
│    ││││   0x10006463      897108         mov dword [ecx + 8], esi
│    ││││   0x10006466      8b7510         mov esi, dword [arg_10h]
│    ││││   0x10006469      0375fc         add esi, dword [var_4h]
│    ││││   0x1000646c      897510         mov dword [arg_10h], esi
│    ││││   0x1000646f      c1fe04         sar esi, 4
│    ││││   0x10006472      4e             dec esi
│    ││││   0x10006473      83fe3f         cmp esi, 0x3f               ; '?' ; 63
│   ┌─────< 0x10006476      7603           jbe 0x1000647b
│   │││││   0x10006478      6a3f           push 0x3f                   ; '?' ; 63
│   │││││   0x1000647a      5e             pop esi
│   │││││   ; CODE XREFS from fcn.10006222 @ 0x100063f5(x), 0x10006476(x)
│   └───└─> 0x1000647b      8b4df4         mov ecx, dword [var_ch]
│    │││    0x1000647e      8d0cf1         lea ecx, [ecx + esi*8]
│    │││    0x10006481      8b7904         mov edi, dword [ecx + 4]
│    │││    0x10006484      894b08         mov dword [ebx + 8], ecx
│    │││    0x10006487      897b04         mov dword [ebx + 4], edi
│    │││    0x1000648a      895904         mov dword [ecx + 4], ebx
│    │││    0x1000648d      8b4b04         mov ecx, dword [ebx + 4]
│    │││    0x10006490      895908         mov dword [ecx + 8], ebx
│    │││    0x10006493      8b4b04         mov ecx, dword [ebx + 4]
│    │││    0x10006496      3b4b08         cmp ecx, dword [ebx + 8]
│    │││┌─< 0x10006499      7557           jne 0x100064f2
│    ││││   0x1000649b      8a4c0604       mov cl, byte [esi + eax + 4]
│    ││││   0x1000649f      884d0f         mov byte [arg_fh], cl
│    ││││   0x100064a2      fec1           inc cl
│    ││││   0x100064a4      884c0604       mov byte [esi + eax + 4], cl
│    ││││   0x100064a8      83fe20         cmp esi, 0x20               ; 32
│   ┌─────< 0x100064ab      731c           jae 0x100064c9
│   │││││   0x100064ad      807d0f00       cmp byte [arg_fh], 0
│  ┌──────< 0x100064b1      750e           jne 0x100064c1
│  ││││││   0x100064b3      8bce           mov ecx, esi
│  ││││││   0x100064b5      bf00000080     mov edi, 0x80000000
│  ││││││   0x100064ba      d3ef           shr edi, cl
│  ││││││   0x100064bc      8b4d08         mov ecx, dword [arg_8h]
│  ││││││   0x100064bf      0939           or dword [ecx], edi
│  ││││││   ; CODE XREF from fcn.10006222 @ 0x100064b1(x)
│  └──────> 0x100064c1      8d449044       lea eax, [eax + edx*4 + 0x44]
│   │││││   0x100064c5      8bce           mov ecx, esi
│  ┌──────< 0x100064c7      eb20           jmp 0x100064e9
│  ││││││   ; CODE XREF from fcn.10006222 @ 0x100064ab(x)
│  │└─────> 0x100064c9      807d0f00       cmp byte [arg_fh], 0
│  │┌─────< 0x100064cd      7510           jne 0x100064df
│  ││││││   0x100064cf      8d4ee0         lea ecx, [esi - 0x20]
│  ││││││   0x100064d2      bf00000080     mov edi, 0x80000000
│  ││││││   0x100064d7      d3ef           shr edi, cl
│  ││││││   0x100064d9      8b4d08         mov ecx, dword [arg_8h]
│  ││││││   0x100064dc      097904         or dword [ecx + 4], edi
│  ││││││   ; CODE XREF from fcn.10006222 @ 0x100064cd(x)
│  │└─────> 0x100064df      8d8490c400..   lea eax, [eax + edx*4 + 0xc4]
│  │ ││││   0x100064e6      8d4ee0         lea ecx, [esi - 0x20]
│  │ ││││   ; CODE XREF from fcn.10006222 @ 0x100064c7(x)
│  └──────> 0x100064e9      ba00000080     mov edx, 0x80000000
│    ││││   0x100064ee      d3ea           shr edx, cl
│    ││││   0x100064f0      0910           or dword [eax], edx
│    ││││   ; CODE XREF from fcn.10006222 @ 0x10006499(x)
│    │││└─> 0x100064f2      8b4510         mov eax, dword [arg_10h]
│    │││    0x100064f5      8903           mov dword [ebx], eax
│    │││    0x100064f7      894418fc       mov dword [eax + ebx - 4], eax
│    │││    ; CODE XREFS from fcn.10006222 @ 0x100063ba(x), 0x100063c6(x)
│    └└───> 0x100064fb      33c0           xor eax, eax
│      │    0x100064fd      40             inc eax
│      │    ; CODE XREF from fcn.10006222 @ 0x100063c1(x)
│      └──> 0x100064fe      5f             pop edi
│           0x100064ff      5e             pop esi
│           0x10006500      5b             pop ebx
│           0x10006501      c9             leave
└           0x10006502      c3             ret
=== FUNCTION 0x10006b63 fcn.10006b63 ===
            ; CALL XREF from fcn.10006a1f @ 0x10006b30(x)
┌ 9: fcn.10006b63 ();
│           0x10006b63      6a04           push 4                      ; 4
│           0x10006b65      e8adf0ffff     call fcn.10005c17
│           0x10006b6a      59             pop ecx
└           0x10006b6b      c3             ret
=== FUNCTION 0x10009591 fcn.10009591 ===
            ; CALL XREFS from fcn.10006c3a @ 0x10006c6b(x), 0x10006c7c(x)
            ; CALL XREFS from fcn.10006de5 @ 0x10006de7(x), 0x10006df4(x)
┌ 75: fcn.10009591 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10009591      8bff           mov edi, edi
│           0x10009593      55             push ebp
│           0x10009594      8bec           mov ebp, esp
│           0x10009596      8b4d08         mov ecx, dword [arg_8h]
│           0x10009599      56             push esi
│           0x1000959a      33f6           xor esi, esi
│           0x1000959c      3bce           cmp ecx, esi
│       ┌─< 0x1000959e      7c1e           jl 0x100095be
│       │   0x100095a0      83f902         cmp ecx, 2                  ; 2
│      ┌──< 0x100095a3      7e0c           jle 0x100095b1
│      ││   0x100095a5      83f903         cmp ecx, 3                  ; 3
│     ┌───< 0x100095a8      7514           jne 0x100095be
│     │││   0x100095aa      a10cef0010     mov eax, dword [0x1000ef0c] ; [0x1000ef0c:4]=0
│    ┌────< 0x100095af      eb28           jmp 0x100095d9
│    ││││   ; CODE XREF from fcn.10009591 @ 0x100095a3(x)
│    ││└──> 0x100095b1      a10cef0010     mov eax, dword [0x1000ef0c] ; [0x1000ef0c:4]=0
│    ││ │   0x100095b6      890d0cef0010   mov dword [0x1000ef0c], ecx ; [0x1000ef0c:4]=0
│    ││┌──< 0x100095bc      eb1b           jmp 0x100095d9
│    ││││   ; CODE XREFS from fcn.10009591 @ 0x1000959e(x), 0x100095a8(x)
│    │└─└─> 0x100095be      e86b85ffff     call fcn.10001b2e
│    │ │    0x100095c3      56             push esi
│    │ │    0x100095c4      56             push esi
│    │ │    0x100095c5      56             push esi
│    │ │    0x100095c6      56             push esi
│    │ │    0x100095c7      56             push esi
│    │ │    0x100095c8      c70016000000   mov dword [eax], 0x16       ; [0x16:4]=-1 ; 22
│    │ │    0x100095ce      e8f384ffff     call fcn.10001ac6
│    │ │    0x100095d3      83c414         add esp, 0x14
│    │ │    0x100095d6      83c8ff         or eax, 0xffffffff          ; -1
│    │ │    ; CODE XREFS from fcn.10009591 @ 0x100095af(x), 0x100095bc(x)
│    └─└──> 0x100095d9      5e             pop esi
│           0x100095da      5d             pop ebp
└           0x100095db      c3             ret
=== FUNCTION 0x10008926 fcn.10008926 ===
            ; CALL XREF from fcn.10006c3a @ 0x10006d35(x)
┌ 181: fcn.10008926 (int32_t arg_8h, uint32_t arg_ch, int32_t arg_10h, uint32_t arg_14h);
│ `- args(sp[0x4..0x10])
│           0x10008926      8bff           mov edi, edi
│           0x10008928      55             push ebp
│           0x10008929      8bec           mov ebp, esp
│           0x1000892b      53             push ebx
│           0x1000892c      56             push esi
│           0x1000892d      8b7508         mov esi, dword [arg_8h]
│           0x10008930      33db           xor ebx, ebx
│           0x10008932      57             push edi
│           0x10008933      395d14         cmp dword [arg_14h], ebx
│       ┌─< 0x10008936      7510           jne 0x10008948
│       │   0x10008938      3bf3           cmp esi, ebx
│      ┌──< 0x1000893a      7510           jne 0x1000894c
│      ││   0x1000893c      395d0c         cmp dword [arg_ch], ebx
│     ┌───< 0x1000893f      7512           jne 0x10008953
│     │││   ; CODE XREFS from fcn.10008926 @ 0x10008975(x), 0x100089b4(x)
│   ┌┌────> 0x10008941      33c0           xor eax, eax
│   ╎╎│││   ; CODE XREFS from fcn.10008926 @ 0x1000896c(x), 0x100089c6(x)
│ ┌┌──────> 0x10008943      5f             pop edi
│ ╎╎╎╎│││   0x10008944      5e             pop esi
│ ╎╎╎╎│││   0x10008945      5b             pop ebx
│ ╎╎╎╎│││   0x10008946      5d             pop ebp
│ ╎╎╎╎│││   0x10008947      c3             ret
│ ╎╎╎╎│││   ; CODE XREF from fcn.10008926 @ 0x10008936(x)
│ ╎╎╎╎││└─> 0x10008948      3bf3           cmp esi, ebx
│ ╎╎╎╎││┌─< 0x1000894a      7407           je 0x10008953
│ ╎╎╎╎│││   ; CODE XREF from fcn.10008926 @ 0x1000893a(x)
│ ╎╎╎╎│└──> 0x1000894c      8b7d0c         mov edi, dword [arg_ch]
│ ╎╎╎╎│ │   0x1000894f      3bfb           cmp edi, ebx
│ ╎╎╎╎│┌──< 0x10008951      771b           ja 0x1000896e
│ ╎╎╎╎│││   ; CODE XREFS from fcn.10008926 @ 0x1000893f(x), 0x1000894a(x), 0x10008980(x)
│ ────└─└─> 0x10008953      e8d691ffff     call fcn.10001b2e
│ ╎╎╎╎ │    0x10008958      6a16           push 0x16                   ; 22
│ ╎╎╎╎ │    0x1000895a      5e             pop esi
│ ╎╎╎╎ │    0x1000895b      8930           mov dword [eax], esi
│ ╎╎╎╎ │    ; CODE XREF from fcn.10008926 @ 0x100089d9(x)
│ ╎╎╎╎ │┌─> 0x1000895d      53             push ebx
│ ╎╎╎╎ │╎   0x1000895e      53             push ebx
│ ╎╎╎╎ │╎   0x1000895f      53             push ebx
│ ╎╎╎╎ │╎   0x10008960      53             push ebx
│ ╎╎╎╎ │╎   0x10008961      53             push ebx
│ ╎╎╎╎ │╎   0x10008962      e85f91ffff     call fcn.10001ac6
│ ╎╎╎╎ │╎   0x10008967      83c414         add esp, 0x14
│ ╎╎╎╎ │╎   0x1000896a      8bc6           mov eax, esi
│ └───────< 0x1000896c      ebd5           jmp 0x10008943
│  ╎╎╎ │╎   ; CODE XREF from fcn.10008926 @ 0x10008951(x)
│  ╎╎╎ └──> 0x1000896e      395d14         cmp dword [arg_14h], ebx
│  ╎╎╎ ┌──< 0x10008971      7504           jne 0x10008977
│  ╎╎╎ │╎   0x10008973      881e           mov byte [esi], bl
│  ╎└─────< 0x10008975      ebca           jmp 0x10008941
│  ╎ ╎ │╎   ; CODE XREF from fcn.10008926 @ 0x10008971(x)
│  ╎ ╎ └──> 0x10008977      8b5510         mov edx, dword [arg_10h]
│  ╎ ╎  ╎   0x1000897a      3bd3           cmp edx, ebx
│  ╎ ╎ ┌──< 0x1000897c      7504           jne 0x10008982
│  ╎ ╎ │╎   0x1000897e      881e           mov byte [esi], bl
│ ────────< 0x10008980      ebd1           jmp 0x10008953
│  ╎ ╎ │╎   ; CODE XREF from fcn.10008926 @ 0x1000897c(x)
│  ╎ ╎ └──> 0x10008982      837d14ff       cmp dword [arg_14h], 0xffffffff
│  ╎ ╎  ╎   0x10008986      8bc6           mov eax, esi
│  ╎ ╎ ┌──< 0x10008988      750f           jne 0x10008999
│  ╎ ╎ │╎   ; CODE XREF from fcn.10008926 @ 0x10008995(x)
│  ╎ ╎┌───> 0x1000898a      8a0a           mov cl, byte [edx]
│  ╎ ╎╎│╎   0x1000898c      8808           mov byte [eax], cl
│  ╎ ╎╎│╎   0x1000898e      40             inc eax
│  ╎ ╎╎│╎   0x1000898f      42             inc edx
│  ╎ ╎╎│╎   0x10008990      3acb           cmp cl, bl
│  ╎┌─────< 0x10008992      741e           je 0x100089b2
│  ╎│╎╎│╎   0x10008994      4f             dec edi
│  ╎│╎└───< 0x10008995      75f3           jne 0x1000898a
│  ╎│╎┌───< 0x10008997      eb19           jmp 0x100089b2
│  ╎│╎││╎   ; CODE XREFS from fcn.10008926 @ 0x10008988(x), 0x100089a9(x)
│ ┌────└──> 0x10008999      8a0a           mov cl, byte [edx]
│ ╎╎│╎│ ╎   0x1000899b      8808           mov byte [eax], cl
│ ╎╎│╎│ ╎   0x1000899d      40             inc eax
│ ╎╎│╎│ ╎   0x1000899e      42             inc edx
│ ╎╎│╎│ ╎   0x1000899f      3acb           cmp cl, bl
│ ╎╎│╎│┌──< 0x100089a1      7408           je 0x100089ab
│ ╎╎│╎││╎   0x100089a3      4f             dec edi
│ ────────< 0x100089a4      7405           je 0x100089ab
│ ╎╎│╎││╎   0x100089a6      ff4d14         dec dword [arg_14h]
│ └───────< 0x100089a9      75ee           jne 0x10008999
│  ╎│╎││╎   ; CODE XREFS from fcn.10008926 @ 0x100089a1(x), 0x100089a4(x)
│ ─────└──> 0x100089ab      395d14         cmp dword [arg_14h], ebx
│  ╎│╎│┌──< 0x100089ae      7502           jne 0x100089b2
│  ╎│╎││╎   0x100089b0      8818           mov byte [eax], bl
│  ╎│╎││╎   ; CODE XREFS from fcn.10008926 @ 0x10008992(x), 0x10008997(x), 0x100089ae(x)
│  ╎└─└└──> 0x100089b2      3bfb           cmp edi, ebx
│  ╎ └────< 0x100089b4      758b           jne 0x10008941
│  ╎    ╎   0x100089b6      837d14ff       cmp dword [arg_14h], 0xffffffff
│  ╎   ┌──< 0x100089ba      750f           jne 0x100089cb
│  ╎   │╎   0x100089bc      8b450c         mov eax, dword [arg_ch]
│  ╎   │╎   0x100089bf      6a50           push 0x50                   ; 'P' ; 80
│  ╎   │╎   0x100089c1      885c06ff       mov byte [esi + eax - 1], bl
│  ╎   │╎   0x100089c5      58             pop eax
│  └──────< 0x100089c6      e978ffffff     jmp 0x10008943
│      │╎   ; CODE XREF from fcn.10008926 @ 0x100089ba(x)
│      └──> 0x100089cb      881e           mov byte [esi], bl
│       ╎   0x100089cd      e85c91ffff     call fcn.10001b2e
│       ╎   0x100089d2      6a22           push 0x22                   ; '\"' ; 34
│       ╎   0x100089d4      59             pop ecx
│       ╎   0x100089d5      8908           mov dword [eax], ecx
│       ╎   0x100089d7      8bf1           mov esi, ecx
└       └─< 0x100089d9      eb82           jmp 0x1000895d
=== FUNCTION 0x1000886b fcn.1000886b ===
            ; CALL XREFS from fcn.10006c3a @ 0x10006d5b(x), 0x10006d80(x)
┌ 116: fcn.1000886b (int32_t arg_8h, int32_t arg_ch, int32_t arg_10h);
│ `- args(sp[0x4..0xc])
│           0x1000886b      8bff           mov edi, edi
│           0x1000886d      55             push ebp
│           0x1000886e      8bec           mov ebp, esp
│           0x10008870      8b4508         mov eax, dword [arg_8h]
│           0x10008873      53             push ebx
│           0x10008874      33db           xor ebx, ebx
│           0x10008876      56             push esi
│           0x10008877      57             push edi
│           0x10008878      3bc3           cmp eax, ebx
│       ┌─< 0x1000887a      7407           je 0x10008883
│       │   0x1000887c      8b7d0c         mov edi, dword [arg_ch]
│       │   0x1000887f      3bfb           cmp edi, ebx
│      ┌──< 0x10008881      771b           ja 0x1000889e
│      ││   ; CODE XREFS from fcn.1000886b @ 0x1000887a(x), 0x100088a7(x)
│     ┌─└─> 0x10008883      e8a692ffff     call fcn.10001b2e
│     ╎│    0x10008888      6a16           push 0x16                   ; 22
│     ╎│    0x1000888a      5e             pop esi
│     ╎│    0x1000888b      8930           mov dword [eax], esi
│     ╎│    ; CODE XREF from fcn.1000886b @ 0x100088d6(x)
│     ╎│┌─> 0x1000888d      53             push ebx
│     ╎│╎   0x1000888e      53             push ebx
│     ╎│╎   0x1000888f      53             push ebx
│     ╎│╎   0x10008890      53             push ebx
│     ╎│╎   0x10008891      53             push ebx
│     ╎│╎   0x10008892      e82f92ffff     call fcn.10001ac6
│     ╎│╎   0x10008897      83c414         add esp, 0x14
│     ╎│╎   0x1000889a      8bc6           mov eax, esi
│    ┌────< 0x1000889c      eb3c           jmp 0x100088da
│    │╎│╎   ; CODE XREF from fcn.1000886b @ 0x10008881(x)
│    │╎└──> 0x1000889e      8b7510         mov esi, dword [arg_10h]
│    │╎ ╎   0x100088a1      3bf3           cmp esi, ebx
│    │╎┌──< 0x100088a3      7504           jne 0x100088a9
│    │╎│╎   ; CODE XREF from fcn.1000886b @ 0x100088b5(x)
│   ┌─────> 0x100088a5      8818           mov byte [eax], bl
│   ╎│└───< 0x100088a7      ebda           jmp 0x10008883
│   ╎│ │╎   ; CODE XREF from fcn.1000886b @ 0x100088a3(x)
│   ╎│ └──> 0x100088a9      8bd0           mov edx, eax
│   ╎│  ╎   ; CODE XREF from fcn.1000886b @ 0x100088b1(x)
│   ╎│ ┌──> 0x100088ab      381a           cmp byte [edx], bl
│   ╎│┌───< 0x100088ad      7404           je 0x100088b3
│   ╎││╎╎   0x100088af      42             inc edx
│   ╎││╎╎   0x100088b0      4f             dec edi
│   ╎││└──< 0x100088b1      75f8           jne 0x100088ab
│   ╎││ ╎   ; CODE XREF from fcn.1000886b @ 0x100088ad(x)
│   ╎│└───> 0x100088b3      3bfb           cmp edi, ebx
│   └─────< 0x100088b5      74ee           je 0x100088a5
│    │  ╎   ; CODE XREF from fcn.1000886b @ 0x100088c2(x)
│    │ ┌──> 0x100088b7      8a0e           mov cl, byte [esi]
│    │ ╎╎   0x100088b9      880a           mov byte [edx], cl
│    │ ╎╎   0x100088bb      42             inc edx
│    │ ╎╎   0x100088bc      46             inc esi
│    │ ╎╎   0x100088bd      3acb           cmp cl, bl
│    │┌───< 0x100088bf      7403           je 0x100088c4
│    ││╎╎   0x100088c1      4f             dec edi
│    ││└──< 0x100088c2      75f3           jne 0x100088b7
│    ││ ╎   ; CODE XREF from fcn.1000886b @ 0x100088bf(x)
│    │└───> 0x100088c4      3bfb           cmp edi, ebx
│    │ ┌──< 0x100088c6      7510           jne 0x100088d8
│    │ │╎   0x100088c8      8818           mov byte [eax], bl
│    │ │╎   0x100088ca      e85f92ffff     call fcn.10001b2e
│    │ │╎   0x100088cf      6a22           push 0x22                   ; '\"' ; 34
│    │ │╎   0x100088d1      59             pop ecx
│    │ │╎   0x100088d2      8908           mov dword [eax], ecx
│    │ │╎   0x100088d4      8bf1           mov esi, ecx
│    │ │└─< 0x100088d6      ebb5           jmp 0x1000888d
│    │ │    ; CODE XREF from fcn.1000886b @ 0x100088c6(x)
│    │ └──> 0x100088d8      33c0           xor eax, eax
│    │      ; CODE XREF from fcn.1000886b @ 0x1000889c(x)
│    └────> 0x100088da      5f             pop edi
│           0x100088db      5e             pop esi
│           0x100088dc      5b             pop ebx
│           0x100088dd      5d             pop ebp
└           0x100088de      c3             ret
=== FUNCTION 0x10009428 fcn.10009428 ===
            ; CALL XREF from fcn.10006c3a @ 0x10006da4(x)
┌ 361: fcn.10009428 (int32_t arg_8h, int32_t arg_ch, int32_t arg_10h);
│ `- args(sp[0x4..0xc]) vars(4:sp[0x8..0x18])
│           0x10009428      8bff           mov edi, edi
│           0x1000942a      55             push ebp
│           0x1000942b      8bec           mov ebp, esp
│           0x1000942d      83ec14         sub esp, 0x14
│           0x10009430      53             push ebx
│           0x10009431      56             push esi
│           0x10009432      57             push edi
│           0x10009433      e8e495ffff     call fcn.10002a1c
│           0x10009438      8365fc00       and dword [var_4h], 0
│           0x1000943c      833d94f800..   cmp dword [0x1000f894], 0   ; [0x1000f894:4]=0
│           0x10009443      8bd8           mov ebx, eax
│       ┌─< 0x10009445      0f858e000000   jne 0x100094d9
│       │   0x1000944b      6850c30010     push str.USER32.DLL         ; 0x1000c350 ; "USER32.DLL" ; LPCSTR lpLibFileName
│       │   0x10009450      ff15ecb00010   call dword [sym.imp.KERNEL32.dll_LoadLibraryA] ; 0x1000b0ec ; HMODULE LoadLibraryA(LPCSTR lpLibFileName)
│       │   0x10009456      8bf8           mov edi, eax
│       │   0x10009458      85ff           test edi, edi
│      ┌──< 0x1000945a      0f842a010000   je 0x1000958a
│      ││   0x10009460      8b3544b00010   mov esi, dword [sym.imp.KERNEL32.dll_GetProcAddress] ; [0x1000b044:4]=0xcc04 reloc.KERNEL32.dll_GetProcAddress
│      ││   0x10009466      6844c30010     push str.MessageBoxA        ; 0x1000c344 ; "MessageBoxA"
│      ││   0x1000946b      57             push edi
│      ││   0x1000946c      ffd6           call esi
│      ││   0x1000946e      85c0           test eax, eax
│     ┌───< 0x10009470      0f8414010000   je 0x1000958a
│     │││   0x10009476      50             push eax
│     │││   0x10009477      e82e95ffff     call fcn.100029aa
│     │││   0x1000947c      c7042434c3..   mov dword [esp], str.GetActiveWindow ; [0x1000c334:4]=0x41746547 ; "GetActiveWindow"
│     │││   0x10009483      57             push edi
│     │││   0x10009484      a394f80010     mov dword [0x1000f894], eax ; [0x1000f894:4]=0
│     │││   0x10009489      ffd6           call esi
│     │││   0x1000948b      50             push eax
│     │││   0x1000948c      e81995ffff     call fcn.100029aa
│     │││   0x10009491      c7042420c3..   mov dword [esp], str.GetLastActivePopup ; [0x1000c320:4]=0x4c746547 ; "GetLastActivePopup"
│     │││   0x10009498      57             push edi
│     │││   0x10009499      a398f80010     mov dword [0x1000f898], eax ; [0x1000f898:4]=0
│     │││   0x1000949e      ffd6           call esi
│     │││   0x100094a0      50             push eax
│     │││   0x100094a1      e80495ffff     call fcn.100029aa
│     │││   0x100094a6      c7042404c3..   mov dword [esp], str.GetUserObjectInformationA ; [0x1000c304:4]=0x55746547 ; "GetUserObjectInformationA"
│     │││   0x100094ad      57             push edi
│     │││   0x100094ae      a39cf80010     mov dword [0x1000f89c], eax ; [0x1000f89c:4]=0
│     │││   0x100094b3      ffd6           call esi
│     │││   0x100094b5      50             push eax
│     │││   0x100094b6      e8ef94ffff     call fcn.100029aa
│     │││   0x100094bb      59             pop ecx
│     │││   0x100094bc      a3a4f80010     mov dword [0x1000f8a4], eax ; [0x1000f8a4:4]=0
│     │││   0x100094c1      85c0           test eax, eax
│    ┌────< 0x100094c3      7414           je 0x100094d9
│    ││││   0x100094c5      68ecc20010     push str.GetProcessWindowStation ; 0x1000c2ec ; "GetProcessWindowStation"
│    ││││   0x100094ca      57             push edi
│    ││││   0x100094cb      ffd6           call esi
│    ││││   0x100094cd      50             push eax
│    ││││   0x100094ce      e8d794ffff     call fcn.100029aa
│    ││││   0x100094d3      59             pop ecx
│    ││││   0x100094d4      a3a0f80010     mov dword [0x1000f8a0], eax ; [0x1000f8a0:4]=0
│    ││││   ; CODE XREFS from fcn.10009428 @ 0x10009445(x), 0x100094c3(x)
│    └──└─> 0x100094d9      a1a0f80010     mov eax, dword [0x1000f8a0] ; [0x1000f8a0:4]=0
│     ││    0x100094de      3bc3           cmp eax, ebx
│     ││┌─< 0x100094e0      744f           je 0x10009531
│     │││   0x100094e2      391da4f80010   cmp dword [0x1000f8a4], ebx ; [0x1000f8a4:4]=0
│    ┌────< 0x100094e8      7447           je 0x10009531
│    ││││   0x100094ea      50             push eax
│    ││││   0x100094eb      e83595ffff     call fcn.10002a25
│    ││││   0x100094f0      ff35a4f80010   push dword [0x1000f8a4]
│    ││││   0x100094f6      8bf0           mov esi, eax
│    ││││   0x100094f8      e82895ffff     call fcn.10002a25
│    ││││   0x100094fd      59             pop ecx
│    ││││   0x100094fe      59             pop ecx
│    ││││   0x100094ff      8bf8           mov edi, eax
│    ││││   0x10009501      85f6           test esi, esi
│   ┌─────< 0x10009503      742c           je 0x10009531
│   │││││   0x10009505      85ff           test edi, edi
│  ┌──────< 0x10009507      7428           je 0x10009531
│  ││││││   0x10009509      ffd6           call esi
│  ││││││   0x1000950b      85c0           test eax, eax
│ ┌───────< 0x1000950d      7419           je 0x10009528
│ │││││││   0x1000950f      8d4df8         lea ecx, [var_8h]
│ │││││││   0x10009512      51             push ecx
│ │││││││   0x10009513      6a0c           push 0xc                    ; 12
│ │││││││   0x10009515      8d4dec         lea ecx, [var_14h]
│ │││││││   0x10009518      51             push ecx
│ │││││││   0x10009519      6a01           push 1                      ; 1
│ │││││││   0x1000951b      50             push eax
│ │││││││   0x1000951c      ffd7           call edi
│ │││││││   0x1000951e      85c0           test eax, eax
│ ────────< 0x10009520      7406           je 0x10009528
│ │││││││   0x10009522      f645f401       test byte [var_ch], 1
│ ────────< 0x10009526      7509           jne 0x10009531
│ │││││││   ; CODE XREFS from fcn.10009428 @ 0x1000950d(x), 0x10009520(x)
│ └───────> 0x10009528      814d100000..   or dword [arg_10h], 0x200000 ; [0x200000:4]=-1
│ ┌───────< 0x1000952f      eb39           jmp 0x1000956a
│ │││││││   ; CODE XREFS from fcn.10009428 @ 0x100094e0(x), 0x100094e8(x), 0x10009503(x), 0x10009507(x), 0x10009526(x)
│ ─└└└──└─> 0x10009531      a198f80010     mov eax, dword [0x1000f898] ; [0x1000f898:4]=0
│ │   ││    0x10009536      3bc3           cmp eax, ebx
│ │   ││┌─< 0x10009538      7430           je 0x1000956a
│ │   │││   0x1000953a      50             push eax
│ │   │││   0x1000953b      e8e594ffff     call fcn.10002a25
│ │   │││   0x10009540      59             pop ecx
│ │   │││   0x10009541      85c0           test eax, eax
│ │  ┌────< 0x10009543      7425           je 0x1000956a
│ │  ││││   0x10009545      ffd0           call eax
│ │  ││││   0x10009547      8945fc         mov dword [var_4h], eax
│ │  ││││   0x1000954a      85c0           test eax, eax
│ │ ┌─────< 0x1000954c      741c           je 0x1000956a
│ │ │││││   0x1000954e      a19cf80010     mov eax, dword [0x1000f89c] ; [0x1000f89c:4]=0
│ │ │││││   0x10009553      3bc3           cmp eax, ebx
│ │┌──────< 0x10009555      7413           je 0x1000956a
│ │││││││   0x10009557      50             push eax
│ │││││││   0x10009558      e8c894ffff     call fcn.10002a25
│ │││││││   0x1000955d      59             pop ecx
│ │││││││   0x1000955e      85c0           test eax, eax
│ ────────< 0x10009560      7408           je 0x1000956a
│ │││││││   0x10009562      ff75fc         push dword [var_4h]
│ │││││││   0x10009565      ffd0           call eax
│ │││││││   0x10009567      8945fc         mov dword [var_4h], eax
│ │││││││   ; XREFS: CODE 0x1000952f  CODE 0x10009538  CODE 0x10009543  
│ │││││││   ; XREFS: CODE 0x1000954c  CODE 0x10009555  CODE 0x10009560  
│ └└└└──└─> 0x1000956a      ff3594f80010   push dword [0x1000f894]
│     ││    0x10009570      e8b094ffff     call fcn.10002a25
│     ││    0x10009575      59             pop ecx
│     ││    0x10009576      85c0           test eax, eax
│     ││┌─< 0x10009578      7410           je 0x1000958a
│     │││   0x1000957a      ff7510         push dword [arg_10h]
│     │││   0x1000957d      ff750c         push dword [arg_ch]
│     │││   0x10009580      ff7508         push dword [arg_8h]
│     │││   0x10009583      ff75fc         push dword [var_4h]
│     │││   0x10009586      ffd0           call eax
│    ┌────< 0x10009588      eb02           jmp 0x1000958c
│    ││││   ; CODE XREFS from fcn.10009428 @ 0x1000945a(x), 0x10009470(x), 0x10009578(x)
│    │└└└─> 0x1000958a      33c0           xor eax, eax
│    │      ; CODE XREF from fcn.10009428 @ 0x10009588(x)
│    └────> 0x1000958c      5f             pop edi
│           0x1000958d      5e             pop esi
│           0x1000958e      5b             pop ebx
│           0x1000958f      c9             leave
└           0x10009590      c3             ret
=== FUNCTION 0x10009385 fcn.10009385 ===
            ; CALL XREF from fcn.10006e1e @ 0x10006e5b(x)
┌ 146: fcn.10009385 (int32_t arg_8h);
│ `- args(sp[0x8..0x8]) vars(3:sp[0x4..0x20])
│           0x10009385      6a10           push 0x10                   ; 16
│           0x10009387      68b8c80010     push 0x1000c8b8
│           0x1000938c      e823aaffff     call fcn.10003db4
│           0x10009391      33c0           xor eax, eax
│           0x10009393      8b5d08         mov ebx, dword [arg_8h]
│           0x10009396      33ff           xor edi, edi
│           0x10009398      3bdf           cmp ebx, edi
│           0x1000939a      0f95c0         setne al
│           0x1000939d      3bc7           cmp eax, edi
│       ┌─< 0x1000939f      751d           jne 0x100093be
│       │   0x100093a1      e88887ffff     call fcn.10001b2e
│       │   0x100093a6      c70016000000   mov dword [eax], 0x16       ; [0x16:4]=-1 ; 22
│       │   0x100093ac      57             push edi
│       │   0x100093ad      57             push edi
│       │   0x100093ae      57             push edi
│       │   0x100093af      57             push edi
│       │   0x100093b0      57             push edi
│       │   0x100093b1      e81087ffff     call fcn.10001ac6
│       │   0x100093b6      83c414         add esp, 0x14
│       │   0x100093b9      83c8ff         or eax, 0xffffffff          ; -1
│      ┌──< 0x100093bc      eb53           jmp 0x10009411
│      ││   ; CODE XREF from fcn.10009385 @ 0x1000939f(x)
│      │└─> 0x100093be      833dac0901..   cmp dword [0x100109ac], 3   ; [0x100109ac:4]=0
│      │┌─< 0x100093c5      7538           jne 0x100093ff
│      ││   0x100093c7      6a04           push 4                      ; 4
│      ││   0x100093c9      e823c9ffff     call fcn.10005cf1
│      ││   0x100093ce      59             pop ecx
│      ││   0x100093cf      897dfc         mov dword [var_4h], edi
│      ││   0x100093d2      53             push ebx
│      ││   0x100093d3      e84cc9ffff     call fcn.10005d24
│      ││   0x100093d8      59             pop ecx
│      ││   0x100093d9      8945e0         mov dword [var_20h], eax
│      ││   0x100093dc      3bc7           cmp eax, edi
│     ┌───< 0x100093de      740b           je 0x100093eb
│     │││   0x100093e0      8b73fc         mov esi, dword [ebx - 4]
│     │││   0x100093e3      83ee09         sub esi, 9
│     │││   0x100093e6      8975e4         mov dword [var_1ch], esi
│    ┌────< 0x100093e9      eb03           jmp 0x100093ee
│    ││││   ; CODE XREF from fcn.10009385 @ 0x100093de(x)
│    │└───> 0x100093eb      8b75e4         mov esi, dword [var_1ch]
│    │ ││   ; CODE XREF from fcn.10009385 @ 0x100093e9(x)
│    └────> 0x100093ee      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294
│      ││   0x100093f5      e825000000     call fcn.1000941f
│      ││   0x100093fa      397de0         cmp dword [var_20h], edi
│     ┌───< 0x100093fd      7510           jne 0x1000940f
│     │││   ; CODE XREF from fcn.10009385 @ 0x100093c5(x)
│     ││└─> 0x100093ff      53             push ebx                    ; LPCVOID lpMem
│     ││    0x10009400      57             push edi                    ; DWORD dwFlags
│     ││    0x10009401      ff3594f30010   push dword [0x1000f394]     ; HANDLE hHeap
│     ││    0x10009407      ff151cb10010   call dword [sym.imp.KERNEL32.dll_HeapSize] ; 0x1000b11c ; SIZE_T HeapSize(HANDLE hHeap, DWORD dwFlags, LPCVOID lpMem)
│     ││    0x1000940d      8bf0           mov esi, eax
│     ││    ; CODE XREF from fcn.10009385 @ 0x100093fd(x)
│     └───> 0x1000940f      8bc6           mov eax, esi
│      │    ; CODE XREF from fcn.10009385 @ 0x100093bc(x)
│      └──> 0x10009411      e8e3a9ffff     call fcn.10003df9
└           0x10009416      c3             ret
=== FUNCTION 0x100030d4 fcn.100030d4 ===
            ; CALL XREFS from fcn.10006e1e @ 0x10006e7f(x), 0x10006e95(x)
┌ 78: fcn.100030d4 (int32_t arg_8h, uint32_t arg_ch);
│ `- args(sp[0x4..0x8])
│           0x100030d4      8bff           mov edi, edi
│           0x100030d6      55             push ebp
│           0x100030d7      8bec           mov ebp, esp
│           0x100030d9      56             push esi
│           0x100030da      57             push edi
│           0x100030db      33f6           xor esi, esi
│           ; CODE XREF from fcn.100030d4 @ 0x1000311a(x)
│       ┌─> 0x100030dd      ff750c         push dword [arg_ch]
│       ╎   0x100030e0      ff7508         push dword [arg_8h]
│       ╎   0x100030e3      e837390000     call fcn.10006a1f
│       ╎   0x100030e8      8bf8           mov edi, eax
│       ╎   0x100030ea      59             pop ecx
│       ╎   0x100030eb      59             pop ecx
│       ╎   0x100030ec      85ff           test edi, edi
│      ┌──< 0x100030ee      752c           jne 0x1000311c
│      │╎   0x100030f0      39450c         cmp dword [arg_ch], eax
│     ┌───< 0x100030f3      7427           je 0x1000311c
│     ││╎   0x100030f5      390550f20010   cmp dword [0x1000f250], eax ; [0x1000f250:4]=0
│    ┌────< 0x100030fb      761f           jbe 0x1000311c
│    │││╎   0x100030fd      56             push esi                    ; DWORD dwMilliseconds
│    │││╎   0x100030fe      ff1568b00010   call dword [sym.imp.KERNEL32.dll_Sleep] ; 0x1000b068 ; VOID Sleep(DWORD dwMilliseconds)
│    │││╎   0x10003104      8d86e8030000   lea eax, [esi + 0x3e8]
│    │││╎   0x1000310a      3b0550f20010   cmp eax, dword [0x1000f250] ; [0x1000f250:4]=0
│   ┌─────< 0x10003110      7603           jbe 0x10003115
│   ││││╎   0x10003112      83c8ff         or eax, 0xffffffff          ; -1
│   ││││╎   ; CODE XREF from fcn.100030d4 @ 0x10003110(x)
│   └─────> 0x10003115      8bf0           mov esi, eax
│    │││╎   0x10003117      83f8ff         cmp eax, 0xffffffff
│    │││└─< 0x1000311a      75c1           jne 0x100030dd
│    │││    ; CODE XREFS from fcn.100030d4 @ 0x100030ee(x), 0x100030f3(x), 0x100030fb(x)
│    └└└──> 0x1000311c      8bc7           mov eax, edi
│           0x1000311e      5f             pop edi
│           0x1000311f      5e             pop esi
│           0x10003120      5d             pop ebp
└           0x10003121      c3             ret
=== FUNCTION 0x100095dc fcn.100095dc ===
            ; CALL XREF from fcn.10007000 @ +0xeb(x)
┌ 279: fcn.100095dc (int32_t arg_4h);
│ `- args() vars(22:sp[0x8..0x32c])
│           0x100095dc      8bff           mov edi, edi
│           0x100095de      55             push ebp
│           0x100095df      8bec           mov ebp, esp
│           0x100095e1      81ec28030000   sub esp, 0x328
│           0x100095e7      a100e00010     mov eax, dword [section..data] ; [0x1000e000:4]=0xbb40e64e ; "N\xe6@\xbb\xb1\x19\xbfD\x01"
│           0x100095ec      33c5           xor eax, ebp
│           0x100095ee      8945fc         mov dword [var_4h], eax
│           0x100095f1      f605b0ed00..   test byte [0x1000edb0], 1   ; [0x1000edb0:1]=3
│           0x100095f8      56             push esi
│       ┌─< 0x100095f9      7408           je 0x10009603
│       │   0x100095fb      6a0a           push 0xa                    ; 10
│       │   0x100095fd      e838d6ffff     call fcn.10006c3a
│       │   0x10009602      59             pop ecx
│       │   ; CODE XREF from fcn.100095dc @ 0x100095f9(x)
│       └─> 0x10009603      e854dbffff     call fcn.1000715c
│           0x10009608      85c0           test eax, eax
│       ┌─< 0x1000960a      7408           je 0x10009614
│       │   0x1000960c      6a16           push 0x16                   ; 22 ; int32_t arg_8h
│       │   0x1000960e      e856dbffff     call fcn.10007169
│       │   0x10009613      59             pop ecx
│       │   ; CODE XREF from fcn.100095dc @ 0x1000960a(x)
│       └─> 0x10009614      f605b0ed00..   test byte [0x1000edb0], 2   ; [0x1000edb0:1]=3
│       ┌─< 0x1000961b      0f84ca000000   je 0x100096eb
│       │   0x10009621      8985e0fdffff   mov dword [var_220h], eax
│       │   0x10009627      898ddcfdffff   mov dword [var_224h], ecx
│       │   0x1000962d      8995d8fdffff   mov dword [var_228h], edx
│       │   0x10009633      899dd4fdffff   mov dword [var_22ch], ebx
│       │   0x10009639      89b5d0fdffff   mov dword [var_230h], esi
│       │   0x1000963f      89bdccfdffff   mov dword [var_234h], edi
│       │   0x10009645      668c95f8fd..   mov word [var_208h], ss
│       │   0x1000964c      668c8decfd..   mov word [var_214h], cs
│       │   0x10009653      668c9dc8fd..   mov word [var_238h], ds
│       │   0x1000965a      668c85c4fd..   mov word [var_23ch], es
│       │   0x10009661      668ca5c0fd..   mov word [var_240h], fs
│       │   0x10009668      668cadbcfd..   mov word [var_244h], gs
│       │   0x1000966f      9c             pushfd
│       │   0x10009670      8f85f0fdffff   pop dword [var_210h]
│       │   0x10009676      8b7504         mov esi, dword [arg_4h]
│       │   0x10009679      8d4504         lea eax, [arg_4h]
│       │   0x1000967c      8985f4fdffff   mov dword [var_20ch], eax
│       │   0x10009682      c78530fdff..   mov dword [var_2d0h], 0x10001
│       │   0x1000968c      89b5e8fdffff   mov dword [var_218h], esi
│       │   0x10009692      8b40fc         mov eax, dword [eax - 4]
│       │   0x10009695      6a50           push 0x50                   ; 'P' ; 80
│       │   0x10009697      8985e4fdffff   mov dword [var_21ch], eax
│       │   0x1000969d      8d85d8fcffff   lea eax, [var_328h]
│       │   0x100096a3      6a00           push 0
│       │   0x100096a5      50             push eax
│       │   0x100096a6      e895a9ffff     call fcn.10004040
│       │   0x100096ab      8d85d8fcffff   lea eax, [var_328h]
│       │   0x100096b1      83c40c         add esp, 0xc
│       │   0x100096b4      898528fdffff   mov dword [ExceptionInfo], eax
│       │   0x100096ba      8d8530fdffff   lea eax, [var_2d0h]
│       │   0x100096c0      6a00           push 0                      ; LPTOP_LEVEL_EXCEPTION_FILTER lpTopLevelExceptionFilter
│       │   0x100096c2      c785d8fcff..   mov dword [var_328h], 0x40000015 ; '\x15'
│       │   0x100096cc      89b5e4fcffff   mov dword [var_31ch], esi
│       │   0x100096d2      89852cfdffff   mov dword [var_2d4h], eax
│       │   0x100096d8      ff1538b00010   call dword [sym.imp.KERNEL32.dll_SetUnhandledExceptionFilter] ; 0x1000b038 ; LPTOP_LEVEL_EXCEPTION_FILTER SetUnhandledExceptionFilter(LPTOP_LEVEL_EXCEPTION_FILTER lpTopLevelExceptionFilter)
│       │   0x100096de      8d8528fdffff   lea eax, [ExceptionInfo]
│       │   0x100096e4      50             push eax                    ; struct _EXCEPTION_POINTERS *ExceptionInfo
│       │   0x100096e5      ff1534b00010   call dword [sym.imp.KERNEL32.dll_UnhandledExceptionFilter] ; 0x1000b034 ; LONG UnhandledExceptionFilter(struct _EXCEPTION_POINTERS *ExceptionInfo)
│       │   ; CODE XREF from fcn.100095dc @ 0x1000961b(x)
│       └─> 0x100096eb      6a03           push 3                      ; 3 ; int32_t arg_8h
│           0x100096ed      e8d09cffff     call fcn.100033c2
└           0x100096f2      cc             int3
=== FUNCTION 0x10007125 fcn.10007125 ===
            ; CALL XREF from fcn.10007169 @ 0x100071c3(x)
┌ 55: fcn.10007125 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10007125      8bff           mov edi, edi
│           0x10007127      55             push ebp
│           0x10007128      8bec           mov ebp, esp
│           0x1000712a      8b4508         mov eax, dword [arg_8h]
│           0x1000712d      8b0dd8e10010   mov ecx, dword [0x1000e1d8] ; [0x1000e1d8:4]=10
│           0x10007133      56             push esi
│           ; CODE XREF from fcn.10007125 @ 0x10007146(x)
│       ┌─> 0x10007134      395004         cmp dword [eax + 4], edx
│      ┌──< 0x10007137      740f           je 0x10007148
│      │╎   0x10007139      8bf1           mov esi, ecx
│      │╎   0x1000713b      6bf60c         imul esi, esi, 0xc          ; 12
│      │╎   0x1000713e      037508         add esi, dword [arg_8h]
│      │╎   0x10007141      83c00c         add eax, 0xc                ; 12
│      │╎   0x10007144      3bc6           cmp eax, esi
│      │└─< 0x10007146      72ec           jb 0x10007134
│      │    ; CODE XREF from fcn.10007125 @ 0x10007137(x)
│      └──> 0x10007148      6bc90c         imul ecx, ecx, 0xc          ; 12
│           0x1000714b      034d08         add ecx, dword [arg_8h]
│           0x1000714e      5e             pop esi
│           0x1000714f      3bc1           cmp eax, ecx
│       ┌─< 0x10007151      7305           jae 0x10007158
│       │   0x10007153      395004         cmp dword [eax + 4], edx
│      ┌──< 0x10007156      7402           je 0x1000715a
│      ││   ; CODE XREF from fcn.10007125 @ 0x10007151(x)
│      │└─> 0x10007158      33c0           xor eax, eax
│      │    ; CODE XREF from fcn.10007125 @ 0x10007156(x)
│      └──> 0x1000715a      5d             pop ebp
└           0x1000715b      c3             ret
=== FUNCTION 0x100033c2 fcn.100033c2 ===
            ; DATA XREF from fcn.100033e7 @ 0x10003421(r)
            ; CALL XREF from fcn.10007169 @ 0x10007242(r)
            ; CALL XREF from fcn.100095dc @ 0x100096ed(r)
┌ 22: fcn.100033c2 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x100033c2      8bff           mov edi, edi
│           0x100033c4      55             push ebp
│           0x100033c5      8bec           mov ebp, esp
│           0x100033c7      6a00           push 0
│           0x100033c9      6a01           push 1                      ; 1
│           0x100033cb      ff7508         push dword [arg_8h]
│           0x100033ce      e8c3feffff     call fcn.10003296
│           0x100033d3      83c40c         add esp, 0xc
│           0x100033d6      5d             pop ebp
└           0x100033d7      c3             ret
=== FUNCTION 0x100072dd fcn.100072dd ===
            ; CALL XREF from fcn.10007169 @ 0x100072c3(x)
┌ 15: fcn.100072dd ();
│ afv: vars(1:sp[0x1c..0x1c])
│           0x100072dd      837de400       cmp dword [var_1ch], 0
│       ┌─< 0x100072e1      7408           je 0x100072eb
│       │   0x100072e3      6a00           push 0
│       │   0x100072e5      e82de9ffff     call fcn.10005c17
│       │   0x100072ea      59             pop ecx
│       │   ; CODE XREF from fcn.100072dd @ 0x100072e1(x)
└       └─> 0x100072eb      c3             ret
=== FUNCTION 0x10009975 fcn.10009975 ===
            ; CALL XREF from fcn.10007818 @ 0x10007886(x)
            ; CALL XREF from fcn.10007921 @ 0x10007929(x)
            ; CALL XREF from fcn.100098c5 @ 0x10009927(x)
┌ 31: fcn.10009975 (int32_t arg_ch);
│ `- args(sp[0x4..0x4])
│           0x10009975      53             push ebx
│           0x10009976      51             push ecx
│           0x10009977      bbb4ed0010     mov ebx, 0x1000edb4
│           0x1000997c      8b4c240c       mov ecx, dword [arg_ch]
│           ; CODE XREF from fcn.100098c5 @ +0xae(x)
│           0x10009980      894b08         mov dword [ebx + 8], ecx
│           0x10009983      894304         mov dword [ebx + 4], eax
│           0x10009986      896b0c         mov dword [ebx + 0xc], ebp
│           0x10009989      55             push ebp
│           0x1000998a      51             push ecx
│           0x1000998b      50             push eax
│           0x1000998c      58             pop eax
│           0x1000998d      59             pop ecx
│           0x1000998e      5d             pop ebp
│           0x1000998f      59             pop ecx
│           0x10009990      5b             pop ebx
└           0x10009991      c20400         ret 4
=== FUNCTION 0x10009994 fcn.10009994 ===
            ; CALL XREF from fcn.10007818 @ 0x10007893(x)
            ; CALL XREF from fcn.100098c5 @ 0x10009930(x)
┌ 3: fcn.10009994 ();
│           0x10009994      ffd0           call eax
└           0x10009996      c3             ret
=== FUNCTION 0x1000796b fcn.1000796b ===
            ; CALL XREF from fcn.100079c2 @ 0x100079f3(x)
┌ 79: fcn.1000796b (int32_t arg_8h, int32_t arg_ch);
│ `- args(sp[0x4..0x8]) vars(1:sp[0x8..0x8])
│           0x1000796b      55             push ebp
│           0x1000796c      8bec           mov ebp, esp
│           0x1000796e      83ec04         sub esp, 4
│           0x10007971      897dfc         mov dword [var_4h], edi
│           0x10007974      8b7d08         mov edi, dword [arg_8h]
│           0x10007977      8b4d0c         mov ecx, dword [arg_ch]
│           0x1000797a      c1e907         shr ecx, 7
│           0x1000797d      660fefc0       pxor xmm0, xmm0
│       ┌─< 0x10007981      eb08           jmp 0x1000798b
..
│       │   ; CODE XREFS from fcn.1000796b @ 0x10007981(x), 0x100079b9(x)
│      ┌└─> 0x1000798b      660f7f07       movdqa xmmword [edi], xmm0
│      ╎    0x1000798f      660f7f4710     movdqa xmmword [edi + 0x10], xmm0
│      ╎    0x10007994      660f7f4720     movdqa xmmword [edi + 0x20], xmm0
│      ╎    0x10007999      660f7f4730     movdqa xmmword [edi + 0x30], xmm0
│      ╎    0x1000799e      660f7f4740     movdqa xmmword [edi + 0x40], xmm0
│      ╎    0x100079a3      660f7f4750     movdqa xmmword [edi + 0x50], xmm0
│      ╎    0x100079a8      660f7f4760     movdqa xmmword [edi + 0x60], xmm0
│      ╎    0x100079ad      660f7f4770     movdqa xmmword [edi + 0x70], xmm0
│      ╎    0x100079b2      8dbf80000000   lea edi, [edi + 0x80]
│      ╎    0x100079b8      49             dec ecx
│      └──< 0x100079b9      75d0           jne 0x1000798b
│           0x100079bb      8b7dfc         mov edi, dword [var_4h]
│           0x100079be      8be5           mov esp, ebp
│           0x100079c0      5d             pop ebp
└           0x100079c1      c3             ret
=== FUNCTION 0x10007a51 fcn.10007a51 ===
            ; CALL XREF from fcn.10007aa1 @ 0x10007af0(x)
┌ 45: fcn.10007a51 ();
│ afv: vars(2:sp[0x4..0x1c])
│           0x10007a51      6a0c           push 0xc                    ; 12
│           0x10007a53      6830c80010     push 0x1000c830
│           0x10007a58      e857c3ffff     call fcn.10003db4
│           0x10007a5d      8365fc00       and dword [var_4h], 0
│           0x10007a61      660f28c1       movapd xmm0, xmm1
│           0x10007a65      c745e40100..   mov dword [var_1ch], 1
│       ┌─< 0x10007a6c      eb23           jmp 0x10007a91
..
      │││   ; CODE XREFS from fcn.10007a51 @ +0x29(x), +0x30(x)
│       │   ; CODE XREF from fcn.10007a51 @ 0x10007a6c(x)
│       └─> 0x10007a91      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294
│           0x10007a98      8b45e4         mov eax, dword [var_1ch]
│           0x10007a9b      e859c3ffff     call fcn.10003df9
└           0x10007aa0      c3             ret
=== FUNCTION 0x10007aa1 fcn.10007aa1 ===
            ; CALL XREF from fcn.10007aa1 @ +0x62(x)
┌ 98: fcn.10007aa1 ();
│ afv: vars(6:sp[0x8..0x1c])
│           0x10007aa1      8bff           mov edi, edi
│           0x10007aa3      55             push ebp
│           0x10007aa4      8bec           mov ebp, esp
│           0x10007aa6      83ec18         sub esp, 0x18
│           0x10007aa9      33c0           xor eax, eax
│           0x10007aab      53             push ebx
│           0x10007aac      8945fc         mov dword [var_4h], eax
│           0x10007aaf      8945f4         mov dword [var_ch], eax
│           0x10007ab2      8945f8         mov dword [var_8h], eax
│           0x10007ab5      53             push ebx
│           0x10007ab6      9c             pushfd
│           0x10007ab7      58             pop eax
│           0x10007ab8      8bc8           mov ecx, eax
│           0x10007aba      3500002000     xor eax, 0x200000
│           0x10007abf      50             push eax
│           0x10007ac0      9d             popfd
│           0x10007ac1      9c             pushfd
│           0x10007ac2      5a             pop edx
│           0x10007ac3      2bd1           sub edx, ecx
│       ┌─< 0x10007ac5      741f           je 0x10007ae6
│       │   0x10007ac7      51             push ecx
│       │   0x10007ac8      9d             popfd
│       │   0x10007ac9      33c0           xor eax, eax
│       │   0x10007acb      0fa2           cpuid
│       │   0x10007acd      8945f4         mov dword [var_ch], eax
│       │   0x10007ad0      895de8         mov dword [var_18h], ebx
│       │   0x10007ad3      8955ec         mov dword [var_14h], edx
│       │   0x10007ad6      894df0         mov dword [var_10h], ecx
│       │   0x10007ad9      b801000000     mov eax, 1
│       │   0x10007ade      0fa2           cpuid
│       │   0x10007ae0      8955fc         mov dword [var_4h], edx
│       │   0x10007ae3      8945f8         mov dword [var_8h], eax
│       │   ; CODE XREF from fcn.10007aa1 @ 0x10007ac5(x)
│       └─> 0x10007ae6      5b             pop ebx
│           0x10007ae7      f745fc0000..   test dword [var_4h], 0x4000000
│       ┌─< 0x10007aee      740e           je 0x10007afe
│       │   0x10007af0      e85cffffff     call fcn.10007a51
│       │   0x10007af5      85c0           test eax, eax
│      ┌──< 0x10007af7      7405           je 0x10007afe
│      ││   0x10007af9      33c0           xor eax, eax
│      ││   0x10007afb      40             inc eax
│     ┌───< 0x10007afc      eb02           jmp 0x10007b00
│     │││   ; CODE XREFS from fcn.10007aa1 @ 0x10007aee(x), 0x10007af7(x)
│     │└└─> 0x10007afe      33c0           xor eax, eax
│     │     ; CODE XREF from fcn.10007aa1 @ 0x10007afc(x)
│     └───> 0x10007b00      5b             pop ebx
│           0x10007b01      c9             leave
└           0x10007b02      c3             ret
=== FUNCTION 0x10007ca4 fcn.10007ca4 ===
            ; CALL XREF from fcn.10007c0d @ 0x10007c6f(x)
┌ 9: fcn.10007ca4 ();
│           0x10007ca4      6a0a           push 0xa                    ; 10
│           0x10007ca6      e86cdfffff     call fcn.10005c17
│           0x10007cab      59             pop ecx
└           0x10007cac      c3             ret
=== FUNCTION 0x10009997 fcn.10009997 ===
            ; CALL XREF from fcn.10007cd4 @ 0x10007cfa(x)
┌ 31: fcn.10009997 ();
│           0x10009997      33c0           xor eax, eax
│           0x10009999      50             push eax                    ; HANDLE hTemplateFile
│           0x1000999a      50             push eax                    ; DWORD dwFlagsAndAttributes
│           0x1000999b      6a03           push 3                      ; 3 ; DWORD dwCreationDisposition
│           0x1000999d      50             push eax                    ; LPSECURITY_ATTRIBUTES lpSecurityAttributes
│           0x1000999e      6a03           push 3                      ; 3 ; DWORD dwShareMode
│           0x100099a0      6800000040     push 0x40000000             ; DWORD dwDesiredAccess
│           0x100099a5      685cc30010     push str.CONOUT_            ; 0x1000c35c ; "CONOUT$" ; LPCSTR lpFileName
│           0x100099aa      ff1520b10010   call dword [sym.imp.KERNEL32.dll_CreateFileA] ; 0x1000b120 ; HANDLE CreateFileA(LPCSTR lpFileName, DWORD dwDesiredAccess, DWORD dwShareMode, LPSECURITY_ATTRIBUTES lpSecurityAttributes, DWORD dwCreationDisposition, DWORD dwFlagsAndAttributes, HANDLE hTemplateFile)
│           0x100099b0      a3c8ed0010     mov dword [0x1000edc8], eax ; [0x1000edc8:4]=0xfffffffe
└           0x100099b5      c3             ret
=== FUNCTION 0x10009a5a fcn.10009a5a ===
            ; CALL XREF from fcn.10007dcb @ 0x10007e0e(x)
┌ 113: fcn.10009a5a (int32_t arg_8h);
│ `- args(sp[0x8..0x8]) vars(2:sp[0x4..0x1c])
│           0x10009a5a      6a0c           push 0xc                    ; 12
│           0x10009a5c      68d8c80010     push 0x1000c8d8
│           0x10009a61      e84ea3ffff     call fcn.10003db4
│           0x10009a66      834de4ff       or dword [var_1ch], 0xffffffff ; [0xffffffff:4]=-1 ; -1
│           0x10009a6a      33c0           xor eax, eax
│           0x10009a6c      8b7508         mov esi, dword [arg_8h]
│           0x10009a6f      33ff           xor edi, edi
│           0x10009a71      3bf7           cmp esi, edi
│           0x10009a73      0f95c0         setne al
│           0x10009a76      3bc7           cmp eax, edi
│       ┌─< 0x10009a78      751d           jne 0x10009a97
│       │   0x10009a7a      e8af80ffff     call fcn.10001b2e
│       │   0x10009a7f      c70016000000   mov dword [eax], 0x16       ; [0x16:4]=-1 ; 22
│       │   0x10009a85      57             push edi
│       │   0x10009a86      57             push edi
│       │   0x10009a87      57             push edi
│       │   0x10009a88      57             push edi
│       │   0x10009a89      57             push edi
│       │   0x10009a8a      e83780ffff     call fcn.10001ac6
│       │   0x10009a8f      83c414         add esp, 0x14
│       │   0x10009a92      83c8ff         or eax, 0xffffffff          ; -1
│      ┌──< 0x10009a95      eb0c           jmp 0x10009aa3
│      ││   ; CODE XREF from fcn.10009a5a @ 0x10009a78(x)
│      │└─> 0x10009a97      f6460c40       test byte [esi + 0xc], 0x40
│      │┌─< 0x10009a9b      740c           je 0x10009aa9
│      ││   0x10009a9d      897e0c         mov dword [esi + 0xc], edi
│      ││   ; CODE XREF from fcn.10009a5a @ 0x10009ac9(x)
│     ┌───> 0x10009aa0      8b45e4         mov eax, dword [var_1ch]
│     ╎││   ; CODE XREF from fcn.10009a5a @ 0x10009a95(x)
│     ╎└──> 0x10009aa3      e851a3ffff     call fcn.10003df9
│     ╎ │   0x10009aa8      c3             ret
│     ╎ │   ; CODE XREF from fcn.10009a5a @ 0x10009a9b(x)
│     ╎ └─> 0x10009aa9      56             push esi                    ; int32_t arg_8h
│     ╎     0x10009aaa      e83cb1ffff     call fcn.10004beb
│     ╎     0x10009aaf      59             pop ecx
│     ╎     0x10009ab0      897dfc         mov dword [var_4h], edi
│     ╎     0x10009ab3      56             push esi                    ; int32_t arg_8h
│     ╎     0x10009ab4      e82affffff     call fcn.100099e3
│     ╎     0x10009ab9      59             pop ecx
│     ╎     0x10009aba      8945e4         mov dword [var_1ch], eax
│     ╎     0x10009abd      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294
│     ╎     0x10009ac4      e805000000     call fcn.10009ace
└     └───< 0x10009ac9      ebd5           jmp 0x10009aa0
=== FUNCTION 0x10007e61 fcn.10007e61 ===
            ; CALL XREF from fcn.10007dcb @ 0x10007e53(x)
┌ 9: fcn.10007e61 ();
│           0x10007e61      6a01           push 1                      ; 1
│           0x10007e63      e8afddffff     call fcn.10005c17
│           0x10007e68      59             pop ecx
└           0x10007e69      c3             ret
=== FUNCTION 0x10007e6a fcn.10007e6a ===
            ; CALL XREF from fcn.10007ed2 @ 0x10007ee9(x)
            ; CALL XREF from fcn.100099e3 @ 0x10009a1a(x)
┌ 104: fcn.10007e6a (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10007e6a      8bff           mov edi, edi
│           0x10007e6c      55             push ebp
│           0x10007e6d      8bec           mov ebp, esp
│           0x10007e6f      53             push ebx
│           0x10007e70      56             push esi
│           0x10007e71      8b7508         mov esi, dword [arg_8h]
│           0x10007e74      8b460c         mov eax, dword [esi + 0xc]
│           0x10007e77      8bc8           mov ecx, eax
│           0x10007e79      80e103         and cl, 3
│           0x10007e7c      33db           xor ebx, ebx
│           0x10007e7e      80f902         cmp cl, 2                   ; 2
│       ┌─< 0x10007e81      7540           jne 0x10007ec3
│       │   0x10007e83      a908010000     test eax, 0x108             ; 264
│      ┌──< 0x10007e88      7439           je 0x10007ec3
│      ││   0x10007e8a      8b4608         mov eax, dword [esi + 8]
│      ││   0x10007e8d      57             push edi
│      ││   0x10007e8e      8b3e           mov edi, dword [esi]
│      ││   0x10007e90      2bf8           sub edi, eax
│      ││   0x10007e92      85ff           test edi, edi
│     ┌───< 0x10007e94      7e2c           jle 0x10007ec2
│     │││   0x10007e96      57             push edi
│     │││   0x10007e97      50             push eax
│     │││   0x10007e98      56             push esi
│     │││   0x10007e99      e82bceffff     call fcn.10004cc9
│     │││   0x10007e9e      59             pop ecx
│     │││   0x10007e9f      50             push eax
│     │││   0x10007ea0      e8e6caffff     call fcn.1000498b
│     │││   0x10007ea5      83c40c         add esp, 0xc
│     │││   0x10007ea8      3bc7           cmp eax, edi
│    ┌────< 0x10007eaa      750f           jne 0x10007ebb
│    ││││   0x10007eac      8b460c         mov eax, dword [esi + 0xc]
│    ││││   0x10007eaf      84c0           test al, al
│   ┌─────< 0x10007eb1      790f           jns 0x10007ec2
│   │││││   0x10007eb3      83e0fd         and eax, 0xfffffffd         ; 4294967293
│   │││││   0x10007eb6      89460c         mov dword [esi + 0xc], eax
│  ┌──────< 0x10007eb9      eb07           jmp 0x10007ec2
│  ││││││   ; CODE XREF from fcn.10007e6a @ 0x10007eaa(x)
│  ││└────> 0x10007ebb      834e0c20       or dword [esi + 0xc], 0x20  ; [0x20:4]=-1 ; 32
│  ││ │││   0x10007ebf      83cbff         or ebx, 0xffffffff          ; -1
│  ││ │││   ; CODE XREFS from fcn.10007e6a @ 0x10007e94(x), 0x10007eb1(x), 0x10007eb9(x)
│  └└─└───> 0x10007ec2      5f             pop edi
│      ││   ; CODE XREFS from fcn.10007e6a @ 0x10007e81(x), 0x10007e88(x)
│      └└─> 0x10007ec3      8b4608         mov eax, dword [esi + 8]
│           0x10007ec6      83660400       and dword [esi + 4], 0
│           0x10007eca      8906           mov dword [esi], eax
│           0x10007ecc      5e             pop esi
│           0x10007ecd      8bc3           mov eax, ebx
│           0x10007ecf      5b             pop ebx
│           0x10007ed0      5d             pop ebp
└           0x10007ed1      c3             ret
=== FUNCTION 0x10009ad6 fcn.10009ad6 ===
            ; CALL XREF from fcn.10007ed2 @ 0x10007f08(x)
┌ 215: fcn.10009ad6 (int32_t arg_8h);
│ `- args(sp[0x8..0x8]) vars(2:sp[0x4..0x1c])
│           0x10009ad6      6a10           push 0x10                   ; 16
│           0x10009ad8      68f8c80010     push 0x1000c8f8
│           0x10009add      e8d2a2ffff     call fcn.10003db4
│           0x10009ae2      8b4508         mov eax, dword [arg_8h]
│           0x10009ae5      83f8fe         cmp eax, 0xfffffffe
│       ┌─< 0x10009ae8      7513           jne 0x10009afd
│       │   0x10009aea      e83f80ffff     call fcn.10001b2e
│       │   0x10009aef      c70009000000   mov dword [eax], 9
│       │   ; CODE XREF from fcn.10009ad6 @ 0x10009b23(x)
│      ┌──> 0x10009af5      83c8ff         or eax, 0xffffffff          ; -1
│     ┌───< 0x10009af8      e9aa000000     jmp 0x10009ba7
│     │╎│   ; CODE XREF from fcn.10009ad6 @ 0x10009ae8(x)
│     │╎└─> 0x10009afd      33db           xor ebx, ebx
│     │╎    0x10009aff      3bc3           cmp eax, ebx
│     │╎┌─< 0x10009b01      7c08           jl 0x10009b0b
│     │╎│   0x10009b03      3b05b0090110   cmp eax, dword [0x100109b0] ; [0x100109b0:4]=0
│    ┌────< 0x10009b09      721a           jb 0x10009b25
│    ││╎│   ; CODE XREFS from fcn.10009ad6 @ 0x10009b01(x), 0x10009b43(x)
│   ┌───└─> 0x10009b0b      e81e80ffff     call fcn.10001b2e
│   ╎││╎    0x10009b10      c70009000000   mov dword [eax], 9
│   ╎││╎    0x10009b16      53             push ebx
│   ╎││╎    0x10009b17      53             push ebx
│   ╎││╎    0x10009b18      53             push ebx
│   ╎││╎    0x10009b19      53             push ebx
│   ╎││╎    0x10009b1a      53             push ebx
│   ╎││╎    0x10009b1b      e8a67fffff     call fcn.10001ac6
│   ╎││╎    0x10009b20      83c414         add esp, 0x14
│   ╎││└──< 0x10009b23      ebd0           jmp 0x10009af5
│   ╎││     ; CODE XREF from fcn.10009ad6 @ 0x10009b09(x)
│   ╎└────> 0x10009b25      8bc8           mov ecx, eax
│   ╎ │     0x10009b27      c1f905         sar ecx, 5
│   ╎ │     0x10009b2a      8d3c8dc009..   lea edi, [ecx*4 + 0x100109c0]
│   ╎ │     0x10009b31      8bf0           mov esi, eax
│   ╎ │     0x10009b33      83e61f         and esi, 0x1f               ; 31
│   ╎ │     0x10009b36      c1e606         shl esi, 6
│   ╎ │     0x10009b39      8b0f           mov ecx, dword [edi]
│   ╎ │     0x10009b3b      0fbe4c0e04     movsx ecx, byte [esi + ecx + 4]
│   ╎ │     0x10009b40      83e101         and ecx, 1
│   └─────< 0x10009b43      74c6           je 0x10009b0b
│     │     0x10009b45      50             push eax
│     │     0x10009b46      e8c2e0ffff     call fcn.10007c0d
│     │     0x10009b4b      59             pop ecx
│     │     0x10009b4c      895dfc         mov dword [var_4h], ebx
│     │     0x10009b4f      8b07           mov eax, dword [edi]
│     │     0x10009b51      f644060401     test byte [esi + eax + 4], 1
│     │ ┌─< 0x10009b56      7431           je 0x10009b89
│     │ │   0x10009b58      ff7508         push dword [arg_8h]
│     │ │   0x10009b5b      e836e0ffff     call fcn.10007b96
│     │ │   0x10009b60      59             pop ecx
│     │ │   0x10009b61      50             push eax                    ; HANDLE hFile
│     │ │   0x10009b62      ff1528b10010   call dword [sym.imp.KERNEL32.dll_FlushFileBuffers] ; 0x1000b128 ; BOOL FlushFileBuffers(HANDLE hFile)
│     │ │   0x10009b68      85c0           test eax, eax
│     │┌──< 0x10009b6a      750b           jne 0x10009b77
│     │││   0x10009b6c      ff1514b00010   call dword [sym.imp.KERNEL32.dll_GetLastError] ; 0x1000b014 ; DWORD GetLastError(void)
│     │││   0x10009b72      8945e4         mov dword [var_1ch], eax
│    ┌────< 0x10009b75      eb03           jmp 0x10009b7a
│    ││││   ; CODE XREF from fcn.10009ad6 @ 0x10009b6a(x)
│    ││└──> 0x10009b77      895de4         mov dword [var_1ch], ebx
│    ││ │   ; CODE XREF from fcn.10009ad6 @ 0x10009b75(x)
│    └────> 0x10009b7a      395de4         cmp dword [var_1ch], ebx
│     │┌──< 0x10009b7d      7419           je 0x10009b98
│     │││   0x10009b7f      e8bd7fffff     call fcn.10001b41
│     │││   0x10009b84      8b4de4         mov ecx, dword [var_1ch]
│     │││   0x10009b87      8908           mov dword [eax], ecx
│     │││   ; CODE XREF from fcn.10009ad6 @ 0x10009b56(x)
│     ││└─> 0x10009b89      e8a07fffff     call fcn.10001b2e
│     ││    0x10009b8e      c70009000000   mov dword [eax], 9
│     ││    0x10009b94      834de4ff       or dword [var_1ch], 0xffffffff ; [0xffffffff:4]=-1 ; -1
│     ││    ; CODE XREF from fcn.10009ad6 @ 0x10009b7d(x)
│     │└──> 0x10009b98      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294
│     │     0x10009b9f      e809000000     call fcn.10009bad
│     │     0x10009ba4      8b45e4         mov eax, dword [var_1ch]
│     │     ; CODE XREF from fcn.10009ad6 @ 0x10009af8(x)
│     └───> 0x10009ba7      e84da2ffff     call fcn.10003df9
└           0x10009bac      c3             ret
=== FUNCTION 0x10004c2c fcn.10004c2c ===
            ; CALL XREF from fcn.10007f1a @ 0x10007f60(x)
┌ 50: fcn.10004c2c (int32_t arg_8h, LPCRITICAL_SECTION lpCriticalSection);
│ `- args(sp[0x4..0x8])
│           0x10004c2c      8bff           mov edi, edi
│           0x10004c2e      55             push ebp
│           0x10004c2f      8bec           mov ebp, esp
│           0x10004c31      8b4508         mov eax, dword [arg_8h]
│           0x10004c34      83f814         cmp eax, 0x14               ; 20
│       ┌─< 0x10004c37      7d16           jge 0x10004c4f
│       │   0x10004c39      83c010         add eax, 0x10               ; 16
│       │   0x10004c3c      50             push eax
│       │   0x10004c3d      e8af100000     call fcn.10005cf1
│       │   0x10004c42      8b450c         mov eax, dword [lpCriticalSection]
│       │   0x10004c45      81480c0080..   or dword [eax + 0xc], 0x8000 ; [0x8000:4]=-1
│       │   0x10004c4c      59             pop ecx
│       │   0x10004c4d      5d             pop ebp
│       │   0x10004c4e      c3             ret
│       │   ; CODE XREF from fcn.10004c2c @ 0x10004c37(x)
│       └─> 0x10004c4f      8b450c         mov eax, dword [lpCriticalSection]
│           0x10004c52      83c020         add eax, 0x20               ; 32
│           0x10004c55      50             push eax                    ; LPCRITICAL_SECTION lpCriticalSection
│           0x10004c56      ff15c4b00010   call dword [sym.imp.KERNEL32.dll_EnterCriticalSection] ; 0x1000b0c4 ; "Z\xce" ; VOID EnterCriticalSection(LPCRITICAL_SECTION lpCriticalSection)
│           0x10004c5c      5d             pop ebp
└           0x10004c5d      c3             ret
=== FUNCTION 0x10007ed2 fcn.10007ed2 ===
            ; CALL XREFS from fcn.10007f1a @ 0x10007f83(x), 0x10007f9e(x)
┌ 72: fcn.10007ed2 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10007ed2      8bff           mov edi, edi
│           0x10007ed4      55             push ebp
│           0x10007ed5      8bec           mov ebp, esp
│           0x10007ed7      56             push esi
│           0x10007ed8      8b7508         mov esi, dword [arg_8h]
│           0x10007edb      85f6           test esi, esi
│       ┌─< 0x10007edd      7509           jne 0x10007ee8
│       │   0x10007edf      56             push esi
│       │   0x10007ee0      e835000000     call fcn.10007f1a
│       │   0x10007ee5      59             pop ecx
│      ┌──< 0x10007ee6      eb2f           jmp 0x10007f17
│      ││   ; CODE XREF from fcn.10007ed2 @ 0x10007edd(x)
│      │└─> 0x10007ee8      56             push esi
│      │    0x10007ee9      e87cffffff     call fcn.10007e6a
│      │    0x10007eee      59             pop ecx
│      │    0x10007eef      85c0           test eax, eax
│      │┌─< 0x10007ef1      7405           je 0x10007ef8
│      ││   0x10007ef3      83c8ff         or eax, 0xffffffff          ; -1
│     ┌───< 0x10007ef6      eb1f           jmp 0x10007f17
│     │││   ; CODE XREF from fcn.10007ed2 @ 0x10007ef1(x)
│     ││└─> 0x10007ef8      f7460c0040..   test dword [esi + 0xc], 0x4000
│     ││┌─< 0x10007eff      7414           je 0x10007f15
│     │││   0x10007f01      56             push esi
│     │││   0x10007f02      e8c2cdffff     call fcn.10004cc9
│     │││   0x10007f07      50             push eax
│     │││   0x10007f08      e8c91b0000     call fcn.10009ad6
│     │││   0x10007f0d      59             pop ecx
│     │││   0x10007f0e      f7d8           neg eax
│     │││   0x10007f10      59             pop ecx
│     │││   0x10007f11      1bc0           sbb eax, eax
│    ┌────< 0x10007f13      eb02           jmp 0x10007f17
│    ││││   ; CODE XREF from fcn.10007ed2 @ 0x10007eff(x)
│    │││└─> 0x10007f15      33c0           xor eax, eax
│    │││    ; CODE XREFS from fcn.10007ed2 @ 0x10007ee6(x), 0x10007ef6(x), 0x10007f13(x)
│    └└└──> 0x10007f17      5e             pop esi
│           0x10007f18      5d             pop ebp
└           0x10007f19      c3             ret
=== FUNCTION 0x10007fbc fcn.10007fbc ===
            ; CALL XREF from fcn.10007f1a @ 0x10007faf(x)
┌ 17: fcn.10007fbc ();
│           0x10007fbc      a184f90010     mov eax, dword [0x1000f984] ; [0x1000f984:4]=0
│           0x10007fc1      ff34b0         push dword [eax + esi*4]
│           0x10007fc4      56             push esi                    ; int32_t arg_8h
│           0x10007fc5      e8d0ccffff     call fcn.10004c9a
│           0x10007fca      59             pop ecx
│           0x10007fcb      59             pop ecx
└           0x10007fcc      c3             ret
=== FUNCTION 0x10004c9a fcn.10004c9a ===
            ; CALL XREF from fcn.10007fbc @ 0x10007fc5(x)
┌ 47: fcn.10004c9a (int32_t arg_8h, int32_t arg_ch);
│ `- args(sp[0x4..0x8])
│           0x10004c9a      8bff           mov edi, edi
│           0x10004c9c      55             push ebp
│           0x10004c9d      8bec           mov ebp, esp
│           0x10004c9f      8b4d08         mov ecx, dword [arg_8h]
│           0x10004ca2      83f914         cmp ecx, 0x14               ; 20
│           0x10004ca5      8b450c         mov eax, dword [arg_ch]
│       ┌─< 0x10004ca8      7d13           jge 0x10004cbd
│       │   0x10004caa      81600cff7f..   and dword [eax + 0xc], 0xffff7fff ; [0xffff7fff:4]=-1
│       │   0x10004cb1      83c110         add ecx, 0x10               ; 16
│       │   0x10004cb4      51             push ecx
│       │   0x10004cb5      e85d0f0000     call fcn.10005c17
│       │   0x10004cba      59             pop ecx
│       │   0x10004cbb      5d             pop ebp
│       │   0x10004cbc      c3             ret
│       │   ; CODE XREF from fcn.10004c9a @ 0x10004ca8(x)
│       └─> 0x10004cbd      83c020         add eax, 0x20               ; 32
│           0x10004cc0      50             push eax                    ; LPCRITICAL_SECTION lpCriticalSection
│           0x10004cc1      ff15c8b00010   call dword [sym.imp.KERNEL32.dll_LeaveCriticalSection] ; 0x1000b0c8 ; "r\xce" ; VOID LeaveCriticalSection(LPCRITICAL_SECTION lpCriticalSection)
│           0x10004cc7      5d             pop ebp
└           0x10004cc8      c3             ret
=== FUNCTION 0x10007feb fcn.10007feb ===
            ; CALL XREF from fcn.10007f1a @ 0x10007fd4(x)
┌ 9: fcn.10007feb ();
│           0x10007feb      6a01           push 1                      ; 1
│           0x10007fed      e825dcffff     call fcn.10005c17
│           0x10007ff2      59             pop ecx
└           0x10007ff3      c3             ret
=== FUNCTION 0x10009dc0 fcn.10009dc0 ===
        ╎   ; CALL XREFS from fcn.1000801d @ 0x10008112(x), 0x100081d1(x), 0x100082e7(x)
        ╎   ; CALL XREF from fcn.10008407 @ 0x100084ce(x)
        ╎   ; CALL XREF from fcn.10009c00 @ 0x10009ca2(x)
┌ 22: fcn.10009dc0 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│       ╎   0x10009dc0      51             push ecx
│       ╎   0x10009dc1      8d4c2408       lea ecx, [arg_8h]
│       ╎   0x10009dc5      2bc8           sub ecx, eax
│       ╎   0x10009dc7      83e10f         and ecx, 0xf                ; 15
│       ╎   0x10009dca      03c1           add eax, ecx
│       ╎   0x10009dcc      1bc9           sbb ecx, ecx
│       ╎   0x10009dce      0bc1           or eax, ecx
│       ╎   0x10009dd0      59             pop ecx
└       └─< 0x10009dd1      e9cadfffff     jmp fcn.10007da0
=== FUNCTION 0x10007ffd fcn.10007ffd ===
            ; CALL XREFS from fcn.1000801d @ 0x10008240(x), 0x10008249(x), 0x1000836b(x)
            ; CALL XREF from fcn.10008407 @ 0x1000852f(x)
            ; CALL XREF from fcn.10009c00 @ 0x10009d99(x)
┌ 32: fcn.10007ffd (LPCWCH arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10007ffd      8bff           mov edi, edi
│           0x10007fff      55             push ebp
│           0x10008000      8bec           mov ebp, esp
│           0x10008002      8b4508         mov eax, dword [arg_8h]
│           0x10008005      85c0           test eax, eax
│       ┌─< 0x10008007      7412           je 0x1000801b
│       │   0x10008009      83e808         sub eax, 8
│       │   0x1000800c      8138dddd0000   cmp dword [eax], 0xdddd
│      ┌──< 0x10008012      7507           jne 0x1000801b
│      ││   0x10008014      50             push eax
│      ││   0x10008015      e89bafffff     call fcn.10002fb5
│      ││   0x1000801a      59             pop ecx
│      ││   ; CODE XREFS from fcn.10007ffd @ 0x10008007(x), 0x10008012(x)
│      └└─> 0x1000801b      5d             pop ebp
└           0x1000801c      c3             ret
=== FUNCTION 0x10009bb7 fcn.10009bb7 ===
            ; CALL XREF from fcn.1000801d @ 0x1000827a(x)
            ; CALL XREF from fcn.10008407 @ 0x10008559(x)
┌ 73: fcn.10009bb7 (LCID Locale);
│ `- args(sp[0x4..0x4]) vars(3:sp[0x8..0x10])
│           0x10009bb7      8bff           mov edi, edi
│           0x10009bb9      55             push ebp
│           0x10009bba      8bec           mov ebp, esp
│           0x10009bbc      83ec0c         sub esp, 0xc
│           0x10009bbf      a100e00010     mov eax, dword [section..data] ; [0x1000e000:4]=0xbb40e64e ; "N\xe6@\xbb\xb1\x19\xbfD\x01"
│           0x10009bc4      33c5           xor eax, ebp
│           0x10009bc6      8945fc         mov dword [var_4h], eax
│           0x10009bc9      6a06           push 6                      ; 6 ; int cchData
│           0x10009bcb      8d45f4         lea eax, [lpLCData]
│           0x10009bce      50             push eax                    ; LPSTR lpLCData
│           0x10009bcf      6804100000     push 0x1004                 ; LCTYPE LCType
│           0x10009bd4      ff7508         push dword [Locale]         ; LCID Locale
│           0x10009bd7      c645fa00       mov byte [var_6h], 0
│           0x10009bdb      ff1518b10010   call dword [sym.imp.KERNEL32.dll_GetLocaleInfoA] ; 0x1000b118 ; int GetLocaleInfoA(LCID Locale, LCTYPE LCType, LPSTR lpLCData, int cchData)
│           0x10009be1      85c0           test eax, eax
│       ┌─< 0x10009be3      7505           jne 0x10009bea
│       │   0x10009be5      83c8ff         or eax, 0xffffffff          ; -1
│      ┌──< 0x10009be8      eb0a           jmp 0x10009bf4
│      ││   ; CODE XREF from fcn.10009bb7 @ 0x10009be3(x)
│      │└─> 0x10009bea      8d45f4         lea eax, [lpLCData]
│      │    0x10009bed      50             push eax                    ; int32_t arg_8h
│      │    0x10009bee      e8f9010000     call fcn.10009dec
│      │    0x10009bf3      59             pop ecx
│      │    ; CODE XREF from fcn.10009bb7 @ 0x10009be8(x)
│      └──> 0x10009bf4      8b4dfc         mov ecx, dword [var_4h]
│           0x10009bf7      33cd           xor ecx, ebp
│           0x10009bf9      e81677ffff     call fcn.10001314
│           0x10009bfe      c9             leave
└           0x10009bff      c3             ret
=== FUNCTION 0x10009c00 fcn.10009c00 ===
            ; CALL XREFS from fcn.1000801d @ 0x100082a5(x), 0x10008356(x)
            ; CALL XREF from fcn.10008407 @ 0x1000857a(x)
┌ 436: fcn.10009c00 (UINT arg_8h, UINT CodePage, int32_t arg_10h, signed int arg_14h, int32_t arg_18h, signed int arg_1ch);
│ `- args(sp[0x4..0x18]) vars(10:sp[0x8..0x44])
│           0x10009c00      8bff           mov edi, edi
│           0x10009c02      55             push ebp
│           0x10009c03      8bec           mov ebp, esp
│           0x10009c05      83ec34         sub esp, 0x34
│           0x10009c08      a100e00010     mov eax, dword [section..data] ; [0x1000e000:4]=0xbb40e64e ; "N\xe6@\xbb\xb1\x19\xbfD\x01"
│           0x10009c0d      33c5           xor eax, ebp
│           0x10009c0f      8945fc         mov dword [var_4h], eax
│           0x10009c12      8b4510         mov eax, dword [arg_10h]
│           0x10009c15      8b4d18         mov ecx, dword [arg_18h]
│           0x10009c18      8945d8         mov dword [var_28h], eax
│           0x10009c1b      8b4514         mov eax, dword [arg_14h]
│           0x10009c1e      53             push ebx
│           0x10009c1f      8945d0         mov dword [var_30h], eax
│           0x10009c22      8b00           mov eax, dword [eax]
│           0x10009c24      56             push esi
│           0x10009c25      8945dc         mov dword [var_24h], eax
│           0x10009c28      8b4508         mov eax, dword [arg_8h]
│           0x10009c2b      57             push edi
│           0x10009c2c      33ff           xor edi, edi
│           0x10009c2e      894dcc         mov dword [var_34h], ecx
│           0x10009c31      897de0         mov dword [var_20h], edi
│           0x10009c34      897dd4         mov dword [var_2ch], edi
│           0x10009c37      3b450c         cmp eax, dword [CodePage]
│       ┌─< 0x10009c3a      0f845f010000   je 0x10009d9f
│       │   0x10009c40      8b35ccb00010   mov esi, dword [sym.imp.KERNEL32.dll_GetCPInfo] ; [0x1000b0cc:4]=0xce8a reloc.KERNEL32.dll_GetCPInfo
│       │   0x10009c46      8d4de8         lea ecx, [var_18h]
│       │   0x10009c49      51             push ecx
│       │   0x10009c4a      50             push eax
│       │   0x10009c4b      ffd6           call esi
│       │   0x10009c4d      8b1ddcb00010   mov ebx, dword [sym.imp.KERNEL32.dll_MultiByteToWideChar] ; [0x1000b0dc:4]=0xcebe reloc.KERNEL32.dll_MultiByteToWideChar
│       │   0x10009c53      85c0           test eax, eax
│      ┌──< 0x10009c55      745e           je 0x10009cb5
│      ││   0x10009c57      837de801       cmp dword [var_18h], 1
│     ┌───< 0x10009c5b      7558           jne 0x10009cb5
│     │││   0x10009c5d      8d45e8         lea eax, [var_18h]
│     │││   0x10009c60      50             push eax
│     │││   0x10009c61      ff750c         push dword [CodePage]
│     │││   0x10009c64      ffd6           call esi
│     │││   0x10009c66      85c0           test eax, eax
│    ┌────< 0x10009c68      744b           je 0x10009cb5
│    ││││   0x10009c6a      837de801       cmp dword [var_18h], 1
│   ┌─────< 0x10009c6e      7545           jne 0x10009cb5
│   │││││   0x10009c70      8b75dc         mov esi, dword [var_24h]
│   │││││   0x10009c73      c745d40100..   mov dword [var_2ch], 1
│   │││││   0x10009c7a      83feff         cmp esi, 0xffffffff
│  ┌──────< 0x10009c7d      750c           jne 0x10009c8b
│  ││││││   0x10009c7f      ff75d8         push dword [var_28h]
│  ││││││   0x10009c82      e849bcffff     call fcn.100058d0
│  ││││││   0x10009c87      8bf0           mov esi, eax
│  ││││││   0x10009c89      59             pop ecx
│  ││││││   0x10009c8a      46             inc esi
│  ││││││   ; CODE XREF from fcn.10009c00 @ 0x10009c7d(x)
│  └──────> 0x10009c8b      3bf7           cmp esi, edi
│   │││││   ; CODE XREF from fcn.10009c00 @ 0x10009cc8(x)
│ ┌┌──────> 0x10009c8d      7e5b           jle 0x10009cea
│ │╎│││││   0x10009c8f      81fef0ffff7f   cmp esi, 0x7ffffff0
│ ────────< 0x10009c95      7753           ja 0x10009cea
│ │╎│││││   0x10009c97      8d443608       lea eax, [esi + esi + 8]
│ │╎│││││   0x10009c9b      3d00040000     cmp eax, 0x400              ; 1024
│ ────────< 0x10009ca0      772f           ja 0x10009cd1
│ │╎│││││   0x10009ca2      e819010000     call fcn.10009dc0
│ │╎│││││   0x10009ca7      8bc4           mov eax, esp
│ │╎│││││   0x10009ca9      3bc7           cmp eax, edi
│ ────────< 0x10009cab      7438           je 0x10009ce5
│ │╎│││││   0x10009cad      c700cccc0000   mov dword [eax], reloc.KERNEL32.dll_GetFileType ; [0xcccc:4]=-1
│ ────────< 0x10009cb3      eb2d           jmp 0x10009ce2
│ │╎│││││   ; CODE XREFS from fcn.10009c00 @ 0x10009c55(x), 0x10009c5b(x), 0x10009c68(x), 0x10009c6e(x)
│ │╎└└└└──> 0x10009cb5      57             push edi
│ │╎    │   0x10009cb6      57             push edi
│ │╎    │   0x10009cb7      ff75dc         push dword [var_24h]
│ │╎    │   0x10009cba      ff75d8         push dword [var_28h]
│ │╎    │   0x10009cbd      6a01           push 1                      ; 1
│ │╎    │   0x10009cbf      ff7508         push dword [arg_8h]
│ │╎    │   0x10009cc2      ffd3           call ebx
│ │╎    │   0x10009cc4      8bf0           mov esi, eax
│ │╎    │   0x10009cc6      3bf7           cmp esi, edi
│ │└──────< 0x10009cc8      75c3           jne 0x10009c8d
│ │     │   ; CODE XREF from fcn.10009c00 @ 0x10009cf0(x)
│ │    ┌──> 0x10009cca      33c0           xor eax, eax
│ │   ┌───< 0x10009ccc      e9d1000000     jmp 0x10009da2
│ │   │╎│   ; CODE XREF from fcn.10009c00 @ 0x10009ca0(x)
│ ────────> 0x10009cd1      50             push eax
│ │   │╎│   0x10009cd2      e860cbffff     call fcn.10006837
│ │   │╎│   0x10009cd7      59             pop ecx
│ │   │╎│   0x10009cd8      3bc7           cmp eax, edi
│ │  ┌────< 0x10009cda      7409           je 0x10009ce5
│ │  ││╎│   0x10009cdc      c700dddd0000   mov dword [eax], 0xdddd     ; [0xdddd:4]=-1
│ │  ││╎│   ; CODE XREF from fcn.10009c00 @ 0x10009cb3(x)
│ ────────> 0x10009ce2      83c008         add eax, 8
│ │  ││╎│   ; CODE XREFS from fcn.10009c00 @ 0x10009cab(x), 0x10009cda(x)
│ ───└────> 0x10009ce5      8945e4         mov dword [lpWideCharStr], eax
│ │  ┌────< 0x10009ce8      eb03           jmp 0x10009ced
│ │  ││╎│   ; CODE XREFS from fcn.10009c00 @ 0x10009c8d(x), 0x10009c95(x)
│ └───────> 0x10009cea      897de4         mov dword [lpWideCharStr], edi
│    ││╎│   ; CODE XREF from fcn.10009c00 @ 0x10009ce8(x)
│    └────> 0x10009ced      397de4         cmp dword [lpWideCharStr], edi
│     │└──< 0x10009cf0      74d8           je 0x10009cca
│     │ │   0x10009cf2      8d0436         lea eax, [esi + esi]
│     │ │   0x10009cf5      50             push eax
│     │ │   0x10009cf6      57             push edi
│     │ │   0x10009cf7      ff75e4         push dword [lpWideCharStr]
│     │ │   0x10009cfa      e841a3ffff     call fcn.10004040
│     │ │   0x10009cff      83c40c         add esp, 0xc
│     │ │   0x10009d02      56             push esi
│     │ │   0x10009d03      ff75e4         push dword [lpWideCharStr]
│     │ │   0x10009d06      ff75dc         push dword [var_24h]
│     │ │   0x10009d09      ff75d8         push dword [var_28h]
│     │ │   0x10009d0c      6a01           push 1                      ; 1
│     │ │   0x10009d0e      ff7508         push dword [arg_8h]
│     │ │   0x10009d11      ffd3           call ebx
│     │ │   0x10009d13      85c0           test eax, eax
│     │┌──< 0x10009d15      747f           je 0x10009d96
│     │││   0x10009d17      8b5dcc         mov ebx, dword [var_34h]
│     │││   0x10009d1a      3bdf           cmp ebx, edi
│    ┌────< 0x10009d1c      741d           je 0x10009d3b
│    ││││   0x10009d1e      57             push edi
│    ││││   0x10009d1f      57             push edi
│    ││││   0x10009d20      ff751c         push dword [arg_1ch]
│    ││││   0x10009d23      53             push ebx
│    ││││   0x10009d24      56             push esi
│    ││││   0x10009d25      ff75e4         push dword [lpWideCharStr]  ; LPCWCH lpWideCharStr
│    ││││   0x10009d28      57             push edi                    ; DWORD dwFlags
│    ││││   0x10009d29      ff750c         push dword [CodePage]       ; UINT CodePage
│    ││││   0x10009d2c      ff1594b00010   call dword [sym.imp.KERNEL32.dll_WideCharToMultiByte] ; 0x1000b094 ; "f\xcd" ; int WideCharToMultiByte(UINT CodePage, DWORD dwFlags, LPCWCH lpWideCharStr, int cchWideChar, LPSTR lpMultiByteStr, int cbMultiByte, LPCCH lpDefaultChar, LPBOOL lpUsedDefaultChar)
│    ││││   0x10009d32      85c0           test eax, eax
│   ┌─────< 0x10009d34      7460           je 0x10009d96
│   │││││   0x10009d36      895de0         mov dword [var_20h], ebx
│  ┌──────< 0x10009d39      eb5b           jmp 0x10009d96
│  ││││││   ; CODE XREF from fcn.10009c00 @ 0x10009d1c(x)
│  ││└────> 0x10009d3b      8b1d94b00010   mov ebx, dword [sym.imp.KERNEL32.dll_WideCharToMultiByte] ; [0x1000b094:4]=0xcd66 reloc.KERNEL32.dll_WideCharToMultiByte ; "f\xcd"
│  ││ │││   0x10009d41      397dd4         cmp dword [var_2ch], edi
│  ││┌────< 0x10009d44      7514           jne 0x10009d5a
│  ││││││   0x10009d46      57             push edi
│  ││││││   0x10009d47      57             push edi
│  ││││││   0x10009d48      57             push edi
│  ││││││   0x10009d49      57             push edi
│  ││││││   0x10009d4a      56             push esi
│  ││││││   0x10009d4b      ff75e4         push dword [lpWideCharStr]
│  ││││││   0x10009d4e      57             push edi
│  ││││││   0x10009d4f      ff750c         push dword [CodePage]
│  ││││││   0x10009d52      ffd3           call ebx
│  ││││││   0x10009d54      8bf0           mov esi, eax
│  ││││││   0x10009d56      3bf7           cmp esi, edi
│ ┌───────< 0x10009d58      743c           je 0x10009d96
│ │││││││   ; CODE XREF from fcn.10009c00 @ 0x10009d44(x)
│ │││└────> 0x10009d5a      56             push esi
│ │││ │││   0x10009d5b      6a01           push 1                      ; 1
│ │││ │││   0x10009d5d      e82693ffff     call fcn.10003088
│ │││ │││   0x10009d62      59             pop ecx
│ │││ │││   0x10009d63      59             pop ecx
│ │││ │││   0x10009d64      8945e0         mov dword [var_20h], eax
│ │││ │││   0x10009d67      3bc7           cmp eax, edi
│ │││┌────< 0x10009d69      742b           je 0x10009d96
│ │││││││   0x10009d6b      57             push edi
│ │││││││   0x10009d6c      57             push edi
│ │││││││   0x10009d6d      56             push esi
│ │││││││   0x10009d6e      50             push eax
│ │││││││   0x10009d6f      56             push esi
│ │││││││   0x10009d70      ff75e4         push dword [lpWideCharStr]
│ │││││││   0x10009d73      57             push edi
│ │││││││   0x10009d74      ff750c         push dword [CodePage]
│ │││││││   0x10009d77      ffd3           call ebx
│ │││││││   0x10009d79      3bc7           cmp eax, edi
│ ────────< 0x10009d7b      750e           jne 0x10009d8b
│ │││││││   0x10009d7d      ff75e0         push dword [var_20h]
│ │││││││   0x10009d80      e83092ffff     call fcn.10002fb5
│ │││││││   0x10009d85      59             pop ecx
│ │││││││   0x10009d86      897de0         mov dword [var_20h], edi
│ ────────< 0x10009d89      eb0b           jmp 0x10009d96
│ │││││││   ; CODE XREF from fcn.10009c00 @ 0x10009d7b(x)
│ ────────> 0x10009d8b      837ddcff       cmp dword [var_24h], 0xffffffff
│ ────────< 0x10009d8f      7405           je 0x10009d96
│ │││││││   0x10009d91      8b4dd0         mov ecx, dword [var_30h]
│ │││││││   0x10009d94      8901           mov dword [ecx], eax
│ │││││││   ; XREFS: CODE 0x10009d15  CODE 0x10009d34  CODE 0x10009d39  
│ │││││││   ; XREFS: CODE 0x10009d58  CODE 0x10009d69  CODE 0x10009d89  
│ │││││││   ; XREFS: CODE 0x10009d8f  
│ └└└└─└──> 0x10009d96      ff75e4         push dword [lpWideCharStr]
│     │ │   0x10009d99      e85fe2ffff     call fcn.10007ffd
│     │ │   0x10009d9e      59             pop ecx
│     │ │   ; CODE XREF from fcn.10009c00 @ 0x10009c3a(x)
│     │ └─> 0x10009d9f      8b45e0         mov eax, dword [var_20h]
│     │     ; CODE XREF from fcn.10009c00 @ 0x10009ccc(x)
│     └───> 0x10009da2      8d65c0         lea esp, [var_40h]
│           0x10009da5      5f             pop edi
│           0x10009da6      5e             pop esi
│           0x10009da7      5b             pop ebx
│           0x10009da8      8b4dfc         mov ecx, dword [var_4h]
│           0x10009dab      33cd           xor ecx, ebp
│           0x10009dad      e86275ffff     call fcn.10001314
│           0x10009db2      c9             leave
└           0x10009db3      c3             ret
=== FUNCTION 0x10009e02 fcn.10009e02 ===
            ; CALL XREF from fcn.10008db6 @ 0x10008e39(x)
┌ 184: fcn.10009e02 (int32_t arg_8h, int32_t arg_ch, int32_t arg_10h);
│ `- args(sp[0x4..0xc]) vars(7:sp[0x8..0x1c])
│           0x10009e02      8bff           mov edi, edi
│           0x10009e04      55             push ebp
│           0x10009e05      8bec           mov ebp, esp
│           0x10009e07      83ec18         sub esp, 0x18
│           0x10009e0a      53             push ebx
│           0x10009e0b      ff7510         push dword [arg_10h]
│           0x10009e0e      8d4de8         lea ecx, [var_18h]
│           0x10009e11      e8c57effff     call fcn.10001cdb
│           0x10009e16      8b5d08         mov ebx, dword [arg_8h]
│           0x10009e19      8d4301         lea eax, [ebx + 1]
│           0x10009e1c      3d00010000     cmp eax, 0x100              ; 256
│       ┌─< 0x10009e21      770f           ja 0x10009e32
│       │   0x10009e23      8b45e8         mov eax, dword [var_18h]
│       │   0x10009e26      8b80c8000000   mov eax, dword [eax + 0xc8]
│       │   0x10009e2c      0fb70458       movzx eax, word [eax + ebx*2]
│      ┌──< 0x10009e30      eb75           jmp 0x10009ea7
│      ││   ; CODE XREF from fcn.10009e02 @ 0x10009e21(x)
│      │└─> 0x10009e32      895d08         mov dword [arg_8h], ebx
│      │    0x10009e35      c17d0808       sar dword [arg_8h], 8
│      │    0x10009e39      8d45e8         lea eax, [var_18h]
│      │    0x10009e3c      50             push eax
│      │    0x10009e3d      8b4508         mov eax, dword [arg_8h]
│      │    0x10009e40      25ff000000     and eax, 0xff               ; 255
│      │    0x10009e45      50             push eax
│      │    0x10009e46      e841bcffff     call fcn.10005a8c
│      │    0x10009e4b      59             pop ecx
│      │    0x10009e4c      59             pop ecx
│      │    0x10009e4d      85c0           test eax, eax
│      │┌─< 0x10009e4f      7412           je 0x10009e63
│      ││   0x10009e51      8a4508         mov al, byte [arg_8h]
│      ││   0x10009e54      6a02           push 2                      ; 2
│      ││   0x10009e56      8845f8         mov byte [var_8h], al
│      ││   0x10009e59      885df9         mov byte [var_7h], bl
│      ││   0x10009e5c      c645fa00       mov byte [var_6h], 0
│      ││   0x10009e60      59             pop ecx
│     ┌───< 0x10009e61      eb0a           jmp 0x10009e6d
│     │││   ; CODE XREF from fcn.10009e02 @ 0x10009e4f(x)
│     ││└─> 0x10009e63      33c9           xor ecx, ecx
│     ││    0x10009e65      885df8         mov byte [var_8h], bl
│     ││    0x10009e68      c645f900       mov byte [var_7h], 0
│     ││    0x10009e6c      41             inc ecx
│     ││    ; CODE XREF from fcn.10009e02 @ 0x10009e61(x)
│     └───> 0x10009e6d      8b45e8         mov eax, dword [var_18h]
│      │    0x10009e70      6a01           push 1                      ; 1
│      │    0x10009e72      ff7014         push dword [eax + 0x14]
│      │    0x10009e75      ff7004         push dword [eax + 4]
│      │    0x10009e78      8d45fc         lea eax, [var_4h]
│      │    0x10009e7b      50             push eax
│      │    0x10009e7c      51             push ecx
│      │    0x10009e7d      8d45f8         lea eax, [var_8h]
│      │    0x10009e80      50             push eax
│      │    0x10009e81      8d45e8         lea eax, [var_18h]
│      │    0x10009e84      6a01           push 1                      ; 1
│      │    0x10009e86      50             push eax
│      │    0x10009e87      e835e7ffff     call fcn.100085c1
│      │    0x10009e8c      83c420         add esp, 0x20
│      │    0x10009e8f      85c0           test eax, eax
│      │┌─< 0x10009e91      7510           jne 0x10009ea3
│      ││   0x10009e93      3845f4         cmp byte [var_ch], al
│     ┌───< 0x10009e96      7407           je 0x10009e9f
│     │││   0x10009e98      8b45f0         mov eax, dword [var_10h]
│     │││   0x10009e9b      836070fd       and dword [eax + 0x70], 0xfffffffd ; [0xfffffffd:4]=-1 ; 4294967293
│     │││   ; CODE XREF from fcn.10009e02 @ 0x10009e96(x)
│     └───> 0x10009e9f      33c0           xor eax, eax
│     ┌───< 0x10009ea1      eb14           jmp 0x10009eb7
│     │││   ; CODE XREF from fcn.10009e02 @ 0x10009e91(x)
│     ││└─> 0x10009ea3      0fb745fc       movzx eax, word [var_4h]
│     ││    ; CODE XREF from fcn.10009e02 @ 0x10009e30(x)
│     │└──> 0x10009ea7      23450c         and eax, dword [arg_ch]
│     │     0x10009eaa      807df400       cmp byte [var_ch], 0
│     │ ┌─< 0x10009eae      7407           je 0x10009eb7
│     │ │   0x10009eb0      8b4df0         mov ecx, dword [var_10h]
│     │ │   0x10009eb3      836170fd       and dword [ecx + 0x70], 0xfffffffd ; [0xfffffffd:4]=-1 ; 4294967293
│     │ │   ; CODE XREFS from fcn.10009e02 @ 0x10009ea1(x), 0x10009eae(x)
│     └─└─> 0x10009eb7      5b             pop ebx
│           0x10009eb8      c9             leave
└           0x10009eb9      c3             ret
=== FUNCTION 0x10008db6 fcn.10008db6 ===
            ; CALL XREF from fcn.10008fe6 @ 0x10009007(x)
┌ 559: fcn.10008db6 (int32_t arg_8h, int32_t arg_ch, uint32_t arg_10h, signed int arg_14h, int32_t arg_18h);
│ `- args(sp[0x4..0x14]) vars(4:sp[0x8..0x18])
│           0x10008db6      8bff           mov edi, edi
│           0x10008db8      55             push ebp
│           0x10008db9      8bec           mov ebp, esp
│           0x10008dbb      83ec14         sub esp, 0x14
│           0x10008dbe      56             push esi
│           0x10008dbf      57             push edi
│           0x10008dc0      ff7508         push dword [arg_8h]
│           0x10008dc3      8d4dec         lea ecx, [var_14h]
│           0x10008dc6      e8108fffff     call fcn.10001cdb
│           0x10008dcb      8b4510         mov eax, dword [arg_10h]
│           0x10008dce      8b750c         mov esi, dword [arg_ch]
│           0x10008dd1      33ff           xor edi, edi
│           0x10008dd3      3bc7           cmp eax, edi
│       ┌─< 0x10008dd5      7402           je 0x10008dd9
│       │   0x10008dd7      8930           mov dword [eax], esi
│       │   ; CODE XREF from fcn.10008db6 @ 0x10008dd5(x)
│       └─> 0x10008dd9      3bf7           cmp esi, edi
│       ┌─< 0x10008ddb      752c           jne 0x10008e09
│       │   ; CODE XREFS from fcn.10008db6 @ 0x10008e12(x), 0x10008e18(x)
│     ┌┌──> 0x10008ddd      e84c8dffff     call fcn.10001b2e
│     ╎╎│   0x10008de2      57             push edi
│     ╎╎│   0x10008de3      57             push edi
│     ╎╎│   0x10008de4      57             push edi
│     ╎╎│   0x10008de5      57             push edi
│     ╎╎│   0x10008de6      57             push edi
│     ╎╎│   0x10008de7      c70016000000   mov dword [eax], 0x16       ; [0x16:4]=-1 ; 22
│     ╎╎│   0x10008ded      e8d48cffff     call fcn.10001ac6
│     ╎╎│   0x10008df2      83c414         add esp, 0x14
│     ╎╎│   0x10008df5      807df800       cmp byte [var_8h], 0
│    ┌────< 0x10008df9      7407           je 0x10008e02
│    │╎╎│   0x10008dfb      8b45f4         mov eax, dword [var_ch]
│    │╎╎│   0x10008dfe      836070fd       and dword [eax + 0x70], 0xfffffffd ; [0xfffffffd:4]=-1 ; 4294967293
│    │╎╎│   ; CODE XREF from fcn.10008db6 @ 0x10008df9(x)
│    └────> 0x10008e02      33c0           xor eax, eax
│    ┌────< 0x10008e04      e9d8010000     jmp 0x10008fe1
│    │╎╎│   ; CODE XREF from fcn.10008db6 @ 0x10008ddb(x)
│    │╎╎└─> 0x10008e09      397d14         cmp dword [arg_14h], edi
│    │╎╎┌─< 0x10008e0c      740c           je 0x10008e1a
│    │╎╎│   0x10008e0e      837d1402       cmp dword [arg_14h], 2
│    │└───< 0x10008e12      7cc9           jl 0x10008ddd
│    │ ╎│   0x10008e14      837d1424       cmp dword [arg_14h], 0x24   ; '$'
│    │ └──< 0x10008e18      7fc3           jg 0x10008ddd
│    │  │   ; CODE XREF from fcn.10008db6 @ 0x10008e0c(x)
│    │  └─> 0x10008e1a      8b4dec         mov ecx, dword [var_14h]
│    │      0x10008e1d      53             push ebx
│    │      0x10008e1e      8a1e           mov bl, byte [esi]
│    │      0x10008e20      897dfc         mov dword [var_4h], edi
│    │      0x10008e23      8d7e01         lea edi, [esi + 1]
│    │      ; CODE XREF from fcn.10008db6 @ 0x10008e5d(x)
│    │  ┌─> 0x10008e26      83b9ac0000..   cmp dword [ecx + 0xac], 1
│    │ ┌──< 0x10008e2d      7e17           jle 0x10008e46
│    │ │╎   0x10008e2f      8d45ec         lea eax, [var_14h]
│    │ │╎   0x10008e32      50             push eax
│    │ │╎   0x10008e33      0fb6c3         movzx eax, bl
│    │ │╎   0x10008e36      6a08           push 8                      ; 8
│    │ │╎   0x10008e38      50             push eax
│    │ │╎   0x10008e39      e8c40f0000     call fcn.10009e02
│    │ │╎   0x10008e3e      8b4dec         mov ecx, dword [var_14h]
│    │ │╎   0x10008e41      83c40c         add esp, 0xc
│    │┌───< 0x10008e44      eb10           jmp 0x10008e56
│    │││╎   ; CODE XREF from fcn.10008db6 @ 0x10008e2d(x)
│    ││└──> 0x10008e46      8b91c8000000   mov edx, dword [ecx + 0xc8]
│    ││ ╎   0x10008e4c      0fb6c3         movzx eax, bl
│    ││ ╎   0x10008e4f      0fb70442       movzx eax, word [edx + eax*2]
│    ││ ╎   0x10008e53      83e008         and eax, 8
│    ││ ╎   ; CODE XREF from fcn.10008db6 @ 0x10008e44(x)
│    │└───> 0x10008e56      85c0           test eax, eax
│    │ ┌──< 0x10008e58      7405           je 0x10008e5f
│    │ │╎   0x10008e5a      8a1f           mov bl, byte [edi]
│    │ │╎   0x10008e5c      47             inc edi
│    │ │└─< 0x10008e5d      ebc7           jmp 0x10008e26
│    │ │    ; CODE XREF from fcn.10008db6 @ 0x10008e58(x)
│    │ └──> 0x10008e5f      80fb2d         cmp bl, 0x2d                ; '-' ; 45
│    │  ┌─< 0x10008e62      7506           jne 0x10008e6a
│    │  │   0x10008e64      834d1802       or dword [arg_18h], 2
│    │ ┌──< 0x10008e68      eb05           jmp 0x10008e6f
│    │ ││   ; CODE XREF from fcn.10008db6 @ 0x10008e62(x)
│    │ │└─> 0x10008e6a      80fb2b         cmp bl, 0x2b                ; '+' ; 43
│    │ │┌─< 0x10008e6d      7503           jne 0x10008e72
│    │ ││   ; CODE XREF from fcn.10008db6 @ 0x10008e68(x)
│    │ └──> 0x10008e6f      8a1f           mov bl, byte [edi]
│    │  │   0x10008e71      47             inc edi
│    │  │   ; CODE XREF from fcn.10008db6 @ 0x10008e6d(x)
│    │  └─> 0x10008e72      8b4514         mov eax, dword [arg_14h]
│    │      0x10008e75      85c0           test eax, eax
│    │  ┌─< 0x10008e77      0f8c4b010000   jl 0x10008fc8
│    │  │   0x10008e7d      83f801         cmp eax, 1                  ; 1
│    │ ┌──< 0x10008e80      0f8442010000   je 0x10008fc8
│    │ ││   0x10008e86      83f824         cmp eax, 0x24               ; '$' ; 36
│    │┌───< 0x10008e89      0f8f39010000   jg 0x10008fc8
│    ││││   0x10008e8f      85c0           test eax, eax
│   ┌─────< 0x10008e91      752a           jne 0x10008ebd
│   │││││   0x10008e93      80fb30         cmp bl, 0x30                ; '0' ; 48
│  ┌──────< 0x10008e96      7409           je 0x10008ea1
│  ││││││   0x10008e98      c745140a00..   mov dword [arg_14h], 0xa
│ ┌───────< 0x10008e9f      eb34           jmp 0x10008ed5
│ │││││││   ; CODE XREF from fcn.10008db6 @ 0x10008e96(x)
│ │└──────> 0x10008ea1      8a07           mov al, byte [edi]
│ │ │││││   0x10008ea3      3c78           cmp al, 0x78                ; 'x' ; 120
│ │┌──────< 0x10008ea5      740d           je 0x10008eb4
│ │││││││   0x10008ea7      3c58           cmp al, 0x58                ; 'X' ; 88
│ ────────< 0x10008ea9      7409           je 0x10008eb4
│ │││││││   0x10008eab      c745140800..   mov dword [arg_14h], 8
│ ────────< 0x10008eb2      eb21           jmp 0x10008ed5
│ │││││││   ; CODE XREFS from fcn.10008db6 @ 0x10008ea5(x), 0x10008ea9(x)
│ ─└──────> 0x10008eb4      c745141000..   mov dword [arg_14h], 0x10   ; 16
│ │┌──────< 0x10008ebb      eb0a           jmp 0x10008ec7
│ │││││││   ; CODE XREF from fcn.10008db6 @ 0x10008e91(x)
│ ││└─────> 0x10008ebd      83f810         cmp eax, 0x10               ; 16
│ ││┌─────< 0x10008ec0      7513           jne 0x10008ed5
│ │││││││   0x10008ec2      80fb30         cmp bl, 0x30                ; '0' ; 48
│ ────────< 0x10008ec5      750e           jne 0x10008ed5
│ │││││││   ; CODE XREF from fcn.10008db6 @ 0x10008ebb(x)
│ │└──────> 0x10008ec7      8a07           mov al, byte [edi]
│ │ │││││   0x10008ec9      3c78           cmp al, 0x78                ; 'x' ; 120
│ │┌──────< 0x10008ecb      7404           je 0x10008ed1
│ │││││││   0x10008ecd      3c58           cmp al, 0x58                ; 'X' ; 88
│ ────────< 0x10008ecf      7504           jne 0x10008ed5
│ │││││││   ; CODE XREF from fcn.10008db6 @ 0x10008ecb(x)
│ │└──────> 0x10008ed1      47             inc edi
│ │ │││││   0x10008ed2      8a1f           mov bl, byte [edi]
│ │ │││││   0x10008ed4      47             inc edi
│ │ │││││   ; CODE XREFS from fcn.10008db6 @ 0x10008e9f(x), 0x10008eb2(x), 0x10008ec0(x), 0x10008ec5(x), 0x10008ecf(x)
│ └─└─────> 0x10008ed5      8bb1c8000000   mov esi, dword [ecx + 0xc8]
│    ││││   0x10008edb      b8ffffffff     mov eax, 0xffffffff         ; -1
│    ││││   0x10008ee0      33d2           xor edx, edx
│    ││││   0x10008ee2      f77514         div dword [arg_14h]
│    ││││   ; CODE XREF from fcn.10008db6 @ 0x10008f58(x)
│   ┌─────> 0x10008ee5      0fb6cb         movzx ecx, bl
│   ╎││││   0x10008ee8      0fb70c4e       movzx ecx, word [esi + ecx*2]
│   ╎││││   0x10008eec      f6c104         test cl, 4                  ; 4
│  ┌──────< 0x10008eef      7408           je 0x10008ef9
│  │╎││││   0x10008ef1      0fbecb         movsx ecx, bl
│  │╎││││   0x10008ef4      83e930         sub ecx, 0x30               ; 48
│ ┌───────< 0x10008ef7      eb1b           jmp 0x10008f14
│ ││╎││││   ; CODE XREF from fcn.10008db6 @ 0x10008eef(x)
│ │└──────> 0x10008ef9      f7c103010000   test ecx, 0x103             ; 259
│ │┌──────< 0x10008eff      7431           je 0x10008f32
│ ││╎││││   0x10008f01      8acb           mov cl, bl
│ ││╎││││   0x10008f03      80e961         sub cl, 0x61                ; 97
│ ││╎││││   0x10008f06      80f919         cmp cl, 0x19                ; 25
│ ││╎││││   0x10008f09      0fbecb         movsx ecx, bl
│ ────────< 0x10008f0c      7703           ja 0x10008f11
│ ││╎││││   0x10008f0e      83e920         sub ecx, 0x20               ; 32
│ ││╎││││   ; CODE XREF from fcn.10008db6 @ 0x10008f0c(x)
│ ────────> 0x10008f11      83c1c9         add ecx, 0xffffffc9
│ ││╎││││   ; CODE XREF from fcn.10008db6 @ 0x10008ef7(x)
│ └───────> 0x10008f14      3b4d14         cmp ecx, dword [arg_14h]
│ ┌───────< 0x10008f17      7319           jae 0x10008f32
│ ││╎││││   0x10008f19      834d1808       or dword [arg_18h], 8
│ ││╎││││   0x10008f1d      3945fc         cmp dword [var_4h], eax
│ ────────< 0x10008f20      7227           jb 0x10008f49
│ ────────< 0x10008f22      7504           jne 0x10008f28
│ ││╎││││   0x10008f24      3bca           cmp ecx, edx
│ ────────< 0x10008f26      7621           jbe 0x10008f49
│ ││╎││││   ; CODE XREF from fcn.10008db6 @ 0x10008f22(x)
│ ────────> 0x10008f28      834d1804       or dword [arg_18h], 4
│ ││╎││││   0x10008f2c      837d1000       cmp dword [arg_10h], 0
│ ────────< 0x10008f30      7523           jne 0x10008f55
│ ││╎││││   ; CODE XREFS from fcn.10008db6 @ 0x10008eff(x), 0x10008f17(x)
│ └└──────> 0x10008f32      8b4518         mov eax, dword [arg_18h]
│   ╎││││   0x10008f35      4f             dec edi
│   ╎││││   0x10008f36      a808           test al, 8                  ; 8
│  ┌──────< 0x10008f38      7520           jne 0x10008f5a
│  │╎││││   0x10008f3a      837d1000       cmp dword [arg_10h], 0
│ ┌───────< 0x10008f3e      7403           je 0x10008f43
│ ││╎││││   0x10008f40      8b7d0c         mov edi, dword [arg_ch]
│ ││╎││││   ; CODE XREF from fcn.10008db6 @ 0x10008f3e(x)
│ └───────> 0x10008f43      8365fc00       and dword [var_4h], 0
│ ┌───────< 0x10008f47      eb5b           jmp 0x10008fa4
│ ││╎││││   ; CODE XREFS from fcn.10008db6 @ 0x10008f20(x), 0x10008f26(x)
│ ────────> 0x10008f49      8b5dfc         mov ebx, dword [var_4h]
│ ││╎││││   0x10008f4c      0faf5d14       imul ebx, dword [arg_14h]
│ ││╎││││   0x10008f50      03d9           add ebx, ecx
│ ││╎││││   0x10008f52      895dfc         mov dword [var_4h], ebx
│ ││╎││││   ; CODE XREF from fcn.10008db6 @ 0x10008f30(x)
│ ────────> 0x10008f55      8a1f           mov bl, byte [edi]
│ ││╎││││   0x10008f57      47             inc edi
│ ││└─────< 0x10008f58      eb8b           jmp 0x10008ee5
│ ││ ││││   ; CODE XREF from fcn.10008db6 @ 0x10008f38(x)
│ │└──────> 0x10008f5a      beffffff7f     mov esi, 0x7fffffff
│ │  ││││   0x10008f5f      a804           test al, 4                  ; 4
│ │ ┌─────< 0x10008f61      751b           jne 0x10008f7e
│ │ │││││   0x10008f63      a801           test al, 1                  ; 1
│ │┌──────< 0x10008f65      753d           jne 0x10008fa4
│ │││││││   0x10008f67      83e002         and eax, 2
│ ────────< 0x10008f6a      7409           je 0x10008f75
│ │││││││   0x10008f6c      817dfc0000..   cmp dword [var_4h], 0x80000000
│ ────────< 0x10008f73      7709           ja 0x10008f7e
│ │││││││   ; CODE XREF from fcn.10008db6 @ 0x10008f6a(x)
│ ────────> 0x10008f75      85c0           test eax, eax
│ ────────< 0x10008f77      752b           jne 0x10008fa4
│ │││││││   0x10008f79      3975fc         cmp dword [var_4h], esi
│ ────────< 0x10008f7c      7626           jbe 0x10008fa4
│ │││││││   ; CODE XREFS from fcn.10008db6 @ 0x10008f61(x), 0x10008f73(x)
│ ──└─────> 0x10008f7e      e8ab8bffff     call fcn.10001b2e
│ ││ ││││   0x10008f83      f6451801       test byte [arg_18h], 1
│ ││ ││││   0x10008f87      c70022000000   mov dword [eax], 0x22       ; '\"'
│ ││ ││││                                                              ; [0x22:4]=-1 ; 34
│ ││┌─────< 0x10008f8d      7406           je 0x10008f95
│ │││││││   0x10008f8f      834dfcff       or dword [var_4h], 0xffffffff ; [0xffffffff:4]=-1 ; -1
│ ────────< 0x10008f93      eb0f           jmp 0x10008fa4
│ │││││││   ; CODE XREF from fcn.10008db6 @ 0x10008f8d(x)
│ ││└─────> 0x10008f95      f6451802       test byte [arg_18h], 2
│ ││ ││││   0x10008f99      6a00           push 0
│ ││ ││││   0x10008f9b      58             pop eax
│ ││ ││││   0x10008f9c      0f95c0         setne al
│ ││ ││││   0x10008f9f      03c6           add eax, esi
│ ││ ││││   0x10008fa1      8945fc         mov dword [var_4h], eax
│ ││ ││││   ; CODE XREFS from fcn.10008db6 @ 0x10008f47(x), 0x10008f65(x), 0x10008f77(x), 0x10008f7c(x), 0x10008f93(x)
│ └└──────> 0x10008fa4      8b4510         mov eax, dword [arg_10h]
│    ││││   0x10008fa7      85c0           test eax, eax
│   ┌─────< 0x10008fa9      7402           je 0x10008fad
│   │││││   0x10008fab      8938           mov dword [eax], edi
│   │││││   ; CODE XREF from fcn.10008db6 @ 0x10008fa9(x)
│   └─────> 0x10008fad      f6451802       test byte [arg_18h], 2
│   ┌─────< 0x10008fb1      7403           je 0x10008fb6
│   │││││   0x10008fb3      f75dfc         neg dword [var_4h]
│   │││││   ; CODE XREF from fcn.10008db6 @ 0x10008fb1(x)
│   └─────> 0x10008fb6      807df800       cmp byte [var_8h], 0
│   ┌─────< 0x10008fba      7407           je 0x10008fc3
│   │││││   0x10008fbc      8b45f4         mov eax, dword [var_ch]
│   │││││   0x10008fbf      836070fd       and dword [eax + 0x70], 0xfffffffd ; [0xfffffffd:4]=-1 ; 4294967293
│   │││││   ; CODE XREF from fcn.10008db6 @ 0x10008fba(x)
│   └─────> 0x10008fc3      8b45fc         mov eax, dword [var_4h]
│   ┌─────< 0x10008fc6      eb18           jmp 0x10008fe0
│   │││││   ; CODE XREFS from fcn.10008db6 @ 0x10008e77(x), 0x10008e80(x), 0x10008e89(x)
│   ││└└└─> 0x10008fc8      8b4510         mov eax, dword [arg_10h]
│   ││      0x10008fcb      85c0           test eax, eax
│   ││  ┌─< 0x10008fcd      7402           je 0x10008fd1
│   ││  │   0x10008fcf      8930           mov dword [eax], esi
│   ││  │   ; CODE XREF from fcn.10008db6 @ 0x10008fcd(x)
│   ││  └─> 0x10008fd1      807df800       cmp byte [var_8h], 0
│   ││  ┌─< 0x10008fd5      7407           je 0x10008fde
│   ││  │   0x10008fd7      8b45f4         mov eax, dword [var_ch]
│   ││  │   0x10008fda      836070fd       and dword [eax + 0x70], 0xfffffffd ; [0xfffffffd:4]=-1 ; 4294967293
│   ││  │   ; CODE XREF from fcn.10008db6 @ 0x10008fd5(x)
│   ││  └─> 0x10008fde      33c0           xor eax, eax
│   ││      ; CODE XREF from fcn.10008db6 @ 0x10008fc6(x)
│   └─────> 0x10008fe0      5b             pop ebx
│    │      ; CODE XREF from fcn.10008db6 @ 0x10008e04(x)
│    └────> 0x10008fe1      5f             pop edi
│           0x10008fe2      5e             pop esi
│           0x10008fe3      c9             leave
└           0x10008fe4      c3             ret
=== FUNCTION 0x1000941f fcn.1000941f ===
            ; CALL XREF from fcn.10009385 @ 0x100093f5(x)
┌ 9: fcn.1000941f ();
│           0x1000941f      6a04           push 4                      ; 4
│           0x10009421      e8f1c7ffff     call fcn.10005c17
│           0x10009426      59             pop ecx
└           0x10009427      c3             ret
=== FUNCTION 0x1000715c fcn.1000715c ===
            ; CALL XREF from fcn.100095dc @ 0x10009603(x)
┌ 13: fcn.1000715c ();
│           0x1000715c      ff3558f80010   push dword [0x1000f858]
│           0x10007162      e8beb8ffff     call fcn.10002a25
│           0x10007167      59             pop ecx
└           0x10007168      c3             ret
=== FUNCTION 0x10007169 fcn.10007169 ===
            ; CALL XREF from fcn.100095dc @ 0x1000960e(x)
┌ 411: fcn.10007169 (int32_t arg_8h);
│ `- args(sp[0x8..0x8]) vars(7:sp[0x4..0x30])
│           0x10007169      6a20           push 0x20                   ; 32
│           0x1000716b      68f0c70010     push 0x1000c7f0
│           0x10007170      e83fccffff     call fcn.10003db4
│           0x10007175      33ff           xor edi, edi
│           0x10007177      897de4         mov dword [var_1ch], edi
│           0x1000717a      897dd8         mov dword [var_28h], edi
│           0x1000717d      8b5d08         mov ebx, dword [arg_8h]
│           0x10007180      83fb0b         cmp ebx, 0xb                ; 11
│       ┌─< 0x10007183      7f4c           jg 0x100071d1
│      ┌──< 0x10007185      7415           je 0x1000719c
│      ││   0x10007187      8bc3           mov eax, ebx
│      ││   0x10007189      6a02           push 2                      ; 2
│      ││   0x1000718b      59             pop ecx
│      ││   0x1000718c      2bc1           sub eax, ecx
│     ┌───< 0x1000718e      7422           je 0x100071b2
│     │││   0x10007190      2bc1           sub eax, ecx
│    ┌────< 0x10007192      7408           je 0x1000719c
│    ││││   0x10007194      2bc1           sub eax, ecx
│   ┌─────< 0x10007196      7464           je 0x100071fc
│   │││││   0x10007198      2bc1           sub eax, ecx
│  ┌──────< 0x1000719a      7544           jne 0x100071e0
│  ││││││   ; CODE XREFS from fcn.10007169 @ 0x10007185(x), 0x10007192(x)
│  ││└─└──> 0x1000719c      e857baffff     call fcn.10002bf8
│  ││ │ │   0x100071a1      8bf8           mov edi, eax
│  ││ │ │   0x100071a3      897dd8         mov dword [var_28h], edi
│  ││ │ │   0x100071a6      85ff           test edi, edi
│  ││ │┌──< 0x100071a8      7514           jne 0x100071be
│  ││ │││   ; CODE XREF from fcn.10007169 @ 0x100071fa(x)
│  ││┌────> 0x100071aa      83c8ff         or eax, 0xffffffff          ; -1
│ ┌───────< 0x100071ad      e961010000     jmp 0x10007313
│ │││╎│││   ; CODE XREF from fcn.10007169 @ 0x1000718e(x)
│ │││╎└───> 0x100071b2      be50f80010     mov esi, 0x1000f850
│ │││╎ ││   0x100071b7      a150f80010     mov eax, dword [0x1000f850] ; [0x1000f850:4]=0
│ │││╎┌───< 0x100071bc      eb60           jmp 0x1000721e
│ │││╎│││   ; CODE XREF from fcn.10007169 @ 0x100071a8(x)
│ │││╎│└──> 0x100071be      ff775c         push dword [edi + 0x5c]
│ │││╎│ │   0x100071c1      8bd3           mov edx, ebx
│ │││╎│ │   0x100071c3      e85dffffff     call fcn.10007125
│ │││╎│ │   0x100071c8      8bf0           mov esi, eax
│ │││╎│ │   0x100071ca      83c608         add esi, 8
│ │││╎│ │   0x100071cd      8b06           mov eax, dword [esi]
│ │││╎│┌──< 0x100071cf      eb5a           jmp 0x1000722b
│ │││╎│││   ; CODE XREF from fcn.10007169 @ 0x10007183(x)
│ │││╎││└─> 0x100071d1      8bc3           mov eax, ebx
│ │││╎││    0x100071d3      83e80f         sub eax, 0xf                ; 15
│ │││╎││┌─< 0x100071d6      743c           je 0x10007214
│ │││╎│││   0x100071d8      83e806         sub eax, 6
│ ────────< 0x100071db      742b           je 0x10007208
│ │││╎│││   0x100071dd      48             dec eax
│ ────────< 0x100071de      741c           je 0x100071fc
│ │││╎│││   ; CODE XREF from fcn.10007169 @ 0x1000719a(x)
│ │└──────> 0x100071e0      e849a9ffff     call fcn.10001b2e
│ │ │╎│││   0x100071e5      c70016000000   mov dword [eax], 0x16       ; [0x16:4]=-1 ; 22
│ │ │╎│││   0x100071eb      33c0           xor eax, eax
│ │ │╎│││   0x100071ed      50             push eax
│ │ │╎│││   0x100071ee      50             push eax
│ │ │╎│││   0x100071ef      50             push eax
│ │ │╎│││   0x100071f0      50             push eax
│ │ │╎│││   0x100071f1      50             push eax
│ │ │╎│││   0x100071f2      e8cfa8ffff     call fcn.10001ac6
│ │ │╎│││   0x100071f7      83c414         add esp, 0x14
│ │ │└────< 0x100071fa      ebae           jmp 0x100071aa
│ │ │ │││   ; CODE XREFS from fcn.10007169 @ 0x10007196(x), 0x100071de(x)
│ ──└─────> 0x100071fc      be58f80010     mov esi, 0x1000f858
│ │   │││   0x10007201      a158f80010     mov eax, dword [0x1000f858] ; [0x1000f858:4]=0
│ │  ┌────< 0x10007206      eb16           jmp 0x1000721e
│ │  ││││   ; CODE XREF from fcn.10007169 @ 0x100071db(x)
│ ────────> 0x10007208      be54f80010     mov esi, 0x1000f854
│ │  ││││   0x1000720d      a154f80010     mov eax, dword [0x1000f854] ; [0x1000f854:4]=0
│ │ ┌─────< 0x10007212      eb0a           jmp 0x1000721e
│ │ │││││   ; CODE XREF from fcn.10007169 @ 0x100071d6(x)
│ │ ││││└─> 0x10007214      be5cf80010     mov esi, 0x1000f85c
│ │ ││││    0x10007219      a15cf80010     mov eax, dword [0x1000f85c] ; [0x1000f85c:4]=0
│ │ ││││    ; CODE XREFS from fcn.10007169 @ 0x100071bc(x), 0x10007206(x), 0x10007212(x)
│ │ └└└───> 0x1000721e      c745e40100..   mov dword [var_1ch], 1
│ │    │    0x10007225      50             push eax
│ │    │    0x10007226      e8fab7ffff     call fcn.10002a25
│ │    │    ; CODE XREF from fcn.10007169 @ 0x100071cf(x)
│ │    └──> 0x1000722b      8945e0         mov dword [var_20h], eax
│ │         0x1000722e      59             pop ecx
│ │         0x1000722f      33c0           xor eax, eax
│ │         0x10007231      837de001       cmp dword [var_20h], 1
│ │     ┌─< 0x10007235      0f84d8000000   je 0x10007313
│ │     │   0x1000723b      3945e0         cmp dword [var_20h], eax
│ │    ┌──< 0x1000723e      7507           jne 0x10007247
│ │    ││   0x10007240      6a03           push 3                      ; 3
│ │    ││   0x10007242      e87bc1ffff     call fcn.100033c2
│ │    ││   ; CODE XREF from fcn.10007169 @ 0x1000723e(x)
│ │    └──> 0x10007247      3945e4         cmp dword [var_1ch], eax
│ │    ┌──< 0x1000724a      7407           je 0x10007253
│ │    ││   0x1000724c      50             push eax
│ │    ││   0x1000724d      e89feaffff     call fcn.10005cf1
│ │    ││   0x10007252      59             pop ecx
│ │    ││   ; CODE XREF from fcn.10007169 @ 0x1000724a(x)
│ │    └──> 0x10007253      33c0           xor eax, eax
│ │     │   0x10007255      8945fc         mov dword [var_4h], eax
│ │     │   0x10007258      83fb08         cmp ebx, 8                  ; 8
│ │    ┌──< 0x1000725b      740a           je 0x10007267
│ │    ││   0x1000725d      83fb0b         cmp ebx, 0xb                ; 11
│ │   ┌───< 0x10007260      7405           je 0x10007267
│ │   │││   0x10007262      83fb04         cmp ebx, 4                  ; 4
│ │  ┌────< 0x10007265      751b           jne 0x10007282
│ │  ││││   ; CODE XREFS from fcn.10007169 @ 0x1000725b(x), 0x10007260(x)
│ │  │└└──> 0x10007267      8b4f60         mov ecx, dword [edi + 0x60]
│ │  │  │   0x1000726a      894dd4         mov dword [var_2ch], ecx
│ │  │  │   0x1000726d      894760         mov dword [edi + 0x60], eax
│ │  │  │   0x10007270      83fb08         cmp ebx, 8                  ; 8
│ │  │ ┌──< 0x10007273      7540           jne 0x100072b5
│ │  │ ││   0x10007275      8b4f64         mov ecx, dword [edi + 0x64]
│ │  │ ││   0x10007278      894dd0         mov dword [var_30h], ecx
│ │  │ ││   0x1000727b      c747648c00..   mov dword [edi + 0x64], 0x8c ; [0x8c:4]=-1 ; 140
│ │  │ ││   ; CODE XREF from fcn.10007169 @ 0x10007265(x)
│ │  └────> 0x10007282      83fb08         cmp ebx, 8                  ; 8
│ │   ┌───< 0x10007285      752e           jne 0x100072b5
│ │   │││   0x10007287      8b0dcce10010   mov ecx, dword [0x1000e1cc] ; [0x1000e1cc:4]=3
│ │   │││   0x1000728d      894ddc         mov dword [var_24h], ecx
│ │   │││   ; CODE XREF from fcn.10007169 @ 0x100072b3(x)
│ │  ┌────> 0x10007290      8b0dd0e10010   mov ecx, dword [0x1000e1d0] ; [0x1000e1d0:4]=7
│ │  ╎│││   0x10007296      8b15cce10010   mov edx, dword [0x1000e1cc] ; [0x1000e1cc:4]=3
│ │  ╎│││   0x1000729c      03ca           add ecx, edx
│ │  ╎│││   0x1000729e      394ddc         cmp dword [var_24h], ecx
│ │ ┌─────< 0x100072a1      7d19           jge 0x100072bc
│ │ │╎│││   0x100072a3      8b4ddc         mov ecx, dword [var_24h]
│ │ │╎│││   0x100072a6      6bc90c         imul ecx, ecx, 0xc          ; 12
│ │ │╎│││   0x100072a9      8b575c         mov edx, dword [edi + 0x5c]
│ │ │╎│││   0x100072ac      89441108       mov dword [ecx + edx + 8], eax
│ │ │╎│││   0x100072b0      ff45dc         inc dword [var_24h]
│ │ │└────< 0x100072b3      ebdb           jmp 0x10007290
│ │ │ │││   ; CODE XREFS from fcn.10007169 @ 0x10007273(x), 0x10007285(x)
│ │ │ └└──> 0x100072b5      e862b7ffff     call fcn.10002a1c
│ │ │   │   0x100072ba      8906           mov dword [esi], eax
│ │ │   │   ; CODE XREF from fcn.10007169 @ 0x100072a1(x)
│ │ └─────> 0x100072bc      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294
│ │     │   0x100072c3      e815000000     call fcn.100072dd
│ │     │   0x100072c8      83fb08         cmp ebx, 8                  ; 8
│ │    ┌──< 0x100072cb      751f           jne 0x100072ec
│ │    ││   0x100072cd      ff7764         push dword [edi + 0x64]
│ │    ││   0x100072d0      53             push ebx
│ │    ││   0x100072d1      ff55e0         call dword [ebp - 0x20]
│ │    ││   0x100072d4      59             pop ecx
│ │   ┌───< 0x100072d5      eb19           jmp 0x100072f0
..
  │   │││   ; CALL XREF from fcn.10007169 @ 0x100072c3(x)
│ │  ││││   ; CODE XREF from fcn.100072dd @ 0x100072e1(x)
│ │   │││   ; CODE XREF from fcn.10007169 @ 0x100072cb(x)
│ │   │└──> 0x100072ec      53             push ebx
│ │   │ │   0x100072ed      ff55e0         call dword [ebp - 0x20]
│ │   │ │   ; CODE XREF from fcn.10007169 @ 0x100072d5(x)
│ │   └───> 0x100072f0      59             pop ecx
│ │     │   0x100072f1      83fb08         cmp ebx, 8                  ; 8
│ │    ┌──< 0x100072f4      740a           je 0x10007300
│ │    ││   0x100072f6      83fb0b         cmp ebx, 0xb                ; 11
│ │   ┌───< 0x100072f9      7405           je 0x10007300
│ │   │││   0x100072fb      83fb04         cmp ebx, 4                  ; 4
│ │  ┌────< 0x100072fe      7511           jne 0x10007311
│ │  ││││   ; CODE XREFS from fcn.10007169 @ 0x100072f4(x), 0x100072f9(x)
│ │  │└└──> 0x10007300      8b45d4         mov eax, dword [var_2ch]
│ │  │  │   0x10007303      894760         mov dword [edi + 0x60], eax
│ │  │  │   0x10007306      83fb08         cmp ebx, 8                  ; 8
│ │  │ ┌──< 0x10007309      7506           jne 0x10007311
│ │  │ ││   0x1000730b      8b45d0         mov eax, dword [var_30h]
│ │  │ ││   0x1000730e      894764         mov dword [edi + 0x64], eax
│ │  │ ││   ; CODE XREFS from fcn.10007169 @ 0x100072fe(x), 0x10007309(x)
│ │  └─└──> 0x10007311      33c0           xor eax, eax
│ │     │   ; CODE XREFS from fcn.10007169 @ 0x100071ad(x), 0x10007235(x)
│ └─────└─> 0x10007313      e8e1caffff     call fcn.10003df9
└           0x10007318      c3             ret
=== FUNCTION 0x100096f3 fcn.100096f3 ===
            ; CALL XREF from fcn.1000977a @ 0x100097c7(x)
┌ 129: fcn.100096f3 (int32_t arg_8h, int32_t arg_ch, int32_t arg_10h);
│ `- args(sp[0x4..0xc]) vars(2:sp[0x8..0xc])
│           0x100096f3      55             push ebp
│           0x100096f4      8bec           mov ebp, esp
│           0x100096f6      83ec08         sub esp, 8
│           0x100096f9      897dfc         mov dword [var_4h], edi
│           0x100096fc      8975f8         mov dword [var_8h], esi
│           0x100096ff      8b750c         mov esi, dword [arg_ch]
│           0x10009702      8b7d08         mov edi, dword [arg_8h]
│           0x10009705      8b4d10         mov ecx, dword [arg_10h]
│           0x10009708      c1e907         shr ecx, 7
│       ┌─< 0x1000970b      eb06           jmp 0x10009713
..
│       │   ; CODE XREFS from fcn.100096f3 @ 0x1000970b(x), 0x1000976e(x)
│      ┌└─> 0x10009713      660f6f06       movdqa xmm0, xmmword [esi]
│      ╎    0x10009717      660f6f4e10     movdqa xmm1, xmmword [esi + 0x10]
│      ╎    0x1000971c      660f6f5620     movdqa xmm2, xmmword [esi + 0x20]
│      ╎    0x10009721      660f6f5e30     movdqa xmm3, xmmword [esi + 0x30]
│      ╎    0x10009726      660f7f07       movdqa xmmword [edi], xmm0
│      ╎    0x1000972a      660f7f4f10     movdqa xmmword [edi + 0x10], xmm1
│      ╎    0x1000972f      660f7f5720     movdqa xmmword [edi + 0x20], xmm2
│      ╎    0x10009734      660f7f5f30     movdqa xmmword [edi + 0x30], xmm3
│      ╎    0x10009739      660f6f6640     movdqa xmm4, xmmword [esi + 0x40]
│      ╎    0x1000973e      660f6f6e50     movdqa xmm5, xmmword [esi + 0x50]
│      ╎    0x10009743      660f6f7660     movdqa xmm6, xmmword [esi + 0x60]
│      ╎    0x10009748      660f6f7e70     movdqa xmm7, xmmword [esi + 0x70]
│      ╎    0x1000974d      660f7f6740     movdqa xmmword [edi + 0x40], xmm4
│      ╎    0x10009752      660f7f6f50     movdqa xmmword [edi + 0x50], xmm5
│      ╎    0x10009757      660f7f7760     movdqa xmmword [edi + 0x60], xmm6
│      ╎    0x1000975c      660f7f7f70     movdqa xmmword [edi + 0x70], xmm7
│      ╎    0x10009761      8db680000000   lea esi, [esi + 0x80]
│      ╎    0x10009767      8dbf80000000   lea edi, [edi + 0x80]
│      ╎    0x1000976d      49             dec ecx
│      └──< 0x1000976e      75a3           jne 0x10009713
│           0x10009770      8b75f8         mov esi, dword [var_8h]
│           0x10009773      8b7dfc         mov edi, dword [var_4h]
│           0x10009776      8be5           mov esp, ebp
│           0x10009778      5d             pop ebp
└           0x10009779      c3             ret
=== FUNCTION 0x100098c5 fcn.100098c5 ===
            ; CALL XREF from fcn.1000977a @ +0x132(x)
┌ 132: fcn.100098c5 (int32_t arg_10h, uint32_t arg_2ch);
│ `- args(sp[0x4..0x8]) vars(2:sp[0x18..0x20])
│           0x100098c5      53             push ebx
│           0x100098c6      56             push esi
│           0x100098c7      57             push edi
│           0x100098c8      8b442410       mov eax, dword [arg_10h]
│           0x100098cc      55             push ebp
│           0x100098cd      50             push eax
│           0x100098ce      6afe           push 0xfffffffffffffffe
│           0x100098d0      6880980010     push 0x10009880
│           0x100098d5      64ff350000..   push dword fs:[0]
│           0x100098dc      a100e00010     mov eax, dword [section..data] ; [0x1000e000:4]=0xbb40e64e ; "N\xe6@\xbb\xb1\x19\xbfD\x01"
│           0x100098e1      33c4           xor eax, esp
│           0x100098e3      50             push eax
│           0x100098e4      8d442404       lea eax, [var_4h]
│           0x100098e8      64a300000000   mov dword fs:[0], eax
│           ; CODE XREF from fcn.100098c5 @ 0x10009935(x)
│       ┌─> 0x100098ee      8b442428       mov eax, dword [arg_10h]
│       ╎   0x100098f2      8b5808         mov ebx, dword [eax + 8]
│       ╎   0x100098f5      8b700c         mov esi, dword [eax + 0xc]
│       ╎   0x100098f8      83feff         cmp esi, 0xffffffff
│      ┌──< 0x100098fb      743a           je 0x10009937
│      │╎   0x100098fd      837c242cff     cmp dword [arg_2ch], 0xffffffff
│     ┌───< 0x10009902      7406           je 0x1000990a
│     ││╎   0x10009904      3b74242c       cmp esi, dword [arg_2ch]
│    ┌────< 0x10009908      762d           jbe 0x10009937
│    │││╎   ; CODE XREF from fcn.100098c5 @ 0x10009902(x)
│    │└───> 0x1000990a      8d3476         lea esi, [esi + esi*2]
│    │ │╎   0x1000990d      8b0cb3         mov ecx, dword [ebx + esi*4]
│    │ │╎   0x10009910      894c240c       mov dword [var_ch], ecx
│    │ │╎   0x10009914      89480c         mov dword [eax + 0xc], ecx
│    │ │╎   0x10009917      837cb30400     cmp dword [ebx + esi*4 + 4], 0
│    │┌───< 0x1000991c      7517           jne 0x10009935
│    │││╎   0x1000991e      6801010000     push 0x101                  ; 257
│    │││╎   0x10009923      8b44b308       mov eax, dword [ebx + esi*4 + 8]
│    │││╎   0x10009927      e849000000     call fcn.10009975
│    │││╎   0x1000992c      8b44b308       mov eax, dword [ebx + esi*4 + 8]
│    │││╎   0x10009930      e85f000000     call fcn.10009994
│    ││││   ; CODE XREF from fcn.100098c5 @ 0x1000991c(x)
│    │└─└─< 0x10009935      ebb7           jmp 0x100098ee
│    │ │    ; CODE XREFS from fcn.100098c5 @ 0x100098fb(x), 0x10009908(x)
│    └─└──> 0x10009937      8b4c2404       mov ecx, dword [var_4h]
│           0x1000993b      64890d0000..   mov dword fs:[0], ecx
│           0x10009942      83c418         add esp, 0x18
│           0x10009945      5f             pop edi
│           0x10009946      5e             pop esi
│           0x10009947      5b             pop ebx
└           0x10009948      c3             ret
=== FUNCTION 0x1000a023 fcn.1000a023 ===
            ; CALL XREF from fcn.100099e3 @ 0x10009a22(x)
┌ 49: fcn.1000a023 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x1000a023      8bff           mov edi, edi
│           0x1000a025      55             push ebp
│           0x1000a026      8bec           mov ebp, esp
│           0x1000a028      56             push esi
│           0x1000a029      8b7508         mov esi, dword [arg_8h]
│           0x1000a02c      8b460c         mov eax, dword [esi + 0xc]
│           0x1000a02f      a883           test al, 0x83               ; 131
│       ┌─< 0x1000a031      741e           je 0x1000a051
│       │   0x1000a033      a808           test al, 8                  ; 8
│      ┌──< 0x1000a035      741a           je 0x1000a051
│      ││   0x1000a037      ff7608         push dword [esi + 8]
│      ││   0x1000a03a      e8768fffff     call fcn.10002fb5
│      ││   0x1000a03f      81660cf7fb..   and dword [esi + 0xc], 0xfffffbf7 ; [0xfffffbf7:4]=-1 ; 4294966263
│      ││   0x1000a046      33c0           xor eax, eax
│      ││   0x1000a048      59             pop ecx
│      ││   0x1000a049      8906           mov dword [esi], eax
│      ││   0x1000a04b      894608         mov dword [esi + 8], eax
│      ││   0x1000a04e      894604         mov dword [esi + 4], eax
│      ││   ; CODE XREFS from fcn.1000a023 @ 0x1000a031(x), 0x1000a035(x)
│      └└─> 0x1000a051      5e             pop esi
│           0x1000a052      5d             pop ebp
└           0x1000a053      c3             ret
=== FUNCTION 0x10009f56 fcn.10009f56 ===
            ; CALL XREF from fcn.100099e3 @ 0x10009a2e(x)
┌ 195: fcn.10009f56 (int32_t arg_8h);
│ `- args(sp[0x8..0x8]) vars(2:sp[0x4..0x1c])
│           0x10009f56      6a10           push 0x10                   ; 16
│           0x10009f58      6818c90010     push 0x1000c918
│           0x10009f5d      e8529effff     call fcn.10003db4
│           0x10009f62      8b4508         mov eax, dword [arg_8h]
│           0x10009f65      83f8fe         cmp eax, 0xfffffffe
│       ┌─< 0x10009f68      751b           jne 0x10009f85
│       │   0x10009f6a      e8d27bffff     call fcn.10001b41
│       │   0x10009f6f      832000         and dword [eax], 0
│       │   0x10009f72      e8b77bffff     call fcn.10001b2e
│       │   0x10009f77      c70009000000   mov dword [eax], 9
│       │   ; CODE XREF from fcn.10009f56 @ 0x10009fb2(x)
│      ┌──> 0x10009f7d      83c8ff         or eax, 0xffffffff          ; -1
│     ┌───< 0x10009f80      e98e000000     jmp 0x1000a013
│     │╎│   ; CODE XREF from fcn.10009f56 @ 0x10009f68(x)
│     │╎└─> 0x10009f85      33ff           xor edi, edi
│     │╎    0x10009f87      3bc7           cmp eax, edi
│     │╎┌─< 0x10009f89      7c08           jl 0x10009f93
│     │╎│   0x10009f8b      3b05b0090110   cmp eax, dword [0x100109b0] ; [0x100109b0:4]=0
│    ┌────< 0x10009f91      7221           jb 0x10009fb4
│    ││╎│   ; CODE XREFS from fcn.10009f56 @ 0x10009f89(x), 0x10009fd2(x)
│   ┌───└─> 0x10009f93      e8a97bffff     call fcn.10001b41
│   ╎││╎    0x10009f98      8938           mov dword [eax], edi
│   ╎││╎    0x10009f9a      e88f7bffff     call fcn.10001b2e
│   ╎││╎    0x10009f9f      c70009000000   mov dword [eax], 9
│   ╎││╎    0x10009fa5      57             push edi
│   ╎││╎    0x10009fa6      57             push edi
│   ╎││╎    0x10009fa7      57             push edi
│   ╎││╎    0x10009fa8      57             push edi
│   ╎││╎    0x10009fa9      57             push edi
│   ╎││╎    0x10009faa      e8177bffff     call fcn.10001ac6
│   ╎││╎    0x10009faf      83c414         add esp, 0x14
│   ╎││└──< 0x10009fb2      ebc9           jmp 0x10009f7d
│   ╎││     ; CODE XREF from fcn.10009f56 @ 0x10009f91(x)
│   ╎└────> 0x10009fb4      8bc8           mov ecx, eax
│   ╎ │     0x10009fb6      c1f905         sar ecx, 5
│   ╎ │     0x10009fb9      8d1c8dc009..   lea ebx, [ecx*4 + 0x100109c0]
│   ╎ │     0x10009fc0      8bf0           mov esi, eax
│   ╎ │     0x10009fc2      83e61f         and esi, 0x1f               ; 31
│   ╎ │     0x10009fc5      c1e606         shl esi, 6
│   ╎ │     0x10009fc8      8b0b           mov ecx, dword [ebx]
│   ╎ │     0x10009fca      0fbe4c3104     movsx ecx, byte [ecx + esi + 4]
│   ╎ │     0x10009fcf      83e101         and ecx, 1
│   └─────< 0x10009fd2      74bf           je 0x10009f93
│     │     0x10009fd4      50             push eax
│     │     0x10009fd5      e833dcffff     call fcn.10007c0d
│     │     0x10009fda      59             pop ecx
│     │     0x10009fdb      897dfc         mov dword [var_4h], edi
│     │     0x10009fde      8b03           mov eax, dword [ebx]
│     │     0x10009fe0      f644300401     test byte [eax + esi + 4], 1
│     │ ┌─< 0x10009fe5      740e           je 0x10009ff5
│     │ │   0x10009fe7      ff7508         push dword [arg_8h]         ; int32_t arg_8h
│     │ │   0x10009fea      e8cbfeffff     call fcn.10009eba
│     │ │   0x10009fef      59             pop ecx
│     │ │   0x10009ff0      8945e4         mov dword [var_1ch], eax
│     │┌──< 0x10009ff3      eb0f           jmp 0x1000a004
│     │││   ; CODE XREF from fcn.10009f56 @ 0x10009fe5(x)
│     ││└─> 0x10009ff5      e8347bffff     call fcn.10001b2e
│     ││    0x10009ffa      c70009000000   mov dword [eax], 9
│     ││    0x1000a000      834de4ff       or dword [var_1ch], 0xffffffff ; [0xffffffff:4]=-1 ; -1
│     ││    ; CODE XREF from fcn.10009f56 @ 0x10009ff3(x)
│     │└──> 0x1000a004      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294
│     │     0x1000a00b      e809000000     call fcn.1000a019
│     │     0x1000a010      8b45e4         mov eax, dword [var_1ch]
│     │     ; CODE XREF from fcn.10009f56 @ 0x10009f80(x)
│     └───> 0x1000a013      e8e19dffff     call fcn.10003df9
└           0x1000a018      c3             ret
=== FUNCTION 0x10004beb fcn.10004beb ===
            ; CALL XREF from fcn.10009a5a @ 0x10009aaa(x)
┌ 65: fcn.10004beb (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10004beb      8bff           mov edi, edi
│           0x10004bed      55             push ebp
│           0x10004bee      8bec           mov ebp, esp
│           0x10004bf0      56             push esi
│           0x10004bf1      8b7508         mov esi, dword [arg_8h]
│           0x10004bf4      b8e0e10010     mov eax, 0x1000e1e0
│           0x10004bf9      3bf0           cmp esi, eax
│       ┌─< 0x10004bfb      7222           jb 0x10004c1f
│       │   0x10004bfd      81fe40e40010   cmp esi, 0x1000e440
│      ┌──< 0x10004c03      771a           ja 0x10004c1f
│      ││   0x10004c05      8bce           mov ecx, esi
│      ││   0x10004c07      2bc8           sub ecx, eax
│      ││   0x10004c09      c1f905         sar ecx, 5
│      ││   0x10004c0c      83c110         add ecx, 0x10               ; 16
│      ││   0x10004c0f      51             push ecx
│      ││   0x10004c10      e8dc100000     call fcn.10005cf1
│      ││   0x10004c15      814e0c0080..   or dword [esi + 0xc], 0x8000 ; [0x8000:4]=-1
│      ││   0x10004c1c      59             pop ecx
│     ┌───< 0x10004c1d      eb0a           jmp 0x10004c29
│     │││   ; CODE XREFS from fcn.10004beb @ 0x10004bfb(x), 0x10004c03(x)
│     │└└─> 0x10004c1f      83c620         add esi, 0x20               ; 32
│     │     0x10004c22      56             push esi                    ; LPCRITICAL_SECTION lpCriticalSection
│     │     0x10004c23      ff15c4b00010   call dword [sym.imp.KERNEL32.dll_EnterCriticalSection] ; 0x1000b0c4 ; "Z\xce" ; VOID EnterCriticalSection(LPCRITICAL_SECTION lpCriticalSection)
│     │     ; CODE XREF from fcn.10004beb @ 0x10004c1d(x)
│     └───> 0x10004c29      5e             pop esi
│           0x10004c2a      5d             pop ebp
└           0x10004c2b      c3             ret
=== FUNCTION 0x100099e3 fcn.100099e3 ===
            ; CALL XREF from fcn.10009a5a @ 0x10009ab4(x)
┌ 119: fcn.100099e3 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x100099e3      8bff           mov edi, edi
│           0x100099e5      55             push ebp
│           0x100099e6      8bec           mov ebp, esp
│           0x100099e8      53             push ebx
│           0x100099e9      56             push esi
│           0x100099ea      8b7508         mov esi, dword [arg_8h]
│           0x100099ed      57             push edi
│           0x100099ee      33ff           xor edi, edi
│           0x100099f0      83cbff         or ebx, 0xffffffff          ; -1
│           0x100099f3      3bf7           cmp esi, edi
│       ┌─< 0x100099f5      751c           jne 0x10009a13
│       │   0x100099f7      e83281ffff     call fcn.10001b2e
│       │   0x100099fc      57             push edi
│       │   0x100099fd      57             push edi
│       │   0x100099fe      57             push edi
│       │   0x100099ff      57             push edi
│       │   0x10009a00      57             push edi
│       │   0x10009a01      c70016000000   mov dword [eax], 0x16       ; [0x16:4]=-1 ; 22
│       │   0x10009a07      e8ba80ffff     call fcn.10001ac6
│       │   0x10009a0c      83c414         add esp, 0x14
│       │   0x10009a0f      0bc3           or eax, ebx
│      ┌──< 0x10009a11      eb42           jmp 0x10009a55
│      ││   ; CODE XREF from fcn.100099e3 @ 0x100099f5(x)
│      │└─> 0x10009a13      f6460c83       test byte [esi + 0xc], 0x83
│      │┌─< 0x10009a17      7437           je 0x10009a50
│      ││   0x10009a19      56             push esi
│      ││   0x10009a1a      e84be4ffff     call fcn.10007e6a
│      ││   0x10009a1f      56             push esi
│      ││   0x10009a20      8bd8           mov ebx, eax
│      ││   0x10009a22      e8fc050000     call fcn.1000a023
│      ││   0x10009a27      56             push esi
│      ││   0x10009a28      e89cb2ffff     call fcn.10004cc9
│      ││   0x10009a2d      50             push eax
│      ││   0x10009a2e      e823050000     call fcn.10009f56
│      ││   0x10009a33      83c410         add esp, 0x10
│      ││   0x10009a36      85c0           test eax, eax
│     ┌───< 0x10009a38      7d05           jge 0x10009a3f
│     │││   0x10009a3a      83cbff         or ebx, 0xffffffff          ; -1
│    ┌────< 0x10009a3d      eb11           jmp 0x10009a50
│    ││││   ; CODE XREF from fcn.100099e3 @ 0x10009a38(x)
│    │└───> 0x10009a3f      8b461c         mov eax, dword [esi + 0x1c]
│    │ ││   0x10009a42      3bc7           cmp eax, edi
│    │┌───< 0x10009a44      740a           je 0x10009a50
│    ││││   0x10009a46      50             push eax
│    ││││   0x10009a47      e86995ffff     call fcn.10002fb5
│    ││││   0x10009a4c      59             pop ecx
│    ││││   0x10009a4d      897e1c         mov dword [esi + 0x1c], edi
│    ││││   ; CODE XREFS from fcn.100099e3 @ 0x10009a17(x), 0x10009a3d(x), 0x10009a44(x)
│    └└─└─> 0x10009a50      897e0c         mov dword [esi + 0xc], edi
│      │    0x10009a53      8bc3           mov eax, ebx
│      │    ; CODE XREF from fcn.100099e3 @ 0x10009a11(x)
│      └──> 0x10009a55      5f             pop edi
│           0x10009a56      5e             pop esi
│           0x10009a57      5b             pop ebx
│           0x10009a58      5d             pop ebp
└           0x10009a59      c3             ret
=== FUNCTION 0x10009ace fcn.10009ace ===
            ; CALL XREF from fcn.10009a5a @ 0x10009ac4(x)
┌ 8: fcn.10009ace ();
│           0x10009ace      56             push esi                    ; int32_t arg_8h
│           0x10009acf      e88ab1ffff     call fcn.10004c5e
│           0x10009ad4      59             pop ecx
└           0x10009ad5      c3             ret
=== FUNCTION 0x10004c5e fcn.10004c5e ===
            ; CALL XREF from fcn.10009ace @ 0x10009acf(x)
┌ 60: fcn.10004c5e (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10004c5e      8bff           mov edi, edi
│           0x10004c60      55             push ebp
│           0x10004c61      8bec           mov ebp, esp
│           0x10004c63      8b4508         mov eax, dword [arg_8h]
│           0x10004c66      b9e0e10010     mov ecx, 0x1000e1e0
│           0x10004c6b      3bc1           cmp eax, ecx
│       ┌─< 0x10004c6d      721f           jb 0x10004c8e
│       │   0x10004c6f      3d40e40010     cmp eax, 0x1000e440
│      ┌──< 0x10004c74      7718           ja 0x10004c8e
│      ││   0x10004c76      81600cff7f..   and dword [eax + 0xc], 0xffff7fff ; [0xffff7fff:4]=-1
│      ││   0x10004c7d      2bc1           sub eax, ecx
│      ││   0x10004c7f      c1f805         sar eax, 5
│      ││   0x10004c82      83c010         add eax, 0x10               ; 16
│      ││   0x10004c85      50             push eax
│      ││   0x10004c86      e88c0f0000     call fcn.10005c17
│      ││   0x10004c8b      59             pop ecx
│      ││   0x10004c8c      5d             pop ebp
│      ││   0x10004c8d      c3             ret
│      ││   ; CODE XREFS from fcn.10004c5e @ 0x10004c6d(x), 0x10004c74(x)
│      └└─> 0x10004c8e      83c020         add eax, 0x20               ; 32
│           0x10004c91      50             push eax                    ; LPCRITICAL_SECTION lpCriticalSection
│           0x10004c92      ff15c8b00010   call dword [sym.imp.KERNEL32.dll_LeaveCriticalSection] ; 0x1000b0c8 ; "r\xce" ; VOID LeaveCriticalSection(LPCRITICAL_SECTION lpCriticalSection)
│           0x10004c98      5d             pop ebp
└           0x10004c99      c3             ret
=== FUNCTION 0x10009bad fcn.10009bad ===
            ; CALL XREF from fcn.10009ad6 @ 0x10009b9f(x)
┌ 10: fcn.10009bad (int32_t arg_8h);
│ `- args(sp[0x8..0x8])
│           0x10009bad      ff7508         push dword [arg_8h]
│           0x10009bb0      e8f8e0ffff     call fcn.10007cad
│           0x10009bb5      59             pop ecx
└           0x10009bb6      c3             ret
=== FUNCTION 0x10009dec fcn.10009dec ===
            ; CALL XREF from fcn.10009bb7 @ 0x10009bee(x)
┌ 22: fcn.10009dec (LPSTR arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10009dec      8bff           mov edi, edi
│           0x10009dee      55             push ebp
│           0x10009def      8bec           mov ebp, esp
│           0x10009df1      6a0a           push 0xa                    ; 10 ; int32_t arg_10h
│           0x10009df3      6a00           push 0                      ; int32_t arg_ch
│           0x10009df5      ff7508         push dword [arg_8h]         ; int32_t arg_8h
│           0x10009df8      e8e9f1ffff     call fcn.10008fe6
│           0x10009dfd      83c40c         add esp, 0xc
│           0x10009e00      5d             pop ebp
└           0x10009e01      c3             ret
=== FUNCTION 0x10008fe6 fcn.10008fe6 ===
            ; CALL XREF from fcn.10009dec @ 0x10009df8(x)
┌ 43: fcn.10008fe6 (int32_t arg_8h, int32_t arg_ch, int32_t arg_10h);
│ `- args(sp[0x4..0xc])
│           0x10008fe6      8bff           mov edi, edi
│           0x10008fe8      55             push ebp
│           0x10008fe9      8bec           mov ebp, esp
│           0x10008feb      33c0           xor eax, eax
│           0x10008fed      50             push eax
│           0x10008fee      ff7510         push dword [arg_10h]
│           0x10008ff1      ff750c         push dword [arg_ch]
│           0x10008ff4      ff7508         push dword [arg_8h]
│           0x10008ff7      3905b8f30010   cmp dword [0x1000f3b8], eax ; [0x1000f3b8:4]=0
│       ┌─< 0x10008ffd      7507           jne 0x10009006
│       │   0x10008fff      6870ea0010     push 0x1000ea70
│      ┌──< 0x10009004      eb01           jmp 0x10009007
│      ││   ; CODE XREF from fcn.10008fe6 @ 0x10008ffd(x)
│      │└─> 0x10009006      50             push eax
│      │    ; CODE XREF from fcn.10008fe6 @ 0x10009004(x)
│      └──> 0x10009007      e8aafdffff     call fcn.10008db6
│           0x1000900c      83c414         add esp, 0x14
│           0x1000900f      5d             pop ebp
└           0x10009010      c3             ret
=== FUNCTION 0x10007b10 fcn.10007b10 ===
            ; CALL XREF from fcn.10009eba @ 0x10009f23(x)
┌ 134: fcn.10007b10 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10007b10      8bff           mov edi, edi
│           0x10007b12      55             push ebp
│           0x10007b13      8bec           mov ebp, esp
│           0x10007b15      8b4d08         mov ecx, dword [arg_8h]
│           0x10007b18      53             push ebx
│           0x10007b19      33db           xor ebx, ebx
│           0x10007b1b      3bcb           cmp ecx, ebx
│           0x10007b1d      56             push esi
│           0x10007b1e      57             push edi
│       ┌─< 0x10007b1f      7c5b           jl 0x10007b7c
│       │   0x10007b21      3b0db0090110   cmp ecx, dword [0x100109b0] ; [0x100109b0:4]=0
│      ┌──< 0x10007b27      7353           jae 0x10007b7c
│      ││   0x10007b29      8bc1           mov eax, ecx
│      ││   0x10007b2b      c1f805         sar eax, 5
│      ││   0x10007b2e      8bf1           mov esi, ecx
│      ││   0x10007b30      8d3c85c009..   lea edi, [eax*4 + 0x100109c0]
│      ││   0x10007b37      8b07           mov eax, dword [edi]
│      ││   0x10007b39      83e61f         and esi, 0x1f               ; 31
│      ││   0x10007b3c      c1e606         shl esi, 6
│      ││   0x10007b3f      03c6           add eax, esi
│      ││   0x10007b41      f6400401       test byte [eax + 4], 1
│     ┌───< 0x10007b45      7435           je 0x10007b7c
│     │││   0x10007b47      8338ff         cmp dword [eax], 0xffffffff
│    ┌────< 0x10007b4a      7430           je 0x10007b7c
│    ││││   0x10007b4c      833d10ef00..   cmp dword [0x1000ef10], 1   ; [0x1000ef10:4]=0
│   ┌─────< 0x10007b53      751d           jne 0x10007b72
│   │││││   0x10007b55      2bcb           sub ecx, ebx
│  ┌──────< 0x10007b57      7410           je 0x10007b69
│  ││││││   0x10007b59      49             dec ecx
│ ┌───────< 0x10007b5a      7408           je 0x10007b64
│ │││││││   0x10007b5c      49             dec ecx
│ ────────< 0x10007b5d      7513           jne 0x10007b72
│ │││││││   0x10007b5f      53             push ebx
│ │││││││   0x10007b60      6af4           push 0xfffffffffffffff4
│ ────────< 0x10007b62      eb08           jmp 0x10007b6c
│ │││││││   ; CODE XREF from fcn.10007b10 @ 0x10007b5a(x)
│ └───────> 0x10007b64      53             push ebx
│  ││││││   0x10007b65      6af5           push 0xfffffffffffffff5
│ ┌───────< 0x10007b67      eb03           jmp 0x10007b6c
│ │││││││   ; CODE XREF from fcn.10007b10 @ 0x10007b57(x)
│ │└──────> 0x10007b69      53             push ebx
│ │ │││││   0x10007b6a      6af6           push 0xfffffffffffffff6
│ │ │││││   ; CODE XREFS from fcn.10007b10 @ 0x10007b62(x), 0x10007b67(x)
│ └───────> 0x10007b6c      ff15f8b00010   call dword [sym.imp.KERNEL32.dll_SetStdHandle] ; 0x1000b0f8 ; "B\xcf" ; BOOL SetStdHandle(DWORD nStdHandle, HANDLE hHandle)
│   │││││   ; CODE XREFS from fcn.10007b10 @ 0x10007b53(x), 0x10007b5d(x)
│ ──└─────> 0x10007b72      8b07           mov eax, dword [edi]
│    ││││   0x10007b74      830c06ff       or dword [esi + eax], 0xffffffff ; [0xffffffff:4]=-1 ; -1
│    ││││   0x10007b78      33c0           xor eax, eax
│   ┌─────< 0x10007b7a      eb15           jmp 0x10007b91
│   │││││   ; CODE XREFS from fcn.10007b10 @ 0x10007b1f(x), 0x10007b27(x), 0x10007b45(x), 0x10007b4a(x)
│   │└└└└─> 0x10007b7c      e8ad9fffff     call fcn.10001b2e
│   │       0x10007b81      c70009000000   mov dword [eax], 9
│   │       0x10007b87      e8b59fffff     call fcn.10001b41
│   │       0x10007b8c      8918           mov dword [eax], ebx
│   │       0x10007b8e      83c8ff         or eax, 0xffffffff          ; -1
│   │       ; CODE XREF from fcn.10007b10 @ 0x10007b7a(x)
│   └─────> 0x10007b91      5f             pop edi
│           0x10007b92      5e             pop esi
│           0x10007b93      5b             pop ebx
│           0x10007b94      5d             pop ebp
└           0x10007b95      c3             ret
=== FUNCTION 0x10009eba fcn.10009eba ===
            ; CALL XREF from fcn.10009f56 @ 0x10009fea(x)
┌ 156: fcn.10009eba (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x10009eba      8bff           mov edi, edi
│           0x10009ebc      55             push ebp
│           0x10009ebd      8bec           mov ebp, esp
│           0x10009ebf      56             push esi
│           0x10009ec0      8b7508         mov esi, dword [arg_8h]
│           0x10009ec3      57             push edi
│           0x10009ec4      56             push esi
│           0x10009ec5      e8ccdcffff     call fcn.10007b96
│           0x10009eca      59             pop ecx
│           0x10009ecb      83f8ff         cmp eax, 0xffffffff
│       ┌─< 0x10009ece      7450           je 0x10009f20
│       │   0x10009ed0      a1c0090110     mov eax, dword [0x100109c0] ; [0x100109c0:4]=0
│       │   0x10009ed5      83fe01         cmp esi, 1                  ; 1
│      ┌──< 0x10009ed8      7509           jne 0x10009ee3
│      ││   0x10009eda      f680840000..   test byte [eax + 0x84], 1
│     ┌───< 0x10009ee1      750b           jne 0x10009eee
│     │││   ; CODE XREF from fcn.10009eba @ 0x10009ed8(x)
│     │└──> 0x10009ee3      83fe02         cmp esi, 2                  ; 2
│     │┌──< 0x10009ee6      751c           jne 0x10009f04
│     │││   0x10009ee8      f6404401       test byte [eax + 0x44], 1
│    ┌────< 0x10009eec      7416           je 0x10009f04
│    ││││   ; CODE XREF from fcn.10009eba @ 0x10009ee1(x)
│    │└───> 0x10009eee      6a02           push 2                      ; 2
│    │ ││   0x10009ef0      e8a1dcffff     call fcn.10007b96
│    │ ││   0x10009ef5      6a01           push 1                      ; 1
│    │ ││   0x10009ef7      8bf8           mov edi, eax
│    │ ││   0x10009ef9      e898dcffff     call fcn.10007b96
│    │ ││   0x10009efe      59             pop ecx
│    │ ││   0x10009eff      59             pop ecx
│    │ ││   0x10009f00      3bc7           cmp eax, edi
│    │┌───< 0x10009f02      741c           je 0x10009f20
│    ││││   ; CODE XREFS from fcn.10009eba @ 0x10009ee6(x), 0x10009eec(x)
│    └─└──> 0x10009f04      56             push esi
│     │ │   0x10009f05      e88cdcffff     call fcn.10007b96
│     │ │   0x10009f0a      59             pop ecx
│     │ │   0x10009f0b      50             push eax                    ; HANDLE hObject
│     │ │   0x10009f0c      ff1524b10010   call dword [sym.imp.KERNEL32.dll_CloseHandle] ; 0x1000b124 ; BOOL CloseHandle(HANDLE hObject)
│     │ │   0x10009f12      85c0           test eax, eax
│     │┌──< 0x10009f14      750a           jne 0x10009f20
│     │││   0x10009f16      ff1514b00010   call dword [sym.imp.KERNEL32.dll_GetLastError] ; 0x1000b014 ; DWORD GetLastError(void)
│     │││   0x10009f1c      8bf8           mov edi, eax
│    ┌────< 0x10009f1e      eb02           jmp 0x10009f22
│    ││││   ; CODE XREFS from fcn.10009eba @ 0x10009ece(x), 0x10009f02(x), 0x10009f14(x)
│    │└└└─> 0x10009f20      33ff           xor edi, edi
│    │      ; CODE XREF from fcn.10009eba @ 0x10009f1e(x)
│    └────> 0x10009f22      56             push esi
│           0x10009f23      e8e8dbffff     call fcn.10007b10
│           0x10009f28      8bc6           mov eax, esi
│           0x10009f2a      c1f805         sar eax, 5
│           0x10009f2d      8b0485c009..   mov eax, dword [eax*4 + 0x100109c0] ; [0x100109c0:4]=0
│           0x10009f34      83e61f         and esi, 0x1f               ; 31
│           0x10009f37      c1e606         shl esi, 6
│           0x10009f3a      59             pop ecx
│           0x10009f3b      c644300400     mov byte [eax + esi + 4], 0
│           0x10009f40      85ff           test edi, edi
│       ┌─< 0x10009f42      740c           je 0x10009f50
│       │   0x10009f44      57             push edi
│       │   0x10009f45      e80a7cffff     call fcn.10001b54
│       │   0x10009f4a      59             pop ecx
│       │   0x10009f4b      83c8ff         or eax, 0xffffffff          ; -1
│      ┌──< 0x10009f4e      eb02           jmp 0x10009f52
│      ││   ; CODE XREF from fcn.10009eba @ 0x10009f42(x)
│      │└─> 0x10009f50      33c0           xor eax, eax
│      │    ; CODE XREF from fcn.10009eba @ 0x10009f4e(x)
│      └──> 0x10009f52      5f             pop edi
│           0x10009f53      5e             pop esi
│           0x10009f54      5d             pop ebp
└           0x10009f55      c3             ret
=== FUNCTION 0x1000a019 fcn.1000a019 ===
            ; CALL XREF from fcn.10009f56 @ 0x1000a00b(x)
┌ 10: fcn.1000a019 (int32_t arg_8h);
│ `- args(sp[0x8..0x8])
│           0x1000a019      ff7508         push dword [arg_8h]
│           0x1000a01c      e88cdcffff     call fcn.10007cad
│           0x1000a021      59             pop ecx
└           0x1000a022      c3             ret

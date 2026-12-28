=== FUNCTION 0x100013a2 entry0 ===
            ;-- eip:
┌ 35: entry0 (int32_t arg_8h, uint32_t arg_ch, int32_t arg_10h);
│ `- args(sp[0x4..0xc])
│           0x100013a2      8bff           mov edi, edi
│           0x100013a4      55             push ebp
│           0x100013a5      8bec           mov ebp, esp
│           0x100013a7      837d0c01       cmp dword [arg_ch], 1
│       ┌─< 0x100013ab      7505           jne 0x100013b2
│       │   0x100013ad      e814040000     call fcn.100017c6
│       │   ; CODE XREF from entry0 @ 0x100013ab(x)
│       └─> 0x100013b2      ff7508         push dword [arg_8h]         ; int32_t arg_8h
│           0x100013b5      8b4d10         mov ecx, dword [arg_10h]
│           0x100013b8      8b550c         mov edx, dword [arg_ch]
│           0x100013bb      e8ccfeffff     call fcn.1000128c
│           0x100013c0      59             pop ecx
│           0x100013c1      5d             pop ebp
└           0x100013c2      c20c00         ret 0xc
=== FUNCTION 0x100017c6 fcn.100017c6 ===
            ; CALL XREF from entry0 @ 0x100013ad(x)
┌ 150: fcn.100017c6 ();
│ afv: vars(4:sp[0x8..0x14])
│           0x100017c6      8bff           mov edi, edi
│           0x100017c8      55             push ebp
│           0x100017c9      8bec           mov ebp, esp
│           0x100017cb      83ec10         sub esp, 0x10
│           0x100017ce      a100300010     mov eax, dword [section..data] ; [0x10003000:4]=0xbb40e64e ; "N\xe6@\xbb\xb1\x19\xbfD"
│           0x100017d3      8365f800       and dword [lpSystemTimeAsFileTime], 0
│           0x100017d7      8365fc00       and dword [var_4h], 0
│           0x100017db      53             push ebx
│           0x100017dc      57             push edi
│           0x100017dd      bf4ee640bb     mov edi, 0xbb40e64e
│           0x100017e2      bb0000ffff     mov ebx, 0xffff0000
│           0x100017e7      3bc7           cmp eax, edi
│       ┌─< 0x100017e9      740d           je 0x100017f8
│       │   0x100017eb      85c3           test ebx, eax
│      ┌──< 0x100017ed      7409           je 0x100017f8
│      ││   0x100017ef      f7d0           not eax
│      ││   0x100017f1      a304300010     mov dword [0x10003004], eax ; [0x10003004:4]=0x44bf19b1
│     ┌───< 0x100017f6      eb60           jmp 0x10001858
│     │││   ; CODE XREFS from fcn.100017c6 @ 0x100017e9(x), 0x100017ed(x)
│     │└└─> 0x100017f8      56             push esi
│     │     0x100017f9      8d45f8         lea eax, [lpSystemTimeAsFileTime]
│     │     0x100017fc      50             push eax                    ; LPFILETIME lpSystemTimeAsFileTime
│     │     0x100017fd      ff1530200010   call dword [sym.imp.KERNEL32.dll_GetSystemTimeAsFileTime] ; 0x10002030 ; VOID GetSystemTimeAsFileTime(LPFILETIME lpSystemTimeAsFileTime)
│     │     0x10001803      8b75fc         mov esi, dword [var_4h]
│     │     0x10001806      3375f8         xor esi, dword [lpSystemTimeAsFileTime]
│     │     0x10001809      ff1500200010   call dword [sym.imp.KERNEL32.dll_GetCurrentProcessId] ; 0x10002000 ; DWORD GetCurrentProcessId(void)
│     │     0x1000180f      33f0           xor esi, eax
│     │     0x10001811      ff1504200010   call dword [sym.imp.KERNEL32.dll_GetCurrentThreadId] ; 0x10002004 ; DWORD GetCurrentThreadId(void)
│     │     0x10001817      33f0           xor esi, eax
│     │     0x10001819      ff1508200010   call dword [sym.imp.KERNEL32.dll_GetTickCount] ; 0x10002008 ; DWORD GetTickCount(void)
│     │     0x1000181f      33f0           xor esi, eax
│     │     0x10001821      8d45f0         lea eax, [lpPerformanceCount]
│     │     0x10001824      50             push eax                    ; LARGE_INTEGER *lpPerformanceCount
│     │     0x10001825      ff150c200010   call dword [sym.imp.KERNEL32.dll_QueryPerformanceCounter] ; 0x1000200c ; "h$" ; BOOL QueryPerformanceCounter(LARGE_INTEGER *lpPerformanceCount)
│     │     0x1000182b      8b45f4         mov eax, dword [var_ch]
│     │     0x1000182e      3345f0         xor eax, dword [lpPerformanceCount]
│     │     0x10001831      33f0           xor esi, eax
│     │     0x10001833      3bf7           cmp esi, edi
│     │ ┌─< 0x10001835      7507           jne 0x1000183e
│     │ │   0x10001837      be4fe640bb     mov esi, 0xbb40e64f
│     │┌──< 0x1000183c      eb0b           jmp 0x10001849
│     │││   ; CODE XREF from fcn.100017c6 @ 0x10001835(x)
│     ││└─> 0x1000183e      85f3           test ebx, esi
│     ││┌─< 0x10001840      7507           jne 0x10001849
│     │││   0x10001842      8bc6           mov eax, esi
│     │││   0x10001844      c1e010         shl eax, 0x10
│     │││   0x10001847      0bf0           or esi, eax
│     │││   ; CODE XREFS from fcn.100017c6 @ 0x1000183c(x), 0x10001840(x)
│     │└└─> 0x10001849      893500300010   mov dword [section..data], esi ; [0x10003000:4]=0xbb40e64e ; "N\xe6@\xbb\xb1\x19\xbfD"
│     │     0x1000184f      f7d6           not esi
│     │     0x10001851      893504300010   mov dword [0x10003004], esi ; [0x10003004:4]=0x44bf19b1
│     │     0x10001857      5e             pop esi
│     │     ; CODE XREF from fcn.100017c6 @ 0x100017f6(x)
│     └───> 0x10001858      5f             pop edi
│           0x10001859      5b             pop ebx
│           0x1000185a      c9             leave
└           0x1000185b      c3             ret
=== FUNCTION 0x1000128c fcn.1000128c ===
            ; CALL XREF from entry0 @ 0x100013bb(x)
┌ 240: fcn.1000128c (int32_t arg_8h);
│ `- args(sp[0x8..0x8]) vars(2:sp[0x4..0x1c])
│           0x1000128c      6a10           push 0x10                   ; 16
│           0x1000128e      6878210010     push 0x10002178             ; 'x!' ; int32_t arg_10h
│           0x10001293      e8b0040000     call fcn.10001748
│           0x10001298      8bf9           mov edi, ecx
│           0x1000129a      8bf2           mov esi, edx
│           0x1000129c      8b5d08         mov ebx, dword [arg_8h]
│           0x1000129f      33c0           xor eax, eax
│           0x100012a1      40             inc eax
│           0x100012a2      8945e4         mov dword [var_1ch], eax
│           0x100012a5      33c9           xor ecx, ecx
│           0x100012a7      894dfc         mov dword [var_4h], ecx
│           0x100012aa      893508300010   mov dword [0x10003008], esi ; [0x10003008:4]=-1
│           0x100012b0      8945fc         mov dword [var_4h], eax
│           0x100012b3      3bf1           cmp esi, ecx
│       ┌─< 0x100012b5      7510           jne 0x100012c7
│       │   0x100012b7      390d10300010   cmp dword [0x10003010], ecx ; [0x10003010:4]=0
│      ┌──< 0x100012bd      7508           jne 0x100012c7
│      ││   0x100012bf      894de4         mov dword [var_1ch], ecx
│     ┌───< 0x100012c2      e9b7000000     jmp 0x1000137e
│     │││   ; CODE XREFS from fcn.1000128c @ 0x100012b5(x), 0x100012bd(x)
│     │└└─> 0x100012c7      3bf0           cmp esi, eax
│     │ ┌─< 0x100012c9      7405           je 0x100012d0
│     │ │   0x100012cb      83fe02         cmp esi, 2                  ; 2
│     │┌──< 0x100012ce      752e           jne 0x100012fe
│     │││   ; CODE XREF from fcn.1000128c @ 0x100012c9(x)
│     ││└─> 0x100012d0      a1bc200010     mov eax, dword [0x100020bc] ; [0x100020bc:4]=0
│     ││    0x100012d5      3bc1           cmp eax, ecx
│     ││┌─< 0x100012d7      7408           je 0x100012e1
│     │││   0x100012d9      57             push edi
│     │││   0x100012da      56             push esi
│     │││   0x100012db      53             push ebx
│     │││   0x100012dc      ffd0           call eax
│     │││   0x100012de      8945e4         mov dword [var_1ch], eax
│     │││   ; CODE XREF from fcn.1000128c @ 0x100012d7(x)
│     ││└─> 0x100012e1      837de400       cmp dword [var_1ch], 0
│     ││┌─< 0x100012e5      0f8493000000   je 0x1000137e
│     │││   0x100012eb      57             push edi                    ; uint32_t arg_10h
│     │││   0x100012ec      56             push esi                    ; void *ptr
│     │││   0x100012ed      53             push ebx                    ; uint32_t arg_8h
│     │││   0x100012ee      e873fdffff     call fcn.10001066
│     │││   0x100012f3      8945e4         mov dword [var_1ch], eax
│     │││   0x100012f6      85c0           test eax, eax
│    ┌────< 0x100012f8      0f8480000000   je 0x1000137e
│    ││││   ; CODE XREF from fcn.1000128c @ 0x100012ce(x)
│    ││└──> 0x100012fe      57             push edi
│    ││ │   0x100012ff      56             push esi
│    ││ │   0x10001300      53             push ebx
│    ││ │   0x10001301      e8fafcffff     call fcn.10001000
│    ││ │   0x10001306      8945e4         mov dword [var_1ch], eax
│    ││ │   0x10001309      83fe01         cmp esi, 1                  ; 1
│    ││┌──< 0x1000130c      7524           jne 0x10001332
│    ││││   0x1000130e      85c0           test eax, eax
│   ┌─────< 0x10001310      7520           jne 0x10001332
│   │││││   0x10001312      57             push edi
│   │││││   0x10001313      50             push eax
│   │││││   0x10001314      53             push ebx
│   │││││   0x10001315      e8e6fcffff     call fcn.10001000
│   │││││   0x1000131a      57             push edi                    ; uint32_t arg_10h
│   │││││   0x1000131b      6a00           push 0                      ; void *ptr
│   │││││   0x1000131d      53             push ebx                    ; uint32_t arg_8h
│   │││││   0x1000131e      e843fdffff     call fcn.10001066
│   │││││   0x10001323      a1bc200010     mov eax, dword [0x100020bc] ; [0x100020bc:4]=0
│   │││││   0x10001328      85c0           test eax, eax
│  ┌──────< 0x1000132a      7406           je 0x10001332
│  ││││││   0x1000132c      57             push edi
│  ││││││   0x1000132d      6a00           push 0
│  ││││││   0x1000132f      53             push ebx
│  ││││││   0x10001330      ffd0           call eax
│  ││││││   ; CODE XREFS from fcn.1000128c @ 0x1000130c(x), 0x10001310(x), 0x1000132a(x)
│  └└──└──> 0x10001332      85f6           test esi, esi
│    ││┌──< 0x10001334      7405           je 0x1000133b
│    ││││   0x10001336      83fe03         cmp esi, 3                  ; 3
│   ┌─────< 0x10001339      7543           jne 0x1000137e
│   │││││   ; CODE XREF from fcn.1000128c @ 0x10001334(x)
│   │││└──> 0x1000133b      57             push edi                    ; uint32_t arg_10h
│   │││ │   0x1000133c      56             push esi                    ; void *ptr
│   │││ │   0x1000133d      53             push ebx                    ; uint32_t arg_8h
│   │││ │   0x1000133e      e823fdffff     call fcn.10001066
│   │││ │   0x10001343      85c0           test eax, eax
│   │││┌──< 0x10001345      7503           jne 0x1000134a
│   │││││   0x10001347      2145e4         and dword [var_1ch], eax
│   │││││   ; CODE XREF from fcn.1000128c @ 0x10001345(x)
│   │││└──> 0x1000134a      837de400       cmp dword [var_1ch], 0
│   │││┌──< 0x1000134e      742e           je 0x1000137e
│   │││││   0x10001350      a1bc200010     mov eax, dword [0x100020bc] ; [0x100020bc:4]=0
│   │││││   0x10001355      85c0           test eax, eax
│  ┌──────< 0x10001357      7425           je 0x1000137e
│  ││││││   0x10001359      57             push edi
│  ││││││   0x1000135a      56             push esi
│  ││││││   0x1000135b      53             push ebx
│  ││││││   0x1000135c      ffd0           call eax
│  ││││││   0x1000135e      8945e4         mov dword [var_1ch], eax
│ ┌───────< 0x10001361      eb1b           jmp 0x1000137e
..
│ │││││││   ; XREFS: CODE 0x100012c2  CODE 0x100012e5  CODE 0x100012f8  
│ │││││││   ; XREFS: CODE 0x10001339  CODE 0x1000134e  CODE 0x10001357  
│ │││││││   ; XREFS: CODE 0x10001361  
│ └└└└└└└─> 0x1000137e      8365fc00       and dword [var_4h], 0
│           0x10001382      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294
│           0x10001389      e809000000     call fcn.10001397
│           0x1000138e      8b45e4         mov eax, dword [var_1ch]
│           0x10001391      e8f7030000     call fcn.1000178d
└           0x10001396      c3             ret
=== FUNCTION 0x10001593 fcn.10001593 ===
            ; CALL XREF from section..text @ +0x46(x)
┌ 38: fcn.10001593 ();
│           0x10001593      8bff           mov edi, edi
│           0x10001595      56             push esi
│           0x10001596      b868210010     mov eax, 0x10002168         ; 'h!'
│           0x1000159b      be68210010     mov esi, 0x10002168         ; 'h!'
│           0x100015a0      57             push edi
│           0x100015a1      8bf8           mov edi, eax
│           0x100015a3      3bc6           cmp eax, esi
│       ┌─< 0x100015a5      730f           jae 0x100015b6
│       │   ; CODE XREF from fcn.10001593 @ 0x100015b4(x)
│      ┌──> 0x100015a7      8b07           mov eax, dword [edi]
│      ╎│   0x100015a9      85c0           test eax, eax
│     ┌───< 0x100015ab      7402           je 0x100015af
│     │╎│   0x100015ad      ffd0           call eax
│     │╎│   ; CODE XREF from fcn.10001593 @ 0x100015ab(x)
│     └───> 0x100015af      83c704         add edi, 4
│      ╎│   0x100015b2      3bfe           cmp edi, esi
│      └──< 0x100015b4      72f1           jb 0x100015a7
│       │   ; CODE XREF from fcn.10001593 @ 0x100015a5(x)
│       └─> 0x100015b6      5f             pop edi
│           0x100015b7      5e             pop esi
└           0x100015b8      c3             ret
=== FUNCTION 0x1000157c fcn.1000157c ===
            ; CALL XREFS from section..text @ +0x50(x), +0x5c(x)
┌ 23: fcn.1000157c (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x1000157c      8bff           mov edi, edi
│           0x1000157e      55             push ebp
│           0x1000157f      8bec           mov ebp, esp
│           0x10001581      ff7508         push dword [arg_8h]         ; int32_t arg_8h
│           0x10001584      e84effffff     call fcn.100014d7
│           0x10001589      f7d8           neg eax
│           0x1000158b      1bc0           sbb eax, eax
│           0x1000158d      f7d8           neg eax
│           0x1000158f      59             pop ecx
│           0x10001590      48             dec eax
│           0x10001591      5d             pop ebp
└           0x10001592      c3             ret
=== FUNCTION 0x100014d7 fcn.100014d7 ===
            ; CALL XREF from fcn.1000157c @ 0x10001584(x)
┌ 156: fcn.100014d7 (int32_t arg_8h);
│ `- args(sp[0x8..0x8]) vars(4:sp[0x4..0x24])
│           0x100014d7      6a14           push 0x14                   ; 20
│           0x100014d9      68a0210010     push 0x100021a0             ; int32_t arg_10h
│           0x100014de      e865020000     call fcn.10001748
│           0x100014e3      ff355c330010   push dword [0x1000335c]     ; '\\3'
│           0x100014e9      8b3564200010   mov esi, dword [sym.imp.MSVCR90.dll__decode_pointer] ; [0x10002064:4]=0x22d0 reloc.MSVCR90.dll__decode_pointer
│           0x100014ef      ffd6           call esi
│           0x100014f1      59             pop ecx
│           0x100014f2      8945e4         mov dword [var_1ch], eax
│           0x100014f5      83f8ff         cmp eax, 0xffffffff
│       ┌─< 0x100014f8      750c           jne 0x10001506
│       │   0x100014fa      ff7508         push dword [arg_8h]
│       │   0x100014fd      ff1574200010   call dword [sym.imp.MSVCR90.dll__onexit] ; 0x10002074
│       │   0x10001503      59             pop ecx
│      ┌──< 0x10001504      eb67           jmp 0x1000156d
│      ││   ; CODE XREF from fcn.100014d7 @ 0x100014f8(x)
│      │└─> 0x10001506      6a08           push 8                      ; 8
│      │    0x10001508      e867030000     call sub.MSVCR90.dll__lock
│      │    0x1000150d      59             pop ecx
│      │    0x1000150e      8365fc00       and dword [var_4h], 0
│      │    0x10001512      ff355c330010   push dword [0x1000335c]     ; '\\3'
│      │    0x10001518      ffd6           call esi
│      │    0x1000151a      8945e4         mov dword [var_1ch], eax
│      │    0x1000151d      ff3558330010   push dword [0x10003358]     ; 'X3'
│      │    0x10001523      ffd6           call esi
│      │    0x10001525      59             pop ecx
│      │    0x10001526      59             pop ecx
│      │    0x10001527      8945e0         mov dword [var_20h], eax
│      │    0x1000152a      8d45e0         lea eax, [var_20h]
│      │    0x1000152d      50             push eax
│      │    0x1000152e      8d45e4         lea eax, [var_1ch]
│      │    0x10001531      50             push eax
│      │    0x10001532      ff7508         push dword [arg_8h]
│      │    0x10001535      8b3578200010   mov esi, dword [sym.imp.MSVCR90.dll__encode_pointer] ; [0x10002078:4]=0x2298 reloc.MSVCR90.dll__encode_pointer
│      │    0x1000153b      ffd6           call esi
│      │    0x1000153d      59             pop ecx
│      │    0x1000153e      50             push eax
│      │    0x1000153f      e82a030000     call sub.MSVCR90.dll___dllonexit
│      │    0x10001544      8945dc         mov dword [var_24h], eax
│      │    0x10001547      ff75e4         push dword [var_1ch]
│      │    0x1000154a      ffd6           call esi
│      │    0x1000154c      a35c330010     mov dword [0x1000335c], eax ; [0x1000335c:4]=0
│      │    0x10001551      ff75e0         push dword [var_20h]
│      │    0x10001554      ffd6           call esi
│      │    0x10001556      83c414         add esp, 0x14
│      │    0x10001559      a358330010     mov dword [0x10003358], eax ; [0x10003358:4]=0
│      │    0x1000155e      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294
│      │    0x10001565      e809000000     call fcn.10001573
│      │    0x1000156a      8b45dc         mov eax, dword [var_24h]
│      │    ; CODE XREF from fcn.100014d7 @ 0x10001504(x)
│      └──> 0x1000156d      e81b020000     call fcn.1000178d
└           0x10001572      c3             ret
=== FUNCTION 0x1000173a sub.MSVCR90.dll__amsg_exit ===
            ; CALL XREFS from fcn.10001066 @ 0x100010ef(x), 0x100011c2(x)
┌ 6: sub.MSVCR90.dll__amsg_exit ();
└           0x1000173a      ff2558200010   jmp dword [sym.imp.MSVCR90.dll__amsg_exit] ; 0x10002058
=== FUNCTION 0x10001734 sub.MSVCR90.dll__initterm_e ===
            ; CALL XREF from fcn.10001066 @ 0x1000110a(x)
┌ 6: sub.MSVCR90.dll__initterm_e ();
└           0x10001734      ff255c200010   jmp dword [sym.imp.MSVCR90.dll__initterm_e] ; 0x1000205c
=== FUNCTION 0x1000172e sub.MSVCR90.dll__initterm ===
            ; CALL XREF from fcn.10001066 @ 0x10001126(x)
┌ 6: sub.MSVCR90.dll__initterm ();
└           0x1000172e      ff2560200010   jmp dword [sym.imp.MSVCR90.dll__initterm] ; 0x10002060
=== FUNCTION 0x10001670 fcn.10001670 ===
            ; CALL XREF from fcn.10001066 @ 0x1000114f(x)
┌ 166: fcn.10001670 ();
│ afv: vars(6:sp[0xc..0x3c])
│           0x10001670      8bff           mov edi, edi
│           0x10001672      55             push ebp
│           0x10001673      8bec           mov ebp, esp
│           0x10001675      6afe           push 0xfffffffffffffffe
│           0x10001677      68c0210010     push 0x100021c0
│           0x1000167c      68a1170010     push 0x100017a1
│           0x10001681      64a100000000   mov eax, dword fs:[0]
│           0x10001687      50             push eax
│           0x10001688      83ec08         sub esp, 8
│           0x1000168b      53             push ebx
│           0x1000168c      56             push esi
│           0x1000168d      57             push edi
│           0x1000168e      a100300010     mov eax, dword [section..data] ; [0x10003000:4]=0xbb40e64e ; "N\xe6@\xbb\xb1\x19\xbfD"
│           0x10001693      3145f8         xor dword [var_8h], eax
│           0x10001696      33c5           xor eax, ebp
│           0x10001698      50             push eax
│           0x10001699      8d45f0         lea eax, [var_10h]
│           0x1000169c      64a300000000   mov dword fs:[0], eax
│           0x100016a2      8965e8         mov dword [var_18h], esp
│           0x100016a5      c745fc0000..   mov dword [var_4h], 0
│           0x100016ac      6800000010     push 0x10000000             ; int32_t arg_8h
│           0x100016b1      e82affffff     call fcn.100015e0
│           0x100016b6      83c404         add esp, 4
│           0x100016b9      85c0           test eax, eax
│       ┌─< 0x100016bb      7455           je 0x10001712
│       │   0x100016bd      8b4508         mov eax, dword [var_8h_2]
│       │   0x100016c0      2d00000010     sub eax, 0x10000000
│       │   0x100016c5      50             push eax                    ; int32_t arg_ch
│       │   0x100016c6      6800000010     push 0x10000000             ; int32_t arg_8h
│       │   0x100016cb      e850ffffff     call fcn.10001620
│       │   0x100016d0      83c408         add esp, 8
│       │   0x100016d3      85c0           test eax, eax
│      ┌──< 0x100016d5      743b           je 0x10001712
│      ││   0x100016d7      8b4024         mov eax, dword [eax + 0x24]
│      ││   0x100016da      c1e81f         shr eax, 0x1f
│      ││   0x100016dd      f7d0           not eax
│      ││   0x100016df      83e001         and eax, 1
│      ││   0x100016e2      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294
│      ││   0x100016e9      8b4df0         mov ecx, dword [var_10h_2]
│      ││   0x100016ec      64890d0000..   mov dword fs:[0], ecx
│      ││   0x100016f3      59             pop ecx
│      ││   0x100016f4      5f             pop edi
│      ││   0x100016f5      5e             pop esi
│      ││   0x100016f6      5b             pop ebx
│      ││   0x100016f7      8be5           mov esp, ebp
│      ││   0x100016f9      5d             pop ebp
│      ││   0x100016fa      c3             ret
..
│      ││   ; CODE XREFS from fcn.10001670 @ 0x100016bb(x), 0x100016d5(x)
│      └└─> 0x10001712      c745fcfeff..   mov dword [var_4h], 0xfffffffe ; 4294967294
│           0x10001719      33c0           xor eax, eax
│           0x1000171b      8b4df0         mov ecx, dword [var_10h_2]
│           0x1000171e      64890d0000..   mov dword fs:[0], ecx
│           0x10001725      59             pop ecx
│           0x10001726      5f             pop edi
│           0x10001727      5e             pop esi
│           0x10001728      5b             pop ebx
│           0x10001729      8be5           mov esp, ebp
│           0x1000172b      5d             pop ebp
└           0x1000172c      c3             ret
=== FUNCTION 0x100015e0 fcn.100015e0 ===
            ; CALL XREF from fcn.10001670 @ 0x100016b1(x)
┌ 53: fcn.100015e0 (int32_t arg_8h);
│ `- args(sp[0x4..0x4])
│           0x100015e0      8bff           mov edi, edi
│           0x100015e2      55             push ebp
│           0x100015e3      8bec           mov ebp, esp
│           0x100015e5      8b4d08         mov ecx, dword [arg_8h]
│           0x100015e8      b84d5a0000     mov eax, 0x5a4d             ; 'MZ'
│           0x100015ed      663901         cmp word [ecx], ax
│       ┌─< 0x100015f0      7404           je 0x100015f6
│       │   ; CODE XREF from fcn.100015e0 @ 0x10001601(x)
│      ┌──> 0x100015f2      33c0           xor eax, eax
│      ╎│   0x100015f4      5d             pop ebp
│      ╎│   0x100015f5      c3             ret
│      ╎│   ; CODE XREF from fcn.100015e0 @ 0x100015f0(x)
│      ╎└─> 0x100015f6      8b413c         mov eax, dword [ecx + 0x3c]
│      ╎    0x100015f9      03c1           add eax, ecx
│      ╎    0x100015fb      813850450000   cmp dword [eax], 0x4550     ; 'PE'
│      └──< 0x10001601      75ef           jne 0x100015f2
│           0x10001603      33d2           xor edx, edx
│           0x10001605      b90b010000     mov ecx, 0x10b              ; 267
│           0x1000160a      66394818       cmp word [eax + 0x18], cx
│           0x1000160e      0f94c2         sete dl
│           0x10001611      8bc2           mov eax, edx
│           0x10001613      5d             pop ebp
└           0x10001614      c3             ret
=== FUNCTION 0x10001620 fcn.10001620 ===
            ; CALL XREF from fcn.10001670 @ 0x100016cb(x)
┌ 68: fcn.10001620 (int32_t arg_8h, int32_t arg_ch);
│ `- args(sp[0x4..0x8])
│           0x10001620      8bff           mov edi, edi
│           0x10001622      55             push ebp
│           0x10001623      8bec           mov ebp, esp
│           0x10001625      8b4508         mov eax, dword [arg_8h]
│           0x10001628      8b483c         mov ecx, dword [eax + 0x3c]
│           0x1000162b      03c8           add ecx, eax
│           0x1000162d      0fb74114       movzx eax, word [ecx + 0x14]
│           0x10001631      53             push ebx
│           0x10001632      56             push esi
│           0x10001633      0fb77106       movzx esi, word [ecx + 6]
│           0x10001637      33d2           xor edx, edx
│           0x10001639      57             push edi
│           0x1000163a      8d440818       lea eax, [eax + ecx + 0x18]
│           0x1000163e      85f6           test esi, esi
│       ┌─< 0x10001640      761b           jbe 0x1000165d
│       │   0x10001642      8b7d0c         mov edi, dword [arg_ch]
│       │   ; CODE XREF from fcn.10001620 @ 0x1000165b(x)
│      ┌──> 0x10001645      8b480c         mov ecx, dword [eax + 0xc]
│      ╎│   0x10001648      3bf9           cmp edi, ecx
│     ┌───< 0x1000164a      7209           jb 0x10001655
│     │╎│   0x1000164c      8b5808         mov ebx, dword [eax + 8]
│     │╎│   0x1000164f      03d9           add ebx, ecx
│     │╎│   0x10001651      3bfb           cmp edi, ebx
│    ┌────< 0x10001653      720a           jb 0x1000165f
│    ││╎│   ; CODE XREF from fcn.10001620 @ 0x1000164a(x)
│    │└───> 0x10001655      42             inc edx
│    │ ╎│   0x10001656      83c028         add eax, 0x28               ; 40
│    │ ╎│   0x10001659      3bd6           cmp edx, esi
│    │ └──< 0x1000165b      72e8           jb 0x10001645
│    │  │   ; CODE XREF from fcn.10001620 @ 0x10001640(x)
│    │  └─> 0x1000165d      33c0           xor eax, eax
│    │      ; CODE XREF from fcn.10001620 @ 0x10001653(x)
│    └────> 0x1000165f      5f             pop edi
│           0x10001660      5e             pop esi
│           0x10001661      5b             pop ebx
│           0x10001662      5d             pop ebp
└           0x10001663      c3             ret
=== FUNCTION 0x10001748 fcn.10001748 ===
            ; CALL XREF from fcn.1000128c @ 0x10001293(x)
            ; CALL XREF from fcn.100014d7 @ 0x100014de(x)
┌ 69: fcn.10001748 (int32_t arg_10h);
│ `- args(sp[0x8..0x8]) vars(5:sp[0x4..0x28])
│           0x10001748      68a1170010     push 0x100017a1
│           0x1000174d      64ff350000..   push dword fs:[0]
│           0x10001754      8b442410       mov eax, dword [arg_10h]
│           0x10001758      896c2410       mov dword [arg_10h], ebp
│           0x1000175c      8d6c2410       lea ebp, [arg_10h]
│           0x10001760      2be0           sub esp, eax
│           0x10001762      53             push ebx
│           0x10001763      56             push esi
│           0x10001764      57             push edi
│           0x10001765      a100300010     mov eax, dword [section..data] ; [0x10003000:4]=0xbb40e64e ; "N\xe6@\xbb\xb1\x19\xbfD"
│           0x1000176a      3145fc         xor dword [var_4h], eax
│           0x1000176d      33c5           xor eax, ebp
│           0x1000176f      50             push eax
│           0x10001770      8965e8         mov dword [var_18h], esp
│           0x10001773      ff75f8         push dword [var_8h]
│           0x10001776      8b45fc         mov eax, dword [var_4h_2]
│           0x10001779      c745fcfeff..   mov dword [var_4h_2], 0xfffffffe ; 4294967294
│           0x10001780      8945f8         mov dword [var_8h], eax
│           0x10001783      8d45f0         lea eax, [var_10h]
│           0x10001786      64a300000000   mov dword fs:[0], eax
└           0x1000178c      c3             ret
=== FUNCTION 0x10001066 fcn.10001066 ===
            ; CALL XREFS from fcn.1000128c @ 0x100012ee(x), 0x1000131e(x), 0x1000133e(x)
┌ 550: fcn.10001066 (uint32_t arg_8h, void *ptr, uint32_t arg_10h);
│ `- args(sp[0x4..0xc]) vars(2:sp[0x8..0xc])
│           0x10001066      8bff           mov edi, edi
│           0x10001068      55             push ebp
│           0x10001069      8bec           mov ebp, esp
│           0x1000106b      51             push ecx
│           0x1000106c      51             push ecx
│           0x1000106d      33c0           xor eax, eax
│           0x1000106f      39450c         cmp dword [ptr], eax
│       ┌─< 0x10001072      750e           jne 0x10001082
│       │   0x10001074      390510300010   cmp dword [0x10003010], eax ; [0x10003010:4]=0
│      ┌──< 0x1000107a      7e3c           jle 0x100010b8
│      ││   0x1000107c      ff0d10300010   dec dword [0x10003010]      ; [0x10003010:4]=0
│      ││   ; CODE XREF from fcn.10001066 @ 0x10001072(x)
│      │└─> 0x10001082      837d0c01       cmp dword [ptr], 1
│      │    0x10001086      8b0d54200010   mov ecx, dword [sym.imp.MSVCR90.dll__adjust_fdiv] ; [0x10002054:4]=0x230a reloc.MSVCR90.dll__adjust_fdiv ; "\n#"
│      │    0x1000108c      8b09           mov ecx, dword [ecx]
│      │    0x1000108e      53             push ebx
│      │    0x1000108f      56             push esi
│      │    0x10001090      57             push edi
│      │    0x10001091      890d4c330010   mov dword [0x1000334c], ecx ; [0x1000334c:4]=0
│      │┌─< 0x10001097      0f85d4000000   jne 0x10001171
│      ││   0x1000109d      648b0d1800..   mov ecx, dword fs:[0x18]
│      ││   0x100010a4      8b7904         mov edi, dword [ecx + 4]
│      ││   0x100010a7      8b3524200010   mov esi, dword [sym.imp.KERNEL32.dll_InterlockedCompareExchange] ; [0x10002024:4]=0x23d4 reloc.KERNEL32.dll_InterlockedCompareExchange
│      ││   0x100010ad      89450c         mov dword [ptr], eax
│      ││   0x100010b0      50             push eax
│      ││   0x100010b1      bb54330010     mov ebx, 0x10003354         ; 'T3'
│     ┌───< 0x100010b6      eb18           jmp 0x100010d0
│     │││   ; CODE XREF from fcn.10001066 @ 0x1000107a(x)
│     │└──> 0x100010b8      33c0           xor eax, eax
│     │┌──< 0x100010ba      e9c9010000     jmp 0x10001288
│     │││   ; CODE XREF from fcn.10001066 @ 0x100010d6(x)
│    ┌────> 0x100010bf      3bc7           cmp eax, edi
│   ┌─────< 0x100010c1      7417           je 0x100010da
│   │╎│││   0x100010c3      68e8030000     push 0x3e8                  ; 1000 ; DWORD dwMilliseconds
│   │╎│││   0x100010c8      ff1528200010   call dword [sym.imp.KERNEL32.dll_Sleep] ; 0x10002028 ; VOID Sleep(DWORD dwMilliseconds)
│   │╎│││   0x100010ce      6a00           push 0
│   │╎│││   ; CODE XREF from fcn.10001066 @ 0x100010b6(x)
│   │╎└───> 0x100010d0      57             push edi
│   │╎ ││   0x100010d1      53             push ebx
│   │╎ ││   0x100010d2      ffd6           call esi
│   │╎ ││   0x100010d4      85c0           test eax, eax
│   │└────< 0x100010d6      75e7           jne 0x100010bf
│   │ ┌───< 0x100010d8      eb07           jmp 0x100010e1
│   │ │││   ; CODE XREF from fcn.10001066 @ 0x100010c1(x)
│   └─────> 0x100010da      c7450c0100..   mov dword [ptr], 1
│     │││   ; CODE XREF from fcn.10001066 @ 0x100010d8(x)
│     └───> 0x100010e1      a150330010     mov eax, dword [0x10003350] ; [0x10003350:4]=0
│      ││   0x100010e6      6a02           push 2                      ; 2
│      ││   0x100010e8      5e             pop esi
│      ││   0x100010e9      85c0           test eax, eax
│     ┌───< 0x100010eb      7409           je 0x100010f6
│     │││   0x100010ed      6a1f           push 0x1f                   ; 31
│     │││   0x100010ef      e846060000     call sub.MSVCR90.dll__amsg_exit
│    ┌────< 0x100010f4      eb3c           jmp 0x10001132
│    ││││   ; CODE XREF from fcn.10001066 @ 0x100010eb(x)
│    │└───> 0x100010f6      6890200010     push 0x10002090
│    │ ││   0x100010fb      6888200010     push 0x10002088
│    │ ││   0x10001100      c705503300..   mov dword [0x10003350], 1   ; [0x10003350:4]=0
│    │ ││   0x1000110a      e825060000     call sub.MSVCR90.dll__initterm_e
│    │ ││   0x1000110f      59             pop ecx
│    │ ││   0x10001110      59             pop ecx
│    │ ││   0x10001111      85c0           test eax, eax
│    │┌───< 0x10001113      7407           je 0x1000111c
│    ││││   0x10001115      33c0           xor eax, eax
│   ┌─────< 0x10001117      e969010000     jmp 0x10001285
│   │││││   ; CODE XREF from fcn.10001066 @ 0x10001113(x)
│   ││└───> 0x1000111c      6884200010     push 0x10002084
│   ││ ││   0x10001121      6880200010     push 0x10002080
│   ││ ││   0x10001126      e803060000     call sub.MSVCR90.dll__initterm
│   ││ ││   0x1000112b      59             pop ecx
│   ││ ││   0x1000112c      893550330010   mov dword [0x10003350], esi ; [0x10003350:4]=0
│   ││ ││   ; CODE XREF from fcn.10001066 @ 0x100010f4(x)
│   │└────> 0x10001132      33ff           xor edi, edi
│   │  ││   0x10001134      59             pop ecx
│   │  ││   0x10001135      397d0c         cmp dword [ptr], edi
│   │ ┌───< 0x10001138      7508           jne 0x10001142
│   │ │││   0x1000113a      57             push edi
│   │ │││   0x1000113b      53             push ebx
│   │ │││   0x1000113c      ff152c200010   call dword [sym.imp.KERNEL32.dll_InterlockedExchange] ; 0x1000202c
│   │ │││   ; CODE XREF from fcn.10001066 @ 0x10001138(x)
│   │ └───> 0x10001142      393d60330010   cmp dword [0x10003360], edi ; [0x10003360:4]=0
│   │ ┌───< 0x10001148      741c           je 0x10001166
│   │ │││   0x1000114a      6860330010     push 0x10003360             ; '`3'
│   │ │││   0x1000114f      e81c050000     call fcn.10001670
│   │ │││   0x10001154      59             pop ecx
│   │ │││   0x10001155      85c0           test eax, eax
│   │┌────< 0x10001157      740d           je 0x10001166
│   │││││   0x10001159      ff7510         push dword [arg_10h]
│   │││││   0x1000115c      56             push esi
│   │││││   0x1000115d      ff7508         push dword [arg_8h]
│   │││││   0x10001160      ff1560330010   call dword [0x10003360]
│   │││││   ; CODE XREFS from fcn.10001066 @ 0x10001148(x), 0x10001157(x)
│   │└└───> 0x10001166      ff0510300010   inc dword [0x10003010]      ; [0x10003010:4]=0
│   │ ┌───< 0x1000116c      e911010000     jmp 0x10001282
│   │ │││   ; CODE XREF from fcn.10001066 @ 0x10001097(x)
│   │ ││└─> 0x10001171      39450c         cmp dword [ptr], eax
│   │ ││┌─< 0x10001174      0f8508010000   jne 0x10001282
│   │ │││   0x1000117a      64a118000000   mov eax, dword fs:[0x18]
│   │ │││   0x10001180      8b7804         mov edi, dword [eax + 4]
│   │ │││   0x10001183      8365fc00       and dword [var_4h], 0
│   │ │││   0x10001187      8b3524200010   mov esi, dword [sym.imp.KERNEL32.dll_InterlockedCompareExchange] ; [0x10002024:4]=0x23d4 reloc.KERNEL32.dll_InterlockedCompareExchange
│   │ │││   0x1000118d      bb54330010     mov ebx, 0x10003354         ; 'T3'
│   │┌────< 0x10001192      eb0f           jmp 0x100011a3
│   │││││   ; CODE XREF from fcn.10001066 @ 0x100011ab(x)
│  ┌──────> 0x10001194      3bc7           cmp eax, edi
│ ┌───────< 0x10001196      7417           je 0x100011af
│ │╎│││││   0x10001198      68e8030000     push 0x3e8                  ; 1000 ; DWORD dwMilliseconds
│ │╎│││││   0x1000119d      ff1528200010   call dword [sym.imp.KERNEL32.dll_Sleep] ; 0x10002028 ; VOID Sleep(DWORD dwMilliseconds)
│ │╎│││││   ; CODE XREF from fcn.10001066 @ 0x10001192(x)
│ │╎│└────> 0x100011a3      6a00           push 0
│ │╎│ │││   0x100011a5      57             push edi
│ │╎│ │││   0x100011a6      53             push ebx
│ │╎│ │││   0x100011a7      ffd6           call esi
│ │╎│ │││   0x100011a9      85c0           test eax, eax
│ │└──────< 0x100011ab      75e7           jne 0x10001194
│ │ │┌────< 0x100011ad      eb07           jmp 0x100011b6
│ │ │││││   ; CODE XREF from fcn.10001066 @ 0x10001196(x)
│ └───────> 0x100011af      c745fc0100..   mov dword [var_4h], 1
│   │││││   ; CODE XREF from fcn.10001066 @ 0x100011ad(x)
│   │└────> 0x100011b6      a150330010     mov eax, dword [0x10003350] ; [0x10003350:4]=0
│   │ │││   0x100011bb      83f802         cmp eax, 2                  ; 2
│   │┌────< 0x100011be      740d           je 0x100011cd
│   │││││   0x100011c0      6a1f           push 0x1f                   ; 31
│   │││││   0x100011c2      e873050000     call sub.MSVCR90.dll__amsg_exit
│   │││││   0x100011c7      59             pop ecx
│  ┌──────< 0x100011c8      e9b5000000     jmp 0x10001282
│  ││││││   ; CODE XREF from fcn.10001066 @ 0x100011be(x)
│  ││└────> 0x100011cd      ff355c330010   push dword [0x1000335c]     ; '\\3'
│  ││ │││   0x100011d3      8b3564200010   mov esi, dword [sym.imp.MSVCR90.dll__decode_pointer] ; [0x10002064:4]=0x22d0 reloc.MSVCR90.dll__decode_pointer
│  ││ │││   0x100011d9      ffd6           call esi
│  ││ │││   0x100011db      59             pop ecx
│  ││ │││   0x100011dc      89450c         mov dword [ptr], eax
│  ││ │││   0x100011df      85c0           test eax, eax
│  ││┌────< 0x100011e1      0f8487000000   je 0x1000126e
│  ││││││   0x100011e7      ff3558330010   push dword [0x10003358]     ; 'X3'
│  ││││││   0x100011ed      ffd6           call esi
│  ││││││   0x100011ef      8bf8           mov edi, eax
│  ││││││   0x100011f1      8b450c         mov eax, dword [ptr]
│  ││││││   0x100011f4      59             pop ecx
│  ││││││   0x100011f5      894510         mov dword [arg_10h], eax
│  ││││││   0x100011f8      897d08         mov dword [arg_8h], edi
│  ││││││   ; CODE XREFS from fcn.10001066 @ 0x10001206(x), 0x10001210(x), 0x10001245(x), 0x10001252(x)
│ ┌───────> 0x100011fb      83ef04         sub edi, 4
│ ╎││││││   0x100011fe      3b7d0c         cmp edi, dword [ptr]
│ ────────< 0x10001201      7251           jb 0x10001254
│ ╎││││││   0x10001203      833f00         cmp dword [edi], 0
│ ────────< 0x10001206      74f3           je 0x100011fb
│ ╎││││││   0x10001208      ff1568200010   call dword [sym.imp.MSVCR90.dll__encoded_null] ; 0x10002068
│ ╎││││││   0x1000120e      3907           cmp dword [edi], eax
│ ────────< 0x10001210      74e9           je 0x100011fb
│ ╎││││││   0x10001212      ff37           push dword [edi]
│ ╎││││││   0x10001214      ffd6           call esi
│ ╎││││││   0x10001216      8945f8         mov dword [var_8h], eax
│ ╎││││││   0x10001219      ff1568200010   call dword [sym.imp.MSVCR90.dll__encoded_null] ; 0x10002068
│ ╎││││││   0x1000121f      8907           mov dword [edi], eax
│ ╎││││││   0x10001221      ff55f8         call dword [ebp - 8]
│ ╎││││││   0x10001224      ff355c330010   push dword [0x1000335c]     ; '\\3'
│ ╎││││││   0x1000122a      ffd6           call esi
│ ╎││││││   0x1000122c      ff3558330010   push dword [0x10003358]     ; 'X3'
│ ╎││││││   0x10001232      8945f8         mov dword [var_8h], eax
│ ╎││││││   0x10001235      ffd6           call esi
│ ╎││││││   0x10001237      8b4df8         mov ecx, dword [var_8h]
│ ╎││││││   0x1000123a      83c40c         add esp, 0xc
│ ╎││││││   0x1000123d      394d10         cmp dword [arg_10h], ecx
│ ────────< 0x10001240      7505           jne 0x10001247
│ ╎││││││   0x10001242      394508         cmp dword [arg_8h], eax
│ ────────< 0x10001245      74b4           je 0x100011fb
│ ╎││││││   ; CODE XREF from fcn.10001066 @ 0x10001240(x)
│ ────────> 0x10001247      894d10         mov dword [arg_10h], ecx
│ ╎││││││   0x1000124a      894d0c         mov dword [ptr], ecx
│ ╎││││││   0x1000124d      894508         mov dword [arg_8h], eax
│ ╎││││││   0x10001250      8bf8           mov edi, eax
│ └───────< 0x10001252      eba7           jmp 0x100011fb
│  ││││││   ; CODE XREF from fcn.10001066 @ 0x10001201(x)
│ ────────> 0x10001254      ff750c         push dword [ptr]            ; void *ptr
│  ││││││   0x10001257      ff156c200010   call dword [sym.imp.MSVCR90.dll_free] ; 0x1000206c ; void free(void *ptr)
│  ││││││   0x1000125d      59             pop ecx
│  ││││││   0x1000125e      ff1568200010   call dword [sym.imp.MSVCR90.dll__encoded_null] ; 0x10002068
│  ││││││   0x10001264      a358330010     mov dword [0x10003358], eax ; [0x10003358:4]=0
│  ││││││   0x10001269      a35c330010     mov dword [0x1000335c], eax ; [0x1000335c:4]=0
│  ││││││   ; CODE XREF from fcn.10001066 @ 0x100011e1(x)
│  ││└────> 0x1000126e      33c0           xor eax, eax
│  ││ │││   0x10001270      a350330010     mov dword [0x10003350], eax ; [0x10003350:4]=0
│  ││ │││   0x10001275      3945fc         cmp dword [var_4h], eax
│  ││┌────< 0x10001278      7508           jne 0x10001282
│  ││││││   0x1000127a      50             push eax
│  ││││││   0x1000127b      53             push ebx
│  ││││││   0x1000127c      ff152c200010   call dword [sym.imp.KERNEL32.dll_InterlockedExchange] ; 0x1000202c
│  ││││││   ; CODE XREFS from fcn.10001066 @ 0x1000116c(x), 0x10001174(x), 0x100011c8(x), 0x10001278(x)
│  └─└└─└─> 0x10001282      33c0           xor eax, eax
│   │  │    0x10001284      40             inc eax
│   │  │    ; CODE XREF from fcn.10001066 @ 0x10001117(x)
│   └─────> 0x10001285      5f             pop edi
│      │    0x10001286      5e             pop esi
│      │    0x10001287      5b             pop ebx
│      │    ; CODE XREF from fcn.10001066 @ 0x100010ba(x)
│      └──> 0x10001288      c9             leave
└           0x10001289      c20c00         ret 0xc
=== FUNCTION 0x10001000 fcn.10001000 ===
            ;-- section..text:
            ; CALL XREFS from fcn.1000128c @ 0x10001301(x), 0x10001315(x)
┌ 8: fcn.10001000 ();
│           0x10001000      b801000000     mov eax, 1                  ; [00] -r-x section size 4096 named .text
└           0x10001005      c20c00         ret 0xc
=== FUNCTION 0x10001740 sub.MSVCR90.dll___CppXcptFilter ===
            ; CALL XREF from fcn.1000128c @ +0xe3(x)
┌ 6: sub.MSVCR90.dll___CppXcptFilter ();
└           0x10001740      ff2550200010   jmp dword [sym.imp.MSVCR90.dll___CppXcptFilter] ; 0x10002050
=== FUNCTION 0x10001397 fcn.10001397 ===
            ; CALL XREF from fcn.1000128c @ 0x10001389(x)
┌ 11: fcn.10001397 ();
│           0x10001397      c705083000..   mov dword [0x10003008], 0xffffffff ; [0x10003008:4]=-1
└           0x100013a1      c3             ret
=== FUNCTION 0x1000178d fcn.1000178d ===
            ; CALL XREF from fcn.1000128c @ 0x10001391(x)
            ; CALL XREF from fcn.100014d7 @ 0x1000156d(x)
┌ 20: fcn.1000178d ();
│ afv: vars(1:sp[0x10..0x10])
│           0x1000178d      8b4df0         mov ecx, dword [var_10h]
│           0x10001790      64890d0000..   mov dword fs:[0], ecx
│           0x10001797      59             pop ecx
│           0x10001798      5f             pop edi
│           0x10001799      5f             pop edi
│           0x1000179a      5e             pop esi
│           0x1000179b      5b             pop ebx
│           0x1000179c      8be5           mov esp, ebp
│           0x1000179e      5d             pop ebp
│           0x1000179f      51             push ecx
└           0x100017a0      c3             ret
=== FUNCTION 0x1000185c sub.MSVCR90.dll__crt_debugger_hook ===
            ; CALL XREFS from entry0 @ +0xeb(x), +0x10f(x)
┌ 6: sub.MSVCR90.dll__crt_debugger_hook ();
└           0x1000185c      ff254c200010   jmp dword [sym.imp.MSVCR90.dll__crt_debugger_hook] ; 0x1000204c ; ",#"
=== FUNCTION 0x10001862 sub.MSVCR90.dll___clean_type_info_names_internal ===
            ; CALL XREF from entry0 @ +0x12e(x)
┌ 6: sub.MSVCR90.dll___clean_type_info_names_internal ();
└           0x10001862      ff2548200010   jmp dword [sym.imp.MSVCR90.dll___clean_type_info_names_internal] ; 0x10002048 ; "B#"
=== FUNCTION 0x10001874 sub.MSVCR90.dll__lock ===
            ; CALL XREF from fcn.100014d7 @ 0x10001508(x)
┌ 6: sub.MSVCR90.dll__lock ();
└           0x10001874      ff2538200010   jmp dword [sym.imp.MSVCR90.dll__lock] ; 0x10002038 ; "~#"
=== FUNCTION 0x1000186e sub.MSVCR90.dll___dllonexit ===
            ; CALL XREF from fcn.100014d7 @ 0x1000153f(x)
┌ 6: sub.MSVCR90.dll___dllonexit ();
└           0x1000186e      ff253c200010   jmp dword [sym.imp.MSVCR90.dll___dllonexit] ; 0x1000203c ; "p#"
=== FUNCTION 0x10001573 fcn.10001573 ===
            ; CALL XREF from fcn.100014d7 @ 0x10001565(x)
┌ 9: fcn.10001573 ();
│           0x10001573      6a08           push 8                      ; 8
│           0x10001575      e8ee020000     call sub.MSVCR90.dll__unlock
│           0x1000157a      59             pop ecx
└           0x1000157b      c3             ret
=== FUNCTION 0x10001868 sub.MSVCR90.dll__unlock ===
            ; CALL XREF from fcn.10001573 @ 0x10001575(x)
┌ 6: sub.MSVCR90.dll__unlock ();
└           0x10001868      ff2544200010   jmp dword [sym.imp.MSVCR90.dll__unlock] ; 0x10002044 ; "f#"
=== FUNCTION 0x1000187a sub.MSVCR90.dll__except_handler4_common ===
            ; CALL XREF from fcn.1000178d @ +0x2f(x)
┌ 6: sub.MSVCR90.dll__except_handler4_common ();
└           0x1000187a      ff2540200010   jmp dword [sym.imp.MSVCR90.dll__except_handler4_common] ; 0x10002040

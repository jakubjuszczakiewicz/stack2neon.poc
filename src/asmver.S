# Copyright (c) 2025 Jakub Juszczakiewicz
# All rights reserved.

.text

.global kit_sha512_iterate_asm
.extern sha512_init_round_vector

.p2align 4

.macro preserve_caller_registers
  stp x8,x9,[sp,#-16]!
  stp x10,x11,[sp,#-16]!
  stp x12,x13,[sp,#-16]!
  stp x14,x15,[sp,#-16]!
  stp x28,x29,[sp,#-16]!
.endm

.macro restore_caller_registers
  ldp x28,x29,[sp],#16
  ldp x14,x15,[sp],#16
  ldp x12,x13,[sp],#16
  ldp x10,x11,[sp],#16
  ldp x8,x9,[sp],#16
.endm

.macro init_regs2 ofs1, reg1, ofs2, reg2
  ldp x2, x3, [x1, \ofs1]
  rev x2, x2
  rev x3, x3
  mov \reg1, x2
  mov \reg2, x3
.endm

.macro sha512_init_exp wi, wi16, wi15, wi7, wi2
  mov x11, \wi16
  mov x12, \wi15
  ror x13, x12, 1
  ror x14, x12, 8
  lsr x12, x12, 7
  eor x13, x13, x14
  eor x12, x12, x13
  mov x13, \wi7
  add x11, x11, x12
  add x11, x11, x13
  mov x12, \wi2
  ror x13, x12, 19
  ror x14, x12, 61
  lsr x12, x12, 6
  eor x13, x13, x14
  eor x12, x12, x13
  add x11, x11, x12
  mov \wi, x11
.endm

.macro sha512_step a, b, c, d, e, f, g, h, n, wn
  ror x12, \e, 14
  ror x13, \e, 18
  ror x14, \e, 41
  eor x12, x12, x13
  eor x12, x12, x14
  add x11, \h, x12
  mvn x14, \e
  and x13, \e, \f
  and x14, x14, \g
  eor x13, x13, x14
  add x11, x11, x13
  ldr x12, [x28, \n]
  mov x13, \wn
  add x11, x11, x12
  add x11, x11, x13

  ror x12, \a, 28
  ror x13, \a, 34
  ror x14, \a, 39
  eor x13, x13, x14
  eor x12, x12, x13
  and x13, \a, \b
  and x14, \a, \c
  and x15, \b, \c
  eor x13, x13, x14
  eor x13, x13, x15
  add x12, x12, x13

  add \d, \d, x11
  add \h, x11, x12
.endm

kit_sha512_iterate_asm:
  preserve_caller_registers

  init_regs2 0, v0.2d[0], 8, v0.2d[1]
  init_regs2 16, v1.2d[0], 24, v1.2d[1]
  init_regs2 32, v2.2d[0], 40, v2.2d[1]
  init_regs2 48, v3.2d[0], 56, v3.2d[1]
  init_regs2 64, v4.2d[0], 72, v4.2d[1]
  init_regs2 80, v5.2d[0], 88, v5.2d[1]
  init_regs2 96, v6.2d[0], 104, v6.2d[1]
  init_regs2 112, v7.2d[0], 120, v7.2d[1]

  ldp x3, x4, [x0]
  ldp x5, x6, [x0, 16]
  ldp x7, x8, [x0, 32]
  ldp x9, x10, [x0, 48]

  adrp    x28, :got:sha512_init_round_vector
  ldr     x28, [x28, :got_lo12:sha512_init_round_vector]

  sha512_step x3, x4, x5, x6, x7, x8, x9, x10, 0, v0.2d[0]
  sha512_step x10, x3, x4, x5, x6, x7, x8, x9, 8, v0.2d[1]
  sha512_step x9, x10, x3, x4, x5, x6, x7, x8, 16, v1.2d[0]
  sha512_step x8, x9, x10, x3, x4, x5, x6, x7, 24, v1.2d[1]
  sha512_step x7, x8, x9, x10, x3, x4, x5, x6, 32, v2.2d[0]
  sha512_step x6, x7, x8, x9, x10, x3, x4, x5, 40, v2.2d[1]
  sha512_step x5, x6, x7, x8, x9, x10, x3, x4, 48, v3.2d[0]
  sha512_step x4, x5, x6, x7, x8, x9, x10, x3, 56, v3.2d[1]
  sha512_step x3, x4, x5, x6, x7, x8, x9, x10, 64, v4.2d[0]
  sha512_step x10, x3, x4, x5, x6, x7, x8, x9, 72, v4.2d[1]
  sha512_step x9, x10, x3, x4, x5, x6, x7, x8, 80, v5.2d[0]
  sha512_step x8, x9, x10, x3, x4, x5, x6, x7, 88, v5.2d[1]
  sha512_step x7, x8, x9, x10, x3, x4, x5, x6, 96, v6.2d[0]
  sha512_step x6, x7, x8, x9, x10, x3, x4, x5, 104, v6.2d[1]
  sha512_step x5, x6, x7, x8, x9, x10, x3, x4, 112, v7.2d[0]
  sha512_step x4, x5, x6, x7, x8, x9, x10, x3, 120, v7.2d[1]

  # sha512_init_exp v8.2d[0], v0.2d[0], v0.2d[1], v4.2d[1], v7.2d[0]
  # sha512_step x3, x4, x5, x6, x7, x8, x9, x10, 128, v8.2d[0]
  #
  # sha512_init_exp v8.2d[1], v0.2d[1], v1.2d[0], v5.2d[0], v7.2d[1]
  # sha512_step x10, x3, x4, x5, x6, x7, x8, x9, 136, v8.2d[1]
  #
  # sha512_init_exp v9.2d[0], v1.2d[0], v1.2d[1], v5.2d[1], v8.2d[0]
  # sha512_step x9, x10, x3, x4, x5, x6, x7, x8, 144, v9.2d[0]
  #
  # sha512_init_exp v9.2d[1], v1.2d[1], v2.2d[0], v6.2d[0], v8.2d[1]
  # sha512_step x8, x9, x10, x3, x4, x5, x6, x7, 152, v9.2d[1]
  #
  # sha512_init_exp v10.2d[0], v2.2d[0], v2.2d[1], v6.2d[1], v9.2d[0]
  # sha512_step x7, x8, x9, x10, x3, x4, x5, x6, 160, v10.2d[0]
  #
  # sha512_init_exp v10.2d[1], v2.2d[1], v3.2d[0], v7.2d[0], v9.2d[1]
  # sha512_step x6, x7, x8, x9, x10, x3, x4, x5, 168, v10.2d[1]
  #
  # sha512_init_exp v11.2d[0], v3.2d[0], v3.2d[1], v7.2d[1], v10.2d[0]
  # sha512_step x5, x6, x7, x8, x9, x10, x3, x4, 176, v11.2d[0]
  #
  # sha512_init_exp v11.2d[1], v3.2d[1], v4.2d[0], v8.2d[0], v10.2d[1]
  # sha512_step x4, x5, x6, x7, x8, x9, x10, x3, 184, v11.2d[1]
  #
  # sha512_init_exp v12.2d[0], v4.2d[0], v4.2d[1], v8.2d[1], v11.2d[0]
  # sha512_step x3, x4, x5, x6, x7, x8, x9, x10, 192, v12.2d[0]


  sha512_init_exp v8.2d[0], v0.2d[0], v0.2d[1], v4.2d[1], v7.2d[0]
  sha512_step x3, x4, x5, x6, x7, x8, x9, x10, 128, v8.2d[0]

  sha512_init_exp v8.2d[1], v0.2d[1], v1.2d[0], v5.2d[0], v7.2d[1]
  sha512_step x10, x3, x4, x5, x6, x7, x8, x9, 136, v8.2d[1]

  sha512_init_exp v9.2d[0], v1.2d[0], v1.2d[1], v5.2d[1], v8.2d[0]
  sha512_step x9, x10, x3, x4, x5, x6, x7, x8, 144, v9.2d[0]

  sha512_init_exp v9.2d[1], v1.2d[1], v2.2d[0], v6.2d[0], v8.2d[1]
  sha512_step x8, x9, x10, x3, x4, x5, x6, x7, 152, v9.2d[1]

  sha512_init_exp v10.2d[0], v2.2d[0], v2.2d[1], v6.2d[1], v9.2d[0]
  sha512_step x7, x8, x9, x10, x3, x4, x5, x6, 160, v10.2d[0]

  sha512_init_exp v10.2d[1], v2.2d[1], v3.2d[0], v7.2d[0], v9.2d[1]
  sha512_step x6, x7, x8, x9, x10, x3, x4, x5, 168, v10.2d[1]

  sha512_init_exp v11.2d[0], v3.2d[0], v3.2d[1], v7.2d[1], v10.2d[0]
  sha512_step x5, x6, x7, x8, x9, x10, x3, x4, 176, v11.2d[0]

  sha512_init_exp v11.2d[1], v3.2d[1], v4.2d[0], v8.2d[0], v10.2d[1]
  sha512_step x4, x5, x6, x7, x8, x9, x10, x3, 184, v11.2d[1]

  sha512_init_exp v12.2d[0], v4.2d[0], v4.2d[1], v8.2d[1], v11.2d[0]
  sha512_step x3, x4, x5, x6, x7, x8, x9, x10, 192, v12.2d[0]

  sha512_init_exp v12.2d[1], v4.2d[1], v5.2d[0], v9.2d[0], v11.2d[1]
  sha512_step x10, x3, x4, x5, x6, x7, x8, x9, 200, v12.2d[1]

  sha512_init_exp v13.2d[0], v5.2d[0], v5.2d[1], v9.2d[1], v12.2d[0]
  sha512_step x9, x10, x3, x4, x5, x6, x7, x8, 208, v13.2d[0]

  sha512_init_exp v13.2d[1], v5.2d[1], v6.2d[0], v10.2d[0], v12.2d[1]
  sha512_step x8, x9, x10, x3, x4, x5, x6, x7, 216, v13.2d[1]

  sha512_init_exp v14.2d[0], v6.2d[0], v6.2d[1], v10.2d[1], v13.2d[0]
  sha512_step x7, x8, x9, x10, x3, x4, x5, x6, 224, v14.2d[0]

  sha512_init_exp v14.2d[1], v6.2d[1], v7.2d[0], v11.2d[0], v13.2d[1]
  sha512_step x6, x7, x8, x9, x10, x3, x4, x5, 232, v14.2d[1]

  sha512_init_exp v15.2d[0], v7.2d[0], v7.2d[1], v11.2d[1], v14.2d[0]
  sha512_step x5, x6, x7, x8, x9, x10, x3, x4, 240, v15.2d[0]

  sha512_init_exp v15.2d[1], v7.2d[1], v8.2d[0], v12.2d[0], v14.2d[1]
  sha512_step x4, x5, x6, x7, x8, x9, x10, x3, 248, v15.2d[1]

  sha512_init_exp v0.2d[0], v8.2d[0], v8.2d[1], v12.2d[1], v15.2d[0]
  sha512_step x3, x4, x5, x6, x7, x8, x9, x10, 256, v0.2d[0]

  sha512_init_exp v0.2d[1], v8.2d[1], v9.2d[0], v13.2d[0], v15.2d[1]
  sha512_step x10, x3, x4, x5, x6, x7, x8, x9, 264, v0.2d[1]

  sha512_init_exp v1.2d[0], v9.2d[0], v9.2d[1], v13.2d[1], v0.2d[0]
  sha512_step x9, x10, x3, x4, x5, x6, x7, x8, 272, v1.2d[0]

  sha512_init_exp v1.2d[1], v9.2d[1], v10.2d[0], v14.2d[0], v0.2d[1]
  sha512_step x8, x9, x10, x3, x4, x5, x6, x7, 280, v1.2d[1]

  sha512_init_exp v2.2d[0], v10.2d[0], v10.2d[1], v14.2d[1], v1.2d[0]
  sha512_step x7, x8, x9, x10, x3, x4, x5, x6, 288, v2.2d[0]

  sha512_init_exp v2.2d[1], v10.2d[1], v11.2d[0], v15.2d[0], v1.2d[1]
  sha512_step x6, x7, x8, x9, x10, x3, x4, x5, 296, v2.2d[1]

  sha512_init_exp v3.2d[0], v11.2d[0], v11.2d[1], v15.2d[1], v2.2d[0]
  sha512_step x5, x6, x7, x8, x9, x10, x3, x4, 304, v3.2d[0]

  sha512_init_exp v3.2d[1], v11.2d[1], v12.2d[0], v0.2d[0], v2.2d[1]
  sha512_step x4, x5, x6, x7, x8, x9, x10, x3, 312, v3.2d[1]

  sha512_init_exp v4.2d[0], v12.2d[0], v12.2d[1], v0.2d[1], v3.2d[0]
  sha512_step x3, x4, x5, x6, x7, x8, x9, x10, 320, v4.2d[0]

  sha512_init_exp v4.2d[1], v12.2d[1], v13.2d[0], v1.2d[0], v3.2d[1]
  sha512_step x10, x3, x4, x5, x6, x7, x8, x9, 328, v4.2d[1]

  sha512_init_exp v5.2d[0], v13.2d[0], v13.2d[1], v1.2d[1], v4.2d[0]
  sha512_step x9, x10, x3, x4, x5, x6, x7, x8, 336, v5.2d[0]

  sha512_init_exp v5.2d[1], v13.2d[1], v14.2d[0], v2.2d[0], v4.2d[1]
  sha512_step x8, x9, x10, x3, x4, x5, x6, x7, 344, v5.2d[1]

  sha512_init_exp v6.2d[0], v14.2d[0], v14.2d[1], v2.2d[1], v5.2d[0]
  sha512_step x7, x8, x9, x10, x3, x4, x5, x6, 352, v6.2d[0]

  sha512_init_exp v6.2d[1], v14.2d[1], v15.2d[0], v3.2d[0], v5.2d[1]
  sha512_step x6, x7, x8, x9, x10, x3, x4, x5, 360, v6.2d[1]

  sha512_init_exp v7.2d[0], v15.2d[0], v15.2d[1], v3.2d[1], v6.2d[0]
  sha512_step x5, x6, x7, x8, x9, x10, x3, x4, 368, v7.2d[0]

  sha512_init_exp v7.2d[1], v15.2d[1], v0.2d[0], v4.2d[0], v6.2d[1]
  sha512_step x4, x5, x6, x7, x8, x9, x10, x3, 376, v7.2d[1]

  sha512_init_exp v8.2d[0], v0.2d[0], v0.2d[1], v4.2d[1], v7.2d[0]
  sha512_step x3, x4, x5, x6, x7, x8, x9, x10, 384, v8.2d[0]

  sha512_init_exp v8.2d[1], v0.2d[1], v1.2d[0], v5.2d[0], v7.2d[1]
  sha512_step x10, x3, x4, x5, x6, x7, x8, x9, 392, v8.2d[1]

  sha512_init_exp v9.2d[0], v1.2d[0], v1.2d[1], v5.2d[1], v8.2d[0]
  sha512_step x9, x10, x3, x4, x5, x6, x7, x8, 400, v9.2d[0]

  sha512_init_exp v9.2d[1], v1.2d[1], v2.2d[0], v6.2d[0], v8.2d[1]
  sha512_step x8, x9, x10, x3, x4, x5, x6, x7, 408, v9.2d[1]

  sha512_init_exp v10.2d[0], v2.2d[0], v2.2d[1], v6.2d[1], v9.2d[0]
  sha512_step x7, x8, x9, x10, x3, x4, x5, x6, 416, v10.2d[0]

  sha512_init_exp v10.2d[1], v2.2d[1], v3.2d[0], v7.2d[0], v9.2d[1]
  sha512_step x6, x7, x8, x9, x10, x3, x4, x5, 424, v10.2d[1]

  sha512_init_exp v11.2d[0], v3.2d[0], v3.2d[1], v7.2d[1], v10.2d[0]
  sha512_step x5, x6, x7, x8, x9, x10, x3, x4, 432, v11.2d[0]

  sha512_init_exp v11.2d[1], v3.2d[1], v4.2d[0], v8.2d[0], v10.2d[1]
  sha512_step x4, x5, x6, x7, x8, x9, x10, x3, 440, v11.2d[1]

  sha512_init_exp v12.2d[0], v4.2d[0], v4.2d[1], v8.2d[1], v11.2d[0]
  sha512_step x3, x4, x5, x6, x7, x8, x9, x10, 448, v12.2d[0]

  sha512_init_exp v12.2d[1], v4.2d[1], v5.2d[0], v9.2d[0], v11.2d[1]
  sha512_step x10, x3, x4, x5, x6, x7, x8, x9, 456, v12.2d[1]

  sha512_init_exp v13.2d[0], v5.2d[0], v5.2d[1], v9.2d[1], v12.2d[0]
  sha512_step x9, x10, x3, x4, x5, x6, x7, x8, 464, v13.2d[0]

  sha512_init_exp v13.2d[1], v5.2d[1], v6.2d[0], v10.2d[0], v12.2d[1]
  sha512_step x8, x9, x10, x3, x4, x5, x6, x7, 472, v13.2d[1]

  sha512_init_exp v14.2d[0], v6.2d[0], v6.2d[1], v10.2d[1], v13.2d[0]
  sha512_step x7, x8, x9, x10, x3, x4, x5, x6, 480, v14.2d[0]

  sha512_init_exp v14.2d[1], v6.2d[1], v7.2d[0], v11.2d[0], v13.2d[1]
  sha512_step x6, x7, x8, x9, x10, x3, x4, x5, 488, v14.2d[1]

  sha512_init_exp v15.2d[0], v7.2d[0], v7.2d[1], v11.2d[1], v14.2d[0]
  sha512_step x5, x6, x7, x8, x9, x10, x3, x4, 496, v15.2d[0]

  sha512_init_exp v15.2d[1], v7.2d[1], v8.2d[0], v12.2d[0], v14.2d[1]
  sha512_step x4, x5, x6, x7, x8, x9, x10, x3, 504, v15.2d[1]

  sha512_init_exp v0.2d[0], v8.2d[0], v8.2d[1], v12.2d[1], v15.2d[0]
  sha512_step x3, x4, x5, x6, x7, x8, x9, x10, 512, v0.2d[0]

  sha512_init_exp v0.2d[1], v8.2d[1], v9.2d[0], v13.2d[0], v15.2d[1]
  sha512_step x10, x3, x4, x5, x6, x7, x8, x9, 520, v0.2d[1]

  sha512_init_exp v1.2d[0], v9.2d[0], v9.2d[1], v13.2d[1], v0.2d[0]
  sha512_step x9, x10, x3, x4, x5, x6, x7, x8, 528, v1.2d[0]

  sha512_init_exp v1.2d[1], v9.2d[1], v10.2d[0], v14.2d[0], v0.2d[1]
  sha512_step x8, x9, x10, x3, x4, x5, x6, x7, 536, v1.2d[1]

  sha512_init_exp v2.2d[0], v10.2d[0], v10.2d[1], v14.2d[1], v1.2d[0]
  sha512_step x7, x8, x9, x10, x3, x4, x5, x6, 544, v2.2d[0]

  sha512_init_exp v2.2d[1], v10.2d[1], v11.2d[0], v15.2d[0], v1.2d[1]
  sha512_step x6, x7, x8, x9, x10, x3, x4, x5, 552, v2.2d[1]

  sha512_init_exp v3.2d[0], v11.2d[0], v11.2d[1], v15.2d[1], v2.2d[0]
  sha512_step x5, x6, x7, x8, x9, x10, x3, x4, 560, v3.2d[0]

  sha512_init_exp v3.2d[1], v11.2d[1], v12.2d[0], v0.2d[0], v2.2d[1]
  sha512_step x4, x5, x6, x7, x8, x9, x10, x3, 568, v3.2d[1]

  sha512_init_exp v4.2d[0], v12.2d[0], v12.2d[1], v0.2d[1], v3.2d[0]
  sha512_step x3, x4, x5, x6, x7, x8, x9, x10, 576, v4.2d[0]

  sha512_init_exp v4.2d[1], v12.2d[1], v13.2d[0], v1.2d[0], v3.2d[1]
  sha512_step x10, x3, x4, x5, x6, x7, x8, x9, 584, v4.2d[1]

  sha512_init_exp v5.2d[0], v13.2d[0], v13.2d[1], v1.2d[1], v4.2d[0]
  sha512_step x9, x10, x3, x4, x5, x6, x7, x8, 592, v5.2d[0]

  sha512_init_exp v5.2d[1], v13.2d[1], v14.2d[0], v2.2d[0], v4.2d[1]
  sha512_step x8, x9, x10, x3, x4, x5, x6, x7, 600, v5.2d[1]

  sha512_init_exp v6.2d[0], v14.2d[0], v14.2d[1], v2.2d[1], v5.2d[0]
  sha512_step x7, x8, x9, x10, x3, x4, x5, x6, 608, v6.2d[0]

  sha512_init_exp v6.2d[1], v14.2d[1], v15.2d[0], v3.2d[0], v5.2d[1]
  sha512_step x6, x7, x8, x9, x10, x3, x4, x5, 616, v6.2d[1]

  sha512_init_exp v7.2d[0], v15.2d[0], v15.2d[1], v3.2d[1], v6.2d[0]
  sha512_step x5, x6, x7, x8, x9, x10, x3, x4, 624, v7.2d[0]

  sha512_init_exp v7.2d[1], v15.2d[1], v0.2d[0], v4.2d[0], v6.2d[1]
  sha512_step x4, x5, x6, x7, x8, x9, x10, x3, 632, v7.2d[1]

  ldp x1, x11, [x0]
  ldp x12, x13, [x0, 16]
  ldp x14, x15, [x0, 32]
  ldp x28, x29, [x0, 48]
  add x1, x1, x3
  add x11, x11, x4
  add x12, x12, x5
  add x13, x13, x6
  add x14, x14, x7
  add x15, x15, x8
  add x28, x28, x9
  add x29, x29, x10
  stp x1, x11, [x0]
  stp x12, x13, [x0, 16]
  stp x14, x15, [x0, 32]
  stp x28, x29, [x0, 48]

  restore_caller_registers
  ret

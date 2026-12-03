.syntax unified
.cpu cortex-m4
.fpu fpv4-sp-d16
.thumb

.global g_pfnVectors
.global Reset_Handler

.section .text.Reset_Handler
.weak Reset_Handler
.type Reset_Handler, %function
Reset_Handler:
    ldr sp, =_estack

    /* Copy .data segment from Flash to SRAM */
    ldr r0, =_sdata
    ldr r1, =_edata
    ldr r2, =_sidata
    movs r3, #0
    b LoopCopyDataInit

CopyDataInit:
    ldr r4, [r2, r3]
    str r4, [r0, r3]
    adds r3, r3, #4

LoopCopyDataInit:
    adds r4, r0, r3
    cmp r4, r1
    bcc CopyDataInit

    /* Zero fill .bss segment */
    ldr r2, =_sbss
    ldr r4, =_ebss
    movs r3, #0
    b LoopFillZerobss

FillZerobss:
    str r3, [r2]
    adds r2, r2, #4

LoopFillZerobss:
    cmp r2, r4
    bcc LoopFillZerobss

    bl main
    bx lr
.size Reset_Handler, .-Reset_Handler

.section .text.Default_Handler,"ax",%progbits
Default_Handler:
Infinite_Loop:
    b Infinite_Loop
.size Default_Handler, .-Default_Handler

.section .isr_vector,"a",%progbits
.type g_pfnVectors, %object
.size g_pfnVectors, .-g_pfnVectors

g_pfnVectors:
    .word _estack
    .word Reset_Handler
    .word Default_Handler        /* NMI_Handler */
    .word Default_Handler        /* HardFault_Handler */
    .word Default_Handler        /* MemManage_Handler */
    .word Default_Handler        /* BusFault_Handler */
    .word Default_Handler        /* UsageFault_Handler */
    .word 0, 0, 0, 0             /* Reserved */
    .word Default_Handler        /* SVC_Handler */
    .word Default_Handler        /* DebugMon_Handler */
    .word 0                      /* Reserved */
    .word Default_Handler        /* PendSV_Handler */
    .word Default_Handler        /* SysTick_Handler */
    /* External interrupts (STM32F401xE) */
    .rept 85
    .word Default_Handler
    .endr

    .weak Default_Handler
    .thumb_set Default_Handler,Default_Handler
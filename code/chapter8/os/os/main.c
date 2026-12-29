/* The bootloader jumps here, so there is no return address. */
void main(void)
{
    for (;;)
        __asm__ volatile ("hlt");
}

const Pin: type = @import("./Pin.zig");

comptime {
    asm (
        \\.section .vectors,"ax",@progbits
        \\.global __vectors
        \\.type __vectors, @function
        \\__vectors:
        \\    jmp __reset
        \\    .rept 56
        \\    jmp __default_interrupt
        \\    .endr

        \\.section .text.reset,"ax",@progbits
        \\.global __reset
        \\.type __reset, @function
        \\__reset:
        \\    ldi r16, hi8(__stack)
        \\    out 0x3e, r16
        \\    ldi r16, lo8(__stack)
        \\    out 0x3d, r16
        \\    clr r1
        \\    call _start
        \\1:  rjmp 1b

        \\.type __default_interrupt, @function
        \\__default_interrupt:
        \\    rjmp __default_interrupt
    );

    @export(&main, .{
        .name = "_start",
    });
}

export fn main() void {
    const pin22: Pin = Pin.init(22, .input);
    const pin23: Pin = Pin.init(23, .output);

    pin22.write(1); // Enable the internal pull-up on the input.
    pin23.write(0);

    while (true) {
        pin23.write(
            pin22.read()
        );
    }
}

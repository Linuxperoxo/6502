const Pin: type = @This();
const PinRegisters: type = struct {
    pinAddress: u16,  // Address of PINx: reads the current pin levels
    ddrAddress: u16,  // Address of DDRx: configures pin direction
    portAddress: u16, // Address of PORTx: writes output levels or enables pull-ups
};
const PinMapping: type = struct {
    registers: PinRegisters,
    bit: u3,
};
const PinOperation: type = enum(u1) {
    input = 0,
    output = 1,
};

const portRegisters = [_]PinRegisters {
    .{ .pinAddress = 0x20,  .ddrAddress = 0x21,  .portAddress = 0x22 }, // PORTA
    .{ .pinAddress = 0x23,  .ddrAddress = 0x24,  .portAddress = 0x25 }, // PORTB
    .{ .pinAddress = 0x26,  .ddrAddress = 0x27,  .portAddress = 0x28 }, // PORTC
    .{ .pinAddress = 0x29,  .ddrAddress = 0x2A,  .portAddress = 0x2B }, // PORTD
    .{ .pinAddress = 0x2C,  .ddrAddress = 0x2D,  .portAddress = 0x2E }, // PORTE
    .{ .pinAddress = 0x2F,  .ddrAddress = 0x30,  .portAddress = 0x31 }, // PORTF
    .{ .pinAddress = 0x32,  .ddrAddress = 0x33,  .portAddress = 0x34 }, // PORTG
    .{ .pinAddress = 0x100, .ddrAddress = 0x101, .portAddress = 0x102 }, // PORTH
    .{ .pinAddress = 0x103, .ddrAddress = 0x104, .portAddress = 0x105 }, // PORTJ
    .{ .pinAddress = 0x106, .ddrAddress = 0x107, .portAddress = 0x108 }, // PORTK
    .{ .pinAddress = 0x109, .ddrAddress = 0x10A, .portAddress = 0x10B }, // PORTL
};

pin: u8,
op: PinOperation,

pub fn init(pin: u8, op: PinOperation) Pin {
    setOperation(pin, op);
    return Pin {
        .pin = pin,
        .op = op,
    };
}

pub fn write(self: *const Pin, value: u1) void {
    const pin: PinMapping = getPinRegisters(self.pin);
    const portPointer: *volatile u8 = @ptrFromInt(pin.registers.portAddress);
    const mask: u8 = @as(u8, 1) << pin.bit;
    switch(value) {
        0 => portPointer.* &= ~mask,
        1 => portPointer.* |= mask,
    }
}

pub fn read(self: *const Pin) u1 {
    const pin: PinMapping = getPinRegisters(self.pin);
    const pinPointer: *volatile u8 = @ptrFromInt(pin.registers.pinAddress);
    const mask: u8 = @as(u8, 1) << pin.bit;
    return @truncate((pinPointer.* & mask) >> pin.bit);
}

// -----------------------------------------------

inline fn setOperation(pin: u8, op: PinOperation) void {
    const pinMapping: PinMapping = getPinRegisters(pin);
    const ddrPointer: *volatile u8 = @ptrFromInt(pinMapping.registers.ddrAddress);
    const mask: u8 = @as(u8, 1) << pinMapping.bit;
    switch(op) {
        .input => ddrPointer.* &= ~mask,
        .output => ddrPointer.* |= mask,
    }
}

inline fn getPinRegisters(pin: u8) PinMapping {
    return switch (pin) {
        0 => .{ .registers = portRegisters[4], .bit = 0 },
        1 => .{ .registers = portRegisters[4], .bit = 1 },
        2 => .{ .registers = portRegisters[4], .bit = 4 },
        3 => .{ .registers = portRegisters[4], .bit = 5 },
        4 => .{ .registers = portRegisters[6], .bit = 5 },
        5 => .{ .registers = portRegisters[4], .bit = 3 },
        6 => .{ .registers = portRegisters[7], .bit = 3 },
        7 => .{ .registers = portRegisters[7], .bit = 4 },
        8 => .{ .registers = portRegisters[7], .bit = 5 },
        9 => .{ .registers = portRegisters[7], .bit = 6 },
        10 => .{ .registers = portRegisters[1], .bit = 4 },
        11 => .{ .registers = portRegisters[1], .bit = 5 },
        12 => .{ .registers = portRegisters[1], .bit = 6 },
        13 => .{ .registers = portRegisters[1], .bit = 7 },
        14 => .{ .registers = portRegisters[8], .bit = 1 },
        15 => .{ .registers = portRegisters[8], .bit = 0 },
        16 => .{ .registers = portRegisters[7], .bit = 1 },
        17 => .{ .registers = portRegisters[7], .bit = 0 },
        18 => .{ .registers = portRegisters[3], .bit = 3 },
        19 => .{ .registers = portRegisters[3], .bit = 2 },
        20 => .{ .registers = portRegisters[3], .bit = 1 },
        21 => .{ .registers = portRegisters[3], .bit = 0 },
        22...29 => .{ .registers = portRegisters[0], .bit = @intCast(pin - 22) },
        30...37 => .{ .registers = portRegisters[2], .bit = @intCast(37 - pin) },
        38 => .{ .registers = portRegisters[3], .bit = 7 },
        39 => .{ .registers = portRegisters[6], .bit = 2 },
        40 => .{ .registers = portRegisters[6], .bit = 1 },
        41 => .{ .registers = portRegisters[6], .bit = 0 },
        42...49 => .{ .registers = portRegisters[10], .bit = @intCast(49 - pin) },
        50 => .{ .registers = portRegisters[1], .bit = 3 },
        51 => .{ .registers = portRegisters[1], .bit = 2 },
        52 => .{ .registers = portRegisters[1], .bit = 1 },
        53 => .{ .registers = portRegisters[1], .bit = 0 },
        else => unreachable,
    };
}

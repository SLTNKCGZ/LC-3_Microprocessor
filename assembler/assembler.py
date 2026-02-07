import sys


OPCODES = {
    "ADD":   {"op": "0000", "I": "0"},
    "ADDI":  {"op": "0000", "I": "1"},
    "SUB":   {"op": "0001", "I": "0"},
    "SUBI":  {"op": "0001", "I": "1"},
    "NAND":  {"op": "0010", "I": "0"},
    "NANDI": {"op": "0010", "I": "1"},
    "NOR":   {"op": "0011", "I": "0"},
    "NORI":  {"op": "0011", "I": "1"},
    "SRL":   {"op": "0100", "I": "0"},
    "SRA":   {"op": "0101", "I": "0"}, 
    "JUMP":  {"op": "0110", "I": "0"},
    "JAL":   {"op": "0111", "I": "1"},
    "LD":    {"op": "1000", "I": "0"},
    "ST":    {"op": "1001", "I": "0"},
    "LUI":   {"op": "1010", "I": "0"},
    "CMOV":  {"op": "1011", "I": "0"},
    "POP":   {"op": "1100", "I": "0"},
    "PUSH":  {"op": "1101", "I": "0"},
}

def reg2bin(r):
    """Converts a register name (e.g., 'R1') to a 4-bit binary string."""
    if not r.upper().startswith("R"):
        print(f"Error: Invalid register format: {r}")
        sys.exit(1)
    return f"{int(r[1:]):04b}"

def imm(value, bits):
    """Converts immediate values to binary with specified bit width, supporting two's complement."""
    v = int(value)
    if v < 0:
        v = (1 << bits) + v
    return f"{v & ((1<<bits)-1):0{bits}b}"

def assemble(input_file, output_file):
    hex_list = []

    try:
        with open(input_file, "r") as f:
            lines = f.readlines()
    except FileNotFoundError:
        print(f"Error: Input file '{input_file}' not found.")
        sys.exit(1)

    for line in lines:
        line = line.strip()
        if not line or line.startswith(";"): 
            continue

        parts = line.replace(",", " ").split()
        inst = parts[0].upper()

        if inst not in OPCODES:
            print(f"Error: Unknown instruction: {inst}")
            sys.exit(1)

        op = OPCODES[inst]["op"]
        Ibit = OPCODES[inst]["I"]

        # 1. R-Type Instructions: [OPCODE][I][DR][SR1][SR2][0] 
        # ADD, SUB, NAND, NOR, SRL, SRA, CMOV
        if inst in ["ADD", "SUB", "NAND", "NOR", "SRL", "SRA", "CMOV"]:
            DR  = reg2bin(parts[1])
            SR1 = reg2bin(parts[2])
            SR2 = reg2bin(parts[3])
            bin_code = f"{op}{Ibit}{DR}{SR1}{SR2}0"

        # 2. I-Type Instructions: [OPCODE][I][DR][SR1][IMM5] 
        # ADDI, SUBI, NANDI, NORI
        elif inst in ["ADDI", "SUBI", "NANDI", "NORI"]:
            DR   = reg2bin(parts[1])
            SR1  = reg2bin(parts[2])
            IMM5 = imm(parts[3], 5)
            bin_code = f"{op}{Ibit}{DR}{SR1}{IMM5}"

        # 3. Jump Instructions: [OPCODE][I][ADDR12][0] 
        elif inst in ["JUMP", "JAL"]:
            ADDR12 = imm(parts[1], 12)
            bin_code = f"{op}{Ibit}{ADDR12}0"

        # 4. Memory and LUI Instructions: [OPCODE][I][REG][ADDR9/IMM9] 
        elif inst in ["LD", "ST", "LUI"]:
            REG  = reg2bin(parts[1])
            VAL9 = imm(parts[2], 9)
            bin_code = f"{op}{Ibit}{REG}{VAL9}"

        # 5. Stack Operations: [OPCODE][I][SR1][000000000] 
        elif inst in ["POP", "PUSH"]:
            SR1 = reg2bin(parts[1])
            bin_code = f"{op}{Ibit}{SR1}{'0'*9}"

        else:
            print(f"Unprocessed command: {inst}")
            sys.exit(1)

        # Convert the 18-bit binary string to a 5-digit Hex format
        hex_list.append(f"{int(bin_code, 2):05X}")

    with open(output_file, "w") as f:
        f.write("v2.0 raw\n")
        f.write(" ".join(hex_list))

    print(f"Assembly completed successfully. Output: {output_file}")

if __name__ == "__main__":
    if len(sys.argv) != 3:
        print("Usage: python assembler.py <input.asm> <output.hex>")
        sys.exit(1)

    assemble(sys.argv[1], sys.argv[2])
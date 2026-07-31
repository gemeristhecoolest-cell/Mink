#pragma once

#include "value.hpp"
#include <string>
#include <vector>

enum class OpCode {
    PUSH_NUMBER,
    PUSH_STRING,
    PUSH_BOOLEAN,

    LOAD,
    STORE,

    ADD,
    SUBTRACT,
    MULTIPLY,
    DIVIDE,

    PRINT,

    HALT
};

struct Instruction {
    OpCode opcode;
    std::string text;
    double number = 0;
    bool boolean = false;
};

class MinkBytecode {
public:
    std::vector<Instruction> instructions;

    void emit(OpCode op);

    void emit(
        OpCode op,
        const std::string& text
    );

    void emitNumber(
        double number
    );

    void emitBoolean(
        bool value
    );
};

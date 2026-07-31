#include "bytecode.hpp"

void MinkBytecode::emit(
    OpCode op
) {
    instructions.push_back({
        op,
        "",
        0,
        false
    });
}

void MinkBytecode::emit(
    OpCode op,
    const std::string& text
) {
    instructions.push_back({
        op,
        text,
        0,
        false
    });
}

void MinkBytecode::emitNumber(
    double number
) {
    instructions.push_back({
        OpCode::PUSH_NUMBER,
        "",
        number,
        false
    });
}

void MinkBytecode::emitBoolean(
    bool value
) {
    instructions.push_back({
        OpCode::PUSH_BOOLEAN,
        "",
        0,
        value
    });
}

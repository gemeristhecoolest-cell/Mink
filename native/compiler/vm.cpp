#include "vm.hpp"
#include <iostream>
#include <stdexcept>

MinkValue MinkVM::pop() {
    if (stack.empty())
        throw std::runtime_error("Stack underflow");

    MinkValue v = stack.back();
    stack.pop_back();
    return v;
}

void MinkVM::push(const MinkValue& value) {
    stack.push_back(value);
}

void MinkVM::run(const MinkBytecode& code) {

    stack.clear();
    variables.clear();

    size_t ip = 0;

    while (ip < code.instructions.size()) {

        const Instruction& i =
            code.instructions[ip++];

        switch (i.opcode) {

            case OpCode::PUSH_NUMBER:
                push(MinkValue::Number(i.number));
                break;

            case OpCode::PUSH_STRING:
                push(MinkValue::String(i.text));
                break;

            case OpCode::PUSH_BOOLEAN:
                push(MinkValue::Boolean(i.boolean));
                break;

            case OpCode::LOAD: {

                auto it =
                    variables.find(i.text);

                if (it == variables.end())
                    throw std::runtime_error(
                        "Unknown variable: " + i.text
                    );

                push(it->second);
                break;
            }

            case OpCode::STORE: {

                MinkValue value = pop();

                variables[i.text] = value;

                break;
            }

            case OpCode::ADD: {

                MinkValue b = pop();
                MinkValue a = pop();

                if (
                    a.type == ValueType::Number &&
                    b.type == ValueType::Number
                ) {
                    push(
                        MinkValue::Number(
                            a.number + b.number
                        )
                    );
                }
                else {
                    push(
                        MinkValue::String(
                            a.toString() +
                            b.toString()
                        )
                    );
                }

                break;
            }

            case OpCode::SUBTRACT: {

                MinkValue b = pop();
                MinkValue a = pop();

                if (
                    a.type != ValueType::Number ||
                    b.type != ValueType::Number
                )
                    throw std::runtime_error(
                        "Subtract requires numbers"
                    );

                push(
                    MinkValue::Number(
                        a.number - b.number
                    )
                );

                break;
            }

            case OpCode::MULTIPLY: {

                MinkValue b = pop();
                MinkValue a = pop();

                if (
                    a.type != ValueType::Number ||
                    b.type != ValueType::Number
                )
                    throw std::runtime_error(
                        "Multiply requires numbers"
                    );

                push(
                    MinkValue::Number(
                        a.number * b.number
                    )
                );

                break;
            }

            case OpCode::DIVIDE: {

                MinkValue b = pop();
                MinkValue a = pop();

                if (
                    a.type != ValueType::Number ||
                    b.type != ValueType::Number
                )
                    throw std::runtime_error(
                        "Divide requires numbers"
                    );

                if (b.number == 0)
                    throw std::runtime_error(
                        "Division by zero"
                    );

                push(
                    MinkValue::Number(
                        a.number / b.number
                    )
                );

                break;
            }

            case OpCode::PRINT: {

                MinkValue value = pop();

                std::cout
                    << value.toString()
                    << '\n';

                break;
            }

            case OpCode::HALT:
                return;
        }
    }
}

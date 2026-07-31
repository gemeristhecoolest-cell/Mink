#include "compiler.hpp"

#include <cstdlib>
#include <cctype>

using namespace std;

void MinkCompiler::compileNode(
    const shared_ptr<ASTNode>& node
) {

    if (!node)
        return;

    switch (
        node->type
    ) {

        case NodeType::Program:

            for (
                const auto& child :
                node->children
            )
                compileNode(
                    child
                );

            break;


        case NodeType::Say: {

            if (
                node->children.empty()
            )
                break;

            auto value =
                node->children[0];

            if (
                value->type ==
                NodeType::String
            ) {

                bytecode.emit(
                    OpCode::PUSH_STRING,
                    value->value
                );

            } else if (
                value->type ==
                NodeType::Number
            ) {

                bytecode.emitNumber(
                    stod(
                        value->value
                    )
                );

            } else if (
                value->type ==
                NodeType::Variable
            ) {

                bytecode.emit(
                    OpCode::LOAD,
                    value->name
                );
            }

            bytecode.emit(
                OpCode::PRINT
            );

            break;
        }


        case NodeType::Set: {

            if (
                node->children.empty()
            )
                break;

            auto value =
                node->children[0];

            if (
                value->type ==
                NodeType::String
            ) {

                bytecode.emit(
                    OpCode::PUSH_STRING,
                    value->value
                );

            } else if (
                value->type ==
                NodeType::Number
            ) {

                bytecode.emitNumber(
                    stod(
                        value->value
                    )
                );

            } else if (
                value->type ==
                NodeType::Variable
            ) {

                bytecode.emit(
                    OpCode::LOAD,
                    value->name
                );
            }

            bytecode.emit(
                OpCode::STORE,
                node->name
            );

            break;
        }


        case NodeType::Add: {

            bytecode.emit(
                OpCode::LOAD,
                node->name
            );

            bytecode.emitNumber(
                stod(
                    node->value
                )
            );

            bytecode.emit(
                OpCode::ADD
            );

            bytecode.emit(
                OpCode::STORE,
                node->name
            );

            break;
        }


        default:

            break;
    }
}

MinkBytecode MinkCompiler::compile(
    const shared_ptr<ASTNode>& program
) {

    bytecode.instructions.clear();

    compileNode(
        program
    );

    bytecode.emit(
        OpCode::HALT
    );

    return bytecode;
}

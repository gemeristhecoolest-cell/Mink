#pragma once

#include "ast.hpp"
#include "bytecode.hpp"

#include <memory>

class MinkCompiler {

    MinkBytecode bytecode;

    void compileNode(
        const std::shared_ptr<ASTNode>& node
    );

public:

    MinkBytecode compile(
        const std::shared_ptr<ASTNode>& program
    );
};

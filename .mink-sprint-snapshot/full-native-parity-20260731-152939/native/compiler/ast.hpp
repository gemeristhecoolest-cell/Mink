#pragma once

#include <string>
#include <vector>
#include <memory>

enum class NodeType {
    Program,

    Say,
    Set,
    Add,

    If,
    Else,
    While,
    Repeat,

    Number,
    String,
    Variable
};

struct ASTNode {

    NodeType type;

    std::string name;
    std::string value;

    std::vector<
        std::shared_ptr<ASTNode>
    > children;

    std::shared_ptr<ASTNode> left;
    std::shared_ptr<ASTNode> right;

    ASTNode(
        NodeType type
    )
        : type(type) {
    }
};

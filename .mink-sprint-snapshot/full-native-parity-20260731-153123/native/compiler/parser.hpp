#pragma once

#include "lexer.hpp"
#include "ast.hpp"

#include <vector>
#include <memory>
#include <string>

class MinkParser {

    std::vector<Token> tokens;

    size_t current = 0;

    Token peek();

    Token advance();

    bool check(
        TokenType type
    );

    bool match(
        TokenType type
    );

    void error(
        const std::string& message
    );

    std::shared_ptr<ASTNode>
    parseSay();

    std::shared_ptr<ASTNode>
    parseSet();

    std::shared_ptr<ASTNode>
    parseAdd();

    std::shared_ptr<ASTNode>
    parseStatement();

public:

    std::shared_ptr<ASTNode>
    parse(
        const std::vector<Token>& input
    );
};

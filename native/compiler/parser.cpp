#include "parser.hpp"

#include <iostream>

using namespace std;

Token MinkParser::peek() {

    return tokens[current];
}

Token MinkParser::advance() {

    if (
        current <
        tokens.size()
    )
        current++;

    return tokens[current - 1];
}

bool MinkParser::check(
    TokenType type
) {

    return peek().type == type;
}

bool MinkParser::match(
    TokenType type
) {

    if (check(type)) {

        advance();

        return true;
    }

    return false;
}

void MinkParser::error(
    const string& message
) {

    cerr <<
        "Mink parser error: "
        << message
        << '\n';
}

shared_ptr<ASTNode>
MinkParser::parseSay() {

    if (
        check(TokenType::String)
    ) {

        auto node =
            make_shared<ASTNode>(
                NodeType::String
            );

        node->value =
            advance().text;

        auto say =
            make_shared<ASTNode>(
                NodeType::Say
            );

        say->children.push_back(
            node
        );

        return say;
    }

    if (
        check(TokenType::Number)
    ) {

        auto node =
            make_shared<ASTNode>(
                NodeType::Number
            );

        node->value =
            advance().text;

        auto say =
            make_shared<ASTNode>(
                NodeType::Say
            );

        say->children.push_back(
            node
        );

        return say;
    }

    if (
        check(TokenType::Identifier)
    ) {

        auto node =
            make_shared<ASTNode>(
                NodeType::Variable
            );

        node->name =
            advance().text;

        auto say =
            make_shared<ASTNode>(
                NodeType::Say
            );

        say->children.push_back(
            node
        );

        return say;
    }

    error(
        "Say expects a value"
    );

    return nullptr;
}

shared_ptr<ASTNode>
MinkParser::parseSet() {

    auto node =
        make_shared<ASTNode>(
            NodeType::Set
        );

    if (
        !check(
            TokenType::Identifier
        )
    ) {

        error(
            "Set expects a variable name"
        );

        return node;
    }

    node->name =
        advance().text;

    if (
        !match(
            TokenType::To
        )
    ) {

        error(
            "Set expects 'to'"
        );

        return node;
    }

    if (
        check(TokenType::Number)
    ) {

        node->children.push_back(
            make_shared<ASTNode>(
                NodeType::Number
            )
        );

        node->children.back()->value =
            advance().text;

    } else if (
        check(TokenType::String)
    ) {

        node->children.push_back(
            make_shared<ASTNode>(
                NodeType::String
            )
        );

        node->children.back()->value =
            advance().text;

    } else if (
        check(TokenType::Identifier)
    ) {

        node->children.push_back(
            make_shared<ASTNode>(
                NodeType::Variable
            )
        );

        node->children.back()->name =
            advance().text;

    } else {

        error(
            "Invalid Set value"
        );
    }

    return node;
}

shared_ptr<ASTNode>
MinkParser::parseAdd() {

    auto node =
        make_shared<ASTNode>(
            NodeType::Add
        );

    if (
        !check(
            TokenType::Number
        )
    ) {

        error(
            "Add expects a number"
        );

        return node;
    }

    node->value =
        advance().text;

    if (
        !match(
            TokenType::To
        )
    ) {

        error(
            "Add expects 'to'"
        );

        return node;
    }

    if (
        !check(
            TokenType::Identifier
        )
    ) {

        error(
            "Add expects a variable"
        );

        return node;
    }

    node->name =
        advance().text;

    return node;
}

shared_ptr<ASTNode>
MinkParser::parseStatement() {

    if (
        match(TokenType::Say)
    )
        return parseSay();

    if (
        match(TokenType::Set)
    )
        return parseSet();

    if (
        match(TokenType::Add)
    )
        return parseAdd();

    if (
        check(TokenType::EndOfFile)
    )
        return nullptr;

    error(
        "Unknown statement: " +
        peek().text
    );

    advance();

    return nullptr;
}

shared_ptr<ASTNode>
MinkParser::parse(
    const vector<Token>& input
) {

    tokens =
        input;

    current =
        0;

    auto program =
        make_shared<ASTNode>(
            NodeType::Program
        );

    while (
        !check(
            TokenType::EndOfFile
        )
    ) {

        auto statement =
            parseStatement();

        if (
            statement
        )
            program->children.push_back(
                statement
            );
    }

    return program;
}

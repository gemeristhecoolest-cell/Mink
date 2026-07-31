#pragma once

#include <string>
#include <vector>

enum class TokenType {
    Identifier,
    Number,
    String,

    Set,
    To,
    Say,

    Add,
    Subtract,
    Multiply,
    Divide,

    If,
    Else,
    While,
    Repeat,
    Times,
    End,

    Function,
    Return,
    Call,

    LeftParen,
    RightParen,
    LeftBracket,
    RightBracket,
    Comma,

    Plus,
    Minus,
    Star,
    Slash,

    Equal,
    Greater,
    Less,

    EndOfFile
};

struct Token {
    TokenType type;
    std::string text;
    double number = 0;
};

class MinkLexer {

public:

    std::vector<Token> tokenize(
        const std::string& source
    );
};

#include "lexer.hpp"

#include <cctype>

using namespace std;

vector<Token> MinkLexer::tokenize(
    const string& source
) {

    vector<Token> tokens;

    size_t i = 0;

    while (
        i < source.size()
    ) {

        char c =
            source[i];

        if (
            isspace(
                (unsigned char)c
            )
        ) {

            i++;

            continue;
        }

        if (
            c == '#'
        ) {

            while (
                i < source.size() &&
                source[i] != '\n'
            )
                i++;

            continue;
        }

        if (
            isalpha(
                (unsigned char)c
            ) ||
            c == '_'
        ) {

            size_t start =
                i;

            while (
                i < source.size() &&
                (
                    isalnum(
                        (unsigned char)
                        source[i]
                    ) ||
                    source[i] == '_'
                )
            )
                i++;

            string word =
                source.substr(
                    start,
                    i - start
                );

            TokenType type =
                TokenType::Identifier;

            if (word == "Set")
                type = TokenType::Set;

            else if (word == "to")
                type = TokenType::To;

            else if (word == "Say")
                type = TokenType::Say;

            else if (word == "Add")
                type = TokenType::Add;

            else if (word == "Subtract")
                type = TokenType::Subtract;

            else if (word == "Multiply")
                type = TokenType::Multiply;

            else if (word == "Divide")
                type = TokenType::Divide;

            else if (word == "If")
                type = TokenType::If;

            else if (word == "Else")
                type = TokenType::Else;

            else if (word == "While")
                type = TokenType::While;

            else if (word == "Repeat")
                type = TokenType::Repeat;

            else if (word == "times")
                type = TokenType::Times;

            else if (word == "End")
                type = TokenType::End;

            else if (word == "Function")
                type = TokenType::Function;

            else if (word == "Return")
                type = TokenType::Return;

            else if (word == "Call")
                type = TokenType::Call;

            tokens.push_back({
                type,
                word
            });

            continue;
        }

        if (
            isdigit(
                (unsigned char)c
            ) ||
            (
                c == '.' &&
                i + 1 < source.size() &&
                isdigit(
                    (unsigned char)
                    source[i + 1]
                )
            )
        ) {

            size_t start =
                i;

            while (
                i < source.size() &&
                (
                    isdigit(
                        (unsigned char)
                        source[i]
                    ) ||
                    source[i] == '.'
                )
            )
                i++;

            string number =
                source.substr(
                    start,
                    i - start
                );

            tokens.push_back({
                TokenType::Number,
                number,
                stod(number)
            });

            continue;
        }

        if (
            c == '"'
        ) {

            i++;

            string value;

            while (
                i < source.size() &&
                source[i] != '"'
            ) {

                value +=
                    source[i];

                i++;
            }

            if (
                i < source.size()
            )
                i++;

            tokens.push_back({
                TokenType::String,
                value
            });

            continue;
        }

        switch (c) {

            case '(':
                tokens.push_back({
                    TokenType::LeftParen,
                    "("
                });
                break;

            case ')':
                tokens.push_back({
                    TokenType::RightParen,
                    ")"
                });
                break;

            case '[':
                tokens.push_back({
                    TokenType::LeftBracket,
                    "["
                });
                break;

            case ']':
                tokens.push_back({
                    TokenType::RightBracket,
                    "]"
                });
                break;

            case ',':
                tokens.push_back({
                    TokenType::Comma,
                    ","
                });
                break;

            case '+':
                tokens.push_back({
                    TokenType::Plus,
                    "+"
                });
                break;

            case '-':
                tokens.push_back({
                    TokenType::Minus,
                    "-"
                });
                break;

            case '*':
                tokens.push_back({
                    TokenType::Star,
                    "*"
                });
                break;

            case '/':
                tokens.push_back({
                    TokenType::Slash,
                    "/"
                });
                break;

            case '=':
                tokens.push_back({
                    TokenType::Equal,
                    "="
                });
                break;

            case '>':
                tokens.push_back({
                    TokenType::Greater,
                    ">"
                });
                break;

            case '<':
                tokens.push_back({
                    TokenType::Less,
                    "<"
                });
                break;

            default:
                break;
        }

        i++;
    }

    tokens.push_back({
        TokenType::EndOfFile,
        ""
    });

    return tokens;
}

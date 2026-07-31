#include "compiler/lexer.hpp"
#include "compiler/parser.hpp"
#include "compiler/compiler.hpp"
#include "compiler/vm.hpp"

#include <fstream>
#include <iostream>
#include <sstream>
#include <string>

using namespace std;

static string readFile(
    const string& path
) {
    ifstream file(path);

    if (!file) {
        throw runtime_error(
            "file not found: " + path
        );
    }

    stringstream buffer;
    buffer << file.rdbuf();

    return buffer.str();
}

static void printHelp() {

    cout <<
        "Mink Programming Language\n"
        "\n"
        "Usage:\n"
        "  mink <file.mink>       Run a Mink program\n"
        "  mink --version         Show Mink version\n"
        "  mink --help            Show this help\n"
        "\n"
        "Examples:\n"
        "  mink hello.mink\n"
        "  mink examples/hello.mink\n";
}

int main(
    int argc,
    char** argv
) {

    try {

        if (argc < 2) {

            printHelp();

            return 0;
        }

        string argument =
            argv[1];

        if (
            argument == "--version" ||
            argument == "-v"
        ) {

            cout <<
                "Mink 0.1.0-alpha\n";

            return 0;
        }

        if (
            argument == "--help" ||
            argument == "-h"
        ) {

            printHelp();

            return 0;
        }

        string source =
            readFile(
                argument
            );

        MinkLexer lexer;

        auto tokens =
            lexer.tokenize(
                source
            );

        MinkParser parser;

        auto program =
            parser.parse(
                tokens
            );

        MinkCompiler compiler;

        auto bytecode =
            compiler.compile(
                program
            );

        MinkVM vm;

        vm.run(
            bytecode
        );

        return 0;

    } catch (
        const exception& error
    ) {

        cerr <<
            "Mink error: "
            << error.what()
            << '\n';

        return 1;
    }
}

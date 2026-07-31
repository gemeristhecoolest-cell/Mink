#include "compiler/lexer.hpp"
#include "compiler/parser.hpp"
#include "compiler/compiler.hpp"
#include "compiler/vm.hpp"

#include <fstream>
#include <iostream>
#include <sstream>
#include <string>
#include <stdexcept>

using namespace std;

static const char* MINK_VERSION = "0.5.0";

static string readFile(const string& path) {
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

static int runSource(const string& source) {
    MinkLexer lexer;

    auto tokens =
        lexer.tokenize(source);

    MinkParser parser;

    auto program =
        parser.parse(tokens);

    MinkCompiler compiler;

    auto bytecode =
        compiler.compile(program);

    MinkVM vm;

    vm.run(bytecode);

    return 0;
}

static int runFile(const string& filename) {
    return runSource(
        readFile(filename)
    );
}

static void printVersion() {
    cout
        << "Mink "
        << MINK_VERSION
        << '\n';
}

static void printHelp() {
    cout
        << "Mink "
        << MINK_VERSION
        << "\n"
        << "Mink Programming Language\n"
        << "\n"
        << "Usage:\n"
        << "  mink                       Start the Mink interactive console\n"
        << "  mink <file>.mink           Run a Mink program\n"
        << "  mink -c \"<code>\"            Execute Mink code directly\n"
        << "  mink --code \"<code>\"        Execute Mink code directly\n"
        << "  mink --version             Show Mink version\n"
        << "  mink --help                Show this help\n"
        << "\n"
        << "Examples:\n"
        << "  mink examples/hello.mink\n"
        << "  mink -c \"print(15)\"\n"
        << "  mink --version\n"
        << "  mink --help\n";
}

static void repl() {
    cout
        << "Mink "
        << MINK_VERSION
        << '\n'
        << "Interactive console\n"
        << "Type 'exit' or 'quit' to leave.\n"
        << '\n';

    string code;

    while (true) {
        cout << ">>> ";

        if (!getline(cin, code)) {
            cout << '\n';
            break;
        }

        if (code.empty()) {
            continue;
        }

        if (
            code == "exit" ||
            code == "quit"
        ) {
            break;
        }

        try {
            runSource(code);
        }
        catch (const exception& error) {
            cerr
                << "Mink error: "
                << error.what()
                << '\n';
        }
    }
}

int main(int argc, char** argv) {
    try {

        // No arguments = REPL
        if (argc < 2) {
            repl();
            return 0;
        }

        string argument = argv[1];

        // Help
        if (
            argument == "--help" ||
            argument == "-h" ||
            argument == "help"
        ) {
            printHelp();
            return 0;
        }

        // Version
        if (
            argument == "--version" ||
            argument == "-v" ||
            argument == "version"
        ) {
            printVersion();
            return 0;
        }

        // Direct code
        if (
            argument == "-c" ||
            argument == "--code"
        ) {
            if (argc < 3) {
                cerr
                    << "Mink error: missing code\n";

                return 1;
            }

            return runSource(argv[2]);
        }

        // File execution
        return runFile(argument);

    }
    catch (const exception& error) {

        cerr
            << "Mink error: "
            << error.what()
            << '\n';

        return 1;
    }
}

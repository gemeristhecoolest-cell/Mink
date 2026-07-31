#!/data/data/com.termux/files/usr/bin/bash

set -e

mkdir -p dist/bin

rm -f dist/bin/mink
rm -f mink-native

g++ -std=c++17 -O2 \
    native/mink.cpp \
    native/compiler/ast.cpp \
    native/compiler/bytecode.cpp \
    native/compiler/compiler.cpp \
    native/compiler/lexer.cpp \
    native/compiler/parser.cpp \
    native/compiler/vm.cpp \
    -o dist/bin/mink

chmod 755 dist/bin/mink

cp dist/bin/mink mink-native

chmod 755 mink-native

echo
echo "Native build complete."

file mink-native
